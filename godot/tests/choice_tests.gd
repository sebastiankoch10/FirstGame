extends RefCounted
## Tests of the choice ranks 3, 6 and 9 (K72; K81 package 2): scripts/form_choices (fmc_flags, fmc_values, fmc_pv,
## fmc_factor, fmc_hit, fmc_echo_add, fmc_step, fmc_chain_extra), scripts/spell_variants (spell_variant_options,
## spell_variant_set), the own choice ranks of the abilities of before (spell_variants, passives_v3, abilities_v3) and
## the two steps of the level-up window (ObjectController Step). Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_rows()
	test_flags()
	test_values()
	test_hits()
	test_echo()
	test_window()
	test_element_keeps()
	test_feuerball()
	test_kettenblitz()
	test_frostnova()
	test_sternenfall()
	test_brunnen()
	test_sonnenurteil()
	test_klingenwirbel()
	test_frostlanze()
	test_splitterschild()
	test_lebensschild()
	test_bollwerk()
	test_frosthauch()
	test_hirschgeist()
	test_lichtfee()
	test_moosgolem()
	test_geisterschritt()
	test_dornenwall()

func test_rows() -> void:
	T.check("choices: every one of the 15 forms has three choice ranks of two changes", _all_forms_have_rows())
	T.check("choices: the abilities of before keep rows of their own", AbilityData.choice_rows(101)[0][0] == "ground" and AbilityData.choice_rows(104)[2][3] == "pillars")
	T.check("choices: a Fassung of a form uses the rows of its form", AbilityData.choice_rows(601) == AbilityData.choice_rows(401))
	T.check("choices: picks are kept by form, own rows by ability (fmc_variant_key)",
		AbilityData.variant_key(401) == "f401" and AbilityData.variant_key(601) == "f401" and AbilityData.variant_key(101) == "101")
	T.check("choices: 3, 6 and 9 are the choice ranks", AbilityData.choice_rank(3) and AbilityData.choice_rank(6) and AbilityData.choice_rank(9) and not AbilityData.choice_rank(4))

func _all_forms_have_rows() -> bool:
	for id in Abilities.pool():
		if id == Abilities.HEAL_FORM:
			continue                       # the Erneuerung keeps the rows of its own of the template
		var rows := AbilityData.choice_rows(id)
		if rows.size() != 3:
			return false
		for row in rows:
			if (row as Array).size() != 6 or not String(row[0]).begins_with("f_"):
				return false
	return true

func test_flags() -> void:
	var s: Sim = T.quiet()
	var f := s.abilities.give(s, 401, 2)
	T.check("choices: below rank 3 no change is in force", not f.chose("f_dmg") and not f.chose("f_cd"))
	s.abilities.learn(s, 401)
	T.check("choices: at rank 3 without a pick the first change counts", f.chose("f_dmg") and not f.chose("f_cd"))
	s.abilities.set_pick(401, 3, "b")
	T.check("choices: the pick B replaces it", f.chose("f_cd") and not f.chose("f_dmg") and s.abilities.picks["f401"][3] == "b")
	s.abilities.give(s, 401, 9)
	T.check("choices: at rank 9 three changes are in force", f.chose("f_cd") and f.chose("f_n1") and f.chose("f_echo"))
	T.check("choices: the name of the change in force", f.pick_title(3) == "Schnellfeuer" and f.pick_title(6) == "Zweites Geschoss")

func test_values() -> void:
	var C := AbilityData.choice_cfg()
	var s: Sim = T.quiet()
	var f := s.abilities.give(s, 401, 3)
	var base := AbilityData.values(401, 3, s.hero.power)
	s.abilities.set_pick(401, 3, "b")
	var v := f.values(s)
	T.check("choices: Schnellfeuer charges 20 % faster (at least 18 steps)", v["cooldown"] == maxf(18.0, float(U.gm_round(base["cooldown"] * C["cd"]))),
		"%s %s" % [v["cooldown"], base["cooldown"]])
	T.check("choices: the values of the book stay as they are", AbilityData.values(401, 3, s.hero.power)["cooldown"] == base["cooldown"])
	s.abilities.give(s, 401, 6)
	var b6 := AbilityData.values(401, 6, s.hero.power)
	T.check("choices: Zweites Geschoss throws one more", f.values(s)["stages"] == b6["stages"] + 1)
	var k := s.abilities.give(s, 403, 6)
	var kb := AbilityData.values(403, 6, s.hero.power)
	s.abilities.set_pick(403, 3, "b")
	T.check("choices: a wider change carries the chain 35 % further", T.near(k.values(s)["chain_range"], kb["chain_range"] * C["range"]))
	var w := s.abilities.give(s, 405, 3)
	T.check("choices: a larger change makes the nova 30 % larger", T.near(w.values(s)["radius"], AbilityData.values(405, 3, s.hero.power)["radius"] * C["area"]))
	var p := s.abilities.give(s, 502, 3)
	var pb := AbilityData.passive(502, 3, s.hero.power)
	T.check("choices: the shell of Eisenhuelle holds half as much again", p.values(s)["capacity"] == float(U.gm_round(pb["capacity"] * C["p_cap"])), str(p.values(s)))
	var q := s.abilities.give(s, 503, 3)
	var qb := AbilityData.passive(503, 3, s.hero.power)
	T.check("choices: a passive form acts 25 % more often", not qb.has("every") or T.near(q.values(s)["every"], qb["every"] * C["p_fast"]), str(qb.keys()))

