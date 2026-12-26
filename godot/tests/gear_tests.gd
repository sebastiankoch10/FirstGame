extends RefCounted
## Tests of the equipment (K81 package 4, scripts/sim/gear.gd, scripts/ui/gear_window.gd; scripts/equipment and
## scripts/equipment_ui of the GameMaker version): its stream of numbers, new pieces with their values and names, the
## rarity of a find, the item level, picking up and the rules of the swap, a full backpack, the finds of the bosses,
## what every value does in the run, the changes of the window (none loses or doubles a piece), the tooltip, keeping
## it, and the geometry of the window. Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_rng()
	test_generate()
	test_rarity()
	test_item_level()
	test_receive()
	test_full()
	test_boss_drop()
	test_pickup()
	test_area_cdr()
	test_extra()
	test_damage()
	test_heal()
	test_weapons()
	test_transactions()
	test_tooltip()
	test_keep()
	test_window()
	test_sort()

## A piece with exactly these values, worn in its place.
func _wear(s: Sim, slot: String, stats: Dictionary, rarity: int = 0) -> Dictionary:
	var it := {"slot": slot, "rarity": rarity, "ilvl": 9, "stats": stats, "name": "Test", "order": stats.keys()}
	s.gear.worn[slot] = it
	s.gear.rebuild(s)
	return it

func _piece(slot: String, stats: Dictionary, rarity: int = 0) -> Dictionary:
	return {"slot": slot, "rarity": rarity, "ilvl": 9, "stats": stats, "name": "Stueck", "order": stats.keys()}

func _gear(seed_value: int = 1) -> Gear:
	var g := Gear.new()
	g.setup(seed_value)
	return g

func test_rng() -> void:
	var g := _gear(7)
	var s0 := g.seed
	var a := g.rng()
	T.check("gear: its own stream of numbers (Park-Miller 16807, equipment_rng)", g.seed == (s0 * 16807) % 2147483647 and T.near(a, float(g.seed) / 2147483647.0, 1e-9))
	var g2 := _gear(7)
	var b := _gear(7)
	T.check("gear: the same seed gives the same piece", JSON.stringify(g2.generate("ring", 2, 13)) == JSON.stringify(b.generate("ring", 2, 13)))

func test_generate() -> void:
	var g := _gear(3)
	var ok := true
	for k in 60:
		var it := g.generate("head", 0, 9)
		var v := float(it["stats"]["cdr_pct"])
		ok = ok and it["stats"].size() == 1 and v >= 0.049 * 0.88 - 1e-6 and v <= 0.049 * 1.12 + 1e-6
	T.check("gear: a common piece has the sure value of its place, (base + growth x item level) x 0.88..1.12", ok)
	var counts := true
	var firsts := true
	var names := true
	for r in 4:
		for slot in Gear.SLOTS:
			var it := g.generate(slot, r, 9)
			counts = counts and it["stats"].size() == mini(Gear.POOLS[slot].size(), Gear.RARITY_STATS[r])
			var first: String = Gear.POOLS[slot][0]
			firsts = firsts and (it["order"][0] == first or (first == "el" and (it["order"][0] as String).begins_with("el")))
			names = names and ((r == 0) == not (it["name"] as String).contains(" de"))
	T.check("gear: one to four values by rarity, at most what its place can roll (equipment_slot_pool)", counts)
	T.check("gear: the first value is the sure one of its place", firsts)
	T.check("gear: from magic on a piece carries the name of its second value (\"der Weisheit\")", names)
	var big := g.generate("chest", 3, 9)
	var mult := true
	for k in big["stats"]:
		var S: Array = Gear.STATS[k]
		if not S[6]:
			var base: float = (S[1] + S[2] * 9) * 2.1
			mult = mult and float(big["stats"][k]) >= base * 0.88 - 1e-6 and float(big["stats"][k]) <= base * 1.12 + 1e-6
	T.check("gear: a legendary piece has 2.1 times the values", mult)
	var el := true
	var pj := true
	for k in 80:
		var it := g.generate("trinket", 3, 9)
		for key in it["stats"]:
			el = el and Gear.STATS.has(key)
			if (key as String).begins_with("pj_"):
				pj = pj and T.near(float(it["stats"][key]), 1.0)
	T.check("gear: \"el\" becomes one element, \"pj\" one form, each a value of its own", el)
	T.check("gear: one more projectile is always exactly one", pj)
	T.check("gear: four names per place, one per act (twelve item levels each)", g.base_name("head", 0) == "Lederkappe"
		and g.base_name("head", 1) == "Eisenhelm" and g.base_name("ring", 3) == "Drachenring")
	var m := _gear(1)
	m.klass = "mage"
	T.check("gear: the weapon follows her class", m.base_name("weapon", 0) == "Eichenstab" and g.base_name("weapon", 1) == "Nodachi")

