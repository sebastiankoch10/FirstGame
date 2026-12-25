extends RefCounted
## Tests of the three minibosses (K81 package 3, scripts/sim/bosses/boss_mini.gd with boss_sentinel.gd, boss_warden.gd
## and boss_thornkeeper.gd; boss_definitions, boss_configure, boss_attack_begin, boss_step and boss_navigation_step of
## the GameMaker version): their numbers and life, their place in the schedule, their rotations, every attack with its
## numbers, the second phase of the later two, their walk and their way back near her; the boss place of minute 25 and 30
## (dwp_step of the 3D levels). Called from run_tests.gd.

var T                              # the runner (run_tests.gd)
const MINI := preload("res://scripts/sim/bosses/boss_mini.gd")

func run_all(runner) -> void:
	T = runner
	test_defs()
	test_life()
	test_schedule()
	test_first()
	test_auto_shot()
	test_lob()
	test_fan()
	test_brake()
	test_ring()
	test_charge()
	test_phase()
	test_thorns()
	test_cage()
	test_strikes()
	test_rod()
	test_halves()
	test_wreath()
	test_walk()
	test_far()
	test_death()
	test_hall()

func _sim() -> Sim:
	var s: Sim = T.quiet()
	s.bosses.on = true
	s.test_no_death = true
	return s

## The miniboss in the test mode, its entry over, 260 above her.
func _mini(s: Sim, key: String) -> Dictionary:
	var b: Dictionary = s.bosses.start_test(s, key, 1)
	b["x"] = s.hero.x
	b["y"] = s.hero.y - 260.0
	b["state"] = "recovery"
	b["timer"] = 99.0
	return b

func _of(s: Sim, b: Dictionary, kind: String) -> Array:
	var out: Array = []
	for h in s.hazards.list:
		if int(h["owner"]) == int(b["hid"]) and h["kind"] == kind:
			out.append(h)
	return out

func _shots(s: Sim, b: Dictionary) -> Array:
	var out: Array = []
	for k in s.shots.n:
		if s.shots.own[k] == int(b["hid"]):
			out.append(k)
	return out

func _begin(s: Sim, b: Dictionary, key: String, phase: int = 1) -> void:
	s.hazards.drop_owner(b["hid"])
	s.shots.drop_own(b["hid"])
	b["phase"] = phase
	(b["def"] as BossDef).begin(s, b, key, -1)

func _hero_at(s: Sim) -> Vector2:
	return Vector2(s.hero.x, s.hero.y - Hazards.FEET)

func _dmg(minute: float, base: float) -> float:
	return base * T.level_dmg * (1.0 + minute * Sim.DMG_PER_MINUTE)

func test_defs() -> void:
	var ok := true
	var want := {"sentinel": ["Die erste Tür", 0, 0, 4400.0, 10.0, 6.0, 30.0, 18.0, 44.0, 116.0],
		"warden": ["Die zweite Tür", 1, 2, 5800.0, 14.0, 10.0, 58.0, 30.0, 48.0, 130.0],
		"thornkeeper": ["Die dritte Tür", 2, 4, 8000.0, 14.0, 10.0, 52.0, 30.0, 54.0, 146.0]}
	for key in want:
		var d = load(Bosses.DEFS[key]).new()
		var w: Array = want[key]
		ok = (ok and d is MINI and not d.main and d.name == w[0] and d.tier == w[1] and d.slot == w[2] and d.base_hp == w[3]
			and d.contact == w[4] and d.bullet == w[5] and d.strike == w[6] and d.lob == w[7] and d.radius == w[8] and d.height == w[9])
	T.check("mini: Waldwaechter, Runenwaechter and Dornenhueter with the life, damage and size of boss_definitions and boss_mini_config", ok)
	var S = load(Bosses.DEFS["sentinel"]).new()
	var W = load(Bosses.DEFS["warden"]).new()
	var K = load(Bosses.DEFS["thornkeeper"]).new()
	var great := func(d) -> Array:                       # without the plain blows (s) and the task (t)
		return d.rotation.map(func(R: Array) -> Array: return R.filter(func(k: String) -> bool: return k.length() > 1))
	var both := func(d) -> bool:
		return d.rotation.all(func(R: Array) -> bool: return R.count("s") == 2 and R.count("t") == 1)
	T.check("mini: their rotations (boss_mini_rotation): the forest guardian one phase, the later two a second one; in each two plain blows and one task",
		great.call(S) == [["lightning", "lob", "lightning"]] and great.call(W) == [["fan", "charge", "lightning"], ["charge", "fan", "ring", "lightning"]]
		and great.call(K) == [["thorns", "fan", "cage"], ["cage", "thorns", "fan", "thorns"]] and both.call(S) and both.call(W) and both.call(K) and S.auto_shot and not W.auto_shot and not K.auto_shot)
	T.check("mini: they enter for 1.5 s, change phase in 1.4 s and attack at once after both", S.intro == 1.5 and S.settle == 0.0 and S.transition == 1.4)

