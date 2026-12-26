class_name BossView
extends Node3D
## The bosses in the picture (K81 package 3): their painted figures at the resolution of the screen, what they wear and
## carry round them, their brood, and the creatures at the edge of the field. The matter of their attacks is BossCraft's
## (fx/boss_craft.gd with one picture for each boss, Boss-Design E6). Reads the game logic, never changes it.

const FLAME := preload("res://shaders/boss_flame.gdshader")
const TWINS := preload("res://scripts/sim/bosses/boss_twins.gd")
const COURT := preload("res://scripts/sim/bosses/boss_court.gd")
const MINI := preload("res://scripts/sim/bosses/boss_mini.gd")
const DUST := preload("res://shaders/boss_dust.gdshader")
const CRYSTAL := preload("res://shaders/boss_crystal.gdshader")
const ORB := preload("res://shaders/fx_orb.gdshader")
const STRAND := preload("res://shaders/fx_strand.gdshader")
const BLOB := preload("res://shaders/blob.gdshader")
const VIEW_PAD := 80.0
## Colours that are no element of the abilities (BossView only): poison, mud, silk.
const SWAMP := 10
const MUD := 11
const SILK := 14                  # ivory silk with lilac shadows, the colours of the painted queen
const OWN_RAMPS := {
	SWAMP: [Color(0.9, 1.0, 0.62), Color(0.62, 0.9, 0.26), Color(0.34, 0.6, 0.14), Color(0.12, 0.22, 0.07)],
	MUD: [Color(0.82, 0.72, 0.52), Color(0.58, 0.47, 0.3), Color(0.38, 0.29, 0.17), Color(0.17, 0.12, 0.07)],
	SILK: [Color(1.0, 0.97, 0.93), Color(0.94, 0.86, 0.9), Color(0.7, 0.58, 0.74), Color(0.34, 0.22, 0.38)],
}
## The colour of a miniboss's runes: where the shots of its fans gather.
const MINI_RUNE := {"sentinel": Color(0.45, 1.0, 0.92), "warden": Color(0.78, 0.5, 1.0), "thornkeeper": Color(1.0, 0.6, 0.34)}
const COCOON_H := 56.0            # the middle of a hanging cocoon over the ground: its tip just above the threads it holds
const PART_HALF := 38.0           # the painted cocoon reaches 38 art pixels above and below its middle
const BOSS_FLASH := 0.1           # hit flash of a boss: struck all the time it would stay white
const COURT_FLASH := 0.16         # strength of the hit flash of a court boss
const BETWEEN := 0.09             # COURT_BETWEEN: a painted transition shows this long after a change of pose
const HOVER := {"glass": 14.0, "grave": 10.0, "ash": 6.0, "masks": 6.0}   # a court boss that floats: art pixels over its shadow (court_draw_actor), it bobs 4 more
const RING_H := 75.0              # the middle of the Grabastronom's broken globe over his lowest point (court_draw_actor)
## The painted shots of a family: [pieces, piece, size, light, turn in degrees a second (0: its point along its flight)].
const PAINTED_SHOTS := {Shots.FAM_GLASS: ["glass_parts", 3, 0.75, 1.2, 0.0], Shots.FAM_STAR: ["grave_parts", 2, 0.5, 1.2, 240.0],
	Shots.FAM_ROSE: ["ash_parts", 2, 0.8, 1.1, 200.0]}
const ASH_DANCE := 14.0           # her eight painted pictures are danced through at 14 a second while she steps (court_paint_frame)
const BEHIND := preload("res://shaders/figure_behind.gdshader")   # never over the heroine
## How a figure is drawn: its shader and the drawn size of one image pixel (painted figures 0.5). The behemoth and the
## witches are models with their own eight directions and hard pixels (tests/tools/godot/figures3d). A third value caps
## the light on the figure, so it keeps its colours between the lamps of the temple. A fourth: it flies in front of the heroine and gives way to her (BEHIND).
const FIGURE := {"behemoth": [true, 0.5, 0.65], "astralfire": [true, 0.5, 0.75, true], "astralice": [true, 0.5, 0.75, true]}
## Painted figures with four poses and no transitions between them.
const PLAIN_POSES: Array[String] = ["grave", "masks"]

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
	## shader.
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

	## A strand from a to b (metres), t thick, halo 0 a sharp line, 1 a soft glow (fx_strand turns it to the camera).
	func seg(a: Vector3, b: Vector3, t: float, col: Color, halo: float = 0.0) -> void:
		if n >= cap:
			return
		var o := n * 20
		var d := b - a
		var m := (a + b) * 0.5
		var s := Vector3(-d.z, 0.0, d.x).normalized() * t if absf(d.x) + absf(d.z) > 1e-5 else Vector3(t, 0.0, 0.0)
		buf[o] = d.x; buf[o + 1] = 0.0; buf[o + 2] = s.x; buf[o + 3] = m.x
		buf[o + 4] = d.y; buf[o + 5] = t; buf[o + 6] = s.y; buf[o + 7] = m.y
		buf[o + 8] = d.z; buf[o + 9] = 0.0; buf[o + 10] = s.z; buf[o + 11] = m.z
		buf[o + 12] = col.r; buf[o + 13] = col.g; buf[o + 14] = col.b; buf[o + 15] = col.a
		buf[o + 16] = halo; buf[o + 17] = 0.0; buf[o + 18] = 0.0; buf[o + 19] = 0.0
		n += 1

	## A strand that rises like a figure from the foot p (metres): from a to b art pixels up the screen, t art pixels thick.
	func rise(p: Vector3, a: float, b: float, t: float, col: Color, halo: float = 0.0) -> void:
		if n >= cap:
			return
		var o := n * 20
		buf[o] = 1.0; buf[o + 1] = 0.0; buf[o + 2] = 0.0; buf[o + 3] = p.x
		buf[o + 4] = 0.0; buf[o + 5] = t; buf[o + 6] = 0.0; buf[o + 7] = p.y
		buf[o + 8] = 0.0; buf[o + 9] = 0.0; buf[o + 10] = 1.0; buf[o + 11] = p.z
		buf[o + 12] = col.r; buf[o + 13] = col.g; buf[o + 14] = col.b; buf[o + 15] = col.a
		buf[o + 16] = halo; buf[o + 17] = 1.0; buf[o + 18] = a; buf[o + 19] = b
		n += 1

	func end() -> void:
		if n > 0:
			node.multimesh.buffer = buf
		if node.multimesh.visible_instance_count != n:
			node.multimesh.visible_instance_count = n

