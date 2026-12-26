extends RefCounted
## Tests of the heals of the abilities that protect her (user 26.12.2026: every one of them heals, each in its own way;
## Form.mend, AbilityData.mend, ability_base.json "mend"). Called from run_tests.gd.

var T                              # the runner (run_tests.gd)
var P                              # the helpers of passive_tests.gd: _with, _run, _put, _blow, _roll

func run_all(runner) -> void:
	T = runner
	P = load("res://tests/passive_tests.gd").new()
	P.T = runner
	var bare := AbilityData.bare
	AbilityData.bare = false
	test_table()
	test_everyone()
	test_aura()
	test_schild()
	test_begleiter()
	test_schritt()
	test_wall()
	test_bundle()
	AbilityData.bare = bare

static func guards() -> Array:
	return Abilities.pool().filter(func(id): return not AbilityData.is_active(id))

## Half of her life left, so every heal finds room.
func _hurt(id: int, rank: int = 1) -> Sim:
	var s: Sim = P._with(id, rank)
	s.hero.hp = s.hero.max_hp * 0.5
	return s

func _healed(s: Sim, id: int) -> float:
	return float((s.stats.by.get(id, {}) as Dictionary).get("healing", 0.0))

func _worth(s: Sim, id: int) -> float:
	return float(s.abilities.find(id).values(s)["mend"])

func test_table() -> void:
	var G := guards()
	var mends := G.filter(func(id): return not AbilityData.mend(id).is_empty())
	T.check("heals: 42 abilities protect her, 30 of them heal by a deed of their own", G.size() == 42 and mends.size() == 30, "%d, %d" % [G.size(), mends.size()])
	var rows := {}
	var bad: Array = []
	for id in mends:
		var f := Abilities.make(id)
		var M := AbilityData.mend(id)
		var row: Array = f.all_rows(4.0, 1, 2).filter(func(r): return r[0] == M["row"])
		var grows := true
		for lv in range(2, AbilityData.MAX_RANK + 1):
			grows = grows and AbilityData.passive(id, lv, 4.0)["mend"] >= AbilityData.passive(id, lv - 1, 4.0)["mend"]
		if row.size() != 1 or not grows or AbilityData.passive(id, 9, 4.0)["mend"] <= AbilityData.passive(id, 1, 4.0)["mend"]:
			bad.append(id)
		rows[M["row"]] = true
	T.check("heals: each has its own line on the card, and its heal grows with the rank", bad.is_empty() and rows.size() >= 27, "%s, %d lines" % [bad, rows.size()])
	bad = G.filter(func(id):
		var t := String(AbilityData.entry(id)["desc"])
		return not (t.contains("heil") or t.contains("Leben")))
	T.check("heals: the text of every ability that protects her names its heal", bad.is_empty(), str(bad))

## A player who does a bit of everything for `seconds`: stands, rolls in triangles, takes a blow a second, strikes with
## the weapon, picks up what lies there; `each` runs before every step. What ability `id` healed.
func _play(id: int, seconds: float, each: Callable, blow: Callable) -> float:
	var s: Sim = P._with(id, 5)
	s.test_no_death = true
	var a := 0.0
	var was := false
	for k in int(seconds * 60.0):
		s.hero.hp = s.hero.max_hp * 0.35
		each.call(s, k)
		if k % 30 == 0:
			s.weapon_hits += 1
		var inp := {}
		if k % 150 == 100:
			inp = {"dodge": true, "mx": U.ldx(1.0, a), "my": U.ldy(1.0, a)}
		s.step(inp)
		var rolls := s.hero.dodge_timer > 0.0
		if rolls and not was:
			a += 120.0
		was = rolls
		if k % 60 == 30 or (rolls and k % 5 == 0):
			blow.call(s)
		for f in s.abilities.passive:
			for t in f.things:
				if t.get("light", false):
					s.hero.x = t["x"]
					s.hero.y = t["y"]
					break
		s.events.clear()
	return _healed(s, id)

