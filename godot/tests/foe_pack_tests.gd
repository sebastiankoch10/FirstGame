extends RefCounted
## Tests of the blue and yellow packs (FoePacks, user 26.12.2026: packs after Diablo and Path of Exile): when they come,
## who has which ability, what each ability does, that what is drawn is what strikes. Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_pool()
	test_make()
	test_draw()
	test_coming()
	test_strikes()
	test_true_size()
	test_ground()
	test_blast()
	test_shield_and_pace()
	test_leader()
	test_held()
	test_next_life()
	test_room_and_kind()
	test_left_behind()

## A pack of n that neither walks nor strikes a blow, dx from her.
func _pack(sort: int, abils: Array, dx: float = 200.0, n: int = 6, damage: float = 10.0) -> Sim:
	var s: Sim = T.quiet()
	s.heavy.enabled = false
	var who: Array = []
	for k in n:
		var i: int = T.dummy(s, dx + (k % 3) * 24.0, (int(k / 3.0) - 0.5) * 30.0, 1000.0)
		s.horde.dmg[i] = damage
		who.append(i)
	s.foe_packs.make(s, who, sort, abils)
	for i in who:
		s.horde.speed[i] = 0.0
	if sort == FoePacks.YELLOW:
		s.horde.elites[s.horde.ids[who[0]]]["bp_t"] = 1.0e9
		s.horde.fh_cd[who[0]] = 1.0e9
	return s

## Steps on past the window of a level that a kill may bring.
func _go(s: Sim, n: int, inp: Dictionary = {}) -> void:
	for i in n:
		s.step(inp)
		s.progress.choice = []

func _only(s: Sim) -> Dictionary:
	return s.foe_packs.packs.values()[0]

func test_pool() -> void:
	var blue := FoePacks.out_of(true)
	T.check("pack: one pool, seven abilities for everybody and three for leaders", blue.size() == 7 and FoePacks.POOL.size() == 10, str(blue))
	T.check("pack: every ability has a name", FoePacks.POOL.values().all(func(D): return String(D["name"]) != ""))

func test_make() -> void:
	var s := _pack(FoePacks.BLUE, ["storm"])
	var H := s.horde
	var P := _only(s)
	var all := true
	for i in H.count:
		all = all and s.foe_packs.has(s, i, "storm") and T.near(H.max_hp[i], 3000.0) and not H.is_elite(i)
	T.check("pack: everybody in a blue pack has the ability and three times the life", all and H.count == 6 and (P["members"] as Array).size() == 6)
	T.check("pack: one of them carries its name", H.index_of(P["sign"]) >= 0)
	s = _pack(FoePacks.YELLOW, ["fire", "beam"])
	H = s.horde
	P = _only(s)
	T.check("pack: the first of a yellow pack leads it, with the life of an elite", H.ids[0] == P["lead"] and H.is_elite(0) and T.near(H.max_hp[0], Horde.elite_life(s.time, s.level_hp)),
		"%f" % H.max_hp[0])
	T.check("pack: its followers share its first ability and only that", s.foe_packs.has(s, 0, "beam") and s.foe_packs.has(s, 3, "fire") and not s.foe_packs.has(s, 3, "beam")
		and T.near(H.max_hp[3], 2000.0))
	T.check("pack: the leader says that it comes, a blue pack comes in silence", T.events(s, "elite_spawn").size() == 1)

## Every ability comes before one comes again; a leader has two different ones, three from minute 15.
func test_draw() -> void:
	var s: Sim = T.quiet()
	var seen := {}
	for n in 7:
		seen[s.foe_packs.draw(s, FoePacks.BLUE)[0]] = true
	T.check("pack: seven blue packs bring seven abilities", seen.size() == 7, str(seen.keys()))
	var ok := true
	for t in [200.0, 1000.0]:
		s.time = t
		for n in 40:
			var A: Array = s.foe_packs.draw(s, FoePacks.YELLOW)
			var once := {}
			for a in A:
				once[a] = true
			ok = ok and A.size() == (3 if t > FoePacks.THREE_FROM else 2) and once.size() == A.size() and FoePacks.POOL[A[0]]["blue"]
	T.check("pack: a leader has two different abilities, three from minute 15, the first one for everybody", ok)

