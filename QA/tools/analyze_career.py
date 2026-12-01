"""Summarise career simulations (rows.jsonl of run_career.py) as plain tables.

  python QA/tools/analyze_career.py <rows.jsonl | run folder> [...] [--md report.md]

Every number is counted from the rows; nothing is modelled. Sections: how many attempts a level costs, how each
attempt goes, where runs end, boss fights, abilities (share of damage, per minute, pairs), simulation speed.
"""
from pathlib import Path
from collections import defaultdict
from statistics import median
import argparse, json, sys

ROOT = Path(__file__).resolve().parents[2]


def names():
    try:
        sys.path.insert(0, str(ROOT / 'tests' / 'tools' / 'assets'))
        from art_paths import SPELL_CATALOG
        cat = json.loads(SPELL_CATALOG.read_text(encoding='utf-8'))
        return {c['id']: c.get('title') or c['name'] for c in cat}
    except Exception:
        return {}


def load(path):
    """Rows of a rows.jsonl file, or of a run folder: then the process logs are read (they hold every row)."""
    if path.is_file():
        return [json.loads(l) for l in path.read_text(encoding='utf-8').splitlines() if l.strip()]
    rows = []
    for log in sorted(path.glob('*.log')):
        if log.name.endswith('-runner.log'): continue
        for line in log.read_text(encoding='utf-8', errors='replace').splitlines():
            if 'QA_MC_ROW ' not in line: continue
            try: row = json.loads(line.split('QA_MC_ROW ', 1)[1])
            except json.JSONDecodeError: continue
            row['career_id'] = log.stem
            rows.append(row)
    return rows


def table(head, rows):
    if not rows: return ['(keine Daten)']
    rows = [[str(c) for c in r] for r in rows]
    widths = [max(len(head[i]), *(len(r[i]) for r in rows)) for i in range(len(head))]
    line = lambda r: '| ' + ' | '.join(c.ljust(widths[i]) for i, c in enumerate(r)) + ' |'
    return [line(head), '|' + '|'.join('-' * (w + 2) for w in widths) + '|'] + [line(r) for r in rows]


def med(values, digits=1):
    values = [v for v in values if v is not None]
    return ('%.' + str(digits) + 'f') % median(values) if values else '-'


def spread(values, digits=0):
    values = [v for v in values if v is not None]
    if not values: return '-'
    f = '%.' + str(digits) + 'f'
    return (f + ' (' + f + '-' + f + ')') % (median(values), min(values), max(values))


def cause_of(r):
    """What dealt the fatal hit (telemetry of the test copy)."""
    src = ((r.get('metrics') or {}).get('last_fatal') or {}).get('source') or {}
    kind, ability = src.get('kind'), src.get('ability', '')
    if kind == 'boss_attack': return 'Boss ' + src.get('boss', '?')
    if kind == 'enemy_contact' and ability == 'ObjectMonster': return 'Nahkampf der Horde'
    if kind == 'enemy_attack': return {'forest_snake': 'Spucke der Waldschlange', 'forest_fairy': 'Flaeche der Waldfee',
                                       'forest_wisp': 'Flaeche des Irrwischs'}.get(ability, 'Angriff ' + str(ability))
    # measurements before 30.11. (QA/data/career-2026-11-30): the forest enemies had no source of their own
    if kind == 'enemy_contact' and ability == 'ObjectSpawner': return 'Flaechen von Fee/Irrwisch (alte Messung)'
    if kind == 'unattributed': return 'Geschoss ohne Quelle (alte Messung: Schlangenspucke)'
    return str(kind or '?') + '/' + str(ability)


