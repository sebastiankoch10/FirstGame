class_name FormGeschoss
extends Form
## Form Geschoss: a single thing flies at a target (scripts/form_geschoss of GameMaker). Eight abilities share the
## budget of the form (damage D per shot, one shot more at ranks 5 and 9, "Durchschlag" from rank 6) and spend it
## differently; everything not typed here comes from the table "geschoss" of the data (fm_geschoss_cfg):
##   Spuerklinge (401, steel)     a blade seeks the strongest enemy in reach and flies in curves past the small ones
##   Feuerball (101, fire)        flies through normal enemies, sets them on fire, explodes at the end of the row;
##                                from rank 6 the explosion is much bigger (spell_projectile_step, spell_fireball_explode)
##   Eisblume (601, ice)          strikes and grows into a flower of ice: it slows all near it and bursts, freezing
##                                those round it, when an enemy walks into its heart
##   Donnerkeil (602, lightning)  no flight: after a blink one bolt from the sky into the strongest enemy, which is
##                                stunned; more shots make the one bolt heavier
##   Rammwind (603, wind)         a gust grabs the first normal enemy and hurls it on through the horde
##   Walzstein (604, earth)       a ball of stone rolls slowly straight on over everyone; at the end it lies as a rock
##   Pilgerlicht (605, light)     flies to the enemy, strikes and comes back to the hero as a healing spark
##   Seelenfresser (606, dark)    a maw of shadow eats its way through a row; every bite makes it bigger and heals
## "Durchschlag" gives each what fits it: the blade flies on once, the flower bursts wider, the bolt strikes those
## beside, the thrown enemy flies farther, the stone is bigger, the spark strikes on its way back, the maw grows on.
## Bosses are never thrown, stunned, frozen or swallowed.

const SHOT_H := 18.0              # height of a shot in the picture (art pixels over its ground point)
const NOSE := 21.0                # the point of contact lies this far ahead of the shot
const FLY_H := 30.0               # height of the flight over the floor (art pixels on the figures)
const CANDIDATES := 12

var shots: Array = []             # {x, y, dir, life, hits, damage, id, radius, big}
var next_shot := 1

func rows(power: float, a: int, b: int) -> Array:
	var va := values_at(power, a)
	var vb := values_at(power, b)
	var out: Array = [["Schaden", fmt(va["damage"]), fmt(vb["damage"])], ["Abklingzeit", secs(va["cooldown"] / 60.0), secs(vb["cooldown"] / 60.0)]]
	if el == 0:
		out.append(["Radius", fmt(va["radius"]), fmt(vb["radius"])])
	elif el == 2:
		out[0] = ["Ein Blitz", fmt(va["damage"] * va["stages"]), fmt(vb["damage"] * vb["stages"])]
	else:
		out.append(["Zugleich", str(va["stages"]), str(vb["stages"])])
	return out

func cast(sim, v: Dictionary) -> bool:
	if el != 0:
		var H: Horde = sim.horde
		var near := H.nearest(sim.hero.x, sim.hero.y, v["range"])
		if near < 0:
			return false
		_cast_own(sim, v, near)
		return true
	var t := _target(sim, v)
	if t < 0:
		return false
	if chose("meteor"):
		_meteor(sim, v, t)
		return true
	if chose("twins"):
		# Zwillinge: two smaller balls, the second on the nearest group clear of the first explosion
		var w := v.duplicate()
		w["damage"] = v["damage"] * 0.7
		w["radius"] = v["radius"] * 0.75
		_launch(sim, w, t)
		_launch(sim, w, _second(sim, t, v["radius"], v["range"]))
		return true
	_launch(sim, v, t)
	return true

func step(sim) -> void:
	var i := shots.size() - 1
	while i >= 0:
		if _fly(sim, shots[i]):
			shots.remove_at(i)
		i -= 1
	run_things(sim, _move)

## The Feuerball shows its shots in flight; every other one its things.
func pictures() -> Array:
	if el != 0:
		return things
	var out: Array = []
	for s in shots:
		out.append({"id": s["id"], "x": s["x"], "y": s["y"] + 10.0, "look": "shot", "h": SHOT_H, "s": 1.0})
	return out

