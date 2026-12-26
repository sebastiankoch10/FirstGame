extends BossDef
## Der Chor, the Hydra of the sunken temple (K81 package 3 part 4; Boss-Design E4; scripts/hydra_boss, hydra_attacks and the
## written fight of the GameMaker version, every number unchanged). The end boss of the temple: seven drowned priests grown together in one
## robe (user 24.12.2026) in a pool at the boss point of the hall. Five of them fight on long necks that spring after
## their heads: three are awake at first, a sleeping one hangs over the robe and cannot be hit until it wakes. Two stand
## behind them and never fight: the young one sings, the one who locked the gate is silent, his lips sewn, until
## the Vernichtungsangriff tears them open. In front lies a half circle
## of the pool as its arena. Once the heroine stands in it the flood rises round it: its touch hurts and holds her. Eight
## mechanics built from the shared blocks (circle, ring, line, cone; the flood and the bite are its own rule), three
## phases at 70 and 35 % with heads that fall silent and wake, the storm flood as its intermission (dived, out of reach), the
## shrinking arena and its Vernichtungsangriff "Ertrinkender Saal". The heads, the necks and the pictures of the attacks
## (H.fx, read by the view) are kept here, so every run is the same.

const POOL := Vector2(310.0, 112.0)        # half axes of the pool round the boss point
const ARENA_DY := 60.0                     # middle of the arena's diameter south of the boss point
const ARENA_R := 320.0
const WADE := 26.0                         # how far the heroine gets into the water
const CONTACT_TICK := 0.6
const BOARD := [94.08, 93.7, 36.0]         # cells on the floor tiles of the hall: width, depth, first row south of the diameter
## The golden collars of the robe the necks leave (x, y on the ground, height), where the heads rest and where they sleep.
const ROOTS := [[-72.0, 44.0, 98.0], [0.0, 44.0, 119.0], [76.0, 44.0, 100.0], [-130.0, 44.0, 86.0], [137.0, 44.0, 74.0]]
const REST := [[-215.0, 108.0, 214.0], [0.0, 128.0, 262.0], [215.0, 108.0, 214.0], [-320.0, 80.0, 166.0], [320.0, 80.0, 166.0]]
const SLEEP := [[-96.0, 46.0, 34.0], [-40.0, 54.0, 30.0], [100.0, 46.0, 34.0], [-150.0, 56.0, 26.0], [158.0, 56.0, 24.0]]
const REAR := [{"root": [-40.0, 40.0, 76.0], "rest": [-62.0, 2.0, 128.0]}, {"root": [42.0, 40.0, 76.0], "rest": [60.0, 0.0, 128.0]}]
const NECK_IN := 40.0                      # a neck ends this far over the joint under the jaw, hidden by its head
const REAR_SIZE := 0.74                    # the two behind are smaller
const SCREEN := Vector3(2.0, 1.58, 1.22)   # pixels at 1080 lines of a world unit: across, along the ground, up
## The inner control points of a neck [out, up from its start, out from its end, down from its end] in screen pixels, by
## where its head stands: BEND_X outward from its collar, BEND_Y below it (tests/tools/bildki/chor_hals.py).
const BEND_X := [-580.0, -400.0, -270.0, -170.0, -85.0, 0.0, 85.0, 170.0, 270.0, 400.0, 600.0]
const BEND_Y := [-480.0, -330.0, -220.0, -130.0, -60.0, 0.0, 50.0, 110.0, 190.0, 290.0, 420.0]
const BEND := [
	[[0, 256, -42, 246], [0, 249, -40, 237], [0, 211, -27, 184], [0, 181, -17, 141], [0, 156, -8, 106], [0, 131, 0, 71], [0, 156, 8, 106], [0, 181, 17, 142], [0, 211, 27, 183], [0, 249, 40, 237], [0, 256, 42, 246]],
	[[0, 256, -42, 246], [0, 250, -40, 237], [0, 211, -27, 183], [0, 181, -17, 142], [0, 155, -8, 106], [0, 131, 0, 71], [0, 156, 8, 106], [0, 181, 17, 141], [0, 211, 27, 184], [0, 249, 40, 237], [0, 256, 42, 246]],
	[[0, 256, -42, 246], [0, 249, -40, 237], [0, 211, -27, 183], [0, 181, -17, 141], [0, 156, -8, 106], [0, 131, 0, 71], [0, 156, 8, 106], [0, 181, 17, 141], [0, 211, 27, 183], [0, 249, 40, 237], [0, 256, 42, 246]],
	[[0, 256, -41, 246], [0, 248, -38, 236], [-1, 210, -24, 179], [-2, 180, -18, 135], [-3, 154, -9, 103], [0, 131, 0, 71], [3, 154, 9, 103], [2, 180, 17, 135], [1, 210, 24, 179], [0, 248, 37, 236], [0, 256, 41, 246]],
	[[-5, 259, -27, 227], [-9, 247, -25, 202], [-22, 216, -26, 156], [-28, 183, -29, 100], [-43, 153, -24, 64], [-1, 132, 2, 64], [42, 153, 26, 64], [28, 183, 30, 101], [22, 216, 26, 156], [9, 247, 25, 202], [4, 260, 26, 227]],
	[[-22, 232, 104, 74], [-30, 209, 88, 52], [-35, 183, 48, 13], [-33, 155, 3, -23], [-41, 130, -18, -38], [-22, 121, 40, -8], [29, 136, 42, -34], [31, 158, 6, -18], [34, 185, -43, 16], [30, 210, -87, 54], [22, 235, -105, 77]],
	[[-32, 214, 182, -34], [-35, 186, 155, -53], [-29, 158, 89, -84], [-11, 133, 6, -108], [56, 171, -94, -145], [-100, 262, 252, -144], [-45, 206, 132, -135], [15, 143, 10, -97], [32, 163, -81, -77], [37, 189, -152, -47], [33, 218, -184, -30]],
	[[-35, 208, 205, -117], [-35, 178, 169, -136], [-24, 148, 91, -171], [-3, 128, -10, -189], [24, 148, -124, -178], [-48, 225, 282, -159], [-15, 174, 158, -166], [10, 139, 23, -176], [28, 154, -83, -162], [38, 183, -166, -128], [37, 214, -205, -110]],
	[[-35, 212, 192, -196], [-33, 182, 152, -220], [-20, 150, 67, -264], [2, 129, -38, -287], [17, 134, -144, -273], [-9, 170, 288, -218], [-5, 150, 175, -255], [5, 140, 48, -274], [24, 156, -60, -256], [37, 187, -148, -210], [37, 218, -190, -184]],
	[[-35, 222, 167, -275], [-35, 194, 122, -311], [-22, 161, 31, -367], [1, 138, -73, -397], [18, 131, -164, -400], [-14, 156, 299, -360], [-7, 150, 199, -376], [6, 149, 83, -382], [26, 168, -24, -356], [40, 201, -115, -298], [37, 230, -163, -260]],
	[[-35, 244, 142, -337], [-48, 222, 84, -390], [-37, 193, -15, -454], [-15, 168, -117, -498], [2, 148, -185, -525], [-1, 163, 309, -497], [9, 174, 235, -484], [24, 182, 130, -474], [43, 201, 22, -437], [53, 229, -77, -372], [37, 252, -136, -317]]]
const SONG := 8.8                          # a phrase of their song every so many seconds
const LOCKED := 1                          # which of the two behind has the sewn lips
const ELEMENTS := ["ice", "lightning", "dark", "ice", "lightning"]
const EL_INDEX := {"ice": 1, "lightning": 2, "dark": 6}   # FxAbilities.EL_NAMES
const HEADS := 3
const STIFF := 6.0
const REACH := 560.0                       # a bite reaches this far from the root of its neck
const HIT_HEAD := 40.0
const HIT_NECK := 22.0
const STEPS := 32                          # the head turns in 11.25 degree steps
const MOUTH_CLOSED := [17.0, 30.0]         # distance and height of the mouth from the joint under the jaw
const MOUTH_OPEN := [19.0, 24.0]
const HIT_CLOSED := 46.6                   # the hit shape of a head lies this far in front of its joint
const HIT_OPEN := 39.2
const CURRENT := 520.0                     # the current that carries her into the arena (px/s)
const BODY_PARTS := [[-110.0, -50.0, 75.0], [0.0, -50.0, 75.0], [110.0, -50.0, 75.0]]   # the body's box (170 x 110) as circles
const BITE_R := 46.0
const PERFECT := 0.3                       # FOE_HEAVY_PERFECT
## hydra_abilities: key, name, warning, active, damage, radius (damage before the scaling of its encounter)
const TABLE := {
	"row": ["Kopfreihe", 1.8, 0.22, 38.0, 78.0], "wave": ["Ringwelle", 1.9, 1.15, 42.0, 115.0],
	"geyser": ["Geysir", 2.0, 0.45, 42.0, 150.0], "cross": ["Kreuzatem", 1.7, 0.8, 36.0, 70.0],
	"checker": ["Schachbrett der Tiefe", 1.7, 0.3, 38.0, 120.0], "bite": ["Schwerer Biss", 1.45, 0.12, 64.0, 46.0],
	"mist": ["Nebel der Dunkelheit", 1.3, 1.6, 14.0, 45.0], "flood": ["Steigende Flut", 1.4, 4.1, 14.0, 120.0]}
