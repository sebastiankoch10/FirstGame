extends RefCounted
## Tests of the Maskenprozession (K81 package 3, scripts/sim/bosses/boss_masks.gd; court_def "masks" and court_masks of
## the GameMaker version): its moves, every cast with its numbers, the mask that leads, its written fight, the change of
## phase and the ring of its last phase. The shared frame of the court bosses is tested in silk_tests.gd. Called from
## run_tests.gd.

var T                              # the runner (run_tests.gd)
const COURT := preload("res://scripts/sim/bosses/boss_court.gd")

func run_all(runner) -> void:
	T = runner
	test_spawn()
	test_tear()
	test_three()
	test_gold()
	test_cry()
	test_dirge()
	test_court()
	test_chain()
	test_law()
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

## The procession of the given stage, its entry over, 300 above her.
func _masks(s: Sim, stage: int = 3) -> Dictionary:
	var b: Dictionary = s.bosses.start_test(s, "masks", stage)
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

## Its place and the heroine's at the cast: [o, t, angle from it to the heroine].
func _aim(s: Sim, b: Dictionary) -> Array:
	var o := Vector2(b["x"], b["y"])
	var t := Vector2(s.hero.x, s.hero.y - Hazards.FEET)
	return [o, t, U.pdir(o.x, o.y, t.x, t.y)]

func _at(h: Dictionary, p: Vector2, tol: float = 0.5) -> bool:
	return Vector2(h["x"], h["y"]).distance_to(p) < tol

func test_spawn() -> void:
	var s := _sim()
	var b: Dictionary = s.bosses.start_test(s, "masks", 3)
	var H := s.horde
	var i := H.index_of(b["hid"])
	var def: BossDef = b["def"]
	T.check("masks: the test mode brings it as in minute 30", i >= 0 and b["unlocked"] == 9
		and T.near(H.max_hp[i], Bosses.HP_FACTOR * 9200.0 * 14.5 * T.level_hp, 1.0) and T.near(H.body_r[i], 57.0), "%f" % H.max_hp[i])
	T.check("masks: its name, its nine moves and its Vernichtungsangriff", b["name"] == "DIE MASKENPROZESSION" and def.abilities.size() == 9
		and def.label("masks_tear") == "Trauerzug" and def.label("masks_three") == "Dreiklang" and def.enrage_name == "Totenmesse"
		and def is COURT and T.near(def.height, 184.0))
	T.check("masks: it changes its phase at 75, 50 and 25 % of its life", def.phase_of(0.76) == 1 and def.phase_of(0.75) == 2
		and def.phase_of(0.5) == 3 and def.phase_of(0.25) == 4)
	T.check("masks: it is no boss of the temple's minutes (its level comes later)", not T.main_order.has("masks")
		and Bosses.DEFS.has("masks"))

func test_tear() -> void:
	var s := _sim()
	var b := _masks(s)
	var A := _aim(s, b)
	var t: Vector2 = A[1]
	var a: float = A[2]
	_begin(s, b, "masks_tear")
	var z := _of(s, b, "masks_tear")
	var ok := z.size() == 5
	for k in z.size():
		var i := k - 2
		ok = (ok and _at(z[k], t + Vector2(U.ldx(96.0 * i, a), U.ldy(96.0 * i, a))) and T.near(z[k]["r"], 56.0) and z[k]["shape"] == "circle"
			and T.near(z[k]["warning"], 1.4 + k * 0.28) and T.near(z[k]["active"], 0.6))
	T.check("masks: Trauerzug lets five tears fall in a row through her place, 96 apart, one after another", ok
		and T.near(z[0]["dmg"], 38.0 * float(b["scaling"]["damage"])) and (z[0]["cue"] as Array) == ["f_regen", "e_dark_cast"])
	T.check("masks: the mask of the first voice leads it", int(b["court"]["lead"]) == 0 and _of(s, b, "masks_gold").is_empty())

