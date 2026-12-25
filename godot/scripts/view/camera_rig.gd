class_name CameraRig
extends Node3D
## The camera of the GameMaker version: field of view 28 degrees, looking down at 52 degrees from 22.6 m, so the
## picture shows 960 x 540 world units around its target. Shake as in K76: trauma squared, at most 10 world units.
## Since 24.12.2026 (world rule, user) it stands back for a while at a vista (pull); in a fight and with a boss it stays
## on the heroine at this distance (user 25.12.2026).

const SHAKE_UNITS := 10.0
const SHAKE_DECAY := 1.8
const PULL_MAX := 0.34          # how much farther it stands at a full pull
const PULL_IN := 2.2            # how fast it goes back (per second, eased), and how fast it returns
const PULL_OUT := 1.2

var cam := Camera3D.new()
var target := Vector3.ZERO
var trauma := 0.0
var rng := RandomNumberGenerator.new()
var _t := 0.0

var kicks := 0                  # shakes asked for (also when the setting adds none): measuring the five rules
var pull := 0.0                 # 0..1 how far it stands back now
var pull_want := 0.0            # where the scene wants it (main.gd: vistas)

func _init() -> void:
	cam.fov = U.CAM_FOV
	cam.near = 1.0
	cam.far = 140.0
	cam.current = true
	add_child(cam)
	rng.seed = 11

func snap(p: Vector3) -> void:
	target = p
	pull = 0.0
	pull_want = 0.0
	_place(0.0)

## One frame of the pull towards what the scene wants: back fast, home slowly.
func ease_pull(dt: float) -> void:
	pull = lerpf(pull, clampf(pull_want, 0.0, 1.0), 1.0 - exp(-dt * (PULL_IN if pull_want > pull else PULL_OUT)))

## The distance of the camera as a factor of the usual one.
func wide() -> float:
	return 1.0 + PULL_MAX * pull

func follow(p: Vector3, dt: float) -> void:
	target = target.lerp(p, 1.0 - exp(-dt * 9.0))
	_place(dt)

## Nothing she does herself shakes the picture (user 23.12.2026): no weapon, ability, reaction or discharge calls
## this, only what strikes her, bosses, elites and the bomb.
## Shake (gf_shake_add): the setting Aus adds none, Schwach shakes with half the amplitude (Settings.shake_k).
func add_trauma(a: float) -> void:
	kicks += 1
	if Settings.shake_k() <= 0.0:
		return
	trauma = minf(1.0, trauma + a)

func _place(dt: float) -> void:
	trauma = maxf(0.0, trauma - SHAKE_DECAY * dt)
	_t += dt
	var pitch := deg_to_rad(U.CAM_PITCH)
	ease_pull(dt)
	var dist := U.CAM_DIST / U.UNITS_PER_M * wide()
	cam.position = target + Vector3(0.0, sin(pitch) * dist, cos(pitch) * dist)
	cam.look_at(target, Vector3.UP)
	if trauma > 0.0:
		var a := SHAKE_UNITS / U.UNITS_PER_M * trauma * trauma * Settings.shake_k()
		cam.position += cam.global_transform.basis.x * rng.randf_range(-a, a) + cam.global_transform.basis.y * rng.randf_range(-a, a)

## The ground point (height h metres) under a place of the picture, in world units of the game logic.
func ground_point(screen: Vector2, h: float = 0.0) -> Vector2:
	var from := cam.project_ray_origin(screen)
	var dir := cam.project_ray_normal(screen)
	if absf(dir.y) < 0.0001:
		return Vector2(target.x * U.UNITS_PER_M + U.WORLD_HALF, target.z * U.UNITS_PER_M + U.WORLD_HALF)
	var p := from + dir * ((h - from.y) / dir.y)
	return Vector2(p.x * U.UNITS_PER_M + U.WORLD_HALF, p.z * U.UNITS_PER_M + U.WORLD_HALF)
