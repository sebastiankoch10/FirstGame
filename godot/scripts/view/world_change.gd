class_name WorldChange
extends Node3D
## The change of a world over the thirty minutes of a run (Weltregel, Visuelles Leitbild 4.3a point 4; Qualitaetsstandard
## W4), for the eye only: nothing of the game reads it.
## - Light, sky and haze follow keys along the share of the run (KEYS per light of a world). The first key is the light
##   the world was built with (WorldView.LIGHT_PROFILES), so the first minute looks as it always did.
## - What begins to glow (glow): the shader value world_age.y, the glowing spots of the parts (StageBuilder.glowing)
##   and the lamps of the stage (lamps, WorldView sets their energy).
## - Its weather (blow): world_age.z and the thunderstorm (StormView.rage).
## - A Zwischenlevel (light "moor") does not follow the clock but what happens there (Interlude.mood); every beat of the
##   ground (Unleashed, Herzschlag) runs through its lamps, mushrooms and water (pulse).
## - Its own things (EXTRAS): the lights that rise out of the city under the golden city once it is dusk.

const EVERY := 0.0004             # share of the run between two settings of light and glow (0.7 s of the game)
## A key names only what differs from the key before it: at (share of the run), ambient [colour, energy], sky,
## fog [colour, density], exposure, sun [colour, energy, rotation in degrees], sat, glow, lamps, blow.
const KEYS := {
	# the golden city: the low evening sun turns red and sets, a blue hour, then a night under the moon; the city in
	# the depth lights up as the day goes
	"dusk": [
		{"at": 0.0, "glow": 0.0, "lamps": 1.0, "blow": 0.0},
		{"at": 0.40, "ambient": [Color(0.54, 0.50, 0.80), 0.78], "sky": Color(0.085, 0.055, 0.115), "fog": [Color(0.21, 0.15, 0.34), 0.002],
			"exposure": 0.92, "sun": [Color(1.0, 0.66, 0.42), 1.25, Vector3(-22.0, -79.0, 0.0)], "glow": 0.3, "lamps": 1.1, "blow": 0.2},
		{"at": 0.60, "ambient": [Color(0.50, 0.44, 0.84), 0.86], "sky": Color(0.06, 0.035, 0.10), "fog": [Color(0.17, 0.11, 0.36), 0.0022],
			"exposure": 0.98, "sun": [Color(1.0, 0.48, 0.34), 0.7, Vector3(-13.0, -85.0, 0.0)], "glow": 0.65, "lamps": 1.3, "blow": 0.35},
		{"at": 0.78, "ambient": [Color(0.36, 0.44, 0.95), 0.80], "sky": Color(0.018, 0.024, 0.07), "fog": [Color(0.07, 0.10, 0.32), 0.0024],
			"exposure": 1.0, "sun": [Color(0.50, 0.58, 1.0), 0.45, Vector3(-30.0, -70.0, 0.0)], "sat": 1.0, "glow": 0.9, "lamps": 1.5, "blow": 0.3},
		{"at": 1.0, "ambient": [Color(0.30, 0.40, 0.95), 0.72], "sky": Color(0.008, 0.012, 0.04), "fog": [Color(0.05, 0.08, 0.28), 0.0026],
			"exposure": 1.0, "sun": [Color(0.46, 0.60, 1.0), 0.72, Vector3(-48.0, -58.0, 0.0)], "sat": 1.06, "glow": 1.0, "lamps": 1.7, "blow": 0.2},
	],
	# the forest: the moon sets and the hour of the ghosts comes, when moss, mushrooms and the brook glow most; towards
	# the end a pale gold morning stands over the trees
	"forest": [
		{"at": 0.0, "glow": 0.0, "lamps": 1.0, "blow": 0.0},
		{"at": 0.45, "ambient": [Color(0.30, 0.52, 0.72), 0.92], "sky": Color(0.006, 0.02, 0.035), "fog": [Color(0.03, 0.13, 0.17), 0.0036],
			"sun": [Color(0.56, 0.78, 1.0), 0.95, Vector3(-34.0, -58.0, 0.0)], "glow": 0.6, "lamps": 1.25, "blow": 0.3},
		{"at": 0.70, "ambient": [Color(0.30, 0.50, 0.66), 0.95], "sky": Color(0.006, 0.026, 0.035), "fog": [Color(0.03, 0.16, 0.17), 0.0042],
			"sun": [Color(0.50, 0.86, 0.92), 0.8, Vector3(-24.0, -72.0, 0.0)], "glow": 1.0, "lamps": 1.5, "blow": 0.5},
		{"at": 1.0, "ambient": [Color(0.58, 0.60, 0.66), 0.95], "sky": Color(0.07, 0.07, 0.075), "fog": [Color(0.24, 0.20, 0.17), 0.0045],
			"exposure": 1.02, "sun": [Color(1.0, 0.80, 0.56), 1.45, Vector3(-27.0, 62.0, 0.0)], "sat": 1.0, "glow": 0.55, "lamps": 1.0, "blow": 0.2},
	],
	# the temple: the mist lifts, a clear late morning; clouds draw in and a shower fills the cistern (RainView), the
	# spouts swell; after the rain a low golden sun stands over wet stone
	"temple": [
		{"at": 0.0, "glow": 0.0, "lamps": 1.0, "blow": 0.0},
		{"at": 0.33, "ambient": [Color(0.58, 0.66, 0.78), 0.80], "fog": [Color(0.34, 0.42, 0.46), 0.0018],
			"exposure": 0.96, "sun": [Color(1.0, 0.95, 0.84), 1.6, Vector3(-55.0, -42.0, 0.0)], "glow": 0.1, "lamps": 0.85, "blow": 0.0},
		{"at": 0.52, "ambient": [Color(0.52, 0.60, 0.72), 0.86], "fog": [Color(0.25, 0.31, 0.36), 0.0045],
			"exposure": 0.98, "sun": [Color(0.80, 0.86, 0.95), 0.75, Vector3(-60.0, -30.0, 0.0)], "sat": 0.94, "glow": 0.4, "lamps": 1.2, "blow": 0.6},
		{"at": 0.68, "ambient": [Color(0.50, 0.61, 0.74), 1.0], "fog": [Color(0.20, 0.28, 0.34), 0.006],
			"exposure": 1.06, "sun": [Color(0.74, 0.84, 0.95), 0.75, Vector3(-60.0, -15.0, 0.0)], "sat": 0.92, "glow": 0.85, "lamps": 1.4, "blow": 1.0},
		{"at": 0.80, "ambient": [Color(0.54, 0.62, 0.74), 0.84], "fog": [Color(0.34, 0.36, 0.34), 0.0045],
			"exposure": 0.98, "sun": [Color(1.0, 0.86, 0.66), 1.2, Vector3(-40.0, 40.0, 0.0)], "sat": 1.02, "glow": 1.0, "lamps": 1.2, "blow": 0.25},
		{"at": 1.0, "ambient": [Color(0.56, 0.60, 0.76), 0.82], "fog": [Color(0.46, 0.36, 0.26), 0.003],
			"exposure": 0.98, "sun": [Color(1.0, 0.76, 0.48), 1.65, Vector3(-30.0, 60.0, 0.0)], "sat": 1.08, "glow": 1.0, "lamps": 1.1, "blow": 0.0},
	],
	# the castle over the clouds: a cool morning, a bright noon, an evening that sets the clouds on fire; then stars, the
	# lanterns and the beacon, and a northern light in the sea of clouds (cloud_sea.gdshader)
	"ridge": [
		{"at": 0.0, "glow": 0.0, "lamps": 1.0, "blow": 0.0},
		{"at": 0.25, "ambient": [Color(0.54, 0.62, 0.76), 0.66], "fog": [Color(0.72, 0.79, 0.86), 0.0022],
			"exposure": 0.92, "sun": [Color(1.0, 0.96, 0.88), 1.6, Vector3(-52.0, 14.0, 0.0)], "sat": 1.0, "glow": 0.0, "lamps": 0.9, "blow": 0.1},
		{"at": 0.50, "ambient": [Color(0.54, 0.58, 0.80), 0.74], "sky": Color(0.62, 0.46, 0.42), "fog": [Color(0.76, 0.56, 0.48), 0.0026],
			"exposure": 0.92, "sun": [Color(1.0, 0.74, 0.46), 1.55, Vector3(-24.0, -58.0, 0.0)], "sat": 1.0, "glow": 0.12, "lamps": 1.2, "blow": 0.3},
		{"at": 0.66, "ambient": [Color(0.42, 0.42, 0.78), 0.74], "sky": Color(0.07, 0.07, 0.16), "fog": [Color(0.20, 0.18, 0.36), 0.0034],
			"exposure": 0.94, "sun": [Color(0.62, 0.60, 1.0), 0.5, Vector3(-28.0, -66.0, 0.0)], "sat": 1.0, "glow": 0.7, "lamps": 1.6, "blow": 0.5},
		{"at": 1.0, "ambient": [Color(0.32, 0.46, 0.78), 0.72], "sky": Color(0.01, 0.02, 0.055), "fog": [Color(0.06, 0.12, 0.22), 0.0030],
			"exposure": 0.96, "sun": [Color(0.66, 0.80, 1.0), 0.9, Vector3(-50.0, 30.0, 0.0)], "sat": 1.02, "glow": 1.0, "lamps": 1.8, "blow": 0.3},
	],
	# the sunken temple: the afternoon turns gold, a rose dusk over the lagoon; then the moon, when the windows of the
	# drowned city light up, lanterns drift on the water (LanternView) and every ring in it glows
	"lagoon": [
		{"at": 0.0, "glow": 0.0, "lamps": 1.0, "blow": 0.0},
		{"at": 0.28, "ambient": [Color(0.58, 0.62, 0.78), 0.68], "fog": [Color(0.50, 0.50, 0.50), 0.0024],
			"exposure": 0.82, "sun": [Color(1.0, 0.82, 0.58), 1.45, Vector3(-30.0, -62.0, 0.0)], "sat": 1.02, "glow": 0.05, "lamps": 1.0, "blow": 0.0},
		{"at": 0.48, "ambient": [Color(0.66, 0.50, 0.74), 0.86], "sky": Color(0.20, 0.10, 0.14), "fog": [Color(0.52, 0.32, 0.38), 0.003],
			"exposure": 0.86, "sun": [Color(1.0, 0.56, 0.46), 1.0, Vector3(-17.0, -78.0, 0.0)], "sat": 1.04, "glow": 0.35, "lamps": 1.3, "blow": 0.2},
		{"at": 0.66, "ambient": [Color(0.38, 0.46, 0.90), 0.82], "sky": Color(0.02, 0.035, 0.09), "fog": [Color(0.09, 0.14, 0.32), 0.0032],
			"exposure": 0.92, "sun": [Color(0.55, 0.64, 1.0), 0.55, Vector3(-32.0, -64.0, 0.0)], "sat": 1.0, "glow": 0.8, "lamps": 1.6, "blow": 0.2},
		{"at": 1.0, "ambient": [Color(0.32, 0.48, 0.84), 0.78], "sky": Color(0.008, 0.018, 0.05), "fog": [Color(0.05, 0.11, 0.24), 0.003],
			"exposure": 0.94, "sun": [Color(0.66, 0.80, 1.0), 0.95, Vector3(-54.0, -30.0, 0.0)], "sat": 1.02, "glow": 1.0, "lamps": 1.8, "blow": 0.1},
	],
	# the desert of glass: the thunderstorm comes nearer and breaks loose, the ember under the glass wakes
	"storm": [
		{"at": 0.0, "glow": 0.0, "lamps": 1.0, "blow": 0.0},
		{"at": 0.5, "ambient": [Color(0.44, 0.40, 0.72), 0.64], "fog": [Color(0.06, 0.045, 0.10), 0.0045], "glow": 0.5, "lamps": 1.1, "blow": 0.5},
		{"at": 1.0, "ambient": [Color(0.52, 0.40, 0.66), 0.70], "sky": Color(0.03, 0.014, 0.035), "fog": [Color(0.10, 0.05, 0.09), 0.0055],
			"exposure": 1.18, "sun": [Color(0.72, 0.62, 1.0), 0.85, Vector3(-52.0, -38.0, 0.0)], "glow": 1.0, "lamps": 1.25, "blow": 1.0},
	],
}
## The places of the Zwischenlevels: "at" is not the clock but Interlude.mood, and the place glows from the beginning.
const PLACES := {
	# the clearing in the moor (Zwischenlevel): green moonlight; the light goes as the place shrinks, only moss, mushrooms
	# and water still glow; when the boss has fallen, a pale gold morning comes over the trees
	"moor": [
		{"at": 0.0, "glow": 0.35, "lamps": 1.1, "blow": 0.1},
		{"at": 0.3, "ambient": [Color(0.30, 0.52, 0.60), 0.90], "fog": [Color(0.02, 0.11, 0.10), 0.0034],
			"sun": [Color(0.60, 0.92, 0.84), 1.05, Vector3(-42.0, -48.0, 0.0)], "glow": 0.55, "lamps": 1.2, "blow": 0.3},
		{"at": 0.55, "ambient": [Color(0.25, 0.49, 0.56), 0.98], "sky": Color(0.004, 0.018, 0.02), "fog": [Color(0.014, 0.10, 0.085), 0.0042],
			"sun": [Color(0.42, 0.90, 0.78), 0.86, Vector3(-30.0, -66.0, 0.0)], "glow": 0.9, "lamps": 0.55, "blow": 0.6},
		{"at": 0.8, "ambient": [Color(0.21, 0.46, 0.51), 0.96], "sky": Color(0.002, 0.012, 0.014), "fog": [Color(0.01, 0.09, 0.07), 0.0048],
			"sun": [Color(0.36, 0.86, 0.72), 0.76, Vector3(-24.0, -74.0, 0.0)], "sat": 1.02, "glow": 1.0, "lamps": 0.15, "blow": 0.8},
		{"at": 1.0, "ambient": [Color(0.58, 0.60, 0.66), 0.95], "sky": Color(0.07, 0.07, 0.075), "fog": [Color(0.24, 0.20, 0.17), 0.0045],
			"exposure": 1.02, "sun": [Color(1.0, 0.80, 0.56), 1.45, Vector3(-27.0, 62.0, 0.0)], "sat": 1.0, "glow": 0.4, "lamps": 1.0, "blow": 0.1},
	],
}
## How much brighter the glowing spots of a world's parts are at full glow, by the end of the texture folder ("": any).
const GLOW_GAIN := {
	"goldstadt": {"_tief": 3.0, "fenster": 2.4, "zeichen": 1.6, "": 1.3},
	"glaswueste": {"": 1.7},
	"wald": {"pilzsaum": 2.0, "": 1.3},
	"tempel": {"": 1.8},
	"nebelgrat": {"fenster": 2.0, "buntglas": 1.9, "rosenschein": 1.0, "": 1.4},
	"schrein": {"fensterglut": 6.0, "laternenglas": 1.7, "": 1.3},
}
## Lights that rise out of the depth of a world once it glows: [from which glow on, how many at full glow, colour of
## the core, of the halo, size in metres]
const RISERS := {"goldstadt": [0.35, 34, Color(3.0, 2.1, 1.0), Color(2.4, 1.05, 0.3), 1.1],
	"wald": [0.1, 26, Color(1.2, 2.6, 1.7), Color(0.25, 1.5, 0.8), 0.7]}
