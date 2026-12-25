extends RefCounted
## Tests of the talent net (K80, package 4 of K81, scripts/sim/talents.gd): the net and its starts, learning next to
## what she has, whole ways, giving back, the class tree with its order and the net points it asks for, plans, presets,
## keeping it; what the values do in a run (life, armour, damage, crit, Hinrichtung, heals, cooldowns, the notables and
## keystones) and the charges of the Arkanistin (Arkane Welle, Sternenstrahl). Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_net()
	test_learn()
	test_stages()
	test_plan()
	test_preset_keep()
	test_texts()
	test_values()
	test_damage()
	test_heals()
	test_mage_charges()

## A quiet run with the class and these free talent points.
func _sim(points: int = 0, klass: String = "samurai") -> Sim:
	var s: Sim = T.quiet()
	s.set_class(klass)
	s.account.bonus = points
	s.horde.look(s.hero.x, s.hero.y)
	return s

func test_net() -> void:
	var D := Talents.data()
	var kinds := {}
	for n in D["nodes"]:
		kinds[n["kind"]] = int(kinds.get(n["kind"], 0)) + 1
	T.check("talents: one net for all classes, two starts, small, notable and keystone nodes", D["nodes"].size() > 200 and int(kinds.get("start", 0)) == 2
		and int(kinds.get("notable", 0)) >= 12 and int(kinds.get("keystone", 0)) >= 4, str(kinds))
	var ok := true
	for k in D["starts"]:
		var start: String = D["starts"][k]
		var seen := {start: true}
		var todo: Array = [start]
		while not todo.is_empty():
			for m in Talents.neighbours(todo.pop_back()):
				if not seen.has(m):
					seen[m] = true
					todo.append(m)
		ok = ok and seen.size() == D["nodes"].size()
	T.check("talents: every node can be reached from every start", ok)
	var down := true
	for n in D["nodes"]:
		if n["kind"] == "keystone" and String(n.get("downside", "")) == "":
			down = false
	T.check("talents: every keystone has a drawback", down)
	var s := _sim()
	T.check("talents: each class starts at its own point", s.talents.start_id() == "start_samurai" and s.talents.is_learned("start_samurai")
		and _sim(0, "mage").talents.start_id() == "start_mage")

func test_learn() -> void:
	var s := _sim()
	var Tl := s.talents
	T.check("talents: a fresh account has no talent point", Tl.points_free(s) == 0 and not Tl.learn(s, "k_edge_1") and Tl.note == "Kein freier Talentpunkt")
	s.account.bonus = 1
	T.check("talents: only a node next to the start or a learned one", not Tl.learn(s, "g_heart_1") and Tl.note.begins_with("Nicht verbunden"))
	s.take_events()
	T.check("talents: a point buys a node next to the start", Tl.learn(s, "k_edge_1") and Tl.spent() == 1 and Tl.points_free(s) == 0
		and T.events(s, "talent_learn").size() == 1)
	var way := Tl.path_to("g_exec")
	s.account.bonus = 1 + way.size() - 1
	T.check("talents: a far node costs its whole way, and nothing is bought when the points do not reach",
		way.size() >= 3 and way[way.size() - 1] == "g_exec" and not Tl.learn_path(s, "g_exec") and Tl.spent() == 1, "way %d" % way.size())
	s.account.bonus = 1 + way.size()
	T.check("talents: with the points the whole way is learned at once", Tl.learn_path(s, "g_exec") and Tl.spent() == 1 + way.size() and Tl.is_learned("g_exec"))
	T.check("talents: a node others hang on cannot be given back", not Tl.unlearn(s, way[0]) and Tl.note == "Andere Knoten haengen daran")
	T.check("talents: the end of a way can", Tl.unlearn(s, "g_exec") and not Tl.is_learned("g_exec") and Tl.points_free(s) == 1)
	T.check("talents: the execute value follows the learned node", T.near(Tl.stat("execute_pct"), 0.0))

