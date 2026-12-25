extends RefCounted
## Tests of the height of the ground on generated maps (Weltregel WR1, MapRelief): the fight stays flat, what one sees
## stands on the height; the boss place and the openings are level; a ravine falls away under its bridge.
## Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_forest()
	test_flat_worlds()
	U.size = 4096.0

func _gen(world: String, seed_value: int = 3) -> Sim:
	var s: Sim = T.quiet(seed_value, Campaign.first_in(world))
	s.use_gen()
	return s

func test_forest() -> void:
	for sd in [1, 2, 3, 4, 5, 6]:
		var s := _gen("wald", sd)
		var m := s.map
		var bed: PackedFloat32Array = m.data["map"]["relief"]["bed"]
		var step: float = MapGen.STYLE["wald"]["relief"]["step"]
		var bank: float = MapGen.STYLE["wald"]["relief"]["bank"]
		var ways: float = MapGen.STYLE["wald"]["relief"]["ramp"] * 2.0 + MapRelief.CELL
		var tops: Array = []                       # user 25.12.2026: a zone is level in itself, on one of two heights
		var even := true
		for z in 9:
			var x0 := (z % 3) * MapGen.Z + bank + MapRelief.CELL
			var y0 := (z / 3) * MapGen.Z + bank + MapRelief.CELL
			var span := MapGen.Z - 2.0 * (bank + MapRelief.CELL)
			var top := m.floor_h(x0 + span * 0.5, y0 + span * 0.5)
			tops.append(top)
			for i in 256:
				var q := Vector2(x0 + span * (i % 16) / 15.0, y0 + span * (i / 16) / 15.0)
				var on_ramp: bool = (m.data["gen"]["doors"] as Array).any(func(d: Array) -> bool: return Vector2(d[0], d[1]).distance_to(q) < ways)
				if not on_ramp and not m.hall.has_point(q):
					even = even and absf(m.floor_h(q.x, q.y) - top) < 0.5
		T.check("relief forest %d: every zone is level in itself" % sd, even)
		T.check("relief forest %d: the zones lie on two heights" % sd, tops.has(0.0) and tops.any(func(v: float) -> bool: return is_equal_approx(v, step))
			and tops.all(func(v: float) -> bool: return is_equal_approx(v, step) or absf(v) < 0.5 or is_equal_approx(v, m.hall_h)), str(tops))
		var c := m.hall.get_center()
		var level := true
		for q in [Vector2(-200, 0), Vector2(200, 0), Vector2(0, 200)]:
			level = level and is_equal_approx(m.floor_h(c.x + q.x, c.y + q.y), m.hall_h)
		T.check("relief forest %d: the boss place is level" % sd, level)
		var steepest := 0.0
		var sills := 0                             # a way goes up or down, never both
		for d in m.data["gen"]["doors"]:
			var rises := false
			var falls := false
			for k in range(-15, 15):
				var a := Vector2(d[0], d[1]) + (Vector2(k, 0) if d[2] else Vector2(0, k)) * 36.0
				var b := a + (Vector2(36, 0) if d[2] else Vector2(0, 36))
				if not m.hall.has_point(a) and not m.hall.has_point(b):
					var dh := m.floor_h(b.x, b.y) - m.floor_h(a.x, a.y)
					steepest = maxf(steepest, absf(dh) / 36.0)
					rises = rises or dh > 0.5
					falls = falls or dh < -0.5
			sills += 1 if rises and falls else 0
		T.check("relief forest %d: the ways lead up and down gently, without a sill" % sd, steepest < 0.45 and sills == 0, "%.2f, %d sills" % [steepest, sills])
		var tallest := 0.0                         # user 25.12.2026: no boughs between the camera (17.8 m up) and the ground
		var high := ""
		for p in m.data["parts"]:
			if m.data["kit"].has(p["p"]):
				var foot := m.floor_h(p["pos"][0] * U.UNITS_PER_M + U.WORLD_HALF, U.WORLD_HALF - p["pos"][1] * U.UNITS_PER_M) / U.UNITS_PER_M
				var top: float = p["pos"][2] - foot + m.data["kit"][p["p"]]["size"][2] / U.UNITS_PER_M * p["scale"][2]
				if top > tallest:
					tallest = top
					high = p["p"]
		T.check("relief forest %d: nothing reaches up to the camera or hangs before it" % sd, tallest < 9.0, "%s %.1f m" % [high, tallest])
		var under := 0
		var bridges := 0
		var across := true
		for d in m.data["gen"]["doors"]:
			for e in m.data["gen"]["ravines"]:
				if d[0] >= e[0] - 1.0 and d[0] <= e[2] + 1.0 and d[1] >= e[1] - 1.0 and d[1] <= e[3] + 1.0:
					bridges += 1
					under += 1 if MapRelief.at(bed, d[0], d[1]) < -200.0 else 0
					var to := Vector2(300, 0) if d[2] else Vector2(0, 300)
					across = across and absf(m.floor_h(d[0] + to.x, d[1] + to.y) - m.floor_h(d[0] - to.x, d[1] - to.y)) < 0.5
		T.check("relief forest %d: the ravine falls away under each of its bridges, one walks level over them" % sd, bridges > 0 and under == bridges and across, "%d of %d" % [under, bridges])
		var clean := true
		for e in m.data["gen"]["ravines"]:
			clean = clean and not m.hall.intersects(Rect2(e[0], e[1], maxf(1.0, e[2] - e[0]), maxf(1.0, e[3] - e[1])).grow(MapGen.GORGE))
		T.check("relief forest %d: the ravine keeps clear of the boss place" % sd, clean)

func test_flat_worlds() -> void:
	var s := _gen("goldstadt")
	T.check("relief: a world without heights stays flat outside its hall", s.map.relief.is_empty() and is_equal_approx(s.map.floor_h(s.map.start.x, s.map.start.y), 0.0))