func test_rarity() -> void:
	var g := _gear(5)
	var n := [0, 0, 0, 0]
	for k in 4000:
		n[g.roll_rarity()] += 1
	T.check("gear: in the temple (level 3) 72 % common, 26 % magic, 2 % rare, no legendary", absf(n[0] / 4000.0 - 0.72) < 0.03 and absf(n[1] / 4000.0 - 0.26) < 0.03
		and n[2] > 20 and n[2] < 160 and n[3] == 0, str(n))
	n = [0, 0, 0, 0]
	for k in 4000:
		n[g.roll_rarity(3)] += 1
	T.check("gear: the end boss rolls three levels higher (36/46/16/2)", absf(n[0] / 4000.0 - 0.36) < 0.03 and absf(n[1] / 4000.0 - 0.46) < 0.03
		and absf(n[2] / 4000.0 - 0.16) < 0.03 and n[3] > 20 and n[3] < 160, str(n))

func test_item_level() -> void:
	var s: Sim = T.quiet()
	T.check("gear: item level 1 + 4 per campaign level (the temple: 9)", s.gear.item_level(s) == 9)
	s.time = 449.0
	var a := s.gear.item_level(s)
	s.time = 450.0
	var b := s.gear.item_level(s)
	s.time = 1800.0
	T.check("gear: and one more every 7.5 minutes of the run", a == 9 and b == 10 and s.gear.item_level(s) == 13)

func test_receive() -> void:
	var s: Sim = T.quiet()
	var G := s.gear
	var first := _piece("head", {"cdr_pct": 0.05})
	G.receive(s, first)
	var ev: Array = T.events(s, "gear_get")
	T.check("gear: an empty place takes a find", G.worn["head"] == first and G.bag.is_empty() and ev.size() == 1 and (ev[0]["text"] as String).begins_with("Angelegt:"))
	s.take_events()
	var worse := _piece("head", {"cdr_pct": 0.045})
	G.receive(s, worse)
	ev = T.events(s, "gear_get")
	T.check("gear: a piece not clearly better goes to the backpack", G.worn["head"] == first and G.bag == [worse] and (ev[0]["text"] as String).contains("Rucksack, [C]"))
	s.take_events()
	var better := _piece("head", {"cdr_pct": 0.07})
	G.receive(s, better)
	T.check("gear: a fifth stronger replaces the worn one, which goes to the backpack", G.worn["head"] == better and G.bag.has(first)
		and (T.events(s, "gear_get")[0]["text"] as String).begins_with("Besser"))
	var magic := _piece("head", {"cdr_pct": 0.01, "area_pct": 0.01}, 1)
	G.receive(s, magic)
	T.check("gear: so does a higher rarity", G.worn["head"] == magic and G.bag.has(better) and G.found == 4)
	T.check("gear: the worn values reach the run (Sim.refresh_stats)", T.near(s.hero.spell_cdr, 0.99) and T.near(s.hero.spell_area, 1.01))

