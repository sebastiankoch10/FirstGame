"""Summarise career simulations (rows.jsonl of run_career.py) as plain tables.

  python QA/tools/analyze_career.py <rows.jsonl | run folder> [...] [--md report.md]

Every number is counted from the rows; nothing is modelled. Sections: how many attempts a level costs, how each
attempt goes, where runs end, boss fights, abilities (share of damage, per minute, pairs), pace, simulation speed;
since 03.12.2026 also damage by kind (auto hits, abilities, passives, discharges, reactions), healing by source,
abilities in the build against progress, combinations, choice ranks, fusion and duo cards, the first win of every save
game (talents, equipment) and the talents of the best runs.
"""
from pathlib import Path
from collections import defaultdict
from statistics import median
import argparse, json, re, sys

ROOT = Path(__file__).resolve().parents[2]


def names():
    """German titles of the abilities from the live catalog (scripts/spell_v2_catalog), plus the sources without an
    ability: auto hits (0), discharges of the combo charge (-3) and reactions (-4)."""
    out = {0: 'Auto-Hits', -3: 'Entladungen', -4: 'Reaktionen'}
    try:
        text = (ROOT / 'scripts' / 'spell_v2_catalog' / 'spell_v2_catalog.gml').read_text(encoding='utf-8')
        for part in text.split('{"id":')[1:]:   # one entry per part; an entry may hold nested braces before its title
            m = re.match(r'(\d+),"name":"([^"]+)"', part); t = re.search(r'"title":"([^"]+)"', part)
            if m: out[int(m.group(1))] = t.group(1) if t else m.group(2)
    except OSError:
        pass
    return out


def types():
    """Type of every ability in the live catalog: 1 active, 2 passive (the forms 401-505 and their own abilities 600-799
    of K62 included; before 17.12.2026 only the id ranges 100-399 were known here)."""
    out = {}
    try:
        text = (ROOT / 'scripts' / 'spell_v2_catalog' / 'spell_v2_catalog.gml').read_text(encoding='utf-8')
        for part in text.split('{"id":')[1:]:
            m = re.match(r'(\d+),"name":"[^"]*",(?:"title":"[^"]*",)?"type":(\d)', part)  # a title stands between them since K62
            if m: out[int(m.group(1))] = int(m.group(2))
    except OSError:
        pass
    return out


TYPES = types()


def kind_of(sid):
    sid = int(sid)
    if sid == 0: return 'Auto-Hits'
    if sid == -3: return 'Entladungen'
    if sid == -4: return 'Reaktionen'
    kind = TYPES.get(sid) or (1 if 100 <= sid < 200 else (2 if 200 <= sid < 400 else 0))
    return {1: 'aktive Faehigkeiten', 2: 'Passiva und Begleiter'}.get(kind, 'sonstige')


def phase(r):
    """Attempt group of a career: early (1-3), middle (4-6), late (7+)."""
    a = int(r['career']['attempt']) + 1
    return '1-3' if a <= 3 else ('4-6' if a <= 6 else '7+')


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


# Class keys as the game shows them (user 03.12.2026: the Sword class is the Held now, not the Schwertmeister).
CLASS_NAMES = {'Sword': 'Held', 'Mage': 'Arkanistin', 'Ranger': 'Waldlaeufer', 'Samurai': 'Samurai'}


