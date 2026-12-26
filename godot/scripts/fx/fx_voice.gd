class_name FxVoice
extends RefCounted
## How each element speaks, after the example of Path of Exile (user 25.12.2026; docs/Design/Faehigkeiten, VFX & Audio.md
## "Vorbild Path of Exile"): its blow, its small hit, the trail of what flies and what leaps out of its fields. The
## spells (fx_spells, fx_flight, fx_place, fx_near) are put together from these, so an element looks the same wherever it strikes.
## All lengths in metres; places are ground points of the game.

var fx: Fx
var sim: Sim
var craft: FxCraft
static var _lamp_time := -1.0
static var _lamps := 0

const LAMPS := 8                  # lights that things of hers carry at the same time
const HOT_WHITE := Color(1.0, 0.94, 0.82)
const FIRE_THROWN := Color(1.0, 0.52, 0.12)
const SOOT_TRAIL := Color(0.05, 0.035, 0.03, 0.42)
const SOOT_RING := Color(0.10, 0.075, 0.06, 0.42)
const BOLT_TONE := Color(0.36, 0.52, 1.0)
const FROST_MIST := Color(0.58, 0.78, 0.92, 0.20)
const GALE := Color(0.80, 0.95, 0.80)                    # the air of the wind, a breath of its green
const GOLD := Color(1.0, 0.74, 0.30)
const HOLY := Color(1.0, 0.90, 0.66)
const SOUL := Color(0.52, 0.24, 1.0)
const SOUL_FIRE := Color(0.46, 0.16, 0.95)
const GLOOM := Color(0.028, 0.010, 0.048, 0.62)          # smoke of the shadow
const STEEL := Color(0.80, 0.86, 1.0)
const STEEL_SPARK := Color(1.0, 0.66, 0.30)

func setup(kit: Fx) -> void:
	fx = kit
	sim = kit.sim
	craft = kit.craft

# ---------------------------------------------------------------- places

func _floor(x: float, y: float) -> Vector3:
	return U.to3(x, y, sim.map.surface_h(x, y))

## The place `far` metres from (x, y) in direction a (radians), on its own ground.
func _out(x: float, y: float, a: float, far: float) -> Vector3:
	return _floor(x + cos(a) * far * U.UNITS_PER_M, y - sin(a) * far * U.UNITS_PER_M)

static func _way(a: float, up: float = 0.0) -> Vector3:
	return Vector3(cos(a) * cos(up), sin(up), -sin(a) * cos(up))

func _dry(p: Vector3) -> bool:
	return sim.map.is_dry(p.x * U.UNITS_PER_M + U.WORLD_HALF, p.z * U.UNITS_PER_M + U.WORLD_HALF)

func _beat(st: Dictionary, key: String, every: float) -> bool:
	if fx.time < float(st.get(key, 0.0)):
		return false
	st[key] = fx.time + every
	return true

## A number 0..1 that belongs to a place and stays with it.
static func _chance(own: float) -> float:
	return fmod(absf(sin(own)) * 437.585, 1.0)

## No wall, tree or rock stands here.
func _free(p: Vector3) -> bool:
	return not sim.map.blocked(p.x * U.UNITS_PER_M + U.WORLD_HALF, p.z * U.UNITS_PER_M + U.WORLD_HALF, 6.0)

## Is this place in the picture? What the camera does not see costs a place in the stores of the fires.
func _in_picture(p: Vector3) -> bool:
	var her := _floor(sim.hero.x, sim.hero.y)
	return absf(p.x - her.x) < 12.5 and absf(p.z - her.z) < 9.5

## A place of a thing in the air: ground point and height in art pixels.
func _up(x: float, y: float, h_px: float) -> Vector3:
	return U.fig3(x, y, h_px) + Vector3(0, sim.map.floor_h(x, y) / U.UNITS_PER_M, 0)

func _px(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z) * U.UNITS_PER_M + Vector2(U.WORLD_HALF, U.WORLD_HALF)

## The way a thing flies: from its last two places, before that from its direction (degrees).
func _heading(st: Dictionary, p: Vector3, dir: float) -> Vector3:
	var f: Vector3 = st.get("f", _way(deg_to_rad(dir)))
	if st.has("p"):
		var d: Vector3 = p - (st["p"] as Vector3)
		if d.length() > 0.012 and d.length() < 3.0:
			f = f.lerp(d.normalized(), 0.55).normalized()
	st["p"] = p
	st["f"] = f
	return f

