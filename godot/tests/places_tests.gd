extends RefCounted
## Tests of the places and goals of a run (K81 package 5, Teil 3; run_progress and guardians of the GameMaker version):
## twelve places of seven kinds, one per region, away from the start, from each other, from walls and the boss place;
## found when she comes close; ruin, altar, spring, shrine and camp explored by standing in them, with their rewards;
## hidden chests; elite guards that rest with their escorts until harmed, rise, strike, return to their post and leave
## a chest; two goals worth experience of the account; the explored cells. Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_place()
	test_sites()
	test_find()
	test_explore()
	test_blessing()
	test_chest()
	test_guard()
	test_guard_fight()
	test_goals()
	test_explored()
	test_determinism()

## A quiet run whose places lie (one step done).
func _run(seed_value: int = 1, lv: int = Campaign.DEFAULT) -> Sim:
	var s: Sim = T.quiet(seed_value, lv)
	s.places.on = true
	s.step({})
	return s

func _first(s: Sim, kind: String) -> Dictionary:
	for o in s.places.list:
		if o["kind"] == kind:
			return o
	return {}

## What the picture was told about places of one kind.
func _said(s: Sim, kind: String) -> Array:
	return T.events(s, "place").filter(func(e): return e["kind"] == kind)

func _at(s: Sim, o: Dictionary, dx: float = 0.0, dy: float = 0.0) -> void:
	s.hero.x = o["x"] + dx
	s.hero.y = o["y"] + dy

func test_place() -> void:
	var off: Sim = T.quiet(1)
	off.step({})
	T.check("places: off unless switched on (tests, the boss test)", not off.places.placed and off.places.list.is_empty())
	for lv in [0, 1, 2, 3]:
		var s := _run(3, lv)
		var P := s.places
		var counts := {}
		for o in P.list:
			counts[o["kind"]] = int(counts.get(o["kind"], 0)) + 1
		var want := {}
		for k in Places.KINDS:
			want[k[0]] = k[1]
		var start: Vector2 = s.map.start
		var apart := true
		var free := true
		for i in P.list.size():
			var a: Dictionary = P.list[i]
			if U.pdist(a["x"], a["y"], start.x, start.y) < Places.START_GAP:
				apart = false
			if s.map.hall.grow(Places.HALL_PAD).has_point(Vector2(a["x"], a["y"])) or a["x"] < s.map.play.position.x + Places.SPOT_PAD \
					or a["x"] > s.map.play.end.x - Places.SPOT_PAD or a["y"] < s.map.play.position.y + Places.SPOT_PAD or a["y"] > s.map.play.end.y - Places.SPOT_PAD:
				free = false
			for j in range(i + 1, P.list.size()):
				var b: Dictionary = P.list[j]
				if U.pdist(a["x"], a["y"], b["x"], b["y"]) < Places.GAP:
					apart = false
		T.check("places: %s has twelve places of the seven kinds (2 chests, 2 ruins, 2 guards, 2 altars, a spring, a shrine, 2 camps)" % s.map.world,
			P.list.size() == 12 and counts == want, str(counts))
		T.check("places: %s keeps them 700 from the start, 420 apart, in the play area and off the boss place" % s.map.world, apart and free)
	var a1 := _run(5)
	var a2 := _run(5)
	var b: Sim = T.quiet(5)
	b.places.on = true
	b.places.clock = 987654
	b.step({})
	var same := true
	for i in a1.places.list.size():
		if a1.places.list[i]["x"] != a2.places.list[i]["x"] or a1.places.list[i]["kind"] != a2.places.list[i]["kind"]:
			same = false
	T.check("places: the same seed puts them in the same places, the clock of a real game elsewhere", same
		and (b.places.list[0]["x"] != a1.places.list[0]["x"] or b.places.list[0]["y"] != a1.places.list[0]["y"]))
	# one per region: the first twelve kinds fill the twelve regions in turn
	var rw := (U.WORLD_HALF * 2.0 - 2.0 * Places.MARGIN) / 4.0
	var rh := (U.WORLD_HALF * 2.0 - 2.0 * Places.MARGIN) / 3.0
	var regions := {}
	for o in a1.places.list:
		regions[Vector2i(int((o["x"] - Places.MARGIN) / rw), int((o["y"] - Places.MARGIN) / rh))] = true
	T.check("places: they spread over the regions of the map (most regions hold one)", regions.size() >= 8, str(regions.size()))

