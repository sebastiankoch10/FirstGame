class_name FxShapes
extends RefCounted
## The bodies of the abilities (K83, user 22.12.2026: no lines, no burnt-out balls; one sees by the shape what it is).
## Every body is built here from faces, one unit long and looking along +X (the game direction 0), painted in the
## tones of its element (fx_body.gdshader). Nodes come back to their pool, so a fight creates none.

var fx: Node3D
var _mesh := {}
var _mat: ShaderMaterial
var _own := false                  # the shapes of her own abilities (setup)
var _free := {}                    # name -> [nodes]
var _bits: Array = []              # {n, name, t, dur, p, v, g, yaw, basis, size, spin, axis, grow, out, floor, delay}
var _puff: Array = []              # materials of the cloud puffs and flames by colour

const BITS_MAX := 420

## own: the shapes of her abilities give way to the heroine (hero_front); what bosses wear and pickups do not.
func setup(parent: Node3D, own: bool = false, room: float = 1.0) -> void:
	fx = parent
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://shaders/fx_body.gdshader")
	_own = own
	_mat.set_shader_parameter("behind_hero", own)
	_mat.set_shader_parameter("hero_room", room)

# ---------------------------------------------------------------- painting and nodes

const COALS := [Color(0.035, 0.02, 0.018), Color(0.13, 0.055, 0.03), Color(1.0, 0.42, 0.08)]

static func tones(S: Dictionary) -> Array:
	var deep: Color = S["deep"]
	var body: Color = S["body"]
	var lite: Color = S["light"]
	return [deep, body, lite.lerp(body, 0.2)]

## Paints a body (and all its parts) in the tones of an element, or in three tones of its own.
static func paint(n: Node3D, three: Array) -> void:
	if n is MeshInstance3D and n.get_meta("own", false) == false:
		var m := n as MeshInstance3D
		m.set_instance_shader_parameter("deep", three[0])
		m.set_instance_shader_parameter("body", three[1])
		m.set_instance_shader_parameter("lite", three[2])
		m.set_instance_shader_parameter("gone", 0.0)
	for c in n.get_children():
		if c is Node3D:
			paint(c, three)

static func crumble(n: Node3D, k: float) -> void:
	if n is MeshInstance3D and n.get_meta("own", false) == false:
		(n as MeshInstance3D).set_instance_shader_parameter("gone", k)
	for c in n.get_children():
		if c is Node3D:
			crumble(c, k)

func part(name: String) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh(name)
	m.material_override = _mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.extra_cull_margin = 2.0
	return m

## A body by name, painted and placed under the effects; give it back with `drop`.
func take(name: String, three: Array) -> Node3D:
	var list: Array = _free.get(name, [])
	var n: Node3D
	if list.is_empty():
		n = _build_node(name)
		n.set_meta("shape", name)
		fx.add_child(n)
	else:
		n = list.pop_back()
	n.visible = true
	n.scale = Vector3.ONE
	paint(n, three)
	return n

func drop(n: Node3D) -> void:
	n.visible = false
	var name: String = n.get_meta("shape")
	if not _free.has(name):
		_free[name] = []
	(_free[name] as Array).append(n)

# ---------------------------------------------------------------- pieces that fly, stick and crumble

## Throws a body that lives `dur` seconds. o: v (metres per second), g (fall), axis and spin (radians per second),
## grow (seconds to full size), out (seconds of crumbling at the end), floor (it comes to rest there), delay,
## swell (size gained per second).
func bit(name: String, three: Array, pos: Vector3, basis: Basis, size: Vector3, dur: float, o: Dictionary = {}) -> Node3D:
	if not o.get("keep", false) and Settings.particles() < 1.0 and randf() > Settings.particles():
		return null                         # effect quality: fewer flying pieces
	if _bits.size() >= BITS_MAX:
		_end(0)
	var n := take(name, three)
	var b := {"n": n, "t": -float(o.get("delay", 0.0)), "dur": dur, "p": pos, "v": o.get("v", Vector3.ZERO), "g": o.get("g", 0.0),
		"basis": basis, "size": size, "axis": o.get("axis", Vector3.UP), "spin": o.get("spin", 0.0), "grow": o.get("grow", 0.0),
		"out": o.get("out", minf(0.25, dur * 0.5)), "floor": o.get("floor", -1000.0), "swell": o.get("swell", 0.0)}
	_bits.append(b)
	_place(b)
	return n

## Chips of the element's matter that burst off a blow: ice and light throw splinters, fire coals, earth
## rock, wind crescents, shadow hooks, the rest sparks of metal.
func debris(S: Dictionary, pos: Vector3, count: int, speed: float, size: float) -> void:
	count = maxi(1, int(count * Settings.particles()))
	var el := int(S["el"])
	var name := "shard"
	if el == 0:
		name = "rock"                      # coals; the flames are matter (FxMatter)
	elif el == 2:
		name = "zig"
	elif el == 3:
		name = "crescent"
	elif el == 4:
		name = "rock"
	elif el == 5:
		name = "star"
	elif el == 6:
		name = "claw"
	var three := tones(S) if el != 0 else COALS
	for i in count:
		var a := randf() * TAU
		var v := Vector3(cos(a), randf_range(0.5, 1.6), sin(a)) * speed * randf_range(0.5, 1.0)
		var s := size * randf_range(0.6, 1.25)
		bit(name, three, pos, Basis(Vector3.UP, atan2(-v.z, v.x)), Vector3(s, s, s), randf_range(0.35, 0.65),
			{"v": v, "g": -11.0, "axis": Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5).normalized(), "spin": randf_range(6.0, 16.0),
			"floor": pos.y - 0.35})

## How many pieces fly just now: who throws many of them asks first.
func flying() -> int:
	return _bits.size()

func update(dt: float) -> void:
	var i := _bits.size() - 1
	while i >= 0:
		var b: Dictionary = _bits[i]
		b["t"] += dt
		if b["t"] >= b["dur"]:
			_end(i)
		elif b["t"] >= 0.0:
			var v: Vector3 = b["v"]
			v.y += b["g"] * dt
			var p: Vector3 = b["p"] + v * dt
			if p.y < b["floor"]:
				p.y = b["floor"]
				v = Vector3(v.x * 0.3, 0.0, v.z * 0.3)
				b["spin"] *= 0.2
			b["v"] = v
			b["p"] = p
			if b["spin"] != 0.0:
				b["basis"] = (b["basis"] as Basis).rotated(b["axis"], b["spin"] * dt)
			_place(b)
		i -= 1

func _place(b: Dictionary) -> void:
	var n: Node3D = b["n"]
	var t: float = b["t"]
	n.visible = t >= 0.0
	if t < 0.0:
		return
	var k := 1.0
	if b["grow"] > 0.0:
		var u := clampf(t / b["grow"], 0.0, 1.0)
		k = 1.0 - pow(1.0 - u, 3.0)
		k *= 1.0 + sin(u * PI) * 0.18                # a touch past its size and back
	k *= 1.0 + float(b["swell"]) * t
	var s: Vector3 = b["size"] * maxf(0.001, k)
	n.transform = Transform3D((b["basis"] as Basis) * Basis.from_scale(s), b["p"])
	var left: float = b["dur"] - t
	if left < b["out"]:
		crumble(n, clampf(1.0 - left / maxf(0.01, b["out"]), 0.0, 1.0))

