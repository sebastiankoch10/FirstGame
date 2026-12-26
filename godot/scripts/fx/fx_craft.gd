class_name FxCraft
extends Node3D
## The matter of an impact after the example of Path of Exile (user 25.12.2026; docs/Design/Faehigkeiten, VFX & Audio.md
## "Vorbild Path of Exile"): what a spell throws, breaks and leaves behind.
##  - shard: splinters that shoot out of the ground, stand and break (ice, thorns)
##  - streak: burning pieces that fly a curve, drag a tail and smoke, skid and cool on the ground
##  - strand: lightning with branches that grow out of its own corners
##  - slab: plates of the very ground that are thrown up and sink back
##  - jet: fire that streams in a direction (this picture only, ask again in the next one)
##  - swirl: air, dust or shadow that whirls round a middle, flat or as a funnel, or cut open as a sweep
##  - shaft: rays of light, from the sky or over the ground like those of a star
##  - wisp: a soft thread of shadow or light that sways
##  - boulder: a rock of the world's own stone, lit by the world
## Every kind is one draw call however many pieces it shows. The pieces live by the clock of the shaders: the game
## writes each of them once. What is shown when decide fx_abilities.gd and fx_bodies.gd.

const PATHS := 64                 # broken paths of the lightning
const POINTS := 32                # corners of each
const WISPS := 32                 # rows after the broken paths: threads that sway
const SWIRLS := 70
const HELD := 420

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
var shafts: Pool
var jets: MultiMesh
var swirls: MultiMesh
var held: MultiMesh               # splinters that belong to a thing (this picture only)
var _jet_rows: Array = []
var _swirl_rows: Array = []
var _held_rows: Array = []
var _keeping := false              # keep() collects: splinters whose time has not come count too
var _sweeps: Array = []            # swirls that live by themselves: {t, dur, at, r0, r1, ...}
var _streams: Array = []
var _swirl_mat: ShaderMaterial
var _boulder_mesh: ArrayMesh
var _boulder_mat: StandardMaterial3D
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
	shafts = Pool.new(self, "shafts", 160, _strip(6), _material("fx_shaft", {"noise_tex": noise}), true)
	_swirl_mat = _material("fx_swirl", {"noise_tex": noise})
	held = _picture_rows("held", HELD, shards.mm.mesh, shards.mat, false)
	swirls = _picture_rows("swirls", SWIRLS, _sheet(48, 5), _swirl_mat, true)
	_boulder_mat = StandardMaterial3D.new()
	_boulder_mat.albedo_texture = load(rock)
	_boulder_mat.albedo_color = Color(0.74, 0.69, 0.80) if glass else Color(1.34, 1.02, 0.94)     # a shade paler and warmer than the ground it rolls on
	_boulder_mat.uv1_triplanar = true
	_boulder_mat.uv1_scale = Vector3(0.55, 0.55, 0.55)
	_boulder_mat.roughness = 0.95
	_boulder_mat.emission_enabled = true           # readable in the shadow of the night too
	_boulder_mat.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	_boulder_mat.emission_texture = _boulder_mat.albedo_texture
	_boulder_mat.emission = Color(0.54, 0.40, 0.35)
	_boulder_mat.rim_enabled = true
	_boulder_mat.rim = 0.5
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

func update(dt: float) -> void:
	for p: Pool in [shards, fumes, streaks, strands, slabs, shafts]:
		p.tick(kit.time)
	_run_streams(dt)
	var n := mini(_jet_rows.size(), jets.instance_count)
	for i in n:
		var r: Array = _jet_rows[i]
		jets.set_instance_transform(i, r[0])
		jets.set_instance_color(i, r[1])
		jets.set_instance_custom_data(i, r[2])
	jets.visible_instance_count = n
	_jet_rows.clear()
	_run_sweeps(dt)
	_swirl_mat.set_shader_parameter("now", kit.time)
	n = mini(_swirl_rows.size(), SWIRLS)
	for i in n:
		var r: Array = _swirl_rows[i]
		swirls.set_instance_transform(i, r[0])
		swirls.set_instance_color(i, r[1])
		swirls.set_instance_custom_data(i, r[2])
	swirls.visible_instance_count = n
	_swirl_rows.clear()
	shards.mat.set_shader_parameter("now", kit.time)
	n = mini(_held_rows.size(), HELD)
	for i in n:
		var r: Array = _held_rows[i]
		held.set_instance_transform(i, r[0])
		held.set_instance_color(i, r[1])
		held.set_instance_custom_data(i, r[2])
	held.visible_instance_count = n
	_held_rows.clear()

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

## A splinter that a thing holds (this picture): age since it broke out, left: seconds until it is gone.
func hold(foot: Vector3, way: Vector3, wide: float, col: Color, own: float, age: float = 1.0, left: float = 10.0, shine: float = 1.0, crumble: float = 0.3) -> void:
	var long := way.length()
	if long < 0.02 or (age < 0.0 and not _keeping) or left <= 0.0:
		return
	var x := way / long
	var z := x.cross(Vector3.UP)
	z = Vector3(0, 0, 1) if z.length() < 0.05 else z.normalized()
	var chance := fmod(absf(own) * 0.61803399, 1.0)
	var b := Basis(x, z.cross(x), z).rotated(x, chance * TAU)
	var c := col.srgb_to_linear()
	_held_rows.append([Transform3D(Basis(b.x * long, b.y * wide, b.z * wide * (0.7 + 0.3 * chance)), foot), Color(c.r, c.g, c.b, shine), Color(kit.time - age, age + left, chance, crumble)])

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

