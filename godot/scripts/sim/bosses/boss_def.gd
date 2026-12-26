class_name BossDef
extends RefCounted
## What makes one boss: its name, life, body, phases, written script and attacks (K79, Boss-Design E5). The flow is
## the same for every boss (Bosses: boss_encounter_flow and dult_* of the GameMaker version); a boss decides only its
## script, its numbers and its look, and builds every attack from the shared blocks (Hazards, Technische Architektur 8).
## b is the running fight (Bosses.spawn): position, clock, state, phase, the step of its script.

var id := ""
var name := ""
var base_hp := 9200.0
var radius := 60.0                # body radius for hits on it
var height := 135.0               # visual height of its figure (world pixels)
var bar_h := 0.0                  # where the name bar of its attack stands instead of over its head (world pixels), 0: over it
var contact := 0.0                # damage of a touch of its body (boss_definitions: contact), times the level's damage
var force := 1.0                  # its damage times this (user, click 26.12.2026: as hard as before the new course)
var death := 1.5                  # how long it dies
var main := true                  # a main boss (minute 10, 20, 30); else a miniboss
var enrage_name := "Vernichtung"  # the name bar of its Vernichtungsangriff
var abilities: Array = []         # [key, name] in the order of its abilities 1..9
var mats: Array[String] = []      # what its onslaught is made of, in turn ("fire", "ice", ...; BossCraft); none: fire as before
var breaks: Array[String] = []    # kinds of its blocks that break the walls it raised (BossWalls)
var intro := 1.2                  # how long it enters before its first step (the witches and the behemoth 1.7)
var settle := 0.65                # pause after the entry and after a change of phase (boss_encounter_timing)
var transition := 1.1             # length of a change of phase
var enrage_at := -1.0             # its own fight clock until the Vernichtungsangriff (s), else Bosses.ENRAGE by encounter
var cut_in_windup := false        # its attacks run in their own schedule through the wind-up: a cut ends the wind-up

## Its life before the factor of all bosses (boss_v2_init: by the tier of its encounter; a miniboss has its own).
## The boss test (F7, boss_test_tick): the catch-up move without its wait; false when it has none or nothing to catch up.
func test_catch(_sim, _b: Dictionary) -> bool:
	return false

func life(_sim, sc: Dictionary) -> float:
	return base_hp * float(sc["hp"])

## Pause after an attack (boss_encounter_timing; the dragon has its own).
func rest(b: Dictionary) -> float:
	return maxf(0.65, 1.05 / maxf(1.0, float(b["scaling"]["speed"])))

## Phase by remaining life (boss_encounter_phase): 75 / 50 / 25 % unless a boss has its own.
func phase_of(share: float) -> int:
	return 4 if share <= 0.25 else (3 if share <= 0.5 else (2 if share <= 0.75 else 1))

## The written script of a phase (dult_timeline): {"loop": index where it repeats, "steps": [...]}. Steps: say (text,
## phase), attack (k, form 0 simple / 1 complex, cut: seconds of its active time before the next step, say), arena
## (r, dur, to, keep, say), rest (t), lift, land and the boss's own kinds (step_extra).
func timeline(_b: Dictionary, _phase: int) -> Dictionary:
	return {"loop": 0, "steps": []}

func index_of(key: String) -> int:
	for i in abilities.size():
		if abilities[i][0] == key:
			return i + 1
	return -1

func label(key: String) -> String:
	var i := index_of(key)
	return abilities[i - 1][1] if i > 0 else key

## Starts an attack: makes its blocks and calls Bosses.windup. Not starting leaves the state as it was.
func begin(_sim, _b: Dictionary, _key: String, _form: int) -> void:
	pass

func release(_sim, _b: Dictionary) -> void:
	pass

func finish(_sim, _b: Dictionary) -> void:
	pass

## Its own clocks and the logic of the running attack, every step.
func tick(_sim, _b: Dictionary) -> void:
	pass

## Its walk between the attacks.
func move(_sim, _b: Dictionary) -> void:
	pass

## An attack of its own between two steps of the script (the dragon's bite and tail); true when it started one.
func interject(_sim, _b: Dictionary) -> bool:
	return false

## A step of its own kind; true when it was taken.
func step_extra(_sim, _b: Dictionary, _s: Dictionary) -> bool:
	return false

## A plain strike of the script (step "strike", Boss-Design E6): no name bar. blow: which one (the figure's pose).
static func strike_now(sim, b: Dictionary, blow: String, warning: float, active: float) -> bool:
	sim.bosses.windup(b, "strike", warning, active)
	b["cast"] = ""
	b["blow"] = blow
	sim.emit({"t": "boss_cast", "hid": b["hid"], "key": "strike", "x": b["x"], "y": b["y"], "warning": warning})
	return true