func _end(i: int) -> void:
	drop(_bits[i]["n"])
	_bits.remove_at(i)

# ---------------------------------------------------------------- the meshes

func mesh(name: String) -> Mesh:
	if not _mesh.has(name):
		_mesh[name] = _make(name)
	return _mesh[name]

var _v := PackedVector3Array()
var _c := PackedColorArray()

func _tri(a: Vector3, b: Vector3, c: Vector3, t: float, glow: float = 0.0) -> void:
	_v.append_array([a, b, c])
	var col := Color(t, glow, 0.0, 1.0)
	_c.append_array([col, col, col])

func _quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, t: float, glow: float = 0.0) -> void:
	_tri(a, b, c, t, glow)
	_tri(a, c, d, t, glow)

func _done() -> ArrayMesh:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = _v
	arr[Mesh.ARRAY_COLOR] = _c
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_v = PackedVector3Array()
	_c = PackedColorArray()
	return m

## A flat outline (x, z) given as a ring of points, raised to a ridge in the middle: blades, petals, stars, claws.
func _plate(pts: Array, thick: float, t_edge: float, t_face: float, glow: float = 0.0) -> void:
	var mid := Vector3.ZERO
	for p in pts:
		mid += Vector3(p.x, 0.0, p.y)
	mid /= pts.size()
	var n := pts.size()
	for i in n:
		var a := Vector3(pts[i].x, 0.0, pts[i].y)
		var b := Vector3(pts[(i + 1) % n].x, 0.0, pts[(i + 1) % n].y)
		var shade := t_face if i % 2 == 0 else (t_face + t_edge) * 0.5
		_tri(a, b, mid + Vector3(0, thick, 0), shade, glow)
		_tri(b, a, mid - Vector3(0, thick, 0), t_edge, glow)

## A lump: a ball of `rings` x `sides` faces, its radius jittered by `rough` (seeded), squashed to `r`.
func _lump(at: Vector3, r: Vector3, rough: float, t: float, seed_i: int, rings: int = 5, sides: int = 8, glow: float = 0.0) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_i
	var grid: Array = []
	for i in rings + 1:
		var lat := -PI * 0.5 + PI * i / rings
		var row: Array = []
		for j in sides:
			var lon := TAU * j / sides
			var k := 1.0 + (rng.randf() - 0.5) * 2.0 * rough if i > 0 and i < rings else 1.0
			row.append(at + Vector3(cos(lat) * cos(lon), sin(lat), cos(lat) * sin(lon)) * r * k)
		grid.append(row)
	for i in rings:
		for j in sides:
			var j2 := (j + 1) % sides
			var shade := clampf(t + (rng.randf() - 0.5) * 0.18, 0.0, 1.0)
			_quad(grid[i][j], grid[i][j2], grid[i + 1][j2], grid[i + 1][j], shade, glow)

func _cone(base: Vector3, tip: Vector3, r: float, t: float, sides: int = 6, glow: float = 0.0) -> void:
	var d := (tip - base).normalized()
	var u := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
	var w := d.cross(u)
	for i in sides:
		var a0 := TAU * i / sides
		var a1 := TAU * (i + 1) / sides
		var p0 := base + (u * cos(a0) + w * sin(a0)) * r
		var p1 := base + (u * cos(a1) + w * sin(a1)) * r
		_tri(p0, p1, tip, clampf(t + (0.08 if i % 2 == 0 else -0.08), 0.0, 1.0), glow)
		_tri(p1, p0, base, t * 0.6)

## A block between two points with square cross-sections of half widths r0 and r1: limbs, grips, shafts.
func _limb(a: Vector3, b: Vector3, r0: float, r1: float, t: float, glow: float = 0.0) -> void:
	var d := (b - a).normalized()
	var u := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
	var w := d.cross(u)
	var q := [u + w, -u + w, -u - w, u - w]
	for i in 4:
		var j := (i + 1) % 4
		_quad(a + q[i] * r0 * 0.75, a + q[j] * r0 * 0.75, b + q[j] * r1 * 0.75, b + q[i] * r1 * 0.75, t, glow)
	_quad(a + q[0] * r0 * 0.75, a + q[1] * r0 * 0.75, a + q[2] * r0 * 0.75, a + q[3] * r0 * 0.75, t * 0.7, glow)
	_quad(b + q[0] * r1 * 0.75, b + q[1] * r1 * 0.75, b + q[2] * r1 * 0.75, b + q[3] * r1 * 0.75, t, glow)

func _crystal_at(base: Vector3, tip: Vector3, r: float, t: float, glow: float = 0.0) -> void:
	var mid := base.lerp(tip, 0.3)
	var d := (tip - base).normalized()
	var u := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
	var w := d.cross(u)
	for i in 6:
		var a0 := TAU * i / 6
		var a1 := TAU * (i + 1) / 6
		var p0 := mid + (u * cos(a0) + w * sin(a0)) * r
		var p1 := mid + (u * cos(a1) + w * sin(a1)) * r
		var shade := clampf(t + (0.2 if i % 2 == 0 else -0.12), 0.0, 1.0)
		_tri(p0, p1, tip, shade, glow)
		_tri(p1, p0, base, shade * 0.7, glow)

## A smooth body of rotation along +X: rings of (x, radius), light from above, a bright spot in front of its crown.
func _turned(rings: Array, sides: int = 12) -> void:
	var at := func(i: int, j: int) -> Array:
		var a := TAU * j / sides
		var up := cos(a)
		var u: float = float(i) / (rings.size() - 1)
		var t := 0.34 + 0.26 * up + 0.5 * maxf(0.0, up - 0.45) * smoothstep(0.35, 0.8, u)
		return [Vector3(rings[i].x, up * rings[i].y, sin(a) * rings[i].y), Color(clampf(t, 0.0, 1.0), 0.12, 0.0, 1.0)]
	for i in rings.size() - 1:
		for j in sides:
			var q := [at.call(i, j), at.call(i, j + 1), at.call(i + 1, j + 1), at.call(i + 1, j)]
			for k in [0, 1, 2, 0, 2, 3]:
				_v.append(q[k][0])
				_c.append(q[k][1])

