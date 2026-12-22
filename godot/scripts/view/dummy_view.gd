class_name DummyView
extends Node3D
## The training dummy of the test room (troom_dummy_draw): a straw puppet on a post with a red target on its chest and
## its arms out on a cross bar. It sways when hit, flashes white, and shows the state an element left on it like every
## enemy (user 05.12.2026). Built from plain shapes in the sizes of the GameMaker picture (pixels times U.K_UP / 48).

const POST := Color8(92, 62, 36)
const ARMS := Color8(120, 82, 46)
const STRAW := Color8(196, 164, 92)
const BAND := Color8(150, 118, 60)
const HEAD := Color8(206, 176, 104)
const TARGET := Color8(190, 40, 36)
const LEGS := Color8(120, 90, 50)

var sim: Sim
var world: WorldView
var upper := Node3D.new()         # everything above the post sways together
var parts: Array = []             # [StandardMaterial3D, base colour]
var shadow := MeshInstance3D.new()
var time := 0.0

func setup(s: Sim, w: WorldView) -> void:
	sim = s
	world = w
	add_child(upper)
	_part(self, _cyl(0.045, 1.5), Vector3(0, 0.75, 0), Vector3.ZERO, POST)                     # post
	_part(self, _box(Vector3(0.56, 0.07, 0.09)), Vector3(0, 0.035, 0), Vector3.ZERO, POST)      # its foot, a cross
	_part(self, _box(Vector3(0.09, 0.07, 0.56)), Vector3(0, 0.035, 0), Vector3.ZERO, POST)
	_part(upper, _box(Vector3(0.95, 0.09, 0.09)), Vector3(0, 1.28, -0.02), Vector3.ZERO, ARMS)   # the cross bar of the arms
	var body := SphereMesh.new()
	body.radius = 0.5
	body.height = 1.0
	var b := _part(upper, body, Vector3(0, 1.08, 0), Vector3.ZERO, STRAW)                         # the straw body
	b.scale = Vector3(0.58, 0.94, 0.44)
	var band := TorusMesh.new()                                                                    # a cord round its waist
	band.inner_radius = 0.24
	band.outer_radius = 0.29
	var bd := _part(upper, band, Vector3(0, 0.84, 0), Vector3.ZERO, BAND)
	bd.scale = Vector3(1.0, 0.6, 0.76)
	var head := SphereMesh.new()
	head.radius = 0.18
	head.height = 0.36
	_part(upper, head, Vector3(0, 1.83, 0), Vector3.ZERO, HEAD)
	var ring := TorusMesh.new()                                                                    # the target on its chest
	ring.inner_radius = 0.1
	ring.outer_radius = 0.15
	_part(upper, ring, Vector3(0, 1.12, 0.2), Vector3(PI * 0.5, 0, 0), TARGET)
	_part(upper, _cyl(0.055, 0.03), Vector3(0, 1.12, 0.215), Vector3(PI * 0.5, 0, 0), TARGET)
	for sx in [-1.0, 1.0]:                                                                         # straw that hangs out below
		_part(upper, _cyl(0.025, 0.26), Vector3(sx * 0.15, 0.6, 0.02), Vector3(0, 0, sx * 0.55), LEGS)
	var sm := PlaneMesh.new()
	sm.size = Vector2(0.9, 0.5)
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var g := Gradient.new()                                                                        # a soft dark blob under it
	g.set_color(0, Color(0, 0, 0, 0.42))
	g.set_color(1, Color(0, 0, 0, 0.0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	smat.albedo_texture = gt
	sm.material = smat
	shadow.mesh = sm
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shadow)
	visible = false

func _cyl(r: float, h: float) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = r
	m.bottom_radius = r
	m.height = h
	m.radial_segments = 12
	return m

func _box(size: Vector3) -> BoxMesh:
	var m := BoxMesh.new()
	m.size = size
	return m

func _part(parent: Node3D, mesh: Mesh, at: Vector3, rot: Vector3, col: Color) -> MeshInstance3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = 1.0
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = at
	mi.rotation = rot
	parent.add_child(mi)
	parts.append([mat, col])
	return mi

## Every frame: at its post, swaying after a hit, its colours with the state on it and the flash of a hit.
func update(dt: float) -> void:
	time += dt
	var R: TestRoom = sim.room
	var i := R.dummy_index(sim) if R != null else -1
	visible = i >= 0
	if i < 0:
		return
	var H := sim.horde
	var x := H.x[i]
	var y := H.y[i]
	position = U.to3(x, y, sim.map.floor_h(x, y))
	shadow.position = Vector3(0, 0.02, 0)
	var k := clampf(R.hit / TestRoom.SWAY, 0.0, 1.0)
	var w := sin(time * 25.0) * k
	upper.position.x = w * 0.05
	upper.rotation.z = w * 0.06
	var tint := Color(1, 1, 1)
	if H.rx_el[i] >= 0 and H.rx_until[i] > sim.time:
		var c: Color = world._rx_tint(H.rx_el[i])
		tint = Color(1, 1, 1).lerp(Color(c.r, c.g, c.b), 0.75 + 0.25 * sin(time * 5.0))
	elif H.burn_time[i] > 0.0:
		tint = Color(1.25, 0.9, 0.7)
	elif H.slow_time[i] > 0.0:
		tint = Color(0.8, 0.96, 1.22)
	elif H.shock_time[i] > 0.0 and int(time * 30.0) % 3 == 0:
		tint = Color(1.3, 1.22, 0.8)
	var f := H.flash[i] * H.flash[i]
	for p in parts:
		var base: Color = p[1]
		var c := Color(minf(1.0, base.r * tint.r), minf(1.0, base.g * tint.g), minf(1.0, base.b * tint.b))
		(p[0] as StandardMaterial3D).albedo_color = c.lerp(Color.WHITE, f * 0.35)