func test_full() -> void:
	var s: Sim = T.quiet()
	var G := s.gear
	_wear(s, "head", {"cdr_pct": 0.2}, 3)
	for k in Gear.BAG:
		G.bag.append(_piece("ring", {"el0_pct": 0.1}))
	T.check("gear: a full backpack refuses a find that is not better", not G.receive(s, _piece("head", {"cdr_pct": 0.05})))
	G.drop(s.hero.x + 10.0, s.hero.y, _piece("head", {"cdr_pct": 0.05}), s)
	s.take_events()
	var full := 0
	for k in 20:
		G.step(s)
		full += T.events(s, "gear_full").size()
		s.take_events()
	T.check("gear: the find stays and says it once while she stands on it", G.drops.size() == 1 and full == 1 and G.bag.size() == Gear.BAG)
	s.hero.x += 200.0
	G.step(s)
	s.hero.x -= 200.0
	G.step(s)
	T.check("gear: and again when she comes back", T.events(s, "gear_full").size() == 1)
	var c := _gear(1)
	var common := _piece("feet", {"dur_pct": 0.05})
	c.worn["feet"] = common
	for k in Gear.BAG:
		c.bag.append(_piece("ring", {"el0_pct": 0.1}))
	var n0 := c.count()
	T.check("gear: with a full backpack a better piece still replaces a common one, which is left behind",
		c.receive(s, _piece("feet", {"dur_pct": 0.05}, 2)) and int(c.worn["feet"]["rarity"]) == 2 and not c.bag.has(common) and c.count() == n0)

func test_boss_drop() -> void:
	var s: Sim = T.quiet()
	var G := s.gear
	T.check("gear: a miniboss leaves nothing", not G.boss_drop(s, false, false, Vector2(s.hero.x, s.hero.y)) and G.drops.is_empty())
	var hits := 0
	for k in 2000:
		if G.boss_drop(s, false, true, Vector2(s.hero.x, s.hero.y)):
			hits += 1
	T.check("gear: a main boss leaves one in four", absf(hits / 2000.0 - 0.25) < 0.03, str(hits))
	G.drops.clear()
	var b: Dictionary = s.bosses.start_test(s, "dragon", 3)
	var i := s.horde.index_of(b["hid"])
	var bx: float = b["x"]
	var by: float = b["y"]
	s.take_events()
	s.bosses._die(s, b, i)
	var d: Dictionary = G.drops[0] if G.drops.size() == 1 else {}
	T.check("gear: the end boss always leaves one, beside its chest (x - 36, y + 18)", not d.is_empty() and T.events(s, "gear_drop").size() == 1
		and T.near(d["x"], clampf(bx - 36.0, s.map.play.position.x + 24.0, s.map.play.end.x - 24.0)) and T.near(d["y"], clampf(by + 18.0, s.map.play.position.y + 24.0, s.map.play.end.y - 24.0)))
	T.check("gear: two item levels above the run", not d.is_empty() and int(d["item"]["ilvl"]) == G.item_level(s) + 2)

func test_pickup() -> void:
	var s: Sim = T.quiet()
	var G := s.gear
	G.drop(s.hero.x + 60.0, s.hero.y, _piece("hands", {"fin_pct": 0.1}), s)
	s.take_events()
	G.step(s)
	T.check("gear: a find further than 34 stays", G.drops.size() == 1)
	G.drop(s.hero.x + 30.0, s.hero.y, _piece("feet", {"dur_pct": 0.1}), s)
	s.take_events()
	G.step(s)
	T.check("gear: walking over it picks it up", G.drops.size() == 1 and G.worn["feet"] != null and T.events(s, "gear_pick").size() == 1)
	var far := Vector2(s.map.play.end.x + 500.0, s.map.play.end.y + 500.0)
	G.drop(far.x, far.y, _piece("ring", {"cdr_pct": 0.1}), s)
	var last: Dictionary = G.drops[G.drops.size() - 1]
	T.check("gear: a find lies inside the play area", last["x"] <= s.map.play.end.x - 24.0 + 0.01 and last["y"] <= s.map.play.end.y - 24.0 + 0.01)
	for k in 30:
		G.drop(s.hero.x + 300.0, s.hero.y, _piece("ring", {"cdr_pct": 0.1}), s)
	T.check("gear: at most 24 lie at once, the oldest goes", G.drops.size() == Gear.MAX_DROPS)

