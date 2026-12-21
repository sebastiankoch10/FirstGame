extends RefCounted
## Tests of the passive forms in all their Fassungen (K81 package 2): Aura, Schild, Begleiter, Schritt and Wall, against
## the rules of the GameMaker scripts named in the form scripts. Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

func run_all(runner) -> void:
	T = runner
	test_rows()
	test_aura()
	test_schild()
	test_begleiter()
	test_schritt()
	test_wall()

const PASSIVES: Array[int] = [501, 700, 304, 702, 703, 704, 705, 706, 502, 710, 302, 712, 713, 310, 303, 716,
	503, 720, 721, 722, 305, 311, 306, 726, 504, 730, 731, 732, 733, 734, 735, 307, 505, 740, 741, 742, 743, 308, 745, 746]

func _with(id: int, rank: int = 1) -> Sim:
	var s: Sim = T.quiet()
	s.heavy.enabled = false
	s.abilities.enabled = true
	s.abilities.give(s, id, rank)
	s.progress.xp_needed = 1.0e9
	s.take_events()
	return s

func _run(s: Sim, n: int, inp: Dictionary = {}) -> Array:
	var all: Array = []
	for i in n:
		s.step(inp)
		all.append_array(s.take_events())
	return all

func _count(evs: Array, kind: String) -> int:
	var n := 0
	for e in evs:
		if e["t"] == kind:
			n += 1
	return n

## An enemy at distance d in direction a from her, exactly there.
func _put(s: Sim, d: float, a: float, life: float = 50000.0) -> int:
	var i: int = T.dummy(s, U.ldx(d, a), U.ldy(d, a), life)
	s.horde.x[i] = s.hero.x + U.ldx(d, a)
	s.horde.y[i] = s.hero.y + U.ldy(d, a)
	return s.horde.ids[i]

func _hp(s: Sim, eid: int) -> float:
	return s.horde.hp[s.horde.index_of(eid)]

func _lost(s: Sim, eid: int, life: float = 50000.0) -> float:
	return life - _hp(s, eid)

## Enemy `eid` strikes her for `amount` (a touch or a heavy blow: it is the sender).
func _blow(s: Sim, eid: int, amount: float) -> void:
	var i := s.horde.index_of(eid)
	s.hit_by = eid
	s.hero.receive(s, amount, 0.0, s.horde.x[i], s.horde.y[i])
	s.hit_by = 0

func _pv(s: Sim, id: int) -> Dictionary:
	return AbilityData.passive(id, s.abilities.rank_of(id), s.hero.power)

## Every passive answers a card with rows.
func test_rows() -> void:
	var bad: Array = []
	for id in PASSIVES:
		var f := Abilities.make(id)
		var r: Array = f.rows(2.0, 1, 2)
		if r.is_empty() or r[0].size() != 3:
			bad.append(id)
	T.check("passive forms: every Fassung has its rows for the card", bad.is_empty(), str(bad))

