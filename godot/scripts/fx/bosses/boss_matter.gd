class_name BossMatter
extends RefCounted
## What the attacks of the bosses are made of (Boss-Design E6): for every matter how its signs glow on the ground, what
## it leaves there, and what its body is. Rows of the tables of shaders/boss_ground.gdshader; the names are those a
## boss gives its onslaught (BossDef.mats) and its walls (BossWalls).

enum {FIRE, ICE, MIRE, SILK, GLASS, MOON, NIGHT, ASH, RUNE, GRIEF, STORM, THORN, WATER, REALM, COUNT}
const NAMES := {"fire": FIRE, "ice": ICE, "mire": MIRE, "silk": SILK, "glass": GLASS, "moon": MOON, "night": NIGHT, "ash": ASH,
	"rune": RUNE, "grief": GRIEF, "storm": STORM, "thorn": THORN, "water": WATER, "realm": REALM}
const ROWS := 16                  # the size of the shader's tables
## The last row, REALM, is the light of a Zwischenlevel (picture_realm.gd): it has no colours of its own but those of its
## world, put on with the level (dress).
const REALMS := {
	"wald": {"hot": Color(0.55, 2.30, 1.50), "deep": Color(0.02, 0.30, 0.20), "left": Color(0.012, 0.040, 0.030, 0.62), "lamp": Color(0.46, 1.0, 0.74),
		"tone": Color(0.34, 0.92, 0.62), "pale": Color(0.92, 1.0, 0.80), "flame": Color(0.26, 0.95, 0.60), "haze": Color(0.16, 0.34, 0.27, 0.26)},
	"tempel": {"hot": Color(1.10, 2.10, 1.30), "deep": Color(0.10, 0.28, 0.16), "left": Color(0.030, 0.040, 0.028, 0.60), "lamp": Color(0.74, 1.0, 0.70),
		"tone": Color(0.55, 0.90, 0.58), "pale": Color(1.0, 0.98, 0.80), "flame": Color(0.50, 0.95, 0.55), "haze": Color(0.36, 0.40, 0.30, 0.24)},
	"schrein": {"hot": Color(0.55, 1.70, 2.40), "deep": Color(0.03, 0.18, 0.36), "left": Color(0.014, 0.034, 0.052, 0.60), "lamp": Color(0.46, 0.86, 1.0),
		"tone": Color(0.36, 0.76, 0.98), "pale": Color(0.86, 0.96, 1.0), "flame": Color(0.28, 0.78, 1.0), "haze": Color(0.30, 0.42, 0.50, 0.24)},
	"nebelgrat": {"hot": Color(1.25, 1.65, 2.50), "deep": Color(0.12, 0.18, 0.40), "left": Color(0.050, 0.060, 0.085, 0.56), "lamp": Color(0.72, 0.84, 1.0),
		"tone": Color(0.66, 0.78, 1.0), "pale": Color(0.96, 0.98, 1.0), "flame": Color(0.58, 0.74, 1.0), "haze": Color(0.62, 0.68, 0.78, 0.22)},
	"glaswueste": {"hot": Color(2.10, 0.72, 2.20), "deep": Color(0.34, 0.04, 0.34), "left": Color(0.036, 0.014, 0.044, 0.66), "lamp": Color(1.0, 0.52, 0.96),
		"tone": Color(0.92, 0.42, 0.90), "pale": Color(1.0, 0.84, 0.92), "flame": Color(0.95, 0.34, 0.86), "haze": Color(0.32, 0.20, 0.34, 0.26)},
	"goldstadt": {"hot": Color(2.50, 1.75, 0.60), "deep": Color(0.58, 0.28, 0.04), "left": Color(0.060, 0.042, 0.018, 0.60), "lamp": Color(1.0, 0.80, 0.42),
		"tone": Color(1.0, 0.76, 0.30), "pale": Color(1.0, 0.94, 0.72), "flame": Color(1.0, 0.72, 0.24), "haze": Color(0.52, 0.42, 0.26, 0.22)},
}
## The light of the signs.
static var HOT: Array[Color] = [Color(2.6, 1.05, 0.26), Color(0.55, 1.12, 1.62), Color(0.50, 1.00, 0.14), Color(1.15, 0.98, 1.08), Color(2.3, 1.75, 0.95),
	Color(1.15, 0.85, 1.85), Color(0.85, 0.42, 1.9), Color(2.6, 0.62, 0.22), Color(2.4, 1.55, 0.48), Color(2.0, 0.34, 0.42),
	Color(0.95, 1.65, 2.5), Color(1.05, 0.78, 0.20), Color(0.50, 1.30, 1.50), Color.WHITE]
