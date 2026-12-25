class_name FormFaecher
extends Form
## Form Faecher: many small things spread in an arc in front of the hero (scripts/form_faecher of GameMaker). Eight
## abilities share the budget of the form (damage D per shot, four shots, one more at ranks 5 and 9, "Durchschlag"
## from rank 6) and spend it differently; every number not typed here comes from the table "faecher" of the data:
##   Klingenfaecher (402, steel)   knives in a fan, each strikes the first enemy on its way
##   Glutodem (610, fire)          no shot: for a breath a cone of fire stands at the hero's hand; all in it are hit
##                                 again and again and burn
##   Kristallfaecher (611, ice)    a short, wide salvo of crystals: who stands near takes several and freezes, farther
##                                 off they only slow
##   Blitzschere (612, lightning)  two bolts stand wide apart and close like scissors: each strikes whom it sweeps over
##   Schwalbenflug (613, wind)     many fast swallows fly through all enemies and push each one back
##   Geroellwurf (614, earth)      three heavy rocks: they land hard and roll on through the horde; who they meet staggers
##   Sternensaat (615, light)      grains of light fall in an arc and lie as stars; an enemy that steps on one makes a
##                                 pillar of light rise
##   Nachtkrallen (616, dark)      three claws of shadow tear close in front of the hero; each rip takes life and gives
##                                 some to her
## More shots give each what fits it: more knives, crystals, swallows and stars, a wider cone, heavier blades, rocks
## and rips. "Durchschlag": knives and crystals fly through normal enemies, the cone reaches farther, the scissors open
## again, the swallows turn round, the rocks roll farther and are bigger, every star rises twice, the claws reach
## farther. Bosses are never pushed, stunned, frozen or staggered, and stop every shot but the swallow.

const PLACE_BACK := 30.0         # thrown from another place (Form.place) its pieces come down so close to it

const SHOT_H := 16.0              # height of the small shots in the picture (art pixels over the ground)

func rows(power: float, a: int, b: int) -> Array:
	var C := AbilityData.cfg("faecher")
	var va := values_at(power, a)
	var vb := values_at(power, b)
	var na := maxi(2, int(va["stages"]))
	var nb := maxi(2, int(vb["stages"]))
	var Da: float = va["damage"]
	var Db: float = vb["damage"]
	var out: Array = []
	match el:
		0:
			out.append(["Je Zug", fmt(Da * C["breath_part"]), fmt(Db * C["breath_part"])])
			out.append(["Kegel", "%d Grad" % int(2.0 * (C["breath_half"] + (na - 4) * C["breath_half_more"])), "%d Grad" % int(2.0 * (C["breath_half"] + (nb - 4) * C["breath_half_more"]))])
		1:
			out.append(["Je Kristall", fmt(Da * C["cry_part"]), fmt(Db * C["cry_part"])])
			out.append(["Kristalle", str(na + int(C["cry_more"])), str(nb + int(C["cry_more"]))])
		2:
			out.append(["Jede Klinge", fmt(Da * C["shear_part"] * na / 4.0), fmt(Db * C["shear_part"] * nb / 4.0)])
		3:
			out.append(["Je Schwalbe", fmt(Da * C["swal_part"]), fmt(Db * C["swal_part"])])
			out.append(["Schwalben", str(na + int(C["swal_more"])), str(nb + int(C["swal_more"]))])
		4:
			out.append(["Aufschlag", fmt(Da * na / C["rock_n"]), fmt(Db * nb / C["rock_n"])])
			out.append(["Ueberrollt", fmt(Da * na / C["rock_n"] * C["rock_roll_part"]), fmt(Db * nb / C["rock_n"] * C["rock_roll_part"])])
		5:
			out.append(["Lichtsaeule", fmt(Da * C["star_part"]), fmt(Db * C["star_part"])])
			out.append(["Sterne", str(na), str(nb)])
		6:
			out.append(["Je Riss", fmt(Da * na / C["claw_n"] * C["claw_part"]), fmt(Db * nb / C["claw_n"] * C["claw_part"])])
		_:
			out.append(["Schaden", fmt(Da), fmt(Db)])
			out.append(["Messer", str(na), str(nb)])
	out.append(time_row(va, vb))
	return out

