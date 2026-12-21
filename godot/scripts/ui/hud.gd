class_name Hud
extends Control
## The HUD of a run after concept B of K75 (docs/Systeme/UI, HUD & Menues.md): the stone plate with the abilities, the
## line of experience with the level, the hits of the combo with the charges, the life globe with the lives, the time
## and the messages. Reads the game logic, never changes it.

const W := 1920.0
const H := 1080.0
const SIZE := 72.0
const ICON := 64.0
const PITCH := 84.0
const PLATE_X := 660.0
const PLATE_Y := 954.0
const PLATE_W := 600.0
const ACTIVE_X := 694.0
const PASSIVE_X := 986.0
const SLOT_Y := 970.0
const GLOBE_X := 574.0
const GLOBE_Y := 968.0
const GLOBE_R := 78.0
const RING_R := 98.0

var sim: Sim
var toasts: Array = []            # {text, t, col}
var time := 0.0
var level_pop := 0.0
var charge_pop := 0.0
var hint := ""

func setup(s: Sim) -> void:
	sim = s
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

func toast(text: String, col: Color = Ui.TEXT) -> void:
	toasts.append({"text": text, "t": 0.0, "col": col})
	if toasts.size() > 4:
		toasts.pop_front()

func handle(e: Dictionary) -> void:
	match e["t"]:
		"level_up":
			level_pop = 0.6
		"charge":
			charge_pop = 0.35
		"horde_event":
			if int(e["n"]) > 0:
				toast({"ring": "Sie kreisen dich ein", "wall": "Eine Front rueckt an", "pack": "Ein Rudel Spaeher", "swarm": "Der Schwarm kommt"}.get(e["kind"], ""), Ui.GOLD_HI)
		"elite_spawn":
			toast("Eine Elite naht", Color("FF9A5A"))
		"perfect_dodge":
			toast("Perfekt ausgewichen - Konter bereit", Ui.GOLD_HI)
		"revive":
			toast("Weiter! Noch %d Leben" % int(e["lives"]), Ui.UP)
		"ab_learn":
			toast(("Neu: %s" % e["title"]) if e["new"] else ("%s Rang %d" % [e["title"], int(e["rank"])]), Ui.element_col(e["el"]))
		"pickup":
			match e["kind"]:
				"heal":
					toast("Heiltrank  +%d Leben" % int(roundf(e["amount"])), Ui.UP)
				"bomb":
					toast("Bombe  %d Gegner" % int(e["amount"]), Ui.FIRE)
				"magnet":
					toast("Magnet", Color("62EFE7"))

func _process(dt: float) -> void:
	time += dt
	level_pop = maxf(0.0, level_pop - dt)
	charge_pop = maxf(0.0, charge_pop - dt)
	var i := toasts.size() - 1
	while i >= 0:
		toasts[i]["t"] += dt
		if toasts[i]["t"] > 3.2:
			toasts.remove_at(i)
		i -= 1
	queue_redraw()

func _draw() -> void:
	if sim == null:
		return
	# dark veils at the upper and the lower edge, so the HUD reads over every ground
	Ui.fade_v(self, Rect2(0, 0, W, 110), Color(0.016, 0.012, 0.024, 0.42), Color(0.016, 0.012, 0.024, 0.0))
	Ui.fade_v(self, Rect2(0, H - 250, W, 250), Color(0.016, 0.012, 0.024, 0.0), Color(0.016, 0.012, 0.024, 0.72))
	_time()
	if not sim.paused():          # a window is open: its lines stand where messages and combo are
		_messages()
		_combo()
	_plate()
	_globe()
	if hint != "":
		Ui.text(self, Ui.cond(), 28, H - 26, hint, 17, Color(Ui.MUTED, 0.75), 0, 0.6)

func _time() -> void:
	var t := int(sim.time)
	@warning_ignore("integer_division")
	Ui.text(self, Ui.serif(), W * 0.5, 25, "%02d:%02d" % [t / 60, t % 60], 21, Color("E9DCC0"), 1, 0.8)
	Ui.piece(self, "divider", W * 0.5, 44)

