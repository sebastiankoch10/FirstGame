class_name WorldGlobe
extends SubViewport
## The world map of the level choice (user 26.12.2026): a small round world with the levels of the campaign on it, built
## of the kit parts of the levels themselves. The heroine walks from level to level and the world turns under her, so the
## next land only just comes up behind its curve and the rest stays hidden. Laid out by tests/tools/world3d/weltkugel.py
## (godot/assets/world/karte); TitleMenu shows this picture and draws names and windows over it.
##
## The ball stands still; the camera, the light, the sky and the heroine go round it, which looks the same.

const DIR := "res://assets/world/karte/"
const SHEETS := 20                  # the ground in pieces along the way, so the far side costs nothing
const BACK := 23.0                  # the camera: metres behind her, above her, and how far ahead of her it looks
const ABOVE := 20.5
const AHEAD := 4.2
const FOV := 39.0
const FAR := 96.0
const SPEED := 7.0                  # metres a second; a long way goes faster (LONGEST seconds at most)
const LONGEST := 4.6
const FIGURE := {"samurai": ["samurai_1", 11.0], "mage": ["arcanist_a", 10.0]}
const TALL := 1.75                  # metres of her figure on the map: larger than the houses would have it
const GROUNDS := ["wald/ground/g1", "wald/ground/g0", "wald/ground/g3", "tempel/ground/g0", "schrein/ground/g0", "schrein/ground/g1",
	"nebelgrat/ground/g0", "nebelgrat/ground/g4", "glaswueste/ground/g1", "glaswueste/ground/g0", "goldstadt/ground/g1", "goldstadt/ground/g0"]
## The air of every land: haze, how thick, sun, its strength, light from all sides, sky.
const AIR := [
	[Color("274148"), 0.024, Color("B9D2EE"), 1.55, Color("56707A"), Color(0.86, 1.05, 1.10)],     # the enchanted forest
	[Color("35444A"), 0.023, Color("F6DCB4"), 1.65, Color("5E6C74"), Color(1.02, 1.00, 0.98)],     # the temple
	[Color("2C5763"), 0.018, Color("FFE8C8"), 1.55, Color("587A86"), Color(0.92, 1.12, 1.16)],     # the sunken temple
	[Color("56637A"), 0.027, Color("BFD2EE"), 1.35, Color("62708A"), Color(1.02, 1.12, 1.30)],     # the castle in the mist
	[Color("45305A"), 0.022, Color("E8B0A4"), 1.35, Color("665884"), Color(1.10, 0.84, 1.30)],     # the desert of glass
	[Color("6E4C30"), 0.018, Color("FFDCA6"), 1.45, Color("6E6470"), Color(1.40, 1.02, 0.78)],     # the golden city
	[Color("2A2740"), 0.028, Color("9A92D6"), 1.25, Color("504C74"), Color(0.86, 0.74, 1.20)],     # the lands not yet built
	[Color("33202C"), 0.029, Color("C48A8C"), 1.20, Color("5C4656"), Color(1.10, 0.66, 0.78)],
	[Color("2E1820"), 0.030, Color("D0706A"), 1.25, Color("583C48"), Color(1.20, 0.54, 0.56)],
	[Color("28323E"), 0.034, Color("9DB0CC"), 1.10, Color("4C586C"), Color(0.86, 0.96, 1.16)]]

