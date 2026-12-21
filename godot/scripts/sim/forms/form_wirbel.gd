class_name FormWirbel
extends Form
## Form Wirbel: something turns and strikes many times (scripts/form_wirbel of GameMaker). Six abilities share the
## budget of the form (for the duration, every 0.25 s the damage D to everyone in the circle) and spend it differently;
## every number not typed here comes from the table "wirbel" of the data:
##   Klingenkreisel (408, steel)    a top of blades dances at the target, drifts to the nearest enemy and strikes all near
##                                  it
##   Feuerteufel (670, fire)        a narrow column of fire wanders by itself from enemy to enemy and drags a burning trail
##   Splitterrose (671, ice)        a rose of crystal turns at the target; every turn it shoots splinters out in curved
##                                  arms, far beyond itself
##   Dynamo (672, lightning)        two poles circle the hero, a bar of lightning between them goes right through her and
##                                  sweeps like a propeller
##   Klingenwirbel (119, wind)      three wind blades turn round the hero all the time; a combo finish flings them out
##                                  (abilities_v3)
##   Felsenmonde (674, earth)       three rocks circle the strongest enemy, hammer on it and grind all that stands near it
##   Sternenreigen (675, light)     five stars circle high over the group; one after the other leaves the round and stoops
##                                  on an enemy
##   Gravitationsbrunnen (114, dark) a well at the target draws the enemies in and strikes them every half second
##                                  (spell_v2 "gravity")
## Bosses are never staggered or drawn in.

const WHIRL_R := 62.0             # the blades of the Klingenwirbel turn this far round her (ab3_whirl_radius)
const WHIRL_SPIN := 260.0         # degrees per second
const WHIRL_LOCK := 0.35          # an enemy is struck by its blades again only after this
const WHIRL_THROW := 0.4          # a combo finish flings the blades out for so long
const MOON_H := 18.0              # the rocks of the Felsenmonde circle this high (art pixels)

var _whirl_t := 0.0               # Klingenwirbel: how long the blades still turn (whirl_t)
var _throw_t := 0.0
var _whirl_ang := 0.0
var _finishes := -1               # the combo finishes of her blade seen so far
var _combos := 0                  # Wirbelsturm: combo finishes while the blades turn (A.combos)
var _roll_seen := -10.0           # Schleier: the roll seen last, where it began, and whether its cut is still due
var _veil := false
var _veil_x := 0.0
var _veil_y := 0.0
var _lock := {}                   # enemy id -> until when the blades of the Klingenwirbel pass it (whirl_next)

func rows(power: float, a: int, b: int) -> Array:
	var va := values_at(power, a)
	var vb := values_at(power, b)
	var C := AbilityData.cfg("wirbel")
	var Da: float = va["damage"]
	var Db: float = vb["damage"]
	var out: Array = []
	match el:
		0:
			out.append(["Beruehrung", fmt(Da * C["devil_part"]), fmt(Db * C["devil_part"])])
			out.append(["Spur", fmt(Da * C["devil_trail_part"]), fmt(Db * C["devil_trail_part"])])
		1:
			out.append(["Splitter", fmt(Da * C["rose_part"]), fmt(Db * C["rose_part"])])
			out.append(["An der Rose", fmt(Da * C["rose_near_part"]), fmt(Db * C["rose_near_part"])])
		2:
			out.append(["Schlag", fmt(Da * C["dyn_part"]), fmt(Db * C["dyn_part"])])
		3:
			out.append(["Schaden", fmt(_blade_dmg(va)), fmt(_blade_dmg(vb))])
			out.append(["Klingen", "3", "3"])
			return out + [["Abklingzeit", secs(va["cooldown"] / 60.0), secs(vb["cooldown"] / 60.0)]]
		4:
			out.append(["Hammer", fmt(Da * C["moon_part"]), fmt(Db * C["moon_part"])])
			out.append(["Daneben", fmt(Da * C["moon_near_part"]), fmt(Db * C["moon_near_part"])])
		5:
			out.append(["Je Stern", fmt(Da * C["reel_part"]), fmt(Db * C["reel_part"])])
			out.append(["Sterne", str(int(C["reel_n"])), str(int(C["reel_n"]))])
		6:
			out.append(["Schaden je halbe Sekunde", fmt(Da), fmt(Db)])
		_:
			out.append(["Je Viertelsekunde", fmt(Da * C["top_part"]), fmt(Db * C["top_part"])])
	out.append(["Wirkdauer", secs(va["duration"]), secs(vb["duration"])])
	out.append(["Radius", fmt(va["radius"]), fmt(vb["radius"])])
	out.append(["Abklingzeit", secs(va["cooldown"] / 60.0), secs(vb["cooldown"] / 60.0)])
	return out