var sim: Sim
var world: WorldView
var watchers: FigureBatch
var figures := {}                 # boss id -> FigureBatch
var dragons := {}                 # hid -> DragonFigure
var fire: Layer
var dust: Layer
var orbs: Layer
var blobs: Layer
var water: Layer                  # water, foam and mist (the hydra)
var crystals: Layer               # ice, thorns and stone chips
var strands: Layer                # threads and other thin lines in the air (fx_strand)
var hydra := HydraView.new()
var regalia := FxShapes.new()     # what each miniboss wears, so that the three are told apart by their shape
var _worn := {}                   # "hid:n" -> the node
var time := 0.0
var _dt := 0.0
var _view := Rect2()
var _ramps := {}
var _poses := {}                  # hid -> [pose, since, transition or -1] of a painted court boss (court_paint_frame)

func setup(s: Sim, w: WorldView) -> void:
	sim = s
	world = w
	var noise: Texture2D = load("res://assets/fx/noise.png")
	fire = Layer.new(_mat(FLAME, "matter/flame", noise, 2), QuadMesh.new(), 2600)
	(fire.node.multimesh.mesh as QuadMesh).material.set_shader_parameter("play", 0.45)
	dust = Layer.new(_dust_mat(noise), QuadMesh.new(), 700)
	var orb_mat := ShaderMaterial.new()
	orb_mat.shader = ORB
	orb_mat.set_shader_parameter("rim", 0.0)
	orb_mat.render_priority = 2
	orbs = Layer.new(orb_mat, QuadMesh.new(), 3000)
	var blob_mat := ShaderMaterial.new()
	blob_mat.shader = BLOB
	blob_mat.render_priority = -2
	var plane2 := PlaneMesh.new()
	plane2.size = Vector2(1, 1)
	blobs = Layer.new(blob_mat, plane2, 400)
	water = Layer.new(_dust_mat(noise), QuadMesh.new(), 2400)
	crystals = Layer.new(_mat(CRYSTAL, "shard", noise, 1), QuadMesh.new(), 2000)
	var strand_mat := ShaderMaterial.new()
	strand_mat.shader = STRAND
	strand_mat.set_shader_parameter("behind_hero", true)
	strand_mat.render_priority = 2
	strands = Layer.new(strand_mat, QuadMesh.new(), 4000)
	for L in [blobs, dust, fire, orbs, water, crystals, strands]:
		add_child(L.node)
	hydra.setup(self, s)
	add_child(hydra)
	regalia.setup(self)

## The clouds of dust and foam: they roll in themselves, bodies among them keep the still picture.
func _dust_mat(noise: Texture2D) -> ShaderMaterial:
	var m := _mat(DUST, "matter/cloud", noise, 1)
	m.set_shader_parameter("still_tex", load("res://assets/fx/puff.png"))
	m.set_shader_parameter("play", 0.5)
	return m

func _mat(shader: Shader, image: String, noise: Texture2D, priority: int) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("tex", load("res://assets/fx/%s.png" % image))
	m.set_shader_parameter("noise_tex", noise)
	m.render_priority = priority
	return m

## The creatures at the edge of the field (BossOnslaught): a beast of the horde, grown large. While it gathers its
## power it rises, flames climb round it and the light in it swells; when it shoots it strikes forward.
func _watch(z: Dictionary) -> void:
	var m := BossMatter.of(z["mat"])
	var lit: Color = BossMatter.FLAME[m]
	var R := [BossMatter.PALE[m], lit.lightened(0.2), lit, lit.darkened(0.6)]
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	var age: float = z["age"]
	var warn: float = z["warning"]
	var q := clampf(age / maxf(0.001, warn), 0.0, 1.0)
	var fired := age >= warn
	var id: float = z["id"]
	if watchers == null:
		watchers = FigureBatch.new()
		watchers.setup("baboon" if sim.map.world == "tempel" else "skeleton_scout", 16, FigureBatch.PAINTED, 0.5)
		add_child(watchers)
	var c := watchers.cells("attack" if fired or q > 0.6 else "idle", U.dir8(z["angle"]))
	var frame := int(c[0]) + (mini(int(c[1]) - 1, int((age - warn) * 16.0) + int(c[1]) / 2) if fired else posmod(int(time * 8.0), int(c[1])))
	var fade := clampf((age - warn - float(z["active"])) / Hazards.LINGER, 0.0, 1.0)
	watchers.add(_ground(x, y), frame, c[2], 0.0, 0.0, Color(1, 1, 1, 0), maxf(fade, 1.0 - clampf(age / 0.25, 0.0, 1.0)), false, 1.8 + 0.25 * q, true)
	if fired:
		return
	# the gathering: tongues climbing round it, motes drawn into its middle
	for k in 9:
		var a := k * 40.0 + time * 70.0
		var s := _h(id, k)
		_flame(x + U.ldx(34.0, a), y + U.ldy(20.0, a), 14.0, (12.0 + 46.0 * q) * (0.6 + s), _tongue_col(R, 0.3 + 0.6 * q, s), s)
	var core: Color = (R[1] as Color) * 1.6
	for k in 12:
		var s := _h(id + 3.0, k)
		var p := fposmod(time * (1.2 + q) + s, 1.0)
		var d := (1.0 - p) * 70.0
		var a := k * 30.0 + s * 60.0
		orbs.up(U.fig3(x + U.ldx(d, a), y + U.ldy(d * 0.5, a), 34.0) + Vector3(0, world.ground_m(x, y), 0), 0.08 + 0.12 * q, 0.08 + 0.12 * q, Color(core.r, core.g, core.b, 0.25 + 0.6 * p * q))

