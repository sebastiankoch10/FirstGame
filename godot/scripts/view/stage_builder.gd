class_name StageBuilder
extends RefCounted
## Builds the level from the generated stage file: every kit part once as a mesh, its places gathered by sector of
## the ground (so only what the picture shows is drawn), lights at the markers of the parts, the water of the court.

const PARTS := "res://assets/world/schrein/parts/%s.obj"
const TEX := "res://assets/world/schrein/tex/%s"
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
	var groups := {}
	for p in data["parts"]:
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
			var loaded: Mesh = load(PARTS % part)
			if loaded == null:
				push_warning("part missing: " + part)
			else:
				_prepare(loaded, part)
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
		var flat: bool = part.begins_with("decal_") or part.begins_with("teppich") or part in ["moos", "muscheln", "kiesel", "bodenornament", "feuerschale"]
		inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if flat else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		root.add_child(inst)
		drawn += 1
	var lights: Array = []
	for l in data["lights"]:
		var o := OmniLight3D.new()
		o.position = from_m(l["pos"])
		var kind: String = l["kind"]
		if kind == "licht_feuer":
			o.light_color = Color(1.0, 0.52, 0.2)
			o.light_energy = 7.0
			o.omni_range = 11.0
			o.omni_attenuation = 1.5
			o.shadow_enabled = true
			o.shadow_bias = 0.08
			o.position.y += 0.55
		else:
			o.light_color = Color(0.45, 0.4, 1.0) if kind.contains("koralle") else Color(0.9, 0.5, 1.0)
			o.light_energy = 2.2
			o.omni_range = 3.2
			o.omni_attenuation = 1.2
		o.light_specular = 0.6
		o.distance_fade_enabled = true
		o.distance_fade_begin = LIGHT_FADE_FROM
		o.distance_fade_length = LIGHT_FADE_LEN
		o.distance_fade_shadow = SHADOW_FADE_FROM
		o.set_meta("kind", kind)
		o.set_meta("base", o.light_energy)
		root.add_child(o)
		lights.append(o)
	return {"lights": lights, "groups": drawn}

static func _prepare(mesh: Mesh, _part: String) -> void:
	for s in mesh.get_surface_count():
		var m := mesh.surface_get_material(s) as StandardMaterial3D
		if m == null:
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
		if folder.begins_with("decal_"):
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.render_priority = -1
		elif folder in ["schilf", "bluete", "koralle", "koralle_blau", "koralle_fuss", "moos", "banner", "wasserpflanze", "ranke"]:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			m.alpha_scissor_threshold = 0.4
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		var glow := TEX % (folder + "__" + folder + "_leuchten.png")
		if folder != "" and ResourceLoader.exists(glow):
			m.emission_enabled = true
			m.emission_texture = load(glow)
			m.emission = Color(1, 1, 1)
			m.emission_energy_multiplier = 3.0

static func water(parent: Node3D, data: Dictionary) -> MeshInstance3D:
	var r: Array = data["rect"]
	var plane := PlaneMesh.new()
	plane.size = Vector2(r[2] - r[0], r[3] - r[1])
	plane.subdivide_width = 1
	plane.subdivide_depth = 1
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/water.gdshader")
	mat.set_shader_parameter("noise_tex", load("res://assets/fx/noise.png"))
	var none: Array = []
	for i in 12:
		none.append(Vector4(0, 0, -100, 0))
	mat.set_shader_parameter("ripples", none)
	plane.material = mat
	var w := MeshInstance3D.new()
	w.name = "Water"
	w.mesh = plane
	w.position = Vector3((r[0] + r[2]) * 0.5, float(data["water"]), -(r[1] + r[3]) * 0.5)
	w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w.layers = 4
	parent.add_child(w)
	return w
