extends RefCounted
## Tests of the abilities of their own (K81 package 2, rest): every form in every element, against the rules of the
## GameMaker scripts named in the form scripts (scripts/form_<key>). Called from run_tests.gd.

var T                              # the runner (run_tests.gd): check, near, quiet, run, dummy, events

func run_all(runner) -> void:
	T = runner
	test_values_all()
	test_geschoss_own()
	test_faecher_own()
	test_strahl_own()
	test_kette_own()
	test_nova_own()
	test_regen_own()
	test_flaeche_own()
	test_wirbel_own()
	test_welle_own()
	test_wesen_own()
	test_heilung()

## A quiet run in which only this ability acts (her blade rests).
func _with(id: int, rank: int = 1) -> Sim:
	var s: Sim = T.quiet()
	s.heavy.enabled = false
	s.abilities.enabled = true
	s.abilities.give(s, id, rank)
	s.progress.xp_needed = 1.0e9     # no level-up window stops the run
	s.take_events()
	return s

## Runs n steps and keeps every event of them.
func _run(s: Sim, n: int) -> Array:
	var all: Array = []
	for i in n:
		s.step({})
		all.append_array(s.take_events())
	return all

func _count(evs: Array, kind: String) -> int:
	var n := 0
	for e in evs:
		if e["t"] == kind:
			n += 1
	return n

## The values of every active and passive ability of the catalog at every rank, against the template.
func test_values_all() -> void:
	var ref: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/abilities_reference.json"))
	var powers: Array = ref["powers"]
	var bad: Array = []
	var n := 0
	for side in ["active", "passive"]:
		for key in ref[side]:
			var id := int(key)
			if not AbilityData.has(id):
				bad.append("%d missing" % id)
				continue
			n += 1
			for p in powers.size():
				for lv in range(1, AbilityData.MAX_RANK + 1):
					var want: Dictionary = ref[side][key][p][lv - 1]
					var got: Dictionary = AbilityData.values(id, lv, powers[p]) if side == "active" else AbilityData.passive(id, lv, powers[p])
					for k in want:
						if not got.has(k) or absf(float(got[k]) - float(want[k])) > 0.0005:
							bad.append("%d %s rank %d: %s, template %s" % [id, k, lv, str(got.get(k)), str(want[k])])
	T.check("values: all %d abilities of the catalog, ranks 1 to 9 as in the template" % n, bad.is_empty() and n > 100, ", ".join(bad.slice(0, 3)))
	T.check("values: Durchschlag from rank 6 (Spuerklinge)", not AbilityData.values(401, 5, 0.0)["pierce"] and AbilityData.values(401, 6, 0.0)["pierce"])

func test_geschoss_own() -> void:
	var C := AbilityData.cfg("geschoss")
	# Spuerklinge: the blade seeks the strongest and leaves the small one in front alone
	var s := _with(401)
	var H := s.horde
	var weak: int = H.ids[T.dummy(s, 110.0, 0.0, 1000.0)]
	var big: int = H.ids[T.dummy(s, 260.0, 20.0, 3000.0)]
	var evs := _run(s, 120)
	T.check("Spuerklinge: casts by itself", _count(evs, "ab_cast") >= 1)
	T.check("Spuerklinge: strikes the strongest", H.hp[H.index_of(big)] < 3000.0)
	T.check("Spuerklinge: flies past the small one", T.near(H.hp[H.index_of(weak)], 1000.0))
	# Eisblume: strikes, grows, slows; the enemy in its heart makes it burst and freezes
	s = _with(601)
	H = s.horde
	var foe: int = H.ids[T.dummy(s, 160.0, 0.0, 5000.0)]
	evs = _run(s, 30)
	var f: Form = s.abilities.find(601)
	var field := false
	for t in f.things:
		if t["look"] == "field":
			field = true
	var i := H.index_of(foe)
	T.check("Eisblume: strikes and grows into a flower", field and H.hp[i] < 5000.0)
	T.check("Eisblume: slows who stands near it", H.slow_time[i] > 0.0 and H.slow_factor[i] <= C["bloom_chill"] + 0.001)
	evs = _run(s, 40)
	T.check("Eisblume: bursts when an enemy stands in its heart and freezes it", _count(evs, "ab_burst") == 1 and H.frozen[H.index_of(foe)] > 0.0)
	# Donnerkeil: one bolt into the strongest, as heavy as all shots, it is stunned
	s = _with(602, 5)
	H = s.horde
	var small: int = H.ids[T.dummy(s, 90.0, 0.0, 1000.0)]
	var strong_one: int = H.ids[T.dummy(s, 250.0, -40.0, 10000.0)]
	var v := AbilityData.values(602, 5, s.hero.power)
	evs = _run(s, 20)
	var st := H.index_of(strong_one)
	T.check("Donnerkeil: no flight, one bolt into the strongest", _count(evs, "ab_strike") == 1 and T.near(10000.0 - H.hp[st], v["damage"] * v["stages"], 1.0))
	T.check("Donnerkeil: two shots at rank 5 make the one bolt twice as heavy", int(v["stages"]) == 2)
	T.check("Donnerkeil: the struck one is stunned", H.hit_stun[st] > 0.5)
	T.check("Donnerkeil: the small one is left alone", T.near(H.hp[H.index_of(small)], 1000.0))
	# Rammwind: the gust grabs the first enemy and hurls it through the one behind
	s = _with(603)
	H = s.horde
	var front: int = H.ids[T.dummy(s, 100.0, 0.0, 5000.0)]
	var behind: int = H.ids[T.dummy(s, 190.0, 0.0, 5000.0)]
	var x0 := H.x[H.index_of(front)]
	evs = _run(s, 50)
	var fi := H.index_of(front)
	var bi := H.index_of(behind)
	T.check("Rammwind: grabs the first and hurls it on", H.x[fi] > x0 + 100.0 and H.hp[fi] < 5000.0)
	T.check("Rammwind: who it is hurled through is struck and pushed aside", H.hp[bi] < 5000.0 and absf(H.y[bi] - H.y[fi]) > 4.0)
	# Walzstein: rolls over a row and lies there as a rock
	s = _with(604)
	H = s.horde
	var row: Array = []
	for k in 3:
		row.append(H.ids[T.dummy(s, 80.0 + k * 40.0, 0.0, 5000.0)])
	evs = _run(s, 200)
	var hit_all := true
	for id in row:
		if H.hp[H.index_of(id)] >= 5000.0:
			hit_all = false
	f = s.abilities.find(604)
	var rock := false
	for t in f.things:
		if t["look"] == "rock" and t["st"] == 1:
			rock = true
	T.check("Walzstein: rolls over the whole row", hit_all)
	T.check("Walzstein: lies as a rock where it stopped", rock and _count(evs, "ab_land") >= 1)
	# Pilgerlicht: strikes and comes back as a healing spark
	s = _with(605)
	H = s.horde
	T.dummy(s, 150.0, 0.0, 5000.0)
	s.hero.hp = 50.0
	evs = _run(s, 150)
	T.check("Pilgerlicht: the spark comes back and heals her", _count(evs, "ab_heal") >= 1 and s.hero.hp > 50.0)
	# Seelenfresser: eats a row of weak enemies, no body stays, every bite heals
	s = _with(606)
	H = s.horde
	for k in 3:
		T.dummy(s, 70.0 + k * 30.0, 0.0, 5.0)
	s.hero.hp = 50.0
	evs = _run(s, 80)
	var eaten := 0
	for e in evs:
		if e["t"] == "enemy_death" and e.get("eaten", false):
			eaten += 1
	T.check("Seelenfresser: eats the row, no body stays", eaten == 3)
	T.check("Seelenfresser: every bite heals her", s.hero.hp > 50.0)
	# each own Geschoss carries its element in its events
	s = _with(601)
	T.dummy(s, 150.0, 0.0, 5000.0)
	evs = _run(s, 10)
	var tagged := false
	for e in evs:
		if e["t"] == "ab_cast":
			tagged = e["el"] == 1 and e["form"] == "geschoss" and e["id"] == 601
	T.check("Eisblume: its events carry form and element", tagged)

## A dummy at distance d in direction a (degrees of the game) from the hero.
func _at(s: Sim, d: float, a: float, life: float) -> int:
	return s.horde.ids[T.dummy(s, U.ldx(d, a), U.ldy(d, a), life)]

func _hp(s: Sim, id: int) -> float:
	return s.horde.hp[s.horde.index_of(id)]

