class_name Horde
extends RefCounted
## The horde as a list: every enemy is an entry in these fields, there is no object per enemy
## (Technische Architektur 8). Kinds, numbers and behaviour as in GameMaker: population_spawn_enemy_base,
## ObjectMonster Step, enemy_pursue, master_skeleton_step, foe_heavy, elite_*.
## The horde has three roles and nothing else (user 21.12.2026): the fairy, the snake and the wisps of the forest are
## not part of this version. Which figure a role wears is the business of the picture (WorldView.HORDE_FIGURES).

const K_WARRIOR := 0
const K_SCOUT := 1
const K_GUARD := 2
const K_GUARDIAN := 3             # the guardian of a guard place of the run (Places, guardians.gml): its own figure
const K_FAIRY := 4                # the other creatures of the forest (FOREST)
const K_SNAKE := 5
const K_WISP := 6
const K_WISP_GREAT := 7
## life, damage, pace, drawn scale of the three skeleton roles (before the multipliers of level and minute)
## Roles by kind; the guardian (3) has no row of its own.
const BASE := [[78.0, 11.0, 1.12, 1.4], [50.0, 8.0, 1.55, 1.25], [165.0, 15.0, 0.82, 1.65], [],
	[62.0, 12.0, 0.9, 1.0], [54.0, 9.0, 1.5, 1.0], [74.0, 12.0, 0.8, 1.0], [420.0, 16.0, 0.7, 1.0]]
## The other creatures of the forest (forest_enemy_config, numbers unchanged): Waldfee, Waldschlange, Wald-Irrwisch and
## the rare great one. In the late levels (act 2 and 3 without a world of their own) some spawns are one of them.
## share: chance in percent; from: second of the run; hit: share of its damage its attack deals; keep: distance the
## fairy stops at; cast_from..cast_to: distance it casts from; warn: seconds from the cast to the burst.
const FOREST := {
	K_FAIRY: {"name": "Waldfee", "share": 5.0, "from": 300.0, "keep": 215.0, "cast_from": 120.0, "cast_to": 340.0, "gap": 4.8, "warn": 0.95, "radius": 50.0, "hit": 0.65},
	K_SNAKE: {"name": "Waldschlange", "share": 7.0, "from": 210.0, "keep": 0.0, "cast_from": 120.0, "cast_to": 280.0, "gap": 4.2, "warn": 0.7, "radius": 0.0, "hit": 0.55},
	K_WISP: {"name": "Wald-Irrwisch", "share": 5.0, "from": 330.0, "keep": 0.0, "cast_from": 0.0, "cast_to": 74.0, "gap": 3.6, "warn": 0.9, "radius": 66.0, "hit": 1.1},
	K_WISP_GREAT: {"name": "Grosser Irrwisch", "share": 0.6, "from": 600.0, "keep": 0.0, "cast_from": 0.0, "cast_to": 110.0, "gap": 4.4, "warn": 1.1, "radius": 116.0, "hit": 1.3},
}
const FOREST_ROLL: Array[int] = [K_WISP_GREAT, K_FAIRY, K_WISP, K_SNAKE]   # the order of forest_enemy_roll
const FOREST_LATE := 4            # the first level of the campaign (index) in whose forest they appear
const FOREST_RARE_HP := 5.0       # tough_config().rare_hp
const FOREST_PER_LEVEL := 0.06    # tough_config().per_level: life per level of the heroine above the first
const FOREST_POSE := 0.35         # the pose of the burst is held this long
const MONSTER_SPEED := 1.08       # combat_config().monster_speed
const HORDE_SPEED := 1.485        # horde_config().speed
# The share of the pace of the GameMaker version the roles of the horde walk at (warrior, scout, guard, whatever
# figure they wear in a level). Warrior and guard walk at half of it (user 24.12.2026: "zu schnell, nur halb so
# schnell"), the scout keeps its own (user 25.12.2026: "ueberall halbes Tempo, aber nur von der Horde, diese
# Skelettspaeher koennen schneller sein"). Elites, guardians, the creatures of the forest, broods and bosses keep theirs.
const FOOT_PACE := [0.5, 1.0, 0.5]
# Troops (Population): the share of its pace a member may be steered sideways to keep the lane to the next troop and
# to stay with its own. It never walks faster than its pace for it.
const TROOP_STEER := 0.6
const RUSH := 1.8                 # outside the picture the horde rushes in
const SPACING := 30.0
const CONTACT_R := 11.0
const BODY_R := 9.0
# The plain blow of the horde and of elites: it steps up to ATTACK_FROM before it winds up, so the blow lands on who
# stands still. Has to stay below ATTACK_REACH: from 48 (until 26.12.2026) a warrior struck the air for 18 seconds,
# because it stands while it strikes (user 26.12.2026, by click: step closer; reach, damage and pace unchanged).
const ATTACK_FROM := 40.0
const ATTACK_REACH := 43.0
const STUN := 0.12                # combat_config: a heavy hit staggers
const STUN_LOCKOUT := 0.42
# Nobody of the horde is held for good (user 22.12.2026, DECISIONS): once an enemy stood held (ice, a stun, a cage)
# for HOLD_COUNT seconds it shakes off every new hold for HOLD_FREE seconds after it; no hold lasts longer than
# HOLD_MAX. Her own blade (the stagger of a heavy hit) and a perfect guard always stop it. Short staggers that never
# add up to HOLD_COUNT stay free. Bosses are never held anyway.
const HOLD_COUNT := 0.6
const HOLD_MAX := 3.0
const HOLD_FREE := 3.5
const HOLD_EASE := 0.4             # the count of a hold runs down at this pace while it walks
const HITSTOP := 2.0 / 60.0
const HITSTOP_HEAVY := 3.0 / 60.0
const CELL := 30.0                # cells of the neighbour search: the spacing, so 3 x 3 cells hold every neighbour
# elite_config
const ELITE_FROM := 120.0
const ELITE_GAP_START := 55.0
const ELITE_GAP_END := 40.0
const ELITE_TWO_FROM := 900.0
const ELITE_DAMAGE := 1.25
const ELITE_SCALE := 1.2
const ELITE_TRAITS: Array[String] = ["fast", "shield", "caller", "frost", "guard"]
const ELITE_LIFE_SECONDS := 20.0
## ELITE_DPS was measured with the abilities of the template; with those of 22.12.2026 an elite would stand for minutes.
const ELITE_DPS_K := 0.4
const ELITE_DPS := [[2.0, 650.0], [5.0, 770.0], [8.0, 890.0], [11.0, 1170.0], [15.0, 1520.0], [20.0, 3090.0], [25.0, 4660.0], [30.0, 5660.0]]
const LEAP_COOLDOWN := 5.0
const LEAP_MIN := 120.0
const LEAP_MAX := 360.0
const LEAP_RADIUS := 70.0
const LEAP_FLIGHT := 0.9
const LEAP_WINDUP := 0.5
const LEAP_DAMAGE := 1.6
const TOXIC_RADIUS := 85.0
const TOXIC_WARNING := 0.6
const TOXIC_ACTIVE := 3.0
const TOXIC_DAMAGE := 0.35
const FAST_MULT := 1.6
const SHIELD_SHARE := 0.34
const CALL_EVERY := 6.0
const CALL_N := 3
const CALL_MAX := 12
const CALL_RANGE := 620.0
const FROST_EVERY := 0.55
const FROST_RADIUS := 30.0
const FROST_WARNING := 0.45
const FROST_ACTIVE := 2.4
const FROST_DAMAGE := 0.2
const GUARD_RADIUS := 170.0
const GUARD_FACTOR := 0.5
# foe_heavy
const FH_GAP := 3.0               # seconds between two heavy strikes of the whole horde
const FH_PERFECT := 0.3
const FH_STAGGER := 1.2
const FH_RECOVER := 0.45

const F_ELITE := 1
const F_HEAVY := 2
const F_EATEN := 4                 # it died in a maw of darkness: no body stays (fm_swallowed)
const F_BOSS := 8                  # a boss or miniboss: its own code moves it, strikes and ends it (Bosses)
const F_MINION := 16               # a creature of a boss's brood (bv2_summon): it hunts and touches, then it is gone
const F_REST := 32                 # a member of a guard place that rests at its post until the group is harmed (dormant)
const F_GUARDIAN := 64             # the guardian of a guard place itself (run_guard, guardian_kind)
const F_DUMMY := 128               # the training dummy of the test room (TestRoom), always with F_BOSS: it stands and counts
# guardian_config: it rises in AWAKEN s, walks slowly, stops STAND short of her, its blow starts within BLOW_START,
# lands at BLOW_HIT of BLOW_TIME and reaches GD_REACH; out of sight and LEASH from its post it rests there again
const GD_AWAKEN := 0.9
const GD_SPEED := 0.82
const GD_STAND := 90.0
const GD_BLOW_START := 100.0
const GD_REACH := 110.0
const GD_BLOW_TIME := 0.9
const GD_BLOW_HIT := 0.45
const GD_BODY := 24.0              # contact_r: its body is far larger than a skeleton's
const GD_CULL_EXTRA := 170.0
const GD_LEASH := 900.0
const KNOCK_DECAY := 13.0         # combat_config().knockback_decay: a push dies away

const A_IDLE := 0
const A_WALK := 1
const A_ATTACK := 2
const A_HURT := 3
const A_HEAVY := 4
const A_FOE := 5                   # its attack beside the blow (FoeAttacks)

