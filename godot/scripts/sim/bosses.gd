class_name Bosses
extends RefCounted
## Bosses and minibosses of a run (K79, Boss-Design E5; boss_schedule_step, boss_v2_scaling, boss_v2_init,
## boss_encounter_flow, boss_v2_die and the written fights dult_* of the GameMaker version). Minibosses come in minute 5,
## 15 and 25, main bosses in minute 10, 20 and 30. Every boss follows the same written script on every attempt; a later
## encounter has more of it (abilities 1-3, 1-6, 1-9). The name of the coming mechanic runs as a bar over the boss.
## When the fight clock of a main boss runs out, its Vernichtungsangriff ends the attempt. With a main boss the horde
## goes and comes back after it; with a miniboss it stays. A lost life starts the attempt over.
## A boss is an entry of the horde with Horde.F_BOSS (its body takes the abilities like any enemy); its own code moves
## it, and its clock (Hazards.advance) drives every block of its attacks.

const SLOTS: Array[float] = [300.0, 600.0, 900.0, 1200.0, 1500.0, 1800.0]
const MINI_ORDER: Array[String] = ["sentinel", "warden", "thornkeeper"]   # Waldwaechter, Runenwaechter, Dornenhueter
const HP_FACTOR := 2.94                                                   # BOSS_HP_FACTOR
const HP_TIERS: Array[float] = [1.35, 1.9, 3.6, 6.5, 10.0, 14.5]          # boss_v2_scaling
## A fight lasts 2 to 3 minutes (user 22.12.2026): measured factor on the life of each boss by its stage (godot/tests/
## bench.gd mode=boss), and the life of a level grows only with this power of the level's factor (her strength grows
## far less from level to level than the horde's life does).
const LEVEL_LIFE := 0.35
const LIFE_K := {
	"ash": [0.354, 0.145, 0.072],
	"behemoth": [0.44, 0.171, 0.084],
	"dragon": [0.32, 0.147, 0.059],
	"glass": [0.449, 0.153, 0.069],
	"grave": [0.428, 0.133, 0.066],
	"hydra": [0.904, 0.324, 0.186],
	"masks": [0.482, 0.124, 0.05],
	"sentinel": [0.37, 0.37, 0.37],
	"silk": [0.666, 0.165, 0.068],
	"thornkeeper": [0.12, 0.12, 0.12],
	"twins": [0.377, 0.173, 0.095],
	"warden": [0.417, 0.417, 0.417]}
## Fight clock of a main boss per encounter (minute 10, 20, 30) until its Vernichtungsangriff: first values of K79,
## to be checked with the bot measurements.
const ENRAGE: Array[float] = [300.0, 330.0, 360.0]
const ENRAGE_CAST := 6.0          # the name bar of the Vernichtungsangriff runs this long, then it strikes
const WALL_SHARE := 0.08          # DULT_WALL_SHARE: a touch of a cauldron wall
const WALL_LETHAL := 0.34
const WALL_TICK := 0.6
const SPAWN_DIST := 300.0
const DEFS := {
	"dragon": "res://scripts/sim/bosses/boss_dragon.gd",
	"hydra": "res://scripts/sim/bosses/boss_hydra.gd",
	"behemoth": "res://scripts/sim/bosses/boss_behemoth.gd",
	"twins": "res://scripts/sim/bosses/boss_twins.gd",
	"silk": "res://scripts/sim/bosses/boss_silk.gd",
	"glass": "res://scripts/sim/bosses/boss_glass.gd",
	"grave": "res://scripts/sim/bosses/boss_grave.gd",
	"ash": "res://scripts/sim/bosses/boss_ash.gd",
	"masks": "res://scripts/sim/bosses/boss_masks.gd",
	"sentinel": "res://scripts/sim/bosses/boss_sentinel.gd",
	"warden": "res://scripts/sim/bosses/boss_warden.gd",
	"thornkeeper": "res://scripts/sim/bosses/boss_thornkeeper.gd",
}

var list: Array = []              # the running fights
var main_order: Array[String] = ["behemoth", "silk", "hydra"]   # the main bosses of minute 10, 20, 30 of the level (Campaign, boss_order)
var on := true                    # the schedule spawns bosses (off in most tests)
var next_slot := 0
var final_down := false           # the boss of minute 30 is beaten
var fights := 0                   # boss fights begun in the run: the two boss themes take turns (boss_music_n, Music)
var test := {}                    # boss test mode: {"id", "stage" 1..3, "ability" key or ""}
var difficulty := 1.0             # boss test: life and damage of the boss times this (Leicht 0.8, Normal 1, Hart 1.25)
var banner: Array = []            # names of phases and mechanics shown big: {text, phase, t}
# the boss place (dwp_step of the 3D levels): the miniboss of minute 25 waits in the hall, the final boss wakes there
var hall := {"mini": false, "mini_t": -1.0, "boss_t": -1.0}

# ---------------------------------------------------------------- schedule

func step(sim) -> void:
	if on and test.is_empty():
		while not sim.mev.arena_up() and next_slot < SLOTS.size() and sim.time >= SLOTS[next_slot]:
			var slot := next_slot
			next_slot += 1
			var key: String = main_order[slot / 2] if slot % 2 == 1 else MINI_ORDER[slot / 2]
			if DEFS.has(key) and not hall_owns(sim, slot):
				spawn(sim, load(DEFS[key]).new(), slot)
		_hall_step(sim)
	for k in range(list.size() - 1, -1, -1):
		_flow(sim, list[k])
	for k in range(banner.size() - 1, -1, -1):
		banner[k]["t"] += U.DT
		if banner[k]["t"] > 3.0:
			banner.remove_at(k)

## A main boss (or the boss of minute 30) is still to be fought: the run is not won at 30:00 until it is down.
func final_pending() -> bool:
	return covers_slot(5) and not final_down

# ---------------------------------------------------------------- the boss place

const STIR := 2.5                 # from entering the hall to its boss (dwp_step mini_timer, boss_timer)

