class_name FormHeilung
extends Form
## Form Heilung (passive; user 22.12.2026: the sixth passive form, no template): heals her from the first levels on.
## Without an element the Erneuerung (301): heals every second, three times as much after some seconds without a hit.
## Fire Phoenixfeder (750): part of a hit comes back over some seconds. Ice Eisherz (751): below 40 %
## life a large heal, once in twenty seconds. Lightning Herzschlag (752): every fifth attack of her weapon that lands
## heals. Wind Aufwind (753): every roll or jump heals. Earth Heilquelle (754): a spring rises under her now and then,
## standing in it heals. Light Lichtsamen (755): fallen enemies leave lights, picking one up heals. Darkness
## Seelenmahl (756): every enemy that dies near her gives a little life.

const PICK := 34.0            # a light is picked up within this
const LIGHTS_MAX := 10
const BOSS_LIGHT_S := 3.0     # Lichtsamen: a boss that fights her loses a light this often,
const BOSS_LIGHT_R := 60.0    # so far from its body
const BOSS_NEAR := 170.0      # Seelenmahl: so near to a boss she drinks
const BOSS_SIPS := 2.0        # souls a second it is worth
const BOSS_REACH := 700.0

var calm := 99.0
var tick := 1.0               # Erneuerung: seconds to the next heal
var coming := 0.0             # Phoenixfeder: life still to come back, and how fast
var coming_rate := 0.0
var wait := 0.0               # Eisherz, Aufwind, Heilquelle: seconds until it can again
var gather := 0.0             # small heals gathered to one a second
var gather_t := 0.0
var strikes := 0              # Herzschlag: attacks that landed
var seen_hits := 0
var hit_gap := 0.0
var fallen_n := 0             # Lichtsamen: fallen enemies since the last light
var souls_left := 99.0        # Seelenmahl: how many more may give life now (never more than cap)
var was_motion := 0
var boss_t := 0.0             # Lichtsamen: seconds to the next light of a boss
var lights_n := 0

func rows(power: float, a: int, b: int) -> Array:
	var va := values_at(power, a)
	var vb := values_at(power, b)
	match el:
		0:
			return [["Zurueck von einem Treffer", "%d %%" % roundi(va["share"] * 100.0), "%d %%" % roundi(vb["share"] * 100.0)], ["Ueber", secs(va["over"]), secs(vb["over"])], ["Kommt zurueck", "nach dem Treffer", "nach dem Treffer"]]
		1:
			return [["Heilung unter 40 %", "%d %%" % roundi(va["part"] * 100.0), "%d %%" % roundi(vb["part"] * 100.0)], ["Hoechstens alle", secs(va["every"]), secs(vb["every"])], ["Wirkt", "sofort", "sofort"]]
		2:
			return [["Heilung", _one(va["heal"]), _one(vb["heal"])], ["Angriffe dafuer", fmt(va["every"]), fmt(vb["every"])], ["Zaehlt", "Treffer der Waffe", "Treffer der Waffe"]]
		3:
			return [["Heilung", _one(va["heal"]), _one(vb["heal"])], ["Hoechstens alle", secs(va["every"]), secs(vb["every"])], ["Ausloeser", "Rolle, Sprung", "Rolle, Sprung"]]
		4:
			return [["Heilung je Sekunde", _one(va["heal"]), _one(vb["heal"])], ["Quelle alle", secs(va["every"]), secs(vb["every"])], ["Quelle bleibt", secs(va["dur"]), secs(vb["dur"])]]
		5:
			return [["Heilung je Licht", _one(va["heal"]), _one(vb["heal"])], ["Licht je Gefallene", fmt(va["every"]), fmt(vb["every"])], ["Licht bleibt", secs(va["dur"]), secs(vb["dur"])]]
		6:
			return [["Heilung je Seele", _one(va["heal"]), _one(vb["heal"])], ["Seelen je Sekunde", fmt(va["cap"]), fmt(vb["cap"])], ["Naehe", fmt(va["radius"]), fmt(vb["radius"])]]
	return [["Heilung je Sekunde", _one(va["regen"]), _one(vb["regen"])], ["Ohne Treffer dreifach", _one(va["regen"] * va["calm_factor"]), _one(vb["regen"] * vb["calm_factor"])], ["Ruhe dafuer", secs(va["calm_seconds"]), secs(vb["calm_seconds"])]]

