extends RefCounted
## Tests of the Sumpfbehemoth (K81 package 3, scripts/sim/bosses/boss_behemoth.gd; bv2_encounter_attack_begin,
## bv2_encounter_release, bv2_summon and dult_timeline_kind of the GameMaker version). Called from run_tests.gd.

var T                              # the runner (run_tests.gd)
const BEHEMOTH := preload("res://scripts/sim/bosses/boss_behemoth.gd")

func run_all(runner) -> void:
	T = runner
	test_spawn()
	test_attacks()
	test_complex()
	test_spit()
	test_brood()
	test_walk()
	test_catch_up()
	test_script()
	test_strikes()
	test_tread()
	test_revive()

func _sim() -> Sim:
	var s: Sim = T.quiet()
	s.bosses.on = true
	s.test_no_death = true
	return s

## A behemoth of the given stage, its entry over, standing above her.
func _behemoth(s: Sim, stage: int = 3) -> Dictionary:
	var b: Dictionary = s.bosses.start_test(s, "behemoth", stage)
	b["x"] = s.hero.x
	b["y"] = s.hero.y - 260.0
	b["state"] = "recovery"
	b["timer"] = 99.0
	return b

func _kinds(s: Sim, b: Dictionary) -> Dictionary:
	var out := {}
	for h in s.hazards.list:
		if int(h["owner"]) == int(b["hid"]):
			out[h["kind"]] = int(out.get(h["kind"], 0)) + 1
	return out

func _of(s: Sim, b: Dictionary, kind: String) -> Array:
	var out: Array = []
	for h in s.hazards.list:
		if int(h["owner"]) == int(b["hid"]) and h["kind"] == kind:
			out.append(h)
	return out

func _begin(s: Sim, b: Dictionary, key: String, phase: int = 1, form: int = -1) -> void:
	s.hazards.drop_owner(b["hid"])
	b["phase"] = phase
	b["form"] = form
	(b["def"] as BossDef).begin(s, b, key, form)
	b["form"] = -1

func test_spawn() -> void:
	var s := _sim()
	var b: Dictionary = s.bosses.start_test(s, "behemoth", 3)
	var H := s.horde
	var i := H.index_of(b["hid"])
	var def: BossDef = b["def"]
	T.check("behemoth: the test mode brings it as in minute 30", i >= 0 and b["unlocked"] == 9
		and T.near(H.max_hp[i], Bosses.HP_FACTOR * 9200.0 * 14.5 * T.level_hp, 1.0) and T.near(H.body_r[i], 96.0), "%f" % H.max_hp[i])
	T.check("behemoth: its name, its nine abilities and its Vernichtungsangriff", b["name"] == "SUMPFBEHEMOTH" and def.abilities.size() == 9
		and def.label("wave") == "Sumpfwelle" and def.enrage_name == "Moorgrab" and T.near(def.contact, 14.0))
	T.check("behemoth: it changes its phase at 70, 40 and 10 % of its life", def.phase_of(0.71) == 1 and def.phase_of(0.7) == 2
		and def.phase_of(0.4) == 3 and def.phase_of(0.1) == 4)
	var s2 := _sim()
	T.check("behemoth: it is the boss of minute 10 in the temple", s2.bosses.covers_slot(1) and T.main_order[0] == "behemoth")
	s2.bosses.next_slot = 1   # minute 5 (the Waldwaechter) lies behind: the jump to minute 10 brings only its slot
	s2.time = 600.0
	for k in 60 * 8:                  # the jump into the boss place comes first (Course)
		s2.step({})
		if not s2.bosses.list.is_empty():
			break
	T.check("behemoth: minute 10 brings it, with three abilities", s2.bosses.list.size() == 1 and s2.bosses.list[0]["key"] == "behemoth"
		and s2.bosses.list[0]["unlocked"] == 3)

