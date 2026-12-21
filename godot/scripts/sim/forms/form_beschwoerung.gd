class_name FormBeschwoerung
extends Form
## Form Beschwoerung: a creature appears at the hero's side, fights for some seconds and goes (scripts/form_beschwoerung
## of GameMaker). Eight abilities share the budget of the form (damage D, about every 0.6 s for the duration; two
## creatures from rank 6) and spend it differently; every number not typed here comes from the table "beschwoerung"
## of the data:
##   Eisenwaechter (410, steel)  an empty armour stands in the way: normal enemies near it go for it, it deals heavy blows
##   Lavakroete (690, fire)      a toad sits by the hero and spits lava in a high arc into the densest group; the
##                               puddles burn on
##   Winterwoelfe (691, ice)     three wolves hunt the strongest enemy, bite, hold it and freeze it
##   Donnerluchs (692, bolt)     a lynx jumps from enemy to enemy; every jump is a bolt, never the same enemy twice in a row
##   Sturmfalke (693, wind)      a falcon circles above, stoops on the strongest enemy, carries it up and lets it fall
##   Sandwurm (694, earth)       a worm bursts from the ground under the densest group: heavy hit, all thrown back, one
##                               weak normal enemy swallowed; then it dives and comes up elsewhere
##   Lichtkranich (695, light)   a crane dances by the hero: its circle heals her, its feathers fly to the enemies and
##                               mark them
##   Nachtraben (696, dark)      a flock of ravens pecks and curses; a cursed enemy that dies becomes one more raven
## Bosses are never lured, held, frozen, lifted, thrown or swallowed. The creatures are lights of their element (the
## shared building blocks, DECISIONS 21.12.); figures of their own are missing (Bugs & Ideen).

const RAVEN_H := 34.0             # height of a raven over an enemy's head (fm_head_y - 24 of GameMaker)
var _curse := {}                  # enemy id -> [until, flock thing id]: the curse of the Nachtraben (fm_raven_until, _tag)
var _marks := {}                  # enemy id -> until: the feathers of the Lichtkranich marked it (it carries the light)

func rows(power: float, a: int, b: int) -> Array:
	var va := values_at(power, a)
	var vb := values_at(power, b)
	var C := AbilityData.cfg("wesen")
	var Da: float = va["damage"]
	var Db: float = vb["damage"]
	var out: Array = []
	match el:
		0:
			out.append(["Pfuetze je halbe Sekunde", fmt(Da * C["toad_part"]), fmt(Db * C["toad_part"])])
			out.append(["Brand je Sekunde", fmt(Da * C["toad_burn_part"]), fmt(Db * C["toad_burn_part"])])
		1:
			out.append(["Biss je Wolf", fmt(Da * C["wolf_part"]), fmt(Db * C["wolf_part"])])
			out.append(["Eis nach %d Bissen" % int(C["wolf_bites"]), secs(C["wolf_freeze_s"]), secs(C["wolf_freeze_s"])])
		2:
			out.append(["Sprung", fmt(Da * C["lynx_part"]), fmt(Db * C["lynx_part"])])
		3:
			out.append(["Griff", fmt(Da * C["falcon_grab"]), fmt(Db * C["falcon_grab"])])
			out.append(["Sturz", fmt(Da * C["falcon_fall"]), fmt(Db * C["falcon_fall"])])
			out.append(["Daneben", fmt(Da * C["falcon_splash"]), fmt(Db * C["falcon_splash"])])
		4:
			out.append(["Ausbruch", fmt(Da * C["worm_part"]), fmt(Db * C["worm_part"])])
			out.append(["Verschlingt unter", fmt(Da * C["worm_weak"]), fmt(Db * C["worm_weak"])])
		5:
			out.append(["Feder", fmt(Da * C["crane_part"]), fmt(Db * C["crane_part"])])
			out.append(["Heilung im Kreis je Sekunde", "%.1f" % C["crane_heal"], "%.1f" % C["crane_heal"]])
		6:
			out.append(["Schnabelhieb je Rabe", fmt(Da * C["raven_part"]), fmt(Db * C["raven_part"])])
			out.append(["Raben, hoechstens", "%d / %d" % [int(C["raven_n"]), int(C["raven_cap"])], "%d / %d" % [int(C["raven_n"]), int(C["raven_cap"])]])
		_:
			out.append(["Hieb", fmt(Da * C["guard_part"]), fmt(Db * C["guard_part"])])
	out.append(["Dauer", secs(va["duration"]), secs(vb["duration"])])
	out.append(["Zugleich", fmt(maxf(1, va["stages"])), fmt(maxf(1, vb["stages"]))])
	out.append(["Abklingzeit", secs(va["cooldown"] / 60.0), secs(vb["cooldown"] / 60.0)])
	return out

