class_name Hazards
extends RefCounted
## The shared building blocks of every boss and miniboss attack and of the elites' areas (Technische Architektur 8,
## user 21.12.2026; bv2_hazard, bv2_hazards_step, bv2_hazard_hit, bv2_player_status and telegraph_contains of the
## GameMaker version). One clock per owner drives warning, active time and end, so warning and hit stay in step; the
## block owns the hit test, the warning, the active time and the end. An owner decides only its script, its numbers and
## its look ("kind" names the attack for the picture, "el" its element as in FxAbilities.EL_NAMES, -1 none).
## Shapes: circle, ring, cone, line (from its start along its angle), cross (two lines through its middle), area (a
## rectangle around its middle), tower (stand in it when it fires, or the whole field hurts), gaze (look away when it
## fires), mark (follows the hero while it warns, then stays where she was), push (throws her from its middle, with
## r = 0 across the whole field). Every shape may also carry a push, a root, poison, a gap that turns, a radius that
## grows while it is active (an expanding ring), a wave that travels along its angle, a core that hits first, a
## middle that travels while it is active (round an ellipse or along a line, there and back like a pendulum) and a cue
## that sounds when it fires. Lines of a kind can be torn where something lands (tear).
## Areas test the feet (10 above them, as in the GameMaker version); a jump does not save from them.
## What the blue and yellow packs, the guardians and the creatures of the forest do to the ground are such blocks too
## (FoePacks, FoeAttacks): "foe" names it for the picture (FoeCraft, PackCraft), "by" is the enemy that struck; like a shot such a blow leaves her alone for
## Shots.GUARD seconds after a hit.

const CAP := 128
const LINGER := 0.35              # it stays in the list this long after its end (the picture fades)
const INTERVAL := 0.45            # a lasting area hits again after this
const FEET := 10.0
const FLING := 0.16               # a throw takes her along for so many seconds
const GAZE_HALF := 90.0           # she looks at a gaze while her facing lies within this of the line to it
const ROOT_PACE := 0.25           # rooted she walks at a quarter of her pace
const POISON_SHARE := 0.15        # poison takes this share of the hit per second, in two ticks a second

var list: Array = []
var next_id := 1
var flung := {}                   # the throw that carries her now: {dx, dy, t}
var _ticks := {}                  # name of a kind of ground ("tick") -> second until which all of it leaves her alone
var _clock := {}                  # owner -> seconds of its clock; owner 0 is the run and runs with every step

func clear() -> void:
	list.clear()
	_ticks.clear()
	flung = {}

## The block with this number is gone at once (what would have come down falls with who threw it).
func drop(id: int) -> void:
	for i in range(list.size() - 1, -1, -1):
		if int(list[i]["id"]) == id:
			list.remove_at(i)
			return

func clock(owner: int) -> float:
	return float(_clock.get(owner, 0.0))

## The owner's clock runs on (a boss calls this in its own step; it stands while the boss stands).
func advance(owner: int, dt: float) -> void:
	_clock[owner] = clock(owner) + dt

## Everything of an owner ends at once (its death, a phase that breaks off).
func drop_owner(owner: int) -> void:
	for i in range(list.size() - 1, -1, -1):
		if int(list[i]["owner"]) == owner:
			list.remove_at(i)
	_clock.erase(owner)

func count_of(owner: int, kind: String = "") -> int:
	var n := 0
	for h in list:
		if int(h["owner"]) == owner and (kind == "" or h["kind"] == kind):
			n += 1
	return n

# ---------------------------------------------------------------- making