## A basis for a swirl that climbs against the way f: a cone of air with its tip ahead.
static func _lay(f: Vector3) -> Basis:
	var y := -f.normalized()
	var x := y.cross(Vector3.UP)
	x = Vector3(1, 0, 0) if x.length() < 0.05 else x.normalized()
	return Basis(x, y, x.cross(y))

## A rock of the world's stone that belongs to a thing.
func _boulder(st: Dictionary, key: String = "stone") -> MeshInstance3D:
	var own: Dictionary = st["own"]
	if not own.has(key):
		own[key] = craft.new_boulder()
	var n: MeshInstance3D = own[key]
	n.visible = true
	return n

## The tone of the world's own stone, for splinters and rubble.
func _stone(S: Dictionary) -> Color:
	var g := fx.matter.ground
	return Color(g.v, g.v, g.v).lerp(g, 0.5).lerp(S["body"], 0.18).darkened(0.12)

## The dust of the ground, paler and greyer than its stone.
func _dust(a: float) -> Color:
	var d := fx.matter.earth(a)
	var pale := (d.r + d.g + d.b) / 3.0
	return Color(lerpf(pale, d.r, 0.45), lerpf(pale, d.g, 0.40), lerpf(pale, d.b, 0.45), a)

## The veil of dust the wind drives before it: paler than the ground, so that its mass is seen.
func _veil() -> Color:
	return _dust(1.0).lerp(GALE, 0.38)

## The light a thing carries with it.
func _lamp(st: Dictionary, at: Vector3, col: Color, energy: float, reach: float) -> void:
	var own: Dictionary = st["own"]
	if not own.has("lamp"):
		var l := OmniLight3D.new()
		l.light_color = col
		l.omni_attenuation = 1.3
		l.shadow_enabled = false
		fx.add_child(l)
		own["lamp"] = l
	var lamp: OmniLight3D = own["lamp"]
	if fx.time != _lamp_time:
		_lamp_time = fx.time
		_lamps = 0
	_lamps += 1
	lamp.visible = energy > 0.02 and _lamps <= LAMPS
	lamp.position = at
	lamp.light_energy = energy
	lamp.omni_range = reach

func _node(st: Dictionary, key: String) -> MeshInstance3D:
	var own: Dictionary = st["own"]
	if not own.has(key):
		own[key] = fx.new_glow()
	var n: MeshInstance3D = own[key]
	n.visible = true
	return n

# ---------------------------------------------------------------- the blow of an element

## Something of the element strikes the ground at (x, y) with radius r. k: how much of it shows. The more strike at the
## same moment, the less each shows.
func blow(S: Dictionary, x: float, y: float, r: float, k: float = 1.0) -> void:
	var n := fx.crowd("blow")
	k *= 1.0 if n < 4 else (0.55 if n < 9 else 0.3)
	var foot := _floor(x, y)
	if not _in_picture(foot):
		return
	match int(S["el"]):
		0:
			_fire_blow(S, foot, r, k)
		1:
			_ice_blow(S, foot, r, k)
		2:
			_bolt_blow(S, foot, r, k)
		3:
			_wind_blow(S, foot, r, k)
		4:
			_earth_blow(S, foot, r, k)
		5:
			_light_blow(S, foot, r, k)
		6:
			_dark_blow(S, foot, r, k)
		_:
			_steel_blow(S, foot, r, k)

