class_name FormBegleiter
extends Form
## Form Begleiter (passive): a creature at the hero's side that acts on its own (fm_begleiter_step of GameMaker,
## scripts/form_begleiter, spell_variants and abilities_v3). Without an element the Eisenhund (503): it runs at the
## enemy nearest to her, bites and holds it. Fire Glutmotte (720): sits on an enemy and makes it a torch. Ice
## Schneehermelin (721): bites and slows; the third bite freezes. Lightning Blitzwiesel (722): unseen until she is
## struck, then at the attacker at once. Wind Hirschgeist (305): roams on its own and charges through the enemies.
## Earth Moosgolem (311): a golem that draws the normal enemies, slams and stands up again. Light Lichtfee (306):
## heals her, at full life it shoots. Darkness Schattenkatze (726): leaps at an enemy, hexes it and gives her life.
## Bosses are never held, slowed, frozen or hexed.

const HOME := 0
const FLYING := 1                 # on its way to the enemy (run, leap, charge)
const SITTING := 2                # on the enemy (the moth sits, the dog holds)

var x := 0.0
var y := 0.0
var st := HOME
var cd := 0.4                     # seconds until it looks for an enemy
var target := 0                   # id of its enemy
var hold := 0.0
var tick := 0.0
var hz := 0.0                     # height over the ground (art pixels)
var face := 1
var placed := false
var moving := false               # picture: it walks
var show := 0.0                   # Blitzwiesel and Schattenkatze: seconds it shows after a deed
var ang := 0.0
var sx := 0.0                     # where a leap began
var sy := 0.0
var zx := 0.0                     # Blitzwiesel: where it appears
var zy := 0.0
var bites := {}                   # Schneehermelin: enemy id -> [bites, second until they are forgotten]
var left := 0.0                   # Hirschgeist: way left of its run
var dir := 0.0
var struck := {}
var t := 0.0                      # Hirschgeist, Lichtfee: seconds to the next deed
var age := 0.0
var golem_hp := 0.0               # Moosgolem
var down := 0.0
var slam := 2.0
var spot_t := 0.0                 # a spot of its own beside her (companion_spot)
var spot_i := 0
var spot_hx := 0.0
var spot_hy := 0.0
var bites_n := 0                  # Schneehermelin: bites so far
var stole := false                 # Blitzwiesel: it struck back in this blow
var _body: Dictionary = {}        # Moosgolem: the picture of its body

func _cfg() -> Dictionary:
	return AbilityData.cfg("begleiter")

func rows(power: float, a: int, b: int) -> Array:
	var C := _cfg()
	var va := values_at(power, a)
	var vb := values_at(power, b)
	match el:
		0:
			return [["Schaden je Biss", fmt(maxf(1.0, va["damage"] * C["motte_part"])), fmt(maxf(1.0, vb["damage"] * C["motte_part"]))],
				["Brand je Sekunde", "%.1f" % (va["damage"] * C["motte_burn_part"]), "%.1f" % (vb["damage"] * C["motte_burn_part"])],
				["Pause danach", secs(va["every"] * C["motte_rest"]), secs(vb["every"] * C["motte_rest"])]]
		1:
			return [["Schaden je Biss", fmt(maxf(1.0, va["damage"] * C["herm_part"])), fmt(maxf(1.0, vb["damage"] * C["herm_part"]))],
				["Biss alle", secs(va["every"]), secs(vb["every"])], ["Eis nach Bissen", str(C["herm_bites"]), str(C["herm_bites"])]]
		2:
			return [["Schaden", fmt(maxf(1.0, va["damage"] * C["wiesel_part"])), fmt(maxf(1.0, vb["damage"] * C["wiesel_part"]))],
				["Hoechstens alle", secs(va["every"]), secs(vb["every"])], ["Betaeubt", secs(C["wiesel_stun"]), secs(C["wiesel_stun"])]]
		3:
			return [["Schaden", fmt(va["damage"]), fmt(vb["damage"])], ["Sturmlauf alle", secs(va["every"]), secs(vb["every"])]]
		4:
			return [["Leben des Golems", fmt(va["hp"]), fmt(vb["hp"])], ["Stampfer", fmt(va["slam"]), fmt(vb["slam"])],
				["Steht wieder auf nach", secs(va["respawn"]), secs(vb["respawn"])]]
		5:
			return [["Heilung", fmt(va["heal"]), fmt(vb["heal"])], ["Lichtschuss", fmt(va["damage"]), fmt(vb["damage"])],
				["Alle", secs(va["every"]), secs(vb["every"])]]
		6:
			return [["Schaden je Sprung", fmt(maxf(1.0, va["damage"] * C["katze_part"])), fmt(maxf(1.0, vb["damage"] * C["katze_part"]))],
				["Sprung alle", secs(va["every"] * C["katze_every"]), secs(vb["every"] * C["katze_every"])], ["Fluch", secs(C["katze_curse_s"]), secs(C["katze_curse_s"])]]
	return [["Schaden je Biss", fmt(maxf(1.0, va["damage"] * C["hund_part"])), fmt(maxf(1.0, vb["damage"] * C["hund_part"]))],
		["Festhalten", secs(C["hund_hold"]), secs(C["hund_hold"])], ["Pause danach", secs(va["every"] * C["hund_rest"]), secs(vb["every"] * C["hund_rest"])]]

