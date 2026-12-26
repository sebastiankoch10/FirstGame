extends RefCounted
## Tests of the dragon Aschenfluegel (K81 package 3, scripts/sim/bosses/boss_dragon.gd; dragon_encounter,
## dragon_melee_try and dult_timeline of the GameMaker version). Called from run_tests.gd.

var T                              # the runner (run_tests.gd)
const DRAGON := preload("res://scripts/sim/bosses/boss_dragon.gd")

func run_all(runner) -> void:
	T = runner
	test_spawn()
	test_attacks()
	test_board_and_rings()
	test_tornados()
	test_bullets()
	test_beam_hits()
	test_script()
	test_strikes()
	test_recall()
	test_melee()
	test_flight()
	test_views()
	test_figure()

func _sim() -> Sim:
	var s: Sim = T.quiet()
	s.bosses.on = true
	s.test_no_death = true
	return s

## A dragon of the given stage, its entry over, standing above her.
func _dragon(s: Sim, stage: int = 3) -> Dictionary:
	var b: Dictionary = s.bosses.start_test(s, "dragon", stage)
	b["x"] = s.hero.x
	b["y"] = s.hero.y - 260.0
	b["state"] = "recovery"
	b["timer"] = 99.0
	return b

func _kinds(s: Sim, b: Dictionary) -> Dictionary:
	var out := {}
	for h in s.hazards.list:
		if int(h["owner"]) == int(b["hid"]):
			out[h["kind"]] = int(out.get(h["kind"], 0)) + 1
	return out

func _begin(s: Sim, b: Dictionary, key: String, form: int = -1, phase: int = 1) -> void:
	s.hazards.drop_owner(b["hid"])
	b["phase"] = phase
	b["form"] = form
	(b["def"] as BossDef).begin(s, b, key, form)
	b["form"] = -1

func test_spawn() -> void:
	var s := _sim()
	var b: Dictionary = s.bosses.start_test(s, "dragon", 3)
	var H := s.horde
	var i := H.index_of(b["hid"])
	T.check("dragon: the test mode brings it as in minute 30", i >= 0 and b["stage"] == 3 and b["unlocked"] == 9
		and T.near(H.max_hp[i], Bosses.HP_FACTOR * 9200.0 * 14.5 * T.level_hp, 1.0) and T.near(H.body_r[i], 108.0), "%f" % H.max_hp[i])
	T.check("dragon: its name and its nine abilities", b["name"] == "Aschenflügel" and (b["def"] as BossDef).abilities.size() == 9
		and (b["def"] as BossDef).label("stomp") == "Magmaeruption")
	T.check("dragon: an unknown boss is no test", s.bosses.start_test(s, "nobody", 1).is_empty())

func test_attacks() -> void:
	var s := _sim()
	var b := _dragon(s)
	var sc: Dictionary = b["scaling"]
	_begin(s, b, "beam")
	var k := _kinds(s, b)
	var first: Dictionary = s.hazards.list[0]
	T.check("dragon: the beam sweeps in three passes from its mouth", k.get("dragon_beam", 0) == 3 and first.has("sweep_from")
		and first["follow"] is Callable and T.near(absf(U.adiff(first["sweep_to"], first["sweep_from"])), 64.0), str(k))
	T.check("dragon: the warning runs faster with its encounter", T.near(b["warning"], maxf(0.55, 1.2 / float(sc["speed"])))
		and b["state"] == "windup" and b["cast"] == "Feuerstrahl")
	_begin(s, b, "arc")
	var arc: Dictionary = s.hazards.list[0]
	T.check("dragon: the fire arc is a fan of 150 degrees", _kinds(s, b) == {"dragon_arc": 1} and T.near(arc["span"], 150.0) and T.near(arc["r"], 360.0))
	_begin(s, b, "arc", 1)
	T.check("dragon: the split breath follows its complex arc", _kinds(s, b).get("dragon_cone", 0) == 5)
	_begin(s, b, "meteor")
	T.check("dragon: the meteor rain falls 16 times in phase 1", _kinds(s, b) == {"dragon_meteor": 16}, str(_kinds(s, b)))
	_begin(s, b, "meteor", -1, 3)
	k = _kinds(s, b)
	T.check("dragon: from phase 3 more meteors, a marching line and out then in", k.get("dragon_meteor", 0) > 18 and k.get("dragon_meteor_ring", 0) == 2, str(k))
	_begin(s, b, "stomp", 0)
	k = _kinds(s, b)
	T.check("dragon: the eruptions come in three rounds", k.get("dragon_magma", 0) >= 3 and k.get("dragon_magma", 0) <= 9, str(k))
	_begin(s, b, "slam")
	var rings := 0
	for h in s.hazards.list:
		if h["kind"] == "dragon_slam" and T.near(h["grow_to"], 320.0) and T.near(h["core_r"], 80.0):
			rings += 1
	T.check("dragon: the slam runs out from its body three times", rings == 3)

