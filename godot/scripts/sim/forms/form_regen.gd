class_name FormRegen
extends Form
## Form Regen: things fall from the sky on a place (scripts/form_regen of GameMaker). Seven abilities share the budget of
## the form (N impacts, three at rank 1 and more with the rank, each strikes everyone in a small circle with the damage
## D) and spend it differently; every number not typed here comes from the table "regen" of the data:
##   Klingenregen (406, steel)    blades fall one after the other, each on one enemy round the target
##   Feuerstern (650, fire)       one single big meteor: it falls, a huge blast, and the crater burns
##   Hagelschlag (651, ice)       very many small hailstones; where they lie the ground is slick: enemies slip and hardly
##                                get on
##   Sturmwolke (652, lightning)  the cloud hangs over the hero and goes with her: who comes too near gets a bolt
##   Schraegregen (653, wind)     wind sickles sail down at a slant, touch down and glide on flat through the horde
##   Geroellhalde (654, earth)    rocks fall at the near rim of the place and roll across it: who stands in the way is
##                                rolled over
##   Sternenfall (113, light)     stars strike one after the other round the target; from rank 6 the enemies seen all
##                                over the picture, quicker (spell_v2_cast "meteor")
##   Neumond (656, dark)          a black moon sinks slowly over the place and draws the enemies under it; then it strikes
## Bosses are never drawn in, pushed or staggered.

const SKY := 220.0                # what falls starts so high over its place (art pixels)

func rows(power: float, a: int, b: int) -> Array:
	var va := values_at(power, a)
	var vb := values_at(power, b)
	var C := AbilityData.cfg("regen")
	var Da: float = va["damage"]
	var Db: float = vb["damage"]
	var na := maxi(1, int(va["stages"]))
	var nb := maxi(1, int(vb["stages"]))
	var out: Array = []
	match el:
		0:
			out.append(["Einschlag", fmt(Da * na * C["star_part"]), fmt(Db * nb * C["star_part"])])
			out.append(["Krater brennt", secs(C["star_burn_s"]), secs(C["star_burn_s"])])
		1:
			out.append(["Hagelkoerner", str(na * int(C["hail_per"])), str(nb * int(C["hail_per"]))])
			out.append(["Je Korn", fmt(Da * C["hail_part"]), fmt(Db * C["hail_part"])])
		2:
			out.append(["Blitze", str(na * int(C["cloud_per"])), str(nb * int(C["cloud_per"]))])
			out.append(["Je Blitz", fmt(Da * C["cloud_part"]), fmt(Db * C["cloud_part"])])
		3:
			out.append(["Windsicheln", str(na), str(nb)])
			out.append(["Je Sichel", fmt(Da * C["sickle_part"]), fmt(Db * C["sickle_part"])])
		4:
			out.append(["Felsen", str(na), str(nb)])
			out.append(["Aufschlag", fmt(Da * C["scree_part"]), fmt(Db * C["scree_part"])])
			out.append(["Ueberrollt", fmt(Da * C["scree_roll_part"]), fmt(Db * C["scree_roll_part"])])
		5:
			out.append(["Schaden", fmt(Da), fmt(Db)])
			out.append(["Einschlaege", str(na), str(nb)])
			out.append(["Radius", fmt(va["radius"]), fmt(vb["radius"])])
		6:
			out.append(["Aufschlag", fmt(Da * na * C["moon_part"]), fmt(Db * nb * C["moon_part"])])
			out.append(["Sinkt", secs(C["moon_s"]), secs(C["moon_s"])])
		_:
			out.append(["Klingen", str(na), str(nb)])
			out.append(["Je Klinge", fmt(Da * C["blade_part"]), fmt(Db * C["blade_part"])])
	out.append(["Abklingzeit", secs(va["cooldown"] / 60.0), secs(vb["cooldown"] / 60.0)])
	return out

