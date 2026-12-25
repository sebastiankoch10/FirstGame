class_name BossCraft
extends Node3D
## The attacks of the bosses after the example of Path of Exile 2 (user 25.12.2026; Boss-Design E6 says which fight each
## boss looks to). Every attack has three moments: the boss gathers its element and the ground shows where it will come
## (cracks that glow, frost that creeps: never a drawn mark), the blow is white for a moment and then a real body (one
## closed fire, standing crystals, broken plates), and what it did to the ground stays until the fight is over.
## Only the picture: it reads the blocks of the attack (Hazards) and the state of the boss, nothing here decides a hit.
##
## A kind of block belongs to this class when LOOKS names it, or when it carries its own matter (BossOnslaught); BossView
## then leaves it alone. The pieces come from own stores of FxCraft and FxMatter, so the heroine's spells never take
## them away from a boss.

const TWINS := preload("res://scripts/sim/bosses/boss_twins.gd")
const M := U.UNITS_PER_M
## The matters: rows of the ground shader's tables.
enum {FIRE, ICE}
const MATS := {"fire": FIRE, "ice": ICE}
const HOT := [Color(2.6, 1.05, 0.26), Color(0.55, 1.12, 1.62)]
const DEEP := [Color(0.62, 0.075, 0.008), Color(0.08, 0.30, 0.52)]
const LEFT := [Color(0.020, 0.014, 0.012, 0.86), Color(0.40, 0.54, 0.68, 0.46)]
const FROST: Array[float] = [0.0, 1.0]
const LAMP: Array[Color] = [Color(1.0, 0.50, 0.18), Color(0.50, 0.80, 1.0)]
## Tones a painter would pick.
const FIRE_COL := Color(1.0, 0.45, 0.12)
const FIRE_THROWN := Color(1.0, 0.52, 0.12)
const ICE_BODY := Color(0.34, 0.66, 0.92)
const ICE_PALE := Color(0.74, 0.92, 1.0)
const ICE_FIRE := Color(0.35, 0.72, 1.0)
const SMOKE := Color(0.07, 0.052, 0.045, 0.40)
const MIST := Color(0.62, 0.80, 0.93, 0.22)

## Kind -> [matter, body, options]. Bodies: burst (one blow over its whole shape), stand (it lasts), fall (something
## falls from above), turn (a ring whose gap turns), beam (between two hands), ray (from a hand far over the field),
## none (only its ground: the walls of ice are drawn by themselves).
## Options: duo (half fire, half ice), carried (it hangs over the heroine), run (seconds the blow runs through its
## shape), tall (height of its flames, 1 as usual), low (what stays burning), big (the great blow of an attack).
const LOOKS := {
	"twins_lance": [ICE, "none", {}],
	"twins_lash": [FIRE, "burst", {"run": 0.16, "tall": 1.25}],
	"twins_meteor": [FIRE, "fall", {"carried": true}],
	"twins_brand": [FIRE, "fall", {"carried": true, "big": true}],
	"twins_embers": [FIRE, "stand", {"tall": 0.95, "low": true}],
	"twins_ice_rain": [ICE, "fall", {}],
	"twins_ring": [FIRE, "turn", {"duo": true}],
	"twins_fire_spiral": [FIRE, "turn", {"whirl": true}],
	"twins_ice_spiral": [ICE, "turn", {"whirl": true}],
	"twins_link": [FIRE, "beam", {"duo": true}],
	"twins_fire_cross": [FIRE, "ray", {}],
	"twins_ice_cross": [ICE, "ray", {}],
	"twins_strafe_fire": [FIRE, "burst", {"run": 0.12, "tall": 1.1}],
	"twins_strafe_ice": [ICE, "burst", {"run": 0.12, "stay": 1.6}],
	"twins_trail_fire": [FIRE, "stand", {"tall": 0.9, "low": true}],
	"twins_trail_ice": [ICE, "stand", {"low": true}],
	"twins_ice_flood": [ICE, "burst", {"run": 0.10}],
	"twins_fire_flood": [FIRE, "burst", {"run": 0.10}],
	"twins_blast": [FIRE, "burst", {"duo": true, "big": true, "run": 0.10, "tall": 1.5}],
	"twins_burning_frost": [ICE, "stand", {"embers": true}],
	"twins_fire_nova": [FIRE, "burst", {"run": 0.14, "tall": 1.3, "big": true}],
	"twins_ice_nova": [ICE, "burst", {"run": 0.14, "big": true}],
	"twins_dual_nova": [FIRE, "burst", {"duo": true, "run": 0.12, "tall": 1.2, "big": true}],
	"twins_fire_vortex": [FIRE, "burst", {"run": 0.08}],
	"twins_ice_vortex": [ICE, "burst", {"run": 0.08}],
}
## The onslaught (BossOnslaught): its matter stands on the block.
const ONSLAUGHT := {"ons_blast": ["fall", {}], "ons_zone": ["burst", {"run": 0.08}], "ons_lane": ["burst", {"run": 0.10, "tall": 0.9}]}

const VIEW_X := 13.0              # what lies farther from her than this (metres) is not drawn
const VIEW_Z := 10.5
const TRACES := 44                # places on the ground that remember a blow
const PLACES := 96                # and with those that warn or burn now
const FALL := 0.5                 # what falls is on its way this long
const HANG := 0.32                # what hangs over her drops within this
const PAD := 0.5                  # the rim of a place in the shader (metres)
const DIM := 0.50                 # how dark the room becomes through a great attack
const LAMPS := 5
const PAST := 2.0                 # the spread of a place that is over (boss_ground.gdshader): a dull trace without an edge
const SCORCH := 0.36              # how dark the ground is burnt already before a fire comes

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
var _tint := Color.WHITE
var _light := {}                  # the light of the world as the world last set it: field -> [set by us, theirs]
var _fighting := false
var _doomed := INF                # when the Vernichtungsangriff fell

func setup(kit: Fx) -> void:
	fx = kit
	sim = kit.sim
	var home := String(sim.map.data.get("world", ""))
	matter = FxMatter.new()
	add_child(matter)
	matter.setup(kit.cam, home)
	craft = FxCraft.new()
	add_child(craft)
	craft.setup(kit, home)
	craft.jets.instance_count = 150
	craft.shards = FxCraft.Pool.new(self, "boss_shards", 2600, craft._splinter(), _shard_mat(), false)
	litter = FxCraft.Pool.new(self, "boss_litter", 420, craft._splinter(), _shard_mat(), false)
	_flying_mat = _shard_mat()
	_flying_mat.set_shader_parameter("now", 100.0)
	flying = _layer("boss_flying", craft._splinter(), _flying_mat, 160)
	ground_mat = ShaderMaterial.new()
	ground_mat.shader = load("res://shaders/boss_ground.gdshader")
	ground_mat.render_priority = -1
	ground_mat.set_shader_parameter("ground_tex", load("res://assets/fx/boss_ground.png"))
	ground_mat.set_shader_parameter("noise_tex", kit.tex["noise"])
	ground_mat.set_shader_parameter("pad", PAD)
	ground_mat.set_shader_parameter("hot", _vec3s(HOT))
	ground_mat.set_shader_parameter("deep", _vec3s(DEEP))
	var stays: Array[Vector4] = []
	for c: Color in LEFT:
		stays.append(Vector4(c.r, c.g, c.b, c.a))
	stays.resize(12)
	ground_mat.set_shader_parameter("left", stays)
	var frost := FROST.duplicate()
	frost.resize(12)
	ground_mat.set_shader_parameter("frost", frost)
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE
	plane.subdivide_width = 14
	plane.subdivide_depth = 14
	ground = _layer("boss_ground", plane, ground_mat, PLACES)
	for i in LAMPS:
		var l := OmniLight3D.new()
		l.shadow_enabled = false
		l.omni_attenuation = 1.5
		l.visible = false
		add_child(l)
		_lamps.append(l)

static func _vec3s(cols: Array) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for c: Color in cols:
		out.append(Vector3(c.r, c.g, c.b))
	out.resize(12)
	return out

func _shard_mat() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/fx_shard.gdshader")
	m.set_shader_parameter("noise_tex", fx.tex["noise"])
	m.set_shader_parameter("behind_hero", true)      # no crystal lies over the heroine
	return m

func _layer(called: String, mesh: Mesh, mat: Material, cap: int) -> MultiMesh:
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
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 80, 400))
	add_child(n)
	return mm

## Does this class draw the block?
static func owns(z: Dictionary) -> bool:
	return LOOKS.has(z["kind"]) or z.has("mat")

static func look(z: Dictionary) -> Array:
	if z.has("mat"):
		var o: Array = ONSLAUGHT.get(z["kind"], ["burst", {}])
		return [MATS.get(z["mat"], FIRE), o[0], o[1]]
	return LOOKS[z["kind"]]

# ---------------------------------------------------------------- places and chance

func _floor(x: float, y: float) -> Vector3:
	return U.to3(x, y, sim.map.surface_h(x, y))

static func _way(a: float, up: float = 0.0) -> Vector3:
	return Vector3(cos(a) * cos(up), sin(up), -sin(a) * cos(up))

func _dry(x: float, y: float) -> bool:
	return sim.map.is_dry(x, y)

## Is this place (world units) in the picture?
func _seen(x: float, y: float, more: float = 0.0) -> bool:
	return absf(x - sim.hero.x) < (VIEW_X + more) * M and absf(y - sim.hero.y) < (VIEW_Z + more) * M

static func _chance(own: float) -> float:
	return fmod(absf(sin(own * 12.9898)) * 43758.5453, 1.0)

func _beat(key: String, every: float) -> bool:
	if time < float(_beats.get(key, -1.0)):
		return false
	_beats[key] = time + every
	return true

func between(a: float, b: float) -> float:
	return craft.between(a, b)

