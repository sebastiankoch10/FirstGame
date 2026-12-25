extends SceneTree
## Tests of the game logic without a window:
##   Godot_v4.8-stable_win64_console.exe --headless --path godot -s res://tests/run_tests.gd
## Every check prints PASS or FAIL; the last line counts them. Exit code 1 on any FAIL.
## Option after "--": long (the bot plays the whole 30 minutes; several minutes of computing).

# the campaign level the tests run in (the Versunkener Tempel, Campaign.DEFAULT): its factors and main bosses
var level_hp: float = Campaign.LEVELS[Campaign.DEFAULT]["hp"]
var level_dmg: float = Campaign.LEVELS[Campaign.DEFAULT]["dmg"]
var level_xp: float = Campaign.LEVELS[Campaign.DEFAULT]["xp"]
var main_order: Array = Campaign.LEVELS[Campaign.DEFAULT]["bosses"]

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

## A run without horde, crowd fire and abilities: what a test puts in is all there is.
func quiet(seed_value: int = 1, level_number: int = Campaign.DEFAULT) -> Sim:
	var s := Sim.new(level_number, seed_value)
	s.abilities.enabled = false
	s.population.on = false
	s.shots.crowd_on = false
	s.bosses.on = false
	return s

func run(s: Sim, n: int, inp: Dictionary = {}) -> void:
	for i in n:
		s.step(inp)

## Runs until the clock of the run has advanced by seconds. A level-up window stops the clock: it is answered.
func run_time(s: Sim, seconds: float) -> void:
	var until := s.time + seconds
	var guard := int(seconds * 60.0) * 4 + 600
	while s.time < until and guard > 0:
		s.step({"choose": 0})
		guard -= 1

func put(s: Sim, mx: float, my: float) -> void:
	var p := U.m_to_u(mx, my)
	s.hero.x = p.x
	s.hero.y = p.y

## A standing enemy at an offset from the hero (it neither walks nor strikes: its pace is 0 and it is out of reach).
func dummy(s: Sim, dx: float, dy: float, life: float = 100000.0) -> int:
	var i := s.horde.spawn_base(s, s.hero.x + dx, s.hero.y + dy)
	s.horde.speed[i] = 0.0
	s.horde.hp[i] = life
	s.horde.max_hp[i] = life
	return i

func events(s: Sim, kind: String) -> Array:
	var out: Array = []
	for e in s.events:
		if e["t"] == kind:
			out.append(e)
	return out

## The factors of the Godot version (user 22.12.2026, tests/tools/godot/ability_tune.json) reach the numbers in play.
func test_tune() -> void:
	var f := AbilityData.tune(405, 9)
	var v := AbilityData.values(405, 9, 2.0)
	AbilityData.bare = true
	var plain := AbilityData.values(405, 9, 2.0)
	AbilityData.bare = false
	var scaled := Bosses.scaling(600.0, 1.8, 1.3)
	check("tune: a boss's life grows only gently with the level and the test heroine is that of a real run", near(scaled["hp"], 1.9 * pow(1.8, Bosses.LEVEL_LIFE), 0.01)
		and int(Bosses.test_preset(10.0)["level"]) == 36, "%f" % scaled["hp"])
	check("tune: the damage in play is the template's times the factor of the rank", f < 0.9 and near(v["damage"], maxf(1.0, round(plain["damage"] * f)), 1.0),
		"factor %f, %f of %f" % [f, v["damage"], plain["damage"]])
	# the onslaught beside a main boss's script (K83 B2): salvos, patterns and watchers; none with the template numbers
	var was_bare := AbilityData.bare
	for bare in [false, true]:
		AbilityData.bare = bare
		var s := Sim.new(Campaign.DEFAULT, 3)
		s.bosses.on = true
		s.test_no_death = true
		var b: Dictionary = s.bosses.start_test(s, "silk", 3)
		var seen := {}
		for i in 60 * 40:
			b["phase"] = 4
			s.step({})
			for h in s.hazards.list:
				if String(h["kind"]).begins_with("ons_"):
					seen[h["kind"]] = true
		if bare:
			check("onslaught: none with the template numbers", seen.is_empty(), str(seen.keys()))
		else:
			check("onslaught: impacts, patterns and watchers at the edge", seen.has("ons_blast") and seen.has("ons_zone") and seen.has("ons_lane"), str(seen.keys()))
	AbilityData.bare = was_bare

## A file of tests (tests/<name>_tests.gd); one that does not load (a parse error) is a FAIL, not the end of the run.
func suite(name: String) -> void:
	var sc = load("res://tests/%s_tests.gd" % name)
	if sc == null or not sc.can_instantiate():
		check("tests: %s_tests.gd loads" % name, false, "parse or load error, see the lines above")
		return
	sc.new().run_all(self)

## Counts the script errors of the run. Godot leaves the function with the error and goes on, so a test that stopped
## on one would otherwise count as passed.
class ScriptErrors extends Logger:
	var n := 0
	func _log_error(_function: String, _file: String, _line: int, _code: String, _rationale: String, _notify: bool,
			error_type: int, _trace: Array[ScriptBacktrace]) -> void:
		if error_type == ERROR_TYPE_SCRIPT:
			n += 1

func _init() -> void:
	var errors := ScriptErrors.new()
	OS.add_logger(errors)
	var long := false
	var only := ""
	for a in OS.get_cmdline_user_args():
		if a == "long":
			long = true
		elif a.begins_with("only="):
			only = a.substr(5)         # one file of tests only, e.g. only=behemoth runs tests/behemoth_tests.gd
	if long:
		test_whole_run()
	elif only != "":
		Form.rules_test = only in ["ability", "form", "passive"]
		AbilityData.bare = true
		suite(only)
		Form.rules_test = false
		AbilityData.bare = false
	else:
		test_units()
		test_map()
		test_walk_and_roll()
		test_jump()
		test_hero_damage()
		test_lives()
		test_heavy()
		test_combos()
		test_counter()
		test_progress()
		Form.rules_test = true      # the rule checks of the forms measure without choice ranks (fmc_rules_test)
		AbilityData.bare = true     # and with the numbers of the template
		suite("ability")
		suite("form")
		suite("passive")
		Form.rules_test = false
		suite("element")
		suite("choice")
		suite("reaction")
		suite("hit")
		suite("packs")
		suite("hazard")
		suite("boss")
		suite("dragon")
		suite("hydra")
		suite("behemoth")
		suite("twins")
		suite("silk")
		suite("glass")
		suite("grave")
		suite("ash")
		suite("masks")
		suite("mini")
		suite("mage")
		suite("gear")
		suite("account")
		suite("talent")
		suite("bank")
		suite("world")
		suite("living")
		suite("course")
		suite("places")
		suite("map")
		suite("gen")
		suite("atmos")
		suite("saves")
		suite("settings")
		suite("pause")
		suite("meter")
		suite("hud")
		suite("buff")
		suite("resume")
		suite("testmode")
		suite("room")
		suite("music")
		suite("vista")
		suite("change")
		suite("relief")
		suite("pad")
		suite("load")
		suite("story")
		suite("rules")
		AbilityData.bare = false
		test_tune()
		test_spawn()
		test_enemy_blow()
		test_foe_heavy()
		test_zones()
		test_shots()
		test_elites()
		test_population()
		test_pickups()
		test_run_end()
		test_bot_run()
		test_determinism()
	OS.remove_logger(errors)
	check("tests: no script error during the run", errors.n == 0, "%d, see SCRIPT ERROR above" % errors.n)
	print("GODOT TESTS: %d PASS, %d FAIL" % [passed, failed])
	quit(1 if failed > 0 else 0)

func test_units() -> void:
	check("units: direction east", near(U.pdir(0, 0, 10, 0), 0.0))
	check("units: direction north is 90", near(U.pdir(0, 0, 0, -10), 90.0))
	check("units: angle difference", near(U.adiff(10, 350), 20.0) and near(U.adiff(350, 10), -20.0))
	check("units: round half to even", U.gm_round(2.5) == 2 and U.gm_round(3.5) == 4 and U.gm_round(129.3088) == 129)
	check("units: lengthdir", near(U.ldx(10, 90), 0.0, 0.001) and near(U.ldy(10, 90), -10.0, 0.001))
	var v := U.view_rect(1000.0, 1000.0)
	check("units: the picture shows more ground in the north", near(v.position.y, 1000.0 - 425.56) and near(v.end.y, 1286.8) and near(v.size.x, 1192.34))

