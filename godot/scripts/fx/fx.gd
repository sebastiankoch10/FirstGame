class_name Fx
extends FxKit
## What the effects of the Godot version look like. The game logic reports what happened (events); this class shows it.
## Rules: "Wucht ohne Fuelle" (docs/Design/Faehigkeiten, VFX & Audio.md): brightness instead of area, most of it on
## the ground, a short peak, the world reacts, less when much happens at once.
##
## Three versions of the same blows, chosen with `version`:
##   A "Glutkern"    white-hot core, low sparks, embers; cracks glow in the stone, the water steams.
##   B "Druckwelle"  the air bends, dust and chips fly along the ground, the water sprays.
##   C "Feuerbluete" a short bloom of flame that falls back to embers.

const FIRE := Color(1.0, 0.45, 0.12)
const FIRE_HOT := Color(1.0, 0.82, 0.55)
const STEEL := Color(1.0, 0.9, 0.72)
const BALL_H := 18.0              # height of the shot over its ground point (art pixels)

var world: WorldView
var rig: CameraRig
var audio: Sfx
var version := "A"
var enabled := true
var balls := {}                   # shot id -> its lights and wakes
var _ball_pool: Array = []

func setup(s: Sim, w: WorldView, r: CameraRig, a: Sfx) -> void:
	world = w
	rig = r
	audio = a
	build(s, r.cam)
	_build_emitters()