## A run that starts later (time=, run_test_start): the slots before its start count as fought.
func start_at(seconds: float) -> void:
	next_slot = 0
	while next_slot < SLOTS.size() and SLOTS[next_slot] < seconds:
		next_slot += 1

## The last two slots belong to the boss place where the level has a hall (dwp_owns_slot): the miniboss of minute 25
## waits there, the final boss awakens there from minute 30 on.
func hall_owns(sim, slot: int) -> bool:
	return slot >= 4 and sim.map.hall.has_area() and covers_slot(slot)

func _in_hall(sim) -> bool:
	return sim.map.hall.has_point(Vector2(sim.hero.x, sim.hero.y))

## dwp_step "arena": once the level closes (Course), the miniboss appears shortly after she has entered the hall, the
## final boss from minute 30 once it is down and she is in the hall (leaving it stops that waking). Each says so when
## its waking begins; the words are those of the world (Course.text).
func _hall_step(sim) -> void:
	if not on or not test.is_empty() or not sim.course.active():
		return
	var inside := _in_hall(sim)
	if next_slot > 4 and hall_owns(sim, 4) and not hall["mini"]:
		if list.is_empty() and inside:
			if hall["mini_t"] < 0.0:
				hall["mini_t"] = STIR
				_hall_say(sim, "stir")
			hall["mini_t"] -= U.DT
			if hall["mini_t"] <= 0.0:
				hall["mini_t"] = -1.0
				_hall_mini(sim)
	var mini_done: bool = hall["mini"] or not hall_owns(sim, 4)
	if next_slot > 5 and hall_owns(sim, 5) and mini_done and not final_down and not final_up():
		if list.is_empty() and inside:
			if hall["boss_t"] < 0.0:
				hall["boss_t"] = STIR
				sim.emit({"t": "hall_stir", "x": sim.map.boss.x, "y": sim.map.boss.y})
				_hall_say(sim, "seal")
			hall["boss_t"] -= U.DT
			if hall["boss_t"] <= 0.0:
				hall["boss_t"] = -1.0
				_hall_boss(sim)
		elif hall["boss_t"] >= 0.0 and not inside:
			hall["boss_t"] = -1.0

## The boss of minute 30 fights.
func final_up() -> bool:
	for b in list:
		if b["slot"] == 5:
			return true
	return false

func _hall_say(sim, key: String) -> void:
	sim.emit({"t": "hall_text", "key": key, "text": sim.course.text(key)})

## dwp_spawn_mini: across the middle of the hall from her, never in a pillar (else its own place of the plan).
func _hall_mini(sim) -> void:
	hall["mini"] = true
	var R: Rect2 = sim.map.hall
	var c := R.get_center()
	var hero: Hero = sim.hero
	var a := U.pdir(hero.x, hero.y, c.x, c.y)
	var p := Vector2(clampf(c.x + U.ldx(220.0, a), R.position.x + 160.0, R.end.x - 160.0),
		clampf(c.y + U.ldy(150.0, a) + 40.0, R.position.y + 200.0, R.end.y - 60.0))
	if not Form.open(sim, p.x, p.y, 70.0):
		p = sim.map.miniboss
	var b := spawn(sim, load(DEFS[MINI_ORDER[2]]).new(), 4, p)
	b["hall"] = true
	_hall_say(sim, "guard")

## dwp_spawn_boss: a boss with a place of its own (the hydra's pool) wakes there, any other across the middle from her.
func _hall_boss(sim) -> void:
	var def: BossDef = load(DEFS[main_order[2]]).new()
	var p := def.home(sim)
	if p == Vector2.INF:
		var R: Rect2 = sim.map.hall
		var c := R.get_center()
		var a := U.pdir(sim.hero.x, sim.hero.y, c.x, c.y)
		p = Vector2(clampf(c.x + U.ldx(260.0, a), R.position.x + 220.0, R.end.x - 220.0),
			clampf(c.y + U.ldy(170.0, a) + 60.0, R.position.y + 300.0, R.end.y - 60.0))
		if not Form.open(sim, p.x, p.y, 90.0):
			p = sim.map.boss
	var b := spawn(sim, def, 5, p)
	b["hall"] = def.home(sim) == Vector2.INF
	_hall_say(sim, "boss")

## The fight stays in the boss place (dwp_step: a plain clamp; the boss logic is untouched).
func _hall_keep(sim, b: Dictionary, def: BossDef) -> void:
	var R: Rect2 = sim.map.hall
	var m := 50.0 if not def.main else def.radius * 0.6
	b["x"] = clampf(b["x"], R.position.x + m, R.end.x - m)
	b["y"] = clampf(b["y"], R.position.y + (60.0 if not def.main else m), R.end.y - 10.0)

## A boss of the schedule exists for this slot (until all are built the interim orbs stand in for the rest).
func covers_slot(slot: int) -> bool:
	if not on or not test.is_empty() or slot < 0 or slot > 5:
		return false
	return DEFS.has(main_order[slot / 2] if slot % 2 == 1 else MINI_ORDER[slot / 2])

## The boss of this slot has fallen and its body is gone (the packages of her hits wait for it, Packs). A run that starts
## later counts those before its start as beaten (start_at). Without a schedule (tests, films, the boss test): its minute
## is over.
func beaten(sim, slot: int) -> bool:
	for b in list:
		if int(b["slot"]) == slot and not b.get("arena", false):
			return false
	return next_slot > slot if covers_slot(slot) else sim.time > SLOTS[slot]

## Abilities of an encounter: 3, 6, 9 for the slots of minute 10, 20, 30 (boss_v2_schedule_count).
static func unlocked_for(slot: int) -> int:
	return 9 if slot >= 5 else (6 if slot >= 3 else 3)

## boss_v2_scaling: life by tier of five minutes, damage by minute, a little faster from tier to tier; times the
## factors of the level (hp_mult, damage_mult).
static func scaling(seconds: float, level_hp: float, level_dmg: float) -> Dictionary:
	var minute := maxf(5.0, seconds / 60.0)
	var tier := clampi(int(floorf(minute / 5.0)) - 1, 0, 5)
	return {"minute": minute, "tier": tier, "hp": HP_TIERS[tier] * (level_hp if AbilityData.bare else pow(level_hp, LEVEL_LIFE)), "damage": (1.0 + minute * 0.06) * level_dmg,
		"speed": 1.0 + tier * 0.07, "projectiles": mini(3, int(floorf((minute - 5.0) / 10.0))), "projectile_speed": 1.0 + tier * 0.08}

