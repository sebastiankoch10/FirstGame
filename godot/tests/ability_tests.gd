extends RefCounted
## Tests of the abilities (K81 package 2), called from run_tests.gd. The values of every rank are compared with
## godot/tests/abilities_reference.json, which tests/tools/godot/build_abilities.py computes after the GameMaker
## formulas; the behaviour is tested against the rules of the GameMaker scripts named in the form scripts.

const REFERENCE := "res://tests/abilities_reference.json"

var T                              # the runner (run_tests.gd): check, near, quiet, run, dummy, events

func run_all(runner) -> void:
	T = runner
	test_icons()
	test_values()
	test_build()
	test_offers()
	test_finished_offers()
	test_new_run()
	test_status()
	test_geschoss()
	test_kette()
	test_nova()
	test_begleiter()
	test_aura()
	test_schild()

## Every ability has its own symbol (tests/tools/godot/icons/build_icons.py), 128 px with mipmaps.
func test_icons() -> void:
	var ids: Array = AbilityData.data()["catalog"].keys()
	var bad: Array = []
	for k in ids:
		var path := "res://assets/ui/icon_ab_%s.png" % k
		var t: Texture2D = load(path) if ResourceLoader.exists(path) else null
		if t == null or t.get_width() != 128 or not t.get_image().has_mipmaps():
			bad.append(k)
	T.check("symbols: each of the %d abilities has its own" % ids.size(), ids.size() == 130 and bad.is_empty(), str(bad))
	# the named talents, the stages of the class trees and the equipment in every rarity
	var want: Array = ["tal_regen"]
	var net: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/talent_net.json"))
	for n in net["nodes"]:
		if n["kind"] in ["notable", "keystone"]:
			want.append("tal_" + String(n["id"]))
	for klass in net["rows"]:
		for row in net["rows"][klass]:
			want.append(TalentWindow.row_icon(String(row["id"])))
	for r in 4:
		for slot in Gear.SLOTS:
			for klass in (["samurai", "mage"] if slot == "weapon" else [""]):
				want.append("eqi_%s_%d" % ["weapon_" + klass if slot == "weapon" else slot, r])
	bad = want.filter(func(k): return not ResourceLoader.exists("res://assets/ui/%s.png" % k) or (load("res://assets/ui/%s.png" % k) as Texture2D).get_width() != 128)
	T.check("symbols: each of the %d named talents, rows of the class trees and kinds of equipment too" % want.size(), want.size() == 24 + 8 + 1 + 32 and bad.is_empty(), str(bad))

## A quiet run in which only this ability acts (her blade rests).
func _with(id: int, rank: int = 1) -> Sim:
	var s: Sim = T.quiet()
	s.heavy.enabled = false
	s.abilities.enabled = true
	s.abilities.give(s, id, rank)
	s.take_events()
	return s

## Steps until an event of this kind appears (it stays in s.events); false when it never did.
func _until(s: Sim, kind: String, limit: int) -> bool:
	for i in limit:
		s.events.clear()
		s.step({})
		if not T.events(s, kind).is_empty():
			return true
	return false

func _compare(table: Array, powers: Array, id: int, active: bool) -> Array:
	var bad: Array = []
	for p in powers.size():
		for lv in range(1, AbilityData.MAX_RANK + 1):
			var want: Dictionary = table[p][lv - 1]
			var got: Dictionary = AbilityData.values(id, lv, powers[p]) if active else AbilityData.passive(id, lv, powers[p])
			for k in want:
				if not got.has(k) or absf(float(got[k]) - float(want[k])) > 0.0005:
					bad.append("%d %s rank %d power %s: %s, template %s" % [id, k, lv, str(powers[p]), str(got.get(k)), str(want[k])])
	return bad

