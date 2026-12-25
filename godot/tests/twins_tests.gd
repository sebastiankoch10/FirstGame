extends RefCounted
## Tests of the Zwillingshexen (K81 package 3, scripts/sim/bosses/boss_twins.gd; bv2_encounter_attack_begin,
## bv2_encounter_release, bv2_encounter_twins_positions, bv2_encounter_update_links and dult_timeline_kind "tw" of the
## GameMaker version). Called from run_tests.gd.

var T                              # the runner (run_tests.gd)
const TWINS := preload("res://scripts/sim/bosses/boss_twins.gd")

func run_all(runner) -> void:
	T = runner
	test_spawn()
	test_attacks()
	test_complex()
	test_strafe()
	test_salvo()
	test_flight()
	test_script()
	test_revive()
	test_strikes()
	test_walls()
	test_carried()
	test_cage()
	test_mats()

func _sim() -> Sim:
	var s: Sim = T.quiet()
	s.bosses.on = true
	s.test_no_death = true
	return s

## The witches of the given stage, their entry over, one on each side above her.
func _twins(s: Sim, stage: int = 3) -> Dictionary:
	var b: Dictionary = s.bosses.start_test(s, "twins", stage)
	b["x"] = s.hero.x - 200.0
	b["y"] = s.hero.y - 150.0
	b["ice"] = Vector2(s.hero.x + 200.0, s.hero.y - 150.0)
	b["center"] = Vector2(s.hero.x, s.hero.y - Hazards.FEET)
	b["state"] = "recovery"
	b["timer"] = 99.0
	return b

func _of(s: Sim, b: Dictionary, kind: String) -> Array:
	var out: Array = []
	for h in s.hazards.list:
		if int(h["owner"]) == int(b["hid"]) and h["kind"] == kind:
			out.append(h)
	return out

func _begin(s: Sim, b: Dictionary, key: String, phase: int = 1, form: int = -1) -> void:
	s.hazards.drop_owner(b["hid"])
	b["phase"] = phase
	b["form"] = form
	(b["def"] as BossDef).begin(s, b, key, form)
	b["form"] = -1

func test_spawn() -> void:
	var s := _sim()
	var b: Dictionary = s.bosses.start_test(s, "twins", 3)
	var H := s.horde
	var i := H.index_of(b["hid"])
	var def: BossDef = b["def"]
	T.check("twins: the test mode brings them as in minute 30, with one shared life", i >= 0 and b["unlocked"] == 9
		and T.near(H.max_hp[i], Bosses.HP_FACTOR * 13000.0 * 14.5 * T.level_hp, 1.0) and T.near(H.body_r[i], 35.0)
		and (b["parts"] as Array).size() == 2, "%f" % H.max_hp[i])
	T.check("twins: their name, their nine abilities and their Vernichtungsangriff", b["name"] == "DIE ZWILLINGSHEXEN"
		and def.abilities.size() == 9 and def.label("nova") == "Duale Nova" and def.enrage_name == "Ewige Sonnenwende"
		and T.near(def.contact, 0.0) and T.near(def.intro, 1.7) and T.near(float(b["timer"]), 1.7))
	T.check("twins: they change their phase at 75, 50 and 25 % of their life", def.phase_of(0.76) == 1 and def.phase_of(0.75) == 2
		and def.phase_of(0.5) == 3 and def.phase_of(0.25) == 4)
	T.check("twins: the ice witch enters 180 beside the fire witch", T.near((b["ice"] as Vector2).x, float(b["x"]) + 180.0, 0.5)
		and T.near((b["ice"] as Vector2).y, float(b["y"])))
	# a blow meets the witch nearer to her: the entry of the horde stands on her
	var b2 := _twins(s)
	s.hero.x = (b2["ice"] as Vector2).x + 20.0
	s.hero.y = (b2["ice"] as Vector2).y + 60.0
	s.step({})
	var j := H.index_of(b2["hid"])
	T.check("twins: a blow meets the witch nearer to her (they share one life)",
		U.pdist(H.x[j], H.y[j], (b2["ice"] as Vector2).x, (b2["ice"] as Vector2).y) < 1.0, "%f %f" % [H.x[j], H.y[j]])