var count := 0
var next_id := 1
var forced := -1                  # Packs, only while it casts: this entry is everyone's nearest target
var ids := PackedInt32Array()
var kind := PackedInt32Array()
var flags := PackedInt32Array()
var action := PackedInt32Array()
var last_kind := PackedInt32Array()       # 0 blade, else element + 1: 1 fire, 2 ice, 3 lightning
var phase := PackedInt32Array()           # counts steps: spreads separation and way finding
var far := PackedInt32Array()             # a walker out of the picture rests one step and moves two the next
var acting := PackedInt32Array()         # 1: its attack beside the blow runs (FoeAttacks.acts)
var brood_of := PackedInt32Array()       # the boss whose brood it is (F_MINION)
var troop := PackedInt32Array()          # the troop it walks in (Population), 0: it walks alone
var x := PackedFloat32Array()
var y := PackedFloat32Array()
var hp := PackedFloat32Array()
var max_hp := PackedFloat32Array()
var dmg := PackedFloat32Array()
var speed := PackedFloat32Array()
var scale := PackedFloat32Array()
var vx := PackedFloat32Array()
var vy := PackedFloat32Array()
var sep_x := PackedFloat32Array()
var sep_y := PackedFloat32Array()
var hit_stun := PackedFloat32Array()
var stun_lockout := PackedFloat32Array()
var own_stun := PackedFloat32Array()      # seconds of hit_stun that her blade or a perfect guard gave: no hold of an ability
var hold_sum := PackedFloat32Array()      # seconds it stood held by abilities lately (HOLD_COUNT, HOLD_MAX)
var hold_free := PackedFloat32Array()     # seconds nothing holds it any more
var hurt_timer := PackedFloat32Array()
var hitstop := PackedFloat32Array()       # picture only: the figure stands and shakes while > 0 (runs to -0.1: lockout)
var hitstop_x := PackedFloat32Array()
var hitstop_y := PackedFloat32Array()
var twitch := PackedFloat32Array()
var attack_time := PackedFloat32Array()   # < 0: not attacking
var facing := PackedFloat32Array()
var clock := PackedFloat32Array()
var cast_t := PackedFloat32Array()        # a forest creature: seconds its cast runs (< 0: none)
var cast_cd := PackedFloat32Array()       # ... until it may cast again
var cast_n := PackedInt32Array()          # ... how often it has cast
var flash := PackedFloat32Array()         # white flash of a hit, 1 -> 0 (picture only)
var burn_time := PackedFloat32Array()     # steps
var burn_dps := PackedFloat32Array()
var burn_src := PackedInt32Array()      # the source of the burn (burn_spell_id): an ability, the weapon, -3, -4
var slow_time := PackedFloat32Array()     # steps a slow still runs (frost); slow_factor is its share of the pace
var slow_factor := PackedFloat32Array()
var shock_time := PackedFloat32Array()    # steps a shock still runs (lightning): it walks a little slower
var frozen := PackedFloat32Array()        # seconds it still stands in ice (picture; the standing itself is hit_stun)
var last_dir := PackedFloat32Array()      # direction of the last hit taken
var contact_next := PackedFloat32Array()
var nav_t := PackedFloat32Array()
var nav_dir := PackedFloat32Array()
var brood_t := PackedFloat32Array()       # seconds a creature of the brood has left
var body_r := PackedFloat32Array()       # radius of its body (CONTACT_R; a boss is larger)
var max_r := CONTACT_R              # the largest body radius in the horde (the prefilters of the queries)
var hp_trail := PackedFloat32Array()      # gold trail of its life bar
var trail_hold := PackedFloat32Array()
var bp_next := PackedFloat32Array()
var fh_cd := PackedFloat32Array()
var lift := PackedFloat32Array()          # picture only: height of a leaping elite
var knock_vx := PackedFloat32Array()      # a push of an ability (units per second), dies away (enemy_reaction_step)
var knock_vy := PackedFloat32Array()
var lane_x := PackedFloat32Array()        # sideways steering of its troop (share of its pace, Population._formation)
var lane_y := PackedFloat32Array()
var freeze_lock := PackedFloat32Array()   # second of the run before which no frost freezes it again (elem_freeze_lock)
## Her weapon with an element (WeaponElements): hits of the Frostkern counted toward the freeze and until when they
## count (elem_frost); a soul of darkness on it until then, with the damage it carries on (fm_soul_until).
var frost_n := PackedInt32Array()
var frost_until := PackedFloat32Array()
var wsoul_until := PackedFloat32Array()
var wsoul_dmg := PackedFloat32Array()
var curse_until := PackedFloat32Array()   # second of the run until which a curse of an ability lies on it (fm_reap_until)
var curse_by := PackedInt32Array()        # the ability of that curse (fm_reap_sid)
var hex_until := PackedFloat32Array()     # second of the run until which a hex lies on it: it takes a fifth more damage (curse_until)
var mark_until := PackedFloat32Array()    # second of the run until which a mark of light lies on it: 15 % more damage (mark_until)
var weak_until := PackedFloat32Array()    # second of the run until which it is weakened: its touch does 30 % less (weak_until)
## Reactions (Reactions, scripts/reactions): the element a hit of an ability left on it (-1 none) and until when it
## holds; when it may react again; fear of a Spuk (until, from where); a throw of a
## Sandhose; soul burn (1) and soul frost (2) that act at its death.
var rx_el := PackedInt32Array()
var soul := PackedInt32Array()
var rx_until := PackedFloat32Array()
var rx_spell_t := PackedFloat32Array()
var rx_by := PackedInt32Array()       # the one reaction whose damage it takes, and until when it is that one's (Reactions._takes)
var rx_by_t := PackedFloat32Array()
var fear_until := PackedFloat32Array()
var fear_x := PackedFloat32Array()
var fear_y := PackedFloat32Array()
var hurl_until := PackedFloat32Array()
var guard_of := PackedInt32Array()        # the guardian whose guard place it belongs to (its own id for the guardian)
var wake_t := PackedFloat32Array()        # the guardian rises: seconds since it woke (< 0: not rising)
var rest_hp := PackedFloat32Array()       # its life when it lay down to rest: any loss wakes the group
var post_x := PackedFloat32Array()        # the post of the guardian (it returns there when she leaves it far behind)
var post_y := PackedFloat32Array()
## The amount of the last hit after its factors and before the life (apply_attack_damage: actual_damage).
var last_actual := 0.0
## Who died under a curse in the last step: {by, x, y}. The abilities read it in the step after (fm_on_death).
var fallen: Array = []
## Who died with soul burn or soul frost in the last step: {x, y, soul, dps}. The reactions read it (rx_on_death).
var souls: Array = []
## Who died with a soul of her dark weapon in the last step: {x, y, dmg} (fm_on_death).
var wsouls: Array = []
## Where every enemy died in the last step (fm_on_death: a fire of the Flaechenbrand spreads there).
var died: Array = []
var died_ids := PackedInt32Array()      # and who it was, in the same order (a raven of the Nachtraben)
## Places normal enemies go for instead of the hero while they are near: Vector3(x, y, reach) (fm_lure_goal: the
## Eisenwaechter). The abilities set them in their step; the horde uses them in its step and clears them.
var lures: Array = []

var elites := {}                  # id -> state of an elite (ability, traits, timers, shield)
var heavies := {}                 # id -> a heavy strike that runs (wind-up, cut, recovery)
var guards := PackedInt32Array()  # ids of the elites that guard their neighbours
var elite_next := ELITE_FROM
var elite_index := 0
var fh_next := 0.0
var fh_strikes := 0
var fh_wind_t := -10.0            # an enemy is winding up (the hero's own effects grow quieter)
var _ints: Array = []
var _floats: Array = []
var _shock_pace := AbilityData.rule("shock_pace")
var grid_n := 138                 # cells of the neighbour search per side of the level (U.size / CELL, rounded up)
var _grid := PackedInt32Array()   # cell -> first enemy in it; _next chains the others (no lists to build each step)
var _next := PackedInt32Array()
var _hx := 0.0                    # the hero's place and the bounds of this step (set in step)
var _hy := 0.0
var _pl := 0.0
var _pt := 0.0
var _pr := 0.0
var _pb := 0.0
var _busy := PackedByteArray()
var _mcols := 1
var _cl := 0.0
var _cr := 0.0
var _ct := 0.0
var _cb := 0.0
var _view := Rect2()

func _init() -> void:
	_ints = [ids, kind, flags, action, last_kind, phase, far, acting, curse_by, rx_el, soul, brood_of, frost_n, guard_of, burn_src, cast_n, troop, rx_by]
	_floats = [x, y, hp, max_hp, dmg, speed, scale, vx, vy, sep_x, sep_y, hit_stun, stun_lockout, own_stun, hold_sum, hold_free, hurt_timer, hitstop, hitstop_x, hitstop_y,
		twitch, attack_time, facing, clock, flash, burn_time, burn_dps, slow_time, slow_factor, shock_time, frozen, last_dir, contact_next, nav_t, nav_dir, hp_trail, trail_hold, bp_next,
		fh_cd, lift, knock_vx, knock_vy, freeze_lock, curse_until, hex_until, mark_until, weak_until, rx_until, rx_spell_t, rx_by_t,
		fear_until, fear_x, fear_y, hurl_until, body_r, brood_t, frost_until, wsoul_until, wsoul_dmg, wake_t, rest_hp, post_x, post_y, cast_t, cast_cd, lane_x, lane_y]

