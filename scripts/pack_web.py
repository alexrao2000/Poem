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
from web_loading import decorate_loader, replace_once


def pack_score(project, root):
    """Keep lossless stems separate so a battle loads only its own theme."""
    source = (project / 'web/score.js').read_bytes()
    version = hashlib.sha256(source)
    profiles = json.loads((project / 'assets/audio/themes.json').read_text())['profiles']
    for profile in profiles:
        for arrangement, stem in profile['arrangements'].items():
            wav_path = project / stem['path'].removeprefix('res://')
            with wave.open(str(wav_path)) as wav:
                if (wav.getnframes(), wav.getframerate(), wav.getnchannels()) != (
                    profile['frames'], profile['sample_rate'], profile['channels'],
                ):
                    raise ValueError(f'Score loop format disagrees with themes.json: {wav_path}')
            version.update(wav_path.read_bytes())
            target = root / f"index.score-{profile['id']}-{arrangement}.flac"
            temporary = target.with_suffix('.tmp')
            subprocess.run([
                os.environ.get('FFMPEG_BIN', 'ffmpeg'), '-v', 'error', '-nostdin', '-y',
                '-i', str(wav_path), '-c:a', 'flac', '-f', 'flac', str(temporary),
            ], check=True)
            temporary.replace(target)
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