func step(sim) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var C := _cfg()
	var v := values(sim)
	var dt := U.DT
	var side: float = C["side"] * AbilityData.rule("hero_scale")
	var gx := hero.x + (-side if U.ldx(1.0, hero.facing) >= 0.0 else side)
	var gy := hero.y + 5.0
	age += dt
	show = maxf(0.0, show - dt)
	match el:
		3:
			_stag(sim, v)
			return
		4:
			_golem(sim, v)
			return
		5:
			_fairy(sim, v)
			return
	if not placed:
		placed = true
		x = gx
		y = gy
	cd = maxf(0.0, cd - dt)
	var ti := H.index_of(target) if target > 0 else -1
	if st != HOME and (ti < 0 or H.hp[ti] <= 0.0):       # its enemy is gone
		if el == 0 and st == SITTING:
			mend(sim, 1.0, Vector2(x, y))                # Glutmotte: the torch died
		st = HOME
		target = 0
		cd = maxf(cd, 0.3)
	match el:
		0:
			_moth(sim, v, C, gx, gy, ti)
		1:
			_stoat(sim, v, C, gx, gy, ti)
		2:
			x = hero.x                                     # the Blitzwiesel waits unseen (absorb)
			y = hero.y
		6:
			_cat(sim, v, C, ti)
		_:
			_hound(sim, v, C, gx, gy, ti)

## Eisenhund: at heel; it runs at the enemy that comes nearest to her, bites and holds it: a normal enemy cannot move
## while the dog hangs on it and is bitten again and again. Then the dog rests.
func _hound(sim, v: Dictionary, C: Dictionary, gx: float, gy: float, ti: int) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var D: float = v["damage"]
	var dt := U.DT
	match st:
		HOME:
			moving = not _go(gx, gy, C["hund_speed"], dt)
			if cd <= 0.0:
				var t0 := next_free(H, hero.x, hero.y, C["hund_near"], [])
				if t0 >= 0:
					target = H.ids[t0]
					st = FLYING
		FLYING:
			var s := -1.0 if H.x[ti] >= x else 1.0
			moving = true
			if U.pdist(x, y, hero.x, hero.y) > C["hund_leash"]:        # never far from its master
				st = HOME
				target = 0
				cd = 0.5
				return
			if not _go(H.x[ti] + s * 14.0, H.y[ti] + 1.0, C["hund_speed"], dt):
				return
			face = -int(s)
			casts += 1
			sim.emit(tag("ab_pierce", {"x": H.x[ti], "y": H.y[ti]}))
			var held := hit(sim, ti, D * C["hund_part"], U.pdir(x, y, H.x[ti], H.y[ti])) and H.hp[ti] > 0.0 and not boss(H, ti)
			if held:
				st = SITTING
				hold = C["hund_hold"]
				tick = C["hund_tick"]
				H.hit_stun[ti] = maxf(H.hit_stun[ti], C["hund_hold"])
			else:
				st = HOME
				target = 0
				cd = v["every"] * C["hund_rest"]
		SITTING:
			moving = false
			x = H.x[ti] - face * 14.0
			y = H.y[ti] + 1.0
			hold -= dt
			tick -= dt
			if tick <= 0.0 and hold > 0.0:
				tick = C["hund_tick"]
				if hit(sim, ti, D * C["hund_tick_part"], U.pdir(x, y, H.x[ti], H.y[ti])) and H.hp[ti] > 0.0:
					H.hit_stun[ti] = maxf(H.hit_stun[ti], hold)
			if hold <= 0.0 or H.hp[ti] <= 0.0:
				st = HOME
				target = 0
				cd = v["every"] * C["hund_rest"]

