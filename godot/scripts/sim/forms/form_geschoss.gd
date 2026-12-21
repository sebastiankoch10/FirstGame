class_name FormGeschoss
extends Form
## Form Geschoss: a shot leaves the hero toward a target. So far the Feuerball (101, fire) with its rule: it flies
## through normal enemies, sets them on fire and explodes at the end of the row or at an obstacle; from rank 6 the
## explosion is much bigger. Values and flight as in GameMaker (spell_v2_values, cast_spell, auto_spell_target,
## spell_projectile_step, spell_fireball_explode).

const NOSE := 21.0                # the point of contact lies this far ahead of the shot
const FLY_H := 30.0               # height of the flight over the floor (art pixels on the figures)
const CANDIDATES := 12

var shots: Array = []             # {x, y, dir, life, hits, damage, id, radius, big}
var next_shot := 1

func rows(power: float, a: int, b: int) -> Array:
	var va := values_at(power, a)
	var vb := values_at(power, b)
	return [["Schaden", fmt(va["damage"]), fmt(vb["damage"])],
		["Abklingzeit", secs(va["cooldown"] / 60.0), secs(vb["cooldown"] / 60.0)],
		["Radius", fmt(va["radius"]), fmt(vb["radius"])]]

func cast(sim, v: Dictionary) -> bool:
	var t := _target(sim, v)
	if t < 0:
		return false
	_launch(sim, v, t)
	return true

func step(sim) -> void:
	var i := shots.size() - 1
	while i >= 0:
		if _fly(sim, shots[i]):
			shots.remove_at(i)
		i -= 1

## The enemy whose surroundings hold the most enemies, among the twelve nearest in reach and in the picture; -1
## without one.
func _target(sim, v: Dictionary) -> int:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var reach: float = v["range"]
	var near := H.nearest(hero.x, hero.y, reach)
	if near < 0:
		return -1
	var cand: Array = []
	var seen := PackedInt32Array()
	for i in H.count:
		if H.hp[i] <= 0.0 or not H.visible(i):
			continue
		seen.append(i)
		if absf(H.x[i] - hero.x) > reach or absf(H.y[i] - hero.y) > reach:
			continue
		var d := U.pdist(hero.x, hero.y, H.x[i], H.y[i])
		if d <= reach:
			cand.append([d, i])
	cand.sort_custom(func(a, b): return a[0] < b[0] if a[0] != b[0] else a[1] < b[1])
	if cand.size() > CANDIDATES:
		cand.resize(CANDIDATES)
	var best := near
	var best_n := 0
	var rad: float = v["radius"]
	for c in cand:
		var cx := H.x[c[1]]
		var cy := H.y[c[1]]
		var n := 0
		for j in seen:
			if absf(H.x[j] - cx) <= rad and absf(H.y[j] - cy) <= rad and U.pdist(cx, cy, H.x[j], H.y[j]) <= rad:
				n += 1
		if n > best_n:
			best_n = n
			best = c[1]
	return best

func _launch(sim, v: Dictionary, target: int) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var d := AbilityData.entry(id)
	var speed: float = d["projectile_speed"]
	var contact := AbilityData.rule("fireball_contact")
	var tx := H.x[target]
	var ty := H.y[target] - 10.0
	var dir := U.pdir(hero.x, hero.y - 10.0, tx, ty)
	var sx := hero.x + U.ldx(18.0, dir)
	var sy := hero.y - 10.0 + U.ldy(18.0, dir)
	# the shot reaches the end of the row behind the target
	var ux := U.ldx(1.0, dir)
	var uy := U.ldy(1.0, dir)
	var reach := U.pdist(sx, sy, tx, ty)
	var limit: float = v["range"]
	for i in H.count:
		if H.hp[i] <= 0.0:
			continue
		var dx := H.x[i] - sx
		var dy := H.y[i] - 10.0 - sy
		var along := ux * dx + uy * dy
		if along <= reach or along > limit:
			continue
		var span := contact + 0.5 * (absf(uy) * 24.0 + absf(ux) * 40.0)
		if absf(ux * dy - uy * dx) <= span:
			reach = along
	var life := mini(int(ceilf(limit / speed)), maxi(4, int(ceilf(reach / speed))))
	var s := {"x": sx, "y": sy, "dir": dir, "life": life, "hits": [], "damage": v["damage"], "id": next_shot, "radius": v["radius"], "big": v["big"],
		"speed": speed, "contact": contact, "burn_time": float(U.gm_round(d["ignite_time"])), "burn_dps": float(d["ignite_dps"])}
	next_shot += 1
	shots.append(s)
	sim.emit(tag("ab_cast", {"x": sx, "y": sy, "dir": dir, "shot": s["id"]}))

## One step of a shot; true when it is gone.
func _fly(sim, s: Dictionary) -> bool:
	var H: Horde = sim.horde
	var speed: float = s["speed"]
	var contact: float = s["contact"]
	var steps := maxi(1, int(ceilf(speed / 2.0)))
	# only enemies near this step of the flight can be met: the fine steps test just those
	var near := PackedInt32Array()
	var lim := speed + NOSE + contact + Horde.CONTACT_R + 4.0
	var bx: float = s["x"]
	var by: float = s["y"] + 10.0
	for i in H.count:
		if absf(H.x[i] - bx) < lim and absf(H.y[i] - by) < lim and H.hp[i] > 0.0:
			near.append(i)
	for n in steps:
		s["x"] += U.ldx(speed / steps, s["dir"])
		s["y"] += U.ldy(speed / steps, s["dir"])
		var px: float = s["x"] + U.ldx(NOSE, s["dir"])
		var py: float = s["y"] + U.ldy(NOSE, s["dir"])
		var hits: Array = s["hits"]
		for i in near:
			if H.hp[i] <= 0.0 or hits.has(H.ids[i]):
				continue
			if U.pdist(px, py, H.x[i], H.y[i] - 10.0) > contact + Horde.CONTACT_R:
				continue
			hits.append(H.ids[i])
			H.damage(sim, i, s["damage"], kind(), s["dir"])
			H.ignite(i, s["burn_time"], s["burn_dps"])
			sim.emit(tag("ab_pierce", {"x": H.x[i], "y": H.y[i], "dir": s["dir"]}))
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
	var rad: float = s["radius"]
	for i in H.in_radius(px, py, rad):
		H.damage(sim, i, s["damage"], kind(), U.pdir(px, py, H.x[i], H.y[i] - 10.0))
		H.ignite(i, s["burn_time"], s["burn_dps"])
		n += 1
	# py is a point 10 above the feet in the logic; the ground point under it lies 10 further south
	sim.emit(tag("ab_burst", {"x": px, "y": py + 10.0, "radius": rad, "dir": s["dir"], "shot": s["id"], "hit": n, "big": s["big"],
		"dry": sim.map.is_dry(px, py + 10.0)}))
