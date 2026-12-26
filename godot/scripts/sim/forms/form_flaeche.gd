class_name FormFlaeche
extends Form
## Form Flaeche: a piece of ground becomes the weapon (scripts/form_flaeche of GameMaker). Seven abilities share the
## budget of the form (damage D every half second for the duration, the radius, area larger from rank 6) and spend it
## differently; every number not typed here comes from the table "flaeche" of the data:
##   Dornenfeld (407, steel)       spikes thrust every half second: D to all inside
##   Flaechenbrand (660, fire)     D every half second and a burn; who dies in the fire leaves a new, smaller fire
##   Winterkreis (661, ice)        frost walks from the rim inward, harms and slows; at the end a heavy hit, normal
##                                 enemies freeze
##   Spannungsfeld (662, bolt)     sparks between all enemies inside: the more stand in it, the more damage for each
##   Windkaefig (663, wind)        a wall of circling wind: normal enemies cannot cross it, who touches it is hit
##   Treibsand (664, earth)        normal enemies sink and hardly move; at the end the sand closes with a heavy blow
##   Sonnenurteil (118, light)     a column of light falls on the target and strikes everyone in its wide circle
##                                 (spell_v2_cast "verdict")
##   Abgrund (666, dark)           a pit harms all inside and swallows weak normal enemies; each one makes it larger
## Bosses are never held, frozen, swallowed or staggered.

const VERDICT_AT := 0.72          # the column of the Sonnenurteil reaches the ground (spell_v2_step "verdict")
var _fire_t := {}                 # enemy id -> when a fire of the Flaechenbrand last struck it (fm_fire_t)
var _fire_d := {}                 # and with how much
var _sand := {}                   # enemy id -> [step, x, y] where the Treibsand held it last (fm_sand_n, fm_sand_x/y)
var _pit_until := {}              # enemy id -> until when it slides into a pit (fm_pit_until)

func rows(power: float, a: int, b: int) -> Array:
	var va := values_at(power, a)
	var vb := values_at(power, b)
	var C := AbilityData.cfg("flaeche")
	var Da: float = va["damage"]
	var Db: float = vb["damage"]
	var out: Array = []
	match el:
		0:
			out.append(["Treffer", fmt(Da), fmt(Db)])
			out.append(["Brand je Sekunde", fmt(Da * C["fire_burn_part"]), fmt(Db * C["fire_burn_part"])])
		1:
			out.append(["Frost", fmt(Da * C["ice_part"]), fmt(Db * C["ice_part"])])
			out.append(["Am Ende", fmt(Da * C["ice_final"]), fmt(Db * C["ice_final"])])
		2:
			out.append(["Je Gegner im Feld", fmt(Da * C["bolt_part"]), fmt(Db * C["bolt_part"])])
			out.append(["Hoechstens", fmt(Da * C["bolt_part"] * C["bolt_cap"]), fmt(Db * C["bolt_part"] * C["bolt_cap"])])
		3:
			out.append(["Mauer", fmt(Da * C["wind_part"]), fmt(Db * C["wind_part"])])
		4:
			out.append(["Am Ende", fmt(Da * C["sand_final"]), fmt(Db * C["sand_final"])])
		5:
			out.append(["Schaden", fmt(Da), fmt(Db)])
		6:
			out.append(["Schaden", fmt(Da * C["pit_part"]), fmt(Db * C["pit_part"])])
			out.append(["Verschlingt unter", fmt(Da * C["pit_weak"]), fmt(Db * C["pit_weak"])])
		_:
			out.append(["Schaden", fmt(Da), fmt(Db)])
	if el != 5:
		out.append(["Wirkdauer", secs(va["duration"]), secs(vb["duration"])])
	out.append(["Radius", fmt(va["radius"]), fmt(vb["radius"])])
	out.append(time_row(va, vb))
	return out

