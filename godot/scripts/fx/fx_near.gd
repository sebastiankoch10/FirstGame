class_name FxNear
extends FxPlace
## What stays near her: auras, shields, companions, steps, what she gives back, healing, and what the painted creatures
## leave behind them; after the counterpart in Path of Exile (docs/Design/Faehigkeiten, VFX & Audio.md "Vorbild Path of
## Exile"). All of it stays small and low: she herself has to be seen.

const NEAR := ["aura", "schild", "begleiter", "schritt", "wall", "heilung", "beschwoerung"]
const LIFE := Color(0.36, 0.95, 0.52)
const TONES: Array[Color] = [Color(1.0, 0.45, 0.12), Color(0.55, 0.85, 1.0), Color(0.45, 0.62, 1.0), Color(0.80, 0.95, 0.80), Color(0.62, 0.52, 0.40), Color(1.0, 0.74, 0.30), Color(0.52, 0.24, 1.0),
	Color(0.80, 0.86, 1.0)]

var _guard := {"nodes": {}, "own": {}}
var _rim_state := {"nodes": {}, "own": {}}

func event(e: Dictionary, S: Dictionary) -> bool:
	var form: String = e.get("form", "")
	if not form in NEAR:
		return false
	var el := int(e.get("el", -1))
	var x: float = e.get("x", 0.0)
	var y: float = e.get("y", 0.0)
	match e["t"]:
		"ab_spark":
			sparks(S, e)
			return true
		"ab_chain":
			if form == "schritt":
				short_circuit(S, e)
				return true
			var a := _up(x, y, 18.0)
			for p in e["points"]:
				var b := _up(p.x, p.y, 16.0)
				if el == 2:
					craft.stroke(a, b, 0.34, BOLT_TONE, 0.15, 0.0, 1, 2)
				else:
					craft.wisp(a, b, 0.3, 0.12, TONES[el], 0.3)
				hit(S, b, (b - a).normalized())
				a = b
			return true
		"ab_heal":
			if fx.crowd("heal") < 3:
				mended(S, x, y, el, clampf(float(e.get("amount", 1.0)) / maxf(1.0, sim.hero.max_hp * 0.06), 0.45, 1.0))
			return true
		"ab_mend":                           # what a protecting ability took for her: life drawn from where it happened
			if fx.crowd("mend") < 3:
				var from: Vector2 = e["from"]
				drawn(_up(from.x, from.y, 16.0), _up(x, y, 18.0), _floor(x, y).y)
			return true
		"ab_pierce":
			if form != "wall" or el != 4:
				return _common(e, S, form, el)
			stone_thorns(S, x, y)
			return true
		"ab_burst":
			if form == "begleiter" and el == 3:
				shove(S, x, y, float(e["radius"]) / U.UNITS_PER_M)
				return true
			if form != "wall" or el != -1:
				return _common(e, S, form, el)
			nova(S, x, y, float(e["radius"]) / U.UNITS_PER_M)      # Vergeltung: the loaded blades fly out
			return true
		"ab_cast":
			if form == "wall" and el == 3:
				updraft(S, x, y)
				return false                    # its sound follows, the old light does not show under it
			return false
		"ab_shield_hit":
			var c := _up(x, y, 16.0)
			craft.sweep(c, 0.55, 1.05, 0.26, TONES[el], 0.8, {"inner": 0.68, "turns": 2.0, "arc": 0.6, "from": craft.between(0.0, TAU), "sweep": 1.4, "cover": 0.15})
			hit(S, c + _way(craft.between(0.0, TAU)) * 0.6, Vector3(0, 0.5, 0))
			if form == "wall":             # Seelenpfand: the soul throws itself before her and is torn to threads
				_torn_soul(x, y)
			return true
		"ab_shield_full":
			var c := _floor(x, y)
			for i in 3:               # three torn arcs close in on her
				craft.sweep(c + Vector3(0, 0.1 + 0.35 * i, 0), 1.35 - 0.15 * i, 0.66, 0.42, TONES[el], 0.8 - 0.1 * i, {"inner": 0.62, "turns": 1.6, "arc": 0.24, "from": i * TAU / 3.0, "sweep": 1.8, "cover": 0.1, "delay": 0.04 * i})
			return true
		"ab_shield_break":
			nova(S, x, y, clampf(float(e["radius"]) / U.UNITS_PER_M, 0.6, 3.5))
			return true
		"ab_line":
			match e["style"]:
				"lash":
					if form == "wall":
						dart_of_fire(S, e)
					else:
						lash(S, e)
				"mirror":
					beam(S, e)
				"lance":
					if el == 1:
						ice_needle(S, e)
					else:
						steel_lance(S, e)
				_:
					return false
			return true
	return _common(e, S, form, el)

func show(kind: String, S: Dictionary, st: Dictionary, t: Dictionary) -> bool:
	var form := kind.get_slice(":", 0)
	if t.has("wolves") or t.has("birds"):
		if form == "beschwoerung":
			_pack_trails(S, st, t)
		return false
	if not form in NEAR:
		return false
	var el := int(kind.get_slice(":", 1))
	var look: String = t.get("look", "shot")
	match "%s:%s" % [kind, look]:
		"aura:3:field":
			small_whirl(S, st, t)
			return true
		"aura:4:rock", "schritt:4:rock":
			var one := t.duplicate()
			one["r"] = float(t["r"]) * (1.5 if form == "aura" else 3.7)
			if form == "schritt":           # the boulder she rolls as goes behind her, so that she stays in sight; pieces
				one["y"] = float(t["y"]) - 26.0         # of it tumble along round her
				var stone := _stone(S).lightened(0.25)
				for i in 6:
					var a := float(t.get("spin", 0.0)) * 1.3 + i * TAU / 6.0
					craft.hold(_up(t["x"], t["y"], 8.0) + _way(a) * 0.85 + Vector3(0, 0.30 * sin(a * 2.0 + i), 0), _way(a * 1.7 + i, 0.7) * (0.40 + 0.14 * (i % 3)), 0.36, stone, i * 7.0, 1.0, 10.0, 0.12)
				if _beat(st, "dust", 0.03):
					fx.matter.puff(_floor(t["x"], t["y"]) + _way(craft.between(0.0, TAU)) * 0.3 + Vector3(0, 0.12, 0), 0.9, 0.6, _dust(0.34), Vector3(0, 0.5, 0))
			rolling_stone(S, st, one)
			return true
		"aura:5:shot":
			if _beat(st, "look", 0.14):          # the eye itself is a body
				var p := _up(t["x"], t["y"], t.get("h", 62.0))
				for i in 3:
					var a := craft.between(0.0, TAU)
					craft.shaft(p, Vector3(cos(a), sin(a) * 0.8, 0) * craft.between(0.7, 1.1), 0.14, GOLD, 0.35, 0.0, 0.3, 0.0, 0.6)
			return false
		"schritt:1:field":
			ice_statue(S, st, t)
			return true
		"schritt:5:shot":
			var one := t.duplicate()
			one["gx"] = 0.0
			one["st"] = 1
			one["s"] = 1.0
			pilgrim(S, st, one)
			var p := _up(t["x"], t["y"], 26.0 + 3.0 * sin(fx.time * 3.0 + float(t.get("id", 0))))
			if _beat(st, "crown", 0.08):
				for i in 4:
					var a := i * PI * 0.5 + 0.785 + 0.3 * sin(fx.time * 2.0)
					craft.shaft(p, Vector3(cos(a), sin(a), 0) * craft.between(0.50, 0.75), 0.16, GOLD, 0.16, 0.0, 0.2, 0.0, 0.9)
				craft.streak(p, Vector3(craft.between(-0.4, 0.4), craft.between(-0.8, 0.2), 0), p.y - 1.0, 0.05, 0.10, craft.between(0.5, 0.9), GOLD, 1.0, -0.4, 1.0)
			_lamp(st, p, GOLD, 2.0, 2.6)
			return true
		"wall:5:dots":
			atonement(st, t)
			return true
		"schritt:5:links", "begleiter:5:links":
			gold_threads(st, t)
			return true
		"schritt:6:field", "schild:6:field":
			ghost(S, st, t)
			return true
		"beschwoerung:4:field":
			quicksand(S, st, t)
			return true
		"beschwoerung:5:ring":
			crane_ring(st, t)
			return true
		"heilung:4:field", "heilung:5:field":
			blessing(st, t)
			return false
	if form == "beschwoerung" and look == "shot":
		_paw_trail(S, st, _up(t["x"], t["y"], maxf(8.0, float(t.get("h", 0.0)))), 0.8)
		return false
	if form == "begleiter" and look != "links":
		return false
	match look:
		"shot":
			return shot_of(S, st, t)
		"dots":
			return bits(S, st, t)
		"field":
			return ground_of(S, st, t)
	return false

