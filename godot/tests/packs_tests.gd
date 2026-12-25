extends RefCounted
## Tests of the prototype "ein Zauber je Hieb" (Packs, user 25.12.2026): the order of hits and abilities, the time each
## hit takes, the charge, the patterns of the Ladungshieb, the finale, the air hit, and that nothing of it stays when it
## is off. Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_order()
	test_time()
	test_air()
	test_patterns()
	test_every_ability()
	test_damage()
	test_off()
	test_switch()
	test_title()
	test_mixed()
	test_mixed_menu()

## A quiet run of the Samurai with the prototype on, dummies that never die at these points round her, these abilities.
func _run(at: Array, ids: Array, muster: Array = ["faecher", "rundum"], rank: int = 1) -> Sim:
	var s: Sim = T.quiet()
	s.set_class("samurai")
	s.horde.look(s.hero.x, s.hero.y)
	for p: Vector2 in at:
		var i: int = T.dummy(s, p.x, p.y, 1.0e6)
		s.horde.dmg[i] = 0.0
	for id in ids:
		s.abilities.give(s, id, rank)
	s.abilities.enabled = true
	Packs.put(s, true)
	s.heavy.packs.muster.assign(muster)
	s.take_events()
	return s

## Steps n times; every strike as {at, pack, hit, k, casts (ability id -> casts in that strike), air}.
func _log(s: Sim, n: int) -> Array:
	var out: Array = []
	var home := []
	for i in s.horde.count:
		home.append(Vector2(s.horde.x[i], s.horde.y[i]))
	var casts := {}
	for f in s.abilities.active:
		casts[f.id] = f.casts
	for k in n:
		for i in home.size():
			s.horde.x[i] = home[i].x
			s.horde.y[i] = home[i].y
			s.horde.hp[i] = 1.0e6
		s.step({})
		for ev in s.take_events():
			if ev["t"] == "heavy_start":
				var now: Dictionary = s.heavy.packs.now
				out.append({"at": k, "pack": now["pack"], "hit": now["hit"], "k": now["k"], "casts": {}, "points": s.heavy.packs.points})
		for f in s.abilities.active:
			if f.casts > int(casts[f.id]) and not out.is_empty():
				out[-1]["casts"][f.id] = int(out[-1]["casts"].get(f.id, 0)) + f.casts - int(casts[f.id])
			casts[f.id] = f.casts
	return out

func _all(L: Array, what: Callable) -> bool:
	return not L.is_empty() and L.all(what)

func test_order() -> void:
	var s := _run([Vector2(60, 0)], [101, 610, 660], ["faecher", "rundum"])
	var L := _log(s, 1500)
	var seq := L.slice(0, 12).map(func(e): return [e["pack"], e["hit"]])
	T.check("packs: three packages of three hits and a strike of their own, then from the first again",
		seq == [[0, 0], [0, 1], [0, 2], [0, 3], [1, 0], [1, 1], [1, 2], [1, 3], [2, 0], [2, 1], [2, 2], [2, 3]] and L.size() > 12 and L[12]["pack"] == 0 and L[12]["hit"] == 0, str(seq))
	var plain := L.slice(0, 12).filter(func(e): return e["hit"] < 3)
	T.check("packs: every hit throws exactly one ability, hit 1, 2, 3 that of place 1, 2, 3",
		_all(plain, func(e): return e["casts"] == {[101, 610, 660][e["hit"]]: 1}), str(plain.map(func(e): return e["casts"])))
	T.check("packs: the Ladungshieb of package 1 throws ability 1, that of package 2 ability 2",
		L[3]["casts"].keys() == [101] and L[7]["casts"].keys() == [610], "%s %s" % [L[3]["casts"], L[7]["casts"]])
	T.check("packs: the finale throws all three at once", L[11]["casts"] == {101: 1, 610: 1, 660: 1} and L[11]["k"] == 9, str(L[11]))
	var one := _log(_run([Vector2(60, 0)], [101], ["echo", "echo"]), 260)
	T.check("packs: with one ability every hit throws it", _all(one.slice(0, 3), func(e): return e["casts"] == {101: 1}), str(one))
	var two := _log(_run([Vector2(60, 0)], [101, 610], ["echo", "echo"]), 260)
	T.check("packs: with two abilities the hits go 1-2-1", two.slice(0, 3).map(func(e): return e["casts"].keys()) == [[101], [610], [101]], str(two))
	var none := _log(_run([Vector2(60, 0)], []), 400)
	T.check("packs: without abilities she strikes on", none.size() >= 5 and _all(none, func(e): return e["casts"].is_empty()), str(none.size()))

