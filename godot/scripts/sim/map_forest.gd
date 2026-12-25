class_name MapForest
extends RefCounted
## What the generated map of the forest has beside walls and clutter (Weltregel W1 to W8, 25.12.2026): its three
## landmarks, each on a clearing off the paths of its own zone and a vista of the camera, and the hollow trunks its ways
## run through. The ravine is MapGen._plan_ravine, the heights of its zones MapRelief. Nothing hangs free between the
## camera and the ground (user 25.12.2026: the boughs of a roof of leaves that did are gone).

const CLEAR := 330.0

## The broad old tree with lanterns round its foot, the stone guardian that fell, the ring of giant mushrooms.
static func landmarks(g: MapGen, pool: Array) -> void:
	var todo := ["tree", "guardian", "ring"]
	for z in pool:
		if todo.is_empty():
			return
		var s := g._site(z, 260.0, 780.0, CLEAR)
		if s.is_empty():
			continue
		var x: float = s[0]
		var y: float = s[1]
		var what: String = todo.pop_front()
		match what:
			"tree":
				_old_tree(g, x, y)
			"guardian":
				_guardian(g, x, y)
			"ring":
				_ring(g, x, y)
		g.clear.append([x, y, CLEAR + 30.0])
		g.vistas.append([x, y, 540.0])
		g.wonders.append([what, x, y])

static func _solid(g: MapGen, x: float, y: float, r: float, h: float) -> void:
	g._circle(x, y, r, h)
	g.solids.append([x, y, r + 30.0])

static func _old_tree(g: MapGen, x: float, y: float) -> void:
	const WIDE := 1.9                          # broad, but no higher than the wood round it: a giant one reached the camera (user 25.12.2026)
	const HIGH := 1.25
	g._add("urbaum_stamm", x, y, 20.0, WIDE, 0.0, WIDE, HIGH)
	g._add("urbaum_krone", x, y, 20.0, WIDE, -111 * HIGH, WIDE, HIGH)
	_solid(g, x, y, 100.0, 270.0)
	for i in 5:
		var a := TAU * i / 5.0 + 0.3
		var px := x + cos(a) * 235.0
		var py := y + sin(a) * 235.0
		g._add("laternenpfeiler" if i % 2 == 0 else "riesenpilz_b", px, py, g._range(0.0, 360.0), 1.0 if i % 2 == 0 else 0.8)
		_solid(g, px, py, 22.0, 90.0)
	for i in 7:
		var a := TAU * i / 7.0
		g._add("mondblueten", x + cos(a) * 160.0, y + sin(a) * 160.0, g._range(0.0, 360.0), g._range(0.9, 1.2))

static func _guardian(g: MapGen, x: float, y: float) -> void:
	var k := 2.3
	g._add("waechter_gefallen", x, y, 12.0, k)
	for q in [-150.0, -50.0, 50.0, 150.0]:
		_solid(g, x + q, y - q * 0.2, 58.0, 200.0)
	g._add("waechter_kopf", x + 268.0, y + 96.0, 40.0, k)
	_solid(g, x + 268.0, y + 96.0, 56.0, 130.0)
	for i in 6:
		var a := TAU * i / 6.0 + 0.5
		g._add("farn_gross" if i % 2 == 0 else "mondpilze", x + cos(a) * 250.0, y + sin(a) * 190.0, g._range(0.0, 360.0), g._range(0.8, 1.1))

static func _ring(g: MapGen, x: float, y: float) -> void:
	for i in 7:
		var a := TAU * i / 7.0 + 0.2
		var px := x + cos(a) * 232.0
		var py := y + sin(a) * 215.0
		var k := g._range(0.8, 1.25)
		g._add("riesenpilz_a", px, py, g._range(0.0, 360.0), k)
		_solid(g, px, py, 44.0 * k, 190.0 * k)
	for i in 9:
		var a := TAU * i / 9.0
		g._add("mondblueten", x + cos(a) * 110.0, y + sin(a) * 100.0, g._range(0.0, 360.0), 1.0)

## Hollow trunks over the ways: one walks through them.
static func hollow_trunks(g: MapGen) -> void:
	var logs := 0
	for e in g.paths.duplicate():
		if logs >= 4 or e[5]:
			continue
		var len := U.pdist(e[0], e[1], e[2], e[3])
		if len < 520.0:
			continue
		var t := g._range(0.42, 0.58)
		var x := lerpf(e[0], e[2], t)
		var y := lerpf(e[1], e[3], t)
		if g.in_ravine(x, y, 480.0) or not _free(g, x, y, 260.0):
			continue
		var ux: float = (e[2] - e[0]) / len
		var uy: float = (e[3] - e[1]) / len
		var sides: Array = []
		for k in [-160.0, -80.0, 0.0, 80.0, 160.0]:
			for s in [-1.0, 1.0]:
				sides.append([x + ux * k - uy * s * 176.0, y + uy * k + ux * s * 176.0, 34.0])
		var near_other := false
		for p in g.paths:                          # no second way may end in its side
			if p != e and MapGen.seg_dist(x, y, p[0], p[1], p[2], p[3]) < 300.0:
				near_other = true
		if near_other:
			continue
		g._add("hohler_stamm", x, y, rad_to_deg(atan2(-uy, ux)) + 90.0, 1.0)
		for s in sides:
			g._circle(s[0], s[1], s[2], 200.0)
			g.solids.append([s[0], s[1], s[2] + 30.0])
		g.clear.append([x, y, 230.0])
		g.wonders.append(["log", x, y])
		logs += 1

static func _free(g: MapGen, x: float, y: float, r: float) -> bool:
	for c in g.clear:
		if U.pdist(x, y, c[0], c[1]) < c[2] + r * 0.6:
			return false
	return not g._in_block(x, y, r) and x > r + MapGen.RIM and y > r + MapGen.RIM and x < MapGen.SIZE - r - MapGen.RIM and y < MapGen.SIZE - r - MapGen.RIM
