"""Godot version (K81): the numbers of the abilities, converted from the GameMaker sources (nothing is typed by hand).

    python tests/tools/godot/build_abilities.py

Reads  FirstGame_ArtPack/vfx/spell_v2/catalog.json   every ability with its numbers (the source of scripts/spell_v2_catalog)
       scripts/spell, scripts/spell_v2               places, the factor after the bot measurement
       scripts/forms, scripts/form_*, scripts/passives_v3   value formulas of the passives, the numbers of the forms
       scripts/gameplay, scripts/gameplay_polish, scripts/spell_autocast, scripts/survivor_balance   single numbers that stand in the code
       objects/ObjectPlayer/Create_0.gml             the drawn size of the hero
       scripts/style_colors, scripts/elements        the colours of the elements
       tests/tools/godot/ability_tune.json           the balancing of the Godot version (user 22.12.2026): a factor on the
                                                     damage of every ability at the ranks 1, 5, 6 and 9, measured by
                                                     tests/tools/godot/balance.py; the other ranks lie between them
Writes godot/data/abilities.json                     what the game reads (godot/scripts/sim/ability_data.gd)
       godot/tests/abilities_reference.json          the values of every rank, computed here after the GameMaker formulas;
                                                     the Godot tests compare their own computation with it

Formulas of the passives stay formulas (text): Godot evaluates them with the rank `lv`, the hero's power `pw` and the
factor `k` of the ability; `gm_round` is GameMaker's round (half to even).
"""
import json
import math
import os
import re
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tests" / "tools" / "assets"))
import art_paths as AP  # noqa: E402

CATALOG = AP.SPELL_CATALOG
OUT = ROOT / "godot" / "data" / "abilities.json"
REF = ROOT / "godot" / "tests" / "abilities_reference.json"
TUNE = Path(__file__).with_name("ability_tune.json")
POWERS = [2.0, 7.85]              # the hero's power at level 1 and at level 40 (2 + 39 * 0.15)
DROP = ("icon_sprite_name", "implemented", "cue")


def gml(name):
    return (ROOT / "scripts" / name / f"{name}.gml").read_text(encoding="utf-8")


def need(pattern, text, what, flags=0):
    m = re.search(pattern, text, flags)
    if not m:
        sys.exit(f"build_abilities: anchor not found: {what}")
    return m


def body(text, func):
    """The body of a GML function (from its opening brace to the matching one)."""
    m = need(r"function " + re.escape(func) + r"\s*\([^)]*\)\s*\{", text, f"function {func}")
    depth, i = 1, m.end()
    while depth and i < len(text):
        depth += {"{": 1, "}": -1}.get(text[i], 0)
        i += 1
    return text[m.end():i - 1]


def strip_comments(text):
    return re.sub(r"//[^\n]*", "", text)


def split_top(text, sep=","):
    out, depth, cur = [], 0, ""
    for ch in text:
        if ch in "([{":
            depth += 1
        elif ch in ")]}":
            depth -= 1
        if ch == sep and depth == 0:
            out.append(cur)
            cur = ""
        else:
            cur += ch
    if cur.strip():
        out.append(cur)
    return out


def num(text):
    v = float(text)
    return int(v) if v == int(v) and "." not in text else v


def struct(text):
    """A flat GML struct literal of numbers and number lists: {a:1,b:.5,c:[1,2]}."""
    out = {}
    for part in split_top(strip_comments(text)):
        if ":" not in part:
            continue
        k, v = part.split(":", 1)
        k, v = k.strip(), v.strip()
        if v.startswith("["):
            out[k] = [num(x.strip()) for x in v[1:-1].split(",") if x.strip()]
        else:
            out[k] = num(v)
    return out


def formulas(text, func):
    """`case 501:return {radius:70+5*lv,...};` of a value function -> {id: {field: formula}}."""
    out = {}
    for m in re.finditer(r"case (\d+):return \{([^}]*)\};", body(text, func)):
        fields = {}
        for part in split_top(m.group(2)):
            k, v = part.split(":", 1)
            fields[k.strip()] = v.strip()
        out[int(m.group(1))] = fields
    return out