## Casts at the nearest enemy in reach (fm_cast, fm_faecher_cast): the fan opens in its direction.
func cast(sim, v: Dictionary) -> bool:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var near := goal(sim, v["range"])
	if near < 0:
		return false
	var C := AbilityData.cfg("faecher")
	var x0 := hero.x
	var y0 := hero.y
	var aim := U.pdir(x0, y0, H.x[near], H.y[near])
	var n := maxi(2, int(v["stages"]))
	var D: float = v["damage"]
	var reach: float = v["range"]
	var pierce: bool = v["pierce"]
	var first := 0
	match el:
		0:
			var cone: float = reach * C["breath_len"] * (C["breath_pierce"] if pierce else 1.0)
			first = add_thing({"x": x0, "y": y0, "aim": aim, "len": cone, "half": C["breath_half"] + (n - 4) * C["breath_half_more"], "next": 0.0,
				"dmg": D, "dur": C["breath_s"] + 0.3, "look": ""})["id"]
		1:
			var m := n + int(C["cry_more"])
			var salvo := {}       # enemy id -> crystals of this salvo it took
			for i in m:
				var t := _fan_shot(x0, y0, aim + (i - (m - 1) * 0.5) * C["cry_spread"] / (m - 1), reach * C["cry_range"], D * C["cry_part"], pierce)
				t["salvo"] = salvo
				t["s"] = 0.5
				t["dur"] = reach * C["cry_range"] / C["cry_speed"] + 0.4
				var a := add_thing(t)
				if i == 0:
					first = a["id"]
		2:
			first = add_thing({"x": x0, "y": y0, "aim": aim, "len": reach * C["shear_len"], "hitA": [], "hitB": [], "pa": C["shear_open"], "a": C["shear_open"],
				"snapped": false, "pierce": pierce, "dmg": D * C["shear_part"] * n / 4.0, "dur": C["shear_wait"] + C["shear_close"] * (2.0 if pierce else 1.0) + 0.3,
				"look": "blades"})["id"]
		3:
			var m := n + int(C["swal_more"])
			for i in m:
				var t := _fan_shot(x0, y0, aim + (i - (m - 1) * 0.5) * C["swal_spread"] / (m - 1), reach, D * C["swal_part"], true)
				t["back"] = 1 if pierce else 0
				t["s"] = 0.45
				t["h"] = 20.0
				t["dur"] = reach / C["swal_speed"] * (2.0 if pierce else 1.0) + 0.4
				var a := add_thing(t)
				if i == 0:
					first = a["id"]
		4:
			var rn := int(C["rock_n"])
			var roll: float = reach * C["rock_roll"] * (C["rock_pierce"] if pierce else 1.0)
			var rr: float = C["rock_roll_r"] * (C["rock_big"] if pierce else 1.0)
			for i in rn:
				var a: float = aim + (i - (rn - 1) * 0.5) * C["rock_spread"] / maxi(1, rn - 1)
				# thrown from another place they land there, not a throw beyond it
				var dd: float = (reach * C["rock_land"] if place == Vector2.INF else PLACE_BACK) * (1.12 if i == 1 else 1.0)
				var t := add_thing({"x": x0, "y": y0, "sx": x0, "sy": y0, "lx": x0 + U.ldx(dd, a), "ly": y0 + U.ldy(dd, a), "dir": a, "st": 0, "t": -i * 0.07,
					"h": 0.0, "left": roll, "hit": [], "spin": 0.0, "r": rr, "k": 1.0, "dmg": D * n / C["rock_n"],
					"dur": rn * 0.07 + C["rock_fly"] + roll / C["rock_roll_speed"] + 0.5, "look": ""})
				if i == 0:
					first = t["id"]
		5:
			var sd := float(next_thing)
			var dur: float = C["star_fall"] + n * 0.05 + C["star_s"] + 0.6
			for i in n:
				var a: float = aim + (i - (n - 1) * 0.5) * C["star_spread"] / (n - 1)
				var dd: float = reach * C["star_dist"] * (0.85 + 0.3 * _h(i, sd)) if place == Vector2.INF else PLACE_BACK * (0.6 + 1.4 * _h(i, sd))
				var t := add_thing({"x": x0, "y": y0, "sx": x0, "sy": y0, "gx": x0 + U.ldx(dd, a), "gy": y0 + U.ldy(dd, a), "t": -i * 0.05, "st": 0,
					"uses": 2 if pierce else 1, "dmg": D * C["star_part"], "dur": dur, "look": "", "h": 30.0, "s": 0.4, "lit": 0.4})
				if i == 0:
					first = t["id"]
		6:
			first = add_thing({"x": x0, "y": y0, "aim": aim, "reach": C["claw_reach"] * (C["claw_pierce"] if pierce else 1.0), "rip": 0, "heal": 0.0,
				"dmg": D * n / C["claw_n"] * C["claw_part"], "dur": C["claw_n"] * C["claw_gap"] + 0.4, "look": ""})["id"]
		_:
			for i in n:
				var t := _fan_shot(x0, y0, aim + (i - (n - 1) * 0.5) * C["knife_spread"] / (n - 1), reach, D, pierce)
				t["s"] = 0.45
				t["dur"] = reach / C["knife_speed"] + 0.35
				var a := add_thing(t)
				if i == 0:
					first = a["id"]
	sim.emit(tag("ab_cast", {"x": x0, "y": y0 - 10.0, "dir": aim, "shot": first}))
	return true

