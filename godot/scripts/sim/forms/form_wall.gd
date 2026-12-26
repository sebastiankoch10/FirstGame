class_name FormWall
extends Form
## Form Wall (passive): what answers when an enemy touches or strikes the hero (fm_wall_* of GameMaker, scripts/form_wall
## and abilities_v3). Without an element the Vergeltung (505): every touch loads a blade, the fifth lets them all whirl.
## Fire Stichflamme (740): a jet of fire back through who struck her. Ice Eisigel (741): needles of ice in all directions
## on a touch. Lightning Racheblitz (742): a bolt from the sky on who struck her, however far. Wind Hebewind (743): who
## touches her hangs helpless in the air. Earth Dornenwall (308): thorns strike and push back who touches her. Light
## Suehne (745): who struck her carries a mark; when it dies she gets back the life it took. Darkness Seelenpfand (746):
## a touch leaves a soul with her that catches the next blow. A touch is every moment of contact (touch), a blow is
## absorb with its sender (hitter). Bosses are never lifted, pushed or slowed. Dornenwall has choice ranks of its own
## (spell_event_touch, ab3_pv_step, spell_bullet_intercept): sharper, further, vines, poison, a wave, mirror thorns.

var blades := 0                   # Vergeltung: blades loaded
var whirl := 0.0                  # picture: the blades whirl
var lock := 0.0                   # Stichflamme, Eisigel: not again before
var needles: Array = []           # Eisigel: needles in flight (things)
var lifted: Array = []            # Hebewind: {e (enemy id), t}
var souls := 0                    # Seelenpfand: souls that circle her
var soul_t := 0.0
var flash := 0.0
var heal_sum := 0.0               # Suehne: life that comes back
var marks := {}                   # Suehne: enemy id -> [life it took, second until the mark lasts]
var next_hit := {}                # enemy id -> second before which this enemy does not set it off again
var _pic: Dictionary = {}         # the blades, the souls or the marks
var wave_t := 8.0                 # Dornenwall, Dornenwelle: seconds to the next wave

func _cfg() -> Dictionary:
	return AbilityData.cfg("wall")

func rows(power: float, a: int, b: int) -> Array:
	var C := _cfg()
	var va := values_at(power, a)
	var vb := values_at(power, b)
	var D_a: float = va["damage"]
	var D_b: float = vb["damage"]
	match el:
		0:
			return [["Stichflamme", fmt(maxf(1.0, D_a * C["stich_part"])), fmt(maxf(1.0, D_b * C["stich_part"]))], ["Brand", secs(C["stich_burn_s"]), secs(C["stich_burn_s"])]]
		1:
			return [["Schaden je Nadel", fmt(maxf(1.0, D_a * C["igel_part"])), fmt(maxf(1.0, D_b * C["igel_part"]))], ["Nadeln", str(C["igel_n"]), str(C["igel_n"])]]
		2:
			return [["Blitz", fmt(maxf(1.0, D_a * C["rache_part"])), fmt(maxf(1.0, D_b * C["rache_part"]))], ["Je Gegner hoechstens alle", secs(va["every"]), secs(vb["every"])]]
		3:
			return [["Schaden", fmt(maxf(1.0, D_a * C["hebe_part"])), fmt(maxf(1.0, D_b * C["hebe_part"]))], ["In der Luft", secs(C["hebe_s"]), secs(C["hebe_s"])]]
		4:
			return [["Dornen", fmt(D_a), fmt(D_b)], ["Je Gegner hoechstens alle", secs(va["every"]), secs(vb["every"])]]
		5:
			return [["Schaden", fmt(maxf(1.0, D_a * C["suehne_part"])), fmt(maxf(1.0, D_b * C["suehne_part"]))], ["Mal haelt", secs(C["suehne_s"]), secs(C["suehne_s"])]]
		6:
			return [["Schaden", fmt(maxf(1.0, D_a * C["pfand_part"])), fmt(maxf(1.0, D_b * C["pfand_part"]))], ["Seelen", str(C["pfand_max"]), str(C["pfand_max"])]]
	return [["Klingenwirbel", fmt(maxf(1.0, D_a * C["ven_part"])), fmt(maxf(1.0, D_b * C["ven_part"]))], ["Beruehrungen dafuer", str(C["ven_n"]), str(C["ven_n"])]]

