"""The talent net of the Godot version (K80, package 4 of K81): one net for every class, as in Path of Exile 2, every
class starting at its own point; small nodes with values, notable nodes with a noticeable effect and keystones that
change a rule and carry a drawback; the auto-hit stages as a small class tree beside it.

The values of the small nodes and the notable nodes of GameMaker (scripts/talents: talent_definitions and
talent_definitions_more) stay as they were: a talent with N ranks becomes a chain of N equal nodes (as the net of
15.12.2026 did). Nodes the GameMaker version did not have (the rings, the new notable nodes and the keystones) carry
"new": true - first values of the agent, untested (user 20.12.2026).

Layout: polar, centre (0, 0), y down. The four general areas lie on the axes (magic 0 deg right, survival 90 deg down,
fight 180 deg left, movement 270 deg up); the classes start on the diagonals between two of them (Samurai 225 deg
between fight and movement, Arkanistin 45 deg between magic and survival). The diagonals 135 and 315 deg have no class
yet (Held and Waldlaeufer are open): a notable and a keystone lie there. An inner ring joins the eight gates, an outer
ring the eight hubs.

    python tests/tools/godot/talent_net.py          writes godot/data/talent_net.json
    python tests/tools/godot/talent_net.py --check  compares the file and checks the net (reach, distances, texts)
"""
import json
import math
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
OUT = ROOT / "godot" / "data" / "talent_net.json"
VERSION = 1

R_START, R_RING, R_SPOKE0, R_SPOKE1, R_HUB, R_KEY = 250.0, 560.0, 650.0, 985.0, 1090.0, 1420.0

# key -> (text with {v}, kind: "pct" percent, "num" plain number, "sec" seconds, "flag" yes)
STATS = {
    "max_hp": ("+{v} maximales Leben", "num"), "move_pct": ("+{v} % Bewegungstempo", "pct"),
    "pickup": ("+{v} Sammelradius", "num"), "armor": ("+{v} Ruestung (Abzug je Treffer)", "num"),
    "dodge_cd": ("Ausweichrolle {v} s frueher bereit", "sec"), "cdr_pct": ("Abklingzeiten der Faehigkeiten -{v} %", "pct"),
    "regen": ("+{v} Leben pro Sekunde", "num"), "crit": ("+{v} % kritische Trefferchance", "pct"),
    "jump_pct": ("+{v} % Sprungweite", "pct"), "land_pct": ("Erholung nach Landung und Rolle {v} % kuerzer", "pct"),
    "dodge_pct": ("+{v} % Ausweichdistanz", "pct"), "sword_dmg_pct": ("Hiebe der Samurai +{v} % Schaden", "pct"),
    "sword_reach_pct": ("Hiebe der Samurai +{v} % Reichweite", "pct"), "haste": ("+{v} % Angriffstempo der Waffe", "pct"),
    "power": ("+{v} Power (Waffe und Faehigkeiten)", "num"), "area_pct": ("+{v} % Wirkflaeche", "pct"),
    "dr": ("{v} % weniger Schaden (Grenze 60 %)", "pct"), "mage_dmg_pct": ("Stabzauber der Arkanistin +{v} % Schaden", "pct"),
    "elem_pct": ("+{v} % Feuer-, Eis- und Blitzschaden der Faehigkeiten", "pct"), "hit_pct": ("Waffe +{v} % Schaden", "pct"),
    "spell_pct": ("Faehigkeiten +{v} % Schaden", "pct"), "critdmg_pct": ("Kritische Treffer +{v} % Schaden", "pct"),
    "flow_pct": ("Ab 80 % Leben: Faehigkeiten +{v} % Schaden", "pct"),
    "execute_pct": ("+{v} % Schaden gegen normale Gegner unter 30 % Leben", "pct"),
    "rush_pct": ("Nach einer Ausweichrolle 2 s lang +{v} % Bewegungstempo", "pct"),
    "last_stand": ("Einmal je Lauf laesst dich ein toedlicher Treffer mit 1 Leben zurueck, danach 1,5 s unverwundbar", "flag"),
    "war_breath": ("Jeder Abschluss der Waffe heilt 0,75 Leben je getroffenem Gegner in der Naehe (hoechstens 6)", "flag"),
    "despair": ("Unter 35 % Leben laeufst du 20 % schneller, und die Abklingzeiten laufen doppelt so schnell", "flag"),
    # new keys (notable nodes and keystones of the net, values of the agent)
    "finish_pct": ("Abschluesse der Waffe (Hiebe und Zauber 3, 6, 9) +{v} % Schaden", "pct"),
    "dur_pct": ("Felder der Faehigkeiten halten {v} % laenger", "pct"), "rx_pct": ("Reaktionen +{v} % Schaden", "pct"),
    "roll_strike": ("Nach einer Ausweichrolle trifft der naechste Waffenhieb mit +{v} % Schaden (2 s)", "pct"),
    "after_hit_dr": ("Nach einem Treffer 2 s lang {v} % weniger Schaden", "pct"),
    "kill_heal": ("Jeder 25. besiegte Gegner heilt {v} % deines Lebens", "pct"),
    "weapon_more": ("Waffe {v} % Schaden", "more"), "ability_more": ("Faehigkeiten {v} % Schaden", "more"),
    "dmg_more": ("Alle Treffer {v} % Schaden", "more"), "hp_more": ("Maximales Leben {v} %", "more"),
    "move_more": ("Bewegungstempo {v} %", "more"), "more_dr": ("{v} % weniger Schaden durch Treffer, auch ueber der Grenze", "pct"),
    "roll_fixed": ("Die Ausweichrolle ist nach {v} s wieder bereit", "secv"),
    "no_defense": ("Ruestung und Schadensminderung wirken nicht", "flag"),
    "cd_speed": ("Abklingzeiten laufen {v} % schneller, auch ueber der Grenze", "pct"),
    "heal_less": ("Heilung und Regeneration {v} % schwaecher", "pct"),
}