func test_time() -> void:
	# nothing stands still: a hit starts when the one before is over, and that takes as long as its ability weighs
	for row in [[101, Packs.LIGHT], [104, Packs.MEDIUM], [113, Packs.MEDIUM], [660, Packs.HEAVY], [690, Packs.HEAVY]]:
		var s := _run([Vector2(60, 0)], [row[0]])
		var L := _log(s, 420)
		var stops := 8                    # the hit-stop of the blow comes on top
		var gaps := [L[1]["at"] - L[0]["at"], L[2]["at"] - L[1]["at"]]
		T.check("packs: a hit with %s takes %d steps" % [AbilityData.title(row[0]), int(row[1])],
			gaps.all(func(g): return g >= row[1] and g <= row[1] + stops), str(gaps))
	var fast := _run([Vector2(60, 0)], [660])
	var slow := Packs.steps_of(fast, fast.abilities.active[0])
	fast.hero.spell_cdr = 0.7
	fast.abilities.active[0].tune(fast)
	T.check("packs: what shortens cooldowns shortens the wind-up", is_equal_approx(Packs.steps_of(fast, fast.abilities.active[0]), slow * 0.7), "%.1f" % Packs.steps_of(fast, fast.abilities.active[0]))
	# blow and follow-through are always short: the time lies in the wind-up
	var P := Packs.new()
	var ok := true
	for k in 9:
		for n in [30.0, 48.0, 72.0, 108.0, 150.0]:
			P.now = {"steps": n}
			var F := P.frames(Heavy.TABLE[k])
			var sum := 0
			for x in F:
				sum += x
			var after := 0
			for i in range(int(Heavy.TABLE[k]["strokes"][0]["pose"]), 8):
				after += F[i]
			ok = ok and F.size() == 8 and sum >= n and sum <= n + 4 and after <= 22
	T.check("packs: the time of a hit lies in its wind-up, for all nine rows", ok)

func test_air() -> void:
	var s := _run([Vector2(330, 0)], [101, 610, 660])
	var L := _log(s, 700)
	T.check("packs: nobody in reach of the blade: she strikes into the air and the ability flies", L.size() >= 6 and _all(L.slice(0, L.size() - 1), func(e): return e["casts"].size() == 1), str(L.map(func(e): return e["casts"])))
	T.check("packs: an air hit gives no charge", _all(L, func(e): return e["hit"] < 3 and e["points"] == 0), str(L.map(func(e): return e["points"])))
	T.check("packs: the air hits go through all three places", L.slice(0, 3).map(func(e): return e["hit"]) == [0, 1, 2], str(L.slice(0, 3)))
	# the Frostnova reaches no one that far away: its turn goes to the next place
	var n := _log(_run([Vector2(330, 0)], [104, 101]), 300)
	T.check("packs: an ability that reaches nobody leaves its turn to the next one", n.size() >= 3 and _all(n, func(e): return not e["casts"].has(104)), str(n.map(func(e): return e["casts"])))
	var far := _log(_run([Vector2(900, 0)], [101, 610, 660]), 200)
	T.check("packs: nobody in reach of any ability: no hit", far.is_empty(), str(far))
	# no ability ever leaves without a hit
	var c := _run([Vector2(330, 0)], [101])
	var before := 0
	var loose := 0
	for k in 400:
		c.step({})
		var f: Form = c.abilities.active[0]
		if f.casts > before and not c.heavy.on:
			loose += 1
		before = f.casts
	T.check("packs: no ability leaves without a hit", loose == 0 and before > 3, "%d of %d" % [loose, before])

