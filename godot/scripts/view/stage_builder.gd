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
const SAND := preload("res://shaders/sand_flow.gdshader")
const GLASS := preload("res://shaders/glass_part.gdshader")
const MELT := preload("res://shaders/glass_melt.gdshader")
const FLAT := preload("res://shaders/flat_part.gdshader")
const LAID := -4                  # a picture laid on the floor (mosaic, moss) comes before shadows, water, marks and blows: none may vanish under it
const SEA := preload("res://shaders/sea_water.gdshader")
const TEMPLE_WATER := preload("res://shaders/temple_water.gdshader")
const NOISE := preload("res://assets/fx/noise.png")
## the water of the spouts and basins of the temple: texture folder -> 1 it falls, 0 it stands
const WATERS := {"wasserfall": 1.0, "wasserspiegel": 0.0}
## worlds whose ground is no mix of materials but a shader of its own (ground.shader of the stage file)
const GROUNDS := {"glass": preload("res://shaders/glass_ground.gdshader")}

const FADE_ROLES := ["krone", "ueberhang"]   # build_kit FADE: they thin out round her instead of hiding her
const FLAT_ROLES := ["flachdekor", "boden"]  # flat on the floor: they cast no shadow
const CUT_FOLDERS := ["schilf", "bluete", "koralle", "koralle_blau", "koralle_fuss", "moos", "banner", "wasserpflanze", "ranke", "efeu_blatt", "grashalme", "korallenlaub", "schilfhalme", "strandgras_blatt", "seetang_blatt", "seerose_blatt"]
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
# falling and rising sand of the golden city: texture folder -> [speed along the picture, glow]
const SAND_FLOW := {"sandfall": [0.55, 0.0, 2.5], "sandstrom": [-0.4, 0.3, 4.33]}
# Worlds whose glow maps mark single spots of a material (a window in a wall, a sign in stone): only what the map
# marks glows, with this strength per texture folder ("": every other). The older worlds add their map to a full glow.
const GLOW_SPOTS := {"nebelgrat": {"buntglas": 0.9, "rosenschein": 0.45, "": 2.4}, "schrein": {"fensterglut": 0.55, "laternenglas": 1.5, "": 2.4}, "tempel": {"leuchtstein": 1.5, "": 2.4}, "wald": {"pilzsaum": 1.1, "": 2.6}, "goldstadt": {"fenster": 2.8, "zeichen": 2.6, "decal_zeichen": 2.6, "haus_tief": 3.0, "dach_tief": 2.6, "gasse_tief": 2.6, "kanal_tief": 2.2, "wasser_becken": 1.4, "": 1.6},
	"glaswueste": {"decal_glutriss": 0.6, "decal_einschlag": 0.28, "schmelz": 0.9, "": 1.4}}
# pictures of a material that lie too bright or too dark on the ground of their world
const FOLDER_TINT := {"glaswueste": {"decal_sand": Color(1.30, 1.24, 1.02), "boden_sand": Color(1.30, 1.24, 1.02), "decal_einschlag": Color(0.45, 0.45, 0.5),
	"mauer_dunkel": Color(0.78, 0.82, 1.0)}}
# and lights of a kind that differ in a world: the signs of the golden city shine turquoise on warm stone
const WORLD_LIGHTS := {"schrein": {"licht_laterne": [Color(1.0, 0.62, 0.30), 3.0, 6.4, 1.3, false], "licht_pflanze": [Color(0.25, 0.85, 0.80), 1.6, 5.0, 1.1, false],
		"licht_feuer": [Color(1.0, 0.52, 0.2), 4.2, 10.0, 1.5, true], "licht_koralle": [Color(0.45, 0.55, 1.0), 0.7, 3.2, 1.2, false], "licht_bluete": [Color(0.95, 0.5, 0.9), 0.6, 3.0, 1.2, false]},
	"tempel": {"licht_pflanze": [Color(0.25, 0.85, 0.85), 2.2, 4.6, 1.1, false]},
	"goldstadt": {"licht_pflanze": [Color(0.25, 0.8, 1.0), 1.5, 3.8, 1.0, false]},
	# the desert of glass: a caught stroke of lightning in every lantern, the ember of the holes, blue-green and violet crystals
	"glaswueste": {"licht_laterne": [Color(0.72, 0.66, 1.0), 3.2, 6.4, 1.2, false], "licht_koralle": [Color(1.0, 0.36, 0.09), 2.8, 6.5, 1.1, false],
		"licht_pflanze": [Color(0.2, 0.75, 0.9), 1.7, 4.0, 1.1, false], "licht_bluete": [Color(0.6, 0.38, 1.0), 2.4, 4.8, 1.1, false]}}
