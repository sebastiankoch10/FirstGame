"""Talent net of every class (user 09.12.2026: "ein richtiger Baum wie in Path of Exile 2"; built 15.12.2026).

One talent point buys one node. A talent with several ranks (scripts/talents, talent_definitions) becomes as many
nodes of equal value; a large node keeps its medallion for the first rank, every further rank is a medium node beside
it (a leaf: it hangs on its medallion only). A node can be learned when it touches the compass or a learned node; the
large nodes keep their order (hits 2-3, then 4-6, then Ladung, then 7-9: talent_net_need in GML).

This tool is the source of the net: topology and places in map units around the compass. It checks the net against
the talents of the game and writes scripts/talent_net_data/talent_net_data.gml (generated, never edited by hand).
The general areas are the same for every class; only the class crown above the compass and the class foot below it
differ.

  python tests/tools/ui/talent_net.py                 # writes the GML data
  python tests/tools/ui/talent_net.py --check         # compares the project with a fresh build (exit 1 if stale)
  python tests/tools/ui/talent_net.py --preview DIR   # one picture per class (ids written beside the nodes)
"""
from __future__ import annotations

import argparse
import math
import re
import sys
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
TALENTS = ROOT / 'scripts' / 'talents' / 'talents.gml'
OUT = ROOT / 'scripts' / 'talent_net_data' / 'talent_net_data.gml'
W, H = 920, 480          # map units of the field; the game scales them uniformly into the talent field
HUB = (0, 40)            # the compass: below the middle, the crown of the class needs the room above it
HUB_R = 46               # nothing closer to the compass than this
CLASSES = {'Sword': 's', 'Mage': 'm', 'Ranger': 'r', 'Samurai': 'k'}
SIZE_SMALL, SIZE_MID, SIZE_BIG = 0, 1, 2
RADIUS = {SIZE_SMALL: 6, SIZE_MID: 13, SIZE_BIG: 20}
CLEAR = {SIZE_SMALL: 9, SIZE_MID: 17, SIZE_BIG: 30}   # room around a node: ring and points of a large one


# ------------------------------------------------------------------ talents of the game
def read_talents():
    """{class: {talent id: (max, kind)}} for the general talents and every class, kind 'big' | 'mid' | 'small'.

    The literal entries are read from talents.gml; the per-class nodes of talent_definitions_more come from one loop
    in GML and are listed here by their suffix (checked against the GML text)."""
    text = TALENTS.read_text(encoding='utf-8')
    rx = re.compile(r'\{id:"(\w+)",tree:"(\w+)"(.*?)max:(\d+)')
    trees: dict[str, dict[str, tuple[int, str]]] = {}
    for m in rx.finditer(text):
        tid, tree, mid, mx = m.group(1), m.group(2), m.group(3), int(m.group(4))
        kind = 'big' if 'big:true' in mid else ('mid' if 'mid:true' in mid else 'small')
        trees.setdefault(tree, {})[tid] = (mx, kind)
    template = [('_edge2', 3, 'small'), ('_crit', 3, 'small'), ('_form2', 2, 'big'), ('_far', 3, 'small'),
                ('_fast', 3, 'small'), ('_form3', 2, 'big'), ('_master', 3, 'small'), ('_guard', 3, 'small'),
                ('_step', 3, 'small')]
    for suffix, _mx, _k in template:
        if f'p+"{suffix}"' not in text and suffix != '_crit':
            raise SystemExit(f'talents.gml: class template {suffix} not found; update talent_net.py')
    for cls, p in CLASSES.items():
        t = trees.setdefault(cls, {})
        for suffix, mx, kind in template:
            tid = 'r_weak' if (p == 'r' and suffix == '_crit') else p + suffix
            t[tid] = (mx, kind)
    general = trees.pop('general')
    # the template entries of the class loop are matched by the regex with tree:k.tree; drop those
    trees = {c: v for c, v in trees.items() if c in CLASSES}
    return general, trees