func test_attacks() -> void:
	var s := _sim()
	var b := _twins(s)
	var c: Vector2 = b["center"]
	_begin(s, b, "ring")
	var ring := _of(s, b, "twins_ring")
	T.check("twins: the ring of fire and ice turns its gap and hurts again", ring.size() == 1 and T.near(ring[0]["r"], 255.0)
		and T.near(ring[0]["inner"], 205.0) and T.near(ring[0]["gap_w"], 75.0) and T.near(ring[0]["gap_a"], 90.0)
		and T.near(ring[0]["spin"], 40.0) and not ring[0]["hit_once"] and T.near(ring[0]["interval"], 0.55)
		and U.pdist(ring[0]["x"], ring[0]["y"], c.x, c.y) < 0.5)
	_begin(s, b, "rain")
	T.check("twins: meteors and shards of ice fall in turn (four)", _of(s, b, "twins_meteor").size() == 2 and _of(s, b, "twins_ice_rain").size() == 2
		and T.near(_of(s, b, "twins_meteor")[0]["r"], 70.0))
	_begin(s, b, "rain", 3, 0)
	T.check("twins: from phase 3 six fall", _of(s, b, "twins_meteor").size() + _of(s, b, "twins_ice_rain").size() == 6)
	_begin(s, b, "link")
	var link := _of(s, b, "twins_link")
	T.check("twins: the beam between them, while they circle her", link.size() == 1 and T.near(link[0]["width"], 32.0) and b["formation"] == "spin"
		and T.near(float(b["spin_speed"]), 38.0) and T.near(link[0]["active"], 2.7))
	for n in 30:
		s.step({})
	var fh: Vector2 = TWINS.hand(b, 0)
	var ih: Vector2 = TWINS.hand(b, 1)
	T.check("twins: the beam hangs from hand to hand while they fly", U.pdist(link[0]["x"], link[0]["y"], fh.x, fh.y) < 0.5
		and T.near(link[0]["r"], fh.distance_to(ih), 0.5) and T.near(link[0]["angle"], U.pdir(fh.x, fh.y, ih.x, ih.y), 0.1))
	_begin(s, b, "spirals")
	var fs := _of(s, b, "twins_fire_spiral")
	var isp := _of(s, b, "twins_ice_spiral")
	T.check("twins: two spiral fields with turning gaps", fs.size() == 1 and isp.size() == 1 and T.near(fs[0]["r"], 155.0)
		and T.near(fs[0]["inner"], 95.0) and T.near(fs[0]["spin"], -55.0) and T.near(isp[0]["spin"], 55.0) and T.near(fs[0]["gap_w"], 110.0))
	s.step({})
	var cc: Vector2 = b["center"]
	var a := float(b["clock"]) * 22.0
	T.check("twins: the spiral fields circle the middle of their formation", U.pdist(isp[0]["x"], isp[0]["y"], cc.x + U.ldx(135.0, a), cc.y + U.ldy(65.0, a)) < 0.5
		and U.pdist(fs[0]["x"], fs[0]["y"], cc.x + U.ldx(135.0, a + 180.0), cc.y + U.ldy(65.0, a + 180.0)) < 0.5)
	_begin(s, b, "cross")
	var fc := _of(s, b, "twins_fire_cross")
	T.check("twins: two crossing beams from their hands, far beyond her", fc.size() == 1 and _of(s, b, "twins_ice_cross").size() == 1
		and T.near(fc[0]["width"], 28.0) and _of(s, b, "twins_ice_flood").is_empty())
	s.step({})
	T.check("twins: a crossing beam runs 2600 through the announced place", T.near(fc[0]["r"], 2600.0, 0.5))
	_begin(s, b, "frost")
	var blast := _of(s, b, "twins_blast")
	var frost := _of(s, b, "twins_burning_frost")
	T.check("twins: the blast, then the burning frost that hurts again", blast.size() == 1 and T.near(blast[0]["r"], 155.0) and blast[0]["hit_once"]
		and frost.size() == 1 and T.near(frost[0]["r"], 125.0) and not frost[0]["hit_once"] and T.near(frost[0]["interval"], 0.65)
		and T.near(frost[0]["dmg"], 8.0 * TWINS.FORCE * float(b["scaling"]["damage"])) and b["formation"] == "dive")
	_begin(s, b, "flood")
	T.check("twins: six fields of fire and ice beside her middle", _of(s, b, "twins_fire_flood").size() == 3 and _of(s, b, "twins_ice_flood").size() == 3
		and not _of(s, b, "twins_fire_flood")[0]["hit_once"] and T.near(_of(s, b, "twins_fire_flood")[0]["interval"], 0.8))
	_begin(s, b, "nova")
	var fn := _of(s, b, "twins_fire_nova")
	var inn := _of(s, b, "twins_ice_nova")
	var dn := _of(s, b, "twins_dual_nova")
	T.check("twins: the dual nova in three stages", fn.size() == 1 and inn.size() == 1 and dn.size() == 1 and fn[0]["hit_once"]
		and T.near(fn[0]["gap_a"], 270.0) and T.near(fn[0]["gap_w"], 35.0) and T.near(float(inn[0]["warning"]) - float(fn[0]["warning"]), 1.0)
		and T.near(float(dn[0]["warning"]) - float(fn[0]["warning"]), 2.1) and T.near(dn[0]["dmg"], fn[0]["dmg"] * 1.15, 0.01))

