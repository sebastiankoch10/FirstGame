class_name FoePacks
extends RefCounted
## Blue and yellow packs after Diablo and Path of Exile (user 26.12.2026: "wie in Diablo, in Path of Exile, Blue und
## Yellow Packs, dass sie die Faehigkeit bekommen, die alle Packs haben"). The horde itself only walks and strikes.
## Now and then one of its troops is a pack, and what a pack can do comes out of one pool that fits every monster:
##  - blue: a group of one kind of monster, everybody has the same one ability and three times the life
##  - yellow: a strong leader (the elite of the run) with two abilities, three from minute 15, and its followers, who
##    share its first one
## The abilities belong to the pack, not to the figure: a new monster needs nothing of its own. What strikes out of the
## ground or the sky is a block of Hazards with "foe" = "pk_<ability>" (drawn by PackCraft); it runs on one clock for the
## whole pack, so a large pack does not strike more often than a small one. The table: docs/Design/Kampf & Begegnungen.md 7.

const BLUE := 1
const YELLOW := 2

## blue: a whole pack may have it (else only a leader). every: seconds between two strikes of a pack; warn: seconds
## until it strikes, r: how large it is (as drawn), stay: seconds it lies there, hit: share of the damage of who has it.
const POOL := {
	"fire": {"name": "Feuerspur", "blue": true, "warn": 0.35, "r": 22.0, "stay": 2.6, "hit": 0.3},
	"blast": {"name": "Explosiv", "blue": true, "warn": 1.0, "r": 44.0, "hit": 1.0},
	"storm": {"name": "Gewitter", "blue": true, "every": 2.0, "warn": 0.85, "r": 32.0, "hit": 1.0},
	"ice": {"name": "Eiskristalle", "blue": true, "every": 4.4, "warn": 1.4, "r": 46.0, "hit": 1.0},
	"venom": {"name": "Giftlachen", "blue": true, "every": 1.3, "warn": 0.5, "r": 36.0, "stay": 4.0, "hit": 0.3},
	"fast": {"name": "Rasend", "blue": true, "pace": 1.6},
	"shield": {"name": "Schild", "blue": true, "share": 0.6},
	"beam": {"name": "Drehstrahl", "blue": false, "every": 8.5, "warn": 1.1, "r": 210.0, "wide": 18.0, "stay": 5.0, "turn": 300.0, "hit": 0.8},
	"guard": {"name": "Waechter", "blue": false},
	"caller": {"name": "Rufer", "blue": false, "every": 6.0},
}
const BLUE_FROM := 40.0           # the first blue pack; then one every BLUE_GAP seconds (at the start of a run, at its end)
const BLUE_GAP := [26.0, 15.0]
const BLUE_MAX := 3               # so many live at once at most
const BLUE_SIZE := [6, 9]
const BLUE_LIFE := 3.0
const YELLOW_FROM := 120.0        # the rhythm of the elites as it was
const YELLOW_GAP := [55.0, 40.0]
const YELLOW_SIZE := [5, 8]       # followers
const FOLLOWER_LIFE := 2.0
const THREE_FROM := 900.0         # a leader has three abilities from here on
const TICK := 0.1
const REACH := 430.0              # a pack strikes when one of it is that near and in the picture
const SHOW := 560.0               # farther away it leaves nothing on the ground
const FIRE_CELL := 30.0           # one flame for each such piece of ground, however many walk over it
const FIRE_MAX := 42
const GROUND_TICK := 0.5          # fire and venom hurt this often, no matter how many of them she stands in
const CALL_AT := 74.0             # the called rise so far from the leader, outside its group
const LEAD := 1.3                 # what a leader strikes with is larger
const PAD := FoeAttacks.PAD

var on := true
var packs := {}                   # number -> {id, sort, abils, lead, sign, n, x, y, near, clock, called, members}
var blue_next := BLUE_FROM
var yellow_next := YELLOW_FROM
var made := {BLUE: 0, YELLOW: 0}
var struck := {}                  # ability -> how often it struck (tests, measurements)
var _next := 1
var _t := 0.0
var _hot := {}                    # piece of ground -> second until which it burns
var _bags := {}                   # the abilities still to be drawn, so every one comes before one comes twice

## No packs any more: who is still there is an enemy like the others.
func clear(sim) -> void:
	packs.clear()
	_hot.clear()
	for i in sim.horde.count:
		sim.horde.pack[i] = 0

## She gets up again: what burned is out, the packs that are left stay packs.
func put_out() -> void:
	_hot.clear()

# ---------------------------------------------------------------- how a pack comes

