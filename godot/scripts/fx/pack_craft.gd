class_name PackCraft
extends Node3D
## Blue and yellow packs as one sees them (FoePacks; user 26.12.2026, after Diablo and Path of Exile). Every body of a
## pack glows in the colour of its pack and shows a little of what it can do; what the pack strikes with is matter on the
## very ground it strikes: fire that stays where they walked, ground that breaks open and bursts, lightning out of the
## sky, crystals that grow and shatter, pools of venom, a beam out of a crystal. The place is seen growing to its true
## size before it strikes. Only the picture: it reads FoePacks, Horde and Hazards and decides nothing. It shares the
## stores of FoeCraft (`own`).

const M := U.UNITS_PER_M
const BLUE := Color(0.16, 0.42, 1.0)
const GOLD := Color(1.0, 0.62, 0.14)
const EMBER := Color(1.0, 0.42, 0.10)
const SPARK := Color(0.42, 0.56, 1.0)
const ICE := Color(0.46, 0.76, 1.0)
const VENOM := FoeCraft.VENOM
const ARCANE := Color(0.72, 0.30, 1.0)
const SHELL := Color(0.62, 0.70, 0.86)       # steel, not ice
const GLOWS := 80
const SKY := 9.0                  # metres over the ground where a lightning begins
## The moment each of them strikes: sound, loudness, and how hard the picture shakes.
const LAND := {"pk_blast": ["e_fire_big", 0.55, 0.12], "pk_storm": ["e_bolt_hit", 0.5, 0.07], "pk_ice": ["e_ice_big", 0.45, 0.06], "pk_beam": ["e_dark_cast", 0.6, 0.0],
	"pk_venom": ["swamp_mud", 0.25, 0.0]}

var own: FoeCraft
var fx: Fx
var sim: Sim
var craft: FxCraft
var _glows: MultiMesh
var _worn := {}                   # id -> its shield when the picture last looked
var _crystals := {}               # id of a block -> the splinters that grow there: [[dx, dy, way, wide, own], ...]

func setup(foes: FoeCraft) -> void:
	own = foes
	fx = foes.fx
	sim = foes.sim
	craft = foes.craft
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	_glows = _many("pack_glow", q, "res://shaders/pack_glow.gdshader", GLOWS)

func _many(title: String, mesh: PrimitiveMesh, shader: String, count: int) -> MultiMesh:
	var mat := ShaderMaterial.new()
	mat.shader = load(shader)
	mat.set_shader_parameter("noise_tex", fx.tex["noise"])
	mat.set_shader_parameter("cracks_tex", fx.tex["cracks"])
	mesh.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = count
	mm.visible_instance_count = 0
	var n := MultiMeshInstance3D.new()
	n.name = title
	n.multimesh = mm
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 80, 400))
	n.set_meta("air", false)
	add_child(n)
	return mm

func between(a: float, b: float) -> float:
	return craft.between(a, b)

# ---------------------------------------------------------------- every picture

func frame() -> void:
	_bodies()
	_places()

