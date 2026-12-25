extends RefCounted
## Tests of the reactions (K81 package 2): scripts/reactions (rx_mark, rx_spend, rx_ignite, rx_react, rx_fire,
## rx_on_death, rx_field_step, rx_offers, rx_move_factor, rx_damage_taken, rx_enemy_goal), and that abilities never fuse
## (user 25.12.2026). Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_data()
	test_no_pile()
	test_between()
	test_two_orbs()
	test_gap()
	test_all_pairs()
	test_burst_pairs()
	test_hold()
	test_pull_and_fear()
	test_crystal()
	test_grave()
	test_darkness_and_wings()
	test_sunfire()
	test_souls()
	test_cloud_and_twister()
	test_in_play()
	test_never_fuse()

## An ability of the form Geschoss in element el (its Fassung): what the tests hit with.
func _form(el: int) -> Form:
	return Abilities.make(Abilities.fassung(401, el))

## A standing enemy that never touches her.
func _foe(s: Sim, dx: float, dy: float, life: float = 100000.0) -> int:
	var i: int = T.dummy(s, dx, dy, life)
	s.horde.dmg[i] = 0.0
	return i

## The same with a second orb of element el2.
func _two(el: int, el2: int) -> Form:
	var f := _form(el)
	f.el2 = el2
	return f

func _fire(s: Sim, a: int, b: int, i: int, base: float = 20.0) -> void:
	s.reactions.fire(s, a, b, s.horde.ids[i], base)

func _has_field(s: Sim, kind: String) -> bool:
	for f in s.reactions.fields:
		if f["kind"] == kind:
			return true
	return false

func test_data() -> void:
	var D: Dictionary = AbilityData.data()["reactions"]
	T.check("reactions: 21 pairs, each with a name and a card line (rx_pair)", D["pairs"].size() == 21 and Reactions.pair(0, 1)["name"] == "Dampf"
		and Reactions.pair(6, 5)["name"] == "Finsternis" and Reactions.pair(3, 3).is_empty())
	T.check("reactions: the times of GameMaker (RX_SPELL_GAP 1.5, RX_SPELL_QUEUE 40, RX_HOLD_IO .32)",
		T.near(Reactions.time_of("spell_gap"), 1.5) and int(Reactions.time_of("spell_queue")) == 40 and T.near(Reactions.time_of("hold_io"), 0.32))

## Abilities react with each other through the element they leave on an enemy (user 25.12.2026, "Zwischen allen Elementen").
func test_between() -> void:
	var s: Sim = T.quiet()
	var e := _foe(s, 200.0, 0.0)
	var n := _foe(s, 900.0, 0.0)
	_form(0).hit(s, e, 10.0, 0.0)
	T.check("reactions: a first hit of fire leaves fire and sets nothing off", s.reactions.pending.is_empty() and s.reactions.state_of(s, e) == 0)
	_form(0).hit(s, e, 10.0, 0.0)
	T.check("reactions: fire on fire does not react", s.reactions.pending.is_empty())
	s.horde.burn_time[e] = 50.0
	s.take_events()
	_form(1).hit(s, e, 10.0, 0.0)
	var ig: Array = T.events(s, "rx_ignite")
	T.check("reactions: ice of another ability on a burning enemy: Dampf, and the fire is gone",
		ig.size() == 1 and ig[0]["a"] == 1 and ig[0]["el"] == 0 and s.reactions.state_of(s, e) == -1 and s.horde.burn_time[e] == 0.0 and s.reactions.pending.size() == 1)
	_form(2).hit(s, e, 10.0, 0.0)
	_form(3).hit(s, e, 10.0, 0.0)
	T.check("reactions: within 1.5 s nothing more goes off there, the last element stays on it", s.reactions.pending.size() == 1 and s.reactions.state_of(s, e) == 3)
	_form(0).hit(s, n, 10.0, 0.0)
	T.run(s, 4 * 60 + 5)
	_form(1).hit(s, n, 10.0, 0.0)
	T.check("reactions: after 4 s the element has gone", s.reactions.seen.get("0_1", 0) == 1 and s.reactions.pending.is_empty() and s.reactions.state_of(s, n) == 1)
	var bad: Array = []
	for a in Elements.COUNT:
		for b in Elements.COUNT:
			var q: Sim = T.quiet()
			var i := _foe(q, 200.0, 0.0)
			_form(a).hit(q, i, 10.0, 0.0)
			_form(b).hit(q, i, 10.0, 0.0)
			T.run(q, 90)
			if q.reactions.seen.get(Reactions.key(a, b), 0) != (0 if a == b else 1):
				bad.append([a, b])
	T.check("reactions: between all seven elements, in both orders", bad.is_empty(), str(bad))
	var w: Sim = T.quiet()
	var m := _foe(w, 200.0, 0.0)
	_form(0).hit(w, m, 10.0, 0.0)
	w.reactions.weapon_hit(w, m)
	T.check("reactions: her weapon sets nothing off and leaves the element", w.reactions.pending.is_empty() and w.reactions.state_of(w, m) == 0)
	_two(1, 2).hit(w, m, 10.0, 0.0)
	T.check("reactions: an ability with two orbs sets its own pair off, not the one with what lies there",
		w.reactions.pending.size() == 1 and Reactions.key(w.reactions.pending[0]["a"], w.reactions.pending[0]["b"]) == "1_2")

