class_name FoeAttacks
extends RefCounted
## What the horde, its elites and the creatures of the forest do beside their blow (user 25.12.2026: no more rows of
## glowing balls, "ein paar verschiedene Attacken", after the monsters of Path of Exile 2; the table of figures and
## models stands in docs/Design/Kampf & Begegnungen.md 7). Every figure has one attack of its own. It stands still,
## winds up, strikes where she was a moment before and stands a moment after it; the last quarter of the wind-up its aim
## is fixed. An elite does the same larger and several times. Four ways to strike:
##  - with the body: a leap that comes down where she stood, a hammer that breaks the ground open in a fan
##  - thrown flat: knives, splinters, leaves. They are Shots, low over the ground; the Samurai's blade cuts them
##  - thrown high: a boulder, embers, venom. It comes down where she stood, its shadow waits there (lobs)
##  - over the ground: a crack, a row of thorns, a blade of sand, lightning that crawls, ghost fire
## What touches the ground is a block of Hazards with the fields "foe" (the attack, for FoeCraft) and "by" (who struck).
## How often the horde strikes is what it was with the balls: a budget fills over the run, one attack takes the place of
## one salvo (CROWD_*, bp_crowd_config).

const CROWD_RATE0 := 0.8          # attacks a second at the start of the run and at its end
const CROWD_RATE30 := 2.4
const CROWD_REACH := 380.0
const CROWD_PAUSE := 5.0          # an enemy rests this long after its attack
const CROWD_PAUSE_RAND := 2.0
const ELITE_REST := 4.8           # seconds from one attack of an elite to its next (the mean of its old patterns)
const ELITE_SHARE := 0.8          # share of its damage (as its patterns had it)

const LOCK := 0.75                # share of the wind-up after which the aim is fixed
const BREAK_HOLD := 0.75          # a longer hold breaks the wind-up (as with the heavy strike), a shorter one delays it
const STRIKE_HOLD := 0.14         # the picture of the strike
const PAD := 8.0                  # blocks on the ground reach this much further than their picture: the circle under her feet
const HAND := 14.0                # what it throws starts this far before its feet
const BESIDE := 34.0              # the leaper's own feet come down this far before the middle of its blow

