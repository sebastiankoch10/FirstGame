extends BossPicture
## Aschenfluegel (Boss-Design E6b; Azarian and Tor Gul of Path of Exile 2): one closed fire instead of rows of flames,
## rings of it that close in, a breath that pours out of its jaws, ground that tears open, and embers that stay.

const DRAGON := preload("res://scripts/sim/bosses/boss_dragon.gd")
const FIRE := BossMatter.FIRE
const LOOKS := {
	"dragon_beam": [FIRE, "ray", {"land": 210.0, "thick": 1.35}],
	"dragon_arc": [FIRE, "breath", {"run": 0.16, "tall": 1.2}],
	"dragon_cone": [FIRE, "breath", {"run": 0.20, "tall": 1.15}],
	"dragon_gust": [FIRE, "breath", {"run": 0.12, "tall": 1.25}],
	"dragon_rift": [FIRE, "burst", {"run": 0.22, "tall": 1.15, "tears": true}],
	"dragon_rift_burn": [FIRE, "stand", {"tall": 0.75, "tongues": 26.0}],
	"dragon_recall": [FIRE, "burst", {"run": 0.20, "tall": 1.0, "big": true, "many": 150.0, "fills": true}],
	"dragon_meteor": [FIRE, "fall", {}],
	"dragon_meteor_ring": [FIRE, "burst", {"run": 0.14, "tall": 1.35, "big": true}],
	"dragon_meteor_cell": [FIRE, "burst", {"run": 0.18, "tall": 0.85, "many": 140.0, "fills": true}],
	"dragon_burn_cell": [FIRE, "stand", {"tall": 0.6, "tongues": 60.0}],
	"dragon_magma": [FIRE, "erupt", {}],
	"dragon_slam": [FIRE, "quake", {}],
	"dragon_twister": [FIRE, "twister", {}],
	"dragon_fire_ring": [FIRE, "turn", {"tall": 1.15}],
	"dragon_vortex": [FIRE, "turn", {"whirl": true, "tall": 0.9}],
	"dragon_bite": [FIRE, "smash", {"run": 0.07}],
	"dragon_tail": [FIRE, "smash", {"run": 0.20, "swipe": 1.0}],
	"dragon_dive": [FIRE, "burst", {"run": 0.16, "tall": 1.3, "big": true}],
}
const NIGHTLY := ["void", "volley"]

func tint() -> Color:
	return Color(1.0, 0.72, 0.52)

## Its jaws in the world.
func _jaws(b: Dictionary) -> Vector3:
	var p: Vector3 = c.fx.world.boss_view.jaws(b)          # where its head is in the painted picture
	if p != Vector3.INF:
		return p
	var m := DRAGON.mouth(b)
	var h := DRAGON.mouth_height(b)
	return U.fig3(m.x, m.y + Hazards.FEET, h) + Vector3(0, sim.map.floor_h(m.x, m.y) / M, 0)

func source(_z: Dictionary, b: Dictionary) -> Vector3:
	return _jaws(b)

func frame(b: Dictionary) -> void:
	if b["state"] == "windup" and (b["cast_key"] in ["beam", "arc", "void", "volley"] or (b["cast_key"] == "strike" and b.get("blow", "") == "gust")):
		_draws_in(b, rising(b), BossMatter.NIGHT if b["cast_key"] in NIGHTLY else FIRE)
	elif b["state"] in ["windup", "active"] and b["cast_key"] == "wind":
		_storm(b)
	if not b["air"]:                                     # its fire never quite goes out
		var p := _jaws(b)
		if c.beat("breath_idle", 0.16):
			c.matter.puff(p, c.between(0.5, 0.9), 1.1, Color(0.07, 0.052, 0.045, 0.30), Vector3(c.between(-0.3, 0.3), 0.8, 0))
			c.craft.streak(p, Vector3(c.between(-0.6, 0.6), c.between(0.2, 1.4), c.between(-0.3, 0.3)), p.y - 5.0, 0.045, 0.08, 0.9, c.tone(FIRE, 1.0), 0.6, -1.2, 1.0)

