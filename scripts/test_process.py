"""Capture engine output while stopping script failures that leave Godot alive."""
import argparse
import math
from pathlib import Path
import subprocess
import sys
import time


def run_engine(command, *, cwd, timeout=90, env=None):
    deadline = time.monotonic() + timeout
    with subprocess.Popen(command, cwd=cwd, env=env, stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT, encoding="utf-8",
                          errors="replace") as process:
        try:
            while True:
                try:
                    output, _ = process.communicate(timeout=min(.25, max(0, deadline - time.monotonic())))
                    return subprocess.CompletedProcess(command, process.returncode, output)
                except subprocess.TimeoutExpired as error:
                    partial = error.output or b""
                    if isinstance(partial, bytes):
                        partial = partial.decode("utf-8", errors="replace")
                    if "SCRIPT ERROR:" in partial:
                        process.terminate()
                        try:
                            output, _ = process.communicate(timeout=2)
                        except subprocess.TimeoutExpired:
                            process.kill()
                            output, _ = process.communicate()
                        return subprocess.CompletedProcess(command, process.returncode, output)
                    if time.monotonic() >= deadline:
                        process.kill()
                        output, _ = process.communicate()
                        raise subprocess.TimeoutExpired(command, timeout, output=output)
        except BaseException:
            if process.poll() is None:
                process.kill()
            process.communicate()
            raise


def main():
    parser = argparse.ArgumentParser(description="Run a headless engine check with a deadline.")
    parser.add_argument("--timeout", type=float, default=90, metavar="SECONDS")
    parser.add_argument("command", nargs=argparse.REMAINDER)
    args = parser.parse_args()
    command = args.command[1:] if args.command[:1] == ["--"] else args.command
    if not command or not math.isfinite(args.timeout) or args.timeout <= 0:
        parser.error("provide a command and a positive timeout")
    try:
        result = run_engine(command, cwd=Path.cwd(), timeout=args.timeout)
    except subprocess.TimeoutExpired as error:
        print(error.output or "", end="")
        print(f"Engine check exceeded {args.timeout:g} seconds.", file=sys.stderr)
        return 124
    print(result.stdout, end="")
    if "SCRIPT ERROR:" in result.stdout:
        return 1
    return result.returncode if result.returncode >= 0 else 128 - result.returncode


if __name__ == "__main__":
    sys.exit(main())
