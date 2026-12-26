class_name FxFlight
extends FxVoice
## What flies: the shots and the fans after their counterpart in Path of Exile (which one: docs/Design/Faehigkeiten,
## VFX & Audio.md "Vorbild Path of Exile"). FxSpells asks here; what is not answered here keeps its picture of fx_bodies.

const ICE_PALE := Color(0.86, 0.95, 1.0)
const TOOTH := Color(0.30, 0.12, 0.52)

func event(e: Dictionary, S: Dictionary) -> bool:
	var form: String = e.get("form", "")
	if form != "geschoss" and form != "faecher":
		return false
	var el := int(e.get("el", -1))
	var x: float = e.get("x", 0.0)
	var y: float = e.get("y", 0.0)
	match e["t"]:
		"ab_pierce":
			if form == "geschoss" and el == 0:
				return false
			hit(S, _up(x, y, 16.0), _way(deg_to_rad(e.get("dir", 0.0))))
			return true
		"ab_burst", "ab_land":
			blow(S, x, y, maxf(0.5, float(e["radius"]) / U.UNITS_PER_M))
			return true
		"ab_strike":
			thunder(S, x, y, maxf(0.75, float(e["radius"]) / U.UNITS_PER_M), e["big"])
			return true
		"ab_breath":
			breath(S, e)
			return true
		"ab_snap":
			snap(S, e)
			return true
		"ab_claw":
			claw(S, e)
			return true
		"ab_pillar":
			blow(S, x, y, float(e["radius"]) / U.UNITS_PER_M)
			return true
	return false

func show(kind: String, S: Dictionary, st: Dictionary, t: Dictionary) -> bool:
	var look: String = t.get("look", "shot")
	match "%s:%s" % [kind, look]:
		"geschoss:1:shot":
			ice_bud(S, st, t)
		"geschoss:1:field":
			ice_flower(S, st, t)
		"geschoss:3:shot":
			gale_ram(S, st, t)
		"geschoss:4:rock", "faecher:4:rock":
			rolling_stone(S, st, t)
		"geschoss:5:shot", "faecher:5:shot":
			pilgrim(S, st, t)
		"geschoss:6:shot":
			soul_maw(S, st, t)
		"faecher:1:shot":
			ice_arrow(S, st, t)
		"faecher:2:blades":
			shears(S, st, t)
		"faecher:3:shot":
			swallow(S, st, t)
		"geschoss:-1:shot", "faecher:-1:shot":
			var p := _up(t["x"], t["y"], t.get("h", 18.0))
			trail(S, st, p, _heading(st, p, t.get("dir", t.get("aim", 0.0))))
			return false            # the blade itself is a body of fx_bodies
		_:
			return false
	return true

# ---------------------------------------------------------------- ice