const RISE_FROM := -15.0          # metres: where a light starts, far under the ground
const RISE_TO := 9.0              # and where it is gone, above the picture
const RISE_SPEED := [0.9, 1.5]    # metres a second

var sim: Sim
var env: Environment
var sun: DirectionalLight3D
var storm: StormView
var light := ""
var keys: Array = []              # the keys of this world, each with every field
var now := {}                     # the values of this moment
var lamps := 1.0
var glow := 0.0
var pulse := 0.0                  # a beat of the ground runs through the lights (1 at the beat, gone in half a second)
var _age_set := -1.0
var _glow_set := -1.0
var gain: Dictionary = {}
var rng := RandomNumberGenerator.new()
var risers: Array = []            # {x, y (units), h (metres), v, sway, born}
var riser_batch: MultiMeshInstance3D
var rise_wait := 0.0
var time := 0.0

## The keys of a light with every field filled: what a key leaves out stays as in the key before it; the first takes
## the values the world was built with (base).
static func resolve(light_name: String, base: Dictionary) -> Array:
	var out: Array = []
	var last := base.duplicate(true)
	for k in KEYS.get(light_name, PLACES.get(light_name, [{"at": 0.0}])):
		var full := last.duplicate(true)
		for f in k:
			full[f] = k[f]
		out.append(full)
		last = full
	return out

