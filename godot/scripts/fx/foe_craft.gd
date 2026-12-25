class_name FoeCraft
extends Node3D
## The attacks of the horde as one sees them (FoeAttacks; user 25.12.2026: no more glowing balls, after the monsters of
## Path of Exile 2). Matter instead of light: thrown knives, splinters and leaves are bodies, a boulder tumbles through
## its arc, cracks and thorns break out of the very ground, sand runs as a low blade, lightning crawls. Nothing is
## announced by a drawn mark: the body winds up, what comes down throws its shade on the ground it will strike, what
## runs is seen running. Everything lies where it strikes and at its true depth: behind her it is behind her.
## Only the picture: it reads FoeAttacks, Shots and Hazards and decides nothing. It also lays the shadow under every
## hostile shot, those of the bosses too. Its pieces come from own stores, so her spells never take them away.

const M := U.UNITS_PER_M
enum {SHADOW, SHADE, CRACK, PUDDLE, BURNT, SEAMS}
const VIEW_X := 640.0             # what lies farther from her than this is not drawn (world units)
const VIEW_Y := 520.0
const FLATS := 520
const STAINS := 60
const STEP := 13.0                # a crack throws its next teeth after this way
const DARK := Color(0.0, 0.004, 0.012)

const THORN := Color(0.10, 0.60, 0.58)
const GLASS := Color(0.50, 0.40, 0.80)
const SPARK := Color(0.72, 0.80, 1.0)
const GHOST := Color(0.30, 0.62, 1.0)
const EMBER := Color(1.0, 0.45, 0.12)
const VENOM := Color(0.28, 0.50, 0.09)
const STEEL := [Color(0.10, 0.11, 0.13), Color(0.34, 0.36, 0.40), Color(0.78, 0.80, 0.86)]
const PANE := [Color(0.13, 0.08, 0.26), Color(0.46, 0.36, 0.80), Color(0.90, 0.86, 1.0)]
const LEAF := [Color(0.20, 0.19, 0.03), Color(0.56, 0.53, 0.09), Color(0.92, 0.84, 0.34)]
const SLIME := [Color(0.07, 0.14, 0.02), Color(0.32, 0.55, 0.08), Color(0.82, 0.98, 0.45)]
const COAL := [Color(0.03, 0.012, 0.01), Color(0.13, 0.04, 0.025), Color(1.25, 0.42, 0.09)]
## Its cues: the strike and the blow on the ground.
const STRIKE_CUE := {"leap": ["w_sword_swing", 0.35], "slabs": ["heavy_slam", 0.6], "knife": ["w_sword_swing", 0.4], "splinter": ["e_ice_cast", 0.4],
	"leaves": ["e_wind_cast", 0.4], "boulder": ["w_heavy_swing", 0.35], "ember": ["e_fire_cast", 0.4], "venom": ["swamp_spit", 0.45],
	"crack": ["e_earth_cast", 0.5], "thorns": ["e_earth_cast", 0.4], "sand": ["e_wind_cast", 0.45], "bolt": ["e_bolt_cast", 0.4], "flames": ["e_dark_cast", 0.35]}
const LAND_CUE := {"foe_leap": ["e_earth_hit", 0.55], "foe_boulder": ["e_earth_hit", 0.6], "foe_ember": ["e_fire_hit", 0.5], "foe_venom": ["swamp_mud", 0.45],
	"foe_bush": ["e_earth_hit", 0.45]}

var fx: Fx
var sim: Sim
var craft: FxCraft
var shapes := FxShapes.new()
var lofts := FxShapes.new()       # what was thrown high: where it would cover her on its way down it is behind her
var trails := FxTrail.new()
var time := 0.0
var stone := Color(0.4, 0.38, 0.34)
var _flat: MultiMesh
var _n := 0
var _rows := {}                   # id of a running block -> how far its picture has come
var _things := {}                 # "s" + number of a shot, "l" + number of a lob -> its body
var _blades := {}                 # id of a blade of sand -> its mesh, and those at rest
var _sand_free: Array = []
var _sand_mesh: ArrayMesh
var _stains: Array = []           # what stays on the ground a while: {xf, kind, col, own, long, t0, life, p}
var _beats := {}