## Eisblume on its way: a closed bud of splinters that turns about its flight.
func ice_bud(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var own := float(t.get("id", 0))
	var p := _up(t["x"], t["y"], t.get("h", 18.0))
	var f := _heading(st, p, t.get("dir", 0.0))
	var side := Vector3(-f.z, 0.0, f.x)
	craft.hold(p - f * 0.35, f * 0.95, 0.24, (S["body"] as Color).lerp(ICE_PALE, 0.5), own)
	for i in 6:
		var a := i * TAU / 6.0 + fx.time * 7.0
		var out := side * cos(a) + Vector3.UP * sin(a)
		craft.hold(p + f * 0.12 + out * 0.05, (-f + out * 0.55) * 0.62, 0.15, S["body"], own * 7.0 + i)
	trail(S, st, p, f)
	_lamp(st, p, Color(0.55, 0.82, 1.0), 0.9, 2.6)

## Eisblume in the ground: its petals open, cold air breathes out of it, then it bursts (ab_burst).
func ice_flower(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var own := float(t.get("id", 0))
	var foot := _floor(t["x"], t["y"])
	var open := clampf(float(t.get("t", 0.0)) / 0.6, 0.0, 1.0)
	open = 1.0 - pow(1.0 - open, 3.0)
	var r := float(t.get("r", 60.0)) / U.UNITS_PER_M
	var body: Color = S["body"]
	if open < 1.0:
		_petals(foot, own, open, body)
	else:                                         # it stands open: nothing moves any more
		craft.keep(st, foot, 1.0, func() -> void: _petals(foot, own, 1.0, body))
	if _beat(st, "rime", 99.0) and _dry(foot):
		fx.mark(t["x"], t["y"], minf(r * 1.5, 3.6), 0.0, 0.0, 5.0, 1.4, (S["light"] as Color).darkened(0.35), "rime", 1.6)
	if _beat(st, "mist", 0.22):
		var a := craft.between(0.0, TAU)
		fx.matter.puff(foot + Vector3(0, 0.15, 0) + _way(a) * r * craft.between(0.1, 0.6), craft.between(0.9, 1.4), 1.0, FROST_MIST, _way(a) * 0.5)
	if _beat(st, "breath", 1.0):
		var turn := craft.between(0.0, TAU)      # cold air creeps outwards over the ground, no ring
		for i in 4:
			fx.matter.puff(foot + Vector3(0, 0.12, 0) + _way(turn + i * TAU / 4.0) * r * 0.35, craft.between(0.8, 1.1), 0.9, FROST_MIST, _way(turn + i * TAU / 4.0 + craft.between(-0.4, 0.4)) * r * 0.7)
	_lamp(st, foot + Vector3(0, 0.9, 0), Color(0.45, 0.75, 1.0), 0.8, 2.8)

func _petals(foot: Vector3, own: float, open: float, body: Color) -> void:
	for ring in 2:
		var n := 9 if ring == 0 else 6
		for i in n:
			var one := own * 31.0 + ring * 13.0 + i
			var a := i * TAU / n + ring * 0.4 + (_chance(one) - 0.5) * 0.3
			var up := deg_to_rad(lerpf(84.0, 30.0 if ring == 0 else 62.0, open) + (_chance(one + 0.5) - 0.5) * 14.0)
			var long := (0.62 if ring == 0 else 0.85) * lerpf(0.4, 1.0, open) * (0.8 + 0.45 * _chance(one + 0.2))
			craft.hold(foot + _way(a) * 0.08 - Vector3(0, 0.06, 0), _way(a, up) * long, long * 0.22, body.lerp(ICE_PALE, 0.35 * _chance(one + 0.7)).darkened(0.1 * ring), one, 1.0, 10.0, 0.85)

## Kristallfaecher: a long splinter with two short ones at its side.
func ice_arrow(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var own := float(t.get("id", 0))
	var p := _up(t["x"], t["y"], t.get("h", 16.0))
	var f := _heading(st, p, t.get("dir", t.get("aim", 0.0)))
	var side := Vector3(-f.z, 0.0, f.x)
	craft.hold(p - f * 0.55, f * 1.15, 0.2, (S["body"] as Color).lerp(ICE_PALE, 0.55), own)
	for i in 2:
		var w := side * (float(i) - 0.5) * 2.0
		craft.hold(p - f * 0.45 + w * 0.05, (f + w * 0.3) * 0.6, 0.12, S["body"], own * 3.0 + i)
	trail(S, st, p, f, 0.75)

# ---------------------------------------------------------------- lightning

## Donnerkeil: a spear of lightning comes down, stands in the ground for a blink and bursts into earth bolts.
func thunder(S: Dictionary, x: float, y: float, r: float, big: bool) -> void:
	var foot := _floor(x, y)
	if not _in_picture(foot):
		return
	var n := fx.crowd("thunder")
	var top := foot + Vector3(craft.between(-1.3, 1.3), 8.0, craft.between(-0.6, 0.2))
	craft.stroke(top, foot, 0.62 if big else 0.46, BOLT_TONE, 0.17, 0.0, 2 if n < 3 else 1, 4 if n < 3 else 1)
	if n < 4:
		craft.stroke(top + Vector3(craft.between(-0.5, 0.5), 0, 0), foot, 0.2, BOLT_TONE, 0.16, 0.10, 1, 2, 0.4)
	craft.shard(foot - Vector3(0, 0.1, 0), (top - foot).normalized() * (1.7 if big else 1.35), 0.17, Color(0.66, 0.80, 1.0), 0.32, 0.0, 1.0, 0.15)
	blow(S, x, y, r)

## Blitzschere: two bolts from her hand that stand open and close on the line of aim.
func shears(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var aim: float = t["aim"]
	var hand := _up(t["x"] + U.ldx(12.0, aim), t["y"] + U.ldy(12.0, aim), 22.0)
	var long := float(t["len"]) / U.UNITS_PER_M
	var open: float = maxf(1.5, t["a"])
	if t.get("snapped", false) or not _beat(st, "bolt", 0.045):
		return
	for k in 2:
		var way := _way(deg_to_rad(aim + open * (1.0 if k == 0 else -1.0)))
		craft.stroke(hand, hand + way * long - Vector3(0, 0.25, 0), 0.34, BOLT_TONE, 0.09, 0.0, 1, 1, 0.9)
		var u := craft.between(0.3, 1.0)
		craft.streak(hand + way * long * u, Vector3(craft.between(-2.0, 2.0), craft.between(0.5, 3.0), craft.between(-2.0, 2.0)), hand.y - 0.45, 0.04, 0.05, 0.35, Color(0.55, 0.72, 1.0), 1.0, -13.0, 1.2)
	_lamp(st, hand + _way(deg_to_rad(aim)) * long * 0.5, BOLT_TONE, 4.0, long + 1.0)

func snap(S: Dictionary, e: Dictionary) -> void:
	var way := _way(deg_to_rad(e["dir"]))
	var r := float(e["radius"]) / U.UNITS_PER_M
	var c := _up(e["x"], e["y"], 16.0)
	craft.stroke(c - way * r * 2.0, c + way * r * 1.2, 0.6, BOLT_TONE, 0.15, 0.0, 2, 4)
	blow(S, e["x"], e["y"], clampf(r, 0.6, 1.5))

# ---------------------------------------------------------------- wind

## Rammwind: a cone of air that bores its way, its tip ahead; dust and leaves are torn along.
func gale_ram(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var own := float(t.get("id", 0))
	var s: float = t.get("s", 1.0)
	var p := _up(t["x"], t["y"], t.get("h", 18.0))
	var f := _heading(st, p, t.get("dir", 0.0))
	var lie := _lay(f)
	craft.swirl(p + f * 0.55 * s, 0.62 * s, 0.05, 1.5 * s, 5.0, GALE, 0.6, own, 0.16, 1.0, 0.0, lie)
	craft.swirl(p + f * 0.25 * s, 0.85 * s, 0.35, 2.1 * s, 3.4, GALE, 0.34, own + 3.0, 0.3, 1.0, 1.0, lie)
	trail(S, st, p, f, s)

## Schwalbenflug: a narrow sickle of air, its wings beat.
func swallow(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var own := float(t.get("id", 0))
	var p := _up(t["x"], t["y"], t.get("h", 20.0)) + Vector3(0, sin(own * 2.3) * 0.2, 0)
	var f := _heading(st, p, t.get("dir", t.get("aim", 0.0)))
	var a := atan2(-f.z, f.x)
	var beat := sin(fx.time * 20.0 + own) * 0.35
	craft.swirl(p - f * 0.32, 0.46, 0.55, 0.0, 0.0, GALE, 1.0, own, 0.35, 0.38, a - 0.38 * PI, Basis(f, beat))
	trail(S, st, p, f, 0.6)

# ---------------------------------------------------------------- earth

## Walzstein and Geroellwurf: a rock of this world's stone that rolls and throws up the ground.
func rolling_stone(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var r := float(t["r"]) / U.UNITS_PER_M
	var k: float = t.get("k", 1.0)
	var h: float = t.get("h", 0.0)
	var p := _up(t["x"], t["y"], h) + Vector3(0, r * 0.95 * k, 0)
	var turn := Basis(Vector3.UP, deg_to_rad(t.get("dir", 0.0))) * Basis(Vector3.BACK, -float(t.get("spin", 0.0)) - h * 0.08) * Basis(Vector3.UP, float(t.get("id", 0)))
	_boulder(st).transform = Transform3D(turn * Basis.from_scale(Vector3.ONE * maxf(0.02, r * 2.1 * k)), p)
	var f := _heading(st, p, t.get("dir", 0.0))
	var stage := int(t.get("st", 0))
	if stage == 2:
		if _beat(st, "break", 99.0):
			_rubble(S, p, r, 9)
			fx.matter.puff(p, 1.5, 0.8, _dust(0.5), Vector3(0, 0.8, 0))
	elif st.has("was") and (st["was"] as Vector3).distance_to(p) > 0.004:
		trail(S, st, p - Vector3(0, r * 0.6, 0), f, 0.7 + r)
		var foot := _floor(t["x"], t["y"])
		if h < 6.0 and _beat(st, "broken", 0.12) and _in_picture(foot) and _dry(foot):      # its weight breaks the ground under it
			var a := atan2(-f.z, f.x) + craft.between(-0.9, 0.9)
			craft.slab(foot - f * r * 0.5 + _way(a + PI * 0.5) * craft.between(-0.4, 0.4) * r + Vector3(0, 0.015, 0), a, craft.between(0.45, 0.8) * clampf(r * 1.6, 0.6, 1.4), craft.between(0.25, 0.5), craft.between(0.0, 0.05), craft.between(0.4, 0.7))
	st["was"] = p

# ---------------------------------------------------------------- light

## Pilgerlicht and the grains of the Sternensaat: a small star with rays, gold dust behind it. A grain that lies keeps
## only its rays over the ground.
func pilgrim(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var own := float(t.get("id", 0))
	var s: float = clampf(float(t.get("s", 1.0)), 0.3, 1.0)
	var seed_: bool = t.has("star") or t.has("gx")
	var p := _up(t["x"], t["y"], t.get("h", 18.0))
	if seed_ and int(t.get("st", 0)) >= 1:
		var foot := _floor(t["x"], t["y"]) + Vector3(0, 0.08, 0)
		if _beat(st, "rays", 0.10):
			var a := own + fx.time * 0.6
			for i in 5:
				craft.shaft(foot, _way(a + i * TAU / 5.0, 0.10) * s * craft.between(0.9, 1.2), 0.12, GOLD, 0.26, 0.0, 0.25, 0.0, 0.7)
			craft.shaft(foot, Vector3(0, 1.1 * s, 0), 0.2, GOLD, 0.26, 0.0, 0.7, 0.0, 0.5)
		return
	var f := _heading(st, p, t.get("dir", t.get("aim", 0.0)))
	craft.jet(p + f * 0.16 * s, -f * 1.7 * s, 0.55 * s, GOLD, own * 5.0, 0.9, 0.8)
	if _beat(st, "rays", 0.05):
		var side := Vector3(-f.z, 0.0, f.x)
		for i in 4:
			var a := i * TAU / 4.0 + 0.785 + sin(fx.time * 3.0) * 0.3
			craft.shaft(p, (side * cos(a) + Vector3.UP * sin(a)) * 0.72 * s, 0.13 * s, GOLD, 0.09, 0.0, 0.2, 0.0, 0.9)
	trail(S, st, p, f, s)
	_lamp(st, p, GOLD, 1.6 * s, 3.2)

# ---------------------------------------------------------------- shadow

## Seelenfresser: a mouth of splinters in black smoke. It snaps as it flies and grows with every bite.
func soul_maw(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var own := float(t.get("id", 0))
	var big := 0.8 + 0.09 * float(t.get("bites", 0))
	var p := _up(t["x"], t["y"], t.get("h", 18.0)) + Vector3(0, 0.15, 0)
	var f := _heading(st, p, t.get("dir", 0.0))
	var side := Vector3(-f.z, 0.0, f.x)
	var gape := 0.30 + 0.70 * absf(sin(fx.time * 9.0 + own))
	fx.matter.cloud(p + f * 0.05 * big, 1.35 * big, Color(0.02, 0.005, 0.04, 0.9), own)
	for i in 3:
		var lean := side * (float(i) - 1.0) * 0.25 + Vector3.UP * 0.1 * sin(fx.time * 9.0 + i * 2.0)
		craft.jet(p + f * (0.10 - 0.16 * absf(float(i) - 1.0)) * big + side * (float(i) - 1.0) * 0.20 * big, (-f + lean) * (1.9 - 0.3 * absf(float(i) - 1.0)) * big, 0.62 * big, SOUL_FIRE, own * 5.0 + i, 0.55, 1.4)
	for i in 10:                # teeth above and below that close on the way ahead
		var jaw := 1.0 if i < 5 else -1.0
		var u := (float(i % 5) - 2.0) / 2.0
		var root := p + f * (0.34 - 0.16 * absf(u)) * big + side * u * 0.42 * big + Vector3.UP * jaw * (0.10 + 0.26 * gape) * big
		craft.hold(root, (f * 0.55 - Vector3.UP * jaw * 0.6 - side * u * 0.2).normalized() * (0.52 - 0.12 * absf(u)) * big, 0.15 * big, TOOTH.lerp(Color(0.92, 0.82, 1.0), 0.75), own * 11.0 + i, 1.0, 10.0, 0.9)
	trail(S, st, p, f, big)
	_lamp(st, p, SOUL, 2.6, 3.2)

## Nachtkrallen: one rip. Three sickles of shadow cross the space before her, violet at the edge.
func claw(S: Dictionary, e: Dictionary) -> void:
	var dir := deg_to_rad(e["dir"])
	var reach := float(e["reach"]) / U.UNITS_PER_M
	var turn := 1.0 if int(e["rip"]) % 2 == 1 else -1.0
	var c := _up(e["x"], e["y"], 18.0)
	var way := _way(dir)
	for j in 3:
		var r := reach * (0.62 + 0.20 * j)
		craft.sweep(c + Vector3(0, 0.12 * (1 - j), 0), r * 0.92, r, 0.26, SOUL, 1.0, {"inner": 0.80, "turns": 1.5 * turn, "arc": 0.26, "cover": 0.75, "from": dir - 0.26 * PI - 0.9 * turn, "sweep": 1.8 * turn,
			"delay": j * 0.02, "tilt": Basis(way, 0.18 * turn)})
	for i in 7:
		var a := dir + craft.between(-0.8, 0.8)
		craft.streak(c + _way(a) * reach * craft.between(0.4, 0.9), _way(a + turn * 1.3, 0.2) * craft.between(2.0, 5.0), c.y - 0.4, 0.05, 0.08, craft.between(0.25, 0.5), SOUL, 0.4, -4.0, 2.0)
	fx.matter.puff(c + way * reach * 0.6 - Vector3(0, 0.2, 0), 1.3, 0.55, GLOOM, way * 1.2)
	fx.flash(c + way * reach * 0.6, SOUL, 6.0, reach + 1.5, 0.2)

# ---------------------------------------------------------------- fire

## Glutodem: a stream of fire from her hand that rolls out at its end (one tick of it).
func breath(S: Dictionary, e: Dictionary) -> void:
	var dir: float = e["dir"]
	var far := float(e["len"]) / U.UNITS_PER_M
	var half: float = e["half"]
	var way := _way(deg_to_rad(dir))
	var hand := _up(float(e["x"]) + U.ldx(10.0, dir), float(e["y"]) + U.ldy(10.0, dir), 20.0)
	for i in 5:
		var a := deg_to_rad(dir + (float(i) - 2.0) * 0.42 * half + craft.between(-3.0, 3.0))
		craft.stream(hand, _way(a) * far * craft.between(0.85, 1.08), far * craft.between(0.26, 0.36), S["main"], 0.30, 1.0, 1.6)
	for i in 3:
		var w := _way(deg_to_rad(dir + craft.between(-0.9, 0.9) * half))
		fx.matter.blast(hand + w * far * craft.between(0.6, 0.85), far * craft.between(0.35, 0.55), craft.between(0.4, 0.6), S["main"], Fx.SOOT, 1.0, w * craft.between(1.5, 3.0) + Vector3(0, 0.5, 0), 0.7)
	for i in 6:
		var w := _way(deg_to_rad(dir + craft.between(-1.0, 1.0) * half), craft.between(-0.05, 0.3))
		craft.streak(hand + w * 0.4, w * far * craft.between(2.0, 3.6), hand.y - 0.45, craft.between(0.04, 0.08), 0.07, craft.between(0.35, 0.7), FIRE_THROWN, 0.9, -5.0, 2.2)
	fx.flash(hand + way * far * 0.5 + Vector3(0, 0.4, 0), Color(1.0, 0.52, 0.20), 9.0, far * 1.4, 0.22)
	if fx.crowd("breath_mark") < 2:
		var q := _px(hand + _way(deg_to_rad(dir + craft.between(-0.6, 0.6) * half)) * far * craft.between(0.45, 0.9))
		if sim.map.is_dry(q.x, q.y):
			fx.mark(q.x, q.y, 1.4, 3.5, 0.35, 0.1, 2.2, S["main"])
