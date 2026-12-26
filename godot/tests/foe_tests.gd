extends RefCounted
## Tests of the attacks of the horde (FoeAttacks, user 25.12.2026: attacks after Path of Exile 2 instead of rows of
## balls): every kind hits who stands still and misses who steps aside; what is drawn is what strikes; a wall stops it;
## an elite does more of it; who is felled in its leap strikes nothing; the figure and its attack belong together.
## And the plain blow (Horde._skeleton): the first one lands on who stands still; the heavy one is a touch as well.
## Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_figures()
	test_kinds()
	test_true_size()
	test_leap()
	test_walls()
	test_elites()
	test_elite_pace()
	test_stays()
	test_budget()
	test_guard()
	test_blow()
	test_heavy_touch()

## An enemy with the attack k at an offset from her, begun at once; it neither walks nor strikes a blow.
func _with(k: String, dx: float, dy: float = 0.0, big: bool = false) -> Sim:
	var s: Sim = T.quiet()
	s.heavy.enabled = false                # her own blade would cut what is thrown
	var i: int = T.dummy(s, dx, dy)
	s.horde.dmg[i] = 10.0
	s.horde.kind[i] = Horde.K_WARRIOR
	_begin(s, i, k, big)
	return s

func _begin(s: Sim, i: int, k: String, big: bool) -> void:
	s.foes.begin(s, i, big)
	var A: Dictionary = s.foes.acts[s.horde.ids[i]]
	A["k"] = k
	A["D"] = s.foes.numbers(k, big)
	A["wind"] = A["D"]["wind"]
	A["left"] = int(A["D"].get("waves", 1))

## Every world has an attack for each role, and it is one of the figure that wears the role there.
func test_figures() -> void:
	var wrong := []
	for w in WorldView.HORDE_FIGURES:
		for r in 3:
			var f: String = WorldView.HORDE_FIGURES[w][r]
			if not FoeAttacks.BY_WORLD.has(w) or not FoeAttacks.BY_FIGURE.get(f, []).has(FoeAttacks.BY_WORLD[w][r]):
				wrong.append("%s/%d %s" % [w, r, f])
	T.check("foe: in every world the attack fits the figure of the role", wrong.is_empty(), str(wrong))
	var used := {}
	for w in FoeAttacks.BY_WORLD:
		for k in FoeAttacks.BY_WORLD[w]:
			used[k] = true
	for kd in FoeAttacks.OF_OTHERS:
		used[FoeAttacks.OF_OTHERS[kd]] = true
	T.check("foe: every attack is used, larger for an elite and has its cue", used.size() == FoeAttacks.KINDS.size() and FoeAttacks.BIG.size() == used.size() and FoeCraft.STRIKE_CUE.size() == used.size(),
		str(used.keys()))
	T.check("foe: no glowing ball is left to the horde", Shots.THINGS.size() == 3 and WorldView.SHOT_COL.size() == Shots.FAMILIES and WorldView.SHOT_SIZE.size() == Shots.FAMILIES
		and Fx.FAM_COL.size() == Shots.FAMILIES)

## Who stands still is hit once; who steps aside after the aim is fixed is not.
func test_kinds() -> void:
	for k: String in FoeAttacks.KINDS:
		var D: Dictionary = FoeAttacks.KINDS[k]
		var far := clampf(150.0, D["from"], float(D["to"]) - 5.0)
		var s := _with(k, far)
		var first := -1.0
		for n in 260:
			s.step({})
			if first < 0.0 and s.hero.hp < s.hero.max_hp:
				first = s.time
			if k == "leap" and first > 0.0:    # it stands beside her now and would go on with its plain blow
				break
		if k == "flames":                      # they crawl to all sides and leave lanes: some of many runs hit
			var hits := 0
			for j in 12:
				var q := _with(k, 90.0, 0.0)
				q.rng.seed = 100 + j
				T.run(q, 220)
				hits += int(q.hero.hp < q.hero.max_hp)
			T.check("foe: flames reach her now and then, there are gaps", hits >= 2 and hits <= 11, "%d of 12" % hits)
			continue
		T.check("foe: %s hits who stands still" % k, first > float(D["wind"]), "hp %f, first %f" % [s.hero.hp, first])
		T.check("foe: %s takes at least 10 %% and hits once" % k, s.hero.hp <= 104.0 - 10.4 + 0.01 and s.hero.hp >= 104.0 - 10.4 - 0.01 - (12.0 if D.has("stay") else 0.0), "hp %f" % s.hero.hp)
		s = _with(k, far)
		for n in 260:                           # she walks aside once the aim is fixed
			s.step({"mx": 0.0, "my": 1.0} if s.time > float(D["wind"]) * FoeAttacks.LOCK and s.time < float(D["wind"]) + 1.1 else {})
		T.check("foe: %s misses who steps aside" % k, T.near(s.hero.hp, 104.0), "hp %f" % s.hero.hp)

