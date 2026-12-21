class_name FormWelle
extends Form
## Form Welle: a front runs away from the hero and rolls over everything in its way (scripts/form_welle of GameMaker).
## Eight abilities share the budget of the form (once the damage D to everyone the front reaches, in an arc of 100
## degrees as far as the radius) and spend it differently; every number not typed here comes from the table "welle"
## of the data:
##   Doppelwoge (409, steel)       two fronts close behind each other
##   Flammenwoge (680, fire)       a slow wall of fire; behind it the ground glows and burns who follows
##   Erstarrte Woge (681, ice)     the wave rears up and freezes: who it caught is stuck in the ice until it breaks
##   Donnerschritt (682, bolt)     the front advances in four jumps, a row of bolts strikes at each
##   Mitreisser (683, wind)        the wave lifts normal enemies, carries them along and drops them all on one heap
##   Lawine (684, earth)           a front of rolling rocks that widens as it rolls; the rocks stay lying as rubble
##   Gnadenwoge (685, light)       runs out as damage and comes back as healing, more for every enemy it struck
##   Geisterritt (686, dark)       a row of shadow warriors storms ahead; each runs until it meets an enemy, strikes
##                                 and fades
## Bosses are never frozen, carried, staggered or pushed.

const ROCKS_SHOWN := 12           # rocks of a Lawine in the picture (its blows come from the front, not the rocks)
const RIDER_H := 14.0             # height of a shadow warrior's glow

func rows(power: float, a: int, b: int) -> Array:
	var va := values_at(power, a)
	var vb := values_at(power, b)
	var C := AbilityData.cfg("welle")
	var Da: float = va["damage"]
	var Db: float = vb["damage"]
	var out: Array = []
	match el:
		0:
			out.append(["Feuerwand", fmt(Da * C["fire_part"]), fmt(Db * C["fire_part"])])
			out.append(["Glut je halbe Sekunde", fmt(Da * C["fire_tick_part"]), fmt(Db * C["fire_tick_part"])])
			out.append(["Glut haelt", secs(C["fire_glow_s"]), secs(C["fire_glow_s"])])
		1:
			out.append(["Welle", fmt(Da * C["ice_part"]), fmt(Db * C["ice_part"])])
			out.append(["Beim Zerbrechen", fmt(Da * C["ice_break"]), fmt(Db * C["ice_break"])])
			out.append(["Das Eis haelt", secs(C["ice_s"]), secs(C["ice_s"])])
		2:
			out.append(["Jeder Blitz (vier Spruenge)", fmt(Da * C["step_part"]), fmt(Db * C["step_part"])])
		3:
			out.append(["Erfasst", fmt(Da * C["gust_part"]), fmt(Db * C["gust_part"])])
			out.append(["Sturz auf den Haufen", fmt(Da * C["gust_drop"]), fmt(Db * C["gust_drop"])])
		4:
			out.append(["Felsen", fmt(Da * C["rock_part"]), fmt(Db * C["rock_part"])])
			out.append(["Das Geroell bremst", secs(C["rock_s"]), secs(C["rock_s"])])
		5:
			out.append(["Welle", fmt(Da * C["grace_part"]), fmt(Db * C["grace_part"])])
			out.append(["Leben je Getroffenem", "%.1f" % C["grace_heal"], "%.1f" % C["grace_heal"]])
			out.append(["Hoechstens", fmt(C["grace_cap"]), fmt(C["grace_cap"])])
		6:
			out.append(["Krieger", fmt(_riders(C, a)), fmt(_riders(C, b))])
			out.append(["Jeder Hieb", fmt(Da * C["ride_part"]), fmt(Db * C["ride_part"])])
		_:
			out.append(["Zwei Wogen, jede", fmt(Da * C["two_part"]), fmt(Db * C["two_part"])])
	out.append(["Reichweite", fmt(va["radius"]), fmt(vb["radius"])])
	out.append(["Abklingzeit", secs(va["cooldown"] / 60.0), secs(vb["cooldown"] / 60.0)])
	return out