## An enemy touches her (spell_event_touch: every moment of contact).
func touch(sim, i: int) -> void:
	var H: Horde = sim.horde
	if H.hp[i] <= 0.0 or el == 0 or el == 2 or el == 5:      # these answer blows (absorb)
		return
	var hero: Hero = sim.hero
	var C := _cfg()
	var v := values(sim)
	var D: float = v["damage"]
	var now: float = sim.time
	var eid := H.ids[i]
	if el == 4:        # Dornenwall: thorns and a push, each enemy once a second
		if next_hit.get(eid, -1.0) > now:
			return
		next_hit[eid] = now + v["every"]
		mend(sim, counts(H, i), Vector2(H.x[i], H.y[i]))          # every thorn that strikes heals her
		if boss(H, i):        # the thorns do not hurt a boss
			return
		var a := U.pdir(hero.x, hero.y, H.x[i], H.y[i])
		dmg(sim, i, D, a)
		H.knock_vx[i] = U.ldx(v["push"], a)
		H.knock_vy[i] = U.ldy(v["push"], a)
		casts += 1
		sim.emit(tag("ab_pierce", {"x": H.x[i], "y": H.y[i]}))
		return
	if el == 1:        # Eisigel: needles of ice in all directions, whoever touched
		if now < lock:
			return
		lock = now + C["igel_every"]
		casts += 1
		_needles(hero, D, C)
		sim.emit(tag("ab_cast", {"x": hero.x, "y": hero.y}))
		return
	if next_hit.get(eid, -1.0) > now:
		return
	next_hit[eid] = now + v["every"]
	match el:
		3:     # Hebewind: lifted and hanging helpless in the air
			next_hit[eid] = now + C["hebe_lock"]
			casts += 1
			sim.emit(tag("ab_cast", {"x": H.x[i], "y": H.y[i]}))
			if boss(H, i):         # it does not hang: its touch heals her
				mend(sim, BOSS_COUNTS, Vector2(H.x[i], H.y[i]))
			if hit(sim, i, D * C["hebe_part"], U.pdir(hero.x, hero.y, H.x[i], H.y[i])) and H.hp[i] > 0.0 and not boss(H, i):
				H.hit_stun[i] = maxf(H.hit_stun[i], C["hebe_s"])
				lifted.append({"e": eid, "t": 0.0, "hp": H.hp[i], "at": Vector2(H.x[i], H.y[i])})
		6:     # Seelenpfand: a piece of its soul stays with her
			casts += 1
			if hit(sim, i, D * C["pfand_part"], U.pdir(hero.x, hero.y, H.x[i], H.y[i])) and souls < int(C["pfand_max"]) and now >= soul_t:
				souls += 1
				soul_t = now + C["pfand_every"]
				flash = 0.3
		_:     # Vergeltung: every touch loads a blade; the fifth lets them all whirl once
			blades += 1
			if blades >= int(C["ven_n"]):
				_blades_out(sim, D, C)

func _needles(hero: Hero, D: float, C: Dictionary) -> void:
	var cnt: int = C["igel_n"]
	for k in cnt:
		needles.append(add_picture({"look": "shot", "x": hero.x, "y": hero.y, "h": 12.0, "s": 0.35, "lit": 0.4, "dir": k * 360.0 / cnt,
			"way": 0.0, "dmg": D * C["igel_part"], "dur": 1.0e9}))

func _blades_out(sim, D: float, C: Dictionary) -> void:
	var hero: Hero = sim.hero
	var r: float = C["ven_r"] * size()
	blades = 0
	whirl = C["ven_s"]
	area(sim, hero.x, hero.y, r, maxf(1.0, D * C["ven_part"]))
	casts += 1
	sim.emit(tag("ab_burst", {"x": hero.x, "y": hero.y, "radius": r, "big": false, "dry": sim.map.is_dry(hero.x, hero.y)}))

## Once more right now (Ausweichen, Vergeltung): the blades whirl, the needles fly, the others strike round her.
func act(sim) -> void:
	var hero: Hero = sim.hero
	var D: float = values(sim)["damage"]
	if el == 1:
		_needles(hero, D, _cfg())
		casts += 1
		return
	if el == -1:
		_blades_out(sim, D, _cfg())
		return
	var r := 84.0 * size()
	area(sim, hero.x, hero.y, r, maxf(1.0, D))
	casts += 1
	sim.emit(tag("ab_burst", {"x": hero.x, "y": hero.y, "radius": r, "big": false, "dry": sim.map.is_dry(hero.x, hero.y)}))