func _add() -> int:
	var i := count
	count += 1
	if count > ids.size():
		var n := maxi(64, count * 2)
		for a in _ints:
			a.resize(n)
		for a in _floats:
			a.resize(n)
	for a in _ints:
		a[i] = 0
	for a in _floats:
		a[i] = 0.0
	ids[i] = next_id
	next_id += 1
	attack_time[i] = -1.0
	facing[i] = 270.0
	hitstop[i] = -1.0
	nav_dir[i] = -1.0
	rx_el[i] = -1
	body_r[i] = CONTACT_R
	wake_t[i] = -1.0
	cast_t[i] = -1.0
	return i

func _remove(i: int) -> void:
	var id := ids[i]
	elites.erase(id)
	heavies.erase(id)
	var l := count - 1
	if i != l:
		for a in _ints:
			a[i] = a[l]
		for a in _floats:
			a[i] = a[l]
	ids[l] = 0
	count = l

func index_of(id: int) -> int:
	var i := ids.find(id)
	return i if i >= 0 and i < count else -1

func is_elite(i: int) -> bool:
	return flags[i] & F_ELITE != 0

# ---------------------------------------------------------------- spawning

## An enemy of the usual mix (population_spawn_enemy_base). role "scout" forces a scout (pack of a horde event).
func spawn_base(sim, px: float, py: float, role: String = "") -> int:
	var elapsed: float = sim.time
	var roll: int = sim.rng.randi_range(0, 99)
	var runner := role == "scout" or (role == "" and elapsed >= 20.0 and roll < minf(30.0, 12.0 + elapsed / 15.0))
	var tank := role == "" and elapsed >= 90.0 and roll >= 88
	var kd := K_GUARD if tank else (K_SCOUT if runner else K_WARRIOR)
	if role == "" and sim.room == null and forest_here(sim):
		var forest := forest_roll(sim, elapsed)
		if forest >= 0:
			kd = forest
	return spawn_kind(sim, px, py, kd)

## The forest of a late level holds the other creatures too.
static func forest_here(sim) -> bool:
	return sim.level_index >= FOREST_LATE and String(sim.map.world) == "wald"

## The creature a new spawn becomes, -1 for a skeleton (forest_enemy_roll).
func forest_roll(sim, elapsed: float) -> int:
	var r: float = sim.rng.randf() * 100.0
	var acc := 0.0
	for kd in FOREST_ROLL:
		var d: Dictionary = FOREST[kd]
		if elapsed < d["from"]:
			continue
		acc += d["share"]
		if r < acc:
			return kd
	return -1

## An enemy of one role (K_WARRIOR, K_SCOUT, K_GUARD) with the values of its role and the strength of now (the test
## room calls a role, troom_spawn).
func spawn_kind(sim, px: float, py: float, kd: int) -> int:
	var i := _add()
	var b: Array = BASE[kd]
	x[i] = px
	y[i] = py
	kind[i] = kd
	max_hp[i] = b[0] * sim.hp_mult
	dmg[i] = b[1] * sim.dmg_mult
	speed[i] = b[2] * (float(FOOT_PACE[kd]) if kd <= K_GUARD else 1.0)
	scale[i] = 1.0             # the three roles are drawn 1:1: their size is in the sheets
	if FOREST.has(kd):
		max_hp[i] *= FOREST_RARE_HP * (1.0 + FOREST_PER_LEVEL * maxf(0.0, sim.progress.level - 1.0))
		cast_cd[i] = float(FOREST[kd]["gap"]) * sim.rng.randf_range(0.4, 1.0)
	hp[i] = max_hp[i]
	hp_trail[i] = hp[i]
	if kd == K_GUARD:
		_heavy_enable(i)       # the guard strikes heavily
	return i

## population_spawn_enemy: the usual mix, and in the rhythm of the elites one of them becomes an elite.
func spawn(sim, px: float, py: float, role: String = "") -> int:
	var i := spawn_base(sim, px, py, role)
	if sim.time >= elite_next:
		elite_next = sim.time + lerpf(ELITE_GAP_START, ELITE_GAP_END, clampf(sim.time / 1800.0, 0.0, 1.0))
		elite_index += 1
		make_elite(sim, i, elite_index)
	return i

## Life of every elite: about ELITE_LIFE_SECONDS at the measured damage per second of its minute (elite_life).
static func elite_life(seconds: float, level_hp: float) -> float:
	var m := seconds / 60.0
	var n := ELITE_DPS.size()
	var d: float = ELITE_DPS[n - 1][1]
	if m <= ELITE_DPS[0][0]:
		d = ELITE_DPS[0][1]
	else:
		for i in range(1, n):
			if m <= ELITE_DPS[i][0]:
				d = lerpf(ELITE_DPS[i - 1][1], ELITE_DPS[i][1], (m - ELITE_DPS[i - 1][0]) / (ELITE_DPS[i][0] - ELITE_DPS[i - 1][0]))
				break
	var k := 1.0 if AbilityData.bare else lerpf(ELITE_DPS_K, ELITE_DPS_K * 0.55, clampf((m - 10.0) / 20.0, 0.0, 1.0))
	return ELITE_LIFE_SECONDS * d * level_hp * k

## The n-th elite of the run (elite_make): ability and traits in turn, a second trait from minute 15. announce: the
## picture says "Eine Elite naht" (not for the guardian of a guard place: its place says it).
func make_elite(sim, i: int, n: int, traits = null, announce: bool = true) -> void:
	flags[i] |= F_ELITE
	if kind[i] <= K_GUARD:
		speed[i] = BASE[kind[i]][2]        # an elite keeps the full pace of its role and walks alone
	troop[i] = 0
	dmg[i] *= ELITE_DAMAGE
	scale[i] *= ELITE_SCALE
	var tr: Array = []
	if traits != null:
		tr = traits
	else:
		tr.append(ELITE_TRAITS[n % 5])
		if sim.time >= ELITE_TWO_FROM:
			tr.append(ELITE_TRAITS[(n + 2) % 5])
	var E := {"ability": "leap" if n % 2 == 0 else "toxic", "traits": tr, "bp_t": 2.5, "timer": LEAP_COOLDOWN * 0.5, "leap": null,
		"shield": 0.0, "shield_max": 0.0, "call_t": CALL_EVERY * 0.5, "called": 0, "frost_t": FROST_EVERY, "n": n}
	max_hp[i] = elite_life(sim.time, Sim.eased_life(sim.level_hp, Sim.ELITE_KNEE)) / (1.0 + SHIELD_SHARE if tr.has("shield") else 1.0)
	hp[i] = max_hp[i]
	hp_trail[i] = hp[i]
	if tr.has("fast"):
		speed[i] *= FAST_MULT
	if tr.has("shield"):
		E["shield_max"] = max_hp[i] * SHIELD_SHARE
		E["shield"] = E["shield_max"]
	elites[ids[i]] = E
	_heavy_enable(i)           # every elite has the heavy strike
	if announce:
		sim.emit({"t": "elite_spawn", "x": x[i], "y": y[i], "traits": tr})

# ---------------------------------------------------------------- the guard places of the run (guardians.gml)

## The guardian of a guard place at (px, py) (run_progress_spawn_guard, elite_force, guardian_make): a warrior of the
## usual mix made an elite without traits and without leap or poison, slow and broad, resting at its post until its
## group is harmed. Returns its index.
func make_guardian(sim, px: float, py: float) -> int:
	var i := spawn_base(sim, px, py, "guardian")   # a role: never a scout or a guard of the mix
	elite_index += 1
	make_elite(sim, i, elite_index, [], false)
	elites[ids[i]]["ability"] = ""
	flags[i] |= F_GUARDIAN | F_REST
	kind[i] = K_GUARDIAN
	scale[i] = 1.0                                 # drawn 1:1, its size is in its sheet
	speed[i] = GD_SPEED
	body_r[i] = GD_BODY
	max_r = maxf(max_r, GD_BODY)
	guard_of[i] = ids[i]
	rest_hp[i] = hp[i]
	post_x[i] = px
	post_y[i] = py
	return i

## Enemy i rests with the guardian gid and wakes with it (guardian_escort).
func escort(i: int, gid: int) -> void:
	flags[i] |= F_REST
	guard_of[i] = gid
	wake_t[i] = -1.0
	rest_hp[i] = hp[i]

## Wakes the guard place of the guardian gid (guardian_wake): its escorts at once, the guardian rises first.
func wake(sim, gid: int, sound: bool = true) -> void:
	var woke := -1
	for i in count:
		if flags[i] & F_REST == 0 or wake_t[i] >= 0.0 or guard_of[i] != gid:
			continue
		if flags[i] & F_GUARDIAN != 0:
			wake_t[i] = 0.0
			clock[i] = 0.0
			woke = i
		else:
			flags[i] &= ~F_REST
	if woke >= 0 and sound:
		sim.emit({"t": "guardian_wake", "x": x[woke], "y": y[woke]})

## A member of a guard place rests (guardian_dormant_step): any harm wakes the group; the guardian then rises.
func _rest(sim, i: int, dt: float) -> void:
	if wake_t[i] < 0.0 and (hp[i] < rest_hp[i] or hit_stun[i] > 0.0 or slow_time[i] > 0.0 or shock_time[i] > 0.0 or burn_time[i] > 0.0 or frozen[i] > 0.0):
		wake(sim, guard_of[i])
	clock[i] += dt
	action[i] = A_IDLE
	attack_time[i] = -1.0
	if flags[i] & F_GUARDIAN == 0 or wake_t[i] < 0.0:
		facing[i] = 270.0
		return
	wake_t[i] += dt
	if wake_t[i] >= GD_AWAKEN:
		flags[i] &= ~F_REST
		wake_t[i] = -1.0
		clock[i] = 0.0

