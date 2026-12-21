class_name BossView
extends Node3D
## The bosses in the picture (K81 package 3): their painted figures at the resolution of the screen, their attacks as
## matter standing in the world (fire, embers, dust, light) instead of marks on the ground, the wall of a cauldron.
## Boss-Design B2/B3: an attack shows itself small and pale while it warns, then strong; only tower, gaze and mark keep
## a mark on the ground (K79 E5, WorldView draws them). Every block of an attack is drawn by its shape and its kind
## (Hazards), so a new boss gets its look from the same pieces. Reads the game logic, never changes it.

const FLAME := preload("res://shaders/boss_flame.gdshader")
const DUST := preload("res://shaders/boss_dust.gdshader")
const BED := preload("res://shaders/boss_bed.gdshader")
const ORB := preload("res://shaders/fx_orb.gdshader")
const BLOB := preload("res://shaders/blob.gdshader")
const STEP := 30.0                # spacing of the tongues on burning ground (world pixels)
const BEAM_LEAD := 1.2            # a beam shows itself only in the last 1.2 s of its warning (dragon3d_beam)
const FALL := 1.0                 # a meteor falls in the last second of its warning
const FALL_H := 560.0
const VIEW_PAD := 80.0
const DRAGON_BREATH := ["beam", "arc", "void", "volley", "bite"]
## The look of each kind of block: element (FxAbilities.EL_NAMES), body (how it stands in the world), size of its
## tongues. Kinds not named here burn in the element of their block.
const LOOKS := {
	"dragon_beam": {"el": 0, "body": "beam"}, "dragon_arc": {"el": 0, "body": "fire"}, "dragon_cone": {"el": 0, "body": "fire"},
	"dragon_meteor": {"el": 0, "body": "meteor"}, "dragon_meteor_ring": {"el": 0, "body": "fire"}, "dragon_magma": {"el": 0, "body": "magma"},
	"dragon_meteor_cell": {"el": 0, "body": "meteor"}, "dragon_burn_cell": {"el": 0, "body": "fire", "low": true},
	"dragon_slam": {"el": 4, "body": "earth"}, "dragon_vortex": {"el": 0, "body": "fire"}, "dragon_fire_ring": {"el": 0, "body": "fire"},
	"dragon_twister": {"el": 0, "body": "twister"}, "dragon_bite": {"el": -1, "body": "slash"}, "dragon_tail": {"el": -1, "body": "slash"},
}
const BONE := [Color(1.0, 0.97, 0.9), Color(0.93, 0.84, 0.67), Color(0.72, 0.62, 0.46), Color(0.3, 0.24, 0.18)]

## One kind of matter: its instances are written into one buffer each frame (transform, colour, custom).
class Layer:
	var node := MultiMeshInstance3D.new()
	var buf := PackedFloat32Array()
	var n := 0
	var cap := 0

	func _init(mat: Material, mesh: PrimitiveMesh, capacity: int) -> void:
		cap = capacity
		(mesh as PrimitiveMesh).material = mat
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = cap
		mm.visible_instance_count = 0
		node.multimesh = mm
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 80, 400))
		buf.resize(cap * 20)

	func begin() -> void:
		n = 0

	## An upright picture standing on p: w wide, h high (metres).
	func up(p: Vector3, w: float, h: float, col: Color, lean: float = 0.0, seed: float = 0.0, lick: float = 1.0) -> void:
		if n >= cap:
			return
		var o := n * 20
		buf[o] = w; buf[o + 1] = 0.0; buf[o + 2] = 0.0; buf[o + 3] = p.x
		buf[o + 4] = 0.0; buf[o + 5] = h; buf[o + 6] = 0.0; buf[o + 7] = p.y
		buf[o + 8] = 0.0; buf[o + 9] = 0.0; buf[o + 10] = w; buf[o + 11] = p.z
		buf[o + 12] = col.r; buf[o + 13] = col.g; buf[o + 14] = col.b; buf[o + 15] = col.a
		buf[o + 16] = lean; buf[o + 17] = seed; buf[o + 18] = lick; buf[o + 19] = 0.0
		n += 1

	## A flat piece on the ground at p: sx along angle a (radians, GameMaker's way round), sz across; kind goes to the
	## shader (boss_bed: 0 soft glow, 1 disc with an edge, 2 square cell with an edge).
	func flat(p: Vector3, sx: float, sz: float, a: float, col: Color, kind: float = 0.0) -> void:
		if n >= cap:
			return
		var o := n * 20
		var c := cos(a)
		var s := sin(a)
		buf[o] = c * sx; buf[o + 1] = 0.0; buf[o + 2] = s * sz; buf[o + 3] = p.x
		buf[o + 4] = 0.0; buf[o + 5] = 1.0; buf[o + 6] = 0.0; buf[o + 7] = p.y
		buf[o + 8] = -s * sx; buf[o + 9] = 0.0; buf[o + 10] = c * sz; buf[o + 11] = p.z
		buf[o + 12] = col.r; buf[o + 13] = col.g; buf[o + 14] = col.b; buf[o + 15] = col.a
		buf[o + 16] = kind; buf[o + 17] = 0.0; buf[o + 18] = 0.0; buf[o + 19] = 0.0
		n += 1

	func end() -> void:
		node.multimesh.buffer = buf
		node.multimesh.visible_instance_count = n

