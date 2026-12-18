"""Music of FirstGame (K74, user 17.12.2026: "Musik, mach alles neu", only pieces with a free licence, made by people).

Every track is a piece by Kevin MacLeod (incompetech.com), licence Creative Commons Attribution 4.0. The game names
each one in the title menu (music_credits in scripts/audio_manager); this table and that list must match (--check).

  python Audio/Sources/build_music.py build   # download (cache outside Git), level to -16 LUFS, Ogg, write sounds/mus_fg_*
  python Audio/Sources/build_music.py check   # every track has its resource and its credit line in the game

The resources still have to be registered in FirstGame.yyp (IDE folder Audio/Music) by whoever adds a track.
"""
from pathlib import Path
import json, os, subprocess, sys, urllib.parse, urllib.request

ROOT = Path(__file__).resolve().parents[2]
CACHE = Path(os.environ.get('LOCALAPPDATA', str(Path.home()))) / 'FirstGame-Work' / 'music-cache'
URL = 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/{}.mp3'
# resource key, piece, where it plays
TRACKS = [
    ('title', 'Crusade', 'Titelmenue'),
    ('wald', 'Willow and the Light', 'Wald'),
    ('tempel', 'Temple of the Manes', 'Tempel'),
    ('schrein', 'Shadowlands 1 - Horizon', 'Versunkener Tempel'),
    ('nebelgrat', 'Lord of the Land', 'Burg Nebelgrat'),
    ('boss_a', 'Clash Defiant', 'Bosskampf (abwechselnd)'),
    ('boss_b', 'Volatile Reaction', 'Bosskampf (abwechselnd)'),
    ('endboss', 'Five Armies', 'Endboss'),
]
LUFS = -16


def fetch(title: str) -> Path:
    CACHE.mkdir(parents=True, exist_ok=True)
    out = CACHE / (title + '.mp3')
    if not out.exists():
        req = urllib.request.Request(URL.format(urllib.parse.quote(title)), headers={'User-Agent': 'Mozilla/5.0'})
        with urllib.request.urlopen(req, timeout=120) as r:
            out.write_bytes(r.read())
    return out


def duration(path: Path) -> float:
    r = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', str(path)],
                       capture_output=True, text=True, check=True)
    return float(r.stdout.strip())


def yy(name: str, seconds: float) -> str:
    data = {'$GMSound': 'v2', '%Name': name, 'audioGroupId': {'name': 'audiogroup_default', 'path': 'audiogroups/audiogroup_default'},
            'bitDepth': 1, 'channelFormat': 1, 'compression': 3, 'compressionQuality': 6, 'conversionMode': 0,
            'duration': round(seconds, 4), 'exportDir': '', 'name': name, 'parent': {'name': 'Music', 'path': 'folders/Audio/Music.yy'},
            'preload': False, 'resourceType': 'GMSound', 'resourceVersion': '2.0', 'sampleRate': 44100,
            'soundFile': name + '.ogg', 'volume': 1.0}
    lines = ['{']
    for k, v in data.items():
        if isinstance(v, dict):
            lines.append(f'  "{k}":{{')
            lines += [f'    "{a}":{json.dumps(b)},' for a, b in v.items()]
            lines.append('  },')
        else:
            lines.append(f'  "{k}":{json.dumps(v)},')
    return '\n'.join(lines) + '\n}'


def build() -> None:
    for key, title, _ in TRACKS:
        name = 'mus_fg_' + key
        src = fetch(title)
        folder = ROOT / 'sounds' / name
        folder.mkdir(parents=True, exist_ok=True)
        ogg = folder / (name + '.ogg')
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(src), '-vn', '-af', f'loudnorm=I={LUFS}:TP=-1.5:LRA=11',
                        '-ar', '44100', '-ac', '2', '-c:a', 'libvorbis', '-q:a', '4', str(ogg)], check=True)
        (folder / (name + '.yy')).write_text(yy(name, duration(ogg)), encoding='utf-8')
        print(f'{name}: {title} ({duration(ogg):.1f} s, {ogg.stat().st_size // 1024} KB)')


def check() -> int:
    gml = (ROOT / 'scripts/audio_manager/audio_manager.gml').read_text(encoding='utf-8')
    bad = []
    for key, title, _ in TRACKS:
        name = 'mus_fg_' + key
        if not (ROOT / 'sounds' / name / (name + '.ogg')).exists():
            bad.append(f'{name}: no Ogg')
        if f'"{title}"' not in gml:
            bad.append(f'{name}: "{title}" missing in music_credits')
    print('Musik: ' + ('PASS' if not bad else 'FAIL | ' + '; '.join(bad)))
    return 1 if bad else 0


if __name__ == '__main__':
    cmd = sys.argv[1] if len(sys.argv) > 1 else 'check'
    if cmd == 'build':
        build()
    else:
        sys.exit(check())