## What is drawn is what strikes: the circle under her feet (PAD) touches the drawn shape, a step farther it does not.
func test_true_size() -> void:
	for k: String in ["crack", "boulder", "thorns", "sand"]:
		var D: Dictionary = FoeAttacks.KINDS[k]
		var half: float = float(D["wide"]) * 0.5 if k == "sand" else float(D.get("end_r", D.get("r", 0.0)))
		for more in [3.0, 16.0]:
			var s := _with(k, 150.0)
			var id := s.horde.ids[0]
			while s.foes.acts.has(id) and s.foes.acts[id]["stage"] == FoeAttacks.READY and s.time < 3.0:
				s.step({})
			s.hero.y += half + float(more)
			T.run(s, 200)
			T.check("foe: %s %s her %d units beside its picture" % [k, "touches" if more < 8.0 else "misses", int(more)], (s.hero.hp < 104.0) == (more < 8.0), "hp %f" % s.hero.hp)

func test_leap() -> void:
	var s := _with("leap", 200.0)
	var from := s.horde.x[0]
	var high := 0.0
	var shade := 0
	for n in 120:
		s.step({})
		high = maxf(high, s.horde.lift[0])
		shade = maxi(shade, s.hazards.count_of(0, "foe_leap"))
	T.check("foe: the leaper flies and lands beside where she stood", high > 30.0 and shade == 1 and from - s.horde.x[0] > 150.0 and s.horde.lift[0] == 0.0 and s.horde.x[0] - s.hero.x > 0.0,
		"high %f, moved %f" % [high, from - s.horde.x[0]])
	s = _with("leap", 200.0)
	var id := s.horde.ids[0]
	while s.foes.acts[id]["stage"] == FoeAttacks.READY:
		s.step({})
	T.run(s, 8)
	s.horde.hp[0] = 0.0
	T.run(s, 60)
	T.check("foe: who is felled in its leap strikes nothing", T.near(s.hero.hp, 104.0) and s.foes.acts.is_empty(), "hp %f" % s.hero.hp)
	# a hit staggers, a long hold breaks the wind-up
	s = _with("crack", 150.0)
	id = s.horde.ids[0]
	T.run(s, 10)
	s.horde.hit_stun[0] = 0.3
	T.run(s, 16)
	T.check("foe: a hit makes the wind-up wait", s.foes.acts.has(id) and float(s.foes.acts[id]["t"]) < 0.25, str(s.foes.acts.get(id)))
	s.horde.hit_stun[0] = 1.2
	T.run(s, 80)
	T.check("foe: a long hold breaks it", not s.foes.acts.has(id) and s.foes.struck == 0 and s.horde.acting[0] == 0)

## Nothing runs on behind a wall.
func test_walls() -> void:
	var s: Sim = T.quiet()
	var spot := Vector2.ZERO
	var a0 := 0.0
	for n in 4000:                             # a free place with a wall within reach
		var x: float = s.map.w * U.UNITS_PER_M * s.rng.randf() if "w" in s.map else s.hero.x + s.rng.randf_range(-3000.0, 3000.0)
		var y: float = s.hero.y + s.rng.randf_range(-3000.0, 3000.0)
		if s.map.blocked(x, y, 30.0):
			continue
		for a in range(0, 360, 45):
			var d := s.foes.way(s, x, y, a, 200.0)
			if d < 150.0 and d > 60.0:
				spot = Vector2(x, y)
				a0 = a
				break
		if spot != Vector2.ZERO:
			break
	T.check("foe: a wall within reach was found", spot != Vector2.ZERO)
	s.shots.single(0, spot.x, spot.y - Hero.CORE_H, a0, 260.0, 1.0, Shots.FAM_KNIFE, 3.0)
	var ended := false
	for n in 120:
		s.events.clear()
		s.step({})
		ended = ended or not T.events(s, "shot_end").is_empty()
	T.check("foe: a knife stops at a wall and stays there", ended and s.shots.n == 0, "%d" % s.shots.n)
	var i: int = T.dummy(s, spot.x - s.hero.x, spot.y - s.hero.y)
	s.hero.x = spot.x + U.ldx(220.0, a0)
	s.hero.y = spot.y + U.ldy(220.0, a0)
	T.check("foe: nobody strikes at a wall between them", not s.foes._open(s, i, false))
	s.hero.x = spot.x + U.ldx(40.0, a0)
	s.hero.y = spot.y + U.ldy(40.0, a0)
	T.check("foe: with a free way it does", s.foes._open(s, i, false))
	_begin(s, i, "crack", false)
	var A: Dictionary = s.foes.acts[s.horde.ids[i]]
	A["dir"] = a0
	s.foes.strike(s, i, A)
	var h: Dictionary = s.hazards.list[-1]
	T.check("foe: a crack ends at the wall", float(h["far"]) < 160.0 and T.near(h["wave"], h["far"]), str(h["far"]))

