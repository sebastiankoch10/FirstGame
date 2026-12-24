"""Godot version: the numbers of the abilities as the game reads them.

    python tests/tools/godot/build_abilities.py

Reads  tests/tools/godot/ability_catalog.json   every ability with its numbers and texts
       tests/tools/godot/ability_base.json      slots, value formulas of the passives, numbers of the forms, choice ranks,
                                                reactions, colours of the elements (taken over once from the GameMaker
                                                version, 24.12.2026; edit here from now on)
       tests/tools/godot/ability_tune.json      the balancing of the Godot version (user 22.12.2026): a factor on the
                                                damage of every ability at the ranks 1, 5, 6 and 9, measured by
                                                tests/tools/godot/balance.py; the other ranks lie between them
Writes godot/data/abilities.json                what the game reads (godot/scripts/sim/ability_data.gd)
       godot/tests/abilities_reference.json     the values of every rank, computed here; the Godot tests compare their own
                                                computation with it

Formulas of the passives stay formulas (text): Godot evaluates them with the rank `lv`, the hero's power `pw` and the
factor `k` of the ability; `gm_round` rounds half to even.
"""
import json
import math
import os
import re
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]

CATALOG = Path(__file__).with_name("ability_catalog.json")
BASE = Path(__file__).with_name("ability_base.json")
OUT = ROOT / "godot" / "data" / "abilities.json"
REF = ROOT / "godot" / "tests" / "abilities_reference.json"
TUNE = Path(__file__).with_name("ability_tune.json")
POWERS = [2.0, 7.85]              # the hero's power at level 1 and at level 40 (2 + 39 * 0.15)
DROP = ("icon_sprite_name", "implemented", "cue")


def to_godot(expr):
    """A GML formula as text Godot's Expression reads: numbers as reals (no whole-number division), round -> gm_round."""
    e = re.sub(r"(?<![\w.])\.(\d)", r"0.\1", expr)
    e = re.sub(r"(?<![\w.])(\d+)(?![\w.])", r"\1.0", e)
    return re.sub(r"\bround\(", "gm_round(", e)


def evaluate(expr, lv, pw, k):
    e = re.sub(r"(?<![\w.])\.(\d)", r"0.\1", expr)
    return eval(e, {"__builtins__": {}}, {"lv": float(lv), "pw": pw, "k": k, "round": round, "floor": math.floor,
                                            "min": min, "max": max, "clamp": lambda v, a, b: max(a, min(b, v))})


# Texts of the Godot version. Karussell (user 22.12.2026): no grabbing and throwing, damage and a push in pulses.
GODOT_TEXT = {643: "Ein Ring aus Wind kreist um den Helden. Er verletzt, wer darin steht, und stoesst ihn in Abstaenden weg. "
                   "Ab Rang 6 erfasst er etwa das halbe Bild."}


# The sixth passive form (user 22.12.2026, new in Godot): Heilung. Its neutral version is the Erneuerung (301) of the
# GameMaker version, which gets the form; the seven element versions are new. Formulas as those of the template (lv = rank).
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
    """The values of an active ability without talents, equipment and choice ranks; the damage times the factor of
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
    base = json.loads(BASE.read_text(encoding="utf-8"))
    balance = {int(k): v for k, v in base["balance"].items()}
    passive = {int(k): v for k, v in base["passive"].items()}
    add_heal_form(catalog, passive)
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
        "generated": "tests/tools/godot/build_abilities.py (from ability_catalog.json, ability_base.json and ability_tune.json); do not edit by hand",
        "slots": base["slots"],
        "rules": base["rules"],
        "elements": base["elements"],
        "steel": base["steel"],
        "passive_values": {str(k): {f: to_godot(x) for f, x in v.items()} for k, v in sorted(passive.items())},
        "cfg": base["cfg"],
        # choice ranks 3, 6 and 9: rows of the forms (K72) and of the abilities with rows of their own
        "choices": base["choices"],
        # reactions of two elements and the choice rows of their fusions
        "reactions": base["reactions"],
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