## The values at a share of the run (0..1) between the two keys round it, soft at each key.
static func at(list: Array, age: float) -> Dictionary:
	age = clampf(age, 0.0, 1.0)
	var a: Dictionary = list[0]
	var b: Dictionary = list[list.size() - 1]
	for i in list.size() - 1:
		if age <= float(list[i + 1]["at"]):
			a = list[i]
			b = list[i + 1]
			break
		a = list[i + 1]
	var span := float(b["at"]) - float(a["at"])
	var t := smoothstep(0.0, 1.0, (age - float(a["at"])) / span) if span > 0.0 else 0.0
	var out := {}
	for f in a:
		var va: Variant = a[f]
		var vb: Variant = b.get(f, va)
		if va is Array:
			var mixed: Array = []
			for i in (va as Array).size():
				mixed.append(_mix(va[i], vb[i], t))
			out[f] = mixed
		else:
			out[f] = _mix(va, vb, t)
	return out

static func _mix(a: Variant, b: Variant, t: float) -> Variant:
	if a is Color:
		return (a as Color).lerp(b, t)
	if a is Vector3:
		return (a as Vector3).lerp(b, t)
	return lerpf(float(a), float(b), t)

func setup(s: Sim, e: Environment, d: DirectionalLight3D, st: StormView) -> void:
	sim = s
	env = e
	sun = d
	storm = st
	light = String(sim.map.data.get("light", "night"))
	var base := {"at": 0.0, "ambient": [env.ambient_light_color, env.ambient_light_energy], "sky": env.background_color,
		"fog": [env.fog_light_color, env.fog_density], "exposure": env.tonemap_exposure,
		"sun": [sun.light_color, sun.light_energy, sun.rotation_degrees], "sat": env.adjustment_saturation,
		"glow": 0.0, "lamps": 1.0, "blow": 0.0}
	keys = resolve(light, base)
	gain = GLOW_GAIN.get(sim.map.world, {})
	rng.seed = 2412
	if RISERS.has(sim.map.world):
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://shaders/atmos_mote.gdshader")
		mat.render_priority = 1
		var quad := QuadMesh.new()
		quad.material = mat
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = quad
		mm.instance_count = int(RISERS[sim.map.world][1])
		mm.visible_instance_count = 0
		riser_batch = MultiMeshInstance3D.new()
		riser_batch.multimesh = mm
		riser_batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		riser_batch.custom_aabb = AABB(Vector3(-400, -40, -400), Vector3(800, 80, 800))
		add_child(riser_batch)
	_apply(true)

