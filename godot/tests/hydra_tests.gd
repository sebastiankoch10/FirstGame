extends RefCounted
## Tests of the hydra (K81 package 3, scripts/sim/bosses/boss_hydra.gd; hydra_boss, hydra_attacks and the written fight
## of the GameMaker version). Called from run_tests.gd.

var T                              # the runner (run_tests.gd)
const HYDRA := preload("res://scripts/sim/bosses/boss_hydra.gd")

func run_all(runner) -> void:
	T = runner
	test_spawn()
	test_arena()
	test_shield()
	test_attacks()
	test_bite()
	test_script()
	test_strikes()
	test_task()
	test_heads_and_storm()
	test_sleepers()
	test_necks()
	test_enrage()
	test_reset_and_death()
	test_schedule()

func _sim() -> Sim:
	var s: Sim = T.quiet()
	s.bosses.on = true
	s.test_no_death = true
	return s

## A hydra in its pool with the heroine in the middle of its arena, the flood standing.
func _hydra(s: Sim) -> Dictionary:
	var b: Dictionary = s.bosses.start_test(s, "hydra", 3)
	_inside(s, b)
	var A: Dictionary = b["hyd"]["arena"]
	A["on"] = true
	A["rise"] = 1.0
	b["state"] = "recovery"
	b["timer"] = 99.0
	return b

func _inside(s: Sim, b: Dictionary) -> void:
	var M := HYDRA.mid(b["hyd"])
	s.hero.x = M.x
	s.hero.y = M.y

func _kinds(s: Sim, b: Dictionary) -> Dictionary:
	var out := {}
	for h in s.hazards.list:
		if int(h["owner"]) == int(b["hid"]):
			out[h["kind"]] = int(out.get(h["kind"], 0)) + 1
	return out

func _begin(s: Sim, b: Dictionary, key: String) -> void:
	(b["def"] as BossDef).begin(s, b, key, -1)

func _run(s: Sim, b: Dictionary, seconds: float, hold: bool = true) -> Array:
	var hits: Array = []
	for n in int(seconds * 60.0):
		if hold:
			b["timer"] = 99.0 if b["state"] == "recovery" else b["timer"]
		s.take_events()
		s.step({})
		for e in s.take_events():
			if e["t"] == "hero_hit":
				e["src"] = s.last_hurt
				hits.append(e)
	return hits

func test_spawn() -> void:
	var s := _sim()
	var b: Dictionary = s.bosses.start_test(s, "hydra", 3)
	var H := s.horde
	var i := H.index_of(b["hid"])
	var Y: Dictionary = b["hyd"]
	var alive := 0
	for k in Y["necks"]:
		alive += 1 if k["alive"] else 0
	T.check("hydra: it lies in its pool at the boss point of the hall", T.near(b["x"], s.map.boss.x) and T.near(b["y"], s.map.boss.y)
		and T.near(s.map.boss.x, 2048.0) and T.near(s.map.boss.y, 2048.0 - 2.0 * 48.0), str(s.map.boss))
	T.check("hydra: its life, name and eight abilities", i >= 0 and T.near(H.max_hp[i], Bosses.HP_FACTOR * 9200.0 * 14.5 * T.level_hp, 1.0)
		and b["name"] == "DER CHOR" and (b["def"] as BossDef).abilities.size() == 8 and b["unlocked"] == 9)
	T.check("hydra: three of its five fighting heads are awake at first", alive == 3 and (Y["necks"] as Array).size() == 5)
	T.check("hydra: body, heads and necks are its hit shapes", (b["parts"] as Array).size() == 3 + 3 * 3, str((b["parts"] as Array).size()))
	T.check("hydra: phases at 70 and 35 percent", (b["def"] as BossDef).phase_of(0.71) == 1 and (b["def"] as BossDef).phase_of(0.7) == 2
		and (b["def"] as BossDef).phase_of(0.35) == 3)