func _later(seconds: float, what: Callable) -> void:
	fx.abilities._after(seconds, what)

# ---------------------------------------------------------------- one picture

func frame(dt: float) -> void:
	time = fx.time
	_places = 0
	_flies = 0
	_glow_n = 0
	_lamp_n = 0
	var alive := false
	for b in sim.bosses.list:
		alive = true
		_boss(b)
	for z in sim.hazards.list:
		if int(z["owner"]) != 0 and owns(z):
			_block(z)
	if _fighting and not alive:
		_leave()
	_fighting = alive
	_remember()
	ground.visible_instance_count = _places
	flying.visible_instance_count = _flies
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
	for key in _walls:
		_fall_apart(_walls[key], 0.35)
	_walls.clear()
	_beats.clear()

# ---------------------------------------------------------------- the ground

## One place on the ground. half: half its size in metres along its own axes, a: its direction (radians).
func _lay(at: Vector3, half: Vector2, a: float, own: Color, glow: float, spread: float, worn: float, seed: float) -> void:
	if _places >= PLACES:
		return
	var xf := Transform3D(Basis(Vector3.UP, a) * Basis.from_scale(Vector3((half.x + PAD) * 2.0, 1.0, (half.y + PAD) * 2.0)), at + Vector3(0, 0.03, 0))
	ground.set_instance_transform(_places, xf)
	ground.set_instance_color(_places, Color(glow, spread, worn, seed))
	ground.set_instance_custom_data(_places, own)
	_places += 1

## The place of a block: [middle, half size, direction, its shape for the shader], or [] when none of it is in the picture.
func _place(z: Dictionary, mat: int) -> Array:
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	var r: float = z["r"]
	var a := deg_to_rad(float(z["angle"]))
	match String(z["shape"]):
		"circle", "mark", "tower":
			return [_floor(x, y), Vector2(r, r) / M, 0.0, Color(8.0 * mat, 0, 0, 0)] if _seen(x, y, r / M) else []
		"ring":
			return [_floor(x, y), Vector2(r, r) / M, 0.0, Color(8.0 * mat + 1.0, float(z["inner"]) / maxf(1.0, r), deg_to_rad(float(z["gap_w"]) * 0.5),
				deg_to_rad(fposmod(Hazards.gap_angle(z), 360.0)))] if _seen(x, y, r / M) else []
		"cone":
			return [_floor(x, y), Vector2(r, r) / M, a, Color(8.0 * mat + 2.0, deg_to_rad(float(z["span"]) * 0.5), 0, 0)] if _seen(x, y, r / M) else []
		"line":
			var c := _cut(z)
			if c.y <= c.x:
				return []
			var mid := (c.x + c.y) * 0.5
			return [_floor(x + cos(a) * mid, y - sin(a) * mid), Vector2((c.y - c.x) * 0.5, float(z["width"]) * 0.5) / M, a, Color(8.0 * mat + 3.0, 0, 0, 0)]
	return []

## The fiery and the frozen half of a ring with a gap: what.call(middle, half size, its shape for the shader) for each.
func _halves(z: Dictionary, what: Callable) -> void:
	var p := _place(z, FIRE)
	if p.is_empty():
		return
	var free: float = z["gap_w"]
	var gap := Hazards.gap_angle(z)
	var w := deg_to_rad(90.0 + free * 0.25)
	what.call(p[0], p[1], Color(8.0 * FIRE + 1.0, p[3].g, w, deg_to_rad(fposmod(gap + 90.0 - free * 0.25, 360.0))))
	what.call(p[0], p[1], Color(8.0 * ICE + 1.0, p[3].g, w, deg_to_rad(fposmod(gap - 90.0 + free * 0.25, 360.0))))

## The part of a strip that lies in the picture: from, to along it (world units).
func _cut(z: Dictionary) -> Vector2:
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
	var p := _place(z, mat)
	if p.is_empty():
		return
	if mat == FIRE and not _dry(z["x"], float(z["y"]) + Hazards.FEET):       # on shallow water: a film of ash; ice lies there as a sheet
		worn *= 0.6
	_keep(p[0], p[1], p[2], p[3], cool, worn, float(z["id"]))

func _keep(at: Vector3, half: Vector2, a: float, own: Color, cool: float, worn: float, seed: float) -> void:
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
		_lay(at, t["half"], t["a"], t["own"], glow * glow * 0.8, PAST, float(t["worn"]) * settled * left * clampf(age / 0.1, 0.0, 1.0), t["seed"])

## A splinter that stays where it fell.
func _drop(p: Vector3, tone: Color, size: float) -> void:
	var a := between(0.0, TAU)
	var way := _way(a, between(-0.05, 0.35)) * size
	var x := way.normalized()
	var z := x.cross(Vector3.UP).normalized()
	var c := tone.srgb_to_linear()
	var w := size * between(0.28, 0.5)
	litter.put(Transform3D(Basis(way, z.cross(x) * w, z * w), p + Vector3(0, 0.03, 0)), Color(c.r, c.g, c.b, 0.75), Color(time, 900.0, craft._rng.randf(), 0.6))

# ---------------------------------------------------------------- lights and points of light of this picture

func _shine(p: Vector3, size: float, col: Color) -> void:
	if _glow_n >= _glows.size():
		_glows.append(fx.new_glow())
	var g: MeshInstance3D = _glows[_glow_n]
	_glow_n += 1
	g.position = p
	g.scale = Vector3.ONE * size
	g.set_instance_shader_parameter("tint", Color(col.r, col.g, col.b, 1.0))
	g.visible = true

func _lamp(p: Vector3, col: Color, energy: float, reach: float) -> void:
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
		_tint = Color(0.86, 0.74, 1.0)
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
	if age < warn:
		var lead: float = float(z["lead"]) if float(z["lead"]) >= 0.0 else warn
		if z["quiet"] or warn - age > lead:
			return
		_signs(z, L, clampf(1.0 - (warn - age) / maxf(0.01, lead), 0.0, 1.0))
		return
	if age > warn + act:
		return
	var since := age - warn
	match String(L[1]):
		"stand":
			_stand(z, mat, o, since, act)
		"turn":
			_turn(z, mat, o, since, act)
		"beam":
			_beam(z, since, act)
		"ray":
			_ray(z, mat, since, act)
		"burst":
			if not z["hit_once"]:                         # its crystals stand already (_blow)
				_stand(z, mat, o.merged({"low": true}), since, act)

## Before the blow: its element spreads over the ground, first a thin line, at last nearly white; flames lick out of
## the cracks, splinters break through.
func _signs(z: Dictionary, L: Array, q: float) -> void:
	var mat: int = L[0]
	var o: Dictionary = L[2]
	var left: float = float(z["warning"]) - float(z["age"])
	var glow := 0.16 + 0.42 * q * q + 0.55 * clampf(1.0 - left / 0.18, 0.0, 1.0)
	var spread := minf(1.0, 0.25 + q * 1.1)
	var id := float(z["id"])
	var seed := fmod(id * 0.618, 1.0)
	if o.get("carried", false):
		_carried(z, mat, q, left)
		spread = 1.0
		glow *= 0.75 if left > TWINS.CARRY_LOCK else 1.25
	elif L[1] == "fall" and left < FALL:
		_falling(z, mat, 1.0 - left / FALL)
	if L[1] == "beam":
		_beam_gathers(z, q)
		return
	var p := _place(z, mat)
	if p.is_empty():
		return
	if o.get("duo", false):                          # the half of the fire and the half of the ice
		var rim: Color = p[3]
		if z["shape"] == "ring" and float(z["gap_w"]) > 0.0:
			_halves(z, func(at: Vector3, half: Vector2, own: Color) -> void: _lay(at, half, 0.0, own, glow, spread, SCORCH * q if own.r < 8.0 else 0.0, seed))
		else:
			_lay(p[0], p[1], p[2], rim, glow, spread, SCORCH * q, seed)
			_lay(p[0], p[1], p[2], Color(rim.r + 8.0, rim.g, rim.b, rim.a), glow * 0.8, spread, 0.0, seed)
		return
	_lay(p[0], p[1], p[2], p[3], glow, spread, SCORCH * q if mat == FIRE else 0.0, seed)
	if left < 0.5 and _beat("sign%d" % int(id), 0.045):
		var S := _spots_of(z)
		if S.is_empty():
			return
		var s: Vector3 = S[craft._rng.randi() % S.size()]
		var foot := _floor(s.x, s.y)
		if mat == FIRE:
			matter.blaze_up(foot, between(0.35, 0.7), between(0.3, 0.75), 0.3, FIRE_COL)
			craft.streak(foot, Vector3(between(-0.4, 0.4), between(1.5, 3.5), between(-0.4, 0.4)), foot.y, 0.05, 0.06, 0.5, FIRE_THROWN, 0.6, -2.0, 1.0)
		else:
			_splinter(foot, between(0.18, 0.4), Vector2.ZERO, left + 0.05)

## Places inside a block, each with its own chance; the same ones as long as the block lives.
func _spots_of(z: Dictionary, step: float = 0.62) -> Array:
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
		var c := _cut(z)
		var w: float = float(z["width"]) * 0.5
		var rows := maxi(1, int(roundf(w * 2.0 / gap)))
		var u := c.x + gap * 0.4
		var i := 0
		while u < c.y:
			for k in rows:
				var h := _chance(i * 3.7 + k * 17.1 + id)
				var v := ((k + 0.5) / rows * 2.0 - 1.0) * w * 0.86 + (h - 0.5) * gap * 0.5
				var uu := u + (_chance(i * 9.1 + k + id) - 0.5) * gap * 0.7
				out.append(Vector3(x + cos(a) * uu + sin(a) * v, y - sin(a) * uu + cos(a) * v + Hazards.FEET, h))
			u += gap
			i += 1
	else:
		g["gap_w"] = 0.0
		g["r"] = r - 5.0
		var n := int(ceilf(r / gap))
		for iy in range(-n, n + 1):
			for ix in range(-n, n + 1):
				var h := _chance(ix * 7.3 + iy * 31.7 + id)
				var px := x + (ix + (0.5 if iy % 2 != 0 else 0.0) + (_chance(ix * 5.9 + iy * 2.3 + id) - 0.5) * 0.9) * gap
				var py := y + (iy + (_chance(ix * 3.1 + iy * 5.7 + id) - 0.5) * 1.3) * gap * 0.92
				if Hazards.contains(g, px, py) and _seen(px, py):
					out.append(Vector3(px, py + Hazards.FEET, h))
	_spots[id] = out
	return out

