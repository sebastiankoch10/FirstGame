extends RefCounted
## Tests of K85 "Kugeln und Hits": the hits of her weapon release the active abilities that are ready
## (Abilities.weapon_hit and step), the second socket of an active ability and the socket of her weapon. Called from
## run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_release()
	test_rate()
	test_alone()
	test_behind()
	test_joint()

## A quiet run with her weapon at work: one dummy that never dies, `dist` to her right, and these abilities.
func _run(klass: String, dist: float, ids: Array, rank: int = 1) -> Sim:
	var s: Sim = T.quiet()
	s.set_class(klass)
	s.horde.look(s.hero.x, s.hero.y)
	var i: int = T.dummy(s, dist, 0.0, 1.0e9)
	s.horde.dmg[i] = 0.0
	for id in ids:
		s.abilities.give(s, id, rank)
	s.abilities.enabled = true
	s.take_events()
	return s

## Steps n times with the dummy held at `dist`; the steps in which her weapon hit ("hit"), and for every ability the
## steps in which it cast (its id).
func _log(s: Sim, n: int, dist: float) -> Dictionary:
	var out := {"hit": []}
	var casts := {}
	for f in s.abilities.active:
		out[f.id] = []
		casts[f.id] = f.casts
	for k in n:
		s.horde.x[0] = s.hero.x + dist
		s.horde.y[0] = s.hero.y
		s.horde.hp[0] = 1.0e9
		s.step({})
		for ev in s.take_events():
			if ev["t"] == "ab_release" or (ev["t"] == "heavy_swing" and not out["hit"].has(k)) or ev["t"] == "ar_release":
				if not out["hit"].has(k):
					out["hit"].append(k)
		for f in s.abilities.active:
			if f.casts > int(casts.get(f.id, 0)):
				out[f.id].append(k)
			casts[f.id] = f.casts
	return out

func test_release() -> void:
	for klass in ["samurai", "mage"]:
		var dist := 60.0 if klass == "samurai" else 200.0
		var s := _run(klass, dist, [101])
		var L := _log(s, 900, dist)
		var c: Array = L[101]
		var h: Array = L["hit"]
		T.check("hits (%s): the Feuerball waits for the first hit of her weapon and leaves with it" % klass, c.size() > 0 and h.size() > 0 and c[0] == h[0] and c[0] > 0, "%s %s" % [str(c.slice(0, 3)), str(h.slice(0, 3))])
		T.check("hits (%s): every cast falls on a hit, none between two hits" % klass, c.size() >= 6 and c.all(func(k): return h.has(k)), "%d casts, %d hits" % [c.size(), h.size()])
		T.check("hits (%s): a hit while it cools down releases nothing" % klass, h.size() > c.size())
	# two that are ready leave one after the other, in the order of the places
	var s2 := _run("samurai", 60.0, [101, 103])
	var L2 := _log(s2, 120, 60.0)
	T.check("hits: two ready abilities leave with the same hit, the second place %d steps after the first" % int(Abilities.HIT_GAP),
		L2[101].size() > 0 and L2[103].size() > 0 and L2[101][0] == L2["hit"][0] and L2[103][0] == L2[101][0] + int(Abilities.HIT_GAP), "%s %s" % [str(L2[101]), str(L2[103])])
	# a passive ability does not wait for anything
	var s3 := _run("samurai", 60.0, [101])
	var ev3: Array = []
	for k in 60:
		s3.step({})
		ev3.append_array(s3.take_events().filter(func(ev): return ev["t"] == "ab_release"))
	T.check("hits: the hit tells which elements left (ab_release)", ev3.size() > 0 and ev3[0]["els"] == [0] and ev3[0].has("dir"), str(ev3.slice(0, 1)))

## On average every ability casts as often as before: the wait for the hit is taken off its next cooldown.
func test_rate() -> void:
	for klass in ["samurai", "mage"]:
		var dist := 60.0 if klass == "samurai" else 200.0
		var a := _run(klass, dist, [101, 104, 406])
		var b := _run(klass, dist, [101, 104, 406])
		b.abilities.on_hits = false
		var La := _log(a, 3600, dist)
		var Lb := _log(b, 3600, dist)
		var worst := 0
		var txt := ""
		for id in [101, 104, 406]:
			worst = maxi(worst, absi(La[id].size() - Lb[id].size()))
			txt += "%d: %d/%d  " % [id, La[id].size(), Lb[id].size()]
		T.check("hits (%s): in a minute every ability casts as often as on its own clock (one more or less)" % klass, worst <= 1 and Lb[101].size() >= 30, txt)
	# faster than her hits: it leaves with every hit and makes up the whole cooldowns it falls behind
	var c := _run("samurai", 60.0, [101])
	var d := _run("samurai", 60.0, [101])
	c.hero.cd_speed = 0.7
	d.hero.cd_speed = 0.7
	d.abilities.on_hits = false
	var Lc := _log(c, 3600, 60.0)
	var Ld := _log(d, 3600, 60.0)
	T.check("hits: an ability faster than her hits casts twice now and then and keeps its number", absi(Lc[101].size() - Ld[101].size()) <= 2 and Lc[101].size() > Lc["hit"].size(),
		"%d/%d, %d hits" % [Lc[101].size(), Ld[101].size(), Lc["hit"].size()])