## Whether the next troop is a pack: BLUE, YELLOW or 0.
func due(sim) -> int:
	if not on:
		return 0
	if sim.clock() >= yellow_next:
		return YELLOW
	if sim.clock() >= blue_next and living(BLUE) < BLUE_MAX:
		return BLUE
	return 0

func living(sort: int) -> int:
	var n := 0
	for P in packs.values():
		n += int(P["sort"] == sort)
	return n

## How many come, the leader included, and what they are: a pack is of one kind.
func size_of(sim, sort: int) -> int:
	var span: Array = BLUE_SIZE if sort == BLUE else YELLOW_SIZE
	return sim.rng.randi_range(span[0], span[1]) + (1 if sort == YELLOW else 0)

func kind_of(sim) -> int:
	var roll: float = sim.rng.randf()
	return Horde.K_WARRIOR if roll < 0.6 else (Horde.K_SCOUT if roll < 0.82 else Horde.K_GUARD)

## A pack in place of a troop of the inflow, outside the picture (Population._inflow), at most `room` enemies. Returns
## how many came.
func bring(sim, view: Rect2, sort: int, mid: float, spread: float, room: int) -> int:
	var H: Horde = sim.horde
	var Q: Population = sim.population
	var n := mini(size_of(sim, sort), room)
	var c := Q._place(sim, view, n, mid, spread)
	if c.x < 0.0:
		return 0
	var troop := Q._new_troop(c, n)
	var kd := kind_of(sim)
	var keep := view.grow(18.0)
	var turn: float = sim.rng.randf() * 360.0
	var who: Array = []
	for k in n:
		var p := Population._spot(c, k, turn)
		if sim.map.spawn_ok(p.x, p.y) and not keep.has_point(p):
			who.append(H.spawn_kind(sim, p.x, p.y, kd))
	if who.is_empty():
		return 0
	make(sim, who, sort)
	for i in who:
		H.troop[i] = troop
	return who.size()

## Turns the enemies `who` (indices, the first leads a yellow pack) into a pack. abils: its abilities, else drawn.
func make(sim, who: Array, sort: int, abils: Array = [], announce: bool = true) -> Dictionary:
	var H: Horde = sim.horde
	var A := abils if not abils.is_empty() else draw(sim, sort)
	var share := clampf(sim.clock() / 1800.0, 0.0, 1.0)
	if sort == YELLOW and sim.clock() >= yellow_next:         # one that comes out of turn (a circle of waves) leaves the clock alone
		yellow_next = sim.clock() + lerpf(YELLOW_GAP[0], YELLOW_GAP[1], share)
	elif sort == BLUE and sim.clock() >= blue_next:
		blue_next = sim.clock() + lerpf(BLUE_GAP[0], BLUE_GAP[1], share)
	var P := {"id": _next, "sort": sort, "abils": A, "lead": 0, "sign": 0, "n": who.size(), "x": 0.0, "y": 0.0, "near": INF, "clock": {}, "called": 0, "members": []}
	_next += 1
	made[sort] += 1
	for a in A:
		P["clock"][a] = sim.time + float(POOL[a].get("every", 0.0)) * 0.4
	for k in who.size():
		var i: int = who[k]
		H.pack[i] = P["id"]
		if sort == YELLOW and k == 0:
			H.elite_index += 1
			H.make_elite(sim, i, H.elite_index, A, announce)
			P["lead"] = H.ids[i]
			continue
		H.max_hp[i] *= BLUE_LIFE if sort == BLUE else FOLLOWER_LIFE
		H.hp[i] = H.max_hp[i]
		H.hp_trail[i] = H.hp[i]
		if sort == YELLOW and H.kind[i] <= Horde.K_GUARD:
			H.speed[i] = Horde.BASE[H.kind[i]][2]      # they keep up with their leader, who walks at its full pace
		if A[0] == "fast":
			H.speed[i] *= float(POOL["fast"]["pace"])
		if A[0] == "shield":
			H.shield_max[i] = H.max_hp[i] * float(POOL["shield"]["share"])
			H.shield[i] = H.shield_max[i]
	packs[P["id"]] = P
	_gather(sim)
	return P

## The abilities of a new pack: every one of the pool comes before one comes again. The first of a leader is one its
## followers can share.
func draw(sim, sort: int) -> Array:
	var out: Array = [_from_bag(sim, "blue", out_of(true), [])]
	if sort == YELLOW:
		for k in 2 if sim.clock() >= THREE_FROM else 1:
			out.append(_from_bag(sim, "yellow", out_of(false), out))
	return out

static func out_of(blue: bool) -> Array:
	return POOL.keys().filter(func(a): return not blue or POOL[a]["blue"])

