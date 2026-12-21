extends RefCounted
## Tests of the choice ranks 3, 6 and 9 (K72; K81 package 2): scripts/form_choices (fmc_flags, fmc_values, fmc_pv,
## fmc_factor, fmc_hit, fmc_echo_add, fmc_step, fmc_chain_extra), scripts/spell_variants (spell_variant_options,
## spell_variant_set) and the two steps of the level-up window (ObjectController Step). Called from run_tests.gd.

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

func test_rows() -> void:
	T.check("choices: every one of the 15 forms has three choice ranks of two changes", _all_forms_have_rows())
	T.check("choices: the abilities of before keep rows of their own", AbilityData.choice_rows(101)[0][0] == "ground" and AbilityData.choice_rows(104)[2][3] == "pillars")
	T.check("choices: a Fassung of a form uses the rows of its form", AbilityData.choice_rows(601) == AbilityData.choice_rows(401))
	T.check("choices: picks are kept by form, own rows by ability (fmc_variant_key)",
		AbilityData.variant_key(401) == "f401" and AbilityData.variant_key(601) == "f401" and AbilityData.variant_key(101) == "101")
	T.check("choices: 3, 6 and 9 are the choice ranks", AbilityData.choice_rank(3) and AbilityData.choice_rank(6) and AbilityData.choice_rank(9) and not AbilityData.choice_rank(4))

func _all_forms_have_rows() -> bool:
	for id in Abilities.pool():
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
	var hp0 := s.hero.hp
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
		A._echo_add(f, f.values(s))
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
