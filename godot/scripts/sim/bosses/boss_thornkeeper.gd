extends "res://scripts/sim/bosses/boss_mini.gd"
## Der Dornenhueter, the miniboss of minute 25 (boss_definitions "mini_thornkeeper"): thorns that burst where she is,
## one after another (Dornenfolge), fans of shots and the cage of thorns round her (first stay inside, then get out).
## Below half its life a second phase with more of both. Numbers come unchanged from GameMaker.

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
	rotation = [["thorns", "fan", "cage"], ["cage", "thorns", "fan", "thorns"]]