func test_hits() -> void:
	var C := AbilityData.choice_cfg()
	var s: Sim = T.quiet()
	var f := s.abilities.give(s, 401, 2)
	var a: int = T.dummy(s, 200, 0)
	var b: int = T.dummy(s, -200, 0)
	var H := s.horde
	var h0: float = H.hp[a]
	f.dmg(s, a, 100.0, 0.0)
	var plain: float = h0 - H.hp[a]
	s.abilities.learn(s, 401)
	h0 = H.hp[b]
	f.dmg(s, b, 100.0, 0.0)
	T.check("choices: Wucht deals 30 % more", T.near(h0 - H.hp[b], plain * C["dmg"], 0.6), "%s %s" % [h0 - H.hp[b], plain])
	var n := s.abilities.give(s, 405, 6)
	s.abilities.set_pick(405, 6, "a")
	var c: int = T.dummy(s, 0, 200)
	n.dmg(s, c, 10.0, 0.0)
	T.check("choices: a slowing change slows a normal enemy for 1.2 s", T.near(H.slow_time[c], C["slow_frames"]) and T.near(H.slow_factor[c], C["slow_factor"]))
	s.hero.hp = s.hero.max_hp * 0.5
	var hp0: float = s.hero.hp
	s.abilities.set_pick(405, 6, "b")
	n.dmg(s, c, 10.0, 0.0)
	var healed := s.hero.hp - hp0
	n.dmg(s, c, 10.0, 0.0)
	T.check("choices: a healing change heals 0.4 % of her life, at most every 0.3 s", T.near(healed, maxf(1.0, s.hero.max_hp * C["heal_part"])) and T.near(s.hero.hp - hp0, healed),
		"%s %s" % [healed, s.hero.hp - hp0])
	var e := s.abilities.give(s, 402, 6)
	s.abilities.set_pick(402, 6, "b")
	var d: int = T.dummy(s, 0, -200)
	H.hp[d] = H.max_hp[d] * 0.2
	h0 = H.hp[d]
	e.dmg(s, d, 100.0, 0.0)
	T.check("choices: an executing change hits enemies below 35 % of their life 60 % harder", h0 - H.hp[d] > plain * 1.5, "%s %s" % [h0 - H.hp[d], plain])

func test_echo() -> void:
	var C := AbilityData.choice_cfg()
	var s: Sim = T.quiet()
	s.abilities.enabled = true
	var f := s.abilities.give(s, 401, 9)
	T.dummy(s, 160, 0)
	s.heavy.enabled = false            # on its own clock: one cast
	f.cooldown = 0.0
	T.run(s, 1)
	f.cooldown = 1000000.0
	var A := s.abilities
	T.check("choices: Nachhall queues the cast again", f.casts == 1 and A.echoes.size() == 1, "%d %d" % [f.casts, A.echoes.size()])
	var full: float = f.values(s)["damage"]
	T.check("choices: the echo has half the damage", A.echoes.size() == 1 and A.echoes[0][2]["damage"] == maxf(1.0, float(U.gm_round(full * C["echo_damage"]))))
	s.take_events()
	T.run(s, int(ceil(C["echo_delay"] / U.DT)) + 1)
	T.check("choices: 0.4 s later it is cast without a cooldown of its own and does not echo again",
		A.echoes.is_empty() and f.casts == 1 and T.events(s, "ab_cast").size() >= 1, "%d %d" % [A.echoes.size(), f.casts])
	for k in 20:
		A.echo_add(f, f.values(s))
	T.check("choices: at most 12 echoes wait", A.echoes.size() == Abilities.ECHO_MAX)

func test_window() -> void:
	var s: Sim = T.quiet()
	s.abilities.give(s, 401, 2)
	var P := s.progress
	P.choice = [s.abilities.card(s, {"id": 401, "level": 2, "active": true})]
	P.choice_source = "levelup"
	var c: Dictionary = P.choice[0]
	T.check("choices: the card of rank 3 is a choice rank", c.get("variants", false) and c["rank"] == 3)
	P.choose(s, 0)
	var v: Array = P.choice
	T.check("choices: taking it shows its two changes in the same window", v.size() == 2 and v[0]["variant"] == "a" and v[1]["variant"] == "b"
		and v[0]["title"] == "Wucht" and v[1]["title"] == "Schnellfeuer" and s.abilities.rank_of(401) == 2)
	T.check("choices: no new draw on the two changes", not P.can_reroll())
	P.choose(s, 1)
	T.check("choices: the change is learned with the rank", P.choice.is_empty() and s.abilities.rank_of(401) == 3 and s.abilities.find(401).chose("f_cd"))
	var r4: Dictionary = s.abilities.card(s, {"id": 401, "level": 3, "active": true})
	T.check("choices: rank 4 is no choice rank", not r4.get("variants", false))

func test_element_keeps() -> void:
	var s: Sim = T.quiet()
	var f := s.abilities.give(s, 401, 3)
	s.abilities.set_pick(401, 3, "b")
	var g := s.abilities.give_element(s, f, 1)
	T.check("choices: an element keeps the picks of the form", g != null and g.id == 601 and g.chose("f_cd") and not g.chose("f_dmg"))

## A run without horde and without her blade; no level-up window stops it.
func _quiet() -> Sim:
	var s: Sim = T.quiet()
	s.heavy.enabled = false
	s.progress.xp_needed = 1.0e9
	return s

## Casts ability f once at what stands there (abilities off: nothing else casts).
func _cast(s: Sim, f: Form) -> bool:
	s.horde.look(s.hero.x, s.hero.y)
	return f.cast(s, f.values(s))

func _kinds(f: Form) -> Array:
	var out: Array = []
	for t in f.fields:
		out.append(t["kind"])
	return out