## The light of each body and a little of what it can do.
func _bodies() -> void:
	var H := sim.horde
	var g := 0
	var worn := {}
	for P in sim.foe_packs.packs.values():
		var blue: bool = P["sort"] == FoePacks.BLUE
		for i: int in P["members"]:
			if i >= H.count or H.pack[i] != P["id"] or H.hp[i] <= 0.0 or not own._seen(H.x[i], H.y[i]):
				continue
			var x := H.x[i]
			var y := H.y[i]
			var id := H.ids[i]
			var leads: bool = id == P["lead"]
			var high: float = 0.95 * H.scale[i] * float(Horde.BASE_TOP[H.kind[i]])
			var foot := own._at(x, y, H.lift[i] / M)
			var c := (BLUE if blue else GOLD).srgb_to_linear()
			var k := 0.62 if blue else (1.0 if leads else 0.24)      # the leader stands out from those round it
			if g < GLOWS:
				_glows.set_instance_transform(g, Transform3D(Basis.from_scale(Vector3(high * 1.25, high * 1.7, 1.0)), foot))
				_glows.set_instance_color(g, Color(c.r, c.g, c.b, k))
				_glows.set_instance_custom_data(g, Color(fmod(id * 0.618, 1.0), 0, 0, 0))
				g += 1
			var pool := 1.45 if leads else 1.0
			own._lay(FoeCraft.SHADOW, x, y, 0.0, 74.0 * high * pool, 52.0 * high * pool, Color(c.r * 1.3, c.g * 1.3, c.b * 1.3, k * 0.62), 1.0, 0.0)
			if leads and fx.enabled and own._beat("lead%d" % id, 0.07):       # gold burns off its shoulders
				craft.streak(foot + Vector3(between(-0.34, 0.34) * high, between(0.55, 1.05) * high, -0.05), Vector3(between(-0.25, 0.25), between(1.0, 2.0), 0.0), foot.y,
					between(0.04, 0.08), 0.12, between(0.4, 0.7), GOLD, 0.8, 0.8, 1.0)
			if H.shield_max[i] > 0.0:
				_wears(id, H.shield[i], H.shield_max[i], foot, high)
				worn[id] = H.shield[i]
			if fx.enabled:
				for a in (P["abils"] if leads else [P["abils"][0]]):
					_shows(a, id, i, foot, high)
	_glows.visible_instance_count = g
	_worn = worn

## A shield is no bubble round the body: slivers of pale light hang before it and turn slowly, fewer the less is left of
## it; a hit knocks splinters off, the last one shatters it.
func _wears(id: int, left: float, full: float, foot: Vector3, high: float) -> void:
	var share := left / full
	var n := ceili(share * 5.0)
	for k in n:
		var a := own.time * 40.0 + k * 72.0 + id * 37.0
		var p := foot + own._to(a) * 0.46 * high + Vector3(0, high * (0.86 + 0.10 * (k % 3)), 0)       # before breast and head
		craft.hold(p, Vector3(0, 0.40 * high, 0), 0.10 * high, SHELL, id * 11.0 + k, 1.0, 1.0, 0.8, 0.5)
	var before: float = _worn.get(id, left)
	if not fx.enabled or left >= before - 0.01:
		return
	for k in craft.some(14 if left <= 0.0 else 4):
		var w := between(0.0, 360.0)
		craft.streak(foot + own._to(w) * 0.3 * high + Vector3(0, high * between(0.3, 0.8), 0), own._to(w, between(0.2, 1.0)) * between(1.4, 3.0), foot.y, between(0.05, 0.09), 0.06, between(0.3, 0.5),
			SHELL, 0.7, -9.0, 1.6)
	if left <= 0.0:
		fx.audio.play("e_ice_hit", 0.4)