## A leaf along +X: two halves folded at the rib, the one in the light, toothed edges, veins and a stem.
func _leaf(wide: float, n: int = 9) -> void:
	var rib := func(u: float) -> Vector3:
		return Vector3(u - 0.5, 0.10 * sin(u * PI), 0.0)
	for side in [-1.0, 1.0]:
		var edge: Array = []
		for i in n + 1:
			var u := float(i) / n
			var w := wide * pow(sin(PI * pow(u, 0.75)), 0.85) * (1.0 if i % 2 == 0 else 0.84)
			edge.append(rib.call(maxf(0.0, u - 0.06)) + Vector3(0, w * 0.45, w * side))
		for i in n:
			var a: Vector3 = rib.call(float(i) / n)
			var b: Vector3 = rib.call(float(i + 1) / n)
			var t := (0.66 if side > 0.0 else 0.38) + (0.05 if i % 2 == 0 else -0.04)
			_quad(a, b, edge[i + 1], edge[i], t)
			_quad(edge[i], edge[i + 1], b, a, t - 0.14)
		for i in range(1, n - 1, 2):
			var a: Vector3 = rib.call(float(i) / n) + Vector3(0, 0.012, 0)
			var b: Vector3 = a.lerp(edge[i + 1], 0.8) + Vector3(0, 0.012, 0)
			_limb(a, b, 0.010, 0.004, 0.95)
	for i in n:
		_limb(rib.call(float(i) / n), rib.call(float(i + 1) / n), 0.018, 0.016, 1.0)
	_limb(Vector3(-0.68, -0.03, 0.02), Vector3(-0.5, 0, 0), 0.014, 0.018, 0.9)

