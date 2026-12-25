extends RefCounted
## Tests of the Glasheilige (K81 package 3, scripts/sim/bosses/boss_glass.gd; court_def "glass" and court_glass of the
## GameMaker version): her moves, every cast with its numbers, her written fight, the change of phase and her
## Glasgericht. The shared frame of the court bosses is tested in silk_tests.gd. Called from run_tests.gd.

var T                              # the runner (run_tests.gd)
const COURT := preload("res://scripts/sim/bosses/boss_court.gd")

func run_all(runner) -> void:
	T = runner
	test_spawn()
	test_rays()
	test_wings()
	test_rose()
	test_split()
	test_rain()
	test_mirror()
	test_windows()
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

## The saint of the given stage, her entry over, 300 above her.
func _glass(s: Sim, stage: int = 3) -> Dictionary:
	var b: Dictionary = s.bosses.start_test(s, "glass", stage)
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

func _starts(h: Dictionary, p: Vector2) -> bool:
	return Vector2(h["x"], h["y"]).distance_to(p) < 0.5

func test_spawn() -> void:
	var s := _sim()
	var b: Dictionary = s.bosses.start_test(s, "glass", 3)
	var H := s.horde
	var i := H.index_of(b["hid"])
	var def: BossDef = b["def"]
	T.check("glass: the test mode brings her as in minute 30", i >= 0 and b["unlocked"] == 9
		and T.near(H.max_hp[i], Bosses.HP_FACTOR * 9200.0 * 14.5 * T.level_hp, 1.0) and T.near(H.body_r[i], 45.0), "%f" % H.max_hp[i])
	T.check("glass: her name, her nine moves and her Vernichtungsangriff", b["name"] == "DIE GLASHEILIGE" and def.abilities.size() == 9
		and def.label("glass_prism") == "Prisma" and def.label("glass_dawn") == "Morgenlicht" and def.enrage_name == "Glasgericht"
		and T.near(def.contact, 16.0) and T.near(def.intro, 1.2) and def is COURT)
	T.check("glass: she changes her phase at 75, 50 and 25 % of her life", def.phase_of(0.76) == 1 and def.phase_of(0.75) == 2
		and def.phase_of(0.5) == 3 and def.phase_of(0.25) == 4)
	T.check("glass: she is no boss of the temple's minutes (her level comes later)", not T.main_order.has("glass")
		and Bosses.DEFS.has("glass"))

func test_rays() -> void:
	var s := _sim()
	var b := _glass(s)
	var A := _aim(s, b)
	var a: float = A[2]
	_begin(s, b, "glass_prism")
	var r := _of(s, b, "glass_ray")
	var fan := r.size() == 3
	for i in r.size():
		fan = (fan and _starts(r[i], A[0]) and absf(U.adiff(r[i]["angle"], a + 36.0 * (i - 1))) < 0.01 and T.near(r[i]["r"], 1060.0)
			and T.near(r[i]["width"], 28.0))
	T.check("glass: Prisma casts three rays from her, the middle one at the heroine, the others 36 degrees aside", fan, str(r.map(func(h): return h["angle"])))
	T.check("glass: they strike once after 1.3 for 0.55, with the damage of a beam and her cue", T.near(r[0]["warning"], 1.3)
		and T.near(r[0]["active"], 0.55) and r[0]["hit_once"] and T.near(r[0]["lead"], 1.3) and T.near(r[0]["dmg"], 36.0 * float(b["scaling"]["damage"]))
		and (r[0]["cue"] as Array) == ["e_light_cast", "e_ice_hit"] and b["state"] == "windup" and T.near(b["warning"], 1.3)
		and T.near(b["active"], 0.55))