func test_board_and_rings() -> void:
	var s := _sim()
	var b := _dragon(s)
	_begin(s, b, "stomp", 1, 2)
	var k := _kinds(s, b)
	T.check("dragon: the burning board strikes both colours and burns after", k.get("dragon_meteor_cell", 0) == 2 and k.get("dragon_burn_cell", 0) == 2, str(k))
	var first: Dictionary = {}
	for h in s.hazards.list:
		if h["kind"] == "dragon_meteor_cell" and first.is_empty():
			first = h
	T.check("dragon: the first colour takes her place", Hazards.contains(first, s.hero.x, s.hero.y - Hazards.FEET))
	var s2 := _sim()
	var b2 := _dragon(s2)
	b2["stage"] = 1
	b2["unlocked"] = 3
	_begin(s2, b2, "stomp", 1, 2)
	T.check("dragon: before six abilities the board stays simple", _kinds(s2, b2).has("dragon_magma"))
	_begin(s, b, "vortex", 1, 2)
	k = _kinds(s, b)
	var gaps := 0
	for h in s.hazards.list:
		if h["kind"] == "dragon_fire_ring" and T.near(h["gap_w"], 70.0) and h["hit_once"]:
			gaps += 1
	T.check("dragon: six fire rings close in, each with an opening", gaps == 6 and k.get("dragon_vortex", 0) == 1, str(k))
	# a closing ring takes her as it passes
	s.hero.x = b["x"] + 500.0
	s.hero.y = b["y"] + 10.0
	var ring: Dictionary = {}
	for h in s.hazards.list:
		if h["kind"] == "dragon_fire_ring" and ring.is_empty():
			ring = h
	ring["gap_a"] = U.pdir(b["x"], float(b["y"]) - 10.0, s.hero.x, s.hero.y - 10.0) + 180.0
	var names: Array = []
	s.hero.max_hp *= 3.0                                   # enough to live through it: a death would fill her life again
	s.hero.hp = s.hero.max_hp
	for n in 60 * 6:
		var before := s.hero.hp
		s.step({})
		if s.hero.hp < before:
			names.append(s.last_hurt)
	T.check("dragon: a closing ring burns her when she stands in its way", names.has("Feuerring"), str(names))

func test_tornados() -> void:
	var s := _sim()
	var b := _dragon(s)
	_begin(s, b, "vortex", 0)
	var tw: Array = []
	for h in s.hazards.list:
		if h["kind"] == "dragon_twister":
			tw.append(h)
	T.check("dragon: three fire tornados rise in phase 1", tw.size() == 3 and not tw[0]["hit_once"])
	var p0 := Vector2(tw[0]["x"], tw[0]["y"])
	b["state"] = "active"
	T.run(s, 60 * 4)
	var p1 := Vector2(tw[0]["x"], tw[0]["y"])
	T.check("dragon: a tornado roams the field", p0.distance_to(p1) > 30.0, "%f" % p0.distance_to(p1))
	T.check("dragon: it roams within the field", s.map.play.has_point(p1))

func test_bullets() -> void:
	var s := _sim()
	var b := _dragon(s)
	s.hero.x = b["x"] + 400.0
	s.hero.y = b["y"]
	b["timer"] = 0.0
	s.bosses.test["ability"] = "void"
	var fams := {}
	var most := 0
	var life := 0.0
	for n in 60 * 6:
		s.step({})
		for i in s.shots.n:
			fams[s.shots.fam[i]] = true
			life = maxf(life, s.shots.life[i])
		most = maxi(most, s.shots.n)
	T.check("dragon: its void orbs fly in waves", fams.has(Shots.FAM_DARK) and most >= 12, "most %d" % most)
	T.check("dragon: its orbs fly four seconds", T.near(life, 4.0))
	var s2 := _sim()
	var b2 := _dragon(s2)
	b2["timer"] = 0.0
	s2.bosses.test["ability"] = "wind"
	var wind := false
	for n in 60 * 3:
		s2.step({})
		for i in s2.shots.n:
			wind = wind or s2.shots.fam[i] == Shots.FAM_WIND
	T.check("dragon: its wing storm sends gusts", wind)

