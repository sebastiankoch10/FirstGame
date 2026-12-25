class_name MapGlass
extends RefCounted
## The desert of glass on a generated map (MapGen STYLE "glaswueste", 24.12.2026). It shares the zones, the maze, the
## events and the places with every other world; its own are
## - the lines between the zones: breakers of glass one behind another where the line runs north and south, a low surf
##   one looks over where it runs east and west, rows of spikes between them (wall);
## - the rim: giant breakers in the north and at the sides, dunes in the south (rim);
## - a subject for every zone (THEMES): dunes at the start, the great lightning tree in the middle, round them the
##   frozen sea, the forest of the lightning, the field of ember, ruins and the old lightning rods in a drawn order;
## - holes with molten glass, where there is no ground (pits: [x, y, radius]).
## All draws come from the generator (g), in one order, so a seed always gives the same map.

const HOLES := {"glutsee": 187.0, "glutloch": 101.0, "glutloch_klein": 60.0}     # piece -> radius of its hole in units
const HOLE_EDGE := 1.14            # feet stop at the crust round it
const WAVE_LEN := 288.0
## A breaker in the open: piece -> [half its width, half its depth, how far its middle lies behind its lip]
const WAVES := {"welle_3": [100.0, 46.0, 24.0], "welle_1": [128.0, 138.0, 12.0], "welle_2": [146.0, 138.0, 14.0]}
## What a zone holds. holes: [piece, count]; waves: breakers in rows; fields: [count, pieces] that stand close together (a
## thicket of spikes, a bed of crystals, what fell of a house); marks: pieces that always stand in it; the rest as in MapGen.STYLE, which gives what is missing.
const THEMES := {
	"duenen": {"fields": [3, [["stachel_2", 1, .7, 1.1], ["stachel_3", 2, .8, 1.2], ["saeule_stumpf", 1, .9, 1.1], ["scholle_1", 1, .8, 1.1]]],
		"solids": [["duene_glas", 2.6, .8, 1.1], ["stachel_2", 1.2, .8, 1.1], ["ruine_mauer_1", 1, .9, 1.1], ["ruine_mauer_2", 1, .9, 1.1], ["saeule_stumpf", 1.2, .9, 1.1],
			["saeule_dunkel", .5, .9, 1], ["ruine_bogen", .4, .9, 1], ["blitzfaenger_liegend", .5, .9, 1.1], ["scholle_1", .8, .8, 1.1]], "solid_n": 24, "tree_n": 0,
		"plants": [["splitter_1", 1, .8, 1.3], ["splitter_2", 1, .8, 1.3]], "plant_n": 14, "decals": [["sandwehe", 1, 1.0, 1.9]], "decal_n": 16,
		"patches": [[0, 11, 520, 900, 1.0]], "holes": [["glutloch_klein", 1]], "waves": 0},
	"meer": {"fields": [5, [["stachel_3", 2, .8, 1.2], ["scholle_1", 1.5, .8, 1.2], ["scholle_2", 1.5, .8, 1.2], ["kristalle_1", .6, .8, 1.1]]],
		"solids": [["scholle_1", 2, .8, 1.2], ["scholle_2", 2, .8, 1.2], ["stachel_3", 1.4, .8, 1.1], ["kristalle_1", 1, .8, 1.2], ["stachel_2", .6, .7, 1]], "solid_n": 16, "tree_n": 0,
		"holes": [["glutloch_klein", 2]], "waves": 22},
	"wald": {"fields": [4, [["kristalle_1", 2, .8, 1.3], ["kristalle_2", 2, .8, 1.2], ["stachel_3", 1.5, .8, 1.1]]],
		"solids": [["kristalle_1", 2, .8, 1.3], ["kristalle_2", 1.6, .8, 1.1], ["stachel_3", 1, .8, 1.1]], "solid_n": 15, "tree_n": 30,
		"decals": [["einschlag", 1, .7, 1.2]], "decal_n": 5, "holes": [["glutloch_klein", 1]], "waves": 0},
	"glut": {"fields": [6, [["stachel_3", 2, .8, 1.2], ["stachel_2", 1, .7, 1.0], ["scholle_1", 1.5, .8, 1.2], ["scholle_2", 1.5, .8, 1.2]]],
		"solids": [["stachel_3", 3, .8, 1.2], ["stachel_2", 1.4, .7, 1], ["scholle_1", 2, .8, 1.2], ["scholle_2", 2, .8, 1.2], ["glutschale", .5, 1, 1]], "solid_n": 22, "tree_n": 0,
		"patches": [[2, 7, 200, 420, .6], [1, 1, 260, 380, 1.0]], "holes": [["glutsee", 1], ["glutloch", 3], ["glutloch_klein", 3]], "waves": 1},
	"ruinen": {"marks": [["turm_geschmolzen", 1, .95, 1.05], ["ruine_bogen", 1, .9, 1]], "fields": [5, [["saeule_stumpf", 2, .9, 1.1], ["saeule_dunkel", 1.4, .9, 1.05], ["scholle_2", 1, .8, 1.1], ["stachel_3", 1, .8, 1.0]]],
		"solids": [["turm_geschmolzen", .7, .9, 1.05], ["ruine_mauer_1", 3, .9, 1.1], ["ruine_mauer_2", 3, .9, 1.1], ["saeule_dunkel", 3, .9, 1.05], ["saeule_stumpf", 2.4, .9, 1.1],
			["ruine_bogen", 1.3, .9, 1], ["glutschale", 1, 1, 1], ["stachel_3", .8, .8, 1]], "solid_n": 30, "tree_n": 2, "holes": [["glutloch_klein", 1]], "waves": 2},
	"faenger": {"marks": [["blitzfaenger", 1, 1, 1.05], ["blitzfaenger", 1, .9, 1]], "fields": [5, [["stachel_1", 1.4, .75, 1.1], ["stachel_2", 2, .8, 1.15], ["stachel_3", 2, .8, 1.2], ["blitzfaenger_liegend", .5, .9, 1.1]]],
		"solids": [["blitzfaenger", 2.6, .9, 1.05], ["blitzfaenger_liegend", 1, .9, 1.1], ["stachel_1", 3, .75, 1.1], ["stachel_2", 3, .8, 1.15], ["kristalle_2", 1, .8, 1.1], ["ruine_mauer_2", .6, .9, 1]],
		"solid_n": 26, "tree_n": 3, "decals": [["einschlag", 1, .8, 1.3]], "decal_n": 8, "holes": [["glutloch", 1]], "waves": 1},
	"riese": {"fields": [4, [["kristalle_1", 2, .8, 1.3], ["kristalle_2", 1.6, .8, 1.1], ["stachel_3", 1.5, .8, 1.1]]],
		"solids": [["kristalle_1", 2, .8, 1.3], ["kristalle_2", 1.4, .8, 1.1], ["scholle_2", 1, .8, 1.1], ["stachel_3", 1, .8, 1.1]], "solid_n": 15, "tree_n": 10,
		"holes": [["glutloch_klein", 1]], "waves": 0},
}

