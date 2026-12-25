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
	test_contact()
	test_behind()
	test_joint()
	test_sockets()
	test_second_orb()
	test_weapon_socket()
	test_kept()
	test_bar()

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

## An enemy comes into reach of her weapon while an ability stands ready: it leaves with the first hit, not before it
## (after the picture check of 24.12.2026: the first volley came ahead of the staff).
func test_contact() -> void:
	for klass in ["mage", "samurai"]:
		var near := 300.0 if klass == "mage" else 60.0
		var s := _run(klass, 2000.0, [101])
		var far := _log(s, 90, 2000.0)
		var L := _log(s, 120, near)
		var first: int = L[101][0] if not L[101].is_empty() else -1
		T.check("contact: %s, an enemy comes into reach of her weapon: the ready ability leaves with the first hit, not before" % klass,
			far[101].is_empty() and first > 0 and L["hit"].has(first) and L["hit"][0] == first, "%s hits %s" % [str(L[101]), str(L["hit"])])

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

# ---------------------------------------------------------------- the sockets

## A quiet run, her blade resting, with this active ability alone.
func _alone(id: int, rank: int = 1) -> Sim:
	var s: Sim = T.quiet()
	s.heavy.enabled = false
	s.elements.interim = false
	s.abilities.give(s, id, rank)
	s.take_events()
	return s

func test_sockets() -> void:
	var s := _alone(401)
	var A: Abilities = s.abilities
	var f: Form = A.find(401)
	T.check("sockets: an active ability has two, a passive one has one", Abilities.sockets(f) == 2 and Abilities.sockets(Abilities.make(501)) == 1)
	T.check("sockets: without an element the orb goes into the first, the second stays shut", A.socket_for(f, 0) == 0 and not A.can_take(f, 1, 1))
	var fire: Form = A.give_element(s, f, 0)
	T.check("sockets: the first orb makes it the Fassung of its form (Feuerball), the second socket is empty", fire != null and fire.id == 101 and fire.el == 0 and fire.el2 == -1)
	T.check("sockets: the next orb goes into the second socket, of another element or the same", A.socket_for(fire, 1) == 1 and A.socket_for(fire, 0) == 1 and A.can_take(fire, 0) and A.can_take(fire, 1))
	var pv := A.preview(fire, 1)
	T.check("sockets: the preview of the second orb names the reaction and keeps the ability", pv["socket"] == 1 and pv["id"] == 101 and pv["react"] == String(Reactions.pair(0, 1)["name"]) and not pv["same"] and pv["old"] == -1, str(pv))
	var pv_same := A.preview(fire, 0)
	T.check("sockets: the preview of a second orb of its own element names the stronger hits", pv_same["socket"] == 1 and pv_same["same"] and String(pv_same["text"]).contains("25 %"), str(pv_same))
	s.take_events()
	var same: Form = A.give_element(s, fire, 1)
	var ev: Array = T.events(s, "ab_socket")
	T.check("sockets: the second orb stays with the ability (no new one), and it is reported", same == fire and fire.id == 101 and fire.el2 == 1 and ev.size() == 1 and ev[0]["el2"] == 1 and ev[0]["react"] == pv["react"] and not ev[0]["same"], str(ev))
	T.check("sockets: with both filled a new orb takes the place of the second; the one it holds it refuses there", A.socket_for(fire, 2) == 1 and not A.can_take(fire, 1, 1) and A.socket_for(fire, 1) == 0)
	var forged: Form = A.give_element(s, fire, 3, 0)
	T.check("sockets: a new orb in the first socket reforges the ability and the second orb stays", forged != null and forged.el == 3 and forged.el2 == 1 and forged.key == fire.key and A.active[0] == forged)
	# a card with an element brings its orb along: the first socket is filled
	var c := _alone(101)
	T.check("sockets: a card with an element has its first socket filled, the next orb is its second", A.socket_for(c.abilities.find(101), 4) == 1)
	# passive abilities keep their one socket
	var p := _alone(501)
	var pf: Form = p.abilities.passive[0]
	var pel: Form = p.abilities.give_element(p, pf, 0)
	T.check("sockets: a passive ability takes one orb; a second socket it has not", pel != null and pel.el == 0 and pel.el2 == -1 and not p.abilities.can_take(pel, 1, 1) and not p.abilities.can_take(pel, 0)
		and p.abilities.socket_for(pel, 1) == 0)
	# the drag menu: a charge is spent, the socket may be named
	var d := _alone(101)
	d.elements.grant(d, 1)
	d.elements.grant(d, 2)
	T.check("sockets: linking spends the charge and fills the second socket", d.elements.link(d, 0, 1) and d.abilities.find(101).el2 == 1 and d.elements.count(1) == 0)
	d.step({"link": [0, 2, 0]})
	T.check("sockets: the menu may name the socket: the first reforges (Feuerball with lightning), the second orb stays", d.abilities.active[0].el == 2 and d.abilities.active[0].el2 == 1 and d.elements.count(2) == 0)

