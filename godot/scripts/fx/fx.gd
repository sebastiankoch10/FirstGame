class_name Fx
extends FxKit
## What the effects of the Godot version look like. The game logic reports what happened (events); this class shows it.
## Rules: "Wucht ohne Fuelle" (docs/Design/Faehigkeiten, VFX & Audio.md): brightness instead of area, most of it on
## the ground, a short peak, the world reacts, less when much happens at once.
##
## The language of all own effects is "Glutkern" (user 20.12.2026): a small white-hot core, low sparks and embers,
## and the answer of the world (cracks glow in the stone and cool, the water steams and throws soft rings).
## Bent air (bend) only shows on big hits: the finisher that closes a combo, the finale and its sword circles, the
## big step of an ability from rank 6 (fx_abilities.gd), the landing of a leaping elite and a heavy strike that hits the hero.

const DRAGON := preload("res://scripts/sim/bosses/boss_dragon.gd")
const FIRE := Color(1.0, 0.45, 0.12)
const FIRE_HOT := Color(1.0, 0.82, 0.55)
const SOOT := Color(0.085, 0.060, 0.052, 0.44)     # the smoke of a fire: dark, so the fire in it stays the brightest
const MIRE := Color(0.36, 0.50, 0.18, 0.5)     # what the swamp breathes out
const STEEL := Color(1.0, 0.9, 0.72)
const WATER_LIGHT := Color(0.55, 0.8, 0.95)
const SWAMP_LIGHT := Color(0.58, 0.89, 0.24)   # make_color_rgb(149, 227, 60): the light of the behemoth
const TWINS_LIGHT := Color(0.73, 0.53, 1.0)    # make_color_rgb(187, 135, 255): the light of the witches' release
const ICE_LIGHT := Color(0.6, 0.85, 1.0)
const COURT_LIGHT := {"silk": Color(1.0, 0.88, 0.95), "glass": Color(1.0, 0.9, 0.72), "grave": Color(0.78, 0.74, 1.0), "ash": Color(1.0, 0.62, 0.34),
	"masks": Color(1.0, 0.8, 0.62)}   # the light of a court boss's blocks (court_impact: light_pulse)
## The light of a miniboss: the colour of its runes (hz_look_activate: the light of its lightning and of its throw).
const MINI_LIGHT := {"sentinel": Color(0.45, 1.0, 0.92), "warden": Color(0.78, 0.5, 1.0), "thornkeeper": Color(1.0, 0.6, 0.34)}
const BOLT_LIGHT := Color(0.7, 0.85, 1.0)
const COURT_ACCENT := 0.14        # court_impact: one cue of its blocks at most this often

var world: WorldView
var rig: CameraRig
var _accent := {}                 # owner -> the run's clock until its next cue may sound (court_impact)
var audio: Sfx
var enabled := true
## Measuring the five rules (tests/tools/godot/rules.py, option fx_probe=air,nolight,others): "air" puts every effect
## above the ground (more than PROBE_GROUND over the floor) on a layer of its own, which the camera then leaves out
## (figures are left as they are); "nolight" hides the lights of the effects; "others" leaves out hers (own: the
## pictures of her weapon, her abilities and their reactions), so that only the others' effects show.
var probe := ""
const PROBE_GROUND := 0.3
const PROBE_LAYER := 1 << 9                 # no other picture uses it (figures 2, water 4)
const OWN_KINDS := ["ab_", "rx_", "heavy_", "ar_", "wel_"]
const OWN := ["charge", "sword_circle", "circle_hit", "enemy_swept", "discharge", "beam_tick"]

## Is this event one of hers (her weapon, her abilities, their reactions)? For the probe "others".
static func own(t: String) -> bool:
	if OWN.has(t):
		return true
	for k in OWN_KINDS:
		if t.begins_with(k):
			return true
	return false

## Do her own pictures show? Off without effects, and under the probe "others".
func mine() -> bool:
	return enabled and not probe.contains("others")
var abilities := FxAbilities.new() # the picture of the abilities: form x element

func setup(s: Sim, w: WorldView, r: CameraRig, a: Sfx) -> void:
	world = w
	rig = r
	audio = a
	build(s, r.cam)
	_build_emitters()
	abilities.setup(self)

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
	# spray: drops thrown up from the water
	kind("spray", 8, 18, 0.5, quad(Vector2(0.03, 0.2), "fx_add", "spark", {"intensity": 2.2, "turn": true}), YV, {
		"direction": Vector3(0, 1, 0), "spread": 55.0, "initial_velocity_min": 2.5, "initial_velocity_max": 6.5, "gravity": G, "damping_min": 0.5, "damping_max": 1.5,
		"scale_min": 0.5, "scale_max": 1.0, "scale_curve": shrink,
		"color_ramp": ramp([[0.0, Color(1.0, 0.9, 0.8, 0.9)], [0.3, Color(0.7, 0.85, 1.0, 0.7)], [1.0, Color(0.5, 0.7, 1.0, 0.0)]]),
		"lifetime_randomness": 0.4, "emission_shape": SPHERE, "emission_sphere_radius": 0.3})
	# the wake of a shot in flight (runs as long as the shot flies)
	kind("wake", 4, 16, 0.45, quad(Vector2(0.06, 0.06), "fx_add", "soft", {"intensity": 7.0}), ZB, {
		"direction": Vector3(0, 1, 0), "spread": 180.0, "initial_velocity_min": 0.2, "initial_velocity_max": 1.0, "gravity": Vector3(0, -3.0, 0), "damping_min": 1.0, "damping_max": 2.0,
		"scale_min": 0.5, "scale_max": 1.1, "scale_curve": shrink, "color_ramp": hot, "lifetime_randomness": 0.4,
		"collision_mode": RIGID, "collision_bounce": 0.1, "collision_friction": 0.8}, -1.0)

# ---------------------------------------------------------------- what happened in the game

const HOSTILE := Color(1.0, 0.3, 0.14)
const GOLDEN := Color(1.0, 0.8, 0.4)
const PALE := Color(0.75, 0.88, 1.0)
const PLACE_PULSE := Color8(210, 230, 255)
const MEV_WAVE_PULSE := Color8(210, 230, 255)
const MEV_PORTAL_PULSE := Color8(190, 140, 255)
const PLACE_SOUND := {"ruin": "level_up", "altar": "spell_upgrade", "spring": "heal_cast", "shrine": "level_up", "camp": "ui_click"}
const BLADE_COL := Color(0.9, 0.86, 0.75)                                 # the blade of a skeleton
const FAM_COL := [Color(1.0, 0.25, 0.16), Color(1.0, 0.2, 0.5), Color(0.71, 0.41, 0.98), Color(0.51, 0.88, 0.83), Color(0.58, 0.89, 0.24),
	Color(1.0, 0.5, 0.16), Color(0.4, 0.75, 1.0), Color(1.0, 0.9, 0.78), Color(1.0, 0.36, 0.72), Color(1.0, 0.8, 0.42), Color(1.0, 0.42, 0.2),
	Color(0.95, 0.24, 0.4)]   # Shots.FAM_* (fire, ice, pearl, glass, star, rose and dirge since package 3)

func _fig(x: float, y: float, h_px: float) -> Vector3:
	return U.fig3(x, y, h_px) + Vector3(0, sim.map.floor_h(x, y) / U.UNITS_PER_M, 0)

