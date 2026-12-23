class_name FxBodies
extends RefCounted
## Which body each ability has and how it moves (K83 B3/B4, user 22.12.2026: one sees by the shape what an ability
## is; no lines, no burnt-out balls). fx_abilities asks here first for every thing in the world (`show`) and for every
## event (`event`); what is not answered here keeps the shared language of light and particles.
## A kind is "<form>:<element>": the element -1 is steel.

var fx: Fx
var sim: Sim
var sh: FxShapes
var _look: Callable                 # element -> its set (FxAbilities.look)
var _linger := 0.0                  # the lightning weasel stays a moment after it has bitten
var _linger_at := Vector2.ZERO
var _weasel: Node3D

func setup(kit: Fx, look: Callable) -> void:
	fx = kit
	sim = kit.sim
	_look = look
	sh = FxShapes.new()
	sh.setup(fx)

func update(dt: float) -> void:
	sh.update(dt)

# ---------------------------------------------------------------- placing

func _at(x: float, y: float, h_px: float) -> Vector3:
	return U.fig3(x, y, h_px) + Vector3(0, sim.map.floor_h(x, y) / U.UNITS_PER_M, 0)

static func yaw(dir: float) -> Basis:
	return Basis(Vector3.UP, deg_to_rad(dir))

## A basis whose x axis looks along f, as level as it can be.
static func along(f: Vector3) -> Basis:
	var x := f.normalized()
	if x.length() < 0.5:
		return Basis()
	var z := x.cross(Vector3.UP)
	if z.length() < 0.05:
		z = Vector3(0, 0, 1)
	z = z.normalized()
	return Basis(x, z.cross(x), z)

static func _put(n: Node3D, p: Vector3, b: Basis, s: Vector3) -> void:
	n.transform = Transform3D(b * Basis.from_scale(s), p)

static func _size(v: float) -> Vector3:
	return Vector3(v, v, v)

## The node `key` of a thing: taken from the shapes once, given back when the thing goes.
const SEED_TONES: Array[Color] = [Color(0.4, 0.22, 0.0), Color(1.0, 0.7, 0.08), Color(1.0, 0.92, 0.5)]   # gold, unlike any tuft of the ground
const HEAL_TONES: Array[Color] = [Color(0.02, 0.2, 0.08), Color(0.2, 0.85, 0.42), Color(0.82, 1.0, 0.86)]

func _one(st: Dictionary, key: String, name: String, S: Dictionary, three: Array = []) -> Node3D:
	var nodes: Dictionary = st["nodes"]
	if not nodes.has(key):
		nodes[key] = sh.take(name, three if three.size() == 3 else FxShapes.tones(S))
	var n: Node3D = nodes[key]
	n.visible = true
	return n

func _own(st: Dictionary, key: String, make: Callable) -> Node3D:
	var own: Dictionary = st["own"]
	if not own.has(key):
		own[key] = make.call()
	var n: Node3D = own[key]
	n.visible = true
	return n

func _hide(st: Dictionary, prefix: String, from: int) -> void:
	for group in [st["nodes"], st["own"]]:
		var i := from
		while group.has(prefix + str(i)):
			(group[prefix + str(i)] as Node3D).visible = false
			i += 1

func new_state() -> Dictionary:
	return {"nodes": {}, "own": {}}

func release(st: Dictionary) -> void:
	for n in st["nodes"].values():
		sh.drop(n)
	for n in st["own"].values():
		(n as Node).queue_free()
	st["nodes"].clear()
	st["own"].clear()

## Where the thing looks: the way it moved since the last picture, else its own direction.
func _heading(st: Dictionary, p: Vector3, dir: float) -> Vector3:
	var f: Vector3 = st.get("f", yaw(dir) * Vector3.RIGHT)
	if st.has("p"):
		var d: Vector3 = p - (st["p"] as Vector3)
		if d.length() > 0.012 and d.length() < 3.0:
			f = f.lerp(d.normalized(), 0.55).normalized()
	st["p"] = p
	st["f"] = f
	return f

## True when `every` seconds have passed since the last time for this key of the thing.
func _beat(st: Dictionary, key: String, every: float) -> bool:
	if fx.time < float(st.get(key, 0.0)):
		return false
	st[key] = fx.time + every
	return true

# ---------------------------------------------------------------- the things

## Shows the picture t of a form; false when the shared picture should show it.
func show(kind: String, S: Dictionary, st: Dictionary, t: Dictionary) -> bool:
	var lk: String = t.get("look", "shot")
	var form := kind.get_slice(":", 0)
	var el := int(kind.get_slice(":", 1))
	match form:
		"heilung":
			if _heal_things(el, S, st, t):
				return false       # the soft ground light of the field stays beneath
		"rx":
			return _reaction_thing(el, S, st, t)
		"ar":
			return _arcane_thing(S, st, t)
		"geschoss":
			if _geschoss(el, S, st, t, lk):
				return true
		"faecher":
			if _faecher(el, S, st, t, lk):
				return true
		"kette":
			if _kette(el, S, st, t, lk):
				return true
		"regen":
			if _regen(el, S, st, t, lk):
				return true
		"wirbel":
			if _wirbel(el, S, st, t, lk):
				return true
		"nova":
			if _nova(el, S, st, t, lk):
				return true
		"welle":
			if _welle(el, S, st, t, lk):
				return true
		"beschwoerung":
			if _wesen(el, S, st, t, lk):
				return true
		"aura":
			if _aura_things(el, S, st, t, lk):
				return true
		"wall":
			if el == 1 and lk == "shot":
				var p := _at(t["x"], t["y"], t.get("h", 12.0))
				_put(_one(st, "b", "shard", S), p, yaw(t["dir"]), _size(0.42))
				return true
		"schritt":
			if _schritt(el, S, st, t, lk):
				return true
		"flaeche":
			_flaeche(el, S, st, t, lk)
			if lk == "field":
				return false       # the ground light of the field stays beneath
		"begleiter":
			if lk == "rock":       # Moosgolem
				var p := _at(t["x"], t["y"], t.get("h", 0.0))
				var n := _one(st, "b", "golem", S, [Color(0.2, 0.19, 0.15), Color(0.4, 0.4, 0.3), Color(0.7, 0.92, 0.42)])
				var f := _heading(st, p, 270.0)
				_put(n, p + Vector3(0, absf(sin(fx.time * 6.0)) * 0.05, 0), along(Vector3(f.x * 0.6, 0, f.z * 0.6 + 1.0)), _size(1.35))   # turned toward the eye: head and both arms show
				return true
			if lk == "shot":       # the second stag or light fairy
				_beast(el, S, st, "b", _at(t["x"], t["y"], 0.0), t.get("h", 10.0))
				return true
	if form == "geschoss" and el == 0 and lk == "field":
		_flames(S, st, t)
		return false
	if lk == "field" and form != "flaeche" and t.has("r"):
		_litter(el, S, st, t)      # pieces of the element lie on the ground: a field is told by shape, not by light
		return false
	if form == "strahl" and el == 3 and lk == "shot":   # Schnittwind: a broad blade of wind that races along
		var p := _at(t["x"], t["y"], t.get("h", 14.0))
		var b := yaw(t["aim"])
		var wide := maxf(1.5, float(t["w"]) / U.UNITS_PER_M * 2.4)
		for i in 3:
			_put(_one(st, "c%d" % i, "crescent", S), p - b * Vector3(i * 0.42, 0, 0), b, _size(wide * (1.0 - i * 0.22)))
		if _beat(st, "trail", 0.04):
			_dust(_at(t["x"], t["y"], 4.0), Color(0.8, 0.86, 0.82, 0.45), 0.8, 0.4)
		return true
	if lk == "ring" and form != "nova":      # no ring of lines: pieces of the element circle there (the lightning cage is nova's)
		_orbit(S, st, t)
		return true
	if lk == "shot":               # whatever still flew as a ball of light is a piece of its matter
		var s: float = t.get("s", 1.0)
		if s <= 0.01:
			return true
		var p := _at(t.get("x", 0.0), t.get("y", 0.0), t.get("h", 18.0))
		var name: String = {0: "tongue", 1: "crystal", 2: "zig", 3: "crescent", 4: "rock", 5: "star", 6: "claw"}.get(el, "shard")
		var turn := Basis(Vector3.UP, fx.time * 7.0 + float(t["id"])) * Basis(Vector3.RIGHT, 0.6)
		_put(_one(st, "b", name, S), p, turn, _size(clampf(s, 0.3, 1.8) * 0.5))
		return true
	return false

## The pieces of the element that walk the rim of her aura; a strike lifts them.
func aura_rim(el: int, S: Dictionary, st: Dictionary, x: float, y: float, r: float, pulse: float) -> void:
	var name: String = {-1: "sword", 0: "tongue", 1: "crystal", 2: "zig", 3: "crescent", 4: "rock", 5: "star", 6: "claw"}.get(el, "shard")
	var rm := r / U.UNITS_PER_M
	var n := clampi(int(rm * 4.0), 7, 18)
	for i in n:
		var a: float = fx.time * 0.9 + i * TAU / n
		var p := _at(x, y, 3.0) + Vector3(cos(a) * rm, pulse * 0.14, sin(a) * rm)
		var b := Basis(Vector3.UP, -a - PI * 0.5)
		if el == 0:
			b = along(Vector3(0, 1, 0))
		_put(_one(st, "r%d" % i, name, S), p, b, _size((0.85 if el == -1 else 0.5) * (1.0 + 0.35 * pulse)))
	_hide(st, "r", n)

## Thorns round her feet (Dornenwall), or what the touches have loaded: blades and souls that circle her.
func wall_worn(el: int, S: Dictionary, st: Dictionary, x: float, y: float, n: int) -> void:
	for i in n:
		var thorn := el == 4
		var a: float = (0.0 if thorn else fx.time * 2.2) + i * TAU / n
		var rm := 0.62 if thorn else 0.75
		var p := _at(x, y, 2.0 if thorn else 34.0) + Vector3(cos(a) * rm, 0.0, sin(a) * rm)
		var name := "spike" if thorn else ("sword" if el == -1 else "ghost")
		var b := Basis(Vector3.UP, -a) * Basis(Vector3.BACK, -0.5) if thorn else (Basis(Vector3.BACK, -PI * 0.5) if el == -1 else Basis(Vector3.UP, -a))
		_put(_one(st, "w%d" % i, name, S), p, b, _size(0.45 if thorn else (0.7 if el == -1 else 0.55)))
	_hide(st, "w", n)

