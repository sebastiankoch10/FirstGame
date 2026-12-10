#!/usr/bin/env python3
"""Effect rules (user decision 05./06.12.2026, docs/Design/Visuelles Leitbild & Animation.md 8.3): static check, no build.

FAIL on anything outside the exception list (tests/tools/vfx/effect_exceptions.json):
  shapes   effect shapes drawn by code: drawing primitives and the pixel helpers (vfx_px ...), counted per function;
  scales   sprites drawn with a size that is not 1 (draw_sprite_ext with another scale, stretched and positioned
           draws), counted per function; the helpers of the technique sheets take no size at all (scripts/technique_fx);
  sprites  old painted effect sprites: references in the code and resources under sprites/;
  macros   the scale macros of the effect sheets must be 1.
Every exception carries a status:
  "bleibt"            no effect shape (hit geometry, shadow, bar, marker, light, weather, figure, world, menu);
  "wartet auf Codex"  the shape is ordered (FirstGame_ArtPack/vfx/AUFTRAG_CODEX_EFFEKTE_RAUM_2026-12.md);
  "Einbau offen"      Codex delivered the shape, the game still draws the old picture (docs/Bugs & Ideen.md);
  "Technik (Claude)"  a technique Claude designs and builds itself (user 09.12.2026, AGENTS.md "Arbeitsteilung mit Codex"):
                      the forms and elements as pixel swarms, each look approved on a concept image first
and the number of calls the function may hold. More calls than listed, or a function that is not listed, fails.
Scripts under "ui_scripts" (menus, HUD) are skipped as a whole.

  python tests/tools/vfx/effect_rules.py            check (exit 1 on FAIL)
  python tests/tools/vfx/effect_rules.py --list     the exceptions by status
  python tests/tools/vfx/effect_rules.py --update   lower the counts to the code and drop entries that are gone (adds nothing)
  python tests/tools/vfx/effect_rules.py --dump     the findings of the code as JSON (to build the list)
"""
import argparse, io, json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
LIST = Path(__file__).with_name('effect_exceptions.json')
STATUS = ('bleibt', 'wartet auf Codex', 'Einbau offen', 'Technik (Claude)')
PRIM = re.compile(r'\b(?:draw_circle|draw_ellipse|draw_line|draw_line_width|draw_rectangle|draw_triangle|draw_roundrect|'
                  r'draw_primitive_begin|draw_point|draw_arrow)(?:_color|_colour|_ext)?\s*\(')
PIXEL = re.compile(r'\b(?:vfx_px|vfx_pixel_ring|vfx_pixel_shard|vfx_pixel_streak|vfx_pixel_line|hzd_px|hzd_seg|hzd_stroke)\s*\(')
SPRITE = re.compile(r'\b(draw_sprite_ext|draw_sprite_general|draw_sprite_stretched|draw_sprite_stretched_ext|draw_sprite_pos|'
                    r'draw_sprite_part_ext|draw_sprite_tiled_ext)\s*\(')
# scale arguments of the sprite draws (None: every call counts, the size is always free)
SCALE_ARGS = {'draw_sprite_ext': (4, 5), 'draw_sprite_part_ext': (8, 9), 'draw_sprite_tiled_ext': (4, 5), 'draw_sprite_general': (10, 11),
              'draw_sprite_stretched': None, 'draw_sprite_stretched_ext': None, 'draw_sprite_pos': None}
UNIT = re.compile(r'^[+-]?1(?:\.0*)?$')
OLD = ('spr_v2_fx', 'spr_class_fx', 'spr_dragon_fx', 'spr_bv2_swamp_fx', 'spr_bv2_twins_fx', 'spr_bv2_fire_projectile',
       'spr_bv2_ice_projectile', 'spr_fg_firebolt', 'spr_fg_icebolt', 'spr_comp_')
# scale macros of the effect sheets (removed 06.12.2026; they fail if they come back with another value than 1)
MACROS = {'TECH_SCALE': 'scripts/technique_fx/technique_fx.gml'} # the boards of scripts/attack_fx are gone since 10.12.2026
FUNC = re.compile(r'^function\s+([A-Za-z0-9_]+)\s*\(', re.M)


def strip_comments(t):
    """Blank out comments (same length, so positions and lines stay) and keep strings."""
    out, i, n = [], 0, len(t)
    while i < n:
        c = t[i]
        if c == '"':
            j = i + 1
            while j < n and t[j] != '"' and t[j] != '\n':
                j += 2 if t[j] == '\\' else 1
            out.append(t[i:j + 1]); i = j + 1
        elif t.startswith('//', i):
            j = t.find('\n', i); j = n if j < 0 else j
            out.append(' ' * (j - i)); i = j
        elif t.startswith('/*', i):
            j = t.find('*/', i); j = n if j < 0 else j + 2
            out.append(''.join(ch if ch == '\n' else ' ' for ch in t[i:j])); i = j
        else:
            out.append(c); i += 1
    return ''.join(out)


def call_args(t, i):
    """Arguments of the call whose opening parenthesis ends at i."""
    depth, out, cur = 0, [], ''
    while i < len(t):
        c = t[i]
        if c in '([{':
            depth += 1
        elif c in ')]}':
            if depth == 0:
                out.append(cur.strip()); return out
            depth -= 1
        if c == ',' and depth == 0:
            out.append(cur.strip()); cur = ''
        else:
            cur += c
        i += 1
    return out


