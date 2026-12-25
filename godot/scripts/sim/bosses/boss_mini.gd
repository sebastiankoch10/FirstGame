extends BossDef
## The three minibosses of minute 5, 15 and 25 (boss_definitions, boss_mini_config, boss_mini_rotation, boss_configure,
## boss_attack_begin, boss_step and boss_navigation_step of boss_combat and atmosphere in the GameMaker version):
## Waldwaechter, Runenwaechter and Dornenhueter share this frame. Each names its attacks, its rotation per phase, its
## numbers and its size; the frame plays the rotation over and over (the name of each attack runs over it), makes every
## attack of the shared blocks (Hazards, the single shot of Shots), walks it toward her between the attacks, gives the
## later two a second phase below half their life and brings it back near her when it was left far behind. The horde
## goes on while a miniboss fights. Numbers come unchanged from GameMaker.

const TIER_HP: Array[float] = [1.0, 1.5, 2.2]   # boss_configure: the minibosses of minute 15 and 25 have more life
const PER_LEVEL := 0.06           # tough_level_factor: +6 % life per level of the heroine above the first
const CHASE := 65.0               # boss_step: its walk in the recovery, until it stands this near (body + 45)
const CHASE_NEAR := 45.0
const LANE := 430.0               # the rune guardian's rush
const RUSH := 0.3
const SEQ_EVERY := 0.34           # the thorn keeper's bursts that follow her
const CAGE_N := 8
const CAGE_R := 150.0
const WAVE_GAP := 0.28            # the second fan of the second phase
const SHOT_LIFE := 6.0            # boss_fan_pattern
const FAN_SPREAD := 14.0
const RING_COUNT := 22            # boss_ring_pattern: 22 shots round it, a wedge of +-36 degrees toward her stays open
const RING_SAFE := 36.0
const RING_SPEED := 145.0
const AUTO_EVERY := 1.6           # the forest guardian's own shot
const AUTO_SPEED := 175.0
## Its plain blows and its task (Boss-Design E6j; user 25.12.2026): near a blow of its fist, far a rift through the
## ground; both do the damage of its throw, its task that of its strike.
const FIST := {"reach": 130.0, "span": 100.0, "warn": 0.75}
const RIFT := {"long": 470.0, "wide": 46.0, "warn": 0.85}
const FAR := 850.0                # boss_navigation_config: left this far behind for 6 s it comes back near her
const FAR_DELAY := 6.0
const FAR_COOLDOWN := 12.0
const ARRIVAL := 210.0
const BLINK := 0.8                # it stands 0.8 s where it will appear, then 1.1 s more before it attacks again
const BLINK_SETTLE := 1.1

var tier := 0                     # 0, 1, 2: minute 5, 15, 25
var slot := 0                     # its place in the schedule (Bosses.SLOTS)
var bullet := 6.0                 # boss_definitions: damage of a shot, a strike and a throw
var strike := 30.0
var lob := 18.0
var rotation: Array = []          # per phase the keys of its attacks, played in a circle
var auto_shot := false            # the forest guardian also shoots at her every 1.6 s
var matter := "night"             # what its blows are made of (BossMatter)

func _init_mini() -> void:
	main = false
	intro = 1.5                   # boss_configure: it enters for 1.5 s, then attacks at once
	settle = 0.0
	transition = 1.4
	death = 1.0
	enrage_name = ""

## boss_configure: its life after the time of its encounter, its tier and the heroine's level.
func life(sim, sc: Dictionary) -> float:
	var level: int = sim.progress.level
	return base_hp * float(sim.level_hp) * (1.0 + float(sc["minute"]) * Sim.HP_PER_MINUTE) * TIER_HP[tier] * (1.0 + PER_LEVEL * maxf(0.0, level - 1.0))

