extends "res://scripts/sim/bosses/boss_mini.gd"
## Die zweite Tuer, the Runenwaechter of the template, the miniboss of minute 15 (boss_definitions "mini_warden"): fans of shots, lightning and its rush
## along an announced lane (leave the lane; after the rush it stands winded, the longest window to strike it). Below
## half its life a second phase adds a ring of shots with one open wedge toward her. Numbers come unchanged from
## GameMaker.

## Zwei Haelften: it writes one half of the ground full, then the other. The first breaks out, 1.25 s later the second:
## she waits beside the middle and changes over.
const HALF := {"warn": 2.2, "then": 1.25, "r": 520.0}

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
	matter = "night"
	rotation = [["fan", "s", "charge", "s", "lightning", "t"], ["charge", "s", "fan", "ring", "s", "lightning", "t"]]

func _task(sim, b: Dictionary) -> bool:
	var a := U.pdir(b["x"], b["y"], sim.hero.x, sim.hero.y)
	var side := 90.0 if chance(sim, b).randf() < 0.5 else -90.0
	var called := "Zwei Haelften"
	for i in 2:
		var w: float = float(HALF["warn"]) + i * float(HALF["then"])
		sim.hazards.cone(b["hid"], "mini_half", b["x"], float(b["y"]) - Hazards.FEET, HALF["r"], a + side + i * 180.0, 180.0, w, 0.2, hurt(sim, b, strike), called,
			{"hit_once": true, "lead": w if i == 0 else float(HALF["then"]) + 0.35})
	return task_now(sim, b, float(HALF["warn"]) + float(HALF["then"]), 0.2, called)
