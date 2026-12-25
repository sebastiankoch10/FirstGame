class_name FxMatter
extends Node3D
## Moving smoke, fire and dust of the effects (25.12.2026): sequences of 64 pictures that Blender computed as a real gas
## (tests/tools/vfx), dyed in the colour of the element (shaders/matter.gdshaderinc). Two kinds of use:
## - once: puff (smoke that swells and thins out), blast (a ball of fire that turns to smoke), ring (dust that runs
##   outward over the ground). They live in fixed pools; when much happens at once there are fewer of them.
## - standing: cloud and fire roll on for as long as somebody asks for them in every picture.
## Each sequence is one draw call, whatever the number of its pictures.

const SHADER := preload("res://shaders/matter_sprite.gdshader")
const SHEETS := ["puff", "burst", "dust", "cloud", "flame", "blaze"]
const CAP := {"puff": 90, "burst": 26, "dust": 18, "cloud": 260, "flame": 220, "blaze": 240}
const FOOT := {"puff": 0.0, "burst": 0.0, "dust": 2.0, "cloud": 0.0, "flame": 1.0, "blaze": 1.0}   # how a picture stands: 0 on its middle, 1 on its foot, 2 lies over the ground
const LOOPED := ["cloud", "flame", "blaze"]
const COVER_MAX := 0.62            # nothing of hers hides what stands behind it (rule: legible fights)
## The dust of the ground, by world (what steps, falls and blows throw up).
const GROUND := {"wald": Color(0.52, 0.50, 0.30), "tempel": Color(0.62, 0.56, 0.46), "schrein": Color(0.50, 0.56, 0.58), "nebelgrat": Color(0.62, 0.65, 0.70),
	"goldstadt": Color(0.90, 0.74, 0.50), "glaswueste": Color(0.46, 0.40, 0.48)}

var cam: Camera3D
var layers := {}                   # sheet -> MultiMesh
var once: Array = []               # {sheet, p, v, size, grow, t, dur, col, fire, seed, from, to, glow}
var running := {}                  # sheet -> how many of them are in once
var now := {}                      # sheet -> rows of this picture
var ground := Color(0.6, 0.55, 0.45)
var _seed := 0.0
var air_light := Vector3.ONE       # the light of the world, as lit_by last found it

## behind: her own effects give way to the heroine.
func setup(camera: Camera3D, world: String, behind: bool = true) -> void:
	cam = camera
	ground = GROUND.get(world, ground)
	for s in SHEETS:
		var mat := ShaderMaterial.new()
		mat.shader = SHADER
		mat.set_shader_parameter("tex", load("res://assets/fx/matter/%s.png" % s))
		mat.set_shader_parameter("stand", FOOT[s])
		mat.set_shader_parameter("looped", LOOPED.has(s))
		mat.set_shader_parameter("behind_hero", behind)
		mat.set_shader_parameter("golden", 1.0 if behind and FOOT[s] == 1.0 else 0.0)
		var q := QuadMesh.new()
		q.material = mat
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = q
		mm.instance_count = CAP[s]
		mm.visible_instance_count = 0
		var n := MultiMeshInstance3D.new()
		n.name = s
		n.multimesh = mm
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 80, 400))
		n.set_meta("air", s != "dust")              # for the measurement of the rules (Fx.probe)
		add_child(n)
		layers[s] = mm
		now[s] = []
		running[s] = 0

## A colour in one number, for the shader (eight bits a part).
static func pack(c: Color) -> float:
	return float((int(clampf(c.r, 0.0, 1.0) * 255.0) << 16) | (int(clampf(c.g, 0.0, 1.0) * 255.0) << 8) | int(clampf(c.b, 0.0, 1.0) * 255.0))

func _roll() -> float:
	_seed = fmod(_seed + 0.61803399, 1.0)
	return _seed

func _add(sheet: String, o: Dictionary) -> void:
	if running[sheet] >= CAP[sheet]:
		for i in once.size():
			if once[i]["sheet"] == sheet:                # the oldest of this sequence
				once.remove_at(i)
				break
	else:
		running[sheet] += 1
	o["sheet"] = sheet
	o["t"] = 0.0
	o["seed"] = _roll()
	once.append(o)

## Smoke or dust that swells, rolls and thins out. size: metres across at its fullest; v: metres a second.
func puff(p: Vector3, size: float, life: float, col: Color, v: Vector3 = Vector3(0, 0.5, 0), from: float = 0.05) -> void:
	if randf() > Settings.particles():
		return
	_add("puff", {"p": p, "v": v, "size": size, "grow": 0.55, "dur": life, "col": col, "fire": Color.BLACK, "from": from, "to": 1.0, "glow": 0.0})