func _make(name: String) -> Mesh:
	match name:
		"flask":               # the healing draught: a round belly, a neck and a cork; it stands on its base
			_limb(Vector3(0, 0.0, 0), Vector3(0, 0.16, 0), 0.18, 0.3, 0.45)
			_limb(Vector3(0, 0.16, 0), Vector3(0, 0.36, 0), 0.3, 0.3, 0.6)
			_limb(Vector3(0, 0.36, 0), Vector3(0, 0.52, 0), 0.3, 0.1, 0.72)
			_limb(Vector3(0, 0.52, 0), Vector3(0, 0.74, 0), 0.09, 0.09, 0.95)
			_limb(Vector3(0, 0.74, 0), Vector3(0, 0.88, 0), 0.13, 0.13, 0.1)
		"bombshell":           # an iron ball with its fuse
			_limb(Vector3(0, 0.0, 0), Vector3(0, 0.14, 0), 0.18, 0.34, 0.12)
			_limb(Vector3(0, 0.14, 0), Vector3(0, 0.44, 0), 0.36, 0.36, 0.3)
			_limb(Vector3(0, 0.44, 0), Vector3(0, 0.6, 0), 0.34, 0.16, 0.45)
			_limb(Vector3(0, 0.6, 0), Vector3(0, 0.7, 0), 0.12, 0.12, 0.55)
			_limb(Vector3(0, 0.7, 0), Vector3(0.18, 0.9, 0), 0.04, 0.035, 0.8)
		"horseshoe":           # the magnet: a horseshoe standing on its legs, its two ends pale
			for i in 8:
				var a0 := PI * i / 8.0
				var a1 := PI * (i + 1) / 8.0
				_limb(Vector3(cos(a0) * 0.34, 0.45 + sin(a0) * 0.34, 0), Vector3(cos(a1) * 0.34, 0.45 + sin(a1) * 0.34, 0), 0.11, 0.11, 0.5)
			for side in [-0.34, 0.34]:
				_limb(Vector3(side, 0.45, 0), Vector3(side, 0.18, 0), 0.11, 0.11, 0.5)
				_limb(Vector3(side, 0.18, 0), Vector3(side, 0.0, 0), 0.12, 0.12, 1.0)
		"chest":               # a chest with its bands
			_limb(Vector3(-0.42, 0.18, 0), Vector3(0.42, 0.18, 0), 0.22, 0.22, 0.4)
			_limb(Vector3(-0.42, 0.42, 0), Vector3(0.42, 0.42, 0), 0.17, 0.17, 0.55)
			for bx in [-0.25, 0.25]:
				_limb(Vector3(bx, 0.0, 0), Vector3(bx, 0.6, 0), 0.05, 0.05, 1.0)
			_limb(Vector3(0, 0.3, 0.2), Vector3(0, 0.42, 0.2), 0.07, 0.07, 1.0)
		"blade":               # a throwing blade with guard and grip
			_plate([Vector2(0.55, 0.0), Vector2(0.22, 0.11), Vector2(-0.12, 0.085), Vector2(-0.12, -0.085), Vector2(0.22, -0.11)], 0.035, 0.55, 0.95)
			_limb(Vector3(-0.13, 0, -0.17), Vector3(-0.13, 0, 0.17), 0.04, 0.04, 0.4)
			_limb(Vector3(-0.13, 0, 0), Vector3(-0.4, 0, 0), 0.04, 0.035, 0.12)
			_crystal_at(Vector3(-0.38, 0, 0), Vector3(-0.5, 0, 0), 0.05, 0.6)
		"sword":               # long, for the rain of blades: it stands in the ground on its tip
			_plate([Vector2(0.6, 0.0), Vector2(0.44, 0.075), Vector2(-0.14, 0.065), Vector2(-0.14, -0.065), Vector2(0.44, -0.075)], 0.028, 0.55, 0.92)
			_limb(Vector3(0.4, 0.028, 0), Vector3(-0.12, 0.028, 0), 0.008, 0.012, 0.35)
			_limb(Vector3(-0.17, 0, -0.19), Vector3(-0.17, 0, 0.19), 0.045, 0.045, 0.3)
			_limb(Vector3(-0.17, 0, 0), Vector3(-0.42, 0, 0), 0.036, 0.034, 0.1)
			_lump(Vector3(-0.46, 0, 0), Vector3(0.055, 0.055, 0.055), 0.0, 0.7, 3, 3, 6)
		"shard":
			_crystal_at(Vector3(-0.45, 0, 0), Vector3(0.55, 0, 0), 0.13, 0.72)
		"crystal":             # a cluster that stands
			_crystal_at(Vector3(0, -0.05, 0), Vector3(0.05, 1.0, 0.0), 0.16, 0.7)
			_crystal_at(Vector3(0.08, -0.05, 0.05), Vector3(0.42, 0.55, 0.2), 0.1, 0.55)
			_crystal_at(Vector3(-0.07, -0.05, 0.06), Vector3(-0.36, 0.48, 0.24), 0.09, 0.8)
			_crystal_at(Vector3(0.0, -0.05, -0.08), Vector3(-0.08, 0.42, -0.4), 0.08, 0.45)
		"rock":
			_lump(Vector3.ZERO, Vector3(0.5, 0.42, 0.46), 0.24, 0.45, 11)
		"boulder":
			_lump(Vector3.ZERO, Vector3(0.5, 0.48, 0.5), 0.16, 0.42, 5, 7, 11)
			for i in 7:
				var a := i * 2.4
				_lump(Vector3(cos(a) * 0.36, sin(i * 1.7) * 0.3, sin(a) * 0.36), Vector3(0.17, 0.13, 0.15), 0.3, 0.58, 20 + i, 4, 6)
		"emberworld":          # the Feuerball: a dark crust, broken open in glowing places
			_lump(Vector3.ZERO, Vector3(0.46, 0.44, 0.46), 0.07, 0.12, 31, 7, 10)
			for i in 22:       # the seams and pools of embers, spread evenly over the ball
				var y := 1.0 - (i + 0.5) / 11.0
				var a := i * 2.39996
				var at := Vector3(cos(a) * sqrt(1.0 - y * y), y, sin(a) * sqrt(1.0 - y * y))
				var size := 0.07 + 0.06 * absf(sin(i * 1.9))
				_lump(at * 0.425, Vector3(size, size * 0.8, size), 0.35, 0.5 + 0.5 * (i % 2), 40 + i, 3, 6, 0.55 if i % 2 else 0.25)
		"millstone":           # a wheel of stone: thick rim of blocks, hub and spokes; it rolls along +X, axle along z
			for i in 10:
				var a := TAU * i / 10
				var a2 := TAU * (i + 1) / 10
				var o0 := Vector3(cos(a), sin(a), 0) * 0.5
				var o1 := Vector3(cos(a2), sin(a2), 0) * 0.5
				var z := Vector3(0, 0, 0.12)
				var tone := 0.45 if i % 2 == 0 else 0.3
				_quad(o0 + z, o1 + z, o1 - z, o0 - z, tone)
				_quad(o0 + z, o1 + z, o1 * 0.68 + z, o0 * 0.68 + z, tone + 0.14)
				_quad(o0 - z, o1 - z, o1 * 0.68 - z, o0 * 0.68 - z, tone + 0.14)
				_quad(o0 * 0.68 + z, o1 * 0.68 + z, o1 * 0.68 - z, o0 * 0.68 - z, 0.2)
				_cone(o0 * 0.96, o0 * 1.24, 0.07, 0.75, 4)
			for i in 4:
				var a := PI * 0.5 * i + 0.4
				_limb(Vector3.ZERO, Vector3(cos(a), sin(a), 0) * 0.36, 0.08, 0.06, 0.55)
			_limb(Vector3(0, 0, -0.22), Vector3(0, 0, 0.22), 0.14, 0.14, 0.8)
		"star":
			var pts: Array = []
			for i in 10:
				var r := 0.5 if i % 2 == 0 else 0.21
				pts.append(Vector2(cos(TAU * i / 10), sin(TAU * i / 10)) * r)
			_plate(pts, 0.12, 0.6, 0.95, 0.25)
		"zig":                 # a splinter of lightning
			_plate([Vector2(0.55, 0.06), Vector2(0.08, 0.16), Vector2(0.14, 0.02), Vector2(-0.45, 0.02), Vector2(0.0, -0.14),
				Vector2(-0.06, 0.0)], 0.04, 0.7, 1.0, 0.45)
		"crescent", "claw":
			var pts: Array = []
			var wide := 0.2 if name == "crescent" else 0.13
			for i in 9:
				var a := -1.5 + 3.0 * i / 8
				pts.append(Vector2(cos(a) * 0.5, sin(a) * 0.5))
			for i in 7:
				var a := 1.2 - 2.4 * i / 6
				pts.append(Vector2(cos(a) * (0.5 - wide * cos(a * 1.25)), sin(a) * 0.5))
			_plate(pts, 0.03, 0.6 if name == "crescent" else 0.25, 0.95 if name == "crescent" else 0.55, 0.1)
		"petal":
			var pts: Array = []
			for i in 8:
				var u := i / 7.0
				pts.append(Vector2(u, sin(u * PI) * 0.3 * (0.6 + u * 0.6)))
			for i in 6:
				var u := 1.0 - (i + 1) / 7.0
				pts.append(Vector2(u, -sin(u * PI) * 0.3 * (0.6 + u * 0.6)))
			_plate(pts, 0.05, 0.45, 0.85)
		"leaf":
			_leaf(0.23)
		"spit":                # what a snake spits: a drop drawn out by its flight along +X, smaller ones torn off behind it
			var rings: Array = []
			for i in 13:
				var u := i / 12.0
				rings.append(Vector2(-0.62 + u * 1.0, 0.21 * pow(u, 1.5) * sqrt(maxf(0.0, 1.0 - pow(u, 5.0))) * 1.18))
			_turned(rings, 14)
			for d in [[-0.70, 0.07, 0.05, 0.062], [-0.90, -0.04, -0.07, 0.045], [-0.52, -0.13, 0.10, 0.04], [-1.12, 0.05, 0.03, 0.034], [-0.36, 0.15, -0.12, 0.03]]:
				var ball: Array = []
				for i in 7:
					var a := PI * i / 6.0
					ball.append(Vector2(d[0] - cos(a) * d[3] * 1.5, sin(a) * d[3]))
				var from := _v.size()
				_turned(ball, 8)
				for i in range(from, _v.size()):
					_v[i] += Vector3(0, d[1], d[2])
		"tongue":              # a tongue of flame: a pointed, bent drop
			_lump(Vector3(-0.15, 0, 0), Vector3(0.24, 0.17, 0.17), 0.15, 0.55, 8, 4, 6, 0.55)
			_cone(Vector3(-0.05, 0, 0), Vector3(0.55, 0.12, 0.05), 0.15, 0.85, 6, 0.7)
			_cone(Vector3(-0.1, 0.05, 0.06), Vector3(0.28, 0.24, 0.14), 0.08, 1.0, 5, 0.8)
		"spike":
			_cone(Vector3(0, -0.05, 0), Vector3(0.06, 1.0, 0.02), 0.17, 0.5)
			_cone(Vector3(0.1, -0.05, 0.08), Vector3(0.34, 0.55, 0.2), 0.09, 0.62)
			_cone(Vector3(-0.1, -0.05, -0.06), Vector3(-0.28, 0.48, -0.2), 0.08, 0.35)
		"lance":
			_limb(Vector3(-0.55, 0, 0), Vector3(0.22, 0, 0), 0.022, 0.026, 0.25)
			_plate([Vector2(0.55, 0.0), Vector2(0.28, 0.085), Vector2(0.18, 0.02), Vector2(0.18, -0.02), Vector2(0.28, -0.085)], 0.035, 0.55, 1.0)
			_plate([Vector2(-0.38, 0.02), Vector2(-0.55, 0.08), Vector2(-0.52, 0.0), Vector2(-0.55, -0.08), Vector2(-0.38, -0.02)], 0.008, 0.5, 0.7)
		"ring_handle":         # the eye of a pair of scissors
			for i in 12:
				var a := TAU * i / 12
				var b := TAU * (i + 1) / 12
				_limb(Vector3(cos(a) * 0.5, 0, sin(a) * 0.5), Vector3(cos(b) * 0.5, 0, sin(b) * 0.5), 0.13, 0.13, 0.45)
		"shear":               # one blade of the scissors, its pivot at 0, its tip at +1: toothed like lightning
			_plate([Vector2(1.0, 0.0), Vector2(0.8, 0.075), Vector2(0.72, 0.035), Vector2(0.58, 0.105), Vector2(0.5, 0.06), Vector2(0.34, 0.13),
				Vector2(0.26, 0.085), Vector2(0.06, 0.13), Vector2(-0.04, 0.0), Vector2(0.1, -0.03), Vector2(0.55, -0.02)], 0.035, 0.6, 1.0, 0.4)
			_limb(Vector3(0.0, 0, 0.02), Vector3(-0.22, 0, 0.14), 0.035, 0.03, 0.4)
		"lantern":
			_lump(Vector3.ZERO, Vector3(0.2, 0.24, 0.2), 0.0, 0.85, 2, 4, 6, 0.6)
			for i in 4:
				var a := PI * 0.5 * i + 0.79
				_limb(Vector3(cos(a) * 0.24, -0.28, sin(a) * 0.24), Vector3(cos(a) * 0.24, 0.26, sin(a) * 0.24), 0.028, 0.028, 0.2)
			_cone(Vector3(0, 0.26, 0), Vector3(0, 0.5, 0), 0.32, 0.3, 4)
			_cone(Vector3(0, -0.28, 0), Vector3(0, -0.42, 0), 0.3, 0.2, 4)
		"maw_jaw":             # one jaw of the devourer: a bowl of dark matter with fangs; the upper jaw is this one
			_lump(Vector3(-0.08, 0.1, 0), Vector3(0.46, 0.24, 0.42), 0.1, 0.2, 31, 4, 9)
			for i in 7:
				var a := -1.35 + 2.7 * i / 6
				var p := Vector3(cos(a) * 0.36 - 0.06, 0.02, sin(a) * 0.36)
				_cone(p, p + Vector3(0.05 * cos(a), -0.2 if i % 2 == 0 else -0.13, 0.05 * sin(a)), 0.055, 1.0, 4, 0.15)
			_lump(Vector3(0.12, 0.3, 0.17), Vector3(0.07, 0.06, 0.07), 0.0, 1.0, 4, 3, 5, 1.0)
			_lump(Vector3(0.12, 0.3, -0.17), Vector3(0.07, 0.06, 0.07), 0.0, 1.0, 4, 3, 5, 1.0)
		"wolf_body":
			_lump(Vector3(0.08, 0.52, 0), Vector3(0.3, 0.2, 0.17), 0.06, 0.45, 41)
			_lump(Vector3(-0.24, 0.5, 0), Vector3(0.26, 0.16, 0.14), 0.06, 0.38, 42)
			_limb(Vector3(0.24, 0.58, 0), Vector3(0.42, 0.72, 0), 0.13, 0.1, 0.5)
			_lump(Vector3(0.48, 0.76, 0), Vector3(0.16, 0.12, 0.13), 0.04, 0.55, 43)
			_cone(Vector3(0.56, 0.74, 0), Vector3(0.78, 0.68, 0), 0.08, 0.62)
			for s in [-1.0, 1.0]:
				_cone(Vector3(0.44, 0.84, 0.07 * s), Vector3(0.4, 1.0, 0.11 * s), 0.05, 0.3, 4)
				_lump(Vector3(0.6, 0.8, 0.07 * s), Vector3(0.028, 0.028, 0.028), 0.0, 1.0, 5, 3, 4, 1.0)
			_cone(Vector3(-0.42, 0.54, 0), Vector3(-0.82, 0.66, 0), 0.1, 0.55)
		"wolf_leg":
			_limb(Vector3(0, 0, 0), Vector3(-0.04, -0.22, 0), 0.075, 0.05, 0.4)
			_limb(Vector3(-0.04, -0.22, 0), Vector3(0.03, -0.42, 0), 0.048, 0.035, 0.32)
			_lump(Vector3(0.06, -0.43, 0), Vector3(0.08, 0.04, 0.055), 0.0, 0.25, 6, 3, 6)
		"toad_body":
			_lump(Vector3(0, 0.28, 0), Vector3(0.46, 0.27, 0.42), 0.08, 0.42, 51, 6, 10)
			_lump(Vector3(0.22, 0.2, 0), Vector3(0.3, 0.14, 0.34), 0.03, 0.8, 52, 4, 9)
			for s in [-1.0, 1.0]:
				_lump(Vector3(0.24, 0.52, 0.19 * s), Vector3(0.13, 0.12, 0.13), 0.0, 0.5, 53, 4, 7)
				_lump(Vector3(0.33, 0.55, 0.2 * s), Vector3(0.065, 0.065, 0.065), 0.0, 1.0, 54, 3, 6, 1.0)
				_lump(Vector3(0.385, 0.55, 0.2 * s), Vector3(0.022, 0.05, 0.022), 0.0, 0.0, 55, 3, 4)
				_lump(Vector3(-0.2, 0.2, 0.4 * s), Vector3(0.24, 0.15, 0.13), 0.05, 0.36, 56, 4, 7)
				_limb(Vector3(-0.16, 0.14, 0.44 * s), Vector3(0.1, 0.03, 0.52 * s), 0.07, 0.04, 0.34)
				_limb(Vector3(0.28, 0.2, 0.28 * s), Vector3(0.4, 0.02, 0.36 * s), 0.065, 0.045, 0.36)
			_limb(Vector3(0.45, 0.3, -0.26), Vector3(0.48, 0.3, 0.26), 0.018, 0.018, 0.08)
			for i in 7:
				var a := i * 2.4
				_lump(Vector3(cos(a) * 0.24 - 0.08, 0.5, sin(a) * 0.26), Vector3(0.05, 0.035, 0.05), 0.0, 0.66, 57 + i, 3, 5)
		"moth_body":           # a furry body with two feelers; it flies along +X
			_lump(Vector3(-0.08, 0, 0), Vector3(0.2, 0.09, 0.09), 0.2, 0.3, 81, 5, 8)
			_lump(Vector3(0.14, 0.01, 0), Vector3(0.09, 0.08, 0.09), 0.2, 0.75, 82, 4, 7)
			for s in [-1.0, 1.0]:
				_limb(Vector3(0.2, 0.05, 0.03 * s), Vector3(0.46, 0.1, 0.19 * s), 0.014, 0.01, 0.85)
		"moth_wing":           # the right wings, broad and rounded, along +z, with a burning eye spot
			_plate([Vector2(0.12, 0.0), Vector2(0.3, 0.26), Vector2(0.28, 0.52), Vector2(0.1, 0.56), Vector2(-0.04, 0.36), Vector2(-0.06, 0.0)], 0.014, 0.85, 0.45)
			_plate([Vector2(-0.06, 0.0), Vector2(-0.08, 0.3), Vector2(-0.24, 0.42), Vector2(-0.38, 0.3), Vector2(-0.3, 0.08), Vector2(-0.18, 0.0)], 0.012, 0.6, 0.3)
			_lump(Vector3(0.14, 0.012, 0.36), Vector3(0.07, 0.02, 0.07), 0.0, 1.0, 83, 3, 8, 0.6)
		"eye":                 # an almond of gold round the white, the dark iris with its spark; it lies in x-z
			_plate([Vector2(-0.62, 0.0), Vector2(-0.3, 0.27), Vector2(0.0, 0.34), Vector2(0.3, 0.27), Vector2(0.62, 0.0),
				Vector2(0.3, -0.27), Vector2(0.0, -0.34), Vector2(-0.3, -0.27)], 0.04, 0.5, 0.45)
			_lump(Vector3(0, 0.02, 0), Vector3(0.36, 0.08, 0.21), 0.0, 0.98, 75, 4, 10)
			_lump(Vector3(0, 0.09, 0), Vector3(0.15, 0.05, 0.15), 0.0, 0.5, 76, 4, 8)
			_lump(Vector3(0, 0.13, 0), Vector3(0.075, 0.04, 0.075), 0.0, 0.0, 77, 3, 8)
			_lump(Vector3(-0.04, 0.17, -0.04), Vector3(0.025, 0.02, 0.025), 0.0, 1.0, 78, 3, 5, 0.6)
			for i in 5:
				var a := PI * (0.2 + i * 0.15)
				_cone(Vector3(cos(a) * 0.45, 0, -sin(a) * 0.3), Vector3(cos(a) * 0.68, 0, -sin(a) * 0.54), 0.035, 0.45, 4)
		"swallow":             # seen from above: long swept wings and the forked tail; it flies along +X
			_lump(Vector3(0.02, 0, 0), Vector3(0.24, 0.08, 0.08), 0.0, 0.3, 67, 4, 7)
			_lump(Vector3(0.24, 0.02, 0), Vector3(0.09, 0.07, 0.07), 0.0, 0.2, 68, 3, 6)
			_cone(Vector3(0.3, 0.02, 0), Vector3(0.4, 0.0, 0), 0.035, 0.95, 4, 0.2)
			for s in [-1.0, 1.0]:
				_plate([Vector2(0.14, 0.05 * s), Vector2(0.03, 0.3 * s), Vector2(-0.34, 0.66 * s), Vector2(-0.13, 0.28 * s), Vector2(-0.1, 0.06 * s)], 0.02, 0.85, 0.3)
				_plate([Vector2(-0.16, 0.01 * s), Vector2(-0.6, 0.2 * s), Vector2(-0.3, 0.02 * s)], 0.01, 0.6, 0.2)
		"bird_body":
			_lump(Vector3(0, 0, 0), Vector3(0.28, 0.12, 0.13), 0.04, 0.45, 61, 4, 8)
			_lump(Vector3(0.27, 0.06, 0), Vector3(0.11, 0.095, 0.095), 0.0, 0.62, 62, 4, 7)
			_cone(Vector3(0.34, 0.06, 0), Vector3(0.49, 0.0, 0), 0.05, 0.95, 4, 0.2)
			for s in [-1.0, 1.0]:
				_lump(Vector3(0.33, 0.1, 0.065 * s), Vector3(0.022, 0.022, 0.022), 0.0, 1.0, 63, 3, 4, 1.0)
				_plate([Vector2(-0.2, 0.02 * s), Vector2(-0.58, 0.19 * s), Vector2(-0.44, 0.02 * s), Vector2(-0.22, 0.0)], 0.01, 0.3, 0.55)
		"bird_wing":           # the right wing: root at 0, span along +z, long pointed feathers
			_plate([Vector2(0.14, 0.0), Vector2(0.13, 0.3), Vector2(0.0, 0.62), Vector2(-0.14, 0.82), Vector2(-0.12, 0.56), Vector2(-0.22, 0.6),
				Vector2(-0.19, 0.4), Vector2(-0.28, 0.38), Vector2(-0.2, 0.18), Vector2(-0.17, 0.0)], 0.022, 0.35, 0.68)
		"knight":              # a rider and his horse in full gallop, lance lowered
			_lump(Vector3(0, 0.46, 0), Vector3(0.34, 0.17, 0.14), 0.04, 0.3, 71, 5, 9)
			_limb(Vector3(0.24, 0.52, 0), Vector3(0.42, 0.8, 0), 0.11, 0.075, 0.34)
			_limb(Vector3(0.4, 0.82, 0), Vector3(0.6, 0.72, 0), 0.08, 0.05, 0.4)
			for s in [-1.0, 1.0]:
				_cone(Vector3(0.4, 0.86, 0.045 * s), Vector3(0.38, 0.98, 0.06 * s), 0.03, 0.3, 4)
			_cone(Vector3(-0.3, 0.52, 0), Vector3(-0.62, 0.3, 0), 0.09, 0.55)
			_limb(Vector3(-0.04, 0.56, 0), Vector3(0.0, 0.86, 0), 0.12, 0.13, 0.6)
			_lump(Vector3(0.02, 0.99, 0), Vector3(0.11, 0.11, 0.1), 0.0, 0.75, 72, 4, 7)
			_limb(Vector3(0.09, 0.99, -0.07), Vector3(0.09, 0.99, 0.07), 0.018, 0.018, 0.05)
			_cone(Vector3(0.0, 1.08, 0), Vector3(-0.3, 1.14, 0), 0.06, 0.95, 4, 0.35)
			_limb(Vector3(-0.3, 0.74, 0.17), Vector3(0.82, 0.68, 0.17), 0.028, 0.022, 0.5)
			_cone(Vector3(0.82, 0.68, 0.17), Vector3(1.0, 0.67, 0.17), 0.05, 1.0, 4, 0.3)
			_plate([Vector2(0.16, -0.17), Vector2(0.02, -0.19), Vector2(-0.1, -0.17), Vector2(0.02, -0.15)], 0.16, 0.6, 0.85)
			for s in [-1.0, 1.0]:
				_limb(Vector3(-0.02, 0.56, 0.1 * s), Vector3(0.1, 0.34, 0.17 * s), 0.055, 0.035, 0.55)
		"guard":               # a knight of iron with a great sword held before him
			_lump(Vector3(0, 0.58, 0), Vector3(0.19, 0.25, 0.23), 0.02, 0.5, 111, 4, 8)
			_lump(Vector3(0, 0.95, 0), Vector3(0.14, 0.15, 0.14), 0.0, 0.62, 112, 4, 7)
			_limb(Vector3(0.12, 0.96, -0.09), Vector3(0.12, 0.96, 0.09), 0.02, 0.02, 0.0)
			_cone(Vector3(0, 1.06, 0), Vector3(-0.08, 1.28, 0), 0.05, 0.9, 4, 0.2)
			for s in [-1.0, 1.0]:
				_lump(Vector3(0, 0.76, 0.27 * s), Vector3(0.13, 0.11, 0.12), 0.0, 0.72, 113, 3, 6)
				_limb(Vector3(0, 0.74, 0.27 * s), Vector3(0.24, 0.55, 0.2 * s), 0.07, 0.06, 0.38)
				_limb(Vector3(0, 0.38, 0.11 * s), Vector3(0, 0.02, 0.15 * s), 0.1, 0.085, 0.3)
				_lump(Vector3(0.05, 0.03, 0.15 * s), Vector3(0.11, 0.05, 0.08), 0.0, 0.2, 114, 3, 5)
			_limb(Vector3(0.3, 0.55, 0.2), Vector3(0.3, 0.55, -0.2), 0.035, 0.035, 0.25)
			_quad(Vector3(0.32, 0.55, -0.05), Vector3(0.32, 0.55, 0.05), Vector3(0.32, 1.45, 0.04), Vector3(0.32, 1.45, -0.04), 0.9)
			_tri(Vector3(0.32, 1.45, -0.04), Vector3(0.32, 1.45, 0.04), Vector3(0.32, 1.62, 0.0), 0.95)
		"antlers":             # for the stag: two branched antlers, the root at 0
			for s in [-1.0, 1.0]:
				_limb(Vector3(0, 0, 0.05 * s), Vector3(-0.08, 0.3, 0.2 * s), 0.035, 0.028, 0.9, 0.3)
				_limb(Vector3(-0.08, 0.3, 0.2 * s), Vector3(0.02, 0.52, 0.3 * s), 0.028, 0.012, 1.0, 0.4)
				_limb(Vector3(-0.04, 0.16, 0.12 * s), Vector3(0.18, 0.3, 0.2 * s), 0.025, 0.01, 0.9, 0.3)
				_limb(Vector3(-0.08, 0.34, 0.22 * s), Vector3(-0.3, 0.46, 0.28 * s), 0.022, 0.008, 0.9, 0.3)
		"golem":               # a man of boulders: a head of its own with two bright eyes, shoulders, arms that end in
			# great fists on the ground, two short legs with a gap between them
			_lump(Vector3(0, 0.68, 0), Vector3(0.32, 0.34, 0.42), 0.18, 0.46, 121, 5, 9)
			_lump(Vector3(0.1, 1.14, 0), Vector3(0.17, 0.17, 0.18), 0.08, 0.72, 122, 4, 7)
			for s in [-1.0, 1.0]:
				_lump(Vector3(0.27, 1.16, 0.08 * s), Vector3(0.05, 0.05, 0.05), 0.0, 1.0, 123, 3, 4, 1.0)
				_lump(Vector3(0.0, 0.9, 0.42 * s), Vector3(0.21, 0.19, 0.2), 0.18, 0.62, 124, 4, 7)
				_limb(Vector3(0.02, 0.86, 0.46 * s), Vector3(0.18, 0.34, 0.66 * s), 0.17, 0.14, 0.4)
				_lump(Vector3(0.26, 0.2, 0.72 * s), Vector3(0.22, 0.2, 0.2), 0.2, 0.55, 126, 4, 7)
				_limb(Vector3(-0.04, 0.46, 0.17 * s), Vector3(-0.02, 0.08, 0.26 * s), 0.18, 0.15, 0.36)
				_lump(Vector3(0.06, 0.06, 0.27 * s), Vector3(0.17, 0.08, 0.13), 0.1, 0.42, 127, 4, 6)
		"horse_leg":
			_limb(Vector3(0, 0, 0), Vector3(0.08, -0.2, 0), 0.065, 0.045, 0.28)
			_limb(Vector3(0.08, -0.2, 0), Vector3(0.02, -0.4, 0), 0.04, 0.032, 0.22)
			_lump(Vector3(0.03, -0.41, 0), Vector3(0.055, 0.04, 0.05), 0.0, 0.1, 7, 3, 5)
		"weasel":
			_lump(Vector3(0.0, 0.24, 0), Vector3(0.36, 0.11, 0.11), 0.04, 0.55, 81, 5, 8)
			_lump(Vector3(0.38, 0.34, 0), Vector3(0.13, 0.1, 0.1), 0.0, 0.66, 82, 4, 7)
			_cone(Vector3(0.46, 0.33, 0), Vector3(0.6, 0.29, 0), 0.05, 0.75, 4)
			for s in [-1.0, 1.0]:
				_cone(Vector3(0.36, 0.42, 0.06 * s), Vector3(0.33, 0.54, 0.08 * s), 0.035, 0.4, 4)
				_lump(Vector3(0.46, 0.38, 0.06 * s), Vector3(0.024, 0.024, 0.024), 0.0, 1.0, 83, 3, 4, 1.0)
				_limb(Vector3(0.22, 0.18, 0.08 * s), Vector3(0.3, 0.01, 0.1 * s), 0.04, 0.028, 0.4)
				_limb(Vector3(-0.22, 0.18, 0.08 * s), Vector3(-0.28, 0.01, 0.1 * s), 0.045, 0.03, 0.4)
			_limb(Vector3(-0.32, 0.26, 0), Vector3(-0.55, 0.36, 0), 0.06, 0.07, 0.5)
			_cone(Vector3(-0.54, 0.355, 0), Vector3(-0.8, 0.55, 0), 0.085, 0.9, 5, 0.3)
		"hedgehog":
			_lump(Vector3(0, 0.22, 0), Vector3(0.34, 0.22, 0.28), 0.06, 0.3, 91, 5, 10)
			_lump(Vector3(0.34, 0.16, 0), Vector3(0.14, 0.11, 0.12), 0.0, 0.75, 92, 4, 7)
			_cone(Vector3(0.42, 0.15, 0), Vector3(0.56, 0.12, 0), 0.05, 0.6, 4)
			for s in [-1.0, 1.0]:
				_lump(Vector3(0.42, 0.22, 0.065 * s), Vector3(0.024, 0.024, 0.024), 0.0, 0.0, 93, 3, 4)
			for i in 34:
				var u := fposmod(i * 0.618, 1.0)
				var a := i * 2.399
				var up := 0.15 + 0.85 * u
				var d := Vector3(cos(a) * sqrt(1.0 - up * up) * 0.9 - 0.22, up, sin(a) * sqrt(1.0 - up * up)).normalized()
				var p := Vector3(0, 0.22, 0) + d * Vector3(0.31, 0.2, 0.26)
				_cone(p, p + d * 0.2, 0.04, 0.9, 4, 0.2)
		"ghost":               # a hooded figure without feet: it looks along +X
			_cone(Vector3(0, 0.34, 0), Vector3(-0.16, -0.36, 0), 0.24, 0.4, 7, 0.1)
			_lump(Vector3(0, 0.36, 0), Vector3(0.19, 0.2, 0.19), 0.06, 0.55, 111, 5, 9)
			for s in [-1.0, 1.0]:
				_lump(Vector3(0.17, 0.38, 0.07 * s), Vector3(0.032, 0.04, 0.032), 0.0, 1.0, 112, 3, 4, 1.0)
				_limb(Vector3(0.02, 0.2, 0.17 * s), Vector3(0.3, 0.14, 0.2 * s), 0.055, 0.02, 0.5)
		"orb":                 # a closed ball, rough as a dead star
			_lump(Vector3.ZERO, Vector3(0.5, 0.5, 0.5), 0.05, 0.2, 113, 8, 12)
		"knot":                # the head of a fuse, a burr of embers
			_lump(Vector3.ZERO, Vector3(0.3, 0.3, 0.3), 0.3, 0.7, 101, 4, 7, 0.8)
			for i in 6:
				var a := TAU * i / 6
				_cone(Vector3.ZERO, Vector3(cos(a), 0.3 + 0.5 * (i % 2), sin(a)) * 0.55, 0.09, 1.0, 4, 1.0)
		_:
			push_error("unknown shape " + name)
			_lump(Vector3.ZERO, Vector3(0.3, 0.3, 0.3), 0.0, 0.5, 1)
	return _done()

