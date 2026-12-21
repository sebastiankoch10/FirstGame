class_name Fields
extends RefCounted
## The small fields the choice ranks of the abilities of before leave behind (spell_field_add, spell_v2_step,
## spell_variant_field_step and spell_pillars_* of GameMaker): burning ground, a little sun that draws enemies in,
## things falling from the sky, a storm cell, a ball lightning, frozen ground, holy ground, vines, a star over the hero
## ice pillars that stand as walls, a ring of light that slows, the crack of the Bollwerk. A field belongs to its ability (Form.fields); it lies at a ground point and
## strikes the bodies around it (spell_targets at y - 10). Abilities.step moves them, the effects show Fields.pictures.
## What a field does at its strikes beyond the damage the ability decides (Form.field_hit, Form.field_end).

const MAX := 96                   # spell_field_add: at most so many fields
const ID0 := 100000               # picture ids of fields lie above those of the things of the form

## A new field of ability f: kind, ground point, radius, damage of one strike, seconds; `more` adds keys.
static func add(f: Form, kind: String, x: float, y: float, radius: float, damage: float, duration: float, more: Dictionary = {}) -> Dictionary:
	if f.fields.size() >= MAX:
		return {}
	var t := {"kind": kind, "x": x, "y": y, "r": radius, "dmg": damage, "dur": duration * f.dur_k, "age": 0.0, "next": 0.0, "ticks": 0,   # dur_pct of the equipment (spell_field_add)
		"hit": [], "id": ID0 + f.next_thing}
	f.next_thing += 1
	t.merge(more, true)
	f.fields.append(t)
	return t

## One step of every field of ability f; a field ends with its time.
static func step(sim, f: Form) -> void:
	var i := f.fields.size() - 1
	while i >= 0:
		if i >= f.fields.size():
			i -= 1
			continue
		var t: Dictionary = f.fields[i]
		t["age"] += U.DT
		match t["kind"]:
			"burn":
				_burn(sim, f, t)
			"pull":
				_pull(sim, f, t)
			"fall":
				_fall(sim, f, t)
			"cell":
				_cell(sim, f, t)
			"orb":
				_orb(sim, f, t)
			"frost", "lightcircle":
				_frost(sim, f, t)
			"quake":
				_quake(sim, f, t)
			"holy":
				_holy(sim, f, t)
			"vines":
				_vines(sim, f, t)
			"star":
				_star(sim, f, t)
			"pillar":
				_pillar(sim, t)
			"twister":
				_twister(sim, f, t)
		if t["age"] >= t["dur"]:
			if not t.get("ended", false):
				t["ended"] = true
				f.field_end(sim, t)
			f.fields.erase(t)
		i -= 1

## Burning ground (kind "field"): strikes everyone in it every half second.
static func _burn(sim, f: Form, t: Dictionary) -> void:
	if t["age"] >= t["next"]:
		t["next"] = t["age"] + 0.5
		t["ticks"] += 1
		f.area(sim, t["x"], t["y"], t["r"], t["dmg"])
		sim.emit(f.tag("ab_pulse", {"x": t["x"], "y": t["y"], "r": t["r"], "kind": "flare"}))

## A gravity field (kind "gravity", the little sun): draws normal enemies to its middle, 100 units a second, and strikes
## everyone in it every half second.
static func _pull(sim, f: Form, t: Dictionary) -> void:
	var H: Horde = sim.horde
	var cy: float = t["y"] - 10.0
	for e in Form.around(H, t["x"], t["y"], t["r"]):
		if Form.boss(H, e):
			continue
		var d := U.pdist(H.x[e], H.y[e] - 10.0, t["x"], cy)
		var a := U.pdir(H.x[e], H.y[e] - 10.0, t["x"], cy)
		var pull := minf(100.0 * U.DT, d)
		var nx := H.x[e] + U.ldx(pull, a)
		var ny := H.y[e] + U.ldy(pull, a)
		if not sim.map.blocked(nx, ny, Horde.CONTACT_R):
			H.x[e] = nx
			H.y[e] = ny
	if t["age"] >= t["next"]:
		t["next"] = t["age"] + 0.5
		t["ticks"] += 1
		f.area(sim, t["x"], t["y"], t["r"], t["dmg"])
		sim.emit(f.tag("ab_pulse", {"x": t["x"], "y": t["y"], "r": t["r"], "kind": "flare"}))