## wind, recover: seconds; from, to: distance it strikes from. r: half the width of what strikes on the ground (as drawn),
## reach: how far it runs, speed: units a second, flight: seconds in the air, high: the top of the arc (art pixels),
## stay: seconds the ground burns or stays wet after it, n and spread: how many side by side over how many degrees.
const KINDS := {
	"leap": {"name": "Sprunghieb", "wind": 0.6, "recover": 0.4, "from": 62.0, "to": 230.0, "r": 32.0, "flight": 0.42, "high": 40.0},
	"slabs": {"name": "Hammerschlag", "wind": 0.8, "recover": 0.5, "from": 56.0, "to": 165.0, "reach": 190.0, "speed": 340.0, "band": 44.0, "spread": 76.0},
	"knife": {"name": "Wurfmesser", "wind": 0.55, "recover": 0.3, "from": 60.0, "to": 380.0, "n": 1, "spread": 0.0, "speed": 260.0, "reach": 520.0, "shot": Shots.FAM_KNIFE},
	"splinter": {"name": "Splitterstoss", "wind": 0.6, "recover": 0.35, "from": 56.0, "to": 235.0, "n": 5, "spread": 36.0, "speed": 300.0, "reach": 260.0, "shot": Shots.FAM_SPLINTER},
	"leaves": {"name": "Blattklingen", "wind": 0.6, "recover": 0.3, "from": 60.0, "to": 340.0, "n": 3, "spread": 34.0, "speed": 175.0, "reach": 520.0, "shot": Shots.FAM_LEAF},
	"boulder": {"name": "Steinwurf", "wind": 0.7, "recover": 0.35, "from": 80.0, "to": 380.0, "n": 1, "r": 32.0, "flight": 0.95, "high": 92.0},
	"ember": {"name": "Glutwurf", "wind": 0.7, "recover": 0.35, "from": 80.0, "to": 380.0, "n": 1, "r": 30.0, "flight": 0.95, "high": 96.0, "stay": 1.8},
	"venom": {"name": "Giftspucke", "wind": 0.6, "recover": 0.3, "from": 80.0, "to": 300.0, "n": 1, "r": 28.0, "flight": 0.8, "high": 66.0, "stay": 2.2},
	"crack": {"name": "Bodenriss", "wind": 0.7, "recover": 0.45, "from": 56.0, "to": 300.0, "n": 1, "spread": 0.0, "r": 15.0, "reach": 330.0, "speed": 300.0},
	"thorns": {"name": "Dornenreihe", "wind": 0.65, "recover": 0.4, "from": 56.0, "to": 320.0, "n": 1, "spread": 0.0, "r": 13.0, "end_r": 28.0, "speed": 310.0},
	"sand": {"name": "Sandklinge", "wind": 0.6, "recover": 0.35, "from": 56.0, "to": 340.0, "wide": 84.0, "deep": 11.0, "reach": 370.0, "speed": 235.0},
	"bolt": {"name": "Kriechblitz", "wind": 0.55, "recover": 0.3, "from": 56.0, "to": 340.0, "n": 1, "spread": 0.0, "r": 11.0, "reach": 360.0, "speed": 290.0},
	"flames": {"name": "Geisterflammen", "wind": 0.6, "recover": 0.3, "from": 0.0, "to": 260.0, "n": 7, "spread": 360.0, "r": 11.0, "reach": 230.0, "speed": 95.0},
}
## What an elite does more of it. waves: how often it strikes in a row, gap: the wind-up of each further one.
const BIG := {
	"leap": {"to": 300.0, "r": 46.0, "waves": 3, "gap": 0.42},
	"slabs": {"to": 220.0, "reach": 260.0, "spread": 104.0, "waves": 2, "gap": 0.6},
	"knife": {"n": 5, "spread": 60.0},
	"splinter": {"n": 9, "spread": 84.0, "to": 300.0, "reach": 330.0},
	"leaves": {"n": 7, "spread": 90.0},
	"boulder": {"n": 3, "r": 42.0},
	"ember": {"n": 3, "r": 40.0},
	"venom": {"n": 3, "r": 38.0},
	"crack": {"n": 3, "spread": 62.0, "r": 19.0, "reach": 400.0, "to": 360.0},
	"thorns": {"n": 3, "spread": 58.0, "r": 16.0, "end_r": 36.0, "to": 360.0},
	"sand": {"wide": 116.0, "waves": 3, "gap": 0.45},
	"bolt": {"n": 5, "spread": 96.0, "reach": 420.0, "to": 380.0},
	"flames": {"n": 12, "reach": 300.0},
}
const ASIDE := 92.0               # of three things thrown high two come down this far to her left and right
const TICK := 0.5                 # burning ground and a puddle hurt this often ...
const TICK_SHARE := 0.2           # ... by this share of the attack, as the trail of a frost elite does

## The attack of each role (warrior, scout, guard) by world: it belongs to the figure the role wears there
## (WorldView.HORDE_FIGURES; BY_FIGURE is what the tests hold it against).
const BY_WORLD := {
	"wald": ["leap", "knife", "crack"],
	"tempel": ["leap", "boulder", "crack"],
	"schrein": ["leap", "knife", "crack"],
	"nebelgrat": ["leap", "knife", "crack"],
	"goldstadt": ["sand", "thorns", "slabs"],
	"glaswueste": ["splinter", "bolt", "ember"],
}
const BY_FIGURE := {"skeleton_warrior": ["leap"], "skeleton_scout": ["knife", "bolt"], "skeleton_guard": ["crack"], "baboon": ["leap", "boulder", "crack"],
	"jackal_guard": ["sand"], "temple_scorpion": ["thorns"], "crocodile_breaker": ["slabs"], "glass_scorpion": ["splinter"], "storm_lizard": ["bolt"],
	"ember_stoker": ["ember"]}
const OF_OTHERS := {Horde.K_GUARDIAN: "crack", Horde.K_FAIRY: "leaves", Horde.K_SNAKE: "venom", Horde.K_WISP: "flames", Horde.K_WISP_GREAT: "flames"}

const READY := 0                  # stages of an attack
const STRIKE := 1
const REST := 2

var on := true                    # off: the plain horde begins no attacks (tests)
var acts := {}                    # enemy id -> its running attack: {k, D, big, stage, t, wind, dir, left, dmg, ...}
var lobs: Array = []              # what flies high: {id, k, x0, y0, x1, y1, t, dur, high, r, big}
var budget := 0.0
var struck := 0                   # attacks that were carried out (tests)
var _next := 1
var _numbers := {}

