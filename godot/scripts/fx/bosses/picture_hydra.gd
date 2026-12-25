extends BossPicture
## Der Chor (Boss-Design E6i; Mektul of Path of Exile 2 and the throws of Final Fantasy 14): heavy dark water with a skin
## of its own. It swells, breaks out of the floor in columns, rolls in as a wall and drains away as a net; what the heads
## breathe is ice, lightning or night. The figure, the flood and the light in the mouths stay HydraView's.

const WATER := BossMatter.WATER
const NIGHT := BossMatter.NIGHT
const ICE := BossMatter.ICE
const SEA := Color(0.17, 0.37, 0.41)
const FOAM := Color(0.72, 0.84, 0.84)
const LOOKS := {
	"hydra_wave": [WATER, "own", {}],
	"hydra_geyser": [WATER, "own", {}],
	"hydra_beam": [WATER, "own", {}],
	"hydra_cell": [WATER, "own", {}],
	"hydra_mist": [NIGHT, "own", {}],
	"hydra_row": [WATER, "own", {}],
	"hydra_jab": [WATER, "own", {}],
	"hydra_spit": [WATER, "own", {}],
	"hydra_exhale": [WATER, "own", {}],
	"hydra_brim": [WATER, "own", {}],
	"hydra_inhale": [NIGHT, "own", {}],
	"hydra_maw": [NIGHT, "own", {}],
}

var _drowned := INF               # when the hall ran full

func tint() -> Color:
	return Color(0.62, 0.86, 0.96)

func takes(z: Dictionary, mat: int) -> bool:
	return mat == WATER and z["kind"] in ["ons_blast", "ons_zone"] and z["shape"] == "circle"

## The mouth that spits it.
func source(z: Dictionary, b: Dictionary) -> Vector3:
	if not z.has("neck"):
		return Vector3.INF
	var k: Dictionary = b["hyd"]["necks"][int(z["neck"])]
	return U.to3(k["mx"], k["my"], sim.map.hall_h + float(k["mh"]))

func _at(x: float, y: float, h: float = 0.0) -> Vector3:
	return c.ground_at(x, y + Hazards.FEET) + Vector3(0, h, 0)

func frame(b: Dictionary) -> void:
	var H: Dictionary = b["hyd"]
	var A: Dictionary = H["arena"]
	if A["drown"]:                                         # Ertrinkender Saal has its own clock (BossHydra.enrage)
		var q := clampf((float(H["clock"]) - float(A["shrink"]["t0"])) / float(A["shrink"]["dur"]), 0.0, 1.0)
		if q >= 1.0 and _drowned == INF:
			_drowned = c.time
			doom(b)
		if c.time - _drowned < 0.7:
			final(b, q, clampf(1.0 - (c.time - _drowned) / 0.7, 0.0, 1.0))
		return
	_drowned = INF
	if float(A["surge"]) > 0.5:                            # the flood comes in: its edge stands up and breaks
		_surf(A, float(A["r"]) + 14.0, float(A["surge"]) / 7.0 * 0.55, 0.3)

