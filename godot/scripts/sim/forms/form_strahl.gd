class_name FormStrahl
extends Form
## Form Strahl: a straight line strikes everything that stands on it (scripts/form_strahl of GameMaker). Seven
## abilities share the budget of the form (damage D once to everyone on the line, wider and longer from rank 6) and
## spend it differently; every number not typed here comes from the table "strahl" of the data:
##   Stahllanze (403, steel)       a lance of steel thrusts through the whole line in an instant
##   Flammenpeitsche (620, fire)   a whip of fire lashes along the line; where it struck, a burning strip stays
##   Frostlanze (123, ice)         a spear of ice flies fast at the strongest enemy and strikes everyone on its way
##                                 once; slowed and stunned ones take twice (ab3 "flance" in scripts/abilities_v3)
##   Blitzschneise (622, bolt)     first a thin line far across the picture, a second later a mighty strike along it
##   Schnittwind (623, wind)       ten thin cuts race along the line one behind the other: many small hits, each pushes
##   Erdspalte (624, earth)        the ground tears open along the line, normal enemies fall in and are held; then it
##                                 closes with a heavy blow
##   Spiegelstrahl (625, light)    the beam is mirrored at the edge of the picture and comes back at a new angle
##   Schnitter (626, dark)         a scythe runs along the line: weak normal enemies die at once, the others are cursed;
##                                 every soul of one that dies under the curse heals the hero
## Bosses are never pushed, stunned, held or reaped. The choices of the Frostlanze at ranks 3, 6, 9 (trident,
## glacier, return, wall, tip, shatter) come with the choice ranks.

const LANCE_SPEED := 950.0        # the Frostlanze (ab3_field_step "flance")
const LANCE_LEN := 440.0
const LANCE_R := 14.0
const LANCE_LIFE := 2.2

func rows(power: float, a: int, b: int) -> Array:
	var C := AbilityData.cfg("strahl")
	var va := values_at(power, a)
	var vb := values_at(power, b)
	var Da: float = va["damage"]
	var Db: float = vb["damage"]
	var out: Array = []
	match el:
		0:
			out.append(["Hieb", fmt(Da * C["whip_part"]), fmt(Db * C["whip_part"])])
			out.append(["Brand je Zug", fmt(Da * C["whip_tick_part"]), fmt(Db * C["whip_tick_part"])])
		1:
			out.append(["Schaden", fmt(_lance_dmg(Da, a)), fmt(_lance_dmg(Db, b))])
		2:
			out.append(["Schlag", fmt(Da * C["gash_part"]), fmt(Db * C["gash_part"])])
		3:
			out.append(["Je Schnitt", fmt(Da * C["cut_part"]), fmt(Db * C["cut_part"])])
			out.append(["Schnitte", str(int(C["cut_n"])), str(int(C["cut_n"]))])
		4:
			out.append(["Sturz", fmt(Da * C["rift_first"]), fmt(Db * C["rift_first"])])
			out.append(["Schluss", fmt(Da * C["rift_part"]), fmt(Db * C["rift_part"])])
		5:
			out.append(["Je Stueck", fmt(Da * C["mir_part"]), fmt(Db * C["mir_part"])])
		6:
			out.append(["Schnitt", fmt(Da * C["reap_part"]), fmt(Db * C["reap_part"])])
			out.append(["Toetet bis", fmt(Da * C["reap_weak"]), fmt(Db * C["reap_weak"])])
		_:
			out.append(["Stoss", fmt(Da), fmt(Db)])
	out.append(["Abklingzeit", secs(va["cooldown"] / 60.0), secs(vb["cooldown"] / 60.0)])
	return out

## The Frostlanze is 70 % stronger from rank 6 (ab3_dmg).
static func _lance_dmg(d: float, lv: int) -> float:
	return maxf(1.0, roundf(d * (1.7 if lv >= 6 else 1.0)))

