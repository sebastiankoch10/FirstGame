class_name FoeAttacks
extends RefCounted
## What the guardian of a guard place and the creatures of the forest throw and break open. The horde itself has no
## attack beside its blow any more (user 26.12.2026: "der Sprunghieb ist schrecklich"); what its packs do is one pool
## for every monster (FoePacks). The guardian breaks the ground open in three cracks; the Waldfee throws leaves, the
## snake spits, the wisps send ghost fire out of their own cast (Horde._forest). What touches the ground is a block of
## Hazards with the fields "foe" (the attack, for FoeCraft) and "by" (who struck).

const GUARDIAN_REST := 4.8        # seconds from one crack of a guardian to its next
const GUARDIAN_SHARE := 0.8       # share of its damage

const LOCK := 0.75                # share of the wind-up after which the aim is fixed
const BREAK_HOLD := 0.75          # a longer hold breaks the wind-up (as with the heavy strike), a shorter one delays it
const STRIKE_HOLD := 0.14         # the picture of the strike
const PAD := 8.0                  # blocks on the ground reach this much further than their picture: the circle under her feet
const HAND := 14.0                # what it throws starts this far before its feet

## wind, recover: seconds; from, to: distance it strikes from. r: half the width of what strikes on the ground (as drawn),
## reach: how far it runs, speed: units a second, flight: seconds in the air, high: the top of the arc (art pixels),
## stay: seconds the ground stays wet after it, n and spread: how many side by side over how many degrees.
const KINDS := {
	"crack": {"name": "Bodenriss", "wind": 0.7, "recover": 0.45, "from": 56.0, "to": 360.0, "n": 3, "spread": 62.0, "r": 19.0, "reach": 400.0, "speed": 300.0},
	"leaves": {"name": "Blattklingen", "n": 3, "spread": 34.0, "speed": 175.0, "reach": 520.0},
	"venom": {"name": "Giftspucke", "to": 300.0, "r": 28.0, "flight": 0.8, "high": 66.0, "stay": 2.2},
	"flames": {"name": "Geisterflammen", "n": 7, "r": 11.0, "reach": 230.0, "speed": 95.0},
	"flames_great": {"name": "Geisterflammen", "n": 12, "r": 11.0, "reach": 300.0, "speed": 95.0},
}
const TICK := 0.5                 # a puddle hurts this often ...
const TICK_SHARE := 0.2           # ... by this share of the spit
const OF_FOREST := {Horde.K_FAIRY: "leaves", Horde.K_SNAKE: "venom", Horde.K_WISP: "flames", Horde.K_WISP_GREAT: "flames_great"}

const READY := 0                  # stages of the crack
const STRIKE := 1
const REST := 2

var acts := {}                    # enemy id -> its running crack: {k, D, stage, t, dir, dmg}
var lobs: Array = []              # what flies high: {id, k, x0, y0, x1, y1, t, dur, high, r}
var struck := 0                   # attacks that were carried out (tests)
var _next := 1

func clear() -> void:
	acts.clear()
	lobs.clear()

func step(sim) -> void:
	for id in acts.keys():
		var i: int = sim.horde.index_of(id)
		if i < 0 or sim.horde.hp[i] <= 0.0:
			acts.erase(id)
	for n in range(lobs.size() - 1, -1, -1):
		lobs[n]["t"] += U.DT
		if lobs[n]["t"] >= lobs[n]["dur"]:
			lobs.remove_at(n)

# ---------------------------------------------------------------- the crack of a guardian

## The guardian strikes when it can; false: it is busy, she is too near or too far, or a wall stands between them.
func guardian(sim, i: int) -> bool:
	var H: Horde = sim.horde
	var D: Dictionary = KINDS["crack"]
	var d := U.pdist(H.x[i], H.y[i], sim.hero.x, sim.hero.y)
	if d < float(D["from"]) * 0.8 or d > D["to"] or not H.visible(i) or not _free(sim, i) or not _open(sim, i):
		return false
	begin(sim, i)
	return true

## Nothing holds it, frightens it or keeps it busy: no blow, no heavy strike.
func _free(sim, i: int) -> bool:
	var H: Horde = sim.horde
	return H.hp[i] > 0.0 and H.acting[i] == 0 and H.hit_stun[i] <= 0.0 and H.attack_time[i] < 0.0 and H.fear_until[i] <= sim.time and not H.heavies.has(H.ids[i])

## Nothing stands between it and her: what runs over the ground would end at a wall.
func _open(sim, i: int) -> bool:
	var H: Horde = sim.horde
	var d := U.pdist(H.x[i], H.y[i], sim.hero.x, sim.hero.y) - HAND
	return way(sim, H.x[i], H.y[i], U.pdir(H.x[i], H.y[i], sim.hero.x, sim.hero.y), d) >= d - 1.0

func begin(sim, i: int) -> void:
	var H: Horde = sim.horde
	acts[H.ids[i]] = {"k": "crack", "D": KINDS["crack"], "stage": READY, "t": 0.0, "dir": U.pdir(H.x[i], H.y[i], sim.hero.x, sim.hero.y), "dmg": H.dmg[i] * GUARDIAN_SHARE}
	H.acting[i] = 1
	sim.emit({"t": "foe_ready", "id": H.ids[i], "k": "crack", "x": H.x[i], "y": H.y[i], "time": KINDS["crack"]["wind"]})