## The common part (bv2_hazard). floor_share < 0: a single blow of a boss takes at least Hero.HURT_BOSS of her life,
## everything else has no least share. o: further fields (push, root, poison, gap_w, gap_a, spin, grow_from, grow_to,
## band, wave, lock, quiet, lead, core_r, core_t, follow, el, interval, hit_once, ...).
func add(owner: int, shape: String, kind: String, x: float, y: float, warning: float, active: float, damage: float,
		floor_share: float, name: String, o: Dictionary = {}) -> Dictionary:
	var h := {"id": next_id, "owner": owner, "shape": shape, "kind": kind, "x": x, "y": y, "r": 0.0, "inner": 0.0, "angle": 0.0,
		"span": 360.0, "width": 48.0, "warning": maxf(0.0, warning), "active": active, "dmg": damage, "floor": floor_share, "name": name,
		"age": 0.0, "birth": clock(owner), "hit": false, "hit_once": false, "interval": INTERVAL, "next_hit": 0.0, "activated": false,
		"done": false, "el": -1, "push": 0.0, "root": 0.0, "poison": 0.0, "gap_w": 0.0, "gap_a": 0.0, "spin": 0.0, "grow_from": -1.0,
		"grow_to": -1.0, "band": 40.0, "sweep_prev": -1.0, "wave": 0.0, "wave_x": x, "wave_y": y, "lock": 0.0, "quiet": false,
		"lead": -1.0, "core_r": 0.0, "core_t": 0.0, "follow": null, "soaked": false}
	h.merge(o, true)
	if h["floor"] < 0.0:
		h["floor"] = Hero.HURT_BOSS if owner != 0 and h["hit_once"] else 0.0
	if list.size() >= CAP:
		h["done"] = true                       # the list is full: the attack is lost, as in the GameMaker version
		return h
	next_id += 1
	list.append(h)
	return h

## A round area that hits once (bv2_zone).
func circle(owner: int, kind: String, x: float, y: float, r: float, warning: float, active: float, damage: float,
		name: String, o: Dictionary = {}) -> Dictionary:
	return add(owner, "circle", kind, x, y, warning, active, damage, o.get("floor", -1.0), name, _with(o, {"r": r, "hit_once": o.get("hit_once", true)}))

## A ring between inner and outer (bv2_ring); grow_from/grow_to let it run outward or inward while it is active.
func ring(owner: int, kind: String, x: float, y: float, outer: float, inner: float, warning: float, active: float,
		damage: float, name: String, o: Dictionary = {}) -> Dictionary:
	return add(owner, "ring", kind, x, y, warning, active, damage, o.get("floor", -1.0), name, _with(o, {"r": outer, "inner": maxf(0.0, inner), "band": outer - inner}))

## A fan of span degrees around angle (bv2_sector).
func cone(owner: int, kind: String, x: float, y: float, r: float, angle: float, span: float, warning: float, active: float,
		damage: float, name: String, o: Dictionary = {}) -> Dictionary:
	return add(owner, "cone", kind, x, y, warning, active, damage, o.get("floor", -1.0), name, _with(o, {"r": r, "angle": angle, "span": span}))

## A strip from (x, y) to (ex, ey) of the given width (bv2_line).
func line(owner: int, kind: String, x: float, y: float, ex: float, ey: float, width: float, warning: float, active: float,
		damage: float, name: String, o: Dictionary = {}) -> Dictionary:
	return add(owner, "line", kind, x, y, warning, active, damage, o.get("floor", -1.0), name,
		_with(o, {"r": U.pdist(x, y, ex, ey), "angle": U.pdir(x, y, ex, ey), "width": width}))

## Two strips through (x, y), arm reaches arm from the middle, the first along angle, the second across.
func cross(owner: int, kind: String, x: float, y: float, arm: float, width: float, angle: float, warning: float, active: float,
		damage: float, name: String, o: Dictionary = {}) -> Dictionary:
	return add(owner, "cross", kind, x, y, warning, active, damage, o.get("floor", -1.0), name, _with(o, {"r": arm, "width": width, "angle": angle}))

## A rectangle around (x, y): half its length along angle, its whole width across.
func area(owner: int, kind: String, x: float, y: float, half_length: float, width: float, angle: float, warning: float,
		active: float, damage: float, name: String, o: Dictionary = {}) -> Dictionary:
	return add(owner, "area", kind, x, y, warning, active, damage, o.get("floor", -1.0), name, _with(o, {"r": half_length, "width": width, "angle": angle}))