def fmt(key, v):
    text, kind = STATS[key]
    if kind == "flag":
        return text
    if kind in ("pct", "more"):
        n = v * 100.0
        s = ("%d" % round(n)) if abs(n - round(n)) < 1e-6 else ("%.1f" % n).replace(".", ",")
        if kind == "more":
            s = ("+" if v > 0 else "") + s
        return text.replace("{v}", s)
    if kind == "secv":
        return text.replace("{v}", ("%.1f" % v).replace(".", ","))
    s = ("%d" % round(v)) if abs(v - round(v)) < 1e-6 else (("%.2f" % v).rstrip("0").replace(".", ","))
    return text.replace("{v}", s)


nodes = {}
links = set()


def polar(a, r):
    t = math.radians(a)
    return round(math.cos(t) * r, 1), round(math.sin(t) * r, 1)


def node(nid, kind, name, a, r, stats=None, area="", icon="", new=False, klass="", downside=""):
    assert nid not in nodes, nid
    x, y = polar(a, r)
    nodes[nid] = {"id": nid, "kind": kind, "name": name, "x": x, "y": y, "stats": stats or {}, "area": area,
                  "icon": icon, "new": new, "klass": klass, "downside": downside}
    return nid


def link(a, b):
    assert a in nodes and b in nodes and a != b, (a, b)
    links.add(tuple(sorted((a, b))))


def chain(talents, a0, r0, a1, r1, area, klass="", new=False):
    """Places the ranks of talents [(id, name, ranks, stats)] evenly between two polar points; returns the ids."""
    ids = []
    total = sum(t[2] for t in talents)
    k = 0
    for tid, name, ranks, stats in talents:
        for rank in range(1, ranks + 1):
            u = k / max(1, total - 1)
            nid = node(f"{tid}_{rank}" if ranks > 1 or tid.startswith(("g_", "k_", "m_")) else tid, "small", name,
                       a0 + (a1 - a0) * u, r0 + (r1 - r0) * u, dict(stats), area, new=new, klass=klass)
            if ids:
                link(ids[-1], nid)
            ids.append(nid)
            k += 1
    return ids


