"""Evaluates the spell bench (run_spell_bench.py) and derives the damage factors of the balancing of 16.12.2026.

Per ability and rank (mean over classes, seeds and the two changes of a choice rank):
  horde    damage per second of the ability on the normal enemies (actual HP lost, no overkill)
  elite    damage per second on the lasting elite of the scene (the single target)
  kills    kills per minute of the ability
  heal     healing per second
  dmg_in   damage the hero took per minute (baseline: the same scene without an ability)
  control  held (frozen, stunned) and slowed enemies near the hero per sample, minus the baseline
Value: an ability is as strong as the best ones at its own job, clearing the horde or killing the elite (single-target
abilities cannot reach the horde damage of areas, because every hit ends at one enemy): value = the larger of
horde / horde reference and elite / elite reference, each divided by (1 - discount). The discount pays for control and healing (user 16.12.2026: "wenn etwas zb verlangsamt, darf
es nicht so viel schaden machen wie eine gleichwertige aehnliche Attacke, die nicht verlangsamt"): light control
(slowing, pushing, short stun, stagger, marks) 15 %, strong control (freezing, holding, stunning crowds, pulling, carrying,
drawing enemies away) 25 %, healing 20 %, together at most 35 %. References per rank: the mean of the five strongest in
horde and in elite damage (user: weak abilities follow the damage of the strongest); the factor brings the value to 1.

  python QA/tools/analyze_spell_bench.py <rows.jsonl|bench folder> [...] [--md report.md] [--write]
  --write  multiplies the factors into tests/tools/spell_balance.json (dmg: rank 1, r9: rank 6-9 on top of dmg)
  --passive  the passive abilities (bench --kind passive): compared inside their form only (plan of 16.12.2026), the references
           are the two strongest of the form, one factor `pv` per ability for all ranks (the mean of rank 1 and rank 9)
"""
from pathlib import Path
from collections import defaultdict
import argparse, json, math, statistics, sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets')); import art_paths as AP  # noqa: E402
BALANCE = ROOT / 'tests/tools/spell_balance.json'
LIGHT, STRONG, HEAL = .15, .25, .20
# Control and healing per ability, read from what each ability does (catalog descriptions, scripts/form_<key>); the
# measured control and healing are printed next to it to check the class.
UTILITY = {
    601: 'S', 602: 'L', 603: 'L', 604: 'L', 605: 'H', 606: 'H',
    611: 'S', 612: 'L', 613: 'L', 614: 'L', 616: 'H',
    622: 'L', 623: 'L', 624: 'S', 626: 'H',
    631: 'S', 103: 'L', 633: 'L',
    104: 'S', 642: 'S', 643: 'S', 644: 'L', 645: 'L', 646: 'H',
    651: 'L', 652: 'L', 654: 'L', 656: 'L',
    661: 'S', 663: 'S', 664: 'L', 666: 'L',
    671: 'L', 672: 'L', 114: 'S',
    681: 'S', 682: 'L', 683: 'S', 684: 'L', 685: 'H',
    410: 'S', 691: 'L', 693: 'L', 694: 'L', 695: 'HL',
}
# Passives: only what one has beyond the others of its form (all of Schild carry the shield, so it is not counted).
UTILITY_PV = {
    305: 'L', 306: 'H', 311: 'S', 503: 'S', 721: 'S', 722: 'L', 726: 'HL',
    731: 'S', 732: 'L', 733: 'L', 734: 'L',
    308: 'L', 741: 'L', 742: 'L', 743: 'S', 745: 'H', 746: 'H',
    703: 'S', 704: 'L', 713: 'L', 716: 'S',
}
NO_DAMAGE = {303, 304, 307, 310}   # shield with healing, slowing aura, dodge healing, standing guard: nothing to equalize
WEAPON_BOOST = {504, 726}          # Riposte and the curse of the Schattenkatze raise the weapon damage: their share counts
NO_PV = {504}                      # the Riposte strikes with the weapon (rip_k in form_schritt): its passive factor has no effect


def discount(sid, table=None):
    u = (table if table is not None else UTILITY).get(sid, '')
    return min(.35, LIGHT * u.count('L') + STRONG * u.count('S') + HEAL * u.count('H'))


