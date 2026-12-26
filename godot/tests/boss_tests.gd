extends RefCounted
## Tests of the frame of the bosses (K81 package 3, scripts/sim/bosses.gd and bosses/boss_def.gd; boss_v2_scaling,
## boss_v2_init, boss_encounter_flow, boss_v2_die and dult_* of the GameMaker version, K79). A small boss of the test
## stands in for the real ones. Called from run_tests.gd.

var T                              # the runner (run_tests.gd)

## A boss of the test: three steps in phase 1 (a blow on her, a cut ring, a rest), one in phase 2.
class TestBoss extends BossDef:
	var begun: Array = []
	func _init() -> void:
		id = "test"
		name = "Testboss"
		radius = 70.0
		enrage_name = "Testende"
		abilities = [["a", "Hieb A"], ["b", "Ring B"], ["c", "Feld C"], ["d", "Sturz D"]]
	func timeline(_b: Dictionary, phase: int) -> Dictionary:
		if phase == 1:
			return {"loop": 1, "steps": [{"a": "say", "text": "Phase 1", "phase": true}, {"a": "attack", "k": "a"},
				{"a": "attack", "k": "d"}, {"a": "attack", "k": "b", "cut": 0.3, "say": "Ringschnitt"}, {"a": "rest", "t": 0.5}]}
		return {"loop": 0, "steps": [{"a": "attack", "k": "c"}, {"a": "rest", "t": 0.4}]}
	func begin(sim, b: Dictionary, key: String, _form: int) -> void:
		begun.append(key)
		var hero: Hero = sim.hero
		match key:
			"a":
				sim.hazards.circle(b["hid"], "t_a", hero.x, hero.y - 10.0, 60, 0.8, 0.2, dmg(b, 10.0), "Hieb A")
				sim.bosses.windup(b, key, 0.8, 0.2)
			"b":
				sim.hazards.ring(b["hid"], "t_b", b["x"], b["y"], 400, 300, 0.6, 3.0, dmg(b, 5.0), "Ring B")
				sim.bosses.windup(b, key, 0.6, 3.0)
			"c":
				sim.hazards.circle(b["hid"], "t_c", hero.x + 300.0, hero.y, 40, 0.5, 0.2, dmg(b, 5.0), "Feld C")
				sim.bosses.windup(b, key, 0.5, 0.2)
			"d":
				sim.bosses.windup(b, key, 0.5, 0.2)

func run_all(runner) -> void:
	T = runner
	test_scaling()
	test_force()
	test_most()
	test_spawn()
	test_body()
	test_flow_and_bar()
	test_script()
	test_phase()
	test_enrage_and_restart()
	test_nothing_stays()
	test_death()
	test_cage_and_lift()
	test_schedule()
	test_bosstest()

func _sim() -> Sim:
	var s: Sim = T.quiet()
	s.bosses.on = true
	s.time = 600.0
	s.bosses.next_slot = Bosses.SLOTS.size()   # the test bosses stand alone: the schedule (behemoth at minute 10) stays out
	return s

func _boss(s: Sim, def: BossDef = null, slot: int = 1) -> Dictionary:
	return s.bosses.spawn(s, def if def != null else TestBoss.new(), slot, Vector2(s.hero.x, s.hero.y - 250.0))

## Five bosses strike harder than the scaling says, the others not (user, click 26.12.2026: as hard as before).
func test_force() -> void:
	var want := {"grave": 1.5, "masks": 1.6, "dragon": 1.55, "behemoth": 1.25, "glass": 1.15}
	var wrong := []
	for key: String in Bosses.DEFS:
		var s := Sim.new()
		var def: BossDef = load(Bosses.DEFS[key]).new()
		var b := s.bosses.spawn(s, def, -1, Vector2.INF, 600.0)
		if not T.near(b["scaling"]["damage"], Bosses.scaling(600.0, s.level_hp, s.level_dmg)["damage"] * float(want.get(key, 1.0))):
			wrong.append(key)
	T.check("boss: five bosses strike harder, the others as the scaling says", wrong.is_empty(), str(wrong))