var sim: Sim
var world: WorldView
var figures := {}                 # boss id -> FigureBatch
var fire: Layer
var dust: Layer
var bed: Layer
var orbs: Layer
var blobs: Layer
var water: Layer                  # water, foam and mist (the hydra)
var crystals: Layer               # ice, thorns and stone chips
var hydra := HydraView.new()
var time := 0.0
var _view := Rect2()
var _ramps := {}

func setup(s: Sim, w: WorldView) -> void:
	sim = s
	world = w
	var noise: Texture2D = load("res://assets/fx/noise.png")
	fire = Layer.new(_mat(FLAME, "flame", noise, 2), QuadMesh.new(), 2600)
	var dust_mat := _mat(DUST, "puff", noise, 1)
	dust_mat.set_shader_parameter("grade", 0.0)
	dust = Layer.new(dust_mat, QuadMesh.new(), 700)
	var bed_mat := ShaderMaterial.new()
	bed_mat.shader = BED
	bed_mat.set_shader_parameter("noise_tex", noise)
	bed_mat.render_priority = -1
	var plane := PlaneMesh.new()
	plane.size = Vector2(1, 1)
	bed = Layer.new(bed_mat, plane, 900)
	var orb_mat := ShaderMaterial.new()
	orb_mat.shader = ORB
	orb_mat.set_shader_parameter("rim", 0.0)
	orb_mat.render_priority = 2
	orbs = Layer.new(orb_mat, QuadMesh.new(), 700)
	var blob_mat := ShaderMaterial.new()
	blob_mat.shader = BLOB
	blob_mat.render_priority = -2
	var plane2 := PlaneMesh.new()
	plane2.size = Vector2(1, 1)
	blobs = Layer.new(blob_mat, plane2, 8)
	var water_mat := _mat(DUST, "puff", noise, 1)
	water_mat.set_shader_parameter("grade", 0.0)
	water = Layer.new(water_mat, QuadMesh.new(), 2400)
	var crystal_mat := _mat(DUST, "shard", noise, 1)
	crystal_mat.set_shader_parameter("grade", 0.0)
	crystals = Layer.new(crystal_mat, QuadMesh.new(), 400)
	for L in [blobs, bed, dust, fire, orbs, water, crystals]:
		add_child(L.node)
	hydra.setup(self, s)
	add_child(hydra)

func _mat(shader: Shader, image: String, noise: Texture2D, priority: int) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("tex", load("res://assets/fx/%s.png" % image))
	m.set_shader_parameter("noise_tex", noise)
	m.render_priority = priority
	return m

func _figure(id: String) -> FigureBatch:
	if not figures.has(id):
		var f := FigureBatch.new()
		f.setup(id, 2, FigureBatch.PAINTED, 0.5)
		add_child(f)
		figures[id] = f
	return figures[id]

func ramp(el: int) -> Array:
	if not _ramps.has(el):
		_ramps[el] = BONE if el < 0 else AbilityData.ramp(el)
	return _ramps[el]

func update(dt: float) -> void:
	time += dt
	_view = U.view_rect(sim.hero.x, sim.hero.y, -VIEW_PAD)
	for L in [fire, dust, bed, orbs, blobs, water, crystals]:
		L.begin()
	for f in figures.values():
		f.begin()
	hydra.begin()
	for b in sim.bosses.list:
		_boss(b)
	for z in sim.hazards.list:
		# the hydra's blocks have no matter of their own: its bodies in hyd.fx are their picture
		if int(z["owner"]) != 0 and not (String(z["shape"]) in ["tower", "gaze", "mark"]) and not String(z["kind"]).begins_with("hydra_"):
			_matter(z)
	for L in [fire, dust, bed, orbs, blobs, water, crystals]:
		L.end()
	for f in figures.values():
		f.end()
	hydra.end()

## The target of the camera: the heroine, or while the hydra lives the point south of its pool.
func focus(p: Vector3, dt: float) -> Vector3:
	return hydra.focus(p, dt)

