class_name Places
extends RefCounted
## The places of a run (run_progress of the GameMaker version, user 29.11. and 01.12.2026): twelve places that lie
## elsewhere in every run, one in each of 4 x 3 regions of the map, of seven kinds: two hidden chests, two ruins, two
## elite guards, two altars, a spring, a shrine and two camps. A place is found when she comes close. Ruin, altar,
## spring, shrine and camp are explored by standing in them for a moment and give their reward; a chest opens a choice
## like a level-up; a guard is a guardian with its escorts that rest until harmed (Horde.make_guardian) and leaves a
## chest. The places with a piece in the kit of the world stand as that piece (stage "sites"; its islands block feet).
## Two goals of the run from a pool, each worth experience of the account. The explored cells of the map (the map of
## part 4 shows them). Own random numbers (Park-Miller), so the stream of the run stays as it is; a real game adds the
## clock to the seed. Off unless switched on (run_progress_enabled: main.gd for a game and its pictures, not the boss
## test; tests by hand). All counts and rewards are the untested first values of the template.

const CELL := 160.0               # RP_CELL: cells of the explored map
const REVEAL := 520.0
const DISCOVER := 380.0
const MARGIN := 320.0
const START_GAP := 700.0
const GAP := 420.0
const REGIONS := Vector2i(4, 3)
const KINDS := [["chest", 2], ["ruin", 2], ["guard", 2], ["altar", 2], ["spring", 1], ["shrine", 1], ["camp", 2]]
const GEN_KINDS := [["chest", 3], ["ruin", 2], ["guard", 3], ["altar", 2], ["spring", 2], ["shrine", 2], ["camp", 2]]   # gen_counts: a generated map is larger
const EXPLORE := ["ruin", "altar", "spring", "shrine", "camp"]
const SPOT_PAD := 100.0           # a place keeps this far from walls and pillars
const HALL_PAD := 200.0           # and this far from the boss place
const RUIN_RADIUS := 95.0
const RUIN_SECONDS := 1.5
const RUIN_PARTICLES := 8
const GUARD_ESCORTS := 3
const ALTAR_SECONDS := 60.0
const ALTAR_HASTE := 0.3
const ALTAR_MOVE := 0.2
const SHRINE_PARTICLES := 16
const BIG_VALUE := 6.0            # element_drop(x, y, el, true, 6, 0): a large particle of a place, no experience
const GOALS := 2
const GOAL_XP := 600.0            # experience of the account for a goal (a run gives no talent points since 30.11.2026)
const KILL_GOAL := 400
const PARTICLE_GOAL := 300
const NAMES := {"ruin": "RUINE", "altar": "ALTAR", "spring": "QUELLE", "shrine": "SCHREIN", "camp": "LAGER"}
# what the picture says when a place is found and when it is done (run_progress_step, run_progress_explored)
const FOUND := {"chest": ["Verborgene Truhe entdeckt", Color8(238, 207, 133)],
	"ruin": ["Ruine entdeckt: betritt sie, um sie zu erkunden", Color8(198, 206, 214)],
	"altar": ["Lichtung mit Altar: tritt heran fuer einen Segen", Color8(200, 230, 255)],
	"spring": ["Eine Quelle: sie heilt dich", Color8(150, 210, 255)],
	"shrine": ["Schrein der Elemente entdeckt", Color8(230, 200, 255)],
	"camp": ["Verlassenes Lager: vielleicht liegt dort noch etwas", Color8(238, 207, 133)],
	"guard": ["Eine Elite-Wache stellt sich dir", Color8(255, 150, 120)]}
const DONE := {"ruin": ["Ruine erkundet", Color8(198, 226, 240)],
	"altar": ["Segen des Altars: schneller fuer 60 s", Color8(200, 230, 255)],
	"spring": ["Die Quelle heilt dich", Color8(150, 210, 255)],
	"camp": ["Im Lager liegen ein Trank und eine Bombe", Color8(238, 207, 133)],
	"guard": ["Elite-Wache besiegt", Color8(255, 206, 120)]}