def load(paths):
    rows = []
    for p in paths:
        p = Path(p)
        if p.is_dir(): p = p / 'rows.jsonl'
        for line in p.read_text(encoding='utf-8').splitlines():
            if line.strip():
                r = json.loads(line)
                if r.get('bench'): r['sid'], r['rank'] = int(r['sid']), int(r['rank']); rows.append(r)
    return rows


def measure(r):
    a, b = r['a'], r['b']
    sec = max(1e-6, b['seconds'] - a['seconds'])
    sa = a.get('sources') or {}
    dmg = elite = weapon = kills = heal = 0
    for k, v in (b.get('sources') or {}).items():
        o = sa.get(k) or {}
        d = v.get('damage', 0) - o.get('damage', 0)
        if k.startswith('weapon_'): weapon += d; continue
        dmg += d; elite += v.get('elite_damage', 0) - o.get('elite_damage', 0)
        kills += v.get('kills', 0) - o.get('kills', 0); heal += v.get('healing', 0) - o.get('healing', 0)
    c = r.get('control') or {}
    n = max(1, c.get('samples', 0))
    return dict(dps=dmg / sec, horde=(dmg - elite) / sec, elite=elite / sec, weapon=weapon / sec, kills=kills * 60 / sec, heal=heal / sec,
                dmg_in=(b['damage_in'] - a['damage_in']) * 60 / sec, all_kills=(b['kills'] - a['kills']) * 60 / sec,
                hard=c.get('hard', 0) / n, slow=c.get('slow', 0) / n, near=c.get('near', 0) / n, enemies=c.get('enemies', 0) / n,
                refills=r.get('refills', 0), complete=r.get('complete', False))


def mean(xs): return statistics.fmean(xs) if xs else 0.0


def table(rows):
    """{(sid, rank): {metric: mean}} with the baseline per (rank) subtracted where it matters."""
    by = defaultdict(list)
    for r in rows: by[(r['sid'], r['rank'], r['class_name'], r['seed'])].append(measure(r))
    # per class and seed first (the choice ranks a and b are averaged there), then over classes and seeds
    cell = {k: {m: mean([x[m] for x in v]) for m in v[0]} for k, v in by.items()}
    base = {(k[1], k[2], k[3]): v for k, v in cell.items() if k[0] == 0}
    out = defaultdict(lambda: defaultdict(list))
    for (sid, rank, cls, seed), v in cell.items():
        if sid == 0: continue
        b = base.get((rank, cls, seed))
        x = dict(v)
        if b:
            x['d_in'] = v['dmg_in'] - b['dmg_in']; x['d_hard'] = v['hard'] - b['hard']; x['d_slow'] = v['slow'] - b['slow']
            x['d_kills'] = v['all_kills'] - b['all_kills']; x['d_weapon'] = v['weapon'] - b['weapon']
        for m, val in x.items(): out[(sid, rank)][m].append(val)
        out[(sid, rank)]['_classes'].append(cls)
    return {k: {m: (mean(v) if m != '_classes' else v) for m, v in d.items()} for k, d in out.items()}, base


def names():
    data = json.loads(AP.SPELL_CATALOG.read_text(encoding='utf-8'))
    return {d['id']: d.get('title', d['name']) for d in data}


def refs(T, rank, top=5, ids=None, util=None):
    """Mean of the strongest in horde and elite damage (after the discount) and the value of every ability."""
    if ids is None: ids = [sid for (sid, r) in T if r == rank]
    ids = [s for s in ids if (s, rank) in T]
    h = sorted((T[(s, rank)]['horde'] / (1 - discount(s, util)) for s in ids), reverse=True)
    e = sorted((T[(s, rank)]['elite'] / (1 - discount(s, util)) for s in ids), reverse=True)
    H, E = max(1e-6, mean(h[:top])), max(1e-6, mean(e[:top]))
    vals = sorted(((max(T[(s, rank)]['horde'] / H, T[(s, rank)]['elite'] / E) / (1 - discount(s, util)), s) for s in ids), reverse=True)
    return H, E, vals


