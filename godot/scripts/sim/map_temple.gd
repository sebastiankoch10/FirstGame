class_name MapTemple
extends RefCounted
## What the generated map of the temple has of its own (Weltregel WR1 to WR5, 25.12.2026): three terraces that rise to the
## hall in the north (MapRelief "steps"), retaining walls with spouts and flights of stairs between them, roofed walks
## over the ways, the cistern under gratings and where the floor fell in, and three landmarks.

const FOOT := 30.0                 # a retaining wall stands this far south of its line, on the lower ground
const FLIGHT := 215.0              # length of a flight of stairs
const HALF := 190.0                # and half its width
const CHEEK := 52.0                # width of its cheeks
const PIECE := 192.0               # a piece of a wall is 4 m long

## A line between two rows of zones: the retaining wall of the upper terrace, a flight of stairs in every opening.
static func terrace(g: MapGen, line: float, a0: float, a1: float, gaps: Array) -> void:
	var from := a0
	var runs: Array = []
	for q in gaps:
		runs.append([from, q[0]])
		from = q[1]
	runs.append([from, a1])
	var after := 1
	for r in runs:
		var len: float = r[1] - r[0]
		if len < 20.0:
			continue
		g.boxes.append([r[0], line - 70.0, r[1], line + 70.0, 60.0, 1])
		var n := maxi(1, U.gm_round(len / PIECE))
		var k := len / (n * PIECE)
		for i in n:
			var x: float = r[0] + (i + 0.5) * len / n
			var w := g._rand()
			after += 1
			var end := i == 0 or i == n - 1
			if after > 3 and w < 0.45 and not end:
				after = 0
				g._add("terrassenwand_speier", x, line + FOOT, 0.0, k, 0.0, 1.0, 1.0)
				g.boxes.append([x - 76.0 * k, line + 60.0, x + 76.0 * k, line + 132.0, 60.0, 1])
			elif w < 0.55 or end:
				g._add("terrassenwand_a", x, line + FOOT, 0.0, k, 0.0, 1.0, 1.0)
			elif w < 0.85:
				g._add("terrassenwand_b", x, line + FOOT, 0.0, k, 0.0, 1.0, 1.0)
			else:
				g._add("terrassenwand_bruch", x, line + FOOT, 0.0, k, 0.0, 1.0, 1.0)
	for q in gaps:
		var c: float = (q[0] + q[1]) * 0.5
		g._add("treppe_terrasse", c, line)
		g.stairs.append([c, line, HALF, FLIGHT])
		g.laid.append([c - HALF - 90.0, line - 60.0, c + HALF + 90.0, line + FLIGHT + 20.0])
		for s in [-1.0, 1.0]:
			g.boxes.append([minf(c + s * HALF, c + s * (HALF + CHEEK)), line - 20.0, maxf(c + s * HALF, c + s * (HALF + CHEEK)), line + FLIGHT + 20.0, 90.0, 1])

## Walls from court to court: mostly whole, here and there one has fallen.
static func wall_piece(g: MapGen, rim: bool) -> String:
	var w := g._rand()
	if not rim and w < 0.16:
		return "tempelmauer_bruch"
	return "tempelmauer_a" if w < 0.6 else "tempelmauer_b"

static func _solid(g: MapGen, x: float, y: float, r: float, h: float) -> void:
	g._circle(x, y, r, h)
	g.solids.append([x, y, r + 30.0])

