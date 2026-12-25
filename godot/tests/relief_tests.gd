extends RefCounted
## Tests of the height of the ground on generated maps (Weltregel WR1, MapRelief): the fight stays flat, what one sees
## stands on the height; the boss place and the openings are level; a ravine falls away under its bridge.
## Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_forest()
	test_temple()
	test_isles()
	test_ridge()
	test_flat_worlds()
	U.size = 4096.0

func _gen(world: String, seed_value: int = 3) -> Sim:
	var s: Sim = T.quiet(seed_value, Campaign.first_in(world))
	s.use_gen()
	return s

func test_forest() -> void:
	for sd in [1, 2, 3, 4]:
		var s := _gen("wald", sd)
		var m := s.map
		var bed: PackedFloat32Array = m.data["map"]["relief"]["bed"]
		var lo := 1e9
		var hi := -1e9
		for i in 400:
			var x := 300.0 + (i % 20) * 330.0
			var y := 300.0 + (i / 20) * 330.0
			var h := m.floor_h(x, y)
			lo = minf(lo, h)
			hi = maxf(hi, h)
		T.check("relief forest %d: hills of more than two metres, never higher than a tree trunk" % sd, hi - lo > 96.0 and hi - lo < 400.0, "%.0f" % (hi - lo))
		var c := m.hall.get_center()
		var level := true
		for q in [Vector2(-200, 0), Vector2(200, 0), Vector2(0, 200)]:
			level = level and is_equal_approx(m.floor_h(c.x + q.x, c.y + q.y), m.hall_h)
		T.check("relief forest %d: the boss place is level" % sd, level)
		var doors_flat := true
		for d in m.data["gen"]["doors"]:
			doors_flat = doors_flat and absf(m.floor_h(d[0], d[1])) < 1.0
		T.check("relief forest %d: the openings are level" % sd, doors_flat)
		var under := 0
		var bridges := 0
		for d in m.data["gen"]["doors"]:
			for e in m.data["gen"]["ravines"]:
				if d[0] >= e[0] - 1.0 and d[0] <= e[2] + 1.0 and d[1] >= e[1] - 1.0 and d[1] <= e[3] + 1.0:
					bridges += 1
					under += 1 if MapRelief.at(bed, d[0], d[1]) < -200.0 else 0
		T.check("relief forest %d: the ravine falls away under each of its bridges, one walks level over them" % sd, bridges > 0 and under == bridges, "%d of %d" % [under, bridges])
		var clean := true
		for e in m.data["gen"]["ravines"]:
			clean = clean and not m.hall.intersects(Rect2(e[0], e[1], maxf(1.0, e[2] - e[0]), maxf(1.0, e[3] - e[1])).grow(MapGen.GORGE))
		T.check("relief forest %d: the ravine keeps clear of the boss place" % sd, clean)

func test_temple() -> void:
	for sd in [1, 2, 3, 4]:
		var s := _gen("tempel", sd)
		var m := s.map
		var G: Dictionary = m.data["gen"]
		var step: float = MapGen.STYLE["tempel"]["relief"]["step"]
		var rows := true
		for c in 3:
			for r in 3:
				rows = rows and is_equal_approx(m.floor_h((c + 0.5) * MapGen.Z + 300.0, (r + 0.5) * MapGen.Z), -step * r) if r > 0 or c != int(G["bc"]) else rows
		T.check("relief temple %d: three terraces, each one step under the one north of it" % sd, rows)
		var c := m.hall.get_center()
		T.check("relief temple %d: the boss place is level" % sd, is_equal_approx(m.floor_h(c.x + 200.0, c.y), m.hall_h) and is_equal_approx(m.floor_h(c.x, c.y + 200.0), m.hall_h))
		var flights := 0
		var smooth := true
		for d in G["doors"]:
			if d[2]:
				continue
			flights += 1
			for k in [-150.0, 0.0, 150.0]:
				var last := m.floor_h(d[0] + k, d[1] - 60.0)
				for i in 40:
					var h := m.floor_h(d[0] + k, d[1] - 60.0 + (i + 1) * 9.0)
					smooth = smooth and h <= last + 0.01 and last - h < 9.0
					last = h
				smooth = smooth and is_equal_approx(m.floor_h(d[0] + k, d[1] - 60.0) - last, step)
		T.check("relief temple %d: every flight of stairs leads one step down, without a jump over its whole width" % sd, flights > 0 and smooth, "%d flights" % flights)
		var holes_ok := not (G["panes"] as Array).is_empty()
		for v in G["voids"]:
			holes_ok = holes_ok and m.blocked((v[0] + v[2]) * 0.5, (v[1] + v[3]) * 0.5, 10.0)
		T.check("relief temple %d: one walks over the gratings, never into a hole of the cistern" % sd, holes_ok and not (G["voids"] as Array).is_empty())