static func _one(v: float) -> String:
	return "%.1f" % v

# ---------------------------------------------------------------- the heal itself

## Small heals become one a second (the picture and the sound of a heal come once, not every step).
func _gathered(_sim, amount: float) -> void:
	gather += amount

func step(sim) -> void:
	calm += U.DT
	wait = maxf(0.0, wait - U.DT)
	gather_t += U.DT
	if gather_t >= 1.0:
		gather_t -= 1.0
		if gather > 0.0:
			heal(sim, gather)
			gather = 0.0
	match el:
		0:
			_phoenix(sim)
		1:
			_ice(sim)
		2:
			_heartbeat(sim)
		3:
			_updraft(sim)
		4:
			_spring_step(sim)
		5:
			_lights(sim)
		6:
			souls_left = minf(float(values(sim)["cap"]), souls_left + float(values(sim)["cap"]) * U.DT)
			if near_boss(sim, BOSS_NEAR) >= 0 and sim.hero.hp < sim.hero.max_hp:
				_gathered(sim, float(values(sim)["heal"]) * BOSS_SIPS * U.DT)
		_:
			_renew(sim)
	run_things(sim, _move)

## Erneuerung: every second; three times as much when no hit came for a while.
func _renew(sim) -> void:
	var v := values(sim)
	tick -= U.DT
	if tick <= 0.0:
		tick += 1.0
		heal(sim, v["regen"] * (v["calm_factor"] if calm >= float(v["calm_seconds"]) else 1.0))

## Once more right now (Ausweichen, Vergeltung): a heal of its kind at once.
func act(sim) -> void:
	var v := values(sim)
	var a := 0.0
	match el:
		0:
			a = maxf(coming, sim.hero.max_hp * float(v["share"]) * 0.08)
			coming = 0.0
		1:
			a = sim.hero.max_hp * float(v["part"]) * 0.12
		2, 3, 5:
			a = v["heal"]
		4:
			a = v["heal"] * 2.0
		6:
			a = v["heal"] * 3.0
		_:
			a = v["regen"] * v["calm_factor"]
	casts += 1
	heal(sim, a)

func _phoenix(sim) -> void:
	if coming > 0.0:
		var part := minf(coming, coming_rate * U.DT)
		coming -= part
		_gathered(sim, part)

func _ice(sim) -> void:
	var hero: Hero = sim.hero
	var v := values(sim)
	if wait <= 0.0 and hero.hp > 0.0 and hero.hp < hero.max_hp * float(v["below"]):
		wait = v["every"]
		heal(sim, hero.max_hp * float(v["part"]))
		sim.emit(tag("ab_burst", {"x": hero.x, "y": hero.y, "radius": 46.0, "big": false, "dry": sim.map.is_dry(hero.x, hero.y)}))

## Herzschlag: every fifth attack of her weapon that lands (all who are struck in one swing count once).
func _heartbeat(sim) -> void:
	hit_gap = maxf(0.0, hit_gap - U.DT)
	var hits: int = sim.weapon_hits
	if hits > seen_hits and hit_gap <= 0.0:
		var v := values(sim)
		hit_gap = 0.15
		strikes += 1
		if strikes >= int(v["every"]):
			strikes = 0
			heal(sim, v["heal"])
	seen_hits = hits

## Aufwind: a jump heals (the roll comes through roll()).
func _updraft(sim) -> void:
	var motion: int = sim.hero.motion
	if motion == Hero.RISING and was_motion != Hero.RISING:
		_gust(sim)
	was_motion = motion