## The damage of a blade of the Klingenwirbel: rank 6 adds 70 % (ab3_dmg).
static func _blade_dmg(v: Dictionary) -> float:
	return maxf(1.0, roundf(v["damage"] * (1.7 if v["level"] >= 6 else 1.0)))

func cast(sim, v: Dictionary) -> bool:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	if el == 3:
		# the blades turn all the time; each cast renews them (ab3_auto, ab3_cast)
		_whirl_t = v["cooldown"] / 60.0 + 0.2
		if things.is_empty():
			add_thing({"x": hero.x, "y": hero.y, "dur": 1.0e6, "look": "ring", "arcs": 3, "arc": 34.0, "rr": WHIRL_R, "sq": 0.75, "rot": 0.0})
		return true
	var target := H.nearest(hero.x, hero.y, v["range"])
	if target < 0:
		return false
	var C := AbilityData.cfg("wirbel")
	var tx := H.x[target]
	var ty := H.y[target]
	var r: float = v["radius"]
	var life: float = v["duration"]
	var f := {"x": tx, "y": ty, "dmg": v["damage"], "r": r, "life": life, "dur": life + 0.35, "st": 0, "next": 0.1, "rot": 0.0,
		"look": "spokes", "arms": 8, "len": r * C["top_r"], "sh": 14.0}
	match el:
		0:
			f["rr"] = maxf(14.0, r * C["devil_r"])
			f["trail"] = []
			f["goal"] = H.ids[target]
			f["seen"] = []
			f["tnext"] = C["devil_trail_tick"]
			f["lx"] = tx
			f["ly"] = ty
			f["dur"] = life + C["devil_trail_s"] + 0.35
			f["look"] = "shot"
			f["h"] = 20.0
			f["s"] = 1.2
			f["flare"] = true
		1:
			f["shards"] = []
			f["turn"] = 0.15
			f["turns"] = 0
			f["rot0"] = U.pdir(hero.x, hero.y, tx, ty)
			f["reach"] = minf(r * C["rose_range"], C["rose_max"])
			f["dur"] = life + f["reach"] / C["rose_speed"] + 0.35
			f["arms"] = int(C["rose_arms"])
			f["len"] = r * C["rose_near"]
		2:
			f["x"] = hero.x
			f["y"] = hero.y
			f["lock"] = {}
			f["rot"] = U.pdir(hero.x, hero.y, tx, ty)
			f["arms"] = 2
			f["len"] = r
			f["sh"] = 16.0
		4:
			var S := strong(H, tx, ty, C["moon_seek"])
			var e: int = S[0] if S.size() > 0 else target
			f["e"] = H.ids[e]
			f["x"] = H.x[e]
			f["y"] = H.y[e]
			f["look"] = ""
		5:
			var stars: Array = []
			for i in int(C["reel_n"]):
				stars.append({"a": i * 360.0 / C["reel_n"], "st": 0, "t": 0.0, "x": tx, "y": ty, "sx": tx, "sy": ty, "gx": tx, "gy": ty})
			f["stars"] = stars
			f["k"] = 0
			f["gap"] = maxf(0.1, (life - C["reel_first"] - C["reel_fall"]) / maxf(1.0, C["reel_n"] - 1.0))
			f["nextstar"] = C["reel_first"]
			f["struck"] = []
			f["dur"] = life + 0.6
			f["look"] = "dots"
			f["show"] = []
			f["ds"] = 0.3
		6:
			f["dur"] = life
			f["next"] = 0.0
			f["look"] = "field"
			f["k"] = 0.0
			f["core"] = true
	var t := add_thing(f)
	if el == 6 and chose("pair"):
		# Zwillingsbrunnen: a second well on another group, a beam between them
		var t2 := second_target(sim, target, r, v["range"])
		var g := f.duplicate(true)
		g["x"] = H.x[t2]
		g["y"] = H.y[t2]
		g["pair"] = true
		t["beam_to"] = add_thing(g)
		t["beam_t"] = 0.0
	if el == 1:
		t["splinters"] = add_picture({"look": "dots", "show": [], "dur": t["dur"], "ds": 0.2})
	elif el == 4:
		var rocks: Array = []
		for i in int(C["moon_n"]):
			rocks.append(add_picture({"look": "rock", "x": t["x"], "y": t["y"], "r": 8.0 + i, "h": MOON_H, "k": 1.0, "spin": 0.0, "dur": t["dur"]}))
		t["rocks"] = rocks
	sim.emit(tag("ab_cast", {"x": hero.x, "y": hero.y - 10.0, "dir": U.pdir(hero.x, hero.y, tx, ty)}))
	return true

