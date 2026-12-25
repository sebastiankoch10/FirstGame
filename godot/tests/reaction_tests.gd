extends RefCounted
## Tests of the reactions and fusions (K81 package 2): scripts/reactions (rx_mark, rx_spend, rx_ignite, rx_react,
## rx_fire, rx_on_death, rx_field_step, rx_offers, rx_take, rx_fused_hit, rx_move_factor, rx_damage_taken,
## rx_enemy_goal) and the fusions of scripts/form_choices (fmc_fusion_offers, fmc_fusion_take, fmc_fus_on,
## fmc_fus_factor, fmc_fus_after). Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_data()
	test_no_pile()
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
	test_fusion_offer()
	test_fusion_take()
	test_fusion_joint()
	test_fusion_names()
	test_fusion_ranks()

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
	T.check("reactions: every pair has three choice rows for its fusion (fmc_fusion_defs)", D["fusion"].size() == 21 and D["fusion"]["0_5"]["pattern"] == "strike"
		and D["fusion"]["0_1"]["rows"][0][0] == "x_big")
	T.check("reactions: the times of GameMaker (RX_SPELL_GAP 1.5, RX_SPELL_QUEUE 40, RX_HOLD_IO .32)",
		T.near(Reactions.time_of("spell_gap"), 1.5) and int(Reactions.time_of("spell_queue")) == 40 and T.near(Reactions.time_of("hold_io"), 0.32))

## Only an ability with two orbs of different elements reacts, and with itself alone (user 25.12.2026).
func test_two_orbs() -> void:
	var s: Sim = T.quiet()
	var e := _foe(s, 200.0, 0.0)
	var ice := _form(1)
	var fire := _form(0)
	T.check("reactions: the Fassungen of the tests carry their element", ice.el == 1 and fire.el == 0)
	s.horde.burn_time[e] = 50.0
	s.take_events()
	for k in 3:
		for f in [ice, fire, _form(2), _form(6)]:
			f.hit(s, e, 10.0, 0.0)
	T.check("reactions: ice on a burning enemy, then fire, lightning, darkness: nothing reacts and it goes on burning",
		s.reactions.pending.is_empty() and T.events(s, "rx_ignite").is_empty() and s.horde.burn_time[e] >= 50.0)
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
	T.check("reactions: Feuerball and Frostnova among enemies do not react; with ice in the Feuerball Dampf comes", seen[0].is_empty() and seen[1].keys() == ["0_1"], str(seen))

## Every other place taken and on rank 9: only then the ranks of a fusion are offered.
func _fill(s: Sim) -> void:
	_nine(s, [103, 118].slice(0, AbilityData.slots(true) - s.abilities.active.size()) + [301, 302, 304])

func _nine(s: Sim, ids: Array) -> void:
	for id in ids:
		s.abilities.give(s, id, 9)

func test_fusion_offer() -> void:
	var s: Sim = T.quiet()
	_nine(s, [101, 104])
	var o: Array = s.reactions.offers(s.abilities)
	T.check("fusion: two actives on rank 9 of elements that react are offered as one fusion (rx_offers)", o.size() == 1 and o[0]["key"] == "0_1")
	var a: Sim = T.quiet()
	a.abilities.give(a, 101, 9)
	a.abilities.give(a, 104, 8)
	T.check("fusion: below rank 9 there is none", a.reactions.offers(a.abilities).is_empty())
	var ofs: Array = s.abilities.offers(20)
	var has := false
	for x in ofs:
		if x.get("type", "") == "fusion":
			has = true
	T.check("fusion: a possible fusion always takes a card of the level-up", has)
	var c := s.abilities.card(s, o[0])
	T.check("fusion: its card is named after its two abilities and says what it brings (user 22.12.2026)", c["title"] == "Frostnova + Feuerball" and c["new"] and c.has("form2")
		and String(c["text"]).contains("erst Frostnova um dich, am ersten Treffer dann Feuerball") and c["rows"][0][0] == "Dauer des Auto-Hits" and String(c["text"]).contains("Der zweite Platz wird frei") and String(c["text"]).contains("alle 1,5 s"), str(c["text"]))
	T.check("fusion: its reaction stands only in the small line", c["reaction"] == {"name": "Dampf", "text": "Wolke, bremst und schadet."} and not String(c["text"]).contains("Dampf"))