func cast(sim, v: Dictionary) -> bool:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var target := H.nearest(hero.x, hero.y, v["range"])
	if target < 0:
		return false
	var C := AbilityData.cfg("flaeche")
	var tx := H.x[target]
	var ty := H.y[target]
	var rad: float = v["radius"]
	var f := {"x": tx, "y": ty, "r": rad, "r0": rad, "dr": rad, "dmg": v["damage"], "next": 0.1, "hold": v["duration"], "dur": v["duration"],
		"ticks": 0, "done": false, "look": "field", "k": 0.0, "core": false}
	match el:
		0:
			f["gen"] = 0
			f["kids"] = 0
		1:
			f["dur"] = f["hold"] + C["ice_linger"]
			f["front"] = rad
		3:
			f["side"] = {}
			f["look"] = "ring"
			f["arcs"] = 5
			f["rr"] = rad
		4:
			f["dur"] = f["hold"] + C["sand_linger"]
			f["feet"] = add_picture({"look": "dots", "show": [], "dur": f["dur"]})
		5:
			f["dur"] = 1.5
			# choice ranks (spell_variant_cast): the echo strikes again 1 s later, the wandering column cuts a line
			if chose("echo"):
				f["dur"] = 2.6
			if chose("wander"):
				f["wander"] = U.pdir(hero.x, hero.y, f["x"], f["y"])
				f["dur"] = 3.4
				f["wnext"] = 0.0
		6:
			f["r"] = rad * C["pit_r0"]
			f["dr"] = f["r"]
			f["eaten"] = 0
			f["pull_t"] = 0.0
			f["slide"] = {}
	if el == 0:
		f["root"] = f
	add_thing(f)
	sim.emit(tag("ab_cast", {"x": hero.x, "y": hero.y - 10.0, "dir": U.pdir(hero.x, hero.y, tx, ty)}))
	return true

func step(sim) -> void:
	if el == 0:
		_spread(sim)
	run_things(sim, _move)

func _move(sim, f: Dictionary) -> void:
	if f.has("pic"):
		return
	var C := AbilityData.cfg("flaeche")
	f["next"] -= U.DT
	# the ground lights up and goes out with the field
	f["k"] = minf(1.0, f["age"] / 0.25) * clampf((f["dur"] - f["age"]) / 0.35, 0.0, 1.0)
	match el:
		0:
			_fire(sim, f, C)
		1:
			_winter(sim, f, C)
		2:
			_tension(sim, f, C)
		3:
			_cage(sim, f, C)
		4:
			_sand_step(sim, f, C)
		5:
			_verdict(sim, f)
		6:
			_pit(sim, f, C)
		_:
			_thorns(sim, f)

## Whether the field still strikes (it goes out a moment before its end).
static func _on(f: Dictionary) -> bool:
	return f["age"] < f["dur"] - 0.1

## Dornenfeld: spikes thrust every half second: D to all inside.
func _thorns(sim, f: Dictionary) -> void:
	if f["next"] > 0.0 or not _on(f):
		return
	f["next"] += AbilityData.cfg("flaeche")["tick"]
	f["ticks"] += 1
	sim.emit(tag("ab_pulse", {"x": f["x"], "y": f["y"], "r": f["r"], "kind": "spikes"}))
	for e in around(sim.horde, f["x"], f["y"], f["r"]):
		hit(sim, e, f["dmg"], 90.0)