## The enemy whose surroundings hold the most enemies, among the twelve nearest in reach and in the picture; -1
## without one.
func _target(sim, v: Dictionary) -> int:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var reach: float = v["range"]
	var near := H.nearest(hero.x, hero.y, reach)
	if near < 0:
		return -1
	var cand: Array = []
	var seen := PackedInt32Array()
	for i in H.count:
		if H.hp[i] <= 0.0 or not H.visible(i):
			continue
		seen.append(i)
		if absf(H.x[i] - hero.x) > reach or absf(H.y[i] - hero.y) > reach:
			continue
		var d := U.pdist(hero.x, hero.y, H.x[i], H.y[i])
		if d <= reach:
			cand.append([d, i])
	cand.sort_custom(func(a, b): return a[0] < b[0] if a[0] != b[0] else a[1] < b[1])
	if cand.size() > CANDIDATES:
		cand.resize(CANDIDATES)
	var best := near
	var best_n := 0
	var rad: float = v["radius"]
	for c in cand:
		var cx := H.x[c[1]]
		var cy := H.y[c[1]]
		var n := 0
		for j in seen:
			if absf(H.x[j] - cx) <= rad and absf(H.y[j] - cy) <= rad and U.pdist(cx, cy, H.x[j], H.y[j]) <= rad:
				n += 1
		if n > best_n:
			best_n = n
			best = c[1]
	return best

func _launch(sim, v: Dictionary, target: int) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var d := AbilityData.entry(id)
	var speed: float = d["projectile_speed"]
	var contact := AbilityData.rule("fireball_contact")
	var tx := H.x[target]
	var ty := H.y[target] - 10.0
	var dir := U.pdir(hero.x, hero.y - 10.0, tx, ty)
	var sx := hero.x + U.ldx(18.0, dir)
	var sy := hero.y - 10.0 + U.ldy(18.0, dir)
	# the shot reaches the end of the row behind the target
	var ux := U.ldx(1.0, dir)
	var uy := U.ldy(1.0, dir)
	var reach := U.pdist(sx, sy, tx, ty)
	var limit: float = v["range"]
	for i in H.count:
		if H.hp[i] <= 0.0:
			continue
		var dx := H.x[i] - sx
		var dy := H.y[i] - 10.0 - sy
		var along := ux * dx + uy * dy
		if along <= reach or along > limit:
			continue
		var span := contact + 0.5 * (absf(uy) * 24.0 + absf(ux) * 40.0)
		if absf(ux * dy - uy * dx) <= span:
			reach = along
	var life := mini(int(ceilf(limit / speed)), maxi(4, int(ceilf(reach / speed))))
	var s := {"x": sx, "y": sy, "dir": dir, "life": life, "hits": [], "damage": v["damage"], "id": next_shot, "radius": v["radius"], "big": v["big"],
		"speed": speed, "contact": contact, "burn_time": float(U.gm_round(d["ignite_time"])), "burn_dps": float(d["ignite_dps"])}
	next_shot += 1
	shots.append(s)
	sim.emit(tag("ab_cast", {"x": sx, "y": sy, "dir": dir, "shot": s["id"]}))

## One step of a shot; true when it is gone.
func _fly(sim, s: Dictionary) -> bool:
	var H: Horde = sim.horde
	var speed: float = s["speed"]
	var contact: float = s["contact"]
	var steps := maxi(1, int(ceilf(speed / 2.0)))
	# only enemies near this step of the flight can be met: the fine steps test just those
	var near := PackedInt32Array()
	var lim := speed + NOSE + contact + Horde.CONTACT_R + 4.0
	var bx: float = s["x"]
	var by: float = s["y"] + 10.0
	for i in H.count:
		if absf(H.x[i] - bx) < lim and absf(H.y[i] - by) < lim and H.hp[i] > 0.0:
			near.append(i)
	for n in steps:
		s["x"] += U.ldx(speed / steps, s["dir"])
		s["y"] += U.ldy(speed / steps, s["dir"])
		var px: float = s["x"] + U.ldx(NOSE, s["dir"])
		var py: float = s["y"] + U.ldy(NOSE, s["dir"])
		var hits: Array = s["hits"]
		for i in near:
			if H.hp[i] <= 0.0 or hits.has(H.ids[i]):
				continue
			if U.pdist(px, py, H.x[i], H.y[i] - 10.0) > contact + Horde.CONTACT_R:
				continue
			hits.append(H.ids[i])
			dmg(sim, i, s["damage"], s["dir"])
			H.ignite(i, s["burn_time"], s["burn_dps"])
			sim.emit(tag("ab_pierce", {"x": H.x[i], "y": H.y[i], "dir": s["dir"]}))
		if sim.map.blocked(px, py, 4.0) or not sim.map.play.grow(60.0).has_point(Vector2(px, py)):
			_explode(sim, s, px, py)
			return true
	s["life"] -= 1
	if s["life"] <= 0:
		_explode(sim, s, s["x"], s["y"])
		return true
	return false