func clear() -> void:
	acts.clear()
	lobs.clear()

## The attack of enemy i.
func kind_of(sim, i: int) -> String:
	var kd: int = sim.horde.kind[i]
	if kd > Horde.K_GUARD:
		return OF_OTHERS[kd]
	return BY_WORLD.get(String(sim.map.world), BY_WORLD["schrein"])[kd]

## Its numbers, larger for an elite.
func numbers(k: String, big: bool) -> Dictionary:
	var key := k + "+" if big else k
	if not _numbers.has(key):
		var D: Dictionary = KINDS[k].duplicate()
		if big:
			D.merge(BIG[k], true)
		_numbers[key] = D
	return _numbers[key]

func step(sim) -> void:
	if on:
		_crowd(sim, U.DT)
	for id in acts.keys():
		var i: int = sim.horde.index_of(id)
		if i < 0 or sim.horde.hp[i] <= 0.0:
			if acts[id].has("falls"):                  # it was felled in its leap: nothing comes down
				sim.hazards.drop(acts[id]["falls"])
			acts.erase(id)
	for n in range(lobs.size() - 1, -1, -1):
		lobs[n]["t"] += U.DT
		if lobs[n]["t"] >= lobs[n]["dur"]:
			lobs.remove_at(n)

# ---------------------------------------------------------------- who strikes

## The plain horde (bp_crowd_step): a budget fills over time; the enemy nearest to her (with a little chance) that
## stands at the right distance for its attack strikes and then pauses.
func _crowd(sim, dt: float) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var t: float = sim.time
	budget = minf(1.5, budget + lerpf(CROWD_RATE0, CROWD_RATE30, clampf(t / 1800.0, 0.0, 1.0)) * dt)
	if budget < 1.0:
		return
	var best := -1
	var bs := 1000000.0
	for i in H.count:
		if t < H.bp_next[i] or H.flags[i] & (Horde.F_ELITE | Horde.F_BOSS | Horde.F_MINION | Horde.F_REST) != 0:
			continue
		if absf(H.x[i] - hero.x) > CROWD_REACH or absf(H.y[i] - hero.y) > CROWD_REACH:
			continue
		if not _free(sim, i):
			continue
		var d := U.pdist(H.x[i], H.y[i], hero.x, hero.y)
		var D := numbers(kind_of(sim, i), false)
		if d < D["from"] or d > D["to"]:
			continue
		var sc: float = d + sim.rng.randf() * 160.0
		if sc < bs:
			bs = sc
			best = i
	if best < 0 or not H.visible(best) or not _open(sim, best, false):
		if best >= 0:
			H.bp_next[best] = t + 1.0
		budget = 1.0
		return
	budget -= 1.0
	H.bp_next[best] = t + CROWD_PAUSE + sim.rng.randf() * CROWD_PAUSE_RAND
	begin(sim, best, false)

## Nothing holds it, frightens it or keeps it busy: no blow, no heavy strike, no spell of its own.
func _free(sim, i: int) -> bool:
	var H: Horde = sim.horde
	return H.hp[i] > 0.0 and H.acting[i] == 0 and H.hit_stun[i] <= 0.0 and H.attack_time[i] < 0.0 and H.cast_t[i] < 0.0 \
		and H.fear_until[i] <= sim.time and not H.heavies.has(H.ids[i])

## Nothing stands between it and her: what flies flat or runs over the ground would end at a wall. What is thrown high
## goes over it.
func _open(sim, i: int, big: bool) -> bool:
	if numbers(kind_of(sim, i), big).has("high") and kind_of(sim, i) != "leap":
		return true
	var H: Horde = sim.horde
	var d := U.pdist(H.x[i], H.y[i], sim.hero.x, sim.hero.y) - HAND
	return way(sim, H.x[i], H.y[i], U.pdir(H.x[i], H.y[i], sim.hero.x, sim.hero.y), d) >= d - 1.0