func test_feuerball() -> void:
	var s: Sim = _quiet()
	var f := s.abilities.give(s, 101, 3)
	var a: int = T.dummy(s, 150, 0)
	_cast(s, f)
	T.run(s, 40)
	T.check("own choices: Glutboden leaves burning ground after the explosion", _kinds(f).has("burn"), str(_kinds(f)))
	var hp0: float = s.horde.hp[a]
	T.run(s, 40)
	T.check("own choices: the burning ground strikes", s.horde.hp[a] < hp0)
	s = _quiet()
	f = s.abilities.give(s, 101, 3)
	s.abilities.set_pick(101, 3, "b")
	T.dummy(s, 150, 0)
	T.dummy(s, -150, 40)
	_cast(s, f)
	var G := f as FormGeschoss
	T.check("own choices: Zwillinge throws two smaller balls on two groups", G.shots.size() == 2 and G.shots[0]["dir"] != G.shots[1]["dir"]
		and T.near(G.shots[0]["radius"], f.values(s)["radius"] * 0.75), str(G.shots.size()))
	s = _quiet()
	f = s.abilities.give(s, 101, 6)
	T.check("own choices: the first change of rank 6 is the big step", f.values(s)["big"])
	s.abilities.set_pick(101, 6, "b")
	T.check("own choices: the second one replaces it", not f.values(s)["big"] and f.own_b6())
	var m: int = T.dummy(s, 150, 0)
	_cast(s, f)
	T.check("own choices: Meteor falls instead of flying", (f as FormGeschoss).shots.is_empty() and _kinds(f).has("fall"))
	T.run(s, 46)
	var early: bool = s.horde.hp[m] == s.horde.max_hp[m]
	T.run(s, 8)
	T.check("own choices: 0.8 s later it strikes and the enemy staggers", early and s.horde.hp[m] < s.horde.max_hp[m] and s.horde.hit_stun[m] > 0.0)
	s = _quiet()
	f = s.abilities.give(s, 101, 9)
	s.abilities.set_pick(101, 9, "b")
	T.dummy(s, 150, 0)
	_cast(s, f)
	T.run(s, 40)
	T.check("own choices: Kleine Sonne stays after the explosion and draws enemies in", _kinds(f).has("pull"), str(_kinds(f)))

func test_kettenblitz() -> void:
	var s: Sim = _quiet()
	var f := s.abilities.give(s, 103, 2)
	var a: int = T.dummy(s, 120, 0)
	_cast(s, f)
	var plain: float = s.horde.max_hp[a] - s.horde.hp[a]
	s = _quiet()
	f = s.abilities.give(s, 103, 3)
	var plain3: float = f.values(s)["damage"]
	a = T.dummy(s, 120, 0)
	var b: int = T.dummy(s, 160, 30)
	var c: int = T.dummy(s, 160, -30)
	_cast(s, f)
	var H := s.horde
	T.check("own choices: Gabelung strikes 75 % and splits each jump", T.near(H.max_hp[a] - H.hp[a], plain3 * 0.75, 1.0)
		and H.hp[b] < H.max_hp[b] and H.hp[c] < H.max_hp[c], "%s %s" % [H.max_hp[a] - H.hp[a], plain])
	s = _quiet()
	f = s.abilities.give(s, 103, 3)
	s.abilities.set_pick(103, 3, "b")
	a = T.dummy(s, 120, 0)
	s.horde.burn_time[a] = 60.0
	s.horde.burn_dps[a] = 0.0
	_cast(s, f)
	T.check("own choices: Leiter strikes an enemy under a state twice as hard", T.near(s.horde.max_hp[a] - s.horde.hp[a], f.values(s)["damage"] * 2.0, 1.0))
	s = _quiet()
	f = s.abilities.give(s, 103, 6)
	s.abilities.set_pick(103, 6, "b")
	a = T.dummy(s, 120, 0)
	_cast(s, f)
	T.check("own choices: Gewitterzelle throws a cloud instead of the chain", _kinds(f) == ["cell"] and s.horde.hp[a] == s.horde.max_hp[a])
	T.run(s, 20)
	T.check("own choices: the cloud strikes the enemy under it", s.horde.hp[a] < s.horde.max_hp[a] and s.horde.shock_time[a] > 0.0)
	s = _quiet()
	f = s.abilities.give(s, 103, 9)
	T.dummy(s, 120, 0)
	_cast(s, f)
	T.check("own choices: Kugelblitz rolls from the end of the chain", _kinds(f).has("orb"))
	s = _quiet()
	f = s.abilities.give(s, 103, 9)
	s.abilities.set_pick(103, 9, "b")
	T.dummy(s, 120, 0, 1.0e9)
	var strikes := 0
	for k in 3:
		_cast(s, f)
		strikes += T.events(s, "ab_strike").size()
		s.take_events()
	T.check("own choices: Himmelsschlag ends every third cast in a column", strikes == 1, str(strikes))

func test_frostnova() -> void:
	var s: Sim = _quiet()
	var f := s.abilities.give(s, 104, 3)
	s.abilities.set_pick(104, 3, "b")
	var a: int = T.dummy(s, 60, 0)
	_cast(s, f)
	var H := s.horde
	T.check("own choices: Schockwelle pushes away instead of freezing", absf(H.knock_vx[a]) > 100.0 and H.hit_stun[a] < 0.5, "%s %s" % [H.knock_vx[a], H.hit_stun[a]])
	s = _quiet()
	f = s.abilities.give(s, 104, 6)
	s.abilities.set_pick(104, 6, "b")
	a = T.dummy(s, 60, 0)
	_cast(s, f)
	T.check("own choices: Eisgefaengnis freezes normal enemies 3 s", T.near(s.horde.hit_stun[a], 3.0) and not f.values(s)["big"])
	s = _quiet()
	f = s.abilities.give(s, 104, 3)
	a = T.dummy(s, 60, 0)
	var aid: int = s.horde.ids[a]
	var b: int = T.dummy(s, 90, 0)
	var bid: int = s.horde.ids[b]
	_cast(s, f)
	s.horde.damage(s, s.horde.index_of(aid), 1.0e7, 0, 0.0)
	T.run(s, 3)
	var bi: int = s.horde.index_of(bid)
	T.check("own choices: Splitter: a frozen enemy that dies strikes its neighbours", bi >= 0 and s.horde.max_hp[bi] - s.horde.hp[bi] > f.values(s)["damage"],
		"%s" % [s.horde.max_hp[bi] - s.horde.hp[bi]])
	s = _quiet()
	f = s.abilities.give(s, 104, 9)
	T.dummy(s, 60, 0)
	_cast(s, f)
	T.check("own choices: Permafrost leaves frozen ground", _kinds(f) == ["frost"])
	s = _quiet()
	f = s.abilities.give(s, 104, 9)
	s.abilities.set_pick(104, 9, "b")
	a = T.dummy(s, 60, 0)
	_cast(s, f)
	T.check("own choices: Eissaeulen: six pillars stand round her", _kinds(f).count("pillar") == 6)

