class_name FormNova
extends Form
## Form Nova: a circle bursts around the hero as soon as an enemy stands in reach. So far the Frostnova (104, ice)
## with its rule: everyone in the circle is hurt and slowed, normal enemies freeze in place for a moment; from rank 6
## the circle takes about half the picture (cast_spell and combat_area_hit of GameMaker).

func rows(power: float, a: int, b: int) -> Array:
	var va := values_at(power, a)
	var vb := values_at(power, b)
	return [["Schaden", fmt(va["damage"]), fmt(vb["damage"])],
		["Abklingzeit", secs(va["cooldown"] / 60.0), secs(vb["cooldown"] / 60.0)],
		["Radius", fmt(va["radius"]), fmt(vb["radius"])]]

func cast(sim, v: Dictionary) -> bool:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var rad: float = v["radius"]
	# the nova waits until an enemy stands inside its circle
	if H.nearest(hero.x, hero.y, rad + AbilityData.rule("nova_wait")) < 0:
		return false
	var d := AbilityData.entry(id)
	var slow_steps := float(U.gm_round(d["slow_time"]))
	var slow_factor: float = d["slow_factor"]
	var hold: float = d.get("freeze_time", 0.0)
	var cy := hero.y - 10.0
	var n := 0
	for i in H.in_radius(hero.x, cy, rad):
		H.damage(sim, i, v["damage"], kind(), U.pdir(hero.x, cy, H.x[i], H.y[i] - 10.0))
		slow(H, i, slow_steps, slow_factor)
		n += 1
	if hold > 0.0:
		for i in H.in_radius(hero.x, cy, rad):
			freeze(H, i, hold)
	sim.emit(tag("ab_nova", {"x": hero.x, "y": hero.y, "radius": rad, "big": v["big"], "hit": n, "dry": sim.map.is_dry(hero.x, hero.y)}))
	return true
