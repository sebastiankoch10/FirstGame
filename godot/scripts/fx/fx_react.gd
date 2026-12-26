class_name FxReact
extends FxNear
## Two elements in one ability meet: what goes off, and what stays there (Reactions). Built from the same materials as
## the abilities, so a reaction looks like both of its elements and not like a third thing.

const SEA := Color(0.74, 0.86, 1.0)

## What happened; true when the picture is complete. Sound and camera stay with FxAbilities.
func event(e: Dictionary, S: Dictionary) -> bool:
	var x: float = e.get("x", 0.0)
	var y: float = e.get("y", 0.0)
	match e["t"]:
		"rx_ignite", "rx_react":
			var p := _up(x, y, 46.0 if e.get("big", false) else 20.0)
			hit(S, p, Vector3(0, 0.7, 0))
			return true
		"rx_fire":
			return went_off(e)
		"rx_bolt":
			var to := _up(x, y, 16.0)
			if _struck_already(to):             # several clouds hang over her: one bolt stands for all of them
				return true
			fx.abilities._after(float(e["lead"]), func() -> void:
				craft.stroke(_up(e["cx"], e["cy"], 112.0), to, 0.42, BOLT_TONE, 0.16, 0.0, 2, 3)
				hit(S, to, Vector3(0, 0.6, 0)))
			return true
		"rx_bolt_hit", "rx_strike", "rx_soul":
			hit(S, _up(x, y, 16.0), Vector3(0, 0.5, 0))
			return true
		"rx_tick":
			for i in craft.some(3):
				leap(S, x + craft.between(-0.6, 0.6) * float(e["r"]), y + craft.between(-0.6, 0.6) * float(e["r"]))
			return true
		"rx_land":
			blow(S, x, y, 0.9, 0.8)
			return true
		"rx_shatter":
			nova(S, x, y, float(e["r"]) / U.UNITS_PER_M)
			return true
		"rx_heal":
			var foot := _floor(x, y)
			for i in 5:
				var a := i * TAU / 5.0 + craft.between(-0.3, 0.3)
				craft.wisp(foot + _way(a) * 0.45, foot + _way(a + 0.7) * 0.30 + Vector3(0, craft.between(0.9, 1.5), 0), 0.16, 0.12, GOLD, craft.between(0.5, 0.8), i * 0.03, 0.9, 0.7)
			return true
	return false

