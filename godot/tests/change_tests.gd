extends RefCounted
## Tests of the change of a world over a run and of its answer to the fight (world rule WR6, points 4 and 5 of
## Visuelles Leitbild 4.3a; Qualitaetsstandard W3 to W5): the keys of the light, what the two desert levels show at the
## first and the last minute, which events strike the ground, the pushes and the prints, and the three landmarks of
## both maps. Nothing here touches the fight: change and answer are matters of the picture.

var T

func run_all(runner) -> void:
	T = runner
	test_keys()
	test_worlds()
	test_strength()
	test_answer()
	test_landmarks()

func _base() -> Dictionary:
	return {"at": 0.0, "ambient": [Color(0.5, 0.5, 0.5), 0.8], "sky": Color(0.1, 0.1, 0.1), "fog": [Color(0.2, 0.2, 0.2), 0.002],
		"exposure": 0.9, "sun": [Color(1.0, 0.85, 0.68), 1.35, Vector3(-34.0, -72.0, 0.0)], "sat": 0.92, "glow": 0.0, "lamps": 1.0, "blow": 0.0}

func test_keys() -> void:
	var base := _base()
	for light in WorldChange.KEYS:
		var list := WorldChange.resolve(light, base)
		var first := WorldChange.at(list, 0.0)
		var same := true
		for f in base:
			if f != "at" and str(first[f]) != str(base[f]):
				same = false
		var last := WorldChange.at(list, 1.0)
		var rising := true
		var before := -1.0
		var full := false              # once it is full only a morning may dim it (the forest)
		for i in 21:
			var g := float(WorldChange.at(list, i / 20.0)["glow"])
			full = full or g > 0.995
			if g < before - 0.0001 and not full:
				rising = false
			before = g
		var ordered := true
		for i in list.size() - 1:
			if float(list[i + 1]["at"]) <= float(list[i]["at"]):
				ordered = false
		T.check("change %s: the first minute shows the light the world was built with, its glow grows until it is full" % light,
			same and rising and ordered and full and float(list[0]["at"]) == 0.0 and float(list[list.size() - 1]["at"]) == 1.0,
			"%s %s %s %s" % [same, rising, ordered, last["glow"]])
	for light in WorldChange.PLACES:                   # they follow Interlude.mood: 0 it sleeps ... 0.8 it stood up again, 1 morning
		var list := WorldChange.resolve(light, base)
		var ordered: bool = float(list[0]["at"]) == 0.0 and float(list[list.size() - 1]["at"]) == 1.0
		for i in list.size() - 1:
			ordered = ordered and float(list[i + 1]["at"]) > float(list[i]["at"])
		var rising := true
		for i in 16:
			rising = rising and float(WorldChange.at(list, (i + 1) / 20.0)["glow"]) >= float(WorldChange.at(list, i / 20.0)["glow"]) - 0.0001
		var dark := WorldChange.at(list, 0.8)
		var dawn := WorldChange.at(list, 1.0)
		T.check("change %s: the light of the place goes and its own glow grows until the boss stood up again, then it is morning" % light,
			ordered and rising and float(dark["glow"]) > 0.995 and float(dark["lamps"]) < 0.5 and float(dawn["sun"][1]) > float(dark["sun"][1]) and float(dawn["glow"]) < 0.6,
			"%s %s %s %s" % [ordered, rising, dark["lamps"], dawn["sun"][1]])
	var none := WorldChange.resolve("no such light", base)
	T.check("change: a world without keys keeps its light for the whole run", none.size() == 1 and str(WorldChange.at(none, 0.7)["sun"]) == str(base["sun"]))
	var dusk := WorldChange.resolve("dusk", base)
	var mid := WorldChange.at(dusk, 0.5)
	var night := WorldChange.at(dusk, 1.0)
	T.check("change dusk: the sun of the golden city sinks and reddens by the middle of the run, the night is blue and its lamps are brighter",
		(mid["sun"][2] as Vector3).x > -30.0 and (mid["sun"][0] as Color).b < 0.5 and (night["sun"][0] as Color).b > 0.9 and float(night["lamps"]) > 1.3,
		"%s %s %s" % [mid["sun"], night["sun"], night["lamps"]])
	var storm := WorldChange.resolve("storm", base)
	T.check("change storm: the storm of the desert of glass is far off at first and rages at the end",
		float(WorldChange.at(storm, 0.0)["blow"]) == 0.0 and absf(float(WorldChange.at(storm, 0.5)["blow"]) - 0.5) < 0.01 and float(WorldChange.at(storm, 1.0)["blow"]) == 1.0)

