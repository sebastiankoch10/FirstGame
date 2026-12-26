class_name FxPlace
extends FxLine
## What happens round a place: novas, rains, fields, whirls and waves, after their counterpart in Path of Exile (docs/
## Design/Faehigkeiten, VFX & Audio.md "Vorbild Path of Exile").

const FORMS := ["nova", "regen", "flaeche", "wirbel", "welle"]
const IRON := Color(0.34, 0.37, 0.44)

func event(e: Dictionary, S: Dictionary) -> bool:
	var form: String = e.get("form", "")
	if not form in FORMS:
		return false
	return _common(e, S, form, int(e.get("el", -1)))

## What means the same in every form that happens round a place.
func _common(e: Dictionary, S: Dictionary, form: String, el: int) -> bool:
	var x: float = e.get("x", 0.0)
	var y: float = e.get("y", 0.0)
	match e["t"]:
		"ab_pierce":
			hit(S, _up(x, y, 16.0), _way(deg_to_rad(e.get("dir", 0.0))))
			return true
		"ab_burst":
			if form == "regen" and el == 0:
				comet_blow(S, x, y, float(e["radius"]) / U.UNITS_PER_M)
			else:
				blow(S, x, y, maxf(0.5, float(e["radius"]) / U.UNITS_PER_M), 1.3 if e.get("big", false) else 1.0)
			return true
		"ab_land":
			blow(S, x, y, clampf(float(e["radius"]) / U.UNITS_PER_M, 0.5, 2.6))
			return true
		"ab_nova":
			nova(S, x, y, float(e["radius"]) / U.UNITS_PER_M)
			return true
		"ab_strike":
			if el == 2:
				thunder(S, x, y, maxf(0.7, float(e["radius"]) / U.UNITS_PER_M), e["big"])
			elif el == 5:
				falling_star(S, x, y, maxf(0.7, float(e["radius"]) / U.UNITS_PER_M))
			else:
				blow(S, x, y, maxf(0.6, float(e["radius"]) / U.UNITS_PER_M))
			return true
		"ab_drop":
			return drop(S, x, y, form, el)
		"ab_pillar":
			pillar(S, x, y, float(e["radius"]) / U.UNITS_PER_M, e.get("big", false))
			return true
		"ab_zap":
			craft.stroke(_up(e["cx"], e["cy"], 14.0), _up(x, y, 16.0), 0.26, BOLT_TONE if el == 2 else S["main"], 0.13, 0.0, 1, 2)
			hit(S, _up(x, y, 16.0), _way(deg_to_rad(U.pdir(e["cx"], e["cy"], x, y))))
			return true
		"ab_arcs":
			for a in e["arcs"]:
				if a is Array and a.size() >= 4:
					craft.stroke(_up(a[0], a[1], 14.0), _up(a[2], a[3], 14.0), 0.26, BOLT_TONE, 0.14, 0.0, 1, 2)
			return true
		"ab_pulse":
			if e["kind"] == "spikes":
				thorns(x, y, float(e["r"]) / U.UNITS_PER_M)
				return true
			if e["kind"] == "flames":
				for i in craft.some(4):
					var p := _out(x, y, craft.between(0.0, TAU), float(e["r"]) / U.UNITS_PER_M * sqrt(craft.between(0.0, 0.8)))
					fx.matter.blast(p + Vector3(0, 0.3, 0), 1.2, 0.5, S["main"], Fx.SOOT, 1.0, Vector3(0, 1.0, 0), 0.75)
				return true
			if el == 3:
				var c := _floor(x, y) + Vector3(0, 0.2, 0)      # a breath out of the ring, no new ring
				var r := float(e["r"]) / U.UNITS_PER_M
				craft.sweep(c, r * 0.55, r * 1.04, 0.32, GALE, 0.5, {"inner": 0.80, "turns": 1.5, "arc": 0.16, "from": craft.between(0.0, TAU), "sweep": 2.0, "cover": 0.15})
				for i in craft.some(5):
					var a := craft.between(0.0, TAU)
					fx.matter.puff(_out(x, y, a, r * 0.8) + Vector3(0, 0.15, 0), craft.between(0.9, 1.4), 0.5, _dust(0.34), _way(a) * 2.6 + Vector3(0, 0.4, 0))
				return true
	return false

func show(kind: String, S: Dictionary, st: Dictionary, t: Dictionary) -> bool:
	match "%s:%s" % [kind, t.get("look", "shot")]:
		"nova:0:spokes":
			fire_wheel(S, st, t)
		"nova:2:ring":
			bolt_cage(S, st, t)
		"nova:3:ring", "flaeche:3:ring":
			carousel(S, st, t)
		"nova:5:dots", "regen:5:dots", "wirbel:5:dots":
			stars(S, st, t)
		"nova:6:dots":
			drawn_souls(S, st, t)
		"nova:-1:ring", "wirbel:-1:spokes":
			steel_ring(S, st, t)
			return false
		"regen:0:shot":
			comet(S, st, t)
		"regen:1:dots":
			hail(S, st, t)
		"regen:2:shot":
			storm_cloud(S, st, t)
		"regen:3:dots":
			slanting(S, st, t)
		"welle:4:rock":
			row_rock(S, st, t)
		"regen:4:rock", "wirbel:4:rock":
			var one := t.duplicate()
			one["r"] = maxf(15.0, float(t.get("r", 10.0)) * 1.9) if kind == "wirbel:4" else maxf(12.0, float(t.get("r", 10.0)) * 1.25)
			rolling_stone(S, st, one)
		"regen:5:shot":
			pilgrim(S, st, t)
		"regen:6:shot":
			black_moon(S, st, t)
		"flaeche:1:field":
			winter_ring(S, st, t)
		"flaeche:2:field":
			charged_field(S, st, t)
		"flaeche:4:field":
			quicksand(S, st, t)
		"flaeche:5:field":
			sun_circle(S, st, t)
		"flaeche:6:field":
			abyss(S, st, t)
		"flaeche:-1:field":
			thorn_field(st, t)
		"wirbel:0:shot":
			fire_devil(S, st, t)
		"wirbel:0:links":
			burning_track(S, st, t)
		"wirbel:1:spokes":
			ice_rose(S, st, t)
		"wirbel:1:dots":
			ice_splinters(S, st, t)
		"wirbel:2:spokes":
			dynamo(S, st, t)
		"wirbel:3:ring":
			blade_whirl(S, st, t)
		"wirbel:6:field":
			gravity_well(S, st, t)
		"welle:1:front", "welle:2:front", "welle:3:front", "welle:5:front", "welle:-1:front":
			front(S, st, t)
		"welle:6:shot":
			var p := _up(t["x"], t["y"], 8.0)
			trail(S, st, p, _heading(st, p, t.get("dir", 0.0)), 1.1)
			return false                # the rider is a body of fx_bodies
		_:
			return false
	return true

## The inner radius of a whirl whose sheet is `wide` metres broad: a big circle is no broader sheet than a small one.
static func _band(r: float, wide: float) -> float:
	return clampf(1.0 - wide / maxf(r, 0.05), 0.05, 0.94)

## How much of a thing shows: it grows in and thins out.
func _whole(t: Dictionary, into: float = 0.25, out: float = 0.3) -> float:
	var k: float = clampf(float(t.get("fade", 1.0)), 0.0, 1.0)
	if t.has("dur") and t.has("age"):
		k *= clampf(minf(float(t["age"]) / into, (float(t["dur"]) - float(t["age"])) / out), 0.0, 1.0)
	return k

# ---------------------------------------------------------------- novas