func test_attacks() -> void:
	var s := _sim()
	var b := _behemoth(s)
	var hero := s.hero
	_begin(s, b, "acid")
	var acid := _of(s, b, "swamp_acid")
	T.check("behemoth: three acid pools that hurt again and poison", acid.size() == 3 and not acid[0]["hit_once"]
		and T.near(acid[0]["poison"], 1.2) and T.near(acid[0]["active"], 4.5) and T.near(acid[0]["r"], 78.0))
	T.check("behemoth: the first pool lies on her", U.pdist(acid[0]["x"], acid[0]["y"], hero.x, hero.y - Hazards.FEET) < 1.0)
	_begin(s, b, "roots")
	var roots := _of(s, b, "swamp_roots")
	T.check("behemoth: three roots that hold her", roots.size() == 3 and T.near(roots[0]["root"], 0.55) and T.near(roots[1]["r"], 65.0))
	_begin(s, b, "mushrooms")
	var k := _kinds(s, b)
	T.check("behemoth: three mushrooms burst and leave spores", int(k.get("swamp_mushroom", 0)) == 3 and int(k.get("swamp_spores", 0)) == 3
		and T.near(_of(s, b, "swamp_spores")[0]["poison"], 2.0))
	_begin(s, b, "stomp")
	var st := _of(s, b, "swamp_stomp")
	T.check("behemoth: in phase 1 one shockwave without a gap runs out to 350", st.size() == 1 and T.near(st[0]["grow_to"], 350.0)
		and T.near(st[0]["band"], 36.0) and T.near(st[0]["push"], 55.0) and T.near(st[0]["gap_w"], 0.0))
	_begin(s, b, "stomp", 2)
	st = _of(s, b, "swamp_stomp")
	T.check("behemoth: from phase 2 two shockwaves, their gaps 120 degrees apart", st.size() == 2 and T.near(st[0]["gap_w"], 62.0)
		and absf(U.adiff(st[1]["gap_a"], st[0]["gap_a"])) > 119.0 and T.near(float(st[1]["warning"]) - float(st[0]["warning"]), 0.95))
	_begin(s, b, "breath")
	var br := _of(s, b, "swamp_breath")
	T.check("behemoth: its breath is a fan of poison from its mouth", br.size() == 1 and T.near(br[0]["span"], 80.0) and T.near(br[0]["r"], 365.0)
		and T.near(br[0]["poison"], 2.4) and br[0]["follow"] is Callable and not br[0].has("sweep_from"))
	_begin(s, b, "breath", 2)
	br = _of(s, b, "swamp_breath")
	T.check("behemoth: from phase 2 its breath sweeps 64 degrees", br.size() == 1 and br[0].has("sweep_from")
		and T.near(absf(float(br[0]["sweep_to"]) - float(br[0]["sweep_from"])), 64.0))
	_begin(s, b, "wave")
	var wv := _of(s, b, "swamp_wave")
	T.check("behemoth: the mud wave rolls 1500 along its lane", wv.size() == 1 and T.near(wv[0]["wave"], 1500.0) and T.near(wv[0]["width"], 190.0)
		and T.near(wv[0]["r"], 75.0) and T.near(wv[0]["push"], 100.0) and wv[0]["hit_once"])
	_begin(s, b, "bloom")
	k = _kinds(s, b)
	var ring: Array = _of(s, b, "swamp_bloom_spores")
	T.check("behemoth: the bloom: five petals, its middle, a belt of spores with a gap", int(k.get("swamp_bloom", 0)) == 5
		and int(k.get("swamp_bloom_core", 0)) == 1 and ring.size() == 1 and T.near(ring[0]["gap_w"], 65.0) and T.near(ring[0]["gap_a"], 270.0))
	_begin(s, b, "brood")
	T.check("behemoth: before phase 3 its brood brings no poison ring", _kinds(s, b).is_empty())
	_begin(s, b, "brood", 3)
	var cl := _of(s, b, "swamp_closing")
	T.check("behemoth: from phase 3 a ring of poison closes in to 320", cl.size() == 1 and T.near(cl[0]["inner"], 640.0)
		and T.near(cl[0]["grow_to"], 1220.0) and T.near(cl[0]["band"], 900.0) and not cl[0]["hit_once"])
	# the wave travels: when it ends it stands 1500 further
	_begin(s, b, "wave")
	var h: Dictionary = _of(s, b, "swamp_wave")[0]
	var x0: float = h["x"]
	var y0: float = h["y"]
	var far := 0.0
	for n in int((float(h["warning"]) + 3.5) * 60.0):
		b["timer"] = 99.0
		s.step({})
		far = maxf(far, U.pdist(x0, y0, h["x"], h["y"]))
	T.check("behemoth: its wave runs the length of its lane", far > 1400.0, "%f" % far)

