class_name FormNova
extends Form
## Form Nova: a ring spreads from the hero to all sides (scripts/form_nova of GameMaker). Seven abilities share the
## budget of the form (damage D once for every enemy in the radius, area x 1.6 from rank 6) and spend it differently;
## every number not typed here comes from the table "nova" of the data:
##   Klingenkranz (405, steel)    a wreath of blades runs outward: D once to everyone
##   Feuerrad (640, fire)         eight spokes of flame turn once round the hero; every spoke that sweeps an enemy hits
##                                and burns
##   Frostnova (104, ice)         everyone in the circle is hurt and slowed, normal enemies freeze in place for a moment;
##                                from rank 6 the circle takes about half the picture (cast_spell, combat_area_hit)
##   Blitzkaefig (642, bolt)      a ring of lightning runs out, sweeps the enemies along, stays round the hero as a wall
##                                and walks with her; who touches it is hit, stunned and thrown back
##   Karussell (643, wind)        the ring grabs normal enemies and carries them round the hero; then they fly away
##   Dreibeben (644, earth)       three rings one after the other, each farther out and heavier; the third staggers
##   Strahlenkranz (645, light)   the ring marks everyone it passes; then the strikes of light fall in turn round the
##                                circle
##   Seelensog (646, dark)        the ring takes a piece of life from everyone; soul lights fly back and heal the hero
## Bosses are never carried, stunned or staggered.

const MARK_H := 40.0              # the mark of the Strahlenkranz hovers this high over the feet (art pixels)
const PILLARS_MAX := 18           # spell_pillars_add: at most so many ice pillars stand

var shards := {}                  # Splitter: enemy id -> [second until which it bursts at its death, damage]

func rows(power: float, a: int, b: int) -> Array:
	var va := values_at(power, a)
	var vb := values_at(power, b)
	var C := AbilityData.cfg("nova")
	var Da: float = va["damage"]
	var Db: float = vb["damage"]
	var out: Array = []
	match el:
		0:
			out.append(["Je Speiche", fmt(Da * C["wheel_part"]), fmt(Db * C["wheel_part"])])
			out.append(["Brand je Sekunde", fmt(Da * C["wheel_burn_part"]), fmt(Db * C["wheel_burn_part"])])
		2:
			out.append(["Beruehrung", fmt(Da * C["cage_part"]), fmt(Db * C["cage_part"])])
			out.append(["Dauer", secs(C["cage_s"]), secs(C["cage_s"])])
		3:
			out.append(["Griff", fmt(Da * C["car_grab"]), fmt(Db * C["car_grab"])])
			out.append(["Wurf", fmt(Da * C["car_part"]), fmt(Db * C["car_part"])])
		4:
			var P: Array = C["quake_part"]
			out.append(["Drei Ringe", "%s, %s, %s" % [fmt(Da * P[0]), fmt(Da * P[1]), fmt(Da * P[2])],
				"%s, %s, %s" % [fmt(Db * P[0]), fmt(Db * P[1]), fmt(Db * P[2])]])
		5:
			out.append(["Lichtschlag", fmt(Da * C["halo_part"]), fmt(Db * C["halo_part"])])
			out.append(["Daneben", fmt(Da * C["halo_splash"]), fmt(Db * C["halo_splash"])])
		6:
			out.append(["Treffer", fmt(Da * C["soul_part"]), fmt(Db * C["soul_part"])])
			out.append(["Leben je Seele", "%.1f" % C["soul_heal"], "%.1f" % C["soul_heal"]])
		_:
			out.append(["Schaden", fmt(Da), fmt(Db)])
	out.append(["Abklingzeit", secs(va["cooldown"] / 60.0), secs(vb["cooldown"] / 60.0)])
	out.append(["Radius", fmt(va["radius"]), fmt(vb["radius"])])
	return out