func went_off(e: Dictionary) -> bool:
	var a := int(e["a"])
	var b := int(e["b"])
	var x: float = e["x"]
	var y: float = e["y"]
	var A: Dictionary = fx.abilities.look(a)
	var B: Dictionary = fx.abilities.look(b)
	var foot := _floor(x, y)
	var r := clampf(float(e["r"]) / U.UNITS_PER_M, 0.7, 3.2)
	if not _in_picture(foot):
		return true
	if fx.crowd("rx_shape") > 3:
		hit(B, _up(x, y, 18.0), Vector3(0, 0.6, 0))
		return true
	match e["key"]:
		"0_1":                     # Dampf: ice bursts in the heat, white steam rises
			_ice_blow(A if a == 1 else B, foot, 0.8, 0.5)
			for i in craft.some(6):
				var w := i * TAU / 6.0
				fx.matter.puff(foot + _way(w) * 0.3 + Vector3(0, 0.3, 0), craft.between(1.2, 1.9), craft.between(0.7, 1.1), Color(0.86, 0.91, 0.96, 0.32), _way(w, 0.8) * craft.between(0.8, 1.8))
			return true
		"0_2":                     # the blast that carries lightning
			_fire_blow(A if a == 0 else B, foot, r, 1.0)
			_crackle(foot, r * 1.15, 7, BOLT_TONE)
			return true
		"0_5", "3_5":              # wings: light rises round her
			for i in 9:
				var w := i * TAU / 9.0
				craft.shaft(foot + _way(w) * 0.55, Vector3(0, craft.between(1.3, 2.4), 0) + _way(w) * 0.5, 0.30, GOLD, craft.between(0.4, 0.6), i * 0.01, 0.9, 0.2, 0.8)
			blow(A if a != 5 else B, x, y, 0.9, 0.5)
			return true
		"1_2":
			_ice_blow(look_of(1), foot, 0.9, 0.7)
			_crackle(foot, 1.0, 4, BOLT_TONE)
			return true
		"1_4":
			_ice_blow(look_of(1), foot, r, 1.0)
			_rubble(look_of(4), foot, r * 0.5, 9, 0.9, 1.1)
			return true
		"2_4":
			_earth_blow(look_of(4), foot, r, 0.9)
			_crackle(foot, r * 1.1, 8, BOLT_TONE)
			return true
		"2_6":
			_dark_blow(look_of(6), foot, minf(r, 1.8), 0.9)
			_crackle(foot, r * 1.1, 7, SOUL)
			return true
		"4_6":
			_earth_blow(look_of(4), foot, r, 1.0)
			for i in 7:
				var w := i * TAU / 7.0
				craft.wisp(foot + _way(w) * r * 0.9, foot + _way(w + 0.4) * 0.25 + Vector3(0, craft.between(0.5, 1.1), 0), 0.28, 0.3, SOUL, craft.between(0.4, 0.7), craft.between(0.0, 0.1), 1.0, 0.7)
			return true
		"1_5":                     # a ray of ice light that leaps on through them
			var at := _up(x, y, 18.0)
			var n := 0
			for p in e["points"]:
				var to := _up(p.x, p.y, 16.0)
				craft.shaft(at, to - at, 0.34, SEA, 0.34, n * 0.03, 0.85, 0.7, 1.0)
				craft.shaft(at, to - at, 0.14, HOLY, 0.22, n * 0.03, 0.9, 1.0, 1.0)
				hit(look_of(1), to, (to - at).normalized())
				at = to
				n += 1
			return true
		"2_5":                     # bolts out of a clear sky
			for p in e["points"]:
				var to := _floor(p.x, p.y)
				craft.stroke(to + Vector3(craft.between(-0.6, 0.6), 7.0, 0), to, 0.55, GOLD, 0.17, 0.0, 2, 3)
				craft.shaft(to, Vector3(0, 5.0, 0), 0.42, GOLD, 0.30, 0.0, 0.8, 0.3, 0.7)
				hit(look_of(2), to + Vector3(0, 0.35, 0), Vector3(0, 0.7, 0))
			return true
	blow(A, x, y, r * 0.75, 0.6)
	blow(B, x, y, r * 0.75, 0.6)
	return true

func look_of(el: int) -> Dictionary:
	return fx.abilities.look(el)

## Bolts that run away over the ground from a place.
func _crackle(foot: Vector3, r: float, n: int, col: Color) -> void:
	var a0 := craft.between(0.0, TAU)
	for i in craft.some(n):
		craft.earth_bolt(foot + Vector3(0, 0.07, 0), a0 + i * TAU / n + craft.between(-0.25, 0.25), r * craft.between(0.8, 1.1), col, craft.between(0.0, 0.06), 0.2)

const CROWDING := ["twist", "sandhose", "spook", "grave", "magma", "cloud", "wings", "eclipse", "crystal"]
var _there := {}                  # this picture: the places of each kind that are shown already
var _there_at := -1

var _strikes: Array = []          # where bolts have just come down: [time, place]

## True when a bolt has come down here within the last fifth of a second, or three of them anywhere.
func _struck_already(to: Vector3) -> bool:
	_strikes = _strikes.filter(func(s: Array) -> bool: return fx.time - float(s[0]) < 0.2 and fx.time >= float(s[0]))
	if _strikes.size() >= 3:
		return true
	for s: Array in _strikes:
		if (s[1] as Vector3).distance_to(to) < 1.2:
			return true
	_strikes.append([fx.time, to])
	return false

## 2: one of its kind stands on this spot already, 1: three of them are in the picture, 0: show it whole.
func _stands_already(what: String, foot: Vector3, r: float) -> int:
	if _there_at != Engine.get_process_frames():
		_there_at = Engine.get_process_frames()
		_there = {}
	var L: Array = _there.get_or_add(what, [])
	for p: Vector3 in L:
		if p.distance_to(foot) < r * 1.5:
			return 2
	L.append(foot)
	return 1 if L.size() > 3 else 0