## Only the Vernichtungsangriff takes all of her life at once; every other blow at most nine tenths (user, click 26.12.2026).
func test_most() -> void:
	var s := _sim()
	var b := _boss(s)
	var hero := s.hero
	var hid: int = b["hid"]
	var strike := func(o: Dictionary) -> void:
		hero.hp = hero.max_hp
		s.hazards.circle(hid, "t_most", hero.x, hero.y - Hazards.FEET, 60, 0.0, 0.1, hero.max_hp * 5.0, "Hieb", o)
	var full := hero.max_hp
	var lives := s.lives
	strike.call({"hit_once": true})
	s.hazards.step(s)
	T.check("boss: a blow of five lives leaves her a tenth", T.near(hero.hp, full * 0.1, 0.5) and s.lives == lives, "%f" % hero.hp)
	s.hazards.circle(hid, "t_most", hero.x, hero.y - Hazards.FEET, 60, 0.0, 0.1, full * 5.0, "Hieb", {"hit_once": true})
	s.hazards.step(s)
	T.check("boss: a second blow in the same moment takes no more", T.near(hero.hp, full * 0.1, 0.5) and s.lives == lives, "%f" % hero.hp)
	s.hazards.list.clear()
	s.time += Hero.BOSS_WINDOW + 0.01
	s.hazards.circle(hid, "t_most", hero.x, hero.y - Hazards.FEET, 60, 0.0, 0.1, full * 5.0, "Hieb", {"hit_once": true})
	s.hazards.step(s)
	T.check("boss: the next blow after it does kill her", s.lives == lives - 1, "lives %d" % s.lives)
	s = _sim()
	hero = s.hero
	lives = s.lives
	var start := s.time
	var after: Array[float] = []
	for w: Array in [[0.0, 0.05], [0.28, 5.0], [0.31, 5.0]]:  # a small one first must not open the way for two great ones
		s.time = start + float(w[0])
		hero.receive(s, hero.max_hp * float(w[1]), 0.0, 0.0, 0.0, "Hieb", false, Hero.BOSS_MOST)
		after.append(hero.hp)
	T.check("boss: two great blows close together take nine tenths of a life at most, whatever came before",
		s.lives == lives and T.near(after[0] - after[2], full * Hero.BOSS_MOST, 0.5), "%s, lives %d of %d" % [after, s.lives, lives])
	s = _sim()
	b = _boss(s)
	T.check("boss: a shot of a boss is bound too, one of the horde is not", T.near(s.bosses.most(b["hid"]), Hero.BOSS_MOST) and s.bosses.most(0) == INF
		and s.bosses.most(987654) == INF)
	var before := s.lives
	s.hero.receive(s, s.hero.max_hp * 10.0, 1.0, 0.0, 0.0, "Testende", true)
	T.check("boss: the Vernichtungsangriff still takes all of it", s.lives == before - 1)

func test_scaling() -> void:
	var c := Bosses.scaling(600.0, T.level_hp, T.level_dmg)
	T.check("boss: life and damage of minute 10 as in the template", T.near(c["hp"], 1.9 * T.level_hp) and T.near(c["damage"], 1.6 * T.level_dmg)
		and T.near(c["speed"], 1.07) and c["projectiles"] == 0)
	c = Bosses.scaling(1800.0, T.level_hp, T.level_dmg)
	T.check("boss: life of minute 30 is the last tier", T.near(c["hp"], 14.5 * T.level_hp) and c["tier"] == 5 and c["projectiles"] == 2)
	T.check("boss: an encounter has 3, 6 or 9 abilities", Bosses.unlocked_for(1) == 3 and Bosses.unlocked_for(3) == 6 and Bosses.unlocked_for(5) == 9)

func test_spawn() -> void:
	var s := _sim()
	var H := s.horde
	for k in 6:
		T.dummy(s, 200.0 + k * 20.0, 100.0)
	var b := _boss(s)
	var i := H.index_of(b["hid"])
	T.check("boss: it is an entry of the horde with its own body", i >= 0 and H.flags[i] & Horde.F_BOSS != 0 and T.near(H.body_r[i], 70.0) and T.near(H.max_r, 70.0))
	T.check("boss: its life is the template's", T.near(H.max_hp[i], Bosses.HP_FACTOR * 9200.0 * 1.9 * T.level_hp, 1.0), "%f" % H.max_hp[i])
	T.check("boss: a main boss takes the horde away and holds it", H.count == 1 and s.population.hold)
	var s2 := _sim()
	for k in 6:
		T.dummy(s2, 200.0 + k * 20.0, 100.0)
	var mini := TestBoss.new()
	mini.main = false
	_boss(s2, mini, 0)
	T.check("boss: with a miniboss the horde stays", s2.horde.count == 7 and not s2.population.hold)