## Its damage at the minute of the run (global.monster_damage_multiplier, at least the minute of its encounter).
func hurt(sim, b: Dictionary, base: float) -> float:
	var minute := maxf(sim.time / 60.0, float(b["scaling"]["minute"]))
	return base * float(sim.level_dmg) * (1.0 + minute * Sim.DMG_PER_MINUTE)

func phase_of(share: float) -> int:
	return 2 if rotation.size() > 1 and share < 0.5 else 1

func timeline(_b: Dictionary, _phase: int) -> Dictionary:
	return {"loop": 0, "steps": [{"a": "mini"}]}

func setup(_sim, b: Dictionary) -> void:
	b["mini"] = {"rot": 0, "fan_uses": 0, "fan_count": 1, "wave_left": 0, "wave_t": 0.0, "seq_left": 0, "seq_t": 0.0, "auto_t": 1.0,
		"vx": 0.0, "vy": 0.0, "far_t": 0.0, "far_cool": 0.0, "blink": -1.0, "to": Vector2.ZERO, "lane": 0.0}

func reset(sim, b: Dictionary) -> void:
	setup(sim, b)

## The next attack of its rotation (boss_step: the counter runs on through a change of phase).
func step_extra(sim, b: Dictionary, s: Dictionary) -> bool:
	if s["a"] == "strike":
		return _strike(sim, b, s["k"])
	if s["a"] == "task":
		return _task(sim, b)
	if s["a"] != "mini":
		return false
	var R: Array = rotation[clampi(int(b["phase"]), 1, rotation.size()) - 1]
	var M: Dictionary = b["mini"]
	var key: String = R[int(M["rot"]) % R.size()]
	M["rot"] = int(M["rot"]) + 1
	if key == "s":
		return _strike(sim, b)
	if key == "t":
		return _task(sim, b)
	begin(sim, b, key, -1)
	return b["state"] == "windup"

func rest(b: Dictionary) -> float:
	if b["cast_key"] == "strike":
		return 0.45
	if b["cast_key"] == "charge":
		return 1.25                   # winded after the rush: the longest window to strike it
	return 1.0 if int(b["phase"]) == 1 else 0.8

# ---------------------------------------------------------------- its blows and its task

## A plain blow without a name over it: near her its fist, else a rift that runs through the ground to her.
func _strike(sim, b: Dictionary, which: String = "") -> bool:
	var hero: Hero = sim.hero
	if hero.hp <= 0.0:
		return false
	var a := U.pdir(b["x"], b["y"], hero.x, hero.y)
	var reach: float = radius + float(FIST["reach"])
	var key := which
	if key == "":
		key = "fist" if U.pdist(b["x"], b["y"], hero.x, hero.y) < reach - 10.0 else "rift"
	b["aim"] = a
	var d := hurt(sim, b, lob)
	var o := {"hit_once": true, "mat": matter}
	if key == "fist":
		sim.hazards.cone(b["hid"], "mini_fist", b["x"], float(b["y"]) - Hazards.FEET, reach, a, FIST["span"], FIST["warn"], 0.15, d, "Hieb", o)
		return strike_now(sim, b, key, FIST["warn"], 0.15)
	var x := float(b["x"]) + U.ldx(radius * 0.6, a)
	var y := float(b["y"]) - Hazards.FEET + U.ldy(radius * 0.6, a)
	sim.hazards.line(b["hid"], "mini_rift", x, y, x + U.ldx(RIFT["long"], a), y + U.ldy(RIFT["long"], a), RIFT["wide"], RIFT["warn"], 0.2, d, "Hieb", o)
	return strike_now(sim, b, key, RIFT["warn"], 0.2)

## Its own task: each door has another.
func _task(_sim, _b: Dictionary) -> bool:
	return false

# ---------------------------------------------------------------- its attacks (boss_attack_begin)