func test_aura() -> void:
	var C := AbilityData.cfg("aura")
	# Stahlkreis: once a second everyone in the ring
	var s := _with(501)
	var v := _pv(s, 501)
	var a := _put(s, 40.0, 0.0)
	_run(s, 125)
	T.check("Stahlkreis: once a second everyone in the circle", T.near(_lost(s, a), 2.0 * v["damage"], 0.5), "%f vs %f" % [_lost(s, a), v["damage"]])
	# Funkenflug: sparks set the ground alight; who stands there burns
	s = _with(700)
	v = _pv(s, 700)
	a = _put(s, 50.0, 0.0)
	_run(s, 240)
	T.check("Funkenflug: a spark lands at the enemy, the ground burns and ignites it", _lost(s, a) >= roundf(v["damage"] * C["fire_part"]) and s.horde.burn_time[s.horde.index_of(a)] > 0.0)
	# Frosthauch: slows everyone in the circle; the pulse pushes them back
	s = _with(304)
	v = _pv(s, 304)
	a = _put(s, 60.0, 0.0)
	_run(s, 20)
	var ai := s.horde.index_of(a)
	T.check("Frosthauch: slows who stands in the circle", s.horde.slow_time[ai] > 0.0 and T.near(s.horde.slow_factor[ai], v["slow"], 0.001))
	var evs := _run(s, int(v["pulse_every"] * 60.0) + 20)
	T.check("Frosthauch: a pulse pushes them back", _count(evs, "ab_burst") >= 1 and U.pdist(s.horde.x[ai], s.horde.y[ai], s.hero.x, s.hero.y) > 70.0)
	# Windspiel: a whirl strikes and carries a normal enemy along the circle
	s = _with(703)
	v = _pv(s, 703)
	var orb: float = v["radius"] * C["wind_orbit"]
	a = _put(s, orb, 0.0)
	var x0 := s.horde.x[s.horde.index_of(a)]
	var carried := false
	for k in 240:
		s.step({})
		ai = s.horde.index_of(a)
		if s.horde.lift[ai] > 0.0:
			carried = true
	T.check("Windspiel: a whirl strikes and carries the enemy", _lost(s, a) >= roundf(v["damage"] * C["wind_part"]) and carried and absf(s.horde.x[ai] - x0) > 4.0)
	# Grenzsteine: nobody stands in a stone; who touches one is struck and staggers
	s = _with(704)
	v = _pv(s, 704)
	var so: float = v["radius"] * C["stone_orbit"]
	a = _put(s, so, 45.0)
	_run(s, 3)
	ai = s.horde.index_of(a)
	var sx := s.hero.x + U.ldx(so, 45.0)
	var sy := s.hero.y + U.ldy(so, 45.0)
	T.check("Grenzsteine: an enemy in a stone is pushed out, struck and staggers", U.pdist(s.horde.x[ai], s.horde.y[ai], sx, sy) >= C["stone_r"] + 7.0
		and T.near(_lost(s, a), roundf(v["damage"] * C["stone_part"]), 1.0) and s.horde.hit_stun[ai] > 0.0)
	# Himmelsauge: the eye burns the strongest in the circle four times a second
	s = _with(705)
	v = _pv(s, 705)
	a = _put(s, 40.0, 0.0, 50000.0)
	var b := _put(s, 40.0, 180.0, 20000.0)
	_run(s, 61)
	T.check("Himmelsauge: four looks a second at the strongest, none at the other", T.near(_lost(s, a), 4.0 * maxf(1.0, roundf(v["damage"] * C["eye_part"])), 4.0) and T.near(_lost(s, b, 20000.0), 0.0))
	# Totenkranz: who dies in the circle leaves a soul; the souls make the strike stronger
	s = _with(706)
	v = _pv(s, 706)
	a = _put(s, 40.0, 0.0, 1.0)
	b = _put(s, 40.0, 180.0)
	s.horde.damage(s, s.horde.index_of(a), 10.0, 0, 0.0)
	_run(s, 3)
	var f: FormAura = s.abilities.find(706)
	T.check("Totenkranz: who dies in the circle leaves its soul", f.souls.size() == 1)
	_run(s, 62)
	T.check("Totenkranz: every soul makes the strike stronger", _lost(s, b) >= roundf(v["damage"] * (C["soul_base"] + C["soul_part"])) - 1.0)