## A tower: she must stand in it when it fires; if she is outside, the whole field takes the blow. With tread (seconds)
## it is over as soon as she has stood in it that long, from tread_from seconds of its age on.
func tower(owner: int, kind: String, x: float, y: float, r: float, warning: float, damage: float, name: String, o: Dictionary = {}) -> Dictionary:
	return add(owner, "tower", kind, x, y, warning, 0.2, damage, o.get("floor", -1.0), name, _with(o, {"r": r, "hit_once": true}))

## A gaze from (x, y): when it fires, she is hit if she looks toward it.
func gaze(owner: int, kind: String, x: float, y: float, warning: float, damage: float, name: String, o: Dictionary = {}) -> Dictionary:
	return add(owner, "gaze", kind, x, y, warning, 0.2, damage, o.get("floor", -1.0), name, _with(o, {"hit_once": true}))

## A glare from (x, y) that reaches everywhere but into the shadow of its covers (places, [Vector2]): behind one of
## them, seen from the glare, no farther than `shade` and no more than half `wide` aside.
func glare(owner: int, kind: String, x: float, y: float, covers: Array, wide: float, shade: float, warning: float, damage: float,
		name: String, o: Dictionary = {}) -> Dictionary:
	return add(owner, "glare", kind, x, y, warning, 0.2, damage, o.get("floor", -1.0), name,
		_with(o, {"covers": covers, "width": wide, "r": shade, "hit_once": true}))

## A mark on her: it follows her while it warns, until lock seconds before it fires; then it stays and hits like a circle.
func mark(owner: int, kind: String, hero: Hero, r: float, warning: float, lock: float, active: float, damage: float,
		name: String, o: Dictionary = {}) -> Dictionary:
	return add(owner, "mark", kind, hero.x, hero.y - FEET, warning, active, damage, o.get("floor", -1.0), name,
		_with(o, {"r": r, "lock": lock, "hit_once": o.get("hit_once", true)}))

## A push from (x, y): throws her strength away from its middle (a negative strength pulls); r = 0 reaches everywhere.
func push(owner: int, kind: String, x: float, y: float, r: float, strength: float, warning: float, damage: float, name: String,
		o: Dictionary = {}) -> Dictionary:
	return add(owner, "push", kind, x, y, warning, 0.2, damage, o.get("floor", 0.0), name, _with(o, {"r": r, "push": strength, "hit_once": true}))

## A board over the whole field (bc_field_checker): cells of the given size anchored to the world, parity 0 or 1 picks
## the dangerous colour. A new block of package 3 (the dragon, the twins and the hydra use it).
func board(owner: int, kind: String, bounds: Rect2, cell: float, parity: int, warning: float, active: float, damage: float,
		name: String, o: Dictionary = {}) -> Dictionary:
	return add(owner, "board", kind, bounds.get_center().x, bounds.get_center().y, warning, active, damage, o.get("floor", -1.0), name,
		_with(o, {"r": cell, "parity": parity, "bounds": bounds, "hit_once": o.get("hit_once", true)}))

## The parity of the cell her feet stand on: the first colour of a board takes her place, so it always forces a move.
static func parity_at(px: float, py: float, cell: float) -> int:
	return posmod(int(floorf(px / cell)) + int(floorf((py - FEET) / cell)), 2)

## A follow-up of an impact on the same ground (bc_linger): quiet (the impact announces it), weaker ticks for a while,
## the first half an interval after the impact.
func linger(h: Dictionary, kind: String, time: float, damage: float, interval: float = 0.4) -> Dictionary:
	if h.get("done", false):
		return h
	var f := h.duplicate(true)
	f["follow"] = h["follow"]
	f["id"] = next_id
	f["kind"] = kind
	f["warning"] = float(h["warning"]) + float(h["active"])
	f["active"] = time
	f["dmg"] = damage
	f["floor"] = 0.0
	f["quiet"] = true
	f["interval"] = interval
	f["hit_once"] = false
	f["hit"] = false
	f["activated"] = false
	f["next_hit"] = float(f["warning"]) + interval * 0.5
	if list.size() >= CAP:
		f["done"] = true
		return f
	next_id += 1
	list.append(f)
	return f