var data := {}
var ready_share := 0.0              # how much of the world stands (0..1)
var here := 0                       # the place she stands on or walks to (nodes)
var nodes: Array = []               # the places along the way: {"level", "stop", "at": [u, v, height]}
var at := 0.0                       # metres along the way
var walking := 0.0                  # -1 back, 1 on, 0 she stands
var klass := "samurai"
var others := {}                    # class -> the place where another heroine stands (each goes her own way)
var cam := Camera3D.new()
var flash := 0.0
var _speed := 0.0
var _pace := SPEED
var _t := 0.0
var _seen_u := 0.0                  # where the camera is: it runs a little ahead of her
var _seen_v := 0.0
var _seen_h := 0.0
var _yaw := 0.0
var _way: Array = []
var _queue: Array = []              # the parts still to come: names
var _asked := {}
var _alpha := {}
var _stage := Node3D.new()
var _sun := DirectionalLight3D.new()
var _env := Environment.new()
var _sky := MeshInstance3D.new()
var _sky_mat := ShaderMaterial.new()
var _ground_mat: ShaderMaterial
var _mist_mat: ShaderMaterial
var _bodies := {}                   # class -> [her sheet, its material, her shadow]
var _step_frame := 0.0
var _lamp := OmniLight3D.new()
var _bolt := OmniLight3D.new()
var _bolt_t := 3.0
var _floating: Array = []
var _beacon := MeshInstance3D.new()  # a shaft of light over the next level that is not done
var _figures := {}
var _rng := RandomNumberGenerator.new()

func _init() -> void:
	own_world_3d = true
	size = Vector2i(1440, 1080)
	msaa_3d = Viewport.MSAA_4X
	render_target_update_mode = SubViewport.UPDATE_DISABLED
	_rng.seed = 5
	data = JSON.parse_string(FileAccess.get_file_as_string(DIR + "karte.json"))
	_way = data["way"]
	for i in (data["levels"] as Array).size():
		nodes.append({"level": i, "stop": false, "at": data["levels"][i]})
		if i < (data["stops"] as Array).size():
			nodes.append({"level": i, "stop": true, "at": data["stops"][i]})
	_env.background_mode = Environment.BG_COLOR
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.tonemap_mode = Environment.TONE_MAPPER_ACES
	_env.tonemap_exposure = 1.05
	_env.fog_enabled = true
	_env.fog_sky_affect = 0.0
	_env.glow_enabled = true
	_env.glow_intensity = 0.55
	_env.glow_bloom = 0.04
	_env.glow_hdr_threshold = 1.0
	_env.ssao_enabled = true
	_env.ssao_radius = 1.2
	_env.ssao_intensity = 2.2
	_env.adjustment_enabled = true
	_env.adjustment_saturation = 0.96
	_env.adjustment_contrast = 1.05
	var we := WorldEnvironment.new()
	we.environment = _env
	add_child(we)
	_sun.shadow_enabled = true
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	_sun.directional_shadow_max_distance = 70.0
	_sun.shadow_blur = 1.4
	add_child(_sun)
	cam.fov = FOV
	cam.near = 0.5
	cam.far = FAR
	add_child(cam)
	_make_sky()
	add_child(_stage)
	_make_ground()
	_make_lamp()
	for l in data["lights"]:
		var o := OmniLight3D.new()
		o.position = spot(l[0], l[1], l[2])
		o.light_color = Color(l[3][0], l[3][1], l[3][2])
		o.light_energy = l[4]
		o.omni_range = l[5]
		o.omni_attenuation = 1.3
		o.light_specular = 0.3
		o.distance_fade_enabled = true
		o.distance_fade_begin = 52.0
		o.distance_fade_length = 14.0
		_stage.add_child(o)
	var shaft := QuadMesh.new()
	shaft.size = Vector2(2.8, 13.0)
	shaft.center_offset = Vector3(0, 6.4, 0)
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/globe_beacon.gdshader")
	sm.set_shader_parameter("noise_tex", load("res://assets/fx/noise.png"))
	shaft.material = sm
	_beacon.mesh = shaft
	_beacon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_beacon.extra_cull_margin = 8.0
	_stage.add_child(_beacon)
	_bolt.light_color = Color(0.72, 0.62, 1.0)
	_bolt.omni_range = 26.0
	_bolt.light_energy = 0.0
	_stage.add_child(_bolt)
	for w in ["wald", "tempel", "schrein", "nebelgrat", "glaswueste", "goldstadt"]:
		var S = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world/%s/stage.json" % w))
		_alpha[w] = S.get("alpha", {})
	_queue = (data["parts"] as Dictionary).keys()
	for f in data["floating"]:
		if not _queue.has(f["part"]):
			_queue.append(f["part"])