func cast(sim, v: Dictionary) -> bool:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var target := H.nearest(hero.x, hero.y, v["range"])
	if target < 0:
		return false
	var C := AbilityData.cfg("regen")
	var tx := H.x[target]
	var ty := H.y[target]
	var aim := U.pdir(hero.x, hero.y, tx, ty)
	var n := maxi(1, int(v["stages"]))
	var r: float = v["radius"]
	var f := add_thing({"x": tx, "y": ty, "dmg": v["damage"], "r": r, "n": n, "dur": 6.0, "st": 0, "dir": aim, "drops": [],
		"show": [], "look": "dots"})
	var sd: float = f["id"]
	f["ds"] = 0.16 if el == 1 else 0.32
	match el:
		0:
			f["R"] = r * C["star_r"]
			f["next"] = C["star_tick"]
			f["dur"] = C["star_wait"] + C["star_burn_s"] + 0.5
			f["look"] = "shot"
			f["s"] = 1.6
			f["gx"] = tx
			f["gy"] = ty
			_star_fall(f, C)
		1:
			f["R"] = r * C["hail_area"]
			var m := n * int(C["hail_per"])
			for i in m:
				var ang := hh(i, sd) * 360.0
				var rr: float = f["R"] * sqrt(hh(i + m, sd))
				f["drops"].append({"x": tx + U.ldx(rr, ang), "y": ty + U.ldy(rr, ang), "at": (i + hh(i + 2 * m, sd) * 0.8) / m * C["hail_s"],
					"aimed": i % 2 == 1, "set": false, "done": false})
			f["slip"] = 0.0
			f["dur"] = C["hail_s"] + C["hail_fall"] + C["hail_ice_s"] + 0.5
		2:
			f["R"] = r * C["cloud_r"]
			f["x"] = hero.x
			f["y"] = hero.y
			f["left"] = n * int(C["cloud_per"])
			f["gap"] = C["cloud_s"] / f["left"]
			f["next"] = 0.3
			f["lock"] = {}
			f["dur"] = C["cloud_s"] + 0.5
			f["look"] = "shot"
			f["h"] = C["cloud_h"]
			f["s"] = 1.5
		3:
			for i in n:
				@warning_ignore("integer_division")
				var back := 46.0 + (i / 5) * 10.0
				var off := ((i % 5) - 2) * 20.0 + (hh(i, sd) - 0.5) * 8.0
				var px := tx - U.ldx(back, aim) + U.ldx(off, aim + 90.0)
				var py := ty - U.ldy(back, aim) + U.ldy(off, aim + 90.0)
				f["drops"].append({"x": px, "y": py, "dir": aim + ((i % 5) - 2) * 3.0, "at": i * C["sickle_gap"], "way": 0.0, "st": 0, "hit": {}})
			f["dur"] = n * C["sickle_gap"] + C["sickle_fall"] + C["sickle_len"] / C["sickle_speed"] + 0.4
		4:
			f["R"] = r * C["scree_roll"]
			f["len"] = f["R"] * 2.0
			for i in n:
				@warning_ignore("integer_division")
				var back: float = f["R"] + (i / 5) * 16.0
				var off: float = ((i % 5) - 2) * f["R"] * 0.38 + (hh(i, sd) - 0.5) * 10.0
				var px := tx - U.ldx(back, aim) + U.ldx(off, aim + 90.0)
				var py := ty - U.ldy(back, aim) + U.ldy(off, aim + 90.0)
				f["drops"].append({"x": px, "y": py, "at": i * C["scree_gap"], "way": 0.0, "st": 0, "hit": {},
					"rad": 9.0 + U.gm_round(hh(i + 9, sd) * 5.0), "pic": null})
			f["dur"] = n * C["scree_gap"] + C["scree_fall"] + f["len"] / C["scree_speed"] + 0.9
			f["look"] = ""
		5:
			_stars(sim, f, v, target)
		6:
			f["R"] = r * C["moon_r"]
			f["pull"] = r * C["moon_pull_r"]
			f["dur"] = C["moon_s"] + 0.6
			f["look"] = "shot"
			f["s"] = 1.9
			f["h"] = SKY
		_:
			var L: Array = []
			for e in around(H, tx, ty, C["blade_reach"]):
				L.append([U.pdist(H.x[e], H.y[e], tx, ty), H.ids[e]])
			L.sort_custom(func(p, q): return p[0] < q[0] if p[0] != q[0] else p[1] < q[1])
			var m := L.size()
			for i in n:
				var eid: int = L[i % m][1] if m > 0 else 0
				var e := alive(H, eid)
				f["drops"].append({"e": eid, "x": H.x[e] if e >= 0 else tx + U.ldx(24.0, i * 137.0), "y": H.y[e] if e >= 0 else ty + U.ldy(16.0, i * 137.0),
					"at": 0.1 + i * C["blade_gap"], "st": 0})
			f["dur"] = 0.1 + n * C["blade_gap"] + C["blade_fall"] + 0.6
	sim.emit(tag("ab_cast", {"x": hero.x, "y": hero.y - 10.0, "dir": aim}))
	return true

