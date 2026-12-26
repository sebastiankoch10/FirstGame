extends RefCounted
## Tests of package 4 part 5 of K81: the element account (particles of the seven elements, the versions of the class
## tree), the element on her weapon (Glutkern, Frostkern, Sturmkern and the archetypes of the forms), the gift ("Gabe"), the discharges with an element and the sword circles. Called from
## run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_bank()
	test_particles()
	test_no_favourite()
	test_hit_element()
	test_fire()
	test_ice()
	test_lightning()
	test_archetypes()
	test_no_reaction()
	test_gift()
	test_mage_discharges()
	test_circles()

func _sim(klass: String = "samurai") -> Sim:
	var s: Sim = T.quiet()
	s.set_class(klass)
	s.horde.look(s.hero.x, s.hero.y)
	return s

## All nine hits, and the two stages of her class tree learned.
func _all(s: Sim) -> void:
	s.blows.got = Blows.COUNT
	s.talents.tree = s.talents.stages().size()
	s.talents.rebuild(s)

## The first hit on enemy d: steps until its life drops, the damage of that step.
func _first_hit(s: Sim, d: int, guard: int = 240) -> float:
	var life := s.horde.hp[d]
	for i in guard:
		s.step({})
		if s.horde.hp[d] < life:
			return life - s.horde.hp[d]
	return 0.0

## Owned and playing: the version of a group, as the window buys it.
func _version(s: Sim, group: String, el: int) -> void:
	s.bank.owned[ElementBank.key(group, el)] = true
	s.bank.active[group] = el
	s.refresh_stats()

func test_bank() -> void:
	var s := _sim()
	var B := s.bank
	var seen := PackedInt32Array()
	seen.resize(ElementBank.COUNT)
	for i in 700:
		seen[B.roll()] += 1
	var even := true
	for e in ElementBank.COUNT:
		even = even and seen[e] > 60 and seen[e] < 140
	T.check("elements: a particle's element: all seven alike", even, str(seen))
	s.take_events()
	B.gain(s, 2, 5.0)
	B.gain(s, 2, 3.0)
	T.check("elements: a particle counts on the account of its element and for the run", T.near(B.stock[2], 8.0) and T.near(B.run[2], 8.0) and T.near(B.total(), 8.0))
	T.check("elements: the first of an element says so once", T.events(s, "element_seen").size() == 1 and B.seen[2] == 1)
	T.check("elements: a version needs 500 particles of its element and no talent point", s.talents.spent() == 0 and B.buy_reason("k_core", 0).begins_with("Zu wenig Feuer"))
	B.stock[0] = 600.0
	B.stock[1] = 500.0
	T.check("elements: buying spends 500, the first one plays at once", B.buy(s, "k_core", 0) and T.near(B.stock[0], 100.0) and B.active_of("k_core") == 0)
	T.check("elements: a second one is owned but does not take over", B.buy(s, "k_core", 1) and B.active_of("k_core") == 0 and B.is_owned("k_core", 1))
	T.check("elements: an owned one is not bought twice", B.buy_reason("k_core", 1) == "Bereits erworben")
	B.set_active("k_core", 1)
	var on_ice := B.active_of("k_core")
	B.set_active("k_core", -1)
	T.check("elements: switching is free, -1 switches the stage off", on_ice == 1 and B.active_of("k_core") == -1 and T.near(B.stock[1], 0.0))
	B.set_active("k_core", 0)
	var C := ElementBank.new()
	C.load_from(JSON.parse_string(JSON.stringify(B.snapshot())))
	T.check("elements: the account is written and read back", T.near(C.stock[0], 100.0) and T.near(C.stock[2], 8.0) and C.is_owned("k_core", 1) and C.active_of("k_core") == 0 and C.seen[2] == 1 and C.seen[3] == 0)
	var D := ElementBank.new()
	D.load_from({"stock": "x", "owned": ["k_core.nothing", "k_core.fire"], "active": {"k_core": 4}})
	T.check("elements: a broken file gives what is sound", T.near(D.total(), 0.0) and D.is_owned("k_core", 0) and D.owned.size() == 1 and D.active_of("k_core") == -1)
	var t := ElementBank.new()
	t.set_dev()
	T.check("elements: the test account: 5000 of each, all found, nothing to write", T.near(t.total(), 35000.0) and t.seen[6] == 1 and not t.due(30.0))

