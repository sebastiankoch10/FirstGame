extends RefCounted
## Tests of the Aschebraut (K81 package 3, scripts/sim/bosses/boss_ash.gd; court_def "ash", court_ash and court_dance of
## the GameMaker version): her moves, her dances with their trains of ash, every other cast with its numbers, her written
## fight, the change of phase and the ring of her last phase. The shared frame of the court bosses is tested in
## silk_tests.gd. Called from run_tests.gd.

var T                              # the runner (run_tests.gd)
const COURT := preload("res://scripts/sim/bosses/boss_court.gd")

func run_all(runner) -> void:
	T = runner
	test_spawn()
	test_step()
	test_waltz()
	test_vow()
	test_turn()
	test_bloom()
	test_train()
	test_coal()
	test_kiss()
	test_ribbon()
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

## The bride of the given stage, her entry over, 300 above her.
func _ash(s: Sim, stage: int = 3) -> Dictionary:
	var b: Dictionary = s.bosses.start_test(s, "ash", stage)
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

## Her place and the heroine's at the cast: [o, t, angle from her to the heroine].
func _aim(s: Sim, b: Dictionary) -> Array:
	var o := Vector2(b["x"], b["y"])
	var t := Vector2(s.hero.x, s.hero.y - Hazards.FEET)
	return [o, t, U.pdir(o.x, o.y, t.x, t.y)]

func _at(h: Dictionary, p: Vector2, tol: float = 0.5) -> bool:
	return Vector2(h["x"], h["y"]).distance_to(p) < tol

## Where a strip ends.
func _end(h: Dictionary) -> Vector2:
	return Vector2(h["x"], h["y"]) + Vector2(U.ldx(h["r"], h["angle"]), U.ldy(h["r"], h["angle"]))

## The steps of a dance form one way: each starts where the one before ended, at the points of her path.
func _joined(L: Array, path: Array) -> bool:
	if L.size() != path.size() - 1:
		return false
	for i in L.size():
		if not _at(L[i], path[i], 0.6) or _end(L[i]).distance_to(path[i + 1]) > 0.6:
			return false
	return true

func test_spawn() -> void:
	var s := _sim()
	var b: Dictionary = s.bosses.start_test(s, "ash", 3)
	var H := s.horde
	var i := H.index_of(b["hid"])
	var def: BossDef = b["def"]
	T.check("ash: the test mode brings her as in minute 30", i >= 0 and b["unlocked"] == 9
		and T.near(H.max_hp[i], Bosses.HP_FACTOR * 9200.0 * 14.5 * T.level_hp, 1.0) and T.near(H.body_r[i], 39.0), "%f" % H.max_hp[i])
	T.check("ash: her name, her nine moves and her Vernichtungsangriff", b["name"] == "DIE ASCHEBRAUT" and def.abilities.size() == 9
		and def.label("ash_step") == "Erster Schritt" and def.label("ash_vow") == "Letzter Schwur" and def.enrage_name == "Aschenhochzeit"
		and def is COURT and T.near(def.height, 164.0))
	T.check("ash: she changes her phase at 75, 50 and 25 % of her life", def.phase_of(0.76) == 1 and def.phase_of(0.75) == 2
		and def.phase_of(0.5) == 3 and def.phase_of(0.25) == 4)
	T.check("ash: she is no boss of the temple's minutes (her level comes later)", not T.main_order.has("ash")
		and Bosses.DEFS.has("ash"))