const MATTER := {"ice": "ice", "lightning": "storm", "dark": "night"}      # what the breath of a head is made of (BossMatter)
## Its plain strikes and its task (Boss-Design E6; user 25.12.2026). The damage of the strikes is that of the volleys of
## the court bosses, that of the task that of their slams.
const STRIKE_DMG := 20.0
const JAB := {"warn": 0.8, "r": 62.0}
const SPIT := {"warn": 0.85, "wide": 52.0, "long": 760.0}
const BREATH := {"warn": 3.0, "throw": 0.5, "brim": 0.21, "gape": 2.5, "maw": 0.36, "dmg": 42.0}

func _init() -> void:
	id = "hydra"
	name = "DER CHOR"
	base_hp = 9200.0
	radius = 170.0
	height = 110.0
	bar_h = -30.0                          # the name of its attack stands on its robe, not over its faces
	contact = 0.0
	death = 2.4
	enrage_name = "Ertrinkender Saal"
	enrage_at = 150.0                      # DULT_ENRAGE, from its shrinking arena in the last phase on
	cut_in_windup = true
	mats = ["water", "ice", "storm", "night"]
	abilities = []
	for k in ["row", "wave", "geyser", "cross", "checker", "bite", "mist", "flood"]:
		abilities.append([k, TABLE[k][0]])

## Phases at 70 and 35 % (boss_encounter_phase for the hydra).
func phase_of(share: float) -> int:
	return 3 if share <= 0.35 else (2 if share <= 0.7 else 1)

func home(sim) -> Vector2:
	return sim.map.boss

# ---------------------------------------------------------------- the figure (hydra_init, hydra_step)

func setup(sim, b: Dictionary) -> void:
	var bp: Vector2 = sim.map.boss
	b["x"] = bp.x
	b["y"] = bp.y
	b["unlocked"] = 9                      # the end boss shows every attack
	var H := {"bx": bp.x, "by": bp.y, "clock": 0.0, "necks": [], "sunk": 0.0, "dive": 0.0, "atk": {}, "fx": [], "ev": [],
		"perfect_n": 0, "song": 2.5}
	for i in ROOTS.size():
		var r: Array = ROOTS[i]
		var t: Array = REST[i]
		var up := i < HEADS
		if not up:
			t = SLEEP[i]
		H["necks"].append({"rx": bp.x + r[0], "ry": bp.y + r[1], "rz": r[2], "hx": bp.x + t[0], "hy": bp.y + t[1] - (30.0 if up else 0.0),
			"hh": t[2] - (110.0 if up else 0.0), "vx": 0.0, "vy": 0.0, "vh": 0.0, "yaw": 270.0, "vyaw": 0.0, "open": false, "el": EL_INDEX[ELEMENTS[i]],
			"elk": ELEMENTS[i], "alive": up, "act": {}, "mx": 0.0, "my": 0.0, "mh": 0.0, "fr": frame(270.0), "wet": false, "fall": -1.0,
			"grow": -1.0, "doze": 0.0 if up else 1.0, "drop": 0.0, "size": 1.0, "side": -1.0 if r[0] <= 0 else 1.0})
	H["rear"] = []
	for q in REAR:
		var r: Array = q["root"]
		var t: Array = q["rest"]
		H["rear"].append({"rx": bp.x + r[0], "ry": bp.y + r[1], "rz": r[2], "hx": bp.x + t[0], "hy": bp.y + t[1], "hh": t[2], "vx": 0.0, "vy": 0.0,
			"vh": 0.0, "yaw": 270.0, "vyaw": 0.0, "open": false, "fr": frame(270.0), "doze": 0.0, "drop": 0.0, "size": REAR_SIZE,
			"side": -1.0 if r[0] <= 0 else 1.0})
	H["arena"] = {"cx": bp.x, "cy": bp.y + ARENA_DY, "r": ARENA_R, "base": ARENA_R, "base0": ARENA_R, "on": false, "rise": 0.0,
		"surge": 0.0, "keys": [], "skeys": [], "next_hit": 0.0, "shrink": {}, "drown": false}
	b["hyd"] = H
	_layout(b)
	if not sim.bosses.test.is_empty():         # the test mode puts her in front of the pool (hydra_test_place)
		sim.hero.x = bp.x
		sim.hero.y = bp.y + 260.0

static func frame(yaw: float) -> int:
	return posmod(int(roundf(yaw / (360.0 / STEPS))), STEPS)

## Mouth of a head in the world (hydra_parts_data mouth3d): distance and height from the neck joint by its frame.
static func mouth(k: Dictionary) -> Vector3:
	var M: Array = MOUTH_OPEN if k["open"] else MOUTH_CLOSED
	var a := float(k["fr"]) * 360.0 / STEPS
	return Vector3(float(k["hx"]) + U.ldx(M[0], a), float(k["hy"]) + U.ldy(M[0], a), float(k["hh"]) + float(M[1]))

func tick(sim, b: Dictionary) -> void:
	_step(sim, b, U.DT)

func dying(sim, b: Dictionary) -> void:
	_step(sim, b, U.DT)

func move(_sim, b: Dictionary) -> void:
	var H: Dictionary = b["hyd"]
	b["x"] = H["bx"]                         # spells that pull or push leave it in its pool
	b["y"] = H["by"]

func _step(sim, b: Dictionary, dt: float) -> void:
	var H: Dictionary = b["hyd"]
	var hero: Hero = sim.hero
	var dying_now: bool = b["dying"]
	H["clock"] = float(H["clock"]) + dt
	var now: float = H["clock"]
	if dying_now and (not (H["atk"] as Dictionary).is_empty() or not (H["ev"] as Array).is_empty()):
		_clear(sim, b)
	_attack_step(sim, b)
	_arena_step(sim, b, dt)
	_fx_step(H)
	var air: bool = b["air"]
	H["dive"] = clampf(float(H["dive"]) + (dt / 1.2 if air else -dt / 1.4), 0.0, 1.0)
	var sunk: float = clampf(float(b["death_t"]) / death, 0.0, 1.0) if dying_now else float(H["dive"])
	sunk = sunk * sunk * (3.0 - 2.0 * sunk)
	H["sunk"] = sunk
	var drown: bool = H["arena"]["drown"] and not dying_now
	if dying_now and float(H["song"]) < 1e8:       # its last song is a scream
		H["song"] = 1e9
		_voice(sim, b, "drown")
	elif now >= float(H["song"]):                  # they sing on through the fight
		H["song"] = now + SONG
		if not air and not drown:
			_voice(sim, b, "sing")
	var necks: Array = H["necks"]
	for i in necks.size():
		var k: Dictionary = necks[i]
		var r: Array = REST[i]
		var ph := now + i * 1.9
		var open := drown                          # the drowning hall: they all scream
		var s := STIFF
		var tx: float = float(H["bx"]) + r[0] + 9.0 * sin(ph * 1.1)
		var ty: float = float(H["by"]) + r[1] + 5.0 * sin(ph * 0.8)
		var th: float = r[2] + 10.0 * sin(ph * 1.6)
		var yaw := U.pdir(k["hx"], k["hy"], hero.x, hero.y)
		# under water a head goes into the pool beside its collar, far enough back that none sinks over the dry floor
		var px: float = float(k["rx"]) + 46.0 * signf(ROOTS[i][0])
		var py: float = float(k["ry"]) - 26.0
		var sleeps: bool = not k["alive"] or k["fall"] >= 0.0 or now < float(k["grow"])
		if dying_now:
			th = -150.0
			s = 2.2
			k["act"] = {}
			open = true
			tx = px
			ty = py
		elif air:                                  # dived
			th = -150.0                            # down to its crown
			s = 2.6
			tx = px
			ty = py
		elif sleeps:                               # it falls silent: the neck goes limp, the head sinks onto the robe
			tx = float(H["bx"]) + float(SLEEP[i][0]) + 2.0 * sin(ph * 0.7)
			ty = float(H["by"]) + float(SLEEP[i][1])
			th = float(SLEEP[i][2]) + 3.0 * sin(ph * 1.2)
			s = 2.6
			yaw = 270.0
			open = false
			if k["fall"] >= 0.0 and now - float(k["fall"]) >= 2.2:
				k["alive"] = false
				k["fall"] = -1.0
				k["act"] = {}
		elif not (k["act"] as Dictionary).is_empty():
			var p: Dictionary = _pose_heavy(k, now, hero) if k["act"]["type"] == "bite" else _pose_keys(k, now, [tx, ty, th, yaw])
			if not p.is_empty():
				tx = p["x"]
				ty = p["y"]
				th = p["h"]
				yaw = p["yaw"]
				open = p["open"]
				s = p["stiff"]
			if now >= float(k["act"].get("te", 0.0)):
				k["act"] = {}
		elif now < float(k["grow"]) + 0.9:         # it wakes: the head comes up slowly
			s = 3.4
		k["doze"] = move_toward(float(k["doze"]), 1.0 if sleeps and not dying_now else 0.0, dt / 1.1)
		k["drop"] = 190.0 * sunk
		_spring(k, tx, ty, th, yaw, s, dt)
		k["open"] = open
		# a head that breaks the waterline throws up water right there (a little hysteresis)
		var wl := 0.0
		var crossed: bool = float(k["hh"]) > wl + 4.0 if k["wet"] else float(k["hh"]) < wl - 4.0
		if crossed:
			k["wet"] = not k["wet"]
			_splash(H, float(k["hx"]), float(k["hy"]), 24, 260.0 if absf(k["vh"]) > 150.0 else 200.0, 8.0)
		_turn(k)
	for i in (H["rear"] as Array).size():          # the two behind only watch her; they go under with the robe
		var k: Dictionary = H["rear"][i]
		var t: Array = REAR[i]["rest"]
		var ph := now * 0.8 + 5.0 + i * 2.3
		k["drop"] = 330.0 * minf(1.0, sunk * 1.6)      # they go first: none stays in the air once the robe is gone
		_spring(k, float(H["bx"]) + t[0] + 7.0 * sin(ph), float(H["by"]) + t[1], t[2] + 7.0 * sin(ph * 1.7) - float(k["drop"]),
			U.pdir(k["hx"], k["hy"], hero.x, hero.y), 4.0, dt)
		k["open"] = drown or dying_now
		_turn(k)
	_layout(b)