## An ability with orbs of two different elements reacts by itself.
func test_two_orbs() -> void:
	var s: Sim = T.quiet()
	var e := _foe(s, 200.0, 0.0)
	s.horde.burn_time[e] = 50.0
	s.take_events()
	_two(0, 0).hit(s, e, 10.0, 0.0)
	T.check("reactions: two orbs of the same element do not react", s.reactions.pending.is_empty() and not Reactions.reacts(_two(3, 3)))
	_two(0, 1).hit(s, e, 10.0, 0.0)
	var ig: Array = T.events(s, "rx_ignite")
	T.check("reactions: a Feuerball with an orb of ice in it sets Dampf off with its first hit", s.reactions.pending.size() == 1 and ig.size() == 1 and ig[0]["el"] == 0 and ig[0]["a"] == 1)
	T.check("reactions: what burns goes on burning", s.horde.burn_time[e] >= 50.0)
	T.run(s, 10)
	T.check("reactions: the reaction follows half the ignition later (0.18 s)", s.reactions.seen.get("0_1", 0) == 0)
	T.run(s, 2)
	T.check("reactions: fire and ice make Dampf, a cloud", s.reactions.seen.get("0_1", 0) == 1 and _has_field(s, "steam"))
	var hp0: float = s.horde.hp[e]
	s.horde.burn_time[e] = 0.0
	T.run(s, 24)
	var dmg := maxf(4.0, float(U.gm_round((10.0 * 2.0 + s.hero.power * 2.0))))
	T.check("reactions: the steam strikes after its phase in with a quarter of the reaction at half its strength and slows",
		T.near(hp0 - s.horde.hp[e], float(U.gm_round(dmg * 0.25 * Reactions.STRENGTH))) and s.horde.slow_time[e] > 0.0, "%.1f" % (hp0 - s.horde.hp[e]))
	var pairs := true
	for a in Elements.COUNT:
		for b in Elements.COUNT:
			pairs = pairs and Reactions.reacts(_two(a, b)) == (a != b) and not Reactions.reacts(_form(a))
	T.check("reactions: with every pair of elements it is so, with one orb never", pairs)

func test_gap() -> void:
	var s: Sim = T.quiet()
	var e := _foe(s, 200.0, 0.0)
	_two(0, 1).hit(s, e, 10.0, 0.0)
	_two(0, 1).hit(s, e, 10.0, 0.0)
	_two(2, 3).hit(s, e, 10.0, 0.0)
	T.check("reactions: one enemy reacts to abilities at most every 1.5 s", s.reactions.pending.size() == 1)
	T.run(s, 92)
	_two(2, 3).hit(s, e, 10.0, 0.0)
	T.check("reactions: after 1.5 s it reacts again", s.reactions.pending.size() == 1 and s.reactions.pending[0]["a"] == 3 and s.reactions.pending[0]["b"] == 2)
	var q: Sim = T.quiet()
	var g := _foe(q, 200.0, 0.0)
	for k in 40:
		q.reactions.pending.append({"kind": 0, "a": 0, "b": 1, "eid": 0, "x": 0.0, "y": 0.0, "base": 1.0, "age": 0.0, "due": 99.0})
	_two(0, 1).hit(q, g, 10.0, 0.0)
	T.check("reactions: with 40 reactions waiting none is added (RX_SPELL_QUEUE)", q.reactions.pending.size() == 40)