# ------------------------------------------------------------------ building blocks
class Net:
    def __init__(self, talents):
        self.talents = talents            # id -> (max, kind)
        self.nodes: list[dict] = []
        self.index: dict[str, int] = {}
        self.links: set[tuple[int, int]] = set()
        self.hub: set[int] = set()
        self.parts: dict[str, int] = {}

    def add(self, grp, x, y):
        if grp not in self.talents:
            raise SystemExit(f'unknown talent {grp}')
        part = self.parts.get(grp, 0) + 1
        self.parts[grp] = part
        nid = grp if part == 1 else f'{grp}/{part}'
        mx, kind = self.talents[grp]
        if part > mx:
            raise SystemExit(f'{grp}: more nodes than ranks ({mx})')
        size = SIZE_BIG if (kind == 'big' and part == 1) else (SIZE_MID if kind in ('big', 'mid') else SIZE_SMALL)
        self.index[nid] = len(self.nodes)
        self.nodes.append({'id': nid, 'grp': grp, 'part': part, 'x': round(x), 'y': round(y), 'size': size, 'kind': kind})
        return nid

    def link(self, a, b):
        if a == 'hub' or b == 'hub':
            self.hub.add(self.index[b if a == 'hub' else a])
            return
        i, j = self.index[a], self.index[b]
        if i != j:
            self.links.add((min(i, j), max(i, j)))

    def road(self, points, groups, start=None, end=None, bend=0.0):
        """Nodes of `groups` ([(talent, count)] or talent ids) evenly along the polyline `points`, first node on the
        first point and last node on the last one, each linked to the next; `start` / `end` (node id or 'hub') are
        linked to the first / last node. `bend` bows a two-point road sideways by that share of its length."""
        seq = []
        for g in groups:
            if isinstance(g, tuple):
                seq += [g[0]] * g[1]
            else:
                seq.append(g)
        pts = [tuple(p) for p in points]
        if len(pts) == 2 and bend:
            (ax, ay), (bx, by) = pts
            mx, my, ln = (ax + bx) / 2, (ay + by) / 2, math.hypot(bx - ax, by - ay)
            qx, qy = mx - (by - ay) / ln * ln * bend, my + (bx - ax) / ln * ln * bend
            pts = [(ax * (1 - u) ** 2 + 2 * qx * (1 - u) * u + bx * u * u, ay * (1 - u) ** 2 + 2 * qy * (1 - u) * u + by * u * u)
                   for u in [k / 24 for k in range(25)]]
        seg = [math.hypot(pts[k + 1][0] - pts[k][0], pts[k + 1][1] - pts[k][1]) for k in range(len(pts) - 1)]
        total = sum(seg)
        ids = []
        for n, grp in enumerate(seq):
            s = total * (n / (len(seq) - 1) if len(seq) > 1 else 0)
            k = 0
            while k < len(seg) - 1 and s > seg[k]:
                s -= seg[k]
                k += 1
            u = s / seg[k] if seg[k] else 0
            x = pts[k][0] + (pts[k + 1][0] - pts[k][0]) * u
            y = pts[k][1] + (pts[k + 1][1] - pts[k][1]) * u
            ids.append(self.add(grp, x, y))
        for a, b in zip(ids, ids[1:]):
            self.link(a, b)
        if start:
            self.link(start, ids[0])
        if end:
            self.link(ids[-1], end)
        return ids


def at(angle_deg, dist, origin=HUB):
    """Point at `dist` from `origin` in direction `angle_deg` (0 right, 90 up, screen y down)."""
    a = math.radians(angle_deg)
    return (origin[0] + math.cos(a) * dist, origin[1] - math.sin(a) * dist)


