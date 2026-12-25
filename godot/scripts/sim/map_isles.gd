class_name MapIsles
extends RefCounted
## The generated map of the sunken temple (Weltregel WR1 to WR5, 25.12.2026): a ring of islands round a lagoon. The zone
## in the middle is water, the eight round it are linked to a ring by stone causeways, so two ways lead to the hall.
## The islands rise out of ankle-deep water to dry backs; between them the ground falls away and the drowned city lies
## on it (MapRelief "isles"). Feet are blocked by boxes along the zone lines and circles at corners and bays.

const W := 250.0                   # half the width of a channel between two islands
const SEA := 186.0                 # the sea begins this far inside the edge of the map
const LAND := 60.0                 # the boss block has this much flat ground round it
const TOP := 34.0                  # the back of an island and the deck of a causeway lie this high (0.7 m, the water 0.2 m)
const BEACH := 230.0               # from the edge of the deep water to the full height
const DEPTH := 195.0               # a channel is this deep, the lagoon and the sea DEEPER more
const DEEPER := 175.0
const RING := [0, 1, 2, 5, 8, 7, 6, 3]
const LAGOON := 4                  # the zone that is water

static func links(g: MapGen) -> void:
	for i in RING.size():
		var a: int = RING[i]
		var b: int = RING[(i + 1) % RING.size()]
		g._link(mini(a, b), maxi(a, b))

## Signed distance to the edge of the deep water: above 0 land. The islets of the lagoon and the channels count as land.
static func shore(g: MapGen, x: float, y: float) -> float:
	var d := minf(_axis(x), _axis(y))
	d = minf(d, _lagoon(x, y))
	for c in g.bays:
		d = minf(d, U.pdist(x, y, c[0], c[1]) - float(c[2]))
	for c in g.isles:
		d = maxf(d, float(c[2]) - U.pdist(x, y, c[0], c[1]))
	return maxf(d, LAND - _block_dist(g, x, y))

static func _axis(v: float) -> float:
	return minf(minf(v - SEA, MapGen.SIZE - SEA - v), minf(absf(v - MapGen.Z), absf(v - 2.0 * MapGen.Z)) - W)

static func _lagoon(x: float, y: float) -> float:
	var m := MapGen.SIZE * 0.5
	var h := MapGen.Z * 0.5 + W
	var ax := absf(x - m) - h
	var ay := absf(y - m) - h
	return Vector2(maxf(ax, 0.0), maxf(ay, 0.0)).length() + minf(maxf(ax, ay), 0.0)

static func _block_dist(g: MapGen, x: float, y: float) -> float:
	var bx := maxf(maxf(g.block[0] - x, x - g.block[2]), 0.0)
	var by := maxf(maxf(g.block[1] - y, y - g.block[3]), 0.0)
	return sqrt(bx * bx + by * by)

## How deep the ground lies under 0 at a distance d (below 0) from the shore.
static func fall(d: float) -> float:
	return DEPTH * smoothstep(0.0, 170.0, -d) + DEEPER * smoothstep(220.0, 760.0, -d)

## A line between two zones: a channel that blocks feet, a causeway in every opening.
static func channel(g: MapGen, vert: bool, line: float, a0: float, a1: float, gaps: Array) -> void:
	var from := a0
	var runs: Array = []
	for q in gaps:
		runs.append([from, q[0]])
		from = q[1]
	runs.append([from, a1])
	for r in runs:
		if r[1] - r[0] < 20.0:
			continue
		var b := [line - W, r[0], line + W, r[1]] if vert else [r[0], line - W, r[1], line + W]
		if b[0] < g.block[2] and b[2] > g.block[0] and b[1] < g.block[3] and b[3] > g.block[1]:      # the court of the boss stays whole
			if vert:
				if line > g.block[0]:
					b[0] = maxf(b[0], minf(g.block[2], line - 70.0))
				else:
					b[2] = minf(b[2], maxf(g.block[0], line + 70.0))
			else:
				b[1] = maxf(b[1], minf(g.block[3], line - 70.0))
		g.boxes.append([b[0], b[1], b[2], b[3], 60.0, 1])
	for q in gaps:
		var c: float = (q[0] + q[1]) * 0.5
		g._add(g.st["frame"], line if vert else c, c if vert else line, 90.0 if vert else 0.0)
		var hw := MapGen.DOOR * 0.5 + 40.0
		g.laid.append([line - W - 40.0, c - hw, line + W + 40.0, c + hw] if vert else [c - hw, line - W - 40.0, c + hw, line + W + 40.0])

