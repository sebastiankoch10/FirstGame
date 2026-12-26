class_name Unleashed
extends RefCounted
## What makes the boss of a Zwischenlevel (Interlude) entfesselt (user 26.12.2026, Boss-Design E7). It is to be the Erzrivale:
## the same enemy in every Zwischenlevel, with one attack more each time (the attacks of a row in Campaign.INTERS); until the
## user has chosen what he looks like, any boss of Bosses.DEFS stands in for him with its own script. The attacks here belong
## to the Zwischenlevel, not to that boss (user: "generelle Sachen ... bei jedem Boss gleich"); their picture is one for all, in
## the colours of the world (picture_realm.gd). All of them are made of the shared blocks (Hazards) on the clock of the boss.
## - It stands there and does nothing until she strikes it.
## - Herzschlag: waves run through the ground in rhythm; by turns the ground near it and the ground far off is safe.
## - Sternensturz: three falls follow her; one that she lures onto a Siegelstein breaks it, and the boss lies helpless.
## - Weltenrad: beams turn round the middle of the place like the hands of a clock, and back; she runs in the gap.
## - From half its life the place shrinks: outside she wades and loses life, a dry middle always stays. From then on
##   the boss goes on with its own script while the place strikes: two tasks at once.
## - It gets up once more. Beaten the second time it does not die: it turns away, leaves its loot and goes.
## The state stands in b["free"]; Bosses asks here wherever an unleashed boss differs from any other.

const LIFE := 1.5                 # of what the same boss has in minute 30 (click 26.12.2026)
const DAMAGE := 1.25              # likewise
const RISE := 0.20                # of its life when it gets up again
const RAGE := 420.0               # seconds of the fight until its Vernichtungsangriff
const SLOT := 5                   # it counts as the boss of minute 30: all nine abilities, that strength
const MINUTE := 1800.0

const ROW := ["star", "beat", "wheel"]
const NAMES := {"star": "Sternensturz", "beat": "Herzschlag", "wheel": "Weltenrad"}
const REACH := 270.0              # so near she must come before her strikes and spells turn to the sleeper
const FIRST := 6.0                # seconds after it woke until the place strikes
const GAP := [9.0, 7.0, 5.0]      # between two attacks of the place: the first half, the second half, once it rose again
const OVERLAP := 0.5              # in the second half the boss goes on after this share of an attack of the place

const BEAT := {"n": [6, 8], "gap": [1.25, 1.1], "first": 1.6, "near": 230.0, "lead": 1.15, "active": 0.22, "dmg": 17.0}
const STAR := {"n": 3, "gap": 1.65, "r": 120.0, "warn": 1.6, "lock": 0.6, "active": 0.3, "dmg": 28.0, "push": 80.0,
	"stones": 3, "away": 260.0, "stone_r": 26.0, "stun": 5.0}
const WHEEL := {"arms": [3, 4], "turn": 150.0, "time": [4.6, 4.2], "warn": 1.7, "rest": 1.0, "width": 58.0, "dmg": 17.0}
const HALF := 0.5                 # at this share of its life the place begins to shrink
const SHRINK := 8.0               # seconds it takes
const DRY := [380.0, 320.0]       # what stays of it: after half its life, once it rose again
const EDGE_PACE := 0.45           # her pace outside
const EDGE_GRACE := 0.4           # seconds outside before it takes life
const EDGE_TICK := 0.5
const EDGE_SHARE := 0.03          # of her life every EDGE_TICK
const RISE_TIME := 3.2            # it gets up: nothing hurts it so long
const LEAVES := 3.6               # seconds it takes to go
const LEAVE_PACE := 1.1           # units a step while it walks away
const BODY_IN := 150.0            # it keeps this far from the rim