## The orb in the second socket: another element sets the reaction of the two off, the same one makes the hits stronger.
func test_second_orb() -> void:
	var s := _alone(101)
	var f: Form = s.abilities.find(101)
	var i: int = T.dummy(s, 120.0, 0.0)
	s.horde.dmg[i] = 0.0
	f.dmg(s, i, 100.0, 0.0)
	var plain: float = 100000.0 - s.horde.hp[i]
	T.check("second orb: without one a hit leaves its state and sets nothing off", s.reactions.fired == 0 and s.horde.rx_el[i] == 0)
	# another element
	s = _alone(101)
	f = s.abilities.find(101)
	f.el2 = 1
	i = T.dummy(s, 120.0, 0.0)
	s.horde.dmg[i] = 0.0
	f.dmg(s, i, 100.0, 0.0)
	var k := Reactions.key(0, 1)
	T.run(s, 20)
	T.check("second orb: with ice in its second socket the first hit of the Feuerball sets Feuer and Eis off by itself", int(s.reactions.seen.get(k, 0)) == 1, str(s.reactions.seen))
	T.run(s, 30)
	f.dmg(s, i, 100.0, 0.0)
	T.run(s, 20)
	T.check("second orb: the same enemy reacts at most every 1.5 s", int(s.reactions.seen.get(k, 0)) == 1)
	T.run(s, 40)
	f.dmg(s, i, 100.0, 0.0)
	T.run(s, 20)
	T.check("second orb: after that the next hit sets it off again", int(s.reactions.seen.get(k, 0)) == 2, str(s.reactions.seen))
	var j: int = T.dummy(s, 420.0, 300.0)
	s.horde.dmg[j] = 0.0
	f.dmg(s, j, 100.0, 0.0)
	T.run(s, 20)
	T.check("second orb: another enemy reacts on its own clock", int(s.reactions.seen.get(k, 0)) == 3, str(s.reactions.seen))
	# the same element
	s = _alone(101)
	f = s.abilities.find(101)
	f.el2 = 0
	i = T.dummy(s, 120.0, 0.0)
	s.horde.dmg[i] = 0.0
	f.dmg(s, i, 100.0, 0.0)
	var more: float = 100000.0 - s.horde.hp[i]
	T.check("second orb: two orbs of fire: the hit does a quarter more and sets nothing off", plain > 0.0 and absf(more / plain - Abilities.SAME_MORE) < 0.02 and s.reactions.fired == 0, "%f %f" % [plain, more])

## The socket of her weapon: the element of every hit the talents give none.
func test_weapon_socket() -> void:
	var s: Sim = T.quiet()
	s.elements.interim = false
	var slot := Elements.weapon_slot()
	T.check("weapon socket: its place comes after the six of the abilities", slot == 6 and s.abilities.at_slot(slot) == null)
	T.check("weapon socket: without a charge nothing is linked", not s.elements.link(s, slot, 2) and s.elements.weapon_el == -1 and s.hit_element(1) == -1)
	s.elements.grant(s, 2)
	s.take_events()
	T.check("weapon socket: an orb goes in and its charge is spent", s.elements.link(s, slot, 2) and s.elements.weapon_el == 2 and s.elements.count(2) == 0 and T.events(s, "weapon_orb").size() == 1)
	s.talents.force_hits(s, 9)
	T.check("weapon socket: every hit the talents give no element carries it", s.hit_element(1) == 2 and s.hit_element(5) == 2 and s.hit_element(9) == 2 and s.weapon_elements() == [2])
	s.elements.grant(s, 2)
	T.check("weapon socket: the element it holds it refuses, another takes its place", not s.elements.link(s, slot, 2) and s.elements.count(2) == 1)
	s.elements.grant(s, 4)
	s.elements.link(s, slot, 4)
	T.check("weapon socket: a new orb replaces the old one", s.elements.weapon_el == 4 and s.hit_element(2) == 4)
	# an element of the talents comes first
	s.bank.owned["k_core"] = {0: true}
	s.bank.active["k_core"] = 0
	T.check("weapon socket: a hit with an element of the talents keeps that one", s.hit_element(1) == (0 if s.bank.active_of("k_core") == 0 else 4) and s.hit_element(4) == 4)
	# her hits carry it: the lightning of the Sturmkern on a hit
	var w := _run("samurai", 60.0, [])
	w.elements.weapon_el = 2
	var got := -9
	for n in 120:
		w.horde.x[0] = w.hero.x + 60.0
		w.step({})
		for ev in w.take_events():
			if ev["t"] == "heavy_swing" and got == -9:
				got = int(ev["el"])
	T.check("weapon socket: her blow carries the element of the orb", got == 2, str(got))