func test_sternenfall() -> void:
	var s: Sim = _quiet()
	var f := s.abilities.give(s, 113, 3)
	var v := f.values(s)
	T.dummy(s, 150, 0)
	_cast(s, f)
	var t: Dictionary = f.things[0]
	T.check("own choices: Schauer: twice as many stars at half strength", t["n"] == int(v["stages"]) * 2 and t["dmg"] == maxf(1.0, float(U.gm_round(v["damage"] * 0.5))))
	s = _quiet()
	f = s.abilities.give(s, 113, 3)
	s.abilities.set_pick(113, 3, "b")
	T.dummy(s, 150, 0)
	_cast(s, f)
	t = f.things[0]
	T.check("own choices: Komet: one big impact", t["n"] == 1 and T.near(t["r"], v["radius"] * 2.2))
	s = _quiet()
	f = s.abilities.give(s, 113, 6)
	s.abilities.set_pick(113, 6, "b")
	T.dummy(s, 150, 0)
	_cast(s, f)
	t = f.things[0]
	var p0: Vector2 = t["pts"][0]
	T.check("own choices: Sternenkreis: the stars fall as a ring round her", T.near(p0.x - s.hero.x, 150.0) and T.near(t["gap"], 0.08))
	s = _quiet()
	f = s.abilities.give(s, 113, 9)
	s.abilities.set_pick(113, 3, "b")
	T.dummy(s, 150, 0, 1.0e9)
	_cast(s, f)
	t = f.things[0]
	var n: int = t["n"]
	var falls := 0
	for k in 240:
		s.step({})
		falls += T.events(s, "ab_strike").size()
		s.take_events()
	T.check("own choices: Sternenregen falls again and again for 5 s (with the comet)", T.near(t["dur"], 5.0) and falls > n * 3, "%d %d" % [falls, n])
	s = _quiet()
	f = s.abilities.give(s, 113, 9)
	s.abilities.set_pick(113, 9, "b")
	var m: int = T.dummy(s, 150, 0, 1.0e9)
	m = T.dummy(s, -120, 0, 2.0e9)
	_cast(s, f)
	T.check("own choices: Polarstern stays over her", _kinds(f) == ["star"])
	T.run(s, 60)
	T.check("own choices: the star shoots at the strongest enemy", s.horde.hp[m] < s.horde.max_hp[m])

func test_brunnen() -> void:
	var s: Sim = _quiet()
	var f := s.abilities.give(s, 114, 3)
	s.abilities.set_pick(114, 3, "b")
	var a: int = T.dummy(s, 150, 0)
	_cast(s, f)
	T.run(s, 2)
	T.check("own choices: Fluch: who the well holds takes more damage", s.horde.hex_until[a] > s.time)
	s = _quiet()
	f = s.abilities.give(s, 114, 3)
	T.dummy(s, 150, 0, 1.0e9)
	_cast(s, f)
	var bursts := 0
	for k in int(f.values(s)["duration"] * 60.0) + 30:
		s.step({})
		bursts += T.events(s, "ab_burst").size()
		s.take_events()
	T.check("own choices: Implosion: at its end the well bursts in the middle", bursts == 1, str(bursts))
	s = _quiet()
	f = s.abilities.give(s, 114, 6)
	s.abilities.set_pick(114, 6, "b")
	T.dummy(s, 150, 0)
	T.dummy(s, -150, 60)
	_cast(s, f)
	T.check("own choices: Zwillingsbrunnen: two wells with a beam", f.things.size() == 2 and f.things[0].has("beam_to"))
	s = _quiet()
	f = s.abilities.give(s, 114, 9)
	a = T.dummy(s, 150, 0)
	s.horde.hp[a] = s.horde.max_hp[a] * 0.1
	var aid: int = s.horde.ids[a]
	var b: int = T.dummy(s, 160, 0)
	var bid: int = s.horde.ids[b]
	_cast(s, f)
	T.run(s, int(f.values(s)["duration"] * 60.0) + 2)
	T.check("own choices: Schwarzes Loch swallows normal enemies below 25 % at the end", s.horde.index_of(aid) < 0 or s.horde.hp[s.horde.index_of(aid)] <= 0.0)
	s = _quiet()
	f = s.abilities.give(s, 114, 9)
	s.abilities.set_pick(114, 9, "b")
	a = T.dummy(s, 150, 0)
	_cast(s, f)
	var push := 0.0
	for k in int(f.values(s)["duration"] * 60.0) + 2:
		s.step({})
		push = maxf(push, absf(s.horde.knock_vx[a]) + absf(s.horde.knock_vy[a]))
	T.check("own choices: Gegenpol throws everyone out at the end", push > 100.0, str(push))

func test_sonnenurteil() -> void:
	var s: Sim = _quiet()
	var f := s.abilities.give(s, 118, 3)
	var a: int = T.dummy(s, 150, 0)
	_cast(s, f)
	T.run(s, 46)
	T.check("own choices: Markierung: struck enemies are marked 4 s", s.horde.mark_until[a] > s.time + 3.0)
	var hp0: float = s.horde.hp[a]
	s.horde.damage(s, a, 100.0, 0, 0.0)
	T.check("own choices: a marked enemy takes 15 % more", T.near(hp0 - s.horde.hp[a], 115.0, 1.0), str(hp0 - s.horde.hp[a]))
	s = _quiet()
	f = s.abilities.give(s, 118, 3)
	s.abilities.set_pick(118, 3, "b")
	T.dummy(s, 150, 0, 1.0e9)
	_cast(s, f)
	var cols := 0
	for k in 160:
		s.step({})
		for e in T.events(s, "ab_pillar"):
			if e["big"]:
				cols += 1
		s.take_events()
	T.check("own choices: Echo: the column strikes again 1 s later", cols == 2, str(cols))
	s = _quiet()
	f = s.abilities.give(s, 118, 6)
	s.abilities.set_pick(118, 6, "b")
	T.dummy(s, 150, 0, 1.0e9)
	_cast(s, f)
	var x0: float = f.things[0]["x"]
	T.run(s, 120)
	T.check("own choices: Wandernde Saeule moves on through the horde", f.things.size() > 0 and absf(f.things[0]["x"] - x0) > 100.0)
	s = _quiet()
	f = s.abilities.give(s, 118, 9)
	for k in 6:
		T.dummy(s, 100 + k * 30, -60 + k * 20, 1.0e6 + k)
	_cast(s, f)
	T.run(s, 46)
	var kids := 0
	for t in f.things:
		if t.get("child", false):
			kids += 1
	T.check("own choices: Juengstes Gericht: little columns on the five strongest", kids == 5, str(kids))
	s = _quiet()
	f = s.abilities.give(s, 118, 9)
	s.abilities.set_pick(118, 9, "b")
	T.dummy(s, 150, 0, 1.0e9)
	_cast(s, f)
	T.run(s, 46)
	T.check("own choices: Heiliger Boden: a circle of light that heals", _kinds(f) == ["holy"])

