extends RefCounted
## Tests of the trial of the runes (Runes, user 26.12.2026): off, the game is as before; every hit throws the next of up
## to four abilities with all of its runes; what each of the six runes does and that they work together; every active
## ability with every rune; the places over the run, the sockets by rank; the windows; runes from elites and bosses; two
## runs with the same seed agree. Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	var part := ""                     # "part=<name>": only that one, for a quick look
	for a in OS.get_cmdline_user_args():
		if a.begins_with("part="):
			part = a.trim_prefix("part=")
	for t: Callable in [test_off, test_hits, test_each, test_together, test_every_ability, test_places, test_offers, test_windows, test_loot, test_grow, test_same, test_end]:
		if part == "" or part in String(t.get_method()):
			t.call()

## A quiet run of the trial with these abilities ("id" -> runes) and dummies that never die.
func _run(at: Array, build: Dictionary, rank: int = 9, klass: String = "samurai") -> Sim:
	var s: Sim = T.quiet()
	s.set_class(klass)
	s.runes.on = true
	s.runes.opened = 4
	s.test_invulnerable = true
	s.time = 200.0
	s.packs.got = Packs.COUNT
	s.horde.look(s.hero.x, s.hero.y)
	for p: Vector2 in at:
		var i: int = T.dummy(s, p.x, p.y, 1.0e7)
		s.horde.dmg[i] = 0.0
	for id in build:
		var f: Form = s.abilities.give(s, id, rank)
		f.runes.assign(build[id])
	s.abilities.enabled = true
	s.take_events()
	return s

## Steps n times with the dummies held where they stand; returns the events of these kinds.
func _go(s: Sim, n: int, kinds: Array, each: Callable = Callable()) -> Array:
	var home := []
	for i in s.horde.count:
		home.append(Vector2(s.horde.x[i], s.horde.y[i]))
	var out: Array = []
	for k in n:
		for i in home.size():
			s.horde.x[i] = home[i].x
			s.horde.y[i] = home[i].y
			s.horde.hp[i] = 1.0e7
		s.step({})
		for e in s.take_events():
			if e["t"] in kinds:
				e["at"] = k
				out.append(e)
		if each.is_valid():
			each.call(s)
	return out

## One throw of the Feuerball by hand, without her weapon.
func _one(s: Sim, n: int, kinds: Array) -> Array:
	var f: Form = s.abilities.active[0]
	s.horde.look(s.hero.x, s.hero.y)
	s.runes.throw(s, f, 0.0)
	var first := s.take_events().filter(func(e): return e["t"] in kinds)
	for e in first:
		e["at"] = -1
	for k in n:
		s.time += U.DT
		s.abilities.step(s)
		s.runes.step(s)
		for e in s.take_events():
			if e["t"] in kinds:
				e["at"] = k
				first.append(e)
	return first

func test_off() -> void:
	var s: Sim = T.quiet()
	s.abilities.enabled = true
	T.dummy(s, 60, 0, 1.0e7)
	s.abilities.give(s, 101, 9)
	T.run(s, 600)
	T.check("runes: off, nothing of them acts and the Ladungshieb comes", s.runes.state().is_empty() and s.packs.finishes > 0 and s.runes.parts.is_empty(),
		"%s %d" % [s.runes.state(), s.packs.finishes])

func test_hits() -> void:
	for klass in ["samurai", "mage"]:
		var s := _run([Vector2(70, 0), Vector2(90, 40)], {101: [], 103: [], 610: [], 660: []}, 3, klass)
		var order: Array = []
		var wrong: Array = []
		var before := {}
		var watch := func(sim: Sim):
			for f: Form in sim.abilities.active:
				if f.casts > int(before.get(f.id, 0)):
					order.append(f.id)
				before[f.id] = f.casts
			if int(sim.packs.now.get("hit", 0)) > 2 or sim.packs.points > 0:
				wrong.append(sim.packs.now)
		_go(s, 900, [], watch)
		var want := [101, 103, 610, 660]
		var ok := order.size() >= 8
		for i in order.size():
			ok = ok and order[i] == want[(want.find(order[0]) + i) % 4]
		T.check("runes: every hit throws the next of four abilities, no Ladungshieb (%s)" % klass, ok and wrong.is_empty(), "%s %s" % [order, wrong])