## A boss enters: an entry of the horde with its own body; with a main boss the horde goes. seconds: the second of the
## run its strength is that of (the test room: its minute), else that of its slot or, without one, of now.
func spawn(sim, def: BossDef, slot: int, at: Vector2 = Vector2.INF, seconds: float = -1.0) -> Dictionary:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var p := at if at != Vector2.INF else def.home(sim)
	if p == Vector2.INF:
		p = Vector2(hero.x, hero.y - SPAWN_DIST)
		for k in 8:
			var a := 90.0 + k * 45.0
			var q := Vector2(hero.x + U.ldx(SPAWN_DIST, a), hero.y + U.ldy(SPAWN_DIST, a))
			if Form.open(sim, q.x, q.y, def.radius):
				p = q
				break
	var sc := scaling(seconds if seconds >= 0.0 else (sim.time if slot < 0 else SLOTS[clampi(slot, 0, 5)]), sim.level_hp, sim.level_dmg)
	sc["hp"] *= difficulty            # boss_v2_scaling: the difficulty of the boss test
	sc["damage"] *= difficulty * def.force
	var i := H._add()
	H.flags[i] = Horde.F_BOSS
	H.x[i] = p.x
	H.y[i] = p.y
	H.body_r[i] = def.radius
	H.max_r = maxf(H.max_r, def.radius)
	var at_stage := clampi(int(test.get("stage", 0)), 1, 3) if not test.is_empty() else (slot / 2 + 1 if def.main else 1)
	H.max_hp[i] = HP_FACTOR * def.life(sim, sc) * life_factor(def.id, at_stage - 1 if def.main else 0)
	H.hp[i] = H.max_hp[i]
	H.hp_trail[i] = H.hp[i]
	H.dmg[i] = 0.0
	H.speed[i] = 0.0
	H.scale[i] = 1.0
	var stage := at_stage
	var called: String = sim.story.boss_name(sim, def)          # "" for the one without a name
	var b := {"def": def, "hid": H.ids[i], "key": def.id, "name": called, "main": def.main, "slot": slot, "x": p.x, "y": p.y,
		"scaling": sc, "unlocked": [3, 6, 9][stage - 1], "stage": stage, "state": "intro", "timer": def.intro, "state_age": 0.0,
		"attack_age": 0.0, "warning": 1.0, "active": 0.0, "phase": 1, "cycle": 0, "fight_t": 0.0, "clock": 0.0, "cast": "",
		"cast_key": "", "cast_t": 0.0, "cast_len": 0.0, "dying": false, "death_t": 0.0, "idx": 0, "cut": -1.0, "form": -1, "air": false,
		"hp_lock": 0.0, "enraged": false, "enrage_t": -1.0, "cage": null, "lift": 0.0, "facing": 1.0, "aim": 0.0, "pose": "idle",
		"walk": false, "cfg": {}, "parts": [], "rage_t": 0.0, "walls": [], "was": Vector2(hero.x, hero.y - Hazards.FEET), "shown": []}
	list.append(b)
	fights += 1
	if def.main:
		_clear_horde(sim)
		sim.population.hold = true
	def.setup(sim, b)
	sim.emit({"t": "boss_spawn", "key": def.id, "name": called, "x": p.x, "y": p.y, "main": def.main, "hid": b["hid"]})
	_say(b, called, true)
	return b

## The boss test mode (boss_dev_start): one boss as in its encounter of the given stage (1-3: minute 10, 20, 30 of a
## main boss; a miniboss in the minute of its own encounter), playing its script, or one ability again and again.
func start_test(sim, key: String, stage: int, ability: String = "") -> Dictionary:
	if not DEFS.has(key):
		return {}
	var def: BossDef = load(DEFS[key]).new()
	stage = clampi(stage, 1, 3)
	test = {"id": key, "stage": stage, "ability": ability if def.index_of(ability) > 0 else ""}
	return spawn(sim, def, stage * 2 - 1 if def.main else int(def.get("slot")))

# ---------------------------------------------------------------- the boss test (boss_test_tick, boss_test_preset)

## The template's test heroine (rule tests).
const TEST_PRESET_TEMPLATE := [[0, 1, 0], [5, 9, 10], [10, 17, 20], [15, 27, 28], [20, 37, 40], [25, 45, 50], [30, 52, 56]]
## The test heroine of a minute: [minute, level, steps of abilities]; between the anchors it is interpolated. Since
## 22.12.2026 as the bot's runs of the Godot version have them (the template's were far weaker, so a boss of the test
## room lived much longer than one in a run).
const TEST_PRESET := [[0, 1, 0], [5, 18, 22], [10, 36, 40], [15, 46, 48], [20, 56, 52], [25, 65, 54], [30, 72, 54]]
const TEST_BUILD: Array[int] = [101, 103, 118, 301, 302, 305]   # Feuerball, Kettenblitz, Sonnenurteil; Erneuerung, Splitterschild, Hirschgeist

static func test_preset(minute: float) -> Dictionary:
	var m := clampf(minute, 0.0, 30.0)
	var P: Array = TEST_PRESET_TEMPLATE if AbilityData.bare else TEST_PRESET
	for k in range(1, P.size()):
		var hi: Array = P[k]
		if m <= float(hi[0]):
			var lo: Array = P[k - 1]
			var f := (m - float(lo[0])) / (float(hi[0]) - float(lo[0]))
			return {"level": int(roundf(lerpf(lo[1], hi[1], f))), "steps": int(roundf(lerpf(lo[2], hi[2], f)))}
	var last: Array = P[-1]
	return {"level": last[1], "steps": last[2]}