func signs(z: Dictionary, mat: int, _o: Dictionary, q: float, left: float) -> bool:
	var last := clampf(1.0 - left / 0.16, 0.0, 1.0)
	var id := int(z["id"])
	var seed := fmod(id * 0.618, 1.0)
	match String(z["kind"]):
		"hydra_wave":                                      # behind the edge it piles up, the floor before it runs dry
			c.ground_of(z, WATER, 0.04 + 0.10 * q, 1.0, 0.25 * q, seed)
			_surf(_arena(z), _edge(z) + 34.0, 0.15 + 0.75 * q * q, 0.2 + 0.4 * q)
		"hydra_brim":
			c.ground_of(z, WATER, 0.08 + 0.30 * q * q, 0.3 + 0.7 * q, 0.4 * q, seed)
			_surf(_arena(z), _edge(z) + 10.0 * (1.0 - q), 0.2 + 1.15 * q, 0.3 + 0.6 * q)
			if c.beat("brim%d" % id, 0.04):
				var p := _rim(_arena(z), _edge(z), c.between(185.0, 355.0))
				c.craft.streak(p + Vector3(0, 1.0 + q, 0), Vector3(c.between(-0.8, 0.8), c.between(1.5, 3.5), 0), p.y, 0.05, 0.08, 0.8, FOAM, 0.4, -9.0, 0.8)
		"hydra_geyser", "hydra_cell", "ons_blast", "ons_zone":
			c.ground_of(z, WATER, 0.10 + 0.30 * q * q + 0.4 * last, 0.3 + 0.7 * q, 0.5 * q, seed)
			_boils(z, q, left)
		"hydra_mist":
			c.ground_of(z, NIGHT, 0.08 + 0.22 * q * q, 0.3 + 0.7 * q, 0.6 * q, seed)
			_breathes(z, 0.35 * q, 0.10)
		"hydra_exhale":
			_draws(z, q, 1.0, WATER)
		"hydra_inhale":
			_draws(z, q, 0.8, NIGHT)
		"hydra_maw":
			c.ground_of(z, NIGHT, 0.12 + 0.40 * q * q + 0.4 * last, 0.3 + 0.7 * q, 0.7 * q, seed)
			_breathes(z, 0.25 + 0.4 * q, 0.07)
		_:                                                 # a head aims: its element shows where it will strike
			c.ground_of(z, mat, 0.14 + 0.38 * q * q + 0.45 * last, 0.25 + 0.75 * q, 0.35 * q, seed)
			if left < 0.6 and c.beat("aim%d" % id, 0.05):
				var S := c.spots_of(z)
				if not S.is_empty():
					var s: Vector3 = S[c.craft._rng.randi() % S.size()]
					c.lick(c.ground_at(s.x, s.y), mat, left)
	return true

func body(z: Dictionary, mat: int, _o: Dictionary, since: float, act: float) -> void:
	var up := clampf(since / 0.12, 0.0, 1.0) * clampf((act - since) / 0.25, 0.0, 1.0)
	match String(z["kind"]):
		"hydra_wave":
			var r := _front(z)
			var ends := clampf((act - since) / 0.35, 0.0, 1.0)
			_surf(_arena(z), r, (1.0 + 0.12 * sin(since * 7.0)) * ends, 0.8)
			_wake(z, r, up)
		"hydra_brim":                                      # it topples inward and washes over the floor
			var u := clampf(since / act, 0.0, 1.0)
			_surf(_arena(z), _edge(z) - float(z["r"]) * 0.05 * u, 1.35 * (1.0 - u) * (1.0 - 0.4 * u), 1.0)
			c.ground_of(z, WATER, 0.7 * up, 1.0, 0.0, 0.3)
		"hydra_beam", "hydra_spit":
			c._ray(z, mat, {"land": 40.0, "thick": 0.75}, since, act)
			if mat == WATER and c.beat("spit%d" % int(z["id"]), 0.025):
				var a := deg_to_rad(float(z["angle"]))
				var u := c.between(40.0, 640.0)
				var p := _at(float(z["x"]) + cos(a) * u, float(z["y"]) - sin(a) * u, 0.3)
				c.craft.streak(p, c.way(a, 0.25) * c.between(4.0, 9.0) + Vector3(c.between(-1.5, 1.5), c.between(0.8, 2.6), c.between(-1.0, 1.0)), p.y - 0.3, c.between(0.05, 0.12), 0.07, 0.7, FOAM, 0.35, -11.0, 0.8)
		"hydra_mist":
			c.stand(z, NIGHT, {"tall": 0.75, "low": true}, since, act)
			_breathes(z, 1.0, 0.045)
		"hydra_geyser":
			c.ground_of(z, WATER, 0.6 * up, 1.0, 0.0, 0.3)
			_rains(z, 0.02)