static func _fresh(sim) -> Dictionary:
	var d: Dictionary = sim.map.data.get("free", {})
	var c := Vector2(d["c"][0], d["c"][1]) if d.has("c") else Vector2(sim.map.boss)
	var r := float(d.get("r", 640.0))
	return {"c": c, "r": r, "full": r, "from": r, "to": r, "t": SHRINK, "sunk": false, "risen": false, "rise_t": 0.0, "awake": false, "act": "",
		"row": ROW, "age": 0.0, "len": 0.0, "wait": FIRST, "n": 0, "hold": 0.0, "stones": [], "todo": 0, "next": 0.0, "stun": 0.0, "out": 0.0, "tick": 0.0,
		"beats": []}

## The boss of the place: asleep, as strong as in minute 30 times LIFE and DAMAGE. called: its name as an unleashed one.
static func make(sim, key: String, called: String = "", attacks: Array = ROW) -> Dictionary:
	var B: Bosses = sim.bosses
	var b := B.spawn(sim, load(Bosses.DEFS[key]).new(), SLOT, sim.map.boss, MINUTE)
	var i: int = sim.horde.index_of(b["hid"])
	sim.horde.max_hp[i] *= LIFE
	sim.horde.hp[i] = sim.horde.max_hp[i]
	sim.horde.hp_trail[i] = sim.horde.hp[i]
	b["scaling"]["damage"] *= DAMAGE
	b["home"] = Vector2(b["x"], b["y"])
	if called != "" and b["name"] != "":          # the one without a name keeps none (Story)
		b["name"] = called
	b["attacks"] = attacks
	_sleep(sim, b)
	B.banner.clear()                              # it says its name when it wakes
	sim.events = sim.events.filter(func(e): return e["t"] != "boss_spawn")
	return b

static func _sleep(sim, b: Dictionary) -> void:
	b["free"] = _fresh(sim)
	b["free"]["row"] = b["attacks"]
	b["x"] = b["home"].x
	b["y"] = b["home"].y
	b["phase"] = 2
	for k in ["ons_at", "ons_n", "ons_p", "catch"]:
		b.erase(k)
	for k in ["fade", "lift"]:
		b[k] = 0.0
	sim.hero.drag = 1.0
	sim.horde.resting = b["hid"]

## A lost life: everything from the beginning, she at the way in, it asleep in the middle.
static func again(sim, b: Dictionary) -> void:
	_sleep(sim, b)
	sim.hero.x = sim.map.start.x
	sim.hero.y = sim.map.start.y

## True while it sleeps. The first blow wakes it.
static func asleep(sim, b: Dictionary, i: int) -> bool:
	var F: Dictionary = b["free"]
	if F["awake"]:
		return false
	b["clock"] += U.DT
	sim.horde.resting = b["hid"] if U.pdist(sim.hero.x, sim.hero.y, b["x"], b["y"]) > REACH else -1
	if sim.horde.hp[i] >= sim.horde.max_hp[i] - 0.01:
		return true
	F["awake"] = true
	sim.horde.resting = -1
	sim.bosses.state(b, "intro", (b["def"] as BossDef).intro)
	sim.bosses._say(b, b["name"], true)
	sim.emit({"t": "boss_spawn", "key": b["key"], "name": b["name"], "x": b["x"], "y": b["y"], "main": true, "hid": b["hid"]})
	return false

static func is_awake(b: Dictionary) -> bool:
	return not b.has("free") or b["free"]["awake"]