func _build_emitters() -> void:
	var YV := GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD_Y_TO_VELOCITY
	var ZB := GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD
	var G := Vector3(0, -16.0, 0)
	var RIGID := ParticleProcessMaterial.COLLISION_RIGID
	var SPHERE := ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	var hot := ramp([[0.0, Color(1, 0.95, 0.8, 1)], [0.25, Color(1, 0.6, 0.2, 1)], [0.7, Color(0.9, 0.22, 0.05, 0.8)], [1.0, Color(0.4, 0.05, 0.0, 0.0)]])
	var steel := ramp([[0.0, Color(1, 1, 0.95, 1)], [0.4, Color(1, 0.85, 0.55, 1)], [1.0, Color(0.8, 0.4, 0.15, 0.0)]])
	var shrink := curve([[0.0, 1.0], [0.6, 0.8], [1.0, 0.0]])
	# sparks of fire: fast, low over the ground, they skip once and die
	kind("spark", 8, 26, 0.5, quad(Vector2(0.035, 0.3), "fx_add", "spark", {"intensity": 9.0, "turn": true}), YV, {
		"direction": Vector3(0, 1, 0), "spread": 78.0, "initial_velocity_min": 3.5, "initial_velocity_max": 10.0, "gravity": G,
		"damping_min": 1.0, "damping_max": 2.5, "scale_min": 0.6, "scale_max": 1.3, "scale_curve": shrink, "color_ramp": hot,
		"lifetime_randomness": 0.5, "collision_mode": RIGID, "collision_bounce": 0.38, "collision_friction": 0.25})
	# sparks of steel: a short directed spray where a blade bites
	kind("steel", 14, 9, 0.3, quad(Vector2(0.03, 0.26), "fx_add", "spark", {"intensity": 8.0, "turn": true}), YV, {
		"direction": Vector3(1, 0.35, 0), "spread": 26.0, "initial_velocity_min": 4.0, "initial_velocity_max": 11.0, "gravity": G,
		"damping_min": 2.0, "damping_max": 4.0, "scale_min": 0.5, "scale_max": 1.1, "scale_curve": shrink, "color_ramp": steel,
		"lifetime_randomness": 0.5, "collision_mode": RIGID, "collision_bounce": 0.38, "collision_friction": 0.25})
	# embers: glowing grains that settle on the ground and go out
	kind("ember", 8, 20, 0.9, quad(Vector2(0.07, 0.07), "fx_add", "soft", {"intensity": 7.0}), ZB, {
		"direction": Vector3(0, 1, 0), "spread": 85.0, "initial_velocity_min": 1.0, "initial_velocity_max": 4.5, "gravity": Vector3(0, -9.0, 0),
		"damping_min": 2.0, "damping_max": 3.5, "scale_min": 0.5, "scale_max": 1.2, "scale_curve": curve([[0.0, 1.0], [0.75, 0.9], [1.0, 0.0]]),
		"color_ramp": ramp([[0.0, Color(1, 0.8, 0.45, 1)], [0.3, Color(1, 0.42, 0.1, 1)], [1.0, Color(0.6, 0.08, 0.0, 0.0)]]),
		"lifetime_randomness": 0.4, "collision_mode": RIGID, "collision_bounce": 0.1, "collision_friction": 0.8})
	# steam: thin wisps that rise where fire meets water
	kind("steam", 6, 12, 0.9, quad(Vector2(0.42, 0.8), "fx_mix", "puff"), ZB, {
		"direction": Vector3(0, 1, 0), "spread": 28.0, "initial_velocity_min": 1.0, "initial_velocity_max": 3.2, "gravity": Vector3(0, 0.8, 0),
		"damping_min": 1.5, "damping_max": 2.5, "scale_min": 0.6, "scale_max": 1.3, "scale_curve": curve([[0.0, 0.4], [0.5, 1.0], [1.0, 1.5]]),
		"color_ramp": ramp([[0.0, Color(1.0, 0.86, 0.7, 0.0)], [0.15, Color(0.95, 0.9, 0.86, 0.2)], [0.5, Color(0.75, 0.82, 0.9, 0.12)], [1.0, Color(0.6, 0.7, 0.85, 0.0)]]),
		"angle_min": -20.0, "angle_max": 20.0, "emission_shape": SPHERE, "emission_sphere_radius": 0.75, "lifetime_randomness": 0.4}, 0.8)
	# dust: thin clouds that the pressure pushes along the ground
	kind("dust", 6, 22, 0.6, quad(Vector2(0.9, 0.9), "fx_mix", "puff"), ZB, {
		"direction": Vector3(1, 0.05, 0), "spread": 180.0, "flatness": 0.94, "initial_velocity_min": 4.5, "initial_velocity_max": 8.0, "gravity": Vector3(0, 0.3, 0),
		"damping_min": 7.0, "damping_max": 10.0, "scale_min": 0.6, "scale_max": 1.2, "scale_curve": curve([[0.0, 0.3], [0.3, 0.9], [1.0, 1.3]]),
		"color_ramp": ramp([[0.0, Color(0.75, 0.62, 0.5, 0.0)], [0.1, Color(0.6, 0.56, 0.52, 0.26)], [1.0, Color(0.42, 0.44, 0.5, 0.0)]]),
		"angle_min": 0.0, "angle_max": 360.0, "emission_shape": SPHERE, "emission_sphere_radius": 0.25, "lifetime_randomness": 0.3})
	# spray: drops thrown up from the water
	kind("spray", 8, 18, 0.5, quad(Vector2(0.03, 0.2), "fx_add", "spark", {"intensity": 2.2, "turn": true}), YV, {
		"direction": Vector3(0, 1, 0), "spread": 55.0, "initial_velocity_min": 2.5, "initial_velocity_max": 6.5, "gravity": G, "damping_min": 0.5, "damping_max": 1.5,
		"scale_min": 0.5, "scale_max": 1.0, "scale_curve": shrink,
		"color_ramp": ramp([[0.0, Color(1.0, 0.9, 0.8, 0.9)], [0.3, Color(0.7, 0.85, 1.0, 0.7)], [1.0, Color(0.5, 0.7, 1.0, 0.0)]]),
		"lifetime_randomness": 0.4, "emission_shape": SPHERE, "emission_sphere_radius": 0.3})
	# chips of stone
	kind("chips", 4, 12, 0.75, quad(Vector2(0.11, 0.11), "fx_mix", "shard"), ZB, {
		"direction": Vector3(0, 1, 0), "spread": 65.0, "initial_velocity_min": 3.0, "initial_velocity_max": 7.5, "gravity": G, "damping_min": 0.3, "damping_max": 1.0,
		"scale_min": 0.5, "scale_max": 1.3, "scale_curve": curve([[0.0, 1.0], [0.8, 1.0], [1.0, 0.0]]), "angle_min": 0.0, "angle_max": 360.0,
		"angular_velocity_min": -400.0, "angular_velocity_max": 400.0, "color": Color(0.3, 0.32, 0.38, 1.0), "lifetime_randomness": 0.3,
		"collision_mode": RIGID, "collision_bounce": 0.38, "collision_friction": 0.25})
	# flame: tongues that rise and fall back at once
	kind("flame", 5, 10, 0.36, quad(Vector2(0.7, 1.05), "fx_add", "flame", {"intensity": 1.1}), ZB, {
		"direction": Vector3(0, 1, 0), "spread": 50.0, "initial_velocity_min": 1.5, "initial_velocity_max": 5.0, "gravity": Vector3(0, 2.0, 0), "damping_min": 4.0, "damping_max": 6.0,
		"scale_min": 0.7, "scale_max": 1.4, "scale_curve": curve([[0.0, 0.3], [0.25, 1.0], [1.0, 0.25]]),
		"color_ramp": ramp([[0.0, Color(1, 0.8, 0.42, 0.9)], [0.3, Color(1, 0.45, 0.1, 0.8)], [0.7, Color(0.75, 0.14, 0.03, 0.5)], [1.0, Color(0.2, 0.02, 0.0, 0.0)]]),
		"angle_min": -32.0, "angle_max": 32.0, "emission_shape": SPHERE, "emission_sphere_radius": 0.6, "lifetime_randomness": 0.35}, 0.9)
	# smoke: what is left of a bloom of flame
	kind("smoke", 4, 6, 0.9, quad(Vector2(1.1, 1.1), "fx_mix", "puff"), ZB, {
		"direction": Vector3(0, 1, 0), "spread": 30.0, "initial_velocity_min": 0.8, "initial_velocity_max": 1.8, "gravity": Vector3(0, 0.8, 0), "damping_min": 1.0, "damping_max": 1.5,
		"scale_min": 0.8, "scale_max": 1.3, "scale_curve": curve([[0.0, 0.4], [1.0, 1.5]]),
		"color_ramp": ramp([[0.0, Color(0.1, 0.07, 0.06, 0.0)], [0.2, Color(0.1, 0.08, 0.08, 0.3)], [1.0, Color(0.12, 0.12, 0.15, 0.0)]]),
		"angle_min": 0.0, "angle_max": 360.0, "emission_shape": SPHERE, "emission_sphere_radius": 0.4}, 0.7)
	# bone dust of a fallen skeleton
	kind("bone", 10, 5, 0.5, quad(Vector2(0.7, 0.7), "fx_mix", "puff"), ZB, {
		"direction": Vector3(0, 1, 0), "spread": 70.0, "initial_velocity_min": 0.6, "initial_velocity_max": 1.8, "gravity": Vector3(0, -0.5, 0), "damping_min": 2.0, "damping_max": 3.0,
		"scale_min": 0.5, "scale_max": 0.9, "scale_curve": curve([[0.0, 0.4], [1.0, 1.2]]),
		"color_ramp": ramp([[0.0, Color(0.8, 0.76, 0.66, 0.0)], [0.15, Color(0.7, 0.68, 0.62, 0.22)], [1.0, Color(0.5, 0.52, 0.56, 0.0)]]),
		"angle_min": 0.0, "angle_max": 360.0, "emission_shape": SPHERE, "emission_sphere_radius": 0.2})
	# the wake of a shot in flight (runs as long as the shot flies)
	kind("wake", 4, 16, 0.45, quad(Vector2(0.06, 0.06), "fx_add", "soft", {"intensity": 7.0}), ZB, {
		"direction": Vector3(0, 1, 0), "spread": 180.0, "initial_velocity_min": 0.2, "initial_velocity_max": 1.0, "gravity": Vector3(0, -3.0, 0), "damping_min": 1.0, "damping_max": 2.0,
		"scale_min": 0.5, "scale_max": 1.1, "scale_curve": shrink, "color_ramp": hot, "lifetime_randomness": 0.4,
		"collision_mode": RIGID, "collision_bounce": 0.1, "collision_friction": 0.8}, -1.0)
	kind("wake_flame", 4, 22, 0.3, quad(Vector2(0.4, 0.6), "fx_add", "flame", {"intensity": 3.0}), ZB, {
		"direction": Vector3(0, 1, 0), "spread": 25.0, "initial_velocity_min": 0.3, "initial_velocity_max": 1.2, "gravity": Vector3(0, 1.5, 0), "damping_min": 2.0, "damping_max": 3.0,
		"scale_min": 0.5, "scale_max": 0.9, "scale_curve": curve([[0.0, 1.0], [1.0, 0.15]]),
		"color_ramp": ramp([[0.0, Color(1, 0.85, 0.5, 0.9)], [0.4, Color(1, 0.42, 0.1, 0.7)], [1.0, Color(0.4, 0.05, 0.0, 0.0)]]),
		"angle_min": -30.0, "angle_max": 30.0, "emission_shape": SPHERE, "emission_sphere_radius": 0.1}, -1.0)

