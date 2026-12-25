class_name Progress
extends RefCounted
## Experience and levels of a run (progression_cost, progression_try_level, ObjectElementParticle of the GameMaker
## version): every fallen enemy leaves a particle of experience and of an element (ElementBank), it flies to the hero
## inside her pickup radius, and a
## full bar raises the level and opens the choice: up to three cards, each a new ability or the next rank of one she
## has (Abilities.offers); a complete build gets the information card. "Neu wuerfeln" deals new cards for the same
## level-up, three times a run, never at a chest (spell_reroll, K76).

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
const REROLL_PER_RUN := 3

var level := 1
var xp := 0.0
var xp_needed := 3.0
var xp_earned := 0.0
var next_level_time := 0.0
var choice: Array = []            # the open choice: cards {id, title, rank, text, rows}
var choice_age := 0.0
var choice_source := ""           # "levelup", "chest", "element" or "form"
var reroll_left := REROLL_PER_RUN
var levelups := 0
var n := 0
var px := PackedFloat32Array()
var py := PackedFloat32Array()
var pv := PackedFloat32Array()
var pid := PackedInt32Array()
var pm := PackedByteArray()       # 1: pulled by a magnet
var pe := PackedByteArray()       # its element (0..6)
var pb := PackedByteArray()       # 1: a large particle of an elite or a boss: only its element, no experience
var bx := PackedFloat32Array()    # a large one flies out from where it fell: start, goal and age (burst_*)
var by := PackedFloat32Array()
var bt := PackedFloat32Array()
var bd := PackedFloat32Array()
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

## A fallen enemy leaves one particle of experience in a random element (el -1: rolled by the element account).
func drop(sim, x: float, y: float, value: float = 1.0, el: int = -1) -> void:
	if el < 0:
		el = sim.bank.roll()
	if n >= MERGE_FROM:
		for i in range(n - 1, maxi(-1, n - 80), -1):
			if pb[i] == 0 and pe[i] == el and absf(px[i] - x) < MERGE_R and absf(py[i] - y) < MERGE_R:
				pv[i] += value
				return
	_add(x, y, value, el, 0)

## A large particle without experience (element_drop big): it flies out from (x0, y0) to (x1, y1) in `t` seconds.
## Where one is drawn while it flies: see at().
func drop_big(x0: float, y0: float, x1: float, y1: float, value: float, el: int, t: float) -> void:
	var i := _add(x1, y1, value, el, 1)
	bx[i] = x0
	by[i] = y0
	bt[i] = -t
	bd[i] = t

## An elite falls (element_elite_drop): three large particles of random elements around it.
func elite_drop(sim, x: float, y: float) -> void:
	for k in ElementBank.ELITE_BIG:
		var a := deg_to_rad(k * 360.0 / ElementBank.ELITE_BIG + 30.0)
		drop_big(x, y - 10.0, x + cos(a) * 34.0, y + sin(a) * 22.0, ElementBank.ELITE_VALUE, sim.bank.roll(), 0.45)

## A boss falls (element_boss_burst): its large particles in the colours of its identity, scattered around it.
func boss_burst(sim, x: float, y: float, key_name: String, main: bool) -> void:
	var els := ElementBank.boss_elements(key_name, sim.bank.level_main)
	var cnt: int = ElementBank.BOSS_BIG["main" if main else "mini"]
	var val: float = ElementBank.BOSS_VALUE["main" if main else "mini"]
	var play: Rect2 = sim.map.play
	for k in cnt:
		var a := deg_to_rad(k * 360.0 / cnt + (k % 2) * 11.0)
		var r := (70.0 if main else 46.0) + ((k * 37) % 5) * (26.0 if main else 16.0)
		var tx := clampf(x + cos(a) * r, play.position.x + 24.0, play.end.x - 24.0)
		var ty := clampf(y + sin(a) * r * 0.62, play.position.y + 24.0, play.end.y - 24.0)
		drop_big(x, y - 30.0, tx, ty, val, int(els[k % els.size()]), 0.55 + ((k * 13) % 7) * 0.03)

## Where particle i is now: a large one on its way out between where it fell and where it lands.
func at(i: int) -> Vector2:
	if bt[i] >= 0.0 or bd[i] <= 0.0:
		return Vector2(px[i], py[i])
	var q := 1.0 - (-bt[i] / bd[i])
	q = 1.0 - (1.0 - q) * (1.0 - q)
	return Vector2(lerpf(bx[i], px[i], q), lerpf(by[i], py[i], q))