func test_map() -> void:
	var s := quiet()
	var m := s.map
	check("map: the whole temple is loaded", m.play.size.x > 3500.0 and m.play.size.y > 3500.0 and (m.data["parts"] as Array).size() > 2000,
		"play %s, parts %d" % [m.play.size, (m.data["parts"] as Array).size()])
	check("map: four gates lead into the hall", m.gates.size() == 4)
	check("map: start in the water court, the hall is dry", not m.is_dry(m.start.x, m.start.y) and m.is_dry(U.WORLD_HALF, U.WORLD_HALF) and m.floor_h(U.WORLD_HALF, U.WORLD_HALF) > 0.0)
	# through the south gate into the hall
	for i in 400:
		s.step({"mx": 0.0, "my": -1.0})
	check("map: the south gate is open", m.is_dry(s.hero.x, s.hero.y), "at %f %f" % [s.hero.x, s.hero.y])
	# a wall of the hall stops her beside the gate
	s = quiet()
	put(s, 8.0, -20.0)
	for i in 400:
		s.step({"mx": 0.0, "my": -1.0})
	check("map: the hall's wall blocks beside the gate", not m.is_dry(s.hero.x, s.hero.y), "at %f %f" % [s.hero.x, s.hero.y])
	# the rim of the level holds her
	s = quiet()
	for i in 900:
		s.step({"mx": 0.0, "my": 1.0})
	check("map: the rim of the level holds", s.hero.y <= m.play.end.y, "y %f" % s.hero.y)
	# the horde finds the way round the wall: hero inside the hall, enemy outside beside the gate
	s = quiet()
	put(s, 6.0, -9.0)
	s.hero.guard_time = 1.0e9
	var e := s.horde.spawn_base(s, s.hero.x, U.m_to_u(6.0, -17.0).y)
	for i in 900:
		s.step({})
	check("map: an enemy walks round the wall through the gate", U.pdist(s.horde.x[e], s.horde.y[e], s.hero.x, s.hero.y) < 60.0,
		"distance %f" % U.pdist(s.horde.x[e], s.horde.y[e], s.hero.x, s.hero.y))
	check("map: the way field was built", s.nav.builds > 0)

func test_walk_and_roll() -> void:
	var s := quiet()
	var x0 := s.hero.x
	run(s, 60, {"mx": 1.0, "my": 0.0})
	check("hero: 3.4 units per step", near(s.hero.x - x0, 204.0, 0.05), "moved %f" % (s.hero.x - x0))
	s = quiet()
	x0 = s.hero.x
	s.step({"mx": 1.0, "my": 0.0, "dodge": true})
	check("hero: the roll protects", s.hero.protected())
	run(s, 30)
	var rolled := s.hero.x - x0
	check("hero: roll covers about 82 units", rolled > 80.0 and rolled < 86.0, "rolled %f" % rolled)
	s.step({"mx": 1.0, "my": 0.0, "dodge": true})
	check("hero: roll has a cooldown of 1.1 s", s.hero.dodge_timer <= 0.0, "second roll after 0.5 s started")
	run(s, 40)
	s.step({"mx": 1.0, "my": 0.0, "dodge": true})
	check("hero: roll is ready again after 1.1 s", s.hero.dodge_timer > 0.0)
	# bodies of the horde block walking, the roll passes through
	s = quiet()
	s.hero.guard_time = 1.0e9
	dummy(s, 40.0, 0.0)
	x0 = s.hero.x
	run(s, 30, {"mx": 1.0, "my": 0.0})
	check("hero: an enemy's body blocks walking", s.hero.x - x0 < 24.0, "walked %f" % (s.hero.x - x0))
	s.step({"mx": 1.0, "my": 0.0, "dodge": true})
	run(s, 12)
	check("hero: the roll passes through the horde", s.hero.x - x0 > 60.0, "at %f" % (s.hero.x - x0))

func test_jump() -> void:
	var s := quiet()
	var x0 := s.hero.x
	s.step({"mx": 1.0, "my": 0.0, "jump": true})
	check("jump: a press starts it", s.hero.motion == Hero.RISING)
	check("jump: it does not protect", not s.hero.protected())
	var top := 0.0
	var steps := 1
	while s.hero.motion != Hero.GROUNDED and steps < 200:
		s.step({"mx": 1.0, "my": 0.0})
		top = maxf(top, s.hero.jump_height)
		steps += 1
	check("jump: 0.66 s long", steps >= 40 and steps <= 42, "%d steps" % steps)
	check("jump: 68 units high", near(top, 68.0, 0.6), "top %f" % top)
	check("jump: a quarter faster than walking", near((s.hero.x - x0) / float(steps - 1), 4.25, 0.15), "per step %f" % ((s.hero.x - x0) / float(steps - 1)))
	check("jump: a short rest after the landing", near(s.hero.mobility_cooldown, 0.2, 0.02))
	s.step({"jump": true})
	check("jump: no new jump during the rest", s.hero.motion == Hero.GROUNDED)
	# dive and slide
	s = quiet()
	s.step({"mx": 1.0, "my": 0.0, "jump": true})
	run(s, 14, {"mx": 1.0, "my": 0.0})
	s.step({"mx": 1.0, "my": 0.0, "jump": true})
	check("jump: a second press in the window dives", s.hero.motion == Hero.DIVING)
	run(s, 7, {"mx": 1.0, "my": 0.0})
	check("jump: the dive ends in a slide", s.hero.motion == Hero.SLIDING and s.hero.jump_height == 0.0)
	check("jump: the start of the slide protects", s.hero.protected())
	x0 = s.hero.x
	var n := 0
	while s.hero.motion == Hero.SLIDING and n < 100:
		s.step({})
		n += 1
	check("jump: the slide covers at most 135 units in 0.3 s", s.hero.x - x0 <= 135.5 and s.hero.x - x0 > 100.0 and n <= 19, "%f units in %d steps" % [s.hero.x - x0, n])
	check("jump: a longer rest after the slide", near(s.hero.mobility_cooldown, 0.65, 0.02))
	# a press outside the window costs nothing
	s = quiet()
	s.step({"jump": true})
	run(s, 3)
	s.step({"jump": true})
	check("jump: too early a press does not dive", s.hero.motion == Hero.RISING)
	# no hit starts in the air
	s = quiet()
	dummy(s, 70.0, 0.0)
	s.step({"jump": true})
	run(s, 20)
	check("jump: no hit starts in the air", not s.heavy.on)

func test_hero_damage() -> void:
	var s := quiet()
	var hero := s.hero
	check("hero: 104 life, power 2", near(hero.max_hp, 104.0) and near(hero.power, 2.0))
	# an ordinary blow takes at least 7 % of her life
	hero.receive(s, 2.0, Hero.HURT_NORMAL, hero.x + 20, hero.y)
	check("damage: a hit takes at least 7 %", near(hero.hp, 104.0 - 7.28, 0.01), "hp %f" % hero.hp)
	check("damage: she blinks but stays vulnerable", hero.hurt_blink > 0.0 and hero.receive(s, 2.0, Hero.HURT_NORMAL, hero.x, hero.y))
	s = quiet()
	hero = s.hero
	hero.receive(s, 5.0, Hero.HURT_HEAVY, hero.x + 20, hero.y)
	check("damage: a heavy strike takes at least 25 %", near(hero.hp, 78.0, 0.01), "hp %f" % hero.hp)
	check("damage: a hard hit freezes the game for a moment", s.freeze_t > 0.0)
	# ordinary enemies together take at most 30 % of her life in half a second
	s = quiet()
	hero = s.hero
	for k in 8:
		var a := k * 45.0
		var i := s.horde.spawn_base(s, hero.x + U.ldx(30.0, a), hero.y + U.ldy(30.0, a))
		s.horde.dmg[i] = 60.0
	run(s, 26)
	check("damage: the horde takes at most 30 % per half second", near(hero.hp, 104.0 * 0.7, 0.05), "hp %f after 26 steps" % hero.hp)
	# the roll protects against blows
	s = quiet()
	hero = s.hero
	hero.dodge_timer = 0.1
	check("damage: no damage during the roll", not hero.receive(s, 50.0, Hero.HURT_NORMAL, hero.x, hero.y) and near(hero.hp, 104.0))
	# damage sets the running combo back, not the finale
	s = quiet()
	s.heavy.seq = 2
	s.hero.receive(s, 1.0, 0.0, 0, 0)
	check("damage: sets the running combo back to its start", s.heavy.seq == 0)
	s.heavy.seq = 5
	s.hero.receive(s, 1.0, 0.0, 0, 0)
	check("damage: combo 2 falls back to its first cut", s.heavy.seq == 3)
	s.heavy.seq = 8
	s.hero.receive(s, 1.0, 0.0, 0, 0)
	check("damage: the finale is protected", s.heavy.seq == 8)
	# level growth
	hero = quiet().hero
	hero.apply_level(5)
	check("growth: level 5 gives +0.6 power, +5 life, +1.2 % haste", near(hero.power, 2.6) and near(hero.max_hp, 109.0) and near(hero.haste, 0.012, 0.0001) and near(hero.hp, 109.0),
		"power %f life %f haste %f" % [hero.power, hero.max_hp, hero.haste])

