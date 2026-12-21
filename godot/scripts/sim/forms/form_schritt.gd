class_name FormSchritt
extends Form
## Form Schritt (passive): everything is built on the hero's roll (fm_schritt_* of GameMaker, scripts/form_schritt and
## abilities_v3). Without an element the Riposte (504): a blow met in the roll makes her next weapon blow far stronger.
## Fire Glutrolle (730): who she rolls through burns, flames stay behind her. Ice Frostbild (731): an image of ice stays
## where the roll begins, lures the enemies and bursts. Lightning Kurzschluss (732): she is at the end of the roll at
## once and the way discharges. Wind Luftsprung (733): a long, high leap, a gust where she lands. Earth Felskugel (734):
## she rolls as a boulder that throws everyone aside. Light Dreigestirn (735): every roll leaves a star, three close a
## triangle that strikes from above. Darkness Geisterschritt (307): a blow met in the roll gives the roll back and heals.
## Bosses are never pushed, lured or frozen. Geisterschritt has choice ranks of its own (spell_event_perfect_dodge,
## ab3_pv_step): a counter, an after-image that lures, a rift that slows all, a combo charge, a guard, a second roll.

var on := false                   # her roll of this ability runs
var x := 0.0                      # where the roll began
var y := 0.0
var lx := 0.0                     # Glutrolle: the last flame laid
var ly := 0.0
var t := 0.0
var len_s := 0.16                 # the roll's time
var dir := 0.0
var struck := {}
var trail: Array = []             # Glutrolle: flames on the ground (things)
var image: Dictionary = {}        # Frostbild: the image of ice (a thing)
var stars: Array = []             # Dreigestirn: stars (things)
var tri: Dictionary = {}          # Dreigestirn: a closed triangle
var rip := 0.0                    # Riposte: until when the next weapon blow is stronger, 0 without
var rip_hit := -1.0
var rip_k := 1.0
var flash := 0.0
var land := 0.0
var dodge_t := 0.0                # Geisterschritt: not again before
var _ball: Dictionary = {}        # Felskugel: the boulder (picture)
var roll_charge := 1              # Geisterschritt, Zweite Rolle: a free second roll is ready
var roll_t := 0.0
var reset_pending := false
var decoy: Dictionary = {}        # Geisterschritt, Nachbild: the after-image (a thing)

func _cfg() -> Dictionary:
	return AbilityData.cfg("schritt")

func rows(power: float, a: int, b: int) -> Array:
	var C := _cfg()
	var va := values_at(power, a)
	var vb := values_at(power, b)
	match el:
		0:
			return [["Schaden je Rolle", fmt(maxf(1.0, va["damage"] * C["glut_part"])), fmt(maxf(1.0, vb["damage"] * C["glut_part"]))],
				["Flammenspur", secs(C["glut_trail_s"]), secs(C["glut_trail_s"])]]
		1:
			return [["Zerspringt: Schaden", fmt(maxf(1.0, va["damage"] * C["frost_part"])), fmt(maxf(1.0, vb["damage"] * C["frost_part"]))],
				["Eisbild steht", secs(C["frost_s"]), secs(C["frost_s"])]]
		2:
			return [["Schaden auf dem Weg", fmt(maxf(1.0, va["damage"] * C["kurz_part"])), fmt(maxf(1.0, vb["damage"] * C["kurz_part"]))]]
		3:
			return [["Landung: Schaden", fmt(maxf(1.0, va["damage"] * C["luft_part"])), fmt(maxf(1.0, vb["damage"] * C["luft_part"]))],
				["Radius", fmt(C["luft_r"]), fmt(C["luft_r"])]]
		4:
			return [["Schaden je Rolle", fmt(maxf(1.0, va["damage"] * C["fels_part"])), fmt(maxf(1.0, vb["damage"] * C["fels_part"]))],
				["Taumeln", secs(C["fels_stun"]), secs(C["fels_stun"])]]
		5:
			return [["Dreieck: Schaden", fmt(maxf(1.0, va["damage"] * C["stern_part"])), fmt(maxf(1.0, vb["damage"] * C["stern_part"]))],
				["Stern haelt", secs(C["stern_s"]), secs(C["stern_s"])]]
		6:
			return [["Heilung", fmt(va["heal"]), fmt(vb["heal"])], ["Rolle sofort wieder bereit", "ja", "ja"]]
	var ka: float = C["rip_k"] + C["rip_k_lv"] * a
	var kb: float = C["rip_k"] + C["rip_k_lv"] * b
	return [["Naechster Hieb", "x%.2f" % ka, "x%.2f" % kb], ["Bereit fuer", secs(C["rip_s"]), secs(C["rip_s"])]]