## Things from the sky (kind "meteor"): one strike after the other at its points, `gap` apart, 0.28 s after the start
## of a cycle; `stun` staggers normal enemies, `rock` tells the ability (Form.field_hit), `rain` starts the pattern again
## until the field ends.
static func _fall(sim, f: Form, t: Dictionary) -> void:
	var P: Array = t["points"]
	var cy0: float = t.get("cycle", 0.0)
	if t.get("rain", false) and t["ticks"] >= P.size() and t["age"] - cy0 > 0.5 and t["age"] < t["dur"] - 0.6:
		t["cycle"] = t["age"]
		t["ticks"] = 0
		cy0 = t["age"]
	var gap: float = t.get("gap", 0.35)
	if t["ticks"] < P.size() and t["age"] - cy0 >= t.get("start", 0.28) + t["ticks"] * gap:
		var p: Vector2 = P[t["ticks"]]
		t["ticks"] += 1
		var H: Horde = sim.horde
		var n := f.area(sim, p.x, p.y, t["r"], t["dmg"])
		if t.has("stun"):
			for e in Form.around(H, p.x, p.y, t["r"]):
				if not Form.boss(H, e):
					H.hit_stun[e] = maxf(H.hit_stun[e], t["stun"])
		sim.emit(f.tag("ab_burst", {"x": p.x, "y": p.y, "radius": t["r"], "dir": 270.0, "shot": t["id"], "hit": n, "big": t.get("rock", false),
			"dry": sim.map.is_dry(p.x, p.y)}))
		f.field_hit(sim, t, p.x, p.y)

## The storm cell: a bolt every quarter second on an enemy under the cloud; when it ends, what follows a cast.
static func _cell(sim, f: Form, t: Dictionary) -> void:
	if t["age"] >= t["next"]:
		t["next"] = t["age"] + 0.25
		var v := Form.around(sim.horde, t["x"], t["y"], t["r"])
		if v.size() > 0:
			var e := v[int(t["ticks"]) % v.size()]
			t["ticks"] += 1
			t["e"] = e
			f.field_hit(sim, t, sim.horde.x[e], sim.horde.y[e])

## Ball lightning: rolls to the nearest enemy (110 units a second, within 420) and crackles every 0.3 s.
static func _orb(sim, f: Form, t: Dictionary) -> void:
	var H: Horde = sim.horde
	var cy: float = t["y"] - 10.0
	var best := -1
	var bd := 420.0
	for i in H.count:
		if H.hp[i] <= 0.0 or absf(H.x[i] - t["x"]) > bd or absf(H.y[i] - 10.0 - cy) > bd:
			continue
		var d := U.pdist(H.x[i], H.y[i] - 10.0, t["x"], cy)
		if d < bd:
			bd = d
			best = i
	if best >= 0 and bd > 8.0:
		var a := U.pdir(t["x"], cy, H.x[best], H.y[best] - 10.0)
		t["x"] += U.ldx(minf(bd, 110.0 * U.DT), a)
		t["y"] += U.ldy(minf(bd, 110.0 * U.DT), a)
	if t["age"] >= t["next"]:
		t["next"] = t["age"] + 0.3
		var n := f.area(sim, t["x"], t["y"], t["r"], t["dmg"])
		if n > 0:
			sim.emit(f.tag("ab_pulse", {"x": t["x"], "y": t["y"], "r": t["r"], "kind": "flare"}))

## Frozen ground (and the fairy's circle of light): everything in it is slow, half pace (bosses .9); the damage once a
## second.
static func _frost(sim, f: Form, t: Dictionary) -> void:
	if t["age"] < t["next"]:
		return
	t["next"] = t["age"] + 0.25
	t["ticks"] += 1
	var H: Horde = sim.horde
	for e in Form.around(H, t["x"], t["y"], t["r"]):
		Form.slow(H, e, 30.0, 0.9 if Form.boss(H, e) else 0.5)
		if int(t["ticks"]) % 4 == 0 and t["dmg"] > 0.0:
			f.hit(sim, e, t["dmg"], 270.0)