## The picture of a head turns in steps, with a little hysteresis.
static func _turn(k: Dictionary) -> void:
	var st := 360.0 / STEPS
	if absf(U.adiff(k["yaw"], float(k["fr"]) * st)) > st * 0.7:
		k["fr"] = frame(k["yaw"])

## Critically damped springs for the head (position, height, facing), sub-stepped so a fast strike stays stable.
static func _spring(k: Dictionary, tx: float, ty: float, th: float, yaw: float, s: float, dt: float) -> void:
	var n := 3 if s > 12.0 else 1
	var h := minf(dt, 0.05) / n
	var sy := maxf(s, 9.0)
	for _r in n:
		k["vx"] = float(k["vx"]) + (s * s * (tx - float(k["hx"])) - 2.0 * s * float(k["vx"])) * h
		k["hx"] = float(k["hx"]) + float(k["vx"]) * h
		k["vy"] = float(k["vy"]) + (s * s * (ty - float(k["hy"])) - 2.0 * s * float(k["vy"])) * h
		k["hy"] = float(k["hy"]) + float(k["vy"]) * h
		k["vh"] = float(k["vh"]) + (s * s * (th - float(k["hh"])) - 2.0 * s * float(k["vh"])) * h
		k["hh"] = float(k["hh"]) + float(k["vh"]) * h
		k["vyaw"] = float(k["vyaw"]) + (sy * sy * U.adiff(yaw, k["yaw"]) - 2.0 * sy * float(k["vyaw"])) * h
		k["yaw"] = float(k["yaw"]) + float(k["vyaw"]) * h

## Control points of a neck (cubic curve; x, y on the ground, z its height) from the middle of its collar into the middle
## of its head: looked up by where the head stands in the picture (BEND), so no neck folds over itself. The arch over
## a head below its collar swings to the side that head is on.
static func curve(k: Dictionary) -> Array:
	var size: float = k["size"]
	var out: float = k["side"]
	var a := Vector3(k["rx"], k["ry"], float(k["rz"]) - float(k["drop"]))
	var z := Vector3(k["hx"], k["hy"], float(k["hh"]) + NECK_IN * size)
	var x := (z.x - a.x) * out * SCREEN.x / size
	var y := ((z.y - a.y) * SCREEN.y - (z.z - a.z) * SCREEN.z) / size
	var i := clampi(BEND_X.bsearch(x) - 1, 0, BEND_X.size() - 2)
	var j := clampi(BEND_Y.bsearch(y) - 1, 0, BEND_Y.size() - 2)
	var u := clampf(inverse_lerp(BEND_X[i], BEND_X[i + 1], x), 0.0, 1.0)
	var v := clampf(inverse_lerp(BEND_Y[j], BEND_Y[j + 1], y), 0.0, 1.0)
	var p: Array = []
	for q in 4:
		p.append(size * lerpf(lerpf(BEND[j][i][q], BEND[j][i + 1][q], u), lerpf(BEND[j + 1][i][q], BEND[j + 1][i + 1][q], u), v))
	return [a, a + Vector3(out * p[0] / SCREEN.x, 0.0, p[1] / SCREEN.z - NECK_IN * size),
		z + Vector3(out * p[2] / SCREEN.x, 0.0, -p[3] / SCREEN.z), z]

static func bez(C: Array, t: float) -> Vector3:
	var u := 1.0 - t
	return (C[0] as Vector3) * (u * u * u) + (C[1] as Vector3) * (3.0 * u * u * t) + (C[2] as Vector3) * (3.0 * u * t * t) + (C[3] as Vector3) * (t * t * t)

## Mouths in the world and the hit shapes on the ground: the body, each head and two points of each neck.
func _layout(b: Dictionary) -> void:
	var H: Dictionary = b["hyd"]
	var parts: Array = []
	for p in BODY_PARTS:
		parts.append([float(H["bx"]) + p[0], float(H["by"]) + p[1], p[2]])
	for k in H["necks"]:
		if not k["alive"]:
			continue
		var m := mouth(k)
		k["mx"] = m.x
		k["my"] = m.y
		k["mh"] = m.z
		if float(k["hh"]) < 20.0 or float(H["clock"]) < float(k["grow"]) or k["fall"] >= 0.0 and float(H["clock"]) - float(k["fall"]) > 1.3:
			continue                               # under water, not yet awake or falling asleep
		var hd := HIT_OPEN if k["open"] else HIT_CLOSED
		var ha := float(k["fr"]) * 360.0 / STEPS
		parts.append([float(k["hx"]) + U.ldx(hd, ha), float(k["hy"]) + U.ldy(hd, ha), HIT_HEAD])
		var C := curve(k)
		for t in [0.45, 0.75]:
			var q := bez(C, t)
			parts.append([q.x, q.y, HIT_NECK])
	b["parts"] = parts

# ---------------------------------------------------------------- arena and flood (hydra_arena_*)

static func keys_at(K: Array, t: float, def: float) -> float:
	var n := K.size()
	if n == 0 or t < float(K[0][0]) or t > float(K[n - 1][0]):
		return def
	for i in n - 1:
		if t <= float(K[i + 1][0]):
			return lerpf(K[i][1], K[i + 1][1], clampf((t - float(K[i][0])) / maxf(0.001, float(K[i + 1][0]) - float(K[i][0])), 0.0, 1.0))
	return K[n - 1][1]

static func mid(H: Dictionary) -> Vector2:
	var A: Dictionary = H["arena"]
	return Vector2(A["cx"], float(A["cy"]) + float(A["base"]) * 0.45)

static func _alive(H: Dictionary) -> Array:
	var o: Array = []
	for i in (H["necks"] as Array).size():
		if H["necks"][i]["alive"]:
			o.append(i)
	return o

static func _pick_el(H: Dictionary, el: String) -> int:
	var al := _alive(H)
	for i in al:
		if H["necks"][i]["elk"] == el:
			return i
	return al[0]

static func _root_d(H: Dictionary, i: int, x: float, y: float) -> float:
	return U.pdist(H["necks"][i]["rx"], H["necks"][i]["ry"], x, y)

static func _pick_free(H: Dictionary, x: float, y: float, other: Array) -> int:
	var best := -1
	for i in _alive(H):
		if not other.has(i) and (best < 0 or _root_d(H, i, x, y) < _root_d(H, best, x, y)):
			best = i
	return best

static func _pick_near(H: Dictionary, x: float, y: float) -> int:
	var al := _alive(H)
	var best: int = al[0]
	for i in al:
		if _root_d(H, i, x, y) < _root_d(H, best, x, y):
			best = i
	return best

static func seg_dist(px: float, py: float, ax: float, ay: float, bx: float, by: float) -> float:
	return Geometry2D.get_closest_point_to_segment(Vector2(px, py), Vector2(ax, ay), Vector2(bx, by)).distance_to(Vector2(px, py))

## The flood rises once she is in the half circle and drains at the death; it holds her (a step into it at most) and its
## touch hurts. From outside the hall it does not reach; far out in the hall the current carries her in.
func _arena_step(sim, b: Dictionary, dt: float) -> void:
	var H: Dictionary = b["hyd"]
	var A: Dictionary = H["arena"]
	var t: float = H["clock"]
	var hero: Hero = sim.hero
	var dying_now: bool = b["dying"]
	if not A["on"] and not dying_now and hero.y >= float(A["cy"]) and U.pdist(A["cx"], A["cy"], hero.x, hero.y) <= float(A["base"]):
		A["on"] = true
		sim.emit({"t": "boss_cast", "hid": b["hid"], "key": "flood_rise", "x": A["cx"], "y": A["cy"]})
	if dying_now:
		A["on"] = false
	A["rise"] = clampf(float(A["rise"]) + (dt / 2.2 if A["on"] else -dt / 2.0), 0.0, 1.0)
	var S: Dictionary = A["shrink"]
	if not S.is_empty():
		A["base"] = lerpf(S["r0"], S["r1"], clampf((t - float(S["t0"])) / maxf(0.01, S["dur"]), 0.0, 1.0))
	A["r"] = maxf(0.0, float(A["base"]) - keys_at(A["keys"], t, 0.0))
	A["surge"] = keys_at(A["skeys"], t, 0.0)
	for key in ["keys", "skeys"]:
		var K: Array = A[key]
		if not K.is_empty() and t > float(K[K.size() - 1][0]):
			A[key] = []
	if not A["on"] or hero.hp <= 0.0:
		return
	var L: Rect2 = sim.map.hall
	if not L.has_point(Vector2(hero.x, hero.y)):
		return                                     # outside the hall the flood does not reach
	var dx: float = hero.x - float(A["cx"])
	var dy: float = hero.y - float(A["cy"])
	var d := Vector2(dx, dy).length()
	var lim: float = float(A["r"]) + WADE
	if d > lim + 30.0 or dy < -WADE - 30.0:         # far out in the hall: the current carries her in
		var a := U.pdir(hero.x, hero.y, A["cx"], float(A["cy"]) + minf(float(A["r"]) * 0.5, 60.0))
		var sp := minf(CURRENT * dt, maxf(2.0, d - lim))
		hero.x += U.ldx(sp, a)
		hero.y += U.ldy(sp, a)
	elif A["rise"] >= 0.6:
		if dy < -WADE:
			dy = -WADE
			hero.y = float(A["cy"]) + dy
		d = Vector2(dx, dy).length()
		if d > lim:
			hero.x = float(A["cx"]) + dx / d * lim
			hero.y = float(A["cy"]) + dy / d * lim
			d = lim
	if A["rise"] >= 0.6 and (dy < -4.0 or d > float(A["r"]) + 4.0) and t >= float(A["next_hit"]):
		A["next_hit"] = t + CONTACT_TICK
		# the Vernichtungsangriff drowns the arena: a touch then costs a third of her life
		var dmg_now := maxf(4.0, hero.max_hp * 0.34) if A["drown"] else BossDef.dmg(b, TABLE["flood"][3])
		if hero.receive(sim, dmg_now, 0.0, A["cx"], A["cy"], "Flut des Chors", false, Hero.BOSS_MOST):
			_splash(H, hero.x, hero.y, 8, 120.0, 5.0)