func _fire_blow(S: Dictionary, foot: Vector3, r: float, k: float) -> void:
	var c := foot + Vector3(0, 0.4, 0)
	var q := _px(foot)
	fx.flare(c, HOT_WHITE, clampf(0.5 + r * 0.5, 0.6, 2.2) * (0.5 + 0.5 * k))
	fx.flash(c + Vector3(0, 0.5, 0), Color(1.0, 0.52, 0.20), 15.0 * k, clampf(3.0 + r * 2.4, 3.5, 10.0), 0.34)
	fx.matter.blast(c + Vector3(0, 0.2, 0), clampf(r * 2.3, 1.2, 4.6), 0.7, S["main"], Fx.SOOT, 1.3, Vector3(0, 0.8, 0), 0.72)
	for i in craft.some(2, k):
		var a := craft.between(0.0, TAU)
		fx.matter.blast(c + _way(a) * r * 0.35, clampf(r * craft.between(0.9, 1.6), 0.8, 2.8), craft.between(0.35, 0.6), S["main"], Fx.SOOT, 1.0, _way(a, 0.4) * craft.between(1.2, 2.6), 0.75)
	for i in craft.some(int(7.0 + 6.0 * r), k):
		var v := _way(craft.between(0.0, TAU), craft.between(0.15, 1.2)) * craft.between(1.8, 3.4 + r * 2.0)
		craft.streak(c, v, foot.y, craft.between(0.05, 0.20), craft.between(0.05, 0.11), craft.between(0.5, 1.2), FIRE_THROWN, 0.85, -12.0, 1.6)
	if _dry(foot):
		for i in craft.some(2, k):
			var p := _out(q.x, q.y, craft.between(0.0, TAU), r * craft.between(0.0, 0.45))
			var high := craft.between(0.6, 1.15)
			fx.matter.blaze_up(p, high * 1.2, high, craft.between(0.5, 1.0), S["main"])
	fx.abilities.ground(S, q.x, q.y, minf(r * 1.9, 5.0), 0.8)

func _ice_blow(S: Dictionary, foot: Vector3, r: float, k: float) -> void:
	var q := _px(foot)
	var body: Color = S["body"]
	fx.flash(foot + Vector3(0, 0.6, 0), Color(0.55, 0.82, 1.0), 9.0 * k, clampf(2.5 + r * 2.0, 3.0, 9.0), 0.3)
	var many := craft.some(int(6.0 + 7.0 * r), k)
	for i in many:
		var u := sqrt((i + 0.4) / many)
		var a := i * 2.39996 + craft.between(-0.3, 0.3)
		var long := craft.between(0.32, 0.72) * clampf(0.75 + r * 0.35, 0.8, 1.7) * (1.45 if i % 5 == 0 else 1.0)
		craft.shard(_out(q.x, q.y, a, r * u * 0.8) - Vector3(0, 0.05, 0), _way(a, deg_to_rad(lerpf(72.0, 26.0, u) + craft.between(-8.0, 8.0))) * long, long * craft.between(0.16, 0.28),
			body.lerp(S["light"], craft.between(0.0, 0.45)), craft.between(0.35, 0.65), u * 0.06, 1.0, 0.3)
	for i in craft.some(8, k):
		craft.streak(foot + Vector3(0, 0.25, 0), _way(craft.between(0.0, TAU), craft.between(0.1, 0.9)) * craft.between(2.0, 5.0), foot.y, craft.between(0.03, 0.06), 0.05, craft.between(0.3, 0.6),
			Color(0.55, 0.85, 1.0), 1.0, -9.0, 2.0)
	for i in craft.some(2, k):
		var a := craft.between(0.0, TAU)
		fx.matter.puff(foot + Vector3(0, 0.2, 0) + _way(a) * r * 0.4, craft.between(0.9, 1.4) + r * 0.4, craft.between(0.6, 0.9), FROST_MIST, _way(a) * craft.between(0.4, 1.2))
	if r > 0.5 and _dry(foot):
		fx.mark(q.x, q.y, minf(r * 1.9, 5.0), 0.5, 0.0, 0.4, 1.3, S["light"], "rime", 1.6)

func _bolt_blow(S: Dictionary, foot: Vector3, r: float, k: float) -> void:
	var q := _px(foot)
	var c := foot + Vector3(0, 0.45, 0)
	fx.flare(c, Color(0.80, 0.88, 1.0), clampf(0.5 + r * 0.4, 0.55, 1.6) * (0.5 + 0.5 * k))
	fx.flash(c + Vector3(0, 0.3, 0), BOLT_TONE, 11.0 * k, clampf(3.0 + r * 2.0, 3.5, 9.0), 0.24)
	var a := craft.between(0.0, TAU)
	var many := craft.some(int(4.0 + 2.0 * r), k)
	for i in many:
		craft.earth_bolt(foot + Vector3(0, 0.06, 0), a + i * TAU / many + craft.between(-0.35, 0.35), r * craft.between(0.75, 1.25) + 0.25, BOLT_TONE, craft.between(0.0, 0.10), 0.17)
	for i in craft.some(3, k):
		craft.crawl(foot, 0.35, 1.0, BOLT_TONE, i * 0.05, 0.9)
	for i in craft.some(int(6.0 + 3.0 * r), k):
		craft.streak(c, _way(craft.between(0.0, TAU), craft.between(0.0, 1.1)) * craft.between(2.5, 7.0), foot.y, craft.between(0.03, 0.06), 0.045, craft.between(0.25, 0.6), Color(0.55, 0.72, 1.0), 1.0, -14.0, 1.2)
	if r > 0.5 and _dry(foot):
		fx.mark(q.x, q.y, clampf(r * 1.6, 1.0, 4.0), 1.0, 0.36, 0.3, 1.2, BOLT_TONE, "cracks", 0.8)

