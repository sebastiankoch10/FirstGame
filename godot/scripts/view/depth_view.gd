class_name DepthView
extends Node3D
## What lies and moves in the depth of a generated map (Weltregel W2: three layers, each with motion of its own), for
## the eye only: water under the whole map, which shows only where the ground opens (deep_water.gdshader), and
## creatures that swim in it (deep_swimmer.gdshader). The golden city has its own depth (MapGen._deep_city).

## per world: level of the water (metres), tint, glow, strength of the glow early and late, how much it hides, net of
## light, flow (metres a second); swimmers [how many, kind (0 carp, 1 ray), length in metres, colour, metres a second]
const WORLDS := {
	"wald": {"level": -4.55, "tint": Color(0.004, 0.05, 0.06), "glow": Color(0.08, 0.62, 0.58), "early": 0.22, "late": 0.7, "body": 0.7, "net": 0.22, "flow": 0.9,
		"swim": [9, 0, 2.1, Color(1.5, 0.75, 0.22), 0.9]},
	# the sea of the sunken temple has a surface of its own (sea_water.gdshader, no sheet); great rays glide over the city
	"schrein": {"level": -1.5, "sheet": false, "swim": [7, 1, 4.4, Color(0.22, 0.75, 0.72), 0.9]},
	# the cistern of the temple: its water stands under every terrace at the same depth (rows), pale rays glide in it
	"tempel": {"level": -3.15, "rows": true, "tint": Color(0.006, 0.07, 0.085), "glow": Color(0.10, 0.72, 0.68), "early": 0.45, "late": 0.6, "body": 0.62, "net": 0.55, "flow": 0.0,
		"swim": [7, 1, 2.3, Color(0.55, 1.35, 1.25), 0.8]},
}
const NEAR_M := 26.0              # swimmers keep within this many metres of her along their way

var sim: Sim
var W: Dictionary = {}
var water: Node3D
var school: MultiMeshInstance3D
var fish: Array = []              # {line, at (units along it), off, dir, v, size, phase}
var rng := RandomNumberGenerator.new()
var time := 0.0

func setup(s: Sim) -> void:
	sim = s
	rng.seed = 2512
	stage()

## The map stands anew.
func stage() -> void:
	for n in [water, school]:
		if n != null:
			n.queue_free()
	water = null
	school = null
	fish = []
	W = WORLDS.get(sim.map.world, {}) if sim.map.data.has("gen") else {}
	if W.is_empty():
		return
	var lines := ways()
	if W.get("sheet", true):
		_sheets(lines)
	_shoal(lines)

func _sheets(lines: Array) -> void:
	var span := (U.size / U.UNITS_PER_M) + 2.0 * StageBuilder.GEN_EDGE
	var mid := U.to3(U.size * 0.5, U.size * 0.5)
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/deep_water.gdshader")
	mat.render_priority = -2
	mat.set_shader_parameter("noise_tex", preload("res://assets/fx/noise.png"))
	for k in ["tint", "glow", "early", "late", "body", "net", "flow"]:
		mat.set_shader_parameter({"early": "glow_k", "late": "glow_late"}.get(k, k), W[k])
	for e in lines:
		if e[0] == e[2]:
			mat.set_shader_parameter("turn_x", U.to3(e[0], 0.0).x)
	water = Node3D.new()
	add_child(water)
	var rows := 3 if W.has("rows") else 1
	var deep := MapGen.Z / U.UNITS_PER_M
	for r in rows:
		var plane := PlaneMesh.new()
		plane.size = Vector2(span, span if rows == 1 else deep)
		plane.material = mat
		var sheet := MeshInstance3D.new()
		sheet.mesh = plane
		var at := U.to3(U.size * 0.5, (r + 0.5) * MapGen.Z)
		sheet.position = Vector3(mid.x, W["level"], mid.z) if rows == 1 else Vector3(at.x, _level(r), at.z)
		sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		water.add_child(sheet)

func _shoal(lines: Array) -> void:
	var S: Array = W["swim"]
	if lines.is_empty() or int(S[0]) == 0:
		return
	var fm := ShaderMaterial.new()
	fm.shader = preload("res://shaders/deep_swimmer.gdshader")
	fm.render_priority = -1
	var fp := PlaneMesh.new()
	fp.size = Vector2(1, 1)
	fp.material = fm
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = fp
	mm.instance_count = int(S[0])
	mm.visible_instance_count = 0
	school = MultiMeshInstance3D.new()
	school.multimesh = mm
	school.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	school.custom_aabb = AABB(Vector3(-400, -40, -400), Vector3(800, 80, 800))
	add_child(school)
	for i in int(S[0]):
		fish.append({"line": -1, "at": 0.0, "off": 0.0, "dir": 1.0, "v": 1.0, "size": rng.randf_range(0.7, 1.25), "phase": rng.randf() * TAU})

