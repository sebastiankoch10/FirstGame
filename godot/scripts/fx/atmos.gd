class_name Atmos
extends RefCounted
## The air of a level, for the eye only (weather and atmos_fx of the GameMaker version, as its 3D levels show them):
## - the weather turns through its kinds on a fixed clock (weather_step); of its values the 3D levels show the wind,
##   which carries the motes (fog, rain and sun of the profile are 0 there or lit nothing in 3D);
## - motes around the camera (atmos_step): dust and pollen that only show where light falls, fireflies that glow on
##   their own; they drift, sway, wrap at the edge of the picture and thin out in a big horde;
## - pools of light of the shafts from the upper left (atmos_shafts) and a small light for some fireflies
##   (atmos_lights).
## Own random numbers (vfx_random of the template), so the draw of the game never changes. Units of the game logic.

## the weather of every level (level_forest_base, the base of all levels: weather {fog 0, rain 0, wind .1})
const PROFILE := {"fog": 0.0, "rain": 0.0, "wind": 0.1}
const KINDS := ["clear", "wind", "gust", "cloud", "light_rain", "heavy_rain", "light_rain", "clearing", "mist"]
const DURATIONS := [40.0, 28.0, 8.0, 15.0, 15.0, 45.0, 15.0, 25.0, 35.0]
const BLEND_TIME := 3.0           # the values follow their targets with 1 - exp(-dt / 3)
const WIND_DRIFT := 12.0          # units per second a mote moves with wind 1
## The motes of the forest (atmos_profile: the forest is its only profile since 29.11.2026, so every world has it):
## count, size (world pixels), drift, sway, strength; colours from style_base (the core of steel and of light; the
## fireflies the core and body of nature). fly: glows on its own.
const GROUPS := [
	{"kind": "dust", "n": 60, "size": 1.0, "vx": 6.0, "vy": 5.0, "sway": 10.0, "alpha": 0.9, "col": Color(1.0, 1.0, 1.0), "fly": false},
	{"kind": "pollen", "n": 30, "size": 1.0, "vx": 4.0, "vy": -3.0, "sway": 14.0, "alpha": 0.95, "col": Color(1.0, 1.0, 0.941), "fly": false},
	{"kind": "firefly", "n": 12, "size": 2.0, "vx": 0.0, "vy": 0.0, "sway": 26.0, "alpha": 1.0, "col": Color(0.949, 1.0, 0.847),
		"body": Color(0.424, 0.796, 0.227), "fly": true},
]
## Each world has its own air (Claude, 23.12.2026; the template shows the forest's everywhere): in the castle snow
## falls, in the sunken temple pale spores rise and glow, in the temple golden dust hangs in the light.
const WORLDS := {
	"nebelgrat": [
		{"kind": "snow", "n": 110, "size": 3.0, "vx": 9.0, "vy": 22.0, "sway": 9.0, "alpha": 1.0, "col": Color(0.93, 0.96, 1.0), "fly": false},
		{"kind": "flake", "n": 35, "size": 4.6, "vx": 14.0, "vy": 30.0, "sway": 14.0, "alpha": 1.0, "col": Color(1.0, 1.0, 1.0), "fly": false},
	],
	"schrein": [
		{"kind": "dust", "n": 40, "size": 1.0, "vx": 4.0, "vy": 3.0, "sway": 10.0, "alpha": 0.8, "col": Color(0.82, 0.93, 1.0), "fly": false},
		{"kind": "firefly", "n": 20, "size": 1.6, "vx": 1.0, "vy": -7.0, "sway": 16.0, "alpha": 0.9, "col": Color(0.82, 1.0, 0.96),
			"body": Color(0.2, 0.7, 0.66), "fly": true},
	],
	"tempel": [
		{"kind": "dust", "n": 75, "size": 1.0, "vx": 5.0, "vy": 3.0, "sway": 12.0, "alpha": 0.95, "col": Color(1.0, 0.91, 0.66), "fly": false},
		{"kind": "pollen", "n": 30, "size": 1.6, "vx": 3.0, "vy": -4.0, "sway": 16.0, "alpha": 0.9, "col": Color(1.0, 0.82, 0.45), "fly": false},
	],
	# the golden city: sand drifts on the evening wind and glints in the light; no fireflies in the desert
	"goldstadt": [
		{"kind": "dust", "n": 100, "size": 1.0, "vx": 16.0, "vy": 4.0, "sway": 10.0, "alpha": 0.9, "col": Color(1.0, 0.86, 0.56), "fly": false},
		{"kind": "pollen", "n": 40, "size": 1.6, "vx": 10.0, "vy": -3.0, "sway": 14.0, "alpha": 0.85, "col": Color(1.0, 0.78, 0.42), "fly": false},
	],
	# the desert of glass: sparks rise from the ember under the glass, fine violet dust of glass drifts on the storm
	"glaswueste": [
		{"kind": "dust", "n": 80, "size": 1.0, "vx": 20.0, "vy": 5.0, "sway": 9.0, "alpha": 0.9, "col": Color(0.78, 0.76, 1.0), "fly": false},
		{"kind": "ember", "n": 22, "size": 1.3, "vx": 7.0, "vy": -15.0, "sway": 13.0, "alpha": 0.85, "col": Color(1.0, 0.80, 0.52),
			"body": Color(1.0, 0.30, 0.06), "fly": true},
	],
}
## and its own lights: [the pools of the shafts, the small light of what glows in the air]; the storm lets the moon through
const AIR_LIGHT := {"glaswueste": [Color(0.55, 0.58, 1.0), Color(1.0, 0.36, 0.08)]}
var groups: Array = GROUPS          # set before the first fill (AtmosView.setup)