func test_sites() -> void:
	for lv in [0, 1, 2, 3]:
		var q: Sim = T.quiet(1, lv)
		var n0: int = q.map.circles.size()
		q.places.on = true
		q.step({})
		var S: Dictionary = q.map.data.get("sites", {})
		var with := 0
		for o in q.places.list:
			if q.places.explore_kind(o["kind"]) and String(o["site"]) == S[o["kind"]]["p"]:
				with += 1
		T.check("places: %s stands the kit's piece at each of its eight explorable places" % q.map.world,
			S.size() == 5 and with == 8 and S["ruin"]["p"] == "fundort_ruine", str(with))
		var I: Array = q.places.islands
		T.check("places: %s their islands block feet, the middle stays free to explore" % q.map.world,
			q.map.circles.size() == n0 + I.size() and (I.is_empty() or q.map.blocked(I[0][0], I[0][1], 1.0)) and not q.map.blocked(q.places.list[0]["x"], q.places.list[0]["y"], 1.0))

func test_find() -> void:
	var s := _run()
	var o := _first(s, "ruin")
	_at(s, o, Places.DISCOVER + 20.0, 0.0)
	s.take_events()
	s.step({})
	T.check("places: not found from further away than 380", not o["found"])
	_at(s, o, Places.DISCOVER - 5.0, 0.0)
	s.step({})
	var e: Array = _said(s, "ruin")
	T.check("places: found when she comes close, the picture says so", o["found"] and e.size() == 1 and e[0]["phase"] == "found"
		and e[0]["text"] == "Ruine entdeckt: betritt sie, um sie zu erkunden", str(e))
	s.step({})
	T.check("places: found once", _said(s, "ruin").size() == 1)

func test_explore() -> void:
	# standing in it for 1.5 s explores it; stepping out lets its time run back
	var s := _run()
	var o := _first(s, "ruin")
	_at(s, o)
	var r0: PackedFloat32Array = s.bank.run.duplicate()
	T.run_time(s, 1.0)
	_at(s, o, 200.0, 0.0)
	T.run_time(s, 0.5)
	T.check("places: stepping out lets the time of exploring run back", not o["done"] and o["t"] > 0.0 and o["t"] < 0.6, str(o["t"]))
	_at(s, o)
	T.run_time(s, Places.RUIN_SECONDS + 0.5)        # she stands among them: they come to her at once
	var got: Array = []
	for e in ElementBank.COUNT:
		got.append(s.bank.run[e] - r0[e])
	T.check("places: an explored ruin gives eight large particles (value 6) of all elements", o["done"] and T.near(got[0], 12.0)
		and T.near(got[3], 6.0) and T.near(got[6], 6.0) and T.near(s.bank.run_total() - 48.0, 0.0), str(got))
	# the spring: full life and a magnet that counts as no drop
	var w := _run()
	var sp := _first(w, "spring")
	_at(w, sp)
	w.hero.hp = 10.0
	var m0: int = w.pickups.dropped["magnet"]
	T.run_time(w, Places.RUIN_SECONDS + 0.1)
	var magnet: bool = w.pickups.taken["magnet"] == 1             # it lies at her feet: she takes it at once
	for p in w.pickups.list:
		if p["kind"] == "magnet":
			magnet = true
	T.check("places: the spring heals her fully and leaves a magnet", sp["done"] and T.near(w.hero.hp, w.hero.max_hp) and magnet and w.pickups.dropped["magnet"] == m0)
	# the shrine: sixteen large particles of one element
	var h := _run()
	var sh := _first(h, "shrine")
	_at(h, sh)
	T.run_time(h, Places.RUIN_SECONDS + 0.5)
	var one := {}
	for e in ElementBank.COUNT:
		if h.bank.run[e] > 0.0:
			one[e] = h.bank.run[e]
	var said: Array = T.events(h, "place")
	T.check("places: the shrine gives sixteen large particles of one element", sh["done"] and one.size() == 1 and T.near(one.values()[0], 96.0)
		and String(said.back()["text"]) == "Der Schrein gibt %s-Partikel" % ElementBank.NAMES[one.keys()[0]], str(one))
	# the camp: a potion and a bomb
	var c := _run()
	var cp := _first(c, "camp")
	_at(c, cp)
	T.run_time(c, Places.RUIN_SECONDS + 0.1)
	var kinds: Array = []
	for p in c.pickups.list:
		kinds.append(p["kind"])
	T.check("places: the camp leaves a potion and a bomb", cp["done"] and kinds.has("heal") and kinds.has("bomb"), str(kinds))

