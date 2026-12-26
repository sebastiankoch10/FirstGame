class_name FxKit
extends Node3D
## The building blocks of all effects: flashes of light, glowing cores, loads of particles, marks on the ground,
## bent air, blade ribbons. Every block comes from a fixed pool, so a fight never creates nodes.
## What is shown when decides fx.gd.

var sim: Sim
var time := 0.0
var lights: Array = []            # {n: OmniLight3D, t, dur, e, hold}
var glows: Array = []             # {n: MeshInstance3D, t, dur, s0, s1, col, hdr}
var arcs: Array = []              # {n, ev, head, fade, live, wake, fade_time}
var marks: Array = []             # {scorch: Decal, cracks: Decal, t, live, heat, hold, dark}
var waves: Array = []             # fronts of pressure in the finished picture: {pos, t, dur, size, strength}
var bolts: Array = []             # strokes of lightning: {n, t, dur, strength}
var washes: Array = []            # light that runs over the ground without a line: {n, t, dur, r0, width, veil, hold}
var cam: Camera3D
var post: ColorRect
var post_mat: ShaderMaterial
var matter := FxMatter.new()      # moving smoke, fire and dust (sequences computed in Blender)
var trails := FxTrail.new()       # the ribbons behind what flies
var craft := FxCraft.new()        # splinters, burning pieces, branched lightning, plates of the ground
var emitters := {}                # kind -> {list: [GPUParticles3D], next: int}
var recent := {}                  # kind of effect -> [times]: less when much happens at once
var tex := {}
var glow_quad: QuadMesh
var _light_next := 0
var _glow_next := 0
var _arc_next := 0
var _mark_next := 0
var _wave_next := 0
var _bolt_next := 0
var _wash_next := 0

const FLASH_K := 0.4            # light of a flash on the world (user 22.12.2026: far too bright)
const GLOW_CAP := 2.4
const FLARE := 6.5
var tracing := false            # measuring the five rules (events_log): which parts of the kit an event calls
var calm: Array = []               # [place, factor, radius squared]: see _calmed
var trace := {}

func build(s: Sim, camera: Camera3D) -> void:
	sim = s
	cam = camera
	for n in ["soft", "glow", "spark", "cracks", "scorch", "shard", "noise", "arc", "rime", "crystal"]:
		tex[n] = load("res://assets/fx/%s.png" % n)
	for i in 14:
		var l := OmniLight3D.new()
		l.light_energy = 0.0
		l.shadow_enabled = false
		l.omni_attenuation = 1.6
		l.visible = false
		add_child(l)
		lights.append({"n": l, "t": 0.0, "dur": 0.0, "e": 0.0, "hold": 0.0})
	var glow_mat := ShaderMaterial.new()
	glow_mat.shader = load("res://shaders/fx_glow.gdshader")
	glow_mat.set_shader_parameter("tex", tex["glow"])
	glow_mat.set_shader_parameter("behind_hero", true)
	glow_quad = QuadMesh.new()
	glow_quad.material = glow_mat
	for i in 28:
		var g := new_glow()
		glows.append({"n": g, "t": 0.0, "dur": 0.0, "s0": 1.0, "s1": 1.0, "col": Color.WHITE, "hdr": 1.0})
	_build_arcs()
	for i in 14:
		var sc := Decal.new()
		sc.texture_albedo = tex["scorch"]
		sc.cull_mask = 1
		sc.visible = false
		add_child(sc)
		var cr := Decal.new()
		cr.texture_albedo = tex["cracks"]
		cr.texture_emission = tex["cracks"]
		cr.albedo_mix = 0.0
		cr.cull_mask = 1
		cr.visible = false
		add_child(cr)
		marks.append({"scorch": sc, "cracks": cr, "t": 0.0, "live": 0.0, "heat": 0.0, "hold": 0.0, "dark": 0.0})
	for i in 6:
		waves.append({"pos": Vector3.ZERO, "t": 0.0, "dur": 0.0, "size": 0.0, "strength": 0.0})
	_build_bolts()
	_build_washes()
	add_child(matter)
	matter.setup(cam, String(s.map.data.get("world", "")))
	trails.setup(tex["noise"], true)
	add_child(craft)
	craft.setup(self, String(s.map.data.get("world", "")))
	add_child(trails)
	# bent air is laid over the finished picture (so water and effects bend with it); the HUD lies above
	post_mat = ShaderMaterial.new()
	post_mat.shader = load("res://shaders/bend.gdshader")
	post = ColorRect.new()
	post.material = post_mat
	post.set_anchors_preset(Control.PRESET_FULL_RECT)
	post.mouse_filter = Control.MOUSE_FILTER_IGNORE
	post.visible = false
	var layer := CanvasLayer.new()
	layer.layer = 0
	layer.add_child(post)
	add_child(layer)
	_build_floor_colliders()

