class_name FormBegleiter
extends Form
## Form Begleiter (passive): a small creature at the hero's side that acts on its own. So far the Glutmotte (720,
## fire) with its rule: it flutters at her shoulder, flies to the nearest enemy and sits on it. That enemy is a
## torch: struck again and again, burning, and everyone who touches it catches fire too. After some seconds, or when
## the torch is dead, the moth rests and looks for the next one (fm_begleiter_step and fm_bg_moth of GameMaker).

const HOME := 0
const FLYING := 1
const SITTING := 2

var x := 0.0
var y := 0.0
var st := HOME
var cd := 0.4                     # seconds until it looks for an enemy
var target := 0                   # id of its enemy
var hold := 0.0
var tick := 0.0
var hz := 0.0                     # height over the ground (art pixels)
var face := 1
var placed := false

func _cfg() -> Dictionary:
	return AbilityData.cfg("begleiter")

func rows(power: float, a: int, b: int) -> Array:
	var C := _cfg()
	var va := values_at(power, a)
	var vb := values_at(power, b)
	return [["Schaden je Biss", fmt(maxf(1.0, va["damage"] * C["motte_part"])), fmt(maxf(1.0, vb["damage"] * C["motte_part"]))],
		["Brand je Sekunde", "%.1f" % (va["damage"] * C["motte_burn_part"]), "%.1f" % (vb["damage"] * C["motte_burn_part"])],
		["Pause danach", secs(va["every"] * C["motte_rest"]), secs(vb["every"] * C["motte_rest"])]]

func step(sim) -> void:
	var H: Horde = sim.horde
	var hero: Hero = sim.hero
	var C := _cfg()
	var v := values(sim)
	var dt := U.DT
	var side: float = C["side"] * AbilityData.rule("hero_scale")
	var gx := hero.x + (-side if U.ldx(1.0, hero.facing) >= 0.0 else side)
	var gy := hero.y + 5.0
	if not placed:
		placed = true
		x = gx
		y = gy
	cd = maxf(0.0, cd - dt)
	var ti := H.index_of(target) if target > 0 else -1
	if st != HOME and (ti < 0 or H.hp[ti] <= 0.0):       # its enemy is gone
		st = HOME
		target = 0
		cd = maxf(cd, 0.3)
	var speed: float = C["motte_speed"]
	match st:
		HOME:
			_go(gx, gy, speed, dt)
			hz = lerpf(hz, 30.0, minf(1.0, dt * 6.0))
			if cd <= 0.0:
				var t0 := next_free(H, hero.x, hero.y, C["motte_range"], [])
				if t0 >= 0:
					target = H.ids[t0]
					st = FLYING
		FLYING:
			hz = lerpf(hz, 34.0, minf(1.0, dt * 6.0))
			if U.pdist(H.x[ti], H.y[ti], hero.x, hero.y) > C["motte_range"] * 1.6:
				st = HOME
				target = 0
				cd = 0.5
			elif _go(H.x[ti], H.y[ti] + 1.0, speed, dt):
				st = SITTING
				hold = C["motte_s"]
				tick = 0.0
				casts += 1
				sim.emit(tag("ab_perch", {"x": x, "y": y, "enemy": target}))
		SITTING:
			x = H.x[ti]
			y = H.y[ti] + 1.0
			hz = lerpf(hz, 34.0, minf(1.0, dt * 6.0))
			hold -= dt
			tick -= dt
			if tick <= 0.0:
				tick = C["motte_tick"]
				var D: float = v["damage"]
				var steps := float(U.gm_round(C["motte_burn_s"] * U.FPS))
				var dps: float = D * C["motte_burn_part"]
				var lit := 0
				for i in H.in_radius(H.x[ti], H.y[ti] - 10.0, C["motte_touch"]):      # who touches the torch catches fire
					if i != ti:
						burn(H, i, steps, dps)
						lit += 1
				H.damage(sim, ti, maxf(1.0, D * C["motte_part"]), kind(), 90.0)
				if H.hp[ti] > 0.0:
					burn(H, ti, steps, dps)
				sim.emit(tag("ab_tick", {"x": x, "y": y, "spread": lit}))
			if hold <= 0.0 or H.hp[ti] <= 0.0:
				st = HOME
				target = 0
				cd = v["every"] * C["motte_rest"]

## A step toward a point; true when it is there.
func _go(tx: float, ty: float, speed: float, dt: float) -> bool:
	var d := U.pdist(x, y, tx, ty)
	var stp := speed * dt
	if absf(tx - x) > 1.0:
		face = 1 if tx > x else -1
	if d <= stp or d < 0.01:
		x = tx
		y = ty
		return true
	x += (tx - x) / d * stp
	y += (ty - y) / d * stp
	return false
