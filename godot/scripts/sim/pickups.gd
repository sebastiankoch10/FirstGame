class_name Pickups
extends RefCounted
## What the fallen leave beside experience (run_pickups of the GameMaker version): rarely a healing potion, a bomb or
## a magnet; an elite always leaves something. The potion heals a quarter of her life, the bomb fells every ordinary
## enemy in the picture and takes a quarter of an elite's life, the magnet pulls every particle of experience to her.
## Own random numbers, so the stream of the run stays as it is. An elite leaves a chest at most once a minute: touched,
## it opens a free choice like a level-up (ObjectChest, handle_chest_selection). A rune (Runes) lies here too:
## touched, it opens the window of its sockets.

const HEAL_CHANCE := 0.0025
const BOMB_CHANCE := 0.0012
const MAGNET_CHANCE := 0.0008
const GAP := {"heal": 20.0, "bomb": 30.0, "magnet": 45.0, "chest": 60.0}
const HEAL_SHARE := 0.25
const ELITE_HIT_SHARE := 0.25
const RADIUS := 28.0
const MAX_EACH := 3

var list: Array = []              # {kind, x, y, id}
var rng_state := 1
var last := {"heal": -1000.0, "bomb": -1000.0, "magnet": -1000.0, "chest": -1000.0}
var dropped := {"heal": 0, "bomb": 0, "magnet": 0, "chest": 0}
var taken := {"heal": 0, "bomb": 0, "magnet": 0, "chest": 0, "rune": 0}
var bomb_hits := 0
var next_id := 1

func setup(seed_value: int) -> void:
	rng_state = (seed_value * 7919 + 104729) % 2147483646 + 1

func _random() -> float:
	rng_state = (rng_state * 16807) % 2147483647
	return float(rng_state) / 2147483647.0

## A fallen enemy may leave something.
func drop(sim, x: float, y: float, elite: bool) -> void:
	if sim.over:
		return
	var t: float = sim.time
	if elite:
		if sim.runes.elite(sim, x, y):
			return
		if t - float(last["chest"]) >= float(GAP["chest"]):
			place(sim, "chest", x, y, true)
			return
		var r := _random()
		place(sim, "heal" if r < 0.4 else ("bomb" if r < 0.75 else "magnet"), x, y, true)
		return
	var r2 := _random()
	var kind := ""
	if r2 < HEAL_CHANCE:
		kind = "heal"
	elif r2 < HEAL_CHANCE + BOMB_CHANCE:
		kind = "bomb"
	elif r2 < HEAL_CHANCE + BOMB_CHANCE + MAGNET_CHANCE:
		kind = "magnet"
	if kind != "" and t - float(last[kind]) >= float(GAP[kind]):
		place(sim, kind, x, y)

## Places a pickup; at most three potions or bombs lie at once unless forced. `more` adds fields (which rune).
## count: it counts as a drop of its kind (its gap and the totals); not the chest and the magnet of a place of the run,
## which the template creates directly (run_progress: ObjectChest, magnet_drop).
func place(sim, kind: String, x: float, y: float, forced: bool = false, more: Dictionary = {}, count: bool = true) -> bool:
	if (kind == "heal" or kind == "bomb") and not forced:
		var same := 0
		for p in list:
			if p["kind"] == kind:
				same += 1
		if same >= MAX_EACH:
			return false
	var play: Rect2 = sim.map.play
	var p := {"kind": kind, "x": clampf(x, play.position.x + 32.0, play.end.x - 32.0), "y": clampf(y, play.position.y + 32.0, play.end.y - 32.0), "id": next_id}
	p.merge(more)
	list.append(p)
	next_id += 1
	if count:
		last[kind] = sim.time
		dropped[kind] += 1
	sim.emit({"t": "pickup_drop", "kind": kind, "x": p["x"], "y": p["y"], "rune": p.get("rune", "")})
	return true

## What a main boss always leaves beside its chest (user 26.12.2026): a magnet for all the experience that still lies on
## the map, and three potions. They count for no gap and no total.
func gifts(sim, at: Vector2) -> void:
	var spots: Array = [["magnet", Vector2(-95, 30)], ["heal", Vector2(80, 46)], ["heal", Vector2(118, 8)], ["heal", Vector2(96, -34)]]
	for g in spots:
		var p: Vector2 = at + g[1]
		for k in 12:
			if Form.open(sim, p.x, p.y, 14.0):
				break
			p = at + Vector2(U.ldx(70.0 + k * 6.0, k * 67.0), U.ldy(70.0 + k * 6.0, k * 67.0))
		place(sim, g[0], p.x, p.y, true, {}, false)

func step(sim) -> void:
	var hero: Hero = sim.hero
	var i := list.size() - 1
	while i >= 0:
		var p: Dictionary = list[i]
		if U.pdist(p["x"], p["y"], hero.x, hero.y - 6.0) <= RADIUS:
			if p["kind"] == "rune" and not sim.runes.can_take(sim):
				i -= 1
				continue
			if p["kind"] in ["chest", "rune"] and not sim.progress.choice.is_empty():   # one window at a time
				i -= 1
				continue
			list.remove_at(i)
			_take(sim, p)
		i -= 1

func _take(sim, p: Dictionary) -> void:
	var hero: Hero = sim.hero
	var kind: String = p["kind"]
	taken[kind] += 1
	var amount := 0.0
	match kind:
		"heal":
			amount = maxf(0.0, minf(hero.max_hp - hero.hp, hero.max_hp * HEAL_SHARE)) * hero.heal_mult
			hero.hp += amount
		"bomb":
			var H: Horde = sim.horde
			var view := U.view_rect(hero.x, hero.y, 0.0)
			for k in H.count:
				if H.hp[k] <= 0.0 or not view.has_point(Vector2(H.x[k], H.y[k])):
					continue
				if H.is_elite(k):
					H.hp[k] = maxf(1.0, H.hp[k] - H.max_hp[k] * ELITE_HIT_SHARE)
				else:
					H.hp[k] = 0.0
				H.flash[k] = 1.0
				H.last_kind[k] = 1
				H.last_dir[k] = U.pdir(hero.x, hero.y, H.x[k], H.y[k])
				amount += 1.0
			bomb_hits += int(amount)
		"magnet":
			sim.progress.magnet()
		"chest":
			sim.progress.open_choice(sim, "chest")
		"rune":
			sim.runes.pick_up(sim, p)
	sim.emit({"t": "pickup", "kind": kind, "x": hero.x, "y": hero.y, "amount": amount, "rune": p.get("rune", "")})