# ---------------------------------------------------------------- the figure

func _boss(b: Dictionary) -> void:
	var H := sim.horde
	var i := H.index_of(b["hid"])
	var def: BossDef = b["def"]
	if def.id == "hydra":
		hydra.draw(b)
		return
	var fig := _figure(def.id)
	var pose := _pose(b, fig)
	var flash := 0.0
	if i >= 0:
		flash = H.flash[i] * H.flash[i]
	var gh := world.ground_m(b["x"], b["y"]) * U.UNITS_PER_M
	var dissolve := clampf((float(b["death_t"]) - def.death * 0.55) / (def.death * 0.45), 0.0, 1.0) if b["dying"] else 0.0
	fig.add(U.to3(b["x"], b["y"], gh), pose, float(b["facing"]) < 0.0, flash, b["lift"], Color(1, 1, 1, 0), dissolve, false)
	var shrink := 1.0 - 0.5 * clampf(float(b["lift"]) / 150.0, 0.0, 1.0)
	blobs.flat(U.to3(b["x"], b["y"], gh + 1.0), def.radius * 2.6 / U.UNITS_PER_M * shrink, def.radius * 1.2 / U.UNITS_PER_M * shrink, 0.0, Color(1, 1, 1, 0.9 * shrink))
	# the breath gathers at its mouth while it warns
	if b["state"] == "windup" and def.id == "dragon" and String(b["cast_key"]) in DRAGON_BREATH:
		var q := clampf(float(b["attack_age"]) / maxf(0.05, float(b["warning"])), 0.0, 1.0)
		var el := 6 if b["cast_key"] in ["void", "volley"] else (-1 if b["cast_key"] == "bite" else 0)
		var R := ramp(el)
		var m: Vector2 = Vector2(float(b["x"]) + float(b["facing"]) * 139.5, b["y"])
		var p := U.fig3(m.x, m.y, 204.0 + float(b["lift"])) + Vector3(0, gh / U.UNITS_PER_M, 0)
		var c: Color = (R[1] as Color) * (1.5 + 2.0 * q)
		orbs.up(p, 0.25 + 0.9 * q, 0.25 + 0.9 * q, Color(c.r, c.g, c.b, 0.5 + 0.5 * q))
		for k in 5:
			var a := time * 3.0 + k * 1.2566
			var rr := (1.0 - fposmod(time * 1.4 + k * 0.2, 1.0)) * 70.0
			var pk := U.fig3(m.x + cos(a) * rr, m.y, 204.0 + float(b["lift"]) + sin(a) * rr * 0.6) + Vector3(0, gh / U.UNITS_PER_M, 0)
			orbs.up(pk, 0.12 + 0.12 * q, 0.12 + 0.12 * q, Color(c.r, c.g, c.b, 0.6 * q))
	if b["cage"] != null:
		_cage(b)

## The picture of the dragon for its state (dragon_animation): breath, the stomp, the flight, the change of phase.
func _pose(b: Dictionary, fig: FigureBatch) -> int:
	var A: Dictionary = fig.anims
	var st: String = b["state"]
	var key: String = b["cast_key"]
	var name := "idle"
	var k := int(time * 4.0)
	if b["dying"]:
		name = "death"
		k = int(float(b["death_t"]) / maxf(0.1, (b["def"] as BossDef).death) * 3.0)
		return int(A[name][0]) + clampi(k, 0, int(A[name][1]) - 1)
	if b["air"] or float(b["lift"]) > 20.0:
		name = "wingbeat"
		k = int(time * 8.0)
	elif st == "intro" or st == "transition":
		name = "phase"
		k = int(time * 5.0)
	elif st == "enrage":
		name = "channel"
		k = int(time * 6.0)
	elif st == "windup" or st == "active":
		var on := st == "active"
		match key:
			"beam", "arc", "void", "volley":
				name = String(b.get("pose", "breath")) if on else "charge"
				k = int(time * 10.0) if on else (1 if float(b["attack_age"]) > float(b["warning"]) * 0.5 else 0)
			"bite":
				name = "charge"
				k = 1 if on else 0
			"stomp", "slam", "tail":
				name = "stomp"
				k = 1 if on else 0
			"meteor", "vortex":
				name = "channel"
				k = int(time * 6.0)
			"wind":
				name = "wingbeat"
				k = int(time * (12.0 if on else 6.0))
			_:
				name = "summon"
				k = int(time * 6.0)
	elif b.get("walk", false):
		name = "walk"
		k = int(time * 6.0)
	if not A.has(name):
		name = "idle"
	var c: Array = A[name]
	return int(c[0]) + posmod(k, int(c[1]))

# ---------------------------------------------------------------- the matter of the attacks