## The measured factor on the life of a boss (LIFE_K), by stage index.
static func life_factor(id: String, k: int) -> float:
	return 1.0 if AbilityData.bare else float((LIFE_K.get(id, [1.0, 1.0, 1.0]) as Array)[k])

## The minute of the test fight: that of its slot (a main boss of stage 1..3 as in minute 10, 20, 30).
func test_minute() -> float:
	var b := lead()
	return SLOTS[clampi(int(b["slot"]), 0, 5)] / 60.0 if not b.is_empty() else 0.0

## boss_test_apply_build: her level of that minute (without one: of the test fight) and its steps over the balanced
## build, one rank at a time in turn; `random`: the steps as chest choices of the run, one card drawn each time (a
## random valid build, from the seed of the run).
func test_equip(sim, minute: float = -1.0, random: bool = false) -> void:
	var pre := test_preset(test_minute() if minute < 0.0 else minute)
	var P: Progress = sim.progress
	P.level = maxi(1, int(pre["level"]))
	P.xp = 0.0
	P.xp_needed = float(Progress.cost(P.level))
	sim.hero.apply_level(P.level)
	var n: int = pre["steps"]
	var A: Abilities = sim.abilities
	if random:
		for k in n:
			var cards: Array = []
			for o in A.offers(P.level, "chest"):
				if not o.has("type") and int(o["id"]) != Abilities.INFO:
					cards.append(o)
			if cards.is_empty() or not A.learn(sim, int(cards[A._random(cards.size())]["id"])):
				break
	else:
		for k in TEST_BUILD.size():
			@warning_ignore("integer_division")
			var rank := n / TEST_BUILD.size() + (1 if k < n % TEST_BUILD.size() else 0)
			if rank > 0:
				A.give(sim, TEST_BUILD[k], rank)
	sim.hero.hp = sim.hero.max_hp
	sim.take_events()

## A key of the test (boss_test_tick F3..F7): returns the line the HUD shows, empty when nothing happened.
## phase: on to its next phase by its life (after the last back to the first); quarter: a quarter of its life;
## attack: the chosen ability now; next: the next ability (after the last back to its script); catch: the catch-up
## of a miniboss left far behind, without its wait.
func test_key(sim, key: String) -> String:
	var b := lead()
	if b.is_empty():
		return ""
	var def: BossDef = b["def"]
	var H: Horde = sim.horde
	var i := H.index_of(b["hid"])
	match key:
		"phase":
			var want := int(b["phase"]) + 1
			var share := -1.0
			for k in range(100, 0, -1):
				if def.phase_of(k / 100.0) == want:
					share = k / 100.0
					break
			if share < 0.0:
				want = 1
				share = 1.0
			H.hp[i] = H.max_hp[i] * share
			H.hp_trail[i] = H.hp[i]
			return "Phase %d" % want
		"quarter":
			H.hp[i] = maxf(1.0, H.max_hp[i] * 0.25)
			H.hp_trail[i] = H.hp[i]
			return "Leben 25 %"
		"next":
			var n := mini(int(b["unlocked"]), def.abilities.size())
			var at := maxi(0, def.index_of(String(test.get("ability", ""))))   # 1-based index of the present one = 0-based of the next
			test["ability"] = def.abilities[at][0] if at < n else ""
			if test["ability"] == "":
				return "Ablauf"
			_test_now(b)
			return "Attacke %d: %s" % [at + 1, def.abilities[at][1]]
		"attack":
			if String(test.get("ability", "")) == "":
				return ""
			_test_now(b)
			return "Attacke: %s" % def.label(test["ability"])
		"catch":
			return "Aufholen" if def.test_catch(sim, b) else ""
	return ""

## The chosen ability comes at once when it rests (boss_v2_force_attack), else right after what it does now.
func _test_now(b: Dictionary) -> void:
	if b["state"] == "recovery":
		b["timer"] = 0.0

## What the test shows above the line of keys: boss, minute, ability or script.
func test_line() -> String:
	var b := lead()
	if test.is_empty() or b.is_empty():
		return ""
	var def: BossDef = b["def"]
	var ab := String(test.get("ability", ""))
	return "BOSSTEST | %s | Min %d | %s | Phase %d" % [b["name"], int(test_minute()), "Attacke %d: %s" % [def.index_of(ab), def.label(ab)] if ab != "" else "Ablauf", b["phase"]]

func _clear_horde(sim) -> void:
	var H: Horde = sim.horde
	for i in range(H.count - 1, -1, -1):
		if H.flags[i] & Horde.F_BOSS == 0:
			sim.emit({"t": "enemy_swept", "x": H.x[i], "y": H.y[i]})
			H.drop(i)

## The greatest share of her life a blow of this one takes (Hero.receive): a boss never all of it at once.
func most(hid: int) -> float:
	return Hero.BOSS_MOST if hid != 0 and not by_hid(hid).is_empty() else INF

func by_hid(hid: int) -> Dictionary:
	for b in list:
		if b["hid"] == hid:
			return b
	return {}

## The boss that leads the screen (its bar in the HUD): a main boss before a miniboss.
func lead() -> Dictionary:
	var best := {}
	for b in list:
		if not b["dying"] and (best.is_empty() or (b["main"] and not best["main"])):
			best = b
	return best

# ---------------------------------------------------------------- the flow of a fight

func state(b: Dictionary, s: String, t: float) -> void:
	b["state"] = s
	b["timer"] = t
	b["state_age"] = 0.0

## Starts the warning of an attack (the name bar runs over it).
func windup(b: Dictionary, key: String, warning: float, active: float, say: String = "") -> void:
	state(b, "windup", warning)
	b["warning"] = warning
	b["active"] = active
	b["attack_age"] = 0.0
	b["cast_key"] = key
	b["cast"] = say if say != "" else (b["def"] as BossDef).label(key)
	b["cast_t"] = 0.0
	b["cast_len"] = warning

