class_name Progress
extends RefCounted
## Experience and levels of a run (progression_cost, progression_try_level, ObjectElementParticle of the GameMaker
## version): every fallen enemy leaves a particle of experience, it flies to the hero inside her pickup radius, and a
## full bar raises the level and opens the choice: up to three cards, each a new ability or the next rank of one she
## has (Abilities.offers). With nothing left to offer the levels go on without a choice.

const PARTICLE_SPEED := 420.0     # world units per second toward the hero
const COLLECT_R := 16.0
const MIN_GAP := 6.0              # seconds between two level-ups
const FIRST := [1, 16, 24]
const EARLY_END := 14
const EARLY_BASE := 36.0
const EARLY_STEP := 10.0
const LATE_BASE := 146.0
const LATE_STEP := 2.3
const LATE_CURVE := 0.012
const SCALE := 0.85
const EARLY_COSTS := [3, 10, 16]
const BRIDGE := 3
const BRIDGE_STEP := 20.0
const STRETCH := 113.0 / 59.0
const MERGE_FROM := 500           # from this many particles a new one joins a neighbour
const MERGE_R := 44.0
const MAGNET_START := 1000.0      # a magnet pulls every particle that lies: world units per second, growing
const MAGNET_MAX := 2400.0
const MAGNET_ACCEL := 1800.0

var level := 1
var xp := 0.0
var xp_needed := 3.0
var xp_earned := 0.0
var next_level_time := 0.0
var choice: Array = []            # the open choice: cards {id, title, rank, text, rows}
var choice_age := 0.0
var levelups := 0
var n := 0
var px := PackedFloat32Array()
var py := PackedFloat32Array()
var pv := PackedFloat32Array()
var pid := PackedInt32Array()
var pm := PackedByteArray()       # 1: pulled by a magnet
var magnet_v := 0.0
var magnet_left := 0
var next_pid := 1

func _init() -> void:
	xp_needed = float(cost(1))

static func cost_base(lv: int) -> int:
	lv = maxi(1, lv)
	if lv <= 3:
		return FIRST[lv - 1]
	if lv <= EARLY_END:
		return int(ceilf(EARLY_BASE + EARLY_STEP * (lv - 4)))
	var k := lv - EARLY_END - 1
	return int(ceilf(LATE_BASE + LATE_STEP * k + LATE_CURVE * k * k))

static func cost_normal(lv: int) -> int:
	lv = maxi(1, lv)
	var lo := int(floorf((lv - 1) * STRETCH + 0.0001))
	var hi := maxi(lo + 1, int(floorf(lv * STRETCH + 0.0001)))
	var total := 0
	for o in range(lo + 1, hi + 1):
		total += cost_base(o)
	return maxi(1, U.gm_round(total * SCALE))

## Experience the step from this level to the next costs (progression_cost).
static func cost(lv: int) -> int:
	lv = maxi(1, lv)
	var normal := cost_normal(lv)
	var e := EARLY_COSTS.size()
	if lv <= e:
		return mini(normal, EARLY_COSTS[lv - 1])
	if lv > e + BRIDGE:
		return normal
	var ramp: float = EARLY_COSTS[e - 1] + BRIDGE_STEP * (lv - e)
	var t := float(lv - e) / BRIDGE
	return mini(normal, U.gm_round(ramp + (normal - ramp) * t))

func clear_particles() -> void:
	n = 0

## A fallen enemy leaves one particle of experience.
func drop(sim, x: float, y: float, value: float = 1.0) -> void:
	if n >= MERGE_FROM:
		for i in range(n - 1, maxi(-1, n - 80), -1):
			if absf(px[i] - x) < MERGE_R and absf(py[i] - y) < MERGE_R:
				pv[i] += value
				return
	if n >= px.size():
		var size := maxi(64, n * 2)
		px.resize(size)
		py.resize(size)
		pv.resize(size)
		pid.resize(size)
		pm.resize(size)
	pm[n] = 0
	px[n] = x
	py[n] = y
	pv[n] = value
	pid[n] = next_pid
	next_pid += 1
	n += 1

## A magnet was taken: every particle that lies now flies to her, wherever it is.
func magnet() -> void:
	for i in n:
		pm[i] = 1
	magnet_left = n
	magnet_v = MAGNET_START

func step(sim) -> void:
	var hero: Hero = sim.hero
	if magnet_left > 0:
		magnet_v = minf(MAGNET_MAX, magnet_v + MAGNET_ACCEL * U.DT)
	var hx := hero.x
	var hy := hero.y
	var r := maxf(16.0, Hero.PICKUP_R)
	var got := 0.0
	var i := n - 1
	while i >= 0:
		var dx := hx - px[i]
		var dy := hy - py[i]
		var pulled := pm[i] == 1
		if pulled or (absf(dx) <= r and absf(dy) <= r):
			var d := sqrt(dx * dx + dy * dy)
			if (pulled or d <= r) and d > 0.0:
				var s := minf(d, (magnet_v if pulled else PARTICLE_SPEED) * U.DT)
				px[i] += dx / d * s
				py[i] += dy / d * s
				d -= s
			if d <= COLLECT_R:
				got += pv[i]
				if pulled:
					magnet_left -= 1
				var l := n - 1
				px[i] = px[l]
				py[i] = py[l]
				pv[i] = pv[l]
				pid[i] = pid[l]
				pm[i] = pm[l]
				n = l
		i -= 1
	if got > 0.0:
		xp += got
		xp_earned += got
		sim.emit({"t": "xp", "x": hx, "y": hy, "n": got})
	_try_level(sim)

func _try_level(sim) -> void:
	if sim.over or not choice.is_empty() or sim.time < next_level_time or xp < xp_needed:
		return
	xp -= xp_needed
	level += 1
	levelups += 1
	xp_needed = float(cost(level))
	sim.hero.apply_level(level)
	sim.heavy.level = level
	sim.emit({"t": "level_up", "x": sim.hero.x, "y": sim.hero.y, "level": level})
	var offers: Array = sim.abilities.offers(level)
	if offers.is_empty():
		next_level_time = sim.time + MIN_GAP
		return
	choice = []
	for o in offers:
		choice.append(sim.abilities.card(sim, o))
	choice_age = 0.0
	sim.emit({"t": "choice_open"})

## The player takes card k of the open choice.
func choose(sim, k: int) -> bool:
	if choice.is_empty() or k < 0 or k >= choice.size():
		return false
	sim.abilities.learn(sim, choice[k]["id"])
	choice = []
	next_level_time = sim.time + MIN_GAP
	sim.emit({"t": "choice_taken"})
	return true