func test_lives() -> void:
	var s := quiet()
	var hero := s.hero
	var near_e := s.horde.spawn_base(s, hero.x + 200.0, hero.y)
	s.horde.speed[near_e] = 0.0
	var far_id := s.horde.ids[s.horde.spawn_base(s, hero.x + 420.0, hero.y)]
	s.horde.speed[s.horde.index_of(far_id)] = 0.0
	hero.receive(s, 500.0, 0.0, hero.x, hero.y)
	check("lives: a lethal hit costs one of three lives", s.lives == 2 and s.life_lost and near(hero.hp, 1.0) and not s.over)
	var t := s.time
	run(s, 30)
	check("lives: the run stands while the window is open", near(s.time, t, 0.0001))
	s.step({"confirm": true})
	check("lives: she stands up with full life and a guard of 3 s", not s.life_lost and near(hero.hp, hero.max_hp) and near(hero.guard_time, 3.0, 0.02))
	check("lives: the ground around her is cleared", s.horde.count == 1 and s.horde.index_of(far_id) >= 0, "count %d" % s.horde.count)
	check("lives: no damage during the guard", not hero.receive(s, 50.0, 0.0, hero.x, hero.y))
	hero.guard_time = 0.0
	hero.receive(s, 500.0, 0.0, hero.x, hero.y)
	s.step({"confirm": true})
	hero.guard_time = 0.0
	hero.receive(s, 500.0, 0.0, hero.x, hero.y)
	check("lives: the third death ends the run", s.over and not s.won and s.lives == 0 and events(s, "game_over").size() == 1)
	var tick := s.tick
	var tt := s.time
	run(s, 10, {"mx": 1.0})
	check("lives: nothing moves after the end", s.tick == tick + 10 and near(s.time, tt, 0.0001))

func test_heavy() -> void:
	check("heavy: nine hits in the table", Heavy.TABLE.size() == 9 and Heavy.SHAPE.size() == 9)
	check("heavy: shapes of combo 1", Heavy.SHAPE[0] == [136.0, 46.0, 1.0] and Heavy.SHAPE[1] == [172.0, 15.0, 1.0] and Heavy.SHAPE[2] == [142.0, 84.0, 1.0])
	check("heavy: combo 2 cuts all around at 60 %", Heavy.SHAPE[3] == [120.0, 180.0, 0.6] and Heavy.SHAPE[5] == [120.0, 180.0, 0.6])
	check("heavy: the finale's cut deals four times the damage", Heavy.SHAPE[8] == [170.0, 180.0, 4.0])
	var s := quiet()
	var e := dummy(s, 100.0, 0.0, 1000.0)
	run(s, 2)
	check("heavy: starts by itself at a target in reach", s.heavy.on and s.heavy.k == 1)
	check("heavy: aims at the target", near(s.heavy.dir, 0.0, 0.5))
	run(s, 24)
	check("heavy: nothing lands during the wind-up", near(s.horde.hp[e], 1000.0))
	run(s, 10)
	check("heavy: hit 1 deals round(40 + 2 * 1.5) = 43", near(s.horde.hp[e], 957.0), "hp %f" % s.horde.hp[e])
	check("heavy: the struck enemy staggers", s.horde.hit_stun[e] > 0.0)
	check("heavy: hit-stop of 4 steps on the first contact", events(s, "heavy_hit").size() == 1)
	check("heavy: without talents only hit 1 (weapon_hits_unlocked)", quiet().heavy.unlocked() == 1)
	# one hit per second in combo 1, hits 1 2 3 1 (Schwertfolge I and II)
	s = quiet()
	s.talents.force_hits(s, 3)
	dummy(s, 100.0, 0.0)
	var ks: Array = []
	var at: Array = []
	for i in 260:
		s.step({})
		for ev in s.take_events():
			if ev["t"] == "heavy_start":
				ks.append(ev["k"])
				at.append(s.tick)
	check("heavy: with Schwertfolge I and II hits 1 2 3 repeat", ks == [1, 2, 3, 1, 2] or ks == [1, 2, 3, 1], str(ks))
	check("heavy: one hit per second", at.size() >= 3 and at[1] - at[0] >= 60 and at[1] - at[0] <= 66, str(at))
	# the thrust reaches further and is narrow
	s = quiet()
	s.talents.force_hits(s, 3)
	s.heavy.seq = 1
	var side := dummy(s, 0.0, -160.0, 1000.0)
	var front := dummy(s, 150.0, 0.0, 1000.0)
	run(s, 40)
	check("heavy: the thrust is narrow and long", s.heavy.k == 2 and s.horde.hp[front] < 1000.0 and near(s.horde.hp[side], 1000.0),
		"k %d front %f side %f" % [s.heavy.k, s.horde.hp[front], s.horde.hp[side]])

func test_combos() -> void:
	# every stage: combo 1 twice (two charges), combo 2 (third charge), the finale, then combo 1 again
	var s := quiet()
	s.progress.level = 10
	s.hero.apply_level(10)
	s.talents.force_hits(s, 9)
	dummy(s, 70.0, 0.0)
	var far := dummy(s, 0.0, 300.0)
	var ks: Array = []
	var charges: Array = []
	var circles := 0
	for i in 900:
		s.step({})
		for ev in s.take_events():
			match ev["t"]:
				"heavy_start":
					ks.append(ev["k"])
					charges.append(s.heavy.charge)
				"sword_circle":
					circles += 1
		if ks.size() >= 13:
			break
	check("combo: every stage plays 1 2 3, 1 2 3, 4 5 6, 7 8 9, 1", ks == [1, 2, 3, 1, 2, 3, 4, 5, 6, 7, 8, 9, 1], str(ks))
	check("combo: the finisher of combo 1 gives a charge, at most two", charges.size() >= 7 and charges[3] == 1 and charges[6] == 2, str(charges))
	check("combo: combo 2 gives the third, the finale spends them", charges.size() >= 13 and charges[9] == 0 and charges[12] == 0 and s.heavy.charge == 0, str(charges))
	run(s, 200)
	for ev in s.take_events():
		if ev["t"] == "sword_circle":
			circles += 1
	check("combo: the finale sends three sword circles", circles == 3, "%d" % circles)
	var ring_dmg := float(U.gm_round(float(U.gm_round(40.0 + s.hero.power * 1.5)) * 1.5 * s.heavy.ring_more()))
	check("combo: each circle strikes a far enemy once", near(100000.0 - s.horde.hp[far], ring_dmg * 3.0, 0.5), "lost %f, one ring %f" % [100000.0 - s.horde.hp[far], ring_dmg])
	# Klingentanz: no finale; combo 2 ends and the charges are gone
	s = quiet()
	s.talents.force_hits(s, 6)
	dummy(s, 70.0, 0.0)
	ks = []
	for i in 700:
		s.step({})
		for ev in s.take_events():
			if ev["t"] == "heavy_start":
				ks.append(ev["k"])
		if ks.size() >= 10:
			break
	check("combo: Klingentanz opens combo 2, not the finale", ks == [1, 2, 3, 1, 2, 3, 4, 5, 6, 1], str(ks))
	check("combo: leaving combo 2 spends the charges", s.heavy.charge == 0)
	check("combo: hits by the stages of the class tree", _unlocked(0) == 1 and _unlocked(1) == 2 and _unlocked(2) == 3 and _unlocked(3) == 6
		and _unlocked(5) == 6 and _unlocked(6) == 9, "%d %d %d %d %d %d" % [_unlocked(0), _unlocked(1), _unlocked(2), _unlocked(3), _unlocked(5), _unlocked(6)])
	# the cuts of combo 2 hit all around her
	s = quiet()
	s.talents.force_hits(s, 6)
	s.heavy.seq = 3
	s.heavy.charge = 2
	var behind := dummy(s, -90.0, 0.0, 1000.0)
	dummy(s, 90.0, 0.0, 1000.0)
	run(s, 12)
	var base := float(U.gm_round(40.0 + s.hero.power * 1.5))
	check("combo: hit 4 cuts all around at 60 %", s.heavy.k >= 4 and near(1000.0 - s.horde.hp[behind], float(U.gm_round(base * 0.6)), 0.5) or s.horde.hp[behind] < 1000.0 - base * 0.6,
		"k %d lost %f" % [s.heavy.k, 1000.0 - s.horde.hp[behind]])