def to_godot(expr):
    """A GML formula as text Godot's Expression reads: numbers as reals (no whole-number division), round -> gm_round."""
    e = re.sub(r"(?<![\w.])\.(\d)", r"0.\1", expr)
    e = re.sub(r"(?<![\w.])(\d+)(?![\w.])", r"\1.0", e)
    return re.sub(r"\bround\(", "gm_round(", e)


def evaluate(expr, lv, pw, k):
    e = re.sub(r"(?<![\w.])\.(\d)", r"0.\1", expr)
    return eval(e, {"__builtins__": {}}, {"lv": float(lv), "pw": pw, "k": k, "round": round, "floor": math.floor,
                                            "min": min, "max": max, "clamp": lambda v, a, b: max(a, min(b, v))})


def colours(text):
    return ["#%02x%02x%02x" % tuple(int(v) for v in c) for c in re.findall(r"make_color_rgb\((\d+),(\d+),(\d+)\)", text)]


def elements():
    """The seven elements of the forms with the ramp [core, light, body, shadow] of their own effects (style_ramp)."""
    style = gml("style_colors")
    base = body(style, "style_base")
    ramps = {int(m.group(1)): colours(m.group(2)) for m in re.finditer(r"case (\d+):return \[([^\]]*)\]", base)}
    steel = need(r"return \[c_white,([^\]]*)\];", base, "steel ramp")
    ramps[0] = ["#ffffff"] + colours(steel.group(1))
    accent = colours(need(r"function style_accent[^\n]*", style, "style_accent").group(0))[1]
    lean = float("0" + need(r"merge_color\(r\[1\],style_accent\(0\),(\.\d+)\)", style, "own accent share").group(1))

    def own(ramp):
        a = [int(accent[i:i + 2], 16) for i in (1, 3, 5)]
        c = [int(ramp[1][i:i + 2], 16) for i in (1, 3, 5)]
        light = "#%02x%02x%02x" % tuple(round(c[i] + (a[i] - c[i]) * lean) for i in range(3))
        return [ramp[0], light, ramp[2], ramp[3]]

    defs = body(gml("elements"), "element_definitions")
    out = [{"key": m.group(1), "name": m.group(2), "ramp": own(ramps[int(m.group(3))])}
           for m in re.finditer(r'\{id:"(\w+)",name:"(\w+)",vfx:(\d+)', defs)]
    if len(out) != 7:
        sys.exit("build_abilities: seven elements expected")
    return out, own(ramps[0])


# Where the Godot version deliberately differs from the template (DECISIONS): numbers beside the code of a form and
# the text of an ability. Karussell (user 22.12.2026): no grabbing and throwing, damage and a push in pulses.
GODOT_CFG = {"nova": {"car_pulses": 3, "car_gap": 0.6, "car_part": 0.34, "car_push": 420}}
GODOT_CFG_GONE = {"nova": ("car_grab", "car_cap", "car_throw", "car_ring")}
GODOT_TEXT = {643: "Ein Ring aus Wind kreist um den Helden. Er verletzt, wer darin steht, und stoesst ihn in Abstaenden weg. "
                   "Ab Rang 6 erfasst er etwa das halbe Bild."}


