class_name Throws
extends RefCounted
## How an ability is thrown: at the nearest enemy, at a point of the ground, from another place than hers, from one point
## at another. The runes build their patterns out of these (RuneWork), the hits of her weapon ask how far an ability
## reaches (Blows). An ability always aims at an enemy: where there is none, one without life stands there for the length
## of the cast (Horde.ghost).

const WHIRL := 240.0              # the Klingenwirbel turns on by itself: one throw lasts four seconds
const AHEAD := 160.0              # nobody left to aim at: it goes off this far ahead of her

## The Klingenwirbel turns round her by itself, wherever it is thrown.
static func whirls(f: Form) -> bool:
	return f.key == "wirbel" and f.el == 3

## How far f finds its target.
static func reach(f: Form, v: Dictionary) -> float:
	if f.id == 104 or f.id == 405:
		return float(v["radius"]) + AbilityData.rule("nova_wait")
	if whirls(f):
		return FormWirbel.WHIRL_R + 40.0
	return v["range"]

## How far f reaches now.
static func far(sim, f: Form) -> float:
	return reach(f, f.values(sim))

static func reaches(sim, f: Form) -> bool:
	return f != null and sim.horde.nearest(sim.hero.x, sim.hero.y, far(sim, f)) >= 0

static func values(sim, f: Form) -> Dictionary:
	var v := f.values(sim).duplicate()
	if whirls(f):
		v["cooldown"] = WHIRL
	return v

static func once(sim, f: Form, v: Dictionary) -> bool:
	if not f.fire(sim, v):
		return false
	f.casts += 1
	return true

## At the nearest enemy, with nobody there straight ahead of her.
static func ahead(sim, f: Form, v: Dictionary, dir: float) -> void:
	if not once(sim, f, v):
		at(sim, f, v, Vector2(sim.hero.x + U.ldx(AHEAD, dir), sim.hero.y + U.ldy(AHEAD, dir)))

## At a point of the ground.
static func at(sim, f: Form, v: Dictionary, p: Vector2) -> bool:
	var H: Horde = sim.horde
	H.forced = H.ghost(p.x, p.y)
	var ok := once(sim, f, v)
	H.forced = -1
	H.unghost()
	return ok

## As if she stood at `p`: what unfolds round her unfolds there.
static func from(sim, f: Form, v: Dictionary, p: Vector2, dir: float) -> void:
	send(sim, f, v, p, p + Vector2(U.ldx(24.0, dir), U.ldy(24.0, dir)))

## From one point at another.
static func send(sim, f: Form, v: Dictionary, p: Vector2, to: Vector2) -> void:
	var H: Horde = sim.horde
	H.forced = H.ghost(to.x, to.y)
	if there(sim, f, v, p):
		f.casts += 1
	H.forced = -1
	H.unghost()

## Ability f casts as if the hero stood at the ground point `p`.
static func there(sim, f: Form, v: Dictionary, p: Vector2) -> bool:
	var hero: Hero = sim.hero
	var own := Vector2(hero.x, hero.y)
	hero.x = p.x
	hero.y = p.y
	f.place = p
	var ok := f.fire(sim, v)
	f.place = Vector2.INF
	hero.x = own.x
	hero.y = own.y
	return ok
