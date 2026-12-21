class_name FormKette
extends Form
## Form Kette: a strike leaves the hero, lands on an enemy and jumps on from enemy to enemy, never twice to the same
## one. So far the Kettenblitz (103, lightning) with its rule: every enemy struck is shocked; from rank 6 the chain
## is far longer and every strike also hits the enemies around its target (cast_chain_lightning of GameMaker).

const HAND_H := 12.0              # the chain measures its jumps this far above the feet
const FORKS := 10                 # so many splashes of a cast are shown as small forks

func rows(power: float, a: int, b: int) -> Array:
	var va := values_at(power, a)
	var vb := values_at(power, b)
	return [["Schaden", fmt(va["damage"]), fmt(vb["damage"])],
		["Abklingzeit", secs(va["cooldown"] / 60.0), secs(vb["cooldown"] / 60.0)],
		["Ziele", str(int(va["chain_targets"])), str(int(vb["chain_targets"]))],
		["Sprungweite", fmt(va["chain_range"]), fmt(vb["chain_range"])]]

func cast(sim, v: Dictionary) -> bool:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var target := H.nearest(hero.x, hero.y, v["range"])
	if target < 0:
		return false
	var d := AbilityData.entry(id)
	var shock_steps := float(U.gm_round(d["shock_time"]))
	var splash: float = v["splash"]
	var part := AbilityData.rule("chain_splash_part")
	var hop: float = v["chain_range"]
	var damage: float = v["damage"]
	var visited: Array = []
	var points := PackedVector2Array()
	var forks := PackedVector3Array()              # picture: the first enemies a strike splashed on (index of the strike, x, y)
	var ax := hero.x
	var ay := hero.y - HAND_H
	for n in int(v["chain_targets"]):
		if target < 0 or H.hp[target] <= 0.0 or not H.visible(target):
			break
		var bx := H.x[target]
		var by := H.y[target] - HAND_H
		var dir := U.pdir(ax, ay, bx, by)
		visited.append(H.ids[target])
		points.append(Vector2(bx, H.y[target]))
		H.damage(sim, target, damage, kind(), dir)
		shock(H, target, shock_steps)
		if splash > 0.0:
			for s in H.in_radius(bx, by, splash):
				if s != target:
					H.damage(sim, s, damage * part, kind(), U.pdir(bx, by, H.x[s], H.y[s] - HAND_H))
					if forks.size() < FORKS:
						forks.append(Vector3(points.size() - 1, H.x[s], H.y[s]))
		ax = bx
		ay = by
		# the next one: the nearest enemy in the picture that was not struck yet, within one jump
		var next := -1
		var best := hop * 2.0 + 0.001
		for i in H.count:
			if H.hp[i] <= 0.0 or absf(H.x[i] - ax) > hop or absf(H.y[i] - HAND_H - ay) > hop:
				continue
			var dist := U.pdist(ax, ay, H.x[i], H.y[i] - HAND_H)
			if dist > hop or dist >= best or visited.has(H.ids[i]) or not H.visible(i):
				continue
			best = dist
			next = i
		target = next
	sim.emit(tag("ab_chain", {"x": hero.x, "y": hero.y, "points": points, "forks": forks, "big": v["big"], "splash": splash}))
	return true
