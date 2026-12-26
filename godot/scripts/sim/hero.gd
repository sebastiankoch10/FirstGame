class_name Hero
extends RefCounted
## The hero: values, movement and the way she takes damage as in GameMaker (reset_round, movement_config,
## movement_step, player_contact, player_receive_damage, level_growth). The class sets life, pace and power
## (set_class); everything else is the same for the Samurai and the Arkanistin.

const MOVE_SPEED := 3.4           # world units per step (the Samurai's; move_speed holds her class's)
const MAX_HP := 104.0
const POWER := 2.0
## life, pace (world units per step) and power of each class (ObjectPlayer Create: "Samurai", "Mage")
const CLASSES := {"samurai": [104.0, 3.4, 2.0], "mage": [85.0, 2.8, 4.0]}
const BODY_R := 10.0
const PICKUP_R := 96.0
const CORE_H := 34.0              # the height of her breast; the plane of the shots lies this far north of their ground (Shots)
# movement_config
const JUMP_DURATION := 0.66
const JUMP_HEIGHT := 68.0
const DIVE_FROM := 0.20
const DIVE_TO := 0.85
const DIVE_DURATION := 0.10
const SLIDE_DURATION := 0.30
const SLIDE_DISTANCE := 135.0
const SLIDE_SPEED := 9.0
const SLIDE_IFRAMES := 0.16
const SLIDE_RECOVERY := 0.65
const DODGE_DURATION := 0.16
const DODGE_COOLDOWN := 1.1
const DODGE_SPEED := 510.0        # world units per second
const LANDING_RECOVERY := 0.20
const INPUT_BUFFER := 0.15
const HURT_BLINK := 0.6
# hurt_config: the least share of her life a hit takes
const HURT_NORMAL := 0.07
const HURT_BULLET := 0.10
const HURT_HEAVY := 0.25
const HURT_BOSS := 0.20           # a single blow of a boss (hurt_config().boss_strike)
const BOSS_MOST := 0.90           # and the most of her life they take within BOSS_WINDOW: only the Vernichtungsangriff
const BOSS_WINDOW := 0.3          # kills at once (user, click 26.12.2026); two blows in one moment count as one
# loot_config: ordinary enemies together take at most this share of her life per window
const CONTACT_INTERVAL := 0.65
const BURST_SHARE := 0.3
const BURST_WINDOW := 0.5
# level_growth_step: every level above the first
const GROW_POWER := 0.15
const GROW_HP := 1.2
const GROW_HASTE := 0.003

enum {GROUNDED, RISING, FALLING, DIVING, SLIDING}

