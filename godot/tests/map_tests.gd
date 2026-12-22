extends RefCounted
## Tests of the world map and the minimap (K81 package 5, Teil 4; world_map, map_markers and hud_minimap of the GameMaker
## version): her marks (five colours, the oldest gives way, removed by a click on the pin), the run statistics of the
## map, the main goal, the unexplored cells, the floor plan apart from the islands of the places, the point under the
## minimap. Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_markers()
	test_totals()
	test_goal()
	test_fog()
	test_plan()
	test_minimap_point()

func test_markers() -> void:
	var M := MapMarkers.new()
	M.add(100.0, 100.0, MapLand.LAND, 0)
	M.add(1000.0, 1000.0, MapLand.LAND, 0)
	M.add(2000.0, 2000.0, MapLand.LAND, 0)
	T.check("map marks: each in the next free colour", M.list.map(func(m): return m["col"]) == [0, 1, 2])
	T.check("map marks: a click beside the pin removes nothing", not M.remove_near(1000.0, 1100.0, 20.0, 10.0))
	T.check("map marks: a click on the middle of the pin removes it", M.remove_near(1000.0, 990.0, 20.0, 10.0) and M.list.size() == 2)
	M.add(500.0, 500.0, MapLand.LAND, 0)
	T.check("map marks: a freed colour is taken again", int(M.list[2]["col"]) == 1)
	M.add(600.0, 600.0, MapLand.LAND, 0)
	M.add(700.0, 700.0, MapLand.LAND, 0)
	T.check("map marks: five at most", M.list.size() == MapMarkers.MAX)
	var oldest: Dictionary = M.list[0]
	M.add(800.0, 800.0, MapLand.LAND, 0)
	T.check("map marks: with five the oldest gives way, the new one takes its colour",
		M.list.size() == MapMarkers.MAX and not M.list.has(oldest) and int(M.list[4]["col"]) == int(oldest["col"]))
	var e := M.add(-50.0, 5000.0, MapLand.LAND, 0)
	T.check("map marks: kept on the land", e["x"] == 0.0 and e["y"] == MapLand.LAND)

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
	T.check("map goal: none while the level is open and no boss lives", MapLand.goal(s).is_empty())
	s.course.phase = "closing"
	var g := MapLand.goal(s)
	var c := s.map.hall.get_center()
	T.check("map goal: the boss place once the level closes, with its name", not g.is_empty() and T.near(g["x"], c.x) and T.near(g["y"], c.y) and g["label"] == s.course.text("place"),
		str(g))

func test_fog() -> void:
	var s: Sim = T.quiet(1)
	s.places.on = true
	s.step({})
	var P := s.places
	var img := MapLand.fog_image(P, Color(0, 0, 0, 1))
	var hc := int(s.hero.x / Places.CELL)
	var hr := int(s.hero.y / Places.CELL)
	T.check("map fog: one pixel per cell", img.get_width() == P.cols and img.get_height() == P.rows)
	T.check("map fog: open where she has been, dark far away", img.get_pixel(hc, hr).a == 0.0 and img.get_pixel(0, 0).a == 1.0)

func test_plan() -> void:
	var s: Sim = T.quiet(1)
	var n := s.map.circles.size()
	T.check("map land: the circles of the floor plan counted", s.map.plan_circles == n and n > 0)
	s.places.on = true
	s.step({})
	T.check("map land: the islands of the places come after them", s.map.circles.size() > n and s.map.plan_circles == n)

func test_minimap_point() -> void:
	var L := Hud.MAP_LAND
	T.check("minimap: its corner is the corner of the land", Hud.minimap_at(L.position) == Vector2.ZERO)
	T.check("minimap: its middle the middle of the land", (Hud.minimap_at(L.get_center()) - Vector2(MapLand.LAND, MapLand.LAND) * 0.5).length() < 0.01)
	T.check("minimap: nothing beside it", Hud.minimap_at(L.position - Vector2(3, 3)) == Vector2.INF)
