extends "res://scripts/sim/bosses/boss_court.gd"
## Der Grabastronom (court_def "grave" and court_grave of the GameMaker version, Boss-Design 14): a skeleton in a
## broken globe of the sky, its stars circling him. Stone moons travel round him on tilted orbits and are thrown at
## the heroine, a sling throws one from his side, star dust flies in three fans, his pole axis sweeps the field as two
## rays, moons fall as craters with a ring of dust behind them, a ring of darkness closes in with one gap of light, a
## comet's tail of craters runs along his aim, and in the last phase three moons leave their orbits for the place
## where she stood. Every cast is made of the shared blocks of the court frame (boss_court.gd); numbers and order come
## unchanged from GameMaker.

const FIST := 76.0                # Mondfaust: its radius
const CHAIN := [285.0, 136.0]     # Kettenhieb: radius, span; she stands farther away: Mondfaust
const CHAIN_REACH := 300.0
const SHADE := {"moons": 3, "far": 190.0, "r": 66.0, "wide": 104.0, "long": 190.0, "fall": 1.25, "wait": 2.3}

func _init() -> void:
	id = "grave"
	force = 1.5
	name = "DER GRABASTRONOM"
	radius = 50.0
	height = 182.0
	enrage_name = "Ewige Nacht"
	shot_family = Shots.FAM_STAR
	mats = ["moon", "night"]
	strikes = {
		"fist": ["Mondfaust", 0.85, 0.3, "volley", ["e_earth_hit"]],
		"chain": ["Kettenhieb", 0.8, 0.3, "volley", ["w_heavy_swing", "e_earth_hit"]]}
	tasks = {"shade": ["Hinter den Mond", 3.55, 0.5, "slam", ["e_light_big", "f_nova"]]}
	moves = [
		["grave_moon", "Steinmond", 1.35, 3.4, "stomp", ["e_earth_cast", "f_wirbel"]],
		["grave_sling", "Steinschleuder", 1.2, 1.8, "meteor", ["w_heavy_swing", "e_earth_hit"]],
		["grave_star", "Sternenstaub", 1.1, 1.2, "volley", ["e_light_cast", "f_geschoss"]],
		["grave_axis", "Polachse", 1.4, 2.3, "beam", ["f_strahl", "e_earth_cast"]],
		["grave_crater", "Mondkrater", 1.5, 1.65, "slam", ["e_earth_big", "w_heavy_hit"]],
		["grave_twin", "Doppelgestirn", 1.4, 3.8, "stomp", ["e_earth_big", "f_wirbel"]],
		["grave_eclipse", "Finsternis", 1.55, 2.1, "void", ["e_dark_big", "f_nova"]],
		["grave_tail", "Kometenschweif", 1.4, 2.6, "meteor", ["f_regen", "e_earth_cast"]],
		["grave_fall", "Himmelssturz", 1.6, 3.8, "slam", ["w_heavy_ring", "e_earth_big"]]]
	titles = ["Erste Bahn", "Schiefe Achse", "Kein Tageslicht", "Das letzte Gestirn"]
	orders = [["s:fist", 1, 0, "s:chain", 2, "t:shade", "s:fist", 3, 0], ["s:chain", 4, 5, 0, "s:fist", 1, "t:shade", "s:chain", 2, 0],
		[7, 10, "s:fist", -6, 3, 0, "t:shade", "s:chain", 8, 0, "s:fist", 4], [9, 0, "s:chain", 7, -1, 3, 0, "t:shade", "s:fist", 2, 5, 0]]
	_build()

func strike(sim, b: Dictionary, C: Dictionary, key: String) -> String:
	var t := Vector2(C["tx"], C["ty"])
	var o := Vector2(C["ox"], C["oy"])
	if key == "chain" and o.distance_to(t) < CHAIN_REACH:
		sim.hazards.cone(b["hid"], "grave_chain", o.x, o.y, CHAIN[0], C["dir"], CHAIN[1], C["warn"], 0.25, C["dmg"], C["name"], _opts(b, C["warn"]))
		return "chain"
	C["name"] = "Mondfaust"
	zone(sim, b, "grave_crater", t, FIST, C["warn"], 0.3)
	return "fist"