# ---------------------------------------------------------------- what happened in the game

func handle(e: Dictionary) -> void:
	match e["t"]:
		"heavy_swing":
			audio.play("w_heavy_swing", 0.85)
			if enabled:
				_swing(e)
		"heavy_glint":
			if enabled:
				glow(U.fig3(e["x"] + U.ldx(20.0, e["dir"]), e["y"] + U.ldy(20.0, e["dir"]), 30.0), STEEL, 5.0, 0.12, 0.5, 0.11)
		"heavy_hit":
			if e["first"]:
				audio.play("w_heavy_hit", 1.0)
				rig.add_trauma(0.3 if e["finisher"] else 0.16)
			if enabled:
				_bite(e)
		"fireball_cast":
			audio.play("f_geschoss", 0.8)
			audio.play("e_fire_cast", 0.7)
			if enabled:
				var p := U.fig3(e["x"], e["y"] + 10.0, BALL_H)
				glow(p, FIRE_HOT, 5.0, 0.2, 0.6, 0.08)
				flash(p, FIRE, 4.0, 4.0, 0.16)
		"fireball_pierce":
			audio.play("e_fire_hit", 0.7)
			if enabled:
				var n := crowd("pierce")
				var p := U.fig3(e["x"], e["y"], 14.0)
				burst("spark", p, 0.35 if n < 4 else 0.18)
				glow(p, FIRE_HOT, 6.0, 0.25, 0.7, 0.07)
		"fireball_explode":
			audio.play("e_fire_big", 1.0)
			rig.add_trauma({"A": 0.3, "B": 0.5, "C": 0.36}[version])
			if enabled:
				_impact(e)
		"enemy_death":
			audio.play("enemy_death", 0.6)
			if enabled:
				var n := crowd("death")
				var p := U.to3(e["x"], e["y"], sim.map.floor_h(e["x"], e["y"]) + 12.0)
				burst("bone", p, 1.0 if n < 4 else 0.5)
				if e["kind"] == 1:
					burst("ember", p, 0.35 if n < 4 else 0.15)
				world.ripple(e["x"], e["y"], 0.35)
		"hero_hit":
			audio.play("player_hit", 0.9)
			rig.add_trauma(0.35)
		"dodge":
			if enabled:
				world.ripple(e["x"], e["y"], 0.5)
				if not sim.map.is_dry(e["x"], e["y"]):
					burst("spray", U.to3(e["x"], e["y"], sim.map.water_h), 0.4)