## Flaechenbrand: overlapping fires of one spreading blaze burn as one (an enemy takes one hit per fire_gap).
func _fire(sim, f: Dictionary, C: Dictionary) -> void:
	if f["next"] > 0.0 or not _on(f):
		return
	var H: Horde = sim.horde
	f["next"] += C["tick"]
	f["ticks"] += 1
	sim.emit(tag("ab_pulse", {"x": f["x"], "y": f["y"], "r": f["r"], "kind": "flames"}))
	for e in around(H, f["x"], f["y"], f["r"]):
		var eid := H.ids[e]
		var was := 0.0
		if _fire_t.has(eid) and absf(sim.time - _fire_t[eid]) < C["fire_gap"]:
			if runes.is_empty() or _fire_d.get(eid, 0.0) >= f["dmg"]:
				continue
			was = _fire_d.get(eid, 0.0)      # with runes (Runes) fires differ: the strongest counts
		_fire_t[eid] = sim.time
		_fire_d[eid] = f["dmg"]
		if hit(sim, e, f["dmg"] - was, 90.0) and H.hp[e] > 0.0:
			burn(H, e, float(U.gm_round(C["fire_burn_s"] * 60.0)), f["dmg"] * C["fire_burn_part"])

## An enemy died in a fire of the Flaechenbrand: it leaves a new, smaller fire. A blaze has at most fire_gens
## generations and fire_children new fires per cast; no new fire where a young one of it burns already
## (fm_flaeche_death).
func _spread(sim) -> void:
	var H: Horde = sim.horde
	if H.died.is_empty():
		return
	var C := AbilityData.cfg("flaeche")
	for p in H.died:
		var best = null
		for f in things:
			if f.has("pic") or f["gen"] >= int(C["fire_gens"]) or f["age"] >= f["dur"] - 0.1:
				continue
			if U.pdist(p.x, p.y, f["x"], f["y"]) > f["r"] + Horde.CONTACT_R:
				continue
			if best == null or f["gen"] < best["gen"]:
				best = f
		if best == null:
			continue
		var root: Dictionary = best["root"]
		var r: float = best["r"] * C["fire_child_r"]
		if root["kids"] >= int(C["fire_children"]):
			continue
		var near := false
		for f in things:
			if not f.has("pic") and f["gen"] > 0 and f["root"] == root and U.pdist(p.x, p.y, f["x"], f["y"]) < r * 0.6:
				near = true
				break
		if near:
			continue
		root["kids"] += 1
		add_thing({"x": p.x, "y": p.y, "r": r, "r0": r, "dr": r, "dmg": best["dmg"], "next": 0.25, "hold": best["hold"], "dur": best["hold"],
			"ticks": 0, "done": false, "look": "field", "k": 0.0, "core": false, "gen": best["gen"] + 1, "root": root, "kids": 0})
		sim.emit(tag("ab_pulse", {"x": p.x, "y": p.y, "r": r, "kind": "flames"}))

## Ice slows: the stronger of two slows stays.
func _chill(H: Horde, e: int, C: Dictionary) -> void:
	slow(H, e, float(U.gm_round(C["ice_chill_s"] * 60.0)), C["ice_chill_boss"] if boss(H, e) else C["ice_chill"])

## Winterkreis: the frost has reached radius `front`; the band outside it harms and slows. When the circle is closed:
## a heavy hit, normal enemies freeze.
func _winter(sim, f: Dictionary, C: Dictionary) -> void:
	if f["done"]:
		return
	var H: Horde = sim.horde
	var rr: float = f["r"]
	var fr: float = rr * clampf(1.0 - f["age"] / f["hold"], 0.0, 1.0)
	f["front"] = fr
	if f["next"] <= 0.0 and f["age"] < f["hold"] - 0.1:
		f["next"] += C["tick"]
		f["ticks"] += 1
		for e in around(H, f["x"], f["y"], rr):
			if U.pdist(H.x[e], H.y[e], f["x"], f["y"]) < fr - H.body_r[e]:
				continue
			if hit(sim, e, f["dmg"] * C["ice_part"], 90.0) and H.hp[e] > 0.0:
				_chill(H, e, C)
	if f["age"] >= f["hold"]:
		f["done"] = true
		sim.emit(tag("ab_nova", {"x": f["x"], "y": f["y"], "radius": rr, "big": false, "hit": 0, "dry": sim.map.is_dry(f["x"], f["y"]), "dur": 0.16}))
		for e in around(H, f["x"], f["y"], rr):
			if not hit(sim, e, f["dmg"] * C["ice_final"], U.pdir(f["x"], f["y"], H.x[e], H.y[e])) or H.hp[e] <= 0.0:
				continue
			_chill(H, e, C)
			if boss(H, e) or H.freeze_lock[e] > sim.time:
				continue
			freeze(H, e, C["ice_freeze_s"])
			H.freeze_lock[e] = sim.time + C["ice_lock"]