## 0..1.4: how strong a block stands now. While it warns small and pale (0.1 to 0.4, rising in its last 0.2 s), at
## once strong when it fires (a single blow bursts and sinks), then it falls to embers.
func _heat(z: Dictionary) -> float:
	var age: float = z["age"]
	var warn: float = z["warning"]
	var act: float = z["active"]
	if age < warn:
		var q := age / maxf(0.001, warn)
		var h := 0.1 + 0.28 * q * q
		if warn - age < 0.2:
			h += (0.2 - (warn - age)) / 0.2 * 0.3
		return h
	if age < warn + act:
		var since := age - warn
		var h2 := lerpf(1.3, 0.7, since / maxf(0.001, act)) if z["hit_once"] else 0.92 + 0.08 * sin(time * 13.0 + float(z["id"]))
		return h2 + 0.35 * clampf(1.0 - since / 0.12, 0.0, 1.0)
	return 0.45 * clampf(1.0 - (age - warn - act) / Hazards.LINGER, 0.0, 1.0)

func _matter(z: Dictionary) -> void:
	var age: float = z["age"]
	var warn: float = z["warning"]
	if age < warn and (z["quiet"] or (z["lead"] >= 0.0 and warn - age > z["lead"])):
		return
	var look: Dictionary = LOOKS.get(z["kind"], {})
	var el: int = look.get("el", int(z["el"]))
	var body: String = look.get("body", "fire")
	var heat := _heat(z)
	match body:
		"beam":
			if age < warn - BEAM_LEAD:
				return
			_beam(z, el, heat)
		"meteor":
			_meteor(z, el, heat)
		"magma":
			_shape(z, el, heat, 1.0)
			if age >= warn:
				_pillar(z, el, heat)
		"earth":
			_earth(z, el, heat)
		"twister":
			_twister(z, el, heat)
		"slash":
			_slash(z, el, heat)
		_:
			_shape(z, el, heat, 0.55 if look.get("low", false) else 1.0)

## Colour of a tongue: pale and dim while it warns, white-hot to its body colour when it burns.
func _tongue_col(R: Array, heat: float, v: float) -> Color:
	var hot: Color = (R[3] as Color).lerp(R[2], 0.55 + 0.45 * v).lerp(R[1], maxf(0.0, v - 0.7) * 1.6)
	if heat < 0.45:
		var pale: Color = (R[3] as Color).lerp(R[2], 0.3 + v * 0.3)
		var k := 0.45 + 1.3 * heat
		return Color(pale.r * k, pale.g * k, pale.b * k, 0.25 + heat)
	var g := 0.75 + 0.55 * minf(heat, 1.4)
	return Color(hot.r * g, hot.g * g, hot.b * g, minf(1.0, heat + 0.1))

## Tongues inside a burning field are dimmer than those at its edge: the edge reads, the middle does not glare.
static func _fill_col(c: Color) -> Color:
	return Color(c.r * 0.68, c.g * 0.68, c.b * 0.68, c.a * 0.8)

## The glow beneath a burning circle (kind 1) or board cell (kind 2), half its size: soft while it warns or dies down,
## with the bright rim of its edge while it strikes.
func _bed(x: float, y: float, half: float, a: float, soft: Color, heat: float, R: Array, kind: float) -> void:
	if not _view.has_point(Vector2(x, y)):
		return
	if heat < 0.45:
		bed.flat(_ground(x, y, 1.0), half * 2.3 / U.UNITS_PER_M, half * 2.3 / U.UNITS_PER_M, a, soft)
		return
	var c: Color = (R[2] as Color).lerp(R[3], 0.15) * (0.6 + 0.5 * minf(heat, 1.2))
	c.a = 0.85
	var size := half * 2.0 * 1.12 / U.UNITS_PER_M
	bed.flat(_ground(x, y, 1.0), size, size, a, c, kind)

func _ground(x: float, y: float, up_px: float = 0.0) -> Vector3:
	return U.to3(x, y, world.ground_m(x, y) * U.UNITS_PER_M + up_px)

## One tongue of fire at a ground point; size in world pixels (height as drawn on a figure).
func _flame(x: float, y: float, w: float, h: float, col: Color, seed: float) -> void:
	if not _view.has_point(Vector2(x, y)):
		return
	var s2 := fposmod(seed * 7.13, 1.0)
	fire.up(_ground(x, y), w * (0.65 + 0.7 * s2) / U.UNITS_PER_M, h * (0.55 + 0.8 * seed) * U.K_UP / U.UNITS_PER_M, _veil(x, y, col), (s2 - 0.5) * 0.5, seed, 1.0)