## It fell the first time: it gets up again with a part of its life, and the place shrinks once more.
static func rises(sim, b: Dictionary, i: int) -> bool:
	var F: Dictionary = b["free"]
	if F["risen"]:
		return false
	F["risen"] = true
	F["rise_t"] = RISE_TIME
	sim.horde.hp[i] = sim.horde.max_hp[i] * RISE
	sim.horde.hp_trail[i] = sim.horde.hp[i]
	_end_act(sim, b)
	sim.bosses.let_go(sim, b)
	b["cage"] = null
	b["cast"] = ""
	b["cut"] = -1.0
	b["air"] = false
	b["phase"] = 4
	b["idx"] = 0
	b["cycle"] = 0
	b["catch"] = {}
	b["fade"] = 0.0
	F["stun"] = 0.0
	F["wait"] = GAP[2] * 0.5
	sim.bosses.state(b, "transition", RISE_TIME)
	sim.bosses._say(b, "ES STEHT WIEDER AUF", true)
	_shrink_to(F, DRY[1])
	sim.emit({"t": "realm_rise", "hid": b["hid"], "x": b["x"], "y": b["y"]})
	return true

## Nothing hurts it while it gets up.
static func shielded(b: Dictionary) -> bool:
	return b.has("free") and float(b["free"]["rise_t"]) > 0.0

## Its own phase: it never has the quiet first one, and once it rose the last.
static func phase(b: Dictionary, own: int) -> int:
	return 4 if b["free"]["risen"] else maxi(2, own)

## The place has the word: the boss begins nothing of its own, nor does the common onslaught.
static func busy(b: Dictionary) -> bool:
	return b["free"]["act"] != "" or float(b["free"]["stun"]) > 0.0

static func holds(b: Dictionary) -> bool:
	return float(b["free"]["hold"]) > 0.0 or float(b["free"]["stun"]) > 0.0

## It stands still: helpless, or the waves run out from under it.
static func still(b: Dictionary) -> bool:
	return float(b["free"]["stun"]) > 0.0 or b["free"]["act"] == "beat"

## It stays on the dry middle.
static func keep(b: Dictionary) -> void:
	var F: Dictionary = b["free"]
	var c: Vector2 = F["c"]
	var lim := maxf(60.0, float(F["r"]) - BODY_IN)
	var v := Vector2(b["x"], b["y"]) - c
	if v.length() > lim:
		v = v.normalized() * lim
		b["x"] = c.x + v.x
		b["y"] = c.y + v.y

# ---------------------------------------------------------------- one step

static func step(sim, b: Dictionary) -> void:
	var F: Dictionary = b["free"]
	var dt := U.DT
	F["rise_t"] = maxf(0.0, float(F["rise_t"]) - dt)
	F["hold"] = maxf(0.0, float(F["hold"]) - dt)
	F["stun"] = maxf(0.0, float(F["stun"]) - dt)
	_shrinks(sim, b, F)
	_edge(sim, F)
	if b["enraged"]:
		_end_act(sim, b)
		return
	if F["act"] != "":
		F["age"] += dt
		if F["act"] == "star":
			_stars(sim, b, F)
		if F["act"] != "" and float(F["age"]) >= float(F["len"]):
			_end_act(sim, b)
			F["wait"] = GAP[2 if F["risen"] else (1 if F["sunk"] else 0)]
		return
	if b["state"] in ["intro", "transition", "enrage"] or b["air"] or float(F["stun"]) > 0.0:
		return
	F["wait"] = float(F["wait"]) - dt
	if float(F["wait"]) <= 0.0 and b["state"] == "recovery" and (b.get("catch", {}) as Dictionary).is_empty():
		begin(sim, b, F["row"][int(F["n"]) % (F["row"] as Array).size()])
		F["n"] = int(F["n"]) + 1

static func _late(F: Dictionary) -> int:
	return 1 if F["sunk"] else 0

## One attack of the place begins (tests and films ask for one by name).
static func begin(sim, b: Dictionary, what: String) -> void:
	var F: Dictionary = b["free"]
	F["act"] = what
	F["age"] = 0.0
	match what:
		"beat":
			F["len"] = _beat(sim, b, F)
		"star":
			F["len"] = float(STAR["gap"]) * (int(STAR["n"]) - 1) + float(STAR["warn"]) + 0.5
			F["todo"] = STAR["n"]
			F["next"] = 0.0
			F["stones"] = _stones(sim, b, F)
		"wheel":
			F["len"] = _wheel(sim, b, F)
	F["hold"] = float(F["len"]) * (OVERLAP if F["sunk"] else 1.0)
	sim.bosses._say(b, NAMES[what], false)
	sim.emit({"t": "realm_act", "what": what, "hid": b["hid"], "x": b["x"], "y": b["y"], "cx": F["c"].x, "cy": F["c"].y, "len": F["len"]})

