extends RefCounted
## Tests of the abilities of their own (K81 package 2, rest): every form in every element, against the rules of the
## GameMaker scripts named in the form scripts (scripts/form_<key>). Called from run_tests.gd.

var T                              # the runner (run_tests.gd): check, near, quiet, run, dummy, events

func run_all(runner) -> void:
	T = runner
	test_values_all()
	test_geschoss_own()
	test_faecher_own()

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