## The roll begins (spell_event_roll; her roll's time is set already).
func roll(sim) -> void:
	if el == 6:
		if chose("double") and roll_charge > 0:     # Zweite Rolle: once in three seconds the roll is ready again at once
			roll_charge = 0
			roll_t = 3.0
			reset_pending = true
		return
	var hero: Hero = sim.hero
	var C := _cfg()
	on = true
	x = hero.x
	y = hero.y
	lx = x
	ly = y
	t = 0.0
	struck = {}
	dir = hero.dodge_direction
	len_s = maxf(0.01, hero.dodge_timer)
	match el:
		1:
			_image(sim)
		2:
			_blink(sim)
		3:
			hero.dodge_timer = maxf(hero.dodge_timer, C["luft_s"])
			len_s = hero.dodge_timer
			sim.emit(tag("ab_cast", {"x": hero.x, "y": hero.y}))
		5:
			_star(sim)

## Kurzschluss: she is at the end of her roll at once (never into a wall) and stays protected for the roll's time.
func _blink(sim) -> void:
	var hero: Hero = sim.hero
	var spd := Hero.DODGE_SPEED
	var ahead := ceilf(spd / U.FPS) + 1.0
	var dist := maxf(0.0, spd * hero.dodge_timer - ahead)
	var dx := U.ldx(1.0, hero.dodge_direction)
	var dy := U.ldy(1.0, hero.dodge_direction)
	var way := 0.0
	while way + 6.0 <= dist and open(sim, hero.x + dx * (way + 6.0), hero.y + dy * (way + 6.0) - 6.0, 10.0) \
			and open(sim, hero.x + dx * (way + 6.0 + ahead), hero.y + dy * (way + 6.0 + ahead) - 6.0, 10.0):
		way += 6.0
	hero.x += dx * way
	hero.y += dy * way
	hero.slide_iframe = maxf(hero.slide_iframe, hero.dodge_timer)
	hero.dodge_timer = 0.0001
	sim.emit(tag("ab_cast", {"x": x, "y": y}))

## Frostbild: only one image stands; an older one breaks at once.
func _image(sim) -> void:
	var hero: Hero = sim.hero
	if not image.is_empty():
		_shatter(sim)
	image = add_picture({"look": "field", "x": hero.x, "y": hero.y, "r": 18.0, "k": 1.5, "core": true, "left": _cfg()["frost_s"], "worn": 0.0,
		"dmg": values(sim)["damage"], "dur": 1.0e9})
	sim.emit(tag("ab_cast", {"x": hero.x, "y": hero.y}))

## The image lures the normal enemies; who strikes at it wears it down. It breaks when it is worn or its time is over.
func _image_step(sim) -> void:
	if image.is_empty():
		return
	var H: Horde = sim.horde
	var C := _cfg()
	image["left"] -= U.DT
	H.lures.append(Vector3(image["x"], image["y"], C["frost_lure"]))
	var near := 0
	for e in around(H, image["x"], image["y"], C["frost_touch"]):
		if not boss(H, e):
			near += 1
	if near > 0:
		image["worn"] += U.DT
	if image["left"] <= 0.0 or image["worn"] >= C["frost_break"]:
		_shatter(sim)

## It bursts: everyone round it is struck, normal enemies freeze.
func _shatter(sim) -> void:
	var H: Horde = sim.horde
	var C := _cfg()
	var now: float = sim.time
	var I := image
	image = {}
	things.erase(I)
	for e in around(H, I["x"], I["y"], C["frost_r"]):
		if not hit(sim, e, I["dmg"] * C["frost_part"], U.pdir(I["x"], I["y"], H.x[e], H.y[e])) or H.hp[e] <= 0.0 or boss(H, e):
			continue
		if H.freeze_lock[e] <= now:
			freeze(H, e, C["frost_freeze_s"])
			H.freeze_lock[e] = now + C["frost_lock"]
	casts += 1
	sim.emit(tag("ab_burst", {"x": I["x"], "y": I["y"], "radius": C["frost_r"], "big": false, "dry": sim.map.is_dry(I["x"], I["y"])}))