func test_isles() -> void:
	for sd in [1, 2, 3, 4]:
		var s := _gen("schrein", sd)
		var m := s.map
		var G: Dictionary = m.data["gen"]
		var bed: PackedFloat32Array = m.data["map"]["relief"]["bed"]
		var mid := MapGen.SIZE * 0.5
		T.check("relief isles %d: the zone in the middle is water nobody walks in" % sd, m.blocked(mid, mid, 20.0) and MapRelief.at(bed, mid + 700.0, mid - 700.0) < -100.0 or not (G["isles"] as Array).is_empty() and m.blocked(mid, mid, 20.0))
		T.check("relief isles %d: eight causeways close the ring" % sd, (G["doors"] as Array).size() == 8)
		var level := true
		for d in G["doors"]:
			for i in 21:
				var u := (i - 10) * 24.0
				var x: float = d[0] + (u if d[2] else 0.0)
				var y: float = d[1] + (0.0 if d[2] else u)
				level = level and absf(m.floor_h(x, y) - MapIsles.TOP) < 1.0 and not m.blocked(x, y, 20.0) and m.is_dry(x, y)
		T.check("relief isles %d: one walks dry and level over every causeway" % sd, level)
		var c := m.hall.get_center()
		T.check("relief isles %d: the court of the boss is flat" % sd, is_equal_approx(m.floor_h(m.hall.end.x + 60.0, c.y), 0.0) and is_equal_approx(m.floor_h(c.x, c.y), m.hall_h))
		var deep := 0
		var wet := 0
		var dry := 0
		for i in 60:
			for j in 60:
				var x := 200.0 + i * 110.0
				var y := 200.0 + j * 110.0
				if m.blocked(x, y, 20.0):
					continue
				if MapRelief.at(bed, x, y) < -45.0 and not _on_deck(G["doors"], x, y):
					deep += 1
				if m.is_dry(x, y):
					dry += 1
				else:
					wet += 1
		T.check("relief isles %d: nobody stands over deep water, the islands have shores and dry backs" % sd, deep == 0 and dry > wet and wet > 100, "%d deep, %d wet, %d dry" % [deep, wet, dry])
		var ways := true
		for e in G["paths"]:
			for t in [0.0, 0.25, 0.5, 0.75, 1.0]:
				ways = ways and not m.blocked(lerpf(e[0], e[2], t), lerpf(e[1], e[3], t), 20.0)
		T.check("relief isles %d: no bay cuts a way" % sd, ways and (G["paths"] as Array).size() > 20)
		T.check("relief isles %d: the way down and the places of the run find room" % sd, (G["portal"] as Array).size() == 2 and (G["sites"] as Array).size() >= 10 and (G["events"] as Array).size() >= 3, "%d sites, %d events" % [(G["sites"] as Array).size(), (G["events"] as Array).size()])

func test_ridge() -> void:
	for sd in [1, 2, 3, 4]:
		var s := _gen("nebelgrat", sd)
		var m := s.map
		var G: Dictionary = m.data["gen"]
		var bed: PackedFloat32Array = m.data["map"]["relief"]["bed"]
		var x := m.start.x
		T.check("relief ridge %d: three rows, each a step lower" % sd, absf(m.floor_h(x, 3456.0) + MapRidge.STEP) < 1.0 and absf(m.floor_h(x, 5700.0) + 2.0 * MapRidge.STEP) < 1.0)
		T.check("relief ridge %d: the court of the boss is flat" % sd, is_equal_approx(m.floor_h(m.hall.get_center().x, m.hall.end.y + 40.0), 0.0))
		var bridges := 0
		var fine := true
		var deep := true
		for d in G["doors"]:
			if d[2]:
				continue
			bridges += 1
			for i in 25:
				var y: float = d[1] + (i - 12) * 24.0
				var rise := absf(m.floor_h(d[0], y + 12.0) - m.floor_h(d[0], y - 12.0)) / 24.0
				fine = fine and rise < 0.3 and not m.blocked(d[0], y, 20.0)
			deep = deep and MapRelief.at(bed, d[0], d[1]) < -400.0
		T.check("relief ridge %d: three bridges climb softly over the clouds" % sd, bridges == 3 and fine and deep, "%d bridges" % bridges)
		var over := 0
		for i in 60:
			for j in 60:
				var px := 210.0 + i * 110.0
				var py := 210.0 + j * 110.0
				if m.blocked(px, py, 20.0) or MapRelief.at(bed, px, py) > m.floor_h(px, py) - 60.0:
					continue
				var on := false
				for d in G["doors"]:
					on = on or (not d[2] and absf(px - d[0]) < 200.0 and absf(py - d[1]) < 260.0)
				if not on:
					over += 1
		T.check("relief ridge %d: nobody stands over the depth" % sd, over == 0, "%d places" % over)
		var ways := true
		for e in G["paths"]:
			for t in [0.0, 0.25, 0.5, 0.75, 1.0]:
				ways = ways and not m.blocked(lerpf(e[0], e[2], t), lerpf(e[1], e[3], t), 20.0)
		T.check("relief ridge %d: no broken rock cuts a way" % sd, ways)
		T.check("relief ridge %d: the way down and the places of the run find room" % sd, (G["portal"] as Array).size() == 2 and (G["sites"] as Array).size() >= 10 and (G["events"] as Array).size() >= 3)

func _on_deck(doors: Array, x: float, y: float) -> bool:
	for d in doors:
		if absf((x if d[2] else y) - (d[0] if d[2] else d[1])) < 300.0 and absf((y if d[2] else x) - (d[1] if d[2] else d[0])) < 200.0:
			return true
	return false

func test_flat_worlds() -> void:
	var s := _gen("goldstadt")
	T.check("relief: a world without heights stays flat outside its hall", s.map.relief.is_empty() and is_equal_approx(s.map.floor_h(s.map.start.x, s.map.start.y), 0.0))