func _explode(sim, s: Dictionary, px: float, py: float) -> void:
	var H: Horde = sim.horde
	var n := 0
	var rad: float = s["radius"]
	for i in H.in_radius(px, py, rad):
		dmg(sim, i, s["damage"], U.pdir(px, py, H.x[i], H.y[i] - 10.0))
		H.ignite(i, s["burn_time"], s["burn_dps"])
		n += 1
	# py is a point 10 above the feet in the logic; the ground point under it lies 10 further south
	sim.emit(tag("ab_burst", {"x": px, "y": py + 10.0, "radius": rad, "dir": s["dir"], "shot": s["id"], "hit": n, "big": s["big"],
		"dry": sim.map.is_dry(px, py + 10.0)}))
	_fire_variants(sim, px, py + 10.0, rad, s["damage"])

# ---------------------------------------------------------------- choice ranks of the Feuerball (spell_variants)

## The second group of the twins: the nearest enemy in reach standing clear of the first explosion (spell_second_target).
func _second(sim, first: int, radius: float, reach: float) -> int:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var best := first
	var bd := reach
	for i in H.count:
		if H.hp[i] <= 0.0 or U.pdist(H.x[i], H.y[i], H.x[first], H.y[first]) <= radius * 1.5 or not H.visible(i):
			continue
		var d := U.pdist(H.x[i], H.y[i], hero.x, hero.y)
		if d < bd:
			bd = d
			best = i
	return best

## Meteor: the ball falls from the sky on the target, biggest radius, normal enemies stagger; it strikes 0.83 s after the
## cast (cast_spell, spell_field_add "meteor" with cycle .55).
func _meteor(sim, v: Dictionary, t: int) -> void:
	var H: Horde = sim.horde
	var p := Vector2(H.x[t], H.y[t])
	Fields.add(self, "fall", p.x, p.y, v["radius"] * 2.6, float(U.gm_round(v["damage"] * 1.5)), 1.1,
		{"points": [p], "gap": 0.55, "stun": 0.5, "rock": true, "cycle": 0.55})
	sim.emit(tag("ab_cast", {"x": sim.hero.x, "y": sim.hero.y - 10.0, "dir": U.pdir(sim.hero.x, sim.hero.y, p.x, p.y), "shot": 0}))

## After an explosion (also of the meteor): burning ground, three small balls to near groups, a little sun
## (spell_fireball_variants).
func _fire_variants(sim, x: float, gy: float, radius: float, damage: float) -> void:
	if rank < 3:
		return
	if chose("ground"):
		Fields.add(self, "burn", x, gy, radius * 0.7, maxf(1.0, float(U.gm_round(damage * 0.2))), 3.0)
	if chose("core"):
		var H: Horde = sim.horde
		var pts: Array = []
		for e in around(H, x, gy, radius * 2.6):
			if pts.size() >= 3:
				break
			if U.pdist(H.x[e], H.y[e], x, gy) > radius * 0.6:
				pts.append(Vector2(H.x[e], H.y[e]))
		if pts.size() > 0:
			Fields.add(self, "fall", x, gy, radius * 0.45, maxf(1.0, float(U.gm_round(damage * 0.5))), 0.35 + pts.size() * 0.15, {"points": pts, "gap": 0.15})
	if chose("sun"):
		Fields.add(self, "pull", x, gy, radius * 0.8, maxf(1.0, float(U.gm_round(damage * 0.25))), 3.0, {"sun": true})

## The meteor landed: what follows an explosion follows it too.
func field_hit(sim, t: Dictionary, x: float, y: float) -> void:
	if t.get("rock", false):
		_fire_variants(sim, x, y, t["r"] / 2.6, t["dmg"] / 1.5)

# ---------------------------------------------------------------- the abilities of their own (fm_geschoss_cast)