func roll(sim) -> void:
	if el == 3:
		_gust(sim)

func _gust(sim) -> void:
	if wait > 0.0:
		return
	var v := values(sim)
	wait = v["every"]
	heal(sim, v["heal"])

func _spring_step(sim) -> void:
	var v := values(sim)
	if wait <= 0.0:
		wait = v["every"]
		_rise(sim, sim.hero.x, sim.hero.y, v["radius"], v["dur"], v["heal"])
		casts += 1

## A spring at (x, y): standing in it heals `rate` a second.
func _rise(sim, x: float, y: float, r: float, dur: float, rate: float) -> void:
	add_thing({"look": "field", "x": x, "y": y, "r": r, "k": 0.0, "dur": dur, "rate": rate, "spring": true})
	sim.emit(tag("ab_land", {"x": x, "y": y, "radius": r}))

func _move(sim, t: Dictionary) -> void:
	var hero: Hero = sim.hero
	var left: float = t["dur"] - t["age"]
	t["k"] = minf(1.0, minf(t["age"] * 4.0, left * 2.0))
	if t.get("spring", false):
		if U.pdist(hero.x, hero.y, t["x"], t["y"]) <= t["r"]:
			_gathered(sim, float(t["rate"]) * U.DT)
	elif t.get("light", false):
		if U.pdist(hero.x, hero.y, t["x"], t["y"]) <= PICK and hero.hp < hero.max_hp:
			heal(sim, t["heal"])
			t["dur"] = 0.0

## The lights live as things (_move); fallen() sets them down, and in the fight a boss loses one now and then.
func _lights(sim) -> void:
	var b := near_boss(sim, BOSS_REACH)
	if b < 0:
		boss_t = BOSS_LIGHT_S
		return
	boss_t -= U.DT
	if boss_t > 0.0:
		return
	boss_t = BOSS_LIGHT_S
	lights_n += 1
	var H: Horde = sim.horde
	for k in 8:                            # on open ground round the boss
		var a := hh(lights_n, 31 + k) * 360.0
		var p := Vector2(H.x[b] + U.ldx(BOSS_LIGHT_R + H.body_r[b], a), H.y[b] + U.ldy(BOSS_LIGHT_R + H.body_r[b], a))
		if open(sim, p.x, p.y - 6.0, 8.0):
			_light(sim, p.x, p.y)
			return

func _light(sim, x: float, y: float) -> void:
	var v := values(sim)
	var lights := things.filter(func(t: Dictionary) -> bool: return t.get("light", false))
	if lights.size() >= LIGHTS_MAX:
		things.erase(lights[0])
	add_thing({"look": "field", "x": x, "y": y, "r": 9.0, "k": 0.0, "dur": v["dur"], "heal": v["heal"], "light": true})

## An enemy has fallen at (x, y).
func fallen(sim, x: float, y: float) -> void:
	if el == 5:
		var v := values(sim)
		fallen_n += 1
		if fallen_n >= int(v["every"]):
			fallen_n = 0
			_light(sim, x, y)
	elif el == 6:
		var v := values(sim)
		souls_left = minf(souls_left, float(v["cap"]))
		if souls_left < 1.0:
			return
		var hero: Hero = sim.hero
		if U.pdist(x, y, hero.x, hero.y) <= float(v["radius"]) and hero.hp < hero.max_hp:
			souls_left -= 1.0
			_gathered(sim, v["heal"])

# ---------------------------------------------------------------- hits on her

func after_hit(sim) -> void:
	var lost: float = sim.hero.last_taken
	if lost <= 0.0:
		return
	calm = 0.0
	if el == 0:                            # Phoenixfeder: part of what the hit took comes back
		var v := values(sim)
		coming += lost * float(v["share"])
		coming_rate = coming / float(v["over"])