# ---------------------------------------------------------------- what falls

## A fire that hangs over her and follows her: it drops when it strikes. Embers run up round her, so she sees that it
## is she who carries it.
func _carried(z: Dictionary, mat: int, q: float, left: float) -> void:
	var foot := _floor(z["x"], float(z["y"]) + Hazards.FEET)
	var fall := clampf(1.0 - left / HANG, 0.0, 1.0)
	var big: float = 1.35 if look(z)[2].get("big", false) else 1.0
	var high := lerpf(4.6, 0.2, fall * fall)
	var p := foot + Vector3(0.0, high, 0.0) + Vector3(sin(time * 3.1), 0.0, cos(time * 2.3)) * 0.12 * (1.0 - fall)
	_comet(p, Vector3(between(-0.05, 0.05), 1.0, -0.12).normalized(), (0.62 + 0.80 * q) * big, mat, 0.60 + 0.70 * fall)
	if left > TWINS.CARRY_LOCK and _beat("carry%d" % int(z["id"]), 0.028):
		var a := time * 9.0 + between(-0.3, 0.3)
		var at := foot + _way(a) * 0.62 + Vector3(0, between(0.05, 0.5), 0)
		craft.streak(at, _way(a + PI * 0.5) * 2.4 + Vector3(0, between(1.6, 3.4), 0), foot.y, between(0.05, 0.09), 0.11, between(0.45, 0.8), FIRE_THROWN, 0.8, -1.0, 1.4)

## Something falls: a comet of fire, a pillar of ice with its point down.
func _falling(z: Dictionary, mat: int, u: float) -> void:
	var foot := _floor(z["x"], float(z["y"]) + Hazards.FEET)
	var h := _chance(float(z["id"]))
	var from := Vector3(-2.2 + 3.2 * h, 9.0, -2.6)
	var p := foot + from * (1.0 - u * u)
	var k := float(z["r"]) / 62.0
	if mat == FIRE:
		_comet(p, from.normalized(), 0.85 * k, mat, 1.2)
		return
	var way := -from.normalized()
	for i in 3:                                       # one great crystal, two at its side
		var off := Vector3.ZERO if i == 0 else Vector3(0.22 * (1.0 if i == 1 else -1.0), 0.25, 0.1) * k
		_fly(p + off - way * (1.5 if i == 0 else 0.9) * k, way * (1.9 if i == 0 else 1.15) * k, (0.42 if i == 0 else 0.26) * k, ICE_BODY.lerp(ICE_PALE, 0.35 + 0.25 * i), h + i)
	if _beat("icefall%d" % int(z["id"]), 0.03):
		craft.streak(p - way * 0.5, from.normalized() * between(0.5, 2.0) + Vector3(between(-0.6, 0.6), 0, between(-0.6, 0.6)), foot.y, 0.05, 0.12, 0.4, ICE_PALE, 0.8, -4.0, 1.0)
		matter.puff(p - way * 0.8, 0.9 * k, 0.5, MIST, Vector3(0, 0.3, 0))

## A burning head with its flames streaming along `back`.
func _comet(p: Vector3, back: Vector3, s: float, mat: int, tail: float) -> void:
	var side := back.cross(Vector3(0, 0, 1)).normalized()
	var col := FIRE_COL if mat == FIRE else ICE_FIRE
	for i in 5:
		var f := float(i) - 2.0
		craft.jet(p + side * f * 0.10 * s - back * 0.35 * s, (back + side * f * 0.10 + Vector3(sin(time * 12.0 + i * 2.0), 0, 0) * 0.06) * (2.7 - 0.4 * absf(f)) * s * tail,
			(1.35 - 0.16 * absf(f)) * s, col, i * 3.0 + s, 1.0, 1.7)
	_shine(p, 1.05 * s, Color(3.4, 2.0, 0.85) if mat == FIRE else Color(1.4, 2.4, 3.2))
	_shine(p, 3.0 * s, Color(0.8, 0.24, 0.05) if mat == FIRE else Color(0.12, 0.35, 0.6))
	_lamp(p, LAMP[mat], 2.6 * s, 6.5)
	if _beat("soot%d" % int(p.x * 0.5), 0.05):
		matter.blast(p + back * 1.1 * s, 1.1 * s, 0.6, col, SMOKE, 0.7, back * 1.2 + Vector3(0, 0.4, 0), 0.8)

## A crystal in the air, this picture.
func _fly(p: Vector3, way: Vector3, wide: float, tone: Color, own: float) -> void:
	if _flies >= flying.instance_count:
		return
	var x := way.normalized()
	var z := x.cross(Vector3.UP)
	z = Vector3(0, 0, 1) if z.length() < 0.05 else z.normalized()
	var b := Basis(x, z.cross(x), z).rotated(x, own * 5.0)
	var c := tone.srgb_to_linear()
	flying.set_instance_transform(_flies, Transform3D(Basis(b.x * way.length(), b.y * wide, b.z * wide), p))
	flying.set_instance_color(_flies, Color(c.r, c.g, c.b, 1.0))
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
	match String(L[1]):
		"fall":
			_impact(z, mat, o)
		"burst":
			_blow(z, mat, o)
		"turn":
			if o.get("duo", false):
				_halves(z, func(at: Vector3, half: Vector2, own: Color) -> void: _keep(at, half, 0.0, own, 1.6, 0.8, float(z["id"])))
			else:
				trace(z, mat, 1.6, 0.8)
		"stand":
			trace(z, mat, 1.6, 0.8)
		"ray":
			_sound(mat, "cast")
			fx.rig.add_trauma(0.2)
			trace(z, mat, 2.4, 0.8)
		"none":
			_sound(mat, "cast")
			fx.rig.add_trauma(0.12)
			trace(z, mat, 1.2, 0.8)
	return true

func _sound(mat: int, what: String, loud: float = 0.7) -> void:
	if fx.crowd("bc_%d_%s" % [mat, what]) > 2:
		return
	var cues := {"cast": ["e_fire_cast", "e_ice_cast"], "big": ["e_fire_big", "e_ice_big"], "hit": ["e_fire_big", "e_ice_hit"]}
	fx.audio.play(cues[what][mat], loud)

## What fell strikes: the ground breaks, fire or splinters fly out of it, a crater stays.
func _impact(z: Dictionary, mat: int, o: Dictionary) -> void:
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	var r: float = float(z["r"]) / M
	var big: bool = o.get("big", false)
	_sound(mat, "big" if big else "hit")
	fx.rig.add_trauma(0.30 if big else 0.14)
	if not _seen(x, y, 1.0):
		return
	var foot := _floor(x, y)
	_crater(x, y, r, mat, 1.0 if big else 0.8)
	trace(z, mat, 3.4, 1.0)
	if mat == FIRE:
		_fireball(foot, r, 1.0)
		for i in craft.some(6):
			var a := i * 2.4 + between(0.0, 1.0)
			var p := _floor(x + cos(a) * r * M * 0.5 * sqrt((i + 0.3) / 6.0), y - sin(a) * r * M * 0.5 * sqrt((i + 0.3) / 6.0))
			var high := between(0.8, 1.7)
			_later(between(0.02, 0.16), func() -> void: matter.blaze_up(p, high * 1.3, high, between(0.6, 1.3), FIRE_COL))
	else:
		_ice_star(foot, r, x, y)

## The flash and the thrown fire of an explosion of radius r (metres).
func _fireball(foot: Vector3, r: float, k: float) -> void:
	var c := foot + Vector3(0, 0.4, 0)
	fx.flare(c + Vector3(0, 0.3, 0), Color(1.0, 0.92, 0.78), minf(1.4 + r * 0.7, 3.8))
	fx.flash(c + Vector3(0, 0.9, 0), LAMP[FIRE], 20.0 * k, minf(4.5 + r * 3.0, 15.0), 0.42)
	matter.blast(c, clampf(r * 2.3, 2.2, 6.5), 0.95, FIRE_COL, SMOKE, 1.5, Vector3(0, 0.9, 0), 0.78)
	for i in craft.some(5, k):
		var a := i * TAU / 5.0 + between(-0.4, 0.4)
		matter.blast(c + _way(a) * r * between(0.25, 0.55), clampf(r * between(0.8, 1.6), 1.0, 4.0), between(0.45, 0.9), FIRE_COL, SMOKE, between(0.8, 1.3), _way(a, 0.5) * between(1.2, 3.2), between(0.65, 0.9))
	for i in craft.some(int(11 + 3 * r), k):
		var v := _way(between(0.0, TAU), between(0.2, 1.05)) * (3.4 + r * 2.2) * between(0.6, 1.35)
		var wide := between(0.12, 0.30)
		var life := between(0.6, 1.1)
		if i % 2 == 0:
			craft.fume(c, v, foot.y, wide * 0.8, life * 1.6, FxSpells.SOOT_TRAIL, -13.0, 1.9)
		craft.streak(c, v, foot.y, wide, between(0.08, 0.13), life, FIRE_THROWN, 1.0, -13.0, 1.9)
	for i in craft.some(26, k):
		craft.streak(c, _way(between(0.0, TAU), between(0.1, 1.3)) * between(1.5, 4.0 + r * 1.8), foot.y, between(0.04, 0.10), between(0.03, 0.08), between(0.7, 1.8), FIRE_THROWN, 0.7, -10.0, 1.4)
	if fx.crowd("bc_dust") < 4:
		matter.ring(foot + Vector3(0, 0.05, 0), minf(r * 2.8, 9.0), 0.95, FxSpells.SOOT_RING)