func new_glow() -> MeshInstance3D:
	var g := MeshInstance3D.new()
	g.mesh = glow_quad
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.visible = false
	g.extra_cull_margin = 4.0
	add_child(g)
	return g

## Ribbon for blade paths: a strip of 48 segments that the shader lays along an arc or a thrust.
func _build_arcs() -> void:
	var strip := ArrayMesh.new()
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	var seg := 48
	for i in seg + 1:
		var u := float(i) / seg
		verts.append(Vector3(u, 0, 0))
		uvs.append(Vector2(u, 0))
		verts.append(Vector3(u, 0, 1))
		uvs.append(Vector2(u, 1))
	for i in seg:
		var b := i * 2
		idx.append_array([b, b + 1, b + 2, b + 2, b + 1, b + 3])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = idx
	strip.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var arc_mat := ShaderMaterial.new()
	arc_mat.shader = load("res://shaders/fx_arc.gdshader")
	arc_mat.set_shader_parameter("tex", tex["arc"])
	arc_mat.set_shader_parameter("noise_tex", tex["noise"])
	strip.surface_set_material(0, arc_mat)
	strip.custom_aabb = AABB(Vector3(-6, -1, -6), Vector3(12, 2, 12))
	for i in 6:
		var a := MeshInstance3D.new()
		a.mesh = strip
		a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		a.visible = false
		add_child(a)
		arcs.append({"n": a, "live": false, "head": 0.0, "fade": 0.0, "ev": {}, "wake": 0.5, "fade_time": 0.1, "tick": 0, "clock0": 0.0})

## Strokes of lightning: a strip of 16 segments that the shader lays between two points and throws anew as it lives.
func _build_bolts() -> void:
	var strip := ArrayMesh.new()
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	var seg := 16
	for i in seg + 1:
		var u := float(i) / seg
		verts.append(Vector3(u, 0, 0))
		uvs.append(Vector2(u, 0))
		verts.append(Vector3(u, 0, 1))
		uvs.append(Vector2(u, 1))
	for i in seg:
		var b := i * 2
		idx.append_array([b, b + 1, b + 2, b + 2, b + 1, b + 3])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = idx
	strip.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/fx_bolt.gdshader")
	mat.set_shader_parameter("behind_hero", true)
	strip.surface_set_material(0, mat)
	strip.custom_aabb = AABB(Vector3(-30, -4, -30), Vector3(60, 12, 60))
	for i in 40:
		var n := MeshInstance3D.new()
		n.mesh = strip
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.visible = false
		add_child(n)
		bolts.append({"n": n, "t": 0.0, "dur": 0.0, "strength": 1.0, "live": false})

func _build_washes() -> void:
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/fx_wash.gdshader")
	mat.set_shader_parameter("noise_tex", tex["noise"])
	var plane := PlaneMesh.new()
	plane.size = Vector2(2, 2)
	plane.subdivide_width = 14
	plane.subdivide_depth = 14
	plane.material = mat
	for i in 8:
		var n := MeshInstance3D.new()
		n.mesh = plane
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.visible = false
		add_child(n)
		washes.append({"n": n, "t": 0.0, "dur": 0.0, "r0": 0.0, "width": 0.3, "veil": 0.2, "hold": 0.0, "live": false})

var _floors: Array = []