func _messages() -> void:
	var y := 78.0
	for m in toasts:
		var t: float = m["t"]
		var a := clampf(t / 0.18, 0.0, 1.0) * clampf((3.2 - t) / 0.5, 0.0, 1.0)
		var w := maxf(360.0, Ui.text_w(Ui.cond_b(), m["text"], 24) + 180.0)
		Ui.fade_h(self, Rect2(W * 0.5 - w * 0.5, y - 17, w, 34), Color(0.03, 0.025, 0.04, 0.72 * a))
		Ui.fade_h(self, Rect2(W * 0.5 - w * 0.5, y - 18, w, 1), Color(Ui.GOLD, 0.7 * a))
		Ui.fade_h(self, Rect2(W * 0.5 - w * 0.5, y + 17, w, 1), Color(Ui.GOLD, 0.7 * a))
		var col: Color = m["col"]
		Ui.text(self, Ui.cond_b(), W * 0.5, y, m["text"], 24, Color(col, a), 1, 0.8)
		y += 46.0

## The hits of the combo as slanted bars: done ones gold, the running one bright and lifted, red for a moment when
## damage set the combo back. The charges sit in the gaps between the combos.
func _combo() -> void:
	var hv := sim.heavy
	var n := hv.unlocked()
	@warning_ignore("integer_division")
	var groups := n / 3
	var sw := 34.0
	var gap := 6.0
	var bg := 40.0 if n >= 6 else gap
	var hh := 8.0
	var yy := PLATE_Y - 48.0
	var k := hv.seq
	var flow := n >= 6 and k >= 4
	var wide := n * sw + (n - 1) * gap + (groups - 1) * (bg - gap)
	var bx := W * 0.5 - wide * 0.5
	var broken := hv.seq_broken_at > 0.0 and sim.time - hv.seq_broken_at < 0.8
	for b in range(1, groups):
		# the charge points in the gap after combo b: charges c0 + 1 .. c0 + cnt
		var c0 := 0 if b == 1 else 2
		var cnt := 2 if b == 1 else 1
		var gx := bx + 3 * b * (sw + gap) + (b - 1) * (bg - gap) - gap + bg * 0.5
		var ready := hv.charge >= c0 + cnt
		for j in cnt:
			var on := c0 + j < hv.charge
			var name := "charge_2" if on and ready else ("charge_1" if on else "charge_0")
			var pop := 1.0 + (0.5 * charge_pop / 0.35 if on and c0 + j == hv.charge - 1 else 0.0)
			var t := Ui.tex(name)
			var s := Vector2(12, 12) * pop
			draw_texture_rect(t, Rect2(Vector2(gx + (j - (cnt - 1) * 0.5) * 15.0, yy + hh * 0.5) - s * 0.5, s), false,
				Color(1.0, 0.9, 0.6) if on else Color(1, 1, 1, 0.8))
	for i in range(1, n + 1):
		@warning_ignore("integer_division")
		var x0 := bx + (i - 1) * (sw + gap) + ((i - 1) / 3) * (bg - gap)
		var cur := i == k
		var done := i < k
		var lift := 2.0 if cur else 0.0
		var hi := (Color("FFF1C4") if flow else Color.WHITE) if cur else Color("FFF1C4")
		var lo := (Color("F6C95A") if flow else Color("F3E6C4")) if cur else Color("D6A955")
		if i >= 7 and done:
			lo = Color("E8B84A")
		if broken:
			hi = hi.lerp(Color("E64646"), 0.7)
			lo = lo.lerp(Color("A01C1C"), 0.7)
		if cur or done:
			if cur:
				draw_rect(Rect2(x0 - 4, yy - lift - 5, sw + 12, hh + 10), Color(hi, 0.14))
			var a := 0.85 if done else 1.0
			Ui.slant(self, x0, yy - lift, sw, hh, 0.445, Color(hi, a), Color(lo, a), Ui.VOID)
		else:
			Ui.slant(self, x0, yy, sw, hh, 0.445, Color(0.07, 0.055, 0.07, 0.9), Color(0.07, 0.055, 0.07, 0.9), Color("7A2A2A") if broken else Color("6B5431"))
	if hv.counter_until > sim.time:
		Ui.text(self, Ui.cond_b(), W * 0.5, yy - 22, "KONTER", 18, Color(Ui.GOLD_HI, 0.75 + 0.25 * sin(time * 14.0)), 1, 0.8)