var klass := "samurai"
var base_hp := MAX_HP
var move_speed := MOVE_SPEED
var base_power := POWER
var x := 0.0
var y := 0.0
var hp := MAX_HP
var max_hp := MAX_HP
var power := POWER
var haste := 0.0
var spell_area := 1.0             # areas of abilities and weapon (apply_passives: equipment, later the talents; Sim.refresh_stats)
var spell_cdr := 1.0              # factor on the cooldowns of the abilities, at least 0.6
# what the talents give (Sim.refresh_stats, talent_equipment_apply): set together, read where they act
var level_n := 0                  # hero level - 1 (level_growth)
var t_hp := 0.0                   # extra life of the talents
var t_hp_more := 0.0              # its factor (keystone)
var t_power := 0.0
var t_haste := 0.0
var move_mult := 1.0              # pace of the talents (move_pct, keystone)
var bless_haste := 0.0            # the blessing of an altar (Places): attack tempo and pace while it lasts
var bless_move := 0.0
var pickup_r := PICKUP_R          # radius that pulls particles (pickup_radius)
var armor := 0.0                  # flat off every hit (armor_flat)
var dr := 0.0                     # share off every hit, at most 0.6 (damage_reduction)
var more_dr := 0.0                # a further share off, past the limit (keystone)
var no_defense := false           # armour and reduction do nothing (keystone)
var after_hit_dr := 0.0           # share off for 2 s after a hit (notable)
var last_hurt_t := -10.0
var dodge_cd := DODGE_COOLDOWN    # seconds until the roll is ready again (at least 0.6)
var dodge_mult := 1.0             # roll distance (dodge_pct)
var jump_mult := 1.0              # jump width (jump_pct)
var land_mult := 1.0              # recovery after landing and roll (land_pct)
var regen := 0.0                  # life per second (regen_rate)
var regen_clock := 0.0
var heal_mult := 1.0              # factor on every heal (keystone)
var last_taken := 0.0             # what the last hit took of her life
var crit := 0.0                   # chance of a critical hit (crit_chance)
var crit_dmg := 1.6               # its factor (crit_damage)
var execute := 0.0                # more damage on normal enemies under 30 % life (Hinrichtung)
var dmg_more := 1.0               # factor on every hit (keystone)
var rush_pct := 0.0               # pace for 2 s after a roll (Windschritt)
var rush_until := -10.0
var despair := false              # Notwehr: under 35 % life faster, cooldowns twice as fast
var cd_speed := 0.0               # cooldowns of the abilities run this much faster (keystone)
var last_stand := false           # Ueberlebenswille: once per run a lethal hit leaves 1 life
var last_stand_used := false
var roll_strike := 0.0            # the next weapon hit after a roll (Schattenschritt)
var roll_strike_until := -10.0
var kill_heal := 0.0              # every 25th fallen enemy heals this share of her life (Siegeszug)
var facing := 270.0
var moving := false
var travel := 0.0                 # distance walked: the run cycle follows it
var motion := GROUNDED
var jump_time := 0.0
var jump_height := 0.0
var jump_direction := 0.0
var jump_second_used := false
var dive_time := 0.0
var dive_direction := 0.0
var dive_start_height := 0.0
var slide_timer := 0.0
var slide_remaining := 0.0
var slide_speed := 0.0
var slide_direction := 0.0
var slide_iframe := 0.0
var dodge_timer := 0.0
var dodge_cooldown := 0.0
var dodge_direction := 0.0
var dodge_buffer := 0.0
var jump_buffer := 0.0
var dodge_was_ready := true
var mobility_cooldown := 0.0
var guard_time := 0.0             # seconds without damage after a lost life
var hurt_blink := 0.0
var hurt_flash := 0.0
var roll_t := -10.0               # when and where the last roll began (perfect dodge of a heavy strike)
var roll_x := 0.0
var roll_y := 0.0
var burst_until := -10.0
var burst_left := 0.0
var blows: Array[Array] = []       # the blows of bosses within the last BOSS_WINDOW: [moment, life taken]
var bullet_guard_until := -10.0   # after a shot hit further shots fly through for half a second
var hp_trail := MAX_HP            # the gold trail of the life globe
# set by the heavy hits
var attack_timer := 0
var attack_direction := 270.0
var attack_sheet := 1
# what the areas of the bosses leave on her (bv2_player_status, bv2_status_step)
var drag := 1.0                  # her pace where the ground of a Zwischenlevel is gone (Unleashed)
var root_time := 0.0
var poison_time := 0.0
var poison_dps := 0.0
var poison_tick := 0.0

## Takes the values of a class ("samurai" or "mage") at the start of a run.
func set_class(name: String) -> void:
	var c: Array = CLASSES[name]
	klass = name
	base_hp = c[0]
	move_speed = c[1]
	base_power = c[2]
	max_hp = base_hp
	hp = base_hp
	hp_trail = base_hp
	power = base_power
	recompute()
	hp = max_hp
	hp_trail = hp

## She stands: no jump, roll, slide or blow under way (the passages of the course).
func rest() -> void:
	motion = GROUNDED
	jump_height = 0.0
	jump_time = 0.0
	dodge_timer = 0.0
	slide_timer = 0.0
	dodge_buffer = 0.0
	jump_buffer = 0.0
	attack_timer = 0
	hurt_flash = 0.0
	moving = false

func airborne() -> bool:
	return motion == RISING or motion == FALLING or motion == DIVING

## Her pace from the talents (talent_equipment_apply, spell_move_factor): their factor, the blessing of an altar,
## Windschritt for 2 s after a roll, Notwehr under 35 % life.
func pace_factor(sim) -> float:
	var k := move_mult * (1.0 + bless_move)
	if rush_pct > 0.0 and sim.time < rush_until:
		k *= 1.0 + rush_pct
	if desperate():
		k *= 1.2
	return k

func desperate() -> bool:
	return despair and hp < max_hp * 0.35

## The regeneration of the talents (spell_passive_step): once a second.
func _regen(sim, dt: float) -> void:
	regen_clock += dt
	if regen_clock >= 1.0:
		regen_clock -= 1.0
		if regen > 0.0 and hp > 0.0 and hp < max_hp:
			heal(sim, regen)