func test_complex() -> void:
	var s := _sim()
	var b := _behemoth(s)
	_begin(s, b, "acid", 2)
	var acid := _of(s, b, "swamp_acid")
	var first := 0
	var second := 0
	for h in acid:
		if h["shape"] == "line":
			if float(h["warning"]) < 2.0:
				first += 1
			else:
				second += 1
	T.check("behemoth: from phase 2 acid stripes, then the stripes between them", first == 4 and second == 3
		and T.near(acid[0]["width"], 105.0) and T.near(acid[0]["r"], 1050.0), "%d %d" % [first, second])
	_begin(s, b, "roots", 2)
	var one := _of(s, b, "swamp_roots").size()
	_begin(s, b, "roots", 3)
	var two := _of(s, b, "swamp_roots").size()
	T.check("behemoth: from phase 2 roots break out in a line, from phase 3 in two", one >= 3 and one <= 10 and two > one, "%d %d" % [one, two])
	var s2 := _sim()
	var b2 := _behemoth(s2, 1)
	_begin(s2, b2, "acid", 2)
	T.check("behemoth: with three abilities only the simple form", _of(s2, b2, "swamp_acid").size() == 3)

func test_spit() -> void:
	var s := _sim()
	var b := _behemoth(s)
	var hero := s.hero
	hero.x = float(b["x"]) + 300.0                # aside: the spit flies to the place where she stood
	hero.y = float(b["y"]) + 120.0
	b["timer"] = 0.0
	s.bosses.test["ability"] = "spit"
	var shot := false
	var splash: Dictionary = {}
	var at := Vector2.ZERO
	for n in 60 * 2:
		s.step({})
		if s.shots.n > 0 and not shot:
			shot = s.shots.fam[0] == Shots.FAM_POISON
			at = Vector2(hero.x, hero.y)
			hero.x += 200.0                         # she steps away once it flies
		for h in _of(s, b, "swamp_spit"):           # three spits from minute 30 on: the middle one flies to her place
			if splash.is_empty() or U.pdist(h["x"], h["y"], at.x, at.y) < U.pdist(splash["x"], splash["y"], at.x, at.y):
				splash = h
		if not splash.is_empty():
			break
	T.check("behemoth: its spit flies as a shot of poison", shot)
	T.check("behemoth: it bursts where she stood into a pool of poison", not splash.is_empty()
		and U.pdist(splash["x"], splash["y"], at.x, at.y - Hazards.FEET) < 30.0 and T.near(splash["r"], 55.0) and T.near(splash["poison"], 2.0),
		str(splash.get("x", 0.0)) + " " + str(at))
	# when it meets her on its way it bursts on her: the burst poisons her, the shot itself does no harm
	var s2 := _sim()
	var b2 := _behemoth(s2)
	s2.hero.x = float(b2["x"])
	s2.hero.y = float(b2["y"]) + 260.0
	b2["timer"] = 0.0
	s2.bosses.test["ability"] = "spit"
	var hit := false
	var src := ""
	for n in 60 * 3:
		s2.step({})
		for e in s2.take_events():
			if e["t"] == "hero_hit":
				hit = true
				src = s2.last_hurt
		if hit:
			break
	T.check("behemoth: a spit that meets her bursts on her and poisons her", hit and src == "Giftgespucke" and s2.hero.poison_time > 0.0, src)

