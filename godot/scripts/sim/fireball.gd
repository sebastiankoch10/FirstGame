class_name Fireball
extends RefCounted
## Feuerball (Geschoss, Feuer), rank 1: values and flight as in GameMaker (catalog entry 101, cast_spell,
## spell_projectile_step, spell_fireball_explode). It flies through normal enemies and explodes at the end of the row
## or at an obstacle. Cast by itself on the densest group in reach (auto_spell_target).

const BASE_DAMAGE := 142.0
const POWER_SCALING := 9.818
const BALANCE := 0.8              # spell_balance_factor(101)
const COOLDOWN := 90.0            # steps
const SPEED := 11.0               # world units per step
const LIFETIME := 60
const RADIUS := 72.0
const CONTACT_R := 18.0
const NOSE := 21.0
const TARGET_RANGE := 600.0
const BURN_TIME := 60.0
const BURN_DPS := 1.0
const FLY_H := 30.0               # height of the flight over the floor (art pixels on the figures)

var cooldown := 40.0
var shots: Array = []             # {x, y, dir, life, hits, damage, id}
var next_id := 1
var enabled := true

func damage_value(hero: Hero) -> float:
	return float(U.gm_round((BASE_DAMAGE + hero.power * POWER_SCALING) * BALANCE))

func step(sim) -> void:
	if enabled:
		cooldown = maxf(0.0, cooldown - 1.0)
		if cooldown <= 0.0:
			var t := _target(sim)
			if t >= 0:
				_cast(sim, t)
				cooldown = COOLDOWN
	var i := shots.size() - 1
	while i >= 0:
		if _fly(sim, shots[i]):
			shots.remove_at(i)
		i -= 1

## The enemy whose surroundings hold the most enemies, among the twelve nearest in reach; -1 without one.
func _target(sim) -> int:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var near := H.nearest(hero.x, hero.y, TARGET_RANGE)
	if near < 0:
		return -1
	var cand: Array = []
	for i in H.count:
		if H.hp[i] <= 0.0:
			continue
		var d := U.pdist(hero.x, hero.y, H.x[i], H.y[i])
		if d > TARGET_RANGE:
			continue
		cand.append([d, i])
	cand.sort_custom(func(a, b): return a[0] < b[0] if a[0] != b[0] else a[1] < b[1])
	if cand.size() > 12:
		cand.resize(12)
	var best := near
	var best_n := 0
	for c in cand:
		var n := H.in_radius(H.x[c[1]], H.y[c[1]] - 10.0, RADIUS).size()
		if n > best_n:
			best_n = n
			best = c[1]
	return best

func _cast(sim, target: int) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var tx := H.x[target]
	var ty := H.y[target] - 10.0
	var dir := U.pdir(hero.x, hero.y - 10.0, tx, ty)
	var sx := hero.x + U.ldx(18.0, dir)
	var sy := hero.y - 10.0 + U.ldy(18.0, dir)
	# the shot reaches the end of the row behind the target
	var ux := U.ldx(1.0, dir)
	var uy := U.ldy(1.0, dir)
	var reach := U.pdist(sx, sy, tx, ty)
	var limit := SPEED * LIFETIME
	for i in H.count:
		if H.hp[i] <= 0.0:
			continue
		var dx := H.x[i] - sx
		var dy := H.y[i] - 10.0 - sy
		var along := ux * dx + uy * dy
		if along <= reach or along > limit:
			continue
		var span := CONTACT_R + 0.5 * (absf(uy) * 24.0 + absf(ux) * 40.0)
		if absf(ux * dy - uy * dx) <= span:
			reach = along
	var life := mini(LIFETIME, maxi(4, int(ceilf(reach / SPEED))))
	var s := {"x": sx, "y": sy, "dir": dir, "life": life, "hits": [], "damage": damage_value(hero), "id": next_id}
	next_id += 1
	shots.append(s)
	sim.emit({"t": "fireball_cast", "x": sx, "y": sy, "dir": dir, "id": s["id"]})

## One step of a shot; true when it is gone.
func _fly(sim, s: Dictionary) -> bool:
	var H: Horde = sim.horde
	var steps := maxi(1, int(ceilf(SPEED / 2.0)))
	for n in steps:
		s["x"] += U.ldx(SPEED / steps, s["dir"])
		s["y"] += U.ldy(SPEED / steps, s["dir"])
		var px: float = s["x"] + U.ldx(NOSE, s["dir"])
		var py: float = s["y"] + U.ldy(NOSE, s["dir"])
		var hits: Array = s["hits"]
		for i in H.count:
			if H.hp[i] <= 0.0 or hits.has(H.ids[i]):
				continue
			if U.pdist(px, py, H.x[i], H.y[i] - 10.0) > CONTACT_R + Horde.CONTACT_R:
				continue
			hits.append(H.ids[i])
			H.damage(sim, i, s["damage"], 1, s["dir"])
			H.ignite(i, BURN_TIME, BURN_DPS)
			sim.emit({"t": "fireball_pierce", "x": H.x[i], "y": H.y[i], "dir": s["dir"]})
		if sim.map.blocked(px, py, 4.0) or not sim.map.play.grow(60.0).has_point(Vector2(px, py)):
			_explode(sim, s, px, py)
			return true
	s["life"] -= 1
	if s["life"] <= 0:
		_explode(sim, s, s["x"], s["y"])
		return true
	return false

func _explode(sim, s: Dictionary, px: float, py: float) -> void:
	var H: Horde = sim.horde
	var n := 0
	for i in H.in_radius(px, py, RADIUS):
		H.damage(sim, i, s["damage"], 1, U.pdir(px, py, H.x[i], H.y[i] - 10.0))
		H.ignite(i, BURN_TIME, BURN_DPS)
		n += 1
	# py is a point 10 above the feet in the logic; the ground point under it lies 10 further south
	sim.emit({"t": "fireball_explode", "x": px, "y": py + 10.0, "radius": RADIUS, "dir": s["dir"], "id": s["id"], "hit": n,
		"dry": sim.map.is_dry(px, py + 10.0)})
