"""Reserve the checkout's release output before running the exporter."""

import fcntl
import os
from pathlib import Path
import shutil
import sys


def export(project, arguments):
    build = project / "build"
    build.mkdir(exist_ok=True)
    lock = os.open(build / ".poem-release.lock", os.O_CREAT | os.O_RDWR | os.O_NOFOLLOW, 0o600)
    try:
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        except BlockingIOError:
            raise SystemExit("A local release is already running in this checkout.")

        stage = build / ".poem-release-stage"
        owner = stage / ".poem-build-stage"
        if stage.is_symlink():
            raise SystemExit(f"Release staging path is a symbolic link: {stage}")
        if stage.is_dir():
            if any(stage.iterdir()) and (owner.is_symlink() or not owner.is_file()):
                raise SystemExit(f"Release staging path contains unrecognized files: {stage}")
            shutil.rmtree(stage)
        stage.mkdir(mode=0o700)
        owner.touch()

        # An interrupted shell must not let another build reclaim files that
        # one of its exporters is still using.
        os.set_inheritable(lock, True)
        os.chdir(project)
        shell = "/bin/bash"
        os.execv(shell, [shell, "scripts/staged_export.sh", *arguments])
    finally:
        os.close(lock)


if __name__ == "__main__":
    export(Path(__file__).resolve().parents[1], sys.argv[1:])
