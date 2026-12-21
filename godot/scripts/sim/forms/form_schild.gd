class_name FormSchild
extends Form
## Form Schild (passive): a shell that takes damage before her life does. So far the Splitterschild (302, ice) with
## its rule: it refills after some seconds without a hit, and when it breaks it bursts against every enemy close by
## (pv3_apply, pv3_absorb, pv3_step and pv3_shield_break of GameMaker).

var cur := 0.0                    # what the shell still takes
var cap := 0.0
var calm := 99.0                  # seconds since the last hit on the hero
var flash := 0.0                  # picture: the shell lights up when it takes a hit or refills
var breaks := 0
var blocked := 0.0

func rows(power: float, a: int, b: int) -> Array:
	var va := values_at(power, a)
	var vb := values_at(power, b)
	return [["Schild", fmt(va["capacity"]), fmt(vb["capacity"])],
		["Aufladung ohne Treffer", secs(va["recharge"]), secs(vb["recharge"])],
		["Explosion", fmt(va["damage"]), fmt(vb["damage"])]]

## The capacity follows the rank; a new rank fills what it adds.
func ranked(sim, _old: int) -> void:
	var mx: float = values(sim)["capacity"]
	if mx > cap:
		cur += mx - cap
	cap = mx
	cur = minf(cur, cap)

func step(sim) -> void:
	calm += U.DT
	flash = maxf(0.0, flash - U.DT)
	if cur < cap and calm >= values(sim)["recharge"]:
		cur = cap
		flash = 0.3
		sim.emit(tag("ab_shield_full", {"x": sim.hero.x, "y": sim.hero.y}))

func absorb(sim, amount: float) -> float:
	calm = 0.0
	if amount <= 0.0 or cur <= 0.0:
		return amount
	var take := minf(cur, amount)
	cur -= take
	blocked += take
	flash = 0.25
	var hero: Hero = sim.hero
	sim.emit(tag("ab_shield_hit", {"x": hero.x, "y": hero.y, "amount": take, "left": cur}))
	if cur <= 0.0:
		_break(sim)
	return amount - take

## The shell bursts against everything close by.
func _break(sim) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var v := values(sim)
	var cy := hero.y - 10.0
	var n := 0
	for i in H.in_radius(hero.x, cy, v["radius"]):
		H.damage(sim, i, v["damage"], kind(), U.pdir(hero.x, cy, H.x[i], H.y[i] - 10.0))
		n += 1
	breaks += 1
	casts += 1
	sim.emit(tag("ab_shield_break", {"x": hero.x, "y": hero.y, "radius": v["radius"], "hit": n, "dry": sim.map.is_dry(hero.x, hero.y)}))