func test_arena() -> void:
	var s := _sim()
	var b: Dictionary = s.bosses.start_test(s, "hydra", 3)
	var A: Dictionary = b["hyd"]["arena"]
	s.hero.x = b["x"]
	s.hero.y = float(b["y"]) + 900.0
	for n in 60:
		s.step({})
	T.check("hydra: outside its arena it only watches", not A["on"] and (b["def"] as BossDef).waits(s, b) and b["state"] != "windup")
	_inside(s, b)
	for n in 150:
		s.step({})
	T.check("hydra: in the half circle the flood rises and the fight begins", A["on"] and float(A["rise"]) >= 0.9
		and not (b["def"] as BossDef).waits(s, b), "%f" % A["rise"])
	s.hero.x = float(A["cx"]) + float(A["r"]) + 40.0
	s.hero.y = float(A["cy"]) + 20.0
	s.step({})
	var d := U.pdist(A["cx"], A["cy"], s.hero.x, s.hero.y)
	T.check("hydra: the water holds her at its edge", d <= float(A["r"]) + HYDRA.WADE + 0.5, "%f" % d)
	var hits := _run(s, b, 1.5)
	var flood := hits.filter(func(e): return e.get("src", "") == "Flut des Chors")
	T.check("hydra: its touch hurts in ticks", flood.size() >= 2, str(hits.size()))

func test_shield() -> void:
	var s := _sim()
	var b := _hydra(s)
	var H := s.horde
	var i := H.index_of(b["hid"])
	s.hero.x = b["x"]
	s.hero.y = float(b["y"]) + 900.0
	var outside := H.damage(s, i, 100.0, 0, 90.0)
	_inside(s, b)
	var inside := H.damage(s, i, 100.0, 0, 90.0)
	T.check("hydra: from outside its arena a hit counts for nothing", T.near(outside, 0.0) and inside > 0.0, "%f %f" % [outside, inside])
	s.step({})
	var best: Array = []
	for p in b["parts"]:
		if best.is_empty() or U.pdist(p[0], p[1], s.hero.x, s.hero.y) - float(p[2]) < U.pdist(best[0], best[1], s.hero.x, s.hero.y) - float(best[2]):
			best = p
	T.check("hydra: the part nearest to her is where the abilities meet it", T.near(H.x[i], best[0]) and T.near(H.y[i], best[1])
		and T.near(H.body_r[i], best[2]) and best[2] != 75.0, str(best))

func test_attacks() -> void:
	var s := _sim()
	var b := _hydra(s)
	_begin(s, b, "wave")
	var wave: Dictionary = s.hazards.list[0]
	T.check("hydra: the ring wave rolls in from the edge, the north half dry", wave["kind"] == "hydra_wave" and T.near(wave["grow_to"], 170.0)
		and T.near(wave["gap_w"], 180.0) and T.near(wave["gap_a"], 90.0) and wave["hit_once"])
	T.check("hydra: its attack runs through the wind-up, the name bar over it", b["state"] == "windup" and T.near(b["warning"], 3.9) and b["cast"] == "Ringwelle")
	for key in ["geyser", "cross", "checker", "mist"]:
		s.hazards.drop_owner(b["hid"])
		b["hyd"]["ev"] = []
		_begin(s, b, key)
	var k := _kinds(s, b)
	T.check("hydra: the mist takes two quarters three times", k.get("hydra_mist", 0) == 6, str(k))
	s.hazards.drop_owner(b["hid"])
	_begin(s, b, "geyser")
	var g: Dictionary = s.hazards.list[0]
	var M := HYDRA.mid(b["hyd"])
	T.check("hydra: the geyser erupts in the middle of the arena", g["kind"] == "hydra_geyser" and T.near(g["r"], 150.0) and T.near(g["x"], M.x) and T.near(g["y"], M.y))
	s.hazards.drop_owner(b["hid"])
	_begin(s, b, "cross")
	T.check("hydra: the cross breath is four lines from its heads", _kinds(s, b).get("hydra_beam", 0) == 4, str(_kinds(s, b)))
	s.hazards.drop_owner(b["hid"])
	_begin(s, b, "checker")
	var cells: int = _kinds(s, b).get("hydra_cell", 0)
	T.check("hydra: the checkerboard bursts from the floor tiles in two patterns", cells >= 16 and cells <= 28, str(cells))
	s.hazards.drop_owner(b["hid"])
	b["hyd"]["ev"] = []
	_begin(s, b, "row")
	_run(s, b, 1.0)
	T.check("hydra: in the row each head locks onto her", _kinds(s, b).get("hydra_row", 0) >= 1, str(_kinds(s, b)))
	var A: Dictionary = b["hyd"]["arena"]
	s.hazards.drop_owner(b["hid"])
	b["hyd"]["ev"] = []
	_begin(s, b, "flood")
	_run(s, b, 3.2)
	T.check("hydra: the rising flood presses 120 into the arena", T.near(float(A["base"]) - float(A["r"]), 120.0, 1.0), "%f" % A["r"])