## The lines something can swim along: the ravine of the forest [x0, y0, x1, y1] (world units).
func ways() -> Array:
	var G: Dictionary = sim.map.data.get("gen", {})
	if G.has("isles"):                             # the channels between the islands and the lagoon
		var far := MapGen.SIZE
		var a := MapGen.Z
		var m := far * 0.5
		return [[a, 0.0, a, far], [2.0 * a, 0.0, 2.0 * a, far], [0.0, a, far, a], [0.0, 2.0 * a, far, 2.0 * a],
			[a, m - 420.0, 2.0 * a, m - 420.0], [a, m + 460.0, 2.0 * a, m + 460.0], [m - 700.0, a, m - 700.0, 2.0 * a], [m + 700.0, a, m + 700.0, 2.0 * a]]
	if not W.has("rows"):
		return G.get("ravines", [])
	var out: Array = []                            # the cistern: past every opening of the floor
	for v in (G.get("voids", []) as Array) + (G.get("panes", []) as Array):
		var y := (float(v[1]) + float(v[3])) * 0.5
		out.append([float(v[0]) - 420.0, y, float(v[2]) + 420.0, y])
	return out

## Height of the water under a row of terraces (metres).
func _level(row: int) -> float:
	if not W.has("rows"):
		return W["level"]
	return float(W["level"]) + sim.map.floor_h(MapGen.RIM + 4.0, (row + 0.5) * MapGen.Z) / U.UNITS_PER_M

## dt 0 while the game stands.
func update(dt: float) -> void:
	time += dt
	if school == null:
		return
	var lines := ways()
	var S: Array = W["swim"]
	var mm := school.multimesh
	var n := 0
	var reach := NEAR_M * U.UNITS_PER_M
	for f in fish:
		if int(f["line"]) < 0 or not _near(lines[f["line"]], float(f["at"]), reach):
			_place(f, lines, reach)
		if int(f["line"]) < 0:
			continue
		var e: Array = lines[f["line"]]
		var vert: bool = e[0] == e[2]
		f["at"] = float(f["at"]) + float(f["dir"]) * float(f["v"]) * float(S[4]) * U.UNITS_PER_M * dt
		var off := float(f["off"]) + 26.0 * sin(float(f["at"]) * 0.011 + float(f["phase"]))
		var x: float = e[0] + off if vert else float(f["at"])
		var y: float = float(f["at"]) if vert else e[1] + off
		var way := Vector2(0.0, float(f["dir"])) if vert else Vector2(float(f["dir"]), 0.0)
		way = (way + Vector2(1.0 if vert else 0.0, 0.0 if vert else 1.0) * cos(float(f["at"]) * 0.011 + float(f["phase"])) * 0.28 * float(f["dir"])).normalized()
		var s := float(S[2]) * float(f["size"])
		var b := Basis(Vector3(-way.y, 0, way.x), Vector3.UP, Vector3(-way.x, 0, -way.y)) * Basis.from_scale(Vector3(s * 0.62, 1.0, s))
		mm.set_instance_transform(n, Transform3D(b, U.to3(x, y) + Vector3(0.0, _level(clampi(int(y / MapGen.Z), 0, 2)) + 0.04, 0.0)))
		mm.set_instance_color(n, S[3])
		mm.set_instance_custom_data(n, Color(f["phase"], 5.0 * float(f["v"]), float(S[1]), 0.85))
		n += 1
	mm.visible_instance_count = n

func _near(e: Array, at: float, reach: float) -> bool:
	var vert: bool = e[0] == e[2]
	var h := sim.hero.y if vert else sim.hero.x
	var lo: float = e[1] if vert else e[0]
	var hi: float = e[3] if vert else e[2]
	return at > lo and at < hi and absf(at - h) < reach * 1.05

## A swimmer finds a new place: on a line she can see, at the far end of what she sees, coming her way.
func _place(f: Dictionary, lines: Array, reach: float) -> void:
	f["line"] = -1
	var open: Array[int] = []
	for i in lines.size():
		var e: Array = lines[i]
		var vert: bool = e[0] == e[2]
		var side := absf(e[0] - sim.hero.x) if vert else absf(e[1] - sim.hero.y)
		if side < reach and _near(e, sim.hero.y if vert else sim.hero.x, reach):
			open.append(i)
	if open.is_empty():
		return
	var i: int = open[rng.randi() % open.size()]
	var e: Array = lines[i]
	f["line"] = i
	f["dir"] = 1.0 if rng.randf() < 0.5 else -1.0
	f["v"] = rng.randf_range(0.7, 1.4)
	f["off"] = rng.randf_range(-34.0, 34.0)
	f["at"] = (sim.hero.y if e[0] == e[2] else sim.hero.x) - float(f["dir"]) * reach * rng.randf_range(0.1, 1.0)