## The awake guardian (guardian_step): back to its post when she left it far behind and it is out of sight; else it
## walks up to her and strikes its plain blow (its heavy strike runs before this, _foe_heavy).
func _guardian(sim, i: int, sdt: float) -> void:
	var hdx := _hx - x[i]
	var hdy := _hy - y[i]
	var dist := sqrt(hdx * hdx + hdy * hdy)
	var seen := x[i] > _cl and x[i] < _cr and y[i] > _ct and y[i] < _cb + GD_CULL_EXTRA
	if not seen and not heavies.has(ids[i]) and U.pdist(_hx, _hy, post_x[i], post_y[i]) > GD_LEASH:
		x[i] = post_x[i]
		y[i] = post_y[i]
		flags[i] |= F_REST
		wake_t[i] = -1.0
		rest_hp[i] = hp[i]
		attack_time[i] = -1.0
		clock[i] = 0.0
		# or the next resting step would wake it at once, out of sight
		burn_time[i] = 0.0
		slow_time[i] = 0.0
		shock_time[i] = 0.0
		hit_stun[i] = 0.0
		frozen[i] = 0.0
		return
	var attacking := attack_time[i] >= 0.0
	if not attacking and dist < GD_BLOW_START and hit_stun[i] <= 0.0:
		attacking = true
		attack_time[i] = 0.0
	var strike := false
	var act := A_WALK if dist > GD_BLOW_START + 8.0 else A_IDLE
	if attacking:
		hit_stun[i] = 0.0                          # a heavy body: hits do not stop its blow
		var before := attack_time[i] >= GD_BLOW_HIT
		attack_time[i] += sdt
		act = A_ATTACK
		strike = attack_time[i] >= GD_BLOW_HIT and attack_time[i] < GD_BLOW_HIT + 0.16
		if strike and not before:
			sim.emit({"t": "enemy_swing", "x": x[i], "y": y[i], "dir": U.pdir(x[i], y[i], _hx, _hy), "who": kind[i]})
		if attack_time[i] >= GD_BLOW_TIME:
			attack_time[i] = -1.0
			strike = false
	elif hurt_timer[i] > 0.0 or hit_stun[i] > 0.0:
		hurt_timer[i] = maxf(0.0, hurt_timer[i] - 1.0)
		act = A_HURT
	if strike and dist <= GD_REACH:
		_contact(sim, i)
	if attack_time[i] < 0.12:
		facing[i] = fposmod(rad_to_deg(atan2(-hdy, hdx)), 360.0)
	if act != action[i]:
		clock[i] = 0.0
		action[i] = act
	clock[i] += sdt

## The awake guardian stands close enough to strike: it walks no closer (guardian_near).
func _guard_near(i: int) -> bool:
	return flags[i] & F_GUARDIAN != 0 and U.pdist(x[i], y[i], _hx, _hy) < GD_STAND

func _heavy_enable(i: int) -> void:
	flags[i] |= F_HEAVY
	fh_cd[i] = 2.0 + float(ids[i] % 5) * 0.6

func refresh_guards() -> void:
	guards = PackedInt32Array()
	for id in elites:
		if (elites[id]["traits"] as Array).has("guard"):
			guards.append(id)

# ---------------------------------------------------------------- queries

## Distance from a point to the body of enemy i (combat_body_distance: measured 10 above the feet).
func body_distance(i: int, px: float, py: float) -> float:
	return maxf(0.0, U.pdist(px, py, x[i], y[i] - 10.0) - body_r[i])

## Nearest living enemy in the picture within reach of a point (combat_nearest), -1 without one.
func nearest(px: float, py: float, reach: float) -> int:
	if forced >= 0:
		return forced
	var best := reach + 0.001
	var t := -1
	var lim := reach + max_r + 12.0
	for i in count:
		if hp[i] <= 0.0 or absf(x[i] - px) > lim or absf(y[i] - py) > lim:
			continue
		if not _view.has_point(Vector2(x[i], y[i] - 10.0)):
			continue
		var d := body_distance(i, px, py)
		if d < best:
			best = d
			t = i
	return t

func visible(i: int) -> bool:
	return _view.has_point(Vector2(x[i], y[i] - 10.0))

func in_radius(px: float, py: float, radius: float) -> PackedInt32Array:
	var out := PackedInt32Array()
	var lim := radius + max_r
	for i in count:
		if hp[i] <= 0.0:
			continue
		var dx := x[i] - px
		var dy := y[i] - 10.0 - py
		if absf(dx) <= lim and absf(dy) <= lim and maxf(0.0, sqrt(dx * dx + dy * dy) - body_r[i]) <= radius:   # body_distance
			out.append(i)
	return out

## Sets the picture bounds the queries use (before the hero acts in a step).
func look(hero_x: float, hero_y: float) -> void:
	_view = U.view_rect(hero_x, hero_y, 22.0)
	var c := U.view_rect(hero_x, hero_y, -96.0)
	_cl = c.position.x
	_ct = c.position.y
	_cr = c.end.x
	_cb = c.end.y

# ---------------------------------------------------------------- damage

## Damage to enemy i (apply_attack_damage, hit_reaction). kind: 0 blade, else element + 1 (1 fire, 2 ice, ...). dir: direction the blow travels in.
## weapon: a hit of her weapon (the Samurai's blade, the Arkanistin's staff). Returns what reached its life.
## src: the source the damage meter books it to (RunStats: an ability's id, 0 the weapon, -3 discharges, -4 reactions).
## stagger: a weapon hit staggers in place (every blow of the Samurai; of the Arkanistin only the finishing spells 3,
## 6 and 9, hit_is_heavy).
func damage(sim, i: int, amount: float, kd: int, dir: float, weapon: bool = false, stagger: bool = true, src: int = RunStats.WEAPON) -> float:
	last_actual = 0.0
	if hp[i] <= 0.0 or amount <= 0.0:
		return 0.0
	if flags[i] & F_BOSS != 0 and sim.bosses.shielded(sim, ids[i]):
		return 0.0                             # the hydra from outside its arena (dult_untargetable)
	var elite := flags[i] & F_ELITE != 0
	var tough := flags[i] & (F_ELITE | F_BOSS) != 0   # elites and bosses take no stagger and no guard
	var factor := 1.0
	if not tough and guards.size() > 0:        # a guarding elite halves the damage on its neighbours
		for gid in guards:
			var g := index_of(gid)
			if g >= 0 and hp[g] > 0.0 and U.pdist(x[g], y[g], x[i], y[i]) < GUARD_RADIUS:
				factor = GUARD_FACTOR
				break
	if hex_until[i] > sim.time:                # a hex raises the damage (spell_mark_factor)
		factor *= 1.2
	if mark_until[i] > sim.time:               # so does a mark of Sonnenurteil
		factor *= 1.15
	if sim.abilities.counter_until > sim.time:  # Geisterschritt: the counter after a perfect dodge (spell_player_damage_factor)
		factor *= 1.3
	if weapon:                                 # the Riposte's blow (fm_schritt_factor)
		factor *= sim.abilities.weapon_factor(sim)
	var hero: Hero = sim.hero
	var crit: bool = hero.crit > 0.0 and sim.rng.randf() < hero.crit   # talents: a critical hit (crit_chance, crit_damage)
	if crit:
		factor *= hero.crit_dmg
	if hero.execute > 0.0 and flags[i] & F_BOSS == 0 and hp[i] < max_hp[i] * 0.3:   # Hinrichtung (execute_pct)
		factor *= 1.0 + hero.execute
	factor *= hero.dmg_more                    # Zerbrechlicher Zorn
	var actual := float(U.gm_round(maxf(1.0, amount * factor)))
	if elite:                                  # the shield trait takes damage first
		var E: Dictionary = elites[ids[i]]
		if E["shield"] > 0.0:
			var take := minf(E["shield"], actual)
			E["shield"] -= take
			actual -= take
			if E["shield"] <= 0.0:
				sim.emit({"t": "shield_break", "x": x[i], "y": y[i]})
	if sim.cheat_oneshot:                      # test helper: every hit kills (dev_cheats().oneshot)
		actual = maxf(actual, ceilf(hp[i]))
	last_actual = actual
	var before := hp[i]
	hp[i] = maxf(0.0, before - actual)
	var dealt := before - hp[i]
	hurt_timer[i] = maxf(hurt_timer[i], 15.0)
	flash[i] = 1.0
	last_dir[i] = dir
	last_kind[i] = kd
	sim.damage_dealt += dealt
	sim.stats.damage(src, dealt, sim.time)
	if weapon:                                 # the run statistics (run_progress_damage): her weapon apart
		sim.weapon_dealt += dealt
		if dealt > 0.0:
			sim.weapon_hits += 1
	# hit reaction: a heavy hit staggers in place, the picture stops and twitches along the blow
	if not tough and weapon and stagger and stun_lockout[i] <= 0.0:
		hit_stun[i] = maxf(hit_stun[i], STUN)
		own_stun[i] = maxf(own_stun[i], STUN)
		stun_lockout[i] = STUN_LOCKOUT
	trail_hold[i] = 0.3
	var big := not weapon and dealt >= max_hp[i] * 0.25
	if (weapon or big) and hitstop[i] <= -0.1:
		hitstop[i] = HITSTOP_HEAVY if big else HITSTOP
		hitstop_x[i] = x[i]
		hitstop_y[i] = y[i]
	twitch[i] = 0.13 if big else 0.1
	if dealt > 0.0:
		sim.emit({"t": "enemy_hit", "id": ids[i], "x": x[i], "y": y[i], "amount": dealt, "kind": kd, "dir": dir, "dead": hp[i] <= 0.0, "crit": crit,
			"top": maxf(45.0, 40.0 * scale[i] * BASE_TOP[kind[i]] + 6.0)})
	if weapon:
		sim.reactions.weapon_hit(sim, i)        # Lichtschwingen: her blade marks with light (rx_weapon_hit)
	return dealt