## Dreigestirn: every roll leaves a star. Stars far from the new one fade; the third closes the triangle.
func _star(sim) -> void:
	if not tri.is_empty():
		return
	var hero: Hero = sim.hero
	var C := _cfg()
	var i := stars.size() - 1
	while i >= 0:
		if U.pdist(stars[i]["x"], stars[i]["y"], hero.x, hero.y) > C["stern_far"]:
			things.erase(stars[i])
			stars.remove_at(i)
		i -= 1
	stars.append(add_picture({"look": "shot", "x": hero.x, "y": hero.y, "h": 18.0, "s": 0.8, "lit": 0.7, "left": C["stern_s"], "dur": 1.0e9}))
	sim.emit(tag("ab_cast", {"x": hero.x, "y": hero.y}))
	if stars.size() < 3:
		return
	var a: Dictionary = stars[0]
	var b: Dictionary = stars[1]
	var c: Dictionary = stars[2]
	tri = {"a": Vector2(a["x"], a["y"]), "b": Vector2(b["x"], b["y"]), "c": Vector2(c["x"], c["y"]), "t": 0.0, "done": false,
		"dmg": values(sim)["damage"]}
	tri["pic"] = add_picture({"look": "links", "x": a["x"], "y": a["y"], "show": [tri["a"], tri["b"], tri["c"], tri["a"]], "lh": 6.0, "fade": 0.6, "dur": 1.0e9})
	for s in stars:
		things.erase(s)
	stars.clear()

## The stars wait for their time; a closed triangle strikes everything in it from above after a moment.
func _stars_step(sim) -> void:
	var i := stars.size() - 1
	while i >= 0:
		stars[i]["left"] -= U.DT
		if stars[i]["left"] <= 0.0:
			things.erase(stars[i])
			stars.remove_at(i)
		i -= 1
	if tri.is_empty():
		return
	var C := _cfg()
	var H: Horde = sim.horde
	tri["t"] += U.DT
	var wait: float = C["stern_wait"]
	tri["pic"]["fade"] = 0.6 + 1.4 * clampf(tri["t"] / wait, 0.0, 1.0)
	if not tri["done"] and tri["t"] >= wait:
		tri["done"] = true
		var A: Vector2 = tri["a"]
		var B: Vector2 = tri["b"]
		var Cc: Vector2 = tri["c"]
		var m := (A + B + Cc) / 3.0
		var rr: float = maxf(maxf(m.distance_to(A), m.distance_to(B)), m.distance_to(Cc)) + C["stern_rim"] + 20.0
		var rim0: float = C["stern_rim"]
		for e in around(H, m.x, m.y, rr):
			var p := Vector2(H.x[e], H.y[e])
			var rim := rim0 + H.body_r[e]
			if Geometry2D.point_is_inside_triangle(p, A, B, Cc) or _seg_d(p, A, B) <= rim or _seg_d(p, B, Cc) <= rim or _seg_d(p, Cc, A) <= rim:
				hit(sim, e, tri["dmg"] * C["stern_part"], U.pdir(m.x, m.y, p.x, p.y))
		casts += 1
		sim.emit(tag("ab_strike", {"x": m.x, "y": m.y, "radius": rr, "big": true}))
	if tri["t"] >= wait + 0.5:
		things.erase(tri["pic"])
		tri = {}

static func _seg_d(p: Vector2, a: Vector2, b: Vector2) -> float:
	return Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p)

## Glutrolle: the flames the roll left burn on for a moment and strike who stands in them.
func _trail_step(sim) -> void:
	var H: Horde = sim.horde
	var C := _cfg()
	var i := trail.size() - 1
	while i >= 0:
		var p: Dictionary = trail[i]
		p["left"] -= U.DT
		p["tick"] -= U.DT
		p["k"] = 1.2 * clampf(p["left"] / 0.4, 0.0, 1.0)
		if p["left"] <= 0.0:
			things.erase(p)
			trail.remove_at(i)
		elif p["tick"] <= 0.0:
			p["tick"] = C["glut_tick"]
			for e in around(H, p["x"], p["y"], C["glut_trail_r"]):
				_burn(sim, e, p["dmg"] * C["glut_trail_part"], p["dmg"])
		i -= 1

