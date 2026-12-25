extends "res://scripts/sim/bosses/boss_court.gd"
## Die Aschebraut (court_def "ash", court_ash and court_dance of the GameMaker version, Boss-Design): a bride of ash who
## dances. Her steps leave a train of ash on the ground that bursts into flame where she has actually stepped: one step
## to the heroine, a waltz of three turns round her, in the last phase a whole circle of twelve. Between the dances a
## ring of fire turns round her, roses are thrown in two curving fans, three trains of fire run toward the heroine,
## coals fall in a spiral, a kiss of embers strikes her place, a ring and her place again, and two ribbons of flame
## sweep half round her. Every cast is made of the shared blocks of the court frame (boss_court.gd); numbers and order
## come unchanged from GameMaker.

const STEP_CHECK := 18.0          # court_dance: a step is tested for walls every 18 along its way

const HEM := [255.0, 132.0]       # Schleppenhieb: radius, span; she stands farther away: Funkenschritt
const HEM_REACH := 270.0
const SPARKS := [4, 50.0, 88.0, 0.13]          # Funkenschritt: how many, radius, apart, seconds apart
const STEPS := {"r": 84.0, "apart": 158.0, "show": 0.52, "wait": 0.75, "beat": 1.10, "lead": 0.42, "far": 1100.0}

func _init() -> void:
	id = "ash"
	name = "DIE ASCHEBRAUT"
	radius = 39.0
	height = 164.0
	enrage_name = "Aschenhochzeit"
	shot_family = Shots.FAM_ROSE
	mats = ["ash"]
	strikes = {
		"hem": ["Schleppenhieb", 0.75, 0.3, "volley", ["w_sword_swing", "e_fire_cast"]],
		"sparks": ["Funkenschritt", 0.75, 0.6, "volley", ["e_fire_hit"]]}
	tasks = {"steps": ["Folge ihren Schritten", 1.3, 0.5, "slam", ["e_fire_big"]]}
	moves = [
		["ash_step", "Erster Schritt", 1.3, 1.3, "arc", ["f_schritt", "e_fire_cast"]],
		["ash_turn", "Pirouette", 1.3, 1.7, "vortex", ["f_wirbel", "e_fire_cast"]],
		["ash_bloom", "Rosenwurf", 1.1, 1.2, "volley", ["f_faecher", "e_fire_hit"]],
		["ash_train", "Schleppe", 1.5, 2.0, "beam", ["f_strahl", "e_fire_cast"]],
		["ash_waltz", "Walzerschritt", 1.4, 2.4, "arc", ["f_schritt", "e_fire_hit"]],
		["ash_coal", "Kohleregen", 1.4, 2.2, "meteor", ["f_regen", "e_fire_cast"]],
		["ash_kiss", "Glutkuss", 1.25, 2.1, "void", ["e_dark_cast", "e_fire_hit"]],
		["ash_ribbon", "Flammenband", 1.5, 2.8, "vortex", ["f_wirbel", "e_fire_big"]],
		["ash_vow", "Letzter Schwur", 1.7, 3.8, "slam", ["f_nova", "e_fire_big"]]]
	titles = ["Einladung", "Drei Schritte", "Die schwarze Rose", "Letzter Tanz"]
	orders = [["s:hem", 1, 0, "s:sparks", 2, "t:steps", "s:hem", 3, 0], ["s:sparks", 5, 4, 0, "s:hem", 3, "t:steps", "s:sparks", 1, 0],
		[6, 10, "s:hem", 7, 5, 0, "t:steps", "s:sparks", 8, 0, "s:hem", 2], [9, 0, "s:sparks", 4, -3, 0, "t:steps", "s:hem", 8, 7, 0]]
	_build()

func strike(sim, b: Dictionary, C: Dictionary, key: String) -> String:
	var t := Vector2(C["tx"], C["ty"])
	var o := Vector2(C["ox"], C["oy"])
	var a: float = C["dir"]
	if key == "hem" and o.distance_to(t) < HEM_REACH:
		sim.hazards.cone(b["hid"], "ash_hem", o.x, o.y, HEM[0], a, HEM[1], C["warn"], 0.25, C["dmg"], C["name"], _opts(b, C["warn"]))
		return "hem"
	C["name"] = "Funkenschritt"
	for i in int(SPARKS[0]):                                 # they march through her place and on
		var far := (i - 1.6) * float(SPARKS[2])
		zone(sim, b, "ash_spark", t + Vector2(U.ldx(far, a), U.ldy(far, a)), SPARKS[1], float(C["warn"]) + i * float(SPARKS[3]), 0.3)
	return "sparks"