def arc(prefix, a0, a1, r, n, theme, area):
    """n small new nodes on the circle r between two angles (the rings)."""
    ids = []
    for i in range(n):
        a = a0 + (a1 - a0) * (i + 1) / (n + 1)
        ids.append(node(f"{prefix}_{i + 1}", "small", theme[0], a, r, dict(theme[1]), area, new=True))
    for p, q in zip(ids, ids[1:]):
        link(p, q)
    return ids


# themes of the new small nodes of the rings: name, stats
THEME = {"fight": ("Wegkreuz der Klinge", {"hit_pct": .03}), "magic": ("Wegkreuz der Formeln", {"spell_pct": .03}),
         "move": ("Wegkreuz des Windes", {"move_pct": .02}), "survive": ("Wegkreuz des Lebens", {"max_hp": 5}),
         "fight_s": ("Weg der Klinge", {"hit_pct": .02}), "magic_s": ("Weg der Formeln", {"spell_pct": .02}),
         "move_s": ("Weg des Windes", {"move_pct": .015}), "survive_s": ("Weg des Lebens", {"max_hp": 4})}
AXES = {0: "magic", 90: "survive", 180: "fight", 270: "move"}

# ---------------------------------------------------------------- inner ring: eight gates, two nodes between each pair
gates = {}
for a in range(0, 360, 45):
    area = AXES.get(a, "")
    if area:
        gates[a] = node(f"gate_{a}", "small", THEME[area][0], a, R_RING, dict(THEME[area][1]), area, new=True)
    else:   # a diagonal: the mix of both neighbours
        l, r = AXES[(a - 45) % 360], AXES[(a + 45) % 360]
        st = dict(THEME[l + "_s"][1])
        st.update(THEME[r + "_s"][1])
        gates[a] = node(f"gate_{a}", "small", "Kreuzung", a, R_RING, st, "", new=True)
for a in range(0, 360, 45):
    b = (a + 45) % 360
    near_a, near_b = AXES.get(a) or AXES[b], AXES.get(b) or AXES[a]
    ids = [node(f"ring_{a}_1", "small", THEME[near_a + "_s"][0], a + 15, R_RING, dict(THEME[near_a + "_s"][1]), near_a, new=True),
           node(f"ring_{a}_2", "small", THEME[near_b + "_s"][0], a + 30, R_RING, dict(THEME[near_b + "_s"][1]), near_b, new=True)]
    link(gates[a], ids[0])
    link(ids[0], ids[1])
    link(ids[1], gates[b])


terminals = []                         # outer ends of the outermost spokes: joined to the outer ring at the end