# ------------------------------------------------------------------ the general areas (same in every class)
def general_net(net: Net):
    # Kampf, upper left: two fight roads in a ring around Hinrichtung, which also leads to Ladung of the class
    net.road([(-56, 26), (-108, 4)], [('g_arms', 3)], start='hub')
    net.road([(-134, -18), (-176, -68)], [('g_arms2', 3)], start='g_arms/3')
    net.add('g_exec', -214, -98)
    net.link('g_arms2/3', 'g_exec')
    net.road([(-140, 10), (-172, 12), (-204, 6)], [('g_tempo', 3)], start='g_arms/3')
    net.road([(-238, -10), (-264, -38), (-270, -72)], [('g_tempo2', 3)], start='g_tempo/3', end='g_exec')

    # Magie, upper right: focus fans out into the spell road (up to Machtfluss, beside the crown) and the road of
    # area and pace that closes the ring through the elements; luck and critical damage lean toward Ueberleben
    net.road([(56, 26), (108, 4)], [('g_focus', 3)], start='hub')
    net.road([(134, -18), (176, -68)], [('g_spell', 3)], start='g_focus/3')
    net.road([(196, -98), (222, -124), (254, -142)], [('g_spell2', 3)], start='g_spell/3')
    net.add('g_surge', 294, -158)
    net.link('g_spell2/3', 'g_surge')
    net.road([(140, 10), (172, 12), (204, 6)], [('g_wide', 3)], start='g_focus/3')
    net.road([(236, -8), (264, -28), (290, -52)], [('g_haste', 3)], start='g_wide/3')
    net.road([(322, -72), (350, -96), (352, -130)], [('g_elem', 3)], start='g_haste/3', end='g_surge')
    net.road([(236, 30), (270, 40), (304, 42)], [('g_luck', 3)], start='g_wide/3')
    net.road([(338, 34), (368, 14), (392, -14)], [('g_critd', 3)], start='g_luck/3')
    net.link('g_critd/3', 'g_elem/2')

    # Ueberleben, lower right: armour road outside, life road inside, Titanenkraft as the rung between them
    net.road([(50, 72), (100, 100)], [('g_vigor', 3)], start='hub')
    net.road([(132, 100), (166, 102), (200, 100)], [('g_hide', 3)], start='g_vigor/3')
    net.road([(234, 98), (268, 96), (302, 98)], [('g_wall', 3)], start='g_hide/3')
    net.road([(334, 108), (362, 124), (384, 146)], [('g_guard', 3)], start='g_wall/3')
    net.add('g_last', 418, 116)
    net.add('g_despair', 416, 178)
    net.link('g_guard/3', 'g_last')
    net.link('g_guard/3', 'g_despair')
    net.road([(112, 134), (126, 164)], [('g_mend', 2)], start='g_vigor/3')
    net.road([(150, 190), (184, 204), (220, 210)], [('g_heart', 3)], start='g_mend/2')
    net.road([(256, 210), (292, 206), (326, 200)], [('g_blood', 3)], start='g_heart/3')
    net.add('g_warbreath', 352, 214)
    net.link('g_blood/3', 'g_warbreath')
    net.road([(240, 132), (266, 156), (294, 176)], [('g_titan', 3)], start='g_wall/2', end='g_blood/2')
    net.link('g_luck/3', 'g_wall/3')

    # Bewegung, lower left: the pace road outside, roll and leap inside, the collector's road climbs the left edge
    # into Kampf
    net.road([(-50, 72), (-100, 100)], [('g_stride', 3)], start='hub')
    net.road([(-132, 100), (-166, 102), (-200, 100)], [('g_swift', 3)], start='g_stride/3')
    net.road([(-234, 98), (-268, 94), (-300, 86)], [('g_wind', 3)], start='g_swift/3')
    net.add('g_rush', -336, 76)
    net.link('g_wind/3', 'g_rush')
    net.road([(-112, 134), (-126, 164), (-148, 190)], [('g_breath', 3)], start='g_stride/3')
    net.road([(-182, 204), (-216, 210), (-250, 208)], [('g_leap', 3)], start='g_breath/3')
    net.road([(-184, 166), (-216, 158), (-246, 160)], [('g_roll', 3)], start='g_breath/3')
    net.road([(-284, 200), (-316, 188)], [('g_scav', 2)], start='g_leap/3')
    net.road([(-348, 170), (-374, 146), (-392, 116)], [('g_magnet', 3)], start='g_scav/2')
    net.road([(-402, 82), (-404, 48)], [('g_land', 2)], start='g_magnet/3')
    net.road([(-398, 14), (-376, -16), (-326, -36)], [('g_glide', 3)], start='g_land/2')
    net.link('g_glide/3', 'g_tempo2/2')
    net.link('g_roll/3', 'g_scav')
    net.link('g_rush', 'g_magnet/3')


