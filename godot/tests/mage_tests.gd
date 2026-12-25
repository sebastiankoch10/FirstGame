extends RefCounted
## Tests of the Arkanistin (K81 package 4, scripts/sim/arcane.gd and scripts/sim/fox.gd; ObjectPlayer Create,
## class_weapon_auto_step, class_move_release, class_effects_step, spell_projectile_step, weapon_seq_advance,
## weapon_seq_break and scripts/arcanist_fox of the GameMaker version): her class values, the choice of her target,
## the timing of a spell, all nine spells with their numbers, the sequence and its break, the stagger of the finishing
## spells, no spell in a jump, her fox, and what the picture is given. Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_class()
	test_target()
	test_sequence()
	test_timing()
	test_bolt()
	test_sickle()
	test_glyph()
	test_star()
	test_fan()
	test_nova()
	test_double_nova()
	test_comet()
	test_stagger()
	test_jump()
	test_fox()
	test_pictures()

## A quiet run with the Arkanistin at hero level lv; nothing hurts her.
func _sim(lv: int = 1) -> Sim:
	var s: Sim = T.quiet()
	s.set_class("mage")
	s.test_invulnerable = true
	if lv > 1:
		s.progress.level = lv
		s.hero.apply_level(lv)
	s.horde.look(s.hero.x, s.hero.y)
	return s

## Her damage before the factor of a spell: round(56 + power * 1).
func _amount(s: Sim) -> float:
	return float(U.gm_round(Arcane.WEAPON_DAMAGE + s.hero.power * Arcane.POWER_SCALE))

## Runs n steps and gathers the events of the kinds asked for.
func _gather(s: Sim, n: int, kinds: Array) -> Array:
	var out: Array = []
	for i in n:
		s.step({})
		for e in s.take_events():
			if kinds.has(e["t"]):
				e["tick"] = s.tick
				out.append(e)
	return out

## She casts at enemy t now; no other spell follows by itself while the test watches this one.
func _go(s: Sim, t: int) -> void:
	s.packs.start(s)
	s.arcane._start(s, t)
	s.hero.attack_timer = 9999         # her pose does not end
	s.arcane.dur = 9999

## The next spell she casts is spell k: the packages stand just before it.
func _next(s: Sim, k: int) -> void:
	var P := s.packs
	P.got = Packs.COUNT
	P.points = 0
	for p in Packs.COUNT:
		if Packs.LAST[p] == k:
			P.pack = p
			P.points = Packs.NEED
			return
		if Packs.HITS[p].has(k):
			P.pack = p
			P.step = Packs.HITS[p].find(k)
			return

## Steps of the wind-up of the spell under way.
func _rel(s: Sim) -> int:
	return s.arcane.release

func test_class() -> void:
	var s: Sim = T.quiet()
	T.check("mage: the Samurai is the class without a choice", s.hero.klass == "samurai" and s.heavy.enabled and not s.arcane.enabled
		and T.near(s.hero.max_hp, 104.0) and T.near(s.hero.move_speed, 3.4))
	s.set_class("mage")
	T.check("mage: 85 life (reset_round, K33), pace 2.8, power 4", T.near(s.hero.max_hp, 85.0) and T.near(s.hero.hp, 85.0)
		and T.near(s.hero.move_speed, 2.8) and T.near(s.hero.power, 4.0), "%f %f %f" % [s.hero.max_hp, s.hero.move_speed, s.hero.power])
	T.check("mage: her staff replaces the blade", s.arcane.enabled and not s.heavy.enabled)
	var x0 := s.hero.x
	T.run(s, 30, {"mx": 1.0, "my": 0.0})
	T.check("mage: she walks 2.8 per step", T.near(s.hero.x - x0, 84.0, 0.5), "%f" % (s.hero.x - x0))
	s.hero.apply_level(11)
	T.check("mage: every level grows her as every class (+0.15 power, +1.2 life)", T.near(s.hero.power, 5.5) and T.near(s.hero.max_hp, 97.0),
		"%f %f" % [s.hero.power, s.hero.max_hp])

