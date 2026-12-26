extends RefCounted
## Tests of the map over the game and of the minimap (user 26.12.2026): her marks (five colours, the oldest gives way,
## removed by a click on the pin), the run statistics, the main goal, the mist over what she has not seen, the openings
## from square to square and the way to the portal, the signs that change when a place is done, a point under both maps.
## Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_markers()
	test_totals()
	test_goal()
	test_fog()
	test_plan()
	test_gates()
	test_signs()
	test_points()

func test_markers() -> void:
	var M := MapMarkers.new()
	M.add(100.0, 100.0, U.size, 0)
	M.add(1000.0, 1000.0, U.size, 0)
	M.add(2000.0, 2000.0, U.size, 0)
	T.check("map marks: each in the next free colour", M.list.map(func(m): return m["col"]) == [0, 1, 2])
	T.check("map marks: a click beside the pin removes nothing", not M.remove_near(1000.0, 1100.0, 20.0, 10.0))
	T.check("map marks: a click on the middle of the pin removes it", M.remove_near(1000.0, 990.0, 20.0, 10.0) and M.list.size() == 2)
	M.add(500.0, 500.0, U.size, 0)
	T.check("map marks: a freed colour is taken again", int(M.list[2]["col"]) == 1)
	M.add(600.0, 600.0, U.size, 0)
	M.add(700.0, 700.0, U.size, 0)
	T.check("map marks: five at most", M.list.size() == MapMarkers.MAX)
	var oldest: Dictionary = M.list[0]
	M.add(800.0, 800.0, U.size, 0)
	T.check("map marks: with five the oldest gives way, the new one takes its colour",
		M.list.size() == MapMarkers.MAX and not M.list.has(oldest) and int(M.list[4]["col"]) == int(oldest["col"]))
	var e := M.add(-50.0, 5000.0, U.size, 0)
	T.check("map marks: kept on the land", e["x"] == 0.0 and e["y"] == U.size)

func test_totals() -> void:
	var s: Sim = T.quiet(1)
	var i := s.horde.spawn(s, s.hero.x + 60.0, s.hero.y)
	var w := s.horde.damage(s, i, 30.0, 0, 0.0, true)
	var f := s.horde.damage(s, i, 20.0, 1, 0.0, false)
	T.check("run statistics: her weapon apart, with its hits", T.near(s.weapon_dealt, w) and s.weapon_hits == 1 and T.near(s.damage_dealt, w + f),
		"%.1f %d %.1f" % [s.weapon_dealt, s.weapon_hits, s.damage_dealt])
	s.hero.hp = 40.0
	var h := s.hero.heal(s, 10.0)
	T.check("run statistics: heals counted", h > 0.0 and T.near(s.healed, h))

func test_goal() -> void:
	var s: Sim = T.quiet(1)
	T.check("map goal: none while the map is free and no boss lives", MapLand.goal(s).is_empty())
	s.course.phase = "won"
	s.course.portal = Vector2(700, 800)
	var g := MapLand.goal(s)
	T.check("map goal: the portal after a boss, with its name", not g.is_empty() and T.near(g["x"], 700.0) and T.near(g["y"], 800.0) and g["label"] == "Portal", str(g))

func _land(s: Sim) -> MapLand:
	var L := MapLand.new()
	L.sim = s
	return L

func _drop(L: MapLand) -> void:
	for n in [L.plan, L.painter, L.soft]:
		n.free()
	L.free()

func test_fog() -> void:
	var s: Sim = T.quiet(1)
	var L := _land(s)
	L._mist(0.0)
	T.check("map mist: none in a run without places", L.cells == Vector2i(1, 1) and L.seen_tex != null)
	s.places.on = true
	s.step({})
	L._mist(0.0)
	var P := s.places
	var here := int(s.hero.y / Places.CELL) * P.cols + int(s.hero.x / Places.CELL)
	var L0 := MapLand.new()
	L0.sim = s
	s.places.placed = false
	L0._mist(0.016)
	var between := L0.seen_tex.get_image().get_pixel(0, 0).r
	s.places.on = false
	L0._mist(0.016)
	T.check("map mist: between two stages all is mist, without places nothing", between == 0.0 and L0.seen_tex.get_image().get_pixel(0, 0).r == 1.0)
	s.places.on = true
	s.places.placed = true
	L0.free()
	T.check("map mist: one point per cell, open at once where she starts, closed far away",
		L.cells == Vector2i(P.cols, P.rows) and L._shown[here * 2] == 1.0 and L._shown[0] == 0.0)
	var far := 5 * P.cols + 5
	P.explored[far] = 1
	L._mist(MapLand.LIFT * 0.5)
	var half := L._shown[far * 2]
	L._mist(MapLand.LIFT * 0.6)
	T.check("map mist: it lifts slowly from a cell she comes to see", T.near(half, 0.5) and L._shown[far * 2] == 1.0, "%.2f" % half)
	T.check("map mist: beside it the hem drifts, the ground stays hidden", L._shown[(far + 2) * 2] == 0.0 and L._shown[(far + 2) * 2 + 1] > 0.3)
	_drop(L)

func test_plan() -> void:
	var s: Sim = T.quiet(1)
	var n := s.map.circles.size()
	T.check("map land: the circles of the floor plan counted", s.map.plan_circles == n and n > 0)
	s.places.on = true
	s.step({})
	T.check("map land: the islands of the places come after them", s.map.circles.size() > n and s.map.plan_circles == n)

## A run on a generated map, as in the game.
func _gen(seed_value: int, level: int) -> Sim:
	var s := Sim.new(level, seed_value)
	s.population.on = false
	s.bosses.on = false
	s.places.on = true
	s.use_gen()
	s.step({})
	return s