# ---------------------------------------------------------------- the ball

static func _up(a: float, b: float) -> Vector3:
	return Vector3(sin(b), cos(b) * cos(a), -cos(b) * sin(a))

## The frame on the ball at u, v: x to the right, y up, z against the way.
func frame(u: float, v: float) -> Basis:
	var a := u / float(data["radius"])
	var b := v / float(data["radius"])
	return Basis(Vector3(cos(b), -sin(b) * cos(a), sin(b) * sin(a)), _up(a, b), Vector3(0.0, sin(a), cos(a)))

func spot(u: float, v: float, h: float) -> Vector3:
	return _up(u / float(data["radius"]), v / float(data["radius"])) * (float(data["radius"]) + h)

## The way at u: [v, height].
func way_at(u: float) -> Vector2:
	var p := clampf(u / float(data["way_step"]), 0.0, _way.size() - 1.001)
	var i := int(p)
	return Vector2(lerpf(_way[i][1], _way[i + 1][1], p - i), lerpf(_way[i][2], _way[i + 1][2], p - i))

func level_u(i: int) -> float:
	return data["levels"][i][0]

func node_u(i: int) -> float:
	return nodes[i]["at"][0]

## The place of a level, or of the stop behind it.
func node_of(level: int, beyond: bool = false) -> int:
	for i in nodes.size():
		if int(nodes[i]["level"]) == level and (bool(nodes[i]["stop"]) == beyond):
			return i
	return node_of(level) if beyond else 0

func _make_ground() -> void:
	_ground_mat = ShaderMaterial.new()
	_ground_mat.shader = load("res://shaders/globe_ground.gdshader")
	var water := ShaderMaterial.new()
	water.shader = load("res://shaders/globe_water.gdshader")
	for m: ShaderMaterial in [_ground_mat, water]:
		m.set_shader_parameter("radius", data["radius"])
		m.set_shader_parameter("around", data["around"])
		m.set_shader_parameter("half_w", data["half"])
		m.set_shader_parameter("h_low", data["low"])
		m.set_shader_parameter("h_span", data["span"])
		m.set_shader_parameter("height_tex", load(DIR + "hoehe.png"))
		m.set_shader_parameter("shore_tex", load(DIR + "ufer.png"))
		m.set_shader_parameter("noise_tex", load("res://assets/fx/noise.png"))
	water.set_shader_parameter("sea", data["sea"])
	_ground_mat.set_shader_parameter("normal_map", load(DIR + "normale.png"))
	_ground_mat.set_shader_parameter("way_end", level_u(8))
	for i in 4:
		_ground_mat.set_shader_parameter("weights_%d" % i, load(DIR + "boden_%d.png" % i))
	for i in GROUNDS.size():
		_ground_mat.set_shader_parameter("ground_%d" % i, load("res://assets/world/%s.png" % GROUNDS[i]))
		var deep := "res://assets/world/%s_relief.png" % GROUNDS[i]
		if ResourceLoader.exists(deep):
			_ground_mat.set_shader_parameter("relief_%d" % i, load(deep))
	var long := float(data["around"]) / SHEETS
	var wide := 2.0 * float(data["half"])
	var land := PlaneMesh.new()
	land.size = Vector2(wide, long)
	land.subdivide_width = 170
	land.subdivide_depth = 44
	land.material = _ground_mat
	var sea := PlaneMesh.new()
	sea.size = land.size
	sea.subdivide_width = 40
	sea.subdivide_depth = 12
	sea.material = water
	var step := float(data["around"]) / 10.0
	for i in SHEETS:
		_sheet(land, i * long, long, wide)
		if (i + 1) * long > 1.3 * step and i * long < 2.7 * step:
			_sheet(sea, i * long, long, wide).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _sheet(mesh: Mesh, from: float, long: float, wide: float) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.set_instance_shader_parameter("stretch", Vector2(from, long))
	var box := AABB(spot(from, 0.0, 0.0), Vector3.ZERO)      # the shader bends it: its true box
	for a in 3:
		for b in [-0.5, 0.0, 0.5]:
			for h in [-5.0, 10.0]:
				box = box.expand(spot(from + long * a * 0.5, wide * b, h))
	node.custom_aabb = box
	_stage.add_child(node)
	return node