func _flow(sim, b: Dictionary) -> void:
	var H: Horde = sim.horde
	var i := H.index_of(b["hid"])
	if i < 0:
		_gone(sim, b)
		return
	var dt := U.DT
	var def: BossDef = b["def"]
	b["cast_t"] += dt
	if b["dying"]:
		b["death_t"] += dt
		sim.hazards.advance(b["hid"], dt)
		def.dying(sim, b)
		if b["death_t"] >= def.death:
			H.drop(i)
			_gone(sim, b)
		return
	if b["air"]:
		H.hp[i] = maxf(H.hp[i], b["hp_lock"])             # out of reach high above the field
	if H.hp[i] <= 0.0:
		_die(sim, b, i)
		return
	sim.hazards.advance(b["hid"], dt)
	b["clock"] += dt
	b["state_age"] += dt
	b["fight_t"] += dt
	_cut_and_air(sim, b, dt)
	_enrage_step(sim, b)
	def.tick(sim, b)
	BossWalls.step(sim, b)
	if not b["shown"].is_empty() and float(b["clock"]) > float(b["shown"][-1]["at"]) + float(b["shown"][-1]["time"]) + 1.0:
		b["shown"].clear()
	if _catch_up(sim, b, def):
		_place(sim, b, i, def)
		_contact(sim, b, def)
		return
	if def.main and not AbilityData.bare and not b["air"] and not (String(b["state"]) in ["intro", "transition", "enrage"]):
		BossOnslaught.step(sim, b)
	b["timer"] = maxf(0.0, b["timer"] - dt)
	var st: String = b["state"]
	if st == "windup" or st == "active":
		b["attack_age"] += dt
	if st == "enrage":
		pass
	elif st == "windup":
		if b["attack_age"] >= b["warning"]:
			var over: float = maxf(0.0, b["attack_age"] - b["warning"])
			state(b, "active", maxf(0.0, b["active"] - over))
			b["state_age"] = over
			def.release(sim, b)
	elif b["timer"] <= 0.0:
		if st == "active":
			def.finish(sim, b)
			state(b, "recovery", def.rest(b))
		elif st == "intro" or st == "transition":
			state(b, "recovery", def.settle)
		else:
			var ph := def.phase_of(H.hp[i] / maxf(1.0, H.max_hp[i]))
			if ph != b["phase"] and not b["air"]:
				b["phase"] = ph
				b["idx"] = 0
				b["cycle"] = 0
				_arena_phase_end(b)
				state(b, "transition", def.transition)
				sim.emit({"t": "boss_phase", "hid": b["hid"], "phase": ph, "x": b["x"], "y": b["y"]})
			else:
				_next(sim, b)
	def.move(sim, b)
	if b.get("hall", false):
		_hall_keep(sim, b, def)
	_arena_step(sim, b)
	_place(sim, b, i, def)
	_contact(sim, b, def)

# ---------------------------------------------------------------- catching up (bc_catchup)

const DRAGON := preload("res://scripts/sim/bosses/boss_dragon.gd")
const BEHEMOTH := preload("res://scripts/sim/bosses/boss_behemoth.gd")
const TWINS := preload("res://scripts/sim/bosses/boss_twins.gd")
const CATCH_AFTER := 1.2          # bc_config: this long out of her reach, then an announced move between two attacks
const CATCH_COOLDOWN := 9.0
const CATCHERS := {"dragon": {"warning": 1.6, "r": 170.0, "push": 70.0, "sfx": "dragon_wing_1", "rest": 0.9},
	"behemoth": {"warning": 2.5, "r": 190.0, "push": 80.0, "sfx": "swamp_mud_1", "rest": 0.8},
	"twins": {"warning": 1.55, "r": 85.0, "sfx": "boss_cast", "rest": 0.7}}

## The dragon, the swamp behemoth and the twins come to her when she keeps away (bc_catchup_step): the place is fixed
## and announced as it begins and never follows her afterwards. True while such a move owns the boss.
func _catch_up(sim, b: Dictionary, def: BossDef) -> bool:
	if not CATCHERS.has(def.id):
		return false
	var c: Dictionary = b.get("catch", {})
	b["catch_cd"] = maxf(0.0, float(b.get("catch_cd", CATCH_COOLDOWN * 0.5)) - U.DT)
	if not c.is_empty():
		_catch_run(sim, b, def, c)
		return true
	var pressure: float = b.get("pressure", 0.0)
	b["far_time"] = float(b.get("far_time", 0.0)) + U.DT if pressure > 0.0 else maxf(0.0, float(b.get("far_time", 0.0)) - U.DT * 2.0)
	if b["state"] != "recovery" or b["cage"] != null or b["air"] or float(b["far_time"]) < CATCH_AFTER or float(b["catch_cd"]) > 0.0:
		return false
	_catch_start(sim, b, def)
	return true

func _catch_start(sim, b: Dictionary, def: BossDef) -> void:
	var hero: Hero = sim.hero
	var R: Dictionary = CATCHERS[def.id]
	var P: Rect2 = sim.map.play
	var top := 230.0 if def.id == "twins" else 340.0
	var goal := Vector2(clampf(hero.x, P.position.x + 150.0, P.end.x - 150.0), clampf(hero.y, P.position.y + top, P.end.y - 30.0))
	goal = sim.map.resolve(goal.x, goal.y, 40.0)
	var c := {"age": 0.0, "from": Vector2(b["x"], b["y"]), "to": goal, "warning": R["warning"], "stage": 0}
	b["catch"] = c
	b["far_time"] = 0.0
	b["catch_cd"] = CATCH_COOLDOWN
	state(b, "recovery", float(R["warning"]) + 1.0)
	var owner: int = b["hid"]
	var Z: Hazards = sim.hazards
	var at := goal - Vector2(0, Hazards.FEET)
	var nm: String = b["name"]
	if def.id == "dragon":
		Z.circle(owner, "dragon_dive", at.x, at.y, R["r"], R["warning"], 0.35, BossDef.dmg(b, DRAGON.config("slam", b["phase"])["damage"]), nm, {"push": R["push"]})
	elif def.id == "behemoth":
		Z.circle(owner, "swamp_emerge", at.x, at.y, R["r"], R["warning"], 0.4, BossDef.dmg(b, BEHEMOTH.PROFILE["stomp"][2]), nm, {"push": R["push"]})
	else:
		# the two dissolve into a fire and an ice vortex and form again at her two sides, never on her
		var a := U.pdir(hero.x, hero.y, b["x"], b["y"]) + 90.0
		var side := Vector2(U.ldx(220.0, a), U.ldy(150.0, a))
		for k in 2:
			var q := hero.x + side.x * (1.0 if k == 0 else -1.0)
			var r := hero.y + side.y * (1.0 if k == 0 else -1.0)
			var spot := Vector2(clampf(q, P.position.x + 90.0, P.end.x - 90.0), clampf(r, P.position.y + 240.0, P.end.y - 40.0))
			c["f%d" % k] = sim.map.resolve(spot.x, spot.y, 40.0)
			var v: Vector2 = c["f%d" % k] - Vector2(0, Hazards.FEET)
			Z.circle(owner, "twins_fire_vortex" if k == 0 else "twins_ice_vortex", v.x, v.y, R["r"], R["warning"], 0.3,
				BossDef.dmg(b, TWINS.PROFILE["frost"][2]) * 0.6, nm)
	sim.emit({"t": "boss_catch", "x": b["x"], "y": b["y"], "tx": goal.x, "ty": goal.y, "sfx": R["sfx"]})