## A ball of fire of the element that bursts and goes up in its smoke: short and bright, long and thin. to: how far its
## sequence runs (about 0.35: it is fire all the time, 0.95: most of the time it is smoke).
func blast(p: Vector3, size: float, life: float, fire: Color, smoke: Color, glow: float = 1.0, v: Vector3 = Vector3(0, 0.25, 0), to: float = 0.95) -> void:
	_add("burst", {"p": p, "v": v, "size": size, "grow": 0.7, "dur": life, "col": smoke, "fire": fire, "from": 0.0, "to": to, "glow": glow})

## Dust that runs outward over the ground from a blow; p: on the ground.
func ring(p: Vector3, size: float, life: float, col: Color) -> void:
	_add("dust", {"p": p, "v": Vector3.ZERO, "size": size, "grow": 0.6, "dur": life, "col": col, "fire": Color.BLACK, "from": 0.0, "to": 1.0, "glow": 0.0})

## A flame that leaps up and dies: it stands on p.
func lick(p: Vector3, wide: float, high: float, life: float, col: Color) -> void:
	_add("flame", {"p": p, "v": Vector3.ZERO, "size": wide, "high": high, "dur": life, "col": col})

## The dust of the ground as light sees it: the colour a painter picks, a little paler than the stone it comes from.
func earth(a: float) -> Color:
	var c := ground.srgb_to_linear().lerp(ground, 0.12)
	return Color(c.r, c.g, c.b, a)

## Dust of the ground where something heavy comes down: a ring over the stone and a cloud in its middle. k: 0..1.
func thud(p: Vector3, size: float, k: float = 1.0) -> void:
	ring(p, size, 0.75 + 0.35 * k, earth(0.55 * k))
	if k > 0.5:
		puff(p + Vector3(0, 0.2, 0), size * 0.55, 0.9, earth(0.32 * k), Vector3(0, 0.6, 0))

## A load by its name, as the kit throws it (FxKit.burst). False: no load of this class.
func spill(what: String, p: Vector3, share: float) -> bool:
	match what:
		"steam":            # where fire meets water
			for i in 1 + int(2.0 * share):
				puff(p + Vector3(randf_range(-0.6, 0.6), 0.25, randf_range(-0.4, 0.4)), randf_range(1.2, 1.9), randf_range(0.8, 1.2), Color(0.88, 0.92, 0.96, 0.36),
					Vector3(0, randf_range(1.0, 1.9), 0))
		"rx_steam":         # the cloud of the reaction fire and ice: it lies low and breathes
			for i in 2:
				puff(p + Vector3(randf_range(-0.7, 0.7), 0.3, randf_range(-0.5, 0.5)), randf_range(1.8, 2.6), 1.6, Color(0.82, 0.86, 0.90, 0.34), Vector3(randf_range(-0.3, 0.3), 0.35, 0))
		"bone":             # a skeleton falls to dust
			puff(p, 1.0 + 0.5 * share, 0.7, Color(0.74, 0.70, 0.62, 0.46), Vector3(0, 0.45, 0))
		"world_dust":
			thud(p - Vector3(0, 0.1, 0), 1.8 + 2.2 * share, clampf(share, 0.3, 1.0))
		"world_step_dust":
			puff(p, 0.62, 0.6, earth(0.34), Vector3(0, 0.25, 0), 0.2)
		"flare":            # burning ground leaps up
			for i in 1 + int(2.0 * share):
				var a := randf() * TAU
				var h := randf_range(0.6, 1.15)
				blaze_up(p + Vector3(cos(a), 0, sin(a) * 0.7) * randf() * 0.55, h * 1.15, h, randf_range(0.4, 0.7), Fx.FIRE)
		_:
			return false
	return true

## A cloud that stays (this picture): ask again in the next one. own: a number that keeps it apart from the others.
func cloud(p: Vector3, size: float, col: Color, own: float) -> void:
	now["cloud"].append([p, size, Color(col.r, col.g, col.b, minf(col.a, COVER_MAX + 0.2)), own, 0.0, 0.0, size])

## A flame that stands on its foot (this picture). wide, high: metres.
func fire(p: Vector3, wide: float, high: float, col: Color, own: float, strength: float = 1.0) -> void:
	now["flame"].append(_flame_row(p, wide, high, col, own, strength))