# The sixth passive form (user 22.12.2026, no template): Heilung. Its neutral version is the Erneuerung (301) of the
# template, which gets the form; the seven element versions are new. Formulas as those of the template (lv = rank).
HEAL_FASSUNGEN = [
    (750, "Phoenixfeder", "Von jedem Treffer kommt ein Teil in den naechsten Sekunden zurueck.", {"share": "0.20+0.04*lv", "over": "4.0"}),
    (751, "Eisherz", "Faellst du unter 40 % Leben, heilt dich das Eisherz sofort kraeftig. Danach braucht es 20 s.",
     {"part": "0.18+0.03*lv", "below": "0.4", "every": "20.0"}),
    (752, "Herzschlag", "Jeder fuenfte Angriff deiner Waffe, der trifft, heilt dich.", {"heal": "1.5+0.8*lv", "every": "5.0"}),
    (753, "Aufwind", "Jede Rolle und jeder Sprung heilt dich.", {"heal": "2.0+1.1*lv", "every": "1.5"}),
    (754, "Heilquelle", "Unter dir entspringt regelmaessig eine Quelle. Wer darin steht, heilt.",
     {"heal": "2.0+1.2*lv", "every": "16.0", "dur": "5.0", "radius": "60.0"}),
    (755, "Lichtsamen", "Gefallene Gegner lassen Lichter zurueck. Wer eines aufsammelt, heilt.",
     {"heal": "1.0+0.6*lv", "every": "10.0", "dur": "8.0"}),
    (756, "Seelenmahl", "Jeder Gegner, der in deiner Naehe faellt, gibt dir ein wenig Leben.",
     {"heal": "0.25+0.12*lv", "radius": "130.0", "cap": "4.0"}),
]
HEAL_CHOICES = [["f_pheal", "Kraeftige Heilung", "Heilt 30 % mehr.", "f_pover", "Ueberfluss", "Heilung ueber volles Leben wird Schild (bis 10 % des Lebens)."],
                ["f_pcalm", "Atempause", "Ohne Treffer seit 4 s heilt sie 50 % mehr.", "f_pneed", "In der Not", "Unter 35 % Leben heilt sie 50 % mehr."],
                ["f_pafter", "Nachwirkung", "Jede Heilung kommt zu einem Drittel noch einmal ueber 3 s.", "f_pguard", "Schutz",
                 "Nach einer Heilung 3 s lang 12 % weniger Schaden."]]


def add_heal_form(catalog, passive):
    neutral = next(d for d in catalog if d["id"] == 301)
    neutral.update({"pool": True, "form_key": "heilung", "mechanic": "form_heilung", "fassung": [f[0] for f in HEAL_FASSUNGEN]})
    for el, (sid, name, desc, fields) in enumerate(HEAL_FASSUNGEN):
        assert not any(d["id"] == sid or d["title"] == name for d in catalog), name
        catalog.append({"id": sid, "name": name, "title": name, "type": 2, "max_level": 9, "pool": False, "bonus_per_level": 1, "desc": desc,
                        "mechanic": "form_heilung", "element": 0, "form": 301, "form_el": el})
        passive[sid] = dict(fields)


def write(path, text):
    """Writes through a file beside it: on Windows another program may hold the old one mapped for a moment."""
    tmp = path.with_name(path.name + ".tmp")
    tmp.write_text(text, encoding="utf-8")
    for attempt in range(40):
        try:
            os.replace(tmp, path)
            return
        except OSError:
            time.sleep(0.25)
    os.replace(tmp, path)


def cfg_tables():
    """Every `fm_<name>_cfg` struct of the forms (numbers of the abilities that stand beside their code)."""
    out = {}
    for path in sorted((ROOT / "scripts").glob("form*/form*.gml")):
        text = path.read_text(encoding="utf-8")
        for m in re.finditer(r"function fm_(\w+)_cfg\(\)\s*\{\s*static c=\{(.*?)\};", text, re.S):
            out["element" if m.group(1) == "el" else m.group(1)] = struct(m.group(2))
    for name, keys in GODOT_CFG_GONE.items():
        for k in keys:
            out[name].pop(k, None)
    for name, values in GODOT_CFG.items():
        out[name].update(values)
    return out


