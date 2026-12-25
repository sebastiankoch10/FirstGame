class_name LivingHero
extends RefCounted
## The life in a painted figure (user 25.12.2026, first the Samurai): she runs calmly, one stride per direction under a
## single picture of head, cape, arms and sword, and under a blow the legs run on; she breathes, hair and cape swing after
## her steps and wave in the wind of the run, she leans a little into a start and back from a stop, light shows her form
## and she throws her own shadow. All of it is made of her finished pictures (tests/tools/godot/build_living.py; the legs:
## samurai_run.py) and only looks: the game logic is read, never touched, and every input shows at once.

const FIGURE := preload("res://shaders/figure_living.gdshader")
const EDGE := preload("res://shaders/figure_living_edge.gdshader")
const GHOST := preload("res://shaders/figure_ghost_living.gdshader")
const SHADOW := preload("res://shaders/figure_shadow.gdshader")

const RUN_START := 0.3           # where in the stride a run begins: the feet close together, as she stood
const TURN_BACK := 100.0         # degrees between blow and way: beyond it she faces the blow and her legs run backwards
const SWAY_MAX := 8.0            # image pixels at the tips
const SWAY_K := 95.0             # spring and damping of hair and cape
const SWAY_D := 9.0
const SWAY_PUSH := 0.2           # how much of a change of pace the tips lag behind
const LEAN := 0.05               # radians at the strongest start or stop: calm, a hint (user 25.12.2026)
const FLUTTER := 3.2             # image pixels hair and cape wave at their tips while she runs
const FLUTTER_RATE := 1.5        # waves a second
const SETTLE := 0.055            # seconds: head and chest glide into the new place when she starts or stops (95 % in 0.16 s)
const SETTLE_MAX := 26.0
const BREATH := 2.4              # image pixels the chest rises
const BREATH_TIME := 3.2         # seconds a breath takes in peace; after a fight she breathes faster for a while

var batch: FigurePages
var ghost: FigurePages
var shadow := FigurePages.new()
var hips := {}                   # action and drawn direction -> [[right of, above the foot] per picture]
var on_legs := false             # the picture of this moment: torso of the run or the blow over running legs
var tilt := 0.0
var _heads := {}                 # "idle_" / "run_" and drawn direction -> head, right of and above the foot
var _head := Vector2.INF         # where it was in the last picture; INF: neither standing nor running
var _head_of := ""
var _settle := Vector2.ZERO
var _legs_cols := 24
var _stride := 120.0             # world units of two steps
var _torso := {}                 # drawn direction -> the running picture whose torso she keeps
var _run0 := 0.0                 # the way walked at which her stride began
var _flutter := 0.0
var _flutter_p := 0.0
var _sway := Vector2.ZERO
var _sway_v := Vector2.ZERO
var _fast := Vector2.ZERO        # her pace in image pixels a second, followed quickly and slowly
var _slow := Vector2.ZERO
var _last := Vector2.INF
var _way := 270.0                # the way she walks (degrees): facing follows the blow while she strikes
var _calm := 1.0                 # 0 right after a blow .. 1 at peace
var _t := 0.0
var _travel := 0.0
var _walks := 0.0                # above 0: her feet carried her on just now (pushed against a wall they do not)
var _breath_p := 0.0

func setup(actors: Array, figure: FigurePages, pale: FigurePages, parent: Node3D) -> void:
	batch = figure
	ghost = pale
	shadow.setup(actors, 1, SHADOW, 0.5)
	parent.add_child(shadow)
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/figures/samurai_living.json"))
	hips = data["hips"]
	_heads = data["heads"]
	var L: Dictionary = data["legs"]
	_legs_cols = int(L["cols"])
	_stride = float(L["stride"])
	_torso = L["torso"]
	for f in [batch, ghost, shadow]:
		for i in actors.size():
			(f as FigurePages).tune_page(i, "form_atlas", load("res://assets/figures/%s_form.png" % actors[i]))
		_tune(f, "legs_atlas", load("res://assets/figures/samurai_legs.png"))
		_tune(f, "legs_form", load("res://assets/figures/samurai_legs_form.png"))
		_tune(f, "legs_cell", Vector2(L["cell"][0], L["cell"][1]))
		_tune(f, "legs_origin", Vector2(L["origin"][0], L["origin"][1]))
		_tune(f, "legs_grid", Vector2(L["cols"], L["rows"]))

func _tune(f: FigurePages, key: String, value: Variant) -> void:
	f.tune(key, value)

func _all(key: String, value: Variant) -> void:
	batch.tune(key, value)
	ghost.tune(key, value)
	shadow.tune(key, value)

static func hip_of(table: Dictionary, action: String, dir8: int, pose: int) -> Vector2:
	var row: Array = table.get(action + "_" + WorldView.DRAWN5[dir8], [])
	if row.is_empty():
		return Vector2(0.0, 62.0)
	var h: Array = row[clampi(pose, 0, row.size() - 1)]
	return Vector2(-float(h[0]) if mirrored(dir8) else float(h[0]), float(h[1]))

static func mirrored(dir8: int) -> bool:
	return dir8 == 0 or dir8 == 1 or dir8 == 7

## The running picture whose head, cape, arms and sword she keeps through the whole run in this direction.
func run_pose(dir8: int) -> int:
	return int(_torso[WorldView.DRAWN5[dir8]])