func test_complex() -> void:
	var s := _sim()
	var b := _twins(s)
	var hero := s.hero
	_begin(s, b, "salvo", 1)
	T.check("twins: their salvo alone in phase 1", _of(s, b, "twins_link").is_empty())
	_begin(s, b, "salvo", 3)
	T.check("twins: from phase 3 the beam between them drags along with the salvo", _of(s, b, "twins_link").size() == 1
		and T.near(_of(s, b, "twins_link")[0]["width"], 26.0))
	_begin(s, b, "cross", 3)
	var st := _of(s, b, "twins_ice_flood")
	var on_hers := false
	for h in st:
		on_hers = on_hers or Hazards.contains(h, hero.x, hero.y - Hazards.FEET)
	T.check("twins: from phase 3 the floor freezes in stripes, her own lane with it", st.size() == 3 and T.near(st[0]["width"], 105.0)
		and on_hers and st[0]["hit_once"], str(st.size()))
	_begin(s, b, "flood", 2)
	var ff := _of(s, b, "twins_fire_flood")
	var fi := _of(s, b, "twins_ice_flood")
	T.check("twins: from phase 2 opposite quarters burn, then the other two freeze", ff.size() == 2 and fi.size() == 2
		and ff[0]["shape"] == "cone" and T.near(ff[0]["span"], 90.0) and T.near(ff[0]["r"], 340.0)
		and T.near(absf(U.adiff(ff[0]["angle"], ff[1]["angle"])), 180.0) and T.near(absf(U.adiff(ff[0]["angle"], fi[0]["angle"])), 90.0)
		and T.near(float(fi[0]["warning"]) - float(ff[0]["warning"]), 1.25))
	var safe := Vector2(hero.x + U.ldx(150.0, ff[0]["angle"] + 90.0), hero.y - Hazards.FEET + U.ldy(150.0, ff[0]["angle"] + 90.0))
	T.check("twins: a fire quarter leaves the quarter beside it", not Hazards.contains(ff[0], safe.x, safe.y) and not Hazards.contains(ff[1], safe.x, safe.y))

func test_strafe() -> void:
	var s := _sim()
	var b := _twins(s)
	var hero := s.hero
	var ci := floorf(hero.x / TWINS.CELL)
	var cj := floorf((hero.y - Hazards.FEET) / TWINS.CELL)
	_begin(s, b, "rain", 2)
	var fire := _of(s, b, "twins_strafe_fire")
	var ice := _of(s, b, "twins_strafe_ice")
	var lanes := fire + ice
	T.check("twins: from phase 2 they fly through three rows and three columns", fire.size() == 3 and ice.size() == 3
		and _of(s, b, "twins_trail_fire").size() == 3 and _of(s, b, "twins_trail_ice").size() == 3 and b["formation"] == "strafe"
		and T.near(fire[0]["width"], TWINS.CELL) and T.near(fire[0]["lead"], 0.75) and fire[0]["hit_once"])
	var diag_free := true
	for d in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var p := Vector2((ci + d.x + 0.5) * TWINS.CELL, (cj + d.y + 0.5) * TWINS.CELL)
		for h in lanes:
			diag_free = diag_free and not Hazards.contains(h, p.x, p.y)
	var own := 0
	for h in lanes:
		if Hazards.contains(h, (ci + 0.5) * TWINS.CELL, (cj + 0.5) * TWINS.CELL):
			own += 1
	T.check("twins: the four cells diagonal to hers are never crossed, her own cell twice at the end", diag_free and own == 2)
	var last := 0.0
	for h in lanes:
		last = maxf(last, float(h["warning"]))
	T.check("twins: the passes follow 0.5 apart and the attack lasts until the last lane has burnt down",
		T.near(last - float(fire[0]["warning"]), 2.5) and float(b["active"]) >= last + TWINS.STRAFE_LINGER - float(b["warning"]) - 0.01)
	# the fire witch crosses the first lane exactly when it ignites
	var t0: float = fire[0]["warning"]
	var ly: float = float(fire[0]["y"])
	while float(b["attack_age"]) < t0 + TWINS.STRAFE_DASH * 0.5:
		s.step({})
	T.check("twins: the fire witch flies through her lane as it ignites", absf(float(b["y"]) - ly) < 1.0, "%f %f" % [b["y"], ly])

