class_name WorldView
extends Node3D
## Everything of the world that is not an effect: stage, lights, water, the figures of hero and horde and their
## contact shadows. Reads the game logic, never changes it.

const BLOB := preload("res://shaders/blob.gdshader")

var sim: Sim
var hero_batch := FigureBatch.new()
var horde_batch := FigureBatch.new()
var blobs := MultiMeshInstance3D.new()
var water: MeshInstance3D
var water_mat: ShaderMaterial
var stage_lights: Array = []
var moon := DirectionalLight3D.new()
var env := Environment.new()
var ghosts: Array = []            # the fallen while they dissolve: {x, y, dir, t, facing}
var time := 0.0
var ripples: Array = []
var ripple_next := 0
var _step_at := 0.0

func setup(s: Sim) -> void:
	sim = s
	_environment()
	var built := StageBuilder.build(self, sim.map.data)
	stage_lights = built["lights"]
	water = StageBuilder.water(self, sim.map.data)
	water_mat = water.mesh.surface_get_material(0)
	for i in 12:
		ripples.append(Vector4(0, 0, -100, 0))
	hero_batch.setup("samurai", 4)
	horde_batch.setup("skeleton_warrior", 420)
	add_child(horde_batch)
	add_child(hero_batch)
	var mat := ShaderMaterial.new()
	mat.shader = BLOB
	mat.render_priority = -2
	var plane := PlaneMesh.new()
	plane.size = Vector2(1, 1)
	plane.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = plane
	mm.instance_count = 440
	mm.visible_instance_count = 0
	blobs.multimesh = mm
	blobs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	blobs.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 60, 400))
	add_child(blobs)

func _environment() -> void:
	# a night court: little light from the sky, so that fire and effects carry the picture
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.004, 0.008, 0.016)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.36, 0.46, 0.66)
	env.ambient_light_energy = 0.3
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0
	env.tonemap_exposure = 1.15
	env.glow_enabled = true
	env.glow_intensity = 0.85
	env.glow_strength = 1.0
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.1
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.ssao_enabled = true
	env.ssao_radius = 0.7
	env.ssao_intensity = 2.0
	env.fog_enabled = true
	env.fog_light_color = Color(0.04, 0.07, 0.12)
	env.fog_density = 0.008
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.08
	env.adjustment_saturation = 1.05
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	moon.light_color = Color(0.62, 0.74, 1.0)
	moon.light_energy = 0.9
	moon.rotation_degrees = Vector3(-50.0, -32.0, 0.0)   # from the south-west: shadows fall away from the camera
	moon.light_specular = 0.0
	moon.shadow_enabled = true
	moon.directional_shadow_max_distance = 70.0
	moon.shadow_blur = 1.5
	add_child(moon)

## A ring through the water at a ground point of the game logic. strength 1 = the impact of a fireball.
func ripple(x: float, y: float, strength: float) -> void:
	if sim.map.is_dry(x, y):
		return
	var p := U.to3(x, y)
	ripples[ripple_next] = Vector4(p.x, p.z, time, strength)
	ripple_next = (ripple_next + 1) % 12
	water_mat.set_shader_parameter("ripples", ripples)

func add_ghost(e: Dictionary) -> void:
	ghosts.append({"x": e["x"], "y": e["y"], "dir": e["dir"], "t": 0.0, "facing": e["facing"], "burning": e["burning"]})