func test_three() -> void:
	var s := _sim()
	var b := _masks(s)
	var A := _aim(s, b)
	var o: Vector2 = A[0]
	var t: Vector2 = A[1]
	var a: float = A[2]
	_begin(s, b, "masks_three", 4)
	var z := _of(s, b, "masks_tear")
	var g := _of(s, b, "masks_gold")
	var r := _of(s, b, "masks_cry")
	var ok := z.size() == 5 and g.size() == 2 and r.size() == 1
	for k in g.size():
		var i := -1 if k == 0 else 1
		ok = (ok and _at(g[k], o + Vector2(i * 90.0, 0.0)) and absf(U.adiff(g[k]["angle"], a)) < 0.01 and T.near(g[k]["r"], 920.0)
			and T.near(g[k]["width"], 38.0) and T.near(g[k]["warning"], 1.6 + 1.65) and T.near(g[k]["active"], 0.72))
	T.check("masks: Dreiklang adds two judgements from beside it 1.65 after the tears", ok)
	T.check("masks: and 2.9 after them a ring round her place, its gap of 105 turning", r.size() == 1 and _at(r[0], t)
		and T.near(r[0]["r"], 202.0) and T.near(r[0]["inner"], 132.0) and T.near(r[0]["warning"], 1.6 + 2.9) and T.near(r[0]["active"], 1.15)
		and absf(U.adiff(r[0]["gap_a"], a)) < 0.01 and T.near(r[0]["gap_w"], 105.0) and T.near(r[0]["spin"], 55.0))
	var C: Dictionary = b["court"]
	var lead0: int = C["lead"]
	var H := s.horde
	H.hp[H.index_of(b["hid"])] = H.max_hp[H.index_of(b["hid"])] * 0.2    # in its last phase, so it does not change
	while float(b["clock"]) - float(C["start"]) < 1.6 + 1.95:   # its own clock
		s.step({})
	T.check("masks: the first voice leads its last song, the third from 1.9 after the warning", lead0 == 0 and int(C["lead"]) == 2,
		"%d %d cast %d state %s t %f" % [lead0, C["lead"], C["cast"], b["state"], float(b["clock"]) - float(C["start"])])

func test_gold() -> void:
	var s := _sim()
	var b := _masks(s)
	var A := _aim(s, b)
	var o: Vector2 = A[0]
	var a: float = A[2]
	_begin(s, b, "masks_gold")
	var g := _of(s, b, "masks_gold")
	var ok := g.size() == 3
	for k in g.size():
		var i := k - 1
		ok = (ok and _at(g[k], o) and absf(U.adiff(g[k]["angle"], a + i * 27.0)) < 0.01 and T.near(g[k]["r"], 880.0) and T.near(g[k]["width"], 30.0)
			and T.near(g[k]["warning"], 1.25 + absi(i) * 0.39) and T.near(g[k]["active"], 0.46))
	T.check("masks: Goldurteil casts three strips toward her, 27 degrees apart, the outer two 0.39 later", ok
		and T.near(g[0]["dmg"], 36.0 * float(b["scaling"]["damage"])) and int(b["court"]["lead"]) == 1)

func test_cry() -> void:
	var s := _sim()
	var b := _masks(s)
	var A := _aim(s, b)
	var o: Vector2 = A[0]
	var a: float = A[2]
	_begin(s, b, "masks_cry")
	var r := _of(s, b, "masks_cry")
	T.check("masks: Klageschrei sends one ring 30 wide out from it, from 112 to 527, a gap of 100", r.size() == 1 and _at(r[0], o)
		and T.near(r[0]["r"], 112.0) and T.near(r[0]["inner"], 82.0) and T.near(r[0]["grow_from"], 112.0) and T.near(r[0]["grow_to"], 527.0)
		and absf(U.adiff(r[0]["gap_a"], a + 80.0)) < 0.01 and T.near(r[0]["gap_w"], 100.0) and T.near(r[0]["warning"], 1.35)
		and T.near(r[0]["active"], 1.87) and T.near(r[0]["dmg"], 32.0 * float(b["scaling"]["damage"])) and int(b["court"]["lead"]) == 2)
	for n in int((1.35 + 1.87 * 0.5) * 60.0):
		s.step({})
	var want := lerpf(112.0, 527.0, (float(r[0]["age"]) - 1.35) / 1.87)
	T.check("masks: the cry runs out over its time and keeps its width", r.size() == 1 and float(r[0]["age"]) > 2.0 and absf(float(r[0]["r"]) - want) < 2.0
		and T.near(float(r[0]["r"]) - float(r[0]["inner"]), 30.0), "%f age %f" % [r[0]["r"], r[0]["age"]])
	_begin(s, b, "masks_echo")
	var e := _of(s, b, "masks_cry")
	T.check("masks: Echo sends two, the second 1.12 later with its gap turned 132 back", e.size() == 2 and T.near(e[1]["warning"], 1.45 + 1.12)
		and absf(U.adiff(e[1]["gap_a"], float(e[0]["gap_a"]) - 132.0)) < 0.01 and T.near(e[0]["dmg"], 24.0 * float(b["scaling"]["damage"])))