## What reactions leave behind; false when the bodies of fx_bodies are still to be drawn.
func show(kind: String, S: Dictionary, st: Dictionary, t: Dictionary) -> bool:
	if not kind.begins_with("rx:"):
		return false
	if not t.has("rx"):
		if kind != "rx:5" or t.get("look", "") != "field":
			return false
		var on := _floor(t["x"], t["y"])      # the light on the ground round a crystal of light: a turning veil, once
		var wide := float(t["r"]) / U.UNITS_PER_M
		var there: float = clampf(float(t.get("k", 1.0)), 0.0, 1.0)
		if there > 0.04 and _stands_already("glow", on, wide * 2.0) != 2:
			for i in 2:
				craft.swirl(on + Vector3(0, 0.06, 0), wide * (1.0 - 0.2 * i), _band(wide, 0.5), 0.0, 1.0, GOLD, 0.30 * there, float(t["id"]) + i, 0.2, 0.22, fx.time * 0.9 + i * PI)
		return true
	var el := int(S["el"])
	var k: float = clampf(float(t.get("k", 1.0)), 0.0, 1.0)
	var x: float = t.get("x", 0.0)
	var y: float = t.get("y", 0.0)
	var r := float(t.get("r", t.get("rr", 30.0))) / U.UNITS_PER_M
	var own := float(t["id"])
	var foot := _floor(x, y)
	if k < 0.04:
		return true
	if t["rx"] in CROWDING:            # what stands on one spot several times shows itself once
		var twice := _stands_already(String(t["rx"]), foot, r)
		if twice == 2 and t["rx"] != "magma":
			return true
		if twice > 0:
			k *= 0.55
	match t["rx"]:
		"magma":
			if k > 0.6 and _beat(st, "flame", 0.08):
				var p := _out(x, y, craft.between(0.0, TAU), r * sqrt(craft.between(0.0, 0.8)))
				var high := craft.between(0.4, 0.8)
				fx.matter.blaze_up(p, high * 1.2, high, craft.between(0.4, 0.7), S["main"])
				craft.streak(p + Vector3(0, 0.1, 0), Vector3(craft.between(-0.4, 0.4), craft.between(0.8, 2.0), 0), p.y, 0.05, 0.08, craft.between(0.5, 1.0), FIRE_THROWN, 0.8, 0.0, 1.0)
			return false
		"spook":
			for i in 3:                    # torn veils that drift round, no closed ring
				craft.swirl(foot + Vector3(0, 0.06 + 0.03 * i, 0), r * (1.0 - 0.13 * i), _band(r, 0.55), 0.0, 0.9, SOUL.darkened(0.25), 0.42 * k, own + i, 0.35, 0.17, fx.time * (0.9 + 0.2 * i) + i * TAU / 3.0)
			for i in 5:
				var a := fx.time * 1.5 + i * TAU / 5.0
				var p := foot + _way(a) * r * 0.66 + Vector3(0, 0.45 + 0.2 * sin(fx.time * 2.6 + i * 2.0), 0)
				craft.jet(p, _way(a - PI * 0.5) * 0.95 - Vector3(0, 0.1, 0), 0.6 * k, SOUL_FIRE, own + i * 3.0, 0.9, 1.3)
			if _beat(st, "threads", 0.12):
				var a := craft.between(0.0, TAU)
				craft.wisp(foot + _way(a) * r * 0.8, foot + _way(a + 0.6) * r * 0.4 + Vector3(0, craft.between(0.7, 1.3), 0), 0.22, 0.3, SOUL, 0.6, 0.0, 0.9, 0.7)
			return true
		"grave":
			var stone := _stone(look_of(4))
			for i in 12:
				var a := i * TAU / 12.0 + 0.2 * _chance(own + i)
				var long := 0.7 + 0.45 * _chance(own + i * 1.3)
				craft.hold(foot + _way(a) * r * (0.40 + 0.58 * k) - Vector3(0, 0.08, 0), (_way(a + PI, lerpf(1.35, 0.55, k)) * long), 0.34, stone.lightened(0.12 * _chance(own + i)), own + i, 1.0, 10.0, 0.0)
			if _beat(st, "dust", 0.10):
				var a := craft.between(0.0, TAU)
				fx.matter.puff(foot + _way(a) * r * 0.8 + Vector3(0, 0.15, 0), 1.1, 0.7, _dust(0.36), _way(a + PI) * 0.7 + Vector3(0, 0.3, 0))
			return true
		"eclipse":
			var one := t.duplicate()
			one["h"] = 138.0               # small and high: who stands under it stays in sight
			one["size"] = 0.55 * k
			black_moon(S, st, one)
			craft.swirl(foot + Vector3(0, 0.06, 0), r, _band(r, 0.6), 0.0, 0.7, SOUL.darkened(0.3), 0.35 * k, own, 0.4, 0.22, fx.time * 0.8)
			craft.swirl(foot + Vector3(0, 0.08, 0), r * 0.9, _band(r, 0.5), 0.0, 0.7, SOUL.darkened(0.3), 0.30 * k, own + 1.0, 0.4, 0.18, fx.time * 0.8 + PI)
			return true
		"wings":
			if _beat(st, "gold", 0.05):
				var side := -1.0 if craft.between(0.0, 1.0) < 0.5 else 1.0
				var p := _up(sim.hero.x, sim.hero.y, 34.0 + sim.hero.jump_height) + Vector3(side * craft.between(0.2, 0.9), 0, -0.1)
				craft.streak(p, Vector3(side * 0.4, craft.between(-0.8, 0.2), 0), p.y - 1.0, 0.045, 0.12, craft.between(0.5, 0.9), GOLD, 1.0, -0.4, 1.0)
			return false
		"shard":
			_flying_splinter(S, st, _up(x, y, t.get("h", 14.0)), "b", own)
			return true
		"twist", "sandhose":
			if el == 0:
				var one := t.duplicate()
				one["rr"] = float(t.get("rr", 30.0)) * (0.75 if k > 0.6 else 0.5)
				fire_devil(S, st, one)
				return true
			var sand: bool = t["rx"] == "sandhose"
			var col := _dust(1.0).lightened(0.1) if sand else GALE
			craft.swirl(foot, r * 0.85 * k, 0.16, 2.1 * k, 3.6, col, 0.9, own, 0.8 if sand else 0.25)
			craft.swirl(foot + Vector3(0, 0.06, 0), r * k, _band(r, 0.9), 0.0, 2.6, col, 0.6, own + 2.0, 0.6 if sand else 0.2, 0.7, fx.time * 5.0)
			for i in 9:
				var u := i / 8.0
				var a := fx.time * (9.0 - 3.0 * u) + i * 2.4
				var p := foot + _way(a) * r * (0.25 + 0.6 * u) + Vector3(0, 0.15 + 1.6 * u, 0)
				craft.hold(p, (_way(a + PI * 0.5) + Vector3(0, 0.25, 0)) * 0.36 * k, 0.13 if not sand else 0.2, (S["body"] as Color).lerp(ICE_PALE, 0.4) if not sand else _stone(look_of(4)), own + i, 1.0, 10.0, 0.0 if sand else 1.0)
			if _beat(st, "dust", 0.10):
				fx.matter.puff(foot + _way(craft.between(0.0, TAU)) * r * 0.6 + Vector3(0, 0.15, 0), 1.2, 0.7, _dust(0.36) if sand else FROST_MIST, Vector3(0, 0.5, 0))
			return true
		"cloud":
			var one := t.duplicate()
			one["h"] = float(t.get("h", 165.0)) * 0.68
			storm_cloud(S, st, one)
			return true
		"crystal":
			if _beat(st, "ray", 0.12):
				var a := craft.between(0.0, TAU)
				craft.shaft(foot + Vector3(0, 0.8, 0), Vector3(cos(a), sin(a) * 0.8, 0) * craft.between(0.9, 1.6), 0.2, GOLD, 0.35, 0.0, 0.3, 0.0, 0.7 * k)
			return false
		"pillar":
			ice_statue(S, st, t)
			return true
		"spark":
			var one := t.duplicate()
			one["st"] = 1
			one["gx"] = 0.0
			pilgrim(S, st, one)
			return true
		"jump":
			var p := _up(x, y, t.get("h", 20.0))
			var f := _heading(st, p, 0.0)
			craft.jet(p + f * 0.2, -f * 1.5, 0.75, SOUL_FIRE, own, 1.0, 1.5)
			trail(S, st, p, f, 1.0)
			return true
	return false