func _add(x: float, y: float, value: float, el: int, big: int) -> int:
	if n >= px.size():
		var size := maxi(64, n * 2)
		px.resize(size)
		py.resize(size)
		pv.resize(size)
		bx.resize(size)
		by.resize(size)
		bt.resize(size)
		bd.resize(size)
		pid.resize(size)
		pm.resize(size)
		pe.resize(size)
		pb.resize(size)
	pm[n] = 0
	px[n] = x
	py[n] = y
	pv[n] = value
	pe[n] = el
	pb[n] = big
	bt[n] = 0.0
	pid[n] = next_pid
	next_pid += 1
	n += 1
	return n - 1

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
	var r := maxf(16.0, hero.pickup_r)
	var got := 0.0
	var bank: ElementBank = sim.bank
	var i := n - 1
	while i >= 0:
		if bt[i] < 0.0:                   # a large one still flies out (burst_time)
			bt[i] = minf(0.0, bt[i] + U.DT)
			i -= 1
			continue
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
				if pb[i] == 0:
					got += pv[i]
				bank.gain(sim, pe[i], pv[i])
				if pulled:
					magnet_left -= 1
				var l := n - 1
				px[i] = px[l]
				py[i] = py[l]
				pv[i] = pv[l]
				pid[i] = pid[l]
				pm[i] = pm[l]
				pe[i] = pe[l]
				pb[i] = pb[l]
				bx[i] = bx[l]
				by[i] = by[l]
				bt[i] = bt[l]
				bd[i] = bd[l]
				n = l
		i -= 1
	if got > 0.0:
		xp += got
		xp_earned += got
		sim.account.add(sim, got, sim.level_xp)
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
	sim.emit({"t": "level_up", "x": sim.hero.x, "y": sim.hero.y, "level": level})
	open_choice(sim, "levelup")

## Opens the cards of a level-up or a chest.
func open_choice(sim, source: String) -> void:
	choice = _cards(sim, sim.offers(level, source))
	choice_source = source
	choice_age = 0.0
	sim.emit({"t": "choice_open", "source": source})

func _cards(sim, offers: Array) -> Array:
	var out: Array = []
	for o in offers:
		out.append(sim.abilities.card(sim, o))
	return out

## A draw is possible in the level-up with draws left, not at a chest and not on the information card.
func can_reroll() -> bool:
	return choice_source == "levelup" and reroll_left > 0 and not choice.is_empty() and not choice[0].get("info", false) \
		and not choice[0].has("variant")

## The cards of an offer as one key, whatever their order (spell_offer_key).
static func offer_key(cards: Array) -> String:
	var k: Array = []
	for c in cards:
		k.append(str(c["id"]))
	k.sort()
	return "|".join(k)

## "Neu wuerfeln": new cards by the same rules, dealt up to four times until they differ (a small pool may leave no
## other offer); one of the draws of the run either way.
func reroll(sim) -> bool:
	if not can_reroll():
		return false
	var before := offer_key(choice)
	for k in 4:
		choice = _cards(sim, sim.offers(level, "levelup"))
		if offer_key(choice) != before:
			break
	reroll_left -= 1
	choice_age = 0.0
	sim.emit({"t": "choice_reroll"})
	return true

## The choice of an element orb from an event (scripts/element_choice, K71): three different elements as cards, the
## first the element of the orb; the one taken is a charge of its container. The run waits like at a level-up.
func open_element_choice(sim, first: int) -> void:
	choice = []
	for el in sim.elements.choice_of(first):
		choice.append({"type": "element", "el": el, "title": AbilityData.element_name(el), "id": -1, "rank": 0, "text": "", "rows": []})
	choice_source = "element"
	choice_age = 0.0
	sim.emit({"t": "choice_open", "source": "element"})

## The window of a new package (Packs, user 25.12.2026): its form as three large cards, at the third package the form of
## package 1 anew. The run waits like at a level-up.
func open_form_choice(sim, pack: int) -> void:
	choice = sim.packs.cards(sim, pack)
	choice_source = "form"
	choice_age = 0.0
	sim.emit({"t": "choice_open", "source": "form"})

## The player takes card k of the open choice. A card of a choice rank first shows its two changes in the same window
## (order 02.12.2026); one of them is then learned with the rank.
func choose(sim, k: int) -> bool:
	if choice.is_empty() or k < 0 or k >= choice.size():
		return false
	var c: Dictionary = choice[k]
	var ty: String = c.get("type", "")
	if c.get("variants", false):
		choice = sim.reactions.variant_cards(sim, c) if ty == "fusionrank" else sim.abilities.variant_cards(c["id"], c["rank"])
		choice_age = 0.0
		sim.emit({"t": "choice_variant", "title": c["title"], "rank": c["rank"]})
		return true
	if ty == "element":
		sim.elements.grant(sim, int(c["el"]))       # echoice_take
	elif ty == "form":
		sim.packs.take(sim, int(c["pack"]), String(c["form"]))
	elif ty == "fusion":
		sim.reactions.take(sim, c)                  # rx_take
	elif ty == "duo":
		sim.reactions.take_gift(sim, c)             # a gift (rx_take "duo")
	elif ty == "fusionrank":
		sim.reactions.rank_up(sim, c)               # fmc_fusion_take, with its choice
	else:
		sim.abilities.learn(sim, c["id"])
		if c.has("variant"):
			sim.abilities.set_pick(c["id"], c["rank"], c["variant"])
	choice = []
	if choice_source == "levelup":
		next_level_time = sim.time + MIN_GAP
	sim.emit({"t": "choice_taken"})
	return true