## In a real run: blue ones from second 40, never more than three at once, yellow ones in the rhythm of the elites; both
## come from outside the picture as one troop.
func test_coming() -> void:
	var s := Sim.new(Campaign.DEFAULT, 3)
	s.abilities.enabled = false
	s.test_no_death = true
	s.time = 30.0
	_go(s, 9 * 60)
	T.check("pack: none before second 40", s.foe_packs.packs.is_empty() and s.foe_packs.made[FoePacks.BLUE] == 0)
	var most := 0
	var one := true
	var born := {}
	for n in 55 * 60:                          # from second 39 to 64, then from 118 to 148
		if n == 25 * 60:
			s.time = 118.0
			s.population.event_t = 60.0
		_go(s, 1)
		most = maxi(most, s.foe_packs.living(FoePacks.BLUE))
		for P in s.foe_packs.packs.values():
			if born.has(P["id"]):
				continue
			born[P["id"]] = P["sort"]
			var kinds := {}
			for i in P["members"]:
				kinds[s.horde.kind[i]] = true
			one = one and kinds.size() == 1 and P["n"] >= 3
	T.check("pack: blue packs come, three at once at most", s.foe_packs.made[FoePacks.BLUE] >= 2 and most <= FoePacks.BLUE_MAX, "%s, %d at once" % [s.foe_packs.made, most])
	T.check("pack: yellow packs come from minute 2 in the rhythm of the elites", s.foe_packs.made[FoePacks.YELLOW] >= 1 and s.foe_packs.made[FoePacks.YELLOW] <= 2 and s.horde.elite_index == s.foe_packs.made[FoePacks.YELLOW],
		"%s, %d elites" % [s.foe_packs.made, s.horde.elite_index])
	var next: float = s.foe_packs.yellow_next
	s.foe_packs.make(s, [s.horde.spawn_base(s, s.hero.x + 300.0, s.hero.y)], FoePacks.YELLOW)
	T.check("pack: one out of turn leaves the clock of the others alone", s.foe_packs.yellow_next == next and next > s.clock())
	T.check("pack: a pack is a group of one kind", one and born.size() >= 3, str(born))

## Storm, ice and beam strike who stands still and announce themselves; who walks away is not hit by the first.
func test_strikes() -> void:
	for a: String in ["storm", "ice", "beam"]:
		var s := _pack(FoePacks.YELLOW if a == "beam" else FoePacks.BLUE, ["shield", "beam"] if a == "beam" else [a])
		var warned := -1.0
		var hurt := -1.0
		for n in 900:
			s.step({})
			if warned < 0.0 and s.hazards.count_of(0, "pk_" + a) > 0:
				warned = s.time
			if s.hero.hp < s.hero.max_hp and hurt < 0.0:
				hurt = s.time
				break
		T.check("pack: %s strikes who stands still, after its warning" % a, warned > 0.0 and hurt - warned >= float(FoePacks.POOL[a]["warn"]) - 0.05, "warned %f, hurt %f" % [warned, hurt])
	var s := _pack(FoePacks.BLUE, ["storm"], 200.0)
	T.run(s, 1200)
	var times: int = s.foe_packs.struck["storm"]
	T.check("pack: a pack strikes on one clock, however many it has", times >= 8 and times <= 11, "%d in 20 s" % times)
	s = _pack(FoePacks.BLUE, ["storm"], 700.0)
	T.run(s, 300)
	T.check("pack: far away it does nothing", s.foe_packs.struck.is_empty() and s.hazards.list.is_empty())

## What is drawn is what strikes: the circle under her feet (PAD) touches the drawn shape, a step farther it does not.
func test_true_size() -> void:
	for a: String in ["storm", "ice", "blast"]:
		for more in [3.0, 16.0]:
			var s := _pack(FoePacks.BLUE, ["fast"], 200.0)
			s.foe_packs._strike(s, 0, a, s.hero.x, s.hero.y + float(FoePacks.POOL[a]["r"]) + float(more))
			T.run(s, 120)
			T.check("pack: %s %s her %d units beside its picture" % [a, "touches" if more < 8.0 else "misses", int(more)], (s.hero.hp < 104.0) == (more < 8.0), "hp %f" % s.hero.hp)