func step(sim) -> void:
	run_things(sim, _move)

## A small shot of a salvo (fm_fc_shot).
func _fan_shot(x0: float, y0: float, dir: float, reach: float, dmg: float, pierce: bool) -> Dictionary:
	return {"x": x0, "y": y0, "dir": dir, "left": reach, "range": reach, "hit": [], "on": true, "back": 0, "dmg": dmg, "pierce": pierce,
		"look": "shot", "h": SHOT_H, "s": 0.5, "lit": 0.35}

static func _h(i: int, s: float) -> float:
	var v := absf(sin(i * 12.9898 + s * 78.233)) * 43758.5453
	return v - floorf(v)

func _move(sim, f: Dictionary) -> void:
	var C := AbilityData.cfg("faecher")
	match el:
		0:
			_breath(sim, f, C)
		1:
			_fly(sim, f, C, C["cry_speed"], C["cry_r"])
		2:
			_shear(sim, f, C)
		3:
			_fly(sim, f, C, C["swal_speed"], C["swal_r"])
		4:
			_rocks(sim, f, C)
		5:
			_stars(sim, f, C)
		6:
			_claws(sim, f, C)
		_:
			_fly(sim, f, C, C["knife_speed"], C["knife_r"])

func _spent(f: Dictionary, more: float) -> void:
	f["dur"] = minf(f["dur"], f["age"] + more)
	f["look"] = ""

## True when the enemy stands in the cone from (px, py) along `aim`, `half` degrees to each side; its body counts
## (fm_fc_in_cone).
static func in_cone(H: Horde, i: int, px: float, py: float, aim: float, half: float) -> bool:
	var dd := U.pdist(px, py, H.x[i], H.y[i])
	return dd <= 12.0 or absf(U.adiff(U.pdir(px, py, H.x[i], H.y[i]), aim)) <= half + rad_to_deg(atan2(H.body_r[i], dd))