func test_area_cdr() -> void:
	var s: Sim = T.quiet()
	var p := s.hero.power
	var v0 := AbilityData.values(405, 1, p)
	var v1 := AbilityData.values(405, 1, p, 1.2, 0.9)
	T.check("gear: the area widens the radius of an ability (spell_area)", T.near(v1["radius"], v0["radius"] * 1.2))
	T.check("gear: the cooldown is max(18, round(cooldown x factor))", T.near(v1["cooldown"], float(U.gm_round(120.0 * 0.9))) and T.near(AbilityData.values(405, 1, p, 1.0, 0.1)["cooldown"], 18.0))
	_wear(s, "head", {"area_pct": 0.2, "cdr_pct": 0.1})
	T.check("gear: worn: area 1 + area_pct, cooldown 1 - cdr_pct", T.near(s.hero.spell_area, 1.2) and T.near(s.hero.spell_cdr, 0.9))
	_wear(s, "head", {"cdr_pct": 0.7})
	T.check("gear: the cooldown never falls under 0.6", T.near(s.hero.spell_cdr, 0.6))
	_wear(s, "head", {"area_pct": 0.2, "cdr_pct": 0.1})
	var f := Abilities.make(405)
	f.tune(s)
	var v := f.values(s)
	T.check("gear: every ability takes them over each step (Form.tune)", T.near(v["radius"], v0["radius"] * 1.2) and T.near(v["cooldown"], float(U.gm_round(120.0 * 0.9))))

func test_extra() -> void:
	var s: Sim = T.quiet()
	_wear(s, "weapon", {"fin_pct": 0.1, "pj_kette": 1.0, "pj_geschoss": 1.0})
	var k := Abilities.make(404) as FormKette
	var n0 := k._count(k.values(s))
	k.tune(s)
	T.check("gear: one more jump of the form Kette", k._count(k.values(s)) == n0 + 1)
	var g := Abilities.make(401)
	var st0: int = g.values(s)["stages"]
	g.tune(s)
	T.check("gear: one more projectile of the form Geschoss", int(g.values(s)["stages"]) == st0 + 1)
	var lb := Abilities.make(103)
	lb.tune(s)
	T.check("gear: only abilities that name a form key of their own (fm_key)", lb.extra == 0 and g.extra == 1)
	var nv := Abilities.make(405)
	nv.tune(s)
	T.check("gear: no extra for another form", nv.extra == 0)

func test_damage() -> void:
	var s: Sim = T.quiet()
	var i: int = T.dummy(s, 200.0, 0.0)
	var fire := Abilities.make(Abilities.fassung(401, 0))
	fire.dmg(s, i, 100.0, 0.0)
	var base := s.horde.last_actual
	_wear(s, "ring", {"el0_pct": 0.1, "el1_pct": 0.5})
	fire.dmg(s, i, 100.0, 0.0)
	T.check("gear: damage with its element (equipment_hit_bonus)", T.near(base, 100.0) and T.near(s.horde.last_actual, 110.0), "%f %f" % [base, s.horde.last_actual])
	var steel := Abilities.make(401)
	steel.dmg(s, i, 100.0, 0.0)
	T.check("gear: none for steel", T.near(s.horde.last_actual, 100.0))
	_wear(s, "chest", {"rx_pct": 0.2})
	s.reactions._hit(s, i, 100.0, 3, s.hero.x, s.hero.y)
	T.check("gear: the blow of a reaction gains rx_pct", T.near(s.horde.last_actual, 120.0 * Reactions.STRENGTH))

func test_heal() -> void:
	var s: Sim = T.quiet()
	var f := Abilities.make(401)
	s.hero.hp = s.hero.max_hp - 50.0
	var h0 := f.heal(s, 10.0)
	_wear(s, "chest", {"heal_pct": 0.1})
	s.hero.hp = s.hero.max_hp - 50.0
	var h1 := f.heal(s, 10.0)
	T.check("gear: a heal of an ability heals heal_pct more", T.near(h0, 10.0) and T.near(h1, 11.0) and T.near(s.hero.hp, s.hero.max_hp - 39.0))
	s.hero.hp = s.hero.max_hp - 5.0
	T.check("gear: within her life", T.near(f.heal(s, 10.0), 5.0) and T.near(s.hero.hp, s.hero.max_hp))
	s.hero.hp = s.hero.max_hp - 50.0
	s.reactions._heal(s, 10.0)
	T.check("gear: so does the heal of a reaction (run_stats_heal)", T.near(s.hero.hp, s.hero.max_hp - 39.0))