func test_body() -> void:
	var s := _sim()
	var H := s.horde
	var b := _boss(s)
	var i := H.index_of(b["hid"])
	T.check("boss: abilities know it as a boss", Form.boss(H, i))
	T.check("boss: its body reaches its radius", T.near(H.body_distance(i, H.x[i] + 80.0, H.y[i] - 10.0), 10.0))
	T.check("boss: a query finds it by its body", H.in_radius(H.x[i] + 100.0, H.y[i] - 10.0, 40.0).has(i))
	var hp0 := H.hp[i]
	H.damage(s, i, 500.0, 0, 0.0, true)
	T.check("boss: it takes damage and no stagger", H.hp[i] < hp0 and H.hit_stun[i] <= 0.0)
	H.x[i] += 300.0
	T.run(s, 1)
	T.check("boss: its own code keeps its place", T.near(H.x[i], b["x"]))

func test_flow_and_bar() -> void:
	var s := _sim()
	var b := _boss(s)
	T.run(s, 30)
	T.check("boss: it waits during its entry", b["state"] == "intro" and T.near(s.hero.hp, 104.0))
	var bar := ""
	for k in 150:
		s.step({})
		if b["state"] == "windup" and bar == "":
			bar = b["cast"]
	T.check("boss: the name bar shows the coming mechanic", bar == "Hieb A", bar)
	T.check("boss: the blow of its clock struck her", s.hero.hp < 104.0, "hp %f" % s.hero.hp)
	T.check("boss: the phase title is shown", s.bosses.banner.size() >= 1)

func test_script() -> void:
	var keys: Array = []
	for run_n in 2:
		var s := _sim()
		s.test_no_death = true
		var def := TestBoss.new()
		_boss(s, def)
		T.run(s, 60 * 12)
		keys.append(def.begun.duplicate())
	var first: Array = keys[0]
	T.check("boss: the script runs in its order and repeats from its loop", first.size() >= 6 and first[0] == "a" and first[1] == "b" and first[2] == "a" and first[3] == "b", str(first))
	T.check("boss: an attack beyond the encounter's abilities is left out", not first.has("d"))
	T.check("boss: every attempt runs the same script", keys[0] == keys[1])
	var s := _sim()
	var b := _boss(s)
	var cut_seen := false
	for k in 60 * 6:
		s.step({})
		if b["cast"] == "Ringschnitt" and b["state"] == "recovery" and s.hazards.count_of(b["hid"], "t_b") > 0:
			cut_seen = true
	T.check("boss: a cut attack lets the next step start while its blocks still burn", cut_seen)

func test_phase() -> void:
	var s := _sim()
	s.test_no_death = true
	var def := TestBoss.new()
	var b := _boss(s, def)
	var H := s.horde
	T.run(s, 200)
	var i := H.index_of(b["hid"])
	H.hp[i] = H.max_hp[i] * 0.7
	var changed := false
	for k in 60 * 5:
		s.step({})
		changed = changed or b["phase"] == 2
	T.check("boss: below 75 % it turns to phase 2", changed)
	T.check("boss: phase 2 plays its own script", def.begun.has("c"))

func test_enrage_and_restart() -> void:
	var s := _sim()
	var b := _boss(s)
	var H := s.horde
	b["fight_t"] = Bosses.ENRAGE[0] - 0.05
	b["rage_t"] = b["fight_t"]
	var dodging := 0
	var bar := ""
	for k in 60 * 9:
		var inp := {}
		if s.hero.dodge_cooldown <= 0.0:
			inp = {"dodge": true, "mx": 1.0, "my": 0.0}
			dodging += 1
		s.step(inp)
		if b["state"] == "enrage" and bar == "":
			bar = b["cast"]
		if s.life_lost:
			break
	T.check("boss: its Vernichtungsangriff shows its name", bar == "Testende", bar)
	T.check("boss: nothing turns the Vernichtungsangriff aside, it ends the attempt", s.life_lost and s.lives == 2, "lives %d" % s.lives)
	var i := H.index_of(b["hid"])
	H.hp[i] = H.max_hp[i] * 0.4
	s.step({"confirm": true})
	T.check("boss: a lost life starts the attempt over", T.near(H.hp[i], H.max_hp[i]) and b["phase"] == 1 and b["state"] == "intro" and not b["enraged"] and T.near(b["fight_t"], 0.0))

