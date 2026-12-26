extends RefCounted
## Tests of the Seidenkoenigin and the frame of the court bosses (K81 package 3, scripts/sim/bosses/boss_silk.gd and
## boss_court.gd; court_def, court_begin, court_step, court_motion, court_tear and court_silk of the GameMaker version)
## and of the blocks they brought (Hazards.orbit, slide, tear; the bend of Shots.single). Called from run_tests.gd.

var T                              # the runner (run_tests.gd)
const COURT := preload("res://scripts/sim/bosses/boss_court.gd")

func run_all(runner) -> void:
	T = runner
	test_spawn()
	test_blocks()
	test_attacks()
	test_jump()
	test_paths()
	test_pearls()
	test_walk()
	test_script()
	test_strikes()
	test_tasks()
	test_phase()
	test_rage()
	test_revive()

func _sim() -> Sim:
	var s: Sim = T.quiet()
	s.bosses.on = true
	s.test_no_death = true
	return s

## The queen of the given stage, her entry over, 300 above her.
func _silk(s: Sim, stage: int = 3) -> Dictionary:
	var b: Dictionary = s.bosses.start_test(s, "silk", stage)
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

func test_spawn() -> void:
	var s := _sim()
	var b: Dictionary = s.bosses.start_test(s, "silk", 3)
	var H := s.horde
	var i := H.index_of(b["hid"])
	var def: BossDef = b["def"]
	T.check("silk: the test mode brings her as in minute 30", i >= 0 and b["unlocked"] == 9
		and T.near(H.max_hp[i], Bosses.HP_FACTOR * 9200.0 * 14.5 * T.level_hp, 1.0) and T.near(H.body_r[i], 62.0), "%f" % H.max_hp[i])
	T.check("silk: her name, her nine moves and her Vernichtungsangriff", b["name"] == "DIE AMME" and def.abilities.size() == 9
		and def.label("silk_crown") == "Kronennetz" and def.label("silk_back") == "Rueckstich" and def.enrage_name == "Seidengrab"
		and T.near(def.contact, 16.0) and T.near(def.intro, 1.2) and def is COURT)
	T.check("silk: she changes her phase at 75, 50 and 25 % of her life", def.phase_of(0.76) == 1 and def.phase_of(0.75) == 2
		and def.phase_of(0.5) == 3 and def.phase_of(0.25) == 4)
	var hx := s.hero.x
	var hy := s.hero.y
	var bx: float = b["x"]
	var by: float = b["y"]
	s.step({})
	var A: Array = b["court"]["anchors"]
	var c := Vector2(lerpf(bx, hx, 0.5), lerpf(by, hy, 0.5))
	T.check("silk: four cocoons hang round the middle between her and the heroine, 320 aside and 210 up and down", A.size() == 4
		and (A[0] as Vector2).distance_to(c + Vector2(-320, -210)) < 1.0 and (A[2] as Vector2).distance_to(c + Vector2(320, 210)) < 1.0, str(A))
	var s2 := _sim()
	s2.time = 1200.0
	s2.bosses.next_slot = 3
	for k in 60 * 8:                  # the jump into the boss place comes first (Course)
		s2.step({})
		if not s2.bosses.list.is_empty():
			break
	T.check("silk: minute 20 brings her into the temple, with six moves", s2.bosses.list.size() == 1 and s2.bosses.list[0]["key"] == "silk"
		and s2.bosses.list[0]["unlocked"] == 6 and T.main_order[1] == "silk")