## A beam or fan that turns from one angle to another while it burns; it hits her once per pass (bc_sweep).
static func sweep(h: Dictionary, from: float, to: float) -> Dictionary:
	h["sweep_from"] = from
	h["sweep_to"] = from + U.adiff(to, from)
	h["angle"] = from
	h["hit_once"] = true
	return h

## Its middle travels round an ellipse while it is active (court_orbit): from angle a0 by turn degrees, radii rx, ry
## round (cx, cy). New block of package 3 (the court bosses: moons, rings of pearls).
static func orbit(h: Dictionary, cx: float, cy: float, rx: float, ry: float, a0: float, turn: float) -> Dictionary:
	h["path"] = {"orbit": true, "cx": cx, "cy": cy, "rx": rx, "ry": ry, "a0": a0, "turn": turn}
	_travel(h, 0.0)
	return h

## Its middle slides from where it stands to (tx, ty) while it is active (court_slide); swing: there and back with the
## ease of a pendulum. New block of package 3 (the court bosses: a swinging cocoon, a thrown moon).
static func slide(h: Dictionary, tx: float, ty: float, swing: bool = false) -> Dictionary:
	h["path"] = {"orbit": false, "cx": h["x"], "cy": h["y"], "tx": tx, "ty": ty, "swing": swing}
	return h

## Its middle runs along the given points while it is active, at one pace if they lie evenly (FoeAttacks: lightning that
## crawls, ghost fire).
static func trace(h: Dictionary, points: PackedVector2Array) -> Dictionary:
	h["path"] = {"points": points}
	_travel(h, 0.0)
	return h

## Its travelling middle moves to where it stands at the share p (0..1) of its active time (court_hazard_step).
static func _travel(h: Dictionary, p: float) -> void:
	var q := path_point(h["path"], p)
	h["x"] = q.x
	h["y"] = q.y

## Where a travelling middle stands at the share p (0..1) of its active time; the picture asks it for the way ahead.
static func path_point(P: Dictionary, p: float) -> Vector2:
	if P.has("points"):
		var pts: PackedVector2Array = P["points"]
		var at := clampf(p, 0.0, 1.0) * (pts.size() - 1)
		var k := mini(int(at), pts.size() - 2)
		return pts[k].lerp(pts[k + 1], at - k)
	if P["orbit"]:
		var a: float = float(P["a0"]) + float(P["turn"]) * p
		return Vector2(float(P["cx"]) + U.ldx(P["rx"], a), float(P["cy"]) + U.ldy(P["ry"], a))
	if P["swing"]:
		p = 0.5 - 0.5 * cos(TAU * p)
	return Vector2(lerpf(P["cx"], P["tx"], p), lerpf(P["cy"], P["ty"], p))

## Lines of the owner and kind are torn where something lands at (x, y) (court_tear): each one within reach loses 98 to
## either side of the point along its length; both pieces keep their age and whether they hit. "snap_start" and
## "snap_end" hold the owner's clock at the tear (the picture lets the loose ends recoil). New block of package 3.
func tear(owner: int, kind: String, x: float, y: float, at: float) -> void:
	for i in range(list.size() - 1, -1, -1):
		var h: Dictionary = list[i]
		if int(h["owner"]) != owner or h["kind"] != kind or h["shape"] != "line" or float(h["age"]) >= float(h["warning"]) + float(h["active"]):
			continue
		var r: float = h["r"]
		var ux := U.ldx(1.0, h["angle"])
		var uy := U.ldy(1.0, h["angle"])
		var dx: float = x - float(h["x"])
		var dy: float = y - float(h["y"])
		var u := dx * ux + dy * uy
		var v := absf(dx * uy - dy * ux)
		if v > 100.0 or u < -80.0 or u > r + 80.0:
			continue
		var lo := clampf(u - 98.0, 0.0, r)
		var hi := clampf(u + 98.0, 0.0, r)
		if r - hi > 2.0 and list.size() < CAP:
			var tail := h.duplicate(true)
			tail["id"] = next_id
			next_id += 1
			tail["x"] = float(h["x"]) + ux * hi
			tail["y"] = float(h["y"]) + uy * hi
			tail["r"] = r - hi
			tail["snap_start"] = at                # its far end stays the line's own end (and its snap, if it had one)
			list.append(tail)
		if lo <= 2.0:
			list.remove_at(i)
		else:
			h["r"] = lo
			h["snap_end"] = at

