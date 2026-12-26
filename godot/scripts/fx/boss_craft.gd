class_name BossCraft
extends Node3D
## The attacks of the bosses after the example of Path of Exile 2 (user 25.12.2026; Boss-Design E6 says which fight each
## boss looks to). Every attack has three moments: the boss gathers its element and the ground shows where it will come
## (cracks that glow, frost that creeps, a pool that spreads: never a drawn mark), the blow is white for a moment and
## then a real body (one closed fire, standing crystals, broken plates, taut threads), and what it did to the ground
## stays until the fight is over. Only the picture: it reads the blocks of the attack (Hazards) and the state of the
## boss, nothing here decides a hit.
##
## The common pieces are here, by what an attack is made of (BossMatter). What a boss has of its own stands in one file
## for each (scripts/fx/bosses/picture_*.gd, BossPicture): its kinds of blocks (LOOKS), how it gathers, its
## Vernichtungsangriff. A kind of block belongs to this class when a picture names it, or when it carries its own
## matter (BossOnslaught); BossView then leaves it alone. The pieces come from own stores of FxCraft and FxMatter, so
## the heroine's spells never take them away from a boss.
##
## LOOKS: kind -> [matter, body, options]. Bodies: burst (one blow over its whole shape), smash (the ground is struck:
## plates and dust), stand (it lasts), fall (something falls from above), erupt (a pillar breaks out of the ground), turn
## (a ring whose gap turns or that runs), quake (a wave through the ground), twister (a whirl that roams), ray (from the
## boss far over the field), breath (from its jaws over a fan), own (BossPicture draws it), none (only its ground).
## Options: duo (half fire, half ice), carried (it hangs over the heroine), run (seconds the blow runs through its
## shape), tall (height, 1 as usual), low (what stays burning), big (the great blow of an attack), many (tongues of a
## blow at once), tongues (tongues that stay), sign (how bright its signs are), swipe (a smash that runs across).

const TWINS := preload("res://scripts/sim/bosses/boss_twins.gd")
const HOME := "res://scripts/fx/bosses/picture_%s.gd"
const PICTURES := {"twins": "twins", "dragon": "dragon", "behemoth": "behemoth", "silk": "silk", "glass": "glass", "grave": "grave",
	"ash": "ash", "masks": "masks", "hydra": "hydra",
	"sentinel": "mini", "warden": "mini", "thornkeeper": "mini", "realm": "realm"}      # the last one is no boss: the attacks of a Zwischenlevel
const M := U.UNITS_PER_M
const SMOKE := Color(0.07, 0.052, 0.045, 0.40)
## The shots of a family: [matter, how (comet, splinter, gust, tail: BossView paints it, only its light is here), size,
## how large the round core of every shot (WorldView) stays].
const SHOTS := {Shots.FAM_FIRE: [BossMatter.FIRE, "comet", 1.0, 0.5], Shots.FAM_ICE: [BossMatter.ICE, "splinter", 1.0, 0.5],
	Shots.FAM_DARK: [BossMatter.NIGHT, "comet", 1.05, 0.5], Shots.FAM_WIND: [BossMatter.WATER, "gust", 1.0, 0.0],
	Shots.FAM_POISON: [BossMatter.MIRE, "comet", 0.9, 0.5], Shots.FAM_PEARL: [BossMatter.SILK, "splinter", 0.62, 0.5],
	Shots.FAM_GLASS: [BossMatter.GLASS, "tail", 0.8, 0.0], Shots.FAM_STAR: [BossMatter.RUNE, "tail", 0.8, 0.0],
	Shots.FAM_ROSE: [BossMatter.ASH, "tail", 1.0, 0.0], Shots.FAM_DIRGE: [BossMatter.GRIEF, "comet", 0.85, 0.5]}
## The shots of a miniboss are of its own element: a ball of lightning, a flying thorn (its blows: BossMini `matter`).
const MINI_SHOTS := {BossMatter.STORM: [BossMatter.STORM, "spark", 1.0, 0.6], BossMatter.THORN: [BossMatter.THORN, "thorn", 1.15, 0.0]}
## The onslaught (BossOnslaught): its matter stands on the block.
const ONSLAUGHT := {"ons_blast": ["fall", {}], "ons_zone": ["burst", {"run": 0.08}], "ons_lane": ["burst", {"run": 0.10, "tall": 0.9}]}

const VIEW_X := 13.0              # what lies farther from her than this (metres) is not drawn
const VIEW_Z := 10.5
const TRACES := 44                # places on the ground that remember a blow
const PLACES := 150               # and with those that warn or burn now
const FALL := 0.5                 # what falls is on its way this long
const HANG := 0.32                # what hangs over her drops within this
const PAD := 0.5                  # the rim of a place in the shader (metres)
const DIM := 0.50                 # how dark the room becomes through a great attack
const LAMPS := 5
const PAST := 2.0                 # the spread of a place that is over (boss_ground.gdshader): a dull trace without an edge
const VAST := 4.6                 # a place with more than this to its edge (metres) is half the room
const SCORCH := 0.36              # how dark the ground is burnt already before a fire comes

## Solid things of the attacks (shaders/boss_body.gdshader): their kind there, the light of their element.
const THINGS := {"moon": [0, Color(1.6, 0.95, 0.42)], "mushroom": [1, Color(0.95, 1.25, 0.25)], "cocoon": [2, Color(1.0, 0.55, 0.62)],
	"pane": [3, Color(1.0, 0.86, 0.62)], "bubble": [4, Color(0.75, 1.2, 0.3)], "vine": [5, Color(0.75, 1.0, 0.22)], "wave": [6, Color(0.6, 0.85, 0.4)],
	"rope": [7, Color(1.5, 1.35, 1.5)],
	"rune": [9, Color(2.6, 1.7, 0.62)], "glyph": [9, Color(1.7, 1.0, 3.0)], "seal": [9, Color.WHITE],
	"surf": [6, Color(0.30, 0.85, 1.0)], "gush": [8, Color(0.30, 0.85, 1.0)], "drop": [4, Color(0.35, 0.95, 1.1)]}
const MANY := {"vine": 260, "wave": 8, "surf": 40, "gush": 90, "drop": 200, "rope": 760, "rune": 900, "glyph": 420, "seal": 900}       # how many of a kind at once (else 48)

static var _looks := {}
static var _scripts := {}          # the scripts of the pictures, kept: loading them takes half a second
var _things := {}                 # kind -> its MultiMesh
var _thing_n := {}
var _planted: Array = []          # things that stand for a while: {kind, foot, yaw, size, col, own, t0, end, grow, curl, glow}
var _pictures := {}               # id of a boss -> its BossPicture
var _fronts := {}                 # id of a wave through the ground -> how far its plates have risen
var _shot_time := -1.0
var fx: Fx
var sim: Sim
var craft: FxCraft
var matter: FxMatter
var litter: FxCraft.Pool          # splinters that stay on the ground until the fight is over
var ground: MultiMesh
var ground_mat: ShaderMaterial
var flying: MultiMesh             # ice in the air: this picture only
var _flying_mat: ShaderMaterial
var traces: Array = []            # {xf, own, seed, mat, t0, cool, worn, end}
var time := 0.0
var _places := 0
var _flies := 0
var _spots := {}                  # id of a block -> its places [Vector3(x, y, chance)]
var _beats := {}
var _walls := {}                  # "hid:id" -> {i: [places in the store of splinters]}
var _glows: Array = []
var _glow_n := 0
var _lamps: Array = []
var _lamp_n := 0
var _dim := 0.0
var _slabs := true                # its vast blows break the ground into slabs (all but the twins)
var _tint := Color.WHITE
var _light := {}                  # the light of the world as the world last set it: field -> [set by us, theirs]
var _fighting := false
var _doomed := INF                # when the Vernichtungsangriff fell

func setup(kit: Fx) -> void:
	fx = kit
	sim = kit.sim
	looks()      # with the level, not at the first blow of the first boss: the picture would stand still there
	var home := String(sim.map.data.get("world", ""))
	BossMatter.dress(home)
	matter = FxMatter.new()
	add_child(matter)
	matter.setup(kit.cam, home)
	craft = FxCraft.new()
	add_child(craft)
	craft.setup(kit, home)
	craft.jets.instance_count = 420
	craft.shards = FxCraft.Pool.new(self, "boss_shards", 2600, craft._splinter(), _shard_mat(), false)
	craft.strands = _more(craft.strands, 900)
	craft.slabs = _more(craft.slabs, 300)
	litter = FxCraft.Pool.new(self, "boss_litter", 420, craft._splinter(), _shard_mat(), false)
	_flying_mat = _shard_mat()
	_flying_mat.set_shader_parameter("now", 100.0)
	flying = _layer("boss_flying", craft._splinter(), _flying_mat, 160)
	ground_mat = ShaderMaterial.new()
	ground_mat.shader = load("res://shaders/boss_ground.gdshader")
	ground_mat.render_priority = -1
	ground_mat.set_shader_parameter("ground_tex", load("res://assets/fx/boss_ground.png"))
	ground_mat.set_shader_parameter("plate_tex", load("res://assets/fx/boss_plates.png"))
	ground_mat.set_shader_parameter("noise_tex", kit.tex["noise"])
	ground_mat.set_shader_parameter("pad", PAD)
	ground_mat.set_shader_parameter("hot", _vec3s(BossMatter.HOT))
	ground_mat.set_shader_parameter("deep", _vec3s(BossMatter.DEEP))
	var stays: Array[Vector4] = []
	for c: Color in BossMatter.LEFT:
		stays.append(Vector4(c.r, c.g, c.b, c.a))
	stays.resize(BossMatter.ROWS)
	ground_mat.set_shader_parameter("left", stays)
	var frost := BossMatter.FROST.duplicate()
	frost.resize(BossMatter.ROWS)
	ground_mat.set_shader_parameter("frost", frost)
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE
	plane.subdivide_width = 14
	plane.subdivide_depth = 14
	ground = _layer("boss_ground", plane, ground_mat, PLACES)
	for kind: String in THINGS:
		var mat := ShaderMaterial.new()
		mat.shader = load("res://shaders/boss_body.gdshader")
		mat.set_shader_parameter("behind_hero", true)
		mat.set_shader_parameter("noise_tex", kit.tex["noise"])
		mat.set_shader_parameter("kind", THINGS[kind][0])
		var ic: Color = THINGS[kind][1] if kind != "seal" else BossMatter.HOT[BossMatter.REALM]
		mat.set_shader_parameter("inner", Vector3(ic.r, ic.g, ic.b))
		_things[kind] = _layer("boss_" + kind, _body_mesh(kind), mat, MANY.get(kind, 48), true)
	for i in LAMPS:
		var l := OmniLight3D.new()
		l.shadow_enabled = false
		l.omni_attenuation = 1.5
		l.visible = false
		add_child(l)
		_lamps.append(l)

## The same store with room for more pieces: a boss throws whole fields of them.
func _more(p: FxCraft.Pool, cap: int) -> FxCraft.Pool:
	var lit := p.node.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	p.node.get_parent().remove_child(p.node)
	p.node.queue_free()
	return FxCraft.Pool.new(craft, "boss_" + String(p.node.name), cap, p.mm.mesh, p.mat, p.node.get_meta("air"), lit)

static func _vec3s(cols: Array) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for c: Color in cols:
		out.append(Vector3(c.r, c.g, c.b))
	out.resize(BossMatter.ROWS)
	return out

func _shard_mat() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fx_shard.gdshader")
	m.set_shader_parameter("noise_tex", fx.tex["noise"])
	m.set_shader_parameter("behind_hero", true)      # no crystal lies over the heroine
	return m

func _layer(called: String, mesh: Mesh, mat: Material, cap: int, lit: bool = false) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = cap
	mm.visible_instance_count = 0
	var n := MultiMeshInstance3D.new()
	n.name = called
	n.multimesh = mm
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if lit else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 80, 400))
	add_child(n)
	return mm

## The mesh of a thing, one metre high or across, standing on the ground (the moon and the bubble: round their middle).
static func _body_mesh(kind: String) -> Mesh:
	match kind:
		"mushroom":                                        # x: from the axis, y: height; the cap begins at half its way
			return _turned([Vector2(0.19, 0.0), Vector2(0.13, 0.14), Vector2(0.10, 0.40), Vector2(0.10, 0.62), Vector2(0.12, 0.70), Vector2(0.28, 0.66),
				Vector2(0.41, 0.58), Vector2(0.45, 0.63), Vector2(0.42, 0.76), Vector2(0.32, 0.90), Vector2(0.17, 1.01), Vector2(0.0, 1.05)])
		"cocoon":
			return _turned([Vector2(0.0, 0.0), Vector2(0.10, 0.06), Vector2(0.20, 0.20), Vector2(0.26, 0.40), Vector2(0.25, 0.58), Vector2(0.17, 0.78), Vector2(0.07, 0.93), Vector2(0.02, 1.0)])
		"pane":
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var P := [Vector2(-0.30, 0.10), Vector2(-0.12, -0.5), Vector2(0.20, -0.36), Vector2(0.34, 0.16), Vector2(0.06, 0.5)]
			for side in 2:
				var z := 0.03 if side == 0 else -0.03
				for i in 5:
					for q: Vector2 in ([Vector2.ZERO, P[i], P[(i + 1) % 5]] if side == 0 else [Vector2.ZERO, P[(i + 1) % 5], P[i]]):
						st.set_uv(q + Vector2.ONE * 0.5)
						st.set_normal(Vector3(q.x * 0.5, q.y * 0.5, 1.0 if side == 0 else -1.0).normalized())
						st.add_vertex(Vector3(q.x, q.y, z * (1.0 if q == Vector2.ZERO else 0.2)))
			return st.commit()
		"vine":                                            # its shape is made in the shader: only round and along
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for i in 19:
				for k in 9:
					st.set_uv(Vector2(k / 8.0, i / 18.0))
					st.set_normal(Vector3(cos(TAU * k / 8.0), 0, sin(TAU * k / 8.0)))
					st.add_vertex(Vector3(cos(TAU * k / 8.0) * 0.08, i / 18.0, sin(TAU * k / 8.0) * 0.08))
			_woven(st, 18, 8)
			return st.commit()
		"rope", "rune", "glyph":
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for i in 15:
				for k in 6:
					st.set_uv(Vector2(k / 5.0, i / 14.0))
					st.set_normal(Vector3(cos(TAU * k / 5.0), 0, sin(TAU * k / 5.0)))
					st.add_vertex(Vector3(cos(TAU * k / 5.0) * 0.1, i / 14.0, sin(TAU * k / 5.0) * 0.1))
			_woven(st, 14, 5)
			return st.commit()
		"gush":                                            # a column of water: a wide foot, a waist, a torn crown
			var O := [Vector2(0.64, 0.0), Vector2(0.42, 0.04), Vector2(0.31, 0.12), Vector2(0.26, 0.24), Vector2(0.24, 0.38), Vector2(0.24, 0.52), Vector2(0.27, 0.66),
				Vector2(0.33, 0.80), Vector2(0.43, 0.92), Vector2(0.56, 1.0)]
			var P: Array = []
			for i in O.size() - 1:                             # fine enough for its lumps
				for k in 4:
					P.append((O[i] as Vector2).cubic_interpolate(O[i + 1], O[maxi(0, i - 1)], O[mini(O.size() - 1, i + 2)], k / 4.0))
			P.append(O[-1])
			return _turned(P, 34)
		"wave", "surf":                                    # its outline from behind over the crest to its foot in front
			var O := [Vector2(-1.7, 0.0), Vector2(-1.15, 0.16), Vector2(-0.7, 0.42), Vector2(-0.32, 0.74), Vector2(0.0, 0.95), Vector2(0.24, 1.0), Vector2(0.42, 0.90),
				Vector2(0.45, 0.74), Vector2(0.30, 0.60), Vector2(0.16, 0.40), Vector2(0.18, 0.18), Vector2(0.44, 0.0)]
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for i in O.size():
				for k in 41:
					st.set_uv(Vector2(k / 40.0, float(i) / (O.size() - 1)))
					st.add_vertex(Vector3(O[i].x, O[i].y, k / 40.0 - 0.5))
			_woven(st, O.size() - 1, 40)
			st.generate_normals()
			return st.commit()
	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	ball.radial_segments = 40
	ball.rings = 20
	return ball

## A body turned out of its outline.
static func _turned(P: Array, around: int = 22) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in P.size():
		for k in around + 1:
			var a := TAU * k / around
			st.set_uv(Vector2(float(k) / around, float(i) / (P.size() - 1)))
			st.add_vertex(Vector3(cos(a) * P[i].x, P[i].y, sin(a) * P[i].x))
	_woven(st, P.size() - 1, around)
	st.generate_normals()
	return st.commit()

## The faces of a grid of rows x cols fields.
static func _woven(st: SurfaceTool, rows: int, cols: int) -> void:
	for i in rows:
		for k in cols:
			var a := i * (cols + 1) + k
			for q in [a, a + 1, a + cols + 1, a + 1, a + cols + 2, a + cols + 1]:
				st.add_index(q)

## A solid thing in this picture. xf: its place, glow: how strongly its element shines in it, flash: it turns white, gone:
## how far it has crumbled, free: by kind (mushroom: how taut its cap is).
func thing(kind: String, xf: Transform3D, col: Color, own: float, glow: float = 0.6, flash: float = 0.0, gone: float = 0.0, free: float = 0.0) -> void:
	var mm: MultiMesh = _things[kind]
	var n: int = _thing_n.get(kind, 0)
	if n >= mm.instance_count or gone >= 1.0:
		return
	var tint := col.srgb_to_linear()
	mm.set_instance_transform(n, xf)
	mm.set_instance_color(n, Color(tint.r, tint.g, tint.b, glow))
	mm.set_instance_custom_data(n, Color(fmod(own * 0.618, 1.0), flash, gone, free))
	_thing_n[kind] = n + 1