static func _riders(C: Dictionary, lv: int) -> int:
	return int(C["ride_n"]) + (int(C["ride_more"]) if lv >= 6 else 0)

func cast(sim, v: Dictionary) -> bool:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var near := H.nearest(hero.x, hero.y, v["range"])
	if near < 0:
		return false
	var C := AbilityData.cfg("welle")
	var x0 := hero.x
	var y0 := hero.y
	var aim := U.pdir(x0, y0, H.x[near], H.y[near])
	var R: float = v["radius"]
	var f := {"x": x0, "y": y0, "dir": aim, "r": R, "span": float(C["span"]), "dmg": v["damage"], "hit": {}, "t": 0.0, "st": 0,
		"rw": 0.0, "dur": C["run_s"] + 0.3, "look": "front", "k": 1.0}
	match el:
		0:
			f["dur"] = R / C["fire_speed"] + C["fire_glow_s"] + 0.3
			f["next"] = C["fire_tick"]
			f["burn_in"] = 0.0
		1:
			f["caught"] = []
			f["dur"] = C["run_s"] + C["ice_s"] + 0.5
		2:
			f["jumps"] = 0
			f["next"] = 0.08
			f["since"] = 9.0
			f["dur"] = 0.08 + C["step_n"] * C["step_gap"] + 0.4
		3:
			f["carried"] = []
			f["hx"] = x0 + U.ldx(R, aim)
			f["hy"] = y0 + U.ldy(R, aim)
			f["dur"] = R / C["gust_speed"] + 0.5
		4:
			f["next"] = 0.0
			f["dur"] = R / C["rock_speed"] + C["rock_s"] + 0.3
			f["bare"] = true
			f["rocks"] = []
		5:
			f["n"] = 0
			f["dur"] = C["run_s"] + C["grace_back_s"] + 0.3
		6:
			f["look"] = ""
			f["riders"] = []
			f["dur"] = R / C["ride_speed"] + 0.5
		_:
			f["r2"] = 0.0
			f["hit2"] = {}
			f["dur"] = C["run_s"] + C["two_gap"] + 0.3
	add_thing(f)
	if el == 4:
		for k in ROCKS_SHOWN:
			(f["rocks"] as Array).append(add_picture({"look": "rock", "x": x0, "y": y0, "r": 13.0 + roundf(hh(k, f["id"]) * 6.0), "h": 0.0,
				"k": 1.0, "spin": 0.0, "dur": f["dur"]}))
		_rocks_show(f, C)
	elif el == 6:
		var n := _riders(C, rank)
		for i in n:
			var off := (i - (n - 1) * 0.5) * float(C["ride_gap"])
			var sx := x0 + U.ldx(off, aim + 90.0) + U.ldx(10.0, aim)
			var sy := y0 + U.ldy(off, aim + 90.0) + U.ldy(10.0, aim)
			(f["riders"] as Array).append({"x": sx, "y": sy, "way": 0.0, "st": 0, "t": 0.0,
				"pic": add_picture({"look": "shot", "x": sx, "y": sy, "h": RIDER_H, "s": 0.8, "lit": 0.5, "dur": f["dur"]})})
	sim.emit(tag("ab_cast", {"x": x0, "y": y0 - 10.0, "dir": aim}))
	return true

func step(sim) -> void:
	run_things(sim, _move)

func _move(sim, f: Dictionary) -> void:
	if f.has("pic"):
		return
	var C := AbilityData.cfg("welle")
	f["t"] += U.DT
	f["k"] = clampf((f["dur"] - f["age"]) / 0.3, 0.0, 1.0)
	match el:
		0:
			_fire(sim, f, C)
		1:
			_ice(sim, f, C)
		2:
			_thunder(sim, f, C)
		3:
			_gust(sim, f, C)
		4:
			_rocks(sim, f, C)
		5:
			_grace(sim, f, C)
		6:
			_ride(sim, f, C)
		_:
			_two(sim, f, C)