## Spannungsfeld: one hit for each, as strong as the number of enemies in the field; every enemy sparks to another
## one (a lone one to the ground).
func _tension(sim, f: Dictionary, C: Dictionary) -> void:
	if f["next"] > 0.0 or not _on(f):
		return
	var H: Horde = sim.horde
	f["next"] += C["tick"]
	var T := around(H, f["x"], f["y"], f["r"])
	var n := T.size()
	var amount: float = f["dmg"] * C["bolt_part"] * mini(n, int(C["bolt_cap"]))
	var arcs: Array = []
	for i in mini(n, 12):
		var e := T[i]
		if n > 1:
			var o := T[(i + 1 + ((f["ticks"] * 3 + i * 2) % (n - 1))) % n]
			arcs.append([H.x[e], H.y[e], H.x[o], H.y[o]])
		else:
			arcs.append([f["x"] + U.ldx(f["r"] * 0.5, f["ticks"] * 97.0), f["y"] + U.ldy(f["r"] * 0.5, f["ticks"] * 97.0) + 12.0, H.x[e], H.y[e]])
	if n > 0:
		sim.emit(tag("ab_arcs", {"x": f["x"], "y": f["y"], "arcs": arcs}))
	for e in T:
		if hit(sim, e, amount, 90.0) and H.hp[e] > 0.0:
			shock(H, e, float(U.gm_round(C["bolt_shock_s"] * 60.0)))
	f["ticks"] += 1