func _figure(id: String) -> FigureBatch:
	if not figures.has(id):
		var f := FigureBatch.new()
		var cfg: Array = FIGURE.get(id, [false, 0.5])
		f.setup(id, 64 if id.ends_with("_parts") else 2, FigureBatch.SHADER if cfg[0] else FigureBatch.PAINTED, cfg[1])
		if cfg.size() > 2:
			var mat := f.multimesh.mesh.surface_get_material(0) as ShaderMaterial
			mat.set_shader_parameter("light_cap", float(cfg[2]))
			mat.set_shader_parameter("self_light", 0.15)
		if cfg.size() > 3:                                  # they fly in front of the heroine: she stays visible
			var own := f.multimesh.mesh.surface_get_material(0) as ShaderMaterial
			own.shader = BEHIND
			own.set_shader_parameter("behind_hero", true)
		add_child(f)
		figures[id] = f
	return figures[id]

func ramp(el: int) -> Array:
	if not _ramps.has(el):
		_ramps[el] = OWN_RAMPS[el] if OWN_RAMPS.has(el) else AbilityData.ramp(el)
	return _ramps[el]

func update(dt: float) -> void:
	time += dt
	_dt = dt
	for d in dragons.values():
		(d as DragonFigure).visible = false
	_view = U.view_rect(sim.hero.x, sim.hero.y, -VIEW_PAD)
	for L in [fire, dust, orbs, blobs, water, crystals, strands]:
		L.begin()
	for f in figures.values():
		f.begin()
	if watchers != null:
		watchers.begin()
	hydra.begin()
	for n in _worn.values():
		(n as Node3D).visible = false
	for b in sim.bosses.list:
		_boss(b)
	var H := sim.horde
	for i in H.count:
		if H.flags[i] & Horde.F_MINION != 0 and _view.has_point(Vector2(H.x[i], H.y[i])):
			_brood(i)
	_painted_shots()
	for z in sim.hazards.list:
		if z.has("watch"):                             # the attacks themselves are BossCraft's
			_watch(z)
	for L in [fire, dust, orbs, blobs, water, crystals, strands]:
		L.end()
	for f in figures.values():
		f.end()
	for hid in dragons.keys():
		if not (dragons[hid] as DragonFigure).visible:      # it is gone
			(dragons[hid] as DragonFigure).queue_free()
			dragons.erase(hid)
	if watchers != null:
		watchers.end()
	hydra.end()

# ---------------------------------------------------------------- the figure

func _boss(b: Dictionary) -> void:
	var H := sim.horde
	var i := H.index_of(b["hid"])
	var def: BossDef = b["def"]
	if def.id == "hydra":
		hydra.draw(b)
		return
	if def.id == "twins":
		_twins(b)
		return
	if def is COURT:
		_court(b)
		return
	if def is MINI:
		_mini(b)
		return
	var flash := 0.0
	if i >= 0:
		flash = H.flash[i] * H.flash[i] * BOSS_FLASH
	if def.id == "dragon":
		_dragon(b, flash)
		return
	var fig := _figure(def.id)
	var at := Vector2(b["x"], b["y"]) + _lunge(b)
	var pose := _pose8(b, fig, flash)               # a figure drawn in eight directions turns, it is never mirrored
	var gh := world.ground_m(b["x"], b["y"]) * U.UNITS_PER_M
	var dissolve := _dissolve(b)
	fig.add(U.to3(at.x, at.y, gh), pose, false, flash, b["lift"], Color(1, 1, 1, 0), dissolve, false)
	var shrink := 1.0 - 0.5 * clampf(float(b["lift"]) / 150.0, 0.0, 1.0)
	blobs.flat(U.to3(b["x"], b["y"], gh + 1.0), def.radius * 2.6 / U.UNITS_PER_M * shrink, def.radius * 1.2 / U.UNITS_PER_M * shrink, 0.0, Color(1, 1, 1, 0.9 * shrink))

## The dragon: a painted figure moved by its named points (DragonFigure); while it warns, its fire gathers at its mouth,
## which is where its head is in the picture.
func _dragon(b: Dictionary, flash: float) -> void:
	var def: BossDef = b["def"]
	var hid: int = b["hid"]
	if not dragons.has(hid):
		dragons[hid] = DragonFigure.new()
		add_child(dragons[hid])
	var fig: DragonFigure = dragons[hid]
	var gh := world.ground_m(b["x"], b["y"]) * U.UNITS_PER_M
	var lift: float = b["lift"]
	fig.visible = true
	fig.show_boss(b, U.to3(b["x"], b["y"], gh), lift, flash, _dissolve(b), _dt)
	var shrink := 1.0 - 0.5 * clampf(lift / 150.0, 0.0, 1.0)
	blobs.flat(U.to3(b["x"], b["y"], gh + 1.0), def.radius * 2.6 / U.UNITS_PER_M * shrink, def.radius * 1.2 / U.UNITS_PER_M * shrink, 0.0, Color(1, 1, 1, 0.9 * shrink))

## The dragon's mouth in the world: its picture stands in a plane that faces the camera, so a point of it is not a
## point high over the ground (that one would be nearer to the camera and drift off with the perspective).
func jaws(b: Dictionary) -> Vector3:
	return _jaws(b) if dragons.has(b["hid"]) else Vector3.INF

func _jaws(b: Dictionary) -> Vector3:
	var fig: DragonFigure = dragons[b["hid"]]
	var m := fig.point(DragonFigure.P.MOUTH) * 0.5 + Vector2(0.0, b["lift"])
	return _before(fig.position + _in_picture(m), m.y)

## An offset in the plane of a picture, world units right / up.
static func _in_picture(o: Vector2) -> Vector3:
	var pitch := deg_to_rad(U.CAM_PITCH)
	return Vector3(o.x, o.y * cos(pitch), -o.y * sin(pitch)) / U.UNITS_PER_M

## The same place of the screen, clearly nearer to the camera than the figure it lies on (up: how high on it, for it
## stands upright in depth, figure_morph.gdshaderinc).
func _before(p: Vector3, up: float) -> Vector3:
	var cam := get_viewport().get_camera_3d()
	return p if cam == null else p.lerp(cam.global_position, 0.07 + maxf(up, 0.0) * 1.28 / U.CAM_DIST)

## How far a dying boss (or one that fades for a move) is dissolved.
func _dissolve(b: Dictionary) -> float:
	var end := Bosses.end_of(b)
	return maxf(float(b.get("fade", 0.0)), clampf((float(b["death_t"]) - end * 0.55) / (end * 0.45), 0.0, 1.0) if b["dying"] else 0.0)

