import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / 'retention/date-stamped/retention.py'

class RetentionTests(unittest.TestCase):
    def run_script(self, root, *extra):
        return subprocess.run([sys.executable, str(SCRIPT), '--root', str(root), '--days', '14', *extra], capture_output=True, text=True)

    def test_dry_run_preserves_old_file(self):
        with tempfile.TemporaryDirectory() as tmp:
            f = Path(tmp) / '2020-01-01.log'
            f.write_text('sample')
            old = time.time() - 365 * 86400
            os.utime(f, (old, old))
            result = self.run_script(tmp)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertIn('DRY-RUN', result.stdout)
            self.assertTrue(f.exists())

    def test_apply_deletes_only_matching_old_file(self):
        with tempfile.TemporaryDirectory() as tmp:
            old_file = Path(tmp) / '2020-01-01.log'
            other = Path(tmp) / 'notes.log'
            old_file.write_text('sample')
            other.write_text('keep')
            old = time.time() - 365 * 86400
            os.utime(old_file, (old, old))
            result = self.run_script(tmp, '--apply')
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertFalse(old_file.exists())
            self.assertTrue(other.exists())

    def test_recently_modified_old_name_is_preserved(self):
        with tempfile.TemporaryDirectory() as tmp:
            f = Path(tmp) / '2020-01-01.log'
            f.write_text('recent write')
            result = self.run_script(tmp, '--apply')
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertTrue(f.exists())

    def test_refuse_queue_directory(self):
        with tempfile.TemporaryDirectory() as tmp:
            queue = Path(tmp) / 'rsyslog-queue'
            queue.mkdir()
            result = self.run_script(queue, '--apply')
            self.assertNotEqual(result.returncode, 0)

if __name__ == '__main__':
    unittest.main()
