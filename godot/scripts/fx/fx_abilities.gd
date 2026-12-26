class_name FxAbilities
extends RefCounted
## What the abilities look like (K81 package 2). An ability is a form in an element, and so is its picture:
##  - the form decides the movement: a shot with head and wake (Geschoss), strokes that jump (Kette), light that runs
##    out over the ground (Nova), sparks from the hero (Aura), pieces of the element round her (Schild), a small creature (Begleiter);
##  - the element decides the matter: its colours, its sparks and grains, its light, and the trace it leaves on dry
##    ground and in water (look()).
## Language "Glutkern" and the five rules of "Wucht ohne Fuelle" (docs/Design/Faehigkeiten, VFX & Audio.md): a small
## hot core, most of it on the ground, a short peak, the world answers, less when much happens at once. Own effects
## draw no ring lines; bent air only shows on the big step of an ability (rank 6 and up).

const LUNTE := 630
const EL_NAMES := ["fire", "ice", "bolt", "wind", "earth", "light", "dark"]
const SHOT_H := 18.0              # height of a shot over its ground point (art pixels)
const CHEST_H := 22.0
const ECHO_LIGHT := Color(0.62, 0.86, 1.0)      # what flies home with the rune Echo (Runes)
const HAND_H := 30.0
const CRYSTAL_CAP := 120
## Dampf of the reactions: wisps alive at once at most (one emitter each, so none is cut off while it lasts) and their
## life. With many clouds of steam at once only some of them breathe wisps: less when much happens at once.
const STEAM_PUFFS := 14
const STEAM_LIFE := 1.4
const STEAM_EVERY := 0.5
## Sparks and grains per element where they differ from the plain set: [image, width, height, intensity, life,
## slowest, fastest, spread, gravity, bounce] and [image, size, intensity, life, slowest, fastest, gravity].
const MATTER := {
	"ice": {"spark": ["crystal", 0.075, 0.2, 2.6, 0.55, 2.5, 7.0, 74.0, -15.0, 0.25], "grain": ["soft", 0.055, 4.0, 1.0, 0.4, 2.0, -1.2]},
	"bolt": {"spark": ["spark", 0.022, 0.26, 10.0, 0.26, 5.0, 13.0, 82.0, -12.0, 0.45], "grain": ["soft", 0.04, 8.0, 0.32, 0.5, 2.4, -2.0]},
	"": {"spark": ["spark", 0.035, 0.3, 8.0, 0.45, 3.5, 9.5, 78.0, -16.0, 0.38], "grain": ["soft", 0.07, 6.0, 0.9, 1.0, 4.0, -9.0]},
}

var fx: Fx
var sim: Sim
var looks := {}                   # element -> its set
var later: Array = []             # [seconds left, Callable]: what a stroke shows when it arrives
var shots := {}                   # "ability:thing" -> the nodes that show a thing of an ability (Form.things)
var _shot_pool := {}              # "look:element" -> free sets of nodes
var creatures := FigureBatch.new()   # the summoned creatures and companions
var moth_light := OmniLight3D.new()
var moth_glow: MeshInstance3D
var moth_wake: GPUParticles3D
var aura := MeshInstance3D.new()
var aura_pulse := 0.0
var crackle: GPUParticles3D
var crystals := MultiMeshInstance3D.new()
const STEAMS_SEEN := 16           # clouds of steam drawn at once
const LIGHTS_BUSY := 8            # things with a light of their own while the runes throw many
var _steam_from := {}             # cloud -> when it was first drawn
var _steam_t: Array = []          # when the wisps of steam now alive were breathed out
var worn := {}                   # state of what she carries round her (aura, thorns, loaded blades)
var bodies := FxBodies.new()      # the shapes of the abilities (K83)
var spells := FxSpells.new()      # the spells built after Path of Exile (25.12.2026)
var _iced := {}                   # frozen enemies whose feet stand in ice: id -> until when

func setup(kit: Fx) -> void:
	fx = kit
	sim = kit.sim
	bodies.setup(kit, look)
	spells.setup(kit)
	creatures.setup("creatures", 24, FigureBatch.SHADER, 0.5)
	bodies.beast = beast
	fx.add_child(creatures)
	moth_light.light_energy = 0.0
	moth_light.omni_attenuation = 1.5
	moth_light.shadow_enabled = false
	moth_light.visible = false
	fx.add_child(moth_light)
	moth_glow = fx.new_glow()
	var ZB := GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD
	var fire: Array = AbilityData.ramp(0)
	# the embers the moth sheds in flight
	fx.kind("moth_wake", 1, 8, 0.5, fx.quad(Vector2(0.045, 0.045), "fx_add", "soft", {"intensity": 6.0}), ZB, {
		"direction": Vector3(0, -1, 0), "spread": 60.0, "initial_velocity_min": 0.1, "initial_velocity_max": 0.6, "gravity": Vector3(0, -2.0, 0),
		"scale_min": 0.5, "scale_max": 1.0, "scale_curve": FxKit.curve([[0.0, 1.0], [1.0, 0.0]]),
		"color_ramp": FxKit.ramp([[0.0, Color(fire[1], 1.0)], [0.4, Color(fire[2], 0.9)], [1.0, Color(fire[3], 0.0)]])}, -1.0)
	moth_wake = fx.take("moth_wake")
	# the ground inside an aura: a faint restless light without an edge
	var aura_mat := ShaderMaterial.new()
	aura_mat.shader = load("res://shaders/fx_wash.gdshader")
	aura_mat.set_shader_parameter("noise_tex", fx.tex["noise"])
	var aura_plane := PlaneMesh.new()
	aura_plane.size = Vector2(2, 2)
	aura_plane.subdivide_width = 12
	aura_plane.subdivide_depth = 12
	aura_plane.material = aura_mat
	aura.mesh = aura_plane
	aura.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	aura.visible = false
	fx.add_child(aura)
	# the ice at the feet of the frozen
	var cr_mat := ShaderMaterial.new()
	cr_mat.shader = load("res://shaders/fx_sprite.gdshader")
	cr_mat.set_shader_parameter("tex", fx.tex["crystal"])
	cr_mat.set_shader_parameter("behind_hero", true)
	cr_mat.render_priority = 1
	var cr_quad := QuadMesh.new()
	cr_quad.material = cr_mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = cr_quad
	mm.instance_count = CRYSTAL_CAP
	mm.visible_instance_count = 0
	crystals.multimesh = mm
	crystals.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	crystals.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 60, 400))
	fx.add_child(crystals)

# ---------------------------------------------------------------- the elements

## The set of an element: colours [core, light, body, deep], the names of its sparks, grains and wake, its sounds.
## Fire keeps the colours and particles of the approved "Glutkern"; every other element is built from its ramp.
func look(el: int) -> Dictionary:
	if looks.has(el):
		return looks[el]
	var r: Array = AbilityData.ramp(el)
	var name: String = "steel" if el < 0 else EL_NAMES[el]
	var S := {"el": el, "name": name, "core": r[0], "light": r[1], "body": r[2], "deep": r[3], "hot": r[1], "main": r[2],
		"spark": "spark_" + name, "grain": "grain_" + name, "wake": "wake_" + name,
		"cast": "e_%s_cast" % name, "hit": "e_%s_hit" % name, "big": "e_%s_big" % name}
	if el == 0:
		S["hot"] = Fx.FIRE_HOT
		S["main"] = Fx.FIRE
		S["spark"] = "spark"
		S["grain"] = "ember"
		S["wake"] = "wake"
	else:
		_matter(S)
	looks[el] = S
	return S

## Her staff without an element: violet, so her shots part from the hostile ones (red and orange) and the pale lights of
## the halls (white steel did neither).
func arcane_look() -> Dictionary:
	if not looks.has(-2):
		var S: Dictionary = look(-1).duplicate()
		S["core"] = Color8(240, 225, 255)
		S["light"] = Color8(196, 150, 255)
		S["body"] = Color8(132, 72, 235)
		S["deep"] = Color8(52, 20, 120)
		S["hot"] = S["light"]
		S["main"] = S["body"]
		looks[-2] = S
	return looks[-2]

func _matter(S: Dictionary) -> void:
	var M: Dictionary = MATTER.get(S["name"], MATTER[""])
	var sp: Array = M["spark"]
	var gr: Array = M["grain"]
	var core: Color = S["core"]
	var light: Color = S["light"]
	var body: Color = S["body"]
	var deep: Color = S["deep"]
	var ramp := FxKit.ramp([[0.0, Color(core, 1.0)], [0.25, Color(light, 1.0)], [0.7, Color(body, 0.8)], [1.0, Color(deep, 0.0)]])
	var shrink := FxKit.curve([[0.0, 1.0], [0.6, 0.8], [1.0, 0.0]])
	var RIGID := ParticleProcessMaterial.COLLISION_RIGID
	var turn: bool = sp[0] == "spark"
	fx.kind(S["spark"], 6, 22, sp[4], fx.quad(Vector2(sp[1], sp[2]), "fx_add", sp[0], {"intensity": sp[3], "turn": turn}),
		GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD_Y_TO_VELOCITY, {
		"direction": Vector3(0, 1, 0), "spread": sp[7], "initial_velocity_min": sp[5], "initial_velocity_max": sp[6], "gravity": Vector3(0, sp[8], 0),
		"damping_min": 1.0, "damping_max": 2.5, "scale_min": 0.6, "scale_max": 1.3, "scale_curve": shrink, "color_ramp": ramp,
		"lifetime_randomness": 0.5, "collision_mode": RIGID, "collision_bounce": sp[9], "collision_friction": 0.25})
	fx.kind(S["grain"], 6, 16, gr[3], fx.quad(Vector2(gr[1], gr[1]), "fx_add", gr[0], {"intensity": gr[2]}), GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD, {
		"direction": Vector3(0, 1, 0), "spread": 85.0, "initial_velocity_min": gr[4], "initial_velocity_max": gr[5], "gravity": Vector3(0, gr[6], 0),
		"damping_min": 2.0, "damping_max": 3.5, "scale_min": 0.5, "scale_max": 1.2, "scale_curve": FxKit.curve([[0.0, 1.0], [0.75, 0.9], [1.0, 0.0]]),
		"color_ramp": FxKit.ramp([[0.0, Color(light, 1.0)], [0.3, Color(body, 1.0)], [1.0, Color(deep, 0.0)]]),
		"lifetime_randomness": 0.4, "collision_mode": RIGID, "collision_bounce": 0.1, "collision_friction": 0.8})
	fx.kind(S["wake"], 3, 14, 0.45, fx.quad(Vector2(0.06, 0.06), "fx_add", "soft", {"intensity": 6.0}), GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD, {
		"direction": Vector3(0, 1, 0), "spread": 180.0, "initial_velocity_min": 0.2, "initial_velocity_max": 1.0, "gravity": Vector3(0, -3.0, 0),
		"damping_min": 1.0, "damping_max": 2.0, "scale_min": 0.5, "scale_max": 1.1, "scale_curve": shrink, "color_ramp": ramp, "lifetime_randomness": 0.4}, -1.0)

## What the element leaves where it struck the ground: on dry stone a trace of its own, in water the water answers.
## size in metres, k: 0..1 how strong.
func ground(S: Dictionary, x: float, y: float, size: float, k: float = 1.0) -> void:
	if fx.tracing:
		fx.trace["ground"] = fx.trace.get("ground", 0) + 1
	fx.world.ripple(x, y, k)
	if not sim.map.is_dry(x, y):
		var wet := U.to3(x, y, sim.map.water_h)
		match int(S["el"]):
			0:
				fx.burst("steam", wet, k * 0.8)
				fx.burst("spray", wet, k * 0.6)
			1:
				# the water takes a skin of ice that glints and breaks up again
				fx.wash(x, y, size * 6.0, size * 24.0, 0.12, S["light"], 0.6, 0.2, 0.45, 0.9)
			_:
				fx.burst("spray", wet, k * 0.5)
		return
	match int(S["el"]):
		0:
			fx.mark(x, y, size, 7.0 * k, 0.55, 0.15, 3.0, S["main"])
		1:
			fx.mark(x, y, size, 2.4 * k, 0.0, 0.9, 3.4, S["light"], "rime", 2.2)
		2:
			fx.mark(x, y, size * 0.7, 5.0 * k, 0.25, 0.04, 1.6, S["body"], "cracks", 0.5)
		_:
			fx.mark(x, y, size, 3.0 * k, 0.3, 0.1, 2.2, S["body"])

## What an element leaves in the air where it bursts: how strongly its gas burns, the colour of its smoke.
const GAS := {-1: [0.0, Color(0.62, 0.64, 0.68, 0.34)], 0: [1.0, Fx.SOOT], 1: [0.0, Color(0.66, 0.84, 0.98, 0.32)],
	2: [0.7, Color(0.36, 0.38, 0.54, 0.3)], 3: [0.0, Color(0.80, 0.88, 0.80, 0.4)], 4: [0.0, Color(0.56, 0.44, 0.29, 0.58)],
	5: [0.65, Color(0.95, 0.86, 0.60, 0.16)], 6: [0.75, Color(0.17, 0.08, 0.30, 0.58)]}