## It falls. The boss of a Zwischenlevel does not: beaten it walks away (Unleashed.leaves).
static func _falls(b: Dictionary) -> bool:
	return b["dying"] and not b.has("free")

## A miniboss (boss_large_draw): its golem in its pose, standing, stepping or with both fists raised while it warns;
## it steps while it walks. The shots of a fan or a ring gather at its breast in the colour of its runes while it
## warns; when it comes back near her it dissolves where it stood and appears there.
func _mini(b: Dictionary) -> void:
	var H := sim.horde
	var i := H.index_of(b["hid"])
	var def: BossDef = b["def"]
	var fig := _figure(def.id)
	var flash := H.flash[i] * H.flash[i] * BOSS_FLASH if i >= 0 else 0.0
	var st: String = b["state"]
	var frame := 0
	if st == "windup" or (st == "active" and b["cast_key"] != "charge"):
		frame = 2
	elif b.get("walk", false):
		frame = 1 if b["cast_key"] == "charge" and st == "active" else posmod(int(float(b["clock"]) * 3.0) + 1, 2)
	var M: Dictionary = b["mini"]
	var dissolve := 0.0
	if b["dying"]:
		dissolve = clampf(float(b["death_t"]) / def.death, 0.0, 1.0)
	elif float(M["blink"]) >= 0.0:
		dissolve = 1.0 - float(M["blink"]) / 0.8
	elif float(M["far_cool"]) > MINI.FAR_COOLDOWN - 0.3:     # it has just appeared near her
		dissolve = (float(M["far_cool"]) - (MINI.FAR_COOLDOWN - 0.3)) / 0.3
	var gh := world.ground_m(b["x"], b["y"]) * U.UNITS_PER_M
	# an outline in the colour of its runes: a blue guardian would sink into a blue floor without it
	var rc: Color = MINI_RUNE.get(def.id, Color(1, 1, 1))
	(fig.multimesh.mesh.surface_get_material(0) as ShaderMaterial).set_shader_parameter("rim_color", rc)
	fig.add(U.to3(b["x"], b["y"], gh), int(fig.anims["pose"][0]) + frame, float(b["facing"]) < 0.0, flash, 0.0, Color(1, 1, 1, 0), dissolve, false, 1.0, 1)
	var shade := 1.0 - dissolve
	if dissolve < 0.5:
		_regalia(b, def, rc, gh)
	blobs.flat(U.to3(b["x"], b["y"], gh + 1.0), def.radius * 2.4 / U.UNITS_PER_M, def.radius * 1.1 / U.UNITS_PER_M, 0.0, Color(1, 1, 1, 0.9 * shade))
	if st == "windup" and String(b["cast_key"]) in ["fan", "ring"]:
		var c: Color = MINI_RUNE.get(def.id, Color(1, 1, 1))
		_gather(b, [c, c, c, c], Vector2(b["x"], b["y"]), def.height * 0.55, gh, 0.8 if b["cast_key"] == "fan" else 1.1)

## The Waldwaechter bears antlers and leaves that circle it, the Runenwaechter stones with their runes that circle it,
## the Dornenhueter a crown of thorns and thorns at its feet.
func _regalia(b: Dictionary, def: BossDef, rc: Color, gh: float) -> void:
	var at := U.to3(b["x"], b["y"], gh)
	var h: float = def.height / U.UNITS_PER_M
	var wide: float = def.radius / U.UNITS_PER_M
	var three := [rc.darkened(0.75), rc.darkened(0.3), rc.lightened(0.3)]
	var k := 0
	match def.id:
		"sentinel":
			var wood := [Color(0.08, 0.05, 0.03), Color(0.34, 0.22, 0.11), Color(0.72, 0.55, 0.3)]
			for side in [-1.0, 1.0]:
				for j in 3:
					var tilt: float = side * (0.15 + 0.3 * j)
					_wear(b, k, "spike", wood, at + Vector3(side * (wide * 0.3 + 0.2 * j), h * 1.08 - 0.12 * j, 0.25),
						Basis(Vector3.BACK, PI * 0.5 - tilt), 0.95 - 0.2 * j)
					k += 1
			for j in 5:
				var a := time * 1.3 + j * TAU / 5.0
				_wear(b, k, "crescent", [Color(0.03, 0.16, 0.05), Color(0.2, 0.6, 0.18), Color(0.7, 1.0, 0.45)],
					at + Vector3(cos(a) * wide * 2.0, h * 0.35 + 0.18 * sin(a * 2.0), sin(a) * wide), Basis(Vector3.UP, -a), 0.7)
				k += 1
		"warden":
			for j in 4:
				var a := time * 0.8 + j * TAU / 4.0
				var p := at + Vector3(cos(a) * wide * 2.1, h * 0.55 + 0.14 * sin(time * 2.0 + j), sin(a) * wide * 1.2)
				_wear(b, k, "rock", [Color(0.05, 0.04, 0.08), Color(0.22, 0.18, 0.32), Color(0.45, 0.38, 0.6)], p, Basis(Vector3.UP, -a), 0.55)
				k += 1
				_wear(b, k, "star", three, p + Vector3(0, 0, 0.2), Basis(Vector3.UP, time * 2.0 + j), 0.35)
				k += 1
		"thornkeeper":
			var thorn := [Color(0.1, 0.02, 0.02), Color(0.42, 0.1, 0.08), Color(0.9, 0.5, 0.25)]
			for j in 7:
				var u := (j - 3) / 3.0
				_wear(b, k, "spike", thorn, at + Vector3(u * wide * 0.95, h * 0.95 - 0.16 * u * u, 0.25), Basis(Vector3.BACK, PI * 0.5 - u * 0.8), 0.8 - 0.25 * absf(u))
				k += 1
			for j in 10:
				var a := j * TAU / 10.0 + 0.3
				_wear(b, k, "spike", thorn, at + Vector3(cos(a) * wide * 1.7, 0.1, sin(a) * wide * 1.0),
					Basis(Vector3.UP, -a) * Basis(Vector3.BACK, 0.9), 0.55)
				k += 1

