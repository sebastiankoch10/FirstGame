class_name BossView
extends Node3D
## The bosses in the picture (K81 package 3): their painted figures at the resolution of the screen, their attacks as
## matter standing in the world (fire, embers, dust, light) instead of marks on the ground, the wall of a cauldron.
## Boss-Design B2/B3: an attack shows itself small and pale while it warns, then strong; only tower, gaze and mark keep
## a mark on the ground (K79 E5, WorldView draws them). Every block of an attack is drawn by its shape and its kind
## (Hazards), so a new boss gets its look from the same pieces. Reads the game logic, never changes it.

const FLAME := preload("res://shaders/boss_flame.gdshader")
const BEHEMOTH := preload("res://scripts/sim/bosses/boss_behemoth.gd")
const DRAGON := preload("res://scripts/sim/bosses/boss_dragon.gd")
const TWINS := preload("res://scripts/sim/bosses/boss_twins.gd")
const COURT := preload("res://scripts/sim/bosses/boss_court.gd")
const MINI := preload("res://scripts/sim/bosses/boss_mini.gd")
const DUST := preload("res://shaders/boss_dust.gdshader")
const CRYSTAL := preload("res://shaders/boss_crystal.gdshader")
const BED := preload("res://shaders/boss_bed.gdshader")
const ORB := preload("res://shaders/fx_orb.gdshader")
const STRAND := preload("res://shaders/fx_strand.gdshader")
const BLOB := preload("res://shaders/blob.gdshader")
const STEP := 30.0                # spacing of the tongues on burning ground (world pixels)
const BEAM_LEAD := 1.2            # a beam shows itself only in the last 1.2 s of its warning (dragon3d_beam)
const FALL := 1.0                 # a meteor falls in the last second of its warning
const FALL_H := 560.0
const VIEW_PAD := 80.0
const DRAGON_BREATH := ["beam", "arc", "void", "volley", "bite"]
const BEHEMOTH_BREATH := ["spit", "breath"]
## Colours of the swamp that are no element of the abilities (BossView only): poison, mud, the decaying bloom.
const SWAMP := 10
const MUD := 11
const BLOOM := 12
const DUO := 13                   # fire and ice in one block (the witches): its halves take the ramps of both
const SILK := 14                  # ivory silk with lilac shadows, the colours of the painted queen
const GLASS := 15                 # white light, the gold of the leading, ruby and violet glass: the painted saint
const GRAVE := 16                 # starlight: white, the pale gold of his brass, violet, the night (the Grabastronom's axis)
const MOONSTONE := 17             # his moons: the gold glow in their cracks, grey stone and its dust
const ECLIPSE := 18               # his darkness: pale starlit hems over deep violet and black
const ASH := 19                   # the Aschebraut's fire: from the crimson of her roses and lace to orange and gold
const MOURN := 20                 # the Maskenprozession's mourning: ivory of its masks, pale rose, the crimson of its mantle
const MASK_GOLD := 21             # its judgements: the gold of its masks and their rays
const THORN := 22                 # the thorns of the Dornenhueter: pale sap, crimson vines, dark bark
const OWN_RAMPS := {
	SWAMP: [Color(0.9, 1.0, 0.62), Color(0.62, 0.9, 0.26), Color(0.34, 0.6, 0.14), Color(0.12, 0.22, 0.07)],
	MUD: [Color(0.82, 0.72, 0.52), Color(0.58, 0.47, 0.3), Color(0.38, 0.29, 0.17), Color(0.17, 0.12, 0.07)],
	BLOOM: [Color(1.0, 0.86, 0.96), Color(0.86, 0.56, 0.86), Color(0.55, 0.3, 0.6), Color(0.22, 0.1, 0.26)],
	SILK: [Color(1.0, 0.97, 0.93), Color(0.94, 0.86, 0.9), Color(0.7, 0.58, 0.74), Color(0.34, 0.22, 0.38)],
	GLASS: [Color(1.0, 0.97, 0.9), Color(1.0, 0.8, 0.55), Color(0.9, 0.34, 0.44), Color(0.42, 0.3, 0.7)],
	GRAVE: [Color(0.96, 0.96, 1.0), Color(1.0, 0.86, 0.55), Color(0.5, 0.34, 0.76), Color(0.14, 0.1, 0.22)],
	MOONSTONE: [Color(1.0, 0.9, 0.7), Color(1.0, 0.72, 0.36), Color(0.56, 0.5, 0.58), Color(0.26, 0.22, 0.28)],
	ECLIPSE: [Color(0.86, 0.84, 1.0), Color(0.34, 0.22, 0.52), Color(0.12, 0.07, 0.2), Color(0.04, 0.02, 0.08)],
	ASH: [Color(1.0, 0.76, 0.42), Color(1.0, 0.64, 0.28), Color(1.0, 0.42, 0.14), Color(0.76, 0.14, 0.08)],
	MOURN: [Color(1.0, 0.94, 0.84), Color(0.92, 0.5, 0.52), Color(0.6, 0.14, 0.22), Color(0.22, 0.05, 0.1)],
	MASK_GOLD: [Color(1.0, 0.96, 0.82), Color(1.0, 0.8, 0.4), Color(0.8, 0.5, 0.2), Color(0.3, 0.18, 0.08)],
	THORN: [Color(1.0, 0.78, 0.62), Color(0.86, 0.32, 0.26), Color(0.48, 0.14, 0.14), Color(0.2, 0.08, 0.06)],
}
## The colour of a miniboss's runes: where the shots of its fans gather.
const MINI_RUNE := {"sentinel": Color(0.45, 1.0, 0.92), "warden": Color(0.78, 0.5, 1.0), "thornkeeper": Color(1.0, 0.6, 0.34)}
const THREAD_H := 14.0            # a thread hangs at the height of her knees (art pixels)
const COCOON_H := 56.0            # the middle of a hanging cocoon over the ground: its tip just above the threads it holds
const PART_HALF := 38.0           # the painted cocoon reaches 38 art pixels above and below its middle
const BOSS_FLASH := 0.1           # hit flash of a boss: struck all the time it would stay white
const COURT_FLASH := 0.16         # strength of the hit flash of a court boss
const BETWEEN := 0.09             # COURT_BETWEEN: a painted transition shows this long after a change of pose
const HOVER := {"glass": 14.0, "grave": 10.0, "ash": 6.0, "masks": 6.0}   # a court boss that floats: art pixels over its shadow (court_draw_actor), it bobs 4 more
const PRISM_H := 3.0              # a ray of glass runs just over the ground, inside its lane (art pixels)
const MIRROR_H := 72.0            # the mirror of a Spiegelgang hangs this high over the start of its ray
const SHARD_FALL := 0.6           # a shard of the Scherbenfall falls in the last 0.6 s of its warning
## Where the rays of a floating court boss leave it, over its lowest point (art pixels): the breast of the painted saint,
## the middle of the Grabastronom's globe, the leading mask of the Maskenprozession.
const BREAST := {"glass": 104.0, "grave": 75.0, "masks": 137.0}
const RING_H := 75.0              # the middle of the Grabastronom's broken globe over his lowest point (court_draw_actor)
const MOON_H := 34.0              # a stone moon rolls this high over the ground: its middle, so it just touches it
const MOON_SPIN := 74.0           # degrees a second a moon turns (court_draw_hazard)
## The light broken at the edges of a ray (glass: ruby and violet; saturated, so it reads as colour, not as white).
const PRISM_FRINGE := [Color(1.3, 0.28, 0.4), Color(0.62, 0.4, 1.4)]
## The painted shots of a family: [pieces, piece, size, light, turn in degrees a second (0: its point along its flight)].
const PAINTED_SHOTS := {Shots.FAM_GLASS: ["glass_parts", 3, 0.75, 1.2, 0.0], Shots.FAM_STAR: ["grave_parts", 2, 0.5, 1.2, 240.0],
	Shots.FAM_ROSE: ["ash_parts", 2, 0.8, 1.1, 200.0]}