func _world(world: String, time: float) -> Array:
	var s: Sim = T.quiet(3, Campaign.first_in(world))
	s.use_gen()
	s.time = time
	var env := Environment.new()
	env.ambient_light_energy = 0.8
	var sun := DirectionalLight3D.new()
	sun.light_energy = 1.35
	var ch := WorldChange.new()
	ch.setup(s, env, sun, null)
	return [s, ch, env, sun]

func test_worlds() -> void:
	var a := _world("goldstadt", 0.0)
	var b := _world("goldstadt", Sim.RUN_SECONDS)
	var ca: WorldChange = a[1]
	var cb: WorldChange = b[1]
	T.check("change goldstadt: at minute 0 nothing has changed, at minute 30 the city glows, the lamps are brighter and the sun is another",
		ca.glow == 0.0 and ca.lamps == 1.0 and absf((a[3] as DirectionalLight3D).light_energy - 1.35) < 0.001 and cb.glow > 0.99 and cb.lamps > 1.3
		and (b[3] as DirectionalLight3D).light_energy < 1.0 and cb.glow_gain("haus_tief") > cb.glow_gain("zeichen"),
		"%s %s %s %s" % [ca.glow, ca.lamps, cb.glow, cb.lamps])
	# lights rise out of the openings once the city glows: never over ground one walks on
	var s: Sim = b[0]
	var good := 0
	var bad := 0
	for i in 60:
		var p := cb.rise_point()
		if p.x < 0.0:
			continue
		if s.map.spawn_ok(p.x, p.y):
			bad += 1
		else:
			good += 1
	cb.update(0.5)
	for i in 80:
		cb.update(0.5)
	T.check("change goldstadt: by night lights rise out of the openings near her, none from the ground one walks on (%d points, %d lights)" % [good, cb.risers.size()],
		bad == 0 and (good == 0 or cb.risers.size() > 0) and ca.risers.is_empty())
	for w in [a, b]:
		(w[1] as WorldChange).free()
		(w[3] as DirectionalLight3D).free()
	var g := _world("glaswueste", Sim.RUN_SECONDS * 0.5)
	T.check("change glaswueste: the ember under the glass is half awake in the middle of the run",
		absf((g[1] as WorldChange).glow - 0.5) < 0.01 and absf(float((g[1] as WorldChange).now["blow"]) - 0.5) < 0.01)
	(g[1] as WorldChange).free()
	(g[3] as DirectionalLight3D).free()

func test_strength() -> void:
	var land := WorldAnswer.strength({"t": "hz_on", "kind": "pk_blast", "x": 1.0, "y": 1.0, "r": 52.0})
	var boss := WorldAnswer.strength({"t": "boss_land", "x": 1.0, "y": 1.0})
	var small := WorldAnswer.strength({"t": "ar_land", "x": 1.0, "y": 1.0, "r": 20.0})
	var big := WorldAnswer.strength({"t": "ar_land", "x": 1.0, "y": 1.0, "r": 140.0})
	T.check("answer: a landing boss strikes the ground harder than a bursting pack, a wide impact harder than a small one, a hit on one enemy not at all",
		boss > land and land > 0.3 and WorldAnswer.strength({"t": "hz_on", "kind": "pk_fire", "x": 1.0, "y": 1.0, "r": 30.0}) == 0.0 and big > small and small > 0.0 and WorldAnswer.strength({"t": "enemy_hit", "x": 1.0, "y": 1.0}) == 0.0
		and WorldAnswer.strength({"t": "heavy_hit", "x": 1.0, "y": 1.0, "finisher": false}) == 0.0
		and WorldAnswer.strength({"t": "heavy_hit", "x": 1.0, "y": 1.0, "finisher": true}) > 0.0,
		"%s %s %s %s" % [boss, land, small, big])