func nova(S: Dictionary, x: float, y: float, r: float) -> void:
	var foot := _floor(x, y)
	if not _in_picture(foot):
		return
	match int(S["el"]):
		0:
			blow(S, x, y, r)
			for i in 9:
				var a := i * TAU / 9.0 + craft.between(-0.2, 0.2)
				craft.stream(foot + Vector3(0, 0.3, 0), _way(a, 0.06) * r * craft.between(0.9, 1.1), 0.9, S["main"], 0.36, 0.95, 1.4)
		1:
			_ice_blow(S, foot, r, 1.0)
			_ice_ring(S, x, y, r, 1.0)
		2:
			var a0 := craft.between(0.0, TAU)
			for i in 9:
				craft.earth_bolt(foot + Vector3(0, 0.06, 0), a0 + i * TAU / 9.0 + craft.between(-0.2, 0.2), r * craft.between(0.85, 1.05), BOLT_TONE, craft.between(0.0, 0.06), 0.2)
			_bolt_blow(S, foot, minf(r, 1.4), 0.8)
		3:
			_wind_blow(S, foot, r, 1.0)
		4:                         # the ground is thrown up round her, teeth of rock run outwards
			_earth_blow(S, foot, r, 1.0)
			var stone := _stone(S)
			for i in 14:
				var a := (i + craft.between(-0.25, 0.25)) * TAU / 14.0
				var u := craft.between(0.55, 0.95)
				var tooth := _out(x, y, a, r * u) - Vector3(0, 0.08, 0)
				if _dry(tooth):
					craft.shard(tooth, _way(a, 1.0) * craft.between(0.45, 0.95), craft.between(0.24, 0.38), stone.lightened(craft.between(0.0, 0.2)), craft.between(0.6, 0.9), u * 0.12, 0.0, 0.5)
		5:
			_light_blow(S, foot, r, 1.0)
			for i in 14:            # rays run outwards over the ground and stand up where they end
				var a := (i + craft.between(-0.2, 0.2)) * TAU / 14.0
				craft.shaft(_out(x, y, a, r * 0.35) + Vector3(0, 0.12, 0), _way(a, 0.03) * r * 0.62, 0.26, GOLD, 0.34, 0.06, 0.5, 0.2, 0.9)
				if i % 2 == 0:
					craft.shaft(_out(x, y, a, r * craft.between(0.86, 1.0)), Vector3(0, craft.between(0.9, 1.7), 0), 0.30, GOLD, 0.42, 0.14, 0.9, 0.0, 0.8)
		6:
			_dark_blow(S, foot, minf(r, 1.8), 0.9)
			for i in 10:            # and draws in what lives
				var a := i * TAU / 10.0 + craft.between(-0.2, 0.2)
				craft.wisp(_out(x, y, a, r) + Vector3(0, 0.25, 0), foot + Vector3(0, 0.45, 0), 0.36, 0.30, SOUL, craft.between(0.4, 0.65), craft.between(0.0, 0.12), 1.0, 0.6)
				if i % 2 == 0:
					craft.stream(_out(x, y, a + 0.3, r * 0.95) + Vector3(0, 0.35, 0), _way(a + 0.3 + PI) * r * 0.85, 0.55, SOUL_FIRE, 0.42, 0.9, -1.6, 0.05)
		_:
			_steel_blow(S, foot, r, 1.0)
			var bodies := fx.abilities.bodies
			for i in 12:            # twelve blades leave her at once, each with its own cut in the air
				var a := (i + craft.between(-0.1, 0.1)) * TAU / 12.0
				var fly := _way(a) * r * 0.72
				bodies.sh.bit("sword", FxShapes.tones(S), foot + _way(a) * r * 0.25 + Vector3(0, 0.45, 0), bodies.along(_way(a)), Vector3.ONE * 0.95, 0.24, {"v": fly / 0.24, "out": 0.05})
				craft.wisp(foot + _way(a) * r * 0.2 + Vector3(0, 0.45, 0), foot + _way(a) * r + Vector3(0, 0.4, 0), 0.18, 0.0, STEEL, 0.30, 0.05, 0.9, 1.0)
				craft.streak(foot + _way(a) * r * 0.95 + Vector3(0, 0.4, 0), _way(a + craft.between(-0.5, 0.5), 0.3) * craft.between(2.0, 5.0), foot.y, 0.04, 0.05, 0.4, STEEL_SPARK, 1.0, -12.0, 1.4)
			for i in 3:
				craft.sweep(foot + Vector3(0, 0.35, 0), r * 0.30, r * 0.6, 0.22, STEEL, 0.5, {"inner": 0.72, "turns": 2.0, "cover": 0.2, "arc": 0.24, "from": i * TAU / 3.0, "sweep": 1.2})

## A crown of splinters at the rim of a circle.
func _ice_ring(S: Dictionary, x: float, y: float, r: float, k: float) -> void:
	var n := craft.some(clampi(int(r * 14.0), 10, 34), k)
	for i in n:
		var a := (i + craft.between(-0.3, 0.3)) * TAU / n
		var long := craft.between(0.4, 0.85)
		craft.shard(_out(x, y, a, r * craft.between(0.86, 1.0)) - Vector3(0, 0.05, 0), _way(a, craft.between(0.7, 1.2)) * long, long * 0.24, (S["body"] as Color).lerp(S["light"], craft.between(0.0, 0.4)), craft.between(0.5, 0.9), 0.05, 1.0, 0.3)