## What a body shows of its ability: small, now and then.
func _shows(a: String, id: int, i: int, foot: Vector3, high: float) -> void:
	var key := "%s%d" % [a, id]
	match a:
		"fire", "blast":
			if own._beat(key, 0.16 if a == "blast" else 0.24):
				craft.streak(foot + Vector3(between(-0.22, 0.22), between(0.3, 0.9) * high, between(-0.1, 0.1)), Vector3(between(-0.4, 0.4), between(0.5, 1.3), between(-0.3, 0.3)), foot.y,
					between(0.035, 0.07), 0.10, between(0.4, 0.8), EMBER, 0.6, 0.6, 1.0)
			if a == "blast" and own._beat(key + "s", 0.5):
				fx.matter.puff(foot + Vector3(0, high * 0.7, 0), 0.55, 0.8, Color(0.10, 0.08, 0.08, 0.30), Vector3(0, 0.9, 0))
		"storm":
			if own._beat(key, between(0.12, 0.34)):
				craft.crawl(foot, 0.30, high, SPARK, 0.0, 0.8)
		"ice":
			if own._beat(key, 0.55):
				fx.matter.puff(foot + Vector3(between(-0.2, 0.2), 0.12, 0.05), 0.75, 1.0, Color(0.72, 0.88, 1.0, 0.24), Vector3(between(-0.2, 0.2), 0.05, 0.1), 0.15)
		"venom":
			if own._beat(key, 0.26):
				craft.streak(foot + Vector3(between(-0.22, 0.22), between(0.4, 0.8) * high, 0.1), Vector3(0, -0.2, 0), foot.y, between(0.05, 0.09), 0.08, 0.6, VENOM, 0.1, -6.0, 1.0, 0.0, 0.8)
		"fast":
			var v := Vector3(sim.horde.vx[i], 0.0, sim.horde.vy[i]) * 60.0 / M
			if v.length() > 0.6 and own._beat(key, 0.09):
				craft.streak(foot + Vector3(between(-0.25, 0.25), between(0.15, 0.8) * high, 0.0), -v * 0.35, foot.y, 0.035, 0.16, 0.28, Color(0.80, 0.90, 1.0), 0.4, 0.0, 1.0, 0.0, 0.55)

## The blocks of the packs on the ground.
func _places() -> void:
	var there := {}
	for z in sim.hazards.list:
		if not z.has("foe") or not String(z["foe"]).begins_with("pk_"):
			continue
		var x: float = z["x"]
		var y: float = float(z["y"]) + Hazards.FEET
		if not own._seen(x, y):
			continue
		var id: int = z["id"]
		var age: float = z["age"]
		var warn: float = z["warning"]
		var q := clampf(age / maxf(0.01, warn), 0.0, 1.0)
		var over := age - warn - float(z["active"])
		var left := clampf(1.0 - over / Hazards.LINGER, 0.0, 1.0)
		var r: float = z["drawn"]
		match String(z["foe"]):
			"pk_fire":
				_burning(id, x, y, r, q, clampf((age - warn) / float(z["active"]), 0.0, 1.0), left)
			"pk_venom":
				own.puddle(id, x, y, r, q, left)
			"pk_blast":
				if age < warn:
					_swells(id, x, y, r, q)
			"pk_storm":
				if age < warn:
					_gathers(id, x, y, r, q)
			"pk_ice":
				if age < warn:
					there[id] = true
					_grows(id, x, y, r, q, age, warn)
			"pk_beam":
				there[id] = true
				_turns(z, id, x, y, r, q, age, warn, over)
	for id in _crystals.keys():
		if not there.has(id):
			_crystals.erase(id)

## A burning piece of ground.
func _burning(id: int, x: float, y: float, r: float, q: float, p: float, left: float) -> void:
	own._lay(FoeCraft.BURNT, x, y, id * 50.0, r * 2.5, r * 2.5, own._tone(EMBER, left * q), 1.0 - 0.5 * p, id)
	for i in 3:
		var a := i * 137.5 + id * 31.0
		var d := r * (0.18 + 0.22 * i)
		var k := left * q * (1.0 - 0.4 * p) * (0.8 + 0.2 * sin(own.time * 9.0 + i * 2.0 + id))
		fx.matter.fire(own._at(x + U.ldx(d, a), y + U.ldy(d, a)), 0.46 * k, 0.72 * k, EMBER, id * 5.0 + i, 0.95)