## The enemies a front touches on its way from distance r0 to r1 of its origin: inside the arc of sp degrees to both
## sides of its direction. Who stands on the place of the hero counts for every direction (fm_wl_sweep).
static func sweep(H: Horde, f: Dictionary, r0: float, r1: float, sp: float) -> Array:
	var out: Array = []
	var fx0: float = f["x"]
	var fy0: float = f["y"]
	for e in around(H, fx0, fy0, r1 + 4.0):
		var dd := U.pdist(fx0, fy0, H.x[e], H.y[e])
		if dd >= r0 - Horde.CONTACT_R and dd <= r1 + Horde.CONTACT_R and (dd < 24.0 or absf(U.adiff(U.pdir(fx0, fy0, H.x[e], H.y[e]), f["dir"])) <= sp):
			out.append(e)
	return out

## The enemies the front reaches newly on that way: each only once per list `seen` (fm_wl_new).
static func fresh(H: Horde, f: Dictionary, r0: float, r1: float, sp: float, seen: Dictionary) -> Array:
	var out: Array = []
	for e in sweep(H, f, r0, r1, sp):
		if not seen.has(H.ids[e]):
			seen[H.ids[e]] = true
			out.append(e)
	return out

func _out(H: Horde, f: Dictionary, e: int) -> float:
	return U.pdir(f["x"], f["y"], H.x[e], H.y[e])