func test_klingenwirbel() -> void:
	var s: Sim = _quiet()
	var f := s.abilities.give(s, 119, 3)
	_cast(s, f)
	T.run(s, 2)
	T.check("own choices: Weiter Kreis: the blades turn wide", T.near(f.things[0]["rr"], 90.0))
	s.abilities.set_pick(119, 3, "b")
	T.run(s, 2)
	T.check("own choices: Enger Kreis: close round her", T.near(f.things[0]["rr"], 42.0))
	s = _quiet()
	f = s.abilities.give(s, 119, 9)
	_cast(s, f)
	T.dummy(s, 200, 0, 1.0e9)
	for k in 3:
		T.run(s, 5)
		s.packs.finishes += 1
	T.run(s, 2)
	T.check("own choices: Wirbelsturm: every third Ladungshieb makes a tornado", _kinds(f) == ["twister"], str(_kinds(f)))
	s = _quiet()
	f = s.abilities.give(s, 119, 9)
	s.abilities.set_pick(119, 9, "b")
	_cast(s, f)
	var a: int = T.dummy(s, -100, 0)
	s.hero.roll_t = s.time
	s.hero.roll_x = s.hero.x - 200.0
	s.hero.roll_y = s.hero.y
	s.hero.dodge_timer = 0.0
	T.run(s, 2)
	T.check("own choices: Schleier: a roll cuts along her way", s.horde.hp[a] < s.horde.max_hp[a])

func test_frostlanze() -> void:
	var s: Sim = _quiet()
	var f := s.abilities.give(s, 123, 3)
	var a: int = T.dummy(s, 200, 0)
	_cast(s, f)
	T.run(s, 20)
	T.check("own choices: Frostspitze: who it strikes is slowed", s.horde.slow_time[a] > 60.0)
	s = _quiet()
	f = s.abilities.give(s, 123, 3)
	s.abilities.set_pick(123, 3, "b")
	a = T.dummy(s, 200, 0)
	var once: float = f.values(s)["damage"]
	_cast(s, f)
	T.run(s, 70)
	T.check("own choices: Rueckkehr: the spear comes back and strikes again", f.things.is_empty() and s.horde.max_hp[a] - s.horde.hp[a] > 1.5 * FormStrahl._lance_dmg(once, 3),
		str(s.horde.max_hp[a] - s.horde.hp[a]))
	s = _quiet()
	f = s.abilities.give(s, 123, 6)
	T.dummy(s, 200, 0)
	_cast(s, f)
	T.run(s, 30)
	T.check("own choices: Gletscher: the spear leaves a trail of ice", _kinds(f).count("frost") >= 4, str(_kinds(f)))
	s = _quiet()
	f = s.abilities.give(s, 123, 6)
	s.abilities.set_pick(123, 6, "b")
	T.dummy(s, 200, 0)
	_cast(s, f)
	T.check("own choices: Dreizack: three spears in a fan", f.things.size() == 3)
	s = _quiet()
	f = s.abilities.give(s, 123, 9)
	s.abilities.set_pick(123, 9, "b")
	T.dummy(s, 200, 0)
	_cast(s, f)
	T.run(s, 30)
	T.check("own choices: Eiswand: the spear stands at its end as a wall", _kinds(f).count("pillar") == 4, str(_kinds(f)))
	s = _quiet()
	f = s.abilities.give(s, 123, 9)
	a = T.dummy(s, 200, 0)
	var aid: int = s.horde.ids[a]
	var b: int = T.dummy(s, 230, 30)
	var bid: int = s.horde.ids[b]
	_cast(s, f)
	T.run(s, 12)
	var b0: float = s.horde.hp[s.horde.index_of(bid)]
	s.horde.damage(s, s.horde.index_of(aid), 1.0e7, 0, 0.0)
	T.run(s, 3)
	T.check("own choices: Zersplittern: who it kills bursts into shards", s.horde.hp[s.horde.index_of(bid)] < b0)

# ---------------------------------------------------------------- own choice ranks of the passives of before

## A run where only passive `id` acts, at `rank`, with the picks `pk` (choice rank -> "a" or "b").
func _live(id: int, rank: int, pk: Dictionary = {}) -> Sim:
	var s: Sim = _quiet()
	s.abilities.enabled = true
	s.abilities.give(s, id, rank)
	for r in pk:
		s.abilities.set_pick(id, r, pk[r])
	s.take_events()
	return s

## A blow on her without a sender.
func _hurt(s: Sim, amount: float) -> void:
	s.hit_by = 0
	s.hero.receive(s, amount, 0.0, s.hero.x + 20.0, s.hero.y)

