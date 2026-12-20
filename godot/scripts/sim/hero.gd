class_name Hero
extends RefCounted
## The classic Samurai: values and movement as in GameMaker (reset_round, movement_config, movement_step).
## Package 0 carries running and the roll; jump, dive and slide follow with package 2.

const MOVE_SPEED := 3.4           # world units per step
const MAX_HP := 104.0
const POWER := 2.0
const BODY_R := 10.0
const DODGE_DURATION := 0.16
const DODGE_COOLDOWN := 1.1
const DODGE_SPEED := 510.0        # world units per second
const LANDING_RECOVERY := 0.20
const INPUT_BUFFER := 0.15
const HURT_BLINK := 0.6

var x := 0.0
var y := 0.0
var hp := MAX_HP
var max_hp := MAX_HP
var power := POWER
var facing := 270.0
var moving := false
var travel := 0.0                 # distance walked: the run cycle follows it
var dodge_timer := 0.0
var dodge_cooldown := 0.0
var dodge_direction := 0.0
var dodge_buffer := 0.0
var mobility_cooldown := 0.0
var invulnerable := 0.0           # seconds
var hurt_flash := 0.0
# set by the heavy hits
var attack_timer := 0
var attack_direction := 270.0
var attack_sheet := 1
var weapon_cooldown := 0.0

func step(sim, inp: Dictionary) -> void:
	var dt := U.DT
	var sx := x
	var sy := y
	invulnerable = maxf(0.0, invulnerable - dt)
	hurt_flash = maxf(0.0, hurt_flash - dt)
	mobility_cooldown = maxf(0.0, mobility_cooldown - dt)
	dodge_cooldown = maxf(0.0, dodge_cooldown - dt)
	dodge_buffer = INPUT_BUFFER if inp.get("dodge", false) else maxf(0.0, dodge_buffer - dt)
	var mx: float = inp.get("mx", 0.0)
	var my: float = inp.get("my", 0.0)
	moving = mx != 0.0 or my != 0.0
	var dir := U.pdir(0, 0, mx, my) if moving else facing
	if moving:
		facing = dir
	if dodge_timer <= 0.0 and dodge_buffer > 0.0 and dodge_cooldown <= 0.0:
		dodge_buffer = 0.0
		mobility_cooldown = 0.0
		dodge_direction = dir
		dodge_timer = DODGE_DURATION
		dodge_cooldown = DODGE_COOLDOWN
		sim.emit({"t": "dodge", "x": x, "y": y, "dir": dir})
	if dodge_timer > 0.0:
		x += U.ldx(DODGE_SPEED * dt, dodge_direction)
		y += U.ldy(DODGE_SPEED * dt, dodge_direction)
		dodge_timer = maxf(0.0, dodge_timer - dt)
		if dodge_timer <= 0.0:
			mobility_cooldown = maxf(mobility_cooldown, LANDING_RECOVERY)
	elif moving:
		var amount := MOVE_SPEED * clampf(inp.get("amount", 1.0), 0.0, 1.0)
		x += U.ldx(amount, dir)
		y += U.ldy(amount, dir)
	var p: Vector2 = sim.map.resolve(x, y, BODY_R)
	x = p.x
	y = p.y
	travel += U.pdist(sx, sy, x, y)
	if attack_timer > 0:
		facing = attack_direction

func protected() -> bool:
	return dodge_timer > 0.0 or invulnerable > 0.0

## A hit of an enemy (player_contact): no hit while she rolls or blinks; the stage of package 0 never lets her fall.
func receive(sim, amount: float, from_x: float, from_y: float) -> bool:
	if protected():
		return false
	hp = maxf(1.0, hp - amount)
	invulnerable = HURT_BLINK
	hurt_flash = 0.18
	sim.emit({"t": "hero_hit", "x": x, "y": y, "share": amount / max_hp, "dir": U.pdir(from_x, from_y, x, y)})
	return true