func test_schild() -> void:
	var C := AbilityData.cfg("schild")
	# Eisenhuelle: takes the blow, fills again bit by bit after some seconds, strikes everyone near when it breaks
	var s := _with(502)
	var v := _pv(s, 502)
	var f: FormSchild = s.abilities.find(502)
	var a := _put(s, 300.0, 0.0)
	var hp0 := s.hero.hp
	_blow(s, a, 10.0)
	T.check("Eisenhuelle: the shell takes the blow", T.near(s.hero.hp, hp0) and T.near(f.cur, v["capacity"] - 10.0))
	_run(s, int(v["recharge"] * 60.0) + 15)
	var mid := f.cur
	_run(s, 70)
	T.check("Eisenhuelle: fills bit by bit after its seconds without a hit", mid > v["capacity"] - 10.0 and mid < v["capacity"] and T.near(f.cur, v["capacity"]))
	var near := _put(s, 40.0, 90.0)
	_blow(s, a, 40.0)
	T.check("Eisenhuelle: breaks and strikes everyone in its radius", T.near(_lost(s, near), v["damage"], 0.5) and f.breaks == 1)
	# Flammenschild: who strikes the shell catches fire
	s = _with(710)
	v = _pv(s, 710)
	a = _put(s, 100.0, 0.0)
	_blow(s, a, 5.0)
	T.check("Flammenschild: who strikes it burns", s.horde.burn_time[s.horde.index_of(a)] > 0.0 and _lost(s, a) >= roundf(v["damage"] * C["fire_part"]) - 1.0)
	# Blitzableiter: every hit it takes jumps back as a bolt
	s = _with(712)
	v = _pv(s, 712)
	a = _put(s, 100.0, 0.0)
	_blow(s, a, 5.0)
	var evs := s.take_events()
	T.check("Blitzableiter: a bolt back at the attacker", _count(evs, "ab_chain") == 1 and T.near(_lost(s, a), roundf(v["damage"] * C["rod_part"]), 1.0) and s.horde.shock_time[s.horde.index_of(a)] > 0.0)
	# Gegenwind: stands in front of her only; a shot from the front goes back
	s = _with(713)
	v = _pv(s, 713)
	f = s.abilities.find(713)
	s.hero.facing = 0.0
	var front := _put(s, 100.0, 0.0)
	var back := _put(s, 100.0, 180.0)
	hp0 = s.hero.hp
	_blow(s, back, 5.0)
	var behind_hurt := s.hero.hp < hp0
	_blow(s, front, 5.0)
	T.check("Gegenwind: a blow from behind passes, one from the front is taken", behind_hurt and T.near(s.hero.hp, hp0 - 5.0))
	var took := s.abilities.bullet(s, front, -300.0, 0.0, 5.0)
	_run(s, 20)
	T.check("Gegenwind: a shot from the front flies back to its owner", took and T.near(_lost(s, front), roundf(v["damage"] * C["wind_back"]), 1.0))
	# Bollwerk: standing still she takes less damage
	s = _with(310)
	v = _pv(s, 310)
	a = _put(s, 300.0, 0.0)
	_run(s, 60)
	hp0 = s.hero.hp
	_blow(s, a, 20.0)
	T.check("Bollwerk: standing still she takes less", T.near(hp0 - s.hero.hp, 20.0 * (1.0 - v["reduce"]), 0.01), "%f" % (hp0 - s.hero.hp))
	# Lebensschild: when it breaks it heals her (after the hit)
	s = _with(303)
	v = _pv(s, 303)
	a = _put(s, 300.0, 0.0)
	s.hero.hp = 50.0
	_blow(s, a, v["capacity"] + 5.0)
	T.check("Lebensschild: breaks and heals her after the hit", T.near(s.hero.hp, 50.0 - 5.0 + v["heal"]))
	# Schattenzwilling: when it breaks her shadow stays and lures the enemies
	s = _with(716)
	v = _pv(s, 716)
	f = s.abilities.find(716)
	a = _put(s, 40.0, 0.0)
	_blow(s, a, 40.0)
	T.check("Schattenzwilling: breaks, strikes and leaves her shadow", not f.twin.is_empty() and T.near(_lost(s, a), roundf(v["damage"] * C["twin_part"]), 1.0))
	s.hero.x += 200.0
	var lured := _put(s, 120.0, 180.0)
	var li := s.horde.index_of(lured)
	s.horde.speed[li] = 1.0
	var d0 := U.pdist(s.horde.x[li], s.horde.y[li], f.twin["x"], f.twin["y"])
	_run(s, 40)
	li = s.horde.index_of(lured)
	T.check("Schattenzwilling: the enemies go for the shadow", U.pdist(s.horde.x[li], s.horde.y[li], f.twin["x"], f.twin["y"]) < d0 - 10.0)