## Sparks and chips skip on the floors of court and hall (built anew for the map of the next stage).
func _build_floor_colliders() -> void:
	for n in _floors:
		(n as Node).queue_free()
	_floors = []
	var r: Array = sim.map.data["rect"]
	var hall: Array = sim.map.data.get("hall", [])
	var hh: float = sim.map.data.get("hall_height", 0.0)
	for box in ([[hall, hh]] if StageBuilder.has_relief(sim.map.data) else [[r, 0.0], [hall, hh]]):
		var rect: Array = box[0]
		if rect.size() < 4:
			continue
		var c := GPUParticlesCollisionBox3D.new()
		c.size = Vector3(rect[2] - rect[0], 2.0, rect[3] - rect[1])
		c.position = Vector3((rect[0] + rect[2]) * 0.5, float(box[1]) - 1.0, -(rect[1] + rect[3]) * 0.5)
		add_child(c)
		_floors.append(c)

## The level is a new map (the way down of a generated map).
func stage_changed() -> void:
	_build_floor_colliders()

static func ramp(stops: Array) -> GradientTexture1D:
	var g := Gradient.new()
	var offs := PackedFloat32Array()
	var cols := PackedColorArray()
	for s in stops:
		offs.append(s[0])
		cols.append(s[1])
	g.offsets = offs
	g.colors = cols
	var t := GradientTexture1D.new()
	t.gradient = g
	return t

static func curve(points: Array) -> CurveTexture:
	var c := Curve.new()
	for p in points:
		c.add_point(Vector2(p[0], p[1]))
	var t := CurveTexture.new()
	t.curve = c
	return t

func quad(size: Vector2, shader: String, image: String, params: Dictionary = {}) -> QuadMesh:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/%s.gdshader" % shader)
	m.set_shader_parameter("tex", tex[image])
	m.set_shader_parameter("behind_hero", true)
	for k in params:
		m.set_shader_parameter(k, params[k])
	var q := QuadMesh.new()
	q.size = size
	q.material = m
	return q

## One kind of particle: `count` emitters that each throw up to `amount` particles.
## explosive >= 0: one load at once; < 0: a steady stream while `emitting` is on.
func kind(kind_name: String, count: int, amount: int, life: float, mesh: Mesh, align: int, pm: Dictionary, explosive: float = 1.0) -> void:
	var mat := ParticleProcessMaterial.new()
	for k in pm:
		mat.set(k, pm[k])
	var list: Array = []
	for i in count:
		var p := GPUParticles3D.new()
		p.amount = amount
		p.lifetime = life
		p.one_shot = explosive >= 0.0
		p.explosiveness = maxf(0.0, explosive)
		p.emitting = false
		p.local_coords = false
		p.process_material = mat
		p.draw_pass_1 = mesh
		p.transform_align = align
		p.fixed_fps = 60
		p.interpolate = false
		p.collision_base_size = 0.03
		p.visibility_aabb = AABB(Vector3(-9, -2, -9), Vector3(18, 9, 18))
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(p)
		list.append(p)
	emitters[kind_name] = {"list": list, "next": 0}

func take(kind_name: String) -> GPUParticles3D:
	var E: Dictionary = emitters[kind_name]
	var p: GPUParticles3D = E["list"][E["next"]]
	E["next"] = (E["next"] + 1) % E["list"].size()
	return p

## Her abilities throw many times at once (Runes): then what comes after the first of a kind shows less much sooner, so
## she, the enemies and their attacks stay legible ("Wucht ohne Fuelle"). Never the effects of enemies and bosses.
var busy := false
const OWN_CROWD: Array[String] = ["impact", "nova", "blow", "strike", "gas", "skirt", "pierce", "pillar", "pillar_fx", "drop", "drop_fx", "zap", "zap_fx", "spark_hit", "breath_mark"]

## How many effects of this kind ran in the last third of a second (this one included).
func crowd(kind_name: String) -> int:
	var many := busy and OWN_CROWD.has(kind_name)
	var times: Array = recent.get_or_add(kind_name, [])
	while not times.is_empty() and time - times[0] >= (0.6 if many else 0.33):     # the oldest stands first
		times.pop_front()
	times.append(time)
	return times.size() * 2 - 1 if many else times.size()