func test_stages() -> void:
	var s := _sim(20)
	var Tl := s.talents
	T.check("talents: the hits of her weapon come from no stage, only two stages of +50 % are left", Tl.stages().size() == 2 and Tl.rows().size() == 4 and s.packs.got == 1
		and Tl.stages().all(func(st): return Tl.stage_of(st["id"]) >= 0) and Tl.stage_of("k_core") == -1, str(Tl.groups()))
	T.check("talents: Schwertkreise asks for 7 points in the net", not Tl.learn_stage(s, 0) and Tl.note.begins_with("Braucht 7"))
	T.check("talents: the stages come only in their order", not Tl.learn_stage(s, 1) and Tl.note.begins_with("Zuerst"))
	var way: Array = []
	for id in ["k_edge_1", "k_rhythm_1"]:
		Tl.learn(s, id)
	while Tl.spent_net() < 7:
		Tl._bot_node(s)
	Tl.rebuild(s)
	T.check("talents: with them it is learned and makes the circles half as strong again", Tl.learn_stage(s, 0) and T.near(Tl.stat("ring_more"), 0.5) and T.near(Tl.stat("cut_more"), 0.0))
	T.check("talents: a stage costs a point too", Tl.spent() == 8 and Tl.points_free(s) == 12)
	for id in Tl.learned.keys():
		if Tl.unlearn(s, id):
			way.append(id)
	T.check("talents: the net points a learned stage asks for stay", way.is_empty() and Tl.spent_net() == 7, str(way))
	Tl.bot_invest(s)
	T.check("talents: the bots spend everything, the stages first", Tl.points_free(s) == 0 and Tl.tree == Tl.stages().size(), "free %d tree %d" % [Tl.points_free(s), Tl.tree])
	T.check("talents: only the last stage can be given back", not Tl.unlearn_stage(s, 0) and Tl.unlearn_stage(s, Tl.tree - 1) and Tl.tree == Tl.stages().size() - 1)
	var m := _sim(0, "mage")
	T.check("talents: the Arkanistin has the wave and the beam", m.talents.stages().map(func(st): return st["id"]) == ["m_form2", "m_form3"] and m.talents.groups() == ["m_core", "m_flow", "m_form2", "m_form3"])

func test_plan() -> void:
	var s := _sim()
	var Tl := s.talents
	Tl.toggle_plan("g_exec")
	var n := Tl.plan.size()
	T.check("talents: planning a node plans its whole way and buys nothing", n >= 3 and Tl.plan[n - 1] == "g_exec" and Tl.spent() == 0)
	s.account.bonus = 2
	T.check("talents: Plan lernen buys the plan as far as the points reach", Tl.learn_plan(s) == 2 and Tl.spent() == 2 and Tl.plan.size() == n - 2)
	Tl.toggle_plan(Tl.plan[0])
	T.check("talents: taking a node out of the plan takes what hangs on it", Tl.plan.is_empty())

func test_preset_keep() -> void:
	var s := _sim()
	s.talents.preset(s, 1)
	T.check("talents: the preset of act 1 spends 25 points, the stages first", s.talents.spent() == 25 and s.talents.tree == s.talents.stages().size(), "spent %d" % s.talents.spent())
	var snap := s.talents.snapshot()
	var s2 := _sim(25)
	s2.talents.load_from(snap, s2)
	T.check("talents: what is written comes back", s2.talents.spent() == 25 and s2.talents.tree == s.talents.tree and not s2.talents.refunded)
	var s3 := _sim(5)
	s3.talents.load_from(snap, s3)
	T.check("talents: more than the account's points: everything back", s3.talents.spent() == 0 and s3.talents.refunded)
	var old := snap.duplicate()
	old["version"] = -7
	var s4 := _sim(25)
	s4.talents.load_from(old, s4)
	T.check("talents: a net of another version gives every point back once", s4.talents.spent() == 0 and s4.talents.refunded)
	# a save of the tree that still had the hits: its stages are free points again, the net stays (user 25.12.2026)
	var hits := snap.duplicate()
	hits.erase("tree_version")
	hits["tree"] = 7
	var s6 := _sim(25)
	s6.talents.load_from(hits, s6)
	T.check("talents: the stages of the older tree come back as free points, the net stays", s6.talents.tree == 0 and s6.talents.spent_net() == s.talents.spent_net()
		and s6.talents.points_free(s6) == 25 - s.talents.spent_net() and s6.talents.stages_back and not s6.talents.refunded)
	var cut := snap.duplicate()
	cut["nodes"] = ["g_exec", "k_edge_1"]
	cut["tree"] = 2
	var s5 := _sim(25)
	s5.talents.load_from(cut, s5)
	T.check("talents: nodes cut off from the start and stages without their net points fall away", s5.talents.spent_net() == 1
		and s5.talents.is_learned("k_edge_1") and s5.talents.tree == 0)