func test_salvo() -> void:
	var s := _sim()
	var b := _twins(s)
	var c := Vector2(s.hero.x, s.hero.y - 420.0)        # far from her, so her blade cuts none of it
	b["center"] = c
	b["x"] = c.x - 200.0
	b["y"] = c.y
	b["ice"] = c + Vector2(200.0, 0.0)
	b["timer"] = 0.0
	s.bosses.test["ability"] = "salvo"
	var fams := {}
	for n in 60 * 2:
		s.step({})
		if s.shots.n > 0:
			break
	for k in s.shots.n:
		fams[s.shots.fam[k]] = int(fams.get(s.shots.fam[k], 0)) + 1
	var each := 3 + mini(2, int(b["scaling"]["projectiles"]))
	T.check("twins: both throw their salvo, flames and shards of ice", fams.get(Shots.FAM_FIRE, 0) == each and fams.get(Shots.FAM_ICE, 0) == each, str(fams))
	var fast := 0.0
	var slow := INF
	for k in s.shots.n:
		var v := Vector2(s.shots.vx[k], s.shots.vy[k]).length()
		if s.shots.fam[k] == Shots.FAM_ICE:
			fast = maxf(fast, v)
		else:
			slow = minf(slow, v)
	T.check("twins: the shards fly faster than the flames", fast > slow and T.near(fast / slow, 225.0 / 175.0, 0.02), "%f %f" % [fast, slow])

func test_flight() -> void:
	var s := _sim()
	var b := _twins(s)
	var hero := s.hero
	for n in 60 * 3:
		s.step({})
	T.check("twins: between their attacks they follow her (fire before her, ice behind)", b["formation"] == "follow"
		and U.pdist(b["x"], b["y"], hero.x - 180.0, hero.y - 65.0) < 3.0
		and (b["ice"] as Vector2).distance_to(Vector2(hero.x + 180.0, hero.y + 65.0)) < 3.0, "%f %f" % [b["x"], b["y"]])
	T.check("twins: they hover, the ice witch higher", float(b["hover"]) > 50.0 and float(b["hover_ice"]) > 70.0)
	var mid := (Vector2(b["x"], b["y"]) + (b["ice"] as Vector2)) * 0.5
	hero.x = mid.x + 900.0
	s.step({})
	T.check("twins: when she keeps far from their middle the pressure rises and their pauses shorten", b["far"] and float(b["pressure"]) >= 0.25
		and (b["def"] as BossDef).rest(b) < 1.0, "%f" % b["pressure"])
	var s2 := _sim()
	var b2 := _twins(s2)
	var before := s2.hero.hp
	s2.hero.x = float(b2["x"])
	s2.hero.y = float(b2["y"])
	for n in 30:
		s2.step({})
	T.check("twins: touching a witch does no harm", T.near(s2.hero.hp, before))