## Fire standing just in front of the heroine is thinned, so she stays readable inside a burning field (Leitbild).
func _veil(x: float, y: float, col: Color) -> Color:
	var dy := y - sim.hero.y
	if dy < -20.0 or dy > 150.0:
		return col
	var dx := absf(x - sim.hero.x)
	if dx > 70.0:
		return col
	var k := 0.3 + 0.7 * maxf(clampf((dx - 25.0) / 45.0, 0.0, 1.0), clampf((dy - 90.0) / 60.0, 0.0, 1.0))
	return Color(col.r * k, col.g * k, col.b * k, col.a * k)

static func _h(a: float, b: float = 0.0) -> float:
	var v := sin(a * 12.9898 + b * 78.233) * 43758.5453
	return v - floorf(v)

## The ground a block takes, burning: tongues over its shape (circle, ring, cone, line, board), a glow beneath.
func _shape(z: Dictionary, el: int, heat: float, tall: float) -> void:
	var R := ramp(el)
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	var r: float = z["r"]
	var id: float = z["id"]
	var th := 44.0 * tall * (0.25 + 0.75 * minf(heat, 1.3))
	var tw := 30.0 * (0.7 + 0.3 * minf(heat, 1.0))
	var bed_col: Color = (R[2] as Color) * (0.25 + 0.9 * minf(heat, 1.2))
	bed_col.a = 0.18 + 0.35 * minf(heat, 1.0)
	match String(z["shape"]):
		"circle", "mark":
			# tongues stand close along its edge, thinner inside, so the fire ends where the blow ends
			var n := clampi(int(PI * r * r / (STEP * STEP) * 0.55), 2, 50)
			for k in n:
				var rr := r * 0.82 * sqrt((k + 0.5) / n)
				var a := k * 2.39996 + id
				var s := _h(id, k)
				_flame(x + cos(a) * rr, y - sin(a) * rr, tw, th * (0.6 + 0.6 * s), _fill_col(_tongue_col(R, heat, s)), s)
			var nr := clampi(int(TAU * r / 24.0), 8, 80)
			for k in nr:
				var a := (k + 0.5) / nr * TAU + id
				var s := _h(id + 3.0, k)
				_flame(x + cos(a) * r * 0.93, y - sin(a) * r * 0.93, tw * 0.8, th * (0.45 + 0.4 * s), _tongue_col(R, heat, s), s)
			_bed(x, y, r, 0.0, bed_col, heat, R, 1.0)
		"ring":
			var outer: float = z["r"]
			var inner: float = z["inner"]
			var band := maxf(8.0, outer - inner)
			var rows := maxi(1, int(roundf(band / STEP)))
			var widest := maxf(outer, maxf(float(z["grow_from"]), float(z["grow_to"])))
			var nt := clampi(int(TAU * widest / STEP), 10, 160)
			var gap: float = z["gap_w"]
			var ga := Hazards.gap_angle(z)
			for row in rows:
				var rr := inner + band * (row + 0.5) / rows
				for k in nt:
					var a := (k + 0.5 * row) / nt * TAU + id * 0.37
					if gap > 0.0 and absf(U.adiff(rad_to_deg(a), ga)) < gap * 0.5:
						continue
					var px := x + cos(a) * rr
					var py := y - sin(a) * rr
					if not _view.has_point(Vector2(px, py)):
						continue
					var s := _h(id + row, k)
					fire.up(_ground(px, py), tw / U.UNITS_PER_M, th * (0.6 + 0.6 * s) * U.K_UP / U.UNITS_PER_M, _veil(px, py, _tongue_col(R, heat, s)), (s - 0.5) * 0.25, s, 1.0)
					if k % 3 == 0 and row == int(rows / 2.0):
						bed.flat(_ground(px, py, 1.0), band * 1.6 / U.UNITS_PER_M, band * 1.6 / U.UNITS_PER_M, 0.0, bed_col)
		"cone":
			var span: float = z["span"]
			var area := r * r * deg_to_rad(span) * 0.5
			var n2 := clampi(int(area / (STEP * STEP)), 4, 170)
			for k in n2:
				var rr := r * sqrt((k + 0.5) / n2)
				var a2: float = float(z["angle"]) + (fposmod(k * 0.618034 + id * 0.1, 1.0) - 0.5) * span
				var s := _h(id, k)
				var px := x + U.ldx(rr, a2)
				var py := y + U.ldy(rr, a2)
				_flame(px, py, tw, th * (0.6 + 0.6 * s), _tongue_col(R, heat, s), s)
				if k % 4 == 0 and _view.has_point(Vector2(px, py)):
					bed.flat(_ground(px, py, 1.0), 90.0 / U.UNITS_PER_M, 90.0 / U.UNITS_PER_M, 0.0, bed_col)
		"line", "area":
			var len: float = r if z["shape"] == "line" else r * 2.0
			var a3: float = z["angle"]
			var sx := x if z["shape"] == "line" else x - U.ldx(r, a3)
			var sy := y if z["shape"] == "line" else y - U.ldy(r, a3)
			var w: float = z["width"]
			var rows2 := maxi(1, int(roundf(w / STEP)))
			var nl := mini(int(minf(len, 1500.0) / STEP), 90)
			for k in int(nl / 3.0):
				var t2 := (k * 3.0 + 1.5) * STEP
				var bp := Vector2(sx + U.ldx(t2, a3), sy + U.ldy(t2, a3))
				if _view.has_point(bp):
					bed.flat(_ground(bp.x, bp.y, 1.0), STEP * 4.0 / U.UNITS_PER_M, (w + 60.0) / U.UNITS_PER_M, deg_to_rad(a3), bed_col)
			for row in rows2:
				var off := (row + 0.5) / rows2 * w - w * 0.5
				for k in nl:
					var t := (k + 0.5 * (row % 2)) * STEP
					var s := _h(id + row, k)
					_flame(sx + U.ldx(t, a3) + U.ldx(off, a3 + 90.0), sy + U.ldy(t, a3) + U.ldy(off, a3 + 90.0), tw, th * (0.6 + 0.6 * s), _tongue_col(R, heat, s), s)
		"board":
			var cell: float = z["r"]
			var B: Rect2 = z["bounds"]
			var V := _view.intersection(B)
			for cx in range(int(floorf(V.position.x / cell)), int(ceilf(V.end.x / cell))):
				for cy in range(int(floorf(V.position.y / cell)), int(ceilf(V.end.y / cell))):
					if posmod(cx + cy, 2) != int(z["parity"]):
						continue
					# a few tongues in the cell, kept off its border, and the cell's glow with its edge
					for k in 4:
						var s := _h(cx * 31 + cy, k + id)
						var px := (cx + 0.22 + 0.56 * _h(cx + k, cy)) * cell
						var py := (cy + 0.22 + 0.56 * _h(cy + k, cx)) * cell
						_flame(px, py + Hazards.FEET, tw, th * (0.5 + 0.5 * s), _fill_col(_tongue_col(R, heat, s)), s)
					var mid := Vector2((cx + 0.5) * cell, (cy + 0.5) * cell + Hazards.FEET)
					_bed(mid.x, mid.y, cell * 0.5, 0.0, bed_col, heat, R, 2.0)