func test_particles() -> void:
	var s := _sim()
	var e: int = T.dummy(s, 26.0, 0.0, 1.0)
	s.horde.damage(s, e, 10.0, 0, 0.0)
	T.run(s, 1)
	var P := s.progress
	T.check("elements: a fallen enemy leaves one particle with an element", P.n == 1 and P.pe[0] < ElementBank.COUNT and P.pb[0] == 0)
	var el := P.pe[0]
	T.run(s, 20)
	T.check("elements: picked up it gives experience and its element", P.n == 0 and T.near(P.xp_earned, 1.0) and T.near(s.bank.run[el], 1.0), "n %d xp %f" % [P.n, P.xp_earned])
	P.elite_drop(s, s.hero.x + 20.0, s.hero.y)
	var big := 0
	for i in P.n:
		if P.pb[i] == 1 and T.near(P.pv[i], 6.0):
			big += 1
	T.check("elements: an elite leaves three large ones worth 6", P.n == 3 and big == 3)
	T.run(s, 140, {"choose": 0})        # the first particle brought a level: its card is answered
	T.check("elements: they fly out, then count only for the account", P.n == 0 and T.near(P.xp_earned, 1.0) and T.near(s.bank.run_total(), 19.0), "n %d xp %f run %f" % [P.n, P.xp_earned, s.bank.run_total()])
	P.clear_particles()
	P.boss_burst(s, s.hero.x + 300.0, s.hero.y, true)
	T.check("elements: a main boss scatters 24 worth 10", P.n == 24 and range(P.n).all(func(i): return T.near(P.pv[i], 10.0) and P.pb[i] == 1), str(P.n))
	var at := P.at(0)
	T.check("elements: a large one starts where the boss fell", at.distance_to(Vector2(s.hero.x + 300.0, s.hero.y - 30.0)) < 2.0, str(at))
	P.clear_particles()
	P.boss_burst(s, s.hero.x + 300.0, s.hero.y, false)
	T.check("elements: a miniboss 10 worth 6", P.n == 10 and range(P.n).all(func(i): return T.near(P.pv[i], 6.0)), str(P.n))
	P.clear_particles()

## Neither a level nor a boss prefers an element (user 25.12.2026): what a fallen boss leaves, in every level.
func test_no_favourite() -> void:
	var worst := []
	for level in Campaign.count():
		var s := Sim.new(level, 5 + level)
		var P := s.progress
		var seen := []
		seen.resize(ElementBank.COUNT)
		seen.fill(0)
		for n in 100:
			P.clear_particles()
			P.boss_burst(s, s.hero.x, s.hero.y, true)
			for i in P.n:
				seen[P.pe[i]] += 1
		# 2400 particles, 343 of each on average
		if seen.min() < 280 or seen.max() > 410:
			worst.append([level, seen])
	T.check("elements: in every level the bosses leave all seven elements alike", worst.is_empty(), str(worst))
	var name := []
	for key: String in Bosses.DEFS:
		var s := Sim.new(Campaign.DEFAULT, 9)
		s.bosses.spawn(s, load(Bosses.DEFS[key]).new(), -1)
		s.progress.clear_particles()
		if s.bosses.list.is_empty():
			name.append(key)
			continue
		var b: Dictionary = s.bosses.list[0]
		s.bosses._die(s, b, s.horde.index_of(b["hid"]))
		var kinds := {}
		for i in s.progress.n:
			kinds[s.progress.pe[i]] = true
		if kinds.size() < 4:
			name.append([key, kinds.keys()])
	T.check("elements: no boss leaves only its own one or two, the dragon neither", name.is_empty(), str(name))

func test_hit_element() -> void:
	var s := _sim()
	T.check("elements: without a version every hit is steel", range(3).all(func(p): return s.hit_element(p) == -1))
	_version(s, "k_core", 0)
	T.check("elements: the first row colours package 1", s.hit_element(0) == 0 and s.hit_element(1) == -1 and s.hit_element(2) == -1)
	_version(s, "k_flow", 1)
	_version(s, "k_form3", 2)
	T.check("elements: the second package 2, the finale package 3", s.hit_element(0) == 0 and s.hit_element(1) == 1 and s.hit_element(2) == 2)
	s.bank.set_active("k_core", -1)
	T.check("elements: a version switched off plays no more", s.hit_element(0) == -1)
	var m := _sim("mage")
	_all(m)
	_version(m, "m_form2", 0)
	_version(m, "m_form3", 1)
	T.check("elements: the discharges take Ladung and the last stage", m.charge_element(false) == 0 and m.charge_element(true) == 1)