## Splinters laid out like rays from where the ice struck; the spray, the breath of frost, and what stays lying.
func _ice_star(foot: Vector3, r: float, x: float, y: float) -> void:
	fx.flare(foot + Vector3(0, 0.4, 0), Color(0.80, 0.94, 1.0), minf(1.2 + r * 0.5, 3.0))
	fx.flash(foot + Vector3(0, 0.9, 0), LAMP[ICE], 14.0, minf(4.0 + r * 2.4, 12.0), 0.4)
	var many := craft.some(clampi(int(r * r * 20.0), 26, 120))
	for i in many:
		var u := sqrt((i + 0.6) / many)
		var a := i * 2.39996 + between(-0.25, 0.25)
		var great := i % 7 == 0
		var long := (0.35 + 0.65 * u) * (between(1.0, 1.7) if great else between(0.35, 0.85)) * minf(1.3, 0.6 + r * 0.3)
		var p := _floor(x + cos(a) * r * M * u * 0.95, y - sin(a) * r * M * u * 0.95)
		_shard(p, _way(a, deg_to_rad(lerpf(68.0, 30.0, u) + between(-9.0, 9.0))) * long, long * between(0.16, 0.28), 0.7 + 0.5 * u + between(0.0, 0.3), u * 0.09)
	_spray(foot + Vector3(0, 0.3, 0), foot.y, 22, 2.0 + r * 1.6)
	for i in craft.some(4):
		matter.puff(foot + _way(i * 1.57 + between(-0.4, 0.4)) * r * 0.5 + Vector3(0, 0.25, 0), between(1.2, 2.0), between(0.8, 1.2), MIST, _way(i * 1.57) * 1.4)
	for i in craft.some(7):
		var a := between(0.0, TAU)
		var far := r * between(0.4, 1.25) * M
		_drop(_floor(x + cos(a) * far, y - sin(a) * far), ICE_BODY.lerp(ICE_PALE, between(0.1, 0.6)), between(0.14, 0.34))

func _spray(p: Vector3, floor_y: float, n: int, fast: float) -> void:
	for i in craft.some(n):
		craft.streak(p, _way(between(0.0, TAU), between(0.15, 1.2)) * fast * between(0.4, 1.3), floor_y, between(0.03, 0.075), between(0.03, 0.07), between(0.4, 0.9), ICE_PALE, 1.0, -9.0, 1.6)

func _shard(foot: Vector3, way: Vector3, wide: float, life: float, delay: float = 0.0, crumble: float = 0.3, pale: float = -1.0) -> int:
	var at := craft.shards.next
	craft.shard(foot - Vector3(0, 0.06, 0), way, wide, ICE_BODY.lerp(ICE_PALE, pale if pale >= 0.0 else between(0.1, 0.7)), life, delay, 1.0, crumble)
	return at

## A splinter that leans a little away from `from` (world direction in the ground plane, metres).
func _splinter(foot: Vector3, long: float, lean: Vector2, life: float, delay: float = 0.0) -> void:
	var way := Vector3(lean.x + between(-0.3, 0.3), 1.0, lean.y + between(-0.3, 0.3)).normalized() * long
	_shard(foot, way, long * between(0.2, 0.32), life, delay)

## The broken ground round an impact: plates tip outwards, a few stones fly.
func _crater(x: float, y: float, r: float, mat: int, k: float) -> void:
	var wet := not _dry(x, y)
	fx.world.ripple(x, y, 1.0 if wet else 0.4)
	if wet:                                             # shallow water: it splashes, and the plates of the floor come up through it
		_splash(_floor(x, y), r)
	var n := craft.some(clampi(int(r * (4.0 if wet else 6.0)), 5, 15), k)
	for i in n:
		var a := (i + between(-0.3, 0.3)) * TAU / n
		var far := r * between(0.45, 0.8) * M
		var p := _floor(x + cos(a) * far, y - sin(a) * far)
		craft.slab(p + Vector3(0, 0.015, 0), a + between(-0.3, 0.3), between(0.55, 1.05) * minf(1.3, 0.55 + r * 0.35), between(0.35, 0.75), between(0.05, 0.16), between(1.1, 1.9), 0.0)
	if not wet and fx.crowd("bc_thud") < 4:
		matter.thud(_floor(x, y), r * 2.4, 0.7 if mat == FIRE else 0.5)

## Water thrown up in a crown.
func _splash(foot: Vector3, r: float) -> void:
	for i in craft.some(18):
		var a := i * TAU / 18.0 + between(-0.15, 0.15)
		craft.streak(foot + _way(a) * r * 0.35, _way(a, between(0.7, 1.25)) * between(2.5, 5.5), foot.y, between(0.05, 0.12), 0.09, between(0.5, 0.95), Color(0.66, 0.80, 0.86), 0.5, -13.0, 0.8, 0.0, 0.7)
	for i in craft.some(3):
		matter.puff(foot + _way(i * 2.1) * r * 0.3 + Vector3(0, 0.4, 0), between(1.2, 1.9), 0.7, Color(0.72, 0.82, 0.86, 0.22), Vector3(0, 1.6, 0))

## A blow that takes its whole shape at once: it runs through it within o.run seconds.
func _blow(z: Dictionary, mat: int, o: Dictionary) -> void:
	var big: bool = o.get("big", false)
	var duo: bool = o.get("duo", false)
	var lasts: bool = not z["hit_once"]
	_sound(mat, "big" if big else "cast", 0.8 if big else 0.55)
	if duo:
		_sound(ICE, "big", 0.8)
	fx.rig.add_trauma(0.34 if big else 0.12)
	trace(z, ICE if duo else mat, 2.8, 1.0)
	if duo:
		trace(z, FIRE, 2.2, 0.55)
	var S := _spots_of(z)
	if S.is_empty():
		return
	var run: float = o.get("run", 0.1)
	var from := Vector2(z["x"], float(z["y"]) + Hazards.FEET)
	var a0: float = z["angle"]
	var reach := maxf(1.0, float(z["r"]))
	var inner: float = z["inner"]
	var crowd := fx.crowd("bc_blow")
	var share := 1.0 if crowd < 2 else 0.6
	var c := _middle(z)
	fx.flash(_floor(c.x, c.y) + Vector3(0, 1.4, 0), LAMP[mat] if not duo else Color(0.85, 0.72, 1.0), 24.0 if big else 14.0, 14.0 if big else 9.0, 0.45)
	if big:
		fx.bend(_floor(from.x, from.y) + Vector3(0, 0.4, 0), reach / M, 0.6, 0.24)
	if big and z["shape"] == "circle":
		_crater(from.x, from.y, reach / M, mat, 1.0)
		fx.flare(_floor(from.x, from.y) + Vector3(0, 0.6, 0), Color(0.95, 0.95, 1.0), 4.0)
	var few := minf(1.0, 105.0 / S.size())              # so many tongues at once, spread over all of it
	for i in S.size():
		var s: Vector3 = S[i]
		var d := Vector2(s.x, s.y) - from
		var u := clampf((d.length() - inner) / maxf(1.0, reach - inner), 0.0, 1.0)
		if z["shape"] == "line":
			u = clampf(d.dot(Vector2(U.ldx(1.0, a0), U.ldy(1.0, a0))) / reach, 0.0, 1.0)
		var delay := u * run
		var foot := _floor(s.x, s.y)
		var fire := mat == FIRE
		if duo:
			fire = _chance(s.z * 91.0) < 0.45 if z["shape"] == "circle" else (i / 3) % 2 == 0
		if fire:
			if _chance(s.z * 53.0 + i) > few:
				continue
			_flame_leaps(foot, s.z, u, delay, float(o.get("tall", 1.0)) * lerpf(1.35, 1.0, few), share)
		else:
			var lean := d.normalized() * lerpf(0.25, 0.85, u) if z["shape"] != "line" else Vector2.ZERO
			_crystals(foot, s.z, lean, (float(z["active"]) if lasts else float(o.get("stay", 0.35))) + between(0.25, 0.8), delay, share)
	# the front of the blow throws embers or ice before it
	for i in craft.some(26 if big else 14, share):
		var s: Vector3 = S[craft._rng.randi() % S.size()]
		var foot := _floor(s.x, s.y)
		var d := (Vector2(s.x, s.y) - from).normalized()
		var v := Vector3(d.x, 0, d.y) * between(1.0, 5.0) + Vector3(between(-1, 1), between(2.0, 6.0), between(-1, 1))
		if mat == FIRE and not (duo and i % 2 == 0):
			craft.streak(foot + Vector3(0, 0.3, 0), v, foot.y, between(0.05, 0.14), between(0.06, 0.1), between(0.6, 1.4), FIRE_THROWN, 0.8, -9.0, 1.4, run * 0.5)
		else:
			craft.streak(foot + Vector3(0, 0.3, 0), v, foot.y, between(0.03, 0.08), 0.06, between(0.5, 1.0), ICE_PALE, 1.0, -10.0, 1.5, run * 0.5)
			if i % 4 == 0:
				_drop(foot, ICE_BODY.lerp(ICE_PALE, between(0.1, 0.6)), between(0.14, 0.34))