static func _end_act(sim, b: Dictionary) -> void:
	var F: Dictionary = b["free"]
	F["act"] = ""
	F["hold"] = 0.0
	F["todo"] = 0
	F["stones"] = []
	F["beats"] = []

## Herzschlag: by turns the ground near it and all ground beyond; the first beat strikes where she stands.
static func _beat(sim, b: Dictionary, F: Dictionary) -> float:
	var k := _late(F)
	var n: int = BEAT["n"][k]
	var gap: float = BEAT["gap"][k]
	var near := minf(BEAT["near"], float(F["r"]) * 0.6)
	var o := Vector2(b["x"], float(b["y"]) - Hazards.FEET)
	var hero: Hero = sim.hero
	var close := o.distance_to(Vector2(hero.x, hero.y - Hazards.FEET)) < near
	var d := BossDef.dmg(b, BEAT["dmg"])
	var far := float(F["full"]) * 2.0
	var beats: Array = []
	for i in n:
		var w: float = float(BEAT["first"]) + i * gap
		var more := {"lead": minf(w, BEAT["lead"]), "plan": true, "hit_once": true, "beat": i}
		if (i % 2 == 0) == close:
			sim.hazards.circle(b["hid"], "realm_beat", o.x, o.y, near, w, BEAT["active"], d, NAMES["beat"], more)
		else:
			sim.hazards.ring(b["hid"], "realm_beat", o.x, o.y, far, near, w, BEAT["active"], d, NAMES["beat"], more)
		beats.append(float(b["clock"]) + w)
	F["beats"] = beats                             # the clock of the boss at every beat: the world pulses with it
	return float(BEAT["first"]) + (n - 1) * gap + 0.45

## Weltenrad: beams from the middle turn one way, rest, and turn back; she begins in the middle of a gap.
static func _wheel(sim, b: Dictionary, F: Dictionary) -> float:
	var k := _late(F)
	var arms: int = WHEEL["arms"][k]
	var time: float = WHEEL["time"][k]
	var c := (F["c"] as Vector2) - Vector2(0, Hazards.FEET)
	var hero: Hero = sim.hero
	var way := 1.0 if int(F["n"]) % 2 == 0 else -1.0
	var a0 := U.pdir(c.x, c.y, hero.x, hero.y - Hazards.FEET) + 180.0 / arms
	var d := BossDef.dmg(b, WHEEL["dmg"])
	var long := float(F["full"]) + 60.0
	for back in 2:
		var w: float = float(WHEEL["warn"]) + back * (time + float(WHEEL["rest"]))
		for i in arms:
			var from := a0 + i * 360.0 / arms + (way * float(WHEEL["turn"]) if back == 1 else 0.0)
			var h: Dictionary = sim.hazards.line(b["hid"], "realm_wheel", c.x, c.y, c.x + U.ldx(long, from), c.y + U.ldy(long, from), WHEEL["width"], w, time, d,
				NAMES["wheel"], {"hit_once": true, "plan": true, "lead": WHEEL["warn"] if back == 0 else WHEEL["rest"]})
			Hazards.sweep(h, from, from + (way if back == 0 else -way) * float(WHEEL["turn"]))
	return float(WHEEL["warn"]) + 2.0 * time + float(WHEEL["rest"]) + 0.2