func test_all_pairs() -> void:
	var bad: Array = []
	for a in Elements.COUNT:
		for b in range(a + 1, Elements.COUNT):
			var s: Sim = T.quiet()
			var e := _foe(s, 120.0, 0.0)
			_fire(s, a, b, e)
			T.run(s, 150)
			if s.reactions.seen.get(Reactions.key(a, b), 0) != 1 or s.horde.hp[e] >= s.horde.max_hp[e]:
				bad.append(Reactions.key(a, b))
	T.check("reactions: every one of the 21 pairs goes off and hurts the enemy it was set off on", bad.is_empty(), str(bad))

func test_burst_pairs() -> void:
	var s: Sim = T.quiet()
	var e := _foe(s, 120.0, 0.0)
	var n1 := _foe(s, 170.0, 0.0)
	var far := _foe(s, 300.0, 0.0)
	_fire(s, 0, 2, e)
	T.check("reactions: Ueberladung strikes the neighbours within 80, not further", s.horde.hp[n1] < s.horde.max_hp[n1] and s.horde.hp[far] == s.horde.max_hp[far])
	var p: Sim = T.quiet()
	var t := _foe(p, 0.0, -120.0)
	var others: Array = []
	for k in 5:
		others.append(_foe(p, 60.0 * (k + 1), -140.0))
	_fire(p, 1, 5, t)
	var hurt := 0
	for o in others:
		if p.horde.hp[o] < p.horde.max_hp[o]:
			hurt += 1
	T.check("reactions: Prisma breaks into three more beams (3 others within 260)", hurt == 3, str(hurt))
	var v: Sim = T.quiet()
	var vt := _foe(v, 100.0, 0.0)
	var marked := _foe(v, -150.0, 60.0)
	var plain := _foe(v, -150.0, -60.0)
	v.horde.mark_until[marked] = v.time + 5.0
	v.reactions.ignite(v, 2, 5, vt, 20.0)
	T.run(v, 30)
	T.check("reactions: Richtspruch strikes every marked enemy in view and the one that set it off",
		v.horde.hp[marked] < v.horde.max_hp[marked] and v.horde.hp[plain] == v.horde.max_hp[plain] and v.horde.hp[vt] < v.horde.max_hp[vt])
	var sp: Sim = T.quiet()
	var st := _foe(sp, 120.0, 0.0)
	var side := _foe(sp, 190.0, 0.0)
	_fire(sp, 1, 2, st)
	T.check("reactions: Splitter throws six shards", sp.reactions.fields.filter(func(f): return f["kind"] == "shard").size() == 6)
	T.run(sp, 20)
	T.check("reactions: a shard strikes an enemy in its way", sp.horde.hp[side] < sp.horde.max_hp[side])

func test_hold() -> void:
	var s: Sim = T.quiet()
	var e := _foe(s, 120.0, 0.0)
	_fire(s, 1, 4, e)
	T.check("reactions: Gletscher holds normal enemies 1.5 s and raises six ice pillars", T.near(s.horde.hit_stun[e], 1.5) and s.reactions.pillars.size() == 6)
	var w := _foe(s, 120.0 + 60.0 * cos(deg_to_rad(15.0)), -60.0 * 0.8 * sin(deg_to_rad(15.0)))
	T.run(s, 2)
	T.check("reactions: an ice pillar stands as a wall (spell_pillars_push)", U.pdist(s.horde.x[w], s.horde.y[w], s.reactions.pillars[0]["x"], s.reactions.pillars[0]["y"]) >= 20.0 + Horde.CONTACT_R - 0.01)
	T.run(s, 300)
	T.check("reactions: the pillars melt after 5 s", s.reactions.pillars.is_empty())
	var g: Sim = T.quiet()
	var ge := _foe(g, 120.0, 0.0)
	_fire(g, 2, 4, ge)
	T.check("reactions: Erdung stuns for a second", T.near(g.horde.hit_stun[ge], 1.0))