def main():
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('rows', nargs='+', type=Path)
    ap.add_argument('--md', type=Path)
    args = ap.parse_args()
    rows = []
    for p in args.rows: rows += load(p)
    rows = [r for r in rows if r.get('career')]
    title = names()
    out = ['# Spielstand-Simulation: %d Laeufe aus %d Spielstaenden' % (len(rows), len({r['career_id'] for r in rows})), '']
    rule = lambda r: 'Talente %s, Ausruestung %s' % ({'all': 'alle', 'meta': 'nur Hauptboss', 'none': 'keine'}[r['career']['keep']], 'bleibt' if r['career']['gear'] else 'weg')
    careers = defaultdict(list)
    for r in rows: careers[r['career_id']].append(r)
    for c in careers.values(): c.sort(key=lambda r: r['career']['run'])

    # 1. attempts per level
    out += ['## 1. Versuche, bis ein Level faellt', '', 'Median (kleinster-groesster Wert) der Versuche je Spielstand; "offen" = Obergrenze der Versuche erreicht.', '']
    groups = defaultdict(lambda: defaultdict(list))
    for cid, runs in careers.items():
        first = runs[0]
        key = (rule(first), first['class_name'], first['persona'])
        per_level = defaultdict(list)
        for r in runs: per_level[int(r['career']['level'])].append(r)
        for lvl, lr in sorted(per_level.items()):
            cleared = any(r['end_reason'] == 'level_complete' for r in lr)
            groups[key][lvl].append((len(lr), cleared))
    levels = sorted({l for g in groups.values() for l in g})
    t = []
    for key in sorted(groups):
        row = list(key)
        for lvl in levels:
            data = groups[key].get(lvl, [])
            done = [n for n, c in data if c]
            row.append('%s, offen %d/%d' % (spread(done), sum(1 for n, c in data if not c), len(data)) if data else '-')
        t.append(row)
    out += table(['Regel', 'Klasse', 'Bot'] + ['Level %d' % (l + 1) for l in levels], t) + ['']

    # 2. course of the attempts
    out += ['## 2. Verlauf der Versuche', '', 'Je Versuch: Stand am Start (ausgegebene Talentpunkte, freie Auto-Hits, Ausruestungsteile) und Ergebnis. Median ueber die Spielstaende.', '']
    by = defaultdict(list)
    for r in rows: by[(rule(r), int(r['career']['level']), r['class_name'], int(r['career']['attempt']))].append(r)
    t = []
    for key in sorted(by):
        g = by[key]
        t.append([key[0], key[1] + 1, key[2], key[3] + 1, len(g), med([r['career']['start']['talent_spent'] for r in g], 0), med([r['career']['start']['hits'] for r in g], 0),
                  med([r['career']['start']['gear_pieces'] for r in g], 0), med([r['seconds'] / 60 for r in g]), med([r['level'] for r in g], 0), med([r['kills'] for r in g], 0),
                  med([r['bosses_defeated'] for r in g], 0), '%d/%d' % (sum(r['end_reason'] == 'level_complete' for r in g), len(g))])
    out += table(['Regel', 'Level', 'Klasse', 'Versuch', 'n', 'Talente', 'Hits', 'Teile', 'Minuten', 'Stufe', 'Kills', 'Bosse', 'geschafft'], t) + ['']

    # 3. where runs end
    out += ['## 3. Wo die Laeufe enden', '']
    bands = ['0-5', '5-10', '10-15', '15-20', '20-25', '25-30', '30+', 'geschafft']
    ends = defaultdict(lambda: defaultdict(int)); during = defaultdict(lambda: defaultdict(int))
    for r in rows:
        key = (rule(r), int(r['career']['level']) + 1, r['class_name'])
        if r['end_reason'] == 'level_complete': ends[key]['geschafft'] += 1; continue
        ends[key][bands[min(6, int(r['seconds'] // 300))]] += 1
        cause = cause_of(r) if r['end_reason'] == 'death' else {'tick_cap': 'Zeitgrenze', 'stalled': 'festgefahren'}.get(r['end_reason'], r['end_reason'])
        if r['end_reason'] == 'death' and r['zone']['closing'] >= 0 and r['zone']['arrived'] < 0: cause += ' (vor dem Tempel)'
        during[(key[0], key[1])][cause] += 1
    out += table(['Regel', 'Level', 'Klasse'] + bands, [list(k) + [ends[k].get(b, 0) for b in bands] for k in sorted(ends)]) + ['']
    out += ['Woran die Laeufe scheitern (Quelle des toedlichen Treffers):', '']
    for k in sorted(during):
        out.append('- %s, Level %d: ' % k + ', '.join('%s %d' % (c, n) for c, n in sorted(during[k].items(), key=lambda x: -x[1])))
    out.append('')

    out += ['Erlittener Schaden nach Quelle (Anteil am gesamten erlittenen Schaden):', '']
    inc = defaultdict(float)
    for r in rows:
        for k, v in ((r.get('metrics') or {}).get('incoming') or {}).items():
            src = {'metrics': {'last_fatal': {'source': {'kind': v.get('kind'), 'ability': v.get('ability'), 'boss': v.get('boss')}}}}
            inc[cause_of(src)] += v.get('damage', 0)
    tot = max(1, sum(inc.values()))
    out += table(['Quelle', 'Anteil %'], [[k, '%.1f' % (100 * v / tot)] for k, v in sorted(inc.items(), key=lambda x: -x[1])]) + ['']

    # 4. bosses
    out += ['## 4. Bosskaempfe', '']
    fights = defaultdict(lambda: [0, 0, [], [], [], []])
    killer = defaultdict(lambda: defaultdict(int))
    for r in rows:
        for b in r.get('boss_encounters', []):
            f = fights[(int(r['career']['level']) + 1, b['boss'], r['class_name'])]
            f[0] += 1; f[1] += bool(b.get('defeated')); f[5].append(b.get('hp_start', 0))
            if b.get('defeated') and b.get('ended', -1) >= 0: f[2].append(b['ended'] - b['started'])
            if not b.get('defeated'):
                f[3].append((b['ended'] if b.get('ended', -1) >= 0 else r['seconds']) - b['started'])
                f[4].append(100 * b.get('hp_remaining', 0) / max(1, b.get('hp_start', 1)))
        src = ((r.get('metrics') or {}).get('last_fatal') or {}).get('source') or {}
        if r['end_reason'] == 'death' and src.get('kind') == 'boss_attack':
            killer[(int(r['career']['level']) + 1, src.get('boss', '?'))]['%s/%s' % (src.get('ability', '?'), src.get('delivery', '?'))] += 1
    out += ['Verloren = der Lauf endete im Kampf (Tod, Stillstand oder Zeitgrenze). Bossleben am Start enthaelt die Skalierung mit der Spielzeit.', '']
    out += table(['Level', 'Boss', 'Klasse', 'Kaempfe', 'Siege', 'Dauer Sieg (s)', 'Dauer verloren (s)', 'Bossleben uebrig %', 'Bossleben Start'],
                 [[k[0], k[1], k[2], v[0], v[1], med(v[2], 0), med(v[3], 0), med(v[4], 0), med(v[5], 0)] for k, v in sorted(fights.items())]) + ['']
    out += ['Toedliche Bossfaehigkeiten (Nummer oder Name / Art des Treffers):', '']
    for k in sorted(killer):
        out.append('- Level %d, %s: ' % k + ', '.join('%s %d' % (a, n) for a, n in sorted(killer[k].items(), key=lambda x: -x[1])[:6]))
    out.append('')

    # 5. abilities
    out += ['## 5. Faehigkeiten', '', 'Nur Laeufe, in denen die Quelle Schaden gemacht hat. Anteil = Anteil am gesamten Schaden des Laufs; "Boss" = Anteil ihres Schadens, der auf Bosse ging.', '']
    src = defaultdict(lambda: {'runs': 0, 'share': [], 'dpm': [], 'boss': [], 'kills': [], 'heal': []})
    for r in rows:
        m = r.get('metrics') or {}; total = max(1, m.get('damage_out', 0)); minutes = max(.5, r['seconds'] / 60)
        weapon = {'damage': 0, 'boss_damage': 0, 'kills': 0}
        for key, s in (m.get('sources') or {}).items():
            if s.get('sid', 0) == 0:
                for f in weapon: weapon[f] += s.get(f, 0)
                continue
            if s.get('damage', 0) <= 0 and s.get('healing', 0) <= 0: continue
            a = src[(int(r['career']['level']) + 1, title.get(s['sid'], str(s['sid'])))]
            a['runs'] += 1; a['share'].append(100 * s.get('damage', 0) / total); a['dpm'].append(s.get('damage', 0) / minutes)
            a['boss'].append(100 * s.get('boss_damage', 0) / max(1, s.get('damage', 0))); a['kills'].append(s.get('kills', 0) / minutes); a['heal'].append(s.get('healing', 0) / minutes)
        a = src[(int(r['career']['level']) + 1, 'Auto-Hits (' + r['class_name'] + ')')]
        a['runs'] += 1; a['share'].append(100 * weapon['damage'] / total); a['dpm'].append(weapon['damage'] / minutes)
        a['boss'].append(100 * weapon['boss_damage'] / max(1, weapon['damage'])); a['kills'].append(weapon['kills'] / minutes); a['heal'].append(0)
    out += table(['Level', 'Quelle', 'Laeufe', 'Anteil %', 'Schaden/min', 'Kills/min', 'Boss %', 'Heilung/min'],
                 [[k[0], k[1], v['runs'], med(v['share']), med(v['dpm'], 0), med(v['kills']), med(v['boss']), med(v['heal'])] for k, v in sorted(src.items(), key=lambda x: (x[0][0], -median(x[1]['share'])))]) + ['']
    out += ['Lesart: Die Werte haengen am Bot. Er waehlt je Lauf zufaellig drei aktive und drei passive Faehigkeiten und bevorzugt sie; Schutzwirkung (Schilde, Frost) misst die Tabelle nicht, nur Schaden und Heilung.', '']
    out += ['Paare aktiver Faehigkeiten (beide im Build am Ende des Laufs), nur Paare mit mindestens 4 Laeufen:', '']
    pairs = defaultdict(lambda: {'min': [], 'kpm': [], 'won': 0})
    for r in rows:
        act = sorted(a['id'] for a in r.get('active', []) if isinstance(a, dict) and 'id' in a)
        for i in range(len(act)):
            for j in range(i + 1, len(act)):
                p = pairs[(int(r['career']['level']) + 1, title.get(act[i], str(act[i])) + ' + ' + title.get(act[j], str(act[j])))]
                p['min'].append(r['seconds'] / 60); p['kpm'].append(r['kills'] / max(.5, r['seconds'] / 60)); p['won'] += r['end_reason'] == 'level_complete'
    out += table(['Level', 'Paar', 'Laeufe', 'Minuten', 'Kills/min', 'geschafft'],
                 [[k[0], k[1], len(v['min']), med(v['min']), med(v['kpm'], 0), v['won']] for k, v in sorted(pairs.items(), key=lambda x: (x[0][0], -median(x[1]['kpm']))) if len(v['min']) >= 4]) + ['']

    # 6. pace of a run against the targets of the user (30.11.2026): level 60-90 by minute 30 in act 1 level 1,
    # auto hits 30-40 % of the damage, all classes about equally fast. Read from the time samples of the run, so a
    # run counts for a minute only if it lived that long.
    out += ['## 6. Tempo eines Laufs je Klasse', '',
            'Ziele des Nutzers (30.11.): in Akt 1 Level 1 bis Minute 30 Stufe 60-90; Auto-Hits 30-40 % des Schadens; alle Klassen etwa gleich schnell. '
            'Stufe und Anteil aus den Zeitproben des Laufs; ein Lauf zaehlt fuer eine Minute nur, wenn er sie erlebt hat (n in Klammern).', '']
    pace = defaultdict(lambda: {'lv': defaultdict(list), 'auto': [], 'kpm': [], 'min': [], 'bosses': [], 'places2': [], 'foes5': []})
    for r in rows:
        p = pace[(int(r['career']['level']) + 1, r['class_name'], r['persona'])]
        p['min'].append(r['seconds'] / 60); p['bosses'].append(r.get('bosses_defeated', 0))
        samples = {int(s['seconds']): s for s in (r.get('timecourse') or [])}
        for minute in (2, 5, 10, 20, 30):
            if minute * 60 in samples: p['lv'][minute].append(samples[minute * 60]['level'])
        if 120 in samples: p['places2'].append(samples[120].get('active_count', 0) + samples[120].get('passive_count', 0))
        if 300 in samples: p['foes5'].append(samples[300].get('enemy_count', 0))
        last = samples.get(1800) or (r.get('timecourse') or [None])[-1]
        if last and last.get('damage_out', 0) > 0:
            weapon = sum(s.get('damage', 0) for s in (last.get('sources') or {}).values() if s.get('sid', 0) == 0)
            p['auto'].append(100 * weapon / last['damage_out'])
            p['kpm'].append(last.get('kills', 0) / max(.5, last['seconds'] / 60))
    cell = lambda v: '%s (%d)' % (med(v, 0), len(v)) if v else '-'
    out += table(['Level', 'Klasse', 'Bot', 'Laeufe', 'Stufe Min 10', 'Stufe Min 20', 'Stufe Min 30', 'Auto-Hits %', 'Kills/min', 'Minuten', 'Bosse'],
                 [[k[0], k[1], k[2], len(v['min']), cell(v['lv'][10]), cell(v['lv'][20]), cell(v['lv'][30]), med(v['auto']), med(v['kpm'], 0), med(v['min']), med(v['bosses'], 0)]
                  for k, v in sorted(pace.items())]) + ['']
    # the start of a run (user order 01.12.2026: quick first levels, a horde that keeps coming)
    out += ['Anfang eines Laufs: Stufe bei Minute 2 und 5, belegte Plaetze (von 6) bei Minute 2, lebende Gegner bei Minute 5.', '']
    out += table(['Level', 'Klasse', 'Bot', 'Stufe Min 2', 'Plaetze Min 2', 'Stufe Min 5', 'Gegner Min 5'],
                 [[k[0], k[1], k[2], cell(v['lv'][2]), cell(v['places2']), cell(v['lv'][5]), cell(v['foes5'])] for k, v in sorted(pace.items())]) + ['']

    # 7. speed
    sim = sum(r['seconds'] for r in rows); wall = sum(r.get('wall_seconds', 0) for r in rows)
    out += ['## 7. Tempo der Simulation', '', '%.0f simulierte Minuten in %.0f Rechenminuten je Prozess: %.1f-fache Echtzeit.' % (sim / 60, wall / 60, sim / max(1, wall)), '']
    text = '\n'.join(out)
    if args.md: args.md.write_text(text, encoding='utf-8')
    sys.stdout.reconfigure(encoding='utf-8')
    print(text)


if __name__ == '__main__':
    main()
