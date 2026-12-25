class_name FormKette
extends Form
## Form Kette: something links several enemies or jumps from one to the next (scripts/form_kette of GameMaker). Seven
## abilities share the budget of the form (damage D to the first enemy and to each of the next ones, three jumps, one
## more at ranks 4 and 7, many more and farther from rank 6) and spend it differently; every number not typed here
## comes from the table "kette" of the data:
##   Sprungklinge (404, steel)    a blade flies to the nearest enemy and bounces on from enemy to enemy
##   Lunte (630, fire)            a fuse creeps over the ground from enemy to enemy; at its end all it linked go up
##                                one after the other
##   Kaeltebruecke (631, ice)     frost grows as a comb of crystals from enemy to enemy; the comb stays as a wall of
##                                ice and keeps the horde out
##   Kettenblitz (103, lightning) the strike jumps from enemy to enemy and shocks; from rank 6 the chain is far longer
##                                and every strike also hits those around its target (cast_chain_lightning)
##   Boeenwurf (633, wind)        a gust throws the first enemy against the second, that one against the third: skittles
##   Prellstein (634, earth)      a rock bounces heavily from enemy to enemy and grows with every impact; the last one
##                                shakes all round it
##   Sternzeichen (635, light)    lines of light link the struck into a sign; then the whole field between them flares
##   Schicksalsband (636, dark)   a dark band links the souls of five enemies: what strikes one strikes the others too
## Bosses are never thrown, pushed or staggered.

const HAND_H := 12.0              # the Kettenblitz measures its jumps this far above the feet

var sky_casts := 0                # Himmelsschlag: every third cast ends in a column (global.sky_strikes)
const FORKS := 10                 # so many splashes of a cast are shown as small forks
const LINKS_MAX := 10             # the picture shows at most so many links of one chain

func rows(power: float, a: int, b: int) -> Array:
	var va := values_at(power, a)
	var vb := values_at(power, b)
	if el == 2:
		return [["Schaden", fmt(va["damage"]), fmt(vb["damage"])],
			["Abklingzeit", secs(va["cooldown"] / 60.0), secs(vb["cooldown"] / 60.0)],
			["Ziele", str(int(va["chain_targets"])), str(int(vb["chain_targets"]))],
			["Sprungweite", fmt(va["chain_range"]), fmt(vb["chain_range"])]]
	var C := AbilityData.cfg("kette")
	var Da: float = va["damage"]
	var Db: float = vb["damage"]
	var ca := _count(va)
	var cb := _count(vb)
	var out: Array = []
	match el:
		0:
			out.append(["Explosion", fmt(Da * C["fuse_part"]), fmt(Db * C["fuse_part"])])
		1:
			out.append(["Treffer", fmt(Da * C["ice_part"]), fmt(Db * C["ice_part"])])
			ca = mini(ca, int(C["ice_cap"]) + 1)
			cb = mini(cb, int(C["ice_cap"]) + 1)
		3:
			out.append(["Aufprall", fmt(Da * C["gust_part"]), fmt(Db * C["gust_part"])])
		4:
			out.append(["Erster Aufprall", fmt(Da * C["rock_part"]), fmt(Db * C["rock_part"])])
			out.append(["Letzter ringsum", fmt(Da * C["rock_end_part"]), fmt(Db * C["rock_end_part"])])
		5:
			out.append(["Je Stern", fmt(Da * C["sign_part"]), fmt(Db * C["sign_part"])])
			out.append(["Feld", fmt(Da * C["sign_field"]), fmt(Db * C["sign_field"])])
		6:
			ca = maxi(int(C["band_n"]), ca)
			cb = maxi(int(C["band_n"]), cb)
			out.append(["Weitergabe", "%d %%" % int(C["band_total"] * 100.0), "%d %%" % int(C["band_total"] * 100.0)])
		_:
			out.append(["Schaden", fmt(Da), fmt(Db)])
	out.append(["Gegner", str(ca), str(cb)])
	out.append(["Abklingzeit", secs(va["cooldown"] / 60.0), secs(vb["cooldown"] / 60.0)])
	return out

