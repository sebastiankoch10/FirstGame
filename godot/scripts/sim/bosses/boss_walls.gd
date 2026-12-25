class_name BossWalls
extends RefCounted
## What a boss lets stand in her way for a while: a wall of ice, a cage of threads or thorns, a stone moon (Boss-Design
## E6). A wall is a row of points that run up from the first to the last; it stops the heroine (a leap of a blink passes
## it) and stands until its time is over or a block of the boss that breaks walls touches it (BossDef.breaks). It hurts
## nobody. b.walls: {id, mat (its matter, BossMatter), p, start, run, until, gone}. Only logic: BossCraft draws them.

const HALF := 20.0                # half the thickness of a wall
const STEP := 26.0                # one piece of it every so far
const LEAP := 60.0                # a leap of more than this in one step passes a wall (a blink)

## A wall along the points p: it runs up from the first to the last within `run` seconds from the clock `start` on and
## stands until `until`. What stands on it when it rises is pushed to its side.
static func raise(b: Dictionary, p: PackedVector2Array, start: float, run: float, until: float, mat: String = "ice") -> Dictionary:
	var gone := PackedByteArray()
	gone.resize(p.size())
	b["wall_n"] = int(b.get("wall_n", 0)) + 1
	var w := {"id": b["wall_n"], "mat": mat, "p": p, "start": start, "run": run, "until": until, "gone": gone}
	b["walls"].append(w)
	return w

static func along(a: Vector2, e: Vector2) -> PackedVector2Array:
	var n := maxi(1, int(roundf(a.distance_to(e) / STEP)))
	var out := PackedVector2Array()
	for i in n + 1:
		out.append(a.lerp(e, float(i) / n))
	return out

## A ring round c; gap: degrees that stay open round the angle at.
static func round_about(c: Vector2, r: float, gap: float = 0.0, at: float = 0.0) -> PackedVector2Array:
	var n := int(roundf(TAU * r / STEP * (360.0 - gap) / 360.0))
	var out := PackedVector2Array()
	for i in n + 1:                                # without a gap the first again at the end: the ring is closed
		var a := at + gap * 0.5 + (360.0 - gap) * i / n
		out.append(c + Vector2(U.ldx(r, a), U.ldy(r, a)))
	return out

static func stands(b: Dictionary, w: Dictionary, i: int) -> bool:
	var n: int = w["p"].size()
	return i >= 0 and i < n and w["gone"][i] == 0 and float(b["clock"]) < float(w["until"]) \
		and float(b["clock"]) >= float(w["start"]) + float(w["run"]) * i / maxf(1.0, n - 1.0)

## One step (Bosses): what breaks walls breaks them, what is left holds the heroine.
static func step(sim, b: Dictionary) -> void:
	var walls: Array = b["walls"]
	var hero: Hero = sim.hero
	var at := Vector2(hero.x, hero.y - Hazards.FEET)
	for k in range(walls.size() - 1, -1, -1):
		if float(b["clock"]) > float(walls[k]["until"]) + 0.5:
			walls.remove_at(k)
	if walls.is_empty():
		b["was"] = at
		return
	var breaks: Array[String] = (b["def"] as BossDef).breaks
	for h in sim.hazards.list:
		if int(h["owner"]) == int(b["hid"]) and h["kind"] in breaks and Hazards.is_active(h):
			_break(sim, b, h)
	var held := hold(b, b["was"], at)
	if held != at:
		var q: Vector2 = sim.map.resolve(held.x, held.y + Hazards.FEET, Hero.BODY_R)
		hero.x = q.x
		hero.y = q.y
		at = Vector2(q.x, q.y - Hazards.FEET)
	b["was"] = at

static func _break(sim, b: Dictionary, h: Dictionary) -> void:
	h = h.duplicate()                              # a piece is thicker than a point
	h["r"] = float(h["r"]) + HALF
	h["width"] = float(h["width"]) + HALF
	for w in b["walls"]:
		var broke := PackedVector2Array()
		var p: PackedVector2Array = w["p"]
		for i in p.size():
			if stands(b, w, i) and Hazards.contains(h, p[i].x, p[i].y):
				w["gone"][i] = 1
				broke.append(p[i])
		if broke.size() > 0:
			sim.emit({"t": "boss_wall_break", "hid": b["hid"], "id": w["id"], "mat": w["mat"], "points": broke, "x": broke[0].x, "y": broke[0].y})

## Where she is after the walls held her on her way from `was` to `at` (the level of the blocks).
static func hold(b: Dictionary, was: Vector2, at: Vector2) -> Vector2:
	var leapt := was.distance_to(at) > LEAP
	for w in b["walls"]:
		var p: PackedVector2Array = w["p"]
		for i in p.size():
			if not stands(b, w, i):
				continue
			var a := p[i]
			var e := p[i + 1] if stands(b, w, i + 1) else a
			var q := a if e == a else Geometry2D.get_closest_point_to_segment(at, a, e)
			var crossed: bool = not leapt and e != a and Geometry2D.segment_intersects_segment(was, at, a, e) != null
			if not crossed and at.distance_to(q) >= HALF:
				continue
			var from := a if e == a else Geometry2D.get_closest_point_to_segment(was, a, e)
			var side := at - q if leapt else was - from
			if side.length() < 0.01:
				side = Vector2(-(e - a).y, (e - a).x) if e != a else Vector2.DOWN
			at = q + side.normalized() * (HALF + 0.01)
	return at