## A heal of the talents (regeneration, Kriegeratem, Siegeszug): the factor of the talents, never past her life.
func heal(sim, amount: float) -> float:
	var h := clampf(amount * heal_mult, 0.0, max_hp - hp)
	if h > 0.0:
		hp += h
		sim.healed += h
		sim.emit({"t": "talent_heal", "x": x, "y": y, "amount": h})
	return h

## Only the roll and the start of a slide protect (player_protected_from); a jump does not.
func protected() -> bool:
	return dodge_timer > 0.0 or slide_iframe > 0.0

func step(sim, inp: Dictionary) -> void:
	var dt := U.DT
	var sx := x
	var sy := y
	var started := false
	hurt_blink = maxf(0.0, hurt_blink - dt)
	hurt_flash = maxf(0.0, hurt_flash - dt)
	guard_time = maxf(0.0, guard_time - dt)
	slide_iframe = maxf(0.0, slide_iframe - dt)
	mobility_cooldown = maxf(0.0, mobility_cooldown - dt)
	dodge_cooldown = maxf(0.0, dodge_cooldown - dt)
	_status(sim, dt)
	_regen(sim, dt)
	hp_trail = U.trail(hp_trail, hp, max_hp, dt)
	var ready := dodge_cooldown <= 0.0
	if ready and not dodge_was_ready:
		sim.emit({"t": "roll_ready", "x": x, "y": y})
	dodge_was_ready = ready
	var jump_press: bool = inp.get("jump", false)
	dodge_buffer = INPUT_BUFFER if inp.get("dodge", false) else maxf(0.0, dodge_buffer - dt)
	jump_buffer = INPUT_BUFFER if jump_press else maxf(0.0, jump_buffer - dt)
	var mx: float = inp.get("mx", 0.0)
	var my: float = inp.get("my", 0.0)
	moving = mx != 0.0 or my != 0.0
	var dir := U.pdir(0, 0, mx, my) if moving else facing
	var mk: float = sim.reactions.move_factor(sim) * pace_factor(sim)   # Lichtschwingen (spell_move_factor), talents
	if moving:
		facing = dir
	# on the ground the roll cuts the recovery after a landing or a slide; in the air it stays blocked
	if motion == GROUNDED and dodge_timer <= 0.0:
		if dodge_buffer > 0.0 and dodge_cooldown <= 0.0:
			dodge_buffer = 0.0
			jump_buffer = 0.0
			mobility_cooldown = 0.0
			dodge_direction = dir
			dodge_timer = DODGE_DURATION
			dodge_cooldown = dodge_cd
			roll_t = sim.time
			rush_until = sim.time + 2.0                # Windschritt (rush_time)
			if roll_strike > 0.0:
				roll_strike_until = sim.time + 2.0     # Schattenschritt
			roll_x = x
			roll_y = y
			sim.emit({"t": "dodge", "x": x, "y": y, "dir": dir})
			sim.abilities.roll(sim)            # the form Schritt acts on the roll (spell_event_roll)
		elif jump_buffer > 0.0 and mobility_cooldown <= 0.0:
			jump_buffer = 0.0
			jump_direction = dir
			motion = RISING
			jump_time = 0.0
			jump_second_used = false
			started = true
			sim.emit({"t": "jump", "x": x, "y": y})
	if dodge_timer > 0.0:
		x += U.ldx(DODGE_SPEED * dodge_mult * dt, dodge_direction)
		y += U.ldy(DODGE_SPEED * dodge_mult * dt, dodge_direction)
		dodge_timer = maxf(0.0, dodge_timer - dt)
		if dodge_timer <= 0.0:
			mobility_cooldown = maxf(mobility_cooldown, LANDING_RECOVERY * land_mult)
	elif motion == GROUNDED:
		if moving:
			var amount := move_speed * mk * clampf(inp.get("amount", 1.0), 0.0, 1.0)
			if root_time > 0.0:
				amount *= Hazards.ROOT_PACE
			amount *= drag
			x += U.ldx(amount, dir)
			y += U.ldy(amount, dir)
			_horde_block(sim, sx, sy)
	elif motion == RISING or motion == FALLING:
		var input_time := jump_time
		jump_time += dt
		if moving:
			jump_direction = dir
		var leap := move_speed * mk * 1.25 * jump_mult
		x += U.ldx(leap, jump_direction)
		y += U.ldy(leap, jump_direction)
		var p := clampf(jump_time / JUMP_DURATION, 0.0, 1.0)
		jump_height = 4.0 * JUMP_HEIGHT * p * (1.0 - p)
		motion = RISING if p < 0.5 else FALLING
		# a second press inside the window starts the dive; outside it the press costs nothing (not buffered)
		if not started and jump_press and not jump_second_used and input_time >= JUMP_DURATION * DIVE_FROM - 0.000001 and input_time <= JUMP_DURATION * DIVE_TO + 0.000001:
			jump_second_used = true
			jump_buffer = 0.0
			motion = DIVING
			dive_direction = jump_direction
			dive_time = 0.0
			dive_start_height = jump_height
		if p >= 1.0:
			jump_height = 0.0
			jump_time = 0.0
			motion = GROUNDED
			mobility_cooldown = LANDING_RECOVERY * land_mult
			sim.emit({"t": "land", "x": x, "y": y})
	elif motion == DIVING:
		dive_time += dt
		x += U.ldx(move_speed * mk * 1.5, dive_direction)
		y += U.ldy(move_speed * mk * 1.5, dive_direction)
		jump_height = lerpf(dive_start_height, 0.0, clampf(dive_time / DIVE_DURATION, 0.0, 1.0))
		if dive_time >= DIVE_DURATION:
			jump_height = 0.0
			motion = SLIDING
			slide_timer = 0.0
			slide_iframe = SLIDE_IFRAMES
			slide_remaining = SLIDE_DISTANCE
			slide_speed = SLIDE_SPEED
			slide_direction = dive_direction
			sim.emit({"t": "slide", "x": x, "y": y, "dir": slide_direction})
	elif motion == SLIDING:
		var distance := minf(slide_remaining, slide_speed)
		x += U.ldx(distance, slide_direction)
		y += U.ldy(distance, slide_direction)
		slide_remaining -= distance
		slide_speed = maxf(0.0, slide_speed - dt * 12.0)
		slide_timer += dt
		if slide_timer >= SLIDE_DURATION or slide_remaining <= 0.0 or slide_speed <= 0.0:
			motion = GROUNDED
			slide_remaining = 0.0
			slide_speed = 0.0
			mobility_cooldown = SLIDE_RECOVERY
	var ox := x
	var oy := y
	var q: Vector2 = sim.map.resolve(x, y, BODY_R)
	x = q.x
	y = q.y
	if motion == SLIDING and (absf(x - ox) > 0.01 or absf(y - oy) > 0.01):       # an obstacle ends the slide
		motion = GROUNDED
		mobility_cooldown = SLIDE_RECOVERY
	travel += U.pdist(sx, sy, x, y)
	if attack_timer > 0:
		facing = attack_direction

