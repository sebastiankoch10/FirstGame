extends RefCounted
## Tests of the account level (K81 package 4, scripts/sim/account.gd; scripts/savegame of the GameMaker version): the
## curve of the levels, experience of collected particles times the factor of the level, the new level as a message,
## the boss test that changes nothing, a run that counts once, keeping it, and the message in the HUD.
## Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_curve()
	test_add()
	test_particles()
	test_frozen()
	test_end_run()
	test_keep()
	test_toast()

func test_curve() -> void:
	T.check("account: level n costs 1500 + 400 per further level (savegame_level_total)",
		T.near(Account.level_total(1), 1500.0) and T.near(Account.level_total(2), 3400.0) and T.near(Account.level_total(3), 5700.0))
	T.check("account: the level of an amount (savegame_level_of)",
		Account.level_of(0.0) == 0 and Account.level_of(1499.0) == 0 and Account.level_of(1500.0) == 1 and Account.level_of(3399.0) == 1 and Account.level_of(3400.0) == 2)
	var p := Account.progress_of(2000.0)
	T.check("account: the bar shows the experience inside the level (savegame_progress)", int(p[0]) == 1 and T.near(p[1], 500.0) and T.near(p[2], 1900.0))
	T.check("account: play time as text (savegame_time_text)", Account.time_text(59.0 * 60.0) == "59 min" and Account.time_text(3720.0) == "1 h 2 min")

func test_add() -> void:
	var s: Sim = T.quiet()
	var A := s.account
	A.add(s, 100.0, Sim.LEVEL_XP)
	T.check("account: experience times the factor of the Versunkener Tempel (1.6)", T.near(A.xp, 160.0) and T.near(A.run_xp, 160.0) and A.changed)
	T.check("account: no new level, no message", s.take_events().filter(func(e): return e["t"] == "account_level").is_empty())
	A.xp = 1490.0
	A.add(s, 10.0, 1.0)
	var ev: Array = s.take_events().filter(func(e): return e["t"] == "account_level")
	T.check("account: a new level is a message with its point (savegame_xp_add)", ev.size() == 1 and int(ev[0]["level"]) == 1 and int(ev[0]["points"]) == 1)
	var s2: Sim = T.quiet()
	s2.account.add(s2, 2200.0, Sim.LEVEL_XP)
	var ev2: Array = s2.take_events().filter(func(e): return e["t"] == "account_level")
	T.check("account: two levels at once give one message with two points", ev2.size() == 1 and int(ev2[0]["level"]) == 2 and int(ev2[0]["points"]) == 2)
	s2.account.bonus = 3
	T.check("account: talent points are its level plus the test points (savegame_points_total)", s2.account.points_total() == 5)
	var before := s2.account.xp
	s2.account.add(s2, 0.0, 1.0)
	s2.account.add(s2, -4.0, 1.0)
	T.check("account: nothing and less than nothing add nothing", T.near(s2.account.xp, before))

func test_particles() -> void:
	var s: Sim = T.quiet()
	s.progress.drop(s, s.hero.x + 4.0, s.hero.y, 5.0)
	T.run(s, 30)
	T.check("account: a collected particle goes to the account at once (ObjectElementParticle)", T.near(s.progress.xp_earned, 5.0) and T.near(s.account.run_xp, 5.0 * Sim.LEVEL_XP))

func test_frozen() -> void:
	var s: Sim = T.quiet()
	s.account.frozen = true
	s.progress.drop(s, s.hero.x + 4.0, s.hero.y, 5.0)
	T.run(s, 30)
	T.check("account: the boss test changes no account (dev_session_active)", T.near(s.progress.xp_earned, 5.0) and T.near(s.account.xp, 0.0) and not s.account.changed)
	s.account.end_run(300.0)
	T.check("account: a run of the boss test does not count", s.account.runs == 0)

func test_end_run() -> void:
	var s: Sim = T.quiet()
	var A := s.account
	A.load_from({"xp": 1400.0})
	A.add(s, 100.0, 1.0)
	var sum := A.end_run(95.0)
	T.check("account: the end of a run counts it with its time", A.runs == 1 and T.near(A.seconds, 95.0) and not A.run_open)
	T.check("account: the end screen sees what the run brought", T.near(sum["xp"], 100.0) and T.near(sum["xp0"], 1400.0) and int(sum["level0"]) == 0 and int(sum["level1"]) == 1 and int(sum["points"]) == 1)
	A.end_run(40.0)
	A.add(s, 50.0, 1.0)
	T.check("account: a run counts once, and after its end nothing more goes to the account", A.runs == 1 and T.near(A.seconds, 95.0) and T.near(A.xp, 1500.0))
	var s2: Sim = T.quiet()
	s2.account.end_run(0.5)
	T.check("account: a run without time and experience is no run (savegame_run_end)", s2.account.runs == 0)
	var s3: Sim = T.quiet()
	T.run(s3, 120)
	s3.lives = 1
	s3.hero_fell()
	T.check("account: her last life ends the run on the account", s3.over and s3.account.runs == 1 and T.near(s3.account.seconds, s3.time))

func test_keep() -> void:
	var s: Sim = T.quiet()
	var A := s.account
	A.load_from({"xp": 4100.0, "bonus": 2, "runs": 7, "seconds": 9000.0})
	A.add(s, 10.0, 1.0)
	var data = JSON.parse_string(JSON.stringify(A.snapshot()))
	T.check("account: writing clears the change", not A.changed)
	var s2: Sim = T.quiet()
	s2.account.load_from(data)
	var B := s2.account
	T.check("account: it comes back with experience, test points, runs and time", T.near(B.xp, 4110.0) and B.bonus == 2 and B.runs == 7 and T.near(B.seconds, 9000.0) and B.level() == 2)
	T.check("account: a loaded account begins a new run from its experience", B.run_open and T.near(B.run_xp0, 4110.0) and B.run_level == 2 and not B.changed)
	B.load_from({"xp": -5, "runs": "x"})
	T.check("account: broken values give an empty account", T.near(B.xp, 0.0) and B.runs == 0)
	var C := Account.new()
	T.check("account: nothing changed, nothing to write", not C.due(30.0))
	C.changed = true
	T.check("account: written every 20 seconds while something changed (savegame_step)", not C.due(10.0) and C.due(10.5))

func test_toast() -> void:
	var s: Sim = T.quiet()
	var hud := Hud.new()
	hud.sim = s
	hud.handle({"t": "account_level", "level": 3, "points": 2})
	hud.handle({"t": "account_level", "level": 4, "points": 1})
	var n := hud.toasts.size()
	T.check("account: the HUD names the level and the points won", n >= 2 and hud.toasts[n - 2]["text"] == "Kontostufe 3: +2 Talentpunkte" and hud.toasts[n - 1]["text"] == "Kontostufe 4: +1 Talentpunkt")
	hud.free()
