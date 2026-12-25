class_name FxSpells
extends RefCounted
## The spells that are built after their counterpart in Path of Exile 2 (user 25.12.2026; which one: docs/Design/
## Faehigkeiten, VFX & Audio.md "Vorbild Path of Exile"). Each has the same three moments: it gathers or travels, it
## strikes (white for a tenth of a second at most), and it leaves something behind on the ground. Built from the pieces
## of FxCraft and the moving matter of FxMatter. fx_abilities asks here first; what is not answered here keeps its
## picture of fx_bodies.gd and fx_abilities.gd.

var fx: Fx
var sim: Sim
var craft: FxCraft
var _wave_time := -1.0             # how many waves of fire were on their way in the picture before
var _waves := 0
var _waves_before := 0
var _lamp_time := -1.0
var _lamps := 0

const LAMPS := 6                  # lights that things of hers carry at the same time
const HOT_WHITE := Color(1.0, 0.94, 0.82)
const FIRE_THROWN := Color(1.0, 0.52, 0.12)
const SOOT_TRAIL := Color(0.05, 0.035, 0.03, 0.42)
const SOOT_RING := Color(0.10, 0.075, 0.06, 0.42)
const BOLT_TONE := Color(0.36, 0.52, 1.0)
const FROST_MIST := Color(0.58, 0.78, 0.92, 0.20)

func setup(kit: Fx) -> void:
	fx = kit
	sim = kit.sim
	craft = kit.craft

## An event of a spell; true when its picture is complete (sound and camera follow in fx_abilities).
func event(e: Dictionary, S: Dictionary) -> bool:
	match "%s:%s:%d" % [e["t"], e.get("form", ""), int(e.get("el", -1))]:
		"ab_burst:geschoss:0":
			fire_burst(e["x"], e["y"], float(e["radius"]) / U.UNITS_PER_M, S, e["big"])
			return true
		"ab_nova:nova:1":
			frost_nova(e["x"], e["y"], float(e["radius"]) / U.UNITS_PER_M, S, e["big"])
			return true
		"ab_chain:kette:2":
			chain(e, S)
			return true
		"ab_quake:nova:4":
			quake(e["x"], e["y"], float(e["r0"]) / U.UNITS_PER_M, float(e["r1"]) / U.UNITS_PER_M, S, int(e["k"]))
			return true
	return false

## A thing a spell holds in the world; true when its picture is complete.
func show(kind: String, S: Dictionary, st: Dictionary, t: Dictionary) -> bool:
	match "%s:%s" % [kind, t.get("look", "shot")]:
		"geschoss:0:shot":
			if t.get("flare", false):
				small_sun(S, st, t)
			else:
				fireball(S, st, t)
			return true
		"geschoss:0:field":
			burning_ground(S, st, t)
			return true
		"welle:0:front":
			fire_wave(S, st, t)
			return true
	return false

# ---------------------------------------------------------------- places

func _floor(x: float, y: float) -> Vector3:
	return U.to3(x, y, sim.map.surface_h(x, y))

## The place `far` metres from (x, y) in direction a (radians), on its own ground.
func _out(x: float, y: float, a: float, far: float) -> Vector3:
	return _floor(x + cos(a) * far * U.UNITS_PER_M, y - sin(a) * far * U.UNITS_PER_M)

static func _way(a: float, up: float = 0.0) -> Vector3:
	return Vector3(cos(a) * cos(up), sin(up), -sin(a) * cos(up))

func _dry(p: Vector3) -> bool:
	return sim.map.is_dry(p.x * U.UNITS_PER_M + U.WORLD_HALF, p.z * U.UNITS_PER_M + U.WORLD_HALF)

func _beat(st: Dictionary, key: String, every: float) -> bool:
	if fx.time < float(st.get(key, 0.0)):
		return false
	st[key] = fx.time + every
	return true

## What a field of an element lets leap up at a place of it: fire flames, ice splinters, lightning runs over the ground.
func leap(S: Dictionary, x: float, y: float) -> void:
	var p := _floor(x, y)
	match int(S["el"]):
		0:
			var high := craft.between(0.6, 1.1)
			fx.matter.blaze_up(p, high * 1.15, high, craft.between(0.4, 0.7), S["main"])
		1:
			for i in 2:
				var long := craft.between(0.35, 0.8)
				craft.shard(p - Vector3(0, 0.05, 0), Vector3(craft.between(-0.6, 0.6), 1.0, craft.between(-0.6, 0.6)).normalized() * long, long * craft.between(0.2, 0.3),
					(S["body"] as Color).lerp(S["light"], craft.between(0.0, 0.4)), craft.between(0.5, 0.9))
		2:
			craft.earth_bolt(p + Vector3(0, 0.06, 0), craft.between(0.0, TAU), craft.between(0.5, 1.3), BOLT_TONE, craft.between(0.0, 0.1), 0.14)
			craft.crawl(p, 0.4, 0.5, BOLT_TONE, craft.between(0.0, 0.12), 0.8)
		_:
			fx.burst(S["grain"], p + Vector3(0, 0.1, 0), 0.3)