func test_target() -> void:
	var s := _sim()
	var near: int = T.dummy(s, 120.0, 0.0)
	var boss: int = T.dummy(s, -300.0, 0.0)
	s.horde.flags[boss] |= Horde.F_BOSS
	s.horde.look(s.hero.x, s.hero.y)
	T.check("mage: a boss in reach comes first (combat_nearest)", s.arcane.target(s, Arcane.RANGE) == boss)
	s.horde.flags[boss] &= ~Horde.F_BOSS
	T.check("mage: else the nearest", s.arcane.target(s, Arcane.RANGE) == near)
	var s2 := _sim()
	T.dummy(s2, 540.0, 0.0)
	s2.horde.look(s2.hero.x, s2.hero.y)
	T.check("mage: nothing beyond the reach of 480 of her staff", s2.arcane.target(s2, Arcane.RANGE) == -1)

func test_sequence() -> void:
	for row in [[0.0, [1, 2, 3, 6, 1, 2, 3, 6]], [600.0, [1, 2, 3, 6, 4, 5, 3, 6, 1]], [1200.0, [1, 2, 3, 6, 4, 5, 3, 6, 7, 8, 3, 9, 1]]]:
		var s := _sim()
		s.time = row[0]
		T.dummy(s, 0.0, -300.0, 1.0e9)
		var want: Array = row[1]
		var ks := _gather(s, want.size() * 80 + 100, ["ar_cast"]).map(func(e): return e["k"]).slice(0, want.size())
		T.check("mage: from minute %d on she casts %s" % [int(row[0] / 60.0), str(want)], ks == want, str(ks))
	# damage sets the running package back, a full charge stays
	var d := _sim()
	d.test_invulnerable = false
	d.time = 10.0
	d.packs.step = 2
	d.packs.points = 2
	d.hero.receive(d, 5.0, 0.0, d.hero.x, d.hero.y)
	T.check("mage: damage sets the running package back", d.packs.step == 0 and d.packs.points == 0)
	# the charges of the Arkane Welle come with the second package, the flawless ones with the third
	var c := _sim()
	var got: Array = []
	for n in [1, 2, 3]:
		c.packs.got = n
		got.append([Arcane.has_charge(c), Arcane.has_flawless(c)])
	T.check("mage: the Arkane Welle comes with minute 10, Makellos with minute 20", got == [[false, false], [true, false], [true, true]], str(got))

func test_timing() -> void:
	var s := _sim()
	T.dummy(s, 0.0, -300.0, 1.0e9)
	var ev := _gather(s, 160, ["ar_cast", "ar_release"])
	var casts: Array = []
	var rels: Array = []
	for e in ev:
		(casts if e["t"] == "ar_cast" else rels).append(e["tick"])
	T.check("mage: she begins at once at a target in reach", casts.size() >= 2 and casts[0] <= 2, str(casts))
	T.check("mage: one spell a second without an ability, most of it wind-up", casts.size() >= 2 and rels.size() >= 1 and casts[1] - casts[0] == int(Packs.BARE)
		and rels[0] - casts[0] >= 35, "%s %s" % [casts, rels])
	T.check("mage: she faces the target while she casts", T.near(s.hero.attack_direction, 90.0, 0.5))
	T.check("mage: spell 4 and its kin raise the staff 22 of 44 steps", Arcane.TIMELINE[3] == [44, 22] and Arcane.TIMELINE[5] == [44, 22]
		and Arcane.TIMELINE[7] == [44, 22] and Arcane.TIMELINE[8] == [44, 22] and Arcane.TIMELINE[4] == [30, 12])
	# the pose: the staff rises in pictures 0-2, picture 3 is the release
	s.arcane.dur = 30
	s.arcane.release = 12
	s.hero.attack_timer = 30
	var f0 := s.arcane.pose_frame(s.hero)
	s.hero.attack_timer = 18
	var f1 := s.arcane.pose_frame(s.hero)
	s.hero.attack_timer = 1
	var f2 := s.arcane.pose_frame(s.hero)
	T.check("mage: her pose runs 0, the release on picture 3, then to 7", f0 == 0 and f1 == 3 and f2 == 7, "%d %d %d" % [f0, f1, f2])