func setup(kit: Fx) -> void:
	fx = kit
	sim = kit.sim
	var home := String(sim.map.data.get("world", ""))
	var g: Color = FxMatter.GROUND.get(home, Color(0.6, 0.55, 0.45))
	stone = g.lerp(Color(0.42, 0.42, 0.44), 0.45).darkened(0.25)
	craft = FxCraft.new()
	add_child(craft)
	craft.setup(kit, home)
	for p: FxCraft.Pool in [craft.shards, craft.fumes, craft.streaks, craft.strands]:
		p.mat.set_shader_parameter("behind_hero", false)      # what threatens her lies where it lies
	shapes.setup(self)
	lofts.setup(self, true, 1.8)
	trails.setup(kit.tex["noise"], false)
	add_child(trails)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/foe_ground.gdshader")
	mat.set_shader_parameter("noise_tex", kit.tex["noise"])
	mat.set_shader_parameter("cracks_tex", kit.tex["cracks"])
	mat.render_priority = -1
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE
	plane.subdivide_width = 8
	plane.subdivide_depth = 4
	plane.material = mat
	_flat = MultiMesh.new()
	_flat.transform_format = MultiMesh.TRANSFORM_3D
	_flat.use_colors = true
	_flat.use_custom_data = true
	_flat.mesh = plane
	_flat.instance_count = FLATS
	_flat.visible_instance_count = 0
	var node := MultiMeshInstance3D.new()
	node.name = "foe_ground"
	node.multimesh = _flat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 80, 400))
	node.set_meta("air", false)
	add_child(node)

# ---------------------------------------------------------------- small helpers

func between(a: float, b: float) -> float:
	return craft.between(a, b)

func _seen(x: float, y: float) -> bool:
	return absf(x - sim.hero.x) < VIEW_X and absf(y - sim.hero.y) < VIEW_Y

## A point over the ground, h in metres.
func _at(x: float, y: float, h: float = 0.0) -> Vector3:
	return U.to3(x, y) + Vector3(0, sim.map.floor_h(x, y) / M + h, 0)

func _to(dir: float, up: float = 0.0) -> Vector3:
	var a := deg_to_rad(dir)
	return Vector3(cos(a), up, -sin(a))

func _beat(key: String, every: float) -> bool:
	if time < float(_beats.get(key, -1.0)):
		return false
	_beats[key] = time + every
	return true

## A flat piece of this picture: long and wide in world units.
func _lay(kind: int, x: float, y: float, dir: float, long: float, wide: float, col: Color, p: float, own: float) -> void:
	if _n >= FLATS:
		return
	var at := U.to3(x, y) + Vector3(0, fx.world.ground_m(x, y) + 0.02 + 0.0004 * (_n % 40), 0)
	_flat.set_instance_transform(_n, Transform3D(Basis(Vector3.UP, deg_to_rad(dir)) * Basis.from_scale(Vector3(long / M, 1.0, wide / M)), at))
	_flat.set_instance_color(_n, col)
	_flat.set_instance_custom_data(_n, Color(kind, p, fmod(own * 0.61803399, 1.0), long / maxf(1.0, wide)))
	_n += 1

func _tone(c: Color, a: float) -> Color:
	var l := c.srgb_to_linear()
	return Color(l.r, l.g, l.b, a)

func _stain(kind: int, x: float, y: float, dir: float, long: float, wide: float, col: Color, life: float) -> void:
	if _stains.size() >= STAINS:
		_stains.pop_front()
	_stains.append({"kind": kind, "x": x, "y": y, "dir": dir, "long": long, "wide": wide, "col": col, "t0": time, "life": life, "own": between(0.0, 90.0)})

func _cue(list: Dictionary, k: String, big: bool = false) -> void:
	if list.has(k) and fx.crowd("foe_" + k) < 4:
		fx.audio.play(list[k][0], float(list[k][1]) * (1.4 if big else 1.0))

# ---------------------------------------------------------------- what happened

func handle(e: Dictionary) -> bool:
	match String(e["t"]):
		"foe_ready":
			if fx.enabled and _seen(e["x"], e["y"]):
				_ready_up(e)
		"foe_strike":
			_cue(STRIKE_CUE, e["k"], e["big"])
			if fx.enabled and _seen(e["x"], e["y"]):
				_strike(e)
		"shot_end":
			if _seen(e["x"], e["y"]):
				_end_of(e)
		"hz_on":
			if not String(e["kind"]).begins_with("foe_"):
				return false
			_cue(LAND_CUE, e["kind"])
			if fx.enabled and _seen(e["x"], e["y"]):
				_land(e)
		_:
			return false
	return true

