extends "res://scripts/sim/bosses/boss_court.gd"
## Die Maskenprozession (court_def "masks" and court_masks of the GameMaker version, Boss-Design): an empty mantle of a
## procession that floats, three masks over it, the voices of its song; the mask that leads a cast moves into the middle.
## Tears fall in a row through her place, judgements of gold run toward her, cries spread out from it in widening rings,
## a dirge is sung in three fans, a throne room of seven strips falls round her, its echo, two chains of gold that sweep
## in, seals of judgement; in its last song all three masks sing in turn. Every cast is made of the shared blocks of the
## court frame (boss_court.gd); numbers and order come unchanged from GameMaker.

const WAIL := [260.0, 126.0]      # Klagehieb: radius, span; it stands farther away: Runenstich
const WAIL_REACH := 275.0
const PRICKS := [3, 58.0, 104.0, 0.16]         # Runenstich: how many, radius, apart, seconds apart
const RUNES := {"parts": 6, "safe": 2, "r": 1000.0, "show": 1.0, "wait": 1.35, "beat": 1.5, "lead": 0.32}

func _init() -> void:
	id = "masks"
	force = 1.6
	name = "DIE MASKENPROZESSION"
	radius = 57.0
	height = 184.0
	enrage_name = "Totenmesse"
	shot_family = Shots.FAM_DIRGE
	mats = ["grief", "rune"]
	strikes = {
		"wail": ["Klagehieb", 0.75, 0.3, "volley", ["w_sword_swing", "e_dark_hit"]],
		"prick": ["Runenstich", 0.8, 0.5, "volley", ["e_light_hit"]]}
	tasks = {"runes": ["Merk dir die Runen", 1.4, 0.5, "slam", ["e_light_big", "e_dark_big"]]}
	moves = [
		["masks_tear", "Trauerzug", 1.4, 1.8, "meteor", ["f_regen", "e_dark_cast"]],
		["masks_gold", "Goldurteil", 1.25, 0.9, "beam", ["e_light_hit", "f_strahl"]],
		["masks_cry", "Klageschrei", 1.35, 1.8, "vortex", ["e_dark_cast", "f_nova"]],
		["masks_dirge", "Totenlied", 1.1, 1.25, "volley", ["e_dark_hit", "f_faecher"]],
		["masks_court", "Thronsaal", 1.45, 2.3, "beam", ["f_schild", "e_light_cast"]],
		["masks_echo", "Echo", 1.45, 2.4, "void", ["f_nova", "e_dark_hit"]],
		["masks_chain", "Klageband", 1.45, 2.0, "arc", ["f_geschoss", "e_dark_cast"]],
		["masks_law", "Richterspruch", 1.5, 2.4, "stomp", ["e_light_big", "w_heavy_ring"]],
		["masks_three", "Dreiklang", 1.6, 4.2, "arc", ["e_dark_big", "e_light_big"]]]
	titles = ["Drei Stimmen", "Wechselgesang", "Unter dem Mantel", "Dreiklang"]
	orders = [["s:wail", 1, 0, "s:prick", 2, "t:runes", "s:wail", 3, 0], ["s:prick", 4, 2, 0, "s:wail", 5, "t:runes", "s:prick", 6, 0],
		[7, 10, "s:wail", 7, 8, 0, "t:runes", "s:prick", 3, 0, "s:wail", 4], [9, 0, "s:prick", -4, 5, 0, "t:runes", "s:wail", 7, 6, 8, 0]]
	_build()

func strike(sim, b: Dictionary, C: Dictionary, key: String) -> String:
	var t := Vector2(C["tx"], C["ty"])
	var o := Vector2(C["ox"], C["oy"])
	var a: float = C["dir"]
	if key == "wail" and o.distance_to(t) < WAIL_REACH:
		sim.hazards.cone(b["hid"], "masks_wail", o.x, o.y, WAIL[0], a, WAIL[1], C["warn"], 0.25, C["dmg"], C["name"], _opts(b, C["warn"]))
		return "wail"
	C["name"] = "Runenstich"
	for i in int(PRICKS[0]):
		var far := (i - 1.0) * float(PRICKS[2])
		zone(sim, b, "masks_prick", t + Vector2(U.ldx(far, a), U.ldy(far, a)), PRICKS[1], float(C["warn"]) + i * float(PRICKS[3]), 0.3)
	return "prick"

