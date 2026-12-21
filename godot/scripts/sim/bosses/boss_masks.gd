extends "res://scripts/sim/bosses/boss_court.gd"
## Die Maskenprozession (court_def "masks" and court_masks of the GameMaker version, Boss-Design): an empty mantle of a
## procession that floats, three masks over it, the voices of its song; the mask that leads a cast moves into the middle.
## Tears fall in a row through her place, judgements of gold run toward her, cries spread out from it in widening rings,
## a dirge is sung in three fans, a throne room of seven strips falls round her, its echo, two chains of gold that sweep
## in, seals of judgement; in its last song all three masks sing in turn. Every cast is made of the shared blocks of the
## court frame (boss_court.gd); numbers and order come unchanged from GameMaker.

func _init() -> void:
	id = "masks"
	name = "DIE MASKENPROZESSION"
	radius = 57.0
	height = 184.0
	enrage_name = "Totenmesse"
	shot_family = Shots.FAM_DIRGE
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
	orders = [[1, 2, 3], [4, 2, 5, 6, 0], [7, 10, 7, 8, 3, 0, 4], [9, 0, -4, 5, 7, 6, 8]]
	_build()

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