## The ground under a fallen body breaks open: glowing seams run outward to where it will burst.
func _swells(id: int, x: float, y: float, r: float, q: float) -> void:
	var beat := 0.65 + 0.35 * sin(own.time * lerpf(10.0, 42.0, q * q))        # it throbs faster and faster
	var wide := r * 3.0 * (0.35 + 0.65 * smoothstep(0.0, 0.75, q))
	own._lay(FoeCraft.BURNT, x, y, id * 40.0, wide, wide, own._tone(EMBER, 1.0), (0.35 + 0.65 * q) * beat, id)
	if not fx.enabled:
		return
	if own._beat("pb%d" % id, 0.07):
		var a := between(0.0, 360.0)
		var d := r * q * between(0.1, 0.9)
		craft.streak(own._at(x + U.ldx(d, a), y + U.ldy(d, a), 0.05), Vector3(between(-0.4, 0.4), between(1.0, 2.6), between(-0.4, 0.4)), own._at(x, y).y, between(0.04, 0.08), 0.09, 0.5, EMBER, 0.7, -3.0, 1.0)

## Sparks run together on the ground where the lightning will strike.
func _gathers(id: int, x: float, y: float, r: float, q: float) -> void:
	var wide := r * 3.2 * (0.45 + 0.55 * smoothstep(0.0, 0.5, q))
	own._lay(FoeCraft.BURNT, x, y, id * 40.0, wide, wide, own._tone(SPARK, 1.0), 0.5 + 0.7 * q, id)
	own._lay(FoeCraft.SEAMS, x, y, id * 40.0 + 70.0, r * 3.2, r * 3.2, own._tone(SPARK, 1.0) * Color(1.9, 1.9, 2.2, 1.0), 0.15 + 0.6 * q, id)
	if not fx.enabled or not own._beat("ps%d" % id, lerpf(0.06, 0.028, q)):
		return
	var a := between(0.0, 360.0)                                    # sparks run in from the rim: as far as it will strike
	craft.strand(own._at(x + U.ldx(r * 1.05, a), y + U.ldy(r * 1.05, a), 0.05), own._at(x + between(-0.2, 0.2) * r, y + between(-0.2, 0.2) * r, between(0.05, 0.25)), 0.17, 0.16, SPARK, 0.11, 0.0, 1.0, 0.6)
	if q > 0.35:                                             # feelers go up toward it
		var foot := own._at(x + between(-0.4, 0.4) * r, y + between(-0.4, 0.4) * r, 0.05)
		craft.strand(foot, foot + Vector3(between(-0.3, 0.3), between(0.7, 1.6), between(-0.2, 0.2)), 0.09, 0.14, SPARK, 0.08, 0.0, 0.5, 0.9)

## Crystals grow out of a field of frost; shortly before they burst they shake.
func _grows(id: int, x: float, y: float, r: float, q: float, age: float, warn: float) -> void:
	own._lay(FoeCraft.FROST, x, y, id * 40.0, r * 2.4, r * 2.4, own._tone(ICE, 0.9), smoothstep(0.0, 0.6, q), id)
	if not _crystals.has(id):
		var made: Array = []
		for i in 15:
			var a := i * 137.5 + between(-24.0, 24.0)
			var d := sqrt(i / 15.0) * 0.80 * r * between(0.85, 1.1)
			var tall := (1.45 - 0.95 * d / (0.85 * r)) * between(0.75, 1.15) * r / 46.0
			made.append([U.ldx(d, a), U.ldy(d, a), (Vector3.UP + own._to(a) * (0.12 + 0.75 * d / r)).normalized() * tall, tall * between(0.26, 0.38), id * 9.0 + i, i * 0.03])
		_crystals[id] = made
	var shake := smoothstep(0.78, 1.0, q) * 0.045
	for m: Array in _crystals[id]:
		var grown := smoothstep(float(m[5]), float(m[5]) + 0.6, q)
		var foot := own._at(x + float(m[0]), y + float(m[1]), -0.04) + Vector3(sin(own.time * 70.0 + float(m[4])), 0.0, cos(own.time * 61.0 + float(m[4]))) * shake
		craft.hold(foot, (m[2] as Vector3) * maxf(0.05, grown), float(m[3]) * (0.4 + 0.6 * grown), ICE, m[4], age, warn - age + 0.3, 1.0, 0.3)
	if fx.enabled and own._beat("pi%d" % id, 0.28):
		fx.matter.puff(own._at(x + between(-0.6, 0.6) * r, y + between(-0.5, 0.5) * r, 0.12), 0.8, 0.9, Color(0.74, 0.88, 1.0, 0.22), Vector3(0, 0.15, 0), 0.15)