func _make_sky() -> void:
	var q := QuadMesh.new()
	var d := FAR * 0.93
	var tall := 2.0 * d * tan(deg_to_rad(FOV * 0.5)) * 1.02
	q.size = Vector2(tall * float(size.x) / float(size.y), tall)
	_sky_mat.shader = load("res://shaders/globe_sky.gdshader")
	_sky_mat.set_shader_parameter("sky_tex", load("res://assets/world/karte/himmel.webp"))
	_sky_mat.render_priority = -100
	q.material = _sky_mat
	_sky.mesh = q
	_sky.position = Vector3(0, 0, -d)
	_sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cam.add_child(_sky)

## The sheet of a heroine and the soft shadow under her.
func _body(k: String) -> Array:
	if _bodies.has(k):
		return _bodies[k]
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.disable_fog = true
	var sheet := MeshInstance3D.new()
	sheet.mesh = QuadMesh.new()
	sheet.mesh.surface_set_material(0, mat)
	sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sheet)
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.0, 0.5)
	g.gradient = Gradient.new()
	g.gradient.colors = PackedColorArray([Color(0, 0, 0, 0.62), Color(0, 0, 0, 0.0)])
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.albedo_texture = g
	var p := PlaneMesh.new()
	p.size = Vector2(1.2, 0.7)
	p.material = sm
	var shade := MeshInstance3D.new()
	shade.mesh = p
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shade)
	_bodies[k] = [sheet, mat, shade]
	return _bodies[k]

func _make_lamp() -> void:
	_lamp.light_color = Color(1.0, 0.80, 0.55)
	_lamp.light_energy = 1.5
	_lamp.omni_range = 6.0
	_lamp.omni_attenuation = 1.2
	_lamp.light_specular = 0.2
	add_child(_lamp)

## Builds on: a few parts each picture, loaded beside the game. True once the world stands.
func build(budget_ms: float = 6.0) -> bool:
	if _queue.is_empty():
		return true
	var from := Time.get_ticks_msec()
	for part in _queue.slice(0, 12):
		if not _asked.has(part):
			_asked[part] = true
			ResourceLoader.load_threaded_request(_path(part), "", true, ResourceLoader.CACHE_MODE_IGNORE)
	while not _queue.is_empty() and Time.get_ticks_msec() - from < budget_ms:
		var part: String = _queue[0]
		var state := ResourceLoader.load_threaded_get_status(_path(part))
		if state == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			break
		_queue.pop_front()
		if state == ResourceLoader.THREAD_LOAD_LOADED:
			_set_part(part, ResourceLoader.load_threaded_get(_path(part)))
		else:
			push_warning("part missing: " + part)
	ready_share = 1.0 - float(_queue.size()) / maxf(1.0, (data["parts"] as Dictionary).size() + 1.0)
	if _queue.is_empty():
		_make_mist()
	return _queue.is_empty()

func _path(part: String) -> String:
	return "res://assets/world/%s/parts/%s.obj" % [part.get_slice("/", 0), part.get_slice("/", 1)]