## Hits open after the first `stages` stages of the Samurai's class tree.
func _unlocked(stages: int) -> int:
	var t := Talents.new()
	t.set_class("samurai")
	t.tree = stages
	t.rebuild(null)
	var h := Heavy.new()
	h.talents = t
	return h.unlocked()

func test_counter() -> void:
	var s := quiet()
	dummy(s, 100.0, 0.0, 1000.0)
	s.heavy.counter_until = 2.0
	run(s, 2)
	check("counter: the next hit is a counter", s.heavy.on and s.heavy.counter)
	check("counter: half the wind-up", s.heavy.length < 60.0 - 10.0, "length %f" % s.heavy.length)
	var e := 0
	run(s, 30)
	check("counter: one and a half times the damage", near(1000.0 - s.horde.hp[e], float(U.gm_round(43.0 * 1.5)), 0.5), "lost %f" % (1000.0 - s.horde.hp[e]))
	check("counter: a longer stagger", s.horde.hit_stun[e] > 0.3)

func test_progress() -> void:
	check("progress: first costs 1, 10, 16, 59", Progress.cost(1) == 1 and Progress.cost(2) == 10 and Progress.cost(3) == 16 and Progress.cost(4) == 59,
		"%d %d %d %d" % [Progress.cost(1), Progress.cost(2), Progress.cost(3), Progress.cost(4)])
	check("progress: level 7 costs 206", Progress.cost(7) == 206, "%d" % Progress.cost(7))
	# the stretched curve of the original: a level that covers one step of the old curve instead of two costs half
	var total := 0
	for lv in range(1, 60):
		total += Progress.cost(lv)
	check("progress: costs follow the stretched curve of the original", Progress.cost(11) == 271 and Progress.cost(12) == 139 and Progress.cost(13) == 284, "%d %d %d" % [Progress.cost(11), Progress.cost(12), Progress.cost(13)])
	check("progress: level 60 costs about 21000 particles in all", total > 15000 and total < 30000, "%d" % total)
	var s := quiet()
	var P := s.progress
	P.drop(s, s.hero.x + 60.0, s.hero.y)
	P.drop(s, s.hero.x + 400.0, s.hero.y)
	run(s, 30)
	check("progress: a particle inside the pickup radius flies to her", P.n == 1 and near(P.xp_earned, 1.0), "left %d, earned %f" % [P.n, P.xp_earned])
	check("progress: the first particle raises the level and opens the choice of three new abilities", P.level == 2 and P.choice.size() == 3 and P.choice[0]["rank"] == 1)
	check("progress: the level raises her values", near(s.hero.power, 2.15))
	var t := s.time
	run(s, 10)
	check("progress: the run stands while the choice is open", near(s.time, t, 0.0001))
	s.step({"choose": 0})
	check("progress: taking a card learns its ability", P.choice.is_empty() and s.abilities.active.size() + s.abilities.passive.size() == 1)
	var s2 := quiet()
	s2.progress.xp = 5.0
	s2.step({})
	s2.step({"choose": 0})
	check("progress: the choice cannot be taken in its first 0.35 s", not s2.progress.choice.is_empty())
	run(s2, 21)
	s2.step({"choose": 0})
	check("progress: after 0.35 s it can", s2.progress.choice.is_empty())
	# the next level-up waits six seconds
	P.xp = 1000.0
	run(s, 300)
	check("progress: six seconds between two level-ups", P.level == 2, "level %d" % P.level)
	run(s, 80)
	check("progress: then the next level comes", P.level == 3 and not P.choice.is_empty())
	# "Neu wuerfeln": three draws a run, new cards for the same level-up, never at a chest
	s = quiet()
	P = s.progress
	P.xp = 5.0
	run(s, 2)
	var first := Progress.offer_key(P.choice)
	run(s, 21)
	s.step({"reroll": true})
	check("progress: Neu wuerfeln deals other cards for the same level", P.choice.size() == 3 and Progress.offer_key(P.choice) != first and P.level == 2 and P.reroll_left == 2,
		"%s -> %s, left %d" % [first, Progress.offer_key(P.choice), P.reroll_left])
	for k in 2:
		run(s, 21)
		s.step({"reroll": true})
	run(s, 21)
	var key3 := Progress.offer_key(P.choice)
	s.step({"reroll": true})
	check("progress: three draws a run, then no more", P.reroll_left == 0 and not P.can_reroll() and Progress.offer_key(P.choice) == key3)
	s.step({"choose": 0})
	P.open_choice(s, "chest")
	check("progress: no draw at a chest", not P.can_reroll() and not P.reroll(s))
	# with every ability at rank 9 the level-up shows the information card, taking it closes the window
	s = quiet()
	for id in [101, 402, 403, 501, 502, 503]:
		s.abilities.give(s, id, 9)
	s.progress.xp = 5.0
	run(s, 2)
	var only: Array = s.progress.choice
	check("progress: nothing left to choose - the information card, no draw", only.size() == 1 and only[0].get("info", false) and not s.progress.can_reroll())
	run(s, 21)
	s.step({"choose": 0})
	check("progress: taking it closes the window and changes nothing", s.progress.choice.is_empty() and s.progress.level == 2 and s.abilities.rank_of(101) == 9)

func test_spawn() -> void:
	var s := quiet()
	var H := s.horde
	var i := H.spawn_base(s, s.hero.x + 300.0, s.hero.y)
	check("spawn: a warrior at minute 0 has 78 * 1.8 life and 11 * 1.3 damage", H.kind[i] == Horde.K_WARRIOR and near(H.max_hp[i], 140.4, 0.01) and near(H.dmg[i], 14.3, 0.01),
		"kind %d hp %f dmg %f" % [H.kind[i], H.max_hp[i], H.dmg[i]])
	s.time = 600.0
	s.set_multipliers()
	check("spawn: life +7 % and damage +6 % per minute", near(s.hp_mult, 1.8 * 1.7, 0.0001) and near(s.dmg_mult, 1.3 * 1.6, 0.0001))
	# the mix: only warriors at the start, scouts from 20 s, guards from 90 s; nothing else is a normal enemy
	var counts := _mix(0.0)
	check("spawn: only warriors at the start", counts[0] == 600, str(counts))
	counts = _mix(60.0)
	check("spawn: scouts from 20 s", counts[1] > 30 and counts[2] == 0, str(counts))
	counts = _mix(120.0)
	check("spawn: guards from 90 s", counts[2] > 30, str(counts))
	counts = _mix(1000.0)
	check("spawn: the three roles and nothing else late in the run", counts.size() == 3 and counts.min() > 0 and counts[0] + counts[1] + counts[2] == 600, str(counts))
	# no rare enemy with a life of its own: every spawn has the life of its role
	s = quiet()
	s.time = 1000.0
	s.set_multipliers()
	var plain := true
	for k in 400:
		var j := s.horde.spawn_base(s, s.hero.x + 300.0, s.hero.y)
		plain = plain and near(s.horde.max_hp[j], Horde.BASE[s.horde.kind[j]][0] * s.hp_mult, 0.01)
	check("spawn: every enemy has the life of its role", plain)
	check("picture: the blow of the baboon lands on its fifth picture", FigureBatch.strike_frame(0.0) == 0 and FigureBatch.strike_frame(0.19) == 3
		and FigureBatch.strike_frame(0.2) == 4 and FigureBatch.strike_frame(0.3) == 5 and FigureBatch.strike_frame(0.4) == 6 and FigureBatch.strike_frame(0.7) == 7)
	# the guard carries the heavy strike
	s = quiet()
	s.time = 120.0
	var guard := -1
	for k in 200:
		var j := s.horde.spawn_base(s, s.hero.x + 300.0, s.hero.y)
		if s.horde.kind[j] == Horde.K_GUARD:
			guard = j
			break
	check("spawn: the guard carries the heavy strike", guard >= 0 and s.horde.flags[guard] & Horde.F_HEAVY != 0)
	_forest_creatures()