func step(sim) -> void:
	if el == 3:
		_whirl(sim)
		return
	run_things(sim, _move)

func _move(sim, f: Dictionary) -> void:
	if f.has("pic"):
		return
	var C := AbilityData.cfg("wirbel")
	match el:
		0:
			_devil(sim, f, C)
		1:
			_rose(sim, f, C)
		2:
			_dynamo(sim, f, C)
		4:
			_moons(sim, f, C)
		5:
			_reel(sim, f, C)
		6:
			_well(sim, f)
		_:
			_top(sim, f, C)

## Klingenkreisel: drifts to the nearest enemy round it and strikes everyone in its circle every tick.
func _top(sim, f: Dictionary, C: Dictionary) -> void:
	if f["age"] >= f["life"]:
		f["st"] = 1
		f["len"] = maxf(0.0, f["len"] - U.DT * 300.0)
		return
	var H: Horde = sim.horde
	var best := -1
	var bd := 1.0e6
	for e in around(H, f["x"], f["y"], f["r"] * 2.0):
		var dd := U.pdist(H.x[e], H.y[e], f["x"], f["y"])
		if dd < bd:
			bd = dd
			best = e
	if best >= 0 and bd > 4.0:
		var stp := minf(bd, C["top_speed"] * U.DT)
		var a := U.pdir(f["x"], f["y"], H.x[best], H.y[best])
		f["x"] += U.ldx(stp, a)
		f["y"] += U.ldy(stp, a)
	f["rot"] += 900.0 * U.DT
	f["next"] -= U.DT
	if f["next"] > 0.0:
		return
	f["next"] += C["tick"]
	for e in around(H, f["x"], f["y"], f["r"] * C["top_r"]):
		hit(sim, e, f["dmg"] * C["top_part"], U.pdir(f["x"], f["y"], H.x[e], H.y[e]))

## A burning hit of the Feuerteufel.
func _scorch(sim, e: int, amount: float, f: Dictionary, C: Dictionary) -> void:
	if hit(sim, e, amount, 90.0) and sim.horde.hp[e] > 0.0:
		burn(sim.horde, e, float(U.gm_round(C["devil_burn_s"] * 60.0)), f["dmg"] * C["devil_burn_part"])