## It draws the air into its jaws; the fire in its throat grows until it breaks out.
func _draws_in(b: Dictionary, q: float, mat: int) -> void:
	var p := _jaws(b)
	var beat := 1.0 + 0.10 * sin(c.time * 31.0)
	c.shine(p, (0.35 + 0.95 * q * q) * beat, BossMatter.core(mat))
	c.shine(p, (1.2 + 2.6 * q) * beat, BossMatter.halo(mat))
	c.lamp(p, BossMatter.LAMP[mat], 2.6 * q, 7.0)
	for i in 3:
		c.craft.jet(p, Vector3(sin(c.time * 9.0 + i * 2.1) * 0.5, 0.55 + 0.3 * i, 0.0) * (0.35 + 0.8 * q), 0.35 + 0.55 * q, c.flame(mat), i * 11.0, 0.5 + 0.5 * q, 1.8)
	if c.beat("draws", lerpf(0.05, 0.018, q)):
		var off := c.way(c.between(0.0, TAU), c.between(-0.7, 0.9)) * c.between(1.6, 3.0)
		var life := c.between(0.24, 0.36)
		c.craft.streak(p + off, -off / life, p.y - 9.0, c.between(0.04, 0.10), 0.10, life, c.tone(mat, 1.0), 0.8, 0.0, 0.0)

## Its wings throw dust and ash across the field.
func _storm(b: Dictionary) -> void:
	if not c.beat("storm", 0.05):
		return
	var a := deg_to_rad(float(b["aim"]))
	var from := c.ground_at(float(b["x"]) + cos(a) * 90.0, float(b["y"]) - sin(a) * 90.0)
	var side := c.way(a + PI * 0.5) * c.between(-3.2, 3.2)
	var v := c.way(a) * c.between(6.0, 11.0)
	c.matter.puff(from + side + Vector3(0, c.between(0.3, 1.4), 0), c.between(1.4, 2.6), 0.9, c.matter.earth(0.40), v)
	c.craft.streak(from + side + Vector3(0, c.between(0.2, 1.8), 0), v, from.y, 0.06, 0.12, 0.8, c.tone(FIRE, 1.0), 0.4, -1.0, 0.6, 0.0, 0.7)

## Weltenbrand: from the dragon outwards pillars of fire break out of the torn ground along seven rays, and the fire
## of the world's rim closes in on her.
func final(b: Dictionary, q: float, ebb: float) -> void:
	c.closing(FIRE, q, ebb, lerpf(13.0, 1.4, q), 1.35)
	var x: float = b["x"]
	var y: float = b["y"]
	var reach := lerpf(1.0, 18.0, q)
	if ebb >= 1.0 and c.beat("pillars", lerpf(0.42, 0.12, q)):
		var i := c.craft._rng.randi() % 7
		var a := i * TAU / 7.0 + 0.35
		var r := reach * c.between(0.25, 1.0) * M
		var px := x + cos(a) * r
		var py := y - sin(a) * r
		if c.seen(px, py) and U.pdist(px, py, sim.hero.x, sim.hero.y) > 90.0:
			var foot := c.ground_at(px, py)
			c.matter.blaze_up(foot, 2.0, c.between(2.4, 4.0), 0.9, c.flame(FIRE))
			c.matter.blast(foot + Vector3(0, 0.8, 0), 2.6, 0.8, c.flame(FIRE), BossCraft.SMOKE, 1.2, Vector3(0, 2.4, 0), 0.85)
			c.spray(foot + Vector3(0, 0.4, 0), foot.y, 10, 5.0, FIRE)
			c.craft.slab(foot, a, 1.0, 0.7, 0.3, 1.2)
			c.fx.rig.add_trauma(0.06)
	if c.beat("ashfall", 0.03):
		var p := c.ground_at(sim.hero.x + c.between(-11.0, 11.0) * M, sim.hero.y + c.between(-8.0, 8.0) * M)
		c.craft.streak(p + Vector3(0, c.between(2.0, 6.0), 0), Vector3(c.between(-1.0, 1.0), -1.0, 0.4), p.y, 0.05, 0.10, 1.4, c.tone(FIRE, 1.0), 0.6, -0.6, 0.3)