func test_wings() -> void:
	var s := _sim()
	var b := _glass(s)
	s.hero.x += 500.0                                  # far from her
	var A := _aim(s, b)
	var o: Vector2 = A[0]
	var a: float = A[2]
	_begin(s, b, "glass_wing")
	var F: Array = b["court"]["flights"]
	var start: float = b["court"]["start"]
	T.check("glass: Fluegelschlag readies a fan of five shards from each wing, the right one 0.54 later", F.size() == 2
		and T.near(F[0]["at"], start + 1.1) and T.near(F[1]["at"], start + 1.1 + 0.54) and F[0]["count"] == 5 and T.near(F[0]["delta"], 16.0)
		and T.near(F[0]["dir"], a + 12.0) and T.near(F[1]["dir"], a - 12.0) and T.near(F[0]["bend"], -13.0) and T.near(F[1]["bend"], 13.0)
		and T.near(F[0]["x"], o.x - 85.0) and T.near(F[1]["x"], o.x + 85.0) and T.near(F[0]["y"], o.y - 38.0) and T.near(F[0]["speed"], 205.0)
		and T.near(F[0]["dmg"], 20.0 * float(b["scaling"]["damage"])))
	var counts: Array = []
	for n in int((1.1 + 0.6) * 60.0):
		s.step({})
		if counts.size() < 2 and s.shots.n > (0 if counts.is_empty() else counts[0]):
			counts.append(s.shots.n)
	var ok := s.shots.n == 10
	for k in s.shots.n:
		ok = ok and s.shots.fam[k] == Shots.FAM_GLASS and T.near(Vector2(s.shots.vx[k], s.shots.vy[k]).length(), 205.0, 0.5)
	T.check("glass: the wings throw five shards of glass, then five more", counts == [5, 10] and ok, str(counts))
	T.check("glass: every family of shots has its colour and size in the picture and its light when it hits",
		WorldView.SHOT_COL.size() > Shots.FAM_GLASS and WorldView.SHOT_SIZE.size() > Shots.FAM_GLASS and Fx.FAM_COL.size() > Shots.FAM_GLASS)
	var d0 := Vector2(s.shots.vx[0], s.shots.vy[0]).angle()
	for n in 30:
		s.step({})
	var turned := absf(rad_to_deg(Vector2(s.shots.vx[0], s.shots.vy[0]).angle() - d0))
	T.check("glass: her shards curve in flight", turned > 5.0 and turned < 9.0, "%f" % turned)

func test_rose() -> void:
	var s := _sim()
	var b := _glass(s)
	var A := _aim(s, b)
	var o: Vector2 = A[0]
	var a: float = A[2]
	_begin(s, b, "glass_rose")
	var r := _of(s, b, "glass_ray")
	var ok := r.size() == 6
	for i in r.size():
		var d: float = a + 60.0 * i
		ok = (ok and _starts(r[i], o + Vector2(U.ldx(97.0, d), U.ldy(97.0, d))) and absf(U.adiff(r[i]["angle"], d)) < 0.01
			and T.near(r[i]["r"], 245.0) and T.near(r[i]["width"], 23.0) and T.near(r[i]["active"], 1.7) and not r[i].has("sweep_from"))
	T.check("glass: Fensterrose casts six short rays round her, 97 from her, standing still", ok)
	_begin(s, b, "glass_halo")
	var h := _of(s, b, "glass_ray")
	var ok2 := h.size() == 8
	for i in h.size():
		ok2 = ok2 and T.near(h[i]["r"], 510.0) and T.near(h[i]["active"], 2.2) and T.near(float(h[i]["sweep_to"]) - float(h[i]["sweep_from"]), -38.0)
	T.check("glass: Sonnenkranz casts eight long rays that turn 38 degrees while they burn", ok2)
	var a0: float = h[0]["angle"]
	for n in int((1.25 + 2.2) * 60.0) - 3:
		s.step({})
	var turned := U.adiff(h[0]["angle"], a0)
	T.check("glass: the wreath has turned by its end", turned > -38.01 and turned < -34.0, "%f %f" % [a0, h[0]["angle"]])

