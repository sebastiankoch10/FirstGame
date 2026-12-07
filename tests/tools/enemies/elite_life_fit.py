"""Measured elite life (07.12.2026, user: every elite lives about 20 s, the curve measured with bots).

Reads the rows of a career simulation (QA/tools/run_career.py, rows.jsonl) whose test copy records every elite
(QA/tools/qa_telemetry.gml qa_elite_track / qa_elite_died): the moment it was first harmed, the moment it died, its life
with shield. Per elite: damage per second = life / (death - first harm). Per minute of elite_config().dps_curve the
median of the elites engaged in the window around it. Optionally scaled to a player's damage: --user-damage D at
--user-minute M against the bots' damage at that minute (timecourse, linear between its samples).

  python tests/tools/enemies/elite_life_fit.py <career folder> [--user-damage 12900000 --user-minute 13]

A measuring tool: it prints a table and a suggested dps_curve, it changes no file.
"""
from __future__ import annotations

import argparse
import json
import statistics
from pathlib import Path

MINUTES = [2, 5, 8, 11, 15, 20, 25, 30]


def window(m):
    """Bounds (minutes) of the window around the curve minute m: halfway to its neighbours; the last one ends 2.5 min
    after it (a run that overstays its 30 minutes at a boss would weigh in otherwise)."""
    i = MINUTES.index(m)
    lo = (MINUTES[i - 1] + m) / 2 if i else 0
    hi = (MINUTES[i + 1] + m) / 2 if i + 1 < len(MINUTES) else m + 2.5
    return lo, hi


def damage_at(timecourse, seconds):
    pts = sorted((t['seconds'], t['damage_out']) for t in timecourse if 'damage_out' in t)
    for (s0, d0), (s1, d1) in zip(pts, pts[1:]):
        if s0 <= seconds <= s1:
            return d0 + (d1 - d0) * (seconds - s0) / max(1e-9, s1 - s0)
    return None


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('folder', type=Path)
    ap.add_argument('--user-damage', type=float, default=0)
    ap.add_argument('--user-minute', type=float, default=13)
    a = ap.parse_args()
    rows = [json.loads(l) for l in (a.folder / 'rows.jsonl').read_text(encoding='utf-8').splitlines() if l.strip()]
    elites, born, bot_damage = [], 0, []
    for r in rows:
        m = r.get('metrics') or {}
        born += m.get('elites_born', 0)
        for e in m.get('elites', []):
            hit = e['hit'] if e['hit'] >= 0 else e['died']
            ttk = max(1 / 60, e['died'] - hit)
            elites.append(dict(cls=r['class_name'], minute=hit / 60, ttk=ttk, life=e['life'], dps=e['life'] / ttk, guard=e.get('guard', False)))
        d = damage_at(r.get('timecourse', []), a.user_minute * 60)
        if d:
            bot_damage.append(d)
    print(f'{len(rows)} Laeufe, {born} Eliten erschienen, {len(elites)} gefallen')
    scale = 1.0
    if a.user_damage and bot_damage:
        med = statistics.median(bot_damage)
        scale = a.user_damage / med
        print(f'Schaden der Bots bis Minute {a.user_minute:g}: Median {med:,.0f} (n={len(bot_damage)}), Nutzer {a.user_damage:,.0f}, Faktor {scale:.2f}')
    print('Minute | n | Lebensdauer Median s | Schaden/s Median (Bots) | je Klasse | Vorschlag Schaden/s')
    curve = []
    for mnt in MINUTES:
        lo, hi = window(mnt)
        sel = [e for e in elites if lo <= e['minute'] < hi and not e['guard']]
        if not sel:
            print(f'{mnt:6} | 0 |'); curve.append(None); continue
        dps = statistics.median(e['dps'] for e in sel)
        per = {}
        for e in sel:
            per.setdefault(e['cls'], []).append(e['dps'])
        cls = ', '.join(f'{k} {statistics.median(v):,.0f}' for k, v in sorted(per.items()))
        print(f'{mnt:6} | {len(sel)} | {statistics.median(e["ttk"] for e in sel):.1f} | {dps:,.0f} | {cls} | {dps * scale:,.0f}')
        curve.append(round(dps * scale))
    print('dps_curve:[' + ','.join(f'[{m},{c}]' for m, c in zip(MINUTES, curve) if c is not None) + ']')


if __name__ == '__main__':
    main()