func test_fire() -> void:
	var a := _sim()
	var d0: int = T.dummy(a, 100.0, 0.0, 1000.0)
	var plain := _first_hit(a, d0)
	var s := _sim()
	_version(s, "k_core", 0)
	var d: int = T.dummy(s, 100.0, 0.0, 1000.0)
	var got := _first_hit(s, d)
	T.check("elements: Glutkern: the hit +50 %", plain > 0.0 and absf(got - plain * 1.5) <= 2.0, "%f against %f" % [got, plain])
	T.check("elements: Glutkern: the hit ignites", s.horde.burn_time[d] > 0.0)
	var f := _sim()
	var e: int = T.dummy(f, 200.0, 0.0, 1000.0)
	var n: int = T.dummy(f, 240.0, 0.0, 1000.0)
	f.time = 5.0
	for i in 3:
		f.wel.on_hit(f, e, 100.0, 0)
	T.check("elements: no blast before the fourth hit", T.events(f, "wel_blast").is_empty() and T.near(f.horde.hp[n], 1000.0))
	f.wel.on_hit(f, e, 100.0, 0)
	T.check("elements: the fourth explodes: 60 % on what is within 72", T.events(f, "wel_blast").size() == 1 and T.near(1000.0 - f.horde.hp[n], 60.0, 0.6), "%f" % (1000.0 - f.horde.hp[n]))
	T.check("elements: the pace of the versions", T.near(WeaponElements.haste(0), -0.22) and T.near(WeaponElements.haste(2), 0.08) and T.near(WeaponElements.dmg_factor(1), 0.9))

func test_ice() -> void:
	var s := _sim()
	var e: int = T.dummy(s, 200.0, 0.0, 1000.0)
	s.time = 5.0
	s.wel.on_hit(s, e, 100.0, 1)
	s.wel.on_hit(s, e, 100.0, 1)
	T.check("elements: Frostkern: hits chill", s.horde.slow_time[e] > 0.0 and T.near(s.horde.slow_factor[e], 0.6) and s.horde.frozen[e] <= 0.0)
	s.wel.on_hit(s, e, 100.0, 1)
	T.check("elements: the third freezes for 1.2 s", T.near(s.horde.frozen[e], 1.2) and s.horde.hit_stun[e] >= 1.2 and T.events(s, "wel_freeze").size() == 1)
	var hp0 := s.horde.hp[e]
	s.wel.on_hit(s, e, 100.0, 1)
	T.check("elements: a hit on the frozen one shatters it with its damage once more", T.near(hp0 - s.horde.hp[e], 100.0, 0.6) and s.horde.frozen[e] <= 0.0 and T.events(s, "wel_shatter").size() == 1,
		"%f" % (hp0 - s.horde.hp[e]))
	for i in 3:
		s.wel.on_hit(s, e, 10.0, 1)
	T.check("elements: then 3.5 s without a new freeze", s.horde.frozen[e] <= 0.0)

func test_lightning() -> void:
	var s := _sim()
	var e: int = T.dummy(s, 200.0, 0.0, 1000.0)
	var n1: int = T.dummy(s, 260.0, 0.0, 1000.0)
	var n2: int = T.dummy(s, 330.0, 0.0, 1000.0)
	var far: int = T.dummy(s, 200.0, 400.0, 1000.0)
	s.time = 5.0
	s.wel.on_hit(s, e, 100.0, 2)
	T.check("elements: Sturmkern: a hit jumps on to two more (55 % and 35 %)", T.near(1000.0 - s.horde.hp[n1], 55.0, 0.6) and T.near(1000.0 - s.horde.hp[n2], 35.0, 0.6)
		and T.near(s.horde.hp[far], 1000.0) and T.events(s, "wel_arc").size() == 2, "%f %f" % [1000.0 - s.horde.hp[n1], 1000.0 - s.horde.hp[n2]])
	T.check("elements: and shocks", s.horde.shock_time[e] > 0.0 and s.horde.shock_time[n1] > 0.0)
	s.take_events()
	s.wel.on_hit(s, e, 100.0, 2)
	T.check("elements: one chain every 0.12 s", T.events(s, "wel_arc").is_empty())