func test_elites() -> void:
	for pair in [["knife", 5], ["splinter", 9], ["leaves", 7]]:
		var s := _with(pair[0], 200.0, 0.0, true)
		var most := 0
		for n in 60:
			s.step({})
			most = maxi(most, s.shots.n)
		T.check("foe: an elite throws %d (%s)" % [pair[1], pair[0]], most == pair[1], "%d" % most)
	for pair in [["crack", 3], ["thorns", 3], ["bolt", 5], ["flames", 12], ["boulder", 3], ["ember", 3], ["venom", 3]]:
		var s := _with(pair[0], 200.0, 0.0, true)
		var most := 0
		for n in 60:
			s.step({})
			most = maxi(most, s.hazards.count_of(0, "foe_" + String(pair[0])))
		T.check("foe: an elite strikes with %d (%s)" % [pair[1], pair[0]], most == pair[1] or (pair[0] in ["boulder", "ember", "venom"] and most >= 1 and most <= 3), "%d" % most)
	for k in ["leap", "slabs", "sand"]:
		var s := _with(k, 150.0, 0.0, true)
		s.hero.guard_time = 1.0e9
		var n0 := 0
		for n in 300:
			s.events.clear()
			s.step({})
			n0 += T.events(s, "foe_strike").size()
		T.check("foe: an elite strikes %d times in a row (%s)" % [FoeAttacks.BIG[k]["waves"], k], n0 == FoeAttacks.BIG[k]["waves"], "%d" % n0)

## Its clocks run on while it strikes: one attack every 4.8 seconds from start to start, frost and calls as before.
func test_elite_pace() -> void:
	for kd in [Horde.K_WARRIOR, Horde.K_SCOUT, Horde.K_GUARD]:
		var s: Sim = T.quiet()
		s.heavy.enabled = false
		var i: int = T.dummy(s, 150.0, 0.0)
		s.horde.kind[i] = kd
		s.horde.make_elite(s, i, 1, ["frost"])
		var k: String = s.foes.kind_of(s, i)
		s.hero.guard_time = 1.0e9
		s.hero.max_hp = 1.0e9
		s.hero.hp = 1.0e9
		var id: int = s.horde.ids[0]
		var E: Dictionary = s.horde.elites[id]
		var started: Array = []
		var frost := 0
		for n in 1500:
			if s.horde.acting[0] == 0:             # it never comes near enough for its plain blow
				s.horde.x[0] = s.hero.x + 150.0
				s.horde.y[0] = s.hero.y
			s.events.clear()
			var t0: float = E["frost_t"]
			s.step({})
			frost += int(E["frost_t"] > t0)
			if not T.events(s, "foe_ready").is_empty():
				started.append(s.time)
		var gaps: Array = []
		for n in range(1, started.size()):
			gaps.append(started[n] - started[n - 1])
		gaps.sort()                                    # after a leap it stands beside her and strikes its heavy blow once
		T.check("foe: an elite begins every 4.8 s (%s)" % k, gaps.size() >= 4 and gaps[0] > 4.7 and gaps[1] < 4.9 and gaps[2] < 4.9, str(gaps))
		T.check("foe: its trail of frost keeps its pace (%s)" % k, frost >= 40, "%d in 25 s, 44 at most (one in 34 steps)" % frost)