## Hinter den Mond: three moons fall round her and stay; then he lets all his stars burn at once. Only behind a moon,
## seen from him, there is shadow.
func task(sim, b: Dictionary, C: Dictionary, _key: String) -> float:
	var t := Vector2(C["tx"], C["ty"])
	var o := Vector2(C["ox"], C["oy"])
	var rng := chance(sim, b)
	var a := rng.randf() * 360.0
	var covers: Array = []
	for i in int(SHADE["moons"]):
		var d := a + i * 360.0 / int(SHADE["moons"])
		var q := inside(sim, t.x + U.ldx(SHADE["far"], d), t.y + U.ldy(SHADE["far"], d), 150.0)
		if q.distance_to(o) < 120.0:                         # never on him: there would be no shadow
			q = o + (q - o).normalized() * 120.0 if q.distance_to(o) > 1.0 else o + Vector2(120.0, 0.0)
		covers.append(q)
		zone(sim, b, "grave_cover", q, SHADE["r"], float(SHADE["fall"]) + i * 0.12, 0.3)["dmg"] = dmg(b, BASIS["volley"])
	var w: float = float(SHADE["fall"]) + float(SHADE["wait"])
	sim.hazards.glare(b["hid"], "grave_glare", o.x, o.y, covers, SHADE["wide"], SHADE["long"], w, C["dmg"], C["name"],
		{"cue": C["cue"], "from": SHADE["fall"]})
	return w

func cast(sim, b: Dictionary, C: Dictionary, n: int) -> void:
	var t := Vector2(C["tx"], C["ty"])
	var o := Vector2(C["ox"], C["oy"])
	var w: float = C["warn"]
	var a: float = C["dir"]
	match n:
		1, 6, 9:
			# Steinmond (one moon), Doppelgestirn (two) and Himmelssturz (three): stone moons travel round him on
			# their orbits, the second on a steeper one and the other way; in the Himmelssturz each leaves its orbit
			# where it ends and flies 730 on toward the place where she stood
			var count := 1 if n == 1 else (2 if n == 6 else 3)
			for i in count:
				var q := a + 120.0 * i
				var rx := 148.0 if i == 1 else 258.0
				var ry := 235.0 if i == 1 else 148.0
				var turn := -300.0 if i == 1 else 300.0
				var h := zone(sim, b, "grave_moon", o + Vector2(U.ldx(rx, q), U.ldy(ry, q)), 34.0, w, 3.35)
				Hazards.orbit(h, o.x, o.y, rx, ry, q, turn)
				if n == 9:
					var s := o + Vector2(U.ldx(rx, q + turn), U.ldy(ry, q + turn))
					var d := U.pdir(s.x, s.y, t.x, t.y)
					var launch := zone(sim, b, "grave_moon", s, 34.0, w + 3.35, 1.9)
					Hazards.slide(launch, s.x + U.ldx(730.0, d), s.y + U.ldy(730.0, d))
					launch["release"] = true          # until it leaves, the moon on its orbit is the one to see
		2:
			# Steinschleuder: a moon thrown from his side, 840 through her place
			var s := o + Vector2(U.ldx(118.0, a + 90.0), U.ldy(118.0, a + 90.0))
			var d := U.pdir(s.x, s.y, t.x, t.y)
			var h := zone(sim, b, "grave_moon", s, 34.0, w, 2.4)
			Hazards.slide(h, s.x + U.ldx(840.0, d), s.y + U.ldy(840.0, d))
		3:
			# Sternenstaub: three fans of nine stars 40 degrees apart, each turned 14 further, curving as they fly
			for i in 3:
				shots(b, i * 0.42, 9, 40.0, a + 14.0 * i, 192.0, 9.0)
		4:
			# Polachse: his axis, two rays opposite each other, turns 88 degrees while it burns
			ray(sim, b, "grave_axis", o, a - 35.0, 850.0, 28.0, w, 2.3, 88.0)
			ray(sim, b, "grave_axis", o, a + 145.0, 850.0, 28.0, w, 2.3, 88.0)
		5:
			# Mondkrater: a moon falls on her place, the ring of dust it throws runs out 0.81 later
			zone(sim, b, "grave_crater", t, 94.0, w, 0.42)
			ring(sim, b, "grave_wave", t.x, t.y, 232.0, 60.0, w + 0.81, 0.72, a, 80.0)
		7:
			# Finsternis: darkness closes in round her from 366 to 80, one gap turning in it; then a moon falls in the middle
			var h := ring(sim, b, "grave_eclipse", t.x, t.y, 366.0, 44.0, w, 2.1, a, 100.0, -25.0)
			h["grow_from"] = 366.0
			h["grow_to"] = 80.0
			zone(sim, b, "grave_crater", t, 69.0, w + 1.07, 0.52)
		8:
			# Kometenschweif: eight craters along his aim through her place, 84 apart, one after another
			for i in range(-3, 5):
				zone(sim, b, "grave_crater", t + Vector2(U.ldx(84.0 * i, a), U.ldy(84.0 * i, a)), 53.0, w + (i + 3) * 0.29, 0.49)