## The crack of the Bollwerk (kind "quake"): the line from (x, y) to (ex, ey) breaks open once after a moment; normal
## enemies close to it stagger.
static func _quake(sim, f: Form, t: Dictionary) -> void:
	if t["ticks"] > 0 or t["age"] < 0.05:
		return
	t["ticks"] = 1
	var H: Horde = sim.horde
	var a := Vector2(t["x"], t["y"])
	var b := Vector2(t["ex"], t["ey"])
	var dir := U.pdir(a.x, a.y, b.x, b.y)
	for e in Form.seg(H, a.x, a.y, b.x, b.y, t["r"]):
		f.hit(sim, e, t["dmg"], dir)
	for e in Form.around(H, (a.x + b.x) * 0.5, (a.y + b.y) * 0.5, a.distance_to(b) * 0.5 + 30.0):
		var p := Vector2(H.x[e], H.y[e])
		if not Form.boss(H, e) and Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) < t["r"] + 12.0:
			H.hit_stun[e] = maxf(H.hit_stun[e], 0.4)
	sim.emit(f.tag("ab_line", {"x": a.x, "y": a.y, "bx": b.x, "by": b.y, "w": t["r"], "style": "gash"}))

## Holy ground: heals the hero by 0.75 % of her life each quarter second while she stands in it.
static func _holy(sim, f: Form, t: Dictionary) -> void:
	if t["age"] < t["next"]:
		return
	t["next"] = t["age"] + 0.25
	var hero: Hero = sim.hero
	if U.pdist(hero.x, hero.y, t["x"], t["y"]) <= t["r"] and hero.hp < hero.max_hp:
		f.heal(sim, hero.max_hp * 0.0075)

## Vines: a normal enemy that steps in is held once for 0.8 s.
static func _vines(sim, f: Form, t: Dictionary) -> void:
	if t["age"] < t["next"]:
		return
	t["next"] = t["age"] + 0.25
	var H: Horde = sim.horde
	var held: Array = t["hit"]
	for e in Form.around(H, t["x"], t["y"], t["r"]):
		if Form.boss(H, e) or held.has(H.ids[e]):
			continue
		held.append(H.ids[e])
		H.hit_stun[e] = maxf(H.hit_stun[e], 0.8)

## A star over the hero (kind "summon"): circles her and strikes the strongest enemy in reach every `every` seconds.
static func _star(sim, f: Form, t: Dictionary) -> void:
	var hero: Hero = sim.hero
	t["x"] = hero.x + U.ldx(54.0, t["age"] * 80.0)
	t["y"] = hero.y + U.ldy(20.0, t["age"] * 80.0)
	if t["age"] < t["next"]:
		return
	t["next"] = t["age"] + t.get("every", 0.5)
	var H: Horde = sim.horde
	var best := -1
	var bh := -1.0
	for i in H.count:
		if H.hp[i] <= 0.0 or not H.visible(i) or H.max_hp[i] <= bh:
			continue
		if U.pdist(H.x[i], H.y[i], hero.x, hero.y) <= t["r"]:
			bh = H.max_hp[i]
			best = i
	if best >= 0:
		f.hit(sim, best, t["dmg"], U.pdir(t["x"], t["y"], H.x[best], H.y[best]))
		sim.emit(f.tag("ab_zap", {"x": H.x[best], "y": H.y[best], "cx": t["x"], "cy": t["y"], "r": 0.0}))

## The blade tornado of the Klingenwirbel wanders through the enemies (90 units a second toward the nearest within 420 of
## her), strikes everyone in it every quarter second and shoves normal enemies sideways.
static func _twister(sim, f: Form, t: Dictionary) -> void:
	var H: Horde = sim.horde
	var near := H.nearest(sim.hero.x, sim.hero.y, 420.0)
	if near >= 0:
		t["dir"] = U.pdir(t["x"], t["y"], H.x[near], H.y[near])
	t["x"] += U.ldx(90.0 * U.DT, t["dir"])
	t["y"] += U.ldy(90.0 * U.DT, t["dir"])
	if t["age"] < t["next"]:
		return
	t["next"] = t["age"] + 0.25
	for e in Form.around(H, t["x"], t["y"], t["r"]):
		f.hit(sim, e, t["dmg"], t["dir"])
		if not Form.boss(H, e):
			var a := U.pdir(t["x"], t["y"], H.x[e], H.y[e]) + 90.0
			H.x[e] += U.ldx(6.0, a)
			H.y[e] += U.ldy(6.0, a)