## How many enemies a chain of an own Kette takes: its jumps plus the first (fm_cast "kette").
func _count(v: Dictionary) -> int:
	var d := AbilityData.entry(id)
	var fin: Dictionary = d.get("final", {})
	@warning_ignore("integer_division")
	var n := int(d["chain_base"]) + (int(v["level"]) - 1) / 3 + U.gm_round(float(fin.get("chain", 0.0)) * (1.0 if v["big"] else 0.0))
	return n + 1 + int(v.get("chain_extra", 0)) + int(v.get("extra", 0))    # the choice "Doppelsprung" (fmc_chain_extra), one jump of the equipment

func cast(sim, v: Dictionary) -> bool:
	if el == 2:
		return _lightning(sim, v)
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var target := H.nearest(hero.x, hero.y, v["range"])
	if target < 0:
		return false
	var C := AbilityData.cfg("kette")
	var cnt := _count(v)
	var x0 := hero.x
	var y0 := hero.y
	var f := {"x": x0, "y": y0, "dmg": v["damage"], "range": v["chain_range"], "left": cnt, "st": 0, "k": 0, "t": 0.0, "taken": [],
		"pts": [Vector2(x0, y0)], "tgt": H.ids[target], "dir": U.pdir(x0, y0, H.x[target], H.y[target]), "dur": 6.0, "look": "shot", "h": 16.0, "s": 0.55}
	match el:
		0:
			f["chain"] = _chain(H, target, cnt, v["chain_range"])
			f["linked"] = []
			f["next"] = 0.0
			f["look"] = "links"
			f["lh"] = 2.0
		1:
			f["chain"] = _chain(H, target, mini(cnt, int(C["ice_cap"]) + 1), v["chain_range"])
			f["walls"] = []
			f["look"] = "links"
			f["lh"] = 4.0
		3:
			f["ball"] = 0
			f["fx0"] = x0
			f["fy0"] = y0
			f["ft"] = 0.0
			f["s"] = 0.5
		4:
			f["hops"] = 0
			f["h"] = 0.0
			f["fx0"] = x0
			f["fy0"] = y0
			f["ft"] = 0.0
			f["r"] = C["rock_r0"]
			f["look"] = "rock"
			f["k"] = 1.0
			f["spin"] = 0.0
		5:
			f["chain"] = _chain(H, target, cnt, v["chain_range"])
			f["hull"] = []
			f["look"] = "links"
			f["lh"] = 10.0
		6:
			f["dur"] = C["band_s"] + 0.3
			f["links"] = []
			f["look"] = "links"
			f["lh"] = 22.0
			for e in _chain(H, target, maxi(int(C["band_n"]), cnt), v["chain_range"]):
				var i := H.index_of(e)
				if hit(sim, i, f["dmg"] * C["band_part"], 0.0) and H.hp[i] > 0.0:
					f["links"].append({"e": e, "hp": H.hp[i]})
			_band_points(H, f)
	var a := add_thing(f)
	sim.emit(tag("ab_cast", {"x": x0, "y": y0 - 10.0, "dir": f["dir"], "shot": a["id"]}))
	return true

## A chain of up to `count` enemy ids: the first, then each time the nearest one not yet in it within `reach` of the
## last (fm_kt_chain).
static func _chain(H: Horde, first: int, count: int, reach: float) -> Array:
	var L: Array = []
	var cur := first
	while cur >= 0 and L.size() < count:
		L.append(H.ids[cur])
		cur = next_free(H, H.x[cur], H.y[cur], reach, L)
	return L

func step(sim) -> void:
	run_things(sim, _move)

func _move(sim, f: Dictionary) -> void:
	var C := AbilityData.cfg("kette")
	f["t"] += U.DT
	match el:
		0:
			_fuse(sim, f, C)
		1:
			_ice(sim, f, C)
		3:
			_gust(sim, f, C)
		4:
			_rock(sim, f, C)
		5:
			_sign(sim, f, C)
		6:
			_band(sim, f, C)
		_:
			_blade(sim, f, C)

## Ends a chain: nothing more happens, the picture fades (fm_kt_end).
func _end(f: Dictionary, fade: float = 0.3) -> void:
	f["st"] = 9
	f["dur"] = minf(f["dur"], f["age"] + fade)
	if f["look"] != "links":
		f["look"] = ""

## Moves the head of a chain towards (gx, gy); true when it has arrived (fm_kt_move).
static func _reach(f: Dictionary, gx: float, gy: float, speed: float) -> bool:
	var dd := U.pdist(f["x"], f["y"], gx, gy)
	var stp := speed * U.DT
	if dd <= stp + 6.0:
		f["x"] = gx
		f["y"] = gy
		return true
	f["dir"] = U.pdir(f["x"], f["y"], gx, gy)
	f["x"] += U.ldx(stp, f["dir"])
	f["y"] += U.ldy(stp, f["dir"])
	return false