func test_brood() -> void:
	var s := _sim()
	var b := _behemoth(s)
	var H := s.horde
	var P := s.progress
	H.hp[H.index_of(b["hid"])] = H.max_hp[H.index_of(b["hid"])] * 0.35      # phase 3
	b["timer"] = 0.0
	s.bosses.test["ability"] = "brood"
	var first := 0
	var ring := false
	for n in 60 * 6:
		s.step({})
		ring = ring or _of(s, b, "swamp_closing").size() > 0
		if H.brood_count(b["hid"]) > 0:
			first = H.brood_count(b["hid"])
			break
	T.check("behemoth: from phase 3 its brood is four, and poison closes in", first == 4 and ring and b["phase"] == 3, "%d" % first)
	for n in 60 * 6:
		s.step({})
	T.check("behemoth: a boss has at most six of its brood", H.brood_count(b["hid"]) == 6, "%d" % H.brood_count(b["hid"]))
	var i := -1
	for k in H.count:
		if H.flags[k] & Horde.F_MINION != 0:
			i = k
			break
	T.check("behemoth: the brood has the life and touch of the template", i >= 0 and T.near(H.max_hp[i], 40.0 * float(b["scaling"]["hp"]), 0.01)
		and T.near(H.dmg[i], 7.0 * float(b["scaling"]["damage"]), 0.01) and T.near(H.body_r[i], 12.0))
	var kills := s.kills
	var drops := P.n
	H.hp[i] = 0.0
	s.step({})
	T.check("behemoth: its brood falls without experience, drops or a count of kills", s.kills == kills and P.n == drops)
	# a creature of the brood hunts her and hurts at a touch
	var s2 := _sim()
	var b2 := _behemoth(s2)
	b2["x"] = s2.hero.x + 900.0
	var j := s2.horde.summon(b2["hid"], s2.hero.x + 120.0, s2.hero.y, 1e6, 9.0, 0.9, 12.0, 18.0, 6)   # her blade must not end it
	var id := s2.horde.ids[j]
	var d0 := U.pdist(s2.horde.x[j], s2.horde.y[j], s2.hero.x, s2.hero.y)
	var hurt := false
	for n in 60 * 4:
		b2["timer"] = 99.0
		s2.step({})
		for e in s2.take_events():
			if e["t"] == "hero_hit":
				hurt = true
	var j2 := s2.horde.index_of(id)
	T.check("behemoth: its brood hunts her and hurts at a touch", j2 >= 0 and hurt and U.pdist(s2.horde.x[j2], s2.horde.y[j2], s2.hero.x, s2.hero.y) < d0,
		"alive %s hurt %s d %.1f of %.1f" % [j2 >= 0, hurt, U.pdist(s2.horde.x[j2], s2.horde.y[j2], s2.hero.x, s2.hero.y) if j2 >= 0 else -1.0, d0])
	for n in 60 * 15:
		b2["timer"] = 99.0
		s2.step({})
	T.check("behemoth: after 18 seconds its brood is gone", s2.horde.index_of(id) < 0)
	var j3 := s2.horde.summon(b2["hid"], s2.hero.x + 300.0, s2.hero.y, 40.0, 9.0, 0.9, 12.0, 18.0, 6)
	var id3 := s2.horde.ids[j3]
	s2.horde.hp[s2.horde.index_of(b2["hid"])] = 0.0
	for n in 60 * 3:
		s2.step({})
	T.check("behemoth: its brood goes with it", s2.horde.index_of(id3) < 0 and s2.bosses.list.is_empty())

