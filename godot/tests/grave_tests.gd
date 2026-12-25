extends RefCounted
## Tests of the Grabastronom (K81 package 3, scripts/sim/bosses/boss_grave.gd; court_def "grave" and court_grave of the
## GameMaker version): his moves, every cast with its numbers, his written fight, the change of phase and the ring of
## his last phase. The shared frame of the court bosses is tested in silk_tests.gd. Called from run_tests.gd.

var T                              # the runner (run_tests.gd)
const COURT := preload("res://scripts/sim/bosses/boss_court.gd")

func run_all(runner) -> void:
	T = runner
	test_spawn()
	test_moons()
	test_fall()
	test_sling()
	test_stars()
	test_axis()
	test_crater()
	test_eclipse()
	test_tail()
	test_script()
	test_strikes()
	test_task()
	test_phase()
	test_rage()

func _sim() -> Sim:
	var s: Sim = T.quiet()
	s.bosses.on = true
	s.test_no_death = true
	return s

## The astronomer of the given stage, his entry over, 300 above her.
func _grave(s: Sim, stage: int = 3) -> Dictionary:
	var b: Dictionary = s.bosses.start_test(s, "grave", stage)
	b["x"] = s.hero.x
	b["y"] = s.hero.y - 300.0
	b["state"] = "recovery"
	b["timer"] = 99.0
	return b

func _of(s: Sim, b: Dictionary, kind: String) -> Array:
	var out: Array = []
	for h in s.hazards.list:
		if int(h["owner"]) == int(b["hid"]) and h["kind"] == kind:
			out.append(h)
	return out

func _begin(s: Sim, b: Dictionary, key: String, phase: int = 1) -> void:
	s.hazards.drop_owner(b["hid"])
	b["phase"] = phase
	b["court"]["phase"] = phase
	(b["def"] as BossDef).begin(s, b, key, -1)

## His place and the heroine's at the cast: [o, t, angle from him to the heroine].
func _aim(s: Sim, b: Dictionary) -> Array:
	var o := Vector2(b["x"], b["y"])
	var t := Vector2(s.hero.x, s.hero.y - Hazards.FEET)
	return [o, t, U.pdir(o.x, o.y, t.x, t.y)]

func _at(h: Dictionary, p: Vector2, tol: float = 0.5) -> bool:
	return Vector2(h["x"], h["y"]).distance_to(p) < tol

func _orbits(h: Dictionary) -> bool:
	return h.has("path") and h["path"]["orbit"]

func test_spawn() -> void:
	var s := _sim()
	var b: Dictionary = s.bosses.start_test(s, "grave", 3)
	var H := s.horde
	var i := H.index_of(b["hid"])
	var def: BossDef = b["def"]
	T.check("grave: the test mode brings him as in minute 30", i >= 0 and b["unlocked"] == 9
		and T.near(H.max_hp[i], Bosses.HP_FACTOR * 9200.0 * 14.5 * T.level_hp, 1.0) and T.near(H.body_r[i], 50.0), "%f" % H.max_hp[i])
	T.check("grave: his name, his nine moves and his Vernichtungsangriff", b["name"] == "DER GRABASTRONOM" and def.abilities.size() == 9
		and def.label("grave_moon") == "Steinmond" and def.label("grave_fall") == "Himmelssturz" and def.enrage_name == "Ewige Nacht"
		and T.near(def.contact, 16.0) and T.near(def.intro, 1.2) and def is COURT and T.near(def.height, 182.0))
	T.check("grave: he changes his phase at 75, 50 and 25 % of his life", def.phase_of(0.76) == 1 and def.phase_of(0.75) == 2
		and def.phase_of(0.5) == 3 and def.phase_of(0.25) == 4)
	T.check("grave: he is no boss of the temple's minutes (his level comes later)", not T.main_order.has("grave")
		and Bosses.DEFS.has("grave"))