func test_archetypes() -> void:
	var s := _sim()
	var e: int = T.dummy(s, 200.0, 0.0, 1000.0)
	s.time = 5.0
	s.wel.on_hit(s, e, 100.0, 3)
	T.check("elements: wind pushes it away from her", s.horde.knock_vx[e] > 100.0)
	s.wel.on_hit(s, e, 100.0, 4)
	T.check("elements: earth staggers", s.horde.hit_stun[e] >= 0.3)
	s.hero.hp = s.hero.max_hp - 20.0
	s.wel.on_hit(s, e, 30.0, 5)
	var one := s.hero.max_hp - 20.0
	T.check("elements: light heals 4 % of the hit", T.near(s.hero.hp, one + 1.2), "%f" % s.hero.hp)
	s.wel.on_hit(s, e, 100.0, 5)
	T.check("elements: at most 2 a second", T.near(s.hero.hp, one + 2.0), "%f" % s.hero.hp)
	var nid: int = s.horde.ids[T.dummy(s, 300.0, 0.0, 1000.0)]
	s.wel.on_hit(s, e, 100.0, 6)
	s.horde.damage(s, e, 5000.0, 0, 0.0)
	s.take_events()
	T.run(s, 40)
	var n := s.horde.index_of(nid)      # the fallen one left the list: the other moved up
	T.check("elements: darkness: its soul jumps to the next enemy (60 %)", n >= 0 and T.near(1000.0 - s.horde.hp[n], 60.0, 0.6) and T.events(s, "wel_soul_hit").size() == 1,
		"%f" % (1000.0 - s.horde.hp[n]))

## Her weapon never sets a reaction off, whatever it carries and whatever stands on the enemy (user 25.12.2026).
func test_no_reaction() -> void:
	for klass in ["samurai", "mage"]:
		var s := _sim(klass)
		s.test_invulnerable = true
		_all(s)
		for g in s.talents.groups():
			_version(s, g, 0)
		var e: int = T.dummy(s, 90.0, 0.0, 1.0e9)
		var ice := Abilities.make(Abilities.fassung(401, 1))
		s.time = 5.0
		s.take_events()
		var lit := 0
		var hits := 0
		for i in 900:
			if i % 30 == 0:
				ice.hit(s, s.horde.index_of(s.horde.ids[e]), 10.0, 0.0)
			s.step({})
			for ev in s.take_events():
				lit += 1 if ev["t"] == "rx_ignite" else 0
				hits += 1 if ev["t"] in ["heavy_start", "ar_cast"] else 0
		T.check("elements: a weapon of fire on an enemy hit by ice: no reaction (%s)" % klass, lit == 0 and hits >= 10 and s.reactions.seen.is_empty(), "%d %d" % [lit, hits])

func test_gift() -> void:
	var s := _sim()
	s.abilities.enabled = true
	s.abilities.start_with(s, "101:3", 0)
	var f: Form = s.abilities.active[0]
	f.el = 1
	_version(s, "k_core", 0)
	T.check("elements: no gift for an ability of ice and a weapon of fire: they do not react", s.reactions.offers(s.abilities).filter(func(o): return o["type"] == "duo").is_empty())
	s.abilities.give(s, Abilities.fassung(402, 0), 3)
	var gifts: Array = []
	for o in s.reactions.offers(s.abilities):
		if o["type"] == "duo":
			gifts.append(o)
	T.check("elements: an ability of ice and one of fire offer one", gifts.size() == 1 and gifts[0]["key"] == "0_1", str(gifts))
	if gifts.is_empty():
		return
	var c: Dictionary = s.abilities.card(s, gifts[0])
	T.check("elements: its card: Gabe, both elements, once a run", c["gift"] and String(c["title"]).begins_with("Gabe: ") and c["el"] == 0 and c["el2"] == 1 and c["kind"] == "Gabe")
	s.progress.choice = [c]
	s.progress.choice_source = "levelup"
	s.take_events()
	s.progress.choose(s, 0)
	T.check("elements: taken it strengthens the pair", s.reactions.duo.has("0_1") and T.events(s, "rx_gift").size() == 1)
	var again := 0
	for o in s.reactions.offers(s.abilities):
		if o["type"] == "duo":
			again += 1
	T.check("elements: one gift a run", again == 0)
	var lv := _sim()
	lv.abilities.enabled = true
	lv.abilities.start_with(lv, "101:3", 0)
	(lv.abilities.active[0] as Form).el = 1
	lv.abilities.give(lv, Abilities.fassung(402, 0), 3)
	lv.abilities.give(lv, 302, 1)
	lv.time = 200.0
	lv.runes.opened = 2
	var seen := 0
	for k in 400:
		for o in lv.offers(5, "levelup"):
			if o.get("type", "") == "duo":
				seen += 1
	T.check("elements: the level-up offers it on a card, in about one of eight", seen > 20 and seen < 90, "%d of 400" % seen)
	T.check("elements: a gift does a quarter more", T.near(Reactions.GIFT_MORE, 1.25))