func test_faecher_own() -> void:
	var C := AbilityData.cfg("faecher")
	# Klingenfaecher: four knives straddle the aim; one strikes the first enemy on its line and stops there
	var s := _with(402)
	var a := _at(s, 180.0, 0.0, 5000.0)
	var b := _at(s, 240.0, 10.0, 5000.0)
	var c := _at(s, 320.0, 10.0, 5000.0)
	var evs := _run(s, 60)
	T.check("Klingenfaecher: four knives in a fan", _count(evs, "ab_cast") == 1 and s.abilities.find(402).casts == 1)
	T.check("Klingenfaecher: a knife strikes the first on its line and stops", _hp(s, b) < 5000.0 and T.near(_hp(s, c), 5000.0) and T.near(_hp(s, a), 5000.0))
	s = _with(402, 6)
	a = _at(s, 150.0, 0.0, 5000.0)
	b = _at(s, 250.0, 0.0, 5000.0)
	_run(s, 60)
	T.check("Klingenfaecher: from rank 6 the knives fly through normal enemies", _hp(s, a) < 5000.0 and _hp(s, b) < 5000.0)
	# Glutodem: a breath of six ticks; who stands in the cone is hit again and again and burns, who stands beside it not
	s = _with(610)
	var H := s.horde
	var inside := _at(s, 60.0, 0.0, 50000.0)
	var beside := _at(s, 100.0, -60.0, 50000.0)
	evs = _run(s, 70)
	var v := AbilityData.values(610, 1, s.hero.power)
	T.check("Glutodem: a breath of six ticks", _count(evs, "ab_breath") == 6)
	T.check("Glutodem: who stands in the cone is hit every tick and burns",
		50000.0 - _hp(s, inside) >= 6.0 * v["damage"] * C["breath_part"] - 1.0 and H.burn_time[H.index_of(inside)] > 0.0)
	T.check("Glutodem: who stands beside the cone is spared", T.near(_hp(s, beside), 50000.0))
	# Kristallfaecher: who stands near takes three crystals and freezes; farther off one only slows
	s = _with(611)
	H = s.horde
	var near := _at(s, 30.0, 0.0, 50000.0)
	var far := _at(s, 150.0, 50.0, 50000.0)
	_run(s, 40)
	T.check("Kristallfaecher: three crystals in the near one freeze it", H.frozen[H.index_of(near)] > 0.0)
	var fi := H.index_of(far)
	T.check("Kristallfaecher: farther off a crystal only slows", _hp(s, far) < 50000.0 and H.frozen[fi] <= 0.0 and H.slow_time[fi] > 0.0 and H.slow_factor[fi] <= C["cry_chill"] + 0.001)
	# Blitzschere: the blades close; each strikes whom it sweeps over, where they meet the enemy is stunned
	s = _with(612)
	H = s.horde
	var mid := _at(s, 100.0, 0.0, 50000.0)
	var left := _at(s, 150.0, 30.0, 50000.0)
	var right := _at(s, 150.0, -30.0, 50000.0)
	evs = _run(s, 32)
	v = AbilityData.values(612, 1, s.hero.power)
	var blade: float = v["damage"] * C["shear_part"]
	T.check("Blitzschere: each blade strikes whom it sweeps over once", T.near(50000.0 - _hp(s, left), blade, 1.0) and T.near(50000.0 - _hp(s, right), blade, 1.0))
	T.check("Blitzschere: where they meet the enemy is stunned", _count(evs, "ab_snap") == 1 and H.hit_stun[H.index_of(mid)] > 0.3 and _hp(s, mid) < 50000.0)
	# Schwalbenflug: the swallows fly through a whole row and push each one back
	s = _with(613)
	H = s.horde
	var row: Array = []
	var x0: Array = []
	for k in 3:
		row.append(_at(s, 100.0 + k * 60.0, 0.0, 50000.0))
		x0.append(H.x[H.index_of(row[k])])
	_run(s, 40)
	var through := true
	var pushed := true
	for k in 3:
		var i := H.index_of(row[k])
		through = through and H.hp[i] < 50000.0
		pushed = pushed and H.x[i] > x0[k] + 5.0
	T.check("Schwalbenflug: the swallows fly through the whole row", through)
	T.check("Schwalbenflug: each one is pushed back", pushed)
	# Geroellwurf: three rocks land, strike where they land and roll on over who stands behind
	s = _with(614)
	H = s.horde
	var under := _at(s, 188.0, 0.0, 50000.0)
	var behind := _at(s, 260.0, 0.0, 50000.0)
	evs = _run(s, 60)
	T.check("Geroellwurf: three rocks land", _count(evs, "ab_land") == 3)
	_run(s, 60)
	T.check("Geroellwurf: a rock strikes where it lands and rolls on over the one behind", _hp(s, under) < 50000.0 and _hp(s, behind) < 50000.0)
	# Sternensaat: the stars lie; an enemy that steps on one makes a pillar of light rise
	s = _with(615)
	H = s.horde
	_at(s, 300.0, 0.0, 50000.0)
	_run(s, 40)
	var f: Form = s.abilities.find(615)
	var star: Dictionary = {}
	for t in f.things:
		if t["st"] == 1:
			star = t
			break
	T.check("Sternensaat: the grains lie as stars", not star.is_empty() and f.things.size() == 4)
	if not star.is_empty():
		var walker := _at(s, U.pdist(s.hero.x, s.hero.y, star["x"], star["y"]), U.pdir(s.hero.x, s.hero.y, star["x"], star["y"]), 50000.0)
		evs = _run(s, 4)
		T.check("Sternensaat: who steps on a star raises a pillar of light", _count(evs, "ab_pillar") == 1 and _hp(s, walker) < 50000.0 and star["st"] == 3)
	# Nachtkrallen: three rips through who stands close in front, each gives her a little life
	s = _with(616)
	H = s.horde
	var front := _at(s, 40.0, 0.0, 50000.0)
	var aside := _at(s, 58.0, -31.0, 50000.0)
	var back := _at(s, 40.0, 180.0, 50000.0)
	s.hero.hp = 50.0
	evs = _run(s, 30)
	v = AbilityData.values(616, 1, s.hero.power)
	var rip: float = v["damage"] * 4.0 / C["claw_n"] * C["claw_part"]
	var healed := 0.0
	for e in evs:
		if e["t"] == "ab_heal":
			healed += e["amount"]
	T.check("Nachtkrallen: three rips through those in front", _count(evs, "ab_claw") == 3 and T.near(50000.0 - _hp(s, front), 3.0 * rip, 1.0) and _hp(s, aside) < 50000.0)
	T.check("Nachtkrallen: who stands behind her is spared", T.near(_hp(s, back), 50000.0))
	T.check("Nachtkrallen: every one struck gives her a little life", T.near(healed, 3.0 * 2.0 * C["claw_heal"], 0.01))
	# its events carry form and element
	s = _with(610)
	_at(s, 60.0, 0.0, 50000.0)
	evs = _run(s, 5)
	var tagged := false
	for e in evs:
		if e["t"] == "ab_cast":
			tagged = e["el"] == 0 and e["form"] == "faecher" and e["id"] == 610
	T.check("Glutodem: its events carry form and element", tagged)