## The ground under the blow.
static var DEEP: Array[Color] = [Color(0.62, 0.075, 0.008), Color(0.08, 0.30, 0.52), Color(0.085, 0.17, 0.018), Color(0.30, 0.22, 0.32), Color(0.52, 0.20, 0.26),
	Color(0.20, 0.10, 0.46), Color(0.13, 0.03, 0.34), Color(0.62, 0.035, 0.03), Color(0.60, 0.25, 0.035), Color(0.46, 0.018, 0.06),
	Color(0.12, 0.30, 0.62), Color(0.13, 0.085, 0.018), Color(0.03, 0.15, 0.19), Color.WHITE]
## What stays: its colour, how much it covers.
static var LEFT: Array[Color] = [Color(0.020, 0.014, 0.012, 0.86), Color(0.40, 0.54, 0.68, 0.46), Color(0.040, 0.058, 0.014, 0.80), Color(0.62, 0.56, 0.60, 0.40),
	Color(0.085, 0.070, 0.055, 0.58), Color(0.050, 0.045, 0.062, 0.74), Color(0.010, 0.008, 0.020, 0.84), Color(0.115, 0.102, 0.098, 0.62),
	Color(0.060, 0.045, 0.022, 0.62), Color(0.075, 0.010, 0.016, 0.72), Color(0.030, 0.030, 0.036, 0.72), Color(0.050, 0.028, 0.016, 0.74),
	Color(0.020, 0.050, 0.060, 0.42), Color.WHITE]
## 0 the ground cracks, 1 ferns grow over it (rime, web), 2 it stands in a pool.
const FROST: Array[float] = [0.0, 1.0, 2.0, 1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 2.0, 0.0]
## Its light on the world.
static var LAMP: Array[Color] = [Color(1.0, 0.50, 0.18), Color(0.50, 0.80, 1.0), Color(0.62, 0.95, 0.28), Color(0.95, 0.86, 0.95), Color(1.0, 0.84, 0.56),
	Color(0.72, 0.62, 1.0), Color(0.56, 0.32, 1.0), Color(1.0, 0.36, 0.16), Color(1.0, 0.74, 0.34), Color(1.0, 0.26, 0.30),
	Color(0.55, 0.82, 1.0), Color(0.92, 0.74, 0.34), Color(0.40, 0.85, 0.95), Color.WHITE]
## How it stands in the world: flame (one closed fire), shard (it breaks out of the ground), ooze (it wells up and
## splashes), web (threads), light (shafts of light), bolt (it strikes from the sky).
const BODY: Array[String] = ["flame", "shard", "ooze", "web", "light", "shard", "flame", "flame", "light", "flame", "bolt", "shard", "ooze", "light"]
## Its body and its tips as a painter picks them; flames take the first, what is thrown the second.
static var TONE: Array[Color] = [Color(1.0, 0.45, 0.12), Color(0.34, 0.66, 0.92), Color(0.40, 0.66, 0.10), Color(0.90, 0.84, 0.88), Color(1.0, 0.78, 0.44),
	Color(0.24, 0.215, 0.27), Color(0.40, 0.17, 0.92), Color(1.0, 0.30, 0.11), Color(1.0, 0.68, 0.22), Color(0.92, 0.13, 0.20),
	Color(0.42, 0.74, 1.0), Color(0.20, 0.075, 0.05), Color(0.36, 0.62, 0.68), Color.WHITE]
static var PALE: Array[Color] = [Color(1.0, 0.52, 0.12), Color(0.74, 0.92, 1.0), Color(0.74, 0.96, 0.34), Color(1.0, 0.97, 0.98), Color(1.0, 0.93, 0.78),
	Color(0.52, 0.47, 0.58), Color(0.72, 0.50, 1.0), Color(1.0, 0.48, 0.20), Color(1.0, 0.86, 0.50), Color(1.0, 0.52, 0.54),
	Color(0.80, 0.93, 1.0), Color(0.62, 0.24, 0.15), Color(0.78, 0.92, 0.95), Color.WHITE]