func test_bite() -> void:
	var s := _sim()
	var b := _hydra(s)
	_begin(s, b, "bite")
	var hits := _run(s, b, 1.7)
	var bites := hits.filter(func(e): return e.get("src", "") == "Biss des Chors")
	T.check("hydra: the heavy bite strikes her in its line", bites.size() == 1, str(bites.size()))
	var s2 := _sim()
	var b2 := _hydra(s2)
	s2.heavy.enabled = false                            # her heavy blow would spend the counter at once
	_begin(s2, b2, "bite")
	var perfect := 0
	for n in int(1.7 * 60.0):
		b2["timer"] = 99.0 if b2["state"] == "recovery" else b2["timer"]
		s2.step({"dodge": n == 86})                    # she rolls just before the bite lands
		for e in s2.take_events():
			perfect += 1 if e["t"] == "perfect_dodge" else 0
	T.check("hydra: a roll through the bite is a perfect dodge and opens the counter", perfect == 1 and s2.heavy.counter_until > s2.time, str(perfect))

func test_script() -> void:
	var s := _sim()
	var b: Dictionary = s.bosses.start_test(s, "hydra", 3)
	var order: Array = []
	var said: Array = []
	for n in 60 * 110:
		_inside(s, b)
		s.step({})
		if b["state"] == "windup" and (order.is_empty() or order[-1] != b["cast_key"]):
			order.append(b["cast_key"])
		for e in s.bosses.banner:
			if not said.has(e["text"]):
				said.append(e["text"])
		if order.size() >= 14:
			break
	T.check("hydra: phase 1 runs its written order, plain blows between the great attacks, its task in the middle", order == ["strike", "row", "strike", "bite", "geyser", "strike", "cross", "task",
		"strike", "wave", "checker", "strike", "mist", "flood"], str(order))
	T.check("hydra: its names show", said.has("DER CHOR") and said.has("Phase 1 - Drei Stimmen") and said.has("Kreuzatem"), str(said))

## Its plain blows: a head snaps down on her place, another spits across the floor; each strikes once and both can be left.
func test_strikes() -> void:
	for key in ["jab", "spit"]:
		var s := _sim()
		var b := _hydra(s)
		T.check("Chor: the blow %s begins, without a name over it" % key, (b["def"] as BossDef).step_extra(s, b, {"a": "strike", "k": key}) and b["state"] == "windup" and b["cast"] == "" and T.near(b["warning"], 0.8, 0.1))
		var h: Dictionary = s.hazards.list[0]
		T.check("Chor: it is aimed at her", Hazards.contains(h, s.hero.x, s.hero.y - Hazards.FEET), str(h["kind"]))
		var hits := _run(s, b, 1.6)
		T.check("Chor: %s strikes her once where she stood" % key, hits.size() == 1 and hits[0]["src"] in ["Kopfstoss", "Wasserstrahl"], str(hits.size()))
		var s2 := _sim()
		var b2 := _hydra(s2)
		(b2["def"] as BossDef).step_extra(s2, b2, {"a": "strike", "k": key})
		s2.hero.x += 110.0
		T.check("Chor: who steps aside is missed by %s" % key, _run(s2, b2, 1.6).is_empty())