## The share of the run this world shows (0..1).
func age() -> float:
	if sim.inter != null:
		return sim.inter.mood
	return clampf(sim.clock() / Sim.RUN_SECONDS, 0.0, 1.0)

## The map stands anew: its glowing spots take the glow of this moment.
func stage() -> void:
	_glow_set = -1.0
	_apply(true)

## dt 0 while the game stands.
func update(dt: float) -> void:
	time += dt
	var was := pulse
	pulse = _beat_now()
	if absf(age() - _age_set) >= EVERY or pulse != was:
		_apply(false)
	if riser_batch != null:
		_rise(dt)

## How strongly the last beat of the ground still runs through the place.
func _beat_now() -> float:
	var k := 0.0
	if sim.inter == null or sim.inter.boss.is_empty():
		return k
	var t := float(sim.inter.boss["clock"])
	for at_t in sim.inter.boss["free"]["beats"]:
		var since := t - float(at_t)
		if since >= 0.0 and since < 1.0:
			k = maxf(k, exp(-since * 5.0))
	return k if k > 0.02 else 0.0

func _apply(all: bool) -> void:
	_age_set = age()
	now = at(keys, _age_set)
	glow = float(now["glow"]) + pulse * 0.8
	lamps = float(now["lamps"])
	var blow := float(now["blow"])
	env.ambient_light_color = now["ambient"][0]
	env.background_color = now["sky"]
	env.fog_light_color = now["fog"][0]
	env.fog_density = now["fog"][1]
	env.tonemap_exposure = now["exposure"]
	env.adjustment_saturation = now["sat"]
	sun.light_color = now["sun"][0]
	sun.rotation_degrees = now["sun"][2]
	if storm != null:                    # its flashes lie on top of the light of the hour
		storm.ambient0 = now["ambient"][1]
		storm.moon0 = now["sun"][1]
		storm.rage = blow
	else:
		env.ambient_light_energy = now["ambient"][1]
		sun.light_energy = now["sun"][1]
	RenderingServer.global_shader_parameter_set("world_age", Vector4(0.8 if sim.inter != null else age(), glow, blow, time))     # a Zwischenlevel mirrors the night
	if all or absf(glow - _glow_set) > 0.004:
		_glow_set = glow
		for m in StageBuilder.glowing:
			var g: Array = StageBuilder.glowing[m]
			(m as StandardMaterial3D).emission_energy_multiplier = float(g[0]) * lerpf(1.0, glow_gain(String(g[1])), glow)

