class_name MapEvents
extends RefCounted
## Events and stages of the generated maps (map_events of the GameMaker version, K73, user 17.12.2026: "Ereignisse wie
## in Path of Exile ... Hoehlen oder Arenen, wo nur der Boss kommt"; "wenn die Aufgaben erledigt sind, oeffnet sich ein
## Eingang zu einer neuen, schwereren Karte"). MapGen builds them into the map (gen: events, portal); this runs them.
## - Arena: a ring with one door. Standing inside wakes its guardian (the three minibosses in turn, shorter life): the
##   door closes, no horde comes (population), the bosses of the schedule wait. Its fall opens the door and leaves an
##   orb with a choice of three elements and now and then an item. None wakes from minute 24 on, none while another
##   boss lives.
## - Wave circle: standing inside calls three waves round it, the last with an elite; the last kill leaves an orb with a
##   choice of three elements.
## - The way down: an arch that wakes when the two goals of the stage are done (Places); standing in it leads to the
##   next stage (Sim.next_stage): a new map, enemies stronger. Not while a boss lives or once the level closes.
## All numbers are the template's first values (mev_config), not measured.

const ARENA_HP := 0.6
const UNTIL := 1440.0
const WAVE_COUNTS: Array[int] = [10, 14, 18]
const WAVE_GAP := 20.0
const WAVE_RING := 560.0
const PORTAL_RADIUS := 80.0
const PORTAL_SECONDS := 1.2
const FIND := 900.0
const MINIS: Array[String] = ["sentinel", "warden", "thornkeeper"]
const FOUND_COL := Color8(238, 207, 133)
const PORTAL_COL := Color8(210, 180, 255)
const MSG_COL := Color8(238, 207, 133)

var on := false
var list: Array = []              # {kind, x, y, r, door, dx, dy, half, state, hid, shut, blocks, wave, live, t, found}
var portal := {}                  # {x, y, found}; empty without a way down
var portal_open := false
var portal_t := 0.0               # seconds she has stood in the open arch
var pulse := 0.0
var msg := ""                     # the band of the events under the messages
var msg_t := 0.0
var arenas := 0                   # done on this stage (goals "arena", "wave")
var waves := 0
var mini_i := 0                   # the guardians of the arenas: the minibosses in turn over the whole run

## The events of the running generated map, from its plan (a new stage has a new plan).
func setup(sim) -> void:
	var G: Dictionary = sim.map.data.get("gen", {})
	on = not G.is_empty()
	list.clear()
	portal = {}
	portal_open = false
	portal_t = 0.0
	pulse = 0.0
	msg = ""
	msg_t = 0.0
	arenas = 0
	waves = 0
	for e in G.get("events", []):
		list.append({"kind": e["kind"], "x": e["x"], "y": e["y"], "r": e["r"], "door": e.get("door", 0.0), "dx": e.get("dx", e["x"]), "dy": e.get("dy", e["y"]),
			"half": e.get("half", 0.0), "state": "idle", "hid": 0, "shut": false, "blocks": [], "wave": 0, "live": [], "t": 0.0, "found": false})
	var P: Array = G.get("portal", [])
	if P.size() == 2:
		portal = {"x": P[0], "y": P[1], "found": false}

## A saved run goes on (run_resume_apply, RunSave): the guardians in turn, the tasks done on this stage, the arenas and
## circles found or done; one that was under way waits again.
func resume(D: Dictionary) -> void:
	mini_i = int(D.get("mini_i", mini_i))
	if not on:
		return
	arenas = int(D.get("arenas", 0))
	waves = int(D.get("waves", 0))
	if not portal.is_empty():
		portal["found"] = bool(D.get("portal", false))
	var L: Array = D.get("list", [])
	for i in mini(list.size(), L.size()):
		list[i]["found"] = bool(L[i][0])
		if bool(L[i][1]):
			list[i]["state"] = "done"

func _msg(text: String, t: float = 4.0) -> void:
	msg = text
	msg_t = t

## A step of the run (run_progress_step: only while the places of the run are on).
func step(sim) -> void:
	if not on or sim.over:
		return
	msg_t = maxf(0.0, msg_t - U.DT)
	var hero: Hero = sim.hero
	for e in list:
		var d := U.pdist(hero.x, hero.y, e["x"], e["y"])
		if not e["found"] and d < FIND:
			e["found"] = true
			sim.emit({"t": "mev_found", "kind": e["kind"], "x": e["x"], "y": e["y"], "col": FOUND_COL,
				"text": "Eine Arena: tritt ein, um ihren Waechter zu wecken" if e["kind"] == "arena" else "Ein Wellenkreis: tritt ein, um die Wellen zu rufen"})
		if e["kind"] == "arena":
			_arena_step(sim, e, d)
		else:
			_wave_step(sim, e, d)
	_portal_step(sim)