## What stands in her way and what she was shown to remember ends with the attempt and with the boss.
func test_nothing_stays() -> void:
	for how in ["restart", "death"]:
		var s := _sim()
		var b := _boss(s)
		T.run(s, 60)
		var at := Vector2(s.hero.x, s.hero.y - Hazards.FEET)
		BossWalls.raise(b, BossWalls.round_about(at, 90.0), float(b["clock"]), 0.0, float(b["clock"]) + 30.0)
		BossDef.show(b, 0.0, 5.0, {"x": s.hero.x, "y": s.hero.y, "r": 60.0})
		s.step({})
		T.check("boss: a wall and a shown place are there before the %s" % how, b["walls"].size() == 1 and b["shown"].size() == 1)
		if how == "restart":
			s.bosses.restart(s)
		else:
			s.horde.hp[s.horde.index_of(b["hid"])] = 0.0
		s.step({})
		T.check("boss: no wall and no shown place stays after the %s" % how, b["walls"].is_empty() and b["shown"].is_empty())

func test_death() -> void:
	var s := _sim()
	var b := _boss(s)
	var H := s.horde
	var i := H.index_of(b["hid"])
	T.run(s, 100)
	H.hp[i] = 0.0
	s.step({})
	var chest := 0
	var orb := 0
	for e in T.events(s, "pickup_drop"):
		chest += 1 if e["kind"] == "chest" else 0
		orb += 1 if e["kind"] == "orb" else 0
	T.check("boss: its death leaves a chest and one orb", chest == 1 and orb == 1, "chest %d orb %d" % [chest, orb])
	T.check("boss: its blocks end with it", s.hazards.count_of(b["hid"]) == 0)
	T.run(s, int(1.5 * 60.0) + 2)
	T.check("boss: after its death it leaves the field and the horde comes back", s.bosses.list.is_empty() and H.index_of(b["hid"]) < 0 and not s.population.hold
		and T.near(H.max_r, Horde.CONTACT_R))

func test_cage_and_lift() -> void:
	var s := _sim()
	var b := _boss(s)
	s.bosses._arena_start(s, b, {"r": 200.0, "dur": 10.0})
	T.run(s, 70)
	var A: Dictionary = b["cage"]
	s.hero.x = A["x"] + 600.0
	s.step({})
	var d := U.pdist(A["x"], A["y"], s.hero.x, s.hero.y)
	T.check("boss: the wall of a cauldron holds her in", d <= Bosses.cage_radius(b) - 9.0, "%f" % d)
	T.check("boss: touching the wall burns", s.hero.hp < 104.0 - 104.0 * Bosses.WALL_SHARE + 0.5)
	var H := s.horde
	var i := H.index_of(b["hid"])
	b["air"] = true
	b["hp_lock"] = H.hp[i]
	H.damage(s, i, 5000.0, 0, 0.0)
	s.step({})
	T.check("boss: high above the field it takes no damage", T.near(H.hp[i], b["hp_lock"]))

func test_schedule() -> void:
	var s: Sim = T.quiet()
	s.bosses.on = true
	T.check("boss: the behemoth holds minute 10, the queen minute 20 and the hydra minute 30, the minibosses minute 5, 15 and 25",
		s.bosses.covers_slot(0) and s.bosses.covers_slot(2) and s.bosses.covers_slot(4) and s.bosses.covers_slot(1) and s.bosses.covers_slot(3) and s.bosses.covers_slot(5) and s.bosses.final_pending())
	s.bosses.test = {"id": "test", "stage": 3}
	T.check("boss: the test mode holds the schedule", not s.bosses.covers_slot(1))