## The middle of what a block takes (world units).
static func _middle(z: Dictionary) -> Vector2:
	var p := Vector2(z["x"], float(z["y"]) + Hazards.FEET)
	if z["shape"] in ["cone", "line"]:
		var far := minf(float(z["r"]) * 0.55, 420.0)
		p += Vector2(U.ldx(far, z["angle"]), U.ldy(far, z["angle"]))
	return p

## One tongue of a closed fire: they stand close and at different heights, so they are one body.
func _flame_leaps(foot: Vector3, h: float, u: float, delay: float, tall: float, share: float) -> void:
	var high := (1.0 + 1.5 * h) * tall * lerpf(0.75, 1.15, sin(PI * clampf(u, 0.05, 0.95)))
	var wide := high * between(0.85, 1.15)
	var life := between(0.45, 0.8) + 0.25 * h
	_later(delay, func() -> void: matter.blaze_up(foot - Vector3(0, 0.08, 0), wide, high, life, FIRE_COL))
	if h > 0.80:
		_later(delay + 0.04, func() -> void: matter.blast(foot + Vector3(0, 0.5, 0), between(1.4, 2.4) * tall, between(0.6, 0.95), FIRE_COL, SMOKE, 1.1 * share, Vector3(0, 1.4, 0), 0.9))

## A tuft of crystals: now and then a great one among small ones.
func _crystals(foot: Vector3, h: float, lean: Vector2, life: float, delay: float, share: float) -> void:
	var great := h > 0.78
	var long := between(1.05, 1.7) if great else 0.30 + 0.65 * h
	_splinter(foot, long, lean, life, delay)
	if craft._rng.randf() < 0.75 * share:
		_splinter(foot + Vector3(between(-0.2, 0.2), 0, between(-0.2, 0.2)), long * between(0.35, 0.65), lean * 1.3, life * between(0.75, 1.0), delay + 0.02)
	if great and craft._rng.randf() < 0.6:
		_later(delay, func() -> void: matter.puff(foot + Vector3(0, 0.3, 0), between(1.0, 1.7), 0.9, MIST, Vector3(lean.x, 0.5, lean.y)))

# ---------------------------------------------------------------- what lasts

## A place that goes on burning or stays frozen.
func _stand(z: Dictionary, mat: int, o: Dictionary, since: float, act: float) -> void:
	var p := _place(z, mat)
	if p.is_empty():
		return
	var id := int(z["id"])
	var up := clampf(since / 0.2, 0.0, 1.0) * clampf((act - since) / 0.5, 0.0, 1.0)
	_lay(p[0], p[1], p[2], p[3], (0.55 + 0.1 * sin(time * 6.0 + id)) * up, 1.0, 0.75 * up, fmod(id * 0.618, 1.0))
	var S := _spots_of(z)
	var tall: float = o.get("tall", 1.0)
	var c := _middle(z)
	if mat == FIRE:
		var least := maxf(0.25, 1.0 - 34.0 / S.size())      # gaps: no bed of candles
		for i in S.size():
			var s: Vector3 = S[i]
			if s.z < least:
				continue
			var high := (0.65 + 1.45 * (s.z - least) / (1.0 - least)) * tall * up * (0.84 + 0.16 * sin(time * 3.1 + s.z * 90.0))
			if high > 0.06:
				matter.blaze(_floor(s.x, s.y) - Vector3(0, 0.06, 0), high * (0.85 + 0.7 * s.z), high, FIRE_COL, id * 3.0 + i, 0.92)
		_lamp(_floor(c.x, c.y) + Vector3(0, 0.9, 0), LAMP[FIRE], 1.6 * up * (0.9 + 0.1 * sin(time * 21.0 + id)), 5.5)
		if _beat("ember%d" % id, 0.09) and not S.is_empty():
			var s: Vector3 = S[craft._rng.randi() % S.size()]
			var f := _floor(s.x, s.y)
			craft.streak(f + Vector3(0, 0.3, 0), Vector3(between(-0.5, 0.5), between(1.2, 2.8), between(-0.4, 0.4)), f.y, between(0.04, 0.08), 0.07, between(0.6, 1.2), FIRE_THROWN, 0.6, -1.5, 1.0)
		if _beat("reek%d" % id, 0.4) and not S.is_empty():
			var s: Vector3 = S[craft._rng.randi() % S.size()]
			matter.puff(_floor(s.x, s.y) + Vector3(0, 1.0 * tall, 0), between(1.2, 1.8), 1.3, Color(0.06, 0.045, 0.04, 0.26), Vector3(0, 1.3, 0))
		return
	# ice: what the blow left standing stays (its crystals live as long as the block); a cold breath lies over it
	if since < 0.06 and _beat("grow%d" % id, 9.0) and not o.get("low", false):
		for s: Vector3 in S:
			_crystals(_floor(s.x, s.y), s.z * 0.8, Vector2.ZERO, act - 0.1 + between(-0.2, 0.2), between(0.0, 0.12), 0.8)
	if _beat("cold%d" % id, 0.22) and not S.is_empty():
		var s: Vector3 = S[craft._rng.randi() % S.size()]
		matter.puff(_floor(s.x, s.y) + Vector3(0, 0.25, 0), between(1.3, 2.0), 1.4, MIST, Vector3(between(-0.4, 0.4), 0.2, between(-0.3, 0.3)))
	if o.get("embers", false):                         # burning frost: cold flames between the crystals
		for i in range(0, S.size(), 2):
			var s: Vector3 = S[i]
			if s.z > 0.25:
				var high := (0.4 + 1.0 * s.z) * up * (0.82 + 0.18 * sin(time * 4.0 + s.z * 70.0))
				matter.blaze(_floor(s.x, s.y), high * 1.1, high, ICE_FIRE, id * 5.0 + i, 0.85)
	_lamp(_floor(c.x, c.y) + Vector3(0, 0.9, 0), LAMP[ICE], 1.1 * up, 5.5)

## A ring whose gap turns, burning, freezing or half of each. Fire is a closed wall that runs round; ice shoots up and
## breaks again where the ring has just been, so it runs round as a wave of crystals.
func _turn(z: Dictionary, mat: int, o: Dictionary, since: float, act: float) -> void:
	var x: float = z["x"]
	var y: float = float(z["y"]) + Hazards.FEET
	var R: float = z["r"]
	if not _seen(x, y, R / M):
		return
	var inner: float = z["inner"]
	var up := clampf(since / 0.15, 0.0, 1.0) * clampf((act - since) / 0.25, 0.0, 1.0)
	var gap := Hazards.gap_angle(z)
	var free: float = z["gap_w"]
	var id := int(z["id"])
	var duo: bool = o.get("duo", false)
	var whirl: bool = o.get("whirl", false)
	var seed := fmod(id * 0.618, 1.0)
	var at := _floor(x, y)
	var half := Vector2(R, R) / M
	if duo:
		_halves(z, func(p: Vector3, h: Vector2, own: Color) -> void: _lay(p, h, 0.0, own, 0.6 * up, 1.0, 0.0, seed))
	else:
		_lay(at, half, 0.0, Color(8.0 * mat + 1.0, inner / R, deg_to_rad(free * 0.5), deg_to_rad(fposmod(gap, 360.0))), 0.6 * up, 1.0, 0.0, seed)
	var mid := (inner + R) * 0.5
	var slots := int(TAU * mid / (0.50 * M))
	var spin := signf(float(z["spin"]))
	for i in slots:
		var a := gap + free * 0.5 + (i + 0.5) * (360.0 - free) / slots        # they turn with the gap
		var u := (i + 0.5) / slots
		var h := _chance(i * 3.3 + id)
		var fire := (u > 0.5) if duo else mat == FIRE            # shader and picture: ice before the gap, fire after it
		var ends := smoothstep(0.0, 0.05, minf(u, 1.0 - u))
		if fire:
			var rad := lerpf(inner, R, 0.30 + 0.40 * float(i % 2) + 0.2 * (h - 0.5))
			var px := x + U.ldx(rad, a)
			var py := y + U.ldy(rad, a)
			if not _seen(px, py):
				continue
			var high := (1.55 + 1.35 * h) * (0.5 + 0.5 * ends) * up * (0.85 + 0.15 * sin(time * 4.0 + i))
			var foot := _floor(px, py)
			matter.blaze(foot - Vector3(0, 0.08, 0), maxf(0.7, high * 0.95), high, FIRE_COL, id * 7.0 + i, 0.95, 0.4)
			if whirl and i % 3 == 0:                     # it is a whirl: tongues are drawn along the ring
				craft.jet(foot + Vector3(0, 0.35 + 0.8 * h, 0), _way(deg_to_rad(a - 90.0 * spin), 0.12) * between(1.5, 1.9) * up, 0.85, FIRE_COL, id + i * 3.0, 0.9, 1.8)
		else:
			# its place on the ground, not on the ring: a crystal does not slide
			var slot := int(floorf(fposmod(a, 360.0) / 360.0 * slots))
			if _beat("t%d_%d" % [id, slot], 0.42):
				var b := (slot + 0.5) * 360.0 / slots
				for k in 2:
					var rad := lerpf(inner, R, between(0.15, 0.85))
					var px := x + U.ldx(rad, b + between(-3.0, 3.0))
					var py := y + U.ldy(rad, b + between(-3.0, 3.0))
					if _seen(px, py):
						var out := Vector2(U.ldx(1.0, b - 90.0 * spin), U.ldy(1.0, b - 90.0 * spin)) * (0.7 if whirl else 0.25)
						_splinter(_floor(px, py), between(0.55, 1.45) if k == 0 else between(0.3, 0.7), out, between(0.45, 0.62), between(0.0, 0.05))
	if _beat("ring%d" % id, 0.06):
		var a := deg_to_rad(gap + free * 0.5 + between(0.02, 0.98) * (360.0 - free))
		var p := _floor(x + cos(a) * mid, y - sin(a) * mid) + Vector3(0, between(0.2, 0.9), 0)
		var v := _way(a - spin * PI * 0.5) * between(1.5, 4.0) + Vector3(0, between(0.8, 2.8), 0)
		if mat == FIRE:
			craft.streak(p, v, p.y - 0.5, between(0.05, 0.10), 0.09, between(0.6, 1.1), FIRE_THROWN, 0.7, -3.0, 1.2)
		else:
			craft.streak(p, v, p.y - 0.5, between(0.03, 0.07), 0.09, between(0.5, 0.9), ICE_PALE, 1.0, -5.0, 1.2)
			matter.puff(p, between(1.0, 1.6), 0.8, MIST, v * 0.4)
	_lamp(at + Vector3(0, 1.2, 0), LAMP[mat] if not duo else Color(0.9, 0.7, 0.95), 2.0 * up, 8.0)