## A root in this picture: grown 0..1 out of the ground, curl: how far it bends over (radians on its length) toward yaw.
func vine(foot: Vector3, yaw: float, long: float, curl: float, grown: float, col: Color, own: float, glow: float = 0.0, gone: float = 0.0) -> void:
	if grown > 0.02:
		thing("vine", Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3.ONE * long), foot - Vector3(0, 0.05, 0)), col, own, glow, 0.0, gone, floorf(clampf(curl, 0.0, 7.0) * 8.0) + clampf(grown, 0.0, 1.0) * 0.98)

## A thread of spun silk from a to b in this picture. sag: how far its middle hangs (metres), shakes: it was just struck.
func rope(a: Vector3, b: Vector3, wide: float, col: Color, own: float, glow: float = 0.3, sag: float = 0.0, shakes: float = 0.0,
		kind: String = "rope") -> void:
	var d := b - a
	if d.length() < 0.05:
		return
	var up := Vector3.UP if absf(d.normalized().y) < 0.95 else Vector3(1, 0, 0)
	var x := (up - d.normalized() * up.dot(d.normalized())).normalized()
	thing(kind, Transform3D(Basis(x, d, x.cross(d.normalized())), a), col, own, glow, shakes, wide, sag)

## A thread that stays for a while. o: delay, sag, glow, shakes (seconds it trembles).
func tie(a: Vector3, b: Vector3, wide: float, col: Color, life: float, o: Dictionary = {}) -> void:
	plant("rope", a, 0.0, b - a, col, life, o)
	(_planted[-1] as Dictionary).merge({"wide": wide, "sag": o.get("sag", 0.0), "shakes": o.get("shakes", 0.3)})

## A thing that comes out of the ground and stays for `life` seconds. o: delay, grow (seconds it takes), curl, glow, lean.
func plant(kind: String, foot: Vector3, yaw: float, size: Vector3, col: Color, life: float, o: Dictionary = {}) -> void:
	if _planted.size() >= 240:
		_planted.pop_front()
	var t0: float = time + float(o.get("delay", 0.0))
	_planted.append({"kind": kind, "foot": foot, "yaw": yaw, "size": size, "col": col, "own": craft._rng.randf() * 90.0, "t0": t0, "end": t0 + life,
		"grow": o.get("grow", 0.16), "curl": o.get("curl", 1.0), "glow": o.get("glow", 0.0), "lean": o.get("lean", 0.0)})

## What lies where a new body of its kind comes down breaks: two never stand in each other. r: half the new one's width.
func crush(kind: String, foot: Vector3, r: float, mat: int) -> void:
	for p in _planted:
		if p["kind"] != kind or float(p["end"]) - time < 0.35:
			continue
		var at: Vector3 = p["foot"]
		if Vector2(at.x - foot.x, at.z - foot.z).length() < (r + (p["size"] as Vector3).x * 0.5) * 0.92:
			p["end"] = time + 0.35
			spray(at, foot.y, 16, 4.0, mat)
			matter.puff(at, 2.0, 0.9, matter.earth(0.4))

func _plants() -> void:
	for i in range(_planted.size() - 1, -1, -1):
		var p: Dictionary = _planted[i]
		var left: float = float(p["end"]) - time
		if left <= 0.0:
			_planted.remove_at(i)
			continue
		var age: float = time - float(p["t0"])
		var foot: Vector3 = p["foot"]
		if age < 0.0 or absf(foot.x - U.to3(sim.hero.x, 0).x) > VIEW_X + 2.0:
			continue
		var g := clampf(age / float(p["grow"]), 0.0, 1.0)
		g = 1.0 - pow(1.0 - g, 3.0)
		var size: Vector3 = p["size"]
		if p["kind"] == "rope":
			var k := g * smoothstep(0.0, 0.25, left)
			rope(foot, foot + (size as Vector3) * g, float(p["wide"]) * k, p["col"], p["own"], p["glow"], p["sag"], clampf(1.0 - age / float(p["shakes"]), 0.0, 1.0) * 0.5)
		elif p["kind"] == "vine":
			vine(foot, p["yaw"], size.y, p["curl"], g * smoothstep(0.0, 0.45, left), p["col"], p["own"], p["glow"])
		else:
			var b := Basis(Vector3.UP, p["yaw"]) * Basis(Vector3(0, 0, 1), p["lean"]) * Basis.from_scale(size * Vector3(lerpf(0.6, 1.0, g), g, lerpf(0.6, 1.0, g)))
			thing(p["kind"], Transform3D(b, foot), p["col"], p["own"], p["glow"], clampf(1.0 - age / 0.15, 0.0, 1.0) * float({"moon": 0.08, "gush": 0.15, "pane": 0.22}.get(p["kind"], 0.6)), 1.0 - smoothstep(0.0, 0.5, left))

## The kinds of all pictures in one table: kind -> [matter, body, options].
static func looks() -> Dictionary:
	if _looks.is_empty():
		for who: String in PICTURES:
			_scripts[who] = load(HOME % PICTURES[who])
			_looks.merge((_scripts[who] as GDScript).get_script_constant_map()["LOOKS"])
	return _looks

func picture(who: String) -> BossPicture:
	if not PICTURES.has(who):
		return null
	if not _pictures.has(who):
		looks()
		var p: BossPicture = (_scripts[who] as GDScript).new()
		p.setup(self)
		_pictures[who] = p
	return _pictures[who]

func _picture_of(z: Dictionary) -> BossPicture:
	if String(z["kind"]).begins_with("realm_"):      # the place strikes: the same picture whatever boss stands there
		return picture("realm")
	var b := boss_of(z)
	return null if b.is_empty() else picture((b["def"] as BossDef).id)

func boss_of(z: Dictionary) -> Dictionary:
	return sim.bosses.by_hid(int(z["owner"]))

static func mats_of(b: Dictionary) -> Array[int]:
	var out: Array[int] = []
	for m: String in (b["def"] as BossDef).mats:
		out.append(BossMatter.of(m))
	if out.is_empty():
		out.append(BossMatter.FIRE)
	return out

## Does this class draw the block?
static func owns(z: Dictionary) -> bool:
	return z.has("mat") or looks().has(z["kind"])

static func look(z: Dictionary) -> Array:
	var T := looks()
	if not T.has(z["kind"]):
		var o: Array = ONSLAUGHT.get(z["kind"], ["burst", {}])
		return [BossMatter.of(z["mat"]), o[0], o[1]]
	var L: Array = T[z["kind"]]
	return [BossMatter.of(z["mat"]), L[1], L[2]] if z.has("mat") else L

## How the body of a matter stands in the world (BossMatter.BODY).
static func burns(mat: int) -> bool:
	return BossMatter.BODY[mat] == "flame"

static func breaks_out(mat: int) -> bool:
	return BossMatter.BODY[mat] == "shard"

static func style(mat: int) -> String:
	return BossMatter.BODY[mat]

static func tone(mat: int, pale: float = 0.0) -> Color:
	return (BossMatter.TONE[mat] as Color).lerp(BossMatter.PALE[mat], pale)

static func flame(mat: int) -> Color:
	return BossMatter.FLAME[mat]

# ---------------------------------------------------------------- places and chance

func ground_at(x: float, y: float) -> Vector3:
	return U.to3(x, y, sim.map.surface_h(x, y))

static func way(a: float, up: float = 0.0) -> Vector3:
	return Vector3(cos(a) * cos(up), sin(up), -sin(a) * cos(up))

func dry(x: float, y: float) -> bool:
	return sim.map.is_dry(x, y)

## Is this place (world units) in the picture?
func seen(x: float, y: float, more: float = 0.0) -> bool:
	return absf(x - sim.hero.x) < (VIEW_X + more) * M and absf(y - sim.hero.y) < (VIEW_Z + more) * M

static func chance(own: float) -> float:
	return fmod(absf(sin(own * 12.9898)) * 43758.5453, 1.0)

func beat(key: String, every: float) -> bool:
	if time < float(_beats.get(key, -1.0)):
		return false
	_beats[key] = time + every
	return true

func between(a: float, b: float) -> float:
	return craft.between(a, b)

func later(seconds: float, what: Callable) -> void:
	fx.abilities._after(seconds, what)

# ---------------------------------------------------------------- one picture

func frame(dt: float) -> void:
	time = fx.time
	_places = 0
	_flies = 0
	_glow_n = 0
	_lamp_n = 0
	_thing_n.clear()
	var alive := false
	for b in sim.bosses.list:
		alive = true
		_boss(b)
	for z in sim.hazards.list:
		if int(z["owner"]) != 0 and owns(z):
			_block(z)
	_plants()
	if _fighting and not alive:
		_leave()
	_fighting = alive
	_remember()
	ground.visible_instance_count = _places
	flying.visible_instance_count = _flies
	for kind: String in _things:
		(_things[kind] as MultiMesh).visible_instance_count = _thing_n.get(kind, 0)
	for i in range(_glow_n, _glows.size()):
		(_glows[i] as Node3D).visible = false
	for i in range(_lamp_n, _lamps.size()):
		(_lamps[i] as OmniLight3D).visible = false
	_room(dt)
	matter.update(dt)
	craft.update(dt)
	litter.tick(time)
	if _spots.size() > 60:
		_forget()

## The light of the world on what does not shine by itself.
func lit_by(env: Environment, sun: DirectionalLight3D) -> void:
	matter.lit_by(env, sun)
	craft.lit_by(matter.air_light)
	for m: ShaderMaterial in [craft.shards.mat, litter.mat, _flying_mat, ground_mat]:
		m.set_shader_parameter("air", matter.air_light)

func _forget() -> void:
	var there := {}
	for z in sim.hazards.list:
		there[int(z["id"])] = true
	for id in _spots.keys():
		if not there.has(id):
			_spots.erase(id)
	for id in _fronts.keys():
		if not there.has(id):
			_fronts.erase(id)
	if _beats.size() > 400:
		_beats.clear()

## The fight is over: what lay on the ground thaws and is gone.
func _leave() -> void:
	for t in traces:
		t["end"] = minf(float(t["end"]), time + between(1.0, 3.5))
	for i in litter.cap:
		var c := litter.mm.get_instance_custom_data(i)
		if c.r > 0.0 and c.r + c.g > time:
			litter.mm.set_instance_custom_data(i, Color(c.r, time - c.r + between(0.6, 3.0), c.b, 0.8))
	litter.until = minf(litter.until, time + 4.0)
	for p in _planted:
		p["end"] = minf(float(p["end"]), time + between(0.3, 1.6))
	for key in _walls:
		_fall_apart(_walls[key], 0.35)
	_walls.clear()
	_beats.clear()

# ---------------------------------------------------------------- the ground

## One place on the ground. half: half its size in metres along its own axes, a: its direction (radians).
func lay(at: Vector3, half: Vector2, a: float, own: Color, glow: float, spread: float, worn: float, seed: float) -> void:
	if _places >= PLACES:
		return
	var xf := Transform3D(Basis(Vector3.UP, a) * Basis.from_scale(Vector3((half.x + PAD) * 2.0, 1.0, (half.y + PAD) * 2.0)), at + Vector3(0, 0.03, 0))
	ground.set_instance_transform(_places, xf)
	ground.set_instance_color(_places, Color(glow, spread, worn, seed))
	ground.set_instance_custom_data(_places, own)
	_places += 1

## The place of a block: [middle, half size, direction, its shape for the shader], or [] when none of it is in the picture.
func place(z: Dictionary, mat: int) -> Array:
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	var r: float = z["r"]
	var a := deg_to_rad(float(z["angle"]))
	match String(z["shape"]):
		"circle", "mark", "tower":
			return [ground_at(x, y), Vector2(r, r) / M, 0.0, Color(8.0 * mat, 0, 0, 0)] if seen(x, y, r / M) else []
		"ring":
			return [ground_at(x, y), Vector2(r, r) / M, 0.0, Color(8.0 * mat + 1.0, float(z["inner"]) / maxf(1.0, r), deg_to_rad(float(z["gap_w"]) * 0.5),
				deg_to_rad(fposmod(Hazards.gap_angle(z), 360.0)))] if seen(x, y, r / M) else []
		"cone":
			return [ground_at(x, y), Vector2(r, r) / M, a, Color(8.0 * mat + 2.0, deg_to_rad(float(z["span"]) * 0.5), 0, 0)] if seen(x, y, r / M) else []
		"line":
			var c := cut(z)
			if c.y <= c.x:
				return []
			var mid := (c.x + c.y) * 0.5
			return [ground_at(x + cos(a) * mid, y - sin(a) * mid), Vector2((c.y - c.x) * 0.5, float(z["width"]) * 0.5) / M, a, Color(8.0 * mat + 3.0, 0, 0, 0)]
		"area":
			return [ground_at(x, y), Vector2(r, float(z["width"]) * 0.5) / M, a, Color(8.0 * mat + 3.0, 1.0, 0, 0)] if seen(x, y, r / M) else []
	return []

## Lays the ground of a block: one place for most shapes, two for a cross, one a cell for a board.
func ground_of(z: Dictionary, mat: int, glow: float, spread: float, worn: float, seed: float) -> bool:
	match String(z["shape"]):
		"cross":
			var x: float = z["x"]
			var y: float = float(z["y"]) + Hazards.FEET
			for k in 2:
				lay(ground_at(x, y), Vector2(z["r"], float(z["width"]) * 0.5) / M, deg_to_rad(float(z["angle"]) + 90.0 * k), Color(8.0 * mat + 3.0, 1.0, 0, 0), glow, spread, worn, seed + 0.3 * k)
			return true
		"board":
			for c in cells(z):
				lay(ground_at(c.x, c.y), Vector2.ONE * (float(z["r"]) * 0.5 / M - 0.06), 0.0, Color(8.0 * mat + 3.0, 1.0, 0, 0), glow, spread, worn, fmod(seed + c.x * 0.013 + c.y * 0.007, 1.0))
			return true
	var p := place(z, mat)
	if p.is_empty():
		return false
	lay(p[0], p[1], p[2], p[3], glow, spread, worn, seed)
	return true

## The dangerous cells of a board in the picture: their middles (world units, the level of the feet).
func cells(z: Dictionary) -> PackedVector2Array:
	var out := PackedVector2Array()
	var cell: float = z["r"]
	var B: Rect2 = z["bounds"]
	var h := sim.hero
	for iy in range(int(floorf((h.y - VIEW_Z * M) / cell)), int(ceilf((h.y + VIEW_Z * M) / cell))):
		for ix in range(int(floorf((h.x - VIEW_X * M) / cell)), int(ceilf((h.x + VIEW_X * M) / cell))):
			var q := Vector2((ix + 0.5) * cell, (iy + 0.5) * cell)
			if posmod(ix + iy, 2) == int(z["parity"]) and B.has_point(q):
				out.append(q + Vector2(0, Hazards.FEET))
	return out

## The fiery and the frozen half of a ring with a gap: what.call(middle, half size, its shape for the shader) for each.
func _halves(z: Dictionary, what: Callable) -> void:
	var p := place(z, BossMatter.FIRE)
	if p.is_empty():
		return
	var free: float = z["gap_w"]
	var gap := Hazards.gap_angle(z)
	var w := deg_to_rad(90.0 + free * 0.25)
	what.call(p[0], p[1], Color(8.0 * BossMatter.FIRE + 1.0, p[3].g, w, deg_to_rad(fposmod(gap + 90.0 - free * 0.25, 360.0))))
	what.call(p[0], p[1], Color(8.0 * BossMatter.ICE + 1.0, p[3].g, w, deg_to_rad(fposmod(gap - 90.0 + free * 0.25, 360.0))))

## The part of a strip that lies in the picture: from, to along it (world units).
func cut(z: Dictionary) -> Vector2:
	var a: float = z["angle"]
	var o := Vector2(z["x"], z["y"])
	var h := Vector2(sim.hero.x, sim.hero.y)
	var d := Vector2(U.ldx(1.0, a), U.ldy(1.0, a))
	var u := d.dot(h - o)
	var off := (h - o - d * u).length()
	var reach := 15.0 * M
	if off > reach:
		return Vector2.ZERO
	var half := sqrt(reach * reach - off * off)
	return Vector2(clampf(u - half, 0.0, z["r"]), clampf(u + half, 0.0, z["r"]))

## What a blow leaves on the ground: it glows a while, then only the soot or the rime stays until the fight is over.
func trace(z: Dictionary, mat: int, cool: float = 2.6, worn: float = 1.0) -> void:
	if z["shape"] == "board":                         # a few of its cells: all of them would take every place
		var C := cells(z)
		for i in mini(10, C.size()):
			var c := C[craft._rng.randi() % C.size()]
			keep(ground_at(c.x, c.y), Vector2.ONE * float(z["r"]) * 0.5 / M, 0.0, Color(8.0 * mat, 0, 0, 0), cool, worn * 0.8, c.x * 0.37 + c.y)
		return
	if z["shape"] == "cross":
		for k in 2:
			keep(ground_at(z["x"], float(z["y"]) + Hazards.FEET), Vector2(z["r"], float(z["width"]) * 0.5) / M, deg_to_rad(float(z["angle"]) + 90.0 * k), Color(8.0 * mat + 3.0, 1.0, 0, 0), cool, worn, float(z["id"]) + k)
		return
	var p := place(z, mat)
	if p.is_empty():
		return
	if burns(mat) and not dry(z["x"], float(z["y"]) + Hazards.FEET):       # on shallow water: a film of ash; ice lies there as a sheet
		worn *= 0.6
	var vast := _slabs and minf(p[1].x, p[1].y) > VAST            # half the room was struck: it goes out at once and pales, or it reads as the next warning
	keep(p[0], p[1], p[2], p[3], cool * (0.42 if vast else 1.0), worn, float(z["id"]))
	(traces[-1] as Dictionary)["vast"] = vast

