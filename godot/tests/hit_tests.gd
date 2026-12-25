extends RefCounted
## Tests of K85 "Kugeln und Hits": the second socket of an active ability, the socket of her weapon, what a saved run
## keeps of them, the bar. How the hits of her weapon throw the abilities: packs_tests.gd. Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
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
	T.check("second orb: without one a hit sets nothing off", s.reactions.fired == 0)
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

## The socket of her weapon: the element of every package the class tree gives none.
func test_weapon_socket() -> void:
	var s: Sim = T.quiet()
	s.elements.interim = false
	var slot := Elements.weapon_slot()
	T.check("weapon socket: its place comes after the six of the abilities", slot == 6 and s.abilities.at_slot(slot) == null)
	T.check("weapon socket: without a charge nothing is linked", not s.elements.link(s, slot, 2) and s.elements.weapon_el == -1 and s.hit_element(0) == -1)
	s.elements.grant(s, 2)
	s.take_events()
	T.check("weapon socket: an orb goes in and its charge is spent", s.elements.link(s, slot, 2) and s.elements.weapon_el == 2 and s.elements.count(2) == 0 and T.events(s, "weapon_orb").size() == 1)
	T.check("weapon socket: every package the class tree gives no element carries it", range(3).all(func(p): return s.hit_element(p) == 2))
	s.elements.grant(s, 2)
	T.check("weapon socket: the element it holds it refuses, another takes its place", not s.elements.link(s, slot, 2) and s.elements.count(2) == 1)
	s.elements.grant(s, 4)
	s.elements.link(s, slot, 4)
	T.check("weapon socket: a new orb replaces the old one", s.elements.weapon_el == 4 and s.hit_element(1) == 4)
	# an element of the class tree comes first
	s.bank.owned[ElementBank.key("k_core", 0)] = true
	s.bank.active["k_core"] = 0
	T.check("weapon socket: a package with an element of the class tree keeps that one", s.hit_element(0) == 0 and s.hit_element(1) == 4)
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