func blow(z: Dictionary, mat: int, _o: Dictionary) -> void:
	var foot := _at(z["x"], z["y"])
	var r := float(z["r"]) / M
	match String(z["kind"]):
		"hydra_wave":
			c.fx.rig.add_trauma(0.25)
		"hydra_brim":
			c.sound(WATER, "big", 0.9)
			c.fx.rig.add_trauma(0.45)
			c.trace(z, WATER, 3.2, 0.9)
			for i in 9:
				var p := _rim(_arena(z), _edge(z) - 30.0, 190.0 + i * 20.0)
				c.later(c.between(0.0, 0.18), func() -> void: _crash(p, 1.0))
		"hydra_geyser":
			c.trace(z, WATER, 3.4, 1.0)
			_gushes(foot, r * 0.42, 4.6 + r * 0.5, 0.75, 0.0)
			for i in 5:
				var a := i * TAU / 5.0 + c.between(-0.3, 0.3)
				var d := r * c.between(0.45, 0.8)
				_gushes(foot + c.way(a) * d, c.between(0.35, 0.6), c.between(1.6, 2.8), c.between(0.45, 0.65), c.between(0.03, 0.14))
			_crash(foot, r * 0.55)
			c.crater(z["x"], float(z["y"]) + Hazards.FEET, r * 0.45, WATER, 0.8)
		"hydra_cell":
			c.trace(z, WATER, 2.6, 0.9)
			var S := c.spots_of(z)
			for i in mini(3, S.size()):
				var s: Vector3 = S[(i * 5 + int(z["id"])) % S.size()]
				_gushes(c.ground_at(s.x, s.y), c.between(0.32, 0.62), c.between(1.3, 2.7), c.between(0.4, 0.6), c.between(0.0, 0.08))
			if not S.is_empty():
				_crash(c.ground_at(float((S[0] as Vector3).x), float((S[0] as Vector3).y)), 0.5)
		"hydra_row", "hydra_jab":                          # the head strikes the floor: its element breaks out round it
			c.impact(z, mat, {})
			_crash(foot, r * 0.8)
			c.fx.world.ripple(z["x"], z["y"], 0.6)
		"hydra_beam", "hydra_spit":
			c.sound(mat, "cast")
			c.fx.rig.add_trauma(0.16)
			c.trace(z, mat, 2.6, 0.9)
		"hydra_mist":
			c.sound(NIGHT, "cast", 0.6)
			c.trace(z, NIGHT, 1.4, 0.8)
		"hydra_exhale":
			_blown(z, 1.0, WATER)
		"hydra_inhale":
			_blown(z, -1.0, NIGHT)
		"hydra_maw":
			c.blow(z, NIGHT, {"run": 0.10, "tall": 1.1})
			c.trace(z, NIGHT, 2.8, 0.9)
		"ons_blast", "ons_zone":
			c.sound(WATER, "hit")
			c.fx.rig.add_trauma(0.14)
			c.trace(z, WATER, 3.0, 0.9)
			_gushes(foot, r * 0.42, 1.6 + r, 0.6, 0.0)
			_crash(foot, r * 0.7)

## Ertrinkender Saal: from all sides the wall of water comes in with the flood.
func final(b: Dictionary, q: float, ebb: float) -> void:
	var A: Dictionary = b["hyd"]["arena"]
	var r := float(A["r"])
	_surf(A, r + 10.0, (0.7 + 0.8 * q) * ebb, 0.9)
	_surf(A, r + 95.0, (1.0 + 0.9 * q) * ebb, 0.5, 0.5)
	if c.beat("drowns", 0.05):
		var p := _rim(A, r + c.between(10.0, 120.0), c.between(180.0, 360.0))
		_crash(p, 0.5 + 0.4 * q)
	if c.beat("drownsfar", 0.22):
		var p := _rim(A, r + c.between(60.0, 220.0), c.between(185.0, 355.0))
		_gushes(p, c.between(0.4, 0.8), c.between(1.8, 3.4), 0.8, 0.0)