func cast(sim, v: Dictionary) -> bool:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var near := H.nearest(hero.x, hero.y, v["range"])
	if near < 0:
		return false
	var C := AbilityData.cfg("wesen")
	var x0 := hero.x
	var y0 := hero.y
	var aim := U.pdir(x0, y0, H.x[near], H.y[near])
	var n := maxi(1, int(v["stages"]))
	var fc := 1.0 if U.ldx(1.0, aim) >= 0.0 else -1.0
	for k in n:
		var sd := 1.0 if k == 0 else -1.0
		var f := {"x": x0 - fc * sd * 26.0, "y": y0 + 2.0 + k * 4.0, "r": v["radius"], "dmg": v["damage"], "dur": v["duration"],
			"stay": v["duration"], "idx": k, "face": fc, "next": 0.45 + k * 0.3, "look": "shot", "h": 14.0, "s": 0.0, "lit": 0.7}
		match el:
			0:
				f["blobs"] = []
				f["puds"] = []
				f["hop"] = -1.0
				f["x0"] = f["x"]
				f["y0"] = f["y"]
				f["x1"] = f["x"]
				f["y1"] = f["y"]
				f["hz"] = 0.0
				f["h"] = 8.0
			1:
				f["look"] = ""
				f["tgt"] = 0
				f["bites"] = 0
				f["seek"] = 0.0
				var wolves: Array = []
				for i in int(C["wolf_n"]):
					var wa := i * 120.0 + k * 60.0
					wolves.append({"x": x0 + U.ldx(20.0, wa), "y": y0 + U.ldy(14.0, wa), "bite": i * 0.2, "on": false, "a": wa})
				f["wolves"] = wolves
			2:
				f["last"] = []
				f["jumps"] = 0
				f["h"] = 10.0
			3:
				f["ang"] = aim + k * 180.0
				f["st"] = 0
				f["t"] = 0.0
				f["prey"] = 0
				f["drop"] = {}
				f["fz"] = float(C["falcon_alt"])
				f["sx"] = f["x"]
				f["sy"] = f["y"]
				f["next"] = 0.8 + k * 1.2
			4:
				f["look"] = ""
				f["st"] = 0
				f["t"] = 0.0
				f["bx"] = f["x"]
				f["by"] = f["y"]
				f["ox"] = f["x"]
				f["oy"] = f["y"]
				f["next"] = 0.3 + k
			5:
				f["heal"] = 0.0
				f["feathers"] = []
				f["side"] = -fc * sd
				f["h"] = 26.0
			6:
				f["look"] = ""
				f["cap"] = int(C["raven_cap"])
				var birds: Array = []
				for i in int(C["raven_n"]):
					var ba := i * 120.0 + k * 60.0
					birds.append(_bird(x0 + U.ldx(18.0, ba), y0 + U.ldy(12.0, ba), i + k * 3))
				f["birds"] = birds
			_:
				f["x"] = x0 + U.ldx(C["guard_ahead"], aim + k * 180.0)
				f["y"] = y0 + U.ldy(C["guard_ahead"], aim + k * 180.0)
				f["swing"] = -1.0
				f["struck"] = true
				f["next"] = 0.5
				f["h"] = 18.0
		add_thing(f)
		_pictures_new(f, C)
		sim.emit(tag("ab_drop", {"x": f["x"], "y": f["y"]}))
	sim.emit(tag("ab_cast", {"x": x0, "y": y0 - 10.0, "dir": aim}))
	return true

static func _bird(px: float, py: float, i: int) -> Dictionary:
	return {"x": px, "y": py, "z": 22.0, "e": 0, "peck": 0.2 + i * 0.1, "a": i * 97.0}

## The pictures a creature keeps beside its own light: the puddles of the toad, the pack, the worm under the ground,
## the circle and the feathers of the crane, the flock.
func _pictures_new(f: Dictionary, C: Dictionary) -> void:
	match el:
		0:
			f["spit"] = add_picture({"look": "dots", "show": [], "ds": 0.2, "dur": f["dur"]})
		1:
			f["pack"] = add_picture({"look": "dots", "show": [], "ds": 0.26, "dur": f["dur"]})
		4:
			f["warn"] = add_picture({"look": "field", "x": f["x"], "y": f["y"], "r": C["worm_r"], "k": 0.0, "core": false, "dur": f["dur"]})
			f["body"] = add_picture({"look": "", "x": f["x"], "y": f["y"], "h": 20.0, "s": 1.3, "lit": 0.8, "dur": f["dur"]})
		5:
			f["circle"] = add_picture({"look": "ring", "x": f["x"], "y": f["y"], "rr": C["crane_r"], "arcs": 6, "arc": 30.0, "rot": 0.0, "sq": 0.6,
				"fade": 0.0, "dur": f["dur"]})
			f["plumes"] = add_picture({"look": "dots", "show": [], "ds": 0.16, "dur": f["dur"]})
		6:
			f["flock"] = add_picture({"look": "dots", "show": [], "ds": 0.2, "dur": f["dur"]})

