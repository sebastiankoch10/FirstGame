class_name DodgeView
extends Node3D
## A perfect dodge as a picture, no word (user 26.12.2026: "ich moechte, dass man stattdessen irgendwas Visuelles
## sieht"; chosen by click out of three: "Trugbild"). The blow meets only a red image of her, where her roll began: it is
## cut in two and burns away. While the counter of the Samurai waits, her outline glows, and it flares with the counter.

const ECHO := preload("res://shaders/figure_echo.gdshader")
const HALO := preload("res://shaders/figure_halo.gdshader")
const TIME := 0.8                 # how long the image stands
const AGAIN := 0.25               # a blow of many at once is one dodge
const EMBER := Color(1.0, 0.36, 0.16)

var sim: Sim
var fx: Fx                        # sparks and light; without it only the figures show
var _echo := FigurePages.new()
var _halo := FigurePages.new()
var _t := 10.0                    # seconds since the last perfect dodge
var _spot := Vector3.ZERO         # where the blow met her image
var _frame := 0
var _flip := false
var _side := 1.0                  # to which side of the picture the upper half slides
var _ready := 0.0                 # how strongly her readiness shows

func setup(s: Sim, actors: Array) -> void:
	sim = s
	_echo.setup(actors, 2, ECHO, 0.5)
	_halo.setup(actors, 1, HALO, 0.5)
	_halo.tune("pull", 0.3)       # behind her
	add_child(_echo)
	add_child(_halo)

## The Arkanistin has no counter: she shows the image only.
func waits() -> bool:
	return sim.hero.klass == "samurai" and sim.heavy.counter_until > sim.time

func handle(e: Dictionary) -> void:
	if e["t"] == "perfect_dodge" and _t > AGAIN:
		_begin(e)
	elif e["t"] == "heavy_start" and e["counter"]:
		_ready = maxf(_ready, 1.6)

func _begin(e: Dictionary) -> void:
	_t = 0.0
	var hero := sim.hero
	var at := Vector2(hero.roll_x, hero.roll_y) if sim.time - hero.roll_t < 1.0 else Vector2(e["x"], e["y"])
	_spot = U.to3(at.x, at.y, sim.map.floor_h(at.x, at.y))
	var c := _echo.cells("idle", U.dir8(U.pdir(at.x, at.y, e["ex"], e["ey"])))
	_frame = c[0]
	_flip = c[2]
	_side = 1.0 if float(e["ex"]) < at.x else -1.0
	if fx != null and fx.enabled:
		fx.burst("ember", _spot + Vector3(0, 0.7, 0), 0.7)
		fx.flash(_spot + Vector3(0, 0.8, 0), EMBER, 4.0, 3.5, 0.3, 0.05, 0.0)

## pos, frame, flip, lift: her picture of this moment (WorldView._hero).
func update(dt: float, pos: Vector3, frame: int, flip: bool, lift: float) -> void:
	_t += dt
	_echo.begin()
	if _t < TIME:
		_draw_image(_t / TIME)
	_echo.end()
	var on := waits()
	_ready = lerpf(_ready, 1.0 if on else 0.0, 1.0 - exp(-dt * (14.0 if on else 7.0)))
	_halo.begin()
	if _ready > 0.02:
		_halo.add(pos, frame, flip, minf(1.5, _ready) * (0.86 + 0.14 * sin(sim.time * 9.0)), lift, Color(EMBER.r, EMBER.g, EMBER.b, 0.0))
	_halo.end()

## The two halves of her image slide apart along the cut and burn away from it.
func _draw_image(q: float) -> void:
	var gap := smoothstep(0.08, 1.0, q)
	for half in [1.0, -1.0]:
		var upper: bool = half > 0.0
		var off := Vector3(_side * gap * (0.46 if upper else -0.10), -0.10 * gap * gap if upper else 0.0, 0.0)
		_echo.add(_spot + off, _frame, _flip, half * (0.001 + q), 0.0, Color(EMBER.r, EMBER.g, EMBER.b, 0.0))