func test_fusion_take() -> void:
	var s: Sim = T.quiet()
	_nine(s, [101, 104])
	var c := s.abilities.card(s, s.reactions.offers(s.abilities)[0])
	s.progress.choice = [c]
	s.progress.choose(s, 0)
	var keep := s.abilities.find(101)
	T.check("fusion: taking it frees the place of the second (rx_take)", s.abilities.active.size() == 1 and s.reactions.fused.size() == 1 and keep.fused == 104 and keep.frank == 1)
	T.check("fusion: the form of the partner is never offered again", s.abilities.of_form(AbilityData.form_key(104)) != null)
	var e := _foe(s, 40.0, 0.0)
	keep.hit(s, e, 10.0, 0.0)
	T.check("fusion: a hit of the fusion sets its pair off at once, at half the damage (rx_fused_hit)", s.reactions.pending.size() == 1 and s.reactions.pending[0]["fusion"]
		and T.near(s.reactions.pending[0]["base"], s.horde.last_actual * 0.5))
	keep.hit(s, e, 10.0, 0.0)
	T.check("fusion: on one enemy at most every 1.5 s", s.reactions.pending.size() == 1)

## The two abilities of a fusion cast as one (user 22.12.2026): one cooldown, the second where the first struck.
func test_fusion_joint() -> void:
	var s: Sim = T.quiet()
	_nine(s, [650, 602])
	var both: Array = [s.abilities.find(650), s.abilities.find(602)]
	s.reactions.take(s, {"fa": 650, "fb": 602})
	s.heavy.enabled = false     # on their own clocks; how a hit throws a fusion: packs_tests
	var keep: Form = both[0]
	var p: Form = both[1]
	var ca := float(keep.values(s)["cooldown"])
	var cb := float(p.values(s)["cooldown"])
	T.check("joint: the common cooldown is the middle of both", T.near(s.reactions.joint_cooldown(s, keep, p), (ca + cb) * 0.5) and ca > cb)
	T.check("joint: what flies goes before what falls, whoever holds the place", Reactions.order(650, 602) == [602, 650] and Reactions.name_of(keep) == "Donnerkeil + Feuerstern")
	var e := _foe(s, 200.0, 0.0)
	var far := _foe(s, -260.0, 0.0)
	s.abilities.enabled = true
	keep.cooldown = 0.0
	s.take_events()
	var hx: float = s.hero.x
	T.run(s, 1)
	var one := keep.cooldown > 0.0 and keep.casts == 1 and p.casts == 0
	var first_hit: bool = s.horde.hp[e] < s.horde.max_hp[e] or s.horde.hp[far] < s.horde.max_hp[far]
	T.run(s, 30)
	var star: Array = keep.things.filter(func(t): return t.has("at"))
	T.check("joint: one cast of the fusion sets both off, the second at the enemy the first struck", one and star.size() > 0 and absf(absf(star[0]["at"].x - hx) - 230.0) < 45.0 and s.hero.x == hx,
		"%s %s %d %s" % [one, first_hit, star.size(), str(star[0]["at"] - Vector2(hx, s.hero.y)) if star.size() > 0 else ""])
	T.run(s, int((ca + cb) * 0.5) * 3)
	T.check("joint: neither casts on a clock of its own", p.casts == 0 and keep.casts >= 3 and keep.casts <= 5, "%d %d" % [keep.casts, p.casts])
	# what works round her comes first, stays with her, and the other follows at its first hit
	s = T.quiet()
	_nine(s, [603, 652])
	s.reactions.take(s, {"fa": 603, "fb": 652})
	T.check("joint: the Sturmwolke goes before the Rammwind", Reactions.name_of(s.abilities.find(603)) == "Sturmwolke + Rammwind" and s.reactions.fusion_text(s, "2_3", 603, 652).contains("erst Sturmwolke um dich, am ersten Treffer dann Rammwind"))
	var cf := _foe(s, 90.0, 0.0)
	var cp := Vector2(s.horde.x[cf], s.horde.y[cf])      # it is rammed away at once
	s.abilities.enabled = true
	s.abilities.find(603).cooldown = 0.0
	s.take_events()
	var ram := Vector2.INF
	for t in 60:
		s.step({})
		for ev in s.take_events():
			if ev["t"] == "ab_cast" and ev["id"] == 603 and ram == Vector2.INF:
				ram = Vector2(ev["x"], ev["y"])
	T.check("joint: the other is cast at the enemy it struck", ram.distance_to(cp) < 20.0, str(ram - Vector2(s.hero.x, s.hero.y)))
	var cloud: Array = s.reactions.partner(s.abilities.find(603)).things.filter(func(t): return t.has("R"))
	s.hero.x -= 40.0
	T.run(s, 5)
	T.check("joint: the cloud goes on hanging over her", cloud.size() > 0 and T.near(cloud[0]["x"], s.hero.x), str(cloud.size()))
	# two round her: both at once
	s = T.quiet()
	s.heavy.enabled = false     # her blade rests: they cast on their own clocks
	_nine(s, [104, 672])
	s.reactions.take(s, {"fa": 104, "fb": 672})
	_foe(s, 80.0, 0.0)
	s.abilities.enabled = true
	s.abilities.find(104).cooldown = 0.0
	s.take_events()
	T.run(s, 1)
	var both_now: Array = s.take_events().filter(func(ev): return ev.get("id", 0) in [104, 672] and ev["t"] in ["ab_cast", "ab_nova"])
	T.check("joint: two that work round her start in the same moment, at her", both_now.size() >= 2 and both_now.all(func(ev): return absf(ev["x"] - s.hero.x) < 1.0)
		and s.reactions.fusion_text(s, "1_2", 104, 672).contains("Frostnova und Dynamo gleichzeitig um dich"), str(both_now.size()))
	# nobody round her: the other one comes from her after a moment
	s = T.quiet()
	s.heavy.enabled = false
	_nine(s, [104, 101])
	s.reactions.take(s, {"fa": 104, "fb": 101})
	var dist := _foe(s, 480.0, 0.0)
	s.abilities.enabled = true
	s.abilities.find(104).cooldown = 0.0
	s.take_events()
	T.run(s, 60)
	var early: int = T.events(s, "ab_cast").size()
	T.run(s, 30)
	var late: Array = T.events(s, "ab_cast")
	T.check("joint: nobody near the Frostnova: after 1.3 s the Feuerball flies from her alone", early == 0 and late.size() == 1 and late[0]["id"] == 101 and absf(late[0]["x"] - s.hero.x) < 30.0 and s.horde.hp[dist] > 0.0, "%d %d" % [early, late.size()])
	var stay: Array = []
	for k in AbilityData.data()["catalog"]:
		var q := int(k)
		if AbilityData.is_active(q) and Reactions.around(q):
			for w in [101, 630, 623, 680, 651, 660, 691]:
				if Reactions.order(w, q)[0] != q or Reactions.order(q, w)[0] != q:
					stay.append(q)
	T.check("joint: every ability round her is the first of its fusion", stay.is_empty() and Reactions.around(405) and Reactions.around(646) and Reactions.around(119) and not Reactions.around(101) and not Reactions.around(691), str(stay))
	# a hit that never comes: the second is cast from the hero
	s = T.quiet()
	s.heavy.enabled = false     # her blade rests: they cast on their own clocks
	_nine(s, [101, 104])
	s.reactions.take(s, {"fa": 101, "fb": 104})
	_foe(s, 60.0, 0.0)
	s.abilities.enabled = true
	keep = s.abilities.find(101)
	keep.cooldown = 0.0
	T.run(s, 1)
	s.reactions.joint[0]["a"] = Form.new()
	T.run(s, 200)
	T.check("joint: without a hit of the first the second comes after 1.3 seconds at the latest", s.reactions.joint.filter(func(j): return j["t"] > 1.5).is_empty())
	# the faster one makes up for the casts the common cooldown takes from it
	var quick := Form.new()
	var got: Array = []
	for t in 6:
		got.append(Reactions.joint_times(quick, 90.0, 135.0))
	var slow_one := Form.new()
	T.check("joint: the faster one comes as often as alone, the slower one once a cast", got == [1, 2, 1, 2, 1, 2] and Reactions.joint_times(slow_one, 360.0, 225.0) == 1 and slow_one.joint_bank == 0.0
		and Reactions.joint_times(Form.new(), 90.0, 225.0) == 2, str(got))
	# every pair of forms works: the second always comes
	var by := {}
	for k in AbilityData.data()["catalog"]:
		if AbilityData.is_active(int(k)) and AbilityData.element_of(int(k)) >= 0:
			var fk := AbilityData.form_key(int(k))
			if not by.has(fk):
				by[fk] = []
			by[fk].append(int(k))
	var silent: Array = []
	var struck := 0
	var n := 0
	for i in Reactions.ORDER.size():
		for j in range(i + 1, Reactions.ORDER.size()):
			var a: int = by[Reactions.ORDER[i]][n % 7]
			var b: int = by[Reactions.ORDER[j]][(n * 3 + 1) % 7]
			if AbilityData.element_of(a) == AbilityData.element_of(b):
				b = by[Reactions.ORDER[j]][(n * 3 + 2) % 7]
			n += 1
			var q: Sim = T.quiet()
			_nine(q, [a, b])
			q.reactions.take(q, {"fa": a, "fb": b})
			for k in 5:
				_foe(q, 90.0 + 12.0 * k, 20.0 * (k - 2))
			q.abilities.enabled = true
			var came := false
			for t in 600:
				q.step({})
				for ev in q.take_events():
					if ev.get("id", 0) == b and String(ev["t"]).begins_with("ab_"):
						came = true
			if not came:
				silent.append("%s+%s" % [AbilityData.title(a), AbilityData.title(b)])
			elif q.stats.by.get(b, {"damage": 0.0})["damage"] > 0.0:
				struck += 1
	# the Erdgrab may eat the five and the Mitreisser carry them off before the second lands
	T.check("joint: in all %d pairs of forms the second follows, and strikes" % n, n == 45 and silent.is_empty() and struck >= 42, "%d %s" % [struck, str(silent)])

