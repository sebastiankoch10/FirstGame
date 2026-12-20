class_name Zones
extends RefCounted
## Round danger areas of the enemies (bv2_zone of the GameMaker version): a warning runs, then the area is active and
## hits the hero once, or again and again in its interval, while she stands in it.

var list: Array = []       # {id, kind, x, y, r, warning, active, age, dmg, floor, hit, hit_once, interval, next_hit, activated, name}
var next_id := 1

func clear() -> void:
	list.clear()

func add(kind: String, x: float, y: float, r: float, warning: float, active: float, damage: float, floor_share: float, name: String) -> Dictionary:
	var z := {"id": next_id, "kind": kind, "x": x, "y": y, "r": r, "warning": maxf(0.0, warning), "active": active, "age": 0.0, "dmg": damage,
		"floor": floor_share, "hit": false, "hit_once": true, "interval": 0.5, "next_hit": 0.0, "activated": false, "name": name}
	next_id += 1
	list.append(z)
	return z

func step(sim) -> void:
	var hero: Hero = sim.hero
	var i := list.size() - 1
	while i >= 0:
		var z: Dictionary = list[i]
		z["age"] += U.DT
		var age: float = z["age"]
		if age >= z["warning"] and age < z["warning"] + z["active"]:
			if not z["activated"]:
				z["activated"] = true
				sim.emit({"t": "zone_on", "kind": z["kind"], "x": z["x"], "y": z["y"], "r": z["r"], "id": z["id"]})
			if (not z["hit_once"] or not z["hit"]) and age >= z["next_hit"] and U.pdist(z["x"], z["y"], hero.x, hero.y - 10.0) <= z["r"]:
				if hero.receive(sim, z["dmg"], z["floor"], z["x"], z["y"], z["name"]):
					z["hit"] = true
					z["next_hit"] = age + z["interval"]
		if age >= z["warning"] + z["active"] + 0.35:
			list.remove_at(i)
		i -= 1