func test_values() -> void:
	var ref: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(REFERENCE))
	var powers: Array = ref["powers"]
	for id in Abilities.SAMPLES:
		var active := AbilityData.is_active(id)
		var table: Array = ref["active" if active else "passive"][str(id)]
		var bad := _compare(table, powers, id, active)
		var what := "damage, cooldown, range, radius, chain" if active else "every field of its formulas"
		T.check("values: %s, ranks 1 to 9 as in the template (%s)" % [AbilityData.title(id), what], bad.is_empty(), ", ".join(bad.slice(0, 3)))
	# the whole catalog: what follows as data later already computes right
	var all_bad: Array = []
	var n := 0
	for key in ref["active"]:
		all_bad.append_array(_compare(ref["active"][key], powers, int(key), true))
		n += 1
	for key in ref["passive"]:
		all_bad.append_array(_compare(ref["passive"][key], powers, int(key), false))
		n += 1
	T.check("values: all %d abilities of the catalog compute as in the template" % n, all_bad.is_empty() and n > 100, "%d differ: %s" % [all_bad.size(), ", ".join(all_bad.slice(0, 3))])
	# anchors by hand, so a fault in the tool cannot hide behind its own reference
	var fb := AbilityData.values(101, 1, 2.0)
	T.check("values: Feuerball rank 1 deals round((142 + 2 * 9.818) * 0.8) = 129, 90 steps, reach 660, radius 72",
		T.near(fb["damage"], 129.0) and T.near(fb["cooldown"], 90.0) and T.near(fb["range"], 660.0) and T.near(fb["radius"], 72.0), str(fb))
	var kb := AbilityData.values(103, 6, 2.0)
	T.check("values: Kettenblitz rank 6 strikes 33 enemies, jumps 500, splashes 70", int(kb["chain_targets"]) == 33 and T.near(kb["chain_range"], 500.0) and T.near(kb["splash"], 70.0), str(kb))
	var fn := AbilityData.values(104, 6, 2.0)
	T.check("values: Frostnova radius 165 at rank 1, 296 at rank 6", T.near(AbilityData.values(104, 1, 2.0)["radius"], 165.0) and T.near(fn["radius"], 296.0, 0.01))
	var sh := AbilityData.passive(302, 1, 2.0)
	T.check("values: Splitterschild rank 1 takes 16, refills after 7 s, bursts for 31", T.near(sh["capacity"], 16.0) and T.near(sh["recharge"], 7.0) and T.near(sh["damage"], 31.0), str(sh))
	T.check("values: elements and forms come from the catalog", AbilityData.element_of(101) == 0 and AbilityData.element_of(104) == 1 and AbilityData.element_of(103) == 2
		and AbilityData.element_of(720) == 0 and AbilityData.element_of(702) == 2 and AbilityData.element_of(302) == 1
		and AbilityData.form_key(101) == "geschoss" and AbilityData.form_key(103) == "kette" and AbilityData.form_key(104) == "nova"
		and AbilityData.form_key(720) == "begleiter" and AbilityData.form_key(702) == "aura" and AbilityData.form_key(302) == "schild")

func test_build() -> void:
	var s := Sim.new(Campaign.DEFAULT, 3)
	var A: Abilities = s.abilities
	T.check("build: a run starts without abilities", A.active.is_empty() and A.passive.is_empty())
	T.check("build: three active and three passive places", AbilityData.slots(true) == 3 and AbilityData.slots(false) == 3)
	T.check("build: learning puts an ability on rank 1, ready at once", A.learn(s, 101) and A.rank_of(101) == 1 and A.active.size() == 1 and T.near(A.find(101).cooldown, 0.0))
	var ev: Array = T.events(s, "ab_learn")
	T.check("build: learning is reported", ev.size() == 1 and ev[0]["new"] and ev[0]["title"] == "Feuerball" and ev[0]["el"] == 0)
	A.learn(s, 101)
	T.check("build: learning it again raises the rank", A.rank_of(101) == 2 and A.active.size() == 1)
	A.give(s, 101, 9)
	T.check("build: rank 9 is the last", A.rank_of(101) == 9 and not A.learn(s, 101))
	for id in Abilities.SAMPLES:
		A.give(s, id, 1)
	T.check("build: the six fill three active and three passive places", A.active.size() == 3 and A.passive.size() == 3)
	# a fourth active ability of the catalog finds no place
	var other := 0
	for key in AbilityData.data()["catalog"]:
		var id := int(key)
		if id < 400 and AbilityData.is_active(id) and not Abilities.SAMPLES.has(id):
			other = id
			break
	T.check("build: a fourth active ability finds no place", other > 0 and not A.learn(s, other) and A.active.size() == 3, "id %d" % other)
	var forms: Array = []
	for f in A.active + A.passive:
		forms.append(f.key)
	T.check("build: every ability runs the flow of its form", forms == ["geschoss", "kette", "nova", "begleiter", "aura", "schild"], str(forms))