func test_texts() -> void:
	T.check("talents: values read as in the node texts", Talents.value_text("max_hp", 8.0) == "+8 maximales Leben"
		and Talents.value_text("crit", 0.06) == "+6 % kritische Trefferchance" and Talents.value_text("weapon_more", -0.1) == "Waffe -10 % Schaden"
		and Talents.value_text("dr", 0.015) == "1,5 % weniger Schaden (Grenze 60 %)" and Talents.value_text("armor", 1.2) == "+1,2 Ruestung (Abzug je Treffer)",
		"%s | %s | %s" % [Talents.value_text("crit", 0.06), Talents.value_text("dr", 0.015), Talents.value_text("armor", 1.2)])
	var bad := 0
	for n in Talents.data()["nodes"]:
		if n["kind"] != "start" and (n.get("text", []) as Array).is_empty():
			bad += 1
	T.check("talents: every node says what it gives", bad == 0)

func test_values() -> void:
	var s := _sim(60)
	var Tl := s.talents
	var hp0 := s.hero.max_hp
	Tl.learn_path(s, "g_heart_3")
	T.check("talents: life of the nodes raises her life and heals by the gain", T.near(s.hero.max_hp, hp0 + roundf(Tl.stat("max_hp"))) and T.near(s.hero.hp, s.hero.max_hp)
		and Tl.stat("max_hp") >= 24.0, "%f %f" % [s.hero.max_hp, Tl.stat("max_hp")])
	Tl.learn_path(s, "g_hide_3")
	T.check("talents: armour, damage reduction and pace reach her", T.near(s.hero.armor, Tl.stat("armor")) and T.near(s.hero.dr, minf(0.6, Tl.stat("dr")))
		and T.near(s.hero.move_mult, (1.0 + Tl.stat("move_pct")) * (1.0 + Tl.stat("move_more"))))
	# armour comes off each hit, the reduction takes its share of the rest (talent_equipment_apply, player_take_damage)
	var t := _sim()
	t.time = 10.0
	t.hero.armor = 2.0
	t.hero.dr = 0.25
	var h0 := t.hero.hp
	t.hero.receive(t, 10.0, 0.0, t.hero.x + 50.0, t.hero.y)
	T.check("talents: a hit of 10 with armour 2 and 25 % reduction takes 6", T.near(h0 - t.hero.hp, 6.0), "%f" % (h0 - t.hero.hp))
	t.hero.no_defense = true
	t.hero.guard_time = 0.0
	h0 = t.hero.hp
	t.hero.receive(t, 10.0, 0.0, t.hero.x + 50.0, t.hero.y)
	T.check("talents: Taenzerin: armour and reduction do nothing", T.near(h0 - t.hero.hp, 10.0), "%f" % (h0 - t.hero.hp))
	# the roll
	var r := _sim()
	r.talents.cache = {"dodge_cd": 0.3, "dodge_pct": 0.2}
	r.refresh_stats()
	T.check("talents: the roll is ready sooner, never under 0.6 s", T.near(r.hero.dodge_cd, Hero.DODGE_COOLDOWN - 0.3) and T.near(r.hero.dodge_mult, 1.2))
	r.talents.cache = {"dodge_cd": 0.9, "roll_fixed": 0.6}
	r.refresh_stats()
	T.check("talents: Taenzerin fixes it at 0.6 s", T.near(r.hero.dodge_cd, 0.6))
	# Ueberlebenswille
	var l := _sim()
	l.time = 10.0
	l.hero.last_stand = true
	l.hero.hp = 5.0
	l.hero.receive(l, 50.0, 0.0, l.hero.x + 50.0, l.hero.y)
	T.check("talents: Ueberlebenswille: a lethal hit leaves 1 life and 1.5 s of guard, once", T.near(l.hero.hp, 1.0) and T.near(l.hero.guard_time, 1.5)
		and l.lives == 3 and l.hero.last_stand_used)
	# Notwehr: the hits wind up twice as fast under 35 % life (without her weapon: the clocks run so)
	var c := _sim()
	c.heavy.enabled = false
	c.abilities.give(c, 101, 1)
	var f: Form = c.abilities.find(101)
	f.cooldown = 100.0
	c.hero.despair = true
	c.hero.hp = c.hero.max_hp * 0.3
	c.abilities.step(c)
	T.check("talents: Notwehr: cooldowns run twice as fast under 35 % life", T.near(f.cooldown, 98.0), "%f" % f.cooldown)
	var quick: float = Packs.steps_of(c, f)
	c.hero.hp = c.hero.max_hp
	T.check("talents: and her hits take half as long, not under half a second", T.near(quick, maxf(Packs.SHORTEST, Packs.steps_of(c, f) * 0.5)), "%f %f" % [quick, Packs.steps_of(c, f)])
	c.hero.cd_speed = 0.3
	c.abilities.step(c)
	T.check("talents: Fliegende Formeln: 30 % faster", T.near(f.cooldown, 98.0 - 1.3), "%f" % f.cooldown)