## The burst of a forest creature's area: the fairy's swirl of leaves, a wisp's discharge.
func _forest_burst(e: Dictionary) -> void:
	audio.play("e_wind_hit" if e["kind"] == "forest_fairy" else "e_light_hit", 0.55)
	if not enabled or crowd("forest") >= 4:
		return
	var col: Color = WorldView.AREA_COL[e["kind"]]
	var y := float(e["y"]) + Hazards.FEET
	ring(e["x"], y, 8.0, float(e["r"]), 0.3, col, 2.4, 0.06)
	var p := _fig(e["x"], y, 14.0)
	glow(p, col, float(e["r"]) / 18.0, 0.3, 1.2, 0.18)
	burst("spark", p, 0.7)

## Water splashes, dry ground gives dust: spray and dust 0..1.
func _wet(x: float, y: float, strength: float, spray: float = 0.0, dust: float = 0.0) -> void:
	world.ripple(x, y, strength)
	if dust > 0.0 and sim.map.is_dry(x, y):
		matter.thud(_fig(x, y, 1.0), 0.8 + 2.4 * dust, dust)
	if spray > 0.0 and not sim.map.is_dry(x, y):
		burst("spray", U.to3(x, y, sim.map.water_h), spray)

func handle(e: Dictionary) -> void:
	if probe.contains("others") and own(e["t"]):
		return
	if abilities.handle(e):
		return
	match e["t"]:
		"heavy_swing":
			audio.play("w_heavy_swing", 0.85)
			if enabled:
				_swing(e)
		"weapon_orb":
			# K85: an orb goes into the socket of her weapon: its light runs over her
			audio.play("spell_upgrade", 0.9)
			if enabled:
				var So: Dictionary = abilities.look(int(e["el"]))
				var po := _fig(e["x"], e["y"], 30.0)
				glow(po, So["light"], 6.0, 0.3, 1.3, 0.22)
				burst(So["spark"], po, 0.7)
				ring(e["x"], e["y"], 10.0, 100.0, 0.38, So["main"], 2.3, 0.05)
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
			if enabled:
				_bite(e)
		"charge":
			audio.play("spell_upgrade", 0.7)
			if enabled:
				glow(_fig(sim.hero.x, sim.hero.y, 30.0), GOLDEN, 4.0, 0.2, 0.9, 0.16)
		"sword_circle":
			audio.play("w_heavy_swing", 0.9)
			audio.play("w_heavy_ring", 0.6)
			if enabled:
				var cc := _wcol(int(e.get("el", -1)))
				ring(e["x"], e["y"], 24.0, e["r"], float(e["dur"]) / 60.0, cc, 3.2, 0.035)
				bend(_fig(e["x"], e["y"], 14.0), float(e["r"]) / U.UNITS_PER_M, 0.5, float(e["dur"]) / 60.0)
				flash(_fig(e["x"], e["y"], 30.0), cc, 6.0, 9.0, 0.3)
				world.ripple(e["x"], e["y"], 0.8)
		"ar_cast", "ar_release", "ar_land", "ar_bolt_hit":
			_arcane(e)
		"circle_hit":
			if enabled and crowd("circle") < 6:
				burst(_wspark(int(e.get("el", -1))), _fig(e["x"], e["y"], 20.0), 0.4, U.pdir(sim.hero.x, sim.hero.y, e["x"], e["y"]))
		"enemy_death":
			audio.play("k_elite" if e["elite"] else "enemy_death", 0.9 if e["elite"] else 0.6)
			if enabled:
				var n := crowd("death")
				var p := U.to3(e["x"], e["y"], sim.map.floor_h(e["x"], e["y"]) + 12.0)
				if not e.get("eaten", false):
					burst("bone" if e["who"] < Horde.K_FAIRY else "spark", p, 1.0 if n < 4 else 0.5)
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
			# the Laubpavian strikes in its own pictures; the glint belongs to the blade of a skeleton
			if enabled and WorldView.horde_blade[e["who"]] and crowd("eswing") < 5:
				glow(_fig(e["x"] + U.ldx(22.0, e["dir"]), e["y"] + U.ldy(22.0, e["dir"]), 22.0), BLADE_COL, 2.2, 0.12, 0.42, 0.09)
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
			if enabled:
				var p := _fig(e["x"], e["y"], 28.0)
				glow(p, PALE, 6.0, 0.2, 1.3, 0.2)
				flash(p, PALE, 6.0, 5.0, 0.25)
				ring(e["x"], e["y"], 8.0, 90.0, 0.25, PALE, 2.5, 0.05)
		"dodge":
			if enabled:
				_wet(e["x"], e["y"], 0.5, 0.4, 0.4)
		"jump":
			if enabled:
				_wet(e["x"], e["y"], 0.4, 0.3, 0.3)
		"land":
			audio.play("f_schritt", 0.6)
			if enabled:
				_wet(e["x"], e["y"], 0.6, 0.5, 0.55)
		"slide":
			if enabled:
				_wet(e["x"], e["y"], 0.6, 0.6, 0.45)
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
				_wet(e["x"], e["y"], 0.7, 0.5, 0.7)
		"elite_leap":
			audio.play("heavy_warn", 0.9)
			if enabled:
				glow(_fig(e["x"], e["y"], float(e["top"])), HOSTILE, 5.0, 0.2, 0.9, 0.2)
		"elite_jump":
			if enabled:
				_wet(e["x"], e["y"], 0.8, 0.8, 0.7)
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
				_wet(e["x"], e["y"], 1.0, 0.9, 1.0)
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
		"boss_catch":
			_boss_catch(e)
		"boss_spawn", "boss_cast", "boss_release", "boss_phase", "boss_death", "boss_cage", "boss_lift", "boss_land", "boss_enrage", "boss_shots", "boss_blink_warn", "boss_blink":
			_boss(e)
		"boss_sfx":
			_boss_sfx(e)
		"hall_stir":
			# the hall shakes before its final boss wakes (dwp_step boss_timer: fg_sfx boss_phase)
			audio.play("boss_phase", 0.9)
			rig.add_trauma(0.2)
		"brood_rise":
			if crowd("b_brood") < 3:
				audio.play("swamp_mud", 0.5)
			if enabled:
				ring(e["x"], e["y"], 6.0, 40.0, 0.3, SWAMP_LIGHT, 1.6, 0.06)
		"brood_death":
			if crowd("b_brood") < 3:
				audio.play("swamp_spit", 0.35)
			if enabled:
				glow(_fig(e["x"], e["y"], 10.0), SWAMP_LIGHT, 3.0, 0.2, 0.7, 0.18)
		"boss_strike":
			_hydra_strike(e)
		"hz_on":
			if String(e["kind"]).begins_with("ons_"):
				_onslaught(e)
			elif int(e.get("owner", 0)) != 0:
				_boss_strike(e)
			elif e["kind"] == "frost":
				if crowd("frost") < 3:
					audio.play("e_ice_cast", 0.35)
			elif e["kind"] == "toxic":
				audio.play("e_dark_cast", 0.6)
			elif String(e["kind"]).begins_with("forest_"):
				_forest_burst(e)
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
				glow(p, PALE, 3.0, 0.3, 1.0, 0.25)
				flash(p, PALE, 4.0, 7.0, 0.5)
		"place":
			# a place of the run is explored (run_progress_explored): its cue and a pale pulse of light (light_pulse)
			if e["phase"] == "done" and PLACE_SOUND.has(e["kind"]):
				audio.play(PLACE_SOUND[e["kind"]], 0.9)
				if enabled:
					var p := _fig(e["x"], e["y"], 20.0)
					flash(p, PLACE_PULSE, 5.0, 220.0 / U.UNITS_PER_M, 0.4)
					glow(p, PLACE_PULSE, 3.0, 0.4, 2.2, 0.4)
					if e["kind"] == "spring":           # the spring heals her (fx_heal_motes)
						var h := _fig(sim.hero.x, sim.hero.y, 26.0)
						glow(h, Color8(150, 210, 255), 5.0, 0.4, 1.6, 0.25)
						ring(sim.hero.x, sim.hero.y, 8.0, 70.0, 0.35, Color8(150, 210, 255), 2.2, 0.06)
		"goal_done":
			audio.play("level_up", 0.9)
		"guardian_wake":
			audio.play("boss_phase", 0.9)        # the guard place wakes: the guardian rises (guardian_wake)
		# the events of a generated map (map_events): an arena or a wave circle wakes, a wave circle is held (a pale
		# pulse), the way down opens; while it is open overlapping violet pulses in its arch read from afar
		"mev_start":
			audio.play("boss_phase", 0.9)
		"mev_done":
			if e["kind"] == "wave":
				audio.play("level_up", 0.9)
				flash(_fig(e["x"], e["y"], 20.0), MEV_WAVE_PULSE, 4.0, 260.0 / U.UNITS_PER_M, 0.5)
		"mev_portal":
			audio.play("spell_upgrade", 0.9)
		"mev_pulse":
			flash(_fig(e["x"], e["y"], 30.0), MEV_PORTAL_PULSE, 4.5, 250.0 / U.UNITS_PER_M, 0.8)
		"stage_next":
			audio.play("boss_spawn", 0.9)
		"run_won":
			if sim.story.finale.phase == "" or not sim.story.finale.right:      # the true end stays quiet
				audio.play("level_up", 1.0)
		"tale_knock":
			audio.play("st_knock", 1.0)
		"tale_bell":
			audio.play("st_bell", 1.0)
			rig.add_trauma(0.25)
		"tale_beast":
			audio.play("dragon_wing", 0.3)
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
						matter.blast(p, 6.5, 1.1, FIRE, SOOT)
						matter.thud(_fig(e["x"], e["y"], 1.0), 9.0, 1.0)
						world.ripple(e["x"], e["y"], 1.0)
				"magnet":
					audio.play("spell_upgrade", 0.8)
					if enabled:
						glow(p, Color(0.38, 0.94, 0.9), 5.0, 0.3, 1.6, 0.25)
						ring(e["x"], e["y"], 400.0, 30.0, 0.35, Color(0.38, 0.94, 0.9), 2.0, 0.03)
				"orb":
					# an element orb: its container gets a charge (element_orb_grant plays spell_upgrade)
					var oc: Color = AbilityData.ramp(int(e["el"]))[1]
					audio.play("spell_upgrade", 0.9)
					if enabled:
						glow(p, oc, 6.0, 0.4, 1.8, 0.25)
						flash(p, oc, 7.0, 8.0, 0.35)
						ring(e["x"], e["y"], 8.0, 90.0, 0.4, oc, 2.4, 0.05)
				"chest":
					audio.play("spell_select", 0.9)
					if enabled:
						glow(p, GOLDEN, 6.0, 0.4, 1.8, 0.25)
						ring(e["x"], e["y"], 8.0, 80.0, 0.4, GOLDEN, 2.4, 0.05)
		"pickup_drop":
			if e["kind"] == "orb":
				# the orb a boss would leave falls with a ring of its element
				var dc: Color = AbilityData.ramp(int(e["el"]))[1]
				audio.play("spell_select", 0.7)
				if enabled:
					var q := _fig(e["x"], e["y"], 16.0)
					glow(q, dc, 7.0, 0.5, 2.0, 0.3)
					ring(e["x"], e["y"], 10.0, 110.0, 0.5, dc, 2.6, 0.04)
			elif e["kind"] == "chest":
				audio.play("pickup", 0.8)
		"gear_drop":
			# a find of equipment falls beside the boss's chest: a ring in the colour of its rarity
			var gc: Color = Gear.RARITY_COL[int(e["rarity"])]
			if enabled:
				ring(e["x"], e["y"], 8.0, 70.0, 0.45, gc, 2.2, 0.05)
		"gear_pick":
			# picked up (equipment_receive: chest_open, light_pulse 170 in its colour)
			var pc: Color = Gear.RARITY_COL[int(e["rarity"])]
			audio.play("chest_open", 0.9)
			if enabled:
				var gp := _fig(e["x"], e["y"], 24.0)
				flash(gp, pc, 3.0, 170.0 / U.UNITS_PER_M, 0.35)
				glow(gp, pc, 2.5, 0.3, 1.1, 0.22)
		"account_level":
			audio.play("spell_upgrade", 0.9)   # a new account level is a talent point (savegame_xp_add)
		"flawless":
			audio.play("ui_click", 0.8)
			if enabled:
				glow(_fig(sim.hero.x, sim.hero.y, 30.0), Arcane.FLAWLESS_COL, 3.0, 0.15, 0.6, 0.14)
		"flawless_lost":
			audio.play("player_hit", 0.5)
		"discharge":
			_discharge(e)
		"beam_tick":
			if enabled:
				_beam(e)
		"wel_blast", "wel_shatter", "wel_freeze", "wel_arc", "wel_soul_hit", "ar_burn", "ar_orbit", "ar_shatter", "ar_crown":
			_element(e)
		"rx_gift":
			audio.play("spell_upgrade", 0.9)
			if enabled:
				glow(_fig(sim.hero.x, sim.hero.y, 30.0), Arcane.FLAWLESS_COL, 3.0, 0.2, 1.0, 0.2)
		"element_seen":
			audio.play("ui_click", 0.7)