func doom(_b: Dictionary) -> void:
	var foot := c.ground_at(sim.hero.x, sim.hero.y)
	c.fx.rig.add_trauma(1.0)
	c.fx.audio.play("hydra_geyser", 1.0)
	c.fx.flare(foot + Vector3(0, 1.0, 0), Color(0.8, 0.97, 1.0), 6.0)
	_gushes(foot, 1.6, 6.5, 1.2, 0.0)
	for i in 10:
		var a := i * TAU / 10.0
		_gushes(foot + c.way(a) * c.between(1.8, 4.0), c.between(0.5, 1.0), c.between(2.2, 4.2), c.between(0.7, 1.1), c.between(0.0, 0.2))
	_crash(foot, 3.0)
	c.keep(foot, Vector2(6.5, 6.5), 0.0, Color(8.0 * WATER, 0, 0, 0), 2.4, 0.9, 0.3)

# ---------------------------------------------------------------- water

func _arena(z: Dictionary) -> Dictionary:
	var b := c.boss_of(z)
	return b["hyd"]["arena"] if not b.is_empty() else {"cx": z["x"], "cy": z["y"], "r": z["r"]}

func _edge(z: Dictionary) -> float:
	return float(_arena(z)["r"])

## A place on the rim of the arena, angle a in degrees.
func _rim(A: Dictionary, r: float, a: float) -> Vector3:
	return c.ground_at(float(A["cx"]) + U.ldx(r, a), float(A["cy"]) + U.ldy(r, a))

## Where the ring wave is now: the middle of its band.
func _front(z: Dictionary) -> float:
	return (float(z["r"]) + float(z["inner"])) * 0.5

## A wall of water along the south half of the arena at radius r: heaving pieces that roll inward, foam and spray on its
## crest. high: 1 is as tall as her.
func _surf(A: Dictionary, r: float, high: float, live: float, shift: float = 0.0) -> void:
	if high < 0.03 or r < 8.0:
		return
	var n := clampi(int(ceilf(PI * r / (1.55 * M))), 5, 18)
	var wide := PI * r / n / M * 1.5
	for i in n + 1:
		var a := 180.0 + (float(i) + shift) * 180.0 / n
		if a > 361.0:
			continue
		var foot := _rim(A, r, a)
		if not c.seen(foot.x * M + U.WORLD_HALF, foot.z * M + U.WORLD_HALF, 2.0):
			continue
		var heave := 0.82 + 0.26 * sin(c.time * 2.3 + i * 1.9) + 0.14 * c.chance(i * 3.7 + shift)
		var tall := minf(1.75, 1.45 * sqrt(high)) * heave
		var turn := deg_to_rad(a + 180.0)
		c.thing("surf", Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(Vector3(1.0 + 0.25 * high, tall, wide)), foot), SEA, i * 1.7 + shift * 9.0, 0.8, 0.0, 0.0, minf(1.0, 0.35 + high))
		if live > 0.25 and c.beat("surf%d_%d" % [int(shift * 10.0), i], lerpf(0.30, 0.10, live)):
			var side := Vector3(sin(turn), 0, cos(turn)) * c.between(-0.5, 0.5) * wide
			c.craft.streak(foot + side + Vector3(0, tall * 0.95, 0), c.way(turn, 0.5) * c.between(1.0, 3.2) * (0.5 + high), foot.y, c.between(0.05, 0.11), 0.07, c.between(0.5, 0.9), FOAM, 0.35, -9.0, 0.8)
			if i % 3 == 0:
				c.matter.puff(foot + side + Vector3(0, tall * 0.7, 0), c.between(0.9, 1.5), 0.8, BossMatter.HAZE[WATER], c.way(turn, 0.3) * 0.8)

## Behind the ring wave the floor stays wet and runs off.
func _wake(z: Dictionary, r: float, up: float) -> void:
	var A := _arena(z)
	c.lay(c.ground_at(A["cx"], A["cy"]), Vector2(float(A["r"]), float(A["r"])) / M, 0.0, Color(8.0 * WATER + 1.0, clampf(r / maxf(1.0, A["r"]), 0.0, 0.97), deg_to_rad(90.0), deg_to_rad(90.0)), 0.22 * up, 1.0, 0.5 * up, 0.61)