## The script holds until the hall is closed and the flood stands (hydra_ready).
func waits(_sim, b: Dictionary) -> bool:
	var A: Dictionary = b["hyd"]["arena"]
	return not A["on"] or float(A["rise"]) < 0.9

## No damage from a heroine outside its arena; the first hit, from wherever, closes the hall (hydra_shielded).
func shield(sim, b: Dictionary) -> bool:
	var A: Dictionary = b["hyd"]["arena"]
	var hero: Hero = sim.hero
	if not A["on"]:
		A["on"] = true
		sim.emit({"t": "boss_cast", "hid": b["hid"], "key": "flood_rise", "x": A["cx"], "y": A["cy"]})
	return U.pdist(A["cx"], A["cy"], hero.x, hero.y) > float(A["r"]) + WADE + 12.0 or hero.y < float(A["cy"]) - WADE - 12.0

static func _voice(sim, b: Dictionary, key: String) -> void:
	sim.emit({"t": "boss_sfx", "hid": b["hid"], "key": "hydra_" + key, "x": b["x"], "y": b["y"]})

## Its fight clock runs from the shrinking arena of the last phase on (hydra_enrage_clock_on).
func enrage_clock(_sim, b: Dictionary) -> bool:
	var A: Dictionary = b["hyd"]["arena"]
	return int(b["phase"]) >= 3 and not (A["shrink"] as Dictionary).is_empty() and not A["drown"]

## Ertrinkender Saal: the flood fills the arena in 9 s, each touch a third of her life.
func enrage(sim, b: Dictionary) -> bool:
	var H: Dictionary = b["hyd"]
	var A: Dictionary = H["arena"]
	A["shrink"] = {"t0": H["clock"], "r0": A["base"], "r1": 0.0, "dur": 9.0}
	A["drown"] = true
	A["keys"] = []
	b["cast"] = enrage_name
	b["cast_key"] = "enrage"
	b["cast_t"] = 0.0
	b["cast_len"] = 9.0
	sim.bosses._say(b, enrage_name, true)
	_voice(sim, b, "drown")                    # the sewn mouth tears open: the seventh screams with them
	sim.emit({"t": "boss_enrage", "hid": b["hid"], "x": b["x"], "y": b["y"]})
	return true

func rest(b: Dictionary) -> float:
	return 0.4 if b["cast_key"] == "strike" else super.rest(b)

# ---------------------------------------------------------------- strikes and the task

func _strike(sim, b: Dictionary, key: String) -> bool:
	var H: Dictionary = b["hyd"]
	if waits(sim, b) or _alive(H).is_empty() or sim.hero.hp <= 0.0:
		return false
	var t: float = H["clock"]
	var hero: Hero = sim.hero
	var ni := _pick_free(H, hero.x, hero.y, [int(b.get("struck", -1))] if _alive(H).size() > 1 else [])      # never the same head twice
	b["struck"] = ni
	var k: Dictionary = H["necks"][ni]
	var d := BossDef.dmg(b, STRIKE_DMG)
	var dir := U.pdir(k["rx"], k["ry"], hero.x, hero.y)
	if key == "jab":                               # Kopfstoss: it snaps down on her place
		var w: float = JAB["warn"]
		var dist := minf(REACH - 40.0, U.pdist(k["rx"], k["ry"], hero.x, hero.y))
		var tx: float = float(k["rx"]) + U.ldx(dist, dir)
		var ty: float = float(k["ry"]) + U.ldy(dist, dir)
		k["act"] = _act([_key(t, float(k["rx"]) + (tx - float(k["rx"])) * 0.35, float(k["ry"]) + (ty - float(k["ry"])) * 0.35 - 20.0, 215.0, [tx, ty], true, 8.0),
			_key(t + w - 0.15, tx, ty, 26.0, [tx + U.ldx(40.0, dir), ty + U.ldy(40.0, dir)], true, 26.0), _key_rest(t + w + 0.25, 6.0)], t + w + 0.7)
		sim.hazards.circle(b["hid"], "hydra_jab", tx, ty - Hazards.FEET, JAB["r"], w, 0.2, d, "Kopfstoss", {"mat": MATTER[k["elk"]], "hit_once": true, "neck": ni})
		_ev(H, t + w, "sfx", {"s": "bite"})
		return strike_now(sim, b, "jab", w, 0.2)
	var w: float = SPIT["warn"]                    # Wasserstrahl: it holds still and spits across the floor
	var mx: float = float(k["rx"]) + U.ldx(66.0, dir)
	var my: float = float(k["ry"]) + U.ldy(66.0, dir)
	var ex: float = mx + U.ldx(SPIT["long"], dir)
	var ey: float = my + U.ldy(SPIT["long"], dir)
	k["act"] = _act([_key(t, mx, my, 150.0, [ex, ey], true, 9.0), _key(t + w, mx, my, 128.0, [ex, ey], true, 9.0), _key_rest(t + w + 0.45, 6.0)], t + w + 0.9)
	sim.hazards.line(b["hid"], "hydra_spit", mx, my - Hazards.FEET, ex, ey - Hazards.FEET, SPIT["wide"], w, 0.4, d, "Wasserstrahl", {"hit_once": true, "neck": ni})
	_ev(H, t + w, "sfx", {"s": "geyser"})
	return strike_now(sim, b, "spit", w, 0.4)

## Grosser Atem: all heads draw breath while the water rises to a wall along the edge; then they blow, and she is thrown
## away from the robe. Whoever stands close to the robe lands before the wall, whoever stands far out lands in it. In the
## last phase they draw it in again: then she must be far out, or she is drawn into their mouths.
func _breath_task(sim, b: Dictionary) -> bool:
	var H: Dictionary = b["hyd"]
	if waits(sim, b) or _alive(H).is_empty() or sim.hero.hp <= 0.0:
		return false
	var A: Dictionary = H["arena"]
	var t: float = H["clock"]
	var R: float = A["r"]
	var w: float = BREATH["warn"]
	var far: float = R * float(BREATH["throw"])
	var wide: float = R * float(BREATH["brim"])
	var hid: int = b["hid"]
	var x: float = A["cx"]
	var y: float = float(A["cy"]) - 24.0                # just before the hem: whoever stands there is thrown to the south
	var called := "Grosser Atem"
	sim.hazards.push(hid, "hydra_exhale", x, y, 0.0, far, w, 0.0, called, {"stand": Vector2(20.0, maxf(30.0, R - wide - far - 26.0))})
	sim.hazards.ring(hid, "hydra_brim", x, float(A["cy"]) - Hazards.FEET, R + 40.0, R - wide, w + 0.18, 0.7, BossDef.dmg(b, BREATH["dmg"]), called,
		{"hit_once": true, "gap_a": 90.0, "gap_w": 180.0, "lead": w})
	var last := w + 0.18
	var twice := int(b["phase"]) >= 3
	if twice:
		last = w + float(BREATH["gape"])
		var maw: float = R * float(BREATH["maw"])
		sim.hazards.push(hid, "hydra_inhale", x, y, 0.0, -far, last, 0.0, called, {"stand": Vector2(maw + far + 24.0, R + 20.0), "lead": BREATH["gape"]})
		sim.hazards.circle(hid, "hydra_maw", x, y, maw, last + 0.2, 0.4, BossDef.dmg(b, BREATH["dmg"]), called, {"hit_once": true, "lead": BREATH["gape"]})
		last += 0.2
	for j in _alive(H):
		var r: Array = REST[j]
		var south := [float(H["bx"]) + r[0] * 1.2, float(A["cy"]) + R]
		var keys: Array = [_key(t, float(H["bx"]) + r[0] * 0.75, float(H["by"]) + r[1] - 70.0, 235.0, south, true, 5.0),
			_key(t + w - 0.12, float(H["bx"]) + r[0] * 1.05, float(H["by"]) + r[1] + 50.0, 120.0, south, true, 20.0)]
		if twice:
			keys.append(_key(t + w + 0.9, float(H["bx"]) + r[0] * 0.8, float(H["by"]) + r[1] + 20.0, 150.0, south, true, 6.0))
			keys.append(_key(t + last - 0.1, float(H["bx"]) + r[0] * 0.55, float(H["by"]) + r[1] + 60.0, 70.0, south, false, 18.0))
		keys.append(_key_rest(t + last + 0.6, 5.0))
		H["necks"][j]["act"] = _act(keys, t + last + 1.2)
	_ev(H, t + 0.2, "sfx", {"s": "charge"})
	_ev(H, t + 0.6, "sfx", {"s": "swell"})
	_ev(H, t + w, "sfx", {"s": "roar"})
	_ev(H, t + w + 0.18, "sfx", {"s": "wave"})
	if twice:
		_ev(H, t + w + 0.9, "sfx", {"s": "charge"})
		_ev(H, t + last, "sfx", {"s": "bite"})
	return task_now(sim, b, last, 0.7, called)