func test_blocks() -> void:
	var Z := Hazards.new()
	var h := Z.line(7, "t_thread", 0.0, 0.0, 600.0, 0.0, 18.0, 1.0, 5.0, 10.0, "t")
	Z.tear(7, "t_thread", 300.0, 20.0, 4.0)
	T.check("blocks: a landing tears a thread, 98 to either side, both pieces keep their place", Z.list.size() == 2
		and T.near(h["r"], 202.0) and T.near(h["snap_end"], 4.0) and T.near(Z.list[1]["x"], 398.0) and T.near(Z.list[1]["r"], 202.0)
		and T.near(Z.list[1]["snap_start"], 4.0) and Z.list[1]["id"] != h["id"])
	Z.tear(7, "t_thread", 30.0, 0.0, 5.0)
	var xs: Array = Z.list.map(func(q): return float(q["x"]))
	var tail: Dictionary = Z.list[xs.find(128.0)] if xs.has(128.0) else {}
	T.check("blocks: torn near its start the head is gone", Z.list.size() == 2 and xs.has(398.0) and not tail.is_empty()
		and T.near(tail["r"], 74.0), str(xs))
	Z.tear(7, "t_thread", 500.0, 150.0, 6.0)
	T.check("blocks: a thread far beside the landing stays whole", Z.list.size() == 2 and T.near(Z.list[xs.find(398.0)]["r"], 202.0))
	var Z2 := Hazards.new()
	var p := Hazards.slide(Z2.circle(3, "bale", 100.0, 0.0, 32.0, 1.0, 2.0, 5.0, "b"), 500.0, 0.0, true)
	var o := Hazards.orbit(Z2.circle(3, "moon", 0.0, 0.0, 30.0, 1.0, 2.0, 5.0, "m"), 0.0, 0.0, 200.0, 100.0, 0.0, 90.0)
	T.check("blocks: an orbiting middle stands at its start while it warns", T.near(o["x"], 200.0) and T.near(o["y"], 0.0))
	var at := [0.0, 0.0, 0.0, 0.0]
	for n in 240:
		Z2.advance(3, U.DT)
		Z2.step(T.quiet())
		if n == 119:
			at[0] = p["x"]
			at[2] = o["y"]
		if n == 179:
			at[1] = p["x"]
			at[3] = o["y"]
	T.check("blocks: a pendulum swings to the end of its way at half its time and back by its end", T.near(at[0], 500.0, 1.0)
		and T.near(at[1], 100.0, 1.0), str(at))
	T.check("blocks: an orbit turns round its ellipse", T.near(at[2], U.ldy(100.0, 45.0), 1.0) and T.near(at[3], -100.0, 1.0), str(at))
	var s := _sim()
	s.shots.single(0, s.hero.x + 400.0, s.hero.y, 0.0, 100.0, 5.0, Shots.FAM_PEARL, 5.0, {}, 90.0)
	for n in 60:
		s.shots.step(s)
	T.check("blocks: a bent shot turns its flight", absf(U.adiff(U.pdir(0, 0, s.shots.vx[0], s.shots.vy[0]), 90.0)) < 2.0 and s.shots.fam[0] == Shots.FAM_PEARL)

