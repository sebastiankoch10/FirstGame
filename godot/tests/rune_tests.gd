extends RefCounted
## Tests of the runes (Runes, RuneWork; user 26.12.2026): what each of the fourteen does and that they work together;
## every active ability with every rune; the ability that protects her with the eight that fit it; the places over the
## run, the sockets by rank; the windows; how rarely runes come from elites, bosses and level-ups; the saved run; two
## runs with the same seed agree. Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	var part := ""                     # "part=<name>": only that one, for a quick look
	for a in OS.get_cmdline_user_args():
		if a.begins_with("part="):
			part = a.trim_prefix("part=")
	for t: Callable in [test_each, test_new, test_dodge, test_together, test_every_ability, test_guard, test_every_guard, test_places, test_offers, test_windows, test_loot, test_kept, test_grow, test_move, test_says, test_equip, test_growth, test_same]:
		if part == "" or part in String(t.get_method()):
			t.call()

const FORMS := [301, 401, 402, 403, 404, 405, 406, 407, 408, 409, 410, 501, 502, 503, 504, 505]       # the forms without an element

## A quiet run with these abilities ("id" -> runes) and dummies that never die.
func _run(at: Array, build: Dictionary, rank: int = 9, klass: String = "samurai") -> Sim:
	var s: Sim = T.quiet()
	s.set_class(klass)
	s.test_invulnerable = true
	s.time = 200.0
	s.blows.got = Blows.COUNT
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
	s.runes.work.throw(s, f, 0.0)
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
	T.check("runes: Salve sends three after another", salvo.size() == 3 and salvo[1]["at"] - salvo[0]["at"] == RuneWork.SALVE_GAP and salvo[2]["at"] - salvo[1]["at"] == RuneWork.SALVE_GAP,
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
		if s.runes.work.parts.size() == 1:
			shards = maxi(shards, s.runes.work.parts.values()[0].shards_n)
	split += s.take_events().filter(func(e): return e["t"] == "rune_split")
	T.check("runes: Splitter bursts who is hit into three small shots, each once a throw", shards >= 3 and split.size() >= 1 and split.size() <= 3, "%d %d" % [shards, split.size()])
	s = _run([Vector2(300, 0)], {101: ["spur"]})
	_one(s, 60, [])
	var P: FormRune = s.runes.work.parts.values()[0] if s.runes.work.parts.size() == 1 else null
	T.check("runes: Spur leaves spots of its element on the way", P != null and P.tracks_n >= 4 and P.el == 0, "%s" % [P])
	var i := T.dummy(s, 100, 0, 1.0e7) as int
	_one(s, 60, [])
	T.check("runes: who stands in the track is hurt", s.horde.hp[i] < 1.0e7)

## The runes of 26.12.2026, second round, on an attack: Sprung, Sog, Zuender, Riese, Blutrune, Schutzrune.
func test_new() -> void:
	# Sprung: from the one it hits it goes on to those behind, whom the ball itself does not reach
	var s := _run([Vector2(110, 0), Vector2(200, 60), Vector2(290, 0), Vector2(380, 60)], {101: ["sprung"]}, 1)
	_one(s, 120, [])
	T.check("runes: Sprung leaps on from enemy to enemy, three times", range(4).all(func(i): return s.horde.hp[i] < 1.0e7), str(range(4).map(func(i): return s.horde.hp[i])))
	# Sog
	s = _run([Vector2(150, 0), Vector2(240, 40), Vector2(230, -70)], {101: ["sog"]}, 1)
	var far := func(q: Sim) -> float: return U.pdist(q.horde.x[1], q.horde.y[1], q.horde.x[0], q.horde.y[0]) + U.pdist(q.horde.x[2], q.horde.y[2], q.horde.x[0], q.horde.y[0])
	var before: float = far.call(s)
	var pulled := _one(s, 60, ["rune_pull"])
	T.check("runes: Sog draws those round a hit together", pulled.size() >= 1 and pulled.size() <= RuneWork.PULL_MAX and far.call(s) < before - 60.0, "%d %.0f -> %.0f" % [pulled.size(), before, far.call(s)])
	# Zuender: who dies of it bursts and takes its neighbour along, once a throw
	s = _run([Vector2(120, 0), Vector2(120, 62)], {403: ["zuender"]}, 1)
	s.horde.hp[0] = 1.0
	var left: float = s.horde.hp[1]
	var id: int = s.horde.ids[1]
	# every event of the runes has its picture (26.12.2026: the filter of the effects swallowed all of them)
	T.check("runes: the effects let the events of the runes through", ["rune_set", "rune_back", "rune_split", "rune_pull", "rune_leap", "rune_extra",
		"rune_shell", "rune_shell_hit", "rune_blood", "rune_blast", "third_hit", "ab_cast"].all(func(t): return FxAbilities.mine(t)) and not FxAbilities.mine("hit"))
	var boom := _one(s, 60, ["rune_blast"])
	var plain := _run([Vector2(120, 0), Vector2(120, 62)], {403: []}, 1)
	plain.horde.hp[0] = 1.0
	var pid: int = plain.horde.ids[1]
	_one(plain, 60, [])
	T.check("runes: Zuender: who dies of the ability bursts and strikes who stands beside it", boom.size() == 1
		and left - s.horde.hp[s.horde.index_of(id)] > left - plain.horde.hp[plain.horde.index_of(pid)] + 5.0, str(boom))
	# Riese
	var v := RuneWork.giant(AbilityData.values(101, 5, 4.0))
	var u := AbilityData.values(101, 5, 4.0)
	T.check("runes: Riese makes it larger and heavier", T.near(v["radius"], u["radius"] * RuneWork.GIANT_R) and T.near(v["damage"], u["damage"] * RuneWork.GIANT) and T.near(v["cooldown"], u["cooldown"]))
	# Blutrune: a little, never more than its share of her life a second
	s = _run([Vector2(70, 0), Vector2(80, 30), Vector2(80, -30)], {101: ["blut"]})
	s.hero.hp = 40.0
	var was: float = s.hero.hp
	_go(s, 600, [])
	var got: float = s.hero.hp - was
	T.check("runes: the Blutrune heals her a little with its hits, never above its cap", got > 1.0 and got <= RuneWork.LEECH_S * s.hero.max_hp * 11.0, "%.1f of %.0f in ten seconds" % [got, s.hero.max_hp])
	# Schutzrune: a small shell that takes blows and goes when she no longer hits
	s = _run([Vector2(70, 0), Vector2(80, 30), Vector2(80, -30)], {101: ["schutz"]})
	_go(s, 400, [])
	var W := s.runes.work
	var most: float = RuneWork.SHELL_MAX * s.hero.max_hp
	var shell := W.shell
	T.check("runes: the Schutzrune gives a small shell, never above its cap", shell > 0.0 and shell <= most + 0.01, "%.1f of %.1f" % [shell, most])
	T.check("runes: it takes a blow first", T.near(W.absorb(s, shell * 0.5), 0.0) and T.near(W.shell, shell * 0.5) and T.near(W.absorb(s, shell), shell * 0.5) and T.near(W.shell, 0.0))
	W._harden(s, 0.05)
	s.horde.count = 0
	T.run(s, int(RuneWork.SHELL_S * 60.0) + 5)
	T.check("runes: without hits it is gone after three seconds", W.shell == 0.0)
	s.gear.worn["feet"] = {"slot": "feet", "rarity": 0, "ilvl": 9, "stats": {"dur_pct": 0.5}, "name": "Test", "order": ["dur_pct"]}
	s.gear.rebuild(s)
	W._harden(s, 0.05)
	T.check("runes: dur_pct of the equipment lets it last longer", T.near(W.shell_t, RuneWork.SHELL_S * 1.5))

## Ausweichen and Vergeltung throw the ability once more, not more often than their pause.
func test_dodge() -> void:
	for row in [["ausweichen", "a perfect dodge"], ["vergeltung", "a blow on her"]]:
		var s := _run([Vector2(400, 0)], {404: [row[0]], 101: []}, 1)
		s.blows.now = {}
		var f: Form = s.abilities.find(404)
		s.abilities.enabled = true
		var c := f.casts
		s.runes.work.extra(s, row[0])
		s.runes.work.step(s)
		T.check("runes: %s: %s throws the ability at once, the others stay" % [row[0], row[1]], f.casts == c + 1 and s.abilities.find(101).casts == 0, str(f.casts - c))
		s.runes.work.extra(s, row[0])
		s.runes.work.step(s)
		T.check("runes: %s: not again within its pause" % row[0], f.casts == c + 1)
		s.time += float(RuneWork.EXTRA[row[0]]) + 0.1
		s.runes.work.extra(s, row[0])
		s.runes.work.step(s)
		T.check("runes: %s: then it does" % row[0], f.casts == c + 2, str(f.casts - c))
	# in the game: a real blow and a real dodge ask for it
	var g := _run([Vector2(300, 0)], {404: ["vergeltung"]}, 1)
	g.test_invulnerable = false
	g.hero.receive(g, 5.0, 0.0, 0.0, 0.0)
	T.check("runes: a blow that strikes her asks for the Vergeltung", g.runes.work._asked == ["vergeltung"], str(g.runes.work._asked))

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
		if not r in QUIET:
			more[r] = snappedf(_damage([r]) / a, 0.01)
	T.check("runes: every rune of damage makes the ability stronger against a group, none more than three times", more.values().all(func(k): return k > 1.03 and k < 3.0), str(more))

const QUIET := ["ausweichen", "vergeltung", "blut", "schutz", "sog", "zuender"]      # their use is not the damage on dummies that never die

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

## Every active ability plain, with one rune and with all of them: it hurts, and nothing piles up. Only what the abilities do
## is stepped.
func test_every_ability() -> void:
	var ids: Array = []
	for id: int in FORMS:
		if AbilityData.is_active(id):
			ids.append(id)
			for el in ElementBank.COUNT:
				ids.append(Abilities.fassung(id, el))
	var weak: Array = []
	var many := 0
	var s := _run([Vector2(80, 0), Vector2(120, 60), Vector2(-90, 30), Vector2(20, -110), Vector2(160, 10)], {})
	var home := range(s.horde.count).map(func(i): return Vector2(s.horde.x[i], s.horde.y[i]))
	var k := 0
	for id in ids:
		var none := 0.0
		k += 1
		for r in [[], [Runes.ALL[k % Runes.ALL.size()]], Runes.ALL]:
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
				s.runes.work.throw(s, f, 0.0)
				for j in 100:
					s.time += U.DT
					s.abilities.step(s)
					s.runes.step(s)
					most = maxi(most, f.things.size() + s.runes.work._air.size() + s.runes.work._late.size() + (f.shots.size() if f is FormGeschoss else 0))
			s.take_events()
			many = maxi(many, most)
			var d: float = s.stats.amount(id, 0)
			if r.is_empty():
				none = d
			elif none > 0.0 and d <= none * 0.8 and not (r.size() == 1 and r[0] in QUIET):       # at the cap of what flies the oldest goes
				weak.append([id, r, roundf(none), roundf(d)])
			for p: FormRune in s.runes.work.parts.values():
				if p.shards_n > FormRune.SHARDS_MAX or p.tracks_n > FormRune.TRACKS_MAX or p.shards_n + p.tracks_n + p.leaps_n != p.things.size():
					weak.append([id, "count", p.shards_n, p.tracks_n, p.things.size()])
	T.check("runes: all %d active abilities take every rune and hurt no less with it" % ids.size(), weak.is_empty(), "%d: %s" % [weak.size(), weak])
	T.check("runes: with all of them nothing piles up", many < 300, str(many))

## What the eight runes do on the ability that protects her.
func test_guard() -> void:
	var s := _run([Vector2(400, 0)], {101: []}, 1)
	var g: Form = s.abilities.give(s, 302, 5)
	T.check("runes: eight of the fourteen fit the ability that protects her", Runes.ALL.filter(func(r): return Runes.fits(g, r)) == Array(Runes.GUARDING) and Runes.GUARDING.size() == 8)
	T.check("runes: the others cannot be put there", not s.runes.put(s, g, "faecher") and s.runes.put(s, g, "riese") and g.runes == ["riese"])
	T.check("runes: Riese makes its shell larger", T.near(g.values(s)["capacity"], AbilityData.passive(302, 5, s.hero.power)["capacity"] * RuneWork.GIANT, 0.6), str(g.values(s)["capacity"]))
	g.runes.assign(["zuender"])
	var i: int = T.dummy(s, 60.0, 0.0, 1.0)
	T.dummy(s, 100.0, 0.0, 1.0e6)
	s.take_events()
	s.horde.damage(s, i, 5.0, 0, 0.0)
	var booms := 0
	for k in 30:
		s.step({})
		booms += s.take_events().filter(func(e): return e["t"] == "rune_blast").size()
	T.check("runes: Zuender there: who falls near her bursts", booms == 1, str(booms))
	# one stands where three stood: with the numbers of the game it heals twice as much and takes a part of every hit
	var plain301: float = AbilityData.passive(301, 5, 2.0)["regen"]
	AbilityData.bare = false
	var one := _run([Vector2(2000, 0)], {}, 1)
	var none: float = one.abilities.taken_factor(one)
	one.abilities.give(one, 301, 5)
	var ward := AbilityData.ward(5)
	T.check("runes: the one ability that protects her heals twice as much and takes a part of every hit", none == 1.0 and ward > AbilityData.ward(1) and ward < 0.5
		and T.near(one.abilities.taken_factor(one), 1.0 - ward) and T.near(AbilityData.passive(301, 5, 2.0)["regen"], plain301 * AbilityData.GUARD_K), "%.2f" % ward)
	T.check("runes: what gives back a part of a hit never gives back all of it", AbilityData.passive(750, 9, 2.0)["share"] <= AbilityData.PART_MOST)
	var card: Array = one.abilities.passive[0].all_rows(2.0, 1, 2)
	T.check("runes: its card names the part it takes", String(card[-1][0]) == "Weniger Schaden" and card.size() <= 5, str(card))
	AbilityData.bare = true
	# the Lebenswaechter (504: heals) does it again at half strength with the Echo
	var h := _run([Vector2(2000, 0)], {}, 1)
	var w: Form = h.abilities.give(h, 301, 5)
	w.runes.assign(["echo"])
	h.hero.hp = 20.0
	w.heal(h, 10.0)
	var first: float = h.hero.hp - 20.0
	h.runes.work.healed(h, w, 0.0)
	for k in RuneWork.ECHO_WAIT + 2:
		h.runes.work.step(h)
	T.check("runes: Echo there: a heal comes again, half as strong, once", T.near(h.hero.hp - 20.0, first * 1.5, 0.3) , "%.2f after %.2f" % [h.hero.hp - 20.0, first])

## Every ability that protects her with all eight runes among enemies that strike: it runs, nothing piles up, and
## Ausweichen and Vergeltung let it work at once.
func test_every_guard() -> void:
	var bad: Array = []
	var n := 0
	for form_id: int in FORMS:
		if AbilityData.is_active(form_id):
			continue
		for id in [form_id] + range(ElementBank.COUNT).map(func(el): return Abilities.fassung(form_id, el)):
			var s := _run([Vector2(60, 0), Vector2(-70, 30), Vector2(30, -80)], {}, 9)
			s.test_invulnerable = false
			s.test_no_death = true
			var f: Form = s.abilities.give(s, id, 9)
			f.runes.assign(Runes.GUARDING)
			s.hero.hp = s.hero.max_hp * 0.4
			var most := 0
			for k in 240:
				if k % 60 == 30:
					s.hero.receive(s, 8.0, 0.0, 0.0, 0.0)
				if k % 60 == 50:
					s.runes.work.extra(s, "ausweichen")
				s.step({})
				s.take_events()
				most = maxi(most, s.runes.work._late.size() + f.things.size() + s.runes.work.pulls.size())
			n += 1
			if most > 160 or is_nan(s.hero.hp) or s.runes.work.shell > RuneWork.SHELL_MAX * s.hero.max_hp + 0.1:
				bad.append([id, most, s.hero.hp])
	T.check("runes: all %d abilities that protect her run with all eight runes" % n, n == 48 and bad.is_empty(), str(bad))

func test_places() -> void:
	T.check("runes: sockets at ranks 1, 3, 5, 7, 9", [1, 2, 3, 5, 7, 9].map(func(r): return Runes.sockets(r)) == [1, 1, 2, 3, 4, 5])
	var s: Sim = T.quiet()
	for id in [101, 103, 702]:
		s.abilities.learn(s, id)
	T.check("runes: three places from the start, no window asks for them later", s.abilities.active.size() == 2 and s.abilities.has_place(true) and not s.abilities.has_place(false))
	s.time = 1300.0
	s.blows.got = Blows.COUNT
	s.runes.step(s)
	T.check("runes: neither the clock nor a boss brings another place", s.progress.choice.is_empty() and s.abilities.learn(s, 104) and not s.abilities.learn(s, 118))

func test_offers() -> void:
	var s: Sim = T.quiet()
	for id in [101, 103, 702]:
		s.abilities.give(s, id, 1)
	var stones := {}
	for level in range(4, 61):
		stones[level] = s.offers(level, "levelup").filter(func(x): return x.get("type", "") == "rune").size()
	T.check("runes: every tenth level-up brings three runes, no other one", stones.keys().all(func(l): return stones[l] == (3 if l % Runes.EVERY_LEVEL == 0 else 0)), str(stones))
	s.abilities.give(s, 104, 9)
	for id in [101, 103, 702]:
		s.abilities.give(s, id, 9)
	var o := s.offers(41, "levelup")
	T.check("runes: with every rank reached the level-up brings runes", o.size() == 3 and o.all(func(x): return x.get("type", "") == "rune"), str(o))
	for f: Form in s.abilities.active + s.abilities.passive:
		f.runes.assign(Runes.ALL if f.active else Runes.GUARDING)
	o = s.offers(42, "levelup")
	T.check("runes: and when nothing is left the information card", o.size() == 1 and o[0]["id"] == Abilities.INFO, str(o))

func test_windows() -> void:
	var s: Sim = T.quiet()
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
	s.time = 150.0
	s.abilities.give(s, 101, 1)
	var drop := func(at: float) -> int:
		s.time = at
		s.pickups.list.clear()
		s.pickups.drop(s, s.hero.x + 300.0, s.hero.y, true)
		return s.pickups.list.filter(func(p): return p["kind"] == "rune").size()
	T.check("runes: an elite leaves one that lies there with its name, the next not within three minutes",
		[150.0, 160.0, 320.0, 331.0, 500.0, 512.0].map(drop) == [1, 0, 0, 1, 0, 1])
	T.check("runes: an elite never leaves what none of her abilities can take", Runes.NAMES.has(s.pickups.list[0]["rune"]) if s.pickups.list[0]["kind"] == "rune" else false)
	s.pickups.list.clear()
	s.runes.drop(s)
	T.check("runes: a boss leaves one of three", s.pickups.list.size() == 1 and s.pickups.list[0]["kind"] == "rune" and s.pickups.list[0]["choice"])
	s.hero.x = s.pickups.list[0]["x"]
	s.hero.y = s.pickups.list[0]["y"]
	T.run(s, 1)
	T.check("runes: picked up it opens the choice", s.progress.choice.size() == 3 and s.progress.choice.all(func(c): return c["type"] == "rune") and s.progress.choice_source == "rune", str(s.progress.choice.size()))

## The saved run keeps the runes, the rows and a rune whose window is open.
func test_kept() -> void:
	var s: Sim = T.quiet()
	s.time = 200.0
	s.abilities.give(s, 101, 5).runes.assign(["faecher", "echo"])
	s.abilities.give(s, 302, 3).runes.assign(["riese"])
	s.runes.elite_at = 170.0
	s.runes.set_n = 3
	var keep := func(q: Sim) -> Sim:
		var D: Dictionary = JSON.parse_string(JSON.stringify(RunSave.capture(q)))
		var r: Sim = T.quiet()
		RunSave.early(r, D)
		RunSave.restore(r, D)
		return r
	var k: Sim = keep.call(s)
	T.check("runes: a saved run brings the runes back", k.abilities.find(101).runes == ["faecher", "echo"] and k.abilities.find(302).runes == ["riese"]
		and T.near(k.runes.elite_at, 170.0) and k.runes.set_n == 3, str(k.abilities.state()))
	var old: Dictionary = JSON.parse_string(JSON.stringify(RunSave.capture(s)))
	var row: Array = old["ab"]["active"][0]
	for id in [103, 104, 118]:             # saved while there were four places
		var more := row.duplicate(true)
		more[0] = id
		old["ab"]["active"].append(more)
	var four: Sim = T.quiet()
	RunSave.early(four, old)
	RunSave.restore(four, old)
	T.check("runes: a run saved with four active ones goes on with the first three", four.abilities.active.map(func(f): return f.id) == [101, 103, 104], str(four.abilities.active.map(func(f): return f.id)))
	s.runes.pick_up(s, {"rune": "salve"})
	k = keep.call(s)
	T.check("runes: a found one whose window was open lies before her again", k.pickups.list.any(func(p): return p["kind"] == "rune" and p["rune"] == "salve"), str(k.pickups.list))
	s.progress.close(s)
	s.runes.pick_up(s, {"rune": "", "choice": true})
	k = keep.call(s)
	T.check("runes: that of a boss too", k.pickups.list.any(func(p): return p["kind"] == "rune" and p.get("choice", false)), str(k.pickups.list))
	var D: Dictionary = RunSave.capture(s)
	D["v"] = 1
	T.check("runes: a run saved before there were runes cannot be continued", not RunSave.valid(D))

func test_grow() -> void:
	for m in [10, 20]:
		var n := 0
		var ok := true
		for k in 6:                    # by chance: six of them together
			var s: Sim = T.quiet(k + 1)
			s.time = m * 60.0
			s.runes.grow(s, m)
			ok = ok and s.abilities.active.size() == 3 and s.abilities.passive.size() == 1
			for f: Form in s.abilities.active + s.abilities.passive:
				n += f.runes.size()
				ok = ok and f.runes.size() <= Runes.sockets(f.rank)
		T.check("runes: a run from minute %d has its abilities and runes" % m, ok and n >= 6 * 4, "%d runes in six" % n)

## Runes move from one ability to another (user 26.12.2026): into a free socket, or two change places.
func test_move() -> void:
	var s: Sim = T.quiet()
	var A: Abilities = s.abilities
	var a: Form = A.give(s, 101, 5)            # three sockets
	var b: Form = A.give(s, 103, 1)            # one
	var g: Form = A.give(s, 302, 3)            # two, it protects her
	a.runes.assign(["faecher", "echo"])
	T.check("runes: a rune moves into a free socket of another ability", s.runes.move(a, b, "echo") and a.runes == ["faecher"] and b.runes == ["echo"])
	T.check("runes: with no socket free it does not, and nothing changes", not s.runes.move(a, b, "faecher") and Runes.bar(a, b, "faecher").begins_with("Dort ist kein Platz frei") and a.runes == ["faecher"] and b.runes == ["echo"])
	T.check("runes: on another rune both change places", s.runes.move(a, b, "faecher", "echo") and a.runes == ["echo"] and b.runes == ["faecher"])
	T.check("runes: a rune of direction does not go into what protects her, also not by a trade", not s.runes.move(b, g, "faecher") and Runes.bar(b, g, "faecher").contains("nur in angreifende"))
	T.check("runes: one that fits both does", s.runes.move(a, g, "echo") and g.runes == ["echo"] and a.runes.is_empty())
	a.runes.assign(["echo", "blut"])
	T.check("runes: never the same one twice in an ability", not s.runes.move(a, g, "echo") and s.runes.move(a, g, "blut") and g.runes == ["echo", "blut"] and a.runes == ["echo"])
	b.runes.assign(["schutz"])
	g.runes.assign(["schutz", "blut"])
	T.check("runes: a trade that would double one is refused", Runes.bar(b, g, "schutz", "blut") != "" and b.runes == ["schutz"] and g.runes == ["schutz", "blut"])
	T.check("runes: not onto its own ability", not s.runes.move(b, b, "schutz"))

## Before and after (user 26.12.2026): every rune changes at least one value the window shows, on every ability it fits.
func test_says() -> void:
	var s: Sim = T.quiet()
	var bad: Array = []
	for id in Abilities.pool():
		var f := Abilities.make(id)
		f.rank = 9
		for r in Runes.ALL:
			if Runes.fits(f, r) and RuneWindow.changes(s, f, [], [r]).is_empty():
				bad.append([f.title(), r])
	T.check("runes: the window names what each rune changes, on all 112 abilities", bad.is_empty(), str(bad.slice(0, 5)))
	var f := Abilities.make(101)
	f.rank = 5
	var dmg: float = AbilityData.values(101, 5, s.hero.power)["damage"]
	var c := RuneWindow.changes(s, f, ["faecher"], ["faecher", "salve"])
	T.check("runes: a Salve says three times half the damage", c.size() == 1 and c[0][0] == "Schaden" and c[0][2] == "3 x %d" % roundi(dmg * 0.5), str(c))
	var o := RuneWindow.changes(s, f, ["echo"], ["riese"])
	T.check("runes: what a rune written over took away is marked as lost", o.any(func(row): return row[0] == "Kommt zurueck" and row[3]) and o.any(func(row): return row[0] == "Groesse" and not row[3]), str(o))

## The heroine of the boss test: the same one every time, her runes in sockets she has and only where they fit.
func test_equip() -> void:
	var last := -1
	for m in [5, 10, 15, 20, 25, 30]:
		var s: Sim = T.quiet()
		s.runes.equip(s, m)
		var all: Array = s.abilities.active + s.abilities.passive
		var n := 0
		var ok := true
		for f: Form in all:
			n += f.runes.size()
			ok = ok and f.runes.size() <= Runes.sockets(f.rank) and f.runes.all(func(r): return Runes.fits(f, r))
		T.check("runes: the test heroine of minute %d" % m, ok and n > last and s.abilities.passive.size() == 1 and s.abilities.active.size() == Runes.SPELLS,
			"%s, %d runes" % [all.map(func(f): return "%s %d" % [f.title(), f.rank]), n])
		last = n - 1 if m >= 25 else n

## The runes come slowly enough that the build still grows late: what lies on the ground in thirty minutes alone does not
## fill the 20 sockets of every rank at 9.
func test_growth() -> void:
	T.check("runes: about twenty are found in a run, fewer than there are sockets", Runes.found_by(30) >= 16 and Runes.found_by(30) <= 22 and Runes.found_by(10) >= 4, "%d by minute 30" % Runes.found_by(30))

func test_same() -> void:
	var out: Array = []
	for k in 2:
		var s := Sim.new(Campaign.DEFAULT, 7)
		s.test_no_death = true
		s.time = 150.0
		var bot := Bot.new()
		var steps := 0
		while s.time < 215.0 and steps < 60 * 120:
			s.step(bot.input(s))
			s.take_events()
			steps += 1
		out.append([s.state_hash(), s.abilities.active.map(func(f): return [f.title(), f.rank, f.runes]), s.time])
	T.check("runes: two runs with the same seed agree", out[0] == out[1], str(out))
	T.check("runes: the bot plays past minute 3 and has several abilities", (out[0][1] as Array).size() >= 2, str(out[0]))