func step(sim) -> void:
	if el == 6:
		_raven_deaths(sim)
	run_things(sim, _move)

## How far the creature has come out or gone again: 0..1 (fm_ws_a).
static func _a(f: Dictionary, C: Dictionary) -> float:
	return clampf(minf(f["age"] / C["rise"], (f["stay"] - f["age"]) / C["leave"]), 0.0, 1.0)

func _move(sim, f: Dictionary) -> void:
	if f.has("pic"):
		return
	var C := AbilityData.cfg("wesen")
	var on: bool = f["age"] < f["stay"] - C["leave"]
	var a := _a(f, C)
	f["s"] = a * (1.4 if el < 0 else (1.0 if el == 5 else 0.75))
	match el:
		0:
			_toad(sim, f, C, on)
		1:
			_wolves(sim, f, C, on)
		2:
			_lynx(sim, f, C, on)
		3:
			_falcon(sim, f, C, on)
		4:
			_worm(sim, f, C, on)
		5:
			_crane(sim, f, C, on)
		6:
			_ravens(sim, f, C, on)
		_:
			_guard(sim, f, C, on)
	# what it left behind may outlast it: its pictures go with it
	for key in ["spit", "pack", "warn", "body", "circle", "plumes", "flock"]:
		if f.has(key):
			f[key]["dur"] = f["dur"]

## Eisenwaechter: stands where it was set and is a goal for the enemies near it (fm_lure_goal); when someone is in
## reach it draws back and strikes everyone round it.
func _guard(sim, f: Dictionary, C: Dictionary, on: bool) -> void:
	var H: Horde = sim.horde
	if on:
		H.lures.append(Vector3(f["x"], f["y"], C["guard_lure"]))
	if f["swing"] >= 0.0:
		f["swing"] += U.DT
		f["h"] = 18.0 + 6.0 * clampf(f["swing"] / C["guard_wind"], 0.0, 1.0) if not f["struck"] else 18.0
		if not f["struck"] and f["swing"] >= C["guard_wind"]:
			f["struck"] = true
			sim.emit(tag("ab_land", {"x": f["x"], "y": f["y"], "radius": C["guard_reach"]}))
			for e in around(H, f["x"], f["y"], C["guard_reach"]):
				hit(sim, e, f["dmg"] * C["guard_part"], U.pdir(f["x"], f["y"], H.x[e], H.y[e]))
		if f["swing"] >= C["guard_wind"] + 0.3:
			f["swing"] = -1.0
		return
	f["next"] -= U.DT
	if f["next"] > 0.0 or not on:
		return
	var T := around(H, f["x"], f["y"], C["guard_reach"])
	if T.is_empty():
		return
	f["next"] = C["guard_every"] - C["guard_wind"] - 0.3
	f["swing"] = 0.0
	f["struck"] = false
	f["face"] = 1.0 if H.x[T[0]] >= f["x"] else -1.0