func update(dt: float, heavy_frame: int) -> void:
	time += dt
	water_mat.set_shader_parameter("now", time)
	for l in stage_lights:
		if l.get_meta("kind") == "licht_feuer":
			var b: float = l.get_meta("base")
			l.light_energy = b * (0.9 + 0.1 * sin(time * 11.0 + l.position.x) + 0.06 * sin(time * 23.0 + l.position.z * 3.0))
	var map := sim.map
	var hero := sim.hero
	var H := sim.horde
	var nb := 0
	var mm := blobs.multimesh
	# hero
	hero_batch.begin()
	var d8 := U.dir8(hero.facing)
	var c: Array
	var frame := 0
	if hero.attack_timer > 0:
		c = hero_batch.cells("hit%d" % hero.attack_sheet, U.dir8(hero.attack_direction))
		frame = c[0] + clampi(heavy_frame, 0, c[1] - 1)
	elif hero.dodge_timer > 0.0:
		c = hero_batch.cells("dodge", d8)
		frame = c[0] + clampi(int((1.0 - hero.dodge_timer / Hero.DODGE_DURATION) * c[1]), 0, c[1] - 1)
	elif hero.moving:
		c = hero_batch.cells("run", d8)
		frame = c[0] + int(hero.travel / 14.0) % int(c[1])
	else:
		c = hero_batch.cells("idle", d8)
		frame = c[0] + int(time * 6.0) % int(c[1])
	var hh := map.floor_h(hero.x, hero.y)
	var blink := hero.invulnerable > 0.0 and hero.dodge_timer <= 0.0 and int(time * 20.0) % 2 == 0
	if not blink:
		hero_batch.add(U.to3(hero.x, hero.y, hh), frame, c[2], clampf(hero.hurt_flash * 5.0, 0.0, 1.0), 0.0, Color(1, 1, 1, 0), 0.0, hh <= 0.0)
	# her steps send small rings through the water
	if hero.travel - _step_at > 42.0:
		_step_at = hero.travel
		ripple(hero.x, hero.y, 0.22)
	hero_batch.end()
	mm.set_instance_transform(nb, Transform3D(Basis.from_scale(Vector3(0.62, 1, 0.3)), U.to3(hero.x, hero.y, hh + 1.2)))
	mm.set_instance_color(nb, Color(1, 1, 1, 1))
	nb += 1
	# horde
	horde_batch.begin()
	for i in H.count:
		var e8 := U.dir8(H.facing[i])
		var an := "idle"
		var fr := 0
		match H.action[i]:
			Horde.A_WALK:
				an = "walk"
				fr = int(H.clock[i] * 5.0)
			Horde.A_ATTACK:
				an = "attack"
				fr = 1 if H.attack_time[i] >= 0.2 else 0
			Horde.A_HURT:
				an = "hurt"
			_:
				fr = int(H.clock[i] * 2.0)
		var ec := horde_batch.cells(an, e8)
		var eh := map.floor_h(H.x[i], H.y[i])
		var tint := Color(1, 1, 1, 0)
		if H.burn_time[i] > 0.0:
			tint = Color(1.25, 0.9, 0.7, 0)
		horde_batch.add(U.to3(H.x[i], H.y[i], eh), ec[0] + fr % int(ec[1]), ec[2], H.flash[i] * H.flash[i], 0.0, tint, 0.0, eh <= 0.0)
		mm.set_instance_transform(nb, Transform3D(Basis.from_scale(Vector3(0.55, 1, 0.27)), U.to3(H.x[i], H.y[i], eh + 1.2)))
		mm.set_instance_color(nb, Color(1, 1, 1, 1))
		nb += 1
	# the fallen are pushed a step in the direction of the blow and dissolve
	var gi := ghosts.size() - 1
	while gi >= 0:
		var g: Dictionary = ghosts[gi]
		g["t"] += dt
		var p: float = g["t"] / 0.32
		if p >= 1.0:
			ghosts.remove_at(gi)
		else:
			var gc := horde_batch.cells("death", U.dir8(g["facing"]))
			var push := 14.0 * (1.0 - (1.0 - p) * (1.0 - p))
			var gx: float = g["x"] + U.ldx(push, g["dir"])
			var gy: float = g["y"] + U.ldy(push, g["dir"])
			var gh := map.floor_h(gx, gy)
			horde_batch.add(U.to3(gx, gy, gh), gc[0] + mini(int(p * gc[1]), int(gc[1]) - 1), gc[2], maxf(0.0, 0.5 - p * 2.0), 0.0,
				Color(1, 1, 1, 0), clampf((p - 0.15) / 0.85, 0.0, 1.0), gh <= 0.0)
		gi -= 1
	horde_batch.end()
	mm.visible_instance_count = nb