func test_bolt() -> void:
	var s := _sim()
	var e: int = T.dummy(s, 0.0, -300.0, 1000.0)
	var ev: Array = []
	for i in 90:                          # until the first bolt struck
		ev += _gather(s, 1, ["ar_bolt_hit"])
		if not ev.is_empty():
			break
	T.check("mage: spell 1 is a bolt that strikes the first enemy", ev.size() == 1 and s.arcane.bolts.is_empty())
	T.check("mage: it deals round(56 + 4) = 60", T.near(s.horde.hp[e], 940.0), "%f" % s.horde.hp[e])
	# it flies 10 per step for the reach of the staff and is gone
	s = _sim()
	s.arcane.k = 1
	s.arcane._bolt(s, 0.0, 60.0)
	var b: Dictionary = s.arcane.bolts[0]
	var x0: float = b["x"]
	T.check("mage: the bolt leaves 23 ahead of her and 20 above her feet", T.near(x0, s.hero.x + 23.0) and T.near(b["y"], s.hero.y - 20.0))
	s.arcane._fly_all(s)
	T.check("mage: it flies 10 per step", T.near(b["x"] - x0, 10.0))
	for i in 47:
		s.arcane._fly_all(s)
	T.check("mage: it lives 48 steps (480 at 10 per step)", s.arcane.bolts.is_empty())

func test_sickle() -> void:
	var s := _sim()
	var front: int = T.dummy(s, 120.0, 0.0)
	var side: int = T.dummy(s, 0.0, -130.0)
	var behind: int = T.dummy(s, -110.0, 0.0)
	var far: int = T.dummy(s, 190.0, 0.0)
	_next(s, 2)
	_go(s, front)
	T.run(s, _rel(s) + 7)
	var d := float(U.gm_round(_amount(s) * 1.4))
	T.check("mage: spell 2, the sickle, cuts before her: 1.4 times her damage", T.near(100000.0 - s.horde.hp[front], d), "%f" % (100000.0 - s.horde.hp[front]))
	T.check("mage: its sector is 120 degrees", T.near(s.horde.hp[side], 100000.0) and T.near(s.horde.hp[behind], 100000.0))
	T.check("mage: its reach is 155", T.near(s.horde.hp[far], 100000.0))
	_next(s, 7)
	_go(s, front)
	var hp0: float = s.horde.hp[far]
	T.run(s, _rel(s) + 7)
	T.check("mage: spell 7, the lance, reaches 210 with 2.2 times", T.near(hp0 - s.horde.hp[far], float(U.gm_round(_amount(s) * 2.2))), "%f" % (hp0 - s.horde.hp[far]))

func test_glyph() -> void:
	var s := _sim()
	var t: int = T.dummy(s, 200.0, 0.0)
	var by: int = T.dummy(s, 200.0, 110.0)
	var out: int = T.dummy(s, 200.0, 160.0)
	_next(s, 3)
	_go(s, t)
	T.run(s, _rel(s) + 17)
	T.check("mage: spell 3, the glyph, waits 0.3 s", T.near(s.horde.hp[t], 100000.0))
	T.run(s, 2)
	var d := float(U.gm_round(_amount(s) * 1.8))
	T.check("mage: then it strikes under the target with 1.8 times", T.near(100000.0 - s.horde.hp[t], d) and T.near(100000.0 - s.horde.hp[by], d),
		"%f %f" % [100000.0 - s.horde.hp[t], 100000.0 - s.horde.hp[by]])
	T.check("mage: within 130 of it", T.near(s.horde.hp[out], 100000.0))

func test_star() -> void:
	var s := _sim(5)
	var t: int = T.dummy(s, 250.0, 0.0)
	var by: int = T.dummy(s, 250.0, 150.0)
	_next(s, 4)
	_go(s, t)
	T.run(s, _rel(s) + 58)
	T.check("mage: spell 4, the star, falls for a second", T.near(s.horde.hp[t], 100000.0))
	T.run(s, 4)
	var d := float(U.gm_round(_amount(s) * 3.5))
	T.check("mage: then it strikes 170 around the target with 3.5 times", T.near(100000.0 - s.horde.hp[t], d) and T.near(100000.0 - s.horde.hp[by], d),
		"%f" % (100000.0 - s.horde.hp[t]))