## The blade leaves a path of light; the fan (third hit) runs along the ground and drags water or dust with it.
func _swing(e: Dictionary) -> void:
	arc(e, STEEL, 2.6, {"A": 0.13, "B": 0.13, "C": 0.3}[version], {"A": 0.5, "B": 0.42, "C": 0.95}[version], {"A": 0.1, "B": 0.09, "C": 0.24}[version])
	if version == "B" and e["k"] == 3:
		for i in 3:
			var a: float = e["dir"] + (i - 1) * e["span"] * 0.6
			var gx: float = e["x"] + U.ldx(e["r"] * 0.8, a)
			var gy: float = e["y"] + U.ldy(e["r"] * 0.8, a)
			if sim.map.is_dry(gx, gy):
				burst("dust", U.to3(gx, gy, sim.map.floor_h(gx, gy) + 4.0), 0.3)
			else:
				burst("spray", U.to3(gx, gy, sim.map.water_h), 0.5)
				world.ripple(gx, gy, 0.5)

## A blade bites an enemy.
func _bite(e: Dictionary) -> void:
	var n := crowd("bite")
	var p := U.fig3(e["x"], e["y"], 20.0) + Vector3(0, sim.map.floor_h(e["x"], e["y"]) / U.UNITS_PER_M, 0)
	var share := 1.0 if n < 4 else 0.5
	burst("steel", p, share * {"A": 0.8, "B": 0.6, "C": 1.0}[version], e["dir"])
	if e["first"]:
		var fin: bool = e["finisher"]
		glow(p, STEEL, 4.5, 0.15, 0.7 if fin else 0.5, 0.06)
		flash(p + Vector3(0, 0.3, 0), STEEL, 5.0 if fin else 3.0, 4.5 if fin else 3.5, 0.14)
		if version == "B":
			bend(p, 1.5 if fin else 1.0, 0.6, 0.16)
	if version == "C" and n < 4:
		burst("ember", p, 0.25)

