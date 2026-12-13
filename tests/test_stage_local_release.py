import os
from pathlib import Path
import shutil
import signal
import subprocess
import sys
import tempfile
import time
import unittest


LAUNCHER = Path(__file__).resolve().parents[1] / "scripts/stage_local_release.py"


@unittest.skipUnless(os.name == "posix", "Requires POSIX file locking")
class ReleaseStaging(unittest.TestCase):
    def setUp(self):
        project = tempfile.TemporaryDirectory(prefix="poem-release-test-")
        self.addCleanup(project.cleanup)
        self.project = Path(project.name)
        scripts = self.project / "scripts"
        scripts.mkdir()
        self.command = [sys.executable, str(scripts / LAUNCHER.name)]
        shutil.copyfile(LAUNCHER, scripts / LAUNCHER.name)
        self.stage = self.project / "build/.poem-release-stage"
        (scripts / "staged_export.sh").write_text(r'''
set -e
stage=build/.poem-release-stage
test -f "$stage/.poem-build-stage"
test ! -e "$stage/incomplete.zip"
if [[ "$1" = "interrupt" ]]; then
    touch "$stage/incomplete.zip"
    sleep 20 &
    printf '%s\n' "$!" > "$stage/child"
    wait
fi
rm -rf "$stage"
''')

    def run_release(self):
        return subprocess.run([*self.command, "finish"], capture_output=True, text=True, timeout=5)

    def test_interrupt_and_reclaim_after_exporter_stops(self):
        running = subprocess.Popen([*self.command, "interrupt"], start_new_session=True)
        try:
            child = self.stage / "child"
            deadline = time.monotonic() + 5
            while (not child.is_file() or not child.stat().st_size) and time.monotonic() < deadline:
                time.sleep(0.01)
            self.assertTrue(child.is_file(), "the fake export did not start")
            running.kill()
            running.wait(timeout=5)
            blocked = self.run_release()
            self.assertIn("already running", blocked.stderr)
            self.assertTrue((self.stage / "incomplete.zip").is_file())
        finally:
            try:
                os.killpg(running.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            running.wait(timeout=5)

        deadline = time.monotonic() + 5
        while (result := self.run_release()).returncode and "already running" in result.stderr:
            self.assertLess(time.monotonic(), deadline, result.stderr)
            time.sleep(0.01)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertFalse(self.stage.exists())

    def test_leave_unrecognized_files_and_links(self):
        self.stage.mkdir(parents=True)
        sample = self.stage / "unrelated"
        sample.touch()
        self.assertIn("unrecognized files", self.run_release().stderr)
        self.assertTrue(sample.is_file())

        foreign = self.project / "preserve"
        self.stage.rename(foreign)
        self.stage.symlink_to(foreign, target_is_directory=True)
        self.assertIn("symbolic link", self.run_release().stderr)
        self.assertTrue((foreign / sample.name).is_file())


if __name__ == "__main__":
    unittest.main()