func test_life() -> void:
	var ok := true
	var tier_hp := [1.0, 1.5, 2.2]
	var minute := [5.0, 15.0, 25.0]
	var base := [4400.0, 5800.0, 8000.0]
	var keys := ["sentinel", "warden", "thornkeeper"]
	for k in 3:
		var s := _sim()
		var b: Dictionary = s.bosses.start_test(s, keys[k], 1)
		var i := s.horde.index_of(b["hid"])
		var want: float = Bosses.HP_FACTOR * base[k] * T.level_hp * (1.0 + minute[k] * Sim.HP_PER_MINUTE) * tier_hp[k]
		ok = ok and T.near(s.horde.max_hp[i], want, 0.5) and int(b["slot"]) == k * 2 and not b["main"]
	T.check("mini: life x2.94 of its value, the multiplier of its minute (5, 15, 25) and x1 / x1.5 / x2.2 by its tier", ok)
	var s2 := _sim()
	s2.progress.level = 5
	var b2: Dictionary = s2.bosses.start_test(s2, "sentinel", 1)
	var want2: float = Bosses.HP_FACTOR * 4400.0 * T.level_hp * 1.35 * 1.24
	T.check("mini: +6 % life for every level of the heroine above the first", T.near(s2.horde.max_hp[s2.horde.index_of(b2["hid"])], want2, 0.5))

func test_schedule() -> void:
	var s := _sim()
	T.check("mini: the schedule holds minute 5, 15 and 25 with them (no interim orb there any more)",
		s.bosses.covers_slot(0) and s.bosses.covers_slot(2) and s.bosses.covers_slot(4))
	s.population.on = true
	s.time = 299.5
	T.run(s, 40)
	var b: Dictionary = s.bosses.lead()
	T.check("mini: at minute 5 the Waldwaechter enters; the horde goes on", not b.is_empty() and b["key"] == "sentinel" and not s.population.hold)

func test_first() -> void:
	var s := _sim()
	var b: Dictionary = s.bosses.start_test(s, "sentinel", 1)
	b["x"] = s.hero.x
	b["y"] = s.hero.y - 260.0
	var guard := 0
	while b["state"] != "windup" and guard < 200:
		s.step({})
		guard += 1
	var L := _of(s, b, "mini_lightning")
	T.check("mini: after its entry of 1.5 s its first attack: lightning where she stands, r 40, 1.15 s, the strike after its minute",
		T.near(guard / 60.0, 1.5, 0.05) and b["cast_key"] == "lightning" and b["cast"] == "Blitzschlag" and L.size() == 1
		and T.near(L[0]["r"], 40.0) and T.near(L[0]["warning"], 1.15) and T.near(L[0]["active"], 0.12) and T.near(L[0]["dmg"], _dmg(5.0, 30.0))
		and Vector2(L[0]["x"], L[0]["y"]).distance_to(_hero_at(s)) < 1.0, "%d %s" % [guard, b["cast_key"]])
	var seen: Array = [b["cast_key"]]
	for n in 5:
		guard = 0
		while b["state"] == "windup" and guard < 400:
			s.step({})
			guard += 1
		while b["state"] != "windup" and guard < 800:
			s.step({})
			guard += 1
		seen.append(b["cast_key"])
	T.check("mini: the forest guardian plays lightning, a blow, throw, a blow, lightning, his task", seen == ["lightning", "strike", "lob", "strike", "lightning", "task"], str(seen))