## Glutmotte: it flutters at her shoulder, flies to the nearest enemy and sits on it. That enemy is a torch: struck
## again and again, burning, and everyone who touches it catches fire too. After some seconds, or when the torch is
## dead, the moth rests and looks for the next one (fm_bg_moth).
func _moth(sim, v: Dictionary, C: Dictionary, gx: float, gy: float, ti: int) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var dt := U.DT
	var speed: float = C["motte_speed"]
	moving = true
	match st:
		HOME:
			_go(gx, gy, speed, dt)
			hz = lerpf(hz, 30.0, minf(1.0, dt * 6.0))
			if cd <= 0.0:
				var t0 := next_free(H, hero.x, hero.y, C["motte_range"], [])
				if t0 >= 0:
					target = H.ids[t0]
					st = FLYING
		FLYING:
			hz = lerpf(hz, 34.0, minf(1.0, dt * 6.0))
			if U.pdist(H.x[ti], H.y[ti], hero.x, hero.y) > C["motte_range"] * 1.6:
				st = HOME
				target = 0
				cd = 0.5
			elif _go(H.x[ti], H.y[ti] + 1.0, speed, dt):
				st = SITTING
				hold = C["motte_s"]
				tick = 0.0
				casts += 1
				sim.emit(tag("ab_perch", {"x": x, "y": y, "enemy": target}))
		SITTING:
			x = H.x[ti]
			y = H.y[ti] + 1.0
			hz = lerpf(hz, 34.0, minf(1.0, dt * 6.0))
			hold -= dt
			tick -= dt
			if tick <= 0.0:
				tick = C["motte_tick"]
				var D: float = v["damage"]
				var burn_steps := frames(C["motte_burn_s"])
				var dps: float = D * C["motte_burn_part"]
				var lit := 0
				for i in H.in_radius(H.x[ti], H.y[ti] - 10.0, C["motte_touch"]):      # who touches the torch catches fire
					if i != ti:
						burn(H, i, burn_steps, dps)
						lit += 1
				dmg(sim, ti, maxf(1.0, D * C["motte_part"]), 90.0)
				if H.hp[ti] > 0.0:
					burn(H, ti, burn_steps, dps)
				sim.emit(tag("ab_tick", {"x": x, "y": y, "spread": lit}))
				if H.hp[ti] <= 0.0:
					mend(sim, 1.0, Vector2(x, y))        # the burning enemy dies: life for her
				elif boss(H, ti):
					mend(sim, C["motte_boss"], Vector2(x, y))    # a boss does not die: every bite gives a little
			if hold <= 0.0 or H.hp[ti] <= 0.0:
				st = HOME
				target = 0
				cd = v["every"] * C["motte_rest"]

## Schneehermelin: it darts from her to the nearest enemy and bites: struck and slowed. The third bite on the same
## enemy freezes it (an enemy that was frozen is safe from the ice for some seconds).
func _stoat(sim, v: Dictionary, C: Dictionary, gx: float, gy: float, ti: int) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var now: float = sim.time
	var dt := U.DT
	if st == HOME:
		moving = not _go(gx, gy, C["herm_speed"] * 0.7, dt)
		if cd <= 0.0:
			var t0 := next_free(H, hero.x, hero.y, C["herm_range"], [])
			if t0 >= 0:
				target = H.ids[t0]
				st = FLYING
		return
	var s := -1.0 if H.x[ti] >= x else 1.0
	moving = true
	if not _go(H.x[ti] + s * 12.0, H.y[ti] + 1.0, C["herm_speed"], dt):
		return
	face = -int(s)
	st = HOME
	target = 0
	cd = v["every"]
	show = 0.2
	casts += 1
	sim.emit(tag("ab_pierce", {"x": H.x[ti], "y": H.y[ti]}))
	var big := boss(H, ti)
	bites_n += 1
	if bites_n % int(C["herm_bites"]) == 0:              # every third bite heals her, on whomever
		mend(sim, 1.0, Vector2(H.x[ti], H.y[ti]))
	var eid := H.ids[ti]
	if not hit(sim, ti, v["damage"] * C["herm_part"], U.pdir(x, y, H.x[ti], H.y[ti])):
		return
	if H.hp[ti] <= 0.0 or big:
		return
	slow(H, ti, frames(C["herm_slow_s"]), C["herm_slow"])
	var b: Array = bites.get(eid, [0, 0.0])
	if b[1] < now:          # its bites are forgotten after some seconds
		b[0] = 0
	b[0] += 1
	b[1] = now + C["herm_keep"]
	bites[eid] = b
	if b[0] >= int(C["herm_bites"]) and H.freeze_lock[ti] <= now:
		b[0] = 0
		freeze(H, ti, C["herm_freeze_s"])
		H.freeze_lock[ti] = now + C["herm_lock"]
	if bites.size() > 300:
		for k in bites.keys():
			if bites[k][1] < now:
				bites.erase(k)