def table(head, rows):
    if not rows: return ['(keine Daten)']
    rows = [[CLASS_NAMES.get(str(c), str(c)) for c in r] for r in rows]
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
    if kind == 'enemy_attack' and str(src.get('delivery', '')).startswith('bullet'):  # bullet hell since 10.12.2026
        return {'forest_snake': 'Salve der Waldschlange', 'forest_fairy': 'Kugelhagel der Waldfee', 'forest_wisp': 'Kugelhagel des Irrwischs',
                'elite': 'Kugelhagel einer Elite', 'crowd': 'Kugelhagel der Horde'}.get(ability, 'Kugelhagel ' + str(ability))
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
    # rows before 03.12.2026 called a completed level "death" (the end screen sets game_over as well)
    for r in rows:
        if r.get('level_complete'): r['end_reason'] = 'level_complete'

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
                  med([r['bosses_defeated'] for r in g], 0), med([r.get('lives_lost', 0) for r in g], 0), '%d/%d' % (sum(r['end_reason'] == 'level_complete' for r in g), len(g))])
    out += table(['Regel', 'Level', 'Klasse', 'Versuch', 'n', 'Talente', 'Hits', 'Teile', 'Minuten', 'Stufe', 'Kills', 'Bosse', 'Leben verloren', 'geschafft'], t) + ['']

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
    pace = defaultdict(lambda: {'lv': defaultdict(list), 'rk': defaultdict(list), 'auto': [], 'kpm': [], 'min': [], 'bosses': [], 'places2': [], 'foes5': []})
    for r in rows:
        p = pace[(int(r['career']['level']) + 1, r['class_name'], r['persona'])]
        p['min'].append(r['seconds'] / 60); p['bosses'].append(r.get('bosses_defeated', 0))
        samples = {int(s['seconds']): s for s in (r.get('timecourse') or [])}
        for minute in (2, 3, 5, 10, 20, 25, 30):
            if minute * 60 in samples: p['lv'][minute].append(samples[minute * 60]['level']); p['rk'][minute].append(samples[minute * 60].get('ability_steps', 0))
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
    # ability ranks over the run (user playtest 03.12.2026: about 6-8 ranks by minute 3, about 20 by minute 10, all on
    # rank 9 around minute 25-30; four active and four passive places = 72 ranks)
    out += ['Faehigkeitsraenge (Summe der Raenge in allen Plaetzen, 72 = alles auf 9). Ziel des Nutzers (03.12.): Minute 3 etwa 6-8, Minute 10 etwa 20, alles auf 9 um Minute 25-30.', '']
    out += table(['Level', 'Klasse', 'Bot', 'Stufe Min 3', 'Raenge Min 3', 'Raenge Min 5', 'Raenge Min 10', 'Raenge Min 20', 'Raenge Min 25', 'Raenge Min 30'],
                 [[k[0], k[1], k[2], cell(v['lv'][3]), cell(v['rk'][3]), cell(v['rk'][5]), cell(v['rk'][10]), cell(v['rk'][20]), cell(v['rk'][25]), cell(v['rk'][30])] for k, v in sorted(pace.items())]) + ['']


    # 8. damage by kind (03.12.2026: auto hits, abilities, passives and companions, discharges, reactions)
    out += ['## 8. Schaden nach Art', '', 'Median des Anteils am Schaden eines Laufs, nach Klasse und Versuchsgruppe (frueh 1-3, mitte 4-6, spaet 7+).', '']
    kinds = ['Auto-Hits', 'aktive Faehigkeiten', 'Passiva und Begleiter', 'Entladungen', 'Reaktionen']
    share = defaultdict(lambda: defaultdict(list))
    for r in rows:
        m = r.get('metrics') or {}; total = m.get('damage_out', 0)
        if total <= 0: continue
        part = defaultdict(float)
        for s in (m.get('sources') or {}).values(): part[kind_of(s.get('sid', 0))] += s.get('damage', 0)
        for k in kinds: share[(r['class_name'], phase(r))][k].append(100 * part[k] / total)
    out += table(['Klasse', 'Versuche', 'Laeufe'] + kinds, [[k[0], k[1], len(v[kinds[0]])] + [med(v[x]) for x in kinds] for k, v in sorted(share.items())]) + ['']

    # 9. healing
    out += ['## 9. Heilung und erlittener Schaden', '', 'Heilung je Quelle ueber alle Laeufe (Summe, je Minute im Median der Laeufe mit dieser Quelle) und Anteil an der gesamten Heilung. Schilde, Frost und Ausweichen misst die Tabelle nicht.', '']
    heal = defaultdict(lambda: {'sum': 0.0, 'pm': []}); heal_total = 0.0
    for r in rows:
        minutes = max(.5, r['seconds'] / 60)
        for s in ((r.get('metrics') or {}).get('sources') or {}).values():
            h = s.get('healing', 0)
            if h <= 0: continue
            a = heal[title.get(int(s.get('sid', 0)), str(s.get('sid')))]; a['sum'] += h; a['pm'].append(h / minutes); heal_total += h
    out += table(['Quelle', 'Laeufe', 'Heilung/min', 'Anteil %'], [[k, len(v['pm']), med(v['pm'], 1), '%.1f' % (100 * v['sum'] / max(1, heal_total))] for k, v in sorted(heal.items(), key=lambda x: -x[1]['sum'])]) + ['']
    taken = defaultdict(lambda: {'in': [], 'heal': [], 'hp': []})
    for r in rows:
        m = r.get('metrics') or {}; minutes = max(.5, r['seconds'] / 60); t = taken[(r['class_name'], phase(r))]
        t['in'].append(m.get('damage_in', 0) / minutes); t['heal'].append(m.get('healing', 0) / minutes); t['hp'].append(r.get('max_hp', 0))
    out += ['Erlittener Schaden und Heilung je Minute, Lebenspunkte am Ende:', '']
    out += table(['Klasse', 'Versuche', 'Laeufe', 'Schaden erlitten/min', 'Heilung/min', 'Leben max'], [[k[0], k[1], len(v['in']), med(v['in'], 0), med(v['heal'], 0), med(v['hp'], 0)] for k, v in sorted(taken.items())]) + ['']

    # 10. abilities in the build against progress
    out += ['## 10. Faehigkeiten im Build und Fortschritt', '', 'Jede Faehigkeit im Build am Ende eines Laufs: wie lange diese Laeufe dauerten, wie viele Bosse fielen, wie oft das Level geschafft wurde, Rang am Ende und ihr eigener Schaden je Minute. Vergleich: alle Laeufe derselben Klasse.', '']
    base = defaultdict(lambda: {'min': [], 'boss': []})
    for r in rows: base[r['class_name']]['min'].append(r['seconds'] / 60); base[r['class_name']]['boss'].append(r.get('bosses_defeated', 0))
    inb = defaultdict(lambda: {'min': [], 'boss': [], 'won': 0, 'rank': [], 'dpm': []})
    for r in rows:
        minutes = max(.5, r['seconds'] / 60); dmg = defaultdict(float)
        for s in ((r.get('metrics') or {}).get('sources') or {}).values(): dmg[int(s.get('sid', 0))] += s.get('damage', 0)
        for a in (r.get('active') or []) + (r.get('passive') or []):
            if not isinstance(a, dict) or 'id' not in a: continue
            sid = int(a['id']); b = inb[(r['class_name'], ('A ' if kind_of(sid) == 'aktive Faehigkeiten' else 'P ') + title.get(sid, str(sid)))]
            b['min'].append(r['seconds'] / 60); b['boss'].append(r.get('bosses_defeated', 0)); b['won'] += r['end_reason'] == 'level_complete'
            b['rank'].append(a.get('level', 0)); b['dpm'].append(dmg[sid] / minutes)
    out += table(['Klasse', 'Faehigkeit (A aktiv, P passiv)', 'Laeufe', 'Minuten', 'Bosse', 'geschafft', 'Rang', 'eigener Schaden/min', 'Klasse: Minuten / Bosse'],
                 [[k[0], k[1], len(v['min']), med(v['min']), med(v['boss'], 0), v['won'], med(v['rank'], 0), med(v['dpm'], 0), '%s / %s' % (med(base[k[0]]['min']), med(base[k[0]]['boss'], 0))]
                  for k, v in sorted(inb.items(), key=lambda x: (x[0][0], -median(x[1]['min'])))]) + ['']

    # 11. combinations of the four actives
    out += ['## 11. Kombinationen der aktiven Faehigkeiten', '', 'Gleiche Auswahl aktiver Faehigkeiten am Ende des Laufs (ab 2 Laeufen), mit Anteil der Faehigkeiten und der Auto-Hits am Schaden.', '']
    combo = defaultdict(lambda: {'min': [], 'boss': [], 'won': 0, 'kpm': [], 'abil': [], 'auto': []})
    for r in rows:
        act = sorted(title.get(int(a['id']), str(a['id'])) for a in (r.get('active') or []) if isinstance(a, dict) and 'id' in a)
        if not act: continue
        m = r.get('metrics') or {}; total = max(1, m.get('damage_out', 0)); part = defaultdict(float)
        for s in (m.get('sources') or {}).values(): part[kind_of(s.get('sid', 0))] += s.get('damage', 0)
        c = combo[(r['class_name'], ' + '.join(act))]
        c['min'].append(r['seconds'] / 60); c['boss'].append(r.get('bosses_defeated', 0)); c['won'] += r['end_reason'] == 'level_complete'
        c['kpm'].append(r['kills'] / max(.5, r['seconds'] / 60)); c['abil'].append(100 * part['aktive Faehigkeiten'] / total); c['auto'].append(100 * part['Auto-Hits'] / total)
    out += table(['Klasse', 'Aktive Faehigkeiten', 'Laeufe', 'Minuten', 'Bosse', 'geschafft', 'Kills/min', 'Faehigkeiten %', 'Auto-Hits %'],
                 [[k[0], k[1], len(v['min']), med(v['min']), med(v['boss'], 0), v['won'], med(v['kpm'], 0), med(v['abil']), med(v['auto'])]
                  for k, v in sorted(combo.items(), key=lambda x: (x[0][0], -median(x[1]['min']))) if len(v['min']) >= 2]) + ['']

    # 12. choice ranks, fusion, duo
    out += ['## 12. Wahlraenge, Fusion und Duo-Karten', '', 'Gewaehlte Veraenderung je Faehigkeit und Wahlrang (A oder B) und der Schaden der Faehigkeit je Minute in diesen Laeufen. Ohne Wahl gilt A.', '']
    picks = defaultdict(lambda: {'a': [], 'b': []})
    for r in rows:
        minutes = max(.5, r['seconds'] / 60); dmg = defaultdict(float)
        for s in ((r.get('metrics') or {}).get('sources') or {}).values(): dmg[int(s.get('sid', 0))] += s.get('damage', 0)
        for sid, ranks in (r.get('variants') or {}).items():
            for i, ab in enumerate(ranks or []):
                if ab in ('a', 'b'): picks[(title.get(int(sid), sid), 3 * (i + 1))][ab].append(dmg[int(sid)] / minutes)
    out += table(['Faehigkeit', 'Rang', 'A Laeufe', 'A Schaden/min', 'B Laeufe', 'B Schaden/min'],
                 [[k[0], k[1], len(v['a']), med(v['a'], 0), len(v['b']), med(v['b'], 0)] for k, v in sorted(picks.items())]) + ['']
    fus = defaultdict(int); duo = defaultdict(int); nrx = 0
    for r in rows:
        rx = r.get('reactions') or {}
        if rx: nrx += 1
        for f in rx.get('fused') or []: fus[json.dumps(f, sort_keys=True)[:80]] += 1  # the fused partners (K58 as before K54)
        for k in (rx.get('duo') or {}): duo[k] += 1
    out += ['Laeufe mit Angaben: %d; Fusionen: %s; Duo-Karten: %s' % (nrx, ', '.join('%s %d' % kv for kv in sorted(fus.items(), key=lambda x: -x[1])) or 'keine',
            ', '.join('%s %d' % kv for kv in sorted(duo.items(), key=lambda x: -x[1])) or 'keine'), '']

    # 13. first win of every save game
    out += ['## 13. Erster Sieg je Spielstand', '', 'Der Versuch, in dem das Level zum ersten Mal fiel, mit dem Stand an seinem Anfang (ausgegebene Talentpunkte, Ausruestungsteile, Leben) und dem Build am Ende. Ohne Sieg: der beste Versuch (die meisten Bosse).', '']
    t = []
    for cid, runs in sorted(careers.items()):
        won = [r for r in runs if r['end_reason'] == 'level_complete']
        r = won[0] if won else max(runs, key=lambda x: (x.get('bosses_defeated', 0), x['seconds']))
        st = r['career'].get('start') or {}; eq = r.get('equipment_stats') or {}
        act = ', '.join('%s %d' % (title.get(int(a['id']), str(a['id'])), a.get('level', 0)) for a in (r.get('active') or []) if isinstance(a, dict) and 'id' in a)
        pas = ', '.join('%s %d' % (title.get(int(a['id']), str(a['id'])), a.get('level', 0)) for a in (r.get('passive') or []) if isinstance(a, dict) and 'id' in a)
        t.append([r['class_name'], r['persona'], ('Sieg in Versuch %d' % (int(r['career']['attempt']) + 1)) if won else ('kein Sieg in %d, bester %d' % (len(runs), int(r['career']['attempt']) + 1)),
                  int(st.get('talent_spent', 0)), int(st.get('gear_pieces', 0)), int(st.get('max_hp', 0)), '%.0f%% Waffe, %.0f Ruestung, %.0f%% Tempo' % (100 * eq.get('weapon_pct', 0), eq.get('armor', 0), 100 * eq.get('haste', 0)),
                  r['level'], '%.1f' % (r['seconds'] / 60), r.get('bosses_defeated', 0), act, pas])
    out += table(['Klasse', 'Bot', 'Ergebnis', 'Talente', 'Teile', 'Leben', 'Ausruestung', 'Stufe', 'Minuten', 'Bosse', 'Aktive (Rang)', 'Passive (Rang)'], t) + ['']

    # 14. talents of the best runs
    out += ['## 14. Talente der besten Laeufe', '', 'Knoten mit Rang in den Laeufen mit den meisten Bossen je Klasse (bei Sieg: die Siege).', '']
    for cls in sorted({r['class_name'] for r in rows}):
        cr = [r for r in rows if r['class_name'] == cls]
        top = max(r.get('bosses_defeated', 0) for r in cr)
        best = [r for r in cr if r['end_reason'] == 'level_complete'] or [r for r in cr if r.get('bosses_defeated', 0) == top]
        nodes = defaultdict(list)
        for r in best:
            for k, v in (r.get('talent_ranks') or {}).items():
                if v: nodes[k].append(v)
        out.append('- %s (%d Laeufe, %s Talentpunkte): ' % (cls, len(best), med([r.get('talent_spent', 0) for r in best], 0)) + ', '.join('%s %s' % (k, med(v, 0)) for k, v in sorted(nodes.items(), key=lambda x: -len(x[1]))))
    out.append('')

    # 7. speed
    sim = sum(r['seconds'] for r in rows); wall = sum(r.get('wall_seconds', 0) for r in rows)
    out += ['## 7. Tempo der Simulation', '', '%.0f simulierte Minuten in %.0f Rechenminuten je Prozess: %.1f-fache Echtzeit.' % (sim / 60, wall / 60, sim / max(1, wall)), '']
    text = '\n'.join(out)
    if args.md: args.md.write_text(text, encoding='utf-8')
    sys.stdout.reconfigure(encoding='utf-8')
    print(text)


if __name__ == '__main__':
    main()