func test_strahl_own() -> void:
	var C := AbilityData.cfg("strahl")
	# Stahllanze: everyone on the line at once, nobody beside it
	var s := _with(403)
	var on: Array = []
	for k in 3:
		on.append(_at(s, 100.0 + k * 100.0, 0.0, 50000.0))
	var off := _at(s, 160.0, 25.0, 50000.0)
	var evs := _run(s, 3)
	var v := AbilityData.values(403, 1, s.hero.power)
	var all := true
	for id in on:
		all = all and T.near(50000.0 - _hp(s, id), v["damage"], 1.0)
	T.check("Stahllanze: everyone on the line is struck at once", all and _count(evs, "ab_line") == 1)
	T.check("Stahllanze: who stands beside the line is spared", T.near(_hp(s, off), 50000.0))
	# Flammenpeitsche: the lash strikes, then the strip burns
	s = _with(620)
	var H := s.horde
	var foe := _at(s, 120.0, 0.0, 50000.0)
	evs = _run(s, 70)
	v = AbilityData.values(620, 1, s.hero.power)
	T.check("Flammenpeitsche: the lash strikes and the strip burns", 50000.0 - _hp(s, foe) >= v["damage"] * (C["whip_part"] + C["whip_tick_part"]) - 1.0 and _count(evs, "ab_strip") >= 1 and H.burn_time[H.index_of(foe)] > 0.0)
	# Frostlanze: flies at the strongest; a slowed one takes twice
	s = _with(123)
	H = s.horde
	var big := _at(s, 200.0, 11.0, 50000.0)
	var small := _at(s, 100.0, -60.0, 1000.0)
	H.slow_time[H.index_of(big)] = 600.0
	evs = _run(s, 30)
	v = AbilityData.values(123, 1, s.hero.power)
	T.check("Frostlanze: flies at the strongest and leaves the small one beside", _hp(s, big) < 50000.0 and T.near(_hp(s, small), 1000.0))
	T.check("Frostlanze: a slowed enemy takes twice", T.near(50000.0 - _hp(s, big), 2.0 * v["damage"], 1.0))
	# Blitzschneise: first only the line, a second later the strike, the struck one is stunned
	s = _with(622)
	H = s.horde
	foe = _at(s, 150.0, 0.0, 50000.0)
	_run(s, 30)
	var before := _hp(s, foe)
	evs = _run(s, 40)
	v = AbilityData.values(622, 1, s.hero.power)
	T.check("Blitzschneise: first only the thin line", T.near(before, 50000.0))
	T.check("Blitzschneise: a second later the strike, it stuns", T.near(50000.0 - _hp(s, foe), v["damage"] * C["gash_part"], 1.0) and H.hit_stun[H.index_of(foe)] > 0.0)
	# Schnittwind: ten cuts, each strikes once and pushes along
	s = _with(623)
	H = s.horde
	foe = _at(s, 150.0, 0.0, 50000.0)
	var x0 := H.x[H.index_of(foe)]
	_run(s, 60)
	v = AbilityData.values(623, 1, s.hero.power)
	T.check("Schnittwind: ten small cuts", T.near(50000.0 - _hp(s, foe), C["cut_n"] * roundf(v["damage"] * C["cut_part"]), 1.0))
	T.check("Schnittwind: the cuts push it along", H.x[H.index_of(foe)] > x0 + 3.0)
	# Erdspalte: a first small hit, held and drawn to the rift, a heavy blow when it closes
	s = _with(624)
	H = s.horde
	_at(s, 80.0, 0.0, 50000.0)
	foe = _at(s, 150.0, -20.0, 50000.0)
	H.x[H.index_of(foe)] = s.hero.x + 150.0     # where it was put, even if the spawn found the place taken
	H.y[H.index_of(foe)] = s.hero.y - 20.0
	var y0 := H.y[H.index_of(foe)]
	evs = _run(s, 74)
	v = AbilityData.values(624, 1, s.hero.power)
	T.check("Erdspalte: a first hit and the blow when it closes", T.near(50000.0 - _hp(s, foe), v["damage"] * (C["rift_first"] + C["rift_part"]), 1.0) and _count(evs, "ab_rift") == 2)
	T.check("Erdspalte: who falls in is drawn to the rift", absf(H.y[H.index_of(foe)] - s.hero.y) < 12.0 and absf(y0 - s.hero.y) > 18.0)
	# Spiegelstrahl: mirrored at the edges, piece after piece
	s = _with(625)
	H = s.horde
	foe = _at(s, 120.0, 0.0, 50000.0)
	evs = _run(s, 40)
	v = AbilityData.values(625, 1, s.hero.power)
	var pieces := 0
	for e in evs:
		if e["t"] == "ab_line" and e["style"] == "mirror":
			pieces += 1
	T.check("Spiegelstrahl: mirrored at the edges of the picture, piece after piece", pieces == int(C["mir_n"]) + int(C["mir_more"]))
	T.check("Spiegelstrahl: a piece strikes who stands on it", 50000.0 - _hp(s, foe) >= v["damage"] * C["mir_part"] - 1.0)
	# Schnitter: a weak one dies at once, a strong one is cursed; who dies under the curse gives a soul that heals
	s = _with(626)
	H = s.horde
	var weak := _at(s, 100.0, 0.0, 10.0)
	var strong_one := _at(s, 180.0, 0.0, 50000.0)
	_run(s, 20)
	var si := H.index_of(strong_one)
	T.check("Schnitter: a weak normal enemy dies at once", H.index_of(weak) < 0)
	T.check("Schnitter: a strong one is cursed", si >= 0 and H.curse_until[si] > s.time and H.curse_by[si] == 626)
	s.hero.hp = 50.0
	H.hp[si] = 0.0
	evs = _run(s, 90)
	T.check("Schnitter: who dies under the curse gives a soul that heals her", _count(evs, "ab_heal") >= 1 and s.hero.hp > 50.0)
	# its events carry form and element
	s = _with(123)
	_at(s, 150.0, 0.0, 50000.0)
	evs = _run(s, 3)
	var tagged := false
	for e in evs:
		if e["t"] == "ab_cast":
			tagged = e["el"] == 1 and e["form"] == "strahl" and e["id"] == 123
	T.check("Frostlanze: its events carry form and element", tagged)

func test_kette_own() -> void:
	var C := AbilityData.cfg("kette")
	# Sprungklinge: five enemies one after the other at rank 1 (four jumps), the sixth is left
	var s := _with(404)
	var H := s.horde
	var row: Array = []
	for k in 6:
		row.append(_at(s, 80.0 + k * 60.0, 0.0, 50000.0))
	_run(s, 60)
	var v := AbilityData.values(404, 1, s.hero.power)
	var five := true
	for k in 5:
		five = five and T.near(50000.0 - _hp(s, row[k]), v["damage"], 1.0)
	T.check("Sprungklinge: bounces through five enemies at rank 1", five)
	T.check("Sprungklinge: the sixth is left", T.near(_hp(s, row[5]), 50000.0))
	# Lunte: creeps to both, then both go up one after the other and burn
	s = _with(630)
	H = s.horde
	var a := _at(s, 80.0, 0.0, 50000.0)
	var b := _at(s, 160.0, 0.0, 50000.0)
	var evs := _run(s, 70)
	v = AbilityData.values(630, 1, s.hero.power)
	T.check("Lunte: both linked go up one after the other", _count(evs, "ab_burst") == 2 and 50000.0 - _hp(s, a) >= v["damage"] * C["fuse_part"] - 1.0 and 50000.0 - _hp(s, b) >= v["damage"] * C["fuse_part"] - 1.0)
	T.check("Lunte: and burn", H.burn_time[H.index_of(a)] > 0.0 and H.burn_time[H.index_of(b)] > 0.0)
	# Kaeltebruecke: a wall of ice between two enemies pushes away who touches it and slows it
	s = _with(631)
	H = s.horde
	_at(s, 80.0, 0.0, 50000.0)
	_at(s, 180.0, 0.0, 50000.0)
	_run(s, 32)
	var f: Form = s.abilities.find(631)
	var walls := 0
	for t in f.things:
		walls += (t.get("walls", []) as Array).size()
	T.check("Kaeltebruecke: a wall of ice stands between the two", walls == 1)
	var w := _at(s, 130.0, 4.0, 50000.0)
	H.x[H.index_of(w)] = s.hero.x + 130.0
	H.y[H.index_of(w)] = s.hero.y + 4.0
	var wy := H.y[H.index_of(w)]
	_run(s, 10)
	var wi := H.index_of(w)
	T.check("Kaeltebruecke: who touches the wall is pushed away and slowed", H.y[wi] > wy + 2.0 and H.slow_time[wi] > 0.0, "dy %f slow %f" % [H.y[wi] - wy, H.slow_time[wi]])
	# Boeenwurf: the first is thrown against the second, that one against the third
	s = _with(633)
	H = s.horde
	var first := _at(s, 80.0, 0.0, 50000.0)
	_at(s, 170.0, 0.0, 50000.0)
	var third := _at(s, 260.0, 0.0, 50000.0)
	var fx0 := H.x[H.index_of(first)]
	_run(s, 60)
	T.check("Boeenwurf: the first enemy is thrown on", H.x[H.index_of(first)] > fx0 + 40.0)
	T.check("Boeenwurf: down the row like skittles", _hp(s, third) < 50000.0)
	# Prellstein: hops from enemy to enemy, the last impact shakes all round it
	s = _with(634)
	H = s.horde
	row = []
	for k in 4:
		row.append(_at(s, 80.0 + k * 75.0, 0.0, 50000.0))
	evs = _run(s, 80)
	v = AbilityData.values(634, 1, s.hero.power)
	T.check("Prellstein: four hops and a quake at the end", _count(evs, "ab_land") == 4 and _count(evs, "ab_burst") == 1)
	T.check("Prellstein: the first impact is the lightest", T.near(50000.0 - _hp(s, row[0]), v["damage"] * C["rock_part"], 1.0))
	# Sternzeichen: three stars, then the field between them flares
	s = _with(635)
	H = s.horde
	var stars: Array = [_at(s, 100.0, 0.0, 50000.0), _at(s, 190.0, 30.0, 50000.0), _at(s, 190.0, -30.0, 50000.0)]
	evs = _run(s, 70)
	v = AbilityData.values(635, 1, s.hero.power)
	var all := true
	for id in stars:
		all = all and T.near(50000.0 - _hp(s, id), v["damage"] * (C["sign_part"] + C["sign_field"]), 1.0)
	T.check("Sternzeichen: every star is struck, then the field flares over all of them", all and _count(evs, "ab_flare") == 1)
	# Schicksalsband: what strikes one strikes the others too
	s = _with(636)
	H = s.horde
	row = []
	for k in 5:
		row.append(_at(s, 80.0 + k * 40.0, 0.0, 50000.0))
	_run(s, 3)
	var before := _hp(s, row[4])
	H.damage(s, H.index_of(row[0]), 1000.0, 0, 0.0)
	_run(s, 2)
	T.check("Schicksalsband: a blow on one is shared by the others", T.near(before - _hp(s, row[4]), 1000.0 * C["band_total"] / 4.0, 1.0))