func test_pull_and_fear() -> void:
	var s: Sim = T.quiet()
	var e := _foe(s, 120.0, 0.0)
	var n := _foe(s, 240.0, 0.0)
	_fire(s, 2, 6, e)
	T.check("reactions: Leerenblitz pulls the enemies around together", s.horde.knock_vx[n] < -200.0)
	var f: Sim = T.quiet()
	var fe := _foe(f, 120.0, 0.0)
	var fn := _foe(f, 180.0, 0.0)
	f.horde.speed[fn] = 1.0
	_fire(f, 3, 6, fe)
	T.check("reactions: Spuk frightens the normal enemies near for 3 s", T.near(f.horde.fear_until[fn], f.time + 3.0) and f.reactions.goal_until > f.time)
	var x0: float = f.horde.x[fn]
	T.run(f, 60)
	T.check("reactions: a frightened enemy runs away from the howl", f.horde.x[fn] > x0 + 20.0, "%.1f" % (f.horde.x[fn] - x0))

func test_crystal() -> void:
	var s: Sim = T.quiet()
	var e := _foe(s, 160.0, 0.0)
	var walker := _foe(s, 160.0, 140.0)
	s.horde.speed[walker] = 1.0
	_fire(s, 4, 5, e)
	T.check("reactions: Bergkristall stands a little beyond the enemy, away from her", _has_field(s, "crystal") and s.reactions.fields[0]["x"] > s.hero.x + 160.0)
	var wx: float = s.horde.x[walker]
	T.run(s, 40)
	T.check("reactions: the crystal lures the normal enemies near, away from her", s.horde.x[walker] > wx + 5.0, "%.1f" % (s.horde.x[walker] - wx))
	s.take_events()
	T.run(s, 280)
	T.check("reactions: the crystal shatters in light at the end", T.events(s, "rx_shatter").size() == 1)

func test_grave() -> void:
	var s: Sim = T.quiet()
	var e := _foe(s, 120.0, 0.0, 1000.0)
	var weak := _foe(s, 160.0, 0.0, 1000.0)
	s.horde.hp[weak] = 200.0
	var strong := _foe(s, 160.0, 40.0, 1000.0)
	_fire(s, 4, 6, e)
	T.check("reactions: Erdgrab swallows the badly hurt (below 30 %), the others only take damage",
		s.horde.hp[weak] <= 0.0 and s.horde.hp[strong] > 0.0 and s.horde.hp[strong] < 1000.0)

func test_darkness_and_wings() -> void:
	var s: Sim = T.quiet()
	var e := _foe(s, 60.0, 0.0)
	_fire(s, 5, 6, e)
	T.run(s, 1)
	T.check("reactions: in a Finsternis the enemies take a fifth more", s.horde.hex_until[e] > s.time)
	T.check("reactions: in a Finsternis she takes a quarter less", T.near(s.reactions.taken(s), 0.75) and T.near(s.abilities.taken_factor(s), 0.75))
	T.run(s, 250)
	T.check("reactions: after 4 s the darkness is gone", T.near(s.reactions.taken(s), 1.0))
	var w: Sim = T.quiet()
	var we := _foe(w, 0.0, 150.0)
	var other := _foe(w, 0.0, -150.0)
	_fire(w, 3, 5, we)
	T.check("reactions: Lichtschwingen make her a quarter faster for 4 s", T.near(w.reactions.move_factor(w), 1.25))
	var x0: float = w.hero.x
	T.run(w, 30, {"mx": 1.0, "my": 0.0})
	T.check("reactions: she walks faster under the wings", T.near(w.hero.x - x0, Hero.MOVE_SPEED * 1.25 * 30.0, 0.5), "%.2f" % (w.hero.x - x0))
	w.horde.damage(w, other, 5.0, 0, 0.0, true)
	T.check("reactions: under the wings her blade marks: 15 % more damage", w.horde.mark_until[other] > w.time + 3.0 and w.reactions.pending.is_empty())