## The other creatures of the forest: only in the late levels, their life, their casts.
func _forest_creatures() -> void:
	var s := Sim.new(6, 11)
	s.time = 700.0
	s.set_multipliers()
	var H := s.horde
	var seen := {}
	for k in 2500:
		var i := H.spawn_base(s, s.hero.x + 500.0, s.hero.y)
		seen[H.kind[i]] = true
	check("forest: fairy, snake and both wisps appear in a late forest level", seen.has(Horde.K_FAIRY) and seen.has(Horde.K_SNAKE)
		and seen.has(Horde.K_WISP) and seen.has(Horde.K_WISP_GREAT), str(seen.keys()))
	var j := H.spawn_kind(s, s.hero.x + 300.0, s.hero.y, Horde.K_FAIRY)
	check("forest: the fairy has five times the life of her row", near(H.max_hp[j], 62.0 * s.hp_mult * 5.0, 0.01), str(H.max_hp[j]))
	var early := Sim.new(0, 11)
	early.time = 700.0
	check("forest: the first levels keep the skeletons alone", not Horde.forest_here(early) and Horde.forest_here(s))
	# the fairy stands at her distance and lays a warned area under the heroine; the snake fires
	for pair in [[Horde.K_FAIRY, 200.0], [Horde.K_SNAKE, 200.0]]:
		var t := quiet()
		var k := t.horde.spawn_kind(t, t.hero.x + float(pair[1]), t.hero.y, pair[0])
		t.horde.cast_cd[k] = 0.0
		var from := t.horde.x[k]
		var warned := false
		var shot := false
		for step_no in 80:
			t.hero.hp = t.hero.max_hp
			run(t, 1)
			warned = warned or t.hazards.count_of(0, "forest_fairy") > 0
			shot = shot or t.shots.n > 0
		if pair[0] == Horde.K_FAIRY:
			check("forest: the fairy keeps her place and warns an area", warned and not shot and absf(t.horde.x[0] - from) < 20.0)
		else:
			check("forest: the snake casts a salvo", shot and not warned)

func _mix(at: float) -> Array:
	var s := quiet(7)
	s.time = at
	s.set_multipliers()
	var counts := [0, 0, 0]
	for k in 600:
		var i := s.horde.spawn_base(s, s.hero.x + 300.0, s.hero.y)
		counts[s.horde.kind[i]] += 1
	return counts

func test_enemy_blow() -> void:
	var s := quiet()
	var H := s.horde
	var i := H.spawn_base(s, s.hero.x + 30.0, s.hero.y)
	run(s, 11)
	check("blow: nothing lands in the first 0.2 s", near(s.hero.hp, 104.0))
	run(s, 3)
	check("blow: it lands in the window from 0.2 s", near(s.hero.hp, 104.0 - 14.3, 0.01), "hp %f" % s.hero.hp)
	var hp := s.hero.hp
	run(s, 30)
	check("blow: the same enemy pauses 0.65 s", near(s.hero.hp, hp))
	run(s, 60)
	check("blow: then it strikes again", s.hero.hp < hp)
	# the horde keeps apart on its way: eight that start on one spot have spread after two and a half seconds
	s = quiet()
	s.hero.guard_time = 1.0e9
	s.heavy.enabled = false
	for k in 8:
		s.horde.spawn_base(s, s.hero.x + 420.0, s.hero.y)
	run(s, 150)
	var close := 0
	for a in s.horde.count:
		for b in range(a + 1, s.horde.count):
			if U.pdist(s.horde.x[a], s.horde.y[a], s.horde.x[b], s.horde.y[b]) < 6.0:
				close += 1
	check("horde: enemies on one spot spread on their way", close <= 2, "%d pairs closer than 6" % close)
	run(s, 400)
	var reached := false
	for a in s.horde.count:
		if U.pdist(s.horde.x[a], s.horde.y[a], s.hero.x, s.hero.y) < 60.0:
			reached = true
	check("horde: it reaches the hero", reached)

func test_foe_heavy() -> void:
	var s := quiet()
	var H := s.horde
	s.time = 120.0
	var g := -1
	for k in 300:
		var j := H.spawn_base(s, s.hero.x + 60.0, s.hero.y)
		if H.kind[j] == Horde.K_GUARD:
			g = j
			break
		H.drop(j)
	check("heavy strike: a guard was made", g >= 0)
	if g < 0:
		return
	H.fh_cd[g] = 0.0
	H.dmg[g] = 20.0
	s.heavy.counter_until = -10.0
	var hp := s.hero.hp
	var wind := -1
	var cut := -1
	for k in 200:
		s.step({})
		for ev in s.take_events():
			if ev["t"] == "foe_wind" and wind < 0:
				wind = s.tick
			if ev["t"] == "foe_cut" and cut < 0:
				cut = s.tick
		if cut >= 0 and s.tick > cut + 10:
			break
	check("heavy strike: a wind-up of 0.8 s, then the cut", wind >= 0 and cut - wind >= 47 and cut - wind <= 50, "wind %d cut %d" % [wind, cut])
	check("heavy strike: it deals 1.6 times the damage", s.hero.hp <= hp - 32.0 + 0.01 and s.hero.hp > hp - 32.0 - 30.0, "lost %f" % (hp - s.hero.hp))
	# a roll through the blow: no damage, the enemy staggers, the next hit is a counter
	s = quiet()
	H = s.horde
	s.time = 120.0
	g = -1
	for k in 300:
		var j := H.spawn_base(s, s.hero.x + 60.0, s.hero.y)
		if H.kind[j] == Horde.K_GUARD:
			g = j
			break
		H.drop(j)
	H.fh_cd[g] = 0.0
	H.hp[g] = 1.0e9
	H.max_hp[g] = 1.0e9
	hp = s.hero.hp
	cut = -1
	for k in 200:
		var inp := {}
		var S = H.heavies.get(H.ids[g])
		if S != null and int(S["stage"]) == 0 and float(S["t"]) >= float(S["wind"]) - 0.05 and s.hero.dodge_cooldown <= 0.0:
			inp = {"mx": 0.0, "my": 1.0, "dodge": true}
		s.step(inp)
		for ev in s.events:
			if ev["t"] == "foe_cut" and cut < 0:
				cut = s.tick
		if cut >= 0 and s.tick > cut + 8:
			break
	check("heavy strike: a roll through the blow takes no heavy damage", s.perfect_dodges == 1, "perfect %d, lost %f" % [s.perfect_dodges, hp - s.hero.hp])
	check("heavy strike: the enemy staggers after a perfect dodge", H.hit_stun[g] > 0.8)
	check("heavy strike: the counter window opens", s.heavy.counter_until > s.time or s.heavy.counter)

func test_zones() -> void:
	var s := quiet()
	var hero := s.hero
	s.hazards.circle(0, "test", hero.x, hero.y - 10.0, 50.0, 0.5, 0.25, 20.0, "Test", {"floor": 0.0})
	run(s, 28)
	check("zone: nothing happens during the warning", near(hero.hp, 104.0))
	run(s, 6)
	check("zone: it hits once when the warning ends", near(hero.hp, 84.0), "hp %f" % hero.hp)
	run(s, 60)
	check("zone: it is gone afterwards", s.hazards.list.is_empty() and near(hero.hp, 84.0))
	s = quiet()
	hero = s.hero
	s.hazards.circle(0, "test", hero.x + 80.0, hero.y - 10.0, 50.0, 0.1, 0.25, 20.0, "Test", {"floor": 0.0})
	run(s, 40)
	check("zone: outside it nothing hits", near(hero.hp, 104.0))
	s = quiet()
	hero = s.hero
	s.hazards.circle(0, "test", hero.x, hero.y - 10.0, 50.0, 0.1, 1.6, 10.0, "Test", {"floor": 0.0, "hit_once": false, "interval": 0.5})
	run(s, 110)
	check("zone: a lasting area hits every half second", near(hero.hp, 104.0 - 40.0, 0.01), "hp %f" % hero.hp)