# the standing glass of the desert of glass (glass_part.gdshader): texture folder -> [colour of the body, light that comes
# through where it is thin, its strength, how much of the ember glows in its foot, of its sharp edges, of lightning in it]
const GLASS_PARTS := {
	"glas_schwarz": [Color(0.09, 0.10, 0.17), Color(0.16, 0.62, 0.70), 0.34, 1.0, 0.0, 0.0],
	"glas_welle": [Color(0.035, 0.05, 0.11), Color(0.30, 0.76, 1.0), 0.40, 1.0, 1.0, 0.0],
	"glas_violett": [Color(0.20, 0.10, 0.34), Color(0.62, 0.26, 1.0), 0.50, 0.4, 0.0, 0.9],
	"glas_klar": [Color(0.12, 0.22, 0.30), Color(0.30, 0.90, 0.95), 0.55, 0.5, 0.0, 0.0],
}
## how much of a metal a material is (its relief says how smooth). Low: a true metal shows only what stands round it,
## and a world without a sky has nothing to show, so gold would turn brown; its painted colour has to carry it.
const METAL := {"bronze": 0.5, "tempel_bronze": 0.3, "schalenbronze": 0.3, "messing": 0.22, "gold": 0.15, "eisen": 0.25}
const MELT_FOLDERS := {"glut": 1.0}    # molten glass (glass_melt.gdshader) -> its energy
const SECTOR := 12.0              # metres: places of a part within one sector are drawn in one go
const LIGHT_FADE_FROM := 33.0     # metres from the camera: lights further away fade out and cost nothing
const LIGHT_FADE_LEN := 6.0
const SHADOW_FADE_FROM := 29.0
## the glowing spots of the parts of the stage that stands: material -> [its energy as built, texture folder]; WorldChange
## lets them grow over the run
static var glowing := {}

## Blender (x east, y north, z up) -> Godot (x east, y up, z south). The OBJ files keep Blender's axes.
static func conv() -> Basis:
	return Basis(Vector3.RIGHT, -PI / 2.0)

static func from_m(p: Array) -> Vector3:
	return Vector3(p[0], p[2], -p[1])