## The Ladungshieb of package 1 with this ability and pattern: how often it cast, and the directions of its casts.
func _burst(id: int, pattern: String, at: Array) -> Dictionary:
	var s := _run(at, [id], [pattern, pattern])
	s.heavy.packs.points = Packs.NEED
	var out := {"casts": 0, "dirs": [], "count": s.horde.count}
	for k in 220:
		s.step({})
		for ev in s.take_events():
			if ev["t"] == "ab_cast" and ev.has("dir"):
				out["dirs"].append(fposmod(roundf(ev["dir"]), 360.0))
			elif ev["t"] == "ab_pack_burst":
				s.heavy.enabled = false     # this one strike; the Echo still comes
	out["casts"] = s.abilities.active[0].casts
	out["count"] = s.horde.count - int(out["count"])
	out["forced"] = s.horde.forced
	return out

func test_patterns() -> void:
	var at := [Vector2(60, 0)]
	var fan := _burst(610, "faecher", at)
	T.check("packs: Faecher throws three side by side", fan["casts"] == 3 and fan["dirs"].size() == 3 and fan["dirs"].has(38.0) and fan["dirs"].has(322.0), str(fan))
	var echo := _burst(610, "echo", at)
	T.check("packs: Echo throws the same three times one after the other", echo["casts"] == 3, str(echo))
	var all := _burst(610, "rundum", at)
	var want := range(6).map(func(i): return i * 60.0)
	T.check("packs: Rundum throws in all directions", all["casts"] == 6 and want.all(func(d): return all["dirs"].has(d)), str(all))
	T.check("packs: the point it aims at leaves nothing behind in the horde", [fan, echo, all].all(func(r): return r["count"] == 0 and r["forced"] == -1))

## Every ability of the book in every pattern: it casts, and nothing is left behind. One run for all of them.
func test_every_ability(with_orb: bool = false) -> void:
	var at := [Vector2(70, 0), Vector2(-90, 40), Vector2(120, -60)]
	var s := _run(at, [])
	var P: Packs = s.heavy.packs
	var bad := []
	var n := 0
	for id in TestRoom.book():
		if not AbilityData.is_active(id) or (with_orb and AbilityData.element_of(id) < 0):
			continue
		for pattern: String in Packs.MUSTER:
			s.horde.count = 0
			for p: Vector2 in at:
				s.horde.dmg[T.dummy(s, p.x, p.y, 1.0e6)] = 0.0
			s.abilities.active.clear()
			s.abilities.give(s, id, 1)
			var f: Form = s.abilities.active[0]
			if with_orb:
				f.el2 = (f.el + 1) % Elements.COUNT
			P.muster.assign([pattern, pattern])
			P.pack = 0
			P.points = Packs.NEED
			s.heavy.enabled = true
			for k in 150:
				s.step({})
				if s.heavy.enabled and s.heavy.on and f.casts > 0:
					s.heavy.enabled = false        # this one strike; the Echo still comes
				if not s.heavy.on and not s.heavy.enabled and P.later.is_empty():
					break
			s.take_events()
			n += 1
			# several Schicksalsbaender on the same enemies feed each other until they fall, in the game as well (Bugs & Ideen)
			var two: int = P.twin(f).casts if with_orb else 0
			if f.casts + two < (1 if id == 119 else 3) or (with_orb and two < 1) or (s.horde.count != 3 and id != 636 and not (with_orb and P.twin(f).id == 636)) or s.horde.forced != -1:
				bad.append([id, pattern, f.casts, s.horde.count])
	T.check("packs: every ability casts in every pattern%s (%d)" % [", mixed with its second orb" if with_orb else "", n], bad.is_empty() and n > (180 if with_orb else 200), str(bad))

func test_damage() -> void:
	var s := _run([Vector2(60, 0)], [101])
	var L := _log(s, 110)
	T.check("packs: hits that land give charges", L.size() >= 2 and s.heavy.packs.points >= 1, str(s.heavy.packs.points))
	s.heavy.seq_break(s.time)
	T.check("packs: damage on her sets the running package back", s.heavy.packs.points == 0 and s.heavy.packs.step == 0)
	s.heavy.packs.points = Packs.NEED
	s.heavy.seq_break(s.time)
	T.check("packs: a full charge stays", s.heavy.packs.charged())
	# two runs with the same seed agree
	var h := []
	for k in 2:
		var r := _run([Vector2(60, 0), Vector2(200, 80)], [101, 672, 660])
		T.run(r, 900)
		h.append(r.state_hash())
	T.check("packs: two runs with the same seed agree", h[0] == h[1])