## How far above the feet numbers and life bar start: the top of a figure over its feet, in heights of U.fig3 per unit of scale (x40). The guardian stands 164 art pixels tall
## (figur.json standhoehe_px); an upright that high leans toward the camera, so its top shows at 138 (measured).
const BASE_TOP := [1.4, 1.25, 1.65, 3.45, 1.5, 0.95, 1.3, 2.2]

func ignite(i: int, time: float, dps: float, src: int = RunStats.NONE) -> void:
	if burn_time[i] <= 0.0 or dps >= burn_dps[i]:
		burn_dps[i] = dps
		burn_src[i] = src
	burn_time[i] = maxf(burn_time[i], time)

## A burn where the stronger flame and the longer time stay (Form.burn); the source goes with the flame that burns.
func burn_max(i: int, steps: float, dps: float, src: int) -> void:
	if burn_time[i] <= 0.0 or dps >= burn_dps[i]:
		burn_src[i] = src
	burn_time[i] = maxf(burn_time[i], steps)
	burn_dps[i] = maxf(burn_dps[i], dps)

# ---------------------------------------------------------------- one step

func step(sim) -> void:
	var dt := U.DT
	var hero: Hero = sim.hero
	look(hero.x, hero.y)
	_deaths(sim)
	_build_grid()
	_hx = hero.x
	_hy = hero.y
	var play: Rect2 = sim.map.play
	_pl = play.position.x + BODY_R
	_pt = play.position.y + BODY_R
	_pr = play.end.x - BODY_R
	_pb = play.end.y - BODY_R
	_busy = sim.map.busy
	_mcols = sim.map.cols
	var n0 := count
	for i in n0:
		if flash[i] > 0.0:
			flash[i] = maxf(0.0, flash[i] - dt * 7.0)
		if flags[i] & F_BOSS != 0:                # a boss walks and strikes by its own code; it burns like the rest
			if burn_time[i] > 0.0:
				var bb := minf(maxf(0.0, hp[i]), burn_dps[i] / 60.0)
				hp[i] -= bb
				burn_time[i] -= 1.0
				sim.damage_dealt += bb
				sim.stats.damage(burn_src[i], bb, sim.time, false)
			slow_time[i] = maxf(0.0, slow_time[i] - 1.0)          # its own code walks it and reads what is left
			shock_time[i] = maxf(0.0, shock_time[i] - 1.0)
			continue
		var in_cull := x[i] > _cl and x[i] < _cr and y[i] > _ct and y[i] < _cb
		var k := 1
		if not in_cull:
			# in the picture every step; outside it a plain walker rests one step and moves two the next
			if flags[i] == 0 and hit_stun[i] <= 0.0 and hurt_timer[i] <= 0.0 and attack_time[i] < 0.0 and acting[i] == 0:
				far[i] = 1 - far[i]
				k = 2 if far[i] == 1 else 0
		if flags[i] & F_REST != 0 or (flags[i] & F_GUARDIAN != 0 and _guard_near(i)):
			_hold(sim, i)                          # a resting guard place stands, the guardian stops before her
		elif k > 0:
			_pursue(sim, i, k, in_cull)
		if burn_time[i] > 0.0:
			var burn := minf(maxf(0.0, hp[i]), burn_dps[i] / 60.0)
			hp[i] -= burn
			burn_time[i] -= 1.0
			sim.damage_dealt += burn
			sim.stats.damage(burn_src[i], burn, sim.time, false)
		if hp[i] <= 0.0:
			continue
		var f := flags[i]
		if f & F_MINION != 0:
			_brood(sim, i, dt)
			continue
		if f & F_REST != 0:
			_rest(sim, i, dt)
			continue
		if acting[i] != 0 and sim.foes.run(sim, i, dt):
			if f & F_ELITE != 0:                   # its clocks run on: it strikes as often as it did with its shots
				var E: Dictionary = elites[ids[i]]
				_traits(sim, i, E, dt)
				E["bp_t"] -= dt
				E["timer"] -= dt
			continue
		if f & F_HEAVY != 0 and _foe_heavy(sim, i, dt):
			continue
		if f & F_ELITE != 0 and _elite(sim, i, dt):
			continue
		if f & F_GUARDIAN != 0:
			_guardian(sim, i, dt)
		elif kind[i] >= K_FAIRY:
			if k > 0:
				_forest(sim, i, dt * k)
		elif k > 0:
			_skeleton(sim, i, dt * k)
	lures.clear()

## The fallen leave the list: experience, the death of an elite, the picture of the fall.
func _deaths(sim) -> void:
	fallen.clear()
	died.clear()
	died_ids.clear()
	souls.clear()
	wsouls.clear()
	var i := count - 1
	while i >= 0:
		if hp[i] <= 0.0 and flags[i] & F_MINION != 0:     # the brood falls without experience, drops or a count of kills
			sim.emit({"t": "brood_death", "x": x[i], "y": y[i], "faded": brood_t[i] <= 0.0})
			_remove(i)
		elif hp[i] <= 0.0 and flags[i] & F_BOSS == 0:     # a boss ends through its own code (Bosses)
			died.append(Vector2(x[i], y[i]))
			died_ids.append(ids[i])
			if curse_by[i] != 0 and curse_until[i] >= sim.time:
				fallen.append({"by": curse_by[i], "x": x[i], "y": y[i]})
			if soul[i] != 0:
				souls.append({"x": x[i], "y": y[i], "soul": soul[i], "dps": burn_dps[i]})
			if wsoul_until[i] >= sim.time:
				wsouls.append({"x": x[i], "y": y[i], "dmg": wsoul_dmg[i]})
			var elite := flags[i] & F_ELITE != 0
			if flags[i] & F_GUARDIAN != 0:
				wake(sim, ids[i], false)                  # felled in one blow while resting: its escorts rise all the same
			elif flags[i] & F_REST != 0:
				wake(sim, guard_of[i])                    # a resting escort felled in one blow wakes its group
			sim.emit({"t": "enemy_death", "x": x[i], "y": y[i], "dir": last_dir[i], "kind": last_kind[i], "facing": facing[i],
				"burning": burn_time[i] > 0.0, "who": kind[i], "elite": elite, "scale": scale[i], "eaten": flags[i] & F_EATEN != 0})
			if elite:
				var E: Dictionary = elites[ids[i]]
				if E["ability"] == "toxic":
					sim.hazards.circle(0, "toxic", x[i], y[i] - Hazards.FEET, TOXIC_RADIUS, TOXIC_WARNING, TOXIC_ACTIVE, dmg[i] * TOXIC_DAMAGE, "Giftfeld einer Elite",
						{"floor": 0.0, "hit_once": false, "interval": 0.5})
				sim.freeze(0.06)
				sim.emit({"t": "elite_death", "x": x[i], "y": y[i]})
				sim.elite_kills += 1
			sim.kills += 1
			sim.abilities.fallen(sim, x[i], y[i])
			if sim.kills % 25 == 0 and sim.hero.kill_heal > 0.0:    # Ernte: every 25th fall heals her
				sim.hero.heal(sim, sim.hero.kill_heal * sim.hero.max_hp)
			sim.progress.drop(sim, x[i], y[i])
			if elite:
				sim.progress.elite_drop(sim, x[i], y[i])      # element_elite_drop: three large ones, no experience
			sim.pickups.drop(sim, x[i], y[i], elite)
			_remove(i)
		i -= 1

## Removes an enemy without drops (a straggler that finds no place, the field cleared after a lost life).
## A point of the ground as a target (Packs): an entry without life, there only while an ability is cast at it.
func ghost(px: float, py: float) -> int:
	var i := _add()
	x[i] = px
	y[i] = py
	return i

func unghost() -> void:
	_remove(count - 1)

func drop(i: int) -> void:
	_remove(i)

# ---------------------------------------------------------------- the brood of a boss

## A creature of a boss's brood at (px, py) (bv2_summon): life, the damage of its touch, its pace and body as the boss
## gives them; it lives `life` seconds. -1 when the boss has `cap` of them already.
func summon(boss_hid: int, px: float, py: float, life_hp: float, damage: float, pace: float, body: float, life: float, cap: int) -> int:
	if brood_count(boss_hid) >= cap:
		return -1
	var i := _add()
	flags[i] = F_MINION
	brood_of[i] = boss_hid
	x[i] = px
	y[i] = py
	kind[i] = K_WARRIOR
	max_hp[i] = life_hp
	hp[i] = life_hp
	hp_trail[i] = life_hp
	dmg[i] = damage
	speed[i] = pace
	scale[i] = 0.6
	body_r[i] = body
	brood_t[i] = life
	return i

func brood_count(boss_hid: int) -> int:
	var n := 0
	for i in count:
		if flags[i] & F_MINION != 0 and brood_of[i] == boss_hid and hp[i] > 0.0:
			n += 1
	return n