func begin(sim, b: Dictionary, key: String, _form: int) -> void:
	if b["dying"] or index_of(key) < 0:
		return
	var hero: Hero = sim.hero
	var Z: Hazards = sim.hazards
	var M: Dictionary = b["mini"]
	var owner: int = b["hid"]
	var ph := int(b["phase"])
	var nm := label(key)
	var a := U.pdir(b["x"], b["y"], hero.x, hero.y)
	var at := Vector2(hero.x, hero.y - Hazards.FEET)
	b["aim"] = a
	var warning := 0.75
	var active := 0.0
	match key:
		"lightning":
			warning = 1.15 if ph == 1 else 1.0
			_zone(sim, b, "mini_lightning", at, 40.0, warning, 0.12, hurt(sim, b, strike), nm)
		"lob":
			warning = 1.4
			_zone(sim, b, "mini_lob", at, 68.0, 1.4, 0.12, hurt(sim, b, lob), nm)
		"charge":
			warning = 1.0 if ph == 1 else 0.85
			active = RUSH
			M["lane"] = LANE
			var h := Z.line(owner, "mini_charge", b["x"], float(b["y"]) - 12.0, float(b["x"]) + U.ldx(LANE, a), float(b["y"]) - 12.0 + U.ldy(LANE, a),
				84.0, warning, RUSH, hurt(sim, b, strike), nm, {"hit_once": true})
			h["src_x"] = b["x"]
			h["src_y"] = b["y"]
		"thorns":
			warning = 1.0
			M["seq_left"] = 2 if ph == 1 else 3
			M["seq_t"] = SEQ_EVERY
			_zone(sim, b, "mini_thorns", at, 58.0, 1.0, 0.3, hurt(sim, b, lob), nm)
		"cage":
			# a ring of bursts round her with one gap, then its middle: inside while the ring bursts, out before the
			# middle does, or out through the gap; never both at once
			var gap := int(M["rot"]) % CAGE_N
			var w := 1.35 if ph == 1 else 1.15
			warning = w + 0.8
			for k in CAGE_N:
				if k != gap:
					_zone(sim, b, "mini_thorns", at + Vector2(U.ldx(CAGE_R, k * 45.0), U.ldy(CAGE_R, k * 45.0)), 62.0, w, 0.3, hurt(sim, b, lob), nm)
			_zone(sim, b, "mini_thorns", at, 96.0, w + 0.8, 0.3, hurt(sim, b, strike), nm)
		_:                            # fan and ring: the shots gather at it while it warns
			warning = 1.0 if key == "ring" else 0.75
			M["fan_uses"] = int(M["fan_uses"]) + 1
			M["fan_count"] = mini(5, 1 + 2 * mini(2, int(M["fan_uses"]) - 1))
			if ph == 2:
				M["fan_count"] = maxi(5, int(M["fan_count"]))
	sim.bosses.windup(b, key, warning, active)
	sim.emit({"t": "boss_cast", "hid": owner, "key": key, "x": b["x"], "y": b["y"], "warning": warning})

## A round area of the miniboss (boss_zone_add): it hits once; where it was thrown from (the lob's flight).
func _zone(sim, b: Dictionary, kind: String, p: Vector2, r: float, warning: float, active: float, damage: float, nm: String) -> void:
	var q := inside(sim, p.x, p.y, 24.0)
	var h: Dictionary = sim.hazards.circle(b["hid"], kind, q.x, q.y, r, warning, active, damage, nm, {"hit_once": true})
	h["src_x"] = b["x"]
	h["src_y"] = float(b["y"]) - 20.0

func release(sim, b: Dictionary) -> void:
	var M: Dictionary = b["mini"]
	var key: String = b["cast_key"]
	if key == "fan":
		_fan(sim, b, float(b["aim"]), int(M["fan_count"]), 130.0 if int(b["phase"]) == 1 else 165.0, hurt(sim, b, bullet))
		if int(b["phase"]) == 2:
			M["wave_left"] = 1 + mini(1, maxi(0, tier - 3))
			M["wave_t"] = WAVE_GAP
	elif key == "ring":
		# boss_ring_pattern: its shots take the shot damage as written, without the multiplier of the minute
		for i in RING_COUNT:
			var ang := i * 360.0 / RING_COUNT
			if absf(U.adiff(ang, float(b["aim"]))) < RING_SAFE:
				continue
			_fan(sim, b, ang, 1, RING_SPEED, bullet)
	sim.emit({"t": "boss_release", "hid": b["hid"], "key": key, "x": b["x"], "y": b["y"]})