## The wind-up beside the body itself (WorldView leans it back): what it will strike with stirs.
func _ready_up(e: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = e["y"]
	var big: bool = e["big"]
	match String(e["k"]):
		"leap", "sand":                                   # its feet dig in
			fx.matter.puff(_at(x, y, 0.12), 0.9 if big else 0.6, 0.6, fx.matter.earth(0.34), Vector3(0, 0.25, 0), 0.15)
		"crack", "slabs", "boulder":
			for i in craft.some(4):
				craft.shard(_at(x + between(-16.0, 16.0), y + between(-9.0, 9.0)), Vector3(between(-0.3, 0.3), 1.0, between(-0.3, 0.3)) * between(0.10, 0.18), 0.09, stone, 0.5, between(0.0, 0.3), 0.0, 0.2)
		"thorns":
			_stain(SEAMS, x, y, between(0.0, 360.0), 62.0, 62.0, _tone(THORN, 0.8), float(e["time"]) + 0.3)
		"bolt":
			for i in craft.some(6):
				craft.crawl(_at(x, y), 0.36, 0.9, SPARK, between(0.05, float(e["time"])), 0.8)
		"ember":
			fx.matter.lick(_at(x, y, 0.5), 0.34, 0.5, float(e["time"]), EMBER)

func _strike(e: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = e["y"]
	var dir: float = e["dir"]
	var big: bool = e["big"]
	match String(e["k"]):
		"leap":
			fx.matter.puff(_at(x, y, 0.15), 1.3 if big else 0.9, 0.7, fx.matter.earth(0.42), Vector3(0, 0.4, 0) - _to(dir) * 0.5)
		"slabs":
			var hx := x + U.ldx(24.0, dir)
			var hy := y + U.ldy(24.0, dir)
			fx.matter.thud(_at(hx, hy), 2.6 if big else 2.0, 0.9)
			fx.rig.add_trauma(0.16 if big else 0.08)
			_grit(hx, hy, 9, 3.2)
		"crack":
			fx.matter.puff(_at(x + U.ldx(18.0, dir), y + U.ldy(18.0, dir), 0.1), 1.1, 0.7, fx.matter.earth(0.40), Vector3(0, 0.4, 0))
			_grit(x + U.ldx(18.0, dir), y + U.ldy(18.0, dir), 4, 2.2)
		"bolt":
			craft.stroke(_at(x, y, 1.0), _at(x + U.ldx(16.0, dir), y + U.ldy(16.0, dir), 0.04), 0.16, SPARK, 0.13, 0.0, 1, 2, 0.6)

## What comes down strikes (hz_on: the moment the block begins to hurt).
func _land(e: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = float(e["y"]) + Hazards.FEET
	var r: float = (float(e["r"]) - FoeAttacks.PAD) / M
	match String(e["kind"]):
		"foe_leap":
			fx.matter.thud(_at(x, y), r * 2.7, 0.7)
			_stain(SEAMS, x, y, between(0.0, 360.0), r * M * 2.1, r * M * 2.1, Color(0.012, 0.010, 0.010, 0.85), 1.6)
			for i in craft.some(7):
				_tooth(x, y, between(0.0, 360.0), between(0.45, 0.95) * r, between(0.20, 0.34), stone, 0.0, between(0.35, 0.6))
			_grit(x, y, 5, 2.4)
		"foe_boulder":
			fx.matter.thud(_at(x, y), r * 3.0, 0.8)
			_stain(SEAMS, x, y, between(0.0, 360.0), r * M * 2.2, r * M * 2.2, Color(0.012, 0.010, 0.010, 0.9), 2.0)
			lofts.debris({"el": 4, "deep": stone.darkened(0.6), "body": stone, "light": stone.lightened(0.35)}, _at(x, y, 0.35), 9, 3.4, 0.30)
			_grit(x, y, 8, 3.0)
		"foe_ember":
			fx.matter.blast(_at(x, y, 0.35), r * 2.5, 0.6, EMBER, Fx.SOOT, 0.9, Vector3(0, 0.6, 0), 0.7)
			fx.matter.blaze_up(_at(x, y), r * 1.7, 0.95, 0.5, EMBER)
			for i in craft.some(10):
				craft.streak(_at(x, y, 0.2), _to(between(0.0, 360.0), between(0.5, 1.6)) * between(1.6, 3.2), _at(x, y).y, between(0.05, 0.10), 0.07, between(0.5, 0.9), EMBER, 0.6, -12.0, 1.6)
			fx.flash(_at(x, y, 0.5), EMBER, 3.0, 4.0, 0.25, 0.0, 0.0)
		"foe_venom":
			for i in craft.some(9):
				craft.streak(_at(x, y, 0.15), _to(between(0.0, 360.0), between(0.7, 1.9)) * between(1.2, 2.2), _at(x, y).y, between(0.06, 0.12), 0.08, between(0.35, 0.6), VENOM, 0.1, -12.0, 1.2, 0.0, 0.8)
			fx.matter.puff(_at(x, y, 0.2), r * 2.0, 0.8, Color(0.36, 0.50, 0.18, 0.30), Vector3(0, 0.4, 0))
		"foe_bush":
			for i in craft.some(13):
				_tooth(x, y, i * 137.5, sqrt((i + 0.4) / 13.0) * r, between(0.60, 1.10), THORN, 0.35, between(0.8, 1.1))
			_grit(x, y, 4, 2.0)

## A piece of ground or thorn that shoots up at the distance d (metres) from (x, y) and leans outward.
func _tooth(x: float, y: float, a: float, d: float, high: float, col: Color, shine: float, life: float) -> void:
	var p := _at(x + U.ldx(d * M, a), y + U.ldy(d * M, a), -0.05)
	craft.shard(p, (Vector3.UP + _to(a) * between(0.15, 0.6)).normalized() * high, high * between(0.26, 0.40), col.lightened(between(0.0, 0.12)), life, between(0.0, 0.05), shine, 0.3)

## Small stones that jump.
func _grit(x: float, y: float, many: int, fast: float) -> void:
	var col := stone.lightened(0.1)
	for i in craft.some(many):
		var v := _to(between(0.0, 360.0), between(0.8, 2.0)) * fast * between(0.4, 0.9)
		var s := between(0.07, 0.15)
		lofts.bit("rock", [stone.darkened(0.6), stone, col], _at(x, y, 0.1), Basis(Vector3.UP, between(0.0, TAU)), Vector3(s, s, s), between(0.4, 0.7),
			{"v": v, "g": -12.0, "axis": Vector3(1, 0.3, 0.2).normalized(), "spin": between(6.0, 14.0), "floor": _at(x, y).y + s * 0.3})

## A thing that flew flat has come to its end: a knife and splinters stick in the ground, a leaf comes apart.
func _end_of(e: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = e["y"]
	var dir: float = e["dir"]
	match int(e["fam"]):
		Shots.FAM_KNIFE:
			shapes.bit("blade", STEEL, _at(x, y, 0.20), FxBodies.yaw(dir) * Basis(Vector3(0, 0, 1), -1.05), Vector3.ONE * 0.62, 1.3, {"keep": true, "out": 0.3})
			fx.matter.puff(_at(x, y, 0.08), 0.5, 0.5, fx.matter.earth(0.3), Vector3(0, 0.2, 0))
		Shots.FAM_SPLINTER:
			var way := (Vector3.UP * between(0.7, 1.1) - _to(dir)).normalized()
			craft.shard(_at(x, y, -0.03), way * between(0.30, 0.46), 0.12, GLASS, between(1.2, 1.9), 0.0, 0.8, 0.35)
		Shots.FAM_LEAF:
			shapes.bit("leaf", LEAF, _at(x, y, 0.22), FxBodies.yaw(dir), Vector3.ONE * 0.5, 0.5, {"g": -1.0, "spin": 5.0, "floor": _at(x, y).y + 0.03, "out": 0.4})

# ---------------------------------------------------------------- every picture

func frame(dt: float) -> void:
	time = fx.time
	_n = 0
	craft.lit_by(fx.matter.air_light)
	_shots()
	_lobs()
	_ground()
	_lay_stains()
	_flat.visible_instance_count = _n
	craft.update(dt)
	shapes.update(dt)
	lofts.update(dt)
	trails.update(dt)
	if _beats.size() > 200:
		_beats.clear()

## Every hostile shot throws its shadow on the ground that counts; the things of the horde fly as bodies.
func _shots() -> void:
	var S := sim.shots
	var there := {}
	for i in S.n:
		var x := S.x[i]
		var y := S.ground_y(i)
		if not _seen(x, y):
			continue
		var f: int = S.fam[i]
		var dir := rad_to_deg(atan2(-S.vy[i], S.vx[i]))
		if not Shots.THINGS.has(f):
			var d := float(WorldView.SHOT_SIZE[f]) * M * 0.62
			_lay(SHADOW, x, y, 0.0, d, d * 0.8, Color(DARK.r, DARK.g, DARK.b, 0.62), 1.0, 0.0)
			continue
		var key := "s%d" % S.sid[i]
		there[key] = true
		var p := U.fig3(x, y, S.height(i)) + Vector3(0, sim.map.floor_h(x, y) / M, 0)
		var own := float(S.sid[i])
		match f:
			Shots.FAM_KNIFE:
				var n := _body(key, "blade", STEEL)
				n.transform = Transform3D(Basis(Vector3.UP, time * 24.0 + own) * Basis(Vector3(1, 0, 0), 0.35) * Basis.from_scale(Vector3.ONE * 0.85), p)
				trails.follow(key, p, 0.16, 0.12, Color(0.75, 0.78, 0.85), Color(1, 1, 1), 0.25, 0.42)
				_lay(SHADOW, x, y, dir, 30.0, 22.0, Color(DARK.r, DARK.g, DARK.b, 0.65), 1.0, 0.0)
			Shots.FAM_SPLINTER:
				var left := S.life[i] - S.age[i]
				if left < 0.16:                            # at the end of its flight it dips to the ground
					p.y = lerpf(_at(x, y, 0.06).y, p.y, left / 0.16)
				var n := _body(key, "shard", PANE)
				n.transform = Transform3D(FxBodies.yaw(dir) * Basis(Vector3(1, 0, 0), own * 2.1) * Basis.from_scale(Vector3(0.72, 0.62, 0.62)), p)
				_lay(SHADOW, x, y, dir, 34.0, 13.0, Color(DARK.r, DARK.g, DARK.b, 0.6), 1.0, 0.0)
			_:
				var n := _body(key, "leaf", LEAF)
				var roll := sin(time * 7.0 + own * 1.7)
				n.transform = Transform3D(FxBodies.yaw(dir + roll * 16.0) * Basis(Vector3(1, 0, 0), 0.35 + roll * 0.7) * Basis.from_scale(Vector3.ONE * 0.74), p + Vector3(0, roll * 0.05, 0))
				trails.follow(key, p, 0.15, 0.22, Color(0.45, 0.62, 0.20), Color(0.8, 0.95, 0.5), 0.2, 0.36)
				_lay(SHADOW, x, y, dir, 34.0, 20.0, Color(DARK.r, DARK.g, DARK.b, 0.55), 1.0, 0.0)
	_drop_gone(there, "s")

func _body(key: String, shape: String, three: Array, store: FxShapes = shapes) -> Node3D:
	if not _things.has(key):
		_things[key] = store.take(shape, three)
	return _things[key]

func _drop_gone(there: Dictionary, first: String, store: FxShapes = shapes) -> void:
	for key in _things.keys():
		if String(key).begins_with(first) and not there.has(key):
			store.drop(_things[key])
			_things.erase(key)

## Where a lob is after the share q of its flight.
func _lob_at(L: Dictionary, q: float) -> Vector3:
	var x := lerpf(L["x0"], L["x1"], q)
	var y := lerpf(L["y0"], L["y1"], q)
	return U.fig3(x, y, 30.0 * (1.0 - q) + 4.0 * float(L["high"]) * q * (1.0 - q)) + Vector3(0, sim.map.floor_h(x, y) / M + 0.2 * q, 0)

## What was thrown high: the body on its arc and its small shadow running below it. The shade of the place it will
## strike comes from its block (_ground).
func _lobs() -> void:
	var there := {}
	for L in sim.foes.lobs:
		var q := clampf(float(L["t"]) / float(L["dur"]), 0.0, 1.0)
		var x := lerpf(L["x0"], L["x1"], q)
		var y := lerpf(L["y0"], L["y1"], q)
		if not _seen(x, y):
			continue
		var key := "l%d" % int(L["id"])
		there[key] = true
		var h := 30.0 * (1.0 - q) + 4.0 * float(L["high"]) * q * (1.0 - q)
		var p := _lob_at(L, q)
		var own := float(L["id"])
		var big := 1.3 if L["big"] else 1.0
		var turn := Basis(Vector3(0.4, 0.3, 0.86).normalized(), time * 7.0 + own)
		match String(L["k"]):
			"boulder":
				_body(key, "boulder", [stone.darkened(0.6), stone.lightened(0.08), stone.lightened(0.45)], lofts).transform = Transform3D(turn * Basis.from_scale(Vector3.ONE * 0.72 * big), p)
			"ember":
				_body(key, "boulder", COAL, lofts).transform = Transform3D(turn * Basis.from_scale(Vector3.ONE * 0.46 * big), p)
				fx.matter.fire(p - Vector3(0, 0.26 * big, 0), 0.62 * big, 0.88 * big, EMBER, own, 0.95)      # it burns as it flies
				if fx.enabled and _beat(key, 0.035):
					craft.streak(p, Vector3(between(-0.4, 0.4), between(-0.2, 0.5), between(-0.4, 0.4)), p.y - 6.0, between(0.05, 0.10), 0.10, 0.45, EMBER, 0.5, -3.0, 1.0)
				trails.follow(key, p, 0.24 * big, 0.26, Color(0.9, 0.34, 0.08), Color(1.0, 0.7, 0.3), 0.7, 0.6)
			_:
				var wob := 1.0 + 0.16 * sin(time * 21.0 + own)
				var ahead := _lob_at(L, q + 0.03) - _lob_at(L, q - 0.03)
				var flat := rad_to_deg(atan2(-ahead.z, ahead.x))
				var aim := FxBodies.yaw(flat) * Basis(Vector3(0, 0, 1), atan2(ahead.y, Vector2(ahead.x, ahead.z).length()))
				_body(key, "spit", SLIME, lofts).transform = Transform3D(aim * Basis.from_scale(Vector3(1.02 * wob, 0.86 / wob, 0.86) * big), p)
				if fx.enabled and _beat(key, 0.07):
					craft.streak(p, Vector3(between(-0.3, 0.3), between(-0.6, 0.1), between(-0.3, 0.3)), p.y - 6.0, between(0.04, 0.08), 0.07, 0.35, VENOM, 0.15, -5.0, 1.0)
		var s := (34.0 - 0.10 * h) * big
		_lay(SHADOW, x, y, 0.0, s, s * 0.85, Color(DARK.r, DARK.g, DARK.b, 0.55), 1.0, 0.0)
	_drop_gone(there, "l", lofts)

## The blocks of the horde on the ground.
func _ground() -> void:
	var running := {}
	var blades := {}
	for z in sim.hazards.list:
		if not z.has("foe"):
			continue
		var id: int = z["id"]
		running[id] = true
		var x: float = z["x"]
		var y: float = float(z["y"]) + Hazards.FEET
		if not _seen(x, y):
			continue
		var age: float = z["age"]
		var warn: float = z["warning"]
		var p := clampf((age - warn) / maxf(0.001, float(z["active"])), 0.0, 1.0)
		var over := age - warn - float(z["active"])            # seconds since it ended
		var r: float = z["drawn"]
		match String(z["foe"]):
			"leap", "boulder", "ember", "venom":
				if age < warn:
					var q := clampf(age / maxf(0.01, warn), 0.0, 1.0)
					_lay(SHADE, x, y, 0.0, r * 2.1, r * 2.1, Color(DARK.r, DARK.g, DARK.b, 0.66), q, id)
			"bush":
				if age < warn:
					_lay(SEAMS, x, y, id * 40.0, r * 2.2, r * 2.2, _tone(THORN, 0.9), clampf(age / maxf(0.01, warn), 0.0, 1.0), id)
			"burn", "puddle":
				if age >= warn:
					_stays(z, x, y, r, p, over)
			"crack", "thorns":
				if fx.enabled:
					_run_row(z, id, p)
			"slabs":
				if fx.enabled:
					_run_fan(z, id, x, y, over)
			"sand":
				_run_sand(z, id, x, y, p, over, blades)
			"bolt":
				if over < 0.0 and fx.enabled:
					_run_bolt(z, id, p)
			"flames":
				_run_flame(z, id, p, over)
	for id in _rows.keys():
		if not running.has(id):
			_rows.erase(id)
	for id in _blades.keys():
		if not blades.has(id):
			(_blades[id] as MeshInstance3D).visible = false
			_sand_free.append(_blades[id])
			_blades.erase(id)

## Burning ground and a puddle.
func _stays(z: Dictionary, x: float, y: float, r: float, p: float, over: float) -> void:
	var id: int = z["id"]
	var gone := clampf(1.0 - over / Hazards.LINGER, 0.0, 1.0)
	if z["foe"] == "puddle":
		_lay(PUDDLE, x, y, id * 50.0, r * 2.3, r * 2.3, _tone(VENOM, 0.92 * gone), clampf(p * 9.0, 0.0, 1.0), id)
		if fx.enabled and over < 0.0 and _beat("v%d" % id, 0.24):
			craft.streak(_at(x + between(-0.6, 0.6) * r, y + between(-0.6, 0.6) * r, 0.03), Vector3(0, between(0.5, 1.0), 0), _at(x, y).y, 0.07, 0.06, 0.3, VENOM, 0.0, -6.0, 1.0, 0.0, 0.7)
		return
	_lay(BURNT, x, y, id * 50.0, r * 2.3, r * 2.3, _tone(EMBER, gone), 1.0 - 0.6 * p, id)
	for i in 7:
		var a := i * 137.5 + id * 31.0
		var d := r * (0.10 + 0.13 * i)
		var k := gone * (1.0 - 0.45 * p) * (0.75 + 0.25 * sin(time * 9.0 + i * 2.0 + id))
		fx.matter.fire(_at(x + U.ldx(d, a), y + U.ldy(d, a)), 0.42 * k, 0.60 * k, EMBER, id * 5.0 + i, 0.95)

## A crack or a row of thorns breaks out along its way as the block runs over the ground.
func _run_row(z: Dictionary, id: int, p: float) -> void:
	var far: float = z["far"]
	var dir: float = z["way"]
	var x0: float = z["wave_x"]
	var y0: float = float(z["wave_y"]) + Hazards.FEET
	var r: float = z["drawn"]
	var thorns: bool = z["foe"] == "thorns"
	var d: float = _rows.get(id, -1.0)
	if d < 0.0:
		d = 0.0
		_stain(CRACK, x0 + U.ldx(far * 0.5, dir), y0 + U.ldy(far * 0.5, dir), dir, far, r * (1.5 if thorns else 2.4), _tone(stone, 1.0), far / 300.0 + 1.5)
		_stains.back()["run"] = float(z["active"])
	while d + STEP <= far * p:
		d += STEP
		var x := x0 + U.ldx(d, dir)
		var y := y0 + U.ldy(d, dir)
		var k := int(d / STEP)
		var grown := 0.75 + 0.35 * d / far
		for side: float in ([-1.0, 1.0] if thorns else [-1.0, 0.15, 1.0]):
			if absf(side) == 1.0 and not thorns and _odd(k + id) == (side > 0.0):
				continue
			var sx := x + U.ldx(side * r * between(0.35, 0.8), dir + 90.0)
			var sy := y + U.ldy(side * r * between(0.35, 0.8), dir + 90.0)
			var lean := _to(dir) * between(0.10, 0.45) + _to(dir + 90.0) * side * between(0.15, 0.55) * (-0.7 if thorns else 1.0)
			var high := (between(0.62, 0.98) if thorns else between(0.42, 0.72)) * grown * (r / 15.0)
			craft.shard(_at(sx, sy, -0.05), (Vector3.UP + lean).normalized() * high, high * (0.27 if thorns else 0.44), THORN if thorns else stone.lightened(between(0.12, 0.34)),
				between(0.6, 0.85) if thorns else between(0.45, 0.65), between(0.0, 0.03), 0.35 if thorns else 0.0, 0.3)
		if k % 3 == 0 and not thorns:
			craft.slab(_at(x, y), deg_to_rad(dir + 180.0), 0.62 * r / 15.0, 0.42, 0.10, 0.85)
		if k % 3 == 1:
			fx.matter.puff(_at(x, y, 0.1), 0.8, 0.6, fx.matter.earth(0.30), Vector3(0, 0.45, 0) + _to(dir) * 0.6, 0.12)
	_rows[id] = d

func _odd(k: int) -> bool:
	return k % 2 != 0

## The ground breaks open in a fan that runs outward.
func _run_fan(z: Dictionary, id: int, x: float, y: float, over: float) -> void:
	if over > 0.0:
		return
	var dir: float = z["way"]
	var span: float = z["spread"]
	var d: float = _rows.get(id, 30.0)
	while d + 25.0 <= float(z["r"]):
		d += 25.0
		var n := maxi(2, int(deg_to_rad(span) * d / 27.0))
		for i in n:
			var a := dir + ((i + 0.5) / n - 0.5) * span + between(-2.0, 2.0)
			var sx := x + U.ldx(d, a)
			var sy := y + U.ldy(d, a)
			var near := absf(sx - sim.hero.x) < 48.0 and absf(sy - sim.hero.y - 24.0) < 60.0
			var great := not near and between(0.0, 1.0) < 0.22       # few great plates stand high among small ones, none before her
			var size := between(0.95, 1.2) if great else between(0.36, 0.52 if near else 0.66)
			craft.slab(_at(sx, sy), deg_to_rad(a + 180.0) + between(-0.35, 0.35), size, between(0.75, 1.05) if great else between(0.25, 0.6), between(0.16, 0.28) if great else between(0.04, 0.16), between(0.8, 1.05), between(0.0, 0.03))
			if (i + id) % 2 == 0:
				_tooth(sx, sy, a, 0.12, between(0.26, 0.46), stone, 0.0, between(0.4, 0.6))
		for i in 2:
			var b := dir + between(-0.45, 0.45) * span
			fx.matter.puff(_at(x + U.ldx(d, b), y + U.ldy(d, b), 0.12), 1.0, 0.65, fx.matter.earth(0.32), Vector3(0, 0.5, 0) + _to(b) * 0.8, 0.12)
	_rows[id] = d

## A low blade of sand, bent like a sickle: a hard front edge, loose sand streams back from it (foe_sand.gdshader).
func _run_sand(z: Dictionary, id: int, x: float, y: float, p: float, over: float, there: Dictionary) -> void:
	var dir: float = z["way"]
	var k := smoothstep(0.0, 0.08, p) * clampf(1.0 - over / 0.2, 0.0, 1.0)
	if k <= 0.02:
		return
	there[id] = true
	if not _blades.has(id):
		_blades[id] = _sand_free.pop_back() if not _sand_free.is_empty() else _sand_node()
	var n: MeshInstance3D = _blades[id]
	n.visible = true
	n.transform = Transform3D(FxBodies.yaw(dir), _at(x, y) + _to(dir) * float(z["drawn"]) / M)
	n.set_instance_shader_parameter("form", Vector4(float(z["wide"]) * 0.5 / M, 0.30 if z["big"] else 0.24, 0.95, k))
	n.set_instance_shader_parameter("own", fmod(id * 0.618, 7.0))
	_lay(SHADOW, x, y, dir, 46.0, float(z["wide"]) * 1.05, Color(DARK.r, DARK.g, DARK.b, 0.55 * k), 1.0, 0.0)
	if not fx.enabled or over >= 0.0:
		return
	if _beat("w%d" % id, 0.045):
		var u := between(-0.95, 0.95)
		var off := u * float(z["wide"]) * 0.5
		var back := 26.0 * u * u                              # along its edge
		var q := _at(x + U.ldx(off, dir + 90.0) - U.ldx(back, dir), y + U.ldy(off, dir + 90.0) - U.ldy(back, dir), 0.14)
		fx.matter.puff(q, between(0.4, 0.7), 0.55, Color(0.74, 0.52, 0.28, 0.24), Vector3(0, 0.4, 0) + _to(dir) * 1.4, 0.08)
		craft.streak(q, _to(dir + 180.0 + between(-35.0, 35.0), between(0.3, 1.0)) * between(0.8, 1.8), q.y - 0.12, between(0.035, 0.07), 0.08, between(0.3, 0.5), Color(0.86, 0.66, 0.38), 0.0, -7.0, 1.0, 0.0, 0.8)

func _sand_node() -> MeshInstance3D:
	if _sand_mesh == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 33:
			for j in 11:
				st.add_vertex(Vector3(i / 32.0, 0.0, j / 10.0))
		for i in 32:
			for j in 10:
				var a := i * 11 + j
				for q in [a, a + 11, a + 1, a + 1, a + 11, a + 12]:
					st.add_index(q)
		_sand_mesh = st.commit()
		var mat := ShaderMaterial.new()
		mat.shader = load("res://shaders/foe_sand.gdshader")
		mat.set_shader_parameter("noise_tex", fx.tex["noise"])
		_sand_mesh.surface_set_material(0, mat)
	var n := MeshInstance3D.new()
	n.mesh = _sand_mesh
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(Vector3(-3, -1, -3), Vector3(6, 3, 6))
	add_child(n)
	return n

## Lightning that crawls over the ground: its last stretch is redrawn all the time, branches lick aside.
func _run_bolt(z: Dictionary, id: int, p: float) -> void:
	if p <= 0.0 or not _beat("b%d" % id, 0.032):
		return
	var P: Dictionary = z["path"]
	var far: float = z["far"]
	var head := Hazards.path_point(P, p)
	var last := head
	var here := _at(head.x, head.y + Hazards.FEET, 0.07)
	for i in 4:
		var q := maxf(0.0, p - (i + 1) * 26.0 / far)
		var b := Hazards.path_point(P, q)
		if b.distance_to(last) < 2.0:
			break
		craft.strand(_at(b.x, b.y + Hazards.FEET, 0.06), _at(last.x, last.y + Hazards.FEET, 0.08), 0.19 - 0.035 * i, 0.10, SPARK, 0.075, 0.0, 0.9 - 0.2 * i, 0.0, 1.0 - 0.2 * i)
		last = b
	for i in 3:                                              # at its head it feels for the way
		craft.strand(here, here + _to(float(z["way"]) + between(-80.0, 80.0), between(0.0, 0.7)) * between(0.25, 0.5), 0.09, 0.07, SPARK, 0.06, 0.0, 0.6, 0.9)
	if _beat("bs%d" % id, 0.10):
		craft.streak(here, _to(between(0.0, 360.0), between(0.6, 1.6)) * between(1.0, 2.0), here.y - 0.06, 0.04, 0.05, 0.4, SPARK, 1.0, -9.0, 1.2)
		_stain(SEAMS, head.x, head.y + Hazards.FEET, between(0.0, 360.0), 34.0, 34.0, _tone(Color(0.45, 0.50, 0.95), 0.55), 0.5)

## A ghost flame that crawls outward and drags its tail.
func _run_flame(z: Dictionary, id: int, p: float, over: float) -> void:
	var k := clampf(p * 12.0, 0.0, 1.0) * clampf(1.0 - over / 0.25, 0.0, 1.0)
	if k <= 0.0:
		return
	var far: float = z["far"]
	for i in 3:
		var q := Hazards.path_point(z["path"], maxf(0.0, p - i * 11.0 / far))
		var s := k * (1.0 - 0.28 * i)
		fx.matter.fire(_at(q.x, q.y + Hazards.FEET), 0.60 * s, 0.86 * s, GHOST, id * 3.0 + i, 0.9 - 0.2 * i)
	var h := Hazards.path_point(z["path"], p)
	_lay(SHADOW, h.x, h.y + Hazards.FEET, 0.0, 40.0, 34.0, Color(0.05, 0.16, 0.36, 0.5 * k), 1.0, 0.0)

func _lay_stains() -> void:
	for i in range(_stains.size() - 1, -1, -1):
		var s: Dictionary = _stains[i]
		var age: float = time - float(s["t0"])
		if age >= s["life"]:
			_stains.remove_at(i)
			continue
		var c: Color = s["col"]
		var left := clampf((float(s["life"]) - age) / minf(0.6, float(s["life"]) * 0.6), 0.0, 1.0)
		var p := clampf(age / float(s.get("run", 0.12)), 0.0, 1.0)
		_lay(s["kind"], s["x"], s["y"], s["dir"], s["long"], s["wide"], Color(c.r, c.g, c.b, c.a * left), p, s["own"])