## A task of the script (step "task"): its name runs over the boss until it is decided the first time.
static func task_now(sim, b: Dictionary, warning: float, active: float, say: String) -> bool:
	sim.bosses.windup(b, "task", warning, active, say)
	b["task_n"] = int(b.get("task_n", 0)) + 1
	sim.emit({"t": "boss_cast", "hid": b["hid"], "key": "task", "x": b["x"], "y": b["y"], "warning": warning})
	return true

## Chance for a task, drawn from the seed of the run: the same run draws it the same way (the fight, its tasks so far).
static func chance(sim, b: Dictionary) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(sim.run_seed) * 15485863 + int(b["hid"]) * 6101 + int(b.get("task_n", 0)) * 257 + int(b["phase"])
	return rng

## Shows a place for a moment without a blow (a task that has to be remembered): BossCraft lets it glow from `wait`
## seconds on for `time`. o: the fields of a block that give its shape (shape, x, y, r, inner, angle, span, width, mat).
static func show(b: Dictionary, wait: float, time: float, o: Dictionary) -> void:
	var s := {"at": float(b["clock"]) + wait, "time": time, "shape": "circle", "inner": 0.0, "angle": 0.0, "span": 360.0, "width": 48.0,
		"gap_w": 0.0, "gap_a": 0.0, "spin": 0.0, "age": 0.0, "warning": 1.0, "mat": "fire", "id": 9000 + (b["shown"] as Array).size()}
	s.merge(o, true)
	b["shown"].append(s)

## Where it enters (Vector2.INF: in front of the heroine, Bosses.spawn).
func home(_sim) -> Vector2:
	return Vector2.INF

## Its own state when it enters (after Bosses.spawn made the fight).
func setup(_sim, _b: Dictionary) -> void:
	pass

## True while its script holds (the hydra watches until its hall is closed).
func waits(_sim, _b: Dictionary) -> bool:
	return false

## True when a hit on it counts for nothing now (the hydra: from outside its arena).
func shield(_sim, _b: Dictionary) -> bool:
	return false

## Whether its fight clock runs toward the Vernichtungsangriff now.
func enrage_clock(_sim, _b: Dictionary) -> bool:
	return true

## Its own Vernichtungsangriff; true when it took it (else the whole field is struck).
func enrage(_sim, _b: Dictionary) -> bool:
	return false

## Every step while it dies (its parts sink).
func dying(_sim, _b: Dictionary) -> void:
	pass

## A lost life starts the attempt over: its own state back to the start.
func reset(_sim, _b: Dictionary) -> void:
	pass

## Where chest and orb fall when it dies.
func reward_at(_sim, b: Dictionary) -> Vector2:
	return Vector2(b["x"], float(b["y"]) + 40.0)

## bc_complex: the complex form of an attack, chosen by the step of the script, from six abilities on.
static func complex(b: Dictionary, phase_min: int) -> bool:
	if int(b["form"]) >= 0:
		return int(b["form"]) == 1 and int(b["unlocked"]) >= 6
	return int(b["phase"]) >= phase_min and int(b["unlocked"]) >= 6

## A point kept pad inside the play area (bc_clamp_x, bc_clamp_y: the room of the GameMaker version).
static func inside(sim, x: float, y: float, pad: float) -> Vector2:
	var P: Rect2 = sim.map.play
	return Vector2(clampf(x, P.position.x + pad, P.end.x - pad), clampf(y, P.position.y + pad, P.end.y - pad))

## The share of the attack's damage after the scaling of its encounter.
static func dmg(b: Dictionary, base: float) -> float:
	return base * float(b["scaling"]["damage"])

## A warning after the scaling of its encounter (faster from tier to tier, never below the floor).
static func warn(b: Dictionary, base: float, least: float = 0.55) -> float:
	return maxf(least, base / maxf(1.0, float(b["scaling"]["speed"])))

## bc_stripes: count parallel strips across the angle through c, every second one (parity 0 or 1); the rest stays safe.
static func stripes(Z: Hazards, owner: int, kind: String, c: Vector2, angle: float, stripe: float, count: int, length: float,
		parity: int, warning: float, active: float, damage: float, nm: String, o: Dictionary = {}) -> void:
	for k in count:
		if k % 2 != parity:
			continue
		var off := (k - (count - 1) * 0.5) * stripe
		var sx := c.x + U.ldx(off, angle + 90.0) - U.ldx(length * 0.5, angle)
		var sy := c.y + U.ldy(off, angle + 90.0) - U.ldy(length * 0.5, angle)
		Z.line(owner, kind, sx, sy, sx + U.ldx(length, angle), sy + U.ldy(length, angle), stripe, warning, active, damage, nm, o)

## bc_quadrants: two opposite quarters round c (fans of 90 degrees at first and first + 180); the other two stay safe.
static func quarters(Z: Hazards, owner: int, kind: String, c: Vector2, r: float, first: float, warning: float, active: float,
		damage: float, nm: String, o: Dictionary = {}) -> void:
	for k in 2:
		Z.cone(owner, kind, c.x, c.y, r, first + k * 180.0, 90.0, warning, active, damage, nm, o)
