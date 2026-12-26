class_name Elements
extends RefCounted
## The element containers of a run (K71 of the GameMaker version, scripts/elements: element_orb_*; Progression &
## Builds "Elementarbehaeltnisse"): one for each of the seven elements. An element orb picked up gives the container
## of its element a charge; every charge gives one ability its element in the drag menu (Abilities.give_element), the
## last one empties the container visibly. Charges add up.
## Where the orbs come from: every boss leaves one of a random element (minutes 5, 10, ... 30). Until the bosses stand
## (package 3) an orb falls beside her at minutes 5, 10, 15, 20 and 25, as those bosses would leave it (interim,
## DECISIONS 21.12.2026).

const COUNT := 7
const DRAIN_S := 0.7              # ELEMENT_DRAIN_S: the liquid of an emptied container sinks this long
const PULSE_S := 4.0              # element_config().hud_seconds: a container glows this long after a charge came
const ORB_EVERY := 300.0          # a boss every five minutes
const ORB_NEAR := 70.0            # interim: the orb falls this far from her
const RNG_MOD := 2147483647

var orbs := PackedInt32Array()    # charges per element
var drain := PackedFloat32Array()
var pulse := PackedFloat32Array()
var granted := 0                  # orbs taken in this run (orbs_done)
var spent := 0
var rng := 90211
var next_orb := -1.0              # second of the run of the next interim orb (-1: not set yet)
var interim := true               # the interim source drops orbs (off in tests that place their own)
var weapon_el := -1               # K85: the orb in the socket of her weapon (this run): the element of every hit the talents give none

func _init() -> void:
	orbs.resize(COUNT)
	drain.resize(COUNT)
	pulse.resize(COUNT)

func setup(seed_value: int) -> void:
	rng = 90211 + (absi(seed_value) * 7919) % (RNG_MOD - 90212)

## The element of a boss orb: any of the seven alike (element_orb_roll, own generator).
func roll() -> int:
	rng = (rng * 16807) % RNG_MOD
	return mini(COUNT - 1, int(floorf(float(rng) / RNG_MOD * COUNT)))

func count(el: int) -> int:
	return orbs[clampi(el, 0, COUNT - 1)]

## The containers with at least one charge, in the order of the elements.
func full() -> Array:
	var out: Array = []
	for i in COUNT:
		if orbs[i] > 0:
			out.append(i)
	return out

## How full a container looks: 1 with a charge, sinking while it empties, 0 else.
func fill(el: int) -> float:
	if orbs[el] > 0:
		return 1.0
	var k := drain[el] / DRAIN_S
	return k * k

## A charge of element `el` arrives (an orb picked up).
func grant(sim, el: int) -> void:
	el = clampi(el, 0, COUNT - 1)
	orbs[el] += 1
	granted += 1
	pulse[el] = 1.0
	sim.emit({"t": "orb_grant", "el": el, "n": orbs[el], "name": AbilityData.element_name(el)})

## A charge went onto an ability; false without one.
func spend(el: int) -> bool:
	if el < 0 or el >= COUNT or orbs[el] <= 0:
		return false
	orbs[el] -= 1
	spent += 1
	if orbs[el] == 0:
		drain[el] = DRAIN_S
	return true

## Links element `el` to place `slot` of the build (0-2 active, 3-5 passive): spends a charge and gives the ability
## its element (edrag_link). False when the container is empty or the ability cannot take it.
## `socket` (K85): 0 the first socket, 1 the second of an active ability, -1 where it goes by itself
## (Abilities.socket_for). The place after the abilities is her weapon (weapon_slot): its one socket.
func link(sim, slot: int, el: int, socket: int = -1) -> bool:
	if el < 0 or el >= COUNT or orbs[el] <= 0:
		return false
	if slot == weapon_slot():
		if weapon_el == el:
			return false
		var was := weapon_el
		weapon_el = el
		spend(el)
		sim.emit({"t": "weapon_orb", "el": el, "old": was, "x": sim.hero.x, "y": sim.hero.y})
		return true
	var f: Form = sim.abilities.at_slot(slot)
	if f == null or not sim.abilities.can_take(f, el, socket):
		return false
	sim.abilities.give_element(sim, f, el, socket)
	spend(el)
	return true

## The place of her weapon in the drag menu: after the active and the passive ones (K85).
static func weapon_slot() -> int:
	return AbilityData.slots(true) + AbilityData.slots(false)

func step(sim) -> void:
	for i in COUNT:
		pulse[i] = maxf(0.0, pulse[i] - U.DT / PULSE_S)
		drain[i] = maxf(0.0, drain[i] - U.DT)
	if not interim:
		return
	if next_orb < 0.0:
		next_orb = (floorf(sim.time / ORB_EVERY) + 1.0) * ORB_EVERY
	if sim.time >= next_orb:
		var slot := int(roundf(next_orb / ORB_EVERY)) - 1
		next_orb += ORB_EVERY
		if sim.time < Sim.RUN_SECONDS and not sim.bosses.covers_slot(slot):     # a boss of that slot drops its own
			drop(sim, roll())

## An orb falls beside her: in front of her where the ground is free, else to a side. choice: picking it up opens the
## choice of three elements (element_orb_drop with _choice: the events of a generated map, MapEvents).
func drop(sim, el: int, choice: bool = false) -> void:
	var hero: Hero = sim.hero
	var px := hero.x
	var py := hero.y + 30.0
	for k in 8:
		var a: float = hero.facing + k * 45.0
		var qx := hero.x + U.ldx(ORB_NEAR, a)
		var qy := hero.y + U.ldy(ORB_NEAR, a)
		if Form.open(sim, qx, qy, 20.0):
			px = qx
			py = qy
			break
	drop_at(sim, px, py, el, choice)

## An orb at a given place (the middle of a wave circle).
func drop_at(sim, x: float, y: float, el: int, choice: bool = false) -> void:
	if sim.runes.on:                   # the trial of the runes: a rune lies there instead
		sim.runes.drop_at(sim, x, y)
		return
	sim.pickups.place(sim, "orb", x, y, true, {"el": el, "choice": true} if choice else {"el": el})

## The three elements of a choice (element_choice_open): the orb's own first, two others of the seven drawn with the
## generator of the elements.
func choice_of(first: int) -> Array:
	var pool: Array = []
	for i in COUNT:
		if i != first:
			pool.append(i)
	var els: Array = [clampi(first, 0, COUNT - 1)]
	while els.size() < 3 and not pool.is_empty():
		rng = (rng * 16807) % RNG_MOD
		var k := mini(pool.size() - 1, int(floorf(float(rng) / RNG_MOD * pool.size())))
		els.append(pool[k])
		pool.remove_at(k)
	return els

## Numbers that change with every difference (two runs with the same seed must agree).
func state() -> Array:
	return [Array(orbs), granted, spent, rng, weapon_el]