# ------------------------------------------------------------------ the class: crown above the compass, foot below
def class_net(net: Net, cls: str):
    p = CLASSES[cls]
    first = {'s': 's_edge', 'k': 'k_edge', 'm': 'm_power', 'r': 'r_tips'}[p]
    second = {'s': 's_rhythm', 'k': 'k_rhythm', 'm': 'm_glyph', 'r': 'r_string'}[p]
    crit = 'r_weak' if p == 'r' else p + '_crit'
    core, flow, form2, form3 = p + '_core', p + '_flow', p + '_form2', p + '_form3'
    # crown: two rails from the compass to the first two large nodes and a rung between them; Ladung on the left,
    # Combo 7-9 / Finale on top. Every large node is reached on two ways (the second rail crosses to the rung, Kampf
    # leads to Ladung, the far road and Meisterschaft lead to the top). The cheapest way to every large node costs the
    # class points of the tree before the net (core 2 + 1, flow 8, Ladung 11, 7-9 15): the core hangs on the second
    # node of the first value and Ladung on the second Krit node; their third nodes are side leaves.
    net.road([at(137, 58), at(137, 92)], [(first, 2)], start='hub')
    net.add(core, -104, -58)
    net.link(first + '/2', core)
    net.add(first, -88, -12)                             # side leaf towards Kampf (the class name stands at the middle)
    net.link(first + '/2', first + '/3')
    net.road([at(43, 58), at(43, 102)], [(second, 3)], start='hub')
    net.add(flow, 104, -58)
    net.link(second + '/3', flow)
    net.road([(-54, -86), (0, -98), (54, -86)], [(p + '_edge2', 3)], start=core, end=flow)
    net.link(second + '/3', p + '_edge2/3')
    net.add(core, -88, -116)                             # rank 2: hit 3, inside the crown beside its medallion
    net.link(core, core + '/2')
    net.road([(-132, -96), (-162, -128)], [(crit, 2)], start=core)
    net.add(form2, -206, -158)
    net.link(crit + '/2', form2)
    net.add(crit, -126, -136)
    net.link(crit + '/2', crit + '/3')
    net.link('g_exec', form2)
    net.add(form2, -254, -180)
    net.link(form2, form2 + '/2')
    net.road([(-160, -194), (-108, -212), (-54, -214)], [(p + '_fast', 3)], start=form2)
    net.add(form3, 0, -172)
    net.link(p + '_fast/3', form3)
    net.add(form3, 50, -134)
    net.link(form3, form3 + '/2')
    net.road([(128, -92), (148, -120), (172, -146)], [(p + '_far', 3)], start=flow)
    net.road([(160, -194), (108, -212), (54, -214)], [(p + '_master', 3)], start=p + '_far/3', end=form3)
    net.link('g_spell2/2', p + '_far/3')
    # foot: life and pace of the class, then the class's own extras in an arc between them; tied into Ueberleben
    # and Bewegung
    net.road([(22, 96), (38, 124), (54, 152)], [(p + '_guard', 3)], start='hub')
    net.road([(-22, 96), (-38, 124), (-54, 152)], [(p + '_step', 3)], start='hub')
    net.link(p + '_guard/3', 'g_mend/2')
    net.link(p + '_step/3', 'g_breath/2')
    extras = {
        's': [('s_reach', 3), ('s_stance', 2)],
        'k': [('k_reach', 3), ('k_stance', 2)],
        'm': [('m_flow_cd', 3), ('m_elem', 3), ('m_ward', 2)],
        'r': [('r_eye', 2), ('r_hunt', 3), ('r_crit', 3)],
    }[p]
    n = sum(c for _, c in extras)
    pts = [(-66, 182), (0, 212), (66, 182)] if n <= 5 else [(-80, 176), (-50, 210), (0, 222), (50, 210), (80, 176)]
    net.road(pts, extras, start=p + '_step/3', end=p + '_guard/3')