## Walking is blocked by the bodies of the horde (horde_block): the part of the step that leads into an enemy is
## taken away, twice over the neighbours. Roll, jump, dive and slide pass through.
func _horde_block(sim, sx: float, sy: float) -> void:
	var H: Horde = sim.horde
	var mx := x - sx
	var my := y - sy
	if mx == 0.0 and my == 0.0:
		return
	var near := PackedInt32Array()
	for i in H.count:
		if H.hp[i] > 0.0 and absf(H.x[i] - x) < 37.0 + H.body_r[i] and absf(H.y[i] - y) < 37.0 + H.body_r[i]:
			near.append(i)
	if near.is_empty():
		return
	for pass_n in 2:
		for i in near:
			var R := (BODY_R + H.body_r[i]) * 0.9
			var nx := sx + mx - H.x[i]
			var ny := sy + my - H.y[i]
			if nx * nx + ny * ny >= R * R:
				continue
			var ox := sx - H.x[i]
			var oy := sy - H.y[i]
			var od := sqrt(ox * ox + oy * oy)
			if od < 0.01:
				ox = -mx
				oy = -my
				od = maxf(0.01, sqrt(ox * ox + oy * oy))
			ox /= od
			oy /= od
			var dot := mx * ox + my * oy
			if dot < 0.0:
				mx -= dot * ox
				my -= dot * oy
	x = sx + mx
	y = sy + my

## Roots wear off; poison takes its share twice a second (bv2_status_step).
func _status(sim, dt: float) -> void:
	root_time = maxf(0.0, root_time - dt)
	if poison_time > 0.0:
		poison_time = maxf(0.0, poison_time - dt)
		poison_tick -= dt
		if poison_tick <= 0.0:
			receive(sim, poison_dps * 0.5, 0.0, x, y, "Gift", false, BOSS_MOST)      # no last push right after a great blow
			poison_tick = 0.5
	else:
		poison_dps = 0.0
		poison_tick = 0.0