## The brood goes with its boss (bv2_minion_step: without its owner it is destroyed).
func drop_brood(boss_hid: int) -> void:
	for i in range(count - 1, -1, -1):
		if flags[i] & F_MINION != 0 and brood_of[i] == boss_hid:
			_remove(i)

## A creature of the brood (bv2_minion_step): it hunts her (the walk of the horde) and hurts at a touch, until its time
## runs out.
func _brood(sim, i: int, dt: float) -> void:
	brood_t[i] -= dt
	if brood_t[i] <= 0.0:
		hp[i] = 0.0
		return
	var dx := _hx - x[i]
	var dy := _hy - y[i]
	facing[i] = fposmod(rad_to_deg(atan2(-dy, dx)), 360.0)
	clock[i] += dt
	if sqrt(dx * dx + dy * dy) <= Hero.BODY_R + body_r[i] + 2.0:
		_contact(sim, i)

func _build_grid() -> void:
	grid_n = int(ceilf(U.size / CELL))
	if _grid.size() != grid_n * grid_n:
		_grid.resize(grid_n * grid_n)
	_grid.fill(-1)
	if _next.size() < count:
		_next.resize(count + 64)
	for i in count:
		var key := clampi(int(y[i] / CELL), 0, grid_n - 1) * grid_n + clampi(int(x[i] / CELL), 0, grid_n - 1)
		_next[i] = _grid[key]
		_grid[key] = i

## Toward the hero (enemy_pursue): straight or along the way field, slower in a stagger, apart from the others.
func _pursue(sim, i: int, k: int, in_cull: bool) -> void:
	var hx := _hx
	var hy := _hy
	var px := x[i]
	var py := y[i]
	var rad := atan2(py - hy, hx - px)          # the direction to the hero (GameMaker: y grows to the south)
	var lured := false
	if fear_until[i] > sim.time and flags[i] & F_ELITE == 0:
		rad = atan2(fear_y[i] - py, px - fear_x[i])  # a Spuk: away from where it howled (rx_enemy_goal)
		lured = true
	elif not lures.is_empty() and flags[i] & F_ELITE == 0:
		for g in lures:
			if absf(px - g.x) < g.z and absf(py - g.y) < g.z and U.pdist(px, py, g.x, g.y) < g.z:
				rad = atan2(py - g.y, g.x - px)       # an Eisenwaechter: it goes for that instead (spell_enemy_goal)
				lured = true
				break
	# way round the walls (w3_nav_dir): tested every fourth step per enemy; a step of the field holds for ten steps
	if lured:
		pass
	elif nav_t[i] > 0.0:
		nav_t[i] -= k
		rad = deg_to_rad(nav_dir[i])
	else:
		var on := nav_dir[i] >= 0.0
		if phase[i] % 4 >= k:
			if on:
				rad = deg_to_rad(nav_dir[i])
		else:
			var nd: float = sim.nav.dir(px, py, hx, hy, fposmod(rad_to_deg(rad), 360.0), on)
			nav_dir[i] = nd
			if nd >= 0.0:
				nav_t[i] = 10.0
				rad = deg_to_rad(nd)
	_react(sim, i, k)
	px = x[i]
	py = y[i]
	# what the elements left on it (enemy_pursue): frost slows, a shock slows a little; both run out by the step
	# while it walks or stands staggered, not while it strikes
	var held := pace_share(i)
	if hit_stun[i] > 0.0 or attack_time[i] >= 0.0 or acting[i] != 0 or (kind[i] >= K_FAIRY and _forest_stands(i)):
		vx[i] = 0.0
		vy[i] = 0.0
		if hit_stun[i] > 0.0:
			slow_time[i] = maxf(0.0, slow_time[i] - k)
			shock_time[i] = maxf(0.0, shock_time[i] - k)
		return
	slow_time[i] = maxf(0.0, slow_time[i] - k)
	shock_time[i] = maxf(0.0, shock_time[i] - k)
	var pace := speed[i] * MONSTER_SPEED * HORDE_SPEED * held
	if not in_cull:
		pace *= RUSH
	var dx := pace * cos(rad)
	var dy := -pace * sin(rad)
	# its troop steers it sideways (a lane to the next troop, together with its own); not on a way round a wall
	if troop[i] != 0 and not lured and nav_dir[i] < 0.0 and (lane_x[i] != 0.0 or lane_y[i] != 0.0):
		dx += lane_x[i] * pace
		dy += lane_y[i] * pace
		var dl := sqrt(dx * dx + dy * dy)
		if dl > pace:
			dx *= pace / dl
			dy *= pace / dl
	# separation every second step in the picture and every fourth outside it; the stored push acts every step
	phase[i] += k
	if phase[i] % (2 if in_cull else 4) < k:
		_separate(i)
	var sx := sep_x[i]
	var sy := sep_y[i]
	var push := sqrt(sx * sx + sy * sy)
	if push > 0.0:
		var m := minf(push * 0.12, pace * 0.3)
		dx += sx / push * m
		dy += sy / push * m
	var lp := 0.3916 if k > 1 else 0.22       # two steps of the low-pass: 1 - (1 - .22)^2
	var nvx := lerpf(vx[i], dx, lp)
	var nvy := lerpf(vy[i], dy, lp)
	# the hero's body blocks the horde as theirs block her: at her body an enemy stops going further in
	var ex := px - hx
	var ey := py - hy
	var ed := sqrt(ex * ex + ey * ey)
	if ed < (Hero.BODY_R + CONTACT_R) * 0.9 + 2.0 and ed > 0.01:
		ex /= ed
		ey /= ed
		var dot := nvx * ex + nvy * ey
		if dot < 0.0:
			nvx -= dot * ex
			nvy -= dot * ey
	vx[i] = nvx
	vy[i] = nvy
	# open ground inside the level needs no wall test
	var tx := px + nvx * k
	var ty := py + nvy * k
	if tx > _pl and tx < _pr and ty > _pt and ty < _pb and _busy[int(ty / WorldMap.CELL) * _mcols + int(tx / WorldMap.CELL)] == 0:
		x[i] = tx
		y[i] = ty
	else:
		var p: Vector2 = sim.map.resolve(tx, ty, BODY_R)
		x[i] = p.x
		y[i] = p.y

## How fast its legs go against the walk of its role (the picture): a warrior or guard at half pace steps half as often.
func stride(i: int) -> float:
	var kd := kind[i]
	return clampf(speed[i] / float(BASE[kd][2]), 0.0, 1.0) if kd <= K_GUARD else 1.0

## The share of its pace the elements leave it: frost slows, a shock slows a little (bosses read it too).
func pace_share(i: int) -> float:
	return (slow_factor[i] if slow_time[i] > 0.0 else 1.0) * (_shock_pace if shock_time[i] > 0.0 else 1.0)

## The timers of a hit run on (enemy_reaction_step): stagger, ice, the stop and twitch of the picture, a push, the
## gold trail of the life bar.
func _react(sim, i: int, k: int) -> void:
	var rdt := U.DT * k
	_hold_rule(i, rdt)
	hit_stun[i] = maxf(0.0, hit_stun[i] - rdt)
	stun_lockout[i] = maxf(0.0, stun_lockout[i] - rdt)
	frozen[i] = maxf(0.0, frozen[i] - rdt)
	if hitstop[i] > -1.0:
		hitstop[i] -= rdt
	if twitch[i] > 0.0:
		twitch[i] -= rdt
	if knock_vx[i] != 0.0 or knock_vy[i] != 0.0:
		_knock(sim, i, rdt)
	if hp_trail[i] < hp[i]:
		hp_trail[i] = hp[i]
	elif hp_trail[i] > hp[i]:
		if trail_hold[i] > 0.0:
			trail_hold[i] -= rdt
		else:
			hp_trail[i] = maxf(hp[i], hp_trail[i] - max_hp[i] * 1.5 * rdt)

## Nobody is held for good (HOLD_COUNT): counts the seconds abilities hold it and frees it for a while after them.
func _hold_rule(i: int, rdt: float) -> void:
	var held := hit_stun[i] > own_stun[i] + 0.001      # a hold of an ability runs, not only her blade's stagger
	if hold_free[i] > 0.0:
		hold_free[i] -= rdt
		if held:
			hit_stun[i] = own_stun[i]
			frozen[i] = 0.0
	elif held:
		hold_sum[i] += rdt
		if hold_sum[i] >= HOLD_MAX or (hit_stun[i] <= rdt and hold_sum[i] >= HOLD_COUNT):
			hit_stun[i] = minf(hit_stun[i], maxf(own_stun[i], rdt))
			if hold_sum[i] >= HOLD_MAX:
				frozen[i] = 0.0
			hold_sum[i] = 0.0
			hold_free[i] = HOLD_FREE
	elif hold_sum[i] > 0.0:
		if hold_sum[i] >= HOLD_COUNT and hit_stun[i] <= 0.0:
			hold_sum[i] = 0.0
			hold_free[i] = HOLD_FREE
		else:
			hold_sum[i] = maxf(0.0, hold_sum[i] - rdt * HOLD_EASE)
	own_stun[i] = maxf(0.0, own_stun[i] - rdt)

## It stands where it is while the timers of a hit run on (guardian_hold): a resting guard place, the guardian close
## to her.
func _hold(sim, i: int) -> void:
	_react(sim, i, 1)
	vx[i] = 0.0
	vy[i] = 0.0
	slow_time[i] = maxf(0.0, slow_time[i] - 1.0)
	shock_time[i] = maxf(0.0, shock_time[i] - 1.0)

