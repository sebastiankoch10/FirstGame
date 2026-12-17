"""Bosskatalog aus dem Code erzeugen: docs/Systeme/Bosskatalog.md.

Alle Hauptbosse stehen im selben Aufbau (Nr., Faehigkeit, Mechanik, Warnung, Wirkung, Grundschaden). Die Werte
kommen aus den GML-Definitionen, nichts wird von Hand gepflegt:
  - Zwillingshexen und Sumpfbehemoth: bv2_attack_profile (scripts/boss_encounters_v2)
  - Drache: dragon_encounter_config und dragon_pattern_label (scripts/dragon_encounter, scripts/dragon_boss),
    Reihenfolge der neun Faehigkeiten aus boss_v2_catalog (scripts/boss_framework_v2)
  - Hydra: hydra_abilities (scripts/hydra_attacks), Enrage-Zeit aus DULT_ENRAGE (scripts/dragon_ultimate)
  - Minibosse und Zeitplan: scripts/boss_combat, feste Reihenfolge je Level: scripts/level_worlds

  python tests/tools/write_boss_catalog.py            schreibt die Notiz
  python tests/tools/write_boss_catalog.py --check    prueft nur, ob die Notiz zum Code passt (Exit 1 bei Abweichung)

Der fruehere Katalog (docs/_archive/berichte/BOSS_CATALOG.md im Projektordner, Stand 23.11.2026) ist ein alter Bericht und verweist hierher.
"""
from __future__ import annotations

import datetime
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'docs' / 'Systeme' / 'Bosskatalog.md'


def read(rel: str) -> str:
    return (ROOT / rel).read_text(encoding='utf-8')


def profiles(name: str) -> list[dict]:
    raw = re.search(r'static ' + name + r'=\[(.*?)\n    \];', read('scripts/boss_encounters_v2/boss_encounters_v2.gml'), re.S).group(1)
    raw = re.sub(r'([{,]\s*)(\w+):', r'\1"\2":', raw)
    raw = re.sub(r'(?<=:)\s*\.(\d)', r'0.\1', raw)
    return json.loads('[' + raw + ']')


def num(text: str) -> float:
    """'1.2*fast' -> 1.2, '.7' -> 0.7, '125+(_phase>=3 ? 10 : 0)' -> 125"""
    m = re.match(r'\s*(\d*\.?\d+)', text)
    return float(m.group(1)) if m else 0.0


def dragon() -> list[dict]:
    fw = read('scripts/boss_framework_v2/boss_framework_v2.gml')
    keys = re.findall(r'"(\w+)"', re.search(r'var dragon_keys=\[([^\]]+)\]', fw).group(1))
    enc = read('scripts/dragon_encounter/dragon_encounter.gml')
    labels = dict(re.findall(r'case "(\w+)":return "([^"]+)"', read('scripts/dragon_boss/dragon_boss.gml')))
    out = []
    for i, k in enumerate(keys, 1):
        m = re.search(r'case "' + k + r'":return \{warning:([^,]+),active:([^,]+),damage:([^,]+),', enc)
        fast = '*fast' in m.group(1)
        out.append({'id': i, 'name': labels.get(k, k).capitalize(), 'mechanic': k, 'warning': num(m.group(1)), 'active': num(m.group(2)),
                    'damage': num(m.group(3)), 'fast': fast})
    return out


def hydra() -> list[dict]:
    src = read('scripts/hydra_attacks/hydra_attacks.gml')
    return [{'id': int(m.group(1)), 'name': m.group(2), 'mechanic': m.group(3), 'warning': num(m.group(4)), 'active': num(m.group(5)),
             'damage': num(m.group(6))}
            for m in re.finditer(r'\{id:(\d+),key:"\w+",name:"([^"]+)",mechanic:"(\w+)",warning:([\d.]+),active:([\d.]+),damage:([\d.]+)', src)]


def court():
    src = read('scripts/boss_court/boss_court.gml')
    damage = {d['mechanic']: d['damage'] for d in dragon()}
    for key, name, level, rows in re.findall(r'court_def\("(\w+)","([^"]+)",(\d+),\d+,\d+,\d+,\[(.*?)\n        \],', src, re.S):
        attacks = []
        for mech, label, lead, active, basis in re.findall(r'\["(\w+)","([^"]+)",([\d.]+),([\d.]+),"(\w+)",', rows):
            attacks.append(dict(id=len(attacks)+1, name=label, mechanic=mech, warning=num(lead),
                                active=num(active), damage=damage[basis]))
        if len(attacks) != 9:
            raise ValueError(f'{name} hat {len(attacks)} statt neun Angriffe')
        yield key, name, int(level) + 1, attacks