## Lavakroete: hops after the hero when she leaves it behind; spits into the densest group; every puddle harms and
## ignites all in it for a while.
func _toad(sim, f: Dictionary, C: Dictionary, on: bool) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	if f["hop"] >= 0.0:
		f["hop"] += U.DT / C["toad_hop"]
		var u := minf(1.0, f["hop"])
		f["x"] = lerpf(f["x0"], f["x1"], u)
		f["y"] = lerpf(f["y0"], f["y1"], u)
		f["hz"] = sin(u * PI) * 16.0
		if u >= 1.0:
			f["hop"] = -1.0
			f["hz"] = 0.0
	elif on and U.pdist(f["x"], f["y"], hero.x, hero.y) > C["toad_leash"]:
		var ba := U.pdir(hero.x, hero.y, f["x"], f["y"])
		f["hop"] = 0.0
		f["x0"] = f["x"]
		f["y0"] = f["y"]
		f["x1"] = hero.x + U.ldx(34.0, ba)
		f["y1"] = hero.y + U.ldy(22.0, ba)
		f["face"] = 1.0 if f["x1"] >= f["x"] else -1.0
	f["h"] = 8.0 + f["hz"]
	f["next"] -= U.DT
	if f["next"] <= 0.0 and on and f["hop"] < 0.0:
		var e := dense(H, f["x"], f["y"], C["toad_range"], C["toad_r"] + 10.0, f["idx"])
		if e >= 0:
			f["next"] = C["toad_every"]
			f["face"] = 1.0 if H.x[e] >= f["x"] else -1.0
			(f["blobs"] as Array).append({"x0": f["x"] + f["face"] * 15.0, "y0": f["y"], "x1": H.x[e], "y1": H.y[e], "age": 0.0})
		else:
			f["next"] = 0.3
	var blobs: Array = f["blobs"]
	var show: Array = []
	var i := blobs.size() - 1
	while i >= 0:
		var b: Dictionary = blobs[i]
		b["age"] += U.DT
		if b["age"] >= C["toad_fly"]:
			blobs.remove_at(i)
			(f["puds"] as Array).append({"x": b["x1"], "y": b["y1"], "age": 0.0, "next": 0.0,
				"pic": add_picture({"look": "field", "x": b["x1"], "y": b["y1"], "r": C["toad_r"], "k": 1.0, "core": true, "dur": C["toad_s"]})})
			sim.emit(tag("ab_burst", {"x": b["x1"], "y": b["y1"], "radius": C["toad_r"], "big": false, "dry": sim.map.is_dry(b["x1"], b["y1"])}))
		else:
			var u: float = b["age"] / C["toad_fly"]
			show.append(Vector3(lerpf(b["x0"], b["x1"], u), lerpf(b["y0"], b["y1"], u), 10.0 + sin(u * PI) * 60.0))
		i -= 1
	f["spit"]["show"] = show
	var puds: Array = f["puds"]
	i = puds.size() - 1
	while i >= 0:
		var p: Dictionary = puds[i]
		p["age"] += U.DT
		p["next"] -= U.DT
		p["pic"]["k"] = clampf((C["toad_s"] - p["age"]) / 0.4, 0.0, 1.0)
		if p["age"] >= C["toad_s"]:
			puds.remove_at(i)
			i -= 1
			continue
		if p["next"] <= 0.0:
			p["next"] += C["toad_tick"]
			for e in around(H, p["x"], p["y"], C["toad_r"]):
				if hit(sim, e, f["dmg"] * C["toad_part"], 90.0) and H.hp[e] > 0.0:
					burn(H, e, float(U.gm_round(C["toad_burn_s"] * 60.0)), f["dmg"] * C["toad_burn_part"])
		i -= 1
	if blobs.size() + puds.size() > 0:
		f["dur"] = maxf(f["dur"], f["age"] + 0.2)

## Winterwoelfe: the pack shares one prey, the strongest in reach of the hero. Every wolf runs to it and bites; two
## that have hold of it keep a normal enemy in place; after some bites it freezes. Then the frost is spent for a while.
func _wolves(sim, f: Dictionary, C: Dictionary, on: bool) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var tg := alive(H, f["tgt"])
	if on and (tg < 0 or U.pdist(H.x[tg], H.y[tg], hero.x, hero.y) > f["r"] * 1.4):
		f["tgt"] = 0
		f["bites"] = 0
		tg = -1
		f["seek"] -= U.DT
		if f["seek"] <= 0.0:
			f["seek"] = 0.2
			var L := strong(H, hero.x, hero.y, f["r"])
			if L.size() > 0:
				tg = L[mini(f["idx"], L.size() - 1)]
				f["tgt"] = H.ids[tg]
	var has := on and tg >= 0
	var holding := 0
	var show: Array = []
	for w in f["wolves"]:
		var gx: float
		var gy: float
		if has:
			var ca: float = w["a"] + f["age"] * 30.0
			gx = H.x[tg] + U.ldx(16.0, ca)
			gy = H.y[tg] + U.ldy(9.0, ca)
		else:
			gx = hero.x + U.ldx(36.0, w["a"])
			gy = hero.y + U.ldy(22.0, w["a"])
		var dd := U.pdist(w["x"], w["y"], gx, gy)
		if dd > 1.0:
			var stp := minf(dd, C["wolf_speed"] * U.DT)
			var wa := U.pdir(w["x"], w["y"], gx, gy)
			w["x"] += U.ldx(stp, wa)
			w["y"] += U.ldy(stp, wa)
		show.append(Vector3(w["x"], w["y"], 10.0))
		w["on"] = has and dd <= 12.0
		if not w["on"]:
			continue
		holding += 1
		w["bite"] -= U.DT
		if w["bite"] > 0.0:
			continue
		w["bite"] = C["wolf_every"]
		if hit(sim, tg, f["dmg"] * C["wolf_part"], U.pdir(w["x"], w["y"], H.x[tg], H.y[tg])):
			f["bites"] += 1
			sim.emit(tag("ab_drop", {"x": H.x[tg], "y": H.y[tg]}))
		if H.hp[tg] <= 0.0:
			has = false
			f["tgt"] = 0
			f["bites"] = 0
			continue
		if f["bites"] >= int(C["wolf_bites"]) and not boss(H, tg) and H.freeze_lock[tg] <= sim.time:
			f["bites"] = 0
			freeze(H, tg, C["wolf_freeze_s"])
			H.freeze_lock[tg] = sim.time + C["wolf_lock"]
	if has and holding >= 2 and not boss(H, tg) and H.freeze_lock[tg] <= sim.time:
		H.hit_stun[tg] = maxf(H.hit_stun[tg], 0.12)
	f["pack"]["show"] = show if _a(f, C) > 0.05 else []