## One name everywhere, and even the longest names stay in the card.
func test_fusion_names() -> void:
	var s: Sim = T.quiet()
	_nine(s, [101, 104])
	s.take_events()
	s.reactions.take(s, s.reactions.offers(s.abilities)[0])
	var want := "Frostnova + Feuerball"
	var e: Array = T.events(s, "rx_fusion")
	T.check("fusion: the message of the HUD names both abilities", e.size() == 1 and e[0]["title"] == want and e[0]["rank"] == 1, str(e))
	T.check("fusion: no ranks while a place is free (user 22.12.2026)", s.reactions.rank_offers(s.abilities).is_empty())
	_fill(s)
	s.abilities.passive[0].rank = 8
	T.check("fusion: nor while another ability is below rank 9", s.abilities.passive.size() == 3 and s.reactions.rank_offers(s.abilities).is_empty())
	s.abilities.passive[0].rank = 9
	var c := s.abilities.card(s, s.reactions.rank_offers(s.abilities)[0])
	T.check("fusion: a rank card says that only the reaction grows, by 8 % a rank", c["title"] == want and c["reaction"]["name"] == "Dampf" and c["rows"] == [["Schaden der Reaktion", "+0 %", "+8 %"]]
		and String(c["text"]).begins_with("Dieser Rang macht nur die Reaktion staerker."), str(c))
	s.take_events()
	s.reactions.rank_up(s, c)
	e = T.events(s, "rx_fusion")
	T.check("fusion: the message of a rank too", e.size() == 1 and e[0]["title"] == want and e[0]["rank"] == 2, str(e))
	var c3 := s.abilities.card(s, s.reactions.rank_offers(s.abilities)[0])
	var v: Array = s.reactions.variant_cards(s, c3)
	T.check("fusion: the two cards of a choice rank belong to both abilities", v[0]["owner"] == want and v[1]["owner"] == want and v[0]["rows"] == [] and v[0]["reaction"]["name"] == "Dampf")
	v[1]["type"] = "fusionrank"
	s.reactions.rank_up(s, v[1])
	T.check("fusion: with Verdichtung the shown damage counts its 40 % (as fus_factor)", s.reactions.fusion_rows(s, "0_1", 3, 4) == [["Schaden der Reaktion", "+62 %", "+74 %"]]
		and T.near(s.reactions.fus_factor(s, "0_1"), 1.624), str(s.reactions.fusion_rows(s, "0_1", 3, 4)))
	T.check("fusion: the choices taken are listed", s.reactions.fusion_picks(s, "0_1", 3) == ["Rang 3: Verdichtung"])
	s.reactions.entry(s, "0_1").frank = 6
	s.abilities.picks["x0_1"][6] = "b"
	T.check("fusion: with Takt the text names 0,9 s", s.reactions.fusion_text(s, "0_1", 101, 104).contains("alle 0,9 s"), s.reactions.fusion_text(s, "0_1", 101, 104))
	var ids: Array = AbilityData.data()["catalog"].keys().filter(func(k): return AbilityData.is_active(int(k))).map(func(k): return int(k))
	var bad: Array = []
	for a in ids:
		for b in ids:
			if AbilityData.form_of(a) == AbilityData.form_of(b) or Reactions.pair(AbilityData.element_of(a), AbilityData.element_of(b)).is_empty():
				continue
			var name := Reactions.fusion_name(a, b)
			var L: Array = Screens.title_lines(name)
			for l in L:
				if Ui.text_w(Ui.serif_b(), l[0], l[1]) > Screens.CARD_W - 40.0:
					bad.append(name)
			if " ".join(L.map(func(l): return l[0])) != name or Screens.chips_w(["Wahl A", name], 11) > Screens.CARD_W - 16.0:
				bad.append(name + "!")
	T.check("fusion: the names of all %d active abilities in pairs fit the title and the chips of a card" % ids.size(), ids.size() == 80 and bad.is_empty(), "%d, %s" % [bad.size(), str(bad.slice(0, 4))])
	# text, reaction and value of every card end above the button (62 from its foot), those with a hint above that
	var low: Array = []
	for k in Reactions._data()["fusion"]:
		for r in [3, 6, 9]:
			for card in s.reactions.variant_cards(s, {"key": k, "rank": r, "title": want, "rows": [], "reaction": Reactions._data()["pairs"][k]}):
				if Screens.reaction_y(card) + 34.0 + 9.0 > Screens.CARD_H - 96.0 - 9.0:
					low.append([k, r, card["title"]])
	c["text"] = "\n".join(["Dieser Rang macht nur die Reaktion staerker. Die beiden Zauber bleiben, wie sie sind.", "Rang 3: X", "Rang 6: X"])
	T.check("fusion: the reaction line of every choice card stays above its last line", low.is_empty() and Screens.reaction_y(c) + 34.0 + 26.0 + 9.0 <= Screens.CARD_H - 96.0 - 8.0, "%s %f" % [str(low.slice(0, 4)), Screens.reaction_y(c)])