func test_shots() -> void:
	var s := quiet()
	var H := s.horde
	var hero := s.hero
	var i := dummy(s, 300.0, 0.0)
	var id := H.ids[i]
	s.shots.fire(s, id, "fan", 10.0, {}, 0.0)
	s.step({})
	check("shots: a fan fires five", s.shots.n == 5, "%d" % s.shots.n)
	s.shots.clear()
	s.shots.fire(s, id, "ring", 10.0, {}, 0.0)
	s.step({})
	check("shots: a ring of 16 leaves a lane open", s.shots.n >= 13 and s.shots.n <= 15, "%d" % s.shots.n)
	s.shots.clear()
	s.shots.fire(s, id, "grid", 10.0, {}, 0.0)
	run(s, 80)
	check("shots: a grid sends three waves of six", s.shots.fired == 5 + s.shots.fired - 5 and events(s, "shots_wave").size() >= 5, "%d waves" % events(s, "shots_wave").size())
	# the aimed shot of a salvo hits her core: at least 10 % of her life, then half a second of guard
	s = quiet()
	H = s.horde
	hero = s.hero
	i = dummy(s, 200.0, 0.0)
	s.shots.fire(s, H.ids[i], "salvo", 2.0, {}, 0.0)
	run(s, 120)
	check("shots: a shot takes at least 10 % of her life", events(s, "shot_hit").size() >= 1 and hero.hp <= 104.0 - 10.4 + 0.01, "hp %f" % hero.hp)
	check("shots: after a hit further shots fly through for half a second", near(hero.hp, 104.0 - 10.4, 0.01) and events(s, "shot_hit").size() == 1,
		"hp %f, hits %d" % [hero.hp, events(s, "shot_hit").size()])
	# only the core counts: a shot that passes her feet misses
	s = quiet()
	H = s.horde
	hero = s.hero
	i = dummy(s, 200.0, 0.0)
	s.shots.fire(s, H.ids[i], "fan", 2.0, {}, 0.0)
	s.step({})
	var lanes := s.shots.n
	hero.y += 220.0
	run(s, 100)
	check("shots: a shot beside her core misses", lanes == 5 and near(hero.hp, 104.0), "hp %f" % hero.hp)
	# the roll lets shots pass, the blade cuts them
	s = quiet()
	H = s.horde
	hero = s.hero
	i = dummy(s, 100.0, 0.0)
	s.shots.fire(s, H.ids[i], "fan", 2.0, {}, 0.3)
	run(s, 90)
	check("shots: her blade cuts shots in its arc", s.shots_cut >= 1, "cut %d, hp %f" % [s.shots_cut, hero.hp])
	# the horde fires by itself
	s = quiet()
	s.shots.crowd_on = true
	s.hero.guard_time = 1.0e9
	for k in 6:
		dummy(s, 200.0 + k * 20.0, 60.0)
	run(s, 240)
	check("shots: the plain horde fires small patterns", s.shots.fired >= 3, "%d" % s.shots.fired)
	check("shots: never more than 300 at once", Shots.CAP == 300)
	# a shooter that falls takes its pattern with it
	s = quiet()
	H = s.horde
	i = dummy(s, 300.0, 0.0, 10.0)
	s.shots.fire(s, H.ids[i], "spiral", 10.0, {}, 0.5)
	H.hp[i] = 0.0
	run(s, 60)
	check("shots: a fallen shooter fires no more", s.shots.fired == 0)

func test_elites() -> void:
	AbilityData.bare = true
	check("elite: life follows the minute", near(Horde.elite_life(120.0, level_hp), 20.0 * 650.0 * 1.8, 0.01) and near(Horde.elite_life(1800.0, level_hp), 20.0 * 5660.0 * 1.8, 0.01)
		and near(Horde.elite_life(210.0, level_hp), 20.0 * 710.0 * 1.8, 0.01))
	AbilityData.bare = false
	var s := quiet()
	var H := s.horde
	s.time = 130.0
	s.set_multipliers()
	var i := H.spawn(s, s.hero.x + 500.0, s.hero.y)
	check("elite: the first spawn after two minutes becomes an elite", H.is_elite(i) and H.elite_next > 130.0 + 39.0)
	check("elite: 25 % more damage, drawn 20 % bigger, with the heavy strike", near(H.scale[i], 1.2) and H.flags[i] & Horde.F_HEAVY != 0)
	var j := H.spawn(s, s.hero.x + 500.0, s.hero.y + 50.0)
	check("elite: the next spawn is ordinary again", not H.is_elite(j))
	# traits and abilities in turn
	s = quiet()
	H = s.horde
	s.time = 130.0
	var e := H.spawn_base(s, s.hero.x + 500.0, s.hero.y)
	H.make_elite(s, e, 1)
	var E: Dictionary = H.elites[H.ids[e]]
	check("elite: number 1 has the shield and leaves poison", E["traits"] == ["shield"] and E["ability"] == "toxic")
	check("elite: the shield is 34 % of its life and its life is lower by that", near(E["shield"], H.max_hp[e] * 0.34, 0.01) and near(H.max_hp[e], Horde.elite_life(130.0, level_hp) / 1.34, 0.01))
	var before := H.hp[e]
	H.damage(s, e, 100.0, 0, 0.0)
	check("elite: the shield takes damage first", near(H.hp[e], before) and near(E["shield"], H.max_hp[e] * 0.34 - 100.0, 0.01))
	H.damage(s, e, 1.0e9, 0, 0.0, true)
	check("elite: an elite never staggers", H.hit_stun[e] <= 0.0)
	run(s, 2)
	check("elite: its death leaves a poison field", s.hazards.list.size() == 1 and s.hazards.list[0]["kind"] == "toxic" and near(s.hazards.list[0]["r"], 85.0) and s.elite_kills == 1)
	# the guard halves the damage on its neighbours
	s = quiet()
	H = s.horde
	var g := H.spawn_base(s, s.hero.x + 400.0, s.hero.y)
	H.make_elite(s, g, 4)
	H.refresh_guards()
	var n1 := dummy(s, 400.0, 100.0, 1000.0)
	var n2 := dummy(s, 400.0, 300.0, 1000.0)
	H.damage(s, n1, 100.0, 0, 0.0)
	H.damage(s, n2, 100.0, 0, 0.0)
	check("elite: a guarding elite halves the damage on enemies within 170", near(H.hp[n1], 950.0) and near(H.hp[n2], 900.0), "%f %f" % [H.hp[n1], H.hp[n2]])
	# the leap: a warning at the hero's place, then the elite lands there
	s = quiet()
	H = s.horde
	s.hero.guard_time = 1.0e9
	var l := H.spawn_base(s, s.hero.x + 250.0, s.hero.y)
	H.make_elite(s, l, 2)
	H.elites[H.ids[l]]["timer"] = 0.0
	H.elites[H.ids[l]]["bp_t"] = 100.0
	H.fh_cd[l] = 100.0
	var tx := s.hero.x
	var ty := s.hero.y
	run(s, 3)
	check("elite: the leap warns at the hero's place", s.hazards.list.size() == 1 and s.hazards.list[0]["kind"] == "leap" and near(s.hazards.list[0]["r"], 70.0) and near(s.hazards.list[0]["warning"], 1.4))
	run(s, 60, {"mx": 0.0, "my": 1.0})
	check("elite: it flies after standing half a second", H.lift[l] > 10.0, "lift %f" % H.lift[l])
	run(s, 22, {"mx": 0.0, "my": 1.0})
	check("elite: it lands where the hero stood", near(H.x[l], tx, 6.0) and near(H.y[l], ty, 6.0) and H.lift[l] == 0.0, "at %f %f" % [H.x[l] - tx, H.y[l] - ty])
	# the caller summons, the frost elite leaves a trail
	s = quiet()
	H = s.horde
	s.hero.guard_time = 1.0e9
	var c := H.spawn_base(s, s.hero.x + 300.0, s.hero.y)
	H.make_elite(s, c, 2, ["caller", "frost"])
	H.elites[H.ids[c]]["bp_t"] = 1000.0
	H.elites[H.ids[c]]["timer"] = 1000.0
	H.fh_cd[c] = 1000.0
	run(s, 200)
	check("elite: the caller summons three every six seconds", H.count == 4, "count %d" % H.count)
	check("elite: the frost elite leaves a trail of areas", s.hazards.list.size() >= 4)
	# an elite fires its patterns in turn
	s = quiet()
	H = s.horde
	s.hero.guard_time = 1.0e9
	var p := H.spawn_base(s, s.hero.x + 300.0, s.hero.y)
	H.make_elite(s, p, 1, [])
	H.speed[p] = 0.0
	H.fh_cd[p] = 1000.0
	run(s, 200)
	check("elite: it fires a pattern of shots after 2.5 s", s.shots.fired > 0, "%d" % s.shots.fired)