## The fountain of the great bird, the head of the bird of stone, the house of the bell.
static func landmarks(g: MapGen, pool: Array) -> void:
	var todo := ["fountain", "colossus", "bell"]
	for z in pool:
		if todo.is_empty():
			return
		var s := g._site(z, 270.0, 780.0, 320.0)
		if s.is_empty():
			continue
		var x: float = s[0]
		var y: float = s[1]
		var what: String = todo.pop_front()
		match what:
			"fountain":
				g._add("vogelbrunnen", x, y)
				_solid(g, x, y, 192.0, 90.0)
			"colossus":
				g._add("vogelkoloss", x, y, 14.0)
				_solid(g, x, y, 112.0, 160.0)
				_solid(g, x - 20.0, y + 128.0, 48.0, 90.0)
				_solid(g, x + 190.0, y - 80.0, 64.0, 200.0)
			"bell":
				g._add("glockenhaus", x, y)
				_solid(g, x, y, 142.0, 300.0)
				for e in [[-235.0, -110.0, 1.35], [225.0, 90.0, 1.1]]:
					g._tree(x + e[0], y + e[1], e[2])
		for i in 6:
			var a := TAU * i / 6.0 + 0.4
			g._add("grasbueschel_a", x + cos(a) * 262.0, y + sin(a) * 250.0, g._range(0.0, 360.0), g._range(0.9, 1.3))
		g.clear.append([x, y, 350.0])
		g.vistas.append([x, y, 540.0])
		g.wonders.append([what, x, y])

## The cistern: gratings on the ways, and holes where the floor fell into the water.
static func cistern(g: MapGen, bz: int) -> void:
	var holes := 0
	for z in 9:
		if z == bz or holes >= 5:
			continue
		var s := g._site(z, 300.0, 900.0, 235.0)
		if s.is_empty():
			continue
		var x: float = s[0]
		var y: float = s[1]
		g._add("zisternenbruch", x, y)
		g.voids.append([x - 184.0, y - 136.0, x + 184.0, y + 136.0])
		g.boxes.append([x - 196.0, y - 150.0, x + 196.0, y + 150.0, 60.0, 1])
		g.clear.append([x, y, 270.0])
		g.vistas.append([x, y, 430.0])
		g.wonders.append(["hole", x, y])
		holes += 1
	for e in g.paths:
		if e[5]:
			continue
		var len := U.pdist(e[0], e[1], e[2], e[3])
		for t in [0.5, 0.2, 0.8]:
			var x: float = lerpf(e[0], e[2], t)
			var y: float = lerpf(e[1], e[3], t)
			if len < 260.0 or not g._work_ok(x, y, 94.0, 94.0, 40.0):
				continue
			var close := false
			for p in g.panes:
				close = close or U.pdist(x, y, (p[0] + p[2]) * 0.5, (p[1] + p[3]) * 0.5) < 620.0
			if close:
				continue
			g._add("zisternengitter", x, y)
			var a := [x - 77.0, y - 77.0, x + 77.0, y + 77.0]
			g.panes.append(a)
			g.laid.append([x - 94.0, y - 94.0, x + 94.0, y + 94.0])
			break

## Roofed walks over the ways that run north and south or east and west.
static func walks(g: MapGen, bz: int, piece: String = "wandelgang") -> void:
	var made := 0
	for e in g.paths.duplicate():
		if made >= 5 or e[5]:
			continue
		var len := U.pdist(e[0], e[1], e[2], e[3])
		if len < 430.0:
			continue
		var ux: float = (e[2] - e[0]) / len
		var uy: float = (e[3] - e[1]) / len
		var upright := absf(uy) > absf(ux)
		var x := lerpf(e[0], e[2], 0.5)
		var y := lerpf(e[1], e[3], 0.5)
		if minf(absf(ux), absf(uy)) > 0.42 or not MapForest._free(g, x, y, 250.0):
			continue
		var near_other := false
		for p in g.paths:
			if p != e and MapGen.seg_dist(x, y, p[0], p[1], p[2], p[3]) < 270.0:
				near_other = true
		if near_other or not g._work_ok(x, y, 170.0 if upright else 216.0, 216.0 if upright else 170.0, 40.0):
			continue
		g._add(piece, x, y, 0.0 if upright else 90.0)
		for s in [-1.0, 1.0]:
			for k in [-187.0, -62.0, 62.0, 187.0]:
				var px: float = x + (s * 142.0 if upright else k)
				var py: float = y + (k if upright else s * 142.0)
				g._circle(px, py, 20.0, 180.0)
				g.solids.append([px, py, 44.0])
		g.clear.append([x, y, 225.0])
		g.wonders.append(["walk", x, y])
		made += 1