## Her weapon finds no one: the abilities cast by themselves, as before.
func test_alone() -> void:
	var s := _run("samurai", 320.0, [101])
	var L := _log(s, 600, 320.0)
	var t := _run("samurai", 320.0, [101])
	t.abilities.on_hits = false
	var Lt := _log(t, 600, 320.0)
	T.check("hits: an enemy out of reach of her blade: the Feuerball flies at once and on its own clock", L[101] == Lt[101] and L[101].size() >= 6 and L[101][0] == 0 and L["hit"].is_empty(), "%s %s" % [str(L[101]), str(Lt[101])])
	# she strikes, then the enemy is away: after a moment the ready ability goes by itself
	s = _run("samurai", 60.0, [101])
	_log(s, 150, 60.0)
	var f: Form = s.abilities.find(101)
	f.cooldown = 0.0
	f.due = -1.0
	var L3 := _log(s, 400, 320.0)
	var own: Array = L3[101].filter(func(k): return not L3["hit"].has(k))
	T.check("hits: her blade loses its target: from then on the ability casts by itself on its own clock", own.size() >= 3 and own[1] - own[0] == 90 and own[2] - own[1] == 90 and L3["hit"].size() <= 1,
		"%s hits %s" % [str(L3[101]), str(L3["hit"])])
	# nobody in reach of the ability: it stays ready and owes nothing
	s = _run("samurai", 60.0, [104])
	var nova: Form = s.abilities.find(104)
	var reach: float = nova.values(s).get("radius", 120.0)
	s.horde.x[0] = s.hero.x + 2000.0
	s.heavy.enabled = false
	for k in 300:
		s.horde.x[0] = s.hero.x + 2000.0
		s.step({})
	T.check("hits: with nobody in its reach an ability waits at zero and owes no cast", nova.casts == 0 and is_equal_approx(nova.cooldown, 0.0), "%d %f (r %f)" % [nova.casts, nova.cooldown, reach])

## A whole cooldown behind: it casts twice.
func test_behind() -> void:
	var s := _run("samurai", 60.0, [101])
	var f: Form = s.abilities.find(101)
	var cd: float = f.values(s)["cooldown"]
	f.cooldown = -cd * 3.0
	var L := _log(s, 60, 60.0)
	var c: Array = L[101]
	T.check("hits: an ability a whole cooldown behind casts a second time %d steps later, never a third" % int(Abilities.HIT_AGAIN),
		c.size() == 2 and c[1] == c[0] + int(Abilities.HIT_AGAIN) and f.cooldown > 0.0, "%s %f" % [str(c), f.cooldown])
	# while nothing may cast, nothing is owed
	s = _run("samurai", 60.0, [101])
	s.abilities.enabled = false
	T.run(s, 400)
	T.check("hits: while the abilities are off no wait adds up", is_equal_approx(s.abilities.find(101).cooldown, 0.0))

## The two of a fusion leave with a hit as one.
func test_joint() -> void:
	var s := _run("samurai", 60.0, [101, 104], 9)
	s.reactions.take(s, {"fa": 101, "fb": 104})
	s.take_events()
	var keep: Form = s.abilities.active[0]
	var L := _log(s, 900, 60.0)
	var c: Array = L[keep.id]
	T.check("hits: a fusion leaves with the hits too", c.size() >= 4 and c.all(func(k): return L["hit"].has(k)), "%s" % str(c.slice(0, 6)))
	var t := _run("samurai", 60.0, [101, 104], 9)
	t.reactions.take(t, {"fa": 101, "fb": 104})
	t.abilities.on_hits = false
	var Lt := _log(t, 900, 60.0)
	T.check("hits: and casts as often as on its own clock", absi(c.size() - Lt[t.abilities.active[0].id].size()) <= 1, "%d/%d" % [c.size(), Lt[t.abilities.active[0].id].size()])