## Grosser Atem: close to the robe she is thrown short of the wall of water, far out into it; in the last phase they draw
## her in again.
func test_task() -> void:
	var lost := {}
	for far: float in [40.0, 250.0]:
		var s := _sim()
		var b := _hydra(s)
		var A: Dictionary = b["hyd"]["arena"]
		s.hero.x = A["cx"]
		s.hero.y = float(A["cy"]) + far
		(b["def"] as BossDef).step_extra(s, b, {"a": "task", "k": "breath"})
		T.check("Chor: his task shows its name", b["cast"] == "Grosser Atem" and T.near(b["warning"], 3.18, 0.02), "%s %f" % [b["cast"], b["warning"]])
		var y0 := s.hero.y
		lost[far] = _run(s, b, 4.2).filter(func(e): return e["src"] == "Grosser Atem").size()
		if far < 100.0:
			T.check("Chor: his breath throws her out over the floor", s.hero.y > y0 + 100.0, "%f -> %f" % [y0, s.hero.y])
	T.check("Chor: close to the robe she lands before the wall, far out in it", lost[40.0] == 0 and lost[250.0] == 1, str(lost))
	for stay: bool in [true, false]:
		var s := _sim()
		var b := _hydra(s)
		b["phase"] = 3
		var A: Dictionary = b["hyd"]["arena"]
		s.hero.x = A["cx"]
		s.hero.y = float(A["cy"]) + 40.0
		(b["def"] as BossDef).step_extra(s, b, {"a": "task", "k": "breath"})
		var bad := _run(s, b, 4.0).size()                    # until the wall of water at the rim has fallen
		s.hero.y = float(A["cy"]) + (90.0 if stay else float(A["r"]) - 12.0)
		var after := _run(s, b, 2.6).filter(func(e): return e["src"] == "Grosser Atem").size()
		T.check("Chor: in the last phase he draws her in again: %s" % ("near him into his mouths" if stay else "far out she is safe"), bad == 0 and after == (1 if stay else 0), "%d %d" % [bad, after])

func test_heads_and_storm() -> void:
	var s := _sim()
	var b := _hydra(s)
	var H := s.horde
	var i := H.index_of(b["hid"])
	H.hp[i] = H.max_hp[i] * 0.6
	b["timer"] = 0.0
	var changed := false
	for n in 60 * 8:
		_inside(s, b)
		s.step({})
		if b["phase"] == 2:
			changed = true
	var alive: Array = []
	for k in (b["hyd"]["necks"] as Array).size():
		if b["hyd"]["necks"][k]["alive"]:
			alive.append(k)
	T.check("hydra: in phase 2 one head falls silent and two wake", changed and alive == [0, 2, 3, 4], str(alive))
	var s3 := _sim()
	var b3 := _hydra(s3)
	var H3 := s3.horde
	var j := H3.index_of(b3["hid"])
	H3.hp[j] = H3.max_hp[j] * 0.3
	b3["timer"] = 0.0
	for n in 60 * 10:
		_inside(s3, b3)
		s3.step({})
		if b3["air"]:
			break
	H3.damage(s3, j, 500.0, 0, 90.0)
	s3.step({})
	T.check("hydra: in the storm flood it dives out of reach", b3["air"] and b3["phase"] == 3 and H3.hp[j] >= float(b3["hp_lock"]) - 0.01)

## Parts of its body a hit finds near a head.
func _hittable(b: Dictionary, k: Dictionary) -> bool:
	for p in b["parts"]:
		if float(p[2]) == HYDRA.HIT_HEAD and Vector2(p[0], p[1]).distance_to(Vector2(k["hx"], k["hy"])) < 60.0:
			return true
	return false

## Seven faces are always there (user 24.12.2026): who sleeps hangs on the robe and cannot be hit until he wakes, and the
## two behind never can; the seventh opens his sewn mouth only when the hall drowns.
func test_sleepers() -> void:
	var s := _sim()
	var b := _hydra(s)
	var H: Dictionary = b["hyd"]
	_run(s, b, 1.0)
	var N: Array = H["necks"]
	T.check("Chor: seven heads from the start", N.size() == 5 and (H["rear"] as Array).size() == 2)
	T.check("Chor: the fourth and fifth head sleep low on the robe", float(N[3]["doze"]) == 1.0 and float(N[4]["doze"]) == 1.0 and float(N[3]["hh"]) < 60.0 and not N[3]["open"])
	T.check("Chor: only waking heads can be hit", _hittable(b, N[0]) and _hittable(b, N[1]) and _hittable(b, N[2]) and not _hittable(b, N[3]) and not _hittable(b, N[4]))
	T.check("Chor: the two behind cannot be hit", not _hittable(b, H["rear"][0]) and not _hittable(b, H["rear"][1]))
	(b["def"] as BossDef).step_extra(s, b, {"a": "heads", "keep": [0, 1, 2, 3, 4], "t": 0.5})
	_run(s, b, 4.0)
	T.check("Chor: the sleepers wake, rise and can be hit", N[3]["alive"] and float(N[3]["doze"]) == 0.0 and _hittable(b, N[3]) and _hittable(b, N[4]))
	T.check("Chor: the seventh keeps his mouth shut", not H["rear"][HYDRA.LOCKED]["open"])
	(b["def"] as BossDef).enrage(s, b)
	_run(s, b, 0.2)
	T.check("Chor: when the hall drowns all seven scream", H["rear"][HYDRA.LOCKED]["open"] and N[0]["open"] and N[4]["open"])