## A push of an ability carries it along and dies away; walls stop it (enemy_reaction_step).
func _knock(sim, i: int, dt: float) -> void:
	var p: Vector2 = sim.map.resolve(x[i] + knock_vx[i] * dt, y[i] + knock_vy[i] * dt, BODY_R)
	x[i] = p.x
	y[i] = p.y
	var decay := exp(-KNOCK_DECAY * dt)
	knock_vx[i] *= decay
	knock_vy[i] *= decay
	if absf(knock_vx[i]) < 0.5 and absf(knock_vy[i]) < 0.5:
		knock_vx[i] = 0.0
		knock_vy[i] = 0.0

## Pushes a normal enemy (bosses are never pushed): the new push replaces the old one.
func push(i: int, dir: float, strength: float) -> void:
	knock_vx[i] = U.ldx(strength, dir)
	knock_vy[i] = U.ldy(strength, dir)

func _separate(i: int) -> void:
	var px := x[i]
	var py := y[i]
	var cx := clampi(int(px / CELL), 0, grid_n - 1)
	var cy := clampi(int(py / CELL), 0, grid_n - 1)
	var nx := 0.0
	var ny := 0.0
	var lim := count
	for gy in range(maxi(0, cy - 1), mini(grid_n, cy + 2)):
		for gx in range(maxi(0, cx - 1), mini(grid_n, cx + 2)):
			var j := _grid[gy * grid_n + gx]
			while j >= 0 and j < lim:
				var ddx := px - x[j]
				var ddy := py - y[j]
				var d2 := ddx * ddx + ddy * ddy
				if d2 < 900.0 and j != i:              # SPACING squared
					var d := sqrt(d2)
					var w := (SPACING - d) / SPACING
					if d > 0.01:
						nx += ddx / d * w
						ny += ddy / d * w
					else:
						var a := float((ids[i] * 137) % 360)        # two on one spot part in their own directions
						nx += U.ldx(w, a)
						ny += U.ldy(w, a)
				j = _next[j]
	sep_x[i] = nx
	sep_y[i] = ny

## Blow and pose (master_skeleton_step).
func _skeleton(sim, i: int, sdt: float) -> void:
	var hero: Hero = sim.hero
	var hdx := _hx - x[i]
	var hdy := _hy - y[i]
	var dist := sqrt(hdx * hdx + hdy * hdy)
	var attacking := attack_time[i] >= 0.0
	if not attacking and dist < ATTACK_FROM and hit_stun[i] <= 0.0:
		attacking = true
		attack_time[i] = 0.0
	var strike := false
	var act := A_WALK if dist > ATTACK_FROM + 7.0 else A_IDLE
	if attacking:
		var before := attack_time[i] >= 0.20
		attack_time[i] += sdt
		strike = attack_time[i] >= 0.20 and attack_time[i] < 0.36
		act = A_ATTACK
		if strike and not before:
			sim.emit({"t": "enemy_swing", "x": x[i], "y": y[i], "dir": U.pdir(x[i], y[i], hero.x, hero.y), "who": kind[i]})
		if attack_time[i] >= 0.72:
			attack_time[i] = -1.0
			strike = false
	if hurt_timer[i] > 0.0 or hit_stun[i] > 0.0:
		hurt_timer[i] = maxf(0.0, hurt_timer[i] - 1.0)
		act = A_HURT
		strike = false
	if strike and dist <= ATTACK_REACH:
		_contact(sim, i)
	# the facing is locked once the telegraphed strike begins
	if attack_time[i] < 0.12:
		facing[i] = fposmod(rad_to_deg(atan2(-hdy, hdx)), 360.0)
	if act != action[i]:
		clock[i] = 0.0
		action[i] = act
	clock[i] += sdt

## A forest creature stands while it casts; the fairy also at her distance.
func _forest_stands(i: int) -> bool:
	return cast_t[i] >= 0.0 or U.pdist(x[i], y[i], _hx, _hy) < float(FOREST[kind[i]]["keep"])

## A forest creature (forest_enemy_step): its cast is announced by its pose and, for an area, by a warning on the
## ground. The snake spits venom and also bites like a skeleton; fairy and wisps burst an area, every second time (the
## wisp every fourth) they send leaves or ghost fire instead (FoeAttacks).
func _forest(sim, i: int, sdt: float) -> void:
	var kd := kind[i]
	var d: Dictionary = FOREST[kd]
	var was := action[i]
	var hdx := _hx - x[i]
	var hdy := _hy - y[i]
	var dist := sqrt(hdx * hdx + hdy * hdy)
	if kd == K_SNAKE and cast_t[i] < 0.0:
		_skeleton(sim, i, sdt)
	else:
		var act := A_IDLE if _forest_stands(i) or dist <= 55.0 else A_WALK
		if hurt_timer[i] > 0.0 or hit_stun[i] > 0.0:
			hurt_timer[i] = maxf(0.0, hurt_timer[i] - 1.0)
			act = A_HURT
		facing[i] = fposmod(rad_to_deg(atan2(-hdy, hdx)), 360.0)
		action[i] = act
		clock[i] += sdt
	if cast_t[i] >= 0.0:
		var before := cast_t[i]
		cast_t[i] += sdt
		if before < d["warn"] and cast_t[i] >= d["warn"]:
			if _forest_throws(kd, cast_n[i]):
				var k: String = sim.foes.kind_of(sim, i)
				sim.foes.strike(sim, i, {"k": k, "D": sim.foes.numbers(k, kd == K_WISP_GREAT), "big": false, "dir": facing[i], "dmg": dmg[i] * d["hit"]})
		if cast_t[i] >= d["warn"] + FOREST_POSE:
			cast_t[i] = -1.0
			cast_cd[i] = d["gap"]
	else:
		cast_cd[i] -= sdt
		if cast_cd[i] > 0.0 or hit_stun[i] > 0.0 or attack_time[i] >= 0.0 or dist < d["cast_from"] or dist > d["cast_to"] or not visible(i):
			return
		cast_n[i] += 1
		cast_t[i] = 0.0
		if not _forest_throws(kd, cast_n[i]):
			# an area's place is fixed when the warning appears: under her for the fairy, round itself for a wisp
			var zx: float = _hx if kd == K_FAIRY else x[i]
			var zy: float = (_hy if kd == K_FAIRY else y[i]) - Hazards.FEET
			sim.hazards.circle(0, "forest_fairy" if kd == K_FAIRY else "forest_wisp", zx, zy, d["radius"], d["warn"], 0.25, dmg[i] * d["hit"], d["name"])
	if cast_t[i] >= 0.0:
		action[i] = A_HURT if hit_stun[i] > 0.0 else A_ATTACK
	if action[i] != was:
		clock[i] = 0.0

## Whether the n-th cast throws something (else it bursts an area).
static func _forest_throws(kd: int, n: int) -> bool:
	return kd == K_SNAKE or n % (4 if kd == K_WISP else 2) == 0

## A blow of an ordinary enemy meets the hero (player_contact): only the roll and the start of a slide protect; all
## ordinary enemies together take at most Hero.BURST_SHARE of her life per window.
func _contact(sim, i: int) -> void:
	var hero: Hero = sim.hero
	sim.abilities.touch(sim, i)                # the form Wall answers every moment of contact (spell_event_touch)
	if hero.protected():
		sim.abilities.perfect(sim)             # the roll met the blow (spell_event_perfect_dodge)
		return
	if hp[i] <= 0.0 or sim.time < contact_next[i]:
		return
	var base: float = dmg[i] * (0.7 if weak_until[i] > sim.time else 1.0)     # weakened by a broken life shield
	var amount := minf(maxf(base, hero.max_hp * Hero.HURT_NORMAL), hero.burst(sim))
	if amount <= 0.0:
		return
	sim.hit_by = ids[i]                        # the shield abilities answer who strikes (fm_hit_by)
	var struck: bool = hero.receive(sim, amount, minf(Hero.HURT_NORMAL, amount / maxf(1.0, hero.max_hp)), x[i], y[i],
			"Elite im Nahkampf" if is_elite(i) else "Gegner im Nahkampf")
	sim.hit_by = 0
	if not struck:
		return
	hero.burst_left -= amount
	contact_next[i] = sim.time + Hero.CONTACT_INTERVAL

