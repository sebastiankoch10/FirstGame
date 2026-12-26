class_name FormAura
extends Form
## Form Aura (passive): a circle the hero carries (fm_aura_step of GameMaker, scripts/form_aura and passives_v3). Without
## an element the Stahlkreis (501): once a second everyone in the circle is struck. Fire Funkenflug (700): sparks jump
## off her and set the ground alight. Ice Frosthauch (304): slows everyone in the circle, a pulse pushes them back.
## Lightning Elmsfeuer (702): a spark jumps from enemy to enemy. Wind Windspiel (703): three whirls circle her and
## carry who gets into one. Earth Grenzsteine (704): four stones walk with her; nobody stands in one. Light Himmelsauge
## (705): an eye over her burns the strongest in the circle. Darkness Totenkranz (706): the souls of who dies in the
## circle make its strike stronger. Bosses are never carried, pushed or staggered. Frosthauch has choice ranks of its
## own (passives_v3, spell_event_roll, spell_variant_damage_taken): wider, a trail of frost behind her roll, a pulse that
## freezes, armour from the slowed, a cold that hurts, a slow that reaches further.

var t := 0.0                      # seconds since the last deed
var n := 0                        # deeds so far: sparks, targets that go round
var radius := 0.0                 # for the picture
var pulse := 0.0                  # the circle flares when it strikes (picture)
var ang := 0.0                    # Windspiel: the turn of the whirls
var sparks: Array = []            # Funkenflug: sparks in flight, then fires on the ground (things)
var fires: Array = []
var whirls: Array = []            # Windspiel: {e (enemy id), left, x, y, pic}
var stones: Array = []            # Grenzsteine: pictures
var souls: Array = []             # Totenkranz: {until, x, y, age}
var eye := 0                      # Himmelsauge: the enemy it looks at
var ex := 0.0
var ey := 0.0
var aura_tick := 0.0              # Frosthauch: the cold is renewed four times a second
var pulse_t := 0.0
var aura_n := 0                   # Frosthauch: renewals of the cold so far (Schneesturm hurts every fourth)
var next_hit := {}                # enemy id -> second before which the whirls and stones leave it alone (fm_au_next)
var _pic: Dictionary = {}         # the picture of the eye or of the souls

func _cfg() -> Dictionary:
	return AbilityData.cfg("aura")

func targets(lv: int) -> int:
	var C := _cfg()
	return int(C["elm_n"]) + int(floorf(lv / float(C["elm_more"])))

func rows(power: float, a: int, b: int) -> Array:
	var C := _cfg()
	var va := values_at(power, a)
	var vb := values_at(power, b)
	var r := ["Radius", fmt(va["radius"]), fmt(vb["radius"])]
	match el:
		0:
			return [r, ["Brandherd je halbe Sekunde", fmt(maxf(1.0, va["damage"] * C["fire_part"])), fmt(maxf(1.0, vb["damage"] * C["fire_part"]))],
				["Funken je Sekunde", "2", "2"]]
		1:
			return [r, ["Verlangsamung", "%d %%" % roundi((1.0 - va["slow"]) * 100.0), "%d %%" % roundi((1.0 - vb["slow"]) * 100.0)],
				["Frostpuls alle", secs(va["pulse_every"]), secs(vb["pulse_every"])]]
		2:
			return [["Schaden je Funke", fmt(maxf(1.0, va["damage"] * C["elm_part"])), fmt(maxf(1.0, vb["damage"] * C["elm_part"]))],
				["Gegner je Funke", str(targets(a)), str(targets(b))], r]
		3:
			return [r, ["Schaden je Wirbel", fmt(maxf(1.0, va["damage"] * C["wind_part"])), fmt(maxf(1.0, vb["damage"] * C["wind_part"]))],
				["Wirbel", str(C["wind_n"]), str(C["wind_n"])]]
		4:
			return [r, ["Schaden je Stein", fmt(maxf(1.0, va["damage"] * C["stone_part"])), fmt(maxf(1.0, vb["damage"] * C["stone_part"]))],
				["Steine", str(C["stone_n"]), str(C["stone_n"])]]
		5:
			return [r, ["Schaden je Blick", fmt(maxf(1.0, va["damage"] * C["eye_part"])), fmt(maxf(1.0, vb["damage"] * C["eye_part"]))],
				["Blicke je Sekunde", "4", "4"]]
		6:
			var full: float = C["soul_base"] + C["soul_part"] * C["soul_max"]
			return [r, ["Schaden je Sekunde", fmt(maxf(1.0, va["damage"] * C["soul_base"])), fmt(maxf(1.0, vb["damage"] * C["soul_base"]))],
				["Mit %d Seelen" % int(C["soul_max"]), fmt(maxf(1.0, va["damage"] * full)), fmt(maxf(1.0, vb["damage"] * full))]]
	return [r, ["Schaden je Sekunde", fmt(va["damage"]), fmt(vb["damage"])]]