## She is struck (after the shell): `left` is what the blow still takes. Returns what is left of it.
func absorb(sim, left: float) -> float:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var C := _cfg()
	var v := values(sim)
	var D: float = v["damage"]
	var now: float = sim.time
	var by := striker(sim)
	if by >= 0 and boss(H, by):
		_boss_blow(sim, by, D, C)
	match el:
		0:     # Stichflamme: a jet of fire back at who struck; it goes through him and strikes all behind him
			if by < 0 or now < lock or gap(sim, by) > C["stich_reach"]:
				return left
			lock = now + C["stich_every"]
			var d := U.pdir(hero.x, hero.y, H.x[by], H.y[by])
			var length := maxf(C["stich_len"], U.pdist(hero.x, hero.y, H.x[by], H.y[by]) + 40.0)
			var bx := hero.x + U.ldx(length, d)
			var by2 := hero.y + U.ldy(length, d)
			var steps_b := frames(C["stich_burn_s"])
			for e in seg(H, hero.x, hero.y, bx, by2, C["stich_w"]):
				mend(sim, counts(H, e), Vector2(H.x[e], H.y[e]))          # everyone in the flame gives her life
				if not spared(sim, e) and hit(sim, e, D * C["stich_part"], d) and H.hp[e] > 0.0:
					burn(H, e, steps_b, D * C["stich_burn_part"])
			casts += 1
			sim.emit(tag("ab_line", {"x": hero.x, "y": hero.y, "bx": bx, "by": by2, "w": C["stich_w"], "style": "lash", "sweep": 0.12}))
		2:     # Racheblitz: a bolt from the sky on who struck, however far away
			if by < 0 or next_hit.get(H.ids[by], -1.0) > now:
				return left
			next_hit[H.ids[by]] = now + v["every"]
			casts += 1
			sim.emit(tag("ab_strike", {"x": H.x[by], "y": H.y[by], "radius": 30.0, "big": false}))
			mend(sim, lerpf(1.0, C["rache_far"], clampf(gap(sim, by) / float(C["rache_dist"]), 0.0, 1.0)),
				Vector2(H.x[by], H.y[by]))                                # the further away who struck her, the more
			if not spared(sim, by) and hit(sim, by, D * C["rache_part"], 90.0) and H.hp[by] > 0.0:
				shock(H, by, frames(C["rache_shock"]))
				if not boss(H, by):
					H.hit_stun[by] = maxf(H.hit_stun[by], C["rache_stun"])
		5:     # Suehne: who struck carries a mark that remembers the life he took
			if by < 0 or spared(sim, by):
				return left
			var eid := H.ids[by]
			var m: Array = marks.get(eid, [0.0, 0.0])
			if m[1] < now:
				m[0] = 0.0
			m[0] += maxf(0.0, left)
			m[1] = now + C["suehne_s"]
			marks[eid] = m
			if next_hit.get(eid, -1.0) <= now:
				next_hit[eid] = now + v["every"]
				hit(sim, by, D * C["suehne_part"], U.pdir(hero.x, hero.y, H.x[by], H.y[by]))
				casts += 1
				sim.emit(tag("ab_pierce", {"x": H.x[by], "y": H.y[by]}))
		6:     # Seelenpfand: a soul catches the blow
			if left <= 0.0 or souls <= 0:
				return left
			souls -= 1
			flash = 0.3
			mend(sim, 1.0)                                           # it heals her too
			sim.emit(tag("ab_shield_hit", {"x": hero.x, "y": hero.y, "amount": left, "left": souls}))
			return 0.0
	return left

## A boss never touches her, its blow is its touch: the thorns, the needles, the wind and the pledge answer it with life
## for her; no soul stays and nothing hangs. Suehne stays as it was: only who dies gives back what he took.
func _boss_blow(sim, by: int, D: float, C: Dictionary) -> void:
	var H: Horde = sim.horde
	var now: float = sim.time
	var eid := H.ids[by]
	if not el in [1, 3, 4, 6] or next_hit.get(eid, -1.0) > now:
		return
	next_hit[eid] = now + 1.0
	casts += 1
	mend(sim, 1.0 if el == 6 else BOSS_COUNTS, Vector2(H.x[by], H.y[by]))
	if el == 1:
		_needles(sim.hero, 0.0, C)