func test_split() -> void:
	var s := _sim()
	var b := _glass(s)
	var A := _aim(s, b)
	var o: Vector2 = A[0]
	var t: Vector2 = A[1]
	var a: float = A[2]
	_begin(s, b, "glass_split")
	var r := _of(s, b, "glass_ray")
	T.check("glass: Brechung casts a beam to her place", r.size() == 3 and _starts(r[0], o) and T.near(r[0]["r"], o.distance_to(t), 0.5)
		and T.near(r[0]["width"], 27.0) and T.near(r[0]["warning"], 1.2) and T.near(r[0]["active"], 0.55))
	T.check("glass: there it breaks into two rays 48 degrees aside, 0.66 later", r.size() == 3 and _starts(r[1], t) and _starts(r[2], t)
		and absf(U.adiff(r[1]["angle"], a - 48.0)) < 0.01 and absf(U.adiff(r[2]["angle"], a + 48.0)) < 0.01 and T.near(r[1]["r"], 560.0)
		and T.near(r[1]["width"], 26.0) and T.near(r[1]["warning"], 1.2 + 0.66) and T.near(r[1]["active"], 0.71) and T.near(r[1]["lead"], 1.2))

func test_rain() -> void:
	var s := _sim()
	var b := _glass(s)
	var A := _aim(s, b)
	var t: Vector2 = A[1]
	var a: float = A[2]
	_begin(s, b, "glass_rain")
	var z := _of(s, b, "glass_shard")
	var ok := z.size() == 7 and _starts(z[0], t)
	for i in range(1, z.size()):
		var d: float = a + 60.0 * i
		ok = ok and _starts(z[i], t + Vector2(U.ldx(168.0, d), U.ldy(168.0, d))) and T.near(z[i]["warning"], 1.35 + 0.22 * i)
	T.check("glass: Scherbenfall drops glass on her place, then round it at 168 one after another", ok)
	T.check("glass: each shard strikes 54 round for 0.44 with the damage of a meteor", T.near(z[0]["r"], 54.0) and T.near(z[0]["active"], 0.44)
		and z[0]["shape"] == "circle" and T.near(z[0]["dmg"], 38.0 * float(b["scaling"]["damage"])) and T.near(z[6]["lead"], 1.35))

func test_mirror() -> void:
	var s := _sim()
	var b := _glass(s)
	var A := _aim(s, b)
	var t: Vector2 = A[1]
	_begin(s, b, "glass_mirror")
	var m := _of(s, b, "glass_mirror")
	T.check("glass: Spiegelgang sets two mirrors above her to the left and right", m.size() == 2 and _starts(m[0], t + Vector2(-315, -210))
		and _starts(m[1], t + Vector2(315, -210)))
	T.check("glass: their rays fall across the field and sweep 70 degrees toward each other's side", m.size() == 2
		and absf(U.adiff(m[0]["angle"], 229.0)) < 0.01 and T.near(float(m[0]["sweep_to"]) - float(m[0]["sweep_from"]), 70.0)
		and absf(U.adiff(m[1]["angle"], 311.0)) < 0.01 and T.near(float(m[1]["sweep_to"]) - float(m[1]["sweep_from"]), -70.0)
		and T.near(m[0]["r"], 720.0) and T.near(m[0]["width"], 33.0) and T.near(m[0]["active"], 2.0))