# ---------------------------------------------------------------- beams

## Where a witch's hand is in the world.
func _hand(b: Dictionary, w: int) -> Vector3:
	var g := TWINS.hand(b, w)
	return U.fig3(g.x, g.y + Hazards.FEET, TWINS.hand_height(b, w)) + Vector3(0, sim.map.floor_h(g.x, g.y) / M, 0)

func _boss_of(z: Dictionary) -> Dictionary:
	return sim.bosses.by_hid(int(z["owner"]))

## Before the bond burns: fire and frost reach out for each other from the two hands.
func _beam_gathers(z: Dictionary, q: float) -> void:
	var b := _boss_of(z)
	if b.is_empty():
		return
	var p := [_hand(b, 0), _hand(b, 1)]
	var mid: Vector3 = (p[0] + p[1]) * 0.5
	for w in 2:
		var to: Vector3 = (p[w] as Vector3).lerp(mid, q * q)
		if q > 0.25:
			craft.jet(p[w], to - p[w], 0.35 + 0.4 * q, FIRE_COL if w == 0 else ICE_FIRE, w * 9.0, 0.5 + 0.5 * q, 2.0)
	_ground_beam(z, 0.15 + 0.4 * q * q, minf(1.0, 0.3 + q), 0.0)

## The strip of the bond on the ground: its fiery and its frozen half.
func _ground_beam(z: Dictionary, glow: float, spread: float, worn: float) -> void:
	var a := deg_to_rad(float(z["angle"]))
	var r: float = z["r"]
	for w in 2:
		var u := r * (0.25 + 0.5 * w)
		_lay(_floor(float(z["x"]) + cos(a) * u, float(z["y"]) + Hazards.FEET - sin(a) * u), Vector2(r * 0.25, float(z["width"]) * 0.5) / M, a + (PI if w == 1 else 0.0),
			Color(8.0 * w + 3.0, 0, 0, 0), glow, spread, worn, 0.3)

## The bond between them: fire streams from one hand, frost from the other, and where they meet it hisses. Below it
## the ground burns and freezes as it sweeps by.
func _beam(z: Dictionary, since: float, act: float) -> void:
	var b := _boss_of(z)
	if b.is_empty():
		return
	var up := clampf(since / 0.12, 0.0, 1.0) * clampf((act - since) / 0.2, 0.0, 1.0)
	var p := [_hand(b, 0), _hand(b, 1)]
	var meet: float = 0.5 + 0.10 * sin(time * 5.3) + 0.04 * sin(time * 17.0)
	var mid: Vector3 = (p[0] as Vector3).lerp(p[1], meet)
	for w in 2:
		var d: Vector3 = mid - p[w]
		var n := maxi(2, int(d.length() / 1.1))
		var side := d.normalized().cross(Vector3.UP).normalized()
		for i in n:
			var f := float(i) / n
			var sway := side * sin(time * 11.0 + i * 1.7 + w * 2.0) * 0.10 + Vector3.UP * cos(time * 9.0 + i * 2.1) * 0.10
			craft.jet((p[w] as Vector3) + d * f + sway, d / n * 2.1, (0.95 + 0.25 * sin(time * 13.0 + i)) * up, FIRE_COL if w == 0 else ICE_FIRE, i * 5.0 + w, up, 2.4)
		_shine(p[w], (1.1 + 0.15 * sin(time * 31.0)) * up, Color(3.0, 1.7, 0.7) if w == 0 else Color(1.2, 2.3, 3.0))
	if _beat("bond", 0.045):
		craft.strand(p[1], mid, 0.20, 0.30, Color(0.62, 0.85, 1.0), 0.10, 0.0, 1.0)
		var v := _way(between(0.0, TAU), between(-0.3, 1.2)) * between(2.0, 6.0)
		craft.streak(mid, v, mid.y - 1.6, between(0.05, 0.11), 0.07, between(0.4, 0.9), FIRE_THROWN if craft._rng.randf() < 0.5 else ICE_PALE, 1.0, -9.0, 1.2)
	if _beat("hiss", 0.13):
		matter.puff(mid, between(1.2, 1.9), 1.0, Color(0.85, 0.88, 0.95, 0.34), Vector3(between(-0.5, 0.5), 1.6, 0.0))
	_shine(mid, 1.9 * up, Color(2.2, 1.9, 2.3))
	_lamp(mid, Color(0.95, 0.78, 1.0), 3.0 * up, 8.0)
	_ground_beam(z, 0.85 * up, 1.0, 0.0)
	# where it has just been the ground answers
	if _beat("under", 0.05):
		var a := deg_to_rad(float(z["angle"]))
		for w in 2:
			var u := float(z["r"]) * (between(0.03, 0.5) + 0.5 * w)
			var foot := _floor(float(z["x"]) + cos(a) * u, float(z["y"]) + Hazards.FEET - sin(a) * u)
			if w == 0:
				var high := between(0.45, 1.0)
				matter.blaze_up(foot, high * 1.2, high, between(0.5, 0.9), FIRE_COL)
			else:
				_splinter(foot, between(0.4, 0.9), Vector2.ZERO, between(0.5, 0.9))

## A stream of fire or frost from a hand far over the field.
func _ray(z: Dictionary, mat: int, since: float, act: float) -> void:
	var b := _boss_of(z)
	var p := _place(z, mat)
	if b.is_empty() or p.is_empty():
		return
	var up := clampf(since / 0.12, 0.0, 1.0) * clampf((act - since) / 0.25, 0.0, 1.0)
	var id := int(z["id"])
	_lay(p[0], p[1], p[2], p[3], 0.95 * up, 1.0, 0.0, fmod(id * 0.618, 1.0))
	var a := deg_to_rad(float(z["angle"]))
	var hand := _hand(b, mat)
	var dir := _way(a)
	var land := 130.0                                    # it comes down from her hand and runs along the ground from here on
	var foot := _floor(float(z["x"]) + cos(a) * land, float(z["y"]) + Hazards.FEET - sin(a) * land) + Vector3(0, 0.35, 0)
	var col := FIRE_COL if mat == FIRE else ICE_FIRE
	var wide: float = float(z["width"]) / M
	for i in 3:
		var f := i / 3.0
		craft.jet(hand.lerp(foot, f), (foot - hand) * 0.62, (0.85 + 0.1 * sin(time * 17.0 + i)) * up, col, id + i * 4.0, up, 2.4)
	_shine(hand, 1.4 * up, Color(3.2, 1.8, 0.7) if mat == FIRE else Color(1.2, 2.4, 3.2))
	var c := _cut(z)
	var u := maxf(land, c.x)
	var i := 0
	while u < c.y:
		var g := _floor(float(z["x"]) + cos(a) * u, float(z["y"]) + Hazards.FEET - sin(a) * u)
		if _seen(g.x * M + U.WORLD_HALF, g.z * M + U.WORLD_HALF):
			var sway := sin(time * 10.0 + i * 1.9) * 0.08
			craft.jet(g + Vector3(0, 0.40 + sway, 0), dir * 2.3, (wide * 1.9 + 0.2 * sin(time * 15.0 + i)) * up, col, id + i * 7.0, up, 2.6)
			if mat == FIRE and i % 2 == 0:
				var h := _chance(i * 5.1 + id)
				matter.blaze(g - Vector3(0, 0.05, 0), 1.5, (1.1 + 1.1 * h) * up, FIRE_COL, id * 3.0 + i, 0.9)
		u += 1.05 * M
		i += 1
	for k in 2:
		if not _beat("ray%d_%d" % [id, k], 0.03):
			continue
		var at := between(maxf(land, c.x), c.y)
		var g := _floor(float(z["x"]) + cos(a) * at, float(z["y"]) + Hazards.FEET - sin(a) * at)
		if mat == ICE:
			var out := 1.0 if craft._rng.randf() < 0.5 else -1.0
			_splinter(g + Vector3(sin(a), 0, cos(a)) * out * wide * 0.4, between(0.45, 1.15), Vector2(sin(a), cos(a)) * out * 0.7, between(0.5, 0.95))
			craft.streak(g + Vector3(0, 0.4, 0), dir * between(4.0, 9.0) + Vector3(0, between(0.5, 2.5), 0), g.y, 0.05, 0.08, 0.5, ICE_PALE, 1.0, -7.0, 1.0)
		else:
			craft.streak(g + Vector3(0, 0.4, 0), dir * between(3.0, 8.0) + Vector3(between(-1, 1), between(1.0, 3.5), between(-1, 1)), g.y, between(0.05, 0.12), 0.08, between(0.5, 1.0), FIRE_THROWN, 0.9, -7.0, 1.0)
	if mat == ICE and _beat("rayline%d" % id, 0.05):
		var end := _floor(float(z["x"]) + cos(a) * c.y, float(z["y"]) + Hazards.FEET - sin(a) * c.y) + Vector3(0, 0.4, 0)
		craft.strand(hand, foot, 0.22, 0.12, Color(0.65, 0.88, 1.0), 0.08, 0.0, 1.0)
		craft.strand(foot, end, 0.26, 0.35, Color(0.65, 0.88, 1.0), 0.08, 0.0, 0.8)
	if mat == FIRE and _beat("raysmoke%d" % id, 0.09):
		var at := between(maxf(land, c.x), c.y)
		matter.puff(_floor(float(z["x"]) + cos(a) * at, float(z["y"]) + Hazards.FEET - sin(a) * at) + Vector3(0, 0.9, 0), between(1.3, 2.0), 1.1, Color(0.06, 0.045, 0.04, 0.28), dir * 1.5 + Vector3(0, 1.4, 0))
	_lamp(foot + dir * 3.0 + Vector3(0, 0.8, 0), LAMP[mat], 2.6 * up, 9.0)