def choice_rows(text, func):
    """`D[$ "401"]=[[key A, name A, text A, key B, name B, text B], ...];` of the choice ranks (fmc_form_defs,
    spell_variant_defs) -> {id: rows of ranks 3, 6 and 9}; the text constants of the function (DMG="...") resolved."""
    b = body(text, func)
    consts = dict(re.findall(r'\b([A-Z]{2,})="([^"]*)"', b))
    out = {}
    for m in re.finditer(r'D\[\$ "(\d+)"\]=(\[\[.*?\]\]);', b, re.S):
        src = re.sub(r'"[^"]*"|\b[A-Z]{2,}\b', lambda q: q.group(0) if q.group(0).startswith('"') else json.dumps(consts[q.group(0)]), m.group(2))
        rows = json.loads(src)
        if len(rows) != 3 or any(len(r) != 6 for r in rows):
            sys.exit(f"build_abilities: choice rows of {m.group(1)} in {func}: three rows of six expected")
        out[m.group(1)] = rows
    if not out:
        sys.exit(f"build_abilities: no choice rows in {func}")
    return out


def reactions():
    """The reactions of two elements (rx_pair: name and card line of the 21 pairs), the rows of their fusions
    (fmc_fusion_defs: ranks 3, 6 and 9 by the pattern of the pair) and the times of scripts/reactions (RX_*)."""
    rx = gml("reactions")
    pairs = {k: {"name": n, "text": t} for k, n, t in
             re.findall(r'T\[\$ "(\d_\d)"\]=\{name:"([^"]*)",text:"([^"]*)"\};', body(rx, "rx_pair"))}
    if len(pairs) != 21:
        sys.exit(f"build_abilities: rx_pair: 21 pairs expected, found {len(pairs)}")
    b = body(gml("form_choices"), "fmc_fusion_defs")
    consts = dict(re.findall(r'\b([A-Z]{2,})="([^"]*)"', b))

    def arg(s):
        s = s.strip()
        return s[1:-1] if s.startswith('"') else consts[s]
    patterns = {m.group(1): [[arg(a) for a in split_top(r)] for r in re.findall(r"R\(([^)]*)\)", m.group(2))]
                for m in re.finditer(r"var (\w+)=\[(R\(.*?\)(?:,R\(.*?\))*)\];", b)}
    keys = [k.strip() for k in split_top(need(r"var K=\[(.*?)\];", b, "fmc_fusion_defs keys", re.S).group(1))]
    fusion = {}
    for i in range(0, len(keys), 2):
        rows = patterns[keys[i + 1]]
        if len(rows) != 3 or any(len(r) != 6 for r in rows):
            sys.exit(f"build_abilities: fusion rows of {keys[i]}: three rows of six expected")
        fusion[keys[i].strip('"')] = {"pattern": keys[i + 1], "rows": rows}
    if set(fusion) != set(pairs):
        sys.exit("build_abilities: fmc_fusion_defs and rx_pair name different pairs")
    times = {n.lower(): num(v) for n, v in re.findall(r"#macro RX_(IGNITE_DUR|HOLD_IO|SPELL_GAP|SPELL_QUEUE) ([\d.]+)", rx)}
    if len(times) != 4:
        sys.exit("build_abilities: RX_IGNITE_DUR, RX_HOLD_IO, RX_SPELL_GAP, RX_SPELL_QUEUE expected")
    return {"pairs": pairs, "fusion": fusion, "times": times}


# The forms without an element are weakened only by this power of their factor: the user called the start of a run
# good and only what comes with the elements too strong (22.12.2026).
NEUTRAL_POWER = 0.5


def tune_ranks(t):
    """The factors of the ranks 1, 5, 6 and 9 as nine: rank 2 as rank 1 (the start the user called good), 3 and 4
    between 1 and 5, 7 and 8 between 6 and 9."""
    f1, f5, f6, f9 = (float(t.get(k, 1.0)) for k in ("1", "5", "6", "9"))
    out = [f1, f1, f1 ** (2 / 3) * f5 ** (1 / 3), f1 ** (1 / 3) * f5 ** (2 / 3), f5, f6, f6 ** (2 / 3) * f9 ** (1 / 3), f6 ** (1 / 3) * f9 ** (2 / 3), f9]
    return [round(x, 4) for x in out]


