class_name FormSchild
extends Form
## Form Schild (passive): a shell that takes damage before her life does (fm_schild_* of GameMaker, scripts/form_schild,
## passives_v3 and abilities_v3). Without an element the Eisenhuelle (502): it fills again bit by bit after some
## seconds without a hit and strikes everyone close by when it breaks. Fire Flammenschild (710): who strikes it catches
## fire. Ice Splitterschild (302): fills at once and bursts when it breaks. Lightning Blitzableiter (712): every hit it
## takes jumps back as a bolt. Wind Gegenwind (713): stands in front of her only and sends shots from the front back.
## Earth Bollwerk (310): no shell; standing still she takes less damage. Light Lebensschild (303): heals her when it
## breaks. Darkness Schattenzwilling (716): when it breaks her shadow stays and lures the enemies for some seconds.

var cur := 0.0                    # what the shell still takes
var cap := 0.0
var calm := 99.0                  # seconds since the last hit on the hero
var flash := 0.0                  # picture: the shell lights up when it takes a hit or refills
var breaks := 0
var blocked := 0.0
var pending := 0.0                # Lebensschild: the heal of a broken shell, given after the hit
var still := 0.0                  # Bollwerk: seconds she stands
var mx := 0.0
var my := 0.0
var twin: Dictionary = {}         # Schattenzwilling: the shadow that stays (a thing)
var backs: Array = []             # Gegenwind: shots sent back (things)
var firm := 0.0                   # Bollwerk: seconds it stands firm whatever she does (act)

func _cfg() -> Dictionary:
	return AbilityData.cfg("schild")

## The Fassungen of before fill at once (pv3_step); the form and its own abilities fill bit by bit (fm_schild_step).
func _whole() -> bool:
	return id == 302 or id == 303

func rows(power: float, a: int, b: int) -> Array:
	var C := _cfg()
	var va := values_at(power, a)
	var vb := values_at(power, b)
	if el == 4:
		return [["Weniger Schaden im Stand", "%d %%" % roundi(va["reduce"] * 100.0), "%d %%" % roundi(vb["reduce"] * 100.0)],
			["Stillstand", secs(va["still"]), secs(vb["still"])]]
	var out: Array = [["Schild", fmt(va["capacity"]), fmt(vb["capacity"])], ["Aufladung ohne Treffer", secs(va["recharge"]), secs(vb["recharge"])]]
	match el:
		5:
			out.append(["Heilung beim Zerbrechen", fmt(va["heal"]), fmt(vb["heal"])])
		2:
			out.append(["Blitz je Treffer", fmt(maxf(1.0, va["damage"] * C["rod_part"])), fmt(maxf(1.0, vb["damage"] * C["rod_part"]))])
		3:
			out.append(["Geschoss zurueck", fmt(maxf(1.0, va["damage"] * C["wind_back"])), fmt(maxf(1.0, vb["damage"] * C["wind_back"]))])
		6:
			out.append(["Zerbricht: Schaden", fmt(maxf(1.0, va["damage"] * C["twin_part"])), fmt(maxf(1.0, vb["damage"] * C["twin_part"]))])
		_:
			out.append(["Zerbricht: Schaden", fmt(va["damage"]), fmt(vb["damage"])])
	return out

## The capacity follows the rank; a new rank fills what it adds.
func ranked(sim, _old: int) -> void:
	if el == 4:
		return
	_fit(values(sim)["capacity"])

func _fit(mx_cap: float) -> void:
	if mx_cap > cap:
		cur += mx_cap - cap
	cap = mx_cap
	cur = minf(cur, cap)

func step(sim) -> void:
	var hero: Hero = sim.hero
	calm += U.DT
	flash = maxf(0.0, flash - U.DT)
	_twin_step(sim)
	_backs_step(sim)
	if el == 4:        # Bollwerk: standing still (ab3_pv_step)
		_bulwark(sim)
		return
	var v := values(sim)
	_fit(v["capacity"])
	if cur >= cap:
		return
	if _whole():
		if calm >= v["recharge"]:
			cur = cap
			flash = 0.3
			sim.emit(tag("ab_shield_full", {"x": hero.x, "y": hero.y}))
	elif calm >= v["recharge"]:
		cur = minf(cap, cur + cap * U.DT)
		if cur >= cap:
			flash = 0.3
			sim.emit(tag("ab_shield_full", {"x": hero.x, "y": hero.y}))

## Bollwerk: standing still (ab3_pv_step).
func _bulwark(sim) -> void:
	var hero: Hero = sim.hero
	still = 0.0 if U.pdist(mx, my, hero.x, hero.y) > 0.5 else still + U.DT
	firm = maxf(0.0, firm - U.DT)
	mx = hero.x
	my = hero.y
	cap = 1.0
	cur = 1.0 if _stands(sim) else 0.0
	if cur > 0.0:
		mend(sim, U.DT)                    # standing still heals her