func test_moons() -> void:
	var s := _sim()
	var b := _grave(s)
	var A := _aim(s, b)
	var o: Vector2 = A[0]
	var a: float = A[2]
	_begin(s, b, "grave_moon")
	var m := _of(s, b, "grave_moon")
	T.check("grave: Steinmond sets one moon on an orbit round him, 258 wide and 148 deep", m.size() == 1 and _orbits(m[0])
		and _at(m[0], o + Vector2(U.ldx(258.0, a), U.ldy(148.0, a))) and T.near(m[0]["r"], 34.0) and T.near(m[0]["path"]["turn"], 300.0)
		and T.near(m[0]["path"]["cx"], o.x) and T.near(m[0]["path"]["cy"], o.y))
	T.check("grave: it waits 1.35 and travels 3.35 with the damage of a stomp and his cue", m.size() == 1 and T.near(m[0]["warning"], 1.35)
		and T.near(m[0]["active"], 3.35) and m[0]["hit_once"] and T.near(m[0]["dmg"], 64.0 * float(b["scaling"]["damage"]))
		and (m[0]["cue"] as Array) == ["e_earth_cast", "f_wirbel"] and T.near(b["active"], 3.4))
	for n in int((1.35 + 3.35 * 0.5) * 60.0):
		s.step({})
	var half := Hazards.path_point(m[0]["path"], 0.5)
	T.check("grave: the moon travels round its orbit", _at(m[0], half, 10.0) and half.distance_to(o + Vector2(U.ldx(258.0, a + 150.0), U.ldy(148.0, a + 150.0))) < 0.5,
		"%s %s" % [Vector2(m[0]["x"], m[0]["y"]), half])
	_begin(s, b, "grave_twin")
	var t2 := _of(s, b, "grave_moon")
	T.check("grave: Doppelgestirn sets a second moon 120 degrees on, on a steeper orbit the other way", t2.size() == 2
		and T.near(t2[1]["path"]["rx"], 148.0) and T.near(t2[1]["path"]["ry"], 235.0) and T.near(t2[1]["path"]["turn"], -300.0)
		and T.near(t2[1]["path"]["a0"], a + 120.0) and T.near(t2[0]["path"]["rx"], 258.0) and T.near(t2[1]["warning"], 1.4))

func test_fall() -> void:
	var s := _sim()
	var b := _grave(s)
	var A := _aim(s, b)
	var t: Vector2 = A[1]
	_begin(s, b, "grave_fall", 4)
	var m := _of(s, b, "grave_moon")
	var orbit := m.filter(func(h): return _orbits(h))
	var launch := m.filter(func(h): return not _orbits(h))
	var ok := orbit.size() == 3 and launch.size() == 3
	for i in mini(orbit.size(), launch.size()):
		var end := Hazards.path_point(orbit[i]["path"], 1.0)
		var P: Dictionary = launch[i]["path"]
		var to := Vector2(P["tx"], P["ty"])
		var d := U.pdir(end.x, end.y, t.x, t.y)
		ok = (ok and _at(launch[i], end) and launch[i].get("release", false) and T.near(launch[i]["warning"], 1.6 + 3.35)
			and T.near(launch[i]["active"], 1.9) and to.distance_to(end + Vector2(U.ldx(730.0, d), U.ldy(730.0, d))) < 0.5)
	T.check("grave: in the Himmelssturz three moons leave their orbits where they end and fly 730 on toward her place", ok)
	var H := s.horde
	H.hp[H.index_of(b["hid"])] = H.max_hp[H.index_of(b["hid"])] * 0.2    # in his last phase, so it does not change
	s.hero.x += 300.0                                  # she runs: their aim stays where she stood
	for n in int((1.6 + 3.35 + 1.9) * 60.0) + 2:
		s.step({})
	var reached := launch.all(func(h): return Vector2(h["x"], h["y"]).distance_to(Vector2(h["path"]["tx"], h["path"]["ty"])) < 8.0)
	T.check("grave: they fly to the place fixed at the cast", reached, str(launch.map(func(h): return [h["x"], h["y"], h["age"]])))

func test_sling() -> void:
	var s := _sim()
	var b := _grave(s)
	var A := _aim(s, b)
	var o: Vector2 = A[0]
	var t: Vector2 = A[1]
	var a: float = A[2]
	_begin(s, b, "grave_sling")
	var m := _of(s, b, "grave_moon")
	var from := o + Vector2(U.ldx(118.0, a + 90.0), U.ldy(118.0, a + 90.0))
	var d := U.pdir(from.x, from.y, t.x, t.y)
	T.check("grave: Steinschleuder throws a moon from his side, 840 through her place", m.size() == 1 and _at(m[0], from)
		and not _orbits(m[0]) and Vector2(m[0]["path"]["tx"], m[0]["path"]["ty"]).distance_to(from + Vector2(U.ldx(840.0, d), U.ldy(840.0, d))) < 0.5
		and T.near(m[0]["warning"], 1.2) and T.near(m[0]["active"], 2.4) and T.near(m[0]["dmg"], 38.0 * float(b["scaling"]["damage"])))