const GOAL_COL := Color8(150, 226, 150)

var on := false
var clock := 0                    # a real game: the clock joins the seed (run_progress_reset: current_time, get_timer)
var rng := 1
var seeded := false               # the generator starts once a run (run_progress_reset); a new stage goes on with it
var placed := false
var list: Array = []              # {kind, x, y, found, done, t, ref, site}: ref the id of its chest (Pickups) or guardian (Horde)
var goals: Array = []             # {id, text, target, progress, done, base}
var cols := 0
var rows := 0
var explored := PackedByteArray()   # per cell of CELL: 1 where she has been near
var reveal_t := 0.0
var bless_until := -1.0           # the blessing of an altar lasts until this second of the run
var blessed := false
var islands: Array = []           # [x, y, r] of the pieces that stand at the places (the picture builds them there)

## A number in [0, 1) of the run's own generator (run_progress_rand).
func _rand() -> float:
	rng = (rng * 48271) % 2147483647
	return float(rng) / 2147483647.0

func explore_kind(kind: String) -> bool:
	return EXPLORE.has(kind)

## Free spot for a place: off walls and pillars, inside the play area and never in or at the boss place.
func spot_free(sim, x: float, y: float) -> bool:
	return not sim.map.blocked_wide(x, y, SPOT_PAD) and not sim.map.hall.grow(HALL_PAD).has_point(Vector2(x, y))

## The places of the run (run_progress_place): the kinds shuffled, one per region, at a free spot away from the start
## and from each other; a full region lets its place move anywhere.
func place(sim) -> void:
	placed = true
	if not seeded:
		rng = seed_of(sim)
		seeded = true
	list.clear()
	var size := U.size
	cols = int(ceilf(size / CELL))
	rows = cols
	explored.resize(cols * rows)
	explored.fill(0)
	if sim.gen_on:
		_place_gen(sim)
		return
	var kinds: Array = []
	for k in KINDS:
		for n in int(k[1]):
			kinds.append(k[0])
	for k in range(kinds.size() - 1, 0, -1):
		var j := int(_rand() * (k + 1))
		var tk: String = kinds[k]
		kinds[k] = kinds[j]
		kinds[j] = tk
	var rw := (size - 2.0 * MARGIN) / REGIONS.x
	var rh := (size - 2.0 * MARGIN) / REGIONS.y
	var hx: float = sim.map.start.x       # the start of the level, where she stands when the template places them
	var hy: float = sim.map.start.y
	for k in kinds.size():
		var reg := k % (REGIONS.x * REGIONS.y)
		var gx := MARGIN + (reg % REGIONS.x) * rw
		var gy := MARGIN + (reg / REGIONS.x) * rh
		for tries in 500:
			var wide := tries >= 250
			var xx := MARGIN + _rand() * (size - 2.0 * MARGIN) if wide else gx + _rand() * rw
			var yy := MARGIN + _rand() * (size - 2.0 * MARGIN) if wide else gy + _rand() * rh
			xx = float(U.gm_round(xx))
			yy = float(U.gm_round(yy))
			if U.pdist(xx, yy, hx, hy) < START_GAP:
				continue
			var near := false
			for o in list:
				if U.pdist(xx, yy, o["x"], o["y"]) < GAP:
					near = true
			if near or not spot_free(sim, xx, yy):
				continue
			list.append({"kind": kinds[k], "x": xx, "y": yy, "found": false, "done": false, "t": 0.0, "ref": 0, "site": ""})
			break
	_sites(sim)
	_pick_goals(sim)