## bc_catchup: kept away from, it sinks, travels unseen and breaks out where it announced.
func test_catch_up() -> void:
	var s := _sim()
	var b := _behemoth(s)
	b["x"] = s.hero.x
	b["y"] = s.hero.y - 700.0
	b["timer"] = 99.0
	b["catch_cd"] = 0.0
	for i in 90:
		s.step({})
		if not (b.get("catch", {}) as Dictionary).is_empty():
			break
	T.check("behemoth: out of reach for a moment, it starts to come after her", not (b.get("catch", {}) as Dictionary).is_empty())
	var to: Vector2 = b["catch"]["to"]
	T.check("behemoth: the place where it breaks out is announced", not _of(s, b, "swamp_emerge").is_empty())
	var unseen := false
	for i in 220:
		s.step({})
		unseen = unseen or float(b.get("fade", 0.0)) >= 0.99
	T.check("behemoth: it travels unseen and stands at the announced place", unseen and Vector2(b["x"], b["y"]).distance_to(to) < 60.0)
	T.check("behemoth: it is whole again and the move is over", float(b["fade"]) == 0.0 and (b["catch"] as Dictionary).is_empty())

func test_walk() -> void:
	var s := _sim()
	var b := _behemoth(s)
	var hero := s.hero
	b["x"] = hero.x - 600.0
	b["y"] = hero.y
	var q0 := Vector2(b["x"], b["y"])
	var expect := 0.0
	for n in 60:
		b["timer"] = 99.0
		s.step({})
		expect += (32.0 + 170.0 * float(b["pressure"])) * U.DT      # the pressure falls as it comes closer
	var moved := q0.distance_to(Vector2(b["x"], b["y"]))
	T.check("behemoth: between its attacks it comes toward her, faster while she keeps away", float(b["pressure"]) > 0.25
		and moved > expect * 0.9 and moved < expect * 1.05 and float(b["x"]) > q0.x, "%f of %f" % [moved, expect])
	T.check("behemoth: it looks toward her in steps of 45 degrees", T.near(fposmod(float(b["dir"]), 45.0), 0.0) and T.near(b["dir"], 0.0))
	b["x"] = hero.x + 100.0
	b["y"] = hero.y - 100.0
	var p0 := Vector2(b["x"], b["y"])
	for n in 30:
		b["timer"] = 99.0
		s.step({})
	T.check("behemoth: close to her it stands", p0.distance_to(Vector2(b["x"], b["y"])) < 0.5)
	var m := BEHEMOTH.mouth(b)
	T.check("behemoth: its mouth lies ahead of it on its facing", U.pdist(m.x, m.y, b["x"], float(b["y"]) - Hazards.FEET) > 25.0)

func test_script() -> void:
	var s := _sim()
	var b := _behemoth(s, 3)
	b["timer"] = 0.0
	var order: Array = []
	var says: Array = []
	var was := ""
	for n in 60 * 30:
		s.step({})
		if b["state"] == "windup" and was != "windup":
			order.append(b["cast_key"])
		was = b["state"]
		for x in s.bosses.banner:
			if not says.has(x["text"]):
				says.append(x["text"])
	T.check("behemoth: its fight begins as written", order.size() >= 4 and order.slice(0, 6) == ["strike", "spit", "roots", "strike", "task", "mushrooms"], str(order))
	T.check("behemoth: its names are said: the phase, Wurzelgriff, the Moorkessel", says.has("Phase 1 - Brodelnder Sumpf") and says.has("Wurzelgriff")
		and says.has("Moorkessel"), str(says))
	var s2 := _sim()
	var b2 := _behemoth(s2, 1)
	b2["timer"] = 0.0
	var seen := {}
	for n in 60 * 40:
		s2.step({})
		if b2["state"] == "windup":
			seen[b2["cast_key"]] = true
	T.check("behemoth: in minute 10 it uses its first three abilities only", seen.keys().all(func(k): return k in ["spit", "acid", "roots", "strike", "task"])
		and seen.size() == 5, str(seen.keys()))