func test_each() -> void:
	var at := [Vector2(150, 0), Vector2(150, 70), Vector2(150, -70)]
	var casts := func(r: Array, n: int) -> Array:
		return _one(_run(at, {101: r}), n, ["ab_cast", "rune_back", "rune_split"])
	var plain: Array = casts.call([], 90)
	T.check("runes: without a rune one ball", plain.size() == 1, str(plain.size()))
	var fan: Array = casts.call(["faecher"], 90)
	var dirs := fan.map(func(e): return roundf(U.adiff(e["dir"], fan[0]["dir"])))
	dirs.sort()
	T.check("runes: Faecher sends three side by side", fan.size() == 3 and T.near(dirs[0], -22.0, 1.5) and T.near(dirs[2], 22.0, 1.5), str(dirs))
	var salvo: Array = casts.call(["salve"], 90)
	T.check("runes: Salve sends three after another", salvo.size() == 3 and salvo[1]["at"] - salvo[0]["at"] == Runes.SALVE_GAP and salvo[2]["at"] - salvo[1]["at"] == Runes.SALVE_GAP,
		str(salvo.map(func(e): return e["at"])))
	var all: Array = casts.call(["rundum"], 90)
	T.check("runes: Rundum sends eight all around her", all.size() == 8 and all.any(func(e): return absf(U.adiff(e["dir"], 180.0)) < 2.0), str(all.size()))
	var echo: Array = casts.call(["echo"], 200)
	var back := echo.filter(func(e): return e["t"] == "ab_cast")
	T.check("runes: Echo brings the ball back to her, once", back.size() == 2 and echo.any(func(e): return e["t"] == "rune_back") and absf(U.adiff(back[1]["dir"], back[0]["dir"] + 180.0)) < 25.0,
		str(echo.map(func(e): return [e["t"], e.get("dir", 0)])))
	var s := _run(at, {101: ["splitter"]})
	var split := _one(s, 12, ["rune_split"])
	var shards := 0
	for k in 40:
		s.abilities.step(s)
		s.runes.step(s)
		if s.runes.parts.size() == 1:
			shards = maxi(shards, s.runes.parts.values()[0].shards_n)
	split += s.take_events().filter(func(e): return e["t"] == "rune_split")
	T.check("runes: Splitter bursts who is hit into three small shots, each once a throw", shards >= 3 and split.size() >= 1 and split.size() <= 3, "%d %d" % [shards, split.size()])
	s = _run([Vector2(300, 0)], {101: ["spur"]})
	_one(s, 60, [])
	var P: FormRune = s.runes.parts.values()[0] if s.runes.parts.size() == 1 else null
	T.check("runes: Spur leaves spots of its element on the way", P != null and P.tracks_n >= 4 and P.el == 0, "%s" % [P])
	var i := T.dummy(s, 100, 0, 1.0e7) as int
	_one(s, 60, [])
	T.check("runes: who stands in the track is hurt", s.horde.hp[i] < 1.0e7)

func test_together() -> void:
	var s := _run([Vector2(150, 0), Vector2(140, 70), Vector2(140, -70)], {101: ["faecher", "echo"]})
	var E := _one(s, 220, ["ab_cast"])
	var out := E.filter(func(e): return e["at"] == -1)
	T.check("runes: Faecher and Echo: three fly out and three come back (the example of the user)", out.size() == 3 and E.size() == 6, "%d of %d" % [out.size(), E.size()])
	s = _run([Vector2(150, 0), Vector2(140, 70), Vector2(140, -70)], {101: ["faecher", "echo", "salve"]})
	E = _one(s, 260, ["ab_cast"])
	T.check("runes: with Salve on top nine out, nine back", E.size() == 18, str(E.size()))
	var a := _damage([])
	var more := {}
	for r in Runes.ALL:
		more[r] = _damage([r]) / a
	T.check("runes: every rune makes the ability stronger against a group, none more than three times", more.values().all(func(k): return k > 1.05 and k < 3.0), str(more))

## What the Feuerball deals to a group in ten seconds with these runes.
func _damage(r: Array) -> float:
	var at: Array = []
	for k in 9:
		at.append(Vector2(90.0 + (k % 3) * 45.0, (k / 3 - 1) * 60.0))
	for k in 5:
		at.append(Vector2(-90.0 - k * 20.0, (k - 2) * 50.0))
	var s := _run(at, {101: r})
	_go(s, 600, [])
	return s.stats.amount(101, 0)