def title(name: str) -> str:
    """UI names are upper case without umlauts; show them in normal case."""
    return ' '.join(w.capitalize() for w in name.split(' '))


def g(v: float) -> str:
    return ('%g' % v).replace('.', ',')


def build() -> str:
    fw = read('scripts/boss_framework_v2/boss_framework_v2.gml')
    combat = read('scripts/boss_combat/boss_combat.gml')
    worlds = read('scripts/level_worlds/level_worlds.gml')
    choreo = read('scripts/boss_choreo/boss_choreo.gml')
    base_hp = {m.group(1): int(m.group(2)) for m in re.finditer(r'\{id:"(\w+)",name:"[^"]+",kind:"\w+",base_hp:(\d+)', fw)}
    names = {m.group(1): m.group(2) for m in re.finditer(r'\{id:"(\w+)",name:"([^"]+)",kind:', fw)}
    minis = re.findall(r'\{id:"(mini_\w+)",name:"([^"]+)"[^}]*?hp:(\d+)', combat)
    times = [int(x) for x in re.search(r'global\.boss_spawn_times=\[([^\]]+)\]', combat).group(1).split(',')][:6]
    # main bosses of minute 10, 20 and 30 per campaign level (campaign_config, since 17.12.2026)
    levels = [re.findall(r'"(\w+)"', m) for m in re.findall(r'bosses:\[([^\]]+)\]', worlds)]
    if len(levels) != 9 or any(len(b) != 3 for b in levels):
        raise ValueError('campaign_config braucht je Level drei Hauptbosse')
    board = dict(re.findall(r'(\w+):(\d*\.?\d+)', re.search(r'function bc_board_config\(\) \{(.*?)return cfg;', choreo, re.S).group(1)))
    finals = list(court())
    if len(finals) != 5:
        raise ValueError('Die fünf Endbosse aus K64 fehlen im Katalog')
    for key, name, level, attacks in finals:
        names[key] = name
        base_hp[key] = base_hp['storm_warden']
    today = datetime.date.today().isoformat()
    L = ['---', 'tags: [system, bosse, generiert]', 'updated: ' + today, '---', '# Bosskatalog',
         '',
         'Erzeugt aus dem Code mit `python tests/tools/write_boss_catalog.py`; nicht von Hand ändern. Regeln und Begründungen: [[Boss-Design]], Aufbau des Systems: [[Bosse]].',
         '',
         '## Gemeinsame Regeln',
         '- **Zeitplan (alle Level):** Minibosse in Minute ' + ', '.join(str(t // 60) for t in times[0::2]) + '; Hauptbosse in Minute ' + ', '.join(str(t // 60) for t in times[1::2]) + '. Der Kampf beginnt bei der Begegnung.',
         '- **Bossfolge:** je Level fest (Tabelle unten). Kein Boss kommt in einem Level zweimal vor, jeder ist in genau einem Level Endboss.',
         '- **Fähigkeiten:** Jeder Hauptboss hat neun, die Hydra acht. Der erste Hauptboss eines Runs nutzt drei davon, der zweite sechs, der dritte alle; welche, zieht er je Run zufällig (Übergang seit 30.11., im Testmodus fest 1–3 bzw. 1–6). Drache und Hydra spielen als Endboss einen geschriebenen Kampf mit allen Fähigkeiten.',
         '- **Treffer:** Es gibt keine Trefferhöhen. Flächen am Boden treffen, wenn die Füße darin stehen; fliegende Geschosse (alle als Perle des Kugelhagels) treffen einen kleinen Kern in der Körpermitte, danach 0,5 s keine weiteren Geschosse. Schutz geben sonst nur die Ausweichrolle und der Beginn eines Slides.',
         '- **Warnung und Wirkung:** Warnungen sind blass, die Phase, die Schaden macht, ist kräftig und hat einen hellen Rand.',
         '- Alle Zahlen sind Grundwerte vor der Skalierung nach Spielzeit. Zeiten in Sekunden.',
         '']
    bosses = [('behemoth', profiles('swamp')), ('twins', profiles('twins')), ('storm_warden', dragon()), ('hydra', hydra())]
    bosses.extend((key, rows) for key, _, _, rows in finals)
    L += ['## Bossfolge je Level', '', '| Level | Minute ' + ' | Minute '.join(str(t // 60) for t in times[1::2]) + ' |', '|---|---|---|---|']
    for i, row in enumerate(levels):
        L.append(f'| {i + 1} (Akt {i // 3 + 1}) | ' + ' | '.join(names.get(b, b) for b in row) + ' |')
    L.append('')
    final_of = {row[2]: i for i, row in enumerate(levels)}
    bosses.sort(key=lambda b: final_of.get(b[0], 99))
    for bid, entries in bosses:
        seen = [f'Level {i + 1} Minute {times[1::2][k] // 60}' for i, row in enumerate(levels) for k, b in enumerate(row) if b == bid]
        where = (' Kommt vor in: ' + ', '.join(seen) + '.') if seen else ''
        if any(key == bid for key, _, _, _ in finals):
            where += ' Die Wirkung bezeichnet die aktive Körperphase. Einzelne Bahnen können länger bestehen.'
        L += ['## ' + names.get(bid, bid) + ' (`' + bid + '`)', '',
              'Grundleben ' + f'{base_hp.get(bid, 0):,}'.replace(',', '.') + '.' + where, '',
              '| Nr. | Fähigkeit | Mechanik | Warnung | Wirkung | Grundschaden |', '|---|---|---|---|---|---|']
        for d in entries:
            L.append('| %d | %s | `%s` | %s | %s | %s |' % (d['id'], d['name'], d['mechanic'], g(d['warning']), g(d['active']), g(d['damage'])))
        if bid == 'storm_warden':
            L += ['', 'Ab Phase 3 sind die Warnungen von Feuerstrahl, Feuerbogen und Feuerschwenk 12 % kürzer. Ab Phase 2 wird die Magmaeruption zum Meteor-Schachbrett: Meteore fallen schräg auf eine Farbe des Bretts, der Einschlag trifft voll, danach brennen die Felder '
                  + g(float(board['burn_time'])) + ' s (ein Treffer alle 0,4 s mit ' + g(float(board['burn_share']) * 100) + ' % des Einschlags); die zweite Farbe folgt ' + g(float(board['second_delay'])) + ' s nach dem ersten Einschlag.']
        if bid == 'hydra':
            L += ['', 'Keine Markierungen am Boden: Jede Mechanik ist ein Körper in der Welt (Wasser, Eis, Blitz, Dunkelheit). Die Flut schadet je Berührung, der Nebel je Takt. '
                  'Geschriebener Kampf (`hydra_timeline`): Phasen bei 70 und 35 %, Kombinationen, Zwischenphase „Sturmflut“, schrumpfende Arena und Enrage („Ertrinkender Saal“) nach '
                  + g(float(re.search(r'#macro DULT_ENRAGE (\d+)', read('scripts/dragon_ultimate/dragon_ultimate.gml')).group(1))) + ' s der letzten Phase. Regeln: [[Boss-Design]] E4.']
        if bid == 'twins':
            L += ['', 'Ab Phase 2 wird Fähigkeit 3 zum Durchflug: Die Hexen fliegen in ' + g(float(board['strafe_dash'])) + ' s durch Zeilen (Feuer) und Spalten (Eis) des Bretts. Jede Bahn erscheint '
                  + g(float(board['strafe_lead'])) + ' s vorher und bleibt ' + g(float(board['strafe_linger'])) + ' s liegen (' + g(float(board['strafe_share']) * 100) + ' % des Schadens je Treffer). Die vier Felder diagonal zum Startfeld des Spielers bleiben frei.']
        L.append('')
    L += ['## Minibosse', '', '| Minute | Miniboss | ID | Grundleben |', '|---|---|---|---|']
    for i, (mid, mname, hp) in enumerate(minis[:3]):
        L.append('| %d | %s | `%s` | %s |' % (times[0::2][i] // 60, title(mname), mid, f'{int(hp):,}'.replace(',', '.')))
    L += ['', 'Die Minibosse haben eigene Angriffssätze (`boss_mini_rotation` in `scripts/boss_combat`), keine neun Fähigkeiten.', '']
    return '\n'.join(L)


def main() -> int:
    text = build()
    if '--check' in sys.argv:
        strip = lambda s: re.sub(r'(?m)^updated: .*$', '', s.replace('\r\n', '\n'))
        ok = OUT.exists() and strip(OUT.read_text(encoding='utf-8')) == strip(text)
        print('Bosskatalog: ' + ('aktuell' if ok else 'weicht vom Code ab (python tests/tools/write_boss_catalog.py)'))
        return 0 if ok else 1
    OUT.write_text(text, encoding='utf-8', newline='\r\n')
    print('geschrieben: ' + str(OUT.relative_to(ROOT)))
    return 0


if __name__ == '__main__':
    sys.exit(main())