func test_begleiter() -> void:
	var C := AbilityData.cfg("begleiter")
	# Eisenhund: runs at the nearest enemy, bites and holds it
	var s := _with(503)
	var v := _pv(s, 503)
	var f: FormBegleiter = s.abilities.find(503)
	var a := _put(s, 80.0, 0.0)
	_run(s, 60)
	T.check("Eisenhund: bites the nearest enemy and holds it", f.st == FormBegleiter.SITTING and _lost(s, a) >= roundf(v["damage"] * C["hund_part"]) - 1.0
		and s.horde.hit_stun[s.horde.index_of(a)] > 0.0)
	# Schneehermelin: bites and slows; the third bite freezes
	s = _with(721)
	a = _put(s, 100.0, 0.0)
	_run(s, 420)
	var ai := s.horde.index_of(a)
	T.check("Schneehermelin: bites slow, the third freezes", s.horde.freeze_lock[ai] > 0.0)
	# Blitzwiesel: at the attacker at once, however far within its reach; then it rests
	s = _with(722)
	v = _pv(s, 722)
	a = _put(s, 300.0, 0.0)
	_run(s, 30)
	_blow(s, a, 5.0)
	var once := _lost(s, a)
	_blow(s, a, 5.0)
	T.check("Blitzwiesel: strikes and stuns who struck her, once in its interval", T.near(once, roundf(v["damage"] * C["wiesel_part"]), 1.0)
		and T.near(_lost(s, a), once) and s.horde.shock_time[s.horde.index_of(a)] > 0.0)
	# Hirschgeist: charges through the enemies and slows them
	s = _with(305)
	v = _pv(s, 305)
	a = _put(s, 150.0, 0.0)
	var slowed := false
	for k in int(v["every"] * 30.0) + 120:
		s.step({})
		slowed = slowed or s.horde.slow_time[s.horde.index_of(a)] > 0.0
	T.check("Hirschgeist: charges, strikes and slows", T.near(_lost(s, a), v["damage"], 1.0) and slowed, "%f" % _lost(s, a))
	# Moosgolem: enemies at it hurt it; it slams the ground every two seconds
	s = _with(311)
	v = _pv(s, 311)
	f = s.abilities.find(311)
	a = _put(s, 300.0, 0.0)
	ai = s.horde.index_of(a)
	for k in 125:
		s.horde.x[ai] = f.x
		s.horde.y[ai] = f.y
		s.step({})
	T.check("Moosgolem: enemies at it hurt it, its slam strikes them", f.golem_hp < v["hp"] and _lost(s, a) >= v["slam"] - 1.0, "%f / %f" % [f.golem_hp, _lost(s, a)])
	# Lichtfee: heals her below nine tenths of her life
	s = _with(306)
	v = _pv(s, 306)
	s.hero.hp = 50.0
	_run(s, int(v["every"] * 30.0) + 5)
	T.check("Lichtfee: heals her", T.near(s.hero.hp, 50.0 + v["heal"]))
	# Schattenkatze: leaps, hexes and heals
	s = _with(726)
	a = _put(s, 100.0, 0.0)
	s.hero.hp = 50.0
	_run(s, 90)
	ai = s.horde.index_of(a)
	T.check("Schattenkatze: the leap hexes the enemy and heals her", s.horde.hex_until[ai] > s.time and s.hero.hp > 50.0)
	var before := s.horde.hp[ai]
	s.horde.damage(s, ai, 10.0, 0, 0.0)
	T.check("Schattenkatze: a hexed enemy takes a fifth more", T.near(before - s.horde.hp[ai], 12.0))

func _roll(s: Sim, a: float) -> Array:
	return _run(s, 1, {"dodge": true, "mx": U.ldx(1.0, a), "my": U.ldy(1.0, a)})