func test_dirge() -> void:
	var s := _sim()
	var b := _masks(s)
	s.hero.x += 500.0                                  # far from it
	var A := _aim(s, b)
	var a: float = A[2]
	_begin(s, b, "masks_dirge")
	var F: Array = b["court"]["flights"]
	var start: float = b["court"]["start"]
	var ok := F.size() == 3
	for i in F.size():
		ok = (ok and T.near(F[i]["at"], start + 1.1 + 0.38 * i) and F[i]["count"] == 5 and T.near(F[i]["delta"], 22.0)
			and T.near(F[i]["dir"], a - 18.0 + 18.0 * i) and T.near(F[i]["speed"], 234.0) and T.near(F[i]["bend"], 6.0 * i))
	T.check("masks: Totenlied readies three fans of five, each turned 18 further, 0.38 later and curving more", ok)
	for n in int((1.1 + 0.76 + 0.1) * 60.0):
		s.step({})
	var dark := s.shots.n == 15
	for k in s.shots.n:
		dark = dark and s.shots.fam[k] == Shots.FAM_DIRGE
	T.check("masks: 15 notes of mourning fly", dark, "%d" % s.shots.n)
	T.check("masks: every family of shots has its colour and size in the picture and its light when it hits",
		WorldView.SHOT_COL.size() == Shots.FAM_DIRGE + 1 and WorldView.SHOT_SIZE.size() == Shots.FAM_DIRGE + 1 and Fx.FAM_COL.size() == Shots.FAM_DIRGE + 1)

func test_court() -> void:
	var s := _sim()
	var b := _masks(s)
	var A := _aim(s, b)
	var t: Vector2 = A[1]
	_begin(s, b, "masks_court")
	var g := _of(s, b, "masks_gold")
	var ok := g.size() == 7
	for k in g.size():
		var i := k - 3
		ok = (ok and _at(g[k], t + Vector2(i * 121.0, -480.0)) and T.near(g[k]["r"], 960.0) and absf(U.adiff(g[k]["angle"], 270.0)) < 0.01
			and T.near(g[k]["width"], 48.0) and T.near(g[k]["warning"], 1.45 + (absi(i) % 2) * 0.86) and T.near(g[k]["active"], 1.01))
	T.check("masks: Thronsaal lets seven strips fall from north to south through her place, 121 apart, every other later", ok)

func test_chain() -> void:
	var s := _sim()
	var b := _masks(s)
	var A := _aim(s, b)
	var o: Vector2 = A[0]
	var a: float = A[2]
	_begin(s, b, "masks_chain")
	var g := _of(s, b, "masks_gold")
	var ok := g.size() == 2
	for k in g.size():
		var i := -1 if k == 0 else 1
		ok = (ok and _at(g[k], o + Vector2(i * 95.0, 0.0)) and absf(U.adiff(g[k]["angle"], a + i * 43.0)) < 0.01 and T.near(g[k]["r"], 590.0)
			and T.near(g[k]["width"], 27.0) and T.near(float(g[k]["sweep_to"]) - float(g[k]["sweep_from"]), -i * 77.0) and T.near(g[k]["active"], 2.0))
	T.check("masks: Klageband swings two chains of gold in from beside it, 77 degrees each", ok and T.near(g[0]["dmg"], 32.0 * float(b["scaling"]["damage"])))

func test_law() -> void:
	var s := _sim()
	var b := _masks(s)
	var A := _aim(s, b)
	var t: Vector2 = A[1]
	var a: float = A[2]
	_begin(s, b, "masks_law")
	var z := _of(s, b, "masks_seal")
	var ok := z.size() == 4
	for i in mini(3, z.size()):
		var d := a + i * 120.0
		ok = (ok and _at(z[i], t + Vector2(U.ldx(128.0, d), U.ldy(128.0, d))) and T.near(z[i]["r"], 87.0)
			and T.near(z[i]["warning"], 1.5 + i * 0.52) and T.near(z[i]["active"], 0.7))
	T.check("masks: Richterspruch sets three seals round her place, one after another, then one on it", ok and _at(z[3], t)
		and T.near(z[3]["r"], 84.0) and T.near(z[3]["warning"], 1.5 + 1.68) and T.near(z[3]["active"], 0.6)
		and T.near(z[0]["dmg"], 64.0 * float(b["scaling"]["damage"])))

func test_script() -> void:
	var s := _sim()
	var b := _masks(s, 3)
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
	T.check("masks: its fight begins as written", order.size() >= 4 and order.slice(0, 5) == ["strike", "masks_tear", "strike", "masks_gold", "task"], str(order))
	T.check("masks: the phase is said with its title", says.has("Phase 1 - Drei Stimmen"), str(says))
	var def: BossDef = b["def"]
	var T3: Array = def.timeline(b, 3)["steps"]
	T.check("masks: the third phase sings its chains once, then repeats from them", def.timeline(b, 3)["loop"] == 2
		and T3[1]["k"] == "masks_chain" and T3[3]["k"] == "masks_chain" and T3[4]["k"] == "masks_law" and T3[5]["a"] == "rest"
		and T3[6] == {"a": "task", "k": "runes"} and T3[-1]["k"] == "masks_dirge", str(T3))
	var T4: Array = def.timeline(b, 4)["steps"]
	T.check("masks: the last phase opens with the Dreiklang, then the dirge cuts in", T4[1]["k"] == "masks_three" and T4[2]["a"] == "rest"
		and T4[4]["k"] == "masks_dirge" and T.near(T4[4]["cut"], 0.3) and T4[-2]["k"] == "masks_law", str(T4))

