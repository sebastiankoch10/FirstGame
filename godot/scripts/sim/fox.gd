class_name Fox
extends RefCounted
## The Arkanistin's fox (scripts/arcanist_fox of GameMaker): drawn beside her and only shown, it has no body, deals no
## damage and is never a target. It follows her to a spot of its own 36-64 px away that changes while she stands, runs
## while it catches up, sits after 2.5 s of standing and takes part in every spell: on spells 2 and 8 it leaps to the
## target and back, on spell 3 it leaps there and draws the glyph with its tail, on 6 and 9 a long gesture at her side,
## on 1, 4, 5 and 7 a short one. The fox of her new look shows its own pose of each spell for the whole of its part
## (fox_alt_pose). It flinches when she is hit.

const SIDE := 24.0
const SEED := 11
const SPOT_MIN := 36.0
const SPOT_MAX := 64.0
const RUN_LEN := 112.0            # one run cycle in world units (step_sync spr_alt_fox_run: 224 image pixels at half size)
const SIT_AFTER := 2.5
const LEAP_H := 16.0

var x := 0.0
var y := 0.0
var z := 0.0                      # height of a leap (art pixels)
var state := "idle"
var frame := 0.0
var face := 270.0
var step_phase := 0.0
var role := ""                    # "leap", "glyph", "cast" or nothing
var role_t := 0.0
var role_dur := 0.0
var role_k := 0
var from_x := 0.0
var from_y := 0.0
var to_x := 0.0
var to_y := 0.0
var hurt := 0.0
var still := 0.0
var placed := false
var _prev_flash := 0.0
var _spot_i := 0
var _spot_t := 0.0
var _spot_hx := 0.0
var _spot_hy := 0.0

## Its part in spell k (fox_hit_role): [kind, seconds].
static func role_of(k: int) -> Array:
	if k == 2 or k == 8:
		return ["leap", 0.55]
	if k == 3:
		return ["glyph", 0.75]
	if k == 6 or k == 9:
		return ["cast", 0.7]
	return ["cast", 0.35]

## A spell begins: it lands beside the target at (tgx, tgy), not on it.
func on_spell(k: int, tgx: float, tgy: float) -> void:
	var r := role_of(k)
	role = r[0]
	role_dur = r[1]
	role_t = 0.0
	role_k = k
	from_x = x
	from_y = y
	var a := U.pdir(tgx, tgy, x, y)
	to_x = tgx + U.ldx(18.0, a)
	to_y = tgy + U.ldy(12.0, a)
	face = U.pdir(x, y, tgx, tgy)

## It stands here at once (the passages of the course: it flies out of the portal beside her).
func put(px: float, py: float, height: float, dir: float) -> void:
	placed = true
	role = ""
	x = px
	y = py
	z = height
	face = dir
	state = "run" if height > 0.0 else "idle"
	_spot_hx = px
	_spot_hy = py

func step(sim, _arcane) -> void:
	var hero: Hero = sim.hero
	var dt := U.DT
	if not placed:
		placed = true
		x = hero.x + SIDE
		y = hero.y + 4.0
		_spot_hx = hero.x
		_spot_hy = hero.y + 4.0
	if hero.hurt_flash > _prev_flash and hero.hp > 0.0:
		hurt = 0.25
	_prev_flash = hero.hurt_flash
	hurt = maxf(0.0, hurt - dt)
	z = 0.0
	if role != "":
		role_t += dt
		var u := role_t / maxf(0.01, role_dur)
		if u >= 1.0:
			role = ""
		elif role == "leap":
			# out in the first 45 %, back in the rest, both as a jump
			var o := u / 0.45 if u < 0.45 else 1.0 - (u - 0.45) / 0.55
			x = lerpf(from_x, to_x, o)
			y = lerpf(from_y, to_y, o)
			z = sin(PI * (u / 0.45 if u < 0.45 else (u - 0.45) / 0.55)) * LEAP_H
			face = U.pdir(from_x, from_y, to_x, to_y) if u < 0.45 else U.pdir(to_x, to_y, from_x, from_y)
			state = "leap"
			frame = clampf(floorf((u / 0.45 if u < 0.45 else (u - 0.45) / 0.55) * 5.0), 0.0, 4.0)
		elif role == "glyph":
			# a leap out in 40 %, then the tail draws the circle
			if u < 0.4:
				var o2 := u / 0.4
				x = lerpf(from_x, to_x, o2)
				y = lerpf(from_y, to_y, o2)
				z = sin(PI * o2) * LEAP_H
				state = "leap"
				frame = clampf(floorf(o2 * 5.0), 0.0, 4.0)
			else:
				x = to_x
				y = to_y
				state = "cast"
				frame = clampf(floorf((u - 0.4) / 0.6 * 4.0), 0.0, 3.0)
		else:
			state = "cast"
			frame = clampf(floorf(u * 4.0), 0.0, 3.0)
	if role == "":
		var s := _spot(hero.x, hero.y + 4.0)
		var d := U.pdist(x, y, s.x, s.y)
		var moving := false
		var m := 0.0
		if d > 3.0:
			m = minf(d, minf(460.0, maxf(70.0, d * 4.0)) * dt)
			var dir := U.pdir(x, y, s.x, s.y)
			x += U.ldx(m, dir)
			y += U.ldy(m, dir)
			moving = d > 10.0
			if moving:
				face = dir
		if not moving and hero.hp > 0.0:
			face = hero.facing
		var st := "hurt" if hurt > 0.0 else ("run" if moving else "idle")
		if st != state:
			state = st
			frame = 0.0
			step_phase = 0.0
		if st == "run":
			# the run advances by the ground covered: one cycle is the stride of the drawn fox
			step_phase = fposmod(step_phase + m / RUN_LEN, 1.0)
			frame = step_phase * 6.0
		elif st == "hurt":
			frame = minf(1.0, frame + 8.0 * dt)
		else:
			frame = fmod(frame + 4.0 * dt, 4.0)
	still = still + dt if role == "" and state == "idle" else 0.0

## Its pose [action, picture 0..7] (fox_alt_pose): its own pose of the spell over its whole part, a slow sit after
## 2.5 s of standing, otherwise the picture of the plain state stretched over eight.
func pose() -> Array:
	if role != "" and role_k >= 1 and role_k <= 9:
		return ["hit%d" % role_k, clampi(int(role_t / maxf(0.01, role_dur) * 8.0), 0, 7)]
	if state == "idle" and still > SIT_AFTER:
		return ["sit", mini(7, int((still - SIT_AFTER) * 8.0))]
	var n := 6.0 if state == "run" else (2.0 if state == "hurt" else (5.0 if state == "leap" else 4.0))
	return [state, clampi(int(frame / n * 8.0), 0, 7)]

## A spot of its own beside her (companion_spot): kept a few seconds while she stands, then a new one; no random
## number of the run.
func _spot(hx: float, hy: float) -> Vector2:
	var walking := U.pdist(hx, hy, _spot_hx, _spot_hy) > 40.0 * U.DT
	_spot_hx = hx
	_spot_hy = hy
	if not walking:
		_spot_t -= U.DT
	if _spot_t <= 0.0:
		_spot_i += 1
		_spot_t = 2.2 + 1.6 * Form.hh(_spot_i, SEED + 3)
	var a := Form.hh(_spot_i, SEED) * 360.0
	if U.ldy(1.0, a) > 0.5:
		a = 360.0 - a
	var r := lerpf(SPOT_MIN, SPOT_MAX, Form.hh(_spot_i, SEED + 1))
	return Vector2(hx + U.ldx(r, a), hy + U.ldy(r * 0.7, a))