func _wind_blow(S: Dictionary, foot: Vector3, r: float, k: float) -> void:
	var q := _px(foot)
	var way := 1.0 if craft.between(0.0, 1.0) < 0.5 else -1.0
	var from := craft.between(0.0, TAU)       # torn sheets of air that whirl outwards one after the other, never a ring
	for i in 3:
		craft.sweep(foot + Vector3(0, 0.10 + 0.12 * i, 0), r * 0.25, r * (1.2 - 0.17 * i), 0.36 + 0.06 * i, GALE, (0.8 - 0.12 * i) * k, {"inner": maxf(0.30, 1.0 - 0.9 / r), "turns": 1.8 * way,
			"arc": 0.30 - 0.05 * i, "from": from + i * 2.3, "sweep": 2.4 * way, "cover": 0.4, "high": 0.22 * i * r, "delay": 0.03 * i})
	for i in craft.some(int(6.0 + 3.0 * r), k):
		craft.streak(foot + Vector3(0, craft.between(0.15, 0.6), 0), _way(craft.between(0.0, TAU), craft.between(0.0, 0.5)) * craft.between(3.0, 7.0), foot.y, craft.between(0.025, 0.05), 0.09, craft.between(0.25, 0.45), GALE, 0.5, -1.0, 3.5, 0.0, 0.6)
	for i in craft.some(3, k):
		var a := craft.between(0.0, TAU)
		fx.matter.puff(foot + Vector3(0, 0.2, 0) + _way(a) * r * 0.5, craft.between(0.9, 1.5), craft.between(0.5, 0.8), _dust(0.34), _way(a, 0.3) * craft.between(1.4, 2.8))
	fx.world.ripple(q.x, q.y, 0.6)

func _earth_blow(S: Dictionary, foot: Vector3, r: float, k: float) -> void:
	var q := _px(foot)
	var dry := _dry(foot)
	var turn := craft.between(0.0, TAU)
	if dry:
		var many := craft.some(int(3.0 + 2.6 * r), k)
		for i in many:
			var a := turn + i * TAU / many + craft.between(-0.3, 0.3)
			craft.slab(_out(q.x, q.y, a, r * craft.between(0.35, 0.75)) + Vector3(0, 0.015, 0), a, clampf(r * 0.7, 0.4, 1.3) * craft.between(0.75, 1.25), craft.between(0.35, 0.75), craft.between(0.05, 0.16), craft.between(0.45, 0.8))
	else:
		fx.burst("spray", foot, 0.6)
	_rubble(S, foot, r, int(5.0 + 4.0 * r), k)
	fx.matter.ring(foot + Vector3(0, 0.05, 0), minf(r * 2.4, 7.0), 0.7, _dust(0.42 * k))
	for i in craft.some(2, k):
		fx.matter.puff(foot + Vector3(craft.between(-0.3, 0.3) * r, 0.25, craft.between(-0.3, 0.3) * r), craft.between(1.0, 1.5) + r * 0.3, craft.between(0.6, 0.9), _dust(0.46), Vector3(craft.between(-0.4, 0.4), craft.between(0.7, 1.4), 0))
	if r > 0.5 and dry:
		fx.mark(q.x, q.y, minf(r * 1.9, 5.5), 0.0, 0.40, 0.2, 1.6, S["body"])
	fx.world.ripple(q.x, q.y, 0.5)