# ---------------------------------------------------------------- bodies of several parts

func _build_node(name: String) -> Node3D:
	match name:
		"wolf":
			var n := Node3D.new()
			var body := part("wolf_body")
			n.add_child(body)
			var i := 0
			for p in [Vector3(0.22, 0.44, 0.13), Vector3(0.22, 0.44, -0.13), Vector3(-0.3, 0.44, 0.12), Vector3(-0.3, 0.44, -0.12)]:
				var leg := part("wolf_leg")
				leg.position = p
				leg.name = "leg%d" % i
				n.add_child(leg)
				i += 1
			return n
		"stag":
			var n := _build_node("wolf")
			var horns := part("antlers")
			horns.position = Vector3(0.46, 0.84, 0)
			horns.scale = Vector3(1.3, 1.3, 1.3)
			n.add_child(horns)
			return n
		"horseman":
			var n := Node3D.new()
			n.add_child(part("knight"))
			var i := 0
			for p in [Vector3(0.24, 0.42, 0.1), Vector3(0.22, 0.42, -0.1), Vector3(-0.24, 0.42, 0.1), Vector3(-0.22, 0.42, -0.1)]:
				var leg := part("horse_leg")
				leg.position = p
				leg.name = "leg%d" % i
				n.add_child(leg)
				i += 1
			return n
		"bird":
			var n := Node3D.new()
			n.add_child(part("bird_body"))
			var r := part("bird_wing")
			r.name = "wr"
			r.position = Vector3(0.02, 0.04, 0.09)
			n.add_child(r)
			var l := part("bird_wing")
			l.name = "wl"
			l.position = Vector3(0.02, 0.04, -0.09)
			l.scale = Vector3(1, 1, -1)
			n.add_child(l)
			return n
		"moth":
			var n := Node3D.new()
			n.add_child(part("moth_body"))
			var r := part("moth_wing")
			r.name = "wr"
			r.position = Vector3(0.02, 0.03, 0.05)
			n.add_child(r)
			var l := part("moth_wing")
			l.name = "wl"
			l.position = Vector3(0.02, 0.03, -0.05)
			l.scale = Vector3(1, 1, -1)
			n.add_child(l)
			return n
		"toad":
			var n := Node3D.new()
			n.add_child(part("toad_body"))
			return n
		"maw":
			var n := Node3D.new()
			var up := part("maw_jaw")
			up.name = "up"
			n.add_child(up)
			var lo := part("maw_jaw")
			lo.name = "lo"
			lo.scale = Vector3(1, -0.8, 1)
			n.add_child(lo)
			return n
		"scissors":            # two blades on one pivot, each with its eye
			var n := Node3D.new()
			for side in ["a", "b"]:
				var arm := Node3D.new()
				arm.name = side
				var s := 1.0 if side == "a" else -1.0
				var blade := part("shear")
				blade.scale = Vector3(1, 1, s)
				arm.add_child(blade)
				var eye := part("ring_handle")
				eye.position = Vector3(-0.3, 0, 0.19 * s)
				eye.scale = Vector3(0.19, 0.19, 0.19)
				arm.add_child(eye)
				n.add_child(arm)
			return n
		_:
			return part(name)