## The boss test (boss_test_preset, boss_test_apply_build, boss_test_tick F1, F3..F7): her build of the minute and the
## keys that steer the fight.
func test_bosstest() -> void:
	var p10 := Bosses.test_preset(10.0)
	var p30 := Bosses.test_preset(30.0)
	var p7 := Bosses.test_preset(7.5)
	T.check("bosstest: the test heroine of minute 10, 30 and 7.5 (level and steps of abilities)", p10["level"] == 17 and p10["steps"] == 20
		and p30["level"] == 52 and p30["steps"] == 56 and p7["level"] == 13 and p7["steps"] == 15, "%s %s %s" % [p10, p30, p7])
	var s: Sim = T.quiet()
	s.abilities.enabled = true
	var b: Dictionary = s.bosses.start_test(s, "dragon", 1)
	s.bosses.test_equip(s)
	var A := s.abilities
	T.check("bosstest: the dragon of stage 1 is fought as in minute 10: level 17, the 20 steps in turn over the six",
		T.near(s.bosses.test_minute(), 10.0) and s.progress.level == 17 and A.rank_of(101) == 4 and A.rank_of(103) == 4 and A.rank_of(118) == 3
		and A.rank_of(301) == 3 and A.rank_of(302) == 3 and A.rank_of(305) == 3 and T.near(s.hero.hp, s.hero.max_hp),
		"%d %d %d %d" % [s.progress.level, A.rank_of(101), A.rank_of(118), A.rank_of(305)])
	var def: BossDef = b["def"]
	var H := s.horde
	var i := H.index_of(b["hid"])
	var said := s.bosses.test_key(s, "phase")
	T.check("bosstest: F3 brings its life to its next phase", said == "Phase 2" and def.phase_of(H.hp[i] / H.max_hp[i]) == 2, said)
	s.bosses.test_key(s, "quarter")
	T.check("bosstest: F4 leaves it a quarter of its life", T.near(H.hp[i], H.max_hp[i] * 0.25, 0.5))
	var keys: Array = []
	for k in 4:
		s.bosses.test_key(s, "next")
		keys.append(s.bosses.test.get("ability", ""))
	T.check("bosstest: F6 goes through its three abilities of stage 1, then back to its script", keys == [def.abilities[0][0],
		def.abilities[1][0], def.abilities[2][0], ""], str(keys))
	s.bosses.test_key(s, "next")
	H.hp[i] = H.max_hp[i]                      # full again: no change of phase comes first
	b["state"] = "recovery"
	b["timer"] = 5.0
	said = s.bosses.test_key(s, "attack")
	T.check("bosstest: F5 brings the chosen ability at once when it rests", b["timer"] == 0.0 and said == "Attacke: " + def.abilities[0][1], said)
	s.step({})
	T.check("bosstest: ... and it begins it", b["state"] == "windup" and b["cast_key"] == def.abilities[0][0], "%s %s" % [b["state"], b["cast_key"]])
	T.check("bosstest: the line of the test names boss, minute and ability", s.bosses.test_line().begins_with("BOSSTEST | ")
		and s.bosses.test_line().contains("Min 10") and s.bosses.test_line().contains(def.abilities[0][1]), s.bosses.test_line())
	T.check("bosstest: a main boss has no catch-up of its own", s.bosses.test_key(s, "catch") == "")
	s.test_invulnerable = true
	var hp := s.hero.hp
	var hit := s.hero.receive(s, 50.0, 0.0, s.hero.x, s.hero.y - 40.0)
	T.check("bosstest: F1 keeps every hit off her", not hit and T.near(s.hero.hp, hp))
	var m: Sim = T.quiet()
	var w: Dictionary = m.bosses.start_test(m, "warden", 1)
	w["x"] = m.hero.x
	w["y"] = m.hero.y - 300.0
	var near := m.bosses.test_key(m, "catch")
	w["y"] = m.hero.y - 1000.0
	var far := m.bosses.test_key(m, "catch")
	T.check("bosstest: F7 lets a miniboss far behind catch up at once (near it does nothing)", near == "" and far == "Aufholen"
		and T.near(w["mini"]["far_t"], MINI_FAR_DELAY) and T.near(w["mini"]["far_cool"], 0.0))

const MINI_FAR_DELAY := 6.0