## Every ability that protects her heals in a crowd, and against a boss with nobody else there.
func test_everyone() -> void:
	var none: Array = []
	for id in guards():
		var crowd := func(s: Sim, k: int) -> void:
			var H := s.horde
			if k % 90 == 0:
				for j in 8:
					P._put(s, 42.0, j * 45.0, 60.0)
			if k % 20 == 0 and H.count > 0:
				H.damage(s, k / 20 % H.count, 100.0, 0, 0.0)
		var strikes := func(s: Sim) -> void:
			if s.horde.count > 0:
				P._blow(s, s.horde.ids[0], 6.0)
		if _play(id, 24.0, crowd, strikes) <= 0.0:
			none.append([id, AbilityData.title(id)])
	T.check("heals: every ability that protects her heals in a crowd", none.is_empty(), str(none))
	none.clear()
	for id in guards():
		var near := func(s: Sim, _k: int) -> void:
			if s.bosses.list.is_empty():
				s.bosses.start_test(s, "behemoth", 1)
			var i := s.horde.index_of(s.bosses.list[0]["hid"])
			if i < 0:
				return
			var x := s.hero.x + s.horde.body_r[i] + 12.0
			s.bosses.list[0]["x"] = x
			s.bosses.list[0]["y"] = s.hero.y
			s.horde.x[i] = x
			s.horde.y[i] = s.hero.y
			s.horde.hp[i] = s.horde.max_hp[i]
		var strikes := func(s: Sim) -> void:
			s.hero.receive(s, 6.0, 0.0, s.hero.x + 60.0, s.hero.y, "Probe")      # a blow of a boss carries no sender
		if _play(id, 24.0, near, strikes) <= 0.0:
			none.append([id, AbilityData.title(id)])
	# Suehne stays as it was (the approved plan): only who dies gives the life back, a boss does not
	T.check("heals: every one of them but Suehne heals against a boss alone, too", none.size() == 1 and none[0][0] == 745, str(none))

func test_aura() -> void:
	# Frosthauch: the more the pulse catches, the more it heals
	var got: Array = []
	for n in [2, 6]:
		var s := _hurt(304)
		for k in n:
			P._put(s, 50.0, k * 60.0)
		P._run(s, int(AbilityData.passive(304, 1, 2.0)["pulse_every"] * 60.0) + 20)
		got.append(_healed(s, 304) / _worth(s, 304))
	T.check("Frosthauch: the pulse heals for everyone it catches", T.near(got[0], 2.0, 0.01) and T.near(got[1], 6.0, 0.01), str(got))
	# Himmelsauge: nobody in the circle, no heal
	var s := _hurt(705)
	P._run(s, 120)
	var idle := _healed(s, 705)
	P._put(s, 40.0, 0.0)
	P._run(s, 120)
	T.check("Himmelsauge: heals while its gaze rests on someone", idle == 0.0 and _healed(s, 705) > 0.0)
	# Totenkranz: every soul heals with the strike
	got.clear()
	for n in [1, 4]:
		s = _hurt(706)
		P._put(s, 40.0, 180.0)
		for k in n:
			P._put(s, 40.0, k * 30.0, 1.0)
		for k in range(s.horde.count - 1, 0, -1):
			s.horde.damage(s, k, 10.0, 0, 0.0)
		P._run(s, 62)
		got.append(_healed(s, 706) / _worth(s, 706))
	T.check("Totenkranz: four souls heal four times what one does", T.near(got[0], 1.0, 0.01) and T.near(got[1], 4.0, 0.01), str(got))