## An enemy at distance d in direction a from her, exactly there (spawn_base may set it elsewhere).
func _put(s: Sim, d: float, a: float, life: float) -> int:
	var eid := _at(s, d, a, life)
	var i := s.horde.index_of(eid)
	s.horde.x[i] = s.hero.x + U.ldx(d, a)
	s.horde.y[i] = s.hero.y + U.ldy(d, a)
	return eid

## The sixth passive form (user 22.12.2026): every version heals by its own rule.
func test_heilung() -> void:
	var s := _with(301)
	s.hero.hp = 20.0
	_run(s, 90)
	T.check("Erneuerung: heals every second", s.hero.hp > 20.0, "hp %f" % s.hero.hp)
	var slow: float = s.hero.hp - 20.0
	_run(s, 300)
	var before: float = s.hero.hp
	_run(s, 120)
	T.check("Erneuerung: three times as much after a while without a hit", s.hero.hp - before >= 2.0 * slow - 0.01, "%f then %f" % [slow, s.hero.hp - before])
	# Phoenixfeder: part of a hit comes back
	s = _with(750)
	s.hero.receive(s, 30.0, 0.0, s.hero.x + 50.0, s.hero.y, "Test", true)
	var after: float = s.hero.hp
	var lost: float = s.hero.max_hp - after
	_run(s, 360)
	var share: float = AbilityData.passive(750, 1, s.hero.power)["share"]
	T.check("Phoenixfeder: part of the hit comes back", lost > 0.0 and T.near(s.hero.hp - after, lost * share, 1.5), "lost %f back %f" % [lost, s.hero.hp - after])
	# Eisherz: a large heal below 40 %, not again at once
	s = _with(751)
	s.hero.hp = s.hero.max_hp * 0.3
	before = s.hero.hp
	_run(s, 5)
	var part: float = AbilityData.passive(751, 1, s.hero.power)["part"]
	T.check("Eisherz: a large heal when her life is low", T.near(s.hero.hp - before, s.hero.max_hp * part, 1.0), "%f" % (s.hero.hp - before))
	s.hero.hp = s.hero.max_hp * 0.3
	before = s.hero.hp
	_run(s, 60)
	T.check("Eisherz: then it has to gather again", T.near(s.hero.hp, before, 0.1))
	# Herzschlag: every fifth attack that lands
	s = _with(752)
	s.hero.hp = 20.0
	for k in 5:
		s.weapon_hits += 3
		_run(s, 15)
	_run(s, 70)
	T.check("Herzschlag: the fifth attack heals once, however many it strikes", T.near(s.hero.hp - 20.0, AbilityData.passive(752, 1, s.hero.power)["heal"], 0.6), "%f" % (s.hero.hp - 20.0))
	# Aufwind: a roll heals
	s = _with(753)
	s.hero.hp = 20.0
	s.step({"mx": 1.0, "my": 0.0, "dodge": true})
	_run(s, 80)
	T.check("Aufwind: a roll heals", T.near(s.hero.hp - 20.0, AbilityData.passive(753, 1, s.hero.power)["heal"], 0.6), "%f" % (s.hero.hp - 20.0))
	# Heilquelle: a spring under her; standing in it heals
	s = _with(754)
	s.hero.hp = 20.0
	_run(s, 200)
	T.check("Heilquelle: standing in the spring heals", s.hero.hp >= 20.0 + AbilityData.passive(754, 1, s.hero.power)["heal"] * 2.0, "%f" % s.hero.hp)
	# Lichtsamen: the tenth fallen leaves a light, picking it up heals
	s = _with(755)
	s.hero.hp = 20.0
	for k in 10:
		s.abilities.fallen(s, s.hero.x + 200.0, s.hero.y)
	_run(s, 5)
	T.check("Lichtsamen: a light lies where one fell, far away it heals nothing", s.abilities.find(755).things.size() == 1 and T.near(s.hero.hp, 20.0, 0.01))
	var light: Dictionary = s.abilities.find(755).things[0]
	light["x"] = s.hero.x
	light["y"] = s.hero.y
	_run(s, 5)
	T.check("Lichtsamen: picked up it heals", s.hero.hp > 20.5)
	# Seelenmahl: who falls near her gives life, at most some a second
	s = _with(756)
	s.hero.hp = 20.0
	for k in 40:
		s.abilities.fallen(s, s.hero.x + 40.0, s.hero.y)
	_run(s, 70)
	var cap: float = AbilityData.passive(756, 1, s.hero.power)["cap"]
	var one: float = AbilityData.passive(756, 1, s.hero.power)["heal"]
	T.check("Seelenmahl: souls of the near fallen give a little life, no more than some a second", s.hero.hp > 20.5 and s.hero.hp - 20.0 <= one * cap * 2.0 + 0.1, "%f" % (s.hero.hp - 20.0))
	# the offer: a heal among the first that protect her (the second level-up)
	var seen := 0
	for sd in 12:
		var q: Sim = T.quiet(sd + 1)
		q.abilities.enabled = true
		q.abilities.give(q, 101, 1)
		for o in q.offers(3, "levelup"):
			if o.has("id") and AbilityData.form_key(int(o["id"])) == "heilung":
				seen += 1
				break
	T.check("Heilung: offered with the first that protect her in every run", seen == 12, "%d of 12" % seen)