func test_sunfire() -> void:
	var s: Sim = T.quiet()
	var e := _foe(s, 120.0, 0.0)
	s.hero.hp = s.hero.max_hp * 0.5
	var h0: float = s.hero.hp
	_fire(s, 0, 5, e)
	T.run(s, 20)
	T.check("reactions: Sonnenfeuer sends its heal to her as a spark (0.45 s)", s.hero.hp == h0 and s.reactions.sparks.size() == 1)
	T.run(s, 20)
	var dmg := maxf(4.0, float(U.gm_round(20.0 * 2.0 + s.hero.power * 2.0)))
	T.check("reactions: the heal stays at 15 % of the reaction before its strength", T.near(s.hero.hp - h0, maxf(1.0, dmg * 0.15), 0.01), "%.2f" % (s.hero.hp - h0))

func test_souls() -> void:
	var s: Sim = T.quiet()
	var e := _foe(s, 120.0, 0.0)
	var nid: int = s.horde.ids[_foe(s, 160.0, 0.0)]
	_fire(s, 0, 6, e)
	T.check("reactions: Seelenbrand sets a soul flame on the enemy", s.horde.soul[e] & 1 != 0 and s.horde.burn_time[e] >= 180.0)
	s.horde.hp[e] = 0.0
	T.run(s, 40)
	var n := s.horde.index_of(nid)
	T.check("reactions: at its death the black flame jumps to a neighbour", n >= 0 and s.horde.soul[n] & 1 != 0 and s.horde.burn_time[n] > 0.0)
	var f: Sim = T.quiet()
	var fe := _foe(f, 120.0, 0.0)
	var fid: int = f.horde.ids[_foe(f, 200.0, 0.0)]
	_fire(f, 1, 6, fe)
	T.check("reactions: Seelenfrost marks the enemy and holds it 1.5 s", f.horde.soul[fe] & 2 != 0 and T.near(f.horde.hit_stun[fe], 1.5))
	f.horde.hp[fe] = 0.0
	T.run(f, 2)
	T.check("reactions: at its death a knight of ice rises and fights for her", _has_field(f, "ally"))
	var hp0: float = f.horde.hp[f.horde.index_of(fid)]
	T.run(f, 120)
	var j := f.horde.index_of(fid)
	T.check("reactions: the knight strikes the enemies", j >= 0 and f.horde.hp[j] < hp0, "%.0f" % (hp0 - f.horde.hp[j]))

func test_cloud_and_twister() -> void:
	var s: Sim = T.quiet()
	var e := _foe(s, 120.0, 0.0)
	_fire(s, 2, 3, e)
	var hp0: float = s.horde.hp[e]
	s.take_events()
	T.run(s, 60)
	T.check("reactions: the Gewitterwolke follows her and throws bolts", _has_field(s, "cloud") and T.events(s, "rx_bolt").size() >= 1 and s.horde.hp[e] < hp0)
	var t: Sim = T.quiet()
	var te := _foe(t, 120.0, 0.0)
	var throw := _foe(t, 150.0, 0.0)
	_fire(t, 3, 4, te)
	var x0: float = t.horde.x[throw]
	var y0: float = t.horde.y[throw]
	t.take_events()
	T.run(t, 90)
	T.check("reactions: the Sandhose hurls a normal enemy out into its neighbours", T.events(t, "rx_land").size() >= 1
		and U.pdist(t.horde.x[throw], t.horde.y[throw], x0, y0) > 20.0)

## In a run: Feuerball and Frostnova among a crowd do not react with each other; with an orb of ice the Feuerball does.
func test_in_play() -> void:
	var seen: Array = []
	for el2 in [-1, 1]:
		var s: Sim = T.quiet()
		s.abilities.enabled = true
		s.abilities.give(s, 101, 3)
		s.abilities.give(s, 104, 3)
		s.abilities.active[0].el2 = el2
		for k in 12:
			_foe(s, 60.0 + 20.0 * (k % 4), -40.0 + 30.0 * int(k / 4.0))
		T.run(s, 600)
		seen.append(s.reactions.seen.duplicate())
	T.check("reactions: Feuerball and Frostnova among enemies: Dampf, with ice in the Feuerball more of it", seen[0].keys() == ["0_1"] and seen[1].keys() == ["0_1"] and seen[1]["0_1"] > seen[0]["0_1"], str(seen))