def tuned(damage, f):
    return damage if f == 1 or damage <= 0 else max(1, round(damage * f))


def active_values(d, lv, pw, balance):
    """spell_v2_values of scripts/spell_v2 without talents, equipment and choice ranks; the damage times the factor of
    the Godot balancing."""
    sid = d["id"]
    damage = round((d["base_damage"] * (1 + (lv - 1) * d["scaling"]["level"]) + pw * d["scaling"]["power"]) * balance.get(sid, 1))
    hi = 1 if (lv >= 6 and "final" in d) else 0
    fin = d.get("final", {})
    fa = 1 + (fin.get("area", 1) - 1) * hi
    fr = 1 + (fin.get("range", 1) - 1) * hi
    fd = 1 + (fin.get("damage", 1) - 1) * hi
    hi_k = d.get("hi_k", 1) if lv >= 6 else 1
    return {
        "damage": round(damage * fd * hi_k),
        "cooldown": max(18, round(d["cooldown"] * (1 - (lv - 1) * d["cooldown_per_level"]))),
        "duration": d["duration"] + (lv - 1) * .10,
        "range": d["projectile_speed"] * d["projectile_lifetime"] if sid == 101 else d["target_range"],
        "radius": (d["explosion_radius"] + d["radius_per_level"] * (lv - 1)) * fa,
        "chain_targets": d["chain_base"] + (lv - 1) // 3 + round(fin.get("chain", 0) * hi) if sid == 103 else 0,
        "chain_range": (d["chain_range"] + (lv - 1) * 4) * fr,
        "stages": d["base_count"] + (lv - 1) // d["count_every"] + round(fin.get("hits", 0) * hi),
        "splash": fin.get("splash", 0) * hi,
    }


