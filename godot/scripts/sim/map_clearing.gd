class_name MapClearing
extends RefCounted
## The map of a Zwischenlevel (Interlude, user 26.12.2026): one round place and nothing else, much smaller than a level,
## made of the pieces of its world and with the plan of a generated map (MapGen, "map" and "gen"), so the game and the
## picture read it like any other. So far the forest: an island in a dark lake among old trees. The ground falls from
## its middle to the rim, so the shore is always the edge of the dry place: when the place shrinks (Unleashed), the
## lake rises over it (level). The heights are for the eye alone, the fight reckons on a flat plan (WR1).

const SIZE := 3072.0
const MID := Vector2(1536.0, 1536.0)
const FULL := 640.0               # how far the dry place reaches at the beginning
const WALL := 712.0               # here stands what no one gets past
const TOP := 240.0                # the flat top of the island
const FALL := 0.105               # how fast its back falls
const SHORE := 775.0              # the lake is deepest here, beyond it the ground rises again
const BANK := 905.0               # and the wood begins
const START := 470.0              # she comes over the trunk in the south

## h: what one walks on. The island, the lake round it and the wood beyond.
static func height(r: float, a: float) -> float:
	if r <= SHORE:
		return level(r)
	var deep := level(SHORE)
	var wood := 46.0 + 16.0 * sin(a * 3.0 + 0.6) + 11.0 * sin(a * 7.0)
	return lerpf(deep, wood, smoothstep(SHORE, BANK + 70.0, r))

## The height of the lake whose shore lies r from the middle.
static func level(r: float) -> float:
	var out := maxf(0.0, r - TOP)
	return -FALL * out * out / (out + 70.0)       # soft at the top, then straight down

static func build(world: String, base: WorldMap, seed_in: int) -> Dictionary:
	var g := MapGen.new()
	g.key = world
	g.seed_value = seed_in
	g.stage = 1
	g.info = base.data.get("kit", {})
	g.st = MapGen.STYLE[world]
	g.rng = maxi(1, (seed_in + 15487469) % 2147483646)
	for i in 3:
		g._rand()
	_moor(g)
	var h := PackedFloat32Array()
	h.resize(MapRelief.N * MapRelief.N)
	for j in MapRelief.N:
		for i in MapRelief.N:
			var v := Vector2(MapRelief.ORIGIN + i * MapRelief.CELL, MapRelief.ORIGIN + j * MapRelief.CELL) - MID
			h[j * MapRelief.N + i] = height(v.length(), v.angle())
	return _plan(g, base, h)

## The clearing in the moor.
static func _moor(g: MapGen) -> void:
	# what blocks her way: closely set circles in the lake, seen as the deep water between the stones
	var n := int(ceilf(TAU * WALL / 62.0))
	for i in n:
		var p := at(i * 360.0 / n, WALL)
		g._circle(p.x, p.y, 40.0, 0.0)
	# the stones of the seal round it and the lanterns of the trunk she came over
	for i in 10:
		var a := i * 36.0 + 18.0
		if i == 7:
			continue                                 # there lies the trunk
		var p := at(a, WALL - 14.0 + g._range(-8.0, 8.0))
		g._add("stehender_stein" if i % 3 != 1 else "saeule_bruch_mittel", p.x, p.y, a + 90.0 + g._range(-14.0, 14.0), g._range(1.7, 2.1))
	g._add("stammbruecke", MID.x, MID.y + 838.0, 0.0, 1.0, -34.0)
	# giant mushrooms on the far shore: they glow, and they beat with the ground (WorldChange.pulse)
	for a: float in [24.0, 62.0, 118.0, 156.0, 197.0, 343.0]:
		var p := at(a + g._range(-5.0, 5.0), 850.0 + g._range(0.0, 40.0))
		g._add("riesenpilz_a", p.x, p.y, g._range(0.0, 360.0), g._range(0.95, 1.35))
		for k in 2:
			var q := at(a + (9.0 if k == 0 else -8.0), 842.0 + g._range(-20.0, 40.0))
			g._add("riesenpilz_b" if k == 0 else "mondpilze", q.x, q.y, g._range(0.0, 360.0), g._range(0.8, 1.1))
	# the old tree in the north stands over the place, the fallen guardian beside it
	var N := at(90.0, 985.0)
	g._add("urbaum_stamm", N.x, N.y, 20.0, 2.6, 0.0, 2.6, 1.75)
	g._add("urbaum_krone", N.x, N.y, 20.0, 2.5, -111.0 * 1.75, 2.5, 1.6)
	for k in 5:
		var q := at(74.0 + k * 8.0, 850.0 + absf(k - 2.0) * 26.0)
		g._add("laternenpfeiler" if k % 2 == 1 else "mondblueten", q.x, q.y, g._range(0.0, 360.0), 1.2)
	var W := at(137.0, 905.0)
	g._add("waechter_gefallen", W.x, W.y, -30.0, 2.2)
	var E := at(43.0, 930.0)
	g._add("hohler_stamm", E.x, E.y, 38.0, 0.85)
	# the wood: thick and dark to the north, thin in the south, where the camera looks from
	var keep := [[N, 230.0], [W, 210.0], [E, 230.0], [Vector2(MID.x, MID.y + 900.0), 250.0]]
	for k in 260:
		var a := g._range(0.0, 360.0)
		var south := smoothstep(0.1, 0.8, U.ldy(1.0, a))
		var r := g._range(BANK + 45.0 + south * 175.0, 1500.0)
		var p := at(a, r)
		var free := g._rand() > south * 0.5
		for q in g.solids:
			if U.pdist(p.x, p.y, q[0], q[1]) < 128.0:
				free = false
				break
		for q in keep:
			if p.distance_to(q[0]) < float(q[1]):
				free = false
		if free:
			g._tree(p.x, p.y, g._range(1.05, 1.5))
	for k in 60:                                     # roots and ferns along the far shore
		var a := g._range(0.0, 360.0)
		if U.ldy(1.0, a) > 0.93:
			continue
		var p := at(a, g._range(832.0, 960.0))
		var e: Array = g._wpick(g.st["plants"])
		g._add(e[0], p.x, p.y, g._range(0.0, 360.0), g._range(e[2], e[3]) * 1.15)
	for k in 26:
		var p := at(k * 13.8 + g._range(-4.0, 4.0), g._range(800.0, 850.0))
		g._add("ufergras" if k % 3 != 0 else "bachfels", p.x, p.y, g._range(0.0, 360.0), g._range(0.7, 1.2))
	# the island itself is bare of anything that could hide a warning: only what lies flat, and flowers on its rim
	for k in 30:
		var p := at(g._range(0.0, 360.0), sqrt(g._rand()) * 600.0)
		var e: Array = g._wpick(g.st["decals"])
		g._add(e[0], p.x, p.y, g._range(0.0, 360.0), g._range(e[2], e[3]) * 1.3)
	for k in 26:
		var p := at(g._range(0.0, 360.0), g._range(80.0, 330.0))
		var e: Array = g._wpick(g.st["pathdecals"])
		g._add(e[0], p.x, p.y, g._range(0.0, 360.0), g._range(e[2], e[3]) * 1.25)
	# its ground: moss on the back, trodden stone in the middle and on the way in
	for k in 34:
		var p := at(k * 137.5, g._range(330.0, 690.0))
		g.paint.append([0, p.x, p.y, g._range(130.0, 230.0), 0.95])
	for k in 9:
		var p := at(k * 40.0, 150.0)
		g.paint.append([2, p.x, p.y, 190.0, 0.75])
	g.paint.append([2, MID.x, MID.y, 260.0, 0.9])
	g.paths = [[MID.x, MID.y + 640.0, MID.x, MID.y + 150.0, 120.0, false]]