## Which running legs belong under a blow: [facing of the legs (0..7), they run backwards].
static func legs_for(blow: float, way: float) -> Array:
	var back := absf(angle_difference(deg_to_rad(blow), deg_to_rad(way))) > deg_to_rad(TURN_BACK)
	return [U.dir8(way + 180.0 if back else way), back]

## Once per picture, before she is drawn (dt 0: the game stands still, and so does she). action, dir8, pose: what she shows (pose counts from 0). Answers the bit that
## tells the shaders to put the legs under her (figure.gdshaderinc: +8).
func step(dt: float, hero: Hero, action: String, dir8: int, pose: int, sun: Vector3) -> void:
	_t += dt
	var at := Vector2(hero.x, hero.y)
	if _last == Vector2.INF or at.distance_to(_last) > 60.0:
		_last = at                       # set to another place: no pace comes from that
	var moved := at - _last
	_last = at
	if moved.length() > 0.2:
		_way = U.pdir(0, 0, moved.x, moved.y)
	var pace := moved * 2.0 / maxf(dt, 0.001)          # two image pixels a world unit
	pace = Vector2(pace.x, -pace.y * 0.79).limit_length(900.0)      # right / up on the screen
	var before := _fast
	_fast = _fast.lerp(pace, 1.0 - exp(-dt / 0.05))
	_slow = _slow.lerp(pace, 1.0 - exp(-dt / 0.24))
	# hair and cape: a spring that every change of pace pulls back
	_sway_v -= (_fast - before) * SWAY_PUSH
	_sway_v += (-_sway * SWAY_K - _sway_v * SWAY_D) * dt
	_sway = (_sway + _sway_v * dt).limit_length(SWAY_MAX)
	var struck := action.begins_with("hit")
	_calm = 0.0 if struck else minf(1.0, _calm + dt / 4.0)
	var still := 1.0 if action == "idle" else 0.45 if struck else 0.0
	_breath_p += dt / lerpf(BREATH_TIME * 0.55, BREATH_TIME, _calm)
	var air := Vector2(sin(_t * 2.1) + 0.5 * sin(_t * 3.7 + 1.0), 0.4 * sin(_t * 2.6 + 0.6)) * 2.0 * still
	_all("sway", _sway + air)
	_all("breath", BREATH * still * lerpf(1.35, 1.0, _calm) * (0.5 - 0.5 * cos(_breath_p * TAU)))
	tilt = clampf((_fast.x - _slow.x) / 400.0, -1.0, 1.0) * LEAN if hero.motion == Hero.GROUNDED and hero.dodge_timer <= 0.0 else 0.0
	# the legs of the run, also under a blow
	if hero.travel > _travel:
		if _walks <= 0.0:
			_run0 = _travel - RUN_START * _stride
		_walks = 0.06
	else:
		_walks -= dt
	_travel = hero.travel
	var runs := action == "run"
	on_legs = runs or struck and hero.moving and hero.motion == Hero.GROUNDED and _walks > 0.0
	_flutter = move_toward(_flutter, FLUTTER if on_legs else 0.0, dt * 14.0)
	_flutter_p = fposmod(_flutter_p + dt * TAU * FLUTTER_RATE, TAU)
	_all("flutter", Vector2(_flutter, _flutter_p))
	var hip := hip_of(hips, action, dir8, pose)
	_all("hip_up", hip.y)
	var shift := Vector2.ZERO
	if on_legs:
		var L := [dir8, false] if runs else legs_for(hero.attack_direction, _way)
		var k := int(fposmod((hero.travel - _run0) / _stride, 1.0) * _legs_cols) % _legs_cols
		if L[1]:
			k = _legs_cols - 1 - k
		_all("legs_frame", float(["down", "down_left", "left", "up_left", "up"].find(WorldView.DRAWN5[L[0]]) * _legs_cols + k))
		_all("legs_flip", 1.0 if mirrored(L[0]) else 0.0)
		shift = hip_of(hips, "legs", L[0], k) - hip
		_all("torso_shift", shift)
	_glide(dt, action, dir8, shift)
	# her upright sheet stands across the light of sun or moon, its right side stays right in the picture
	var right := Vector3.UP.cross(sun)
	right.y = 0.0
	right = right.normalized() if right.length() > 0.05 else Vector3.RIGHT
	if right.x < 0.0:
		right = -right
	batch.tune("to_sun", sun)
	batch.tune("stand_right", right)
	shadow.tune("stand_right", right)

## From standing to running and back the picture changes at once, but head and chest begin where they were and glide on.
func _glide(dt: float, action: String, dir8: int, shift: Vector2) -> void:
	_settle *= exp(-dt / SETTLE)
	var at := Vector2.INF
	var h: Array = _heads.get(action + "_" + WorldView.DRAWN5[dir8], [])
	if not h.is_empty():
		at = Vector2(-float(h[0]) if mirrored(dir8) else float(h[0]), float(h[1])) + shift
	if at != Vector2.INF and _head != Vector2.INF and action != _head_of:
		_settle = (_settle + _head - at).limit_length(SETTLE_MAX)
	_head = at
	_head_of = action
	_all("settle", _settle)

## She throws her shadow with the picture she shows.
func cast(pos: Vector3, frame: int, flip: bool, lift: float) -> void:
	shadow.begin()
	shadow.add(pos, frame, flip, 0.0, lift, Color(1, 1, 1, tilt), 0.0, false, 1.0, false, on_legs)
	shadow.end()