static func build(parent: Node3D, data: Dictionary) -> Dictionary:
	var world: String = data.get("world", "schrein")
	var alpha: Dictionary = data.get("alpha", {})
	glowing = {}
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
	var uneven := has_relief(data)
	var draped := {}                    # flat pictures: their shader lays them on the ground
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
				if uneven and flat_part.get(part, false):
					_drape(loaded)
					if loaded.surface_get_material(0) is ShaderMaterial:
						draped[part] = true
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
			if p.has("lean") and not draped.has(part):
				b = Basis(Vector3(1, 0, p["lean"][0]), Vector3(0, 1, -float(p["lean"][1])), Vector3(0, 0, 1)) * b
			mm.set_instance_transform(i, c * Transform3D(b, Vector3(p["pos"][0], p["pos"][1], p["pos"][2])))
		var inst := MultiMeshInstance3D.new()
		inst.name = key.replace("|", "_")
		inst.multimesh = mm
		inst.layers = 1
		var flat: bool = part.begins_with("decal_") or part.begins_with("teppich") or part in ["moos", "muscheln", "kiesel", "bodenornament", "feuerschale"] \
			or flat_part.get(part, false)
		inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if flat or SAND_FLOW.has(part) else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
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
			gates[id]["wings"].append([node, _placed(p["shut"].merged({"scale": p["scale"]}), c), node.transform])
		else:
			node.visible = false
			gates[id]["closures"].append([node, node.position])
	var lights: Array = []
	for l in data["lights"]:
		var o := light(l, world)
		root.add_child(o)
		lights.append(o)
	flames(root, data["lights"])
	# the rooms without a roof of the castle: a warm glow of hearth and lanterns (inner_col of the template)
	if world == "nebelgrat":
		for r in data.get("rooms", []):
			var hearth := OmniLight3D.new()
			hearth.position = from_m([(float(r[0]) + float(r[2])) * 0.5, (float(r[1]) + float(r[3])) * 0.5, 2.2])
			hearth.light_color = Color(1.0, 0.64, 0.32)
			hearth.light_energy = 0.9
			hearth.omni_range = maxf(float(r[2]) - float(r[0]), float(r[3]) - float(r[1])) * 0.75
			hearth.shadow_enabled = false
			hearth.distance_fade_enabled = true
			hearth.distance_fade_begin = LIGHT_FADE_FROM
			hearth.distance_fade_length = LIGHT_FADE_LEN
			root.add_child(hearth)
			# less daylight inside its walls (u_inner): a soft dim on the floor only
			var dim := Decal.new()
			var shade := GradientTexture2D.new()
			shade.gradient = Gradient.new()
			shade.gradient.colors = PackedColorArray([Color(0.05, 0.04, 0.08, 1.0), Color(0.05, 0.04, 0.08, 1.0)])
			dim.texture_albedo = shade
			dim.albedo_mix = 0.3
			dim.size = Vector3(absf(float(r[2]) - float(r[0])), 0.5, absf(float(r[3]) - float(r[1])))
			dim.position = from_m([(float(r[0]) + float(r[2])) * 0.5, (float(r[1]) + float(r[3])) * 0.5, 0.0])
			dim.distance_fade_enabled = true
			dim.distance_fade_begin = LIGHT_FADE_FROM
			dim.distance_fade_length = LIGHT_FADE_LEN
			root.add_child(dim)
	return {"lights": lights, "groups": drawn, "gates": gates}

static func has_relief(data: Dictionary) -> bool:
	return (data.get("map", {}) as Dictionary).has("relief")

## A picture that lies on the ground follows its height (flat_part.gdshader); slabs and roots have a thickness of their own.
static func _drape(mesh: Mesh) -> void:
	for s in mesh.get_surface_count():
		var m := mesh.surface_get_material(s) as StandardMaterial3D
		if m == null or m.transparency != BaseMaterial3D.TRANSPARENCY_ALPHA or m.emission_enabled:
			continue
		var f := ShaderMaterial.new()
		f.shader = FLAT
		f.render_priority = LAID
		f.set_shader_parameter("albedo_tex", m.albedo_texture)
		f.set_shader_parameter("tint", m.albedo_color)
		if m.normal_enabled:
			f.set_shader_parameter("surface_tex", m.normal_texture)
			f.set_shader_parameter("rough_from", 1.0)
		mesh.surface_set_material(s, f)

## The height of the ground of a generated map as a picture (metres) for the ground and all that lies flat on it
## (shaders/relief.gdshaderinc); a flat map switches it off.
static func relief(data: Dictionary) -> ImageTexture:
	var R: Dictionary = (data.get("map", {}) as Dictionary).get("relief", {})
	RenderingServer.global_shader_parameter_set("relief_on", 0.0 if R.is_empty() else 1.0)
	if R.is_empty():
		return null
	var out: Array[ImageTexture] = []
	for key in ["h", "bed"]:
		var a: PackedFloat32Array = (R[key] as PackedFloat32Array).duplicate()
		for i in a.size():
			a[i] /= U.UNITS_PER_M
		out.append(ImageTexture.create_from_image(Image.create_from_data(MapRelief.N, MapRelief.N, false, Image.FORMAT_RF, a.to_byte_array())))
	RenderingServer.global_shader_parameter_set("relief_map", out[0])
	return out[1]