## boss_fan_pattern: count shots spread round dir from the height of her core.
func _fan(sim, b: Dictionary, dir: float, count: int, speed: float, damage: float) -> void:
	for i in count:
		var a := dir + (i - (count - 1) * 0.5) * FAN_SPREAD
		sim.shots.single(b["hid"], b["x"], float(b["y"]) - Hero.CORE_H, a, speed, damage, Shots.FAM_DARK, SHOT_LIFE)
	sim.emit({"t": "boss_shots", "hid": b["hid"], "x": b["x"], "y": b["y"], "fam": Shots.FAM_DARK})

# ---------------------------------------------------------------- its steps (boss_step)

func tick(sim, b: Dictionary) -> void:
	var H: Horde = sim.horde
	var i := H.index_of(b["hid"])
	var M: Dictionary = b["mini"]
	var hero: Hero = sim.hero
	var dt := U.DT
	# the later two change phase at half their life at once, whatever they do: what they had made ends
	if int(b["phase"]) == 1 and rotation.size() > 1 and i >= 0 and H.hp[i] < H.max_hp[i] * 0.5:
		_drop(sim, b)
		b["phase"] = 2
		sim.bosses.state(b, "transition", transition)
		b["cast"] = ""
		sim.emit({"t": "boss_phase", "hid": b["hid"], "phase": 2, "x": b["x"], "y": b["y"]})
		return
	if _far(sim, b, dt):
		return
	if auto_shot:
		M["auto_t"] = float(M["auto_t"]) - dt
		if float(M["auto_t"]) <= 0.0:
			_fan(sim, b, U.pdir(b["x"], b["y"], hero.x, hero.y), 1, AUTO_SPEED, hurt(sim, b, bullet))
			M["auto_t"] = AUTO_EVERY
	if int(M["seq_left"]) > 0:        # the thorn keeper: the next burst of the running sequence where she is now
		M["seq_t"] = float(M["seq_t"]) - dt
		if float(M["seq_t"]) <= 0.0:
			M["seq_left"] = int(M["seq_left"]) - 1
			M["seq_t"] = SEQ_EVERY
			_zone(sim, b, "mini_thorns", Vector2(hero.x, hero.y - Hazards.FEET), 58.0, 1.0, 0.3, hurt(sim, b, lob), label("thorns"))
	if int(M["wave_left"]) > 0:
		M["wave_t"] = float(M["wave_t"]) - dt
		if float(M["wave_t"]) <= 0.0:
			var turn := 4.0 if int(M["wave_left"]) % 2 == 0 else -4.0
			_fan(sim, b, float(b["aim"]) + turn, int(M["fan_count"]), 165.0, hurt(sim, b, bullet))
			M["wave_left"] = int(M["wave_left"]) - 1
			M["wave_t"] = WAVE_GAP

## What it made ends: its blocks and its shots in flight (boss_cleanup).
func _drop(sim, b: Dictionary) -> void:
	sim.hazards.drop_owner(b["hid"])
	sim.shots.drop_own(b["hid"])
	var M: Dictionary = b["mini"]
	M["wave_left"] = 0
	M["seq_left"] = 0

