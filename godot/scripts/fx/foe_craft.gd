class_name FoeCraft
extends Node3D
## What the guardians and the creatures of the forest throw and break open, as one sees it (FoeAttacks), and the ground
## the packs share with it (PackCraft draws the packs). Matter instead of light: leaves are bodies, cracks break out of
## the very ground, venom is a drop that bursts. Nothing is announced by a drawn mark: the body winds up, what comes
## down throws its shade on the ground it will strike, what runs is seen running. Everything lies where it strikes and at
## its true depth: behind her it is behind her. Only the picture: it reads FoeAttacks, Shots and Hazards and decides
## nothing. It also lays the shadow under every hostile shot, those of the bosses too. Its pieces come from own stores,
## so her spells never take them away.

const M := U.UNITS_PER_M
enum {SHADOW, SHADE, CRACK, PUDDLE, BURNT, SEAMS, FROST, BEAM}
const VIEW_X := 640.0             # what lies farther from her than this is not drawn (world units)
const VIEW_Y := 520.0
const FLATS := 520
const STAINS := 60
const STEP := 13.0                # a crack throws its next teeth after this way
const DARK := Color(0.0, 0.004, 0.012)

const GHOST := Color(0.30, 0.62, 1.0)
const VENOM := Color(0.28, 0.50, 0.09)
const LEAF := [Color(0.20, 0.19, 0.03), Color(0.56, 0.53, 0.09), Color(0.92, 0.84, 0.34)]
const SLIME := [Color(0.07, 0.14, 0.02), Color(0.32, 0.55, 0.08), Color(0.82, 0.98, 0.45)]
## Its cues: the strike and the blow on the ground.
const STRIKE_CUE := {"leaves": ["e_wind_cast", 0.4], "venom": ["swamp_spit", 0.45], "crack": ["e_earth_cast", 0.6], "flames": ["e_dark_cast", 0.35]}
const LAND_CUE := {"foe_venom": ["swamp_mud", 0.45]}

var fx: Fx
var sim: Sim
var craft: FxCraft
var shapes := FxShapes.new()
var lofts := FxShapes.new()       # what was thrown high: where it would cover her on its way down it is behind her
var trails := FxTrail.new()
var packs := PackCraft.new()      # what the blue and yellow packs look like
var time := 0.0
var stone := Color(0.4, 0.38, 0.34)
var _flat: MultiMesh
var _n := 0
var _rows := {}                   # id of a running block -> how far its picture has come
var _things := {}                 # "s" + number of a shot, "l" + number of a lob -> its body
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
	packs.setup(self)
	add_child(packs)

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

func _cue(list: Dictionary, k: String) -> void:
	if list.has(k) and fx.crowd("foe_" + k) < 4:
		fx.audio.play(list[k][0], list[k][1])

# ---------------------------------------------------------------- what happened

func handle(e: Dictionary) -> bool:
	match String(e["t"]):
		"foe_ready":
			if fx.enabled and _seen(e["x"], e["y"]):
				_ready_up(e)
		"foe_strike":
			_cue(STRIKE_CUE, e["k"])
			if fx.enabled and _seen(e["x"], e["y"]):
				_strike(e)
		"shot_end":
			if _seen(e["x"], e["y"]):
				_end_of(e)
		"hz_on":
			if String(e["kind"]).begins_with("pk_"):
				packs.land(e)
				return true
			if not String(e["kind"]).begins_with("foe_"):
				return false
			_cue(LAND_CUE, e["kind"])
			if fx.enabled and _seen(e["x"], e["y"]):
				_land(e)
		_:
			return false
	return true

