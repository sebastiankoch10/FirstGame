extends RefCounted
## Tests of the element orbs, the drag menu's link and the chest (K81 package 2): scripts/elements (element_orb_*),
## scripts/forms (fm_give, fm_can_take, fm_preview), scripts/element_drag (edrag_link) and run_pickups (the chest).
## Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_charges()
	test_give()
	test_link()
	test_orb_source()
	test_chest()
	test_bot()

func test_charges() -> void:
	var s: Sim = T.quiet()
	var E := s.elements
	T.check("elements: a run starts with seven empty containers", E.orbs.size() == 7 and E.full().is_empty())
	E.grant(s, 2)
	E.grant(s, 2)
	E.grant(s, 5)
	var ev: Array = T.events(s, "orb_grant")
	T.check("elements: an orb gives its container a charge, charges add up", E.count(2) == 2 and E.count(5) == 1 and E.full() == [2, 5] and ev.size() == 3 and ev[0]["name"] == "Blitz",
		str(E.orbs))
	T.check("elements: a container with a charge is full and glows", T.near(E.fill(2), 1.0) and E.pulse[2] > 0.99)
	T.check("elements: spending takes one charge, the last one empties the container slowly", E.spend(5) and E.count(5) == 0 and T.near(E.fill(5), 1.0) and not E.spend(5))
	T.run(s, 21)
	T.check("elements: the emptied container sinks in 0.7 s", E.fill(5) > 0.0 and E.fill(5) < 0.5)
	T.run(s, 30)
	T.check("elements: then it is empty", T.near(E.fill(5), 0.0))
	var seen := {}
	var a := Elements.new()
	var b := Elements.new()
	a.setup(4)
	b.setup(4)
	var same := true
	for k in 700:
		var r := a.roll()
		seen[r] = int(seen.get(r, 0)) + 1
		same = same and r == b.roll()
	var even := seen.size() == 7
	for el in seen:
		even = even and int(seen[el]) > 60 and int(seen[el]) < 140
	T.check("elements: the element of a boss orb is any of the seven alike, the same for the same seed", even and same, str(seen))

func test_give() -> void:
	var s: Sim = T.quiet()
	var A := s.abilities
	A.give(s, 401, 4)
	A.give(s, 405, 2)
	A.give(s, 502, 3)
	var f := A.find(401)
	f.cooldown = 12.0
	T.check("give: the neutral form takes every element", A.can_take(f, 0) and A.can_take(f, 6))
	var pv := A.preview(f, 0)
	T.check("give: the preview shows the Fassung and no element lost", pv["id"] == 101 and pv["title"] == "Feuerball" and pv["old"] == -1 and pv["form"] == "Spuerklinge", str(pv))
	var nf := A.give_element(s, f, 0)
	T.check("give: Spuerklinge with fire becomes the Feuerball in its place, the rank stays", nf != null and A.active[0] == nf and nf.id == 101 and nf.rank == 4 and A.find(401) == null)
	T.check("give: the running cooldown never grows", nf.cooldown <= 12.0, str(nf.cooldown))
	var ev: Array = T.events(s, "ab_element")
	T.check("give: the link is reported", ev.size() == 1 and ev[0]["title"] == "Feuerball" and ev[0]["el"] == 0 and ev[0]["old"] == -1)
	T.check("give: the first socket does not take the element it carries", not A.can_take(nf, 0, 0))
	var pv2 := A.preview(nf, 1, 0)
	var nf2 := A.give_element(s, nf, 1, 0)
	T.check("give: another element replaces the old one: the Feuerball with ice becomes the Eisblume", pv2["old"] == 0 and nf2 != null and nf2.id == 601 and nf2.rank == 4 and nf2.el == 1)
	var shell := A.give_element(s, A.find(502), 4)
	T.check("give: a passive form too: Eisenhuelle with earth becomes the Bollwerk in its place", shell != null and A.passive[0] == shell and shell.id == 310 and shell.rank == 3)
	var nova := A.give_element(s, A.find(405), 1)
	T.check("give: Klingenkranz with ice is the Frostnova", nova != null and nova.id == 104 and A.active[1] == nova and nova.rank == 2)
	# what the level-up offers afterwards is what the forms are now
	var only := true
	for k in 40:
		for o in A.offers(12):
			only = only and o["id"] != 401 and o["id"] != 405 and o["id"] != 502
	T.check("give: the offer goes on with the new abilities, never the old form", only)