## Pieces of broken rock that fly up and come to lie.
func _rubble(S: Dictionary, at: Vector3, r: float, n: int, k: float = 1.0, hard: float = 1.0) -> void:
	var fly: int = fx.abilities.bodies.sh.flying()
	if fly > 170 or not _in_picture(at):      # among so many pieces nobody sees one more, and each costs time
		return
	var stone := _stone(S)
	for i in craft.some(n, k * (1.0 if fly < 80 else 0.5)):
		var a := craft.between(0.0, TAU)
		fx.abilities.bodies.sh.bit("rock", [stone.darkened(0.7), stone.darkened(0.35), stone.lightened(0.05)], at + _way(a) * r * craft.between(0.0, 0.6) + Vector3(0, 0.15, 0), Basis(Vector3.UP, a),
			Vector3.ONE * craft.between(0.06, 0.18), craft.between(0.55, 0.95), {"v": _way(a, craft.between(0.6, 1.35)) * craft.between(2.4, 5.2) * hard, "g": -15.0,
			"axis": Vector3(craft.between(-1, 1), craft.between(-1, 1), 0.4).normalized(), "spin": craft.between(6.0, 15.0), "floor": at.y - 0.1})

func _light_blow(S: Dictionary, foot: Vector3, r: float, k: float) -> void:
	var c := foot + Vector3(0, 0.12, 0)
	fx.flare(c + Vector3(0, 0.3, 0), HOLY, clampf(0.45 + r * 0.4, 0.5, 1.7) * (0.5 + 0.5 * k))
	fx.flash(c + Vector3(0, 0.7, 0), HOLY, 11.0 * k, clampf(3.0 + r * 2.0, 3.5, 10.0), 0.34)
	craft.shaft(foot, Vector3(0, 3.4 + r * 0.8, 0), clampf(r * 0.7, 0.35, 1.6), GOLD, 0.45, 0.0, 1.25, 0.0, 0.75, 0.04)
	var a := craft.between(0.0, TAU)
	var many := craft.some(int(5.0 + 2.0 * r), k)
	for i in many:           # the rays of a star over the ground
		craft.shaft(c, _way(a + i * TAU / many + craft.between(-0.22, 0.22), 0.04) * r * craft.between(0.8, 1.6), clampf(r * 0.28, 0.14, 0.5), GOLD, craft.between(0.22, 0.38), craft.between(0.0, 0.03), 0.3, 0.0, 0.85)
	for i in craft.some(int(6.0 + 3.0 * r), k):
		craft.streak(c, _way(craft.between(0.0, TAU), craft.between(0.2, 1.4)) * craft.between(0.8, 3.0), foot.y, craft.between(0.03, 0.06), 0.09, craft.between(0.5, 1.1), GOLD, 1.0, 0.8, 1.6)

func _dark_blow(S: Dictionary, foot: Vector3, r: float, k: float) -> void:
	var q := _px(foot)
	var c := foot + Vector3(0, 0.4, 0)
	fx.flash(c + Vector3(0, 0.4, 0), SOUL, 10.0 * k, clampf(3.0 + r * 2.0, 3.5, 9.0), 0.36)
	fx.matter.blast(c, clampf(r * 2.2, 1.1, 4.4), 0.8, SOUL_FIRE, GLOOM, 1.2, Vector3(0, 0.6, 0), 0.9)
	for i in craft.some(2, k):
		var a := craft.between(0.0, TAU)
		fx.matter.puff(foot + Vector3(0, 0.25, 0) + _way(a) * r * 0.5, craft.between(1.0, 1.5) + r * 0.4, craft.between(0.7, 1.1), GLOOM, _way(a, 0.5) * craft.between(0.5, 1.3))
	var turn := craft.between(0.0, TAU)
	var many := craft.some(int(4.0 + 2.0 * r), k)
	for i in many:                                  # threads that whip out and curl
		var a := turn + i * TAU / many + craft.between(-0.4, 0.4)
		craft.wisp(c - Vector3(0, 0.2, 0), c + _way(a, craft.between(0.0, 0.7)) * (0.4 + r * craft.between(0.7, 1.3)), 0.16, 0.22 + r * 0.10, SOUL, craft.between(0.35, 0.6), craft.between(0.0, 0.08), 0.95, 0.8)
	for i in craft.some(int(5.0 + 3.0 * r), k):
		craft.streak(c, _way(craft.between(0.0, TAU), craft.between(0.0, 1.0)) * craft.between(1.5, 4.0), foot.y, craft.between(0.035, 0.07), 0.08, craft.between(0.4, 0.8), SOUL, 0.35, -2.0, 2.2)
	if r > 0.5 and _dry(foot):
		fx.mark(q.x, q.y, minf(r * 1.9, 5.0), 0.0, 0.5, 0.3, 1.4, S["body"])