func test_attacks() -> void:
	var s := _sim()
	var b := _silk(s)
	var hero := s.hero
	var t := Vector2(hero.x, hero.y - Hazards.FEET)
	var dmg := 36.0 * float(b["scaling"]["damage"])
	_begin(s, b, "silk_cut")
	var A: Array = b["court"]["anchors"]
	var th := _of(s, b, "silk_thread")
	var from_corner: bool = th.size() == 1 and (Vector2(th[0]["x"], th[0]["y"]).distance_to(A[3]) < 0.5 or Vector2(th[0]["x"], th[0]["y"]).distance_to(A[0]) < 0.5)
	T.check("silk: Fadenschnitt strings one thread from cocoon to cocoon for eight seconds", from_corner and T.near(th[0]["width"], 18.0)
		and T.near(th[0]["active"], 8.0) and T.near(th[0]["warning"], 1.25) and th[0]["hit_once"] and T.near(th[0]["lead"], 1.25)
		and T.near(th[0]["dmg"], dmg) and (th[0]["cue"] as Array) == ["w_bow_shot", "f_strahl"] and b["state"] == "windup"
		and T.near(b["warning"], 1.25) and T.near(b["active"], 1.3))
	_begin(s, b, "silk_fang")
	var f := _of(s, b, "silk_fang")
	T.check("silk: Doppelstich stabs twice, the second 0.74 later", f.size() == 2 and T.near(f[0]["width"], 40.0) and T.near(f[0]["active"], 0.28)
		and T.near(float(f[1]["warning"]) - float(f[0]["warning"]), 0.74) and T.near(f[1]["lead"], 1.05)
		and T.near(f[0]["dmg"], 32.0 * float(b["scaling"]["damage"])))
	_begin(s, b, "silk_loom")
	var loom := _of(s, b, "silk_thread")
	var gap0 := Vector2(t.x - 65.0, t.y - 105.0)
	var gap1 := Vector2(t.x + 65.0, t.y)
	var open := true
	for h in loom:
		open = open and not Hazards.contains(h, gap0.x, gap0.y) and not Hazards.contains(h, gap1.x, gap1.y)
	T.check("silk: Webstuhl tightens three rows of threads one after another, each with one way through, in turn left and right",
		loom.size() == 6 and open and T.near(float(loom[2]["warning"]) - float(loom[0]["warning"]), 0.46)
		and T.near(loom[0]["active"], 3.1) and T.near(loom[4]["active"], 2.3) and Hazards.contains(loom[0], t.x - 200.0, t.y - 105.0))
	_begin(s, b, "silk_crown", 4)
	var crown := _of(s, b, "silk_thread")
	var g3 := Vector2(t.x + 15.0, t.y + 105.0)
	var g4 := Vector2(t.x - 55.0, t.y + 210.0)
	var free := true
	for h in crown:
		free = free and not Hazards.contains(h, g3.x, g3.y) and not Hazards.contains(h, g4.x, g4.y)
	T.check("silk: Kronennetz pulls five rows over the field, the last two openings toward the middle", crown.size() == 10 and free
		and T.near(crown[0]["active"], 3.8) and T.near(crown[8]["active"], 3.8 - 4 * 0.36))
	_begin(s, b, "silk_swing")
	var pend := _of(s, b, "silk_pendulum")
	T.check("silk: Pendelkokon swings two bales through her place, the second 0.9 later", pend.size() == 2 and T.near(pend[0]["r"], 32.0)
		and T.near(pend[0]["active"], 2.1) and T.near(float(pend[1]["warning"]) - float(pend[0]["warning"]), 0.9) and pend[0].has("path")
		and T.near(Vector2(pend[0]["x"], pend[0]["y"]).distance_to(t), 200.0, 0.5) and pend[0]["path"]["swing"])
	_begin(s, b, "silk_veil")
	var veil := _of(s, b, "silk_veil")
	var a: float = b["court"]["dir"]
	T.check("silk: Schleiersaum sweeps a ring round her with a turning gap", veil.size() == 1 and T.near(veil[0]["r"], 221.0)
		and T.near(veil[0]["inner"], 117.0) and T.near(veil[0]["gap_w"], 110.0) and T.near(veil[0]["spin"], 110.0)
		and T.near(veil[0]["gap_a"], a + 120.0) and veil[0]["hit_once"] and T.near(veil[0]["x"], b["x"]))