## Heads that are awake after this step (step "heads"): the others fall silent, sleepers wake once those have sunk.
func _heads(sim, b: Dictionary, keep: Array) -> void:
	var H: Dictionary = b["hyd"]
	var now: float = H["clock"]
	var fell := false
	for i in (H["necks"] as Array).size():
		var k: Dictionary = H["necks"][i]
		if k["alive"] and not keep.has(i) and k["fall"] < 0.0:
			k["fall"] = now
			k["act"] = {}
			fell = true
		elif k["alive"] and keep.has(i) and k["fall"] >= 0.0:
			k["fall"] = -1.0
	for i in (H["necks"] as Array).size():
		var k: Dictionary = H["necks"][i]
		if not k["alive"] and keep.has(i):
			_wake(k, now + (1.6 if fell else 0.2))
			_ev(H, k["grow"], "sfx", {"s": "wake"})
	if fell:
		sim.emit({"t": "boss_cast", "hid": b["hid"], "key": "roar", "x": b["x"], "y": b["y"]})

static func _wake(k: Dictionary, at: float) -> void:
	k["alive"] = true
	k["fall"] = -1.0
	k["act"] = {}
	k["grow"] = at

func step_extra(sim, b: Dictionary, s: Dictionary) -> bool:
	match String(s["a"]):
		"strike":
			return _strike(sim, b, s["k"])
		"task":
			return _breath_task(sim, b)
		"heads":
			_heads(sim, b, s["keep"])
			if s.has("say"):
				sim.bosses._say(b, s["say"], false)
			sim.bosses.state(b, "recovery", s["t"])
			return true
		"shrink":
			var H: Dictionary = b["hyd"]
			var A: Dictionary = H["arena"]
			A["shrink"] = {"t0": H["clock"], "r0": A["base"], "r1": float(s["to"]), "dur": float(s["dur"])}
	return false

## After a lost life the fight starts over: three heads, the full arena, nothing scheduled (hydra_reset).
func reset(sim, b: Dictionary) -> void:
	var H: Dictionary = b["hyd"]
	var A: Dictionary = H["arena"]
	_clear(sim, b)
	H["fx"] = []
	H["dive"] = 0.0
	A["shrink"] = {}
	A["base"] = A["base0"]
	A["r"] = A["base"]
	A["drown"] = false
	for i in (H["necks"] as Array).size():
		var k: Dictionary = H["necks"][i]
		_wake(k, -1.0)
		k["alive"] = i < HEADS

## The chest falls on the floor of the arena, not into the pool.
func reward_at(_sim, b: Dictionary) -> Vector2:
	var M := mid(b["hyd"])
	return Vector2(M.x, M.y + 30.0)

# ---------------------------------------------------------------- the written fight (hydra_timeline)

func timeline(_b: Dictionary, phase: int) -> Dictionary:
	match phase:
		2:
			return {"loop": 2, "steps": [
				{"a": "heads", "keep": [0, 2, 3, 4], "t": 2.6, "say": "Eine Stimme schweigt, zwei erwachen"},
				{"a": "say", "text": "Phase 2 - Brodelnde Tiefe", "phase": true},
				{"a": "attack", "k": "flood", "cut": 2.8, "say": "Flutreihe"},
				{"a": "attack", "k": "row"},
				{"a": "strike", "k": "spit"},
				{"a": "attack", "k": "bite", "say": "Schwerer Biss"},
				{"a": "rest", "t": 1.2},
				{"a": "strike", "k": "jab"},
				{"a": "attack", "k": "wave", "cut": 1.0, "say": "Kreuzwelle"},
				{"a": "attack", "k": "cross"},
				{"a": "task", "k": "breath"},
				{"a": "rest", "t": 1.2},
				{"a": "strike", "k": "spit"},
				{"a": "attack", "k": "checker", "cut": 3.0, "say": "Nebelbrett"},
				{"a": "attack", "k": "mist"},
				{"a": "strike", "k": "jab"},
				{"a": "attack", "k": "geyser", "cut": 1.4, "say": "Geysirbiss"},
				{"a": "attack", "k": "bite"},
				{"a": "rest", "t": 1.2}]}
		3:
			return {"loop": 12, "steps": [
				{"a": "heads", "keep": [2, 3, 4], "t": 1.8, "say": "Noch eine Stimme schweigt"},
				{"a": "lift", "say": "Sturmflut"},
				{"a": "rest", "t": 1.6},
				{"a": "attack", "k": "wave", "cut": 2.4},
				{"a": "attack", "k": "geyser", "at": "hero", "r": 110.0, "cut": 1.4},
				{"a": "attack", "k": "geyser", "at": "hero", "r": 110.0, "cut": 1.4},
				{"a": "attack", "k": "geyser", "at": "hero", "r": 110.0},
				{"a": "attack", "k": "wave"},
				{"a": "land"},
				{"a": "heads", "keep": [0, 1, 2, 3, 4], "t": 2.4, "say": "Alle erwachen"},
				{"a": "say", "text": "Phase 3 - Chor der Tiefe", "phase": true},
				{"a": "shrink", "to": 240.0, "dur": enrage_at},
				{"a": "strike", "k": "jab"},
				{"a": "attack", "k": "geyser", "cut": 1.0, "say": "Tiefenreihe"},
				{"a": "attack", "k": "row"},
				{"a": "rest", "t": 0.8},
				{"a": "task", "k": "breath"},
				{"a": "strike", "k": "spit"},
				{"a": "attack", "k": "wave", "cut": 1.2, "say": "Brandung"},
				{"a": "attack", "k": "bite"},
				{"a": "rest", "t": 1.0},
				{"a": "strike", "k": "jab"},
				{"a": "attack", "k": "flood", "cut": 1.4, "say": "Steigendes Brett"},
				{"a": "attack", "k": "checker"},
				{"a": "attack", "k": "mist", "cut": 1.2, "say": "Nebelgeysir"},
				{"a": "attack", "k": "geyser"},
				{"a": "strike", "k": "spit"},
				{"a": "attack", "k": "flood", "cut": 1.6, "say": "Flutkreuz"},
				{"a": "attack", "k": "cross"},
				{"a": "rest", "t": 0.8}]}
	return {"loop": 1, "steps": [
		{"a": "say", "text": "Phase 1 - Drei Stimmen", "phase": true},
		{"a": "strike", "k": "jab"},
		{"a": "attack", "k": "row", "say": "Kopfreihe"},
		{"a": "strike", "k": "spit"},
		{"a": "attack", "k": "bite", "say": "Schwerer Biss"},
		{"a": "rest", "t": 1.2},
		{"a": "attack", "k": "geyser", "say": "Geysir"},
		{"a": "strike", "k": "jab"},
		{"a": "attack", "k": "cross", "say": "Kreuzatem"},
		{"a": "rest", "t": 1.0},
		{"a": "task", "k": "breath"},
		{"a": "strike", "k": "spit"},
		{"a": "attack", "k": "wave", "say": "Ringwelle"},
		{"a": "attack", "k": "checker", "say": "Schachbrett der Tiefe"},
		{"a": "rest", "t": 1.0},
		{"a": "strike", "k": "jab"},
		{"a": "attack", "k": "mist", "say": "Nebel der Dunkelheit"},
		{"a": "attack", "k": "flood", "say": "Steigende Flut"},
		{"a": "rest", "t": 1.2}]}

# ---------------------------------------------------------------- attacks (hydra_attack_begin and the mechanics)

## Starts an attack; it runs in its own schedule (H.ev) through the wind-up, whose length is the whole attack. A forced
## attack of the test mode ends what runs; the written fight keeps it (a combination).
func begin(sim, b: Dictionary, key: String, _form: int) -> void:
	var H: Dictionary = b["hyd"]
	if not TABLE.has(key) or _alive(H).is_empty() or sim.hero.hp <= 0.0:
		return
	if waits(sim, b):
		return
	if sim.bosses.test.get("ability", "") != "":
		_clear(sim, b)
	var o: Dictionary = b.get("step", {})
	var dur := 1.0
	match key:
		"row": dur = _row(sim, b)
		"wave": dur = _wave(sim, b)
		"geyser": dur = _geyser(sim, b, o)
		"cross": dur = _cross(sim, b)
		"checker": dur = _checker(sim, b)
		"bite": dur = _bite(sim, b)
		"mist": dur = _mist(sim, b)
		"flood": dur = _flood(sim, b)
	H["atk"] = {"key": key, "t0": H["clock"], "te": float(H["clock"]) + dur}
	b["cast_key"] = key
	sim.bosses.windup(b, key, dur, 0.01)
	sim.emit({"t": "boss_cast", "hid": b["hid"], "key": key, "x": b["x"], "y": b["y"]})