func test_fan() -> void:
	var s := _sim(5)
	var t: int = T.dummy(s, 300.0, 0.0)
	_next(s, 5)
	_go(s, t)
	T.run(s, _rel(s))
	var dirs: Array = []
	for b in s.arcane.bolts:
		dirs.append(roundf(b["dir"]))
	dirs.sort()
	T.check("mage: spell 5 casts three bolts 14 degrees apart", dirs == [-14.0, 0.0, 14.0] or dirs == [0.0, 14.0, 346.0], str(dirs))
	T.check("mage: each with round(0.9 times) her damage", s.arcane.bolts.size() == 3 and T.near(s.arcane.bolts[0]["dmg"], float(U.gm_round(_amount(s) * 0.9))))

func test_nova() -> void:
	var s := _sim(5)
	var t: int = T.dummy(s, 250.0, 0.0)
	var pulled: int = T.dummy(s, 250.0, 240.0)
	_next(s, 6)
	_go(s, t)
	T.run(s, _rel(s) + 61)
	var d := float(U.gm_round(_amount(s) * 3.5))
	T.check("mage: spell 6, the supernova, strikes after a second with 3.5 times", T.near(100000.0 - s.horde.hp[t], d), "%f" % (100000.0 - s.horde.hp[t]))
	var y0: float = s.horde.y[pulled]
	T.run(s, 10)
	T.check("mage: it pulls the horde within 1.4 times its radius toward its heart", s.horde.y[pulled] < y0 - 20.0, "%f -> %f" % [y0, s.horde.y[pulled]])
	T.run(s, 12)
	T.check("mage: a second blast at 1.32 s with half the damage", T.near(100000.0 - s.horde.hp[t], d + float(U.gm_round(_amount(s) * 3.5 * 0.5))),
		"%f" % (100000.0 - s.horde.hp[t]))
	var s2 := _sim(5)
	var bt: int = T.dummy(s2, 250.0, 0.0)
	s2.horde.flags[bt] |= Horde.F_BOSS
	var bx: float = s2.horde.x[bt]
	_next(s2, 6)
	_go(s2, bt)
	T.run(s2, _rel(s2) + 75)
	T.check("mage: it never pulls a boss", T.near(s2.horde.x[bt], bx))

func test_double_nova() -> void:
	var s := _sim(10)
	var t: int = T.dummy(s, 200.0, 0.0)
	var other: int = T.dummy(s, -260.0, 0.0)
	_next(s, 8)
	_go(s, t)
	var ev := _gather(s, _rel(s), ["ar_release"])
	T.check("mage: spell 8 casts a second nova on a group well away from the first", ev.size() == 1 and ev[0].has("t2x")
		and T.near(ev[0]["t2x"], s.horde.x[other]), str(ev))
	T.run(s, 62)
	var d := float(U.gm_round(_amount(s) * 2.5))
	T.check("mage: both strike with 2.5 times", T.near(100000.0 - s.horde.hp[t], d) and T.near(100000.0 - s.horde.hp[other], d),
		"%f %f" % [100000.0 - s.horde.hp[t], 100000.0 - s.horde.hp[other]])
	T.run(s, 20)
	T.check("mage: only the second nova blasts twice (the first ends at 1.3 s)", T.near(100000.0 - s.horde.hp[t], d)
		and T.near(100000.0 - s.horde.hp[other], d + float(U.gm_round(_amount(s) * 2.5 * 0.5))), "%f %f" % [100000.0 - s.horde.hp[t], 100000.0 - s.horde.hp[other]])