## Donnerluchs: every jump lands at another enemy in reach of the lynx (never the one before, the last three only if
## no other is there) and strikes it; with nobody in reach it jumps back to the hero.
func _lynx(sim, f: Dictionary, C: Dictionary, on: bool) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	f["next"] -= U.DT
	if f["next"] > 0.0 or not on:
		return
	f["next"] = C["lynx_every"]
	var last: Array = f["last"]
	var nl := last.size()
	var best := -1
	var bd := 1.0e9
	for e in around(H, f["x"], f["y"], C["lynx_range"]):
		if U.pdist(H.x[e], H.y[e], hero.x, hero.y) > f["r"] * 1.3:
			continue
		var dd := U.pdist(H.x[e], H.y[e], f["x"], f["y"])
		if nl > 0 and last[nl - 1] == H.ids[e]:
			dd += 100000.0
		elif last.has(H.ids[e]):
			dd += 1000.0
		if dd < bd:
			bd = dd
			best = e
	var ox: float = f["x"]
	var oy: float = f["y"]
	if best < 0:
		if U.pdist(ox, oy, hero.x, hero.y) < 70.0:
			return
		var ba := U.pdir(hero.x, hero.y, ox, oy)
		f["x"] = hero.x + U.ldx(30.0, ba)
		f["y"] = hero.y + U.ldy(18.0, ba)
	else:
		var la := U.pdir(ox, oy, H.x[best], H.y[best]) + (hh(f["jumps"], f["id"]) - 0.5) * 140.0
		f["x"] = H.x[best] + U.ldx(17.0, la)
		f["y"] = H.y[best] + U.ldy(10.0, la) + 2.0
		last.append(H.ids[best])
		if last.size() > 3:
			last.remove_at(0)
		sim.emit(tag("ab_chain", {"x": ox, "y": oy, "points": PackedVector2Array([Vector2(H.x[best], H.y[best])]), "forks": [], "big": false}))
		if hit(sim, best, f["dmg"] * C["lynx_part"], U.pdir(ox, oy, H.x[best], H.y[best])) and H.hp[best] > 0.0:
			shock(H, best, float(U.gm_round(C["lynx_shock"] * 60.0)))
	f["jumps"] += 1
	if absf(f["x"] - ox) > 2.0:
		f["face"] = 1.0 if f["x"] >= ox else -1.0