## An elite strikes when it can; false: it is busy or she is too near or too far.
func elite(sim, i: int) -> bool:
	var H: Horde = sim.horde
	var D := numbers(kind_of(sim, i), true)
	var d := U.pdist(H.x[i], H.y[i], sim.hero.x, sim.hero.y)
	if d < float(D["from"]) * 0.8 or d > D["to"] or not H.visible(i) or not _free(sim, i) or not _open(sim, i, true):
		return false
	begin(sim, i, true)
	return true

func begin(sim, i: int, big: bool) -> void:
	var H: Horde = sim.horde
	var k := kind_of(sim, i)
	var D := numbers(k, big)
	acts[H.ids[i]] = {"k": k, "D": D, "big": big, "stage": READY, "t": 0.0, "wind": D["wind"], "left": int(D.get("waves", 1)),
		"dir": U.pdir(H.x[i], H.y[i], sim.hero.x, sim.hero.y), "dmg": H.dmg[i] * (ELITE_SHARE if big else 1.0)}
	H.acting[i] = 1
	sim.emit({"t": "foe_ready", "id": H.ids[i], "k": k, "x": H.x[i], "y": H.y[i], "time": D["wind"], "big": big})

# ---------------------------------------------------------------- one enemy

## Its attack runs on; true while it does (the horde then leaves it alone).
func run(sim, i: int, dt: float) -> bool:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var id := H.ids[i]
	var A = acts.get(id)
	if A == null:
		H.acting[i] = 0
		H.lift[i] = 0.0
		return false
	H.hurt_timer[i] = maxf(0.0, H.hurt_timer[i] - 1.0)
	var D: Dictionary = A["D"]
	if A["stage"] == READY:
		if H.hit_stun[i] > BREAK_HOLD or H.fear_until[i] > sim.time:
			_end(H, i)
			return false
		if H.hit_stun[i] > 0.0:                    # a hit staggers it: the wind-up waits
			return true
		A["t"] += dt
		if A["t"] < float(A["wind"]) * LOCK:
			A["dir"] = U.pdir(H.x[i], H.y[i], hero.x, hero.y)
		if A["t"] >= A["wind"]:
			A["stage"] = STRIKE
			A["t"] = 0.0
			A["left"] -= 1
			strike(sim, i, A)
	else:
		A["t"] += dt
		if A["stage"] == STRIKE:
			var over: float = STRIKE_HOLD
			if A.has("tx"):
				over = D["flight"]
				_leap(sim, i, A)
			if A["t"] >= over:
				A["t"] = 0.0
				A["stage"] = REST
				if A["left"] > 0:                  # an elite strikes again
					A["stage"] = READY
					A["wind"] = D["gap"]
		elif A["t"] >= D["recover"]:
			_end(H, i)
			return false
	H.action[i] = Horde.A_FOE
	H.facing[i] = A["dir"]
	return true

func _end(H: Horde, i: int) -> void:
	acts.erase(H.ids[i])
	H.acting[i] = 0
	H.lift[i] = 0.0
	H.action[i] = Horde.A_IDLE
	H.clock[i] = 0.0

## The body in the air and its landing.
func _leap(sim, i: int, A: Dictionary) -> void:
	var H: Horde = sim.horde
	var D: Dictionary = A["D"]
	var p := clampf(float(A["t"]) / float(D["flight"]), 0.0, 1.0)
	H.x[i] = lerpf(A["sx"], A["tx"], p)
	H.y[i] = lerpf(A["sy"], A["ty"], p)
	H.lift[i] = sin(PI * p) * float(D["high"])
	if p >= 1.0:
		H.lift[i] = 0.0
		A.erase("tx")
		A.erase("falls")