const EDGE := 8.0                 # the motes wrap 8 units beyond the picture
## The shafts: a pool on the ground every 430 units (one row a picture high), a quarter of them missing, warm.
const SHAFT_COL := Color(1.0, 0.871, 0.627)
const SHAFT_POOL := 0.6
const SHAFT_SPACING := 430.0
const SHAFT_ROW := 540.0          # the height of the picture: the template's pools lie 45-80 % down it
const SHAFT_ANGLE := 298.0
const SHAFT_WIDTH := 92.0
const FIREFLY_LIGHTS := 5
const FIREFLY_LIGHT_R := 34.0
const FIREFLY_LIGHT_COL := Color(0.722, 0.949, 0.478)   # the light of nature

var clock := 0.0                  # of the motes
var weather_clock := 0.0
var kind := "mist"
var index := 0
var remaining := 35.0
var fog := 0.04
var rain := 0.0
var wind := 0.12
var sun := 0.25
var target_fog := 0.07
var target_rain := 0.0
var target_wind := 0.15
var target_sun := 0.25
var transitions := 0
var share := 1.0                  # the part of the motes shown: a big horde thins them out
var count := 0
var mx := PackedFloat32Array()
var my := PackedFloat32Array()
var mh := PackedFloat32Array()    # height over the ground (Godot: they float, the template drew them on its picture)
var ph := PackedFloat32Array()
var sp := PackedFloat32Array()
var group := PackedInt32Array()
var rng := RandomNumberGenerator.new()

func _init() -> void:
	rng.seed = 26112026
	set_kind("mist", 35.0)       # weather_init

## weather_set: the targets of a kind of weather for its time.
func set_kind(k: String, duration: float) -> void:
	kind = k
	remaining = duration
	transitions += 1
	var p := PROFILE
	target_fog = p["fog"]
	target_rain = 0.0
	target_wind = p["wind"] * 0.25
	target_sun = 0.35
	match k:
		"clear":
			target_fog = p["fog"] * 0.3
			target_sun = 0.85
		"mist":
			target_fog = p["fog"] * 1.3
			target_sun = 0.25
		"wind":
			target_wind = p["wind"]
		"gust":
			target_wind = 1.0
			target_sun = 0.45
		"cloud":
			target_sun = 0.05
			target_fog = p["fog"] * 1.2
		"light_rain":
			target_rain = 0.35 * p["rain"]
			target_sun = 0.05
		"heavy_rain":
			target_rain = p["rain"]
			target_sun = 0.0
			target_wind = p["wind"] * 0.8
		"clearing":
			target_sun = 0.9
			target_fog = p["fog"] * 0.6

## weather_step: the next kind when the time of one runs out; the values follow their targets softly.
func weather_step(dt: float) -> void:
	weather_clock += dt
	remaining -= dt
	if remaining <= 0.0:
		index = (index + 1) % KINDS.size()
		set_kind(KINDS[index], DURATIONS[index])
	var blend := 1.0 - exp(-dt / BLEND_TIME)
	fog = lerpf(fog, target_fog, blend)
	rain = lerpf(rain, target_rain, blend)
	wind = lerpf(wind, target_wind, blend)
	sun = lerpf(sun, target_sun, blend)

## atmos_fill: the motes anew around the picture (view: the ground the camera sees, in units).
func fill(view: Rect2) -> void:
	count = 0
	for g in groups:
		count += maxi(2, int(g["n"]))
	mx.resize(count)
	my.resize(count)
	mh.resize(count)
	ph.resize(count)
	sp.resize(count)
	group.resize(count)
	var i := 0
	for gi in groups.size():
		var g: Dictionary = groups[gi]
		for k in maxi(2, int(g["n"])):
			mx[i] = rng.randf_range(view.position.x, view.end.x)
			my[i] = rng.randf_range(view.position.y, view.end.y)
			mh[i] = rng.randf_range(10.0, 50.0) if g["fly"] else rng.randf_range(14.0, 110.0)
			ph[i] = rng.randf() * 100.0
			sp[i] = rng.randf_range(0.6, 1.4)
			group[i] = gi
			i += 1