## The fire of the bowls and candles: upright tongues (the matter of boss_flame.gdshader) at their light's marker.
## Per kind: tongues, width, height (metres), spread of the feet, colour, lift of the feet over the marker.
const FLAMES := {
	"licht_feuer": [7, 0.4, 0.9, 0.2, Color(3.0, 1.35, 0.4, 0.85), 0.1],
	"licht_kerze": [1, 0.09, 0.22, 0.0, Color(2.4, 1.5, 0.6, 0.85), 0.0],
}

static func flames(parent: Node3D, lights: Array) -> void:
	var rows: Array = []      # [foot, width, height, colour, custom]
	for i in lights.size():
		var F: Array = FLAMES.get(lights[i]["kind"], [])
		if F.is_empty():
			continue
		var foot := from_m(lights[i]["pos"]) + Vector3(0.0, float(F[5]), 0.0)
		for k in int(F[0]):
			var seed_k := fmod(float(i * 7 + k) * 0.6180339, 1.0)
			var a := TAU * float(k) / maxf(1.0, float(F[0]) - 1.0)
			var r: float = 0.0 if k == 0 else F[3]          # the first stands in the middle, taller than the rest
			var size: float = 1.0 if k == 0 else 0.55 + 0.3 * seed_k
			rows.append([foot + Vector3(cos(a) * r, 0.0, sin(a) * r), F[1] * (0.7 + 0.3 * size), F[2] * size,
					F[4], Color((seed_k - 0.5) * 0.25, seed_k, 1.0, 0.0)])
	if rows.is_empty():
		return
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/boss_flame.gdshader")
	mat.set_shader_parameter("tex", preload("res://assets/fx/matter/flame.png"))
	mat.set_shader_parameter("play", 0.4)
	mat.set_shader_parameter("pull", 0.45)
	var mesh := QuadMesh.new()
	mesh.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = rows.size()
	for i in rows.size():
		var row: Array = rows[i]
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(row[1], row[2], 1.0)), row[0]))
		mm.set_instance_color(i, row[3])
		mm.set_instance_custom_data(i, row[4])
	var node := MultiMeshInstance3D.new()
	node.name = "Flammen"
	node.multimesh = mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 80, 400))
	parent.add_child(node)

