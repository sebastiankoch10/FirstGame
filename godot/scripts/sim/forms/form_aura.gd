class_name FormAura
extends Form
## Form Aura (passive): a circle the hero carries. So far the Elmsfeuer (702, lightning) with its rule: once a second
## a spark jumps from the hero to an enemy in the circle and on from enemy to enemy; everyone struck is shocked. With
## nobody in the circle it waits (fm_aura_step and fm_au_elm of GameMaker).

var t := 0.0                      # seconds since the last spark
var n := 0                        # sparks so far: the first target goes round the enemies in the circle
var radius := 0.0                 # for the picture

func _cfg() -> Dictionary:
	return AbilityData.cfg("aura")

func targets(lv: int) -> int:
	var C := _cfg()
	return int(C["elm_n"]) + int(floorf(lv / float(C["elm_more"])))

func rows(power: float, a: int, b: int) -> Array:
	var C := _cfg()
	var va := values_at(power, a)
	var vb := values_at(power, b)
	return [["Schaden je Funke", fmt(maxf(1.0, va["damage"] * C["elm_part"])), fmt(maxf(1.0, vb["damage"] * C["elm_part"]))],
		["Gegner je Funke", str(targets(a)), str(targets(b))],
		["Radius", fmt(va["radius"]), fmt(vb["radius"])]]

func step(sim) -> void:
	var v := values(sim)
	radius = v["radius"]
	t += U.DT
	if t < v["every"]:
		return
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var T := H.in_radius(hero.x, hero.y - 10.0, radius)
	if T.is_empty():
		return
	t = 0.0
	var C := _cfg()
	var hit := maxf(1.0, v["damage"] * C["elm_part"])
	var shock_steps := float(U.gm_round(C["elm_shock"] * U.FPS))
	var jump: float = C["elm_jump"]
	var e := T[n % T.size()]
	var taken: Array = []
	var points := PackedVector2Array()
	var px := hero.x
	var py := hero.y
	var k := 0
	var count := targets(rank)
	while k < count and e >= 0:
		taken.append(H.ids[e])
		var ex := H.x[e]
		var ey := H.y[e]
		points.append(Vector2(ex, ey))
		H.damage(sim, e, hit, kind(), U.pdir(px, py, ex, ey))
		if H.hp[e] > 0.0:
			shock(H, e, shock_steps)
		px = ex
		py = ey
		k += 1
		e = next_free(H, px, py, jump, taken)
	n += 1
	casts += 1
	sim.emit(tag("ab_spark", {"x": hero.x, "y": hero.y, "points": points, "gap": C["elm_gap"]}))