func flash(pos: Vector3, col: Color, energy: float, reach: float, dur: float, hold: float = 0.0, gleam: float = 0.5) -> void:
	energy *= _calmed(pos)
	if tracing:
		trace["flash"] = trace.get("flash", 0) + 1
	var L: Dictionary = lights[_light_next]
	var near := {}
	for other in lights:                 # lights at one spot do not add up: the stronger one takes it
		var n: OmniLight3D = other["n"]
		if n.visible and n.position.distance_squared_to(pos) < 2.3:
			near = other
			break
	if near.is_empty():
		_light_next = (_light_next + 1) % lights.size()
	else:
		if (near["n"] as OmniLight3D).light_energy > energy * Settings.flash_k() * FLASH_K:
			return
		L = near
	var l: OmniLight3D = L["n"]
	l.position = pos
	l.light_color = col
	l.light_specular = gleam
	l.omni_range = reach
	energy *= Settings.flash_k() * FLASH_K      # Lichtblitze: Reduziert keeps 35 %
	l.light_energy = energy
	l.visible = true
	L["t"] = 0.0
	L["dur"] = dur
	L["e"] = energy
	L["hold"] = hold

## The blow of an impact: white for a tenth of a second at most (user 25.12.2026: allowed in the moment of the impact
## only; everything else stays under GLOW_CAP). size: metres.
func flare(pos: Vector3, col: Color, size: float) -> void:
	glow(pos, col, FLARE * Settings.flash_k(), size * 0.55, size, 0.1, FLARE)

func glow(pos: Vector3, col: Color, hdr: float, s0: float, s1: float, dur: float, cap: float = GLOW_CAP) -> void:
	hdr = minf(hdr, cap) * _calmed(pos)          # no point of light burns out into a white ball (user 22.12.2026)
	if tracing:
		trace["glow"] = trace.get("glow", 0) + 1
	var g: Dictionary = glows[_glow_next]
	var near := {}
	for other in glows:                  # nor do points of light: a second one at the same spot takes the first
		var m: MeshInstance3D = other["n"]
		if m.visible and m.position.distance_squared_to(pos) < 0.6:
			near = other
			break
	if near.is_empty():
		_glow_next = (_glow_next + 1) % glows.size()
	else:
		g = near
	g["t"] = 0.0
	g["dur"] = dur
	g["s0"] = s0
	g["s1"] = s1
	g["col"] = col
	g["hdr"] = hdr
	var n: MeshInstance3D = g["n"]
	n.position = pos
	n.scale = Vector3(s0, s0, s0)
	n.set_instance_shader_parameter("tint", Color(col.r * hdr, col.g * hdr, col.b * hdr, 1.0))
	n.visible = true

## Throws one load of particles. share: 0..1 of the load; dir: where the emitter's x axis points (degrees of the game).
## Lights are quieter right on her and on a boss (the brightest hit must not swallow her or a painted boss).
func _calmed(pos: Vector3) -> float:
	for c in calm:
		var d: Vector3 = pos - (c[0] as Vector3)
		if d.x * d.x + d.z * d.z < float(c[2]):
			return float(c[1])
	return 1.0

## Lower effect quality keeps a part of every load (Settings.particles).
func burst(kind_name: String, pos: Vector3, share: float = 1.0, dir: float = 0.0) -> void:
	if tracing:
		trace["burst:" + kind_name] = trace.get("burst:" + kind_name, 0) + 1
	if matter.spill(kind_name, pos, share):
		return
	var p := take(kind_name)
	p.global_transform = Transform3D(Basis(Vector3.UP, deg_to_rad(dir)), pos)
	p.amount_ratio = clampf(share * Settings.particles(), 0.05, 1.0)
	p.restart()
	p.emitting = true