## The portal stands open in the square farthest from her, as after a boss.
func _portal(s: Sim) -> void:
	var c := Vector2.ZERO
	for z in 9:
		@warning_ignore("integer_division")
		var m := Vector2((z % 3) * MapGen.Z + MapGen.Z * 0.5, (z / 3) * MapGen.Z + MapGen.Z * 0.5)
		if m.distance_to(Vector2(s.hero.x, s.hero.y)) > c.distance_to(Vector2(s.hero.x, s.hero.y)):
			c = m
	s.course.phase = "won"
	s.course.portal = c

func test_gates() -> void:
	var known := true
	var led := true
	var why := ""
	for level in 6:
		for sd in [1, 2]:
			var s := _gen(sd, level)
			var D: Array = s.map.data["gen"]["doors"]
			var here := MapLand.square(s.hero.x, s.hero.y)
			var open := 0
			for d in D:
				var a := MapLand.square(d[0] - (10.0 if d[2] else 0.0), d[1] - (0.0 if d[2] else 10.0))
				if a == here or a + (1 if d[2] else 3) == here:
					open += 1
			var G := MapLand.gates_of(s)
			if G.size() != open or open == 0:
				known = false
				why = "level %d seed %d: %d of %d" % [level, sd, G.size(), open]
			if G.any(func(g): return g["way"]):
				known = false
				why = "level %d seed %d: a way without a portal" % [level, sd]
			# from square to square along the marked opening: the portal is reached
			_portal(s)
			var to := MapLand.aim(s)
			var steps := 0
			while MapLand.square(s.hero.x, s.hero.y) != MapLand.square(to.x, to.y) and steps < 9:
				var way: Array = MapLand.gates_of(s).filter(func(g): return g["here"])
				if way.size() != 1:
					break
				var t: float = way[0]["turn"]
				s.hero.x = way[0]["x"] + sin(t) * 300.0
				s.hero.y = way[0]["y"] - cos(t) * 300.0
				steps += 1
			if MapLand.square(s.hero.x, s.hero.y) != MapLand.square(to.x, to.y):
				led = false
				why = "level %d seed %d: not reached in %d" % [level, sd, steps]
	T.check("map openings: in the first square every opening is shown, none as the way while no portal is open", known, why)
	T.check("map openings: the marked one leads from square to square to the portal, in every world", led, why)
	var s := _gen(1, 0)
	s.places.explored.fill(1)
	T.check("map openings: once all is known none is marked without a portal", MapLand.gates_of(s).is_empty())
	_portal(s)
	T.check("map openings: with one only the way to it stays", MapLand.gates_of(s).size() == MapLand.gates_of(s).filter(func(g): return g["way"]).size())
	var one := MapLand.gates_of(s).filter(func(g): return g["way"])
	T.check("map openings: then every square but that of the portal marks its one, hers among them",
		one.size() == 8 and one.filter(func(g): return g["here"]).size() == 1, str(one.size()))
	T.check("map openings: none on a floor plan without squares", MapLand.gates_of(T.quiet(1)).is_empty())

func test_signs() -> void:
	var ok := true
	var why := ""
	for kind in MapLand.NAMES:
		var event: bool = kind == "arena" or kind == "wave"
		var o := {"kind": kind, "state": "idle"} if event else {"kind": kind, "done": false}
		var a := MapLand.sign_of(o)
		if event:
			o["state"] = "done"
		else:
			o["done"] = true
		var b := MapLand.sign_of(o)
		if a == b or not ResourceLoader.exists("res://assets/ui/map_%s.png" % a) or not ResourceLoader.exists("res://assets/ui/map_%s.png" % b):
			ok = false
			why = kind
	T.check("map signs: every kind has a picture that waits and another one when it is done", ok, why)
	T.check("map signs: an arena that still waits when the stage closes is locked, a done one is not",
		MapLand.sign_of({"kind": "arena", "state": "idle"}, true) == "arena_shut" and MapLand.sign_of({"kind": "arena", "state": "done"}, true) == "arena_done")
	var s: Sim = T.quiet(1)
	s.places.list = [{"kind": "ruin", "x": 0.0, "y": 0.0, "found": true, "done": true}, {"kind": "ruin", "x": 0.0, "y": 0.0, "found": true, "done": false},
		{"kind": "ruin", "x": 0.0, "y": 0.0, "found": false, "done": false}]
	T.check("map signs: the count tells only of what she has found", MapOverlay.tally(s) == [["ruin", 1, 2]], str(MapOverlay.tally(s)))

func test_points() -> void:
	var L := MapLand.Look.new(Vector2(960, 540), Vector2(3000, 2000), 0.2)
	T.check("map: she stands in the middle, the depth is shortened as in the picture", L.pos(3000, 2000) == Vector2(960, 540) and T.near(L.pos(3000, 3000).y - 540.0, 200.0 * MapLand.SQUASH))
	T.check("map: a point of the picture finds its place on the land", (L.land(L.pos(1234, 4321)) - Vector2(1234, 4321)).length() < 0.1)
	var s: Sim = T.quiet(1)
	var h := Hud.new()
	h.sim = s
	var c := Hud.MAP_LAND.get_center()
	T.check("minimap: its middle is where she stands, nothing beside it",
		(h.minimap_at(c) - Vector2(s.hero.x, s.hero.y)).length() < 0.1 and h.minimap_at(Hud.MAP_LAND.position - Vector2(3, 3)) == Vector2.INF)
	h.map_on = true
	T.check("minimap: it takes no clicks while the map lies over the game", h.minimap_at(c) == Vector2.INF)
	h.map_back.free()
	h.free()