## The colour of its flames and streams.
static var FLAME: Array[Color] = [Color(1.0, 0.45, 0.12), Color(0.35, 0.72, 1.0), Color(0.48, 0.78, 0.14), Color(0.92, 0.80, 0.94), Color(1.0, 0.80, 0.46),
	Color(0.62, 0.54, 0.82), Color(0.46, 0.20, 1.0), Color(1.0, 0.30, 0.11), Color(1.0, 0.68, 0.22), Color(0.96, 0.14, 0.22),
	Color(0.45, 0.76, 1.0), Color(0.72, 0.22, 0.12), Color(0.38, 0.74, 0.82), Color.WHITE]
## What hangs in the air after it: smoke, mist, vapour, dust.
static var HAZE: Array[Color] = [Color(0.07, 0.052, 0.045, 0.40), Color(0.62, 0.80, 0.93, 0.22), Color(0.20, 0.29, 0.07, 0.34), Color(0.80, 0.74, 0.80, 0.22),
	Color(0.80, 0.70, 0.56, 0.18), Color(0.34, 0.31, 0.38, 0.34), Color(0.05, 0.03, 0.09, 0.44), Color(0.26, 0.235, 0.225, 0.36),
	Color(0.42, 0.33, 0.20, 0.22), Color(0.16, 0.04, 0.055, 0.36), Color(0.30, 0.34, 0.40, 0.24), Color(0.20, 0.13, 0.09, 0.34),
	Color(0.70, 0.82, 0.86, 0.26), Color.WHITE]
## How much its pieces shine (1 ice, 0 dull rock).
const SHINE: Array[float] = [1.0, 1.0, 0.5, 0.9, 1.0, 0.10, 0.8, 1.0, 1.0, 1.0, 1.0, 0.16, 0.8, 1.0]
## Its sounds: a blow, a great blow, an impact.
const CUES := [["e_fire_cast", "e_fire_big", "e_fire_big"], ["e_ice_cast", "e_ice_big", "e_ice_hit"], ["swamp_spit", "swamp_mud", "swamp_spores"],
	["w_bow_shot", "w_heavy_hit", "w_arrow_hit"], ["e_light_cast", "e_light_big", "e_ice_hit"], ["e_earth_cast", "e_earth_big", "e_earth_hit"],
	["e_dark_cast", "e_dark_big", "e_dark_hit"], ["e_fire_cast", "e_fire_big", "e_fire_hit"], ["e_light_cast", "e_light_big", "e_light_hit"],
	["e_dark_cast", "e_dark_big", "e_dark_hit"], ["e_bolt_cast", "e_bolt_big", "e_bolt_hit"], ["swamp_roots", "e_earth_big", "swamp_roots"],
	["hydra_water", "hydra_geyser", "hydra_water"], ["e_light_cast", "e_light_big", "e_earth_big"]]

## Puts the colours of a world on the light of its Zwischenlevel.
static func dress(world: String) -> void:
	var R: Dictionary = REALMS.get(world, REALMS["wald"])
	for row in [[HOT, "hot"], [DEEP, "deep"], [LEFT, "left"], [LAMP, "lamp"], [TONE, "tone"], [PALE, "pale"], [FLAME, "flame"], [HAZE, "haze"]]:
		(row[0] as Array)[REALM] = R[row[1]]

## The bright heart of a piece of it, and the light round that heart.
static func core(mat: int) -> Color:
	if mat == FIRE:
		return Color(3.4, 2.0, 0.85)
	if mat == ICE:
		return Color(1.4, 2.4, 3.2)
	return (HOT[mat] as Color).lerp(Color(2.4, 2.4, 2.4), 0.35) * 1.15

static func halo(mat: int) -> Color:
	if mat == FIRE:
		return Color(0.8, 0.24, 0.05)
	if mat == ICE:
		return Color(0.12, 0.35, 0.6)
	return (HOT[mat] as Color) * 0.28

static func of(name: String) -> int:
	return NAMES.get(name, FIRE)
