extends "res://scripts/sim/bosses/boss_mini.gd"
## Der Dornenhueter, the miniboss of minute 25 (boss_definitions "mini_thornkeeper"): thorns that burst where she is,
## one after another (Dornenfolge), fans of shots and the cage of thorns round her (first stay inside, then get out).
## Below half its life a second phase with more of both. Numbers come unchanged from GameMaker.

## Dornenkranz: thorns break out all round it but close to its feet; then there, 1.3 s later. Come to it, then get away.
const WREATH := {"warn": 2.5, "then": 1.3, "near": 150.0, "far": 470.0}

func _init() -> void:
	_init_mini()
	id = "thornkeeper"
	name = "Die dritte Tür"
	tier = 2
	slot = 4
	base_hp = 8000.0
	contact = 14.0
	bullet = 10.0
	strike = 52.0
	lob = 30.0
	radius = 54.0
	height = 146.0
	abilities = [["thorns", "Dornenfolge"], ["fan", "Dornenfaecher"], ["cage", "Dornenkaefig"]]
	matter = "thorn"
	rotation = [["thorns", "s", "fan", "cage", "s", "t"], ["cage", "s", "thorns", "fan", "s", "t", "thorns"]]

func _task(sim, b: Dictionary) -> bool:
	var w: float = WREATH["warn"]
	var called := "Dornenkranz"
	var y := float(b["y"]) - Hazards.FEET
	var d := hurt(sim, b, strike)
	sim.hazards.ring(b["hid"], "mini_wreath", b["x"], y, WREATH["far"], WREATH["near"], w, 0.3, d, called, {"hit_once": true})
	sim.hazards.circle(b["hid"], "mini_heart", b["x"], y, float(WREATH["near"]) + 20.0, w + float(WREATH["then"]), 0.3, d, called, {"hit_once": true, "lead": WREATH["then"]})
	return task_now(sim, b, w + float(WREATH["then"]), 0.3, called)