# ---------------------------------------------------------------- fire

## Fireball: a comet. Its head burns white, its flames stream back, embers and soot stay in the air behind it.
func fireball(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var s: float = t.get("s", 1.0)
	var own := float(t.get("id", 0))
	var p := U.fig3(t["x"], t["y"], t.get("h", 18.0)) + Vector3(0, sim.map.floor_h(t["x"], t["y"]) / U.UNITS_PER_M, 0)
	var f: Vector3 = st.get("f", Vector3(cos(deg_to_rad(t.get("dir", 0.0))), 0.0, -sin(deg_to_rad(t.get("dir", 0.0)))))
	if st.has("p"):
		var d: Vector3 = p - (st["p"] as Vector3)
		if d.length() > 0.012 and d.length() < 3.0:
			f = f.lerp(d.normalized(), 0.55).normalized()
	st["p"] = p
	st["f"] = f
	var side := Vector3(-f.z, 0.0, f.x)
	for i in 4:
		var lean := (side * (float(i) - 1.5) * 0.16 + Vector3.UP * 0.10 * sin(fx.time * 13.0 + i * 2.0))
		craft.jet(p + f * (0.42 - 0.06 * i) * s + side * (float(i) - 1.5) * 0.10 * s, (-f + lean) * (2.5 - 0.28 * absf(i - 1.5) * 2.0) * s, (1.25 - 0.12 * i) * s,
			S["main"], own * 5.0 + i, 1.0, 1.5)
	var heart := _node(st, "heart")
	heart.position = p + f * 0.12 * s
	var beat := (0.95 + 0.1 * sin(fx.time * 41.0 + own)) * s
	heart.scale = Vector3.ONE * 0.95 * beat
	heart.set_instance_shader_parameter("tint", Color(3.4, 2.1, 0.95, 1.0))
	var halo := _node(st, "halo")
	halo.position = p
	halo.scale = Vector3.ONE * 2.9 * beat
	halo.set_instance_shader_parameter("tint", Color(0.85, 0.26, 0.05, 1.0))
	_lamp(st, p + Vector3(0, 0.3, 0), Color(1.0, 0.50, 0.18), 2.4 * beat, 5.5 * s)
	var fl := _floor(t["x"], t["y"]).y
	if _beat(st, "ember", 0.022):
		var v := -f * craft.between(0.5, 3.0) + side * craft.between(-1.3, 1.3) + Vector3(0, craft.between(-0.2, 1.8), 0)
		craft.streak(p - f * 0.3 * s, v, fl, craft.between(0.05, 0.10), 0.09, craft.between(0.4, 0.9), FIRE_THROWN, 0.6, -5.0, 1.5)
	if _beat(st, "soot", 0.05):
		fx.matter.blast(p - f * 0.9 * s, 1.25 * s, 0.55, S["main"], Fx.SOOT, 0.8, -f * 0.6 + Vector3(0, 0.6, 0), 0.75)

## The ground a fireball leaves burning: a few broad fires of very different height that keep their places, embers that go
## up from them, a dark stain below and one warm light over it.
func burning_ground(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var x: float = t["x"]
	var y: float = t["y"]
	var r := float(t["r"]) / U.UNITS_PER_M
	var k: float = clampf(t.get("k", 1.0), 0.0, 1.0)
	var id := float(t.get("id", 0))
	if not _in_picture(_floor(x, y)):
		return
	var n := clampi(int(r * r * 0.8), 3, 5)
	for i in n:
		var h := _chance(id * 1.7 + i * 23.1)
		var p := _out(x, y, i * 2.39996 + id, r * sqrt((i + 0.4) / n) * 0.92)
		var high := float([1.9, 1.3, 0.95, 0.7, 0.6][i]) * (0.85 + 0.3 * h) * (0.85 + 0.15 * sin(fx.time * 5.0 + i * 1.9)) * k
		fx.matter.blaze(p, high * lerpf(1.3, 0.9, h), high, S["main"], id * 3.0 + i * 5.0, 0.95)
	if _beat(st, "embers", 0.12) and k > 0.4:
		var p := _out(x, y, craft.between(0.0, TAU), r * sqrt(craft.between(0.0, 0.9)))
		craft.streak(p + Vector3(0, 0.3, 0), Vector3(craft.between(-0.5, 0.5), craft.between(1.2, 2.6), craft.between(-0.4, 0.4)), p.y, craft.between(0.035, 0.07), 0.06, craft.between(0.6, 1.2),
			FIRE_THROWN, 0.6, -1.0, 1.0)
	if _dry(_floor(x, y)) and _beat(st, "stain", 1.2):
		fx.mark(x, y, r * 2.1, 0.0, 0.34, 0.8, 1.0, S["body"])
	_lamp(st, _floor(x, y) + Vector3(0, 0.8, 0), Color(1.0, 0.46, 0.15), 1.2 * k * (0.9 + 0.1 * sin(fx.time * 19.0 + id)), clampf(r * 2.4, 3.0, 7.0))

## A little sun that hangs over the ground: a white heart, tongues that stream off it on all sides and turn, embers it
## draws in from round it.
func small_sun(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var s: float = maxf(0.05, t.get("s", 1.0))
	var own := float(t.get("id", 0))
	var p := U.fig3(t["x"], t["y"], t.get("h", 18.0)) + Vector3(0, sim.map.floor_h(t["x"], t["y"]) / U.UNITS_PER_M, 0)
	for i in 9:
		var a := i * TAU / 9.0 + fx.time * 0.7
		var out := Vector3(cos(a), 0.25 + 0.35 * sin(a * 2.0 + fx.time), sin(a)).normalized()
		craft.jet(p + out * 0.12 * s, (out + Vector3(0, 0.35, 0)) * (0.85 + 0.2 * sin(fx.time * 5.0 + i * 2.1)) * s, 0.62 * s, S["main"], own * 5.0 + i, 0.95, 1.2)
	var beat := (0.95 + 0.07 * sin(fx.time * 23.0 + own)) * s
	var heart := _node(st, "heart")
	heart.position = p
	heart.scale = Vector3.ONE * 0.8 * beat
	heart.set_instance_shader_parameter("tint", Color(3.0, 1.9, 0.9, 1.0))
	var halo := _node(st, "halo")
	halo.position = p
	halo.scale = Vector3.ONE * 2.2 * beat
	halo.set_instance_shader_parameter("tint", Color(0.7, 0.21, 0.04, 1.0))
	_lamp(st, p + Vector3(0, 0.3, 0), Color(1.0, 0.50, 0.18), 2.0 * minf(1.0, s) * beat / s, 5.0)
	if _beat(st, "ember", 0.07):
		var from := _way(craft.between(0.0, TAU), craft.between(0.0, 0.8)) * craft.between(1.2, 2.2)
		craft.streak(p + from, -from * 2.4, p.y - 2.0, craft.between(0.04, 0.08), 0.10, 0.5, FIRE_THROWN, 0.7, 0.0, 0.8)

## The light a thing carries with it.
func _lamp(st: Dictionary, at: Vector3, col: Color, energy: float, reach: float) -> void:
	var own: Dictionary = st["own"]
	if not own.has("lamp"):
		var l := OmniLight3D.new()
		l.light_color = col
		l.omni_attenuation = 1.3
		l.shadow_enabled = false
		fx.add_child(l)
		own["lamp"] = l
	var lamp: OmniLight3D = own["lamp"]
	if fx.time != _lamp_time:
		_lamp_time = fx.time
		_lamps = 0
	_lamps += 1
	lamp.visible = energy > 0.02 and _lamps <= LAMPS
	lamp.position = at
	lamp.light_energy = energy
	lamp.omni_range = reach

func _node(st: Dictionary, key: String) -> MeshInstance3D:
	var own: Dictionary = st["own"]
	if not own.has(key):
		own[key] = fx.new_glow()
	var n: MeshInstance3D = own[key]
	n.visible = true
	return n

## Explosion of fire: a white blow, balls of fire that roll apart, burning pieces with smoke behind them that skid and
## cool on the ground, and a charred place that goes on burning for a moment. r: metres.
func fire_burst(x: float, y: float, r: float, S: Dictionary, big: bool) -> void:
	var n := fx.crowd("impact")
	var k := 1.0 if n < 3 else (0.55 if n < 6 else 0.3)
	var foot := _floor(x, y)
	var c := foot + Vector3(0, 0.55, 0)
	fx.flare(c, HOT_WHITE, minf(0.9 + r * 0.55, 3.0) * (0.6 + 0.4 * k))
	if n < 4:
		fx.flash(c + Vector3(0, 0.8, 0), Color(1.0, 0.52, 0.20), 24.0, minf(4.0 + r * 3.4, 15.0), 0.42)
	fx.matter.blast(c + Vector3(0, 0.45, 0), clampf(r * 2.6, 2.6, 6.0), 0.85, S["main"], Fx.SOOT, 1.6, Vector3(0, 0.9, 0), 0.72)
	for i in craft.some(6, k):
		var a := i * TAU / 6.0 + craft.between(-0.4, 0.4)
		var far := r * craft.between(0.2, 0.42)
		fx.abilities._after(craft.between(0.0, 0.06), func() -> void:
			fx.matter.blast(c + _way(a) * far, clampf(r * craft.between(0.8, 2.1), 1.1, 4.4), craft.between(0.35, 0.8), S["main"], Fx.SOOT, craft.between(0.8, 1.4), _way(a, 0.4) * craft.between(1.5, 3.8), craft.between(0.6, 0.9)))
	var many := craft.some(int(12.0 + 4.0 * minf(r, 4.0)), k)
	for i in many:
		var a := (i + craft.between(-0.4, 0.4)) * TAU / many
		var v := _way(a, craft.between(0.16, 0.95)) * (3.2 + r * 2.5) * craft.between(0.65, 1.35)
		var life := craft.between(0.55, 1.05)
		var wide := craft.between(0.14, 0.36)
		if i % 2 == 0:
			craft.fume(c, v, foot.y, wide * 0.8, life * 1.7, SOOT_TRAIL, -13.0, 1.9)
		craft.streak(c, v, foot.y, wide, craft.between(0.08, 0.13), life, FIRE_THROWN, 1.0, -13.0, 1.9)
	for i in craft.some(38, k):
		var v := _way(craft.between(0.0, TAU), craft.between(0.1, 1.3)) * craft.between(1.5, 3.5 + r * 2.0)
		craft.streak(c, v, foot.y, craft.between(0.04, 0.11), craft.between(0.03, 0.09), craft.between(0.8, 2.0), FIRE_THROWN, 0.7, -11.0, 1.4)
	if n < 4:
		fx.matter.ring(foot + Vector3(0, 0.05, 0), minf(r * 2.7, 8.0), 0.95, SOOT_RING)
	fx.abilities.ground(S, x, y, minf(r * 2.0, 7.0))
	if _dry(foot):                           # its middle burns on, a broad fire and not a bed of candles
		for i in craft.some(5, k):
			var a := i * 2.4 + craft.between(0.0, 1.0)
			var p := _out(x, y, a, r * 0.42 * sqrt((i + 0.3) / 5.0))
			var high := craft.between(0.9, 1.7)
			fx.abilities._after(craft.between(0.05, 0.2), func() -> void:
				fx.matter.blaze_up(p, high * 1.25, high, craft.between(0.8, 1.7), S["main"]))
	if big and n < 4:
		fx.bend(c, r * 1.2, 0.7, 0.22)

## A wall of fire that rolls out: one closed body of flames, torn at its crest, with embers and smoke over it; behind it
## the ground burns low in a few places until it goes out. Where the wall runs into the depth of the picture its fires
## stand closer and are narrower: so it never lies in stripes. When several waves are on their way, each is lower and
## leaves less behind (rule 5: the fight stays legible).
func fire_wave(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	if fx.time != _wave_time:
		_wave_time = fx.time
		_waves_before = _waves
		_waves = 0
	_waves += 1
	var alone := clampf(1.12 - 0.09 * maxi(_waves_before, 1), 0.55, 1.0)
	var x: float = t["x"]
	var y: float = t["y"]
	var dir := deg_to_rad(float(t["dir"]))
	var span := deg_to_rad(float(t["span"]))
	var k: float = t.get("k", 1.0)
	var id := float(t.get("id", 0))
	var R := float(t["rw"]) / U.UNITS_PER_M
	var standing: bool = t.get("wall", true) and not t.get("bare", false) and R > 0.2 and k > 0.03
	var col: Color = S["main"]
	if standing:
		var far_off := lerpf(1.0, 0.55, smoothstep(5.0, 11.0, R))      # it spends itself on its way
		var a := dir - span
		var i := 0
		while a < dir + span:
			var across := absf(sin(a))                 # 1: the wall runs across the picture here, 0: into its depth
			var u := (a - dir + span) / (2.0 * span)
			var own := id * 7.0 + i * 3.0
			var h := _chance(id * 3.1 + i * 17.3)
			var ends := smoothstep(0.0, 0.14, u) * smoothstep(1.0, 0.86, u)
			var surge := 0.80 + 0.20 * sin(fx.time * 2.6 + i * 1.3 + id) + 0.14 * sin(fx.time * 6.1 + i * 2.9)
			var high := 3.0 * (0.4 + 0.6 * ends) * surge * minf(1.0, R * 0.9) * k * (0.72 + 0.56 * h) * alone * far_off
			high *= lerpf(1.28, 1.0, across)           # seen from its end it is narrow, high and close-set: one body too
			var wide := clampf(high * lerpf(0.52, 1.05, across), 0.7, 2.9)
			var p := _out(x, y, a + (_chance(i * 5.3 + id) - 0.5) * 0.3 / maxf(1.0, R), maxf(0.1, R + (0.30 if i % 2 == 0 else -0.30) * (0.4 + h)))
			if _in_picture(p) and _free(p):
				fx.matter.blaze(p - Vector3(0, 0.1, 0), wide, high, col, own, 0.95, 1.0 - across)
			a += clampf(wide * lerpf(0.30, 0.40, across), 0.27, 1.05) / maxf(0.6, R)
			i += 1
		if _beat(st, "embers", 0.035 / alone):
			for j in craft.some(2):
				var b := dir + craft.between(-span, span) * 0.95
				var p := _out(x, y, b, R)
				craft.streak(p + Vector3(0, craft.between(0.4, 1.8), 0), _way(b) * craft.between(0.5, 2.6) + Vector3(craft.between(-0.7, 0.7), craft.between(1.6, 4.2), 0), p.y,
					craft.between(0.045, 0.10), 0.07, craft.between(0.6, 1.3), FIRE_THROWN, 0.6, -2.5, 1.2)
		if _beat(st, "smoke", 0.14 / alone):
			var b := dir + craft.between(-span, span) * 0.8
			fx.matter.puff(_out(x, y, b, R - 0.3) + Vector3(0, 1.9, 0), craft.between(1.4, 2.1), 1.1, Color(0.06, 0.045, 0.04, 0.30), Vector3(0, 1.7, 0))
		if _beat(st, "char", 0.2 / alone):
			var b := dir + craft.between(-span, span) * 0.85
			var p := _out(x, y, b, R)
			if _dry(p):
				fx.mark(p.x * U.UNITS_PER_M + U.WORLD_HALF, p.z * U.UNITS_PER_M + U.WORLD_HALF, craft.between(2.4, 3.6), 0.0, 0.62, 0.5, 2.0, S["body"])
	_lamp(st, _out(x, y, dir, maxf(0.0, R - 0.3)) + Vector3(0, 1.1, 0), Color(1.0, 0.48, 0.16), 2.0 * k * alone * (0.92 + 0.08 * sin(fx.time * 23.0)) if standing and R < 13.0 else 0.0,
		clampf(R * span * 1.5, 3.0, 9.0))
	# the ground behind it: a few low fires that keep their places and go out from the inside
	var inner: float = float(t.get("burn_in", 0.0)) / U.UNITS_PER_M
	var most := int(11.0 * alone * alone)
	var ring := 1.1
	var n := 0
	while ring < R - 0.9 and n < most:
		if ring > inner:
			var cells := maxi(2, int(ring * span * 2.0 / 1.7))
			for c in cells:
				var h := _chance(ring * 91.7 + c * 47.3 + id * 3.1)
				if h > 0.34 or n >= most:
					continue
				var b := dir - span + (c + 0.2 + 1.8 * h) / cells * 2.0 * span
				var p := _out(x, y, b, ring + (h - 0.17) * 2.4)
				if not _in_picture(p) or not _dry(p):
					continue
				var dying := clampf((ring - inner) / 1.2, 0.0, 1.0)
				var high := (0.55 + 1.7 * h) * dying * minf(1.0, R - ring) * (0.85 + 0.15 * sin(fx.time * 4.0 + h * 90.0))
				fx.matter.blaze(p, high * (0.75 + 1.6 * h), high, col, id * 5.0 + ring * 17.0 + c, 0.9)
				n += 1
		ring += 1.25

## A number 0..1 that belongs to a place and stays with it.
static func _chance(own: float) -> float:
	return fmod(absf(sin(own)) * 437.585, 1.0)

## No wall, tree or rock stands here.
func _free(p: Vector3) -> bool:
	return not sim.map.blocked(p.x * U.UNITS_PER_M + U.WORLD_HALF, p.z * U.UNITS_PER_M + U.WORLD_HALF, 6.0)

## Is this place in the picture? What the camera does not see costs a place in the stores of the fires.
func _in_picture(p: Vector3) -> bool:
	var her := _floor(sim.hero.x, sim.hero.y)
	return absf(p.x - her.x) < 12.5 and absf(p.z - her.z) < 9.5

# ---------------------------------------------------------------- ice

## Frost Nova: hundreds of splinters shoot out of the ground from her feet to the rim, laid outwards like rays; a breath
## of frost runs ahead of them. They stand for a moment and break from the inside out.
func frost_nova(x: float, y: float, r: float, S: Dictionary, big: bool) -> void:
	var n := fx.crowd("nova")
	var k := 1.0 if n < 2 else 0.5
	var foot := _floor(x, y)
	var body: Color = S["body"]
	var pale: Color = S["light"]
	var dur := 0.20
	fx.flare(foot + Vector3(0, 0.3, 0), Color(0.80, 0.94, 1.0), minf(1.0 + r * 0.45, 3.2))
	fx.flash(foot + Vector3(0, 0.9, 0), Color(0.55, 0.82, 1.0), 16.0, minf(3.0 + r * 2.0, 14.0), 0.42)
	# no even wreath: gaps run through it like rays, few great splinters stand among many small ones
	var gap_a := craft.between(0.0, TAU)
	var gap_b := craft.between(0.0, TAU)
	var many := craft.some(clampi(int(r * r * 12.0), 60, 330), k)
	for i in many:
		var u := sqrt((i + 0.8) / many)
		if u < 0.16:
			continue
		var a := i * 2.39996 + craft.between(-0.2, 0.2)
		if u > 0.3 and sin(a * 5.0 + gap_a) + sin(a * 8.0 + gap_b) < -0.95:
			continue
		var great := i % 8 == 0                       # the eye finds a hold
		var up := deg_to_rad(lerpf(50.0, 20.0, u) + craft.between(-9.0, 12.0) + (9.0 if great else 0.0))
		var long := (0.42 + 0.72 * sin(PI * pow(u, 1.3) * 0.86)) * (craft.between(1.5, 2.1) if great else craft.between(0.35, 1.05))
		var tone := body.lerp(pale, craft.between(0.0, 0.45))
		craft.shard(_out(x, y, a, r * u * 0.96) - Vector3(0, 0.05, 0), _way(a, up) * long, long * craft.between(0.12, 0.23), tone,
			0.32 + 0.30 * u + craft.between(0.0, 0.16) + (0.12 if great else 0.0), u * dur + craft.between(0.0, 0.025))
	# its rim stands higher: groups of three that lean outwards
	var groups := craft.some(int(r * 3.6), k)
	for i in groups:
		var a := (i + craft.between(-0.25, 0.25)) * TAU / groups
		for j in 3:
			var b := a + (j - 1) * 0.35 / maxf(1.0, r)
			var long := (1.05 if j == 1 else 0.68) * craft.between(0.75, 1.2)
			craft.shard(_out(x, y, b, r * craft.between(0.92, 1.0)) - Vector3(0, 0.06, 0), _way(b + (j - 1) * 0.35, deg_to_rad(craft.between(38.0, 58.0))) * long,
				long * craft.between(0.2, 0.28), body.lerp(pale, craft.between(0.0, 0.3)), 0.62 + craft.between(0.0, 0.22), dur + craft.between(0.0, 0.03))
	# the spray of ice that flies ahead, and the breath of frost
	for i in craft.some(26, k):
		var a := craft.between(0.0, TAU)
		craft.streak(foot + Vector3(0, 0.25, 0), _way(a, craft.between(0.05, 0.4)) * r * craft.between(2.0, 4.6), foot.y, craft.between(0.03, 0.07), craft.between(0.03, 0.07),
			craft.between(0.35, 0.7), Color(0.55, 0.85, 1.0), 1.0, -5.0, 3.0)
	for i in craft.some(int(6 + r * 3.0), k):
		var a := (i + craft.between(-0.3, 0.3)) * TAU / (6.0 + r * 3.0)
		fx.matter.puff(_out(x, y, a, r * 0.45) + Vector3(0, 0.2, 0), craft.between(1.3, 2.1), craft.between(0.7, 1.1), FROST_MIST, _way(a) * r * 1.9)
	fx.abilities.skirt(S, x, y, minf(r * 2.5, 11.0), 0.9, 0.9)
	fx.wash(x, y, r * U.UNITS_PER_M * 0.1, r * U.UNITS_PER_M * 1.06, dur, pale, 1.5, 0.12, 0.02, 0.12)
	if sim.map.is_dry(x, y):
		fx.mark(x, y, minf(r * 2.0, 13.0), 0.7, 0.0, 0.5, 2.0, pale, "rime", 1.8)
	else:
		fx.world.ripple(x, y, 1.0)
	if big and n < 2:
		fx.bend(foot + Vector3(0, 0.4, 0), r * 0.9, 0.6, 0.24)

## The ice that holds a frozen enemy: splinters round its feet that lean outwards and break when it lets go.
func ice_foot(x: float, y: float, tall: float, left: float, S: Dictionary) -> void:
	var turn := craft.between(0.0, TAU)
	for i in 4:
		var a := turn + i * TAU / 4.0 + craft.between(-0.4, 0.4)
		var long := craft.between(0.34, 0.72) * tall
		craft.shard(_out(x, y, a, 0.20 * tall) - Vector3(0, 0.05, 0), _way(a, deg_to_rad(craft.between(48.0, 74.0))) * long, long * craft.between(0.24, 0.36),
			(S["body"] as Color).lerp(S["light"], craft.between(0.0, 0.4)), left + 0.1, craft.between(0.0, 0.05), 1.0, 0.25)

# ---------------------------------------------------------------- lightning

## Chain lightning: a branched stroke that strikes three times within a moment, each time on another way; it runs on
## through the enemies, crawls over everyone it caught and drains away over the ground.
func chain(e: Dictionary, S: Dictionary) -> void:
	var pts: PackedVector2Array = e["points"]
	var n := pts.size()
	if n == 0:
		return
	var tone := BOLT_TONE
	var gap := minf(0.035, 0.32 / n)
	var from := U.fig3(e["x"], e["y"], FxAbilities.HAND_H) + Vector3(0, sim.map.floor_h(e["x"], e["y"]) / U.UNITS_PER_M, 0)
	fx.flash(from, tone, 5.0, 4.5, 0.16)
	for i in 4:
		craft.crawl(from - Vector3(0, 0.45, 0), 0.32, 0.8, tone, i * 0.03, 0.9)
	for i in n:
		var foot := _floor(pts[i].x, pts[i].y)
		var to := foot + Vector3(0, FxAbilities.CHEST_H * U.K_UP / U.UNITS_PER_M, 0)
		var at := i * gap
		var near := i < 3
		craft.stroke(from, to, 0.62 if i == 0 else 0.46, tone, 0.13, at, 3 if near else 1, 9 if i == 0 else (5 if near else 2), 1.0 if i == 0 else 0.7)
		craft.stroke(from, to, 0.46 if near else 0.30, tone, 0.12, at + 0.085, 2 if near else 0, 6 if near else 1, 0.12)
		if near:
			craft.stroke(from, to, 0.30, tone, 0.18, at + 0.17, 1, 3, 0.0)
		_struck(foot, to, S, i, at, e["big"])
		from = to
	for fk in e["forks"]:                       # it leaps on to those around its target
		var i := int(fk.x)
		if i < n:
			var a := _floor(pts[i].x, pts[i].y) + Vector3(0, 0.7, 0)
			var b := _floor(fk.y, fk.z) + Vector3(0, 0.45, 0)
			craft.stroke(a, b, 0.2, tone, 0.13, i * gap + 0.02, 0, 1, 0.5)
			for j in 3:
				craft.crawl(b - Vector3(0, 0.45, 0), 0.26, 0.9, tone, i * gap + 0.06 + j * 0.07, 0.7)

func _struck(foot: Vector3, to: Vector3, S: Dictionary, i: int, at: float, big: bool) -> void:
	var tone := BOLT_TONE
	var near := i < 3
	for j in (7 if near else 3):
		craft.crawl(foot, 0.34, 1.25, tone, at + 0.05 + j * (0.065 if near else 0.09), 1.0 - 0.09 * j)
	if near or i % 3 == 0:
		var a := craft.between(0.0, TAU)
		for j in (4 if i == 0 else 2):
			craft.earth_bolt(foot + Vector3(0, 0.06, 0), a + j * (1.57 if i == 0 else 2.6) + craft.between(-0.4, 0.4), craft.between(0.8, 1.7), tone, at + 0.02 + j * 0.05)
	var hx := foot.x * U.UNITS_PER_M + U.WORLD_HALF
	var hy := foot.z * U.UNITS_PER_M + U.WORLD_HALF
	fx.abilities._after(at, func() -> void:
		var crowd := fx.crowd("strike")
		if i == 0:
			fx.flare(to, Color(0.80, 0.88, 1.0), 1.5 if big else 1.2)
			fx.abilities.ground(S, hx, hy, 2.4, 0.9)
		if near and _dry(foot):                   # where it went into the ground a burnt twig glows for a moment
			fx.mark(hx, hy, 1.7 if i == 0 else 1.2, 1.1, 0.42, 0.3, 1.3, tone, "cracks", 0.8)
		if i == 0 or (i % 4 == 0 and crowd < 6):
			fx.flash(to + Vector3(0, 0.3, 0), tone, 13.0 if i == 0 else 7.0, 7.5 if i == 0 else 4.5, 0.26)
		for j in craft.some(11 if near else 4, 1.0 if crowd < 6 else 0.5):
			craft.streak(to, _way(craft.between(0.0, TAU), craft.between(-0.2, 1.1)) * craft.between(2.5, 8.0), foot.y, craft.between(0.035, 0.065), 0.045,
				craft.between(0.25, 0.65), Color(0.55, 0.72, 1.0), 1.0, -15.0, 1.2)
		if big and i == 0:
			fx.bend(to, 2.4, 0.6, 0.18))

# ---------------------------------------------------------------- earth

## Dreibeben: the ground itself breaks. A belt of plates is thrown up and tips outwards, fangs of rock stand between
## them, dust and rubble go up; then everything sinks back. Each of the three belts is heavier. r0, r1: metres.
func quake(x: float, y: float, r0: float, r1: float, S: Dictionary, k: int) -> void:
	var foot := _floor(x, y)
	var inner := maxf(r0, r1 * 0.28)
	var size := lerpf(1.0, 1.55, k * 0.5)
	var mid := lerpf(inner, r1, 0.55)
	var many := craft.some(clampi(int(TAU * mid / (size * 0.82)), 7, 24))      # plate at plate: one torn belt, not single rocks
	var turn := craft.between(0.0, TAU)
	var g := fx.matter.ground
	var stone := Color(g.v, g.v, g.v).lerp(g, 0.5).lerp(S["body"], 0.18).darkened(0.12)
	var dust := fx.matter.earth(0.30)
	var pale := (dust.r + dust.g + dust.b) / 3.0
	dust = Color(lerpf(pale, dust.r, 0.45), lerpf(pale, dust.g, 0.40), lerpf(pale, dust.b, 0.45), 0.52)
	for i in many:
		var a := turn + (i + craft.between(-0.22, 0.22)) * TAU / many
		var u := 0.55 + (0.17 if i % 2 == 0 else -0.17) + craft.between(-0.12, 0.12)
		var p := _out(x, y, a, lerpf(inner, r1, u))
		var late := u * 0.11
		if not _dry(p):                       # its ground lies under shallow water: it breaks through with a splash
			if i % 2 == 0:
				fx.burst("spray", p, 0.6)
			p.y = sim.map.floor_h(p.x * U.UNITS_PER_M + U.WORLD_HALF, p.z * U.UNITS_PER_M + U.WORLD_HALF) / U.UNITS_PER_M
		if i % 8 == 5:                        # a gap: no even wreath
			continue
		var great := craft.between(1.2, 1.5) if i % 3 == 0 else craft.between(0.7, 1.1)
		craft.slab(p + Vector3(0, 0.015, 0), a + craft.between(-0.35, 0.35), size * great, craft.between(0.30, 0.68) / great, craft.between(0.05, 0.18) + 0.05 * k, craft.between(0.60, 0.85) + 0.08 * k, late)
		var q := _out(x, y, a + craft.between(-0.5, 0.5) / maxf(1.0, mid), lerpf(inner, r1, craft.between(0.1, 1.0)))
		if _dry(q):                           # rubble between them
			craft.slab(q + Vector3(0, 0.012, 0), craft.between(0.0, TAU), craft.between(0.3, 0.55), craft.between(0.4, 1.1), craft.between(0.06, 0.22), craft.between(0.5, 0.95), late + 0.02)
		if i % 3 == 0:                        # a fang of rock with two smaller ones at its foot
			var b := a + craft.between(-0.2, 0.2)
			for j in 3:
				var long := (0.95 if j == 0 else 0.55) * craft.between(0.8, 1.2) * (0.85 + 0.25 * k)
				craft.shard(_out(x, y, b + (j - 1) * 0.22 / maxf(1.0, mid * 0.5), lerpf(inner, r1, u + 0.18)) - Vector3(0, 0.08, 0), _way(b + (j - 1) * 0.5, deg_to_rad(craft.between(46.0, 70.0))) * long,
					long * craft.between(0.34, 0.5), stone, craft.between(0.55, 0.85), late + 0.02, 0.0, 0.3)
		if i % 2 == 1:
			fx.matter.puff(p + Vector3(0, 0.3, 0), craft.between(1.4, 2.0) + 0.2 * k, craft.between(0.55, 0.85), dust, Vector3(cos(a) * 1.4, craft.between(0.9, 1.8), -sin(a) * 1.4))
	fx.matter.ring(_floor(x, y), minf(r1 * 2.3, 12.0), 0.8 + 0.1 * k, Color(dust.r, dust.g, dust.b, 0.36))      # dust runs ahead of the breaking ground
	var rubble := craft.some(14 + 8 * k)
	for i in rubble:
		var a := craft.between(0.0, TAU)
		var p := _out(x, y, a, lerpf(inner, r1, craft.between(0.2, 0.9))) + Vector3(0, 0.15, 0)
		var v := _way(a, craft.between(0.7, 1.35)) * craft.between(3.0, 6.0 + k)
		fx.abilities.bodies.sh.bit("rock", [stone.darkened(0.7), stone.darkened(0.35), stone.lightened(0.05)], p, Basis(Vector3.UP, a), Vector3.ONE * craft.between(0.06, 0.17), craft.between(0.6, 1.0),
			{"v": v, "g": -15.0, "axis": Vector3(craft.between(-1, 1), craft.between(-1, 1), 0.4).normalized(), "spin": craft.between(6.0, 15.0), "floor": p.y - 0.1})
	fx.mark(x, y, minf(r1 * 1.9, 12.0), 0.0, 0.42, 0.1, 2.2 + 0.3 * k, S["body"])
	fx.flash(foot + Vector3(0, 0.9, 0), Color(1.0, 0.82, 0.55), 4.0 + 3.0 * k, minf(r1 * 1.5, 12.0), 0.22)
	fx.world.ripple(x, y, 0.6 + 0.2 * k)
	if k == 2:
		fx.bend(foot + Vector3(0, 0.3, 0), r1 * 0.8, 0.5, 0.22)