## An ice pillar is a wall: an enemy inside one is pushed out (spell_pillars_push).
static func _pillar(sim, t: Dictionary) -> void:
	var H: Horde = sim.horde
	var r := 20.0 + Horde.CONTACT_R
	for e in H.in_radius(t["x"], t["y"] - 10.0, r):
		var d := U.pdist(t["x"], t["y"], H.x[e], H.y[e])
		if d < r:
			var a := U.pdir(t["x"], t["y"], H.x[e], H.y[e]) if d > 0.01 else 90.0
			var nx: float = t["x"] + U.ldx(r, a)
			var ny: float = t["y"] + U.ldy(r, a)
			if not sim.map.blocked(nx, ny, Horde.CONTACT_R):
				H.x[e] = nx
				H.y[e] = ny

## An enemy marked by the Frostnova or the Frostlanze bursts into shards when it dies: they strike its neighbours
## (spell_shatter, ObjectMonster Step).
static func shatter(sim, f: Form) -> void:
	var H: Horde = sim.horde
	for k in H.died_ids.size():
		var eid := H.died_ids[k]
		if not f.shards.has(eid):
			continue
		var s: Array = f.shards[eid]
		f.shards.erase(eid)
		if s[0] >= sim.time:
			var p: Vector2 = H.died[k]
			var n := f.area(sim, p.x, p.y, 62.0, s[1])
			sim.emit(f.tag("ab_burst", {"x": p.x, "y": p.y, "radius": 62.0, "dir": 270.0, "shot": 0, "hit": n, "big": false, "dry": sim.map.is_dry(p.x, p.y)}))
	if f.shards.size() > 400:
		for eid in f.shards.keys():
			if f.shards[eid][0] < sim.time:
				f.shards.erase(eid)

## What the fields of ability f show: a light on the ground, a ball in the air, a falling stone, a crystal.
static func pictures(f: Form) -> Array:
	var out: Array = []
	for t in f.fields:
		var k := clampf(minf(float(t["age"]) / 0.2, (float(t["dur"]) - float(t["age"])) / 0.3), 0.0, 1.0)
		match t["kind"]:
			"burn", "frost", "holy", "vines", "lightcircle":
				out.append({"id": t["id"], "x": t["x"], "y": t["y"], "look": "field", "r": t["r"], "k": k, "core": t["kind"] == "holy" or t["kind"] == "lightcircle"})
			"pull":
				out.append({"id": t["id"], "x": t["x"], "y": t["y"], "look": "field", "r": t["r"], "k": k, "core": true})
				if t.get("sun", false):
					out.append({"id": t["id"] + 50000, "x": t["x"], "y": t["y"], "look": "shot", "h": 46.0, "s": 2.2 * k, "flare": true})
			"orb":
				out.append({"id": t["id"], "x": t["x"], "y": t["y"], "look": "shot", "h": 14.0, "s": 1.4 * k, "flare": true})
			"star":
				out.append({"id": t["id"], "x": t["x"], "y": t["y"], "look": "shot", "h": 45.0, "s": 1.1 * k})
			"cell":
				out.append({"id": t["id"], "x": t["x"], "y": t["y"], "look": "shot", "h": 190.0, "s": 2.6 * k, "lit": 0.6})
			"pillar":
				out.append({"id": t["id"], "x": t["x"], "y": t["y"], "look": "rock", "r": 16.0, "k": k})
			"twister":
				out.append({"id": t["id"], "x": t["x"], "y": t["y"], "look": "ring", "arcs": 3, "arc": 50.0, "rr": t["r"], "sq": 0.6,
					"rot": float(t["age"]) * 600.0, "dur": t["dur"], "age": t["age"]})
			"fall":
				# what still falls: a stone in the last 0.6 s before it strikes (tech_fx "fall")
				var P: Array = t["points"]
				var cy0: float = t.get("cycle", 0.0)
				var gap: float = t.get("gap", 0.35)
				for n in range(int(t["ticks"]), P.size()):
					var u := (float(t["age"]) - cy0 - (float(t.get("start", 0.28)) + n * gap - 0.6)) / 0.6
					if u >= 0.0 and u < 1.0:
						var p: Vector2 = P[n]
						out.append({"id": t["id"] + 1000 * (n + 1), "x": p.x, "y": p.y, "look": "shot", "h": (1.0 - u) * 300.0 + 10.0,
							"s": 1.6 if t.get("rock", false) else 1.0})
	return out
