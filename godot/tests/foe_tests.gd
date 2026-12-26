extends RefCounted
## Tests of what guardians and the creatures of the forest throw and break open (FoeAttacks). The horde itself has no
## attack beside its blow (user 26.12.2026); its packs: foe_pack_tests.gd.
## And the plain blow (Horde._skeleton): the first one lands on who stands still; the heavy one is a touch as well. Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_table()
	test_plain_horde()
	test_crack()
	test_true_size()
	test_hold()
	test_walls()
	test_forest()
	test_guard()
	test_blow()
	test_heavy_touch()

## A guardian's crack at an offset from her, begun at once; the enemy neither walks nor strikes a blow.
func _crack(dx: float, dy: float = 0.0) -> Sim:
	var s: Sim = T.quiet()
	s.heavy.enabled = false
	var i: int = T.dummy(s, dx, dy)
	s.horde.dmg[i] = 10.0 / FoeAttacks.GUARDIAN_SHARE
	s.horde.kind[i] = Horde.K_WARRIOR
	s.foes.begin(s, i)
	return s

func test_table() -> void:
	T.check("foe: only the crack of a guardian and the casts of the forest are left", FoeAttacks.KINDS.size() == 5 and FoeAttacks.OF_FOREST.size() == 4)
	T.check("foe: every one has its cue", ["crack", "leaves", "venom", "flames"].all(func(k): return FoeCraft.STRIKE_CUE.has(k)) and FoeCraft.STRIKE_CUE.size() == 4)
	T.check("foe: every kind of shot has its colour and size", WorldView.SHOT_COL.size() == Shots.FAMILIES and WorldView.SHOT_SIZE.size() == Shots.FAMILIES
		and Fx.FAM_COL.size() == Shots.FAMILIES and Shots.THINGS.size() == 1)

## Warriors, scouts and guards walk and strike: nothing flies, nothing lies on the ground, nobody jumps.
func test_plain_horde() -> void:
	var s: Sim = T.quiet()
	s.hero.guard_time = 1.0e9
	for k in 24:
		var i: int = T.dummy(s, 170.0 * cos(k * 0.2618), 170.0 * sin(k * 0.2618))
		s.horde.kind[i] = k % 3
	var other := 0
	for n in 900:
		s.events.clear()
		s.step({})
		other += s.shots.n + s.hazards.list.size() + s.foes.lobs.size() + s.foes.acts.size() + T.events(s, "foe_strike").size()
		for i in s.horde.count:
			other += int(s.horde.lift[i] > 0.0)
	T.check("foe: the plain horde has nothing but its blow", other == 0, "%d" % other)

## Who stands still is hit once; who steps aside after the aim is fixed is not.
func test_crack() -> void:
	var D: Dictionary = FoeAttacks.KINDS["crack"]
	var s := _crack(150.0)
	var first := -1.0
	for n in 260:
		s.step({})
		if first < 0.0 and s.hero.hp < s.hero.max_hp:
			first = s.time
	T.check("foe: the crack hits who stands still, once", first > float(D["wind"]) and T.near(s.hero.hp, 104.0 - 10.4, 0.01), "hp %f, first %f" % [s.hero.hp, first])
	s = _crack(150.0)
	for n in 260:
		s.step({"mx": 0.0, "my": 1.0} if s.time > float(D["wind"]) * FoeAttacks.LOCK and s.time < float(D["wind"]) + 1.1 else {})
	T.check("foe: it misses who steps aside", T.near(s.hero.hp, 104.0), "hp %f" % s.hero.hp)
	s = _crack(150.0)
	var most := 0
	for n in 90:
		s.step({})
		most = maxi(most, s.hazards.count_of(0, "foe_crack"))
	T.check("foe: three cracks side by side", most == 3, "%d" % most)