## A light of a part {kind, pos (metres of Blender)}: its colour, strength and reach by kind; far away it fades out.
static func light(l: Dictionary, world: String = "") -> OmniLight3D:
	var o := OmniLight3D.new()
	o.position = from_m(l["pos"])
	var kind: String = l["kind"]
	var L: Array = (WORLD_LIGHTS.get(world, {}) as Dictionary).get(kind, LIGHTS.get(kind, LIGHTS["licht_bluete"]))
	o.light_color = L[0]
	o.light_energy = L[1]
	o.omni_range = L[2]
	o.omni_attenuation = L[3]
	o.shadow_enabled = L[4]
	if kind == "licht_feuer":
		o.shadow_bias = 0.08
		o.position.y += 0.55
	o.light_specular = 0.6 if world != "glaswueste" else 0.04   # a mirror shows it as a glaring spot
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
		var path := m.albedo_texture.resource_path if m.albedo_texture else ""
		var file := path.get_file()
		var folder := file.split("__")[0] if file.contains("__") else ""
		if SAND_FLOW.has(folder):                   # sand that falls or rises: its picture runs along it
			var f := ShaderMaterial.new()
			f.shader = SAND
			f.set_shader_parameter("top", float(SAND_FLOW[folder][2]))
			f.set_shader_parameter("speed", float(SAND_FLOW[folder][0]))
			f.set_shader_parameter("glow", float(SAND_FLOW[folder][1]))
			mesh.surface_set_material(s, f)
			continue
		if WATERS.has(folder):
			var f := ShaderMaterial.new()
			f.shader = TEMPLE_WATER
			f.set_shader_parameter("noise_tex", NOISE)
			f.set_shader_parameter("falls", WATERS[folder])
			mesh.surface_set_material(s, f)
			continue
		if GLASS_PARTS.has(folder):                 # standing glass: it glows where it is thin and shows the storm
			var G: Array = GLASS_PARTS[folder]
			var f := ShaderMaterial.new()
			f.shader = GLASS
			f.set_shader_parameter("albedo_tex", m.albedo_texture)
			f.set_shader_parameter("noise_tex", NOISE)
			f.set_shader_parameter("body", G[0])
			f.set_shader_parameter("thin", G[1])
			f.set_shader_parameter("thin_k", G[2])
			f.set_shader_parameter("ember", G[3])
			f.set_shader_parameter("edges", G[4])
			f.set_shader_parameter("veins", G[5])
			f.set_shader_parameter("vein_tex", load("res://assets/world/%s/ground/g2.png" % world))
			f.set_shader_parameter("fades", 1.0 if fades else 0.0)
			mesh.surface_set_material(s, f)
			continue
		if MELT_FOLDERS.has(folder):                # molten glass
			var f := ShaderMaterial.new()
			f.shader = MELT
			f.set_shader_parameter("noise_tex", NOISE)
			f.set_shader_parameter("energy", MELT_FOLDERS[folder])
			mesh.surface_set_material(s, f)
			continue
		if fades:
			mesh.surface_set_material(s, _fade_material(m, world, alpha))
			continue
		m.roughness = 0.82
		m.metallic = 0.0
		m.metallic_specular = 0.35
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		m.albedo_color = Color(1, 1, 1)
		if FOLDER_TINT.has(world) and (FOLDER_TINT[world] as Dictionary).has(folder):
			m.albedo_color = FOLDER_TINT[world][folder]
		if folder == "bronze":
			m.metallic = 0.7
			m.roughness = 0.45
		var deep := _surface(world, folder)
		if deep != null:                            # its relief lights up under every fire, its gloss shows the sky
			m.normal_enabled = true
			m.normal_texture = deep
			m.roughness_texture = deep
			m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
			m.roughness = 1.0
			m.metallic_specular = 0.7 if METAL.has(folder) else 0.45
			m.metallic = METAL.get(folder, 0.0)
		var how: String = alpha.get(file, "")
		if folder.begins_with("decal_") or how == "blend":
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.render_priority = LAID if folder.begins_with("decal_") else -1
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
			if GLOW_SPOTS.has(world):
				var S: Dictionary = GLOW_SPOTS[world]
				m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
				m.emission_energy_multiplier = float(S.get(folder, S[""]))
			glowing[m] = [m.emission_energy_multiplier, folder]

## The relief of a material of a world (tests/tools/world3d/relief.py), null: it has none.
static func _surface(world: String, folder: String) -> Texture2D:
	var path := TEX % [world, folder + "__" + folder + "_relief.png"]
	return load(path) if folder != "" and ResourceLoader.exists(path) else null

## A crown or an overhang: the same picture in the material that thins out round her (fade_part.gdshader).
static func _fade_material(m: StandardMaterial3D, world: String, alpha: Dictionary) -> ShaderMaterial:
	var f := ShaderMaterial.new()
	f.shader = FADE
	f.set_shader_parameter("albedo_tex", m.albedo_texture)
	var file := m.albedo_texture.resource_path.get_file() if m.albedo_texture else ""
	var folder := file.split("__")[0] if file.contains("__") else ""
	var deep := _surface(world, folder)
	if deep != null:
		f.set_shader_parameter("surface_tex", deep)
		f.set_shader_parameter("rough_from", 1.0)
	f.set_shader_parameter("cut", 0.4 if alpha.get(file, "") != "" or folder in CUT_FOLDERS else 0.0)
	var glow := TEX % [world, folder + "__" + folder + "_leuchten.png"]
	if folder != "" and ResourceLoader.exists(glow):
		f.set_shader_parameter("glow_tex", load(glow))
		var e := 3.0
		if GLOW_SPOTS.has(world):
			e = float((GLOW_SPOTS[world] as Dictionary).get(folder, GLOW_SPOTS[world][""]))
		f.set_shader_parameter("glow_col", Color(e, e, e))
	return f

