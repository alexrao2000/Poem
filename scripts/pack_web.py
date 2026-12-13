"""Pack the engine and lossless splash for ordinary static hosting.
The loader decompresses to a WASM Response before Godot instantiates it.
Run after every Godot Web export.
"""
from pathlib import Path
import gzip
import hashlib
import json
import os
import subprocess
import wave
from tempfile import TemporaryDirectory
from web_loading import decorate_loader, replace_once

SCORE_CACHE_FORMAT = 1


def pack_score(project, root):
    """Keep lossless stems separate so a battle loads only its own theme."""
    source = (project / 'web/score.js').read_bytes()
    version = hashlib.sha256(source)
    profiles = json.loads((project / 'assets/audio/themes.json').read_text())['profiles']
    cache_path = root.parent / '.web-score-cache.json'
    try:
        cache = json.loads(cache_path.read_text())
    except (OSError, ValueError):
        cache = {}
    cached = cache.get('files', {}) if isinstance(cache, dict) and cache.get('format') == SCORE_CACHE_FORMAT else {}
    if not isinstance(cached, dict):
        cached = {}
    current = {}
    with TemporaryDirectory(prefix='.pack-score-', dir=root.parent) as stage:
        stage = Path(stage)
        for profile in profiles:
            for arrangement, stem in profile['arrangements'].items():
                wav_path = project / stem['path'].removeprefix('res://')
                with wave.open(str(wav_path)) as wav:
                    if (wav.getnframes(), wav.getframerate(), wav.getnchannels()) != (
                        profile['frames'], profile['sample_rate'], profile['channels'],
                    ):
                        raise ValueError(f'Score loop format disagrees with themes.json: {wav_path}')
                pcm = wav_path.read_bytes()
                version.update(pcm)
                source_hash = hashlib.sha256(pcm).hexdigest()
                target = root / f"index.score-{profile['id']}-{arrangement}.flac"
                record = cached.get(target.name)
                output_hash = hashlib.sha256(target.read_bytes()).hexdigest() if target.is_file() else ''
                if not output_hash or record != [source_hash, output_hash]:
                    temporary = stage / target.name
                    subprocess.run([
                        os.environ.get('FFMPEG_BIN', 'ffmpeg'), '-v', 'error', '-nostdin', '-y',
                        '-i', str(wav_path), '-c:a', 'flac', '-f', 'flac', str(temporary),
                    ], check=True)
                    output_hash = hashlib.sha256(temporary.read_bytes()).hexdigest()
                current[target.name] = [source_hash, output_hash]
        for encoded in stage.glob('index.score-*.flac'):
            encoded.replace(root / encoded.name)
        for retired in root.glob('index.score-*.flac'):
            if retired.name not in current and (retired.is_file() or retired.is_symlink()):
                retired.unlink()
        manifest = stage / cache_path.name
        manifest.write_text(json.dumps({'format': SCORE_CACHE_FORMAT, 'files': current}))
        manifest.replace(cache_path)
    (root / 'index.score.js').write_bytes(source)
    return version.hexdigest()[:16]


project=Path(__file__).resolve().parents[1]
root=project/'build/web'
wasm=root/'index.wasm'
if wasm.exists():
    (root/'index.wasm.gz').write_bytes(gzip.compress(wasm.read_bytes(),compresslevel=9,mtime=0))
    wasm.unlink()
html=root/'index.html'
s=html.read_text()
shim='''<script>
// Keep the official Godot loader; adapt only its engine download.
const originalFetch = window.fetch.bind(window);
window.fetch = async function(input, init) {
 const raw = typeof input === 'string' ? input : input.url;
 const url = new URL(raw, location.href);
 if (url.origin === location.origin && url.pathname.endsWith('/index.wasm')) {
   const response = await originalFetch(url.href + '.gz', init);
   if (!response.ok) throw new Error('Engine download failed: ' + response.status);
   return new Response(response.body.pipeThrough(new DecompressionStream('gzip')),
     {headers: {'Content-Type':'application/wasm'}});
 }
 return originalFetch(input, init);
};
</script>'''
if 'const originalFetch' not in s:s=s.replace('<script src="index.js"></script>',shim+'\n<script src="index.js"></script>')
source=decorate_loader(s)
version=pack_score(project, root)
script=f'<script src="index.score.js?v={version}"></script>'
if 'src="index.score.js?' in source:
    source=replace_once(source, r'<script src="index\.score\.js\?v=[0-9a-f]+"></script>', script)
else:
    source=replace_once(source, r'<script src="index\.js"></script>', script+'\n<script src="index.js"></script>')
splash=root/'index.png'
cover=root/'index.splash.webp'
if splash.is_file() or not cover.is_file():
    logs=root.parent/'logs'
    logs.mkdir(exist_ok=True)
    subprocess.run([
        os.environ.get('GODOT_BIN', 'godot'), '--headless', '--path', str(project),
        '--log-file', str(logs/'web-splash.log'), '--script', str(project/'web/encode-splash.gd'),
        '--', 'res://assets/art/title-dawn-v1.png', str(cover),
    ], check=True)
if not cover.is_file():raise FileNotFoundError(cover)
html.write_text(source)
splash.unlink(missing_ok=True)