func test_schritt() -> void:
	var C := AbilityData.cfg("schritt")
	# Riposte: a blow met in the roll makes her next weapon blow far stronger
	var s := _with(504)
	var a := _put(s, 300.0, 0.0)
	s.abilities.perfect(s)
	var ai := s.horde.index_of(a)
	s.horde.damage(s, ai, 10.0, 0, 0.0, true)
	T.check("Riposte: the next weapon blow after a narrow roll", T.near(_lost(s, a), roundf(10.0 * (C["rip_k"] + C["rip_k_lv"]) + 0.0001), 1.0), "%f" % _lost(s, a))
	_run(s, 30)
	var l0 := _lost(s, a)
	s.horde.damage(s, ai, 10.0, 0, 0.0, true)
	T.check("Riposte: only that one blow", T.near(_lost(s, a) - l0, 10.0))
	# Glutrolle: who she rolls through burns; flames stay behind
	s = _with(730)
	a = _put(s, 40.0, 0.0)
	_roll(s, 0.0)
	_run(s, 12)
	var f: FormSchritt = s.abilities.find(730)
	T.check("Glutrolle: who she rolls through burns, flames stay behind", s.horde.burn_time[s.horde.index_of(a)] > 0.0 and f.trail.size() >= 3)
	# Frostbild: the image stays, lures and bursts; normal enemies freeze
	s = _with(731)
	f = s.abilities.find(731)
	var at := Vector2(s.hero.x, s.hero.y)
	_roll(s, 0.0)
	a = _put(s, 0.0, 0.0)
	ai = s.horde.index_of(a)
	s.horde.x[ai] = at.x + 30.0
	s.horde.y[ai] = at.y
	var had := not f.image.is_empty()
	_run(s, 200)
	T.check("Frostbild: the image stands, then bursts and freezes who is near", had and f.image.is_empty() and s.horde.freeze_lock[s.horde.index_of(a)] > 0.0)
	# Kurzschluss: she is at the end of the roll at once; the way discharges
	s = _with(732)
	var v := _pv(s, 732)
	a = _put(s, 40.0, 0.0)
	var x0 := s.hero.x
	_roll(s, 0.0)
	var jumped := s.hero.x - x0
	_run(s, 3)
	T.check("Kurzschluss: at the end of the roll at once, the way strikes and shocks", jumped > 60.0 and T.near(_lost(s, a), roundf(v["damage"] * C["kurz_part"]), 1.0)
		and s.horde.shock_time[s.horde.index_of(a)] > 0.0, "%f" % jumped)
	# Luftsprung: a long, high leap; a gust where she lands
	s = _with(733)
	v = _pv(s, 733)
	_roll(s, 0.0)
	_run(s, 8)
	var high := s.hero.jump_height
	a = _put(s, 40.0, 0.0)
	var evs := _run(s, 20)
	T.check("Luftsprung: she leaps high and a gust strikes where she lands", high > 20.0 and _count(evs, "ab_land") == 1 and _lost(s, a) >= roundf(v["damage"] * C["luft_part"]) - 1.0
		and T.near(s.hero.jump_height, 0.0))
	# Felskugel: who the boulder meets is struck, thrown aside and staggers
	s = _with(734)
	v = _pv(s, 734)
	a = _put(s, 40.0, 0.0)
	_roll(s, 0.0)
	_run(s, 4)
	ai = s.horde.index_of(a)
	T.check("Felskugel: struck, thrown aside and staggering", T.near(_lost(s, a), roundf(v["damage"] * C["fels_part"]), 1.0) and s.horde.hit_stun[ai] > 0.5)
	# Dreigestirn: three stars close a triangle that strikes from above
	s = _with(735)
	v = _pv(s, 735)
	f = s.abilities.find(735)
	var h0 := Vector2(s.hero.x, s.hero.y)
	var corners := [Vector2(0, 0), Vector2(120, 0), Vector2(60, 100)]
	for c in corners:
		s.hero.x = h0.x + c.x
		s.hero.y = h0.y + c.y
		s.abilities.roll(s)
	s.hero.x = h0.x - 200.0
	s.hero.y = h0.y
	a = _put(s, 0.0, 0.0)
	ai = s.horde.index_of(a)
	s.horde.x[ai] = h0.x + 60.0
	s.horde.y[ai] = h0.y + 33.0
	_run(s, 40)
	T.check("Dreigestirn: the third star closes the triangle; it strikes what lies inside", T.near(_lost(s, a), roundf(v["damage"] * C["stern_part"]), 1.0) and f.stars.is_empty())
	# Geisterschritt: a blow met in the roll gives the roll back and heals, once in half a second
	s = _with(307)
	v = _pv(s, 307)
	s.hero.hp = 50.0
	s.hero.dodge_cooldown = 1.0
	s.abilities.perfect(s)
	s.abilities.perfect(s)
	T.check("Geisterschritt: the roll is ready again and she heals once", T.near(s.hero.dodge_cooldown, 0.0) and T.near(s.hero.hp, 50.0 + v["heal"]))