func test_weapons() -> void:
	var s: Sim = T.quiet()
	_wear(s, "hands", {"fin_pct": 0.25, "area_pct": 0.2})
	T.check("gear: every third hit strikes fin_pct harder", T.near(s.gear.finish_factor(true), 1.25)
		and T.near(s.gear.finish_factor(false), 1.0))
	var t: int = T.dummy(s, 60.0, 0.0)
	s.horde.look(s.hero.x, s.hero.y)
	s.blows.start(s)
	s.heavy._start(s, t, false)
	T.check("gear: the area widens the blow of the Samurai (heavy_shape)", T.near(s.heavy.radius, Heavy.SHAPE[s.heavy.k - 1][0] * 1.2))
	var m: Sim = T.quiet()
	m.set_class("mage")
	m.test_invulnerable = true
	_wear(m, "hands", {"fin_pct": 0.25, "area_pct": 0.25})
	var e: int = T.dummy(m, 200.0, 0.0)
	m.horde.look(m.hero.x, m.hero.y)
	m.blows.step = 2                       # the Glyphenkreis
	m.blows.start(m)
	m.arcane._start(m, e)
	var r := -1.0
	for k in 50:
		m.step({})
		for ev in m.take_events():
			if ev["t"] == "ar_release":
				r = ev["r"]
	T.check("gear: and the areas of the Arkanistin", T.near(r, Arcane.NUMBERS[2][2] * 1.25), "r %f" % r)
	var j: int = T.dummy(m, 0.0, 200.0)
	m.arcane._hit(m, j, 100.0, 0.0, {"k": 6, "el": -1, "last": true})
	var fin := m.horde.last_actual
	m.arcane._hit(m, j, 100.0, 0.0, {"k": 3, "el": -1, "last": false})
	T.check("gear: her third hit strikes harder, no other spell", T.near(fin, 125.0) and T.near(m.horde.last_actual, 100.0), "%f %f" % [fin, m.horde.last_actual])

## Random changes of the window: none loses or doubles a piece (the invariant of the feature harness).
func test_transactions() -> void:
	var s: Sim = T.quiet()
	var G := s.gear
	for slot in ["weapon", "head", "ring"]:
		G.worn[slot] = G.generate(slot, 1, 9)
	for k in 30:
		G.bag.append(G.generate(G.random_slot(), k % 4, 9))
	G.rebuild(s)
	var n0 := G.count()
	var keeps := true
	for k in 400:
		var op := k % 4
		var i := int(G.rng() * (G.bag.size() + 2))
		var slot: String = Gear.SLOTS[int(G.rng() * Gear.SLOTS.size()) % Gear.SLOTS.size()]
		match op:
			0:
				G.tx_equip_from_bag(s, i, slot)
			1:
				G.tx_unequip(s, slot, i)
			2:
				G.tx_slot_to_bag(s, slot, i)
			3:
				G.tx_bag_move(i, int(G.rng() * (G.bag.size() + 2)))
				if k % 8 == 3:
					G.tx_bag_sort()
		keeps = keeps and G.count() == n0
	T.check("gear: no change of the window loses or doubles a piece", keeps)
	var it := G.generate("head", 0, 9)
	G.bag.append(it)
	var n1 := G.count()
	T.check("gear: a piece only fits its own place", not G.tx_equip_from_bag(s, G.bag.size() - 1, "ring") and G.note.begins_with("Passt nicht") and G.count() == n1)
	T.check("gear: throwing away takes exactly one", G.tx_discard(G.bag.size() - 1) and G.count() == n1 - 1)
	var c := _gear(1)
	c.worn["ring"] = _piece("ring", {"cdr_pct": 0.1})
	for k in Gear.BAG:
		c.bag.append(_piece("feet", {"dur_pct": 0.1}))
	T.check("gear: nothing comes off into a full backpack", not c.tx_unequip(s, "ring") and c.note.begins_with("Rucksack voll") and c.worn["ring"] != null)
	var d := _gear(1)
	var a := _piece("ring", {"cdr_pct": 0.1})
	var b := _piece("feet", {"dur_pct": 0.1})
	d.bag = [a, b]
	d.tx_bag_move(0, 1)
	var swapped: bool = d.bag[0] == b and d.bag[1] == a
	d.tx_bag_move(0, 5)
	T.check("gear: in the backpack a full cell swaps, an empty one takes it to the end", swapped and d.bag[1] == b)
	var e := _gear(1)
	e.worn["ring"] = _piece("ring", {"cdr_pct": 0.05})
	T.check("gear: the green arrow marks a better piece or an empty place", e.is_upgrade(_piece("ring", {"cdr_pct": 0.06})) and not e.is_upgrade(_piece("ring", {"cdr_pct": 0.04}))
		and e.is_upgrade(_piece("head", {"cdr_pct": 0.01})))