## Feuerrad: four arms of flame that turn about her, sparks fly off their ends.
func fire_wheel(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var k := _whole(t, 0.12, 0.2)
	var reach := float(t.get("len", 0.0)) / U.UNITS_PER_M
	if reach < 0.1 or k <= 0.02:
		return
	var c := _floor(t["x"], t["y"]) + Vector3(0, 0.35, 0)
	var rot := deg_to_rad(t.get("rot", 0.0))
	for arm in 4:
		var head := rot + arm * PI * 0.5
		for j in 4:              # one unbroken bow of flame, bent backwards like the arm of a firework
			var u := 0.08 + 0.21 * j
			var p := _way(head - u * 1.05) * reach * u
			var on := _way(head - (u + 0.40) * 1.05) * reach * minf(1.02, u + 0.40) - p
			craft.jet(c + p, on, (1.05 - 0.12 * j) * clampf(reach * 0.42, 0.6, 1.7) * k, S["main"], arm * 7.0 + j, k, 1.3)
	if _beat(st, "sparks", 0.03):
		var a := rot + float(craft.some(4)) * craft.between(0.0, TAU)
		craft.streak(c + _way(a) * reach * craft.between(0.6, 0.95), (_way(a + PI * 0.5) * 3.0 + _way(a) * 1.5 + Vector3(0, craft.between(0.4, 2.0), 0)) * craft.between(0.6, 1.3), c.y - 0.35, craft.between(0.04, 0.09), 0.08, craft.between(0.4, 0.8), FIRE_THROWN, 0.8, -8.0, 1.4)
	if _beat(st, "smoke", 0.12):
		var a := craft.between(0.0, TAU)
		fx.matter.blast(c + _way(a) * reach * 0.7, 1.4, 0.55, S["main"], Fx.SOOT, 0.9, _way(a + PI * 0.5) * 1.4 + Vector3(0, 0.7, 0), 0.7)
	if _beat(st, "mark", 99.0) and _dry(c):
		fx.mark(t["x"], t["y"], minf(reach * 1.9, 5.5), 2.0, 0.34, 0.4, 1.6, S["main"])
	_lamp(st, c + Vector3(0, 0.6, 0), Color(1.0, 0.52, 0.20), 3.2 * k, reach + 2.0)

## Blitzkaefig: bars of lightning shoot up round her, now here, now there; below they are joined over the ground.
func bolt_cage(_S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var r := float(t.get("rr", 40.0)) / U.UNITS_PER_M
	var k := _whole(t, 0.1, 0.2)
	if r < 0.2 or k < 0.1 or not _beat(st, "bars", 0.05):
		return
	var many := craft.some(clampi(int(r * 2.2), 3, 6))
	for i in many:
		var a := craft.between(0.0, TAU)
		var foot := _out(t["x"], t["y"], a, r)
		craft.stroke(foot, foot + _way(a + PI) * craft.between(0.1, 0.4) + Vector3(0, craft.between(1.1, 1.9), 0), 0.24, BOLT_TONE, 0.12, 0.0, 0, 1, 0.9)
		var b := a + craft.between(0.5, 0.9)
		craft.stroke(foot + Vector3(0, 0.08, 0), _out(t["x"], t["y"], b, r) + Vector3(0, 0.08, 0), 0.18, BOLT_TONE, 0.11, 0.0, 0, 1, 0.7)
		if i == 0:
			craft.streak(foot + Vector3(0, 0.3, 0), _way(a, 0.8) * craft.between(1.5, 4.0), foot.y, 0.045, 0.05, 0.4, Color(0.55, 0.72, 1.0), 1.0, -13.0, 1.2)
	_lamp(st, _floor(t["x"], t["y"]) + Vector3(0, 1.0, 0), BOLT_TONE, 3.0 * craft.between(0.6, 1.2), r + 1.5)

## Karussell and Windkaefig: a ring of racing air, dust and leaves are torn round with it.
func carousel(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var r := float(t.get("rr", 40.0)) / U.UNITS_PER_M
	var k := _whole(t)
	var own := float(t.get("id", 0))
	if r < 0.15 or k < 0.03:
		return
	var foot := _floor(t["x"], t["y"])
	for i in 3:                    # gusts that chase each other, dark ground between them; a broad veil of dust under each
		var rr := r * (1.03 - 0.05 * i)
		var from := fx.time * (3.0 + 0.35 * i) + i * TAU / 3.0 + own * 1.7
		craft.swirl(foot + Vector3(0, 0.10 + 0.22 * i, 0), rr, _band(rr, 0.42 + 0.12 * i), 0.0, 1.3, GALE, 0.55 * k, own + i, 0.2, 0.13 + 0.03 * i, from)
		craft.swirl(foot + Vector3(0, 0.07 + 0.04 * i, 0), rr * 1.02, _band(rr, 1.25), 0.0, 1.9, _veil(), 0.62 * k, own + 7.0 + i, 0.55, 0.21, from - 0.5)
	if _beat(st, "dust", 0.05 if r < 2.0 else 0.03):
		var a := craft.between(0.0, TAU)
		var p := _out(t["x"], t["y"], a, r * craft.between(0.8, 1.0))
		fx.matter.puff(p + Vector3(0, 0.15, 0), craft.between(1.0, 1.7), 0.8, Color(_veil(), 0.42), _way(a + PI * 0.5) * craft.between(1.5, 3.0) + Vector3(0, 0.4, 0))
	if _beat(st, "grit", 0.07):
		_swept(S, t["x"], t["y"], craft.between(0.0, TAU), r * craft.between(0.8, 1.0))
	if _beat(st, "leaves", 0.035):
		var a := craft.between(0.0, TAU)
		craft.streak(_out(t["x"], t["y"], a, r * craft.between(0.75, 1.0)) + Vector3(0, craft.between(0.1, 0.9), 0), _way(a + PI * 0.5) * craft.between(3.0, 6.0) + _way(a) * 0.6, foot.y, 0.035, 0.12, craft.between(0.25, 0.45), GALE, 0.5, 0.0, 1.0, 0.0, 0.6)

## Lawine: up to sixty of its rocks are in the world at once, so a rock at rest costs nothing, one outside the picture
## is not drawn, and one broad roll of dust serves four of them.
func row_rock(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var place := Vector4(t["x"], t["y"], t["h"], t["k"])
	if st.get("lies") == place:
		return
	st["lies"] = place
	var r := maxf(12.0, float(t["r"]) * 1.25) / U.UNITS_PER_M
	var p := _up(t["x"], t["y"], t["h"]) + Vector3(0, r * 0.95 * place.w, 0)
	var stone := _boulder(st)
	stone.visible = _in_picture(p)
	if not stone.visible:
		return
	stone.transform = Transform3D((Basis(Vector3.BACK, -float(t["spin"]) - place.z * 0.08) * Basis(Vector3.UP, float(t["id"]))).scaled(Vector3.ONE * maxf(0.02, r * 2.1 * place.w)), p)
	if int(t["id"]) % 4 != 0 or place.w < 0.95:
		return
	if _beat(st, "soot", 0.16):
		fx.matter.puff(p - Vector3(0, r * 0.5, 0), craft.between(1.6, 2.2), 0.8, _dust(0.46), Vector3(0, 0.4, 0))
	if _beat(st, "broken", 0.28):
		_rubble(S, p - Vector3(0, r, 0), 0.2, 2, 1.0, 0.6)
		var foot := _floor(t["x"], t["y"])
		if _dry(foot):
			craft.slab(foot + Vector3(0, 0.015, 0), craft.between(0.0, TAU), craft.between(0.6, 1.0), craft.between(0.25, 0.5), craft.between(0.0, 0.05), craft.between(0.5, 0.8))

## Grit and small stones the wind tears off the ground and carries round.
func _swept(S: Dictionary, x: float, y: float, a: float, r: float, out: float = 0.15) -> void:
	var p := _out(x, y, a, r)
	if fx.abilities.bodies.sh.flying() > 140 or not _in_picture(p) or not _dry(p):
		return
	var stone := _stone(S).lightened(0.22)
	fx.abilities.bodies.sh.bit("rock", [stone.darkened(0.6), stone.darkened(0.25), stone], p + Vector3(0, 0.1, 0), Basis(Vector3.UP, a), Vector3.ONE * craft.between(0.05, 0.13), craft.between(0.5, 0.8),
		{"v": _way(a + PI * 0.5 - out) * craft.between(3.0, 5.0) + Vector3(0, craft.between(1.4, 3.0), 0), "g": -6.5, "axis": Vector3(0.5, 1.0, 0.3).normalized(), "spin": craft.between(8.0, 16.0), "floor": p.y - 0.05})

## Stars that stand or fall: rays, and gold dust behind those that move.
func stars(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var P: Array = t.get("show", [])
	if not _beat(st, "rays", 0.06):
		return
	var was: Dictionary = st.get("was", {})
	for i in mini(P.size(), 16):
		var q: Vector3 = P[i]
		var p := _up(q.x, q.y, q.z)
		var a := i * 1.3 + fx.time * 1.5
		for j in 4:
			craft.shaft(p, (Vector3(cos(a + j * PI * 0.5), 0, 0) + Vector3.UP * sin(a + j * PI * 0.5)) * (0.34 if j % 2 else 0.5), 0.10, GOLD, 0.13, 0.0, 0.2, 0.0, 0.9)
		if was.has(i):
			var d: Vector3 = p - (was[i] as Vector3)
			if d.length() > 0.05 and d.length() < 3.0:
				craft.wisp(p, p - d * 2.4, 0.20, 0.05, GOLD, 0.24, 0.0, 0.8, 0.9)
				craft.streak(p, -d * 2.0 + _way(craft.between(0.0, TAU), 0.4) * 0.6, p.y - 0.8, 0.045, 0.10, craft.between(0.4, 0.8), GOLD, 1.0, -0.5, 1.4)
		was[i] = p
	st["was"] = was

## Seelensog: what is torn out of them flies to her.
func drawn_souls(_S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var P: Array = t.get("show", [])
	var to := _up(sim.hero.x, sim.hero.y, 20.0)
	var many := mini(P.size(), 12)
	for i in many:
		var q: Vector3 = P[i]
		var p := _up(q.x, q.y, q.z)
		var f := to - p
		if f.length() > 0.1:
			craft.jet(p + f.normalized() * 0.1, -f.normalized() * 0.75, 0.42, SOUL_FIRE, i * 3.0, 0.9, 1.4)
	if many > 0 and _beat(st, "threads", 0.06):
		var q: Vector3 = P[int(craft.between(0.0, many - 0.01))]
		craft.wisp(_up(q.x, q.y, q.z), to, 0.15, 0.3, SOUL, 0.3, 0.0, 0.8, 0.9)

## The swords themselves are bodies; the air they cut shines.
func steel_ring(_S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var k := _whole(t, 0.1, 0.2)
	var r := float(t.get("rr", t.get("len", 40.0))) / U.UNITS_PER_M
	var h: float = t.get("sh", 14.0)
	var c := _up(t["x"], t["y"], h)
	var a := deg_to_rad(float(t.get("rot", 0.0))) if t.has("rot") else deg_to_rad(fx.time * 300.0)
	for i in 3:
		craft.swirl(c, r * (1.14 - 0.13 * i), _band(r, 0.40 + 0.10 * i), 0.0, 2.0, STEEL, (0.42 - 0.07 * i) * k, float(t.get("id", 0)) + i, 0.1, 0.15 - 0.02 * i, a + i * TAU / 3.0)
	if _beat(st, "sparks", 0.07):
		var b := craft.between(0.0, TAU)
		craft.streak(c + _way(b) * r, _way(b + PI * 0.5, 0.2) * craft.between(2.0, 5.0), c.y - 0.35, 0.035, 0.05, 0.35, STEEL_SPARK, 1.0, -12.0, 1.4)

# ---------------------------------------------------------------- rains

## Feuerstern: a rock that falls burning, its flames stand up behind it.
func comet(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var own := float(t.get("id", 0))
	var p := _up(t["x"], t["y"], t.get("h", 18.0))
	var f := _heading(st, p, 270.0)
	if f.y > -0.2:
		f = Vector3(0.15, -1.0, 0.05).normalized()
	_boulder(st).transform = Transform3D(Basis(Vector3(1, 0.4, 0.2).normalized(), fx.time * 5.0) * Basis.from_scale(Vector3.ONE * 0.95), p)
	var side := Vector3(1, 0, 0)
	for i in 5:
		var w := float(i) - 2.0
		craft.jet(p + f * (0.5 - 0.08 * absf(w)) + side * w * 0.17, (-f + side * w * 0.10) * (3.4 - 0.5 * absf(w)), 1.3 - 0.14 * absf(w), S["main"], own * 5.0 + i, 1.0, 1.6)
	if _beat(st, "smoke", 0.04):
		fx.matter.blast(p - f * 1.2, 1.7, 0.8, S["main"], Fx.SOOT, 1.0, -f * 1.2, 0.8)
	if _beat(st, "ember", 0.02):
		craft.streak(p, -f * craft.between(1.0, 4.0) + _way(craft.between(0.0, TAU)) * 1.6, -9.0, craft.between(0.05, 0.12), 0.09, craft.between(0.5, 0.9), FIRE_THROWN, 0.8, -5.0, 1.4)
	_lamp(st, p, Color(1.0, 0.52, 0.20), 5.0, 7.0)

func comet_blow(S: Dictionary, x: float, y: float, r: float) -> void:
	var foot := _floor(x, y)
	_fire_blow(S, foot, r, 1.0)
	_rubble(S, foot, r * 0.5, 12, 1.0, 1.4)
	fx.matter.ring(foot + Vector3(0, 0.05, 0), minf(r * 2.6, 8.0), 0.8, _dust(0.5))
	for i in 8:
		var a := i * TAU / 8.0 + craft.between(-0.25, 0.25)
		craft.stream(foot + Vector3(0, 0.25, 0), _way(a, 0.10) * r * craft.between(0.85, 1.15), 0.95, S["main"], 0.38, 0.95, 1.3)
		if _dry(foot):
			craft.slab(_out(x, y, a, r * craft.between(0.4, 0.6)) + Vector3(0, 0.015, 0), a, craft.between(0.6, 1.0), craft.between(0.4, 0.7), 0.12, craft.between(0.7, 1.1))

## Hagelschlag: long splinters of ice come down, a cold streak behind each.
func hail(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var P: Array = t.get("show", [])
	var body: Color = S["body"]
	for i in mini(P.size(), 40):
		var q: Vector3 = P[i]
		var p := _up(q.x, q.y, q.z)
		var long := 1.05 + 0.55 * _chance(i * 3.7)
		craft.hold(p + Vector3(0.13, 1.0, 0.03) * long, Vector3(-0.13, -1.0, -0.03) * long, 0.26 * long, body.lerp(ICE_PALE, 0.5), i * 3.0 + float(t.get("id", 0)))
		if q.z > 12.0 and _beat(st, "s%d" % i, 0.05):
			craft.streak(p + Vector3(0.1, 0.8, 0), Vector3(0.4, 3.0, 0), -9.0, 0.05, 0.12, 0.22, Color(0.6, 0.88, 1.0), 0.7, 0.0, 0.0)

## What falls strikes: true when the picture is complete.
func drop(S: Dictionary, x: float, y: float, form: String, el: int) -> bool:
	if form == "regen" and el == -1:          # the sword that stays in the ground is a body
		var p := _floor(x, y)
		for i in craft.some(5):
			craft.streak(p + Vector3(0, 0.2, 0), _way(craft.between(0.0, TAU), craft.between(0.2, 1.1)) * craft.between(2.0, 5.0), p.y, 0.045, 0.05, craft.between(0.25, 0.5), STEEL_SPARK, 1.0, -13.0, 1.4)
		fx.matter.puff(p + Vector3(0, 0.15, 0), 0.9, 0.5, _dust(0.36), Vector3(0, 0.5, 0))
		return false
	if form == "regen" and el == 1:           # it bursts on the ground: a few splinters stay standing, no fog
		var foot := _floor(x, y)
		var a0 := craft.between(0.0, TAU)
		for i in craft.some(3):
			var a := a0 + craft.between(-1.3, 1.3)
			var long := craft.between(0.25, 0.95)
			craft.shard(foot + _way(a) * 0.12 - Vector3(0, 0.05, 0), _way(a, craft.between(0.6, 1.2)) * long, long * 0.28, (S["body"] as Color).lerp(S["light"], craft.between(0.0, 0.5)), craft.between(0.4, 0.8), 0.0, 1.0, 0.3)
		for i in craft.some(5):
			craft.streak(foot + Vector3(0, 0.2, 0), _way(craft.between(0.0, TAU), craft.between(0.4, 1.1)) * craft.between(1.5, 4.0), foot.y, craft.between(0.04, 0.08), 0.06, craft.between(0.3, 0.6), Color(0.6, 0.88, 1.0), 1.0, -12.0, 1.6)
	elif form == "regen":
		blow(S, x, y, 0.5, 0.55)
	else:
		hit(S, _up(x, y, 14.0), Vector3(0, 0.4, 0))
	return true

## Sturmwolke: a heavy dark cloud with rain below it; it flickers from within before it strikes.
func storm_cloud(_S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var p := _up(t["x"], t["y"], t.get("h", 60.0))
	for i in 9:                     # a dark, flat belly and a head that towers over it
		var a := i * 2.39996
		var out := Vector3(cos(a) * 1.25, 0, sin(a) * 0.55) * sqrt((i + 0.4) / 9.0)
		var head := i % 3 == 0
		fx.matter.cloud(p + out + Vector3(sin(fx.time * 0.9 + i) * 0.08, 0.42 if head else 0.0, 0), 2.0 if head else 1.7, Color(0.17, 0.19, 0.29, 0.92) if head else Color(0.05, 0.055, 0.10, 0.94), float(i))
	if _beat(st, "flick", 0.22):
		var a := p + Vector3(craft.between(-1.1, 1.1), craft.between(-0.25, 0.1), 0.35)
		craft.stroke(a, a + Vector3(craft.between(-1.2, 1.2), craft.between(-0.3, 0.2), 0.1), 0.24, BOLT_TONE, 0.10, 0.0, 0, 2, 0.8)
		fx.flash(p + Vector3(0, -0.2, 0.3), BOLT_TONE, 6.0, 4.0, 0.12)
	if _beat(st, "rain", 0.03):
		var q := p + Vector3(craft.between(-1.5, 1.5), -0.4, craft.between(-0.5, 0.7))
		craft.streak(q, Vector3(-0.8, -11.0, 0), _floor(t["x"], t["y"]).y, 0.028, 0.05, 0.4, Color(0.55, 0.68, 0.95), 0.25, 0.0, 0.0, 0.0, 0.55)

## Schraegregen: sickles of air that come down at a slant.
func slanting(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var P: Array = t.get("show", [])
	var dir := deg_to_rad(t.get("dir", 0.0))
	var f := _way(dir)
	var own := float(t.get("id", 0))
	for i in mini(P.size(), 14):
		var q: Vector3 = P[i]
		var p := _up(q.x, q.y, q.z)
		var dive := clampf(q.z / 60.0, 0.0, 1.0)
		craft.swirl(p - f * 0.55, 0.95, 0.40, 0.0, 1.2, GALE, 0.95, own + i, 0.35, 0.28, dir - 0.28 * PI, Basis(f.cross(Vector3.UP).normalized(), -0.8 * dive))
		if _beat(st, "s%d" % i, 0.08) and _in_picture(p):         # torn air behind it, slanting like rain
			var up := Vector3(0, 0.9 * dive, 0)
			fx.matter.puff(p + (-f + up) * 0.5, craft.between(0.7, 1.0), 0.32, Color(_veil(), 0.34), f * 1.2 - up)
			craft.streak(p, -f * craft.between(0.5, 2.0) + Vector3(0, 2.0 * dive, 0), -9.0, 0.035, 0.12, 0.3, GALE, 0.5, 0.0, 1.0, 0.0, 0.6)
			if q.z < 14.0:
				fx.matter.puff(p - Vector3(0, 0.15, 0), 1.0, 0.6, _dust(0.40), f * 1.4 + Vector3(0, 0.4, 0))
				var g := _px(p)
				_swept(S, g.x, g.y, dir - PI * 0.5, 0.0)

## A star of the Sternenfall strikes: a shaft of light falls, rays run over the ground.
func falling_star(S: Dictionary, x: float, y: float, r: float) -> void:
	var foot := _floor(x, y)
	if not _in_picture(foot):
		return
	var sky := Vector3(1.6, 9.0, -0.6)
	craft.shaft(foot, sky, 0.6, GOLD, 0.24, 0.0, 0.55, 0.35, 0.75, 0.05)
	craft.shaft(foot, sky, 0.2, HOLY, 0.10, 0.0, 0.6, 0.6, 1.0, 0.05)
	for i in 2:
		craft.wisp(foot + sky * craft.between(0.45, 0.7), foot + sky * craft.between(0.02, 0.1), 0.60, 0.12, GOLD, craft.between(0.25, 0.40), 0.04 + 0.05 * i, 0.32, 0.4)
	for i in craft.some(7):
		craft.streak(foot + sky * craft.between(0.05, 0.55) + _way(craft.between(0.0, TAU)) * 0.2, _way(craft.between(0.0, TAU), 0.3) * craft.between(0.2, 0.7), foot.y, 0.045, 0.10, craft.between(0.5, 1.0), GOLD, 1.0, -0.7, 1.0, craft.between(0.0, 0.1))
	blow(S, x, y, r)

## Neumond: a black disc that hangs over the field; light bends into it, shadow drips from it.
func black_moon(_S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var own := float(t.get("id", 0))
	var p := _up(t["x"], t["y"], t.get("h", 60.0))
	var s := float(t.get("size", 1.0))
	for i in 2:
		fx.matter.cloud(p, (2.3 - 0.4 * i) * s, Color(0.004, 0.0, 0.012, 1.0), own + i)
	var tilt := Basis(Vector3(1, 0, 0.35).normalized(), 0.62)
	var turn := fx.time * 1.7 + own            # torn veils spiral into it, one behind the other, no closed ring
	craft.swirl(p, 1.65 * s, 0.34, 0.0, 1.2, SOUL, 0.42, own, 0.35, 0.36, turn, tilt)
	craft.swirl(p, 1.40 * s, 0.40, 0.0, 1.6, SOUL, 0.48, own + 2.0, 0.35, 0.30, turn * 1.15 + 2.6, tilt)
	craft.swirl(p, 1.12 * s, 0.66, 0.0, 2.4, Color(0.80, 0.58, 1.0), 0.62, own + 4.0, 0.1, 0.24, turn * 1.4 + 4.6, tilt)
	if _beat(st, "pull", 0.05):
		var a := craft.between(0.0, TAU)
		var from := _out(t["x"], t["y"], a, craft.between(1.2, 2.6)) + Vector3(0, 0.1, 0)
		craft.wisp(from, p, 0.17, 0.4, SOUL, craft.between(0.4, 0.7), 0.0, 0.8, 0.8)
	if _beat(st, "smoke", 0.12):
		fx.matter.puff(p + _way(craft.between(0.0, TAU)) * 0.6, 1.2, 0.8, GLOOM, Vector3(0, -0.7, 0))
	_lamp(st, p - Vector3(0, 0.8, 0), SOUL, 3.2, 5.0)

# ---------------------------------------------------------------- fields

## Winterkreis: ice grows over the ground from its middle, splinters stand on it, cold mist lies over it.
func winter_ring(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var r := float(t["r"]) / U.UNITS_PER_M
	var k: float = clampf(t.get("k", 1.0), 0.0, 1.0)
	var own := float(t.get("id", 0)) * 23.0
	var body: Color = S["body"]
	if k < 0.03:
		return
	var n := clampi(int(r * r * 5.0), 12, 64)
	var edge := clampi(int(r * 9.0), 10, 40)      # it ends in a crest of taller ones, not in a line
	craft.keep(st, _floor(t["x"], t["y"]), k, func() -> void: _ring_of_ice(t, r, own, body, n, edge))
	if _dry(_floor(t["x"], t["y"])) and _beat(st, "rime", 1.4):
		fx.mark(t["x"], t["y"], r * 2.05, 0.75, 0.0, 1.0, 1.0, (S["light"] as Color).darkened(0.25), "rime", 1.8)
	if _beat(st, "mist", 0.16):
		var a := craft.between(0.0, TAU)
		fx.matter.puff(_out(t["x"], t["y"], a, r * sqrt(craft.between(0.0, 0.9))) + Vector3(0, 0.15, 0), craft.between(1.0, 1.6), 1.2, FROST_MIST, _way(a + 1.2) * 0.4)

func _ring_of_ice(t: Dictionary, r: float, own: float, body: Color, n: int, edge: int) -> void:
	for i in n + edge:
		var u := sqrt((i + 0.5) / n) if i < n else 1.0 - 0.07 * _chance(own + i * 2.3)
		var a := i * 2.39996 + own
		var h := _chance(own + i * 1.7)
		var age := float(t.get("age", 0.0)) - u * 0.35 - h * 0.1      # from its middle outwards
		var long := (0.34 + 0.75 * h * h) * (1.7 if i % 6 == 0 else 1.0) * (0.9 if i < n else 1.3)
		craft.hold(_out(t["x"], t["y"], a, r * u * 0.96) - Vector3(0, 0.05, 0), _way(a, lerpf(1.45, 0.95, u) + (h - 0.5) * 0.5) * long, long * 0.30, body.lerp(ICE_PALE, 0.35 * _chance(own + i)), own + i, age, 10.0, 0.95)

## Spannungsfeld: the ground stands under current: bolts crawl from place to place and leap up at the rim.
func charged_field(_S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var r := float(t["r"]) / U.UNITS_PER_M
	var k: float = clampf(t.get("k", 1.0), 0.0, 1.0)
	if k < 0.05:
		return
	if _beat(st, "crawl", 0.05 if r < 2.0 else 0.03):
		var a := craft.between(0.0, TAU)
		var p := _out(t["x"], t["y"], a, r * sqrt(craft.between(0.0, 0.8)))
		craft.earth_bolt(p + Vector3(0, 0.06, 0), craft.between(0.0, TAU), craft.between(0.6, 1.4) * clampf(r * 0.6, 0.5, 1.6), BOLT_TONE, 0.0, 0.16)
	if _beat(st, "rim", 0.08):
		var a := craft.between(0.0, TAU)
		var foot := _out(t["x"], t["y"], a, r * 0.97)
		craft.stroke(foot + Vector3(0, 0.07, 0), _out(t["x"], t["y"], a + craft.between(0.4, 0.9), r * 0.97) + Vector3(0, 0.07, 0), 0.17, BOLT_TONE, 0.13, 0.0, 0, 1, 0.7)
		if craft.between(0.0, 1.0) < 0.5:
			craft.stroke(foot, foot + Vector3(craft.between(-0.3, 0.3), craft.between(0.6, 1.3), 0), 0.17, BOLT_TONE, 0.11, 0.0, 0, 1, 0.8)
	if _beat(st, "sparks", 0.08):
		var p := _out(t["x"], t["y"], craft.between(0.0, TAU), r * sqrt(craft.between(0.0, 0.95)))
		craft.streak(p + Vector3(0, 0.05, 0), Vector3(craft.between(-0.6, 0.6), craft.between(1.2, 3.2), craft.between(-0.6, 0.6)), p.y, 0.04, 0.06, craft.between(0.3, 0.6), Color(0.55, 0.72, 1.0), 1.0, -5.0, 1.2)
	if _dry(_floor(t["x"], t["y"])) and _beat(st, "burnt", 1.2):
		fx.mark(t["x"], t["y"], r * 1.9, 0.9, 0.32, 0.9, 1.0, BOLT_TONE, "cracks", 0.8)
	_lamp(st, _floor(t["x"], t["y"]) + Vector3(0, 0.8, 0), BOLT_TONE, 1.6 * k * (0.6 + 0.5 * sin(fx.time * 37.0)), r + 1.4)

## Treibsand: the ground turns and runs to its middle, stones go under in it.
func quicksand(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var r := float(t["r"]) / U.UNITS_PER_M
	var k: float = clampf(t.get("k", 1.0), 0.0, 1.0)
	var own := float(t.get("id", 0))
	var foot := _floor(t["x"], t["y"])
	if k < 0.03:
		return
	var sand := _dust(1.0).lerp(Color(0.46, 0.34, 0.20), 0.45)
	craft.swirl(foot + Vector3(0, 0.05, 0), r, 0.05, 0.0, 3.4, sand.darkened(0.25), 0.40 * k, own, 0.9)      # sand winds in to its middle in arms
	craft.swirl(foot + Vector3(0, 0.07, 0), r * 0.80, 0.05, 0.0, 4.6, sand.lightened(0.12), 0.42 * k, own + 3.0, 0.6, 1.0, -fx.time * 0.5)
	fx.matter.cloud(foot + Vector3(0, 0.08, 0), r * 0.42 * k, Color(sand.r * 0.16, sand.g * 0.15, sand.b * 0.14, 0.7), own)
	if _dry(foot) and _beat(st, "deep", 1.0):
		fx.mark(t["x"], t["y"], r * 1.1, 0.0, 0.62, 0.8, 0.8, S["body"])
	var stone := _stone(S)
	if _beat(st, "stones", 0.10):
		var a := craft.between(0.0, TAU)
		fx.abilities.bodies.sh.bit("rock", [stone.darkened(0.7), stone.darkened(0.35), stone], _out(t["x"], t["y"], a, r * craft.between(0.5, 0.95)) + Vector3(0, 0.05, 0), Basis(Vector3.UP, a), Vector3.ONE * craft.between(0.10, 0.24), 0.9,
			{"v": (_way(a + PI) * 0.9 + _way(a + PI * 0.5) * 1.3) * r * 0.55, "axis": Vector3(0.4, 1.0, 0.2).normalized(), "spin": 5.0, "out": 0.4})
	if _beat(st, "dust", 0.12):
		var a := craft.between(0.0, TAU)
		fx.matter.puff(_out(t["x"], t["y"], a, r * craft.between(0.4, 0.9)) + Vector3(0, 0.12, 0), craft.between(0.9, 1.4), 0.7, _dust(0.36 * k), _way(a + PI * 0.5) * 1.2 + _way(a + PI) * 0.6)

## Sonnenurteil: rays gather over the place and turn in a circle until the pillar falls.
func sun_circle(_S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var r := float(t["r"]) / U.UNITS_PER_M
	var k: float = clampf(t.get("k", 1.0), 0.0, 1.0)
	var foot := _floor(t["x"], t["y"]) + Vector3(0, 0.08, 0)
	if k < 0.03:
		return
	for i in 3:                    # what gathers: three streaks of light that run round, closer and closer together
		craft.swirl(foot, r * (1.0 - 0.10 * i), _band(r, 0.38), 0.0, 1.2, GOLD, 0.5 * k, float(t.get("id", 0)) + i, 0.1, 0.10 + 0.12 * k, fx.time * 2.2 + i * TAU / 3.0)
	if _beat(st, "rays", 0.07):
		for i in 2:
			var a := fx.time * 1.4 + i * PI + craft.between(-0.3, 0.3)
			craft.shaft(foot + _way(a) * r * 0.92, Vector3(0, craft.between(1.8, 3.0), 0) + _way(a + PI) * 0.4, 0.34, GOLD, 0.45, 0.0, 0.9, 0.0, 0.4 * k)
		var b := craft.between(0.0, TAU)
		craft.streak(foot + _way(b) * r * craft.between(0.6, 1.0), Vector3(0, craft.between(0.8, 2.0), 0) + _way(b + PI) * r * 0.5, foot.y, 0.045, 0.12, craft.between(0.5, 0.9), GOLD, 1.0, 1.0, 1.0)
	_lamp(st, foot + Vector3(0, 1.2, 0), GOLD, 2.2 * k, r + 2.0)

## A pillar of light comes down; the great one is a wall of rays with a white heart.
func pillar(S: Dictionary, x: float, y: float, r: float, big: bool) -> void:
	var foot := _floor(x, y)
	if not _in_picture(foot):
		return
	blow(S, x, y, r, 1.0 if big else 0.8)
	if not big:
		craft.shaft(foot, Vector3(0, 4.2, 0), clampf(r * 0.8, 0.4, 1.2), GOLD, 0.45, 0.0, 1.1, 0.35, 0.9, 0.05)
		return
	craft.shaft(foot - Vector3(0, 0.25, 0), Vector3(0, 9.0, 0), r * 1.05, GOLD, 0.60, 0.0, 1.1, 0.7, 0.55, 0.07)
	craft.shaft(foot - Vector3(0, 0.1, 0), Vector3(0, 9.0, 0), r * 0.38, HOLY, 0.26, 0.0, 1.1, 0.8, 0.75, 0.07)
	for i in 8:
		var a := i * TAU / 8.0
		craft.shaft(foot + _way(a) * r * 0.8, Vector3(0, craft.between(2.6, 4.6), 0) + _way(a) * 0.25, r * 0.26, GOLD, craft.between(0.45, 0.75), 0.05 + 0.01 * i, 0.8, 0.0, 0.6, 0.06)
	for i in craft.some(16):
		craft.streak(foot + _way(craft.between(0.0, TAU)) * r * craft.between(0.0, 0.9), Vector3(0, craft.between(1.0, 5.0), 0), foot.y, craft.between(0.04, 0.07), 0.12, craft.between(0.7, 1.5), GOLD, 1.0, 0.6, 1.2)
	fx.flash(foot + Vector3(0, 1.6, 0), HOLY, 16.0, r * 2.2 + 3.0, 0.45)
	if _dry(foot):
		fx.mark(x, y, r * 2.0, 1.4, 0.30, 0.5, 1.8, GOLD)

## Abgrund: a hole without ground. Its rim runs inwards, threads of shadow reach out of it.
func abyss(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var r := float(t["r"]) / U.UNITS_PER_M
	var k: float = clampf(t.get("k", 1.0), 0.0, 1.0)
	var own := float(t.get("id", 0))
	var foot := _floor(t["x"], t["y"])
	if k < 0.03:
		return
	for i in 5:                    # no light in it: the hole itself, ragged at its edge
		var a := i * TAU / 5.0 + own
		fx.matter.cloud(foot + _way(a) * r * (0.32 if i else 0.0) + Vector3(0, 0.05, 0), r * (1.15 if i == 0 else 0.85) * k, Color(0.018, 0.006, 0.055, 0.66), own + i)
	for i in 3:                    # what sinks in it glimmers down there, darker and slower towards the middle
		craft.swirl(foot + Vector3(0, 0.055, 0), r * (0.80 - 0.20 * i), 0.10, 0.0, 2.6, Color(0.30, 0.15, 0.58).darkened(0.18 * i), (0.55 - 0.08 * i) * k, own + 11.0 + i, 0.0, 0.30, -fx.time * (0.8 + 0.3 * i) + i * 2.4)
	if _beat(st, "rim", 0.09):     # pieces of its rim break off and fall in
		var b := craft.between(0.0, TAU)
		var edge := _out(t["x"], t["y"], b, r * craft.between(0.86, 1.0))
		if _dry(edge):
			var stone := _stone(S)
			fx.abilities.bodies.sh.bit("rock", [stone.darkened(0.75), stone.darkened(0.4), stone], edge + Vector3(0, 0.12, 0), Basis(Vector3.UP, b), Vector3.ONE * craft.between(0.10, 0.24), 0.75,
				{"v": _way(b + PI) * r * 0.75 + _way(b + PI * 0.5) * 0.7 + Vector3(0, 0.9, 0), "g": -2.6, "axis": Vector3(0.4, 1.0, 0.2).normalized(), "spin": 6.0, "out": 0.35})
	for i in 3:                    # torn veils run round its edge and sink in, no closed ring
		craft.swirl(foot + Vector3(0, 0.06 + 0.02 * i, 0), r * (1.02 - 0.10 * i), 0.42, 0.0, 0.8, Color(0.13, 0.04, 0.26).lerp(SOUL, 0.22 * i), (0.8 - 0.15 * i) * k, own + i, 0.8 - 0.2 * i, 0.22, fx.time * (0.9 + 0.25 * i) + i * 2.2 + own)
	craft.swirl(foot + Vector3(0, 0.12, 0), r * 0.62, _band(r, 0.7), 0.0, 1.4, SOUL, 0.35 * k, own + 6.0, 0.4, 0.30, fx.time * 2.0 + 2.0)
	if _beat(st, "reach", 0.07):
		var a := craft.between(0.0, TAU)
		craft.wisp(foot + _way(a) * r * 0.25, _out(t["x"], t["y"], a + 0.5, r * craft.between(0.7, 1.05)) + Vector3(0, craft.between(0.3, 0.9), 0), 0.24, 0.35, SOUL, craft.between(0.4, 0.7), 0.0, 1.0, 0.6)
	if _beat(st, "smoke", 0.14):
		var a := craft.between(0.0, TAU)
		fx.matter.puff(_out(t["x"], t["y"], a, r * 0.95) + Vector3(0, 0.15, 0), 1.2, 0.9, GLOOM, _way(a + PI) * 0.9)
	_lamp(st, foot + Vector3(0, 0.7, 0), SOUL, 2.0 * k, r + 1.6)

## Dornenfeld: thorns of iron stand all over it ...
func thorn_field(st: Dictionary, t: Dictionary) -> void:
	var r := float(t["r"]) / U.UNITS_PER_M
	var k: float = clampf(t.get("k", 1.0), 0.0, 1.0)
	var own := float(t.get("id", 0)) * 19.0
	craft.keep(st, _floor(t["x"], t["y"]), k, func() -> void: _tufts(t, r, own))

func _tufts(t: Dictionary, r: float, own: float) -> void:
	var n := clampi(int(r * r * 2.2), 5, 30)       # tufts of three, a tall one between two short ones
	for j in n * 3:
		var i := int(j / 3.0)
		var h := _chance(own + j * 1.3)
		var a := i * 2.39996 + own
		var tall := j % 3 == 0
		var long := ((0.85 + 0.55 * h) if tall else (0.40 + 0.30 * h))
		var b := a if tall else a + (1.7 if j % 3 == 1 else -1.7)
		craft.hold(_out(t["x"], t["y"], a, r * sqrt((i + 0.5) / n) * 0.95) + _way(b) * (0.0 if tall else 0.16) - Vector3(0, 0.05, 0), _way(b, 1.9 if tall else 0.9) * long, long * 0.25, IRON.lightened(0.10 + 0.25 * h), own + j, float(t.get("age", 0.0)) - h * 0.25, 10.0, 0.45)

## ... and strike all at once.
func thorns(x: float, y: float, r: float) -> void:
	var n := craft.some(clampi(int(r * r * 5.0), 9, 26))
	for i in n:
		var a := i * 2.39996 + x
		var long := craft.between(0.6, 1.05)
		craft.shard(_out(x, y, a, r * sqrt((i + 0.5) / n) * 0.95) - Vector3(0, 0.05, 0), _way(a, craft.between(1.1, 1.5)) * long, long * 0.17, IRON.lightened(craft.between(0.0, 0.25)), craft.between(0.3, 0.45), craft.between(0.0, 0.05), 0.5, 0.0)
	var foot := _floor(x, y)
	for i in craft.some(8):
		craft.streak(_out(x, y, craft.between(0.0, TAU), r * sqrt(craft.between(0.0, 0.9))) + Vector3(0, 0.3, 0), _way(craft.between(0.0, TAU), 1.0) * craft.between(1.5, 4.0), foot.y, 0.04, 0.05, craft.between(0.25, 0.5), STEEL_SPARK, 1.0, -13.0, 1.4)
	fx.matter.puff(foot + Vector3(0, 0.15, 0), 1.2, 0.5, _dust(0.32), Vector3(0, 0.6, 0))

# ---------------------------------------------------------------- whirls

## Feuerteufel: a column of fire that turns, narrow at its foot; embers are thrown off its head.
func fire_devil(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var r := float(t.get("rr", 24.0)) / U.UNITS_PER_M
	var k := _whole(t)
	var own := float(t.get("id", 0))
	var foot := _floor(t["x"], t["y"])
	if k < 0.03:
		return
	for i in 9:
		var u := i / 8.0
		var a := fx.time * (12.0 - 4.0 * u) + i * 2.4 + own
		var rr := r * (0.12 + 0.62 * u) * k
		var p := foot + Vector3(cos(a) * rr, 0.08 + u * 2.3, -sin(a) * rr)
		craft.jet(p, (_way(a - PI * 0.5) * 0.8 + Vector3(0, 0.75, 0)) * (0.9 + 0.8 * u) * k, (0.8 + 0.6 * u) * k, S["main"], own * 5.0 + i, 1.0, 1.4)
	craft.swirl(foot + Vector3(0, 0.05, 0), r * 1.15 * k, 0.12, 2.9 * k, 3.6, Color(1.0, 0.42, 0.10), 0.95, own, 0.12)
	for i in 2:
		craft.swirl(foot + Vector3(0, 0.05, 0), r * (1.25 - 0.3 * i) * k, _band(r * 1.25, 0.45), 0.0, 2.6, Color(1.0, 0.40, 0.10), 0.5, own + 2.0 + i, 0.2, 0.32, fx.time * 7.0 + i * PI)
	if _beat(st, "embers", 0.025):
		var a := craft.between(0.0, TAU)
		var h := craft.between(0.4, 2.0)
		craft.streak(foot + _way(a) * r * 0.6 + Vector3(0, h, 0), _way(a + PI * 0.5) * craft.between(1.5, 3.5) + Vector3(0, craft.between(0.5, 2.5), 0), foot.y, craft.between(0.04, 0.08), 0.09, craft.between(0.4, 0.9), FIRE_THROWN, 0.8, -4.0, 1.4)
	if _beat(st, "smoke", 0.10):
		fx.matter.blast(foot + Vector3(0, 2.0, 0), 1.3, 0.8, S["main"], Fx.SOOT, 0.7, Vector3(craft.between(-0.5, 0.5), 1.2, 0), 0.85)
	_lamp(st, foot + Vector3(0, 1.1, 0), Color(1.0, 0.52, 0.20), 3.0 * k, 4.5)

func burning_track(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var P: Array = t.get("show", [])
	if P.size() < 1 or not _beat(st, "burn", 0.09):
		return
	var q: Vector2 = P[int(craft.between(0.0, P.size() - 0.01))]
	var p := _floor(q.x + craft.between(-7.0, 7.0), q.y + craft.between(-5.0, 5.0))
	if _dry(p):
		var high := craft.between(0.5, 0.95)
		fx.matter.blaze_up(p, high * 1.2, high, craft.between(0.5, 0.9), S["main"])

## Splitterrose: rings of splinters that open like petals and turn, until they are thrown off.
func ice_rose(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var reach := maxf(0.35, float(t.get("len", 0.0)) / U.UNITS_PER_M)
	var k := _whole(t)
	var own := float(t.get("id", 0)) * 29.0
	var rot := deg_to_rad(t.get("rot", 0.0))
	var c := _up(t["x"], t["y"], float(t.get("sh", 12.0)) * 0.5)
	var open := clampf(float(t.get("age", 0.0)) / 0.9, 0.0, 1.0)
	var body: Color = S["body"]
	if k < 0.03:
		return
	for ring in 3:
		var n: int = [12, 9, 6][ring]
		for i in n:
			var one := own + ring * 17.0 + i
			var a := i * TAU / n + (rot if ring != 1 else -rot) + ring * 0.3
			var up := lerpf(1.35, [0.12, 0.55, 1.0][ring], open) + (_chance(one) - 0.5) * 0.16
			var long: float = reach * [1.05, 0.8, 0.62][ring] * (0.85 + 0.25 * _chance(one + 0.4)) * k
			craft.hold(c + _way(a) * 0.10, _way(a, up) * long, maxf(0.09, long * 0.2), body.lerp(ICE_PALE, 0.18 * ring + 0.25 * _chance(one + 0.8)), one)
	var list: Array = t.get("shards", [])
	for i in mini(list.size(), 24):
		var q = list[i]
		if q is Dictionary and q.has("x"):
			_flying_splinter(S, st, _up(q["x"], q["y"], t.get("sh", 12.0)), "q%d" % i, own + 90.0 + i)
	if _beat(st, "mist", 0.14):
		var a := craft.between(0.0, TAU)
		fx.matter.puff(c + _way(a) * reach * 0.8 - Vector3(0, 0.15, 0), 1.0, 0.8, FROST_MIST, _way(a + PI * 0.5) * 0.9)
	if _beat(st, "glint", 0.05):
		var a := craft.between(0.0, TAU)
		craft.streak(c + _way(a) * reach * 0.9, _way(a + PI * 0.5) * craft.between(1.0, 2.5) + Vector3(0, 0.6, 0), c.y - 0.4, 0.035, 0.07, 0.45, Color(0.6, 0.88, 1.0), 1.0, -3.0, 1.4)

func _flying_splinter(S: Dictionary, st: Dictionary, p: Vector3, key: String, own: float) -> void:
	var f: Vector3 = st.get(key + "f", Vector3(1, 0, 0))
	if st.has(key):
		var d: Vector3 = p - (st[key] as Vector3)
		if d.length() > 0.012 and d.length() < 1.5:
			f = d.normalized()
	st[key] = p
	st[key + "f"] = f
	craft.hold(p - f * 0.35, f * 0.75, 0.15, (S["body"] as Color).lerp(ICE_PALE, 0.5), own)
	if _beat(st, key + "s", 0.06):
		craft.streak(p, -f * craft.between(0.3, 1.2), p.y - 0.5, 0.035, 0.08, 0.35, Color(0.6, 0.88, 1.0), 1.0, -2.0, 1.4)

func ice_splinters(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var P: Array = t.get("show", [])
	for i in mini(P.size(), 24):
		var q: Vector3 = P[i]
		_flying_splinter(S, st, _up(q.x, q.y, q.z), "d%d" % i, float(t.get("id", 0)) + i)

## Dynamo: two arms of lightning turn about her; at their ends current gathers and strikes into the ground.
func dynamo(_S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var reach := float(t.get("len", 0.0)) / U.UNITS_PER_M * 0.95
	var k := _whole(t)
	var rot := deg_to_rad(t.get("rot", 0.0))
	var c := _up(t["x"], t["y"], t.get("sh", 16.0))
	if reach < 0.1 or k < 0.05:
		return
	for i in 2:
		var a := rot + i * PI
		craft.swirl(c, reach, _band(reach, 0.9), 0.0, 2.6, BOLT_TONE, 0.32 * k, float(t.get("id", 0)) + i, 0.05, 0.16, a - 0.32 * PI)
	if not _beat(st, "arms", 0.04):
		return
	for i in 2:
		var a := rot + i * PI
		var end := c + _way(a) * reach
		craft.stroke(c + _way(a) * 0.3, end, 0.30, BOLT_TONE, 0.08, 0.0, 1, 1, 0.9)
		craft.crawl(end - Vector3(0, 0.4, 0), 0.34, 0.9, BOLT_TONE, 0.0, 1.0)
		if craft.between(0.0, 1.0) < 0.4:
			craft.stroke(end, end + Vector3(craft.between(-0.4, 0.4), -0.45, craft.between(-0.4, 0.4)), 0.22, BOLT_TONE, 0.10, 0.0, 0, 1)
		craft.streak(end, _way(a + PI * 0.5) * craft.between(1.5, 4.0) + Vector3(0, craft.between(0.0, 2.0), 0), c.y - 0.4, 0.045, 0.05, 0.4, Color(0.55, 0.72, 1.0), 1.0, -12.0, 1.2)
	_lamp(st, c + _way(rot) * reach * 0.8, BOLT_TONE, 2.4 * craft.between(0.6, 1.2), 3.0)

## Klingenwirbel: sickles of air race round her.
func blade_whirl(_S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var r := float(t.get("rr", 40.0)) / U.UNITS_PER_M
	var own := float(t.get("id", 0))
	var c := _up(t["x"], t["y"], 12.0)
	var a := deg_to_rad(t.get("rot", 0.0))
	for i in 3:
		craft.swirl(c + Vector3(0, 0.10 * (i - 1), 0), r * (1.12 - 0.04 * i), 0.46, 0.0, 2.4, GALE, 0.95, own + i, 0.3, 0.19, a + i * TAU / 3.0 - 0.35)
	if _beat(st, "dust", 0.11):
		var b := craft.between(0.0, TAU)
		fx.matter.puff(_out(t["x"], t["y"], b, r * 0.95) + Vector3(0, 0.12, 0), 0.8, 0.45, _dust(0.26), _way(b + PI * 0.5) * 2.0)

## Gravitationsbrunnen: a black heart; the air, the dust and the light run round it and in.
func gravity_well(_S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var r := float(t["r"]) / U.UNITS_PER_M
	var k := _whole(t)
	var own := float(t.get("id", 0))
	var c := _up(t["x"], t["y"], 20.0)
	var foot := _floor(t["x"], t["y"])
	if k < 0.03:
		return
	for i in 3:
		fx.matter.cloud(c + Vector3(sin(fx.time * 1.7 + i * 2.1), cos(fx.time * 1.3 + i * 2.1), 0) * 0.14, 1.75 * k, Color(0.0, 0.0, 0.008, 1.0), own + i)
	var tilt := Basis(Vector3(1, 0, 0.3).normalized(), 0.4)
	craft.swirl(c, 1.25 * k, 0.55, 0.0, 2.4, Color(0.80, 0.58, 1.0), 0.8, own, 0.1, 0.6, fx.time * 5.0, tilt)
	craft.swirl(foot + Vector3(0, 0.07, 0), r * 0.55, 0.12, 0.0, 1.1, Color(0.07, 0.03, 0.14), 0.55 * k, own + 3.0, 1.0)
	for i in 3:                    # what it has caught runs in along three arms
		var rr := r * (0.92 - 0.26 * i)
		craft.swirl(foot + Vector3(0, 0.12 + 0.12 * i, 0), rr, _band(rr, 0.55), 0.0, 1.5, SOUL, 0.30 * k, own + 6.0 + i, 0.2, 0.16, fx.time * (2.0 + i) + i * TAU / 3.0)
	if _beat(st, "pull", 0.09):
		var a := craft.between(0.0, TAU)
		craft.wisp(_out(t["x"], t["y"], a, r * craft.between(0.7, 1.0)) + Vector3(0, craft.between(0.1, 0.7), 0), c, 0.18, 0.35, SOUL, craft.between(0.3, 0.55), 0.0, 0.9, 0.8)
	if _beat(st, "dust", 0.10):
		var a := craft.between(0.0, TAU)
		fx.matter.puff(_out(t["x"], t["y"], a, r * 0.85) + Vector3(0, 0.15, 0), 1.0, 0.6, GLOOM, _way(a + PI) * r * 1.0 + _way(a + PI * 0.5) * 1.2)
	_lamp(st, c, SOUL, 2.6 * k, r + 1.5)

# ---------------------------------------------------------------- waves

## A wave leaves its matter where it passes: every third of a metre a new row of it springs up along its arc.
func front(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var el := int(S["el"])
	var span := deg_to_rad(float(t["span"]))
	var dir := deg_to_rad(float(t["dir"]))
	var k: float = clampf(t.get("k", 1.0), 0.0, 1.0)
	if k < 0.05:
		return
	var rows: Array = []
	if not t.get("bare", false) and t.get("wall", true):
		rows.append(float(t["rw"]) / U.UNITS_PER_M)
	if float(t.get("r2", 0.0)) > 0.0:
		rows.append(float(t["r2"]) / U.UNITS_PER_M)
	var c := _floor(t["x"], t["y"])
	for i in rows.size():
		var r: float = rows[i]
		if r < 0.2:
			continue
		var share := clampf(span / PI, 0.02, 1.0)
		var own := float(t.get("id", 0)) + i * 3.0
		match el:                 # what rides at its head
			3:
				for j in 4:            # a wall of torn gusts, one over the other, none as long as the wave
					var part := share * (0.42 + 0.10 * (j % 2))
					var rr := r + 0.25 - 0.22 * j
					craft.swirl(c + Vector3(0, 0.12 + 0.26 * j, 0), rr, _band(rr, 0.75), 0.0, 1.4 if j % 2 == 0 else -1.4, GALE, 0.62 * k, own + j, 0.25, part, dir - span + (share - part) * TAU * (j / 3.0))
				craft.swirl(c + Vector3(0, 0.08, 0), r + 0.05, _band(r, 1.5), 0.0, 2.2, _veil(), 0.60 * k, own + 8.0, 0.8, share * 0.9, dir - span * 0.9)
			-1:
				craft.swirl(c + Vector3(0, 0.30, 0), r + 0.1, _band(r + 0.1, 0.9), 0.0, 1.0 if i == 0 else -1.0, STEEL, 0.85 * k, own, 0.3, share, dir - span)
				craft.swirl(c + Vector3(0, 0.45, 0), r - 0.2, _band(r - 0.2, 0.6), 0.0, 1.6 if i == 0 else -1.6, STEEL, 0.5 * k, own + 1.0, 0.2, share * 0.7, dir - span * 0.7)
			5:
				craft.swirl(c + Vector3(0, 0.10, 0), r + 0.1, _band(r + 0.1, 1.1), 0.0, 0.5, GOLD, 0.4 * k, own, 0.05, share, dir - span)
		var key := "row%d" % i
		var last: float = st.get(key, 0.0)
		if absf(r - last) < (0.75 if el == 1 else (1.25 if el == 5 else 0.30)):
			continue
		st[key] = r
		if el == 1 or el == 5:     # a crest of a few big groups, not a field of the same sign
			var groups := craft.some(clampi(int(r * span * 2.0 / (1.15 if el == 1 else 1.7)), 2, 7))
			for j in groups:
				var a := dir - span + (j + craft.between(0.2, 0.8)) * span * 2.0 / groups
				_crest(S, t["x"], t["y"], a, r + craft.between(-0.2, 0.2), el, k)
			continue
		var many := craft.some(clampi(int(r * span * 2.0 / 0.30), 4, 26))
		for j in many:
			var a := dir - span + (j + craft.between(0.15, 0.85)) * span * 2.0 / many
			_spring(S, t["x"], t["y"], a, r + craft.between(-0.12, 0.12), el, j, k)

## A group of a wave's row: blocks of ice that lean on each other, or a sheaf of rays; one is tall, the rest are small.
func _crest(S: Dictionary, x: float, y: float, a: float, r: float, el: int, k: float) -> void:
	var p := _out(x, y, a, r)
	if not _in_picture(p) or not _free(p):
		return
	if el == 1:
		var high := craft.between(1.0, 1.9)
		var body: Color = S["body"]
		var stay := craft.between(0.7, 1.1)
		for i in 4:              # they stand close and all lean the way the wave runs
			var side := Vector3(-_way(a).z, 0, _way(a).x) * (0.0 if i == 0 else (0.24 if i % 2 else -0.24) * (1.0 + 0.6 * (i / 3)))
			var long: float = high * (1.0 if i == 0 else craft.between(0.40, 0.72))
			var way := (_way(a + craft.between(-0.25, 0.25), craft.between(1.05, 1.3)) + side * 0.8).normalized()
			craft.shard(p + side - Vector3(0, 0.08, 0), way * long, clampf(long * 0.34, 0.26, 0.55), body.lerp(S["light"], craft.between(0.0, 0.35)), stay + craft.between(0.0, 0.2), craft.between(0.0, 0.05), 1.0, 0.35)
		fx.matter.puff(p + Vector3(0, 0.25, 0), 1.3, 0.8, FROST_MIST, _way(a) * 1.2)
		for i in 2:
			craft.streak(p + Vector3(0, 0.5, 0), _way(a + craft.between(-0.8, 0.8), 0.7) * craft.between(1.5, 4.0), p.y, 0.05, 0.07, 0.5, Color(0.6, 0.88, 1.0), 1.0, -9.0, 1.6)
		return
	var tall := craft.between(0.0, 1.0)            # one great ray among low ones, each leans its own way and goes in its own time
	tall *= tall
	craft.shaft(p, Vector3(craft.between(-0.55, 0.55), lerpf(1.1, 5.6, tall), 0), lerpf(0.30, 1.15, tall) * craft.between(0.8, 1.2), GOLD, craft.between(0.28, 0.42) + 0.25 * tall, craft.between(0.0, 0.10), 1.1, 0.0, craft.between(0.30, 0.55) * k)
	for i in 5:
		craft.streak(p + Vector3(craft.between(-0.4, 0.4), 0.15, 0), Vector3(0, craft.between(0.6, 2.0), 0) + _way(a) * 0.8, p.y, 0.05, 0.12, craft.between(0.5, 1.0), GOLD, 1.0, 0.4, 1.2)

## One piece of a wave's row.
func _spring(S: Dictionary, x: float, y: float, a: float, r: float, el: int, j: int, k: float) -> void:
	var p := _out(x, y, a, r)
	if not _in_picture(p) or not _free(p):
		return
	match el:
		2:
			if j % 3 == 0:
				craft.earth_bolt(p + Vector3(0, 0.06, 0), a + craft.between(-0.6, 0.6), craft.between(0.5, 1.1), BOLT_TONE, craft.between(0.0, 0.05), 0.17)
			if j % 4 == 0:
				craft.stroke(p, p + Vector3(craft.between(-0.4, 0.4), craft.between(0.9, 1.8), 0), 0.24, BOLT_TONE, 0.13, craft.between(0.0, 0.06), 0, 2)
			if j % 4 == 2:
				craft.streak(p + Vector3(0, 0.2, 0), _way(a, 0.9) * craft.between(2.0, 5.0), p.y, 0.045, 0.05, 0.4, Color(0.55, 0.72, 1.0), 1.0, -13.0, 1.2)
		3:
			if j % 3 == 0:
				fx.matter.puff(p + Vector3(0, 0.2, 0), craft.between(1.2, 2.0), 0.7, _dust(0.50 * k), _way(a) * 3.0 + Vector3(0, 0.5, 0))
			if j % 4 == 2:
				_swept(S, x, y, a, r, PI * 0.5)
			if j % 2 == 1:
				craft.streak(p + Vector3(0, craft.between(0.1, 0.8), 0), _way(a) * craft.between(4.0, 7.0), p.y, 0.035, 0.10, 0.35, GALE, 0.5, 0.0, 2.5, 0.0, 0.6)
		_:
			if j % 3 == 0:
				craft.streak(p + Vector3(0, 0.25, 0), _way(a, 0.5) * craft.between(2.0, 5.0), p.y, 0.04, 0.05, 0.4, STEEL_SPARK, 1.0, -12.0, 1.4)
			if j % 6 == 0:
				fx.matter.puff(p + Vector3(0, 0.15, 0), 1.0, 0.5, _dust(0.28), _way(a) * 2.0)
