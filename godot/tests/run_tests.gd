extends SceneTree
## Tests of the game logic without a window:
##   Godot_v4.8-stable_win64_console.exe --headless --path godot -s res://tests/run_tests.gd
## Every check prints PASS or FAIL; the last line counts them. Exit code 1 on any FAIL.

const STAGE := "res://assets/world/schrein/stage.json"

var passed := 0
var failed := 0

func check(name: String, ok: bool, detail: String = "") -> void:
	if ok:
		passed += 1
		print("PASS ", name)
	else:
		failed += 1
		print("FAIL ", name, " : ", detail)

func near(a: float, b: float, eps: float = 0.01) -> bool:
	return absf(a - b) <= eps

func fresh(seed_value: int = 1) -> Sim:
	var s := Sim.new(STAGE, seed_value)
	s.fireball.enabled = false
	return s

func _init() -> void:
	test_units()
	test_walk_and_roll()
	test_walls()
	test_heavy()
	test_fireball()
	test_horde()
	test_determinism()
	print("GODOT TESTS: %d PASS, %d FAIL" % [passed, failed])
	quit(1 if failed > 0 else 0)

func test_units() -> void:
	check("units: direction east", near(U.pdir(0, 0, 10, 0), 0.0))
	check("units: direction north is 90", near(U.pdir(0, 0, 0, -10), 90.0))
	check("units: angle difference", near(U.adiff(10, 350), 20.0) and near(U.adiff(350, 10), -20.0))
	check("units: round half to even", U.gm_round(2.5) == 2 and U.gm_round(3.5) == 4 and U.gm_round(129.3088) == 129)
	check("units: lengthdir", near(U.ldx(10, 90), 0.0, 0.001) and near(U.ldy(10, 90), -10.0, 0.001))

func test_walk_and_roll() -> void:
	var s := fresh()
	var x0 := s.hero.x
	for i in 60:
		s.step({"mx": 1.0, "my": 0.0})
	check("hero: 3.4 units per step", near(s.hero.x - x0, 204.0, 0.05), "moved %f" % (s.hero.x - x0))
	s = fresh()
	x0 = s.hero.x
	s.step({"mx": 1.0, "my": 0.0, "dodge": true})
	for i in 30:
		s.step({})
	var rolled := s.hero.x - x0
	check("hero: roll covers about 82 units", rolled > 80.0 and rolled < 86.0, "rolled %f" % rolled)
	s.step({"mx": 1.0, "my": 0.0, "dodge": true})
	check("hero: roll has a cooldown of 1.1 s", s.hero.dodge_timer <= 0.0, "second roll after 0.5 s started")
	for i in 40:
		s.step({})
	s.step({"mx": 1.0, "my": 0.0, "dodge": true})
	check("hero: roll ready again after the cooldown", s.hero.dodge_timer > 0.0)
	check("hero: no damage while rolling", not s.hero.receive(s, 10.0, 0, 0))

func test_walls() -> void:
	var s := fresh()
	# straight north from the start: through the south gate into the hall
	for i in 260:
		s.step({"mx": 0.0, "my": -1.0})
	check("world: the gate lets her into the hall", s.map.is_dry(s.hero.x, s.hero.y), "y %f" % s.hero.y)
	s = fresh()
	s.hero.x = s.map.start.x + 300.0
	var y0 := s.hero.y
	for i in 260:
		s.step({"mx": 0.0, "my": -1.0})
	check("world: the parapet beside the gate blocks", not s.map.is_dry(s.hero.x, s.hero.y) and s.hero.y < y0, "y %f" % s.hero.y)
	check("world: floor of the hall is raised", s.map.floor_h(s.map.hall.get_center().x, s.map.hall.end.y - 20.0) > 10.0)

