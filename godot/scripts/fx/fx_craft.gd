class_name FxCraft
extends Node3D
## The matter of an impact after the example of Path of Exile (user 25.12.2026; docs/Design/Faehigkeiten, VFX & Audio.md
## "Vorbild Path of Exile"): what a spell throws, breaks and leaves behind.
##  - shard: splinters that shoot out of the ground, stand and break (ice, thorns)
##  - streak: burning pieces that fly a curve, drag a tail and smoke, skid and cool on the ground
##  - strand: lightning with branches that grow out of its own corners
##  - slab: plates of the very ground that are thrown up and sink back
##  - jet: fire that streams in a direction (this picture only, ask again in the next one)
## Every kind is one draw call however many pieces it shows. The pieces live by the clock of the shaders: the game
## writes each of them once. What is shown when decide fx_abilities.gd and fx_bodies.gd.

const PATHS := 64                 # broken paths of the lightning
const POINTS := 32                # corners of each

## A ring of instances: a new piece takes the place of the oldest.
class Pool:
	var node := MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	var mat: ShaderMaterial
	var cap := 0
	var next := 0
	var until := -1.0             # when the last of them is over

	func _init(home: Node3D, name: String, count: int, mesh: Mesh, material: ShaderMaterial, air: bool, lit: bool = false) -> void:
		cap = count
		mat = material
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = count
		for i in count:
			mm.set_instance_custom_data(i, Color(-100.0, 0.0, 0.0, 0.0))
		node.name = name
		node.multimesh = mm
		node.material_override = material
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if lit else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 80, 400))
		node.set_meta("air", air)                      # for the measurement of the rules (Fx.probe)
		node.visible = false
		home.add_child(node)

	func put(xf: Transform3D, col: Color, own: Color) -> void:
		mm.set_instance_transform(next, xf)
		mm.set_instance_color(next, col)
		mm.set_instance_custom_data(next, own)
		next = (next + 1) % cap
		until = maxf(until, own.r + own.g)

	func tick(now: float) -> void:
		node.visible = now < until
		if node.visible:
			mat.set_shader_parameter("now", now)
			if mat.next_pass != null:
				(mat.next_pass as ShaderMaterial).set_shader_parameter("now", now)

var kit: FxKit
var shards: Pool
var streaks: Pool
var fumes: Pool
var strands: Pool
var slabs: Pool
var jets: MultiMesh
var _jet_rows: Array = []
var _path: Array[PackedVector2Array] = []
var _rng := RandomNumberGenerator.new()      # the picture's own chance, never that of the run

func setup(k: FxKit, world: String) -> void:
	kit = k
	_rng.seed = 20261225
	var noise: Texture2D = k.tex["noise"]
	shards = Pool.new(self, "shards", 800, _splinter(), _material("fx_shard", {"noise_tex": noise}), false)
	var strip := _strip(12)
	fumes = Pool.new(self, "fumes", 120, strip, _material("fx_streak", {"noise_tex": noise, "smoke": true}), true)
	streaks = Pool.new(self, "streaks", 420, strip, _material("fx_streak", {"noise_tex": noise}), true)
	strands = Pool.new(self, "strands", 360, _strip(POINTS - 1), _material("fx_fork", {"paths": _lay_paths()}), true)
	var home := "res://assets/world/%s/ground/" % (world if FxMatter.GROUND.has(world) else "schrein")
	var g: Color = FxMatter.GROUND.get(world, Color(0.6, 0.55, 0.45))
	g = g.srgb_to_linear()
	var rock := home + "cliff.png"            # the two worlds of the desert have no cliff: their second ground is the stone below
	if not ResourceLoader.exists(rock):
		rock = home + "g1.png"
	var glass := world == "glaswueste"        # its first ground is a map of numbers, its sand the second; black glass lies below
	slabs = Pool.new(self, "slabs", 110, _plate(), _material("fx_slab", {"noise_tex": noise, "top_tex": load(home + ("g1.png" if glass else "g0.png")),
		"rock_tex": load(rock), "below": Vector3(0.20, 0.17, 0.36) if glass else Vector3.ONE, "dust": Vector3(g.r, g.g, g.b)}), false, true)
	slabs.mat.next_pass = _material("fx_hole", {"noise_tex": noise, "dust": Vector3(g.r, g.g, g.b)})
	jets = MultiMesh.new()
	jets.transform_format = MultiMesh.TRANSFORM_3D
	jets.use_colors = true
	jets.use_custom_data = true
	jets.mesh = _strip(1)
	jets.instance_count = 60
	jets.visible_instance_count = 0
	var jn := MultiMeshInstance3D.new()
	jn.name = "jets"
	jn.multimesh = jets
	jn.material_override = _material("fx_jet", {"tex": load("res://assets/fx/matter/flame.png"), "golden": 1.0})
	jn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	jn.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 80, 400))
	jn.set_meta("air", true)
	add_child(jn)