## Three charges of the Arkanistin discharge (combo_discharge): the Arkane Welle runs out from her as light over the
## ground with the air bending at its front; the Sternenstrahl starts with a golden flash, its blows draw it (_beam).
func _discharge(e: Dictionary) -> void:
	var el := int(e.get("el", -1))
	var S: Dictionary = abilities.look(el)
	var light: Color = S["light"]
	var p := _fig(e["x"], e["y"], 20.0)
	if e["flawless"]:
		audio.play("e_light_big", 0.9)
		audio.play("f_strahl", 0.8)
		if el >= 0:
			audio.play(S["big"], 0.8)
		if enabled:
			flash(p, Arcane.FLAWLESS_COL, 7.0, 8.0, 0.3)
			glow(p, Arcane.FLAWLESS_COL, 4.0, 0.2, 1.2, 0.25)
			if el == 1:
				# the Frostsphaere: a pale ring of frost stands around her until it shatters
				var r: float = e["r"]
				ring(e["x"], e["y"], r * 0.4, r, 0.35, light, 1.6, 0.05)
				wash(e["x"], e["y"], 24.0, r, 0.35, light, 0.5, 0.12, 0.08, float(e["dur"]) - 0.35)
			elif el == 2:
				# the Gewitterkrone: a crown of light over her
				glow(_fig(e["x"], e["y"], 64.0), light, 3.0, 0.2, 0.8, 0.5)
		return
	audio.play("f_welle", 0.9)
	audio.play("e_light_big", 0.6)
	if enabled:
		var r: float = e["r"]
		var dur: float = e["dur"]
		# a narrow front of light without a veil behind it: brightness instead of area
		wash(e["x"], e["y"], 24.0, r, dur, Arcane.CHARGE_COL if el < 0 else light, 0.9, 0.1, 0.04, 0.05)
		glow(p, S["core"], 3.0, 0.15, 0.6, 0.16)
		flash(p, light, 4.0, r / U.UNITS_PER_M, 0.25)
		bend(_fig(e["x"], e["y"], 14.0), r / U.UNITS_PER_M, 0.45, dur)

