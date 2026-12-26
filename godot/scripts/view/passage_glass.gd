class_name PassageGlass
extends RefCounted
## How the picture breaks (Passage): meshes in the plane of the picture (two high, `a` times as wide, middle 0). What
## every corner carries: shaders/passage_shard.gdshader.

const THICK := 0.022

var v := PackedVector3Array()
var n := PackedVector3Array()
var uv := PackedVector2Array()
var piv := PackedVector2Array()
var c0 := PackedFloat32Array()
var c1 := PackedFloat32Array()
var aspect := 1.7778
var rng := RandomNumberGenerator.new()

func _init(a: float, s: int) -> void:
	aspect = a
	rng.seed = s

func _corner(p: Vector3, nrm: Vector3, middle: Vector2, axis: Vector3, own: float, inside: float, what: float, size: float) -> void:
	v.append(p)
	n.append(nrm)
	uv.append(Vector2(p.x / aspect * 0.5 + 0.5, 0.5 - p.y * 0.5))
	piv.append(middle)
	c0.append_array([axis.x, axis.y, axis.z, own])
	c1.append_array([inside, what, size, 0.0])

func mesh() -> ArrayMesh:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_TEX_UV2] = piv
	arr[Mesh.ARRAY_CUSTOM0] = c0
	arr[Mesh.ARRAY_CUSTOM1] = c1
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {},
		(Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	return m

## One piece of glass: its face with the picture, its cut sides and its back.
func pane(poly: PackedVector2Array) -> void:
	var c := Vector2.ZERO
	for p in poly:
		c += p
	c /= poly.size()
	var size := 0.0
	var inner := 1.0e9
	for i in poly.size():
		size = maxf(size, poly[i].distance_to(c))
		inner = minf(inner, Geometry2D.get_closest_point_to_segment(c, poly[i], poly[(i + 1) % poly.size()]).distance_to(c))
	var ax := Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-0.35, 0.35)).normalized()
	var own := rng.randf()
	var th := minf(THICK, size * 0.25)
	var up := Vector3(0, 0, 1)
	for i in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		_corner(Vector3(c.x, c.y, 0), up, c, ax, own, inner, 0.0, size)
		_corner(Vector3(a.x, a.y, 0), up, c, ax, own, 0.0, 0.0, size)
		_corner(Vector3(b.x, b.y, 0), up, c, ax, own, 0.0, 0.0, size)
		_corner(Vector3(c.x, c.y, -th), -up, c, ax, own, inner, 2.0, size)
		_corner(Vector3(b.x, b.y, -th), -up, c, ax, own, 0.0, 2.0, size)
		_corner(Vector3(a.x, a.y, -th), -up, c, ax, own, 0.0, 2.0, size)
		var o := (b - a).orthogonal().normalized()
		if o.dot((a + b) * 0.5 - c) < 0.0:
			o = -o
		var side := Vector3(o.x, o.y, 0)
		var q := [Vector3(a.x, a.y, 0), Vector3(b.x, b.y, 0), Vector3(b.x, b.y, -th), Vector3(a.x, a.y, 0), Vector3(b.x, b.y, -th), Vector3(a.x, a.y, -th)]
		for p: Vector3 in q:
			_corner(p, side, c, ax, own, 0.0, 1.0, size)

## Dust of glass: small triangles all over the picture, dense where it breaks.
func dust(count: int) -> void:
	for i in count:
		var r := pow(rng.randf(), 1.5) * aspect * 1.05
		var w := rng.randf() * TAU
		var c := Vector2(cos(w) * r, sin(w) * r * 0.75)
		var s := rng.randf_range(0.003, 0.011)
		var ax := Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized()
		var own := rng.randf()
		for k in 3:
			var a := w + k * TAU / 3.0 + rng.randf() * 0.8
			_corner(Vector3(c.x + cos(a) * s, c.y + sin(a) * s, 0), Vector3(0, 0, 1), c, ax, own, 0.0, 3.0, s)

func _frame() -> PackedVector2Array:
	var e := 1.002
	return PackedVector2Array([Vector2(-aspect, -1) * e, Vector2(aspect, -1) * e, Vector2(aspect, 1) * e, Vector2(-aspect, 1) * e])

## The picture as fine splinters, long ones that point at the blow.
static func splinters(a: float) -> ArrayMesh:
	var G := PassageGlass.new(a, 7)
	# the net is laid in a plane of angle and distance, drawn out along the way to the blow; past half a turn it goes on
	# with the same points once more, so it closes without a seam
	var pts := PackedVector2Array()
	var bent := PackedVector2Array()
	for k in 1150:
		var r := pow(G.rng.randf(), 0.62) * (a + 0.35)
		var w := G.rng.randf_range(-PI, PI)
		for turn: float in [0.0, TAU, -TAU]:
			if absf(w + turn) < PI + 0.7:
				pts.append(Vector2(cos(w) * r, sin(w) * r))
				bent.append(Vector2((w + turn) * 2.2, log(r + 0.06) * 0.62))
	var frame := G._frame()
	var tri := Geometry2D.triangulate_delaunay(bent)
	for i in range(0, tri.size(), 3):
		var w := (bent[tri[i]].x + bent[tri[i + 1]].x + bent[tri[i + 2]].x) / 6.6
		if w >= -PI and w < PI:
			for cut in Geometry2D.intersect_polygons(PackedVector2Array([pts[tri[i]], pts[tri[i + 1]], pts[tri[i + 2]]]), frame):
				if cut.size() >= 3:
					G.pane(cut)
	G.dust(900)
	return G.mesh()