func test_windows() -> void:
	var s := _sim()
	var b := _glass(s)
	var A := _aim(s, b)
	var t: Vector2 = A[1]
	_begin(s, b, "glass_gate")
	var g := _of(s, b, "glass_ray")
	var w0 := g.filter(func(h): return T.near(h["warning"], 1.4))
	var w1 := g.filter(func(h): return T.near(h["warning"], 1.4 + 0.98))
	var open0 := w0.all(func(h): return not Hazards.contains(h, t.x + 106.0, t.y))
	var open1 := w1.all(func(h): return not Hazards.contains(h, t.x - 106.0, t.y))
	var hit0 := w0.any(func(h): return Hazards.contains(h, t.x, t.y))
	T.check("glass: Bleifenster sets two windows of eight rows of light 106 apart, 0.98 after each other", g.size() == 16 and w0.size() == 8
		and w1.size() == 8 and T.near(g[0]["r"], 980.0) and T.near(g[0]["width"], 47.0) and T.near(g[0]["active"], 0.57))
	T.check("glass: each window leaves one lane dark, the first right of her, the second left", open0 and open1 and hit0)
	_begin(s, b, "glass_dawn", 4)
	var d := _of(s, b, "glass_ray")
	var across := d.filter(func(h): return absf(U.adiff(h["angle"], 0.0)) < 0.01)
	var w2 := d.filter(func(h): return T.near(h["warning"], 1.6 + 2.0 * 0.98))
	T.check("glass: Morgenlicht sets three windows, the second across the field", d.size() == 24 and across.size() == 8 and w2.size() == 8
		and across.all(func(h): return T.near(h["warning"], 1.6 + 0.98)) and across.all(func(h): return not Hazards.contains(h, t.x, t.y - 106.0)))
	T.check("glass: the third window leaves her own lane dark", w2.all(func(h): return not Hazards.contains(h, t.x, t.y)))

func test_script() -> void:
	var s := _sim()
	var b := _glass(s, 3)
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
	T.check("glass: her fight begins as written", order.size() >= 4 and order.slice(0, 5) == ["strike", "glass_prism", "strike", "glass_wing", "task"], str(order))
	T.check("glass: the phase is said with its title", says.has("Phase 1 - Erstes Licht"), str(says))
	var def: BossDef = b["def"]
	var T3: Array = def.timeline(b, 3)["steps"]
	T.check("glass: the third phase sets her mirrors once, then repeats from the sun wreath", def.timeline(b, 3)["loop"] == 2
		and T3[1]["k"] == "glass_mirror" and T3[2]["a"] == "strike" and T3[3]["k"] == "glass_halo" and T3[5]["a"] == "rest"
		and T3[6] == {"a": "task", "k": "gaze"} and T3.any(func(x): return x.get("k", "") == "glass_split"), str(T3))
	var T4: Array = def.timeline(b, 4)["steps"]
	T.check("glass: the last phase opens with the dawn, then the wings cut in", T4[1]["k"] == "glass_dawn" and T4[2]["a"] == "rest"
		and T4[4]["k"] == "glass_wing" and T.near(T4[4]["cut"], 0.3) and T4[-2]["k"] == "glass_rain", str(T4))
	var s2 := _sim()
	var b2 := _glass(s2, 1)
	b2["timer"] = 0.0
	var seen := {}
	for n in 60 * 34:
		s2.step({})
		if b2["state"] == "windup":
			seen[b2["cast_key"]] = true
	T.check("glass: with three moves she uses her first three only", seen.keys().all(func(k): return k in ["glass_prism", "glass_wing", "glass_rose", "strike", "task"])
		and seen.size() == 5, str(seen.keys()))

func test_strikes() -> void:
	var s := _sim()
	var b := _glass(s)
	var def: BossDef = b["def"]
	b["y"] = s.hero.y - 180.0
	T.check("glass: a plain strike has no name bar and a short rest", def.step_extra(s, b, {"a": "strike", "k": "wing"}) and b["cast"] == ""
		and _of(s, b, "glass_wing").size() == 1 and T.near(def.rest(b), 0.4) and Hazards.contains(_of(s, b, "glass_wing")[0], s.hero.x, s.hero.y - Hazards.FEET))
	s.hazards.drop_owner(b["hid"])
	b["y"] = s.hero.y - 420.0
	def.step_extra(s, b, {"a": "strike", "k": "wing"})
	T.check("glass: she keeps away: a lance of light instead", _of(s, b, "glass_wing").is_empty() and _of(s, b, "glass_ray").size() == 1
		and Hazards.contains(_of(s, b, "glass_ray")[0], s.hero.x, s.hero.y - Hazards.FEET))