func test_nova_own() -> void:
	var C := AbilityData.cfg("nova")
	# Klingenkranz: everyone in the circle once, nobody outside
	var s := _with(405)
	var H := s.horde
	var v := AbilityData.values(405, 1, s.hero.power)
	var a := _put(s, 80.0, 0.0, 50000.0)
	var far := _put(s, v["radius"] + 60.0, 90.0, 50000.0)
	_run(s, 40)
	T.check("Klingenkranz: hits who stands in the circle once", T.near(50000.0 - _hp(s, a), v["damage"], 1.0))
	T.check("Klingenkranz: not who stands outside", T.near(_hp(s, far), 50000.0))
	# Feuerrad: every spoke that sweeps over an enemy hits it, and it burns
	s = _with(640)
	H = s.horde
	v = AbilityData.values(640, 1, s.hero.power)
	a = _put(s, 80.0, 30.0, 50000.0)
	_run(s, 100)
	var part := roundf(v["damage"] * C["wheel_part"])
	var lost := 50000.0 - _hp(s, a)
	T.check("Feuerrad: the eight spokes of one turn hit it one after the other", lost >= part * 7.0 and lost <= part * 9.0 + v["damage"] * C["wheel_burn_part"] * 2.0 + 2.0, "lost %f part %f" % [lost, part])
	T.check("Feuerrad: and it burns", H.burn_time[H.index_of(a)] > 0.0)
	# Blitzkaefig: the ring sweeps who stands inside out to the wall; who touches it is hit and stunned
	s = _with(642)
	H = s.horde
	v = AbilityData.values(642, 1, s.hero.power)
	a = _put(s, 30.0, 0.0, 50000.0)
	_run(s, 30)
	var ai := H.index_of(a)
	var cr: float = v["radius"] * C["cage_r"]
	var dd := U.pdist(s.hero.x, s.hero.y, H.x[ai], H.y[ai])
	T.check("Blitzkaefig: the ring sweeps who stands inside out to its wall", dd >= cr - 4.0, "dist %f cage %f" % [dd, cr])
	T.check("Blitzkaefig: who touches the wall is hit and stunned", _hp(s, a) < 50000.0 and H.shock_time[ai] > 0.0)
	# Karussell: no grabbing any more; three pulses of damage, each pushes away (user 22.12.2026)
	s = _with(643)
	H = s.horde
	v = AbilityData.values(643, 1, s.hero.power)
	a = _put(s, 60.0, 0.0, 50000.0)
	_run(s, 2)
	s.abilities.find(643).cooldown = 1.0e6
	_run(s, 20)
	ai = H.index_of(a)
	var one := roundf(v["damage"] * C["car_part"])
	dd = U.pdist(s.hero.x, s.hero.y, H.x[ai], H.y[ai])
	T.check("Karussell: the first pulse hurts and pushes away, nobody is carried round", T.near(50000.0 - _hp(s, a), one, 1.0) and dd > 75.0
		and absf(U.adiff(U.pdir(s.hero.x, s.hero.y, H.x[ai], H.y[ai]), 0.0)) < 30.0, "dist %f" % dd)
	_run(s, 140)
	T.check("Karussell: three pulses in all", T.near(50000.0 - _hp(s, a), one * int(C["car_pulses"]), 2.0), "lost %f" % (50000.0 - _hp(s, a)))
	# Dreibeben: three bands one after the other, each farther out and heavier; the third staggers
	s = _with(644)
	H = s.horde
	v = AbilityData.values(644, 1, s.hero.power)
	var R: float = v["radius"]
	var qp: Array = C["quake_part"]
	var row := [_put(s, R * 0.3, 0.0, 50000.0), _put(s, R * 0.62, 120.0, 50000.0), _put(s, R * 1.0, 240.0, 50000.0)]
	var evs := _run(s, 82)
	T.check("Dreibeben: the third band lets stagger", H.hit_stun[H.index_of(row[2])] > 0.0)
	evs.append_array(_run(s, 20))
	var three := _count(evs, "ab_quake") == 3
	for k in 3:
		three = three and T.near(50000.0 - _hp(s, row[k]), roundf(v["damage"] * qp[k]), 1.0)
	T.check("Dreibeben: each band strikes only who stands in it, heavier from band to band", three)
	# Strahlenkranz: marks both, then the strikes of light fall, the first in the direction of the aim
	s = _with(645)
	H = s.horde
	v = AbilityData.values(645, 1, s.hero.power)
	a = _put(s, 70.0, 0.0, 50000.0)
	var b := _put(s, 100.0, 180.0, 50000.0)
	evs = _run(s, 50)
	var pillars: Array = []
	for e in evs:
		if e["t"] == "ab_pillar":
			pillars.append(e)
	var hp_a := roundf(v["damage"] * C["halo_part"])
	T.check("Strahlenkranz: a strike of light falls on each it marked", pillars.size() == 2 and T.near(50000.0 - _hp(s, a), hp_a, 1.0) and T.near(50000.0 - _hp(s, b), hp_a, 1.0))
	T.check("Strahlenkranz: the first falls in the direction of the aim", pillars.size() > 0 and pillars[0]["x"] > s.hero.x)
	# Seelensog: takes life from everyone in the ring; the souls fly back and heal her
	s = _with(646)
	H = s.horde
	v = AbilityData.values(646, 1, s.hero.power)
	a = _put(s, 70.0, 0.0, 50000.0)
	_put(s, 90.0, 90.0, 50000.0)
	s.hero.hp = s.hero.max_hp - 5.0
	evs = _run(s, 90)
	var healed := 0.0
	for e in evs:
		if e["t"] == "ab_heal":
			healed += e["amount"]
	T.check("Seelensog: takes a piece of life from everyone in the ring", T.near(50000.0 - _hp(s, a), roundf(v["damage"] * C["soul_part"]), 1.0))
	T.check("Seelensog: two souls fly back and heal her", T.near(healed, 2.0 * C["soul_heal"], 0.01), "healed %f" % healed)

func test_regen_own() -> void:
	var C := AbilityData.cfg("regen")
	# Klingenregen: three blades at rank 1, each on one enemy round the target, the nearest first
	var s := _with(406)
	var H := s.horde
	var v := AbilityData.values(406, 1, s.hero.power)
	var a := _put(s, 150.0, 0.0, 50000.0)
	var b := _put(s, 190.0, 0.0, 50000.0)
	_run(s, 60)
	var blade := roundf(v["damage"] * C["blade_part"])
	T.check("Klingenregen: three blades, each on one enemy round the target", T.near(50000.0 - _hp(s, a), 2.0 * blade, 1.0) and T.near(50000.0 - _hp(s, b), blade, 1.0))
	# Feuerstern: one big meteor strikes the wide circle with all impacts at once; the crater burns
	s = _with(650)
	H = s.horde
	v = AbilityData.values(650, 1, s.hero.power)
	a = _put(s, 150.0, 0.0, 50000.0)
	var far := _put(s, 150.0 + v["radius"] * C["star_r"] + 60.0, 0.0, 50000.0)
	var evs := _run(s, 76)
	var blast := roundf(v["damage"] * v["stages"] * C["star_part"])
	var lost := 50000.0 - _hp(s, a)
	T.check("Feuerstern: after its fall one blast with all impacts at once", _count(evs, "ab_burst") == 1 and lost >= blast - 1.0 and lost <= blast + v["damage"] * 0.2, "lost %f blast %f" % [lost, blast])
	T.check("Feuerstern: who stands in it burns, who stands outside is spared", H.burn_time[H.index_of(a)] > 0.0 and T.near(_hp(s, far), 50000.0))
	_run(s, 40)
	T.check("Feuerstern: the crater strikes again and again", 50000.0 - _hp(s, a) >= lost + roundf(v["damage"] * C["star_tick_part"]) - 1.0)
	# Hagelschlag: many small stones; the ground is slick, everyone on it is slowed hard
	s = _with(651)
	H = s.horde
	v = AbilityData.values(651, 1, s.hero.power)
	a = _put(s, 120.0, 0.0, 50000.0)
	evs = _run(s, 160)
	var ai := H.index_of(a)
	T.check("Hagelschlag: all its stones fall", _count(evs, "ab_drop") == v["stages"] * int(C["hail_per"]))
	T.check("Hagelschlag: every second stone at an enemy", 50000.0 - _hp(s, a) >= roundf(v["damage"] * C["hail_part"]) * 5.0 - 1.0, "lost %f" % (50000.0 - _hp(s, a)))
	T.check("Hagelschlag: the slick ground slows hard", H.slow_time[ai] > 0.0 and H.slow_factor[ai] <= C["hail_slow"] + 0.001)
	# Sturmwolke: walks with her and strikes the nearest that it has not struck in the last moment
	s = _with(652)
	H = s.horde
	v = AbilityData.values(652, 1, s.hero.power)
	a = _put(s, 60.0, 0.0, 50000.0)
	b = _put(s, 100.0, 90.0, 50000.0)
	evs = _run(s, 120)
	var bolt := roundf(v["damage"] * C["cloud_part"])
	T.check("Sturmwolke: three bolts in two seconds, the struck one waits its turn", _count(evs, "ab_strike") == 3 and T.near(50000.0 - _hp(s, a), 2.0 * bolt, 1.0) and T.near(50000.0 - _hp(s, b), bolt, 1.0))
	var cloud: Dictionary = s.abilities.find(652).things[0]
	T.check("Sturmwolke: the cloud stays over her", T.near(cloud["x"], s.hero.x) and T.near(cloud["y"], s.hero.y))
	# Schraegregen: the sickles touch down behind the target and glide on through it
	s = _with(653)
	H = s.horde
	v = AbilityData.values(653, 1, s.hero.power)
	a = _put(s, 200.0, 0.0, 50000.0)
	var side := _put(s, 200.0, 40.0, 50000.0)
	_run(s, 60)
	T.check("Schraegregen: the sickles glide through the target", 50000.0 - _hp(s, a) >= roundf(v["damage"] * C["sickle_part"]) - 1.0)
	T.check("Schraegregen: not who stands far beside their way", T.near(_hp(s, side), 50000.0))
	# Geroellhalde: rocks fall at the near rim and roll across the place
	s = _with(654)
	H = s.horde
	v = AbilityData.values(654, 1, s.hero.power)
	a = _put(s, 200.0, 0.0, 50000.0)
	var ax := H.x[H.index_of(a)]
	evs = _run(s, 90)
	T.check("Geroellhalde: three rocks fall", _count(evs, "ab_land") == 3)
	T.check("Geroellhalde: one rolls over the target and pushes it along", T.near(50000.0 - _hp(s, a), roundf(v["damage"] * C["scree_roll_part"]), 1.0) and H.x[H.index_of(a)] > ax + 2.0)
	# Sternenfall: three stars one after the other round the target
	s = _with(113)
	H = s.horde
	v = AbilityData.values(113, 1, s.hero.power)
	a = _put(s, 150.0, 0.0, 50000.0)
	evs = _run(s, 65)
	T.check("Sternenfall: three stars round the target, each strikes it", _count(evs, "ab_strike") == 3 and T.near(50000.0 - _hp(s, a), 3.0 * v["damage"], 2.0))
	# from rank 6 the stars strike the enemies seen all over the picture
	s = _with(113, 6)
	H = s.horde
	v = AbilityData.values(113, 6, s.hero.power)
	a = _put(s, 150.0, 0.0, 500000.0)
	b = _put(s, 220.0, 180.0, 500000.0)
	evs = _run(s, 150)
	var at_a := 0
	var at_b := 0
	for e in evs:
		if e["t"] == "ab_strike":
			if e["x"] > s.hero.x:
				at_a += 1
			else:
				at_b += 1
	T.check("Sternenfall rank 6: the stars strike the enemies seen all over the picture", at_a + at_b == v["stages"] and at_a > 0 and at_b > 0, "%d %d" % [at_a, at_b])
	# Neumond: the moon sinks, draws the enemies under it, then strikes with all impacts at once
	s = _with(656)
	H = s.horde
	v = AbilityData.values(656, 1, s.hero.power)
	a = _put(s, 150.0, 0.0, 50000.0)
	b = _put(s, 250.0, 0.0, 50000.0)
	_run(s, 140)
	var bi := H.index_of(b)
	var moon := roundf(v["damage"] * v["stages"] * C["moon_part"])
	T.check("Neumond: the sinking moon draws the enemies under it", U.pdist(H.x[bi], H.y[bi], s.hero.x + 150.0, s.hero.y) < 40.0)
	T.check("Neumond: then it strikes with all impacts at once", T.near(50000.0 - _hp(s, a), moon, 1.0) and T.near(50000.0 - _hp(s, b), moon, 1.0))