func test_beam_hits() -> void:
	var s := _sim()
	var b := _dragon(s, 1)
	s.hero.x = b["x"] + 300.0
	s.hero.y = b["y"] + 200.0
	s.hero.max_hp *= 3.0                                       # one beam is more than nine tenths of a life without armour
	s.hero.hp = s.hero.max_hp
	_begin(s, b, "beam")
	for h in s.hazards.list:                                   # every pass stands on her
		h["sweep_from"] = U.pdir(h["x"], h["y"], s.hero.x, s.hero.y - Hazards.FEET)
		h["sweep_to"] = h["sweep_from"]
	var hits: Array = []
	for n in 60 * 3:
		s.step({})
		for e in T.events(s, "hero_hit"):
			hits.append(e["amount"])
	T.check("dragon: the beam burns her with its damage", hits.size() >= 1 and T.near(hits[0], b["cfg"]["damage"], 0.5),
		"%s of %s" % [hits.slice(0, 3), b["cfg"]["damage"]])

func test_script() -> void:
	var s := _sim()
	var b: Dictionary = s.bosses.start_test(s, "dragon", 3)
	b["x"] = s.hero.x
	b["y"] = s.hero.y - 600.0
	b["catch_cd"] = 1.0e9                                    # she stays out of reach on purpose: no catch-up here
	var order: Array = []
	var cage := false
	var said: Array = []
	for n in 60 * 60:
		s.hero.x = b["x"]
		s.hero.y = float(b["y"]) + 600.0                          # out of reach of its jaws
		s.step({})
		if b["state"] == "windup" and not b["cast_key"] in ["bite", "tail"] and (order.is_empty() or order[-1] != b["cast_key"]):
			order.append(b["cast_key"])
		cage = cage or b["cage"] != null
		for e in s.bosses.banner:
			if not said.has(e["text"]):
				said.append(e["text"])
		if order.size() >= 11:
			break
	T.check("dragon: phase 1 runs its written order", order.slice(0, 11) == ["strike", "beam", "task", "strike", "stomp", "vortex", "arc", "strike", "meteor", "slam", "strike"], str(order))
	T.check("dragon: the cauldron and the names of phase 1 show", cage and said.has("Phase 1 - Glutherz") and said.has("Glutkessel") and said.has("Sternenfall"), str(said))
	var s1 := _sim()
	var b1: Dictionary = s1.bosses.start_test(s1, "dragon", 1)
	b1["catch_cd"] = 1.0e9
	var order1: Array = []
	var cage1 := false
	for n in 60 * 40:
		s1.hero.x = b1["x"]
		s1.hero.y = float(b1["y"]) + 600.0
		s1.step({})
		if b1["state"] == "windup" and (order1.is_empty() or order1[-1] != b1["cast_key"]):
			order1.append(b1["cast_key"])
		cage1 = cage1 or b1["cage"] != null
		if order1.size() >= 4:
			break
	T.check("dragon: the first encounter plays only its first three abilities and no cauldron",
		order1.size() >= 4 and not cage1 and order1.all(func(k): return k in ["beam", "arc", "stomp", "strike", "task"]), str(order1))

func test_strikes() -> void:
	var s := _sim()
	var b := _dragon(s)
	var def: BossDef = b["def"]
	T.check("dragon: a plain strike has no name bar", def.step_extra(s, b, {"a": "strike", "k": "gust"}) and b["cast_key"] == "strike" and b["cast"] == ""
		and _kinds(s, b) == {"dragon_gust": 1} and T.near(def.rest(b), 0.4))
	s.hazards.drop_owner(b["hid"])
	def.step_extra(s, b, {"a": "strike", "k": "rift"})
	var line: Dictionary = s.hazards.list[0]
	T.check("dragon: the rift tears through her place and burns on", _kinds(s, b) == {"dragon_rift": 1, "dragon_rift_burn": 1}
		and Hazards.contains(line, s.hero.x, s.hero.y - Hazards.FEET), str(_kinds(s, b)))
	# she stands beside its jaws: it breathes the way it looks, not back through its body
	s.hero.x = float(b["x"]) - 150.0
	s.hero.y = float(b["y"]) - 40.0
	s.hazards.drop_owner(b["hid"])
	def.step_extra(s, b, {"a": "strike", "k": "gust"})
	T.check("dragon: its breath never runs back through its own body", absf(U.adiff(b["aim"], b["dir"])) < 75.0, "%f %f" % [b["aim"], b["dir"]])