func keep(at: Vector3, half: Vector2, a: float, own: Color, cool: float, worn: float, seed: float) -> void:
	if traces.size() >= TRACES:                       # the oldest makes room, but not at once
		var old := 0
		while old < traces.size() and float(traces[old]["end"]) < INF:
			old += 1
		if old < traces.size():
			traces[old]["end"] = time + 1.0
		if traces.size() >= TRACES + 8:
			traces.pop_front()
	traces.append({"at": at, "half": half, "a": a, "own": own, "seed": fmod(seed * 0.618, 1.0), "t0": time, "cool": cool, "worn": worn, "end": INF})

func _remember() -> void:
	var her := U.to3(sim.hero.x, sim.hero.y)
	for i in range(traces.size() - 1, -1, -1):
		var t: Dictionary = traces[i]
		var left := clampf(float(t["end"]) - time, 0.0, 1.0)
		if left <= 0.0:
			traces.remove_at(i)
			continue
		var at: Vector3 = t["at"]
		var far: float = maxf(t["half"].x, t["half"].y)
		if absf(at.x - her.x) > VIEW_X + far or absf(at.z - her.z) > VIEW_Z + far:
			continue
		var age := time - float(t["t0"])
		var glow := 1.0 - clampf(age / (float(t["cool"]) * 0.55), 0.0, 1.0)        # it cools fast: only what still hurts may shine
		var settled := lerpf(0.86, 0.42, clampf((age - 1.0) / 5.0, 0.0, 1.0))     # an old one does not hide the ground of the world
		if t.get("vast", false):
			settled = lerpf(0.80, 0.20, clampf((age - 0.4) / 2.4, 0.0, 1.0))
		lay(at, t["half"], t["a"], t["own"], glow * glow * 0.8, PAST, float(t["worn"]) * settled * left * clampf(age / 0.1, 0.0, 1.0), t["seed"])

## A splinter that stays where it fell.
func drop(p: Vector3, tone: Color, size: float) -> void:
	var a := between(0.0, TAU)
	var way := way(a, between(-0.05, 0.35)) * size
	var x := way.normalized()
	var z := x.cross(Vector3.UP).normalized()
	var c := tone.srgb_to_linear()
	var w := size * between(0.28, 0.5)
	litter.put(Transform3D(Basis(way, z.cross(x) * w, z * w), p + Vector3(0, 0.03, 0)), Color(c.r, c.g, c.b, 0.75), Color(time, 900.0, craft._rng.randf(), 0.6))

# ---------------------------------------------------------------- lights and points of light of this picture

func shine(p: Vector3, size: float, col: Color) -> void:
	if _glow_n >= _glows.size():
		_glows.append(fx.new_glow())
	var g: MeshInstance3D = _glows[_glow_n]
	_glow_n += 1
	g.position = p
	g.scale = Vector3.ONE * size
	g.set_instance_shader_parameter("tint", Color(col.r, col.g, col.b, 1.0))
	g.visible = true

func lamp(p: Vector3, col: Color, energy: float, reach: float) -> void:
	if _lamp_n >= LAMPS or energy <= 0.02:
		return
	var l: OmniLight3D = _lamps[_lamp_n]
	_lamp_n += 1
	l.position = p
	l.light_color = col
	l.light_energy = energy
	l.omni_range = reach
	l.visible = true

## The room darkens and takes the boss's colour through a great attack: what burns then is the only light. The world
## changes its own light in steps (WorldChange); what it set last is remembered here and never lost.
func _room(dt: float) -> void:
	var want := 0.0
	for b in sim.bosses.list:
		if b["dying"] or not b["main"] or (b["def"] as BossDef).mats.is_empty():
			continue
		var great: bool = String(b["cast"]) != "" and b["state"] in ["windup", "active", "enrage"]
		want = maxf(want, 1.0 if great else (0.45 if b["cage"] != null or b["state"] == "transition" else 0.0))
		var struck: bool = b.has("free") and Unleashed.busy(b)       # the place has the word
		if struck and not great:
			want = 0.7
		var p := picture("realm" if struck else (b["def"] as BossDef).id)
		_tint = p.tint() if p != null else Color(0.86, 0.74, 1.0)
		_slabs = (b["def"] as BossDef).id != "twins"
		ground_mat.set_shader_parameter("slabs", 1.0 if _slabs else 0.0)
	_dim = lerpf(_dim, want, 1.0 - exp(-dt * (2.6 if want > _dim else 1.3)))
	var k := 1.0 - DIM * _dim
	_dimmed("sun", fx.world.moon, "light_energy", k)
	_dimmed("ambient", fx.world.env, "ambient_light_energy", lerpf(1.0, 0.72, _dim))
	_dimmed("tone", fx.world.env, "ambient_light_color", _dim)

func _dimmed(key: String, what: Object, field: String, k: float) -> void:
	var is_now = what.get(field)
	var L: Array = _light.get(key, [null, is_now])
	if L[0] == null or L[0] != is_now:               # the world has set it anew
		L[1] = is_now
	var to = L[1]
	if _dim > 0.004:
		to = (L[1] as Color).lerp((L[1] as Color) * _tint, k) if field.ends_with("color") else float(L[1]) * k
	if to != is_now:
		what.set(field, to)
		to = what.get(field)
	L[0] = to
	_light[key] = L

# ---------------------------------------------------------------- the blocks of an attack

func _block(z: Dictionary) -> void:
	var L := look(z)
	var mat: int = L[0]
	var o: Dictionary = L[2]
	var age: float = z["age"]
	var warn: float = z["warning"]
	var act: float = z["active"]
	var pic: BossPicture = _picture_of(z) if L[1] == "own" or z.has("mat") else null
	if pic != null and L[1] != "own" and not pic.takes(z, mat):
		pic = null
	if age < warn:
		var lead: float = float(z["lead"]) if float(z["lead"]) >= 0.0 else warn
		if z["quiet"] or warn - age > lead:
			return
		var q := clampf(1.0 - (warn - age) / maxf(0.01, lead), 0.0, 1.0)
		if pic == null or not pic.signs(z, mat, o, q, warn - age):
			signs(z, L, q)
		return
	if age > warn + act:
		return
	var since := age - warn
	match String(L[1]):
		"own":
			if pic != null:
				pic.body(z, mat, o, since, act)
		"stand":
			stand(z, mat, o, since, act)
		"turn":
			_turn(z, mat, o, since, act)
		"ray":
			_ray(z, mat, o, since, act)
		"breath":
			_breath(z, mat, o, since, act)
		"quake":
			_quake(z, mat, o, since, act)
		"twister":
			_twister(z, mat, o, since, act)
		"erupt":
			_column(z, mat, o, since, act)
		"burst":
			if not z["hit_once"]:                         # its crystals stand already (_blow)
				stand(z, mat, o.merged({"low": true}), since, act)

## Before the blow: its element spreads over the ground, first a thin line, at last nearly white; flames lick out of
## the cracks, splinters break through.
func signs(z: Dictionary, L: Array, q: float) -> void:
	var mat: int = L[0]
	var o: Dictionary = L[2]
	var left: float = float(z["warning"]) - float(z["age"])
	var glow := (0.16 + 0.42 * q * q + 0.55 * clampf(1.0 - left / 0.18, 0.0, 1.0)) * float(o.get("sign", 1.0))
	var spread := minf(1.0, 0.25 + q * 1.1)
	var id := float(z["id"])
	var seed := fmod(id * 0.618, 1.0)
	if o.get("carried", false):
		_carried(z, mat, q, left)
		spread = 1.0
		glow *= 0.75 if left > TWINS.CARRY_LOCK else 1.25
	elif L[1] == "fall" and left < FALL:
		_falling(z, mat, 1.0 - left / FALL)
	if o.get("duo", false):                          # the half of the fire and the half of the ice
		var p := place(z, mat)
		if p.is_empty():
			return
		var rim: Color = p[3]
		if z["shape"] == "ring" and float(z["gap_w"]) > 0.0:
			_halves(z, func(at: Vector3, half: Vector2, own: Color) -> void: lay(at, half, 0.0, own, glow, spread, SCORCH * q if own.r < 8.0 else 0.0, seed))
		else:
			lay(p[0], p[1], p[2], rim, glow, spread, SCORCH * q, seed)
			lay(p[0], p[1], p[2], Color(rim.r + 8.0, rim.g, rim.b, rim.a), glow * 0.8, spread, 0.0, seed)
		return
	if not ground_of(z, mat, glow, spread, SCORCH * q if burns(mat) else (0.40 * smoothstep(0.0, 0.4, q) if mat == BossMatter.GLASS else 0.0), seed):
		return
	if left < 0.5 and beat("sign%d" % int(id), 0.045):
		var S := spots_of(z)
		if S.is_empty():
			return
		var s: Vector3 = S[craft._rng.randi() % S.size()]
		lick(ground_at(s.x, s.y), mat, left)

## A first lick of the element out of the ground before the blow.
func lick(foot: Vector3, mat: int, left: float) -> void:
	match style(mat):
		"flame":
			matter.blaze_up(foot, between(0.35, 0.7), between(0.3, 0.75), 0.3, flame(mat))
			craft.streak(foot, Vector3(between(-0.4, 0.4), between(1.5, 3.5), between(-0.4, 0.4)), foot.y, 0.05, 0.06, 0.5, tone(mat, 1.0), 0.6, -2.0, 1.0)
		"shard":
			splinter(foot, between(0.18, 0.4), Vector2.ZERO, left + 0.05, 0.0, mat)
		"ooze":
			craft.streak(foot, Vector3(between(-0.5, 0.5), between(1.2, 2.6), between(-0.5, 0.5)), foot.y, between(0.06, 0.12), 0.05, 0.5, tone(mat, 0.4), 0.2, -9.0, 0.6, 0.0, 0.5)
			matter.puff(foot + Vector3(0, 0.15, 0), between(0.6, 1.1), 0.8, BossMatter.HAZE[mat], Vector3(0, 0.5, 0))
		"web":
			var way := Vector3(between(-0.8, 0.8), between(0.5, 1.2), between(-0.8, 0.8))
			craft.strand(foot, foot + way, 0.035, 0.03, BossMatter.LAMP[mat], left + 0.1, 0.0, 0.2, 0.7, 0.6)
		"light":
			craft.strand(foot + Vector3(0, between(1.0, 2.6), 0), foot, 0.05, 0.0, BossMatter.LAMP[mat], 0.22, 0.0, 0.7, 0.3, 0.8)
		"bolt":
			craft.earth_bolt(foot + Vector3(0, 0.05, 0), between(0.0, TAU), between(0.4, 1.0), BossMatter.LAMP[mat], 0.0, 0.1)

## Places inside a block, each with its own chance; the same ones as long as the block lives.
func spots_of(z: Dictionary, step: float = 0.62) -> Array:
	var id := int(z["id"])
	if _spots.has(id):
		return _spots[id]
	var out: Array = []
	var x: float = z["x"]
	var y: float = z["y"]
	var r: float = z["r"]
	var gap := step * M
	var g := z.duplicate()
	var a := deg_to_rad(float(z["angle"]))
	if z["shape"] == "line":
		var c := cut(z)
		var w: float = float(z["width"]) * 0.5
		var rows := maxi(1, int(roundf(w * 2.0 / gap)))
		var u := c.x + gap * 0.4
		var i := 0
		while u < c.y:
			for k in rows:
				var h := chance(i * 3.7 + k * 17.1 + id)
				var v := ((k + 0.5) / rows * 2.0 - 1.0) * w * 0.86 + (h - 0.5) * gap * 0.5
				var uu := u + (chance(i * 9.1 + k + id) - 0.5) * gap * 0.7
				out.append(Vector3(x + cos(a) * uu + sin(a) * v, y - sin(a) * uu + cos(a) * v + Hazards.FEET, h))
			u += gap
			i += 1
	elif z["shape"] in ["board", "cross", "area"]:              # over the picture: what lies in it
		for iy in range(-int(VIEW_Z / step), int(VIEW_Z / step) + 1):
			for ix in range(-int(VIEW_X / step), int(VIEW_X / step) + 1):
				var px := sim.hero.x + (ix + chance(ix * 5.9 + iy * 2.3 + id) - 0.5) * gap
				var py := sim.hero.y + (iy + chance(ix * 3.1 + iy * 5.7 + id) - 0.5) * gap
				if Hazards.contains(g, px, py):
					out.append(Vector3(px, py + Hazards.FEET, chance(ix * 7.3 + iy * 31.7 + id)))
	else:
		g["gap_w"] = 0.0
		g["r"] = r - 5.0
		var n := int(ceilf(r / gap))
		for iy in range(-n, n + 1):
			for ix in range(-n, n + 1):
				var h := chance(ix * 7.3 + iy * 31.7 + id)
				var px := x + (ix + (0.5 if iy % 2 != 0 else 0.0) + (chance(ix * 5.9 + iy * 2.3 + id) - 0.5) * 0.9) * gap
				var py := y + (iy + (chance(ix * 3.1 + iy * 5.7 + id) - 0.5) * 1.3) * gap * 0.92
				if seen(px, py) and Hazards.contains(g, px, py):
					out.append(Vector3(px, py + Hazards.FEET, h))
	_spots[id] = out
	return out

# ---------------------------------------------------------------- what falls

## A fire that hangs over her and follows her: it drops when it strikes. Embers run up round her, so she sees that it
## is she who carries it.
func _carried(z: Dictionary, mat: int, q: float, left: float) -> void:
	var foot := ground_at(z["x"], float(z["y"]) + Hazards.FEET)
	var fall := clampf(1.0 - left / HANG, 0.0, 1.0)
	var big: float = 1.35 if look(z)[2].get("big", false) else 1.0
	var high := lerpf(4.6, 0.2, fall * fall)
	var p := foot + Vector3(0.0, high, 0.0) + Vector3(sin(time * 3.1), 0.0, cos(time * 2.3)) * 0.12 * (1.0 - fall)
	comet(p, Vector3(between(-0.05, 0.05), 1.0, -0.12).normalized(), (0.62 + 0.80 * q) * big, mat, 0.60 + 0.70 * fall)
	if left > TWINS.CARRY_LOCK and beat("carry%d" % int(z["id"]), 0.028):
		var a := time * 9.0 + between(-0.3, 0.3)
		var at := foot + way(a) * 0.62 + Vector3(0, between(0.05, 0.5), 0)
		craft.streak(at, way(a + PI * 0.5) * 2.4 + Vector3(0, between(1.6, 3.4), 0), foot.y, between(0.05, 0.09), 0.11, between(0.45, 0.8), tone(mat, 1.0), 0.8, -1.0, 1.4)

## Something falls: a comet of fire, a pillar of ice with its point down, a burning drop of poison.
func _falling(z: Dictionary, mat: int, u: float) -> void:
	var foot := ground_at(z["x"], float(z["y"]) + Hazards.FEET)
	var h := chance(float(z["id"]))
	var from := Vector3(-2.2 + 3.2 * h, 9.0, -2.6)
	var p := foot + from * (1.0 - u * u)
	var k := float(z["r"]) / 62.0
	match style(mat):
		"flame", "ooze":
			comet(p, from.normalized(), 0.85 * k, mat, 1.2)
			return
		"bolt", "web":
			return
	var way := -from.normalized()
	for i in 3:                                       # one great crystal, two at its side
		var off := Vector3.ZERO if i == 0 else Vector3(0.22 * (1.0 if i == 1 else -1.0), 0.25, 0.1) * k
		fly(p + off - way * (1.5 if i == 0 else 0.9) * k, way * (1.9 if i == 0 else 1.15) * k, (0.42 if i == 0 else 0.26) * k, tone(mat, 0.35 + 0.25 * i), h + i, BossMatter.SHINE[mat])
	if beat("icefall%d" % int(z["id"]), 0.03):
		craft.streak(p - way * 0.5, from.normalized() * between(0.5, 2.0) + Vector3(between(-0.6, 0.6), 0, between(-0.6, 0.6)), foot.y, 0.05, 0.12, 0.4, tone(mat, 1.0), 0.8, -4.0, 1.0)
		matter.puff(p - way * 0.8, 0.9 * k, 0.5, BossMatter.HAZE[mat], Vector3(0, 0.3, 0))

## A burning head with its flames streaming along `back`.
func comet(p: Vector3, back: Vector3, s: float, mat: int, tail: float) -> void:
	var side := back.cross(Vector3(0, 0, 1)).normalized()
	var col := flame(mat)
	for i in 5:
		var f := float(i) - 2.0
		craft.jet(p + side * f * 0.10 * s - back * 0.35 * s, (back + side * f * 0.10 + Vector3(sin(time * 12.0 + i * 2.0), 0, 0) * 0.06) * (2.7 - 0.4 * absf(f)) * s * tail,
			(1.35 - 0.16 * absf(f)) * s, col, i * 3.0 + s, 1.0, 1.7)
	shine(p, 1.05 * s, BossMatter.core(mat))
	shine(p, 3.0 * s, BossMatter.halo(mat))
	lamp(p, BossMatter.LAMP[mat], 2.6 * s, 6.5)
	if beat("soot%d" % int(p.x * 0.5), 0.05):
		matter.blast(p + back * 1.1 * s, 1.1 * s, 0.6, col, BossMatter.HAZE[mat] if style(mat) != "shard" else SMOKE, 0.7, back * 1.2 + Vector3(0, 0.4, 0), 0.8)

## A crystal in the air, this picture.
func fly(p: Vector3, way: Vector3, wide: float, col: Color, own: float, shine: float = 1.0) -> void:
	if _flies >= flying.instance_count:
		return
	var x := way.normalized()
	var z := x.cross(Vector3.UP)
	z = Vector3(0, 0, 1) if z.length() < 0.05 else z.normalized()
	var b := Basis(x, z.cross(x), z).rotated(x, own * 5.0)
	var c := col.srgb_to_linear()
	flying.set_instance_transform(_flies, Transform3D(Basis(b.x * way.length(), b.y * wide, b.z * wide), p))
	flying.set_instance_color(_flies, Color(c.r, c.g, c.b, shine))
	flying.set_instance_custom_data(_flies, Color(99.87, 1000.0, fmod(own, 1.0), 0.1))
	_flies += 1