func _boss_up(sim) -> bool:
	return not sim.bosses.list.is_empty() or sim.course.phase != "open"

# ---------------------------------------------------------------- arenas

func _arena_step(sim, e: Dictionary, d: float) -> void:
	if e["state"] == "idle":
		if sim.time >= UNTIL:                          # from minute 24 the arenas stay shut
			if d > e["r"] + 60.0:
				e["state"] = "sealed"
				_door_close(sim, e)
			return
		if d > e["r"] - 70.0:
			return
		if _boss_up(sim):
			if msg_t <= 0.0:
				_msg("Die Arena erwacht erst, wenn kein Boss mehr lebt.", 3.0)
			return
		_arena_start(sim, e)
	elif e["state"] == "fight" and sim.bosses.by_hid(e["hid"]).is_empty():
		_arena_done(sim, e)

func _arena_start(sim, e: Dictionary) -> void:
	var hero: Hero = sim.hero
	var H: Horde = sim.horde
	var ex: float = e["x"]
	var ey: float = e["y"]
	var er: float = e["r"] + 40.0
	for i in range(H.count - 1, -1, -1):              # the horde inside the ring leaves without drops
		if H.flags[i] & Horde.F_BOSS == 0 and U.pdist(H.x[i], H.y[i], ex, ey) < er:
			sim.emit({"t": "enemy_swept", "x": H.x[i], "y": H.y[i]})
			H.drop(i)
	var a := U.pdir(hero.x, hero.y, ex, ey)
	var p := Vector2(ex + U.ldx(150.0, a), ey + U.ldy(120.0, a))
	if sim.map.blocked(p.x, p.y, 70.0):
		p = Vector2(ex, ey)
	var key: String = MINIS[mini_i % MINIS.size()]
	var b: Dictionary = sim.bosses.spawn(sim, load(Bosses.DEFS[key]).new(), -1, p)
	mini_i += 1
	b["arena"] = true
	var i := H.index_of(b["hid"])
	if i >= 0:                                         # a short fight of about a minute (user 17.12.2026: "kurz und knackig")
		H.max_hp[i] *= ARENA_HP
		H.hp[i] = H.max_hp[i]
		H.hp_trail[i] = H.hp[i]
	e["state"] = "fight"
	e["hid"] = b["hid"]
	_door_close(sim, e)
	_msg("Arena: Besiege den Waechter!", 4.0)
	sim.emit({"t": "mev_start", "kind": "arena", "x": ex, "y": ey, "key": key})

func _arena_done(sim, e: Dictionary) -> void:
	e["state"] = "done"
	e["hid"] = 0
	_door_open(sim, e)
	arenas += 1
	sim.gear.arena_drop(sim, e["x"] + 48.0, e["y"] + 30.0)    # now and then an item (one arena in five)
	_msg("Arena bezwungen: das Tor ist offen.", 4.0)
	sim.emit({"t": "mev_done", "kind": "arena", "x": e["x"], "y": e["y"]})

## The door of an arena: the closure of the kit in its opening (the picture) and islands across it that block feet and
## the horde; opened again, both go.
func _door_close(sim, e: Dictionary) -> void:
	if e["shut"]:
		return
	e["shut"] = true
	var a: float = e["door"]
	var half: float = e["half"]
	var blocks: Array = []
	var k := -half
	while k <= half + 0.01:
		blocks.append([e["x"] + U.ldx(e["r"], a + k), e["y"] + U.ldy(e["r"], a + k), 46.0])
		k += half / 3.0
	e["blocks"] = blocks
	sim.map.add_circles(blocks)
	sim.nav.refresh(_door_area(e))
	sim.emit({"t": "mev_door", "i": list.find(e), "shut": true, "x": e["dx"], "y": e["dy"], "door": a})

func _door_open(sim, e: Dictionary) -> void:
	if not e["shut"]:
		return
	e["shut"] = false
	sim.map.remove_circles(e["blocks"])
	e["blocks"] = []
	sim.nav.refresh(_door_area(e))
	sim.emit({"t": "mev_door", "i": list.find(e), "shut": false, "x": e["dx"], "y": e["dy"], "door": e["door"]})

static func _door_area(e: Dictionary) -> Rect2:
	var r: float = e["r"] + 80.0
	return Rect2(e["x"] - r, e["y"] - r, r * 2.0, r * 2.0)

# ---------------------------------------------------------------- wave circles