## A saved run goes on (run_resume_apply, RunSave): its places as they were, not placed anew; a chest or a guard found
## but not taken is found again (what lay there went with the run). The explored land comes back on the same grid.
func resume(sim, D: Dictionary) -> void:
	if not bool(D.get("placed", false)):
		return
	placed = true
	seeded = bool(D.get("seeded", true))
	rng = int(D.get("rng", rng))
	list.clear()
	for o in D.get("pois", []):
		var kind := String(o["kind"])
		var again: bool = bool(o["found"]) and not bool(o["done"]) and (kind == "chest" or kind == "guard")
		list.append({"kind": kind, "x": float(o["x"]), "y": float(o["y"]), "found": bool(o["found"]) and not again,
			"done": bool(o["done"]), "t": float(o.get("t", 0.0)), "ref": 0, "site": ""})
	_sites(sim)
	goals.clear()
	for g in D.get("goals", []):
		goals.append({"id": String(g["id"]), "text": String(g["text"]), "target": int(g["target"]), "progress": int(g.get("progress", 0)),
			"done": bool(g.get("done", false)), "base": int(g.get("base", 0))})
	cols = int(ceilf(U.size / CELL))
	rows = cols
	explored.resize(cols * rows)
	explored.fill(0)
	var ex: Array = D.get("explored", [])
	if int(D.get("cols", 0)) == cols and int(D.get("rows", 0)) == rows and ex.size() == explored.size():
		for i in ex.size():
			explored[i] = int(ex[i])
	bless_until = float(D.get("bless", -1.0))

## The seed of the run (run_progress().seed): the generated maps are made from it too.
func seed_of(sim) -> int:
	return (sim.run_seed * 7919 + clock) % 2147483646 + 1

## A generated map offers its clearings (run_progress_place_gen): more of each kind, the kinds shuffled with the run's
## own generator, one on each clearing.
func _place_gen(sim) -> void:
	var S: Array = sim.map.data["gen"]["sites"]
	var kinds: Array = []
	for k in GEN_KINDS:
		for n in int(k[1]):
			kinds.append(k[0])
	for k in range(kinds.size() - 1, 0, -1):
		var j := int(_rand() * (k + 1))
		var tk: String = kinds[k]
		kinds[k] = kinds[j]
		kinds[j] = tk
	for k in mini(kinds.size(), S.size()):
		list.append({"kind": kinds[k], "x": float(S[k][0]), "y": float(S[k][1]), "found": false, "done": false, "t": 0.0, "ref": 0, "site": ""})
	_sites(sim)
	_pick_goals(sim)

## The pieces of the kit at the places of their kind (run_progress_w3_sites): their islands block feet from the start,
## as there (the picture stands the pieces, WorldView).
func _sites(sim) -> void:
	var S: Dictionary = sim.map.data.get("sites", {})
	islands.clear()
	var area := Rect2()
	for o in list:
		if not S.has(o["kind"]):
			continue
		o["site"] = S[o["kind"]]["p"]
		for I in S[o["kind"]]["islands"]:
			islands.append([o["x"] + float(I[0]), o["y"] + float(I[1]), float(I[2])])
		var r := Rect2(o["x"] - 120.0, o["y"] - 120.0, 240.0, 240.0)
		area = r if area.size == Vector2.ZERO else area.merge(r)
	if islands.is_empty():
		return
	sim.map.add_circles(islands)
	sim.nav.refresh(area)

## Two goals of the run, drawn from the pool with the run's own generator (run_progress_pick_goals); the arenas and wave
## circles of a generated map join the pool there (part 5).
func _pick_goals(sim) -> void:
	var pool: Array = [
		{"id": "guard", "text": "Besiege die Elite-Wache.", "target": 1},
		{"id": "chest", "text": "Oeffne eine verborgene Truhe.", "target": 1},
		{"id": "ruin", "text": "Erkunde eine Ruine.", "target": 1},
		{"id": "explore", "text": "Erkunde vier Orte (Ruine, Altar, Quelle, Schrein, Lager).", "target": 4},
		{"id": "kills", "text": "Besiege %d Monster." % KILL_GOAL, "target": KILL_GOAL},
		{"id": "particles", "text": "Sammle %d Elementarpartikel." % PARTICLE_GOAL, "target": PARTICLE_GOAL}]
	if sim.mev.has("arena"):                       # on a generated map they are the tasks of the stage
		pool.append({"id": "arena", "text": "Bezwinge eine Arena.", "target": 1})
	if sim.mev.has("wave"):
		pool.append({"id": "wave", "text": "Halte einen Wellenkreis.", "target": 1})
	goals.clear()
	while goals.size() < GOALS and pool.size() > 0:
		var i := mini(pool.size() - 1, int(_rand() * pool.size()))
		var g: Dictionary = pool[i]
		g["progress"] = 0
		g["done"] = false
		g["base"] = goal_value(sim, g["id"]) if g["id"] == "kills" or g["id"] == "particles" else 0
		goals.append(g)
		pool.remove_at(i)