## Folge ihren Schritten: she dances four steps ahead (five from the third phase on): each glows for a moment. Then the
## whole field burns, beat by beat, but for the place of the step whose turn it is.
func task(sim, b: Dictionary, C: Dictionary, _key: String) -> float:
	var rng := chance(sim, b)
	var many := 5 if int(b["phase"]) >= 3 else 4
	var q := Vector2(C["tx"], C["ty"])
	var way := rng.randf() * 360.0
	var first: float = 0.3 + many * float(STEPS["show"]) + float(STEPS["wait"])
	for i in many:
		if i > 0:                                            # the next step: to where the field leaves room for it
			for k in 8:
				var a := way + (60.0 + rng.randf() * 70.0) * (1.0 if (k + i) % 2 == 0 else -1.0) + k * 45.0
				var p := q + Vector2(U.ldx(STEPS["apart"], a), U.ldy(STEPS["apart"], a))
				if inside(sim, p.x, p.y, 70.0).distance_to(p) < 1.0 and Form.open(sim, p.x, p.y, 16.0):
					way = a
					q = p
					break
		show(b, 0.3 + i * float(STEPS["show"]), float(STEPS["show"]) * 0.94, {"shape": "circle", "x": q.x, "y": q.y, "r": STEPS["r"], "mat": "glass"})
		var h := ring(sim, b, "ash_beat", q.x, q.y, STEPS["far"], float(STEPS["far"]) - float(STEPS["r"]), first + i * float(STEPS["beat"]), 0.25, 0.0, 0.0)
		h["lead"] = STEPS["lead"]
		h["plan"] = true
	return first + (many - 1) * float(STEPS["beat"])

func cast(sim, b: Dictionary, C: Dictionary, n: int) -> void:
	var t := Vector2(C["tx"], C["ty"])
	var o := Vector2(C["ox"], C["oy"])
	var w: float = C["warn"]
	var a: float = C["dir"]
	match n:
		1, 5, 9:
			dance(sim, b, C, n)
		2:
			# Pirouette: a ring of fire round her, its gap turning fast
			ring(sim, b, "ash_ring", o.x, o.y, 213.0, 76.0, w, 1.7, a + 60.0, 108.0, 115.0)
		3:
			# Rosenwurf: two fans of six roses, curving to either side, the second 0.54 later
			for i in [-1, 1]:
				shots(b, (i + 1) * 0.27, 6, 24.0, a, 191.0, i * 27.0)
		4:
			# Schleppe: three trains of fire toward her, the middle one first, the outer two 0.78 later
			for i in range(-1, 2):
				var s := o + Vector2(U.ldx(i * 115.0, a + 90.0), U.ldy(i * 115.0, a + 90.0))
				ray(sim, b, "ash_train", s, a, 905.0, 43.0, w + absi(i) * 0.78, 1.1)
		6:
			# Kohleregen: eight coals in a spiral out from her place, one after another
			for i in 8:
				var r := i * 34.0
				var d := a + 137.0 * i
				zone(sim, b, "ash_rose", t + Vector2(U.ldx(r, d), U.ldy(r, d)), 52.0, w + i * 0.26, 0.58)
		7:
			# Glutkuss: her place, a ring round it 0.8 later, her place again 1.65 later
			zone(sim, b, "ash_rose", t, 78.0, w, 0.41)
			ring(sim, b, "ash_ring", t.x, t.y, 188.0, 77.0, w + 0.8, 0.65, a + 90.0, 96.0)
			zone(sim, b, "ash_rose", t, 78.0, w + 1.65, 0.4)
		8:
			# Flammenband: two ribbons of flame from her, opposite each other, sweep 158 degrees
			for i in 2:
				ray(sim, b, "ash_train", o, a + 180.0 * i - 55.0, 490.0, 32.0, w, 2.8, 158.0)

## court_dance: her steps (one to her place, three turns of a waltz round her, twelve round her in a circle), each to a
## free place and cut short where a wall stands in the way; the train ignites along each step after the warning, one
## step 0.17 after the one before, and is drawn on the ground as she dances it (trace_start, trace_duration).
func dance(sim, b: Dictionary, C: Dictionary, mode: int) -> void:
	var path: Array = [Vector2(b["x"], b["y"])]
	var n := 1 if mode == 1 else (3 if mode == 5 else 12)
	var w: float = C["warn"]
	for i in range(1, n + 1):
		var t := float(i) / n
		var a: float = float(C["dir"]) + ((95.0 if i % 2 == 0 else -75.0) if mode == 5 else 360.0 * t)
		var q := Vector2(float(C["tx"]) + U.ldx(165.0, a), float(C["ty"]) + U.ldy(126.0, a))
		if mode == 1:
			q = Vector2(C["tx"], C["ty"])
		var pos := destination(sim, b, q.x, q.y)
		var prev: Vector2 = path[i - 1]
		var len := prev.distance_to(pos)
		for j in range(1, int(ceilf(len / STEP_CHECK)) + 1):
			var f := minf(1.0, j * STEP_CHECK / maxf(1.0, len))
			var c := prev.lerp(pos, f)
			if not _free(sim, c.x, c.y):
				pos = prev.lerp(pos, maxf(0.0, (j - 1) * STEP_CHECK / maxf(1.0, len)))
				break
		path.append(pos)
		var h := line(sim, b, "ash_trail", prev, pos, 32.0, w + (i - 1) * 0.17, 1.05)
		h["lead"] = h["warning"]                  # it is seen from the moment she dances it
		h["trace_start"] = (i - 1) * w * 0.78 / n
		h["trace_duration"] = w * 0.78 / n
	C["path"] = path
	C["run"] = true
	C["duration"] = w * 0.78
