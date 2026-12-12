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
RUN_SOURCE_SUITES=true
if [[ "${1:-}" == "--export-only" ]]; then
    if [[ "$#" -ne 1 ]]; then
        printf '%s\n' 'Use --export-only by itself, or pass suite names.' >&2
        exit 2
    fi
    RUN_SOURCE_SUITES=false
fi
GODOT_BIN="${GODOT_BIN:-godot}"
mkdir -p build/web build/native build/logs
touch build/.gdignore
"$GODOT_BIN" --headless --log-file "$PWD/build/logs/import.log" --path "$PWD" --editor --import
"$GODOT_BIN" --headless --log-file "$PWD/build/logs/model-catalog.log" --path "$PWD" --script scripts/check_combat_models.gd
if "$RUN_SOURCE_SUITES"; then
    GODOT_BIN="$GODOT_BIN" python3 scripts/test_local.py "$@"
fi
"$GODOT_BIN" --headless --log-file "$PWD/build/logs/web.log" --path "$PWD" --export-release Web

# Both checks read the assets. Give the macOS exporter its own writable bundle
# staging directory, and keep both ZIPs staged until every check passes.
BUILD_STAGE="$(mktemp -d "$PWD/build/release.XXXXXX")"
NATIVE_PID=""
cleanup() {
    if [[ -n "$NATIVE_PID" ]]; then
        kill "$NATIVE_PID" 2>/dev/null || true
        wait "$NATIVE_PID" 2>/dev/null || true
    fi
    rm -rf "$BUILD_STAGE"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
mkdir "$BUILD_STAGE/native-tmp"
TMPDIR="$BUILD_STAGE/native-tmp" "$GODOT_BIN" --headless --log-file "$PWD/build/logs/native.log" \
    --path "$PWD" --export-release macOS "$BUILD_STAGE/Poem.zip" > "$PWD/build/logs/native-output.log" 2>&1 &
NATIVE_PID=$!
GODOT_BIN="$GODOT_BIN" python3 scripts/pack_web.py
node tests/test_web_loading.cjs
node tests/test_web_score.cjs
GODOT_BIN="$GODOT_BIN" python3 scripts/test_local.py export
if ! wait "$NATIVE_PID"; then
    NATIVE_PID=""
    printf '%s\n' 'macOS export failed. See build/logs/native-output.log.' >&2
    exit 1
fi
NATIVE_PID=""

python3 - "$BUILD_STAGE" <<'PY'
from pathlib import Path
from sys import argv
from zipfile import ZipFile, ZIP_DEFLATED

stage = Path(argv[1])
with ZipFile(stage / 'Poem-Web.zip', 'w', ZIP_DEFLATED, compresslevel=3) as archive:
    for path in sorted(Path('build/web').iterdir()):
        if path.is_file():
            archive.write(path, path.name)
    archive.writestr('PLAY.txt', 'Extract this folder and run: python3 -m http.server 8060\nThen open http://localhost:8060 in a desktop browser.\n')

required_files = {
    'Poem.zip': {'Poem.app/Contents/MacOS/Poem', 'Poem.app/Contents/Resources/Poem.pck'},
    'Poem-Web.zip': {'PLAY.txt', 'index.html', 'index.js', 'index.pck', 'index.wasm.gz'},
}
for name, required in required_files.items():
    with ZipFile(stage / name) as archive:
        missing = required.difference(archive.namelist())
        if missing:
            raise SystemExit(f'{name} is missing: {", ".join(sorted(missing))}')
        damaged = archive.testzip()
        if damaged:
            raise SystemExit(f'{name} contains a damaged file: {damaged}')
PY
if [[ "$(uname -s)" == "Darwin" ]]; then
    ditto -x -k "$BUILD_STAGE/Poem.zip" "$BUILD_STAGE/signed"
    codesign --verify --strict "$BUILD_STAGE/signed/Poem.app"
fi
mv "$BUILD_STAGE/Poem.zip" build/native/Poem.zip
mv "$BUILD_STAGE/Poem-Web.zip" build/Poem-Web.zip
printf 'Local browser and macOS builds are ready in build/.\n'