func _with(o: Dictionary, base: Dictionary) -> Dictionary:
	var d := o.duplicate()
	for k in base:
		d[k] = base[k]
	return d

# ---------------------------------------------------------------- geometry

## Whether a point lies in the shape as it stands now (telegraph_contains; tower, mark and push are circles).
static func contains(h: Dictionary, px: float, py: float) -> bool:
	var dx: float = px - float(h["x"])
	var dy: float = py - float(h["y"])
	var r: float = h["r"]
	match String(h["shape"]):
		"line", "area", "cross":
			var a: float = h["angle"]
			var along := dx * U.ldx(1.0, a) + dy * U.ldy(1.0, a)
			var across := dx * U.ldx(1.0, a + 90.0) + dy * U.ldy(1.0, a + 90.0)
			var w: float = float(h["width"]) * 0.5
			if h["shape"] == "line":
				return along >= 0.0 and along <= r and absf(across) <= w
			if h["shape"] == "area":
				return absf(along) <= r and absf(across) <= w
			return (absf(along) <= r and absf(across) <= w) or (absf(across) <= r and absf(along) <= w)
		"gaze":
			return true
		"glare":
			var o := Vector2(h["x"], h["y"])
			for q: Vector2 in h["covers"]:
				var d := (q - o).normalized()
				var v := Vector2(px, py) - q
				var u := v.dot(d)
				if u > 0.0 and u < float(h["r"]) and absf(v.cross(d)) < float(h["width"]) * 0.5:
					return false
			return true
		"board":                                       # cells anchored to the world, one colour of two (bc_field_checker)
			var cell: float = h["r"]
			var B: Rect2 = h["bounds"]
			if not B.has_point(Vector2(px, py)):
				return false
			return posmod(int(floorf(px / cell)) + int(floorf(py / cell)), 2) == int(h["parity"])
		"push":
			if r <= 0.0:
				return true
	var d := sqrt(dx * dx + dy * dy)
	if d > r or (h["shape"] == "ring" and d < float(h["inner"])):
		return false
	if h["shape"] == "cone":
		return d < 0.001 or absf(U.adiff(U.pdir(h["x"], h["y"], px, py), h["angle"])) <= float(h["span"]) * 0.5
	return true

## Whether the shape takes her (bv2_hazard_hit): her feet, the core of an impact, the band an expanding ring swept
## since the last step, a gap that turns; a gaze takes her while she looks toward it.
static func hits(h: Dictionary, hero: Hero) -> bool:
	var px := hero.x
	var py := hero.y - FEET
	var since: float = float(h["age"]) - float(h["warning"])
	if h["core_r"] > 0.0 and since < h["core_t"] and U.pdist(h["x"], h["y"], px, py) < h["core_r"]:
		return true
	if h["shape"] == "gaze":
		return absf(U.adiff(hero.facing, U.pdir(px, py, h["x"], h["y"]))) < GAZE_HALF
	var inside := contains(h, px, py)
	if not inside and h["shape"] == "ring" and h["sweep_prev"] >= 0.0:
		var d := U.pdist(h["x"], h["y"], px, py)
		var lo := minf(h["sweep_prev"], h["r"]) - (float(h["r"]) - float(h["inner"]))
		var hi := maxf(h["sweep_prev"], h["r"])
		inside = d >= lo and d <= hi
	if not inside:
		return false
	if h["gap_w"] > 0.0 and absf(U.adiff(U.pdir(h["x"], h["y"], px, py), gap_angle(h))) < float(h["gap_w"]) * 0.5:
		return false
	return true

static func gap_angle(h: Dictionary) -> float:
	return float(h["gap_a"]) + float(h["spin"]) * maxf(0.0, float(h["age"]) - float(h["warning"]))

