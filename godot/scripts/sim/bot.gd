class_name Bot
extends RefCounted
## She plays by herself, the same way every run: for recordings, measurements and the tests of a whole run.
## She walks from the start through the south gate into the hall and rounds it, stops to fight, rolls out of heavy
## strikes and danger areas, jumps and dives now and then, takes every level-up card and stands up after a lost life.
## She walks to an element orb or a chest near her and gives every charge to the first ability without an element.

const LOOP := [[0.0, -8.5], [8.5, -7.5], [9.5, 0.0], [8.5, 7.5], [0.0, 8.5], [-8.5, 7.5], [-9.5, 0.0], [-8.5, -7.5]]
const ENTRY := [[0.0, -17.0], [0.0, -12.0]]
const STAY := 50                  # steps she holds each place and fights
const TRIP_EVERY := 5             # every n-th place she leaves the hall through the nearest gate and comes back

var leg := 0
var hold := 0
var places := 0
var trip: Array = []
var stuck := 0
var best_d := 1.0e9
var jump_in := 600
var dive_in := -1
var steps := 0
var tripped_at := -1
var answers := true               # false: she leaves the windows open (pictures of the windows)

func _goal() -> Vector2:
	if not trip.is_empty():
		return trip[0]
	var e := ENTRY.size()
	if leg < e:
		return U.m_to_u(ENTRY[leg][0], ENTRY[leg][1])
	var p: Array = LOOP[(leg - e) % LOOP.size()]
	return U.m_to_u(p[0], p[1])

func _next() -> void:
	hold = STAY
	stuck = 0
	best_d = 1.0e9
	if not trip.is_empty():
		trip.pop_front()
		return
	leg += 1
	places += 1

func input(sim: Sim) -> Dictionary:
	steps += 1
	var out := {}
	var hero := sim.hero
	if not sim.progress.choice.is_empty():
		if answers:
			out["choose"] = 0
		return out
	if sim.life_lost:
		if answers:
			out["confirm"] = true
		return out
	if answers:
		var lk := _link(sim)
		if not lk.is_empty():
			return {"link": lk}
	# roll out of a heavy strike that is about to fall, or out of an area that is about to hit
	if hero.dodge_cooldown <= 0.0 and hero.motion == Hero.GROUNDED:
		var away := -1.0
		for id in sim.horde.heavies:
			var S: Dictionary = sim.horde.heavies[id]
			if int(S["stage"]) == 0 and float(S["t"]) >= float(S["wind"]) - 0.12 and U.pdist(S["x"], S["y"], hero.x, hero.y) <= float(S["r"]) + 14.0:
				away = U.pdir(hero.x, hero.y, S["x"], S["y"])       # through the blow: a perfect dodge
		if away < 0.0:
			for z in sim.zones.list:
				var left: float = float(z["warning"]) - float(z["age"])
				if z["hit_once"] and left < 0.14 and left > -0.05 and U.pdist(z["x"], z["y"], hero.x, hero.y - 10.0) <= float(z["r"]) + 6.0:
					away = U.pdir(z["x"], z["y"] + 10.0, hero.x, hero.y) if U.pdist(z["x"], z["y"] + 10.0, hero.x, hero.y) > 4.0 else hero.facing
		# pressed by a crowd: roll on toward the next place
		if away < 0.0 and hero.hp < hero.max_hp * 0.75 and sim.horde.in_radius(hero.x, hero.y, 40.0).size() >= 4:
			var g := _goal()
			away = U.pdir(hero.x, hero.y, g.x, g.y)
			hold = 0
		if away >= 0.0:
			return {"mx": U.ldx(1.0, away), "my": U.ldy(1.0, away), "dodge": true}
	# a jump with a dive now and then
	if hero.motion == Hero.GROUNDED and hero.dodge_timer <= 0.0:
		jump_in -= 1
		if jump_in <= 0:
			jump_in = 900 + (steps % 7) * 60
			dive_in = 14 if places % 2 == 0 else -1
			out["jump"] = true
	elif hero.motion == Hero.RISING or hero.motion == Hero.FALLING:
		if dive_in >= 0:
			dive_in -= 1
			if dive_in < 0:
				out["jump"] = true
	for p in sim.pickups.list:
		if (p["kind"] == "orb" or p["kind"] == "chest") and U.pdist(p["x"], p["y"], hero.x, hero.y) < 360.0:
			out["mx"] = float(p["x"]) - hero.x
			out["my"] = float(p["y"]) - hero.y
			return out
	if hold > 0:
		hold -= 1
		return out
	var goal := _goal()
	var d := U.pdist(hero.x, hero.y, goal.x, goal.y)
	if d < 18.0:
		_next()
		# a trip out of the hall and back through the nearest gate
		if trip.is_empty() and leg >= ENTRY.size() and places % TRIP_EVERY == 0 and places != tripped_at and not sim.map.gates.is_empty():
			tripped_at = places
			var bg: Array = sim.map.gates[0]
			for g in sim.map.gates:
				if U.pdist(g[0], g[1], hero.x, hero.y) < U.pdist(bg[0], bg[1], hero.x, hero.y):
					bg = g
			var c := sim.map.hall.get_center()
			var o := Vector2(bg[0] - c.x, bg[1] - c.y).normalized()
			trip = [Vector2(bg[0], bg[1]) - o * 60.0, Vector2(bg[0], bg[1]) + o * 250.0, Vector2(bg[0], bg[1]) - o * 60.0]
		return out
	# held up (a pillar, a crowd): go on to the next place
	if d < best_d - 4.0:
		best_d = d
		stuck = 0
	else:
		stuck += 1
		if stuck > 240:
			_next()
			return out
	out["mx"] = goal.x - hero.x
	out["my"] = goal.y - hero.y
	return out

## A charge waits: [place, element] for the first ability that has no element yet, else nothing (she keeps it).
func _link(sim: Sim) -> Array:
	for el in sim.elements.full():
		for slot in AbilityData.slots(true) + AbilityData.slots(false):
			var f: Form = sim.abilities.at_slot(slot)
			if f != null and f.el < 0 and sim.abilities.can_take(f, el):
				return [slot, el]
	return []