def build(cls, general, trees, strict=True):
    talents = dict(general)
    talents.update(trees[cls])
    net = Net(talents)
    general_net(net)
    class_net(net, cls)
    errors = check(net)
    if errors and strict:
        raise SystemExit(f'{cls}: ' + '\n  '.join(errors))
    for e in errors:
        print(f'  {cls}: {e}')
    return net


# ------------------------------------------------------------------ checks
def check(net: Net):
    """Readable problems of a net: ranks without nodes, unreachable nodes, loose further ranks, overlaps."""
    errors = []
    for tid, (mx, _kind) in net.talents.items():
        have = net.parts.get(tid, 0)
        if have != mx:
            errors.append(f'{tid}: {have} nodes for {mx} ranks')
    adj = {i: set() for i in range(len(net.nodes))}
    for a, b in net.links:
        adj[a].add(b)
        adj[b].add(a)
    seen, todo = set(net.hub), list(net.hub)
    while todo:
        i = todo.pop()
        for j in adj[i]:
            if j not in seen:
                seen.add(j)
                todo.append(j)
    for i, n in enumerate(net.nodes):
        if i not in seen:
            errors.append(f'{n["id"]}: not connected to the compass')
        if n['kind'] == 'big' and n['part'] > 1:
            med = net.index[n['grp']]
            if adj[i] != {med} or i in net.hub:
                errors.append(f'{n["id"]}: a further rank of a large node must hang on its medallion only')
        if abs(n['x']) > W / 2 - 18 or abs(n['y']) > H / 2 - 16:
            errors.append(f'{n["id"]}: outside the field ({n["x"]}, {n["y"]})')
        if math.hypot(n['x'] - HUB[0], n['y'] - HUB[1]) < HUB_R + RADIUS[n['size']]:
            errors.append(f'{n["id"]}: too close to the compass')
        for j in range(i):
            m = net.nodes[j]
            need = CLEAR[n['size']] + CLEAR[m['size']]
            if math.hypot(n['x'] - m['x'], n['y'] - m['y']) < need:
                errors.append(f'{n["id"]} and {m["id"]} overlap')
    return errors


# ------------------------------------------------------------------ output
def gml(nets):
    out = [
        '/// Talent net of every class (user 09.12.2026, model Path of Exile 2; built 15.12.2026).',
        '/// GENERATED by tests/tools/ui/talent_net.py: change the tool and run it, never edit this file by hand.',
        '/// nodes: [node id, talent id, x, y] in map units around the field centre (x right, y down); a talent with',
        '/// several ranks has one node per rank ("<talent>", "<talent>/2", ...). links: pairs of node indices. hub: the',
        '/// nodes beside the compass, learnable first. The compass stands at TALENT_NET_HUB_X/Y. version: of the topology;',
        '/// a save with another version gets the points of the class back once (talent_load).',
        f'#macro TALENT_NET_W {W}',
        f'#macro TALENT_NET_H {H}',
        f'#macro TALENT_NET_HUB_X {HUB[0]}',
        f'#macro TALENT_NET_HUB_Y {HUB[1]}',
        'function talent_net_data(_cls) {',
        '    static D={',
    ]
    items = []
    for cls, net in nets.items():
        nodes = ','.join(f'["{n["id"]}","{n["grp"]}",{n["x"]},{n["y"]}]' for n in net.nodes)
        links = ','.join(f'[{a},{b}]' for a, b in sorted(net.links))
        hub = ','.join(str(i) for i in sorted(net.hub))
        # version of the topology (node ids and links, not the places): a save of another version gets its points back
        version = zlib.crc32(('|'.join(n['id'] for n in net.nodes) + '#' + links + '#' + hub).encode()) % 1000000007
        items.append(f'        {cls}:{{version:{version},nodes:[{nodes}],\n            links:[{links}],\n            hub:[{hub}]}}')
    out.append(',\n'.join(items))
    out += ['    };', '    return variable_struct_exists(D,_cls) ? D[$ _cls] : undefined;', '}', '']
    return '\n'.join(out)