## The great tree every lightning of the storm looks for stands in the middle of the map, over a burnt star.
static func landmark(g: MapGen) -> void:
	var h: Array = g.hubs[4]
	g._add("grosser_blitzbaum_stamm", h[0], h[1])
	g._add("grosser_blitzbaum_krone", h[0], h[1], 0.0, 1.0, -172.8)
	g._circle(h[0], h[1], 96.0, 400.0)
	g.clear.append([h[0], h[1], 340.0])
	g.paint.append([1, h[0], h[1], 620.0, 1.0])
	g.vistas.append([h[0], h[1], 560.0])

## The subject of every zone, and its holes and breakers, before the clutter takes the ground.
static func zones(g: MapGen, bz: int, sz: int) -> void:
	var left := ["meer", "wald", "glut", "ruinen", "faenger", "meer"]
	for k in range(left.size() - 1, 0, -1):
		var j := int(floorf(g._rand() * (k + 1)))
		var t: String = left[k]
		left[k] = left[j]
		left[j] = t
	g.themes.resize(9)
	for z in 9:
		if z == bz:
			g.themes[z] = g.st
			continue
		var name: String = "duenen" if z == sz else ("riese" if z == 4 else left.pop_back())
		var T: Dictionary = g.st.duplicate()
		T.merge(THEMES[name], true)
		T["theme"] = name
		if z > 5 and z != sz:                  # the desert begins in the south: sand drifts into the southern zones
			T["sand"] = true
		g.themes[z] = T
	for z in 9:
		if z != bz:
			_holes(g, z)
			_marks(g, z)
			_waves(g, z)
			_fields(g, z)
			_sand(g, z)