func _catch_run(sim, b: Dictionary, def: BossDef, c: Dictionary) -> void:
	c["age"] += U.DT
	var age: float = c["age"]
	var warning: float = c["warning"]
	var p := clampf(age / warning, 0.0, 1.0)
	var to: Vector2 = c["to"]
	var done := false
	b["walk"] = false
	if def.id == "dragon":
		# a visible flight: it lifts off, glides to the announced place and comes down as the countdown ends
		var at: Vector2 = (c["from"] as Vector2).lerp(to, p * p * (3.0 - 2.0 * p))
		b["x"] = at.x
		b["y"] = at.y
		b["lift"] = sin(PI * p) * 230.0
		DRAGON.look(b, U.pdir(c["from"].x, c["from"].y, to.x, to.y))
		if p >= 1.0 and c["stage"] == 0:
			c["stage"] = 1
			b["lift"] = 0.0
			sim.emit({"t": "boss_catch", "x": to.x, "y": to.y, "tx": to.x, "ty": to.y, "sfx": "dragon_roar_1", "land": true})
		done = age >= warning + 0.45
	elif def.id == "behemoth":
		# it sinks into the swamp, travels unseen and breaks out at the announced place
		if age < 0.8:
			b["fade"] = age / 0.8
		elif c["stage"] == 0:
			c["stage"] = 1
			b["x"] = to.x
			b["y"] = to.y
			b["fade"] = 1.0
		if p >= 1.0:
			if c["stage"] < 2:
				c["stage"] = 2
				sim.emit({"t": "boss_catch", "x": to.x, "y": to.y, "tx": to.x, "ty": to.y, "sfx": "swamp_roar_1", "land": true})
			b["fade"] = 1.0 - clampf((age - warning) / 0.5, 0.0, 1.0)
		done = age >= warning + 0.55
	else:
		if age < 0.45:
			b["fade"] = age / 0.45
		elif c["stage"] == 0:
			c["stage"] = 1
			var f: Vector2 = c["f0"]
			b["x"] = f.x
			b["y"] = f.y
			b["ice"] = c["f1"]
			b["center"] = to - Vector2(0, Hazards.FEET)
			b["formation"] = "split"
			b["parts"] = [[f.x, f.y, def.radius], [c["f1"].x, c["f1"].y, def.radius]]
			b["fade"] = 1.0
		if p >= 1.0:
			c["stage"] = 2
			b["fade"] = 1.0 - clampf((age - warning) / 0.35, 0.0, 1.0)
		done = age >= warning + 0.4
	if done:
		b["catch"] = {}
		b["fade"] = 0.0
		b["lift"] = 0.0
		state(b, "recovery", CATCHERS[def.id]["rest"])

## Where the abilities meet it: its body, or of a boss with parts (the hydra's heads and necks, combat_body_distance)
## the part nearest to the heroine, since every test of a hit measures one circle.
func _place(sim, b: Dictionary, i: int, def: BossDef) -> void:
	var H: Horde = sim.horde
	var P: Array = b["parts"]
	var best := [float(b["x"]), float(b["y"]), def.radius]
	if not P.is_empty():
		var hero: Hero = sim.hero
		var bd := INF
		for p in P:
			var d := U.pdist(p[0], p[1], hero.x, hero.y) - float(p[2])
			if d < bd:
				bd = d
				best = p
	H.x[i] = best[0]
	H.y[i] = best[1]
	H.body_r[i] = best[2]

## A hit on the boss with this entry of the horde counts for nothing now (BossDef.shield).
func shielded(sim, hid: int) -> bool:
	var b := by_hid(hid)
	return not b.is_empty() and not b["dying"] and (b["def"] as BossDef).shield(sim, b)

## A touch of its body (player_contact for ObjectBossMonster): not capped like the horde, no least share.
func _contact(sim, b: Dictionary, def: BossDef) -> void:
	if def.contact <= 0.0 or b["air"]:
		return
	var hero: Hero = sim.hero
	if U.pdist(b["x"], b["y"], hero.x, hero.y) > (Hero.BODY_R + def.radius) * 0.9 + 4.0:
		return
	if hero.protected() or sim.time < float(b.get("contact_next", 0.0)):
		return
	if hero.receive(sim, def.contact * sim.dmg_mult, 0.0, b["x"], b["y"], "Boss im Nahkampf", false, Hero.BOSS_MOST):
		b["contact_next"] = sim.time + Hero.CONTACT_INTERVAL