## The fireball bursts.
func _impact(e: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = e["y"]
	var dry: bool = e["dry"]
	var fh := sim.map.floor_h(x, y)
	var ground := U.to3(x, y, fh + (0.0 if dry else sim.map.water_h))
	var core := ground + Vector3(0, 0.35, 0)
	var r: float = e["radius"] / U.UNITS_PER_M
	var n := crowd("impact")
	var share := 1.0 if n < 4 else 0.5
	var lit := n < 4
	world.ripple(x, y, {"A": 1.0, "B": 1.3, "C": 0.9}[version])
	match version:
		"A":
			glow(core, Color(1, 0.9, 0.75), 9.0, 0.35, 1.1, 0.08)
			glow(core, FIRE, 1.6, 1.0, 2.2, 0.22)
			if lit:
				flash(core + Vector3(0, 0.5, 0), Color(1.0, 0.55, 0.22), 16.0, r * 4.5, 0.32)
			burst("spark", core, share)
			burst("ember", ground + Vector3(0, 0.1, 0), share)
			if dry:
				mark(x, y, r * 2.2, 7.0, 0.55, 0.15, 3.0, FIRE)
			else:
				burst("steam", ground, share * 0.8)
				burst("spray", ground, share * 0.6)
		"B":
			glow(core, Color(1, 0.9, 0.75), 8.0, 0.3, 0.9, 0.07)
			if lit:
				flash(core + Vector3(0, 0.5, 0), Color(1.0, 0.6, 0.28), 14.0, r * 4.5, 0.26)
			bend(ground, r * 2.6, 1.0, 0.26)
			burst("spark", core, share * 0.5)
			if dry:
				burst("dust", ground + Vector3(0, 0.12, 0), share)
				burst("chips", ground + Vector3(0, 0.1, 0), share)
				mark(x, y, r * 3.0, 4.0, 0.5, 0.08, 3.0, FIRE)
			else:
				burst("spray", ground, share)
				burst("spray", ground, share)
				burst("steam", ground, share * 0.5)
		"C":
			glow(core, Color(1, 0.8, 0.5), 5.0, 0.4, 1.3, 0.1)
			if lit:
				flash(core + Vector3(0, 0.7, 0), Color(1.0, 0.5, 0.18), 18.0, r * 5.0, 0.4)
			burst("flame", ground + Vector3(0, 0.25, 0), share)
			burst("ember", core, share)
			burst("ember", core, share * 0.6)
			burst("smoke", ground + Vector3(0, 0.5, 0), share)
			if dry:
				mark(x, y, r * 2.4, 2.5, 0.65, 0.1, 3.0, FIRE)
			else:
				burst("steam", ground, share)

# ---------------------------------------------------------------- every frame

func frame(dt: float) -> void:
	heat_points.clear()
	_balls()
	update(dt)

## The shots in flight: a small white-hot head, a light that travels with it, a short wake.
func _balls() -> void:
	var seen := {}
	for s in sim.fireball.shots:
		var id: int = s["id"]
		seen[id] = true
		if not balls.has(id):
			if not enabled:
				continue
			balls[id] = _ball_new()
		var gx: float = s["x"]
		var gy: float = s["y"] + 10.0
		var p := U.fig3(gx, gy, BALL_H) + Vector3(0, sim.map.floor_h(gx, gy) / U.UNITS_PER_M, 0)
		var b: Dictionary = balls[id]
		var flick := 0.9 + 0.1 * sin(time * 47.0 + id)
		var l: OmniLight3D = b["light"]
		l.position = p + Vector3(0, 0.25, 0)
		l.light_energy = {"A": 4.5, "B": 4.0, "C": 6.0}[version] * flick
		l.omni_range = {"A": 4.5, "B": 4.5, "C": 5.5}[version]
		l.visible = true
		var g: MeshInstance3D = b["glow"]
		g.position = p
		var gs: float = {"A": 0.34, "B": 0.3, "C": 0.5}[version] * flick
		g.scale = Vector3(gs, gs, gs)
		g.visible = true
		var h: MeshInstance3D = b["halo"]
		h.position = p
		var hs: float = {"A": 1.5, "B": 1.3, "C": 2.1}[version]
		h.scale = Vector3(hs, hs, hs)
		h.visible = true
		var w: GPUParticles3D = b["wake"]
		w.global_position = p
		w.emitting = true
		var wf: GPUParticles3D = b["wake_flame"]
		wf.global_position = p
		wf.emitting = version == "C"
		if version == "B":
			heat(p, 0.9, 1.0)
	for id in balls.keys():
		if not seen.has(id):
			_ball_free(balls[id])
			balls.erase(id)

func _ball_new() -> Dictionary:
	if _ball_pool.size() > 0:
		return _ball_pool.pop_back()
	var l := OmniLight3D.new()
	l.light_color = FIRE
	l.omni_attenuation = 1.5
	l.shadow_enabled = false
	l.light_specular = 0.45
	add_child(l)
	var g := new_glow()
	g.set_instance_shader_parameter("tint", Color(7.0, 5.0, 2.8, 1.0))
	var h := new_glow()
	h.set_instance_shader_parameter("tint", Color(0.9, 0.3, 0.06, 1.0))
	return {"light": l, "glow": g, "halo": h, "wake": take("wake"), "wake_flame": take("wake_flame")}

func _ball_free(b: Dictionary) -> void:
	b["light"].visible = false
	b["glow"].visible = false
	b["halo"].visible = false
	b["wake"].emitting = false
	b["wake_flame"].emitting = false
	_ball_pool.append(b)