## Columns of water break out of the ground and fall in on themselves.
func _gushes(foot: Vector3, wide: float, tall: float, life: float, delay: float) -> void:
	c.plant("gush", foot - Vector3(0, 0.08, 0), c.between(0.0, TAU), Vector3(wide * 2.0, tall, wide * 2.0), SEA, life, {"delay": delay, "grow": 0.13, "glow": 0.7, "lean": c.between(-0.10, 0.10)})
	c.later(delay, func() -> void:
		for i in c.craft.some(int(5 + tall * 2.0)):
			c.craft.streak(foot + Vector3(0, tall * c.between(0.3, 0.9), 0), Vector3(c.between(-1.0, 1.0) * (0.8 + wide), c.between(1.5, 3.0 + tall * 0.5), c.between(-0.7, 0.7)), foot.y, c.between(0.05, 0.12), 0.07, c.between(0.6, 1.1), FOAM, 0.35, -11.0, 0.8))

## Water slaps onto the floor: a crown of drops, vapour.
func _crash(foot: Vector3, r: float) -> void:
	c.splash(foot, maxf(0.4, r))
	c.matter.puff(foot + Vector3(0, 0.4, 0), clampf(1.0 + r, 1.2, 2.8), 1.0, BossMatter.HAZE[WATER], Vector3(0, 0.8, 0))

## The floor boils before a column breaks out: skins of water swell and burst, more and more.
func _boils(z: Dictionary, q: float, left: float) -> void:
	var S := c.spots_of(z)
	if S.is_empty():
		return
	var id := int(z["id"])
	var n := clampi(int(S.size() * 0.35), 3, 9)
	for i in n:
		var s: Vector3 = S[(i * 7 + id) % S.size()]
		var per := 0.55 + 0.35 * c.chance(i * 2.3 + id)
		var ph := fposmod(c.time / per + c.chance(i * 5.1 + id), 1.0)
		var size := (0.22 + 0.42 * c.chance(i * 1.9 + id)) * (0.5 + 0.8 * q) * sin(minf(1.0, ph * 1.15) * PI * 0.5) * (1.0 - smoothstep(0.86, 1.0, ph))
		if size > 0.05:
			c.thing("drop", Transform3D(Basis.from_scale(Vector3(size, size * 0.8, size)), c.ground_at(s.x, s.y) + Vector3(0, size * 0.18, 0)), SEA, i * 3.0 + id, 0.7)
	if c.beat("boil%d" % id, lerpf(0.16, 0.05, q)):
		var s: Vector3 = S[c.craft._rng.randi() % S.size()]
		var p := c.ground_at(s.x, s.y)
		c.craft.streak(p, Vector3(c.between(-0.6, 0.6), c.between(1.4, 2.4 + 2.6 * q), 0), p.y, c.between(0.04, 0.09), 0.07, 0.6, FOAM, 0.3, -10.0, 0.8)
	if z["kind"] == "hydra_geyser" and left < 0.7:         # just before it breaks out the middle bulges
		var up := 1.0 - left / 0.7
		var r := float(z["r"]) / M
		for i in 9:                                        # heaving water, no smooth dome
			var a := i * 2.4 + id
			var d := 0.0 if i == 0 else r * (0.26 + 0.34 * c.chance(i * 1.3 + id))
			var heave := up * (0.75 + 0.25 * sin(c.time * 17.0 + i * 2.1))
			var wide := r * (1.05 if i == 0 else 0.45 + 0.3 * c.chance(i * 4.7 + id))
			c.thing("drop", Transform3D(Basis.from_scale(Vector3(wide, wide * (0.95 if i == 0 else 0.75) * heave, wide * 0.92)), _at(z["x"], z["y"]) + c.way(a) * d), SEA, 7.0 + id + i, 0.75)
		if c.beat("lifts%d" % id, 0.02):
			var p := _at(z["x"], z["y"]) + c.way(c.between(0.0, TAU)) * r * c.between(0.2, 0.9)
			c.craft.streak(p, Vector3(c.between(-0.5, 0.5), c.between(2.0, 3.0 + 4.0 * up), 0), p.y, c.between(0.05, 0.11), 0.08, 0.6, FOAM, 0.4, -11.0, 0.9)