func test_step() -> void:
	var s := _sim()
	var b := _ash(s)
	var A := _aim(s, b)
	var o: Vector2 = A[0]
	var t: Vector2 = A[1]
	_begin(s, b, "ash_step")
	var C: Dictionary = b["court"]
	var L := _of(s, b, "ash_trail")
	var path: Array = C["path"]
	T.check("ash: Erster Schritt is one step from her place to the heroine's, a train 32 wide", L.size() == 1 and path.size() == 2
		and (path[0] as Vector2).distance_to(o) < 0.5 and (path[1] as Vector2).distance_to(t) < 60.0 and _joined(L, path)
		and T.near(L[0]["width"], 32.0), str(path))
	T.check("ash: it burns after the warning of 1.3 for 1.05 with the damage of an arc and her cue", L.size() == 1
		and T.near(L[0]["warning"], 1.3) and T.near(L[0]["active"], 1.05) and L[0]["hit_once"]
		and T.near(L[0]["dmg"], 32.0 * float(b["scaling"]["damage"])) and (L[0]["cue"] as Array) == ["f_schritt", "e_fire_cast"])
	T.check("ash: the train is laid while she dances it, in 78 % of the warning", L.size() == 1 and T.near(L[0]["trace_start"], 0.0)
		and T.near(L[0]["trace_duration"], 1.3 * 0.78) and C["run"] and T.near(C["duration"], 1.3 * 0.78))
	s.hero.x += 200.0                                  # she steps aside: the bodies do not overlap
	for n in int(1.3 * 0.78 * 60.0) + 2:
		s.step({})
	T.check("ash: she dances along her way and stands at its end", Vector2(b["x"], b["y"]).distance_to(path[1]) < 1.0 and not C["run"],
		"%s %s" % [Vector2(b["x"], b["y"]), path[1]])

func test_waltz() -> void:
	var s := _sim()
	var b := _ash(s)
	var A := _aim(s, b)
	var t: Vector2 = A[1]
	var a: float = A[2]
	_begin(s, b, "ash_waltz")
	var C: Dictionary = b["court"]
	var L := _of(s, b, "ash_trail")
	var path: Array = C["path"]
	var ok := L.size() == 3 and _joined(L, path)
	for i in L.size():
		var d := a + (95.0 if (i + 1) % 2 == 0 else -75.0)
		var q := t + Vector2(U.ldx(165.0, d), U.ldy(126.0, d))
		ok = (ok and (path[i + 1] as Vector2).distance_to(q) < 60.0 and T.near(L[i]["warning"], 1.4 + i * 0.17)
			and T.near(L[i]["trace_start"], i * 1.4 * 0.78 / 3.0) and T.near(L[i]["trace_duration"], 1.4 * 0.78 / 3.0))
	T.check("ash: Walzerschritt dances three steps round her, to either side, one burning 0.17 after the other", ok, str(path))

func test_vow() -> void:
	var s := _sim()
	var b := _ash(s)
	var A := _aim(s, b)
	var t: Vector2 = A[1]
	var a: float = A[2]
	_begin(s, b, "ash_vow", 4)
	var C: Dictionary = b["court"]
	var L := _of(s, b, "ash_trail")
	var path: Array = C["path"]
	var ok := L.size() == 12 and _joined(L, path)
	for i in L.size():
		var d := a + 360.0 * (i + 1) / 12.0
		ok = ok and (path[i + 1] as Vector2).distance_to(t + Vector2(U.ldx(165.0, d), U.ldy(126.0, d))) < 60.0
		ok = ok and T.near(L[i]["warning"], 1.7 + i * 0.17) and T.near(L[i]["trace_duration"], 1.7 * 0.78 / 12.0)
	T.check("ash: Letzter Schwur dances twelve steps once round her, the circle closed", ok and T.near(L[0]["dmg"], 42.0 * float(b["scaling"]["damage"])), str(path))
	var free := true
	for q in path.slice(1):
		free = free and (b["def"] as COURT)._free(s, (q as Vector2).x, (q as Vector2).y)
	T.check("ash: every point of her dance is a free place for her body", free)

func test_turn() -> void:
	var s := _sim()
	var b := _ash(s)
	var A := _aim(s, b)
	var o: Vector2 = A[0]
	var a: float = A[2]
	_begin(s, b, "ash_turn")
	var r := _of(s, b, "ash_ring")
	T.check("ash: Pirouette turns a ring of fire round her, 213 out and 76 wide, its gap of 108 turning fast", r.size() == 1 and _at(r[0], o)
		and T.near(r[0]["r"], 213.0) and T.near(r[0]["inner"], 137.0) and T.near(r[0]["gap_w"], 108.0) and absf(U.adiff(r[0]["gap_a"], a + 60.0)) < 0.01
		and T.near(r[0]["spin"], 115.0) and T.near(r[0]["warning"], 1.3) and T.near(r[0]["active"], 1.7) and T.near(r[0]["dmg"], 32.0 * float(b["scaling"]["damage"])))

