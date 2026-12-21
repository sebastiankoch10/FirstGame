class_name Overlay
extends Control
## What lies on the world but under the HUD: damage numbers, the life bars of struck enemies and of elites, the small
## core of the hero while shots are near, and the arc that shows when her roll is ready again.

const NUMBER_LIFE := 0.7
const NUMBER_JOIN := 0.35         # hits on one target within this time add up in its newest number
const TRAIT_NAMES := {"fast": "SCHNELL", "shield": "SCHILD", "caller": "RUFER", "frost": "FROST", "guard": "WACHE"}

var sim: Sim
var cam: Camera3D
var numbers: Array = []           # {id, x, y, top, amount, t, age, kind}
var time := 0.0
var show_numbers := true

func setup(s: Sim, camera: Camera3D) -> void:
	sim = s
	cam = camera
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func handle(e: Dictionary) -> void:
	if e["t"] != "enemy_hit":
		return
	var id: int = e["id"]
	for i in range(numbers.size() - 1, -1, -1):
		var m: Dictionary = numbers[i]
		if m["id"] == id and m["age"] < NUMBER_JOIN:
			m["amount"] += e["amount"]
			m["t"] = minf(m["t"], 0.12)
			m["x"] = e["x"]
			m["y"] = e["y"]
			m["kind"] = maxi(m["kind"], e["kind"])
			return
	if numbers.size() >= 70:
		numbers.pop_front()
	numbers.append({"id": id, "x": e["x"], "y": e["y"], "top": e["top"], "amount": e["amount"], "t": 0.0, "age": 0.0, "kind": e["kind"]})

func _process(dt: float) -> void:
	time += dt
	var i := numbers.size() - 1
	while i >= 0:
		numbers[i]["t"] += dt
		numbers[i]["age"] += dt
		if numbers[i]["t"] >= NUMBER_LIFE:
			numbers.remove_at(i)
		i -= 1
	queue_redraw()

func _screen(x: float, y: float, h_px: float) -> Vector2:
	return cam.unproject_position(U.fig3(x, y, h_px) + Vector3(0, sim.map.floor_h(x, y) / U.UNITS_PER_M, 0))

func _draw() -> void:
	if sim == null:
		return
	var H := sim.horde
	var hero := sim.hero
	var view := U.view_rect(hero.x, hero.y, -40.0)
	# life bars: struck enemies, and every elite with its shield and traits
	for i in H.count:
		var elite := H.flags[i] & Horde.F_ELITE != 0
		if H.hp[i] <= 0.0 or (not elite and H.hp_trail[i] >= H.max_hp[i]) or not view.has_point(Vector2(H.x[i], H.y[i])):
			continue
		var top := maxf(45.0, 40.0 * H.scale[i] * Horde.BASE_TOP[H.kind[i]] + 6.0) + H.lift[i]
		var p := _screen(H.x[i], H.y[i], top)
		var w := 76.0 if elite else 34.0
		var h := 7.0 if elite else 4.0
		var r := Rect2(roundf(p.x - w * 0.5), roundf(p.y - h), w, h)
		draw_rect(r.grow(1.0), Color(0.02, 0.015, 0.03, 0.85))
		var part := clampf(H.hp[i] / H.max_hp[i], 0.0, 1.0)
		var tr := clampf(H.hp_trail[i] / H.max_hp[i], 0.0, 1.0)
		if tr > part:
			draw_rect(Rect2(r.position, Vector2(w * tr, h)), Ui.GOLD)
		draw_rect(Rect2(r.position, Vector2(w * part, h)), Color("FF7A3C") if elite else Ui.HP)
		if elite:
			var E: Dictionary = H.elites[H.ids[i]]
			draw_rect(r.grow(1.0), Ui.GOLD_LO, false, 1.0)
			if E["shield_max"] > 0.0 and E["shield"] > 0.0:
				draw_rect(Rect2(r.position + Vector2(0, -5), Vector2(w * float(E["shield"]) / float(E["shield_max"]), 3)), Color(0.62, 0.86, 1.0))
			var names: Array = []
			for tname in E["traits"]:
				names.append(TRAIT_NAMES.get(tname, ""))
			Ui.text(self, Ui.cond_b(), p.x, r.position.y - 16, " + ".join(names), 15, Ui.GOLD_HI, 1, 0.9)
	# the roll: an arc at her feet fills while it is not ready
	if hero.dodge_cooldown > 0.0 and not sim.over:
		var f := _screen(hero.x, hero.y, -8.0)
		var q := 1.0 - hero.dodge_cooldown / Hero.DODGE_COOLDOWN
		draw_arc(f, 26.0, PI * 0.15, PI * 0.85, 20, Color(0, 0, 0, 0.45), 4.0, true)
		draw_arc(f, 26.0, PI * 0.85 - PI * 0.7 * q, PI * 0.85, 20, Color(0.8, 0.9, 1.0, 0.85), 2.5, true)
	# her core shows while shots are near: only it can be hit
	var near := sim.shots.near
	if near > 0.03:
		var c := _screen(hero.x, hero.y, Hero.CORE_H + hero.jump_height)
		draw_circle(c, 7.5, Color(0, 0, 0, 0.55 * near))
		draw_circle(c, 5.0, Color(1.0, 1.0, 1.0, 0.95 * near))
		draw_arc(c, 9.0, 0.0, TAU, 24, Color(1.0, 0.3, 0.3, 0.8 * near), 1.5, true)
	if not show_numbers:
		return
	for m in numbers:
		var t: float = m["t"]
		var rise := 26.0 * (1.0 - (1.0 - t / NUMBER_LIFE) * (1.0 - t / NUMBER_LIFE))
		var p2 := _screen(m["x"], m["y"], float(m["top"]) + 8.0) - Vector2(0, rise)
		var amount := int(roundf(m["amount"]))
		var size := clampi(22 + int(sqrt(float(amount)) * 0.45), 22, 44)
		var pop := 1.0 + 0.4 * clampf(1.0 - t / 0.09, 0.0, 1.0)
		var a := clampf((NUMBER_LIFE - t) / 0.2, 0.0, 1.0)
		var col := Color(1.0, 0.98, 0.94) if int(m["kind"]) <= 0 else (Color(1.0, 0.72, 0.36) if int(m["kind"]) == 1 else Ui.element_col(int(m["kind"]) - 1))
		Ui.text(self, Ui.cond_b(), p2.x, p2.y, str(amount), int(size * pop), Color(col, a), 1, 0.9)