## Feuerteufel: wanders to the nearest enemy it has not been at lately, then to the next; who it touches is struck every
## tick and burns. Behind it lies its trail: it burns on for a while and strikes who stands on it. The trail outlives
## the devil.
func _devil(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var trail: Array = f["trail"]
	var i := trail.size() - 1
	while i >= 0:
		trail[i][4] += U.DT
		if trail[i][4] > C["devil_trail_s"]:
			trail.remove_at(i)
		i -= 1
	f["tnext"] -= U.DT
	if f["tnext"] <= 0.0:
		f["tnext"] += C["devil_trail_tick"]
		var seen := {}
		for s in trail:
			for e in seg(H, s[0], s[1], s[2], s[3], C["devil_trail_w"]):
				if not seen.has(H.ids[e]):
					seen[H.ids[e]] = true
					_scorch(sim, e, f["dmg"] * C["devil_trail_part"], f, C)
	_trail_show(f, trail)
	if f["age"] >= f["life"]:
		f["st"] = 1
		f["s"] = maxf(0.0, f["s"] - U.DT * 4.0)
		f["flare"] = false
		if trail.is_empty():
			f["dur"] = minf(f["dur"], f["age"] + 0.3)
		return
	var g := alive(H, f["goal"])
	if g < 0 or U.pdist(f["x"], f["y"], H.x[g], H.y[g]) < 8.0:
		var seen_l: Array = f["seen"]
		if g >= 0:
			seen_l.append(H.ids[g])
			if seen_l.size() > 3:
				seen_l.remove_at(0)
		g = next_free(H, f["x"], f["y"], C["devil_seek"], seen_l)
		if g < 0 and not seen_l.is_empty():
			seen_l.clear()
			g = next_free(H, f["x"], f["y"], C["devil_seek"], seen_l)
		f["goal"] = H.ids[g] if g >= 0 else 0
	if g >= 0:
		var dd := U.pdist(f["x"], f["y"], H.x[g], H.y[g])
		var stp := minf(dd, C["devil_speed"] * U.DT)
		var a := U.pdir(f["x"], f["y"], H.x[g], H.y[g])
		f["x"] += U.ldx(stp, a)
		f["y"] += U.ldy(stp, a)
	if U.pdist(f["x"], f["y"], f["lx"], f["ly"]) >= 12.0:
		trail.append([f["lx"], f["ly"], f["x"], f["y"], 0.0])
		f["lx"] = f["x"]
		f["ly"] = f["y"]
	f["rot"] += 700.0 * U.DT
	f["next"] -= U.DT
	if f["next"] > 0.0:
		return
	f["next"] += C["tick"]
	for e in around(H, f["x"], f["y"], f["rr"]):
		_scorch(sim, e, f["dmg"] * C["devil_part"], f, C)

## The picture of the burning trail: a line of glowing pieces behind the devil.
func _trail_show(f: Dictionary, trail: Array) -> void:
	if not f.has("track"):
		f["track"] = add_picture({"look": "links", "show": [], "lh": 2.0, "dur": f["dur"]})
	var tr: Dictionary = f["track"]
	tr["dur"] = f["dur"]
	var P: Array = []
	var from := maxi(0, trail.size() - 24)
	for j in range(from, trail.size()):
		var s: Array = trail[j]
		if P.is_empty() or j == from:
			P.append(Vector2(s[0], s[1]))
		P.append(Vector2(s[2], s[3]))
	tr["show"] = P

## Ice slows: the stronger of two slows stays.
func _chill(H: Horde, e: int, C: Dictionary) -> void:
	slow(H, e, float(U.gm_round(C["rose_chill_s"] * 60.0)), C["rose_chill_boss"] if boss(H, e) else C["rose_chill"])

## Splitterrose: turns at its place; every turn it strikes and slows who stands at it and shoots one splinter per arm
## from its rim. A splinter flies out in a curve, far beyond the rose, and strikes and slows everyone on its way once.
## The splinters outlive the rose.
func _rose(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var shards: Array = f["shards"]
	var show: Array = []
	var i := shards.size() - 1
	while i >= 0:
		var s: Dictionary = shards[i]
		var stp: float = C["rose_speed"] * U.DT
		s["dir"] += C["rose_curl"] * U.DT
		var nx: float = s["x"] + U.ldx(stp, s["dir"])
		var ny: float = s["y"] + U.ldy(stp, s["dir"])
		var seen: Dictionary = s["hit"]
		for e in seg(H, s["x"], s["y"], nx, ny, C["rose_w"]):
			if seen.has(H.ids[e]):
				continue
			seen[H.ids[e]] = true
			if hit(sim, e, f["dmg"] * C["rose_part"], s["dir"]) and H.hp[e] > 0.0:
				_chill(H, e, C)
		s["x"] = nx
		s["y"] = ny
		s["way"] += stp
		if s["way"] >= f["reach"]:
			shards.remove_at(i)
		else:
			show.append(Vector3(nx, ny, 10.0))
		i -= 1
	f["splinters"]["show"] = show
	if f["age"] >= f["life"]:
		f["st"] = 1
		f["len"] = maxf(0.0, f["len"] - U.DT * 200.0)
		if shards.is_empty():
			f["dur"] = minf(f["dur"], f["age"] + 0.3)
		return
	f["rot"] += 360.0 / C["rose_turn"] * U.DT
	f["turn"] -= U.DT
	if f["turn"] > 0.0:
		return
	var base: float = f["rot0"] + f["turns"] * C["rose_step"]     # every turn the arms stand a little further round
	f["turn"] += C["rose_turn"]
	f["turns"] += 1
	var rim: float = f["r"] * C["rose_near"]
	var skip := {}
	sim.emit(tag("ab_drop", {"x": f["x"], "y": f["y"]}))
	for e in around(H, f["x"], f["y"], rim):
		skip[H.ids[e]] = true       # who stands at the rose takes its turn, not every splinter as well
		if hit(sim, e, f["dmg"] * C["rose_near_part"], 90.0) and H.hp[e] > 0.0:
			_chill(H, e, C)
	for k in int(C["rose_arms"]):
		var a: float = base + k * 360.0 / C["rose_arms"]
		shards.append({"x": f["x"] + U.ldx(rim, a), "y": f["y"] + U.ldy(rim, a), "dir": a, "way": rim, "hit": skip.duplicate()})

## Dynamo: stays on the hero and turns. Who the bar between its poles sweeps over is struck, the same enemy again only
## after a moment; normal enemies twitch.
func _dynamo(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	f["x"] = sim.hero.x
	f["y"] = sim.hero.y
	var lock: Dictionary = f["lock"]
	for k in lock.keys():
		if lock[k] <= f["age"]:
			lock.erase(k)
	if f["age"] >= f["life"]:
		f["st"] = 1
		f["len"] = maxf(0.0, f["len"] - U.DT * 400.0)
		return
	f["rot"] += C["dyn_spin"] * U.DT
	var dx := U.ldx(f["r"], f["rot"])
	var dy := U.ldy(f["r"], f["rot"])
	for e in seg(H, f["x"] + dx, f["y"] + dy, f["x"] - dx, f["y"] - dy, C["dyn_w"]):
		var eid := H.ids[e]
		if lock.has(eid):
			continue
		lock[eid] = f["age"] + C["dyn_lock"]
		sim.emit(tag("ab_pierce", {"x": H.x[e], "y": H.y[e], "dir": f["rot"]}))
		if hit(sim, e, f["dmg"] * C["dyn_part"], f["rot"]) and H.hp[e] > 0.0 and not boss(H, e):
			H.hit_stun[e] = maxf(H.hit_stun[e], C["dyn_stun"])
			shock(H, e, float(U.gm_round(C["dyn_stun"] * 60.0)))

## Felsenmonde: stay on the strongest enemy round the place and follow it; when it dies they fly to the next strongest.
## Every tick they hammer on it and grind everyone else near it.
func _moons(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	f["rot"] += C["moon_spin"] * U.DT
	var rocks: Array = f["rocks"]
	var k := clampf((f["dur"] - f["age"]) / 0.3, 0.0, 1.0)
	for i in rocks.size():
		var a: float = f["rot"] + i * 360.0 / rocks.size()
		var rk: Dictionary = rocks[i]
		rk["x"] = f["x"] + U.ldx(C["moon_orbit"], a)
		rk["y"] = f["y"] + U.ldy(C["moon_orbit"] * 0.5, a)
		rk["spin"] = f["rot"] * 0.05
		rk["k"] = k
	if f["age"] >= f["life"]:
		f["st"] = 1
		return
	var e := alive(H, f["e"])
	if e < 0:
		var S := strong(H, f["x"], f["y"], C["moon_seek"])
		e = S[0] if S.size() > 0 else -1
		f["e"] = H.ids[e] if e >= 0 else 0
	if e >= 0:
		var dd := U.pdist(f["x"], f["y"], H.x[e], H.y[e])
		var stp := minf(dd, maxf(dd * 8.0, 300.0) * U.DT)
		var a := U.pdir(f["x"], f["y"], H.x[e], H.y[e])
		f["x"] += U.ldx(stp, a)
		f["y"] += U.ldy(stp, a)
	f["next"] -= U.DT
	if f["next"] > 0.0:
		return
	f["next"] += C["tick"]
	var me := 0
	if e >= 0 and U.pdist(f["x"], f["y"], H.x[e], H.y[e]) < 30.0:
		me = H.ids[e]
		sim.emit(tag("ab_drop", {"x": H.x[e], "y": H.y[e]}))
		hit(sim, e, f["dmg"] * C["moon_part"], 270.0)
	for o in around(H, f["x"], f["y"], f["r"] * C["moon_near"]):
		if H.ids[o] != me:
			hit(sim, o, f["dmg"] * C["moon_near_part"], U.pdir(f["x"], f["y"], H.x[o], H.y[o]))

## Sternenreigen: the stars circle; in even steps the next one leaves the round for the enemy nearest to the middle that
## no star of this round has struck yet, and strikes everyone where it lands.
func _reel(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	f["rot"] += 90.0 * U.DT
	var live := false
	var show: Array = []
	for s in f["stars"]:
		if s["st"] == 2:
			continue
		live = true
		if s["st"] == 0:
			s["x"] = f["x"] + U.ldx(C["reel_orbit"], s["a"] + f["rot"])
			s["y"] = f["y"] + U.ldy(C["reel_orbit"] * 0.5, s["a"] + f["rot"])
			show.append(Vector3(s["x"], s["y"], C["reel_h"]))
			continue
		s["t"] += U.DT
		if s["t"] < C["reel_fall"]:
			var u: float = s["t"] / C["reel_fall"]
			show.append(Vector3(lerpf(s["sx"], s["gx"], u), lerpf(s["sy"], s["gy"], u), lerpf(C["reel_h"], 8.0, u * u)))
			continue
		s["st"] = 2
		sim.emit(tag("ab_pillar", {"x": s["gx"], "y": s["gy"], "radius": f["r"] * C["reel_r"]}))
		for e in around(H, s["gx"], s["gy"], f["r"] * C["reel_r"]):
			hit(sim, e, f["dmg"] * C["reel_part"], 270.0)
	f["show"] = show
	if not live:
		if f["st"] == 0:
			f["st"] = 1
			f["dur"] = minf(f["dur"], f["age"] + 0.4)
		return
	if f["k"] >= (f["stars"] as Array).size():
		return
	f["nextstar"] -= U.DT
	if f["nextstar"] > 0.0:
		return
	f["nextstar"] += f["gap"]
	var struck: Array = f["struck"]
	var best := -1
	var bd := 1.0e6
	var any := -1
	var ad := 1.0e6
	for e in around(H, f["x"], f["y"], f["r"] * C["reel_reach"]):
		var dd := U.pdist(H.x[e], H.y[e], f["x"], f["y"])
		if dd < ad:
			ad = dd
			any = e
		if not struck.has(H.ids[e]) and dd < bd:
			bd = dd
			best = e
	if best < 0 and any >= 0:
		best = any        # everyone was struck once: the round starts anew
		struck.clear()
	var q: Dictionary = f["stars"][f["k"]]
	f["k"] += 1
	q["st"] = 1
	q["t"] = 0.0
	q["sx"] = q["x"]
	q["sy"] = q["y"]
	if best >= 0:
		q["gx"] = H.x[best]
		q["gy"] = H.y[best]
		struck.append(H.ids[best])
	else:
		q["gx"] = f["x"] + U.ldx(20.0, q["a"])
		q["gy"] = f["y"] + U.ldy(14.0, q["a"])

## Schleier: a roll while the blades turn cuts along her way when it ends (ab3_on_roll, ab3_roll_end).
func _veil_step(sim) -> void:
	var hero: Hero = sim.hero
	if hero.roll_t != _roll_seen:
		_roll_seen = hero.roll_t
		if chose("veil") and _whirl_t > 0.0:
			_veil = true
			_veil_x = hero.roll_x
			_veil_y = hero.roll_y
	if not _veil or hero.dodge_timer > 0.0:
		return
	_veil = false
	var H: Horde = sim.horde
	var dmg := _blade_dmg(values(sim))
	for e in seg(H, _veil_x, _veil_y - 10.0, hero.x, hero.y - 10.0, 22.0):
		hit(sim, e, dmg, U.pdir(_veil_x, _veil_y, hero.x, hero.y))
	sim.emit(tag("ab_zap", {"x": hero.x, "y": hero.y, "cx": _veil_x, "cy": _veil_y, "r": 0.0}))

## Gravitationsbrunnen: draws normal enemies in toward its middle and strikes everyone in it every half second.
func _well(sim, f: Dictionary) -> void:
	var H: Horde = sim.horde
	f["k"] = minf(1.0, f["age"] / 0.3) * clampf((f["dur"] - f["age"]) / 0.4, 0.0, 1.0)
	var cy: float = f["y"] - 10.0
	for e in around(H, f["x"], f["y"], f["r"]):
		if boss(H, e):
			continue
		var d := U.pdist(H.x[e], H.y[e] - 10.0, f["x"], cy)
		var pull := minf(100.0 * U.DT, d)
		var a := U.pdir(H.x[e], H.y[e] - 10.0, f["x"], cy)
		var nx := H.x[e] + U.ldx(pull, a)
		var ny := H.y[e] + U.ldy(pull, a)
		if not sim.map.blocked(nx, ny, Horde.CONTACT_R):
			H.x[e] = nx
			H.y[e] = ny
	# choice ranks (spell_v2_step "gravity"): the curse marks what the well holds, twin wells share a beam
	if chose("curse"):
		for e in around(H, f["x"], f["y"], f["r"]):
			if not boss(H, e):
				H.hex_until[e] = maxf(H.hex_until[e], sim.time + 0.6)
	if f.has("beam_to"):
		f["beam_t"] -= U.DT
		if f["beam_t"] <= 0.0:
			f["beam_t"] = 0.3
			var b: Dictionary = f["beam_to"]
			for e in seg(H, f["x"], f["y"] - 10.0, b["x"], b["y"] - 10.0, 16.0):
				hit(sim, e, maxf(1.0, float(U.gm_round(f["dmg"] * 0.5))), U.pdir(f["x"], f["y"], H.x[e], H.y[e]))
			sim.emit(tag("ab_zap", {"x": b["x"], "y": b["y"], "cx": f["x"], "cy": f["y"], "r": 0.0}))
	if f["age"] >= f["next"]:
		f["next"] = f["age"] + 0.5
		for e in around(H, f["x"], f["y"], f["r"]):
			hit(sim, e, f["dmg"], U.pdir(f["x"], f["y"], H.x[e], H.y[e]))
	if f["age"] >= f["dur"] and not f.get("ended", false):
		f["ended"] = true
		_well_end(sim, f)

## The well at its end: implosion, black hole or the opposite pole (spell_gravity_end).
func _well_end(sim, f: Dictionary) -> void:
	var H: Horde = sim.horde
	if chose("implode"):
		var n := 0
		for e in around(H, f["x"], f["y"], f["r"]):
			if hit(sim, e, f["dmg"] * 2.0, 270.0):
				n += 1
		sim.emit(tag("ab_burst", {"x": f["x"], "y": f["y"], "radius": f["r"], "dir": 270.0, "shot": 0, "hit": n, "big": true, "dry": sim.map.is_dry(f["x"], f["y"])}))
	var hole := chose("hole")
	var repel := chose("repel")
	if not hole and not repel:
		return
	for e in around(H, f["x"], f["y"], f["r"]):
		if boss(H, e) or H.hp[e] <= 0.0:
			continue
		if hole and not H.is_elite(e) and H.hp[e] < H.max_hp[e] * 0.25:
			hit(sim, e, H.hp[e] * 4.0 + 10.0, 270.0)
			continue
		if repel:
			var a := U.pdir(f["x"], f["y"], H.x[e], H.y[e])
			H.knock_vx[e] = U.ldx(300.0, a)
			H.knock_vy[e] = U.ldy(300.0, a)
			H.hit_stun[e] = maxf(H.hit_stun[e], 1.0)
	if repel:
		sim.emit(tag("ab_nova", {"x": f["x"], "y": f["y"], "radius": f["r"] * 1.2, "big": false, "hit": 0, "dry": sim.map.is_dry(f["x"], f["y"])}))

## Klingenwirbel: three wind blades turn round her while it is cast; each strikes who it passes, the same enemy again
## only after a moment. A combo finish of her blade flings them out for a moment (ab3_whirl_step, ab3_on_combo).
func _whirl(sim) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var fin: int = sim.heavy.finishes
	if _finishes < 0:
		_finishes = fin
	# choice ranks (ab3_whirl_radius, ab3_on_combo): wide or tight circle, boomerang, a tornado every third finish
	var boomerang := chose("boomerang")
	var throw_s := 0.7 if boomerang else WHIRL_THROW
	if fin != _finishes:
		_finishes = fin
		if _whirl_t > 0.0:
			_throw_t = throw_s
			_combos += 1
			if chose("twister") and _combos % 3 == 0:
				var near := H.nearest(hero.x, hero.y, 360.0)
				Fields.add(self, "twister", hero.x, hero.y, 46.0, _blade_dmg(values(sim)), 3.0,
					{"dir": U.pdir(hero.x, hero.y, H.x[near], H.y[near]) if near >= 0 else 0.0})
	_veil_step(sim)
	if _whirl_t <= 0.0:
		things.clear()
		return
	_whirl_t -= U.DT
	_throw_t = maxf(0.0, _throw_t - U.DT)
	var r := 90.0 if chose("wide") else (42.0 if chose("tight") else WHIRL_R)
	if _throw_t > 0.0:
		var out := sin((1.0 - _throw_t / throw_s) * PI)
		r += out * (230.0 if boomerang else r * 1.4)
	_whirl_ang += (420.0 if chose("tight") else (160.0 if chose("wide") else WHIRL_SPIN)) * U.DT
	var v := values(sim)
	var dmg := _blade_dmg(v)
	var catcher := chose("catcher")
	for k in 3:
		var a := _whirl_ang + k * 120.0
		var bx := hero.x + U.ldx(r, a)
		var by := hero.y - 10.0 + U.ldy(r * 0.75, a)
		for e in H.in_radius(bx, by, 16.0):
			var eid := H.ids[e]
			if _lock.has(eid) and _lock[eid] > sim.time:
				continue
			_lock[eid] = sim.time + WHIRL_LOCK
			hit(sim, e, dmg, a + 90.0)
		if catcher:
			# Geschossfaenger: the blades destroy the shots of normal enemies
			sim.shots.cut_sector(sim, bx, by, 15.0, 0.0, 360.0)
	if things.is_empty():
		add_thing({"x": hero.x, "y": hero.y, "dur": 1.0e6, "look": "ring", "arcs": 3, "arc": 34.0, "rr": r, "sq": 0.75, "rot": 0.0})
	var t: Dictionary = things[0]
	t["x"] = hero.x
	t["y"] = hero.y
	t["rr"] = r
	t["rot"] = _whirl_ang - 17.0
	t["fade"] = clampf(_whirl_t / 0.2, 0.0, 1.0)
	t["age"] = 0.0