## Blitzwiesel: she is struck; it appears at the enemy that struck her (a touch, a heavy blow or a shot, however far
## within its reach), strikes and stuns it; then it is unseen again for `every` seconds (fm_begleiter_hurt).
func absorb(sim, amount: float) -> float:
	if el != 2 or cd > 0.0:
		return amount
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var C := _cfg()
	var by := striker(sim)
	if by >= 0 and gap(sim, by) <= C["wiesel_reach"]:
		_weasel(sim, by)
		stole = true
	return amount

## Blitzwiesel: it brings back a part of what the blow took.
func after_hit(sim) -> void:
	if stole:
		mend(sim, sim.hero.last_taken, Vector2(zx, zy))
	stole = false

func _weasel(sim, by: int) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var C := _cfg()
	var v := values(sim)
	var s := -1.0 if H.x[by] >= hero.x else 1.0
	zx = H.x[by] + s * 12.0
	zy = H.y[by] + 1.0
	face = -int(s)
	show = C["wiesel_show"]
	cd = v["every"]
	casts += 1
	sim.emit(tag("ab_strike", {"x": H.x[by], "y": H.y[by], "radius": 24.0, "big": false}))
	if not spared(sim, by) and hit(sim, by, v["damage"] * C["wiesel_part"], U.pdir(zx, zy, H.x[by], H.y[by])) and H.hp[by] > 0.0:
		shock(H, by, frames(C["wiesel_stun"]))
		if not boss(H, by):
			H.hit_stun[by] = maxf(H.hit_stun[by], C["wiesel_stun"])

## Schattenkatze: it prowls round her and leaps at the nearest enemy: struck and hexed (a hexed enemy takes more
## damage), and every leap gives her a little life (fm_bg_cat).
func _cat(sim, v: Dictionary, C: Dictionary, ti: int) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var now: float = sim.time
	var dt := U.DT
	var k: float = AbilityData.rule("hero_scale")
	moving = true
	if st == HOME:
		ang = fmod(ang + C["katze_turn"] * dt, 360.0)
		hz = 0.0
		_go(hero.x + U.ldx(C["katze_orbit"] * k, ang), hero.y + U.ldy(C["katze_orbit"] * k * 0.6, ang), C["katze_speed"] * 0.5, dt)
		if cd <= 0.0:
			var t0 := next_free(H, hero.x, hero.y, C["katze_range"], [])
			if t0 >= 0:
				target = H.ids[t0]
				st = FLYING
				sx = x
				sy = y
		return
	var d0 := maxf(1.0, U.pdist(sx, sy, H.x[ti], H.y[ti]))
	var p := 1.0 - clampf(U.pdist(x, y, H.x[ti], H.y[ti]) / d0, 0.0, 1.0)
	hz = 4.0 * 18.0 * p * (1.0 - p)          # the leap
	if not _go(H.x[ti], H.y[ti] + 1.0, C["katze_speed"], dt):
		return
	st = HOME
	target = 0
	cd = v["every"] * C["katze_every"]
	hz = 0.0
	show = 0.25
	casts += 1
	sim.emit(tag("ab_pierce", {"x": H.x[ti], "y": H.y[ti]}))
	if not hit(sim, ti, v["damage"] * C["katze_part"], U.pdir(x, y, H.x[ti], H.y[ti])):
		return
	if H.hp[ti] > 0.0 and not boss(H, ti):
		H.hex_until[ti] = maxf(H.hex_until[ti], now + C["katze_curse_s"])
	heal(sim, maxf(1.0, float(U.gm_round(hero.max_hp * C["katze_heal"]))))