## boss_navigation_step, a technical fallback: left far behind out of sight for 6 s, it stands 0.8 s where it will
## appear near her, then takes its place there.
func _far(sim, b: Dictionary, dt: float) -> bool:
	var M: Dictionary = b["mini"]
	var hero: Hero = sim.hero
	M["far_cool"] = maxf(0.0, float(M["far_cool"]) - dt)
	if float(M["blink"]) >= 0.0:
		M["blink"] = float(M["blink"]) - dt
		if float(M["blink"]) < 0.0:
			var to: Vector2 = M["to"]
			b["x"] = to.x
			b["y"] = to.y
			M["far_cool"] = FAR_COOLDOWN
			M["far_t"] = 0.0
			sim.emit({"t": "boss_blink", "hid": b["hid"], "x": to.x, "y": to.y})
		return true
	var d := U.pdist(b["x"], b["y"], hero.x, hero.y)
	M["far_t"] = float(M["far_t"]) + dt if d > FAR else 0.0
	if float(M["far_t"]) < FAR_DELAY or float(M["far_cool"]) > 0.0:
		return false
	for k in 12:
		var a := U.pdir(hero.x, hero.y, b["x"], b["y"]) + k * 30.0
		var safe := ARRIVAL + radius
		var q := inside(sim, hero.x + U.ldx(safe, a), hero.y + U.ldy(safe, a), radius)
		if q.distance_to(Vector2(hero.x, hero.y)) < safe - 8.0 or not Form.open(sim, q.x, q.y, radius):
			continue
		_drop(sim, b)
		M["to"] = q
		M["blink"] = BLINK
		sim.bosses.state(b, "intro", BLINK + BLINK_SETTLE)
		b["cast"] = ""
		sim.emit({"t": "boss_blink_warn", "hid": b["hid"], "x": q.x, "y": q.y})
		return true
	return false

## Its walk: in the recovery toward her until it stands near; in its rush along the lane.
func move(sim, b: Dictionary) -> void:
	var hero: Hero = sim.hero
	var M: Dictionary = b["mini"]
	var dt := U.DT
	b["walk"] = false
	if b["state"] == "active" and b["cast_key"] == "charge":
		var rush := float(M["lane"]) / RUSH * dt
		_go(sim, b, float(b["x"]) + U.ldx(rush, b["aim"]), float(b["y"]) + U.ldy(rush, b["aim"]))
		b["walk"] = true
	elif b["state"] == "recovery":
		var dist := U.pdist(b["x"], b["y"], hero.x, hero.y)
		var blend := 1.0 - exp(-4.0 * dt)
		if dist > radius + CHASE_NEAR:
			var dir := U.pdir(b["x"], b["y"], hero.x, hero.y)
			# frost and shock brake its walk as in the template (boss_step), never its rush
			var i: int = sim.horde.index_of(b["hid"])
			var pace: float = CHASE * (sim.horde.pace_share(i) if i >= 0 else 1.0)
			M["vx"] = lerpf(M["vx"], U.ldx(pace, dir), blend)
			M["vy"] = lerpf(M["vy"], U.ldy(pace, dir), blend)
			_go(sim, b, float(b["x"]) + float(M["vx"]) * dt, float(b["y"]) + float(M["vy"]) * dt)
			b["walk"] = true
	if absf(hero.x - float(b["x"])) > 35.0:
		b["facing"] = -1.0 if hero.x < float(b["x"]) else 1.0

func _go(sim, b: Dictionary, x: float, y: float) -> void:
	var q := inside(sim, x, y, radius)
	q = sim.map.resolve(q.x, q.y, minf(radius, 40.0))
	b["x"] = q.x
	b["y"] = q.y

## F7 of the test: left far behind it comes back at the next step, without the wait of 6 s and its cooldown.
func test_catch(sim, b: Dictionary) -> bool:
	if U.pdist(b["x"], b["y"], sim.hero.x, sim.hero.y) <= FAR:
		return false
	b["mini"]["far_t"] = FAR_DELAY
	b["mini"]["far_cool"] = 0.0
	return true

## Where chest and orb fall: where it stood (boss_reward_once).
func reward_at(_sim, b: Dictionary) -> Vector2:
	return Vector2(b["x"], b["y"])