## A broad fire of many tongues that stands on its foot (this picture): laid side by side they close to one body.
## soft: 1 where one stands behind the other; its foot then melts into the fire before it.
func blaze(p: Vector3, wide: float, high: float, col: Color, own: float, strength: float = 1.0, soft: float = 0.0) -> void:
	now["blaze"].append(_flame_row(p, wide, high, col, own, strength, soft))

## A broad fire that leaps up and dies. thin: it burns down to single tongues instead of to a low broad strip.
func blaze_up(p: Vector3, wide: float, high: float, life: float, col: Color, thin: bool = false) -> void:
	_add("blaze", {"p": p, "v": Vector3.ZERO, "size": wide, "high": high, "dur": life, "col": col, "thin": thin})

func _flame_row(p: Vector3, wide: float, high: float, col: Color, own: float, strength: float, soft: float = 0.0) -> Array:
	return [p, wide, Color(col.r * 0.3, col.g * 0.24, col.b * 0.3, 0.8 * strength), fmod(own * 0.61803399, 1.0), pack(col), strength, high, soft]

func update(dt: float) -> void:
	var i := once.size() - 1
	while i >= 0:
		var o: Dictionary = once[i]
		o["t"] += dt
		var u: float = o["t"] / o["dur"]
		if u >= 1.0:
			running[o["sheet"]] -= 1
			once.remove_at(i)
		elif o["sheet"] == "flame" or o["sheet"] == "blaze":
			var up := sin(pow(u, 0.6) * PI)
			var full := 0.55 + 0.45 * up
			var foot: Vector3 = o["p"]
			if o.get("thin", false) and u > 0.35:
				full = 0.05 + 0.95 * up
				foot.y += o["high"] * (1.0 - up) * 0.75 * fmod(o["seed"] * 7.13, 1.0)      # its last tongues tear off the ground
			now[o["sheet"]].append(_flame_row(foot, o["size"] * full, o["high"] * maxf(0.05, up), o["col"], o["seed"] * 40.0, minf(1.0, up * 1.6)))
		else:
			o["p"] = (o["p"] as Vector3) + (o["v"] as Vector3) * dt * (1.0 - u)
			# a gas is fast at first: half of the sequence is over after a third of the time
			var run := 1.0 - pow(1.0 - u, 1.6)
			var c: Color = o["col"]
			c.a = minf(c.a, COVER_MAX) * clampf((1.0 - u) * 2.2, 0.0, 1.0)
			var s: float = o["size"] * lerpf(o["grow"], 1.0, run)
			now[o["sheet"]].append([o["p"], s, c, o["seed"], pack(o["fire"]), o["glow"] * clampf((1.0 - u) * 3.0, 0.0, 1.0), s, lerpf(o["from"], o["to"], run)])
		i -= 1
	var back := cam.global_transform.basis.z if cam != null else Vector3.UP
	for sheet in SHEETS:
		var rows: Array = now[sheet]
		var mm: MultiMesh = layers[sheet]
		if rows.is_empty():
			mm.visible_instance_count = 0
			continue
		# what lies farther away is drawn first: sorted by the engine as pairs of depth and place in the list
		var order := PackedVector2Array()
		order.resize(rows.size())
		for k in rows.size():
			order[k] = Vector2(back.dot(rows[k][0]), k)
		order.sort()
		var runs: bool = sheet == "blaze" or not LOOPED.has(sheet)
		var n := mini(rows.size(), CAP[sheet])
		var over := rows.size() - n                  # too many: the farthest are left out
		for k in n:
			var r: Array = rows[int(order[over + k].y)]
			mm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3(r[1], r[6], 1.0)), r[0]))
			mm.set_instance_color(k, r[2])
			mm.set_instance_custom_data(k, Color(r[7] if runs else 0.0, r[3], r[4], r[5]))
		mm.visible_instance_count = n
		rows.clear()

## The light of the world on smoke and dust (WorldView.env and moon; they change with the run).
func lit_by(env: Environment, sun: DirectionalLight3D) -> void:
	var a := env.ambient_light_color * env.ambient_light_energy + sun.light_color * sun.light_energy * 0.6
	var air := Vector3(clampf(a.r * 0.72, 0.2, 0.86), clampf(a.g * 0.72, 0.2, 0.86), clampf(a.b * 0.72, 0.2, 0.86))
	if air == air_light:
		return
	air_light = air
	for s in SHEETS:
		((layers[s] as MultiMesh).mesh.surface_get_material(0) as ShaderMaterial).set_shader_parameter("air", air)