## Hirschgeist: it roams on its own 80 to 150 units away; every few seconds it charges at the enemy nearest to her and
## runs on through everyone in its way: struck and slowed (pv3_stag_step).
func _stag(sim, v: Dictionary) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var dt := U.DT
	if not placed:
		placed = true
		x = hero.x - 70.0
		y = hero.y - 20.0
		t = v["every"] * 0.5
		st = HOME
	if st == HOME:
		var sp := _spot(hero.x, hero.y + 4.0, 21, 80.0, 150.0, true)
		var k5 := 1.0 - exp(-(5.0 if U.pdist(x, y, sp.x, sp.y) > 170.0 else 2.2) * dt)
		if absf(sp.x - x) > 2.0:
			face = 1 if sp.x > x else -1
		moving = U.pdist(x, y, sp.x, sp.y) > 4.0
		x = lerpf(x, sp.x, k5)
		y = lerpf(y, sp.y, k5)
		t -= dt
		if t <= 0.0:
			var tg := next_free(H, hero.x, hero.y, v["range"], [])
			if tg >= 0:
				st = FLYING
				dir = U.pdir(x, y, H.x[tg], H.y[tg])
				left = v["length"]
				struck = {}
				t = v["every"]
				face = 1 if H.x[tg] >= x else -1
				casts += 1
				sim.emit(tag("ab_cast", {"x": x, "y": y}))
			else:
				t = 0.5
		return
	moving = true
	var run := minf(left, v["length"] / 0.35 * dt)
	x += U.ldx(run, dir)
	y += U.ldy(run, dir)
	left -= run
	var w: float = v["width"]
	for i in around(H, x, y, w):
		var eid := H.ids[i]
		if struck.has(eid):
			continue
		struck[eid] = true
		mend(sim, counts(H, i), Vector2(H.x[i], H.y[i]))         # whom it runs over gives her life
		slow(H, i, frames(v["slow_seconds"]), v["slow"])
		hit(sim, i, v["damage"], dir)
	if left <= 0.0:
		st = HOME
		spot_t = 0.0

## Moosgolem: a heavy golem on a spot of its own 50 to 90 units away. Normal enemies near it go for it instead of her
## and hurt it with their own damage per second; every two seconds it slams the ground. When it falls it stands up
## again after some seconds (ab3_golem_step).
func _golem(sim, v: Dictionary) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var dt := U.DT
	if not placed:
		placed = true
		x = hero.x + 30.0
		y = hero.y
		golem_hp = v["hp"]
		_body = add_picture({"look": "rock", "x": x, "y": y, "r": 12.0, "h": 0.0, "k": 1.0, "spin": 0.0, "dur": 1.0e9})
		sim.emit(tag("ab_land", {"x": x, "y": y, "radius": 40.0}))
	if golem_hp <= 0.0:
		down -= dt
		_body["look"] = ""
		if down <= 0.0:
			golem_hp = v["hp"]
			x = hero.x + 60.0
			y = hero.y
			_body["look"] = "rock"
			sim.emit(tag("ab_land", {"x": x, "y": y, "radius": 40.0}))
		return
	var sp := _spot(hero.x, hero.y + 6.0, 61, 50.0, 90.0, false)
	var k := 1.0 - exp(-(3.0 if U.pdist(x, y, sp.x, sp.y) > 170.0 else 1.5) * dt)
	moving = U.pdist(x, y, sp.x, sp.y) > 4.0
	if absf(sp.x - x) > 2.0:
		face = 1 if sp.x > x else -1
	x = lerpf(x, sp.x, k)
	y = lerpf(y, sp.y, k)
	var hurt := 0.0
	for i in H.count:
		if H.hp[i] > 0.0 and not boss(H, i) and absf(H.x[i] - x) < 28.0 and absf(H.y[i] - y) < 28.0 and U.pdist(H.x[i], H.y[i], x, y) < 28.0:
			hurt += H.dmg[i] * dt
	golem_hp -= hurt
	if U.pdist(x, y, hero.x, hero.y) <= float(_cfg()["golem_near"]):
		mend(sim, dt, Vector2(x, y))                             # beside it she heals
	slam -= dt
	if slam <= 0.0:
		slam = 2.0
		if area(sim, x, y, 50.0, v["slam"]) > 0:
			casts += 1
		sim.emit(tag("ab_land", {"x": x, "y": y, "radius": 50.0}))
	if golem_hp <= 0.0:
		down = v["respawn"]
		sim.emit(tag("ab_burst", {"x": x, "y": y, "radius": 40.0, "big": false, "dry": sim.map.is_dry(x, y)}))
		return
	H.lures.append(Vector3(x, y, v["radius"]))
	_body["x"] = x
	_body["y"] = y
	_body["spin"] = sin(sim.time * 2.0) * 0.15