def units():
    """(key, script, body) for every function of every script and every object event."""
    for p in sorted((ROOT / 'scripts').glob('*/*.gml')):
        t = strip_comments(io.open(p, encoding='utf-8', errors='replace').read())
        ms = list(FUNC.finditer(t))
        if ms and t[:ms[0].start()].strip():
            yield f'{p.parent.name}.<kopf>', p.parent.name, t[:ms[0].start()]
        if not ms:
            yield f'{p.parent.name}.<kopf>', p.parent.name, t
        for i, m in enumerate(ms):
            yield f'{p.parent.name}.{m.group(1)}', p.parent.name, t[m.start():ms[i + 1].start() if i + 1 < len(ms) else len(t)]
    for p in sorted((ROOT / 'objects').glob('*/*.gml')):
        yield f'{p.parent.name}/{p.stem}', p.parent.name, strip_comments(io.open(p, encoding='utf-8', errors='replace').read())


def scan():
    shapes, scales, sprites = {}, {}, {}
    for key, script, body in units():
        n = len(PRIM.findall(body)) + len(PIXEL.findall(body))
        if n:
            shapes[key] = n
        s = 0
        for m in SPRITE.finditer(body):
            idx = SCALE_ARGS[m.group(1)]
            a = call_args(body, m.end())
            if idx is None or any(len(a) <= k or not UNIT.match(a[k]) for k in idx):
                s += 1
        if s:
            scales[key] = s
        for o in OLD:
            c = len(re.findall(r'\b' + re.escape(o), body))
            if c:
                sprites.setdefault(o, {})[key] = c
    res = {}
    for o in OLD:
        found = sorted(d.name for d in (ROOT / 'sprites').iterdir() if d.name.startswith(o))
        if found:
            res[o] = found
    macros = {}
    for name, rel in MACROS.items():
        m = re.search(r'#macro\s+' + name + r'\s+(\S+)', io.open(ROOT / rel, encoding='utf-8', errors='replace').read())
        if m:
            macros[name] = m.group(1)
    return dict(shapes=shapes, scales=scales, sprites=sprites, resources=res, macros=macros)


def check(found, exc, update=False):
    ui = set(exc.get('ui_scripts', {}))
    fails, notes = [], []
    for kind, word in (('shapes', 'per Code gezeichnete Form'), ('scales', 'Sprite mit freiem Massstab')):
        listed = exc.setdefault(kind, {})
        for key, n in sorted(found[kind].items()):
            if key.split('.')[0].split('/')[0] in ui:
                continue
            e = listed.get(key)
            if e is None:
                fails.append(f'{kind}: {key} ({n}x {word}) steht nicht in der Ausnahmeliste')
            elif e.get('status') not in STATUS:
                fails.append(f'{kind}: {key} hat keinen gueltigen Status ({e.get("status")!r})')
            elif n > e['max']:
                fails.append(f'{kind}: {key} hat {n} statt hoechstens {e["max"]} ({word}, {e["status"]})')
            elif n < e['max']:
                notes.append(f'{kind}: {key} nur noch {n} statt {e["max"]}')
                if update:
                    e['max'] = n
        for key in sorted(set(listed) - set(found[kind])):
            notes.append(f'{kind}: {key} zeichnet nichts mehr')
            if update:
                del listed[key]
    old = exc.setdefault('old_sprites', {})
    for prefix, where in sorted(found['sprites'].items()):
        allowed = set(old.get(prefix, {}).get('wo', []))
        for key in sorted(where):
            if key not in allowed:
                fails.append(f'sprites: {key} nutzt das alte Effekt-Sprite {prefix}*')
    for prefix, names in sorted(found['resources'].items()):
        if prefix not in old:
            fails.append(f'sprites: alte Effekt-Sprites im Projekt: {", ".join(names[:4])}{" ..." if len(names) > 4 else ""}')
    for prefix in sorted(set(old) - set(found['sprites']) - set(found['resources'])):
        notes.append(f'sprites: {prefix}* ist nicht mehr im Projekt')
        if update:
            del old[prefix]
    for name, value in sorted(found['macros'].items()):
        if not UNIT.match(value) and name not in exc.get('macros', {}):
            fails.append(f'macros: {name} ist {value}, muss 1 sein')
    return fails, notes


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--list', action='store_true'); ap.add_argument('--update', action='store_true'); ap.add_argument('--dump', action='store_true')
    a = ap.parse_args()
    found = scan()
    if a.dump:
        print(json.dumps(found, indent=1, ensure_ascii=False)); return 0
    exc = json.loads(LIST.read_text(encoding='utf-8')) if LIST.exists() else {}
    if a.list:
        for st in STATUS:
            rows = [(kind, k, e) for kind in ('shapes', 'scales') for k, e in sorted(exc.get(kind, {}).items()) if e.get('status') == st]
            rows += [('sprites', k, e) for k, e in sorted(exc.get('old_sprites', {}).items()) if e.get('status') == st]
            print(f'== {st}: {len(rows)}')
            for kind, k, e in rows:
                print(f'  {kind:7s} {k:52s} {e.get("grund", "")}')
        return 0
    fails, notes = check(found, exc, a.update)
    if a.update:
        LIST.write_text(json.dumps(exc, indent=1, ensure_ascii=False) + '\n', encoding='utf-8')
    n = {st: sum(1 for kind in ('shapes', 'scales') for e in exc.get(kind, {}).values() if e.get('status') == st) for st in STATUS}
    for line in fails:
        print('FAIL ' + line)
    for line in notes[:12]:
        print('Hinweis ' + line)
    if len(notes) > 12:
        print(f'Hinweis ... und {len(notes) - 12} weitere (--update zieht die Liste nach)')
    print(f"Effektregeln: {'FAIL' if fails else 'PASS'} | {len(fails)} Verstoesse | Ausnahmen: " + ', '.join(f'{v} {k}' for k, v in n.items()))
    return 1 if fails else 0


if __name__ == '__main__':
    sys.exit(main())
