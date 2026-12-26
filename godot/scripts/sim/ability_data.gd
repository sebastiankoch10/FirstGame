class_name AbilityData
extends RefCounted
## The numbers of all abilities. Nothing is typed here: data/abilities.json is written by
## tests/tools/godot/build_abilities.py from the GameMaker sources (catalog, value formulas, tables of the forms,
## colours of the elements). An ability is a form (its flow) in an element (its look and its status) plus a rule of
## its own; this class answers what an ability is and what its values are at a rank.

const PATH := "res://data/abilities.json"
const MAX_RANK := 9
const BIG_FROM := 6               # the big step of the old abilities (spell_final_share)
const STEEL := -1
const ELEMENTS := 7               # fire, ice, lightning, wind, earth, light, darkness

## GameMaker's round for the value formulas of the passives.
class Calc:
	extends RefCounted
	func gm_round(v: float) -> float:
		return float(U.gm_round(v))

static var _d: Dictionary = {}
static var _calc := Calc.new()
static var _formulas := {}        # text -> Expression
static var _cache := {}

static func data() -> Dictionary:
	if _d.is_empty():
		var f := FileAccess.open(PATH, FileAccess.READ)
		_d = JSON.parse_string(f.get_as_text())
	return _d

static func has(id: int) -> bool:
	return (data()["catalog"] as Dictionary).has(str(id))

static func entry(id: int) -> Dictionary:
	return data()["catalog"][str(id)]

static func is_active(id: int) -> bool:
	return int(entry(id)["type"]) == 1

static func title(id: int) -> String:
	return entry(id)["title"]

## Its sentence; [a word] in it is a keyword (Words).
static func text(id: int) -> String:
	return entry(id)["desc"]

## What the step to this rank changes about it, "" for more of the same.
static func rank_text(id: int, rank: int) -> String:
	return entry(id).get("ranks", {}).get(str(rank), "")

## The form an ability belongs to (a form itself answers with its own number).
static func form_of(id: int) -> int:
	var f = entry(id).get("form")
	return id if f == null else int(f)

## "geschoss", "kette", "nova", "aura", "schild", "begleiter", ...
static func form_key(id: int) -> String:
	var e := entry(id)
	if e.has("form_key"):
		return e["form_key"]
	return entry(form_of(id)).get("form_key", "")

## The element of an ability: 0 fire, 1 ice, 2 lightning, 3 wind, 4 earth, 5 light, 6 darkness; -1 steel.
static func element_of(id: int) -> int:
	var e = entry(id).get("form_el")
	return STEEL if e == null else int(e)

static func element_name(el: int) -> String:
	return "Stahl" if el < 0 else data()["elements"][el]["name"]

## Colours of an element for the hero's own effects: [core, light, body, shadow].
static func ramp(el: int) -> Array:
	var src: Array = data()["steel"] if el < 0 else data()["elements"][el]["ramp"]
	var out: Array = []
	for c in src:
		out.append(Color(c as String))
	return out

## The numbers that stand beside the code of a form (fm_<form>_cfg), "element" for the statuses of the elements.
static func cfg(table: String) -> Dictionary:
	return data()["cfg"][table]

static func rule(key: String) -> float:
	return data()["rules"][key]

## Values of an active ability at a rank (spell_v2_values). area and cdr: the hero's
## spell_area and spell_cdr (equipment, later talents); extra: one more projectile, impact, creature or jump of its form
## from the equipment (equipment_form_extra).
static func values(id: int, rank: int, power: float, area: float = 1.0, cdr: float = 1.0, extra: int = 0) -> Dictionary:
	var key := [id, rank, power, area, cdr, extra, bare]
	if _cache.has(key):
		return _cache[key]
	var d := entry(id)
	var lv := clampi(rank, 1, MAX_RANK)
	var sc: Dictionary = d["scaling"]
	var damage := float(U.gm_round((d["base_damage"] * (1.0 + (lv - 1) * sc["level"]) + power * sc["power"]) * d.get("balance", 1.0)))
	var hi := 1.0 if lv >= BIG_FROM and d.has("final") else 0.0
	var fin: Dictionary = d.get("final", {})
	var fa: float = 1.0 + (fin.get("area", 1.0) - 1.0) * hi
	var fr: float = 1.0 + (fin.get("range", 1.0) - 1.0) * hi
	var fd: float = 1.0 + (fin.get("damage", 1.0) - 1.0) * hi
	var hi_k: float = d.get("hi_k", 1.0) if lv >= BIG_FROM else 1.0
	@warning_ignore("integer_division")
	var thirds := (lv - 1) / 3
	@warning_ignore("integer_division")
	var steps := (lv - 1) / int(d["count_every"])
	var v := {
		"damage": _tuned(float(U.gm_round(damage * fd * hi_k)), tune(id, lv)),
		"cooldown": maxf(18.0, float(U.gm_round(d["cooldown"] * (1.0 - (lv - 1) * d["cooldown_per_level"]) * cdr))),
		"duration": d["duration"] + (lv - 1) * 0.10,
		"range": d["projectile_speed"] * d["projectile_lifetime"] if id == 101 else d["target_range"],
		"radius": (d["explosion_radius"] + d["radius_per_level"] * (lv - 1)) * area * fa,
		"chain_targets": int(d["chain_base"]) + thirds + U.gm_round(fin.get("chain", 0.0) * hi) if id == 103 else 0,
		"chain_range": (d["chain_range"] + (lv - 1) * 4.0) * fr,
		"stages": int(d["base_count"]) + steps + U.gm_round(fin.get("hits", 0.0) * hi) + extra,
		"extra": extra,
		"splash": fin.get("splash", 0.0) * hi,
		"pierce": id == 101 or (hi > 0.0 and fin.get("pierce", 0.0) > 0.0),
		"spread": hi > 0.0 and fin.get("spread", 0.0) > 0.0,
		"big": hi > 0.0,
		"level": lv,
	}
	_cache[key] = v
	return v