static func at(a: float, r: float) -> Vector2:
	return MID + Vector2(U.ldx(r, a), U.ldy(r, a))

## The plan as MapGen hands it over, without a boss block, gates and places.
static func _plan(g: MapGen, base: WorldMap, h: PackedFloat32Array) -> Dictionary:
	var d := {}
	for k in ["world", "title", "light", "alpha", "kit", "ground"]:
		if base.data.has(k):
			d[k] = base.data[k]
	d["light"] = "moor"
	var lo := MapGen.to_m(0.0, SIZE)
	var hi := MapGen.to_m(SIZE, 0.0)
	d["rect"] = [lo[0], lo[1], hi[0], hi[1]]
	d["size"] = SIZE
	d["play"] = d["rect"]
	d["start"] = MapGen.to_m(MID.x, MID.y + START)
	d["boss"] = MapGen.to_m(MID.x, MID.y)
	# the top of the island in metres, as a stage file has its hall: the round of the bot, the floor sparks skip on
	var a := MapGen.to_m(MID.x - 290.0, MID.y + 290.0)
	var b := MapGen.to_m(MID.x + 290.0, MID.y - 290.0)
	d["hall"] = [a[0], a[1], b[0], b[1]]
	d["hall_height"] = 0.0
	d["parts"] = g._placed(h, {})
	d["lights"] = g._lit(h)
	d["water"] = level(FULL) / U.UNITS_PER_M
	d["wet"] = "all"
	d["sea"] = {"shallow": Color(0.015, 0.16, 0.12), "deep": Color(0.001, 0.022, 0.022), "glow": Color(0.16, 0.95, 0.55), "clear_m": 0.55}
	# what an unleashed boss reads (Unleashed): the middle and size of the dry place, the words for its end
	d["free"] = {"c": [MID.x, MID.y], "r": FULL, "sinks": "Das Moor steigt", "edge": "Das Moor"}
	d["map"] = {"size": SIZE, "play": [MID.x - 860.0, MID.y - 860.0, MID.x + 860.0, MID.y + 860.0], "hall": [0.0, 0.0, 0.0, 0.0], "front": [],
		"boxes": [], "circles": g.circles.map(func(c): return [c[0], c[1], c[2]]), "gates": [], "gate_side": [], "gate_w": [],
		"boss": [MID.x, MID.y], "miniboss": [MID.x, MID.y], "start": [MID.x, MID.y + START], "hall_h": 0.0, "water_h": level(FULL), "wet_all": true,
		"relief": {"h": h, "bed": h}}
	var off := [-9000.0, -9000.0, -8000.0, -8000.0]
	d["gen"] = {"key": g.key, "size": SIZE, "seed": g.seed_value, "stage": 1, "paths": g.paths, "events": [], "portal": [], "sites": [], "patches": g.paint,
		"path_ch": int(g.st["path_ch"]), "block": off, "src": off, "dx": 0.0, "dy": 0.0, "doors": [], "bc": -1, "sc": -1, "closure": "", "closure_s": "",
		"fire": g.st["fire"], "vistas": [[MID.x, MID.y, 900.0]], "ravines": [], "wonders": []}
	return d