## Its crack runs on; true while it does (the horde then leaves it alone).
func run(sim, i: int, dt: float) -> bool:
	var H: Horde = sim.horde
	var A = acts.get(H.ids[i])
	if A == null:
		H.acting[i] = 0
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
		if A["t"] < float(D["wind"]) * LOCK:
			A["dir"] = U.pdir(H.x[i], H.y[i], sim.hero.x, sim.hero.y)
		if A["t"] >= D["wind"]:
			A["stage"] = STRIKE
			A["t"] = 0.0
			strike(sim, i, A)
	else:
		A["t"] += dt
		if A["stage"] == STRIKE:
			if A["t"] >= STRIKE_HOLD:
				A["t"] = 0.0
				A["stage"] = REST
		elif A["t"] >= D["recover"]:
			_end(H, i)
			return false
	H.action[i] = Horde.A_FOE
	H.facing[i] = A["dir"]
	return true

func _end(H: Horde, i: int) -> void:
	acts.erase(H.ids[i])
	H.acting[i] = 0
	H.action[i] = Horde.A_IDLE
	H.clock[i] = 0.0

# ---------------------------------------------------------------- the strike

## What a forest creature sends when its cast bursts (Horde._forest).
func cast(sim, i: int, dir: float, dmg: float) -> void:
	var k: String = OF_FOREST[sim.horde.kind[i]]
	strike(sim, i, {"k": k, "D": KINDS[k], "dir": dir, "dmg": dmg})

func strike(sim, i: int, A: Dictionary) -> void:
	var H: Horde = sim.horde
	var D: Dictionary = A["D"]
	var k: String = A["k"]
	var x := H.x[i]
	var y := H.y[i]
	var dir: float = A["dir"]
	var id := H.ids[i]
	var hit := {"id": id, "k": "flames" if k == "flames_great" else k, "dmg": A["dmg"], "name": D["name"]}
	struck += 1
	sim.emit({"t": "foe_strike", "id": id, "k": hit["k"], "x": x, "y": y, "dir": dir})
	match hit["k"]:
		"leaves":
			for a in _lanes(D, dir):
				sim.shots.single(id, x + U.ldx(HAND, a), y + U.ldy(HAND, a) - Hero.CORE_H, a, D["speed"], A["dmg"], Shots.FAM_LEAF, float(D["reach"]) / float(D["speed"]), {},
					-U.adiff(a, dir) * 0.5)
		"venom":
			_lob(sim, i, A, hit)
		"crack":
			for a in _lanes(D, dir):
				_crack(sim, i, D, hit, a)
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

func _block(hit: Dictionary, h: Dictionary) -> Dictionary:
	h["foe"] = hit["k"]
	h["by"] = hit["id"]
	return h

## Venom spat high at her place; the puddle stays a while.
func _lob(sim, i: int, A: Dictionary, hit: Dictionary) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var D: Dictionary = A["D"]
	var dir: float = A["dir"]
	var far := minf(U.pdist(H.x[i], H.y[i], hero.x, hero.y), float(D["to"]) + 60.0)
	var tx := H.x[i] + U.ldx(far, dir)
	var ty := H.y[i] + U.ldy(far, dir)
	var h := _block(hit, sim.hazards.circle(0, "foe_venom", tx, ty - Hazards.FEET, float(D["r"]) + PAD, D["flight"], 0.1, A["dmg"], hit["name"], _own(D["r"], {"flies": dir})))
	lobs.append({"id": _next, "k": "venom", "x0": H.x[i] + U.ldx(HAND, dir), "y0": H.y[i] + U.ldy(HAND, dir), "x1": tx, "y1": ty, "t": 0.0, "dur": D["flight"],
		"high": D["high"], "r": D["r"]})
	_next += 1
	if not h.get("done", false):
		var f: Dictionary = sim.hazards.linger(h, "foe_ground", D["stay"], float(A["dmg"]) * TICK_SHARE, TICK)
		f["by"] = 0
		f["foe"] = "puddle"
		f["r"] = D["r"]
		f.erase("flies")

## A crack that runs over the ground along a. A wall ends it.
func _crack(sim, i: int, D: Dictionary, hit: Dictionary, a: float) -> void:
	var H: Horde = sim.horde
	var x := H.x[i] + U.ldx(HAND, a)
	var y := H.y[i] + U.ldy(HAND, a)
	var far := maxf(12.0, way(sim, x, y, a, D["reach"]))
	_block(hit, sim.hazards.circle(0, "foe_crack", x, y - Hazards.FEET, float(D["r"]) + PAD, 0.0, far / float(D["speed"]), hit["dmg"], hit["name"],
		_own(D["r"], {"wave": far, "angle": a, "way": a, "far": far, "flies": a})))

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
	Hazards.trace(_block(hit, sim.hazards.circle(0, "foe_" + String(hit["k"]), x, y - Hazards.FEET, float(D["r"]) + PAD, 0.0, far / float(D["speed"]), hit["dmg"], hit["name"],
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