## The wind-up beside the body itself (WorldView leans it back): the ground at its feet stirs.
func _ready_up(e: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = e["y"]
	for i in craft.some(4):
		craft.shard(_at(x + between(-16.0, 16.0), y + between(-9.0, 9.0)), Vector3(between(-0.3, 0.3), 1.0, between(-0.3, 0.3)) * between(0.10, 0.18), 0.09, stone, 0.5, between(0.0, 0.3), 0.0, 0.2)

func _strike(e: Dictionary) -> void:
	if e["k"] != "crack":
		return
	var x: float = float(e["x"]) + U.ldx(18.0, e["dir"])
	var y: float = float(e["y"]) + U.ldy(18.0, e["dir"])
	fx.matter.puff(_at(x, y, 0.1), 1.1, 0.7, fx.matter.earth(0.40), Vector3(0, 0.4, 0))
	fx.rig.add_trauma(0.12)
	grit(x, y, 6, 2.4)

## What comes down strikes (hz_on: the moment the block begins to hurt).
func _land(e: Dictionary) -> void:
	if e["kind"] != "foe_venom":
		return
	var x: float = e["x"]
	var y: float = float(e["y"]) + Hazards.FEET
	var r: float = (float(e["r"]) - FoeAttacks.PAD) / M
	for i in craft.some(9):
		craft.streak(_at(x, y, 0.15), _to(between(0.0, 360.0), between(0.7, 1.9)) * between(1.2, 2.2), _at(x, y).y, between(0.06, 0.12), 0.08, between(0.35, 0.6), VENOM, 0.1, -12.0, 1.2, 0.0, 0.8)
	fx.matter.puff(_at(x, y, 0.2), r * 2.0, 0.8, Color(0.36, 0.50, 0.18, 0.30), Vector3(0, 0.4, 0))

## A piece of ground that shoots up at the distance d (metres) from (x, y) and leans outward.
func tooth(x: float, y: float, a: float, d: float, high: float, col: Color, shine: float, life: float) -> void:
	var p := _at(x + U.ldx(d * M, a), y + U.ldy(d * M, a), -0.05)
	craft.shard(p, (Vector3.UP + _to(a) * between(0.15, 0.6)).normalized() * high, high * between(0.26, 0.40), col.lightened(between(0.0, 0.12)), life, between(0.0, 0.05), shine, 0.3)

## Small stones that jump.
func grit(x: float, y: float, many: int, fast: float) -> void:
	var col := stone.lightened(0.1)
	for i in craft.some(many):
		var v := _to(between(0.0, 360.0), between(0.8, 2.0)) * fast * between(0.4, 0.9)
		var s := between(0.07, 0.15)
		lofts.bit("rock", [stone.darkened(0.6), stone, col], _at(x, y, 0.1), Basis(Vector3.UP, between(0.0, TAU)), Vector3(s, s, s), between(0.4, 0.7),
			{"v": v, "g": -12.0, "axis": Vector3(1, 0.3, 0.2).normalized(), "spin": between(6.0, 14.0), "floor": _at(x, y).y + s * 0.3})

## A leaf that flew has come to its end: it comes apart.
func _end_of(e: Dictionary) -> void:
	if int(e["fam"]) == Shots.FAM_LEAF:
		shapes.bit("leaf", LEAF, _at(e["x"], e["y"], 0.22), FxBodies.yaw(e["dir"]), Vector3.ONE * 0.5, 0.5, {"g": -1.0, "spin": 5.0, "floor": _at(e["x"], e["y"]).y + 0.03, "out": 0.4})

# ---------------------------------------------------------------- every picture

func frame(dt: float) -> void:
	time = fx.time
	_n = 0
	craft.lit_by(fx.matter.air_light)
	_shots()
	_lobs()
	_ground()
	packs.frame()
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
		var wob := 1.0 + 0.16 * sin(time * 21.0 + own)
		var ahead := _lob_at(L, q + 0.03) - _lob_at(L, q - 0.03)
		var flat := rad_to_deg(atan2(-ahead.z, ahead.x))
		var aim := FxBodies.yaw(flat) * Basis(Vector3(0, 0, 1), atan2(ahead.y, Vector2(ahead.x, ahead.z).length()))
		_body(key, "spit", SLIME, lofts).transform = Transform3D(aim * Basis.from_scale(Vector3(1.02 * wob, 0.86 / wob, 0.86)), p)
		if fx.enabled and _beat(key, 0.07):
			craft.streak(p, Vector3(between(-0.3, 0.3), between(-0.6, 0.1), between(-0.3, 0.3)), p.y - 6.0, between(0.04, 0.08), 0.07, 0.35, VENOM, 0.15, -5.0, 1.0)
		var s := 34.0 - 0.10 * h
		_lay(SHADOW, x, y, 0.0, s, s * 0.85, Color(DARK.r, DARK.g, DARK.b, 0.55), 1.0, 0.0)
	_drop_gone(there, "l", lofts)

## The blocks of guardians and forest creatures on the ground.
func _ground() -> void:
	var running := {}
	for z in sim.hazards.list:
		if not z.has("foe") or String(z["foe"]).begins_with("pk_"):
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
			"venom":
				if age < warn:
					_lay(SHADE, x, y, 0.0, r * 2.1, r * 2.1, Color(DARK.r, DARK.g, DARK.b, 0.66), clampf(age / maxf(0.01, warn), 0.0, 1.0), id)
			"puddle":
				if age >= warn:
					puddle(id, x, y, r, clampf(p * 9.0, 0.0, 1.0), clampf(1.0 - over / Hazards.LINGER, 0.0, 1.0))
			"crack":
				if fx.enabled:
					_run_crack(z, id, p)
			"flames":
				_run_flame(z, id, p, over)
	for id in _rows.keys():
		if not running.has(id):
			_rows.erase(id)

## A puddle of venom that bubbles. grown, there: 0..1.
func puddle(id: int, x: float, y: float, r: float, grown: float, there: float) -> void:
	_lay(PUDDLE, x, y, id * 50.0, r * 2.3, r * 2.3, _tone(VENOM, 0.92 * there), grown, id)
	if fx.enabled and there >= 1.0 and _beat("v%d" % id, 0.24):
		craft.streak(_at(x + between(-0.6, 0.6) * r, y + between(-0.6, 0.6) * r, 0.03), Vector3(0, between(0.5, 1.0), 0), _at(x, y).y, 0.07, 0.06, 0.3, VENOM, 0.0, -6.0, 1.0, 0.0, 0.7)

## A crack breaks out along its way as the block runs over the ground.
func _run_crack(z: Dictionary, id: int, p: float) -> void:
	var far: float = z["far"]
	var dir: float = z["way"]
	var x0: float = z["wave_x"]
	var y0: float = float(z["wave_y"]) + Hazards.FEET
	var r: float = z["drawn"]
	var d: float = _rows.get(id, -1.0)
	if d < 0.0:
		d = 0.0
		_stain(CRACK, x0 + U.ldx(far * 0.5, dir), y0 + U.ldy(far * 0.5, dir), dir, far, r * 2.4, _tone(stone, 1.0), far / 300.0 + 1.5)
		_stains.back()["run"] = float(z["active"])
	while d + STEP <= far * p:
		d += STEP
		var x := x0 + U.ldx(d, dir)
		var y := y0 + U.ldy(d, dir)
		var k := int(d / STEP)
		var grown := 0.75 + 0.35 * d / far
		for side: float in [-1.0, 0.15, 1.0]:
			if absf(side) == 1.0 and ((k + id) % 2 != 0) == (side > 0.0):
				continue
			var sx := x + U.ldx(side * r * between(0.35, 0.8), dir + 90.0)
			var sy := y + U.ldy(side * r * between(0.35, 0.8), dir + 90.0)
			var lean := _to(dir) * between(0.10, 0.45) + _to(dir + 90.0) * side * between(0.15, 0.55)
			var high := between(0.42, 0.72) * grown * (r / 15.0)
			craft.shard(_at(sx, sy, -0.05), (Vector3.UP + lean).normalized() * high, high * 0.44, stone.lightened(between(0.12, 0.34)), between(0.45, 0.65), between(0.0, 0.03), 0.0, 0.3)
		if k % 3 == 0:
			craft.slab(_at(x, y), deg_to_rad(dir + 180.0), 0.62 * r / 15.0, 0.42, 0.10, 0.85)
		if k % 3 == 1:
			fx.matter.puff(_at(x, y, 0.1), 0.8, 0.6, fx.matter.earth(0.30), Vector3(0, 0.45, 0) + _to(dir) * 0.6, 0.12)
	_rows[id] = d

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