func test_off() -> void:
	var s := _run([Vector2(60, 0)], [101])
	T.check("packs: the game itself has none", T.quiet().heavy.packs == null)
	T.run(s, 200)
	Packs.put(s, false)
	s.take_events()
	var rel := 0
	for k in 300:
		s.step({})
		for ev in s.take_events():
			rel += 1 if ev["t"] == "ab_release" else 0
	T.check("packs: off again, the hits release the ready abilities as before", rel >= 2 and s.abilities.active[0].cooldown != 0.0, str(rel))

## What the list and the key H of the test room do while a blow runs.
func test_switch() -> void:
	var s := _run([Vector2(60, 0)], [101, 610, 660])
	s.step({})
	var old: Form = s.abilities.active[0]
	s.abilities.active[0] = Abilities.make(103)
	T.run(s, 40)
	T.check("packs: an ability taken off its place while she winds up is not thrown", old.casts == 0 and s.heavy.packs.step == 1 and s.horde.forced == -1, "%d %d" % [old.casts, s.heavy.packs.step])
	var room := TestRoom.new()
	var r := _run([Vector2(60, 0)], [101, 610, 660])
	T.run(r, 10)
	for k in 6:
		room.turn_packs(r)
		T.run(r, 25)
	var before: int = r.abilities.active[0].casts + r.abilities.active[1].casts + r.abilities.active[2].casts
	T.run(r, 200)
	T.check("packs: H in the middle of a blow, to and fro: she strikes and throws on", r.heavy.packs != null and r.horde.forced == -1
		and r.abilities.active[0].casts + r.abilities.active[1].casts + r.abilities.active[2].casts > before, str(before))
	r.set_class("mage")
	room.turn_packs(r)
	T.check("packs: H does nothing for the Arkanistin", r.heavy.packs != null and room.note != "", room.note)
	# the choice Nachhall also echoes what unfolds round her
	var e := _run([Vector2(60, 0)], [405], ["faecher", "faecher"], 9)
	var f: Form = e.abilities.active[0]
	f._flags["f_echo"] = true
	f._flags_rank = f.rank
	e.heavy.packs.points = Packs.NEED
	var most := 0
	for k in 120:
		e.step({})
		most = maxi(most, e.abilities.echoes.size())
		if most > 0:
			break
	T.check("packs: Nachhall echoes all three of a Faecher round her", most == 3, str(most))

func test_title() -> void:
	var cfg0: Dictionary = TestMenu.cfg.duplicate()
	TestMenu.cfg["mode"] = "room"
	TestMenu.cfg["klass"] = 0
	var off: Dictionary = TestMenu.change(5, 1).get("start", {}).get("opts", {})
	TestMenu.change(4, 1)
	var on: Dictionary = TestMenu.change(5, 1).get("start", {}).get("opts", {})
	TestMenu.cfg["klass"] = 1
	var mage: Dictionary = TestMenu.change(5, 1).get("start", {}).get("opts", {})
	T.check("packs: the title starts the Testraum with them, only for the Samurai", not off.has("hiebe") and on.has("hiebe") and on.has("build") and not mage.has("hiebe"), "%s %s %s" % [off, on, mage])
	TestMenu.cfg = cfg0
	TestMenu.message = ""

## The second orb colours the Ladungshieb (user 25.12.2026): [casts of the ability, casts of its second version] of one
## last strike of package p.
func _mixed(id: int, el2: int, pattern: String, p: int = 0) -> Array:
	var s := _run([Vector2(60, 0)], [id], [pattern, pattern])
	var f: Form = s.abilities.active[0]
	f.el2 = el2
	s.heavy.packs.pack = p
	s.heavy.packs.points = Packs.NEED
	for k in 260:
		s.step({})
		for ev in s.take_events():
			if ev["t"] == "ab_pack_burst":
				s.heavy.enabled = false
	var t := s.heavy.packs.twin(f)
	return [f.casts, 0 if t == null else t.casts, -1 if t == null else t.id]