func _stands(sim) -> bool:
	return firm > 0.0 or still >= float(values(sim)["still"])

## Once more right now (Ausweichen, Vergeltung): the shell is whole again, the Bollwerk stands firm for a moment.
func act(sim) -> void:
	if el == 4:
		firm = 2.0
		flash = 0.3
	else:
		fill(sim, cap)

## The shell takes `amount` more.
func fill(sim, amount: float) -> void:
	if el == 4 or cap <= 0.0 or cur >= cap:
		return
	cur = minf(cap, cur + amount)
	flash = 0.3
	if cur >= cap:
		sim.emit(tag("ab_shield_full", {"x": sim.hero.x, "y": sim.hero.y}))

## Bollwerk: standing still she takes less damage.
func taken_factor(sim) -> float:
	if el != 4:
		return 1.0
	return 1.0 - values(sim)["reduce"] if _stands(sim) else 1.0

func absorb(sim, amount: float) -> float:
	if el == 4:
		return amount
	calm = 0.0
	if amount <= 0.0 or cur <= 0.0:
		return amount
	var hero: Hero = sim.hero
	var H: Horde = sim.horde
	var C := _cfg()
	var v := values(sim)
	var D: float = v.get("damage", 0.0)
	var by := hitter(sim)
	# Gegenwind: the wall of wind stands in front of her only; a blow from behind passes
	if el == 3 and by >= 0 and absf(U.adiff(U.pdir(hero.x, hero.y, H.x[by], H.y[by]), hero.facing)) > C["wind_arc"]:
		return amount
	var take := minf(cur, amount)
	cur -= take
	blocked += take
	flash = 0.25
	sim.emit(tag("ab_shield_hit", {"x": hero.x, "y": hero.y, "amount": take, "left": cur}))
	if el == 3:
		mend(sim, take)                                # part of what the wall of wind takes comes back as life
	var at := striker(sim)
	if el == 0 and at >= 0 and gap(sim, at) <= C["fire_reach"]:
		_burn(sim, at, D * C["fire_part"], D, spared(sim, at))      # who strikes the shell catches fire
	if el == 2:
		_rod(sim, by, D)                               # every hit it takes jumps back as a bolt
	if cur <= 0.0:
		_break(sim, v)
	return amount - take

## Lebensschild: the heal of the broken shell comes after the hit, so it is not lost at full life.
func after_hit(sim) -> void:
	if pending > 0.0 and sim.hero.hp > 0.0:
		heal(sim, pending)
	pending = 0.0

func _burn(sim, e: int, amount: float, D: float, spares := false) -> void:
	var H: Horde = sim.horde
	var C := _cfg()
	mend(sim, counts(H, e), Vector2(H.x[e], H.y[e]))   # who catches fire on the shell gives her life
	if not spares and hit(sim, e, amount, U.pdir(sim.hero.x, sim.hero.y, H.x[e], H.y[e])) and H.hp[e] > 0.0:
		burn(H, e, frames(C["fire_burn_s"]), D * C["fire_burn_part"])

## Blitzableiter: a bolt from her to the attacker (without one: to the nearest enemy) and on to the next ones.
func _rod(sim, by: int, D: float) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var C := _cfg()
	var e := by
	if e < 0 or U.pdist(H.x[e], H.y[e], hero.x, hero.y) > C["rod_reach"]:
		e = next_free(H, hero.x, hero.y, C["rod_near"], [])
	var taken: Array = []
	var points := PackedVector2Array()
	var px := hero.x
	var py := hero.y
	var k := 0
	while k < int(C["rod_n"]) and e >= 0:
		taken.append(H.ids[e])
		var ex := H.x[e]
		var ey := H.y[e]
		points.append(Vector2(ex, ey))
		mend(sim, counts(H, e), Vector2(ex, ey))       # every jump of the bolt heals
		if hit(sim, e, D * C["rod_part"], U.pdir(px, py, ex, ey)) and H.hp[e] > 0.0:
			shock(H, e, frames(C["rod_shock"]))
		px = ex
		py = ey
		k += 1
		e = next_free(H, px, py, C["rod_jump"], taken)
	if k > 0:
		casts += 1
		sim.emit(tag("ab_chain", {"x": hero.x, "y": hero.y, "points": points, "forks": [], "big": false}))

