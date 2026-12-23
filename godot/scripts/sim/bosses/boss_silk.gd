extends "res://scripts/sim/bosses/boss_court.gd"
## Die Amme (the Seidenkoenigin of the template: court_def "silk" and court_silk of the GameMaker version, Boss-Design 02): a pale spider queen
## between four cocoons. Her threads hang slack while they warn and cut once they are taut; her jump lands where she
## aimed and tears every thread it lands on; she stabs with her forelegs, throws fans of pearls, strings the loom of
## parallel threads with one way through, pins a thread and pulls herself back along it, lets two cocoons swing, sweeps
## her veil round herself and in the last phase pulls the crown net over the field. Every cast is made of the shared
## blocks of the court frame (boss_court.gd); numbers and order come unchanged from GameMaker.

const THREAD := 18.0              # court_thread: the width of a thread
const HOP_SWING := 82.0           # court_step: she hangs on her thread while the cocoons swing

func _init() -> void:
	id = "silk"
	name = "DIE AMME"
	radius = 62.0
	height = 174.0
	anchored = true
	enrage_name = "Seidengrab"
	moves = [
		["silk_cut", "Fadenschnitt", 1.25, 1.3, "beam", ["w_bow_shot", "f_strahl"]],
		["silk_fang", "Doppelstich", 1.05, 1.1, "arc", ["w_sword_swing", "w_arrow_hit"]],
		["silk_jump", "Kronensprung", 1.55, 0.65, "slam", ["w_heavy_hit", "e_earth_hit"]],
		["silk_pearl", "Perlenfaecher", 1.1, 1.25, "volley", ["f_geschoss", "e_light_cast"]],
		["silk_loom", "Webstuhl", 1.4, 1.75, "beam", ["w_bow_shot", "f_geschoss"]],
		["silk_back", "Rueckstich", 1.55, 0.55, "arc", ["w_crossbow", "f_schritt"]],
		["silk_swing", "Pendelkokon", 1.25, 2.4, "stomp", ["w_heavy_swing", "e_wind_cast"]],
		["silk_veil", "Schleiersaum", 1.4, 1.65, "vortex", ["f_wirbel", "e_wind_cast"]],
		["silk_crown", "Kronennetz", 1.55, 3.8, "beam", ["f_geschoss", "e_light_big"]]]
	titles = ["Der erste Faden", "Am Webstuhl", "Unter dem Schleier", "Die Krone reisst"]
	orders = [[1, 2, 3, 0], [4, -5, 3, 0, 6], [7, 10, 7, 1, 8, 0, 6], [9, 10, -9, 3, 0, -4, 5]]
	_build()

func thread(sim, b: Dictionary, from: Vector2, to: Vector2, delay: float, life: float, width: float = THREAD) -> Dictionary:
	return line(sim, b, "silk_thread", from, to, width, delay, life)

func cast(sim, b: Dictionary, C: Dictionary, n: int) -> void:
	var A := anchors(sim, b)
	var t := Vector2(C["tx"], C["ty"])
	var o := Vector2(C["ox"], C["oy"])
	var w: float = C["warn"]
	var a: float = C["dir"]
	match n:
		1:
			# Fadenschnitt: the thread between two cocoons across the hall, from the corner on her side of its middle
			var u := 0 if t.y < ((A[0] as Vector2).y + (A[2] as Vector2).y) * 0.5 else 3
			thread(sim, b, A[u], A[2 if u == 0 else 1], w, 8.0)
		2:
			# Doppelstich: the left and then the right foreleg stab toward her place
			for i in 2:
				var side := -1.0 if i == 0 else 1.0
				line(sim, b, "silk_fang", o + Vector2(side * 42.0, 0.0), t + Vector2(side * 34.0, 0.0), 40.0, w + i * 0.74, 0.28)
		3:
			# Kronensprung: she lands where she aimed; the first jump of a fight tears a thread before her eyes
			C["run"] = true
			C["drop"] = true
			C["duration"] = w
			C["land"] = destination(sim, b, t.x, t.y)
			var land: Vector2 = C["land"]
			if C["opening"]:
				C["opening"] = false
				thread(sim, b, land - Vector2(260.0, 0.0), land + Vector2(260.0, 0.0), w, 3.0)
			zone(sim, b, "silk_land", land, 92.0, w, 0.42)
		4:
			# Perlenfaecher: two fans of pearls, the second offset into the gaps of the first
			shots(b, 0.0, 7, 17.0, a, 220.0)
			shots(b, 0.7, 6, 17.0, a, 220.0)
		5, 9:
			# Webstuhl (three rows) and Kronennetz (five): parallel threads tighten one after another, each with one gap
			var num := 3 if n == 5 else 5
			for i in num:
				var y0 := t.y + (i - (num - 1) * 0.5) * 105.0
				var gap := t.x + (-65.0 if i % 2 == 0 else 65.0)
				if n == 9 and i >= 3:
					gap = t.x + (15.0 if i == 3 else -55.0)
				var delay := w + i * 0.46
				var life := 3.8 - i * 0.36 if n == 9 else 3.1 - i * 0.4
				thread(sim, b, Vector2(t.x - 470.0, y0), Vector2(gap - 72.0, y0), delay, life)
				thread(sim, b, Vector2(gap + 72.0, y0), Vector2(t.x + 470.0, y0), delay, life)
		6:
			# Rueckstich: she pins a thread, walks an arc round her and pulls herself straight back along its chord
			var path: Array = [o]
			var r := minf(206.0, o.distance_to(t))
			for i in range(1, 9):
				var q := a + 180.0 + 100.0 * i / 8.0
				path.append(destination(sim, b, t.x + U.ldx(r, q), t.y + U.ldy(r, q)))
			var end: Vector2 = path[8]
			path.append(o)
			C["path"] = path
			C["run"] = true
			C["duration"] = w * 9.0 / 8.0
			thread(sim, b, end, o, w, 0.36, 32.0)
		7:
			# Pendelkokon: from the cocoons top left and bottom right a wrapped bale swings through her place and back
			for i in 2:
				var src: Vector2 = A[i * 2]
				var d := U.pdir(src.x, src.y, t.x, t.y)
				var h := zone(sim, b, "silk_pendulum", t - Vector2(U.ldx(200.0, d), U.ldy(200.0, d)), 32.0, w + i * 0.9, 2.1)
				Hazards.slide(h, t.x + U.ldx(200.0, d), t.y + U.ldy(200.0, d), true)
		8:
			# Schleiersaum: the veil sweeps round her; under its raised hem the gap turns with it
			ring(sim, b, "silk_veil", o.x, o.y, 221.0, 104.0, w, 1.65, a + 120.0, 110.0, 110.0)

## Pendelkokon: she rises on her thread through the swing and comes down after it (court_step, cast 7).
func own_tick(_sim, _b: Dictionary, C: Dictionary, t: float) -> void:
	if int(C["cast"]) == 7:
		var lift := clampf(minf(t, float(C["warn"]) + 3.1 - t) / 0.62, 0.0, 1.0)
		C["hop"] = lift * lift * (3.0 - 2.0 * lift) * HOP_SWING