def sector(a, spokes, hub, key_path=None, keystone=None, width=21.0):
    """A general area or a class area outward of the gate at angle a: spokes of chains side by side (each may end in a
    notable node), joined in the middle; a hub on the outer ring; maybe a path to a keystone."""
    n = len(spokes)
    rows = []
    for i, (talents, end) in enumerate(spokes):
        sa = a + (-width + 2 * width * i / max(1, n - 1) if n > 1 else 0.0)
        area = spokes[i][0][0][4] if len(spokes[i][0][0]) > 4 else ""
        ids = chain([t[:4] for t in talents], sa, R_SPOKE0, sa, R_SPOKE1, talents[0][4] if len(talents[0]) > 4 else "",
                    klass=talents[0][5] if len(talents[0]) > 5 else "")
        link(gates[a], ids[0])
        if end:
            nid = node(end[0], "notable", end[1], sa, R_SPOKE1 + 72.0, end[2], end[3], icon=end[4], new=end[5])
            link(ids[-1], nid)
            ids.append(nid)
        rows.append(ids)
    terminals.extend([rows[0][-1], rows[-1][-1]] if n > 1 else [])
    for p, q in zip(rows, rows[1:]):   # a rung between neighbouring spokes in their middle
        link(p[min(2, len(p) - 1)], q[min(2, len(q) - 1)])
    hid = node(hub[0], "notable", hub[1], a, R_HUB, hub[2], hub[3], icon=hub[4], new=hub[5])
    mid = rows[(n - 1) // 2] if n % 2 else None
    for ids in (rows[n // 2 - 1:n // 2 + 1] if n % 2 == 0 else [mid]):
        link(ids[-1] if nodes[ids[-1]]["kind"] == "small" else ids[-2], hid)
    if keystone:
        ids = chain([t[:4] for t in key_path], a, R_HUB + 75.0, a, R_KEY - 80.0, key_path[0][4], new=key_path[0][5] if len(key_path[0]) > 5 else False)
        link(hid, ids[0])
        kid = node(keystone[0], "keystone", keystone[1], a, R_KEY, keystone[2], keystone[3], icon=keystone[4], new=True, downside=keystone[5])
        link(ids[-1], kid)
    return rows, hid


# ---------------------------------------------------------------- the four general areas (values of GameMaker)
S = "survive"
F = "fight"
M = "magic"
V = "move"
fight_rows, fight_hub = sector(180, [
    ([("g_arms", "Waffenkunde", 3, {"hit_pct": .04}, F), ("g_arms2", "Wuchtige Hiebe", 3, {"hit_pct": .05}, F)],
     ("g_exec", "Hinrichtung", {"execute_pct": .25}, F, "207", False)),
    ([("g_tempo", "Schnelle Hand", 3, {"haste": .03}, F), ("g_tempo2", "Wirbelnde Hand", 3, {"haste": .03}, F)], None),
    ([("g_luck", "Glueckstreffer", 3, {"crit": .02}, F), ("g_critd", "Toedliche Praezision", 3, {"critdmg_pct": .08}, F)],
     ("n_cold_eye", "Kalter Blick", {"crit": .05, "critdmg_pct": .25}, F, "207", True)),
], ("n_echo", "Klingenecho", {"finish_pct": .25}, F, "202", True),
    key_path=[("n_fight_key", "Pfad der Klinge", 2, {"hit_pct": .04}, F, True)],
    keystone=("x_oath", "Klingenschwur", {"weapon_more": .4, "ability_more": -.25}, F, "202",
              "Faehigkeiten -25 % Schaden"))

magic_rows, magic_hub = sector(0, [
    ([("g_spell", "Zauberkraft", 3, {"spell_pct": .04}, M), ("g_spell2", "Entfesselte Magie", 3, {"spell_pct": .05}, M)],
     ("g_surge", "Machtfluss", {"flow_pct": .2}, M, "211", False)),
    ([("g_focus", "Konzentration", 3, {"cdr_pct": .02}, M), ("g_haste", "Schnelle Formeln", 3, {"cdr_pct": .02}, M)], None),
    ([("g_wide", "Weite Wirkung", 3, {"area_pct": .04}, M), ("g_elem", "Elementarkunde", 3, {"elem_pct": .04}, M)],
     ("n_chain", "Kettenreaktion", {"rx_pct": .25}, M, "218", True)),
], ("n_echo_field", "Nachhall", {"dur_pct": .2, "area_pct": .06}, M, "209", True),
    key_path=[("n_magic_key", "Pfad der Formeln", 2, {"spell_pct": .04}, M, True)],
    keystone=("x_devotion", "Arkane Hingabe", {"ability_more": .25, "weapon_more": -.4}, M, "211",
              "Waffe -40 % Schaden"))

move_rows, move_hub = sector(270, [
    ([("g_stride", "Leichtfuessig", 3, {"move_pct": .03}, V), ("g_swift", "Schnelle Beine", 3, {"move_pct": .02}, V)],
     ("g_rush", "Windschritt", {"rush_pct": .25}, V, "203", False)),
    ([("g_breath", "Zweiter Atem", 3, {"dodge_cd": .1}, V), ("g_wind", "Rueckenwind", 3, {"dodge_cd": .08}, V)], None),
    ([("g_leap", "Weiter Sprung", 3, {"jump_pct": .06, "land_pct": .08}, V), ("g_roll", "Gewandte Rolle", 3, {"dodge_pct": .06}, V)], None),
    ([("g_scav", "Sammlerblick", 2, {"pickup": 12}, V), ("g_magnet", "Sog", 3, {"pickup": 14}, V), ("g_land", "Sichere Landung", 1, {"land_pct": .08, "jump_pct": .04}, V)],
     ("n_harvest", "Weite Ernte", {"pickup": 40, "move_pct": .05}, V, "216", True)),
], ("n_shadow_step", "Schattenschritt", {"roll_strike": .4}, V, "204", True),
    key_path=[("g_glide", "Weite Rolle", 3, {"dodge_pct": .05}, V)],
    keystone=("x_dancer", "Taenzerin", {"roll_fixed": .6, "no_defense": 1}, V, "204",
              "Ruestung und Schadensminderung wirken nicht"))

survive_rows, survive_hub = sector(90, [
    ([("g_vigor", "Zaehigkeit", 3, {"max_hp": 6}, S), ("g_heart", "Grosses Herz", 3, {"max_hp": 8}, S)],
     ("g_last", "Ueberlebenswille", {"last_stand": 1}, S, "205", False)),
    ([("g_hide", "Schutzhaut", 3, {"armor": .4}, S), ("g_wall", "Bollwerk", 3, {"armor": .5}, S)],
     ("n_victory", "Siegeszug", {"kill_heal": .02}, S, "215", True)),
    ([("g_mend", "Lebenskraft", 2, {"regen": .15}, S), ("g_blood", "Heilendes Blut", 3, {"regen": .15}, S)],
     ("g_warbreath", "Kriegeratem", {"war_breath": 1}, S, "213", False)),
    ([("g_guard", "Standhaft", 3, {"dr": .015}, S)], ("g_despair", "Notwehr", {"despair": 1}, S, "217", False)),
], ("n_second_skin", "Zweite Haut", {"after_hit_dr": .25}, S, "214", True),
    key_path=[("g_titan", "Titanenkraft", 3, {"max_hp": 12}, S)],
    keystone=("x_stone", "Steinerne Haut", {"more_dr": .3, "move_more": -.15}, S, "214", "Bewegungstempo -15 %"))

# ---------------------------------------------------------------- the classes (values of GameMaker)
CLASSES = {"samurai": 225, "mage": 45}
starts = {}
K = "samurai"
starts[K] = node("start_samurai", "start", "Samurai", 225, R_START, {}, "", icon="k_core", klass=K)
for tal, gate in (([("k_edge", "Geschliffene Klinge", 3, {"sword_dmg_pct": .06})], 225),
                  ([("k_rhythm", "Fliessender Schritt", 3, {"haste": .04})], 180),
                  ([("k_step", "Kampfschritt", 3, {"move_pct": .02})], 270)):
    a1 = gate + (12 if gate == 180 else (-12 if gate == 270 else 0))
    ids = chain(tal, 225 + (a1 - 225) * 0.3, R_START + 85, a1, R_RING - 85, F if gate != 270 else V, klass=K)
    link(starts[K], ids[0])
    link(ids[-1], gates[gate])
sam_rows, sam_hub = sector(225, [
    ([("k_reach", "Langer Arm", 3, {"sword_reach_pct": .06}, F, K), ("k_far", "Mondbogen", 3, {"sword_reach_pct": .05}, F, K)], None),
    ([("k_edge2", "Meisterschliff", 3, {"sword_dmg_pct": .05}, F, K), ("k_master", "Meisterschaft", 3, {"sword_dmg_pct": .06}, F, K)], None),
    ([("k_crit", "Schwachstelle", 3, {"crit": .02}, F, K), ("k_fast", "Schlagfolge", 3, {"haste": .03}, F, K)], None),
    ([("k_guard", "Kampfhaerte", 3, {"max_hp": 8}, S, K), ("k_stance", "Ruhige Mitte", 2, {"armor": .5}, S, K)], None),
], ("n_blade_master", "Klingenmeisterin", {"sword_dmg_pct": .1, "sword_reach_pct": .08}, F, "k_flow", True), width=15.0)

K = "mage"
starts[K] = node("start_mage", "start", "Arkanistin", 45, R_START, {}, "", icon="m_core", klass=K)
for tal, gate in (([("m_power", "Arkane Macht", 3, {"power": 1})], 45),
                  ([("m_flow_cd", "Zauberfluss", 3, {"cdr_pct": .03})], 0),
                  ([("m_ward", "Arkaner Schild", 2, {"dr": .04})], 90)):
    a1 = gate + (12 if gate == 0 else (-12 if gate == 90 else 0))
    ids = chain(tal, 45 + (a1 - 45) * 0.3, R_START + 85, a1, R_RING - 85, M if gate != 90 else S, klass=K)
    link(starts[K], ids[0])
    link(ids[-1], gates[gate])
mage_rows, mage_hub = sector(45, [
    ([("m_glyph", "Weite Glyphen", 3, {"area_pct": .05}, M, K), ("m_far", "Sternenweite", 3, {"area_pct": .04}, M, K)], None),
    ([("m_edge2", "Sternenmacht", 3, {"mage_dmg_pct": .05}, M, K), ("m_master", "Meisterschaft", 3, {"mage_dmg_pct": .06}, M, K)], None),
    ([("m_elem", "Elementarfokus", 3, {"elem_pct": .05}, M, K), ("m_crit", "Schwachstelle", 3, {"crit": .02}, M, K)], None),
    ([("m_guard", "Kampfhaerte", 3, {"max_hp": 8}, S, K), ("m_step", "Kampfschritt", 3, {"move_pct": .02}, S, K)], None),
    ([("m_fast", "Schlagfolge", 3, {"haste": .03}, M, K)], None),
], ("n_star_master", "Sternenmeisterin", {"mage_dmg_pct": .1, "area_pct": .06}, M, "m_flow", True), width=16.0)

# ---------------------------------------------------------------- the free diagonals: a notable and a keystone each
for a, rows, notable, keystone in (
        (135, [("n_iron_path", "Weg des Eisens", 3, {"max_hp": 5, "hit_pct": .02})],
         ("n_iron_will", "Eisenwille", {"max_hp": 20, "armor": 1}, S, "214", True),
         ("x_fury", "Zerbrechlicher Zorn", {"dmg_more": .3, "hp_more": -.3}, F, "205", "Maximales Leben -30 %")),
        (315, [("n_wind_path", "Weg der Brise", 3, {"move_pct": .02, "cdr_pct": .01})],
         ("n_whisper", "Windgefluester", {"cdr_pct": .05, "move_pct": .04}, V, "210", True),
         ("x_flying", "Fliegende Formeln", {"cd_speed": .3, "heal_less": .5}, M, "210", "Heilung und Regeneration 50 % schwaecher"))):
    ids = chain(rows, a, R_SPOKE0, a, R_SPOKE1 - 60, "", new=True)
    link(gates[a], ids[0])
    nid = node(notable[0], "notable", notable[1], a, R_HUB, notable[2], notable[3], icon=notable[4], new=True)
    link(ids[-1], nid)
    p = chain([(f"{notable[0]}_key", "Schwelle", 2, {"max_hp": 4} if a == 135 else {"move_pct": .015})], a, R_HUB + 90, a, R_KEY - 90, "", new=True)
    link(nid, p[0])
    kid = node(keystone[0], "keystone", keystone[1], a, R_KEY, keystone[2], keystone[3], icon=keystone[4], new=True, downside=keystone[5])
    link(p[-1], kid)

# ---------------------------------------------------------------- outer ring between the eight hubs
hubs = {0: magic_hub, 45: mage_hub, 90: survive_hub, 135: "n_iron_will", 180: fight_hub, 225: sam_hub, 270: move_hub, 315: "n_whisper"}
for a in range(0, 360, 45):
    b = (a + 45) % 360
    near_a, near_b = AXES.get(a) or AXES[b], AXES.get(b) or AXES[a]
    p = node(f"outer_{a}_1", "small", THEME[near_a + "_s"][0], a + 15, R_HUB + 10, dict(THEME[near_a + "_s"][1]), near_a, new=True)
    q = node(f"outer_{a}_2", "small", THEME[near_b + "_s"][0], a + 30, R_HUB + 10, dict(THEME[near_b + "_s"][1]), near_b, new=True)
    link(hubs[a], p)
    link(p, q)
    link(q, hubs[b])

# the outer ends of the outermost spokes join the nearest node of the outer ring: a net, no dead ends
for t in terminals:
    best = min((n for n in nodes.values() if n["id"].startswith("outer_")),
               key=lambda n: math.hypot(n["x"] - nodes[t]["x"], n["y"] - nodes[t]["y"]))
    if math.hypot(best["x"] - nodes[t]["x"], best["y"] - nodes[t]["y"]) < 190.0:
        link(t, best["id"])

# ---------------------------------------------------------------- the class trees: the auto-hit stages in their order
# need: talent points the class must have spent in the net before (the small nodes GameMaker asked for: k_edge 2,
# k_rhythm 3, k_edge2 2, k_fast 2), so the stages come at the same account levels as before
TREES = {
    "samurai": [
        ("k_core_1", "Schwertfolge I", {"weapon_hit": 1}, 2, "Hieb 2: der Stich.", "k_core"),
        ("k_core_2", "Schwertfolge II", {"weapon_hit": 1}, 2, "Hieb 3: der Faecher. Combo 1 ist vollstaendig.", "k_core"),
        ("k_flow", "Klingentanz", {"weapon_flow": 1}, 5, "Combo 2 (Hiebe 4 bis 6): drei schnelle Schnitte rundum. Jeder Abschluss der Combos 1 und 2 gibt eine Ladung; mit zwei Ladungen folgt Combo 2.", "k_flow"),
        ("k_form2_1", "Ladung I", {"combo_charge": 1}, 7, "Die Schwertkreise des Finales tragen das Element dieses Knotens (mit dem Elementarkonto).", "k_flow"),
        ("k_form2_2", "Ladung II", {"combo_charge": 1}, 7, "Schwertkreise des Finales +50 % Schaden.", "k_flow"),
        ("k_form3_1", "Finale I", {"weapon_nine": 1}, 9, "Finale (Hiebe 7 bis 9) mit drei Ladungen: zwei schnelle Hiebe, 2 s Aufladen, ein Schnitt rundum, danach drei Schwertkreise. Treffer unterbrechen es nicht.", "k_core"),
        ("k_form3_2", "Finale II", {"weapon_nine": 1}, 9, "Rundumschnitt des Finales +50 % Schaden.", "k_core")],
    "mage": [
        ("m_core_1", "Sternenfolge I", {"weapon_hit": 1}, 2, "Zauber 2: die Sternensichel.", "m_core"),
        ("m_core_2", "Sternenfolge II", {"weapon_hit": 1}, 2, "Zauber 3: der Glyphenkreis.", "m_core"),
        ("m_flow", "Sternensturm", {"weapon_flow": 1}, 5, "Zauber 4 bis 6. Ohne Treffer wiederholen sich 4-5-6; ein Treffer setzt die Folge auf den Anfang.", "m_flow"),
        ("m_form2_1", "Ladung I", {"combo_charge": 1}, 7, "Jeder Abschluss gibt eine Ladung; drei entladen sich von selbst als Arkane Welle. Ein Treffer setzt nur die Folge zurueck, die Ladungen bleiben.", "m_flow"),
        ("m_form2_2", "Ladung II", {"combo_charge": 1}, 7, "Entladung +50 % Schaden.", "m_flow"),
        ("m_form3_1", "Combo 7-9 und Makellos I", {"weapon_nine": 1}, 9, "Zauber 7 bis 9, danach Schleife 7-8-9. Jeder Zauber 9 ohne Treffer gibt eine Makellos-Ladung; drei entladen sich als Sternenstrahl. Jeder Treffer loescht sie.", "m_core"),
        ("m_form3_2", "Combo 7-9 und Makellos II", {"weapon_nine": 1}, 9, "Sternenstrahl +50 % Schaden.", "m_core")]}


def build():
    for n in nodes.values():
        if n["kind"] == "start":
            n["text"] = ["Startpunkt der %s." % n["name"]]
        else:
            n["text"] = [fmt(k, v) for k, v in n["stats"].items()]
    trees = {}
    for k, rows in TREES.items():
        trees[k] = [{"id": r[0], "name": r[1], "stats": r[2], "need": r[3], "text": [r[4]], "icon": r[5]} for r in rows]
    return {"version": VERSION, "starts": starts, "nodes": sorted(nodes.values(), key=lambda n: n["id"]),
            "links": sorted([list(l) for l in links]), "trees": trees,
            "values": {k: list(v) for k, v in sorted(STATS.items())}}   # text and kind of every value (the totals of the window)


def check(data):
    problems = []
    adj = {n["id"]: set() for n in data["nodes"]}
    for a, b in data["links"]:
        adj[a].add(b)
        adj[b].add(a)
    for k, s in data["starts"].items():
        seen, todo = {s}, [s]
        while todo:
            for m in adj[todo.pop()]:
                if m not in seen:
                    seen.add(m)
                    todo.append(m)
        if len(seen) != len(adj):
            problems.append("%s reaches %d of %d nodes" % (k, len(seen), len(adj)))
    pts = [(n["id"], n["x"], n["y"], n["kind"]) for n in data["nodes"]]
    for i in range(len(pts)):
        for j in range(i + 1, len(pts)):
            d = math.hypot(pts[i][1] - pts[j][1], pts[i][2] - pts[j][2])
            if d < 44.0:
                problems.append("too close: %s %s (%.0f)" % (pts[i][0], pts[j][0], d))
    for n in data["nodes"]:
        if n["kind"] != "start" and not n["text"]:
            problems.append("no text: " + n["id"])
        if n["kind"] == "keystone" and not n["downside"]:
            problems.append("keystone without drawback: " + n["id"])
        for k in n["stats"]:
            if k not in STATS:
                problems.append("unknown value %s in %s" % (k, n["id"]))
        if any(ch in n["name"] + "".join(n["text"]) for ch in "äöüÄÖÜß"):
            problems.append("umlaut in " + n["id"])
    return problems


def main():
    data = build()
    problems = check(data)
    text = json.dumps(data, ensure_ascii=False, indent=1) + "\n"
    if "--check" in sys.argv:
        if not OUT.exists() or OUT.read_text(encoding="utf-8") != text:
            problems.append("godot/data/talent_net.json is not up to date (run tests/tools/godot/talent_net.py)")
        for p in problems:
            print("FAIL", p)
        kinds = {}
        for n in data["nodes"]:
            kinds[n["kind"]] = kinds.get(n["kind"], 0) + 1
        print("PASS" if not problems else "FAIL", "talent net: %d nodes %s, %d links" % (len(data["nodes"]), kinds, len(data["links"])))
        sys.exit(1 if problems else 0)
    for p in problems:
        print("WARN", p)
    OUT.write_text(text, encoding="utf-8", newline="\n")
    print("wrote", OUT.relative_to(ROOT), len(data["nodes"]), "nodes")


if __name__ == "__main__":
    main()