## A crystal rises and sends a beam over the ground that turns round it.
func _turns(z: Dictionary, id: int, x: float, y: float, wide: float, q: float, age: float, warn: float, over: float) -> void:
	var left := clampf(1.0 - over / Hazards.LINGER, 0.0, 1.0)
	var up := smoothstep(0.0, 0.6, q) * left
	for i in 5:
		var a := i * 72.0 + id * 20.0
		var tall := (1.35 if i == 0 else 0.62) * up
		var w := (Vector3.UP + (Vector3.ZERO if i == 0 else own._to(a) * 0.55)).normalized() * tall
		var d := 0.0 if i == 0 else 8.0
		craft.hold(own._at(x + U.ldx(d, a), y + U.ldy(d, a), -0.05), w, 0.36 if i == 0 else 0.20, ARCANE, id * 7.0 + i, age, 9.0, 1.0, 0.2)
	own._lay(FoeCraft.SEAMS, x, y, id * 40.0, 70.0, 70.0, own._tone(ARCANE, up) * Color(2.0, 2.0, 2.0, 1.0), up, id)
	var dir: float = z["angle"]
	var far: float = z["r"]
	var on := age >= warn
	var k := (1.0 if on else 0.16 * q) * left
	own._lay(FoeCraft.BEAM, x + U.ldx(far * 0.5, dir), y + U.ldy(far * 0.5, dir), dir, far, wide * (2.0 if on else 0.9), own._tone(ARCANE, k), 1.0, id)
	if not fx.enabled or over >= 0.0:
		return
	var head := own._at(x, y, 0.55)
	var tip := own._at(x + U.ldx(far, dir), y + U.ldy(far, dir), 0.10)
	if on and own._beat("pt%d" % id, 0.03):
		craft.strand(head, tip, 0.30, 0.05, ARCANE, 0.05, 0.0, 1.0, 0.0, 1.0)
		craft.strand(head, tip, 0.12, 0.22, ARCANE, 0.06, 0.0, 0.7, 0.2, 0.8)
	if on and own._beat("pu%d" % id, 0.05):
		var d := far * between(0.15, 1.0)
		craft.streak(own._at(x + U.ldx(d, dir), y + U.ldy(d, dir), 0.08), own._to(between(0.0, 360.0), between(0.6, 1.8)) * between(0.8, 1.6), own._at(x, y).y, between(0.035, 0.06), 0.08, 0.45, ARCANE, 0.6, -5.0, 1.2)

# ---------------------------------------------------------------- the moment it strikes