# ---------------------------------------------------------------- the blow

## A block strikes (hz_on). True when its picture is made here.
func strike(e: Dictionary) -> bool:
	var z := {}
	for h in sim.hazards.list:
		if h["id"] == e["id"]:
			z = h
			break
	if z.is_empty() or not owns(z):
		return false
	var L := look(z)
	var mat: int = L[0]
	var o: Dictionary = L[2]
	var cues: Array = z["cue"] if z.get("cue") is Array else [z.get("cue", "")]        # a court boss names several
	for cue: String in cues:
		if cue != "" and fx.crowd("bc_cue_" + cue) < 2:
			fx.audio.play(cue, 0.8 / sqrt(cues.size()))
	if z.has("mat"):
		var own := _picture_of(z)
		if own != null and own.takes(z, mat):
			own.blow(z, mat, o)
			return true
	match String(L[1]):
		"own":
			var pic := _picture_of(z)
			if pic != null:
				pic.blow(z, mat, o)
		"fall", "erupt":
			impact(z, mat, o)
		"burst", "breath":
			blow(z, mat, o)
		"smash":
			smash(z, mat, o)
		"turn":
			if float(z["grow_from"]) >= 0.0:
				sound(mat, "cast")
			elif o.get("duo", false):
				_halves(z, func(at: Vector3, half: Vector2, own: Color) -> void: keep(at, half, 0.0, own, 1.6, 0.8, float(z["id"])))
			else:
				trace(z, mat, 1.6, 0.8)
		"stand":
			trace(z, mat, 1.6, 0.8)
		"quake":
			sound(mat, "big", 0.9)
			fx.rig.add_trauma(0.32)
		"twister":
			sound(mat, "cast")
		"ray":
			sound(mat, "cast")
			fx.rig.add_trauma(0.2)
			trace(z, mat, 2.4, 0.8)
		"none":
			sound(mat, "cast")
			fx.rig.add_trauma(0.12)
			trace(z, mat, 1.2, 0.8)
	return true

func sound(mat: int, what: String, loud: float = 0.7) -> void:
	if fx.crowd("bc_%d_%s" % [mat, what]) > 2:
		return
	fx.audio.play(BossMatter.CUES[mat][["cast", "big", "hit"].find(what)], loud)

## What fell strikes: the ground breaks, fire or splinters fly out of it, a crater stays.
func impact(z: Dictionary, mat: int, o: Dictionary) -> void:
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	var r: float = float(z["r"]) / M
	var big: bool = o.get("big", false)
	sound(mat, "big" if big else "hit")
	fx.rig.add_trauma(0.30 if big else 0.14)
	if not seen(x, y, 1.0):
		return
	var foot := ground_at(x, y)
	crater(x, y, r, mat, 1.0 if big else 0.8)
	trace(z, mat, 3.4, 1.0)
	match style(mat):
		"flame":
			fireball(foot, r, 1.0, mat)
			for i in craft.some(6):
				var a := i * 2.4 + between(0.0, 1.0)
				var p := ground_at(x + cos(a) * r * M * 0.5 * sqrt((i + 0.3) / 6.0), y - sin(a) * r * M * 0.5 * sqrt((i + 0.3) / 6.0))
				var high := between(0.8, 1.7)
				later(between(0.02, 0.16), func() -> void: matter.blaze_up(p, high * 1.3, high, between(0.6, 1.3), flame(mat), true))
		"ooze":
			bursts_open(foot, r, mat)
		"bolt":
			sky_bolt(foot, r, mat)
		"light":
			light_falls(foot, r, mat)
			ice_star(foot, r * 0.8, x, y, mat)
		_:
			ice_star(foot, r, x, y, mat)

## The flash and the thrown fire of an explosion of radius r (metres).
func fireball(foot: Vector3, r: float, k: float, mat: int = BossMatter.FIRE) -> void:
	var c := foot + Vector3(0, 0.4, 0)
	var col := flame(mat)
	var haze: Color = BossMatter.HAZE[mat]
	fx.flare(c + Vector3(0, 0.3, 0), Color(1.0, 0.92, 0.78) if mat == BossMatter.FIRE else Color.WHITE.lerp(BossMatter.LAMP[mat], 0.4), minf(1.4 + r * 0.7, 3.8))
	fx.flash(c + Vector3(0, 0.9, 0), BossMatter.LAMP[mat], 20.0 * k, minf(4.5 + r * 3.0, 15.0), 0.42)
	matter.blast(c, clampf(r * 2.3, 2.2, 6.5), 0.95, col, haze, 1.5, Vector3(0, 0.9, 0), 0.78)
	for i in craft.some(5, k):
		var a := i * TAU / 5.0 + between(-0.4, 0.4)
		matter.blast(c + way(a) * r * between(0.25, 0.55), clampf(r * between(0.8, 1.6), 1.0, 4.0), between(0.45, 0.9), col, haze, between(0.8, 1.3), way(a, 0.5) * between(1.2, 3.2), between(0.65, 0.9))
	for i in craft.some(int(11 + 3 * r), k):
		var v := way(between(0.0, TAU), between(0.2, 1.05)) * (3.4 + r * 2.2) * between(0.6, 1.35)
		var wide := between(0.12, 0.30)
		var life := between(0.6, 1.1)
		if i % 2 == 0:
			craft.fume(c, v, foot.y, wide * 0.8, life * 1.6, FxSpells.SOOT_TRAIL, -13.0, 1.9)
		craft.streak(c, v, foot.y, wide, between(0.08, 0.13), life, tone(mat, 1.0), 1.0, -13.0, 1.9)
	for i in craft.some(26, k):
		craft.streak(c, way(between(0.0, TAU), between(0.1, 1.3)) * between(1.5, 4.0 + r * 1.8), foot.y, between(0.04, 0.10), between(0.03, 0.08), between(0.7, 1.8), tone(mat, 1.0), 0.7, -10.0, 1.4)
	if fx.crowd("bc_dust") < 4:
		matter.ring(foot + Vector3(0, 0.05, 0), minf(r * 2.8, 9.0), 0.95, FxSpells.SOOT_RING)

## A bag of poison bursts, water crashes down: a crown of thick drops, a dull cloud that rolls outwards.
func bursts_open(foot: Vector3, r: float, mat: int) -> void:
	var haze: Color = BossMatter.HAZE[mat]
	fx.flash(foot + Vector3(0, 0.9, 0), BossMatter.LAMP[mat], 9.0, minf(4.0 + r * 2.4, 12.0), 0.4)
	matter.blast(foot + Vector3(0, 0.35, 0), clampf(r * 1.9, 1.8, 5.5), 0.9, tone(mat, 0.2) * 0.75, haze, 0.65, Vector3(0, 0.7, 0), 0.9)
	var n := craft.some(clampi(int(16 + 9 * r), 16, 46))
	for i in n:
		var a := i * TAU / n + between(-0.15, 0.15)
		var up := between(0.55, 1.25)
		craft.streak(foot + way(a) * r * 0.3 + Vector3(0, 0.1, 0), way(a, up) * (2.6 + r * 1.5) * between(0.6, 1.25), foot.y, between(0.08, 0.20), between(0.05, 0.09), between(0.6, 1.0),
			tone(mat, between(0.0, 0.6)), 0.25, -13.0, 0.9, 0.0, 0.62)
	for i in craft.some(5):
		var a := i * TAU / 5.0 + between(-0.4, 0.4)
		matter.puff(foot + way(a) * r * 0.45 + Vector3(0, 0.3, 0), between(1.4, 2.2), between(1.1, 1.8), haze, way(a, 0.25) * between(0.8, 1.8))

## Lightning strikes a place.
func sky_bolt(foot: Vector3, r: float, mat: int) -> void:
	var col: Color = BossMatter.LAMP[mat]
	var top := foot + Vector3(between(-1.6, 1.6), 9.5, -2.0)
	craft.stroke(top, foot, 0.42, col, 0.20, 0.0, 2, 6, 1.0)
	craft.stroke(top + Vector3(0.3, 0, 0), foot, 0.24, col, 0.14, 0.07, 1, 3, 0.8)
	fx.flare(foot + Vector3(0, 0.4, 0), Color(0.92, 0.97, 1.0), minf(1.6 + r * 0.6, 3.6))
	fx.flash(foot + Vector3(0, 1.0, 0), col, 22.0, minf(6.0 + r * 2.4, 14.0), 0.3)
	for i in craft.some(clampi(int(5 + 2 * r), 5, 14)):
		craft.earth_bolt(foot + Vector3(0, 0.06, 0), i * TAU / 7.0 + between(-0.4, 0.4), r * between(0.55, 1.05), col, between(0.0, 0.09), between(0.12, 0.24))
	spray(foot + Vector3(0, 0.3, 0), foot.y, 20, 3.0 + r * 1.4, mat)
	matter.puff(foot + Vector3(0, 0.4, 0), minf(1.4 + r, 3.2), 1.0, BossMatter.HAZE[mat], Vector3(0, 0.9, 0))

## A shaft of light falls on a place.
func light_falls(foot: Vector3, r: float, mat: int) -> void:
	var col: Color = BossMatter.LAMP[mat]
	for i in 4:
		var off := way(i * 1.7) * r * 0.22 * i
		craft.strand(foot + off + Vector3(-0.6, 9.0, -1.6), foot + off, (0.62 if i == 0 else 0.22) * minf(1.6, r), 0.0, col, 0.30 + 0.06 * i, 0.02 * i, 1.0 if i == 0 else 0.5, 0.0, 0.9)
	fx.flare(foot + Vector3(0, 0.5, 0), Color(1.0, 0.97, 0.90), minf(1.6 + r * 0.7, 3.8))
	fx.flash(foot + Vector3(0, 1.0, 0), col, 18.0, minf(5.0 + r * 2.6, 13.0), 0.4)

## Splinters laid out like rays from where the ice struck; the spray, the breath of frost, and what stays lying.
func ice_star(foot: Vector3, r: float, x: float, y: float, mat: int = BossMatter.ICE) -> void:
	var haze: Color = BossMatter.HAZE[mat]
	if mat == BossMatter.ICE:
		fx.flare(foot + Vector3(0, 0.4, 0), Color(0.80, 0.94, 1.0), minf(1.2 + r * 0.5, 3.0))
	fx.flash(foot + Vector3(0, 0.9, 0), BossMatter.LAMP[mat], 14.0 * maxf(0.4, BossMatter.SHINE[mat]), minf(4.0 + r * 2.4, 12.0), 0.4)
	var many := craft.some(clampi(int(r * r * 20.0), 26, 120))
	for i in many:
		var u := sqrt((i + 0.6) / many)
		var a := i * 2.39996 + between(-0.25, 0.25)
		var great := i % 7 == 0
		var long := (0.35 + 0.65 * u) * (between(1.0, 1.7) if great else between(0.35, 0.85)) * minf(1.3, 0.6 + r * 0.3)
		var p := ground_at(x + cos(a) * r * M * u * 0.95, y - sin(a) * r * M * u * 0.95)
		shard(p, way(a, deg_to_rad(lerpf(68.0, 30.0, u) + between(-9.0, 9.0))) * long, long * between(0.16, 0.28), 0.7 + 0.5 * u + between(0.0, 0.3), u * 0.09, 0.3, -1.0, mat)
	spray(foot + Vector3(0, 0.3, 0), foot.y, 22, 2.0 + r * 1.6, mat)
	for i in craft.some(4):
		matter.puff(foot + way(i * 1.57 + between(-0.4, 0.4)) * r * 0.5 + Vector3(0, 0.25, 0), between(1.2, 2.0), between(0.8, 1.2), haze, way(i * 1.57) * 1.4)
	for i in craft.some(7):
		var a := between(0.0, TAU)
		var far := r * between(0.4, 1.25) * M
		drop(ground_at(x + cos(a) * far, y - sin(a) * far), tone(mat, between(0.1, 0.6)), between(0.14, 0.34))

func spray(p: Vector3, floor_y: float, n: int, fast: float, mat: int = BossMatter.ICE) -> void:
	for i in craft.some(n):
		craft.streak(p, way(between(0.0, TAU), between(0.15, 1.2)) * fast * between(0.4, 1.3), floor_y, between(0.03, 0.075), between(0.03, 0.07), between(0.4, 0.9), tone(mat, 1.0), 1.0, -9.0, 1.6,
			0.0, maxf(0.35, BossMatter.SHINE[mat]))

func shard(foot: Vector3, way: Vector3, wide: float, life: float, delay: float = 0.0, crumble: float = 0.3, pale: float = -1.0, mat: int = BossMatter.ICE) -> int:
	var at := craft.shards.next
	craft.shard(foot - Vector3(0, 0.06, 0), way, wide, tone(mat, pale if pale >= 0.0 else between(0.1, 0.7)), life, delay, BossMatter.SHINE[mat], crumble)
	return at

## A splinter that leans a little away from `from` (world direction in the ground plane, metres).
func splinter(foot: Vector3, long: float, lean: Vector2, life: float, delay: float = 0.0, mat: int = BossMatter.ICE) -> void:
	var way := Vector3(lean.x + between(-0.3, 0.3), 1.0, lean.y + between(-0.3, 0.3)).normalized() * long
	shard(foot, way, long * between(0.2, 0.32) * (0.62 if mat == BossMatter.THORN else 1.0), life, delay, 0.3, -1.0, mat)

## The broken ground round an impact: plates tip outwards, a few stones fly.
func crater(x: float, y: float, r: float, mat: int, k: float) -> void:
	var wet := not dry(x, y)
	fx.world.ripple(x, y, 1.0 if wet else 0.4)
	if wet:                                             # shallow water: it splashes, and the plates of the floor come up through it
		splash(ground_at(x, y), r)
	var n := craft.some(clampi(int(r * (4.0 if wet else 6.0)), 5, 15), k)
	for i in n:
		var a := (i + between(-0.3, 0.3)) * TAU / n
		var far := r * between(0.45, 0.8) * M
		var p := ground_at(x + cos(a) * far, y - sin(a) * far)
		craft.slab(p + Vector3(0, 0.015, 0), a + between(-0.3, 0.3), between(0.55, 1.05) * minf(1.3, 0.55 + r * 0.35), between(0.35, 0.75), between(0.05, 0.16), between(1.1, 1.9), 0.0)
	if not wet and fx.crowd("bc_thud") < 4:
		matter.thud(ground_at(x, y), r * 2.4, 0.5 if mat == BossMatter.ICE else 0.7)

## Water thrown up in a crown.
func splash(foot: Vector3, r: float) -> void:
	for i in craft.some(18):
		var a := i * TAU / 18.0 + between(-0.15, 0.15)
		craft.streak(foot + way(a) * r * 0.35, way(a, between(0.7, 1.25)) * between(2.5, 5.5), foot.y, between(0.05, 0.12), 0.09, between(0.5, 0.95), Color(0.66, 0.80, 0.86), 0.5, -13.0, 0.8, 0.0, 0.7)
	for i in craft.some(3):
		matter.puff(foot + way(i * 2.1) * r * 0.3 + Vector3(0, 0.4, 0), between(1.2, 1.9), 0.7, Color(0.72, 0.82, 0.86, 0.22), Vector3(0, 1.6, 0))