## Every active ability plain, with one rune and with all six: it hurts, and nothing piles up. Only what the abilities do
## is stepped.
func test_every_ability() -> void:
	var ids: Array = []
	for id in Abilities.pool():
		if AbilityData.is_active(id):
			ids.append(id)
			for el in Elements.COUNT:
				ids.append(Abilities.fassung(id, el))
	var weak: Array = []
	var many := 0
	var s := _run([Vector2(80, 0), Vector2(120, 60), Vector2(-90, 30), Vector2(20, -110), Vector2(160, 10)], {})
	var home := range(s.horde.count).map(func(i): return Vector2(s.horde.x[i], s.horde.y[i]))
	var k := 0
	for id in ids:
		var none := 0.0
		k += 1
		for r in [[], [Runes.ALL[k % 6]], Runes.ALL]:
			s.abilities.active.clear()
			s.stats.reset()
			var f: Form = s.abilities.give(s, id, 9)
			f.runes.assign(r)
			var most := 0
			for n in 2:
				for i in s.horde.count:
					s.horde.hp[i] = 1.0e7
					s.horde.x[i] = home[i].x          # some abilities throw them about
					s.horde.y[i] = home[i].y
				s.horde.look(s.hero.x, s.hero.y)
				s.runes.throw(s, f, 0.0)
				for j in 100:
					s.time += U.DT
					s.abilities.step(s)
					s.runes.step(s)
					most = maxi(most, f.things.size() + s.runes._air.size() + s.runes._late.size() + (f.shots.size() if f is FormGeschoss else 0))
			s.take_events()
			many = maxi(many, most)
			var d: float = s.stats.amount(id, 0)
			if r.is_empty():
				none = d
			elif none > 0.0 and d <= none * 0.8:       # at the cap of what flies the oldest goes
				weak.append([id, r, roundf(none), roundf(d)])
			for p: FormRune in s.runes.parts.values():
				if p.shards_n > FormRune.SHARDS_MAX or p.tracks_n > FormRune.TRACKS_MAX or p.shards_n + p.tracks_n != p.things.size():
					weak.append([id, "count", p.shards_n, p.tracks_n, p.things.size()])
	T.check("runes: all %d active abilities take every rune and hurt no less with it" % ids.size(), weak.is_empty(), "%d: %s" % [weak.size(), weak])
	T.check("runes: with all six nothing piles up", many < 260, str(many))

func test_places() -> void:
	var s: Sim = T.quiet()
	s.runes.on = true
	T.check("runes: sockets at ranks 1, 3, 5, 7, 9", [1, 2, 3, 5, 7, 9].map(func(r): return Runes.sockets(r)) == [1, 1, 2, 3, 4, 5])
	T.check("runes: one place at the start", s.runes.places(s, true) == 1 and s.runes.places(s, false) == 1 and s.runes.waits(s, 1) == "3:00" and s.runes.waits(s, 3) == "BOSS 20:00", s.runes.waits(s, 1))
	T.check("runes: a second ability finds no place", s.abilities.learn(s, 101) and not s.abilities.learn(s, 103))
	s.time = Runes.SECOND_AT + 0.1
	T.run(s, 2)
	T.check("runes: at minute 3 the window of the second place opens with three attacks", s.progress.choice_source == "place" and s.progress.choice.size() == 3
		and s.progress.choice.all(func(c): return c["active"] and c["new"]), str(s.progress.choice.size()))
	s.progress.choice_age = 1.0
	s.step({"choose": 1})
	T.check("runes: she has two then", s.abilities.active.size() == 2 and s.progress.choice.is_empty())
	T.run(s, 5)
	T.check("runes: it comes once", s.progress.choice.is_empty())
	s.packs.got = 3
	T.check("runes: the bosses of minute 10 and 20 bring the third and fourth", s.runes.places(s, true) == 4)

func test_offers() -> void:
	var s: Sim = T.quiet()
	s.runes.on = true
	var o := s.offers(2, "levelup")
	T.check("runes: first three attacks", o.size() == 3 and o.all(func(x): return AbilityData.is_active(x["id"])), str(o))
	s.abilities.learn(s, 101)
	o = s.offers(3, "levelup")
	T.check("runes: then the one that protects her, with a Heilung", o.size() == 3 and o.all(func(x): return not AbilityData.is_active(x["id"])) and o.any(func(x): return AbilityData.form_key(x["id"]) == "heilung"), str(o))
	s.abilities.learn(s, 702)
	var stones := 0
	var ranks := 0
	for k in 60:
		o = s.offers(4, "levelup")
		var ids := o.map(func(x): return x["id"])
		if o.size() < 3 or ids.size() != ids.reduce(func(a, b): return a if a.has(b) else a + [b], []).size():
			stones = -1000
		for x in o:
			stones += 1 if x.get("type", "") == "rune" else 0
			ranks += 0 if x.has("type") else 1
	T.check("runes: then ranks and runes, never a card twice", stones >= 60 and ranks >= 60, "%d %d" % [stones, ranks])