def main():
    catalog = json.loads(CATALOG.read_text(encoding="utf-8"))
    spell, spell_v2 = gml("spell"), gml("spell_v2")
    slots = {"active": int(need(r"#macro ACTIVE_SLOTS (\d+)", spell, "ACTIVE_SLOTS").group(1)),
             "passive": int(need(r"#macro PASSIVE_SLOTS (\d+)", spell, "PASSIVE_SLOTS").group(1))}
    balance = {}
    for m in re.finditer(r"((?:case \d+:)+)return (\.?\d[\d.]*);", body(spell_v2, "spell_balance_factor")):
        for sid in re.findall(r"\d+", m.group(1)):
            balance[int(sid)] = float("0" + m.group(2) if m.group(2).startswith(".") else m.group(2))
    passive = formulas(gml("forms"), "fm_pv_values_base")
    older = formulas(gml("passives_v3"), "pv3_values_base")
    # the passives of 02.12.2026 (Geisterschritt, Dornenwall, Bollwerk, Moosgolem ...): pv3_values_base hands them on
    older.update(formulas(gml("abilities_v3"), "ab3_pv_values"))
    by_id = {d["id"]: d for d in catalog}
    for sid, fields in older.items():
        # pv3_k: the factor of the bot measurement on the damage values of the older passives
        for key in ("damage", "slam"):
            if key in fields:
                fields[key] = f"round(({fields[key]})*k)"
        passive[sid] = fields
    polish = gml("gameplay_polish")
    rules = {
        # the splash of the Kettenblitz from rank 6: share of the damage for the enemies around each target
        "chain_splash_part": float("0" + need(r"apply_attack_damage\(s,_damage\*(\.\d+),_owner,SPELL\.LIGHTNING\)", polish, "chain splash").group(1)),
        # the novas wait until an enemy stands this far inside their radius
        "nova_wait": float(need(r"\? _values\.radius\+(\d+) : _values\.range", gml("spell_autocast"), "nova wait").group(1)),
        # a shocked enemy walks at this share of its pace (enemy_pursue)
        "shock_pace": float(need(r"\(shock_time>0 \? ([\d.]+) : 1\)", gml("gameplay"), "shock pace").group(1)),
        "early_offers": int(need(r"early_offers:(\d+)", gml("survivor_balance"), "early_offers").group(1)),
        # contact radius of the fireball in flight (scripts/combat_feedback)
        "fireball_contact": float(need(r"#macro FIREBALL_CONTACT_RADIUS (\d+)", gml("combat_feedback"), "FIREBALL_CONTACT_RADIUS").group(1)),
        # drawn size of the hero: distances of the forms that hang on her figure scale with it (fm_hero_k)
        "hero_scale": float(need(r"player_scale\s*=\s*([\d.]+);", (ROOT / "objects" / "ObjectPlayer" / "Create_0.gml").read_text(encoding="utf-8"),
                                 "player_scale").group(1)),
    }
    add_heal_form(catalog, passive)
    els, steel = elements()
    tune = json.loads(TUNE.read_text(encoding="utf-8")) if TUNE.exists() else {}
    entries = {}
    for d in catalog:
        if str(d["id"]) in tune:
            d["tune"] = tune_ranks(tune[str(d["id"])])
            if d.get("form_el") is None and (401 <= d["id"] <= 410 or 501 <= d["id"] <= 505):
                d["tune"] = [round(x ** NEUTRAL_POWER, 4) for x in d["tune"]]
        e = {k: v for k, v in d.items() if k not in DROP}
        if d["id"] in balance:
            e["balance"] = balance[d["id"]]
        if d["id"] in GODOT_TEXT:
            e["desc"] = GODOT_TEXT[d["id"]]
        entries[str(d["id"])] = e
    data = {
        "generated": "tests/tools/godot/build_abilities.py (from catalog.json and scripts/*.gml); do not edit by hand",
        "slots": slots,
        "rules": rules,
        "elements": els,
        "steel": steel,
        "passive_values": {str(k): {f: to_godot(x) for f, x in v.items()} for k, v in sorted(passive.items())},
        "cfg": cfg_tables(),
        # choice ranks 3, 6 and 9: rows of the forms (K72) and of the abilities with rows of their own, numbers of fmc_config
        "choices": {"forms": choice_rows(gml("form_choices"), "fmc_form_defs"), "own": choice_rows(gml("spell_variants"), "spell_variant_defs"),
                    "cfg": struct(need(r"static c=\{(.*?)\};", body(gml("form_choices"), "fmc_config"), "fmc_config", re.S).group(1))},
        # reactions of two elements and the choice rows of their fusions (scripts/reactions, fmc_fusion_defs)
        "reactions": reactions(),
        "catalog": entries,
    }
    data["choices"]["forms"]["301"] = HEAL_CHOICES
    OUT.parent.mkdir(parents=True, exist_ok=True)
    write(OUT, json.dumps(data, ensure_ascii=False, indent=1))

    ref = {"generated": data["generated"], "powers": POWERS, "active": {}, "passive": {}}
    for d in catalog:
        sid = d["id"]
        if d["type"] == 1:
            ref["active"][str(sid)] = [[active_values(d, lv, pw, balance) for lv in range(1, 10)] for pw in POWERS]
        else:
            src = d["form"] if d.get("own") else sid
            if src not in passive:
                continue
            k = d.get("pv_k", 1)
            tn = d.get("tune", [1] * 9)
            ref["passive"][str(sid)] = [[{f: evaluate(x, lv, pw, k) for f, x in passive[src].items()} for lv in range(1, 10)] for pw in POWERS]
    write(REF, json.dumps(ref, ensure_ascii=False))
    print(f"abilities: {len(entries)} entries, {len(data['passive_values'])} passive formula sets, {len(data['cfg'])} tables of the forms, "
          f"reference for {len(ref['active'])} active and {len(ref['passive'])} passive -> {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