## The heavy strike of guards and elites (foe_heavy_step): it stands, aims for two thirds of the wind-up, the blade
## glints, then a cut of a tenth of a second sweeps its fan. A roll through the blow is a perfect dodge: the enemy
## staggers and the Samurai's next hit is a counter. True while the strike runs.
func _foe_heavy(sim, i: int, dt: float) -> bool:
	var hero: Hero = sim.hero
	var id := ids[i]
	var S = heavies.get(id)
	if S == null:
		fh_cd[i] -= dt
		if fh_cd[i] > 0.0 or hit_stun[i] > 0.0 or hero.hp <= 0.0 or sim.time < fh_next:
			return false
		var elite := flags[i] & F_ELITE != 0
		if elite and elites[id]["leap"] != null:
			return false
		var guardian := flags[i] & F_GUARDIAN != 0
		var r := 120.0 if guardian else (96.0 if elite else 78.0)
		if U.pdist(x[i], y[i], hero.x, hero.y) > r * 0.85 or not visible(i):
			return false
		fh_next = sim.time + FH_GAP
		fh_strikes += 1
		attack_time[i] = -1.0          # the plain blow it may have begun is dropped
		# foe_heavy_config: the guardian of a guard place, an elite, a guard of the horde
		S = {"t": 0.0, "r": r, "span": 70.0 if guardian else (65.0 if elite else 60.0), "wind": 1.0 if guardian else (0.9 if elite else 0.8),
			"cd": 5.0 if guardian else (6.0 if elite else 7.0), "mult": 1.8 if guardian else 1.6, "stagger": 0.6 if guardian else FH_STAGGER,
			"stage": 0, "dir": U.pdir(x[i], y[i], hero.x, hero.y), "x": x[i], "y": y[i], "done": false, "glint": false, "pushed": false,
			"sense": 1.0 if fh_strikes % 2 == 0 else -1.0, "elite": elite, "id": id}
		heavies[id] = S
		sim.emit({"t": "foe_wind", "x": x[i], "y": y[i], "id": id})
	S["t"] += dt
	if S["pushed"]:            # the thorns she wears push it back while its strike ends
		var q: Vector2 = sim.map.resolve(S["x"] + knock_vx[i] * dt, S["y"] + knock_vy[i] * dt, BODY_R)
		S["x"] = q.x
		S["y"] = q.y
	x[i] = S["x"]              # it stands (the pursuit moved it this step)
	y[i] = S["y"]
	var t: float = S["t"]
	var span: float = S["span"]
	var r2: float = S["r"]
	if S["stage"] == 0:
		# a long hold breaks the wind-up; the short stagger of a hit does not (so her own hits cannot cancel every strike)
		if hit_stun[i] > 0.75:
			heavies.erase(id)
			fh_cd[i] = S["cd"]
			return false
		fh_wind_t = sim.time
		if t < S["wind"] * 0.66:
			var want := U.pdir(x[i], y[i], hero.x, hero.y)
			S["dir"] += clampf(U.adiff(want, S["dir"]), -200.0 * dt, 200.0 * dt)
		if not S["glint"] and t >= S["wind"] - 0.25:
			S["glint"] = true
			sim.emit({"t": "foe_glint", "x": x[i], "y": y[i], "top": 40.0 * scale[i] * BASE_TOP[kind[i]]})
		if t >= S["wind"]:
			S["stage"] = 1
			S["t"] = 0.0
			sim.emit({"t": "foe_cut", "x": x[i], "y": y[i], "dir": S["dir"], "span": span, "r": r2, "sense": S["sense"]})
	elif S["stage"] == 1:      # the cut, 0.1 s
		var p := clampf(t / 0.1, 0.0, 1.0)
		var sense: float = S["sense"]
		var a := lerpf(sense, -sense, Heavy.ease_out(p))
		var lo := minf(sense, a)
		var hi := maxf(sense, a)
		if not S["done"]:
			var d := U.pdist(x[i], y[i] - 10.0, hero.x, hero.y - 10.0)
			var rel: float = U.adiff(U.pdir(x[i], y[i] - 10.0, hero.x, hero.y - 10.0), S["dir"]) / span
			if d <= r2 + Hero.BODY_R and rel >= lo - 0.02 and rel <= hi + 0.02:
				S["done"] = true
				# a touch like the plain blow (user 26.12.2026, by click; _contact): the form Wall answers first, and
				# whom it fells strikes no more
				var was := Vector2(knock_vx[i], knock_vy[i])
				sim.abilities.touch(sim, i)
				S["pushed"] = was != Vector2(knock_vx[i], knock_vy[i])
				sim.hit_by = id
				if hero.protected():       # the roll's protection meets the blow
					sim.abilities.perfect(sim)
					_perfect(sim, i, S["stagger"])
				elif hp[i] > 0.0:
					hero.receive(sim, maxf(1.0, float(U.gm_round(dmg[i] * S["mult"]))), Hero.HURT_HEAVY if S["elite"] else 0.0, x[i], y[i],
						"Schwerer Hieb einer Elite" if S["elite"] else "Schwerer Hieb")
				sim.hit_by = 0
		if p >= 1.0:
			if not S["done"]:
				S["done"] = true
				# rolled out of the fan just before the cut
				if sim.time - hero.roll_t <= FH_PERFECT + 0.1:
					var d2 := U.pdist(x[i], y[i] - 10.0, hero.roll_x, hero.roll_y - 10.0)
					var rel2: float = U.adiff(U.pdir(x[i], y[i] - 10.0, hero.roll_x, hero.roll_y - 10.0), S["dir"]) / span
					if d2 <= r2 + Hero.BODY_R and absf(rel2) <= 1.0:
						_perfect(sim, i, S["stagger"])
			sim.emit({"t": "foe_slam", "x": x[i] + U.ldx(r2 * 0.5, S["dir"]), "y": y[i] + U.ldy(r2 * 0.5, S["dir"])})
			S["stage"] = 2
			S["t"] = 0.0
	elif t >= FH_RECOVER:      # it stands a moment after the blow, then walks again
		heavies.erase(id)
		fh_cd[i] = S["cd"]
		return false
	action[i] = A_HEAVY
	facing[i] = S["dir"]
	return true

func _perfect(sim, i: int, stagger: float = FH_STAGGER) -> void:
	hit_stun[i] = maxf(hit_stun[i], stagger)
	own_stun[i] = maxf(own_stun[i], stagger)
	hitstop[i] = 0.15
	hitstop_x[i] = x[i]
	hitstop_y[i] = y[i]
	sim.heavy.counter_until = sim.time + Heavy.COUNTER_WINDOW
	sim.perfect_dodges += 1
	sim.emit({"t": "perfect_dodge", "x": sim.hero.x, "y": sim.hero.y, "ex": x[i], "ey": y[i]})

## The traits of an elite that act over time: it calls others, it leaves a trail of frost.
func _traits(sim, i: int, E: Dictionary, dt: float) -> void:
	var tr: Array = E["traits"]
	if tr.has("caller") and E["called"] < CALL_MAX:
		E["call_t"] -= dt
		if E["call_t"] <= 0.0 and U.pdist(x[i], y[i], sim.hero.x, sim.hero.y) < CALL_RANGE:
			E["call_t"] = CALL_EVERY
			for n in CALL_N:
				var a: float = n * 360.0 / CALL_N + E["called"] * 29.0
				var cx := x[i] + U.ldx(34.0, a)
				var cy := y[i] + U.ldy(34.0, a)
				if sim.map.spawn_ok(cx, cy):
					spawn_base(sim, cx, cy, "")
					E["called"] += 1
			sim.emit({"t": "elite_call", "x": x[i], "y": y[i]})
	if tr.has("frost"):
		E["frost_t"] -= dt
		if E["frost_t"] <= 0.0:
			E["frost_t"] = FROST_EVERY
			sim.hazards.circle(0, "frost", x[i], y[i] - Hazards.FEET, FROST_RADIUS, FROST_WARNING, FROST_ACTIVE, dmg[i] * FROST_DAMAGE, "Frostspur einer Elite",
				{"floor": 0.0, "hit_once": false, "interval": 0.5, "el": 1})

## Traits, the attack of its figure and the leap of an elite (elite_step). True while it leaps.
func _elite(sim, i: int, dt: float) -> bool:
	var hero: Hero = sim.hero
	var E: Dictionary = elites[ids[i]]
	_traits(sim, i, E, dt)
	var L = E["leap"]
	if L == null:
		# the attack of its figure, larger and several times (elite_bp_step had rows of shots here)
		E["bp_t"] -= dt
		if E["bp_t"] <= 0.0:
			E["bp_t"] = 0.5
			if sim.foes.elite(sim, i):
				E["bp_t"] = FoeAttacks.ELITE_REST
				return true
	else:
		var was: float = L["t"]
		L["t"] += dt
		var p := clampf(L["t"] / LEAP_FLIGHT, 0.0, 1.0)       # t below 0: the wind-up, it stands
		if was < 0.0 and L["t"] >= 0.0:
			sim.emit({"t": "elite_jump", "x": x[i], "y": y[i]})
		x[i] = lerpf(L["sx"], L["tx"], p)
		y[i] = lerpf(L["sy"], L["ty"], p)
		lift[i] = sin(PI * p) * 56.0
		if p >= 1.0:
			E["leap"] = null
			E["timer"] = LEAP_COOLDOWN
			lift[i] = 0.0
			sim.emit({"t": "elite_land", "x": x[i], "y": y[i], "r": LEAP_RADIUS})
		action[i] = A_IDLE
		return true
	if E["ability"] != "leap":
		return false
	E["timer"] -= dt
	var d := U.pdist(x[i], y[i], hero.x, hero.y)
	if E["timer"] <= 0.0 and d >= LEAP_MIN and d <= LEAP_MAX and visible(i):
		# the target is fixed when the warning appears; it first winds up where it stands
		sim.hazards.circle(0, "leap", hero.x, hero.y - Hazards.FEET, LEAP_RADIUS, LEAP_WINDUP + LEAP_FLIGHT, 0.2, dmg[i] * LEAP_DAMAGE, "Sprung einer Elite", {"floor": Hero.HURT_HEAVY})
		E["leap"] = {"sx": x[i], "sy": y[i], "tx": hero.x, "ty": hero.y, "t": -LEAP_WINDUP}
		sim.emit({"t": "elite_leap", "x": x[i], "y": y[i], "tx": hero.x, "ty": hero.y, "top": 40.0 * scale[i] * BASE_TOP[kind[i]]})
		return true
	return false
