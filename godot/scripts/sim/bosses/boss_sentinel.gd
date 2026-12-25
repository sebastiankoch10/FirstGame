extends "res://scripts/sim/bosses/boss_mini.gd"
## Die erste Tuer, the Waldwaechter of the template, the miniboss of minute 5 (boss_definitions "mini_sentinel"): a golem of the forest that throws
## lightning and fire at the place where she stands; besides that it shoots at her every 1.6 s. One phase. Numbers
## come unchanged from GameMaker.

## Blitzableiter: a stake comes out of the ground, on three sides of it lightning jumps between four more; the great bolt
## seeks her wherever she is, unless she stands at the stake when it falls. The way in is open on one side.
const ROD := {"warn": 3.4, "r": 46.0, "away": 175.0, "half": 104.0, "chain": 1.15}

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
	matter = "storm"
	rotation = [["lightning", "s", "lob", "s", "lightning", "t"]]

func _task(sim, b: Dictionary) -> bool:
	var hero: Hero = sim.hero
	var rng := chance(sim, b)
	var at := Vector2(hero.x, hero.y - Hazards.FEET)
	var p := Vector2.INF
	var way := rng.randf() * 360.0
	for k in 12:                                         # where the field leaves room for it
		var a := way + k * 30.0
		var q := at + Vector2(U.ldx(ROD["away"], a), U.ldy(ROD["away"], a))
		if inside(sim, q.x, q.y, 130.0).distance_to(q) < 1.0 and Form.open(sim, q.x, q.y + Hazards.FEET, 40.0):
			p = q
			way = a
			break
	if p == Vector2.INF:
		return false
	var w: float = ROD["warn"]
	var called := "Blitzableiter"
	sim.hazards.tower(b["hid"], "mini_rod", p.x, p.y, ROD["r"], w, hurt(sim, b, strike), called)
	var open := way + 180.0 + (90.0 if rng.randf() < 0.5 else -90.0)
	var h: float = ROD["half"]
	for i in 4:
		var out := open + i * 90.0
		if i == 0:
			continue
		var m := p + Vector2(U.ldx(h, out), U.ldy(h, out))
		var e := Vector2(U.ldx(h, out + 90.0), U.ldy(h, out + 90.0))
		sim.hazards.line(b["hid"], "mini_chain", m.x - e.x, m.y - e.y, m.x + e.x, m.y + e.y, 24.0, ROD["chain"], w - float(ROD["chain"]) - 0.1,
			hurt(sim, b, lob), "Blitzkette", {"hit_once": true})
	return task_now(sim, b, w, 0.2, called)