func _cast_own(sim, v: Dictionary, target: int) -> void:
	var C := AbilityData.cfg("geschoss")
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var n := maxi(1, int(v["stages"]))
	var x0 := hero.x
	var y0 := hero.y
	var aim := U.pdir(x0, y0, H.x[target], H.y[target])
	var dmg: float = v["damage"]
	var pierce: bool = v["pierce"]
	var reach: float = v["range"]
	if el == 2:
		# Donnerkeil: one bolt into the strongest, as heavy as all shots together
		var L := strong(H, x0, y0, reach)
		var tg: int = L[0] if L.size() > 0 else target
		add_thing({"st": 0, "x": H.x[tg], "y": H.y[tg], "tgt": H.ids[tg], "dmg": dmg * n, "pierce": pierce, "dur": C["keil_wait"] + 0.5, "look": ""})
		return
	var T := near_list(H, x0, y0, reach, n, target)
	var S0 := strong(H, x0, y0, reach) if el < 0 else []
	var first := 0
	for k in n:
		var tg: int = T[k] if k < T.size() else target
		if S0.size() > 0:
			tg = S0[0]
		var ta := U.pdir(x0, y0, H.x[tg], H.y[tg])
		var f := {"st": 0, "x": x0, "y": y0, "sx": x0, "sy": y0, "dir": ta, "range": reach, "dmg": dmg, "tgt": H.ids[tg], "hit": [],
			"pierce": pierce, "dur": 3.0, "t": 0.0, "look": "shot", "h": SHOT_H, "s": 1.0}
		match el:
			1:
				f["gx"] = H.x[tg]
				f["gy"] = H.y[tg]
				f["next"] = 0.0
				f["s"] = 0.85
			3:
				f["e"] = 0
				f["left"] = reach
				f["gx"] = x0
				f["gy"] = y0
				f["h"] = 14.0
			4:
				f["dir"] = aim + (k - (n - 1) * 0.5) * C["roll_fan"]
				f["x"] = x0 + U.ldx(14.0, f["dir"])
				f["y"] = y0 + U.ldy(14.0, f["dir"])
				f["sx"] = f["x"]
				f["sy"] = f["y"]
				f["left"] = C["roll_dist"]
				f["rr"] = C["roll_r"] * (C["roll_pierce"] if pierce else 1.0)
				f["spin"] = 0.0
				f["dur"] = C["roll_dist"] / C["roll_speed"] + C["roll_rock_s"] + 1.0
				f["look"] = "rock"
				f["r"] = f["rr"]
				f["k"] = 1.0
			5:
				f["struck"] = false
			6:
				f["dir"] = aim + (k - (n - 1) * 0.5) * C["maw_fan"]
				f["left"] = reach
				f["bites"] = 0
				f["cap"] = C["maw_cap"] + (C["maw_pierce"] if pierce else 0.0)
				f["dur"] = reach / C["maw_speed"] + 0.4
				f["h"] = 14.0
			_:
				@warning_ignore("integer_division")
				var sd := (1.0 if k % 2 == 0 else -1.0) * (1.0 + (k / 2) * 0.4)
				f["dir"] = ta + sd * C["seek_curve"]
				f["side"] = sd
				f["more"] = 1 if pierce else 0
				f["dur"] = C["seek_life"]
				f["s"] = 0.75
		var added := add_thing(f)
		if k == 0:
			first = added["id"]
	sim.emit(tag("ab_cast", {"x": x0, "y": y0 - 10.0, "dir": aim, "shot": first}))

func _move(sim, f: Dictionary) -> void:
	var C := AbilityData.cfg("geschoss")
	match el:
		1:
			_bloom(sim, f, C)
		2:
			_keil(sim, f, C)
		3:
			_ram(sim, f, C)
		4:
			_roll(sim, f, C)
		5:
			_pilgrim(sim, f, C)
		6:
			_maw(sim, f, C)
		_:
			_seek(sim, f, C)

func _spent(f: Dictionary, more: float) -> void:
	f["dur"] = minf(f["dur"], f["age"] + more)
	f["look"] = ""