func test_mage_discharges() -> void:
	var s := _sim("mage")
	s.test_invulnerable = true
	_all(s)
	s.arcane.enabled = false
	var near: int = T.dummy(s, 120.0, 0.0)
	_version(s, "m_form2", 0)
	s.take_events()
	s.arcane.charge = 2
	s.arcane._finish(s)
	var ev: Array = T.events(s, "discharge")
	T.check("elements: the wave carries the element of Ladung", ev.size() == 1 and ev[0]["el"] == 0 and s.arcane.waves.size() == 1)
	for i in 45:
		s.arcane._discharges(s)
	T.check("elements: of fire it leaves burning ground", T.events(s, "ar_burn").size() == 1)
	for i in 200:
		s.arcane._discharges(s)
	T.check("elements: for 3 s", s.arcane.fields.is_empty())
	_version(s, "m_form2", 1)
	s.horde.hit_stun[near] = 0.0
	s.arcane.charge = 2
	s.arcane._finish(s)
	for i in 20:
		s.arcane._discharges(s)
	T.check("elements: of ice it staggers 1.5 s", s.horde.hit_stun[near] >= 1.2, "%f" % s.horde.hit_stun[near])
	s.arcane.waves.clear()
	_version(s, "m_form2", 2)
	s.take_events()
	s.arcane.charge = 2
	s.arcane._finish(s)
	for i in 120:
		s.arcane._discharges(s)
	T.check("elements: of lightning a ball lightning circles her", T.events(s, "ar_orbit").size() >= 3)
	s.arcane.waves.clear()
	s.arcane.fields.clear()
	s.arcane.beams.clear()
	s.arcane.charge = -9                 # from here on only the flawless ones count
	# the flawless forms
	_version(s, "m_form3", 1)
	s.take_events()
	s.arcane.flawless = 2
	s.arcane._finish(s)
	var fl: Dictionary = {}
	for d in T.events(s, "discharge"):
		if d["flawless"]:
			fl = d
	T.check("elements: flawless of ice: the Frostsphaere, what is near stands in ice", fl.get("name", "") == "Frostsphaere" and s.horde.frozen[near] >= 2.9)
	s.arcane.waves.clear()
	var hp0 := s.horde.hp[near]
	for i in 190:
		s.arcane._discharges(s)
	var pw := s.arcane.power(s, true)
	T.check("elements: after 3 s it shatters with x4", T.events(s, "ar_shatter").size() == 1 and T.near(hp0 - s.horde.hp[near], pw * 4.0, 1.0), "%f %f" % [hp0 - s.horde.hp[near], pw * 4.0])
	_version(s, "m_form3", 2)
	s.take_events()
	s.arcane.flawless = 2
	s.arcane._finish(s)
	s.arcane.waves.clear()
	for i in 120:
		s.arcane._discharges(s)
	T.check("elements: flawless of lightning: the Gewitterkrone strikes what is in the picture", T.events(s, "ar_crown").size() >= 9, "%d" % T.events(s, "ar_crown").size())
	s.arcane.fields.clear()
	_version(s, "m_form3", 0)
	s.take_events()
	s.arcane.flawless = 2
	s.arcane._finish(s)
	s.arcane.waves.clear()
	var b: Dictionary = s.arcane.beams[s.arcane.beams.size() - 1] if s.arcane.beams.size() > 0 else {}
	T.check("elements: flawless of fire: the Drachenatem, wider, 10 s, it sweeps", T.near(b.get("w", 0.0), Arcane.BREATH_W) and T.near(b.get("dur", 0.0), Arcane.BREATH_DUR) and b.get("sweep", false))
	s.horde.burn_time[near] = 0.0
	for i in 20:
		s.arcane._discharges(s)
	T.check("elements: and ignites", s.horde.burn_time[near] > 0.0)

func test_circles() -> void:
	var s: Sim = T.quiet()
	s.progress.level = 10
	s.hero.apply_level(10)
	_all(s)
	_version(s, "k_form2", 1)
	_version(s, "k_form3", 0)
	T.dummy(s, 70.0, 0.0)
	var circ: Array = []
	var bites: Array = []
	for i in 1200:
		s.step({})
		for ev in s.take_events():
			if ev["t"] == "sword_circle":
				circ.append(ev["el"])
			elif ev["t"] == "heavy_hit" and ev["k"] >= 7:
				bites.append(ev["el"])
		if circ.size() >= 3:
			break
	T.check("elements: the sword circles carry the element of Ladung", circ.size() == 3 and circ[0] == 1, str(circ))
	T.check("elements: the hits of the finale that of the finale", bites.size() > 0 and bites[0] == 0, str(bites))