func goal_value(sim, id: String) -> int:
	match id:
		"kills":
			return sim.kills
		"particles":
			return int(sim.bank.run_total())
		"arena", "wave":
			return sim.mev.done(id)
		"explore":
			var n := 0
			for o in list:
				if explore_kind(o["kind"]) and o["done"]:
					n += 1
			return n
	var m := 0
	for o in list:
		if o["kind"] == id and o["done"]:
			m += 1
	return m

## The course takes her into the boss place: a guard that still rests is gone, and with it its chest.
func hush() -> void:
	for i in range(list.size() - 1, -1, -1):
		if list[i]["kind"] == "guard" and not list[i]["done"]:
			list.remove_at(i)

func step(sim) -> void:
	if not on or sim.over:
		return
	if not placed:
		place(sim)
	var hero: Hero = sim.hero
	reveal_t -= U.DT
	if reveal_t <= 0.0:
		reveal_t = 0.25
		var c0 := maxi(0, int(floorf((hero.x - REVEAL) / CELL)))
		var c1 := mini(cols - 1, int(floorf((hero.x + REVEAL) / CELL)))
		var r0 := maxi(0, int(floorf((hero.y - REVEAL) / CELL)))
		var r1 := mini(rows - 1, int(floorf((hero.y + REVEAL) / CELL)))
		for yy in range(r0, r1 + 1):
			for xx in range(c0, c1 + 1):
				if U.pdist(hero.x, hero.y, (xx + 0.5) * CELL, (yy + 0.5) * CELL) <= REVEAL:
					explored[yy * cols + xx] = 1
	for o in list:
		var d := U.pdist(hero.x, hero.y, o["x"], o["y"])
		if not o["found"] and d <= DISCOVER:
			o["found"] = true
			match o["kind"]:
				"chest":
					o["ref"] = _chest(sim, o["x"], o["y"])
				"guard":
					o["ref"] = _guard(sim, o["x"], o["y"])
			_say(sim, o, FOUND[o["kind"]], "found")
		if not o["found"] or o["done"]:
			continue
		match o["kind"]:
			"chest":
				if not _lies(sim, o["ref"]):
					o["done"] = true
			"guard":
				var i: int = sim.horde.index_of(o["ref"])
				if i < 0 or sim.horde.hp[i] <= 0.0:
					o["done"] = true
					o["ref"] = _chest(sim, o["x"], o["y"])
					_say(sim, o, DONE["guard"], "done")
			_:
				if d <= RUIN_RADIUS:
					o["t"] += U.DT
					if o["t"] >= RUIN_SECONDS:
						o["done"] = true
						_explored(sim, o)
				else:
					o["t"] = maxf(0.0, o["t"] - U.DT)
	var b: bool = sim.time < bless_until
	if b != blessed:                  # the blessing begins or runs out (talent_equipment_apply)
		blessed = b
		hero.bless_haste = ALTAR_HASTE if b else 0.0
		hero.bless_move = ALTAR_MOVE if b else 0.0
		hero.recompute()
	for g in goals:
		if g["done"]:
			continue
		g["progress"] = mini(int(g["target"]), goal_value(sim, g["id"]) - int(g["base"]))
		if g["progress"] >= g["target"]:
			g["done"] = true
			sim.account.add(sim, GOAL_XP, sim.level_xp)
			sim.emit({"t": "goal_done", "text": "Ziel erfuellt: %s (+%d Erfahrung)" % [g["text"], int(GOAL_XP)], "col": GOAL_COL})