## Lichtfee: she hovers at a spot of her own 40 to 70 units away; every few seconds she heals the hero while her life is
## below nine tenths, else she shoots a ray of light at the nearest enemy (pv3_fairy_step).
func _fairy(sim, v: Dictionary) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var dt := U.DT
	if not placed:
		placed = true
		x = hero.x + 20.0
		y = hero.y
		t = v["every"] * 0.5
	var sp := _spot(hero.x, hero.y, 41, 40.0, 70.0, false)
	var kf := 1.0 - exp(-2.5 * dt)
	x = lerpf(x, sp.x, kf)
	y = lerpf(y, sp.y, kf)
	hz = 38.0 - U.ldy(5.0, age * 110.0)
	t -= dt
	if t > 0.0:
		return
	if hero.hp < hero.max_hp * 0.9:
		heal(sim, v["heal"])
		casts += 1
		t = v["every"]
		sim.emit(tag("ab_spark", {"x": x, "y": y, "points": PackedVector2Array([Vector2(hero.x, hero.y)]), "gap": 0.0}))
		return
	var ft := next_free(H, hero.x, hero.y, v["range"], [])
	if ft < 0:
		t = 0.5
		return
	sim.emit(tag("ab_spark", {"x": x, "y": y, "points": PackedVector2Array([Vector2(H.x[ft], H.y[ft])]), "gap": 0.0}))
	hit(sim, ft, v["damage"], U.pdir(x, y, H.x[ft], H.y[ft]))
	casts += 1
	t = v["every"] * 0.5

## Once more right now (Ausweichen, Vergeltung): the creature does its deed without its rest, the golem slams (and stands
## up when it lies), the Blitzwiesel strikes who stands next to her.
func act(sim) -> void:
	cd = 0.0
	t = 0.0
	slam = 0.0
	down = 0.0
	if el == 2:
		var e: int = next_free(sim.horde, sim.hero.x, sim.hero.y, _cfg()["wiesel_reach"], [])
		if e >= 0:
			_weasel(sim, e)

## A spot of its own beside her (companion_spot): it keeps it a few seconds while she stands (all the time if
## `always`), then picks a new one; deterministic, no random number of the run.
func _spot(hx: float, hy: float, seed: int, rmin: float, rmax: float, always: bool) -> Vector2:
	if spot_i == 0 and spot_t == 0.0:
		spot_hx = hx
		spot_hy = hy
	var walking := U.pdist(hx, hy, spot_hx, spot_hy) > 40.0 * U.DT
	spot_hx = hx
	spot_hy = hy
	if not walking or always:
		spot_t -= U.DT
	if spot_t <= 0.0:
		spot_i += 1
		spot_t = 2.2 + 1.6 * hh(spot_i, seed + 3)
	var a := hh(spot_i, seed) * 360.0
	if U.ldy(1.0, a) > 0.5:
		a = 360.0 - a
	var r := lerpf(rmin, rmax, hh(spot_i, seed + 1))
	return Vector2(hx + U.ldx(r, a), hy + U.ldy(r * 0.7, a))

## A step toward a point; true when it is there.
func _go(tx: float, ty: float, speed: float, dt: float) -> bool:
	var d := U.pdist(x, y, tx, ty)
	var stp := speed * dt
	if absf(tx - x) > 1.0:
		face = 1 if tx > x else -1
	if d <= stp or d < 0.01:
		x = tx
		y = ty
		return true
	x += (tx - x) / d * stp
	y += (ty - y) / d * stp
	return false