func test_tooltip() -> void:
	T.check("gear: values as they are read: a comma, a space before the per cent, a minus for the time between blows",
		Gear.stat_text("cdr_pct", 0.06) == "-6,0 % Ausholzeit" and Gear.stat_text("el0_pct", 0.1) == "+10,0 % Schaden mit Feuer" and Gear.stat_text("pj_kette", 1.0) == "+1 Sprung bei Kettenzaubern",
		Gear.stat_text("cdr_pct", 0.06))
	T.check("gear: the difference beside a value, better is always plus", Gear.stat_delta("cdr_pct", 0.01) == "+1,0" and Gear.stat_delta("heal_pct", -0.08) == "-8,0")

func test_keep() -> void:
	var s: Sim = T.quiet()
	var G := s.gear
	G.worn["head"] = G.generate("head", 3, 13)
	G.bag.append(G.generate("ring", 2, 9))
	G.bag.append({"slot": "ring", "rarity": 1, "ilvl": 9, "stats": {"dodge_cd": 0.1}, "name": "Alt", "order": ["dodge_cd"]})
	G.bag.append({"slot": "cape", "rarity": 1, "ilvl": 9, "stats": {"cdr_pct": 0.1}, "name": "Fremd", "order": ["cdr_pct"]})
	G.rebuild(s)
	var data = JSON.parse_string(JSON.stringify(G.snapshot()))
	var s2: Sim = T.quiet()
	s2.gear.load_from(data, s2)
	var H := s2.gear
	T.check("gear: worn pieces come back with their values", H.worn["head"] != null and H.worn["head"]["name"] == G.worn["head"]["name"]
		and int(H.worn["head"]["rarity"]) == 3 and int(H.worn["head"]["ilvl"]) == 13 and T.near(H.stat("cdr_pct"), G.stat("cdr_pct"), 1e-6))
	T.check("gear: pieces of old values or unknown places are dropped (equipment_item_valid)", H.bag.size() == 1 and H.bag[0]["name"] == G.bag[0]["name"])
	T.check("gear: loading changes nothing to save", not H.changed and T.near(s2.hero.spell_cdr, 1.0 - H.stat("cdr_pct"), 1e-6))
	var w := {"worn": {"ring": {"slot": "head", "rarity": 0, "ilvl": 1, "stats": {"cdr_pct": 0.1}, "name": "X"}}}
	var g3 := _gear(1)
	g3.load_from(w)
	T.check("gear: a piece in another place than its own stays out", g3.worn["ring"] == null)