func test_answer() -> void:
	var s: Sim = T.quiet(3, Campaign.first_in("goldstadt"))
	s.use_gen()
	var an := WorldAnswer.new()
	an.setup(s)
	an.panes = []                                 # the windows of the floor come further down
	an.handle({"t": "boss_land", "x": s.hero.x + 100.0, "y": s.hero.y})
	var first: Array = (an.pushes as Array).filter(func(p: Array) -> bool: return float(p[3]) > 0.0)
	var first_k: float = float(first[0][3]) if first.size() == 1 else -1.0
	an.handle({"t": "foe_slam", "x": s.hero.x, "y": s.hero.y})                # weaker, right after: left out
	var still: int = (an.pushes as Array).filter(func(p: Array) -> bool: return float(p[3]) > 0.0).size()
	an.update(0.2)
	an.handle({"t": "foe_slam", "x": s.hero.x, "y": s.hero.y})
	var two: int = (an.pushes as Array).filter(func(p: Array) -> bool: return float(p[3]) > 0.0).size()
	for i in 40:
		an.update(0.1)
	var gone: int = (an.pushes as Array).filter(func(p: Array) -> bool: return float(p[3]) > 0.0).size()
	T.check("answer: an impact sends one push over the ground, a weaker one right after it is left out, a later one runs beside it, all are gone after some seconds",
		first.size() == 1 and absf(first_k - 1.3) < 0.001 and still == 1 and two == 2 and gone == 0, "%d %d %d %d" % [first.size(), still, two, gone])
	var dish := an.print_count                    # the landing left a dish
	for i in 12:                                  # she walks: a print every 31 units
		s.hero.x += 10.0
		s.hero.travel += 10.0
		an.update(1.0 / 60.0)
	var walked := an.print_count - dish
	an.panes = [[s.hero.x - 500.0, s.hero.y - 500.0, s.hero.x + 500.0, s.hero.y + 500.0]]     # a window in the floor: glass keeps no print
	for i in 12:
		s.hero.x += 10.0
		s.hero.travel += 10.0
		an.update(1.0 / 60.0)
	T.check("answer goldstadt: a landing leaves a dish in the ground, her steps leave prints (%d after 120 units), none on a window of the floor" % walked,
		dish == 1 and walked == 3 and an.print_count - dish == 3)
	an.free()
	var g: Sim = T.quiet(3, Campaign.first_in("glaswueste"))
	g.use_gen()
	var ag := WorldAnswer.new()
	ag.setup(g)
	for i in 8:
		g.hero.x += 10.0
		g.hero.travel += 10.0
		ag.update(1.0 / 60.0)
	var lit: int = (ag.steps as Array).filter(func(p: Array) -> bool: return float(p[3]) > 0.0).size()
	T.check("answer glaswueste: the glass glows under her last two steps and keeps no prints", lit == 2 and ag.prints == null and ag.print_count == 0)
	ag.free()

func test_landmarks() -> void:
	for world in ["goldstadt", "glaswueste"]:
		for sd in [1, 4, 6]:
			var s: Sim = T.quiet(sd, Campaign.first_in(world))
			s.use_gen()
			var G: Dictionary = s.map.data["gen"]
			var V: Array = G.get("vistas", [])
			var zones := {}
			var free := true
			for v in V:
				zones[int(float(v[1]) / MapGen.Z) * 3 + int(float(v[0]) / MapGen.Z)] = true
			for w in G.get("wonders", []):                # she can walk up to each of them
				var near := false
				for a in 12:
					var px: float = float(w[1]) + cos(TAU * a / 12.0) * 260.0
					var py: float = float(w[2]) + sin(TAU * a / 12.0) * 260.0
					if s.map.spawn_ok(px, py):
						near = true
				free = free and near
			T.check("landmarks %s %d: three landmarks with a vista in three zones (%d in %d), one can walk up to each" % [world, sd, V.size(), zones.size()],
				V.size() >= 3 and zones.size() >= 3 and (G.get("wonders", []) as Array).size() >= 2 and free)