func cast(sim, v: Dictionary) -> bool:
	if el == 1:
		return _lance_cast(sim, v)
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var near := H.nearest(hero.x, hero.y, v["range"])
	if near < 0:
		return false
	var C := AbilityData.cfg("strahl")
	var x0 := hero.x
	var y0 := hero.y
	var aim := U.pdir(x0, y0, H.x[near], H.y[near])
	var fin: Dictionary = AbilityData.entry(id).get("final", {})
	var reach: float = v["range"] * (float(fin.get("range", 1.0)) if v["big"] else 1.0)
	if el == 2:
		reach *= C["gash_len"]
	var w := maxf(4.0, v["radius"])
	var D: float = v["damage"]
	var bx := x0 + U.ldx(reach, aim)
	var by := y0 + U.ldy(reach, aim)
	var f := {"x": x0, "y": y0, "bx": bx, "by": by, "aim": aim, "len": reach, "w": w, "dmg": D, "st": 0, "hit": [], "wide": w > 12.0,
		"dur": 0.4, "look": ""}
	var line := {"x": x0, "y": y0, "bx": bx, "by": by, "w": w, "big": v["big"]}
	match el:
		0:
			f["dur"] = C["whip_lash"] + C["whip_s"] + 0.3
			f["next"] = 0.0
			line["style"] = "lash"
			line["sweep"] = C["whip_lash"]
			sim.emit(tag("ab_line", line))
			add_thing(f)
		2:
			f["dur"] = C["gash_wait"] + 0.45
			line["style"] = "mark"
			line["sweep"] = C["gash_wait"]
			sim.emit(tag("ab_line", line))
			add_thing(f)
		3:
			for k in int(C["cut_n"]):
				var t := f.duplicate()
				t["hit"] = []
				t["t"] = -k * C["cut_gap"]
				t["fr"] = 0.0
				t["ox"] = x0
				t["oy"] = y0
				t["dur"] = k * C["cut_gap"] + C["cut_fly"] + 0.1
				t["h"] = 14.0
				t["s"] = 0.35
				t["lit"] = 0.2
				add_thing(t)
		4:
			f["held"] = []
			f["dur"] = C["rift_s"] + 0.45
			line["close"] = false
			line["w"] = w + C["rift_w"]
			line["sweep"] = C["rift_open"]
			line["hold"] = C["rift_s"]
			sim.emit(tag("ab_rift", line))
			add_thing(f)
		5:
			f["segs"] = _mirror(x0, y0, aim, int(C["mir_n"]) + (int(C["mir_more"]) if f["wide"] else 0), C)
			f["done"] = 0
			f["dur"] = (f["segs"] as Array).size() * C["mir_gap"] + C["mir_s"]
			add_thing(f)
		6:
			f["dur"] = C["reap_sweep"] + 0.3
			line["style"] = "scythe"
			line["sweep"] = C["reap_sweep"]
			sim.emit(tag("ab_line", line))
			add_thing(f)
		_:
			# Stahllanze: everyone on the line at once (spell_v2_line)
			for i in seg(H, x0, y0, bx, by, w):
				hit(sim, i, D, aim)
				sim.emit(tag("ab_pierce", {"x": H.x[i], "y": H.y[i], "dir": aim}))
			line["style"] = "lance"
			sim.emit(tag("ab_line", line))
	sim.emit(tag("ab_cast", {"x": x0, "y": y0 - 10.0, "dir": aim, "shot": 0}))
	return true