func _from_bag(sim, name: String, all: Array, but: Array) -> String:
	var bag: Array = _bags.get(name, [])
	var left := bag.filter(func(a): return not but.has(a))
	if left.is_empty():
		bag = all.duplicate()
		left = bag.filter(func(a): return not but.has(a))
	var a: String = left[sim.rng.randi_range(0, left.size() - 1)]
	bag.erase(a)
	_bags[name] = bag
	return a

func sort_of(id: int) -> int:
	return packs[id]["sort"] if packs.has(id) else 0

## Whether enemy i has the ability: a leader has all of its pack, the others the first.
func has(sim, i: int, abil: String) -> bool:
	var P = packs.get(sim.horde.pack[i])
	if P == null:
		return false
	return P["abils"][0] == abil or (sim.horde.ids[i] == P["lead"] and (P["abils"] as Array).has(abil))

# ---------------------------------------------------------------- what a pack does

func step(sim) -> void:
	if packs.is_empty():
		return
	_t += U.DT
	if _t < TICK:
		return
	_t -= TICK
	_gather(sim)
	for key in _hot.keys():
		if float(_hot[key]) <= sim.time:
			_hot.erase(key)
	for P in packs.values():
		for a in P["abils"]:
			_act(sim, P, a)

## Who is left of each pack, where it stands and who carries its name.
func _gather(sim) -> void:
	var H: Horde = sim.horde
	for P in packs.values():
		(P["members"] as Array).clear()
	var falling := {}                                  # who has just died still counts: it may be explosive (fell)
	for i in H.count:
		if H.pack[i] != 0 and packs.has(H.pack[i]):
			if H.hp[i] > 0.0:
				(packs[H.pack[i]]["members"] as Array).append(i)
			else:
				falling[H.pack[i]] = true
	for id in packs.keys():
		var P: Dictionary = packs[id]
		var M: Array = P["members"]
		if M.is_empty():
			P["near"] = INF
			if not falling.has(id):
				packs.erase(id)
			continue
		P["n"] = M.size()
		var sx := 0.0
		var sy := 0.0
		var near := INF
		var named := false
		for i in M:
			sx += H.x[i]
			sy += H.y[i]
			near = minf(near, U.pdist(H.x[i], H.y[i], sim.hero.x, sim.hero.y))
			named = named or H.ids[i] == P["sign"]
		P["x"] = sx / M.size()
		P["y"] = sy / M.size()
		P["near"] = near
		if not named:                                  # the one nearest to the middle carries the name on
			var best := INF
			for i in M:
				var d := U.pdist(H.x[i], H.y[i], P["x"], P["y"])
				if d < best:
					best = d
					P["sign"] = H.ids[i]

## The members who have the ability: all, or the leader alone when it is not the first.
func _who(sim, P: Dictionary, a: String) -> Array:
	if P["abils"][0] == a:
		return P["members"]
	return (P["members"] as Array).filter(func(i): return sim.horde.ids[i] == P["lead"])

func _act(sim, P: Dictionary, a: String) -> void:
	var D: Dictionary = POOL[a]
	if a == "fire":
		for i in _who(sim, P, a):
			_burn(sim, i, D)
		return
	if not D.has("every") or P["near"] > REACH or sim.time < float(P["clock"][a]):
		return
	var H: Horde = sim.horde
	var by := -1                                       # the nearest who can act: nobody strikes in ice or in fear
	var best := INF
	for i in _who(sim, P, a):
		var d := U.pdist(H.x[i], H.y[i], sim.hero.x, sim.hero.y)
		if d < best and d <= REACH and H.hit_stun[i] <= 0.0 and H.fear_until[i] <= sim.time and H.visible(i):
			best = d
			by = i
	if by < 0:
		return
	P["clock"][a] = sim.time + float(D["every"])
	struck[a] = int(struck.get(a, 0)) + 1
	var great := H.is_elite(by)
	match a:
		"storm":
			_strike(sim, by, a, sim.hero.x, sim.hero.y, great)
			for k in 2 if great else 1:
				_beside(sim, by, a, 70.0, 150.0, great)
		"ice":
			_beside(sim, by, a, 0.0, 26.0, great)
			for k in 3 if great else 2:
				_beside(sim, by, a, 100.0, 170.0, great)
		"venom":
			var all := _who(sim, P, a).filter(func(i): return U.pdist(H.x[i], H.y[i], sim.hero.x, sim.hero.y) < REACH)
			var i: int = all[sim.rng.randi_range(0, all.size() - 1)]
			_ground(sim, i, a, H.x[i], H.y[i], float(D["r"]) * (LEAD if H.is_elite(i) else 1.0))
		"beam":
			_beam(sim, by, D)
		"caller":
			_call(sim, P, by)