## One step of the air: the weather, then the motes (drift, sway, wind, wrap at the edge of the picture).
## enemies: the size of the horde (148 enemies keep about a third of the motes).
func step(dt: float, view: Rect2, enemies: int) -> void:
	weather_step(dt)
	if count == 0:
		fill(view)
	clock += dt
	share = clampf(1.25 - enemies / 160.0, 0.35, 1.0)
	var w := view.size.x + 2.0 * EDGE
	var h := view.size.y + 2.0 * EDGE
	var L := view.position.x - EDGE
	var R := view.end.x + EDGE
	var T := view.position.y - EDGE
	var B := view.end.y + EDGE
	var drift := wind * WIND_DRIFT
	for i in shown():
		var g: Dictionary = groups[group[i]]
		var t := clock * sp[i] + ph[i]
		mx[i] += (float(g["vx"]) * sp[i] + drift + float(g["sway"]) * sin(t * 0.9)) * dt
		my[i] += (float(g["vy"]) * sp[i] + float(g["sway"]) * 0.6 * cos(t * 1.3)) * dt
		# a mote that leaves the picture enters on the other side; a jump of the camera brings them all back
		if mx[i] < L or mx[i] > R:
			mx[i] = L + fposmod(mx[i] - L, w)
		if my[i] < T or my[i] > B:
			my[i] = T + fposmod(my[i] - T, h)

func shown() -> int:
	return ceili(count * share)

## How strongly a mote shows now: dust and pollen twinkle as they catch the light, a firefly glows and fades.
func strength(i: int) -> float:
	var g: Dictionary = groups[group[i]]
	var t := clock * sp[i] + ph[i]
	if g["fly"]:
		return clampf(0.5 + 0.6 * sin(t * 2.1), 0.0, 1.0)
	return float(g["alpha"]) * (0.45 + 0.55 * maxf(0.0, sin(t * 1.7)))

## vfx_hash of the template: a fixed number in -1..1 for a pair.
static func vhash(a: float, b: float) -> float:
	var v := sin(a * 12.9898 + b * 78.233) * 43758.5453
	return (v - floorf(v)) * 2.0 - 1.0

## The pools of the shafts in a part of the land: {x, y, r, k} (k the strength of its light). Each cell of 430 / 0.9
## by 540 units has one with three chances in four, as in the template; Godot anchors them on the ground (the template
## let them ride along with its picture from top to bottom, which in 3D reads as light that follows her).
func shafts(area: Rect2) -> Array:
	var out: Array = []
	var cw := SHAFT_SPACING / 0.9
	for cx in range(floori(area.position.x / cw) - 1, ceili(area.end.x / cw) + 1):
		for cy in range(floori(area.position.y / SHAFT_ROW) - 1, ceili(area.end.y / SHAFT_ROW) + 1):
			var k := float(cx * 131 + cy)
			var hh := vhash(k, 77.0) * 0.5 + 0.5
			if hh < 0.25:
				continue
			var w := SHAFT_WIDTH * (0.7 + 0.6 * hh)
			var gx := cx * cw + vhash(k, 13.0) * 120.0
			var gy := cy * SHAFT_ROW + SHAFT_ROW * (0.45 + 0.35 * (vhash(k, 29.0) * 0.5 + 0.5))
			var breathe := 0.75 + 0.25 * sin(clock * 0.35 + k * 1.7)
			var ang := deg_to_rad(SHAFT_ANGLE + 4.0 * sin(clock * 0.12 + k) + 180.0)
			var x := gx + cos(ang) * w * 0.5          # lengthdir: y grows to the south
			var y := gy - sin(ang) * w * 0.5
			var r := w * 1.9
			if x + r < area.position.x or x - r > area.end.x or y + r < area.position.y or y - r > area.end.y:
				continue
			out.append({"x": x, "y": y, "r": r, "k": SHAFT_POOL * breathe * (0.6 + 0.4 * hh)})
	return out

## The fireflies that carry a small light now: at most five, the glowing ones (atmos_lights): [index, strength].
func firefly_lights() -> Array:
	var out: Array = []
	for i in shown():
		if out.size() >= FIREFLY_LIGHTS:
			break
		if not groups[group[i]]["fly"]:
			continue
		var glow := strength(i)
		if glow >= 0.2:
			out.append([i, 0.55 * glow])
	return out
