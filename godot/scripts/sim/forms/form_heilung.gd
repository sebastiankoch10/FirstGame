class_name FormHeilung
extends Form
## Form Heilung (passive; user 22.12.2026: the sixth passive form, no template): heals her from the first levels on.
## Without an element the Erneuerung (301): heals every second, three times as much after some seconds without a hit;
## its own choice ranks are those of the template (Ruhe, Kampfheilung, Ueberfluss, Partikelheilung, Zaehigkeit,
## Lebensquelle). Fire Phoenixfeder (750): part of a hit comes back over some seconds. Ice Eisherz (751): below 40 %
## life a large heal, once in twenty seconds. Lightning Herzschlag (752): every fifth attack of her weapon that lands
## heals. Wind Aufwind (753): every roll or jump heals. Earth Heilquelle (754): a spring rises under her now and then,
## standing in it heals. Light Lichtsamen (755): fallen enemies leave lights, picking one up heals. Darkness
## Seelenmahl (756): every enemy that dies near her gives a little life.
## The choice ranks of the versions: Kraeftige Heilung or Ueberfluss; Atempause or In der Not; Nachwirkung or Schutz.

const CALM := 4.0             # seconds without a hit (Atempause)
const NEED := 0.35            # below this share of her life (In der Not)
const PICK := 34.0            # a light is picked up within this
const LIGHTS_MAX := 10
const MOTE_HEAL := 0.12       # Partikelheilung: life per point of experience collected, at most MOTE_CAP a second
const MOTE_CAP := 3.0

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
var after_left := 0.0         # Nachwirkung
var after_rate := 0.0
var guard_t := 0.0            # Schutz
var cover := 0.0              # Ueberfluss: life held over full, takes hits first
var spring_t := 20.0          # Lebensquelle of the Erneuerung
var spring: Dictionary = {}
var seen_xp := 0.0
var mote_left := MOTE_CAP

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

## Every heal of this form goes here: the changes of the choice ranks, then her life. `echo`: the heal of
## Nachwirkung, which does not come again.
func mend(sim, amount: float, echo: bool = false) -> float:
	var hero: Hero = sim.hero
	var a := amount
	if chose("f_pheal"):
		a *= 1.3
	if chose("f_pcalm") and calm >= CALM:
		a *= 1.5
	if chose("f_pneed") and hero.hp < hero.max_hp * NEED:
		a *= 1.5
	var room := hero.max_hp - hero.hp
	var done := heal(sim, a)
	if (chose("f_pover") or chose("over")) and a > room:
		cover = minf(cover + a - room, hero.max_hp * (0.2 if chose("over") else 0.1))
	if not echo and chose("f_pafter") and done > 0.0:
		after_left += done / 3.0
		after_rate = after_left / 3.0
	if chose("f_pguard") and done >= 1.0:
		guard_t = 3.0
	return done

## Small heals become one a second (the picture and the sound of a heal come once, not every step).
func _gathered(_sim, amount: float) -> void:
	gather += amount

func step(sim) -> void:
	var hero: Hero = sim.hero
	calm += U.DT
	wait = maxf(0.0, wait - U.DT)
	guard_t = maxf(0.0, guard_t - U.DT)
	gather_t += U.DT
	if gather_t >= 1.0:
		gather_t -= 1.0
		if gather > 0.0:
			mend(sim, gather)
			gather = 0.0
	if after_left > 0.0:
		var part := minf(after_left, after_rate * U.DT)
		after_left -= part
		gather += part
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
		_:
			_renew(sim)
	run_things(sim, _move)

## Erneuerung: every second; three times as much when no hit came for a while.
func _renew(sim) -> void:
	var hero: Hero = sim.hero
	var v := values(sim)
	tick -= U.DT
	var after: float = 2.5 if chose("calm") else float(v["calm_seconds"])
	var amount: float = v["regen"]
	if chose("battle"):
		amount *= 1.5
	elif calm >= after:
		amount *= v["calm_factor"]
	if chose("tough") and hero.hp < hero.max_hp * 0.3:
		amount *= 2.0
	if tick <= 0.0:
		tick += 1.0
		mend(sim, amount)
	if chose("motes"):                    # Partikelheilung: what she collects heals a little
		mote_left = minf(MOTE_CAP, mote_left + MOTE_CAP * U.DT)
		var xp: float = sim.progress.xp_earned
		var got := clampf((xp - seen_xp) * MOTE_HEAL, 0.0, mote_left)
		if got > 0.0:
			mote_left -= got
			_gathered(sim, got)
		seen_xp = xp
	if chose("spring"):                   # Lebensquelle: every 20 s a spring for 4 s
		spring_t -= U.DT
		if spring_t <= 0.0:
			spring_t = 20.0
			_rise(sim, hero.x, hero.y, 56.0, 4.0, maxf(3.0, float(v["regen"]) * 4.0))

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
		mend(sim, hero.max_hp * float(v["part"]))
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
			mend(sim, v["heal"])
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
	mend(sim, v["heal"])

func _spring_step(sim) -> void:
	var v := values(sim)
	if wait <= 0.0:
		wait = v["every"]
		_rise(sim, sim.hero.x, sim.hero.y, v["radius"], v["dur"], v["heal"])
		casts += 1

## A spring at (x, y): standing in it heals `rate` a second.
func _rise(sim, x: float, y: float, r: float, dur: float, rate: float) -> void:
	spring = add_thing({"look": "field", "x": x, "y": y, "r": r, "k": 0.0, "dur": dur, "rate": rate, "spring": true})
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
			mend(sim, t["heal"])
			t["dur"] = 0.0

func _lights(_sim) -> void:
	pass                                   # the lights live as things (_move); fallen() sets them down

## An enemy has fallen at (x, y).
func fallen(sim, x: float, y: float) -> void:
	if el == 5:
		var v := values(sim)
		fallen_n += 1
		if fallen_n >= int(v["every"]):
			fallen_n = 0
			var lights := things.filter(func(t: Dictionary) -> bool: return t.get("light", false))
			if lights.size() >= LIGHTS_MAX:
				things.erase(lights[0])
			add_thing({"look": "field", "x": x, "y": y, "r": 9.0, "k": 0.0, "dur": v["dur"], "heal": v["heal"], "light": true})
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

## Ueberfluss: what is held over full takes a hit first.
func absorb(sim, amount: float) -> float:
	if cover <= 0.0 or amount <= 0.0:
		return amount
	var take := minf(cover, amount)
	cover -= take
	sim.emit(tag("ab_shield_hit", {"x": sim.hero.x, "y": sim.hero.y, "amount": take, "left": cover}))
	return amount - take

func after_hit(sim) -> void:
	var lost: float = sim.hero.last_taken
	if lost <= 0.0:
		return
	calm = 0.0
	if el == 0:                            # Phoenixfeder: part of what the hit took comes back
		var v := values(sim)
		coming += lost * float(v["share"])
		coming_rate = coming / float(v["over"])

func taken_factor(_sim) -> float:
	return 0.88 if guard_t > 0.0 else 1.0