## Knives, crystals and swallows fly straight on. An enemy within r of a shot is struck once by it; a shot that does
## not pierce ends there, and a boss stops every shot but the swallow. A swallow with a way back turns round at the end
## (fm_fc_fly).
func _fly(sim, f: Dictionary, C: Dictionary, speed: float, r: float) -> void:
	if not f["on"]:
		return
	var H: Horde = sim.horde
	var stp: float = minf(f["left"], speed * U.DT)
	f["x"] += U.ldx(stp, f["dir"])
	f["y"] += U.ldy(stp, f["dir"])
	f["left"] -= stp
	for e in around(H, f["x"], f["y"], r):
		if (f["hit"] as Array).has(H.ids[e]):
			continue
		(f["hit"] as Array).append(H.ids[e])
		var big := boss(H, e)
		_strike(sim, f, e, C)
		if not f["pierce"] or (big and el != 3):
			f["on"] = false
			_spent(f, 0.12)
			return
	if f["left"] <= 0.0:
		if f["back"] > 0:
			f["back"] -= 1
			f["dir"] += 180.0
			f["left"] = f["range"]
			f["hit"] = []
		else:
			f["on"] = false
			_spent(f, 0.12)

## What the hit of a small shot does: the knife only strikes; the crystal slows and, as the third one of its salvo in
## the same normal enemy, freezes it; the swallow pushes a normal enemy along its way (fm_fc_strike).
func _strike(sim, f: Dictionary, e: int, C: Dictionary) -> void:
	var H: Horde = sim.horde
	sim.emit(tag("ab_pierce", {"x": H.x[e], "y": H.y[e], "dir": f["dir"]}))
	if not hit(sim, e, f["dmg"], f["dir"]) or H.hp[e] <= 0.0:
		return
	var big := boss(H, e)
	match el:
		1:
			slow(H, e, float(U.gm_round(C["cry_chill_s"] * 60.0)), C["cry_chill_boss"] if big else C["cry_chill"])
			var salvo: Dictionary = f["salvo"]
			var me: int = H.ids[e]
			salvo[me] = int(salvo.get(me, 0)) + 1
			if salvo[me] == int(C["cry_hits"]) and not big and sim.time >= H.freeze_lock[e]:
				freeze(H, e, C["cry_freeze_s"])
				H.freeze_lock[e] = sim.time + C["cry_lock"]
		3:
			if not big:
				H.push(e, f["dir"], C["swal_push"])