## The shell breaks: it strikes everyone in its radius, each ability in its own way.
func _break(sim, v: Dictionary) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var C := _cfg()
	breaks += 1
	casts += 1
	if el == 5:        # Lebensschild: it heals her (after the hit)
		pending += v["heal"]
		sim.emit(tag("ab_shield_break", {"x": hero.x, "y": hero.y, "radius": 56.0, "hit": 0, "dry": sim.map.is_dry(hero.x, hero.y)}))
		return
	var D: float = v["damage"]
	var r: float = v["radius"]
	var part := 1.0
	match el:
		2:
			part = C["rod_break"]
		3:
			part = C["wind_gust"]
		6:
			part = C["twin_part"]
	var n := 0
	for e in around(H, hero.x, hero.y, r):
		var dir := U.pdir(hero.x, hero.y - 10.0, H.x[e], H.y[e] - 10.0)
		n += 1
		if el == 0:
			_burn(sim, e, D, D)
			continue
		if el == 1:
			mend(sim, counts(H, e), Vector2(H.x[e], H.y[e]))   # Splitterschild: everyone the shards strike heals her
		if not hit(sim, e, D * part, dir) or H.hp[e] <= 0.0:
			continue
		if el == 2:
			shock(H, e, frames(C["rod_shock"]))
		if el == 3 and not boss(H, e):
			var a := U.pdir(hero.x, hero.y, H.x[e], H.y[e])
			H.knock_vx[e] = U.ldx(C["wind_push"], a)
			H.knock_vy[e] = U.ldy(C["wind_push"], a)
	if el == 6:        # the shadow steps out of her and stays where the shell broke
		if not twin.is_empty():
			things.erase(twin)
		twin = add_picture({"look": "field", "x": hero.x, "y": hero.y, "r": 19.0 * AbilityData.rule("hero_scale"), "k": 1.4, "core": true,
			"left": C["twin_s"], "dur": 1.0e9})
	sim.emit(tag("ab_shield_break", {"x": hero.x, "y": hero.y, "radius": r, "hit": n, "dry": sim.map.is_dry(hero.x, hero.y)}))

## The shadow twin lures the normal enemies while it stands.
func _twin_step(sim) -> void:
	if twin.is_empty():
		return
	twin["left"] -= U.DT
	if twin["left"] <= 0.0:
		things.erase(twin)
		twin = {}
		return
	mend(sim, U.DT, Vector2(twin["x"], twin["y"]))      # as long as her shadow stands
	twin["k"] = 1.4 * clampf(twin["left"] / 0.5, 0.0, 1.0)
	sim.horde.lures.append(Vector3(twin["x"], twin["y"], _cfg()["twin_lure"]))

## Gegenwind: a shot from the front goes back to its owner while the wall stands (fm_schild_bullet).
func bullet(sim, src: int, vx: float, vy: float, _amount: float) -> bool:
	if el != 3 or cur <= 0.0:
		return false
	var H: Horde = sim.horde
	var o := alive(H, src)
	if o < 0:
		return false
	var hero: Hero = sim.hero
	var C := _cfg()
	if absf(U.adiff(U.pdir(0.0, 0.0, -vx, -vy), hero.facing)) > C["wind_arc"]:
		return false
	var D: float = values(sim)["damage"]
	var sy := hero.y - 10.0
	var dir := U.pdir(hero.x, sy, H.x[o], H.y[o] - 10.0)
	backs.append(add_picture({"look": "shot", "sx": hero.x, "sy": sy, "x": hero.x, "y": hero.y, "h": 14.0, "s": 0.6, "lit": 0.6,
		"dir": dir, "left": U.pdist(hero.x, hero.y, H.x[o], H.y[o]) + 60.0, "dmg": maxf(1.0, D * C["wind_back"]), "dur": 1.0e9}))
	flash = 0.25
	casts += 1
	return true

## The shots sent back fly 9 units a step and strike the first enemy they meet (fm_step, fm_shot).
func _backs_step(sim) -> void:
	var H: Horde = sim.horde
	var i := backs.size() - 1
	while i >= 0:
		var s: Dictionary = backs[i]
		var stp := 9.0 * U.DT * 60.0
		s["sx"] += U.ldx(stp, s["dir"])
		s["sy"] += U.ldy(stp, s["dir"])
		s["left"] -= stp
		s["x"] = s["sx"]
		s["y"] = s["sy"] + 10.0
		var done: bool = s["left"] <= 0.0
		for e in around(H, s["sx"], s["sy"], 10.0):
			if hit(sim, e, s["dmg"], s["dir"]):
				sim.emit(tag("ab_pierce", {"x": s["x"], "y": s["y"]}))
				done = true
				break
		if done:
			things.erase(s)
			backs.remove_at(i)
		i -= 1
