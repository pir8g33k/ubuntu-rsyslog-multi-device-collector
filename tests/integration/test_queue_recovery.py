#!/usr/bin/env python3
"""Disposable Ubuntu CI: test rsyslog TCP forwarding across receiver outage.

Run as root on an ephemeral GitHub Actions Ubuntu runner only. No AMA/Sentinel.
Does not test disk persistence or restart recovery.
"""
import argparse
from collections import Counter
from pathlib import Path
import re
import shutil
import socket
import socketserver
import subprocess
import sys
import threading
import time
import uuid

CONFIG_SOURCE = Path('configs/integration/queue-recovery/queue-recovery.conf.example')
CONFIG = Path('/etc/rsyslog.d/queue-recovery-functional-ci.conf')
WORK = Path('/var/spool/rsyslog/functional-queue-ci')
ERRLOG = Path('/var/log/queue-recovery-functional-ci.stderr.log')
INPUT_PORT = 15515
OUTPUT_PORT = 15516


class Receiver(socketserver.ThreadingTCPServer):
    allow_reuse_address = True
    daemon_threads = True

    def __init__(self, address, collected, lock):
        self.collected = collected
        self.lock = lock
        self.clients = set()
        super().__init__(address, Handler)

    def close_clients(self):
        with self.lock:
            clients = list(self.clients)
        for conn in clients:
            try:
                conn.shutdown(socket.SHUT_RDWR)
            except OSError:
                pass
            try:
                conn.close()
            except OSError:
                pass


class Handler(socketserver.BaseRequestHandler):
    def handle(self):
        server = self.server
        with server.lock:
            server.clients.add(self.request)
        pending = b''
        try:
            self.request.settimeout(0.5)
            while True:
                try:
                    data = self.request.recv(8192)
                except socket.timeout:
                    continue
                except OSError:
                    break
                if not data:
                    break
                pending += data
                while b'\n' in pending:
                    line, pending = pending.split(b'\n', 1)
                    with server.lock:
                        server.collected.append(line.decode('utf-8', errors='replace'))
        finally:
            with server.lock:
                server.clients.discard(self.request)


def start_receiver(collected, lock):
    server = Receiver(('127.0.0.1', OUTPUT_PORT), collected, lock)
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    return server, thread


def stop_receiver(server, thread):
    server.close_clients()
    server.shutdown()
    server.server_close()
    thread.join(timeout=3)


def wait_for(predicate, timeout, process):
    end = time.monotonic() + timeout
    while time.monotonic() < end:
        if process.poll() is not None:
            raise RuntimeError('rsyslog exited unexpectedly')
        if predicate():
            return
        time.sleep(0.2)
    raise TimeoutError('timed out waiting for expected messages')


def send_message(token):
    payload = f'<134>1 2026-12-26T00:00:00Z ci-host queue-test - - - {token}\n'
    with socket.create_connection(('127.0.0.1', INPUT_PORT), timeout=3) as conn:
        conn.sendall(payload.encode('ascii'))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--timeout', type=float, default=45)
    args = parser.parse_args()
    if sys.platform != 'linux' or __import__('os').geteuid() != 0:
        parser.error('root on a disposable Ubuntu runner required')
    if not shutil.which('rsyslogd'):
        parser.error('rsyslogd is required')
    if not CONFIG_SOURCE.is_file():
        parser.error(f'missing fixture: {CONFIG_SOURCE}')
    for path in (CONFIG, WORK, ERRLOG):
        if path.exists() or path.is_symlink():
            parser.error(f'refusing to overwrite existing path: {path}')
    for port in (INPUT_PORT, OUTPUT_PORT):
        with socket.socket() as probe:
            probe.bind(('127.0.0.1', port))

    collected, lock = [], threading.Lock()
    server = thread = proc = None
    errfile = None
    run_id = uuid.uuid4().hex
    normal = [f'QUEUE_CI_{run_id}_N{i:02}' for i in range(3)]
    outage = [f'QUEUE_CI_{run_id}_O{i:02}' for i in range(7)]
    expected = set(normal + outage)

    def observed():
        with lock:
            snapshot = list(collected)
        found = []
        for line in snapshot:
            found.extend(re.findall(rf'QUEUE_CI_{run_id}_[NO]\d{{2}}', line))
        return Counter(found)

    try:
        WORK.mkdir(parents=True, mode=0o700)
        shutil.copyfile(CONFIG_SOURCE, CONFIG)
        CONFIG.chmod(0o644)
        checked = subprocess.run(['rsyslogd', '-N1', '-f', str(CONFIG)], capture_output=True, text=True)
        if checked.returncode:
            raise RuntimeError('syntax validation failed: ' + checked.stdout + checked.stderr)
        server, thread = start_receiver(collected, lock)
        errfile = ERRLOG.open('wb')
        proc = subprocess.Popen(['rsyslogd', '-n', '-f', str(CONFIG), '-i', 'NONE'],
                                stdout=subprocess.DEVNULL, stderr=errfile)
        def input_ready():
            try:
                with socket.create_connection(('127.0.0.1', INPUT_PORT), timeout=0.3):
                    return True
            except OSError:
                return False
        wait_for(input_ready, 10, proc)
        for token in normal:
            send_message(token)
        wait_for(lambda: set(normal).issubset(observed()), args.timeout, proc)
        print('PASS: 3 baseline events forwarded')

        stop_receiver(server, thread)
        server = thread = None
        time.sleep(1.0)
        for token in outage:
            send_message(token)
        time.sleep(2.0)
        before = observed()
        if any(token in before for token in outage):
            raise RuntimeError('outage events unexpectedly received before receiver recovery')
        print('PASS: 7 synthetic events submitted while destination offline')

        server, thread = start_receiver(collected, lock)
        wait_for(lambda: expected.issubset(observed()), args.timeout, proc)
        time.sleep(0.75)  # catch immediately repeated deliveries
        counts = observed()
        duplicates = {k: v for k, v in counts.items() if v != 1}
        unexpected = set(counts) - expected
        if duplicates or unexpected:
            raise RuntimeError(f'duplicate/unexpected events: {duplicates}, {unexpected}')
        print('PASS: all 10 unique events received once after recovery')
        print('NOTE: no disk-spill or graceful-restart persistence assertion was made')
    finally:
        if server:
            stop_receiver(server, thread)
        if proc:
            if proc.poll() is None:
                proc.terminate()
            try:
                proc.wait(timeout=8)
            except subprocess.TimeoutExpired:
                proc.kill()
                proc.wait()
        if errfile:
            errfile.close()
        if ERRLOG.exists():
            details = ERRLOG.read_text(errors='replace')
            if details.strip():
                print('rsyslog diagnostics (last 3000 chars):\n' + details[-3000:], file=sys.stderr)
            ERRLOG.unlink()
        CONFIG.unlink(missing_ok=True)
        shutil.rmtree(WORK, ignore_errors=True)


if __name__ == '__main__':
    try:
        main()
    except Exception as exc:
        print(f'FAIL: {exc}', file=sys.stderr)
        sys.exit(1)