func test_task() -> void:
	var s := _sim()
	var b := _glass(s)
	(b["def"] as BossDef).step_extra(s, b, {"a": "task", "k": "gaze"})
	var g := _of(s, b, "glass_gaze")
	T.check("glass: Sieh nicht hin opens one light over her and lets three panes fall", b["cast"] == "Sieh nicht hin" and g.size() == 1
		and _of(s, b, "glass_shard").size() == 3 and T.near(g[0]["warning"], 2.6))
	s.hazards.drop_owner(b["hid"])
	b["phase"] = 3
	b["court"]["phase"] = 3
	(b["def"] as BossDef).step_extra(s, b, {"a": "task", "k": "gaze"})
	g = _of(s, b, "glass_gaze")
	T.check("glass: from the third phase on a second light opens opposite, later than the first", g.size() == 2 and g[1].get("second", false)
		and T.near(float(g[1]["warning"]) - float(g[0]["warning"]), 1.3) and signf(float(g[1]["y"]) - s.hero.y) != signf(float(g[0]["y"]) - s.hero.y))
	# whoever looks at it is burned, whoever looks away is not
	for looks in [true, false]:
		var s2 := _sim()
		var b2 := _glass(s2)
		(b2["def"] as BossDef).step_extra(s2, b2, {"a": "task", "k": "gaze"})
		for h in _of(s2, b2, "glass_shard"):
			h["dmg"] = 0.0
		var by := ""
		var light: Dictionary = _of(s2, b2, "glass_gaze")[0]
		for n in 60 * 3:
			s2.hero.facing = U.pdir(s2.hero.x, s2.hero.y, light["x"], light["y"]) + (0.0 if looks else 180.0)
			s2.step({})
			for e in s2.take_events():                      # it may take her whole life: she stands up again at once
				if by == "" and e["t"] == "hero_hit":
					by = s2.last_hurt
		T.check("glass: %s" % ("her light burns who looks at it" if looks else "who looks away is spared"), (by == "Sieh nicht hin") == looks, by)

func test_phase() -> void:
	var s := _sim()
	var b := _glass(s)
	_begin(s, b, "glass_halo")
	(b["def"] as BossDef).begin(s, b, "glass_wing", -1)
	b["state"] = "recovery"
	b["timer"] = 0.0
	var H := s.horde
	var i := H.index_of(b["hid"])
	H.hp[i] = H.max_hp[i] * 0.7
	for n in 5:
		s.step({})
	T.check("glass: a change of phase ends her rays and the fans still to come", b["state"] == "transition" and _of(s, b, "glass_ray").is_empty()
		and (b["court"]["flights"] as Array).is_empty())

func test_rage() -> void:
	var s := _sim()
	var b := _glass(s)
	var C: Dictionary = b["court"]
	b["phase"] = 4
	C["phase"] = 4
	C["p4"] = COURT.RAGE_AFTER - 0.01
	s.step({})
	var said := false
	for x in s.bosses.banner:
		said = said or x["text"] == "Morgenlicht"
	T.check("glass: after 150 s of the last phase she calls her dawn", C["rage"] and said)
	_begin(s, b, "glass_prism", 4)
	var r := _of(s, b, "glass_rage")
	T.check("glass: from then on a ring of light closes round her with every cast", r.size() == 1 and T.near(r[0]["r"], 310.0)
		and T.near(r[0]["inner"], 282.0) and T.near(r[0]["grow_to"], 65.0) and T.near(r[0]["warning"], 1.3 + 0.5) and T.near(r[0]["active"], 2.25))
	_begin(s, b, "glass_dawn", 4)
	T.check("glass: the dawn brings no ring", _of(s, b, "glass_rage").is_empty())