## How much brighter the spots of a texture folder glow at full glow.
func glow_gain(folder: String) -> float:
	for end in gain:
		if end != "" and folder.ends_with(end):
			return float(gain[end])
	return float(gain.get("", 1.0))

# ---------------------------------------------------------------- lights that rise out of the depth

## Where a light may start: a point over an opening of the map near the picture (units), or (-1, -1).
func rise_point() -> Vector2:
	var G: Dictionary = sim.map.data.get("gen", {})
	var voids: Array = G.get("voids", [])
	if voids.is_empty():               # the ravine of the forest
		for e in G.get("ravines", []):
			voids = voids + [[float(e[0]) - 130.0, float(e[1]) - 130.0, float(e[2]) + 130.0, float(e[3]) + 130.0]]
	if voids.is_empty():
		return Vector2(-1, -1)
	var view := U.view_rect(sim.hero.x, sim.hero.y).grow(260.0)
	var parts: Array = []             # what of the openings lies in and round the picture
	var area := 0.0
	for v in voids:
		var r := Rect2(float(v[0]), float(v[1]), float(v[2]) - float(v[0]), float(v[3]) - float(v[1])).grow(-40.0)
		if r.size.x > 0.0 and r.size.y > 0.0 and r.intersects(view):
			var part := r.intersection(view)
			parts.append(part)
			area += part.get_area()
	if parts.is_empty():
		return Vector2(-1, -1)
	var pick := rng.randf() * area     # each square metre of them as likely as another
	for part in parts:
		pick -= (part as Rect2).get_area()
		if pick <= 0.0:
			return Vector2(rng.randf_range(part.position.x, part.end.x), rng.randf_range(part.position.y, part.end.y))
	var last: Rect2 = parts[parts.size() - 1]
	return last.get_center()