## Burning ground: one flame for each piece of ground, and many of them hurt like one.
func test_ground() -> void:
	var s := _pack(FoePacks.BLUE, ["fast"], 300.0, 6, 20.0)
	for k in 9:
		s.foe_packs._ground(s, 0, "fire", s.hero.x + (k % 3 - 1) * 12.0, s.hero.y + (int(k / 3.0) - 1) * 12.0, 22.0)
	var hits := 0
	var last := s.hero.hp
	for n in 150:                              # 2.5 seconds: a tick in each half second after the first flames
		s.step({})
		hits += int(s.hero.hp < last - 0.01)
		last = s.hero.hp
	T.check("pack: she stands in many flames and burns like in one", hits >= 4 and hits <= 5, "%d ticks" % hits)
	T.check("pack: a tick is the share of the blow it says", T.near(s.hero.max_hp - s.hero.hp, hits * 20.0 * 0.3 * _taken(), 0.5), "%f" % (s.hero.max_hp - s.hero.hp))
	s = _pack(FoePacks.BLUE, ["fire"], 260.0)
	T.run(s, 600)
	var places := {}
	for z in s.hazards.list:
		if float(z["age"]) < float(z["warning"]) + float(z["active"]):
			places[Vector2i(int(float(z["x"]) / FoePacks.FIRE_CELL), int((float(z["y"]) + Hazards.FEET) / FoePacks.FIRE_CELL))] = true
	T.check("pack: who stands lights its piece of ground once", s.hazards.list.size() <= places.size() * 2 and not places.is_empty(), "%d flames on %d pieces" % [s.hazards.list.size(), places.size()])
	s = _pack(FoePacks.BLUE, ["venom"], 200.0)
	T.run(s, 600)
	T.check("pack: pools of venom come and go", s.foe_packs.struck["venom"] >= 6 and s.hazards.count_of(0, "pk_venom") <= 5, "%d, %d there" % [s.foe_packs.struck["venom"], s.hazards.count_of(0, "pk_venom")])

## What one point of damage takes from her (armour and level), measured with one blow.
func _taken() -> float:
	var s := _pack(FoePacks.BLUE, ["fast"], 200.0)
	s.hero.receive(s, 10.0, 0.0, s.hero.x, s.hero.y, "")
	return (s.hero.max_hp - s.hero.hp) / 10.0

## Who is explosive bursts where it fell, a second later, also the last one of its pack.
func test_blast() -> void:
	var s := _pack(FoePacks.BLUE, ["blast"], 30.0, 1)
	s.horde.hp[0] = 0.0
	_go(s, 30)
	T.check("pack: the ground swells where it fell", s.hazards.count_of(0, "pk_blast") == 1 and s.hero.hp == s.hero.max_hp, "hp %f" % s.hero.hp)
	_go(s, 60)
	T.check("pack: and bursts after a second", s.hero.hp < s.hero.max_hp - 5.0, "hp %f" % s.hero.hp)
	T.check("pack: a pack is gone with its last one", s.foe_packs.packs.is_empty())
	s = _pack(FoePacks.BLUE, ["blast"], 30.0, 1)
	s.horde.hp[0] = 0.0
	_go(s, 80, {"mx": -1.0, "my": 0.0})
	T.check("pack: who walks away in time is not hit", s.hero.hp == s.hero.max_hp, "hp %f" % s.hero.hp)

func test_shield_and_pace() -> void:
	var s := _pack(FoePacks.BLUE, ["shield"])
	var H := s.horde
	T.check("pack: a shield of 60 % of its life for everybody", T.near(H.shield[2], H.max_hp[2] * 0.6, 0.5) and T.near(H.shield_max[2], H.shield[2]))
	var before := H.hp[2]
	H.damage(s, 2, 100.0, 0, 0.0)
	T.check("pack: it takes the damage first", T.near(H.hp[2], before) and T.near(H.shield[2], H.shield_max[2] - 100.0, 0.5))
	s = T.quiet()
	H = s.horde
	var who: Array = [H.spawn_kind(s, s.hero.x + 300.0, s.hero.y, Horde.K_WARRIOR), H.spawn_kind(s, s.hero.x + 330.0, s.hero.y, Horde.K_WARRIOR)]
	var pace := H.speed[who[0]]
	s.foe_packs.make(s, who, FoePacks.BLUE, ["fast"])
	T.check("pack: the frenzied walk 1.6 times as fast", T.near(H.speed[who[0]], pace * 1.6) and T.near(H.speed[who[1]], pace * 1.6))

