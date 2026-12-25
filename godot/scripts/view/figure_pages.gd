class_name FigurePages
extends Node3D
## A figure whose pictures fill several atlases (the Arkanistin and her fox: one atlas of all their poses would be
## larger than a texture may be). Used like a FigureBatch: cells() gives a frame number that carries its page
## (page * PAGE + cell of that page), add() draws it with the batch of its page. A figure of one atlas has one page.

const PAGE := 100000

var pages: Array = []             # FigureBatch per atlas
var page_of := {}                 # action -> index of the page that holds it

func setup(actors: Array, cap: int, shader: Shader = FigureBatch.SHADER, art_size: float = 1.0) -> void:
	var names: Array = U.DIR_NAMES.duplicate()
	names.sort_custom(func(a, b): return a.length() > b.length())     # "down_left" before "left"
	for i in actors.size():
		var b := FigureBatch.new()
		b.setup(actors[i], cap, shader, art_size)
		add_child(b)
		pages.append(b)
		for key in b.anims:
			var action: String = key
			for d in names:
				if key.ends_with("_" + d):
					action = key.substr(0, key.length() - d.length() - 1)
					break
			if not page_of.has(action):
				page_of[action] = i

## Sets a value of the shader on every page and on the soft edge of a painted one.
func tune(key: String, value: Variant) -> void:
	for i in pages.size():
		tune_page(i, key, value)

func tune_page(i: int, key: String, value: Variant) -> void:
	var mat := ((pages[i] as FigureBatch).multimesh.mesh as QuadMesh).material as ShaderMaterial
	while mat != null:
		mat.set_shader_parameter(key, value)
		mat = mat.next_pass as ShaderMaterial

## Cell of an action seen from one of the eight facings: [first frame, frame count, mirrored]; an action no page holds
## falls back to standing on the first page (FigureBatch.cells).
func cells(action_name: String, dir8: int) -> Array:
	var p: int = page_of.get(action_name, 0)
	var c: Array = (pages[p] as FigureBatch).cells(action_name, dir8)
	return [p * PAGE + int(c[0]), c[1], c[2]]

func table(actions: Array) -> Array:
	var out: Array = []
	for a in actions:
		var row: Array = []
		for d in 8:
			row.append(cells(a, d))
		out.append(row)
	return out

func begin() -> void:
	for b in pages:
		b.begin()

func add(pos: Vector3, frame: int, flip: bool, flash: float = 0.0, lift: float = 0.0, tint: Color = Color(1, 1, 1, 0), dissolve: float = 0.0,
		wade: bool = false, size: float = 1.0, rim: bool = false, on_legs: bool = false) -> void:
	@warning_ignore("integer_division")
	var p := clampi(frame / PAGE, 0, pages.size() - 1)
	(pages[p] as FigureBatch).add(pos, frame % PAGE, flip, flash, lift, tint, dissolve, wade, size, rim, on_legs)

func end() -> void:
	for b in pages:
		b.end()