## The next step of the written script (dult_next).
func _next(sim, b: Dictionary) -> void:
	var def: BossDef = b["def"]
	if def.waits(sim, b):
		state(b, "recovery", 0.3)
		return
	var force: String = test.get("ability", "")
	var one: String = test.get("step", "")                     # one step of its script again and again: "strike:gust"
	if one != "" and def.step_extra(sim, b, {"a": one.get_slice(":", 0), "k": one.get_slice(":", 1)}):
		return
	if force != "":
		def.begin(sim, b, force, -1)
		if b["state"] == "windup":
			return
	if not b["air"] and def.interject(sim, b):
		return
	var T := def.timeline(b, b["phase"])
	var steps: Array = T["steps"]
	if steps.is_empty():
		state(b, "recovery", 1.0)
		return
	for guard in 16:
		if b["idx"] >= steps.size():
			b["idx"] = int(T["loop"])
		var s: Dictionary = steps[b["idx"]]
		b["idx"] += 1
		match String(s["a"]):
			"say":
				_say(b, s["text"], s.get("phase", false))
			"arena":
				if b["unlocked"] >= 6:                         # cauldrons from six abilities on
					_arena_start(sim, b, s)
			"rest":
				state(b, "recovery", s["t"])
				return
			"lift":
				b["air"] = true
				b["hp_lock"] = sim.horde.hp[sim.horde.index_of(b["hid"])]
				if s.has("say"):
					_say(b, s["say"], true)
				sim.emit({"t": "boss_lift", "hid": b["hid"], "x": b["x"], "y": b["y"]})
			"land":
				b["air"] = false
				sim.emit({"t": "boss_land", "hid": b["hid"], "x": b["x"], "y": b["y"]})
			"attack":
				if def.index_of(s["k"]) > b["unlocked"]:
					continue                               # not yet in this encounter's script
				b["form"] = int(s.get("form", -1))
				b["cut"] = float(s.get("cut", -1.0))
				b["step"] = s                                  # its options (the hydra's geyser at the heroine)
				def.begin(sim, b, s["k"], b["form"])
				b["form"] = -1
				b["step"] = {}
				if b["state"] != "windup":
					b["cut"] = -1.0
					continue
				if s.has("say"):
					b["cast"] = s["say"]
					_say(b, s["say"], false)
				return
			_:
				if def.step_extra(sim, b, s):
					return
	state(b, "recovery", 0.5)

## A combined attack whose blocks run on by themselves is cut after a few seconds of its active time; the next step
## starts while they still burn. The lift of an intermission (dult_step).
func _cut_and_air(sim, b: Dictionary, dt: float) -> void:
	var def: BossDef = b["def"]
	if b["cut"] >= 0.0 and def.cut_in_windup and b["state"] == "windup" and b["attack_age"] >= b["cut"]:
		b["cut"] = -1.0
		state(b, "recovery", 0.05)                     # its attack runs on in its own schedule
	if b["cut"] >= 0.0 and b["state"] == "active" and b["state_age"] >= b["cut"]:
		b["cut"] = -1.0
		def.finish(sim, b)
		state(b, "recovery", 0.2)
	if b["state"] != "active" and b["state"] != "windup":
		b["cut"] = -1.0
	b["lift"] = lerpf(b["lift"], 150.0 if b["air"] else 0.0, clampf(dt * 2.5, 0.0, 1.0))

## The fight clock of a main boss: when it runs out, its Vernichtungsangriff (K79) takes the whole field.
func _enrage_step(sim, b: Dictionary) -> void:
	if not b["main"] or b["air"]:
		return
	var def: BossDef = b["def"]
	if not b["enraged"] and def.enrage_clock(sim, b):
		b["rage_t"] += U.DT
	var limit: float = def.enrage_at if def.enrage_at > 0.0 else ENRAGE[b["stage"] - 1]
	if not b["enraged"] and b["rage_t"] >= limit and def.enrage(sim, b):
		b["enraged"] = true                           # its own Vernichtungsangriff takes over
		return
	if not b["enraged"] and b["rage_t"] >= limit and (b["state"] == "recovery" or b["rage_t"] >= limit + 8.0):
		b["enraged"] = true
		b["cut"] = -1.0
		let_go(sim, b)
		state(b, "enrage", ENRAGE_CAST + 1.0)
		b["cast"] = (b["def"] as BossDef).enrage_name
		b["cast_key"] = "enrage"
		b["cast_t"] = 0.0
		b["cast_len"] = ENRAGE_CAST
		_say(b, b["cast"], true)
		var play: Rect2 = sim.map.play
		var c := play.get_center()
		sim.hazards.area(b["hid"], "enrage", c.x, c.y, play.size.x, play.size.y * 2.0 + 400.0, 0.0, ENRAGE_CAST, 0.5, sim.hero.max_hp * 10.0,
			b["cast"], {"floor": 1.0, "hit_once": true, "sure": true, "quiet": true})
		sim.emit({"t": "boss_enrage", "hid": b["hid"], "x": b["x"], "y": b["y"]})

func _say(b: Dictionary, text: String, phase: bool) -> void:
	banner.append({"text": text, "phase": phase, "t": 0.0, "hid": b["hid"]})

# ---------------------------------------------------------------- the cauldron (dult_arena_*)

func _arena_start(sim, b: Dictionary, s: Dictionary) -> void:
	var A = b["cage"]
	if A != null and A["keep"] and not A["closing"]:
		return                                         # the lasting cauldron of the last phase stays
	var hero: Hero = sim.hero
	var cx := lerpf(b["x"], hero.x, 0.55)
	var cy := lerpf(float(b["y"]) - 10.0, hero.y, 0.55)
	var r := maxf(float(s["r"]), maxf(U.pdist(cx, cy, hero.x, hero.y) + 90.0, U.pdist(cx, cy, b["x"], b["y"]) + 70.0))
	var to := r * float(s["to"]) / float(s["r"]) if s.has("to") else r
	b["cage"] = {"x": cx, "y": cy, "r0": r, "r1": to, "born": b["clock"], "dur": float(s["dur"]), "keep": s.get("keep", false), "closing": false,
		"close_at": 0.0, "tick": 0.0, "lethal": false}
	if s.has("say"):
		_say(b, s["say"], false)
	sim.emit({"t": "boss_cage", "hid": b["hid"], "x": cx, "y": cy, "r": r})

func _arena_phase_end(b: Dictionary) -> void:
	var A = b["cage"]
	if A != null and not A["keep"] and not A["closing"]:
		A["closing"] = true
		A["close_at"] = b["clock"]