func test_link() -> void:
	var s: Sim = T.quiet()
	s.abilities.give(s, 403, 2)
	s.abilities.give(s, 503, 1)
	s.elements.grant(s, 3)
	s.step({"link": [3, 3]})
	T.check("link: an element goes to a place of the bar and spends a charge", s.abilities.at_slot(3) != null and s.abilities.at_slot(3).id == 305 and s.elements.count(3) == 0,
		str(s.abilities.state()))
	s.step({"link": [0, 3]})
	T.check("link: without a charge nothing happens", s.abilities.at_slot(0).id == 403)
	s.elements.grant(s, 6)
	s.step({"link": [1, 6]})
	T.check("link: an empty place takes nothing and the charge stays", s.elements.count(6) == 1)
	T.check("link: the places of the bar: 0-2 active, 3-5 passive", s.abilities.at_slot(0).id == 403 and s.abilities.at_slot(2) == null and s.abilities.at_slot(3).id == 305 and s.abilities.at_slot(4) == null)

func test_orb_source() -> void:
	var s: Sim = T.quiet()
	s.time = 298.0
	T.run(s, 60)
	T.check("orb source: nothing before minute 5", s.pickups.list.is_empty() and s.elements.next_orb == 300.0)
	T.run(s, 70)
	var orbs: Array = []
	for p in s.pickups.list:
		if p["kind"] == "orb":
			orbs.append(p)
	T.check("orb source: at minute 5 an orb falls beside her (interim until the bosses stand)", orbs.size() == 1 and U.pdist(orbs[0]["x"], orbs[0]["y"], s.hero.x, s.hero.y) <= Elements.ORB_NEAR + 1.0
		and s.map.blocked(orbs[0]["x"], orbs[0]["y"], 20.0) == false, str(orbs))
	var el: int = orbs[0]["el"]
	s.hero.x = orbs[0]["x"]
	s.hero.y = orbs[0]["y"] + 6.0
	T.run(s, 2)
	T.check("orb source: touched, the orb gives its container a charge", s.elements.count(el) == 1 and s.pickups.list.is_empty())
	var s2: Sim = T.quiet()
	s2.time = 1490.0
	T.run_time(s2, 320.0)
	var left := s2.pickups.list.filter(func(p): return p["kind"] == "orb").size()
	T.check("orb source: the last orb falls at minute 25, none at the end of the run", s2.over and left == 1, "orbs %d" % left)

func test_chest() -> void:
	var s: Sim = T.quiet()
	s.pickups.drop(s, s.hero.x + 120.0, s.hero.y, true)
	var chests := s.pickups.list.filter(func(p): return p["kind"] == "chest")
	T.check("chest: an elite leaves a chest", chests.size() == 1 and s.pickups.dropped["chest"] == 1)
	s.pickups.drop(s, s.hero.x + 200.0, s.hero.y, true)
	T.check("chest: at most one a minute, else a small pickup", s.pickups.list.filter(func(p): return p["kind"] == "chest").size() == 1 and s.pickups.list.size() == 2)
	s.hero.x = chests[0]["x"]
	s.hero.y = chests[0]["y"] + 6.0
	var level := s.progress.level
	T.run(s, 2)
	var P := s.progress
	T.check("chest: touched, it opens a free choice like a level-up", P.choice.size() == 3 and P.choice_source == "chest" and P.level == level and s.pickups.taken["chest"] == 1)
	T.check("chest: no draw at a chest", not P.can_reroll())
	T.run(s, 21)
	s.step({"choose": 0})
	T.check("chest: the card taken is learned, no wait for the next level-up", P.choice.is_empty() and (s.abilities.active.size() + s.abilities.passive.size()) == 1 and P.next_level_time <= s.time)

func test_bot() -> void:
	var s: Sim = T.quiet()
	s.abilities.give(s, 401, 1)
	s.abilities.give(s, 501, 1)
	s.elements.grant(s, 4)
	var bot := Bot.new()
	s.step(bot.input(s))
	T.check("bot: she gives a charge to the first ability without an element", s.abilities.at_slot(0).id == 604 and s.elements.count(4) == 0, str(s.abilities.state()))