func test_windows() -> void:
	var s: Sim = T.quiet()
	s.runes.on = true
	s.runes.opened = 2
	s.time = 200.0
	s.abilities.give(s, 101, 3)
	s.abilities.give(s, 103, 1)
	var P := s.progress
	var pick := func(k: int):
		P.choice_age = 1.0
		s.step({"choose": k})
	P.choice = [s.runes.card({"rune": "echo", "id": -101}), s.runes.card({"rune": "spur", "id": -105})]
	P.choice_source = "levelup"
	T.check("runes: no button to take nothing while a socket is free", s.runes.back_label(s) == "")
	pick.call(0)
	T.check("runes: a rune asks into which ability", P.choice.size() == 2 and P.choice[0]["type"] == "socket" and s.runes.back_label(s) == "ZURUECK" and not P.can_reroll())
	pick.call(2)
	T.check("runes: back shows the cards again", P.choice.size() == 2 and P.choice[0]["type"] == "rune")
	pick.call(0)
	pick.call(0)
	var f: Form = s.abilities.find(101)
	T.check("runes: it sits in the ability", f.runes == ["echo"] and P.choice.is_empty(), str(f.runes))
	f.runes.assign(["echo", "faecher"])
	s.runes.pick_up(s, {"rune": "echo"})
	pick.call(0)
	T.check("runes: an ability that has it cannot take it again", P.choice.size() == 2 and P.choice[0]["has"])
	pick.call(1)
	T.check("runes: the other one can", s.abilities.find(103).runes == ["echo"] and P.choice.is_empty())
	s.runes.pick_up(s, {"rune": "salve"})
	pick.call(0)
	T.check("runes: full sockets ask which rune goes", P.choice.size() == 2 and P.choice[0]["type"] == "swap")
	pick.call(1)
	T.check("runes: the new one writes over it", f.runes == ["echo", "salve"] and P.choice.is_empty(), str(f.runes))
	s.runes.pick_up(s, {"rune": "rundum"})
	T.check("runes: a found one may be left", s.runes.back_label(s) == "NICHT EINSETZEN")
	pick.call(2)
	T.check("runes: and the run goes on", P.choice.is_empty() and f.runes == ["echo", "salve"])

func test_loot() -> void:
	var s: Sim = T.quiet()
	s.runes.on = true
	s.time = 150.0
	s.abilities.give(s, 101, 1)
	s.pickups.drop(s, s.hero.x + 300.0, s.hero.y, true)
	s.pickups.drop(s, s.hero.x + 300.0, s.hero.y, true)
	var L := s.pickups.list.filter(func(p): return p["kind"] == "rune")
	T.check("runes: an elite leaves one, not every elite", L.size() == 1 and s.pickups.list.size() == 2 and Runes.NAMES.has(L[0]["rune"]), str(s.pickups.list))
	s.pickups.list.clear()
	s.elements.drop(s, 2)
	T.check("runes: a boss leaves one of three instead of an element orb", s.pickups.list.size() == 1 and s.pickups.list[0]["kind"] == "rune" and s.pickups.list[0]["choice"])
	s.hero.x = s.pickups.list[0]["x"]
	s.hero.y = s.pickups.list[0]["y"]
	T.run(s, 1)
	T.check("runes: picked up it opens the choice", s.progress.choice.size() == 3 and s.progress.choice.all(func(c): return c["type"] == "rune") and s.progress.choice_source == "rune", str(s.progress.choice.size()))

func test_grow() -> void:
	for m in [10, 20]:
		var s: Sim = T.quiet()
		s.runes.on = true
		s.time = m * 60.0
		s.runes.grow(s, m)
		var n := 0
		var ok := true
		for f: Form in s.abilities.active:
			n += f.runes.size()
			ok = ok and f.runes.size() <= Runes.sockets(f.rank)
		T.check("runes: a run from minute %d has its abilities and runes" % m, ok and s.abilities.active.size() == (2 if m == 10 else 3) and s.abilities.passive.size() == 1 and n >= 4, "%d abilities, %d runes" % [s.abilities.active.size(), n])

func test_end() -> void:
	var s := Sim.new(0, 1)
	var scr := Screens.new()
	scr.sim = s
	scr.dev = true                     # as in every game that keeps nothing
	s.won = true
	s.done_title = "WALD BEZWUNGEN"
	var before := scr.next_open()
	s.runes.on = true
	T.check("runes: a won trial offers no next level, which would be a real game that writes the save game", before and not scr.next_open())
	for c in [scr.pix, scr.gear_win, scr.talent_win, scr.map_win]:
		if c != null and is_instance_valid(c):
			c.free()
	scr.free()

func test_same() -> void:
	var out: Array = []
	for k in 2:
		var s := Sim.new(Campaign.DEFAULT, 7)
		s.runes.on = true
		s.test_no_death = true
		s.time = 150.0
		var bot := Bot.new()
		var guard := 0
		while s.time < 215.0 and guard < 60 * 120:
			s.step(bot.input(s))
			s.take_events()
			guard += 1
		out.append([s.state_hash(), s.abilities.active.map(func(f): return [f.title(), f.rank, f.runes]), s.time])
	T.check("runes: two runs with the same seed agree", out[0] == out[1], str(out))
	T.check("runes: the bot plays past minute 3 and has two abilities", (out[0][1] as Array).size() == 2, str(out[0]))