## Frost and shock brake the walk of a miniboss as in the template (boss_step) and run out.
func test_brake() -> void:
	var way := []
	for braked in [false, true]:
		var s := _sim()
		var b := _mini(s, "warden")
		b["y"] = s.hero.y - 600.0
		var i := s.horde.index_of(b["hid"])
		if braked:
			s.horde.slow_time[i] = 90.0
			s.horde.slow_factor[i] = 0.5
		var from: float = b["y"]
		T.run(s, 60)
		way.append(float(b["y"]) - from)
		if braked:
			T.run(s, 40)
			way.append(s.horde.slow_time[i])
	T.check("mini: a slow halves its walk and runs out", way[0] > 30.0 and absf(way[1] / way[0] - 0.5) < 0.05 and way[2] == 0.0, str(way))

func test_auto_shot() -> void:
	var s := _sim()
	var b := _mini(s, "sentinel")
	b["y"] = s.hero.y - 700.0
	var f0 := s.shots.fired
	T.run(s, 58)
	var f1 := s.shots.fired
	T.run(s, 4)
	var f2 := s.shots.fired
	T.run(s, 92)
	var f3 := s.shots.fired
	T.run(s, 4)
	var f4 := s.shots.fired
	T.check("mini: the forest guardian shoots at her 1 s after it enters, then every 1.6 s", f1 == f0 and f2 == f0 + 1 and f3 == f2 and f4 == f2 + 1,
		"%d %d %d %d %d" % [f0, f1, f2, f3, f4])
	var W := _mini(_sim(), "warden")
	T.check("mini: the later two have no such shot", not (W["def"] as MINI).auto_shot)

func test_lob() -> void:
	var s := _sim()
	var b := _mini(s, "sentinel")
	_begin(s, b, "lob")
	var L := _of(s, b, "mini_lob")
	T.check("mini: the throw falls where she stands, r 68, 1.4 s, thrown from it", L.size() == 1 and T.near(L[0]["r"], 68.0) and T.near(L[0]["warning"], 1.4)
		and T.near(L[0]["dmg"], _dmg(5.0, 18.0)) and Vector2(L[0]["x"], L[0]["y"]).distance_to(_hero_at(s)) < 1.0 and T.near(L[0]["src_x"], b["x"])
		and b["cast"] == "Feuerwurf")
	var S2 := _sim()
	var c := _mini(S2, "sentinel")
	var i := S2.horde.index_of(c["hid"])
	S2.horde.hp[i] = S2.horde.max_hp[i] * 0.3
	S2.step({})
	T.check("mini: the forest guardian keeps its one phase below half its life", int(c["phase"]) == 1)

func test_fan() -> void:
	var s := _sim()
	var b := _mini(s, "warden")
	var M: Dictionary = b["mini"]
	var counts: Array = []
	for n in 3:
		_begin(s, b, "fan")
		counts.append(M["fan_count"])
	T.check("mini: its fans grow from 1 to 3 to 5 shots, each warned 0.75 s", counts == [1, 3, 5] and T.near(b["warning"], 0.75), str(counts))
	var a: float = b["aim"]
	(b["def"] as BossDef).release(s, b)
	var K := _shots(s, b)
	var ok := K.size() == 5
	for j in K.size():
		var k: int = K[j]
		var dir := rad_to_deg(atan2(-s.shots.vy[k], s.shots.vx[k]))
		ok = ok and T.near(Vector2(s.shots.vx[k], s.shots.vy[k]).length(), 130.0, 0.1) and T.near(s.shots.dmg[k], _dmg(15.0, 10.0))
		ok = ok and absf(U.adiff(dir, a + (j - 2) * 14.0)) < 0.1 and s.shots.fam[k] == Shots.FAM_DARK
	T.check("mini: a fan flies 14 degrees apart toward her at 130", ok)
	_begin(s, b, "fan", 2)
	(b["def"] as BossDef).release(s, b)
	var first := _shots(s, b).size()
	T.run(s, 18)
	T.check("mini: in the second phase at least 5 shots at 165, and a second fan 0.28 s later turned 4 degrees",
		first == 5 and _shots(s, b).size() == 10 and T.near(Vector2(s.shots.vx[_shots(s, b)[0]], s.shots.vy[_shots(s, b)[0]]).length(), 165.0, 0.1),
		"%d %d" % [first, _shots(s, b).size()])