## A heap: everyone reacts, but each takes the damage of one reaction only (user 25.12.2026).
func test_no_pile() -> void:
	for pair in [[0, 1, 200], [0, 2, 60]]:                # a cloud that goes on hurting, a burst
		var lost := {}
		var worst := 0.0
		var went := 0
		var both := _two(pair[0], pair[1])
		for n in [1, 8]:
			var s: Sim = T.quiet()
			var foes: Array = []
			for i in n:
				foes.append(_foe(s, 200.0 + 6.0 * i, 0.0))
			for i in foes:
				s.reactions.hit(s, i, both, 20.0)
			for step in pair[2]:
				s.step({})
				for i in s.horde.count:                 # nothing but the reactions may hurt them
					s.horde.burn_time[i] = 0.0
			went = s.reactions.seen.get(Reactions.key(pair[0], pair[1]), 0)
			for i in foes:
				worst = maxf(worst, 100000.0 - s.horde.hp[i])
				lost[n] = minf(lost.get(n, INF), 100000.0 - s.horde.hp[i])
		var name: String = Reactions.pair(pair[0], pair[1])["name"]
		T.check("reactions: %s in a heap of eight: all eight react" % name, went == 8, str(went))
		T.check("reactions: %s in a heap of eight: each takes one of them, as if it stood alone" % name, lost[1] > 0.0 and lost[8] >= lost[1] and worst <= lost[1] * 1.15,
			"alone %.0f, in the heap %.0f to %.0f" % [lost[1], lost[8], worst])
	# its own newer reaction takes over from the one of a neighbour, an older one does not
	var q: Sim = T.quiet()
	var a := _foe(q, 200.0, 0.0)
	var b := _foe(q, 220.0, 0.0)
	_fire(q, 0, 2, a)
	var one := 100000.0 - q.horde.hp[b]
	_fire(q, 0, 2, a)
	T.check("reactions: a second one of the neighbour does nothing more to it", one > 0.0 and T.near(100000.0 - q.horde.hp[b], one), "%.0f" % (100000.0 - q.horde.hp[b]))
	_fire(q, 0, 2, b)
	T.check("reactions: its own strikes it at once", T.near(100000.0 - q.horde.hp[b], one * 2.0), "%.0f" % (100000.0 - q.horde.hp[b]))
	T.run(q, 95)
	_fire(q, 0, 2, a)
	T.check("reactions: after 1.5 s the one of a neighbour strikes it again", 100000.0 - q.horde.hp[b] >= one * 3.0 - 0.5, "%.0f" % (100000.0 - q.horde.hp[b]))

## Abilities never fuse (user 25.12.2026): on rank 9 each stays what it is, on its own place and with its own cast.
func test_never_fuse() -> void:
	var s: Sim = T.quiet()
	for id in [101, 104, 103]:                # fire, ice, lightning: every two of them react
		s.abilities.give(s, id, 9)
	var types := {}
	for n in 60:
		for c in s.abilities.offers(20 + n):
			types[c.get("type", "")] = true
	T.check("reactions: three abilities on rank 9 whose elements react are never offered as one", s.reactions.offers(s.abilities).all(func(o): return o["type"] == "duo")
		and not types.keys().any(func(k): return String(k).begins_with("fus")), str(types.keys()))
	T.check("reactions: they stay on their three places with their own names", s.abilities.active.map(func(f): return [f.id, f.rank]) == [[101, 9], [104, 9], [103, 9]])
	s.abilities.enabled = true
	_foe(s, 60.0, 0.0, 1.0e6)
	T.run(s, 900)
	T.check("reactions: each goes on being cast, and they react with each other", s.abilities.active.all(func(f): return f.casts > 0) and not s.reactions.seen.is_empty(),
		"%s %s" % [str(s.abilities.active.map(func(f): return f.casts)), str(s.reactions.seen)])