func _wear(b: Dictionary, n: int, shape: String, three: Array, p: Vector3, basis: Basis, size: float) -> void:
	var key := "%d:%d" % [int(b["hid"]), n]
	if not _worn.has(key):
		_worn[key] = regalia.take(shape, three)
	var node: Node3D = _worn[key]
	node.visible = true
	node.transform = Transform3D(basis * Basis.from_scale(Vector3.ONE * size), p)

## Light gathers at a mouth while the attack warns: a growing core and motes that fall into it.
func _gather(b: Dictionary, R: Array, m: Vector2, h: float, gh: float, size: float, at: Vector3 = Vector3.INF) -> void:
	var q := clampf(float(b["attack_age"]) / maxf(0.05, float(b["warning"])), 0.0, 1.0)
	var p := at if at != Vector3.INF else U.fig3(m.x, m.y, h) + Vector3(0, gh / U.UNITS_PER_M, 0)
	var c: Color = (R[1] as Color) * (1.5 + 2.0 * q)
	orbs.up(p, (0.25 + 0.9 * q) * size, (0.25 + 0.9 * q) * size, Color(c.r, c.g, c.b, 0.5 + 0.5 * q))
	for k in 5:
		var a := time * 3.0 + k * 1.2566
		var rr := (1.0 - fposmod(time * 1.4 + k * 0.2, 1.0)) * 70.0 * size
		var pk := U.fig3(m.x + cos(a) * rr, m.y, h + sin(a) * rr * 0.6) + Vector3(0, gh / U.UNITS_PER_M, 0) if at == Vector3.INF \
			else at + _in_picture(Vector2(cos(a), sin(a) * 0.6) * rr)
		orbs.up(pk, (0.12 + 0.12 * q) * size, (0.12 + 0.12 * q) * size, Color(c.r, c.g, c.b, 0.6 * q))

## The picture of a boss drawn in eight directions for its state (bv2_actor_animation): it looks toward her in steps of
## 45 degrees; a wind-up and its attack play once over their time, so do the change of phase, a hit and its death.
func _pose8(b: Dictionary, fig: FigureBatch, flash: float, dir: float = -1.0, twin: bool = false) -> int:
	var st: String = b["state"]
	var spore: bool = b.get("spore", false)
	var action := "fly" if twin else "idle"
	var frame := int(float(b["clock"]) * 5.0)
	var once := false
	if _falls(b):
		action = "death"
		frame = mini(3, int(float(b["death_t"]) * 4.0))
		once = true
	elif st == "transition" or st == "enrage":
		action = "phase"
		frame = clampi(int(float(b["state_age"]) * 5.0), 0, 3)
		once = true
	elif st == "windup":
		action = "charge" if twin else ("spore_charge" if spore else "slam_charge")
		frame = clampi(int(float(b["attack_age"]) / maxf(0.1, float(b["warning"])) * 4.0), 0, 3)
		once = true
	elif st == "active":
		action = "cast" if twin else ("spore" if spore else "slam")
		frame = clampi(int(float(b["state_age"]) * 6.0), 0, 3)
		once = true
	elif flash > 0.2 * BOSS_FLASH:
		action = "hurt"
		frame = 0
		once = true
	elif twin:
		action = "fast" if String(b["formation"]) in ["cross", "dive"] else "fly"
		frame = int(float(b["clock"]) * 7.0)
	elif b.get("walk", false):
		action = "walk"
	var c := fig.cells(action, U.dir8(dir if dir >= 0.0 else b.get("dir", 270.0)))
	var n: int = c[1]
	return int(c[0]) + (mini(n - 1, int(frame * n / 4.0)) if once else posmod(frame, n))

## bv2_motion_offset: charging pulls the body back from her and down (the witches rise), the first 0.15 s of the
## attack lunge forward (picture only; its place, its hits and its timing stay). y is down in the picture.
func _lunge(b: Dictionary, dir: float = -1.0, twin: bool = false, face0: float = 0.0) -> Vector2:
	if b["dying"]:
		return Vector2.ZERO
	var dx := U.ldx(1.0, dir if dir >= 0.0 else b.get("dir", 270.0))
	var face := -1.0 if dx < -0.1 else (1.0 if dx > 0.1 else (face0 if face0 != 0.0 else float(b["facing"])))
	if b["state"] == "windup":
		var p := clampf(float(b["attack_age"]) / maxf(0.1, float(b["warning"])), 0.0, 1.0)
		var e := p * p * (3.0 - 2.0 * p)
		return Vector2(-face * roundf(e * (4.0 if twin else 6.0)), roundf(e * (-5.0 if twin else 3.0)))
	if b["state"] == "active" and float(b["state_age"]) < 0.15:
		var k := 1.0 - float(b["state_age"]) / 0.15
		return Vector2(face * roundf(k * (5.0 if twin else 8.0)), 0.0 if twin else -roundf(k * 2.0))
	return Vector2.ZERO