## Glutodem: for a breath the cone stands at the hero's hand, pointing where she cast it. Every tick all in it are hit
## and set on fire (fm_fc_breath).
func _breath(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	follow(sim, f)
	if f["age"] > C["breath_s"]:
		return
	f["next"] -= U.DT
	if f["next"] > 0.0:
		return
	f["next"] += C["breath_tick"]
	var n := 0
	for e in around(H, f["x"], f["y"], f["len"]):
		if not in_cone(H, e, f["x"], f["y"], f["aim"], f["half"]):
			continue
		n += 1
		if hit(sim, e, f["dmg"] * C["breath_part"], f["aim"]):
			burn(H, e, float(U.gm_round(C["breath_burn_s"] * 60.0)), f["dmg"] * C["breath_burn_part"])
	sim.emit(tag("ab_breath", {"x": f["x"], "y": f["y"], "dir": f["aim"], "len": f["len"], "half": f["half"], "hit": n}))

## Blitzschere: the two bolts stand open for a blink, then close on the line of aim. The left blade strikes whom it
## sweeps over on the left, the right one on the right, each enemy once. Where they meet, normal enemies are stunned.
## With "Durchschlag" they open again and strike a second time, weaker. pa: the opening angle of the step before
## (fm_fc_shear).
func _shear(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	follow(sim, f)
	var t: float = f["age"]
	var u := clampf((t - C["shear_wait"]) / C["shear_close"], 0.0, 2.0)
	var back := u > 1.0
	var ang: float = C["shear_open"] * ((u - 1.0 if f["pierce"] else 0.0) if back else 1.0 - u)
	f["a"] = ang
	if t < C["shear_wait"]:
		f["pa"] = ang
		return
	var T := around(H, f["x"], f["y"], f["len"])
	if not f["snapped"] and u >= 1.0:
		f["snapped"] = true
		var mx: float = f["x"] + U.ldx(f["len"] * 0.59, f["aim"])
		var my: float = f["y"] + U.ldy(f["len"] * 0.59, f["aim"])
		_sweep(sim, f, C, T, 0.0, f["pa"], 1.0)
		var n := 0
		for e in T:
			if H.hp[e] <= 0.0 or boss(H, e) or not in_cone(H, e, f["x"], f["y"], f["aim"], C["shear_snap"]):
				continue
			H.hit_stun[e] = maxf(H.hit_stun[e], C["shear_stun"])
			shock(H, e, float(U.gm_round(C["shear_stun"] * 60.0)))
			n += 1
		sim.emit(tag("ab_snap", {"x": mx, "y": my, "dir": f["aim"], "radius": f["len"] * 0.32, "hit": n}))
		f["pa"] = 0.0
		if not f["pierce"]:
			f["dur"] = minf(f["dur"], f["age"] + 0.12)
			return
		f["hitA"] = []
		f["hitB"] = []
	if back and not f["pierce"]:
		f["pa"] = 0.0
		return
	_sweep(sim, f, C, T, minf(f["pa"], ang), maxf(f["pa"], ang), C["shear_back"] if back else 1.0)
	f["pa"] = ang

## The blades strike everyone of T between the opening angles lo and hi who was not struck by his blade yet
## (fm_fc_shear_sweep).
func _sweep(sim, f: Dictionary, C: Dictionary, T: PackedInt32Array, lo: float, hi: float, part: float) -> void:
	var H: Horde = sim.horde
	for e in T:
		if H.hp[e] <= 0.0:
			continue
		var dd := U.pdist(f["x"], f["y"], H.x[e], H.y[e])
		if dd < 10.0:
			continue
		var rel := U.adiff(U.pdir(f["x"], f["y"], H.x[e], H.y[e]), f["aim"])
		var pad := rad_to_deg(atan2(C["shear_w"] + H.body_r[e], dd))
		if absf(rel) < lo - pad or absf(rel) > hi + pad:
			continue
		var L: Array = f["hitA"] if rel >= 0.0 else f["hitB"]
		if L.has(H.ids[e]):
			continue
		L.append(H.ids[e])
		sim.emit(tag("ab_pierce", {"x": H.x[e], "y": H.y[e], "dir": f["aim"]}))
		hit(sim, e, f["dmg"] * part, f["aim"])

## A rock strikes an enemy; a normal one staggers (fm_fc_stagger).
func _stagger(sim, e: int, dmg: float, dir: float, C: Dictionary) -> void:
	var H: Horde = sim.horde
	if hit(sim, e, dmg, dir) and H.hp[e] > 0.0 and not boss(H, e):
		H.hit_stun[e] = maxf(H.hit_stun[e], C["rock_stun"])

## Geroellwurf: every rock flies in a high arc (st 0), lands hard on everyone at its place and rolls on straight
## through the horde (st 1): who it meets is struck once and staggers. Then it breaks (st 2) (fm_fc_rocks).
func _rocks(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	f["t"] += U.DT
	match int(f["st"]):
		0:
			if f["t"] < 0.0:
				return
			var u := minf(1.0, f["t"] / C["rock_fly"])
			f["x"] = lerpf(f["sx"], f["lx"], u)
			f["y"] = lerpf(f["sy"], f["ly"], u)
			f["h"] = sin(u * PI) * 46.0
			f["look"] = "rock"
			if u < 1.0:
				return
			f["st"] = 1
			f["t"] = 0.0
			f["h"] = 0.0
			for e in around(H, f["x"], f["y"], C["rock_r"]):
				(f["hit"] as Array).append(H.ids[e])
				sim.emit(tag("ab_pierce", {"x": H.x[e], "y": H.y[e], "dir": f["dir"]}))
				_stagger(sim, e, f["dmg"], f["dir"], C)
			sim.emit(tag("ab_land", {"x": f["x"], "y": f["y"], "radius": C["rock_r"]}))
		1:
			var stp: float = minf(f["left"], C["rock_roll_speed"] * U.DT)
			f["x"] += U.ldx(stp, f["dir"])
			f["y"] += U.ldy(stp, f["dir"])
			f["left"] -= stp
			f["spin"] += stp / f["r"] * (-1.0 if U.ldx(1.0, f["dir"]) >= 0.0 else 1.0)
			for e in around(H, f["x"], f["y"], f["r"]):
				if (f["hit"] as Array).has(H.ids[e]):
					continue
				(f["hit"] as Array).append(H.ids[e])
				sim.emit(tag("ab_pierce", {"x": H.x[e], "y": H.y[e], "dir": f["dir"]}))
				_stagger(sim, e, f["dmg"] * C["rock_roll_part"], f["dir"], C)
			if f["left"] <= 0.0 or sim.map.blocked(f["x"], f["y"], 6.0):
				f["st"] = 2
				f["t"] = 0.0
				f["dur"] = minf(f["dur"], f["age"] + 0.35)
		_:
			f["k"] = maxf(0.0, 1.0 - f["t"] / 0.35)

## Sternensaat: every grain falls (st 0) and lies as a star (st 1). An enemy that steps on it makes a pillar of light
## rise: all round it are struck. Then the star is spent (st 3) or, with "Durchschlag", glows again after a moment
## (st 2) for a second pillar (fm_fc_stars).
func _stars(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	f["t"] += U.DT
	match int(f["st"]):
		0:
			if f["t"] < 0.0:
				return
			var u := minf(1.0, f["t"] / C["star_fall"])
			f["x"] = lerpf(f["sx"], f["gx"], u)
			f["y"] = lerpf(f["sy"], f["gy"], u)
			f["h"] = 30.0 * (1.0 - u) + sin(u * PI) * 34.0 + 3.0 * u
			f["look"] = "shot"
			if f["t"] >= C["star_fall"]:
				f["st"] = 1
				f["t"] = 0.0
				f["s"] = 0.45
		1:
			if f["age"] > f["dur"] - 0.5:
				f["st"] = 3
				f["t"] = 0.0
				f["look"] = ""
				return
			if around(H, f["x"], f["y"], C["star_step"]).is_empty():
				return
			var n := 0
			for e in around(H, f["x"], f["y"], C["star_r"]):
				hit(sim, e, f["dmg"], 270.0)
				n += 1
			sim.emit(tag("ab_pillar", {"x": f["x"], "y": f["y"], "radius": C["star_r"], "hit": n}))
			f["uses"] -= 1
			f["st"] = 2 if f["uses"] > 0 else 3
			f["t"] = 0.0
			if f["st"] == 3:
				f["look"] = ""
			else:
				f["s"] = 0.2
		2:
			f["s"] = 0.2 + 0.25 * minf(1.0, f["t"] / C["star_again"])
			if f["t"] >= C["star_again"]:
				f["st"] = 1
				f["t"] = 0.0

## Nachtkrallen: three rips, one after the other, through everyone close in front of the hero. Every enemy a rip
## strikes gives her a little life, up to a limit per cast (fm_fc_claws).
func _claws(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	follow(sim, f)
	while f["rip"] < int(C["claw_n"]) and f["age"] >= f["rip"] * C["claw_gap"]:
		f["rip"] += 1
		var got := 0
		for e in around(H, f["x"], f["y"], f["reach"]):
			if not in_cone(H, e, f["x"], f["y"], f["aim"], C["claw_half"]):
				continue
			if hit(sim, e, f["dmg"], f["aim"]):
				got += 1
		sim.emit(tag("ab_claw", {"x": f["x"], "y": f["y"], "dir": f["aim"], "reach": f["reach"], "rip": f["rip"], "hit": got}))
		var h: float = minf(got * C["claw_heal"], C["claw_heal_cap"] - f["heal"])
		if h > 0.0 and hero.hp > 0.0:
			f["heal"] += h
			heal(sim, h)