## What ordinary enemies may still take in the running window (contact_burst_left).
func burst(sim) -> float:
	if sim.time >= burst_until or sim.time < burst_until - BURST_WINDOW:
		burst_until = sim.time + BURST_WINDOW
		burst_left = max_hp * BURST_SHARE
	return burst_left

## How much of limit the blows of bosses within the last BOSS_WINDOW have left.
func _blow_room(now: float, limit: float) -> float:
	while not blows.is_empty() and (float(blows[0][0]) <= now - BOSS_WINDOW or float(blows[0][0]) > now):
		blows.pop_front()
	for w in blows:
		limit -= float(w[1])
	return maxf(0.0, limit)

## Damage on her (player_receive_damage). floor: the least share of her life the hit takes. Returns whether it landed.
## Ordinary hits give no invulnerability: every attacker keeps its own pause; she only blinks.
## sure: nothing turns it aside (the Vernichtungsangriff of a boss). most: the greatest share of her life it takes
## (BOSS_MOST for every other blow of a boss, Bosses.most).
func receive(sim, amount: float, floor_share: float, from_x: float, from_y: float, src: String = "Treffer", sure: bool = false,
		most: float = INF) -> bool:
	if sim.over or hp <= 0.0 or amount <= 0.0 or sim.test_invulnerable or sim.cheat_god:
		return false
	if protected() and not sure:
		sim.abilities.perfect(sim)                            # the roll met the blow (spell_event_perfect_dodge)
		return false
	if guard_time > 0.0 and not sure:
		return false
	var raw := maxf(1.0, amount - (0.0 if no_defense else armor))                  # armor_flat
	sim.arcane.on_hurt(sim)                                   # any hit clears the flawless charges (combo_on_hit)
	var dealt: float = raw * sim.abilities.taken_factor(sim)      # Bollwerk (ab3_damage_taken)
	dealt *= (1.0 if no_defense else 1.0 - dr) * (1.0 - more_dr)                   # damage_reduction, keystone
	if after_hit_dr > 0.0 and sim.time - last_hurt_t < 2.0:
		dealt *= 1.0 - after_hit_dr                           # Zweite Haut
	if floor_share > 0.0:
		dealt = maxf(dealt, max_hp * floor_share)
	if most < INF:
		dealt = minf(dealt, _blow_room(sim.time, max_hp * most))
	var taken: float = sim.abilities.absorb(sim, dealt)       # a shield takes first what would reach her life (pv3_absorb)
	if most < INF:
		blows.append([sim.time, taken])
	hp_trail = maxf(hp_trail, hp)
	hp = maxf(0.0, hp - taken)
	last_taken = taken                                        # what this hit took (Phoenixfeder)
	sim.abilities.after_hit(sim)                              # the heal of a broken life shield (pv3_after_damage)
	if taken > 0.0:                                           # a hit the shield took whole is no hit taken
		last_hurt_t = sim.time
		sim.hits_taken += 1
		sim.last_hurt = src
	hurt_blink = HURT_BLINK
	hurt_flash = 0.2
	var share := taken / maxf(1.0, max_hp)
	if floor_share >= 0.2 or share >= 0.2:
		sim.freeze(0.05)
	sim.emit({"t": "hero_hit", "x": x, "y": y, "share": share, "shake": minf(0.6, (0.2 if floor_share > 0.0 else 0.0) + share * 1.5),
		"dir": U.pdir(from_x, from_y, x, y), "amount": taken, "blocked": dealt - taken})
	if hp <= 0.0 and last_stand and not last_stand_used:     # Ueberlebenswille: once per run
		last_stand_used = true
		hp = 1.0
		guard_time = 1.5
		sim.emit({"t": "last_stand", "x": x, "y": y})
	if hp <= 0.0:
		sim.hero_fell()
	return true

## Every level raises the base values a little (apply_passives, level_growth); more life also heals by the gain.
func apply_level(level: int) -> void:
	level_n = maxi(0, level - 1)
	recompute()

## Power, attack speed and life from her level and the talents (apply_passives, talent_equipment_apply): more life
## heals by the gain, less cuts what she has.
func recompute() -> void:
	power = base_power + level_n * GROW_POWER + t_power
	haste = level_n * GROW_HASTE + t_haste + bless_haste
	var new_max := float(roundi((base_hp + float(U.gm_round(level_n * GROW_HP)) + float(roundi(t_hp))) * (1.0 + t_hp_more)))
	new_max = maxf(1.0, new_max)
	if new_max > max_hp:
		hp = minf(new_max, hp + (new_max - max_hp))
	max_hp = new_max
	hp = minf(hp, max_hp)