func test_script() -> void:
	var s := _sim()
	var b := _twins(s, 3)
	b["timer"] = 0.0
	var order: Array = []
	var says: Array = []
	var was := ""
	for n in 60 * 30:
		s.step({})
		if b["state"] == "windup" and was != "windup" and b["cast_key"] != "strike":
			order.append(b["cast_key"])
		was = b["state"]
		for x in s.bosses.banner:
			if not says.has(x["text"]):
				says.append(x["text"])
	T.check("twins: their fight begins as written", order.size() >= 4 and order.slice(0, 4) == ["salvo", "ring", "rain", "link"], str(order))
	T.check("twins: their names are said: the phase, Ring der Gegensaetze", says.has("Phase 1 - Zwei Flammen") and says.has("Ring der Gegensaetze"), str(says))
	var s2 := _sim()
	var b2 := _twins(s2, 1)
	b2["timer"] = 0.0
	var seen := {}
	for n in 60 * 40:
		s2.step({})
		if b2["state"] == "windup" and b2["cast_key"] != "strike":
			seen[b2["cast_key"]] = true
	T.check("twins: in minute 10 they use their first three abilities only", seen.keys().all(func(k): return k in ["salvo", "ring", "rain"])
		and seen.size() == 3, str(seen.keys()))

func test_revive() -> void:
	var s: Sim = T.quiet()
	s.bosses.on = true
	var b := _twins(s)
	b["formation"] = "spin"
	s.hero.hp = 0.0
	s.hero_fell()
	s.step({"confirm": true})
	T.check("twins: a lost life keeps them and starts their fight over", s.horde.index_of(b["hid"]) >= 0 and s.bosses.list.size() == 1
		and b["state"] == "intro" and T.near(float(b["timer"]), 1.7, 0.05) and b["formation"] == "eight", "%s %f" % [b["state"], b["timer"]])

## Their plain strikes (Boss-Design E6): no name bar, the damage of the salvo, the frost lance leaves a wall.
func test_strikes() -> void:
	var s := _sim()
	var b := _twins(s)
	var def: BossDef = b["def"]
	var d := 14.0 * TWINS.FORCE * float(b["scaling"]["damage"])
	T.check("twins: a plain strike starts as a step of the script", def.step_extra(s, b, {"a": "strike", "k": "lance"})
		and b["state"] == "windup" and b["cast"] == "" and not def.step_extra(s, b, {"a": "other"}))
	var lance := _of(s, b, "twins_lance")
	T.check("twins: the frost lance goes through her place, with the damage of the salvo", lance.size() == 1 and T.near(lance[0]["dmg"], d, 0.01)
		and Hazards.contains(lance[0], s.hero.x, s.hero.y - Hazards.FEET) and (b["walls"] as Array).size() == 1)
	s.hazards.drop_owner(b["hid"])
	b["walls"].clear()
	def.step_extra(s, b, {"a": "strike", "k": "pincer"})
	var fire := _of(s, b, "twins_lash")
	T.check("twins: the pincer leaves her between two walls, then the fire comes", _of(s, b, "twins_lance").size() == 2 and (b["walls"] as Array).size() == 2
		and fire.size() == 1 and float(fire[0]["warning"]) > float(_of(s, b, "twins_lance")[0]["warning"]) + 0.5
		and not Hazards.contains(_of(s, b, "twins_lance")[0], s.hero.x, s.hero.y - Hazards.FEET)
		and Hazards.contains(fire[0], s.hero.x, s.hero.y - Hazards.FEET) and T.near(fire[0]["dmg"], d, 0.01))

## A wall of ice stops her, a leap passes it, fire breaks only what it touches.
func test_walls() -> void:
	var s := _sim()
	var b := _twins(s)
	var hero := s.hero
	var at := Vector2(hero.x, hero.y - Hazards.FEET)
	var now := float(b["clock"])
	var w: Dictionary = BossWalls.raise(b, BossWalls.along(at + Vector2(60.0, -200.0), at + Vector2(60.0, 200.0)), now, 0.0, now + 20.0)
	for n in 60:
		s.step({"mx": 1.0, "my": 0.0})
	T.check("twins: a wall of ice stops her", hero.x < at.x + 60.0 - BossWalls.HALF + 0.5 and hero.x > at.x + 20.0, "%f of %f" % [hero.x, at.x + 60.0])
	T.check("twins: she cannot be thrown through it, a blink passes", BossWalls.hold(b, at, at + Vector2(66.0 - 10.0, 0.0)).x < at.x + 41.0
		and BossWalls.hold(b, at, at + Vector2(140.0, 0.0)).x > at.x + 139.0)
	s.hazards.circle(b["hid"], "twins_meteor", at.x + 60.0, at.y, 70.0, 0.0, 0.3, 0.0, "x")
	s.hazards.circle(b["hid"], "twins_ice_rain", at.x + 60.0, at.y + 180.0, 40.0, 0.0, 0.3, 0.0, "x")
	s.take_events()
	for n in 6:
		s.step({})
	var broke: Array = T.events(s, "boss_wall_break")
	var left := 0
	for i in w["p"].size():
		left += 1 if BossWalls.stands(b, w, i) else 0
	T.check("twins: fire breaks the ice it touches and nothing else", broke.size() == 1 and left > 4 and left < w["p"].size() - 4 and not BossWalls.stands(b, w, 8), "%d of %d" % [left, w["p"].size()])
	for n in 60:
		s.step({"mx": 1.0, "my": 0.0})
	T.check("twins: through the gap she walks on", hero.x > at.x + 100.0, "%f" % (hero.x - at.x))