## Its gas at a burst: fire, light and dark go up in a ball of flame, ice and wind breathe out vapour, earth dust.
## size: metres across; k: 0..1 how strong. With many at once there are fewer.
func gas(S: Dictionary, p: Vector3, size: float, life: float = 0.8, k: float = 1.0) -> void:
	if fx.crowd("gas") > 7:
		return
	var G: Array = GAS[int(S["el"])]
	var smoke: Color = G[1]
	smoke.a *= k
	if float(G[0]) > 0.0:
		fx.matter.blast(p, size, life, S["main"], smoke, float(G[0]) * k)
	else:
		fx.matter.puff(p, size, life * 1.15, smoke)

## Its gas as a ring that runs outward over dry ground. size: metres across.
func skirt(S: Dictionary, x: float, y: float, size: float, life: float = 0.9, k: float = 1.0) -> void:
	if not sim.map.is_dry(x, y) or fx.crowd("skirt") > 5:
		return
	var smoke: Color = GAS[int(S["el"])][1]
	if int(S["el"]) in [-1, 0, 4]:
		smoke = fx.matter.earth(0.5)      # a blow, a fire and a stone throw up what lies there
	smoke.a *= k
	fx.matter.ring(_at(x, y, 1.0), size, life, smoke)

func _at(x: float, y: float, h_px: float) -> Vector3:
	return U.fig3(x, y, h_px) + Vector3(0, sim.map.floor_h(x, y) / U.UNITS_PER_M, 0)

## K85: the glint at her weapon as an ability leaves with a hit: a short light and a few sparks along the hit.
func _release_glint(S: Dictionary, dir: float) -> void:
	var hero = sim.hero
	var staff: bool = sim.arcane.enabled            # the head of her staff stands higher and further out than the blade
	var ahead := 40.0 if staff else 34.0
	var at := _at(hero.x + U.ldx(ahead, dir), hero.y + U.ldy(ahead, dir), 46.0 if staff else 32.0)
	fx.glow(at, S["light"], 8.0, 0.3, 1.15, 0.2)
	fx.flash(at, S["main"], 5.0, 5.0, 0.2)
	fx.burst(S["spark"], at, 0.6, dir)

func _after(seconds: float, what: Callable) -> void:
	if seconds <= 0.0:
		what.call()
	else:
		later.append([seconds, what])

# ---------------------------------------------------------------- what happened in the game

## Events shown here: those of the abilities, of their runes, and the light of every third hit.
static func mine(t: String) -> bool:
	return t.begins_with("ab_") or t.begins_with("rune_") or t == "third_hit"

## Shows an event of an ability; false when the event is none of them.
func handle(e: Dictionary) -> bool:
	var t: String = e["t"]
	if t == "enemy_death":
		_death(e)
		return false
	if t.begins_with("rx_"):
		_reaction(e)
		return true
	if not mine(t):
		return false
	var S := look(int(e.get("el", -1)))           # the shell of the rune Schutz has no element
	var on := fx.enabled
	if on and (spells.event(e, S) or bodies.event(e, S)):
		on = false                  # its bodies show it; only sound and camera follow below
	match t:
		"ab_learn":
			fx.audio.play("spell_select" if e["new"] else "spell_upgrade", 0.9)
		"ab_cast":
			fx.audio.play("f_" + String(e["form"]), 0.8)
			fx.audio.play(S["cast"], 0.7)
			if int(e.get("id", 0)) == LUNTE:
				fx.audio.play("x_fuse", 0.9)
			if on:
				var p := U.fig3(e["x"], e["y"] + 10.0, SHOT_H)
				fx.glow(p, S["hot"], 5.0, 0.2, 0.6, 0.08)
				fx.flash(p, S["main"], 4.0, 4.0, 0.16)
		"ab_pierce":
			fx.audio.play(S["hit"], 0.7)
			if on:
				var n := fx.crowd("pierce")
				var p := U.fig3(e["x"], e["y"], 14.0)
				fx.burst(S["spark"], p, 0.35 if n < 4 else 0.18)
				fx.glow(p, S["hot"], 6.0, 0.25, 0.7, 0.07)
		"ab_burst":
			fx.audio.play(S["big"], 1.0)
			if int(e.get("id", 0)) == LUNTE:     # a salvo along the fuse: each a smaller boss impact
				fx.fuse_burst(e["x"], e["y"], float(e["radius"]) * 1.3)
			if on:
				_burst(e, S)
		"ab_chain":
			fx.audio.play(S["cast"], 0.8)
			fx.audio.play(S["hit"], 0.8)
			if e["big"]:
				fx.audio.play(S["big"], 0.8)
			if on:
				_chain(e, S)
		"ab_nova":
			fx.audio.play("f_nova", 0.9)
			fx.audio.play(S["big"], 0.8)
			if on:
				_nova(e, S)
		"ab_spark":
			fx.audio.play(S["hit"], 0.45)
			aura_pulse = 0.25
			if on:
				_spark(e, S)
		"ab_shield_hit":
			fx.audio.play("f_schild", 0.7)
			if on:
				var p := _at(e["x"], e["y"], 26.0)
				if fx.crowd("shield") < 4:
					fx.burst(S["grain"], p, 0.3)
		"ab_shield_break":
			fx.audio.play(S["big"], 0.9)
			fx.audio.play("f_schild", 0.9)
			if on:
				_shield_break(e, S)
		"ab_shield_full":
			fx.audio.play("f_schild", 0.4)
			if on:
				fx.glow(_at(e["x"], e["y"], 30.0), S["light"], 2.5, 0.5, 1.3, 0.18)
		"ab_perch":
			fx.audio.play("b_moth", 0.8)
			fx.audio.play(S["cast"], 0.5)
			if on:
				var p := _at(e["x"], e["y"], 30.0)
				fx.glow(p, S["hot"], 5.0, 0.2, 0.7, 0.1)
				fx.burst(S["grain"], p, 0.3)
		"ab_strike":
			fx.audio.play(S["big"], 0.9)
			fx.audio.play(S["hit"], 0.7)
			if on:
				_sky(e, S)
		"ab_land":
			fx.audio.play(S["big"], 0.6)
			if on:
				var p := _at(e["x"], e["y"], 6.0)
				fx.burst(S["grain"], p, 0.6)
				skirt(S, e["x"], e["y"], float(e["radius"]) / U.UNITS_PER_M * 2.8)
				ground(S, e["x"], e["y"], float(e["radius"]) / U.UNITS_PER_M * 2.4, 0.7)
		"ab_heal":
			fx.audio.play("heal_cast", 0.35)
			if on and fx.crowd("heal") < 3:
				var p := _at(e["x"], e["y"], CHEST_H)
				fx.glow(p, S["light"], 3.0, 0.3, 0.9, 0.16)
				fx.burst(S["grain"], p, 0.3)
		"ab_breath":
			if e["hit"] > 0 and fx.crowd("breath_hit") < 2:
				fx.audio.play(S["hit"], 0.45)
			if on:
				_breath(e, S)
		"ab_snap":
			fx.audio.play(S["hit"], 0.9)
			fx.audio.play(S["big"], 0.5)
			if on:
				var p := _at(e["x"], e["y"], CHEST_H)
				fx.glow(p, S["core"], 8.0, 0.2, 0.8, 0.08)
				fx.flash(p + Vector3(0, 0.4, 0), S["body"], 10.0, 7.0, 0.2)
				fx.burst(S["spark"], p, 0.7)
				ground(S, e["x"], e["y"], 1.8, 0.6)
		"ab_claw":
			fx.audio.play(S["hit"], 0.6 if e["hit"] > 0 else 0.35)
			if on:
				_claw(e, S)
		"ab_pillar":
			if fx.crowd("pillar") < 3:
				fx.audio.play(S["hit"], 0.7)
			if on:
				_pillar(e, S)
		"ab_line":
			var st: String = e["style"]
			if st == "gash":
				fx.audio.play(S["big"], 1.0)
			elif st != "mark":
				fx.audio.play(S["hit"], 0.55 if st == "mirror" else 0.75)
			if on:
				_line(e, S)
		"ab_strip":
			if on and fx.crowd("strip") < 3:
				_strip(e, S)
		"ab_rift":
			if e["close"]:
				fx.audio.play(S["big"], 1.0)
			else:
				fx.audio.play(S["hit"], 0.8)
			if on:
				_rift(e, S)
		"ab_flare":
			fx.audio.play(S["big"], 0.9)
			if on:
				_flare(e, S)
		"ab_drop":
			if fx.crowd("drop") < 3:
				fx.audio.play(S["hit"], 0.5)
			if on:
				var p := _at(e["x"], e["y"], 6.0)
				var n := fx.crowd("drop_fx")
				fx.glow(p, S["core"], 6.0, 0.12, 0.45, 0.08)
				if n < 5:
					fx.burst(S["spark"], p, 0.3 if n < 3 else 0.15)
				if n < 3:
					ground(S, e["x"], e["y"], 1.2, 0.5)
		"ab_pulse":
			if fx.crowd("pulse") < 3:
				fx.audio.play(S["hit"], 0.5)
			if on:
				_pulse(e, S)
		"ab_arcs":
			fx.audio.play(S["hit"], 0.6)
			if on:
				_arcs(e, S)
		"ab_zap":
			if fx.crowd("zap") < 4:
				fx.audio.play(S["hit"], 0.55)
			if on:
				_zap(e, S)
		"ab_quake":
			fx.audio.play(S["big"], 0.7 + 0.15 * float(e["k"]))
			if on:
				_quake(e, S)
		"ab_release":
			# K85: a hit of her weapon lets the ready abilities go: a glint at the weapon in the colour of each, in their order
			if on:
				var els: Array = e["els"]
				var rdir: float = e["dir"]
				for n in els.size():
					var Sn := look(int(els[n]))
					if n == 0:
						_release_glint(Sn, rdir)
					else:
						_after(n * float(e["gap"]) / 60.0, func(): _release_glint(Sn, rdir))
		"ab_gather":
			# while she winds up the light of the ability she is about to throw gathers at the blade: it shines on her, the
			# ground and whoever stands there, and grows
			if on:
				var gq: float = e["q"]
				var gat := _at(e["x"] + U.ldx(24.0, e["dir"]), e["y"] + U.ldy(24.0, e["dir"]), 30.0)
				fx.flash(gat, S["main"], 1.5 + 3.5 * gq, 2.4 + 1.4 * gq, 0.24)
				fx.burst(S["spark"], gat, 0.12 + 0.2 * gq, e["dir"])
		"third_hit":
			# every third hit is the strong one: a ring in the colour of what it throws
			if on:
				fx.ring(e["x"], e["y"], 14.0, 84.0, 0.3, S["main"], 1.8, 0.04)
				fx.flash(_at(e["x"], e["y"], 30.0), S["main"], 3.5, 5.0, 0.2)
		"rune_set":
			# a rune sits in an ability: its light runs over her in the colour of the rune
			fx.audio.play("spell_upgrade", 1.0)
			if on:
				var p := _at(e["x"], e["y"], CHEST_H)
				var rc := RuneSigns.col(e["rune"])
				fx.glow(p, rc, 7.0, 0.4, 1.6, 0.2)
				fx.flash(p, rc, 6.0, 7.0, 0.35)
				fx.burst(S["spark"], p, 0.8)
				fx.ring(e["x"], e["y"], 10.0, 120.0, 0.4, rc, 2.4, 0.05)
		"rune_back":
			# the end of a flight with the rune Echo: it turns round
			if on and fx.crowd("rune_back") < 7:
				var p := _at(e["x"], e["y"], SHOT_H)
				fx.glow(p, ECHO_LIGHT, 5.0, 0.3, 1.1, 0.16)
				if e.has("tx"):                  # a beam or a wave: its light runs home along the way it went
					var way := _at(e["tx"], e["ty"], SHOT_H) - p
					for i in 7:
						var off := Vector3(sin(i * 2.4), 0.3 * cos(i * 1.7), cos(i * 2.4)) * 0.22
						spells.craft.streak(p + off, way / 0.3, p.y - 3.0, 0.13 - i * 0.008, 0.16, 0.3, ECHO_LIGHT, 0.7, 0.0, 0.0, i * 0.022)
		"rune_split":
			# who was hit bursts with the rune Splitter
			if on and fx.crowd("rune_split") < 6:
				var p := _at(e["x"], e["y"], SHOT_H)
				fx.burst(S["spark"], p, 0.45)
				fx.glow(p, S["hot"], 5.0, 0.16, 0.6, 0.06)
		"rune_pull", "rune_leap", "rune_extra", "rune_shell", "rune_shell_hit", "rune_blood", "rune_blast":
			_rune(e, S, on)
		"ab_ready":
			fx.audio.play("spell_upgrade", 0.6)
			if on:
				var p := _at(e["x"], e["y"], CHEST_H)
				fx.glow(p, S["light"], 5.0, 0.3, 0.9, 0.12)
				fx.burst(S["spark"], p, 0.4)
		"ab_tick":
			if on and fx.crowd("torch") < 4:
				var p := _at(e["x"], e["y"], 24.0)
				fx.burst(S["grain"], p, 0.2)
				fx.glow(p, S["hot"], 4.0, 0.2, 0.55, 0.07)
	return true

