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
var contact := 0.0                # damage of a touch of its body (boss_definitions: contact), times the level's damage
var death := 1.5                  # how long it dies
var main := true                  # a main boss (minute 10, 20, 30); else a miniboss
var enrage_name := "Vernichtung"  # the name bar of its Vernichtungsangriff
var abilities: Array = []         # [key, name] in the order of its abilities 1..9
var settle := 0.65                # pause after the entry and after a change of phase (boss_encounter_timing)
var transition := 1.1             # length of a change of phase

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

## The share of the attack's damage after the scaling of its encounter.
static func dmg(b: Dictionary, base: float) -> float:
	return base * float(b["scaling"]["damage"])

## A warning after the scaling of its encounter (faster from tier to tier, never below the floor).
static func warn(b: Dictionary, base: float, least: float = 0.55) -> float:
	return maxf(least, base / maxf(1.0, float(b["scaling"]["speed"])))
