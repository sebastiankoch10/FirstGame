class_name Sim
extends RefCounted
## The game logic of a run: no nodes, no pictures, no clock of its own. One call of step() is one of the 60 steps of
## a second. With the same seed and the same input it runs the same way every time (tests, recordings, measurement).

var map: WorldMap
var hero := Hero.new()
var horde := Horde.new()
var heavy := Heavy.new()
var fireball := Fireball.new()
var rng := RandomNumberGenerator.new()
var events: Array = []
var tick := 0
var kills := 0

func _init(stage_path: String, seed_value: int = 1) -> void:
	map = WorldMap.load_stage(stage_path)
	rng.seed = seed_value
	hero.x = map.start.x
	hero.y = map.start.y

func emit(e: Dictionary) -> void:
	events.append(e)

func take_events() -> Array:
	var out := events
	events = []
	return out

func step(inp: Dictionary) -> void:
	tick += 1
	hero.step(self, inp)
	heavy.step(self)
	fireball.step(self)
	horde.step(self)

## A number that changes with every difference in the state: two runs with the same seed must agree.
func state_hash() -> int:
	var h := hash([tick, kills, snappedf(hero.x, 0.001), snappedf(hero.y, 0.001), horde.count])
	for i in horde.count:
		h = hash([h, snappedf(horde.x[i], 0.001), snappedf(horde.y[i], 0.001), snappedf(horde.hp[i], 0.001)])
	return h