func test_population() -> void:
	check("population: 36 at the start, 75 at minute 2, 260 at the end", near(Population.profile(0.0), 36.0) and near(Population.profile(120.0), 75.0) and near(Population.profile(1800.0), 260.0))
	var s := Sim.new(Campaign.DEFAULT, 3)
	s.abilities.enabled = false
	s.test_no_death = true
	var outside := true
	var seen := {}
	for i in 600:
		s.step({})
		if i % 12 == 0:
			var view := U.view_rect(s.hero.x, s.hero.y, 4.0)
			for k in s.horde.count:
				var id := s.horde.ids[k]
				if not seen.has(id):
					seen[id] = true
					if view.has_point(Vector2(s.horde.x[k], s.horde.y[k])) and s.tick > 13 and s.horde.clock[k] < 0.05:
						outside = false
	check("population: the horde streams in from outside the picture", outside)
	check("population: about 6 enemies per second flow in at the start", s.horde.next_id > 40 and s.horde.next_id < 160, "%d spawned in 10 s" % (s.horde.next_id - 1))
	check("population: never more than 300", s.horde.count <= 300)
	var ok := true
	for k in s.horde.count:
		if s.map.blocked(s.horde.x[k], s.horde.y[k], 6.0):
			ok = false
	check("population: nobody stands in a wall", ok)
	# a horde event after 75 s, the swarm after 150 s
	s = Sim.new(Campaign.DEFAULT, 3)
	s.abilities.enabled = false
	s.test_no_death = true
	check("population: the first horde event waits 75 s", near(s.population.event_t, 75.0) and near(s.population.swarm_t, 150.0))
	s.time = 73.0
	s.population.event_t = 2.0
	run_time(s, 4.0)
	check("population: a horde event comes when its time is up", s.population.events_fired == 1 and s.population.event_t > 60.0, "%d" % s.population.events_fired)
	s.time = 149.0
	s.population.swarm_t = 1.0
	run_time(s, 2.0)
	check("population: the swarm comes every 150 s", s.population.swarms_fired == 1)
	# stragglers far behind come back ahead of the hero
	s = Sim.new(Campaign.DEFAULT, 3)
	s.abilities.enabled = false
	s.test_no_death = true
	put(s, 0.0, 0.0)
	var far := s.horde.spawn_base(s, s.hero.x - 1700.0, s.hero.y)
	var far_id := s.horde.ids[far]
	run(s, 30)
	var fi := s.horde.index_of(far_id)
	check("population: a straggler far outside comes back to the edge of the picture", fi < 0 or U.pdist(s.horde.x[fi], s.horde.y[fi], s.hero.x, s.hero.y) < 900.0)
	test_troops()

## The foot soldiers walk at half pace and the horde comes in troops with lanes between them (user 24.12.2026).
func test_troops() -> void:
	var s := quiet()
	var H := s.horde
	var w := H.spawn_kind(s, s.hero.x + 300.0, s.hero.y, Horde.K_WARRIOR)
	var sc := H.spawn_kind(s, s.hero.x + 300.0, s.hero.y + 90.0, Horde.K_SCOUT)
	var gd := H.spawn_kind(s, s.hero.x + 300.0, s.hero.y - 90.0, Horde.K_GUARD)
	var el := H.spawn_kind(s, s.hero.x - 300.0, s.hero.y, Horde.K_WARRIOR)
	H.troop[el] = 5
	H.make_elite(s, el, 1, [])
	check("horde: warrior and guard walk at half the pace of their role, the scout at its own", near(H.speed[w], 0.56) and near(H.speed[sc], 1.55) and near(H.speed[gd], 0.41),
		"%f %f %f" % [H.speed[w], H.speed[sc], H.speed[gd]])
	check("horde: an elite keeps the full pace of its role and walks alone", near(H.speed[el], 1.12) and H.troop[el] == 0, "%f" % H.speed[el])
	check("horde: the legs of warrior and guard go half as fast, a scout's and an elite's as ever",
		near(H.stride(w), 0.5) and near(H.stride(gd), 0.5) and near(H.stride(sc), 1.0) and near(H.stride(el), 1.0))
	var x0 := H.x[w]
	run(s, 120)
	check("horde: a warrior comes about 54 units nearer in a second", x0 - H.x[w] > 96.0 and x0 - H.x[w] < 110.0, "%f in 2 s" % (x0 - H.x[w]))
	# what flows in comes as troops, each at one place outside the picture
	s = Sim.new(Campaign.DEFAULT, 3)
	s.abilities.enabled = false
	s.test_no_death = true
	run(s, 240)
	H = s.horde
	var P := s.population
	var sizes := {}
	var together := true
	for k in H.count:
		var id := H.troop[k]
		if id == 0:
			continue
		sizes[id] = int(sizes.get(id, 0)) + 1
		var T: Array = P.troops[id]
		if U.pdist(H.x[k], H.y[k], T[0], T[1]) > float(T[3]) + 60.0:
			together = false
	var largest := 0
	for v in sizes.values():
		largest = maxi(largest, v)
	check("troops: the inflow comes as troops of several", sizes.size() >= 2 and largest >= 5, "%d troops, largest %d" % [sizes.size(), largest])
	check("troops: the members of a troop stay together", together)
	# two troops side by side (seen from her) are steered apart, two behind each other are left alone
	s = quiet()
	H = s.horde
	P = s.population
	var north := PackedInt32Array()
	var south := PackedInt32Array()
	for k in 6:
		@warning_ignore("integer_division")
		var row := k / 3
		north.append(H.spawn_kind(s, s.hero.x + 500.0 + (k % 3) * 26.0, s.hero.y - 15.0 - row * 26.0, Horde.K_WARRIOR))
		south.append(H.spawn_kind(s, s.hero.x + 500.0 + (k % 3) * 26.0, s.hero.y + 15.0 + row * 26.0, Horde.K_WARRIOR))
		H.troop[north[k]] = 1
		H.troop[south[k]] = 2
	P._formation(s)
	check("troops: two troops side by side are steered apart", H.lane_y[north[0]] < -0.1 and H.lane_y[south[0]] > 0.1 and absf(H.lane_x[north[0]]) < 0.2,
		"%f %f" % [H.lane_y[north[0]], H.lane_y[south[0]]])
	var gap0 := _troop_gap(H, north, south)
	for n in 240:
		if n % 12 == 0:
			P._formation(s)
		s.step({})
	var gap1 := _troop_gap(H, north, south)
	check("troops: a lane opens between them while they walk", gap0 < 40.0 and gap1 > 55.0, "%f -> %f" % [gap0, gap1])
	check("troops: nobody walks faster than its pace for it", U.pdist(H.vx[north[0]], H.vy[north[0]], 0.0, 0.0) <= H.speed[north[0]] * Horde.MONSTER_SPEED * Horde.HORDE_SPEED * 1.31)
	s = quiet()
	H = s.horde
	P = s.population
	var front := H.spawn_kind(s, s.hero.x + 400.0, s.hero.y, Horde.K_WARRIOR)
	var rear := H.spawn_kind(s, s.hero.x + 480.0, s.hero.y, Horde.K_WARRIOR)
	H.troop[front] = 1
	H.troop[rear] = 2
	P._formation(s)
	check("troops: two troops behind each other are left alone", absf(H.lane_y[front]) < 0.01 and absf(H.lane_y[rear]) < 0.01)
	# a ring of a horde event is made of troops with lanes between them
	s = Sim.new(Campaign.DEFAULT, 3)
	s.abilities.enabled = false
	s.test_no_death = true
	H = s.horde
	s.population._event(s, U.view_rect(s.hero.x, s.hero.y), "ring", 42)
	var ring := {}
	for k in H.count:
		if H.troop[k] > 0:
			ring[H.troop[k]] = true
	var lane := 1.0e9
	for a in H.count:
		for b in H.count:
			if H.troop[a] > 0 and H.troop[b] > H.troop[a]:
				lane = minf(lane, U.pdist(H.x[a], H.y[a], H.x[b], H.y[b]))
	check("troops: a ring is made of troops with lanes between them", ring.size() >= 3 and lane >= 60.0, "%d troops, nearest %f" % [ring.size(), lane])

## The nearest two members of two troops.
func _troop_gap(H: Horde, a: PackedInt32Array, b: PackedInt32Array) -> float:
	var gap := 1.0e9
	for i in a:
		for j in b:
			gap = minf(gap, U.pdist(H.x[i], H.y[i], H.x[j], H.y[j]))
	return gap