func test_offers() -> void:
	var pool := Abilities.pool()
	T.check("offers: the pool is the ten active and six passive neutral forms", pool == [301, 401, 402, 403, 404, 405, 406, 407, 408, 409, 410, 501, 502, 503, 504, 505], str(pool))
	var A := Abilities.new()
	A.setup(1)
	var o := A.offers(2)
	var ids := {}
	var has_active := false
	for c in o:
		ids[AbilityData.form_of(int(c["id"]))] = true
		has_active = has_active or c["active"]
	T.check("offers: three different new forms at the first level-up", o.size() == 3 and ids.size() == 3 and o.all(func(c): return c["level"] == 0 and pool.has(AbilityData.form_of(int(c["id"])))), str(o))
	var always := true
	var seen := {}
	for seed_value in 200:
		var B := Abilities.new()
		B.setup(seed_value)
		var found := false
		for c in B.offers(2):
			found = found or c["active"]
			seen[AbilityData.form_of(int(c["id"]))] = true
		always = always and found
	T.check("offers: an empty build is always offered an attack", has_active and always)
	T.check("offers: every one of the sixteen forms comes up", seen.size() == 16, str(seen.keys()))
	var B1 := Abilities.new()
	var B2 := Abilities.new()
	B1.setup(77)
	B2.setup(77)
	T.check("offers: the same seed offers the same cards", str(B1.offers(2)) == str(B2.offers(2)) and str(B1.offers(3)) == str(B2.offers(3)))
	# with abilities held: early levels fill the places, later ones offer an upgrade and a new one
	var s: Sim = T.quiet()
	var C: Abilities = s.abilities
	C.learn(s, 401)
	var early_ok := true
	var late_ok := true
	for k in 60:
		var fresh := 0
		for c in C.offers(4):
			fresh += 1 if c["level"] == 0 else 0
		early_ok = early_ok and fresh >= 2
		var up := 0
		var new_n := 0
		var late := C.offers(12)
		for c in late:
			up += 1 if c["level"] > 0 else 0
			new_n += 1 if c["level"] == 0 else 0
		late_ok = late_ok and late.size() == 3 and up == 1 and new_n == 2
	T.check("offers: up to level 7 two of the cards are new abilities", early_ok)
	T.check("offers: later the one upgrade there is and new abilities", late_ok)
	# a form held as its Fassung is offered as what it is now, never a second time as the neutral form
	s = T.quiet()
	C = s.abilities
	C.learn(s, 101)
	var as_fassung := true
	for k in 60:
		for c in C.offers(12):
			as_fassung = as_fassung and c["id"] != 401 and (c["id"] != 101 or c["level"] == 1)
	T.check("offers: Geschoss held as Feuerball comes as the Feuerball upgrade, never as a new Geschoss", as_fassung)
	for id in [101, 402, 403, 501, 502, 503]:
		C.give(s, id, 1)
	var full := C.offers(12)
	T.check("offers: a full build is offered upgrades only", full.size() == 3 and full.all(func(c): return c["level"] == 1))
	C.give(s, 101, 9)
	var none := true
	for k in 40:
		for c in C.offers(12):
			none = none and c["id"] != 101
	T.check("offers: an ability at rank 9 is not offered again", none)
	for f in C.active + C.passive:
		C.give(s, f.id, 9)
	var info := C.offers(30)
	T.check("offers: a complete build gets the information card", info.size() == 1 and info[0]["id"] == Abilities.INFO and C.card(s, info[0])["title"] == "Build vollstaendig", str(info))
	# the cards of the level-up and the choice
	s = T.quiet()
	s.progress.xp = 5.0
	s.step({})
	var cards: Array = s.progress.choice
	var card_ok := cards.size() == 3
	for c in cards:
		card_ok = card_ok and c["rank"] == 1 and c["new"] and (c["rows"] as Array).size() >= 1 and String(c["title"]) != "" and String(c["text"]) != ""
	T.check("offers: the level-up shows three cards with rank, text and values", card_ok, str(cards.size()))
	var taken: int = cards[1]["id"] if cards.size() > 1 else 0
	T.run(s, 30)
	s.step({"choose": 1})
	T.check("offers: the card taken is learned", s.progress.choice.is_empty() and s.abilities.rank_of(taken) == 1 and s.abilities.active.size() + s.abilities.passive.size() == 1)
	var fb_card: Dictionary = s.abilities.card(s, {"id": 101, "level": 5, "active": true})
	T.check("offers: an upgrade card compares the rank held with the next", fb_card["rank"] == 6 and not fb_card["new"] and fb_card["rows"][2] == ["Radius", "88", "239"], str(fb_card["rows"]))

## Every run deals its own cards (user 26.12.2026: "immer nur dieselben 3 Zauber"): a game without the option seed= drew
## them all from seed 1, so each run opened with the same three. A saved run and seed= keep theirs.
func test_new_run() -> void:
	var seeds := {}
	var firsts := {}
	var s: Sim = T.quiet()
	for k in 200:
		var n := Sim.seed_for({}, {"campaign": "1"})
		seeds[n] = true
		s.abilities.setup(n)
		firsts[str(s.abilities.offers(2, "levelup").map(func(o): return o["id"]))] = true
	T.check("a new run: a seed of its own every time", seeds.size() >= 199 and seeds.keys().all(func(n: int) -> bool: return n > 0), str(seeds.size()))
	T.check("a new run: the first level-up offers other cards than the run before", firsts.size() >= 190, "%d of 200" % firsts.size())
	T.check("a new run: a saved run keeps its seed, seed= asks for one", Sim.seed_for({"seed": 9.0}, {"seed": "7"}) == 9 and Sim.seed_for({}, {"seed": "7"}) == 7)
	T.check("a new run: main.gd asks for it", FileAccess.get_file_as_string("res://scripts/main.gd").contains("Sim.new(lv, Sim.seed_for(resume, opt))"))