## The Zwillingshexen (bv2_actor_draw): two figures hovering over their shadows, their light bodies shining with a
## breathing glow, motes of their element falling from them; in a change of phase a faint thread joins their hands.
func _twins(b: Dictionary) -> void:
	var H := sim.horde
	var i := H.index_of(b["hid"])
	var def: BossDef = b["def"]
	var flash := H.flash[i] * H.flash[i] * BOSS_FLASH if i >= 0 else 0.0
	var dissolve := _dissolve(b)
	var clock: float = b["clock"]
	for w in 2:
		var fig := _figure("astralfire" if w == 0 else "astralice")
		var p: Vector2 = TWINS.witch(b, w)
		var dir: float = b["dir"] if w == 0 else b["dir_ice"]
		var hover: float = b["hover"] if w == 0 else b["hover_ice"]
		var mo := _lunge(b, dir, true, float(b["facing"] if w == 0 else b["facing_ice"]))
		var gh := world.ground_m(p.x, p.y) * U.UNITS_PER_M
		var glow := 1.3 + 0.1 * sin(clock * 4.0 + (1.6 if w == 1 else 0.0))
		fig.add(U.to3(p.x + mo.x, p.y, gh), _pose8(b, fig, flash, dir, true), false, flash, hover - mo.y, Color(glow, glow, glow, 0.0), dissolve, false)
		blobs.flat(U.to3(p.x, p.y, gh + 1.0), 64.0 / U.UNITS_PER_M, 22.0 / U.UNITS_PER_M, 0.0, Color(1, 1, 1, 0.5))
		if b["dying"]:
			continue
		var mc: Color = Color(1.0, 0.53, 0.27) if w == 0 else Color(0.46, 0.82, 1.0)
		for k in 3:
			var ph := fposmod(clock * 0.6 + k * 0.33, 1.0)
			var q := U.fig3(p.x + sin(clock * 2.0 + k) * 15.0, p.y, hover - 10.0 - ph * 28.0) + Vector3(0, gh / U.UNITS_PER_M, 0)
			orbs.up(q, 0.16 * (1.0 - ph) + 0.04, 0.16 * (1.0 - ph) + 0.04, Color(mc.r * 1.8, mc.g * 1.8, mc.b * 1.8, 0.55))
	if b["state"] == "transition" and not b["dying"]:
		var a: Vector2 = TWINS.hand(b, 0) + Vector2(0.0, Hazards.FEET)
		var e: Vector2 = TWINS.hand(b, 1) + Vector2(0.0, Hazards.FEET)
		var h0: float = TWINS.hand_height(b, 0)
		var h1: float = TWINS.hand_height(b, 1)
		for k in 24:
			var f := (k + 0.5) / 24.0
			var q := a.lerp(e, f)
			var pq := U.fig3(q.x, q.y, lerpf(h0, h1, f)) + Vector3(0, world.ground_m(q.x, q.y), 0)
			orbs.up(pq, 0.1, 0.1, Color(1.1, 0.8, 1.4, 0.35))

## A court boss (court_draw_actor with its painted poses, court_paint_frame): the pose of its state (0 at rest, 1 the
## first 58 % of a warning, 2 the rest of it and a change of phase, 3 the cast and its death), for 0.09 s after a change
## the painted transition between two neighbouring poses; it rises a little through its warning and tips toward her,
## it leaps on its jumps. The queen's cocoons hang at her anchors, and through the Pendelkokon she hangs on her thread.
func _court(b: Dictionary) -> void:
	var H := sim.horde
	var i := H.index_of(b["hid"])
	var def: BossDef = b["def"]
	var C: Dictionary = b["court"]
	var fig := _figure(def.id)
	# a pale painted figure struck again and again would stay white: its flash keeps the painting readable
	var flash := H.flash[i] * H.flash[i] * COURT_FLASH if i >= 0 else 0.0
	var clock: float = b["clock"]
	var st: String = b["state"]
	var p := COURT.windup_share(b)
	var pose := 0
	if _falls(b):
		pose = 3
	elif st == "transition":
		pose = 2
	elif st == "windup":
		pose = 1 if p < 0.58 else 2
	elif st == "active":
		pose = 3
	var face: float = C["face"]
	var fall := clampf(float(b["death_t"]) / def.death, 0.0, 1.0) if _falls(b) else 0.0
	var roll := sin(clock * 2.0) * 2.0 + face * (p * 6.0 - fall * 32.0)
	var hop: float = C["hop"]
	var lift := hop + p * 4.0 - fall * 28.0
	if HOVER.has(def.id):
		lift = HOVER[def.id] + hop + p * 9.0 + 4.0 * sin(clock * 2.7) - fall * 28.0
	var gh := world.ground_m(b["x"], b["y"]) * U.UNITS_PER_M
	var dissolve := _dissolve(b)
	var first: int = fig.sheet("pose")[0]
	# a figure in pixels of the template has its four poses only, a painted one a transition after each
	var frame := pose if FIGURE.has(def.id) or PLAIN_POSES.has(def.id) else _paint_frame(int(b["hid"]), pose, clock)
	if def.id == "ash" and C["run"]:
		frame = posmod(int(floorf((clock - float(C["start"])) * ASH_DANCE)), 8)   # she dances through all her pictures
	if def.id == "masks":
		frame = posmod(int(floorf(clock * (5.0 if st == "windup" else 2.4))), 4)   # its mantle flutters
	fig.add(U.to3(b["x"], b["y"], gh), first + frame, face < 0.0, flash, lift,
		Color(1, 1, 1, -deg_to_rad(roll)), dissolve, false)
	var shrink := 1.0 - 0.5 * clampf(hop / 120.0, 0.0, 1.0)
	blobs.flat(U.to3(b["x"], b["y"], gh + 1.0), def.radius * 2.4 / U.UNITS_PER_M * shrink, def.radius * 1.0 / U.UNITS_PER_M * shrink, 0.0, Color(1, 1, 1, 0.85 * shrink))
	if def.id == "glass":
		_glass(b, lift, p, fall, dissolve)
		return
	if def.id == "grave":
		_grave(b, lift, dissolve)
		return
	if def.id == "ash":
		_ash(b, lift, dissolve)
		return
	if def.id == "masks":
		_masks(b, lift, p, dissolve)
		return
	if def.id != "silk" or b["dying"]:
		return
	var R := ramp(SILK)
	var parts := _figure("silk_parts")
	var A: Array = C["anchors"]
	for k in A.size():
		# her cocoons hang on threads at the four anchors (court_draw_anchors)
		var q: Vector2 = A[k]
		if not _view.has_point(q):
			continue
		var qh := world.ground_m(q.x, q.y) * U.UNITS_PER_M
		parts.add(U.to3(q.x, q.y, qh), parts.sheet("piece")[0] + 2, false, 0.0, COCOON_H, Color(1, 1, 1, deg_to_rad(6.0 * sin(clock * 2.0 + k))), 0.0, false)
		blobs.flat(U.to3(q.x, q.y, qh + 1.0), 60.0 / U.UNITS_PER_M, 24.0 / U.UNITS_PER_M, 0.0, Color(1, 1, 1, 0.45))
		_strand_up(q, qh, COCOON_H + PART_HALF - 2.0, 320.0, R)    # from the top of the painted cocoon
	if int(C["cast"]) == 7 and hop > 1.0:
		# Pendelkokon: she hangs on her thread above the swing
		_strand_up(Vector2(b["x"], b["y"]), gh, lift + 130.0, 260.0, R)    # from the top of her painted figure (137 art pixels)