func test_ring() -> void:
	var s := _sim()
	var b := _mini(s, "warden")
	_begin(s, b, "ring", 2)
	T.check("mini: its ring is warned 1.0 s", T.near(b["warning"], 1.0) and b["cast"] == "Runenring")
	var a: float = b["aim"]
	(b["def"] as BossDef).release(s, b)
	var want := 0
	for i in 22:
		if absf(U.adiff(i * 360.0 / 22.0, a)) >= 36.0:
			want += 1
	var K := _shots(s, b)
	var ok := K.size() == want
	for k in K:
		var dir := rad_to_deg(atan2(-s.shots.vy[k], s.shots.vx[k]))
		ok = ok and absf(U.adiff(dir, a)) >= 35.9 and T.near(Vector2(s.shots.vx[k], s.shots.vy[k]).length(), 145.0, 0.1) and T.near(s.shots.dmg[k], 10.0)
	T.check("mini: the ring: 22 shots round it at 145, a wedge of 36 degrees each side toward her stays open; its shots hurt as written", ok,
		"%d of %d" % [K.size(), want])

func test_charge() -> void:
	var s := _sim()
	var b := _mini(s, "warden")
	b["y"] = s.hero.y - 150.0
	var a := U.pdir(b["x"], b["y"], s.hero.x, s.hero.y)
	var o := Vector2(b["x"], b["y"])
	_begin(s, b, "charge")
	var L := _of(s, b, "mini_charge")
	T.check("mini: the rush is announced as a lane of 430 by 84 toward her, 1.0 s, the strike after its minute",
		L.size() == 1 and T.near(L[0]["r"], 430.0, 0.1) and T.near(L[0]["width"], 84.0) and T.near(L[0]["warning"], 1.0) and T.near(L[0]["active"], 0.3)
		and T.near(L[0]["dmg"], _dmg(15.0, 58.0)) and absf(U.adiff(L[0]["angle"], a)) < 0.1 and b["cast"] == "Sturmlauf")
	s.hero.x += 220.0                                 # out of the lane
	var guard := 0
	while b["state"] != "recovery" and guard < 200:
		s.step({})
		guard += 1
	var ran := Vector2(b["x"], b["y"]).distance_to(o)
	T.check("mini: in its 0.3 s it runs the lane, then stands winded 1.25 s", ran > 380.0 and T.near(b["timer"], 1.25, 0.02)
		and absf(U.adiff(U.pdir(o.x, o.y, b["x"], b["y"]), a)) < 2.0, "%.0f %.2f" % [ran, b["timer"]])
	_begin(s, b, "charge", 2)
	T.check("mini: in the second phase its lane is warned 0.85 s", T.near(_of(s, b, "mini_charge")[0]["warning"], 0.85))