# ---------------------------------------------------------------- the boss itself

func _boss(b: Dictionary) -> void:
	if (b["def"] as BossDef).id != "twins":
		return
	_walls_of(b)
	if b["dying"]:
		return
	_shots(b)
	if b["state"] == "windup":
		_gather(b, clampf(float(b["attack_age"]) / maxf(0.1, float(b["warning"])), 0.0, 1.0))
	if b["cage"] != null:
		_cage(b)
	if b["state"] == "enrage":
		_solstice(b)

## They draw their element out of the air into their hands.
func _gather(b: Dictionary, q: float) -> void:
	for w in 2:
		var p := _hand(b, w)
		if not _seen(TWINS.witch(b, w).x, TWINS.witch(b, w).y, 1.0):
			continue
		var beat := 1.0 + 0.12 * sin(time * 29.0 + w)
		_shine(p, (0.35 + 0.85 * q) * beat, Color(3.0, 1.6, 0.6) if w == 0 else Color(1.1, 2.2, 3.0))
		_shine(p, (1.0 + 2.0 * q) * beat, Color(0.6, 0.18, 0.04) if w == 0 else Color(0.08, 0.26, 0.5))
		_lamp(p, LAMP[w], 1.6 * q, 5.0)
		if _beat("hand%d" % w, lerpf(0.05, 0.022, q)):
			var off := _way(between(0.0, TAU), between(-0.9, 0.9)) * between(1.0, 1.9)
			var life := between(0.22, 0.34)
			craft.streak(p + off, -off / life, p.y - 6.0, between(0.04, 0.09), 0.10, life, FIRE_THROWN if w == 0 else ICE_PALE, 0.8, 0.0, 0.0)
		if w == 0:
			for i in 3:
				craft.jet(p - Vector3(0, 0.1, 0), Vector3(sin(time * 8.0 + i * 2.1) * 0.35, 0.7 + 0.5 * q, 0.0) * (0.5 + q), 0.35 + 0.45 * q, FIRE_COL, i * 11.0, 0.6 + 0.4 * q, 1.8)
		else:
			for i in 4:                                    # splinters of ice circle her staff
				var a := time * 5.0 + i * TAU / 4.0
				_fly(p + Vector3(cos(a), 0.25 * sin(a * 1.3), sin(a)) * (0.75 - 0.35 * q), Vector3(-sin(a), 0.5, cos(a)) * (0.25 + 0.3 * q), 0.10 + 0.05 * q, ICE_PALE, 0.2 + i * 0.2)

## Their shots: a small comet, a splinter of ice that flies point first.
func _shots(b: Dictionary) -> void:
	var S := sim.shots
	var balls: MultiMesh = fx.world.shots.multimesh
	for i in S.n:
		var f: int = S.fam[i]
		if f != Shots.FAM_FIRE and f != Shots.FAM_ICE:
			continue
		var gx := S.x[i]
		var gy := S.y[i] + Hero.CORE_H
		if not _seen(gx, gy):
			continue
		var p := U.fig3(gx, gy, Hero.CORE_H) + Vector3(0, sim.map.floor_h(gx, gy) / M, 0)
		var v := Vector3(S.vx[i], 0.0, S.vy[i]).normalized()
		if i < balls.visible_instance_count:                # the round light of every shot (WorldView) is only its core here
			balls.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * 0.5), p))
		if f == Shots.FAM_FIRE:
			for k in 2:
				craft.jet(p + v * 0.18, (-v + Vector3(0, 0.12 * sin(time * 12.0 + k * 3.0 + i), 0)) * (1.7 - 0.4 * k), 1.0 - 0.2 * k, FIRE_COL, i * 3.0 + k, 1.0, 1.6)
			_shine(p, 0.62, Color(3.0, 1.7, 0.7))
			if _beat("sf%d" % i, 0.06):
				craft.streak(p, -v * between(0.5, 2.0) + Vector3(0, between(0.0, 1.2), 0), p.y - 0.8, 0.05, 0.08, 0.6, FIRE_THROWN, 0.6, -4.0, 1.2)
		else:
			_fly(p - v * 0.75, v * 1.35, 0.27, ICE_PALE, 0.4)
			_fly(p - v * 0.85 + Vector3(0, 0.12, 0.08), v * 0.8, 0.17, ICE_BODY, 0.7)
			_shine(p, 0.42, Color(0.7, 1.5, 2.2))
			if _beat("si%d" % i, 0.05):
				craft.streak(p, -v * between(0.2, 1.0), p.y - 0.8, 0.035, 0.12, 0.4, ICE_PALE, 0.9, -3.0, 1.2)

## The walls of ice (b.walls): each crystal shoots up when the logic lets it stand and stays as long as it does.
func _walls_of(b: Dictionary) -> void:
	var there := {}
	for w in b["walls"]:
		var key := "%d:%d" % [int(b["hid"]), int(w["id"])]
		there[key] = true
		if not _walls.has(key):
			_walls[key] = {}
		var made: Dictionary = _walls[key]
		var P: PackedVector2Array = w["p"]
		if made.size() >= P.size():
			continue
		var early := float(b["clock"]) < float(w["start"])
		for i in P.size():
			if made.has(i):
				continue
			var x := P[i].x
			var y := P[i].y + Hazards.FEET
			if early:                                       # a thin line of frost shows where it will stand
				if float(w["start"]) - float(b["clock"]) < 0.55 and i % 4 == 0 and i + 4 < P.size() and _seen(x, y):
					var d := P[i + 4] - P[i]
					var q := 1.0 - (float(w["start"]) - float(b["clock"])) / 0.55
					_lay(_floor(x + d.x * 0.5, y + d.y * 0.5), Vector2(d.length() * 0.62, 11.0) / M, deg_to_rad(U.pdir(0, 0, d.x, d.y)), Color(11.0, 1.0, 0, 0), 0.25 + 0.6 * q, minf(1.0, 0.3 + q), 0.0, 0.1)
				continue
			if not TWINS.stands(b, w, i):
				continue
			made[i] = _crystal(x, y, _wall_dir(P, i), float(w["until"]) - float(b["clock"]), i)
	for key: String in _walls.keys():                       # one the fight took away early (she fell, they died) must not stay to be seen
		if not there.has(key) and key.begins_with("%d:" % int(b["hid"])):
			_fall_apart(_walls[key], 0.35)
			_walls.erase(key)

## The crystals of a wall break within these seconds.
func _fall_apart(made: Dictionary, within: float) -> void:
	for i in made:
		for at: int in made[i]:
			var c := craft.shards.mm.get_instance_custom_data(at)
			if c.r + c.g > time + within:
				craft.shards.mm.set_instance_custom_data(at, Color(c.r, time - c.r + within, c.b, within))

static func _wall_dir(P: PackedVector2Array, i: int) -> Vector2:
	var d := P[mini(i + 1, P.size() - 1)] - P[maxi(i - 1, 0)]
	return d.normalized() if d.length() > 0.1 else Vector2.RIGHT

## One crystal of a wall: a great column with smaller ones leaning out of its foot to both sides.
func _crystal(x: float, y: float, along: Vector2, life: float, i: int) -> Array:
	var out := []
	if not _seen(x, y, 1.0):
		return out
	var across := Vector2(-along.y, along.x)
	var off := across * between(-9.0, 9.0) + along * between(-6.0, 6.0)      # no two stand in line
	var foot := _floor(x + off.x, y + off.y)
	var roll := craft._rng.randf()
	var swell := 0.5 + 0.5 * sin(i * 0.83 + x * 0.011 + y * 0.017)           # the wall rises and sinks along its way
	var tall := lerpf(0.95, 2.05, swell) * between(0.72, 1.28)
	if roll < 0.22:                                     # here a low tuft, no column
		tall *= 0.45
	elif roll > 0.86:                                   # a great one, thick, leaning on its neighbours
		tall *= 1.4
	var lean := along * between(-0.6, 0.6) + across * between(-0.34, 0.34)
	out.append(_shard(foot, Vector3(lean.x, 1.0, lean.y).normalized() * tall, tall * between(0.18, 0.40), life, 0.0, 0.35, between(0.25, 1.0)))
	for s in 1 + craft._rng.randi() % 3:
		var a := between(0.0, TAU)
		var side := Vector2(cos(a), sin(a)) * between(0.3, 1.15)
		var long := maxf(0.35, tall * between(0.22, 0.72))
		out.append(_shard(foot + Vector3(side.x, 0, side.y) * between(0.08, 0.28), Vector3(side.x, 1.0, side.y).normalized() * long, long * between(0.20, 0.46), life * between(0.88, 1.0), between(0.0, 0.05), 0.35, between(0.1, 0.85)))
	_spray(foot + Vector3(0, 0.4, 0), foot.y, 3, 4.5)
	if i % 3 == 0:
		matter.puff(foot + Vector3(0, 0.4, 0), between(1.2, 1.9), 1.0, MIST, Vector3(across.x, 0.5, across.y) * between(-1.2, 1.2))
	if i % 5 == 0:
		fx.flash(foot + Vector3(0, 0.8, 0), LAMP[ICE], 6.0, 4.5, 0.3)
	if fx.crowd("bc_wall") == 0:
		fx.audio.play("e_ice_big", 0.5)
	return out