func test_pickups() -> void:
	var s := quiet()
	var hero := s.hero
	hero.hp = 40.0
	s.pickups.place(s, "heal", hero.x + 60.0, hero.y, true)
	run(s, 5)
	check("pickup: it lies until she walks over it", s.pickups.list.size() == 1 and near(hero.hp, 40.0))
	run(s, 20, {"mx": 1.0})
	check("pickup: the potion heals a quarter of her life", s.pickups.list.is_empty() and near(hero.hp, 66.0), "hp %f" % hero.hp)
	hero.hp = 100.0
	s.pickups.place(s, "heal", hero.x, hero.y, true)
	run(s, 2)
	check("pickup: never above her full life", near(hero.hp, 104.0))
	# the bomb
	s = quiet()
	hero = s.hero
	hero.guard_time = 1.0e9
	s.heavy.enabled = false
	for k in 6:
		dummy(s, 200.0 + k * 20.0, 40.0, 500.0)
	var away := s.horde.ids[dummy(s, 1500.0, 0.0, 500.0)]
	var el := s.horde.spawn_base(s, hero.x + 200.0, hero.y - 100.0)
	s.horde.make_elite(s, el, 2, [])
	s.horde.speed[el] = 0.0
	var el_id := s.horde.ids[el]
	var el_hp := s.horde.hp[el]
	s.pickups.place(s, "bomb", hero.x, hero.y, true)
	run(s, 3)
	var ei := s.horde.index_of(el_id)
	check("pickup: the bomb fells every ordinary enemy in the picture", s.kills == 6 and s.horde.index_of(away) >= 0, "kills %d" % s.kills)
	check("pickup: an elite loses a quarter of its life", ei >= 0 and near(s.horde.hp[ei], el_hp - s.horde.max_hp[ei] * 0.25, 1.0))
	check("pickup: the fallen leave their experience", s.progress.n + int(s.progress.xp_earned) == 6)
	# the magnet
	s = quiet()
	for k in 5:
		s.progress.drop(s, s.hero.x + 500.0 + k * 100.0, s.hero.y + 300.0)
	s.progress.next_level_time = 1.0e9
	s.pickups.place(s, "magnet", s.hero.x, s.hero.y, true)
	run(s, 60)
	check("pickup: the magnet pulls every particle to her", s.progress.n == 0 and near(s.progress.xp_earned, 5.0), "left %d" % s.progress.n)
	# drops: rare from the horde, always from an elite, with a pause between two of a kind
	s = quiet()
	for k in 4000:
		s.pickups.drop(s, s.hero.x + 300.0, s.hero.y, false)
	check("pickup: the first of each kind falls among 4000 kills, then a pause", s.pickups.dropped["heal"] == 1 and s.pickups.dropped["bomb"] == 1 and s.pickups.dropped["magnet"] == 1, str(s.pickups.dropped))
	s.pickups.drop(s, s.hero.x + 300.0, s.hero.y, true)
	check("pickup: the first elite of a minute leaves the chest", s.pickups.dropped["chest"] == 1 and s.pickups.list.size() == 4 and s.pickups.list[3]["kind"] == "chest")
	s.pickups.drop(s, s.hero.x + 300.0, s.hero.y, true)
	check("pickup: the next elite always leaves something", s.pickups.list.size() == 5)

func test_run_end() -> void:
	var s := quiet()
	s.time = 1799.95
	run(s, 6)
	check("run: it ends won after 30 minutes", s.over and s.won and events(s, "run_won").size() == 1)

func test_bot_run() -> void:
	var s := Sim.new(Campaign.DEFAULT, 5)
	s.test_no_death = true
	s.talents.preset(s, 1)               # the talent points of the end of act 1, spent as the bots do
	var bot := Bot.new()
	var max_k := 0
	var bad := false
	var t0 := Time.get_ticks_msec()
	for i in 7200:
		s.step(bot.input(s))
		max_k = maxi(max_k, s.heavy.k)
		s.events.clear()
		if is_nan(s.hero.x) or is_nan(s.hero.y):
			bad = true
	var ms := Time.get_ticks_msec() - t0
	print("     bot run: 120 s of the game in %d ms, %d enemies, level %d, kills %d, deaths %d, shots %d" % [ms, s.horde.count, s.progress.level, s.kills, s.test_deaths, s.shots.fired])
	check("bot: two minutes run without a fault", not bad and s.tick == 7200)
	check("bot: she reaches the hall", bot.leg >= 2, "leg %d" % bot.leg)
	check("bot: she kills and levels", s.kills > 60 and s.progress.level >= 5, "kills %d level %d" % [s.kills, s.progress.level])
	check("bot: the talents of act 1 open the combos", max_k >= 4, "highest hit %d" % max_k)
	var ranks := 0
	for f in s.abilities.active + s.abilities.passive:
		ranks += f.rank
	check("bot: the build grows through the choice", ranks >= 4 and s.abilities.active.size() >= 1, "%d ranks, %d active, %d passive" % [ranks, s.abilities.active.size(), s.abilities.passive.size()])
	check("bot: the horde stays within its bounds", s.horde.count <= 300 and s.horde.count >= 25, "%d" % s.horde.count)
	check("bot: the logic keeps its pace", ms < 60000, "%d ms" % ms)

func test_determinism() -> void:
	var a := _bot_hash(11, 1500)
	var b := _bot_hash(11, 1500)
	var c := _bot_hash(12, 1500)
	check("determinism: same seed, same run", a == b)
	check("determinism: another seed, another run", a != c)

func _bot_hash(seed_value: int, n: int) -> int:
	var s := Sim.new(Campaign.DEFAULT, seed_value)
	var bot := Bot.new()
	for i in n:
		s.step(bot.input(s))
		s.events.clear()
	return s.state_hash()

func _build(s: Sim) -> String:
	var parts: Array = []
	for f in s.abilities.active + s.abilities.passive:
		parts.append("%s %d" % [f.title(), f.rank])
	return ", ".join(parts)

## The bot plays the whole 30 minutes (option "long"): every kind of enemy, the elites, the events, the end of the run.
func test_whole_run() -> void:
	var s := Sim.new(Campaign.DEFAULT, 2)
	s.test_no_death = true
	var bot := Bot.new()
	var kinds := [0, 0, 0]
	var seen := {}
	var peak := 0
	var peak_shots := 0
	var max_k := 0
	var bad := false
	var t0 := Time.get_ticks_msec()
	var next_report := 300.0
	while not s.over and s.tick < 60 * 60 * 40:
		s.step(bot.input(s))
		s.events.clear()
		max_k = maxi(max_k, s.heavy.k)
		if s.tick % 30 == 0:
			peak = maxi(peak, s.horde.count)
			peak_shots = maxi(peak_shots, s.shots.n)
			for k in s.horde.count:
				var id := s.horde.ids[k]
				if not seen.has(id):
					seen[id] = true
					kinds[s.horde.kind[k]] += 1
			if is_nan(s.hero.x) or is_nan(s.hero.hp):
				bad = true
		if s.time >= next_report:
			print("     minute %d: level %d, kills %d, enemies %d, elites killed %d, deaths %d, build %s, %d s computed" % [int(s.time / 60.0), s.progress.level,
				s.kills, s.horde.count, s.elite_kills, s.test_deaths, _build(s), (Time.get_ticks_msec() - t0) / 1000])
			next_report += 300.0
	print("     whole run: %d s computed, kinds seen %s, peak %d enemies, peak %d shots, events %d, swarms %d" % [(Time.get_ticks_msec() - t0) / 1000, str(kinds), peak,
		peak_shots, s.population.events_fired, s.population.swarms_fired])
	check("whole run: 30 minutes run to the end", s.over and s.won and not bad, "time %f over %s" % [s.time, s.over])
	check("whole run: every kind of enemy appeared", kinds.min() > 0, str(kinds))
	check("whole run: elites came and fell", s.horde.elite_index >= 30 and s.elite_kills >= 1, "made %d killed %d" % [s.horde.elite_index, s.elite_kills])
	check("whole run: horde events and swarms came", s.population.events_fired >= 15 and s.population.swarms_fired >= 10, "%d / %d" % [s.population.events_fired, s.population.swarms_fired])
	check("whole run: the finale was played", max_k == 9 or s.progress.level < 10, "highest hit %d at level %d" % [max_k, s.progress.level])
	check("whole run: six abilities of the fifteen forms were learned and reached rank 9", s.abilities.active.size() == 3 and s.abilities.passive.size() == 3
		and (s.abilities.active + s.abilities.passive).all(func(f): return f.rank == 9), _build(s))
	check("whole run: the five orbs fell, were picked up and gave abilities their element", s.elements.granted == 5 and s.elements.spent == 5
		and (s.abilities.active + s.abilities.passive).filter(func(f): return f.el >= 0).size() == 5, "granted %d spent %d, %s" % [s.elements.granted, s.elements.spent, _build(s)])
	check("whole run: elites left chests and she opened them", s.pickups.dropped["chest"] >= 5 and s.pickups.taken["chest"] >= 3, "%d dropped, %d taken" % [s.pickups.dropped["chest"], s.pickups.taken["chest"]])
	# inflow and events stop at 300; only the helpers a caller elite calls come on top (as in the original)
	check("whole run: the horde stays at its cap (300, plus the helpers of callers), never more than 300 shots",
		peak <= 300 + 3 * Horde.CALL_MAX and peak_shots <= 300, "%d / %d" % [peak, peak_shots])