## The ground of a world without slabs: one plane over the square of its maps (forest, temple, castle). On a generated
## map the plane covers it all and its cover comes from the plan (gen_ground); the boss block keeps the maps of the floor
## plan, moved with it.
static func ground(parent: Node3D, data: Dictionary) -> MeshInstance3D:
	var g: Dictionary = data.get("ground", {})
	if g.is_empty():
		relief(data)
		return null
	var world: String = data["world"]
	var half := U.WORLD_HALF / U.UNITS_PER_M
	var plane := PlaneMesh.new()
	plane.size = Vector2(half * 2.0, half * 2.0)
	var mat := ShaderMaterial.new()
	var G: Dictionary = data.get("gen", {})
	var mid := Vector3.ZERO
	if not G.is_empty():
		var r: Array = data["rect"]
		plane.size = Vector2(r[2] - r[0], r[3] - r[1]) + Vector2.ONE * GEN_EDGE * 2.0   # the camera follows her to the rim: the floor goes on past it
		mid = Vector3((r[0] + r[2]) * 0.5, 0.0, -(r[1] + r[3]) * 0.5)
		var made := ahead if not ahead.is_empty() and is_same(ahead["gen"], G) else draw(G)
		ahead = {}
		mat.set_shader_parameter("gen_map", ImageTexture.create_from_image(made["ground"]))
		mat.set_shader_parameter("gen_on", 1.0)
		mat.set_shader_parameter("gen_rect", Vector4(r[0], r[1], r[2], r[3]))
		var X: Array = G["src"]
		var dx: float = G["dx"]
		var dy: float = G["dy"]
		var w := MapGen.to_m(float(X[0]) + dx, float(X[3]) + dy)
		var e := MapGen.to_m(float(X[2]) + dx, float(X[1]) + dy)
		mat.set_shader_parameter("block_rect", Vector4(w[0], w[1], e[0], e[1]))
		mat.set_shader_parameter("shift", Vector2(dx / U.UNITS_PER_M, -dy / U.UNITS_PER_M))
		if made["void"] != null:       # the depth of the golden city lies open, the glass has holes
			mat.set_shader_parameter("void_map", ImageTexture.create_from_image(made["void"]))
			mat.set_shader_parameter("void_on", 1.0)
			mat.set_shader_parameter("void_rect", Vector4(r[0] - GEN_EDGE, r[1] - GEN_EDGE, r[2] + GEN_EDGE, r[3] + GEN_EDGE))
	elif g.get("void", false):                                     # and on its floor plan
		mat.set_shader_parameter("void_map", load("res://assets/world/%s/ground/void.png" % world))
		mat.set_shader_parameter("void_on", 1.0)
		mat.set_shader_parameter("void_rect", Vector4(-half, -half, half, half))
	var bed := relief(data)
	if bed != null:
		plane.subdivide_width = int(plane.size.x * 2.0)
		plane.subdivide_depth = int(plane.size.y * 2.0)
		mat.set_shader_parameter("bed_map", bed)
		mat.set_shader_parameter("bed_on", 1.0)
		var cliff := "res://assets/world/%s/ground/cliff.png" % world
		if ResourceLoader.exists(cliff):
			mat.set_shader_parameter("cliff_tex", load(cliff))
			mat.set_shader_parameter("cliff_deep", load(cliff.replace("cliff.png", "cliff_relief.png")))
	mat.shader = GROUNDS.get(g.get("shader", ""), GROUND)
	if g.has("shader"):
		mat.set_shader_parameter("noise_tex", NOISE)
	var n: int = g["layers"]
	for i in n + 1:
		mat.set_shader_parameter("g%d" % i, load("res://assets/world/%s/ground/g%d.png" % [world, i]))
		var deep := "res://assets/world/%s/ground/g%d_relief.png" % [world, i]
		if ResourceLoader.exists(deep):
			mat.set_shader_parameter("r%d" % i, load(deep))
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
	mi.position = mid
	if bed != null:
		mi.custom_aabb = AABB(Vector3(-plane.size.x * 0.5, -30.0, -plane.size.y * 0.5), Vector3(plane.size.x, 60.0, plane.size.y))
	parent.add_child(mi)
	return mi

