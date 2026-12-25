class_name MapRidge
extends RefCounted
## The generated map of the castle (Weltregel WR1 to WR5, 25.12.2026): three rows of courts, each a step higher than the
## one south of it, on a ridge over a sea of clouds. One walks along a row from gate to gate, then over a roofed bridge up
## to the next: a hairpin way to the keep, with one bridge more as a short cut. Between the rows and round the castle the
## rock falls away (MapRelief "ridge"); feet are blocked by boxes along the gorges and circles where the rock broke.

const G := 230.0                   # half the width of a gorge
const EDGE := 186.0                # the outer edge of the courts, this far inside the map
const LAND := 60.0                 # the court of the boss has this much flat ground round it
const STEP := 96.0                 # a row lies this much higher than the next one south of it (2 m)
const DROP := 760.0                # the rock falls this far
const PIECE := 192.0

static func links(g: MapGen) -> void:
	for r in 3:
		g._link(r * 3, r * 3 + 1)
		g._link(r * 3 + 1, r * 3 + 2)
	var s := 0 if g._rand() < 0.5 else 2
	g._link(3 + s, 6 + s)
	g._link(2 - s, 5 - s)
	if g._rand() < 0.5:                            # the short cut
		g._link(4, 7)
	else:
		g._link(1, 4)

## Signed distance to the edge of the rock: above 0 ground to stand on.
static func land(g: MapGen, x: float, y: float) -> float:
	var d := minf(_line(x, false), _line(y, true))
	for c in g.bays:
		d = minf(d, U.pdist(x, y, c[0], c[1]) - float(c[2]))
	return maxf(d, LAND - MapIsles._block_dist(g, x, y))

static func _line(v: float, rows: bool) -> float:
	var d := minf(v - EDGE, MapGen.SIZE - EDGE - v)
	return minf(d, minf(absf(v - MapGen.Z), absf(v - 2.0 * MapGen.Z)) - G) if rows else d

## The height of the courts at y: 0 in the row of the keep, a step down behind every gorge.
static func level(y: float) -> float:
	var h := 0.0
	for k in [1.0, 2.0]:
		h -= STEP * clampf((y - (k * MapGen.Z - G)) / (2.0 * G), 0.0, 1.0)
	return h

## A line between two rows: a gorge that blocks feet, a roofed bridge in every opening.
static func gorge(g: MapGen, line: float, a0: float, a1: float, gaps: Array) -> void:
	var from := a0
	var runs: Array = []
	for q in gaps:
		runs.append([from, q[0]])
		from = q[1]
	runs.append([from, a1])
	for r in runs:
		if r[1] - r[0] >= 20.0:
			g.boxes.append([r[0], line - G, r[1], line + G, 60.0, 1])
	for q in gaps:
		var c: float = (q[0] + q[1]) * 0.5
		g._add(g.st["frame"], c, line)
		var hw := MapGen.DOOR * 0.5 + 40.0
		g.laid.append([c - hw, line - G - 70.0, c + hw, line + G + 70.0])