func _rise(dt: float) -> void:
	var R: Array = RISERS[sim.map.world]
	var want := int(round(float(R[1]) * clampf((glow - float(R[0])) / (1.0 - float(R[0])), 0.0, 1.0)))
	rise_wait -= dt
	if dt > 0.0 and risers.size() < want and rise_wait <= 0.0:
		rise_wait = rng.randf_range(0.25, 0.7)
		var p := rise_point()
		if p.x >= 0.0:
			risers.append({"x": p.x, "y": p.y, "h": RISE_FROM, "v": rng.randf_range(RISE_SPEED[0], RISE_SPEED[1]), "sway": rng.randf() * TAU, "size": rng.randf_range(0.7, 1.25)})
	var mm := riser_batch.multimesh
	var core: Color = R[2]
	var halo: Color = R[3]
	var n := 0
	var i := risers.size() - 1
	while i >= 0:
		var L: Dictionary = risers[i]
		L["h"] = float(L["h"]) + float(L["v"]) * dt
		if float(L["h"]) >= RISE_TO:
			risers.remove_at(i)
		i -= 1
	for L in risers:
		if n >= mm.instance_count:
			break
		var h: float = L["h"]
		var k := smoothstep(RISE_FROM, RISE_FROM + 4.0, h) * (1.0 - smoothstep(RISE_TO - 4.0, RISE_TO, h))
		k *= 0.8 + 0.2 * sin(time * 2.3 + float(L["sway"]) * 3.0)
		var sway := Vector3(sin(time * 0.5 + float(L["sway"])) * 0.45, 0.0, cos(time * 0.37 + float(L["sway"]) * 1.7) * 0.35)
		var s := float(R[4]) * float(L["size"])
		mm.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3(s, s, s)), U.to3(L["x"], L["y"]) + Vector3(0.0, h, 0.0) + sway))
		mm.set_instance_color(n, Color(core.r, core.g, core.b, k))
		mm.set_instance_custom_data(n, Color(halo.r, halo.g, halo.b, 1.0))
		n += 1
	mm.visible_instance_count = n