## Life on its way to her: a green thread and three beads that run along it, the same green for every element so it reads
## as a heal between sparks and bolts; where they arrive, a few motes rise from her.
func drawn(a: Vector3, b: Vector3, floor_y: float) -> void:
	craft.wisp(a, b, 0.55, 0.10, LIFE, 0.55)
	var secs := clampf((b - a).length() / 14.0, 0.22, 0.45)
	for i in 3:
		craft.streak(a, (b - a) / secs, floor_y, 0.17 - 0.03 * i, 0.10, secs, LIFE, 0.55, 0.0, 0.0, 0.07 * i)
	for i in craft.some(6):
		craft.streak(b + _way(i * TAU / 6.0) * 0.45 - Vector3(0, 0.3, 0), Vector3(0, craft.between(1.4, 2.4), 0), floor_y, 0.07, 0.10, craft.between(0.35, 0.55), LIFE, 0.4, 0.0, 0.8, secs + 0.02 * i)

## Life comes back to her, each element in its own way; k: how much (0.45..1).
func mended(S: Dictionary, x: float, y: float, el: int, k: float) -> void:
	var foot := _floor(x, y)
	var chest := _up(x, y, 18.0)
	match el:
		0:                                         # Phoenixfeder: two wings of flame open at her shoulders
			for side in [-1.0, 1.0]:
				for i in 3:
					var way := Vector3(side * (1.05 - 0.20 * i), 0.30 + 0.55 * i, 0.12) * (0.95 + 0.45 * k)
					craft.stream(chest + Vector3(side * 0.14, 0.38, -0.05), way, 0.75, S["main"], 0.46 + 0.06 * i, 0.95, 1.0, 0.03 * i)
			for i in craft.some(int(5.0 + 5.0 * k)):
				craft.streak(chest + _way(craft.between(0.0, TAU)) * 0.5, Vector3(craft.between(-0.4, 0.4), craft.between(0.5, 1.6), 0), foot.y, 0.04, 0.09, craft.between(0.6, 1.0), Color(1.0, 0.72, 0.28), 0.9, 0.3, 1.0, craft.between(0.0, 0.2))
		1:                                         # Eisherz: frost closes over her like a shell and falls off
			for i in craft.some(9):
				var a := i * TAU / 9.0
				craft.shard(foot + _way(a) * 0.62 - Vector3(0, 0.05, 0), (_way(a + PI, 2.6)).normalized() * craft.between(0.7, 1.1), 0.24, (S["body"] as Color).lerp(ICE_PALE, 0.6), 0.75, 0.012 * i, 1.2)
			fx.matter.puff(foot + Vector3(0, 0.2, 0), 1.6, 0.9, FROST_MIST, Vector3(0, 0.3, 0))
		2:                                         # Herzschlag: two beats run out from her heart
			for beat in 2:
				for i in 5:
					var a := i * TAU / 5.0 + craft.between(-0.3, 0.3) + beat * 0.6
					craft.stroke(chest, chest + _way(a, 0.25) * (0.75 + 0.35 * beat) * (0.7 + 0.4 * k), 0.24, BOLT_TONE, 0.12, beat * 0.16, 1, 1, 0.9)
			fx.flash(chest, BOLT_TONE, 6.0, 2.4, 0.3)
		3:                                         # Aufwind: the wind she rides carries her
			craft.sweep(foot, 0.55, 1.10, 0.85, GALE, 0.7 + 0.3 * k, {"inner": 0.35, "high": 1.9, "turns": 3.6, "cover": 0.15, "arc": 0.65, "sweep": 3.4})
			craft.sweep(foot + Vector3(0, 0.08, 0), 0.6, 1.35, 0.6, GALE, 0.5 + 0.3 * k, {"inner": 0.5, "turns": 2.2, "cover": 0.2, "arc": 0.4, "sweep": 2.6, "from": 2.0})
			for i in 3:
				fx.matter.puff(foot + _way(i * TAU / 3.0) * 0.5 + Vector3(0, 0.12, 0), 1.0, 0.6, _dust(0.34), _way(i * TAU / 3.0 + 1.0) * 1.4 + Vector3(0, 0.5, 0))
			for i in craft.some(9):
				var a := craft.between(0.0, TAU)
				craft.streak(foot + _way(a) * 0.55 + Vector3(0, 0.1, 0), _way(a + PI * 0.5) * 1.6 + Vector3(0, craft.between(1.6, 2.8), 0), foot.y, 0.04, 0.12, craft.between(0.4, 0.7), TONES[3], 0.6, 0.0, 1.0, craft.between(0.0, 0.2), 0.9)
		4:                                         # Heilquelle: drops of the spring rise along her
			for i in craft.some(6):
				var a := craft.between(0.0, TAU)
				craft.streak(foot + _way(a) * craft.between(0.25, 0.7) + Vector3(0, 0.1, 0), Vector3(0, craft.between(1.8, 2.8), 0), foot.y, 0.05, 0.06, craft.between(0.5, 0.8), Color(0.45, 0.95, 0.55), 0.7, -3.0, 0.6, craft.between(0.0, 0.25), 0.9)
		5:                                         # Lichtsamen: a narrow light falls on her
			craft.shaft(foot, Vector3(0, 2.6, 0), 0.75, GOLD, 0.6, 0.0, 0.7, 0.0, 0.55 + 0.35 * k)
			for i in craft.some(6):
				craft.streak(foot + _way(craft.between(0.0, TAU)) * craft.between(0.2, 0.6) + Vector3(0, craft.between(0.1, 0.8), 0), Vector3(0, craft.between(0.6, 1.4), 0), foot.y, 0.04, 0.11, craft.between(0.6, 1.0), GOLD, 1.0, 0.2, 1.0)
		6:                                         # Seelenmahl: threads of soul run into her breast
			for i in 3 + int(2.0 * k):
				var a := craft.between(0.0, TAU)
				craft.wisp(foot + _way(a) * craft.between(1.2, 1.9) + Vector3(0, craft.between(0.1, 0.6), 0), chest, 0.26, 0.4, SOUL, 0.45, 0.05 * i, 1.1, 0.7)
			fx.matter.puff(chest, 0.9, 0.5, GLOOM, Vector3(0, 0.5, 0))
		_:                                         # Erneuerung: warm threads climb round her
			for i in 2 + int(2.0 * k):
				var a := craft.between(0.0, TAU)
				craft.wisp(foot + _way(a) * 0.80 + Vector3(0, 0.08, 0), chest + _way(a + 1.4) * 0.62 + Vector3(0, craft.between(0.4, 0.9), 0), 0.30, 0.34, Color(1.0, 0.45, 0.40), 0.75, 0.06 * i, 1.0, 0.8)