## Once the ways stand: the lagoon, round corners, bays, islets, and what lies drowned between them.
static func shores(g: MapGen) -> void:
	var Z := MapGen.Z
	g.boxes.append([Z, Z, 2.0 * Z, 2.0 * Z, 60.0, 1])
	for i in 4:
		for j in 4:
			var edge := i in [0, 3] or j in [0, 3]
			var r := 470.0 if i in [0, 3] and j in [0, 3] else (520.0 if edge else 610.0)
			_bite(g, i * Z, j * Z, r + g._range(-40.0, 60.0), 300.0)
	for z: int in RING:
		var x0: float = (z % 3) * Z
		var y0: float = (z / 3) * Z
		for k in 7:
			var side := int(g._rand() * 4.0)
			var p := g._range(420.0, Z - 420.0)
			var at := W - 30.0
			var r := g._range(130.0, 250.0)
			match side:
				0: _bite(g, x0 + (at if z % 3 > 0 else SEA), y0 + p, r, 110.0)
				1: _bite(g, x0 + Z - (at if z % 3 < 2 else SEA), y0 + p, r, 110.0)
				2: _bite(g, x0 + p, y0 + (at if z / 3 > 0 else SEA), r, 110.0)
				3: _bite(g, x0 + p, y0 + Z - (at if z / 3 < 2 else SEA), r, 110.0)
	_lagoon_works(g)
	_drowned(g)

## Water that eats into an island; it shrinks until ways, openings, the start and the court of the boss are free of it.
static func _bite(g: MapGen, x: float, y: float, r: float, least: float) -> void:
	while r >= least:
		var ok := _block_dist(g, x, y) > r + 70.0
		if ok:
			for c in g.clear:
				if U.pdist(x, y, c[0], c[1]) < float(c[2]) + r + 10.0:
					ok = false
					break
		if ok and g.pdist(x, y) > r + 150.0:
			g.bays.append([x, y, r])
			g.circles.append([x, y, r, 60.0])
			return
		r -= 40.0

## The lagoon: the great temple that sank in its middle, the hand of stone with the light, islets with trees.
static func _lagoon_works(g: MapGen) -> void:
	var m := MapGen.SIZE * 0.5
	var hall := [m + g._range(-160.0, 160.0), m + g._range(-60.0, 120.0)]
	g._add("grosstempel", hall[0], hall[1], g._range(-14.0, 14.0), 1.0, MapGen.DEEP + DEPTH + DEEPER)
	var s := -1.0 if g._rand() < 0.5 else 1.0
	var hand := [m + s * g._range(760.0, 860.0), m + g._range(380.0, 560.0)]
	g._add("steinhand", hand[0], hand[1], g._range(-20.0, 20.0), 1.0, MapGen.DEEP + DEPTH + DEEPER * 0.8)
	g.wonders.append(["hall", hall[0], hall[1]])
	g.wonders.append(["hand", hand[0], hand[1]])
	g.vistas.append([m, m, 1780.0])
	var n := 0
	var t := 0
	while n < 5 and t < 60:
		t += 1
		var x := m + g._range(-1150.0, 1150.0)
		var y := m + g._range(-1150.0, 1150.0)
		var r := g._range(110.0, 190.0)
		if U.pdist(x, y, hall[0], hall[1]) < 640.0 + r or U.pdist(x, y, hand[0], hand[1]) < 330.0 + r or not _open(g, x, y, r + 130.0):
			continue
		_islet(g, x, y, r)
		n += 1

static func _islet(g: MapGen, x: float, y: float, r: float) -> void:
	g.isles.append([x, y, r])
	g._add("korallenbaum_a" if g._rand() < 0.5 else "korallenbaum_b", x, y, g._range(0.0, 360.0), g._range(0.8, 1.1))
	g._add("schilfgruppe", x + r * 0.5, y + r * 0.45, g._range(0.0, 360.0), g._range(0.8, 1.1))
	g._add("fels_gross", x - r * 0.55, y + r * 0.35, g._range(0.0, 360.0), g._range(0.5, 0.8))

## Is there nothing but deep water within r?
static func _open(g: MapGen, x: float, y: float, r: float) -> bool:
	for i in 8:
		var a := TAU * i / 8.0
		if shore(g, x + cos(a) * r, y + sin(a) * r) > -40.0:
			return false
	return shore(g, x, y) < -40.0