## Share of the warning that has run (0..1); 1 while it is active.
static func progress(h: Dictionary) -> float:
	return clampf(float(h["age"]) / maxf(0.001, float(h["warning"])), 0.0, 1.0)

static func is_active(h: Dictionary) -> bool:
	return h["age"] >= h["warning"] and h["age"] < float(h["warning"]) + float(h["active"])

## Whether it will hit her place within the next seconds (the bot and the tests ask this).
static func threatens(h: Dictionary, px: float, py: float, within: float, pad: float = 0.0) -> bool:
	var left: float = float(h["warning"]) - float(h["age"])
	if left > within or float(h["age"]) >= float(h["warning"]) + float(h["active"]) or h["shape"] in ["tower", "gaze", "push"]:
		return false
	var g := h.duplicate()
	g["r"] = float(h["r"]) + pad
	g["width"] = float(h["width"]) + pad * 2.0
	g["inner"] = maxf(0.0, float(h["inner"]) - pad)
	return contains(g, px, py - FEET)

# ---------------------------------------------------------------- one step

func step(sim) -> void:
	if not flung.is_empty():
		_slides(sim)
	advance(0, U.DT)
	var hero: Hero = sim.hero
	var i := list.size() - 1
	while i >= 0:
		var h: Dictionary = list[i]
		var age: float = clock(int(h["owner"])) - float(h["birth"])
		h["age"] = age
		var warn: float = h["warning"]
		var act: float = h["active"]
		if h["follow"] is Callable:                    # the origin follows a part of the body (bv2_anchor)
			var p: Vector2 = (h["follow"] as Callable).call()
			h["x"] = p.x
			h["y"] = p.y
		if h["shape"] == "mark" and age < warn - float(h["lock"]):
			h["x"] = hero.x
			h["y"] = hero.y - FEET
		if h.has("path"):                              # a middle that travels while it is active (court_hazard_step)
			_travel(h, clampf((age - warn) / maxf(0.001, act), 0.0, 1.0))
		if h.has("tread") and age < warn and age > float(h["tread_from"]):       # a tower she treads out: it need not wait
			h["trod"] = float(h.get("trod", 0.0)) + U.DT if contains(h, hero.x, hero.y - FEET) and hero.motion == Hero.GROUNDED else 0.0
			if float(h["trod"]) >= float(h["tread"]):
				h["warning"] = age
				warn = age
		if age >= warn and age < warn + act:
			var p := clampf((age - warn) / maxf(0.001, act), 0.0, 1.0)
			if h.has("sweep_from"):                    # a beam or a fan that turns while it burns (bc_hazard_update)
				h["angle"] = lerpf(h["sweep_from"], h["sweep_to"], p)
			if h["grow_from"] >= 0.0 and h["grow_to"] >= 0.0:
				h["sweep_prev"] = h["r"] if h["activated"] else h["grow_from"]
				h["r"] = maxf(float(h.get("grow_min", 0.0)), lerpf(h["grow_from"], h["grow_to"], p))
				h["inner"] = maxf(0.0, float(h["r"]) - float(h["band"]))
			if h["wave"] > 0.0:
				h["x"] = float(h["wave_x"]) + U.ldx(p * float(h["wave"]), h["angle"])
				h["y"] = float(h["wave_y"]) + U.ldy(p * float(h["wave"]), h["angle"])
			if not h["activated"]:
				h["activated"] = true
				_fire(sim, h)
			if (not h["hit_once"] or not h["hit"]) and age >= h["next_hit"]:
				_touch(sim, h)
		if age >= warn + act + LINGER:
			list.remove_at(i)
		i -= 1