## A mark on dry ground: lines that glow and cool (heat), a dark stain that fades (dark). lines: the picture of the
## glowing part ("cracks" where something struck, "rime" where the ground froze); cool: seconds the glow takes to go.
func mark(x: float, y: float, size: float, heat: float, dark: float, hold: float, live: float, col: Color, lines: String = "cracks", cool: float = 0.75) -> void:
	if tracing:
		trace["mark"] = trace.get("mark", 0) + 1
	var M: Dictionary = marks[_mark_next]
	_mark_next = (_mark_next + 1) % marks.size()
	var p := U.to3(x, y, sim.map.floor_h(x, y))
	var rot := Basis(Vector3.UP, fmod(x * 0.37 + y * 0.11, TAU))
	var sc: Decal = M["scorch"]
	sc.transform = Transform3D(rot, p)
	sc.size = Vector3(size * 1.25, 0.5, size * 1.25)
	sc.modulate = Color(1, 1, 1, dark)
	sc.visible = dark > 0.0
	var cr: Decal = M["cracks"]
	cr.texture_albedo = tex[lines]
	cr.texture_emission = tex[lines]
	cr.transform = Transform3D(rot, p)
	cr.size = Vector3(size, 0.5, size)
	cr.modulate = col
	cr.emission_energy = heat
	cr.visible = heat > 0.0
	M["t"] = 0.0
	M["live"] = live
	M["heat"] = heat
	M["dark"] = dark
	M["hold"] = hold
	M["cool"] = cool

## Light that runs outward over the ground (the sword circles of the ninth hit, the bomb, a landing): a soft, ragged
## front, never a drawn line (user 22.12.2026). width: the share of the radius the front covers, at least 0.16.
func ring(x: float, y: float, r0: float, r1: float, dur: float, col: Color, hdr: float, width: float = 0.06) -> void:
	if tracing:
		trace["ring"] = trace.get("ring", 0) + 1
	wash(x, y, r0, r1, dur, col, minf(hdr, 1.4), maxf(0.16, width * 2.5), 0.04, 0.25)

## A stroke of lightning from a to b (points of the 3D world). It shows after `delay` seconds for `dur` seconds:
## at full strength for the first third, then it dies away. width and jag in metres.
func bolt(a: Vector3, b: Vector3, col: Color, hdr: float, width: float, jag: float, dur: float, delay: float = 0.0, rate: float = 22.0) -> void:
	if tracing:
		trace["bolt"] = trace.get("bolt", 0) + 1
	var B: Dictionary = bolts[_bolt_next]
	_bolt_next = (_bolt_next + 1) % bolts.size()
	B["t"] = -delay
	B["dur"] = dur
	B["live"] = true
	B["col"] = Color(col.r * hdr, col.g * hdr, col.b * hdr, 1.0)
	var n: MeshInstance3D = B["n"]
	n.position = (a + b) * 0.5
	n.set_instance_shader_parameter("from_p", a)
	n.set_instance_shader_parameter("to_p", b)
	n.set_instance_shader_parameter("shape", Vector4(width, jag, float(_bolt_next) * 1.37 + time, rate))
	n.set_instance_shader_parameter("tint", B["col"])
	n.visible = delay <= 0.0

## Light of an element that runs over the ground from radius r0 to r1 (world units) in `dur` seconds, without a line:
## a soft ragged front of `width` (share of the radius) and a veil behind it that stays for `hold` seconds.
func wash(x: float, y: float, r0: float, r1: float, dur: float, col: Color, hdr: float, width: float = 0.3, veil: float = 0.25, hold: float = 0.3) -> void:
	if tracing:
		trace["wash"] = trace.get("wash", 0) + 1
	var W: Dictionary = washes[_wash_next]
	_wash_next = (_wash_next + 1) % washes.size()
	W["t"] = 0.0
	W["dur"] = dur
	W["r0"] = r0 / maxf(1.0, r1)
	W["width"] = width
	W["veil"] = veil
	W["hold"] = hold
	W["live"] = true
	var n: MeshInstance3D = W["n"]
	var fh := sim.map.surface_h(x, y)
	var m := r1 / U.UNITS_PER_M
	n.transform = Transform3D(Basis(Vector3.UP, fmod(x * 0.21 + y * 0.13, TAU)) * Basis.from_scale(Vector3(m, 1, m)), U.to3(x, y, fh + 2.5))
	n.set_instance_shader_parameter("tint", Color(col.r * hdr, col.g * hdr, col.b * hdr, 1.0))
	n.set_instance_shader_parameter("wave", Vector4(W["r0"], width, 1.0, veil))
	n.visible = true