## The target of a head: its enemy while it lives, else the nearest one not struck yet; -1 when there is none.
func _target(H: Horde, f: Dictionary) -> int:
	var tg := alive(H, f["tgt"])
	if tg < 0:
		tg = next_free(H, f["x"], f["y"], f["range"], f["taken"])
		f["tgt"] = H.ids[tg] if tg >= 0 else 0
	return tg

## Takes the next living one of a fixed chain; -1 when the chain is done.
static func _next_of(H: Horde, f: Dictionary) -> int:
	var L: Array = f["chain"]
	while f["k"] < L.size():
		var e := alive(H, L[f["k"]])
		if e >= 0:
			return e
		f["k"] += 1
	return -1

## The points the picture links: the ones reached and the head on its way.
static func _with_head(f: Dictionary) -> void:
	var P: Array = f["pts"]
	var out: Array = P.slice(maxi(0, P.size() - LINKS_MAX))
	if f["st"] == 0:
		out.append(Vector2(f["x"], f["y"]))
	f["show"] = out

## Sprungklinge: flies to its target, strikes it and turns to the nearest enemy it has not struck yet, as long as it
## has jumps left. A target that died on the way is replaced (fm_kt_blade).
func _blade(sim, f: Dictionary, C: Dictionary) -> void:
	if f["st"] != 0:
		return
	var H: Horde = sim.horde
	var tg := _target(H, f)
	if tg < 0:
		_end(f)
		return
	if not _reach(f, H.x[tg], H.y[tg], C["blade_speed"]):
		return
	(f["taken"] as Array).append(H.ids[tg])
	(f["pts"] as Array).append(Vector2(H.x[tg], H.y[tg]))
	f["left"] -= 1
	hit(sim, tg, f["dmg"], f["dir"])
	sim.emit(tag("ab_pierce", {"x": H.x[tg], "y": H.y[tg], "dir": f["dir"]}))
	var nx := next_free(H, f["x"], f["y"], f["range"], f["taken"]) if f["left"] > 0 else -1
	f["tgt"] = H.ids[nx] if nx >= 0 else 0
	if nx < 0:
		_end(f)