## The Siegelsteine of a Sternensturz: round the middle of the dry place, none under the boss.
static func _stones(sim, b: Dictionary, F: Dictionary) -> Array:
	var c: Vector2 = F["c"]
	var far := minf(STAR["away"], float(F["r"]) * 0.68)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(sim.run_seed) * 15485863 + int(b["hid"]) * 6101 + int(F["n"]) * 257
	var turn := rng.randf() * 360.0
	var out: Array = []
	for i in int(STAR["stones"]):
		var a := turn + i * 360.0 / int(STAR["stones"])
		out.append(Vector2(c.x + U.ldx(far, a), c.y + U.ldy(far, a)))
	return out

static func _stars(sim, b: Dictionary, F: Dictionary) -> void:
	if int(F["todo"]) > 0 and float(F["age"]) >= float(F["next"]):
		F["todo"] = int(F["todo"]) - 1
		F["next"] = float(F["next"]) + float(STAR["gap"])
		sim.hazards.mark(b["hid"], "realm_star", sim.hero, STAR["r"], STAR["warn"], STAR["lock"], STAR["active"], BossDef.dmg(b, STAR["dmg"]), NAMES["star"],
			{"push": STAR["push"], "lead": STAR["warn"]})
	for z in sim.hazards.list:
		if z["kind"] != "realm_star" or not z["activated"] or z.has("felt") or int(z["owner"]) != int(b["hid"]):
			continue
		z["felt"] = true
		for s: Vector2 in F["stones"]:
			if U.pdist(z["x"], z["y"], s.x, s.y - Hazards.FEET) <= float(z["r"]) + float(STAR["stone_r"]):
				_breaks(sim, b, F, s)
				return

## A star fell onto a Siegelstein: its light strikes the boss down, everything else ends.
static func _breaks(sim, b: Dictionary, F: Dictionary, s: Vector2) -> void:
	_end_act(sim, b)
	F["stun"] = STAR["stun"]
	F["wait"] = float(STAR["stun"]) + GAP[2 if F["risen"] else _late(F)] * 0.5
	sim.bosses.let_go(sim, b)
	b["cast"] = ""
	b["cut"] = -1.0
	sim.bosses.state(b, "recovery", STAR["stun"])
	sim.bosses._say(b, "WEHRLOS", true)
	sim.emit({"t": "realm_break", "hid": b["hid"], "x": s.x, "y": s.y, "tx": b["x"], "ty": b["y"]})

# ---------------------------------------------------------------- the place shrinks

static func _shrink_to(F: Dictionary, r: float) -> void:
	F["from"] = F["r"]
	F["to"] = minf(float(F["r"]), r)
	F["t"] = 0.0
	F["sunk"] = true

static func _shrinks(sim, b: Dictionary, F: Dictionary) -> void:
	var i: int = sim.horde.index_of(b["hid"])
	if not F["sunk"] and i >= 0 and sim.horde.hp[i] <= sim.horde.max_hp[i] * HALF:
		_shrink_to(F, DRY[0])
		sim.bosses._say(b, String(sim.map.data.get("free", {}).get("sinks", "Der Grund bricht weg")), true)
		sim.emit({"t": "realm_sinks", "hid": b["hid"], "x": F["c"].x, "y": F["c"].y, "r": F["to"]})
	if float(F["t"]) < SHRINK:
		F["t"] = minf(SHRINK, float(F["t"]) + U.DT)
		F["r"] = lerpf(F["from"], F["to"], smoothstep(0.0, 1.0, float(F["t"]) / SHRINK))

## Outside the dry place she wades and loses life, a little at a time: never all of it at once.
static func _edge(sim, F: Dictionary) -> void:
	var hero: Hero = sim.hero
	var out: bool = F["sunk"] and U.pdist(hero.x, hero.y, F["c"].x, F["c"].y) > float(F["r"])
	hero.drag = EDGE_PACE if out else 1.0
	F["out"] = float(F["out"]) + U.DT if out else 0.0
	F["tick"] = maxf(0.0, float(F["tick"]) - U.DT)
	if float(F["out"]) < EDGE_GRACE or float(F["tick"]) > 0.0:
		return
	F["tick"] = EDGE_TICK
	hero.receive(sim, maxf(1.0, hero.max_hp * EDGE_SHARE), 0.0, hero.x, hero.y, String(sim.map.data.get("free", {}).get("edge", "Der Abgrund")), true)