## Ends whatever runs: events, poses, keys of the flood, its blocks and every picture that still warns of a hit which
## now never comes.
func _clear(sim, b: Dictionary) -> void:
	var H: Dictionary = b["hyd"]
	var A: Dictionary = H["arena"]
	H["ev"] = []
	H["atk"] = {}
	A["keys"] = []
	A["skeys"] = []
	for k in H["necks"]:
		k["act"] = {}
	var fx: Array = H["fx"]
	for i in range(fx.size() - 1, -1, -1):
		if float(fx[i]["ti"]) > float(H["clock"]):
			fx.remove_at(i)
	sim.bosses.let_go(sim, b)

func _attack_step(sim, b: Dictionary) -> void:
	var H: Dictionary = b["hyd"]
	var t: float = H["clock"]
	var ev: Array = H["ev"]
	var i := 0
	while i < ev.size():
		var e: Dictionary = ev[i]
		if t >= float(e["at"]):
			ev.remove_at(i)
			_event(sim, b, e)
		else:
			i += 1
	if not (H["atk"] as Dictionary).is_empty() and t >= float(H["atk"]["te"]):
		H["atk"] = {}

static func _ev(H: Dictionary, at: float, f: String, extra: Dictionary = {}) -> void:
	var e := extra.duplicate()
	e["at"] = at
	e["f"] = f
	(H["ev"] as Array).append(e)

## A picture of an attack for the view (hydra_fx_add): t0 it begins, ti it strikes, te it ends.
static func _fx(H: Dictionary, f: Dictionary) -> void:
	(H["fx"] as Array).append(f)

static func _fx_step(H: Dictionary) -> void:
	var fx: Array = H["fx"]
	for i in range(fx.size() - 1, -1, -1):
		if float(H["clock"]) > float(fx[i]["te"]) + 0.6:
			fx.remove_at(i)

## Water thrown up at a point (hydra_fx_splash): n drops, speed v, size r; el >= 0 for drops of an element.
static func _splash(H: Dictionary, x: float, y: float, n: int, v: float, r: float, el: int = -1) -> void:
	_fx(H, {"k": "splash", "x": x, "y": y, "n": n, "v": v, "r": r, "el": el, "t0": H["clock"], "ti": H["clock"], "te": float(H["clock"]) + 1.2})

static func _key(at: float, x: float, y: float, h: float, look, open: bool, stiff: float) -> Dictionary:
	return {"at": at, "x": x, "y": y, "h": h, "look": look, "open": open, "stiff": stiff, "rest": false}

static func _key_rest(at: float, stiff: float = 6.0) -> Dictionary:
	return {"at": at, "rest": true, "stiff": stiff, "open": false}

static func _act(keys: Array, te: float) -> Dictionary:
	return {"type": "keys", "keys": keys, "te": te}

## Pose of a head with keys at time t; empty before the first key. rest: resting x, y, height and facing.
static func _pose_keys(k: Dictionary, t: float, rest: Array) -> Dictionary:
	var e := {}
	for K in k["act"]["keys"]:
		if float(K["at"]) <= t:
			e = K
	if e.is_empty():
		return {}
	if e["rest"]:
		return {"x": rest[0], "y": rest[1], "h": rest[2], "yaw": rest[3], "open": false, "stiff": e["stiff"]}
	var yaw: float = U.pdir(k["hx"], k["hy"], e["look"][0], e["look"][1]) if e["look"] is Array else float(rest[3])
	return {"x": e["x"], "y": e["y"], "h": e["h"], "yaw": yaw, "open": e["open"], "stiff": e["stiff"]}

func _hash(a: float, s: float) -> float:
	var v := sin(a * 12.9898 + s * 78.233) * 43758.5453
	return (v - floorf(v)) * 2.0 - 1.0

func _rand(H: Dictionary, n: int, salt: float) -> int:
	return clampi(int(floorf((_hash(float(H["clock"]) * 7.31, salt) * 0.5 + 0.5) * n)), 0, n - 1)

## Kopfreihe: the heads rise one after another, each locks onto where she stands, and strike in the same order.
func _row(_sim, b: Dictionary) -> float:
	var H: Dictionary = b["hyd"]
	var t: float = H["clock"]
	var o := _alive(H)
	var n := o.size()
	for i in range(n - 1, 0, -1):
		var j := _rand(H, i + 1, i)
		var s = o[i]
		o[i] = o[j]
		o[j] = s
	var rg := 0.55
	var sg := 0.6
	var ts0 := 0.15 + n * rg + 0.55
	for j in n:
		_ev(H, t + 0.15 + j * rg, "row_lock", {"n": o[j], "ts": t + ts0 + j * sg})
	return ts0 + n * sg + 0.9

## Ringwelle: the heads stretch to the edge and dive, the water swells there, then a wave rolls in from the south and
## breaks before the middle. Safe in the middle.
func _wave(sim, b: Dictionary) -> float:
	var H: Dictionary = b["hyd"]
	var A: Dictionary = H["arena"]
	var t: float = H["clock"]
	var al := _alive(H)
	var n := al.size()
	var R: float = A["r"]
	var w := 1.9
	var act_t := 1.15
	al.sort_custom(func(p, q): return float(H["necks"][p]["rx"]) < float(H["necks"][q]["rx"]))
	for j in n:
		var k: Dictionary = H["necks"][al[j]]
		var ex: float
		var ey: float
		if n > 1 and j == 0:
			ex = float(A["cx"]) + U.ldx(R + 46.0, 174.0)
			ey = float(A["cy"]) + U.ldy(R + 46.0, 174.0)
		elif n > 1 and j == n - 1:
			ex = float(A["cx"]) + U.ldx(R + 46.0, 6.0)
			ey = float(A["cy"]) + U.ldy(R + 46.0, 6.0)
		else:
			ex = float(k["rx"]) + float(k["side"]) * 112.0
			ey = float(H["by"]) - 60.0             # sideways behind the robe, where there is water
		k["act"] = _act([_key(t, lerpf(k["rx"], ex, 0.4), lerpf(k["ry"], ey, 0.4), 140.0, [A["cx"], float(A["cy"]) + R * 0.5], true, 6.0),
			_key(t + 0.75, ex, ey, -95.0, null, false, 7.0), _key_rest(t + 3.1, 4.0)], t + 3.7)
	_ev(H, t, "sfx", {"s": "roar"})
	_ev(H, t + 0.95, "sfx", {"s": "dive"})
	_ev(H, t + 1.0, "sfx", {"s": "swell"})
	_ev(H, t + w, "sfx", {"s": "wave"})
	sim.hazards.ring(b["hid"], "hydra_wave", A["cx"], A["cy"], R + 30.0, R - 25.0, w, act_t, BossDef.dmg(b, TABLE["wave"][3]), "Ringwelle",
		{"grow_from": R + 30.0, "grow_to": 170.0, "band": 55.0, "hit_once": true, "gap_a": 90.0, "gap_w": 180.0})
	_ev(H, t + w + act_t, "wave_break")
	return 3.9

## Geysir: a head rises over the middle and looks down, water bubbles out of the floor there, then a geyser erupts. Safe
## at the edge. In the storm flood (step option at "hero", r) it erupts where she stands, smaller.
func _geyser(sim, b: Dictionary, o: Dictionary) -> float:
	var H: Dictionary = b["hyd"]
	var A: Dictionary = H["arena"]
	var t: float = H["clock"]
	var M := mid(H)
	var ni := _pick_el(H, "lightning")
	var w := 2.0
	var R := 150.0
	if o.get("at", "") == "hero":
		var hero: Hero = sim.hero
		R = float(o.get("r", 110.0))
		var a := U.pdir(A["cx"], A["cy"], hero.x, hero.y)
		var d := minf(U.pdist(A["cx"], A["cy"], hero.x, hero.y), maxf(0.0, float(A["r"]) - R * 0.4))
		M = Vector2(float(A["cx"]) + U.ldx(d, a), maxf(float(A["cy"]) + R * 0.25, float(A["cy"]) + U.ldy(d, a)))
	H["necks"][ni]["act"] = _act([_key(t, M.x, M.y - 70.0, 250.0, [M.x, M.y + 80.0], true, 5.0), _key_rest(t + w - 0.1, 8.0)], t + w + 0.8)
	sim.hazards.circle(b["hid"], "hydra_geyser", M.x, M.y, R, w, 0.45, BossDef.dmg(b, TABLE["geyser"][3]), "Geysir")
	_ev(H, t, "sfx", {"s": "roar"})
	_ev(H, t + 0.25, "sfx", {"s": "bubble"})
	_ev(H, t + w, "geyser", {"x": M.x, "y": M.y, "r": R})
	return 3.2