## The Glasheilige's glass round her (court_draw_actor): the rose window turns behind her head, on each side a fan of five
## glass feathers and shards that sways, spreads through a warning and flies apart as she dies. All of it stands a step
## behind her, so her figure is drawn over it.
func _glass(b: Dictionary, lift: float, p: float, fall: float, dissolve: float) -> void:
	var parts := _figure("glass_parts")
	var first: int = parts.sheet("piece")[0]
	var t: float = b["clock"]
	var x: float = b["x"]
	var back := float(b["y"]) - 3.0
	var gh := world.ground_m(x, back) * U.UNITS_PER_M
	parts.add(U.to3(x, back, gh), first, false, 0.0, lift + 132.0, Color(1, 1, 1, -deg_to_rad(t * 19.0)), dissolve, false)
	for s: float in [-1.0, 1.0]:
		for i in 5:
			var a := 37.0 - i * 22.0 + sin(t * 2.3 + i * 0.7) * 4.0 + p * 16.0
			var dist := 100.0 + (i % 2) * 22.0 + p * 35.0 + fall * 96.0
			var wx := x + s * U.ldx(dist, a)
			parts.add(U.to3(wx, back, gh), first + (3 if i % 2 == 1 else 1), s < 0.0, 0.0, lift + 88.0 - U.ldy(dist, a),
				Color(1, 1, 1, -deg_to_rad(s * (90.0 + a))), dissolve, false)

## The Grabastronom's sky round him (court_draw_actor): the broken ring of his globe turns behind him round his middle,
## three stars circle on it. All of it stands a step behind him, so his figure is drawn over it; it fades as he dies.
func _grave(b: Dictionary, lift: float, dissolve: float) -> void:
	var parts := _figure("grave_parts")
	var first: int = parts.sheet("piece")[0]
	var t: float = b["clock"]
	var x: float = b["x"]
	var back := float(b["y"]) - 3.0
	var gh := world.ground_m(x, back) * U.UNITS_PER_M
	parts.add(U.to3(x, back, gh), first, false, 0.0, lift + RING_H, Color(1, 1, 1, deg_to_rad(t * 16.0)), dissolve, false)
	for i in 3:
		var a := t * 57.0 + 120.0 * i
		parts.add(U.to3(x + U.ldx(94.0, a), back, gh), first + 2, false, 0.0, lift + RING_H - U.ldy(94.0, a),
			Color(1.25, 1.25, 1.25, -deg_to_rad(a)), dissolve, false)

## The Aschebraut's veil and roses (court_draw_actor): the burning lace of her veil streams out behind her, away from
## where she faces, and sways; three roses circle round her waist, those behind her hidden by her figure.
func _ash(b: Dictionary, lift: float, dissolve: float) -> void:
	var parts := _figure("ash_parts")
	var first: int = parts.sheet("piece")[0]
	var t: float = b["clock"]
	var x: float = b["x"]
	var y: float = b["y"]
	var face: float = b["court"]["face"]
	var gh := world.ground_m(x, y) * U.UNITS_PER_M
	var sway := sin(t * 4.4) * 14.0
	parts.add(U.to3(x - face * 54.0, y - 3.0, gh), first, face < 0.0, 0.0, lift + 106.0 - sway * 0.5,
		Color(1, 1, 1, deg_to_rad(face * (47.0 + sway))), dissolve, false)
	for i in 3:
		var a := t * 112.0 + 120.0 * i
		parts.add(U.to3(x + U.ldx(75.0, a), y + U.ldy(24.0, a), gh), first + 2, false, 0.0, lift + 53.0,
			Color(1, 1, 1, -deg_to_rad(a)), dissolve, false)

## The three masks of the Maskenprozession (court_draw_actor): they hover over its mantle, the one that leads a cast in
## the middle and highest, the other two to its sides and lower; at a new cast they change places in 0.36 s, the new
## leader rising as the old one sinks, each hanging on a ribbon from the mantle. In the Dreiklang each voice leads in turn.
func _masks(b: Dictionary, lift: float, p: float, dissolve: float) -> void:
	var parts := _figure("masks_parts")
	var first: int = parts.sheet("piece")[0]
	var C: Dictionary = b["court"]
	var t: float = b["clock"]
	var beat := t - float(C["start"])
	var lead: int = C["lead"]
	var last: int = C["last_lead"]
	var w: float = C["warn"]
	if int(C["cast"]) == 9 and beat > w + 0.6:
		var voice := 1 if beat < w + 1.9 else 2
		lead = voice
		last = voice - 1
		beat -= w + (0.6 if voice == 1 else 1.9)
	var f := clampf(beat * 2.8, 0.0, 1.0)
	var x: float = b["x"]
	var back := float(b["y"]) - 3.0
	var gh := world.ground_m(x, back) * U.UNITS_PER_M
	for j in 3:
		var u := (j - last + 4) % 3 - 1
		var v := (j - lead + 4) % 3 - 1
		var dx := lerpf(u, v, f)
		var mx := x + dx * (94.0 + p * 24.0)
		var mh := 137.0 - absf(dx) * 42.0 - sin(t * 3.0 + j) * 5.0 + 26.0 * sin(PI * f) * (1.0 if v == 0 else -1.0)
		parts.add(U.to3((mx + x) * 0.5, back, gh), first + 3, false, 0.0, lift + 85.0, Color(1, 1, 1, -deg_to_rad(dx * 77.0 + p * 14.0)), dissolve, false)
		parts.add(U.to3(mx, back, gh), first + j, false, 0.0, lift + mh, Color(1, 1, 1, -deg_to_rad(-dx * 17.0 + sin(t * 3.0) * 6.0)), dissolve, false)

## A thread that rises from a hanging thing up out of the picture: from h0 art pixels above its foot, len high, straight
## up the screen as the painted figures stand.
func _strand_up(q: Vector2, gh: float, h0: float, len: float, R: Array) -> void:
	var c: Color = (R[1] as Color) * 1.15
	var foot := U.to3(q.x, q.y, gh)
	for k in 4:                                       # fading as it rises
		strands.rise(foot, h0 + len * k / 4.0, h0 + len * (k + 1) / 4.0, 1.1, Color(c.r, c.g, c.b, 0.65 * (1.0 - k / 4.0)))