func test_splitterschild() -> void:
	var s := _live(302, 3, {3: "b"})
	var f: FormSchild = s.abilities.find(302)
	var base := AbilityData.passive(302, 3, s.hero.power)
	T.check("own choices: Splitterschild Grosser Bruch bursts twice as wide", T.near(f.values(s)["radius"], base["radius"] * 2.0))
	s = _live(302, 3)
	f = s.abilities.find(302)
	T.check("own choices: Splitterschild Schneller Kristall is whole again after 4 s", T.near(f.values(s)["recharge"], 4.0))
	s = _live(302, 6)
	f = s.abilities.find(302)
	T.run(s, 2)
	var a: int = T.dummy(s, 200, 0)
	_hurt(s, f.cap + 1.0)
	T.check("own choices: Splitterhagel: the broken shell throws shards 260 far", s.horde.hp[a] < s.horde.max_hp[a] and f.breaks == 1,
		str(s.horde.max_hp[a] - s.horde.hp[a]))
	s = _live(302, 6, {6: "b"})
	f = s.abilities.find(302)
	T.run(s, 2)
	_hurt(s, f.cap + 1.0)
	var back: bool = f.cur >= f.cap
	_hurt(s, f.cap + 1.0)
	T.check("own choices: Zwei Schichten: the shell is back once, not twice without a calm", back and f.cur <= 0.0)
	s = _live(302, 9, {9: "b"})
	f = s.abilities.find(302)
	T.run(s, 2)
	_hurt(s, f.cap + 1.0)
	T.check("own choices: Kristallkoerper: nothing hurts her for 1.5 s after the break", s.hero.guard_time > 1.4)
	s = _live(302, 9)
	f = s.abilities.find(302)
	a = T.dummy(s, 120, 0)
	T.run(s, 130)
	T.check("own choices: Kristallregen: shards fall on the enemies close by while the shell holds", s.horde.hp[a] < s.horde.max_hp[a])

func test_lebensschild() -> void:
	var s := _live(303, 3, {3: "b"})
	var f: FormSchild = s.abilities.find(303)
	var base := AbilityData.passive(303, 3, s.hero.power)
	var v := f.values(s)
	T.check("own choices: Lebensschild Tiefe Wurzeln: half the shell, twice the heal",
		v["capacity"] == maxf(1.0, float(U.gm_round(base["capacity"] * 0.5))) and T.near(v["heal"], base["heal"] * 2.0))
	s = _live(303, 6)
	f = s.abilities.find(303)
	T.run(s, 2)
	var a: int = T.dummy(s, 40, 0)
	_hurt(s, 2.0)
	T.check("own choices: Dornenschild: what the shell takes comes back as thorns", T.near(s.horde.max_hp[a] - s.horde.hp[a], 2.0 * 2.0 + 10.0, 1.0),
		str(s.horde.max_hp[a] - s.horde.hp[a]))
	s = _live(303, 6, {6: "b"})
	f = s.abilities.find(303)
	T.run(s, 2)
	a = T.dummy(s, 100, 0)
	_hurt(s, f.cap + 1.0)
	T.check("own choices: Schwaechung: who stands close does less damage for 3 s", s.horde.weak_until[a] > s.time + 2.9)
	s = _live(303, 9)
	f = s.abilities.find(303)
	T.run(s, 2)
	_hurt(s, f.cap + 1.0)
	T.check("own choices: Phoenixschild: the broken shell leaves a ring of fire", _kinds(f).has("burn"), str(_kinds(f)))
	s = _live(303, 9, {9: "b"})
	f = s.abilities.find(303)
	T.run(s, 2)
	_hurt(s, 1.0)
	var low: bool = f.cur < f.cap
	s.packs.finishes += 1
	T.run(s, 1)
	T.check("own choices: Ladungsschild: a Ladungshieb fills the life shield", low and f.cur >= f.cap)

func test_bollwerk() -> void:
	var s := _live(310, 3)
	var f: FormSchild = s.abilities.find(310)
	var v := f.values(s)
	T.run(s, 21)
	T.check("own choices: Bollwerk Schnell fest holds after 0.3 s of standing", v["still"] > 0.4 and T.near(f.taken_factor(s), 1.0 - v["reduce"]))
	s = _live(310, 3, {3: "b"})
	f = s.abilities.find(310)
	s.hero.x += 5.0
	T.run(s, 1)
	T.check("own choices: Wanderndes Bollwerk: half of it while she walks", T.near(f.taken_factor(s), 1.0 - v["reduce"] * 0.5))
	s = _live(310, 6)
	f = s.abilities.find(310)
	T.run(s, 21)
	T.check("own choices: Wall: standing she stops the shots", s.abilities.bullet(s, 0, -300.0, 0.0, 5.0))
	s = _live(310, 6, {6: "b"})
	f = s.abilities.find(310)
	s.hero.hp = 50.0
	T.run(s, 170)
	T.check("own choices: Erdung: standing she heals one life a second", s.hero.hp >= 51.0, str(s.hero.hp))
	s = _live(310, 9)
	f = s.abilities.find(310)
	var a: int = T.dummy(s, 100, 0)
	s.horde.dmg[a] = 0.0
	var shoved := 0.0
	for k in 200:
		T.run(s, 1)
		shoved = maxf(shoved, s.horde.knock_vx[a])
	T.check("own choices: Fels: after three seconds of standing a shove of rock", shoved > 200.0, str(shoved))
	s = _live(310, 9, {9: "b"})
	f = s.abilities.find(310)
	a = T.dummy(s, 100, 0)
	T.run(s, 70)
	s.hero.x += 3.0
	T.run(s, 1)
	var crack: bool = _kinds(f).has("quake")
	T.run(s, 5)
	T.check("own choices: Ausbruch: walking off after a second, a crack runs ahead of her", crack and s.horde.hp[a] < s.horde.max_hp[a], str(_kinds(f)))