func _wave_step(sim, e: Dictionary, d: float) -> void:
	if e["state"] == "idle":
		if d > e["r"] - 40.0 or sim.time >= UNTIL:
			return
		e["state"] = "run"
		e["wave"] = 0
		e["live"] = []
		_msg("Wellenkreis: halte drei Wellen stand!", 4.0)
		sim.emit({"t": "mev_start", "kind": "wave", "x": e["x"], "y": e["y"]})
		_wave_spawn(sim, e)
	elif e["state"] == "run":
		var H: Horde = sim.horde
		var live: Array = e["live"]
		for k in range(live.size() - 1, -1, -1):
			var i := H.index_of(live[k])
			if i < 0 or H.hp[i] <= 0.0:
				live.remove_at(k)
		e["t"] += U.DT
		if e["wave"] < WAVE_COUNTS.size():
			if live.size() <= 2 or e["t"] >= WAVE_GAP:
				_wave_spawn(sim, e)
		elif live.is_empty():
			e["state"] = "done"
			waves += 1
			sim.elements.drop_at(sim, e["x"], e["y"] - 10.0, sim.elements.roll(), true)   # a choice of three elements
			_msg("Wellenkreis gehalten!", 4.0)
			sim.emit({"t": "mev_done", "kind": "wave", "x": e["x"], "y": e["y"]})

## One wave round the circle (the last with a yellow pack), from the level's own enemies.
func _wave_spawn(sim, e: Dictionary) -> void:
	var H: Horde = sim.horde
	var n: int = WAVE_COUNTS[e["wave"]]
	var last: bool = e["wave"] == WAVE_COUNTS.size() - 1
	var made := 0
	var pack: Array = []
	var kd: int = sim.foe_packs.kind_of(sim) if last else 0
	for i in n * 2:
		if made >= n:
			break
		var a: float = i * 360.0 / n + sim.rng.randi_range(0, 24)
		var r: float = WAVE_RING + sim.rng.randi_range(0, 90)
		var px: float = e["x"] + U.ldx(r, a)
		var py: float = e["y"] + U.ldy(r * 0.8, a)
		if sim.map.blocked(px, py, 22.0):
			continue
		var packed := last and pack.size() < 7            # the last wave brings a yellow pack
		var k := H.spawn_kind(sim, px, py, kd) if packed else H.spawn(sim, px, py)
		if packed:
			pack.append(k)
		e["live"].append(H.ids[k])
		made += 1
	if not pack.is_empty():
		sim.foe_packs.make(sim, pack, FoePacks.YELLOW)
	e["wave"] += 1
	e["t"] = 0.0

# ---------------------------------------------------------------- the way down

## Both goals of the stage done (the tasks)?
func tasks_done(sim) -> bool:
	var G: Array = sim.places.goals
	if G.is_empty():
		return false
	for g in G:
		if not g["done"]:
			return false
	return true

func _portal_step(sim) -> void:
	if portal.is_empty():
		return
	var hero: Hero = sim.hero
	var d := U.pdist(hero.x, hero.y, portal["x"], portal["y"])
	if not portal["found"] and d < FIND:
		portal["found"] = true
	if not portal_open and tasks_done(sim):
		portal_open = true
		portal["found"] = true
		sim.emit({"t": "mev_portal", "x": portal["x"], "y": portal["y"], "col": PORTAL_COL,
			"text": "Der Weg zur naechsten Etage ist offen: folge dem violetten Pfeil"})
	if not portal_open:
		return
	pulse -= U.DT
	if pulse <= 0.0:                                   # a steady violet glow in the arch that reads from afar
		pulse = 0.35
		sim.emit({"t": "mev_pulse", "x": portal["x"], "y": portal["y"]})
	if d > PORTAL_RADIUS:
		portal_t = maxf(0.0, portal_t - U.DT * 2.0)
		return
	if _boss_up(sim):
		if msg_t <= 0.0:
			_msg("Der Weg nach unten ist versperrt, solange ein Boss lebt.", 3.0)
		portal_t = 0.0
		return
	portal_t += U.DT
	if portal_t >= PORTAL_SECONDS:
		sim.next_stage()

## The horde while the guardian of an arena fights (population_encounter): none comes.
func population(sim) -> Dictionary:
	for e in list:
		if e["state"] == "fight":
			var b: Dictionary = sim.bosses.by_hid(e["hid"])
			return {"share": 0.0, "guard": {"x": b.get("x", e["x"]), "y": b.get("y", e["y"])}, "court": false, "pause": 6.0, "clear": 220.0}
	return {}

## A guardian of an arena fights (the bosses of the schedule wait).
func arena_up() -> bool:
	for e in list:
		if e["state"] == "fight":
			return true
	return false

## Events of a kind done on this stage (goals "arena", "wave").
func done(kind: String) -> int:
	return arenas if kind == "arena" else waves

## Has the map events of a kind (the goals offer only what the map has)?
func has(kind: String) -> bool:
	for e in list:
		if e["kind"] == kind:
			return true
	return false