## Dornenwall: the thorns round her feet shoot out at who touched her, row behind row, and stand up on both sides of it.
func stone_thorns(S: Dictionary, x: float, y: float) -> void:
	var foot := _floor(x, y)
	var stone := _stone(S)
	var n := craft.some(7)
	for i in n:
		var a := i * TAU / maxi(1, n) + craft.between(-0.3, 0.3)
		var long := craft.between(0.55, 1.0) * (1.25 if i == 0 else 1.0)
		craft.shard(foot + _way(a) * craft.between(0.08, 0.30) - Vector3(0, 0.05, 0), _way(a, craft.between(1.3, 2.4)) * long, long * 0.24, stone.lightened(craft.between(0.12, 0.35)), craft.between(0.45, 0.75), 0.02 * i, 0.15)
	var out := deg_to_rad(U.pdir(sim.hero.x, sim.hero.y, x, y))
	var far := U.pdist(sim.hero.x, sim.hero.y, x, y) / U.UNITS_PER_M + 0.55
	for i in craft.some(13):
		var side := -1.0 if i % 2 else 1.0
		var k := (i + 0.5) / 13.0
		var a := out + side * lerpf(0.95, 0.42, k) * craft.between(0.75, 1.15)
		var long := lerpf(0.60, 1.30, k) * craft.between(0.85, 1.15)
		craft.shard(_out(sim.hero.x, sim.hero.y, a, lerpf(0.55, far, k)) - Vector3(0, 0.05, 0), _way(out + side * 0.5, 0.95) * long, long * 0.25, stone.lightened(craft.between(0.22, 0.45)), craft.between(0.55, 0.85), 0.10 * k, 0.15)
	for i in craft.some(5):
		craft.streak(foot + Vector3(0, 0.2, 0), _way(craft.between(0.0, TAU), 1.0) * craft.between(1.5, 3.2), foot.y, craft.between(0.04, 0.07), 0.04, craft.between(0.4, 0.7), stone.lightened(0.3), 0.0, -11.0, 0.8)
	fx.matter.puff(foot + Vector3(0, 0.15, 0), 1.0, 0.6, _dust(0.32), Vector3(0, 0.6, 0))

## Hebewind: a column of wind that tears one enemy off the ground.
func updraft(S: Dictionary, x: float, y: float) -> void:
	var foot := _floor(x, y)
	craft.sweep(foot, 0.40, 1.00, 1.15, GALE, 0.9, {"inner": 0.18, "high": 2.5, "turns": 4.6, "cover": 0.22, "arc": 0.8, "sweep": 5.0})
	craft.sweep(foot + Vector3(0, 0.05, 0), 0.7, 1.45, 0.8, _veil(), 0.7, {"inner": 0.25, "turns": 2.4, "cover": 0.8, "arc": 0.6, "sweep": 4.0})
	craft.sweep(foot + Vector3(0, 0.08, 0), 0.4, 1.15, 0.5, GALE, 0.7, {"inner": 0.45, "turns": 3.0, "cover": 0.2, "arc": 0.7, "sweep": 3.0})
	for i in craft.some(9):
		var a := craft.between(0.0, TAU)
		craft.streak(foot + _way(a) * craft.between(0.2, 0.6) + Vector3(0, 0.1, 0), _way(a + PI * 0.5) * 2.2 + Vector3(0, craft.between(2.2, 4.0), 0), foot.y, 0.04, 0.12, craft.between(0.35, 0.65), TONES[int(S["el"])], 0.5, -2.0, 1.2, craft.between(0.0, 0.2), 0.8)
	for i in craft.some(5):
		fx.matter.puff(foot + _way(craft.between(0.0, TAU)) * 0.4 + Vector3(0, 0.12, 0), 1.2, 0.8, _dust(0.42), _way(craft.between(0.0, TAU)) * 0.8 + Vector3(0, 1.3, 0))

## The stag shoves away who comes too close to her, twice a second: three gusts fly outwards, no closed ring.
func shove(S: Dictionary, x: float, y: float, r: float) -> void:
	var foot := _floor(x, y) + Vector3(0, 0.12, 0)
	var from := craft.between(0.0, TAU)
	for i in 3:
		craft.sweep(foot, r * 0.35, r * 1.05, 0.34, GALE, 0.55, {"inner": 0.72, "turns": 1.6, "arc": 0.17, "from": from + i * TAU / 3.0, "sweep": 0.8, "cover": 0.2, "delay": 0.03 * i})
		fx.matter.puff(foot + _way(from + i * TAU / 3.0) * r * 0.5, craft.between(0.8, 1.2), 0.5, _dust(0.28), _way(from + i * TAU / 3.0, 0.2) * 2.2)
	for i in craft.some(7):
		craft.streak(foot + Vector3(0, craft.between(0.1, 0.5), 0), _way(craft.between(0.0, TAU), 0.2) * craft.between(3.5, 6.5), foot.y, 0.035, 0.09, craft.between(0.2, 0.35), TONES[int(S["el"])], 0.5)

## The shield of splinters bursts: long needles of ice fly out over the ground, frost behind them, and break at their end.
func ice_needle(S: Dictionary, e: Dictionary) -> void:
	var ends := _ends(e, 14.0)
	var a: Vector3 = ends[0]
	var b: Vector3 = ends[1]
	var way := (b - a).normalized()
	var far := a.distance_to(b)
	var ice := (S["body"] as Color).lerp(ICE_PALE, 0.55)
	var secs := far / 24.0
	var bodies := fx.abilities.bodies
	for i in 2:
		bodies.sh.bit("shard", FxShapes.tones(S), a + way * (0.5 + 0.3 * i), bodies.along(way), Vector3.ONE * craft.between(0.55, 0.85), secs, {"v": (way + _way(craft.between(0.0, TAU)) * 0.05 * i) * (far - 0.6) / secs, "out": 0.04})
	craft.streak(a + way * 0.4, way * 22.0, a.y - 0.5, 0.10, 0.16, secs, TONES[1], 1.0, 0.0, 0.0)
	for i in craft.some(3):
		var u := craft.between(0.35, 1.0)
		craft.shard(a + way * far * u - Vector3(0, a.y - _floor(e["x"], e["y"]).y + 0.05, 0), (way + Vector3(0, craft.between(0.5, 1.1), 0)).normalized() * craft.between(0.35, 0.7), craft.between(0.12, 0.2), ice, craft.between(0.45, 0.7), u * secs, 1.0)
	if craft.between(0.0, 1.0) < 0.5:
		fx.matter.puff(a + way * far * 0.8 - Vector3(0, 0.2, 0), 0.9, 0.5, FROST_MIST, way * 1.2)