func _steel_blow(_S: Dictionary, foot: Vector3, r: float, k: float) -> void:
	var c := foot + Vector3(0, 0.35, 0)
	fx.flash(c + Vector3(0, 0.3, 0), Color(1.0, 0.86, 0.66), 6.0 * k, clampf(2.5 + r, 3.0, 6.0), 0.16)
	craft.sweep(c, r * 0.5, r * 1.05, 0.2, STEEL, 0.8 * k, {"inner": 0.66, "turns": 2.0, "arc": 0.55, "from": craft.between(0.0, TAU), "sweep": 1.6, "cover": 0.25})
	for i in craft.some(int(9.0 + 3.0 * r), k):
		craft.streak(c, _way(craft.between(0.0, TAU), craft.between(0.0, 1.1)) * craft.between(3.0, 7.0), foot.y, craft.between(0.03, 0.055), 0.05, craft.between(0.25, 0.6), STEEL_SPARK, 1.0, -14.0, 1.4)
	fx.matter.puff(foot + Vector3(0, 0.15, 0), 0.9 + r * 0.4, 0.5, _dust(0.28), Vector3(0, 0.5, 0))

# ---------------------------------------------------------------- the small hit, the trail

## A thing of the element strikes one enemy at height p, on its way f.
func hit(S: Dictionary, p: Vector3, f: Vector3) -> void:
	var n := fx.crowd("hit")
	var k := 1.0 if n < 4 else (0.5 if n < 10 else 0.25)
	var floor_y := p.y - 0.5
	var tone: Color = [FIRE_THROWN, Color(0.55, 0.85, 1.0), Color(0.55, 0.72, 1.0), GALE, _stone(S), GOLD, SOUL, STEEL_SPARK][int(S["el"])]
	for i in craft.some(7, k):
		craft.streak(p, (f + Vector3(craft.between(-0.7, 0.7), craft.between(-0.3, 0.8), craft.between(-0.7, 0.7))) * craft.between(1.8, 5.0), floor_y, craft.between(0.035, 0.08), 0.06, craft.between(0.25, 0.6), tone,
			0.9 if int(S["el"]) != 4 else 0.0, -11.0, 1.8)
	if n > 8:
		return
	match int(S["el"]):
		0:
			fx.matter.blast(p, 1.1, 0.4, S["main"], Fx.SOOT, 1.0, f * 0.8, 0.6)
		1:
			for i in craft.some(4, k):
				var long := craft.between(0.25, 0.5)
				craft.shard(p, (f + Vector3(craft.between(-0.8, 0.8), craft.between(-0.4, 0.8), craft.between(-0.8, 0.8))).normalized() * long, long * 0.24, (S["body"] as Color).lerp(S["light"], 0.3), craft.between(0.18, 0.32), 0.0, 1.0, 0.2)
			fx.matter.puff(p, 0.9, 0.5, FROST_MIST, f * 0.8)
		2:
			for i in 2:
				craft.crawl(p - Vector3(0, 0.5, 0), 0.32, 1.0, BOLT_TONE, i * 0.05, 1.0)
		3:
			craft.sweep(p, 0.25, 0.75, 0.24, GALE, 0.75, {"inner": 0.3, "turns": 2.4, "arc": 0.36, "from": craft.between(0.0, TAU), "sweep": 2.4, "cover": 0.35})
		4:
			_rubble(S, p, 0.2, 3, k, 0.8)
			fx.matter.puff(p, 0.9, 0.5, _dust(0.42), f * 0.8)
		5:
			for i in 4:
				craft.shaft(p, _way(i * TAU / 4.0 + 0.4, 0.3) * craft.between(0.4, 0.75), 0.16, GOLD, 0.2, 0.0, 0.2, 0.0, 0.9)
		6:
			fx.matter.blast(p, 1.0, 0.5, SOUL_FIRE, GLOOM, 1.0, f * 0.6, 0.85)
			craft.wisp(p, p + (f + Vector3(0, 0.5, 0)) * 0.8, 0.12, 0.2, SOUL, 0.35, 0.0, 0.9, 0.8)