## Its plain strikes (Boss-Design E6c): no name bar, a short rest; the paw only when she is near.
func test_strikes() -> void:
	var s := _sim()
	var b := _behemoth(s)
	var def: BossDef = b["def"]
	T.check("behemoth: a plain strike has no name bar", def.step_extra(s, b, {"a": "strike", "k": "paw"}) and b["cast_key"] == "strike" and b["cast"] == ""
		and _kinds(s, b) == {"swamp_paw": 1} and T.near(def.rest(b), 0.4))
	T.check("behemoth: the paw reaches her where she stands", Hazards.contains(s.hazards.list[0], s.hero.x, s.hero.y - Hazards.FEET))
	s.hazards.drop_owner(b["hid"])
	b["y"] = s.hero.y - 460.0
	def.step_extra(s, b, {"a": "strike", "k": "paw"})
	T.check("behemoth: she keeps away: the roots come for her instead", _kinds(s, b) == {"swamp_vine": 1}
		and Hazards.contains(s.hazards.list[0], s.hero.x, s.hero.y - Hazards.FEET), str(_kinds(s, b)))

## Pilze austreten: two of them, three from the third phase on, never two at once.
func test_tread() -> void:
	var s := _sim()
	var b := _behemoth(s)
	var def: BossDef = b["def"]
	def.step_extra(s, b, {"a": "task", "k": "tread"})
	var two := _of(s, b, "swamp_tread")
	T.check("behemoth: two mushrooms swell, each with its own time", two.size() == 2 and b["cast"] == "Pilze austreten"
		and absf(float(two[0]["warning"]) - float(two[1]["warning"])) > 1.0)
	T.check("behemoth: she stands on none of them", two.all(func(h): return not Hazards.contains(h, s.hero.x, s.hero.y - Hazards.FEET)))
	# she treads them out, the tautest first
	two.sort_custom(func(p, q): return p["warning"] < q["warning"])
	s.hero.hp = s.hero.max_hp
	var soaked := 0
	for n in 60 * 6:
		if n > 50 and soaked < 2:
			s.hero.x = two[soaked]["x"]
			s.hero.y = float(two[soaked]["y"]) + Hazards.FEET
		s.step({})
		soaked += s.take_events().filter(func(e): return e["t"] == "hz_tower").size()
		if soaked >= 2:
			break
	T.check("behemoth: both trodden out, nothing reaches her", soaked == 2 and T.near(s.hero.hp, s.hero.max_hp), "%d hp %f" % [soaked, s.hero.hp])
	s.step({})
	T.check("behemoth: then the task is over at once", b["state"] != "windup", b["state"])
	# one bursts: its poison reaches her wherever she is
	var s2 := _sim()
	var b2 := _behemoth(s2)
	(b2["def"] as BossDef).step_extra(s2, b2, {"a": "task", "k": "tread"})
	s2.hero.max_hp *= 3.0                                  # enough to live through it: a death would fill her life again
	s2.hero.hp = s2.hero.max_hp
	var by := ""
	for n in 60 * 4:
		s2.step({})
		if by == "" and s2.hero.hp < s2.hero.max_hp:         # later on her poison works
			by = s2.last_hurt
	T.check("behemoth: one that bursts hurts her over the whole field", by == "Berstender Pilz", by)
	s2.hazards.drop_owner(b2["hid"])
	b2["phase"] = 3
	(b2["def"] as BossDef).step_extra(s2, b2, {"a": "task", "k": "tread"})
	T.check("behemoth: from the third phase on there are three", _of(s2, b2, "swamp_tread").size() == 3)

func test_revive() -> void:
	var s: Sim = T.quiet()
	s.bosses.on = true
	var b := _behemoth(s)
	s.hero.hp = 0.0
	s.hero_fell()
	s.step({"confirm": true})
	T.check("a lost life near a boss keeps the boss (it starts over)", s.horde.index_of(b["hid"]) >= 0 and s.bosses.list.size() == 1)