func test_phase() -> void:
	var s := _sim()
	var b := _mini(s, "warden")
	_begin(s, b, "fan")
	(b["def"] as BossDef).release(s, b)
	_begin(s, b, "lightning")
	(b["def"] as BossDef).release(s, b)
	s.shots.single(b["hid"], b["x"], b["y"], 270.0, 50.0, 1.0, Shots.FAM_DARK)
	var i := s.horde.index_of(b["hid"])
	s.horde.hp[i] = s.horde.max_hp[i] * 0.49
	s.step({})
	T.check("mini: below half its life it changes phase at once: what it made ends, 1.4 s",
		int(b["phase"]) == 2 and b["state"] == "transition" and T.near(b["timer"], 1.4, 0.02) and _of(s, b, "mini_lightning").is_empty() and _shots(s, b).is_empty())
	var M: Dictionary = b["mini"]
	M["rot"] = 0
	var guard := 0
	while b["state"] != "windup" and guard < 200:
		s.step({})
		guard += 1
	T.check("mini: its second phase plays its own rotation (the rune guardian: the rush first)", b["cast_key"] == "charge" and T.near(guard / 60.0, 1.4, 0.05),
		"%s %d" % [b["cast_key"], guard])

func test_thorns() -> void:
	var s := _sim()
	var b := _mini(s, "thornkeeper")
	_begin(s, b, "thorns")
	var p0 := _hero_at(s)
	T.check("mini: the thorns burst where she stands, r 58, 1.0 s, the throw's damage", _of(s, b, "mini_thorns").size() == 1
		and T.near(_of(s, b, "mini_thorns")[0]["r"], 58.0) and T.near(_of(s, b, "mini_thorns")[0]["warning"], 1.0) and T.near(_of(s, b, "mini_thorns")[0]["active"], 0.3)
		and T.near(_of(s, b, "mini_thorns")[0]["dmg"], _dmg(25.0, 30.0)) and b["cast"] == "Dornenfolge")
	s.hero.x += 120.0
	T.run(s, 21)
	s.hero.x += 120.0
	T.run(s, 21)
	T.run(s, 30)
	var L := _of(s, b, "mini_thorns")
	T.check("mini: two more follow her 0.34 s apart, each where she is then", L.size() == 3 and Vector2(L[0]["x"], L[0]["y"]).distance_to(p0) < 1.0
		and T.near(float(L[1]["x"]), p0.x + 120.0, 1.0) and T.near(float(L[2]["x"]), p0.x + 240.0, 1.0), str(L.size()))
	_begin(s, b, "thorns", 2)
	T.run(s, 80)
	T.check("mini: in the second phase three follow her", _of(s, b, "mini_thorns").size() == 4)

func test_cage() -> void:
	var s := _sim()
	var b := _mini(s, "thornkeeper")
	b["mini"]["rot"] = 3
	_begin(s, b, "cage")
	var c := _hero_at(s)
	var L := _of(s, b, "mini_thorns")
	var ring := 0
	var gap_free := true
	var mid := {}
	for h in L:
		var d := Vector2(h["x"], h["y"]).distance_to(c)
		if d < 1.0:
			mid = h
		elif T.near(d, 150.0, 1.0) and T.near(h["r"], 62.0) and T.near(h["warning"], 1.35) and T.near(h["dmg"], _dmg(25.0, 30.0)):
			ring += 1
			gap_free = gap_free and absf(U.adiff(U.pdir(c.x, c.y, h["x"], h["y"]), 135.0)) > 1.0
	T.check("mini: the cage: seven bursts of r 62 150 round her, 1.35 s, the gap where its count of attacks points (here the fourth of eight)",
		L.size() == 8 and ring == 7 and gap_free and b["cast"] == "Dornenkaefig")
	T.check("mini: then its middle, r 96, 0.8 s later with the strike's damage", not mid.is_empty() and T.near(mid["r"], 96.0) and T.near(mid["warning"], 2.15)
		and T.near(mid["dmg"], _dmg(25.0, 52.0)) and T.near(b["warning"], 2.15))
	_begin(s, b, "cage", 2)
	T.check("mini: in the second phase its ring is warned 1.15 s", T.near(_of(s, b, "mini_thorns")[0]["warning"], 1.15))