## A blow that takes its whole shape at once: it runs through it within o.run seconds.
func blow(z: Dictionary, mat: int, o: Dictionary) -> void:
	var big: bool = o.get("big", false)
	var duo: bool = o.get("duo", false)
	var lasts: bool = not z["hit_once"]
	sound(mat, "big" if big else "cast", 0.8 if big else 0.55)
	if duo:
		sound(BossMatter.ICE, "big", 0.8)
	fx.rig.add_trauma(0.34 if big else 0.12)
	trace(z, BossMatter.ICE if duo else mat, 2.8, 1.0)
	if duo:
		trace(z, BossMatter.FIRE, 2.2, 0.55)
	var S := spots_of(z)
	if S.is_empty():
		return
	var run: float = o.get("run", 0.1)
	var from := Vector2(z["x"], float(z["y"]) + Hazards.FEET)
	var a0: float = z["angle"]
	var reach := maxf(1.0, float(z["r"]))
	var inner: float = z["inner"]
	var crowd := fx.crowd("bc_blow")
	var share := 1.0 if crowd < 2 else 0.6
	var c := middle(z)
	fx.flash(ground_at(c.x, c.y) + Vector3(0, 1.4, 0), BossMatter.LAMP[mat] if not duo else Color(0.85, 0.72, 1.0), 24.0 if big else 14.0, 14.0 if big else 9.0, 0.45)
	if big:
		fx.bend(ground_at(from.x, from.y) + Vector3(0, 0.4, 0), minf(reach / M, 9.0), 0.6, 0.24)
	if big and z["shape"] == "circle":
		crater(from.x, from.y, reach / M, mat, 1.0)
		fx.flare(ground_at(from.x, from.y) + Vector3(0, 0.6, 0), Color(0.95, 0.95, 1.0), 4.0)
	if o.get("tears", false):
		_tears(z, run)
	var few := minf(1.0, float(o.get("many", 105.0)) / S.size())              # so many tongues at once, spread over all of it
	var fills := clampf(sqrt(0.38 / few), 1.0, 2.0) if o.get("fills", false) else 1.0       # over a vast place the tongues are greater, not rarer
	var spares: bool = o.get("spares", false)
	for i in S.size():
		var s: Vector3 = S[i]
		var d := Vector2(s.x, s.y) - from
		var u := clampf((d.length() - inner) / maxf(1.0, reach - inner), 0.0, 1.0)
		var low := 1.0
		if spares:                                       # low round the place it leaves free, lowest before it, where they would stand over it
			low = lerpf(0.22, 1.0, smoothstep(0.0, 1.1 if d.y < 0.0 else 3.4, (d.length() - inner) / M))
		if z["shape"] == "line":
			u = clampf(d.dot(Vector2(U.ldx(1.0, a0), U.ldy(1.0, a0))) / reach, 0.0, 1.0)
		elif z["shape"] in ["board", "cross", "area"]:
			u = s.z
		var delay := u * run
		var foot := ground_at(s.x, s.y)
		var m := mat
		if duo:
			var fire := chance(s.z * 91.0) < 0.45 if z["shape"] == "circle" else (i / 3) % 2 == 0
			m = BossMatter.FIRE if fire else BossMatter.ICE
		if not breaks_out(m) and chance(s.z * 53.0 + i) > few:
			continue
		var lean := d.normalized() * lerpf(0.25, 0.85, u) if z["shape"] != "line" else Vector2.ZERO
		var stay := (float(z["active"]) if lasts else float(o.get("stay", 0.35))) + between(0.25, 0.8)
		tuft(m, foot, s.z, lean, u, delay, stay, float(o.get("tall", 1.0)) * (lerpf(1.35, 1.0, few) if burns(m) else 1.0) * fills * low, share, 0.55 if spares else 1.0)
	# the front of the blow throws embers or ice before it
	for i in craft.some(26 if big else 14, share):
		var s: Vector3 = S[craft._rng.randi() % S.size()]
		var foot := ground_at(s.x, s.y)
		var d := (Vector2(s.x, s.y) - from).normalized()
		var v := Vector3(d.x, 0, d.y) * between(1.0, 5.0) + Vector3(between(-1, 1), between(2.0, 6.0), between(-1, 1))
		if not breaks_out(mat) and not (duo and i % 2 == 0):
			craft.streak(foot + Vector3(0, 0.3, 0), v, foot.y, between(0.05, 0.14), between(0.06, 0.1), between(0.6, 1.4), tone(mat, 1.0), 0.8, -9.0, 1.4, run * 0.5, 1.0 if style(mat) != "ooze" else 0.6)
		else:
			var m := BossMatter.ICE if duo else mat
			craft.streak(foot + Vector3(0, 0.3, 0), v, foot.y, between(0.03, 0.08), 0.06, between(0.5, 1.0), tone(m, 1.0), 1.0, -10.0, 1.5, run * 0.5, maxf(0.35, BossMatter.SHINE[m]))
			if i % 4 == 0:
				drop(foot, tone(m, between(0.1, 0.6)), between(0.14, 0.34))

## Along a strip the ground tears open: its plates tip away from the crack to both sides.
func _tears(z: Dictionary, run: float) -> void:
	var span := cut(z)
	var a := deg_to_rad(float(z["angle"]))
	var u := span.x + 18.0
	var side := 1.0
	fx.audio.play("e_earth_big", 0.6)
	while u < span.y:
		var out := side * float(z["width"]) * between(0.22, 0.42)
		var p := ground_at(float(z["x"]) + cos(a) * u + sin(a) * out, float(z["y"]) + Hazards.FEET - sin(a) * u + cos(a) * out)
		if dry(p.x * M + U.WORLD_HALF, p.z * M + U.WORLD_HALF):
			craft.slab(p + Vector3(0, 0.015, 0), a - side * PI * 0.5 + between(-0.4, 0.4), between(0.6, 1.15), between(0.4, 0.85), between(0.10, 0.30), between(1.0, 1.7), u / maxf(1.0, float(z["r"])) * run)
		u += between(20.0, 34.0)
		side = -side

## The middle of what a block takes (world units).
static func middle(z: Dictionary) -> Vector2:
	var p := Vector2(z["x"], float(z["y"]) + Hazards.FEET)
	if z["shape"] in ["cone", "line"]:
		var far := minf(float(z["r"]) * 0.55, 420.0)
		p += Vector2(U.ldx(far, z["angle"]), U.ldy(far, z["angle"]))
	return p

## One piece of a blow at its place, as its matter does it. h: its own chance, lean: away from the middle, u: how far out.
func tuft(mat: int, foot: Vector3, h: float, lean: Vector2, u: float, delay: float, life: float, tall: float, share: float, brief: float = 1.0) -> void:
	match style(mat):
		"flame":
			_flame_leaps(foot, h, u, delay, tall, share, mat, brief)
		"shard":
			_crystals(foot, h, lean, life, delay, share, mat)
		"ooze":
			gush(foot, h, lean, delay, tall, share, mat)
		"web":
			threads(foot, h, lean, delay, life, tall, mat)
		"light":
			_beam_down(foot, h, delay, tall, mat)
		"bolt":
			var col: Color = BossMatter.LAMP[mat]
			craft.earth_bolt(foot + Vector3(0, 0.06, 0), h * 40.0, between(0.7, 1.7), col, delay, between(0.12, 0.24))
			if h > 0.90:
				craft.stroke(foot + Vector3(between(-1.0, 1.0), 8.5, -1.5), foot, 0.30, col, 0.18, delay, 1, 4, 1.0)
			elif h > 0.6:
				later(delay, func() -> void: spray(foot + Vector3(0, 0.2, 0), foot.y, 4, 3.0, mat))

## One tongue of a closed fire: they stand close and at different heights, so they are one body.
func _flame_leaps(foot: Vector3, h: float, u: float, delay: float, tall: float, share: float, mat: int = BossMatter.FIRE, brief: float = 1.0) -> void:
	var high := (1.0 + 1.5 * h) * tall * lerpf(0.75, 1.15, sin(PI * clampf(u, 0.05, 0.95)))
	var wide := high * between(0.85, 1.15)
	var life := (between(0.36, 1.05) + 0.15 * h) * brief    # neighbours do not die together
	later(delay, func() -> void: matter.blaze_up(foot - Vector3(0, 0.08, 0), wide, high, life, flame(mat), true))
	if h > 0.80 and tall > 0.5:
		later(delay + 0.04, func() -> void: matter.blast(foot + Vector3(0, 0.5, 0), between(1.4, 2.4) * tall, between(0.6, 0.95), flame(mat), BossMatter.HAZE[mat], 1.1 * share, Vector3(0, 1.4, 0), 0.9))

## A tuft of crystals: now and then a great one among small ones.
func _crystals(foot: Vector3, h: float, lean: Vector2, life: float, delay: float, share: float, mat: int = BossMatter.ICE) -> void:
	if mat == BossMatter.THORN and h > 0.45:              # roots: they come out, writhe and curl over
		root_out(foot, h, lean, life, delay)
		return
	var great := h > 0.78
	var long := between(1.05, 1.7) if great else 0.30 + 0.65 * h
	splinter(foot, long, lean, life, delay, mat)
	if craft._rng.randf() < 0.75 * share:
		splinter(foot + Vector3(between(-0.2, 0.2), 0, between(-0.2, 0.2)), long * between(0.35, 0.65), lean * 1.3, life * between(0.75, 1.0), delay + 0.02, mat)
	if great and craft._rng.randf() < 0.6:
		later(delay, func() -> void: matter.puff(foot + Vector3(0, 0.3, 0), between(1.0, 1.7), 0.9, BossMatter.HAZE[mat], Vector3(lean.x, 0.5, lean.y)))

## A root breaks out of the ground. h: its own chance (long and short ones), lean: where it reaches.
func root_out(foot: Vector3, h: float, lean: Vector2, life: float, delay: float = 0.0, k: float = 1.0) -> void:
	var yaw := atan2(-lean.y, lean.x) if lean.length() > 0.05 else between(0.0, TAU)
	var long := lerpf(0.9, 2.5, h * h) * k
	plant("vine", foot, yaw + between(-0.7, 0.7), Vector3.ONE * long, tone(BossMatter.THORN, 0.05 + 0.25 * craft._rng.randf()), life + 0.35, {"delay": delay, "curl": between(0.7, 2.6), "grow": between(0.12, 0.22)})
	if h > 0.7:
		later(delay, func() -> void:
			matter.puff(foot + Vector3(0, 0.25, 0), between(0.9, 1.5), 0.8, matter.earth(0.42), Vector3(lean.x, 0.7, lean.y))
			if dry(foot.x * M + U.WORLD_HALF, foot.z * M + U.WORLD_HALF):
				craft.slab(foot + Vector3(0, 0.015, 0), yaw, between(0.45, 0.9), between(0.3, 0.7), between(0.06, 0.2), life * 0.8))

## Poison or water shoots up and falls back in thick drops.
func gush(foot: Vector3, h: float, lean: Vector2, delay: float, tall: float, share: float, mat: int) -> void:
	for i in 2 if h < 0.6 else 4:
		craft.streak(foot + Vector3(0, 0.05, 0), Vector3(lean.x * 1.6 + between(-0.8, 0.8), between(2.0, 3.6 + 2.6 * h) * tall, lean.y * 1.6 + between(-0.8, 0.8)), foot.y, between(0.08, 0.20), between(0.05, 0.10),
			between(0.5, 0.95), tone(mat, between(0.0, 0.7)), 0.25, -12.0, 0.7, delay + between(0.0, 0.05), 0.62)
	if h > 0.5:
		later(delay, func() -> void: matter.blast(foot + Vector3(0, 0.3, 0), between(1.1, 1.9) * tall, between(0.6, 0.95), tone(mat, 0.2) * 0.75, BossMatter.HAZE[mat], 0.6 * share, Vector3(lean.x, 1.1, lean.y), 0.9))
	elif h > 0.3:
		later(delay, func() -> void: matter.puff(foot + Vector3(0, 0.25, 0), between(1.0, 1.7), 1.0, BossMatter.HAZE[mat], Vector3(lean.x, 0.7, lean.y)))

## Threads shoot out of the ground and stay taut; between them small hooks of hardened silk.
func threads(foot: Vector3, h: float, lean: Vector2, delay: float, life: float, tall: float, mat: int) -> void:
	var way := Vector3(lean.x + between(-0.9, 0.9), between(0.25, 1.1) * tall, lean.y + between(-0.9, 0.9)).normalized() * (0.6 + 1.3 * h)
	craft.strand(foot, foot + way, 0.05, 0.02, BossMatter.LAMP[mat], life, delay, 0.25, 0.85, 0.75, 0.05)
	if h > 0.35:
		splinter(foot, 0.25 + 0.85 * h * tall, lean, life, delay, mat)
	if h > 0.72:
		later(delay, func() -> void: matter.puff(foot + Vector3(0, 0.3, 0), between(0.9, 1.6), 0.9, BossMatter.HAZE[mat], Vector3(lean.x, 0.6, lean.y)))

## A thin shaft of light stands on a place; where it falls the ground throws sparks.
func _beam_down(foot: Vector3, h: float, delay: float, tall: float, mat: int) -> void:
	var col: Color = BossMatter.LAMP[mat]
	if h > 0.35:
		craft.strand(foot + Vector3(-0.15, (1.6 + 2.6 * h) * tall, -0.4), foot, between(0.10, 0.26), 0.0, col, between(0.22, 0.42), delay, 0.9, 0.9, 0.8)
	craft.streak(foot + Vector3(0, 0.1, 0), Vector3(between(-0.8, 0.8), between(1.5, 4.5), between(-0.8, 0.8)), foot.y, between(0.04, 0.09), 0.08, between(0.5, 1.0), tone(mat, 1.0), 1.0, -5.0, 1.2, delay)

## The ground itself is struck (a tail, a foot, a jaw): plates jump up one after the other, dust and stones fly.
func smash(z: Dictionary, mat: int, o: Dictionary) -> void:
	sound(mat, "hit", 0.6)
	fx.audio.play("e_earth_big", 0.55)
	fx.rig.add_trauma(0.24)
	trace(z, mat, 1.8, 0.8)
	var S := spots_of(z)
	if S.is_empty():
		return
	var from := Vector2(z["x"], float(z["y"]) + Hazards.FEET)
	var run: float = o.get("run", 0.12)
	var few := minf(1.0, 42.0 / S.size())
	var c := middle(z)
	fx.flash(ground_at(c.x, c.y) + Vector3(0, 1.0, 0), BossMatter.LAMP[mat], 9.0, 9.0, 0.3)
	matter.thud(ground_at(c.x, c.y), minf(float(z["r"]) / M * 1.6, 8.0), 1.0)
	for i in S.size():
		var s: Vector3 = S[i]
		var d := Vector2(s.x, s.y) - from
		var u := clampf(d.length() / maxf(1.0, float(z["r"])), 0.0, 1.0)
		if o.get("swipe", 0.0) != 0.0:                       # it runs across the fan, not outwards
			u = clampf(0.5 + float(o["swipe"]) * U.adiff(U.pdir(0, 0, d.x, d.y), z["angle"]) / maxf(1.0, float(z["span"])), 0.0, 1.0)
		var foot := ground_at(s.x, s.y)
		if chance(s.z * 53.0 + i) < few and dry(s.x, s.y):
			craft.slab(foot + Vector3(0, 0.015, 0), -d.angle(), between(0.5, 1.0), between(0.3, 0.8), between(0.10, 0.34), between(0.7, 1.4), u * run)
		if s.z > 0.72:
			later(u * run, func() -> void: matter.puff(foot + Vector3(0, 0.25, 0), between(1.1, 1.9), 0.9, matter.earth(0.42), Vector3(d.normalized().x, 0.8, d.normalized().y)))
		if s.z < 0.35:
			var v := Vector3(d.normalized().x, 0, d.normalized().y) * between(1.0, 4.5) + Vector3(between(-1, 1), between(1.8, 5.0), between(-1, 1))
			craft.streak(foot + Vector3(0, 0.2, 0), v, foot.y, between(0.05, 0.11), 0.07, between(0.5, 1.1), tone(mat, 1.0), 0.8, -10.0, 1.2, u * run, 0.9 if burns(mat) else 0.55)

# ---------------------------------------------------------------- what lasts

## A place that goes on burning, stays frozen, bubbles or is spun over.
func stand(z: Dictionary, mat: int, o: Dictionary, since: float, act: float) -> void:
	var id := int(z["id"])
	var up := clampf(since / 0.2, 0.0, 1.0) * clampf((act - since) / 0.5, 0.0, 1.0)
	if not ground_of(z, mat, (0.55 + 0.1 * sin(time * 6.0 + id)) * up, 1.0, 0.75 * up, fmod(id * 0.618, 1.0)):
		return
	var S := spots_of(z)
	if S.is_empty():
		return
	var c := middle(z)
	if z["shape"] in ["board", "cross"]:
		c = Vector2(sim.hero.x, sim.hero.y)
	match style(mat):
		"flame":
			_stands_burning(z, S, o, mat, up, c)
		"shard":
			_stands_frozen(z, S, o, mat, since, act, up, c)
		"ooze":                                             # a pool: bubbles rise and burst, vapour creeps over it
			if beat("bub%d" % id, 0.09):
				var s: Vector3 = S[craft._rng.randi() % S.size()]
				var f := ground_at(s.x, s.y)
				for k in 3:
					craft.streak(f + Vector3(0, 0.04, 0), way(between(0.0, TAU), between(0.7, 1.3)) * between(0.8, 2.2), f.y, between(0.05, 0.11), 0.05, between(0.3, 0.55), tone(mat, between(0.2, 0.9)), 0.2, -9.0, 0.5, 0.0, 0.5)
			if beat("vap%d" % id, 0.16):
				var s: Vector3 = S[craft._rng.randi() % S.size()]
				matter.puff(ground_at(s.x, s.y) + Vector3(0, 0.3, 0), between(1.4, 2.4), between(1.4, 2.2), BossMatter.HAZE[mat], Vector3(between(-0.4, 0.4), 0.35, between(-0.3, 0.3)))
			lamp(ground_at(c.x, c.y) + Vector3(0, 0.8, 0), BossMatter.LAMP[mat], 0.9 * up, 5.0)
		"web":
			if since < 0.08 and beat("spun%d" % id, 9.0):
				for i in craft.some(mini(S.size(), 60)):
					var s: Vector3 = S[craft._rng.randi() % S.size()]
					var t: Vector3 = S[craft._rng.randi() % S.size()]
					var f := ground_at(s.x, s.y)
					var g := ground_at(t.x, t.y)
					if f.distance_to(g) < 3.2:
						craft.strand(f + Vector3(0, 0.05 + 0.25 * s.z, 0), g + Vector3(0, 0.05 + 0.25 * t.z, 0), 0.035, 0.0, BossMatter.LAMP[mat], act - 0.05, 0.0, 0.2, 0.0, 0.5, 0.1)
		"light":
			if beat("lit%d" % id, 0.05):
				var s: Vector3 = S[craft._rng.randi() % S.size()]
				_beam_down(ground_at(s.x, s.y), s.z, 0.0, float(o.get("tall", 1.0)), mat)
			lamp(ground_at(c.x, c.y) + Vector3(0, 1.0, 0), BossMatter.LAMP[mat], 1.4 * up, 6.0)
		"bolt":
			if beat("arc%d" % id, 0.05):
				var s: Vector3 = S[craft._rng.randi() % S.size()]
				craft.earth_bolt(ground_at(s.x, s.y) + Vector3(0, 0.08, 0), between(0.0, TAU), between(0.7, 1.8), BossMatter.LAMP[mat], 0.0, 0.14)
			lamp(ground_at(c.x, c.y) + Vector3(0, 0.8, 0), BossMatter.LAMP[mat], (1.0 + 0.8 * sin(time * 47.0)) * up, 6.0)