## The pieces of the Spiegelstrahl: it runs to the edge of a box round the hero, is mirrored there and runs on.
static func _mirror(x0: float, y0: float, aim: float, n: int, C: Dictionary) -> Array:
	var out: Array = []
	var px := x0
	var py := y0
	var dx := U.ldx(1.0, aim)
	var dy := U.ldy(1.0, aim)
	var L: float = x0 - C["mir_w"]
	var R: float = x0 + C["mir_w"]
	var T: float = y0 - C["mir_h"]
	var B: float = y0 + C["mir_h"]
	for k in n:
		var tx := (R - px) / dx if dx > 0.0001 else ((L - px) / dx if dx < -0.0001 else 1000000.0)
		var ty := (B - py) / dy if dy > 0.0001 else ((T - py) / dy if dy < -0.0001 else 1000000.0)
		var tt := maxf(1.0, minf(tx, ty))
		var qx := px + dx * tt
		var qy := py + dy * tt
		out.append([px, py, qx, qy])
		if tx < ty:
			dx = -dx
		else:
			dy = -dy
		if absf(dx) < 0.14 or absf(dy) < 0.14:
			# straight back along itself would be no zigzag
			var na := U.pdir(0.0, 0.0, dx, dy) + 25.0
			dx = U.ldx(1.0, na)
			dy = U.ldy(1.0, na)
		px = clampf(qx, L + 1.0, R - 1.0)
		py = clampf(qy, T + 1.0, B - 1.0)
	return out

func step(sim) -> void:
	if el == 6:
		_souls(sim)
	run_things(sim, _move)

func _move(sim, f: Dictionary) -> void:
	var C := AbilityData.cfg("strahl")
	if f.get("soul", false):
		_soul(sim, f, C)
		return
	match el:
		0:
			_whip(sim, f, C)
		1:
			_lance(sim, f)
		2:
			_gash(sim, f, C)
		3:
			_cut(sim, f, C)
		4:
			_rift(sim, f, C)
		5:
			_mirror_step(sim, f, C)
		6:
			_reap(sim, f, C)