func test_mixed() -> void:
	T.check("packs: Feuerball with ice, Faecher: Feuerball, Eisblume, Feuerball", _mixed(101, 1, "faecher") == [2, 1, 601], str(_mixed(101, 1, "faecher")))
	T.check("packs: Echo: the second one is the Eisblume", _mixed(101, 1, "echo") == [2, 1, 601], str(_mixed(101, 1, "echo")))
	T.check("packs: Rundum: by turns, no more throws than without the orb", _mixed(101, 1, "rundum") == [4, 4, 601] and _mixed(101, -1, "rundum") == [8, 0, -1], str(_mixed(101, 1, "rundum")))
	T.check("packs: in the finale the second version flies", _mixed(101, 1, "faecher", 2) == [0, 1, 601], str(_mixed(101, 1, "faecher", 2)))
	T.check("packs: a second orb of the same element mixes nothing in", _mixed(101, 0, "faecher") == [3, 0, -1], str(_mixed(101, 0, "faecher")))
	# the hits before throw the ability alone, and the orb sets nothing off by itself; with the Ladungshieb the two react
	var s := _run([Vector2(60, 0)], [101])
	var f: Form = s.abilities.active[0]
	f.el2 = 1
	var early := 0
	var late := 0
	var before := -1
	for k in 420:
		s.horde.hp[0] = 1.0e6
		s.step({})
		for ev in s.take_events():
			if ev["t"] == "ab_pack_burst" and before < 0:
				before = s.heavy.packs.twin(f).casts
			if ev["t"] == "rx_ignite":
				early += 1 if before < 0 else 0
				late += 1 if before >= 0 else 0
	T.check("packs: hits 1 to 3 throw the ability alone, fire and ice react with the Ladungshieb only", early == 0 and late >= 1 and before == 1, "%d %d %d" % [early, late, before])
	# another orb takes the place of the first; off again nothing of it stays, the orb does
	f.el2 = 2
	s.step({})
	T.check("packs: the second version is no ability of the build", s.abilities.find(602) == null and s.abilities.rank_of(602) == 0)
	T.check("packs: another orb, another version", s.heavy.packs.twin(f).id == 602 and s.heavy.packs.twins.size() == 1)
	Packs.put(s, false)
	T.check("packs: off again: no second version left, the orb stays in its socket", s.abilities.mix == null and s.abilities.twins().is_empty() and f.el2 == 2)
	test_every_ability(true)
	var h := []
	for k in 2:
		var r := _run([Vector2(60, 0), Vector2(200, 80)], [101, 672, 660])
		for n in 3:
			r.abilities.active[n].el2 = [1, 3, 5][n]
		T.run(r, 900)
		h.append(r.state_hash())
	T.check("packs: two runs with second orbs and the same seed agree", h[0] == h[1])

## The containers of the test room and what the menu says.
func test_mixed_menu() -> void:
	var s := _run([Vector2(60, 0)], [101])
	Packs.put(s, false)
	s.room = TestRoom.new()
	s.elements.orbs[3] = 4
	var had := Array(s.elements.orbs)
	Packs.put(s, true)
	s.step({"link": [0, 1]})
	s.step({})
	var f: Form = s.abilities.active[0]
	T.check("packs: in the test room every container holds an orb, also after one is spent", Array(s.elements.orbs).all(func(n): return n >= 1) and f.id == 101 and f.el2 == 1, str(s.elements.orbs))
	T.check("packs: the menu names the version that is mixed in", String(s.abilities.preview(f, 2)["text"]).contains("Donnerkeil"), String(s.abilities.preview(f, 2)["text"]))
	Packs.put(s, false)
	T.check("packs: off again the containers are as before", Array(s.elements.orbs) == had, str(s.elements.orbs))
	# from the title the prototype is on before the room is there
	var r := _run([Vector2(60, 0)], [101])
	r.elements.orbs[2] = 3
	had = Array(r.elements.orbs)
	r.room = TestRoom.new()
	r.step({})
	var filled := Array(r.elements.orbs).all(func(n): return n >= 1)
	Packs.put(r, false)
	T.check("packs: switched on before the room, the containers are as before as well", filled and Array(r.elements.orbs) == had, str(r.elements.orbs))
	T.check("packs: in the game the menu names the reaction as ever", String(s.abilities.preview(f, 2)["text"]).contains("Ueberladung"))