func test_jump() -> void:
	var s := _sim()
	var b := _silk(s)
	var hero := s.hero
	var t := Vector2(hero.x, hero.y - Hazards.FEET)
	_begin(s, b, "silk_jump")
	var C: Dictionary = b["court"]
	var land: Vector2 = C["land"]
	var opening := _of(s, b, "silk_thread")
	T.check("silk: Kronensprung aims at her place; the first jump strings a thread across it", land.distance_to(t) < 0.5 and opening.size() == 1
		and T.near(opening[0]["r"], 520.0) and T.near(opening[0]["active"], 3.0) and not C["opening"])
	var zone := _of(s, b, "silk_land")
	T.check("silk: her landing strikes 92 round it as she lands", zone.size() == 1 and T.near(zone[0]["r"], 92.0) and T.near(zone[0]["warning"], 1.55)
		and T.near(zone[0]["active"], 0.42))
	hero.x += 400.0                                    # she steps aside
	var top := 0.0
	for n in int(1.55 * 60.0) + 2:
		s.step({})
		top = maxf(top, float(C["hop"]))
	var pieces := _of(s, b, "silk_thread")
	T.check("silk: she leaps high and lands where she aimed", top > 100.0 and Vector2(b["x"], b["y"]).distance_to(land) < 1.0 and not C["run"]
		and T.near(float(C["hop"]), 0.0), "%f" % top)
	T.check("silk: the landing tears the thread, the ends spring apart", pieces.size() == 2 and T.near(pieces[0]["r"], 260.0 - 98.0, 1.0)
		and T.near(pieces[1]["r"], 260.0 - 98.0, 1.0) and pieces[0].has("snap_end") and pieces[1].has("snap_start"), str(pieces.size()))
	_begin(s, b, "silk_jump")
	T.check("silk: a later jump strings no thread", _of(s, b, "silk_thread").is_empty())

func test_paths() -> void:
	var s := _sim()
	var b := _silk(s)
	var o := Vector2(b["x"], b["y"])
	_begin(s, b, "silk_back")
	var C: Dictionary = b["court"]
	var path: Array = C["path"]
	var back := _of(s, b, "silk_thread")
	T.check("silk: Rueckstich pins a thread and walks an arc of eight steps round her, back to where she began", path.size() == 10
		and (path[0] as Vector2).distance_to(o) < 0.5 and (path[9] as Vector2).distance_to(o) < 0.5 and back.size() == 1
		and Vector2(back[0]["x"], back[0]["y"]).distance_to(path[8]) < 0.5 and T.near(back[0]["width"], 32.0) and T.near(back[0]["active"], 0.36)
		and T.near(float(C["duration"]), 1.55 * 9.0 / 8.0))
	for n in int(1.55 * 0.5 * 60.0):
		s.step({})
	T.check("silk: she walks the arc while it warns", Vector2(b["x"], b["y"]).distance_to(o) > 100.0)
	for n in int(1.55 * 0.7 * 60.0):
		s.step({})
	T.check("silk: she pulls herself back along the chord", Vector2(b["x"], b["y"]).distance_to(o) < 1.0 and not C["run"])
	_begin(s, b, "silk_swing")
	var top := 0.0
	for n in int(2.6 * 60.0):
		s.step({})
		top = maxf(top, float(C["hop"]))
	T.check("silk: through the Pendelkokon she hangs on her thread", T.near(top, 82.0, 0.5), "%f" % top)

func test_pearls() -> void:
	var s := _sim()
	var b := _silk(s)
	s.hero.x += 500.0                                  # far from her blade
	_begin(s, b, "silk_pearl")
	var counts: Array = []
	for n in int((1.1 + 0.8) * 60.0):
		s.step({})
		if counts.size() < 2 and s.shots.n > (0 if counts.is_empty() else counts[0]):
			counts.append(s.shots.n)
	var ok := s.shots.n > 0
	for k in s.shots.n:
		ok = ok and s.shots.fam[k] == Shots.FAM_PEARL and T.near(Vector2(s.shots.vx[k], s.shots.vy[k]).length(), 220.0, 0.5)
	T.check("silk: Perlenfaecher throws a fan of seven pearls, then six into its gaps", counts == [7, 13] and ok, str(counts))

func test_walk() -> void:
	var s := _sim()
	var b := _silk(s)
	var hero := s.hero
	var d0 := U.pdist(b["x"], b["y"], hero.x, hero.y)
	for n in 30:
		s.step({})
	var d1 := U.pdist(b["x"], b["y"], hero.x, hero.y)
	T.check("silk: between her casts she walks toward her", d1 < d0 - 20.0 and b["walk"], "%f %f" % [d0, d1])
	b["x"] = hero.x + 100.0
	b["y"] = hero.y
	var x0: float = b["x"]
	for n in 10:
		s.step({})
	T.check("silk: near her she stands and looks at her", T.near(b["x"], x0) and float(b["court"]["face"]) < 0.0)
	var s2 := _sim()
	var b2 := _silk(s2)
	var before := s2.hero.hp
	b2["x"] = s2.hero.x
	b2["y"] = s2.hero.y
	for n in 5:
		s2.step({})
	T.check("silk: touching her hurts", s2.hero.hp < before)