func step(sim) -> void:
	var v := values(sim)
	var C := _cfg()
	radius = v["radius"]
	t += U.DT
	pulse = maxf(0.0, pulse - U.DT)
	match el:
		0:
			_sparks(sim, v, C)
		1:
			_frost(sim, v)
		2:
			_elm(sim, v, C)
		3:
			_whirls(sim, v, C)
		4:
			_stones(sim, v, C)
		5:
			_eye(sim, v, C)
		6:
			_wreath(sim, v, C)
		_:
			if t >= v["every"]:      # Stahlkreis: once a second everyone in the ring
				t = 0.0
				pulse = 0.25
				var hero: Hero = sim.hero
				if area(sim, hero.x, hero.y, radius, v["damage"]) > 0:
					casts += 1
	if next_hit.size() > 400:
		for k in next_hit.keys():
			if next_hit[k] < sim.time:
				next_hit.erase(k)

## Funkenflug: a spark jumps off her twice a second, every second one toward an enemy near the circle. Where it lands
## the ground burns for a while: who stands there is struck again and again and catches fire.
func _sparks(sim, v: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var hx := hero.x
	var hy := hero.y
	var R: float = radius
	var D: float = v["damage"]
	if t >= C["spark_every"]:
		t = 0.0
		var a := hh(n, 7) * 360.0
		var dist := R * lerpf(C["spark_near"], 1.0, hh(n, 19))
		var T := around(H, hx, hy, R * 1.2)
		if T.size() > 0 and n % 2 == 0:
			var e := T[(n / 2) % T.size()]
			a = U.pdir(hx, hy, H.x[e], H.y[e])
			dist = minf(R * 1.2, U.pdist(hx, hy, H.x[e], H.y[e]))
		var x1 := hx + U.ldx(dist, a)
		var y1 := hy + U.ldy(dist, a)
		var tries := 0
		while not open(sim, x1, y1 - 6.0, 4.0) and tries < 3:
			dist *= 0.5
			x1 = hx + U.ldx(dist, a)
			y1 = hy + U.ldy(dist, a)
			tries += 1
		sparks.append(add_picture({"look": "shot", "x": hx, "y": hy, "x0": hx, "y0": hy, "x1": x1, "y1": y1, "h": 24.0, "s": 0.5,
			"lit": 0.6, "dur": 1.0e9, "seed": n}))
		n += 1
	var fly: float = C["spark_fly"]
	var i := sparks.size() - 1
	while i >= 0:
		var s: Dictionary = sparks[i]
		s["age"] += U.DT
		var u := clampf(s["age"] / fly, 0.0, 1.0)
		s["x"] = lerpf(s["x0"], s["x1"], u)
		s["y"] = lerpf(s["y0"], s["y1"], u)
		s["h"] = lerpf(24.0, 0.0, u) + float(C["spark_h"]) * sin(PI * u)
		if s["age"] >= fly:
			sparks.remove_at(i)
			things.erase(s)
			if fires.size() >= int(C["fire_max"]):
				things.erase(fires[0])
				fires.remove_at(0)
			fires.append(add_picture({"look": "field", "x": s["x1"], "y": s["y1"], "r": C["fire_r"], "k": 0.0, "core": true, "dur": 1.0e9, "next": 0.0}))
			casts += 1
		i -= 1
	var steps := frames(C["fire_burn_s"])
	i = fires.size() - 1
	while i >= 0:
		var f: Dictionary = fires[i]
		if f["age"] >= f["next"]:
			f["next"] += C["fire_tick"]
			for e in around(H, f["x"], f["y"], C["fire_r"]):
				mend(sim, counts(H, e), Vector2(H.x[e], H.y[e]))      # who stands in her fires gives her life
				if hit(sim, e, D * C["fire_part"], U.pdir(f["x"], f["y"], H.x[e], H.y[e])) and H.hp[e] > 0.0:
					burn(H, e, steps, D * C["fire_burn_part"])
		f["age"] += U.DT
		var fs: float = C["fire_s"]
		f["k"] = clampf(minf(f["age"] / 0.15, (fs - f["age"]) / 0.5), 0.0, 1.0) * 1.3
		if f["age"] >= fs:
			fires.remove_at(i)
			things.erase(f)
		i -= 1

## Frosthauch: the cold in the circle is renewed four times a second and slows everyone in it; every few seconds a
## pulse pushes the normal enemies back (pv3_step of GameMaker).
func _frost(sim, v: Dictionary) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	aura_tick -= U.DT
	pulse_t += U.DT
	if aura_tick > 0.0:
		return
	aura_tick = 0.25
	var near := 0
	var caught := 0.0
	var push: bool = pulse_t >= v["pulse_every"]
	var rr: float = v["radius"]
	for i in H.count:
		if push and H.hp[i] > 0.0 and boss(H, i) and gap(sim, i) <= rr:      # its body counts, not its middle
			caught += BOSS_COUNTS
		if H.hp[i] <= 0.0 or absf(H.x[i] - hero.x) > rr or absf(H.y[i] - hero.y) > rr:
			continue
		var dd := U.pdist(H.x[i], H.y[i], hero.x, hero.y)
		if dd > rr:
			continue
		slow(H, i, 30.0, v["slow"])
		near += 1
		if not boss(H, i):
			caught += 1.0
		if push and dd > 0.0 and not boss(H, i):
			var pa := U.pdir(hero.x, hero.y, H.x[i], H.y[i])
			H.knock_vx[i] = clampf(H.knock_vx[i] + U.ldx(v["push"], pa), -190.0, 190.0)
			H.knock_vy[i] = clampf(H.knock_vy[i] + U.ldy(v["push"], pa), -190.0, 190.0)
	if push and (near > 0 or caught > 0.0):
		pulse_t = 0.0
		pulse = 0.35
		mend(sim, caught)                  # the more the pulse catches, the more it heals
		casts += 1
		sim.emit(tag("ab_burst", {"x": hero.x, "y": hero.y, "radius": rr, "big": false, "dry": sim.map.is_dry(hero.x, hero.y)}))

## Once more right now (Ausweichen, Vergeltung): the cold pushes, every other circle strikes all who stand in it.
func act(sim) -> void:
	var hero: Hero = sim.hero
	if el == 1:
		pulse_t = 1.0e6
		aura_tick = 0.0
		return
	pulse = 0.25
	casts += 1
	var r: float = values(sim)["radius"]
	area(sim, hero.x, hero.y, r, maxf(1.0, values(sim)["damage"]))
	sim.emit(tag("ab_burst", {"x": hero.x, "y": hero.y, "radius": r, "big": false, "dry": sim.map.is_dry(hero.x, hero.y)}))

## Elmsfeuer: once a second a spark jumps from her to an enemy in the circle and on from enemy to enemy; everyone
## struck is shocked. With nobody in the circle it waits (fm_au_elm).
func _elm(sim, v: Dictionary, C: Dictionary) -> void:
	if t < v["every"]:
		return
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var T := H.in_radius(hero.x, hero.y - 10.0, radius)
	if T.is_empty():
		return
	t = 0.0
	pulse = 0.25
	var hit_amount := maxf(1.0, v["damage"] * C["elm_part"])
	var shock_steps := frames(C["elm_shock"])
	var jump: float = C["elm_jump"]
	var e := T[n % T.size()]
	var taken: Array = []
	var points := PackedVector2Array()
	var px := hero.x
	var py := hero.y
	var k := 0
	var count := targets(rank)
	while k < count and e >= 0:
		taken.append(H.ids[e])
		var ex2 := H.x[e]
		var ey2 := H.y[e]
		points.append(Vector2(ex2, ey2))
		mend(sim, counts(H, e), Vector2(ex2, ey2))                # every jump of the spark heals
		dmg(sim, e, hit_amount, U.pdir(px, py, ex2, ey2))
		if H.hp[e] > 0.0:
			shock(H, e, shock_steps)
		px = ex2
		py = ey2
		k += 1
		e = next_free(H, px, py, jump, taken)
	n += 1
	casts += 1
	sim.emit(tag("ab_spark", {"x": hero.x, "y": hero.y, "points": points, "gap": C["elm_gap"]}))

## Windspiel: three small whirls circle her. An enemy that gets into one is struck; a normal one rides it along the
## circle for a moment and is dropped elsewhere, dazed. One whirl carries one enemy; nobody twice in a row.
func _whirls(sim, v: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var now: float = sim.time
	var orb: float = radius * C["wind_orbit"]
	var cnt: int = C["wind_n"]
	ang = fmod(ang + C["wind_spin"] * U.DT, 360.0)
	while whirls.size() < cnt:
		whirls.append({"e": 0, "left": 0.0, "x": hero.x, "y": hero.y, "pic": add_picture({"look": "field", "x": hero.x, "y": hero.y,
			"r": C["wind_r"], "k": 1.2, "core": true, "dur": 1.0e9})})
	for i in cnt:
		var w: Dictionary = whirls[i]
		var a: float = ang + i * 360.0 / cnt
		w["x"] = hero.x + U.ldx(orb, a)
		w["y"] = hero.y + U.ldy(orb, a)
		w["pic"]["x"] = w["x"]
		w["pic"]["y"] = w["y"]
		var c := alive(H, w["e"])
		if c >= 0 and w["left"] > 0.0:
			w["left"] -= U.DT
			if open(sim, w["x"], w["y"] - 6.0, 8.0):
				H.x[c] = w["x"]
				H.y[c] = w["y"]
			H.lift[c] = C["wind_h"]
			H.hit_stun[c] = maxf(H.hit_stun[c], 0.15)
			if w["left"] <= 0.0:
				H.lift[c] = 0.0
				H.hit_stun[c] = maxf(H.hit_stun[c], C["wind_stun"])
				next_hit[H.ids[c]] = now + C["wind_lock"]
				w["e"] = 0
			continue
		w["e"] = 0
		for e in around(H, w["x"], w["y"], C["wind_r"]):
			var eid := H.ids[e]
			if next_hit.get(eid, -1.0) > now:
				continue
			next_hit[eid] = now + C["wind_lock"]
			mend(sim, counts(H, e), Vector2(H.x[e], H.y[e]))      # whom a whirl gets heals her
			if not hit(sim, e, v["damage"] * C["wind_part"], U.pdir(hero.x, hero.y, H.x[e], H.y[e])):
				continue
			casts += 1
			pulse = 0.25
			if H.hp[e] > 0.0 and not boss(H, e) and w["e"] == 0:
				w["e"] = eid
				w["left"] = C["wind_carry"]

## Grenzsteine: four stones stand on a circle round her and walk with her. A normal enemy cannot stand in one: it is
## pushed out. Who touches one is struck and staggers, each enemy once a second.
func _stones(sim, v: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var now: float = sim.time
	var orb: float = radius * C["stone_orbit"]
	var rr: float = C["stone_r"]
	var cnt: int = C["stone_n"]
	while stones.size() < cnt:
		stones.append(add_picture({"look": "rock", "x": hero.x, "y": hero.y, "r": rr, "h": 0.0, "k": 1.0, "spin": stones.size() * 1.7, "dur": 1.0e9}))
	for i in cnt:
		var a := 45.0 + i * 360.0 / cnt
		var sx := hero.x + U.ldx(orb, a)
		var sy := hero.y + U.ldy(orb, a)
		stones[i]["x"] = sx
		stones[i]["y"] = sy
		stones[i]["k"] = 1.0 + 0.25 * pulse / 0.25
		for e in around(H, sx, sy, rr + 4.0):
			var b := boss(H, e)
			if not b:
				var da := U.pdir(sx, sy, H.x[e], H.y[e])
				var nx := sx + U.ldx(rr + 8.0, da)
				var ny := sy + U.ldy(rr + 8.0, da)
				if U.pdist(sx, sy, H.x[e], H.y[e]) < rr + 8.0 and open(sim, nx, ny - 6.0, 6.0):
					H.x[e] = nx
					H.y[e] = ny
			var eid := H.ids[e]
			if next_hit.get(eid, -1.0) > now:
				continue
			next_hit[eid] = now + C["stone_every"]
			mend(sim, counts(H, e), Vector2(H.x[e], H.y[e]))      # who runs into a stone gives her life
			if not hit(sim, e, v["damage"] * C["stone_part"], U.pdir(sx, sy, H.x[e], H.y[e])):
				continue
			casts += 1
			pulse = 0.25
			if H.hp[e] > 0.0 and not b:
				H.hit_stun[e] = maxf(H.hit_stun[e], C["stone_stun"])

## Himmelsauge: the eye over her looks at the strongest enemy in the circle; its gaze burns it four times a second for
## as long as it stays in the circle.
func _eye(sim, v: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	if _pic.is_empty():
		_pic = add_picture({"look": "shot", "x": hero.x, "y": hero.y, "h": 62.0, "s": 0.9, "lit": 0.8, "dur": 1.0e9})
	_pic["x"] = hero.x
	_pic["y"] = hero.y
	_pic["h"] = float(C["eye_h"]) * AbilityData.rule("hero_scale") + sin(sim.time * 2.0) * 2.0
	var L := strong(H, hero.x, hero.y, radius)
	if L.is_empty():
		eye = 0
		t = minf(t, C["eye_tick"])
		return
	var e: int = L[0]
	eye = H.ids[e]
	ex = H.x[e]
	ey = H.y[e]
	if t >= C["eye_tick"]:
		t = 0.0
		mend(sim, 1.0)                     # as long as the gaze rests on someone
		if hit(sim, e, v["damage"] * C["eye_part"], U.pdir(hero.x, hero.y, ex, ey)):
			n += 1
			if n % 4 == 1:
				casts += 1
			sim.emit(tag("ab_spark", {"x": hero.x, "y": hero.y, "points": PackedVector2Array([Vector2(ex, ey)]), "gap": 0.0}))

## Totenkranz: once a second everyone in the circle is struck, weakly at first; every soul that circles her makes the
## strike stronger. Who dies in the circle leaves its soul with her for some seconds (fm_aura_death).
func _wreath(sim, v: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var now: float = sim.time
	for p in H.died:
		if U.pdist(p.x, p.y, hero.x, hero.y) <= radius + 12.0:
			if souls.size() >= int(C["soul_max"]):
				souls.remove_at(0)
			souls.append({"until": now + C["soul_s"], "x": p.x, "y": p.y, "age": 0.0})
	var i := souls.size() - 1
	while i >= 0:
		souls[i]["age"] += U.DT
		if souls[i]["until"] <= now:
			souls.remove_at(i)
		i -= 1
	if _pic.is_empty():
		_pic = add_picture({"look": "dots", "x": hero.x, "y": hero.y, "show": [], "ds": 0.12, "dur": 1.0e9})
	var k: float = AbilityData.rule("hero_scale")
	var show: Array = []
	for j in souls.size():
		var s: Dictionary = souls[j]
		var a: float = sim.time * 90.0 + j * 360.0 / souls.size()
		var u := clampf(s["age"] / 0.4, 0.0, 1.0)
		show.append(Vector3(lerpf(s["x"], hero.x + U.ldx(26.0 * k, a), u), lerpf(s["y"], hero.y + U.ldy(9.0 * k, a), u),
			lerpf(10.0, (22.0 + sin(sim.time * 3.0 + j) * 3.0) * k, u)))
	_pic["x"] = hero.x
	_pic["y"] = hero.y
	_pic["show"] = show
	if t < v["every"]:
		return
	t = 0.0
	pulse = 0.25
	var T := around(H, hero.x, hero.y, radius)
	if not T.is_empty():                   # every soul heals with the strike; a boss dies only once, so it counts as some
		mend(sim, souls.size() + (float(C["soul_boss"]) if Array(T).any(func(e: int) -> bool: return boss(H, e)) else 0.0))
	if area(sim, hero.x, hero.y, radius, maxf(1.0, v["damage"] * (C["soul_base"] + C["soul_part"] * souls.size()))) > 0:
		casts += 1
