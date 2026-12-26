"""Fast static checks of documentation and sources (seconds, no Godot, no AI).

  python tests/tools/vault_check.py            all checks, exit 1 on a failure

Checks:
  1. Every note under docs/ (except .obsidian) has frontmatter with tags and updated.
  2. No broken [[wiki links]]; every note is reachable from docs/00_Index.md.
  3. The generated and hand-kept sources agree: source art paths (art_paths.py), floor plans of the 3D worlds
     (build_grundriss.py), talent net (talent_net.py), texts of the story (build_story.py), pieces of the interface
     (ui_kit.py), recorded sounds (build_recorded_sfx.py) and music (build_music.py).
  4. docs/HANDOFF.md is short enough: the SessionStart hook passes at most 10000 characters on, a longer note
     reaches a new session only as a preview of its first lines.
"""
from __future__ import annotations

import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DOCS = ROOT / 'docs'
HANDOFF_MAX = 6000  # characters; leaves room for paragraphs that parallel sessions add before a merge
LINK = re.compile(r'\[\[([^\]|#]+)(?:#[^\]|]*)?(?:\|[^\]]*)?\]\]')

CHECKS = [['tests/tools/assets/art_paths.py', '--check'], ['tests/tools/world3d/build_grundriss.py', '--check'],
          ['tests/tools/godot/talent_net.py', '--check'], ['tests/tools/godot/build_story.py', 'check'],
          ['tests/tools/ui/ui_kit.py', '--check'], ['Audio/Sources/build_recorded_sfx.py', 'check'],
          ['Audio/Sources/build_music.py', 'check']]


def notes() -> dict[str, Path]:
    return {p.stem: p for p in DOCS.rglob('*.md') if '.obsidian' not in p.parts}


def run(args: list[str]) -> tuple[int, str]:
    r = subprocess.run([sys.executable, *args], cwd=ROOT, capture_output=True, text=True, encoding='utf-8', errors='replace')
    return r.returncode, (r.stdout + r.stderr).strip()


def main() -> int:
    fails = []
    ns = notes(); text = {k: p.read_text(encoding='utf-8-sig') for k, p in ns.items()}
    index_links: set[str] = set()
    for name, t in text.items():
        m = re.match(r'---\r?\n(.*?)\r?\n---\r?\n', t, re.S)  # a closing line is required (an open block swallows the note)
        fm = m.group(1) if m and not re.search(r'^#', m.group(1), re.M) else ''
        if 'tags:' not in fm or not re.search(r'updated:\s*\S+', fm):
            fails.append(f'Frontmatter (tags, updated) fehlt: {ns[name].relative_to(ROOT)}')
        links = {l.strip() for l in LINK.findall(t)}
        for l in sorted(links):
            if l not in ns:
                fails.append(f'Kaputter Link [[{l}]] in {ns[name].relative_to(ROOT)}')
        if name == '00_Index':
            index_links = links
    for name in sorted(ns):
        if name != '00_Index' and name not in index_links and '_export' not in ns[name].parts:  # only the newest snapshot is linked
            fails.append(f'Nicht im Index verlinkt: {ns[name].relative_to(ROOT)}')
    size = len(text.get('HANDOFF', ''))
    if size > HANDOFF_MAX:
        fails.append(f'HANDOFF zu lang: {size} Zeichen, erlaubt {HANDOFF_MAX}. Einzelheiten in Systemnotiz und LOG verschieben')
    for args in CHECKS:
        code, out = run(args)
        if code:
            fails.append(' '.join(args) + ': ' + out[-300:])
    for f in fails:
        print('FAIL ' + f)
    print(f'DOCS {"FAIL" if fails else "PASS"}: {len(ns)} Notizen, {len(fails)} Fehler')
    return 1 if fails else 0


if __name__ == '__main__':
    raise SystemExit(main())