## Every step: needles fly, the lifted hang, the marked who died give life back, the pictures follow her.
func step(sim) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var C := _cfg()
	var now: float = sim.time
	whirl = maxf(0.0, whirl - U.DT)
	flash = maxf(0.0, flash - U.DT)
	if el == 5:        # Suehne: the life of a dead marked enemy (fm_wall_death)
		for eid in H.died_ids:
			if marks.has(eid):
				var m: Array = marks[eid]
				if m[1] >= now and m[0] > 0.0:
					heal_sum += m[0]
				marks.erase(eid)
		if heal_sum > 0.0:
			if hero.hp > 0.0:
				heal(sim, heal_sum)
			heal_sum = 0.0
		if marks.size() > 200:
			for k in marks.keys():
				if marks[k][1] < now:
					marks.erase(k)
	var i := needles.size() - 1
	while i >= 0:
		var n: Dictionary = needles[i]
		var stp := minf(C["igel_speed"] * U.DT, C["igel_range"] - n["way"])
		var nx: float = n["x"] + U.ldx(stp, n["dir"])
		var ny: float = n["y"] + U.ldy(stp, n["dir"])
		var T := seg(H, n["x"], n["y"], nx, ny, C["igel_w"])
		n["x"] = nx
		n["y"] = ny
		n["way"] += stp
		if T.size() > 0:       # a needle stops in the first enemy it meets
			var e := T[0]
			things.erase(n)
			needles.remove_at(i)
			mend(sim, 1.0, Vector2(n["x"], n["y"]))                   # every needle that strikes
			if n["dmg"] > 0.0 and hit(sim, e, n["dmg"], n["dir"]) and H.hp[e] > 0.0 and not boss(H, e):
				slow(H, e, frames(C["igel_slow_s"]), C["igel_slow"])
		elif n["way"] >= C["igel_range"] - 0.01:
			things.erase(n)
			needles.remove_at(i)
		i -= 1
	i = lifted.size() - 1
	while i >= 0:
		var L: Dictionary = lifted[i]
		var e := alive(H, L["e"])
		L["t"] += U.DT
		var hs: float = C["hebe_s"]
		if e < 0 or H.hp[e] < float(L["hp"]) - 0.01:       # struck while it hangs, or dead: life for her
			mend(sim, 1.0, L["at"])
			if e >= 0:
				L["hp"] = H.hp[e]
				L["at"] = Vector2(H.x[e], H.y[e])
		if e < 0 or L["t"] >= hs:
			if e >= 0:
				H.lift[e] = 0.0
			lifted.remove_at(i)
		else:
			var u: float = L["t"] / hs
			H.lift[e] = C["hebe_h"] * minf(1.0, L["t"] / 0.25) * ((1.0 - u) / 0.15 if u > 0.85 else 1.0)
			H.hit_stun[e] = maxf(H.hit_stun[e], 0.15)
		i -= 1
	_pictures(sim)
	if next_hit.size() > 400:
		for k in next_hit.keys():
			if next_hit[k] < now:
				next_hit.erase(k)

## Vergeltung: the loaded blades circle her feet and whirl out; Seelenpfand: the souls circle her; Suehne: the marks
## stand over the marked enemies.
func _pictures(sim) -> void:
	var hero: Hero = sim.hero
	var H: Horde = sim.horde
	if el != -1 and el != 5 and el != 6:
		return
	if _pic.is_empty():
		_pic = add_picture({"look": "dots", "x": hero.x, "y": hero.y, "show": [], "ds": 0.12, "dur": 1.0e9})
	var C := _cfg()
	var k: float = AbilityData.rule("hero_scale")
	var show: Array = []
	match el:
		5:
			for eid in marks:
				var e := alive(H, eid)
				if e >= 0 and marks[eid][1] >= sim.time and show.size() < 12:
					show.append(Vector3(H.x[e], H.y[e], 40.0))
		6:
			for j in souls:
				var a: float = sim.time * 120.0 + j * 180.0
				show.append(Vector3(hero.x + U.ldx(22.0 * k, a), hero.y + U.ldy(8.0 * k, a), 24.0 * k))
		_:
			var cnt := blades if whirl <= 0.0 else int(C["ven_n"])
			var rr: float = C["ring"] * 0.5 if whirl <= 0.0 else C["ven_r"] * (1.0 - whirl / C["ven_s"])
			for j in cnt:
				var a2: float = sim.time * (90.0 if whirl <= 0.0 else 720.0) + j * 360.0 / maxi(1, cnt)
				show.append(Vector3(hero.x + U.ldx(rr, a2), hero.y + U.ldy(rr * 0.6, a2), 8.0))
	_pic["x"] = hero.x
	_pic["y"] = hero.y
	_pic["show"] = show