## A new ability is offered as a finished one (user 24.12.2026): the Fassung of its form with any of the seven
## elements or the neutral form, all 128 in every level (user 25.12.2026). A new card names what it reacts with.
func test_finished_offers() -> void:
	var pool := Abilities.pool()
	var allowed := {}                  # id of an offer -> its element (-1 the neutral form)
	for form_id in pool:
		allowed[form_id] = -1
		for e in Elements.COUNT:
			allowed[Abilities.fassung(form_id, e)] = e
	var only := true
	var three := true
	var seen_el := {}
	for seed_value in 200:
		var q: Sim = T.quiet(seed_value + 1)
		var forms := {}
		for o in q.abilities.offers(2, "levelup"):
			only = only and allowed.has(o["id"]) and o["level"] == 0
			seen_el[allowed.get(o["id"], -9)] = int(seen_el.get(allowed.get(o["id"], -9), 0)) + 1
			forms[AbilityData.form_key(int(o["id"]))] = true
		three = three and forms.size() == 3
	T.check("finished offers: a new ability is a form of the catalog, neutral or in one of the seven elements", only and not seen_el.has(-9), str(seen_el))
	T.check("finished offers: the seven elements and the neutral form come up about alike", seen_el.size() == Elements.COUNT + 1
		and seen_el.values().all(func(n: int) -> bool: return n > 40 and n < 115), str(seen_el))
	for index in [0, 3, 8]:            # everything is in the pool of every level, whatever its main elements are
		var L: Sim = T.quiet(3, index)
		var seen := {}
		for k in 1000:
			for o in L.abilities.offers(3, "levelup"):
				seen[o["id"]] = true
		T.check("finished offers: all 128 abilities are in the pool of level %d" % (index + 1), allowed.size() == 128 and seen.size() == 128, "%d of %d" % [seen.size(), allowed.size()])
	T.check("finished offers: the three cards are three different forms", three)
	# taking such a card learns the finished ability; its form is not offered anew, an orb still reforges it
	var q2: Sim = T.quiet(5)
	var A: Abilities = q2.abilities
	var pick := {}
	for k in 50:
		for o in A.offers(2, "levelup"):
			if pick.is_empty() and o["active"] and int(allowed.get(o["id"], -1)) >= 0:
				pick = o
	var f: Form = null
	if not pick.is_empty() and A.learn(q2, int(pick["id"])):
		f = A.find(int(pick["id"]))
	var again := false
	if f != null:
		for k in 60:
			for o in A.offers(12, "levelup"):
				if o["level"] == 0 and AbilityData.form_key(int(o["id"])) == f.key:
					again = true
	T.check("finished offers: the card taken is the finished ability with its element, its form is not offered anew",
		f != null and f.el == int(allowed[f.id]) and f.rank == 1 and A.active[0] == f and not again, str(pick))
	var other := -1
	if f != null:
		for e in Elements.COUNT:
			if other < 0 and A.can_take(f, e, 0):
				other = e
	var nf: Form = A.give_element(q2, f, other, 0) if f != null and other >= 0 else null
	T.check("finished offers: an orb still reforges it into another Fassung in its place", nf != null and nf.el == other and nf.key == f.key and nf.rank == 1 and A.active[0] == nf)
	# the card of a new ability names the abilities of hers its element reacts with
	var m: Sim = T.quiet()
	m.abilities.learn(m, 101)
	var c1: Dictionary = m.abilities.card(m, {"id": 103, "level": 0, "active": true})
	var c2: Dictionary = m.abilities.card(m, {"id": Abilities.fassung(402, 0), "level": 0, "active": true})
	var c3: Dictionary = m.abilities.card(m, {"id": 402, "level": 0, "active": true})
	var c4: Dictionary = m.abilities.card(m, {"id": 101, "level": 1, "active": true})
	var ms: Array = c1.get("mates", [])
	T.check("finished offers: a new card names the ability of hers it reacts with", ms.size() == 1 and ms[0]["with"] == "Feuerball" and ms[0]["name"] == "Ueberladung", str(ms))
	T.check("finished offers: no such line for the same element, the neutral form or an upgrade", not c2.has("mates") and not c3.has("mates") and not c4.has("mates"))
	m.abilities.learn(m, 721)
	var c5: Dictionary = m.abilities.card(m, {"id": 751, "level": 0, "active": false})
	var c6: Dictionary = m.abilities.card(m, {"id": 103, "level": 0, "active": true})
	T.check("finished offers: a passive that strikes counts, one that only heals does not", not c5.has("mates") and c6.get("mates", []).size() == 2, str(c6.get("mates", [])))
	# every finished ability fits its card: the whole text, every value above the lines over the button
	var bad: Array = []
	for form_id in pool:
		var ids: Array = [form_id]
		for e in Elements.COUNT:
			ids.append(Abilities.fassung(form_id, e))
		for id in ids:
			var c: Dictionary = m.abilities.card(m, {"id": id, "level": 0, "active": AbilityData.is_active(id)})
			var n: int = (c["rows"] as Array).size()
			for foot in 3:
				var fit: Dictionary = Screens.card_fit(c, foot)
				var last: float = float(fit["ry"]) + (n - 1) * float(fit["rs"]) + float(fit["rs"]) * 0.5
				if int(fit["lines"]) != -1 or int(fit["size"]) < 14 or (n > 0 and last > Screens.card_limit(int(fit["foot"])) + 0.01) or (foot > 0 and int(fit["foot"]) < 1):
					bad.append("%d/%d" % [id, foot])
	T.check("finished offers: the text and the values of every one of the 128 fit the card", bad.is_empty(), str(bad))