## The strike itself. A forest creature strikes out of its own cast (Horde._forest): A then only names kind and aim.
func strike(sim, i: int, A: Dictionary) -> void:
	var H: Horde = sim.horde
	var D: Dictionary = A["D"]
	var k: String = A["k"]
	var x := H.x[i]
	var y := H.y[i]
	var dir: float = A["dir"]
	var id := H.ids[i]
	var hit := {"id": id, "k": k, "dmg": A["dmg"], "name": D["name"] + (" einer Elite" if A["big"] else ""), "big": A["big"]}
	struck += 1
	sim.emit({"t": "foe_strike", "id": id, "k": k, "x": x, "y": y, "dir": dir, "big": A["big"]})
	match k:
		"leap":
			var far := minf(U.pdist(x, y, sim.hero.x, sim.hero.y), D["to"])
			far = way(sim, x, y, dir, far)
			var h := _block(sim, hit, sim.hazards.circle(0, "foe_leap", x + U.ldx(far, dir), y + U.ldy(far, dir) - Hazards.FEET, float(D["r"]) + PAD, D["flight"], 0.1,
				A["dmg"], hit["name"], _own(D["r"])))
			var q: Vector2 = sim.map.resolve(x + U.ldx(maxf(0.0, far - BESIDE), dir), y + U.ldy(maxf(0.0, far - BESIDE), dir), Horde.BODY_R)
			A["sx"] = x
			A["sy"] = y
			A["tx"] = q.x
			A["ty"] = q.y
			A["falls"] = h["id"]
		"slabs":
			var reach: float = D["reach"]
			var span: float = D["spread"]
			_block(sim, hit, sim.hazards.ring(0, "foe_slabs", x, y - Hazards.FEET, reach, reach - float(D["band"]), 0.0, reach / float(D["speed"]), A["dmg"], hit["name"],
				_own(reach, {"grow_from": 26.0, "grow_to": reach, "hit_once": true, "gap_w": 360.0 - span, "gap_a": dir + 180.0, "spread": span, "way": dir})))
		"knife", "splinter", "leaves":
			for a in _lanes(D, dir):
				sim.shots.single(id, x + U.ldx(HAND, a), y + U.ldy(HAND, a) - Hero.CORE_H, a, D["speed"], A["dmg"], D["shot"], float(D["reach"]) / float(D["speed"]), {},
					0.0 if k != "leaves" else -U.adiff(a, dir) * 0.5)
		"boulder", "ember", "venom":
			_lob(sim, i, A, hit)
		"crack", "thorns", "bolt":
			for a in _lanes(D, dir):
				_row(sim, i, A, hit, a)
		"sand":
			_sand(sim, i, A, hit)
		"flames":
			var n: int = D["n"]
			var free: float = sim.rng.randf() * 360.0
			for j in n:
				_crawl(sim, x, y, free + j * 360.0 / n, D, hit, 7.0 * (-1.0 if j % 2 == 0 else 1.0), 34.0)

## The directions of n things side by side.
func _lanes(D: Dictionary, dir: float) -> PackedFloat32Array:
	var n: int = D["n"]
	var out := PackedFloat32Array()
	for j in n:
		out.append(dir + ((float(j) / (n - 1) - 0.5) * float(D["spread"]) if n > 1 else 0.0))
	return out

## The fields every block of the horde carries. r: how large it is drawn.
func _own(r: float, more: Dictionary = {}) -> Dictionary:
	var o := {"floor": Hero.HURT_BULLET, "quiet": true, "drawn": r}
	o.merge(more)
	return o

func _block(_sim, hit: Dictionary, h: Dictionary) -> Dictionary:
	h["foe"] = hit["k"]
	h["by"] = hit["id"]
	h["big"] = hit["big"]
	return h

## Something heavy thrown high at her place; an elite throws two more to her left and right.
func _lob(sim, i: int, A: Dictionary, hit: Dictionary) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var D: Dictionary = A["D"]
	var dir: float = A["dir"]
	var far := minf(U.pdist(H.x[i], H.y[i], hero.x, hero.y), float(D["to"]) + 60.0)
	for j in int(D["n"]):
		var off := 0.0 if j == 0 else (ASIDE if j == 1 else -ASIDE)
		var tx := H.x[i] + U.ldx(far, dir) + U.ldx(off, dir + 90.0)
		var ty := H.y[i] + U.ldy(far, dir) + U.ldy(off, dir + 90.0)
		if j > 0 and sim.map.blocked(tx, ty, 6.0):
			continue
		var fly: float = float(D["flight"]) + 0.09 * j
		var h := _block(sim, hit, sim.hazards.circle(0, "foe_" + String(A["k"]), tx, ty - Hazards.FEET, float(D["r"]) + PAD, fly, 0.1, A["dmg"], hit["name"], _own(D["r"], {"flies": dir})))
		lobs.append({"id": _next, "k": A["k"], "x0": H.x[i] + U.ldx(HAND, dir), "y0": H.y[i] + U.ldy(HAND, dir), "x1": tx, "y1": ty, "t": 0.0, "dur": fly,
			"high": D["high"], "r": D["r"], "big": A["big"]})
		_next += 1
		if D.has("stay") and not h.get("done", false):
			var f: Dictionary = sim.hazards.linger(h, "foe_ground", D["stay"], float(A["dmg"]) * TICK_SHARE, TICK)
			f["by"] = 0
			f["foe"] = "burn" if A["k"] == "ember" else "puddle"
			f["r"] = D["r"]
			f.erase("flies")