func _stands_burning(z: Dictionary, S: Array, o: Dictionary, mat: int, up: float, c: Vector2) -> void:
	var id := int(z["id"])
	var tall: float = o.get("tall", 1.0)
	var least := maxf(0.25, 1.0 - float(o.get("tongues", 34.0)) / S.size())      # gaps: no bed of candles
	for i in S.size():
		var s: Vector3 = S[i]
		if s.z < least:
			continue
		var own := clampf(up * 1.9 - 0.9 * chance(i * 3.7 + id), 0.0, 1.0)      # each dies in its own time, never a row at once
		var high := (0.65 + 1.45 * (s.z - least) / (1.0 - least)) * tall * own * (0.84 + 0.16 * sin(time * 3.1 + s.z * 90.0))
		if high > 0.06:
			matter.blaze(ground_at(s.x, s.y) - Vector3(0, 0.06, 0), high * (0.85 + 0.7 * s.z), high, flame(mat), id * 3.0 + i, 0.92)
	lamp(ground_at(c.x, c.y) + Vector3(0, 0.9, 0), BossMatter.LAMP[mat], 1.6 * up * (0.9 + 0.1 * sin(time * 21.0 + id)), 5.5)
	if beat("ember%d" % id, 0.09):
		var s: Vector3 = S[craft._rng.randi() % S.size()]
		var f := ground_at(s.x, s.y)
		craft.streak(f + Vector3(0, 0.3, 0), Vector3(between(-0.5, 0.5), between(1.2, 2.8), between(-0.4, 0.4)), f.y, between(0.04, 0.08), 0.07, between(0.6, 1.2), tone(mat, 1.0), 0.6, -1.5, 1.0)
	if beat("reek%d" % id, 0.4):
		var s: Vector3 = S[craft._rng.randi() % S.size()]
		var haze: Color = BossMatter.HAZE[mat]
		matter.puff(ground_at(s.x, s.y) + Vector3(0, 1.0 * tall, 0), between(1.2, 1.8), 1.3, Color(haze.r * 0.87, haze.g * 0.87, haze.b * 0.87, 0.26), Vector3(0, 1.3, 0))

## What the blow left standing stays (its crystals live as long as the block); a cold breath lies over it.
func _stands_frozen(z: Dictionary, S: Array, o: Dictionary, mat: int, since: float, act: float, up: float, c: Vector2) -> void:
	var id := int(z["id"])
	if since < 0.06 and beat("grow%d" % id, 9.0) and not o.get("low", false):
		for s: Vector3 in S:
			_crystals(ground_at(s.x, s.y), s.z * 0.8, Vector2.ZERO, act - 0.1 + between(-0.2, 0.2), between(0.0, 0.12), 0.8, mat)
	if beat("cold%d" % id, 0.22):
		var s: Vector3 = S[craft._rng.randi() % S.size()]
		matter.puff(ground_at(s.x, s.y) + Vector3(0, 0.25, 0), between(1.3, 2.0), 1.4, BossMatter.HAZE[mat], Vector3(between(-0.4, 0.4), 0.2, between(-0.3, 0.3)))
	if o.get("embers", false):                         # burning frost: cold flames between the crystals
		for i in range(0, S.size(), 2):
			var s: Vector3 = S[i]
			if s.z > 0.25:
				var high := (0.4 + 1.0 * s.z) * up * (0.82 + 0.18 * sin(time * 4.0 + s.z * 70.0))
				matter.blaze(ground_at(s.x, s.y), high * 1.1, high, flame(mat), id * 5.0 + i, 0.85)
	if BossMatter.SHINE[mat] > 0.3:
		lamp(ground_at(c.x, c.y) + Vector3(0, 0.9, 0), BossMatter.LAMP[mat], 1.1 * up, 5.5)

## A ring whose gap turns, burning, freezing or half of each. Fire is a closed wall that runs round; ice shoots up and
## breaks again where the ring has just been, so it runs round as a wave of crystals. A ring that grows or closes in
## keeps its tongues on their own bearings, so none of them jumps as it runs.
func _turn(z: Dictionary, mat: int, o: Dictionary, since: float, act: float) -> void:
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	var R: float = z["r"]
	if not seen(x, y, R / M):
		return
	var inner: float = z["inner"]
	var up := clampf(since / 0.15, 0.0, 1.0) * clampf((act - since) / 0.25, 0.0, 1.0)
	var gap := Hazards.gap_angle(z)
	var free: float = z["gap_w"]
	var id := int(z["id"])
	var duo: bool = o.get("duo", false)
	var whirl: bool = o.get("whirl", false)
	var tall: float = o.get("tall", 1.0)
	var runs: bool = float(z["grow_from"]) >= 0.0
	var seed := fmod(id * 0.618, 1.0)
	var at := ground_at(x, y)
	var half := Vector2(R, R) / M
	if duo:
		_halves(z, func(p: Vector3, h: Vector2, own: Color) -> void: lay(p, h, 0.0, own, 0.6 * up, 1.0, 0.0, seed))
	else:
		lay(at, half, 0.0, Color(8.0 * mat + 1.0, inner / maxf(1.0, R), deg_to_rad(free * 0.5), deg_to_rad(fposmod(gap, 360.0))), 0.6 * up, 1.0, 0.0, seed)
	var mid := (inner + R) * 0.5
	var slots := maxi(6, int(TAU * mid / (0.50 * M)))
	if runs:
		slots = 12
		while TAU * mid / slots > 0.66 * M:
			slots *= 2
	var spin := signf(float(z["spin"]))
	for i in slots:
		var a := gap + free * 0.5 + (i + 0.5) * (360.0 - free) / slots        # they turn with the gap
		if runs:
			a = (i + 0.5) * 360.0 / slots
			if free > 0.0 and absf(U.adiff(a, gap)) < free * 0.5:
				continue
		var u := (i + 0.5) / slots
		var h := chance((a if runs else i) * 3.3 + id)
		var m := mat if not duo else (BossMatter.FIRE if u > 0.5 else BossMatter.ICE)            # shader and picture: ice before the gap, fire after it
		var ends := smoothstep(0.0, 0.05, minf(u, 1.0 - u)) if not runs else 1.0
		if burns(m):
			var rad := lerpf(inner, R, 0.30 + 0.40 * float(i % 2) + 0.2 * (h - 0.5))
			var px := x + U.ldx(rad, a)
			var py := y + U.ldy(rad, a)
			if not seen(px, py):
				continue
			var high := (1.55 + 1.35 * h) * tall * (0.5 + 0.5 * ends) * up * (0.85 + 0.15 * sin(time * 4.0 + i))
			var foot := ground_at(px, py)
			matter.blaze(foot - Vector3(0, 0.08, 0), maxf(0.7, high * 0.95), high, flame(m), id * 7.0 + (a if runs else float(i)), 0.95, 0.4)
			if whirl and i % 3 == 0:                     # it is a whirl: tongues are drawn along the ring
				craft.jet(foot + Vector3(0, 0.35 + 0.8 * h, 0), way(deg_to_rad(a - 90.0 * spin), 0.12) * between(1.5, 1.9) * up, 0.85, flame(m), id + i * 3.0, 0.9, 1.8)
		else:
			# its place on the ground, not on the ring: a crystal does not slide
			var slot := int(floorf(fposmod(a, 360.0) / 360.0 * slots))
			if beat("t%d_%d" % [id, slot], 0.42 if not runs else 0.16):
				var b := (slot + 0.5) * 360.0 / slots
				for k in 2 if not runs else 1:
					var rad := lerpf(inner, R, between(0.15, 0.85))
					var px := x + U.ldx(rad, b + between(-3.0, 3.0) * (1.0 if not runs else 0.3))
					var py := y + U.ldy(rad, b + between(-3.0, 3.0) * (1.0 if not runs else 0.3))
					if seen(px, py):
						var out := Vector2(U.ldx(1.0, b - 90.0 * spin), U.ldy(1.0, b - 90.0 * spin)) * (0.7 if whirl else 0.25)
						if breaks_out(m):
							splinter(ground_at(px, py), between(0.55, 1.45) if k == 0 else between(0.3, 0.7), out, between(0.45, 0.62), between(0.0, 0.05), m)
						else:
							tuft(m, ground_at(px, py), h, out, 0.5, between(0.0, 0.05), between(0.4, 0.6), tall, 0.7)
	if beat("ring%d" % id, 0.06):
		var a := deg_to_rad(gap + free * 0.5 + between(0.02, 0.98) * (360.0 - free))
		var p := ground_at(x + cos(a) * mid, y - sin(a) * mid) + Vector3(0, between(0.2, 0.9), 0)
		var v := way(a - spin * PI * 0.5) * between(1.5, 4.0) + Vector3(0, between(0.8, 2.8), 0)
		if burns(mat):
			craft.streak(p, v, p.y - 0.5, between(0.05, 0.10), 0.09, between(0.6, 1.1), tone(mat, 1.0), 0.7, -3.0, 1.2)
		else:
			craft.streak(p, v, p.y - 0.5, between(0.03, 0.07), 0.09, between(0.5, 0.9), tone(mat, 1.0), 1.0, -5.0, 1.2)
			matter.puff(p, between(1.0, 1.6), 0.8, BossMatter.HAZE[mat], v * 0.4)
	lamp(at + Vector3(0, 1.2, 0), BossMatter.LAMP[mat] if not duo else Color(0.9, 0.7, 0.95), 2.0 * up, 8.0)

## A wave that runs through the ground: its plates rise at the front and fall behind it, dust goes up, in the cracks it
## leaves the element glows on.
func _quake(z: Dictionary, mat: int, o: Dictionary, since: float, act: float) -> void:
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	var R: float = z["r"]
	var id := int(z["id"])
	var up := clampf(since / 0.1, 0.0, 1.0) * clampf((act - since) / 0.3, 0.0, 1.0)
	var wake := minf(R, 2.6 * M)                          # how far the glow reaches behind the front
	if seen(x, y, R / M):
		lay(ground_at(x, y), Vector2(R, R) / M, 0.0, Color(8.0 * mat + 1.0, maxf(0.0, R - wake) / maxf(1.0, R), deg_to_rad(float(z["gap_w"]) * 0.5), deg_to_rad(fposmod(Hazards.gap_angle(z), 360.0))), 0.75 * up, 1.0, 0.5 * up, fmod(id * 0.618, 1.0))
	var last: float = _fronts.get(id, 0.0)
	if R - last < 0.62 * M:
		return
	_fronts[id] = R
	var n := maxi(6, int(TAU * R / (0.95 * M)))
	var turn := craft._rng.randf() * TAU
	for i in n:
		var a := turn + (i + between(-0.35, 0.35)) * TAU / n
		if float(z["gap_w"]) > 0.0 and absf(U.adiff(rad_to_deg(a), Hazards.gap_angle(z))) < float(z["gap_w"]) * 0.5:
			continue
		var rad := R - between(0.0, 0.5) * M
		var px := x + cos(a) * rad
		var py := y - sin(a) * rad
		if not seen(px, py):
			continue
		var foot := ground_at(px, py)
		if dry(px, py):
			if craft._rng.randf() < 0.72:
				craft.slab(foot + Vector3(0, 0.02, 0), a, between(0.65, 1.25), between(0.45, 0.95), between(0.22, 0.60), between(0.55, 0.95), between(0.0, 0.05))
		elif i % 2 == 0:
			splash(foot, 0.5)
		if i % 3 == 0:
			matter.puff(foot + Vector3(0, 0.3, 0), between(1.3, 2.1), between(0.7, 1.1), matter.earth(0.46), way(a) * 1.5 + Vector3(0, 0.9, 0))
		if i % 3 == 1:
			craft.streak(foot + Vector3(0, 0.3, 0), way(a, between(0.5, 1.1)) * between(2.0, 5.0), foot.y, between(0.05, 0.12), 0.07, between(0.5, 1.0), tone(mat, 1.0), 0.8, -11.0, 1.2, 0.0, 0.9 if burns(mat) else 0.5)
		if burns(mat) and i % 4 == 0 and not o.get("cold", false):
			var high := between(0.7, 1.5)
			matter.blaze_up(foot, high * 1.2, high, between(0.4, 0.7), flame(mat), true)
	fx.rig.add_trauma(0.05)
	if since > act * 0.75 and beat("quakeend%d" % id, 9.0):
		keep(ground_at(x, y), Vector2(R, R) / M, 0.0, Color(8.0 * mat, 0, 0, 0), 2.0, 0.7, float(id))

## A whirl that roams the field: the element climbs round its axis, stones and embers fly out of it.
func _twister(z: Dictionary, mat: int, o: Dictionary, since: float, act: float) -> void:
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	if not seen(x, y, 1.5):
		return
	var id := int(z["id"])
	var up := clampf(since / 0.5, 0.0, 1.0) * clampf((act - since) / 0.6, 0.0, 1.0)
	var foot := ground_at(x, y)
	var wide: float = float(z["r"]) / M
	var tall: float = 4.4 * float(o.get("tall", 1.0)) * up
	lay(foot, Vector2.ONE * wide * 1.25, 0.0, Color(8.0 * mat, 0, 0, 0), 0.85 * up, 1.0, 0.4 * up, fmod(id * 0.618, 1.0))
	var col := flame(mat)
	for i in 14:
		var u := (i + 0.5) / 14.0
		var a := time * (10.0 - 3.0 * u) + i * 2.39996 + id
		var rad := wide * (0.42 + 0.95 * u * u) * (0.9 + 0.1 * sin(time * 7.0 + i))
		var sway := Vector3(sin(time * 1.7 + id + u * 2.0), 0, cos(time * 1.3 + id)) * 0.35 * u
		var p := foot + way(a) * rad + Vector3(0, u * tall, 0) + sway
		craft.jet(p, (way(a + PI * 0.5) * 1.35 + Vector3(0, 0.55, 0) - way(a) * 0.3) * (0.8 + 0.7 * u), (0.85 + 0.55 * u) * up, col, id * 3.0 + i, 0.95 * up, 1.6)
	for i in 3:
		var a := i * TAU / 3.0 + time * 5.0
		matter.blaze(foot + way(a) * wide * 0.5 - Vector3(0, 0.08, 0), 1.0, 1.5 * up, col, id * 5.0 + i, 0.95)
	shine(foot + Vector3(0, 0.5, 0), 1.6 * up, BossMatter.halo(mat))
	lamp(foot + Vector3(0, 1.6, 0), BossMatter.LAMP[mat], 2.6 * up, 7.5)
	if beat("tw%d" % id, 0.05):
		var a := between(0.0, TAU)
		craft.streak(foot + way(a) * wide * 0.6 + Vector3(0, between(0.2, 2.6), 0), way(a + PI * 0.4) * between(2.5, 5.0) + Vector3(0, between(0.5, 3.0), 0), foot.y, between(0.05, 0.12), 0.09, between(0.6, 1.2), tone(mat, 1.0), 0.8, -6.0, 1.2)
	if beat("twsmoke%d" % id, 0.11):
		matter.puff(foot + Vector3(between(-0.4, 0.4), tall * 0.9, 0), between(1.6, 2.4), 1.2, BossMatter.HAZE[mat], Vector3(between(-0.6, 0.6), 1.2, 0))
	if beat("twtrace%d" % id, 0.45):
		keep(foot, Vector2.ONE * wide * 1.1, 0.0, Color(8.0 * mat, 0, 0, 0), 1.4, 0.55, time * 7.0 + id)

## A pillar of the element breaks out of the ground where it burst.
func _column(z: Dictionary, mat: int, o: Dictionary, since: float, act: float) -> void:
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	if not seen(x, y, 1.0):
		return
	var id := int(z["id"])
	var up := clampf(since / 0.07, 0.0, 1.0) * clampf((act - since) / (act * 0.6), 0.0, 1.0)
	var foot := ground_at(x, y)
	var wide: float = float(z["r"]) / M
	var tall: float = float(o.get("tall", 1.0)) * (2.6 + 1.3 * wide) * up
	for i in 9:
		var a := i * 2.39996 + id
		var off := way(a) * wide * 0.42 * sqrt(i / 9.0)
		var lean := way(a) * 0.25 + Vector3(sin(time * 13.0 + i * 2.0) * 0.12, 1.0, 0)
		craft.jet(foot + off, lean * tall * (1.0 - 0.45 * sqrt(i / 9.0)), wide * between(0.85, 1.05), flame(mat), id * 3.0 + i, up, 2.0)
	shine(foot + Vector3(0, 0.6, 0), 1.5 * wide * up, BossMatter.halo(mat))
	lamp(foot + Vector3(0, 1.5, 0), BossMatter.LAMP[mat], 3.0 * up, 8.0)
	if beat("lava%d" % id, 0.03):
		craft.streak(foot + Vector3(0, tall * 0.5, 0), way(between(0.0, TAU), between(0.7, 1.3)) * between(2.5, 6.0), foot.y, between(0.10, 0.22), 0.08, between(0.7, 1.3), tone(mat, 1.0), 1.0, -13.0, 0.8)

# ---------------------------------------------------------------- rays and breaths