## A saved run keeps the orbs in their sockets; the bot uses the second sockets and her weapon.
func test_kept() -> void:
	var s := _alone(101, 3)
	s.abilities.find(101).el2 = 4
	s.elements.weapon_el = 5
	var D: Dictionary = RunSave.capture(s)
	var r: Sim = T.quiet()
	RunSave.early(r, D)
	RunSave.restore(r, D)
	var f: Form = r.abilities.find(101)
	T.check("kept: a saved run brings back the orb in the second socket and the one in her weapon", f != null and f.el2 == 4 and r.elements.weapon_el == 5)
	var b := _alone(101)
	b.elements.grant(b, 1)
	b.elements.grant(b, 2)
	var bot := Bot.new()
	var l1: Array = bot._link(b)
	T.check("kept: the bot puts a waiting charge into the empty second socket first", l1.size() == 3 and l1[0] == 0 and l1[2] == 1, str(l1))
	b.abilities.find(101).el2 = 3
	var l2: Array = bot._link(b)
	T.check("kept: then into her weapon, then it keeps the charge", l2.size() == 2 and l2[0] == Elements.weapon_slot(), str(l2))
	b.elements.weapon_el = 6
	T.check("kept: with every socket filled the bot keeps its charges", bot._link(b).is_empty())
	# the start option of pictures and films: "101:3+1" is the fireball of rank 3 with ice in its second socket
	var o: Sim = T.quiet()
	o.abilities.start_with(o, "101:3+1,103:2+2,404+1")
	var o1: Form = o.abilities.find(101)
	var o2: Form = o.abilities.find(103)
	var o3: Form = o.abilities.find(404)
	T.check("kept: a start build names the orb of the second socket", o1 != null and o1.rank == 3 and o1.el2 == 1 and o2 != null and o2.el2 == o2.el)
	T.check("kept: a passive ability takes none there", o3 != null and o3.el2 == -1)
	var pv: Dictionary = o.abilities.preview(o1, 2, 1)
	T.check("kept: the preview writes its seconds with a comma", String(pv.get("text", "")).contains("1,5 s") and not String(pv.get("text", "")).contains("1.5"), String(pv.get("text", "")))

## The bar (user 25.12.2026): the active abilities below, the passive ones above, her hits at the side, the containers as
## a rosette; the menu of the orbs keeps the same order.
func test_bar() -> void:
	var R: Array = []
	for g in 2:
		for i in 3:
			R.append(Hud.place(g, i))
	R.append(Rect2(Hud.HITS - Vector2(Hud.SIZE, Hud.SIZE) * 0.5, Vector2(Hud.SIZE, Hud.SIZE)))
	T.check("bar: six places and the one of her hits lie in the plate, none over another", _apart(R) and R.all(func(r): return Hud.PLATE.encloses(r)))
	T.check("bar: the passive places stand above the active ones and are smaller", (R[3] as Rect2).end.y < (R[0] as Rect2).position.y and (R[3] as Rect2).size.x < (R[0] as Rect2).size.x)
	var ok := true
	for a in Elements.COUNT:
		ok = ok and Hud.orb_at(Hud.orb_pos(a)) == a and Hud.orb_pos(a).distance_to(Vector2(Hud.EX, Hud.EY)) + Hud.ORB_R <= Hud.GLOBE_R
		for b in a:
			ok = ok and Hud.orb_pos(a).distance_to(Hud.orb_pos(b)) >= Hud.ORB_R * 2.0
	T.check("bar: the seven containers fill their frame without touching, each is found under the pointer", ok)
	var scr := Screens.new()
	var M: Array = scr._slot_rects()
	var pan: Rect2 = scr._slot_panel()
	T.check("bar: the menu of the orbs has the same order (passive above active, the weapon at the side)", _apart(M) and M.size() == 7
		and (M[3] as Rect2).end.y < (M[0] as Rect2).position.y and (M[3] as Rect2).position.x == (M[0] as Rect2).position.x
		and (M[6] as Rect2).position.x > (M[2] as Rect2).end.x and M.all(func(r): return pan.encloses(r)))
	T.check("bar: the menu ends above the plate", pan.end.y < Hud.PLATE.position.y)
	scr.free()

func _apart(R: Array) -> bool:
	for a in R.size():
		for b in a:
			if (R[a] as Rect2).intersects(R[b]):
				return false
	return true
