class_name FigureBatch
extends MultiMeshInstance3D
## Draws all figures of one kind in one go (hero: one entry; horde: one batch per enemy kind). The hero and the
## small creatures are pixel figures (SHADER), the horde is painted at the resolution of the screen (PAINTED).
## The picture of every figure is a cell of the atlas written by tests/tools/godot/import_assets.py.

const SHADER := preload("res://shaders/figure.gdshader")
const GHOST := preload("res://shaders/figure_ghost.gdshader")      # the hero where something hides her
const PAINTED := preload("res://shaders/figure_painted.gdshader")  # a painted figure: filtered, not pixel art
const PAINTED_EDGE := preload("res://shaders/figure_painted_edge.gdshader")   # its soft rim, a second pass
const CUT := preload("res://shaders/figure_cut.gdshader")          # a painted figure cut at a water line, and its rim
const CUT_EDGE := preload("res://shaders/figure_cut_edge.gdshader")
const STILL := preload("res://shaders/figure_still.gdshader")      # who stands with the clock of the run
## The soft rim of each painted figure, a second pass over the solid one.
const EDGES := {PAINTED: PAINTED_EDGE, CUT: CUT_EDGE, LivingHero.FIGURE: LivingHero.EDGE}

var meta := {}
var anims := {}
var five_dirs := false
var capacity := 0
var art := 1.0                 # drawn size of one image pixel, in art pixels of a pixel figure (a painted figure: 0.5)
var n := 0

func setup(actor: String, cap: int, shader: Shader = SHADER, art_size: float = 1.0) -> void:
	capacity = cap
	art = art_size
	var f := FileAccess.open("res://assets/figures/%s.json" % actor, FileAccess.READ)
	meta = JSON.parse_string(f.get_as_text())
	anims = meta["anims"]
	five_dirs = (meta["dirs"] as Array).size() == 5
	var mat := _material(actor, shader)
	if shader == GHOST or shader == LivingHero.GHOST:
		mat.render_priority = -1       # before effects and hostile shots: those stay readable on top of her
	elif shader == STILL:
		mat.render_priority = -2       # like a soft rim: before her line and before every effect
	elif EDGES.has(shader):
		var edge := _material(actor, EDGES[shader])
		edge.render_priority = -2      # before her line and before every effect
		mat.next_pass = edge
	var quad := QuadMesh.new()
	quad.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.use_colors = true
	mm.mesh = quad
	mm.instance_count = cap
	mm.visible_instance_count = 0
	multimesh = mm
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if shader == LivingHero.SHADOW else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 60, 400))
	layers = 2

func _material(actor: String, shader: Shader) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = shader
	mat.set_shader_parameter("atlas", load("res://assets/figures/%s.png" % actor))
	mat.set_shader_parameter("cell", Vector2(meta["cell"][0], meta["cell"][1]))
	mat.set_shader_parameter("origin", Vector2(meta["origin"][0], meta["origin"][1]))
	mat.set_shader_parameter("grid", Vector2(meta["cols"], meta["rows"]))
	if shader != GHOST and shader != LivingHero.GHOST:
		mat.set_shader_parameter("texels", 1.0 / art)
	else:
		mat.set_shader_parameter("line_px", 1.0 / art)
	return mat

## Atlas cell of an action seen from one of the eight facings: [first frame, frame count, mirrored].
func cells(action_name: String, dir8: int) -> Array:
	var d := U.DIR_NAMES[dir8]
	var flip := false
	if five_dirs:
		match dir8:
			0:
				d = "left"
				flip = true
			1:
				d = "up_left"
				flip = true
			7:
				d = "down_left"
				flip = true
	var a = anims.get(action_name + "_" + d)
	if a == null:
		a = anims.get("idle_" + d)
	if a == null:
		a = anims.get("idle", [0, 1])      # a figure with a single picture
		flip = false
	return [int(a[0]), int(a[1]), flip]

## A row of pictures without facings (the small creatures): [first frame, frame count].
func sheet(sheet_name: String) -> Array:
	var a = anims.get(sheet_name, [0, 1])
	return [int(a[0]), int(a[1])]

## Cells of a list of actions for the eight facings, looked up once: table[action][dir8] = [first, count, mirrored].
func table(actions: Array) -> Array:
	var out: Array = []
	for a in actions:
		var row: Array = []
		for d in 8:
			row.append(cells(a, d))
		out.append(row)
	return out

## The outline of a figure: none, an elite, a blue pack, a follower in a yellow pack (figure.gdshaderinc).
const RIM := [0.0, 4.0, 16.0, 20.0]

func begin() -> void:
	n = 0

func add(pos: Vector3, frame: int, flip: bool, flash: float = 0.0, lift: float = 0.0, tint: Color = Color(1, 1, 1, 0), dissolve: float = 0.0, wade: bool = false,
		size: float = 1.0, rim: int = 0, on_legs: bool = false) -> void:
	if n >= capacity:
		return
	var sz := size * art
	multimesh.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3(sz, sz, sz)), pos))
	multimesh.set_instance_custom_data(n, Color(float(frame) + clampf(dissolve, 0.0, 1.0) * 0.9,
		(1.0 if flip else 0.0) + (2.0 if wade else 0.0) + RIM[rim] + (8.0 if on_legs else 0.0), flash, lift))
	multimesh.set_instance_color(n, tint)
	n += 1

func end() -> void:
	multimesh.visible_instance_count = n

## Picture of the eight-picture blow of the Laubpavian for the time of the blow (baboon_attack_frame): the hands go up
## until the stroke at 0.20 s, picture 4 lands with it, then it rises again.
static func strike_frame(t: float) -> int:
	if t < 0.2:
		return int(t / 0.05)
	if t < 0.28:
		return 4
	if t < 0.36:
		return 5
	return mini(7, 6 + int((t - 0.36) / 0.18))