## The beam: a stream from its mouth down to the ground, then a burning lane along its angle.
func _beam(z: Dictionary, el: int, heat: float) -> void:
	var R := ramp(el)
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	var a: float = z["angle"]
	var age: float = z["age"]
	var warn: float = z["warning"]
	if age < warn:
		# embers gather along its first lane
		var q := 1.0 - (warn - age) / BEAM_LEAD
		var n := int(22.0 * q)
		for k in n:
			var t := (k + 0.5) * 34.0
			var s := _h(float(z["id"]), k)
			_flame(x + U.ldx(t, a), y + U.ldy(t, a), 18.0, 10.0 + 14.0 * q * s, _tongue_col(R, 0.2 + 0.2 * q, s), s)
		return
	_shape(z, el, heat, 1.1)
	var b: Dictionary = sim.bosses.by_hid(int(z["owner"]))
	var mh := 204.0 + (float(b.get("lift", 0.0)) if not b.is_empty() else 0.0)
	# the stream flows out along the beam: soft glows of unequal size and place, moving away from the mouth, so it
	# reads as one pouring stream and not as a row of beads; its few hot cores only near the mouth
	var core: Color = (R[1] as Color) * (1.4 * minf(heat, 1.2))
	var glow: Color = (R[2] as Color) * (1.2 * minf(heat, 1.2))
	var id: float = z["id"]
	for k in 40:
		var s := _h(id + 11.0, k)
		var t := fposmod(k * 26.0 + s * 18.0 + time * 520.0, 1040.0)
		var drop := clampf(t / 240.0, 0.0, 1.0)
		var hh := lerpf(mh, 26.0, drop * drop * (3.0 - 2.0 * drop)) + (s - 0.5) * 22.0
		var side := (_h(id + 5.0, k) - 0.5) * 26.0
		var px := x + U.ldx(t, a) + U.ldx(side, a + 90.0)
		var py := y + U.ldy(t, a) + U.ldy(side, a + 90.0)
		if not _view.has_point(Vector2(px, py)):
			continue
		var p := U.fig3(px, py, hh) + Vector3(0, world.ground_m(px, py), 0)
		var sz := (0.55 + 0.6 * s) * (1.0 - 0.35 * drop)
		var fade := clampf(1.0 - (t - 760.0) / 280.0, 0.0, 1.0)
		orbs.up(p, sz, sz, Color(glow.r, glow.g, glow.b, (0.22 + 0.2 * s) * fade))
		if t < 200.0 and s > 0.55:
			orbs.up(p, sz * 0.45, sz * 0.45, Color(core.r, core.g, core.b, 0.7))

