"""Compares the numbers of the Godot version with the GameMaker template (K81 package 7, Teil 4).

    python tests/tools/godot/compare_numbers.py [--all] [--config elite_config]

The template keeps most of its numbers in struct literals of config functions (combat_config, elite_config, ...); the
Godot version keeps them as constants (ELITE_GAP_START, ...). The tool reads both sides as written (no game runs),
pairs a key of the template with a constant of Godot by name (the key itself, or with the family of its config in
front: elite_config.gap_start = ELITE_GAP_START), or by the table PAIRS where the names differ, and compares the
values, also after the usual conversions (frames and seconds, percent and share). What differs and is meant to differ
stands in KNOWN with its reason. The ability numbers are compared elsewhere (build_abilities.py writes them from the
template, godot/tests/form_tests.gd checks every rank), so are the talents (talent_net.py --check).

Result per config: equal, equal after conversion, different (FAIL unless known), not found in Godot (not ported under
this name, or not needed: shown with --all). The last line NUMBERS_RESULT has the counts.
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
GM_SCRIPTS = ROOT / "scripts"
GD_SCRIPTS = ROOT / "godot" / "scripts"

# configs of the template whose numbers the Godot version takes over (the ability, talent and boss catalogues are
# compared by their own tools; text, colour and asset tables are left out)
CONFIGS = ["combat_config", "horde_config", "elite_config", "tough_config", "hurt_config", "movement_config", "progression_config",
           "run_lives_config", "run_pickup_config", "run_progress_config", "mev_config", "loot_config", "equipment_config",
           "guardian_config", "element_config", "savegame_config", "fmc_config", "boss_navigation_config",
           "bp_crowd_config", "talent_config", "dragon_config", "dragon_melee_config", "hydra_config", "bc_config", "bc_board_config",
           "campaign_config"]

# a list of the template pairs with a list of Godot entry by entry: (config, first part of the key): "file.gd:CONST"
PREFIX = {("campaign_config", "levels"): "campaign.gd:LEVELS"}

# template key -> Godot constant where the names differ: (config, key path): "file.gd:CONST[.key]" (the end of the
# path below godot/scripts; .key reads a dictionary, [] the numbers of a list of name-number pairs), or a list of them
# (every one must agree), "data:file.json:path" a data file of godot/data
PAIRS = {
    ("combat_config", "monster_speed"): "horde.gd:MONSTER_SPEED",
    ("combat_config", "knockback_decay"): "horde.gd:KNOCK_DECAY",
    ("combat_config", "magnet_acceleration"): "progress.gd:MAGNET_ACCEL",
    ("horde_config", "speed"): "horde.gd:HORDE_SPEED",
    ("horde_config", "inflow_life"): "population.gd:INFLOW_SECONDS",
    ("horde_config", "tick_max"): "population.gd:INFLOW_MAX",
    ("horde_config", "kill_window"): "population.gd:KILL_SECONDS",
    ("horde_config", "kill_share"): "population.gd:KILL_MAX_SHARE",
    ("horde_config", "ring"): "population.gd:EVENT_SIZE.ring",
    ("horde_config", "wall"): "population.gd:EVENT_SIZE.wall",
    ("horde_config", "pack"): "population.gd:EVENT_SIZE.pack",
    ("horde_config", "swarm"): "population.gd:SWARM_SIZE",
    ("elite_config", "dps_curve"): "horde.gd:ELITE_DPS",
    ("elite_config", "from_seconds"): "horde.gd:ELITE_FROM",
    ("elite_config", "leap_warning"): "horde.gd:LEAP_FLIGHT",
    ("hurt_config", "boss_strike"): "hero.gd:HURT_BOSS",
    ("progression_config", "early_offers"): "data:abilities.json:rules.early_offers",
    ("run_lives_config", "clear_radius"): "sim.gd:REVIVE_CLEAR",
    ("run_lives_config", "guard"): "sim.gd:REVIVE_GUARD",
    ("run_pickup_config", "heal_gap"): "pickups.gd:GAP.heal",
    ("run_pickup_config", "bomb_gap"): "pickups.gd:GAP.bomb",
    ("run_pickup_config", "magnet_gap"): "pickups.gd:GAP.magnet",
    ("run_pickup_config", "chest_gap"): "pickups.gd:GAP.chest",
    ("run_progress_config", "chests"): "places.gd:KINDS.chest",
    ("run_progress_config", "ruins"): "places.gd:KINDS.ruin",
    ("run_progress_config", "guards"): "places.gd:KINDS.guard",
    ("run_progress_config", "altars"): "places.gd:KINDS.altar",
    ("run_progress_config", "springs"): "places.gd:KINDS.spring",
    ("run_progress_config", "shrines"): "places.gd:KINDS.shrine",
    ("run_progress_config", "camps"): "places.gd:KINDS.camp",
    ("run_progress_config", "gen_counts"): "places.gd:GEN_KINDS[]",
    ("run_progress_config", "regions"): "places.gd:REGIONS",
    ("mev_config", "wave_counts"): "map_events.gd:WAVE_COUNTS",
    ("equipment_config", "backpack_size"): "gear.gd:BAG",
    ("equipment_config", "max_world_drops"): "gear.gd:MAX_DROPS",
    ("equipment_config", "pickup_radius"): "gear.gd:PICKUP_R",
    ("equipment_config", "rarity_weights"): "gear.gd:WEIGHTS",
    ("guardian_config", "contact_r"): "horde.gd:GD_BODY",
    ("element_config", "boss_big.main"): "element_bank.gd:BOSS_BIG.main",
    ("element_config", "boss_big.mini"): "element_bank.gd:BOSS_BIG.mini",
    ("element_config", "boss_value.main"): "element_bank.gd:BOSS_VALUE.main",
    ("element_config", "boss_value.mini"): "element_bank.gd:BOSS_VALUE.mini",
    ("element_config", "hud_seconds"): "elements.gd:PULSE_S",
    ("dragon_melee_config", "close_time"): "boss_dragon.gd:MELEE_CLOSE",
    ("boss_navigation_config", "cooldown"): "boss_mini.gd:FAR_COOLDOWN",
    ("boss_navigation_config", "delay"): "boss_mini.gd:FAR_DELAY",
    ("boss_navigation_config", "distance"): "boss_mini.gd:FAR",
    ("loot_config", "contact_burst_share"): "hero.gd:BURST_SHARE",
    ("loot_config", "contact_burst_window"): "hero.gd:BURST_WINDOW",
    ("bc_config", "beam_length"): ["boss_dragon.gd:BEAM_LEN", "boss_twins.gd:BEAM"],
    ("bc_config", "far_follow_twins"): "boss_twins.gd:FAR_FOLLOW",
    ("bc_config", "far_recovery_cut"): ["boss_dragon.gd:FAR_CUT", "boss_twins.gd:FAR_CUT", "boss_behemoth.gd:FAR_CUT"],
    ("bc_config", "far_speed_dragon"): "boss_dragon.gd:FAR_SPEED",
    ("bc_config", "far_speed_behemoth"): "boss_behemoth.gd:FAR_SPEED",
    ("bc_board_config", "impact_active"): ["boss_dragon.gd:BOARD_ACTIVE", "boss_twins.gd:IMPACT"],
    ("hydra_config", "pool"): "boss_hydra.gd:POOL",
}
for _part in ("bite", "tail"):
    for _k in ("warning", "active", "radius", "span"):
        PAIRS[("dragon_melee_config", f"{_part}.{_k}")] = f"boss_dragon.gd:MELEE.{_part}.{_k}"

# where a number stands as a literal in the code of Godot rather than as a constant: config -> files; a key whose
# value stands there counts apart (found as a literal, not proof that it is the same number)
INLINE = {"dragon_config": ["sim/bosses/boss_dragon.gd"], "hydra_config": ["sim/bosses/boss_hydra.gd"],
          "bc_config": ["sim/bosses/boss_hydra.gd", "sim/bosses/boss_twins.gd", "sim/bosses/boss_behemoth.gd", "sim/bosses/boss_dragon.gd", "sim/bosses/boss_mini.gd"],
          "horde_config": ["sim/population.gd"], "combat_config": ["sim/progress.gd", "sim/heavy.gd"]}

# numbers without a constant of their own in Godot, checked by hand (22.12.2026): (config, key): reason
EXPLAINED = {
    ("combat_config", "orb_radius"): "Magnet: 18 + ihr Koerper 10 (contact_radius) = 28 = pickups.gd RADIUS",
    ("combat_config", "sword_range"): "in der Vorlage ungenutzt",
    ("run_progress_config", "clearing"): "in der Vorlage ungenutzt",
    ("loot_config", "magnet_chance"): "in der Vorlage ungenutzt (der Magnet kommt aus run_pickup_config)",
    ("loot_config", "magnet_speed"): "in der Vorlage ungenutzt",
    ("dragon_config", "sweep_length"): "der Feuerschwenk ist keine der neun Faehigkeiten des Drachen in Godot (K79)",
    ("bc_config", "seq_every"): "Folgen zwischen regulaeren Angriffen; Godot-Bosse haben einen festen Ablauf (K79)",
    ("bc_config", "seq_gap"): "Folgen zwischen regulaeren Angriffen; Godot-Bosse haben einen festen Ablauf (K79)",
    ("bc_config", "seq_rest"): "Folgen zwischen regulaeren Angriffen; Godot-Bosse haben einen festen Ablauf (K79)",
}

# not taken over, on purpose: (config, key or "*"): reason
NOT_PORTED = {
    ("talent_config", "*"): "Punkte je Stufe des alten Talentbaums; in Godot kommen die Punkte aus der Kontostufe (K80)",
    ("guardian_config", "mask_h"): "Bild der Pixelfigur der Vorlage", ("guardian_config", "mask_r"): "Bild der Pixelfigur der Vorlage",
    ("guardian_config", "rest_fps"): "Bild der Pixelfigur der Vorlage", ("guardian_config", "walk_fps"): "Bild der Pixelfigur der Vorlage",
    ("guardian_config", "scale"): "Bild der Pixelfigur der Vorlage", ("guardian_config", "sign_y"): "Bild der Pixelfigur der Vorlage",
}

# differences that are meant: (config, key path): reason
KNOWN = {}
KNOWN_TABLE = {"Mage.max_hp": "Arkanistin 85 Leben statt 70 (Godot-Balancing 23.12.2026)"}

# configs a tool of the Godot version writes into its data: config -> (file in godot/data, path in it)
DATA = {"fmc_config": ("abilities.json", "choices.cfg")}


# ---------------------------------------------------------------- reading literals

class Reader:
    """Reads a struct, dictionary or array literal of GML or GDScript; numbers and simple arithmetic are evaluated,
    everything else (names, calls, strings) becomes None."""

    def __init__(self, text, pos):
        self.t = text
        self.i = pos

    def skip(self):
        t = self.t
        while self.i < len(t):
            c = t[self.i]
            if c in " \t\r\n":
                self.i += 1
            elif t.startswith("//", self.i) or (c == "#" and not t.startswith("#region", self.i)):
                j = t.find("\n", self.i)
                self.i = len(t) if j < 0 else j + 1
            elif t.startswith("/*", self.i):
                j = t.find("*/", self.i + 2)
                self.i = len(t) if j < 0 else j + 2
            else:
                break

    def value(self):
        self.skip()
        c = self.t[self.i]
        if c == "{":
            return self.struct()
        if c == "[":
            return self.array()
        if c in "\"'":
            return self.string()
        return self.expr()

    def struct(self):
        self.i += 1
        out = {}
        while True:
            self.skip()
            if self.t[self.i] == "}":
                self.i += 1
                return out
            if self.t[self.i] in "\"'":
                key = self.string()
            else:
                m = re.compile(r"[A-Za-z_][A-Za-z_0-9]*").match(self.t, self.i)
                if not m:
                    raise ValueError("key at %d" % self.i)
                key = m.group(0)
                self.i = m.end()
            self.skip()
            if self.t[self.i] not in ":=":
                raise ValueError("colon at %d" % self.i)
            self.i += 1
            out[str(key)] = self.value()
            self.skip()
            if self.t[self.i] == ",":
                self.i += 1

    def array(self):
        self.i += 1
        out = []
        while True:
            self.skip()
            if self.t[self.i] == "]":
                self.i += 1
                return out
            out.append(self.value())
            self.skip()
            if self.t[self.i] == ",":
                self.i += 1

    def string(self):
        q = self.t[self.i]
        j = self.t.index(q, self.i + 1)
        s = self.t[self.i + 1:j]
        self.i = j + 1
        return s

    def expr(self):
        m = re.compile(r"Vector[23]i?\(([^()]*)\)").match(self.t, self.i)
        if m:
            self.i = m.end()
            return [number(x) for x in m.group(1).split(",")]
        depth = 0
        j = self.i
        t = self.t
        while j < len(t):
            c = t[j]
            if c in "([{":
                depth += 1
            elif c in ")]}":
                if depth == 0:
                    break
                depth -= 1
            elif c in ",;\n" and depth == 0:
                break
            elif t.startswith("//", j) or (c == "#" and depth == 0):
                break
            j += 1
        raw = t[self.i:j].strip()
        self.i = j
        return number(raw)


def number(raw):
    s = raw.replace(" ", "")
    if re.fullmatch(r"[-+]?(\d+\.?\d*|\.\d+)", s):
        return float(s)
    if re.fullmatch(r"[-+*/().\d]+", s) and re.search(r"\d", s):
        try:
            return float(eval(s, {"__builtins__": {}}, {}))
        except (SyntaxError, ZeroDivisionError, TypeError):
            return None
    return None


def named(v):
    """A list of [name, number] pairs becomes a dictionary (places.gd KINDS)."""
    if isinstance(v, list) and v and all(isinstance(x, list) and len(x) == 2 and isinstance(x[0], str) for x in v):
        return {x[0]: x[1] for x in v}
    return v


def flat(v, path=""):
    """Path -> number or list of numbers (nested lists stay lists)."""
    out = {}
    v = named(v)
    if isinstance(v, dict):
        for k, x in v.items():
            out.update(flat(x, f"{path}.{k}" if path else k))
    elif isinstance(v, list):
        if v and all(isinstance(x, dict) for x in v):
            for i, x in enumerate(v):
                out.update(flat(x, f"{path}.{i}"))
        elif all(isinstance(x, (float, list)) or x is None for x in v) and any(x is not None for x in v):
            out[path] = v
    elif isinstance(v, float):
        out[path] = v
    return out


# ---------------------------------------------------------------- the two sides

def gm_configs():
    found = {}
    for p in GM_SCRIPTS.glob("*/*.gml"):
        text = p.read_text(encoding="utf-8", errors="replace")
        for name in CONFIGS:
            m = re.search(r"^function %s\(\)\s*\{" % name, text, re.M)
            if not m:
                continue
            body = text[m.end():]
            b = re.search(r"(static\s+\w+\s*=|return)\s*\{", body)
            if not b:
                continue
            r = Reader(body, b.end() - 1)
            try:
                found[name] = (p, flat(r.value()))
            except (ValueError, IndexError) as e:
                print(f"BLOCKED  {name}: cannot read the struct ({e})")
    return found


TEXTS = {}


def gd_constants():
    """NAME -> [(file, value)] for every const and static var with a literal value."""
    out = {}
    for p in GD_SCRIPTS.rglob("*.gd"):
        text = p.read_text(encoding="utf-8", errors="replace")
        TEXTS[p.relative_to(GD_SCRIPTS).as_posix()] = text
        for m in re.finditer(r"^(?:static )?(?:const|var) ([A-Z][A-Z_0-9]*)\s*(?::\s*[\w\[\]]+\s*)?:?=\s*", text, re.M):
            r = Reader(text, m.end())
            try:
                v = r.value()
            except (ValueError, IndexError):
                continue
            if isinstance(v, (float, list, dict)):
                out.setdefault(m.group(1), []).append((p.relative_to(GD_SCRIPTS).as_posix(), v))
    return out


# the prefix of the Godot constants of a config, where it is not the name of the config
FAMILY = {"bp_crowd_config": ["CROWD_"], "guardian_config": ["GUARDIAN_", "GD_"], "mev_config": ["MEV_"], "run_pickup_config": ["PICKUP_"],
          "run_progress_config": ["PLACE_", "PLACES_"], "run_lives_config": ["LIVES_", "LIFE_"], "movement_config": ["MOVE_"],
          "progression_config": ["PROGRESS_", "LEVEL_"], "equipment_config": ["GEAR_"], "element_config": ["ELEMENT_", "BANK_"],
          "tough_config": ["FOREST_"], "dragon_melee_config": ["MELEE_", "DRAGON_"]}


def families(config):
    return [re.sub(r"_(config|cfg)$", "", config).upper() + "_"] + FAMILY.get(config, [])


def lookup(G, config, key):
    """Candidates of Godot for one key of the template."""
    for (c, head), target in PREFIX.items():
        if c == config and key.startswith(head + "."):
            return [resolve(G, target + key[len(head):])]
    if (config, key) in PAIRS:
        targets = PAIRS[(config, key)]
        return [resolve(G, t) for t in (targets if isinstance(targets, list) else [targets])]
    k = key.replace(".", "_").upper()
    plain = [k] + ([k[:-5]] if k.endswith("_MULT") else [])
    out = []
    for fam in families(config):
        for n in plain:
            out += [fv + (True,) for fv in G.get(fam + n, [])]
    for n in plain:
        # a name without the family: equal counts anywhere, different only in a file that names the config
        out += [fv + (config in TEXTS.get(fv[0], ""),) for fv in G.get(n, [])]
    return out


def resolve(G, target):
    """'file.gd:CONST.key' or 'file.gd:CONST[]' or 'data:file.json:path' -> (where, value, True)."""
    if target.startswith("data:"):
        _, f, path = target.split(":", 2)
        d = json.loads((ROOT / "godot" / "data" / f).read_text(encoding="utf-8"))
        for k in path.split("."):
            d = d.get(k) if isinstance(d, dict) else None
        return (f, float(d) if isinstance(d, (int, float)) else d, True)
    f, _, ref = target.rpartition(":")
    values = ref.endswith("[]")
    name, *path = ref.rstrip("[]").split(".")
    for fp, v in G.get(name, []):
        if fp.endswith(f):
            v = named(v)
            for k in path:
                if isinstance(v, list) and k.isdigit() and int(k) < len(v):
                    v = named(v[int(k)])
                else:
                    v = named(v.get(k)) if isinstance(v, dict) else None
            if values and isinstance(v, dict):
                v = list(v.values())
            return (fp + ":" + ref, v, True)
    return (target, None, True)


def literal(config, a):
    """The files of INLINE that hold the number as a literal."""
    if not isinstance(a, float):
        return []
    txt = ("%g" % a).replace(".", "\\.")
    pat = re.compile(r"(?<![\w.])" + (txt if "." in txt else txt + r"(\.0+)?") + r"(?![\w.])")
    return [f for f in INLINE.get(config, []) if pat.search(TEXTS.get(f, ""))]


def same(a, b):
    if isinstance(a, list) or isinstance(b, list):
        if isinstance(a, list) and isinstance(b, list) and len(a) == len(b):
            return all(same(x, y) for x, y in zip(a, b))
        return False
    if not isinstance(a, float) or not isinstance(b, float):
        return False
    return abs(a - b) <= 1e-6 * max(1.0, abs(a), abs(b))


def converted(a, b):
    """Equal after the usual conversions: frames and seconds, percent and share."""
    if not isinstance(a, float) or not isinstance(b, float):
        return False
    for f in (60.0, 1 / 60.0, 100.0, 0.01):
        if same(a * f, b):
            return True
    return False


def show(v):
    if isinstance(v, list):
        return "[" + ", ".join(show(x) for x in v) + "]"
    if isinstance(v, dict):
        return "{...}"
    if v is None:
        return "-"
    return ("%g" % v)


def data_values(name):
    f, path = DATA[name]
    d = json.loads((ROOT / "godot" / "data" / f).read_text(encoding="utf-8"))
    for k in path.split("."):
        d = d[k]
    return f, flat(json.loads(json.dumps(d), parse_float=float, parse_int=float))


def hints(G, config, a):
    """Constants with the same value in files that name the config: a pair for PAIRS?"""
    return sorted({f"{f}:{n}" for n, lst in G.items() for f, v, *_ in [x + (None,) for x in lst]
                   if config in TEXTS.get(f, "") and same(a, v)})


# ---------------------------------------------------------------- tables outside config structs

def gml(rel):
    return (ROOT / rel).read_text(encoding="utf-8", errors="replace")


def tables(G):
    """(title, source, [(key, template value, Godot target)]) for numbers the template writes in code, not in a struct."""
    out = []
    # the classes (ObjectPlayer Create): life, pace, power
    t = gml("objects/ObjectPlayer/Create_0.gml")
    rows = []
    for gm, gd in (("Samurai", "samurai"), ("Mage", "mage")):
        m = re.search(r'case "%s":[^\n]*\n\s*max_hp = ([\d.]+);\s*moveSpeed = ([\d.]+);\s*player_power = ([\d.]+);' % gm, t)
        for i, k in enumerate(("max_hp", "moveSpeed", "player_power")):
            rows.append((f"{gm}.{k}", float(m.group(i + 1)) if m else None, f"hero.gd:CLASSES.{gd}.{i}"))
    out.append(("Klassen", "objects/ObjectPlayer/Create_0.gml", rows))
    # the start weapons (weapon_balance, weapon_definition_base)
    t = gml("scripts/gameplay/gameplay.gml")
    rows = []
    for gm, gd in (("Samurai", "heavy.gd"), ("Mage", "arcane.gd")):
        m = re.search(r'case "%s":return \{damage:([\d.]+),cooldown:([\d.]+)\}' % gm, t)
        rows.append((f"weapon_balance.{gm}.damage", float(m.group(1)) if m else None, f"{gd}:WEAPON_DAMAGE"))
        rows.append((f"weapon_balance.{gm}.cooldown", float(m.group(2)) if m else None, f"{gd}:WEAPON_COOLDOWN"))
        b = re.search(r'case "%s": return (\{[^}]*\})' % gm, t)
        base = flat(Reader(b.group(1), 0).value()) if b else {}
        rows.append((f"weapon_definition_base.{gm}.power_scale", base.get("power_scale"), f"{gd}:POWER_SCALE"))
        if gm == "Mage":
            rows.append(("weapon_definition_base.Mage.range", base.get("range"), "arcane.gd:RANGE"))
            rows.append(("weapon_definition_base.Mage.speed", base.get("speed"), "arcane.gd:BOLT_SPEED"))
    out.append(("Startwaffen", "scripts/gameplay/gameplay.gml", rows))
    # the three skeleton roles of the horde (horde_spawn_enemy): guard ? : (scout ? : warrior)
    t = gml("scripts/survivor_balance/survivor_balance.gml")
    rows = []
    for i, k in enumerate(("max_hp", "damage", "base_move_speed", "monster_scale")):
        m = re.search(r"e\.%s=\(?tank \? ([\d.]+) : \(runner \? ([\d.]+) : ([\d.]+)\)" % k, t)
        for role, gi, gidx in (("warrior", 3, 0), ("scout", 2, 1), ("guard", 1, 2)):
            rows.append((f"{role}.{k}", float(m.group(gi)) if m else None, f"horde.gd:BASE.{gidx}.{i}"))
    out.append(("Skelettrollen", "scripts/survivor_balance/survivor_balance.gml", rows))
    # the other creatures of the forest (forest_enemy_config): life, damage and pace in BASE, the rest in FOREST
    t = gml("scripts/forest_enemies/forest_enemies.gml")
    horde = TEXTS.get("sim/horde.gd", "")
    rows = []
    for kind, (role, gd) in enumerate((("fairy", "K_FAIRY"), ("snake", "K_SNAKE"), ("wisp", "K_WISP"), ("wisp_elite", "K_WISP_GREAT")), 4):
        m = re.search(r"%s:\{([^}]*)\}" % role, t)
        a = {k: float(v) for k, v in re.findall(r"(\w+):([\d.]+)", m.group(1))} if m else {}
        line = re.search(r"%s: \{([^}]*)\}" % gd, horde)
        b = {k: float(v) for k, v in re.findall(r'"(\w+)": ([\d.]+)', line.group(1))} if line else {}
        for i, k in enumerate(("hp", "damage", "spd")):
            rows.append((f"{role}.{k}", a.get(k), f"horde.gd:BASE.{kind}.{i}"))
        for k in ("share", "from", "keep", "cast_from", "cast_to", "gap", "warn", "radius", "hit"):
            if not (role == "snake" and k == "radius"):           # the radius of the spit she no longer has
                rows.append((f"{role}.{k}", a.get(k), ("literal", f"sim/horde.gd:FOREST.{gd}", b.get(k))))
    out.append(("Waldwesen", "scripts/forest_enemies/forest_enemies.gml", rows))
    # the bosses (boss_definitions): life and touch; the court bosses inherit the values of the dragon (defs[3])
    t = gml("scripts/boss_combat/boss_combat.gml")
    m = re.search(r"static defs=\[", t)
    defs = Reader(t, m.end() - 1).value() if m else []
    files = {"mini_sentinel": "boss_sentinel.gd", "mini_warden": "boss_warden.gd", "mini_thornkeeper": "boss_thornkeeper.gd",
             "storm_warden": "boss_dragon.gd", "twins": "boss_twins.gd", "behemoth": "boss_behemoth.gd", "hydra": "boss_hydra.gd"}
    dflt = {k: float(v) for k, v in re.findall(r"^var (base_hp|contact) := ([\d.]+)", TEXTS.get("sim/bosses/boss_def.gd", ""), re.M)}
    rows = []
    for d in defs:
        f = files.get(d.get("id"))
        if not f:
            continue
        body = TEXTS.get("sim/bosses/" + f, "")
        for gm, gd in (("hp", "base_hp"), ("contact", "contact")):
            mm = re.search(r"^\t%s = ([\d.]+)" % gd, body, re.M)
            v = float(mm.group(1)) if mm else dflt.get(gd)
            rows.append((f"{d['id']}.{gm}", d.get(gm), ("literal", f"sim/bosses/{f}:{gd}", v)))
    out.append(("Bosse", "scripts/boss_combat/boss_combat.gml", rows))
    # the single attacks of the dragon (dragon_encounter_config): warning, time, damage, reach, span, width
    t = gml("scripts/dragon_encounter/dragon_encounter.gml")
    body = TEXTS.get("sim/bosses/boss_dragon.gd", "")

    def attacks(text, pattern):
        found = {}
        for m in re.finditer(pattern, text, re.S):
            found[m.group(1)] = dict(re.findall(r'"?\b(warning|active|damage|radius|span|width)"?\s*:\s*([\d.]+)', m.group(2)))
        return found

    old = attacks(t[t.find("function dragon_encounter_config"):t.find("function dragon_encounter_begin")], r'case "(\w+)":return \{(.*?)\};')
    new = attacks(body[body.find("static func config"):body.find("func ", body.find("static func config") + 20)], r'"(\w+)":\s*return \{(.*?)\}')
    rows = []
    for kind, vals in new.items():
        for k, v in vals.items():
            a = old.get(kind, {}).get(k)
            rows.append((f"dragon.{kind}.{k}", float(a) if a else None, ("literal", f"sim/bosses/boss_dragon.gd:{kind}", float(v))))
    out.append(("Angriffe des Drachen", "scripts/dragon_encounter/dragon_encounter.gml", rows))
    # the minibosses (boss_definitions, boss_mini_config): shot, strike, throw, size
    t = gml("scripts/boss_combat/boss_combat.gml")
    sizes = re.findall(r"\{radius:(\d+),height:(\d+)\}", t)
    rows = []
    for d in defs:
        f = files.get(d.get("id"))
        if not f or not str(d.get("id")).startswith("mini_"):
            continue
        body = TEXTS.get("sim/bosses/" + f, "")
        want = {k: d.get(k) for k in ("bullet", "strike", "lob")}
        want["radius"], want["height"] = (float(x) for x in sizes[int(d.get("tier"))])
        for k, a in want.items():
            mm = re.search(r"^\t%s = ([\d.]+)" % k, body, re.M)
            rows.append((f"{d['id']}.{k}", a, ("literal", f"sim/bosses/{f}:{k}", float(mm.group(1)) if mm else None)))
    out.append(("Minibosse", "scripts/boss_combat/boss_combat.gml", rows))
    # the five court bosses (court_def): warning and time of each of the nine moves, the order of each phase
    t = gml("scripts/boss_court/boss_court.gml")
    rows = []
    for part in re.split(r'court_def\("', t[t.find("function court_roster"):t.find("return roster")])[1:]:
        boss = part[:part.find('"')]
        body = TEXTS.get(f"sim/bosses/boss_{boss}.gd", "")
        move = r'\["(\w+)",\s*"[^"]*",\s*([\d.]+),\s*([\d.]+),\s*"(\w+)"'
        new = {m.group(1): m.groups()[1:] for m in re.finditer(move, body)}
        for m in re.finditer(move, part):
            key, warn, active, basis = m.groups()
            got = new.get(key, (None, None, None))
            rows.append((f"{key}.warning", float(warn), ("literal", f"sim/bosses/boss_{boss}.gd", float(got[0]) if got[0] else None)))
            rows.append((f"{key}.active", float(active), ("literal", f"sim/bosses/boss_{boss}.gd", float(got[1]) if got[1] else None)))
            rows.append((f"{key}.basis_is_{basis}", 1.0, ("literal", f"sim/bosses/boss_{boss}.gd", 1.0 if got[2] == basis else 0.0)))
        a = part.rfind("[[")
        old = Reader(part, a).value()
        mm = re.search(r"^\torders = ", body, re.M)
        got = Reader(body, mm.end()).value() if mm else []
        for i, order in enumerate(old):
            rows.append((f"{boss}.order{i + 1}", order, ("literal", f"sim/bosses/boss_{boss}.gd:orders", got[i] if i < len(got) else None)))
    out.append(("Hofbosse: Zeiten und Folgen", "scripts/boss_court/boss_court.gml", rows))
    return out


def main():
    args = sys.argv[1:]
    every = "--all" in args
    suggest = "--hints" in args
    only = args[args.index("--config") + 1] if "--config" in args else None
    GM = gm_configs()
    G = gd_constants()
    totals = {"equal": 0, "converted": 0, "different": 0, "known": 0, "literal": 0, "explained": 0, "not_ported": 0, "missing": 0}
    for name in CONFIGS:
        if only and name != only:
            continue
        if name not in GM:
            print(f"NOT RUN  {name}: not found in the template")
            continue
        path, keys = GM[name]
        rows = []
        dv = data_values(name) if name in DATA else None
        for key, a in sorted(keys.items()):
            cands = lookup(G, name, key)
            if dv is not None:
                cands = [(dv[0], dv[1].get(key), True)]
            if (name, key) in EXPLAINED:
                totals["explained"] += 1
                rows.append(("erklaert", key, a, None, EXPLAINED[(name, key)]))
                continue
            why = NOT_PORTED.get((name, key)) or NOT_PORTED.get((name, "*"))
            if why:
                totals["not_ported"] += 1
                rows.append(("weggelassen", key, a, None, why))
                continue
            if (name, key) in PAIRS and len(cands) > 1:
                off = [(f, v) for f, v, _ in cands if not same(a, v)]
                if off:
                    totals["different"] += 1
                    rows.append(("ANDERS", key, a, off[0][1], off[0][0]))
                else:
                    totals["equal"] += 1
                    rows.append(("gleich", key, a, cands[0][1], ", ".join(f for f, _, _ in cands)))
                continue
            if not cands and literal(name, a):
                totals["literal"] += 1
                rows.append(("Literal", key, a, None, ", ".join(literal(name, a))))
                continue
            if not cands:
                totals["missing"] += 1
                rows.append(("fehlt", key, a, None, ("Wert in: " + ", ".join(hints(G, name, a))) if suggest else ""))
                continue
            hit = next(((f, v) for f, v, _ in cands if same(a, v)), None)
            if hit:
                totals["equal"] += 1
                rows.append(("gleich", key, a, hit[1], hit[0]))
                continue
            hit = next(((f, v) for f, v, _ in cands if converted(a, v)), None)
            if hit:
                totals["converted"] += 1
                rows.append(("umgerechnet", key, a, hit[1], hit[0]))
                continue
            sure = [(f, v) for f, v, ok in cands if ok]
            if not sure:
                totals["missing"] += 1
                rows.append(("fehlt", key, a, None, "gleicher Name anderswo: " + ", ".join(f for f, _, _ in cands)))
                continue
            f, v = sure[0]
            if (name, key) in KNOWN:
                totals["known"] += 1
                rows.append(("gewollt", key, a, v, f + "  " + KNOWN[(name, key)]))
            else:
                totals["different"] += 1
                rows.append(("ANDERS", key, a, v, f))
        bad = sum(1 for r in rows if r[0] == "ANDERS")
        c = {w: sum(1 for r in rows if r[0] == w) for w in ("gleich", "umgerechnet", "gewollt", "Literal", "erklaert", "weggelassen", "fehlt")}
        print(f"{'FAIL    ' if bad else 'PASS    '}{name} ({path.relative_to(ROOT).as_posix()}): {len(rows)} Zahlen, gleich {c['gleich'] + c['umgerechnet']}, "
              f"anders {bad}, gewollt anders {c['gewollt']}, als Literal {c['Literal']}, erklaert {c['erklaert']}, weggelassen {c['weggelassen']}, fehlt {c['fehlt']}")
        for r in rows:
            if r[0] in ("gleich", "umgerechnet", "Literal", "erklaert", "weggelassen") and not every:
                continue
            print(f"    {r[0]:<12}{r[1]:<26}Vorlage {show(r[2]):<22}Godot {show(r[3]):<22}{r[4]}")
    if not only:
        for title, src, items in tables(G):
            rows = []
            for key, a, target in items:
                where, v, _ = (target[1], target[2], True) if isinstance(target, tuple) else resolve(G, target)
                if a is None:
                    rows.append(("fehlt", key, a, v, "in der Vorlage nicht gelesen"))
                    totals["missing"] += 1
                elif same(a, v):
                    rows.append(("gleich", key, a, v, where))
                    totals["equal"] += 1
                elif key in KNOWN_TABLE:
                    rows.append(("gewollt", key, a, v, KNOWN_TABLE[key]))
                    totals["known"] += 1
                else:
                    rows.append(("ANDERS", key, a, v, where))
                    totals["different"] += 1
            bad = sum(1 for r in rows if r[0] not in ("gleich", "gewollt"))
            print(f"{'FAIL    ' if bad else 'PASS    '}{title} ({src}): {len(rows)} Zahlen, gleich {len(rows) - bad}, anders oder nicht gelesen {bad}")
            for r in rows:
                if r[0] != "gleich" or every:
                    print(f"    {r[0]:<12}{r[1]:<40}Vorlage {show(r[2]):<12}Godot {show(r[3]):<12}{r[4]}")
    print("NUMBERS_RESULT " + json.dumps(totals))
    return 1 if totals["different"] else 0


if __name__ == "__main__":
    sys.exit(main())