## Burning ground and a puddle stay a while, hurt in ticks and go.
func test_stays() -> void:
	for k in ["ember", "venom"]:
		var s := _with(k, 200.0)
		s.horde.dmg[0] = 40.0
		var hits := 0
		var last := s.hero.hp
		for n in 330:
			s.hero.x += 0.0
			s.step({})
			if s.hero.hp < last - 0.01:
				hits += 1
			last = s.hero.hp
		T.check("foe: %s stays on the ground and goes" % k, hits >= 3 and s.hazards.list.is_empty() and s.foes.lobs.is_empty(), "%d hits, %d left" % [hits, s.hazards.list.size()])

## As often as with the balls: the budget fills from 0.8 to 2.4 a second, one enemy rests five to seven seconds.
func test_budget() -> void:
	var s: Sim = T.quiet()
	s.foes.on = true
	s.hero.guard_time = 1.0e9
	s.time = 0.0
	for k in 24:
		var i: int = T.dummy(s, 170.0 * cos(k * 0.2618), 170.0 * sin(k * 0.2618))
		s.horde.dmg[i] = 1.0
	T.run(s, 1200)
	T.check("foe: about 0.8 attacks a second at the start of a run", s.foes.struck >= 12 and s.foes.struck <= 18, "%d in 20 s" % s.foes.struck)
	# a few enemies cannot strike more often than their rest allows
	s = T.quiet()
	s.foes.on = true
	s.hero.guard_time = 1.0e9
	var one: int = T.dummy(s, 170.0, 0.0)
	for n in 1200:
		s.step({})
		if s.horde.acting[one] == 0:           # its leap brings it to her: back to its place
			s.horde.x[one] = s.hero.x + 170.0
	T.check("foe: one enemy rests five to seven seconds", s.foes.struck >= 3 and s.foes.struck <= 4, "%d in 20 s" % s.foes.struck)
	# a resting guard place starts nothing
	s = T.quiet()
	s.foes.on = true
	var r: int = T.dummy(s, 170.0, 0.0)
	s.horde.flags[r] |= Horde.F_REST
	T.run(s, 300)
	T.check("foe: who still rests does not strike", s.foes.struck == 0)

## After one hit half a second of guard holds against the next one, as with shots; the roll lets everything pass.
func test_guard() -> void:
	var s: Sim = T.quiet()
	for k in 3:
		var i: int = T.dummy(s, 150.0 * cos(k * 2.1), 150.0 * sin(k * 2.1))
		s.horde.dmg[i] = 10.0
		_begin(s, i, "crack", false)
	T.run(s, 85)
	T.check("foe: three at once take only one hit", T.near(s.hero.hp, 104.0 - 10.4, 0.01), "hp %f" % s.hero.hp)

## The plain blow (user 26.12.2026: step closer before it): every role walks up to a heroine who stands still and lands
## its first blow, and every one after it; who steps back while it winds up is not hit.
func test_blow() -> void:
	T.check("blow: it winds up within its reach", Horde.ATTACK_FROM < Horde.ATTACK_REACH)
	for kd in [Horde.K_WARRIOR, Horde.K_SCOUT, Horde.K_GUARD]:
		var s := _blow_run(kd, 4)
		var first_swing := -1.0
		var first_hit := -1.0
		var swings := 0
		var hits := 0
		for n in 480:
			s.step({})
			for e in s.take_events():
				if e["t"] == "enemy_swing":
					swings += 1
					if first_swing < 0.0:
						first_swing = s.time
				elif e["t"] == "hero_hit":
					hits += 1
					if first_hit < 0.0:
						first_hit = s.time
			s.hero.hp = s.hero.max_hp
		T.check("blow: the first blow of role %d lands on her standing still, and all after it" % kd,
			swings >= 8 and first_hit >= first_swing and first_hit - first_swing < 0.05 and hits == swings,
			"swing %.2f hit %.2f, %d of %d" % [first_swing, first_hit, hits, swings])
	var q := _blow_run(Horde.K_WARRIOR, 1)
	var began := false
	var struck := false
	for n in 480:
		var winds: bool = q.horde.attack_time[0] >= 0.0
		if began and not winds:
			break
		began = began or winds
		if winds:                          # away from it, at her walking pace
			var d := U.pdir(q.horde.x[0], q.horde.y[0], q.hero.x, q.hero.y)
			q.hero.x += U.ldx(Hero.MOVE_SPEED, d)
			q.hero.y += U.ldy(Hero.MOVE_SPEED, d)
		q.step({})
		struck = struck or not T.events(q, "hero_hit").is_empty()
		q.take_events()
	T.check("blow: who steps back while it winds up is not hit", began and not struck)