## The painted picture of a pose (court_paint_frame): pose n at 2n; for BETWEEN after a change between neighbours the
## transition at 2n + 1 (the one after pose n, the last between 3 and 0, both ways).
func _paint_frame(hid: int, pose: int, t: float) -> int:
	var P: Array = _poses.get(hid, [pose, -1.0, -1])
	if pose != int(P[0]):
		var a: int = P[0]
		P = [pose, t, a if (a + 1) % 4 == pose else (pose if (pose + 1) % 4 == a else -1)]
		_poses[hid] = P
	elif not _poses.has(hid):
		_poses[hid] = P
	if int(P[2]) >= 0 and t - float(P[1]) < BETWEEN:
		return int(P[2]) * 2 + 1
	return pose * 2

## A creature of a boss's brood: a lump of swamp that hops toward her, with two glowing eyes.
func _brood(i: int) -> void:
	var H := sim.horde
	var x: float = H.x[i]
	var y: float = H.y[i]
	var gh := world.ground_m(x, y) * U.UNITS_PER_M
	var s := _h(float(H.ids[i]), 1.0)
	var hop := absf(sin(float(H.clock[i]) * 8.0 + s * 6.0)) * 5.0
	var squash := 1.0 - 0.18 * (1.0 - hop / 5.0)
	var fl := clampf(H.flash[i] * 1.5, 0.0, 1.0)
	var R := ramp(SWAMP)
	var M := ramp(MUD)
	var body: Color = (M[3] as Color).lerp(R[3], 0.6).lerp(Color(1, 1, 1), fl * 0.8)
	var back: Color = (R[2] as Color).lerp(M[2], 0.35).lerp(Color(1, 1, 1), fl * 0.8)
	# its puffs draw after the figures: one just behind her (north of her feet) thins out, so it never covers her
	var hy := sim.hero.y - y
	var a := 0.3 if hy > -4.0 and hy < 46.0 and absf(x - sim.hero.x) < 30.0 else 1.0
	blobs.flat(U.to3(x, y, gh + 1.0), 30.0 / U.UNITS_PER_M, 13.0 / U.UNITS_PER_M, 0.0, Color(1, 1, 1, 0.75))
	var lean := clampf(U.ldx(0.25, H.facing[i]), -0.25, 0.25)
	# a dark rim behind it and eyes of warm light: in the green of the poison ring it would sink without them
	for k in 3:                                       # the puff is soft: laid three times it stands as an edge
		dust.up(U.to3(x, y - 3.0, gh + (hop - 5.0) * U.K_UP), 50.0 / U.UNITS_PER_M / squash, 37.0 * squash * U.K_UP / U.UNITS_PER_M, Color(0.015, 0.01, 0.02, 0.95 * a), lean, s, 0.0)
	dust.up(U.to3(x, y, gh + hop * U.K_UP), 36.0 / U.UNITS_PER_M / squash, 27.0 * squash * U.K_UP / U.UNITS_PER_M, Color(body.r, body.g, body.b, 0.97 * a), lean, s, 0.12)
	dust.up(U.to3(x - U.ldx(4.0, H.facing[i]), y - 2.0, gh + (hop + 9.0) * U.K_UP), 22.0 / U.UNITS_PER_M, 15.0 * U.K_UP / U.UNITS_PER_M, Color(back.r, back.g, back.b, 0.9 * a), lean, s + 0.3, 0.12)
	var eye: Color = Color(1.0, 0.5, 0.08) * 1.7       # short strokes and not lights: a light has a white middle
	var side := U.ldx(1.0, H.facing[i])
	for e: float in [-1.0, 1.0]:
		strands.rise(U.to3(x + side * 5.0 + e * 5.0, y + 1.0, gh), hop + 19.0, hop + 24.0, 6.0, Color(eye.r, eye.g, eye.b, a))

# ---------------------------------------------------------------- flames

## 0..1.4: how strong a block stands now. While it warns small and pale (0.1 to 0.4, rising in its last 0.2 s), at
## once strong when it fires (a single blow bursts and sinks), then it falls to embers.
## Colour of a tongue: pale and dim while it warns, white-hot to its body colour when it burns.
func _tongue_col(R: Array, heat: float, v: float) -> Color:
	var hot: Color = (R[3] as Color).lerp(R[2], 0.55 + 0.45 * v).lerp(R[1], maxf(0.0, v - 0.7) * 1.6)
	if heat < 0.45:
		var pale: Color = (R[3] as Color).lerp(R[2], 0.3 + v * 0.3)
		var k := 0.45 + 1.3 * heat
		return Color(pale.r * k, pale.g * k, pale.b * k, 0.25 + heat)
	var g := 0.75 + 0.55 * minf(heat, 1.4)
	return Color(hot.r * g, hot.g * g, hot.b * g, minf(1.0, heat + 0.1))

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

# ---------------------------------------------------------------- their shots

## The painted shots of a boss (PAINTED_SHOTS): a piece of its owner in each of them over its glow, a shard of glass with
## its point along its flight, a star that turns.
func _painted_shots() -> void:
	var S := sim.shots
	for i in S.n:
		if not PAINTED_SHOTS.has(S.fam[i]):
			continue
		var gx := S.x[i]
		var gy := S.ground_y(i)
		if not _view.has_point(Vector2(gx, gy)):
			continue
		var P: Array = PAINTED_SHOTS[S.fam[i]]
		var parts := _figure(P[0])
		var turn: float = P[4]
		var tilt := -deg_to_rad(time * turn + i * 37.0) if turn != 0.0 else -deg_to_rad(rad_to_deg(atan2(-S.vy[i], S.vx[i])) - 270.0)
		var lit: float = P[3]
		# at the very point of its light (WorldView._shots), so the glow sits in the middle of the piece
		parts.add(U.fig3(gx, gy, S.height(i)) + Vector3(0, sim.map.floor_h(gx, gy) / U.UNITS_PER_M, 0), parts.sheet("piece")[0] + int(P[1]),
			false, 0.0, 0.0, Color(lit, lit, lit, tilt), 0.0, false, P[2])