## Rule tests only: the numbers of the template without the factors of the Godot version (abilities, the life of the
## bosses and the heroine of the boss test, Bosses).
static var bare := false

## The factor of the Godot balancing on the damage of an ability at a rank (user 22.12.2026: abilities weaker against
## the normal horde; tests/tools/godot/balance.py measures it, build_abilities.py writes it as "tune" beside the
## numbers of the template). It holds against bosses too; their life is set for fights of 2 to 3 minutes (Bosses.LIFE_K).
static func tune(id: int, rank: int) -> float:
	if bare:
		return 1.0
	var t: Array = entry(id).get("tune", [])
	return 1.0 if t.is_empty() else float(t[clampi(rank, 1, MAX_RANK) - 1])

static func _tuned(damage: float, f: float) -> float:
	return damage if f == 1.0 or damage <= 0.0 else maxf(1.0, float(U.gm_round(damage * f)))

## The one ability that protects her stands where three stood (user 26.12.2026: one place, she shall live as long as
## before): what it heals and what it takes counts GUARD_K times, and while she has it she takes less of every hit, more
## with its rank. tests/tools/godot/balance.py measures it (docs/Systeme/Godot-Fassung.md "Runen").
const GUARD_K := 2.0
const GUARD_KEEPS := ["regen", "heal", "capacity", "per_enemy", "cap", "hp", "share", "part"]
const PART_MOST := 0.7            # Phoenixfeder and Eisherz give back a part, never all
const WARD := 0.25
const WARD_RANK := 0.015

static func ward(rank: int) -> float:
	return 0.0 if bare else WARD + WARD_RANK * clampi(rank, 1, MAX_RANK)

## Values of a passive ability at a rank (pv3_values, fm_pv_values): an ability of its own carries the formulas of its
## form with its own factor.
static func passive(id: int, rank: int, power: float) -> Dictionary:
	var key := [-id, rank, power, bare]
	if _cache.has(key):
		return _cache[key]
	var d := entry(id)
	var src := form_of(id) if d.get("own", false) else id
	var F: Dictionary = data()["passive_values"].get(str(src), {})
	var lv := float(clampi(rank, 1, MAX_RANK))
	var k: float = d.get("pv_k", 1.0) * tune(id, int(lv))
	var v := {"level": int(lv)}
	for field in F:
		v[field] = _formula(F[field], lv, power, k)
		if not bare and GUARD_KEEPS.has(field):
			v[field] = minf(v[field] * GUARD_K, PART_MOST if field == "share" or field == "part" else INF)
	if not bare and not mend(id).is_empty():
		v["mend"] = _formula(mend(id)["heal"], lv, power, k)
		if mends_part(id):
			v["mend"] = minf(v["mend"], PART_MOST)
	_cache[key] = v
	return v

## How a protecting ability that is no pure heal heals (user 26.12.2026: every one of them, each in its own way): value
## of one deed as a formula, `most` deeds count at once, full again after `again` seconds, `row` the line on its card.
## Empty for the pure heals and for those that healed before.
static func mend(id: int) -> Dictionary:
	return data()["mend"].get(str(id), {})

## Whether its heal is a part of the damage of a blow (never more than PART_MOST) and not points of life.
static func mends_part(id: int) -> bool:
	return float(mend(id).get("most", 0.0)) > 1000.0

static func _formula(text_: String, lv: float, pw: float, k: float) -> float:
	var e: Expression = _formulas.get(text_)
	if e == null:
		e = Expression.new()
		if e.parse(text_, ["lv", "pw", "k"]) != OK:
			push_error("ability formula does not parse: " + text_)
			return 0.0
		_formulas[text_] = e
	return float(e.execute([lv, pw, k], _calc))