func test_stars() -> void:
	var s := _sim()
	var b := _grave(s)
	s.hero.x += 500.0                                  # far from him
	var A := _aim(s, b)
	var a: float = A[2]
	_begin(s, b, "grave_star")
	var F: Array = b["court"]["flights"]
	var start: float = b["court"]["start"]
	var ok := F.size() == 3
	for i in F.size():
		ok = (ok and T.near(F[i]["at"], start + 1.1 + 0.42 * i) and F[i]["count"] == 9 and T.near(F[i]["delta"], 40.0)
			and T.near(F[i]["dir"], a + 14.0 * i) and T.near(F[i]["speed"], 192.0) and T.near(F[i]["bend"], 9.0))
	T.check("grave: Sternenstaub readies three fans of nine stars, each turned 14 further and 0.42 later", ok)
	for n in int((1.1 + 0.42 * 2 + 0.1) * 60.0):
		s.step({})
	var stars := s.shots.n == 27
	for k in s.shots.n:
		stars = stars and s.shots.fam[k] == Shots.FAM_STAR
	T.check("grave: 27 stars of gold fly", stars, "%d" % s.shots.n)
	T.check("grave: every family of shots has its colour and size in the picture and its light when it hits",
		WorldView.SHOT_COL.size() > Shots.FAM_STAR and WorldView.SHOT_SIZE.size() > Shots.FAM_STAR and Fx.FAM_COL.size() > Shots.FAM_STAR)

func test_axis() -> void:
	var s := _sim()
	var b := _grave(s)
	var A := _aim(s, b)
	var o: Vector2 = A[0]
	var a: float = A[2]
	_begin(s, b, "grave_axis")
	var r := _of(s, b, "grave_axis")
	T.check("grave: Polachse casts two rays from him, opposite each other", r.size() == 2 and _at(r[0], o) and _at(r[1], o)
		and absf(U.adiff(r[0]["angle"], a - 35.0)) < 0.01 and absf(U.adiff(r[1]["angle"], a + 145.0)) < 0.01 and T.near(r[0]["r"], 850.0)
		and T.near(r[0]["width"], 28.0))
	T.check("grave: the axis turns 88 degrees while it burns 2.3", r.size() == 2 and T.near(float(r[0]["sweep_to"]) - float(r[0]["sweep_from"]), 88.0)
		and T.near(float(r[1]["sweep_to"]) - float(r[1]["sweep_from"]), 88.0) and T.near(r[0]["active"], 2.3) and T.near(r[0]["warning"], 1.4)
		and T.near(r[0]["dmg"], 36.0 * float(b["scaling"]["damage"])))

func test_crater() -> void:
	var s := _sim()
	var b := _grave(s)
	var A := _aim(s, b)
	var t: Vector2 = A[1]
	var a: float = A[2]
	_begin(s, b, "grave_crater")
	var c := _of(s, b, "grave_crater")
	var w := _of(s, b, "grave_wave")
	T.check("grave: Mondkrater drops a moon on her place, 94 wide, for 0.42", c.size() == 1 and _at(c[0], t) and T.near(c[0]["r"], 94.0)
		and c[0]["shape"] == "circle" and T.near(c[0]["warning"], 1.5) and T.near(c[0]["active"], 0.42) and T.near(c[0]["dmg"], 42.0 * float(b["scaling"]["damage"])))
	T.check("grave: its ring of dust runs out 0.81 later from 172 to 232, a gap of 80 toward him turned away", w.size() == 1 and _at(w[0], t)
		and w[0]["shape"] == "ring" and T.near(w[0]["r"], 232.0) and T.near(w[0]["inner"], 172.0) and T.near(w[0]["warning"], 1.5 + 0.81)
		and T.near(w[0]["active"], 0.72) and T.near(w[0]["gap_w"], 80.0) and absf(U.adiff(w[0]["gap_a"], a)) < 0.01 and T.near(w[0]["lead"], 1.5))