## What is drawn is what strikes: the circle under her feet (PAD) touches the drawn shape, a step farther it does not.
func test_true_size() -> void:
	for more in [3.0, 16.0]:
		var s := _crack(150.0)
		var id := s.horde.ids[0]
		while s.foes.acts.has(id) and s.foes.acts[id]["stage"] == FoeAttacks.READY and s.time < 3.0:
			s.step({})
		s.hero.y += float(FoeAttacks.KINDS["crack"]["r"]) + float(more)
		T.run(s, 200)
		T.check("foe: the crack %s her %d units beside its picture" % ["touches" if more < 8.0 else "misses", int(more)], (s.hero.hp < 104.0) == (more < 8.0), "hp %f" % s.hero.hp)

## A hit staggers, a long hold breaks the wind-up.
func test_hold() -> void:
	var s := _crack(150.0)
	var id := s.horde.ids[0]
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
	s.shots.single(0, spot.x, spot.y - Hero.CORE_H, a0, 260.0, 1.0, Shots.FAM_LEAF, 3.0)
	var ended := false
	for n in 120:
		s.events.clear()
		s.step({})
		ended = ended or not T.events(s, "shot_end").is_empty()
	T.check("foe: a leaf stops at a wall", ended and s.shots.n == 0, "%d" % s.shots.n)
	var i: int = T.dummy(s, spot.x - s.hero.x, spot.y - s.hero.y)
	s.hero.x = spot.x + U.ldx(220.0, a0)
	s.hero.y = spot.y + U.ldy(220.0, a0)
	T.check("foe: nobody strikes at a wall between them", not s.foes._open(s, i))
	s.hero.x = spot.x + U.ldx(40.0, a0)
	s.hero.y = spot.y + U.ldy(40.0, a0)
	T.check("foe: with a free way it does", s.foes._open(s, i))
	s.foes.begin(s, i)
	var A: Dictionary = s.foes.acts[s.horde.ids[i]]
	A["dir"] = a0
	s.foes.strike(s, i, A)
	var h: Dictionary = s.hazards.list[-1]
	T.check("foe: a crack ends at the wall", float(h["far"]) < 160.0 and T.near(h["wave"], h["far"]), str(h["far"]))

## The casts of the forest: leaves fly, venom leaves a puddle, ghost flames crawl to all sides.
func test_forest() -> void:
	var s: Sim = T.quiet()
	s.heavy.enabled = false
	var i: int = T.dummy(s, 150.0, 0.0)
	s.horde.kind[i] = Horde.K_FAIRY
	s.foes.cast(s, i, 180.0, 10.0)
	T.check("foe: the fairy throws three leaves", s.shots.n == 3, "%d" % s.shots.n)
	s = T.quiet()
	s.heavy.enabled = false
	i = T.dummy(s, 200.0, 0.0)
	s.horde.kind[i] = Horde.K_SNAKE
	s.foes.cast(s, i, 180.0, 40.0)
	s.horde.kind[i] = Horde.K_WARRIOR
	var hits := 0
	var last := s.hero.hp
	for n in 330:
		s.step({})
		hits += int(s.hero.hp < last - 0.01)
		last = s.hero.hp
	T.check("foe: venom stays on the ground and goes", hits >= 3 and s.hazards.list.is_empty() and s.foes.lobs.is_empty(), "%d hits, %d left" % [hits, s.hazards.list.size()])
	for pair in [[Horde.K_WISP, 7], [Horde.K_WISP_GREAT, 12]]:
		s = T.quiet()
		i = T.dummy(s, 150.0, 0.0)
		s.horde.kind[i] = pair[0]
		s.foes.cast(s, i, 180.0, 10.0)
		T.check("foe: %d ghost flames" % pair[1], s.hazards.count_of(0, "foe_flames") == pair[1])

## After one hit half a second of guard holds against the next one, as with shots.
func test_guard() -> void:
	var s: Sim = T.quiet()
	for k in 3:
		var i: int = T.dummy(s, 150.0 * cos(k * 2.1), 150.0 * sin(k * 2.1))
		s.horde.dmg[i] = 10.0 / FoeAttacks.GUARDIAN_SHARE
		s.foes.begin(s, i)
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