## Legs of a runner swing in pairs; `phase` in radians.
static func gallop(n: Node3D, phase: float, swing: float) -> void:
	for i in 4:
		var leg := n.get_node_or_null("leg%d" % i) as Node3D
		if leg:
			var p := phase + (0.0 if i < 2 else PI * 0.85) + (0.45 if i % 2 == 1 else 0.0)
			leg.rotation.z = sin(p) * swing

static func flap(n: Node3D, k: float) -> void:
	var r := n.get_node_or_null("wr") as Node3D
	var l := n.get_node_or_null("wl") as Node3D
	if r and l:
		r.rotation.x = -k
		l.rotation.x = k

## The jaws of the maw: 0 shut .. 1 wide open.
static func gape(n: Node3D, k: float) -> void:
	(n.get_node("up") as Node3D).rotation.z = k * 0.75
	(n.get_node("lo") as Node3D).rotation.z = -k * 0.55

## The scissors open `half` radians to each side of +X.
static func shear(n: Node3D, half: float) -> void:
	(n.get_node("a") as Node3D).rotation.y = -half
	(n.get_node("b") as Node3D).rotation.y = half

# ---------------------------------------------------------------- ropes, clouds, waves, curtains

## Rewrites `im` as a tube through `pts` with a radius and a tone at every point (whip, fuse, roots).
static func tube(im: ImmediateMesh, pts: PackedVector3Array, radii: PackedFloat32Array, tones_: PackedFloat32Array, glow: PackedFloat32Array, sides: int = 5) -> void:
	im.clear_surfaces()
	var n := pts.size()
	if n < 2:
		return
	var rings: Array = []
	for i in n:
		var d: Vector3 = (pts[mini(i + 1, n - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var u := d.cross(Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT).normalized()
		var w := d.cross(u)
		var row := PackedVector3Array()
		for j in sides:
			var a := TAU * j / sides
			row.append(pts[i] + (u * cos(a) + w * sin(a)) * radii[i])
		rings.append(row)
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in n - 1:
		var col := Color(tones_[i], glow[i], 0.0, 1.0)
		for j in sides:
			var k := (j + 1) % sides
			for p in [rings[i][j], rings[i][k], rings[i + 1][k], rings[i][j], rings[i + 1][k], rings[i + 1][j]]:
				im.surface_set_color(col)
				im.surface_add_vertex(p)
	im.surface_end()

func rope() -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = ImmediateMesh.new()
	m.material_override = _mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 60, 400))
	fx.add_child(m)
	return m

## A soft puff that faces the camera (smoke, cloud, flame): not additive, so it has a body and no glare.
func wave_node(noise: Texture2D) -> MeshInstance3D:
	if not _mesh.has("wave_strip"):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var su := 36
		var sc := 10
		for i in su + 1:
			for j in sc + 1:
				st.add_vertex(Vector3(float(i) / su, 0.0, float(j) / sc))
		for i in su:
			for j in sc:
				var a := i * (sc + 1) + j
				var b := a + sc + 1
				for k in [a, b, a + 1, a + 1, b, b + 1]:
					st.add_index(k)
		var m := st.commit()
		var mat := ShaderMaterial.new()
		mat.shader = load("res://shaders/fx_wave.gdshader")
		mat.set_shader_parameter("behind_hero", _own)
		mat.set_shader_parameter("noise_tex", noise)
		m.surface_set_material(0, mat)
		_mesh["wave_strip"] = m
	var n := MeshInstance3D.new()
	n.mesh = _mesh["wave_strip"]
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(Vector3(-20, -1, -20), Vector3(40, 6, 40))
	n.visible = false
	fx.add_child(n)
	return n

func curtain_node(noise: Texture2D) -> MeshInstance3D:
	if not _mesh.has("curtain"):
		var c := CylinderMesh.new()
		c.top_radius = 0.82
		c.bottom_radius = 1.0
		c.height = 1.0
		c.radial_segments = 48
		c.rings = 12
		c.cap_top = false
		c.cap_bottom = false
		var mat := ShaderMaterial.new()
		mat.shader = load("res://shaders/fx_curtain.gdshader")
		mat.set_shader_parameter("noise_tex", noise)
		c.material = mat
		_mesh["curtain"] = c
	var n := MeshInstance3D.new()
	n.mesh = _mesh["curtain"]
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.visible = false
	fx.add_child(n)
	return n