## Sternenfall: the places it strikes. From rank 6 the enemies seen in the picture at the moment of the cast, spread
## over the list, quicker; else round the target, one after the other (spell_v2_cast, spell_meteor_point).
func _stars(sim, f: Dictionary, v: Dictionary, target: int) -> void:
	var H: Horde = sim.horde
	f["gap"] = 0.35
	f["ticks"] = 0
	f["pts"] = []
	var n: int = f["n"]
	if v["spread"]:
		var vr := U.view_rect(sim.hero.x, sim.hero.y, 24.0)
		var seen: Array = []
		for i in H.count:
			if H.hp[i] > 0.0 and vr.has_point(Vector2(H.x[i], H.y[i] - 10.0)):
				seen.append(Vector2(H.x[i], H.y[i]))
		for k in mini(seen.size(), n):
			f["pts"].append(seen[int(floor(fposmod(k * 0.6180339887, 1.0) * seen.size()))])
		f["gap"] = 0.16
	# choice ranks (spell_variant_cast): Schauer twice as many at half strength, Komet one big impact
	if chose("shower"):
		n *= 2
		f["dmg"] = maxf(1.0, float(U.gm_round(f["dmg"] * 0.5)))
		f["gap"] *= 0.6
	if chose("comet"):
		f["r"] *= 2.2
		f["dmg"] = float(U.gm_round(f["dmg"] * n * 0.8))
		n = 1
	f["n"] = n
	if (f["pts"] as Array).is_empty():
		var aim := U.pdir(sim.hero.x, sim.hero.y - 10.0, H.x[target], H.y[target] - 10.0)
		for k in n:
			f["pts"].append(Vector2(H.x[target] + U.ldx(k * 32.0, aim + k * 137.0), H.y[target] + U.ldy(k * 32.0, aim + k * 137.0)))
	if chose("ring"):
		# Sternenkreis: the stars fall as a ring round her
		var ring: Array = []
		for k in n:
			var a := k * 360.0 / n
			ring.append(Vector2(sim.hero.x + U.ldx(150.0, a), sim.hero.y + U.ldy(110.0, a)))
		f["pts"] = ring
		f["gap"] = 0.08
	f["dur"] = 0.4 + n * f["gap"]
	if chose("rain"):
		f["rain"] = true
		f["dur"] = 5.0
	if chose("polar"):
		Fields.add(self, "star", sim.hero.x, sim.hero.y, 300.0, maxf(1.0, float(U.gm_round(v["damage"] * 0.6))), 6.0, {"every": maxf(0.25, 0.65 - rank * 0.025)})

func step(sim) -> void:
	run_things(sim, _move)

func _move(sim, f: Dictionary) -> void:
	if f.has("pic"):
		return
	var C := AbilityData.cfg("regen")
	match el:
		0:
			_star(sim, f, C)
		1:
			_hail(sim, f, C)
		2:
			_cloud(sim, f, C)
		3:
			_sickles(sim, f, C)
		4:
			_scree(sim, f, C)
		5:
			_starfall(sim, f)
		6:
			_moon(sim, f, C)
		_:
			_blades(sim, f, C)

## Where something that falls for `fall` seconds and started `since` seconds ago is: it comes down at a slant.
static func _falling(x: float, y: float, since: float, fall: float, end_h: float = 6.0) -> Vector3:
	var u := clampf(since / maxf(0.01, fall), 0.0, 1.0)
	return Vector3(x - (1.0 - u) * 40.0, y, lerpf(SKY, end_h, u))