## What the new runes look like, each in the colour of its stone (RuneSigns): Sog draws streaks into its middle,
## Ausweichen and Vergeltung run up her as a ring, the shell of Schutz closes round her and cracks, Blut comes home as red
## drops, and with a Zuender who died bursts in the matter of the ability's element.
func _rune(e: Dictionary, S: Dictionary, on: bool) -> void:
	var x: float = e["x"]
	var y: float = e["y"]
	match String(e["t"]):
		"rune_pull":
			var n := fx.crowd("rune_pull")
			if not on or n > 5:
				return
			var c := RuneSigns.col("sog")
			var r: float = e["r"]
			var mid := _at(x, y, 10.0)
			fx.wash(x, y, r, r * 0.15, 0.36, c, 0.8 if n < 3 else 0.4, 0.12, 0.0, 0.25)
			for i in (12 if n < 3 else 6):
				var a := i * TAU / 12.0 + randf() * 0.4
				var out := Vector3(cos(a), 0.12 + 0.2 * randf(), sin(a)) * r * randf_range(0.7, 1.0) / U.UNITS_PER_M
				spells.craft.streak(mid + out, -out / 0.34, mid.y - 3.0, 0.1, 0.13, 0.32, c.lerp(S["main"], 0.4), 0.5, 0.0, 0.0, randf() * 0.08)
			if n < 2:
				fx.bend(mid, r * 0.6 / U.UNITS_PER_M, 0.4, 0.3)
		"rune_leap":
			# a bow of light from the one who was hit to the next: one can count the leaps
			var n := fx.crowd("rune_leap")
			if not on or n > 8:
				return
			var c := RuneSigns.col("sprung").lerp(S["main"], 0.3)
			var p := _at(x, y, SHOT_H)
			var way := _at(e["tx"], e["ty"], SHOT_H) - p
			var secs := 0.3
			var v := way / secs + Vector3(0.0, 11.0 * secs, 0.0)          # up and down again under a weight of 22
			for i in (7 if n < 4 else 4):
				spells.craft.streak(p, v, p.y - 3.0, 0.3 - i * 0.03, 0.28, secs + 0.05, c, 0.6 - i * 0.08, -22.0, 0.0, i * 0.02)
			fx.glow(p, c, 5.0, 0.16, 0.8, 0.12)
		"rune_extra":
			fx.audio.play("w_heavy_ring", 0.6)
			if on:
				var c := RuneSigns.col(e["rune"])
				var p := _at(x, y, CHEST_H)
				fx.ring(x, y, 12.0, 105.0, 0.34, c, 2.4, 0.04)
				fx.flash(p, c, 4.0, 5.0, 0.24)
				for i in 8:
					var a := i * TAU / 8.0
					spells.craft.streak(_at(x + cos(a) * 16.0, y + sin(a) * 16.0, 4.0), Vector3(0, 5.0, 0), -50.0, 0.09, 0.14, 0.3, c, 0.6, 0.0, 2.0, i * 0.012)
		"rune_shell":
			fx.audio.play("spell_select", 0.4)
			if on:
				var c := RuneSigns.col("schutz")
				fx.glow(_at(x, y, CHEST_H), c, 4.5, 0.3, 0.8, 0.14)
				fx.ring(x, y, 60.0, 22.0, 0.3, c, 1.8, 0.04)
		"rune_shell_hit":
			fx.audio.play("f_schild", 0.45)
			if on and fx.crowd("rune_shell_hit") < 4:
				var c := RuneSigns.col("schutz")
				var p := _at(x, y, CHEST_H)
				fx.flash(p, c, 3.5, 4.0, 0.14)
				for i in (12 if float(e["left"]) <= 0.0 else 5):
					var a := i * 2.4
					spells.craft.streak(p + Vector3(cos(a), 0.0, sin(a)) * 0.5, Vector3(cos(a) * 3.2, 1.6 + sin(i * 1.7), sin(a) * 3.2), sim.map.floor_h(x, y) / U.UNITS_PER_M, 0.09, 0.08, 0.34, c, 0.6)
		"rune_blood":
			if on:
				var c := RuneSigns.col("blut")
				var p := _at(x, y, CHEST_H)
				fx.glow(p, c, 5.0, 0.3, 0.9, 0.14)
				for i in 9:
					var a := i * TAU / 9.0 + randf() * 0.5
					var out := Vector3(cos(a), 0.35, sin(a)) * randf_range(1.5, 2.5)
					spells.craft.streak(p + out, -out / 0.42, p.y - 3.0, 0.2, 0.16, 0.4, c, 0.12, 0.0, 0.0, randf() * 0.16)
		"rune_blast":
			var n := fx.crowd("rune_blast")
			if n < 4:
				fx.audio.play(S["big"], 0.6)
			if on and n < 8:
				var r: float = e["radius"]
				_burst({"x": x, "y": y, "radius": r * (0.8 if n < 4 else 0.6), "dry": e["dry"], "big": false}, S)
				# whoever dies goes off: a glaring heart, the edge it reaches in the red of the stone, pieces thrown far out
				var c := RuneSigns.col("zuender")
				var p := _at(x, y, 22.0)
				fx.glow(p, S["hot"].lerp(c, 0.35), 8.0 if n < 4 else 5.0, 0.2, 1.5, 0.05)
				if n < 4:
					fx.ring(x, y, 8.0, r, 0.26, c, 3.0, 0.03)
					fx.flash(p, c, 5.0, 5.0, 0.2)
					for i in 10:
						var a := i * TAU / 10.0 + randf() * 0.4
						var v := Vector3(cos(a), randf_range(0.35, 0.9), sin(a)) * randf_range(5.0, 8.0)
						spells.craft.streak(p, v, sim.map.floor_h(x, y) / U.UNITS_PER_M, 0.12, 0.12, 0.36, c.lerp(S["hot"], randf() * 0.6), 0.35, -9.0, 2.0)

## The small shell of the rune Schutz while it holds: up to four lights turn round her, fewer the less is left.
func _shell() -> void:
	var W := sim.runes.work
	if W.shell <= 0.0 or not fx.mine():
		return
	var c := RuneSigns.col("schutz")
	var n := clampi(ceili(4.0 * W.shell / maxf(1.0, RuneWork.SHELL_MAX * sim.hero.max_hp)), 1, 4)
	for i in n:
		var a := fx.time * 3.4 + i * TAU / n
		fx.trails.follow("shell%d" % i, _at(sim.hero.x, sim.hero.y, 26.0 + sim.hero.jump_height) + Vector3(cos(a) * 0.8, 0.18 * sin(a * 1.5), sin(a) * 0.8), 0.45, 0.3, c, Color.WHITE.lerp(c, 0.4), 0.7, 0.8)

## Reactions (scripts/reactions): the ignition bursts out of the body in the colour of its state, the reaction itself
## is shown with the pieces of the abilities in the colours of its elements (sounds as rx_contact). First pictures of
## Claude; the drawn forms of the reactions are still missing (Bugs & Ideen).
func _reaction(e: Dictionary) -> void:
	var t: String = e["t"]
	var S := look(e["el"]) if e.has("el") else look(e["b"])
	var on := fx.enabled and not (t != "rx_fire" and fx.enabled and spells.react.event(e, S))       # below: the sound
	match t:
		"rx_ignite":
			if fx.crowd("rx_ignite") < 3:
				fx.audio.play(S["hit"], 0.6)
			if on:
				var p := _at(e["x"], e["y"], 46.0 if e["big"] else 20.0)
				var n := fx.crowd("rx_ignite_fx")
				if n <= 3:
					fx.glow(p, S["core"], 7.0, 0.12, 0.6, 0.08)
				fx.burst(S["spark"], p, 0.45 if n <= 3 else 0.2)
		"rx_react":
			if on and fx.crowd("rx_react") <= 3:
				fx.glow(_at(e["x"], e["y"], 60.0 if e["big"] else 24.0), S["light"], 4.0, 0.15, 0.6, 0.1)
		"rx_fire":
			_rx_fire(e)
		"rx_bolt":
			fx.audio.play(S["hit"], 0.5)
			if on:
				var to := _at(e["x"], e["y"], CHEST_H)
				var top := _at(e["cx"], e["cy"], 165.0)
				fx.bolt(top, to, S["body"], 2.2, 0.16, 0.5, 0.18, e["lead"])
		"rx_bolt_hit", "rx_strike", "rx_soul":
			if on and fx.crowd("rx_hit") < 4:
				var p := _at(e["x"], e["y"], CHEST_H)
				fx.glow(p, S["core"], 6.0, 0.14, 0.5, 0.08)
				fx.burst(S["spark"], p, 0.3)
		"rx_tick":
			if on and fx.crowd("pulse") < 3:
				_pulse({"x": e["x"], "y": e["y"], "r": e["r"], "kind": "flare"}, S)
		"rx_land":
			fx.audio.play(S["hit"], 0.6)
			if on:
				fx.burst(S["grain"], _at(e["x"], e["y"], 4.0), 0.6)
				ground(S, e["x"], e["y"], 1.6, 0.7)
		"rx_shatter":
			fx.audio.play(S["big"], 0.9)
			if on:
				_nova({"x": e["x"], "y": e["y"], "radius": e["r"], "big": true}, S)
		"rx_heal":
			fx.audio.play("heal_cast", 0.4)
			if on and fx.crowd("heal") < 3:
				var p := _at(e["x"], e["y"], CHEST_H)
				fx.glow(p, S["light"], 3.0, 0.3, 0.9, 0.16)
				fx.burst(S["grain"], p, 0.3)

## The moment a reaction goes off, by what it does: a burst, a ring over the ground, strokes to its targets. Less when
## much happens at once (rule 5 of "Wucht ohne Fuelle", as `crowd` for the abilities): from the fourth reaction in a
## third of a second no light of its own and half the particles; sound for the first three, the camera for the first.
func _rx_fire(e: Dictionary) -> void:
	var k: String = e["key"]
	var A := look(e["a"])
	var B := look(e["b"])
	var x: float = e["x"]
	var y: float = e["y"]
	var r: float = e["r"]
	var dry := sim.map.is_dry(x, y)
	var n := fx.crowd("rx_fire")
	var loud := n <= 3
	var on := fx.enabled
	var pts: PackedVector2Array = e["points"]
	if on and spells.react.event(e, B):
		on = false
	if on and n > 3:
		fx.burst(B["spark"], _at(x, y, CHEST_H), 0.3)
		on = false
	match k:
		"0_1":    # Dampf: a short hiss of heat, then the grey cloud breathes (no light of ice)
			if loud:
				fx.audio.play(A["cast"], 0.6)
			if on:
				var p := _at(x, y, CHEST_H)
				fx.glow(p, A["core"], 3.0, 0.14, 0.5, 0.07)
				fx.burst("steam", _at(x, y, 6.0), 0.9)
		"1_2":    # Splitter: a small shatter of ice; its six shards fly on as faint lights (Reactions.pictures)
			var I := look(1)
			if loud:
				fx.audio.play(I["hit"], 0.8)
			if on:
				var p := _at(x, y, 16.0)
				fx.glow(p, I["core"], 5.0, 0.12, 0.7, 0.08)
				fx.burst(I["spark"], p, 0.8)
				ground(I, x, y, 0.8, 0.6)
		"0_2", "4_6":
			if loud:
				fx.audio.play(A["big"], 0.9)
			if on:
				_burst({"x": x, "y": y, "radius": r, "dry": dry, "big": true}, A if k != "4_6" else look(4))
		"1_4", "2_4", "2_6":
			if loud:
				fx.audio.play(B["big"], 0.9)
			if on:
				_nova({"x": x, "y": y, "radius": r, "big": true}, look(1) if k == "1_4" else (look(2) if k == "2_4" else look(6)))
		"1_5", "2_5":
			var L := look(5) if k == "1_5" else look(2)
			if loud:
				fx.audio.play(L["big"], 0.8)
			if on:
				if k == "1_5":
					_chain({"points": pts, "x": x, "y": y, "big": false, "forks": []}, L)
				else:
					for p in pts:
						_sky({"x": p.x, "y": p.y, "radius": 0.0}, L)
		"0_5", "3_5":
			if loud:
				fx.audio.play("heal_cast", 0.6)
			if on:
				var p := _at(x, y, CHEST_H)
				fx.glow(p, look(5)["light"], 6.0, 0.3, 1.2, 0.16)
				fx.burst(look(5)["spark"], p, 0.6)
		_:
			if loud:
				fx.audio.play(A["cast"], 0.7)
			if on:
				var p := _at(x, y, CHEST_H)
				fx.glow(p, A["core"], 6.0, 0.2, 0.8, 0.1)
				fx.flash(p, B["body"], 6.0, 5.0, 0.2)
				if r > 0.0:
					fx.wash(x, y, r * 0.15, r, 0.22, B["body"], 1.0, 0.16, 0.05, 0.25)

