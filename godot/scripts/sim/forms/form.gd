class_name Form
extends RefCounted
## A learned ability of the run. Its form is the flow (what happens when), its element decides look and status, and
## the rule of its own is the part of the flow only this ability has. The scripts beside this one hold one form
## each; the numbers come from AbilityData. Every form reports what happened as events that carry `id`, `el` and
## `form`, so the picture (fx_abilities.gd) can show any form in any element.

var id := 0
var key := ""                     # the form: "geschoss", "kette", "nova", "aura", "schild", "begleiter"
var el := AbilityData.STEEL
var active := true
var rank := 1
var cooldown := 0.0               # active: steps until the next cast
var casts := 0

func setup(ability_id: int) -> void:
	id = ability_id
	key = AbilityData.form_key(id)
	el = AbilityData.element_of(id)
	active = AbilityData.is_active(id)

func title() -> String:
	return AbilityData.title(id)

## Values at a rank (the own rank by default) and the hero's power of now.
func values(sim, lv: int = -1) -> Dictionary:
	return values_at(sim.hero.power, rank if lv < 0 else lv)

func values_at(power: float, lv: int) -> Dictionary:
	return AbilityData.values(id, lv, power) if active else AbilityData.passive(id, lv, power)

## Kind of damage for the picture of a hit: 0 blade and steel, else element + 1 (1 fire, 2 ice, 3 lightning, ...).
func kind() -> int:
	return el + 1

## What every event of this ability carries.
func tag(t: String, more: Dictionary = {}) -> Dictionary:
	var e := {"t": t, "id": id, "el": el, "form": key, "rank": rank}
	e.merge(more)
	return e

# ---------------------------------------------------------------- what a form may answer

## Active: casts when it finds its target; true when it did (the cooldown starts).
func cast(_sim, _v: Dictionary) -> bool:
	return false

## Every step: what the ability keeps running (shots in flight, a companion, a shield, an aura).
func step(_sim) -> void:
	pass

## Learned or raised: the old rank is 0 when it is new.
func ranked(_sim, _old: int) -> void:
	pass

## A hit on the hero: returns what is left for her life.
func absorb(_sim, amount: float) -> float:
	return amount

## Rows of the level-up card: [label, value at rank a, value at rank b].
func rows(_power: float, _a: int, _b: int) -> Array:
	return []

# ---------------------------------------------------------------- shared steps of the forms

## The nearest living enemy that is not taken yet and whose feet lie within reach of a point (fm_kt_next); -1 without.
static func next_free(H: Horde, px: float, py: float, reach: float, taken: Array) -> int:
	var best := -1
	var bd := reach
	for i in H.count:
		if H.hp[i] <= 0.0 or absf(H.x[i] - px) >= bd or absf(H.y[i] - py) >= bd:
			continue
		var d := U.pdist(px, py, H.x[i], H.y[i])
		if d < bd and not taken.has(H.ids[i]):
			bd = d
			best = i
	return best

## An enemy catches fire (the stronger flame stays).
static func burn(H: Horde, i: int, steps: float, dps: float) -> void:
	H.burn_time[i] = maxf(H.burn_time[i], steps)
	H.burn_dps[i] = maxf(H.burn_dps[i], dps)

## An enemy is slowed (frost): the stronger slow stays while one runs.
static func slow(H: Horde, i: int, steps: float, factor: float) -> void:
	H.slow_factor[i] = minf(H.slow_factor[i] if H.slow_time[i] > 0.0 else 1.0, factor)
	H.slow_time[i] = maxf(H.slow_time[i], steps)

## An enemy is shocked: it twitches and walks slower for these steps.
static func shock(H: Horde, i: int, steps: float) -> void:
	H.shock_time[i] = maxf(H.shock_time[i], steps)

## A normal enemy freezes in place for these seconds.
static func freeze(H: Horde, i: int, seconds: float) -> void:
	H.hit_stun[i] = maxf(H.hit_stun[i], seconds)
	H.frozen[i] = maxf(H.frozen[i], seconds)

static func fmt(v: float) -> String:
	return "%d" % int(roundf(v))

static func secs(v: float) -> String:
	return ("%.2f s" % v) if absf(v * 10.0 - roundf(v * 10.0)) > 0.001 else ("%.1f s" % v)