## Klingenregen: every blade falls on its enemy and follows it down; if that one is dead when the blade starts, it
## takes another one round the place. It strikes this one enemy only.
func _blades(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var show: Array = []
	var drops: Array = f["drops"]
	for i in drops.size():
		var d: Dictionary = drops[i]
		if d["st"] == 2 or f["age"] < d["at"]:
			continue
		if d["st"] == 0:
			d["st"] = 1
			if alive(H, d["e"]) < 0:
				var T := around(H, f["x"], f["y"], C["blade_reach"])
				d["e"] = H.ids[T[i % T.size()]] if T.size() > 0 else 0
		var e := alive(H, d["e"])
		if e >= 0:
			d["x"] = H.x[e]
			d["y"] = H.y[e]
		if f["age"] < d["at"] + C["blade_fall"]:
			show.append(_falling(d["x"], d["y"], f["age"] - d["at"], C["blade_fall"], 14.0))
			continue
		d["st"] = 2
		sim.emit(tag("ab_drop", {"x": d["x"], "y": d["y"]}))
		if e >= 0:
			hit(sim, e, f["dmg"] * C["blade_part"], 270.0)
	f["show"] = show

## Burns who the Feuerstern strikes.
func _scorch(sim, e: int, amount: float, f: Dictionary, C: Dictionary) -> void:
	if hit(sim, e, amount, U.pdir(f["x"], f["y"], sim.horde.x[e], sim.horde.y[e])) and sim.horde.hp[e] > 0.0:
		burn(sim.horde, e, float(U.gm_round(C["star_burn_t"] * 60.0)), f["dmg"] * C["star_burn_part"])

## Where the falling meteor is: it comes down at a slant from far up and lands at the end of the wait.
func _star_fall(f: Dictionary, C: Dictionary) -> void:
	var u := clampf(f["age"] / C["star_wait"], 0.0, 1.0)
	f["x"] = f["gx"] - (1.0 - u) * 140.0
	f["y"] = f["gy"]
	f["h"] = lerpf(SKY * 2.0, 10.0, u * u)

## Feuerstern: the meteor falls (st 0), then strikes everyone in its wide circle with the damage of all impacts of the
## form at once; the crater burns on (st 1) and strikes who stands in it again and again.
func _star(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	if f["st"] == 0:
		_star_fall(f, C)
		if f["age"] < C["star_wait"]:
			return
		f["st"] = 1
		f["x"] = f["gx"]
		f["y"] = f["gy"]
		f["look"] = ""
		for e in around(H, f["x"], f["y"], f["R"]):
			_scorch(sim, e, f["dmg"] * f["n"] * C["star_part"], f, C)
		sim.emit(tag("ab_burst", {"x": f["x"], "y": f["y"], "radius": f["R"], "big": true, "dry": sim.map.is_dry(f["x"], f["y"])}))
		f["crater"] = add_picture({"look": "field", "x": f["x"], "y": f["y"], "r": f["R"] * C["star_crater"], "k": 1.0, "core": false,
			"dur": C["star_burn_s"] + 0.4})
		return
	if f["st"] != 1:
		return
	var cr: Dictionary = f["crater"]
	cr["k"] = clampf((C["star_wait"] + C["star_burn_s"] - f["age"]) / 0.6, 0.0, 1.0)
	if f["age"] >= C["star_wait"] + C["star_burn_s"]:
		f["st"] = 2
		f["dur"] = minf(f["dur"], f["age"] + 0.4)
		return
	f["next"] -= U.DT
	if f["next"] > 0.0:
		return
	f["next"] += C["star_tick"]
	for e in around(H, f["x"], f["y"], f["R"] * C["star_crater"]):
		_scorch(sim, e, f["dmg"] * C["star_tick_part"], f, C)

## Hagelschlag: the stones fall one after the other all over the place, every second one at an enemy on it; each
## strikes who stands where it lands. From the first stone on the ground is slick (st 1): everyone on it is slowed
## hard, normal enemies slip to and fro.
func _hail(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var sd: float = f["id"]
	var show: Array = []
	var drops: Array = f["drops"]
	for i in drops.size():
		var d: Dictionary = drops[i]
		if d["done"] or f["age"] < d["at"]:
			continue
		if not d["set"]:
			d["set"] = true
			if d["aimed"]:
				var T0 := around(H, f["x"], f["y"], f["R"])
				var m := T0.size()
				if m > 0:
					var e0 := T0[int(floor(hh(i, sd + 3.0) * m)) % m]
					d["x"] = H.x[e0] + (hh(i + 5, sd) - 0.5) * 12.0
					d["y"] = H.y[e0] + (hh(i + 9, sd) - 0.5) * 8.0
		if f["age"] < d["at"] + C["hail_fall"]:
			show.append(_falling(d["x"], d["y"], f["age"] - d["at"], C["hail_fall"]))
			continue
		d["done"] = true
		if f["st"] == 0:
			f["st"] = 1
			f["ice"] = add_picture({"look": "field", "x": f["x"], "y": f["y"], "r": f["R"], "k": 0.0, "core": false,
				"dur": C["hail_s"] + C["hail_fall"] + C["hail_ice_s"] - f["age"] + 0.4})
		sim.emit(tag("ab_drop", {"x": d["x"], "y": d["y"]}))
		for e in around(H, d["x"], d["y"], C["hail_r"]):
			hit(sim, e, f["dmg"] * C["hail_part"], 270.0)
	f["show"] = show
	if f["st"] != 1:
		return
	var end_t: float = C["hail_s"] + C["hail_fall"] + C["hail_ice_s"]
	var ice: Dictionary = f["ice"]
	ice["k"] = minf(1.0, ice["age"] / 0.4) * clampf((end_t - f["age"]) / 0.5, 0.0, 1.0)
	if f["age"] > end_t:
		f["st"] = 2
		f["dur"] = minf(f["dur"], f["age"] + 0.4)
		return
	f["slip"] -= U.DT
	var shove: bool = f["slip"] <= 0.0
	if shove:
		f["slip"] += C["hail_slip_every"]
	for e in around(H, f["x"], f["y"], f["R"]):
		var big := boss(H, e)
		H.slow_factor[e] = minf(H.slow_factor[e] if H.slow_time[e] > 0.0 else 1.0, C["hail_slow_boss"] if big else C["hail_slow"])
		H.slow_time[e] = maxf(H.slow_time[e], float(U.gm_round(0.3 * 60.0)))
		if shove and not big:
			var a := hh(int(absf(H.x[e]) * 7.0 + absf(H.y[e]) * 13.0) % 997, sd + floor(f["age"] * 3.0)) * 360.0
			H.knock_vx[e] = U.ldx(C["hail_slide"], a)
			H.knock_vy[e] = U.ldy(C["hail_slide"], a)

## Sturmwolke: stays over the hero. As long as it has bolts left, it strikes the nearest enemy in its circle that it has
## not struck in the last moment; if nobody is near, the bolt waits.
func _cloud(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	f["x"] = sim.hero.x
	f["y"] = sim.hero.y
	var lock: Dictionary = f["lock"]
	for k in lock.keys():
		if lock[k] <= f["age"]:
			lock.erase(k)
	if f["st"] != 0:
		f["s"] = maxf(0.0, f["s"] - U.DT * 3.0)
		return
	if f["age"] >= C["cloud_s"] or f["left"] <= 0:
		f["st"] = 1
		f["dur"] = minf(f["dur"], f["age"] + 0.5)
		return
	f["next"] -= U.DT
	if f["next"] > 0.0:
		return
	var best := -1
	var bd := 1.0e6
	for e in around(H, f["x"], f["y"], f["R"]):
		if lock.has(H.ids[e]):
			continue
		var dd := U.pdist(H.x[e], H.y[e], f["x"], f["y"])
		if dd < bd:
			bd = dd
			best = e
	if best < 0:
		f["next"] = 0.0
		return
	f["next"] = f["gap"]
	f["left"] -= 1
	lock[H.ids[best]] = f["age"] + C["cloud_lock"]
	sim.emit(tag("ab_strike", {"x": H.x[best], "y": H.y[best], "radius": 0.0, "big": false}))
	if hit(sim, best, f["dmg"] * C["cloud_part"], 270.0) and H.hp[best] > 0.0 and not boss(H, best):
		H.hit_stun[best] = maxf(H.hit_stun[best], C["cloud_stun"])
		shock(H, best, float(U.gm_round(C["cloud_stun"] * 60.0)))

## Schraegregen: every sickle sails down to its place (st 0), then glides flat along its line (st 1) and strikes
## everyone on its way once; normal enemies are pushed along a little.
func _sickles(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var live := false
	var show: Array = []
	for d in f["drops"]:
		if d["st"] == 2:
			continue
		live = true
		if f["age"] < d["at"]:
			continue
		if f["age"] < d["at"] + C["sickle_fall"]:
			var p := _falling(d["x"], d["y"], f["age"] - d["at"], C["sickle_fall"], 8.0)
			show.append(p)
			continue
		if d["st"] == 0:
			d["st"] = 1
			sim.emit(tag("ab_drop", {"x": d["x"], "y": d["y"]}))
		var stp := minf(C["sickle_speed"] * U.DT, C["sickle_len"] - d["way"])
		var nx: float = d["x"] + U.ldx(stp, d["dir"])
		var ny: float = d["y"] + U.ldy(stp, d["dir"])
		var seen: Dictionary = d["hit"]
		for e in seg(H, d["x"], d["y"], nx, ny, C["sickle_w"]):
			if seen.has(H.ids[e]):
				continue
			seen[H.ids[e]] = true
			if hit(sim, e, f["dmg"] * C["sickle_part"], d["dir"]) and H.hp[e] > 0.0 and not boss(H, e):
				H.knock_vx[e] = U.ldx(C["sickle_push"], d["dir"])
				H.knock_vy[e] = U.ldy(C["sickle_push"], d["dir"])
		d["x"] = nx
		d["y"] = ny
		d["way"] += stp
		show.append(Vector3(nx, ny, 8.0))
		if d["way"] >= C["sickle_len"] - 0.01:
			d["st"] = 2
	f["show"] = show
	if not live and f["st"] == 0:
		f["st"] = 1
		f["dur"] = minf(f["dur"], f["age"] + 0.3)

## A rock of the scree strikes: who it hits staggers and is pushed along.
func _crush(sim, e: int, amount: float, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	if hit(sim, e, amount, f["dir"]) and H.hp[e] > 0.0 and not boss(H, e):
		H.hit_stun[e] = maxf(H.hit_stun[e], C["scree_stun"])
		H.knock_vx[e] = U.ldx(C["scree_push"], f["dir"])
		H.knock_vy[e] = U.ldy(C["scree_push"], f["dir"])

## Geroellhalde: every rock falls at the near rim (st 0) and strikes who stands there; then it rolls across the place
## (st 1) and rolls over everyone in its way once: struck, and normal enemies stagger and are pushed along.
func _scree(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var live := false
	for d in f["drops"]:
		if d["st"] == 2:
			continue
		live = true
		if f["age"] < d["at"]:
			continue
		if d["pic"] == null:
			d["pic"] = add_picture({"look": "rock", "x": d["x"], "y": d["y"], "r": d["rad"], "h": SKY, "k": 1.0, "spin": 0.0, "dur": 60.0})
		var rock: Dictionary = d["pic"]
		if f["age"] < d["at"] + C["scree_fall"]:
			var p := _falling(d["x"], d["y"], f["age"] - d["at"], C["scree_fall"], 0.0)
			rock["x"] = p.x
			rock["h"] = p.z
			continue
		if d["st"] == 0:
			d["st"] = 1
			rock["x"] = d["x"]
			rock["h"] = 0.0
			sim.emit(tag("ab_land", {"x": d["x"], "y": d["y"], "radius": C["scree_r"]}))
			var seen0: Dictionary = d["hit"]
			for e in around(H, d["x"], d["y"], C["scree_r"]):
				seen0[H.ids[e]] = true      # who it fell on is not rolled over as well
				_crush(sim, e, f["dmg"] * C["scree_part"], f, C)
		var stp := minf(C["scree_speed"] * U.DT, f["len"] - d["way"])
		var nx: float = d["x"] + U.ldx(stp, f["dir"])
		var ny: float = d["y"] + U.ldy(stp, f["dir"])
		var seen: Dictionary = d["hit"]
		for e in seg(H, d["x"], d["y"], nx, ny, C["scree_w"]):
			if seen.has(H.ids[e]):
				continue
			seen[H.ids[e]] = true
			_crush(sim, e, f["dmg"] * C["scree_roll_part"], f, C)
		d["x"] = nx
		d["y"] = ny
		d["way"] += stp
		rock["x"] = nx
		rock["y"] = ny
		rock["spin"] = rock["spin"] - stp / maxf(1.0, d["rad"]) * (1.0 if U.ldx(1.0, f["dir"]) >= 0.0 else -1.0)
		if d["way"] >= f["len"] - 0.01:
			d["st"] = 2
			rock["dur"] = rock["age"] + 0.6
	if not live and f["st"] == 0:
		f["st"] = 1
		f["dur"] = minf(f["dur"], f["age"] + 0.8)
	# the rocks that lie still crumble away
	for d in f["drops"]:
		var rock = d["pic"]
		if d["st"] == 2 and rock != null:
			rock["k"] = clampf((rock["dur"] - rock["age"]) / 0.6, 0.0, 1.0)

## Sternenfall: the stars strike one after the other; the next one falls in the moment before (spell_v2_step "meteor").
func _starfall(sim, f: Dictionary) -> void:
	var H: Horde = sim.horde
	var P: Array = f["pts"]
	var r: float = f["r"]
	# Sternenregen: the pattern falls again and again until the field ends
	var cy0: float = f.get("cycle", 0.0)
	if f.get("rain", false) and f["ticks"] >= f["n"] and f["age"] - cy0 > 0.5 and f["age"] < f["dur"] - 0.6:
		f["cycle"] = f["age"]
		f["ticks"] = 0
		cy0 = f["age"]
	while f["ticks"] < f["n"] and f["age"] - cy0 >= 0.28 + f["ticks"] * f["gap"]:
		var p: Vector2 = P[f["ticks"] % P.size()]
		f["ticks"] += 1
		sim.emit(tag("ab_strike", {"x": p.x, "y": p.y, "radius": r, "big": false}))
		for e in around(H, p.x, p.y, r):
			hit(sim, e, f["dmg"], U.pdir(p.x, p.y, H.x[e], H.y[e]))
	var show: Array = []
	var k: int = f["ticks"]
	while k < f["n"]:
		var left: float = 0.28 + k * f["gap"] - (f["age"] - cy0)
		if left > 0.3:
			break
		var p: Vector2 = P[k % P.size()]
		show.append(_falling(p.x, p.y, 0.3 - left, 0.3, 20.0))
		k += 1
	f["show"] = show

## Neumond: while the moon sinks (st 0) it draws normal enemies round the place under it, the harder the lower it hangs;
## then it strikes everyone in its circle with the damage of all impacts of the form at once.
func _moon(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	if f["st"] != 0:
		f["s"] = maxf(0.0, f["s"] - U.DT * 6.0)
		return
	var u := clampf(f["age"] / C["moon_s"], 0.0, 1.0)
	f["h"] = lerpf(SKY, 34.0, u)
	if u >= 1.0:
		f["st"] = 1
		f["dur"] = minf(f["dur"], f["age"] + 0.5)
		sim.emit(tag("ab_burst", {"x": f["x"], "y": f["y"], "radius": f["R"], "big": true, "dry": sim.map.is_dry(f["x"], f["y"])}))
		for e in around(H, f["x"], f["y"], f["R"]):
			hit(sim, e, f["dmg"] * f["n"] * C["moon_part"], U.pdir(f["x"], f["y"], H.x[e], H.y[e]))
		return
	var pull: float = lerpf(C["moon_pull0"], C["moon_pull1"], u * u) * U.DT
	for e in around(H, f["x"], f["y"], f["pull"]):
		if boss(H, e):
			continue
		var dd := U.pdist(H.x[e], H.y[e], f["x"], f["y"])
		if dd < 6.0:
			continue
		var stp := minf(dd - 4.0, pull)
		var a := U.pdir(H.x[e], H.y[e], f["x"], f["y"])
		var nx := H.x[e] + U.ldx(stp, a)
		var ny := H.y[e] + U.ldy(stp, a)
		if not sim.map.blocked(nx, ny, Horde.CONTACT_R):
			H.x[e] = nx
			H.y[e] = ny