## A head that swings over the whole arena never makes its neck flip from one side to the other.
func test_necks() -> void:
	var s := _sim()
	var b := _hydra(s)
	var worst := 0.0
	for n in b["hyd"]["necks"]:
		var k: Dictionary = (n as Dictionary).duplicate()
		k["doze"] = 0.0
		k["yaw"] = 270.0
		for y in [40.0, 160.0, 300.0]:
			var last := Vector3.ZERO
			for i in 121:
				k["hx"] = float(b["x"]) - 300.0 + i * 5.0
				k["hy"] = float(b["y"]) + y
				k["hh"] = 40.0
				var q := HYDRA.bez(HYDRA.curve(k), 0.45)
				if i > 0:
					worst = maxf(worst, q.distance_to(last))
				last = q
	T.check("Chor: a neck follows its head without a jump", worst < 15.0, "%.1f per 5" % worst)

func test_enrage() -> void:
	var s := _sim()
	var b := _hydra(s)
	var def: BossDef = b["def"]
	b["phase"] = 3
	T.check("hydra: its fight clock waits for the shrinking arena", not def.enrage_clock(s, b))
	def.step_extra(s, b, {"a": "shrink", "to": 240.0, "dur": 150.0})
	T.check("hydra: then it runs", def.enrage_clock(s, b))
	b["rage_t"] = 150.0
	_run(s, b, 0.1)
	var A: Dictionary = b["hyd"]["arena"]
	T.check("hydra: Ertrinkender Saal floods the arena", b["enraged"] and A["drown"] and b["cast"] == "Ertrinkender Saal")
	_run(s, b, 9.5)
	s.hero.hp = s.hero.max_hp
	s.hero.guard_time = 0.0
	var hits := _run(s, b, 1.0)
	var big := hits.filter(func(e): return float(e.get("amount", 0.0)) >= s.hero.max_hp * 0.3)
	T.check("hydra: then each touch costs a third of her life", T.near(A["r"], 0.0, 1.0) and big.size() >= 1, "%f %d" % [A["r"], hits.size()])

func test_reset_and_death() -> void:
	var s := _sim()
	var b := _hydra(s)
	var Y: Dictionary = b["hyd"]
	(b["def"] as BossDef).step_extra(s, b, {"a": "heads", "keep": [0, 1, 2, 3, 4], "t": 1.0})
	(b["def"] as BossDef).step_extra(s, b, {"a": "shrink", "to": 240.0, "dur": 1.0})
	_run(s, b, 2.0)
	s.bosses.restart(s)
	var alive := 0
	for k in Y["necks"]:
		alive += 1 if k["alive"] else 0
	T.check("hydra: a lost life brings back three awake heads and the whole arena", alive == 3 and T.near(Y["arena"]["base"], HYDRA.ARENA_R))
	var H := s.horde
	H.hp[H.index_of(b["hid"])] = 0.0
	s.step({})
	var M := HYDRA.mid(Y)
	var chest := false
	for p in s.pickups.list:
		if p["kind"] == "chest" and T.near(p["x"], M.x, 1.0) and T.near(p["y"], M.y + 30.0, 1.0):
			chest = true
	T.check("hydra: its chest falls in the arena", chest)
	_run(s, b, 2.6, false)
	T.check("hydra: it sinks and is gone after its death", s.bosses.list.is_empty())

func test_schedule() -> void:
	var s := _sim()
	T.check("hydra: it is the boss of minute 30 in the temple", s.bosses.covers_slot(5) and s.bosses.final_pending())
