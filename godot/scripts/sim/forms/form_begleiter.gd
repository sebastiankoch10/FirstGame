class_name FormBegleiter
extends Form
## Form Begleiter (passive): a creature at the hero's side that acts on its own (fm_begleiter_step of GameMaker,
## scripts/form_begleiter, spell_variants and abilities_v3). Without an element the Eisenhund (503): it runs at the
## enemy nearest to her, bites and holds it. Fire Glutmotte (720): sits on an enemy and makes it a torch. Ice
## Schneehermelin (721): bites and slows; the third bite freezes. Lightning Blitzwiesel (722): unseen until she is
## struck, then at the attacker at once. Wind Hirschgeist (305): roams on its own and charges through the enemies.
## Earth Moosgolem (311): a golem that draws the normal enemies, slams and stands up again. Light Lichtfee (306):
## heals her, at full life it shoots. Darkness Schattenkatze (726): leaps at an enemy, hexes it and gives her life.
## Bosses are never held, slowed, frozen or hexed. Hirschgeist, Lichtfee and Moosgolem have choice ranks of their own
## (pv3_stag_step, pv3_fairy_step, spell_variant_pv3_step, ab3_golem_step); three of them bring a second creature
## (Herde, Zweite Fee, Zweiter Golem), which is a FormBegleiter of its own in `twin`.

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
var _body: Dictionary = {}        # Moosgolem: the picture of its body
var twin: FormBegleiter = null    # the second creature of the choice ranks; it shares the picks and the fields
var side := 0                     # 1: the second creature (a spot of its own, the other side)
var guard_t := 0.0                # Hirschgeist, Hueter: seconds to the next shove
var second_run := false           # Hirschgeist, Doppelsturm: the second run of this charge came
var vine_d := 0.0                 # Hirschgeist, Dornenfaehrte: way since the last vines
var band_t := 0.0                 # Lichtfee, Sternenband: seconds to the next strike of the beam
var fshield := 0.0                # Lichtfee, Lichtschild: what the shield of light still takes
var fshield_t := 15.0
var root_t := 2.0                 # Moosgolem, Uralter Golem: seconds to the next rooting
var rock_t := 5.0                 # Moosgolem, Felswurf: seconds to the next rock
var thorn_next := {}              # Moosgolem, Dornenrinde: enemy id -> second before which it is not struck again
var _band: Dictionary = {}        # the picture of the beam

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
			_twin(sim, "herd")
			return
		4:
			_golem(sim, v)
			_twin(sim, "second")
			return
		5:
			_fairy(sim, v)
			_twin(sim, "second")
			return
	if not placed:
		placed = true
		x = gx
		y = gy
	cd = maxf(0.0, cd - dt)
	var ti := H.index_of(target) if target > 0 else -1
	if st != HOME and (ti < 0 or H.hp[ti] <= 0.0):       # its enemy is gone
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
	if not hit(sim, ti, v["damage"] * C["herm_part"], U.pdir(x, y, H.x[ti], H.y[ti])) or H.hp[ti] <= 0.0 or boss(H, ti):
		return
	slow(H, ti, frames(C["herm_slow_s"]), C["herm_slow"])
	var eid := H.ids[ti]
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
	if el == 5:
		return _fairy_absorb(sim, amount)
	if el != 2 or cd > 0.0:
		return amount
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var C := _cfg()
	var by := hitter(sim)
	if by < 0 or U.pdist(H.x[by], H.y[by], hero.x, hero.y) > C["wiesel_reach"]:
		return amount
	var v := values(sim)
	var s := -1.0 if H.x[by] >= hero.x else 1.0
	zx = H.x[by] + s * 12.0
	zy = H.y[by] + 1.0
	face = -int(s)
	show = C["wiesel_show"]
	cd = v["every"]
	casts += 1
	sim.emit(tag("ab_strike", {"x": H.x[by], "y": H.y[by], "radius": 24.0, "big": false}))
	if hit(sim, by, v["damage"] * C["wiesel_part"], U.pdir(zx, zy, H.x[by], H.y[by])) and H.hp[by] > 0.0:
		shock(H, by, frames(C["wiesel_stun"]))
		if not boss(H, by):
			H.hit_stun[by] = maxf(H.hit_stun[by], C["wiesel_stun"])
	return amount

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
		x = hero.x + (70.0 if side == 1 else -70.0)
		y = hero.y - 20.0
		t = v["every"] * (0.5 + side * 0.5)
		st = HOME
	if st == HOME:
		var guard := chose("guard")
		var sp: Vector2
		var k5: float
		if guard:          # Hueter: it keeps the place behind her, guarding is its point
			var fd: float = hero.facing + side * 180.0
			sp = Vector2(hero.x - U.ldx(34.0, fd), hero.y - U.ldy(22.0, fd) + 4.0)
			k5 = 1.0 - exp(-5.0 * dt)
		else:
			sp = _spot(hero.x, hero.y + 4.0, 21 + side * 7, 80.0, 150.0, true)
			k5 = 1.0 - exp(-(5.0 if U.pdist(x, y, sp.x, sp.y) > 170.0 else 2.2) * dt)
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
				t = v["every"] * (1.5 if guard else 1.0)
				face = 1 if H.x[tg] >= x else -1
				second_run = false
				casts += 1
				sim.emit(tag("ab_cast", {"x": x, "y": y}))
			else:
				t = 0.5
		if guard:          # Hueter: who comes too close to her is shoved back, twice a second
			guard_t -= dt
			if guard_t <= 0.0:
				guard_t = 0.5
				var n := 0
				for i in H.count:
					if H.hp[i] > 0.0 and not boss(H, i) and absf(H.x[i] - hero.x) < 62.0 and U.pdist(H.x[i], H.y[i], hero.x, hero.y) < 62.0:
						var ga := U.pdir(hero.x, hero.y, H.x[i], H.y[i])
						H.knock_vx[i] = U.ldx(240.0, ga)
						H.knock_vy[i] = U.ldy(240.0, ga)
						n += 1
				if n > 0:
					sim.emit(tag("ab_burst", {"x": hero.x, "y": hero.y, "radius": 62.0, "big": false, "dry": sim.map.is_dry(hero.x, hero.y)}))
		return
	moving = true
	var run := minf(left, v["length"] / 0.35 * dt * (2.0 if chose("great") else 1.0))
	x += U.ldx(run, dir)
	y += U.ldy(run, dir)
	left -= run
	var w: float = v["width"]
	for i in around(H, x, y, w):
		var eid := H.ids[i]
		if struck.has(eid):
			continue
		struck[eid] = true
		slow(H, i, frames(v["slow_seconds"]), v["slow"])
		hit(sim, i, v["damage"], dir)
	if chose("thorns"):    # Dornenfaehrte: vines along the run hold who steps in
		vine_d += run
		if vine_d >= 60.0:
			vine_d = 0.0
			Fields.add(self, "vines", x, y, 40.0, 0.0, 2.5)
	if left <= 0.0:
		var tg2 := next_free(H, hero.x, hero.y, v["range"], []) if chose("double") and not second_run else -1
		if tg2 >= 0:       # Doppelsturm: a second run right after the first
			second_run = true
			dir = U.pdir(x, y, H.x[tg2], H.y[tg2])
			left = v["length"]
			struck = {}
			face = 1 if H.x[tg2] >= x else -1
		else:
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
			x = hero.x + (60.0 if side == 0 else -60.0)
			y = hero.y
			_body["look"] = "rock"
			sim.emit(tag("ab_land", {"x": x, "y": y, "radius": 40.0}))
		return
	var sp := _spot(hero.x, hero.y + 6.0, 61 + side * 7, 50.0, 90.0, false)
	var k := 1.0 - exp(-(3.0 if U.pdist(x, y, sp.x, sp.y) > 170.0 else 1.5) * dt)
	moving = U.pdist(x, y, sp.x, sp.y) > 4.0
	if absf(sp.x - x) > 2.0:
		face = 1 if sp.x > x else -1
	x = lerpf(x, sp.x, k)
	y = lerpf(y, sp.y, k)
	var hurt := 0.0
	var now: float = sim.time
	var thorns := chose("thornbark")       # Dornenrinde: who stands at it is struck once a second
	var td := float(U.gm_round(4.0 + 2.0 * rank))
	for i in H.count:
		if H.hp[i] > 0.0 and not boss(H, i) and absf(H.x[i] - x) < 28.0 and absf(H.y[i] - y) < 28.0 and U.pdist(H.x[i], H.y[i], x, y) < 28.0:
			hurt += H.dmg[i] * dt
			if thorns and thorn_next.get(H.ids[i], -1.0) <= now:
				thorn_next[H.ids[i]] = now + 1.0
				hit(sim, i, td, U.pdir(x, y, H.x[i], H.y[i]))
	if thorn_next.size() > 300:
		for k2 in thorn_next.keys():
			if thorn_next[k2] < now:
				thorn_next.erase(k2)
	golem_hp -= hurt
	slam -= dt
	if slam <= 0.0:
		slam = 2.0
		if area(sim, x, y, 50.0, v["slam"]) > 0:
			casts += 1
		sim.emit(tag("ab_land", {"x": x, "y": y, "radius": 50.0}))
	if chose("ancient"):                   # Uralter Golem: every two seconds it roots who stands near
		root_t -= dt
		if root_t <= 0.0:
			root_t = 2.0
			for i in H.count:
				if H.hp[i] > 0.0 and not boss(H, i) and absf(H.x[i] - x) < 80.0 and U.pdist(H.x[i], H.y[i], x, y) < 80.0:
					H.hit_stun[i] = maxf(H.hit_stun[i], 0.5)
			sim.emit(tag("ab_burst", {"x": x, "y": y, "radius": 80.0, "big": false, "dry": sim.map.is_dry(x, y)}))
	if chose("throw"):                     # Felswurf: every five seconds a rock on the enemy nearest to her
		rock_t -= dt
		if rock_t <= 0.0:
			rock_t = 5.0
			var tg := next_free(H, hero.x, hero.y, 360.0, [])
			if tg >= 0:
				Fields.add(self, "fall", H.x[tg], H.y[tg], 60.0, v["slam"] * 2.0, 0.9,
					{"points": [Vector2(H.x[tg], H.y[tg])], "start": 0.5, "rock": true})
	if golem_hp <= 0.0:
		down = v["respawn"]
		sim.emit(tag("ab_burst", {"x": x, "y": y, "radius": 40.0, "big": false, "dry": sim.map.is_dry(x, y)}))
		if chose("stones"):                # Steinregen: six stones fly off when it falls
			for s2 in 6:
				var a := s2 * 60.0
				var px := x + U.ldx(70.0, a)
				var py := y + U.ldy(50.0, a)
				area(sim, px, py, 36.0, v["slam"] * 1.5)
				sim.emit(tag("ab_burst", {"x": px, "y": py, "radius": 36.0, "big": false, "dry": sim.map.is_dry(px, py)}))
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
		t = v["every"] * (0.5 + side * 0.5)
	var sp := _spot(hero.x, hero.y, 41 + side * 7, 40.0, 70.0, false)
	var kf := 1.0 - exp(-2.5 * dt)
	x = lerpf(x, sp.x, kf)
	y = lerpf(y, sp.y, kf)
	hz = 38.0 - U.ldy(5.0, age * 110.0)
	_fairy_band(sim, v)
	if side == 0 and chose("shield"):     # Lichtschild: every fifteen seconds a shield of light round her
		fshield_t -= dt
		if fshield_t <= 0.0:
			fshield_t = 15.0
			fshield = hero.max_hp * 0.12
			sim.emit(tag("ab_shield_full", {"x": hero.x, "y": hero.y}))
	t -= dt
	if t > 0.0:
		return
	var fight := chose("fight")            # Kampffee: she heals only below half life, and rests longer after it
	if hero.hp < hero.max_hp * (0.5 if fight else 0.9):
		heal(sim, v["heal"] * (2.0 if chose("care") and hero.hp < hero.max_hp * 0.4 else 1.0))
		casts += 1
		t = v["every"] * (2.0 if fight else 1.0)
		sim.emit(tag("ab_spark", {"x": x, "y": y, "points": PackedVector2Array([Vector2(hero.x, hero.y)]), "gap": 0.0}))
		if chose("circle"):                # Lichtkreis: a ring of light slows everyone round her
			Fields.add(self, "lightcircle", hero.x, hero.y, 70.0, 0.0, 3.0)
		return
	var ft := next_free(H, hero.x, hero.y, v["range"], [])
	if ft < 0:
		t = 0.5
		return
	sim.emit(tag("ab_spark", {"x": x, "y": y, "points": PackedVector2Array([Vector2(H.x[ft], H.y[ft])]), "gap": 0.0}))
	hit(sim, ft, v["damage"], U.pdir(x, y, H.x[ft], H.y[ft]))
	casts += 1
	t = v["every"] * 0.5