func cast(sim, v: Dictionary) -> bool:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var rad: float = v["radius"]
	# the Frostnova and the Klingenkranz wait until an enemy stands inside their circle, the others look as far as
	# any form (auto_spell_target)
	var reach: float = rad + AbilityData.rule("nova_wait") if (id == 104 or id == 405) else v["range"]
	var target := H.nearest(hero.x, hero.y, reach)
	if target < 0:
		return false
	if el == 1:
		return _frost(sim, v)
	var C := AbilityData.cfg("nova")
	var x0 := hero.x
	var y0 := hero.y
	var aim := U.pdir(x0, y0, H.x[target], H.y[target])
	var f := {"x": x0, "y": y0, "r": rad, "dmg": v["damage"], "aim": aim, "hit": {}, "dur": 0.5, "look": ""}
	var ring := rad
	match el:
		0:
			f["dur"] = C["wheel_turn"] + 0.25
			f["rot"] = aim
			f["last"] = {}
			f["look"] = "spokes"
			ring = 0.0
		2:
			f["dur"] = C["cage_s"]
			f["cr"] = rad * C["cage_r"]
			f["rr"] = 0.0
			f["last"] = {}
			f["swept"] = false
			f["look"] = "ring"
			ring = f["cr"]
		3:
			f["dur"] = C["grow"] + C["car_s"] + 0.4
			f["cr"] = rad * C["car_ring"]
			f["rr"] = 0.0
			f["held"] = []
			f["thrown"] = false
			f["arcs"] = 4
			f["look"] = "ring"
		4:
			f["dur"] = C["quake_at"][2] + 0.55
			f["stage"] = 0
			ring = 0.0
		5:
			f["dur"] = C["grow"] + C["halo_wait"] + C["halo_span"] + 0.5
			f["marks"] = []
			f["next_i"] = 0
			f["sorted"] = false
			f["t0"] = C["grow"] + C["halo_wait"]
			f["gap"] = C["halo_gap"]
			f["show"] = []
			f["look"] = "dots"
		6:
			f["dur"] = 0.75
			f["ds"] = 0.22
			f["souls"] = []
			f["show"] = []
			f["look"] = "dots"
	add_thing(f)
	if ring > 0.0:
		sim.emit(tag("ab_nova", {"x": x0, "y": y0, "radius": ring, "big": v["big"], "hit": 0, "dry": sim.map.is_dry(x0, y0), "dur": C["grow"]}))
	else:
		sim.emit(tag("ab_cast", {"x": x0, "y": y0 - 10.0, "dir": aim}))
	return true

## Frostnova: everyone in the circle is hurt and slowed at once, normal enemies freeze (cast_spell).
func _frost(sim, v: Dictionary) -> bool:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var rad: float = v["radius"]
	var d := AbilityData.entry(id)
	var slow_steps := float(U.gm_round(d["slow_time"]))
	var slow_factor: float = d["slow_factor"]
	var hold: float = d.get("freeze_time", 0.0)
	var cy := hero.y - 10.0
	var n := 0
	for i in H.in_radius(hero.x, cy, rad):
		dmg(sim, i, v["damage"], U.pdir(hero.x, cy, H.x[i], H.y[i] - 10.0))
		slow(H, i, slow_steps, slow_factor)
		n += 1
	if rank >= 3:
		_variants(sim, rad, v["damage"], hold)
	elif hold > 0.0:
		for i in H.in_radius(hero.x, cy, rad):
			freeze(H, i, hold)
	sim.emit(tag("ab_nova", {"x": hero.x, "y": hero.y, "radius": rad, "big": v["big"], "hit": n, "dry": sim.map.is_dry(hero.x, hero.y)}))
	return true

# ---------------------------------------------------------------- choice ranks of the Frostnova (spell_variants)

