class_name StageBuilder
extends RefCounted
## Builds the level from the generated stage file of its world: every kit part once as a mesh, its places gathered by
## sector of the ground (so only what the picture shows is drawn), lights at the markers of the parts, the ground of a
## world without slabs, its water. Crowns of trees and overhangs thin out round the heroine (fade_part.gdshader).

const PARTS := "res://assets/world/%s/parts/%s.obj"
const TEX := "res://assets/world/%s/tex/%s"
const FADE := preload("res://shaders/fade_part.gdshader")
const GROUND := preload("res://shaders/ground.gdshader")
const WATER := preload("res://shaders/water.gdshader")

const FADE_ROLES := ["krone", "ueberhang"]   # build_kit FADE: they thin out round her instead of hiding her
const FLAT_ROLES := ["flachdekor", "boden"]  # flat on the floor: they cast no shadow
const CUT_FOLDERS := ["schilf", "bluete", "koralle", "koralle_blau", "koralle_fuss", "moos", "banner", "wasserpflanze", "ranke"]
# light of the parts by kind (light_col of w3_room_start): fire bowl, candle, lantern, blue coral, violet blossom,
# glowing plant of the forest; colour, energy, range, attenuation, shadow
const LIGHTS := {
	"licht_feuer": [Color(1.0, 0.52, 0.2), 7.0, 11.0, 1.5, true],
	"licht_kerze": [Color(1.0, 0.745, 0.47), 1.8, 3.0, 1.3, false],
	"licht_laterne": [Color(1.0, 0.667, 0.353), 3.4, 6.0, 1.4, false],
	"licht_koralle": [Color(0.45, 0.4, 1.0), 2.2, 3.2, 1.2, false],
	"licht_bluete": [Color(0.9, 0.5, 1.0), 2.2, 3.2, 1.2, false],
	"licht_pflanze": [Color(0.47, 0.92, 0.75), 2.2, 3.4, 1.2, false],
}
const SECTOR := 12.0              # metres: places of a part within one sector are drawn in one go
const LIGHT_FADE_FROM := 33.0     # metres from the camera: lights further away fade out and cost nothing
const LIGHT_FADE_LEN := 6.0
const SHADOW_FADE_FROM := 29.0

## Blender (x east, y north, z up) -> Godot (x east, y up, z south). The OBJ files keep Blender's axes.
static func conv() -> Basis:
	return Basis(Vector3.RIGHT, -PI / 2.0)

static func from_m(p: Array) -> Vector3:
	return Vector3(p[0], p[2], -p[1])

static func build(parent: Node3D, data: Dictionary) -> Dictionary:
	var world: String = data.get("world", "schrein")
	var alpha: Dictionary = data.get("alpha", {})
	var groups := {}
	var fade := {}
	var flat_part := {}
	var moving: Array = []            # the wings of gates: one node each, they turn shut in the course of the level
	for p in data["parts"]:
		if p.has("gate"):
			moving.append(p)
			continue
		if FADE_ROLES.has(p["role"]):
			fade[p["p"]] = true
		flat_part[p["p"]] = FLAT_ROLES.has(p["role"]) and flat_part.get(p["p"], true)
		var key := "%s|%d|%d" % [p["p"], int(floorf(float(p["pos"][0]) / SECTOR)), int(floorf(float(p["pos"][1]) / SECTOR))]
		if not groups.has(key):
			groups[key] = []
		groups[key].append(p)
	var c := Transform3D(conv())
	var meshes := {}
	var root := Node3D.new()
	root.name = "Stage"
	parent.add_child(root)
	var drawn := 0
	for key in groups:
		var part: String = key.split("|")[0]
		if not meshes.has(part):
			var loaded: Mesh = load(PARTS % [world, part])
			if loaded == null:
				push_warning("part missing: " + part)
			else:
				_prepare(loaded, world, alpha, fade.has(part))
			meshes[part] = loaded
		var mesh: Mesh = meshes[part]
		if mesh == null:
			continue
		var list: Array = groups[key]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = list.size()
		for i in list.size():
			var p: Dictionary = list[i]
			var sc: Array = p["scale"]
			var b := Basis(Vector3(0, 0, 1), deg_to_rad(p["rot"])) * Basis.from_scale(Vector3(sc[0], sc[1], sc[2]))
			mm.set_instance_transform(i, c * Transform3D(b, Vector3(p["pos"][0], p["pos"][1], p["pos"][2])))
		var inst := MultiMeshInstance3D.new()
		inst.name = key.replace("|", "_")
		inst.multimesh = mm
		inst.layers = 1
		var flat: bool = part.begins_with("decal_") or part.begins_with("teppich") or part in ["moos", "muscheln", "kiesel", "bodenornament", "feuerschale"] \
			or flat_part.get(part, false)
		inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if flat else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		root.add_child(inst)
		drawn += 1
	# what closes the gates of the boss place: wings stand open and turn shut, closures (bars, rubble, a portcullis)
	# stand hidden until their gate shuts (dwp_gates_step, w3 closures)
	var gates := {}
	var closing: Array = moving + (data.get("closures", []) as Array)
	for p in closing:
		var part: String = p["p"]
		if not meshes.has(part):
			var m: Mesh = load(PARTS % [world, part])
			if m != null:
				_prepare(m, world, alpha, false)
			meshes[part] = m
		if meshes[part] == null:
			continue
		var node := MeshInstance3D.new()
		node.mesh = meshes[part]
		node.transform = _placed(p, c)
		root.add_child(node)
		var id: String = p["gate"]
		if not gates.has(id):
			gates[id] = {"wings": [], "closures": []}
		if p.has("shut"):
			gates[id]["wings"].append([node, _placed(p["shut"].merged({"scale": p["scale"]}), c)])
		else:
			node.visible = false
			gates[id]["closures"].append(node)
	var lights: Array = []
	for l in data["lights"]:
		var o := light(l)
		root.add_child(o)
		lights.append(o)
	return {"lights": lights, "groups": drawn, "gates": gates}