## Lichtfee, Sternenband: a beam between the fairy and her strikes what crosses it, three times a second.
func _fairy_band(sim, v: Dictionary) -> void:
	var hero: Hero = sim.hero
	if not chose("band"):
		if not _band.is_empty():
			things.erase(_band)
			_band = {}
		return
	if _band.is_empty():
		_band = add_picture({"look": "links", "x": x, "y": y, "show": [], "lh": 22.0, "fade": 0.7, "dur": 1.0e9})
	_band["x"] = x
	_band["y"] = y
	_band["show"] = [Vector2(x, y), Vector2(hero.x, hero.y)]
	band_t -= U.DT
	if band_t > 0.0:
		return
	band_t = 0.3
	var H: Horde = sim.horde
	var a := U.pdir(x, y, hero.x, hero.y)
	for e in seg(H, x, y, hero.x, hero.y, 10.0):
		hit(sim, e, maxf(1.0, float(U.gm_round(v["damage"] * 0.5))), a)

## Lichtfee, Lichtschild: the shield of light takes first what would reach her (spell_variant_absorb).
func _fairy_absorb(sim, amount: float) -> float:
	if fshield <= 0.0 or amount <= 0.0:
		return amount
	var take := minf(fshield, amount)
	fshield -= take
	sim.emit(tag("ab_shield_hit", {"x": sim.hero.x, "y": sim.hero.y, "amount": take, "left": fshield}))
	return amount - take