## The ground burns where it walks, once for each piece of ground.
func _burn(sim, i: int, D: Dictionary) -> void:
	var H: Horde = sim.horde
	if absf(H.x[i] - sim.hero.x) > SHOW or absf(H.y[i] - sim.hero.y) > SHOW or H.lift[i] > 0.0:
		return
	var key := Vector2i(int(H.x[i] / FIRE_CELL), int(H.y[i] / FIRE_CELL))
	if _hot.has(key) or _hot.size() >= FIRE_MAX:
		return
	_hot[key] = sim.time + float(D["stay"])
	_ground(sim, i, "fire", H.x[i], H.y[i], float(D["r"]) * (LEAD if H.is_elite(i) else 1.0))

## Fire or venom that lies there a while. All of it together hurts once in GROUND_TICK ("tick", Hazards._touch).
func _ground(sim, i: int, a: String, x: float, y: float, r: float) -> void:
	var D: Dictionary = POOL[a]
	sim.hazards.circle(0, "pk_" + a, x, y - Hazards.FEET, r + PAD, D["warn"], D["stay"], sim.horde.dmg[i] * float(D["hit"]), D["name"],
		{"floor": 0.0, "hit_once": false, "interval": GROUND_TICK, "tick": "pack_ground", "quiet": true, "foe": "pk_" + a, "drawn": r})

## One strike at (x, y) by enemy i.
func _strike(sim, i: int, a: String, x: float, y: float, great: bool = false) -> void:
	var D: Dictionary = POOL[a]
	var r := float(D["r"]) * (LEAD if great else 1.0)
	sim.hazards.circle(0, "pk_" + a, x, y - Hazards.FEET, r + PAD, D["warn"], 0.1, sim.horde.dmg[i] * float(D["hit"]), D["name"],
		{"floor": Hero.HURT_BULLET, "quiet": true, "foe": "pk_" + a, "by": sim.horde.ids[i], "drawn": r})

## ... beside her, between `from` and `to` away, where the ground is free.
func _beside(sim, i: int, a: String, from: float, to: float, great: bool) -> void:
	var w: float = sim.rng.randf() * 360.0
	var d: float = sim.rng.randf_range(from, to)
	var x: float = sim.hero.x + U.ldx(d, w)
	var y: float = sim.hero.y + U.ldy(d, w)
	if not sim.map.blocked(x, y, 6.0):
		_strike(sim, i, a, x, y, great)

## A beam out of a crystal beside her: it turns slowly round it.
func _beam(sim, i: int, D: Dictionary) -> void:
	var from: float = sim.rng.randf() * 360.0
	for k in 8:                                        # a free place beside her
		var w := from + k * 45.0
		var x: float = sim.hero.x + U.ldx(118.0, w)
		var y: float = sim.hero.y + U.ldy(118.0, w)
		if sim.map.blocked(x, y, 10.0):
			continue
		var h: Dictionary = sim.hazards.add(0, "line", "pk_beam", x, y - Hazards.FEET, D["warn"], D["stay"], sim.horde.dmg[i] * float(D["hit"]), Hero.HURT_BULLET, D["name"],
			{"r": D["r"], "angle": w + 90.0, "width": float(D["wide"]) + PAD * 2.0, "hit_once": false, "interval": 0.7, "quiet": true, "foe": "pk_beam",
			"by": sim.horde.ids[i], "drawn": D["wide"]})
		h["sweep_from"] = w + 90.0                      # it begins across the line to her
		h["sweep_to"] = w + 90.0 + float(D["turn"]) * (1.0 if sim.rng.randi_range(0, 1) == 0 else -1.0)
		return

## A leader calls others out of the ground (as the calling elite did).
func _call(sim, P: Dictionary, i: int) -> void:
	var H: Horde = sim.horde
	if int(P["called"]) >= Horde.CALL_MAX:
		return
	var at: Array = []
	for n in Horde.CALL_N:
		var a: float = n * 360.0 / Horde.CALL_N + int(P["called"]) * 29.0
		var cx := H.x[i] + U.ldx(CALL_AT, a)
		var cy := H.y[i] + U.ldy(CALL_AT, a)
		if sim.map.spawn_ok(cx, cy):
			H.spawn_base(sim, cx, cy, "")
			at.append(Vector2(cx, cy))
			P["called"] += 1
	sim.emit({"t": "elite_call", "x": H.x[i], "y": H.y[i], "at": at})

## Enemy i has fallen (Horde._deaths): who is explosive bursts a moment later where it lies.
func fell(sim, i: int) -> void:
	if has(sim, i, "blast"):
		struck["blast"] = int(struck.get("blast", 0)) + 1
		_strike(sim, i, "blast", sim.horde.x[i], sim.horde.y[i], sim.horde.is_elite(i))