## What the elements leave on an enemy (enemy_pursue): frost slows to 35 %, a shock to 80 %, ice holds in place.
func test_status() -> void:
	var walked: Array = []
	for mode in 3:
		var s: Sim = T.quiet()
		var H := s.horde
		var i := H.spawn_base(s, s.hero.x + 400.0, s.hero.y)
		if mode == 1:
			Form.slow(H, i, 150.0, 0.35)
		elif mode == 2:
			Form.shock(H, i, 150.0)
		var x0 := H.x[i]
		T.run(s, 100)
		walked.append(x0 - H.x[i])
	T.check("status: frost slows an enemy to 35 % of its pace", walked[0] > 20.0 and T.near(walked[1] / walked[0], 0.35, 0.01), str(walked))
	T.check("status: a shock slows it to 80 %", T.near(walked[2] / walked[0], AbilityData.rule("shock_pace"), 0.01) and T.near(AbilityData.rule("shock_pace"), 0.8), str(walked))
	var s: Sim = T.quiet()
	var H := s.horde
	var i := H.spawn_base(s, s.hero.x + 400.0, s.hero.y)
	Form.slow(H, i, 150.0, 0.5)
	Form.slow(H, i, 60.0, 0.35)
	T.check("status: the stronger slow and the longer time stay", T.near(H.slow_factor[i], 0.35) and T.near(H.slow_time[i], 150.0))
	T.run(s, 149)
	var late := H.slow_time[i]
	T.run(s, 2)
	T.check("status: the slow runs out after its steps", late > 0.0 and T.near(H.slow_time[i], 0.0), "%f" % late)
	Form.freeze(H, i, 0.8)
	var x1 := H.x[i]
	T.run(s, 40)
	T.check("status: a frozen enemy stands", T.near(H.x[i], x1, 0.01) and H.frozen[i] > 0.0)
	T.run(s, 30)
	T.check("status: after 0.8 s it walks again", H.x[i] < x1 - 1.0 and T.near(H.frozen[i], 0.0))

func test_geschoss() -> void:
	var s := _with(101)
	var H := s.horde
	var f: Form = s.abilities.find(101)
	# a row of three enemies to the east, a fourth beside the row
	var ids: Array = []
	for k in 3:
		ids.append(H.ids[T.dummy(s, 220.0 + k * 36.0, 0.0, 1000.0)])
	var off: int = H.ids[T.dummy(s, 250.0, 300.0, 1000.0)]
	var cast := false
	var burst: Dictionary = {}
	for i in 200:
		s.step({})
		for ev in s.take_events():
			if ev["t"] == "ab_cast":
				cast = true
			if ev["t"] == "ab_burst":
				burst = ev
		if not burst.is_empty():
			break
	T.check("Feuerball: casts by itself", cast and f.casts == 1)
	T.check("Feuerball: explodes at the end of the row", not burst.is_empty() and burst["x"] > s.hero.x + 250.0 and not burst["big"] and burst["el"] == 0 and burst["form"] == "geschoss")
	var all_hit := true
	for id in ids:
		var i := H.index_of(id)
		if i >= 0 and H.hp[i] > 1000.0 - 129.0 + 0.5:
			all_hit = false
	T.check("Feuerball: pierces the whole row", all_hit)
	T.check("Feuerball: leaves the enemy beside the row alone", T.near(H.hp[H.index_of(off)], 1000.0))
	var burning := false
	for i in H.count:
		if H.burn_time[i] > 0.0:
			burning = true
	T.check("Feuerball: sets the struck on fire", burning)
	T.check("Feuerball: the cooldown of rank 1 runs (90 steps)", f.cooldown > 0.0 and f.cooldown <= 90.0)
	# no target outside the picture
	s = _with(101)
	T.dummy(s, 0.0, 500.0)
	T.run(s, 30)
	T.check("Feuerball: no cast at an enemy outside the picture", s.abilities.find(101).casts == 0)
	# the reach is speed times flight time (660), not the 600 of the old target search
	s = _with(101)
	T.dummy(s, 520.0, -370.0)
	T.run(s, 5)
	T.check("Feuerball: reaches an enemy 638 away", s.abilities.find(101).casts == 1)
	# rank 6: the big explosion
	s = _with(101, 6)
	H = s.horde
	var front: int = H.ids[T.dummy(s, 200.0, 0.0, 1000.0)]
	var wide: int = H.ids[T.dummy(s, 230.0, 190.0, 1000.0)]
	var ok := _until(s, "ab_burst", 200)
	var e: Dictionary = T.events(s, "ab_burst")[0] if ok else {}
	T.check("Feuerball: from rank 6 the explosion is big (radius 239)", ok and e["big"] and T.near(e["radius"], 239.2, 0.01))
	T.check("Feuerball: the big explosion reaches an enemy 190 beside the row", ok and H.hp[H.index_of(wide)] < 1000.0 and H.hp[H.index_of(front)] < 1000.0)