func test_script() -> void:
	var s := _sim()
	var b := _silk(s, 3)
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
	T.check("silk: her fight begins as written", order.size() >= 4 and order.slice(0, 6) == ["strike", "silk_cut", "strike", "silk_fang", "task", "strike"], str(order))
	T.check("silk: the phase is said with its title", says.has("Phase 1 - Der erste Faden"), str(says))
	var T3: Dictionary = (b["def"] as BossDef).timeline(b, 3)
	var steps: Array = T3["steps"]
	T.check("silk: the third phase hangs her on the middle thread once, then repeats from its second cast", T3["loop"] == 2
		and steps[1]["k"] == "silk_swing" and steps[2]["a"] == "strike" and steps[3]["k"] == "silk_swing" and steps[5]["a"] == "rest" and T.near(steps[5]["t"], 1.4)
		and steps[6]["a"] == "task" and steps.any(func(x): return x.get("k", "") == "silk_back"), str(steps))
	var T4: Dictionary = (b["def"] as BossDef).timeline(b, 4)
	T.check("silk: in the last phase the crown net comes once alone, then with a cut", T4["loop"] == 2 and not T4["steps"][1].has("cut")
		and T.near(T4["steps"][3]["cut"], 0.3) and T4["steps"][3]["k"] == "silk_crown")
	var s2 := _sim()
	var b2 := _silk(s2, 1)
	b2["timer"] = 0.0
	var seen := {}
	for n in 60 * 30:
		s2.step({})
		if b2["state"] == "windup":
			seen[b2["cast_key"]] = true
	T.check("silk: in minute 10 she uses her first three moves only", seen.keys().all(func(k): return k in ["silk_cut", "silk_fang", "silk_jump", "strike", "task"])
		and seen.size() == 5, str(seen.keys()))

func test_strikes() -> void:
	var s := _sim()
	var b := _silk(s)
	var def: BossDef = b["def"]
	b["y"] = s.hero.y - 180.0
	T.check("silk: a plain strike has no name bar and a short rest", def.step_extra(s, b, {"a": "strike", "k": "claw"}) and b["cast"] == ""
		and _of(s, b, "silk_claw").size() == 1 and T.near(def.rest(b), 0.4) and Hazards.contains(_of(s, b, "silk_claw")[0], s.hero.x, s.hero.y - Hazards.FEET))
	s.hazards.drop_owner(b["hid"])
	b["y"] = s.hero.y - 420.0
	def.step_extra(s, b, {"a": "strike", "k": "claw"})
	T.check("silk: she keeps away: a thread is shot at her instead", _of(s, b, "silk_claw").is_empty() and _of(s, b, "silk_shot").size() == 1
		and Hazards.contains(_of(s, b, "silk_shot")[0], s.hero.x, s.hero.y - Hazards.FEET))

