class_name Fx
extends FxKit
## What the effects of the Godot version look like. The game logic reports what happened (events); this class shows it.
## Rules: "Wucht ohne Fuelle" (docs/Design/Faehigkeiten, VFX & Audio.md): brightness instead of area, most of it on
## the ground, a short peak, the world reacts, less when much happens at once.
##
## The language of all own effects is "Glutkern" (user 20.12.2026): a small white-hot core, low sparks and embers,
## and the answer of the world (cracks glow in the stone and cool, the water steams and throws soft rings).
## Bent air (bend) only shows on big hits: the finisher that closes a combo, the finale and its sword circles, the
## big explosion of the fireball from rank 6, the landing of a leaping elite and a heavy strike that hits the hero.

const FIRE := Color(1.0, 0.45, 0.12)
const FIRE_HOT := Color(1.0, 0.82, 0.55)
const STEEL := Color(1.0, 0.9, 0.72)
const BALL_H := 18.0              # height of the shot over its ground point (art pixels)

var world: WorldView
var rig: CameraRig
var audio: Sfx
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
	# spray: drops thrown up from the water
	kind("spray", 8, 18, 0.5, quad(Vector2(0.03, 0.2), "fx_add", "spark", {"intensity": 2.2, "turn": true}), YV, {
		"direction": Vector3(0, 1, 0), "spread": 55.0, "initial_velocity_min": 2.5, "initial_velocity_max": 6.5, "gravity": G, "damping_min": 0.5, "damping_max": 1.5,
		"scale_min": 0.5, "scale_max": 1.0, "scale_curve": shrink,
		"color_ramp": ramp([[0.0, Color(1.0, 0.9, 0.8, 0.9)], [0.3, Color(0.7, 0.85, 1.0, 0.7)], [1.0, Color(0.5, 0.7, 1.0, 0.0)]]),
		"lifetime_randomness": 0.4, "emission_shape": SPHERE, "emission_sphere_radius": 0.3})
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

# ---------------------------------------------------------------- what happened in the game

const HOSTILE := Color(1.0, 0.3, 0.14)
const GOLDEN := Color(1.0, 0.8, 0.4)
const PALE := Color(0.75, 0.88, 1.0)
const KIND_COL := [Color(0.9, 0.86, 0.75), Color(0.9, 0.86, 0.75), Color(0.9, 0.86, 0.75), Color(0.55, 1.0, 0.4), Color(0.5, 0.9, 0.3),
	Color(0.75, 0.5, 1.0), Color(0.75, 0.5, 1.0)]
const FAM_COL := [Color(1.0, 0.25, 0.16), Color(0.4, 1.0, 0.3), Color(0.7, 0.42, 1.0), Color(1.0, 0.2, 0.5)]

func _fig(x: float, y: float, h_px: float) -> Vector3:
	return U.fig3(x, y, h_px) + Vector3(0, sim.map.floor_h(x, y) / U.UNITS_PER_M, 0)

func _wet(x: float, y: float, strength: float, spray: float = 0.0) -> void:
	world.ripple(x, y, strength)
	if spray > 0.0 and not sim.map.is_dry(x, y):
		burst("spray", U.to3(x, y, sim.map.water_h), spray)