## Merk dir die Runen: four of six fields round her place light up and go out again; some time later they break out. From
## the third phase on two patterns are shown, and they break out in the same order.
func task(sim, b: Dictionary, C: Dictionary, _key: String) -> float:
	var rng := chance(sim, b)
	var many := 2 if int(b["phase"]) >= 3 else 1
	var t := Vector2(C["tx"], C["ty"])
	var parts: int = RUNES["parts"]
	var span := 360.0 / parts
	var a0 := rng.randf() * span
	var shown: float = float(RUNES["show"]) + 0.15
	var first: float = 0.3 + many * shown + float(RUNES["wait"])
	var was: Array = []
	for i in many:
		var safe: Array = []
		while safe.size() < int(RUNES["safe"]):
			var k := rng.randi_range(0, parts - 1)
			if not safe.has(k) and not was.has(k):           # the second pattern never leaves her where she stands
				safe.append(k)
		was = safe
		for k in parts:
			if safe.has(k):
				continue
			var a := a0 + k * span
			show(b, 0.3 + i * shown, RUNES["show"], {"shape": "cone", "x": t.x, "y": t.y, "r": 620.0, "angle": a, "span": span - 3.0, "mat": "rune"})
			var h: Dictionary = sim.hazards.cone(b["hid"], "masks_field", t.x, t.y, RUNES["r"], a, span, first + i * float(RUNES["beat"]), 0.25, C["dmg"], C["name"], _opts(b, first))
			h["lead"] = RUNES["lead"]
			h["plan"] = true
	return first + (many - 1) * float(RUNES["beat"])

func cast(sim, b: Dictionary, C: Dictionary, n: int) -> void:
	var t := Vector2(C["tx"], C["ty"])
	var o := Vector2(C["ox"], C["oy"])
	var w: float = C["warn"]
	var a: float = C["dir"]
	match n:
		1, 9:
			# Trauerzug: five tears fall in a row through her place along its aim, one after another
			for i in range(-2, 3):
				zone(sim, b, "masks_tear", t + Vector2(U.ldx(96.0 * i, a), U.ldy(96.0 * i, a)), 56.0, w + (i + 2) * 0.28, 0.6)
			if n == 9:
				# Dreiklang: then two judgements of gold from beside it, then a ring of its cry round her place
				for i in [-1, 1]:
					ray(sim, b, "masks_gold", o + Vector2(i * 90.0, 0.0), a, 920.0, 38.0, w + 1.65, 0.72)
				ring(sim, b, "masks_cry", t.x, t.y, 202.0, 70.0, w + 2.9, 1.15, a, 105.0, 55.0)
		2:
			# Goldurteil: three strips of gold toward her, 27 degrees apart, the outer two 0.39 later
			for i in range(-1, 2):
				ray(sim, b, "masks_gold", o, a + i * 27.0, 880.0, 30.0, w + absi(i) * 0.39, 0.46)
		3, 6:
			# Klageschrei (one), Echo (two, the second 1.12 later): a ring 30 wide runs out from it from 112 to 527
			for i in (1 if n == 3 else 2):
				var h := ring(sim, b, "masks_cry", o.x, o.y, 112.0, 30.0, w + i * 1.12, 1.87, a + 80.0 - i * 132.0, 100.0)
				h["grow_from"] = 112.0
				h["grow_to"] = 527.0
		4:
			# Totenlied: three fans of five, each turned 18 further, 0.38 later and curving more
			for i in 3:
				shots(b, i * 0.38, 5, 22.0, a - 18.0 + i * 18.0, 234.0, i * 6.0)
		5:
			# Thronsaal: seven strips 960 long from north to south through her place, 121 apart, every other 0.86 later
			for i in range(-3, 4):
				line(sim, b, "masks_gold", t + Vector2(i * 121.0, -480.0), t + Vector2(i * 121.0, 480.0), 48.0, w + (absi(i) % 2) * 0.86, 1.01)
		7:
			# Klageband: two chains of gold from beside it, turned out 43 degrees, sweeping in by 77
			for i in [-1, 1]:
				ray(sim, b, "masks_gold", o + Vector2(i * 95.0, 0.0), a + i * 43.0, 590.0, 27.0, w, 2.0, -i * 77.0)
		8:
			# Richterspruch: three seals round her place, one after another, then one on it
			for i in 3:
				var d := a + i * 120.0
				zone(sim, b, "masks_seal", t + Vector2(U.ldx(128.0, d), U.ldy(128.0, d)), 87.0, w + i * 0.52, 0.7)
			zone(sim, b, "masks_seal", t, 84.0, w + 1.68, 0.6)

## In the Dreiklang the third voice leads from 1.9 s after the warning (court_step).
func own_tick(_sim, _b: Dictionary, C: Dictionary, t: float) -> void:
	if int(C["cast"]) == 9 and t > float(C["warn"]) + 1.9:
		C["lead"] = 2