const GEN_RES := 512              # texels over a generated map (13.5 units each; the template painted 2048)
const GEN_EDGE := 20.0            # metres the ground and the water of a generated map reach past its edge
const VOID_RES := 2048            # texels of the map of the depth over the whole ground (4.3 units each)

static var ahead := {}             # the pictures of the ground of the next map, made beforehand (main.gd, _draw_ahead)

## The pictures of the ground of a generated map from its plan alone: also beside the game, on another thread.
static func draw(G: Dictionary) -> Dictionary:
	var deep := not ((G.get("voids", []) as Array).is_empty() and (G.get("panes", []) as Array).is_empty() and (G.get("pits", []) as Array).is_empty())
	return {"gen": G, "ground": gen_ground(G), "void": gen_void(G) if deep else null}

## Where a generated map has no ground (the clefts, openings and the crack round the golden city and what lies under the
## windows of its floor, MapGen voids and panes): white
## over the boxes of the plan, over the whole plane of the ground.
static func gen_void(G: Dictionary) -> Image:
	var edge := GEN_EDGE * U.UNITS_PER_M
	var k := float(VOID_RES) / (float(MapGen.SIZE) + 2.0 * edge)
	var im := Image.create(VOID_RES, VOID_RES, false, Image.FORMAT_L8)
	im.fill(Color.BLACK)
	for v in (G.get("voids", []) as Array) + (G.get("panes", []) as Array):
		var x0 := clampi(int(round((float(v[0]) + edge) * k)), 0, VOID_RES)
		var y0 := clampi(int(round((float(v[1]) + edge) * k)), 0, VOID_RES)
		var x1 := clampi(int(round((float(v[2]) + edge) * k)), 0, VOID_RES)
		var y1 := clampi(int(round((float(v[3]) + edge) * k)), 0, VOID_RES)
		if x1 > x0 and y1 > y0:
			im.fill_rect(Rect2i(x0, y0, x1 - x0, y1 - y0), Color.WHITE)
	for v in G.get("pits", []):                    # holes with molten glass: discs
		var c := Vector2(float(v[0]) + edge, float(v[1]) + edge) * k
		var r := float(v[2]) * k
		for ty in range(int(c.y - r), int(c.y + r) + 2):
			var half := r * r - (ty + 0.5 - c.y) * (ty + 0.5 - c.y)
			if half > 0.0:
				var x0 := int(round(c.x - sqrt(half)))
				im.fill_rect(Rect2i(x0, ty, int(round(c.x + sqrt(half))) - x0, 1), Color.WHITE)
	return im