func _set_part(part: String, mesh: Mesh) -> void:
	if mesh == null:
		return
	StageBuilder._prepare(mesh, part.get_slice("/", 0), _alpha.get(part.get_slice("/", 0), {}), false)
	for s in mesh.get_surface_count():
		var m := mesh.surface_get_material(s)
		if m is ShaderMaterial and (m as ShaderMaterial).shader == StageBuilder.GLASS:
			(m as ShaderMaterial).set_shader_parameter("ember", 0.0)      # its foot glows by height above a flat ground
		elif m is StandardMaterial3D and (m as StandardMaterial3D).transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
			(m as StandardMaterial3D).alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE     # soft leaves
			(m as StandardMaterial3D).alpha_antialiasing_edge = 0.3
	var turn := StageBuilder.conv()
	var sectors := {}                 # by land, so what lies behind the curve is not drawn
	for p in (data["parts"] as Dictionary).get(part, []):
		var key := int(floorf(float(p[0]) / float(data["around"]) * 20.0))
		if not sectors.has(key):
			sectors[key] = []
		sectors[key].append(p)
	for key in sectors:
		var list: Array = sectors[key]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = list.size()
		for i in list.size():
			var p: Array = list[i]
			var b := frame(p[0], p[1]) * turn * Basis(Vector3(0, 0, 1), deg_to_rad(p[3])) * Basis.from_scale(Vector3.ONE * float(p[4]))
			mm.set_instance_transform(i, Transform3D(b, spot(p[0], p[1], p[2])))
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		_stage.add_child(node)
	for f in data["floating"]:
		if f["part"] == part:
			var node := MeshInstance3D.new()
			node.mesh = mesh
			var b := frame(f["at"][0], f["at"][1]) * turn
			node.transform = Transform3D(b * Basis.from_scale(Vector3.ONE * float(f["size"])), spot(f["at"][0], f["at"][1], f["at"][2]))
			_stage.add_child(node)
			_floating.append([node, node.transform])

func _make_mist() -> void:
	_mist_mat = ShaderMaterial.new()
	_mist_mat.shader = load("res://shaders/globe_mist.gdshader")
	_mist_mat.set_shader_parameter("noise_tex", load("res://assets/fx/noise.png"))
	var q := QuadMesh.new()
	q.material = _mist_mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = q
	var step := float(data["around"]) / 10.0
	var places: Array = []
	for land in [[0, 14, 7.0], [1, 9, 7.0], [3, 40, 9.0], [6, 30, 9.0], [7, 30, 9.0], [8, 30, 9.0], [9, 34, 11.0]]:
		for i in int(land[1]):
			var u: float = (land[0] + _rng.randf_range(-0.5, 0.5)) * step
			var v := _rng.randf_range(-28.0, 28.0)
			if absf(v - way_at(u).x) > 4.5:
				places.append([u, v, _rng.randf_range(0.6, 2.2), float(land[2]) * _rng.randf_range(0.7, 1.3)])
	mm.instance_count = places.size()
	for i in places.size():
		var p: Array = places[i]
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * p[3]), spot(p[0], p[1], p[2] + 1.0)))
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.extra_cull_margin = 14.0
	_stage.add_child(node)

# ---------------------------------------------------------------- walking

## She stands on place i at once.
func stand(i: int) -> void:
	here = i
	at = node_u(i)
	walking = 0.0
	_speed = 0.0
	_seen_u = at
	var w := way_at(at)
	_seen_v = w.x
	_seen_h = w.y
	_yaw = _bend(at)
	_place(0.0)

## Another heroine takes over where she stands; the world turns there.
func take(k: String, i: int) -> void:
	klass = k
	here = i
	at = node_u(i)
	walking = 0.0
	_speed = 0.0

## She sets out for place i.
func walk(i: int) -> void:
	here = clampi(i, 0, nodes.size() - 1)
	_pace = maxf(SPEED, absf(node_u(here) - at) / LONGEST)

func moving() -> bool:
	return walking != 0.0

## The turn of the way at u, as the camera follows it.
func _bend(u: float) -> float:
	return atan2(way_at(u + 4.0).x - way_at(u - 1.0).x, 5.0) * 0.62

func open(levels: int) -> void:
	_ground_mat.set_shader_parameter("open_to", level_u(clampi(levels, 0, 8)) + 0.6)
	_beacon.visible = levels < 9
	var L: Array = data["levels"][clampi(levels, 0, 8)]
	_beacon.transform = Transform3D(frame(L[0], L[1]), spot(L[0], L[1], L[2]))