## The impact she carries: it follows her, stays at its place shortly before it falls and leaves the ground burning.
func test_carried() -> void:
	var s := _sim()
	var b := _twins(s)
	_begin(s, b, "rain", 1)
	var m: Dictionary = _of(s, b, "twins_meteor")[0]
	var start := s.hero.x
	while float(m["age"]) < float(m["warning"]) - TWINS.CARRY_LOCK - 0.05:
		s.step({"mx": 1.0, "my": 0.0})
	T.check("twins: the falling fire follows her", s.hero.x > start + 60.0 and T.near(m["x"], s.hero.x, 4.0))
	for n in 12:
		s.step({"mx": 1.0, "my": 0.0})
	var x: float = m["x"]
	while float(m["age"]) < float(m["warning"]) + 0.5:
		s.step({"mx": 1.0, "my": 0.0})
	T.check("twins: before it strikes it stays where she left it", T.near(m["x"], x) and s.hero.x > x + 40.0)
	var e := _of(s, b, "twins_embers")
	T.check("twins: and the ground there burns on", e.size() == 2 and (T.near(e[-1]["x"], x) or T.near(e[0]["x"], x)), "%d" % e.size())
	T.check("twins: the ice that falls beside her stays standing", (b["walls"] as Array).size() == 2)

## Brennender Froststoss: a closed ring of ice; the fire on her opens it, and the blast takes everything inside.
func test_cage() -> void:
	for carry in [false, true]:
		var s := _sim()
		var b := _twins(s)
		s.bosses.test["ability"] = "none"
		var hero := s.hero
		var c := Vector2(hero.x, hero.y - Hazards.FEET)
		_begin(s, b, "frost", 3)
		var blast: Dictionary = _of(s, b, "twins_blast")[0]
		var brand: Dictionary = _of(s, b, "twins_brand")[0]
		var inside := true
		while float(blast["age"]) < float(blast["warning"]) - 0.05:
			var go: bool = carry and (float(brand["age"]) < float(brand["warning"]) - 0.5 or float(brand["age"]) > float(brand["warning"]) + 0.02)
			s.step({"mx": 1.0 if go else 0.0, "my": 0.0})
			inside = inside and U.pdist(hero.x, hero.y - Hazards.FEET, c.x, c.y) < TWINS.CAGE[0]
		if carry:
			T.check("twins: the fire carried to the ring of ice opens it and she gets out of the blast", not inside
				and not Hazards.contains(blast, hero.x, hero.y - Hazards.FEET), "%f" % (hero.x - c.x))
		else:
			T.check("twins: a fire in its middle leaves the ring of ice closed", inside and Hazards.contains(blast, hero.x, hero.y - Hazards.FEET))
			T.check("twins: the name bar runs until the blast", T.near(b["cast_len"], blast["warning"]))

## Their onslaught is made of fire and ice in turn.
func test_mats() -> void:
	var was_bare := AbilityData.bare
	AbilityData.bare = false                       # none with the template numbers
	var s := _sim()
	var b := _twins(s)
	var mats := {}
	for n in 60 * 30:
		s.step({})
		for h in s.hazards.list:
			if String(h["kind"]).begins_with("ons_"):
				mats[h.get("mat", "")] = true
	AbilityData.bare = was_bare
	T.check("twins: their onslaught is fire and ice", mats.size() == 2 and mats.has("fire") and mats.has("ice"), str(mats.keys()))