## Hirschgeist, Geisterpakt: while the stag stands close to her at home she takes a fifth less damage.
func taken_factor(sim) -> float:
	if el == 3 and placed and st == HOME and chose("pact") and U.pdist(x, y, sim.hero.x, sim.hero.y) < 70.0:
		return 0.8
	return 1.0

## The second creature of the choice ranks: made when its change is in force, gone without it. It runs with the rank,
## the picks and the fields of this one; what it does counts for this ability.
func _twin(sim, k: String) -> void:
	if side != 0:
		return
	if not chose(k):
		twin = null
		return
	if twin == null:
		twin = FormBegleiter.new()
		twin.setup(id)
		twin.side = 1
		twin.picks = picks
		twin.fields = fields
		twin.next_thing = 40000
	twin.rank = rank
	twin.step(sim)
	casts += twin.casts
	twin.casts = 0
	if el != 4:        # the second stag or fairy shows as a light of its own (the first is drawn by the effects)
		if twin._body.is_empty():
			twin._body = twin.add_picture({"look": "shot", "x": twin.x, "y": twin.y, "h": 10.0, "s": 0.9, "lit": 0.7, "dur": 1.0e9})
		twin._body["x"] = twin.x
		twin._body["y"] = twin.y
		twin._body["h"] = twin.hz + 10.0

## Its pictures and those of the second creature.
func pictures() -> Array:
	return things if twin == null else things + twin.things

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