## A blow of the Sternenstrahl: a straight line of light from her staff for the length of the beam, with a pale core
## (cx_beam: its class colour 190,170,255 and 250,245,255); a new one every 0.15 s overlaps the last.
func _beam(e: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = e["y"]
	var dir: float = e["dir"]
	var len: float = e["len"]
	var a := _fig(x + U.ldx(18.0, dir), y + U.ldy(18.0, dir), 30.0)
	var b := _fig(x + U.ldx(len, dir), y + U.ldy(len, dir), 18.0)
	if int(e.get("el", -1)) == 0:
		# the Drachenatem: wider, of fire, it leaves embers along its line
		var F: Dictionary = abilities.look(0)
		bolt(a, b, F["main"], 2.4, 0.5, 0.0, 0.2)
		bolt(a, b, F["hot"], 3.0, 0.18, 0.0, 0.2)
		if crowd("beam") < 3:
			glow(a, F["hot"], 3.0, 0.12, 0.45, 0.16)
			burst(F["grain"], _fig(x + U.ldx(len * 0.6, dir), y + U.ldy(len * 0.6, dir), 10.0), 0.4, dir)
		return
	bolt(a, b, Color8(190, 170, 255), 2.6, 0.3, 0.0, 0.2)
	bolt(a, b, Color8(250, 245, 255), 3.2, 0.1, 0.0, 0.2)
	if crowd("beam") < 3:
		glow(a, Color8(250, 245, 255), 3.0, 0.1, 0.35, 0.16)

## What an element of her weapon does where it strikes (weapon_element_hit) and what it leaves of a discharge:
## small and short, in the colours of the element; the souls of darkness show where they strike.
func _element(e: Dictionary) -> void:
	var t: String = e["t"]
	var el: int = {"wel_blast": 0, "ar_burn": 0, "wel_shatter": 1, "wel_freeze": 1, "ar_shatter": 1, "wel_arc": 2, "ar_orbit": 2, "ar_crown": 2, "wel_soul_hit": 6}[t]
	var S: Dictionary = abilities.look(el)
	var core: Color = S["core"]
	var light: Color = S["light"]
	match t:
		"wel_blast":
			audio.play(S["hit"], 0.7)
			if enabled and crowd("wel_blast") < 4:
				var p := _fig(e["x"], e["y"], 16.0)
				var r: float = e["r"]
				flash(p, light, 4.0, r * 2.2 / U.UNITS_PER_M, 0.22)
				glow(p, S["hot"], 3.4, 0.2, r / U.UNITS_PER_M * 0.9, 0.18)
				burst(S["spark"], p, 0.7)
				abilities.gas(S, p, minf(r / U.UNITS_PER_M * 2.2, 3.6), 0.7, 0.8)
				wash(e["x"], e["y"], r * 0.2, r, 0.2, light, 0.9, 0.2, 0.15, 0.05)
		"wel_shatter", "ar_shatter":
			audio.play(S["hit"], 0.8 if t == "ar_shatter" else 0.5)
			if enabled and crowd(t) < 5:
				var big := t == "ar_shatter"
				var p := _fig(e["x"], e["y"], 18.0)
				burst(S["spark"], p, 1.0 if big else 0.5)
				burst(S["grain"], p, 0.8 if big else 0.4)
				abilities.gas(S, p, 2.4 if big else 1.4, 0.9, 1.0 if big else 0.7)
				flash(p, light, 5.0 if big else 2.5, (float(e["r"]) * 2.0 if big else 120.0) / U.UNITS_PER_M, 0.2)
				if big:
					ring(e["x"], e["y"], 24.0, e["r"], 0.3, light, 2.4, 0.05)
		"wel_freeze":
			if enabled and crowd("wel_freeze") < 6:
				glow(_fig(e["x"], e["y"], 20.0), light, 2.2, 0.25, 0.55, 0.3)
		"wel_arc":
			audio.play(S["hit"], 0.4)
			if enabled and crowd("wel_arc") < 6:
				bolt(_fig(e["x0"], e["y0"], 20.0), _fig(e["x1"], e["y1"], 20.0), light, 3.0, 0.12, 0.35, 0.14)
				glow(_fig(e["x1"], e["y1"], 20.0), core, 2.6, 0.1, 0.35, 0.1)
		"wel_soul_hit":
			if enabled and crowd("wel_soul") < 6:
				var p := _fig(e["x"], e["y"], 20.0)
				glow(p, light, 2.4, 0.15, 0.5, 0.2)
				burst(S["grain"], p, 0.4)
		"ar_burn":
			audio.play(S["cast"], 0.6)
			if enabled:
				var r: float = e["r"]
				wash(e["x"], e["y"], r * 0.4, r, 0.3, light, 0.7, 0.3, 0.2, float(e["dur"]) - 0.3)
				burst("flare", _fig(e["x"], e["y"], 2.0), 1.0)
				burst(S["grain"], _fig(e["x"], e["y"], 6.0), 0.9)
		"ar_orbit":
			if enabled and crowd("ar_orbit") < 4:
				var p := _fig(e["x"], e["y"], 24.0)
				glow(p, core, 3.0, 0.15, 0.4, 0.22)
				flash(p, light, 1.6, 2.5, 0.16)
		"ar_crown":
			audio.play(S["hit"], 0.45)
			if enabled and crowd("ar_crown") < 4:
				bolt(_fig(e["x"] - 20.0, e["y"], 260.0), _fig(e["x"], e["y"], 12.0), light, 3.2, 0.14, 0.4, 0.16)
				flash(_fig(e["x"], e["y"], 30.0), light, 2.4, 3.0, 0.14)

## The blade leaves a path of light. The cut that ends the finale is wider and throws its light over the ground.
## A boss: its cry, the light of its breath, the shake of its blows (dragon_encounter_release, boss_v2_die).
func _boss(e: Dictionary) -> void:
	var who := String(sim.bosses.by_hid(int(e.get("hid", -1))).get("key", e.get("key", "")))
	var dragon := who == "dragon"
	var swamp := who == "behemoth"
	var twins := who == "twins"
	var hot: Color = SWAMP_LIGHT if swamp else (TWINS_LIGHT if twins else COURT_LIGHT.get(who, MINI_LIGHT.get(who, FIRE_HOT)))
	match String(e["t"]):
		"boss_spawn":
			audio.play("boss_spawn", 0.9)
			if dragon:
				audio.play("dragon_roar", 0.9)
			elif who == "hydra":
				audio.play("chor_cry", 1.0)
			elif who == "behemoth":
				audio.play("swamp_roar", 0.9)
			rig.add_trauma(0.3)
		"boss_cast":
			if dragon and e["key"] == "volley" and enabled:
				_salvo_lanes(e)
			for c in e.get("cue", []):                    # a court boss sounds the cue of its cast (court_begin: fg_sfx)
				audio.play(c, 0.8)
			if dragon:
				audio.play("dragon_roar", 0.5)
			elif who == "hydra" and e["key"] in ["flood_rise", "roar"]:
				audio.play("hydra_water" if e["key"] == "flood_rise" else "chor_cry", 0.9)
		"boss_release":
			var k: String = e["key"]
			if COURT_LIGHT.has(who):
				return                                    # its blocks sound and shine when they strike (_court_impact)
			if MINI_LIGHT.has(who):
				# a miniboss: its fans fly with a dark cast, its rush starts with a heavy swing; the rest sounds when it strikes
				if k in ["fan", "ring"]:
					audio.play("e_dark_cast", 0.8)
				elif k == "charge":
					audio.play("w_heavy_swing", 1.0)
					rig.add_trauma(0.15)
				return
			if who == "behemoth":
				# its cue (audio_manager swamp_1..9) and the green light of its release (bv2_encounter_release)
				for c in SWAMP_CUES.get(k, []):
					audio.play(c, 0.85)
				if k == "stomp":
					rig.add_trauma(0.3)
				if enabled:
					flash(_fig(e["x"], e["y"], 90.0), SWAMP_LIGHT, 3.0, 9.0, 0.3)
				return
			if twins:
				# their cue (audio_manager twins_1..9) and the violet light of their release (light_pulse at 90 above them)
				for c in TWINS_CUES.get(k, []):
					audio.play(c, 0.8)
				if enabled:
					flash(_fig(e["x"], e["y"], 90.0), TWINS_LIGHT, 3.0, 9.0, 0.3)
				return
			match k:
				"wind":
					audio.play("dragon_wing", 0.9)
				"void", "volley":
					audio.play("e_dark_cast", 0.8)
				"slam":
					audio.play("e_earth_big", 1.0)
					rig.add_trauma(0.3)
				"bite", "tail":
					audio.play("w_heavy_swing", 1.0)
				_:
					audio.play("dragon_fire", 0.9)
			if enabled and k in ["beam", "arc", "vortex"]:
				flash(_fig(e["x"], e["y"], 200.0), FIRE, 4.0, 9.0, 0.3)
		"boss_blink_warn", "boss_blink":
			# a miniboss left far behind comes back near her: a light where it stood and where it appears
			if enabled:
				flash(_fig(e["x"], e["y"], 60.0), hot, 3.0, 8.0, 0.35)
			if e["t"] == "boss_blink":
				audio.play("boss_phase", 0.6)
		"boss_phase":
			audio.play("boss_phase", 0.9)
			if swamp:
				audio.play("swamp_roar", 0.8)
			rig.add_trauma(0.25)
			if enabled:
				flash(_fig(e["x"], e["y"], 120.0), hot, 5.0, 10.0, 0.4)
		"boss_death":
			audio.play("boss_defeated", 1.0)
			rig.add_trauma(0.6)
			if enabled:
				flash(_fig(e["x"], e["y"], 120.0), hot, 9.0, 14.0, 0.6)
				if not swamp:
					burst("ember", _fig(e["x"], e["y"], 80.0), 1.0)
				burst("spark", _fig(e["x"], e["y"], 40.0), 1.0)
				matter.blast(_fig(e["x"], e["y"], 50.0), 6.0, 1.3, SWAMP_LIGHT if swamp else hot, MIRE if swamp else SOOT, 0.8)
				matter.thud(_fig(e["x"], e["y"], 1.0), 9.0, 1.0)
		"boss_cage":
			audio.play("swamp_mud" if swamp else "dragon_fire", 1.0)
			if enabled:
				flash(_fig(e["x"], e["y"], 40.0), SWAMP_LIGHT if swamp else FIRE, 4.0, 14.0, 0.5)
		"boss_lift":
			audio.play("dragon_wing", 1.0)
			rig.add_trauma(0.2)
		"boss_land":
			audio.play("e_earth_big", 1.0)
			rig.add_trauma(0.5)
			if enabled and e.has("x"):
				_wet(e["x"], e["y"], 1.0, 1.0)
				matter.thud(_fig(e["x"], e["y"], 1.0), 9.0, 1.0)
		"boss_enrage":
			audio.play("dragon_roar" if dragon else ("swamp_roar" if swamp else "boss_phase"), 1.0)
			rig.add_trauma(0.4)
			if enabled:
				_annihilation(hot)
		"boss_shots":
			var fam := int(e["fam"])
			audio.play(SHOT_CUE.get(fam, "e_dark_cast"), 0.45)

## The Vernichtungsangriff closes in on her: rings of tall flames rise from the ground, each nearer than the last.
func _annihilation(hot: Color) -> void:
	var hero := sim.hero
	for wave in 6:
		var r := 11.0 - wave * 1.7
		var n := 30 - wave * 3
		for i in n:
			var a := TAU * i / n + wave * 0.6
			var p := _fig(hero.x, hero.y, 2.0) + Vector3(cos(a) * r, 0.0, sin(a) * r)
			var h := 1.6 + 0.3 * wave
			abilities.later.append([wave * 0.95 + 0.012 * i, matter.lick.bind(p, h * 0.6, h, 1.1, hot.lerp(FIRE, 0.6))])

## The lanes of the Void-Salven are laid out on the ground before the first shot flies.
func _salvo_lanes(e: Dictionary) -> void:
	var b: Dictionary = sim.bosses.by_hid(int(e["hid"]))
	if b.is_empty():
		return
	var m := DRAGON.mouth(b)
	var aim := U.pdir(m.x, m.y, sim.hero.x, sim.hero.y)
	var three := [Color(0.03, 0.0, 0.08), Color(0.32, 0.1, 0.6), Color(0.85, 0.65, 1.0)]
	var w := float(e.get("warning", 0.9))
	for lane in 5:
		var dir := aim + (lane - 2) * 13.0
		var turn := FxBodies.yaw(dir)
		for k in 8:
			var d := 90.0 + k * 62.0
			var p := _fig(m.x + U.ldx(d, dir), m.y + U.ldy(d, dir), 3.0)
			abilities.bodies.sh.bit("shard", three, p, turn, Vector3(1.0, 0.25, 0.8), maxf(0.3, w - k * 0.05 + 0.3),
				{"keep": true, "delay": k * 0.05, "grow": 0.15, "out": 0.25})

## The sound of a boss's fan as it flies (dark orbs if not named).
const SHOT_CUE := {Shots.FAM_WIND: "e_wind_cast", Shots.FAM_GLASS: "e_ice_cast", Shots.FAM_STAR: "e_light_hit", Shots.FAM_ROSE: "e_fire_cast"}

## The cues of the Sumpfbehemoth when an attack starts (audio_manager: swamp_1..9).
const SWAMP_CUES := {"spit": ["swamp_spit"], "acid": ["swamp_mud"], "roots": ["swamp_roots"], "mushrooms": ["swamp_spores"],
	"stomp": ["e_earth_big"], "brood": ["swamp_roar"], "breath": ["swamp_breath"], "wave": ["swamp_mud", "f_welle"],
	"bloom": ["swamp_spores", "e_dark_big"]}

## The cues of the Zwillingshexen when an attack starts (audio_manager: twins_1..9).
const TWINS_CUES := {"salvo": ["e_fire_cast", "e_ice_cast"], "ring": ["f_nova", "e_ice_cast"], "rain": ["f_regen", "e_fire_cast"],
	"link": ["f_strahl", "e_light_cast"], "spirals": ["f_wirbel", "e_fire_cast"], "cross": ["f_strahl", "e_ice_cast"],
	"frost": ["e_fire_big", "e_ice_hit"], "flood": ["f_welle", "e_fire_cast"], "nova": ["e_fire_big", "e_ice_big"]}

## The cues of a boss's own schedule (the Chor: hydra_ev "sfx"): the water from the GameMaker version, the elements from
## the abilities, the voices of men and of a church choir only here (user 24.12.2026, Audio/Sources/build_godot_sfx.py).
const HYDRA_CUES := {"hydra_rise": ["hydra_water"], "hydra_dive": ["hydra_water"], "hydra_swell": ["hydra_bubble"],
	"hydra_wave": ["hydra_water"], "hydra_bubble": ["hydra_bubble"], "hydra_geyser": ["hydra_geyser"], "hydra_burst": ["hydra_water"],
	"hydra_charge": ["chor_whisper"], "hydra_beam": ["hydra_geyser", "chor_scream"], "hydra_hiss": ["chor_scream"], "hydra_bite": ["w_heavy_hit"],
	"hydra_roar": ["chor_cry"], "hydra_mist": ["chor_whisper", "e_wind_cast"], "hydra_flood": ["hydra_water"], "hydra_wake": ["chor_groan"],
	"hydra_drown": ["chor_drown"], "hydra_sing": ["chor_sing"], "hydra_ice": ["e_ice_big"], "hydra_lightning": ["e_bolt_big"], "hydra_dark": ["e_dark_big"]}

func _boss_sfx(e: Dictionary) -> void:
	for c in HYDRA_CUES.get(String(e["key"]), []):
		audio.play(c, 0.8)

## A boss comes after her (bc_catchup): its cry where it sets off, the blow where it arrives.
func _boss_catch(e: Dictionary) -> void:
	audio.play(String(e["sfx"]), 0.9)
	if e.get("land", false):
		rig.add_trauma(0.45)
		if enabled:
			flash(_fig(e["x"], e["y"], 40.0), Color(1.0, 0.72, 0.4), 4.0, 8.0, 0.25)
			matter.thud(_fig(e["x"], e["y"], 1.0), 6.0, 1.0)

## A strike of the hydra (hydra_event): light at the floor, the shake of its blows, the sound of its element.
func _hydra_strike(e: Dictionary) -> void:
	var k: String = e["key"]
	var p := _fig(e["x"], e["y"], 12.0)
	match k:
		"hydra_light":                               # the cells of the checkerboard burst: one light over the arena
			if enabled:
				flash(_fig(e["x"], e["y"], 40.0), WATER_LIGHT, 3.0, 12.0, 0.35)
		"hydra_row":
			_boss_sfx({"key": "hydra_" + String(e.get("elk", "ice"))})
			rig.add_trauma(0.15)
			if enabled:
				var R := AbilityData.ramp(int(e.get("el", 1)))
				flash(p, R[2], 2.2, 4.0, 0.25)                # the burst of the head carries it; the light only accents
		"hydra_geyser":
			_boss_sfx({"key": "hydra_geyser"})
			rig.add_trauma(0.35)
			world.ripple(e["x"], e["y"], 1.0)
			if enabled:
				flash(_fig(e["x"], e["y"], 60.0), WATER_LIGHT, 4.0, 10.0, 0.4)
		"hydra_beam":
			if crowd("b_beam") <= 2:
				_boss_sfx({"key": "hydra_beam"})
			if enabled:
				var R := AbilityData.ramp(int(e.get("el", 1)))
				flash(p, R[1], 3.0, 5.0, 0.25)
		"hydra_bite":
			_boss_sfx({"key": "hydra_bite"})
			rig.add_trauma(0.4)
			world.ripple(e["x"], e["y"], 0.8)

## A block of a boss attack fires: impacts throw light, sparks and a shake (the bodies themselves are BossView's).
## The impacts of the onslaught burst like the bomb of the pickups, smaller (user 22.12.2026).
## calm: the salvo of her own fuse, which shakes nothing.
func _onslaught(e: Dictionary, calm := false) -> void:
	if e["shape"] != "circle":
		audio.play("e_fire_big", 0.5)
		rig.add_trauma(0.15)
		return
	var at := _fig(e["x"], e["y"], 20.0)
	var k: float = float(e["r"]) / 62.0
	if crowd("onslaught") < 4:
		audio.play("e_fire_big", 0.6)
		if not calm:
			rig.add_trauma(0.12)
	if not enabled:
		return
	ring(e["x"], e["y"], 12.0, float(e["r"]) * 1.5, 0.3, FIRE, 2.0, 0.07)
	glow(at, Color(1.0, 0.6, 0.3), 2.4, 0.4, 1.5 * k, 0.14)
	flash(at + Vector3(0, 0.6, 0), Color(1.0, 0.55, 0.22), 14.0, 8.0, 0.3)
	burst("spark", at, 0.8)
	matter.blast(at, 3.0 * k, 0.8, FIRE, SOOT, 0.9)
	if crowd("onslaught_dust") < 3:
		matter.thud(_fig(e["x"], e["y"], 1.0), 3.4 * k, 0.6)
	world.ripple(e["x"], e["y"], 0.35)
	mark(e["x"], e["y"], float(e["r"]) * 1.6 / U.UNITS_PER_M, 1.4, 0.7, 0.2, 1.6, FIRE)

func _boss_strike(e: Dictionary) -> void:
	var k: String = e["kind"]
	if not (e.get("cue", []) as Array).is_empty():
		_court_impact(e)
		return
	if k in ["dragon_meteor", "dragon_magma", "dragon_meteor_ring"]:
		if crowd("b_impact") <= 3:
			audio.play("e_fire_big", 0.7)
			rig.add_trauma(0.12)
			if enabled:
				var p := _fig(e["x"], e["y"] + Hazards.FEET, 10.0)
				flash(p, FIRE, 3.0, 5.0, 0.25)
				burst("spark", p, 0.6)
				_blow(e, 3.4, FIRE, SOOT)
	elif k == "dragon_meteor_cell":
		audio.play("e_fire_big", 0.9)
		rig.add_trauma(0.3)
		_blow(e, 5.5, FIRE, SOOT)
	elif k == "dragon_slam":
		rig.add_trauma(0.2)
		_blow(e, 7.0, Color.BLACK, SOOT)
	elif k in ["dragon_fire_ring", "dragon_twister", "dragon_cone"]:
		if crowd("b_ring") <= 2:
			audio.play("e_fire_cast", 0.45)
	elif k in ["swamp_mushroom", "swamp_bloom_core"]:
		if crowd("b_impact") <= 2:
			audio.play("swamp_spores", 0.6)
			rig.add_trauma(0.12)
			if enabled:
				flash(_fig(e["x"], e["y"] + Hazards.FEET, 20.0), SWAMP_LIGHT, 2.5, 5.0, 0.25)
				matter.puff(_fig(e["x"], e["y"] + Hazards.FEET, 16.0), 3.2, 1.3, MIRE)
	elif k == "swamp_roots":
		if crowd("b_impact") <= 2:
			audio.play("swamp_roots", 0.55)
	elif k == "swamp_spit":
		audio.play("swamp_spit", 0.5)
		if enabled:
			flash(_fig(e["x"], e["y"] + Hazards.FEET, 10.0), SWAMP_LIGHT, 2.0, 4.0, 0.2)
	elif k == "swamp_wave":
		rig.add_trauma(0.2)
	elif k in ["twins_meteor", "twins_ice_rain", "twins_blast"]:
		# a meteor or a shard strikes: light of its element on the ground
		if crowd("b_impact") <= 3:
			rig.add_trauma(0.12 if k != "twins_blast" else 0.3)
			if enabled:
				var p := _fig(e["x"], e["y"] + Hazards.FEET, 10.0)
				flash(p, ICE_LIGHT if k == "twins_ice_rain" else FIRE, 3.0, 5.0, 0.25)
				burst("spark", p, 0.6)
				if k == "twins_ice_rain":
					matter.puff(p, 2.4, 0.9, Color(0.80, 0.90, 0.98, 0.42))
				else:
					_blow(e, 3.0 if k == "twins_meteor" else 5.0, FIRE, SOOT)
	elif k in ["twins_fire_nova", "twins_ice_nova", "twins_dual_nova"]:
		rig.add_trauma(0.35 if k == "twins_dual_nova" else 0.2)
		if enabled:
			flash(_fig(e["x"], e["y"] + Hazards.FEET, 30.0), ICE_LIGHT if k == "twins_ice_nova" else (TWINS_LIGHT if k == "twins_dual_nova" else FIRE), 4.0, 12.0, 0.35)
	elif k in ["twins_strafe_fire", "twins_strafe_ice"]:
		audio.play("e_fire_cast" if k == "twins_strafe_fire" else "e_ice_cast", 0.5)
		rig.add_trauma(0.1)
	elif k == "mini_lightning":
		# the bolt strikes from the sky over exactly its circle (hz_look_activate: lightning and its light)
		audio.play("e_bolt_big", 0.8)
		rig.add_trauma(0.15)
		if enabled:
			var ground := _fig(e["x"], e["y"] + Hazards.FEET, 2.0)
			bolt(_fig(float(e["x"]) - 14.0, float(e["y"]) + Hazards.FEET, 420.0), ground, BOLT_LIGHT, 3.0, 0.22, 0.6, 0.22)
			bolt(_fig(float(e["x"]) + 10.0, float(e["y"]) + Hazards.FEET, 300.0), ground, BOLT_LIGHT, 1.4, 0.12, 0.8, 0.16, 0.03, 30.0)
			flash(_fig(e["x"], e["y"] + Hazards.FEET, 30.0), BOLT_LIGHT, 4.0, 7.0, 0.3)
			burst("spark", ground, 0.7)
	elif k == "mini_lob":
		if crowd("b_impact") <= 3:
			audio.play("e_fire_big", 0.7)
			rig.add_trauma(0.15)
			if enabled:
				var p := _fig(e["x"], e["y"] + Hazards.FEET, 10.0)
				flash(p, FIRE, 3.0, 5.0, 0.3)
				burst("spark", p, 0.6)
				_blow(e, 3.2, FIRE, SOOT)
	elif k == "mini_charge":
		audio.play("heavy_slam", 0.8)
		rig.add_trauma(0.25)
		_blow(e, 4.0, Color.BLACK, SOOT)
	elif k == "mini_thorns":
		if crowd("b_impact") <= 2:
			audio.play("swamp_roots", 0.55)

## The matter of a boss's blow: fire that turns to smoke (none if black) and the dust of the ground round it.
func _blow(e: Dictionary, size: float, fire: Color, smoke: Color) -> void:
	if not enabled:
		return
	var y := float(e["y"]) + Hazards.FEET
	if fire != Color.BLACK:
		matter.blast(_fig(e["x"], y, 14.0), size, 0.85, fire, smoke, 0.9)
	if sim.map.is_dry(e["x"], y) and crowd("b_dust") < 5:
		matter.thud(_fig(e["x"], y, 1.0), size * 1.15, 0.8)

## A block of a court boss strikes (court_impact): at most every COURT_ACCENT per boss its cue (a thread snaps taut with
## the bow and its hit) and a light of the boss's colour where it strikes; a landing shakes the picture.
func _court_impact(e: Dictionary) -> void:
	var owner := int(e["owner"])
	var k: String = e["kind"]
	if k.ends_with("_land"):
		rig.add_trauma(0.3)
		_blow(e, 5.0, Color.BLACK, SOOT)
	if sim.time < float(_accent.get(owner, -1.0)):
		return
	_accent[owner] = sim.time + COURT_ACCENT
	var cues: Array = ["w_bow_shot", "w_arrow_hit"] if k.ends_with("_thread") else e["cue"]
	for c in cues:
		audio.play(c, 0.7)
	if enabled:
		var who := String(sim.bosses.by_hid(owner).get("key", ""))
		var p := Vector2(e["x"], e["y"])
		if e["shape"] == "line":                      # a strip lights up where it passes nearest to her
			var d := Vector2(U.ldx(1.0, e["angle"]), U.ldy(1.0, e["angle"]))
			p += d * clampf(d.dot(Vector2(sim.hero.x, sim.hero.y - Hazards.FEET) - p), 0.0, float(e["r"]))
		flash(_fig(p.x, p.y + Hazards.FEET, 20.0), COURT_LIGHT.get(who, PALE), 1.4, 3.0, 0.22)   # pale figures blow out under more

func _swing(e: Dictionary) -> void:
	var c := _wcol(int(e.get("el", -1)))
	if e["k"] == 9:
		arc(e, c, 3.6 if int(e.get("el", -1)) < 0 else ELEMENT_HDR * 1.4, 0.2, 0.6, 0.16)
		var p := _fig(e["x"], e["y"], 24.0)
		flash(p, c, 12.0, 9.0, 0.3)
		bend(p, float(e["r"]) / U.UNITS_PER_M * 1.3, 0.8, 0.22)
		world.ripple(e["x"], e["y"], 1.0)
	else:
		arc(e, c, 2.6 if int(e.get("el", -1)) < 0 else ELEMENT_HDR, 0.13, 0.5, 0.1)

## The light of her weapon: steel without an element, else the light of the element of the stage that owns the hit
## (weapon_fx_color); the sparks where it bites likewise.
## An element shows its saturated tone, dimmer than steel: the pale light tone washed out to white under the glow.
const ELEMENT_HDR := 1.7
func _wcol(el: int) -> Color:
	if el < 0:
		return STEEL
	var c: Color = AbilityData.ramp(el)[2]
	return Color.from_hsv(c.h, minf(1.0, c.s * 1.35), c.v)

func _wspark(el: int) -> String:
	return "steel" if el < 0 else String(abilities.look(el)["spark"])

## The Arkanistin's spells (Arcane). Their light is the steel of a hit without an element (heavy_ramp_el(-1)), a
## pale star light; their picture keeps to the language of all own effects: a small hot core and the light on the
## ground, no ring lines (the falling star and the bolts in flight show as shots: FxAbilities). Sounds as fg_sfx
## mage_*: bolt, sickle (bolt and light), glyph (nova), star (light), the blast of a star (nova and dark hit).
func _arcane(e: Dictionary) -> void:
	var k: int = e.get("k", 1)
	var S: Dictionary = abilities.look(int(e.get("el", sim.hit_element(k))))   # the element of the stage of that spell
	var core: Color = S["core"]
	var light: Color = S["light"]
	match e["t"]:
		"ar_cast":
			if enabled:
				glow(_fig(e["x"] + U.ldx(14.0, e["dir"]), e["y"] + U.ldy(14.0, e["dir"]), 44.0), light, 1.6, 0.06, 0.22, 0.25)
		"ar_release":
			var at := _fig(e["x"] + U.ldx(16.0, e["dir"]), e["y"] + U.ldy(16.0, e["dir"]), 40.0)
			match k:
				1, 5:
					audio.play("w_mage_bolt", 0.8)
				2, 7:
					audio.play("w_mage_bolt", 0.7)
					audio.play("e_light_cast", 0.6)
				3:
					audio.play("w_mage_nova", 0.7)
				_:
					audio.play("e_light_cast", 0.8)
			if not enabled:
				return
			# a small hot point at the tip of the staff; its light must not wash out her figure
			glow(at, core, 2.4, 0.08, 0.3, 0.12)
			flash(at, light, 1.2, 3.0, 0.14)
			match k:
				2, 7:
					# the sickle: a ribbon of light sweeps the sector (hb_swing 60, six steps; the lance the other way round)
					# blades of the sickle one after the other across the sector (a body, no ribbon of light)
					var reach: float = float(e["r"]) / U.UNITS_PER_M
					var turn := -1.0 if k == 7 else 1.0
					for i in 7:
						var d: float = float(e["dir"]) + turn * lerpf(-60.0, 60.0, i / 6.0)
						var face := Basis(Vector3.UP, deg_to_rad(d))
						abilities.bodies.sh.bit("crescent", FxShapes.tones(S), _fig(e["x"], e["y"], 24.0) + face * Vector3(reach * 0.55, 0, 0), face,
							Vector3.ONE * reach * (0.75 if k == 7 else 0.62), 0.2, {"delay": i * 0.014, "v": face * Vector3(reach * 1.6, 0, 0), "out": 0.1})
				3:
					# the glyph gathers under the target until it strikes
					wash(e["tx"], e["ty"], e["r"] * 0.15, e["r"], 0.3, light, 0.9, 0.18, 0.45, 0.1)
					glow(_fig(e["tx"], e["ty"], 6.0), light, 2.0, 0.3, 0.9, 0.3)
		"ar_land":
			var x: float = e["x"]
			var y: float = e["y"]
			var r: float = e["r"]
			var what: String = e["kind"]
			if what == "arc":
				return
			var big := what == "star" or what == "nova"
			if big or what == "nova2":
				audio.play("w_mage_nova", 0.9 if k == 9 else 0.75)
				audio.play("e_dark_hit", 0.5)
			if not enabled:
				return
			var p := _fig(x, y, 10.0)
			var heat := 1.0 if k == 9 else (0.8 if big else 0.6)
			flash(p + Vector3(0, 0.4, 0), light, 6.0 * heat, minf(14.0, r / U.UNITS_PER_M * 2.4), 0.22)
			glow(p, core, 3.6 * heat, 0.2, minf(2.6, r / U.UNITS_PER_M * 1.1), 0.16)
			wash(x, y, r * 0.2, r, 0.22, light, 1.4 * heat, 0.22, 0.3, 0.25)
			burst(S["spark"], _fig(x, y, 6.0), 0.9 * heat)
			burst(S["grain"], _fig(x, y, 4.0), 0.7 * heat)
			abilities.gas(S, p, minf(r / U.UNITS_PER_M * 2.0, 4.5), 0.8, heat)
			abilities.ground(S, x, y, minf(3.5, r / U.UNITS_PER_M * 1.2), heat)
			if what == "nova":
				# the nova pulls the horde together until its second blast
				glow(_fig(x, y, 12.0), light, 2.2, minf(3.6, r * 1.3 / U.UNITS_PER_M), 0.3, 0.32)
			if k == 9 and what == "star":
				bend(p, r / U.UNITS_PER_M * 1.2, 0.7, 0.24)
		"ar_bolt_hit":
			audio.play("w_mage_hit", 0.55)
			if enabled and crowd("ar_bolt") < 6:
				var hp := _fig(e["x"], e["y"], 20.0)
				burst(S["spark"], hp, 0.45, e["dir"])
				glow(hp, core, 3.0, 0.1, 0.4, 0.1)
				flash(hp, light, 2.0, 3.0, 0.12)

## A blade bites an enemy. The finisher that closes a combo is a big hit: the air bends once.
func _bite(e: Dictionary) -> void:
	var n := crowd("bite")
	var p := _fig(e["x"], e["y"], 20.0)
	var el := int(e.get("el", -1))
	var c := _wcol(el)
	burst(_wspark(el), p, 0.8 if n < 4 else 0.4, e["dir"])
	if el >= 0 and n < 4:
		glow(p, c, 2.6, 0.22, 0.9, 0.2)                # a short patch of its colour: the sparks alone read white
	if e["first"]:
		var fin: bool = e["finisher"]
		glow(p, c, 4.5, 0.15, 0.7 if fin else 0.5, 0.06)
		flash(p + Vector3(0, 0.3, 0), c, 5.0 if fin else 3.0, 4.5 if fin else 3.5, 0.14)
		if fin and int(e["k"]) % 3 == 0 and int(e["k"]) != 9:
			bend(p, 1.5, 0.6, 0.16)
		if e["ground"] and sim.map.is_dry(e["x"], e["y"]) and n < 3:
			mark(e["x"], e["y"], 1.6, 2.5, 0.3, 0.08, 1.8, STEEL)

# ---------------------------------------------------------------- every frame

func frame(dt: float) -> void:
	calm = [[_fig(sim.hero.x, sim.hero.y, 30.0), 0.6, 2.6]]
	for b in sim.bosses.list:
		calm.append([_fig(b["x"], b["y"], 40.0), 0.65, 9.0])
	abilities.frame(dt)
	matter.lit_by(world.env, world.moon)
	craft.lit_by(matter.air_light)
	update(dt)
	if probe != "":
		_probe(self)

## The probe of the measurement: every light out (nolight), every picture above the ground on the probe's layer (air;
## a node counts by its own position, particles by their emitter). Only with the option fx_probe.
func _probe(n: Node) -> void:
	for c in n.get_children():
		if c is Light3D:
			if probe.contains("nolight"):
				(c as Light3D).visible = false
		elif c is VisualInstance3D and not c is FigureBatch and probe.contains("air"):
			var v := c as VisualInstance3D
			if not v.has_meta("probe_layers"):
				v.set_meta("probe_layers", v.layers)
			if v.has_meta("air"):
				v.layers = PROBE_LAYER if v.get_meta("air") else int(v.get_meta("probe_layers"))
				continue
			var p := v.global_position
			var fl := sim.map.floor_h(p.x * U.UNITS_PER_M + U.WORLD_HALF, p.z * U.UNITS_PER_M + U.WORLD_HALF) / U.UNITS_PER_M
			v.layers = PROBE_LAYER if p.y - fl > PROBE_GROUND else int(v.get_meta("probe_layers"))
		_probe(c)