## A light of a part {kind, pos (metres of Blender)}: its colour, strength and reach by kind; far away it fades out.
static func light(l: Dictionary) -> OmniLight3D:
	var o := OmniLight3D.new()
	o.position = from_m(l["pos"])
	var kind: String = l["kind"]
	var L: Array = LIGHTS.get(kind, LIGHTS["licht_bluete"])
	o.light_color = L[0]
	o.light_energy = L[1]
	o.omni_range = L[2]
	o.omni_attenuation = L[3]
	o.shadow_enabled = L[4]
	if kind == "licht_feuer":
		o.shadow_bias = 0.08
		o.position.y += 0.55
	o.light_specular = 0.6
	o.distance_fade_enabled = true
	o.distance_fade_begin = LIGHT_FADE_FROM
	o.distance_fade_length = LIGHT_FADE_LEN
	o.distance_fade_shadow = SHADOW_FADE_FROM
	o.set_meta("kind", kind)
	o.set_meta("base", o.light_energy)
	return o

## One piece of the kit of a world, standing alone at {pos, rot} (metres of Blender): the pieces of the places of a run.
static func piece(parent: Node3D, data: Dictionary, part: String, p: Dictionary) -> MeshInstance3D:
	var world: String = data.get("world", "schrein")
	var mesh: Mesh = load(PARTS % [world, part])
	if mesh == null:
		push_warning("part missing: " + part)
		return null
	_prepare(mesh, world, data.get("alpha", {}), false)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.transform = _placed(p, Transform3D(conv()))
	parent.add_child(node)
	return node

## The transform of a placement {pos, rot, scale} in metres of Blender.
static func _placed(p: Dictionary, c: Transform3D) -> Transform3D:
	var sc: Array = p.get("scale", [1, 1, 1])
	var b := Basis(Vector3(0, 0, 1), deg_to_rad(p["rot"])) * Basis.from_scale(Vector3(sc[0], sc[1], sc[2]))
	return c * Transform3D(b, Vector3(p["pos"][0], p["pos"][1], p["pos"][2]))

static func _prepare(mesh: Mesh, world: String, alpha: Dictionary, fades: bool) -> void:
	for s in mesh.get_surface_count():
		var m := mesh.surface_get_material(s) as StandardMaterial3D
		if m == null:
			continue
		if fades:
			mesh.surface_set_material(s, _fade_material(m, world, alpha))
			continue
		m.roughness = 0.82
		m.metallic = 0.0
		m.metallic_specular = 0.35
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		m.albedo_color = Color(1, 1, 1)
		var path := m.albedo_texture.resource_path if m.albedo_texture else ""
		var file := path.get_file()
		var folder := file.split("__")[0] if file.contains("__") else ""
		if folder == "bronze":
			m.metallic = 0.7
			m.roughness = 0.45
		var how: String = alpha.get(file, "")
		if folder.begins_with("decal_") or how == "blend":
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.render_priority = -1
		elif folder in CUT_FOLDERS or how == "cut":
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			m.alpha_scissor_threshold = 0.4
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		var glow := TEX % [world, folder + "__" + folder + "_leuchten.png"]
		if folder != "" and ResourceLoader.exists(glow):
			m.emission_enabled = true
			m.emission_texture = load(glow)
			m.emission = Color(1, 1, 1)
			m.emission_energy_multiplier = 3.0