## A row that runs over the ground along a: a crack straight on, thorns up to where she stood and there a whole bush of
## them, lightning in corners. A wall ends it.
func _row(sim, i: int, A: Dictionary, hit: Dictionary, a: float) -> void:
	var H: Horde = sim.horde
	var D: Dictionary = A["D"]
	var x := H.x[i] + U.ldx(HAND, a)
	var y := H.y[i] + U.ldy(HAND, a)
	if A["k"] == "bolt":
		_crawl(sim, x, y, a, D, hit, 20.0, 34.0)
		return
	var far: float = D.get("reach", 0.0)
	if A["k"] == "thorns":
		far = clampf(U.pdist(x, y, sim.hero.x, sim.hero.y), 40.0, D["to"])
	far = maxf(12.0, way(sim, x, y, a, far))
	var time: float = far / float(D["speed"])
	_block(sim, hit, sim.hazards.circle(0, "foe_" + String(A["k"]), x, y - Hazards.FEET, float(D["r"]) + PAD, 0.0, time, A["dmg"], hit["name"],
		_own(D["r"], {"wave": far, "angle": a, "way": a, "far": far, "flies": a})))
	if A["k"] == "thorns":
		_block(sim, hit, sim.hazards.circle(0, "foe_bush", x + U.ldx(far, a), y + U.ldy(far, a) - Hazards.FEET, float(D["end_r"]) + PAD, time, 0.14, A["dmg"], hit["name"],
			_own(D["end_r"], {"flies": a})))["foe"] = "bush"

## A low blade of sand, as wide as the blow that threw it.
func _sand(sim, i: int, A: Dictionary, hit: Dictionary) -> void:
	var H: Horde = sim.horde
	var D: Dictionary = A["D"]
	var a: float = A["dir"]
	var x := H.x[i] + U.ldx(HAND, a)
	var y := H.y[i] + U.ldy(HAND, a)
	var far := maxf(20.0, way(sim, x, y, a, D["reach"]))
	_block(sim, hit, sim.hazards.area(0, "foe_sand", x, y - Hazards.FEET, float(D["deep"]) + PAD * 0.5, float(D["wide"]) + PAD * 2.0, a, 0.0, far / float(D["speed"]), A["dmg"], hit["name"],
		_own(D["deep"], {"wave": far, "hit_once": true, "way": a, "far": far, "wide": D["wide"], "flies": a})))

## Something small that crawls over the ground in corners or bends: its way swings `aside` units to either side, one
## bend every `every` units.
func _crawl(sim, x: float, y: float, a: float, D: Dictionary, hit: Dictionary, aside: float, every: float) -> void:
	var far := maxf(16.0, way(sim, x, y, a, D["reach"]))
	var n := maxi(1, int(far / every))
	var pts := PackedVector2Array([Vector2(x, y - Hazards.FEET)])
	var side := 1.0 if sim.rng.randf() < 0.5 else -1.0
	for j in range(1, n + 1):
		var d := far * j / n
		var s: float = side * aside * sim.rng.randf_range(0.5, 1.0)
		side = -side
		pts.append(Vector2(x + U.ldx(d, a) + U.ldx(s, a + 90.0), y - Hazards.FEET + U.ldy(d, a) + U.ldy(s, a + 90.0)))
	Hazards.trace(_block(sim, hit, sim.hazards.circle(0, "foe_" + String(hit["k"]), x, y - Hazards.FEET, float(D["r"]) + PAD, 0.0, far / float(D["speed"]), hit["dmg"], hit["name"],
		_own(D["r"], {"way": a, "far": far, "flies": a}))), pts)

## How far the ground is open from (x, y) along a, at most far.
func way(sim, x: float, y: float, a: float, far: float) -> float:
	var d := 0.0
	while d < far:
		var e := minf(far, d + 12.0)
		if sim.map.blocked(x + U.ldx(e, a), y + U.ldy(e, a), 5.0):
			return d
		d = e
	return far