## Kreuzatem: two heads breathe across the arena as a cross, then they turn and breathe it diagonally. A pale thread
## shows each line first.
func _cross(sim, b: Dictionary) -> float:
	var H: Dictionary = b["hyd"]
	var A: Dictionary = H["arena"]
	var t: float = H["clock"]
	var M := mid(H)
	var R: float = A["r"]
	var ta := t + 1.7
	var tb := ta + 2.1
	var dg := (M.y - (float(A["cy"]) - 10.0)) * sqrt(2.0)
	var P: Array = [[-1, M.x, float(A["cy"]) - 25.0, M.x, float(A["cy"]) + R + 60.0, ta],
		[-1, float(A["cx"]) - R - 50.0, M.y, float(A["cx"]) + R + 50.0, M.y, ta],
		[-1, M.x + U.ldx(dg, 135.0), M.y + U.ldy(dg, 135.0), M.x + U.ldx(R + 60.0, 315.0), M.y + U.ldy(R + 60.0, 315.0), tb],
		[-1, M.x + U.ldx(dg, 45.0), M.y + U.ldy(dg, 45.0), M.x + U.ldx(R + 60.0, 225.0), M.y + U.ldy(R + 60.0, 225.0), tb]]
	P[0][0] = _pick_free(H, P[0][1], P[0][2], [])
	P[1][0] = _pick_free(H, P[1][1], P[1][2], [P[0][0]])
	P[2][0] = _pick_free(H, P[2][1], P[2][2], [])
	P[3][0] = _pick_free(H, P[3][1], P[3][2], [P[2][0]])
	var keys: Array = []
	keys.resize((H["necks"] as Array).size())
	var dmg_c := BossDef.dmg(b, TABLE["cross"][3])
	for p in P:
		var ni: int = p[0]
		var ti: float = p[5]
		if ni < 0:
			continue                               # one head cannot breathe two lines at once
		var k: Dictionary = H["necks"][ni]
		if keys[ni] == null:
			keys[ni] = []
		var from := t if ti == ta else ta + 0.8
		var h := 168.0 if p == P[0] else 80.0      # the one straight in front looks over the robe, under the life bar
		keys[ni].append_array([_key(from, p[1], p[2], h, [p[3], p[4]], false, 7.0), _key(ti - 0.6, p[1], p[2], h, [p[3], p[4]], true, 9.0), _key_rest(ti + 0.8, 5.0)])
		sim.hazards.line(b["hid"], "hydra_beam", p[1], p[2], p[3], p[4], 70.0, ti - t, 0.8, dmg_c, "Kreuzatem", {"hit_once": true, "mat": MATTER[k["elk"]], "neck": ni, "lead": 1.25})
		_fx(H, {"k": "thread", "neck": ni, "x": p[3], "y": p[4], "h": 24.0, "t0": ti - 1.25, "ti": ti, "te": ti + 0.06, "el": k["el"]})
		_fx(H, {"k": "orb", "neck": ni, "t0": ti - 1.0, "ti": ti, "te": ti + 0.8, "el": k["el"]})
		_ev(H, ti - 1.2, "sfx", {"s": "charge"})
		_ev(H, ti, "beam_end", {"x": p[3], "y": p[4], "el": k["el"]})
	for i in keys.size():
		if keys[i] is Array:
			keys[i].append(_key_rest(tb + 0.85, 5.0))
			H["necks"][i]["act"] = _act(keys[i], tb + 1.5)
	return tb - t + 1.5

## Schachbrett der Tiefe: water bubbles out of every other floor tile of the arena and bursts, then the counter pattern.
func _checker(sim, b: Dictionary) -> float:
	var H: Dictionary = b["hyd"]
	var A: Dictionary = H["arena"]
	var t: float = H["clock"]
	var cw: float = BOARD[0]
	var ch: float = BOARD[1]
	var cells: Array = [[], []]
	var first := _rand(H, 2, 3.0)
	var t1 := t + 1.9
	var t2 := t1 + 1.5
	var R: float = A["r"]
	for s in 7:                                    # in a combination the flood may still press in: the narrowest arena
		R = minf(R, float(A["base"]) - keys_at(A["keys"], t + (t2 - t) * s / 6.0, 0.0))
	for j in 4:
		for i in range(-3, 4):
			var xx: float = float(A["cx"]) + i * cw
			var yy: float = float(A["cy"]) + BOARD[2] + j * ch
			if U.pdist(A["cx"], A["cy"], xx, yy) <= R + 10.0:
				cells[(i + j + 10) % 2].append([xx, yy])
	_checker_set(sim, b, cells[first], t + 0.2, t1, cw, ch)
	_checker_set(sim, b, cells[1 - first], t1 - 0.1, t2, cw, ch)
	for j in _alive(H):
		var k: Dictionary = H["necks"][j]
		var r: Array = REST[j]
		k["act"] = _act([_key(t, float(H["bx"]) + r[0] * 0.8, float(H["by"]) + r[1] - 40.0, 215.0, null, true, 6.0),
			_key(t + 0.9, float(H["bx"]) + r[0], float(H["by"]) + r[1], r[2] - 40.0, null, false, 5.0), _key_rest(t2 + 0.3, 5.0)], t2 + 1.0)
	_ev(H, t, "sfx", {"s": "roar"})
	_ev(H, t + 0.2, "sfx", {"s": "bubble"})
	_ev(H, t1 - 0.1, "sfx", {"s": "bubble"})
	_ev(H, t1, "sfx", {"s": "burst"})
	_ev(H, t2, "sfx", {"s": "burst"})
	return t2 - t + 1.0

func _checker_set(sim, b: Dictionary, C: Array, t0: float, ti: float, cw: float, ch: float) -> void:
	var H: Dictionary = b["hyd"]
	var t: float = H["clock"]
	var dmg_c := BossDef.dmg(b, TABLE["checker"][3])
	var hw := cw * 0.5
	for c in C:
		var xx: float = c[0]
		var yy: float = c[1]
		sim.hazards.line(b["hid"], "hydra_cell", xx - hw, yy, xx + hw, yy, ch, ti - t, 0.3, dmg_c, "Schachbrett der Tiefe", {"hit_once": true, "lead": ti - t0})
		_ev(H, ti, "splash", {"x": xx, "y": yy, "n": 5, "v": 190.0, "r": 6.0})
	var M := mid(H)
	_ev(H, ti, "light", {"x": M.x, "y": M.y, "r": 300.0})

## Schwerer Biss: the head nearest to her coils back high with its throat glowing and a hiss, aims for two thirds of the
## wind-up, trembles, then strikes along the floor in a line. A dodge through it is perfect: the head lies stunned.
func _bite(sim, b: Dictionary) -> float:
	var H: Dictionary = b["hyd"]
	var t: float = H["clock"]
	var hero: Hero = sim.hero
	var ni := _pick_near(H, hero.x, hero.y)
	var k: Dictionary = H["necks"][ni]
	var wind := 1.45
	k["act"] = {"type": "bite", "t0": t, "ts": t + wind, "lock": t + wind * 0.66, "tx": hero.x, "ty": hero.y, "hold": 0.55,
		"te": t + wind + 0.12 + 0.55 + 0.7, "dir": 270.0, "ex": hero.x, "ey": hero.y, "landed": false, "perfect": false}
	_fx(H, {"k": "orb", "neck": ni, "t0": t + 0.2, "ti": t + wind, "te": t + wind, "el": k["el"]})
	_ev(H, t, "sfx", {"s": "hiss"})
	_ev(H, t + wind + 0.05, "bite_hit", {"n": ni})
	_ev(H, t + wind + 0.35, "bite_after", {"n": ni})
	return wind + 0.12 + 0.55 + 0.9

## Pose of the heavy bite; empty once it lies back at rest.
static func _pose_heavy(k: Dictionary, t: float, hero: Hero) -> Dictionary:
	var a: Dictionary = k["act"]
	if t < float(a["lock"]):
		a["tx"] = hero.x
		a["ty"] = hero.y
	var dir := U.pdir(k["rx"], k["ry"], a["tx"], a["ty"])
	var dist := minf(REACH, U.pdist(k["rx"], k["ry"], a["tx"], a["ty"]) + 20.0)
	a["dir"] = dir
	a["ex"] = float(k["rx"]) + U.ldx(dist, dir)
	a["ey"] = float(k["ry"]) + U.ldy(dist, dir)
	if t < float(a["ts"]):
		var e := clampf((t - float(a["t0"])) / (float(a["ts"]) - float(a["t0"])), 0.0, 1.0)
		e = e * e * (3.0 - 2.0 * e)
		var tr := 3.0 * sin(t * 70.0) if t > float(a["ts"]) - 0.3 else 0.0
		return {"x": float(k["rx"]) + U.ldx(30.0 - 60.0 * e, dir) + tr, "y": float(k["ry"]) + U.ldy(30.0 - 60.0 * e, dir), "h": float(k["rz"]) + 20.0 + 15.0 * e,
			"yaw": dir, "open": e > 0.5, "stiff": 7.0}
	if t < float(a["ts"]) + 0.12 + (1.6 if a["perfect"] else float(a["hold"])):
		return {"x": a["ex"], "y": a["ey"], "h": 28.0, "yaw": dir, "open": t < float(a["ts"]) + 0.25, "stiff": 22.0}
	return {}