func _litter(el: int, S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var name: String = {-1: "spike", 0: "tongue", 1: "crystal", 2: "zig", 3: "crescent", 4: "rock", 5: "star", 6: "claw"}.get(el, "shard")
	var r: float = t["r"]
	var k: float = clampf(t.get("k", 1.0), 0.0, 1.0)
	var n := clampi(int(r / 11.0), 4, 14)
	var seed_i := int(t.get("id", 0))
	for i in n:
		var a := i * 137.5 + seed_i * 41.0
		var rr := r * sqrt((i + 0.5) / n) * 0.9
		var p := _at(t["x"] + U.ldx(rr, a), t["y"] + U.ldy(rr, a), 2.0)
		var b := along(Vector3(0, 1, 0)) if el == 0 else Basis(Vector3.UP, i * 1.9 + seed_i)
		var s := 0.34 + 0.1 * float((i * 3 + seed_i) % 3)
		if el == 0:
			s *= 0.85 + 0.3 * sin(fx.time * 11.0 + i * 2.0)
		_put(_one(st, "g%d" % i, name, S), p, b, _size(maxf(0.02, s * k)))

## What the heal passives set down: a spring is a ring of stones with green drops that rise out of it, a seed of light
## is a star that hovers and waits to be picked up.
func _heal_things(el: int, S: Dictionary, st: Dictionary, t: Dictionary) -> bool:
	var k: float = clampf(t.get("k", 1.0), 0.0, 1.0)
	if t.get("light", false):
		var id := float(t.get("id", 0))
		var p := _at(t["x"], t["y"], 11.0 + sin(fx.time * 3.0 + id) * 3.0)
		_put(_one(st, "b", "star", S, SEED_TONES), p, Basis(Vector3.UP, fx.time * 1.8 + id), _size(maxf(0.02, (1.0 + 0.18 * sin(fx.time * 5.0 + id)) * k)))
		return true
	if t.get("spring", false):
		var r: float = t["r"]
		for i in 11:
			var a := i * 360.0 / 11.0
			var p := _at(t["x"] + U.ldx(r * 0.8, a), t["y"] + U.ldy(r * 0.8, a), 2.0)
			_put(_one(st, "g%d" % i, "rock", S), p, Basis(Vector3.UP, i * 1.9), _size(maxf(0.02, (0.34 + 0.06 * (i % 3)) * k)))
		if k > 0.3 and _beat(st, "drop", 0.06):
			var a := randf() * 360.0
			var rr := r * 0.6 * sqrt(randf())
			sh.bit("shard", HEAL_TONES, _at(t["x"] + U.ldx(rr, a), t["y"] + U.ldy(rr, a), 3.0), along(Vector3(0, 1, 0)),
					_size(0.2), 0.7, {"v": Vector3(0, 1.5, 0), "g": 2.6, "keep": true})
		return true
	return false

## Crescents of the element that chase each other round a place.
func _orbit(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var k := float(t.get("fade", 1.0))
	var r: float = float(t.get("rr", 0.0)) / U.UNITS_PER_M
	var n := clampi(int(r * 3.0), 4, 14)
	if k <= 0.05 or r < 0.2:
		for i in 14:
			if st["nodes"].has("o%d" % i):
				(st["nodes"]["o%d" % i] as Node3D).visible = false
		return
	for i in n:
		var a := fx.time * 6.0 + i * TAU / n
		var p := _at(t["x"], t["y"], 12.0) + Vector3(cos(a) * r, sin(fx.time * 7.0 + i) * 0.14, sin(a) * r * float(t.get("sq", 1.0)))
		_put(_one(st, "o%d" % i, "crescent", S), p, Basis(Vector3.UP, -a), _size(0.7 * k))
	_hide(st, "o", n)

## Flames that stand on burning ground and sway.
func _flames(S: Dictionary, st: Dictionary, t: Dictionary) -> void:
	var r: float = t.get("r", 30.0)
	var k: float = t.get("k", 1.0)
	var n := clampi(int(r / 7.0), 5, 24)
	for i in n:
		var a := i * 137.5
		var rr := r * sqrt((i + 0.5) / n) * 0.92
		var x: float = t["x"] + U.ldx(rr, a)
		var y: float = t["y"] + U.ldy(rr, a)
		var beat := 0.7 + 0.3 * sin(fx.time * 9.0 + i * 2.1) + 0.18 * sin(fx.time * 23.0 + i * 5.0)
		var lean := Vector3(sin(fx.time * 8.0 + i) * 0.45, 1.0, cos(fx.time * 7.0 + i * 1.3) * 0.35)
		_put(_one(st, "f%d" % i, "tongue", S), _at(x, y, 6.0), along(lean), _size(1.35 * beat * maxf(k, 0.05)))

## The areas of Flaeche: what stands on them.
func _flaeche(el: int, S: Dictionary, st: Dictionary, t: Dictionary, lk: String) -> void:
	if t.has("pic") or not t.has("r") or (lk != "field" and lk != "ring"):
		return
	var r: float = t["r"]
	var k: float = maxf(0.05, t.get("k", 1.0))
	var now: float = fx.time
	var x: float = t.get("x", 0.0)
	var y: float = t.get("y", 0.0)
	var rm := r / U.UNITS_PER_M
	match el:
		0:             # Flaechenbrand
			_flames(S, st, t)
		4:             # Treibsand: stones that are drawn round and go under
			for i in 10:
				var u := fposmod(now * 0.25 + i / 10.0, 1.0)
				var a := now * 1.6 + i * 2.2 + u * 4.0
				var rr := rm * (1.0 - u * 0.85)
				var p := _at(x, y, 4.0) + Vector3(cos(a) * rr, -0.16 * u, sin(a) * rr)
				_put(_one(st, "c%d" % i, "rock", S), p, Basis(Vector3.UP, a), _size(0.6 * (1.0 - u * 0.7)))
			if _beat(st, "dust", 0.12):
				var a := now * 4.0
				_dust(_at(x, y, 2.0) + Vector3(cos(a), 0, sin(a)) * rm * 0.7, Color(0.55, 0.43, 0.24, 0.55), 1.1, 0.7)
		6:             # Abgrund: hooks of the dark that reach up out of the depth
			for i in 11:
				var a := i * 2.4
				var rr := rm * sqrt((i + 0.5) / 11.0) * 0.9
				var rise := absf(sin(now * 2.2 + i * 1.7))
				var p := _at(x, y, 0.0) + Vector3(cos(a) * rr, rise * 0.45 - 0.05, sin(a) * rr)
				_put(_one(st, "c%d" % i, "claw", S, [Color(0.02, 0.0, 0.06), Color(0.3, 0.08, 0.55), Color(0.9, 0.65, 1.0)]), p,
					Basis(Vector3.UP, -a + now) * Basis(Vector3.BACK, PI * 0.5), _size(1.35 * k))
		2:             # Spannungsfeld: iron posts that stand round the field
			for i in 6:
				var a := i * TAU / 6.0
				var p := _at(x, y, 0.0) + Vector3(cos(a) * rm, 0.0, sin(a) * rm)
				_put(_one(st, "c%d" % i, "spike", S), p, Basis(Vector3.UP, a), _size(0.8 * k))
		-1:            # Dornenfeld: thorns stand all over it
			var n := clampi(int(r / 9.0), 6, 22)
			for i in n:
				var a := i * 137.5
				var rr := r * sqrt((i + 0.5) / n) * 0.9
				_put(_one(st, "c%d" % i, "spike", S), _at(x + U.ldx(rr, a), y + U.ldy(rr, a), 0.0), Basis(Vector3.UP, i * 1.9), _size(0.42 * k))

## The stag and the light fairy have no pixel figure: they are bodies.
func _beast(el: int, S: Dictionary, st: Dictionary, key: String, ground: Vector3, lift_px: float) -> void:
	var f := _heading(st, ground, 270.0)
	var flat := along(Vector3(f.x, 0, f.z))
	if el == 3:
		var n := _one(st, key, "stag", S, [Color(0.06, 0.18, 0.16), Color(0.3, 0.66, 0.55), Color(0.88, 1.0, 0.95)])
		_put(n, ground, flat, _size(1.25))
		FxShapes.gallop(n, fx.time * 10.0, 0.35)
	else:
		var n := _one(st, key, "bird", S, [Color(0.6, 0.45, 0.15), Color(0.98, 0.86, 0.5), Color(1.0, 1.0, 0.9)])
		_put(n, ground + Vector3(0, lift_px / U.UNITS_PER_M * 1.6 + 0.6, 0), flat, Vector3(0.7, 0.7, 1.1))
		FxShapes.flap(n, sin(fx.time * 20.0) * 0.9)

func _geschoss(el: int, S: Dictionary, st: Dictionary, t: Dictionary, lk: String) -> bool:
	var x: float = t.get("x", 0.0)
	var y: float = t.get("y", 0.0)
	var now: float = fx.time
	var p := _at(x, y, t.get("h", 18.0))
	var f := _heading(st, p, t.get("dir", 0.0))
	var s: float = t.get("s", 1.0)
	match el:
		-1:            # Spuerklinge: a long blade that turns about itself as it hunts
			_put(_one(st, "b", "blade", S), p, along(f) * Basis(Vector3.RIGHT, sin(now * 9.0) * 0.9), _size(1.05))
			if _beat(st, "trail", 0.07):
				sh.bit("zig", FxShapes.tones(S), p - f * 0.45, along(f), _size(0.16), 0.18)
			return true
		0:             # Feuerball: a small world of embers and clouds that turns
			var turn := Basis(Vector3(0.3, 1.0, 0.2).normalized(), now * 4.0)
			_put(_one(st, "b", "emberworld", S, [Color(0.09, 0.02, 0.01), Color(0.55, 0.11, 0.02), Color(1.0, 0.56, 0.12)]), p, turn, _size(1.15 * s))
			for i in 5:        # clouds of smoke that circle it on a tilted belt
				var a := now * 2.6 + i * TAU / 5.0
				var m := _own(st, "s%d" % i, func(): return sh.puff(fx.tex["puff"], Color(0.46, 0.33, 0.27, 0.65)))
				m.position = p + Vector3(cos(a), sin(a) * 0.35, sin(a)) * 0.6 * s
				m.scale = _size((0.42 + 0.1 * (i % 2)) * s)
			for i in 3:        # its flames stream behind it
				var side := Vector3(-f.z, 0.0, f.x) * (i - 1) * 0.2
				var lick := 0.75 + 0.25 * sin(now * 17.0 + i * 2.3)
				_put(_one(st, "o%d" % i, "tongue", S), p + (side - f * (0.5 - 0.12 * absf(i - 1))) * s, along(-f), _size(0.45 * s * lick))
			if _beat(st, "trail", 0.05):
				sh.bit("tongue", FxShapes.tones(S), p - f * 0.6 * s, along(-f), _size(0.2 * s), 0.28, {"v": -f * 0.8 + Vector3(0, 0.6, 0)})
			return true
		1:             # Eisblume: a bud flies, a flower stands and slows, then bursts
			var fly: bool = lk == "shot"
			var open := 0.12 if fly else clampf(float(t.get("t", 0.0)) / 0.6, 0.0, 1.0)
			var base := p if fly else _at(x, y, 0.0) + Vector3(0, 0.12, 0)
			var k: float = 1.0 if fly else maxf(0.05, t.get("k", 1.0))
			_flower(st, "p", S, base, open, (0.42 if fly else 0.95) * k, now * (7.0 if fly else 0.5))
			var heart := _one(st, "h", "crystal", S)
			_put(heart, base + Vector3(0, -0.05, 0), Basis(Vector3.UP, now), _size((0.2 if fly else 0.55) * k))
			return true
		3:             # Rammwind: a spinning cone of wind
			for i in 4:
				var a := now * 16.0 + i * 1.9
				var back := f * (0.28 * i - 0.2)
				_put(_one(st, "c%d" % i, "crescent", S), p - back, along(f) * Basis(Vector3.RIGHT, a) * Basis(Vector3.BACK, PI * 0.5), _size((0.55 + 0.28 * i) * s))
			if _beat(st, "trail", 0.04):
				_dust(_at(x, y, 4.0), Color(0.8, 0.86, 0.82, 0.4), 0.5, 0.35)
			return true
		4:             # Walzstein: a toothed wheel of stone that rolls
			if lk != "rock":
				return false
			var r: float = float(t["r"]) / U.UNITS_PER_M
			var k: float = t.get("k", 1.0)
			var d: float = t.get("dir", 0.0)
			var ground := _at(x, y, 0.0) + Vector3(0, r * 1.15 * k, 0)
			_put(_one(st, "b", "millstone", S), ground, yaw(d) * Basis(Vector3.BACK, -float(t.get("spin", 0.0))), _size(r * 2.3 * maxf(k, 0.05)))
			if int(t.get("st", 0)) == 0 and _beat(st, "trail", 0.06):
				sh.debris(S, _at(x, y, 4.0), 2, 1.6, 0.16)
				_dust(_at(x, y, 3.0), Color(0.45, 0.36, 0.25, 0.5), 0.7, 0.5)
			return true
		5:             # Pilgerlicht: a lantern that wanders, three little stars about it
			var bob := Vector3(0, sin(now * 4.0) * 0.08 + 0.2, 0)
			_put(_one(st, "b", "lantern", S), p + bob, Basis(Vector3.UP, now * 1.5), _size(0.6))
			for i in 3:
				var a := now * 3.0 + i * TAU / 3.0
				_put(_one(st, "o%d" % i, "star", S), p + bob + Vector3(cos(a) * 0.55, sin(a * 2.0) * 0.12, sin(a) * 0.55), Basis(Vector3.RIGHT, 0.7) * Basis(Vector3.UP, a * 2.0), _size(0.2))
			return true
		6:             # Seelenfresser: a floating maw that snaps its way through
			var n := _one(st, "b", "maw", S, [Color(0.0, 0.0, 0.01), Color(0.09, 0.02, 0.17), Color(0.85, 0.62, 1.0)])
			var big := 1.0 + 0.09 * float(t.get("bites", 0))
			_put(n, p + Vector3(0, 0.25, 0), along(Vector3(f.x, 0.0, f.z)) * Basis(Vector3.RIGHT, 1.15), _size(1.15 * big))
			FxShapes.gape(n, 0.5 + 0.7 * absf(sin(now * 11.0)))
			if _beat(st, "trail", 0.06):
				_dust(p - f * 0.4, Color(0.09, 0.02, 0.14, 0.7), 0.6 * big, 0.55)
			return true
	return false

## Six petals round a middle: closed as a bud (open 0), laid wide (open 1).
func _flower(st: Dictionary, key: String, S: Dictionary, at: Vector3, open: float, size: float, turn: float) -> void:
	for i in 6:
		var a := turn + i * TAU / 6.0
		var lift := lerpf(1.35, 0.3 if i % 2 == 0 else 0.6, open)
		_put(_one(st, key + str(i), "petal", S), at, Basis(Vector3.UP, a) * Basis(Vector3.BACK, lift), _size(size * (1.0 if i % 2 == 0 else 0.8)))

## A soft cloud of dust or smoke that swells and thins out.
func _dust(at: Vector3, col: Color, size: float, life: float) -> void:
	var m := sh.puff(fx.tex["puff"], col)
	m.position = at
	m.scale = _size(size * 0.5)
	var tw := m.create_tween()
	tw.set_parallel(true)
	tw.tween_property(m, "scale", _size(size * 1.5), life)
	tw.tween_property(m, "position", at + Vector3(randf_range(-0.2, 0.2), 0.35, randf_range(-0.2, 0.2)), life)
	tw.tween_property((m.mesh as QuadMesh).material, "albedo_color", Color(col.r, col.g, col.b, 0.0), life)
	tw.chain().tween_callback(m.queue_free)

func _faecher(el: int, S: Dictionary, st: Dictionary, t: Dictionary, lk: String) -> bool:
	var x: float = t.get("x", 0.0)
	var y: float = t.get("y", 0.0)
	var now: float = fx.time
	if lk == "blades":             # Blitzschere: a real pair of scissors of lightning that opens and snaps
		var aim: float = t["aim"]
		var reach: float = float(t["len"]) / U.UNITS_PER_M
		var hand := _at(x + U.ldx(14.0, aim), y + U.ldy(14.0, aim), 24.0)
		var n := _one(st, "b", "scissors", S, [Color(0.02, 0.04, 0.16), Color(0.14, 0.32, 0.72), Color(0.62, 0.82, 1.0)])
		var snapped: bool = t.get("snapped", false)
		var jit := 0.0 if snapped else sin(now * 60.0) * 0.012
		_put(n, hand + Vector3(0, jit, 0), yaw(aim), Vector3(reach * 0.92, reach * 0.3, reach * 0.55))
		FxShapes.shear(n, deg_to_rad(maxf(2.0, float(t["a"]))))
		if _beat(st, "zap", 0.07):
			var a: float = aim + (float(t["a"]) if randf() < 0.5 else -float(t["a"]))
			var tip := _at(x + U.ldx(float(t["len"]) * randf_range(0.5, 1.0), a), y + U.ldy(float(t["len"]) * randf_range(0.5, 1.0), a), 24.0)
			fx.bolt(tip, tip + Vector3(randf_range(-0.5, 0.5), randf_range(-0.2, 0.4), randf_range(-0.5, 0.5)), S["body"], 1.6, 0.07, 0.18, 0.1)
		return true
	if lk == "rock":               # Geroellwurf
		var r: float = float(t["r"]) / U.UNITS_PER_M
		var p := _at(x, y, t.get("h", 0.0)) + Vector3(0, r, 0)
		_put(_one(st, "b", "rock", S), p, yaw(t.get("dir", 0.0)) * Basis(Vector3.BACK, -float(t.get("spin", 0.0))), _size(r * 2.3))
		return true
	if lk != "shot":
		return false
	var p := _at(x, y, t.get("h", 18.0))
	var f := _heading(st, p, t.get("dir", t.get("aim", 0.0)))
	match el:
		-1:
			_put(_one(st, "b", "blade", S), p, along(f) * Basis(Vector3.RIGHT, now * 4.0), _size(0.72))
		1:
			_put(_one(st, "b", "shard", S), p, along(f) * Basis(Vector3.RIGHT, now * 6.0), Vector3(0.72, 0.55, 0.55))
		3:            # Schwalbenflug
			var up := p + Vector3(0, sin(float(t["id"]) * 2.3) * 0.22, 0)
			if int(t["id"]) % 2:      # every second one a swallow, between them feathers: a flock, not a hedge
				_put(_one(st, "b", "crescent", S), up, along(f), _size(0.3))
			else:
				var beat := sin(now * 24.0 + float(t["id"]))
				_put(_one(st, "b", "swallow", S, [Color(0.01, 0.06, 0.08), Color(0.06, 0.24, 0.28), Color(0.85, 0.98, 0.86)]), up,
					along(f), Vector3(1.0, 1.0, 1.0 - 0.45 * absf(beat)) * 1.05)
		5:            # Sternensaat
			var lies: bool = int(t.get("st", 0)) == 1
			var turn := now * (1.2 if lies else 9.0) + float(t["id"])
			_put(_one(st, "b", "star", S), _at(x, y, 4.0) if lies else p, Basis(Vector3.RIGHT, 0.25 if lies else 0.8) * Basis(Vector3.UP, turn), _size(0.42))
		_:
			return false
	return true

## The chains: what jumps or binds from enemy to enemy.
func _kette(el: int, S: Dictionary, st: Dictionary, t: Dictionary, lk: String) -> bool:
	var x: float = t.get("x", 0.0)
	var y: float = t.get("y", 0.0)
	var now: float = fx.time
	if el == 4 and (lk == "shot" or lk == "rock"):    # Prellstein: a boulder that bounds from enemy to enemy
		var p := _at(x, y, t.get("h", 16.0))
		_put(_one(st, "b", "boulder", S), p + Vector3(0, 0.3, 0), Basis(Vector3(1, 0.3, 0.4).normalized(), now * 13.0), _size(1.1))
		if _beat(st, "trail", 0.05):
			sh.debris(S, p, 2, 1.8, 0.14)
		return true
	if lk == "shot" and (el == -1 or el == 3 or el == 0):
		var p := _at(x, y, t.get("h", 16.0))
		match el:
			-1:       # Sprungklinge: a whirling blade
				_put(_one(st, "b", "blade", S), p, Basis(Vector3.UP, now * 28.0), _size(0.85))
				if _beat(st, "trail", 0.06):
					sh.bit("crescent", FxShapes.tones(S), p, Basis(Vector3.UP, now * 28.0), _size(0.45), 0.14)
			3:        # Boeenwurf
				for i in 2:
					_put(_one(st, "c%d" % i, "crescent", S), p + Vector3(0, i * 0.18 - 0.09, 0), Basis(Vector3.UP, now * 20.0 + i * PI), _size(1.15 - i * 0.25))
			0:        # Lunte: the burning head
				_put(_one(st, "b", "knot", S), p, Basis(Vector3(1, 1, 0).normalized(), now * 12.0), _size(0.3))
				if _beat(st, "trail", 0.05):
					sh.debris(S, p, 2, 1.8, 0.11)
		return true
	if lk != "links":
		return false
	var P: Array = t.get("show", [])
	var h: float = t.get("lh", 10.0)
	match el:
		0:            # Lunte: a fuse that wriggles to its prey and burns up behind the spark
			_fuse(S, st, t, P, h)
		1:            # Kaeltebruecke: a wave of cold that tips over, from enemy to enemy
			var walls: Array = t.get("walls", [])
			var list: Array = []
			for w in walls:
				list.append([Vector2(w[0], w[1]), Vector2(w[2], w[3])])
			if list.is_empty():
				for i in maxi(0, P.size() - 1):
					list.append([P[i], P[i + 1]])
			var k: float = float(t.get("fade", 1.0)) * clampf(float(t["age"]) / 0.3, 0.0, 1.0)
			for i in mini(list.size(), 10):
				_bridge(st, "w%d" % i, S, list[i][0], list[i][1], k, i)
			_hide(st, "w", mini(list.size(), 10))
		5:            # Sternzeichen: stars stand at the points and between them
			var n := 0
			for i in P.size():
				var spots: Array = [P[i]]
				if i + 1 < P.size():
					spots.append((P[i] as Vector2).lerp(P[i + 1], 0.5))
				for j in spots.size():
					if n >= 20:
						break
					var big := 0.5 if j == 0 else 0.26
					_put(_one(st, "s%d" % n, "star", S), _at(spots[j].x, spots[j].y, 22.0 + sin(now * 4.0 + n) * 3.0), Basis(Vector3.RIGHT, 0.75) * Basis(Vector3.UP, now * 2.0 + n), _size(big))
					n += 1
			_hide(st, "s", n)
		6:            # Schicksalsband: a thorned band that ties them
			var rope := _own(st, "r", func(): return sh.rope()) as MeshInstance3D
			FxShapes.paint(rope, FxShapes.tones(S))
			var pts := PackedVector3Array()
			var rad := PackedFloat32Array()
			var tone := PackedFloat32Array()
			var glow := PackedFloat32Array()
			for i in maxi(0, P.size() - 1):
				for j in 9:
					var u := j / 8.0
					var q := (P[i] as Vector2).lerp(P[i + 1], u)
					pts.append(_at(q.x, q.y, h - sin(u * PI) * 9.0 + sin(u * 19.0 + now * 6.0) * 1.6))
					rad.append(0.075 if j % 2 == 0 else 0.035)
					tone.append(0.15 if j % 2 == 0 else 0.6)
					glow.append(0.25 if j % 2 == 1 else 0.0)
			FxShapes.tube(rope.mesh, pts, rad, tone, glow, 4)
		_:
			return false
	return true

func _fuse(S: Dictionary, st: Dictionary, t: Dictionary, P: Array, h: float) -> void:
	var rope := _own(st, "r", func(): return sh.rope()) as MeshInstance3D
	FxShapes.paint(rope, [Color(0.07, 0.04, 0.03), Color(0.42, 0.28, 0.16), Color(1.0, 0.6, 0.2)])
	var path: Array = []
	for i in P.size():
		path.append(P[i])
	var burning := int(path.size()) - 1
	var tg := -1
	if t.has("tgt"):
		tg = sim.horde.index_of(t["tgt"])
	if tg >= 0:
		path.append(Vector2(sim.horde.x[tg], sim.horde.y[tg]))
	var pts := PackedVector3Array()
	var rad := PackedFloat32Array()
	var tone := PackedFloat32Array()
	var glow := PackedFloat32Array()
	for i in maxi(0, path.size() - 1):
		var a: Vector2 = path[i]
		var b: Vector2 = path[i + 1]
		var side := (b - a).normalized().orthogonal()
		var steps := clampi(int(a.distance_to(b) / 9.0), 3, 18)
		for j in steps:
			var u := float(j) / steps
			var w := (sin(u * 11.0 + i * 2.1) * 6.0 + sin(u * 27.0 + i) * 2.5) * sin(u * PI)
			var q := a.lerp(b, u) + side * w
			var burnt := i < burning
			pts.append(_at(q.x, q.y, 3.0 + absf(sin(u * 17.0 + i)) * 2.0))
			rad.append((0.035 if burnt else 0.08) * (1.0 if j % 3 else 1.3))
			tone.append(0.08 if burnt else 0.55)
			glow.append(0.9 if burnt and i == burning - 1 and u > 0.6 else 0.0)
	FxShapes.tube(rope.mesh, pts, rad, tone, glow, 4)
	var n := 0          # small flames stand on the burnt cord, so it reads as a fuse and not as a line
	for i in range(3, pts.size(), 5):
		if glow[i] <= 0.0 and tone[i] > 0.2:
			continue
		var beat := 0.7 + 0.3 * sin(fx.time * 11.0 + i)
		_put(_one(st, "l%d" % n, "tongue", S), pts[i] + Vector3(0, 0.05, 0), along(Vector3(sin(fx.time * 8.0 + i) * 0.4, 1, 0)), _size(0.55 * beat))
		n += 1
	_hide(st, "l", n)

## A wall of the cold bridge: a wave that tips over between two enemies (drawn on a very wide arc, so it runs straight).
func _bridge(st: Dictionary, key: String, S: Dictionary, a: Vector2, b: Vector2, k: float, i: int) -> void:
	var m := _own(st, key, func(): return sh.wave_node(fx.tex["noise"])) as MeshInstance3D
	var span := a.distance_to(b)
	if span < 4.0 or k <= 0.0:
		m.visible = false
		return
	var R := 30.0
	var mid := (a + b) * 0.5
	var n := (b - a).normalized().orthogonal()
	var face := rad_to_deg(atan2(-n.y, n.x))
	var c := mid - n * R * U.UNITS_PER_M
	m.position = U.to3(c.x, c.y, sim.map.floor_h(mid.x, mid.y))
	m.set_instance_shader_parameter("arc", Vector4(R, deg_to_rad(face), span / U.UNITS_PER_M * 0.55 / R, k))
	m.set_instance_shader_parameter("form", Vector4(0.95, 1.25, float(i) * 2.0, 1.6))
	_wave_paint(m, S)

func _wave_paint(m: MeshInstance3D, S: Dictionary) -> void:
	var t := FxShapes.tones(S)
	m.set_instance_shader_parameter("deep", t[0])
	m.set_instance_shader_parameter("body", t[1])
	m.set_instance_shader_parameter("lite", t[2])

func _regen(el: int, S: Dictionary, st: Dictionary, t: Dictionary, lk: String) -> bool:
	var x: float = t.get("x", 0.0)
	var y: float = t.get("y", 0.0)
	var now: float = fx.time
	var k: float = t.get("k", 1.0)
	if lk == "rock":               # Geroellhalde
		var r: float = float(t["r"]) / U.UNITS_PER_M
		var p := _at(x, y, t.get("h", 0.0)) + Vector3(0, r * 1.1 * k, 0)
		_put(_one(st, "b", "boulder", S), p, Basis(Vector3(0.7, 0.2, 0.6).normalized(), float(t.get("spin", 0.0)) + p.x * 2.5), _size(r * 2.4 * maxf(k, 0.05)))
		return true
	if lk == "dots":               # the hail stones, sickles and stars on their way down
		var P: Array = t.get("show", [])
		var name := "shard" if el == 1 else ("sword" if el == -1 else ("crescent" if el == 3 else "star"))
		var size := 1.5 if el == 1 else (1.9 if el == -1 else (1.1 if el == 3 else 0.6))
		for i in mini(P.size(), 40):
			var q: Vector3 = P[i]
			var p := _at(q.x, q.y, q.z)
			var b := Basis(Vector3.BACK, -PI * 0.5) if el == -1 or el == 1 else Basis(Vector3.UP, now * 16.0 + i)
			_put(_one(st, "d%d" % i, name, S), p, b, _size(size))
		_hide(st, "d", mini(P.size(), 40))
		return true
	if lk != "shot":
		return false
	var p := _at(x, y, t.get("h", 18.0))
	match el:
		2:             # Sturmwolke: a dark, heavy cloud that carries its lightning inside
			_cloud(st, p, 1.0 + 0.0 * k)
			if _beat(st, "flick", 0.35):
				fx.bolt(p + Vector3(randf_range(-0.9, 0.9), -0.1, randf_range(-0.3, 0.3)), p + Vector3(randf_range(-0.9, 0.9), -0.55, 0.3), S["body"], 1.6, 0.07, 0.2, 0.12)
		0:             # Feuerstern: a burning rock from the sky
			_put(_one(st, "b", "boulder", S, [Color(0.2, 0.03, 0.0), Color(0.6, 0.14, 0.02), Color(1.0, 0.5, 0.1)]), p, Basis(Vector3(1, 0.4, 0.2).normalized(), now * 5.0), _size(1.25))
			for i in 4:
				var a := now * 9.0 + i * 1.6
				_put(_one(st, "o%d" % i, "tongue", S), p + Vector3(cos(a) * 0.45, 0.45 + 0.25 * i, sin(a) * 0.45), along(Vector3(0, 1, 0)), _size(0.9 - 0.12 * i))
			if _beat(st, "smoke", 0.07):
				_dust(p + Vector3(0, 0.8, 0), Color(0.12, 0.07, 0.05, 0.6), 1.0, 0.8)
		6:             # Neumond: a black moon with shards of the dark about it
			_put(_one(st, "b", "boulder", S, [Color(0.01, 0.0, 0.03), Color(0.07, 0.02, 0.14), Color(0.45, 0.2, 0.75)]), p, Basis(Vector3.UP, now * 0.7), _size(1.7))
			for i in 5:
				var a := now * 2.4 + i * TAU / 5.0
				_put(_one(st, "o%d" % i, "claw", S), p + Vector3(cos(a) * 1.35, sin(a * 1.5) * 0.25, sin(a) * 1.35), Basis(Vector3.UP, -a - PI * 0.5), _size(0.7))
		-1:            # falling swords
			_put(_one(st, "b", "sword", S), p, Basis(Vector3.BACK, -PI * 0.5), _size(1.9))
		1:
			_put(_one(st, "b", "shard", S), p, Basis(Vector3.BACK, -PI * 0.5), Vector3(0.6, 0.5, 0.5))
		4:
			_put(_one(st, "b", "boulder", S), p, Basis(Vector3(1, 1, 0).normalized(), now * 7.0), _size(0.55 * float(t.get("s", 1.0))))
		5:
			_put(_one(st, "b", "star", S), p, Basis(Vector3.RIGHT, 0.7) * Basis(Vector3.UP, now * 8.0), _size(0.55))
		_:
			return false
	return true

func _cloud(st: Dictionary, at: Vector3, size: float) -> void:
	var now: float = fx.time
	var spots := [Vector3(0, 0, 0), Vector3(-0.75, -0.08, 0.1), Vector3(0.78, -0.05, -0.05), Vector3(-0.3, 0.3, -0.1), Vector3(0.36, 0.34, 0.05),
		Vector3(-1.25, -0.22, -0.05), Vector3(1.3, -0.2, 0.08), Vector3(0.1, -0.12, 0.45)]
	for i in spots.size() * 3:
		var spot: Vector3 = spots[i % spots.size()]
		var light: bool = spot.y > 0.1
		var m := _own(st, "c%d" % i, func(): return sh.puff(fx.tex["puff"], Color(0.66, 0.7, 0.84, 1.0) if light else Color(0.2, 0.22, 0.36, 1.0)))
		var j := i / spots.size()
		m.position = at + spot * size + Vector3(sin(now * 1.3 + i), cos(now * 1.7 + i * 2.0) * 0.5 + j * 0.02, j * 0.12) * 0.11
		m.scale = _size((1.9 - 0.1 * (i % spots.size()) - 0.2 * j) * size)

func _wirbel(el: int, S: Dictionary, st: Dictionary, t: Dictionary, lk: String) -> bool:
	var x: float = t.get("x", 0.0)
	var y: float = t.get("y", 0.0)
	var now: float = fx.time
	var k := 1.0
	if t.has("dur") and t.has("age"):
		k = clampf(minf(float(t["age"]) / 0.25, (float(t["dur"]) - float(t["age"])) / 0.3), 0.0, 1.0)
	if el == 0 and lk == "shot":        # Feuerteufel: a whirl of flames, narrow at the foot, wide above
		var r: float = float(t.get("rr", 24.0)) / U.UNITS_PER_M
		var foot := _at(x, y, 0.0)
		for i in 30:
			var u := i / 29.0
			var a := now * (13.0 - 5.0 * u) + i * 2.4
			var rr := r * (0.1 + 0.6 * u) * k
			_put(_one(st, "f%d" % i, "tongue", S), foot + Vector3(cos(a) * rr, 0.1 + u * 1.9, sin(a) * rr), along(Vector3(sin(a), 0.35, -cos(a))), _size((0.55 + 0.45 * u) * k))
		if _beat(st, "smoke", 0.1):
			_dust(foot + Vector3(0, 2.0, 0), Color(0.14, 0.07, 0.04, 0.5), 0.9, 0.7)
		return true
	if lk == "rock":               # Felsenmonde: real boulders
		var r: float = float(t["r"]) / U.UNITS_PER_M
		var p := _at(x, y, t.get("h", 0.0)) + Vector3(0, r * 1.2, 0)
		_put(_one(st, "b", "boulder", S), p, Basis(Vector3(0.6, 1.0, 0.2).normalized(), float(t.get("spin", 0.0)) + now * 2.0), _size(maxf(0.6, r * 3.2) * maxf(float(t.get("k", 1.0)), 0.05)))
		return true
	if lk == "spokes":
		var reach: float = float(t.get("len", 0.0)) / U.UNITS_PER_M
		var rot: float = t.get("rot", 0.0)
		var h: float = t.get("sh", 12.0)
		match el:
			-1:       # Klingenkreisel: swords that whirl
				var arms: int = t.get("arms", 8)
				for i in arms:
					var a := rot + i * 360.0 / arms
					var p := _at(x + U.ldx(reach * U.UNITS_PER_M * 0.66, a), y + U.ldy(reach * U.UNITS_PER_M * 0.66, a), h)
					_put(_one(st, "w%d" % i, "sword", S), p, yaw(a + 68.0), _size(clampf(reach * 0.75, 0.3, 1.3) * k))
				_hide(st, "w", arms)
			1:        # Splitterrose: a great rose that turns itself open
				var at := _at(x, y, h)
				var open := clampf(float(t.get("age", 0.0)) / 1.2, 0.0, 1.0)
				_flower(st, "o", S, at, open * 0.9, maxf(0.3, reach * 1.6) * k, deg_to_rad(rot))
				_flower(st, "m", S, at + Vector3(0, 0.1, 0), open * 0.55, maxf(0.25, reach * 1.1) * k, deg_to_rad(rot) + 0.52)
				_flower(st, "i", S, at + Vector3(0, 0.2, 0), open * 0.2, maxf(0.2, reach * 0.65) * k, -deg_to_rad(rot))
				var list: Array = t.get("shards", [])
				var n := 0
				for q in list:
					if n >= 24 or not (q is Dictionary) or not q.has("x"):
						continue
					_put(_one(st, "s%d" % n, "petal", S), _at(q["x"], q["y"], h), Basis(Vector3.UP, now * 14.0 + n), _size(0.45))
					n += 1
				_hide(st, "s", n)
			2:        # Dynamo: two copper rings that spin like a machine and throw sparks
				var at := _at(x, y, h)
				for i in 2:
					var a := deg_to_rad(rot) + i * PI
					var end := at + Vector3(cos(a), 0, -sin(a)) * reach * 0.85
					var ring := _one(st, "g%d" % i, "ring_handle", S, [Color(0.18, 0.07, 0.02), Color(0.72, 0.38, 0.14), Color(1.0, 0.75, 0.4)])
					_put(ring, end, Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, now * 18.0), _size(1.25 * k))
					_put(_one(st, "k%d" % i, "knot", S), end, Basis(Vector3(1, 1, 1).normalized(), now * 11.0), _size(0.42 * k))
					for j in 3:
						var u := (j + 1) / 4.0
						_put(_one(st, "c%d_%d" % [i, j], "ring_handle", S, [Color(0.15, 0.06, 0.02), Color(0.55, 0.3, 0.12), Color(0.95, 0.65, 0.3)]),
							at.lerp(end, u), Basis(Vector3.UP, a) * Basis(Vector3.BACK, PI * 0.5) * Basis(Vector3.RIGHT, now * 8.0 + j), _size((0.3 + 0.06 * j) * k))
					if _beat(st, "z%d" % i, 0.09):
						fx.bolt(end, end + Vector3(randf_range(-0.7, 0.7), randf_range(-0.3, 0.5), randf_range(-0.7, 0.7)), S["body"], 1.8, 0.07, 0.22, 0.1)
			_:
				return false
		return true
	if lk == "dots":               # Sternenreigen and the like: stars that dance
		var P: Array = t.get("show", [])
		for i in mini(P.size(), 16):
			var q: Vector3 = P[i]
			_put(_one(st, "d%d" % i, "star", S), _at(q.x, q.y, q.z), Basis(Vector3.RIGHT, 0.7) * Basis(Vector3.UP, now * 5.0 + i), _size(0.45))
		_hide(st, "d", mini(P.size(), 16))
		return true
	if lk == "ring":               # Klingenwirbel: blades that sweep round her
		var rr: float = t.get("rr", 40.0)
		for i in 6:
			var a := now * 520.0 + i * 60.0
			var p := _at(x + U.ldx(rr, a), y + U.ldy(rr * float(t.get("sq", 1.0)), a), 12.0)
			_put(_one(st, "w%d" % i, "crescent" if i % 2 else "blade", S), p, yaw(a + 90.0), _size(0.6 if i % 2 else 0.75))
		return true
	if el == 6 and lk == "field":  # Gravitationsbrunnen: a black core, stones that circle it
		var r: float = float(t["r"]) / U.UNITS_PER_M
		var c := _at(x, y, 24.0)
		_put(_one(st, "b", "boulder", S, [Color(0.0, 0.0, 0.01), Color(0.04, 0.01, 0.09), Color(0.4, 0.15, 0.7)]), c, Basis(Vector3(0.2, 1, 0.1).normalized(), now * 3.0), _size(0.75 * k))
		for i in 7:
			var u := fposmod(now * 0.55 + i / 7.0, 1.0)
			var a := now * 2.0 + i * 0.9 + u * 5.0
			var rr := r * (1.0 - u) * 0.9 + 0.25
			_put(_one(st, "r%d" % i, "rock", S), c + Vector3(cos(a) * rr, -0.35 + u * 0.3, sin(a) * rr), Basis(Vector3.UP, a * 3.0), _size(0.26 * (1.0 - u * 0.6) * k))
		return false               # its ground light stays
	return false

func _nova(el: int, S: Dictionary, st: Dictionary, t: Dictionary, lk: String) -> bool:
	var x: float = t.get("x", 0.0)
	var y: float = t.get("y", 0.0)
	var now: float = fx.time
	var k: float = float(t.get("fade", 1.0))
	if t.has("dur") and t.has("age"):
		k *= clampf((float(t["dur"]) - float(t["age"])) / 0.25, 0.0, 1.0)
	if lk == "spokes":             # Feuerrad: flames that turn about each other in four soft swirls
		var reach: float = t.get("len", 0.0)
		var rot: float = t.get("rot", 0.0)
		var n := 0
		for arm in 4:
			for j in 11:
				var u := j / 10.0
				var a := rot + arm * 90.0 - u * 105.0 + sin(now * 5.0 + j) * 4.0
				var rr := lerpf(20.0, reach, u)
				var p := _at(x + U.ldx(rr, a), y + U.ldy(rr, a), float(t.get("sh", 8.0)) + sin(now * 8.0 + j * 1.3 + arm) * 4.0)
				_put(_one(st, "f%d" % n, "tongue", S), p, yaw(a - 90.0) * Basis(Vector3.BACK, 0.35), _size((1.2 - 0.55 * u) * k))
				n += 1
		return true
	if el == 3 and lk == "ring":   # Karussell: the wind itself turns in three storeys and pushes outwards
		var rr: float = float(t.get("rr", 40.0)) / U.UNITS_PER_M
		var n := 0
		for tier in 3:
			var tr := rr * (0.55 + 0.22 * tier)
			var spin := now * (9.0 - 2.0 * tier) * (-1.0 if tier == 1 else 1.0)
			var many := 4 + tier * 2
			for i in many:
				var a := spin + i * TAU / many
				var p := _at(x, y, 6.0) + Vector3(cos(a) * tr, 0.2 * tier + sin(now * 4.0 + i) * 0.06, sin(a) * tr)
				_put(_one(st, "w%d" % n, "crescent", S), p, Basis(Vector3.UP, -a), _size(maxf(0.8, tr * 0.55) * maxf(k, 0.05)))
				n += 1
		if _beat(st, "dust", 0.06):
			var a := now * 9.0
			for i in 3:
				var b := a + i * TAU / 3.0
				_dust(_at(x, y, 3.0) + Vector3(cos(b), 0, sin(b)) * rr * 0.9, Color(0.78, 0.82, 0.76, 0.42), 1.3, 0.55)
		return true
	if el == 2 and lk == "ring":   # Blitzkaefig: bars of jagged lightning stand round her, not a circle of lines
		var rr: float = t.get("rr", 40.0)
		var sq: float = t.get("sq", 1.0)
		var many := clampi(int(rr / 9.0), 8, 22)
		for i in many:
			var a := now * 46.0 + i * 360.0 / many
			var foot := _at(x + U.ldx(rr, a), y + U.ldy(rr, a) * sq, 20.0)
			var flick := 0.8 + 0.2 * sin(now * 31.0 + i * 2.7)
			_put(_one(st, "w%d" % i, "zig", S), foot, yaw(a + (90.0 if i % 2 else 70.0)) * Basis(Vector3.BACK, PI * 0.5), _size(1.25 * flick * maxf(k, 0.05)))
		_hide(st, "w", many)
		return true
	if el == -1 and lk == "ring":  # Klingenkranz
		var rr: float = t.get("rr", 40.0)
		for i in 10:
			var a := now * 300.0 + i * 36.0
			_put(_one(st, "w%d" % i, "sword", S), _at(x + U.ldx(rr, a), y + U.ldy(rr, a), 14.0), yaw(a + 90.0), _size(0.75 * maxf(k, 0.05)))
		return true
	if lk == "dots":
		var P: Array = t.get("show", [])
		var name := "claw" if el == 6 else "star"
		for i in mini(P.size(), 24):
			var q: Vector3 = P[i]
			var p := _at(q.x, q.y, q.z)
			var toward := _at(sim.hero.x, sim.hero.y, q.z) - p
			var b := along(toward) * Basis(Vector3.RIGHT, now * 8.0) if el == 6 else Basis(Vector3.RIGHT, 0.7) * Basis(Vector3.UP, now * 4.0 + i)
			_put(_one(st, "d%d" % i, name, S), p, b, _size(0.45))
		_hide(st, "d", mini(P.size(), 24))
		return true
	return false

## The waves of Welle: a body of its element that rolls over the ground and tips over.
func _welle(el: int, S: Dictionary, st: Dictionary, t: Dictionary, lk: String) -> bool:
	if el == 6 and lk == "shot":   # Geisterritt: every warrior is a knight on a galloping horse
		var p := _at(t["x"], t["y"], 0.0)
		var f := _heading(st, p, t.get("dir", 270.0))
		var n := _one(st, "b", "horseman", S, [Color(0.05, 0.02, 0.12), Color(0.32, 0.16, 0.56), Color(0.85, 0.66, 1.0)])
		var k0 := clampf(float(t.get("s", 0.8)) / 0.8, 0.0, 1.0)
		_put(n, p + Vector3(0, absf(sin(fx.time * 11.0 + float(t["id"]))) * 0.16, 0), along(Vector3(f.x, 0, f.z)), _size(1.2 * k0))
		FxShapes.gallop(n, fx.time * 14.0 + float(t["id"]), 0.75)
		if _beat(st, "mist", 0.07):
			_dust(p - f * 0.5 + Vector3(0, 0.2, 0), Color(0.16, 0.07, 0.3, 0.55), 0.8, 0.6)
		return true
	if lk == "rock":               # Lawine: the boulders it brings down
		var r: float = float(t["r"]) / U.UNITS_PER_M
		var p := _at(t["x"], t["y"], t.get("h", 0.0)) + Vector3(0, r, 0)
		_put(_one(st, "b", "boulder", S, [Color(0.1, 0.07, 0.04), Color(0.4, 0.3, 0.19), Color(0.75, 0.62, 0.42)]), p,
			Basis(Vector3(1, 0.2, 0.3).normalized(), (p.x + p.z) * 3.0 + float(t["id"])), _size(r * 2.5))
		if _beat(st, "trail", 0.08):
			_dust(_at(t["x"], t["y"], 2.0), Color(0.5, 0.4, 0.28, 0.45), 0.6, 0.4)
		return true
	if lk != "front":
		return false
	var x: float = t.get("x", 0.0)
	var y: float = t.get("y", 0.0)
	var dir: float = t["dir"]
	var span: float = t["span"]
	var rw: float = t["rw"]
	var k: float = t.get("k", 1.0)
	var now: float = fx.time
	var frozen: bool = t.get("frozen", false)
	if el == 2:                    # Donnerschritt: only a moment after each jump
		k *= clampf(1.0 - float(t.get("since", 0.0)) / 0.4, 0.0, 1.0)
	var fronts: Array = []
	if not t.get("bare", false) and t.get("wall", true):
		fronts.append(rw)
	if float(t.get("r2", 0.0)) > 0.0:
		fronts.append(float(t["r2"]))
	for i in 2:
		var m := _own(st, "w%d" % i, func(): return sh.wave_node(fx.tex["noise"])) as MeshInstance3D
		if i >= fronts.size() or k <= 0.0 or float(fronts[i]) < 10.0 or el == 4 or el == 6:
			m.visible = false
			continue
		var R: float = float(fronts[i]) / U.UNITS_PER_M
		m.position = _at(x, y, 0.0)
		var tall := 1.05 if el != 5 else 0.75
		if frozen:
			tall = 0.35
		m.set_instance_shader_parameter("arc", Vector4(R, deg_to_rad(dir), deg_to_rad(span), k * (1.0 if i == 0 else 0.7)))
		m.set_instance_shader_parameter("form", Vector4(tall * (1.0 if i == 0 else 0.7), 0.9, float(t["id"]), 0.0 if frozen else 1.0))
		_wave_paint(m, S)
		if el == -1:             # steel blue water, not a white cloud
			m.set_instance_shader_parameter("deep", Color(0.04, 0.09, 0.2))
			m.set_instance_shader_parameter("body", Color(0.16, 0.36, 0.62))
			m.set_instance_shader_parameter("lite", Color(0.66, 0.82, 0.95))
	if fronts.is_empty() or k <= 0.05:
		_hide(st, "g", 0)
		return true
	# what rides on the wave
	var front: float = fronts[0]
	var count := 0
	if frozen:             # Erstarrte Woge: a row of ice that stands
		count = clampi(int(front * deg_to_rad(span) * 2.0 / 22.0), 6, 30)
		for i in count:
			var a := dir - span + (i + 0.5) * span * 2.0 / count
			_put(_one(st, "g%d" % i, "crystal", S), _at(x + U.ldx(front, a), y + U.ldy(front, a), 0.0), yaw(a), _size((0.55 + 0.25 * absf(sin(i * 3.3))) * k))
	elif el == 0 or el == 2:
		count = 9
		for i in count:
			var a := dir - span + (i + 0.5) * span * 2.0 / count
			var p := _at(x + U.ldx(front, a), y + U.ldy(front, a), 26.0 + sin(now * 13.0 + i * 2.0) * 6.0)
			_put(_one(st, "g%d" % i, "tongue" if el == 0 else "zig", S), p, along(Vector3(0, 1, 0)) if el == 0 else yaw(a), _size(0.55 * k))
	_hide(st, "g", count)
	if _beat(st, "spray", 0.08):
		var a := dir + randf_range(-span, span)
		sh.debris(S, _at(x + U.ldx(front, a), y + U.ldy(front, a), 22.0), 3, 2.0, 0.16)
	return true

## The creatures of Beschwoerung: real beasts instead of lights.
func _wesen(el: int, S: Dictionary, st: Dictionary, t: Dictionary, lk: String) -> bool:
	var now: float = fx.time
	if t.has("pic"):
		if lk != "dots":
			return false
		var P: Array = t.get("show", [])
		if el == 1 or el == 6:        # the pack and the flock are drawn from the creature itself
			return true
		if el == 0 or el == 5:        # the toad's spit and the crane's feathers
			var name := "tongue" if el == 0 else "petal"
			for i in mini(P.size(), 16):
				var q: Vector3 = P[i]
				_put(_one(st, "d%d" % i, name, S), _at(q.x, q.y, q.z), Basis(Vector3.UP, now * 9.0 + i), _size(0.34))
			_hide(st, "d", mini(P.size(), 16))
			return true
		return false
	var x: float = t.get("x", 0.0)
	var y: float = t.get("y", 0.0)
	var a: float = clampf(float(t.get("s", 1.0)) / (1.4 if el < 0 else (1.0 if el == 5 else 0.75)), 0.0, 1.0)
	var face := 0.0 if float(t.get("face", 1.0)) > 0.0 else 180.0
	match el:
		0:            # Lavakroete
			var hop: float = t.get("hz", 0.0)
			var n := _one(st, "b", "toad", S, [Color(0.09, 0.03, 0.02), Color(0.36, 0.13, 0.05), Color(1.0, 0.45, 0.08)])
			var squash := 1.0 + sin(now * 3.0) * 0.04
			_put(n, _at(x, y, hop), yaw(face - 28.0 if face == 0.0 else face + 28.0), Vector3(1.9, 1.9 * squash, 1.9) * a)
		1:            # Winterwoelfe
			var wolves: Array = t.get("wolves", [])
			for i in wolves.size():
				var w: Dictionary = wolves[i]
				var n := _one(st, "w%d" % i, "wolf", S, [Color(0.07, 0.12, 0.26), Color(0.26, 0.4, 0.62), Color(0.8, 0.92, 1.0)])
				var p := _at(w["x"], w["y"], 0.0)
				var key := "p%d" % i
				var prev: Vector3 = st.get(key, p)
				st[key] = p
				var run := prev.distance_to(p) > 0.004
				var heading: float = st.get("h%d" % i, face)
				if run:
					heading = rad_to_deg(atan2(-(p.z - prev.z), p.x - prev.x))
					st["h%d" % i] = heading
				var apart := Vector3(cos(i * 2.1), 0, sin(i * 2.1)) * 1.7       # so the three read as three
				_put(n, p + apart, yaw(heading), _size(1.45 * a))
				FxShapes.gallop(n, now * 15.0 + i * 2.0 if run else 0.0, 0.7 if run else 0.0)
		2:            # Donnerluchs
			var n := _one(st, "b", "wolf", S, [Color(0.16, 0.1, 0.02), Color(0.86, 0.66, 0.16), Color(1.0, 0.95, 0.55)])
			_put(n, _at(x, y, 0.0), yaw(face), Vector3(1.55, 1.5, 1.7) * a)
			FxShapes.gallop(n, now * 12.0, 0.25)
			if _beat(st, "zap", 0.16):
				var p := _at(x, y, 20.0)
				fx.bolt(p, p + Vector3(randf_range(-0.6, 0.6), randf_range(-0.3, 0.4), randf_range(-0.6, 0.6)), S["body"], 1.6, 0.06, 0.16, 0.1)
		3:            # Sturmfalke
			var n := _one(st, "b", "bird", S, [Color(0.08, 0.2, 0.18), Color(0.3, 0.62, 0.52), Color(0.85, 1.0, 0.95)])
			var p := _at(x, y, t.get("fz", 60.0))
			var f := _heading(st, p, face)
			_put(n, p, along(f), _size(2.1 * a))
			var dive := int(t.get("st", 0)) == 1
			FxShapes.flap(n, -0.9 if dive else sin(now * 9.0) * 0.6)
		4:            # Sandwurm: the body in segments, only while it is up
			var P: Array = st.get("trail", [])
			if int(t.get("st", 0)) != 2:
				for i in 6:
					if st["nodes"].has("s%d" % i):
						(st["nodes"]["s%d" % i] as Node3D).visible = false
				st["trail"] = []
				return true
			var u := clampf(float(t.get("t", 0.0)) / 0.55, 0.0, 1.0)
			for i in 7:
				var ui := clampf(u - i * 0.09, 0.0, 1.0)
				var p := _at(x + (i - 3) * 9.0 * (1.0 if face == 0.0 else -1.0), y, 0.0) + Vector3(0, sin(ui * PI) * (1.9 - i * 0.12) - 0.2, 0)
				_put(_one(st, "s%d" % i, "boulder", S), p, Basis(Vector3.UP, i * 1.7), _size((0.85 - i * 0.07) * a))
			var head := _at(x - 27.0 * (1.0 if face == 0.0 else -1.0), y, 0.0) + Vector3(0, sin(u * PI) * 1.9, 0)
			var maw := _one(st, "m", "maw", S)
			_put(maw, head, yaw(face + 180.0) * Basis(Vector3.BACK, 0.9 - u * 1.8), _size(0.9 * a))
			FxShapes.gape(maw, 1.0 - u)
		5:            # Lichtkranich
			var n := _one(st, "b", "bird", S, [Color(0.3, 0.2, 0.07), Color(0.62, 0.52, 0.3), Color(0.86, 0.82, 0.68)])
			_put(n, _at(x, y, t.get("h", 26.0)), yaw(face), Vector3(1.25, 1.0, 1.5) * a)
			FxShapes.flap(n, sin(now * 4.5) * 0.55)
		6:            # Nachtraben
			var birds: Array = t.get("birds", [])
			for i in mini(birds.size(), 6):          # six that can be told apart, not a clot of wings
				var b: Dictionary = birds[i]
				var n := _one(st, "r%d" % i, "bird", S, [Color(0.01, 0.0, 0.03), Color(0.09, 0.06, 0.16), Color(0.72, 0.5, 1.0)])
				var apart := Vector3(cos(i * 2.4 + now * 1.7), 0.25 * sin(i * 1.3 + now * 3.0), sin(i * 2.4 + now * 1.7)) * (1.6 + 0.55 * (i % 3))
				var p := _at(b["x"], b["y"], b["z"]) + apart
				var key := "p%d" % i
				var prev: Vector3 = st.get(key, p - Vector3.RIGHT)
				st[key] = p
				var d := p - prev
				_put(n, p, along(Vector3(d.x, 0, d.z)) if d.length() > 0.005 else yaw(float(b["a"])), _size(1.3 * a))
				FxShapes.flap(n, sin(now * 17.0 + i * 2.0) * 0.8)
		_:            # Eisenwaechter: an armed guard of steel
			var n := _one(st, "b", "guard", S)
			var swing: float = t.get("swing", -1.0)
			var cut := 0.0 if swing < 0.0 else sin(clampf(swing / 0.35, 0.0, 1.0) * PI)
			_put(n, _at(x, y, 0.0), yaw(face - cut * 80.0), _size(1.7 * a))
	return true

func _aura_things(el: int, S: Dictionary, st: Dictionary, t: Dictionary, lk: String) -> bool:
	var now: float = fx.time
	if lk == "rock":               # Grenzsteine: hewn standing stones with a sign, rolling round her
		var r: float = float(t["r"]) / U.UNITS_PER_M
		var p := _at(t["x"], t["y"], t.get("h", 0.0)) + Vector3(0, r * 1.2, 0)
		var d := _heading(st, p, 0.0)
		_put(_one(st, "b", "boulder", S), p, along(Vector3(d.x, 0, d.z)) * Basis(Vector3.BACK, -now * 6.0 - float(t.get("spin", 0.0))), _size(r * 2.8))
		if _beat(st, "trail", 0.12):
			_dust(_at(t["x"], t["y"], 2.0), Color(0.42, 0.36, 0.28, 0.4), 0.5, 0.4)
		return true
	if el == 3 and lk == "field":  # Windspiel: little whirlwinds of turning blades of air, not lights
		var k: float = maxf(0.05, t.get("k", 1.0))
		for i in 3:
			var p := _at(t["x"], t["y"], 6.0 + i * 11.0)
			_put(_one(st, "c%d" % i, "crescent", S), p, Basis(Vector3.UP, -now * (11.0 - i * 2.0) + i * 2.1), _size((0.6 + 0.32 * i) * k))
		if _beat(st, "trail", 0.12):
			_dust(_at(t["x"], t["y"], 3.0), Color(0.8, 0.86, 0.8, 0.35), 0.5, 0.4)
		return true
	if el == 5 and lk == "shot":   # Himmelsauge: an eye that looks on her enemies
		var p := _at(t["x"], t["y"], t.get("h", 62.0)) + Vector3(0, sin(now * 2.0) * 0.07, 0)
		var blink := 1.0 if fposmod(now, 3.4) > 0.16 else 0.15
		_put(_one(st, "b", "eye", S, [Color(0.07, 0.04, 0.02), Color(0.66, 0.48, 0.14), Color(0.93, 0.9, 0.8)]), p,
			Basis(Vector3.RIGHT, 0.75), Vector3(1.15, 1.15, 1.15 * blink))
		return true
	return false

func _schritt(el: int, S: Dictionary, st: Dictionary, t: Dictionary, lk: String) -> bool:
	if lk == "rock":               # Felskugel
		var r: float = float(t["r"]) / U.UNITS_PER_M
		var p := _at(t["x"], t["y"], t.get("h", 0.0)) + Vector3(0, r, 0)
		_put(_one(st, "b", "boulder", S), p, Basis(Vector3(1, 0, 0.3).normalized(), (p.x + p.z) * 3.0), _size(r * 2.4))
		return true
	return false

# ---------------------------------------------------------------- what reactions leave, and the staff's shots

const GHOST := [Color(0.05, 0.0, 0.1), Color(0.34, 0.18, 0.56), Color(0.86, 0.72, 1.0)]
const NIGHT := [Color(0.0, 0.0, 0.01), Color(0.05, 0.01, 0.1), Color(0.62, 0.34, 0.95)]
const ROCKS := [Color(0.06, 0.04, 0.02), Color(0.27, 0.19, 0.11), Color(0.55, 0.42, 0.24)]
const LAVA := [Color(0.04, 0.015, 0.01), Color(0.16, 0.06, 0.04), Color(1.0, 0.45, 0.08)]

## A cloud of soft puffs under one key: n of them round `at`, turning, `rad` metres wide.
func _billow(st: Dictionary, key: String, at: Vector3, n: int, rad: float, size: float, col: Color, turn: float) -> void:
	for i in n:
		var a := turn + i * TAU / n * 1.618 * 2.0
		var out := rad * sqrt((i + 0.5) / n)
		var m := _own(st, key + str(i), func(): return sh.puff(fx.tex["puff"], col))
		m.position = at + Vector3(cos(a) * out, 0.12 * sin(fx.time * 1.7 + i * 2.0), sin(a) * out * 0.8)
		m.scale = _size(size * (0.75 + 0.25 * sin(i * 2.7 + fx.time)))

## Each reaction leaves a thing that is seen for what it is. True: the shared picture of light is not shown.
func _reaction_thing(el: int, S: Dictionary, st: Dictionary, t: Dictionary) -> bool:
	var what: String = t.get("rx", "")
	var now: float = fx.time
	var x: float = t.get("x", 0.0)
	var y: float = t.get("y", 0.0)
	var k: float = clampf(float(t.get("k", 1.0)), 0.05, 1.0)
	var r: float = float(t.get("r", t.get("rr", 30.0))) / U.UNITS_PER_M
	var id := float(t["id"])
	match what:
		"steam":      # a heap of white vapour that rolls
			_billow(st, "p", _at(x, y, 26.0), 13, r * 0.85, 1.5 * k, Color(0.88, 0.91, 0.95, 0.5), now * 0.5 + id)
			return true
		"magma":      # plates of black crust afloat on the glow, flames between them
			for i in 9:
				var a := i * 2.4 + id
				var rr := r * sqrt((i + 0.5) / 9.0) * 0.86
				var bob := 0.03 * sin(now * 3.0 + i * 1.7)
				_put(_one(st, "c%d" % i, "rock", S, LAVA), _at(x, y, 1.0) + Vector3(cos(a) * rr, bob, sin(a) * rr), Basis(Vector3.UP, a), Vector3(0.62, 0.24, 0.62) * k)
			for i in 6:
				var a := i * 1.9 + 0.7
				var rr := r * sqrt((i + 0.5) / 6.0) * 0.7
				var lick := absf(sin(now * 4.0 + i * 2.2))
				_put(_one(st, "f%d" % i, "tongue", S), _at(x, y, 4.0) + Vector3(cos(a) * rr, lick * 0.16, sin(a) * rr), along(Vector3(0.1, 1, 0.05)), _size((0.3 + 0.55 * lick) * k))
			return false
		"spook":      # pale figures rise and circle
			for i in 5:
				var a := now * 1.3 + i * TAU / 5.0
				var up := 0.35 + 0.22 * sin(now * 2.6 + i * 2.0)
				var p := _at(x, y, 0.0) + Vector3(cos(a) * r * 0.7, up, sin(a) * r * 0.7)
				_put(_one(st, "c%d" % i, "ghost", S, GHOST), p, along(Vector3(-sin(a), 0, cos(a))), _size(1.65 * k))
			return false
		"grave":      # slabs of earth close over the ground like jaws
			var shut := clampf(float(t.get("k", 1.0)), 0.0, 1.0)
			for i in 10:
				var a := i * TAU / 10.0
				var rr := r * (0.35 + 0.6 * shut)
				var lean := Basis(Vector3.UP, -a) * Basis(Vector3.BACK, 0.75 * (1.0 - shut * 0.5))
				_put(_one(st, "c%d" % i, "spike", S, ROCKS), _at(x, y, 0.0) + Vector3(cos(a) * rr, -0.06, sin(a) * rr), lean, Vector3(1.5, 1.15, 1.5) * k)
			if _beat(st, "dust", 0.1):
				var a := now * 7.0
				_dust(_at(x, y, 2.0) + Vector3(cos(a), 0, sin(a)) * r * 0.5, Color(0.4, 0.3, 0.2, 0.55), 1.2, 0.6)
			return false
		"eclipse":    # a black sun over the place, its ragged corona turning
			var mid := _at(x, y, 96.0)
			_put(_one(st, "b", "orb", S, NIGHT), mid, Basis(Vector3.UP, now), _size(1.15 * k))
			for i in 12:
				var a := now * 0.9 + i * TAU / 12.0
				var out := Vector3(cos(a), sin(a), 0.0)
				_put(_one(st, "c%d" % i, "claw", S, NIGHT), mid + out * (0.72 + 0.06 * sin(now * 5.0 + i)) * k, Basis(Vector3.BACK, a), _size((0.5 + 0.14 * (i % 2)) * k))
			return false
		"wings":      # two wings of light at her back
			var hero := sim.hero
			var mid := _at(hero.x, hero.y, 30.0 + hero.jump_height) + Vector3(0, 0, -0.22)
			var beat := 0.35 + 0.3 * sin(now * 7.0)
			for side in [-1.0, 1.0]:
				for i in 3:
					var w := _one(st, "w%d%d" % [i, int(side + 1.0)], "bird_wing", S)
					var basis := Basis(Vector3.UP, side * (PI * 0.5 - 0.25)) * Basis(Vector3.BACK, PI * 0.5) * Basis(Vector3.RIGHT, -side * (beat + i * 0.33))
					_put(w, mid + Vector3(side * 0.16, -i * 0.1, -i * 0.04), basis, _size((1.35 - i * 0.28) * k))
			return false
		"shard":
			var d := yaw(float(t.get("dir", 0.0)))
			_put(_one(st, "b", "shard", S), _at(x, y, t.get("h", 14.0)), d * Basis(Vector3.RIGHT, now * 9.0), _size(0.55))
			return true
		"twist", "sandhose":      # a funnel that stands on the ground and turns
			var sand := what == "sandhose"
			var name: String = "rock" if sand else ("crystal" if el == 1 else "tongue")
			for i in 18:
				var u := i / 17.0
				var a := now * (9.0 - u * 3.0) + i * 2.4
				var rr := r * (0.18 + 0.82 * u)
				var p := _at(x, y, 3.0) + Vector3(cos(a) * rr, u * 1.9, sin(a) * rr)
				var fly := Vector3(-sin(a), 0.25, cos(a))
				_put(_one(st, "c%d" % i, name, S), p, along(fly), _size((0.32 + 0.52 * u) * k))
			var smoke := Color(0.62, 0.5, 0.3, 0.4) if sand else (Color(0.85, 0.92, 1.0, 0.3) if el == 1 else Color(0.2, 0.09, 0.05, 0.38))
			_billow(st, "p", _at(x, y, 22.0), 8, r * 0.6, 1.25 * k, smoke, now * 4.0)
			return true
		"cloud":      # a heavy thundercloud over her, sparks in its belly
			var mid := _at(x, y, float(t.get("h", 165.0)) * 0.68)
			_billow(st, "p", mid, 18, 1.6, 1.7 * k, Color(0.55, 0.6, 0.76, 0.8), now * 0.25)
			for i in 4:
				var flick := 1.0 if sin(now * 13.0 + i * 2.6) > 0.35 else 0.0
				var p := mid + Vector3(cos(i * 1.7 + floorf(now * 6.0)) * 1.1, -0.28, sin(i * 2.9 + floorf(now * 6.0)) * 0.7)
				_put(_one(st, "c%d" % i, "zig", S), p, Basis(Vector3.BACK, -PI * 0.5), _size(0.6 * flick * k))
			return true
		"crystal":    # a great cluster of rock crystal that turns slowly
			_put(_one(st, "b", "crystal", S), _at(x, y, 0.0), Basis(Vector3.UP, now * 0.8), _size(1.9 * k))
			for i in 5:
				var a := now * 1.5 + i * TAU / 5.0
				_put(_one(st, "o%d" % i, "shard", S), _at(x, y, 30.0) + Vector3(cos(a) * 0.9, 0.12 * sin(now * 3.0 + i), sin(a) * 0.9),
					along(Vector3(0, 1, 0)), _size(0.34 * k))
			return true
		"ally":       # the frost knight rides for her
			var p := _at(x, y, 0.0)
			var f := _heading(st, p, 270.0)
			var n := _one(st, "b", "horseman", S, [Color(0.05, 0.14, 0.26), Color(0.32, 0.62, 0.84), Color(0.92, 0.99, 1.0)])
			_put(n, p, along(Vector3(f.x, 0, f.z)), _size(1.15 * k))
			FxShapes.gallop(n, now * 11.0, 0.5)
			return true
		"pillar":     # a pillar of ice as tall as she is
			_put(_one(st, "b", "crystal", S), _at(x, y, 0.0), Basis(Vector3.UP, id * 1.7), Vector3(1.5, 2.1, 1.5) * k)
			return true
		"spark":      # a little sun that flies home to her
			_put(_one(st, "b", "star", S), _at(x, y, t.get("h", 24.0)), Basis(Vector3.RIGHT, 0.75) * Basis(Vector3.UP, now * 6.0), _size(0.42))
			return true
		"jump":       # a black flame that leaps on
			var p := _at(x, y, t.get("h", 20.0))
			var f := _heading(st, p, 0.0)
			_put(_one(st, "b", "tongue", S, NIGHT), p, along(-f), _size(0.85))
			if _beat(st, "trail", 0.05):
				_dust(p, Color(0.1, 0.02, 0.16, 0.6), 0.45, 0.4)
			return true
	return false

## The staff of the Arkanistin: a dart of crystal for her bolts, a tumbling star for what falls.
func _arcane_thing(S: Dictionary, st: Dictionary, t: Dictionary) -> bool:
	var p := _at(t["x"], t["y"], t.get("h", 20.0))
	var f := _heading(st, p, 270.0)
	var s: float = t.get("s", 1.0)
	if t.get("ar", "") == "star":
		_put(_one(st, "b", "star", S), p, Basis(Vector3.RIGHT, 0.75) * Basis(Vector3.UP, fx.time * 9.0), _size(0.95 * s))
		_put(_one(st, "h", "shard", S), p - f * 0.35, along(f), _size(0.7 * s))
		if _beat(st, "trail", 0.04):
			sh.bit("star", FxShapes.tones(S), p - f * 0.5, Basis(Vector3.RIGHT, 0.75), _size(0.2 * s), 0.3)
		return true
	_put(_one(st, "b", "shard", S), p, along(f) * Basis(Vector3.RIGHT, fx.time * 12.0), Vector3(0.62, 0.55, 0.55))
	for i in 2:
		var a := fx.time * 14.0 + i * PI
		var side := along(f) * Vector3(0.0, cos(a), sin(a))
		_put(_one(st, "o%d" % i, "crescent", S), p - f * 0.28 + side * 0.13, along(f), _size(0.24))
	if _beat(st, "trail", 0.05):
		sh.bit("shard", FxShapes.tones(S), p - f * 0.4, along(f), _size(0.18), 0.2)
	return true

# ---------------------------------------------------------------- shields and companions

var _guard_state := {"nodes": {}, "own": {}}
var _pet_state := {"nodes": {}, "own": {}}

## Schild: pieces of its matter circle her while it holds, fewer the weaker it is. f: the form or null.
func shield(f) -> void:
	for n in _guard_state["nodes"].values():
		(n as Node3D).visible = false
	if f == null or not fx.mine() or f.cur <= 0.0:
		return
	if _guard_state.get("el", -9) != f.el:
		release(_guard_state)
		_guard_state["el"] = f.el
	var S: Dictionary = _look.call(f.el)
	var name: String = {0: "tongue", 1: "crystal", 2: "zig", 3: "crescent", 4: "rock", 5: "star", 6: "claw"}.get(f.el, "blade")
	var full := clampf(f.cur / maxf(1.0, f.cap), 0.0, 1.0)
	var n := 1 + int(full * 4.0)
	var hero := sim.hero
	var mid := _at(hero.x, hero.y, 22.0 + hero.jump_height)
	for i in n:
		var a := fx.time * 2.4 + i * TAU / n
		var p := mid + Vector3(cos(a) * 0.85, sin(a * 2.0) * 0.14, sin(a) * 0.85)
		var basis := Basis(Vector3.UP, -a - PI * 0.5)
		if f.el == 0:
			basis = along(Vector3(0, 1, 0))
		elif f.el == -1:
			basis = basis * Basis(Vector3.BACK, -PI * 0.5)
		_put(_one(_guard_state, "s%d" % i, name, S), p, basis, _size(0.55 if f.flash <= 0.0 else 0.72))

## Companions without a figure (Hirschgeist, Lichtfee) and the weasel of lightning, which stays a moment to be seen.
func companion(f, dt: float) -> void:
	for n in _pet_state["nodes"].values():
		(n as Node3D).visible = false
	if f == null or not fx.mine():
		return
	if _pet_state.get("el", -9) != f.el:
		release(_pet_state)
		_pet_state["el"] = f.el
	var S: Dictionary = _look.call(f.el)
	if f.el == 3 or f.el == 5:
		_beast(f.el, S, _pet_state, "b", _at(f.x, f.y, 0.0), f.hz)
	elif f.el == 0 or f.el == 1 or f.el == 6:      # Glutmotte, Schneehermelin, Schattenkatze: large enough to see
		var now: float = fx.time
		var sits: bool = f.st == FormBegleiter.SITTING
		var bob := sin(now * 7.0) * 2.0 if f.el == 0 and not sits else 0.0
		var p := _at(f.x, f.y, f.hz + bob + (10.0 if f.el == 0 else 0.0))
		var d := _heading(_pet_state, p, 0.0 if f.face > 0 else 180.0)
		var turn := along(Vector3(d.x, 0, d.z))
		if f.el == 0:
			var n := _one(_pet_state, "m", "moth", S, [Color(0.12, 0.03, 0.01), Color(0.72, 0.24, 0.04), Color(1.0, 0.68, 0.2)])
			_put(n, p, turn, _size(1.35))
			FxShapes.flap(n, sin(now * (6.0 if sits else 19.0)) * 0.85)
		elif f.el == 1:
			var hop := absf(sin(now * 11.0)) * 0.14 if f.moving else 0.0
			_put(_one(_pet_state, "h", "weasel", S, [Color(0.3, 0.4, 0.55), Color(0.84, 0.9, 0.97), Color(1.0, 1.0, 1.0)]), p + Vector3(0, hop, 0), turn, _size(1.35))
		else:
			var n := _one(_pet_state, "c", "wolf", S, [Color(0.02, 0.01, 0.05), Color(0.13, 0.08, 0.24), Color(0.74, 0.5, 1.0)])
			_put(n, p, turn, Vector3(0.85, 0.85, 0.85))
			FxShapes.gallop(n, now * 14.0 if f.moving else 0.0, 0.6 if f.moving else 0.0)
	elif f.el == 2:
		if f.show > 0.0:
			_linger = 0.55
			_linger_at = Vector2(f.zx, f.zy)
		_linger -= dt
		if _linger > 0.0:
			var p := _at(_linger_at.x, _linger_at.y, 0.0) + Vector3(0, maxf(0.0, _linger - 0.35) * 2.0, 0)
			var away := _at(_linger_at.x, _linger_at.y, 0.0) - _at(sim.hero.x, sim.hero.y, 0.0)
			_put(_one(_pet_state, "w", "weasel", S, [Color(0.25, 0.18, 0.02), Color(0.95, 0.8, 0.2), Color(1.0, 1.0, 0.75)]), p,
				along(Vector3(away.x, 0, away.z)), _size(1.5))
			if _beat(_pet_state, "zap", 0.09):
				fx.bolt(p + Vector3(0, 0.4, 0), p + Vector3(randf_range(-0.8, 0.8), randf_range(0.0, 0.8), randf_range(-0.8, 0.8)), S["body"], 1.8, 0.07, 0.2, 0.1)

# ---------------------------------------------------------------- flying pieces instead of strokes

## A piece of the element flies from a to b (where the shared picture would draw a line).
func dart(S: Dictionary, a: Vector3, b: Vector3, delay: float = 0.0) -> void:
	var name: String = {0: "tongue", 1: "shard", 3: "crescent", 4: "rock", 5: "star", 6: "claw"}.get(int(S["el"]), "blade")
	var d := b - a
	var secs := clampf(d.length() / 28.0, 0.06, 0.2)
	sh.bit(name, FxShapes.tones(S), a, along(d), _size(0.55), secs, {"v": d / secs, "delay": delay, "out": 0.02})

# ---------------------------------------------------------------- what happened

## Shows an event with bodies; true when the shared light picture must not be drawn on top.
func event(e: Dictionary, S: Dictionary) -> bool:
	var t: String = e["t"]
	var form: String = e.get("form", "")
	var el := int(e.get("el", -1))
	match t:
		"ab_burst":
			var c := _at(e["x"], e["y"], 12.0)
			var r: float = float(e["radius"]) / U.UNITS_PER_M
			sh.debris(S, c, clampi(int(r * 8.0), 8, 26), 2.0 + r, 0.22 + 0.04 * r)
			if form == "geschoss" and el == 1:
				for i in 12:
					var a := i * TAU / 12.0
					sh.bit("petal", FxShapes.tones(S), c, Basis(Vector3.UP, a), _size(0.7), 0.5,
						{"v": Vector3(cos(a), 0.6, -sin(a)) * r * 2.6, "g": -7.0, "axis": Vector3(0, 0, 1), "spin": 7.0})
				_spikes(S, e["x"], e["y"], e["radius"], 16, "crystal", 0.75)
			elif el == 0:
				for i in 4:
					_dust(c + Vector3(randf_range(-0.5, 0.5), 0.2, randf_range(-0.4, 0.4)) * r * 0.4, Color(0.13, 0.08, 0.06, 0.55), 0.5 + r * 0.4, 0.8)
		"ab_land":
			var c := _at(e["x"], e["y"], 8.0)
			sh.debris(S, c, 9, 3.0, 0.24)
			_dust(c, Color(0.42, 0.35, 0.26, 0.55), 1.2, 0.6)
		"ab_strike":
			sh.debris(S, _at(e["x"], e["y"], 14.0), 8, 3.2, 0.24)
		"ab_nova":
			_crown(S, el, e)
		"ab_drop":
			if form == "regen" and el == -1:       # the swords stay standing in the ground
				var p := _at(e["x"] + randf_range(-4.0, 4.0), e["y"] + randf_range(-3.0, 3.0), 18.0)
				var lean := Basis(Vector3.UP, randf() * TAU) * Basis(Vector3.BACK, -PI * 0.5 + randf_range(-0.3, 0.3))
				sh.bit("sword", FxShapes.tones(S), p, lean, _size(1.8), 1.8, {"out": 0.45})
				sh.debris(S, _at(e["x"], e["y"], 4.0), 3, 2.0, 0.14)
			elif form == "regen" and el == 1:
				sh.bit("crystal", FxShapes.tones(S), _at(e["x"], e["y"], 0.0), Basis(Vector3.UP, randf() * TAU), _size(0.42), 0.9, {"grow": 0.1, "out": 0.4})
			else:
				sh.debris(S, _at(e["x"], e["y"], 10.0), 4, 2.2, 0.18)
		"ab_claw":
			_claws(S, e)
			return true
		"ab_pillar":
			_pillar(S, e)
			return true
		"ab_line":
			return _line(S, e)
		"ab_rift":
			_rift(S, e)
			return true
		"ab_quake":
			var k: int = e["k"]
			var r1: float = e["r1"]
			var r0: float = e["r0"]
			var n := 9 + 4 * k
			for i in n:
				var a := (i + randf() * 0.5) * 360.0 / n
				var rr := lerpf(maxf(r0, r1 * 0.35), r1, randf_range(0.5, 0.95))
				_rise("spike", S, _at(e["x"] + U.ldx(rr, a), e["y"] + U.ldy(rr, a), 0.0), 0.6 + 0.25 * k + randf() * 0.3, 0.55, i * 0.006)
			fx.wash(e["x"], e["y"], r0, r1 * 1.04, 0.14, S["body"], 1.2, 0.22, 0.04, 0.2)
			sh.debris(S, _at(e["x"], e["y"], 10.0), 6 + 3 * k, 3.5, 0.26)
			return true
		"ab_pulse":
			var spikes: bool = e["kind"] == "spikes"
			if spikes:          # Dornenfeld: thorns of iron
				_spikes(iron(S), e["x"], e["y"], e["r"], clampi(int(float(e["r"]) / 10.0), 7, 24), "spike", 1.25)
				return true
		"ab_pierce":
			if form == "wall" and el == 4:
				_spikes(S, e["x"], e["y"], 26.0, 5, "spike", 0.7)
		"ab_cast":
			if form == "wall" and el == 1:         # Eisigel: the hedgehog of ice curls round her for a moment
				sh.bit("hedgehog", FxShapes.tones(S), _at(e["x"], e["y"], 0.0), Basis(), _size(2.1), 0.8, {"grow": 0.12, "out": 0.3})
	return false

## A body that shoots up out of the ground and sinks back.
func _rise(name: String, S: Dictionary, foot: Vector3, size: float, life: float, delay: float = 0.0) -> void:
	sh.bit(name, FxShapes.tones(S), foot, Basis(Vector3.UP, randf() * TAU) * Basis(Vector3.BACK, randf_range(-0.18, 0.18)), _size(size), life,
		{"grow": 0.09, "out": 0.22, "delay": delay})

func _spikes(S: Dictionary, x: float, y: float, r: float, n: int, name: String, size: float) -> void:
	for i in n:
		var a := randf() * 360.0
		var rr := r * sqrt(randf()) * 0.92
		_rise(name, S, _at(x + U.ldx(rr, a), y + U.ldy(rr, a), 0.0), size * randf_range(0.7, 1.3), 0.7, randf() * 0.1)

## The tones of dark iron: what has no element is shown as forged things, not as pale light.
static func iron(S: Dictionary) -> Dictionary:
	var out := S.duplicate()
	out["deep"] = Color(0.07, 0.07, 0.09)
	out["body"] = Color(0.36, 0.38, 0.45)
	out["light"] = Color(0.92, 0.9, 0.84)
	return out

## Nova: a crown of its matter springs up where the wave arrives.
func _crown(S: Dictionary, el: int, e: Dictionary) -> void:
	var r: float = e["radius"]
	var dur: float = e.get("dur", 0.2)
	var n := clampi(int(r / 7.0), 14, 40)
	var name: String = {1: "crystal", 4: "spike", 0: "tongue", 6: "claw", 5: "star", 3: "crescent", 2: "zig"}.get(el, "shard")
	for i in n:
		var a := i * 360.0 / n + randf_range(-4.0, 4.0)
		var rr := r * randf_range(0.86, 0.98)
		var foot := _at(e["x"] + U.ldx(rr, a), e["y"] + U.ldy(rr, a), 0.0 if el == 1 or el == 4 else 14.0)
		if el < 0:            # the Nova without an element: a ring of blades that drives outwards
			var out := yaw(a) * Vector3.RIGHT
			sh.bit("blade", FxShapes.tones(iron(S)), foot, yaw(a), _size(1.15), 0.55, {"delay": dur * 0.5, "v": out * 2.6, "grow": 0.08, "out": 0.2})
		elif el == 1 or el == 4:
			sh.bit(name, FxShapes.tones(S), foot, Basis(Vector3.UP, deg_to_rad(a)) * Basis(Vector3.BACK, -0.35), _size(0.62 + randf() * 0.35), 0.75,
				{"grow": 0.08, "out": 0.3, "delay": dur * 0.9})
		else:
			sh.bit(name, FxShapes.tones(S), foot, yaw(a), _size(0.5), 0.45, {"delay": dur * 0.7, "v": yaw(a) * Vector3.RIGHT * 1.8, "grow": 0.08})

## Nachtkrallen: three claws of shadow tear across.
func _claws(S: Dictionary, e: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = e["y"]
	var dir: float = e["dir"]
	var reach: float = e["reach"]
	var k: int = e["rip"]
	var side := 1.0 if k % 2 == 1 else -1.0
	var three := [Color(0.02, 0.0, 0.05), Color(0.16, 0.05, 0.3), Color(0.72, 0.45, 1.0)]
	for j in 3:
		var rr := reach * (0.42 + 0.19 * j)
		var p := _at(x + U.ldx(rr, dir), y + U.ldy(rr, dir), 22.0 - j * 3.0)
		var b := yaw(dir + side * 18.0)
		sh.bit("claw", three, p - b * Vector3(0, 0, side * 0.6), b, Vector3(1.25, 1.0, 1.9), 0.24, {"v": b * Vector3(0, 0, side) * 6.5, "delay": j * 0.025, "out": 0.12})
	sh.debris(S, _at(x + U.ldx(reach * 0.6, dir), y + U.ldy(reach * 0.6, dir), 16.0), 4, 2.0, 0.16)

## A star steps up and light falls like a curtain of silk; the Sonnenurteil with a wide one.
func _pillar(S: Dictionary, e: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = e["y"]
	var r: float = e["radius"]
	var big: bool = e.get("big", false)
	var foot := _at(x, y, 0.0)
	var rm := r / U.UNITS_PER_M
	_curtain(S, foot, rm * (0.55 if big else 0.45), 5.0 if big else 2.4, 0.9 if big else 0.5, 0.6 if big else 0.55)
	sh.bit("star", FxShapes.tones(S), foot + Vector3(0, 0.3, 0), Basis(Vector3.RIGHT, 0.6), _size(1.3 if big else 0.6), 0.6,
		{"v": Vector3(0, 2.0 if big else 1.2, 0), "spin": 7.0, "grow": 0.1})
	fx.flash(foot + Vector3(0, 1.2, 0), S["body"], 7.0, 6.0, 0.3)
	if big:
		_curtain(S, foot, rm * 0.3, 6.0, 0.8, 0.45)
		fx.bend(foot + Vector3(0, 0.6, 0), rm, 0.6, 0.26)
		fx.rig.add_trauma(0.34)
		sh.debris(S, foot + Vector3(0, 0.4, 0), 22, 4.0, 0.3)
		fx.wash(x, y, r * 0.1, r * 1.05, 0.22, S["body"], 1.0, 0.2, 0.1, 0.35)
	else:
		sh.debris(S, foot + Vector3(0, 0.3, 0), 6, 2.2, 0.18)

func _curtain(S: Dictionary, foot: Vector3, radius: float, height: float, life: float, strength: float) -> void:
	var m := sh.curtain_node(fx.tex["noise"])
	m.visible = true
	m.position = foot + Vector3(0, height * 0.5, 0)
	m.scale = Vector3(radius, height, radius)
	m.set_instance_shader_parameter("tint", S["light"])
	var tw := m.create_tween()
	tw.tween_method(func(u: float): m.set_instance_shader_parameter("state", Vector4(u, strength, 0.0, 0.0)), 0.0, 1.0, life)
	tw.tween_callback(m.queue_free)

## The strikes along a line: whip, scythe and lance are bodies; the lightning of the Blitzschneise and the Spiegelstrahl
## stay strokes (user 22.12.2026: lines are fine there).
func _line(S: Dictionary, e: Dictionary) -> bool:
	var st: String = e["style"]
	if st == "mirror":           # the one ability that may stay a line (user 22.12.2026)
		return false
	var x: float = e["x"]
	var y: float = e["y"]
	var bx: float = e["bx"]
	var by: float = e["by"]
	var dir := U.pdir(x, y, bx, by)
	var length := U.pdist(x, y, bx, by)
	var sweep: float = e.get("sweep", 0.0)
	if st == "mark":             # Blitzschneise: sparks hop along the lane that will be struck
		var many := clampi(int(length / 24.0), 5, 14)
		for i in many:
			var u := (i + 0.5) / many
			sh.bit("zig", FxShapes.tones(S), _at(lerpf(x, bx, u), lerpf(y, by, u), 6.0), Basis(Vector3.UP, randf() * TAU), _size(0.34), sweep,
				{"delay": u * sweep * 0.5, "v": Vector3(0, 1.4, 0), "g": -5.0, "spin": 9.0, "grow": 0.05})
		return true
	if st == "gash":             # ... and then bolt after bolt comes down on it and throws the ground up
		var many := clampi(int(length / 34.0), 4, 9)
		for i in many:
			var u := (i + 0.5) / many
			var foot := _at(lerpf(x, bx, u) + randf_range(-8.0, 8.0), lerpf(y, by, u) + randf_range(-8.0, 8.0), 4.0)
			var top := foot + Vector3(randf_range(-0.6, 0.6), 4.5, randf_range(-0.3, 0.3))
			fx.bolt(top, foot, S["body"], 4.0, 0.16, 0.4, 0.4)
			sh.bit("zig", FxShapes.tones(S), foot + Vector3(0, 0.4, 0), Basis(Vector3.UP, randf() * TAU) * Basis(Vector3.BACK, PI * 0.5), _size(1.0), 0.3, {"out": 0.15})
			sh.debris(S, foot, 5, 3.0, 0.2)
			_dust(foot, Color(0.3, 0.32, 0.4, 0.55), 0.9, 0.5)
		return true
	if st == "lash":
		_whip(S, x, y, dir, length, maxf(0.14, sweep))
		for i in 4:
			var u := 0.2 + i * 0.25
			var gx := lerpf(x, bx, u)
			var gy := lerpf(y, by, u)
			if sim.map.is_dry(gx, gy):
				for j in 2:
					_rise("tongue", S, _at(gx + randf_range(-9.0, 9.0), gy + randf_range(-6.0, 6.0), 2.0), 0.35, 1.0, sweep * u)
		return true
	if st == "scythe":
		var w: float = maxf(1.2, float(e["w"]) / U.UNITS_PER_M * 1.8)
		var b := yaw(dir)
		var from := _at(x + U.ldx(20.0, dir), y + U.ldy(20.0, dir), 16.0)
		var secs := maxf(0.34, sweep)
		for i in 3:
			sh.bit("claw", FxShapes.tones(S), from, b, Vector3(w, 1.0, w * 1.6) * (1.0 - i * 0.18), secs + 0.12,
				{"v": b * Vector3.RIGHT * (length / U.UNITS_PER_M / secs), "delay": i * 0.04, "out": 0.12})
		return true
	# the lance: a great spear thrusts through the whole line
	var b := yaw(dir)
	var p := _at(x + U.ldx(30.0, dir), y + U.ldy(30.0, dir), 18.0)
	var size := maxf(1.6, length / U.UNITS_PER_M * 0.45)
	var secs := 0.16
	sh.bit("lance", FxShapes.tones(S), p, b, Vector3(size, size * 0.8, size * 0.9), 0.34, {"v": b * Vector3.RIGHT * ((length / U.UNITS_PER_M - size * 0.5) / 0.34), "out": 0.12})
	for i in 7:
		var u := (i + 0.5) / 7.0
		var q := _at(lerpf(x, bx, u), lerpf(y, by, u), 18.0)
		sh.bit("crescent", FxShapes.tones(S), q, b, _size(0.55 + 0.1 * (i % 2)), 0.22, {"delay": secs * u, "swell": 3.0, "out": 0.14})
		if i % 2 == 0:
			sh.debris(S, q, 3, 2.0, 0.16)
	return true

## Flammenpeitsche: a thick lash that uncoils from her hand, cracks at its tip and is gone.
func _whip(S: Dictionary, x: float, y: float, dir: float, length: float, sweep: float) -> void:
	var rope := sh.rope()
	FxShapes.paint(rope, [Color(0.25, 0.03, 0.0), Color(0.95, 0.3, 0.03), Color(1.0, 0.75, 0.25)])
	var hand := _at(x + U.ldx(10.0, dir), y + U.ldy(10.0, dir), 30.0)
	var side := 1.0 if randf() < 0.5 else -1.0
	var draw := func(t: float) -> void:
		var pts := PackedVector3Array()
		var rad := PackedFloat32Array()
		var tone := PackedFloat32Array()
		var glow := PackedFloat32Array()
		var n := 34
		var out := clampf(t / 0.6, 0.0, 1.0)
		var fade := clampf((1.0 - t) / 0.3, 0.0, 1.0)
		for i in n:
			var u := float(i) / (n - 1)
			var reach := length * u * out
			# a wave that runs to the tip: the lash is still curled where the crack has not arrived
			var curl := sin(u * 9.0 - t * 16.0) * (42.0 * (1.0 - out * 0.8) * u + 13.0 * sin(u * 3.14159)) * side + sin(u * 3.14159) * 30.0 * (1.0 - out) * side
			var q := Vector2(x + U.ldx(reach, dir) + U.ldx(curl, dir + 90.0), y + U.ldy(reach, dir) + U.ldy(curl, dir + 90.0))
			var p := _at(q.x, q.y, lerpf(30.0, 12.0, u) + sin(u * 3.14159) * 14.0 * (1.0 - out))
			pts.append(hand if i == 0 else p)
			rad.append(lerpf(0.15, 0.03, u) * fade * (1.45 if i % 2 == 0 else 0.8))
			tone.append(lerpf(0.2, 0.85, u) + (0.18 if i % 2 == 0 else 0.0))
			glow.append(u * 0.5)
		FxShapes.tube(rope.mesh, pts, rad, tone, glow, 5)
	var tw := rope.create_tween()
	tw.tween_method(draw, 0.0, 1.0, sweep + 0.22)
	tw.tween_callback(rope.queue_free)
	_after_crack(S, _at(x + U.ldx(length, dir), y + U.ldy(length, dir), 14.0), sweep * 0.6 + 0.1)

func _after_crack(S: Dictionary, at: Vector3, delay: float) -> void:
	for i in 10:
		var a := i * TAU / 10.0
		sh.bit("tongue", FxShapes.tones(S), at, Basis(Vector3.UP, -a), _size(0.3), 0.26, {"v": Vector3(cos(a), 0.4, sin(a)) * 3.6, "delay": delay})

## Erdspalte: a crater you can follow from end to end: a dark torn floor with broken rock lifted on both sides.
func _rift(S: Dictionary, e: Dictionary) -> void:
	var x: float = e["x"]
	var y: float = e["y"]
	var bx: float = e["bx"]
	var by: float = e["by"]
	var dir := U.pdir(x, y, bx, by)
	var length := U.pdist(x, y, bx, by)
	var w: float = maxf(20.0, e["w"])
	if e["close"]:
		var n := clampi(int(length / 30.0), 4, 12)
		for i in n:
			var u := (i + 0.5) / n
			var p := _at(lerpf(x, bx, u), lerpf(y, by, u), 6.0)
			sh.debris(S, p, 5, 3.6, 0.26)
			_dust(p, Color(0.42, 0.34, 0.24, 0.6), 1.1, 0.7)
		fx.flash(_at((x + bx) * 0.5, (y + by) * 0.5, 20.0), S["body"], 7.0, 8.0, 0.24)
		return
	var sweep: float = e.get("sweep", 0.2)
	var life: float = float(e.get("hold", 1.2)) + 0.5
	var steps := clampi(int(length / 13.0), 8, 34)
	for i in steps:
		var u := (i + 0.5) / steps
		var jag := sin(i * 2.3) * w * 0.14 + sin(i * 0.9) * w * 0.1
		var cx: float = lerpf(x, bx, u) + U.ldx(jag, dir + 90.0)
		var cy: float = lerpf(y, by, u) + U.ldy(jag, dir + 90.0)
		var half := w * (0.2 + 0.24 * sin(u * PI))
		# the dark floor of the crack: flat black slabs that overlap, so it reads as one line
		sh.bit("rock", [Color(0.0, 0.0, 0.0), Color(0.045, 0.02, 0.01), Color(0.12, 0.06, 0.02)], _at(cx, cy, 0.0) + Vector3(0, -0.02, 0), yaw(dir),
			Vector3(length / steps * 1.9 / U.UNITS_PER_M, 0.14, half * 1.7 / U.UNITS_PER_M), life, {"delay": sweep * u, "out": 0.4})
		if int(e.get("el", 4)) == 4 and i % 3 == 1:
			sh.bit("tongue", [Color(0.3, 0.05, 0.0), Color(0.9, 0.35, 0.04), Color(1.0, 0.7, 0.2)], _at(cx, cy, 3.0), yaw(dir), _size(0.22), life * 0.7, {"delay": sweep * u})
		for side in [-1.0, 1.0]:
			var ex := cx + U.ldx(half * side, dir + 90.0) + randf_range(-3.0, 3.0)
			var ey := cy + U.ldy(half * side, dir + 90.0) + randf_range(-3.0, 3.0)
			sh.bit("rock", FxShapes.tones(S), _at(ex, ey, 1.0), Basis(Vector3.UP, randf() * TAU) * Basis(Vector3.RIGHT, side * 0.6),
				_size(randf_range(0.24, 0.5)), life, {"delay": sweep * u, "grow": 0.08, "out": 0.35})