func test_blessing() -> void:
	var s := _run()
	var o := _first(s, "altar")
	var h0: float = s.hero.haste
	var p0: float = s.hero.pace_factor(s)
	_at(s, o)
	T.run_time(s, Places.RUIN_SECONDS + 0.1)
	T.check("places: the altar blesses her for 60 s: attack tempo +0.3, pace x1.2", o["done"] and T.near(s.places.bless_until - s.time, Places.ALTAR_SECONDS, 0.2)
		and T.near(s.hero.haste, h0 + Places.ALTAR_HASTE) and T.near(s.hero.pace_factor(s), p0 * (1.0 + Places.ALTAR_MOVE)))
	s.time = s.places.bless_until + 0.1
	s.step({})
	T.check("places: the blessing runs out", not s.places.blessed and T.near(s.hero.haste, h0) and T.near(s.hero.pace_factor(s), p0))

func test_chest() -> void:
	var s := _run()
	var o := _first(s, "chest")
	var d0: int = s.pickups.dropped["chest"]
	var l0: float = s.pickups.last["chest"]
	_at(s, o, 100.0, 0.0)
	s.step({})
	var lies := false
	for p in s.pickups.list:
		if p["kind"] == "chest" and p["id"] == o["ref"]:
			lies = true
	T.check("places: a hidden chest appears when she finds it, not counted as a drop of an elite", o["found"] and lies
		and s.pickups.dropped["chest"] == d0 and s.pickups.last["chest"] == l0)
	_at(s, o)
	s.step({})
	T.check("places: touched, it opens a free choice and the place is done", o["done"] and s.progress.choice_source == "chest" and s.pickups.taken["chest"] == 1)

func test_guard() -> void:
	var s := _run()
	s.test_no_death = true
	var o := _first(s, "guard")
	_at(s, o, Places.DISCOVER - 10.0, 0.0)
	s.take_events()
	s.step({})
	var H := s.horde
	var g := H.index_of(o["ref"])
	var escorts: Array = []
	for i in H.count:
		if H.flags[i] & Horde.F_REST != 0 and H.guard_of[i] == o["ref"] and i != g:
			escorts.append(i)
	var E: Dictionary = H.elites.get(o["ref"], {})
	T.check("places: a guard place is its guardian, an elite without abilities and without a pack", g >= 0 and H.kind[g] == Horde.K_GUARDIAN
		and H.flags[g] & (Horde.F_ELITE | Horde.F_GUARDIAN | Horde.F_REST) == (Horde.F_ELITE | Horde.F_GUARDIAN | Horde.F_REST)
		and (E["traits"] as Array).is_empty() and H.pack[g] == 0 and T.near(H.speed[g], Horde.GD_SPEED) and T.near(H.body_r[g], Horde.GD_BODY)
		and T.near(H.max_hp[g], Horde.elite_life(s.time, s.level_hp)))
	T.check("places: with three escorts that rest with it", escorts.size() == Places.GUARD_ESCORTS)
	T.check("places: the guard place says so itself, not as an elite of the horde", T.events(s, "elite_spawn").is_empty()
		and _said(s, "guard").size() == 1 and _said(s, "guard")[0]["text"] == "Eine Elite-Wache stellt sich dir")
	var gx: float = H.x[g]
	var ex: float = H.x[escorts[0]]
	T.run(s, 120)
	g = H.index_of(o["ref"])
	T.check("places: the group rests at its post while unharmed", T.near(H.x[g], gx) and T.near(H.x[escorts[0]], ex) and H.flags[g] & Horde.F_REST != 0)
	s.take_events()
	H.damage(s, escorts[0], 3.0, 0, 0.0)
	s.step({})
	g = H.index_of(o["ref"])
	var awake := true
	for i in H.count:
		if H.guard_of[i] == o["ref"] and i != g and H.flags[i] & Horde.F_REST != 0:
			awake = false
	T.check("places: harm to one wakes the group: the escorts at once, the guardian rises", awake and H.wake_t[g] >= 0.0
		and H.flags[g] & Horde.F_REST != 0 and T.events(s, "guardian_wake").size() == 1)
	T.run(s, int(Horde.GD_AWAKEN * 60.0) + 2)
	g = H.index_of(o["ref"])
	var d0 := U.pdist(H.x[g], H.y[g], s.hero.x, s.hero.y)
	T.run(s, 60)
	g = H.index_of(o["ref"])
	T.check("places: risen, the guardian walks toward her, slowly", H.flags[g] & Horde.F_REST == 0 and U.pdist(H.x[g], H.y[g], s.hero.x, s.hero.y) < d0 - 20.0)
	# far from its post and out of sight it returns there and rests with the life it has
	s.hero.x = o["x"] + 1400.0 if o["x"] < U.WORLD_HALF else o["x"] - 1400.0
	H.hp[g] = H.max_hp[g] * 0.5
	s.step({})
	g = H.index_of(o["ref"])
	T.check("places: left far behind, it returns to its post and rests with the life it has", H.flags[g] & Horde.F_REST != 0
		and T.near(H.x[g], o["x"]) and T.near(H.y[g], o["y"]) and T.near(H.rest_hp[g], H.hp[g]) and H.hp[g] < H.max_hp[g])
	H.hp[g] = 0.0
	s.take_events()
	s.step({})
	s.step({})
	var chest := false
	for p in s.pickups.list:
		if p["kind"] == "chest" and T.near(p["x"], o["x"]) and T.near(p["y"], o["y"]):
			chest = true
	var said: Array = _said(s, "guard")
	T.check("places: the fallen guardian leaves a chest at its place", o["done"] and chest and said.size() == 1 and said[0]["text"] == "Elite-Wache besiegt")