## Freeze or push, shards on death, frozen ground, ice pillars (spell_nova_variants).
func _variants(sim, rad: float, damage: float, hold: float) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var push := chose("shock")
	var prison := chose("prison")
	var burst := chose("shards")
	for e in H.in_radius(hero.x, hero.y - 10.0, rad):
		if boss(H, e):
			continue
		if push:
			var a := U.pdir(hero.x, hero.y, H.x[e], H.y[e])
			H.knock_vx[e] = U.ldx(320.0, a)
			H.knock_vy[e] = U.ldy(320.0, a)
			H.hit_stun[e] = maxf(H.hit_stun[e], 0.25)
		else:
			freeze(H, e, ((1.5 if H.is_elite(e) else 3.0) if prison else hold))
		if burst:
			shards[H.ids[e]] = [sim.time + maxf(H.hit_stun[e], 0.8) + 0.3, maxf(1.0, float(U.gm_round(damage * 0.5)))]
	if chose("perma"):
		Fields.add(self, "frost", hero.x, hero.y, rad * 0.8, maxf(1.0, float(U.gm_round(damage * 0.1))), 4.0)
	if chose("pillars"):
		var r := maxf(70.0, rad * 0.7)
		for k in 6:
			var a := k * 60.0 + 15.0
			Fields.add(self, "pillar", hero.x + U.ldx(r, a), hero.y + U.ldy(r * 0.8, a), 20.0, 0.0, 5.0)
		var n := 0
		for t in fields:
			if t["kind"] == "pillar":
				n += 1
		while n > PILLARS_MAX:
			for t in fields:
				if t["kind"] == "pillar":
					fields.erase(t)
					break
			n -= 1

## A frozen enemy of the nova bursts into shards when it dies: they strike its neighbours (spell_shatter).
func _shatter(sim) -> void:
	if shards.is_empty():
		return
	var H: Horde = sim.horde
	for k in H.died_ids.size():
		var eid := H.died_ids[k]
		if not shards.has(eid):
			continue
		var s: Array = shards[eid]
		shards.erase(eid)
		if s[0] >= sim.time:
			var p: Vector2 = H.died[k]
			var n := area(sim, p.x, p.y, 62.0, s[1])
			sim.emit(tag("ab_burst", {"x": p.x, "y": p.y, "radius": 62.0, "dir": 270.0, "shot": 0, "hit": n, "big": false, "dry": sim.map.is_dry(p.x, p.y)}))
	if shards.size() > 400:
		for eid in shards.keys():
			if shards[eid][0] < sim.time:
				shards.erase(eid)

func step(sim) -> void:
	_shatter(sim)
	run_things(sim, _move)

func _move(sim, f: Dictionary) -> void:
	var C := AbilityData.cfg("nova")
	if el == 0 or el == 2 or el == 3:
		# wheel, cage and carousel walk with the hero
		f["x"] = sim.hero.x
		f["y"] = sim.hero.y
	match el:
		0:
			_wheel(sim, f, C)
		2:
			_cage(sim, f, C)
		3:
			_carousel(sim, f, C)
		4:
			_quake(sim, f, C)
		5:
			_halo(sim, f, C)
		6:
			_souls(sim, f, C)
		_:
			_blades(sim, f, C)

## The radius the ring has reached.
func _grown(f: Dictionary, C: Dictionary, r: float) -> float:
	return r * minf(1.0, f["age"] / C["grow"])

## The direction from the middle of the ring to an enemy.
func _out(H: Horde, f: Dictionary, e: int) -> float:
	return U.pdir(f["x"], f["y"], H.x[e], H.y[e])

## An enemy is set down at a ground point inside the play area (the carried and the swept).
static func _place(sim, e: int, px: float, py: float) -> void:
	var play: Rect2 = sim.map.play
	sim.horde.x[e] = clampf(px, play.position.x + 12.0, play.end.x - 12.0)
	sim.horde.y[e] = clampf(py, play.position.y + 12.0, play.end.y - 12.0)