func test_fusion_ranks() -> void:
	var s: Sim = T.quiet()
	_nine(s, [101, 104])
	s.reactions.take(s, s.reactions.offers(s.abilities)[0])
	_fill(s)
	var r: Array = s.reactions.rank_offers(s.abilities)
	T.check("fusion: the next rank of a fusion is offered as an upgrade", r.size() == 1 and r[0]["level"] == 1)
	var c := s.abilities.card(s, r[0])
	s.reactions.rank_up(s, c)
	var c3 := s.abilities.card(s, s.reactions.rank_offers(s.abilities)[0])
	T.check("fusion: rank 3 is a choice rank", c3["rank"] == 3 and c3.get("variants", false))
	var v: Array = s.reactions.variant_cards(s, c3)
	T.check("fusion: its two changes come from the pattern of the pair (field: Ausbreitung, Verdichtung)", v.size() == 2 and v[0]["title"] == "Ausbreitung" and v[1]["title"] == "Verdichtung")
	s.progress.choice = [c3]
	s.progress.choose(s, 0)
	s.progress.choose(s, 1)
	T.check("fusion: the picked change is in force (fmc_fus_on)", s.reactions.fusion_rank(s, "0_1") == 3 and s.reactions.fus_on(s, "0_1", "x_dmg") and not s.reactions.fus_on(s, "0_1", "x_big"))
	T.check("fusion: every rank adds 8 %, Verdichtung 40 % (fmc_fus_factor)", T.near(s.reactions.fus_factor(s, "0_1"), (1.0 + 0.08 * 2.0) * 1.4))
	s.abilities.picks["x0_1"][3] = "a"
	T.check("fusion: Ausbreitung makes the reaction 35 % larger", T.near(s.reactions.fus_size(s, "0_1"), 1.35))
	var e := _foe(s, 120.0, 0.0)
	_fire(s, 0, 1, e)
	T.check("fusion: the steam of the fusion is larger", T.near(s.reactions.fields[0]["r"], 70.0 * 1.35))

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