## The drowned city: houses, colonnades and statues on the ground of the channels, the lagoon and the sea; leaves of
## water lilies on the surface; here and there an islet.
static func _drowned(g: MapGen) -> void:
	const CELL := 330.0
	var from := -620.0
	var n := int((MapGen.SIZE + 1240.0) / CELL)
	for j in n:
		for i in n:
			var x := from + (i + 0.5) * CELL + g._range(-90.0, 90.0)
			var y := from + (j + 0.5) * CELL + g._range(-90.0, 90.0)
			var w := g._rand()
			var turn := floorf(g._rand() * 4.0) * 90.0 + g._range(-8.0, 8.0)
			var k := g._range(0.85, 1.1)
			var d := shore(g, x, y)
			if d > -60.0:
				continue
			if _taken(g, x, y, 230.0):
				continue
			var down := MapGen.DEEP + fall(d)
			if d < -150.0 and w < 0.42:
				g._add("haus_versunken_a" if w < 0.21 else "haus_versunken_b", x, y, turn, k, down)
			elif d < -130.0 and w < 0.58:
				g._add("saeulenreihe_versunken", x, y, turn, k, down)
			elif d < -130.0 and w < 0.66:
				g._add("laterne_versunken", x, y, turn, k, down)
			elif w < 0.80:
				g._add("seetang", x, y, turn, k, down)
			elif w < 0.93:
				g._add("seerosen", x, y, turn, k, MapGen.DEEP - 10.6)

static func _taken(g: MapGen, x: float, y: float, r: float) -> bool:
	for e in g.wonders:
		if U.pdist(x, y, e[1], e[2]) < (560.0 if e[0] == "hall" else 260.0) + r * 0.4:
			return true
	for d in g.doors:
		var along: float = absf(x - d[0]) if d[2] else absf(y - d[1])
		var side: float = absf(y - d[1]) if d[2] else absf(x - d[0])
		if along < W + 40.0 and side < MapGen.DOOR * 0.5 + r * 0.6:
			return true
	for c in g.isles:
		if U.pdist(x, y, c[0], c[1]) < float(c[2]) + r * 0.7:
			return true
	return false

## The round temple with the well of light, the old coral tree, the tower of the lamp: each on an island of its own.
static func landmarks(g: MapGen, pool: Array) -> void:
	var todo := ["round", "tree", "tower"]
	for z in pool:
		if todo.is_empty():
			return
		var s := g._site(z, 260.0, 780.0, 300.0)
		if s.is_empty():
			continue
		var x: float = s[0]
		var y: float = s[1]
		var what: String = todo.pop_front()
		match what:
			"round":
				g._add("rundtempel", x, y)
				for i in 8:                        # its columns
					var a := TAU * (i + 0.5) / 8.0
					_solid(g, x + cos(a) * 168.0, y + sin(a) * 168.0, 20.0)
				_solid(g, x, y, 44.0)
			"tree":
				g._add("korallenbaum_a", x, y, 30.0, 1.9)
				_solid(g, x, y, 62.0)
				for i in 6:
					var a := TAU * i / 6.0 + 0.4
					g._add("muschellaterne" if i % 3 == 0 else "schilfgruppe", x + cos(a) * 215.0, y + sin(a) * 200.0, 0.0 if i % 3 == 0 else g._range(0.0, 360.0))
					if i % 3 == 0:
						_solid(g, x + cos(a) * 215.0, y + sin(a) * 200.0, 18.0)
			"tower":
				g._add("lampenturm", x, y)
				_solid(g, x, y, 120.0)
		g.clear.append([x, y, 330.0])
		g.vistas.append([x, y, 540.0])
		g.wonders.append([what, x, y])

static func _solid(g: MapGen, x: float, y: float, r: float) -> void:
	g._circle(x, y, r, 200.0)
	g.solids.append([x, y, r + 30.0])

## Reeds, slabs that slid into the water and boats along the shores of the islands.
static func banks(g: MapGen) -> void:
	for z: int in RING:
		var x0: float = (z % 3) * MapGen.Z
		var y0: float = (z / 3) * MapGen.Z
		var left := 24
		for t in 220:
			if left == 0:
				break
			var x := x0 + g._range(0.0, MapGen.Z)
			var y := y0 + g._range(0.0, MapGen.Z)
			var d := shore(g, x, y)
			if d < -46.0 or d > 44.0 or _taken(g, x, y, 60.0) or g.pdist(x, y) < 190.0 or _block_dist(g, x, y) < 90.0:
				continue
			var w := g._rand()
			if w < 0.55:
				g._add("schilfgruppe", x, y, g._range(0.0, 360.0), g._range(0.7, 1.15), 0.0)
			elif w < 0.80:
				g._add("uferplatten", x, y, _down(g, x, y), g._range(0.8, 1.15), 0.0)
			elif w < 0.94:
				g._add("fels_gross", x, y, g._range(0.0, 360.0), g._range(0.35, 0.65), 0.0)
			elif d < 0.0:                         # it lies along the shore, clear of the sand and the reeds
				var turn := _down(g, x, y)
				var out := deg_to_rad(turn - 180.0)
				var bx := x + sin(out) * 150.0
				var by := y - cos(out) * 150.0
				if shore(g, bx, by) > -120.0 or _taken(g, bx, by, 130.0):
					continue
				g._add("boot", bx, by, turn + 90.0 + g._range(-15.0, 15.0), 1.0, MapGen.DEEP - 9.6)
			left -= 1