static func _holes(g: MapGen, z: int) -> void:
	var x0 := (z % 3) * MapGen.Z
	var y0 := (z / 3) * MapGen.Z
	for e in g.themes[z]["holes"]:
		var r: float = HOLES[e[0]]
		var out := r * HOLE_EDGE
		for k in int(e[1]):
			for t in 160:
				var m := MapGen.RIM + r + 40.0
				var x := x0 + g._range(m, MapGen.Z - m)
				var y := y0 + g._range(m, MapGen.Z - m)
				if not g._spot_ok(x, y, r + 46.0) or MapGen.near_wall(x, y, r + 190.0) or not g._solid_ok(x, y, r + 50.0) or not g._keeps_ways([[x, y, out]]):
					continue
				g._add(e[0], x, y, g._range(0.0, 360.0))
				g._circle(x, y, out, 30.0)
				g.solids.append([x, y, r * 1.5])
				g.pits.append([x, y, r + 5.0])
				g.paint.append([2, x, y, r * 3.0 + 40.0, 1.0])
				break

## Breakers in the open stand in rows like a sea that froze: all of a zone roll the same way.
static func _waves(g: MapGen, z: int) -> void:
	var n := int(g.themes[z]["waves"])
	if n <= 0:
		return
	var x0 := (z % 3) * MapGen.Z
	var y0 := (z / 3) * MapGen.Z
	var way := 1.0 if g._rand() < 0.5 else -1.0
	var done := 0
	for t in n * 30:
		if done >= n:
			return
		var name: String = "welle_3" if g._rand() < 0.72 else ("welle_1" if g._rand() < 0.5 else "welle_2")
		var W: Array = WAVES[name]
		# the rows run across the way the waves roll: every second one stands half a step further on
		var row := floorf(g._rand() * 6.0)
		var x := x0 + 440.0 + row * 285.0 + g._range(-40.0, 40.0)
		var y := y0 + 260.0 + g._range(0.0, MapGen.Z - 520.0)
		var r := maxf(W[0], W[1])
		if not g._spot_ok(x, y, r + 16.0) or MapGen.near_wall(x, y, r + 270.0) or not g._solid_ok(x, y, r + 20.0):
			continue
		var bx: float = x - way * float(W[2])
		if not g._keeps_ways([[bx - W[0], y - W[1], bx + W[0], y + W[1]]]):
			continue
		g._add(name, x, y, (90.0 if way > 0.0 else 270.0) + g._range(-8.0, 8.0), way, 0.0, 1.0, g._range(0.9, 1.1))
		g.boxes.append([bx - W[0], y - W[1], bx + W[0], y + W[1], 110.0, 0])
		g.solids.append([x, y, r + 24.0])
		done += 1

## What a zone is known by (the molten tower of the ruins) always stands, well inside it.
const VISTA_MARKS := ["turm_geschmolzen", "blitzfaenger"]

static func _marks(g: MapGen, z: int) -> void:
	var x0 := (z % 3) * MapGen.Z
	var y0 := (z / 3) * MapGen.Z
	var gap := float(g.st.get("wall_gap", 140.0))
	var seen := {}
	for e in g.themes[z].get("marks", []):
		var r := maxf(maxf(24.0, g._solid_r(e[0]) * float(e[3])), float(g._size(e[0])[0]) * float(e[3]) * 0.46)
		for t in 80:
			var x := x0 + g._range(420.0, MapGen.Z - 420.0)
			var y := y0 + g._range(420.0, MapGen.Z - 420.0)
			if g._spot_ok(x, y, r + 20.0) and not MapGen.near_wall(x, y, gap) and g._solid_ok(x, y, r) and g._piece(e, x, y, true):
				if e[0] in VISTA_MARKS and not seen.has(e[0]):       # a landmark: the camera stands back at it (Vista)
					seen[e[0]] = true
					g.vistas.append([x, y, 480.0])
					g.wonders.append([e[0], x, y])
				break