func land(e: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = float(e["y"]) + Hazards.FEET
	var kind := String(e["kind"])
	if not own._seen(x, y):
		return
	if LAND.has(kind) and fx.crowd(kind) < 3:
		fx.audio.play(LAND[kind][0], LAND[kind][1])
		fx.rig.add_trauma(LAND[kind][2])
	if not fx.enabled:
		return
	var r: float = (float(e["r"]) - FoePacks.PAD) / M
	var at := own._at(x, y)
	match kind:
		"pk_blast":
			fx.matter.blast(at + Vector3(0, 0.35, 0), r * 2.5, 0.6, EMBER, Fx.SOOT, 0.9, Vector3(0, 0.6, 0), 0.7)
			fx.matter.blaze_up(at, r * 1.8, 1.25, 0.32, EMBER)
			fx.matter.ring(at, r * 2.8, 0.7, fx.matter.earth(0.5))
			own._stain(FoeCraft.BURNT, x, y, between(0.0, 360.0), r * M * 2.2, r * M * 2.2, own._tone(EMBER.darkened(0.8), 0.9), 0.9)
			for i in craft.some(9):
				craft.streak(at + Vector3(0, 0.2, 0), own._to(between(0.0, 360.0), between(0.5, 1.7)) * between(1.6, 3.4), at.y, between(0.05, 0.10), 0.07, between(0.5, 0.9), EMBER, 0.6, -12.0, 1.6)
			for i in craft.some(6):
				own.tooth(x, y, between(0.0, 360.0), between(0.4, 0.9) * r, between(0.24, 0.42), own.stone, 0.0, between(0.4, 0.7))
			own.grit(x, y, 7, 3.0)
			fx.flash(at + Vector3(0, 0.5, 0), EMBER, 3.0, 4.0, 0.25, 0.0, 0.0)
		"pk_storm":
			craft.stroke(at + Vector3(between(-1.2, 1.2), SKY, -1.0), at, 0.72, SPARK, 0.22, 0.0, 2, 5)
			for i in craft.some(6):
				craft.earth_bolt(at + Vector3(0, 0.05, 0), i * TAU / 6.0 + between(-0.3, 0.3), r * between(0.8, 1.05), SPARK, between(0.0, 0.05))
			own._stain(FoeCraft.BURNT, x, y, between(0.0, 360.0), r * M * 1.7, r * M * 1.7, own._tone(SPARK, 0.9), 1.1)
			fx.matter.ring(at, r * 2.4, 0.55, fx.matter.earth(0.4))
			own.grit(x, y, 5, 2.8)
			fx.flash(at + Vector3(0, 0.8, 0), SPARK, 4.0, 5.0, 0.16, 0.0, 0.0)
		"pk_ice":
			for i in craft.some(16):
				var a := i * 137.5
				var d := sqrt((i + 0.5) / 16.0) * r
				own.tooth(x, y, a, d, between(0.35, 0.75), ICE, 0.9, between(0.35, 0.65))
			for i in craft.some(12):
				craft.streak(at + Vector3(0, 0.4, 0), own._to(between(0.0, 360.0), between(0.3, 1.2)) * between(2.0, 3.8), at.y, between(0.05, 0.10), 0.06, between(0.35, 0.6), ICE, 0.6, -11.0, 1.8)
			fx.matter.puff(at + Vector3(0, 0.3, 0), r * 2.2, 0.8, Color(0.80, 0.92, 1.0, 0.42), Vector3(0, 0.35, 0))
			fx.matter.ring(at, r * 2.6, 0.6, Color(0.80, 0.92, 1.0, 0.45))
			own._stain(FoeCraft.FROST, x, y, between(0.0, 360.0), r * M * 2.4, r * M * 2.4, own._tone(ICE, 0.5), 0.45)
			_crystals.erase(e["id"])

## The called break out of the ground: earth and stones fly up where each of them rises, dark light in the hole.
func called(e: Dictionary) -> void:
	for p: Vector2 in e["at"]:
		if not own._seen(p.x, p.y):
			continue
		var at := own._at(p.x, p.y)
		own._stain(FoeCraft.BURNT, p.x, p.y, between(0.0, 360.0), 84.0, 76.0, own._tone(ARCANE, 1.0), 1.1)
		for i in craft.some(6):
			own.tooth(p.x, p.y, i * 60.0 + between(-20.0, 20.0), between(0.28, 0.5), between(0.22, 0.42), own.stone, 0.0, between(0.5, 0.8))
		own.grit(p.x, p.y, 7, 3.0)
		fx.matter.puff(at + Vector3(0, 0.3, 0), 1.3, 0.9, Color(0.16, 0.12, 0.16, 0.5), Vector3(0, 0.5, 0))
		for i in craft.some(6):
			craft.streak(at + Vector3(0, 0.1, 0), own._to(between(0.0, 360.0), between(1.4, 2.8)) * between(0.7, 1.4), at.y, between(0.05, 0.09), 0.12, between(0.4, 0.7), ARCANE, 0.6, -2.0, 1.0)