func test_recall() -> void:
	var s := _sim()
	var b := _dragon(s)
	(b["def"] as BossDef).step_extra(s, b, {"a": "task", "k": "recall"})
	var shown: Array = b["shown"]
	var hz: Array = s.hazards.list.filter(func(h): return h["kind"] == "dragon_recall")
	var same := shown.size() == 3 and hz.size() == 3
	for i in hz.size():
		same = same and hz[i]["shape"] == shown[i]["shape"] and float(shown[i]["at"]) + float(shown[i]["time"]) < float(b["clock"]) + float(hz[0]["warning"])
	T.check("dragon: what glows up burns in the same order, and all is shown before the first blow", same)
	var kinds := {}
	for h in hz:
		kinds[h["shape"]] = true
	T.check("dragon: near and far both come", kinds.size() == 2, str(kinds))
	T.check("dragon: the task has its name", b["cast"] == "Gemerkte Glut" and b["state"] == "windup")
	# one who remembers is not hurt: she stands where it does not burn
	s.hero.hp = s.hero.max_hp
	var hurt := false
	b["timer"] = 99.0
	for n in 60 * 6:
		var next: Dictionary = {}
		for h in s.hazards.list:
			if h["kind"] == "dragon_recall" and float(h["age"]) < float(h["warning"]) + 0.3 and (next.is_empty() or float(h["warning"]) < float(next["warning"])):
				next = h
		if not next.is_empty():
			s.hero.x = float(b["x"]) + (320.0 if next["shape"] == "circle" else 120.0)
			s.hero.y = float(b["y"]) + 20.0
		var before := s.hero.hp
		s.step({})
		hurt = hurt or (s.hero.hp < before and s.last_hurt == "Gemerkte Glut")
	T.check("dragon: who remembers the order is not burnt", not hurt)

func test_melee() -> void:
	var s := _sim()
	var b := _dragon(s)
	b["timer"] = 0.0
	s.hero.x = b["x"] + 120.0
	s.hero.y = b["y"] + 20.0
	var kinds: Array = []
	for n in 60 * 26:
		s.hero.x = b["x"] + 120.0
		s.hero.y = float(b["y"]) + 20.0
		s.step({})
		for h in s.hazards.list:
			if String(h["kind"]) in ["dragon_bite", "dragon_tail"] and not kinds.has(h["kind"]):
				kinds.append(h["kind"])
	T.check("dragon: at its jaws it bites, then sweeps its tail", kinds.size() == 2 and kinds[0] == "dragon_bite" and kinds[1] == "dragon_tail", str(kinds))

func test_flight() -> void:
	var s := _sim()
	var b: Dictionary = s.bosses.start_test(s, "dragon", 3)
	var H := s.horde
	var i := H.index_of(b["hid"])
	H.hp[i] = H.max_hp[i] * 0.45
	var air := false
	var held := true
	for n in 60 * 8:
		s.hero.x = b["x"]
		s.hero.y = float(b["y"]) + 600.0
		s.step({})
		if b["air"]:
			if not air:
				H.damage(s, i, 50000.0, 0, 0.0)
				s.step({})
				held = T.near(H.hp[i], b["hp_lock"])
			air = true
	T.check("dragon: at half life it rises out of reach (Himmelsbrand)", air and held and b["phase"] == 3)