func test_bloom() -> void:
	var s := _sim()
	var b := _ash(s)
	s.hero.x += 500.0                                  # far from her
	var A := _aim(s, b)
	var a: float = A[2]
	_begin(s, b, "ash_bloom")
	var F: Array = b["court"]["flights"]
	var start: float = b["court"]["start"]
	var ok := F.size() == 2
	for k in F.size():
		var i := -1 if k == 0 else 1
		ok = (ok and T.near(F[k]["at"], start + 1.1 + (i + 1) * 0.27) and F[k]["count"] == 6 and T.near(F[k]["delta"], 24.0)
			and T.near(F[k]["dir"], a) and T.near(F[k]["speed"], 191.0) and T.near(F[k]["bend"], i * 27.0))
	T.check("ash: Rosenwurf readies two fans of six roses, curving to either side, the second 0.54 later", ok)
	for n in int((1.1 + 0.54 + 0.1) * 60.0):
		s.step({})
	var roses := s.shots.n == 12
	for k in s.shots.n:
		roses = roses and s.shots.fam[k] == Shots.FAM_ROSE
	T.check("ash: 12 burning roses fly", roses, "%d" % s.shots.n)
	T.check("ash: every family of shots has its colour and size in the picture and its light when it hits",
		WorldView.SHOT_COL.size() > Shots.FAM_ROSE and WorldView.SHOT_SIZE.size() > Shots.FAM_ROSE and Fx.FAM_COL.size() > Shots.FAM_ROSE)

func test_train() -> void:
	var s := _sim()
	var b := _ash(s)
	var A := _aim(s, b)
	var o: Vector2 = A[0]
	var a: float = A[2]
	_begin(s, b, "ash_train")
	var r := _of(s, b, "ash_train")
	var ok := r.size() == 3
	for k in r.size():
		var i := k - 1
		ok = (ok and _at(r[k], o + Vector2(U.ldx(i * 115.0, a + 90.0), U.ldy(i * 115.0, a + 90.0))) and absf(U.adiff(r[k]["angle"], a)) < 0.01
			and T.near(r[k]["r"], 905.0) and T.near(r[k]["width"], 43.0) and T.near(r[k]["warning"], 1.5 + absi(i) * 0.78) and T.near(r[k]["active"], 1.1))
	T.check("ash: Schleppe lays three trains toward her, 115 apart, the outer two 0.78 after the middle one", ok
		and T.near(r[0]["dmg"], 36.0 * float(b["scaling"]["damage"])))

func test_coal() -> void:
	var s := _sim()
	var b := _ash(s)
	var A := _aim(s, b)
	var t: Vector2 = A[1]
	var a: float = A[2]
	_begin(s, b, "ash_coal")
	var z := _of(s, b, "ash_rose")
	var ok := z.size() == 8
	for i in z.size():
		ok = (ok and _at(z[i], t + Vector2(U.ldx(i * 34.0, a + 137.0 * i), U.ldy(i * 34.0, a + 137.0 * i))) and T.near(z[i]["r"], 52.0)
			and z[i]["shape"] == "circle" and T.near(z[i]["warning"], 1.4 + i * 0.26) and T.near(z[i]["active"], 0.58))
	T.check("ash: Kohleregen drops eight roses in a spiral out from her place, one after another", ok
		and T.near(z[0]["dmg"], 38.0 * float(b["scaling"]["damage"])))