## n enemies of one role round her, plain blows only; her blade rests and their lives never end.
func _blow_run(kd: int, n: int) -> Sim:
	var s: Sim = T.quiet()
	s.heavy.enabled = false
	s.hero.max_hp = 1.0e6
	s.hero.hp = s.hero.max_hp
	for j in n:
		var a := j * TAU / n + 0.3
		var i: int = s.horde.spawn_kind(s, s.hero.x + 120.0 * cos(a), s.hero.y + 120.0 * sin(a), kd)
		s.horde.hp[i] = 1.0e9
		s.horde.max_hp[i] = 1.0e9
		s.horde.flags[i] = 0               # a guard without its heavy strike
	return s

## The heavy strike is a touch (user 26.12.2026, by click): what answers a touch (the form Wall) answers it once, before
## the damage, as with the plain blow.
func test_heavy_touch() -> void:
	var s := _heavy_run(505)
	T.check("heavy touch: a heavy strike loads one blade of the Vergeltung and still hurts", (s.abilities.find(505) as FormWall).blades == 1 and s.hero.hp < s.hero.max_hp,
		"%d blades, life %.1f" % [(s.abilities.find(505) as FormWall).blades, s.hero.hp])
	s = _heavy_run(505, 1.0e6, true)
	T.check("heavy touch: that of an elite as well", (s.abilities.find(505) as FormWall).blades == 1 and s.hero.hp < s.hero.max_hp)
	s = _heavy_run(505, 1.0e6, false, true)
	T.check("heavy touch: a roll through it stays a perfect dodge and is a touch, as with the plain blow", (s.abilities.find(505) as FormWall).blades == 1
		and s.perfect_dodges == 1 and s.hero.hp == s.hero.max_hp, "%d dodges" % s.perfect_dodges)
	s = _heavy_run(741)
	T.check("heavy touch: Eisigel shoots its needles once", s.abilities.find(741).casts == 1, str(s.abilities.find(741).casts))
	s = _heavy_run(743)
	T.check("heavy touch: Hebewind lifts who strikes", (s.abilities.find(743) as FormWall).lifted.size() == 1 and s.horde.lift[0] > 0.0)
	s = _heavy_run(746)
	T.check("heavy touch: Seelenpfand takes a soul, and it catches this blow", s.abilities.find(746).casts == 1 and s.hero.hp == s.hero.max_hp, "life %.1f" % s.hero.hp)
	s = _heavy_run(308)
	T.check("heavy touch: Dornenwall hurts who strikes and pushes it back", s.horde.hp[0] < 1.0e6 and s.horde.x[0] - s.hero.x > 65.0,
		"life %.1f, %.1f away" % [s.horde.hp[0], s.horde.x[0] - s.hero.x])
	s = _heavy_run(308, 0.5)
	T.check("heavy touch: whom the thorns fell strikes no more", s.horde.count == 0 and s.hero.hp == s.hero.max_hp, "%d left, life %.1f" % [s.horde.count, s.hero.hp])

## One heavy strike of a guard (or an elite) 60 beside her, out of reach of its plain blow, up to shortly after the cut;
## she wears this ability alone. roll: she rolls through it.
func _heavy_run(id: int, life: float = 1.0e6, elite: bool = false, roll: bool = false) -> Sim:
	var s: Sim = T.quiet()
	s.heavy.enabled = false
	s.elements.interim = false
	s.time = 120.0
	s.abilities.give(s, id, 1)
	s.abilities.enabled = true
	var H := s.horde
	var i := H.spawn_kind(s, s.hero.x + 60.0, s.hero.y, Horde.K_GUARD)
	if elite:
		H.make_elite(s, i, 1, [], false)
	H.speed[i] = 0.0
	H.max_hp[i] = life
	H.hp[i] = life
	H.dmg[i] = 20.0
	H.fh_cd[i] = 0.0
	var cut := -1
	for n in 120:
		var inp := {}
		var S = null if H.count == 0 else H.heavies.get(H.ids[0])
		if roll and S != null and int(S["stage"]) == 0 and float(S["t"]) >= float(S["wind"]) - 0.05 and s.hero.dodge_cooldown <= 0.0:
			inp = {"mx": 0.0, "my": 1.0, "dodge": true}
		s.step(inp)
		for e in s.take_events():
			if e["t"] == "foe_cut" and cut < 0:
				cut = n
		if cut >= 0 and n >= cut + 12:
			break
	return s