## A front of pressure that bends the picture and runs outward to `size` metres. The heat shimmer comes from effect
## quality Mittel up; reduced flashes weaken it like the template's shock (fx_shock * fx_flash_k).
func bend(pos: Vector3, size: float, strength: float, dur: float) -> void:
	if tracing:
		trace["bend"] = trace.get("bend", 0) + 1
	if Settings.quality() < 1:
		return
	strength *= Settings.flash_k()
	var W: Dictionary = waves[_wave_next]
	_wave_next = (_wave_next + 1) % waves.size()
	W["pos"] = pos
	W["t"] = 0.0
	W["dur"] = dur
	W["size"] = size
	W["strength"] = strength

func arc(e: Dictionary, col: Color, hdr: float, width: float, wake: float, fade_time: float) -> void:
	if tracing:
		trace["arc"] = trace.get("arc", 0) + 1
	var A: Dictionary = arcs[_arc_next]
	_arc_next = (_arc_next + 1) % arcs.size()
	A["live"] = true
	A["ev"] = e
	A["head"] = 0.0
	A["fade"] = 1.0
	A["tick"] = sim.tick
	A["clock0"] = sim.heavy.clock
	A["t"] = 0.0
	A["wake"] = wake
	A["fade_time"] = fade_time
	var n: MeshInstance3D = A["n"]
	var r: float = e["r"] / U.UNITS_PER_M
	n.position = U.fig3(e["x"], e["y"], Heavy.HEAVY_H) + Vector3(0, sim.map.floor_h(e["x"], e["y"]) / U.UNITS_PER_M, 0)
	if e["stab"]:
		n.set_instance_shader_parameter("shape", Vector4(deg_to_rad(e["dir"]), 0.0, width * 2.4, r - 0.5))
	else:
		var a0: float = deg_to_rad(e["dir"] + e["from"] * e["span"])
		var a1: float = deg_to_rad(e["dir"] + e["to"] * e["span"])
		n.set_instance_shader_parameter("shape", Vector4(a0, a1, r * (1.0 - width), r))
	n.set_instance_shader_parameter("tint", Color(col.r * hdr, col.g * hdr, col.b * hdr, 1.0))
	n.set_instance_shader_parameter("anim", Vector4(0.0, 1.0, wake, 1.0 if e["stab"] else 0.0))
	n.visible = true