## A meteor: it falls in the last second of its warning onto embers that gather, then the ground burns.
func _meteor(z: Dictionary, el: int, heat: float) -> void:
	var R := ramp(el)
	var age: float = z["age"]
	var warn: float = z["warning"]
	_shape(z, el, heat, 1.0)
	if age < warn and warn - age < FALL:
		var x: float = z["x"]
		var y: float = float(z["y"]) + Hazards.FEET
		if z["shape"] == "board":
			return                             # the cells of a board flare up without a rock each
		var q := 1.0 - (warn - age) / FALL
		var head: Color = (R[0] as Color) * 3.2
		var tail: Color = (R[1] as Color) * 2.0
		for k in 6:
			var qq := maxf(0.0, q - k * 0.05)
			var hh := pow(1.0 - qq, 1.6) * FALL_H
			var px := x - (1.0 - qq) * 260.0
			var py := y - (1.0 - qq) * 120.0
			var p := U.fig3(px, py, hh) + Vector3(0, world.ground_m(x, y), 0)
			if k == 0:
				orbs.up(p, 1.3, 1.3, Color(head.r, head.g, head.b, 1.0))
			else:
				orbs.up(p, 1.0 - k * 0.13, 1.0 - k * 0.13, Color(tail.r, tail.g, tail.b, 0.55 - k * 0.07))

## The pillar of an eruption: tall tongues in its middle while it fires.
func _pillar(z: Dictionary, el: int, heat: float) -> void:
	var R := ramp(el)
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	var r: float = float(z["r"]) * 0.4
	for k in 9:
		var rr := r * sqrt((k + 0.5) / 9.0)
		var a := k * 2.39996
		var s := _h(float(z["id"]) + 7.0, k)
		_flame(x + cos(a) * rr, y - sin(a) * rr, 36.0, (62.0 + 40.0 * s) * minf(heat, 1.1), _tongue_col(R, minf(heat, 1.0), s), s)

## The ground wave of a slam: dust and soil thrown up along its band.
func _earth(z: Dictionary, el: int, heat: float) -> void:
	var R := ramp(el)
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	var age: float = z["age"]
	var warn: float = z["warning"]
	var id: float = z["id"]
	if age < warn:
		var q := age / maxf(0.001, warn)
		for k in 8:                                  # dust stirs at its feet
			var a := k * 0.785 + time * 0.6
			var s := _h(id, k)
			var px := x + cos(a) * (50.0 + 20.0 * s)
			var py := y - sin(a) * (30.0 + 14.0 * s)
			if _view.has_point(Vector2(px, py)):
				var c: Color = (R[3] as Color).lerp(R[2], 0.4)
				dust.up(_ground(px, py), (30.0 + 20.0 * q) / U.UNITS_PER_M, (20.0 + 30.0 * q) * U.K_UP / U.UNITS_PER_M, Color(c.r, c.g, c.b, 0.25 + 0.3 * q), 0.0, s, 0.3)
		return
	var rr: float = maxf(20.0, float(z["r"]) - 20.0)
	var nt := clampi(int(TAU * rr / 26.0), 10, 90)
	var fade := minf(heat, 1.0)
	for k in nt:
		var a := (k + 0.5) / nt * TAU + id
		var px := x + cos(a) * rr
		var py := y - sin(a) * rr
		if not _view.has_point(Vector2(px, py)):
			continue
		var s := _h(id, k)
		var c: Color = (R[3] as Color).lerp(R[2], 0.35 + 0.4 * s)
		dust.up(_ground(px, py), (44.0 + 24.0 * s) / U.UNITS_PER_M, (40.0 + 46.0 * s) * fade * U.K_UP / U.UNITS_PER_M, Color(c.r, c.g, c.b, 0.75 * fade), (s - 0.5) * 0.5, s, 0.35)
		if k % 2 == 0:
			var lit: Color = (R[1] as Color) * (1.2 + 1.0 * fade)
			fire.up(_ground(px, py), 16.0 / U.UNITS_PER_M, (14.0 + 16.0 * s) * fade * U.K_UP / U.UNITS_PER_M, Color(lit.r, lit.g, lit.b, 0.6 * fade), 0.0, s, 0.5)