func handle(e: Dictionary) -> void:
	match e["t"]:
		"heavy_swing":
			audio.play("w_heavy_swing", 0.85)
			if enabled:
				_swing(e)
		"heavy_glint":
			if enabled:
				glow(_fig(e["x"] + U.ldx(20.0, e["dir"]), e["y"] + U.ldy(20.0, e["dir"]), 30.0), STEEL, 5.0, 0.12, 0.5, 0.11)
		"heavy_charge":
			# the finale gathers: the blade flashes faster and faster, its light grows
			var q: float = e["q"]
			audio.play("w_heavy_ring", 0.3 + 0.4 * q)
			if enabled:
				var p := _fig(e["x"] + U.ldx(16.0, e["dir"]), e["y"] + U.ldy(16.0, e["dir"]), 34.0)
				glow(p, STEEL, 3.0 + 4.0 * q, 0.1, 0.35 + 0.5 * q, 0.1)
				flash(p, STEEL, 1.5 + 5.0 * q, 3.0 + 3.0 * q, 0.14)
		"heavy_hit":
			if e["first"]:
				audio.play("w_heavy_hit", 1.0)
				if e["finisher"]:
					audio.play("w_heavy_ring", 0.8)
				rig.add_trauma(0.5 if e["k"] == 9 else (0.3 if e["finisher"] else 0.16))
			if enabled:
				_bite(e)
		"charge":
			audio.play("spell_upgrade", 0.7)
			if enabled:
				glow(_fig(sim.hero.x, sim.hero.y, 30.0), GOLDEN, 4.0, 0.2, 0.9, 0.16)
		"sword_circle":
			audio.play("w_heavy_swing", 0.9)
			audio.play("w_heavy_ring", 0.6)
			rig.add_trauma(0.22)
			if enabled:
				ring(e["x"], e["y"], 24.0, e["r"], float(e["dur"]) / 60.0, STEEL, 3.2, 0.035)
				bend(_fig(e["x"], e["y"], 14.0), float(e["r"]) / U.UNITS_PER_M, 0.5, float(e["dur"]) / 60.0)
				flash(_fig(e["x"], e["y"], 30.0), STEEL, 6.0, 9.0, 0.3)
				world.ripple(e["x"], e["y"], 0.8)
		"circle_hit":
			if enabled and crowd("circle") < 6:
				burst("steel", _fig(e["x"], e["y"], 20.0), 0.4, U.pdir(sim.hero.x, sim.hero.y, e["x"], e["y"]))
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
			rig.add_trauma(0.42 if e["big"] else 0.3)
			if enabled:
				_impact(e)
		"enemy_death":
			audio.play("k_elite" if e["elite"] else "enemy_death", 0.9 if e["elite"] else 0.6)
			if e["elite"]:
				rig.add_trauma(0.45)
			if enabled:
				var n := crowd("death")
				var p := U.to3(e["x"], e["y"], sim.map.floor_h(e["x"], e["y"]) + 12.0)
				var who: int = e["who"]
				if who <= Horde.K_GUARD or who == Horde.K_SNAKE:
					burst("bone", p, 1.0 if n < 4 else 0.5)
				elif n < 6:
					glow(p + Vector3(0, 0.3, 0), KIND_COL[who], 3.5, 0.3, 1.0, 0.18)
				if e["kind"] == 1:
					burst("ember", p, 0.35 if n < 4 else 0.15)
				if e["elite"]:
					glow(p + Vector3(0, 0.4, 0), GOLDEN, 7.0, 0.4, 1.8, 0.2)
					flash(p + Vector3(0, 0.6, 0), GOLDEN, 9.0, 8.0, 0.35)
					burst("spark", p, 0.8)
					ring(e["x"], e["y"], 10.0, 150.0, 0.35, GOLDEN, 2.5, 0.05)
				world.ripple(e["x"], e["y"], 0.35)
		"enemy_swept":
			if enabled and crowd("swept") < 8:
				burst("bone", U.to3(e["x"], e["y"], sim.map.floor_h(e["x"], e["y"]) + 12.0), 0.6)
		"enemy_swing":
			if enabled and crowd("eswing") < 5:
				glow(_fig(e["x"] + U.ldx(22.0, e["dir"]), e["y"] + U.ldy(22.0, e["dir"]), 22.0), KIND_COL[e["who"]], 2.2, 0.12, 0.42, 0.09)
		"hero_hit":
			audio.play("player_hit", 0.9)
			rig.add_trauma(e["shake"])
			if enabled:
				var p := _fig(e["x"], e["y"], 26.0)
				glow(p, Color(1.0, 0.25, 0.2), 4.0, 0.25, 0.8, 0.12)
				if e["share"] >= 0.2:       # a heavy strike landed: the air bends once
					bend(p, 2.2, 0.7, 0.2)
					flash(p, Color(1.0, 0.3, 0.2), 6.0, 5.0, 0.2)
		"perfect_dodge":
			audio.play("heavy_counter", 1.0)
			rig.add_trauma(0.12)
			if enabled:
				var p := _fig(e["x"], e["y"], 28.0)
				glow(p, PALE, 6.0, 0.2, 1.3, 0.2)
				flash(p, PALE, 6.0, 5.0, 0.25)
				ring(e["x"], e["y"], 8.0, 90.0, 0.25, PALE, 2.5, 0.05)
		"dodge":
			if enabled:
				_wet(e["x"], e["y"], 0.5, 0.4)
		"jump":
			if enabled:
				_wet(e["x"], e["y"], 0.4, 0.3)
		"land":
			audio.play("f_schritt", 0.6)
			if enabled:
				_wet(e["x"], e["y"], 0.6, 0.5)
		"slide":
			if enabled:
				_wet(e["x"], e["y"], 0.6, 0.6)
		"roll_ready":
			audio.play("roll_ready", 0.35)
		"foe_wind":
			audio.play("heavy_warn", 0.7)
		"foe_glint":
			if enabled:
				glow(_fig(e["x"], e["y"], float(e["top"]) + 4.0), Color(1.0, 0.6, 0.45), 6.0, 0.14, 0.7, 0.14)
		"foe_cut":
			audio.play("w_heavy_swing", 0.7)
			if enabled:
				var s: float = e["sense"]
				arc({"x": e["x"], "y": e["y"], "dir": e["dir"], "span": e["span"], "r": float(e["r"]) + 10.0, "from": s, "to": -s, "stab": false, "secs": 0.1, "k": -1},
					HOSTILE, 2.4, 0.16, 0.5, 0.14)
		"foe_slam":
			audio.play("heavy_slam", 0.8)
			rig.add_trauma(0.14)
			if enabled:
				glow(_fig(e["x"], e["y"], 8.0), HOSTILE, 3.0, 0.3, 1.0, 0.12)
				_wet(e["x"], e["y"], 0.7, 0.5)
		"elite_leap":
			audio.play("heavy_warn", 0.9)
			if enabled:
				glow(_fig(e["x"], e["y"], float(e["top"])), HOSTILE, 5.0, 0.2, 0.9, 0.2)
		"elite_jump":
			if enabled:
				_wet(e["x"], e["y"], 0.8, 0.8)
		"elite_land":
			audio.play("heavy_slam", 1.0)
			audio.play("e_earth_big", 0.8)
			rig.add_trauma(0.4)
			if enabled:
				var p := _fig(e["x"], e["y"], 10.0)
				ring(e["x"], e["y"], 10.0, float(e["r"]) * 1.5, 0.3, HOSTILE, 3.0, 0.06)
				bend(p, float(e["r"]) * 2.0 / U.UNITS_PER_M, 0.7, 0.22)
				glow(p, Color(1.0, 0.7, 0.5), 7.0, 0.4, 1.6, 0.14)
				flash(p + Vector3(0, 0.4, 0), HOSTILE, 10.0, 7.0, 0.3)
				burst("spark", p, 0.6)
				_wet(e["x"], e["y"], 1.0, 0.9)
				if sim.map.is_dry(e["x"], e["y"]):
					mark(e["x"], e["y"], float(e["r"]) * 2.0 / U.UNITS_PER_M, 4.0, 0.5, 0.12, 2.5, HOSTILE)
		"elite_call":
			audio.play("e_dark_cast", 0.8)
			if enabled:
				ring(e["x"], e["y"], 6.0, 60.0, 0.3, Color(0.75, 0.45, 1.0), 2.4, 0.07)
		"shield_break":
			audio.play("e_ice_hit", 0.8)
			if enabled:
				ring(e["x"], e["y"], 6.0, 70.0, 0.25, PALE, 2.6, 0.06)
				glow(_fig(e["x"], e["y"], 30.0), PALE, 5.0, 0.2, 1.0, 0.14)
		"forest_burst":
			var who: int = e["who"]
			audio.play("e_wind_cast" if who == Horde.K_FAIRY else "e_dark_hit", 0.7)
			if enabled:
				var col: Color = KIND_COL[who]
				ring(e["x"], e["y"], float(e["r"]) * 0.2, e["r"], 0.22, col, 2.6, 0.07)
				glow(_fig(e["x"], e["y"], 12.0), col, 4.5, 0.3, 1.2, 0.14)
				if crowd("fburst") < 4:
					flash(_fig(e["x"], e["y"], 20.0), col, 5.0, float(e["r"]) / U.UNITS_PER_M * 2.5, 0.22)
				_wet(e["x"], e["y"], 0.6)
		"zone_on":
			if e["kind"] == "frost":
				if crowd("frost") < 3:
					audio.play("e_ice_cast", 0.35)
			elif e["kind"] == "toxic":
				audio.play("e_dark_cast", 0.6)
		"shots_charge":
			# the shooter gathers light before it fires
			if enabled and e["time"] > 0.0 and crowd("scharge") < 6:
				glow(_fig(e["x"], e["y"], Hero.CORE_H), FAM_COL[e["fam"]], 4.0, 0.7, 0.12, e["time"])
		"shots_wave":
			audio.play("e_dark_cast", 0.45)
			if enabled and crowd("swave") < 6:
				glow(_fig(e["x"], e["y"], Hero.CORE_H), FAM_COL[e["fam"]], 5.0, 0.15, 0.6, 0.09)
		"shot_hit":
			if enabled:
				glow(_fig(e["x"], e["y"], Hero.CORE_H), FAM_COL[e["fam"]], 6.0, 0.15, 0.8, 0.1)
		"shot_cut":
			if enabled:
				var p := _fig(e["x"], e["y"], Hero.CORE_H)
				burst("steel", p, 0.3, e["dir"])
				if crowd("scut") < 4:
					glow(p, STEEL, 4.0, 0.1, 0.4, 0.07)
		"xp":
			audio.play("pickup", 0.3)
		"level_up":
			audio.play("level_up", 0.9)
			if enabled:
				var p := _fig(e["x"], e["y"], 30.0)
				glow(p, GOLDEN, 7.0, 0.3, 2.0, 0.3)
				flash(p, GOLDEN, 8.0, 9.0, 0.5)
				ring(e["x"], e["y"], 10.0, 170.0, 0.45, GOLDEN, 2.6, 0.045)
		"rank_up":
			audio.play("spell_upgrade", 0.9)
		"life_lost":
			audio.play("life_lost", 1.0)
			rig.add_trauma(0.5)
		"game_over":
			audio.play("game_over", 1.0)
			rig.add_trauma(0.5)
		"revive":
			audio.play("game_start", 0.8)
			if enabled:
				var p := _fig(e["x"], e["y"], 30.0)
				ring(e["x"], e["y"], 12.0, Sim.REVIVE_CLEAR, 0.5, PALE, 3.0, 0.03)
				glow(p, PALE, 7.0, 0.3, 2.2, 0.3)
				flash(p, PALE, 9.0, 10.0, 0.5)
		"run_won":
			audio.play("level_up", 1.0)
		"pickup":
			var p := _fig(e["x"], e["y"], 26.0)
			match e["kind"]:
				"heal":
					audio.play("pickup", 0.9)
					audio.play("spell_select", 0.5)
					if enabled:
						glow(p, Color(1.0, 0.3, 0.35), 5.0, 0.4, 1.6, 0.2)
						ring(e["x"], e["y"], 8.0, 70.0, 0.35, Color(1.0, 0.35, 0.4), 2.2, 0.06)
				"bomb":
					# a big hit: the whole picture is cleared
					audio.play("e_fire_big", 1.0)
					audio.play("e_earth_big", 0.9)
					rig.add_trauma(0.6)
					if enabled:
						ring(e["x"], e["y"], 20.0, 620.0, 0.45, FIRE, 3.0, 0.03)
						bend(p, 9.0, 0.9, 0.35)
						glow(p, Color(1.0, 0.9, 0.75), 10.0, 0.5, 3.0, 0.14)
						flash(p + Vector3(0, 0.6, 0), Color(1.0, 0.55, 0.22), 18.0, 16.0, 0.4)
						burst("spark", p, 1.0)
						world.ripple(e["x"], e["y"], 1.0)
				"magnet":
					audio.play("spell_upgrade", 0.8)
					if enabled:
						glow(p, Color(0.38, 0.94, 0.9), 5.0, 0.3, 1.6, 0.25)
						ring(e["x"], e["y"], 400.0, 30.0, 0.35, Color(0.38, 0.94, 0.9), 2.0, 0.03)