func update(dt: float) -> void:
	time += dt
	for L in lights:
		var l: OmniLight3D = L["n"]
		if not l.visible:
			continue
		L["t"] += dt
		var p: float = clampf((L["t"] - L["hold"]) / maxf(0.001, L["dur"]), 0.0, 1.0)
		if p >= 1.0:
			l.visible = false
		else:
			l.light_energy = L["e"] * (1.0 - p) * (1.0 - p)
	for g in glows:
		var n: MeshInstance3D = g["n"]
		if not n.visible:
			continue
		g["t"] += dt
		var p: float = g["t"] / g["dur"]
		if p >= 1.0:
			n.visible = false
		else:
			var s: float = lerpf(g["s0"], g["s1"], 1.0 - (1.0 - p) * (1.0 - p))
			n.scale = Vector3(s, s, s)
			var k: float = g["hdr"] * (1.0 - p) * (1.0 - p)
			var c: Color = g["col"]
			n.set_instance_shader_parameter("tint", Color(c.r * k, c.g * k, c.b * k, 1.0))
	var H := sim.heavy
	for A in arcs:
		if not A["live"]:
			continue
		var n: MeshInstance3D = A["n"]
		var e: Dictionary = A["ev"]
		if e.has("secs"):
			# a cut that runs by its own time (the heavy strike of an enemy)
			A["t"] += dt
			A["head"] = clampf(A["t"] / maxf(0.01, e["secs"]), 0.0, 1.0)
		else:
			var running: bool = H.on and H.k == e["k"] and A["head"] < 1.0 and sim.tick - A["tick"] < 40
			A["head"] = clampf((H.clock - A["clock0"]) / maxf(1.0, e["dur"]), 0.0, 1.0) if running else 1.0
		if A["head"] >= 1.0:
			A["fade"] -= dt / A["fade_time"]
		if A["fade"] <= 0.0:
			A["live"] = false
			n.visible = false
			continue
		var head := Heavy.ease_out(A["head"])
		n.set_instance_shader_parameter("anim", Vector4(head * (1.0 + A["wake"] * (1.0 - A["fade"])), A["fade"] * A["fade"], A["wake"], 1.0 if e["stab"] else 0.0))
	for B in bolts:
		if not B["live"]:
			continue
		B["t"] += dt
		var bn: MeshInstance3D = B["n"]
		var bt: float = B["t"]
		if bt < 0.0:
			continue
		var bp: float = bt / maxf(0.01, B["dur"])
		if bp >= 1.0:
			B["live"] = false
			bn.visible = false
			continue
		var bk := 1.0 if bp < 0.35 else (1.0 - (bp - 0.35) / 0.65) * (1.0 - (bp - 0.35) / 0.65)
		var bc: Color = B["col"]
		bn.set_instance_shader_parameter("tint", Color(bc.r, bc.g, bc.b, bk))
		bn.visible = true
	for W in washes:
		if not W["live"]:
			continue
		W["t"] += dt
		var wn: MeshInstance3D = W["n"]
		var wt: float = W["t"]
		var wd: float = W["dur"]
		var wh: float = W["hold"]
		if wt >= wd + wh:
			W["live"] = false
			wn.visible = false
			continue
		var wp := clampf(wt / maxf(0.01, wd), 0.0, 1.0)
		var after := clampf((wt - wd) / maxf(0.01, wh), 0.0, 1.0)
		# the front runs out fast and slows; once it has arrived it is gone at once and the veil thaws
		wn.set_instance_shader_parameter("wave", Vector4(lerpf(W["r0"], 0.92, 1.0 - (1.0 - wp) * (1.0 - wp)), W["width"],
			(1.0 - wp * wp * wp) * (1.0 - after), W["veil"] * (1.0 - after) * (1.0 - after)))
	for M in marks:
		if M["live"] <= 0.0:
			continue
		M["t"] += dt
		var t: float = M["t"]
		var sc: Decal = M["scorch"]
		var cr: Decal = M["cracks"]
		if t >= M["live"]:
			M["live"] = 0.0
			sc.visible = false
			cr.visible = false
			continue
		var cool: float = clampf((t - M["hold"]) / float(M.get("cool", 0.75)), 0.0, 1.0)
		cr.emission_energy = M["heat"] * (1.0 - cool) * (1.0 - cool)
		cr.visible = cool < 1.0 and M["heat"] > 0.0
		sc.modulate = Color(1, 1, 1, M["dark"] * clampf((M["live"] - t) / 1.2, 0.0, 1.0))
	matter.update(dt)
	trails.update(dt)
	craft.update(dt)
	_post()

## Hands the fronts of this frame to the picture; without any the layer is off.
func _post() -> void:
	var size := get_viewport().get_visible_rect().size
	var m_to_h := U.UNITS_PER_M * 2.0 / 1080.0          # metres on the ground -> screen heights
	var w_arr: Array = []
	var any := false
	for W in waves:
		var v := Vector4(0, 0, 0, 0)
		if W["dur"] > 0.0:
			W["t"] += get_process_delta_time()
			var p: float = W["t"] / W["dur"]
			if p >= 1.0:
				W["dur"] = 0.0
			else:
				var c := cam.unproject_position(W["pos"]) / size
				v = Vector4(c.x, c.y, W["size"] * m_to_h * (0.12 + 0.88 * (1.0 - (1.0 - p) * (1.0 - p))), W["strength"] * (1.0 - p))
				any = true
		w_arr.append(v)
	post.visible = any
	if any:
		post_mat.set_shader_parameter("waves", w_arr)
		post_mat.set_shader_parameter("aspect", size.x / size.y)