## What flies leaves its element in the air behind it. p: where it is, f: its way, s: its size.
func trail(S: Dictionary, st: Dictionary, p: Vector3, f: Vector3, s: float = 1.0) -> void:
	var fl := p.y - 0.8
	var side := Vector3(-f.z, 0.0, f.x)
	match int(S["el"]):
		0:
			if _beat(st, "ember", 0.03):
				craft.streak(p, -f * craft.between(0.4, 2.0) + side * craft.between(-1.0, 1.0) + Vector3(0, craft.between(0.0, 1.4), 0), fl, craft.between(0.04, 0.08) * s, 0.09, craft.between(0.4, 0.8), FIRE_THROWN, 0.6, -5.0, 1.5)
			if _beat(st, "soot", 0.07):
				fx.matter.blast(p - f * 0.4 * s, 0.9 * s, 0.5, S["main"], Fx.SOOT, 0.8, -f * 0.5 + Vector3(0, 0.5, 0), 0.75)
		1:
			if _beat(st, "ember", 0.035):
				craft.streak(p, -f * craft.between(0.3, 1.6) + side * craft.between(-0.8, 0.8) + Vector3(0, craft.between(-0.2, 0.7), 0), fl, craft.between(0.03, 0.055), 0.07, craft.between(0.3, 0.6), Color(0.6, 0.88, 1.0), 1.0, -3.0, 1.5)
			if _beat(st, "soot", 0.08):
				fx.matter.puff(p - f * 0.3 * s, craft.between(0.6, 0.9) * s, 0.55, FROST_MIST, -f * 0.4)
		2:
			if _beat(st, "ember", 0.05):
				craft.stroke(p, p - f * craft.between(0.7, 1.4) * s + side * craft.between(-0.4, 0.4), 0.2 * s, BOLT_TONE, 0.12, 0.0, 1, 2, 0.4)
		3:
			if _beat(st, "ember", 0.045):
				craft.streak(p + side * craft.between(-0.3, 0.3) * s, -f * craft.between(0.2, 1.0) + Vector3(0, craft.between(-0.1, 0.4), 0), fl, 0.035, 0.16, craft.between(0.25, 0.4), GALE, 0.4, 0.0, 1.0, 0.0, 0.6)
			if _beat(st, "soot", 0.09):
				var g := _px(p)
				fx.matter.puff(_floor(g.x, g.y) + Vector3(0, 0.15, 0), craft.between(0.7, 1.1) * s, 0.6, _dust(0.32), -f * 0.6 + Vector3(0, 0.4, 0))
		4:
			if _beat(st, "ember", 0.09):
				_rubble(S, p - Vector3(0, 0.2, 0), 0.15, 1, 1.0, 0.45)
			if _beat(st, "soot", 0.11):
				fx.matter.puff(p - f * 0.3 * s, craft.between(0.8, 1.2) * s, 0.7, _dust(0.42), -f * 0.5 + Vector3(0, 0.4, 0))
		5:
			if _beat(st, "ember", 0.03):
				craft.streak(p + Vector3(craft.between(-0.12, 0.12), craft.between(-0.12, 0.12), 0) * s, -f * craft.between(0.1, 0.8) + Vector3(0, craft.between(-0.3, 0.5), 0), fl, craft.between(0.03, 0.06), 0.12, craft.between(0.4, 0.9), GOLD, 1.0, -0.6, 1.2)
			if _beat(st, "soot", 0.06):
				craft.wisp(p, p - f * craft.between(0.6, 1.2) * s, 0.22 * s, 0.10, GOLD, 0.3, 0.0, 0.7, 0.9)
		6:
			if _beat(st, "ember", 0.06):
				craft.wisp(p - f * 0.1, p - f * craft.between(0.8, 1.7) * s + side * craft.between(-0.4, 0.4), 0.15 * s, 0.24, SOUL, 0.36, 0.0, 0.9, 0.8)
			if _beat(st, "soot", 0.055):
				fx.matter.puff(p - f * 0.3 * s, craft.between(0.8, 1.2) * s, 0.7, GLOOM, -f * 0.4 + Vector3(0, 0.3, 0))
		_:
			if _beat(st, "ember", 0.05):
				craft.streak(p, -f * craft.between(0.1, 0.8) + side * craft.between(-0.4, 0.4), fl, 0.03, 0.08, craft.between(0.2, 0.4), STEEL_SPARK, 1.0, -4.0, 1.5)