## The blade leaves a path of light. The cut that ends the finale is wider and throws its light over the ground.
func _swing(e: Dictionary) -> void:
	if e["k"] == 9:
		arc(e, STEEL, 3.6, 0.2, 0.6, 0.16)
		var p := _fig(e["x"], e["y"], 24.0)
		flash(p, STEEL, 12.0, 9.0, 0.3)
		bend(p, float(e["r"]) / U.UNITS_PER_M * 1.3, 0.8, 0.22)
		world.ripple(e["x"], e["y"], 1.0)
	else:
		arc(e, STEEL, 2.6, 0.13, 0.5, 0.1)

## A blade bites an enemy. The finisher that closes a combo is a big hit: the air bends once.
func _bite(e: Dictionary) -> void:
	var n := crowd("bite")
	var p := _fig(e["x"], e["y"], 20.0)
	burst("steel", p, 0.8 if n < 4 else 0.4, e["dir"])
	if e["first"]:
		var fin: bool = e["finisher"]
		glow(p, STEEL, 4.5, 0.15, 0.7 if fin else 0.5, 0.06)
		flash(p + Vector3(0, 0.3, 0), STEEL, 5.0 if fin else 3.0, 4.5 if fin else 3.5, 0.14)
		if fin and int(e["k"]) % 3 == 0 and int(e["k"]) != 9:
			bend(p, 1.5, 0.6, 0.16)
		if e["ground"] and sim.map.is_dry(e["x"], e["y"]) and n < 3:
			mark(e["x"], e["y"], 1.6, 2.5, 0.3, 0.08, 1.8, STEEL)