## Klingenkranz: the ring hits everyone once as it passes.
func _blades(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var seen: Dictionary = f["hit"]
	for e in around(H, f["x"], f["y"], _grown(f, C, f["r"])):
		if not seen.has(H.ids[e]):
			seen[H.ids[e]] = true
			hit(sim, e, f["dmg"], _out(H, f, e))

## Feuerrad: every spoke that sweeps over an enemy hits it, once per spoke distance, also who stands so near that a
## spoke always covers him; who is hit burns.
func _wheel(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var n: int = C["wheel_spokes"]
	var sweep: float = 360.0 / C["wheel_turn"] * U.DT
	var reach: float = f["r"] * minf(1.0, f["age"] / 0.15)
	var gap: float = C["wheel_turn"] / n - U.DT * 0.5
	f["len"] = reach
	if f["age"] > C["wheel_turn"] + 0.05:
		return
	f["rot"] += sweep
	var last: Dictionary = f["last"]
	var fx0: float = f["x"]
	var fy0: float = f["y"]
	for e in around(H, fx0, fy0, reach):
		var dd := maxf(12.0, U.pdist(fx0, fy0, H.x[e], H.y[e]))
		var ea := U.pdir(fx0, fy0, H.x[e], H.y[e])
		var hw := rad_to_deg((C["wheel_w"] + Horde.CONTACT_R) / dd) + sweep * 0.5
		var on := false
		for s in n:
			if absf(U.adiff(ea, f["rot"] - sweep * 0.5 + s * 360.0 / n)) <= hw:
				on = true
				break
		var eid := H.ids[e]
		if not on or (last.has(eid) and absf(sim.time - last[eid]) < gap):
			continue
		last[eid] = sim.time
		if hit(sim, e, f["dmg"] * C["wheel_part"], ea) and H.hp[e] > 0.0:
			burn(H, e, float(U.gm_round(C["wheel_burn_s"] * 60.0)), f["dmg"] * C["wheel_burn_part"])

## Blitzkaefig: the ring runs out from the hero to its distance and sweeps normal enemies along, so nobody stays
## inside; then it stands as a wall for normal enemies: every touch of its band throws them back out, the hit and the
## stun come once per cage_gap. Bosses only take the hit and walk through.
func _cage(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var growing: bool = f["age"] < C["grow"]
	var cr: float = f["cr"] * minf(1.0, f["age"] / C["grow"])
	var sweep: bool = growing or not f["swept"]     # the first standing step sweeps once more, to the full distance
	if not growing:
		f["swept"] = true
	f["rr"] = cr
	if f["age"] >= f["dur"] - 0.1:
		return
	var band: float = C["cage_band"]
	var last: Dictionary = f["last"]
	var fx0: float = f["x"]
	var fy0: float = f["y"]
	for e in around(H, fx0, fy0, cr + band):
		var dd := U.pdist(fx0, fy0, H.x[e], H.y[e])
		var big := boss(H, e)
		if not sweep and dd < cr - band - Horde.CONTACT_R:
			continue
		if sweep and dd < cr and not big:
			var pa: float = U.pdir(fx0, fy0, H.x[e], H.y[e]) if dd > 1.0 else f["aim"]
			_place(sim, e, fx0 + U.ldx(cr, pa), fy0 + U.ldy(cr, pa))
		if not big:
			var ka := U.pdir(fx0, fy0, H.x[e], H.y[e])
			H.knock_vx[e] = U.ldx(C["cage_push"], ka)
			H.knock_vy[e] = U.ldy(C["cage_push"], ka)
		var eid := H.ids[e]
		if last.has(eid) and absf(sim.time - last[eid]) < C["cage_gap"]:
			continue
		last[eid] = sim.time
		var ex := H.x[e]
		var ey := H.y[e]
		if not hit(sim, e, f["dmg"] * C["cage_part"], _out(H, f, e)):
			continue
		sim.emit(tag("ab_zap", {"x": ex, "y": ey, "cx": fx0, "cy": fy0, "r": cr}))
		if H.hp[e] > 0.0 and not big:
			shock(H, e, float(U.gm_round(C["cage_stun"] * 60.0)))
			H.hit_stun[e] = maxf(H.hit_stun[e], C["cage_stun"])

## Karussell: the ring runs out, hits and grabs; the grabbed ride round the hero; then all are hit and thrown.
func _carousel(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var fx0: float = f["x"]
	var fy0: float = f["y"]
	var age: float = f["age"]
	var held: Array = f["held"]
	# the picture: the ring runs out, closes to the ring that carries, bursts outward as it throws
	if f["thrown"]:
		f["rr"] = lerpf(f["cr"], f["r"] * 1.15, clampf((age - C["grow"] - C["car_s"]) / 0.3, 0.0, 1.0))
		f["fade"] = clampf((f["dur"] - age) / 0.3, 0.0, 1.0)
	elif age < C["grow"]:
		f["rr"] = f["r"] * age / C["grow"]
	else:
		f["rr"] = lerpf(f["r"], f["cr"], clampf((age - C["grow"]) / 0.25, 0.0, 1.0))
	f["rot"] = age * C["car_spin"]
	if f["thrown"]:
		return
	if age < C["grow"] + 0.05:
		var seen: Dictionary = f["hit"]
		for e in around(H, fx0, fy0, _grown(f, C, f["r"])):
			var eid := H.ids[e]
			if seen.has(eid):
				continue
			seen[eid] = true
			var a := _out(H, f, e)
			if hit(sim, e, f["dmg"] * C["car_grab"], a) and H.hp[e] > 0.0 and not boss(H, e) and held.size() < int(C["car_cap"]):
				held.append({"e": eid, "a": a, "d": U.pdist(fx0, fy0, H.x[e], H.y[e])})
	var i := held.size() - 1
	while i >= 0:
		var h: Dictionary = held[i]
		var e := alive(H, h["e"])
		if e < 0:
			held.remove_at(i)
			i -= 1
			continue
		h["a"] += C["car_spin"] * U.DT
		h["d"] = lerpf(h["d"], f["cr"], minf(1.0, U.DT * 5.0))
		_place(sim, e, fx0 + U.ldx(h["d"], h["a"]), fy0 + U.ldy(h["d"], h["a"]))
		H.hit_stun[e] = maxf(H.hit_stun[e], 0.12)
		i -= 1
	if age >= C["grow"] + C["car_s"]:
		f["thrown"] = true
		for e in around(H, fx0, fy0, f["r"]):
			hit(sim, e, f["dmg"] * C["car_part"], _out(H, f, e))
		for h in held:
			var e := alive(H, h["e"])
			if e < 0:
				continue
			H.knock_vx[e] = U.ldx(C["car_throw"], h["a"])
			H.knock_vy[e] = U.ldy(C["car_throw"], h["a"])
			H.hit_stun[e] = maxf(H.hit_stun[e], 0.3)
		held.clear()
		sim.emit(tag("ab_nova", {"x": fx0, "y": fy0, "radius": f["r"] * 1.15, "big": false, "hit": 0, "dry": sim.map.is_dry(fx0, fy0), "dur": 0.3}))

## Dreibeben: three bands break one after the other, from the middle outward; an enemy is struck by the band its
## feet stand in (the last band reaches as far as its body), the third lets normal enemies stagger.
func _quake(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var at: Array = C["quake_at"]
	var qr: Array = C["quake_r"]
	var qp: Array = C["quake_part"]
	var fx0: float = f["x"]
	var fy0: float = f["y"]
	while f["stage"] < 3 and f["age"] >= at[f["stage"]]:
		var k: int = f["stage"]
		var r0: float = 0.0 if k == 0 else f["r"] * qr[k - 1]
		var r1: float = f["r"] * qr[k]
		f["stage"] = k + 1
		for e in around(H, fx0, fy0, r1):
			var dd := U.pdist(H.x[e], H.y[e], fx0, fy0)
			if dd < r0 or (k < 2 and dd >= r1):
				continue
			if hit(sim, e, f["dmg"] * qp[k], _out(H, f, e)) and H.hp[e] > 0.0 and k == 2 and not boss(H, e):
				H.hit_stun[e] = maxf(H.hit_stun[e], C["quake_stagger"])
		sim.emit(tag("ab_quake", {"x": fx0, "y": fy0, "r0": r0, "r1": r1, "k": k}))

## Strahlenkranz: the ring marks everyone it passes; then the strikes fall in turn, beginning in the direction of the
## aim, each with a little splash around it.
func _halo(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var marks: Array = f["marks"]
	var fx0: float = f["x"]
	var fy0: float = f["y"]
	if f["age"] < C["grow"] + 0.05:
		var seen: Dictionary = f["hit"]
		for e in around(H, fx0, fy0, _grown(f, C, f["r"])):
			var eid := H.ids[e]
			if seen.has(eid) or marks.size() >= int(C["halo_cap"]):
				continue
			seen[eid] = true
			marks.append({"e": eid, "k": fposmod(_out(H, f, e) - f["aim"] + 720.0, 360.0)})
	else:
		if not f["sorted"]:
			f["sorted"] = true
			marks.sort_custom(func(p, q): return p["k"] < q["k"])
			f["gap"] = minf(C["halo_gap"], C["halo_span"] / maxf(1.0, marks.size()))
			f["dur"] = f["t0"] + marks.size() * f["gap"] + 0.5
		while f["next_i"] < marks.size() and f["age"] >= f["t0"] + f["next_i"] * f["gap"]:
			var m: Dictionary = marks[f["next_i"]]
			f["next_i"] += 1
			var e := alive(H, m["e"])
			if e < 0:
				continue
			var mx := H.x[e]
			var my := H.y[e]
			sim.emit(tag("ab_pillar", {"x": mx, "y": my, "radius": C["halo_r"]}))
			hit(sim, e, f["dmg"] * C["halo_part"], 270.0)
			for o in around(H, mx, my, C["halo_r"]):
				if H.ids[o] != m["e"]:
					hit(sim, o, f["dmg"] * C["halo_splash"], U.pdir(mx, my, H.x[o], H.y[o]))
	# the picture: a small light over everyone marked and not struck yet
	var show: Array = []
	for j in range(f["next_i"], marks.size()):
		var e := alive(H, marks[j]["e"])
		if e >= 0:
			show.append(Vector3(H.x[e], H.y[e], MARK_H))
	f["show"] = show

## Seelensog: the ring takes life; the soul lights fly to the hero and heal her.
func _souls(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var souls: Array = f["souls"]
	if f["age"] < C["grow"] + 0.05:
		var seen: Dictionary = f["hit"]
		for e in around(H, f["x"], f["y"], _grown(f, C, f["r"])):
			var eid := H.ids[e]
			if seen.has(eid):
				continue
			seen[eid] = true
			var ex := H.x[e]
			var ey := H.y[e]
			if hit(sim, e, f["dmg"] * C["soul_part"], _out(H, f, e)) and souls.size() < int(C["soul_cap"]):
				souls.append({"x": ex, "y": ey, "age": 0.0})
	var show: Array = []
	var i := souls.size() - 1
	while i >= 0:
		var o: Dictionary = souls[i]
		o["age"] += U.DT
		var dd := U.pdist(o["x"], o["y"], hero.x, hero.y)
		var stp := minf(dd, (2.0 + o["age"] * 12.0) * U.DT * 60.0)
		var a := U.pdir(o["x"], o["y"], hero.x, hero.y)
		if o["age"] > 0.12:
			o["x"] += U.ldx(stp, a)
			o["y"] += U.ldy(stp, a)
		if dd <= 10.0 or o["age"] > 1.6:
			souls.remove_at(i)
			heal(sim, C["soul_heal"])
		else:
			show.append(Vector3(o["x"], o["y"], 14.0 + sin(minf(1.0, o["age"] / 0.6) * PI) * 12.0))
		i -= 1
	f["show"] = show
	if souls.size() > 0:
		f["dur"] = maxf(f["dur"], f["age"] + 0.2)
