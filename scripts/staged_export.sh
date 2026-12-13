set -euo pipefail
BUILD_STAGE="$PWD/build/.poem-release-stage"
[[ ! -L "$BUILD_STAGE" && -f "$BUILD_STAGE/.poem-build-stage" ]]
GODOT_BIN="${GODOT_BIN:-godot}"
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
mkdir -p build/web build/native build/logs
touch build/.gdignore
"$GODOT_BIN" --headless --log-file "$PWD/build/logs/import.log" --path "$PWD" --editor --import
"$GODOT_BIN" --headless --log-file "$PWD/build/logs/model-catalog.log" --path "$PWD" --script scripts/check_combat_models.gd
if [[ "${1:-}" != "--export-only" ]]; then
    GODOT_BIN="$GODOT_BIN" python3 scripts/test_local.py "$@"
fi
"$GODOT_BIN" --headless --log-file "$PWD/build/logs/web.log" --path "$PWD" --export-release Web

# Give the macOS exporter its own writable bundle directory. Both ZIPs stay
# staged until the smoke checks and archive verification succeed.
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
