extends "res://scripts/sim/bosses/boss_court.gd"
## Die Glasheilige (court_def "glass" and court_glass of the GameMaker version, Boss-Design 02): a saint of stained
## glass floating under a turning rose window, her wings of glass shards spread. She casts light: prism rays from
## herself, fans of shards from her wings, a rose of short rays round her that turns into a sun wreath, a beam that
## breaks at the heroine into two, glass falling in a ring, two mirrors whose rays sweep the field, and leaded windows
## of light, in the last phase a dawn of three such windows. Every cast is made of the shared blocks of the court frame
## (boss_court.gd); numbers and order come unchanged from GameMaker.

func _init() -> void:
	id = "glass"
	name = "DIE GLASHEILIGE"
	radius = 45.0
	height = 190.0
	enrage_name = "Glasgericht"
	shot_family = Shots.FAM_GLASS
	moves = [
		["glass_prism", "Prisma", 1.3, 0.55, "beam", ["e_light_cast", "e_ice_hit"]],
		["glass_wing", "Fluegelschlag", 1.1, 1.3, "volley", ["f_faecher", "e_ice_cast"]],
		["glass_rose", "Fensterrose", 1.5, 1.7, "vortex", ["f_nova", "e_light_cast"]],
		["glass_split", "Brechung", 1.2, 1.5, "beam", ["f_strahl", "e_light_hit"]],
		["glass_rain", "Scherbenfall", 1.35, 1.9, "meteor", ["f_regen", "e_ice_hit"]],
		["glass_mirror", "Spiegelgang", 1.5, 2.0, "beam", ["e_ice_big", "f_strahl"]],
		["glass_halo", "Sonnenkranz", 1.25, 2.2, "vortex", ["f_wirbel", "e_light_cast"]],
		["glass_gate", "Bleifenster", 1.4, 1.9, "arc", ["f_schild", "e_ice_cast"]],
		["glass_dawn", "Morgenlicht", 1.6, 3.0, "beam", ["e_light_big", "f_faecher"]]]
	titles = ["Erstes Licht", "Gebrochene Fluegel", "Das leere Fenster", "Morgenlicht"]
	orders = [[1, 2, 3], [4, 2, 5, 0, 3], [6, 10, 7, 1, 8, 0, 4], [9, 0, -2, 6, 7, 5]]
	_build()

func cast(sim, b: Dictionary, C: Dictionary, n: int) -> void:
	var t := Vector2(C["tx"], C["ty"])
	var o := Vector2(C["ox"], C["oy"])
	var w: float = C["warn"]
	var a: float = C["dir"]
	match n:
		1:
			# Prisma: three rays from her, the middle one at the heroine, the others 36 degrees aside
			for i in range(-1, 2):
				ray(sim, b, "glass_ray", o, a + 36.0 * i, 1060.0, 28.0, w, 0.55)
		2:
			# Fluegelschlag: each wing throws a fan of five shards, curving inward; the right one a little later
			for i in [-1, 1]:
				shots(b, (i + 1) * 0.27, 5, 16.0, a - 12.0 * i, 205.0, 13.0 * i, Vector2(o.x + i * 85.0, o.y - 38.0))
		3, 7:
			# Fensterrose (six short rays round her) and Sonnenkranz (eight long ones, turning 38 degrees)
			var count := 6 if n == 3 else 8
			for i in count:
				var d := a + 360.0 * i / count
				ray(sim, b, "glass_ray", o + Vector2(U.ldx(97.0, d), U.ldy(97.0, d)), d, 245.0 if n == 3 else 510.0, 23.0, w,
					1.7 if n == 3 else 2.2, 0.0 if n == 3 else -38.0)
		4:
			# Brechung: a beam to her place, which breaks there into two rays 48 degrees aside
			line(sim, b, "glass_ray", o, t, 27.0, w, 0.55)
			for i in [-1, 1]:
				ray(sim, b, "glass_ray", t, a + 48.0 * i, 560.0, 26.0, w + 0.66, 0.71)
		5:
			# Scherbenfall: glass falls on her place, then round it at 168 one after another
			for i in 7:
				var d := i * 60.0 + a
				var r := 0.0 if i == 0 else 168.0
				zone(sim, b, "glass_shard", t + Vector2(U.ldx(r, d), U.ldy(r, d)), 54.0, w + i * 0.22, 0.44)
		6:
			# Spiegelgang: two mirrors above her to the left and right cast rays down across the field and sweep them
			for i in [-1, 1]:
				ray(sim, b, "glass_mirror", Vector2(t.x + i * 315.0, t.y - 210.0), 270.0 + i * 41.0, 720.0, 33.0, w, 2.0, -i * 70.0)
		8, 9:
			# Bleifenster (two windows) and Morgenlicht (three): rows of light 106 apart with one lane left dark, a
			# window 0.98 after the one before; the second of the dawn runs across
			for k in (2 if n == 8 else 3):
				for i in range(-4, 5):
					if i == [1, -1, 0][k]:
						continue
					var dx := t.x + i * 106.0
					var dy := t.y + i * 106.0
					if k == 1 and n == 9:
						line(sim, b, "glass_ray", Vector2(t.x - 555.0, dy), Vector2(t.x + 555.0, dy), 47.0, w + k * 0.98, 0.57)
					else:
						line(sim, b, "glass_ray", Vector2(dx, t.y - 490.0), Vector2(dx, t.y + 490.0), 47.0, w + k * 0.98, 0.57)