## Fire breaks a wall: its crystals burst into hundreds of splinters that lie there until the fight is over.
func shatter(e: Dictionary) -> void:
	var P: PackedVector2Array = e["points"]
	var b: Dictionary = sim.bosses.by_hid(int(e["hid"]))
	if not b.is_empty():
		for w in b["walls"]:
			var made: Dictionary = _walls.get("%d:%d" % [int(b["hid"]), int(w["id"])], {})
			for i in made:
				if w["gone"][i] == 1:
					for at: int in made[i]:
						var c := craft.shards.mm.get_instance_custom_data(at)
						if c.r + c.g > time + 0.1:
							craft.shards.mm.set_instance_custom_data(at, Color(c.r, time - c.r + 0.07, c.b, 0.07))
					made[i] = []
	fx.audio.play("e_ice_hit", 0.9)
	fx.rig.add_trauma(minf(0.3, 0.06 * P.size()))
	var many := craft.some(clampi(110 / maxi(1, P.size()), 8, 26))
	for q in P:
		var y := q.y + Hazards.FEET
		if not _seen(q.x, y):
			continue
		var foot := _floor(q.x, y)
		for i in many:
			var v := _way(between(0.0, TAU), between(0.1, 1.2)) * between(2.0, 8.5)
			var p := foot + Vector3(0, between(0.2, 1.6), 0)
			if i % 3 == 0:
				fx.abilities.bodies.sh.bit("shard", [Color(0.16, 0.36, 0.56), ICE_BODY, ICE_PALE], p, Basis(Vector3.UP, between(0.0, TAU)), Vector3.ONE * between(0.07, 0.2), between(0.5, 1.0),
					{"v": v, "g": -15.0, "axis": Vector3(between(-1, 1), between(-1, 1), 0.4).normalized(), "spin": between(6.0, 18.0), "floor": foot.y})
			else:
				craft.streak(p, v, foot.y, between(0.04, 0.11), 0.045, between(0.5, 1.0), ICE_PALE, 1.0, -14.0, 1.2)
		for i in 2:
			var a := between(0.0, TAU)
			var far := between(0.2, 1.3) * M
			_drop(_floor(q.x + cos(a) * far, y - sin(a) * far), ICE_BODY.lerp(ICE_PALE, between(0.1, 0.6)), between(0.15, 0.4))
		matter.puff(foot + Vector3(0, 0.7, 0), between(1.4, 2.2), 1.0, Color(0.85, 0.90, 0.96, 0.32), Vector3(0, 1.3, 0))
	var m := _floor(P[0].x, P[0].y + Hazards.FEET) + Vector3(0, 0.9, 0)
	fx.flash(m, Color(0.75, 0.9, 1.0), 12.0, 8.0, 0.3)

## The wall of the cauldron: one half burns, the other is ice, and the two halves go slowly round.
func _cage(b: Dictionary) -> void:
	var A: Dictionary = b["cage"]
	var rise := Bosses.cage_rise(b)
	if rise <= 0.0:
		return
	var r := Bosses.cage_radius(b)
	var x: float = A["x"]
	var y: float = A["y"]
	var busy := 0.80 if String(b["cast"]) != "" and b["state"] in ["windup", "active"] else 1.0
	var turn := 0.0 if A["lethal"] else fposmod(time * 4.0, 360.0)
	var at := _floor(x, y)
	var rim := 16.0
	var half := Vector2(r + rim, r + rim) / M
	_lay(at, half, 0.0, Color(1.0, (r - rim) / (r + rim), PI * 0.5, deg_to_rad(fposmod(turn - 90.0, 360.0))), 0.42 * rise, 1.0, 0.0, 0.4)
	_lay(at, half, 0.0, Color(9.0, (r - rim) / (r + rim), PI * 0.5, deg_to_rad(fposmod(turn + 90.0, 360.0))), 0.55 * rise, 1.0, 0.0, 0.4)
	var n := int(TAU * r / (0.52 * M))
	for i in n:
		var a := (i + 0.5) / n * 360.0
		var px := x + U.ldx(r, a)
		var py := y + U.ldy(r, a)
		if not _seen(px, py):
			continue
		var h := _chance(i * 3.7)
		if fposmod(a - turn, 360.0) < 180.0:
			var high := (1.0 + 0.9 * h) * rise * busy * (0.85 + 0.15 * sin(time * 3.4 + i * 1.7))
			matter.blaze(_floor(px, py) - Vector3(0, 0.08, 0), maxf(0.75, high), high, FIRE_COL, i * 3.0, 0.9, 0.3)
		elif rise > 0.4 and _beat("cage%d" % i, 1.5):
			var out := Vector2(U.ldx(1.0, a), U.ldy(1.0, a))
			_splinter(_floor(px, py), (0.95 + 0.85 * h) * busy, out * 0.35, 1.62, between(0.0, 0.12))
			_splinter(_floor(px + between(-9, 9), py + between(-9, 9)), 0.5 + 0.4 * h, out * -0.5, 1.55, between(0.0, 0.12))
	if _beat("cagefire", 0.05):
		var a := deg_to_rad(turn + between(0.0, 180.0))
		var p := _floor(x + cos(a) * r, y - sin(a) * r)
		craft.streak(p + Vector3(0, 0.6, 0), Vector3(between(-0.5, 0.5), between(1.2, 3.0), between(-0.5, 0.5)), p.y, between(0.04, 0.09), 0.07, between(0.6, 1.2), FIRE_THROWN, 0.6, -2.0, 1.0)

## Ewige Sonnenwende: from one side the field burns, from the other it freezes, and both close in on her until the sky
## itself falls.
func _solstice(b: Dictionary) -> void:
	var q := clampf(float(b["cast_t"]) / maxf(0.1, float(b["cast_len"])), 0.0, 1.0)
	if q < 0.9:
		_doomed = INF
	var ebb := clampf(1.0 - (time - _doomed) / 0.7, 0.0, 1.0)     # it has fallen: the two halves sink back
	if ebb <= 0.0:
		return
	var hx := sim.hero.x
	var hy := sim.hero.y
	var edge := lerpf(13.0, 0.8, q) * M
	for w in 2:
		var s := -1.0 if w == 0 else 1.0
		var half := (13.5 * M - edge) * 0.5
		if half > 10.0:
			_lay(_floor(hx + s * (edge + half), hy - 30.0), Vector2(half, 9.5 * M) / M, PI if w == 0 else 0.0, Color(8.0 * w + 3.0, 0, 0, 0), (0.5 + 0.4 * q) * ebb, 1.0, 0.35 * ebb, 0.2 + 0.5 * w)
		for i in 21:
			var h := _chance(i * 5.3 + w)
			var py := hy + (i / 20.0 - 0.55) * 17.0 * M
			var px := hx + s * (edge + (h - 0.3) * 0.9 * M)
			if w == 0:
				var high := (1.6 + 1.6 * h) * (0.6 + 0.7 * q) * ebb * (0.85 + 0.15 * sin(time * 4.0 + i))
				matter.blaze(_floor(px, py), high, high, FIRE_COL, i * 3.0, 1.0, 0.3)
				if i % 2 == 0:
					var back := px - between(0.8, 6.0) * M
					if _beat("sol%d" % i, 0.35) and _seen(back, py):
						matter.blaze_up(_floor(back, py), between(1.2, 2.2), between(1.0, 2.0), 0.8, FIRE_COL)
			elif _beat("sol_i%d" % i, 0.24):
				var great := craft._rng.randf()
				_splinter(_floor(px + between(-0.5, 0.5) * M, py + between(-0.4, 0.4) * M), lerpf(0.5, 2.6, great * great) * (0.7 + 0.5 * q), Vector2(between(-1.0, 0.1), between(-0.5, 0.5)), 1.6)
				if great < 0.7:
					var tuft := Vector2(px + between(0.4, 3.4) * M, py + between(-0.6, 0.6) * M)
					for k in 1 + craft._rng.randi() % 3:                # tufts with gaps between them, no rows
						_splinter(_floor(tuft.x + between(-0.3, 0.3) * M, tuft.y + between(-0.25, 0.25) * M), between(0.3, 1.5), Vector2(between(-0.7, 0.7), between(-0.6, 0.6)), 2.2)
	if ebb < 1.0:
		return
	# a sun and a moon draw together over her
	var her := _floor(hx, hy)
	for w in 2:
		var s := -1.0 if w == 0 else 1.0
		var p := her + Vector3(s * lerpf(4.2, 0.0, q * q), 5.4, -2.0)
		_comet(p, Vector3(s * 0.8, 0.6, -0.2).normalized(), 0.8 + 0.9 * q, FIRE if w == 0 else ICE, 0.7)

## The Vernichtungsangriff falls.
func doom(who: String) -> void:
	if who != "twins":
		return
	_doomed = time
	var hero := sim.hero
	var foot := _floor(hero.x, hero.y)
	fx.audio.play("e_fire_big", 1.0)
	fx.audio.play("e_ice_big", 1.0)
	fx.rig.add_trauma(1.0)
	fx.flare(foot + Vector3(0, 1.0, 0), Color(1.0, 0.98, 1.0), 9.0)
	_fireball(foot, 4.0, 1.0)
	_ice_star(foot, 5.0, hero.x, hero.y)
	_crater(hero.x, hero.y, 4.0, FIRE, 1.0)
	fx.bend(foot + Vector3(0, 0.5, 0), 9.0, 1.0, 0.4)
	for w in 2:
		_keep(foot, Vector2(6.5, 6.5), 0.0, Color(8.0 * w, 0, 0, 0), 2.4, 0.8, 0.3 + w)