# ---------------------------------------------------------------- its end

## Beaten the second time: it does not die, it turns its back on her (user: "dann stirbt er auch nicht, dann geht der einfach").
static func leaves(sim, b: Dictionary, at: Vector2) -> void:
	_end_act(sim, b)
	b["free"]["stun"] = 0.0
	sim.bosses.banner.clear()
	sim.hero.drag = 1.0
	b["state"] = "recovery"
	b["air"] = false
	var a := U.pdir(sim.hero.x, sim.hero.y, b["x"], b["y"]) if U.pdist(sim.hero.x, sim.hero.y, b["x"], b["y"]) > 1.0 else 90.0
	b["dir"] = a
	b["facing"] = -1.0 if U.ldx(1.0, a) < 0.0 else 1.0
	reward(sim, at)
	sim.emit({"t": "realm_leaves", "hid": b["hid"], "x": b["x"], "y": b["y"], "lx": at.x, "ly": at.y})

## It walks away and is gone in its light (BossView dissolves it).
static func goes(sim, b: Dictionary, i: int) -> void:
	b["clock"] += U.DT
	b["walk"] = float(b["death_t"]) > 0.7                 # first it stands and looks at her
	if b["walk"]:
		b["x"] += U.ldx(LEAVE_PACE, b["dir"])
		b["y"] += U.ldy(LEAVE_PACE, b["dir"])
		sim.horde.x[i] = b["x"]
		sim.horde.y[i] = b["y"]

## What it leaves instead of chest and rune (nothing to choose, user 26.12.2026): one legendary piece for certain.
static func reward(sim, at: Vector2) -> void:
	var g: Gear = sim.gear
	g.drop(at.x, at.y, g.generate(g.random_slot(), 3, g.item_level(sim)), sim)

# ---------------------------------------------------------------- the bot

## Where the bot goes in a Sternensturz: to the nearest Siegelstein, out of the circle once it no longer follows her;
## outside the dry place back to it. INF: nothing to do here.
static func bot_goal(sim) -> Vector2:
	var her := Vector2(sim.hero.x, sim.hero.y)
	for b in sim.bosses.list:
		if not b.has("free") or b["dying"]:
			continue
		var F: Dictionary = b["free"]
		if not F["awake"]:
			return Vector2(b["x"], b["y"]) if her.distance_to(Vector2(b["x"], b["y"])) > 190.0 else Vector2.INF
		if F["sunk"] and her.distance_to(F["c"]) > float(F["to"]) - 50.0:
			return F["c"]
		for z in sim.hazards.list:
			if z["kind"] == "realm_star" and float(z["age"]) >= float(z["warning"]) - float(z["lock"]) and float(z["age"]) < float(z["warning"]) + float(z["active"]):
				var o := Vector2(z["x"], float(z["y"]) + Hazards.FEET)
				if her.distance_to(o) < float(z["r"]) + 20.0:
					var a := U.pdir(o.x, o.y, her.x, her.y) if her.distance_to(o) > 2.0 else U.pdir(o.x, o.y, F["c"].x, F["c"].y)
					return o + Vector2(U.ldx(float(z["r"]) + 60.0, a), U.ldy(float(z["r"]) + 60.0, a))
				return Vector2.INF
		var best := Vector2.INF
		for s: Vector2 in F["stones"]:
			if best == Vector2.INF or her.distance_to(s) < her.distance_to(best):
				best = s
		if best != Vector2.INF:
			return best if her.distance_to(best) > 12.0 else Vector2.INF
	return Vector2.INF