func step(dt: float) -> void:
	_t += dt
	var goal := node_u(here)
	var left := goal - at
	if absf(left) > 0.02:
		walking = signf(left)
		var want := minf(_pace, sqrt(2.0 * 14.0 * absf(left)) + 0.6)        # she slows down where she arrives
		_speed = move_toward(_speed, want, dt * 22.0)
		at += walking * minf(absf(left), _speed * dt)
	else:
		at = goal
		walking = 0.0
		_speed = 0.0
	_place(dt)

func _place(dt: float) -> void:
	var w := way_at(at)
	var k := 1.0 - exp(-dt * 3.2) if dt > 0.0 else 1.0
	var lead := clampf(_speed * 0.42, 0.0, 6.0) * walking
	_seen_u = lerpf(_seen_u, at + lead, k)
	_seen_v = lerpf(_seen_v, lerpf(w.x, way_at(_seen_u).x, 0.5), k)
	_seen_h = lerpf(_seen_h, w.y, k)
	_yaw = lerpf(_yaw, _bend(_seen_u), 1.0 - exp(-dt * 1.8) if dt > 0.0 else 1.0)
	var f := frame(_seen_u, _seen_v)
	f = Basis(f.y, -_yaw) * f
	var eye := spot(_seen_u, _seen_v, _seen_h) + f.y * ABOVE + f.z * BACK
	var look := spot(_seen_u, _seen_v, _seen_h) - f.z * AHEAD + f.y * 0.8
	cam.look_at_from_position(eye, look, f.y)
	_sun.transform = Transform3D(f * Basis.from_euler(Vector3(deg_to_rad(-38.0), deg_to_rad(-52.0), 0.0)), Vector3.ZERO)
	_air()
	_draw_her(w)
	_weather(dt)
	for i in _floating.size():
		var node: Node3D = _floating[i][0]
		var t0: Transform3D = _floating[i][1]
		node.transform = Transform3D(t0.basis * Basis(Vector3(0, 0, 1), _t * 0.12), t0.origin + t0.origin.normalized() * sin(_t * 0.7) * 0.25)

func _air() -> void:
	var p := clampf(_seen_u / (float(data["around"]) / 10.0), 0.0, 8.999)
	var i := int(p)
	var k := smoothstep(0.25, 0.75, p - i)
	var a: Array = AIR[i]
	var b: Array = AIR[i + 1]
	var haze: Color = (a[0] as Color).lerp(b[0], k)
	_env.fog_light_color = haze
	_env.fog_density = lerpf(a[1], b[1], k) * 0.66
	_env.background_color = haze
	_sun.light_color = (a[2] as Color).lerp(b[2], k)
	_sun.light_energy = lerpf(a[3], b[3], k)
	_env.ambient_light_color = (a[4] as Color).lerp(b[4], k)
	_env.ambient_light_energy = 1.0
	var sky: Color = (a[5] as Color).lerp(b[5], k)
	_sky_mat.set_shader_parameter("tone", sky)
	_sky_mat.set_shader_parameter("haze", haze)
	_sky_mat.set_shader_parameter("turn", _yaw * 0.12)
	if _mist_mat != null:
		_mist_mat.set_shader_parameter("tone", Color(haze.lightened(0.24), 0.5))

## She, walking or at rest, and the others where they stand.
func _draw_her(w: Vector2) -> void:
	var name := "idle_down"
	var mirror := false
	var fps := 6.0
	if walking != 0.0:
		fps = float(FIGURE[klass][1]) * clampf(_speed / SPEED, 0.7, 1.7)
		var turn := atan2(way_at(at + 0.6).x - way_at(at - 0.6).x, 1.2) * walking - _yaw * walking     # to the right of straight on
		name = ("run_up" if walking > 0.0 else "run_down") + ("_left" if absf(turn) > 0.3 else "")
		mirror = absf(turn) > 0.3 and turn > 0.0
	_step_frame += fps * (get_process_delta_time() if is_inside_tree() else 0.0)
	var foot := spot(at, w.x, w.y)
	_figure(klass, name, mirror, foot, at, w.x)
	_lamp.position = foot + foot.normalized() * 1.6 + cam.global_transform.basis.z * 1.2
	for k: String in FIGURE:
		if k == klass:
			continue
		var on: bool = others.has(k)
		if on:
			var u := node_u(others[k]) - (0.5 if absf(node_u(others[k]) - at) < 1.0 else 0.0)
			var side := way_at(u).x + (1.15 if absf(node_u(others[k]) - at) < 1.0 else 0.0)
			_figure(k, "idle_down", false, spot(u, side, way_at(u).y), u, side)
		for n in 2:
			(_body(k)[n * 2] as Node3D).visible = on