func test_frosthauch() -> void:
	var s := _live(304, 3)
	var f: FormAura = s.abilities.find(304)
	var base := AbilityData.passive(304, 3, s.hero.power)
	T.check("own choices: Frosthauch Weite Kaelte is 30 % wider", f.values(s)["radius"] == float(U.gm_round(base["radius"] * 1.3)))
	s = _live(304, 3, {3: "b"})
	f = s.abilities.find(304)
	f.roll(s)
	T.check("own choices: Frostfaehrte: her roll leaves frozen ground", _kinds(f).has("frost"))
	s = _live(304, 6)
	f = s.abilities.find(304)
	var a: int = T.dummy(s, 60, 0)
	s.horde.dmg[a] = 0.0
	var held := 0.0
	for k in int(f.values(s)["pulse_every"] * 60.0) + 30:
		T.run(s, 1)
		held = maxf(held, s.horde.hit_stun[a])
	T.check("own choices: Einfrieren: the pulse holds them for a second", held > 0.9, str(held))
	s = _live(304, 6, {6: "b"})
	f = s.abilities.find(304)
	for k in 5:
		T.dummy(s, 20 + k * 6, k * 4)
	T.run(s, 20)
	T.check("own choices: Eispanzer: every slowed enemy close by takes 2 % off her damage", T.near(f.taken_factor(s), 0.9), str(f.taken_factor(s)))
	s = _live(304, 9)
	f = s.abilities.find(304)
	a = T.dummy(s, 30, 0)
	T.run(s, 70)
	T.check("own choices: Schneesturm: the cold hurts every second", s.horde.hp[a] < s.horde.max_hp[a])
	s = _live(304, 9, {9: "b"})
	f = s.abilities.find(304)
	a = T.dummy(s, f.values(s)["radius"] * 1.4, 0)
	T.run(s, 20)
	T.check("own choices: Kaeltekette: the slow reaches 60 % further", s.horde.slow_time[a] > 0.0)

func test_hirschgeist() -> void:
	var s := _live(305, 3)
	var f: FormBegleiter = s.abilities.find(305)
	var a: int = T.dummy(s, 40, 0)
	T.run(s, 1)
	T.check("own choices: Hueter: who comes too close to her is shoved back", s.horde.knock_vx[a] > 150.0, str(s.horde.knock_vx[a]))
	s = _live(305, 3, {3: "b"})
	f = s.abilities.find(305)
	T.dummy(s, 150, 0)
	T.dummy(s, -150, 30)
	var twice := false
	for k in 400:
		T.run(s, 1)
		if f.second_run:
			twice = true
			break
	T.check("own choices: Doppelsturm: a second run right after the first", twice)
	s = _live(305, 6)
	f = s.abilities.find(305)
	T.run(s, 2)
	T.check("own choices: Herde: a second stag of its own", f.twin != null and f.twin.side == 1 and f.twin.placed and f.pictures().size() > f.things.size())
	s = _live(305, 6, {6: "b"})
	f = s.abilities.find(305)
	T.dummy(s, 200, 0)
	T.run(s, 300)
	T.check("own choices: Dornenfaehrte: vines along the run", _kinds(f).has("vines") or f.casts > 0 and f.vine_d > 0.0, str(_kinds(f)))
	s = _live(305, 9)
	f = s.abilities.find(305)
	var base := AbilityData.passive(305, 9, s.hero.power)
	T.check("own choices: Grosser Hirsch runs three times as far and half as wide again",
		T.near(f.values(s)["length"], base["length"] * 3.0) and T.near(f.values(s)["width"], base["width"] * 1.5))
	s = _live(305, 9, {9: "b"})
	f = s.abilities.find(305)
	T.run(s, 1)
	f.st = FormBegleiter.HOME
	f.x = s.hero.x + 20.0
	f.y = s.hero.y
	T.check("own choices: Geisterpakt: the stag close to her takes a fifth off her damage", T.near(s.abilities.taken_factor(s), 0.8))

func test_lichtfee() -> void:
	var s := _live(306, 3)
	var f: FormBegleiter = s.abilities.find(306)
	var v := f.values(s)
	s.hero.hp = s.hero.max_hp * 0.3
	var hp0: float = s.hero.hp
	T.run(s, int(v["every"] * 60.0) + 5)
	T.check("own choices: Fuersorge: twice the heal below 40 % life", T.near(s.hero.hp - hp0, v["heal"] * 2.0, 0.6), str(s.hero.hp - hp0))
	s = _live(306, 3, {3: "b"})
	f = s.abilities.find(306)
	s.hero.hp = s.hero.max_hp * 0.7
	hp0 = s.hero.hp
	T.run(s, int(v["every"] * 60.0) + 5)
	T.check("own choices: Kampffee heals only below half life", T.near(s.hero.hp, hp0))
	s = _live(306, 6)
	f = s.abilities.find(306)
	T.run(s, 2)
	T.check("own choices: Zweite Fee: a second fairy of her own", f.twin != null and f.twin.side == 1)
	s = _live(306, 6, {6: "b"})
	f = s.abilities.find(306)
	T.run(s, 15 * 60 + 5)
	var full: bool = T.near(f.fshield, s.hero.max_hp * 0.12)
	hp0 = s.hero.hp
	_hurt(s, 3.0)
	T.check("own choices: Lichtschild: every 15 s a shield of light that takes the blow", full and T.near(s.hero.hp, hp0) and f.fshield < s.hero.max_hp * 0.12)
	s = _live(306, 9)
	f = s.abilities.find(306)
	s.hero.hp = s.hero.max_hp * 0.5
	T.run(s, int(v["every"] * 60.0) + 5)
	T.check("own choices: Lichtkreis: her heal leaves a ring of light", _kinds(f).has("lightcircle"), str(_kinds(f)))
	s = _live(306, 9, {9: "b"})
	f = s.abilities.find(306)
	T.run(s, 30)
	var a: int = T.dummy(s, (f.x - s.hero.x) * 0.5, (f.y - s.hero.y) * 0.5)
	T.run(s, 20)
	T.check("own choices: Sternenband: the beam between fairy and hero strikes", s.horde.hp[a] < s.horde.max_hp[a])