## Their plain blows: near her the fist, far a rift through the ground; no name, the damage of the throw.
func test_strikes() -> void:
	for key in ["sentinel", "warden", "thornkeeper"]:
		var s := _sim()
		var b := _mini(s, key)
		var minute: float = b["scaling"]["minute"]
		(b["def"] as BossDef).step_extra(s, b, {"a": "strike", "k": ""})
		var far := _of(s, b, "mini_rift")
		b["y"] = s.hero.y - 120.0
		b["state"] = "recovery"
		(b["def"] as BossDef).step_extra(s, b, {"a": "strike", "k": ""})
		var near := _of(s, b, "mini_fist")
		var want := _dmg(minute, (b["def"] as MINI).lob)
		T.check("mini: %s strikes with a rift from afar and with the fist near her, aimed at her, without a name" % key, far.size() == 1 and near.size() == 1 and b["cast"] == ""
			and T.near(far[0]["dmg"], want) and T.near(near[0]["dmg"], want) and Hazards.contains(near[0], s.hero.x, s.hero.y - Hazards.FEET)
			and Hazards.contains(far[0], s.hero.x, s.hero.y - Hazards.FEET), "%d %d" % [far.size(), near.size()])

## What a task did to her when she stood at p from `late` seconds before it falls on.
func _tried(s: Sim, b: Dictionary, name: String, walk: Callable, seconds: float) -> int:
	var n_hit := 0
	for n in int(seconds * 60.0):
		b["timer"] = 99.0 if b["state"] == "recovery" else b["timer"]
		walk.call(n / 60.0)
		s.hero.hp = s.hero.max_hp
		s.take_events()
		s.step({})
		for e in s.take_events():
			if e["t"] == "hero_hit" and s.last_hurt == name:
				n_hit += 1
	return n_hit

func test_rod() -> void:
	var got := {}
	for holds: bool in [true, false]:
		var s := _sim()
		var b := _mini(s, "sentinel")
		T.check("mini: Blitzableiter begins", (b["def"] as BossDef).step_extra(s, b, {"a": "task", "k": "rod"}) and b["cast"] == "Blitzableiter")
		var rod: Dictionary = _of(s, b, "mini_rod")[0]
		var chains := _of(s, b, "mini_chain")
		var open := 0
		for i in 4:                                      # one side of the square stays open
			var q := Vector2(rod["x"], rod["y"]) + Vector2(U.ldx(104.0, float(chains[0]["angle"]) + i * 90.0), U.ldy(104.0, float(chains[0]["angle"]) + i * 90.0))
			open += 1 if not chains.any(func(h): return Hazards.contains(h, q.x, q.y)) else 0
		T.check("mini: three chains round the stake, one side open, over before the bolt falls", chains.size() == 3 and open == 1
			and chains.all(func(h): return float(h["warning"]) + float(h["active"]) < float(rod["warning"])), "%d %d" % [chains.size(), open])
		var at := Vector2(rod["x"], float(rod["y"]) + Hazards.FEET) if holds else Vector2(s.hero.x, s.hero.y)
		got[holds] = _tried(s, b, "Blitzableiter", func(_t: float) -> void:
			s.hero.x = at.x
			s.hero.y = at.y, 4.0)
	T.check("mini: at the stake the bolt spares her, elsewhere it finds her", got[true] == 0 and got[false] == 1, str(got))

func test_halves() -> void:
	var got := {}
	for way in ["changes", "stays"]:
		var s := _sim()
		var b := _mini(s, "warden")
		(b["def"] as BossDef).step_extra(s, b, {"a": "task", "k": "halves"})
		var L := _of(s, b, "mini_half")
		var first: Dictionary = L[0]
		T.check("mini: Zwei Haelften: one half, 1.25 s later the other", L.size() == 2 and T.near(float(L[1]["warning"]) - float(L[0]["warning"]), 1.25)
			and T.near(absf(U.adiff(L[0]["angle"], L[1]["angle"])), 180.0) and b["cast"] == "Zwei Haelften")
		var c := Vector2(b["x"], b["y"])
		got[way] = _tried(s, b, "Zwei Haelften", func(t: float) -> void:
			var side := float(first["angle"]) + (180.0 if t < float(first["warning"]) + 0.4 or way == "stays" else 0.0)
			s.hero.x = c.x + U.ldx(120.0, side)
			s.hero.y = c.y + U.ldy(120.0, side), 4.2)
	T.check("mini: who changes over is spared, who stays is struck by the second half", got["changes"] == 0 and got["stays"] == 1, str(got))