## A jet that lives by itself: it shoots out along `way`, tears off at its root and is gone.
func stream(p: Vector3, way: Vector3, wide: float, col: Color, life: float, strength: float = 1.0, turns: float = 1.1, delay: float = 0.0) -> void:
	if _streams.size() > 60:
		_streams.pop_front()
	_streams.append({"t": -delay, "dur": life, "p": p, "way": way, "wide": wide, "col": col, "k": strength, "turns": turns, "own": _rng.randf() * 9.0})

func _run_streams(dt: float) -> void:
	var i := _streams.size() - 1
	while i >= 0:
		var w: Dictionary = _streams[i]
		w["t"] += dt
		var u := float(w["t"]) / float(w["dur"])
		if u >= 1.0:
			_streams.remove_at(i)
		elif u >= 0.0:
			var head := 1.0 - pow(1.0 - minf(1.0, u * 2.2), 2.0)
			var root := smoothstep(0.45, 1.0, u) * 0.7
			jet((w["p"] as Vector3) + (w["way"] as Vector3) * root, (w["way"] as Vector3) * maxf(0.06, head - root), w["wide"], w["col"], w["own"], float(w["k"]) * (1.0 - smoothstep(0.55, 1.0, u)), w["turns"])
		i -= 1

## Air, dust or shadow that whirls round `at` (this picture). r: outer radius, inner: 0..0.95 of it, high: metres it climbs
## to its outer rim, turns: a second (negative: the other way round), arc: share of the circle, from: where it begins (radians),
## cover: 0 it only shines .. 1 it hides what is behind it.
func swirl(at: Vector3, r: float, inner: float, high: float, turns: float, col: Color, strength: float, own: float, cover: float = 0.5, arc: float = 1.0, from: float = 0.0,
		tilt: Basis = Basis.IDENTITY) -> void:
	if r < 0.05 or strength < 0.01:
		return
	var c := col.srgb_to_linear()
	var b := tilt * Basis(Vector3.UP, from) * Basis.from_scale(Vector3(r, maxf(0.001, high), r))
	_swirl_rows.append([Transform3D(b, at), Color(c.r, c.g, c.b, strength), Color(fmod(absf(own) * 0.61803399, 1.0), inner, arc, floorf((clampf(turns, -9.0, 9.0) + 10.0) * 10.0) + clampf(cover, 0.0, 1.0) * 0.9)])

## A swirl that lives by itself: it runs from r0 to r1 and thins out. o: inner, high, turns, cover, arc, from, sweep (radians its
## head runs on), tilt, delay, v (metres a second), stop (seconds until it stands).
func sweep(at: Vector3, r0: float, r1: float, life: float, col: Color, strength: float, o: Dictionary = {}) -> void:
	_trace("sweep")
	if _sweeps.size() > 40:
		_sweeps.pop_front()
	_sweeps.append({"t": -float(o.get("delay", 0.0)), "dur": life, "at": at, "r0": r0, "r1": r1, "col": col, "k": strength, "own": _rng.randf() * 9.0, "o": o})

func _run_sweeps(dt: float) -> void:
	var i := _sweeps.size() - 1
	while i >= 0:
		var w: Dictionary = _sweeps[i]
		w["t"] += dt
		var u := float(w["t"]) / float(w["dur"])
		if u >= 1.0:
			_sweeps.remove_at(i)
		elif u >= 0.0:
			var o: Dictionary = w["o"]
			var run := 1.0 - pow(1.0 - u, 2.2)
			var moved: Vector3 = (o.get("v", Vector3.ZERO) as Vector3) * minf(float(w["t"]), float(o.get("stop", 9.0)))
			swirl((w["at"] as Vector3) + moved, lerpf(w["r0"], w["r1"], run), o.get("inner", 0.3), o.get("high", 0.0), o.get("turns", 1.5), w["col"], float(w["k"]) * minf(1.0, u * 12.0) * pow(1.0 - u, 0.8), w["own"],
				o.get("cover", 0.5), o.get("arc", 1.0), float(o.get("from", 0.0)) + float(o.get("sweep", 0.0)) * run, o.get("tilt", Basis.IDENTITY))
		i -= 1

## Rays of light from the foot `p` along `way` (metres). far: how many times as wide its far end is, stay: how bright that end
## stays, fall: seconds until it has come down to its foot.
func shaft(p: Vector3, way: Vector3, wide: float, col: Color, life: float, delay: float = 0.0, far: float = 1.0, stay: float = 0.0, strength: float = 1.0, fall: float = 0.0) -> void:
	_trace("shaft")
	shafts.put(Transform3D(Basis(way, Vector3(wide, far, stay), Vector3(0, 0, 0)), p), Color(col.r, col.g, col.b, strength), Color(kit.time + delay, life, _rng.randf(), fall))