func _figure(k: String, name: String, mirror: bool, foot: Vector3, u: float, v: float) -> void:
	if not _figures.has(k):
		var F: Array = FIGURE[k]
		_figures[k] = [load("res://assets/figures/%s.png" % F[0]), JSON.parse_string(FileAccess.get_file_as_string("res://assets/figures/%s.json" % F[0]))]
	var tex: Texture2D = _figures[k][0]
	var d: Dictionary = _figures[k][1]
	var sheet: MeshInstance3D = _body(k)[0]
	var mat: StandardMaterial3D = _body(k)[1]
	var shade: MeshInstance3D = _body(k)[2]
	var anim: Array = d["anims"][name]
	var n := int(anim[0]) + int(_step_frame) % int(anim[1])
	var cols := int(d["cols"])
	var cell := Vector2(d["cell"][0], d["cell"][1])
	var full := tex.get_size()
	@warning_ignore("integer_division")
	var from := Vector2(n % cols, n / cols) * cell
	mat.albedo_texture = tex
	mat.uv1_scale = Vector3((-1.0 if mirror else 1.0) * cell.x / full.x, cell.y / full.y, 1.0)
	mat.uv1_offset = Vector3((from.x + (cell.x if mirror else 0.0)) / full.x, from.y / full.y, 0.0)
	var m := TALL / 150.0                           # metres of one pixel of her picture: she is about 150 tall in it
	(sheet.mesh as QuadMesh).size = cell * m
	var org := Vector2(d["origin"][0], d["origin"][1])
	var up := foot.normalized()
	var side := cam.global_transform.basis.x
	var tilt := up.lerp(cam.global_transform.basis.y, 0.45).normalized()
	var shift := Vector2((cell.x * 0.5 - org.x) * (-1.0 if mirror else 1.0), org.y - cell.y * 0.5) * m
	sheet.transform = Transform3D(Basis(side, tilt, side.cross(tilt)), foot + side * shift.x + tilt * shift.y + (cam.position - foot).normalized() * 0.55)
	mat.albedo_color = Color(0.92, 0.92, 0.94).lerp(_sun.light_color, 0.22)
	shade.transform = Transform3D(frame(u, v), foot + up * 0.06)

## Lightning over the desert of glass and the lands behind it.
func _weather(dt: float) -> void:
	var land := _seen_u / (float(data["around"]) / 10.0)
	flash = maxf(0.0, flash - dt * 3.6)
	_bolt_t -= dt
	if _bolt_t <= 0.0:
		_bolt_t = _rng.randf_range(2.2, 6.5)
		if absf(land - 4.2) < 1.1 or land > 5.9:
			flash = _rng.randf_range(0.6, 1.0)
			_bolt.position = spot(_seen_u + _rng.randf_range(5.0, 16.0), _seen_v + _rng.randf_range(-12.0, 12.0), 9.0)
	var f := flash * (0.55 + 0.45 * sin(_t * 61.0))
	_bolt.light_energy = f * 9.0
	_sky_mat.set_shader_parameter("flash", f * 0.6)

## Where a point of the map lies in the picture; x < -9000 when it is behind the curve or out of sight.
func seen(u: float, v: float, h: float) -> Vector2:
	var p := spot(u, v, h)
	if (cam.position - p).dot(p.normalized()) < 0.0 or cam.is_position_behind(p):
		return Vector2(-9999, -9999)
	return cam.unproject_position(p)