func _plate() -> void:
	var P := sim.progress
	Ui.piece(self, "plate", PLATE_X - 44.0, PLATE_Y - 15.0, true)
	# the golden seam between active and passive places
	var seam := PLATE_X + PLATE_W * 0.5
	draw_line(Vector2(seam, PLATE_Y + 22), Vector2(seam, PLATE_Y + 82), Color(Ui.GOLD, 0.55), 1.0)
	Ui.diamond(self, seam, PLATE_Y + 52, 4.0, Ui.GOLD)
	# three active places on the left of the seam, three passive ones on the right, in the order they were learned
	for g in 2:
		var list: Array = sim.abilities.active if g == 0 else sim.abilities.passive
		for i in 3:
			var x := (ACTIVE_X if g == 0 else PASSIVE_X) + i * PITCH
			Ui.piece(self, "slot", x - 4.0, SLOT_Y - 4.0, true)
			if i < list.size():
				_ability(x, SLOT_Y, list[i])
	# experience: a golden line on the upper edge, the level in the medallion on it
	var x0 := PLATE_X + 18.0
	var x1 := PLATE_X + PLATE_W - 18.0
	var y := PLATE_Y - 3.0
	draw_rect(Rect2(x0, y - 2, x1 - x0, 5), Color(0.03, 0.02, 0.03, 0.9))
	var part := clampf(P.xp / maxf(1.0, P.xp_needed), 0.0, 1.0)
	if part > 0.0:
		Ui.fade_v(self, Rect2(x0, y - 2, (x1 - x0) * part, 5), Ui.GOLD_HI, Color("D6A955"))
		draw_rect(Rect2(x0 + (x1 - x0) * part - 2, y - 3, 3, 7), Color(1, 0.97, 0.85, 0.9))
	draw_rect(Rect2(x0, y - 2, x1 - x0, 5), Color(Ui.GOLD_LO, 0.8), false, 1.0)
	var pop := 1.0 + 0.35 * level_pop / 0.6
	var mt := Ui.tex("medal")
	var ms := Vector2(70, 70) * pop
	draw_texture_rect(mt, Rect2(Vector2(W * 0.5, y) - ms * 0.5, ms), false)
	Ui.text(self, Ui.serif_b(), W * 0.5, y - 1, str(P.level), int(22 * pop), Ui.GOLD_HI.lerp(Color.WHITE, level_pop / 0.6), 1, 0.8)