func test_kiss() -> void:
	var s := _sim()
	var b := _ash(s)
	var A := _aim(s, b)
	var t: Vector2 = A[1]
	var a: float = A[2]
	_begin(s, b, "ash_kiss")
	var z := _of(s, b, "ash_rose")
	var r := _of(s, b, "ash_ring")
	T.check("ash: Glutkuss strikes her place, 78 wide, and 1.65 later again", z.size() == 2 and _at(z[0], t) and _at(z[1], t)
		and T.near(z[0]["r"], 78.0) and T.near(z[0]["warning"], 1.25) and T.near(z[0]["active"], 0.41)
		and T.near(z[1]["warning"], 1.25 + 1.65) and T.near(z[1]["active"], 0.4) and T.near(z[0]["dmg"], 24.0 * float(b["scaling"]["damage"])))
	T.check("ash: between them a ring 188 out and 77 wide, its gap of 96 across her aim", r.size() == 1 and _at(r[0], t)
		and T.near(r[0]["r"], 188.0) and T.near(r[0]["inner"], 111.0) and T.near(r[0]["warning"], 1.25 + 0.8) and T.near(r[0]["active"], 0.65)
		and absf(U.adiff(r[0]["gap_a"], a + 90.0)) < 0.01 and T.near(r[0]["gap_w"], 96.0) and T.near(r[0]["spin"], 0.0))

func test_ribbon() -> void:
	var s := _sim()
	var b := _ash(s)
	var A := _aim(s, b)
	var o: Vector2 = A[0]
	var a: float = A[2]
	_begin(s, b, "ash_ribbon")
	var r := _of(s, b, "ash_train")
	T.check("ash: Flammenband sends two ribbons from her, opposite each other, sweeping 158 degrees for 2.8", r.size() == 2
		and _at(r[0], o) and _at(r[1], o) and absf(U.adiff(r[0]["angle"], a - 55.0)) < 0.01 and absf(U.adiff(r[1]["angle"], a + 125.0)) < 0.01
		and T.near(r[0]["r"], 490.0) and T.near(r[0]["width"], 32.0) and T.near(float(r[0]["sweep_to"]) - float(r[0]["sweep_from"]), 158.0)
		and T.near(r[0]["warning"], 1.5) and T.near(r[0]["active"], 2.8) and T.near(r[0]["dmg"], 32.0 * float(b["scaling"]["damage"])))

func test_script() -> void:
	var s := _sim()
	var b := _ash(s, 3)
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
	T.check("ash: her fight begins as written", order.size() >= 4 and order.slice(0, 5) == ["strike", "ash_step", "strike", "ash_turn", "task"], str(order))
	T.check("ash: the phase is said with its title", says.has("Phase 1 - Einladung"), str(says))
	var def: BossDef = b["def"]
	var T2: Array = def.timeline(b, 2)["steps"]
	T.check("ash: the second phase waltzes, lays her trains, rests, throws roses, sets her task and steps", T2[2]["k"] == "ash_waltz"
		and T2[3]["k"] == "ash_train" and T2[4]["a"] == "rest" and T2[6]["k"] == "ash_bloom" and T2[7] == {"a": "task", "k": "steps"}
		and T2[9]["k"] == "ash_step", str(T2))
	var T3: Array = def.timeline(b, 3)["steps"]
	T.check("ash: the third phase brings the coals once, then repeats from the kiss", def.timeline(b, 3)["loop"] == 2
		and T3[1]["k"] == "ash_coal" and T3[3]["k"] == "ash_kiss" and T3[5]["a"] == "rest" and T3[6] == {"a": "task", "k": "steps"}
		and T3[8]["k"] == "ash_ribbon" and T3[-1]["k"] == "ash_turn", str(T3))
	var T4: Array = def.timeline(b, 4)["steps"]
	T.check("ash: the last phase opens with her last vow, then roses cut in", T4[1]["k"] == "ash_vow" and T4[2]["a"] == "rest"
		and T4[4]["k"] == "ash_train" and T4[5]["k"] == "ash_bloom" and T.near(T4[5]["cut"], 0.3) and T4[-2]["k"] == "ash_kiss", str(T4))

func test_strikes() -> void:
	var s := _sim()
	var b := _ash(s)
	var def: BossDef = b["def"]
	b["y"] = s.hero.y - 180.0
	T.check("ash: a plain strike has no name bar and a short rest", def.step_extra(s, b, {"a": "strike", "k": "hem"}) and b["cast"] == ""
		and _of(s, b, "ash_hem").size() == 1 and T.near(def.rest(b), 0.4) and Hazards.contains(_of(s, b, "ash_hem")[0], s.hero.x, s.hero.y - Hazards.FEET))
	s.hazards.drop_owner(b["hid"])
	b["y"] = s.hero.y - 420.0
	def.step_extra(s, b, {"a": "strike", "k": "hem"})
	var sp := _of(s, b, "ash_spark")
	T.check("ash: she keeps away: four sparks march through her place instead", _of(s, b, "ash_hem").is_empty() and sp.size() == 4
		and sp.any(func(h): return Hazards.contains(h, s.hero.x, s.hero.y - Hazards.FEET)) and float(sp[3]["warning"]) > float(sp[0]["warning"]))