## Spuerklinge: steers to its prey (the strongest enemy), swerves round others ahead of it and strikes only the prey;
## with "Durchschlag" it flies on to the next strongest once (fm_gs_seek).
func _seek(sim, f: Dictionary, C: Dictionary) -> void:
	if f["st"] == 1:
		return
	var H: Horde = sim.horde
	var tg := alive(H, f["tgt"])
	if tg < 0:
		f["tgt"] = 0
		for i in strong(H, f["x"], f["y"], f["range"] * 0.7):
			if not (f["hit"] as Array).has(H.ids[i]):
				tg = i
				break
		if tg < 0:
			f["st"] = 1
			_spent(f, 0.25)
			return
		f["tgt"] = H.ids[tg]
	var dd := U.pdist(f["x"], f["y"], H.x[tg], H.y[tg])
	var want := U.pdir(f["x"], f["y"], H.x[tg], H.y[tg])
	var stp: float = C["seek_speed"] * U.DT
	if dd > 50.0:
		# a small one ahead: round it
		for e in around(H, f["x"] + U.ldx(20.0, f["dir"]), f["y"] + U.ldy(20.0, f["dir"]), C["seek_dodge"]):
			if e == tg:
				continue
			want += (-1.0 if U.adiff(U.pdir(f["x"], f["y"], H.x[e], H.y[e]), f["dir"]) >= 0.0 else 1.0) * C["seek_swerve"]
			break
	# it turns tighter the longer it flies, so it always arrives
	var turn: float = 360.0 if dd < 50.0 else C["seek_turn"] * U.DT * (1.0 + f["age"] * 2.0)
	f["dir"] += clampf(U.adiff(want, f["dir"]), -turn, turn)
	if dd <= stp + 8.0:
		f["x"] = H.x[tg]
		f["y"] = H.y[tg]
		(f["hit"] as Array).append(H.ids[tg])
		hit(sim, tg, f["dmg"], f["dir"])
		sim.emit(tag("ab_pierce", {"x": f["x"], "y": f["y"], "dir": f["dir"]}))
		if f["more"] > 0:
			f["more"] -= 1
			f["tgt"] = 0
			f["dir"] += f["side"] * 100.0
		else:
			f["st"] = 1
			_spent(f, 0.3)
	else:
		f["x"] += U.ldx(stp, f["dir"])
		f["y"] += U.ldy(stp, f["dir"])