## Sturmfalke: circles above the hero (st 0), stoops on the strongest enemy in reach (st 1), carries a normal one up
## (st 2) and lets it go; the fall harms it and those it lands beside. x, y: the place under the falcon, fz: its height.
func _falcon(sim, f: Dictionary, C: Dictionary, on: bool) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var d: Dictionary = f["drop"]
	if not d.is_empty():
		var de := alive(H, d["e"])
		d["t"] += U.DT
		if de < 0:
			f["drop"] = {}
		else:
			var du := minf(1.0, d["t"] / C["falcon_drop"])
			H.lift[de] = d["h"] * (1.0 - du * du)
			H.hit_stun[de] = maxf(H.hit_stun[de], 0.15)
			if du >= 1.0:
				f["drop"] = {}
				H.lift[de] = 0.0
				var ex := H.x[de]
				var ey := H.y[de]
				var me := H.ids[de]
				sim.emit(tag("ab_land", {"x": ex, "y": ey, "radius": C["falcon_r"]}))
				hit(sim, de, f["dmg"] * C["falcon_fall"], 270.0)
				for e in around(H, ex, ey, C["falcon_r"]):
					if H.ids[e] != me:
						hit(sim, e, f["dmg"] * C["falcon_splash"], U.pdir(ex, ey, H.x[e], H.y[e]))
	var cx := hero.x
	var cy := hero.y - 6.0
	match int(f["st"]):
		0:
			f["ang"] += 150.0 * U.DT
			var gx := cx + U.ldx(C["falcon_ring"], f["ang"])
			var gy := cy + U.ldy(C["falcon_ring"], f["ang"])
			var k := minf(1.0, U.DT * 6.0)
			f["x"] = lerpf(f["x"], gx, k)
			f["y"] = lerpf(f["y"], gy, k)
			f["fz"] = lerpf(f["fz"], C["falcon_alt"], k)
			f["next"] -= U.DT
			if f["next"] <= 0.0 and on:
				var L := strong(H, cx, cy, f["r"])
				if L.size() > 0:
					f["prey"] = H.ids[L[mini(f["idx"], L.size() - 1)]]
					f["st"] = 1
					f["t"] = 0.0
					f["sx"] = f["x"]
					f["sy"] = f["y"]
					f["next"] = C["falcon_every"]
				else:
					f["next"] = 0.3
		1:
			var e := alive(H, f["prey"])
			if e < 0:
				f["st"] = 0
				f["prey"] = 0
				f["next"] = minf(f["next"], 0.4)
			else:
				f["t"] += U.DT
				var u := minf(1.0, f["t"] / C["falcon_dive"])
				f["x"] = lerpf(f["sx"], H.x[e], u * u)
				f["y"] = lerpf(f["sy"], H.y[e], u * u)
				f["fz"] = lerpf(C["falcon_alt"], 14.0, u * u)
				if u >= 1.0:
					sim.emit(tag("ab_pierce", {"x": H.x[e], "y": H.y[e], "dir": 270.0}))
					var lift := not boss(H, e)
					var struck := hit(sim, e, f["dmg"] * (C["falcon_grab"] if lift else C["falcon_grab"] + C["falcon_fall"]), 270.0)
					if struck and lift and H.hp[e] > 0.0:
						f["st"] = 2
						f["t"] = 0.0
					else:
						f["st"] = 0
						f["prey"] = 0
		2:
			var e := alive(H, f["prey"])
			if e < 0:
				f["st"] = 0
				f["prey"] = 0
			else:
				f["t"] += U.DT
				var h: float = C["falcon_h"] * minf(1.0, f["t"] / C["falcon_up"])
				H.lift[e] = h
				H.hit_stun[e] = maxf(H.hit_stun[e], 0.15)
				f["x"] = H.x[e]
				f["y"] = H.y[e]
				f["fz"] = h + 18.0
				if f["t"] >= C["falcon_up"] + C["falcon_hold"]:
					f["drop"] = {"e": f["prey"], "t": 0.0, "h": h}
					f["st"] = 0
					f["prey"] = 0
	f["h"] = f["fz"]
	if f["st"] != 0 or not (f["drop"] as Dictionary).is_empty():
		f["dur"] = maxf(f["dur"], f["age"] + 0.2)

## Sandwurm: waits under the ground (st 0), digs to the densest group in reach of the hero while the ground warns
## (st 1), bursts out and stands for a moment (st 2), dives again.
func _worm(sim, f: Dictionary, C: Dictionary, on: bool) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var warn: Dictionary = f["warn"]
	var body: Dictionary = f["body"]
	match int(f["st"]):
		0:
			f["next"] -= U.DT
			if f["next"] <= 0.0 and on:
				var e := dense(H, hero.x, hero.y, f["r"], C["worm_r"], f["idx"])
				if e >= 0:
					f["st"] = 1
					f["t"] = 0.0
					f["ox"] = f["x"]
					f["oy"] = f["y"]
					f["bx"] = H.x[e]
					f["by"] = H.y[e]
				else:
					f["next"] = 0.3
		1:
			f["t"] += U.DT
			var u := minf(1.0, f["t"] / C["worm_warn"])
			f["x"] = lerpf(f["ox"], f["bx"], u)
			f["y"] = lerpf(f["oy"], f["by"], u)
			if u >= 1.0:
				f["st"] = 2
				f["t"] = 0.0
				_worm_burst(sim, f, C)
		2:
			f["t"] += U.DT
			if f["t"] >= C["worm_up"]:
				f["st"] = 0
				f["next"] = maxf(0.1, C["worm_every"] - C["worm_warn"] - C["worm_up"])
	# the ground warns where it will come up; its body stands for a moment
	warn["x"] = f["x"]
	warn["y"] = f["y"]
	warn["k"] = clampf(f["t"] / C["worm_warn"], 0.0, 1.0) * 0.8 if f["st"] == 1 else 0.0
	body["x"] = f["x"]
	body["y"] = f["y"]
	body["look"] = "shot" if f["st"] == 2 else ""
	body["h"] = 8.0 + 26.0 * sin(clampf(f["t"] / C["worm_up"], 0.0, 1.0) * PI)
	if f["st"] != 0:
		f["dur"] = maxf(f["dur"], f["age"] + 0.2)

