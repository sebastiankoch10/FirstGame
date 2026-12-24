class_name Vista
extends RefCounted
## When the camera of the game stands back (world rule, user 24.12.2026: "Kamera mit Ausblick"): at a vista of the map
## (a landmark, an edge over the depth; MapGen hands them as "vistas" [x, y, r]) while no fight is on round her, and for
## a moment when a boss enters. In a fight the camera stays as it was. step() gives the pull the camera should have
## (CameraRig.pull_want); lean is how far its target leans towards the vista (world units).

const VISTA_PULL := 0.62        # share of the full pull at a vista
const BOSS_TIME := 2.8          # seconds the camera stands back when a main boss enters
const MINI_TIME := 1.6          # a lesser boss: shorter and less
const MINI_PULL := 0.55
const CALM_R := 600.0           # enemies this near count as a fight
const CALM_FEW := 3             # up to this many do not hold the camera
const CALM_MANY := 10           # from this many it stays as in every fight
const LEAN := 70.0              # world units the target leans towards a vista at most
const COUNT_EVERY := 0.2

var lean := Vector2.ZERO
var _boss_t := 0.0
var _boss_k := 0.0
var _calm := 1.0
var _count_t := 0.0

func handle(e: Dictionary) -> void:
	if e["t"] != "boss_spawn":
		return
	if e.get("main", false):
		_boss_t = BOSS_TIME
		_boss_k = 1.0
	elif _boss_t <= 0.0:
		_boss_t = MINI_TIME
		_boss_k = MINI_PULL

## The share of calm round her: 1 with a few enemies near, 0 in a fight or while a boss lives.
static func calm(sim: Sim) -> float:
	if not sim.bosses.list.is_empty():
		return 0.0
	var H := sim.horde
	var n := 0
	for i in H.count:
		if H.hp[i] > 0.0 and absf(H.x[i] - sim.hero.x) < CALM_R and absf(H.y[i] - sim.hero.y) < CALM_R:
			n += 1
			if n >= CALM_MANY:
				return 0.0
	return 1.0 - smoothstep(float(CALM_FEW), float(CALM_MANY), float(n))

func step(sim: Sim, dt: float) -> float:
	_boss_t = maxf(0.0, _boss_t - dt)
	_count_t -= dt
	if _count_t <= 0.0:
		_count_t = COUNT_EVERY
		_calm = calm(sim)
	var best := 0.0
	var to := Vector2.ZERO
	if _calm > 0.0:
		var h := Vector2(sim.hero.x, sim.hero.y)
		for v in sim.map.data.get("gen", {}).get("vistas", []):
			var d := h.distance_to(Vector2(v[0], v[1]))
			var w := 1.0 - smoothstep(float(v[2]) * 0.55, float(v[2]), d)
			if w > best:
				best = w
				to = (Vector2(v[0], v[1]) - h).limit_length(LEAN)
	lean = lean.lerp(to * best * _calm, 1.0 - exp(-dt * 1.6))
	return maxf(best * _calm * VISTA_PULL, _boss_k if _boss_t > 0.0 else 0.0)