func test_heavy() -> void:
	var s := fresh()
	var e := s.horde.spawn(s.hero.x + 80.0, s.hero.y)
	s.horde.speed[e] = 0.0
	s.horde.hp[e] = 1000.0
	var hit_tick := -1
	var swings: Array = []
	var starts: Array = []
	var last_clock := 999.0
	for i in 200:
		s.step({})
		if s.heavy.on and s.heavy.clock < last_clock:
			starts.append(s.tick)
		last_clock = s.heavy.clock if s.heavy.on else 999.0
		for ev in s.take_events():
			if ev["t"] == "heavy_hit" and hit_tick < 0:
				hit_tick = s.tick
			if ev["t"] == "heavy_swing":
				swings.append(ev["k"])
	check("heavy: first hit starts at once", starts.size() > 0 and starts[0] == 1, str(starts))
	check("heavy: the cut lands after the wind-up of 26 steps", hit_tick >= 27 and hit_tick <= 33, "tick %d" % hit_tick)
	check("heavy: damage 43 per hit", near(1000.0 - s.horde.hp[0], 43.0 * swings.size(), 0.01) or near(1000.0 - s.horde.hp[0], 43.0 * (swings.size() - 1), 0.01), "lost %f after %d swings" % [1000.0 - s.horde.hp[0], swings.size()])
	check("heavy: combo 1 plays cut, thrust, fan", swings.size() >= 3 and swings[0] == 1 and swings[1] == 2 and swings[2] == 3, str(swings))
	check("heavy: about one hit per second", starts.size() >= 3 and starts[1] - starts[0] >= 60 and starts[1] - starts[0] <= 68, str(starts))
	# an enemy behind her is not hit by the cut in front
	s = fresh()
	var front := s.horde.spawn(s.hero.x + 80.0, s.hero.y)
	var back := s.horde.spawn(s.hero.x - 100.0, s.hero.y)
	for j in [front, back]:
		s.horde.speed[j] = 0.0
		s.horde.hp[j] = 1000.0
	for i in 40:
		s.step({})
	var fi := s.horde.index_of(1)
	var bi := s.horde.index_of(2)
	check("heavy: the arc hits in front only", s.horde.hp[fi] < 1000.0 and near(s.horde.hp[bi], 1000.0), "front %f back %f" % [s.horde.hp[fi], s.horde.hp[bi]])

func test_fireball() -> void:
	var s := Sim.new(STAGE, 1)
	check("fireball: damage 129 on rank 1", near(s.fireball.damage_value(s.hero), 129.0))
	s.fireball.cooldown = 0.0
	var a := s.horde.spawn(s.hero.x + 300.0, s.hero.y)
	var b := s.horde.spawn(s.hero.x + 300.0, s.hero.y + 50.0)
	var c := s.horde.spawn(s.hero.x + 300.0, s.hero.y + 200.0)
	for j in [a, b, c]:
		s.horde.speed[j] = 0.0
		s.horde.hp[j] = 1000.0
	var cast_tick := -1
	var boom_tick := -1
	var boom: Dictionary = {}
	for i in 80:
		s.step({})
		for ev in s.take_events():
			if ev["t"] == "fireball_cast" and cast_tick < 0:
				cast_tick = s.tick
			if ev["t"] == "fireball_explode" and boom_tick < 0:
				boom_tick = s.tick
				boom = ev
	check("fireball: cast on the first ready step", cast_tick == 1, "tick %d" % cast_tick)
	check("fireball: flies 11 units per step", boom_tick - cast_tick >= 23 and boom_tick - cast_tick <= 30, "flight %d steps" % (boom_tick - cast_tick))
	var ia := s.horde.index_of(1)
	var ib := s.horde.index_of(2)
	var ic := s.horde.index_of(3)
	check("fireball: explosion hits within radius 72", s.horde.hp[ia] < 1000.0 and s.horde.hp[ib] < 1000.0, "a %f b %f" % [s.horde.hp[ia], s.horde.hp[ib]])
	check("fireball: nothing outside the radius", near(s.horde.hp[ic], 1000.0), "c %f" % s.horde.hp[ic])
	check("fireball: sets enemies on fire", s.horde.burn_time[ia] > 0.0)
	check("fireball: cooldown 90 steps", s.fireball.cooldown > 0.0 and s.fireball.cooldown <= 90.0)
	check("fireball: explosion knows the ground", boom.has("dry") and boom["dry"] == false)

func test_horde() -> void:
	var s := fresh(3)
	s.horde.target_count = 30
	var min_d := 99999.0
	var hit := false
	for i in 1500:
		s.step({})
		for ev in s.take_events():
			if ev["t"] == "hero_hit":
				hit = true
	check("horde: the stage fills to 30 enemies or the Samurai keeps cutting", s.horde.count >= 20 or s.kills > 5, "count %d kills %d" % [s.horde.count, s.kills])
	check("horde: enemies fall to the blade", s.kills > 0, "kills %d" % s.kills)
	var inside := 0
	for i in s.horde.count:
		if s.map.blocked(s.horde.x[i], s.horde.y[i], 2.0):
			inside += 1
		for j in range(i + 1, s.horde.count):
			min_d = minf(min_d, U.pdist(s.horde.x[i], s.horde.y[i], s.horde.x[j], s.horde.y[j]))
	check("horde: nobody stands inside a wall", inside == 0, "%d inside" % inside)
	check("horde: enemies keep room between each other", min_d > 6.0, "closest pair %f" % min_d)
	check("horde: enemies reach and strike her", hit)

func test_determinism() -> void:
	var h: Array = []
	for run in 3:
		var s := Sim.new(STAGE, 7 if run < 2 else 8)
		s.horde.target_count = 30
		for i in 900:
			var a := float(i) * 0.02
			s.step({"mx": cos(a), "my": sin(a), "dodge": i % 200 == 150})
		h.append(s.state_hash())
	check("logic: same seed, same run", h[0] == h[1], "%d vs %d" % [h[0], h[1]])
	check("logic: another seed, another run", h[0] != h[2])