## Once the ways stand: where the rock broke away, then parapets, cliffs and needles of rock along every edge.
static func edges(g: MapGen) -> void:
	var Z := MapGen.Z
	var S := MapGen.SIZE
	for i in 2:
		for j in 2:
			MapIsles._bite(g, i * S, j * S, 560.0 + g._range(-40.0, 80.0), 300.0)
	for k in 26:
		var side := int(g._rand() * 8.0)
		var r := g._range(130.0, 260.0)
		var p := g._range(500.0, S - 500.0)
		match side:
			0: MapIsles._bite(g, EDGE - 40.0, p, r, 110.0)
			1: MapIsles._bite(g, S - EDGE + 40.0, p, r, 110.0)
			2: MapIsles._bite(g, p, EDGE - 40.0, r, 110.0)
			3: MapIsles._bite(g, p, S - EDGE + 40.0, r, 110.0)
			_: MapIsles._bite(g, p, Z * (1.0 + side % 2) + (G - 30.0) * (1.0 if side > 5 else -1.0), r, 110.0)
	_edge(g, false, EDGE, 180.0)
	_edge(g, false, S - EDGE, 0.0)
	_edge(g, true, EDGE, 270.0)
	_edge(g, true, S - EDGE, 90.0)
	for k in [1.0, 2.0]:
		_edge(g, false, k * Z - G, 0.0)
		_edge(g, false, k * Z + G, 180.0)
	for c in g.bays:                               # stones and grass where a parapet went down with the rock
		var n := maxi(3, U.gm_round(TAU * c[2] / 230.0))
		for i in n:
			var a := TAU * i / n + g._range(-0.1, 0.1)
			var x: float = c[0] + cos(a) * (c[2] + 22.0)
			var y: float = c[1] + sin(a) * (c[2] + 22.0)
			if _ground(g, x, y):
				g._add("gratkante_c", x, y, rad_to_deg(atan2(-cos(a), -sin(a))) + 180.0, g._range(0.8, 1.1))
	_needles(g)

## Whether a piece on the edge stands on rock there: no bite, no bridge, not the court of the boss.
static func _ground(g: MapGen, x: float, y: float) -> bool:
	if MapIsles._block_dist(g, x, y) < 40.0 or x < 60.0 or y < 60.0 or x > MapGen.SIZE - 60.0 or y > MapGen.SIZE - 60.0:
		return false
	if minf(_line(x, false), _line(y, true)) < 4.0:
		return false
	for c in g.bays:
		if U.pdist(x, y, c[0], c[1]) < float(c[2]) + 14.0:
			return false
	for q in g.laid:
		if x > q[0] - 60.0 and x < q[2] + 60.0 and y > q[1] - 10.0 and y < q[3] + 10.0:
			return false
	return true

## One edge of the courts (turn: the way its outer side looks, 0 south, 90 east, 180 north, 270 west).
static func _edge(g: MapGen, vert: bool, at: float, turn: float) -> void:
	var out := Vector2(sin(deg_to_rad(turn)), cos(deg_to_rad(turn)))
	var n := int((MapGen.SIZE - 2.0 * EDGE) / PIECE)
	var whole := true
	for i in n:
		var p := EDGE + (i + 0.5) * PIECE + 40.0
		var x := (at if vert else p) - out.x * 26.0
		var y := (p if vert else at) - out.y * 26.0
		if g._rand() < 0.28:
			whole = not whole
		var ok := true
		for u in [-90.0, 0.0, 90.0]:
			ok = ok and _ground(g, x + (0.0 if vert else u), y + (u if vert else 0.0))
		if ok:
			var w := g._rand()
			g._add("gratkante_a" if whole and w < 0.8 else ("gratkante_b" if w < 0.6 else "gratkante_c"), x, y, turn)
	if turn == 180.0:                              # a face to the north is never seen
		return
	var step := 400.0
	var p := EDGE + 200.0
	while p < MapGen.SIZE - EDGE - 100.0:
		var x := (at if vert else p) + out.x * 6.0
		var y := (p if vert else at) + out.y * 6.0
		var free := land(g, x - out.x * 60.0, y - out.y * 60.0) > 10.0 and MapIsles._block_dist(g, x, y) > 80.0
		for q in g.laid:
			if x > q[0] - 190.0 and x < q[2] + 190.0 and y > q[1] - 60.0 and y < q[3] + 60.0:
				free = false
		if free:
			g._add("klippe", x, y, turn + g._range(-5.0, 5.0), g._range(0.7, 0.95), MapGen.DEEP - level(y - out.y * 300.0) + g._range(20.0, 90.0))
		p += step * g._range(0.8, 1.35)