## Flammenpeitsche: the lash runs along the line and strikes whom it reaches, once. Then the strip burns: every tick
## all who stand on it are hit and set on fire (fm_st_whip).
func _whip(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var t: float = f["age"]
	if f["st"] == 0:
		var front: float = f["len"] * minf(1.0, t / C["whip_lash"])
		for e in seg(H, f["x"], f["y"], f["bx"], f["by"], f["w"]):
			if (f["hit"] as Array).has(H.ids[e]) or way(H, e, f["x"], f["y"], f["aim"]) > front + Horde.CONTACT_R:
				continue
			(f["hit"] as Array).append(H.ids[e])
			hit(sim, e, f["dmg"] * C["whip_part"], f["aim"])
			sim.emit(tag("ab_pierce", {"x": H.x[e], "y": H.y[e], "dir": f["aim"]}))
		if t >= C["whip_lash"]:
			f["st"] = 1
			f["next"] = C["whip_tick"]
		return
	if t > C["whip_lash"] + C["whip_s"]:
		return
	f["next"] -= U.DT
	if f["next"] > 0.0:
		return
	f["next"] += C["whip_tick"]
	for e in seg(H, f["x"], f["y"], f["bx"], f["by"], f["w"] + C["whip_w"]):
		if hit(sim, e, f["dmg"] * C["whip_tick_part"], f["aim"]):
			burn(H, e, float(U.gm_round(C["whip_burn_s"] * 60.0)), f["dmg"] * C["whip_burn_part"])
	sim.emit(tag("ab_strip", {"x": f["x"], "y": f["y"], "bx": f["bx"], "by": f["by"]}))

## Blitzschneise: the thin line stands for a second, then the strike falls along it: everyone on the wide line is hit
## hard, normal enemies are stunned (fm_st_gash).
func _gash(sim, f: Dictionary, C: Dictionary) -> void:
	if f["st"] != 0 or f["age"] < C["gash_wait"]:
		return
	var H: Horde = sim.horde
	f["st"] = 1
	for e in seg(H, f["x"], f["y"], f["bx"], f["by"], f["w"] * C["gash_w"]):
		if hit(sim, e, f["dmg"] * C["gash_part"], f["aim"]) and H.hp[e] > 0.0 and not boss(H, e):
			H.hit_stun[e] = maxf(H.hit_stun[e], C["gash_stun"])
			shock(H, e, float(U.gm_round(C["gash_stun"] * 60.0)))
	sim.emit(tag("ab_line", {"x": f["x"], "y": f["y"], "bx": f["bx"], "by": f["by"], "w": f["w"] * C["gash_w"], "big": true, "style": "gash"}))

## Schnittwind: one cut. It starts its gaps after the cast and races along the line; it strikes whom it passes, once,
## and pushes a normal enemy along (fm_st_cuts). fr: how far it had come the step before.
func _cut(sim, f: Dictionary, C: Dictionary) -> void:
	f["t"] += U.DT
	var tk: float = f["t"]
	if tk <= 0.0 or f["fr"] >= f["len"]:
		f["look"] = ""
		return
	var H: Horde = sim.horde
	var cur: float = minf(f["len"], tk / C["cut_fly"] * f["len"])
	var was: float = f["fr"]
	f["fr"] = cur
	f["x"] = f["ox"] + U.ldx(cur, f["aim"])
	f["y"] = f["oy"] + U.ldy(cur, f["aim"])
	f["look"] = "shot" if cur < f["len"] else ""
	for e in seg(H, f["ox"], f["oy"], f["bx"], f["by"], f["w"]):
		if H.hp[e] <= 0.0:
			continue
		var wy := way(H, e, f["ox"], f["oy"], f["aim"])
		if wy <= was or wy > cur:
			continue
		if hit(sim, e, f["dmg"] * C["cut_part"], f["aim"]) and not boss(H, e):
			H.push(e, f["aim"], C["cut_push"])

## Erdspalte: the rift runs along the line, then stands open. Who is on it takes a first small hit; a normal enemy
## falls in: it is held and drawn to the middle of the rift. At the end the rift closes: a heavy blow for everyone on
## it and everyone it holds (fm_st_rift).
func _rift(sim, f: Dictionary, C: Dictionary) -> void:
	if f["st"] != 0:
		return
	var H: Horde = sim.horde
	var t: float = f["age"]
	var front: float = f["len"] * minf(1.0, t / C["rift_open"])
	var T := seg(H, f["x"], f["y"], f["bx"], f["by"], f["w"] + C["rift_w"])
	var held: Array = f["held"]
	if t >= C["rift_s"]:
		f["st"] = 1
		var done: Array = []
		for e in T:
			done.append(H.ids[e])
			hit(sim, e, f["dmg"] * C["rift_part"], f["aim"])
		for hid in held:
			var e := alive(H, hid)
			if e >= 0 and not done.has(hid):
				hit(sim, e, f["dmg"] * C["rift_part"], f["aim"])
		held.clear()
		sim.emit(tag("ab_rift", {"x": f["x"], "y": f["y"], "bx": f["bx"], "by": f["by"], "w": f["w"] + C["rift_w"], "close": true, "big": f["wide"]}))
		return
	for e in T:
		if (f["hit"] as Array).has(H.ids[e]) or way(H, e, f["x"], f["y"], f["aim"]) > front + Horde.CONTACT_R:
			continue
		(f["hit"] as Array).append(H.ids[e])
		sim.emit(tag("ab_pierce", {"x": H.x[e], "y": H.y[e], "dir": f["aim"]}))
		if hit(sim, e, f["dmg"] * C["rift_first"], f["aim"]) and H.hp[e] > 0.0 and not boss(H, e):
			held.append(H.ids[e])
	var k := held.size() - 1
	while k >= 0:
		var e := alive(H, held[k])
		if e < 0:
			held.remove_at(k)
			k -= 1
			continue
		H.hit_stun[e] = maxf(H.hit_stun[e], 0.2)
		var wy := clampf(way(H, e, f["x"], f["y"], f["aim"]), 0.0, f["len"])
		var gx: float = f["x"] + U.ldx(wy, f["aim"])
		var gy: float = f["y"] + U.ldy(wy, f["aim"])
		var dd := U.pdist(H.x[e], H.y[e], gx, gy)
		var stp := minf(dd, C["rift_pull"] * U.DT)
		if dd > 0.5:
			H.x[e] += (gx - H.x[e]) / dd * stp
			H.y[e] += (gy - H.y[e]) / dd * stp
		k -= 1

## Spiegelstrahl: its pieces light up one after the other; each strikes everyone on it as it appears (fm_st_mirror).
func _mirror_step(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var S: Array = f["segs"]
	while f["done"] < S.size() and f["age"] >= f["done"] * C["mir_gap"]:
		var s: Array = S[f["done"]]
		f["done"] += 1
		var dir := U.pdir(s[0], s[1], s[2], s[3])
		for e in seg(H, s[0], s[1], s[2], s[3], f["w"]):
			hit(sim, e, f["dmg"] * C["mir_part"], dir)
		sim.emit(tag("ab_line", {"x": s[0], "y": s[1], "bx": s[2], "by": s[3], "w": f["w"], "big": f["wide"], "style": "mirror", "k": f["done"]}))

## Schnitter: the scythe runs along the line. Whom it reaches it curses; a weak normal enemy dies at once, the others
## are struck. Who dies under the curse gives up a soul (fm_st_reap, fm_strahl_death).
func _reap(sim, f: Dictionary, C: Dictionary) -> void:
	if f["st"] != 0:
		return
	var H: Horde = sim.horde
	var front: float = f["len"] * minf(1.0, f["age"] / C["reap_sweep"])
	for e in seg(H, f["x"], f["y"], f["bx"], f["by"], f["w"]):
		if (f["hit"] as Array).has(H.ids[e]) or way(H, e, f["x"], f["y"], f["aim"]) > front + Horde.CONTACT_R:
			continue
		(f["hit"] as Array).append(H.ids[e])
		var weak: bool = not boss(H, e) and not H.is_elite(e) and H.hp[e] <= f["dmg"] * C["reap_weak"]
		H.curse_until[e] = sim.time + C["reap_curse_s"]
		H.curse_by[e] = id
		hit(sim, e, maxf(f["dmg"] * C["reap_part"], H.hp[e]) if weak else f["dmg"] * C["reap_part"], f["aim"])
		sim.emit(tag("ab_pierce", {"x": H.x[e], "y": H.y[e], "dir": f["aim"]}))
	if f["age"] >= C["reap_sweep"]:
		f["st"] = 1

## Every enemy that died under the curse of this Schnitter gives up a soul, at most reap_souls at once.
func _souls(sim) -> void:
	var H: Horde = sim.horde
	if H.fallen.is_empty():
		return
	var C := AbilityData.cfg("strahl")
	var n := 0
	for t in things:
		if t.get("soul", false):
			n += 1
	for d in H.fallen:
		if d["by"] != id or n >= int(C["reap_souls"]):
			continue
		n += 1
		add_thing({"soul": true, "x": d["x"], "y": d["y"], "st": 0, "t": 0.0, "dur": 1.8, "look": "shot", "h": 22.0, "s": 0.45, "lit": 0.3})

## A soul flies to the hero, faster and faster; as it arrives it heals her (fm_st_soul).
func _soul(sim, f: Dictionary, C: Dictionary) -> void:
	if f["st"] != 0:
		return
	var hero: Hero = sim.hero
	f["t"] += U.DT
	var dd := U.pdist(f["x"], f["y"], hero.x, hero.y)
	var stp: float = C["soul_speed"] * (0.5 + f["t"] * 2.0) * U.DT
	if dd > stp + 8.0 and f["t"] < 1.5:
		f["x"] += (hero.x - f["x"]) / dd * stp
		f["y"] += (hero.y - f["y"]) / dd * stp
		return
	f["st"] = 1
	_spent(f, 0.2)
	if hero.hp > 0.0:
		heal(sim, C["reap_heal"])

func _spent(f: Dictionary, more: float) -> void:
	f["dur"] = minf(f["dur"], f["age"] + more)
	f["look"] = ""

# ---------------------------------------------------------------- Frostlanze (123)

## Aims at the strongest enemy in reach (the one with the most life to begin with), else the nearest (ab3_auto).
func _lance_cast(sim, v: Dictionary) -> bool:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var reach: float = v["range"]
	var t := -1
	var bh := -1.0
	for i in H.count:
		if H.hp[i] <= 0.0 or H.max_hp[i] <= bh or not H.visible(i) or U.pdist(H.x[i], H.y[i], hero.x, hero.y) > reach:
			continue
		bh = H.max_hp[i]
		t = i
	if t < 0:
		t = H.nearest(hero.x, hero.y, reach)
	if t < 0:
		return false
	var aim := U.pdir(hero.x, hero.y, H.x[t], H.y[t])
	var n := 3 if chose("trident") else 1        # Dreizack: three spears in a fan
	for k in n:
		var a := add_thing({"x": hero.x, "y": hero.y, "sx": hero.x, "sy": hero.y, "dir": aim + (k - (n - 1) * 0.5) * 15.0, "dist": 0.0, "hit": [],
			"dmg": _lance_dmg(v["damage"], rank), "dur": LANCE_LIFE, "look": "shot", "h": 16.0, "s": 0.9, "back": false, "drop": 0.0})
		sim.emit(tag("ab_cast", {"x": hero.x, "y": hero.y - 10.0, "dir": a["dir"], "shot": a["id"]}))
	return true

## Flies fast along its line and hits each enemy once; slowed and stunned ones take twice (ab3_field_step "flance").
func _lance(sim, f: Dictionary) -> void:
	var H: Horde = sim.horde
	var ox: float = f["x"]
	var oy: float = f["y"]
	var sp := LANCE_SPEED * U.DT
	var hero: Hero = sim.hero
	if not f.get("back", false):
		f["dist"] += sp
		f["x"] = f["sx"] + U.ldx(f["dist"], f["dir"])
		f["y"] = f["sy"] + U.ldy(f["dist"], f["dir"])
		# choice ranks (ab3_field_step "flance"): a trail of ice, the way back, a wall at the end
		if chose("glacier") and f["dist"] - f["drop"] >= 70.0:
			f["drop"] = f["dist"]
			Fields.add(self, "frost", f["x"], f["y"], 30.0, 0.0, 3.0)
		if f["dist"] >= LANCE_LEN:
			if chose("return"):
				f["back"] = true
				f["hit"] = []
			else:
				if chose("wall"):
					for k in 4:
						var o := (k - 1.5) * 26.0
						Fields.add(self, "pillar", f["x"] + U.ldx(o, f["dir"] + 90.0), f["y"] + U.ldy(o, f["dir"] + 90.0), 20.0, 0.0, 4.0)
				f["age"] = f["dur"]
	else:
		var a := U.pdir(f["x"], f["y"], hero.x, hero.y)
		var dd := U.pdist(f["x"], f["y"], hero.x, hero.y)
		f["x"] += U.ldx(minf(dd, sp), a)
		f["y"] += U.ldy(minf(dd, sp), a)
		if dd <= sp:
			f["age"] = f["dur"]
	var dir := U.pdir(ox, oy, f["x"], f["y"])
	for e in seg(H, ox, oy, f["x"], f["y"], LANCE_R):
		if (f["hit"] as Array).has(H.ids[e]):
			continue
		(f["hit"] as Array).append(H.ids[e])
		var cold := H.slow_time[e] > 0.0 or H.hit_stun[e] > 0.0
		if hit(sim, e, f["dmg"] * (2.0 if cold else 1.0), dir):
			if chose("tip") and not boss(H, e):
				slow(H, e, 120.0, 0.5)
			if chose("shatter"):
				shards[H.ids[e]] = [sim.time + 0.5, maxf(1.0, float(U.gm_round(f["dmg"] * 0.6)))]
			sim.emit(tag("ab_pierce", {"x": H.x[e], "y": H.y[e], "dir": dir}))