func test_eclipse() -> void:
	var s := _sim()
	var b := _grave(s)
	var A := _aim(s, b)
	var t: Vector2 = A[1]
	_begin(s, b, "grave_eclipse")
	var e := _of(s, b, "grave_eclipse")
	var c := _of(s, b, "grave_crater")
	T.check("grave: Finsternis closes a ring of darkness 44 wide round her, from 366 to 80, its gap of 100 turning", e.size() == 1 and _at(e[0], t)
		and T.near(e[0]["r"], 366.0) and T.near(e[0]["inner"], 322.0) and T.near(e[0]["grow_from"], 366.0) and T.near(e[0]["grow_to"], 80.0)
		and T.near(e[0]["gap_w"], 100.0) and T.near(e[0]["spin"], -25.0) and T.near(e[0]["warning"], 1.55) and T.near(e[0]["active"], 2.1))
	T.check("grave: then a moon falls in its middle", c.size() == 1 and _at(c[0], t) and T.near(c[0]["r"], 69.0)
		and T.near(c[0]["warning"], 1.55 + 1.07) and T.near(c[0]["active"], 0.52))
	for n in int((1.55 + 1.05) * 60.0):
		s.step({})
	T.check("grave: the darkness has closed half way and keeps its width", absf(float(e[0]["r"]) - 223.0) < 6.0
		and T.near(float(e[0]["r"]) - float(e[0]["inner"]), 44.0), "%f" % e[0]["r"])

func test_tail() -> void:
	var s := _sim()
	var b := _grave(s)
	var A := _aim(s, b)
	var t: Vector2 = A[1]
	var a: float = A[2]
	_begin(s, b, "grave_tail")
	var c := _of(s, b, "grave_crater")
	var ok := c.size() == 8
	for k in c.size():
		var i := k - 3
		ok = (ok and _at(c[k], t + Vector2(U.ldx(84.0 * i, a), U.ldy(84.0 * i, a))) and T.near(c[k]["r"], 53.0)
			and T.near(c[k]["warning"], 1.4 + k * 0.29) and T.near(c[k]["active"], 0.49))
	T.check("grave: Kometenschweif drops eight craters along his aim through her place, 84 apart, one after another", ok)

func test_script() -> void:
	var s := _sim()
	var b := _grave(s, 3)
	b["timer"] = 0.0
	var order: Array = []
	var says: Array = []
	var was := ""
	for n in 60 * 20:
		s.step({})
		if b["state"] == "windup" and was != "windup":
			order.append(b["cast_key"])
		was = b["state"]
		for x in s.bosses.banner:
			if not says.has(x["text"]):
				says.append(x["text"])
	T.check("grave: his fight begins as written", order.size() >= 4 and order.slice(0, 5) == ["strike", "grave_moon", "strike", "grave_sling", "task"], str(order))
	T.check("grave: the phase is said with its title", says.has("Phase 1 - Erste Bahn"), str(says))
	var def: BossDef = b["def"]
	var T3: Array = def.timeline(b, 3)["steps"]
	T.check("grave: the third phase brings the darkness once, then repeats from the twin moons", def.timeline(b, 3)["loop"] == 2
		and T3[1]["k"] == "grave_eclipse" and T3[2]["a"] == "strike" and T3[3]["k"] == "grave_twin" and T.near(T3[3]["cut"], 0.3)
		and T3[5]["a"] == "rest" and T3[6] == {"a": "task", "k": "shade"} and T3[-1]["k"] == "grave_axis", str(T3))
	var T4: Array = def.timeline(b, 4)["steps"]
	T.check("grave: the last phase opens with the Himmelssturz, then a moon cuts in", T4[1]["k"] == "grave_fall" and T4[2]["a"] == "rest"
		and T4[4]["k"] == "grave_eclipse" and T4[5]["k"] == "grave_moon" and T.near(T4[5]["cut"], 0.3) and T4[-2]["k"] == "grave_crater", str(T4))
	var s2 := _sim()
	var b2 := _grave(s2, 1)
	b2["timer"] = 0.0
	var seen := {}
	for n in 60 * 34:
		s2.step({})
		if b2["state"] == "windup":
			seen[b2["cast_key"]] = true
	T.check("grave: with three moves he uses his first three only", seen.keys().all(func(k): return k in ["grave_moon", "grave_sling", "grave_star", "strike", "task"])
		and seen.size() == 5, str(seen.keys()))

func test_strikes() -> void:
	var s := _sim()
	var b := _grave(s)
	var def: BossDef = b["def"]
	b["y"] = s.hero.y - 180.0
	T.check("grave: a plain strike has no name bar and a short rest", def.step_extra(s, b, {"a": "strike", "k": "chain"}) and b["cast"] == ""
		and _of(s, b, "grave_chain").size() == 1 and T.near(def.rest(b), 0.4) and Hazards.contains(_of(s, b, "grave_chain")[0], s.hero.x, s.hero.y - Hazards.FEET))
	s.hazards.drop_owner(b["hid"])
	b["y"] = s.hero.y - 420.0
	def.step_extra(s, b, {"a": "strike", "k": "chain"})
	T.check("grave: she keeps away: a fist of moon stone falls on her instead", _of(s, b, "grave_chain").is_empty() and _of(s, b, "grave_crater").size() == 1
		and Hazards.contains(_of(s, b, "grave_crater")[0], s.hero.x, s.hero.y - Hazards.FEET))