func test_kette() -> void:
	var s := _with(103)
	var H := s.horde
	var f: Form = s.abilities.find(103)
	var v := f.values(s)
	var ids: Array = []
	for k in 10:
		ids.append(H.ids[T.dummy(s, 100.0 + k * 50.0, 0.0, 5000.0)])
	var ok := _until(s, "ab_chain", 5)
	var struck := 0
	var exact := true
	var shocked := true
	for k in 10:
		var i := H.index_of(ids[k])
		if H.hp[i] < 5000.0:
			struck += 1
			exact = exact and T.near(H.hp[i], 5000.0 - v["damage"]) and k < 8
			shocked = shocked and H.shock_time[i] > 20.0 and H.shock_time[i] <= 24.0
	var e: Dictionary = T.events(s, "ab_chain")[0] if ok else {}
	T.check("Kettenblitz: strikes the nearest and jumps on through 8 enemies at rank 1", ok and struck == 8 and int(v["chain_targets"]) == 8 and (e["points"] as PackedVector2Array).size() == 8, "struck %d" % struck)
	T.check("Kettenblitz: every enemy once, each for the full damage (298)", exact and T.near(v["damage"], 298.0))
	T.check("Kettenblitz: the struck are shocked for 24 steps", shocked)
	T.check("Kettenblitz: the cooldown starts (90 steps)", f.cooldown > 85.0 and f.cooldown <= 90.0 and f.casts == 1)
	# a gap wider than one jump ends the chain
	s = _with(103)
	H = s.horde
	var a: int = H.ids[T.dummy(s, 100.0, 0.0, 5000.0)]
	var b: int = H.ids[T.dummy(s, 150.0, 0.0, 5000.0)]
	var far: int = H.ids[T.dummy(s, 150.0 + 240.0, 0.0, 5000.0)]
	_until(s, "ab_chain", 5)
	T.check("Kettenblitz: a gap wider than a jump (230) ends the chain", H.hp[H.index_of(a)] < 5000.0 and H.hp[H.index_of(b)] < 5000.0 and T.near(H.hp[H.index_of(far)], 5000.0))
	# nobody in reach: it waits
	s = _with(103)
	T.dummy(s, 500.0, 0.0)
	T.run(s, 30)
	T.check("Kettenblitz: waits without an enemy in reach (450)", s.abilities.find(103).casts == 0)
	# rank 6: every strike also hits the enemies around its target for 60 %
	s = _with(103, 6)
	H = s.horde
	v = s.abilities.find(103).values(s)
	var one: int = H.ids[T.dummy(s, 200.0, 0.0, 5000.0)]
	var two: int = H.ids[T.dummy(s, 200.0, 60.0, 5000.0)]
	ok = _until(s, "ab_chain", 5)
	var want := float(U.gm_round(v["damage"])) + float(U.gm_round(v["damage"] * 0.6))
	T.check("Kettenblitz: from rank 6 a strike splashes 60 % on the enemies around its target", ok and T.events(s, "ab_chain")[0]["big"]
		and T.near(H.hp[H.index_of(one)], 5000.0 - want) and T.near(H.hp[H.index_of(two)], 5000.0 - want), "%f / %f, want %f" % [5000.0 - H.hp[H.index_of(one)], 5000.0 - H.hp[H.index_of(two)], want])