## Nebel der Dunkelheit: the dark head breathes mist into two opposite quarters of the arena, thin first, then thick and
## hurting; three waves, the quarters change each time.
func _mist(sim, b: Dictionary) -> float:
	var H: Dictionary = b["hyd"]
	var A: Dictionary = H["arena"]
	var t: float = H["clock"]
	var ni := _pick_el(H, "dark")
	var R: float = A["r"]
	var hx: float = float(A["cx"]) + float(H["necks"][ni]["side"]) * 150.0     # between the others, so it hides none of them
	var mids := [202.5, 247.5, 292.5, 337.5]
	var waves := [[0, 2], [1, 3], [0, 2]]
	var keys: Array = []
	var dmg_m := BossDef.dmg(b, TABLE["mist"][3])
	for w in 3:
		var tw := t + 0.4 + w * 2.6
		var q0: float = mids[waves[w][0]]
		var q1: float = mids[waves[w][1]]
		var lx: float = float(A["cx"]) + U.ldx(R * 0.6, (q0 + q1) * 0.5)
		var ly: float = float(A["cy"]) + U.ldy(R * 0.6, (q0 + q1) * 0.5)
		keys.append_array([_key(tw, hx, float(A["cy"]) - 35.0, 150.0, [lx, ly], true, 5.0), _key(tw + 1.4, hx, float(A["cy"]) - 35.0, 140.0, [lx, ly], false, 5.0)])
		for j in 2:
			var q: float = mids[waves[w][j]]
			sim.hazards.cone(b["hid"], "hydra_mist", A["cx"], A["cy"], R + 40.0, q, 45.0, tw + 1.3 - t, 1.6, dmg_m, "Nebel der Dunkelheit",
				{"interval": 0.6, "lead": 1.3})
		_ev(H, tw, "sfx", {"s": "mist"})
	keys.append(_key_rest(t + 0.4 + 2.0 * 2.6 + 2.9, 5.0))
	H["necks"][ni]["act"] = _act(keys, t + 0.4 + 2.0 * 2.6 + 3.5)
	return 0.4 + 2.0 * 2.6 + 2.9 + 0.5

## Steigende Flut: the heads roar, the water at the edge swells, then the flood creeps 120 into the arena, stands and
## drains back. Its touch is the hit (the arena's rule).
func _flood(_sim, b: Dictionary) -> float:
	var H: Dictionary = b["hyd"]
	var A: Dictionary = H["arena"]
	var t: float = H["clock"]
	var t1 := t + 1.4
	var t2 := t1 + 1.6
	var t3 := t2 + 2.5
	var t4 := t3 + 1.2
	A["keys"] = [[t1, 0.0], [t2, 120.0], [t3, 120.0], [t4, 0.0]]
	A["skeys"] = [[t, 0.0], [t1, 7.0], [t3, 7.0], [t4, 0.0]]
	for j in _alive(H):
		var r: Array = REST[j]
		H["necks"][j]["act"] = _act([_key(t, float(H["bx"]) + r[0] * 0.85, float(H["by"]) + r[1] - 30.0, 215.0, null, true, 6.0),
			_key(t + 1.2, float(H["bx"]) + r[0], float(H["by"]) + r[1], r[2] - 24.0, null, false, 5.0), _key_rest(t4, 5.0)], t4 + 0.3)
	_ev(H, t, "sfx", {"s": "roar"})
	_ev(H, t + 1.1, "sfx", {"s": "flood"})
	return t4 - t + 0.4

## One scheduled event of an attack.
func _event(sim, b: Dictionary, e: Dictionary) -> void:
	var H: Dictionary = b["hyd"]
	var t: float = H["clock"]
	var hero: Hero = sim.hero
	match String(e["f"]):
		"sfx":
			_voice(sim, b, e["s"])
		"splash":
			_splash(H, e["x"], e["y"], e["n"], e["v"], e["r"])
		"light":
			sim.emit({"t": "boss_strike", "hid": b["hid"], "key": "hydra_light", "x": e["x"], "y": e["y"], "r": e["r"]})
		"row_lock":                                # the head rises and locks onto her
			var k: Dictionary = H["necks"][e["n"]]
			if not k["alive"]:
				return
			var dir := U.pdir(k["rx"], k["ry"], hero.x, hero.y)
			var dist := minf(REACH - 40.0, U.pdist(k["rx"], k["ry"], hero.x, hero.y))
			var tx: float = float(k["rx"]) + U.ldx(dist, dir)
			var ty: float = float(k["ry"]) + U.ldy(dist, dir)
			var ts: float = e["ts"]
			k["act"] = _act([_key(t, float(k["rx"]) + (tx - float(k["rx"])) * 0.28, float(k["ry"]) + (ty - float(k["ry"])) * 0.28 - 20.0, 200.0, [tx, ty], false, 7.0),
				_key(ts - 0.17, tx, ty, 26.0, [tx + U.ldx(40.0, dir), ty + U.ldy(40.0, dir)], true, 24.0), _key_rest(ts + 0.32, 6.0)], ts + 0.8)
			sim.hazards.circle(b["hid"], "hydra_row", tx, ty - 10.0, TABLE["row"][4], ts - t, 0.22, BossDef.dmg(b, TABLE["row"][3]), "Kopfreihe",
				{"el": k["el"], "mat": MATTER[k["elk"]], "neck": e["n"]})
			_fx(H, {"k": "thread", "neck": e["n"], "x": tx, "y": ty - 10.0, "h": 0.0, "t0": t + 0.15, "ti": ts - 0.17, "te": ts, "el": k["el"]})
			_fx(H, {"k": "orb", "neck": e["n"], "t0": t, "ti": ts - 0.2, "te": ts - 0.1, "el": k["el"]})
			sim.emit({"t": "boss_sfx", "hid": b["hid"], "key": "hydra_rise", "x": tx, "y": ty})
			_ev(H, ts, "row_hit", {"n": e["n"], "x": tx, "y": ty})
		"row_hit":                                 # the head strikes: its element bursts from the floor
			var k: Dictionary = H["necks"][e["n"]]
			var px: float = e["x"]
			var py: float = float(e["y"]) - 10.0
			_splash(H, px, py, 10, 170.0, 6.0)
			sim.emit({"t": "boss_strike", "hid": b["hid"], "key": "hydra_row", "el": k["el"], "elk": k["elk"], "x": px, "y": py})
		"wave_break":                              # the wave breaks before the middle
			var A: Dictionary = H["arena"]
			for j in 7:
				var a := 180.0 + j * 30.0
				_splash(H, float(A["cx"]) + U.ldx(150.0, a), float(A["cy"]) + U.ldy(150.0, a), 5, 200.0, 6.0)
		"geyser":
			var gs: float = float(e["r"]) / 150.0
			_splash(H, e["x"], e["y"], int(roundf(26.0 * gs)), 280.0, 9.0)
			_splash(H, e["x"], e["y"], int(roundf(18.0 * gs)), 200.0, 7.0)
			sim.emit({"t": "boss_strike", "hid": b["hid"], "key": "hydra_geyser", "x": e["x"], "y": e["y"], "r": e["r"]})
		"beam_end":
			_splash(H, e["x"], e["y"], 10, 160.0, 4.0, e["el"])
			sim.emit({"t": "boss_strike", "hid": b["hid"], "key": "hydra_beam", "el": e["el"], "x": e["x"], "y": e["y"]})
		"bite_hit":                                # the bite lands: the line from the root to the head
			var k: Dictionary = H["necks"][e["n"]]
			var a: Dictionary = k["act"]
			if not k["alive"] or a.is_empty() or a["type"] != "bite":
				return
			_splash(H, a["ex"], a["ey"], 10, 170.0, 6.0)
			_fx(H, {"k": "shards", "x": a["ex"], "y": a["ey"], "dir": a["dir"], "t0": t, "ti": t, "te": t + 1.0})
			sim.emit({"t": "boss_strike", "hid": b["hid"], "key": "hydra_bite", "x": a["ex"], "y": a["ey"]})
			var d := seg_dist(hero.x, hero.y - 10.0, float(k["rx"]) + U.ldx(40.0, a["dir"]), float(k["ry"]) + U.ldy(40.0, a["dir"]), a["ex"], a["ey"])
			if d <= BITE_R + Hero.BODY_R * 0.5:
				if hero.protected():
					sim.abilities.perfect(sim)
					_perfect(sim, b, e["n"])
				elif hero.receive(sim, BossDef.dmg(b, TABLE["bite"][3]), 0.0, a["ex"], a["ey"], "Biss des Chors", false, Hero.BOSS_MOST):
					a["landed"] = true
		"bite_after":                              # a roll begun just before the bite from inside its line counts too
			var k: Dictionary = H["necks"][e["n"]]
			var a: Dictionary = k["act"]
			if not k["alive"] or a.is_empty() or a["type"] != "bite" or a["landed"] or a["perfect"]:
				return
			if sim.time - hero.roll_t > PERFECT + 0.4:
				return
			if seg_dist(hero.roll_x, hero.roll_y - 10.0, float(k["rx"]) + U.ldx(40.0, a["dir"]), float(k["ry"]) + U.ldy(40.0, a["dir"]), a["ex"], a["ey"]) <= BITE_R + Hero.BODY_R:
				_perfect(sim, b, e["n"])

## Reward of a perfect dodge of the bite: the head lies stunned on the floor, and the Samurai's next heavy hit comes as a
## counter.
func _perfect(sim, b: Dictionary, n: int) -> void:
	var H: Dictionary = b["hyd"]
	var a: Dictionary = H["necks"][n]["act"]
	if a["perfect"]:
		return
	a["perfect"] = true
	a["te"] = maxf(a["te"], float(a["ts"]) + 0.12 + 1.6 + 0.7)
	H["perfect_n"] = int(H["perfect_n"]) + 1
	sim.heavy.counter_until = sim.time + Heavy.COUNTER_WINDOW
	sim.perfect_dodges += 1
	sim.emit({"t": "perfect_dodge", "x": sim.hero.x, "y": sim.hero.y, "ex": a["ex"], "ey": a["ey"]})