## The fireball bursts. From rank 6 the explosion is a big hit: wider light, a ring and bent air.
func _impact(e: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = e["y"]
	var dry: bool = e["dry"]
	var big: bool = e["big"]
	var fh := sim.map.floor_h(x, y)
	var ground := U.to3(x, y, fh + (0.0 if dry else sim.map.water_h))
	var core := ground + Vector3(0, 0.35, 0)
	var r: float = e["radius"] / U.UNITS_PER_M
	var n := crowd("impact")
	var share := 1.0 if n < 4 else 0.5
	var lit := n < 4
	world.ripple(x, y, 1.0)
	glow(core, Color(1, 0.9, 0.75), 9.0, 0.35, 1.1 if not big else 1.6, 0.08)
	glow(core, FIRE, 1.6, 1.0, 2.2 if not big else r * 0.9, 0.22)
	if lit:
		flash(core + Vector3(0, 0.5, 0), Color(1.0, 0.55, 0.22), 16.0, minf(r * 4.5, 14.0), 0.32)
	burst("spark", core, share)
	burst("ember", ground + Vector3(0, 0.1, 0), share)
	if big:
		ring(x, y, float(e["radius"]) * 0.15, e["radius"], 0.3, FIRE, 2.8, 0.035)
		if lit:
			bend(core, r * 1.2, 0.7, 0.22)
	if dry:
		mark(x, y, minf(r * 2.2, 7.0), 7.0, 0.55, 0.15, 3.0, FIRE)
	else:
		burst("steam", ground, share * 0.8)
		burst("spray", ground, share * 0.6)

# ---------------------------------------------------------------- every frame

func frame(dt: float) -> void:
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
		var p := _fig(gx, gy, BALL_H)
		var b: Dictionary = balls[id]
		var flick := 0.9 + 0.1 * sin(time * 47.0 + id)
		var l: OmniLight3D = b["light"]
		l.position = p + Vector3(0, 0.25, 0)
		l.light_energy = 4.5 * flick
		l.omni_range = 4.5
		l.visible = true
		var g: MeshInstance3D = b["glow"]
		g.position = p
		var gs: float = 0.34 * flick
		g.scale = Vector3(gs, gs, gs)
		g.visible = true
		var h: MeshInstance3D = b["halo"]
		h.position = p
		var hs: float = 1.5
		h.scale = Vector3(hs, hs, hs)
		h.visible = true
		var w: GPUParticles3D = b["wake"]
		w.global_position = p
		w.emitting = true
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
	return {"light": l, "glow": g, "halo": h, "wake": take("wake")}

func _ball_free(b: Dictionary) -> void:
	b["light"].visible = false
	b["glow"].visible = false
	b["halo"].visible = false
	b["wake"].emitting = false
	_ball_pool.append(b)
