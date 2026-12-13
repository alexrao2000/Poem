"""Serve a temporary browser preview of the current Godot data pack."""

import argparse
from collections import deque
from contextlib import contextmanager
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import os
from pathlib import Path
import shutil
import signal
import subprocess
import sys
from tempfile import TemporaryDirectory, gettempdir

if os.name == "posix":
    import fcntl
else:
    fcntl = None


PROJECT = Path(__file__).resolve().parents[1]
STAGE_PREFIX = "poem-web-preview-"
OWNER_FILE = ".poem-preview-owner"


class PreviewHandler(SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()


def reclaim_interrupted_previews(root):
    if fcntl is None:
        return
    project = os.fsencode(PROJECT)
    for stage in root.glob(f"{STAGE_PREFIX}*"):
        marker = stage / OWNER_FILE
        if stage.is_symlink() or marker.is_symlink() or not marker.is_file():
            continue
        try:
            with marker.open("rb") as owner:
                fcntl.flock(owner, fcntl.LOCK_EX | fcntl.LOCK_NB)
                if owner.read(len(project) + 1) == project:
                    shutil.rmtree(stage)
        except OSError:
            # A running preview owns the lock. Another launch may already have cleaned this stage.
            continue


@contextmanager
def preview_stage(root):
    reclaim_interrupted_previews(root)
    with TemporaryDirectory(prefix=STAGE_PREFIX, dir=root) as directory:
        stage = Path(directory)
        with (stage / OWNER_FILE).open("xb") as owner:
            if fcntl is not None:
                fcntl.flock(owner, fcntl.LOCK_EX)
            owner.write(os.fsencode(PROJECT))
            owner.flush()
            yield stage


def copy_shell(source, destination):
    files = [path for path in source.iterdir() if path.is_file() and path.name != "index.pck"]
    if sys.platform == "darwin":
        subprocess.run(["/bin/cp", "-c", *files, destination], check=True)
    else:
        for path in files:
            shutil.copyfile(path, destination / path.name)


def export_pack(destination):
    log = destination.parent / "export.log"
    command = [
        os.environ.get("GODOT_BIN", "godot"), "--headless", "--log-file",
        str(destination.parent / "godot.log"), "--path", str(PROJECT),
        "--export-pack", "Web", str(destination / "index.pck"),
    ]
    with log.open("w") as output:
        result = subprocess.run(command, stdout=output, stderr=subprocess.STDOUT)
    pack = destination / "index.pck"
    if result.returncode or not pack.is_file() or not pack.stat().st_size:
        with log.open(errors="replace") as output:
            sys.stderr.writelines(deque(output, maxlen=30))
        raise SystemExit("Preview export failed. Check that the project assets are imported.")


def stop(_signum, _frame):
    raise KeyboardInterrupt


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--port", type=int, default=8061, help="Local HTTP port (default: 8061)")
    args = parser.parse_args()
    if not 0 <= args.port <= 65535:
        parser.error("--port must be between 0 and 65535")
    source = PROJECT / "build/web"
    if not all((source / name).is_file() for name in ("index.html", "index.wasm.gz", "index.score.js")):
        parser.exit(1, "Run scripts/build_local.sh --export-only to prepare the browser files first.\n")
    signal.signal(signal.SIGTERM, stop)
    try:
        with preview_stage(Path(gettempdir())) as stage:
            web = stage / "web"
            web.mkdir()
            handler = partial(PreviewHandler, directory=str(web))
            with ThreadingHTTPServer(("127.0.0.1", args.port), handler) as server:
                copy_shell(source, web)
                export_pack(web)
                print(f"Poem preview at http://127.0.0.1:{server.server_port} (Ctrl+C to stop)", flush=True)
                server.serve_forever()
    except KeyboardInterrupt:
        pass
    except (OSError, subprocess.CalledProcessError) as error:
        parser.exit(1, f"Preview failed: {error}\n")


if __name__ == "__main__":
    main()