## The cover of a generated map (w3g_ground): the patches of the plan by channel (the strongest wins, soft to their
## edge), bare ground under the clearings of the events, then the paths in their channel, soft to the sides. The boss
## block is left to the maps of the floor plan (ground.gdshader).
static func gen_ground(G: Dictionary) -> Image:
	var n := GEN_RES
	var k := float(n) / float(G.get("size", MapGen.SIZE))
	var ch: Array = []                         # packed arrays are values: each is taken out, changed and put back
	for c in 3:
		var a := PackedFloat32Array()
		a.resize(n * n)
		ch.append(a)
	for e in G["patches"]:                     # [channel, x, y, r, strength]
		var c := int(e[0])
		if c < 0 or c > 2:
			continue
		var buf: PackedFloat32Array = ch[c]
		var cx: float = float(e[1]) * k
		var cy: float = float(e[2]) * k
		var r: float = float(e[3]) * k
		var v: float = e[4]
		for ty in range(maxi(0, int(cy - r)), mini(n - 1, int(cy + r) + 1) + 1):
			var ddy := ty + 0.5 - cy
			for tx in range(maxi(0, int(cx - r)), mini(n - 1, int(cx + r) + 1) + 1):
				var ddx := tx + 0.5 - cx
				var d := sqrt(ddx * ddx + ddy * ddy)
				if d < r:
					var q := v * (1.0 - d / r)
					var at := ty * n + tx
					if q > buf[at]:
						buf[at] = q
		ch[c] = buf
	for c in 3:                                # the clearings of the events: the bare base
		var buf: PackedFloat32Array = ch[c]
		for e in G["events"]:
			var cx: float = float(e["x"]) * k
			var cy: float = float(e["y"]) * k
			var r: float = (float(e["r"]) + 40.0) * k
			for ty in range(maxi(0, int(cy - r)), mini(n - 1, int(cy + r) + 1) + 1):
				for tx in range(maxi(0, int(cx - r)), mini(n - 1, int(cx + r) + 1) + 1):
					if Vector2(tx + 0.5 - cx, ty + 0.5 - cy).length() < r:
						buf[ty * n + tx] = 0.0
		ch[c] = buf
	var rc := int(G.get("rim_ch", -1))             # the desert round the golden city: its cover in the band of the south
	if rc >= 0 and rc <= 2:                        # rim and in the outermost texels, which the ground repeats beyond the map
		var buf: PackedFloat32Array = ch[rc]
		var band := (MapGen.RIM + 60.0) * k
		var all: bool = G.get("rim_all", true)     # the desert of glass has sand only in the south
		for ty in n:
			var south := clampf((float(ty) + 0.5 - (float(n) - band)) / (band * 0.5), 0.0, 1.0)
			for tx in n:
				var q := 1.0 if (all and (tx < 2 or ty < 2 or tx > n - 3)) else south
				if q > buf[ty * n + tx]:
					buf[ty * n + tx] = q
		ch[rc] = buf
	var pc := int(G["path_ch"])
	if pc >= 0 and pc <= 2:
		var buf: PackedFloat32Array = ch[pc]
		for e in G["paths"]:                   # [x0, y0, x1, y1, width, ...]: soft to the sides, 0.62 of the width
			var a := Vector2(e[0], e[1]) * k
			var b := Vector2(e[2], e[3]) * k
			var r: float = float(e[4]) * 0.62 * k
			for ty in range(maxi(0, int(minf(a.y, b.y) - r)), mini(n - 1, int(maxf(a.y, b.y) + r) + 1) + 1):
				for tx in range(maxi(0, int(minf(a.x, b.x) - r)), mini(n - 1, int(maxf(a.x, b.x) + r) + 1) + 1):
					var p := Vector2(tx + 0.5, ty + 0.5)
					var d := p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b))
					if d < r:
						var q := 1.0 - d / r
						var at := ty * n + tx
						if q > buf[at]:
							buf[at] = q
		ch[pc] = buf
	var bytes := PackedByteArray()
	bytes.resize(n * n * 3)
	var c0: PackedFloat32Array = ch[0]
	var c1: PackedFloat32Array = ch[1]
	var c2: PackedFloat32Array = ch[2]
	for i in n * n:
		bytes[i * 3] = int(clampf(c0[i], 0.0, 1.0) * 255.0)
		bytes[i * 3 + 1] = int(clampf(c1[i], 0.0, 1.0) * 255.0)
		bytes[i * 3 + 2] = int(clampf(c2[i], 0.0, 1.0) * 255.0)
	return Image.create_from_data(n, n, false, Image.FORMAT_RGB8, bytes)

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
	elif data.has("gen"):
		r = [r[0] - GEN_EDGE, r[1] - GEN_EDGE, r[2] + GEN_EDGE, r[3] + GEN_EDGE]
	out.append(_water_plane(parent, r, float(data["water"]), data["world"] if masked else "", w is String and data.has("gen")))
	for k in data.get("sea", {}):                  # the lake of a Zwischenlevel has colours of its own
		((out[0] as MeshInstance3D).mesh.surface_get_material(0) as ShaderMaterial).set_shader_parameter(k, data["sea"][k])
	var deep: Array = data.get("deep", [])
	if deep.size() == 5:
		out.append(_water_plane(parent, deep.slice(0, 4), float(deep[4]), ""))
	return out

static func _water_plane(parent: Node3D, r: Array, level: float, mask_world: String, sea: bool = false) -> MeshInstance3D:
	var plane := PlaneMesh.new()
	plane.size = Vector2(r[2] - r[0], r[3] - r[1])
	plane.subdivide_width = 1
	plane.subdivide_depth = 1
	var mat := ShaderMaterial.new()
	mat.shader = SEA if sea else WATER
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