## Turf keeps to dry ground, shingle to the shore; paving lies under the squares of the ways.
static func trim(g: MapGen) -> void:
	var kept: Array = []
	for e in g.paint:
		var d := shore(g, e[1], e[2])
		if int(e[0]) == 1:
			e[3] = minf(e[3], (d - 40.0) * 1.15)
			if e[3] > 90.0:
				kept.append(e)
		elif d > -60.0 and d < 260.0:
			kept.append(e)
	g.paint = kept
	for z: int in RING:
		if g.hubs[z] != null:
			g.paint.append([0, g.hubs[z][0], g.hubs[z][1], 300.0, 1.6])
	for e in g.wonders:
		if e[0] in ["round", "tree", "tower"]:
			g.paint.append([0, e[1], e[2], 330.0, 1.7])

## The way the shore falls at a point as the turn of a piece whose front looks south.
static func _down(g: MapGen, x: float, y: float) -> float:
	var gx := shore(g, x + 30.0, y) - shore(g, x - 30.0, y)
	var gy := shore(g, x, y + 30.0) - shore(g, x, y - 30.0)
	return rad_to_deg(atan2(-gx, gy)) + 180.0

## The height of the ground (MapRelief "isles"): what one walks on in h, the drawn ground in bed.
static func relief(g: MapGen, h: PackedFloat32Array, bed: PackedFloat32Array) -> Array:
	const N := MapRelief.N
	const CELL := MapRelief.CELL
	const O := MapRelief.ORIGIN
	var ax := PackedFloat32Array()
	for i in N:
		ax.append(_axis(O + i * CELL))
	var d := PackedFloat32Array()
	d.resize(N * N)
	for j in N:
		var y := O + j * CELL
		var ay := ax[j]
		var mid := y > MapGen.Z - W and y < 2.0 * MapGen.Z + W
		for i in N:
			var v := minf(ax[i], ay)
			if mid:
				v = minf(v, _lagoon(O + i * CELL, y))
			d[j * N + i] = v
	for e in g.bays:
		d = _stamp(d, e, false)
	for e in g.isles:
		d = _stamp(d, e, true)
	for j in N:
		var y := O + j * CELL
		for i in N:
			var k := j * N + i
			var x := O + i * CELL
			var v := d[k]
			var free := 1.0
			if y < g.block[3] + 400.0 and x > g.block[0] - 400.0 and x < g.block[2] + 400.0:     # flat ground round the court of the boss
				var bd := _block_dist(g, x, y)
				v = maxf(v, LAND - bd)
				free = smoothstep(80.0, 340.0, bd)
			v += 15.0 * sin(x * 0.017 + 2.1 * sin(y * 0.0071)) * cos(y * 0.0147 + 1.3) * free
			if v >= 0.0:
				var up := smoothstep(0.0, BEACH, v)
				h[k] = up * (TOP + 7.0 * sin(x * 0.0083) * cos(y * 0.0091 + 0.6)) * free
				bed[k] = h[k]
			else:
				h[k] = 0.0
				bed[k] = -fall(v)
	for e in g.doors:                              # the causeways: deck and both ramps
		var vert: bool = e[2]
		for j in range(int((e[1] - 560.0 - O) / CELL), int((e[1] + 560.0 - O) / CELL) + 2):
			for i in range(int((e[0] - 560.0 - O) / CELL), int((e[0] + 560.0 - O) / CELL) + 2):
				var u := absf(O + i * CELL - e[0])
				var w := absf(O + j * CELL - e[1])
				var along := u if vert else w
				var side := w if vert else u
				var k := j * N + i
				var up := TOP * (1.0 - smoothstep(W + 10.0, W + 95.0, along)) * (1.0 - smoothstep(MapGen.DOOR * 0.5 + 30.0, MapGen.DOOR * 0.5 + 170.0, side))
				if up > h[k]:
					h[k] = up
					if bed[k] >= 0.0 and along > W - 20.0:
						bed[k] = up
	return [h, bed]

static func _stamp(d: PackedFloat32Array, e: Array, land: bool) -> PackedFloat32Array:
	const N := MapRelief.N
	const CELL := MapRelief.CELL
	const O := MapRelief.ORIGIN
	var r: float = e[2]
	var q := r + BEACH + 40.0
	for j in range(maxi(0, int((e[1] - q - O) / CELL)), mini(N, int((e[1] + q - O) / CELL) + 2)):
		var dy: float = O + j * CELL - e[1]
		for i in range(maxi(0, int((e[0] - q - O) / CELL)), mini(N, int((e[0] + q - O) / CELL) + 2)):
			var dx: float = O + i * CELL - e[0]
			var v := sqrt(dx * dx + dy * dy) - r
			var k := j * N + i
			d[k] = maxf(d[k], -v) if land else minf(d[k], v)
	return d