## The things of an ability that act (not only pictures).
func _acting(s: Sim, id: int) -> Array:
	var out: Array = []
	for t in s.abilities.find(id).things:
		if not t.has("pic"):
			out.append(t)
	return out

func test_flaeche_own() -> void:
	var C := AbilityData.cfg("flaeche")
	# Dornenfeld: D every half second to all inside, nobody outside
	var s := _with(407)
	var H := s.horde
	var v := AbilityData.values(407, 1, s.hero.power)
	var a := _put(s, 150.0, 0.0, 50000.0)
	var far := _put(s, 150.0 + v["radius"] + 40.0, 0.0, 50000.0)
	_run(s, 120)
	T.check("Dornenfeld: the spikes thrust every half second", T.near(50000.0 - _hp(s, a), 4.0 * v["damage"], 2.0), "lost %f" % (50000.0 - _hp(s, a)))
	T.check("Dornenfeld: not who stands outside", T.near(_hp(s, far), 50000.0))
	# Flaechenbrand: who dies in the fire leaves a new, smaller fire; who stands in it burns
	s = _with(660)
	H = s.horde
	v = AbilityData.values(660, 1, s.hero.power)
	_put(s, 150.0, 0.0, v["damage"] * 0.5)
	var c := _put(s, 180.0, 0.0, 50000.0)
	_run(s, 30)
	var kids := 0
	for t in _acting(s, 660):
		kids += 1 if t["gen"] == 1 else 0
	T.check("Flaechenbrand: who dies in the fire leaves a new, smaller fire", kids == 1)
	T.check("Flaechenbrand: who stands in it burns", H.burn_time[H.index_of(c)] > 0.0)
	# Winterkreis: the frost walks inward and harms the band outside it; at the end a heavy hit and normal enemies freeze
	s = _with(661)
	H = s.horde
	v = AbilityData.values(661, 1, s.hero.power)
	_put(s, 150.0, 0.0, 50000.0)
	var b := _put(s, 240.0, 0.0, 50000.0)
	_run(s, 60)
	var bi := H.index_of(b)
	T.check("Winterkreis: the frost harms and slows who stands in its band", _hp(s, b) < 50000.0 and H.slow_time[bi] > 0.0)
	_run(s, 130)
	bi = H.index_of(b)
	T.check("Winterkreis: the closed circle strikes hard and freezes", 50000.0 - _hp(s, b) >= roundf(v["damage"] * C["ice_final"]) and H.frozen[bi] > 0.0)
	# Spannungsfeld: the more stand in it, the more damage for each
	s = _with(662)
	H = s.horde
	v = AbilityData.values(662, 1, s.hero.power)
	var row := [_put(s, 150.0, 0.0, 50000.0), _put(s, 180.0, 10.0, 50000.0), _put(s, 160.0, -12.0, 50000.0)]
	var evs := _run(s, 10)
	var each := roundf(v["damage"] * C["bolt_part"] * 3.0)
	var all3 := _count(evs, "ab_arcs") == 1
	for e in row:
		all3 = all3 and T.near(50000.0 - _hp(s, e), each, 1.0)
	T.check("Spannungsfeld: three in the field, three times the spark for each", all3)
	# Windkaefig: who is outside stays outside; who touches the wall is hit
	s = _with(663)
	H = s.horde
	v = AbilityData.values(663, 1, s.hero.power)
	_put(s, 150.0, 0.0, 50000.0)
	c = _put(s, 150.0 + v["radius"] + 6.0, 0.0, 50000.0)
	_run(s, 3)
	var ci := H.index_of(c)
	H.x[ci] = s.hero.x + 150.0 + v["radius"] - 30.0
	_run(s, 2)
	ci = H.index_of(c)
	T.check("Windkaefig: who is outside cannot cross the wall", H.x[ci] - (s.hero.x + 150.0) >= v["radius"] + C["wind_gap"] - 0.5, "at %f" % (H.x[ci] - s.hero.x - 150.0))
	_run(s, 30)
	T.check("Windkaefig: who touches the wall is hit", _hp(s, c) < 50000.0)
	# Treibsand: who stands in it hardly moves; at the end the sand closes with a heavy blow
	s = _with(664)
	H = s.horde
	v = AbilityData.values(664, 1, s.hero.power)
	_put(s, 150.0, 0.0, 50000.0)
	b = _put(s, 190.0, 0.0, 50000.0)
	c = _put(s, 170.0, 180.0, 50000.0)
	_run(s, 5)
	var bx := H.x[H.index_of(b)]
	var cx := H.x[H.index_of(c)]
	H.knock_vy[H.index_of(b)] = 200.0
	H.knock_vy[H.index_of(c)] = 200.0
	var by := H.y[H.index_of(b)]
	var cy := H.y[H.index_of(c)]
	_run(s, 12)
	var moved_b := absf(H.y[H.index_of(b)] - by)
	var moved_c := absf(H.y[H.index_of(c)] - cy)
	T.check("Treibsand: who stands in it hardly moves", moved_b < moved_c * 0.6 and moved_c > 4.0, "sand %f free %f" % [moved_b, moved_c])
	_run(s, 170)
	T.check("Treibsand: the sand closes with a heavy blow", 50000.0 - _hp(s, b) >= roundf(v["damage"] * C["sand_final"]) - 1.0 and bx != 0.0 and cx != 0.0)
	# Sonnenurteil: the column falls on the target and strikes everyone in its wide circle
	s = _with(118)
	H = s.horde
	v = AbilityData.values(118, 1, s.hero.power)
	a = _put(s, 150.0, 0.0, 50000.0)
	b = _put(s, 150.0 + v["radius"] - 20.0, 0.0, 50000.0)
	evs = _run(s, 50)
	T.check("Sonnenurteil: the column of light strikes everyone in its circle", _count(evs, "ab_pillar") == 1 and T.near(50000.0 - _hp(s, a), v["damage"], 1.0) and T.near(50000.0 - _hp(s, b), v["damage"], 1.0))
	# Abgrund: swallows a weak normal enemy and grows
	s = _with(666)
	H = s.horde
	v = AbilityData.values(666, 1, s.hero.power)
	_put(s, 150.0, 0.0, 50000.0)
	var w := _put(s, 180.0, 0.0, v["damage"] * 1.2)
	_run(s, 30)
	var pit: Dictionary = _acting(s, 666)[0]
	T.check("Abgrund: a weak enemy slides into the pit and is gone", H.index_of(w) < 0 and pit["eaten"] == 1)
	T.check("Abgrund: every one swallowed makes it larger", T.near(pit["r"], v["radius"] * C["pit_r0"] + C["pit_grow"]))