func test_window() -> void:
	var s: Sim = T.quiet()
	var w := GearWindow.new()
	w.sim = s
	w.audio = Sfx.new()
	var apart := true
	for i in 7:
		apart = apart and PauseMenu.AREA.encloses(w.slot_rect(i))
		for j in i:
			apart = apart and not w.slot_rect(i).grow(18.0).intersects(w.slot_rect(j))
	T.check("hero page: her seven places stand apart, the weapon largest", apart and w.slot_rect(0).size.x > w.slot_rect(1).size.x)
	var G := s.gear
	T.check("hero page: the backpack shows five rows of eight, the rest by scrolling", w._bag_total() == 13 and w._max_scroll() == 8 and not w.bag_rect(98)[1])
	w.scroll = 8
	T.check("hero page: every cell can be reached", w.bag_rect(98)[1] and not w.bag_rect(0)[1])
	w.scroll = 0
	T.check("hero page: the pointer finds places and cells", w._hit(w.slot_rect(3).get_center()) == 3 and w._hit((w.bag_rect(11)[0] as Rect2).get_center()) == 111
		and w._hit(Vector2(5, 5)) == -1)
	w.drag = {"src": "bag", "index": 0, "slot": "", "item": _piece("head", {"cdr_pct": 0.1}), "x0": 0.0, "y0": 0.0, "moved": true}
	T.check("hero page: a piece may only be dropped on its own place", w._drop_ok(1) and not w._drop_ok(0) and w._drop_ok(105))
	w.drag = {}
	# the filters show the kinds they name, by their numbers in the backpack
	G.bag = [_piece("ring", {"cdr_pct": 0.05}), _piece("head", {"cdr_pct": 0.05}), _piece("ring", {"cdr_pct": 0.07})]
	w.filter = 3
	T.check("hero page: the filter Schmuck shows rings and talismans, a click on its first two cells means pieces 1 and 3", w.view() == [0, 2] and w._hit((w.bag_rect(1)[0] as Rect2).get_center()) == 102)
	w.filter = 0
	# click marks, a second one puts on; what she wore lies in its cell and stays marked
	w._press((w.bag_rect(0)[0] as Rect2).get_center(), 100, false)
	var marked: bool = w.sel == 100 and G.worn["ring"] == null
	w.drag = {}
	w._press((w.bag_rect(0)[0] as Rect2).get_center(), 100, true)
	var on: bool = G.worn["ring"] != null and G.bag.size() == 2 and w.sel == Gear.SLOTS.find("ring")
	w.sel = 101
	w.act("wear")
	T.check("hero page: a click only marks a piece, a double click puts it on; the one it replaces stays marked to change back", marked and on and T.near(G.worn["ring"]["stats"]["cdr_pct"], 0.07)
		and w.sel == 101 and T.near(G.bag[1]["stats"]["cdr_pct"], 0.05), str([marked, on, w.sel]))
	w.act("throw")
	T.check("hero page: Wegwerfen throws the marked piece of the backpack away, never a worn one", G.bag.size() == 1 and G.worn["ring"] != null)
	w.sel = Gear.SLOTS.find("ring")
	w.act("throw")
	var kept: bool = G.worn["ring"] != null
	w.act("off")
	T.check("hero page: Ablegen takes the marked piece off", kept and G.worn["ring"] == null and G.bag.size() == 2 and w.sel == 101)
	T.check("hero page: every value of her card says a number", w.values().all(func(part): return part.all(func(r): return String(r[0]) != "" and String(r[1]) != "")) and T.near(w.element_bonus(0), 0.0))
	w.audio.free()
	for l in [w.icons, w.top, w.held]:
		l.free()
	w.free()

## Beste zuerst: better than the worn one, then rarity, then item level; nothing is lost.
func test_sort() -> void:
	var G := _gear(1)
	G.worn["ring"] = _piece("ring", {"cdr_pct": 0.06})
	var a := _piece("ring", {"cdr_pct": 0.02})
	var b := _piece("ring", {"cdr_pct": 0.01})
	b["rarity"] = 2
	var c := _piece("ring", {"cdr_pct": 0.09})
	G.bag = [a, b, c]
	G.tx_bag_sort()
	T.check("gear: Beste zuerst puts better pieces first, then the rarer ones", G.bag == [c, b, a], str(G.bag))