func test_damage() -> void:
	var s := _sim()
	var e: int = T.dummy(s, 300.0, 0.0, 1000.0)
	s.hero.crit = 1.0
	s.horde.damage(s, e, 100.0, 0, 0.0)
	var ev: Array = T.events(s, "enemy_hit")
	T.check("talents: a critical hit deals 1.6 times and says so", T.near(1000.0 - s.horde.hp[e], 160.0) and ev.size() == 1 and ev[0]["crit"],
		"%f" % (1000.0 - s.horde.hp[e]))
	s.hero.crit = 0.0
	s.hero.execute = 0.25
	s.horde.hp[e] = 200.0
	s.horde.damage(s, e, 100.0, 0, 0.0)
	T.check("talents: Hinrichtung: +25 % on a normal enemy under 30 % life", T.near(s.horde.hp[e], 75.0), "%f" % s.horde.hp[e])
	s.hero.execute = 0.0
	s.hero.dmg_more = 1.3
	s.horde.hp[e] = 1000.0
	s.horde.damage(s, e, 100.0, 0, 0.0)
	T.check("talents: Zerbrechlicher Zorn: every hit +30 %", T.near(1000.0 - s.horde.hp[e], 130.0))
	# factors of weapon and abilities
	var w := _sim()
	w.talents.cache = {"hit_pct": 0.1, "sword_dmg_pct": 0.2, "weapon_more": 0.1, "spell_pct": 0.1, "elem_pct": 0.05, "ability_more": -0.2}
	T.check("talents: weapon factor: hit_pct, the class's own value and the keystone multiply", T.near(w.weapon_factor(), 1.1 * 1.2 * 1.1))
	T.check("talents: ability factor: spell damage and the element add, the keystone multiplies", T.near(w.ability_factor(0), 1.15 * 0.8) and T.near(w.ability_factor(4), 1.1 * 0.8))
	w.talents.cache = {"flow_pct": 0.1}
	w.hero.hp = w.hero.max_hp * 0.79
	var low := w.ability_factor(0)
	w.hero.hp = w.hero.max_hp
	T.check("talents: Machtfluss only from 80 % life", T.near(low, 1.0) and T.near(w.ability_factor(0), 1.1))
	# her blade takes the weapon factor
	var b := _sim()
	b.talents.cache = {"hit_pct": 0.2}
	b.refresh_stats()
	var d: int = T.dummy(b, 100.0, 0.0, 1000.0)
	T.run(b, 56)
	T.check("talents: hit 1 of the blade: round(43 * 1.2) = 52", T.near(b.horde.hp[d], 948.0), "%f" % b.horde.hp[d])