## What a field of an element lets leap up at a place of it: fire flames, ice splinters, lightning runs over the ground.
func leap(S: Dictionary, x: float, y: float) -> void:
	var p := _floor(x, y)
	match int(S["el"]):
		0:
			var high := craft.between(0.6, 1.1)
			fx.matter.blaze_up(p, high * 1.15, high, craft.between(0.4, 0.7), S["main"])
		1:
			for i in 2:
				var long := craft.between(0.35, 0.8)
				craft.shard(p - Vector3(0, 0.05, 0), Vector3(craft.between(-0.6, 0.6), 1.0, craft.between(-0.6, 0.6)).normalized() * long, long * craft.between(0.2, 0.3),
					(S["body"] as Color).lerp(S["light"], craft.between(0.0, 0.4)), craft.between(0.5, 0.9))
		2:
			craft.earth_bolt(p + Vector3(0, 0.06, 0), craft.between(0.0, TAU), craft.between(0.5, 1.3), BOLT_TONE, craft.between(0.0, 0.1), 0.14)
			craft.crawl(p, 0.4, 0.5, BOLT_TONE, craft.between(0.0, 0.12), 0.8)
		_:
			fx.burst(S["grain"], p + Vector3(0, 0.1, 0), 0.3)

## The ground a fireball leaves burning: a few broad fires of very different height that keep their places, embers that go
## up from them, a dark stain below and one warm light over it.
func burning_ground(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var x: float = t["x"]
	var y: float = t["y"]
	var r := float(t["r"]) / U.UNITS_PER_M
	var k: float = clampf(t.get("k", 1.0), 0.0, 1.0)
	var id := float(t.get("id", 0))
	if not _in_picture(_floor(x, y)):
		return
	var low: bool = t.get("low", false)            # a spot of the rune Spur: embers with a low flame, many of them lie in a row
	var many := fx.busy and r < 2.6               # with several runes in one ability every impact leaves such a place
	var n := 2 if low else clampi(int(r * r * 0.8), 3, 4 if many else 11)
	for i in n:
		var h := _chance(id * 1.7 + i * 23.1)
		var p := _out(x, y, i * 2.39996 + id, r * sqrt((i + 0.4) / n) * 0.92)
		var high := float(0.6 if low else [1.9, 1.3, 0.95, 0.7, 0.6, 1.5, 0.8, 1.1, 0.65, 1.3, 0.75][i]) * (0.85 + 0.3 * h) * (0.85 + 0.15 * sin(fx.time * 5.0 + i * 1.9)) * clampf(r * 0.55, 1.0, 1.75) * k * (0.6 + 0.5 * h if low or many else 1.0)
		fx.matter.blaze(p, high * lerpf(1.3, 0.9, h), high, S["main"], id * 3.0 + i * 5.0, 0.95)
	if _beat(st, "embers", 0.12 if r < 2.0 else 0.05) and k > 0.4:
		var p := _out(x, y, craft.between(0.0, TAU), r * sqrt(craft.between(0.0, 0.9)))
		craft.streak(p + Vector3(0, 0.3, 0), Vector3(craft.between(-0.5, 0.5), craft.between(1.2, 2.6), craft.between(-0.4, 0.4)), p.y, craft.between(0.035, 0.07), 0.06, craft.between(0.6, 1.2),
			FIRE_THROWN, 0.6, -1.0, 1.0)
	if _dry(_floor(x, y)) and _beat(st, "stain", 1.2):
		fx.mark(x, y, r * 2.1, 0.0, 0.34, 0.8, 1.0, S["body"])
	_lamp(st, _floor(x, y) + Vector3(0, 0.8, 0), Color(1.0, 0.46, 0.15), 1.2 * k * (0.9 + 0.1 * sin(fx.time * 19.0 + id)), clampf(r * 2.4, 3.0, 7.0))