def preview(net: Net, cls: str, path: Path):
    from PIL import Image, ImageDraw, ImageFont
    k = 2
    im = Image.new('RGB', (W * k, H * k), (9, 14, 36))
    d = ImageDraw.Draw(im)
    try:
        font = ImageFont.truetype('arial.ttf', 11)
    except OSError:
        font = ImageFont.load_default()

    def P(x, y):
        return ((x + W / 2) * k, (y + H / 2) * k)
    hx, hy = P(*HUB)
    d.ellipse([hx - 25 * k, hy - 25 * k, hx + 25 * k, hy + 25 * k], outline=(214, 170, 90), width=2)
    for a, b in net.links | {(-1, i) for i in net.hub}:
        A = HUB if a < 0 else (net.nodes[a]['x'], net.nodes[a]['y'])
        B = (net.nodes[b]['x'], net.nodes[b]['y'])
        mx, my, ln = (A[0] + B[0]) / 2, (A[1] + B[1]) / 2, math.hypot(B[0] - A[0], B[1] - A[1])
        nx, ny = -(B[1] - A[1]) / ln, (B[0] - A[0]) / ln
        side = 1 if ((mx - HUB[0]) * nx + (my - HUB[1]) * ny) >= 0 else -1
        bend = min(26, ln * .13) * side
        qx, qy = mx + nx * bend, my + ny * bend
        pts = [P(A[0] * (1 - u) ** 2 + 2 * qx * (1 - u) * u + B[0] * u * u, A[1] * (1 - u) ** 2 + 2 * qy * (1 - u) * u + B[1] * u * u)
               for u in [s / 16 for s in range(17)]]
        d.line(pts, fill=(150, 120, 70), width=2)
    area_col = {'g_arms': (230, 120, 90), 'g_focus': (120, 150, 255), 'g_vigor': (110, 210, 130), 'g_stride': (230, 210, 110)}
    for n in net.nodes:
        x, y = P(n['x'], n['y'])
        r = RADIUS[n['size']] * k
        col = (200, 205, 220) if n['grp'][0] == 'g' else (240, 190, 110)
        if n['size'] == SIZE_BIG:
            d.ellipse([x - (r + 6 * k), y - (r + 6 * k), x + r + 6 * k, y + r + 6 * k], outline=(250, 220, 150), width=2)
        d.ellipse([x - r, y - r, x + r, y + r], fill=(30, 44, 96) if n['size'] else col, outline=col, width=2)
        label = n['id'].split('_', 1)[1]
        d.text((x + r + 2, y - 6), label, fill=(150, 160, 200), font=font)
    path.parent.mkdir(parents=True, exist_ok=True)
    im.save(path)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--check', action='store_true')
    ap.add_argument('--preview', type=Path)
    args = ap.parse_args()
    general, trees = read_talents()
    nets = {cls: build(cls, general, trees, strict=not args.preview) for cls in CLASSES}
    for cls, net in nets.items():
        print(f'{cls}: {len(net.nodes)} nodes, {len(net.links) + len(net.hub)} links, {len(net.hub)} beside the compass')
    if args.preview:
        for cls, net in nets.items():
            preview(net, cls, args.preview / f'talent_net_{cls}.png')
    text = gml(nets)
    if args.check:
        stale = not OUT.exists() or OUT.read_text(encoding='utf-8') != text
        print('talent_net_data stale:', stale)
        sys.exit(1 if stale else 0)
    if not args.preview:
        OUT.parent.mkdir(parents=True, exist_ok=True)
        OUT.write_text(text, encoding='utf-8')
        print('written', OUT.relative_to(ROOT))


if __name__ == '__main__':
    main()
