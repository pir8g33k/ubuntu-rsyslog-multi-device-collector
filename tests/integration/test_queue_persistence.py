#!/usr/bin/env python3
"""Disposable Ubuntu CI: graceful rsyslog queue save and restart replay.

Run as root on an ephemeral Ubuntu runner only. Does not test crash durability,
forced disk spill under load, AMA, or Sentinel.
"""
import argparse
from collections import Counter
import os
from pathlib import Path
import re
import shutil
import socket
import subprocess
import sys
import threading
import time
import uuid

from test_queue_recovery import Receiver, stop_receiver

SOURCE = Path('configs/integration/queue-recovery/queue-recovery.conf.example')
CONFIG = Path('/etc/rsyslog.d/queue-persistence-functional-ci.conf')
WORK = Path('/var/spool/rsyslog/functional-queue-ci')
ERR = Path('/var/log/queue-persistence-functional-ci.stderr.log')
INPUT_PORT = 15517
OUTPUT_PORT = 15518


def wait_for(condition, seconds, proc=None):
    end = time.monotonic() + seconds
    while time.monotonic() < end:
        if proc is not None and proc.poll() is not None:
            raise RuntimeError('rsyslog terminated unexpectedly')
        if condition():
            return
        time.sleep(0.2)
    raise TimeoutError('timed out waiting for expected state')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--timeout', type=float, default=60)
    args = parser.parse_args()
    if sys.platform != 'linux' or os.geteuid() != 0:
        parser.error('run as root on a disposable Ubuntu runner only')
    if not shutil.which('rsyslogd') or not SOURCE.is_file():
        parser.error('rsyslogd or queue fixture missing')
    for path in (CONFIG, WORK, ERR):
        if path.exists() or path.is_symlink():
            parser.error(f'refusing to overwrite existing path: {path}')
    for port in (INPUT_PORT, OUTPUT_PORT):
        with socket.socket() as probe:
            probe.bind(('127.0.0.1', port))

    run_id = uuid.uuid4().hex
    tokens = [f'PERSIST_CI_{run_id}_{i:02}' for i in range(10)]
    collected, lock = [], threading.Lock()
    receiver = receiver_thread = proc = errfile = None

    def counts():
        with lock:
            lines = list(collected)
        return Counter(token for line in lines
                       for token in re.findall(rf'PERSIST_CI_{run_id}_\d{{2}}', line))

    def launch():
        return subprocess.Popen(['rsyslogd', '-n', '-f', str(CONFIG), '-i', 'NONE'],
                                stdout=subprocess.DEVNULL, stderr=errfile)

    def port_ready(port):
        try:
            with socket.create_connection(('127.0.0.1', port), timeout=0.3):
                return True
        except OSError:
            return False

    try:
        WORK.mkdir(mode=0o700, parents=True)
        config_text = SOURCE.read_text(encoding='utf-8')
        assert config_text.count('port="15515"') == 1
        assert config_text.count('port="15516"') == 1
        config_text = config_text.replace('port="15515"', 'port="15517"')
        config_text = config_text.replace('port="15516"', 'port="15518"')
        CONFIG.write_text(config_text, encoding='utf-8')
        CONFIG.chmod(0o644)
        check = subprocess.run(['rsyslogd', '-N1', '-f', str(CONFIG)],
                               capture_output=True, text=True)
        if check.returncode:
            raise RuntimeError('config syntax failure: ' + check.stdout + check.stderr)
        errfile = ERR.open('wb')

        # Receiver deliberately unavailable: pending messages must remain queued.
        proc = launch()
        wait_for(lambda: port_ready(INPUT_PORT), 10, proc)
        for token in tokens:
            payload = f'<134>1 2026-12-26T00:00:00Z ci-host persistence - - - {token}\n'
            with socket.create_connection(('127.0.0.1', INPUT_PORT), timeout=3) as conn:
                conn.sendall(payload.encode('ascii'))
        time.sleep(2)
        proc.terminate()  # SIGTERM, not SIGKILL
        proc.wait(timeout=20)
        proc = None
        queue_files = [p for p in WORK.glob('device-to-ama-test*')
                       if p.is_file() and p.stat().st_size > 0]
        if not queue_files:
            raise RuntimeError('no non-empty queue files found after graceful shutdown')
        print('PASS: non-empty queue files exist after graceful shutdown', flush=True)
        for queue_file in queue_files:
            data = queue_file.read_bytes()
            present = [token for token in tokens if token.encode('ascii') in data]
            print(f'DIAGNOSTIC: {queue_file.name}: '
                  f'{len(present)}/{len(tokens)} expected IDs found in raw bytes', flush=True)
            print(f'DIAGNOSTIC: Queue file {queue_file.name}, '
                  f'size={queue_file.stat().st_size} bytes', flush=True)

        # Receiver must bind to the persistence test's OUTPUT_PORT (15518).
        # Imported start_receiver() instead binds to the recovery test's 15516.
        receiver = Receiver(('127.0.0.1', OUTPUT_PORT), collected, lock)
        receiver_thread = threading.Thread(target=receiver.serve_forever, daemon=True)
        receiver_thread.start()
        wait_for(lambda: port_ready(OUTPUT_PORT), 10)
        print(f'DIAGNOSTIC: Receiver ready on 127.0.0.1:{OUTPUT_PORT}', flush=True)
        proc = launch()
        wait_for(lambda: port_ready(INPUT_PORT), 10, proc)
        print(f'DIAGNOSTIC: Rsyslog restarted, PID={proc.pid}', flush=True)
        print('DIAGNOSTIC: Queue files after restart: ' + str([
            (p.name, p.stat().st_size) for p in WORK.glob('device-to-ama-test*')
        ]), flush=True)
        try:
            wait_for(lambda: set(tokens).issubset(counts()), args.timeout, proc)
        except TimeoutError:
            observed = counts()
            missing = sorted(set(tokens) - set(observed))
            duplicates = {token: count for token, count in observed.items() if count > 1}
            print(f'DIAGNOSTIC: Received {len(set(observed))}/{len(tokens)} unique events', flush=True)
            print(f'DIAGNOSTIC: Missing IDs: {missing}', flush=True)
            print(f'DIAGNOSTIC: Duplicate IDs: {duplicates}', flush=True)
            raise
        time.sleep(0.75)
        observed = counts()
        if set(observed) != set(tokens) or any(observed[t] != 1 for t in tokens):
            raise RuntimeError(f'missing or duplicate events after restart: {observed}')
        print('PASS: all 10 queued events replayed exactly once after restart', flush=True)
        print('NOTE: graceful shutdown persistence only; crash recovery and forced disk spill untested', flush=True)
    finally:
        # Keep the receiver available until rsyslog has stopped.
        if proc:
            if proc.poll() is None:
                proc.terminate()
            try:
                proc.wait(timeout=15)
            except subprocess.TimeoutExpired:
                proc.kill()
                proc.wait()
        if receiver:
            stop_receiver(receiver, receiver_thread)
        if errfile:
            errfile.close()
        if ERR.exists():
            text = ERR.read_text(errors='replace')
            if text.strip():
                print('rsyslog diagnostics:\n' + text[-3000:], file=sys.stderr)
            ERR.unlink()
        CONFIG.unlink(missing_ok=True)
        shutil.rmtree(WORK, ignore_errors=True)


if __name__ == '__main__':
    try:
        main()
    except Exception as exc:
        print(f'FAIL: {exc}', file=sys.stderr)
        sys.exit(1)