func test_nova() -> void:
	var s := _with(104)
	var H := s.horde
	var f: Form = s.abilities.find(104)
	T.run(s, 60)
	T.check("Frostnova: waits without an enemy", f.casts == 0)
	var far_i: int = T.dummy(s, 300.0, 0.0, 1000.0)
	T.run(s, 30)
	T.check("Frostnova: waits while the enemy stands outside its circle", f.casts == 0 and T.near(H.hp[far_i], 1000.0))
	var inside: int = H.ids[T.dummy(s, 150.0, 0.0, 1000.0)]
	var edge: int = H.ids[T.dummy(s, 190.0, 0.0, 1000.0)]
	var ok := _until(s, "ab_nova", 5)
	var i := H.index_of(inside)
	var e: Dictionary = T.events(s, "ab_nova")[0] if ok else {}
	T.check("Frostnova: bursts as soon as an enemy stands in the circle (radius 165)", ok and f.casts == 1 and T.near(e["radius"], 165.0) and e["el"] == 1 and not e["big"])
	T.check("Frostnova: hurts everyone in the circle (75)", T.near(H.hp[i], 1000.0 - 75.0), "%f" % H.hp[i])
	T.check("Frostnova: slows to 35 % for 150 steps", T.near(H.slow_factor[i], 0.35) and H.slow_time[i] > 145.0 and H.slow_time[i] <= 150.0, "%f %f" % [H.slow_factor[i], H.slow_time[i]])
	T.check("Frostnova: normal enemies freeze for 0.8 s", H.hit_stun[i] > 0.7 and H.frozen[i] > 0.7)
	T.check("Frostnova: an enemy just outside the circle stays untouched", T.near(H.hp[H.index_of(edge)], 1000.0) and T.near(H.slow_time[H.index_of(edge)], 0.0))
	T.check("Frostnova: the cooldown starts (120 steps)", f.cooldown > 115.0 and f.cooldown <= 120.0)
	s = _with(104, 6)
	H = s.horde
	var wide: int = H.ids[T.dummy(s, 280.0, 0.0, 1000.0)]
	ok = _until(s, "ab_nova", 5)
	T.check("Frostnova: from rank 6 the circle is big (radius 296)", ok and T.events(s, "ab_nova")[0]["big"] and H.hp[H.index_of(wide)] < 1000.0)

func test_begleiter() -> void:
	var s := _with(720)
	var H := s.horde
	var f: FormBegleiter = s.abilities.find(720)
	var C := AbilityData.cfg("begleiter")
	var v := f.values(s)
	T.run(s, 90)
	T.check("Glutmotte: stays at her side without an enemy", f.st == FormBegleiter.HOME and U.pdist(f.x, f.y, s.hero.x, s.hero.y) < 40.0)
	var far_id: int = H.ids[T.dummy(s, 300.0, 0.0, 1000.0)]
	T.run(s, 120)
	T.check("Glutmotte: an enemy beyond its reach (240) is left alone", f.st == FormBegleiter.HOME and T.near(H.hp[H.index_of(far_id)], 1000.0))
	var torch: int = H.ids[T.dummy(s, 150.0, 0.0, 1000.0)]
	var touching: int = H.ids[T.dummy(s, 170.0, 0.0, 1000.0)]
	var apart: int = H.ids[T.dummy(s, 150.0, 200.0, 1000.0)]
	var ok := _until(s, "ab_perch", 240)
	T.check("Glutmotte: flies to the nearest enemy and sits on it", ok and f.st == FormBegleiter.SITTING and f.target == torch)
	# four seconds on the torch: a bite every half second
	var ticks := 0
	var left_at := -1
	for n in 300:
		s.events.clear()
		s.step({})
		ticks += T.events(s, "ab_tick").size()
		if f.st != FormBegleiter.SITTING:
			left_at = n
			break
	var bite := float(U.gm_round(maxf(1.0, v["damage"] * C["motte_part"])))
	var ti := H.index_of(torch)
	var lost := 1000.0 - H.hp[ti]
	T.check("Glutmotte: sits four seconds and bites every half second", ticks >= 8 and ticks <= 9 and left_at >= 236 and left_at <= 244, "%d ticks, left after %d steps" % [ticks, left_at])
	T.check("Glutmotte: every bite deals 30 % of its damage, the torch burns on top", lost >= ticks * bite and lost < ticks * bite + 4.0 * v["damage"] * C["motte_burn_part"] + 1.0 and T.near(bite, 4.0),
		"lost %f, bite %f" % [lost, bite])
	T.check("Glutmotte: the torch burns (20 % of its damage a second)", H.burn_time[ti] > 0.0 and T.near(H.burn_dps[ti], v["damage"] * C["motte_burn_part"], 0.001))
	T.check("Glutmotte: who touches the torch catches fire, who stands apart does not", H.burn_time[H.index_of(touching)] > 0.0 and T.near(H.burn_time[H.index_of(apart)], 0.0)
		and H.hp[H.index_of(touching)] > 1000.0 - 4.0 * v["damage"] * C["motte_burn_part"] - 1.0)
	T.check("Glutmotte: then it rests (80 % of its interval)", f.st == FormBegleiter.HOME and T.near(f.cd, v["every"] * C["motte_rest"], 0.02), "%f" % f.cd)
	var again := -1
	for n in 400:
		s.events.clear()
		s.step({})
		if not T.events(s, "ab_perch").is_empty():
			again = n
			break
	T.check("Glutmotte: and looks for the next torch after the rest", again > int(v["every"] * C["motte_rest"] * 60.0) - 2, "after %d steps" % again)