func test_tasks() -> void:
	var s := _sim()
	var b := _silk(s)
	var def: BossDef = b["def"]
	def.step_extra(s, b, {"a": "task", "k": "cage"})
	var ring: Dictionary = _of(s, b, "silk_cage")[0]
	var out := Hazards.gap_angle(ring)
	var x: float = ring["x"]
	var y: float = ring["y"]
	var wall := func(a: float) -> bool:                     # does the wall stand at this angle?
		return Hazards.contains(ring, x + U.ldx(ring["r"] - 4.0, a), y + U.ldy(ring["r"] - 4.0, a)) and absf(U.adiff(a, out)) >= float(ring["gap_w"]) * 0.5
	T.check("silk: the cage stands round her with one way out", b["cast"] == "Fadenkaefig" and not Hazards.contains(ring, x, y)
		and float(ring["gap_w"]) >= 50.0 and not wall.call(out) and wall.call(out + 90.0) and wall.call(out + 180.0), "%f" % ring["gap_w"])
	T.check("silk: it draws together and closes where she stood", ring["grow_to"] < 60.0 and _of(s, b, "silk_crush").size() == 1
		and float(_of(s, b, "silk_crush")[0]["warning"]) > float(ring["warning"]) + 1.5)
	s.hazards.drop_owner(b["hid"])
	def.step_extra(s, b, {"a": "task", "k": "tie"})
	var tie: Dictionary = _of(s, b, "silk_tie")[0]
	var need: float = float(tie["r"]) - U.pdist(tie["x"], tie["y"], s.hero.x, s.hero.y - Hazards.FEET)
	T.check("silk: tied to a cocoon beside her; she can get away in time", b["cast"] == "Fessel" and Hazards.contains(tie, s.hero.x, s.hero.y - Hazards.FEET)
		and need / 204.0 < float(tie["warning"]) - 0.6, "%f" % need)

func test_phase() -> void:
	var s := _sim()
	var b := _silk(s)
	_begin(s, b, "silk_cut")
	(b["def"] as BossDef).begin(s, b, "silk_pearl", -1)
	b["state"] = "recovery"
	b["timer"] = 0.0
	var H := s.horde
	var i := H.index_of(b["hid"])
	H.hp[i] = H.max_hp[i] * 0.7
	for n in 5:
		s.step({})
	T.check("silk: a change of phase ends her threads and the fans still to come", b["state"] == "transition" and _of(s, b, "silk_thread").is_empty()
		and (b["court"]["flights"] as Array).is_empty())

func test_rage() -> void:
	var s := _sim()
	var b := _silk(s)
	var C: Dictionary = b["court"]
	b["phase"] = 4
	C["phase"] = 4
	C["p4"] = COURT.RAGE_AFTER - 0.01
	s.step({})
	var said := false
	for x in s.bosses.banner:
		said = said or x["text"] == "Kronennetz"
	T.check("silk: after 150 s of the last phase she draws the outer threads in", C["rage"] and said)
	_begin(s, b, "silk_fang", 4)
	var r := _of(s, b, "silk_rage")
	T.check("silk: from then on a ring closes round her with every cast", r.size() == 1 and T.near(r[0]["r"], 310.0) and T.near(r[0]["inner"], 282.0)
		and T.near(r[0]["grow_from"], 310.0) and T.near(r[0]["grow_to"], 65.0) and T.near(r[0]["gap_w"], 95.0)
		and T.near(r[0]["warning"], 1.05 + 0.5) and T.near(r[0]["active"], 2.25))
	_begin(s, b, "silk_crown", 4)
	T.check("silk: the crown net brings no ring", _of(s, b, "silk_rage").is_empty())
	var s2 := _sim()
	var b2 := _silk(s2, 2)
	b2["phase"] = 4
	b2["court"]["p4"] = COURT.RAGE_AFTER + 1.0
	s2.step({})
	T.check("silk: with six moves the last phase has no such clock", not b2["court"]["rage"])

func test_revive() -> void:
	var s: Sim = T.quiet()
	s.bosses.on = true
	var b := _silk(s)
	s.step({})
	var A: Array = (b["court"]["anchors"] as Array).duplicate()
	_begin(s, b, "silk_jump")
	s.hero.hp = 0.0
	s.hero_fell()
	s.step({"confirm": true})
	T.check("silk: a lost life keeps her and starts her fight over, the first jump strings its thread again", s.horde.index_of(b["hid"]) >= 0
		and b["state"] == "intro" and T.near(float(b["timer"]), 1.2, 0.05) and b["court"]["opening"] and not b["court"]["run"]
		and b["court"]["anchors"] == A and _of(s, b, "silk_land").is_empty())