func test_wall() -> void:
	var C := AbilityData.cfg("wall")
	# Vergeltung: every touch loads a blade; the fifth lets them whirl
	var s := _with(505)
	var v := _pv(s, 505)
	var ids: Array = []
	for k in 5:
		ids.append(_put(s, 300.0, k * 20.0))
	var near := _put(s, 40.0, 180.0)
	for k in 4:
		s.abilities.touch(s, s.horde.index_of(ids[k]))
	var before := _lost(s, near)
	s.abilities.touch(s, s.horde.index_of(ids[4]))
	T.check("Vergeltung: the fifth touch lets the blades whirl", T.near(before, 0.0) and T.near(_lost(s, near), roundf(v["damage"] * C["ven_part"]), 1.0))
	# Stichflamme: a jet of fire through who struck her and all behind him
	s = _with(740)
	v = _pv(s, 740)
	var a := _put(s, 100.0, 0.0)
	var b := _put(s, 130.0, 0.0)
	_blow(s, a, 5.0)
	T.check("Stichflamme: through who struck her and who stands behind", s.horde.burn_time[s.horde.index_of(a)] > 0.0 and s.horde.burn_time[s.horde.index_of(b)] > 0.0
		and T.near(_lost(s, b), roundf(v["damage"] * C["stich_part"]), 1.0))
	# Eisigel: needles of ice in all directions on a touch; who they meet is slowed
	s = _with(741)
	v = _pv(s, 741)
	a = _put(s, 300.0, 0.0)
	b = _put(s, 70.0, 0.0)
	s.abilities.touch(s, s.horde.index_of(a))
	_run(s, 20)
	T.check("Eisigel: a needle strikes and slows", T.near(_lost(s, b), roundf(v["damage"] * C["igel_part"]), 1.0) and s.horde.slow_time[s.horde.index_of(b)] > 0.0)
	# Racheblitz: a bolt from the sky on who struck her, however far
	s = _with(742)
	v = _pv(s, 742)
	a = _put(s, 400.0, 0.0)
	_blow(s, a, 5.0)
	T.check("Racheblitz: a bolt on who struck her, however far", T.near(_lost(s, a), roundf(v["damage"] * C["rache_part"]), 1.0) and s.horde.shock_time[s.horde.index_of(a)] > 0.0)
	# Hebewind: who touches her hangs in the air
	s = _with(743)
	a = _put(s, 300.0, 0.0)
	s.abilities.touch(s, s.horde.index_of(a))
	_run(s, 30)
	var ai := s.horde.index_of(a)
	T.check("Hebewind: who touches her hangs in the air", s.horde.lift[ai] > 20.0 and s.horde.hit_stun[ai] > 0.0)
	_run(s, 120)
	T.check("Hebewind: and comes down after its seconds", T.near(s.horde.lift[s.horde.index_of(a)], 0.0))
	# Dornenwall: thorns strike and push back who touches her
	s = _with(308)
	v = _pv(s, 308)
	a = _put(s, 30.0, 0.0)
	ai = s.horde.index_of(a)
	s.abilities.touch(s, ai)
	s.abilities.touch(s, ai)
	T.check("Dornenwall: thorns strike once a second and push back", T.near(_lost(s, a), v["damage"], 0.5) and s.horde.knock_vx[ai] > 100.0)
	# Suehne: the marked enemy gives back the life it took when it dies
	s = _with(745)
	a = _put(s, 300.0, 0.0, 100.0)
	_blow(s, a, 10.0)
	var hp1 := s.hero.hp
	s.horde.damage(s, s.horde.index_of(a), 1000.0, 0, 0.0)
	_run(s, 3)
	T.check("Suehne: the marked enemy that dies gives her life back", T.near(hp1, s.hero.max_hp - 10.0) and T.near(s.hero.hp, s.hero.max_hp))
	# Seelenpfand: a touch leaves a soul; a soul catches the next blow
	s = _with(746)
	var f: FormWall = s.abilities.find(746)
	a = _put(s, 300.0, 0.0)
	s.abilities.touch(s, s.horde.index_of(a))
	var hp0 := s.hero.hp
	_blow(s, a, 20.0)
	T.check("Seelenpfand: a soul catches the blow", T.near(s.hero.hp, hp0) and f.souls == 0)