func test_schild() -> void:
	# Splitterschild: everyone the shards strike
	var got: Array = []
	for n in [1, 5]:
		var s := _hurt(302)
		for k in n:
			P._put(s, 50.0, k * 70.0)
		var hp0 := s.hero.hp
		s.abilities.find(302).cur = 5.0                    # nearly gone: the next blow breaks it
		P._blow(s, s.horde.ids[0], 30.0)
		var after := s.hero.hp
		P._run(s, 2)
		got.append((s.hero.hp - after) / _worth(s, 302))
		T.check("Splitterschild: the heal comes after the blow that broke it", after < hp0 and s.hero.hp > after)
	T.check("Splitterschild: breaking in a crowd heals more", T.near(got[0], 1.0, 0.01) and T.near(got[1], 5.0, 0.01), str(got))
	# Gegenwind: part of what it takes from the front, nothing from behind
	var s := _hurt(713)
	s.hero.facing = 0.0
	var back: int = P._put(s, 100.0, 180.0)
	P._blow(s, back, 5.0)
	P._run(s, 2)
	var behind := _healed(s, 713)
	var front: int = P._put(s, 100.0, 0.0)
	s.hero.facing = 0.0
	P._blow(s, front, 5.0)
	P._run(s, 2)
	T.check("Gegenwind: gives back part of what it takes from the front", behind == 0.0 and _healed(s, 713) > 0.0 and _healed(s, 713) < 5.0, "%f" % _healed(s, 713))
	# Bollwerk: standing heals, walking does not
	s = _hurt(310)
	P._run(s, 180, {"mx": 1.0, "my": 0.0})
	var walking := _healed(s, 310)
	P._run(s, 240)
	T.check("Bollwerk: standing still heals, walking does not", walking == 0.0 and _healed(s, 310) > 0.0)
	# Schattenzwilling: while the shadow stands
	s = _hurt(716)
	var a: int = P._put(s, 40.0, 0.0)
	P._blow(s, a, AbilityData.passive(716, 1, 2.0)["capacity"] * 2.0 + 10.0)
	P._run(s, 270)
	var given := _healed(s, 716) / _worth(s, 716)
	P._run(s, 200)
	T.check("Schattenzwilling: heals for the four seconds the shadow stands", T.near(given, AbilityData.cfg("schild")["twin_s"], 0.1) and T.near(_healed(s, 716) / _worth(s, 716), given, 0.01), "%f" % given)

func test_begleiter() -> void:
	# Moosgolem: beside it, not far from it
	var s := _hurt(311)
	P._run(s, 10)
	var f: FormBegleiter = s.abilities.find(311)
	for k in 180:
		s.hero.x = f.x + 20.0
		s.hero.y = f.y
		s.step({})
	var beside := _healed(s, 311)
	for k in 180:
		f.x = s.hero.x + 200.0
		s.step({})
	T.check("Moosgolem: heals beside it, not away from it", beside > 0.0 and _healed(s, 311) - beside <= _worth(s, 311) * 1.1, "%f, %f" % [beside, _healed(s, 311)])
	# Blitzwiesel: a part of the blow
	s = _hurt(722)
	P._run(s, 120)
	s.hero.hp = s.hero.max_hp * 0.5
	var a: int = P._put(s, 200.0, 0.0)
	P._blow(s, a, 20.0)
	var lost: float = s.hero.last_taken
	P._run(s, 2)
	T.check("Blitzwiesel: brings back its part of the blow", lost > 0.0 and T.near(_healed(s, 722), lost * _worth(s, 722), 0.01), "%f of %f" % [_healed(s, 722), lost])
	# Glutmotte: the torch dies
	s = _hurt(720)
	a = P._put(s, 60.0, 0.0)
	f = s.abilities.find(720)
	for k in 300:
		s.step({})
		if f.st == FormBegleiter.SITTING:
			break
	var sat := _healed(s, 720)
	s.horde.damage(s, s.horde.index_of(a), 1.0e6, 0, 0.0)
	P._run(s, 3)
	T.check("Glutmotte: the torch that dies heals her", sat == 0.0 and T.near(_healed(s, 720), _worth(s, 720), 0.01))

func test_schritt() -> void:
	# Dreigestirn: only who stands in the light
	var got: Array = []
	for at in [Vector2(60, 33), Vector2(-200, 0)]:
		var s := _hurt(735)
		var h0 := Vector2(s.hero.x, s.hero.y)
		for c in [Vector2(0, 0), Vector2(120, 0), Vector2(60, 100)]:
			s.hero.x = h0.x + c.x
			s.hero.y = h0.y + c.y
			s.abilities.roll(s)
		s.hero.x = h0.x + at.x
		s.hero.y = h0.y + at.y
		P._run(s, 40)
		got.append(_healed(s, 735) / _worth(s, 735))
	T.check("Dreigestirn: heals her in the triangle, not beside it", T.near(got[0], 1.0, 0.01) and got[1] == 0.0, str(got))
	# Glutrolle: in her own trail
	got.clear()
	for away in [0.0, 300.0]:
		var s := _hurt(730)
		P._roll(s, 0.0)
		P._run(s, 14)
		s.hero.y += away
		var before := _healed(s, 730)
		P._run(s, 100)
		got.append((_healed(s, 730) - before) / _worth(s, 730))
	T.check("Glutrolle: heals as long as she stands in her trail", got[0] > 0.8 and got[1] < got[0] * 0.5, str(got))
	# Felskugel: everyone she rolls through
	var s := _hurt(734)
	P._put(s, 40.0, 0.0)
	P._put(s, 60.0, 0.0)
	P._roll(s, 0.0)
	P._run(s, 80)
	T.check("Felskugel: heals for each she rolls into", T.near(_healed(s, 734) / _worth(s, 734), 2.0, 0.01), "%f" % (_healed(s, 734) / _worth(s, 734)))