## An ability in its place: the symbol of its form in its element, the rank in a diamond at the corner. An active
## one shows its cooldown as a dark part that opens clockwise (with seconds from 1.5 s) and a bright frame when it is
## ready; a shield shows how much it still takes (the part it lost is dark, it lights up when it closes again).
func _ability(x: float, y: float, f: Form) -> void:
	draw_texture_rect(Ui.ability_icon(f.key, f.el), Rect2(x + 4, y + 4, ICON, ICON), false)
	if f.active:
		var full: float = f.values(sim)["cooldown"]
		var left := f.cooldown
		if left > 0.0:
			Ui.pie(self, x + SIZE * 0.5, y + SIZE * 0.5, ICON * 0.5, 1.0 - left / maxf(1.0, full), Color(0.02, 0.015, 0.03, 0.74))
			if full >= 90.0 and left > 6.0:
				Ui.text(self, Ui.serif_b(), x + SIZE * 0.5, y + SIZE * 0.5, "%.1f" % (left / 60.0), 20, Ui.TEXT, 1, 0.9)
		else:
			draw_rect(Rect2(x + 3, y + 3, ICON + 2, ICON + 2), Color(Ui.GOLD_HI, 0.9), false, 2.0)
			draw_rect(Rect2(x + 1, y + 1, ICON + 6, ICON + 6), Color(Ui.GOLD_HI, 0.25), false, 2.0)
	elif f.key == "schild":
		var part := clampf(f.cur / maxf(1.0, f.cap), 0.0, 1.0)
		if part < 1.0:
			draw_rect(Rect2(x + 4, y + 4, ICON, ICON * (1.0 - part)), Color(0.02, 0.015, 0.03, 0.74))
			draw_rect(Rect2(x + 4, y + 4 + ICON * (1.0 - part) - 1.0, ICON, 2.0), Color(Ui.element_col(f.el), 0.9))
		if f.flash > 0.0:
			draw_rect(Rect2(x + 3, y + 3, ICON + 2, ICON + 2), Color(Ui.element_col(f.el), clampf(f.flash / 0.3, 0.0, 1.0)), false, 2.0)
	Ui.piece(self, "rank", x + SIZE - 4.0, y + SIZE - 4.0)
	Ui.text(self, Ui.serif_b(), x + SIZE - 4.0, y + SIZE - 5.0, str(f.rank), 15, Ui.GOLD_HI, 1, 0.8)

func _globe() -> void:
	var hero := sim.hero
	var part := clampf(hero.hp / maxf(1.0, hero.max_hp), 0.0, 1.0)
	var trail := clampf(hero.hp_trail / maxf(1.0, hero.max_hp), 0.0, 1.0)
	var low := part <= 0.3
	var flash := clampf(hero.hurt_flash / 0.2, 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(time * 9.0) if low else 0.0
	var red := maxf(flash * 0.6, pulse * 0.45)
	if red > 0.0:
		for i in 5:
			draw_arc(Vector2(GLOBE_X, GLOBE_Y), RING_R + 3.0 + i * 3.0, 0.0, TAU, 48, Color(1.0, 0.23, 0.19, red * (0.5 - i * 0.09)), 3.0, true)
	Ui.piece(self, "globe_0", GLOBE_X - 130.0, GLOBE_Y - 130.0, true)
	if trail > part:
		Ui.liquid(self, GLOBE_X, GLOBE_Y, GLOBE_R, trail, Ui.GOLD_HI, Ui.GOLD_LO, time * 2.0, 3.0)
	if part > 0.0:
		Ui.liquid(self, GLOBE_X, GLOBE_Y, GLOBE_R, part, Color("FF5A48"), Color("4A050A"), time * 2.6, 4.0)
	if flash > 0.0:
		draw_circle(Vector2(GLOBE_X, GLOBE_Y), GLOBE_R, Color(1, 1, 1, 0.3 * flash))
	Ui.piece(self, "globe_1", GLOBE_X - 130.0, GLOBE_Y - 130.0, true)
	if hero.guard_time > 0.0:
		draw_arc(Vector2(GLOBE_X, GLOBE_Y), RING_R + 7.0, -PI * 0.5, -PI * 0.5 + TAU * hero.guard_time / Sim.REVIVE_GUARD, 48, Color(0.7, 0.85, 1.0, 0.9), 4.0, true)
	Ui.text(self, Ui.serif_b(), GLOBE_X, GLOBE_Y - 10, str(int(ceilf(hero.hp))), 40, Color("FFF6E2").lerp(Color.WHITE, flash), 1, 0.9)
	Ui.text(self, Ui.serif_b(), GLOBE_X, GLOBE_Y + 21, "VON %d" % int(ceilf(hero.max_hp)), 13, Color("F1C9B8"), 1, 0.8)
	# the lives of the run as hearts above the globe
	for i in Sim.LIVES:
		Ui.piece(self, "heart_0" if i < sim.lives else "heart_1", GLOBE_X + (i - (Sim.LIVES - 1) * 0.5) * 32.0, GLOBE_Y - RING_R - 24.0)