func test_wreath() -> void:
	var got := {}
	for way in ["dances", "far", "near"]:
		var s := _sim()
		var b := _mini(s, "thornkeeper")
		(b["def"] as BossDef).step_extra(s, b, {"a": "task", "k": "wreath"})
		var c := Vector2(b["x"], b["y"])
		got[way] = _tried(s, b, "Dornenkranz", func(t: float) -> void:
			s.hero.x = c.x
			s.hero.y = c.y + (100.0 if way == "near" or way == "dances" and t < 2.9 else 230.0), 4.6)
	T.check("mini: Dornenkranz: first close to it, then away: who does both is spared", got["dances"] == 0 and got["far"] == 1 and got["near"] == 1, str(got))

func test_walk() -> void:
	var s := _sim()
	var b := _mini(s, "warden")
	b["y"] = s.hero.y - 400.0
	var y0: float = b["y"]
	T.run(s, 60)
	var went: float = float(b["y"]) - y0
	T.check("mini: between its attacks it walks toward her, at most 65 a second", went > 30.0 and went <= 65.0, "%.1f" % went)
	b["y"] = s.hero.y - 80.0
	var y1: float = b["y"]
	T.run(s, 30)
	T.check("mini: it stops near her (its body and 45 more)", T.near(b["y"], y1, 0.5))
	_begin(s, b, "lightning")
	var y2: float = b["y"]
	b["y"] = s.hero.y - 400.0
	y2 = b["y"]
	T.run(s, 30)
	T.check("mini: it stands while it warns", T.near(b["y"], y2, 0.01))

func test_far() -> void:
	var s := _sim()
	var b := _mini(s, "warden")
	b["x"] = s.hero.x
	b["y"] = s.hero.y - 900.0
	b["timer"] = 999.0
	b["mini"]["vx"] = 0.0
	var events: Array = []
	for n in int(6.1 * 60.0):
		b["state"] = "recovery"
		b["timer"] = 999.0
		b["y"] = s.hero.y - 900.0
		s.step({})
		if not T.events(s, "boss_blink_warn").is_empty():
			break
	events = T.events(s, "boss_blink_warn")
	T.check("mini: left 850 or more behind for 6 s it announces where it will come back near her", events.size() == 1 and b["state"] == "intro", str(events.size()))
	var to: Vector2 = b["mini"]["to"]
	T.run(s, 50)
	T.check("mini: 0.8 s later it stands there, 210 and its body from her", Vector2(b["x"], b["y"]).distance_to(to) < 1.0
		and U.pdist(to.x, to.y, s.hero.x, s.hero.y) >= 210.0 + 48.0 - 8.0 and U.pdist(to.x, to.y, s.hero.x, s.hero.y) < 400.0)

func test_death() -> void:
	var s := _sim()
	var b := _mini(s, "sentinel")
	var i := s.horde.index_of(b["hid"])
	s.horde.hp[i] = 0.0
	s.step({})
	var died: Array = T.events(s, "boss_death")
	var chest := false
	for p in s.pickups.list:
		chest = chest or p["kind"] == "chest"
	T.check("mini: when it falls a chest falls where it stood", died.size() == 1 and not died[0]["main"] and b["dying"] and chest and not s.population.hold)
	T.run(s, 70)
	T.check("mini: then it is gone", s.bosses.list.is_empty())

## Steps n times and gathers the events of the given kinds.
func _gather(s: Sim, n: int, kinds: Array) -> Array:
	var out: Array = []
	s.take_events()
	for k in n:
		s.step({})
		for e in s.take_events():
			if e["t"] in kinds:
				out.append(e)
	return out