def forms():
    """Passive form of every passive ability: the forms 501-505 and what the catalog names as their form."""
    data = json.loads(AP.SPELL_CATALOG.read_text(encoding='utf-8'))
    return {d['id']: (d['id'] if 501 <= d['id'] <= 505 else d.get('form')) for d in data if d.get('type') == 2}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('paths', nargs='+')
    ap.add_argument('--md', type=Path)
    ap.add_argument('--write', action='store_true')
    ap.add_argument('--damp', type=float, default=1.0, help='share of the step taken (1 = the whole step)')
    ap.add_argument('--tol', type=float, default=.10, help='abilities inside this band around their target keep their value')
    ap.add_argument('--top', type=int, default=5)
    ap.add_argument('--clamp', default='0.5,3', help='smallest and largest factor of one round (the damage is not linear: overkill, kills)')
    ap.add_argument('--passive', action='store_true')
    ap.add_argument('--freeze', default='', help='sid:rank,... whose value did not follow the last factor (few targets, overkill): factor 1')
    ap.add_argument('--cap', type=float, default=6.0, help='largest total damage factor of an ability over all rounds (rank 1 and rank 9)')
    ap.add_argument('--sat', default='', help='rank:share,... the horde is saturated there: an ability whose value comes from the horde and that kills '
                    'at least this share of the top kill rate gets no raise (more damage only adds overkill and elite damage, 16.12.2026)')
    args = ap.parse_args()
    rows = load(args.paths)
    T, base = table(rows)
    N = names()
    if args.passive: return passive(args, T, base, N)
    ranks = sorted({r for _, r in T})
    lines, fac = [], {}
    frozen = {tuple(map(int, x.split(':'))) for x in args.freeze.split(',') if x}
    sat = {int(k): float(v) for k, v in (x.split(':') for x in args.sat.split(',') if x)}
    for rank in ranks:
        H, E, vals = refs(T, rank, args.top)
        lines.append('\n## Rang %d (Bezug Horde %.0f/s, Elite %.0f/s: Mittel der %d staerksten ohne Abzug)\n' % (rank, H, E, args.top))
        bl = [v for (r, c, s), v in base.items() if r == rank]
        if bl: lines.append('Ohne Faehigkeit: %.1f Kills/min, %.0f Schaden am Helden/min, Waffe %.1f/s, %.0f Gegner im Spiel\n' % (
            mean([x['all_kills'] for x in bl]), mean([x['dmg_in'] for x in bl]), mean([x['weapon'] for x in bl]), mean([x['enemies'] for x in bl])))
        lines.append('| ID | Faehigkeit | Horde/s | Elite/s | Kills/min | Heilung/s | Schaden am Helden/min ggue. ohne | gehalten | gebremst | Abzug | Wert | Faktor |')
        lines.append('|---|---|---|---|---|---|---|---|---|---|---|---|')
        kmax = max(T[(s, rank)]['kills'] for _, s in vals)
        for v, sid in vals:
            x = T[(sid, rank)]; d = discount(sid); f = 1 / max(.01, v)
            f = 1 + (f - 1) * args.damp
            lo, hi = map(float, args.clamp.split(','))
            f = min(hi, max(lo, f))
            if abs(v - 1) <= args.tol or (sid, rank) in frozen: f = 1.0
            full = rank in sat and x['horde'] / H >= x['elite'] / E and x['kills'] >= sat[rank] * kmax
            if full and f > 1: f = 1.0
            fac[(sid, rank)] = f
            lines.append('| %d | %s%s | %.0f | %.0f | %.1f | %.1f | %+.0f | %+.2f | %+.2f | %d %% | %.2f | %.2f |' % (
                sid, N.get(sid, sid), ' (satt)' if full else '', x['horde'], x['elite'], x['kills'], x['heal'], x.get('d_in', 0), x.get('d_hard', 0), x.get('d_slow', 0),
                round(d * 100), v, f))
    text = '\n'.join(lines)
    print(text)
    if args.md: args.md.write_text(text + '\n', encoding='utf-8')
    if args.write:
        B = json.loads(BALANCE.read_text(encoding='utf-8')) if BALANCE.exists() else {}
        dm, r9 = B.setdefault('dmg', {}), B.setdefault('r9', {})
        t9 = {sid: dm.get(str(sid), 1) * r9.get(str(sid), 1) * f for (sid, rank), f in fac.items() if rank == 9}   # wanted total at rank 9
        for (sid, rank), f in fac.items():
            if rank == 1: dm[str(sid)] = round(min(args.cap, dm.get(str(sid), 1) * f), 3)
        for sid, t in t9.items():
            r9[str(sid)] = round(min(args.cap, t) / dm.get(str(sid), 1), 3)   # rank 6-9 on top of the rank-1 factor
        B['dmg'] = dict(sorted(dm.items(), key=lambda kv: int(kv[0]))); B['r9'] = dict(sorted(r9.items(), key=lambda kv: int(kv[0])))
        BALANCE.write_text(json.dumps(B, indent=1) + '\n', encoding='utf-8')
        print('written', BALANCE)