func test_heals() -> void:
	var s := _sim()
	s.hero.hp = 20.0
	s.hero.heal_mult = 0.5
	var got := s.hero.heal(s, 10.0)
	T.check("talents: Fliegende Formeln: heals at half", T.near(got, 5.0) and T.near(s.hero.hp, 25.0))
	s.hero.heal_mult = 1.0
	s.hero.regen = 1.0
	s.hero.hp = 20.0
	T.run(s, 61)
	T.check("talents: regeneration heals every second", T.near(s.hero.hp, 21.0, 0.01), "%f" % s.hero.hp)
	s.hero.regen = 0.0
	# Ernte: every 25th fall heals
	var k := _sim()
	k.hero.kill_heal = 0.04
	k.hero.hp = 50.0
	k.kills = 24
	var e: int = T.dummy(k, 300.0, 0.0, 10.0)
	k.horde.hp[e] = 0.0
	k.horde.step(k)
	T.check("talents: Ernte: the 25th fall heals 4 % of her life", k.kills == 25 and T.near(k.hero.hp, 50.0 + 0.04 * k.hero.max_hp), "%f" % k.hero.hp)
	# Kriegeratem: a finish heals 0.75 for each enemy near her, at most 6
	var w := _sim(60)
	w.talents.learn_path(w, "g_warbreath")
	w.hero.hp = 10.0
	for i in 4:
		T.dummy(w, 40.0 + i * 10.0, 0.0)
	w.on_finish()
	T.check("talents: Kriegeratem: a combo finish heals 0.75 per enemy near her", T.near(w.hero.hp, 13.0), "%f" % w.hero.hp)

func test_mage_charges() -> void:
	var s := _sim(0, "mage")
	s.test_invulnerable = true
	s.packs.got = 2
	s.talents.cache["wave_more"] = 0.5
	var near: int = T.dummy(s, 150.0, 0.0)
	var far: int = T.dummy(s, 0.0, 400.0)
	s.horde.look(s.hero.x, s.hero.y)
	s.take_events()
	s.arcane._finish(s)
	s.arcane._finish(s)
	T.check("talents: every Ladungshieb gives a charge", s.arcane.charge == 2 and s.arcane.waves.is_empty())
	s.arcane._finish(s)
	var ev: Array = T.events(s, "discharge")
	T.check("talents: three discharge as the Arkane Welle", s.arcane.charge == 0 and ev.size() == 1 and not ev[0]["flawless"] and ev[0]["name"] == "Arkane Welle")
	var pw: float = s.arcane.power(s, false)
	s.arcane.flawless = 0
	var w := float(U.gm_round(Arcane.WEAPON_DAMAGE + s.hero.power * Arcane.POWER_SCALE))
	T.check("talents: its damage: the staff's hit x1.5 with its stage x0.6", T.near(pw, float(U.gm_round(w * 1.5 * 0.6))), "%f" % pw)
	s.arcane.enabled = false             # her own spells must not add to what the test counts
	for i in 45:
		s.arcane._discharges(s)
	T.check("talents: the wave hits every enemy within 240 once", T.near(100000.0 - s.horde.hp[near], float(U.gm_round(pw * 2.4)))
		and T.near(s.horde.hp[far], 100000.0) and s.arcane.waves.is_empty(), "%f" % (100000.0 - s.horde.hp[near]))
	# flawless charges: every Ladungshieb while untouched, three give the Sternenstrahl; a hit clears them
	s.take_events()
	s.packs.got = 3
	s.arcane._finish(s)
	s.arcane._finish(s)
	T.check("talents: every Ladungshieb while untouched gives a flawless charge", s.arcane.flawless == 2)
	s.test_invulnerable = false
	s.time = 10.0
	s.hero.receive(s, 3.0, 0.0, s.hero.x + 40.0, s.hero.y)
	T.check("talents: a hit clears the flawless charges", s.arcane.flawless == 0 and T.events(s, "flawless_lost").size() == 1)
	s.test_invulnerable = true
	for i in 3:
		s.arcane._finish(s)
	ev = T.events(s, "discharge")
	var beam := false
	for d in ev:
		beam = beam or (d["flawless"] and d["name"] == "Sternenstrahl")
	T.check("talents: three flawless charges send the Sternenstrahl", beam and s.arcane.beams.size() == 1 and s.arcane.flawless == 0)
	s.arcane.waves.clear()               # the charges of those finishes sent a wave too; only the beam counts here
	var hp0 := s.horde.hp[near]
	for i in 31:
		s.arcane._discharges(s)
	var tick := float(U.gm_round(s.arcane.power(s, true) * Arcane.BEAM_MULT))
	T.check("talents: the beam strikes the strongest enemy every 0.15 s", T.near(hp0 - s.horde.hp[near], tick * 4.0, 0.5) or T.near(hp0 - s.horde.hp[near], tick * 3.0, 0.5),
		"%f per %f" % [hp0 - s.horde.hp[near], tick])
	for i in 400:
		s.arcane._discharges(s)
	T.check("talents: and ends after 6 s", s.arcane.beams.is_empty())