func test_aura() -> void:
	var s := _with(702)
	var H := s.horde
	var f: FormAura = s.abilities.find(702)
	var C := AbilityData.cfg("aura")
	var v := f.values(s)
	T.dummy(s, 200.0, 0.0, 1000.0)
	T.run(s, 180)
	T.check("Elmsfeuer: waits while nobody stands in its circle (radius 75)", f.casts == 0 and T.near(v["radius"], 75.0))
	# a row: the first in the circle, the others a jump apart each
	s = _with(702)
	H = s.horde
	f = s.abilities.find(702)
	var ids: Array = []
	for k in 4:
		ids.append(H.ids[T.dummy(s, 60.0 + k * 60.0, 0.0, 1000.0)])
	T.run(s, 58)
	T.check("Elmsfeuer: no spark before a second has passed", f.casts == 0)
	var ok := _until(s, "ab_spark", 5)
	var hit := float(U.gm_round(maxf(1.0, v["damage"] * C["elm_part"])))
	var lost: Array = []
	var shocked := true
	for k in 4:
		var i := H.index_of(ids[k])
		lost.append(1000.0 - H.hp[i])
		if k < 3:
			shocked = shocked and H.shock_time[i] > 30.0 and H.shock_time[i] <= 36.0
	T.check("Elmsfeuer: once a second a spark jumps to an enemy in the circle and on to two more", ok and f.targets(1) == 3 and (T.events(s, "ab_spark")[0]["points"] as PackedVector2Array).size() == 3
		and T.near(lost[0], hit) and T.near(lost[1], hit) and T.near(lost[2], hit) and T.near(lost[3], 0.0), str(lost))
	T.check("Elmsfeuer: a spark deals 120 % of its damage (42)", T.near(hit, 42.0))
	T.check("Elmsfeuer: the struck are shocked for 0.6 s", shocked)
	T.check("Elmsfeuer: one enemy more from rank 4, another from rank 8", f.targets(3) == 3 and f.targets(4) == 4 and f.targets(7) == 4 and f.targets(8) == 5)
	T.run(s, 130)
	T.check("Elmsfeuer: a spark every second", f.casts == 3, "%d" % f.casts)

func test_schild() -> void:
	var s := _with(302)
	var H := s.horde
	var hero := s.hero
	var f: FormSchild = s.abilities.find(302)
	T.check("Splitterschild: the shell is full when learned (16)", T.near(f.cap, 16.0) and T.near(f.cur, 16.0))
	var close: int = H.ids[T.dummy(s, 90.0, 0.0, 1000.0)]
	var away: int = H.ids[T.dummy(s, 200.0, 0.0, 1000.0)]
	T.run(s, 2)
	var life := hero.hp
	hero.receive(s, 10.0, 0.0, hero.x + 50.0, hero.y, "Test")
	T.check("Splitterschild: takes a hit before her life", T.near(hero.hp, life) and T.near(f.cur, 6.0) and s.hits_taken == 0 and T.events(s, "ab_shield_hit").size() == 1)
	hero.hurt_blink = 0.0
	hero.receive(s, 10.0, 0.0, hero.x + 50.0, hero.y, "Test")
	T.check("Splitterschild: what it cannot take reaches her", T.near(hero.hp, life - 4.0) and T.near(f.cur, 0.0) and s.hits_taken == 1, "%f" % (life - hero.hp))
	var e: Array = T.events(s, "ab_shield_break")
	T.check("Splitterschild: breaking, it bursts against everyone close by (31, radius 110)", e.size() == 1 and f.breaks == 1 and T.near(H.hp[H.index_of(close)], 1000.0 - 31.0)
		and T.near(H.hp[H.index_of(away)], 1000.0) and e[0]["el"] == 1, "%f" % H.hp[H.index_of(close)])
	T.run(s, 410)
	T.check("Splitterschild: stays empty for seven seconds", T.near(f.cur, 0.0))
	T.run(s, 12)
	T.check("Splitterschild: refills after seven seconds without a hit", T.near(f.cur, f.cap))
	hero.receive(s, 20.0, 0.0, hero.x + 50.0, hero.y, "Test")
	T.run(s, 300)
	hero.guard_time = 0.0
	hero.receive(s, 1.0, 0.0, hero.x + 50.0, hero.y, "Test")
	T.run(s, 300)
	T.check("Splitterschild: every hit starts the wait anew", T.near(f.cur, 0.0))
	T.run(s, 130)
	T.check("Splitterschild: then it is whole again", T.near(f.cur, f.cap))
	hero.receive(s, 10.0, 0.0, hero.x + 50.0, hero.y, "Test")
	s.abilities.learn(s, 302)
	T.check("Splitterschild: a new rank adds what it gains (22, 12 left)", T.near(f.cap, 22.0) and T.near(f.cur, 12.0), "%f / %f" % [f.cur, f.cap])