## The boss place (dwp_step "arena", dwp_spawn_mini, dwp_spawn_boss): the miniboss of minute 25 waits in the hall and
## appears 2.5 s after she has entered it, across the middle from her; the fight stays in the hall; the final boss wakes
## from minute 30 once the miniboss is down and she is in the hall, and leaving it stops the waking. The lines of the
## hall come as in the template: "stir" and "seal" when the waking begins, not before (Course: the level closes first).
func test_hall() -> void:
	var s := _sim()
	var R: Rect2 = s.map.hall
	var c := R.get_center()
	T.check("hall: the temple has a hall, and the slots of minute 25 and 30 belong to it", R.has_area()
		and s.bosses.hall_owns(s, 4) and s.bosses.hall_owns(s, 5) and not s.bosses.hall_owns(s, 3))
	s.bosses.next_slot = 4
	s.time = 1500.0
	s.hero.x = c.x
	s.hero.y = R.end.y + 300.0
	var told := _gather(s, 120, ["hall_text", "course_begin"])
	T.check("hall: at minute 25 the level closes and no miniboss comes to her outside the hall, the hall says nothing yet",
		s.course.active() and s.bosses.list.is_empty() and told.size() == 1 and told[0]["t"] == "course_begin", str(told))
	s.hero.y = c.y + 140.0
	told = _gather(s, int(2.4 * 60.0), ["hall_text"])
	var early := s.bosses.list.size()
	var stir: bool = told.size() == 1 and told[0]["key"] == "stir"
	told = _gather(s, 12, ["hall_text"])
	var b: Dictionary = s.bosses.lead()
	T.check("hall: as she enters something stirs in the hall; 2.5 s later the Dornenhueter appears, a Waechter stands in her way",
		stir and early == 0 and not b.is_empty() and b["key"] == "thornkeeper" and b["slot"] == 4 and R.has_point(Vector2(b["x"], b["y"]))
		and told.size() == 1 and told[0]["key"] == "guard", "%d %s" % [early, str(told)])
	T.check("hall: it stands across the middle from her (north of the middle when she stands south)", float(b["y"]) < c.y + 140.0)
	b["x"] = R.position.x - 400.0
	s.step({})
	T.check("hall: the fight stays in the hall", float(b["x"]) >= R.position.x + 50.0 - 0.01, "%f" % b["x"])
	var H := s.horde
	H.hp[H.index_of(b["hid"])] = 0.0
	_gather(s, 90, [])
	T.check("hall: the miniboss is down", s.bosses.list.is_empty())
	s.time = 1800.0
	s.hero.y = R.end.y + 300.0
	told = _gather(s, 180, ["hall_text", "hall_stir"])
	T.check("hall: from minute 30 the final boss waits while she is outside, silent",
		s.bosses.list.is_empty() and told.is_empty(), str(told))
	s.hero.y = c.y + 140.0
	_gather(s, 60, [])
	s.hero.y = R.end.y + 300.0
	_gather(s, 120, [])
	T.check("hall: leaving the hall stops the waking", s.bosses.list.is_empty() and s.bosses.hall["boss_t"] < 0.0)
	s.hero.y = c.y + 140.0
	told = _gather(s, int(2.6 * 60.0), ["hall_text", "hall_stir"])
	b = s.bosses.lead()
	T.check("hall: 2.5 s after she is back in the hall the hydra wakes in her pool, the hall shakes and says so first",
		not b.is_empty() and b["key"] == "hydra" and b["slot"] == 5 and T.near(b["x"], s.map.boss.x) and T.near(b["y"], s.map.boss.y)
		and told.size() == 3 and told[0]["t"] == "hall_stir" and told[1]["key"] == "seal" and told[2]["key"] == "boss", str(told))
	T.check("hall: the course follows: in the hall with the final boss up", s.course.phase == "boss", s.course.phase)
	var t2 := _sim()
	t2.bosses.start_test(t2, "warden", 1)
	t2.bosses.next_slot = 6
	t2.time = 1800.0
	_gather(t2, 200, [])
	T.check("hall: the test mode has no boss place", t2.bosses.list.size() == 1 and not t2.bosses.hall["mini"])
