class_name GearView
extends Node3D
## The finds of equipment on the ground (equipment_world_draw, equipment_lights of GameMaker): a column of light in
## the colour of its rarity, a soft glow at its foot, a small shadow, the picture of the piece that floats and bobs
## above it and a light of its own; all of it fades in over a third of a second. Reads Gear.drops, never changes them.

const SPRITE := preload("res://shaders/fx_sprite.gdshader")
const ORB := preload("res://shaders/fx_orb.gdshader")
const BLOB := preload("res://shaders/blob.gdshader")
const CAP := Gear.MAX_DROPS
const LIGHTS := 6                 # the finds nearest to her carry a light
const ICON_UNITS := 36.0          # the picture at three quarters of its 48 pixels (draw_sprite_ext .75)
const LIFT := 16.0                # it floats this high, bobbing 3 up and down
const COLUMN_H := 70.0

var sim: Sim
var cols := MultiMeshInstance3D.new()
var glows := MultiMeshInstance3D.new()
var shadows := MultiMeshInstance3D.new()
var icons: Array = []             # Sprite3D, one per find
var lights: Array = []            # OmniLight3D
var time := 0.0

func setup(s: Sim) -> void:
	sim = s
	var mat := ShaderMaterial.new()
	mat.shader = SPRITE
	mat.set_shader_parameter("tex", _column_texture())
	mat.render_priority = 1
	cols.multimesh = _multimesh(QuadMesh.new(), mat, CAP * 2)
	var gm := ShaderMaterial.new()
	gm.shader = ORB
	gm.set_shader_parameter("rim", 0.0)
	gm.render_priority = 1
	glows.multimesh = _multimesh(QuadMesh.new(), gm, CAP)
	var sm := ShaderMaterial.new()
	sm.shader = BLOB
	sm.render_priority = -2
	var plane := PlaneMesh.new()
	plane.size = Vector2(1, 1)
	shadows.multimesh = _multimesh(plane, sm, CAP)
	for n in [cols, glows, shadows]:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 60, 400))
		add_child(n)
	for i in CAP:
		var sp := Sprite3D.new()
		sp.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		sp.shaded = false
		sp.double_sided = true
		sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
		sp.pixel_size = ICON_UNITS / 48.0 / U.UNITS_PER_M
		sp.render_priority = 2
		sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		sp.visible = false
		icons.append(sp)
		add_child(sp)
	for i in LIGHTS:
		var l := OmniLight3D.new()
		l.shadow_enabled = false
		l.visible = false
		lights.append(l)
		add_child(l)

func _multimesh(mesh: PrimitiveMesh, mat: ShaderMaterial, cap: int) -> MultiMesh:
	mesh.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = cap
	mm.visible_instance_count = 0
	return mm

## A soft column: bright in the middle and at its foot, fading to the sides and upward.
static func _column_texture() -> ImageTexture:
	var w := 32
	var h := 128
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		var up := 1.0 - float(y) / float(h - 1)          # 0 at the foot (the lowest row), 1 at the top
		var v := pow(1.0 - up, 1.4)
		for x in w:
			var c := absf((x + 0.5) / w * 2.0 - 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, clampf(pow(1.0 - c * c, 2.0) * v, 0.0, 1.0)))
	return ImageTexture.create_from_image(img)

## The piece's picture (equipment_item_icon): the weapon of her class, else its place.
func icon_of(item: Dictionary) -> Texture2D:
	var kind: String = item["slot"]
	if kind == "weapon":
		kind = "weapon_" + sim.gear.klass
	return Ui.tex("eqi_" + kind)

