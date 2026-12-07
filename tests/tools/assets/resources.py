"""Remove or rename GameMaker resources consistently: folder, .yy, project file, room order, IDE order file.

GameMaker must be closed while this runs: an open IDE writes its old resource list back on exit
(docs/HANDOFF.md, known risks).

  python tests/tools/assets/resources.py remove sprites/spr_old objects/ObjectOld rooms/RoomOld
  python tests/tools/assets/resources.py rename scripts/old_name new_name
  python tests/tools/assets/resources.py --dry remove ...      only list what would happen

Removing does not check whether something still uses the resource: run tests/tools/assets/usage_audit.py first.
Renaming changes the resource itself and every reference to it in .yy files and the project file; references in
code are the caller's job (a script resource's name is not an identifier in GML, objects and sprites are).
"""
from __future__ import annotations

import argparse
import re
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
KINDS = ('sprites', 'objects', 'rooms', 'scripts', 'sounds', 'tilesets', 'shaders', 'fonts')
ORDER = ROOT / 'FirstGame.resource_order'


def _text(p: Path) -> str:
    return p.read_text(encoding='utf-8-sig')


def _entry_re(kind: str, name: str) -> re.Pattern:
    """One line of the resource list of the project file, the room order or the IDE order file."""
    return re.compile(r'^[^\n]*"path":"%s/%s/%s\.yy"[^\n]*\n' % (kind, re.escape(name), re.escape(name)), re.M)


def remove(kind: str, name: str, dry: bool = False) -> list[str]:
    done = []
    folder = ROOT / kind / name
    if not folder.is_dir():
        raise SystemExit(f'{kind}/{name}: no such resource folder')
    for p in (ROOT / 'FirstGame.yyp', ORDER):
        if not p.exists():
            continue
        s = _text(p); t, n = _entry_re(kind, name).subn('', s)
        if n:
            done.append(f'{p.name}: {n} entr{"y" if n == 1 else "ies"}')
            if not dry:
                p.write_text(t, encoding='utf-8')
    if not dry:
        shutil.rmtree(folder)
    done.append(f'{kind}/{name}/ deleted')
    return done


def rename(kind: str, old: str, new: str, dry: bool = False) -> list[str]:
    src, dst = ROOT / kind / old, ROOT / kind / new
    if not src.is_dir():
        raise SystemExit(f'{kind}/{old}: no such resource folder')
    if dst.exists():
        raise SystemExit(f'{kind}/{new}: already exists')
    done = []
    ref = re.compile(r'"name":"%s","path":"%s/%s/%s\.yy"' % (re.escape(old), kind, re.escape(old), re.escape(old)))
    new_ref = f'"name":"{new}","path":"{kind}/{new}/{new}.yy"'
    files = [ROOT / 'FirstGame.yyp', ORDER] + [p for k in KINDS for p in (ROOT / k).glob('*/*.yy')]
    for p in files:
        if not p.exists():
            continue
        s = _text(p); t = ref.sub(new_ref, s)
        # multi-line form used inside .yy files: "name":"X",\n    "path":"kind/X/X.yy"
        t = re.sub(r'("name":")%s(",\s*"path":"%s/)%s/%s(\.yy")' % (re.escape(old), kind, re.escape(old), re.escape(old)),
                   r'\g<1>%s\g<2>%s/%s\g<3>' % (new, new, new), t)
        # IDE order file: {"name":"X","order":3,"path":"kind/X/X.yy",}
        t = re.sub(r'("name":")%s(","order":\d+,"path":"%s/)%s/%s(\.yy")' % (re.escape(old), kind, re.escape(old), re.escape(old)),
                   r'\g<1>%s\g<2>%s/%s\g<3>' % (new, new, new), t)
        if p.parent == src:
            # the resource's own file names itself several times: resource and sequence (%Name and name) and, in a
            # sprite, the path of every frame keyframe
            t = re.sub(r'("(?:%%Name|name)":")%s(")' % re.escape(old), r'\g<1>%s\g<2>' % new, t)
            t = t.replace('"%s/%s/%s.yy"' % (kind, old, old), '"%s/%s/%s.yy"' % (kind, new, new))
        if t != s:
            done.append(str(p.relative_to(ROOT)).replace('\\', '/'))
            if not dry:
                p.write_text(t, encoding='utf-8')
    if not dry:
        src.rename(dst)
        for ext in ('.yy', '.gml'):
            f = dst / (old + ext)
            if f.exists():
                f.rename(dst / (new + ext))
    done.append(f'{kind}/{old} -> {kind}/{new}')
    return done


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--dry', action='store_true')
    ap.add_argument('action', choices=('remove', 'rename'))
    ap.add_argument('items', nargs='+')
    a = ap.parse_args()
    if a.action == 'rename':
        if len(a.items) != 2:
            raise SystemExit('rename takes kind/old_name and new_name')
        kind, old = a.items[0].split('/')
        for line in rename(kind, old, a.items[1], a.dry):
            print(line)
        return 0
    for item in a.items:
        kind, name = item.strip('/').split('/')
        if kind not in KINDS:
            raise SystemExit(f'{item}: unknown kind')
        print(item + ': ' + '; '.join(remove(kind, name, a.dry)))
    return 0


if __name__ == '__main__':
    sys.exit(main())