## A fire tornado: tongues turn upward round its column; while it forms, a low swirl.
func _twister(z: Dictionary, el: int, heat: float) -> void:
	var R := ramp(el)
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	if not _view.has_point(Vector2(x, y)):
		return
	var forming: bool = z["age"] < z["warning"]
	var levels := 5 if forming else 15
	var gh := world.ground_m(x, y)
	for j in levels:
		var rad := 10.0 + j * (1.6 if forming else 2.6)
		for side in 2:
			var a := time * 7.0 + j * 0.7 + side * PI + float(z["id"])
			var px := x + cos(a) * rad
			var depth := sin(a) * rad * 0.4
			var p := U.fig3(px, y + depth, j * 15.0) + Vector3(0, gh, 0)
			var s := _h(float(z["id"]) + j, side)
			fire.up(p, (22.0 + j * 1.6) / U.UNITS_PER_M, (34.0 + j * 1.5) * U.K_UP / U.UNITS_PER_M, _tongue_col(R, heat if not forming else 0.25, s), cos(a) * 0.35, s, 1.0)
	var bc: Color = (R[2] as Color) * (0.4 + 0.8 * minf(heat, 1.0))
	bed.flat(_ground(x, y, 1.0), 120.0 / U.UNITS_PER_M, 120.0 / U.UNITS_PER_M, 0.0, Color(bc.r, bc.g, bc.b, 0.4))

## Bite and tail: dust gathers in the fan, then a pale slash runs across it.
func _slash(z: Dictionary, el: int, heat: float) -> void:
	var R := ramp(el)
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	var r: float = z["r"]
	var span: float = z["span"]
	var a0: float = float(z["angle"]) - span * 0.5
	var age: float = z["age"]
	var warn: float = z["warning"]
	if age < warn:
		var q := age / maxf(0.001, warn)
		for k in 9:
			var a := a0 + span * (k + 0.5) / 9.0
			var s := _h(float(z["id"]), k)
			var px := x + U.ldx(r * (0.55 + 0.35 * s), a)
			var py := y + U.ldy(r * (0.55 + 0.35 * s), a)
			if _view.has_point(Vector2(px, py)):
				var c: Color = R[2]
				dust.up(_ground(px, py), 26.0 / U.UNITS_PER_M, (12.0 + 18.0 * q) * U.K_UP / U.UNITS_PER_M, Color(c.r, c.g, c.b, 0.2 + 0.35 * q), 0.0, s, 0.3)
		return
	var p := clampf((age - warn) / maxf(0.001, float(z["active"])), 0.0, 1.0)
	var lit: Color = (R[0] as Color) * (2.2 * minf(heat, 1.2))
	for k in 16:
		var f := (k + 0.5) / 16.0
		if f > p + 0.15:
			break
		var a := a0 + span * f
		var px := x + U.ldx(r * 0.85, a)
		var py := y + U.ldy(r * 0.85, a)
		var hp := U.fig3(px, py, 40.0) + Vector3(0, world.ground_m(px, py), 0)
		orbs.up(hp, 0.7, 0.7, Color(lit.r, lit.g, lit.b, clampf(1.0 - (p - f) * 2.0, 0.0, 1.0)))

## The wall of a cauldron: fire stands along its circle as high as it has risen; touching it burns.
func _cage(b: Dictionary) -> void:
	var A: Dictionary = b["cage"]
	var rise := Bosses.cage_rise(b)
	if rise <= 0.0:
		return
	var R := ramp(0)
	var r := Bosses.cage_radius(b)
	var x: float = A["x"]
	var y: float = A["y"]
	var lethal: bool = A["lethal"]
	var nt := clampi(int(TAU * r / 15.0), 40, 260)
	var bc: Color = (R[2] as Color) * (0.9 if not lethal else 1.6)
	for k in nt:
		var a := (k + 0.5) / nt * TAU
		var px := x + cos(a) * r
		var py := y - sin(a) * r
		if not _view.has_point(Vector2(px, py)):
			continue
		var s := _h(k, 3.0)
		var h := (70.0 + 50.0 * s) * rise * (1.25 if lethal else 1.0)
		fire.up(_ground(px, py), 30.0 / U.UNITS_PER_M, h * U.K_UP / U.UNITS_PER_M, _tongue_col(R, 1.0, s), (s - 0.5) * 0.2, s, 1.0)
		if k % 3 == 0:
			bed.flat(_ground(px, py, 1.0), 70.0 / U.UNITS_PER_M, 70.0 / U.UNITS_PER_M, 0.0, Color(bc.r, bc.g, bc.b, 0.45 * rise))
