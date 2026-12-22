class_name ElementBank
extends RefCounted
## The element account ("Elementarkonto"; scripts/elements of the GameMaker version, K57 and K59, numbers unchanged):
## every particle carries one of the seven elements and counts on the account of its element when she picks it up; the
## account stays between runs. From it she buys the element versions of the stages of her class tree: 500 particles
## of the element each, kept for good; the first one bought works at once, switching is free and loses nothing
## (talent_big_buy, talent_big_set_active). A stage plays its version only while all its ranks are learned.
## Drops (element_roll, element_elite_drop, element_boss_burst): a normal enemy leaves one particle of a random element
## (all seven alike since K71, own generator), an elite three large ones of random elements worth 6, a miniboss 10 worth
## 6 and a main boss 24 worth 10 in the colours of its identity; the large ones give no experience.
## The boss test and `test` start with 5000 of every element and write nothing (dev_stock). Kept by main.gd in a file
## of its own until the save slots of package 6.

const COUNT := 7
const IDS := ["fire", "ice", "lightning", "wind", "earth", "light", "dark"]
const NAMES := ["Feuer", "Eis", "Blitz", "Wind", "Erde", "Licht", "Dunkelheit"]
const COST := 500.0               # talent_big_definitions cost
const DEV_STOCK := 5000.0
const ELITE_BIG := 3
const ELITE_VALUE := 6.0
const BOSS_BIG := {"mini": 10, "main": 24}
const BOSS_VALUE := {"mini": 6.0, "main": 10.0}
const BOSS_ELEMENTS := {"dragon": [0], "twins": [0, 1], "warden": [2]}   # element_boss_elements: identity, else the level's
const RNG_MOD := 2147483647

var stock := PackedFloat32Array()   # the account per element (total)
var seen := PackedByteArray()       # found once (the first one says so)
var run := PackedFloat32Array()     # gathered in this run (end screen)
var owned := {}                     # "k_core.fire" -> true
var active := {}                    # "k_core" -> element index
var dev := false                    # test stock, nothing is written
var changed := false
var save_timer := 0.0
var rng := 51749
var level_main: Array[int] = [1, 6]   # the main elements of the level (Campaign; the Versunkener Tempel: ice, darkness)

func _init() -> void:
	stock.resize(COUNT)
	seen.resize(COUNT)
	run.resize(COUNT)

func setup(seed_value: int) -> void:
	rng = 51749 + (absi(seed_value) * 104729) % (RNG_MOD - 51750)

## The element of a particle: any of the seven alike (element_roll, its own generator).
func roll() -> int:
	rng = (rng * 16807) % RNG_MOD
	return mini(COUNT - 1, int(floorf(float(rng) / RNG_MOD * COUNT)))

## The test stock (element_load "dev"): 5000 of each, all found, nothing written.
func set_dev() -> void:
	dev = true
	for e in COUNT:
		stock[e] = DEV_STOCK
		seen[e] = 1

func begin_run() -> void:
	for e in COUNT:
		run[e] = 0.0

func total() -> float:
	var s := 0.0
	for e in COUNT:
		s += stock[e]
	return s

func run_total() -> float:
	var s := 0.0
	for e in COUNT:
		s += run[e]
	return s

## A particle was picked up (element_gain): the account of its element and the count of the run.
func gain(sim, el: int, v: float) -> void:
	if el < 0 or el >= COUNT or v <= 0.0:
		return
	stock[el] += v
	run[el] += v
	changed = changed or not dev
	if seen[el] == 0:
		seen[el] = 1
		sim.emit({"t": "element_seen", "el": el, "name": NAMES[el]})

static func key(group: String, el: int) -> String:
	return group + "." + IDS[clampi(el, 0, COUNT - 1)]

func is_owned(group: String, el: int) -> bool:
	return el >= 0 and el < COUNT and owned.has(key(group, el))

## The version a stage plays (talent_big_active): an element index, -1 for none.
func active_of(group: String) -> int:
	var el := int(active.get(group, -1))
	return el if is_owned(group, el) else -1

## "" when the version can be bought now, else the reason (talent_big_block_reason).
func buy_reason(reached: bool, group: String, el: int) -> String:
	if el < 0 or el >= COUNT:
		return "Unbekanntes Element"
	if is_owned(group, el):
		return "Bereits erworben"
	if not reached:
		return "Erst alle Raenge der Stufe lernen"
	if stock[el] < COST:
		return "Zu wenig %s-Partikel (%d von %d)" % [NAMES[el], int(stock[el]), int(COST)]
	return ""

## Buys a version (talent_big_buy): the first one of a stage starts working at once.
func buy(sim, reached: bool, group: String, el: int) -> bool:
	if buy_reason(reached, group, el) != "":
		return false
	stock[el] -= COST
	owned[key(group, el)] = true
	if active_of(group) < 0:
		active[group] = el
	changed = changed or not dev
	sim.emit({"t": "element_version", "group": group, "el": el, "name": NAMES[el]})
	return true

## Switches the version (talent_big_set_active): free and immediate; -1 switches the stage off.
func set_active(group: String, el: int) -> bool:
	if el < 0:
		active.erase(group)
	elif not is_owned(group, el):
		return false
	else:
		active[group] = el
	changed = changed or not dev
	return true

## Time to write: every 20 seconds while something changed (element_step save_interval).
func due(dt: float) -> bool:
	if not changed or dev:
		save_timer = 0.0
		return false
	save_timer += dt
	return save_timer >= Account.SAVE_INTERVAL

func snapshot() -> Dictionary:
	changed = false
	save_timer = 0.0
	var st := {}
	var sn := []
	for e in COUNT:
		st[IDS[e]] = stock[e]
		if seen[e] != 0:
			sn.append(IDS[e])
	return {"stock": st, "seen": sn, "owned": owned.keys(), "active": active.duplicate()}

## Reads a written account; a broken or missing file gives an empty one.
func load_from(data: Dictionary) -> void:
	var st: Dictionary = data.get("stock", {}) if data.get("stock", {}) is Dictionary else {}
	var sn: Array = data.get("seen", []) if data.get("seen", []) is Array else []
	for e in COUNT:
		stock[e] = maxf(0.0, float(st.get(IDS[e], 0.0)))
		seen[e] = 1 if sn.has(IDS[e]) else 0
	owned.clear()
	var ow: Array = data.get("owned", []) if data.get("owned", []) is Array else []
	for k in ow:
		var parts := String(k).split(".")
		if parts.size() == 2 and IDS.has(parts[1]):
			owned[String(k)] = true
	active.clear()
	var ac: Dictionary = data.get("active", {}) if data.get("active", {}) is Dictionary else {}
	for g in ac:
		var el := int(ac[g])
		if is_owned(String(g), el):
			active[String(g)] = el
	changed = false
	begin_run()

## The elements a fallen boss scatters (element_boss_elements): its identity, else the level's main elements.
static func boss_elements(key_name: String, level_els: Array) -> Array:
	return BOSS_ELEMENTS.get(key_name, level_els)