func _material(shader: String, params: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/%s.gdshader" % shader)
	if shader != "fx_slab" and shader != "fx_hole":
		m.set_shader_parameter("behind_hero", true)
	for p in params:
		m.set_shader_parameter(p, params[p])
	return m

func update(_dt: float) -> void:
	for p: Pool in [shards, fumes, streaks, strands, slabs]:
		p.tick(kit.time)
	var n := mini(_jet_rows.size(), jets.instance_count)
	for i in n:
		var r: Array = _jet_rows[i]
		jets.set_instance_transform(i, r[0])
		jets.set_instance_color(i, r[1])
		jets.set_instance_custom_data(i, r[2])
	jets.visible_instance_count = n
	_jet_rows.clear()

## The light of the world on what does not shine by itself (FxMatter.lit_by).
func lit_by(air: Vector3) -> void:
	shards.mat.set_shader_parameter("air", air)
	fumes.mat.set_shader_parameter("air", air)

## How many pieces of n an effect may show now: effect quality, and less when much happens at once.
func some(n: int, share: float = 1.0) -> int:
	return maxi(1, roundi(n * share * Settings.particles()))

func between(a: float, b: float) -> float:
	return _rng.randf_range(a, b)

# ---------------------------------------------------------------- the pieces

## A splinter that shoots out of the ground at `foot` along `way` (its length in metres is that of `way`).
## col: tone of the element as a painter picks it; shine 1 ice, 0 dull rock.
func shard(foot: Vector3, way: Vector3, wide: float, col: Color, life: float, delay: float = 0.0, shine: float = 1.0, crumble: float = 0.4) -> void:
	_trace("shard")
	var x := way.normalized()
	var z := x.cross(Vector3.UP)
	z = Vector3(0, 0, 1) if z.length() < 0.05 else z.normalized()
	var b := Basis(x, z.cross(x), z).rotated(x, _rng.randf() * TAU)
	var c := col.srgb_to_linear()
	shards.put(Transform3D(Basis(b.x * way.length(), b.y * wide, b.z * wide * between(0.7, 1.0)), foot), Color(c.r, c.g, c.b, shine),
		Color(kit.time + delay, life, _rng.randf(), crumble))

## A burning piece. v: metres a second, floor_y: height of the ground, wide: metres, tail: seconds of its way it drags.
func streak(p: Vector3, v: Vector3, floor_y: float, wide: float, tail: float, life: float, col: Color, white: float = 1.0, gravity: float = -14.0,
		drag: float = 1.6, delay: float = 0.0, strength: float = 1.0) -> void:
	_trace("grain_streak")
	var c := col.srgb_to_linear()
	streaks.put(Transform3D(Basis(v, Vector3(gravity, drag, floor_y), Vector3(wide, tail, 0.0)), p), Color(c.r, c.g, c.b, strength),
		Color(kit.time + delay, life, _rng.randf(), white))

## The smoke along the way of such a piece (the same numbers as its streak).
func fume(p: Vector3, v: Vector3, floor_y: float, wide: float, life: float, col: Color, gravity: float = -14.0, drag: float = 1.6, delay: float = 0.0) -> void:
	fumes.put(Transform3D(Basis(v, Vector3(gravity, drag, floor_y), Vector3(wide, 0.0, 0.0)), p), col, Color(kit.time + delay, life, _rng.randf(), 0.0))

## A strand of lightning from a to b; returns the row of its path, so branches can grow out of it (`corner`).
func strand(a: Vector3, b: Vector3, wide: float, jag: float, col: Color, life: float, delay: float = 0.0, hot: float = 1.0, thin: float = 0.0,
		strength: float = 1.0, run: float = 0.0) -> int:
	_trace("bolt")
	var row := _rng.randi() % PATHS
	var d := b - a
	if d.length() < 0.02:
		return row
	strands.put(Transform3D(Basis(d, Vector3(wide, jag, row), Vector3(thin, hot, 0.0)), a), Color(col.r, col.g, col.b, strength),
		Color(kit.time + delay, life, _rng.randf(), run))
	return row

## Where corner i of a strand lies (the shader reckons the same way).
func corner(a: Vector3, b: Vector3, jag: float, row: int, i: int) -> Vector3:
	var d := b - a
	var n1 := d.cross(Vector3.RIGHT if absf(d.y) > 0.9 * d.length() else Vector3.UP).normalized()
	var n2 := n1.cross(d).normalized()
	var o := _path[row][clampi(i, 0, POINTS - 1)]
	return a + d * (float(i) / (POINTS - 1)) + (n1 * o.x + n2 * o.y) * jag

## A stroke with its branches: one bright strand, `more` pale ones beside it, `forks` that leave it and die in the air.
func stroke(a: Vector3, b: Vector3, wide: float, col: Color, life: float, delay: float, more: int, forks: int, hot: float = 1.0) -> void:
	var length := a.distance_to(b)
	wide *= clampf(length / 2.6, 0.34, 1.0)      # a short leap is a thin one, else its corners run together to a tube
	var jag := clampf(length * 0.16, 0.10, 0.85)
	var row := strand(a, b, wide, jag, col, life, delay, hot)
	for i in more:
		strand(a, b, wide * between(0.35, 0.55), jag * between(1.2, 1.9), col, life * between(0.6, 1.0), delay + between(0.0, 0.03), hot * 0.3, 0.0, 0.7)
	var way := (b - a).normalized()
	for i in forks:
		var c := _rng.randi_range(4, 26)
		var from := corner(a, b, jag, row, c)
		var side := Vector3(between(-1.0, 1.0), between(-0.7, 0.8), between(-1.0, 1.0))
		var to := from + (way * between(0.2, 0.9) + side).normalized() * clampf(length * between(0.16, 0.34), 0.3, 1.5)
		var fr := strand(from, to, wide * 0.5, from.distance_to(to) * 0.2, col, life * between(0.55, 0.95), delay + 0.008, hot * 0.45, 0.85, 0.85)
		if i % 2 == 0:                    # and a twig on the branch
			var tip := corner(from, to, from.distance_to(to) * 0.2, fr, 18)
			strand(tip, tip + (to - from).rotated(Vector3.UP, between(-1.1, 1.1)) * 0.5, wide * 0.3, 0.1, col, life * 0.6, delay + 0.012, 0.2, 0.9, 0.7)

## Sparks that crawl over a body that was struck. h: its height, r: half its width (metres).
func crawl(foot: Vector3, r: float, h: float, col: Color, delay: float, strength: float = 1.0) -> void:
	var a := _rng.randf() * TAU
	var b := a + between(0.8, 2.4) * (1.0 if _rng.randf() < 0.5 else -1.0)
	var p := foot + Vector3(cos(a) * r, between(0.1, 0.95) * h, sin(a) * r * 0.7)
	var q := foot + Vector3(cos(b) * r, between(0.1, 0.95) * h, sin(b) * r * 0.7)
	strand(p, q, 0.10, 0.16, col, between(0.06, 0.12), delay, 0.5, 0.3, strength)

## Lightning that runs away over the ground.
func earth_bolt(foot: Vector3, dir: float, length: float, col: Color, delay: float, life: float = 0.16) -> void:
	var to := foot + Vector3(cos(dir), 0.0, sin(dir)) * length
	var row := strand(foot, to, 0.12, length * 0.16, col, life, delay, 0.5, 0.8, 0.9, 0.05)
	var c := corner(foot, to, length * 0.16, row, 14)
	strand(c, c + Vector3(cos(dir + 0.8), 0.0, sin(dir + 0.8)) * length * 0.4, 0.08, length * 0.08, col, life * 0.8, delay + 0.02, 0.2, 0.9, 0.8, 0.04)

## A plate of the ground at p, `size` metres across: it tilts away from `dir` (radians, the way the blow runs).
func slab(p: Vector3, dir: float, size: float, tilt: float, lift: float, life: float, delay: float = 0.0) -> void:
	_trace("rock_slab")
	var b := Basis(Vector3.UP, dir) * Basis.from_scale(Vector3(size, size * between(0.75, 1.1), size * between(0.75, 1.35)))
	slabs.put(Transform3D(b, p), Color.WHITE, Color(kit.time + delay, life, tilt, lift / maxf(0.1, size)))

## Fire that streams from its head at p along `way` (metres), this picture.
func jet(p: Vector3, way: Vector3, wide: float, col: Color, own: float, strength: float = 1.0, turns: float = 1.1) -> void:
	var c := col.srgb_to_linear()
	_jet_rows.append([Transform3D(Basis(way, Vector3(0, wide, 0), Vector3(0, 0, 1)), p), Color(c.r, c.g, c.b, strength), Color(fmod(own * 0.61803399, 1.0), turns, 0, 0)])

func _trace(what: String) -> void:
	if kit.tracing:
		kit.trace["burst:" + what] = kit.trace.get("burst:" + what, 0) + 1

# ---------------------------------------------------------------- the meshes

## A strip of `seg` pieces: x 0..1 along it, z -0.5..0.5 across.
func _strip(seg: int) -> ArrayMesh:
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	for i in seg + 1:
		var u := float(i) / seg
		for s in 2:
			verts.append(Vector3(u, 0.0, s - 0.5))
			uvs.append(Vector2(u, s))
	for i in seg:
		var b := i * 2
		idx.append_array([b, b + 1, b + 2, b + 2, b + 1, b + 3])
	return _mesh(verts, uvs, idx)

func _mesh(verts: PackedVector3Array, uvs: PackedVector2Array, idx: PackedInt32Array, normals := PackedVector3Array(), cols := PackedColorArray()) -> ArrayMesh:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_INDEX] = idx
	if normals.size() > 0:
		arr[Mesh.ARRAY_NORMAL] = normals
	if cols.size() > 0:
		arr[Mesh.ARRAY_COLOR] = cols
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m