## Eisblume: flies to its target (st 0), strikes and grows (st 1) and slows all near it; once grown, the first enemy
## in its heart makes it burst (st 2): everyone round it is hit, normal enemies freeze. Nobody came: it melts (st 3).
func _bloom(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	match int(f["st"]):
		0:
			var tg := alive(H, f["tgt"])
			if tg >= 0:
				f["gx"] = H.x[tg]
				f["gy"] = H.y[tg]
			var dd := U.pdist(f["x"], f["y"], f["gx"], f["gy"])
			var stp: float = C["bloom_speed"] * U.DT
			if dd > 1.0:
				f["dir"] = U.pdir(f["x"], f["y"], f["gx"], f["gy"])
			if dd > stp + 8.0:
				f["x"] += U.ldx(stp, f["dir"])
				f["y"] += U.ldy(stp, f["dir"])
				return
			f["x"] = f["gx"]
			f["y"] = f["gy"]
			f["st"] = 1
			f["t"] = 0.0
			f["dur"] = f["age"] + C["bloom_s"] + 0.6
			f["look"] = "field"
			f["r"] = C["bloom_slow_r"]
			f["k"] = 0.3
			f["core"] = true
			if tg >= 0:
				hit(sim, tg, f["dmg"] * C["bloom_hit"], f["dir"])
			sim.emit(tag("ab_pierce", {"x": f["x"], "y": f["y"], "dir": f["dir"]}))
		1:
			f["t"] += U.DT
			f["next"] -= U.DT
			f["k"] = 0.3 + 0.7 * clampf(f["t"] / C["bloom_grow"], 0.0, 1.0)
			if f["next"] <= 0.0:
				f["next"] = 0.2
				for i in around(H, f["x"], f["y"], C["bloom_slow_r"]):
					slow(H, i, 24.0, C["bloom_chill_boss"] if boss(H, i) else C["bloom_chill"])
			if f["t"] < C["bloom_grow"]:
				return
			if f["t"] >= C["bloom_s"]:
				f["st"] = 3
				f["t"] = 0.0
				f["dur"] = f["age"] + 0.4
				return
			if around(H, f["x"], f["y"], C["bloom_core"]).is_empty():
				return
			var br: float = C["bloom_r"] * (C["bloom_pierce"] if f["pierce"] else 1.0)
			var n := 0
			for e in around(H, f["x"], f["y"], br):
				n += 1
				if not hit(sim, e, f["dmg"] * C["bloom_part"], U.pdir(f["x"], f["y"], H.x[e], H.y[e])) or H.hp[e] <= 0.0 or boss(H, e):
					continue
				if sim.time < H.freeze_lock[e]:
					continue
				freeze(H, e, C["bloom_freeze_s"])
				H.freeze_lock[e] = sim.time + C["bloom_lock"]
			f["st"] = 2
			f["t"] = 0.0
			f["dur"] = f["age"] + 0.45
			f["look"] = ""
			sim.emit(tag("ab_burst", {"x": f["x"], "y": f["y"], "radius": br, "dir": f["dir"], "shot": f["id"], "hit": n, "big": f["pierce"],
				"dry": sim.map.is_dry(f["x"], f["y"])}))
		_:
			f["t"] += U.DT
			f["k"] = maxf(0.0, 1.0 - f["t"] / 0.4)

## Donnerkeil: after a blink the bolt falls on its target: one heavy hit, a normal enemy is stunned; with
## "Durchschlag" those beside it are struck too (fm_gs_keil).
func _keil(sim, f: Dictionary, C: Dictionary) -> void:
	if f["st"] != 0:
		return
	var H: Horde = sim.horde
	var tg := alive(H, f["tgt"])
	if tg >= 0:
		f["x"] = H.x[tg]
		f["y"] = H.y[tg]
	if f["age"] < C["keil_wait"]:
		return
	f["st"] = 1
	if tg < 0:
		var N := around(H, f["x"], f["y"], 30.0)
		if N.is_empty():
			sim.emit(tag("ab_strike", {"x": f["x"], "y": f["y"], "radius": 0.0, "big": false, "hit": 0}))
			return
		tg = N[0]
	var me := H.ids[tg]
	var n := 1
	if hit(sim, tg, f["dmg"], 270.0) and H.hp[tg] > 0.0 and not boss(H, tg):
		H.hit_stun[tg] = maxf(H.hit_stun[tg], C["keil_stun"])
		shock(H, tg, float(U.gm_round(C["keil_stun"] * 60.0)))
	if f["pierce"]:
		for i in around(H, f["x"], f["y"], C["keil_splash_r"]):
			if H.ids[i] != me:
				hit(sim, i, f["dmg"] * C["keil_splash"], U.pdir(f["x"], f["y"], H.x[i], H.y[i]))
				n += 1
	sim.emit(tag("ab_strike", {"x": f["x"], "y": f["y"], "radius": C["keil_splash_r"] if f["pierce"] else 0.0, "big": f["pierce"], "hit": n}))

## Rammwind: the gust flies straight (st 0); the first enemy it meets is hit, a normal one is grabbed and flies on
## along the line (st 1), striking and pushing aside everyone it passes; it lands hard (st 2). st 3: spent (fm_gs_ram).
func _ram(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	match int(f["st"]):
		0:
			var stp: float = C["ram_speed"] * U.DT
			f["x"] += U.ldx(stp, f["dir"])
			f["y"] += U.ldy(stp, f["dir"])
			f["left"] -= stp
			var T := around(H, f["x"], f["y"], 12.0)
			if T.size() > 0:
				var e := T[0]
				(f["hit"] as Array).append(H.ids[e])
				sim.emit(tag("ab_pierce", {"x": H.x[e], "y": H.y[e], "dir": f["dir"]}))
				var grab := hit(sim, e, f["dmg"] * C["ram_part"], f["dir"]) and H.hp[e] > 0.0 and not boss(H, e)
				if grab:
					f["e"] = H.ids[e]
					f["st"] = 1
					f["left"] = C["ram_dist"] * (C["ram_pierce"] if f["pierce"] else 1.0)
					f["gx"] = H.x[e]
					f["gy"] = H.y[e]
					f["dur"] = f["age"] + f["left"] / C["ram_fly"] + 0.6
					f["s"] = 1.3
				else:
					f["st"] = 3
					_spent(f, 0.3)
				return
			if f["left"] <= 0.0:
				f["st"] = 3
				_spent(f, 0.25)
		1:
			var e := alive(H, f["e"])
			if e < 0:
				f["st"] = 3
				_spent(f, 0.25)
				return
			var stp: float = minf(f["left"], C["ram_fly"] * U.DT)
			var nx := H.x[e] + U.ldx(stp, f["dir"])
			var ny := H.y[e] + U.ldy(stp, f["dir"])
			var halt := false
			var play: Rect2 = sim.map.play
			if nx < play.position.x + 12.0 or ny < play.position.y + 12.0 or nx > play.end.x - 12.0 or ny > play.end.y - 12.0 or sim.map.blocked(nx, ny, 4.0):
				halt = true
			else:
				H.x[e] = nx
				H.y[e] = ny
				f["left"] -= stp
			H.hit_stun[e] = maxf(H.hit_stun[e], 0.15)
			f["x"] = H.x[e]
			f["y"] = H.y[e]
			for o in around(H, H.x[e], H.y[e], C["ram_r"]):
				if o == e or (f["hit"] as Array).has(H.ids[o]):
					continue
				(f["hit"] as Array).append(H.ids[o])
				sim.emit(tag("ab_pierce", {"x": H.x[o], "y": H.y[o], "dir": f["dir"]}))
				if boss(H, o):
					halt = true      # nobody flies through a boss
				if hit(sim, o, f["dmg"] * C["ram_bump"], f["dir"]) and H.hp[o] > 0.0 and not boss(H, o):
					var sd := 90.0 if U.adiff(U.pdir(f["gx"], f["gy"], H.x[o], H.y[o]), f["dir"]) >= 0.0 else -90.0
					H.push(o, f["dir"] + sd, C["ram_push"])
					H.hit_stun[o] = maxf(H.hit_stun[o], 0.2)
			if halt or f["left"] <= 0.0:
				f["st"] = 2
				_spent(f, 0.35)
				if hit(sim, e, f["dmg"] * C["ram_last"], f["dir"]):
					H.hit_stun[e] = maxf(H.hit_stun[e], 0.4)
				sim.emit(tag("ab_burst", {"x": H.x[e], "y": H.y[e], "radius": C["ram_r"] * 2.0, "dir": f["dir"], "shot": f["id"], "hit": 1, "big": false,
					"dry": sim.map.is_dry(H.x[e], H.y[e])}))

## Walzstein: rolls straight on (st 0) and hits everyone it rolls over once; normal enemies stagger aside. Where it
## stops it lies as a rock (st 1) that pushes normal enemies off it, then it crumbles (st 2) (fm_gs_roll).
func _roll(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	match int(f["st"]):
		0:
			var stp: float = minf(f["left"], C["roll_speed"] * U.DT)
			var nx: float = f["x"] + U.ldx(stp, f["dir"])
			var ny: float = f["y"] + U.ldy(stp, f["dir"])
			var play: Rect2 = sim.map.play
			if nx < play.position.x + 16.0 or ny < play.position.y + 16.0 or nx > play.end.x - 16.0 or ny > play.end.y - 16.0 or sim.map.blocked(nx, ny, 6.0):
				f["left"] = 0.0
			else:
				f["x"] = nx
				f["y"] = ny
				f["left"] -= stp
				f["spin"] += stp / f["rr"] * (-1.0 if U.ldx(1.0, f["dir"]) >= 0.0 else 1.0)
			for e in around(H, f["x"], f["y"], f["rr"]):
				if (f["hit"] as Array).has(H.ids[e]):
					continue
				(f["hit"] as Array).append(H.ids[e])
				sim.emit(tag("ab_pierce", {"x": H.x[e], "y": H.y[e], "dir": f["dir"]}))
				if hit(sim, e, f["dmg"] * C["roll_part"], f["dir"]) and H.hp[e] > 0.0 and not boss(H, e):
					var sd := 90.0 if U.adiff(U.pdir(f["sx"], f["sy"], H.x[e], H.y[e]), f["dir"]) >= 0.0 else -90.0
					H.push(e, f["dir"] + sd, C["roll_push"])
					H.hit_stun[e] = maxf(H.hit_stun[e], C["roll_stun"])
			if f["left"] <= 0.0:
				f["st"] = 1
				f["t"] = 0.0
				f["dur"] = f["age"] + C["roll_rock_s"] + 0.4
				sim.emit(tag("ab_land", {"x": f["x"], "y": f["y"], "radius": f["rr"]}))
		1:
			f["t"] += U.DT
			if f["t"] >= C["roll_rock_s"]:
				f["st"] = 2
				f["t"] = 0.0
				return
			for e in around(H, f["x"], f["y"], f["rr"]):
				if not boss(H, e):
					H.push(e, U.pdir(f["x"], f["y"], H.x[e], H.y[e]), C["roll_push"])
		_:
			f["t"] += U.DT
			f["k"] = maxf(0.0, 1.0 - f["t"] / 0.4)

## Pilgerlicht: flies to its target (st 0; the nearest other one if it is gone) and strikes; then the spark flies
## back to the hero (st 1) and heals her; with "Durchschlag" it strikes who it passes on its way back (fm_gs_pilgrim).
func _pilgrim(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	match int(f["st"]):
		0:
			var tg := alive(H, f["tgt"])
			if tg < 0:
				var bd := 1.0e9
				for i in around(H, f["x"], f["y"], 160.0):
					var d2 := U.pdist(f["x"], f["y"], H.x[i], H.y[i])
					if d2 < bd:
						bd = d2
						tg = i
				if tg < 0:
					f["st"] = 2
					_spent(f, 0.2)
					return
				f["tgt"] = H.ids[tg]
			var dd := U.pdist(f["x"], f["y"], H.x[tg], H.y[tg])
			var stp: float = C["pil_speed"] * U.DT
			if dd > 1.0:
				f["dir"] = U.pdir(f["x"], f["y"], H.x[tg], H.y[tg])
			if dd > stp + 8.0:
				f["x"] += U.ldx(stp, f["dir"])
				f["y"] += U.ldy(stp, f["dir"])
				return
			f["x"] = H.x[tg]
			f["y"] = H.y[tg]
			(f["hit"] as Array).append(H.ids[tg])
			f["struck"] = hit(sim, tg, f["dmg"], f["dir"])
			sim.emit(tag("ab_pierce", {"x": f["x"], "y": f["y"], "dir": f["dir"]}))
			if f["struck"]:
				f["st"] = 1
				f["t"] = 0.0
				f["dur"] = f["age"] + 3.0
				f["s"] = 0.6
			else:
				f["st"] = 2
				_spent(f, 0.2)
		1:
			f["t"] += U.DT
			var dd := U.pdist(f["x"], f["y"], hero.x, hero.y)
			var stp: float = C["pil_back"] * (1.0 + f["t"]) * U.DT
			if dd > 1.0:
				f["dir"] = U.pdir(f["x"], f["y"], hero.x, hero.y)
			if f["pierce"]:
				for i in around(H, f["x"], f["y"], 10.0):
					if not (f["hit"] as Array).has(H.ids[i]):
						(f["hit"] as Array).append(H.ids[i])
						hit(sim, i, f["dmg"] * C["pil_pass"], f["dir"])
			if dd > stp + 10.0:
				f["x"] += U.ldx(stp, f["dir"])
				f["y"] += U.ldy(stp, f["dir"])
				return
			heal(sim, C["pil_heal"])
			f["x"] = hero.x
			f["y"] = hero.y
			f["st"] = 2
			_spent(f, 0.2)

## Seelenfresser: flies straight on and bites everyone it reaches once. Every bite makes it bigger and stronger and
## gives the hero some life; a normal enemy that dies of the bite is eaten, no body stays (fm_gs_maw).
func _maw(sim, f: Dictionary, C: Dictionary) -> void:
	if f["st"] != 0:
		return
	var H: Horde = sim.horde
	var stp: float = C["maw_speed"] * U.DT
	f["x"] += U.ldx(stp, f["dir"])
	f["y"] += U.ldy(stp, f["dir"])
	f["left"] -= stp
	var ate := 0
	for e in around(H, f["x"], f["y"], C["maw_r"] + f["bites"] * C["maw_grow"]):
		if (f["hit"] as Array).has(H.ids[e]):
			continue
		(f["hit"] as Array).append(H.ids[e])
		if not hit(sim, e, f["dmg"] * C["maw_part"] * (1.0 + C["maw_bonus"] * f["bites"]), f["dir"]):
			continue
		if H.hp[e] <= 0.0 and not boss(H, e) and not H.is_elite(e):
			H.flags[e] |= Horde.F_EATEN
		f["bites"] = mini(int(f["cap"]), int(f["bites"]) + 1)
		f["s"] = 1.0 + 0.12 * f["bites"]
		ate += 1
		sim.emit(tag("ab_pierce", {"x": H.x[e], "y": H.y[e], "dir": f["dir"]}))
	if ate > 0:
		heal(sim, C["maw_heal"] * ate)
	if f["left"] <= 0.0 or not sim.map.play.grow(-8.0).has_point(Vector2(f["x"], f["y"])):
		f["st"] = 1
		_spent(f, 0.3)