## Lunte: the spark creeps from the hero to the first enemy of its chain and on to the next ones (st 0); every enemy it
## reaches is linked. At the end all linked go up one after the other (st 1): each takes the blast, those beside it a
## part of it, and all of them burn (fm_kt_fuse).
func _fuse(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	if f["st"] == 0:
		var e := _next_of(H, f)
		if e < 0:
			if (f["linked"] as Array).is_empty():
				_end(f)
				return
			f["st"] = 1
			f["k"] = 0
			f["next"] = C["fuse_gap"]
			_with_head(f)
			return
		if _reach(f, H.x[e], H.y[e], C["fuse_speed"]):
			(f["linked"] as Array).append(H.ids[e])
			(f["pts"] as Array).append(Vector2(H.x[e], H.y[e]))
			f["k"] += 1
		_with_head(f)
		return
	if f["st"] != 1:
		return
	f["next"] -= U.DT
	if f["next"] > 0.0:
		return
	f["next"] += C["fuse_gap"]
	var k: int = f["k"]
	var p: Vector2 = f["pts"][k + 1]
	var me := -1
	f["k"] += 1
	var e := alive(H, f["linked"][k])
	if e >= 0:
		p = Vector2(H.x[e], H.y[e])
		me = H.ids[e]
		_burn(sim, e, f["dmg"] * C["fuse_part"], f, C)
	var n := 0
	for o in around(H, p.x, p.y, C["fuse_r"]):
		if H.ids[o] != me:
			_burn(sim, o, f["dmg"] * C["fuse_splash"], f, C)
			n += 1
	# the fuse is burnt up to here
	f["show"] = (f["pts"] as Array).slice(k + 1)
	sim.emit(tag("ab_burst", {"x": p.x, "y": p.y, "radius": C["fuse_r"], "dir": 0.0, "shot": f["id"], "hit": n + 1, "big": false, "dry": sim.map.is_dry(p.x, p.y)}))
	if f["k"] >= (f["linked"] as Array).size():
		_end(f, 0.45)
		f["show"] = []

func _burn(sim, e: int, amount: float, f: Dictionary, C: Dictionary) -> void:
	if hit(sim, e, amount, 0.0):
		burn(sim.horde, e, float(U.gm_round(C["fuse_burn_s"] * 60.0)), f["dmg"] * C["fuse_burn_part"])

func _chill(H: Horde, e: int, C: Dictionary) -> void:
	slow(H, e, float(U.gm_round(C["ice_chill_s"] * 60.0)), C["ice_chill_boss"] if boss(H, e) else C["ice_chill"])

## Kaeltebruecke: the frost grows from the hero to the first enemy and on from enemy to enemy (st 0): each is struck
## and slowed, and between two of them a wall of ice stands up. Then the walls stay (st 1): a normal enemy that
## touches one is pushed back from it and slowed (fm_kt_ice).
func _ice(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	if f["st"] == 0:
		var e := _next_of(H, f)
		if e < 0:
			if (f["walls"] as Array).is_empty():
				_end(f, 0.4)
				f["show"] = []
				return
			f["st"] = 1
			f["t"] = 0.0
			f["dur"] = f["age"] + C["ice_wall_s"] + 0.4
		elif _reach(f, H.x[e], H.y[e], C["ice_speed"]):
			var P: Array = f["pts"]
			if P.size() > 1:
				var q: Vector2 = P[P.size() - 1]
				(f["walls"] as Array).append([q.x, q.y, H.x[e], H.y[e]])
			P.append(Vector2(H.x[e], H.y[e]))
			f["k"] += 1
			sim.emit(tag("ab_pierce", {"x": H.x[e], "y": H.y[e], "dir": f["dir"]}))
			if hit(sim, e, f["dmg"] * C["ice_part"], f["dir"]) and H.hp[e] > 0.0:
				_chill(H, e, C)
	# the picture: the frost track to the first enemy, then the walls between the enemies
	var show: Array = (f["pts"] as Array).slice(1) if (f["pts"] as Array).size() > 1 else []
	if f["st"] == 0:
		show = (f["pts"] as Array).duplicate()
		show.append(Vector2(f["x"], f["y"]))
	f["show"] = show.slice(maxi(0, show.size() - LINKS_MAX))
	f["fade"] = clampf((C["ice_wall_s"] + 0.4 - f["t"]) / 0.4, 0.0, 1.0) if f["st"] == 1 else 1.0
	if f["st"] == 1 and f["t"] > C["ice_wall_s"]:
		return
	for s in f["walls"]:
		var dx: float = s[2] - s[0]
		var dy: float = s[3] - s[1]
		var wl := maxf(1.0, sqrt(dx * dx + dy * dy))
		for e in seg(H, s[0], s[1], s[2], s[3], C["ice_w"]):
			if boss(H, e):
				continue
			_chill(H, e, C)
			var side := signf((H.x[e] - s[0]) * dy - (H.y[e] - s[1]) * dx)
			if side == 0.0:
				side = 1.0
			H.knock_vx[e] = side * dy / wl * C["ice_push"]
			H.knock_vy[e] = -side * dx / wl * C["ice_push"]

## Boeenwurf: the gust flies to its first enemy and strikes it (st 0). A normal enemy it struck becomes its ball: it
## is thrown at the nearest enemy not yet struck (st 1); as it lands there, both are struck, and that one is thrown
## on. The last ball is thrown a short way on (fm_kt_gust).
func _gust(sim, f: Dictionary, C: Dictionary) -> void:
	if f["st"] > 1:
		return
	var H: Horde = sim.horde
	if f["st"] == 1:
		var b := alive(H, f["ball"])
		if b < 0:
			f["ball"] = 0
			f["st"] = 0
		else:
			f["ft"] += U.DT
			var u := minf(1.0, f["ft"] / C["gust_fly"])
			var tg := alive(H, f["tgt"])
			if tg >= 0:
				f["gx"] = H.x[tg] - U.ldx(10.0, f["dir"])
				f["gy"] = H.y[tg] - U.ldy(10.0, f["dir"])
			H.x[b] = lerpf(f["fx0"], f["gx"], u)
			H.y[b] = lerpf(f["fy0"], f["gy"], u)
			H.hit_stun[b] = maxf(H.hit_stun[b], 0.2)
			H.lift[b] = sin(u * PI) * 18.0
			f["x"] = H.x[b]
			f["y"] = H.y[b]
			if u < 1.0:
				return
			H.lift[b] = 0.0
			sim.emit(tag("ab_pierce", {"x": f["gx"], "y": f["gy"], "dir": f["dir"]}))
			hit(sim, b, f["dmg"] * C["gust_part"], f["dir"])
			if tg < 0:
				_end(f)
				return
			f["ball"] = 0
			f["st"] = 0
			f["look"] = "shot"
	var tg := _target(H, f)
	if tg < 0:
		_end(f)
		return
	if not _reach(f, H.x[tg], H.y[tg], C["gust_speed"]):
		return
	(f["taken"] as Array).append(H.ids[tg])
	(f["pts"] as Array).append(Vector2(H.x[tg], H.y[tg]))
	f["left"] -= 1
	sim.emit(tag("ab_pierce", {"x": H.x[tg], "y": H.y[tg], "dir": f["dir"]}))
	var ok := hit(sim, tg, f["dmg"] * C["gust_part"], f["dir"]) and H.hp[tg] > 0.0
	var nx := next_free(H, H.x[tg], H.y[tg], f["range"], f["taken"]) if f["left"] > 0 else -1
	if ok and not boss(H, tg):
		f["ball"] = H.ids[tg]
		f["fx0"] = H.x[tg]
		f["fy0"] = H.y[tg]
		f["ft"] = 0.0
		f["st"] = 1
		f["tgt"] = H.ids[nx] if nx >= 0 else 0
		if nx >= 0:
			f["dir"] = U.pdir(H.x[tg], H.y[tg], H.x[nx], H.y[nx])
		f["gx"] = H.x[tg] + U.ldx(C["gust_last"], f["dir"])
		f["gy"] = H.y[tg] + U.ldy(C["gust_last"], f["dir"])
		if nx < 0 and sim.map.blocked(f["gx"], f["gy"], 12.0):
			# the last one is thrown on a short way, but never into a wall
			f["gx"] = H.x[tg]
			f["gy"] = H.y[tg]
		f["look"] = ""        # the thrown enemy is the picture now
		return
	f["tgt"] = H.ids[nx] if nx >= 0 else 0
	if nx < 0:
		_end(f)

## Prellstein: the rock flies in a high arc to its target (every hop takes the same time), strikes it, grows and hops
## on to the nearest enemy it has not struck yet. Its last impact shakes all round it (fm_kt_rock).
func _rock(sim, f: Dictionary, C: Dictionary) -> void:
	if f["st"] != 0:
		f["k"] = maxf(0.0, f["k"] - U.DT / 0.4)
		return
	var H: Horde = sim.horde
	var tg := alive(H, f["tgt"])
	if tg < 0:
		tg = next_free(H, f["x"], f["y"], f["range"], f["taken"])
		if tg < 0:
			_rock_end(sim, f, C)
			return
		f["tgt"] = H.ids[tg]
		f["fx0"] = f["x"]
		f["fy0"] = f["y"]
		f["ft"] = 0.0
	f["ft"] += U.DT
	var u := minf(1.0, f["ft"] / C["rock_fly"])
	var ox: float = f["x"]
	f["x"] = lerpf(f["fx0"], H.x[tg], u)
	f["y"] = lerpf(f["fy0"], H.y[tg], u)
	f["h"] = sin(u * PI) * (30.0 + f["hops"] * 4.0)
	f["spin"] += (f["x"] - ox) / maxf(1.0, f["r"])
	if u < 1.0:
		return
	f["h"] = 0.0
	(f["taken"] as Array).append(H.ids[tg])
	(f["pts"] as Array).append(Vector2(H.x[tg], H.y[tg]))
	f["left"] -= 1
	hit(sim, tg, f["dmg"] * (C["rock_part"] + C["rock_grow"] * f["hops"]), U.pdir(f["fx0"], f["fy0"], H.x[tg], H.y[tg]))
	f["hops"] += 1
	f["r"] = C["rock_r0"] + C["rock_r_grow"] * f["hops"]
	sim.emit(tag("ab_land", {"x": f["x"], "y": f["y"], "radius": f["r"] * 2.0}))
	var nx := next_free(H, f["x"], f["y"], f["range"], f["taken"]) if f["left"] > 0 else -1
	f["tgt"] = H.ids[nx] if nx >= 0 else 0
	if nx < 0:
		_rock_end(sim, f, C)
		return
	f["fx0"] = f["x"]
	f["fy0"] = f["y"]
	f["ft"] = 0.0

func _rock_end(sim, f: Dictionary, C: Dictionary) -> void:
	f["st"] = 1
	f["dur"] = f["age"] + 0.5
	if f["hops"] == 0:
		return            # it never struck: no quake
	var H: Horde = sim.horde
	for e in around(H, f["x"], f["y"], C["rock_end_r"]):
		if hit(sim, e, f["dmg"] * C["rock_end_part"], U.pdir(f["x"], f["y"], H.x[e], H.y[e])) and H.hp[e] > 0.0 and not boss(H, e):
			H.hit_stun[e] = maxf(H.hit_stun[e], C["rock_stun"])
	sim.emit(tag("ab_burst", {"x": f["x"], "y": f["y"], "radius": C["rock_end_r"], "dir": 0.0, "shot": f["id"], "hit": 1, "big": true, "dry": sim.map.is_dry(f["x"], f["y"])}))

## The convex hull of points, counter-clockwise (fm_kt_hull, monotone chain).
static func hull(P: Array) -> Array:
	var Q: Array = P.duplicate()
	Q.sort_custom(func(a, b): return a.x < b.x if a.x != b.x else a.y < b.y)
	var n := Q.size()
	if n < 3:
		return Q
	var H: Array = []
	for i in n:
		while H.size() >= 2 and _turn(H[H.size() - 2], H[H.size() - 1], Q[i]) <= 0.0:
			H.pop_back()
		H.append(Q[i])
	var lo := H.size() + 1
	for i in range(n - 2, -1, -1):
		while H.size() >= lo and _turn(H[H.size() - 2], H[H.size() - 1], Q[i]) <= 0.0:
			H.pop_back()
		H.append(Q[i])
	H.pop_back()
	return H

static func _turn(a: Vector2, b: Vector2, c: Vector2) -> float:
	return (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x)

## True when the point lies inside the convex hull or within pad of its rim (fm_kt_inside).
static func inside(Hl: Array, p: Vector2, pad: float) -> bool:
	var n := Hl.size()
	if n == 0:
		return false
	if n == 1:
		return p.distance_to(Hl[0]) <= pad
	var ins := n >= 3
	for i in n:
		var a: Vector2 = Hl[i]
		var b: Vector2 = Hl[(i + 1) % n]
		if Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p) <= pad:
			return true
		if ins and _turn(a, b, p) < 0.0:
			ins = false
	return ins

## Sternzeichen: the line of light runs from the hero to the first enemy and on from enemy to enemy (st 0): each is
## struck lightly and becomes a star of the sign. When the sign is whole it waits a blink (st 1), then the field
## between its stars flares (st 2): everyone in it or on its lines is struck (fm_kt_sign).
func _sign(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	if f["st"] == 0:
		var e := _next_of(H, f)
		if e < 0:
			var P: Array = (f["pts"] as Array).slice(1)
			if P.is_empty():
				_end(f)
				f["show"] = []
				return
			f["hull"] = hull(P)
			f["st"] = 1
			f["t"] = 0.0
			f["show"] = P
			return
		if _reach(f, H.x[e], H.y[e], C["sign_speed"]):
			(f["pts"] as Array).append(Vector2(H.x[e], H.y[e]))
			f["k"] += 1
			sim.emit(tag("ab_pierce", {"x": H.x[e], "y": H.y[e], "dir": f["dir"]}))
			hit(sim, e, f["dmg"] * C["sign_part"], f["dir"])
		_with_head(f)
		return
	if f["st"] != 1 or f["t"] < C["sign_wait"]:
		return
	f["st"] = 2
	f["dur"] = f["age"] + 0.5
	var Hl: Array = f["hull"]
	var n := Hl.size()
	var c := Vector2.ZERO
	for p in Hl:
		c += p / n
	var far := 0.0
	for p in Hl:
		far = maxf(far, c.distance_to(p))
	var pad: float = C["sign_alone_r"] if n == 1 else C["sign_line_w"]
	var hits := 0
	for e in around(H, c.x, c.y, far + pad + 20.0):
		if inside(Hl, Vector2(H.x[e], H.y[e]), pad + H.body_r[e]):
			hit(sim, e, f["dmg"] * C["sign_field"], 270.0)
			hits += 1
	var pts := PackedVector2Array()
	for p in Hl:
		pts.append(p)
	sim.emit(tag("ab_flare", {"x": c.x, "y": c.y, "radius": far + pad, "points": pts, "hit": hits}))
	f["show"] = []

## Schicksalsband: as long as it lasts, a fixed part of the life a linked enemy has lost since the step before is
## spread evenly over the other linked ones (more links reach farther, they do not multiply the damage). hp: the life
## of each as it was counted last; what the band itself takes is not passed on again (fm_kt_band).
func _band(sim, f: Dictionary, C: Dictionary) -> void:
	if f["st"] != 0:
		return
	var H: Horde = sim.horde
	var L: Array = f["links"]
	var k := L.size() - 1
	while k >= 0:
		if H.index_of(L[k]["e"]) < 0:
			L.remove_at(k)
		k -= 1
	_band_points(H, f)
	if f["t"] >= C["band_s"] or L.size() < 2:
		_end(f, 0.3)
		f["show"] = []
		return
	var n := L.size()
	var loss: Array = []
	var any := false
	for q in L:
		var now := maxf(0.0, H.hp[H.index_of(q["e"])])
		var l: float = q["hp"] - now if now < q["hp"] else 0.0
		loss.append(l)
		any = any or l > 0.0
		q["hp"] = now
	if not any:
		return
	for i in n:
		var sum := 0.0
		for j in n:
			if j != i:
				sum += loss[j]
		var q: Dictionary = L[i]
		var e := alive(H, q["e"])
		if sum <= 0.0 or e < 0:
			continue
		dmg(sim, e, sum * C["band_total"] / (n - 1), 270.0)
		q["hp"] = maxf(0.0, H.hp[e])
		sim.emit(tag("ab_pierce", {"x": H.x[e], "y": H.y[e], "dir": 270.0}))

static func _band_points(H: Horde, f: Dictionary) -> void:
	var out: Array = []
	for q in f["links"]:
		var i := H.index_of(q["e"])
		if i >= 0 and out.size() < LINKS_MAX:
			out.append(Vector2(H.x[i], H.y[i]))
	f["show"] = out
	if out.size() > 0:
		f["x"] = out[0].x
		f["y"] = out[0].y

# ---------------------------------------------------------------- Kettenblitz (103)

## The strike jumps from enemy to enemy, never twice to the same one; every one struck is shocked; from rank 6 the
## chain is far longer and every strike also hits the enemies around its target (cast_chain_lightning).
func _lightning(sim, v: Dictionary) -> bool:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var target := H.nearest(hero.x, hero.y, v["range"])
	if target < 0:
		return false
	var d := AbilityData.entry(id)
	var shock_steps := float(U.gm_round(d["shock_time"]))
	var splash: float = v["splash"]
	var part := AbilityData.rule("chain_splash_part")
	var hop: float = v["chain_range"]
	var damage: float = v["damage"]
	if chose("cell"):
		# Gewitterzelle: a cloud over the target throws bolts for 4 s instead of the chain
		Fields.add(self, "cell", H.x[target], H.y[target], 150.0, maxf(1.0, float(U.gm_round(damage * 0.6))), 4.0)
		sim.emit(tag("ab_cast", {"x": hero.x, "y": hero.y - 10.0, "dir": U.pdir(hero.x, hero.y, H.x[target], H.y[target]), "shot": 0}))
		return true
	# Gabelung: every jump splits once (75 % each); Leiter: enemies under a state first, struck twice as hard
	var fork := chose("fork")
	var ladder := chose("ladder")
	var k := 0.75 if fork else 1.0
	var last := Vector2(H.x[target], H.y[target])
	var first := target
	var visited: Array = []
	var points := PackedVector2Array()
	var forks := PackedVector3Array()              # picture: the first enemies a strike splashed on (index of the strike, x, y)
	var ax := hero.x
	var ay := hero.y - HAND_H
	for n in int(v["chain_targets"]):
		if target < 0 or H.hp[target] <= 0.0 or not H.visible(target):
			break
		var bx := H.x[target]
		var by := H.y[target] - HAND_H
		var dir := U.pdir(ax, ay, bx, by)
		visited.append(H.ids[target])
		points.append(Vector2(bx, H.y[target]))
		last = Vector2(bx, H.y[target])
		dmg(sim, target, damage * k * (2.0 if ladder and status_on(sim, target) else 1.0), dir)
		shock(H, target, shock_steps)
		if splash > 0.0:
			for s in H.in_radius(bx, by, splash):
				if s != target:
					dmg(sim, s, damage * part, U.pdir(bx, by, H.x[s], H.y[s] - HAND_H))
					if forks.size() < FORKS:
						forks.append(Vector3(points.size() - 1, H.x[s], H.y[s]))
		ax = bx
		ay = by
		var next := _next_two(sim, H, ax, ay, hop, ladder, visited)
		var second := next.y
		if fork and second >= 0 and H.hp[second] > 0.0:
			dmg(sim, second, damage * k * 0.5, U.pdir(ax, ay, H.x[second], H.y[second] - HAND_H))
			if forks.size() < FORKS:
				forks.append(Vector3(points.size() - 1, H.x[second], H.y[second]))
		target = next.x
	sim.emit(tag("ab_chain", {"x": hero.x, "y": hero.y, "points": points, "forks": forks, "big": v["big"], "splash": splash}))
	_after(sim, last.x, last.y, first, damage)
	return true

## The next of the chain: the nearest enemy in the picture that was not struck yet, within one jump, and the second
## nearest (x, y; -1 without one). A long chain asks this dozens of times in one step: the lists are fetched once here.
static func _next_two(sim, H: Horde, ax: float, ay: float, hop: float, ladder: bool, visited: Array) -> Vector2i:
	var hp := H.hp
	var xs := H.x
	var ys := H.y
	var ids := H.ids
	var next := -1
	var best := hop * 2.0 + 0.001
	var second := -1
	var best2 := best
	for i in H.count:
		if hp[i] <= 0.0:
			continue
		var dx := xs[i] - ax
		var dy := ys[i] - HAND_H - ay
		if absf(dx) > hop or absf(dy) > hop:
			continue
		var dist := sqrt(dx * dx + dy * dy)
		if dist > hop or visited.has(ids[i]) or not H.visible(i):
			continue
		if ladder and status_on(sim, i):
			dist *= 0.5
		if dist < best:
			best2 = best
			second = next
			best = dist
			next = i
		elif dist < best2:
			best2 = dist
			second = i
	return Vector2i(next, second)

# ---------------------------------------------------------------- choice ranks of the Kettenblitz (spell_variants)

## After a cast (chain or storm cell): a ball lightning at the end, every third cast a column from the sky
## (spell_lightning_after).
func _after(sim, x: float, gy: float, target: int, damage: float) -> void:
	if chose("ball"):
		Fields.add(self, "orb", x, gy, 60.0, maxf(1.0, float(U.gm_round(damage * 0.5))), 3.0)
	if chose("sky"):
		sky_casts += 1
		if sky_casts % 3 == 0:
			var H: Horde = sim.horde
			var tx := H.x[target] if target >= 0 and H.hp[target] > 0.0 else x
			var ty := H.y[target] if target >= 0 and H.hp[target] > 0.0 else gy
			var n := area(sim, tx, ty, 120.0, float(U.gm_round(damage * 2.5)))
			sim.emit(tag("ab_strike", {"x": tx, "y": ty, "radius": 120.0, "big": true, "hit": n}))

## One bolt of the storm cell on an enemy: the ladder doubles it on one under a state, the fork splits it once
## (spell_lightning_strike).
func field_hit(sim, t: Dictionary, _x: float, _y: float) -> void:
	if t["kind"] != "cell":
		return
	var H: Horde = sim.horde
	var e: int = t["e"]
	if e < 0 or H.hp[e] <= 0.0:
		return
	var amount: float = t["dmg"] * (2.0 if chose("ladder") and status_on(sim, e) else 1.0)
	hit(sim, e, amount, 270.0)
	shock(H, e, float(U.gm_round(AbilityData.entry(id)["shock_time"])))
	sim.emit(tag("ab_strike", {"x": H.x[e], "y": H.y[e], "radius": 30.0, "big": false, "hit": 1}))
	if chose("fork"):
		for n in H.in_radius(H.x[e], H.y[e] - 12.0, 90.0):
			if n != e:
				hit(sim, n, amount * 0.5, U.pdir(H.x[e], H.y[e], H.x[n], H.y[n]))
				break

## The storm cell ends: what follows a cast follows it.
func field_end(sim, t: Dictionary) -> void:
	if t["kind"] == "cell":
		_after(sim, t["x"], t["y"], -1, t["dmg"] / 0.6)
