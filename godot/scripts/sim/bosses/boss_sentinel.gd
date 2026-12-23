extends "res://scripts/sim/bosses/boss_mini.gd"
## Die erste Tuer, the Waldwaechter of the template, the miniboss of minute 5 (boss_definitions "mini_sentinel"): a golem of the forest that throws
## lightning and fire at the place where she stands; besides that it shoots at her every 1.6 s. One phase. Numbers
## come unchanged from GameMaker.

func _init() -> void:
	_init_mini()
	id = "sentinel"
	name = "Die erste Tür"
	tier = 0
	slot = 0
	base_hp = 4400.0
	contact = 10.0
	bullet = 6.0
	strike = 30.0
	lob = 18.0
	radius = 44.0
	height = 116.0
	auto_shot = true
	abilities = [["lightning", "Blitzschlag"], ["lob", "Feuerwurf"]]
	rotation = [["lightning", "lob", "lightning"]]