## It looks at her in eight directions; breath and bite start on her side of its body, the tail on the other.
func test_views() -> void:
	var s := _sim()
	var b := _dragon(s)
	b["x"] = s.map.play.get_center().x
	b["y"] = s.map.play.get_center().y
	var looks := true
	var fronts := true
	for k in 8:
		var a := k * 45.0
		s.hero.x = float(b["x"]) + U.ldx(300.0, a)
		s.hero.y = float(b["y"]) + U.ldy(300.0, a)
		_begin(s, b, "arc")
		looks = looks and U.dir8(b["dir"]) == k
		var z: Dictionary = s.hazards.list[-1]
		var out := Vector2(float(z["x"]) - float(b["x"]), float(z["y"]) - float(b["y"]) + 30.0)
		fronts = fronts and out.dot(Vector2(U.ldx(1.0, a), U.ldy(1.0, a))) > 60.0
	T.check("dragon: it looks at her in eight directions", looks)
	T.check("dragon: its breath starts in front of it in every direction", fronts)
	b["dir"] = 270.0
	DRAGON.look(b, 295.0)
	var kept: bool = T.near(b["dir"], 270.0)
	DRAGON.look(b, 305.0)
	T.check("dragon: it turns only when she clearly leaves its view", kept and T.near(b["dir"], 315.0) and T.near(b["facing"], 1.0))
	# the breath outlasts its attack: its jaws stay open and it keeps its view, also when she runs round it
	s = _sim()
	b = _dragon(s)
	_begin(s, b, "beam")
	var from: float = b["dir"]
	var held := true
	var open := true
	var burned := 0
	var turned := ""
	for i in 60 * 9:
		var burns := false
		if b["state"] == "windup":
			from = b["dir"]                                  # it looks at her for the next attack
		for h in s.hazards.list:
			burns = burns or (h["kind"] == "dragon_beam" and Hazards.is_active(h))
		if burns:
			burned += 1
			s.hero.x = float(b["x"]) + U.ldx(300.0, i * 2.0)
			s.hero.y = float(b["y"]) + U.ldy(300.0, i * 2.0)
			if held and not T.near(b["dir"], from):
				turned = "%s %s %.2f" % [b["state"], b["cast_key"], b["state_age"]]
			held = held and T.near(b["dir"], from)
			open = open and (b["fire"] or burned < 3)
		s.hero.hp = s.hero.max_hp
		s.step({})
	T.check("dragon: as long as its beam burns it keeps its view and its jaws are open", burned > 240 and held and open, "%d frames, turned: %s, open: %s" % [burned, turned, open])
	# the split breath: of several cones at once its head follows the one it looks at, before they burn and while they do
	b = _dragon(s)
	_begin(s, b, "arc", 1)
	var worst := 0.0
	var seen := 0
	for i in 60 * 12:
		if b["cast_key"] != "arc":
			break
		if b["fire"]:
			seen += 1
			worst = maxf(worst, absf(U.adiff(b["fire_a"], b["dir"])))
		s.hero.hp = s.hero.max_hp
		s.step({})
	T.check("dragon: in its split breath it looks at the cone before it", seen > 200 and worst < 36.0, "%d frames, %.1f degrees off" % [seen, worst])

## Its painted figure: every pose in every view with all its points inside the picture; it turns through the views
## between and its points stay near their places.
func test_figure() -> void:
	var cells: Dictionary = DragonFigure.meta()["cells"]
	var missing: Array = []
	var stray: Array = []
	for p in DragonFigure.INTO:
		for v in ["down", "down_left", "left", "up_left", "up"]:
			var key := "%s_%s" % [p, v]
			var c: Dictionary = cells.get(DragonFigure.SAME.get(key, key), {})
			if c.is_empty():
				missing.append("%s_%s" % [p, v])
				continue
			for q in c["points"]:
				var at := Vector2(float(c["foot"][0]) + float(q[0]), float(c["foot"][1]) - float(q[1]))
				if not Rect2(-12, -12, float(c["rect"][2]) + 24.0, float(c["rect"][3]) + 24.0).has_point(at):
					stray.append("%s_%s %s" % [p, v, at])
	T.check("dragon: every pose is painted in all five views", missing.is_empty(), str(missing))
	T.check("dragon: the points lie on its pictures", stray.is_empty(), str(stray))
	# the fire of the rules starts where the painted mouth is (a unit is two image pixels, ground depth 0.788)
	var far := 0.0
	for k in 8:
		var pic: Array = DragonFigure.picture("breath", k)
		var at := DragonFigure.rest(pic)[DragonFigure.P.MOUTH] * 0.5
		var m: Array = DRAGON.MOUTHS[k]
		far = maxf(far, at.distance_to(Vector2(m[0].x, float(m[1]) - m[0].y * 0.788)))
	T.check("dragon: its fire starts at its painted mouth in every view", far < 14.0, "%.1f units off" % far)
	var s := _sim()
	var b := _dragon(s)
	var f := DragonFigure.new()
	b["dir"] = 270.0
	f.show_boss(b, Vector3.ZERO, 0.0, 0.0, 0.0, 1.0 / 60.0)
	b["dir"] = 90.0
	var seen := {}
	for n in 90:
		f.show_boss(b, Vector3.ZERO, 0.0, 0.0, 0.0, 1.0 / 60.0)
		seen[f.view] = true
	var wild := 0.0
	for v in f.off:
		wild = maxf(wild, v.length())
	T.check("dragon: it turns round through the views between", f.view == 2 and seen.size() == 4, str(seen.keys()))
	T.check("dragon: standing, its body only breathes", wild < 45.0, "%.1f" % wild)
	f.free()