func _say(sim, o: Dictionary, what: Array, phase: String) -> void:
	sim.emit({"t": "place", "phase": phase, "kind": o["kind"], "x": o["x"], "y": o["y"], "text": what[0], "col": what[1]})

## A chest at the place (ObjectChest): touched, it opens a free choice. Returns its id.
func _chest(sim, x: float, y: float) -> int:
	var P: Pickups = sim.pickups
	if not P.place(sim, "chest", x, y, true, {}, false):
		return 0
	return int(P.list.back()["id"])

func _lies(sim, id: int) -> bool:
	for p in sim.pickups.list:
		if p["id"] == id:
			return true
	return false

## The elite guard (run_progress_spawn_guard): the guardian and its escorts from the level's own mix, resting together.
func _guard(sim, x: float, y: float) -> int:
	var H: Horde = sim.horde
	var g := H.make_guardian(sim, x, y)
	var gid: int = H.ids[g]
	for k in GUARD_ESCORTS:
		var a := k * 360.0 / GUARD_ESCORTS
		H.escort(H.spawn_base(sim, x + U.ldx(90.0, a), y + U.ldy(64.0, a)), gid)
	return gid

## The reward of an explored place (run_progress_explored): the ruin particles of all elements, the altar a blessing of
## 60 s (attack tempo and pace), the spring full life and a magnet, the shrine many particles of one element, the camp
## a potion and a bomb.
func _explored(sim, o: Dictionary) -> void:
	var x: float = o["x"]
	var y: float = o["y"]
	var P: Progress = sim.progress
	sim.story.place(sim, o["kind"])
	match o["kind"]:
		"ruin":
			for i in RUIN_PARTICLES:
				var px := x + U.ldx(30.0, i * 45.0)
				var py := y - 10.0 + U.ldy(20.0, i * 45.0)
				P.drop_big(px, py, px, py, BIG_VALUE, i % ElementBank.COUNT, 0.0)
			_say(sim, o, DONE["ruin"], "done")
		"altar":
			bless_until = sim.time + ALTAR_SECONDS
			_say(sim, o, DONE["altar"], "done")
		"spring":
			var hero: Hero = sim.hero
			var amount := maxf(0.0, hero.max_hp - hero.hp)
			hero.hp = hero.max_hp
			sim.pickups.place(sim, "magnet", x, y - 10.0, true, {}, false)
			sim.emit({"t": "place", "phase": "done", "kind": "spring", "x": x, "y": y, "text": DONE["spring"][0], "col": DONE["spring"][1], "amount": amount})
		"shrine":
			var el := int(_rand() * ElementBank.COUNT)
			for i in SHRINE_PARTICLES:
				var px := x + U.ldx(36.0, i * 22.5)
				var py := y - 10.0 + U.ldy(24.0, i * 22.5)
				P.drop_big(px, py, px, py, BIG_VALUE, el, 0.0)
			sim.emit({"t": "place", "phase": "done", "kind": "shrine", "x": x, "y": y, "el": el,
				"text": "Der Schrein gibt %s-Partikel" % ElementBank.NAMES[el], "col": Color(0, 0, 0, 0)})
		"camp":
			sim.pickups.place(sim, "heal", x - 26.0, y + 10.0, true)
			sim.pickups.place(sim, "bomb", x + 26.0, y + 10.0, true)
			_say(sim, o, DONE["camp"], "done")

func state_of() -> Array:
	var done := 0
	for o in list:
		if o["done"]:
			done += 1
	var gd := 0
	for g in goals:
		if g["done"]:
			gd += 1
	return [placed, list.size(), done, rng, gd, snappedf(bless_until, 0.001)]