func test_comet() -> void:
	var s := _sim(10)
	var t: int = T.dummy(s, 250.0, 0.0)
	var by: int = T.dummy(s, 250.0, 215.0)
	_next(s, 9)
	_go(s, t)
	T.run(s, _rel(s) + 62)
	var d := float(U.gm_round(_amount(s) * 5.0))
	T.check("mage: spell 9, the comet, strikes 230 around with 5 times", T.near(100000.0 - s.horde.hp[t], d) and T.near(100000.0 - s.horde.hp[by], d),
		"%f" % (100000.0 - s.horde.hp[t]))

func test_stagger() -> void:
	var s := _sim()
	var t: int = T.dummy(s, 200.0, 0.0)
	_next(s, 1)
	_go(s, t)
	T.run(s, _rel(s) + 20)
	T.check("mage: a bolt does not stagger", T.near(s.horde.hit_stun[t], 0.0), "%f" % s.horde.hit_stun[t])
	s = _sim()
	t = T.dummy(s, 200.0, 0.0)
	_next(s, 6)
	_go(s, t)
	T.run(s, _rel(s) + 62)
	T.check("mage: the Ladungshieb staggers (hit_is_heavy)", s.horde.hit_stun[t] > 0.0)

func test_jump() -> void:
	var s := _sim()
	T.dummy(s, 0.0, -300.0)
	s.step({"jump": true})
	s.take_events()
	var ev := _gather(s, 20, ["ar_cast"])
	T.check("mage: no spell begins in a jump", ev.is_empty() and s.hero.airborne())
	var s2 := _sim()
	T.dummy(s2, 0.0, -300.0)
	T.run(s2, 3)
	s2.step({"jump": true})
	var ev2 := _gather(s2, 50, ["ar_release"])
	T.check("mage: a spell under way still leaves the staff in the air", ev2.size() == 1)

func test_fox() -> void:
	var s := _sim()
	T.run(s, 2)
	var F: Fox = s.arcane.fox
	T.check("mage: her fox starts beside her", U.pdist(F.x, F.y, s.hero.x, s.hero.y) < 70.0)
	T.run(s, 240, {"mx": 1.0, "my": 0.0})
	T.check("mage: it keeps up with her", U.pdist(F.x, F.y, s.hero.x, s.hero.y) < 90.0, "%f" % U.pdist(F.x, F.y, s.hero.x, s.hero.y))
	var sat := false
	for i in 900:
		s.step({})
		sat = sat or F.pose()[0] == "sit"
	T.check("mage: it sits down after a while of standing", sat)
	var t: int = T.dummy(s, 220.0, 0.0)
	_next(s, 2)
	_go(s, t)
	T.run(s, 14)
	T.check("mage: on spell 2 it leaps toward the target", F.role == "leap" and F.x > s.hero.x + 40.0 and F.z > 0.0, "%s %f" % [F.role, F.x - s.hero.x])
	T.check("mage: and shows its own pose of the spell", F.pose()[0] == "hit2")
	T.run(s, 40)
	T.check("mage: then it comes back", F.role == "" and U.pdist(F.x, F.y, s.hero.x, s.hero.y) < 90.0)
	T.check("mage: it is no enemy and no target", s.horde.count == 1)
	T.check("mage: its parts (fox_hit_role)", Fox.role_of(3) == ["glyph", 0.75] and Fox.role_of(6) == ["cast", 0.7] and Fox.role_of(1) == ["cast", 0.35]
		and Fox.role_of(8) == ["leap", 0.55])

func test_pictures() -> void:
	var s := _sim(5)
	var t: int = T.dummy(s, 300.0, 0.0)
	_next(s, 4)
	_go(s, t)
	T.run(s, _rel(s) + 25)
	var pics: Array = s.arcane.pictures()
	T.check("mage: the star shows on its arc from the staff", pics.size() == 1 and pics[0]["h"] > 120.0 and pics[0]["x"] > s.hero.x + 60.0, str(pics))
	_next(s, 1)
	s.arcane.areas.clear()
	_go(s, t)
	T.run(s, _rel(s) + 10)
	pics = s.arcane.pictures()
	T.check("mage: a bolt in flight shows as a shot", pics.size() == 1 and pics[0]["look"] == "shot")