func test_task() -> void:
	for phase in [1, 3]:
		var s := _sim()
		var b := _ash(s)
		b["phase"] = phase
		b["court"]["phase"] = phase
		(b["def"] as BossDef).step_extra(s, b, {"a": "task", "k": "steps"})
		var beats := _of(s, b, "ash_beat")
		beats.sort_custom(func(x, y): return x["warning"] < y["warning"])
		var ok := beats.size() == (4 if phase == 1 else 5)
		for i in beats.size():
			var h: Dictionary = beats[i]
			ok = ok and not Hazards.contains(h, h["x"], h["y"]) and Hazards.contains(h, float(h["x"]) + 120.0, h["y"])
			if i > 0:                                        # one step is within reach of the next
				var far := U.pdist(h["x"], h["y"], beats[i - 1]["x"], beats[i - 1]["y"])
				ok = ok and T.near(float(h["warning"]) - float(beats[i - 1]["warning"]), 1.1) and far / 204.0 < 1.0
		T.check("ash: Folge ihren Schritten, phase %d: each beat spares one step only, the next is within reach" % phase, b["cast"] == "Folge ihren Schritten" and ok)
	var s2 := _sim()
	var b2 := _ash(s2)
	(b2["def"] as BossDef).step_extra(s2, b2, {"a": "task", "k": "steps"})
	var all := _of(s2, b2, "ash_beat")
	all.sort_custom(func(x, y): return x["warning"] < y["warning"])
	s2.hero.hp = s2.hero.max_hp
	for n in int((float(all[-1]["warning"]) + 0.4) * 60.0):
		for h in all:
			if float(h["age"]) < float(h["warning"]) + 0.3:
				s2.hero.x = h["x"]
				s2.hero.y = float(h["y"]) + Hazards.FEET
				break
		s2.step({})
	T.check("ash: who dances the steps after her is never burned", T.near(s2.hero.hp, s2.hero.max_hp), "%f %s" % [s2.hero.hp, s2.last_hurt])

func test_phase() -> void:
	var s := _sim()
	var b := _ash(s)
	_begin(s, b, "ash_bloom")
	(b["def"] as BossDef).begin(s, b, "ash_waltz", -1)
	b["state"] = "recovery"
	b["timer"] = 0.0
	var H := s.horde
	var i := H.index_of(b["hid"])
	H.hp[i] = H.max_hp[i] * 0.7
	for n in 5:
		s.step({})
	T.check("ash: a change of phase ends her trains, her dance and the roses still to come", b["state"] == "transition"
		and _of(s, b, "ash_trail").is_empty() and (b["court"]["flights"] as Array).is_empty() and not b["court"]["run"])

func test_rage() -> void:
	var s := _sim()
	var b := _ash(s)
	var C: Dictionary = b["court"]
	b["phase"] = 4
	C["phase"] = 4
	C["p4"] = COURT.RAGE_AFTER - 0.01
	s.step({})
	var said := false
	for x in s.bosses.banner:
		said = said or x["text"] == "Letzter Schwur"
	T.check("ash: after 150 s of the last phase she calls her last vow", C["rage"] and said)
	_begin(s, b, "ash_train", 4)
	var r := _of(s, b, "ash_rage")
	T.check("ash: from then on a ring of fire closes round her with every cast", r.size() == 1 and T.near(r[0]["r"], 310.0)
		and T.near(r[0]["inner"], 282.0) and T.near(r[0]["grow_to"], 65.0) and T.near(r[0]["warning"], 1.5 + 0.5) and T.near(r[0]["active"], 2.25))
	_begin(s, b, "ash_vow", 4)
	T.check("ash: her last vow brings no ring", _of(s, b, "ash_rage").is_empty())