## Needles of rock that rise out of the clouds, one with a tower where a light still burns.
static func _needles(g: MapGen) -> void:
	var S := MapGen.SIZE
	var made: Array = []
	var t := 0
	while made.size() < 26 and t < 400:
		t += 1
		var gorge_line := g._rand() < 0.25
		var x := g._range(-900.0, S + 900.0)
		var y := g._range(-900.0, S + 500.0)
		if gorge_line:
			y = MapGen.Z * (1.0 if g._rand() < 0.5 else 2.0)
		var d := land(g, x, y)
		if d > (-150.0 if gorge_line else -330.0):
			continue
		var ok := true
		for m in made:
			ok = ok and U.pdist(x, y, m[0], m[1]) > 520.0
		for q in g.laid:
			ok = ok and (y < q[1] - 200.0 or y > q[3] + 200.0 or x < q[0] - 220.0 or x > q[2] + 220.0)
		if not ok:
			continue
		var kind := "nadelturm" if not gorge_line and made.size() % 5 == 2 else ("felsnadel_a" if g._rand() < 0.5 else "felsnadel_b")
		var k := g._range(0.42, 0.55) if gorge_line else g._range(0.85, 1.25)
		g._add(kind, x, y, g._range(-25.0, 25.0), k, MapGen.DEEP - level(y) + 624.0 * k + g._range(20.0, 210.0))
		made.append([x, y])

static func _solid(g: MapGen, x: float, y: float, r: float, h: float) -> void:
	g._circle(x, y, r, h)
	g.solids.append([x, y, r + 30.0])

## The rose window of the fallen chapel with its light on the floor, the empty throne, the beacon of the pass.
static func landmarks(g: MapGen, pool: Array) -> void:
	var todo := ["rose", "throne", "beacon"]
	for z in pool:
		if todo.is_empty():
			return
		var s := g._site(z, 270.0, 780.0, 300.0)
		if s.is_empty():
			continue
		var x: float = s[0]
		var y: float = s[1]
		var what: String = todo.pop_front()
		match what:
			"rose":
				g._add("rosenfenster", x, y - 90.0)
				for u in [-190.0, -115.0, -40.0, 40.0, 115.0, 190.0]:
					_solid(g, x + u, y - 90.0, 50.0, 220.0)
				g._add("rosenlicht", x + 30.0, y + 160.0)
			"throne":
				g._add("koenigsthron", x, y)
				_solid(g, x, y - 20.0, 150.0, 180.0)
				for u in [-1.0, 1.0]:
					_solid(g, x + u * 150.0, y + 60.0, 70.0, 60.0)
			"beacon":
				g._add("leuchtfeuer", x, y)
				_solid(g, x, y, 160.0, 220.0)
		g.clear.append([x, y, 330.0])
		g.vistas.append([x, y, 560.0])
		g.wonders.append([what, x, y])

## The height of the ground: what one walks on in h, the drawn ground in bed.
static func relief(g: MapGen, h: PackedFloat32Array, bed: PackedFloat32Array) -> Array:
	const N := MapRelief.N
	const CELL := MapRelief.CELL
	const O := MapRelief.ORIGIN
	var ax := PackedFloat32Array()
	for i in N:
		ax.append(_line(O + i * CELL, false))
	var d := PackedFloat32Array()
	d.resize(N * N)
	for j in N:
		var ay := _line(O + j * CELL, true)
		for i in N:
			d[j * N + i] = minf(ax[i], ay)
	for e in g.bays:
		d = MapIsles._stamp(d, e, false)
	for j in N:
		var y := O + j * CELL
		var up := level(y)
		for i in N:
			var k := j * N + i
			var x := O + i * CELL
			var v := d[k]
			if y < g.block[3] + 100.0 and x > g.block[0] - 100.0 and x < g.block[2] + 100.0:
				v = maxf(v, LAND - MapIsles._block_dist(g, x, y))
			h[k] = up
			if v < 0.0:
				var broken := 0.5 + 0.5 * sin(x * 0.031 + 2.0 * sin(y * 0.019)) * cos(y * 0.027)
				bed[k] = up - DROP * (0.62 * smoothstep(0.0, 74.0 + 50.0 * broken, -v) + 0.38 * smoothstep(60.0, 420.0, -v))
			else:
				bed[k] = up
	return [h, bed]