func test_moosgolem() -> void:
	var s := _live(311, 3)
	var f: FormBegleiter = s.abilities.find(311)
	var base := AbilityData.passive(311, 3, s.hero.power)
	T.check("own choices: Moosgolem Dicke Rinde: twice the life", T.near(f.values(s)["hp"], base["hp"] * 2.0))
	s = _live(311, 3, {3: "b"})
	f = s.abilities.find(311)
	T.run(s, 1)
	var a: int = T.dummy(s, f.x - s.hero.x + 5.0, f.y - s.hero.y)
	T.run(s, 30)
	T.check("own choices: Dornenrinde: who stands at it is struck", s.horde.max_hp[a] - s.horde.hp[a] >= float(U.gm_round(4.0 + 2.0 * 3)) - 0.5,
		str(s.horde.max_hp[a] - s.horde.hp[a]))
	s = _live(311, 6)
	f = s.abilities.find(311)
	T.run(s, 2)
	T.check("own choices: Zweiter Golem", f.twin != null and f.twin.golem_hp > 0.0)
	s = _live(311, 6, {6: "b"})
	f = s.abilities.find(311)
	T.run(s, 1)
	f.golem_hp = 0.0001
	a = T.dummy(s, f.x - s.hero.x, f.y - s.hero.y)
	var b: int = T.dummy(s, f.x - s.hero.x + 70.0, f.y - s.hero.y)
	T.run(s, 1)
	T.check("own choices: Steinregen: six stones fly off when it falls", f.golem_hp <= 0.0 and s.horde.hp[b] < s.horde.max_hp[b])
	s = _live(311, 9)
	f = s.abilities.find(311)
	T.run(s, 115)
	a = T.dummy(s, f.x - s.hero.x + 30.0, f.y - s.hero.y)
	var rooted := 0.0
	for k in 10:
		T.run(s, 1)
		rooted = maxf(rooted, s.horde.hit_stun[a])
	T.check("own choices: Uralter Golem: every two seconds it roots who stands near", rooted > 0.3)
	s = _live(311, 9, {9: "b"})
	f = s.abilities.find(311)
	a = T.dummy(s, 200, 0)
	T.run(s, 5 * 60 + 2)
	var thrown: bool = _kinds(f).has("fall")
	T.run(s, 40)
	T.check("own choices: Felswurf: every five seconds a rock on the nearest enemy", thrown and s.horde.hp[a] < s.horde.max_hp[a])

func test_geisterschritt() -> void:
	var s := _live(307, 3)
	var f: FormSchritt = s.abilities.find(307)
	var a: int = T.dummy(s, 100, 0)
	f.perfect(s)
	s.horde.damage(s, a, 10.0, 0, 0.0)
	T.check("own choices: Konter: after a perfect dodge all she deals is 30 % stronger", T.near(s.horde.max_hp[a] - s.horde.hp[a], 13.0))
	s = _live(307, 3, {3: "b"})
	f = s.abilities.find(307)
	f.perfect(s)
	T.run(s, 60)
	var stood: bool = not f.decoy.is_empty()
	T.run(s, 70)
	T.check("own choices: Nachbild: an after-image lures for 2 s", stood and f.decoy.is_empty())
	s = _live(307, 6)
	f = s.abilities.find(307)
	a = T.dummy(s, 400, 0)
	f.perfect(s)
	T.check("own choices: Zeitriss: every normal enemy is slowed hard", s.horde.slow_time[a] >= 59.0 and T.near(s.horde.slow_factor[a], 0.3))
	s = _live(307, 6, {6: "b"})
	f = s.abilities.find(307)
	f.roll(s)
	s.hero.dodge_cooldown = 1.0
	s.hero.dodge_timer = 0.0
	T.run(s, 1)
	T.check("own choices: Zweite Rolle: the roll is ready again at once, once in 3 s", s.hero.dodge_cooldown <= 0.0 and f.roll_charge == 0)
	s = _live(307, 9)
	f = s.abilities.find(307)
	var c0: int = s.packs.points
	f.perfect(s)
	T.check("own choices: Gegenschlag: a perfect dodge counts as a hit for the Ladungshieb", s.packs.points == c0 + 1)
	s = _live(307, 9, {9: "b"})
	f = s.abilities.find(307)
	f.perfect(s)
	T.check("own choices: Phantom: nothing hurts her for 1.5 s", s.hero.guard_time > 1.4)

func test_dornenwall() -> void:
	var s := _live(308, 3)
	var f: FormWall = s.abilities.find(308)
	var v := f.values(s)
	var a: int = T.dummy(s, 20, 0)
	f.touch(s, a)
	T.check("own choices: Spitze Dornen: twice the thorns", T.near(s.horde.max_hp[a] - s.horde.hp[a], float(U.gm_round(v["damage"] * 2.0)), 1.0))
	s = _live(308, 3, {3: "b"})
	f = s.abilities.find(308)
	a = T.dummy(s, 20, 0)
	f.touch(s, a)
	T.check("own choices: Weiter Stoss: twice the push, and it staggers", T.near(s.horde.knock_vx[a], v["push"] * 2.0, 1.0) and s.horde.hit_stun[a] >= 0.5)
	s = _live(308, 6)
	f = s.abilities.find(308)
	a = T.dummy(s, 20, 0)
	f.touch(s, a)
	T.check("own choices: Ranken: who touches her is held for 1.5 s", s.horde.hit_stun[a] >= 1.5)
	s = _live(308, 6, {6: "b"})
	f = s.abilities.find(308)
	a = T.dummy(s, 20, 0)
	f.touch(s, a)
	T.check("own choices: Gift: who touches her burns for four seconds", s.horde.burn_time[a] >= 240.0)
	s = _live(308, 9)
	f = s.abilities.find(308)
	a = T.dummy(s, 80, 0)
	T.run(s, 8 * 60 + 2)
	T.check("own choices: Dornenwelle: every eight seconds a wave of thorns", s.horde.hp[a] < s.horde.max_hp[a])
	s = _live(308, 9, {9: "b"})
	f = s.abilities.find(308)
	a = T.dummy(s, 150, 0)
	var took: bool = s.abilities.bullet(s, 0, -300.0, 0.0, 10.0)
	T.check("own choices: Spiegeldornen: a shot on her strikes the nearest enemy three times as hard",
		not took and T.near(s.horde.max_hp[a] - s.horde.hp[a], 30.0, 1.0))
