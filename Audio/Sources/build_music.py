"""Music of FirstGame (K74, user 17.12.2026: "Musik, mach alles neu", only pieces with a free licence, made by people).

Every track is a piece by Kevin MacLeod (incompetech.com), licence Creative Commons Attribution 4.0. The game names
each one in the title menu (Music.CREDITS in godot/scripts/view/music.gd); this table and that list must match (check).

  python Audio/Sources/build_music.py build [KEY ...]   # download (cache outside Git), level to -16 LUFS, godot/assets/music/<key>.ogg
  python Audio/Sources/build_music.py check             # every track has its file and its credit line in the game

Own pieces come from tests/tools/musik/lied.py.
"""
from pathlib import Path
import os, subprocess, sys, urllib.parse, urllib.request

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'godot' / 'assets' / 'music'
CREDITS = ROOT / 'godot/scripts/view/music.gd'
CACHE = Path(os.environ.get('LOCALAPPDATA', str(Path.home()))) / 'FirstGame-Work' / 'music-cache'
URL = 'https://incompetech.com/music/royalty-free/mp3-royaltyfree/{}.mp3'
# resource key, piece, where it plays
TRACKS = [
    ('title', 'Crusade', 'Titelmenue'),
    ('wald', 'Willow and the Light', 'Wald'),
    ('tempel', 'Temple of the Manes', 'Tempel'),
    ('schrein', 'Shadowlands 1 - Horizon', 'Versunkener Tempel'),
    ('nebelgrat', 'Lord of the Land', 'Burg Nebelgrat'),
    ('goldstadt', 'Finding the Balance', 'Goldene Stadt'),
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


def build(only) -> None:
    for key, title, _ in TRACKS:
        if only and key not in only:
            continue
        ogg = OUT / (key + '.ogg')
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', str(fetch(title)), '-vn', '-af', f'loudnorm=I={LUFS}:TP=-1.5:LRA=11',
                        '-ar', '44100', '-ac', '2', '-c:a', 'libvorbis', '-q:a', '4', str(ogg)], check=True)
        print(f'{key}: {title} ({ogg.stat().st_size // 1024} KB)')


def check() -> int:
    code = CREDITS.read_text(encoding='utf-8')
    bad = [f'{key}: no Ogg' for key, _, _ in TRACKS if not (OUT / (key + '.ogg')).exists()]
    bad += [f'{key}: "{title}" missing in the credits' for key, title, _ in TRACKS if f'"{title}"' not in code]
    print('Musik: ' + ('PASS' if not bad else 'FAIL | ' + '; '.join(bad)))
    return 1 if bad else 0


if __name__ == '__main__':
    if sys.argv[1:2] == ['build']:
        build(sys.argv[2:])
    else:
        sys.exit(check())