const ASH_DANCE := 14.0           # her eight painted pictures are danced through at 14 a second while she steps (court_paint_frame)
## How a figure is drawn: its shader and the drawn size of one image pixel (painted figures 0.5). The behemoth and the
## witches are models with their own eight directions and hard pixels (tests/tools/godot/figures3d). A third value caps
## the light on the figure, so it keeps its colours between the lamps of the temple.
const FIGURE := {"behemoth": [true, 0.5, 0.65], "astralfire": [true, 0.5, 0.75], "astralice": [true, 0.5, 0.75]}
## Painted figures with four poses and no transitions between them.
const PLAIN_POSES: Array[String] = ["grave", "masks"]
## The element of a cauldron's wall (fire if not named).
const CAGE_EL := {"behemoth": SWAMP, "twins": DUO}
## The look of each kind of block: element (FxAbilities.EL_NAMES), body (how it stands in the world), size of its
## tongues. Kinds not named here burn in the element of their block.
const LOOKS := {
	"dragon_beam": {"el": 0, "body": "beam"}, "dragon_arc": {"el": 0, "body": "fire"}, "dragon_cone": {"el": 0, "body": "fire"},
	"dragon_meteor": {"el": 0, "body": "meteor"}, "dragon_meteor_ring": {"el": 0, "body": "fire"}, "dragon_magma": {"el": 0, "body": "magma"},
	"dragon_meteor_cell": {"el": 0, "body": "meteor"}, "dragon_burn_cell": {"el": 0, "body": "fire", "low": true},
	"dragon_slam": {"el": 4, "body": "earth"}, "dragon_vortex": {"el": 0, "body": "fire"}, "dragon_fire_ring": {"el": 0, "body": "fire"},
	"dragon_twister": {"el": 0, "body": "twister"}, "dragon_bite": {"el": -1, "body": "slash"}, "dragon_tail": {"el": -1, "body": "slash"},
	"swamp_acid": {"el": SWAMP, "body": "bog"}, "swamp_spit": {"el": SWAMP, "body": "bog"}, "swamp_roots": {"el": SWAMP, "body": "roots"},
	"swamp_mushroom": {"el": BLOOM, "body": "cap"}, "swamp_spores": {"el": SWAMP, "body": "cloud"}, "swamp_stomp": {"el": MUD, "body": "earth", "dull": true},
	"swamp_closing": {"el": SWAMP, "body": "cloud"}, "swamp_breath": {"el": SWAMP, "body": "cloud"}, "swamp_wave": {"el": MUD, "body": "mud"},
	"swamp_bloom": {"el": BLOOM, "body": "cloud"}, "swamp_bloom_core": {"el": BLOOM, "body": "cloud"}, "swamp_bloom_spores": {"el": BLOOM, "body": "cloud"},
	"twins_meteor": {"el": 0, "body": "meteor"}, "twins_ice_rain": {"el": 1, "body": "meteor"}, "twins_ring": {"el": DUO, "body": "duo"},
	"twins_link": {"el": DUO, "body": "link"}, "twins_strafe_fire": {"el": 0, "body": "fire"}, "twins_trail_fire": {"el": 0, "body": "fire", "low": true},
	"twins_strafe_ice": {"el": 1, "body": "frost"}, "twins_trail_ice": {"el": 1, "body": "frost", "low": true},
	"twins_fire_spiral": {"el": 0, "body": "fire"}, "twins_ice_spiral": {"el": 1, "body": "frost"}, "twins_fire_cross": {"el": 0, "body": "beam"},
	"twins_ice_cross": {"el": 1, "body": "beam"}, "twins_ice_flood": {"el": 1, "body": "frost"}, "twins_fire_flood": {"el": 0, "body": "fire"},
	"twins_blast": {"el": DUO, "body": "duo"}, "twins_burning_frost": {"el": 1, "body": "frost", "embers": true},
	"twins_fire_nova": {"el": 0, "body": "fire"}, "twins_ice_nova": {"el": 1, "body": "frost"}, "twins_dual_nova": {"el": DUO, "body": "duo"},
	"silk_thread": {"el": SILK, "body": "thread"}, "silk_rage": {"el": SILK, "body": "thread"}, "silk_fang": {"el": SILK, "body": "stab"},
	"silk_land": {"el": SILK, "body": "earth", "dull": true}, "silk_pendulum": {"el": SILK, "body": "bale", "part": 2},
	"silk_veil": {"el": SILK, "body": "gauze", "hem_w": 0.075},
	"glass_ray": {"el": GLASS, "body": "prism"}, "glass_mirror": {"el": GLASS, "body": "prism", "mirror": true},
	"glass_rage": {"el": GLASS, "body": "prism"}, "glass_shard": {"el": GLASS, "body": "shard"},
	"grave_moon": {"el": MOONSTONE, "body": "bale", "part": 1, "moon": true}, "grave_crater": {"el": MOONSTONE, "body": "shard", "part": 3, "stone": true},
	"grave_wave": {"el": MOONSTONE, "body": "earth", "band": true}, "grave_axis": {"el": GRAVE, "body": "prism", "fringe": [Color(0.8, 0.45, 1.5), Color(0.45, 0.85, 1.4)]},
	"grave_eclipse": {"el": ECLIPSE, "body": "gauze", "night": true}, "grave_rage": {"el": ECLIPSE, "body": "gauze", "night": true},
	"ash_trail": {"el": ASH, "body": "cinder"}, "ash_train": {"el": ASH, "body": "cinder"}, "ash_ring": {"el": ASH, "body": "fire", "hems": true},
	"ash_rose": {"el": ASH, "body": "shard", "part": 2, "kindle": true}, "ash_rage": {"el": ASH, "body": "fire", "hems": true},
	"masks_tear": {"el": MOURN, "body": "shard", "part": 2, "fill": true}, "masks_seal": {"el": MASK_GOLD, "body": "shard", "part": 1},
	"masks_gold": {"el": MASK_GOLD, "body": "prism", "fringe": [Color(1.4, 0.9, 0.3), Color(1.4, 0.9, 0.3)]},
	"masks_cry": {"el": MOURN, "body": "gauze", "low": true, "hem": 1, "hem_w": 0.07},
	"masks_rage": {"el": MOURN, "body": "gauze", "low": true, "hem": 1, "hem_w": 0.07},
	"mini_lightning": {"el": 2, "body": "bolt"}, "mini_lob": {"el": 0, "body": "lob"}, "mini_charge": {"el": 4, "body": "lane"},
	"mini_thorns": {"el": THORN, "body": "roots", "rim": true},
	"ons_blast": {"el": 0, "body": "meteor"}, "ons_zone": {"el": 0, "body": "fire"}, "ons_lane": {"el": 0, "body": "watch"},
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
		node.multimesh.buffer = buf
		node.multimesh.visible_instance_count = n

var sim: Sim
var world: WorldView
var watchers: FigureBatch
var figures := {}                 # boss id -> FigureBatch
var dragons := {}                 # hid -> DragonFigure
var fire: Layer
var dust: Layer
var bed: Layer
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
	for L in [blobs, bed, dust, fire, orbs, water, crystals, strands]:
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
func _watch(z: Dictionary, el: int, heat: float) -> void:
	var R := ramp(el)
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
		add_child(f)
		figures[id] = f
	return figures[id]

func ramp(el: int) -> Array:
	if not _ramps.has(el):
		_ramps[el] = BONE if el < 0 else (OWN_RAMPS[el] if OWN_RAMPS.has(el) else AbilityData.ramp(el))
	return _ramps[el]

func update(dt: float) -> void:
	time += dt
	_dt = dt
	for d in dragons.values():
		(d as DragonFigure).visible = false
	_view = U.view_rect(sim.hero.x, sim.hero.y, -VIEW_PAD)
	for L in [fire, dust, bed, orbs, blobs, water, crystals, strands]:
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
		# the hydra's blocks have no matter of their own: its bodies in hyd.fx are their picture
		if int(z["owner"]) != 0 and not (String(z["shape"]) in ["tower", "gaze", "mark"]) and not String(z["kind"]).begins_with("hydra_"):
			_matter(z)
	for L in [fire, dust, bed, orbs, blobs, water, crystals, strands]:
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

const FRAME_TOP := 165.0       # world units above the middle of the picture that stay clear of the boss bar
const FRAME_MAX := 135.0       # how far the camera leaves the heroine at most: she stays above the hud
var _frame := 0.0

## The target of the camera: while the hydra lives the point south of its pool; else the heroine, moved north as far as
## the head of a boss above her needs to stay under the boss bar (reported: heads cut off at the top of the picture).
func focus(p: Vector3, dt: float) -> Vector3:
	var want := 0.0
	var hy: float = sim.hero.y
	for b in sim.bosses.list:
		var def: BossDef = b["def"]
		if b["dying"] or def.id == "hydra":
			continue
		var north := hy - float(b["y"])
		var near := 1.0 - smoothstep(420.0, 620.0, Vector2(float(b["x"]) - sim.hero.x, north).length())
		var top := north * sin(deg_to_rad(U.CAM_PITCH)) + def.height + float(HOVER.get(def.id, 0.0))
		want = maxf(want, clampf((top - FRAME_TOP) / sin(deg_to_rad(U.CAM_PITCH)), 0.0, FRAME_MAX) * near)
	_frame = lerpf(_frame, want, 1.0 - exp(-dt * 2.5))
	return hydra.focus(p + Vector3(0.0, 0.0, -_frame / U.UNITS_PER_M), dt)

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
		if b["cage"] != null:
			_cage(b)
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
	# the breath gathers at its mouth while it warns
	if b["state"] == "windup" and String(b["cast_key"]) in BEHEMOTH_BREATH:
		var m: Vector2 = BEHEMOTH.mouth(b) + Vector2(0.0, Hazards.FEET)
		_gather(b, ramp(SWAMP), m, BEHEMOTH.MOUTH_H, gh, 0.7)
	if b["cage"] != null:
		_cage(b)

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
	if b["state"] == "windup" and String(b["cast_key"]) in DRAGON_BREATH:
		var el := 6 if b["cast_key"] in ["void", "volley"] else (-1 if b["cast_key"] == "bite" else 0)
		var m := fig.point(DragonFigure.P.MOUTH) * 0.5
		_gather(b, ramp(el), Vector2(float(b["x"]) + m.x, b["y"]), m.y + lift, gh, 1.0, _jaws(b))
	if b["cage"] != null:
		_cage(b)

## The dragon's mouth in the world: its picture stands in a plane that faces the camera, so a point of it is not a
## point high over the ground (that one would be nearer to the camera and drift off with the perspective).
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
	var end: float = (b["def"] as BossDef).death
	return maxf(float(b.get("fade", 0.0)), clampf((float(b["death_t"]) - end * 0.55) / (end * 0.45), 0.0, 1.0) if b["dying"] else 0.0)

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
	fig.add(U.to3(b["x"], b["y"], gh), int(fig.anims["pose"][0]) + frame, float(b["facing"]) < 0.0, flash, 0.0, Color(1, 1, 1, 0), dissolve, false, 1.0, true)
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
	if b["dying"]:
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
	if b["dying"]:
		pose = 3
	elif st == "transition":
		pose = 2
	elif st == "windup":
		pose = 1 if p < 0.58 else 2
	elif st == "active":
		pose = 3
	var face: float = C["face"]
	var fall := clampf(float(b["death_t"]) / def.death, 0.0, 1.0) if b["dying"] else 0.0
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
	# a strip laid as it is drawn (trace_start) shows from then on, even before its own lead
	var laid: bool = z.has("trace_start") and age >= float(z["trace_start"])
	if age < warn and not laid and (z["quiet"] or (z["lead"] >= 0.0 and warn - age > z["lead"])):
		return
	var look: Dictionary = LOOKS.get(z["kind"], {})
	var el: int = look.get("el", int(z["el"]))
	var body: String = look.get("body", "fire")
	var heat := _heat(z)
	match body:
		"watch":
			_watch(z, el, heat)
			if age >= warn:
				_beam(z, el, heat)
		"beam":
			if age < warn - BEAM_LEAD:
				return
			_beam(z, el, heat)
		"meteor":
			_meteor(z, el, heat)
		"frost":
			_frost(z, el, heat, 0.55 if look.get("low", false) else 1.0, look.get("embers", false))
		"duo":
			_duo(z, heat)
		"link":
			_link(z, heat)
		"thread":
			_thread(z, el, heat)
		"stab":
			_stab(z, el, heat)
		"bale":
			_bale(z, el, heat, look.get("part", 0), look.get("moon", false))
		"gauze":
			_gauze(z, el, heat, look.get("night", false), look.get("low", false), look.get("hem", 0), look.get("hem_w", 0.0))
		"prism":
			_prism(z, el, heat, look.get("mirror", false), look.get("fringe", PRISM_FRINGE))
		"shard":
			_shard(z, el, heat, look.get("part", 3), look.get("stone", false), look.get("kindle", false), look.get("fill", false))
		"cinder":
			_cinder(z, el, heat)
		"bolt":
			_bolt(z, el, heat)
		"lob":
			_lob(z, el, heat)
		"lane":
			_lane(z, el, heat)
		"magma":
			_shape(z, el, heat, 0.7)
			if age >= warn:
				_pillar(z, el, heat)
		"earth":
			_earth(z, el, heat, not look.get("dull", false), look.get("band", false))
		"bog":
			_bog(z, el, heat)
		"roots":
			_roots(z, el, heat, look.get("rim", false))
		"cap":
			_cap(z, el, heat)
		"cloud":
			_cloud(z, el, heat)
		"mud":
			_mud(z, el, heat)
		"twister":
			_twister(z, el, heat)
		"slash":
			_slash(z, el, heat)
		_:
			_shape(z, el, heat, 0.55 if look.get("low", false) else 1.0)
			if look.get("hems", false) and z["shape"] == "ring":     # its edges and the edges of its gap on the ground
				var lead: float = float(z["lead"]) if float(z["lead"]) >= 0.0 else warn
				_hems(z, ramp(el), age < warn, clampf(1.0 - (warn - age) / maxf(0.01, lead), 0.0, 1.0), minf(heat, 1.0), true, 0.035)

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
	if kind > 1.5:                                    # the cells of a board: a deep ember glow, not a pale one
		c = (R[2] as Color).lerp(R[3], 0.45) * (1.0 + 0.9 * minf(heat, 1.2))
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
						_flame(px, py + Hazards.FEET, tw, th * (0.5 + 0.5 * s), _tongue_col(R, heat * 0.8, s), s)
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
			if el == 1:                                  # cold: rime motes settle along it
				var pc: Color = (R[1] as Color) * (1.0 + q)
				var pp := Vector2(x + U.ldx(t, a), y + U.ldy(t, a))
				if _view.has_point(pp):
					orbs.up(U.fig3(pp.x, pp.y, 4.0 + 10.0 * s) + Vector3(0, world.ground_m(pp.x, pp.y), 0), 0.14 + 0.1 * q, 0.14 + 0.1 * q, Color(pc.r, pc.g, pc.b, 0.3 + 0.4 * q))
			else:
				_flame(x + U.ldx(t, a), y + U.ldy(t, a), 18.0, 10.0 + 14.0 * q * s, _tongue_col(R, 0.2 + 0.2 * q, s), s)
		return
	_burn(z, el, heat, 1.1)
	var mh := _mouth_h(z)
	var out := Vector3.ZERO                  # from the start of the stream to the jaws in the picture of the dragon
	if dragons.has(int(z["owner"])):
		var b: Dictionary = sim.bosses.by_hid(int(z["owner"]))
		if not b.is_empty():
			out = _jaws(b) - U.fig3(x, y, mh) - Vector3(0, world.ground_m(x, y), 0)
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
		if not _view.has_point(Vector2(px, py)) and (out == Vector3.ZERO or t > 360.0):
			continue
		var p := U.fig3(px, py, hh) + Vector3(0, world.ground_m(px, py), 0) + out * (1.0 - clampf(t / 360.0, 0.0, 1.0))
		var sz := (0.55 + 0.6 * s) * (1.0 - 0.35 * drop)
		var fade := clampf(1.0 - (t - 760.0) / 280.0, 0.0, 1.0)
		orbs.up(p, sz, sz, Color(glow.r, glow.g, glow.b, (0.22 + 0.2 * s) * fade))
		if t < 200.0 and s > 0.55:
			orbs.up(p, sz * 0.45, sz * 0.45, Color(core.r, core.g, core.b, 0.7))

## The height its beam leaves the picture: the dragon's mouth, a witch's hand.
func _mouth_h(z: Dictionary) -> float:
	var b: Dictionary = sim.bosses.by_hid(int(z["owner"]))
	if b.is_empty():
		return 204.0
	if (b["def"] as BossDef).id == "twins":
		return TWINS.hand_height(b, 1 if String(z["kind"]) == "twins_ice_cross" else 0)
	return (DRAGON.mouth_height(b) if (b["def"] as BossDef).id == "dragon" else 204.0) + float(b.get("lift", 0.0))

## The ground a block takes: it burns, or of ice it freezes.
func _burn(z: Dictionary, el: int, heat: float, tall: float) -> void:
	if el == 1:
		_frost(z, el, heat, tall, false)
	else:
		_shape(z, el, heat, tall)

## A meteor: it falls in the last second of its warning onto embers that gather, then the ground burns (or a shard of
## ice falls and the ground freezes).
func _meteor(z: Dictionary, el: int, heat: float) -> void:
	var R := ramp(el)
	var age: float = z["age"]
	var warn: float = z["warning"]
	_burn(z, el, heat, 1.0)
	if age < warn and warn - age < FALL:
		var x: float = z["x"]
		var y: float = float(z["y"]) + Hazards.FEET
		if z["shape"] == "board":
			return                             # the cells of a board flare up without a rock each
		var q := 1.0 - (warn - age) / FALL
		# a burning rock in the colour of its element: never a white ball (K83 B3)
		var head: Color = (R[2] as Color) * 1.25
		var tail: Color = (R[3] as Color) * 1.6
		for k in 6:
			var qq := maxf(0.0, q - k * 0.05)
			var hh := pow(1.0 - qq, 1.6) * FALL_H
			var px := x - (1.0 - qq) * 260.0
			var py := y - (1.0 - qq) * 120.0
			var p := U.fig3(px, py, hh) + Vector3(0, world.ground_m(x, y), 0)
			if k == 0:
				orbs.up(p, 1.0, 1.0, Color(head.r, head.g, head.b, 0.85))
				for n in 3:                                       # tongues that lick back up its way
					var s := _h(float(z["id"]) + 3.0, n)
					fire.up(p + Vector3(-0.16 - 0.1 * n, 0.05, 0), 0.42 - 0.08 * n, 1.2 - 0.2 * n, Color(head.r, head.g, head.b, 0.8), -0.75 - 0.15 * s, s, 1.0)
				crystals.up(p - Vector3(0, 0.3, 0), 0.42, 0.66, _tongue_col(R, 1.0, 0.3), -0.6, _h(float(z["id"]), 9), 0.0)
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

## The ground wave of a slam: dust and soil thrown up along its band (outside its gap); lit: embers glow in it.
## banded: a ring far from its owner (the Grabastronom's wave of dust) shows its band on the ground while it warns.
func _earth(z: Dictionary, el: int, heat: float, lit_up: bool = true, banded: bool = false) -> void:
	var R := ramp(el)
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	var age: float = z["age"]
	var warn: float = z["warning"]
	var id: float = z["id"]
	if banded and z["shape"] == "ring":
		_band(z, R, age >= warn, minf(heat, 1.0))
		var lead: float = float(z["lead"]) if float(z["lead"]) >= 0.0 else warn
		_hems(z, R, age < warn, clampf(1.0 - (warn - age) / maxf(0.01, lead), 0.0, 1.0), minf(heat, 1.0), true, 0.035)
		if age < warn:
			return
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
	var gap: float = z["gap_w"]
	var ga := Hazards.gap_angle(z)
	for k in nt:
		var a := (k + 0.5) / nt * TAU + id
		if gap > 0.0 and absf(U.adiff(rad_to_deg(a), ga)) < gap * 0.5:
			continue
		var px := x + cos(a) * rr
		var py := y - sin(a) * rr
		if not _view.has_point(Vector2(px, py)):
			continue
		var s := _h(id, k)
		var c: Color = (R[3] as Color).lerp(R[2], 0.35 + 0.4 * s)
		var f := fade
		if not lit_up:
			# a dull ring (mud, no glow): it strikes all the while it runs, so it stays strong; lighter matter and a
			# band on the ground, so its edge reads on a dark floor
			f = maxf(fade, 0.75)
			c = (R[2] as Color).lerp(R[1], 0.25 + 0.5 * s)
			var band: Color = (R[1] as Color) * 0.95
			bed.flat(_ground(px, py, 1.0), 52.0 / U.UNITS_PER_M, 52.0 / U.UNITS_PER_M, 0.0, Color(band.r, band.g, band.b, 0.7 * f))
		dust.up(_ground(px, py), (44.0 + 24.0 * s) / U.UNITS_PER_M, (40.0 + 46.0 * s) * f * (0.4 if el == SILK else 1.0) * U.K_UP / U.UNITS_PER_M,
			_veil(px, py, Color(c.r, c.g, c.b, (0.75 if lit_up else 0.95) * f)), (s - 0.5) * 0.5, s, 0.35)
		if k % 2 == 0 and lit_up:
			var lit: Color = (R[1] as Color) * (1.2 + 1.0 * fade)
			fire.up(_ground(px, py), 16.0 / U.UNITS_PER_M, (14.0 + 16.0 * s) * fade * U.K_UP / U.UNITS_PER_M, Color(lit.r, lit.g, lit.b, 0.6 * fade), 0.0, s, 0.5)

## The band of a ring, outside its gap: while it warns a pale glow on the ground as wide as it strikes, brightening as
## its warning runs out, dust stirring along its outer edge; while it strikes the glow is strong under its dust.
func _band(z: Dictionary, R: Array, striking: bool = false, fade: float = 1.0) -> void:
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	var age: float = z["age"]
	var warn: float = z["warning"]
	var lead: float = float(z["lead"]) if float(z["lead"]) >= 0.0 else warn
	var q0 := clampf(1.0 - (warn - age) / maxf(0.01, lead), 0.0, 1.0)
	var outer: float = z["r"]
	var inner: float = z["inner"]
	var mid := (outer + inner) * 0.5
	var wide := maxf(16.0, outer - inner)
	var gap: float = z["gap_w"]
	var ga := Hazards.gap_angle(z)
	var nt := clampi(int(TAU * mid / 30.0), 12, 120)
	var id: float = z["id"]
	for k in nt:
		var a := (k + 0.5) / nt * TAU
		if gap > 0.0 and absf(U.adiff(rad_to_deg(a), ga)) < gap * 0.5:
			continue
		var q := Vector2(x + cos(a) * mid, y - sin(a) * mid)
		if not _view.has_point(q):
			continue
		var c: Color = (R[1] as Color) * ((1.1 + 0.4 * fade) if striking else (0.4 + 0.6 * q0))
		bed.flat(_ground(q.x, q.y, 1.0), wide / U.UNITS_PER_M, 36.0 / U.UNITS_PER_M, a, Color(c.r, c.g, c.b, 0.55 * fade if striking else 0.1 + 0.3 * q0))
		if k % 2 == 0 and not striking:
			var s := _h(id, k)
			var e := Vector2(x + cos(a) * outer, y - sin(a) * outer)
			var d: Color = (R[2] as Color)
			dust.up(_ground(e.x, e.y), (24.0 + 14.0 * s) / U.UNITS_PER_M, (10.0 + 18.0 * q0 * s) * U.K_UP / U.UNITS_PER_M,
				_veil(e.x, e.y, Color(d.r, d.g, d.b, 0.18 + 0.35 * q0)), 0.0, s, 0.3)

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

# ---------------------------------------------------------------- the swamp (the Sumpfbehemoth)

## Ground points spread over the shape of a block, about one per spacing x spacing and at most cap: circles in a
## sunflower, rings in rows outside their gap, fans and strips in rows. y is on the ground (the feet of the blocks).
func _sample(z: Dictionary, spacing: float, cap: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	var r: float = z["r"]
	var id: float = z["id"]
	match String(z["shape"]):
		"circle", "mark":
			var n := clampi(int(PI * r * r / (spacing * spacing)), 3, cap)
			for k in n:
				var rr := r * 0.9 * sqrt((k + 0.5) / n)
				var a := k * 2.39996 + id
				out.append(Vector2(x + cos(a) * rr, y - sin(a) * rr))
		"ring":
			var inner: float = z["inner"]
			var band := maxf(8.0, r - inner)
			var rows := maxi(1, int(roundf(band / spacing)))
			var gap: float = z["gap_w"]
			var ga := Hazards.gap_angle(z)
			for row in rows:
				var rr := inner + band * (row + 0.5) / rows
				var nt := clampi(int(TAU * rr / spacing), 8, cap)
				for k in nt:
					var a := (k + 0.5 * row) / nt * TAU + id * 0.37
					if gap > 0.0 and absf(U.adiff(rad_to_deg(a), ga)) < gap * 0.5:
						continue
					out.append(Vector2(x + cos(a) * rr, y - sin(a) * rr))
					if out.size() >= cap:
						return out
		"cone":
			var span: float = z["span"]
			var n2 := clampi(int(r * r * deg_to_rad(span) * 0.5 / (spacing * spacing)), 4, cap)
			for k in n2:
				var rr := r * sqrt((k + 0.5) / n2)
				var a2: float = float(z["angle"]) + (fposmod(k * 0.618034 + id * 0.1, 1.0) - 0.5) * span
				out.append(Vector2(x + U.ldx(rr, a2), y + U.ldy(rr, a2)))
		"line", "area":
			var len: float = r if z["shape"] == "line" else r * 2.0
			var a3: float = z["angle"]
			var sx := x if z["shape"] == "line" else x - U.ldx(r, a3)
			var sy := y if z["shape"] == "line" else y - U.ldy(r, a3)
			var w: float = z["width"]
			var rows2 := maxi(1, int(roundf(w / spacing)))
			var nl := maxi(1, int(len / spacing))
			for row in rows2:
				var off := (row + 0.5) / rows2 * w - w * 0.5
				for k in nl:
					var tt := minf(len - 2.0, (k + 0.5 + 0.5 * (row % 2)) * spacing)
					out.append(Vector2(sx + U.ldx(tt, a3) + U.ldx(off, a3 + 90.0), sy + U.ldy(tt, a3) + U.ldy(off, a3 + 90.0)))
					if out.size() >= cap:
						return out
	return out

## The ground glow of a block: for a circle a disc (with its edge while it strikes), for the other shapes soft spots.
func _floor(z: Dictionary, R: Array, heat: float, pts: PackedVector2Array, every: int, size: float) -> void:
	var soft: Color = (R[2] as Color) * (0.25 + 0.9 * minf(heat, 1.2))
	soft.a = 0.16 + 0.32 * minf(heat, 1.0)
	if z["shape"] in ["circle", "mark"]:
		_bed(z["x"], float(z["y"]) + Hazards.FEET, z["r"], 0.0, soft, heat, R, 1.0)
		return
	for k in range(0, pts.size(), every):
		var q := pts[k]
		if _view.has_point(q):
			bed.flat(_ground(q.x, q.y, 1.0), size / U.UNITS_PER_M, size / U.UNITS_PER_M, 0.0, soft)

## Acid: a pool on the ground that bubbles, a low haze over it; while it warns few bubbles rise, pale.
func _bog(z: Dictionary, el: int, heat: float) -> void:
	var R := ramp(el)
	var id: float = z["id"]
	var warning := heat < 0.45
	var pts := _sample(z, 34.0 if not warning else 52.0, 160)
	_floor(z, R, heat, pts, 3, 120.0)
	var bub: Color = (R[1] as Color) * (0.9 + 0.7 * minf(heat, 1.2))
	for k in pts.size():
		var q := pts[k]
		if not _view.has_point(q):
			continue
		var s := _h(id, k)
		var ph := fposmod(time * (0.7 + 0.6 * s) + s * 5.0, 1.0)
		var sz := (0.06 + 0.2 * s) * (0.3 + 0.7 * ph) * (0.6 if warning else 1.0)
		orbs.up(U.fig3(q.x, q.y, 2.0 + 6.0 * ph) + Vector3(0, world.ground_m(q.x, q.y), 0), sz, sz, Color(bub.r, bub.g, bub.b, (0.3 if warning else 0.75) * (1.0 - ph * ph)))
		if k % 3 == 0 and not warning:
			var c: Color = (R[2] as Color).lerp(R[1], 0.3 * s)
			water.up(_ground(q.x, q.y), (40.0 + 20.0 * s) / U.UNITS_PER_M, (16.0 + 14.0 * s) * U.K_UP / U.UNITS_PER_M, _veil(q.x, q.y, Color(c.r, c.g, c.b, 0.22 * minf(heat, 1.0))), 0.0, s, 0.5)

## Roots: the ground heaves and stirs while they warn, then thorns break out of it, lean outward and sink again.
## rim: the warning glows in the bright tone and gains an edge ring (on dark ramps the soft bed alone stays unseen).
func _roots(z: Dictionary, el: int, heat: float, rim: bool = false) -> void:
	var R := ramp(el)
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	var r: float = z["r"]
	var id: float = z["id"]
	var age: float = z["age"]
	var warn: float = z["warning"]
	if not _view.has_point(Vector2(x, y)):
		return
	if age < warn:
		var q := age / maxf(0.001, warn)
		var soft: Color = (R[1] if rim else R[2] as Color) * (0.25 + 0.6 * q)
		_bed(x, y, r, 0.0, Color(soft.r, soft.g, soft.b, 0.12 + 0.25 * q), 0.2, R, 1.0)
		if rim and q >= 0.3:
			var e: Color = (R[1] as Color) * (0.7 + 0.8 * q)
			bed.flat(_ground(x, y, 1.0), r * 2.1 / U.UNITS_PER_M, r * 2.1 / U.UNITS_PER_M, 0.0, Color(e.r, e.g, e.b, 0.2 + 0.55 * (q - 0.3)), 1.0)
		var c: Color = (ramp(MUD)[2] as Color).lerp(R[3], 0.4)
		for k in 6:
			var rr := r * 0.7 * sqrt((k + 0.5) / 6.0)
			var a := k * 2.39996 + id
			var s := _h(id, k)
			dust.up(_ground(x + cos(a) * rr, y - sin(a) * rr), (22.0 + 12.0 * s) / U.UNITS_PER_M, (6.0 + 16.0 * q * s) * U.K_UP / U.UNITS_PER_M, Color(c.r, c.g, c.b, 0.3 + 0.4 * q), 0.0, s, 0.3)
		return
	var since := age - warn
	var act: float = z["active"]
	var hh := clampf(since / 0.08, 0.0, 1.0) * clampf((act + Hazards.LINGER - since) / 0.3, 0.0, 1.0)
	_bed(x, y, r, 0.0, Color(0, 0, 0, 0), heat, R, 1.0)
	for k in 9:
		var rr := r * 0.78 * sqrt((k + 0.5) / 9.0)
		var a := k * 2.39996 + id
		var s := _h(id + 2.0, k)
		var px := x + cos(a) * rr
		var py := y - sin(a) * rr
		var lean := cos(a) * rr / r * 0.55
		var c: Color = (R[3] as Color).lerp(R[2], 0.45 + 0.45 * s)
		crystals.up(_ground(px, py), (15.0 + 9.0 * s) / U.UNITS_PER_M, (42.0 + 40.0 * s) * hh * U.K_UP / U.UNITS_PER_M, Color(c.r, c.g, c.b, 0.96), lean, s, 0.0)
		if k % 2 == 0:
			var l: Color = R[1]
			crystals.up(_ground(px + 6.0, py + 4.0), 8.0 / U.UNITS_PER_M, (24.0 + 20.0 * s) * hh * U.K_UP / U.UNITS_PER_M, Color(l.r, l.g, l.b, 0.9), lean * 1.3, s + 0.3, 0.0)
	var d: Color = (ramp(MUD)[2] as Color)
	for k in 8:
		var a := k * 0.785 + id
		dust.up(_ground(x + cos(a) * r * 0.9, y - sin(a) * r * 0.9), 30.0 / U.UNITS_PER_M, 22.0 * hh * U.K_UP / U.UNITS_PER_M, Color(d.r, d.g, d.b, 0.55 * hh), 0.0, _h(id, k + 20), 0.35)

## A mushroom: its pod swells on a stalk while it warns, then bursts and throws its spores outward.
func _cap(z: Dictionary, el: int, heat: float) -> void:
	var R := ramp(el)
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	var r: float = z["r"]
	var id: float = z["id"]
	var age: float = z["age"]
	var warn: float = z["warning"]
	if not _view.has_point(Vector2(x, y)):
		return
	var gh := world.ground_m(x, y)
	if age < warn:
		var q := age / maxf(0.001, warn)
		var soft: Color = (R[2] as Color) * (0.3 + 0.5 * q)
		_bed(x, y, r, 0.0, Color(soft.r, soft.g, soft.b, 0.1 + 0.25 * q), 0.2, R, 1.0)
		var st: Color = (R[3] as Color).lerp(ramp(SWAMP)[2], 0.5)
		crystals.up(_ground(x, y), 12.0 / U.UNITS_PER_M, (10.0 + 22.0 * q) * U.K_UP / U.UNITS_PER_M, Color(st.r, st.g, st.b, 0.95), 0.0, 0.5, 0.0)
		var c: Color = (R[1] as Color) * (1.0 + 0.9 * q)
		var sz := 0.3 + 1.0 * q * q
		orbs.up(U.fig3(x, y, 12.0 + 24.0 * q) + Vector3(0, gh, 0), sz, sz, Color(c.r, c.g, c.b, 0.55 + 0.4 * q))
		return
	var p := clampf((age - warn) / maxf(0.001, float(z["active"])), 0.0, 1.0)
	_bed(x, y, r, 0.0, Color(0, 0, 0, 0), heat, R, 1.0)
	for k in 16:
		var a := k * TAU / 16.0 + id
		var s := _h(id, k)
		var rr := r * (0.25 + 0.75 * sqrt(p)) * (0.7 + 0.3 * s)
		var c: Color = (R[2] as Color).lerp(R[1], s)
		water.up(_ground(x + cos(a) * rr, y - sin(a) * rr), (30.0 + 34.0 * p) / U.UNITS_PER_M, (24.0 + 30.0 * s) * U.K_UP / U.UNITS_PER_M, _veil(x + cos(a) * rr, y - sin(a) * rr, Color(c.r, c.g, c.b, 0.75 * (1.0 - 0.5 * p))), (s - 0.5) * 0.4, s, 0.5)
	var f: Color = (R[0] as Color) * 2.2
	orbs.up(U.fig3(x, y, 30.0) + Vector3(0, gh, 0), 1.7 * (1.0 - p) + 0.3, 1.7 * (1.0 - p) + 0.3, Color(f.r, f.g, f.b, 1.0 - p))

## Spores, the poison breath, the petals of the bloom and the closing ring of poison: haze that stands over its shape,
## pale and thin while it warns; motes of spores rise in it while it strikes. The breath streams out of the mouth.
func _cloud(z: Dictionary, el: int, heat: float) -> void:
	var R := ramp(el)
	var id: float = z["id"]
	var warning := heat < 0.45
	var body: Color = R[2]
	var light: Color = R[1]
	if z["shape"] == "cone":
		_breath(z, R, heat)
		return
	var zz := z
	if z["kind"] == "swamp_closing":
		zz = z.duplicate()                   # its band is 900 wide: the haze stands as a wall at its inner edge
		zz["r"] = float(z["inner"]) + 170.0
	var pts := _sample(zz, 42.0 if not warning else 60.0, 420)
	_floor(zz, R, heat, pts, 4, 110.0)
	for k in pts.size():
		var q := pts[k]
		if not _view.has_point(q):
			continue
		var s := _h(id, k)
		var c: Color = body.lerp(light, 0.2 + 0.5 * s)
		var a := (0.1 + 0.35 * heat) if warning else minf(0.8, 0.42 + 0.28 * heat)
		var w := (34.0 + 36.0 * s) * (0.65 + 0.35 * minf(heat, 1.0))
		var h := (22.0 + 32.0 * s) * (0.45 + 0.55 * minf(heat, 1.2))
		water.up(_ground(q.x, q.y), w / U.UNITS_PER_M, h * U.K_UP / U.UNITS_PER_M, _veil(q.x, q.y, Color(c.r, c.g, c.b, a)), (s - 0.5) * 0.4, s, 0.45)
		if not warning and k % 3 == 0:
			var u := fposmod(time * 0.55 + s, 1.0)
			var m: Color = light * 1.6
			orbs.up(U.fig3(q.x, q.y, 10.0 + 60.0 * u) + Vector3(0, world.ground_m(q.x, q.y), 0), 0.1, 0.1, Color(m.r, m.g, m.b, (1.0 - u) * 0.8))

## The poison breath: it gathers near the mouth while it warns, then streams out over its whole fan.
func _breath(z: Dictionary, R: Array, heat: float) -> void:
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	var r: float = z["r"]
	var span: float = z["span"]
	var ang: float = z["angle"]
	var id: float = z["id"]
	var warning := heat < 0.45
	var n := 70 if warning else 150
	for k in n:
		var s := _h(id, k)
		var u := fposmod(sqrt((k + 0.5) / n) + time * 0.5 * (0.8 + 0.4 * s), 1.0)
		var rr := r * u * (0.35 if warning else 1.0)
		var a2 := ang + (fposmod(k * 0.618034 + id * 0.1, 1.0) - 0.5) * span
		var q := Vector2(x + U.ldx(rr, a2), y + U.ldy(rr, a2))
		if not _view.has_point(q):
			continue
		var c: Color = (R[2] as Color).lerp(R[1], 0.25 + 0.45 * s)
		var al := (0.12 + 0.3 * heat) if warning else minf(0.8, 0.45 + 0.25 * heat) * clampf((1.0 - u) * 4.0, 0.0, 1.0)
		var w := (24.0 + 46.0 * u) * (0.8 + 0.4 * s)
		water.up(_ground(q.x, q.y), w / U.UNITS_PER_M, (18.0 + 30.0 * u + 14.0 * s) * U.K_UP / U.UNITS_PER_M, _veil(q.x, q.y, Color(c.r, c.g, c.b, al)), (s - 0.5) * 0.5, s, 0.5)
		if not warning and k % 5 == 0:
			bed.flat(_ground(q.x, q.y, 1.0), 80.0 / U.UNITS_PER_M, 80.0 / U.UNITS_PER_M, 0.0, Color((R[2] as Color).r * 0.6, (R[2] as Color).g * 0.6, (R[2] as Color).b * 0.6, 0.35))

## The mud wave: its lane darkens while it warns, then a wall of mud rolls along it and leaves the ground wet.
func _mud(z: Dictionary, el: int, heat: float) -> void:
	var R := ramp(el)
	var a: float = z["angle"]
	var w: float = z["width"]
	var id: float = z["id"]
	var age: float = z["age"]
	var warn: float = z["warning"]
	var ox: float = z["wave_x"]
	var oy: float = float(z["wave_y"]) + Hazards.FEET
	var total: float = float(z["wave"]) + float(z["r"])
	var q := clampf(age / maxf(0.001, warn), 0.0, 1.0)
	var lane_a := (0.16 + 0.34 * q) if age < warn else 0.25 * minf(heat, 1.0)
	var lc: Color = (R[2] as Color).lerp(R[1], 0.4)
	for k in int(total / 90.0):
		var tt := (k + 0.5) * 90.0
		var lp := Vector2(ox + U.ldx(tt, a), oy + U.ldy(tt, a))
		if _view.has_point(lp):
			bed.flat(_ground(lp.x, lp.y, 1.0), 110.0 / U.UNITS_PER_M, (w + 20.0) / U.UNITS_PER_M, deg_to_rad(a), Color(lc.r, lc.g, lc.b, lane_a))
	var fx := float(z["x"]) + U.ldx(float(z["r"]) * 0.5, a)
	var fy := float(z["y"]) + Hazards.FEET + U.ldy(float(z["r"]) * 0.5, a)
	var rise := 1.0 if age >= warn else q * q * 0.5            # the wall gathers at its start while it warns
	var fade := minf(heat, 1.0) if age >= warn else 1.0
	if _view.has_point(Vector2(fx, fy)):
		# the foot of the wall: a light band across the lane, so its front and width read on the floor
		var band: Color = (R[1] as Color) * 0.9
		bed.flat(_ground(fx, fy, 1.0), 44.0 / U.UNITS_PER_M, (w + 10.0) / U.UNITS_PER_M, deg_to_rad(a), Color(band.r, band.g, band.b, 0.5 * rise * fade))
	for j in 14:
		var off := (j + 0.5) / 14.0 * w - w * 0.5
		var s := _h(id, j)
		var px := fx + U.ldx(off, a + 90.0)
		var py := fy + U.ldy(off, a + 90.0)
		if not _view.has_point(Vector2(px, py)):
			continue
		var c: Color = (R[2] as Color).lerp(R[1], 0.15 + 0.55 * s)
		dust.up(_ground(px, py), (40.0 + 14.0 * s) / U.UNITS_PER_M, (62.0 + 40.0 * s) * rise * fade * U.K_UP / U.UNITS_PER_M, _veil(px, py, Color(c.r, c.g, c.b, 0.92 * fade)), (s - 0.5) * 0.3, s, 0.6)
		var sp: Color = (R[1] as Color)
		dust.up(_ground(px + U.ldx(14.0, a), py + U.ldy(14.0, a)), 24.0 / U.UNITS_PER_M, (34.0 + 24.0 * s) * rise * fade * U.K_UP / U.UNITS_PER_M, _veil(px, py, Color(sp.r, sp.g, sp.b, 0.6 * fade)), (s - 0.5) * 0.5, s + 0.4, 0.8)
	if age >= warn:
		var wet: Color = (R[2] as Color) * 0.8
		for k in 4:
			var tb := -(k + 1) * 65.0
			var wp := Vector2(fx + U.ldx(tb, a), fy + U.ldy(tb, a))
			if _view.has_point(wp) and U.pdist(wp.x, wp.y, ox, oy) > 40.0:
				bed.flat(_ground(wp.x, wp.y, 1.0), 70.0 / U.UNITS_PER_M, (w + 10.0) / U.UNITS_PER_M, deg_to_rad(a), Color(wet.r, wet.g, wet.b, 0.4 * fade * (1.0 - k * 0.22)))

# ---------------------------------------------------------------- ice, and fire with ice (the Zwillingshexen)

## Ice: the ground of a block freezes. While it warns a pale rime spreads and small crystals rise in it; when it
## strikes, shards break out over its whole shape, leaning outward, the rime brightens with its edge and a low cold mist
## drifts; then they sink. A block of every boss (the hydra keeps the ice of its own heads). embers: glowing motes rise
## in the ice (the witches' burning frost).
func _frost(z: Dictionary, el: int, heat: float, tall: float, embers: bool) -> void:
	var R := ramp(el)
	var id: float = z["id"]
	var age: float = z["age"]
	var warn: float = z["warning"]
	var warning := age < warn
	var pts := _sample(z, 36.0 if not warning else 50.0, 260)
	_floor(z, R, heat, pts, 3, 110.0)
	var hh := 0.0
	if warning:
		var q := age / maxf(0.001, warn)
		hh = 0.12 + 0.25 * q * q
	else:
		var since := age - warn
		hh = clampf(since / 0.08, 0.0, 1.0) * clampf((float(z["active"]) + Hazards.LINGER - since) / 0.35, 0.0, 1.0)
	var cx: float = z["x"]
	var E := ramp(0)
	if z["shape"] == "ring":                              # its two edges, so the reach of the frost reads
		_hems(z, R, warning, clampf(age / maxf(0.001, warn), 0.0, 1.0), minf(1.0, heat), true, 0.04)
	if z["shape"] in ["line", "area"]:
		# a lane freezes as one band of rime, its crystals stand on it
		var len: float = z["r"] if z["shape"] == "line" else float(z["r"]) * 2.0
		var a3: float = z["angle"]
		var sx: float = cx if z["shape"] == "line" else cx - U.ldx(z["r"], a3)
		var sy: float = float(z["y"]) + Hazards.FEET - (0.0 if z["shape"] == "line" else U.ldy(z["r"], a3))
		var rc: Color = (R[1] as Color).lerp(R[0], 0.2) * (0.35 + 0.9 * minf(heat, 1.2))
		rc.a = 0.16 + 0.34 * minf(heat, 1.0)
		var wl: float = z["width"]
		var edge: Color = (R[0] as Color) * (0.8 + 0.9 * minf(heat, 1.2))
		edge.a = 0.25 + 0.45 * minf(heat, 1.0)
		for k in mini(int(minf(len, 2600.0) / 80.0), 40):
			var t := (k + 0.5) * 80.0
			var bp := Vector2(sx + U.ldx(t, a3), sy + U.ldy(t, a3))
			if not _view.has_point(bp):
				continue
			bed.flat(_ground(bp.x, bp.y, 1.0), 130.0 / U.UNITS_PER_M, (wl + 10.0) / U.UNITS_PER_M, deg_to_rad(a3), rc)
			for side: float in [-1.0, 1.0]:              # its two edges: where the frozen lane ends
				var ep := bp + Vector2(U.ldx(wl * 0.5 * side, a3 + 90.0), U.ldy(wl * 0.5 * side, a3 + 90.0))
				bed.flat(_ground(ep.x, ep.y, 1.5), 96.0 / U.UNITS_PER_M, 10.0 / U.UNITS_PER_M, deg_to_rad(a3), edge)
	for k in pts.size():
		var q := pts[k]
		if not _view.has_point(q):
			continue
		var s := _h(id, k)
		var lean := clampf((q.x - cx) / 320.0, -0.35, 0.35) + (s - 0.5) * 0.2
		var c: Color
		if warning:
			c = (R[3] as Color).lerp(R[2], 0.35 + 0.35 * s)
			c = Color(c.r, c.g, c.b, 0.4 + heat)
		else:
			c = (R[1] as Color).lerp(R[0], 0.15 + 0.5 * s) * (0.95 + 0.35 * minf(heat, 1.2))   # near white: ice reads on a blue floor
			c.a = 0.95
		crystals.up(_ground(q.x, q.y), (12.0 + 9.0 * s) * (0.7 if warning else 1.0) / U.UNITS_PER_M,
			(34.0 + 38.0 * s) * tall * hh * U.K_UP / U.UNITS_PER_M, _veil(q.x, q.y, c), lean, s, 0.0)
		if warning:
			continue
		if k % 2 == 0:
			var l: Color = (R[0] as Color) * 1.25
			crystals.up(_ground(q.x + 5.0, q.y + 3.0), 6.0 / U.UNITS_PER_M, (18.0 + 18.0 * s) * tall * hh * U.K_UP / U.UNITS_PER_M,
				_veil(q.x, q.y, Color(l.r, l.g, l.b, 0.9)), lean * 1.3, s + 0.3, 0.0)
		if k % 4 == 1:
			var m: Color = R[1]
			water.up(_ground(q.x, q.y), (44.0 + 26.0 * s) / U.UNITS_PER_M, (10.0 + 12.0 * s) * U.K_UP / U.UNITS_PER_M,
				_veil(q.x, q.y, Color(m.r, m.g, m.b, 0.2 * minf(heat, 1.0))), (s - 0.5) * 0.3, s, 0.4)
		if k % 5 == 2 and sin(time * 5.0 + s * 40.0) > 0.55:
			var tw: Color = (R[0] as Color) * 2.4                 # a glint on a shard
			orbs.up(U.fig3(q.x, q.y, 20.0 + 30.0 * s) + Vector3(0, world.ground_m(q.x, q.y), 0), 0.12, 0.12, Color(tw.r, tw.g, tw.b, 0.8 * hh))
		if embers and k % 3 == 0:
			var u := fposmod(time * 0.7 + s, 1.0)
			var ec: Color = (E[1] as Color) * 2.0
			orbs.up(U.fig3(q.x, q.y, 6.0 + 46.0 * u) + Vector3(0, world.ground_m(q.x, q.y), 0), 0.11, 0.11, Color(ec.r, ec.g, ec.b, (1.0 - u) * 0.85))

## Fire and ice in one block (the witches' ring, their blast and their dual nova): one half burns, the other freezes.
## The seam lies at the gap of a ring and turns with it; a block without a gap turns its halves slowly.
func _duo(z: Dictionary, heat: float) -> void:
	var F := ramp(0)
	var I := ramp(1)
	var id: float = z["id"]
	var warning := heat < 0.45
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	var ga := Hazards.gap_angle(z) if float(z["gap_w"]) > 0.0 else time * 30.0 + id * 37.0
	var pts := _sample(z, 30.0 if not warning else 44.0, 320)
	var th := 44.0 * (0.25 + 0.75 * minf(heat, 1.3))
	var tw := 30.0 * (0.7 + 0.3 * minf(heat, 1.0))
	var hh := 0.2 + 0.25 * heat if warning else minf(1.0, heat)
	for k in pts.size():
		var q := pts[k]
		if not _view.has_point(q):
			continue
		var s := _h(id, k)
		var hot := U.adiff(U.pdir(x, y, q.x, q.y), ga) > 0.0
		var R := F if hot else I
		if hot:
			_flame(q.x, q.y, tw, th * (0.6 + 0.6 * s), _tongue_col(R, heat, s), s)
		else:
			var c: Color = (R[3] as Color).lerp(R[2], 0.35 + 0.35 * s) if warning else (R[1] as Color).lerp(R[0], 0.15 + 0.5 * s) * (0.95 + 0.35 * minf(heat, 1.2))
			c.a = (0.4 + heat) if warning else 0.95
			crystals.up(_ground(q.x, q.y), (12.0 + 9.0 * s) / U.UNITS_PER_M, (34.0 + 36.0 * s) * hh * U.K_UP / U.UNITS_PER_M, _veil(q.x, q.y, c), (s - 0.5) * 0.3, s, 0.0)
		if k % 3 == 0:
			var bc: Color = (R[2] as Color) * (0.25 + 0.9 * minf(heat, 1.2))
			bed.flat(_ground(q.x, q.y, 1.0), 90.0 / U.UNITS_PER_M, 90.0 / U.UNITS_PER_M, 0.0, Color(bc.r, bc.g, bc.b, 0.16 + 0.32 * minf(heat, 1.0)))

## The beam between the witches' hands (twins_link): it hangs in the air from hand to hand, from fire to ice, and light
## falls from it onto its lane on the ground, where it strikes. While it warns a thin thread over a pale lane.
func _link(z: Dictionary, heat: float) -> void:
	var b: Dictionary = sim.bosses.by_hid(int(z["owner"]))
	if b.is_empty():
		return
	var F := ramp(0)
	var I := ramp(1)
	var id: float = z["id"]
	var age: float = z["age"]
	var warn: float = z["warning"]
	var warning := age < warn
	var q := clampf(age / maxf(0.001, warn), 0.0, 1.0)
	var a: float = z["angle"]
	var r: float = z["r"]
	var w: float = z["width"]
	var s0 := Vector2(z["x"], float(z["y"]) + Hazards.FEET)
	var s1 := s0 + Vector2(U.ldx(r, a), U.ldy(r, a))
	var h0: float = TWINS.hand_height(b, 0)
	var h1: float = TWINS.hand_height(b, 1)
	var n := clampi(int(r / 40.0), 2, 70)
	for k in n:                                       # its lane on the ground: overlapping glows, one band
		var f := (k + 0.5) / n
		var p := s0.lerp(s1, f)
		if not _view.has_point(p):
			continue
		var c: Color = (F[2] as Color).lerp(I[2], f) * ((0.5 + 0.8 * q) if warning else (1.0 + 0.6 * minf(heat, 1.2)))
		c.a = (0.12 + 0.2 * q) if warning else 0.5
		bed.flat(_ground(p.x, p.y, 1.0), 110.0 / U.UNITS_PER_M, (w + 30.0) / U.UNITS_PER_M, deg_to_rad(a), c)
		if not warning and k % 2 == 0:
			var e: Color = (F[1] as Color).lerp(I[1], f) * 1.3
			bed.flat(_ground(p.x, p.y, 1.5), 90.0 / U.UNITS_PER_M, w * 0.6 / U.UNITS_PER_M, deg_to_rad(a), Color(e.r, e.g, e.b, 0.55))
	var m := clampi(int(r / 6.0), 6, 220)
	for k in m:                                       # the thread, then the stream in the air
		var f := (k + 0.5) / m
		var p := s0.lerp(s1, f)
		if not _view.has_point(p):
			continue
		var col: Color = (F[1] as Color).lerp(I[1], f)
		var P3 := U.fig3(p.x, p.y, lerpf(h0, h1, f)) + Vector3(0, world.ground_m(p.x, p.y), 0)
		if warning:
			if k % 2 == 0:
				var c := col * (1.0 + 1.2 * q)
				orbs.up(P3, 0.1 + 0.1 * q, 0.1 + 0.1 * q, Color(c.r, c.g, c.b, 0.2 + 0.4 * q))
		else:
			var c := col * (1.6 + 0.3 * sin(time * 30.0 + k * 0.9)) * minf(1.0, heat + 0.2)
			orbs.up(P3, 0.55, 0.55, Color(c.r, c.g, c.b, 0.28))
			if k % 2 == 0:
				orbs.up(P3, 0.2, 0.2, Color(1.8, 1.7, 1.9, 0.75))
	if warning:
		return
	for k in 26:                                      # light falls from the stream onto its lane
		var s := _h(id, k)
		var f := fposmod(s + time * 0.13 * (0.5 + s), 1.0)
		var u := fposmod(time * (1.2 + s) + s * 3.0, 1.0)
		var p := s0.lerp(s1, f)
		if not _view.has_point(p):
			continue
		var col: Color = (F[0] as Color).lerp(I[0], f) * 1.8
		orbs.up(U.fig3(p.x, p.y, lerpf(h0, h1, f) * (1.0 - u)) + Vector3(0, world.ground_m(p.x, p.y), 0), 0.1, 0.1, Color(col.r, col.g, col.b, (1.0 - u) * 0.8))

# ---------------------------------------------------------------- silk (the court bosses)

## A thread (the court bosses): one slack strand at the height of her knees while it warns, its loops pulling straight
## and trembling in the last fifth of it; once it strikes a bright taut bundle of strands in a soft halo over a pale lane
## on the ground, then it fades. Lines and rings (the closing ring of the last phase) alike. A torn end (Hazards.tear)
## recoils along what is left, and the last stretch before it hangs slack down to the ground.
func _thread(z: Dictionary, el: int, heat: float) -> void:
	var R := ramp(el)
	var age: float = z["age"]
	var warn: float = z["warning"]
	var warning := age < warn
	var lead: float = float(z["lead"]) if float(z["lead"]) >= 0.0 else warn
	var p := clampf(1.0 - (warn - age) / maxf(0.01, lead), 0.0, 1.0) if warning else 1.0
	var w: float = z["width"]
	var b: Dictionary = sim.bosses.by_hid(int(z["owner"]))
	var now: float = b.get("clock", 0.0)
	var step := 8.0 if warning else 12.0               # the slack loops need the finer steps
	var T := _trace(z, step)
	var pts: PackedVector2Array = T["pts"]
	var across: PackedVector2Array = T["across"]
	var along: PackedFloat32Array = T["along"]
	var joined: PackedByteArray = T["joined"]
	var length: float = T["length"]
	w = T["width"]
	var n := pts.size()
	if n == 0:
		return
	var loops := maxf(2.0, roundf(length / 110.0))
	var bundle := 1 if warning else clampi(int(w / 8.0), 2, 5)
	var fade := minf(1.0, heat) if not warning else 1.0
	var trem := (p - 0.8) / 0.2 if warning and p > 0.8 else 0.0
	var snap0: float = z.get("snap_start", INF)
	var snap1: float = z.get("snap_end", INF)
	var lit: Color = (R[0] as Color)
	var soft: Color = (R[1] as Color)
	# an end that holds on no cocoon (or other anchor of its owner) and is not torn is pinned to the floor
	var pin0 := false
	var pin1 := false
	if z["shape"] == "line":
		var A: Array = b.get("court", {}).get("anchors", [])
		var e0 := Vector2(z["x"], z["y"])
		var e1 := e0 + Vector2(U.ldx(length, z["angle"]), U.ldy(length, z["angle"]))
		pin0 = snap0 == INF and not A.any(func(q): return (q as Vector2).distance_to(e0) < 30.0)
		pin1 = snap1 == INF and not A.any(func(q): return (q as Vector2).distance_to(e1) < 30.0)
	var seen := PackedByteArray()
	seen.resize(n)
	var hs := PackedFloat32Array()
	hs.resize(n)
	var offs := PackedFloat32Array()
	offs.resize(n)
	for k in n:
		var q := pts[k]
		seen[k] = 1 if _view.has_point(q) else 0
		var u := float(k) / maxf(1.0, n - 1)
		var h := THREAD_H
		var off := 0.0
		if warning:
			var loop := sin(PI * u * loops)
			off = loop * 17.0 * (1.0 - p) + sin(time * 70.0 + k) * 1.5 * trem
			h = THREAD_H - absf(loop) * 10.0 * (1.0 - p)
		var d0 := u * length
		if now >= snap0:
			h *= clampf(d0 / 40.0, 0.0, 1.0)
		if now >= snap1:
			h *= clampf((length - d0) / 40.0, 0.0, 1.0)
		if pin0:
			h = lerpf(2.0, h, clampf(d0 / 26.0, 0.0, 1.0))
		if pin1:
			h = lerpf(2.0, h, clampf((length - d0) / 26.0, 0.0, 1.0))
		hs[k] = h
		offs[k] = off
		if seen[k] == 1 and k % 3 == 0:               # its lane on the ground: overlapping soft pieces, one band
			var lc: Color = soft * ((0.5 + 0.6 * p) if warning else (0.9 + 0.4 * fade))
			lc.a = (0.05 + 0.12 * p) if warning else 0.36 * fade
			var piece := step * 3.0 + 26.0
			var at := q
			if z["shape"] == "line":                   # no piece reaches past the ends of the thread
				piece = minf(piece, length)
				at = pts[0] + (pts[n - 1] - pts[0]).normalized() * clampf(d0, piece * 0.5, length - piece * 0.5)
			bed.flat(_ground(at.x, at.y, 1.0), piece / U.UNITS_PER_M, (w + 12.0) / U.UNITS_PER_M, deg_to_rad(along[k]), lc)
	for s in bundle:
		var so := 0.0 if warning else ((s + 0.5) / bundle - 0.5) * w * 0.55
		var prev := Vector3.ZERO
		for k in n:
			var q := pts[k]
			var nv := across[k]
			var o := offs[k] + so
			var P3 := U.fig3(q.x + nv.x * o, q.y + nv.y * o, hs[k] + (0.0 if warning else float(s % 2) * 2.0)) + Vector3(0, world.ground_m(q.x, q.y), 0)
			if k > 0 and joined[k] == 1 and (seen[k] == 1 or seen[k - 1] == 1):
				if warning:
					var c: Color = (R[2] as Color).lerp(soft, 0.5) * (0.9 + 0.9 * p)
					strands.seg(prev, P3, 0.022 + 0.018 * p, Color(c.r, c.g, c.b, 0.4 + 0.5 * p))
					if k % 2 == 0:
						strands.seg(prev, P3, 0.14, Color(c.r, c.g, c.b, 0.05 + 0.1 * p), 1.0)
				else:
					var c: Color = lit * (1.45 + 0.3 * sin(time * 9.0 + k * 0.7 + s)) * fade
					strands.seg(prev, P3, 0.032, Color(c.r, c.g, c.b, 0.9 * fade))
					if s == 0:
						var g: Color = soft * 1.2
						var mid := U.fig3(q.x, q.y, hs[k]) + Vector3(0, world.ground_m(q.x, q.y), 0)
						var mp := U.fig3(pts[k - 1].x, pts[k - 1].y, hs[k - 1]) + Vector3(0, world.ground_m(pts[k - 1].x, pts[k - 1].y), 0)
						strands.seg(mp, mid, (w * 0.9 + 10.0) / U.UNITS_PER_M, Color(g.r, g.g, g.b, 0.2 * fade), 1.0)
			prev = P3
	for e in 2:                                       # the knot of a pinned end on the floor
		var q := pts[0] if e == 0 else pts[n - 1]
		if (pin0 if e == 0 else pin1) and _view.has_point(q):
			var c: Color = lit * ((0.9 + 0.8 * p) if warning else 1.7 * fade)
			orbs.up(U.fig3(q.x, q.y, 2.0) + Vector3(0, world.ground_m(q.x, q.y), 0), 0.13, 0.13, Color(c.r, c.g, c.b, (0.4 + 0.4 * p) if warning else 0.9 * fade))
			bed.flat(_ground(q.x, q.y, 1.0), 22.0 / U.UNITS_PER_M, 22.0 / U.UNITS_PER_M, 0.0, Color(soft.r, soft.g, soft.b, 0.3 * (p if warning else fade)), 1.0)
	if not warning:
		for s in 3:                                   # light runs along the taut thread
			var f := fposmod(time * 0.9 + s * 0.33 + float(z["id"]) * 0.17, 1.0)
			var q := pts[mini(n - 1, int(f * n))]
			if _view.has_point(q):
				var c: Color = lit * 2.2 * fade
				orbs.up(U.fig3(q.x, q.y, THREAD_H) + Vector3(0, world.ground_m(q.x, q.y), 0), 0.16, 0.16, Color(c.r, c.g, c.b, 0.9 * fade))
	# a torn end recoils along what is left of the thread (court_draw_hazard: loose ends)
	for e in 2:
		var snap := snap0 if e == 0 else snap1
		var f := clampf((now - snap) / 0.48, 0.0, 1.0)
		if snap == INF or f >= 1.0 or z["shape"] != "line":
			continue
		var end := pts[0] if e == 0 else pts[n - 1]
		var inward := Vector2(U.ldx(1.0, z["angle"]), U.ldy(1.0, z["angle"])) * (1.0 if e == 0 else -1.0)
		var prev := Vector3.ZERO
		for k in 7:
			var d := minf(length, k * 8.0 + 32.0 * f)
			var wob := sin(f * TAU + k * 0.5) * 7.0 * (1.0 - f)
			var q := end + inward * d + across[0] * wob
			var P3 := U.fig3(q.x, q.y, THREAD_H * (1.0 - f) * 0.8) + Vector3(0, world.ground_m(q.x, q.y), 0)
			if k > 0:
				var c: Color = lit * 1.6
				strands.seg(prev, P3, 0.03, Color(c.r, c.g, c.b, 1.0 - f))
			prev = P3

## The points of a strip or of the middle of a ring's band, about step apart (y on the ground): where each lies, the way
## across it and along it (degrees), whether it hangs on the one before it (not across a gap), the length and the width.
func _trace(z: Dictionary, step: float) -> Dictionary:
	var pts := PackedVector2Array()
	var across := PackedVector2Array()
	var along := PackedFloat32Array()
	var joined := PackedByteArray()
	var x: float = z["x"]
	var y0 := float(z["y"]) + Hazards.FEET
	var length := 0.0
	var w: float = z["width"]
	if z["shape"] == "ring":
		w = float(z["r"]) - float(z["inner"])
		var rr := float(z["r"]) - w * 0.5
		var gap: float = z["gap_w"]
		var ga := Hazards.gap_angle(z)
		var nr := clampi(int(TAU * rr / step), 12, 420)
		var was := false
		for k in nr + 1:                               # once round, the last point back on the first
			var a := (k % nr + 0.5) / nr * TAU
			if gap > 0.0 and absf(U.adiff(rad_to_deg(a), ga)) < gap * 0.5:
				was = false
				continue
			pts.append(Vector2(x + cos(a) * rr, y0 - sin(a) * rr))
			across.append(Vector2(cos(a), -sin(a)))
			along.append(rad_to_deg(a) + 90.0)
			joined.append(1 if was else 0)
			was = true
		length = TAU * rr
	else:
		var la: float = z["angle"]
		length = z["r"]
		var nl := clampi(int(length / step) + 1, 2, 420)
		var dv := Vector2(U.ldx(1.0, la), U.ldy(1.0, la))
		var nv := Vector2(U.ldx(1.0, la + 90.0), U.ldy(1.0, la + 90.0))
		for k in nl:
			pts.append(Vector2(x, y0) + dv * (float(k) / (nl - 1) * length))
			across.append(nv)
			along.append(la)
			joined.append(0 if k == 0 else 1)
	return {"pts": pts, "across": across, "along": along, "joined": joined, "length": length, "width": w}

## A stab along a strip (the queen's Doppelstich): while it warns a row of pale points on the ground runs to where it
## will strike and light gathers there; when it strikes a bright spike drives from the height of her forelegs down into
## that place in 0.08 s, dust bursts from it and the ground glows.
func _stab(z: Dictionary, el: int, heat: float) -> void:
	var R := ramp(el)
	var age: float = z["age"]
	var warn: float = z["warning"]
	var a: float = z["angle"]
	var r: float = z["r"]
	var s0 := Vector2(z["x"], float(z["y"]) + Hazards.FEET)
	var dv := Vector2(U.ldx(1.0, a), U.ldy(1.0, a))
	var tip := s0 + dv * r
	if age < warn:
		var lead: float = float(z["lead"]) if float(z["lead"]) >= 0.0 else warn
		var p := clampf(1.0 - (warn - age) / maxf(0.01, lead), 0.0, 1.0)
		var nd := maxi(2, int(r / 18.0))
		for k in nd:
			var q := s0 + dv * ((k + 0.5) / nd * r)
			if _view.has_point(q):
				var c: Color = (R[2] as Color) * (0.6 + 0.8 * p)
				bed.flat(_ground(q.x, q.y, 1.0), 16.0 / U.UNITS_PER_M, 16.0 / U.UNITS_PER_M, 0.0, Color(c.r, c.g, c.b, 0.15 + 0.35 * p))
		var g: Color = (R[1] as Color) * (1.0 + 1.5 * p)
		orbs.up(U.fig3(tip.x, tip.y, 6.0) + Vector3(0, world.ground_m(tip.x, tip.y), 0), 0.2 + 0.5 * p, 0.2 + 0.5 * p, Color(g.r, g.g, g.b, 0.3 + 0.5 * p))
		return
	var since := age - warn
	var drive := clampf(since / 0.08, 0.0, 1.0)
	var fade := minf(1.0, heat)
	var front := s0 + dv * (r * drive)
	if _view.has_point(s0) or _view.has_point(front):
		var top := U.fig3(s0.x, s0.y, 46.0) + Vector3(0, world.ground_m(s0.x, s0.y), 0)
		var hit := U.fig3(front.x, front.y, lerpf(46.0, 2.0, drive)) + Vector3(0, world.ground_m(front.x, front.y), 0)
		var c: Color = (R[0] as Color) * 1.7 * fade
		var g: Color = (R[1] as Color) * 1.2
		strands.seg(top, hit, 0.36, Color(g.r, g.g, g.b, 0.22 * fade), 1.0)
		for k in 3:                                   # the spike thins toward its point
			var f0 := k / 3.0
			var f1 := (k + 1) / 3.0
			strands.seg(top.lerp(hit, f0), top.lerp(hit, f1), 0.1 - 0.025 * k, Color(c.r, c.g, c.b, 0.95 * fade))
	if drive < 1.0 or not _view.has_point(tip):
		return
	var bc: Color = (R[1] as Color) * 1.3
	bed.flat(_ground(tip.x, tip.y, 1.0), 76.0 / U.UNITS_PER_M, 76.0 / U.UNITS_PER_M, 0.0, Color(bc.r, bc.g, bc.b, 0.6 * fade), 1.0)
	for k in 6:
		var s := _h(float(z["id"]), k)
		var ang := k * 1.047 + s
		var rr := 10.0 + since * 120.0 * (0.6 + 0.4 * s)
		var q := tip + Vector2(cos(ang) * rr, -sin(ang) * rr * 0.6)
		var c: Color = (R[2] as Color).lerp(R[1], s)
		dust.up(_ground(q.x, q.y), (26.0 + 14.0 * s) / U.UNITS_PER_M, (16.0 + 20.0 * s) * U.K_UP / U.UNITS_PER_M, Color(c.r, c.g, c.b, 0.6 * fade), 0.0, s, 0.3)

## A bale that swings on a thread (the queen's Pendelkokon): a painted piece of its owner hangs over the block's middle
## and swings with it, tipping with its speed, its thread rising out of the picture and its shadow running beneath;
## while it warns it hangs still and dim at the start of its way, which shows as a faint row on the ground.
## A moon (the Grabastronom's) rolls instead, turning, just over the ground and without a thread (_moon).
func _bale(z: Dictionary, el: int, heat: float, part: int, moon: bool = false) -> void:
	var b: Dictionary = sim.bosses.by_hid(int(z["owner"]))
	if b.is_empty():
		return
	if moon:
		_moon(z, el, heat, part, b)
		return
	var R := ramp(el)
	var fig := _figure((b["def"] as BossDef).id + "_parts")
	var x: float = z["x"]
	var y := float(z["y"]) + Hazards.FEET
	var age: float = z["age"]
	var warn: float = z["warning"]
	var warning := age < warn
	var P: Dictionary = z.get("path", {})
	var tilt := 0.0
	if not warning and not P.is_empty():
		var p := clampf((age - warn) / maxf(0.01, float(z["active"])), 0.0, 1.0)
		tilt = -0.35 * sin(TAU * p) * signf(float(P["tx"]) - float(P["cx"]))
	if warning and not P.is_empty():
		var a := Vector2(P["cx"], float(P["cy"]) + Hazards.FEET)
		var e := Vector2(P["tx"], float(P["ty"]) + Hazards.FEET)
		var q0 := clampf(1.0 - (warn - age) / maxf(0.01, float(z["lead"]) if float(z["lead"]) >= 0.0 else warn), 0.0, 1.0)
		var nd := maxi(2, int(a.distance_to(e) / 26.0))
		for k in nd + 1:
			var q := a.lerp(e, float(k) / nd)
			if _view.has_point(q):
				var c: Color = (R[2] as Color) * (0.6 + 0.6 * q0)
				bed.flat(_ground(q.x, q.y, 1.0), 20.0 / U.UNITS_PER_M, 20.0 / U.UNITS_PER_M, 0.0, Color(c.r, c.g, c.b, 0.22 + 0.4 * q0))
	if not _view.has_point(Vector2(x, y)):
		return
	var gh := world.ground_m(x, y) * U.UNITS_PER_M
	var lit := 0.75 if warning else 1.1 + 0.2 * minf(heat, 1.0)
	fig.add(U.to3(x, y, gh), fig.sheet("piece")[0] + part, false, 0.0, 62.0, Color(lit, lit, lit, tilt), 0.0, false)
	blobs.flat(U.to3(x, y, gh + 1.0), 66.0 / U.UNITS_PER_M, 26.0 / U.UNITS_PER_M, 0.0, Color(1, 1, 1, 0.6))
	_strand_up(Vector2(x, y), gh, 62.0 + PART_HALF - 2.0, 280.0, R)

## The darkness of a ring of night: soft shadows close together over its band, deep while it strikes; stars glint in it.
func _night(z: Dictionary, R: Array, pts: PackedVector2Array, warning: bool, q0: float, fade: float) -> void:
	var band := maxf(24.0, float(z["r"]) - float(z["inner"]))
	var id: float = z["id"]
	for k in pts.size():
		var q := pts[k]
		if not _view.has_point(q):
			continue
		blobs.flat(_ground(q.x, q.y, 1.0), band * 1.5 / U.UNITS_PER_M, band * 1.5 / U.UNITS_PER_M, 0.0, Color(1, 1, 1, (0.5 + 0.5 * q0) if warning else 1.0 * fade))
		if warning and k % 2 == 0:                    # lightly violet, so the band reads before it darkens fully
			var v: Color = R[1]
			bed.flat(_ground(q.x, q.y, 1.0), band * 1.3 / U.UNITS_PER_M, band * 1.3 / U.UNITS_PER_M, 0.0, Color(v.r, v.g, v.b, 0.24 + 0.24 * q0))
		var s := _h(id + 9.0, k)
		var tw := 0.5 + 0.5 * sin(time * (4.0 + 5.0 * s) + k * 2.1)
		if s > 0.55 and tw > 0.3:                     # stars in the dark
			var c: Color = (R[0] as Color) * (1.2 + 1.2 * tw)
			orbs.up(U.fig3(q.x + (s - 0.75) * band, q.y, 4.0 + 30.0 * s) + Vector3(0, world.ground_m(q.x, q.y), 0), 0.06 + 0.06 * tw, 0.06 + 0.06 * tw,
				Color(c.r, c.g, c.b, ((0.3 + 0.4 * q0) if warning else 0.9 * fade) * tw))

## A stone moon on its way (court_draw_hazard, style moon): the painted moon of its owner rolls over the block's middle,
## turning, with its shadow beneath, kicking up dust as it goes. While it warns it waits dim
## where it starts, and its way runs out ahead of it as a faint row on the ground, round its orbit or straight on; a moon
## that leaves an orbit is not shown until it does (the one on the orbit is it), only its way.
func _moon(z: Dictionary, el: int, heat: float, part: int, b: Dictionary) -> void:
	var R := ramp(el)
	var age: float = z["age"]
	var warn: float = z["warning"]
	var warning := age < warn
	var P: Dictionary = z.get("path", {})
	var id: float = z["id"]
	if warning and not P.is_empty():
		var lead: float = float(z["lead"]) if float(z["lead"]) >= 0.0 else warn
		var q0 := clampf(1.0 - (warn - age) / maxf(0.01, lead), 0.0, 1.0)
		var span := Hazards.path_point(P, 0.0).distance_to(Hazards.path_point(P, 0.5)) * 2.0
		if P["orbit"]:
			span = deg_to_rad(absf(float(P["turn"]))) * (float(P["rx"]) + float(P["ry"])) * 0.5
		var nd := clampi(int(span / 30.0), 2, 60)
		for k in range(1, nd + 1):
			var f := float(k) / nd
			if f > q0 + 0.02:
				break                                 # the way runs out as the warning runs
			var q := Hazards.path_point(P, f)
			q.y += Hazards.FEET
			if _view.has_point(q):
				var c: Color = (R[1] as Color) * (0.7 + 0.8 * q0)
				bed.flat(_ground(q.x, q.y, 1.0), 26.0 / U.UNITS_PER_M, 26.0 / U.UNITS_PER_M, 0.0, Color(c.r, c.g, c.b, 0.28 + 0.42 * q0))
		var end := Hazards.path_point(P, 1.0)
		end.y += Hazards.FEET
		if not P["orbit"] and q0 > 0.5 and _view.has_point(end):   # where a thrown moon will go, as wide as it strikes
			var e: Color = (R[1] as Color) * (0.8 + 0.6 * q0)
			var size := float(z["r"]) * 2.0 * 1.12 / U.UNITS_PER_M
			bed.flat(_ground(end.x, end.y, 1.0), size, size, 0.0, Color(e.r, e.g, e.b, 0.25 + 0.4 * (q0 - 0.5)), 1.0)
		if z.get("release", false):
			return
	var x: float = z["x"]
	var y := float(z["y"]) + Hazards.FEET
	if not _view.has_point(Vector2(x, y)):
		return
	var fig := _figure((b["def"] as BossDef).id + "_parts")
	var gh := world.ground_m(x, y) * U.UNITS_PER_M
	var fade := minf(1.0, heat) if not warning else 1.0
	var lit := 0.6 if warning else 0.9 + 0.1 * fade
	var h := MOON_H + 3.0 * sin(time * 3.0 + id)
	var r: float = z["r"]
	fig.add(U.to3(x, y, gh), fig.sheet("piece")[0] + part, false, 0.0, h, Color(lit, lit, lit, -deg_to_rad(age * MOON_SPIN + id * 40.0)), 0.0, false)
	blobs.flat(U.to3(x, y + 6.0, gh + 1.0), r * 2.6 / U.UNITS_PER_M, r * 1.2 / U.UNITS_PER_M, 0.0, Color(1, 1, 1, 1.0 if not warning else 0.5))
	if warning or P.is_empty():
		return
	var p := clampf((age - warn) / maxf(0.01, float(z["active"])), 0.0, 1.0)
	for k in 5:                                       # dust behind it, where it rolled a moment ago
		var q := Hazards.path_point(P, maxf(0.0, p - 0.012 * (k + 1)))
		q.y += Hazards.FEET
		if not _view.has_point(q):
			continue
		var s := _h(id, k + floorf(time * 9.0))
		var c: Color = (R[2] as Color).lerp(R[3], 0.3 * s)
		dust.up(_ground(q.x, q.y), (30.0 + 18.0 * s + 6.0 * k) / U.UNITS_PER_M, (16.0 + 14.0 * s) * U.K_UP / U.UNITS_PER_M,
			_veil(q.x, q.y, Color(c.r, c.g, c.b, (0.5 - 0.08 * k) * fade)), (s - 0.5) * 0.4, s, 0.3)

## A sweeping veil (the queen's Schleiersaum): translucent gauze over the band of a ring outside its gap, turning with
## it; pale and thin while it warns, light and dense when it sweeps, bright threads along both its hems.
## night (the Grabastronom's Finsternis): darkness instead, the ground under the band falling dark, dark smoke over it
## with stars glinting in it, its hems lying pale on the ground.
func _gauze(z: Dictionary, el: int, heat: float, night: bool = false, low: bool = false, hem: int = 0, hem_w: float = 0.0) -> void:
	var R := ramp(el)
	var id: float = z["id"]
	var age: float = z["age"]
	var warn: float = z["warning"]
	var warning := age < warn
	var q0 := clampf(age / maxf(0.01, warn), 0.0, 1.0)
	var pts := _sample(z, 44.0 if warning else 30.0, 320)
	if night:
		_night(z, R, pts, warning, q0, minf(1.0, heat))
	else:
		_floor(z, R, heat, pts, 3, 90.0)
	var lean := 0.4 * signf(float(z["spin"])) if float(z["spin"]) != 0.0 else 0.0
	var fade := minf(1.0, heat)
	for k in pts.size():
		var q := pts[k]
		if not _view.has_point(q):
			continue
		var s := _h(id, k)
		var c: Color = (R[2] as Color).lerp(R[1], 0.3 + 0.5 * s) * (0.4 + 0.3 * minf(heat, 1.2))
		c.a = (0.1 + 0.22 * q0) if warning else 0.28 * fade
		if night:
			c.a = (0.42 + 0.4 * q0) if warning else 0.75 * fade
		dust.up(_ground(q.x, q.y), (40.0 + 24.0 * s) / U.UNITS_PER_M, (18.0 + 30.0 * s) * (0.5 if warning else 1.0) * (0.8 if night else 1.0) * U.K_UP / U.UNITS_PER_M,
			_veil(q.x, q.y, c), lean + (s - 0.5) * 0.2, s, 0.3)
	if z["shape"] == "ring":
		var thick := hem_w if hem_w > 0.0 else (0.045 if night or low else 0.03)
		_hems(z, R, warning, q0, fade, night or low, thick, hem, 1.8 if night else 1.0)

## Bright threads along both hems of a ring, broken by its gap: over the ground as a veil hangs, or lying on it (low);
## on the ground the edges of the gap are marked across the band, so the way out reads. The thread takes the colour R[hem]
## (a pale one is lost on lit stone).
func _hems(z: Dictionary, R: Array, warning: bool, q0: float, fade: float, low: bool, thick: float, hem: int = 0, loud: float = 1.0) -> void:
	var rr: float = z["r"]
	var gap: float = z["gap_w"]
	var ga := Hazards.gap_angle(z)
	var x: float = z["x"]
	var y := float(z["y"]) + Hazards.FEET
	var c: Color = (R[hem] as Color) * ((0.5 + 0.4 * q0) if warning else 0.85 * fade)
	var alpha := minf(1.0, (0.2 + 0.35 * q0) * loud) if warning else 0.55 * fade
	for edge in 2:
		var hr: float = rr if edge == 0 else float(z["inner"])
		if hr <= 1.0:
			continue
		var dim := 1.0 if edge == 0 else 0.7
		var nh := clampi(int(TAU * hr / 9.0), 12, 300)
		var prev := Vector3.ZERO
		var was := false
		for k in nh + 1:
			var a := (k % nh + 0.5) / nh * TAU
			var q := Vector2(x + cos(a) * hr, y - sin(a) * hr)
			if gap > 0.0 and absf(U.adiff(rad_to_deg(a), ga)) < gap * 0.5:
				was = false
				continue
			var hh := 1.5 if low else 10.0 + 4.0 * sin(time * 6.0 + k * 0.4 + edge)
			var P3 := U.fig3(q.x, q.y, hh) + Vector3(0, world.ground_m(q.x, q.y), 0)
			if was and _view.has_point(q):
				strands.seg(prev, P3, thick, Color(c.r * dim, c.g * dim, c.b * dim, alpha * dim))
			prev = P3
			was = true
	if not low or gap <= 0.0:
		return
	var inner := maxf(0.0, float(z["inner"]))
	for side: float in [-0.5, 0.5]:                   # the edges of the gap, across the band
		var a := deg_to_rad(ga + gap * side)
		var q0p := Vector2(x + cos(a) * inner, y - sin(a) * inner)
		var q1p := Vector2(x + cos(a) * rr, y - sin(a) * rr)
		if _view.has_point(q0p) or _view.has_point(q1p):
			strands.seg(U.fig3(q0p.x, q0p.y, 1.5) + Vector3(0, world.ground_m(q0p.x, q0p.y), 0),
				U.fig3(q1p.x, q1p.y, 1.5) + Vector3(0, world.ground_m(q1p.x, q1p.y), 0), thick * 1.5, Color(c.r, c.g, c.b, minf(1.0, alpha * 1.2)))

# ---------------------------------------------------------------- glass and light (the Glasheilige)

## The painted shots of a boss (PAINTED_SHOTS): a piece of its owner in each of them over its glow, a shard of glass with
## its point along its flight, a star that turns.
func _painted_shots() -> void:
	var S := sim.shots
	for i in S.n:
		if not PAINTED_SHOTS.has(S.fam[i]):
			continue
		var gx := S.x[i]
		var gy := S.y[i] + Hero.CORE_H
		if not _view.has_point(Vector2(gx, gy)):
			continue
		var P: Array = PAINTED_SHOTS[S.fam[i]]
		var parts := _figure(P[0])
		var turn: float = P[4]
		var tilt := -deg_to_rad(time * turn + i * 37.0) if turn != 0.0 else -deg_to_rad(rad_to_deg(atan2(-S.vy[i], S.vx[i])) - 270.0)
		var lit: float = P[3]
		# at the very point of its light (WorldView._shots), so the glow sits in the middle of the piece
		parts.add(U.fig3(gx, gy, Hero.CORE_H) + Vector3(0, sim.map.floor_h(gx, gy) / U.UNITS_PER_M, 0), parts.sheet("piece")[0] + int(P[1]),
			false, 0.0, 0.0, Color(lit, lit, lit, tilt), 0.0, false, P[2])

## A ray of light through glass (her Prisma, Fensterrose, Brechung, Spiegelgang, Bleifenster, Morgenlicht and the closing
## ring of her Glasgericht). It runs level just over the floor of the fight, never up a wall. While it warns, glints
## gather along its lane a quarter at a time (court_draw_hazard: the pieces of a glass line appear as its warning runs
## out); from 54 % of the warning a thin line closes between them and two fine edges show how wide it strikes. When it
## fires a white core runs over a faint gold lane, the light broken at its edges (ruby on one side, violet on the other),
## sparks running along it; a ray that starts at her falls as a shaft from her breast to the floor. A ring is the same
## round its band, broken by its gap. A mirror of glass hangs over the start of a Spiegelgang and throws its ray down.
func _prism(z: Dictionary, el: int, heat: float, mirror: bool, fringe: Array = PRISM_FRINGE) -> void:
	var R := ramp(el)
	var age: float = z["age"]
	var warn: float = z["warning"]
	var warning := age < warn
	var lead: float = float(z["lead"]) if float(z["lead"]) >= 0.0 else warn
	var p := clampf(1.0 - (warn - age) / maxf(0.01, lead), 0.0, 1.0) if warning else 1.0
	var fade := minf(1.0, heat) if not warning else 1.0
	var ring: bool = z["shape"] == "ring"
	var T := _trace(z, 24.0 if ring else 36.0)
	var pts: PackedVector2Array = T["pts"]
	var across: PackedVector2Array = T["across"]
	var along: PackedFloat32Array = T["along"]
	var joined: PackedByteArray = T["joined"]
	var w: float = T["width"]
	var length: float = T["length"]
	var n := pts.size()
	if n == 0:
		return
	var id: float = z["id"]
	var white: Color = R[0]
	var gold: Color = R[1]
	var floor_m := world.ground_m(sim.hero.x, sim.hero.y)
	var up := Vector3(0, floor_m, 0)
	var floor_px := floor_m * U.UNITS_PER_M
	# the pieces it is drawn of: a straight ray is one, a ring one per step outside its gap
	var A := PackedVector2Array()
	var B := PackedVector2Array()
	var N := PackedVector2Array()
	var seen := PackedByteArray()
	seen.resize(n)
	for k in n:
		seen[k] = 1 if _view.has_point(pts[k]) else 0
	if ring:
		for k in range(1, n):
			if joined[k] == 1 and (seen[k] == 1 or seen[k - 1] == 1):
				A.append(pts[k - 1])
				B.append(pts[k])
				N.append((across[k - 1] + across[k]).normalized())
	else:
		A.append(pts[0])
		B.append(pts[n - 1])
		N.append(across[0])
	for k in range(0, n, 2 if ring else 1):           # its lane on the ground
		if seen[k] == 0:
			continue
		var lc: Color = gold * ((0.5 + 0.7 * p) if warning else (0.8 + 0.4 * fade))
		lc.a = (0.04 + 0.14 * p) if warning else 0.26 * fade
		var piece := 74.0
		var at := pts[k]
		if not ring:                                  # no piece reaches past the ends of the ray
			piece = minf(piece, length)
			at = pts[0] + (pts[n - 1] - pts[0]).normalized() * clampf(k * length / maxf(1.0, n - 1), piece * 0.5, length - piece * 0.5)
		bed.flat(U.to3(at.x, at.y, floor_px + 1.0), piece / U.UNITS_PER_M, (w + 14.0) / U.UNITS_PER_M, deg_to_rad(along[k]), _veil(at.x, at.y, lc))
	if mirror:
		_mirror(z, R, p, warning, fade, floor_px)
	if warning:
		for k in n:
			if seen[k] == 0 or k % 2 == 1 or (k % 8) * 0.085 < 0.54 - p:
				continue                              # every second glint, a quarter of them at a time, calm
			var tw := 0.75 + 0.25 * sin(time * 6.0 + k * 1.7 + id)
			var c: Color = white * (0.8 + 1.4 * p) * tw
			var sz := 0.07 + 0.06 * p
			orbs.up(U.fig3(pts[k].x, pts[k].y, PRISM_H) + up, sz, sz, Color(c.r, c.g, c.b, 0.35 + 0.5 * p))
		if p <= 0.54:
			return
		var f := (p - 0.54) / 0.46
		var lc2: Color = gold.lerp(white, 0.5) * (0.8 + 1.2 * p)
		var ec: Color = gold * 1.3
		for j in A.size():
			var a3 := U.fig3(A[j].x, A[j].y, PRISM_H) + up
			var b3 := U.fig3(B[j].x, B[j].y, PRISM_H) + up
			strands.seg(a3, b3, 0.012 + 0.016 * p, Color(lc2.r, lc2.g, lc2.b, f * 0.75))
			for e: float in [-0.5, 0.5]:              # how wide it will strike
				var o := N[j] * (w * e)
				strands.seg(U.fig3(A[j].x + o.x, A[j].y + o.y, 1.5) + up, U.fig3(B[j].x + o.x, B[j].y + o.y, 1.5) + up, 0.012,
					Color(ec.r, ec.g, ec.b, 0.4 * f))
		return
	var core: Color = white * (2.3 + 0.3 * sin(time * 11.0 + id)) * fade
	var halo: Color = gold * 1.2
	var ruby: Color = fringe[0]
	var violet: Color = fringe[1]
	var thick := 0.028 + w * 0.0012
	var side := w * 0.42                              # at the edge of what it hits
	for j in A.size():
		var a3 := U.fig3(A[j].x, A[j].y, PRISM_H) + up
		var b3 := U.fig3(B[j].x, B[j].y, PRISM_H) + up
		strands.seg(a3, b3, thick, Color(core.r, core.g, core.b, 0.95 * fade))
		strands.seg(a3, b3, (w * 0.6 + 8.0) / U.UNITS_PER_M, Color(halo.r, halo.g, halo.b, 0.16 * fade), 1.0)
		for e in 2:                                   # the light broken at its edges: a soft band of colour, a fine line in it
			var o := N[j] * (side * (1.0 if e == 0 else -1.0))
			var c: Color = ruby if e == 0 else violet
			var q0 := U.fig3(A[j].x + o.x, A[j].y + o.y, PRISM_H) + up
			var q1 := U.fig3(B[j].x + o.x, B[j].y + o.y, PRISM_H) + up
			strands.seg(q0, q1, (w * 0.3 + 6.0) / U.UNITS_PER_M, Color(c.r, c.g, c.b, 0.3 * fade), 1.0)
			strands.seg(q0, q1, 0.016, Color(c.r, c.g, c.b, 0.6 * fade))
	for s in 4:                                       # sparks run along it
		var f2 := fposmod(time * 1.4 + s * 0.25 + id * 0.13, 1.0)
		var k2 := mini(n - 1, int(f2 * n))
		if seen[k2] == 1:
			var c: Color = white * 2.6 * fade
			orbs.up(U.fig3(pts[k2].x, pts[k2].y, PRISM_H) + up, 0.18, 0.18, Color(c.r, c.g, c.b, 0.9 * fade))
	if ring or mirror or seen[0] == 0:
		return
	var c0: Color = white * (2.0 + 0.6 * sin(time * 17.0 + id)) * fade     # where the light meets the floor
	orbs.up(U.fig3(pts[0].x, pts[0].y, PRISM_H) + up, 0.45, 0.45, Color(c0.r, c0.g, c0.b, 0.8 * fade))
	var b: Dictionary = sim.bosses.by_hid(int(z["owner"]))
	if b.is_empty() or not HOVER.has((b["def"] as BossDef).id) or Vector2(b["x"], b["y"]).distance_to(Vector2(z["x"], z["y"])) > 16.0:
		return
	# a ray that starts at her falls from her breast to the floor, straight down the picture as she is painted
	var foot := U.to3(pts[0].x, pts[0].y, floor_px)
	var top: float = HOVER[(b["def"] as BossDef).id] + float(BREAST.get((b["def"] as BossDef).id, 100.0))
	strands.rise(foot, PRISM_H, top, 2.2, Color(core.r, core.g, core.b, 0.9 * fade))
	strands.rise(foot, PRISM_H, top, 16.0, Color(halo.r, halo.g, halo.b, 0.22 * fade), 1.0)

## The mirror of a Spiegelgang: a rose of glass that gathers from its shards over the start of the ray as it warns and
## throws a shaft of light straight down the picture onto it while it fires.
func _mirror(z: Dictionary, R: Array, p: float, warning: bool, fade: float, floor_px: float) -> void:
	var b: Dictionary = sim.bosses.by_hid(int(z["owner"]))
	if b.is_empty():
		return
	var x: float = z["x"]
	var y := float(z["y"]) + Hazards.FEET
	if not _view.has_point(Vector2(x, y)):
		return
	var parts := _figure((b["def"] as BossDef).id + "_parts")
	var h := MIRROR_H + 4.0 * sin(time * 2.2 + float(z["id"]))
	var lit := 0.8 + 0.4 * p if warning else 1.25 + 0.25 * fade
	parts.add(U.to3(x, y, floor_px), parts.sheet("piece")[0] + 2, false, 0.0, h, Color(lit, lit, lit, -time * 0.6), 1.0 - p if warning else 0.0, false)
	blobs.flat(U.to3(x, y, floor_px + 1.0), 50.0 / U.UNITS_PER_M, 20.0 / U.UNITS_PER_M, 0.0, Color(1, 1, 1, 0.35 * p))
	if warning:
		return
	var foot := U.to3(x, y, floor_px)
	var core: Color = (R[0] as Color) * 2.2 * fade
	var halo: Color = (R[1] as Color) * 1.3
	strands.rise(foot, PRISM_H, h, 2.4, Color(core.r, core.g, core.b, 0.9 * fade))
	strands.rise(foot, PRISM_H, h, 20.0, Color(halo.r, halo.g, halo.b, 0.25 * fade), 1.0)
	orbs.up(U.fig3(x, y, h) + Vector3(0, floor_px / U.UNITS_PER_M, 0), 0.7, 0.7, Color(core.r, core.g, core.b, 0.55 * fade))

## A shard of the Scherbenfall: while it warns a faint ring of light marks where it lands; in its last 0.6 s the
## painted shard falls turning onto it, its shadow growing beneath. When it strikes it bursts: a white flash, splinters of
## glass thrown out, a ring of gold light on the ground, ruby and violet sparks; then little is left.
## Of stone (the Grabastronom's craters) the piece is a cracked moon as wide as the crater, falling slower in its turn;
## it throws grey stone and a ring of dust, its embers glow gold.
## A piece that kindles (the Aschebraut's roses) falls slower in its turn and bursts into the fire of its circle.
func _shard(z: Dictionary, el: int, heat: float, part: int = 3, stone: bool = false, kindle: bool = false, fill: bool = false) -> void:
	var b: Dictionary = sim.bosses.by_hid(int(z["owner"]))
	if b.is_empty():
		return
	var R := ramp(el)
	var x: float = z["x"]
	var y := float(z["y"]) + Hazards.FEET
	if not _view.has_point(Vector2(x, y)):
		return
	var age: float = z["age"]
	var warn: float = z["warning"]
	var r: float = z["r"]
	var id: float = z["id"]
	var gh := world.ground_m(x, y) * U.UNITS_PER_M
	if age < warn:
		var lead: float = float(z["lead"]) if float(z["lead"]) >= 0.0 else warn
		var p := clampf(1.0 - (warn - age) / maxf(0.01, lead), 0.0, 1.0)
		var c: Color = (R[1] as Color) * (0.6 + 0.8 * p)
		if stone or fill:                             # where a stone (or a mask) lands is filled, not only ringed
			bed.flat(_ground(x, y, 1.0), r * 2.0 / U.UNITS_PER_M, r * 2.0 / U.UNITS_PER_M, 0.0, Color(c.r, c.g, c.b, 0.16 + 0.12 * p))
		if p < 0.5:
			bed.flat(_ground(x, y, 1.0), r * 2.2 / U.UNITS_PER_M, r * 2.2 / U.UNITS_PER_M, 0.0, Color(c.r, c.g, c.b, 0.12 + 0.3 * p))
		else:                                         # from half its warning its edge shows how far it strikes
			var size := r * 2.0 * 1.12 / U.UNITS_PER_M
			bed.flat(_ground(x, y, 1.0), size, size, 0.0, Color(c.r, c.g, c.b, 0.2 + 0.4 * (p - 0.5)), 1.0)
		var nr := 14
		for k in nr:                                  # a ring of glints where it lands
			if (k % 4) * 0.17 < 0.54 - p:
				continue
			var a := k * TAU / nr + time * 0.8
			var q := Vector2(x + cos(a) * r * 0.92, y - sin(a) * r * 0.92)
			var g: Color = (R[1] if kindle else R[0]) as Color
			g = g * (0.9 + 1.3 * p)
			orbs.up(U.fig3(q.x, q.y, 3.0) + Vector3(0, world.ground_m(q.x, q.y), 0), 0.1, 0.1, Color(g.r, g.g, g.b, 0.35 + 0.55 * p))
		var f := clampf(1.0 - (warn - age) / SHARD_FALL, 0.0, 1.0)
		if f <= 0.0:
			return
		var pid := (b["def"] as BossDef).id + "_parts"
		var parts := _figure(pid)
		var pixel := FIGURE.has(pid) or PLAIN_POSES.has(pid.trim_suffix("_parts"))
		var size := 1.0 if pixel else 1.5                # these pieces come in their size in the fight
		var hh := pow(1.0 - f, 1.5) * 420.0 + (r * 0.45 if stone else 14.0)
		var lit := 0.85 if stone else 1.15
		var spin := 80.0 if stone else (140.0 if kindle else 300.0)
		var turn := age * spin + id * 40.0
		if pixel and not stone:                           # a piece in pixels (a mask) falls face on, swaying
			turn = sin(age * 5.0 + id) * 14.0
		parts.add(U.to3(x, y, gh), parts.sheet("piece")[0] + part, false, 0.0, hh, Color(lit, lit, lit, -deg_to_rad(turn)),
			0.0, false, size)
		blobs.flat(U.to3(x, y, gh + 1.0), (20.0 + 30.0 * f) / U.UNITS_PER_M, (8.0 + 12.0 * f) / U.UNITS_PER_M, 0.0, Color(1, 1, 1, 0.6 * f))
		var gl: Color = (R[0] as Color) * 2.0
		orbs.up(U.fig3(x, y, hh + 20.0) + Vector3(0, gh / U.UNITS_PER_M, 0), 0.3, 0.3, Color(gl.r, gl.g, gl.b, 0.5 * f))
		return
	var since := age - warn
	var fade := minf(1.0, heat)
	var flare := clampf(1.0 - since / 0.12, 0.0, 1.0)
	if kindle:
		_shape(z, el, heat, 1.0)
		if flare > 0.0:
			var w0: Color = (R[0] as Color) * 2.2
			orbs.up(U.fig3(x, y, 18.0) + Vector3(0, gh / U.UNITS_PER_M, 0), 0.4 * flare + 0.25, 0.4 * flare + 0.25, Color(w0.r, w0.g, w0.b, flare))
		_petals(x, y, gh, r, id, since, R)
		return
	var bc: Color = (R[1] as Color) * (1.2 + 0.8 * flare)
	bed.flat(_ground(x, y, 1.0), r * 2.3 / U.UNITS_PER_M, r * 2.3 / U.UNITS_PER_M, 0.0, Color(bc.r, bc.g, bc.b, 0.6 * fade), 1.0)
	if flare > 0.0:
		var w: Color = (R[0] as Color) * 2.4
		var fl := (0.5 * flare + 0.2) if stone else (0.9 * flare + 0.3)
		orbs.up(U.fig3(x, y, 16.0) + Vector3(0, gh / U.UNITS_PER_M, 0), fl, fl, Color(w.r, w.g, w.b, flare))
	if stone:
		_rubble(x, y, gh, r, id, since, fade, R)
		return
	for k in 9:                                       # splinters thrown out of it, falling back onto the ground
		var s := _h(id, k)
		var a := k * TAU / 9.0 + s * 0.6
		var u := clampf(since / 0.42, 0.0, 1.0)
		var rr := 8.0 + (40.0 + 50.0 * s) * (1.0 - pow(1.0 - u, 2.0))
		var q := Vector2(x + cos(a) * rr, y - sin(a) * rr * 0.75)
		var up := 4.0 * (0.6 + s) * sin(PI * u) * 12.0
		var c: Color = (R[0] as Color).lerp(R[2] if k % 2 == 0 else R[3], 0.35 + 0.3 * s) * (1.2 + 0.6 * fade)
		crystals.up(U.to3(q.x, q.y, gh + up * U.K_UP), (6.0 + 5.0 * s) / U.UNITS_PER_M, (12.0 + 10.0 * s) * U.K_UP / U.UNITS_PER_M,
			Color(c.r, c.g, c.b, 0.95 * (1.0 - u * u)), (s - 0.5) * 1.2, s, 0.0)
		if k % 3 == 0:
			var sp: Color = (R[2] if k % 2 == 0 else R[3]) as Color
			sp = sp * 2.4
			orbs.up(U.fig3(q.x, q.y, 6.0 + up) + Vector3(0, gh / U.UNITS_PER_M, 0), 0.1, 0.1, Color(sp.r, sp.g, sp.b, 0.85 * (1.0 - u)))

## What a falling stone throws where it strikes: grey stone flying out and falling back, a ring of dust rolling out over
## its edge, a few gold embers from its cracks.
func _rubble(x: float, y: float, gh: float, r: float, id: float, since: float, fade: float, R: Array) -> void:
	var u := clampf(since / 0.5, 0.0, 1.0)
	for k in 12:
		var s := _h(id, k)
		var a := k * TAU / 12.0 + s * 0.5
		var rr := r * 0.3 + (r * 0.6 + 30.0 * s) * (1.0 - pow(1.0 - u, 2.0))
		var q := Vector2(x + cos(a) * rr, y - sin(a) * rr * 0.75)
		var up := (40.0 + 50.0 * s) * sin(PI * u)
		var c: Color = (R[3] as Color).lerp(R[2], 0.5 * s)
		crystals.up(U.to3(q.x, q.y, gh + up * U.K_UP), (11.0 + 8.0 * s) / U.UNITS_PER_M, (13.0 + 9.0 * s) * U.K_UP / U.UNITS_PER_M,
			Color(c.r, c.g, c.b, 0.95 * (1.0 - u * u)), (s - 0.5) * 2.0, s, 0.0)
		if k % 3 == 0:
			var e: Color = (R[1] as Color) * 2.2
			orbs.up(U.fig3(q.x, q.y, 6.0 + up) + Vector3(0, gh / U.UNITS_PER_M, 0), 0.12, 0.12, Color(e.r, e.g, e.b, 0.9 * (1.0 - u)))
	var nd := clampi(int(TAU * r / 34.0), 8, 28)
	var v := clampf(since / 0.7, 0.0, 1.0)
	for k in nd:                                      # the dust rolls out over its edge
		var s := _h(id + 3.0, k)
		var a := (k + 0.5) / nd * TAU + id
		var rr := r * (0.75 + 0.45 * v)
		var q := Vector2(x + cos(a) * rr, y - sin(a) * rr)
		if not _view.has_point(q):
			continue
		var c: Color = (R[2] as Color).lerp(R[0], 0.2 * s)
		dust.up(_ground(q.x, q.y), (40.0 + 24.0 * s) / U.UNITS_PER_M, (28.0 + 30.0 * s) * (1.0 - 0.5 * v) * U.K_UP / U.UNITS_PER_M,
			_veil(q.x, q.y, Color(c.r, c.g, c.b, 0.7 * (1.0 - v * v) * maxf(fade, 0.5))), (s - 0.5) * 0.5, s, 0.35)

## What a rose throws as it kindles: burning petals flung out over its circle, falling back as glowing flakes.
func _petals(x: float, y: float, gh: float, r: float, id: float, since: float, R: Array) -> void:
	var u := clampf(since / 0.55, 0.0, 1.0)
	if u >= 1.0:
		return
	for k in 10:
		var s := _h(id + 7.0, k)
		var a := k * TAU / 10.0 + s * 0.6
		var rr := r * 0.2 + (r * 0.7 + 24.0 * s) * (1.0 - pow(1.0 - u, 2.0))
		var q := Vector2(x + cos(a) * rr, y - sin(a) * rr * 0.75)
		var up := (34.0 + 40.0 * s) * sin(PI * u)
		var c: Color = (R[2] as Color).lerp(R[1], 0.6 * (1.0 - u)) * (1.6 - 0.6 * u)
		orbs.up(U.fig3(q.x, q.y, 4.0 + up) + Vector3(0, gh / U.UNITS_PER_M, 0), 0.09 + 0.05 * s, 0.07 + 0.04 * s, Color(c.r, c.g, c.b, 0.9 * (1.0 - u * u)))

## How much of a strip shows while it warns: one laid as it is drawn (trace_start, trace_duration: the Aschebraut's
## steps) grows from its start, every other block shows whole.
static func _traced(z: Dictionary) -> float:
	if not z.has("trace_duration") or float(z["age"]) >= float(z["warning"]):
		return 1.0
	return clampf((float(z["age"]) - float(z["trace_start"])) / maxf(0.001, float(z["trace_duration"])), 0.0, 1.0)

## A train of ash (the Aschebraut's steps, her Schleppe and Flammenband; court_draw_hazard style "ash"): while it warns a
## charred lane lies on the ground, as far as she has danced it, with smouldering embers in it and grey smoke over it; the
## embers wake and small flames lick from it as the warning runs out, a glowing point marks where she draws it on. When it
## strikes the lane bursts into flame.
func _cinder(z: Dictionary, el: int, heat: float) -> void:
	var age: float = z["age"]
	var warn: float = z["warning"]
	var R := ramp(el)
	var x: float = z["x"]
	var y := float(z["y"]) + Hazards.FEET
	var a: float = z["angle"]
	var w: float = z["width"]
	var id: float = z["id"]
	var warning := age < warn
	var share := _traced(z)
	var len := float(z["r"]) * share
	if len < 1.0:
		return
	var lead: float = float(z["lead"]) if float(z["lead"]) >= 0.0 else warn
	var p := clampf(1.0 - (warn - age) / maxf(0.01, lead), 0.0, 1.0) if warning else 1.0
	var dv := Vector2(U.ldx(1.0, a), U.ldy(1.0, a))
	var nv := Vector2(U.ldx(1.0, a + 90.0), U.ldy(1.0, a + 90.0))
	var n := clampi(int(len / 12.0) + 1, 2, 90)
	var fade := 1.0 if warning else minf(1.0, heat)
	for k in n:
		var d := (k + 0.5) * len / n
		var q := Vector2(x, y) + dv * d
		if not _view.has_point(q):
			continue
		var s := _h(id, k)
		var g := world.ground_m(q.x, q.y)
		if k % 2 == 0:                                # the charred lane: soft dark pieces, one band
			blobs.flat(U.to3(q.x, q.y, g * U.UNITS_PER_M + 1.0), minf(len, 36.0) / U.UNITS_PER_M, (w * 1.2) / U.UNITS_PER_M, deg_to_rad(a),
				Color(1, 1, 1, fade))
		if not warning:
			continue
		if k % 3 == 0 and p > 0.3:                    # its glow beneath wakes with the embers
			var lc: Color = (R[3] as Color) * (0.4 + 0.6 * p)
			bed.flat(_ground(q.x, q.y, 1.0), 40.0 / U.UNITS_PER_M, (w + 10.0) / U.UNITS_PER_M, deg_to_rad(a), Color(lc.r, lc.g, lc.b, 0.12 + 0.3 * (p - 0.3)))
		var off := (s - 0.5) * w * 0.8
		var e: Color = (R[1] as Color).lerp(R[2], s) * (0.7 + 0.8 * p * p)
		var es := 0.05 + 0.05 * s
		orbs.up(U.fig3(q.x + nv.x * off, q.y + nv.y * off, 2.0 + 2.0 * s) + Vector3(0, g, 0), es, es, Color(e.r, e.g, e.b, 0.45 + 0.45 * p))
		if k % 3 == 1:                                # grey smoke over the ash
			var sc := _veil(q.x, q.y, Color(0.34, 0.31, 0.3, 0.3 + 0.2 * p))
			dust.up(_ground(q.x, q.y), (24.0 + 14.0 * s) / U.UNITS_PER_M, (18.0 + 20.0 * s) * (0.6 + 0.4 * p) * U.K_UP / U.UNITS_PER_M, sc, (s - 0.5) * 0.4, s, 0.3)
		if k % 3 == 2 and p > 0.4:                    # small flames lick from it as it wakes
			_flame(q.x, q.y, 14.0, 8.0 + 18.0 * (p - 0.4) * (0.5 + s), _tongue_col(R, 0.2 + 0.25 * p, s), s)
	_edges(Vector2(x, y), dv, nv, len, w, (R[1] as Color) * ((0.7 + 0.8 * p) if warning else 1.5 * fade),
		(0.3 + 0.45 * p) if warning else 0.75 * fade)
	if warning and share < 1.0:                       # where she draws it on
		var tip := Vector2(x, y) + dv * len
		if _view.has_point(tip):
			var c: Color = (R[2] as Color) * 1.5
			orbs.up(U.fig3(tip.x, tip.y, 5.0) + Vector3(0, world.ground_m(tip.x, tip.y), 0), 0.3, 0.3, Color(c.r, c.g, c.b, 0.7))
	if not warning:
		_shape(z, el, heat, 0.75)                     # a low fire along the train

## The edges of a strip on the ground, as wide as it strikes: two fine lines along it and across its ends.
func _edges(o: Vector2, dv: Vector2, nv: Vector2, len: float, w: float, c: Color, alpha: float) -> void:
	var h := w * 0.5
	var C := [o + nv * h, o + nv * h + dv * len, o - nv * h + dv * len, o - nv * h]
	for k in 4:
		var a: Vector2 = C[k]
		var e: Vector2 = C[(k + 1) % 4]
		if not (_view.has_point(a) or _view.has_point(e)):
			continue
		strands.seg(U.fig3(a.x, a.y, 1.5) + Vector3(0, world.ground_m(a.x, a.y), 0), U.fig3(e.x, e.y, 1.5) + Vector3(0, world.ground_m(e.x, e.y), 0),
			0.03 if k % 2 == 0 else 0.025, Color(c.r, c.g, c.b, alpha))

## A bolt from the sky: while it warns sparks jump over the circle it strikes and its edge brightens; when it strikes
## the ground flashes over exactly that circle (the bolt itself is light, Fx).
func _bolt(z: Dictionary, el: int, heat: float) -> void:
	var R := ramp(el)
	var x: float = z["x"]
	var y := float(z["y"]) + Hazards.FEET
	if not _view.has_point(Vector2(x, y)):
		return
	var r: float = z["r"]
	var id: float = z["id"]
	var age: float = z["age"]
	var warn: float = z["warning"]
	if age < warn:
		var lead: float = float(z["lead"]) if float(z["lead"]) >= 0.0 else warn
		var p := clampf(1.0 - (warn - age) / maxf(0.01, lead), 0.0, 1.0)
		var c: Color = (R[1] as Color) * (0.6 + 0.8 * p)
		bed.flat(_ground(x, y, 1.0), r * 2.0 / U.UNITS_PER_M, r * 2.0 / U.UNITS_PER_M, 0.0, Color(c.r, c.g, c.b, 0.1 + 0.18 * p))
		if p >= 0.4:
			bed.flat(_ground(x, y, 1.0), r * 2.12 / U.UNITS_PER_M, r * 2.12 / U.UNITS_PER_M, 0.0, Color(c.r, c.g, c.b, 0.25 + 0.5 * (p - 0.4)), 1.0)
		var beat := int(time * 14.0)
		for k in 7:                                       # sparks jump from place to place over the circle
			var s := _h(id + beat, k)
			var a := _h(id + beat, k + 9) * TAU
			var rr := r * 0.95 * sqrt(s)
			var g: Color = (R[0] as Color) * (1.4 + 1.6 * p)
			orbs.up(U.fig3(x + cos(a) * rr, y - sin(a) * rr, 4.0 + 10.0 * s) + Vector3(0, world.ground_m(x, y), 0), 0.08 + 0.06 * p, 0.08 + 0.06 * p,
				Color(g.r, g.g, g.b, 0.35 + 0.55 * p))
		return
	var since := age - warn
	var fade := minf(1.0, heat)
	var flare := clampf(1.0 - since / 0.2, 0.0, 1.0)
	var bc: Color = (R[1] as Color) * (1.3 + 1.2 * flare)
	bed.flat(_ground(x, y, 1.0), r * 2.2 / U.UNITS_PER_M, r * 2.2 / U.UNITS_PER_M, 0.0, Color(bc.r, bc.g, bc.b, 0.65 * fade))
	bed.flat(_ground(x, y, 1.0), r * 2.2 / U.UNITS_PER_M, r * 2.2 / U.UNITS_PER_M, 0.0, Color(bc.r, bc.g, bc.b, 0.8 * fade), 1.0)
	for k in 10:                                          # the ground crackles over the circle
		var a := k * TAU / 10.0 + _h(id, k) * 0.5
		var rr := r * (0.3 + 0.65 * _h(id, k + 3))
		var g: Color = (R[0] as Color) * 2.4
		orbs.up(U.fig3(x + cos(a) * rr, y - sin(a) * rr, 3.0) + Vector3(0, world.ground_m(x, y), 0), 0.12 * fade, 0.12 * fade, Color(g.r, g.g, g.b, fade))

## A throw: the ball flies in an arc from where it was thrown over the whole warning while its shadow grows on the
## circle where it lands, then it bursts into its element.
func _lob(z: Dictionary, el: int, heat: float) -> void:
	var R := ramp(el)
	var x: float = z["x"]
	var y := float(z["y"]) + Hazards.FEET
	var r: float = z["r"]
	var age: float = z["age"]
	var warn: float = z["warning"]
	if age >= warn:
		_burn(z, el, heat, 1.0)
		return
	var p := clampf(age / maxf(0.01, warn), 0.0, 1.0)
	var gh := world.ground_m(x, y) * U.UNITS_PER_M
	if _view.has_point(Vector2(x, y)):
		blobs.flat(U.to3(x, y, gh + 1.0), r * 2.0 * (0.25 + 0.75 * p) / U.UNITS_PER_M, r * 2.0 * (0.25 + 0.75 * p) / U.UNITS_PER_M, 0.0, Color(1, 1, 1, 0.25 + 0.45 * p))
		# the place it falls on glows in the body tone of its element (warm for fire), apart from the pale ring of a bolt
		var w: Color = (R[2] as Color) * (0.8 + 0.9 * p)
		bed.flat(_ground(x, y, 1.0), r * 2.0 / U.UNITS_PER_M, r * 2.0 / U.UNITS_PER_M, 0.0, Color(w.r, w.g, w.b, 0.1 + 0.22 * p))
		if p >= 0.35:
			var c: Color = (R[2] as Color).lerp(R[1], 0.35) * (1.0 + 1.0 * p)
			bed.flat(_ground(x, y, 1.0), r * 2.1 / U.UNITS_PER_M, r * 2.1 / U.UNITS_PER_M, 0.0, Color(c.r, c.g, c.b, 0.3 + 0.6 * (p - 0.35)), 1.0)
	var sx: float = z.get("src_x", x)
	var sy := float(z.get("src_y", y)) + Hazards.FEET
	for k in 5:                                           # the ball and its trail
		var q := maxf(0.0, p - k * 0.025)
		var bx := lerpf(sx, x, q)
		var by := lerpf(sy, y, q)
		if not _view.has_point(Vector2(bx, by)):
			continue
		var hh := sin(q * PI) * 125.0 + 20.0 * (1.0 - q)
		var col: Color = (R[1] as Color) * 2.2 if k == 0 else (R[2] as Color) * 1.8   # a hot ball, a warm trail
		var size := 0.32 if k == 0 else 0.26 - k * 0.04
		orbs.up(U.fig3(bx, by, hh) + Vector3(0, world.ground_m(bx, by), 0), size, size, Color(col.r, col.g, col.b, 1.0 if k == 0 else 0.6 - k * 0.1))
		if k == 0:
			blobs.flat(U.to3(bx, by, world.ground_m(bx, by) * U.UNITS_PER_M + 1.0), 22.0 / U.UNITS_PER_M, 9.0 / U.UNITS_PER_M, 0.0, Color(1, 1, 1, 0.5))

## A lane of a rush: while it warns dust stirs along it and its edges show how wide it is; while the body runs it the
## dust is thrown up behind it.
func _lane(z: Dictionary, el: int, heat: float) -> void:
	var R := ramp(el)
	var o := Vector2(z["x"], float(z["y"]) + Hazards.FEET)
	var a: float = z["angle"]
	var dv := Vector2(U.ldx(1.0, a), U.ldy(1.0, a))
	var nv := Vector2(-dv.y, dv.x)
	var length: float = z["r"]
	var w: float = z["width"]
	var id: float = z["id"]
	var age: float = z["age"]
	var warn: float = z["warning"]
	var lead: float = float(z["lead"]) if float(z["lead"]) >= 0.0 else warn
	var p := clampf(1.0 - (warn - age) / maxf(0.01, lead), 0.0, 1.0)
	var striking := age >= warn
	var reach := length if not striking else length * clampf((age - warn) / maxf(0.01, float(z["active"])), 0.0, 1.0)
	var fade := minf(1.0, heat) if striking else 1.0
	var n := int(length / 34.0)
	for k in n:
		var t := (k + 0.5) / n * length
		if striking and t > reach:
			break
		var s := _h(id, k)
		var q := o + dv * t + nv * (s - 0.5) * w * 0.7
		if not _view.has_point(q):
			continue
		var c: Color = (R[2] as Color).lerp(R[1], 0.3 + 0.4 * s)
		if striking:
			dust.up(_ground(q.x, q.y), (40.0 + 26.0 * s) / U.UNITS_PER_M, (36.0 + 40.0 * s) * fade * U.K_UP / U.UNITS_PER_M,
				_veil(q.x, q.y, Color(c.r, c.g, c.b, 0.8 * fade)), (s - 0.5) * 0.4, s, 0.35)
		else:
			dust.up(_ground(q.x, q.y), (26.0 + 16.0 * s) / U.UNITS_PER_M, (8.0 + 16.0 * p * s) * U.K_UP / U.UNITS_PER_M,
				_veil(q.x, q.y, Color(c.r, c.g, c.b, 0.15 + 0.4 * p)), 0.0, s, 0.3)
	if not striking:
		var e: Color = (R[1] as Color) * (0.9 + 0.8 * p)
		bed.flat(_ground(o.x + dv.x * length * 0.5, o.y + dv.y * length * 0.5, 1.0), length / U.UNITS_PER_M, w / U.UNITS_PER_M, deg_to_rad(a),
			Color(e.r, e.g, e.b, 0.16 + 0.22 * p))
		# the run fills the lane from the boss outwards as the warning runs out
		var fill := length * p
		if fill > 4.0:
			var f: Color = (R[0] as Color) * 1.4
			bed.flat(_ground(o.x + dv.x * fill * 0.5, o.y + dv.y * fill * 0.5, 1.0), fill / U.UNITS_PER_M, w * 0.75 / U.UNITS_PER_M, deg_to_rad(a),
				Color(f.r, f.g, f.b, 0.16 + 0.26 * p))
		_edges(o, dv, nv, length, w, e * 1.3, 0.35 + 0.6 * p)

## The wall of a cauldron: fire stands along its circle as high as it has risen; touching it burns.
func _cage(b: Dictionary) -> void:
	var A: Dictionary = b["cage"]
	var rise := Bosses.cage_rise(b)
	if rise <= 0.0:
		return
	var el: int = CAGE_EL.get((b["def"] as BossDef).id, 0)
	var R := ramp(0 if el == DUO else el)
	var I := ramp(1)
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
		if el == SWAMP:
			# a wall of poisonous haze, dark and low so the blocks inside stay the brightest; a green glow at its foot
			if k % 2 == 0:
				var c: Color = (R[3] as Color).lerp(R[2], 0.35 + 0.4 * s)
				water.up(_ground(px, py), 56.0 / U.UNITS_PER_M, (h * 0.7 + 10.0) * U.K_UP / U.UNITS_PER_M, Color(c.r, c.g, c.b, (0.34 if not lethal else 0.55) * rise), (s - 0.5) * 0.2, s, 0.5)
			if k % 3 == 0:
				bed.flat(_ground(px, py, 1.0), 70.0 / U.UNITS_PER_M, 70.0 / U.UNITS_PER_M, 0.0, Color(bc.r, bc.g, bc.b, 0.45 * rise))
			# a bright line at its foot: the haze alone shows no edge, and touching it burns
			var line: Color = (R[1] as Color) * (1.3 if not lethal else 2.0)
			# drawn out along the wall, so its pieces run into one line instead of a row of beads
			bed.flat(_ground(px, py, 2.0), TAU * r / nt * 5.0 / U.UNITS_PER_M, 18.0 / U.UNITS_PER_M, a + PI * 0.5, Color(line.r, line.g, line.b, 0.34 * rise))
			continue
		if el == DUO and k % 2 == 1:
			# fire and ice in turn: shards of ice stand between the tongues of fire, the ground beneath rimed
			var ic: Color = (I[2] as Color).lerp(I[1], 0.3 + 0.5 * s) * (1.0 if not lethal else 1.5)
			crystals.up(_ground(px, py), 18.0 / U.UNITS_PER_M, h * 0.85 * U.K_UP / U.UNITS_PER_M, Color(ic.r, ic.g, ic.b, 0.95), (s - 0.5) * 0.3, s, 0.0)
			if k % 3 == 0:
				var ib: Color = (I[2] as Color) * (0.9 if not lethal else 1.6)
				bed.flat(_ground(px, py, 1.0), 70.0 / U.UNITS_PER_M, 70.0 / U.UNITS_PER_M, 0.0, Color(ib.r, ib.g, ib.b, 0.45 * rise))
			continue
		fire.up(_ground(px, py), 30.0 / U.UNITS_PER_M, h * U.K_UP / U.UNITS_PER_M, _tongue_col(R, 1.0, s), (s - 0.5) * 0.2, s, 1.0)
		if k % 3 == 0:
			bed.flat(_ground(px, py, 1.0), 70.0 / U.UNITS_PER_M, 70.0 / U.UNITS_PER_M, 0.0, Color(bc.r, bc.g, bc.b, 0.45 * rise))