func test_guard_fight() -> void:
	# awake and close, the guardian strikes its heavy strike with its own values (foe_heavy_config of a guard place)
	var s := _run()
	s.test_no_death = true
	var H := s.horde
	var g := H.make_guardian(s, s.hero.x + 80.0, s.hero.y)
	var gid: int = H.ids[g]
	H.flags[g] &= ~Horde.F_REST
	var S = null
	for k in 600:
		s.step({})
		S = H.heavies.get(gid)
		if S != null:
			break
	T.check("places: the guardian's heavy strike reaches 120 in a fan of 70, winds up 1 s, hits x1.8", S != null and T.near(S["r"], 120.0)
		and T.near(S["span"], 70.0) and T.near(S["wind"], 1.0) and T.near(S["mult"], 1.8) and T.near(S["stagger"], 0.6))
	g = H.index_of(gid)
	T.check("places: close to her it stops and stands", g >= 0 and U.pdist(H.x[g], H.y[g], s.hero.x, s.hero.y) >= Horde.GD_STAND - 15.0)

func test_goals() -> void:
	var s := _run()
	var P := s.places
	var ids := {}
	for g in P.goals:
		ids[g["id"]] = true
	T.check("places: two different goals of the run", P.goals.size() == Places.GOALS and ids.size() == 2)
	P.goals = [{"id": "ruin", "text": "Erkunde eine Ruine.", "target": 1, "progress": 0, "done": false, "base": 0},
		{"id": "kills", "text": "Besiege 400 Monster.", "target": 400, "progress": 0, "done": false, "base": s.kills}]
	var x0: float = s.account.xp
	var o := _first(s, "ruin")
	_at(s, o)
	s.take_events()
	T.run_time(s, Places.RUIN_SECONDS + 0.1)
	var e: Array = T.events(s, "goal_done")
	T.check("places: a goal done gives 600 experience of the account (times the factor of the level)", P.goals[0]["done"] and not P.goals[1]["done"]
		and T.near(s.account.xp - x0, Places.GOAL_XP * s.level_xp) and e.size() == 1
		and e[0]["text"] == "Ziel erfuellt: Erkunde eine Ruine. (+600 Erfahrung)", str(e))
	s.kills += 399
	s.step({})
	T.check("places: a count goal shows its progress", P.goals[1]["progress"] == 399 and not P.goals[1]["done"])
	T.check("places: explore counts ruins, altars, springs, shrines and camps", P.goal_value(s, "explore") == 1 and P.goal_value(s, "ruin") == 1)

func test_explored() -> void:
	var s := _run()
	var P := s.places
	var c := int(s.hero.x / Places.CELL)
	var r := int(s.hero.y / Places.CELL)
	T.check("places: the cells around her are explored, far ones not", P.explored[r * P.cols + c] == 1 and P.explored.size() == P.cols * P.rows
		and P.explored[0] == 0 and P.cols == 26)

func test_determinism() -> void:
	var a := _run(9)
	var b := _run(9)
	for s in [a, b]:
		_at(s, _first(s, "guard"), 200.0, 0.0)
		T.run(s, 240)
	T.check("places: two runs with the same seed agree", a.state_hash() == b.state_hash())
