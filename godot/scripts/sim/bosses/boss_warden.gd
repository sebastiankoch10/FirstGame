extends "res://scripts/sim/bosses/boss_mini.gd"
## Die zweite Tuer, the Runenwaechter of the template, the miniboss of minute 15 (boss_definitions "mini_warden"): fans of shots, lightning and its rush
## along an announced lane (leave the lane; after the rush it stands winded, the longest window to strike it). Below
## half its life a second phase adds a ring of shots with one open wedge toward her. Numbers come unchanged from
## GameMaker.

func _init() -> void:
	_init_mini()
	id = "warden"
	name = "Die zweite Tür"
	tier = 1
	slot = 2
	base_hp = 5800.0
	contact = 14.0
	bullet = 10.0
	strike = 58.0
	lob = 30.0
	radius = 48.0
	height = 130.0
	abilities = [["fan", "Runenfaecher"], ["charge", "Sturmlauf"], ["lightning", "Blitzschlag"], ["ring", "Runenring"]]
	rotation = [["fan", "charge", "lightning"], ["charge", "fan", "ring", "lightning"]]