## The guard halves the damage on its neighbours, the caller calls three every six seconds and never too many.
func test_leader() -> void:
	var s := _pack(FoePacks.YELLOW, ["fast", "guard"])
	var H := s.horde
	H.refresh_guards()
	var before := H.hp[2]
	H.damage(s, 2, 100.0, 0, 0.0)
	T.check("pack: a guarding leader halves the damage on its followers", T.near(H.hp[2], before - 50.0, 0.5), "%f" % (before - H.hp[2]))
	s = _pack(FoePacks.YELLOW, ["shield", "caller"])
	s.hero.guard_time = 1.0e9
	var n0 := s.horde.count
	T.run(s, 200)
	T.check("pack: a caller calls three others", s.horde.count == n0 + Horde.CALL_N, "%d" % (s.horde.count - n0))
	T.run(s, 30 * 60)
	T.check("pack: but not without end", s.horde.count - n0 <= Horde.CALL_MAX + Horde.CALL_N, "%d" % (s.horde.count - n0))

## She leaves a blue pack far behind: it comes back ahead of her as one group, not mixed with others.
func test_left_behind() -> void:
	var s := Sim.new(Campaign.DEFAULT, 3)
	s.abilities.enabled = false
	s.test_no_death = true
	T.put(s, 0.0, 0.0)
	var H := s.horde
	var who: Array = []
	for k in 6:
		who.append(H.spawn_base(s, s.hero.x - 1700.0, s.hero.y + k * 10.0))
		H.spawn_base(s, s.hero.x - 1720.0, s.hero.y + k * 10.0)
	s.foe_packs.make(s, who, FoePacks.BLUE, ["fast"])
	_go(s, 40)
	var P := _only(s)
	var troops := {}
	var wide := 0.0
	for i in P["members"]:
		troops[H.troop[i]] = true
		wide = maxf(wide, U.pdist(H.x[i], H.y[i], P["x"], P["y"]))
	T.check("pack: left behind, a blue pack comes back as one group", troops.size() == 1 and wide < 200.0 and P["near"] < 1200.0 and (P["members"] as Array).size() >= 5,
		"%s, %f wide, %f from her" % [troops.keys(), wide, P["near"]])

## Held in ice or in fear nobody strikes; what lies on the ground is gone with the horde.
func test_held() -> void:
	var s := _pack(FoePacks.BLUE, ["storm"])
	for n in 80:                               # its first strike would come after 0.8 s; no hold lasts for ever (Horde.HOLD_MAX)
		for i in s.horde.count:
			s.horde.hit_stun[i] = 0.5
		s.step({})
	T.check("pack: who is held strikes with nothing", s.foe_packs.struck.is_empty())
	s = _pack(FoePacks.BLUE, ["fire"], 100.0)
	T.run(s, 60)
	s.foe_packs.clear(s)
	T.check("pack: cleared, no pack is left", s.foe_packs.packs.is_empty() and not _any_member(s))

func _any_member(s: Sim) -> bool:
	for i in s.horde.count:
		if s.horde.pack[i] != 0:
			return true
	return false

## She falls and gets up again: a pack that stood far off is still one, with its ability.
func test_next_life() -> void:
	var s := _pack(FoePacks.BLUE, ["blast"], 900.0)
	s.foe_packs.step(s)
	var n := 0
	for i in s.horde.count:
		n += int(s.horde.pack[i] != 0)
	s._revive()
	var P := _only(s)
	var left := 0
	for i in s.horde.count:
		left += int(s.horde.pack[i] != 0 and s.foe_packs.has(s, i, "blast"))
	T.check("pack: after a lost life a pack far off keeps its ability", n >= 4 and left == n and P["sort"] == FoePacks.BLUE, "%d of %d" % [left, n])

## No more come than there is room for, and in every way a pack comes it is of one kind.
func test_room_and_kind() -> void:
	var s := Sim.new(Campaign.DEFAULT, 5)
	T.put(s, 0.0, 0.0)
	var view := Rect2(s.hero.x - 480.0, s.hero.y - 270.0, 960.0, 540.0)
	var most := 0
	for k in 12:
		most = maxi(most, s.foe_packs.bring(s, view, FoePacks.BLUE, 0.0, 180.0, 4))
	T.check("pack: never more than there is room for", most > 0 and most <= 4, "%d" % most)
	var one := true
	for P in s.foe_packs.packs.values():
		for i in P["members"]:
			one = one and s.horde.kind[i] == s.horde.kind[P["members"][0]]
	T.check("pack: one kind in every pack", one)