func test_wall() -> void:
	# Racheblitz: the further away, the more
	var got: Array = []
	for d in [30.0, 380.0]:
		var s := _hurt(742)
		P._blow(s, P._put(s, d, 0.0), 5.0)
		P._run(s, 2)
		got.append(_healed(s, 742) / _worth(s, 742))
	T.check("Racheblitz: heals more the further away the shooter stands", got[0] >= 1.0 and got[1] > got[0] * 2.0, str(got))
	# Hebewind: a blow on who hangs
	var s := _hurt(743)
	var a: int = P._put(s, 30.0, 0.0)
	s.abilities.touch(s, s.horde.index_of(a))
	P._run(s, 30)
	var hangs := _healed(s, 743)
	s.horde.damage(s, s.horde.index_of(a), 10.0, 0, 0.0)
	P._run(s, 3)
	T.check("Hebewind: a blow on who hangs in the air heals her", hangs == 0.0 and T.near(_healed(s, 743), _worth(s, 743), 0.01), "%f, %f" % [hangs, _healed(s, 743)])
	# Seelenpfand: a soul that catches a blow
	s = _hurt(746)
	a = P._put(s, 300.0, 0.0)
	s.abilities.touch(s, s.horde.index_of(a))
	P._blow(s, a, 20.0)
	P._run(s, 2)
	T.check("Seelenpfand: the soul that catches a blow heals her", T.near(_healed(s, 746), _worth(s, 746), 0.01))
	# the blow of a boss: the answers heal her and leave its life alone, so no fight against a boss gets shorter
	var wrong: Array = []
	for id in [308, 710, 722, 740, 741, 742, 743, 746]:
		s = _hurt(id, 5)
		s.bosses.start_test(s, "behemoth", 1)
		var B: Dictionary = s.bosses.list[0]
		var bi := s.horde.index_of(B["hid"])
		B["x"] = s.hero.x + s.horde.body_r[bi] + 12.0
		B["y"] = s.hero.y
		s.horde.x[bi] = B["x"]
		s.horde.y[bi] = B["y"]
		var life := s.horde.hp[bi]
		if id == 722:
			s.abilities.find(id).cd = 0.0           # the weasel is ready
		s.hero.receive(s, 10.0, 0.0, s.hero.x + 60.0, s.hero.y, "Probe")
		P._run(s, 90)
		if _healed(s, id) <= 0.0 or s.horde.hp[s.horde.index_of(B["hid"])] < life:
			wrong.append([id, _healed(s, id), life - s.horde.hp[s.horde.index_of(B["hid"])]])
	T.check("the blow of a boss: the answers heal her and do not hurt it", wrong.is_empty(), str(wrong))

## A crowd is one heal a second and never more deeds than the table allows.
func test_bundle() -> void:
	var s := _hurt(308)
	s.hero.hp = 1.0
	var hits := 0
	for k in 60:
		for j in 3:
			s.abilities.touch(s, s.horde.index_of(P._put(s, 30.0, j * 120.0)))
		s.step({})
		hits += T.events(s, "ab_heal").size()
		s.events.clear()
	var most := float(AbilityData.mend(308)["most"])
	T.check("heals: a crowd makes one heal a second", hits <= 2, "%d" % hits)
	P._run(s, 61)
	T.check("heals: never more deeds than its table allows", _healed(s, 308) / _worth(s, 308) <= most * 2.0 + 0.5, "%f, most %f" % [_healed(s, 308) / _worth(s, 308), most])
	# Riese: the rune that makes an ability larger makes its heal larger
	var f: Form = s.abilities.find(308)
	var plain := _worth(s, 308)
	f.runes.append("riese")
	T.check("heals: the rune Riese makes the heal larger", T.near(_worth(s, 308), plain * RuneWork.GIANT, 0.01))