func _burn(sim, e: int, amount: float, D: float) -> void:
	var H: Horde = sim.horde
	var C := _cfg()
	if hit(sim, e, amount, dir) and H.hp[e] > 0.0:
		burn(H, e, frames(C["glut_burn_s"]), D * C["glut_burn_part"])

## A blow met the protection of her roll (spell_event_perfect_dodge). Riposte: her next weapon blow within some
## seconds is far stronger. Geisterschritt: the roll is ready again at once and she heals, once in half a second.
func perfect(sim) -> void:
	var hero: Hero = sim.hero
	var now: float = sim.time
	var C := _cfg()
	if el == 6:
		if now < dodge_t:
			return
		dodge_t = now + 0.5
		hero.dodge_cooldown = 0.0
		heal(sim, values(sim)["heal"])
		casts += 1
		sim.emit(tag("ab_ready", {"x": hero.x, "y": hero.y}))
		_ghost_choices(sim)
		return
	if el != -1:
		return
	if rip < now + C["rip_s"] - 0.5:
		flash = 0.35
		sim.emit(tag("ab_ready", {"x": hero.x, "y": hero.y}))
	rip = now + C["rip_s"]
	rip_hit = -1.0
	rip_k = C["rip_k"] + C["rip_k_lv"] * rank

## Geisterschritt after a perfect dodge: Konter (all she deals 30 % stronger for 2 s), Nachbild (an after-image
## lures the normal enemies for 2 s), Zeitriss (every normal enemy slowed hard for a second), Gegenschlag (a combo charge),
## Phantom (nothing hurts her for 1.5 s).
func _ghost_choices(sim) -> void:
	var hero: Hero = sim.hero
	var H: Horde = sim.horde
	if chose("counter"):
		sim.abilities.counter_until = sim.time + 2.0
	if chose("image"):
		if not decoy.is_empty():
			things.erase(decoy)
		decoy = add_picture({"look": "field", "x": hero.x, "y": hero.y, "r": 18.0, "k": 1.3, "core": true, "left": 2.0, "dur": 1.0e9})
	if chose("rift"):
		for i in H.count:
			if H.hp[i] > 0.0 and not boss(H, i):
				slow(H, i, 60.0, 0.3)
		sim.emit(tag("ab_nova", {"x": hero.x, "y": hero.y, "radius": 120.0, "big": false}))
	if chose("strike"):
		sim.heavy.add_charge(sim, 1)
	if chose("phantom"):
		hero.guard_time = maxf(hero.guard_time, 1.5)

## Geisterschritt over time: the after-image stands and lures, the second roll comes back.
func _ghost_step(sim) -> void:
	var hero: Hero = sim.hero
	if chose("double"):
		roll_t = maxf(0.0, roll_t - U.DT)
		if roll_t <= 0.0:
			roll_charge = 1
		if reset_pending and hero.dodge_timer <= 0.0:
			reset_pending = false
			hero.dodge_cooldown = 0.0
	if decoy.is_empty():
		return
	decoy["left"] -= U.DT
	decoy["k"] = 1.3 * clampf(decoy["left"] / 0.4, 0.0, 1.0)
	if decoy["left"] <= 0.0:
		things.erase(decoy)
		decoy = {}
	else:
		sim.horde.lures.append(Vector3(decoy["x"], decoy["y"], 250.0))

## Riposte: the weapon blow that comes first after the narrow roll; everyone this one blow strikes takes it.
func weapon_factor(sim) -> float:
	if el != -1 or rip <= 0.0:
		return 1.0
	var now: float = sim.time
	if now > rip or (rip_hit >= 0.0 and now > rip_hit + _cfg()["rip_window"]):
		rip = 0.0
		return 1.0
	if rip_hit < 0.0:
		rip_hit = now
		flash = 0.3
		casts += 1
		sim.emit(tag("ab_pierce", {"x": sim.hero.x, "y": sim.hero.y}))
	return rip_k