func test_strikes() -> void:
	var s := _sim()
	var b := _masks(s)
	var def: BossDef = b["def"]
	b["y"] = s.hero.y - 180.0
	T.check("masks: a plain strike has no name bar and a short rest", def.step_extra(s, b, {"a": "strike", "k": "wail"}) and b["cast"] == ""
		and _of(s, b, "masks_wail").size() == 1 and T.near(def.rest(b), 0.4) and Hazards.contains(_of(s, b, "masks_wail")[0], s.hero.x, s.hero.y - Hazards.FEET))
	s.hazards.drop_owner(b["hid"])
	b["y"] = s.hero.y - 420.0
	def.step_extra(s, b, {"a": "strike", "k": "wail"})
	var p := _of(s, b, "masks_prick")
	T.check("masks: she keeps away: three runes break out in a row through her place instead", _of(s, b, "masks_wail").is_empty() and p.size() == 3
		and Hazards.contains(p[1], s.hero.x, s.hero.y - Hazards.FEET))

func test_task() -> void:
	for phase in [1, 3]:
		var s := _sim()
		var b := _masks(s)
		b["phase"] = phase
		b["court"]["phase"] = phase
		(b["def"] as BossDef).step_extra(s, b, {"a": "task", "k": "runes"})
		var fields := _of(s, b, "masks_field")
		var waves := {}
		for h in fields:
			var key := snappedf(h["warning"], 0.01)
			waves[key] = waves.get(key, []) + [h]
		var ok := waves.size() == (1 if phase == 1 else 2)
		var was: Array = []
		for key in waves:
			var free: Array = []                             # the parts of the circle this wave spares
			for a in range(1, 360, 5):
				var h0: Dictionary = waves[key][0]
				var x: float = float(h0["x"]) + U.ldx(120.0, a)
				var y: float = float(h0["y"]) + U.ldy(120.0, a)
				if not waves[key].any(func(h): return Hazards.contains(h, x, y)):
					free.append(a)
			ok = ok and waves[key].size() == 4 and free.size() >= 20 and free.size() <= 26 and not free.any(func(a): return was.has(a))
			was = free
		T.check("masks: Merk dir die Runen, phase %d: each wave spares two fields of six, never the same twice" % phase, b["cast"] == "Merk dir die Runen" and ok, str(waves.keys()))
		T.check("masks: the fields are shown before and hardly warn when they break out, phase %d" % phase, fields.all(func(h): return T.near(h["lead"], 0.32) and float(h["warning"]) > 2.5))

func test_phase() -> void:
	var s := _sim()
	var b := _masks(s)
	_begin(s, b, "masks_dirge")
	(b["def"] as BossDef).begin(s, b, "masks_tear", -1)
	b["state"] = "recovery"
	b["timer"] = 0.0
	var H := s.horde
	var i := H.index_of(b["hid"])
	H.hp[i] = H.max_hp[i] * 0.7
	for n in 5:
		s.step({})
	T.check("masks: a change of phase ends its tears and the notes still to come", b["state"] == "transition"
		and _of(s, b, "masks_tear").is_empty() and (b["court"]["flights"] as Array).is_empty())

func test_rage() -> void:
	var s := _sim()
	var b := _masks(s)
	var C: Dictionary = b["court"]
	b["phase"] = 4
	C["phase"] = 4
	C["p4"] = COURT.RAGE_AFTER - 0.01
	s.step({})
	var said := false
	for x in s.bosses.banner:
		said = said or x["text"] == "Dreiklang"
	T.check("masks: after 150 s of the last phase it calls its Dreiklang", C["rage"] and said)
	_begin(s, b, "masks_gold", 4)
	var r := _of(s, b, "masks_rage")
	T.check("masks: from then on a ring closes round her with every cast", r.size() == 1 and T.near(r[0]["r"], 310.0)
		and T.near(r[0]["inner"], 282.0) and T.near(r[0]["grow_to"], 65.0) and T.near(r[0]["warning"], 1.25 + 0.5) and T.near(r[0]["active"], 2.25))
	_begin(s, b, "masks_three", 4)
	T.check("masks: the Dreiklang brings no ring", _of(s, b, "masks_rage").is_empty())