## What was thrown up rains down over the place.
func _rains(z: Dictionary, every: float) -> void:
	if not c.beat("rain%d" % int(z["id"]), every):
		return
	var r := float(z["r"]) / M
	var p := _at(z["x"], z["y"]) + c.way(c.between(0.0, TAU)) * r * sqrt(c.between(0.0, 1.0))
	c.craft.streak(p + Vector3(0, c.between(2.0, 4.5), 0), Vector3(0, -1.0, 0), p.y, c.between(0.05, 0.1), 0.09, 0.8, FOAM, 0.3, -12.0, 0.3)

# ---------------------------------------------------------------- night and breath

## Darkness hangs in the place and creeps on.
func _breathes(z: Dictionary, much: float, every: float) -> void:
	if not c.beat("dark%d" % int(z["id"]), every / maxf(0.25, much)):
		return
	var S := c.spots_of(z)
	if S.is_empty():
		return
	for k in 2:
		var s: Vector3 = S[c.craft._rng.randi() % S.size()]
		c.matter.puff(c.ground_at(s.x, s.y) + Vector3(0, 0.35, 0), c.between(1.5, 2.6), c.between(1.0, 1.5), BossMatter.HAZE[NIGHT], Vector3(c.between(-0.6, 0.6), 0.35, c.between(-0.4, 0.4)))

## They draw breath: the air of the hall runs into the mouths.
func _draws(z: Dictionary, q: float, much: float, mat: int) -> void:
	var b := c.boss_of(z)
	if b.is_empty():
		return
	var necks: Array = b["hyd"]["necks"]
	for i in necks.size():
		var k: Dictionary = necks[i]
		if not k["alive"] or not c.beat("draw%d_%d" % [mat, i], lerpf(0.10, 0.03, q * much)):
			continue
		var mouth := U.to3(k["mx"], k["my"], sim.map.hall_h + float(k["mh"]))
		var from := mouth + Vector3(c.between(-3.4, 3.4), c.between(-1.8, 0.8), c.between(1.2, 4.6))
		c.craft.streak(from, (mouth - from) * 1.9, from.y - 6.0, c.between(0.04, 0.08), 0.16, 0.5, c.tone(mat, 0.8), 0.5, 0.0, 0.1)
		if q > 0.4 and i % 2 == 0:
			c.matter.puff(from, c.between(0.8, 1.4), 0.6, BossMatter.HAZE[mat], (mouth - from) * 1.3)
	c.shine(_at(z["x"], z["y"], 2.2), 1.2 + 1.8 * q, BossMatter.halo(mat))

## The breath breaks loose: gusts over the whole floor, away from the robe (way 1) or towards it (-1).
func _blown(z: Dictionary, along: float, mat: int) -> void:
	var foot := _at(z["x"], z["y"])
	c.sound(BossMatter.STORM if along > 0.0 else NIGHT, "big", 0.7)
	c.fx.rig.add_trauma(0.4)
	c.fx.bend(foot + Vector3(0, 0.6, 0), 9.0, 1.0 if along > 0.0 else -0.8, 0.45)
	for i in c.craft.some(70):
		var a := deg_to_rad(c.between(188.0, 352.0))
		var d := c.between(0.6, 6.5)
		var p := foot + c.way(a) * d + Vector3(0, c.between(0.15, 1.5), 0)
		c.craft.streak(p, c.way(a, 0.04) * along * c.between(9.0, 17.0), foot.y, c.between(0.04, 0.09), 0.10, c.between(0.25, 0.5), c.tone(mat, 0.9), 0.5, 0.0, 1.6)
	for i in 14:
		var a := deg_to_rad(190.0 + i * 12.3)
		c.matter.puff(foot + c.way(a) * (1.6 if along > 0.0 else 5.0) + Vector3(0, 0.4, 0), c.between(1.6, 2.6), 0.8, BossMatter.HAZE[mat], c.way(a) * along * c.between(5.0, 8.0))