## A stream of its element from the boss far over the field: it comes down from `source` and runs along the ground.
func _ray(z: Dictionary, mat: int, o: Dictionary, since: float, act: float) -> void:
	var b := boss_of(z)
	var p := place(z, mat)
	if b.is_empty() or p.is_empty():
		return
	var up := clampf(since / 0.12, 0.0, 1.0) * clampf((act - since) / 0.25, 0.0, 1.0)
	var id := int(z["id"])
	lay(p[0], p[1], p[2], p[3], 0.95 * up, 1.0, 0.0, fmod(id * 0.618, 1.0))
	var a := deg_to_rad(float(z["angle"]))
	var pic := _picture_of(z)
	var hand: Vector3 = pic.source(z, b) if pic != null else Vector3.INF
	var dir := way(a)
	var land: float = o.get("land", 130.0) if hand != Vector3.INF else 0.0      # it comes down from its hand and runs along the ground from here on
	var foot := ground_at(float(z["x"]) + cos(a) * land, float(z["y"]) + Hazards.FEET - sin(a) * land) + Vector3(0, 0.35, 0)
	var col := flame(mat)
	var wide: float = float(z["width"]) / M
	if hand == Vector3.INF:
		hand = foot
	else:
		if style(mat) != "light":
			for i in 3:
				var f := i / 3.0
				craft.jet(hand.lerp(foot, f), (foot - hand) * 0.62, (0.85 + 0.1 * sin(time * 17.0 + i)) * up * float(o.get("thick", 1.0)), col, id + i * 4.0, up, 2.4)
		shine(hand, 1.4 * up, BossMatter.core(mat))
	var c := cut(z)
	var u := maxf(land, c.x)
	var i := 0
	while u < c.y and style(mat) != "light":
		var g := ground_at(float(z["x"]) + cos(a) * u, float(z["y"]) + Hazards.FEET - sin(a) * u)
		if seen(g.x * M + U.WORLD_HALF, g.z * M + U.WORLD_HALF):
			var sway := sin(time * 10.0 + i * 1.9) * 0.08
			craft.jet(g + Vector3(0, 0.40 + sway, 0), dir * 2.3, (wide * 1.9 + 0.2 * sin(time * 15.0 + i)) * up, col, id + i * 7.0, up, 2.6)
			if burns(mat) and i % 2 == 0:
				var h := chance(i * 5.1 + id)
				matter.blaze(g - Vector3(0, 0.05, 0), 1.5, (1.1 + 1.1 * h) * up, col, id * 3.0 + i, 0.9)
		u += 1.05 * M
		i += 1
	var end := ground_at(float(z["x"]) + cos(a) * c.y, float(z["y"]) + Hazards.FEET - sin(a) * c.y) + Vector3(0, 0.4, 0)
	for k in 2:
		if not beat("ray%d_%d" % [id, k], 0.03):
			continue
		var at := between(maxf(land, c.x), c.y)
		var g := ground_at(float(z["x"]) + cos(a) * at, float(z["y"]) + Hazards.FEET - sin(a) * at)
		if burns(mat):
			craft.streak(g + Vector3(0, 0.4, 0), dir * between(3.0, 8.0) + Vector3(between(-1, 1), between(1.0, 3.5), between(-1, 1)), g.y, between(0.05, 0.12), 0.08, between(0.5, 1.0), tone(mat, 1.0), 0.9, -7.0, 1.0)
			continue
		var out := 1.0 if craft._rng.randf() < 0.5 else -1.0
		if breaks_out(mat):
			splinter(g + Vector3(sin(a), 0, cos(a)) * out * wide * 0.4, between(0.45, 1.15), Vector2(sin(a), cos(a)) * out * 0.7, between(0.5, 0.95), 0.0, mat)
		craft.streak(g + Vector3(0, 0.4, 0), dir * between(4.0, 9.0) + Vector3(0, between(0.5, 2.5), 0), g.y, 0.05, 0.08, 0.5, tone(mat, 1.0), 1.0, -7.0, 1.0)
	if mat == BossMatter.ICE and beat("rayline%d" % id, 0.05):
		craft.strand(hand, foot, 0.22, 0.12, Color(0.65, 0.88, 1.0), 0.08, 0.0, 1.0)
		craft.strand(foot, end, 0.26, 0.35, Color(0.65, 0.88, 1.0), 0.08, 0.0, 0.8)
	if style(mat) == "light" and beat("rayline%d" % id, 0.04):              # a blade of light: a white core, a pale veil round it
		var near := ground_at(float(z["x"]) + cos(a) * maxf(land, c.x), float(z["y"]) + Hazards.FEET - sin(a) * maxf(land, c.x)) + Vector3(0, 0.4, 0)
		var lc: Color = BossMatter.LAMP[mat]
		if land > 0.0:
			craft.strand(hand, foot, wide * 0.55, 0.0, lc, 0.07, 0.0, 1.0)
			craft.strand(hand, foot, wide * 1.3, 0.02, lc, 0.07, 0.0, 0.1, 0.0, 0.4)
		craft.strand(near, end, wide * 0.62, 0.0, lc, 0.07, 0.0, 1.0)
		craft.strand(near, end, wide * 1.5, 0.02, lc, 0.07, 0.0, 0.1, 0.0, 0.4)
	if burns(mat) and beat("raysmoke%d" % id, 0.09):
		var at := between(maxf(land, c.x), c.y)
		matter.puff(ground_at(float(z["x"]) + cos(a) * at, float(z["y"]) + Hazards.FEET - sin(a) * at) + Vector3(0, 0.9, 0), between(1.3, 2.0), 1.1, Color(0.06, 0.045, 0.04, 0.28), dir * 1.5 + Vector3(0, 1.4, 0))
	lamp(foot + dir * 3.0 + Vector3(0, 0.8, 0), BossMatter.LAMP[mat], 2.6 * up, 9.0)

## A breath out of its jaws over a whole fan: streams that spread as they come down, one closed fire under them, smoke
## that rolls on ahead.
func _breath(z: Dictionary, mat: int, o: Dictionary, since: float, act: float) -> void:
	var b := boss_of(z)
	if b.is_empty() or not seen(z["x"], z["y"], float(z["r"]) / M):
		return
	var id := int(z["id"])
	var up := clampf(since / 0.10, 0.0, 1.0) * clampf((act - since) / 0.25, 0.0, 1.0)
	var pic := _picture_of(z)
	var from: Vector3 = pic.source(z, b) if pic != null else Vector3.INF
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	if from == Vector3.INF:
		from = ground_at(x, y) + Vector3(0, 1.0, 0)
	if act > 0.45:
		stand(z, mat, o.merged({"low": true, "tongues": 46.0}), since, act)
	var span: float = z["span"]
	var n := clampi(int(span / 11.0), 4, 13)
	var col := flame(mat)
	var reach := minf(float(z["r"]), 560.0)
	for i in n:
		var a := deg_to_rad(float(z["angle"]) + ((i + 0.5) / n - 0.5) * span * 0.92 + 3.0 * sin(time * 9.0 + i * 2.0))
		var near := ground_at(x + cos(a) * reach * 0.42, y - sin(a) * reach * 0.42) + Vector3(0, 0.45, 0)
		var far := ground_at(x + cos(a) * reach * 0.8, y - sin(a) * reach * 0.8) + Vector3(0, 0.5, 0)
		craft.jet(from, (near - from) * 1.15, (0.9 + 0.2 * sin(time * 15.0 + i)) * up, col, id + i * 5.0, up, 2.2)
		craft.jet(near, (far - near) * 1.25, 1.55 * up, col, id + i * 7.0 + 2.0, 0.92 * up, 2.0)
	shine(from, 1.5 * up, BossMatter.core(mat))
	shine(from, 3.6 * up, BossMatter.halo(mat))
	if beat("breath%d" % id, 0.05):
		var a := deg_to_rad(float(z["angle"]) + between(-0.45, 0.45) * span)
		var far := reach * between(0.5, 1.0)
		var g := ground_at(x + cos(a) * far, y - sin(a) * far)
		matter.blast(g + Vector3(0, 0.7, 0), between(1.5, 2.6), between(0.6, 0.95), col, BossMatter.HAZE[mat], 1.0, way(a) * 2.2 + Vector3(0, 1.0, 0), 0.92)
		craft.streak(g + Vector3(0, 0.5, 0), way(a, 0.35) * between(4.0, 9.0), g.y, between(0.06, 0.13), 0.08, between(0.6, 1.1), tone(mat, 1.0), 0.9, -7.0, 1.1)
	var c := middle(z)
	lamp(ground_at(c.x, c.y) + Vector3(0, 1.4, 0), BossMatter.LAMP[mat], 3.4 * up, 10.0)

# ---------------------------------------------------------------- the boss itself

func _boss(b: Dictionary) -> void:
	if b.has("free"):
		picture("realm").frame(b)
	var pic := picture((b["def"] as BossDef).id)
	if pic == null:
		return
	_walls_of(b)
	if b["dying"]:
		return
	_shots()
	_shown(b)
	pic.frame(b)
	if b["cage"] != null:
		_cage(b)
	if b["state"] == "enrage":
		var q := clampf(float(b["cast_t"]) / maxf(0.1, float(b["cast_len"])), 0.0, 1.0)
		if q < 0.9:
			_doomed = INF
		var ebb := clampf(1.0 - (time - _doomed) / 0.7, 0.0, 1.0)     # it has fallen: what closed in sinks back
		if ebb > 0.0:
			pic.final(b, q, ebb)

## Places it only shows (a task to remember): each glows up and dies again, no blow.
func _shown(b: Dictionary) -> void:
	for s in b["shown"]:
		var t: float = float(b["clock"]) - float(s["at"])
		var len: float = s["time"]
		if t < 0.0 or t > len:
			continue
		var mat := BossMatter.of(s["mat"])
		var k := sin(PI * clampf(t / len, 0.0, 1.0))
		var pic := picture((b["def"] as BossDef).id)
		if pic != null and pic.shown(s, mat, k, t / len):
			continue
		ground_of(s, mat, 0.85 * k, minf(1.0, 0.35 + 2.2 * t / len), 0.0, fmod(float(s["id"]) * 0.618, 1.0))
		if t < len * 0.7 and beat("shown%d" % (int(s["id"]) % 9), 0.03):
			var a := between(0.0, TAU)
			var r := lerpf(float(s["inner"]), minf(float(s["r"]), float(s["inner"]) + 8.0 * M), sqrt(craft._rng.randf()))
			if s["shape"] in ["circle", "ring"]:
				lick(ground_at(float(s["x"]) + cos(a) * r, float(s["y"]) + Hazards.FEET - sin(a) * r), mat, 0.25)

## Their shots: a small comet, a splinter that flies point first, a drop, a spark of night.
func _shots() -> void:
	if _shot_time == time:
		return
	_shot_time = time
	var S := sim.shots
	var balls: MultiMesh = fx.world.shots.multimesh
	for i in S.n:
		if not SHOTS.has(S.fam[i]):
			continue
		var gx := S.x[i]
		var gy := S.ground_y(i)
		if not seen(gx, gy):
			continue
		var how: Array = SHOTS[S.fam[i]]
		if S.fam[i] == Shots.FAM_DARK:
			var from := sim.bosses.by_hid(S.own[i])
			var made = from["def"].get("matter") if not from.is_empty() else null
			if made != null:
				how = MINI_SHOTS.get(BossMatter.of(made), how)
		var mat: int = how[0]
		var big: float = how[2]
		var low := U.fig3(gx, gy, 0.0).y + sim.map.floor_h(gx, gy) / M      # its ground: what it sheds falls no deeper
		var p := U.fig3(gx, gy, S.height(i)) + Vector3(0, sim.map.floor_h(gx, gy) / M, 0)
		var v := Vector3(S.vx[i], 0.0, S.vy[i]).normalized()
		if i < balls.visible_instance_count:                # the round light of every shot (WorldView) is only its core here
			balls.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * float(how[3])), p))
			if MINI_SHOTS.has(mat):
				balls.set_instance_color(i, Color(BossMatter.LAMP[mat] * 1.1, 1.0))
		match String(how[1]):
			"comet":
				for k in 2:
					craft.jet(p + v * 0.18, (-v + Vector3(0, 0.12 * sin(time * 12.0 + k * 3.0 + i), 0)) * (1.7 - 0.4 * k) * big, (1.0 - 0.2 * k) * big, flame(mat), i * 3.0 + k, 1.0, 1.6)
				shine(p, 0.62 * big, BossMatter.core(mat) * 0.9)
				if beat("sf%d" % i, 0.06):
					craft.streak(p, -v * between(0.5, 2.0) + Vector3(0, between(0.0, 1.2), 0), low, 0.05, 0.08, 0.6, tone(mat, 1.0), 0.6, -4.0, 1.2)
			"spark":                                        # a ball of lightning: small arcs leap round it and to the ground
				shine(p, 0.75 * big, BossMatter.halo(mat))
				if beat("sb%d" % i, 0.045):
					var a := between(0.0, TAU)
					for k in 2:
						var o := Vector3(cos(a + k * 2.6), between(-0.7, 0.9), sin(a + k * 2.6)) * 0.42 * big
						craft.strand(p - o, p + o, 0.13, 0.22, BossMatter.LAMP[mat], 0.09, 0.0, 0.9)
					craft.strand(p, Vector3(p.x + between(-0.5, 0.5), low, p.z + between(-0.4, 0.4)) - v * 0.5, 0.08, 0.2, BossMatter.LAMP[mat], 0.09, 0.0, 0.8)
					craft.streak(p, -v * between(0.3, 1.6) + Vector3(0, between(0.0, 1.0), 0), low, 0.035, 0.08, 0.4, tone(mat, 1.0), 0.9, -4.0, 1.2)
			"thorn":                                        # a thorn as long as an arm, embers of its sap behind it
				fly(p - v * 0.7, v * 1.5 * big, 0.24 * big, Color(0.42, 0.13, 0.07), 0.4, 0.55)
				fly(p - v * 0.75 + Vector3(0, 0.10, 0.06), v * 0.8 * big, 0.15 * big, Color(0.80, 0.42, 0.14), 0.7, 0.9)
				shine(p, 0.5 * big, BossMatter.LAMP[mat] * 0.5)
				if beat("sh%d" % i, 0.05):
					craft.streak(p, -v * between(0.2, 1.2), low, 0.04, 0.10, 0.45, BossMatter.LAMP[mat], 0.9, -4.0, 1.2)
			"tail":                                         # its painted piece flies in BossView; only its light follows here
				craft.jet(p - v * 0.1, -v * 1.3 * big, 0.6 * big, flame(mat), i * 3.0, 0.8, 1.6)
				if beat("sf%d" % i, 0.07):
					craft.streak(p, -v * between(0.3, 1.2), low, 0.04, 0.10, 0.5, tone(mat, 1.0), 0.8, -3.0, 1.2)
			"gust":                                         # wind: only what it carries can be seen
				if beat("sg%d" % i, 0.045):
					matter.puff(p + Vector3(between(-0.2, 0.2), between(-0.3, 0.2), 0), between(0.9, 1.5) * big, 0.55, matter.earth(0.42), v * 1.5)
					craft.streak(p + Vector3(0, between(-0.3, 0.3), 0), v * between(5.0, 8.0), low, 0.05, 0.12, 0.35, Color(0.85, 0.80, 0.70), 0.5, 0.0, 0.5, 0.0, 0.5)
			_:
				fly(p - v * 0.75, v * 1.35 * big, 0.27 * big, tone(mat, 1.0), 0.4, BossMatter.SHINE[mat])
				fly(p - v * 0.85 + Vector3(0, 0.12, 0.08), v * 0.8 * big, 0.17 * big, tone(mat), 0.7, BossMatter.SHINE[mat])
				shine(p, 0.42 * big, BossMatter.core(mat) * 0.55)
				if beat("si%d" % i, 0.05):
					craft.streak(p, -v * between(0.2, 1.0), low, 0.035, 0.12, 0.4, tone(mat, 1.0), 0.9, -3.0, 1.2)

## The walls of a boss (BossWalls): each piece shoots up when the logic lets it stand and stays as long as it does.
func _walls_of(b: Dictionary) -> void:
	var there := {}
	for w in b["walls"]:
		var key := "%d:%d" % [int(b["hid"]), int(w["id"])]
		var mat := BossMatter.of(w["mat"])
		there[key] = true
		if not _walls.has(key):
			_walls[key] = {}
		var made: Dictionary = _walls[key]
		var P: PackedVector2Array = w["p"]
		if style(mat) == "bolt":
			_wall_of_sparks(b, w, mat)
		if made.size() >= P.size():
			continue
		var early := float(b["clock"]) < float(w["start"])
		for i in P.size():
			if made.has(i):
				continue
			var x := P[i].x
			var y := P[i].y + Hazards.FEET
			if early:                                       # a thin line of its element shows where it will stand
				if float(w["start"]) - float(b["clock"]) < 0.55 and i % 4 == 0 and i + 4 < P.size() and seen(x, y):
					var d := P[i + 4] - P[i]
					var q := 1.0 - (float(w["start"]) - float(b["clock"])) / 0.55
					lay(ground_at(x + d.x * 0.5, y + d.y * 0.5), Vector2(d.length() * 0.62, 11.0) / M, deg_to_rad(U.pdir(0, 0, d.x, d.y)), Color(8.0 * mat + 3.0, 1.0, 0, 0), 0.25 + 0.6 * q, minf(1.0, 0.3 + q), 0.0, 0.1)
				continue
			if not BossWalls.stands(b, w, i):
				continue
			var life := float(w["until"]) - float(b["clock"])
			match style(mat):
				"bolt":
					made[i] = []
				"web":
					made[i] = _web_post(P, i, life, mat)
				_:
					made[i] = _crystal(x, y, _wall_dir(P, i), life, i, mat)
	for key: String in _walls.keys():                       # one the fight took away early (she fell, they died) must not stay to be seen
		if not there.has(key) and key.begins_with("%d:" % int(b["hid"])):
			_fall_apart(_walls[key], 0.35)
			_walls.erase(key)

## Ends the pieces of a wall within these seconds. A piece: its place in the store, below 0 one of the threads.
func end_pieces(P: Array, within: float, crumble: bool = true) -> void:
	for at: int in P:
		var mm := craft.shards.mm if at >= 0 else craft.strands.mm
		var i := at if at >= 0 else -at - 1
		var c := mm.get_instance_custom_data(i)
		if c.r + c.g > time + within:
			mm.set_instance_custom_data(i, Color(c.r, time - c.r + within, c.b, within if at >= 0 and crumble else c.a))

## The crystals of a wall break within these seconds.
func _fall_apart(made: Dictionary, within: float) -> void:
	for i in made:
		end_pieces(made[i], within)