## Windkaefig: who is inside stays inside, who is outside stays outside (the side an enemy has when the cage first
## meets it); who touches the wall is hit every half second. A boss walks through and is hit.
func _cage(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var rr: float = f["r"]
	var tick: bool = f["next"] <= 0.0 and _on(f)
	if tick:
		f["next"] += C["tick"]
		f["ticks"] += 1
	f["rot"] = f["age"] * 140.0
	f["fade"] = f["k"]
	var side: Dictionary = f["side"]
	var gap: float = C["wind_gap"]
	var band: float = C["wind_band"]
	var struck: Array = []
	for e in around(H, f["x"], f["y"], rr + 70.0):
		var dd := U.pdist(H.x[e], H.y[e], f["x"], f["y"])
		if dd > rr + 70.0:
			continue
		if not boss(H, e):
			var eid := H.ids[e]
			if not side.has(eid):
				side[eid] = dd < rr
			var inside: bool = side[eid]
			var lim := rr - gap if inside else rr + gap
			if _on(f) and (dd > lim if inside else dd < lim):
				var ca := U.pdir(f["x"], f["y"], H.x[e], H.y[e]) if dd > 0.01 else 0.0
				var nx: float = f["x"] + U.ldx(lim, ca)
				var ny: float = f["y"] + U.ldy(lim, ca)
				if not sim.map.blocked(nx, ny, Horde.CONTACT_R):
					H.x[e] = nx
					H.y[e] = ny
				dd = lim
		if tick and absf(dd - rr) <= band + H.body_r[e]:
			struck.append(e)
	for e in struck:
		hit(sim, e, f["dmg"] * C["wind_part"], U.pdir(f["x"], f["y"], H.x[e], H.y[e]))

## Treibsand: who stands in it keeps only a part of every step; at the end the sand closes with a heavy blow.
func _sand_step(sim, f: Dictionary, C: Dictionary) -> void:
	var feet: Dictionary = f["feet"]
	if f["done"]:
		feet["show"] = []
		return
	var H: Horde = sim.horde
	var rr: float = f["r"]
	var k1: float = C["sand_slow"]
	var show: Array = []
	for e in around(H, f["x"], f["y"], rr):
		if boss(H, e) or U.pdist(H.x[e], H.y[e], f["x"], f["y"]) > rr:
			continue
		if show.size() < 40:
			show.append(Vector3(H.x[e], H.y[e], 2.0))
		var eid := H.ids[e]
		if _sand.has(eid):
			var last: Array = _sand[eid]
			if last[0] == sim.tick:
				continue        # another Treibsand holds it in this step already
			if last[0] == sim.tick - 1:
				H.x[e] = last[1] + (H.x[e] - last[1]) * k1
				H.y[e] = last[2] + (H.y[e] - last[2]) * k1
		_sand[eid] = [sim.tick, H.x[e], H.y[e]]
	feet["show"] = show
	if f["age"] >= f["hold"]:
		f["done"] = true
		feet["show"] = []
		sim.emit(tag("ab_quake", {"x": f["x"], "y": f["y"], "r0": 0.0, "r1": rr, "k": 2}))
		for e in around(H, f["x"], f["y"], rr):
			if hit(sim, e, f["dmg"] * C["sand_final"], 90.0) and H.hp[e] > 0.0 and not boss(H, e):
				H.hit_stun[e] = maxf(H.hit_stun[e], C["sand_stagger"])

## Sonnenurteil: the column of light reaches the ground and strikes everyone in its wide circle.
func _verdict(sim, f: Dictionary) -> void:
	f["k"] = minf(1.0, f["age"] / VERDICT_AT) * 0.7 if f["ticks"] == 0 else clampf(1.0 - (f["age"] - VERDICT_AT) / 0.6, 0.0, 1.0)
	var H: Horde = sim.horde
	if f["ticks"] > 0:
		_verdict_after(sim, f)
	if f["ticks"] > 0 or f["age"] < VERDICT_AT:
		return
	f["ticks"] = 1
	sim.emit(tag("ab_pillar", {"x": f["x"], "y": f["y"], "radius": f["r"], "big": not f.get("child", false)}))
	for e in around(H, f["x"], f["y"], f["r"]):
		hit(sim, e, f["dmg"], U.pdir(f["x"], f["y"], H.x[e], H.y[e]))
	_verdict_variants(sim, f)

## Sonnenurteil, after the strike of its column: marks, little columns on the five strongest, holy ground
## (spell_verdict_variants).
func _verdict_variants(sim, f: Dictionary) -> void:
	var H: Horde = sim.horde
	if chose("mark"):
		for e in around(H, f["x"], f["y"], f["r"]):
			H.mark_until[e] = sim.time + 4.0
	if f.get("child", false):
		return
	if chose("doom"):
		var vr := U.view_rect(sim.hero.x, sim.hero.y, 24.0)
		var L: Array = []
		for i in H.count:
			if H.hp[i] > 0.0 and vr.has_point(Vector2(H.x[i], H.y[i])):
				L.append([H.max_hp[i], i])
		L.sort_custom(func(a, b): return a[0] > b[0] if a[0] != b[0] else a[1] < b[1])
		for k in mini(5, L.size()):
			var e: int = L[k][1]
			add_thing({"x": H.x[e], "y": H.y[e], "dmg": maxf(1.0, float(U.gm_round(f["dmg"] * 0.6))), "r": f["r"] * 0.5, "dur": 1.5, "ticks": 0,
				"next": 0.1, "child": true, "look": "field", "k": 0.0, "core": true})
	if chose("holy"):
		Fields.add(self, "holy", f["x"], f["y"], 90.0, 0.0, 4.0)

## After the strike: the echo strikes once more at 1.72 s, the wandering column moves on and strikes as it goes.
func _verdict_after(sim, f: Dictionary) -> void:
	var H: Horde = sim.horde
	if f["ticks"] == 1 and not f.get("child", false) and chose("echo") and f["age"] >= 1.72:
		f["ticks"] = 2
		sim.emit(tag("ab_pillar", {"x": f["x"], "y": f["y"], "radius": f["r"], "big": true}))
		for e in around(H, f["x"], f["y"], f["r"]):
			hit(sim, e, f["dmg"], U.pdir(f["x"], f["y"], H.x[e], H.y[e]))
	if f.has("wander"):
		f["x"] += U.ldx(120.0 * U.DT, f["wander"])
		f["y"] += U.ldy(120.0 * U.DT, f["wander"])
		f["k"] = 0.7
		if f["age"] >= f["wnext"]:
			f["wnext"] = f["age"] + 0.3
			for e in around(H, f["x"], f["y"], f["r"] * 0.7):
				hit(sim, e, maxf(1.0, float(U.gm_round(f["dmg"] * 0.4))), U.pdir(f["x"], f["y"], H.x[e], H.y[e]))
			sim.emit(tag("ab_pillar", {"x": f["x"], "y": f["y"], "radius": f["r"] * 0.7, "big": false}))

## Abgrund: harms all inside every half second; weak normal enemies inside lose their footing, slide to the middle and
## are gone, and every one swallowed makes the pit larger.
func _pit(sim, f: Dictionary, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var rr: float = f["r"]
	f["dr"] += (f["r"] - f["dr"]) * minf(1.0, U.DT * 9.0)
	if f["next"] <= 0.0 and _on(f):
		f["next"] += C["tick"]
		f["ticks"] += 1
		for e in around(H, f["x"], f["y"], rr):
			hit(sim, e, f["dmg"] * C["pit_part"], 90.0)
	var weak: float = f["dmg"] * C["pit_weak"]
	var pull: float = C["pit_pull"]
	var slide: Dictionary = f["slide"]
	f["pull_t"] -= U.DT
	if f["pull_t"] <= 0.0 and f["age"] < f["dur"] - pull - 0.15:
		f["pull_t"] = 0.12
		for e in around(H, f["x"], f["y"], rr):
			var eid := H.ids[e]
			if H.hp[e] <= 0.0 or H.hp[e] > weak or U.pdist(H.x[e], H.y[e], f["x"], f["y"]) > rr or boss(H, e) or H.is_elite(e):
				continue
			if _pit_until.has(eid) and sim.time < _pit_until[eid]:
				continue
			slide[eid] = 0.0
			_pit_until[eid] = sim.time + pull + 0.3
	var gone: Array = []
	for eid in slide.keys():
		var e := alive(H, eid)
		if e < 0:
			slide.erase(eid)
			continue
		slide[eid] += U.DT
		H.hit_stun[e] = maxf(H.hit_stun[e], 0.1)
		var dd := U.pdist(H.x[e], H.y[e], f["x"], f["y"])
		var stp := minf(dd, f["r0"] / pull * U.DT)
		if dd > 0.01:
			var pa := U.pdir(H.x[e], H.y[e], f["x"], f["y"])
			H.x[e] += U.ldx(stp, pa)
			H.y[e] += U.ldy(stp, pa)
		if dd <= 6.0 or slide[eid] >= pull + 0.1:
			gone.append(eid)
	for eid in gone:
		slide.erase(eid)
		var e := alive(H, eid)
		if e < 0:
			continue
		dmg(sim, e, H.hp[e] * 4.0 + 1.0, 270.0)
		if H.hp[e] <= 0.0:
			H.flags[e] |= Horde.F_EATEN
			f["eaten"] += 1
			f["r"] = minf(f["r0"] * C["pit_r1"], f["r"] + C["pit_grow"])
			sim.emit(tag("ab_pierce", {"x": f["x"], "y": f["y"], "dir": 270.0}))