func test_wirbel_own() -> void:
	var C := AbilityData.cfg("wirbel")
	# Klingenkreisel: strikes everyone near it every quarter second
	var s := _with(408)
	var H := s.horde
	var v := AbilityData.values(408, 1, s.hero.power)
	var a := _put(s, 150.0, 0.0, 50000.0)
	_run(s, 60)
	T.check("Klingenkreisel: strikes every quarter second", T.near(50000.0 - _hp(s, a), 4.0 * roundf(v["damage"] * C["top_part"]), 2.0), "lost %f" % (50000.0 - _hp(s, a)))
	# Feuerteufel: wanders on to the next enemy, sets it on fire, leaves a burning trail
	s = _with(670)
	H = s.horde
	v = AbilityData.values(670, 1, s.hero.power)
	_put(s, 150.0, 0.0, 50000.0)
	var b := _put(s, 250.0, 0.0, 50000.0)
	_run(s, 90)
	var devil: Dictionary = _acting(s, 670)[0]
	T.check("Feuerteufel: wanders on to the next enemy and burns it", _hp(s, b) < 50000.0 and H.burn_time[H.index_of(b)] > 0.0)
	T.check("Feuerteufel: drags a burning trail", (devil["trail"] as Array).size() >= 4)
	# Splitterrose: every turn strikes who stands at it and shoots a splinter per arm
	s = _with(671)
	H = s.horde
	v = AbilityData.values(671, 1, s.hero.power)
	a = _put(s, 150.0, 0.0, 50000.0)
	_run(s, 12)
	var rose: Dictionary = _acting(s, 671)[0]
	T.check("Splitterrose: a turn shoots one splinter per arm", (rose["shards"] as Array).size() == int(C["rose_arms"]))
	_run(s, 48)
	var ai := H.index_of(a)
	T.check("Splitterrose: who stands at it is struck every turn and slowed", 50000.0 - _hp(s, a) >= 2.0 * roundf(v["damage"] * C["rose_near_part"]) - 1.0 and H.slow_time[ai] > 0.0)
	# Dynamo: the bar sweeps round her and strikes who it passes
	s = _with(672)
	H = s.horde
	v = AbilityData.values(672, 1, s.hero.power)
	a = _put(s, 60.0, 30.0, 50000.0)
	_run(s, 60)
	T.check("Dynamo: the bar sweeps over it again and again", 50000.0 - _hp(s, a) >= 2.0 * roundf(v["damage"] * C["dyn_part"]) - 1.0, "lost %f" % (50000.0 - _hp(s, a)))
	# Klingenwirbel: three blades turn round her without a target; every third hit flings them out
	s = _with(119)
	H = s.horde
	v = AbilityData.values(119, 1, s.hero.power)
	_run(s, 3)
	var whirl: Form = s.abilities.find(119)
	T.check("Klingenwirbel: the blades turn without a target", whirl.things.size() == 1)
	a = _put(s, 46.5, 90.0, 50000.0)
	_run(s, 60)
	T.check("Klingenwirbel: the blades strike who they pass", 50000.0 - _hp(s, a) >= 2.0 * v["damage"] - 1.0, "lost %f" % (50000.0 - _hp(s, a)))
	s.blows.thirds += 1
	_run(s, 12)
	T.check("Klingenwirbel: every third hit flings them out", whirl.things[0]["rr"] > FormWirbel.WHIRL_R + 20.0)
	# Felsenmonde: hammer on the strongest, grind who stands near it
	s = _with(674)
	H = s.horde
	v = AbilityData.values(674, 1, s.hero.power)
	a = _put(s, 150.0, 0.0, 50000.0)
	var c := _put(s, 170.0, 10.0, 1000.0)
	_run(s, 40)
	T.check("Felsenmonde: hammer on the strongest", 50000.0 - _hp(s, a) >= 2.0 * v["damage"] - 1.0)
	T.check("Felsenmonde: and grind who stands near it", 1000.0 - _hp(s, c) >= 2.0 * roundf(v["damage"] * C["moon_near_part"]) - 1.0)
	# Sternenreigen: the stars leave the round one after the other and stoop on an enemy
	s = _with(675)
	H = s.horde
	v = AbilityData.values(675, 1, s.hero.power)
	a = _put(s, 150.0, 0.0, 50000.0)
	var evs := _run(s, 120)
	T.check("Sternenreigen: one star after the other stoops", _count(evs, "ab_pillar") == 3 and T.near(50000.0 - _hp(s, a), 3.0 * roundf(v["damage"] * C["reel_part"]), 2.0))
	# Gravitationsbrunnen: draws the enemies in and strikes them every half second
	s = _with(114)
	H = s.horde
	v = AbilityData.values(114, 1, s.hero.power)
	a = _put(s, 150.0, 0.0, 50000.0)
	b = _put(s, 230.0, 0.0, 50000.0)
	var bx := H.x[H.index_of(b)]
	_run(s, 40)
	T.check("Gravitationsbrunnen: draws the enemies in", bx - H.x[H.index_of(b)] >= 30.0)
	T.check("Gravitationsbrunnen: strikes every half second", T.near(50000.0 - _hp(s, a), 2.0 * v["damage"], 1.0))

func test_welle_own() -> void:
	var C := AbilityData.cfg("welle")
	# Doppelwoge: two fronts, each strikes everyone once
	var s := _with(409)
	var H := s.horde
	var v := AbilityData.values(409, 1, s.hero.power)
	var a := _put(s, 150.0, 0.0, 50000.0)
	_run(s, 50)
	T.check("Doppelwoge: two fronts strike once each", T.near(50000.0 - _hp(s, a), 2.0 * roundf(v["damage"] * C["two_part"]), 2.0), "lost %f" % (50000.0 - _hp(s, a)))
	# only inside its arc: who stands behind her is spared
	var b := _put(s, 150.0, 180.0, 50000.0)
	_run(s, 100)
	T.check("Doppelwoge: who stands behind her is spared", _hp(s, b) == 50000.0)
	# Flammenwoge: the wall strikes and sets alight; the ground behind it burns on
	s = _with(680)
	H = s.horde
	v = AbilityData.values(680, 1, s.hero.power)
	a = _put(s, 100.0, 0.0, 50000.0)
	_run(s, 70)
	T.check("Flammenwoge: the wall strikes and sets alight", 50000.0 - _hp(s, a) >= roundf(v["damage"] * C["fire_part"]) - 1.0 and H.burn_time[H.index_of(a)] > 0.0)
	var lost := 50000.0 - _hp(s, a)
	H.burn_time[H.index_of(a)] = 0.0
	_run(s, 40)
	T.check("Flammenwoge: the glowing ground burns who stands on it", 50000.0 - _hp(s, a) - lost >= roundf(v["damage"] * C["fire_tick_part"]) - 1.0)
	# Erstarrte Woge: who it reaches freezes; when the ice breaks it is struck again
	s = _with(681)
	H = s.horde
	v = AbilityData.values(681, 1, s.hero.power)
	a = _put(s, 100.0, 0.0, 50000.0)
	_run(s, 30)
	T.check("Erstarrte Woge: who it reaches freezes", H.frozen[H.index_of(a)] > 0.0)
	s.abilities.find(681).cooldown = 1.0e9      # no second wave
	_run(s, int((C["run_s"] + C["ice_s"]) * 60.0) + 10)
	T.check("Erstarrte Woge: the ice breaks with a second blow", T.near(50000.0 - _hp(s, a), roundf(v["damage"] * C["ice_part"]) + roundf(v["damage"] * C["ice_break"]), 2.0), "lost %f" % (50000.0 - _hp(s, a)))
	# Donnerschritt: four jumps, each a row of bolts one more than the last
	s = _with(682)
	H = s.horde
	v = AbilityData.values(682, 1, s.hero.power)
	a = _put(s, 100.0, 0.0, 50000.0)
	var evs := _run(s, 70)
	T.check("Donnerschritt: four rows of 4, 5, 6 and 7 bolts", _count(evs, "ab_strike") == 22, "%d strikes" % _count(evs, "ab_strike"))
	T.check("Donnerschritt: who stands in a band is struck once", T.near(50000.0 - _hp(s, a), roundf(v["damage"] * C["step_part"]), 1.0))
	# Mitreisser: carries the enemy to the end of its way and drops it there
	s = _with(683)
	H = s.horde
	v = AbilityData.values(683, 1, s.hero.power)
	var hx := s.hero.x
	var hy := s.hero.y
	a = _put(s, 60.0, 0.0, 50000.0)
	_run(s, 60)
	var ai := H.index_of(a)
	T.check("Mitreisser: carries it to the end of its way", absf(U.pdist(hx, hy, H.x[ai], H.y[ai]) - v["radius"]) < 30.0, "at %f of %f" % [U.pdist(hx, hy, H.x[ai], H.y[ai]), v["radius"]])
	T.check("Mitreisser: strikes it and drops it", T.near(50000.0 - _hp(s, a), roundf(v["damage"] * C["gust_part"]) + roundf(v["damage"] * C["gust_drop"]), 2.0))
	# Lawine: the rocks strike and push; the rubble at the end slows
	s = _with(684)
	H = s.horde
	v = AbilityData.values(684, 1, s.hero.power)
	a = _put(s, 100.0, 0.0, 50000.0)
	_run(s, 30)
	T.check("Lawine: the rocks strike and push", 50000.0 - _hp(s, a) >= roundf(v["damage"] * C["rock_part"]) - 1.0 and H.x[H.index_of(a)] > s.hero.x + 100.0)
	var rubble: Dictionary = _acting(s, 684)[0]
	_run(s, 50)
	var c := _put(s, rubble["r"], 0.0, 50000.0)
	var ci := H.index_of(c)
	H.x[ci] = rubble["x"] + U.ldx(rubble["r"], rubble["dir"])
	H.y[ci] = rubble["y"] + U.ldy(rubble["r"], rubble["dir"])
	_run(s, 20)
	T.check("Lawine: the rubble slows who stands on it", H.slow_time[H.index_of(c)] > 0.0)
	# Gnadenwoge: comes home and heals her by every enemy it struck
	s = _with(685)
	H = s.horde
	v = AbilityData.values(685, 1, s.hero.power)
	for k in 3:
		_put(s, 100.0, -10.0 + k * 10.0, 50000.0)
	s.hero.hp = s.hero.max_hp - 3.0
	var before := s.hero.hp
	_run(s, 70)
	T.check("Gnadenwoge: heals by every enemy it struck", T.near(s.hero.hp - before, minf(C["grace_cap"], 3.0 * C["grace_heal"]), 0.01), "healed %f" % (s.hero.hp - before))
	# Geisterritt: each warrior strikes one enemy no other struck; from rank 6 more warriors
	s = _with(686)
	H = s.horde
	v = AbilityData.values(686, 1, s.hero.power)
	a = _put(s, 100.0, 0.0, 50000.0)
	_run(s, 60)
	T.check("Geisterritt: an enemy is struck by one warrior only", T.near(50000.0 - _hp(s, a), roundf(v["damage"] * C["ride_part"]), 1.0), "lost %f" % (50000.0 - _hp(s, a)))
	s = _with(686, 6)
	_put(s, 100.0, 0.0, 50000.0)
	_run(s, 2)
	T.check("Geisterritt: from rank 6 more warriors", (_acting(s, 686)[0]["riders"] as Array).size() == int(C["ride_n"]) + int(C["ride_more"]))