## A thread from a to b that sways by `sway` metres and fades in and out.
func wisp(a: Vector3, b: Vector3, wide: float, sway: float, col: Color, life: float, delay: float = 0.0, strength: float = 1.0, thin: float = 0.4) -> void:
	_trace("wisp")
	strands.put(Transform3D(Basis(b - a, Vector3(wide, sway, PATHS + _rng.randi() % WISPS), Vector3(thin, 0.0, 0.0)), a), Color(col.r, col.g, col.b, strength),
		Color(kit.time + delay, life, _rng.randf(), 0.0))

## Many splinters that stand on one place: `build` holds them once, as a mesh of their own; from then on the shader lets
## each of them grow at its own time (an age below 0 is still to come) and the thing only says how high they stand
## (size 0..1). The mesh goes with the thing (st, released by FxBodies). A thing with several of them gives each a key
## and a mark, what it was built for: another mark, another mesh.
func keep(st: Dictionary, foot: Vector3, size: float, build: Callable, key: String = "kept", mark: Variant = 0) -> void:
	var own: Dictionary = st["own"]
	if own.has(key) and st.get("for " + key, 0) != mark:
		(own[key] as Node).queue_free()
		own.erase(key)
	st["for " + key] = mark
	if not own.has(key):
		var from := _held_rows.size()
		_keeping = true
		build.call()
		_keeping = false
		var rows := _held_rows.slice(from)
		_held_rows.resize(from)
		own[key] = _stand(rows, foot)
	var node: MultiMeshInstance3D = own[key]
	node.visible = size > 0.02
	node.transform = Transform3D(Basis.from_scale(Vector3(1.0, maxf(size, 0.02), 1.0)), foot)

func _stand(rows: Array, foot: Vector3) -> MultiMeshInstance3D:
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.use_colors = true
	m.use_custom_data = true
	m.mesh = held.mesh
	m.instance_count = rows.size()
	for i in rows.size():
		var at: Transform3D = rows[i][0]
		var c: Color = rows[i][2]
		m.set_instance_transform(i, Transform3D(at.basis, at.origin - foot))
		m.set_instance_color(i, rows[i][1])
		m.set_instance_custom_data(i, Color(c.r, 100000.0, c.b, c.a))      # they stand until the thing is gone
	var node := MultiMeshInstance3D.new()
	node.name = "kept"
	node.multimesh = m
	node.material_override = shards.mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.extra_cull_margin = 2.0
	add_child(node)
	return node

## A rock of the world's stone, about one metre across; whoever asks owns the node.
func new_boulder() -> MeshInstance3D:
	if _boulder_mesh == null:
		_boulder_mesh = _lay_boulder()
	var n := MeshInstance3D.new()
	n.mesh = _boulder_mesh
	n.material_override = _boulder_mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	kit.add_child(n)
	return n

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

## What is drawn anew in every picture: a store of `count` pieces in one draw call.
func _picture_rows(name_: String, count: int, mesh: Mesh, mat: ShaderMaterial, air: bool) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = count
	mm.visible_instance_count = 0
	var n := MultiMeshInstance3D.new()
	n.name = name_
	n.multimesh = mm
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 80, 400))
	n.set_meta("air", air)
	add_child(n)
	return mm

## A sheet of `seg` by `rows` pieces; its shader lays it round a middle.
func _sheet(seg: int, rows: int) -> ArrayMesh:
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var idx := PackedInt32Array()
	for j in rows + 1:
		for i in seg + 1:
			verts.append(Vector3(float(i) / seg, 0.0, float(j) / rows))
			uvs.append(Vector2(float(i) / seg, float(j) / rows))
	for j in rows:
		for i in seg:
			var a := j * (seg + 1) + i
			idx.append_array([a, a + 1, a + seg + 1, a + seg + 1, a + 1, a + seg + 2])
	return _mesh(verts, uvs, idx)

## A lump of broken rock: a ball cut by many planes, with flat faces.
func _lay_boulder() -> ArrayMesh:
	var chance := RandomNumberGenerator.new()
	chance.seed = 77
	var cuts: Array[Plane] = []
	for i in 16:
		var y := 1.0 - 2.0 * (i + 0.5) / 16.0
		var a := i * 2.39996
		var n := (Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y)) + Vector3(chance.randf_range(-0.3, 0.3), chance.randf_range(-0.3, 0.3), chance.randf_range(-0.3, 0.3))).normalized()
		cuts.append(Plane(n, chance.randf_range(0.40, 0.50)))
	var ball := SphereMesh.new()
	ball.radius = 0.6
	ball.height = 1.2
	ball.radial_segments = 20
	ball.rings = 11
	var arr := ball.get_mesh_arrays()
	var pts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	for i in pts.size():
		var far := 0.6
		var d := pts[i].normalized()
		for c in cuts:
			var k := c.normal.dot(d)
			if k > 0.05:
				far = minf(far, c.d / k)
		pts[i] = d * far
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for i in idx:
		st.add_vertex(pts[i])
	st.generate_normals()
	return st.commit()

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