func update(dt: float, ground: Callable) -> void:
	time += dt
	var D: Array = sim.gear.drops
	var view := U.view_rect(sim.hero.x, sim.hero.y, -60.0)
	var nc := 0
	var ng := 0
	var order: Array = []
	for i in CAP:
		var sp: Sprite3D = icons[i]
		if i >= D.size():
			sp.visible = false
			continue
		var d: Dictionary = D[i]
		var x: float = d["x"]
		var y: float = d["y"]
		if not view.has_point(Vector2(x, y)):
			sp.visible = false
			continue
		var r := int(d["item"]["rarity"])
		var col: Color = Gear.RARITY_COL[r]
		var fade := clampf(float(d["age"]) * 3.0, 0.0, 1.0)
		var g: float = ground.call(x, y)
		var foot := U.to3(x, y, 0.0) + Vector3(0, g, 0)
		# the column: a wide soft one and a narrow brighter core
		var mm := cols.multimesh
		# wider and brighter with the rarity, so white, blue, yellow and orange part also by their light
		mm.set_instance_transform(nc, Transform3D(Basis.from_scale(Vector3(16.0 + 6.0 * r, COLUMN_H + 10.0 * r, 1.0) / U.UNITS_PER_M), foot + Vector3(0, 6.0 / U.UNITS_PER_M, 0)))
		mm.set_instance_color(nc, Color(col.r * 1.2, col.g * 1.2, col.b * 1.2, (0.4 + 0.08 * r) * fade))
		mm.set_instance_custom_data(nc, Color(0, 0, 0, 0))
		nc += 1
		mm.set_instance_transform(nc, Transform3D(Basis.from_scale(Vector3(6.0 + 2.0 * r, (COLUMN_H + 10.0 * r) * 0.8, 1.0) / U.UNITS_PER_M), foot + Vector3(0, 6.0 / U.UNITS_PER_M, 0)))
		mm.set_instance_color(nc, Color(col.r * 1.8, col.g * 1.8, col.b * 1.8, (0.5 + 0.1 * r) * fade))
		mm.set_instance_custom_data(nc, Color(0, 0, 0, 0))
		nc += 1
		# a glow at its foot and a small shadow under the floating picture
		var beat := 0.5 + 0.5 * sin(time * 4.0 + int(d["id"]) * 2.1)
		glows.multimesh.set_instance_transform(ng, Transform3D(Basis.from_scale(Vector3.ONE * (0.9 + 0.12 * beat)), foot + Vector3(0, 4.0 / U.UNITS_PER_M, 0)))
		glows.multimesh.set_instance_color(ng, Color(col.r, col.g, col.b, 0.3 * fade))
		shadows.multimesh.set_instance_transform(ng, Transform3D(Basis.from_scale(Vector3(0.46, 1, 0.14)), U.to3(x, y, 0.0) + Vector3(0, g + 0.025, 0)))
		shadows.multimesh.set_instance_color(ng, Color(1, 1, 1, 0.8 * fade))
		ng += 1
		# the picture bobs above it (sin(t*3+i)*3)
		var bob := sin(time * 3.0 + i) * 3.0
		sp.texture = icon_of(d["item"])
		sp.position = foot + Vector3(0, (LIFT + ICON_UNITS * 0.5 + bob) / U.UNITS_PER_M, 0)
		sp.modulate = Color(1, 1, 1, fade)
		sp.visible = true
		order.append([U.pdist(sim.hero.x, sim.hero.y, x, y), foot, col, r, fade])
	cols.multimesh.visible_instance_count = nc
	glows.multimesh.visible_instance_count = ng
	shadows.multimesh.visible_instance_count = ng
	# a light of its own (atmosphere_source 95 + rarity * 18): the nearest finds
	order.sort_custom(func(a, b): return a[0] < b[0])
	for k in LIGHTS:
		var l: OmniLight3D = lights[k]
		if k >= order.size():
			l.visible = false
			continue
		var o: Array = order[k]
		l.visible = true
		l.position = (o[1] as Vector3) + Vector3(0, 14.0 / U.UNITS_PER_M, 0)
		l.light_color = o[2]
		l.omni_range = (95.0 + int(o[3]) * 18.0) / U.UNITS_PER_M
		l.light_energy = 1.1 * float(o[4]) * (0.92 + 0.08 * sin(time * 2.5 + k))
