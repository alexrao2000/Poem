#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
    cat <<'HELP'
Usage: scripts/build_local.sh [suite ... | --export-only]

With no arguments, run every default suite before exporting Web and macOS.
Named suites run focused checks instead. Use --export-only after running the
relevant source suites separately. The exported-resource smoke still runs.
Example: GODOT_BIN=/path/to/godot scripts/build_local.sh iris_palette face_blink
HELP
    exit 0
fi
if [[ "${1:-}" == "--export-only" ]]; then
    if [[ "$#" -ne 1 ]]; then
        printf '%s\n' 'Use --export-only by itself, or pass suite names.' >&2
        exit 2
    fi
fi
exec python3 scripts/stage_local_release.py "$@"
