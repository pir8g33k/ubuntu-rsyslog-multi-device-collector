#!/usr/bin/env python3
"""Disposable Ubuntu CI: test loopback TCP syslog to an isolated local archive."""
import argparse
import os
from pathlib import Path
import shutil
import socket
import subprocess
import sys
import time
import uuid

CONFIG = Path('/etc/rsyslog.d/functional-smoke-ci.conf')
LOGDIR = Path('/var/log/rsyslog-functional-ci')
WORKDIR = Path('/var/spool/rsyslog/functional-ci')
PID = Path('/run/rsyslog-functional-ci.pid')
OUTPUT = LOGDIR / 'events.log'


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--port', type=int, default=15514)
    parser.add_argument('--timeout', type=float, default=15.0)
    args = parser.parse_args()
    if os.geteuid() != 0:
        parser.error('run as root on a disposable Ubuntu CI runner only')
    if not shutil.which('rsyslogd'):
        parser.error('rsyslogd not installed')
    if not (1024 <= args.port <= 65535):
        parser.error('port must be between 1024 and 65535')
    for path in (CONFIG, LOGDIR, WORKDIR, PID):
        if path.exists() or path.is_symlink():
            parser.error(f'refusing to overwrite existing path: {path}')
    with socket.socket() as probe:
        probe.bind(('127.0.0.1', args.port))
    proc = None
    try:
        LOGDIR.mkdir(mode=0o700)
        WORKDIR.mkdir(mode=0o700, parents=True)
        CONFIG.write_text(f'''global(workDirectory="{WORKDIR}")
module(load="imtcp")
template(name="SmokeLine" type="string" string="%msg%\\n")
ruleset(name="smoke") {{ action(type="omfile" file="{OUTPUT}" template="SmokeLine") }}
input(type="imtcp" address="127.0.0.1" port="{args.port}" ruleset="smoke")
''')
        CONFIG.chmod(0o644)
        checked = subprocess.run(['rsyslogd', '-N1', '-f', str(CONFIG)], capture_output=True, text=True)
        if checked.returncode:
            raise RuntimeError('rsyslog syntax validation failed: ' + checked.stdout + checked.stderr)
        proc = subprocess.Popen(['rsyslogd', '-n', '-f', str(CONFIG), '-i', str(PID)], stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
        deadline = time.monotonic() + args.timeout
        while time.monotonic() < deadline:
            if proc.poll() is not None:
                raise RuntimeError('isolated rsyslog exited before listener became ready')
            try:
                with socket.create_connection(('127.0.0.1', args.port), timeout=0.4):
                    break
            except OSError:
                time.sleep(0.2)
        else:
            raise RuntimeError('TCP listener did not become ready')
        marker = 'RSYSLOG_CI_' + uuid.uuid4().hex
        with socket.create_connection(('127.0.0.1', args.port), timeout=2) as conn:
            conn.sendall(f'<134>1 2026-12-26T00:00:00Z ci-host smoke - - - {marker}\n'.encode())
        while time.monotonic() < deadline:
            count = OUTPUT.read_text(errors='replace').count(marker) if OUTPUT.exists() else 0
            if count > 1:
                raise RuntimeError(f'duplicate event: {count} matches')
            if count == 1:
                # Brief settling period to catch immediate duplicates.
                time.sleep(0.5)
                count = OUTPUT.read_text(errors='replace').count(marker)
                if count == 1:
                    print('PASS: exactly one synthetic event archived')
                    return
                raise RuntimeError(f'duplicate event: {count} matches')
            time.sleep(0.2)
        raise RuntimeError('synthetic event not archived before timeout')
    finally:
        if proc is not None:
            if proc.poll() is None:
                proc.terminate()
            try:
                _, err = proc.communicate(timeout=5)
            except subprocess.TimeoutExpired:
                proc.kill()
                _, err = proc.communicate()
            if proc.returncode not in (0, -15):
                print('rsyslog stderr:', err.decode(errors='replace')[-4000:], file=sys.stderr)
        CONFIG.unlink(missing_ok=True)
        PID.unlink(missing_ok=True)
        shutil.rmtree(LOGDIR, ignore_errors=True)
        shutil.rmtree(WORKDIR, ignore_errors=True)


if __name__ == '__main__':
    try:
        main()
    except Exception as exc:
        print(f'FAIL: {exc}', file=sys.stderr)
        sys.exit(1)