## Who falls to an element leaves a little of it: splinters of ice, a last crackle (fire: embers, in fx.gd).
func _death(e: Dictionary) -> void:
	var k: int = e["kind"]
	if not fx.enabled or k < 2 or k > EL_NAMES.size():
		return
	var n := fx.crowd("eldeath")
	if n < 6:
		var S := look(k - 1)
		fx.burst(S["grain"], U.to3(e["x"], e["y"], sim.map.floor_h(e["x"], e["y"]) + 12.0), 0.35 if n < 4 else 0.15)

## Geschoss: the shot bursts. A small white-hot core, sparks low over the ground, the trace of the element. From
## rank 6 it is a big hit: its light runs out over the ground and the air bends once.
func _burst(e: Dictionary, S: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = e["y"]
	var dry: bool = e["dry"]
	var big: bool = e["big"]
	var fh := sim.map.floor_h(x, y)
	var floor_p := U.to3(x, y, fh + (0.0 if dry else sim.map.water_h))
	var core := floor_p + Vector3(0, 0.35, 0)
	var r: float = e["radius"] / U.UNITS_PER_M
	var n := fx.crowd("impact")
	var share := 1.0 if n < 4 else 0.5
	var lit := n < 4
	var main: Color = S["main"]
	fx.glow(core, Color(1, 0.9, 0.75).lerp(S["core"], 0.0 if int(S["el"]) == 0 else 1.0), 1.4, 0.3, 0.8 if not big else 1.1, 0.07)
	if lit:
		fx.flash(core + Vector3(0, 0.5, 0), main.lerp(Color(1.0, 0.55, 0.22), 1.0 if int(S["el"]) == 0 else 0.0), 16.0, minf(r * 4.5, 14.0), 0.32)
	fx.burst(S["spark"], core, share)
	fx.burst(S["grain"], floor_p + Vector3(0, 0.1, 0), share)
	gas(S, core + Vector3(0, 0.15, 0), minf(r * 2.5, 5.5), 0.95 if big else 0.8, share)
	if big or n < 3:
		skirt(S, x, y, minf(r * 2.8, 6.5), 0.9, 0.9 if big else 0.6)
	if big:
		fx.wash(x, y, float(e["radius"]) * 0.15, e["radius"], 0.26, main, 1.4, 0.18, 0.06, 0.2)
		if lit:
			fx.bend(core, r * 1.2, 0.7, 0.22)
	ground(S, x, y, minf(r * 2.2, 7.0))

## Kette: the stroke leaves her hand and jumps from enemy to enemy. Every link is a thin line that lives for a
## moment; where it lands a small core flashes and sparks skip away. Later links show less.
func _chain(e: Dictionary, S: Dictionary) -> void:
	var pts: PackedVector2Array = e["points"]
	var n := pts.size()
	if n == 0:
		return
	var big: bool = e["big"]
	var gap := minf(0.03, 0.3 / n)
	# chain after chain (Rundum, Salve): only the first two are drawn to their end, of the others the start
	var crowd := fx.crowd("chain")
	if crowd > 2:
		n = mini(n, 6 if crowd < 8 else 3)
		big = false
	var from := _at(e["x"], e["y"], HAND_H)
	var body: Color = S["body"]
	for k in n:
		var p: Vector2 = pts[k]
		var to := _at(p.x, p.y, CHEST_H)
		var length := from.distance_to(to)
		var delay := k * gap
		var first := k == 0
		if int(S["el"]) != 2:
			bodies.dart(S, from, to, delay)        # lines only for lightning (user 22.12.2026)
		else:
			fx.bolt(from, to, body, 2.4 if first else 1.8, 0.2 if first else 0.15, clampf(length * 0.11, 0.1, 0.5), 0.16, delay)
			if first:
				fx.bolt(from, to, body, 1.0, 0.12, clampf(length * 0.2, 0.2, 0.8), 0.12, delay, 30.0)       # a fainter second line beside it
		_after(delay, _strike.bind(S, p, k, big and first))
		from = to
	# the big step: a strike also leaps to the enemies around its target, as short thin forks
	for fk in (e["forks"] if crowd <= 2 else PackedVector3Array()):
		var k := int(fk.x)
		if k < n:
			var a := _at(pts[k].x, pts[k].y, CHEST_H)
			var b := _at(fk.y, fk.z, 14.0)
			if int(S["el"]) != 2:
				bodies.dart(S, a, b, k * gap)
			else:
				fx.bolt(a, b, body, 1.2, 0.09, clampf(a.distance_to(b) * 0.16, 0.06, 0.25), 0.12, k * gap, 30.0)

func _strike(S: Dictionary, p: Vector2, k: int, big: bool) -> void:
	var at := _at(p.x, p.y, CHEST_H)
	var n := fx.crowd("strike")
	if k < 3 or k % 3 == 0:
		fx.glow(at, S["core"], 7.0 if k == 0 else 5.0, 0.16, 0.6 if k == 0 else 0.42, 0.07)
	if n < 5:
		fx.burst(S["spark"], at, 0.5 if n < 3 else 0.22)
	if k == 0 or (k % 5 == 0 and n < 6):
		fx.flash(at + Vector3(0, 0.3, 0), S["body"], 9.0 if k == 0 else 5.0, 6.0 if k == 0 else 4.0, 0.2)
	if k == 0:
		ground(S, p.x, p.y, 2.2, 0.8)
	elif k % 4 == 0:
		fx.world.ripple(p.x, p.y, 0.4)
	if big:
		# the big step: the first strike is a big hit, the air bends once
		fx.glow(at, S["body"], 2.0, 0.5, 1.8, 0.14)
		fx.bend(at, 2.6, 0.6, 0.18)

## Nova: the light of the element runs out over the ground from her feet, ragged and without a line, and the ground
## keeps its trace (frost on stone, a skin of ice on water). From rank 6 it is a big hit.
func _nova(e: Dictionary, S: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = e["y"]
	var radius: float = e["radius"]
	var r := radius / U.UNITS_PER_M
	var big: bool = e["big"]
	var core := _at(x, y, 12.0)
	fx.wash(x, y, radius * 0.08, radius * 1.04, e.get("dur", 0.2), S["body"], 1.0 if big else 1.3, 0.09 if big else 0.14, 0.04, 0.3)
	fx.glow(core, S["core"], 8.0, 0.3, 1.0, 0.08)
	fx.flash(core + Vector3(0, 0.5, 0), S["body"], 12.0, minf(r * 2.2, 13.0), 0.3)
	fx.burst(S["spark"], core, 1.0)
	fx.burst(S["grain"], core, 0.8)
	skirt(S, x, y, minf(r * 2.3, 11.0), 1.0, 1.0 if big else 0.75)
	if big:
		fx.bend(core, r * 0.9, 0.6, 0.24)
	if int(S["el"]) != 1:
		ground(S, x, y, minf(r * 1.6, 10.0), 0.5)
	elif sim.map.is_dry(x, y):
		fx.mark(x, y, minf(r * 2.0, 13.0), 1.1, 0.0, 0.4, 1.9, S["light"], "rime", 2.4)
	else:
		# the water takes a skin of ice for a moment
		fx.world.ripple(x, y, 1.0)
		fx.wash(x, y, radius * 0.3, radius, 0.2, S["light"], 0.5, 0.2, 0.4, 1.0)

## A stroke from the sky into one enemy: a thin line falls, the core flashes where it lands, the ground keeps a trace.
## With a radius it also runs out over the ground around it (Donnerkeil from rank 6).
func _sky(e: Dictionary, S: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = e["y"]
	var at := _at(x, y, CHEST_H)
	var top := at + Vector3(randf_range(-0.6, 0.6), 9.0, randf_range(-0.4, 0.4))
	fx.bolt(top, at, S["body"], 2.6, 0.22, 0.7, 0.2)
	fx.bolt(top, at, S["body"], 1.0, 0.12, 1.1, 0.14, 0.0, 30.0)
	fx.glow(at, S["core"], 9.0, 0.2, 0.9, 0.08)
	fx.flash(at + Vector3(0, 0.6, 0), S["body"], 14.0, 9.0, 0.24)
	fx.burst(S["spark"], at, 0.8)
	gas(S, at, 1.8, 0.7, 0.8)
	var rad: float = e["radius"]
	if rad > 0.0:
		fx.wash(x, y, rad * 0.2, rad * 1.1, 0.16, S["body"], 1.3, 0.16, 0.05, 0.2)
		fx.bend(at, rad / U.UNITS_PER_M * 1.2, 0.5, 0.18)
	ground(S, x, y, 2.4, 0.9)

## Aura: a spark leaves her and jumps on. Thinner than a cast stroke and one link after the other.
func _spark(e: Dictionary, S: Dictionary) -> void:
	var pts: PackedVector2Array = e["points"]
	var from := _at(e["x"], e["y"], HAND_H)
	var gap: float = e["gap"]
	for k in pts.size():
		var p: Vector2 = pts[k]
		var to := _at(p.x, p.y, 14.0)
		if int(S["el"]) != 2:
			bodies.dart(S, from, to, k * gap)
		else:
			fx.bolt(from, to, S["body"], 1.5, 0.13, clampf(from.distance_to(to) * 0.12, 0.08, 0.35), 0.18, k * gap, 26.0)
		_after(k * gap, _spark_hit.bind(S, p, k))
		from = to

func _spark_hit(S: Dictionary, p: Vector2, k: int) -> void:
	var at := _at(p.x, p.y, 14.0)
	fx.glow(at, S["core"], 5.0, 0.12, 0.4, 0.06)
	if fx.crowd("spark_hit") < 5:
		fx.burst(S["spark"], at, 0.25)
	if k == 0:
		fx.flash(at + Vector3(0, 0.3, 0), S["body"], 4.0, 3.5, 0.16)

## Schild: the shell breaks. Its splinters fly low and far, the cold runs out over the ground once.
func _shield_break(e: Dictionary, S: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = e["y"]
	var radius: float = e["radius"]
	var core := _at(x, y, 26.0)
	fx.glow(core, S["core"], 8.0, 0.4, 1.3, 0.09)
	fx.flash(core, S["body"], 11.0, 7.0, 0.28)
	fx.burst(S["spark"], core, 1.0)
	fx.burst(S["spark"], core + Vector3(0, -0.3, 0), 0.7)
	fx.burst(S["grain"], core, 0.8)
	gas(S, core, 2.2, 0.9)
	skirt(S, x, y, radius / U.UNITS_PER_M * 2.2, 0.9, 0.8)
	fx.wash(x, y, radius * 0.15, radius * 1.05, 0.18, S["body"], 1.3, 0.16, 0.06, 0.3)
	ground(S, x, y, radius / U.UNITS_PER_M * 1.5, 0.8)

## Faecher of fire: one tick of the breath. Flames leave her hand in the cone, its light stands over the ground
## in front of her, and now and then the ground keeps a glowing trace.
func _breath(e: Dictionary, S: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = e["y"]
	var dir: float = e["dir"]
	var cone: float = e["len"]
	var hand := _at(x + U.ldx(10.0, dir), y + U.ldy(10.0, dir), HAND_H - 6.0)
	# gas that leaves her hand burning, swells as it slows and goes up in smoke
	var far := cone / U.UNITS_PER_M
	for i in 6:
		var a := dir + randf_range(-0.9, 0.9) * float(e["half"])
		var way := FxBodies.yaw(a) * Vector3.RIGHT
		fx.matter.blast(hand + way * randf_range(0.2, 0.6), far * randf_range(0.42, 0.66), randf_range(0.42, 0.62), S["main"], Color(Fx.SOOT, 0.3), 1.0,
			way * far * randf_range(1.6, 3.0), 0.42)
	fx.glow(hand, S["hot"], 4.0, 0.2, 0.45, 0.12)
	var mx := x + U.ldx(cone * 0.5, dir)
	var my := y + U.ldy(cone * 0.5, dir)
	fx.flash(_at(mx, my, 24.0), S["main"], 6.0, cone / U.UNITS_PER_M * 1.3, 0.22)
	if fx.crowd("breath_mark") < 2:
		var d := cone * randf_range(0.45, 0.9)
		var a := dir + randf_range(-0.6, 0.6) * float(e["half"])
		var gx := x + U.ldx(d, a)
		var gy := y + U.ldy(d, a)
		if sim.map.is_dry(gx, gy):
			fx.mark(gx, gy, 1.4, 3.5, 0.35, 0.1, 2.2, S["main"])

## Faecher of shadow: one rip. Three thin claws tear across the space in front of her, crossing the line of aim at a
## slant that turns with every rip.
func _claw(e: Dictionary, S: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = e["y"]
	var dir: float = e["dir"]
	var reach: float = e["reach"]
	var k: int = e["rip"]
	var cx := x + U.ldx(reach * 0.55, dir)
	var cy := y + U.ldy(reach * 0.55, dir)
	var across := dir + 90.0 + (32.0 if k % 2 == 1 else -32.0)
	var half := reach * 0.5
	for j in 3:
		var off := (j - 1) * 9.0
		var ox := cx + U.ldx(off, dir)
		var oy := cy + U.ldy(off, dir)
		var a := _at(ox + U.ldx(half, across), oy + U.ldy(half, across), 26.0 - j * 3.0)
		var b := _at(ox - U.ldx(half, across), oy - U.ldy(half, across), 10.0 - j * 2.0)
		fx.bolt(a, b, S["light"], 2.4, 0.06, 0.03, 0.2, j * 0.02, 6.0)
	fx.glow(_at(cx, cy, 18.0), S["body"], 2.5, 0.4, 1.1, 0.14)

## Faecher of light: a star is stepped on and a pillar of light rises from it; its light runs out over the ground.
func _pillar(e: Dictionary, S: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = e["y"]
	var r: float = e["radius"]
	var foot := _at(x, y, 1.0)
	var top := foot + Vector3(0, 4.2, 0)
	fx.bolt(foot, top, S["light"], 2.0, 0.42, 0.0, 0.34, 0.0, 4.0)
	fx.bolt(foot, top, S["core"], 3.0, 0.12, 0.02, 0.26, 0.0, 8.0)
	fx.glow(foot + Vector3(0, 0.3, 0), S["core"], 7.0, 0.3, 1.0, 0.1)
	fx.flash(foot + Vector3(0, 1.2, 0), S["body"], 9.0, 6.0, 0.26)
	if e.get("big", false):
		# the Sonnenurteil: a broad column of light, the air bends, its light runs out over the whole circle
		fx.bolt(foot, foot + Vector3(0, 9.0, 0), S["light"], 2.4, 1.4, 0.0, 0.5, 0.0, 3.0)
		fx.bolt(foot, foot + Vector3(0, 9.0, 0), S["core"], 3.4, 0.5, 0.02, 0.4, 0.0, 6.0)
		fx.flash(foot + Vector3(0, 2.0, 0), S["light"], 16.0, minf(r / U.UNITS_PER_M * 1.6, 16.0), 0.4)
		fx.bend(foot + Vector3(0, 0.6, 0), r / U.UNITS_PER_M, 0.6, 0.26)
		fx.burst(S["spark"], foot + Vector3(0, 0.4, 0), 1.0)
		fx.wash(x, y, r * 0.1, r * 1.05, 0.22, S["body"], 1.4, 0.2, 0.1, 0.35)
		ground(S, x, y, minf(r / U.UNITS_PER_M * 1.4, 10.0), 0.8)
	elif fx.crowd("pillar_fx") < 4:
		fx.burst(S["grain"], foot + Vector3(0, 0.2, 0), 0.5)
		fx.wash(x, y, r * 0.2, r * 1.1, 0.2, S["body"], 1.1, 0.2, 0.08, 0.2)

## A point on the line of a Strahl, u from 0 (her hand) to 1 (its end), at height h (art pixels).
func _on_line(e: Dictionary, u: float, h: float) -> Vector3:
	return _at(lerpf(e["x"], e["bx"], u), lerpf(e["y"], e["by"], u), h)

## Strahl: a line of the element. "lance" thrusts straight and white-hot through the whole line at once; "lash" runs
## out as a whip in pieces and leaves a glowing strip; "mark" is the thin warning line of the Blitzschneise that stands
## until "gash", the mighty strike along it; "mirror" is one piece of the Spiegelstrahl; "scythe" runs along the line
## as a dark sweep.
func _line(e: Dictionary, S: Dictionary) -> void:
	var st: String = e["style"]
	var w: float = e["w"] / U.UNITS_PER_M
	var a := _on_line(e, 0.0, HAND_H - 6.0)
	var b := _on_line(e, 1.0, 16.0)
	var length := a.distance_to(b)
	var sweep: float = e.get("sweep", 0.0)
	match st:
		"mark":
			# stands thin and quiet until the strike falls (three strokes one after the other, each fades)
			for k in 3:
				fx.bolt(a, b, S["light"], 1.4, 0.025, 0.06, sweep * 0.4, k * sweep * 0.32, 9.0)
		"gash":
			fx.bolt(a, b, S["body"], 4.0, clampf(w * 0.7, 0.18, 0.6), 0.28, 0.32)
			fx.bolt(a, b, S["body"], 1.6, 0.1, 0.6, 0.24, 0.0, 30.0)
			for k in 4:
				var p := _on_line(e, 0.2 + k * 0.22, 12.0)
				fx.glow(p, S["core"], 7.0, 0.2, 0.9, 0.1)
				fx.burst(S["spark"], p, 0.5)
				ground(S, lerpf(e["x"], e["bx"], 0.2 + k * 0.22), lerpf(e["y"], e["by"], 0.2 + k * 0.22), 1.8, 0.7)
			fx.flash(_on_line(e, 0.5, 30.0), S["body"], 16.0, length * 0.7, 0.3)
			fx.bend(_on_line(e, 0.5, 14.0), minf(length * 0.4, 5.0), 0.5, 0.22)
		"lash", "scythe":
			# the line runs out in pieces, each a moment after the one before
			var n := 6
			var col: Color = S["main"] if st == "lash" else S["light"]
			for k in n:
				var p0 := _on_line(e, float(k) / n, HAND_H - 6.0 - k * 2.0)
				var p1 := _on_line(e, float(k + 1) / n, HAND_H - 8.0 - k * 2.0)
				fx.bolt(p0, p1, col, 2.6, 0.12 if st == "lash" else 0.08, 0.12 if st == "lash" else 0.04, 0.26, sweep * k / n, 12.0)
				_after(sweep * (k + 1) / n, fx.glow.bind(p1, S["core"], 5.0, 0.15, 0.5, 0.08))
			if st == "lash":
				# the strip burns where it struck
				for k in 4:
					var u := 0.15 + k * 0.25
					var gx: float = lerpf(e["x"], e["bx"], u)
					var gy: float = lerpf(e["y"], e["by"], u)
					if sim.map.is_dry(gx, gy):
						_after(sweep * u, fx.mark.bind(gx, gy, 1.6, 5.0, 0.5, 2.6, 3.2, S["main"]))
		"mirror":
			fx.bolt(a if int(e.get("k", 1)) == 1 else _on_line(e, 0.0, 16.0), b, S["light"], 2.6, clampf(w * 0.5, 0.1, 0.3), 0.0, 0.3, 0.0, 6.0)
			fx.bolt(a if int(e.get("k", 1)) == 1 else _on_line(e, 0.0, 16.0), b, S["core"], 3.0, 0.05, 0.02, 0.22)
			fx.glow(b, S["core"], 7.0, 0.2, 0.9, 0.1)
			fx.flash(b + Vector3(0, 0.4, 0), S["body"], 8.0, 5.0, 0.2)
		_:
			# the lance: one white-hot thrust through the whole line
			fx.bolt(a, b, S["light"], 3.0, clampf(w * 0.45, 0.1, 0.45), 0.0, 0.2, 0.0, 4.0)
			fx.bolt(a, b, S["core"], 3.5, 0.05, 0.01, 0.16)
			fx.flash(_on_line(e, 0.5, 26.0), S["body"], 9.0, length * 0.6, 0.18)
			for k in 3:
				fx.burst(S["spark"], _on_line(e, 0.3 + k * 0.3, 16.0), 0.3)
	fx.glow(a, S["hot"], 5.0, 0.2, 0.6, 0.1)

## Flammenpeitsche: a tick of the burning strip: embers rise at a few places along it.
func _strip(e: Dictionary, S: Dictionary) -> void:
	for k in 3:
		var u := randf_range(0.1, 0.95)
		fx.burst(S["grain"], _on_line(e, u, 4.0), 0.35)
	fx.glow(_on_line(e, randf_range(0.3, 0.8), 6.0), S["hot"], 3.0, 0.4, 1.0, 0.3)

## Erdspalte: the ground tears open along the line (dark cracks that hold until it closes) and closes with a heavy
## blow, throwing grit up all along it.
func _rift(e: Dictionary, S: Dictionary) -> void:
	var n := 5
	var size: float = clampf(e["w"] / U.UNITS_PER_M * 3.2, 1.6, 3.4)
	if not e["close"]:
		var sweep: float = e.get("sweep", 0.2)
		for k in n:
			var u := (k + 0.5) / n
			var gx: float = lerpf(e["x"], e["bx"], u)
			var gy: float = lerpf(e["y"], e["by"], u)
			_after(sweep * u, fx.mark.bind(gx, gy, size, 1.6, 0.75, float(e.get("hold", 1.2)), float(e.get("hold", 1.2)) + 0.8, S["body"], "cracks", 0.4))
			_after(sweep * u, fx.burst.bind(S["grain"], _on_line(e, u, 3.0), 0.4))
		return
	for k in n:
		var u := (k + 0.5) / n
		var p := _on_line(e, u, 4.0)
		fx.burst(S["grain"], p, 0.7)
		fx.glow(p, S["light"], 3.0, 0.3, 1.0, 0.12)
	fx.flash(_on_line(e, 0.5, 20.0), S["body"], 10.0, 8.0, 0.24)

## Kette of light: the field between the stars of the sign flares; each star lights up once more.
func _flare(e: Dictionary, S: Dictionary) -> void:
	var r: float = e["radius"]
	fx.wash(e["x"], e["y"], r * 0.2, r * 1.15, 0.24, S["body"], 1.4, 0.3, 0.12, 0.25)
	fx.flash(_at(e["x"], e["y"], 30.0), S["light"], 14.0, r / U.UNITS_PER_M * 2.0, 0.3)
	for p in e["points"]:
		fx.glow(_at(p.x, p.y, 14.0), S["core"], 7.0, 0.2, 0.8, 0.12)
		if fx.crowd("flare_star") < 8:
			fx.burst(S["grain"], _at(p.x, p.y, 6.0), 0.4)

# ---------------------------------------------------------------- every frame

## Blitzkaefig: a stroke jumps from the wall of the cage into the enemy that touched it.
func _zap(e: Dictionary, S: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = e["y"]
	var a := U.pdir(e["cx"], e["cy"], x, y)
	var from := _at(e["cx"] + U.ldx(e["r"], a), e["cy"] + U.ldy(e["r"], a), 6.0)
	var to := _at(x, y, CHEST_H)
	fx.bolt(from + Vector3(0, 1.4, 0), to, S["body"], 2.4, 0.12, 0.3, 0.16)
	fx.glow(to, S["core"], 6.0, 0.14, 0.5, 0.07)
	if fx.crowd("zap_fx") < 4:
		fx.burst(S["spark"], to, 0.35)
		fx.flash(to + Vector3(0, 0.3, 0), S["body"], 5.0, 4.0, 0.16)

## Dreibeben: one band breaks. Its light runs over the ground from its inner to its outer rim, rock bursts out of the
## ground at its feet, the ground keeps cracks; the third and heaviest band bends the air.
func _quake(e: Dictionary, S: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = e["y"]
	var r0: float = e["r0"]
	var r1: float = e["r1"]
	var k: int = e["k"]
	fx.wash(x, y, r0, r1 * 1.04, 0.14, S["body"], 1.7 + 0.35 * k, 0.22, 0.04, 0.2)
	# rock teeth jump out of the band, taller from band to band, with dust at their feet
	var n := 6 + 3 * k
	for i in n:
		var ang := (float(i) + randf() * 0.6) * 360.0 / n
		var rr := lerpf(maxf(r0, r1 * 0.3), r1, randf_range(0.35, 0.95))
		var px := x + U.ldx(rr, ang)
		var py := y + U.ldy(rr, ang)
		var foot := _at(px, py, 0.0)
		fx.bolt(foot, foot + Vector3(0, 0.7 + 0.35 * k + randf() * 0.4, 0), S["light"], 2.0, 0.26 + 0.06 * k, 0.03, 0.42)
		fx.burst(S["grain"], _at(px, py, 4.0), 0.5 + 0.2 * k)
		if i % 2 == 0:
			ground(S, px, py, 1.6 + 0.4 * k, 0.8)
	fx.flash(_at(x, y, 20.0), S["light"], 6.0 + 3.0 * k, minf(r1 / U.UNITS_PER_M * 1.5, 12.0), 0.25)
	if k == 2:
		fx.bend(_at(x, y, 10.0), r1 / U.UNITS_PER_M * 0.8, 0.5, 0.22)

## Flaeche: one thrust of the field. Spikes stand up all over it (Dornenfeld), flames leap up (Flaechenbrand).
func _pulse(e: Dictionary, S: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = e["y"]
	var r: float = e["r"]
	var spikes: bool = e["kind"] == "spikes"
	var n := clampi(int(r / (12.0 if spikes else 30.0)), 5 if spikes else 3, 22 if spikes else 8)
	for i in n:
		var ang := randf() * 360.0
		var rr := r * sqrt(randf()) * 0.92
		var px := x + U.ldx(rr, ang)
		var py := y + U.ldy(rr, ang)
		if spikes:
			var foot := _at(px, py, 0.0)
			fx.bolt(foot, foot + Vector3(0, 0.45 + randf() * 0.4, 0), S["light"], 2.4, 0.09, 0.0, 0.24)
			if i % 4 == 0:
				fx.burst(S["grain"], _at(px, py, 3.0), 0.25)
		else:
			spells.leap(S, px, py)
	if spikes:
		fx.flash(_at(x, y, 16.0), S["light"], 3.0, minf(r / U.UNITS_PER_M * 1.4, 9.0), 0.16)

## Spannungsfeld: every enemy in the field sparks to another one.
func _arcs(e: Dictionary, S: Dictionary) -> void:
	var k := 0
	for a in e["arcs"]:
		var from := _at(a[0], a[1], CHEST_H)
		var to := _at(a[2], a[3], CHEST_H)
		fx.bolt(from, to, S["body"], 2.0, 0.08, clampf(from.distance_to(to) * 0.15, 0.08, 0.4), 0.14, k * 0.012)
		if k < 4:
			fx.glow(to, S["core"], 5.0, 0.12, 0.4, 0.07)
		k += 1

func frame(dt: float) -> void:
	var i := later.size() - 1
	while i >= 0:
		later[i][0] -= dt
		if later[i][0] <= 0.0:
			var call: Callable = later[i][1]
			later.remove_at(i)
			call.call()
		i -= 1
	aura_pulse = maxf(0.0, aura_pulse - dt)
	creatures.begin()
	bodies.update(dt)
	bodies.shield(sim.abilities.of_form("schild"))
	bodies.companion(sim.abilities.of_form("begleiter"), dt)
	_things()
	_moth(dt)
	_shell()
	creatures.end()
	_aura()
	_worn()
	_frozen()

## What the abilities hold in the world (Form.things): a shot in flight is a small white-hot head with a light that
## travels with it and a short wake of its element; a field is a restless light of the element on the ground with a
## low light over it (no edge, no ring line); a rock is a ball of the element's matter that rolls and crumbles.
func _things() -> void:
	var seen := {}
	if fx.mine():
		for f: Form in sim.abilities.active + sim.abilities.passive + sim.abilities.leavings():
			var S := look(f.el)
			for t in f.pictures():
				_show(seen, ("r%d:%d" if f.part_of else "%d:%d") % [f.id, t["id"]], S, t, "%s:%d" % [f.key, f.el])
		# the souls of the fallen that fly from the blade to their next enemy (dark element of her weapon)
		var i := 0
		for s in sim.wel.souls:
			_show(seen, "soul:%d" % i, look(6), {"id": i, "x": s["x"], "y": s["y"] + 10.0, "h": 22.0, "look": "shot", "rx": "jump", "el": 6}, "rx:6")
			i += 1
		# what the reactions leave: each picture carries the element of its matter
		var steams := 0
		for t in sim.reactions.pictures(sim):
			if t["look"] == "steam" and not _steam_seen(t, steams):
				continue
			steams += 1 if t["look"] == "steam" else 0
			_show(seen, "rx:%d" % t["id"], look(t["el"]), t, "rx:%d" % t["el"])
		# the bolts and falling stars of the Arkanistin's staff, in steel (her spells have no element yet)
		for t in sim.arcane.pictures():
			_show(seen, "ar:%d" % t["id"], arcane_look(), t, "ar:-1")
	var lit := 0                       # with many things at once only the oldest carry a light of their own
	for id in shots.keys():
		if seen.has(id):
			if fx.busy and shots[id].has("light") and shots[id]["light"].visible:
				lit += 1
				shots[id]["light"].visible = lit <= LIGHTS_BUSY
		else:
			var b: Dictionary = shots[id]
			if b.has("body"):
				bodies.release(b["body"])
				shots.erase(id)
				continue
			_off(b)
			shots.erase(id)

## Fire and ice with many runes leave dozens of clouds: so many are drawn, the oldest first; one that takes a free place
## later comes up softly. All of them bite and slow as ever.
func _steam_seen(t: Dictionary, drawn: int) -> bool:
	if drawn >= STEAMS_SEEN:
		return false
	var id := "rx:%d" % t["id"]
	if not shots.has(id):
		_steam_from[t["id"]] = fx.time
		if _steam_from.size() > 200:
			_steam_from.clear()
	t["k"] *= clampf((fx.time - float(_steam_from.get(t["id"], 0.0))) / 0.4, 0.05, 1.0)
	return true

## Puts the shared nodes of a thing out and back into their pool.
func _off(b: Dictionary) -> void:
	if b.has("extra"):
		bodies.release(b["extra"])
		b.erase("extra")
	for k in ["light", "glow", "halo", "plane", "ball", "left", "right"]:
		if b.has(k):
			b[k].visible = false
	if b.has("wake"):
		b["wake"].emitting = false
	for n in b.get("strips", []) + b.get("dots", []):
		n.visible = false
	(_shot_pool[b["pool"]] as Array).append(b)

func _show(seen: Dictionary, id: String, S: Dictionary, t: Dictionary, kind: String = "") -> void:
	var lk: String = t.get("look", "shot")
	if t.get("home", false) and lk in ["shot", "rock"]:       # with the rune Echo it is on its way back to her
		fx.trails.follow("home" + id, _at(t["x"], t["y"], t.get("h", SHOT_H)), 1.0, 0.55, RuneSigns.col("echo"), ECHO_LIGHT, 0.95, 0.95)
	var extra := {}              # bodies that stand beside the shared picture (flames on a field, say)
	if kind != "":
		var st: Dictionary = bodies.new_state()
		if shots.has(id):
			st = shots[id].get("body", shots[id].get("extra", st))
		if spells.show(kind, S, st, t) or bodies.show(kind, S, st, t):
			seen[id] = true
			if not (shots.has(id) and shots[id].has("body")):
				if shots.has(id):
					_off(shots[id])
				shots[id] = {"body": st}
			return
		if not (st["nodes"].is_empty() and st["own"].is_empty()):
			extra = st
	if lk == "":
		if not extra.is_empty():
			bodies.release(extra)
		return
	seen[id] = true
	# a thing may change its picture (a flying bud becomes a field): the old nodes go back first
	if shots.has(id) and shots[id].get("lk", "") != lk:
		if shots[id].has("body"):
			bodies.release(shots[id]["body"])
		else:
			_off(shots[id])
		shots.erase(id)
	if not shots.has(id):
		shots[id] = _set_new(lk, S)
		shots[id]["lk"] = lk
	var b: Dictionary = shots[id]
	if not extra.is_empty():
		b["extra"] = extra
	match lk:
		"field":
			_field(b, S, t)
		"rock":
			_rock(b, S, t)
		"blades":
			_blades(b, S, t)
		"links":
			_links(b, S, t)
		"spokes":
			_spokes(b, S, t)
		"ring":
			_ring(b, S, t)
		"dots":
			_dots(b, S, t)
		"front":
			_front(b, S, t)
		"steam":
			_steam(b, t)
		_:
			_shot(b, t)

## A cloud of steam of a reaction: every half second it breathes wisps at a place within it, while the budget of wisps
## alive at once allows (the oldest emitter is never cut off while its wisps live).
func _steam(b: Dictionary, t: Dictionary) -> void:
	var now: float = fx.time
	if now < float(b.get("next", 0.0)) or t.get("k", 1.0) < 0.3:
		return
	b["next"] = now + STEAM_EVERY
	var keep: Array = []
	for s in _steam_t:
		if now - s < STEAM_LIFE:
			keep.append(s)
	_steam_t = keep
	if _steam_t.size() >= STEAM_PUFFS:
		return
	_steam_t.append(now)
	var r: float = t["r"]
	var a := fmod(float(t["id"]) * 2.39 + now * 1.7, TAU)
	var d := r * 0.45 * (0.3 + 0.7 * absf(sin(now * 2.3 + float(t["id"]))))
	var x: float = t["x"] + cos(a) * d
	var y: float = t["y"] + sin(a) * d * 0.8
	var fh := sim.map.surface_h(x, y)
	fx.burst("rx_steam", U.to3(x, y, fh + 4.0), 1.0, rad_to_deg(a))

func _shot(b: Dictionary, t: Dictionary) -> void:
	var p := _at(t["x"], t["y"], t.get("h", SHOT_H))
	var sz: float = t.get("s", 1.0)
	var flick := 0.9 + 0.1 * sin(fx.time * 47.0 + float(t["id"]))
	var l: OmniLight3D = b["light"]
	l.position = p + Vector3(0, 0.25, 0)
	var lit: float = t.get("lit", 1.0)
	l.light_energy = 4.5 * flick * minf(sz, 1.4) * lit
	l.omni_range = 4.5 * minf(sz, 1.4) * (0.6 + 0.4 * lit)
	l.visible = lit > 0.0
	var g: MeshInstance3D = b["glow"]
	g.position = p
	var gs: float = 0.34 * flick * sz
	g.scale = Vector3(gs, gs, gs)
	g.visible = true
	var h: MeshInstance3D = b["halo"]
	h.position = p
	h.scale = Vector3(1.5, 1.5, 1.5) * sz
	h.visible = true
	var w: GPUParticles3D = b["wake"]
	w.global_position = p
	w.emitting = true
	if t.get("flare", false):
		var tk := int(fx.time * 14.0)
		if tk != int(b.get("tk", -1)):
			b["tk"] = tk
			fx.burst("flare", _at(t["x"], t["y"], 2.0), 0.35)

func _field(b: Dictionary, S: Dictionary, t: Dictionary) -> void:
	var x: float = t["x"]
	var y: float = t["y"]
	var k: float = t.get("k", 1.0)
	var fh := sim.map.surface_h(x, y)
	var m: float = float(t["r"]) / U.UNITS_PER_M * 1.08
	var pl: MeshInstance3D = b["plane"]
	pl.visible = true
	pl.transform = Transform3D(Basis(Vector3.UP, float(t["id"]) * 1.3) * Basis.from_scale(Vector3(m, 1, m)), U.to3(x, y, fh + 2.0))
	var c: Color = S["body"]
	pl.set_instance_shader_parameter("tint", Color(c.r * 1.2, c.g * 1.2, c.b * 1.2, 1.0))
	pl.set_instance_shader_parameter("wave", Vector4(1.4, 0.2, 0.0, (0.06 + 0.16 * sin(fx.time * 3.0 + float(t["id"])) * 0.5 + 0.08) * k))
	var l: OmniLight3D = b["light"]
	l.visible = float(t.get("lit", 1.0)) > 0.0
	l.position = _at(x, y, 10.0)
	l.light_energy = 0.8 * k
	l.omni_range = maxf(1.5, m * 1.4)
	var g: MeshInstance3D = b["glow"]
	g.visible = t.get("core", false)
	if g.visible:
		g.position = _at(x, y, 7.0)
		var gs := 0.22 * (0.6 + 0.4 * k)
		g.scale = Vector3(gs, gs, gs)

func _rock(b: Dictionary, S: Dictionary, t: Dictionary) -> void:
	var r: float = float(t["r"]) / U.UNITS_PER_M
	var k: float = t.get("k", 1.0)
	var ball: MeshInstance3D = b["ball"]
	ball.visible = k > 0.02
	var p := _at(t["x"], t["y"], t.get("h", 0.0)) + Vector3(0, r * k, 0)
	ball.transform = Transform3D(Basis(Vector3(0, 0, 1), float(t.get("spin", 0.0))) * Basis.from_scale(Vector3(r, r, r) * k), p)

## The two blades of the lightning scissors: strokes from her hand to the tips, `a` degrees to each side of the aim.
func _blades(b: Dictionary, S: Dictionary, t: Dictionary) -> void:
	var x: float = t["x"]
	var y: float = t["y"]
	var aim: float = t["aim"]
	var reach: float = t["len"]
	var hand := _at(x + U.ldx(8.0, aim), y + U.ldy(8.0, aim), HAND_H - 4.0)
	var c: Color = S["body"]
	var k := 0.7 if float(t["age"]) < 0.18 else 1.0
	for side in ["left", "right"]:
		var a: float = aim + (float(t["a"]) if side == "left" else -float(t["a"]))
		var tip := _at(x + U.ldx(reach, a), y + U.ldy(reach, a), 18.0)
		var n: MeshInstance3D = b[side]
		n.position = (hand + tip) * 0.5
		n.set_instance_shader_parameter("from_p", hand)
		n.set_instance_shader_parameter("to_p", tip)
		n.set_instance_shader_parameter("tint", Color(c.r * 2.6, c.g * 2.6, c.b * 2.6, k))
		n.visible = true

## Links of a Kette: lines from point to point of `show` (ground points), at height `lh`. The element decides the
## line: a glowing fuse, a low frost track, thin lines of light, a dark band.
const LINK_STRIPS := 24           # strips of one set of links (a chain shows at most FormKette.LINKS_MAX of them)
const LINK_STYLE := {0: [0.07, 0.05, 2.6, "main"], 1: [0.16, 0.08, 1.8, "light"], 5: [0.05, 0.0, 2.6, "light"], 6: [0.05, 0.1, 2.2, "light"]}

func _links(b: Dictionary, S: Dictionary, t: Dictionary) -> void:
	var P: Array = t.get("show", [])
	var st: Array = LINK_STYLE.get(int(S["el"]), [0.06, 0.05, 2.2, "light"])
	var c: Color = S[st[3]]
	var k: float = st[2] * float(t.get("fade", 1.0))
	var h: float = t.get("lh", 10.0)
	var strips: Array = b["strips"]
	for i in strips.size():
		var n: MeshInstance3D = strips[i]
		if i + 1 >= P.size():
			n.visible = false
			continue
		var a := _at(P[i].x, P[i].y, h)
		var z := _at(P[i + 1].x, P[i + 1].y, h)
		n.position = (a + z) * 0.5
		n.set_instance_shader_parameter("from_p", a)
		n.set_instance_shader_parameter("to_p", z)
		n.set_instance_shader_parameter("shape", Vector4(st[0], st[1], float(i) * 2.3 + float(t["id"]), 8.0))
		n.set_instance_shader_parameter("tint", Color(c.r * k, c.g * k, c.b * k, 1.0))
		n.visible = true

## One strip of a set from a to z (points of the 3D world): width, jag and flicker rate of the stroke, its colour.
func _strip_to(n: MeshInstance3D, a: Vector3, z: Vector3, shape: Vector4, c: Color) -> void:
	n.position = (a + z) * 0.5
	n.set_instance_shader_parameter("from_p", a)
	n.set_instance_shader_parameter("to_p", z)
	n.set_instance_shader_parameter("shape", shape)
	n.set_instance_shader_parameter("tint", c)
	n.visible = true

## Feuerrad: eight glowing spokes turn round her, low over the ground; flames trail behind them and a warm light
## stands in the wheel.
func _spokes(b: Dictionary, S: Dictionary, t: Dictionary) -> void:
	var x: float = t["x"]
	var y: float = t["y"]
	var reach: float = t.get("len", 0.0)
	var n: int = t.get("arms", int(AbilityData.cfg("nova")["wheel_spokes"]))
	var sh: float = t.get("sh", 8.0)
	var jag := 0.14 if int(S["el"]) == 2 else 0.05
	var k := clampf((float(t["dur"]) - float(t["age"])) / 0.25, 0.0, 1.0)
	var c: Color = S["main"]
	var strips: Array = b["strips"]
	for i in strips.size():
		var sn: MeshInstance3D = strips[i]
		if i >= n or reach < 14.0 or k <= 0.0:
			sn.visible = false
			continue
		var ang: float = float(t["rot"]) + i * 360.0 / n
		var a := _at(x + U.ldx(12.0, ang), y + U.ldy(12.0, ang), sh)
		var z := _at(x + U.ldx(reach, ang), y + U.ldy(reach, ang), sh)
		_strip_to(sn, a, z, Vector4(0.13, jag, float(i) * 1.7 + float(t["id"]), 12.0), Color(c.r * 2.8 * k, c.g * 2.8 * k, c.b * 2.8 * k, 1.0))
	var l: OmniLight3D = b["light"]
	l.visible = k > 0.0 and reach > 14.0
	l.position = _at(x, y, 16.0)
	l.light_energy = 2.6 * k
	l.omni_range = maxf(2.0, reach / U.UNITS_PER_M * 1.3)
	# flames trail behind the spokes, a few each moment
	var tk := int(fx.time * 18.0)
	if int(S["el"]) == 0 and tk != int(b.get("tk", -1)) and reach > 30.0 and k > 0.3:
		b["tk"] = tk
		var s := tk % n
		var ang: float = float(t["rot"]) + s * 360.0 / n
		var rr := reach * (0.45 + 0.45 * fmod(fx.time * 3.7, 1.0))
		fx.burst("flare", _at(x + U.ldx(rr, ang), y + U.ldy(rr, ang), 6.0), 0.1)

## Blitzkaefig and Karussell: the ring round her. The cage is a full ring of jagged lightning at her feet; the
## carousel four bright arcs of wind that chase each other round her and burst outward as it throws.
func _ring(b: Dictionary, S: Dictionary, t: Dictionary) -> void:
	var x: float = t["x"]
	var y: float = t["y"]
	var rr: float = t.get("rr", 0.0)
	var arcs: int = t.get("arcs", 0)
	var k := float(t.get("fade", 1.0)) * clampf((float(t["dur"]) - float(t["age"])) / 0.3, 0.0, 1.0)
	var strips: Array = b["strips"]
	var segs: Array = []
	if arcs == 0:
		var n := strips.size()
		var turn := fmod(fx.time * 40.0, 360.0)
		for i in n:
			segs.append([turn + i * 360.0 / n, turn + (i + 1) * 360.0 / n])
	else:
		var rot: float = t.get("rot", 0.0)
		var half: float = float(t.get("arc", 62.0)) * 0.5
		for j in arcs:
			var a0 := rot + j * 360.0 / arcs
			segs.append([a0, a0 + half])
			segs.append([a0 + half, a0 + half * 2.0])
	var c: Color = S["body"] if arcs == 0 else S["light"]
	var hdr := 2.6 if arcs == 0 else 2.2
	var h := 6.0 if arcs == 0 else 10.0
	for i in strips.size():
		var sn: MeshInstance3D = strips[i]
		if i >= segs.size() or rr < 8.0 or k <= 0.0:
			sn.visible = false
			continue
		var p0: float = segs[i][0]
		var p1: float = segs[i][1]
		var sq: float = t.get("sq", 1.0)
		var a := _at(x + U.ldx(rr, p0), y + U.ldy(rr * sq, p0), h)
		var z := _at(x + U.ldx(rr, p1), y + U.ldy(rr * sq, p1), h)
		var shape := Vector4(0.08, 0.16, float(i) * 2.9 + float(t["id"]), 20.0) if arcs == 0 else Vector4(0.07, 0.02, float(i) * 1.3, 6.0)
		_strip_to(sn, a, z, shape, Color(c.r * hdr * k, c.g * hdr * k, c.b * hdr * k, 1.0))
	var l: OmniLight3D = b["light"]
	l.visible = k > 0.0 and rr > 8.0
	l.position = _at(x, y, 14.0)
	l.light_energy = 1.8 * k
	l.omni_range = maxf(2.0, rr / U.UNITS_PER_M * 1.5)

## Strahlenkranz and Seelensog: small lights at the points of `show` (x, y and height): the marks over the enemies,
## the souls on their way to her.
func _dots(b: Dictionary, S: Dictionary, t: Dictionary) -> void:
	var P: Array = t.get("show", [])
	var gl: Array = b["dots"]
	var mid := Vector3.ZERO
	for i in gl.size():
		var g: MeshInstance3D = gl[i]
		if i >= P.size():
			g.visible = false
			continue
		var p: Vector3 = P[i]
		var at := _at(p.x, p.y, p.z + sin(fx.time * 6.0 + i) * 2.0)
		g.position = at
		var gs := float(t.get("ds", 0.17)) * (0.85 + 0.15 * sin(fx.time * 9.0 + i * 1.7))
		g.scale = Vector3(gs, gs, gs)
		g.visible = true
		mid += at
	var l: OmniLight3D = b["light"]
	l.visible = P.size() > 0
	if l.visible:
		l.position = mid / mini(P.size(), gl.size())
		l.light_energy = 1.6
		l.omni_range = 5.0

## Welle: the front lies flat on the ground as a closed crescent of its element's light, its ends fainter, and spray
## of its matter leaps up along it. The second front of the Doppelwoge follows lighter; behind the wall of the
## Flammenwoge the ground glows and small flames stand on it; the Erstarrte Woge stands still as a band of ice; the
## Donnerschritt shows its front only for a moment after each jump; the Lawine shows only dust behind its rocks (they
## are things of their own).
const FRONT_SEGS := 12

func _front(b: Dictionary, S: Dictionary, t: Dictionary) -> void:
	var x: float = t["x"]
	var y: float = t["y"]
	var dir: float = t["dir"]
	var sp: float = t["span"]
	var rw: float = t["rw"]
	var el := int(S["el"])
	var k: float = t.get("k", 1.0)
	if el == 2:
		k *= clampf(1.0 - float(t.get("since", 0.0)) / 0.4, 0.0, 1.0)
	var frozen: bool = t.get("frozen", false)
	var fronts: Array = []
	if not t.get("bare", false) and t.get("wall", true):
		fronts.append([rw, 0.7 if el == 5 and int(t.get("st", 0)) == 1 else 1.0])
	if float(t.get("r2", 0.0)) > 0.0:
		fronts.append([float(t["r2"]), 0.7])
	var c: Color = S["light"] if frozen else S["body"]
	var hdr := 2.0 if frozen else 2.6
	var shape_w := 0.3 if frozen else 0.24
	var jag := 0.0 if frozen else (0.14 if el == 2 else 0.04)
	var strips: Array = b["strips"]
	for i in strips.size():
		var sn: MeshInstance3D = strips[i]
		var j := i / FRONT_SEGS
		var s := i % FRONT_SEGS
		if j >= fronts.size() or k <= 0.0 or float(fronts[j][0]) < 10.0:
			sn.visible = false
			continue
		var r: float = fronts[j][0]
		var a0 := dir - sp + s * 2.0 * sp / FRONT_SEGS
		var a1 := a0 + 2.0 * sp / FRONT_SEGS
		var edge := 1.0 - 0.5 * absf((s + 0.5) / FRONT_SEGS * 2.0 - 1.0)
		var w: float = hdr * k * edge * float(fronts[j][1])
		_strip_to(sn, _at(x + U.ldx(r, a0), y + U.ldy(r, a0), 4.0), _at(x + U.ldx(r, a1), y + U.ldy(r, a1), 4.0),
			Vector4(shape_w, jag, float(i) * 1.9 + float(t["id"]), 10.0), Color(c.r * w, c.g * w, c.b * w, 1.0))
	var l: OmniLight3D = b["light"]
	l.visible = k > 0.0 and rw > 10.0
	if l.visible:
		l.position = _at(x + U.ldx(rw, dir), y + U.ldy(rw, dir), 14.0)
		l.light_energy = 2.2 * k
		l.omni_range = maxf(2.5, rw * sp * PI / 180.0 / U.UNITS_PER_M * 0.7)
	# spray along the front, the glowing ground behind the wall of fire, dust behind the rocks, glints on the ice
	var tk := int(fx.time * 24.0)
	if tk == int(b.get("tk", -1)) or k < 0.3 or rw < 12.0:
		return
	b["tk"] = tk
	if frozen:
		if tk % 6 == 0:
			var ga := dir + randf_range(-sp, sp)
			fx.burst(S["spark"], _at(x + U.ldx(rw, ga), y + U.ldy(rw, ga), 10.0), 0.12)
		return
	if el == 4:
		for n in 2:
			var da := dir + randf_range(-sp, sp)
			var dr := rw - randf_range(6.0, 34.0)
			if dr > 4.0:
				fx.burst(S["grain"], _at(x + U.ldx(dr, da), y + U.ldy(dr, da), 3.0), 0.25)
				if n == 0 and tk % 2 == 0 and int(t.get("st", 0)) == 0:
					ground(S, x + U.ldx(dr, da), y + U.ldy(dr, da), 1.4, 0.7)
		return
	if el == 0:
		var inner: float = t.get("burn_in", 0.0)
		if inner < rw - 8.0:
			var ea := dir + randf_range(-sp, sp)
			var er := randf_range(inner, rw - 8.0)
			var ex := x + U.ldx(er, ea)
			var ey := y + U.ldy(er, ea)
			fx.burst("flare", _at(ex, ey, 2.0), 0.3)
			if tk % 3 == 0:
				ground(S, ex, ey, 1.3, 0.6)
	if fronts.is_empty():
		return
	for n in 2:
		var pa := dir + randf_range(-sp, sp)
		fx.burst("flare" if el == 0 else S["spark"], _at(x + U.ldx(rw, pa), y + U.ldy(rw, pa), 6.0), 0.3 if el == 0 else 0.18, pa)

## A set of nodes for one thing, taken from its pool.
func _set_new(lk: String, S: Dictionary) -> Dictionary:
	var el: int = S["el"]
	var key := "%s:%d" % [lk, el]
	if not _shot_pool.has(key):
		_shot_pool[key] = []
	var pool: Array = _shot_pool[key]
	if pool.size() > 0:
		return pool.pop_back()
	var main: Color = S["main"]
	var core: Color = S["core"]
	var b := {"pool": key}
	match lk:
		"field":
			var mat := ShaderMaterial.new()
			mat.shader = load("res://shaders/fx_wash.gdshader")
			mat.set_shader_parameter("noise_tex", fx.tex["noise"])
			var plane := PlaneMesh.new()
			plane.size = Vector2(2, 2)
			plane.subdivide_width = 12
			plane.subdivide_depth = 12
			plane.material = mat
			var n := MeshInstance3D.new()
			n.mesh = plane
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			fx.add_child(n)
			b["plane"] = n
			var l := OmniLight3D.new()
			l.light_color = main
			l.omni_attenuation = 1.6
			l.shadow_enabled = false
			fx.add_child(l)
			b["light"] = l
			var g := fx.new_glow()
			g.set_instance_shader_parameter("tint", Color(core.r * 1.5, core.g * 1.5, core.b * 1.5, 1.0))
			b["glow"] = g
		"links", "spokes", "ring", "front":
			var strip: Mesh = (fx.bolts[0]["n"] as MeshInstance3D).mesh
			var list: Array = []
			for i in LINK_STRIPS:
				var n := MeshInstance3D.new()
				n.mesh = strip
				n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				n.visible = false
				fx.add_child(n)
				list.append(n)
			b["strips"] = list
			if lk != "links":
				var l := OmniLight3D.new()
				l.light_color = main
				l.omni_attenuation = 1.5
				l.shadow_enabled = false
				l.visible = false
				fx.add_child(l)
				b["light"] = l
		"dots":
			var list: Array = []
			for i in int(AbilityData.cfg("nova")["halo_cap"]):
				var g := fx.new_glow()
				g.set_instance_shader_parameter("tint", Color(core.r * 1.5, core.g * 1.5, core.b * 1.5, 1.0))
				list.append(g)
			b["dots"] = list
			var l := OmniLight3D.new()
			l.light_color = main
			l.omni_attenuation = 1.5
			l.shadow_enabled = false
			l.visible = false
			fx.add_child(l)
			b["light"] = l
		"blades":
			var strip: Mesh = (fx.bolts[0]["n"] as MeshInstance3D).mesh
			for side in ["left", "right"]:
				var n := MeshInstance3D.new()
				n.mesh = strip
				n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				fx.add_child(n)
				n.set_instance_shader_parameter("shape", Vector4(0.09, 0.14, 3.7 if side == "left" else 9.1, 20.0))
				b[side] = n
		"steam":
			pass                      # its cloud is matter (rx_steam)
		"rock":
			var mesh := SphereMesh.new()
			mesh.radius = 1.0
			mesh.height = 2.0
			mesh.radial_segments = 7     # few faces: a hewn stone, not a polished ball
			mesh.rings = 5
			var m := StandardMaterial3D.new()
			# stone, not a bomb: the body colour of the element turned towards grey, grained, and a little of its own
			# light so it still reads on dark water
			var stone := (S["body"] as Color).lerp(Color(0.62, 0.6, 0.56), 0.45)
			m.albedo_color = stone
			m.roughness = 1.0
			m.emission_enabled = true
			m.emission = stone * 0.22
			mesh.material = m
			var n := MeshInstance3D.new()
			n.mesh = mesh
			fx.add_child(n)
			b["ball"] = n
		_:
			var l := OmniLight3D.new()
			l.light_color = main
			l.omni_attenuation = 1.5
			l.shadow_enabled = false
			l.light_specular = 0.45
			fx.add_child(l)
			var g := fx.new_glow()
			var h := fx.new_glow()
			if el == 0:
				g.set_instance_shader_parameter("tint", Color(7.0, 5.0, 2.8, 1.0))
				h.set_instance_shader_parameter("tint", Color(0.9, 0.3, 0.06, 1.0))
			else:
				g.set_instance_shader_parameter("tint", Color(core.r * 6.0, core.g * 6.0, core.b * 6.0, 1.0))
				h.set_instance_shader_parameter("tint", Color(main.r * 0.8, main.g * 0.8, main.b * 0.8, 1.0))
			b["light"] = l
			b["glow"] = g
			b["halo"] = h
			b["wake"] = fx.take(S["wake"])
	return b

## One creature in this frame: its figure at a ground point, `lift` art pixels up, looking right or left (drawn
## looking left), moving through its four pictures at `rate`; `a` below 1 while it comes or goes.
func beast(name: String, x: float, y: float, lift: float, right: bool, rate: float, a: float) -> void:
	var cells: Array = creatures.sheet(name)
	creatures.add(U.to3(x, y, sim.map.floor_h(x, y)), int(cells[0]) + int(fx.time * rate) % int(cells[1]), right, 0.0, lift,
		Color(1, 1, 1, 0), 1.0 - a)

## Begleiter: the light of the small creature and the torch it makes.
func _moth(dt: float) -> void:
	var f = sim.abilities.of_form("begleiter")
	if f == null:
		moth_light.visible = false
		moth_glow.visible = false
		moth_wake.emitting = false
		return
	var S := look(f.el)
	var sitting: bool = f.st == FormBegleiter.SITTING
	var flying: bool = f.st == FormBegleiter.FLYING
	var t := fx.time
	var el: int = f.el
	var seen := true
	var cx: float = f.x
	var cy: float = f.y
	if el == 2:            # the Blitzwiesel shows only for a moment at the enemy that struck her
		seen = f.show > 0.0
		cx = f.zx
		cy = f.zy
	elif el == 4:          # the Moosgolem: while it is down nothing shows
		seen = f.golem_hp > 0.0
	var air := el == 0 or el == 5
	var bob := (sin(t * 7.0) * 2.0 + sin(t * 3.1) * 1.5) if air and not sitting else 0.0
	var lift: float = f.hz + bob
	var body := _at(cx, cy, lift + (8.0 if air else 10.0))
	var on := fx.mine() and seen
	flying = flying or (el == 3 and f.st == FormBegleiter.FLYING)
	var flick := 0.85 + 0.15 * sin(t * 31.0)
	moth_light.visible = on
	moth_light.light_color = S["main"]
	moth_light.position = body + Vector3(0, 0.1, 0)
	moth_light.light_energy = (2.3 if sitting else 1.5) * flick
	moth_light.omni_range = 3.6 if sitting else 2.4
	moth_glow.visible = false        # K83: no ball of light on the creature; its light on the ground stays
	moth_glow.position = body
	var gs := (0.3 if sitting else 0.2) * flick
	moth_glow.scale = Vector3(gs, gs, gs)
	var main: Color = S["main"]
	moth_glow.set_instance_shader_parameter("tint", Color(main.r * 1.1, main.g * 1.1, main.b * 1.1, 1.0))
	moth_wake.global_position = body
	moth_wake.emitting = on and flying
	if on and sitting and el == 0:            # the torch: the enemy the moth sits on burns
		for i in 3:
			fx.matter.fire(_at(f.x, f.y, 14.0) + Vector3((i - 1) * 0.22, 0.0, 0.05 * i), 0.5, 1.05 - 0.2 * absf(i - 1), Fx.FIRE, 700.0 + i)

## Aura: the ground in her circle carries a faint restless light of the element; a spark makes it flare.
func _aura() -> void:
	var f = sim.abilities.of_form("aura")
	if f == null or not fx.mine() or f.radius <= 0.0:
		aura.visible = false
		return
	var hero := sim.hero
	var S := look(f.el)
	var fh := sim.map.surface_h(hero.x, hero.y)
	var m: float = f.radius / U.UNITS_PER_M * 1.08
	aura.visible = true
	aura.transform = Transform3D(Basis.from_scale(Vector3(m, 1, m)), U.to3(hero.x, hero.y, fh + 2.0))
	var c: Color = S["body"]
	aura.set_instance_shader_parameter("tint", Color(c.r, c.g, c.b, 1.0))
	var pu := maxf(aura_pulse, f.pulse) / 0.25
	aura.set_instance_shader_parameter("wave", Vector4(1.4, 0.2, 0.0, 0.14 + 0.3 * clampf(pu, 0.0, 1.4)))

## What the passives keep round her, told by shapes: the pieces that circle at the rim of the aura, the thorns of the
## Dornenwall, the blades and souls that Vergeltung and Seelenpfand have gathered.
func _worn() -> void:
	var mine: bool = fx.mine()
	var f = sim.abilities.of_form("aura")
	_keep("aura", mine and f != null and f.radius > 0.0, func(st: Dictionary) -> void:
		bodies.aura_rim(f.el, look(f.el), st, sim.hero.x, sim.hero.y, f.radius, clampf(maxf(aura_pulse, f.pulse) / 0.25, 0.0, 1.4)))
	var w = sim.abilities.of_form("wall")
	var n := 0
	if w != null:
		n = 7 if w.el == 4 else (w.blades if w.el == -1 else (w.souls if w.el == 6 else 0))
	_keep("wall", mine and n > 0, func(st: Dictionary) -> void:
		bodies.wall_worn(w.el, look(w.el), st, sim.hero.x, sim.hero.y, n))

func _keep(key: String, on: bool, draw: Callable) -> void:
	if not on:
		if worn.has(key):
			bodies.release(worn[key])
			worn.erase(key)
		return
	if not worn.has(key):
		worn[key] = bodies.new_state()
	draw.call(worn[key])

## Frozen enemies stand in ice: splinters grow at their feet when the frost takes them and break when it lets go.
func _frozen() -> void:
	var mm := crystals.multimesh
	var walls: Array = []
	var rings: Array = []
	var winter = sim.abilities.of_form("flaeche")
	if winter != null and winter.el == 1:
		for t in winter.things:
			if t.has("front") and not t["done"]:
				rings.append(t)
	var bridge = sim.abilities.of_form("kette")
	if bridge != null and bridge.el == 1:
		for t in bridge.things:
			if t.has("walls"):
				walls.append(t)
	if not fx.mine():
		mm.visible_instance_count = 0
		return
	var H := sim.horde
	var S := look(1)
	var c: Color = S["light"]
	var col := Color(c.r * 1.25, c.g * 1.25, c.b * 1.25, 0.92)
	var held := {}
	var view := U.view_rect(sim.hero.x, sim.hero.y, -120.0)
	var n := 0
	for i in H.count:
		var left := H.frozen[i]
		if left <= 0.0:
			continue
		var who := H.ids[i]
		if _iced.get(who, -1.0) > fx.time:
			held[who] = _iced[who]
			continue
		var ex := H.x[i]
		var ey := H.y[i]
		if not view.has_point(Vector2(ex, ey)):
			continue
		held[who] = fx.time + left
		spells.ice_foot(ex, ey, H.scale[i], left, S)
	_iced = held
	# Kaeltebruecke: every wall of ice stands as a comb of crystals between two enemies; it grows in and melts away
	for t in walls:
		var k: float = float(t.get("fade", 1.0)) * clampf(float(t["age"]) / 0.25, 0.0, 1.0)
		if k <= 0.02:
			continue
		for w in t["walls"]:
			var dl := U.pdist(w[0], w[1], w[2], w[3])
			var m := clampi(int(dl / 16.0), 1, 10)
			for j in m:
				if n >= CRYSTAL_CAP:
					break
				var u := (j + 0.5) / m
				var cx: float = lerpf(w[0], w[2], u)
				var cy: float = lerpf(w[1], w[3], u)
				var hgt := (0.3 + 0.12 * float((j * 7 + int(t["id"])) % 3)) * k
				mm.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3(hgt * 0.42, hgt, 1.0)), U.to3(cx, cy, sim.map.floor_h(cx, cy))))
				mm.set_instance_color(n, col)
				mm.set_instance_custom_data(n, Color((0.15 if j % 2 == 0 else -0.15), 0, 0, 0))
				n += 1
	# Winterkreis: the frost walks from the rim inward as a ring of splinters
	for t in rings:
		var fr: float = t["front"]
		var m := clampi(int(fr * TAU / 22.0), 6, 28)
		var k := clampf(float(t["age"]) / 0.25, 0.0, 1.0)
		for j in m:
			if n >= CRYSTAL_CAP:
				break
			var ang := (j + 0.5) * 360.0 / m + float(t["id"]) * 17.0
			var cx: float = t["x"] + U.ldx(fr, ang)
			var cy: float = t["y"] + U.ldy(fr, ang)
			var hgt := (0.3 + 0.1 * float((j * 5 + int(t["id"])) % 3)) * k
			mm.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3(hgt * 0.42, hgt, 1.0)), U.to3(cx, cy, sim.map.floor_h(cx, cy))))
			mm.set_instance_color(n, col)
			mm.set_instance_custom_data(n, Color((0.15 if j % 2 == 0 else -0.15), 0, 0, 0))
			n += 1
	mm.visible_instance_count = n