## Stichflamme: one long tongue of fire that darts at who struck her, sparks thrown past him.
func dart_of_fire(S: Dictionary, e: Dictionary) -> void:
	var ends := _ends(e, 17.0)
	var a: Vector3 = ends[0]
	var b: Vector3 = ends[1]
	var way := (b - a).normalized()
	var far := a.distance_to(b)
	for i in 5:
		craft.stream(a + way * 0.25, (way + Vector3(craft.between(-0.05, 0.05), 0.03 * (i - 2), craft.between(-0.05, 0.05))) * far * craft.between(0.78, 1.08), 1.25 - 0.16 * i, S["main"], 0.34 + 0.05 * i, 1.0, 1.6, i * 0.018)
	for i in craft.some(int(5.0 + far * 2.5)):
		var u := craft.between(0.2, 1.0)
		craft.streak(a.lerp(b, u), way * craft.between(3.0, 7.0) + Vector3(0, craft.between(0.4, 2.2), 0) + _way(craft.between(0.0, TAU)) * 0.8, a.y - 0.4, craft.between(0.04, 0.08), 0.08, craft.between(0.35, 0.7), FIRE_THROWN, 0.9, -8.0, 1.2, u * 0.1)
	for i in craft.some(3):
		fx.matter.puff(a.lerp(b, craft.between(0.4, 1.0)) + Vector3(0, 0.3, 0), 1.1, 0.8, Fx.SOOT, way * 0.6 + Vector3(0, 0.9, 0))
	hit(S, b, way)
	fx.flash(a.lerp(b, 0.6), Color(1.0, 0.52, 0.20), 8.0, far * 0.6 + 1.0, 0.25)

## Kurzschluss: the way she jumped discharges, a thick bolt low over the ground, arcs off both ends.
func short_circuit(S: Dictionary, e: Dictionary) -> void:
	var a := _up(e["x"], e["y"], 15.0)
	var to: Vector2 = e["points"][0]
	var b := _up(to.x, to.y, 15.0)
	if a.distance_to(b) < 0.3:
		return
	craft.stroke(a, b, 0.62, BOLT_TONE, 0.20, 0.0, 2, 3, 0.8)
	craft.stroke(a, b, 0.42, BOLT_TONE, 0.24, 0.07, 2, 2, 1.1)
	craft.stroke(a, b, 0.24, BOLT_TONE, 0.22, 0.16, 1, 2, 1.3)
	var far := a.distance_to(b)
	for i in craft.some(int(3.0 + far * 1.6)):
		var p := _floor(lerpf(e["x"], to.x, craft.between(0.0, 1.0)), lerpf(e["y"], to.y, craft.between(0.0, 1.0))) + Vector3(0, 0.08, 0)
		craft.stroke(p, p + _way(craft.between(0.0, TAU)) * craft.between(0.5, 1.0), 0.16, BOLT_TONE, 0.16, craft.between(0.04, 0.28), 1, 1, 0.9)
	for i in 5:
		var u := (i + craft.between(0.2, 0.8)) / 5.0
		craft.crawl(_floor(lerpf(e["x"], to.x, u), lerpf(e["y"], to.y, u)) + Vector3(0, 0.06, 0), 0.42, 0.9, BOLT_TONE, 0.08 + 0.10 * i, 1.1)
	for end: Vector3 in [a, b]:              # both ends burst: leaders tear out over the ground
		var g := _px(end)
		for i in craft.some(4):
			craft.earth_bolt(_floor(g.x, g.y) + Vector3(0, 0.06, 0), craft.between(0.0, TAU), craft.between(0.8, 1.5), BOLT_TONE, craft.between(0.0, 0.14), 0.20)
	hit(S, a, (a - b).normalized())
	hit(S, b, (b - a).normalized())
	fx.flash(a.lerp(b, 0.5) + Vector3(0, 0.4, 0), BOLT_TONE, 11.0, far * 0.7 + 1.8, 0.26)

## The painted beasts leave their element where they run or fly.
func _paw_trail(S: Dictionary, st: Dictionary, p: Vector3, s: float) -> void:
	var ts: Dictionary = st.get_or_add("trail", {})
	var was: Vector3 = ts.get("was", p)
	var f := _heading(ts, p, 0.0)
	ts["was"] = p
	if was.distance_to(p) > 0.02 and was.distance_to(p) < 2.0:
		trail(S, ts, p, f, s)