func test_task() -> void:
	var s := _sim()
	var b := _grave(s)
	(b["def"] as BossDef).step_extra(s, b, {"a": "task", "k": "shade"})
	var moons := _of(s, b, "grave_cover")
	var g: Dictionary = _of(s, b, "grave_glare")[0]
	var o := Vector2(g["x"], g["y"])
	var ok := moons.size() == 3 and (g["covers"] as Array).size() == 3
	var near := INF
	for m in moons:
		var q := Vector2(m["x"], m["y"])
		var p := q + (q - o).normalized() * 90.0            # behind it
		var f := q - (q - o).normalized() * 70.0            # before it
		ok = ok and not Hazards.contains(g, p.x, p.y) and Hazards.contains(g, f.x, f.y) and float(m["warning"]) + 1.8 < float(g["warning"])
		near = minf(near, p.distance_to(Vector2(s.hero.x, s.hero.y - Hazards.FEET)))
	T.check("grave: Hinter den Mond: three moons fall first, only behind them there is shadow", b["cast"] == "Hinter den Mond" and ok)
	T.check("grave: she reaches the nearest shadow in time", near / 204.0 < float(g["warning"]) - 1.5, "%f" % near)
	for hides in [true, false]:
		var s2 := _sim()
		var b2 := _grave(s2)
		(b2["def"] as BossDef).step_extra(s2, b2, {"a": "task", "k": "shade"})
		var g2: Dictionary = _of(s2, b2, "grave_glare")[0]
		var q: Vector2 = g2["covers"][0]
		var p := q + (q - Vector2(g2["x"], g2["y"])).normalized() * (90.0 if hides else -100.0)
		var by := ""
		for n in int((float(g2["warning"]) + 0.6) * 60.0):
			if float(g2["age"]) > 2.2:
				s2.hero.x = p.x
				s2.hero.y = p.y + Hazards.FEET
			else:
				s2.hero.hp = s2.hero.max_hp
			s2.step({})
			for e in s2.take_events():                      # it may take her whole life: she stands up again at once
				if by == "" and e["t"] == "hero_hit" and float(g2["age"]) > 2.2:
					by = s2.last_hurt
		T.check("grave: %s" % ("the moon keeps his light off her" if hides else "before the moon it burns her"), (by == "Hinter den Mond") != hides, by)

func test_phase() -> void:
	var s := _sim()
	var b := _grave(s)
	_begin(s, b, "grave_twin")
	(b["def"] as BossDef).begin(s, b, "grave_star", -1)
	b["state"] = "recovery"
	b["timer"] = 0.0
	var H := s.horde
	var i := H.index_of(b["hid"])
	H.hp[i] = H.max_hp[i] * 0.7
	for n in 5:
		s.step({})
	T.check("grave: a change of phase ends his moons and the stars still to come", b["state"] == "transition" and _of(s, b, "grave_moon").is_empty()
		and (b["court"]["flights"] as Array).is_empty())

func test_rage() -> void:
	var s := _sim()
	var b := _grave(s)
	var C: Dictionary = b["court"]
	b["phase"] = 4
	C["phase"] = 4
	C["p4"] = COURT.RAGE_AFTER - 0.01
	s.step({})
	var said := false
	for x in s.bosses.banner:
		said = said or x["text"] == "Himmelssturz"
	T.check("grave: after 150 s of the last phase he calls the fall of the sky", C["rage"] and said)
	_begin(s, b, "grave_axis", 4)
	var r := _of(s, b, "grave_rage")
	T.check("grave: from then on a ring of night closes round her with every cast", r.size() == 1 and T.near(r[0]["r"], 310.0)
		and T.near(r[0]["inner"], 282.0) and T.near(r[0]["grow_to"], 65.0) and T.near(r[0]["warning"], 1.4 + 0.5) and T.near(r[0]["active"], 2.25))
	_begin(s, b, "grave_fall", 4)
	T.check("grave: the fall of the sky brings no ring", _of(s, b, "grave_rage").is_empty())