func test_wesen_own() -> void:
	var C := AbilityData.cfg("wesen")
	# Eisenwaechter: strikes who stands round it; normal enemies near it go for it instead of her
	var s := _with(410)
	var H := s.horde
	var v := AbilityData.values(410, 1, s.hero.power)
	var a := _put(s, 40.0, 0.0, 50000.0)
	var b := _put(s, 100.0, -60.0, 50000.0)
	var bi := H.index_of(b)
	H.x[bi] = s.hero.x + C["guard_ahead"]
	H.y[bi] = s.hero.y + 100.0
	H.speed[bi] = 1.0
	_run(s, 30)
	bi = H.index_of(b)
	T.check("Eisenwaechter: a normal enemy near it goes for it", absf(H.x[bi] - (s.hero.x + C["guard_ahead"])) < 6.0 and H.y[bi] < s.hero.y + 95.0, "at %f, %f" % [H.x[bi] - s.hero.x, H.y[bi] - s.hero.y])
	_run(s, 60)
	T.check("Eisenwaechter: strikes who stands round it", 50000.0 - _hp(s, a) >= roundf(v["damage"] * C["guard_part"]) - 1.0)
	s = _with(410, 6)
	_put(s, 40.0, 0.0, 50000.0)
	_run(s, 2)
	T.check("Beschwoerung: from rank 6 two creatures", _acting(s, 410).size() == 2)
	# Lavakroete: spits into the group; the puddle harms and ignites
	s = _with(690)
	H = s.horde
	v = AbilityData.values(690, 1, s.hero.power)
	a = _put(s, 120.0, 0.0, 50000.0)
	_put(s, 125.0, 5.0, 50000.0)
	_run(s, 75)
	T.check("Lavakroete: the puddle harms and ignites", 50000.0 - _hp(s, a) >= roundf(v["damage"] * C["toad_part"]) - 1.0 and H.burn_time[H.index_of(a)] > 0.0)
	# Winterwoelfe: the pack bites the strongest and freezes it after some bites
	s = _with(691)
	H = s.horde
	v = AbilityData.values(691, 1, s.hero.power)
	a = _put(s, 100.0, 0.0, 50000.0)
	_run(s, 240)
	T.check("Winterwoelfe: bite and freeze the strongest", 50000.0 - _hp(s, a) >= C["wolf_bites"] * roundf(v["damage"] * C["wolf_part"]) - 1.0 and H.freeze_lock[H.index_of(a)] > 0.0)
	# Donnerluchs: never the same enemy twice in a row
	s = _with(692)
	H = s.horde
	v = AbilityData.values(692, 1, s.hero.power)
	a = _put(s, 100.0, 0.0, 50000.0)
	b = _put(s, 130.0, 20.0, 50000.0)
	var evs := _run(s, 110)
	T.check("Donnerluchs: jumps from one to the other", _count(evs, "ab_chain") == 3 and _hp(s, a) < 50000.0 and _hp(s, b) < 50000.0, "%d jumps" % _count(evs, "ab_chain"))
	# Sturmfalke: stoops, carries it up and lets it fall
	s = _with(693)
	H = s.horde
	v = AbilityData.values(693, 1, s.hero.power)
	a = _put(s, 60.0, 0.0, 50000.0)
	_run(s, 75)
	T.check("Sturmfalke: carries it up", H.lift[H.index_of(a)] > 10.0)
	_run(s, 60)
	T.check("Sturmfalke: grip and fall", 50000.0 - _hp(s, a) >= roundf(v["damage"] * C["falcon_grab"]) + roundf(v["damage"] * C["falcon_fall"]) - 2.0 and H.lift[H.index_of(a)] == 0.0)
	# Sandwurm: bursts under the group, throws them back and swallows a weak one
	s = _with(694)
	H = s.horde
	v = AbilityData.values(694, 1, s.hero.power)
	a = _put(s, 100.0, 0.0, 50000.0)
	b = _put(s, 104.0, 4.0, roundf(v["damage"] * C["worm_part"]) + 5.0)
	evs = _run(s, 70)
	var eaten := 0
	for e in evs:
		if e["t"] == "enemy_death" and e["eaten"]:
			eaten += 1
	T.check("Sandwurm: strikes the group", 50000.0 - _hp(s, a) >= roundf(v["damage"] * C["worm_part"]) - 1.0)
	T.check("Sandwurm: swallows a weak one", eaten == 1)
	# Lichtkranich: its circle heals her, a feather harms and marks
	s = _with(695)
	H = s.horde
	v = AbilityData.values(695, 1, s.hero.power)
	a = _put(s, 100.0, 0.0, 50000.0)
	s.hero.hp = s.hero.max_hp - 3.0
	var before := s.hero.hp
	_run(s, 130)
	T.check("Lichtkranich: its circle heals her", s.hero.hp - before >= 0.5)
	T.check("Lichtkranich: a feather harms", 50000.0 - _hp(s, a) >= roundf(v["damage"] * C["crane_part"]) - 1.0)
	# Nachtraben: a cursed enemy that dies becomes one more raven
	s = _with(696)
	H = s.horde
	v = AbilityData.values(696, 1, s.hero.power)
	for k in 3:
		_put(s, 90.0 + k * 20.0, -20.0 + k * 20.0, roundf(v["damage"] * C["raven_part"]) + 1.0)
	_run(s, 200)
	var flock: Dictionary = _acting(s, 696)[0]
	T.check("Nachtraben: a cursed enemy that dies becomes a raven", (flock["birds"] as Array).size() > int(C["raven_n"]), "%d birds" % (flock["birds"] as Array).size())