func _pack_trails(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var list: Array = t.get("wolves", t.get("birds", []))
	for i in mini(4, list.size()):         # the first four are enough: a trail, not a carpet
		var one: Dictionary = list[i]
		if one.has("x"):
			_paw_trail(S, st.get_or_add("trail%d" % i, {}), _up(one["x"], one["y"], maxf(8.0, float(one.get("h", 0.0)))), 0.7)

# ---------------------------------------------------------------- what every element has

## Something small of the element that flies.
func shot_of(S: Dictionary, st: Dictionary, t: Dictionary) -> bool:
	var s: float = t.get("s", 1.0)
	if s <= 0.01:
		return true
	var p := _up(t.get("x", 0.0), t.get("y", 0.0), t.get("h", 18.0))
	match int(S["el"]):
		0, 6:
			var f := _heading(st, p, t.get("dir", 0.0))
			craft.jet(p + f * 0.15 * s, -f * 1.5 * s, 0.8 * s, S["main"] if int(S["el"]) == 0 else SOUL_FIRE, float(t.get("id", 0)) * 5.0, 0.95, 1.4)
			trail(S, st, p, f, s)
		1:
			ice_arrow(S, st, t)
		2:
			trail(S, st, p, _heading(st, p, t.get("dir", 0.0)), 1.0)
			if _beat(st, "ball", 0.05):
				craft.crawl(p - Vector3(0, 0.3, 0), 0.3 * s + 0.1, 0.6, BOLT_TONE, 0.0, 1.0)
		3:
			swallow(S, st, t)
		5:
			pilgrim(S, st, t)
		_:
			return false
	return true

## Many small things of the element.
func bits(S: Dictionary, st: Dictionary, t: Dictionary) -> bool:
	var P: Array = t.get("show", [])
	var el := int(S["el"])
	if el < 0 or el == 4 or t.has("pic"):
		return false
	var was: Dictionary = st.get("was", {})
	for i in mini(P.size(), 16):
		var q: Vector3 = P[i]
		var p := _up(q.x, q.y, q.z)
		var f: Vector3 = st.get("f%d" % i, Vector3(0, -1, 0))
		if was.has(i):
			var d: Vector3 = p - (was[i] as Vector3)
			if d.length() > 0.01 and d.length() < 2.0:
				f = f.lerp(d.normalized(), 0.5).normalized()
		was[i] = p
		st["f%d" % i] = f
		match el:
			0:
				craft.jet(p + f * 0.12, -f * 0.95, 0.55, S["main"], i * 3.0, 0.95, 1.4)
			6:
				craft.jet(p + f * 0.10, -f * 0.85, 0.42, SOUL_FIRE, i * 3.0, 0.8, 1.3)
			1:
				craft.hold(p - f * 0.2, f * 0.45, 0.11, (S["body"] as Color).lerp(ICE_PALE, 0.4), i * 3.0)
			_:
				if _beat(st, "b%d" % i, 0.06):
					craft.wisp(p, p - f * 0.6, 0.16, 0.06, TONES[el], 0.2, 0.0, 0.9, 0.9)
		if _beat(st, "s%d" % i, 0.09):
			craft.streak(p, -f * craft.between(0.2, 1.0) + Vector3(0, 0.3, 0), p.y - 0.8, 0.04, 0.09, craft.between(0.3, 0.6), TONES[el], 0.9, -1.0, 1.4)
	st["was"] = was
	return true

## A place on which the element lies.
func ground_of(S: Dictionary, st: Dictionary, t: Dictionary) -> bool:
	if not t.has("r"):
		return false
	match int(S["el"]):
		0:
			burning_ground(S, st, t)
		1:
			winter_ring(S, st, t)
		2:
			charged_field(S, st, t)
		3:
			small_whirl(S, st, t)
		4:
			quicksand(S, st, t)
		6:
			abyss(S, st, t)
		_:
			return false
	return true

## A small whirlwind.
func small_whirl(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var k: float = clampf(t.get("k", 1.0), 0.0, 1.0)
	var own := float(t.get("id", 0))
	var foot := _floor(t["x"], t["y"])
	if k < 0.05:
		return
	craft.swirl(foot, 0.55 * k, 0.18, 1.35 * k, 4.2, GALE, 0.75, own, 0.22)
	craft.swirl(foot + Vector3(0, 0.06, 0), 0.62 * k, 0.30, 0.0, 3.2, GALE, 0.45, own + 2.0, 0.2, 0.6, fx.time * 7.0)
	if _beat(st, "dust", 0.12):
		fx.matter.puff(foot + Vector3(0, 0.12, 0), 0.8, 0.5, _dust(0.28), _way(craft.between(0.0, TAU)) * 1.0 + Vector3(0, 0.4, 0))
	if _beat(st, "leaf", 0.07):
		var a := craft.between(0.0, TAU)
		craft.streak(foot + _way(a) * 0.4 + Vector3(0, craft.between(0.1, 0.9), 0), _way(a + PI * 0.5) * 3.0 + Vector3(0, 0.8, 0), foot.y, 0.03, 0.10, 0.3, TONES[int(S["el"])], 0.5, 0.0, 1.0, 0.0, 0.6)

## Sparks that jump from her to them: lightning strikes, the rest flies as a thread of its element.
func sparks(S: Dictionary, e: Dictionary) -> void:
	var el := int(S["el"])
	var a := _up(e["x"], e["y"], 20.0)
	var gap: float = e.get("gap", 0.0)
	var n := 0
	for p in e["points"]:
		if n >= 14:
			break
		var b := _up(p.x, p.y, 16.0)
		var wait := n * gap
		if el == 2:
			craft.stroke(a, b, 0.28, BOLT_TONE, 0.14, wait, 1, 2)
		elif el == 5:
			craft.shaft(a, b - a, 0.30, GOLD, 0.28, wait, 0.8, 0.9, 0.9)
		elif el == 0:
			craft.stream(a, b - a, 0.6, S["main"], 0.26, 1.0, 1.6, wait)
		else:
			craft.wisp(a, b, 0.28, 0.14, TONES[el], 0.32, wait, 1.0, 0.7)
		fx.abilities._after(wait, func() -> void: hit(S, b, (b - a).normalized()))
		n += 1

# ---------------------------------------------------------------- things of single spells

## Frostbild: she leaves herself behind in ice: tall splinters stand close together.
func ice_statue(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var own := float(t.get("id", 0)) * 13.0
	var foot := _floor(t["x"], t["y"])
	var body: Color = S["body"]
	if not st.has("born"):
		st["born"] = fx.time
		_ice_blow(S, foot, 0.7, 0.7)
	var grown := fx.time - float(st["born"]) > 0.4       # it shoots up by itself and sinks with its time
	craft.keep(st, foot, clampf(float(t.get("k", 1.0)), 0.0, 1.0) if grown else 1.0, func() -> void: _statue(foot, own, body))
	if _beat(st, "mist", 0.3):
		fx.matter.puff(foot + Vector3(craft.between(-0.4, 0.4), 0.2, 0.1), 1.0, 1.0, FROST_MIST, Vector3(craft.between(-0.4, 0.4), 0.1, 0))

func _statue(foot: Vector3, own: float, body: Color) -> void:
	for i in 11:
		var h := _chance(own + i)
		var a := i * 2.39996 + own
		var near := i < 5
		var long := (1.25 + 0.4 * h) if near else (0.5 + 0.35 * h)
		craft.hold(foot + _way(a) * (0.10 if near else 0.32) - Vector3(0, 0.08, 0), _way(a, (1.42 if near else 0.95) + 0.1 * h) * long, long * (0.24 if near else 0.26), body.lerp(ICE_PALE, 0.4 * h), own + i, -h * 0.1, 10.0, 0.95)

## A shape of shadow that stands in her place.
func ghost(_S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var own := float(t.get("id", 0))
	var foot := _floor(t["x"], t["y"])
	fx.matter.cloud(foot + Vector3(0, 0.75, 0), 1.0, Color(0.03, 0.01, 0.06, 0.85), own)
	craft.swirl(foot + Vector3(0, 0.04, 0), 0.62, 0.40, 1.4, 1.3, SOUL, 0.95, own, 0.45)
	craft.swirl(foot + Vector3(0, 0.05, 0), 0.75, 0.35, 0.0, 0.9, SOUL, 0.7, own + 3.0, 0.4)
	if _beat(st, "threads", 0.10):
		var a := craft.between(0.0, TAU)
		craft.wisp(foot + _way(a) * 0.3, foot + _way(a) * 0.5 + Vector3(0, craft.between(1.0, 1.7), 0), 0.16, 0.25, SOUL, craft.between(0.4, 0.7), 0.0, 0.9, 0.7)

## Threads of gold between points (the triangle of the Dreigestirn, the band of the light fairy).
func gold_threads(st: Dictionary, t: Dictionary) -> void:
	var P: Array = t.get("show", [])
	var h: float = t.get("lh", 6.0)
	if P.size() < 2 or not _beat(st, "tie", 0.09):
		return
	for i in P.size() - 1:
		var a := _up(P[i].x, P[i].y, h)
		var b := _up(P[i + 1].x, P[i + 1].y, h)
		craft.wisp(a, b, 0.20, 0.07, GOLD, 0.26, 0.0, 0.85, 0.95)
		craft.streak(a.lerp(b, craft.between(0.0, 1.0)), Vector3(0, craft.between(0.3, 1.0), 0), a.y - 0.2, 0.04, 0.10, craft.between(0.4, 0.8), GOLD, 1.0, 0.3, 1.0)

func crane_ring(st: Dictionary, t: Dictionary) -> void:
	var r := float(t.get("rr", 0.0)) / U.UNITS_PER_M
	var k: float = clampf(t.get("fade", 1.0), 0.0, 1.0)
	if r < 0.2 or k < 0.05:
		return
	for i in 2:                    # two feathers of light follow the dance, no closed ring
		craft.swirl(_floor(t["x"], t["y"]) + Vector3(0, 0.07, 0), r * (1.0 - 0.12 * i), _band(r, 0.30), 0.0, 1.0, GOLD, 0.45 * k, float(t.get("id", 0)) + i, 0.05, 0.16, fx.time * 1.6 + i * PI)
	if _beat(st, "edge", 0.06):
		var e := _out(t["x"], t["y"], craft.between(0.0, TAU), r * craft.between(0.94, 1.0))
		craft.shaft(e, Vector3(0, craft.between(0.4, 1.0), 0), craft.between(0.14, 0.26), GOLD, craft.between(0.4, 0.8), 0.0, 0.9, 0.0, 0.5 * k)
	if _beat(st, "rise", 0.10):
		var p := _out(t["x"], t["y"], craft.between(0.0, TAU), r * sqrt(craft.between(0.1, 1.0)))
		craft.shaft(p, Vector3(0, craft.between(0.6, 1.2), 0), 0.2, GOLD, 0.5, 0.0, 0.9, 0.0, 0.5 * k)

## What heals: threads and rays rise softly, green over the spring, golden over a seed of light.
func blessing(st: Dictionary, t: Dictionary) -> void:
	var k: float = clampf(t.get("k", 1.0), 0.0, 1.0)
	if k < 0.1:
		return
	var foot := _floor(t["x"], t["y"])
	if t.get("light", false):
		if _beat(st, "rays", 0.10):
			var p := _up(t["x"], t["y"], 12.0)
			for i in 4:
				var a := i * TAU / 4.0 + fx.time
				craft.shaft(p, Vector3(cos(a), sin(a), 0) * 0.55, 0.11, GOLD, 0.24, 0.0, 0.2, 0.0, 0.7 * k)
			craft.streak(p, _way(craft.between(0.0, TAU)) * 0.3 + Vector3(0, 0.8, 0), foot.y, 0.045, 0.10, 0.7, GOLD, 1.0, 0.3, 1.0)
		return
	if not t.get("spring", false):
		return
	var r := float(t["r"]) / U.UNITS_PER_M
	craft.swirl(foot + Vector3(0, 0.05, 0), r * 0.8, 0.10, 0.0, 0.25, LIFE, 0.55 * k, float(t.get("id", 0)), 0.15)
	if _beat(st, "rise", 0.08):
		var p := _out(t["x"], t["y"], craft.between(0.0, TAU), r * sqrt(craft.between(0.0, 0.8)))
		craft.wisp(p, p + Vector3(craft.between(-0.15, 0.15), craft.between(0.7, 1.4), 0), 0.13, 0.10, LIFE, craft.between(0.6, 1.0), 0.0, 0.8, 0.6)
	if _beat(st, "ray", 0.25):
		var p := _out(t["x"], t["y"], craft.between(0.0, TAU), r * sqrt(craft.between(0.0, 0.7)))
		craft.shaft(p, Vector3(0, craft.between(1.2, 2.0), 0), 0.24, LIFE, 0.8, 0.0, 0.9, 0.0, 0.45 * k)

# ---------------------------------------------------------------- what she wears

## The shield while it holds. The fuller it is, the more of it goes round her. False: the old bodies draw it.
func shield(f, S: Dictionary) -> bool:
	var hero := sim.hero
	var full := clampf(f.cur / maxf(1.0, f.cap), 0.0, 1.0)
	var n := 2 + int(full * 5.0)
	var lift: float = hero.jump_height
	var c := _up(hero.x, hero.y, 18.0 + lift)
	var lit := 1.0 if f.flash <= 0.0 else 1.6
	match int(f.el):
		0:
			for i in 2 + int(full * 2.0):
				var a := fx.time * 3.4 + i * TAU / (2.0 + int(full * 2.0))
				craft.jet(c + _way(a) * 0.95 + Vector3(0, 0.16 * sin(a * 2.0 + fx.time), 0), _way(a - PI * 0.45) * 1.45 + Vector3(0, 0.30, 0), 0.85, S["main"], i * 3.0, 0.95 * minf(lit, 1.1), 1.4)
			if _beat(_guard, "ember", 0.09):
				var a := craft.between(0.0, TAU)
				craft.streak(c + _way(a) * 0.9, _way(a + PI * 0.5) * 1.4 + Vector3(0, craft.between(0.6, 1.6), 0), c.y - 0.5, 0.045, 0.08, 0.6, FIRE_THROWN, 0.7, -2.0, 1.2)
		1:
			for i in n + 2:
				var a := fx.time * 1.6 + i * TAU / (n + 2)
				var bob := sin(fx.time * 2.0 + i * 1.7) * 0.08
				craft.hold(c + _way(a) * 1.0 + Vector3(0, bob - 0.45, 0), (Vector3(0, 1, 0) + _way(a) * 0.22).normalized() * (0.95 + 0.30 * (i % 2)), 0.33, (S["body"] as Color).lerp(ICE_PALE, 0.7 if lit <= 1.0 else 1.0), i * 7.0, 1.0, 10.0, 1.3 * lit)
		2:
			if _beat(_guard, "arc", 0.05):
				for i in 2 if full > 0.4 else 1:
					var a := fx.time * 3.0 + i * PI + craft.between(-0.7, 0.7)
					var h := Vector3(0, craft.between(-0.35, 0.40), 0)
					craft.stroke(c + _way(a) * 0.95 + h, c + _way(a + craft.between(0.9, 1.5)) * 0.95 + h * 0.3, 0.38 * lit, BOLT_TONE, 0.15, 0.0, 1, 2, 0.9)
			if _beat(_guard, "feeler", 0.13):
				var a := craft.between(0.0, TAU)
				var end := _floor(hero.x, hero.y) + _way(a) * craft.between(1.0, 1.4) + Vector3(0, 0.05, 0)
				craft.stroke(c + _way(a - 0.4) * 0.8, end, 0.26 * lit, BOLT_TONE, 0.14, 0.0, 0, 1, 0.9)
				craft.crawl(end, 0.26, 0.7, BOLT_TONE, 0.0, 0.8)
		3:
			craft.swirl(_floor(hero.x, hero.y) + Vector3(0, 0.10 + lift / U.UNITS_PER_M, 0), 1.05, 0.62, 0.0, 2.4, GALE, 0.45 * lit * (0.5 + 0.5 * full), 1.0, 0.12, 0.62, fx.time * 6.0)
			craft.swirl(c + Vector3(0, 0.1, 0), 0.98, 0.74, 0.0, 2.9, GALE, 0.45 * lit * (0.5 + 0.5 * full), 5.0, 0.08, 0.45, fx.time * 8.0 + 2.0)
		4, -1:
			var col := _stone(S).lightened(0.32) if int(f.el) == 4 else IRON.lightened(0.15)
			for i in n:
				var a := fx.time * 1.1 + i * TAU / n
				craft.hold(c + _way(a) * 1.0 + Vector3(0, -0.46, 0), Vector3(0, 1.0 + 0.2 * (i % 2), 0) + _way(a) * 0.14, 0.46, col.lightened(0.0 if lit <= 1.0 else 0.35), i * 7.0, 1.0, 10.0, 0.18 if int(f.el) == 4 else 0.55)
			if int(f.el) == 4 and _beat(_guard, "dust", 0.25):
				fx.matter.puff(_floor(hero.x, hero.y) + _way(craft.between(0.0, TAU)) * 0.9 + Vector3(0, 0.1, 0), 0.7, 0.6, _dust(0.24), Vector3(0, 0.3, 0))
		5:
			for i in 3:
				craft.swirl(c + Vector3(0, -0.3 + 0.3 * i, 0), 0.95 - 0.06 * absf(i - 1.0), 0.80, 0.0, 1.3 - 0.4 * i, GOLD, 0.65 * lit * (0.4 + 0.6 * full), 2.0 + i, 0.05, 0.42, fx.time * (1.8 - 0.5 * i) + i * 2.1)
			if _beat(_guard, "gold", 0.12):
				var a := craft.between(0.0, TAU)
				craft.streak(c + _way(a) * 0.9 - Vector3(0, 0.4, 0), Vector3(0, craft.between(0.5, 1.2), 0), c.y - 1.0, 0.04, 0.11, 0.8, GOLD, 1.0, 0.2, 1.0)
		6:
			for i in 3:                # torn veils creep round her feet, no closed ring
				craft.swirl(_floor(hero.x, hero.y) + Vector3(0, 0.08 + 0.02 * i, 0), 1.15 - 0.17 * i, 0.38, 0.0, 1.5, Color(0.20, 0.09, 0.36).lerp(SOUL, 0.12 * i), 0.8 * lit * (0.5 + 0.5 * full), 3.0 + i, 0.8, 0.21, fx.time * (1.5 + 0.3 * i) + i * 2.1)
			for i in 2 + int(full * 3.0):
				var a := fx.time * 1.9 + i * TAU / (2.0 + int(full * 3.0))
				craft.jet(c + _way(a) * 0.95, _way(a - PI * 0.45) * 0.95 + Vector3(0, 0.18, 0), 0.5, SOUL_FIRE, i * 3.0, 0.9, 1.3)
			if _beat(_guard, "threads", 0.12):
				var a := craft.between(0.0, TAU)
				craft.wisp(c + _way(a) * 0.9 - Vector3(0, 0.45, 0), c + _way(a + 0.9) * 0.9 + Vector3(0, craft.between(0.0, 0.5), 0), 0.17, 0.2, SOUL, 0.5, 0.0, 0.9, 0.85)
		_:
			return false
	return true

## The rim of her aura: her element walks round it, low over the ground.
func aura_rim(el: int, S: Dictionary, x: float, y: float, r_px: float, pulse: float) -> bool:
	var r := r_px / U.UNITS_PER_M
	var st := _rim_state
	var foot := _floor(x, y)
	var k := 0.55 + 0.45 * minf(1.0, pulse)
	match el:
		0:
			if _beat(st, "flame", 0.07):
				var p := _out(x, y, craft.between(0.0, TAU), r * craft.between(0.9, 1.0))
				if _dry(p):
					var high := craft.between(0.45, 0.85)
					fx.matter.blaze_up(p, high * 1.2, high, craft.between(0.4, 0.7), S["main"])
			if _beat(st, "ember", 0.05):
				var p := _out(x, y, craft.between(0.0, TAU), r * sqrt(craft.between(0.3, 1.0)))
				craft.streak(p + Vector3(0, 0.08, 0), Vector3(craft.between(-0.3, 0.3), craft.between(0.6, 1.5), 0), p.y, 0.04, 0.08, craft.between(0.6, 1.1), FIRE_THROWN, 0.7, 0.0, 1.0)
		1:
			var many := clampi(int(r * 9.0), 12, 34)       # a low hedge of ice that wanders round her, with gaps
			for i in many:
				var h := _chance(i * 3.3)
				if h > 0.8:
					continue
				var a := fx.time * 0.12 + (i + 0.6 * h) * TAU / many
				var long := (0.36 + 0.62 * h) * (0.8 + 0.5 * k)
				craft.hold(_out(x, y, a, r * (0.95 + 0.06 * h)) - Vector3(0, 0.05, 0), _way(a + 0.5 * (h - 0.4), 0.9 + 0.4 * h) * long, long * 0.34, (S["body"] as Color).lerp(ICE_PALE, 0.25 + 0.3 * h), i * 7.0)
			if _beat(st, "splinter", 0.07):
				var a := craft.between(0.0, TAU)
				var long := craft.between(0.2, 0.42) * (1.0 + 0.4 * pulse)
				craft.shard(_out(x, y, a, r * craft.between(0.9, 1.0)) - Vector3(0, 0.04, 0), _way(a, 1.0) * long, long * 0.25, (S["body"] as Color).lerp(S["light"], 0.3), craft.between(0.6, 1.0))
			if _beat(st, "mist", 0.22):
				var a := craft.between(0.0, TAU)
				fx.matter.puff(_out(x, y, a, r * 0.9) + Vector3(0, 0.12, 0), 1.0, 1.0, FROST_MIST, _way(a + PI * 0.5) * 0.5)
		2:
			if _beat(st, "arc", 0.10 if pulse < 0.2 else 0.04):
				var a := craft.between(0.0, TAU)
				craft.stroke(_out(x, y, a, r) + Vector3(0, 0.08, 0), _out(x, y, a + craft.between(0.35, 0.8), r) + Vector3(0, 0.08, 0), 0.15, BOLT_TONE, 0.13, 0.0, 0, 1, 0.7)
		3:
			for i in 3:                # three gusts of their own length and way, dust under them
				craft.swirl(foot + Vector3(0, 0.10 + 0.07 * i, 0), r * (1.0 - 0.08 * i), _band(r, 0.35 + 0.12 * i), 0.0, 1.5 + 0.3 * i, GALE, 0.5 * k, 1.0 + 2.0 * i, 0.15, 0.20 - 0.04 * i, fx.time * (2.0 + 0.4 * i) + i * 2.2)
			if _beat(st, "dust", 0.10):
				var a := craft.between(0.0, TAU)
				fx.matter.puff(_out(x, y, a, r * craft.between(0.85, 1.0)) + Vector3(0, 0.12, 0), craft.between(0.8, 1.2), 0.6, _dust(0.36), _way(a + PI * 0.5) * 1.8 + Vector3(0, 0.3, 0))
		4:
			if _beat(st, "dust", 0.12):
				var a := craft.between(0.0, TAU)
				fx.matter.puff(_out(x, y, a, r * 0.97) + Vector3(0, 0.08, 0), 0.75, 0.6, _dust(0.24), _way(a + PI * 0.5) * 0.8)
		5:
			if _beat(st, "ray", 0.05):
				craft.shaft(_out(x, y, craft.between(0.0, TAU), r * craft.between(0.96, 1.02)), Vector3(0, craft.between(0.5, 1.3), 0), craft.between(0.16, 0.30), GOLD, craft.between(0.5, 0.9), 0.0, 0.9, 0.0, 0.5 * k)
			if _beat(st, "gold", 0.10):
				craft.streak(_out(x, y, craft.between(0.0, TAU), r) + Vector3(0, 0.1, 0), Vector3(0, craft.between(0.3, 0.9), 0), foot.y, 0.04, 0.11, craft.between(0.6, 1.1), GOLD, 1.0, 0.2, 1.0)
		6:
			for i in 8:                    # small flames of soul walk the rim, dark smoke behind them
				var a := fx.time * 0.7 + i * TAU / 8.0 + 0.3 * sin(fx.time + i * 2.0)
				var p := _out(x, y, a, r * 0.98) + Vector3(0, 0.12, 0)
				craft.jet(p, _way(a - PI * 0.5) * 0.35 + Vector3(0, 0.95 + 0.25 * sin(fx.time * 5.0 + i), 0), 0.62, SOUL_FIRE, i * 3.0, 0.65 + 0.35 * k, 1.2)
			if _beat(st, "smoke", 0.12):
				var a := craft.between(0.0, TAU)
				fx.matter.puff(_out(x, y, a, r * 0.97) + Vector3(0, 0.1, 0), 0.9, 0.8, GLOOM, _way(a + PI * 0.5) * 0.7)
			if _beat(st, "thread", 0.12):
				var a := craft.between(0.0, TAU)
				craft.wisp(_out(x, y, a, r), _out(x, y, a + 0.35, r * 0.95) + Vector3(0, craft.between(0.4, 0.8), 0), 0.15, 0.2, SOUL, 0.5, 0.0, 0.8, 0.7)
		_:
			for i in 2:
				craft.swirl(foot + Vector3(0, 0.12, 0), r * (1.0 - 0.06 * i), _band(r, 0.45), 0.0, 1.6, STEEL, 0.30 * k, 1.0 + i, 0.08, 0.10 + 0.04 * i, fx.time * 1.6 + i * 2.6)
			return false
	return true

func _torn_soul(x: float, y: float) -> void:
	var c := _up(x, y, 20.0)
	var from := craft.between(0.0, TAU)
	for i in craft.some(7):                 # threads fly off all round and curl up, smoke rises where it stood
		var a := from + i * TAU / 7.0
		craft.wisp(c + _way(a) * 0.45, c + _way(a + 0.7, craft.between(0.1, 0.7)) * craft.between(1.2, 1.9), 0.26, 0.42, SOUL, craft.between(0.4, 0.65), 0.012 * i, 1.0, 0.8)
	for i in 3:
		craft.jet(c + _way(from + i * TAU / 3.0) * 0.6, _way(from + i * TAU / 3.0, 0.9) * 1.1, 0.7, SOUL_FIRE, i * 3.0, 0.9, 1.3)
	for i in 2:
		fx.matter.puff(c + Vector3(craft.between(-0.4, 0.4), -0.2, 0.1), 1.3, 0.8, GLOOM, Vector3(0, 0.9, 0))
	fx.flash(c, SOUL, 6.0, 3.0, 0.35)

## Suehne: over who struck her hangs a brand of light, three rays that point down at him; gold drips from it.
func atonement(st: Dictionary, t: Dictionary) -> void:
	var P: Array = t.get("show", [])
	if not _beat(st, "brand", 0.08):
		return
	for i in mini(P.size(), 10):
		var q: Vector3 = P[i]
		var p := _up(q.x, q.y, maxf(q.z, 34.0)) + Vector3(0, 0.55, 0)
		var sway := 0.12 * sin(fx.time * 3.0 + i)
		craft.shaft(p + Vector3(0, 0.55, 0), Vector3(sway * 0.5, -1.05, 0), 0.22, GOLD, 0.15, 0.0, 0.15, 0.2, 1.0)
		for side in [-1.0, 1.0]:
			craft.shaft(p + Vector3(side * 0.42 + sway, 0.50, 0), Vector3(-side * 0.26, -0.55, 0), 0.15, GOLD, 0.15, 0.0, 0.15, 0.1, 0.8)
		craft.streak(p - Vector3(craft.between(-0.15, 0.15), 0.3, 0), Vector3(craft.between(-0.3, 0.3), 0.2, 0), p.y - 1.8, 0.05, 0.09, craft.between(0.4, 0.8), GOLD, 1.0, -4.0, 1.0)

## Dornenwall: thorns of stone round her feet. Seelenpfand: the souls she holds circle her.
func wall_worn(el: int, S: Dictionary, x: float, y: float, n: int) -> bool:
	if el == 4:
		var stone := _stone(S)
		for i in 11:
			var a := i * TAU / 11.0 + 0.2 * _chance(i * 3.1)
			var long := 0.62 + 0.42 * _chance(i * 1.7)
			craft.hold(_out(x, y, a, 0.66) - Vector3(0, 0.05, 0), _way(a, 0.80) * long, 0.23, stone.lightened(0.34), 40.0 + i, 1.0, 10.0, 0.15)
		return true
	if el == 6:
		var held: int = _guard.get("souls", 0) if fx.time - float(_guard.get("souls_t", -9.0)) < 0.2 else 0      # without a soul nobody calls here
		_guard["souls_t"] = fx.time
		if n > held:      # one more: it is torn out of who touched her and winds round her
			var a := craft.between(-0.8, 0.8)
			for i in 4:
				craft.wisp(_out(x, y, a + craft.between(-0.4, 0.4), craft.between(1.0, 1.6)) + Vector3(0, craft.between(0.2, 0.9), 0), _up(x, y, 26.0) + _way(a + 1.6 + 0.5 * i) * 0.9, 0.30, 0.45, SOUL, 0.55, 0.04 * i, 1.1, 0.75)
		_guard["souls"] = n
		for i in mini(n, 8):
			var a := fx.time * 2.2 + i * TAU / n
			var p := _up(x, y, 26.0 + 6.0 * sin(fx.time * 2.0 + i)) + _way(a) * 0.95
			craft.jet(p, _way(a - PI * 0.45) * 1.25 + Vector3(0, 0.16, 0), 0.72, SOUL_FIRE, i * 3.0, 1.0, 1.4)
			if _beat(_guard, "soul%d" % i, 0.09):
				craft.wisp(p, p + _way(a - PI * 0.55) * craft.between(0.6, 1.1), 0.18, 0.2, SOUL, 0.4, 0.0, 0.8, 0.85)
		return true
	return false