## A crown or an overhang: the same picture in the material that thins out round her (fade_part.gdshader).
static func _fade_material(m: StandardMaterial3D, world: String, alpha: Dictionary) -> ShaderMaterial:
	var f := ShaderMaterial.new()
	f.shader = FADE
	f.set_shader_parameter("albedo_tex", m.albedo_texture)
	var file := m.albedo_texture.resource_path.get_file() if m.albedo_texture else ""
	var folder := file.split("__")[0] if file.contains("__") else ""
	f.set_shader_parameter("cut", 0.4 if alpha.get(file, "") != "" or folder in CUT_FOLDERS else 0.0)
	var glow := TEX % [world, folder + "__" + folder + "_leuchten.png"]
	if folder != "" and ResourceLoader.exists(glow):
		f.set_shader_parameter("glow_tex", load(glow))
		f.set_shader_parameter("glow_col", Color(3, 3, 3))
	return f

## The ground of a world without slabs: one plane over the square of its maps (forest, temple, castle).
static func ground(parent: Node3D, data: Dictionary) -> MeshInstance3D:
	var g: Dictionary = data.get("ground", {})
	if g.is_empty():
		return null
	var world: String = data["world"]
	var half := U.WORLD_HALF / U.UNITS_PER_M
	var plane := PlaneMesh.new()
	plane.size = Vector2(half * 2.0, half * 2.0)
	var mat := ShaderMaterial.new()
	mat.shader = GROUND
	var n: int = g["layers"]
	for i in n + 1:
		mat.set_shader_parameter("g%d" % i, load("res://assets/world/%s/ground/g%d.png" % [world, i]))
	for i in 2:
		var mp := "res://assets/world/%s/ground/map%d.png" % [world, i]
		if ResourceLoader.exists(mp):
			mat.set_shader_parameter("map%d" % i, load(mp))
	mat.set_shader_parameter("layers", n)
	mat.set_shader_parameter("tile", float(g["tile_m"]))
	mat.set_shader_parameter("half_m", half)
	var holes: Array = []
	for h in data.get("holes", []):
		holes.append(Vector4(h[0], h[1], h[2], h[3]))
	while holes.size() < 4:
		holes.append(Vector4(1, 0, 0, 0))
	mat.set_shader_parameter("holes", holes.slice(0, 4))
	plane.material = mat
	var mi := MeshInstance3D.new()
	mi.name = "Ground"
	mi.mesh = plane
	parent.add_child(mi)
	return mi

## The water of a world: over everything outside the hall (the Versunkener Tempel), over the box of its water map with
## that map as its mask (the brook of the forest, the basin of the temple), none (the castle); a world with a descent
## has more at its foot, below the floor. Returns the planes, the first is the one rings run through.
static func water(parent: Node3D, data: Dictionary) -> Array:
	var out: Array = []
	var w = data.get("wet")
	if w == null:
		return out
	var r: Array = data["rect"]
	var masked := w is Dictionary
	if masked:
		r = (w as Dictionary)["box"]
	out.append(_water_plane(parent, r, float(data["water"]), data["world"] if masked else ""))
	var deep: Array = data.get("deep", [])
	if deep.size() == 5:
		out.append(_water_plane(parent, deep.slice(0, 4), float(deep[4]), ""))
	return out

static func _water_plane(parent: Node3D, r: Array, level: float, mask_world: String) -> MeshInstance3D:
	var plane := PlaneMesh.new()
	plane.size = Vector2(r[2] - r[0], r[3] - r[1])
	plane.subdivide_width = 1
	plane.subdivide_depth = 1
	var mat := ShaderMaterial.new()
	mat.shader = WATER
	mat.set_shader_parameter("noise_tex", load("res://assets/fx/noise.png"))
	var none: Array = []
	for i in 12:
		none.append(Vector4(0, 0, -100, 0))
	mat.set_shader_parameter("ripples", none)
	if mask_world != "":
		mat.set_shader_parameter("mask_tex", load("res://assets/world/%s/water_mask.png" % mask_world))
		mat.set_shader_parameter("use_mask", 1.0)
		mat.set_shader_parameter("half_m", U.WORLD_HALF / U.UNITS_PER_M)
		# under the brighter night of forest and temple: darker water with a fainter net of light
		mat.set_shader_parameter("tint", Color(0.015, 0.04, 0.055))
		mat.set_shader_parameter("net", 0.06)
		mat.set_shader_parameter("clarity", 0.5)
	plane.material = mat
	var w := MeshInstance3D.new()
	w.name = "Water"
	w.mesh = plane
	w.position = Vector3((r[0] + r[2]) * 0.5, level, -(r[1] + r[3]) * 0.5)
	w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.layers = 4
	parent.add_child(w)
	return w