def passive(args, T, base, N):
    for k, x in T.items():   # the weapon share of Riposte and curse
        if k[0] in WEAPON_BOOST: x['horde'] += max(0, x.get('d_weapon', 0))
    F = forms(); lo, hi = map(float, args.clamp.split(','))
    ranks = sorted({r for _, r in T}); lines, fac = [], {}
    for form in sorted({f for f in F.values() if f}):
        group = [s for s, f in F.items() if f == form]
        for rank in ranks:
            ids = [s for s in group if s not in NO_DAMAGE and (s, rank) in T]
            if not ids: continue
            H, E, vals = refs(T, rank, 2, ids, UTILITY_PV)
            lines.append('\n## Form %d %s, Rang %d (Bezug Horde %.0f/s, Elite %.0f/s: Mittel der zwei staerksten)\n' % (form, N.get(form, form), rank, H, E))
            if H < 1 and E < 1:   # nothing of the form dealt damage in the scene (the shells: no 7 s without a hit in a horde)
                lines.append('Keine Faehigkeit der Form hat hier Schaden gemacht: nicht messbar, nicht angeglichen.'); continue
            lines.append('| ID | Faehigkeit | Horde/s | Elite/s | Waffe ggue. ohne | Kills/min | Heilung/s | Schaden am Helden/min ggue. ohne | Abzug | Wert | Faktor |')
            lines.append('|---|---|---|---|---|---|---|---|---|---|---|')
            for v, sid in vals:
                x = T[(sid, rank)]; d = discount(sid, UTILITY_PV); f = min(hi, max(lo, 1 + (1 / max(.01, v) - 1) * args.damp))
                if abs(v - 1) <= args.tol or sid in NO_PV: f = 1.0
                fac[(sid, rank)] = f
                lines.append('| %d | %s | %.0f | %.0f | %+.0f | %.1f | %.1f | %+.0f | %d %% | %.2f | %.2f |' % (
                    sid, N.get(sid, sid), x['horde'], x['elite'], x.get('d_weapon', 0), x['kills'], x['heal'], x.get('d_in', 0), round(d * 100), v, f))
            for sid in sorted(s for s in group if s in NO_DAMAGE and (s, rank) in T):
                x = T[(sid, rank)]
                lines.append('| %d | %s (ohne Schaden, nicht angeglichen) | %.0f | %.0f | %+.0f | %.1f | %.1f | %+.0f | | | |' % (
                    sid, N.get(sid, sid), x['horde'], x['elite'], x.get('d_weapon', 0), x['kills'], x['heal'], x.get('d_in', 0)))
    text = '\n'.join(lines)
    print(text)
    if args.md: args.md.write_text(text + '\n', encoding='utf-8')
    if args.write:
        B = json.loads(BALANCE.read_text(encoding='utf-8')) if BALANCE.exists() else {}
        pv = B.setdefault('pv', {})
        for sid in sorted({s for s, _ in fac}):
            fs = [fac[k] for k in fac if k[0] == sid]
            # one factor for every rank: the more careful one when the ranks agree, none when they disagree
            f = min(fs, key=lambda x: abs(math.log(x))) if all(x >= 1 for x in fs) or all(x <= 1 for x in fs) else 1.0
            if abs(f - 1) > 1e-3: pv[str(sid)] = round(min(args.cap, pv.get(str(sid), 1) * f), 3)
        B['pv'] = dict(sorted(pv.items(), key=lambda kv: int(kv[0])))
        BALANCE.write_text(json.dumps(B, indent=1) + '\n', encoding='utf-8')
        print('written', BALANCE)


if __name__ == '__main__':
    main()