static func _fields(g: MapGen, z: int) -> void:
	var F: Array = g.themes[z].get("fields", [])
	if F.is_empty():
		return
	var x0 := (z % 3) * MapGen.Z
	var y0 := (z / 3) * MapGen.Z
	var gap := float(g.st.get("wall_gap", 140.0))
	for k in int(F[0]):
		var cx := x0 + g._range(300.0, MapGen.Z - 300.0)
		var cy := y0 + g._range(300.0, MapGen.Z - 300.0)
		var n := 7 + int(floorf(g._rand() * 6.0))
		for i in n:
			var e := g._wpick(F[1])
			var r := maxf(24.0, g._solid_r(e[0]) * float(e[3]))
			var x := cx + g._range(-280.0, 280.0)
			var y := cy + g._range(-210.0, 210.0)
			if g._spot_ok(x, y, r + 20.0) and not MapGen.near_wall(x, y, gap) and g._solid_ok(x, y, r):
				g._piece(e, x, y, true)

static func _sand(g: MapGen, z: int) -> void:
	if not g.themes[z].get("sand", false):
		return
	for k in 9:
		g.paint.append([0, (z % 3) * MapGen.Z + g._range(0.0, MapGen.Z), 2.0 * MapGen.Z + MapGen.Z * g._range(0.62, 1.0), g._range(380.0, 700.0), 1.0])

## A run of a line between two zones. low: it runs east and west and one looks over it.
static func wall(g: MapGen, vert: bool, line: float, a: float, b: float, low: bool) -> void:
	var n := maxi(1, U.gm_round((b - a) / WAVE_LEN))
	var len := (b - a) / n
	var way := 1.0 if g._rand() < 0.5 else -1.0
	for i in n:
		var p := a + (i + 0.5) * len
		if g._rand() < 0.15:
			way = -way
		var pick := g._rand()
		var k := len / WAVE_LEN
		if low:
			if pick < 0.26:                    # two short rows of spikes instead of a surf
				for s in [-0.25, 0.25]:
					g._add("stachelreihe_flach", p + s * len, line, 0.0, k * 0.75, 0.0, 1.0, 1.0)
			else:
				g._add("welle_flach_1" if pick < 0.64 else "welle_flach_2", p, line, 0.0, k * way, 0.0, 1.0, 1.0)
		elif pick < 0.24:
			for s in [-0.25, 0.25]:
				g._add("stachelreihe_hoch", line, p + s * len, 90.0, k * 0.75, 0.0, 1.6, g._range(0.85, 1.1))
		else:
			g._add("welle_1" if pick < 0.66 else "welle_2", line, p, 90.0 if way > 0.0 else 270.0, k * way, 0.0, 1.0, g._range(0.9, 1.08))

## The rim: two rows of giant breakers in the north, one at each side that rolls toward the level, dunes in the south.
static func rim(g: MapGen, vert: bool, line: float, a: float, b: float) -> void:
	if vert:
		var way := 1.0 if line < MapGen.SIZE * 0.5 else -1.0
		var y := 330.0
		while y < MapGen.SIZE - 260.0:
			var s := g._range(0.62, 0.86) * clampf(1.35 - y / MapGen.SIZE * 0.85, 0.5, 1.0)     # they run out toward the sand
			g._add("welle_gross", line - way * (150.0 + 60.0 * s), y, (90.0 if way > 0.0 else 270.0) + g._range(-7.0, 7.0), way, 0.0, s, s)
			y += g._range(230.0, 320.0)
		return
	if line > MapGen.SIZE * 0.5:                   # the south lies between her and the camera: low
		var x := a + 90.0
		while x < b - 60.0:
			var kind := g._rand()
			if kind < 0.2:
				g._add("stachelreihe_flach", x, line + g._range(-10.0, 20.0), g._range(-12.0, 12.0))
			else:
				g._add("duene_1", x, line + g._range(-10.0, 24.0), g._range(-14.0, 14.0), 1.2, 0.0, 1.0, 1.3)
			x += g._range(230.0, 330.0)
		return
	for row in [[70.0, 0.58, 0.8, 300.0], [-190.0, 0.95, 1.25, 430.0]]:       # line, scale from, to, step
		var x := a + g._range(60.0, 160.0)
		while x < b - 100.0:
			var s := g._range(row[1], row[2])
			var way := 1.0 if g._rand() < 0.5 else -1.0
			g._add("welle_gross", x, float(row[0]) + g._range(-16.0, 16.0), (90.0 if way > 0.0 else 270.0) + g._range(-8.0, 8.0), way * 0.8, 0.0, s, s)
			x += float(row[3]) * g._range(0.85, 1.2)