## Every step: what lies on the ground lives its time; while she rolls, the roll of her ability; when the roll is
## over, its end.
func step(sim) -> void:
	var hero: Hero = sim.hero
	var H: Horde = sim.horde
	var C := _cfg()
	var now: float = sim.time
	_trail_step(sim)
	_image_step(sim)
	_stars_step(sim)
	if el == 6:
		_ghost_step(sim)
	flash = maxf(0.0, flash - U.DT)
	land = maxf(0.0, land - U.DT)
	if rip > 0.0 and (now > rip or (rip_hit >= 0.0 and now > rip_hit + C["rip_window"])):
		rip = 0.0
	if el == 4:
		if _ball.is_empty():
			_ball = add_picture({"look": "", "x": hero.x, "y": hero.y, "r": 11.0, "h": 0.0, "k": 1.0, "spin": 0.0, "dur": 1.0e9})
		_ball["look"] = "rock" if on else ""
		_ball["x"] = hero.x
		_ball["y"] = hero.y
	if not on:
		return
	var v := values(sim)
	var D: float = v["damage"]
	var rolling := hero.dodge_timer > 0.0
	t += U.DT
	match el:
		0:      # Glutrolle: who the ball of fire rolls through catches fire; flames stay behind it
			for e in around(H, hero.x, hero.y, C["glut_r"]):
				var eid := H.ids[e]
				if struck.has(eid):
					continue
				struck[eid] = true
				_burn(sim, e, D * C["glut_part"], D)
			var gap: float = C["glut_gap"]
			while U.pdist(lx, ly, hero.x, hero.y) >= gap:
				var a := U.pdir(lx, ly, hero.x, hero.y)
				lx += U.ldx(gap, a)
				ly += U.ldy(gap, a)
				if trail.size() < 40:
					trail.append(add_picture({"look": "field", "x": lx, "y": ly, "r": C["glut_trail_r"], "k": 1.2, "core": true,
						"left": C["glut_trail_s"], "tick": C["glut_tick"] * 0.5, "dmg": D, "dur": 1.0e9}))
		3:      # Luftsprung: high over the enemies
			var p := clampf(1.0 - hero.dodge_timer / len_s, 0.0, 1.0)
			hero.jump_height = 4.0 * C["luft_h"] * p * (1.0 - p) if rolling else 0.0
		4:      # Felskugel: who the boulder meets is struck, thrown aside and staggers
			_ball["spin"] = float(_ball["spin"]) + U.DT * 14.0
			for e in around(H, hero.x, hero.y, C["fels_r"]):
				var eid := H.ids[e]
				if struck.has(eid):
					continue
				struck[eid] = true
				if not hit(sim, e, D * C["fels_part"], dir) or H.hp[e] <= 0.0 or boss(H, e):
					continue
				var side := 90.0 if U.adiff(U.pdir(x, y, H.x[e], H.y[e]), dir) >= 0.0 else -90.0
				H.hit_stun[e] = maxf(H.hit_stun[e], C["fels_stun"])
				H.knock_vx[e] = U.ldx(C["fels_push"], dir + side * 0.6)
				H.knock_vy[e] = U.ldy(C["fels_push"], dir + side * 0.6)
	if rolling:
		return
	on = false          # the roll is over
	match el:
		0, 4:
			if struck.size() > 0:
				casts += 1
		2:      # Kurzschluss: the way of the jump discharges into everyone who stands on it
			var T := seg(H, x, y, hero.x, hero.y, C["kurz_w"])
			for e in T:
				if hit(sim, e, D * C["kurz_part"], dir) and H.hp[e] > 0.0:
					shock(H, e, frames(C["kurz_shock"]))
			sim.emit(tag("ab_chain", {"x": x, "y": y, "points": PackedVector2Array([Vector2(hero.x, hero.y)]), "forks": [], "big": false}))
			if T.size() > 0:
				casts += 1
		3:      # Luftsprung: where she lands, a gust sweeps everyone away
			hero.jump_height = 0.0
			land = 0.4
			var T := around(H, hero.x, hero.y, C["luft_r"])
			for e in T:
				if not hit(sim, e, D * C["luft_part"], U.pdir(hero.x, hero.y, H.x[e], H.y[e])) or H.hp[e] <= 0.0 or boss(H, e):
					continue
				var a := U.pdir(hero.x, hero.y, H.x[e], H.y[e])
				H.knock_vx[e] = U.ldx(C["luft_push"], a)
				H.knock_vy[e] = U.ldy(C["luft_push"], a)
			sim.emit(tag("ab_land", {"x": hero.x, "y": hero.y, "radius": C["luft_r"]}))
			if T.size() > 0:
				casts += 1