## The burst: everyone round the place is hit; normal enemies are thrown back; the nearest weak normal one is swallowed.
func _worm_burst(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var tx: float = f["bx"]
	var ty: float = f["by"]
	var weak: float = f["dmg"] * C["worm_weak"]
	var eat := -1
	var ed := 1.0e9
	sim.emit(tag("ab_quake", {"x": tx, "y": ty, "r0": 0.0, "r1": C["worm_r"], "k": 1}))
	for e in around(H, tx, ty, C["worm_r"]):
		var a := U.pdir(tx, ty, H.x[e], H.y[e])
		if not hit(sim, e, f["dmg"] * C["worm_part"], a) or H.hp[e] <= 0.0 or boss(H, e):
			continue
		H.knock_vx[e] = U.ldx(C["worm_push"], a)
		H.knock_vy[e] = U.ldy(C["worm_push"], a)
		H.hit_stun[e] = maxf(H.hit_stun[e], 0.3)
		var dd := U.pdist(tx, ty, H.x[e], H.y[e])
		if H.hp[e] <= weak and dd < ed and not H.is_elite(e):
			ed = dd
			eat = e
	if eat >= 0:
		H.damage(sim, eat, H.hp[eat] * 4.0 + 1.0, kind(), 270.0)
		if H.hp[eat] <= 0.0:
			H.flags[eat] |= Horde.F_EATEN      # swallowed: no body stays behind
			H.knock_vx[eat] = 0.0
			H.knock_vy[eat] = 0.0
			sim.emit(tag("ab_pierce", {"x": tx, "y": ty, "dir": 270.0}))

## Lichtkranich: walks slowly after the hero and dances beside her. Its circle heals the hero while she stands in it;
## a feather flies to the nearest enemy that does not carry the light yet, harms it and marks it.
func _crane(sim, f: Dictionary, C: Dictionary, on: bool) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var gx: float = hero.x + f["side"] * 44.0
	var gy := hero.y + 3.0
	var dd := U.pdist(f["x"], f["y"], gx, gy)
	if dd > 14.0:
		var stp := minf(dd, C["crane_speed"] * U.DT)
		var wa := U.pdir(f["x"], f["y"], gx, gy)
		f["x"] += U.ldx(stp, wa)
		f["y"] += U.ldy(stp, wa)
		f["face"] = 1.0 if gx >= f["x"] else -1.0
	var inside: bool = on and U.pdist(hero.x, hero.y, f["x"], f["y"]) <= C["crane_r"]
	if inside:
		f["heal"] += C["crane_heal"] * U.DT
		if f["heal"] >= 0.5:
			heal(sim, f["heal"])
			f["heal"] = 0.0
	f["next"] -= U.DT
	if f["next"] <= 0.0 and on:
		var best := -1
		var bd := 1.0e9
		for e in around(H, f["x"], f["y"], C["crane_range"]):
			var d2 := U.pdist(H.x[e], H.y[e], f["x"], f["y"]) + (1000.0 if float(_marks.get(H.ids[e], -1.0)) > sim.time else 0.0)
			if d2 < bd:
				bd = d2
				best = e
		if best >= 0:
			f["next"] = C["crane_every"]
			(f["feathers"] as Array).append({"x": f["x"] + f["face"] * 6.0, "y": f["y"], "e": H.ids[best], "age": 0.0})
		else:
			f["next"] = 0.2
	var feathers: Array = f["feathers"]
	var show: Array = []
	var i := feathers.size() - 1
	while i >= 0:
		var q: Dictionary = feathers[i]
		q["age"] += U.DT
		var e := alive(H, q["e"])
		if e < 0 or q["age"] > 1.5:
			feathers.remove_at(i)
			i -= 1
			continue
		var d3 := U.pdist(q["x"], q["y"], H.x[e], H.y[e])
		var st2 := minf(d3, C["crane_fly"] * U.DT)
		var qa := U.pdir(q["x"], q["y"], H.x[e], H.y[e])
		q["x"] += U.ldx(st2, qa)
		q["y"] += U.ldy(st2, qa)
		if d3 <= 8.0:
			feathers.remove_at(i)
			sim.emit(tag("ab_drop", {"x": H.x[e], "y": H.y[e]}))
			if hit(sim, e, f["dmg"] * C["crane_part"], qa):
				_marks[q["e"]] = sim.time + C["crane_mark_s"]
		else:
			show.append(Vector3(q["x"], q["y"], 16.0))
		i -= 1
	# the marks: a small light over every enemy that carries the light of a feather
	for eid in _marks.keys():
		var m := alive(H, eid)
		if m < 0 or _marks[eid] <= sim.time:
			_marks.erase(eid)
		elif show.size() < 30:
			show.append(Vector3(H.x[m], H.y[m], 40.0))
	f["plumes"]["show"] = show
	var circle: Dictionary = f["circle"]
	circle["x"] = f["x"]
	circle["y"] = f["y"]
	circle["rot"] = f["age"] * 40.0
	circle["fade"] = _a(f, C) * (1.0 if inside else 0.55)
	if feathers.size() > 0:
		f["dur"] = maxf(f["dur"], f["age"] + 0.2)

## Nachtraben: every raven picks the nearest enemy in reach of the hero that few others peck at, flies to it, pecks
## and curses it (_raven_deaths makes a raven of a cursed enemy that dies).
func _ravens(sim, f: Dictionary, C: Dictionary, on: bool) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var T := PackedInt32Array()
	var looked := false
	var birds: Array = f["birds"]
	var nb := birds.size()
	var show: Array = []
	for i in nb:
		var b: Dictionary = birds[i]
		var be := alive(H, b["e"])
		if on and be < 0:
			b["e"] = 0
			if not looked:
				T = around(H, hero.x, hero.y, f["r"])
				looked = true
			var bd := 1.0e9
			for e in T:
				if H.hp[e] <= 0.0:
					continue
				var d2 := U.pdist(H.x[e], H.y[e], b["x"], b["y"])
				for q in nb:
					if q != i and birds[q]["e"] == H.ids[e]:
						d2 += 140.0
				if d2 < bd:
					bd = d2
					be = e
			if be >= 0:
				b["e"] = H.ids[be]
		var has := on and be >= 0
		var gx: float
		var gy: float
		var gz: float
		if has:
			gx = H.x[be] + U.ldx(13.0, b["a"] + f["age"] * 120.0)
			gy = H.y[be] + U.ldy(5.0, b["a"] + f["age"] * 120.0)
			gz = RAVEN_H
		else:
			gx = hero.x + U.ldx(40.0, b["a"] + f["age"] * 70.0)
			gy = hero.y + U.ldy(24.0, b["a"] + f["age"] * 70.0)
			gz = 30.0
		var dd := U.pdist(b["x"], b["y"], gx, gy)
		if dd > 1.0:
			var stp := minf(dd, C["raven_speed"] * U.DT)
			var ba := U.pdir(b["x"], b["y"], gx, gy)
			b["x"] += U.ldx(stp, ba)
			b["y"] += U.ldy(stp, ba)
		b["z"] = lerpf(b["z"], gz, minf(1.0, U.DT * 6.0))
		show.append(Vector3(b["x"], b["y"], b["z"]))
		if not has or dd > 18.0:
			continue
		b["peck"] -= U.DT
		if b["peck"] > 0.0:
			continue
		b["peck"] = C["raven_every"]
		if hit(sim, be, f["dmg"] * C["raven_part"], U.pdir(b["x"], b["y"], H.x[be], H.y[be])) and H.hp[be] > 0.0 and not boss(H, be):
			_curse[H.ids[be]] = [sim.time + C["raven_curse_s"], f["id"]]
	f["flock"]["show"] = show if _a(f, C) > 0.05 else []

## Nachtraben: a cursed enemy that died becomes one more raven of the flock that cursed it (fm_wesen_death); a flock
## that is full or leaving takes none, another one may.
func _raven_deaths(sim) -> void:
	var H: Horde = sim.horde
	var C := AbilityData.cfg("wesen")
	for k in H.died_ids.size():
		var eid := H.died_ids[k]
		if not _curse.has(eid):
			continue
		var cu: Array = _curse[eid]
		_curse.erase(eid)
		if cu[0] < sim.time:
			continue
		var pick: Dictionary = {}
		for f in things:
			if f.has("pic") or f["age"] >= f["stay"] - C["leave"] or (f["birds"] as Array).size() >= f["cap"]:
				continue
			if pick.is_empty() or f["id"] == cu[1]:
				pick = f
		if pick.is_empty():
			continue
		var p: Vector2 = H.died[k]
		var b := _bird(p.x, p.y, (pick["birds"] as Array).size())
		b["z"] = 8.0
		(pick["birds"] as Array).append(b)
		sim.emit(tag("ab_drop", {"x": p.x, "y": p.y}))
	# curses whose time ran out
	if _curse.size() > 64:
		for eid in _curse.keys():
			if _curse[eid][0] < sim.time:
				_curse.erase(eid)