## The moment it fires: the picture learns of it; a tower is decided now, a push throws now.
func _fire(sim, h: Dictionary) -> void:
	var hero: Hero = sim.hero
	sim.emit({"t": "hz_on", "id": h["id"], "owner": h["owner"], "shape": h["shape"], "kind": h["kind"], "el": h["el"], "x": h["x"],
		"y": h["y"], "r": h["r"], "angle": h["angle"], "cue": h.get("cue", [])})
	match String(h["shape"]):
		"tower":
			h["soaked"] = contains(h, hero.x, hero.y - FEET)
			h["hit"] = h["soaked"]                     # she stands in it: the tower takes the blow, nothing reaches her
			if h["soaked"]:
				sim.emit({"t": "hz_tower", "id": h["id"], "x": h["x"], "y": h["y"], "kind": h["kind"]})
		"push":
			if contains(h, hero.x, hero.y - FEET):
				throw(sim, h["x"], h["y"], h["push"])
				h["push"] = 0.0                        # the throw is done; a blow of the push is its damage only

## The touch while it is active (the damage part of bv2_hazards_step).
func _touch(sim, h: Dictionary) -> void:
	var hero: Hero = sim.hero
	if h["shape"] == "tower":
		if h["soaked"]:
			return
	elif not hits(h, hero):
		return
	if h["dmg"] <= 0.0:
		return
	if h.has("tick") and sim.time < float(_ticks.get(h["tick"], 0.0)):
		return                                         # many burning places she stands in at once hurt like one
	var by: int = h.get("by", 0)
	if by != 0:
		if sim.time < hero.bullet_guard_until:
			return
		if h.has("flies") and sim.abilities.bullet(sim, by, U.ldx(1.0, h["flies"]), U.ldy(1.0, h["flies"]), h["dmg"]):
			h["hit"] = true                      # the Gegenwind sends it back, the Bollwerk stops it, as they do with a shot
			return
	sim.hit_by = by                                # the shield abilities answer who strikes (fm_hit_by)
	var sure: bool = h.get("sure", false)
	var struck := hero.receive(sim, h["dmg"], h["floor"], h["x"], h["y"], h["name"], sure, INF if sure else sim.bosses.most(int(h["owner"])))
	sim.hit_by = 0
	if struck:
		if by != 0:
			hero.bullet_guard_until = sim.time + Shots.GUARD
		h["hit"] = true
		h["next_hit"] = float(h["age"]) + float(h["interval"])
		if h.has("tick"):
			_ticks[h["tick"]] = sim.time + float(h["interval"])
		status(sim, h)

## What a hit leaves on her (bv2_player_status): roots, poison, a push away from its middle.
func status(sim, h: Dictionary) -> void:
	var hero: Hero = sim.hero
	if h["root"] > 0.0:
		hero.root_time = maxf(hero.root_time, h["root"])
	if h["poison"] > 0.0:
		hero.poison_time = maxf(hero.poison_time, h["poison"])
		hero.poison_dps = maxf(hero.poison_dps, float(h["dmg"]) * POISON_SHARE)
	if h["push"] != 0.0:
		throw(sim, h["x"], h["y"], h["push"])

## Throws her strength away from (x, y) (a negative strength pulls), stopped by walls and the field: she slides there
## within FLING seconds, fast at first.
func throw(sim, x: float, y: float, strength: float) -> void:
	var hero: Hero = sim.hero
	var a := U.pdir(x, y, hero.x, hero.y)
	var q: Vector2 = sim.map.resolve(hero.x + U.ldx(strength, a), hero.y + U.ldy(strength, a), Hero.BODY_R)
	sim.emit({"t": "hz_push", "x": hero.x, "y": hero.y, "tx": q.x, "ty": q.y})
	flung = {"dx": q.x - hero.x, "dy": q.y - hero.y, "t": 0.0}

func _slides(sim) -> void:
	var hero: Hero = sim.hero
	var was := 1.0 - pow(1.0 - float(flung["t"]) / FLING, 2.0)
	flung["t"] = minf(FLING, float(flung["t"]) + U.DT)
	var share := 1.0 - pow(1.0 - float(flung["t"]) / FLING, 2.0) - was
	var q: Vector2 = sim.map.resolve(hero.x + float(flung["dx"]) * share, hero.y + float(flung["dy"]) * share, Hero.BODY_R)
	hero.x = q.x
	hero.y = q.y
	if float(flung["t"]) >= FLING:
		flung = {}
