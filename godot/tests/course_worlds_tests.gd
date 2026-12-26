extends RefCounted
## The course (course_tests) in all nine levels with all their bosses and on the generated maps of all six worlds: room in
## the boss place for her, the boss and the portal, locked in during the fight, the way back to the map free after it.
## Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_levels()
	test_worlds()

## A quiet run `before` seconds before the jump of slot (1, 3, 5).
func _run(lv: int = Campaign.DEFAULT, slot: int = 1, before: float = 0.0, gen: bool = false, run_seed: int = 1) -> Sim:
	var s := Sim.new(lv, run_seed)
	s.abilities.enabled = false
	s.population.on = false
	s.foe_packs.on = false
	s.test_no_death = true
	if gen:
		s.use_gen(1 + slot / 2)
	s.time = Bosses.SLOTS[slot] - before
	s.bosses.next_slot = slot
	return s

func _until(s: Sim, phase: String, steps: int = 1200) -> bool:
	for n in steps:
		if s.course.phase == phase:
			return true
		s.step({})
	return s.course.phase == phase

func _beat(s: Sim) -> void:
	var i := s.horde.index_of(s.course.hid)
	if i >= 0:
		s.horde.hp[i] = 0.0

## Every boss of every level in its boss place (floor plan): room for her, the boss and the portal.
func test_levels() -> void:
	for lv in Campaign.LEVELS.size():
		var bad := []
		for slot in [1, 3, 5]:
			var s := _run(lv, slot)
			var ok := _until(s, "fight")
			var b := s.bosses.lead()
			var key: String = Campaign.LEVELS[lv]["bosses"][slot / 2]
			ok = ok and not b.is_empty() and b["key"] == key and _open_at(s, s.course.spot, Hero.BODY_R)
			var bp := Vector2(b.get("x", 0.0), b.get("y", 0.0))
			var d := bp.distance_to(s.course.spot)
			ok = ok and s.map.hall.has_point(bp) and d > 150.0 and d < 420.0
			_beat(s)
			ok = ok and _until(s, "won", 900)
			for n in 110:
				s.step({"choose": 0})
			var p := s.course.portal
			ok = ok and p != Vector2.INF and _open_at(s, p, 40.0) and s.map.hall.has_point(p)
			if not ok:
				bad.append([key, slot, s.course.phase, d, p])
		T.check("course level %d: all three bosses fight in the boss place, the portal finds room" % (lv + 1), bad.is_empty(), str(bad))

func _open_at(s: Sim, p: Vector2, r: float) -> bool:
	return not s.map.blocked(p.x, p.y, r)

## The generated maps of the six worlds: jump, gates, victory, portal and the next stage; from the boss place the way
## to the start is free once the gates are open.
func test_worlds() -> void:
	for lv in 6:
		var s := _run(lv, 1, 0.0, true, 3 + lv)
		var w := s.map.world
		var start := Vector2(s.map.start.x, s.map.start.y)
		var ok := _until(s, "fight")
		var shut := s.course.gates.size()
		var locked := not _way(s, s.course.spot, start)
		_beat(s)
		ok = ok and _until(s, "won", 900)
		for n in 110:
			s.step({"choose": 0})
		var free := _way(s, s.course.spot, start) and _way(s, s.course.spot, s.course.portal)
		var look: bool = s.course.gates[s.course.show_gate]["side"] == 2
		s.hero.x = s.course.portal.x
		s.hero.y = s.course.portal.y
		ok = ok and _until(s, "open", 600) and s.stage == 2
		T.check("course %s: locked in, then the way to the map and the portal is free, then stage 2" % w, ok and shut >= 4 and locked and free and look,
			"%s locked %s free %s north %s stage %d" % [s.course.phase, locked, free, look, s.stage])

## Is there a way on foot from a to b (the cells of Nav)?
func _way(s: Sim, a: Vector2, b: Vector2) -> bool:
	var N := s.nav
	var seen := PackedByteArray()
	seen.resize(N.cols * N.rows)
	var at := func(p: Vector2) -> int: return clampi(int(p.y / Nav.CELL), 0, N.rows - 1) * N.cols + clampi(int(p.x / Nav.CELL), 0, N.cols - 1)
	var goal: int = at.call(b)
	var q: Array[int] = [at.call(a)]
	seen[q[0]] = 1
	var i := 0
	while i < q.size():
		var cell := q[i]
		i += 1
		if cell == goal or absi(cell - goal) == 1 or absi(cell - goal) == N.cols:
			return true
		for d in [-1, 1, -N.cols, N.cols]:
			var nb: int = cell + d
			if nb >= 0 and nb < seen.size() and seen[nb] == 0 and N.block[nb] == 0:
				seen[nb] = 1
				q.append(nb)
	return false