static func cage_radius(b: Dictionary) -> float:
	var A: Dictionary = b["cage"]
	return lerpf(A["r0"], A["r1"], clampf((float(b["clock"]) - float(A["born"])) / maxf(0.01, A["dur"]), 0.0, 1.0))

## 0..1: how far the wall stands (rises in 0.9 s, falls in 0.8 s).
static func cage_rise(b: Dictionary) -> float:
	var A: Dictionary = b["cage"]
	var a := clampf((float(b["clock"]) - float(A["born"])) / 0.9, 0.0, 1.0)
	if A["closing"]:
		a *= clampf(1.0 - (float(b["clock"]) - float(A["close_at"])) / 0.8, 0.0, 1.0)
	return a

func _arena_step(sim, b: Dictionary) -> void:
	var A = b["cage"]
	if A == null:
		return
	if not A["closing"] and float(b["clock"]) - float(A["born"]) >= A["dur"] and not A["lethal"]:
		A["closing"] = true
		A["close_at"] = b["clock"]
	if A["closing"] and float(b["clock"]) - float(A["close_at"]) >= 0.8:
		b["cage"] = null
		return
	A["tick"] = maxf(0.0, float(A["tick"]) - U.DT)
	if A["closing"] or cage_rise(b) < 1.0:
		return
	var hero: Hero = sim.hero
	var r := cage_radius(b)
	var d := U.pdist(A["x"], A["y"], hero.x, hero.y)
	var lim := maxf(0.0, r - 10.0)
	if d > lim:                                       # the wall holds her in; touching it burns
		var f := lim / d if d > 0.0 else 0.0
		hero.x = A["x"] + (hero.x - A["x"]) * f
		hero.y = A["y"] + (hero.y - A["y"]) * f
		if A["tick"] <= 0.0:
			A["tick"] = WALL_TICK
			hero.receive(sim, maxf(4.0, hero.max_hp * (WALL_LETHAL if A["lethal"] else WALL_SHARE)), 0.0, A["x"], A["y"], "Kesselwand", false, Hero.BOSS_MOST)
	var db := U.pdist(A["x"], A["y"], b["x"], b["y"])
	var bl := maxf(0.0, r - 90.0)
	if db > bl and db > 0.0:                          # the boss stays inside too
		b["x"] = A["x"] + (float(b["x"]) - A["x"]) * bl / db
		b["y"] = A["y"] + (float(b["y"]) - A["y"]) * bl / db

# ---------------------------------------------------------------- the end of a fight

## What it has put into the world ends: its blocks, its walls, the places it has shown her.
func let_go(sim, b: Dictionary) -> void:
	sim.hazards.drop_owner(b["hid"])
	(b["walls"] as Array).clear()
	(b["shown"] as Array).clear()

## Its death (boss_v2_die): its blocks end, chest and one orb of an element fall, the body plays its death.
func _die(sim, b: Dictionary, i: int) -> void:
	b["dying"] = true
	b["death_t"] = 0.0
	b["cage"] = null
	b["cast"] = ""
	let_go(sim, b)
	var H: Horde = sim.horde
	H.hp[i] = 0.0
	sim.kills += 1
	var at := (b["def"] as BossDef).reward_at(sim, b)
	sim.pickups.place(sim, "chest", at.x, at.y, true)
	sim.gear.boss_drop(sim, b["main"] and int(b["slot"]) == 5, b["main"], Vector2(b["x"], b["y"]))   # equipment_boss_drop
	sim.elements.drop(sim, sim.elements.roll(), b.get("arena", false))   # the guardian of an arena: a choice of three
	sim.progress.boss_burst(sim, b["x"], b["y"], b["main"])   # element_boss_burst
	sim.emit({"t": "boss_death", "key": b["key"], "hid": b["hid"], "x": b["x"], "y": b["y"], "main": b["main"]})

func _gone(sim, b: Dictionary) -> void:
	list.erase(b)
	var H: Horde = sim.horde
	H.drop_brood(b["hid"])                         # its brood goes with it
	H.max_r = Horde.CONTACT_R
	for k in H.count:
		H.max_r = maxf(H.max_r, H.body_r[k])
	var any_main := false
	for o in list:
		any_main = any_main or o["main"]
	if b["main"] and not any_main:
		sim.population.hold = false
	if b["main"] and b["slot"] == 5:
		final_down = true

## Every running fight ends at once without its death (the test room: Boss entfernen, troom_clear_boss): its blocks,
## its shots, its brood and its body go, nothing falls; the test of a boss ends with it.
func remove_all(sim) -> void:
	var H: Horde = sim.horde
	for b in list.duplicate():
		let_go(sim, b)
		sim.shots.drop_own(b["hid"])
		var i := H.index_of(b["hid"])
		if i >= 0:
			H.drop(i)
		_gone(sim, b)
	banner.clear()
	test = {}

## A lost life during a fight starts the attempt over: full life, the script from its beginning, no cauldron.
func restart(sim) -> void:
	var H: Horde = sim.horde
	for b in list:
		if b["dying"]:
			continue
		var i := H.index_of(b["hid"])
		if i >= 0 and b["main"]:
			H.hp[i] = H.max_hp[i]
			H.hp_trail[i] = H.hp[i]
		let_go(sim, b)
		for k in ["idx", "cycle"]:
			b[k] = 0
		b["phase"] = 1
		b["fight_t"] = 0.0
		b["rage_t"] = 0.0
		b["enraged"] = false
		b["air"] = false
		b["cage"] = null
		b["cut"] = -1.0
		b["cast"] = ""
		(b["def"] as BossDef).reset(sim, b)
		state(b, "intro", (b["def"] as BossDef).intro)

func state_of() -> Array:
	var out: Array = [next_slot, final_down, hall["mini"], snappedf(hall["mini_t"], 0.001), snappedf(hall["boss_t"], 0.001)]
	for b in list:
		out.append([b["hid"], b["state"], b["phase"], b["idx"], snappedf(b["x"], 0.01), snappedf(b["y"], 0.01)])
	return out