## A splinter along +X, one long: a cut column of five sides, broad above its foot, drawn out to a tip.
func _splinter() -> ArrayMesh:
	var rings := [[0.0, 0.62], [0.16, 1.0], [0.56, 0.78], [1.0, 0.0]]
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	for r in rings:
		for i in 5:
			var a := i * TAU / 5.0 + float(r[0]) * 0.35
			var w: float = float(r[1]) * (0.5 + 0.08 * ((i * 2) % 3))
			verts.append(Vector3(r[0], cos(a) * w, sin(a) * w))
			uvs.append(Vector2(r[0], i / 5.0))
	for k in 3:
		for i in 5:
			var a := k * 5 + i
			var b := k * 5 + (i + 1) % 5
			idx.append_array([a, b, a + 5, a + 5, b, b + 5])
	return _mesh(verts, uvs, idx)

## A plate of ground, one across: an uneven slab of six corners with broken sides, and flat below it the hole.
func _plate() -> ArrayMesh:
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	var nor := PackedVector3Array()
	var cols := PackedColorArray()
	var rim: Array[Vector2] = []
	for i in 6:
		var a: float = i * TAU / 6.0 + float([0.10, -0.16, 0.2, -0.08, 0.15, -0.2][i])
		rim.append(Vector2(cos(a), sin(a)) * float([0.50, 0.44, 0.52, 0.47, 0.42, 0.53][i]))
	var add := func(p: Vector3, n: Vector3, uv: Vector2, c: Color) -> int:
		verts.append(p)
		nor.append(n)
		uvs.append(uv)
		cols.append(c)
		return verts.size() - 1
	var mid: int = add.call(Vector3(0, 0.02, 0), Vector3.UP, Vector2(0.5, 0.5), Color(0, 0, 0))
	for i in 6:
		var p := rim[i]
		var q := rim[(i + 1) % 6]
		# its face, a little lower and broken towards the edge
		var a: int = add.call(Vector3(p.x * 0.86, 0.0, p.y * 0.86), Vector3.UP, Vector2(0.5, 0.5), Color(0, 0, 0))
		var b: int = add.call(Vector3(q.x * 0.86, 0.0, q.y * 0.86), Vector3.UP, Vector2(0.5, 0.5), Color(0, 0, 0))
		idx.append_array([mid, a, b])
		var out := Vector3(p.x + q.x, 0.0, p.y + q.y).normalized()
		var slope := (out + Vector3.UP * 0.8).normalized()
		var c1: int = add.call(Vector3(p.x * 0.86, 0.0, p.y * 0.86), slope, Vector2(0.5, 0.5), Color(0, 0.3, 0))
		var c2: int = add.call(Vector3(q.x * 0.86, 0.0, q.y * 0.86), slope, Vector2(0.5, 0.5), Color(0, 0.3, 0))
		var d1: int = add.call(Vector3(p.x, -0.07, p.y), slope, Vector2(0.5, 0.5), Color(0, 0.8, 0))
		var d2: int = add.call(Vector3(q.x, -0.07, q.y), slope, Vector2(0.5, 0.5), Color(0, 0.8, 0))
		idx.append_array([c1, d1, c2, c2, d1, d2])
		var e1: int = add.call(Vector3(p.x, -0.07, p.y), out, Vector2(0.5, 0.5), Color(0, 1, 0))
		var e2: int = add.call(Vector3(q.x, -0.07, q.y), out, Vector2(0.5, 0.5), Color(0, 1, 0))
		var f1: int = add.call(Vector3(p.x * 0.72, -0.30, p.y * 0.72), out, Vector2(0.5, 0.5), Color(0, 1, 0))
		var f2: int = add.call(Vector3(q.x * 0.72, -0.30, q.y * 0.72), out, Vector2(0.5, 0.5), Color(0, 1, 0))
		idx.append_array([e1, f1, e2, e2, f1, f2])
	var h: Array[int] = []
	for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		h.append(add.call(Vector3(c.x * 0.62, 0.025, c.y * 0.62), Vector3.UP, c * 0.5 + Vector2(0.5, 0.5), Color(1, 0, 0)))
	idx.append_array([h[0], h[1], h[2], h[0], h[2], h[3]])
	return _mesh(verts, uvs, idx, nor, cols)

## 64 broken paths of 32 corners: each half is broken again, half as far.
func _lay_paths() -> ImageTexture:
	var img := Image.create(POINTS, PATHS, false, Image.FORMAT_RGF)
	for row in PATHS:
		var p := PackedVector2Array()
		p.resize(POINTS)
		p = _break(p, 0, POINTS - 1, 1.0)
		_path.append(p)
		for i in POINTS:
			img.set_pixel(i, row, Color(p[i].x, p[i].y, 0.0))
	return ImageTexture.create_from_image(img)

func _break(p: PackedVector2Array, a: int, b: int, far: float) -> PackedVector2Array:
	var todo: Array = [[a, b, far]]
	while not todo.is_empty():
		var s: Array = todo.pop_back()
		var lo: int = s[0]
		var hi: int = s[1]
		if hi - lo < 2:
			continue
		var m := (lo + hi) / 2
		p[m] = (p[lo] + p[hi]) * 0.5 + Vector2(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-1.0, 1.0)) * float(s[2]) * 0.55
		todo.append([lo, m, float(s[2]) * 0.56])
		todo.append([m, hi, float(s[2]) * 0.56])
	return p