## Doppelwoge: the first front runs out; the second follows a moment later and strikes everyone once more.
func _two(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var v: float = f["r"] / C["run_s"]
	var r0: float = f["rw"]
	if f["rw"] < f["r"]:
		f["rw"] = minf(f["r"], f["rw"] + v * U.DT)
		for e in fresh(H, f, r0, f["rw"], f["span"], f["hit"]):
			hit(sim, e, f["dmg"] * C["two_part"], _out(H, f, e))
	if f["t"] < C["two_gap"] or f["r2"] >= f["r"]:
		return
	var q0: float = f["r2"]
	f["r2"] = minf(f["r"], f["r2"] + v * U.DT)
	for e in fresh(H, f, q0, f["r2"], f["span"], f["hit2"]):
		hit(sim, e, f["dmg"] * C["two_part"], _out(H, f, e))

func _burn(sim, e: int, amount: float, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	if hit(sim, e, amount, _out(H, f, e)) and H.hp[e] > 0.0:
		burn(H, e, float(U.gm_round(C["fire_burn_s"] * 60.0)), f["dmg"] * C["fire_burn_part"])

## How far from the origin the ground has stopped glowing: it glows for a while behind the wall (fm_wl_glow_in).
static func glow_in(f: Dictionary, C: Dictionary) -> float:
	return maxf(0.0, C["fire_speed"] * (f["t"] - C["fire_glow_s"]))

## Flammenwoge: the wall rolls slowly and strikes and sets alight who it reaches; the ground it passed glows on and
## burns everyone who stands on it. The glow outlives the wall.
func _fire(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var r0: float = f["rw"]
	if f["rw"] < f["r"]:
		f["rw"] = minf(f["r"], f["rw"] + C["fire_speed"] * U.DT)
		for e in fresh(H, f, r0, f["rw"], f["span"], f["hit"]):
			_burn(sim, e, f["dmg"] * C["fire_part"], f, C)
	f["burn_in"] = glow_in(f, C)
	f["wall"] = f["t"] < f["r"] / C["fire_speed"] + 0.15
	f["next"] -= U.DT
	if f["next"] > 0.0:
		return
	f["next"] += C["fire_tick"]
	var inner: float = f["burn_in"]
	if inner >= f["rw"] - 12.0:
		return
	for e in sweep(H, f, inner, f["rw"] - 12.0, f["span"]):
		_burn(sim, e, f["dmg"] * C["fire_tick_part"], f, C)

## Erstarrte Woge: the front runs out (st 0) and strikes; normal enemies it reaches freeze where they stand, a boss
## is only slowed. It stands frozen (st 1) until the ice breaks (st 2): who was caught is struck once more.
func _ice(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	if f["st"] == 0:
		var r0: float = f["rw"]
		f["rw"] = minf(f["r"], f["rw"] + f["r"] / C["run_s"] * U.DT)
		for e in fresh(H, f, r0, f["rw"], f["span"], f["hit"]):
			if not hit(sim, e, f["dmg"] * C["ice_part"], _out(H, f, e)) or H.hp[e] <= 0.0:
				continue
			if boss(H, e):
				slow(H, e, float(U.gm_round(C["ice_chill_s"] * 60.0)), C["ice_chill_boss"])
				continue
			if H.freeze_lock[e] > sim.time:
				continue           # it was frozen a moment ago
			var hold: float = C["ice_s"] + (f["r"] - f["rw"]) / (f["r"] / C["run_s"])
			freeze(H, e, hold)
			H.freeze_lock[e] = sim.time + C["ice_lock"]
			(f["caught"] as Array).append(H.ids[e])
		if f["rw"] >= f["r"]:
			f["st"] = 1
			f["t"] = 0.0
			f["frozen"] = true
		return
	if f["st"] != 1 or f["t"] < C["ice_s"]:
		return
	f["st"] = 2
	f["frozen"] = false
	f["dur"] = f["age"] + 0.4
	var mx: float = f["x"] + U.ldx(f["r"], f["dir"])
	var my: float = f["y"] + U.ldy(f["r"], f["dir"])
	sim.emit(tag("ab_burst", {"x": mx, "y": my, "radius": f["r"] * 0.35, "big": false, "dry": sim.map.is_dry(mx, my)}))
	for eid in f["caught"]:
		var c := alive(H, eid)
		if c < 0:
			continue
		sim.emit(tag("ab_drop", {"x": H.x[c], "y": H.y[c]}))
		hit(sim, c, f["dmg"] * C["ice_break"], _out(H, f, c))

## Donnerschritt: the front jumps step_n times, each time one band further out; a row of bolts strikes everyone in
## that band. Normal enemies twitch.
func _thunder(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	f["since"] += U.DT
	if f["jumps"] >= int(C["step_n"]):
		return
	f["next"] -= U.DT
	if f["next"] > 0.0:
		return
	f["next"] += C["step_gap"]
	var n_steps := int(C["step_n"])
	var r0: float = f["r"] * f["jumps"] / n_steps
	f["jumps"] += 1
	var r1: float = f["r"] * f["jumps"] / n_steps
	var row := (r0 + r1) * 0.5
	f["rw"] = row
	f["since"] = 0.0
	var n: int = 3 + f["jumps"]
	for j in n:
		var ang: float = f["dir"] + (float(j) / (n - 1) - 0.5) * 2.0 * f["span"] * 0.86
		sim.emit(tag("ab_strike", {"x": f["x"] + U.ldx(row, ang), "y": f["y"] + U.ldy(row, ang), "radius": 0.0, "big": false}))
	for e in fresh(H, f, r0, r1, f["span"], f["hit"]):
		if hit(sim, e, f["dmg"] * C["step_part"], _out(H, f, e)) and H.hp[e] > 0.0 and not boss(H, e):
			H.hit_stun[e] = maxf(H.hit_stun[e], C["step_stun"])
			shock(H, e, float(U.gm_round(C["step_stun"] * 60.0)))

func _drop(sim, f: Dictionary, e: int, C: Dictionary) -> void:
	var H: Horde = sim.horde
	H.lift[e] = 0.0
	sim.emit(tag("ab_drop", {"x": H.x[e], "y": H.y[e]}))
	if hit(sim, e, f["dmg"] * C["gust_drop"], f["dir"]) and H.hp[e] > 0.0:
		H.hit_stun[e] = maxf(H.hit_stun[e], C["gust_stun"])

## Mitreisser: the front strikes who it reaches; normal enemies ride on it (carried: the enemy, its bearing b, on)
## and drift towards the middle of its way. Where it ends they fall on one heap (hx, hy) and are struck once more.
## A wall on the way drops an enemy early.
func _gust(sim, f: Dictionary, C: Dictionary) -> void:
	if f["st"] != 0:
		return
	var H: Horde = sim.horde
	var r0: float = f["rw"]
	f["rw"] = minf(f["r"], f["rw"] + C["gust_speed"] * U.DT)
	var p: float = f["rw"] / f["r"]
	var carried: Array = f["carried"]
	for e in fresh(H, f, r0, f["rw"], f["span"], f["hit"]):
		if hit(sim, e, f["dmg"] * C["gust_part"], _out(H, f, e)) and H.hp[e] > 0.0 and not boss(H, e):
			carried.append({"e": H.ids[e], "b": _out(H, f, e), "on": true})
	for c in carried:
		if not c["on"]:
			continue
		var i := alive(H, c["e"])
		if i < 0:
			c["on"] = false
			continue
		var b: float = c["b"] + U.adiff(f["dir"], c["b"]) * p * p
		var nx: float = f["x"] + U.ldx(f["rw"], b)
		var ny: float = f["y"] + U.ldy(f["rw"], b)
		if not open(sim, nx, ny, 4.0):
			c["on"] = false           # a wall: it falls here
			_drop(sim, f, i, C)
			continue
		H.x[i] = nx
		H.y[i] = ny
		H.hit_stun[i] = maxf(H.hit_stun[i], 0.15)
		H.lift[i] = 4.0 + C["gust_lift"] * sin(p * PI)
	if f["rw"] < f["r"]:
		return
	# the end of its way: all fall on one heap
	f["st"] = 1
	f["dur"] = f["age"] + 0.4
	sim.emit(tag("ab_land", {"x": f["hx"], "y": f["hy"], "radius": C["gust_heap"] * 2.0}))
	var k := 0
	for c in carried:
		var i := alive(H, c["e"])
		if not c["on"] or i < 0:
			continue
		var gap: float = 0.0 if k == 0 else C["gust_heap"]
		var px: float = f["hx"] + U.ldx(gap, k * 67.0)
		var py: float = f["hy"] + U.ldy(gap * 0.6, k * 67.0)
		k += 1
		if open(sim, px, py, 4.0):
			H.x[i] = px
			H.y[i] = py
		c["on"] = false
		_drop(sim, f, i, C)

## How wide the Lawine is where its front stands now: narrow at the hero, the full arc at the end of its way.
static func rock_span(f: Dictionary, C: Dictionary) -> float:
	return lerpf(C["rock_span0"], f["span"], clampf(f["rw"] / f["r"], 0.0, 1.0))

## Lawine: the rocks roll out (st 0), ever wider; who they roll over is struck, staggers and is pushed on. Then they
## lie as rubble (st 1): who climbs over it is slow.
func _rocks(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	if f["st"] == 0:
		var r0: float = f["rw"]
		f["rw"] = minf(f["r"], f["rw"] + C["rock_speed"] * U.DT)
		for e in fresh(H, f, r0, f["rw"], rock_span(f, C), f["hit"]):
			var a := _out(H, f, e)
			if hit(sim, e, f["dmg"] * C["rock_part"], a) and H.hp[e] > 0.0 and not boss(H, e):
				H.hit_stun[e] = maxf(H.hit_stun[e], C["rock_stun"])
				H.knock_vx[e] = U.ldx(C["rock_push"], a)
				H.knock_vy[e] = U.ldy(C["rock_push"], a)
				sim.emit(tag("ab_drop", {"x": H.x[e], "y": H.y[e]}))
		if f["rw"] >= f["r"]:
			f["st"] = 1
			f["t"] = 0.0
			sim.emit(tag("ab_land", {"x": f["x"] + U.ldx(f["r"], f["dir"]), "y": f["y"] + U.ldy(f["r"], f["dir"]), "radius": f["r"] * 0.3}))
		_rocks_show(f, C)
		return
	_rocks_show(f, C)
	if f["t"] >= C["rock_s"]:
		return
	f["next"] -= U.DT
	if f["next"] > 0.0:
		return
	f["next"] += 0.25
	for e in sweep(H, f, f["r"] - 10.0, f["r"] + 10.0, f["span"]):
		slow(H, e, 30.0, C["rock_slow_boss"] if boss(H, e) else C["rock_slow"])

## The rocks of a Lawine on its front, hopping and turning while they roll, still once they lie.
func _rocks_show(f: Dictionary, C: Dictionary) -> void:
	var L: Array = f["rocks"]
	var n := L.size()
	var sp := rock_span(f, C)
	var rr := maxf(8.0, f["rw"])
	var roll: bool = f["st"] == 0
	for k in n:
		var q: Dictionary = L[k]
		var ang: float = f["dir"] + (float(k) / (n - 1) - 0.5) * 2.0 * sp
		q["x"] = f["x"] + U.ldx(rr, ang)
		q["y"] = f["y"] + U.ldy(rr, ang)
		q["h"] = absf(sin(f["t"] * 11.0 + k * 1.9)) * 8.0 if roll else 0.0
		if roll:
			q["spin"] = f["t"] * 8.0 + k
		q["k"] = f["k"]
		q["dur"] = f["dur"]

## Gnadenwoge: runs out and strikes (st 0, n: how many it struck); then it comes home to the hero (st 1) and heals
## her by what it brings (st 2). A wave that struck nobody brings nothing and ends where it ran out.
func _grace(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	if f["st"] == 0:
		var r0: float = f["rw"]
		f["rw"] = minf(f["r"], f["rw"] + f["r"] / C["run_s"] * U.DT)
		for e in fresh(H, f, r0, f["rw"], f["span"], f["hit"]):
			sim.emit(tag("ab_drop", {"x": H.x[e], "y": H.y[e]}))
			if hit(sim, e, f["dmg"] * C["grace_part"], _out(H, f, e)):
				f["n"] += 1
		if f["rw"] >= f["r"]:
			f["st"] = 1
			f["t"] = 0.0
			if f["n"] == 0:
				f["dur"] = f["age"] + 0.25
		return
	if f["st"] != 1 or f["n"] == 0:
		return
	f["rw"] = f["r"] * (1.0 - clampf(f["t"] / C["grace_back_s"], 0.0, 1.0))
	if f["t"] < C["grace_back_s"]:
		return
	f["st"] = 2
	f["dur"] = f["age"] + 0.3
	heal(sim, minf(C["grace_cap"], C["grace_heal"] * f["n"]))

## Geisterritt: every warrior runs straight on in its lane (st 0) until it meets an enemy no other of them has
## struck; it strikes (st 1) and fades. At the end of the way or at a wall it fades without a blow (st 2).
func _ride(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var live := false
	var stp: float = C["ride_speed"] * U.DT
	for q in f["riders"]:
		var pic: Dictionary = q["pic"]
		if q["st"] != 0:
			q["t"] += U.DT
			pic["s"] = 0.8 * clampf(1.0 - q["t"] / 0.25, 0.0, 1.0)
			if pic["s"] <= 0.0:
				pic["look"] = ""
			continue
		live = true
		var nx: float = q["x"] + U.ldx(stp, f["dir"])
		var ny: float = q["y"] + U.ldy(stp, f["dir"])
		var prey := -1
		var bd := 1.0e9
		for e in seg(H, q["x"], q["y"], nx, ny, C["ride_r"]):
			if f["hit"].has(H.ids[e]):
				continue
			var dd := U.pdist(q["x"], q["y"], H.x[e], H.y[e])
			if dd < bd:
				bd = dd
				prey = e
		q["x"] = nx
		q["y"] = ny
		pic["x"] = nx
		pic["y"] = ny
		if prey >= 0:
			f["hit"][H.ids[prey]] = true
			q["st"] = 1
			q["t"] = 0.0
			sim.emit(tag("ab_pierce", {"x": H.x[prey], "y": H.y[prey], "dir": f["dir"]}))
			hit(sim, prey, f["dmg"] * C["ride_part"], f["dir"])
			continue
		q["way"] += stp
		if q["way"] >= f["r"] or not open(sim, nx, ny, 4.0):
			q["st"] = 2
			q["t"] = 0.0
	if not live and f["st"] == 0:
		f["st"] = 1
		f["dur"] = minf(f["dur"], f["age"] + 0.35)
		for q in f["riders"]:
			q["pic"]["dur"] = minf(q["pic"]["dur"], q["pic"]["age"] + 0.35)