static func _wall_dir(P: PackedVector2Array, i: int) -> Vector2:
	var d := P[mini(i + 1, P.size() - 1)] - P[maxi(i - 1, 0)]
	return d.normalized() if d.length() > 0.1 else Vector2.RIGHT

## One crystal of a wall: a great column with smaller ones leaning out of its foot to both sides.
func _crystal(x: float, y: float, along: Vector2, life: float, i: int, mat: int = BossMatter.ICE) -> Array:
	var out := []
	if not seen(x, y, 1.0):
		return out
	var across := Vector2(-along.y, along.x)
	var off := across * between(-9.0, 9.0) + along * between(-6.0, 6.0)      # no two stand in line
	var foot := ground_at(x + off.x, y + off.y)
	var roll := craft._rng.randf()
	var swell := 0.5 + 0.5 * sin(i * 0.83 + x * 0.011 + y * 0.017)           # the wall rises and sinks along its way
	var tall := lerpf(0.95, 2.05, swell) * between(0.72, 1.28)
	if roll < 0.22:                                     # here a low tuft, no column
		tall *= 0.45
	elif roll > 0.86:                                   # a great one, thick, leaning on its neighbours
		tall *= 1.4
	var slim := 0.55 if mat == BossMatter.THORN else 1.0
	var bend := 1.9 if mat == BossMatter.THORN else 1.0                       # thorns lean over each other, they are a hedge
	var lean := (along * between(-0.6, 0.6) + across * between(-0.34, 0.34)) * bend
	out.append(shard(foot, Vector3(lean.x, 1.0, lean.y).normalized() * tall, tall * between(0.18, 0.40) * slim, life, 0.0, 0.35, between(0.25, 1.0), mat))
	for s in 1 + craft._rng.randi() % 3:
		var a := between(0.0, TAU)
		var side := Vector2(cos(a), sin(a)) * between(0.3, 1.15) * bend
		var long := maxf(0.35, tall * between(0.22, 0.72))
		out.append(shard(foot + Vector3(side.x, 0, side.y) * between(0.08, 0.28), Vector3(side.x, 1.0, side.y).normalized() * long, long * between(0.20, 0.46) * slim, life * between(0.88, 1.0), between(0.0, 0.05), 0.35, between(0.1, 0.85), mat))
	spray(foot + Vector3(0, 0.4, 0), foot.y, 3, 4.5, mat)
	if i % 3 == 0:
		matter.puff(foot + Vector3(0, 0.4, 0), between(1.2, 1.9), 1.0, BossMatter.HAZE[mat], Vector3(across.x, 0.5, across.y) * between(-1.2, 1.2))
	if i % 5 == 0:
		fx.flash(foot + Vector3(0, 0.8, 0), BossMatter.LAMP[mat], 6.0 * maxf(0.3, BossMatter.SHINE[mat]), 4.5, 0.3)
	if fx.crowd("bc_wall") == 0:
		sound(mat, "big", 0.5)
	return out

## One stretch of a wall of threads: every few steps a hook of hardened silk, between them threads at several heights.
func _web_post(P: PackedVector2Array, i: int, life: float, mat: int) -> Array:
	var out := []
	var x := P[i].x
	var y := P[i].y + Hazards.FEET
	if not seen(x, y, 1.0) or i % 3 != 0:
		return out
	var foot := ground_at(x, y)
	var tall := between(1.5, 2.3)
	var along := _wall_dir(P, i)
	var lean := Vector3(-along.y, 0, along.x) * between(-0.25, 0.25)
	out.append(shard(foot, (Vector3(0, 1, 0) + lean).normalized() * tall, between(0.14, 0.22), life, 0.0, 0.35, 0.6, mat))
	var j := mini(i + 3, P.size() - 1)
	if j > i:
		var g := ground_at(P[j].x, P[j].y + Hazards.FEET)
		for k in 6:
			var h := 0.12 + k * 0.30 + between(-0.08, 0.08)
			out.append(-craft.strands.next - 1)
			craft.strand(foot + lean * h + Vector3(0, h, 0), g + Vector3(0, 0.12 + k * 0.30 + between(-0.22, 0.22), 0), 0.045, between(0.0, 0.03), BossMatter.LAMP[mat], life, 0.02 * k, 0.25, 0.0, 0.85, 0.12)
	spray(foot + Vector3(0, 0.6, 0), foot.y, 2, 2.5, mat)
	if fx.crowd("bc_wall") == 0:
		sound(mat, "cast", 0.5)
	return out

## A wall of lightning: it leaps from post to post again and again.
func _wall_of_sparks(b: Dictionary, w: Dictionary, mat: int) -> void:
	var P: PackedVector2Array = w["p"]
	var col: Color = BossMatter.LAMP[mat]
	for i in range(0, P.size() - 1, 4):
		var j := mini(i + 4, P.size() - 1)
		if not BossWalls.stands(b, w, i) or not seen(P[i].x, P[i].y, 1.0):
			continue
		var p := ground_at(P[i].x, P[i].y + Hazards.FEET)
		var q := ground_at(P[j].x, P[j].y + Hazards.FEET)
		var d := P[j] - P[i]
		lay((p + q) * 0.5, Vector2(d.length() * 0.6, 12.0) / M, deg_to_rad(U.pdir(0, 0, d.x, d.y)), Color(8.0 * mat + 3.0, 1.0, 0, 0), 0.8, 1.0, 0.4, 0.2)
		if beat("sp%d_%d" % [int(w["id"]), i], between(0.05, 0.10)):
			for k in 3:
				var h := between(0.1, 1.7)
				craft.strand(p + Vector3(0, h, 0), q + Vector3(0, between(0.1, 1.7), 0), between(0.10, 0.22), 0.34, col, between(0.08, 0.16), 0.0, 0.9)
			if craft._rng.randf() < 0.3:
				spray(p + Vector3(0, between(0.2, 1.4), 0), p.y, 3, 3.0, mat)
		shine(p + Vector3(0, 0.9, 0), 0.9 + 0.3 * sin(time * 37.0 + i), BossMatter.halo(mat))

## A wall is broken: its pieces burst into hundreds of splinters that lie there until the fight is over.
func shatter(e: Dictionary) -> void:
	var P: PackedVector2Array = e["points"]
	var mat := BossMatter.of(e.get("mat", "ice"))
	var b: Dictionary = sim.bosses.by_hid(int(e["hid"]))
	if not b.is_empty():
		for w in b["walls"]:
			var made: Dictionary = _walls.get("%d:%d" % [int(b["hid"]), int(w["id"])], {})
			for i in made:
				if w["gone"][i] == 1:
					end_pieces(made[i], 0.07)
					made[i] = []
	sound(mat, "hit", 0.9)
	fx.rig.add_trauma(minf(0.3, 0.06 * P.size()))
	var many := craft.some(clampi(110 / maxi(1, P.size()), 8, 26))
	var three := [tone(mat) * 0.55, tone(mat), tone(mat, 1.0)]
	if mat == BossMatter.ICE:
		three[0] = Color(0.16, 0.36, 0.56)
	for q in P:
		var y := q.y + Hazards.FEET
		if not seen(q.x, y):
			continue
		var foot := ground_at(q.x, y)
		for i in many:
			var v := way(between(0.0, TAU), between(0.1, 1.2)) * between(2.0, 8.5)
			var p := foot + Vector3(0, between(0.2, 1.6), 0)
			if i % 3 == 0:
				fx.abilities.bodies.sh.bit("shard", three, p, Basis(Vector3.UP, between(0.0, TAU)), Vector3.ONE * between(0.07, 0.2), between(0.5, 1.0),
					{"v": v, "g": -15.0, "axis": Vector3(between(-1, 1), between(-1, 1), 0.4).normalized(), "spin": between(6.0, 18.0), "floor": foot.y})
			else:
				craft.streak(p, v, foot.y, between(0.04, 0.11), 0.045, between(0.5, 1.0), tone(mat, 1.0), 1.0, -14.0, 1.2, 0.0, maxf(0.4, BossMatter.SHINE[mat]))
		for i in 2:
			var a := between(0.0, TAU)
			var far := between(0.2, 1.3) * M
			drop(ground_at(q.x + cos(a) * far, y - sin(a) * far), tone(mat, between(0.1, 0.6)), between(0.15, 0.4))
		matter.puff(foot + Vector3(0, 0.7, 0), between(1.4, 2.2), 1.0, Color(0.85, 0.90, 0.96, 0.32) if mat == BossMatter.ICE else BossMatter.HAZE[mat], Vector3(0, 1.3, 0))
	var m := ground_at(P[0].x, P[0].y + Hazards.FEET) + Vector3(0, 0.9, 0)
	fx.flash(m, Color(0.75, 0.9, 1.0) if mat == BossMatter.ICE else BossMatter.LAMP[mat], 12.0, 8.0, 0.3)

## The wall of the cauldron: one element all round, or two halves that go slowly round.
func _cage(b: Dictionary) -> void:
	var A: Dictionary = b["cage"]
	var rise := Bosses.cage_rise(b)
	if rise <= 0.0:
		return
	var mats := mats_of(b)
	var pic := picture((b["def"] as BossDef).id)
	if pic != null:
		mats = pic.cage_mats(mats)
	var r := Bosses.cage_radius(b)
	var x: float = A["x"]
	var y: float = A["y"]
	var busy := 0.80 if String(b["cast"]) != "" and b["state"] in ["windup", "active"] else 1.0
	var turn := 0.0 if A["lethal"] else fposmod(time * 4.0, 360.0)
	var at := ground_at(x, y)
	var rim := 16.0
	var half := Vector2(r + rim, r + rim) / M
	if mats.size() > 1:
		lay(at, half, 0.0, Color(8.0 * mats[0] + 1.0, (r - rim) / (r + rim), PI * 0.5, deg_to_rad(fposmod(turn - 90.0, 360.0))), 0.42 * rise, 1.0, 0.0, 0.4)
		lay(at, half, 0.0, Color(8.0 * mats[1] + 1.0, (r - rim) / (r + rim), PI * 0.5, deg_to_rad(fposmod(turn + 90.0, 360.0))), 0.55 * rise, 1.0, 0.0, 0.4)
	else:
		lay(at, half, 0.0, Color(8.0 * mats[0] + 1.0, (r - rim) / (r + rim), 0, 0), 0.5 * rise, 1.0, 0.0, 0.4)
	var n := int(TAU * r / (0.52 * M))
	for i in n:
		var a := (i + 0.5) / n * 360.0
		var px := x + U.ldx(r, a)
		var py := y + U.ldy(r, a)
		if not seen(px, py):
			continue
		var h := chance(i * 3.7)
		var mat: int = mats[0] if mats.size() == 1 or fposmod(a - turn, 360.0) < 180.0 else mats[1]
		var out := Vector2(U.ldx(1.0, a), U.ldy(1.0, a))
		match style(mat):
			"flame":
				var high := (1.0 + 0.9 * h) * rise * busy * (0.85 + 0.15 * sin(time * 3.4 + i * 1.7))
				matter.blaze(ground_at(px, py) - Vector3(0, 0.08, 0), maxf(0.75, high), high, flame(mat), i * 3.0, 0.9, 0.3)
			"shard" when mat == BossMatter.THORN:             # roots grown into one another, left over right
				for k in 2:
					var s := chance(i * 9.1 + k * 3.3)
					vine(ground_at(px + (s - 0.5) * 22.0, py + (h - 0.5) * 22.0), deg_to_rad(a) + (PI * 0.5 if (i + k) % 2 == 0 else -PI * 0.5) + (s - 0.5) * 0.8, (1.5 + 1.1 * s) * busy, 0.9 + 1.3 * h, rise, tone(mat, 0.25 * s), i * 2.0 + k)
			"shard":
				if rise > 0.4 and beat("cage%d" % i, 1.5):
					splinter(ground_at(px, py), (0.95 + 0.85 * h) * busy, out * 0.35, 1.62, between(0.0, 0.12), mat)
					splinter(ground_at(px + between(-9, 9), py + between(-9, 9)), 0.5 + 0.4 * h, out * -0.5, 1.55, between(0.0, 0.12), mat)
			"ooze":
				if beat("cage%d" % i, 0.5 + 0.35 * h):
					matter.puff(ground_at(px, py) + Vector3(0, 0.45, 0), between(1.3, 2.0) * rise, 1.3, Color(BossMatter.HAZE[mat], 0.42), Vector3(between(-0.2, 0.2), 0.8, 0))
					gush(ground_at(px, py), 0.2 + 0.25 * h, out * 0.2, 0.0, 0.7 * busy, 0.5, mat)
			"web":
				if rise > 0.4 and beat("cage%d" % i, 1.5):
					threads(ground_at(px, py), 0.4 + 0.6 * h, out * 0.2, between(0.0, 0.1), 1.65, 1.5 * busy, mat)
			"light":
				if i % 2 == 0 and beat("cage%d" % i, 0.34):
					craft.strand(ground_at(px, py) + Vector3(0, (1.8 + 1.4 * h) * rise * busy, 0), ground_at(px, py), 0.13, 0.0, BossMatter.LAMP[mat], 0.4, 0.0, 0.7, 0.8, 0.7)
			"bolt":
				if i % 3 == 0 and beat("cage%d" % i, 0.09):
					var g := (i + 3.5) / n * 360.0
					craft.strand(ground_at(px, py) + Vector3(0, between(0.1, 1.5) * rise, 0), ground_at(x + U.ldx(r, g), y + U.ldy(r, g)) + Vector3(0, between(0.1, 1.5) * rise, 0), 0.14, 0.3, BossMatter.LAMP[mat], 0.12, 0.0, 0.8)
	if beat("cagefire", 0.05):
		var a := deg_to_rad(turn + between(0.0, 180.0 if mats.size() > 1 else 360.0))
		var p := ground_at(x + cos(a) * r, y - sin(a) * r)
		craft.streak(p + Vector3(0, 0.6, 0), Vector3(between(-0.5, 0.5), between(1.2, 3.0), between(-0.5, 0.5)), p.y, between(0.04, 0.09), 0.07, between(0.6, 1.2), tone(mats[0], 1.0), 0.6, -2.0, 1.0)

# ---------------------------------------------------------------- the Vernichtungsangriff

## A ring of its element that closes in on her from the rim of the picture (the Vernichtungsangriff). edge: metres.
func closing(mat: int, q: float, ebb: float, edge: float, tall: float = 1.0, dim: float = 1.0) -> void:
	var hx := sim.hero.x
	var hy := sim.hero.y
	var at := ground_at(hx, hy)
	var far := 14.5
	lay(at, Vector2(far, far), 0.0, Color(8.0 * mat + 1.0, clampf(edge / far, 0.0, 0.97), 0, 0), (0.45 + 0.45 * q) * ebb * dim, 1.0, lerpf(0.9, 0.4, dim) * ebb, 0.37)
	var n := 12
	while TAU * edge / n > 0.95:
		n *= 2
	for i in n:
		var a := (i + 0.5) * 360.0 / n
		var h := chance(a * 5.3)
		var px := hx + U.ldx((edge + (h - 0.2) * 0.9) * M, a)
		var py := hy + U.ldy((edge + (h - 0.2) * 0.9) * M, a)
		if not seen(px, py):
			continue
		if burns(mat):
			var high := (1.5 + 1.6 * h) * (0.6 + 0.7 * q) * tall * ebb * (0.85 + 0.15 * sin(time * 4.0 + a))
			matter.blaze(ground_at(px, py), high, high, flame(mat), a * 3.0, 1.0, 0.3)
		elif beat("cl%d_%d" % [n, i], 0.30):
			tuft(mat, ground_at(px, py), h, Vector2(-U.ldx(0.5, a), -U.ldy(0.5, a)), 0.5, 0.0, 0.9, tall * (0.8 + 0.5 * q), 0.7)
	for k in 2:                                         # behind it everything burns or freezes on
		if beat("clb%d" % k, 0.045):
			var a := between(0.0, 360.0)
			var d := (edge + between(1.0, 6.0)) * M
			var px := hx + U.ldx(d, a)
			var py := hy + U.ldy(d, a)
			if seen(px, py):
				tuft(mat, ground_at(px, py), between(0.2, 1.0), Vector2.ZERO, 0.5, 0.0, 1.3, tall, 0.8)

## What the place of an unleashed boss does (Unleashed), and the moment the boss wakes.
func realm(e: Dictionary) -> void:
	(picture("realm") as Object).call("event", e)

## The Vernichtungsangriff falls.
func doom(who: String) -> void:
	_doomed = time
	for b in sim.bosses.list:
		if b["key"] == who:
			var pic := picture((b["def"] as BossDef).id)
			if pic != null:
				pic.doom(b)

## Everything breaks loose at her place, in all its elements.
func end_of_all(mats: Array[int]) -> void:
	var hero := sim.hero
	var foot := ground_at(hero.x, hero.y)
	fx.rig.add_trauma(1.0)
	fx.flare(foot + Vector3(0, 1.0, 0), Color(1.0, 0.98, 1.0), 9.0)
	for i in mats.size():
		var mat := mats[i]
		fx.audio.play(BossMatter.CUES[mat][1], 1.0)
		match style(mat):
			"flame":
				fireball(foot, 4.0, 1.0, mat)
			"ooze":
				bursts_open(foot, 5.0, mat)
			"bolt":
				sky_bolt(foot, 5.0, mat)
			"light":
				light_falls(foot, 4.0, mat)
				ice_star(foot, 4.0, hero.x, hero.y, mat)
			_:
				ice_star(foot, 5.0, hero.x, hero.y, mat)
	crater(hero.x, hero.y, 4.0, mats[0], 1.0)
	fx.bend(foot + Vector3(0, 0.5, 0), 9.0, 1.0, 0.4)
	for i in mats.size():
		keep(foot, Vector2(6.5, 6.5), 0.0, Color(8.0 * mats[i], 0, 0, 0), 2.4, 0.8, 0.3 + i)
