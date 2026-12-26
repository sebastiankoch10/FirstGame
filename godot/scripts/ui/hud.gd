class_name Hud
extends Control
## The HUD of a run after concept B of K75 (docs/Systeme/UI, HUD & Menues.md): the stone plate with the abilities, the
## line of experience with the level, over it the three packages of her hits (PackSigns), the life globe with the lives, the time
## and the messages; right of the plate the element globe with the seven containers on an arc around it (concept "B
## Bogen" of K57, hud_orbs_draw). Reads the game logic, never changes it.

const W := 1920.0
const H := 1080.0
const SIZE := 72.0
const ICON := 64.0
const PITCH := 84.0
## The bar (user 25.12.2026): the three active abilities below, the three passive ones smaller above them, beside both
## her weapon with the orb in its socket.
const PLATE_X := 770.0
const PLATE_Y := 877.0
const PLATE_W := 380.0
const PLATE := Rect2(PLATE_X, PLATE_Y + 17.0, PLATE_W, 178.0)
const HINT_W := PLATE_X - 228.0   # widest line of the key hint, short of the ring of the life orb
const ACTIVE_X := 792.0
const SLOT_Y := 982.0
const SMALL := 56.0                # a passive place
const PASSIVE_X := 818.0
const PASSIVE_Y := 910.0
const PASSIVE_PITCH := 72.0
const HITS := Vector2(1097.0, 972.0)   # middle of the place of her weapon
const STORY_Y := 718.0             # the sentences of the story, above the packages of her hits
const GLOBE_X := 684.0
const GLOBE_Y := 968.0
const GLOBE_R := 78.0
const RING_R := 98.0
const EX := 1236.0                # the seven containers: a rosette in a frame like that of the life orb
const EY := 968.0
const ROSE_R := 47.0
const ROSE_MID := 5                # the element in the middle (light), the others around it
const ORB_R := 19.0
## The minimap top right in its stone frame (hud_corner, hud_minimap_geometry): the frame 236 wide, the map a square of
## 220 inside it, the land fitted to it with 2 pixels to spare.
const MAP_FX := W - 28.0 - 236.0
const MAP_FY := 28.0
const MAP_SIZE := 220.0
const MAP_LAND := Rect2(MAP_FX + 10.0, MAP_FY + 10.0, 216.0, 216.0)
## No mark of the run and no arrow lies in the corner of the minimap (map_marker_screen hole).
const MAP_HOLE := Rect2(MAP_FX - 44.0, 0.0, W - MAP_FX + 44.0, MAP_FY + 236.0 + 30.0)
const MAP_FOG := Color8(8, 12, 16)

var sim: Sim
var toasts: Array = []            # {text, t, col}
var time := 0.0
var level_pop := 0.0
var orb_menu := false             # the menu of the orbs lies over the signs of the packages: they wait behind it
var charge_pop := 0.0             # a hit gave its charge: the sign of her package swells
var pack_pop: Array[float] = [0.0, 0.0, 0.0]        # a new package or a new form: its sign swells longer
var react_pop := {}               # pair key -> seconds its name still lights up at the places that react
var hint := ""
var _hint_src := ""
var _hint_lines: Array[String] = []
var _plate_box: StyleBoxTexture
var test_line := ""                # the boss test: what it tests (top left, above its keys)
var test_keys: Array = []          # the boss test: its keys, a line each
var land: MapLand                  # the picture of the land, shared with the world map
var fog_img: ImageTexture          # the unexplored cells, drawn again twice a second (hud_minimap_fog)
var fog_tex := CanvasTexture.new()
var fog_t := 0.0

func setup(s: Sim) -> void:
	sim = s
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS   # the symbols of the abilities
	if parts.is_empty():
		_build()

## The parts of the HUD, the lower ones first. Each keeps its drawing until what it shows changes (HudPart): a part's
## list of states must name everything its drawing reads.
func _build() -> void:
	_part(_veil)
	_part(_time, func(): return [int(sim.time) if sim.room == null else sim.room.minute * 60])
	_part(_boss_bar, _boss_state)
	_part(_minimap, _live.bind(func(): return land != null))
	_part(func(ci): Buffs.hud_draw(ci, sim, MAP_FX - 18.0), _live.bind(func(): return not Buffs.cached(sim).is_empty()))   # what works on her, from the minimap to the left (buff_hud_draw, K78)
	_part(_stage_line, _stage_state)
	_part(_banner, _banner_state)
	# a window is open: its lines stand where messages and combo are
	_part(_messages, _messages_state)
	for p in Packs.COUNT:
		_plain(_pack.bind(p), _pack_state.bind(p))
	_part(_charges, _charges_state)
	_part(_story, func(): return HudPart.NONE if sim.paused() or sim.story.line.is_empty() else [sim.story.line["text"], sim.story.line["a"], sim.story.line["final"]])
	_part(_plate, func(): return [sim.runes.on])
	for k in 6:                       # three active places below, three passive ones above them
		@warning_ignore("integer_division")
		var r := place(k / 3, k % 3)
		_plain(_slot.bind(r, k), _slot_state.bind(k))
		_plain(_clock.bind(r, k), _clock_state.bind(k))
		_plain(_badge.bind(r, k), _badge_state.bind(k))
		if k < 3:
			_plain(_reaction.bind(r, k), _reaction_state.bind(k))
	_plain(_hits, func(): return [sim.hero.klass, sim.elements.weapon_el])
	RuneHud.build(self)
	_part(_level, func(): return [sim.progress.xp, sim.progress.xp_needed, sim.progress.level, level_pop])
	_part(_globe_back, func(): return [_globe_red()])
	_part(_globe_life, _live.bind(func(): return true))      # its surface always moves
	_part(_globe_front, func(): return [ceilf(sim.hero.hp), ceilf(sim.hero.max_hp), sim.hero.hurt_flash, sim.hero.guard_time, sim.lives])
	_part(_orb_frame)
	for el in Elements.COUNT:
		var glow := _plain(func(ci): _orb_glow(ci, el, orb_pos(el), 1.0), func(): return [1] if sim.elements.count(el) > 0 else HudPart.NONE)
		glows.append(glow)
		_plain(func(ci): _orb_body(ci, el, orb_pos(el), sim.elements.count(el) > 0, sim.elements.fill(el), false),
			func(): return [1.0 if sim.elements.count(el) > 0 else sim.elements.fill(el), sim.elements.count(el) > 0])
	for el in Elements.COUNT:
		_plain(func(ci): _orb_count(ci, orb_pos(el), sim.elements.count(el)), func(): return [sim.elements.count(el)] if sim.elements.count(el) > 1 else HudPart.NONE)
	RuneHud.build_guard(self)
	_part(_orb_tip, _live.bind(func(): return not sim.runes.on and not sim.paused() and orb_at(Ui.mouse(self)) >= 0))
	_part(_hint, func(): return HudPart.NONE if hint == "" else [hint, _hint_alpha()])
	_part(_points, _live.bind(func(): return sim.talents.points_free(sim) > 0 and not sim.over))
	_part(_lines, func(): return _line_list())
	_part(func(ci): DamageMeter.hud_draw(ci, sim, _meter_y()), _meter_state)

var parts: Array[HudPart] = []
var glows: Array[HudPart] = []     # the glow round each full container: it breathes by its own strength, its drawing stays

func _part(paint: Callable, state: Callable = Callable()) -> HudPart:
	var p := HudPart.make(paint, state)
	parts.append(p)
	add_child(p)
	return p

## A part of the game without runes: in the trial of the runes (Runes) others stand in its place (RuneHud).
func _plain(paint: Callable, state: Callable) -> HudPart:
	return _part(paint, func(): return HudPart.NONE if sim.runes.on else state.call())

## The state of a part that moves all the time: drawn in every picture while on() holds, else nothing.
static func _live(on: Callable) -> Variant:
	return null if on.call() else HudPart.NONE

func toast(text: String, col: Color = Ui.TEXT) -> void:
	toasts.append({"text": text, "t": 0.0, "col": col})
	if toasts.size() > 4:
		toasts.pop_front()

func handle(e: Dictionary) -> void:
	match e["t"]:
		"level_up":
			level_pop = 0.6
		"charge":
			charge_pop = POP
		"pack_open":
			var p := int(e["pack"])
			pack_pop[p] = PACK_POP
			toast("Auto-Hits %d bis %d sind da%s" % [p * 3 + 1, p * 3 + 3, "" if p < 2 else " - mit dem Finale"], Ui.GOLD_HI)
			if p == 2:
				pack_pop[0] = PACK_POP
				toast("Paket 1: %s" % Packs.MUSTER_NAMES[e["muster"]], Ui.GOLD_HI)
		"rx_ignite":
			react_pop[Reactions.key(int(e["a"]), int(e["el"]))] = REACT_POP
		"horde_event":
			if int(e["n"]) > 0:
				toast({"ring": "Sie kreisen dich ein", "wall": "Eine Front rueckt an", "pack": "Ein Rudel Spaeher", "swarm": "Der Schwarm kommt"}.get(e["kind"], ""), Ui.GOLD_HI)
		"elite_spawn":
			toast("Ein gelbes Pack naht", Color("FFC24A"))
		"place":
			toast(e["text"], Ui.element_col(e["el"]) if e["kind"] == "shrine" and e["phase"] == "done" else e["col"])
		"goal_done":
			toast(e["text"], e["col"])
		"hall_text":
			toast(e["text"], Ui.GOLD_HI)
		"mev_found", "mev_portal", "stage_next", "run_resumed", "test_start":   # a generated map, the way down, a resumed run, a test
			toast(e["text"], e["col"])
		"perfect_dodge":
			toast("Perfekt ausgewichen - Konter bereit", Ui.GOLD_HI)
		"revive":
			toast("Weiter! Noch %d Leben" % int(e["lives"]), Ui.UP)
		"ab_learn":
			toast(("Neu: %s" % e["title"]) if e["new"] else ("%s Rang %d" % [e["title"], int(e["rank"])]), Ui.element_col(e["el"]))
		"rune_set":
			toast("%s: %s-Rune eingesetzt" % [e["title"], Runes.NAMES[e["rune"]]], RuneSigns.col(e["rune"]))
		"orb_grant":
			toast("Elementkugel: %s" % e["name"], Ui.element_col(e["el"]))
		"gear_get":
			toast(e["text"], Gear.RARITY_COL[int(e["rarity"])])
		"gear_full":
			toast(e["text"], Gear.NOTE_BAD)
		"discharge":
			toast(e["name"], Arcane.FLAWLESS_COL if e["flawless"] else Arcane.CHARGE_COL)
		"talent_stage":
			toast("Klassenbaum: %s" % e["name"], TalentWindow.POINT_COL)
		"element_seen":
			toast("Neues Element entdeckt: %s" % e["name"], Ui.element_col(e["el"]))
		"rx_gift":
			toast("Gabe: %s" % e["title"], Arcane.FLAWLESS_COL)
		"account_level":
			var np := int(e["points"])
			toast("Kontostufe %d: +%d Talentpunkt%s" % [int(e["level"]), np, "e" if np > 1 else ""], Account.TOAST_COL)
		"ab_element":
			toast("%s: %s verknuepft" % [e["title"], AbilityData.element_name(e["el"])], Ui.element_col(e["el"]))
		"ab_socket":
			# K85: an orb in the second socket
			if e["same"]:
				toast("%s: zwei Kugeln %s, staerkere Treffer" % [e["title"], AbilityData.element_name(e["el2"])], Ui.element_col(e["el2"]))
			else:
				toast("%s + %s: seine Treffer zuenden %s" % [e["title"], AbilityData.element_name(e["el2"]), e["react"]], Ui.element_col(e["el2"]))
		"weapon_orb":
			toast("Auto-Hit: %s im Sockel der Waffe" % AbilityData.element_name(e["el"]), Ui.element_col(e["el"]))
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
	for p in pack_pop.size():
		pack_pop[p] = maxf(0.0, pack_pop[p] - dt)
	for k in react_pop.keys():
		react_pop[k] -= dt
		if react_pop[k] <= 0.0:
			react_pop.erase(k)
	var i := toasts.size() - 1
	while i >= 0:
		toasts[i]["t"] += dt
		if toasts[i]["t"] > 3.2:
			toasts.remove_at(i)
		i -= 1
	if sim == null:
		return
	for p in parts:
		p.look()
	for el in glows.size():
		glows[el].self_modulate.a = _orb_breath(time, sim.elements.pulse[el])

## Dark veils at the upper and the lower edge, so the HUD reads over every ground.
func _veil(ci: CanvasItem) -> void:
	Ui.fade_v(ci, Rect2(0, 0, W, 110), Color(0.016, 0.012, 0.024, 0.42), Color(0.016, 0.012, 0.024, 0.0))
	Ui.fade_v(ci, Rect2(0, H - 250, W, 250), Color(0.016, 0.012, 0.024, 0.0), Color(0.016, 0.012, 0.024, 0.72))

## The key hint in as many lines as fit left of the ring of the life orb.
func _hint(ci: CanvasItem) -> void:
	if hint != _hint_src:
		_hint_src = hint
		_hint_lines = [""]
		for part in hint.split("  "):
			var l := _hint_lines[-1] + ("  " if _hint_lines[-1] != "" else "") + part
			if _hint_lines[-1] != "" and Ui.text_w(Ui.hud(), l, 17) > HINT_W:
				_hint_lines.append(part)
			else:
				_hint_lines[-1] = l
	for i in _hint_lines.size():
		Ui.text(ci, Ui.hud(), 28, H - 26 - (_hint_lines.size() - 1 - i) * 22, _hint_lines[i], 17, Color(Ui.MUTED, _hint_alpha()), 0, 0.6)

## Quieter after the first minute.
func _hint_alpha() -> float:
	return lerpf(0.75, 0.3, clampf((sim.time - 60.0) / 10.0, 0.0, 1.0))

## Free talent points wait in the window [T].
func _points(ci: CanvasItem) -> void:
	Ui.text(ci, Ui.hud_b(), W - 28, H - 26, "Talentpunkte frei: %d   [T]" % sim.talents.points_free(sim), 18, Color(TalentWindow.POINT_COL, 0.7 + 0.3 * sin(time * 3.0)), 2, 0.7)

## The lines top left: what the test helpers of the pause (Optionen) say is on (hud_cheat_draw), what the boss test
## tests and its keys; each [text, colour].
func _line_list() -> Array:
	var out: Array = []
	if sim.cheat_god:
		out.append(["Testhilfe: Unverwundbar", Color("FFAA78")])
	if sim.cheat_oneshot:
		out.append(["Testhilfe: Jeder Treffer toetet", Color("FFAA78")])
	if test_line != "":
		out.append([test_line, Color("A7DEDC")])
	for k in test_keys:
		out.append([k, Color("A7DEDC") if k == test_line else Color(Ui.TEXT, 0.92)])
	return out

func _lines(ci: CanvasItem) -> void:
	var lines := _line_list()
	ci.draw_rect(Rect2(0, 12, 620, 24.0 * lines.size() + 12.0), Color(0.03, 0.02, 0.03, 0.78))
	var ty := 34.0
	for line in lines:
		Ui.text(ci, Ui.hud(), 28, ty, line[0], 18, line[1], 0, 0.6)
		ty += 24.0

## The small damage meter (dmeter_hud_draw, K70), below those lines while they stand; none beside the list of the test
## room. Its rows are summed four times a second (DamageMeter.hud_rows).
func _meter_y() -> float:
	var n := _line_list().size()
	return 28.0 if n == 0 else 12.0 + 24.0 * n + 28.0

func _meter_state() -> Array:
	if not DamageMeter.on() or (sim.room != null and sim.room.show_list):
		return HudPart.NONE
	DamageMeter.hud_rows(sim)
	return [_meter_y(), DamageMeter._hud_at]

## The world point under a point of the minimap, or Vector2.INF off its land (hud_minimap_hit).
static func minimap_at(p: Vector2) -> Vector2:
	if not MAP_LAND.has_point(p):
		return Vector2.INF
	return (p - MAP_LAND.position) / MAP_LAND.size.x * U.size

## The world map in small (hud_minimap): the land, the unexplored part dark, the found places, the goal, the dropped
## gear, the boss place, what the camera sees, her marks and her pin; a left click sets a mark, a right click removes one.
func _minimap(ci: CanvasItem) -> void:
	Ui.piece(ci, "mapframe_0", MAP_FX - 44.0, MAP_FY - 30.0, true)
	ci.draw_rect(Rect2(MAP_FX + 8.0, MAP_FY + 8.0, MAP_SIZE, MAP_SIZE), Color(Color("0c0a0e"), 0.8))
	var L := MAP_LAND
	var k := L.size.x / U.size
	ci.draw_texture_rect(land.tex(), L, false, Color(1, 1, 1, 0.85))
	var P := sim.places
	if P.placed and P.cols > 0:
		if fog_img == null or time >= fog_t:
			fog_t = time + 0.5
			var img := MapLand.fog_image(P, MAP_FOG)
			if fog_img == null:
				fog_img = ImageTexture.create_from_image(img)
				fog_tex.diffuse_texture = fog_img
				fog_tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			else:
				fog_img.update(img)
		var span := U.size / Places.CELL       # the cells reach past the land; only its part is drawn
		ci.draw_texture_rect_region(fog_tex, L, Rect2(0, 0, span, span), Color(1, 1, 1, 0.72))
		for pl in P.list:
			if pl["found"]:
				MapLand.icon(ci, pl["kind"], L.position.x + pl["x"] * k, L.position.y + pl["y"] * k, 0.6, sim.map.world)
	MapLand.event_icons(ci, sim, L.position.x, L.position.y, k, 0.6)
	var g := MapLand.goal(sim)
	if not g.is_empty():
		MapLand.icon(ci, "goal", L.position.x + float(g["x"]) * k, L.position.y + float(g["y"]) * k, 0.66)
	for d in sim.gear.drops:                     # equipment_minimap_draw
		Ui.diamond(ci, L.position.x + d["x"] * k, L.position.y + d["y"] * k, 4.0, Gear.RARITY_COL[int(d["item"]["rarity"])], Color(0, 0, 0, 0.8))
	if sim.course.enabled(sim):                  # the boss place, a small gate
		var c := L.position + sim.map.hall.get_center() * k
		var tc := Color(Color("ecc880"), 0.9)
		ci.draw_rect(Rect2(c.x - 5.0, c.y - 3.0, 10.0, 7.0), tc, false, 1.5)
		ci.draw_rect(Rect2(c.x - 1.5, c.y - 6.0, 3.0, 3.0), tc)
	var v := U.view_rect(sim.hero.x, sim.hero.y)
	var v0 := Vector2(maxf(0.0, v.position.x), maxf(0.0, v.position.y))
	var v1 := Vector2(minf(U.size, v.end.x), minf(U.size, v.end.y))
	ci.draw_rect(Rect2(L.position + v0 * k, (v1 - v0) * k), Color(Color("e9dcc0"), 0.45), false, 1.5)   # what the camera sees
	var now := Time.get_ticks_msec()
	for m in sim.markers.list:                   # inside the frame
		MapLand.marker(ci, m, clampf(L.position.x + m["x"] * k, MAP_FX + 20.0, MAP_FX + 8.0 + MAP_SIZE - 12.0),
			clampf(L.position.y + m["y"] * k, MAP_FY + 32.0, MAP_FY + 8.0 + MAP_SIZE - 2.0), now, true)
	MapLand.icon(ci, "player", L.position.x + clampf(sim.hero.x, 0.0, U.size) * k, L.position.y + clampf(sim.hero.y, 0.0, U.size) * k - 3.0, 0.6)
	Ui.piece(ci, "mapframe_1", MAP_FX - 44.0, MAP_FY - 30.0, true)   # the shade over the edge and the corners of the frame

func _time(ci: CanvasItem) -> void:
	var t := int(sim.time) if sim.room == null else sim.room.minute * 60   # the test room: the minute of its strength
	@warning_ignore("integer_division")
	Ui.text(ci, Ui.serif(), W * 0.5, 25, "%02d:%02d" % [t / 60, t % 60], 21, Color("E9DCC0"), 1, 0.8)
	Ui.piece(ci, "divider", W * 0.5, 44)

## The course of the level (dwp_hud_draw): in the mist a red veil pulses at the edges of the screen (150, 40, 90), and a
## band under the top block says where to go, how long the way stays open, or when the boss place wakes; the messages
## stand below it.
func _course(ci: CanvasItem, y: float) -> bool:
	var line := sim.course.hud(sim)
	if line.is_empty():
		return false
	if line["veil"] > 0.0:
		var k := 0.25 + 0.15 * sin(time * 1000.0 / 140.0)
		var red := Color8(150, 40, 90)
		var e := 40.0
		Ui.fade_v(ci, Rect2(0, 0, W, e), Color(red, k), Color(red, 0.0))
		Ui.fade_v(ci, Rect2(0, H - e, W, e), Color(red, 0.0), Color(red, k))
		_fade_x(ci, Rect2(0, 0, e, H), Color(red, k), Color(red, 0.0))
		_fade_x(ci, Rect2(W - e, 0, e, H), Color(red, 0.0), Color(red, k))
	var w := maxf(420.0, Ui.text_w(Ui.hud_b(), line["text"], 24) + 200.0)
	var col: Color = line["col"]
	Ui.fade_h(ci, Rect2(W * 0.5 - w * 0.5, y - 18, w, 36), Color(0.03, 0.025, 0.04, 0.8))
	Ui.fade_h(ci, Rect2(W * 0.5 - w * 0.5, y - 19, w, 1), Color(col, 0.75))
	Ui.fade_h(ci, Rect2(W * 0.5 - w * 0.5, y + 18, w, 1), Color(col, 0.75))
	Ui.text(ci, Ui.hud_b(), W * 0.5, y, line["text"], 24, col, 1, 0.85)
	return true

## A box whose colour runs from the left to the right.
func _fade_x(ci: CanvasItem, r: Rect2, left: Color, right: Color) -> void:
	ci.draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
		PackedColorArray([left, right, right, left]))

## Where the messages end this picture (0: none): a cast bar of a boss high on the screen stays below them (overlay).
var messages_end := 0.0

## Without a message there is nothing to draw and nothing a cast bar has to stay below.
func _messages_state() -> Variant:
	if sim.paused() or (toasts.is_empty() and sim.course.hud(sim).is_empty() and not (sim.mev.on and sim.mev.msg_t > 0.0)):
		messages_end = 0.0
		return HudPart.NONE
	return null

func _messages(ci: CanvasItem) -> void:
	var y := 196.0 if not sim.bosses.lead().is_empty() else 78.0     # under the bar of a boss
	var bottom := 0.0
	if _course(ci, y):
		bottom = y + 18.0
		y += 48.0
	for m in toasts:
		var t: float = m["t"]
		var a := clampf(t / 0.18, 0.0, 1.0) * clampf((3.2 - t) / 0.5, 0.0, 1.0)
		var w := maxf(360.0, Ui.text_w(Ui.hud_b(), m["text"], 24) + 180.0)
		Ui.fade_h(ci, Rect2(W * 0.5 - w * 0.5, y - 17, w, 34), Color(0.03, 0.025, 0.04, 0.72 * a))
		Ui.fade_h(ci, Rect2(W * 0.5 - w * 0.5, y - 18, w, 1), Color(Ui.GOLD, 0.7 * a))
		Ui.fade_h(ci, Rect2(W * 0.5 - w * 0.5, y + 17, w, 1), Color(Ui.GOLD, 0.7 * a))
		var col: Color = m["col"]
		Ui.text(ci, Ui.hud_b(), W * 0.5, y, m["text"], 24, Color(col, a), 1, 0.8)
		bottom = y + 17.0
		y += 46.0
	var M := sim.mev                             # the message of an event of the map, below the stack (mev_hud_draw)
	if M.on and M.msg_t > 0.0:
		var a := clampf(M.msg_t / 0.3, 0.0, 1.0)
		var w := maxf(360.0, Ui.text_w(Ui.hud_b(), M.msg, 24) + 180.0)
		Ui.fade_h(ci, Rect2(W * 0.5 - w * 0.5, y - 17, w, 34), Color(0.03, 0.025, 0.04, 0.8 * a))
		Ui.fade_h(ci, Rect2(W * 0.5 - w * 0.5, y - 18, w, 1), Color(MapEvents.MSG_COL, 0.75 * a))
		Ui.fade_h(ci, Rect2(W * 0.5 - w * 0.5, y + 17, w, 1), Color(MapEvents.MSG_COL, 0.75 * a))
		Ui.text(ci, Ui.hud_b(), W * 0.5, y, M.msg, 24, Color(MapEvents.MSG_COL, a), 1, 0.85)
		bottom = y + 17.0
	messages_end = bottom + 38.0 if bottom > 0.0 else 0.0

## The stage of a generated map and its tasks in a line under the minimap (mev_hud_draw): "Etage n", a diamond, the
## tasks done of the stage, or once the way down is open, that it is.
func _stage_state() -> Array:
	var M := sim.mev
	if not M.on or sim.over:
		return HudPart.NONE
	var n := sim.places.goals.size()
	var d := 0
	for g in sim.places.goals:
		if g["done"]:
			d += 1
	return ["Etage %d" % sim.stage, "Der Weg nach unten ist offen" if M.portal_open else "Aufgaben %d/%d" % [d, n], M.portal_open]

func _stage_line(ci: CanvasItem) -> void:
	var st := _stage_state()
	var t1: String = st[0]
	var t2: String = st[1]
	var c1 := Color("e9dcc0")
	var c2 := Color("d2b4ff") if st[2] else c1
	var w1 := Ui.text_w(Ui.serif_b(), t1, 16)
	var w2 := Ui.text_w(Ui.serif_b(), t2, 16)
	var x0 := minf(MAP_FX + 118.0 - (w1 + 36.0 + w2) * 0.5, W - 16.0 - (w1 + 36.0 + w2))
	var y := MAP_FY + 256.0
	Ui.text(ci, Ui.serif_b(), x0, y, t1, 16, c1, 0, 0.8)
	Ui.diamond(ci, x0 + w1 + 18.0, y, 5.0, Color("f6dc9a"), Color("120e12"))
	Ui.text(ci, Ui.serif_b(), x0 + w1 + 36.0, y, t2, 16, c2, 0, 0.8)

var _boss_trail := 1.0
var _boss_ratio := 1.0
var _boss_hid := -1

## Every picture: its life, and the part just lost runs after it.
func _boss_state() -> Array:
	var b := sim.bosses.lead()
	if b.is_empty():
		_boss_hid = -1
		return HudPart.NONE
	if not sim.progress.choice.is_empty():
		return HudPart.NONE               # the title of the window stands there
	var H := sim.horde
	var i := H.index_of(b["hid"])
	if i < 0:
		return HudPart.NONE
	var ratio := clampf(H.hp[i] / maxf(1.0, H.max_hp[i]), 0.0, 1.0)
	if _boss_hid != int(b["hid"]):
		_boss_hid = b["hid"]
		_boss_trail = ratio
	_boss_trail = maxf(ratio, lerpf(_boss_trail, ratio, 0.04)) if _boss_trail > ratio else ratio
	_boss_ratio = ratio
	return [b["name"], ratio, _boss_trail, b["state"] == "transition"]

## The boss under the time (hud_boss_draw): its name in gold, its life between two jewelled ends with a mark at every
## change of phase and the part just lost behind it.
func _boss_bar(ci: CanvasItem) -> void:
	var b := sim.bosses.lead()
	var ratio := _boss_ratio
	var cx := W * 0.5
	var bw := 860.0
	var bx := cx - bw * 0.5
	var by := 107.0
	var bh := 22.0
	if b["name"] == "":
		_nameless(ci, cx, 76.0, 170.0, 17.0, 1.0)
	else:
		Ui.text(ci, Ui.serif_b(), cx, 76, String(b["name"]).to_upper(), 31, Color("FBEAB8"), 1, 0.85)
	ci.draw_rect(Rect2(bx, by + 6, bw, bh), Color(0, 0, 0, 0.45))
	ci.draw_rect(Rect2(bx - 3, by - 3, bw + 6, bh + 6), Ui.VOID)
	ci.draw_rect(Rect2(bx - 2, by - 2, bw + 4, bh + 4), Ui.BRONZE)
	ci.draw_rect(Rect2(bx - 1, by - 1, bw + 2, bh + 2), Ui.VOID)
	Ui.fade_v(ci, Rect2(bx, by, bw, bh), Color("050406"), Color("17121a"))
	var fill := Ui.tex("fill_1")
	if _boss_trail > ratio:
		ci.draw_texture_rect_region(fill, Rect2(bx, by, bw * _boss_trail, bh), Rect2(6, 1, 4, 42))
	if ratio > 0.0:
		ci.draw_texture_rect_region(Ui.tex("fill_0"), Rect2(bx, by, bw * ratio, bh), Rect2(6, 1, 4, 42))
	for m in [0.75, 0.5, 0.25]:                       # its changes of phase (75 / 50 / 25 %)
		var px: float = bx + bw * m
		ci.draw_rect(Rect2(px - 1, by - 4, 2, bh + 8), Ui.VOID)
		Ui.diamond(ci, px, by - 5, 5.5, Color("F0D28C"), Ui.VOID)
	Ui.text(ci, Ui.serif_b(), bx + bw - 10, by + bh * 0.5, "%d %%" % ceili(ratio * 100.0), 15, Color("FFF3D8"), 2, 0.8)
	var cap := Ui.tex("bosscap")
	var cs := Vector2(cap.get_width(), cap.get_height()) * 0.5
	ci.draw_texture_rect(cap, Rect2(Vector2(bx - 54, 99), cs), false)
	ci.draw_set_transform(Vector2(bx + bw + 54, 99), 0.0, Vector2(-1, 1))
	ci.draw_texture_rect(cap, Rect2(Vector2.ZERO, cs), false)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if b["state"] == "transition":
		Ui.text(ci, Ui.hud_b(), cx, 152, "Phasenwechsel", 22, Color("FFB38A"), 1, 0.8)

## Where the name of the boss without one would stand: an empty plate between two diamonds (Story.boss_name).
func _nameless(ci: CanvasItem, cx: float, y: float, half: float, tall: float, a: float) -> void:
	Ui.fade_h(ci, Rect2(cx - half, y - tall, half * 2.0, tall * 2.0), Color(0.02, 0.015, 0.03, 0.7 * a), 0.3)
	for s in [-1.0, 1.0]:
		Ui.fade_h(ci, Rect2(cx - half, y + tall * s, half * 2.0, 1), Color(Ui.GOLD, 0.45 * a), 0.4)
		Ui.diamond(ci, cx + half * s, y, 4.0 + tall * 0.1, Color(Color("F0D28C"), a), Color(Ui.VOID, a))

var _banner_y := 300.0

## Every picture: where they stand, below the stack of the course line and the messages when it reaches down this far.
func _banner_state() -> Variant:
	var stack := (196.0 if not sim.bosses.lead().is_empty() else 78.0) + 48.0 * (toasts.size() + (0 if sim.course.hud(sim).is_empty() else 1))
	_banner_y = lerpf(_banner_y, maxf(300.0, stack + 40.0), 0.15)   # it glides when a message comes or goes
	return HudPart.NONE if sim.bosses.banner.is_empty() else null

## The names of phases and mechanics, big in the middle (dult_banner_draw): a phase title in gold, a mechanic below.
func _banner(ci: CanvasItem) -> void:
	var title := {}
	var mech := {}
	for e in sim.bosses.banner:
		if e["phase"]:
			title = e
		else:
			mech = e
	var y0 := _banner_y
	for e in [title, mech]:
		if e.is_empty():
			continue
		var t: float = e["t"]
		var a := clampf(t / 0.25, 0.0, 1.0) * clampf((3.0 - t) / 0.6, 0.0, 1.0)
		var big: bool = e["phase"]
		var y := y0 if big else y0 + 62.0
		var size := 46 if big else 30
		if e["text"] == "":
			_nameless(ci, W * 0.5, y, 240.0, 34.0, a)
			continue
		var w := Ui.text_w(Ui.serif_b() if big else Ui.hud_b(), e["text"], size) + 220.0
		Ui.fade_h(ci, Rect2(W * 0.5 - w * 0.5, y - size * 0.75, w, size * 1.5), Color(0.03, 0.02, 0.03, 0.6 * a))
		Ui.fade_h(ci, Rect2(W * 0.5 - w * 0.5, y + size * 0.75, w, 1), Color(Ui.GOLD, 0.8 * a))
		Ui.text(ci, Ui.serif_b() if big else Ui.hud_b(), W * 0.5, y, e["text"], size, Color(Color("FBEAB8") if big else Color("FFB38A"), a), 1, 0.9)

## The sentence of the story that stands (Story): small, in the lower part of the picture above the combo, no frame and
## no sound; the last words of a final boss a little larger.
func _story(ci: CanvasItem) -> void:
	var L := sim.story.line
	if L.is_empty() or L["a"] <= 0.0:
		return
	var a: float = L["a"]
	var size := 38 if L["final"] else 32
	var w := Ui.text_w(Ui.book(), L["text"], size) + 260.0
	Ui.fade_h(ci, Rect2(W * 0.5 - w * 0.5, STORY_Y - size * 0.85, w, size * 1.7), Color(0.02, 0.015, 0.02, 0.5 * a), 0.3)
	Ui.text(ci, Ui.book(), W * 0.5, STORY_Y, L["text"], size, Color(Chronicle.INK, a), 1, 0.85)

const POP := 0.35
const PACK_POP := 2.5
const REACT_POP := 0.4

## Package p of her hits: another drawing when its state changes, in every picture only while it swells or glows.
func _pack_state(p: int) -> Variant:
	if sim.paused() or orb_menu:
		return HudPart.NONE
	var S := PackSigns.state(sim, p)
	return null if S[4] or pack_pop[p] > 0.0 or (charge_pop > 0.0 and S[2]) else S

func _pack(ci: CanvasItem, p: int) -> void:
	var pop := maxf(charge_pop / POP if PackSigns.current(sim.packs) == p else 0.0, 0.5 + 0.5 * sin(time * 9.0) if pack_pop[p] > 0.0 else 0.0)
	PackSigns.draw(ci, sim, p, pop, 0.5 + 0.5 * sin(time * 12.0))

func _charges_state() -> Variant:
	if sim.paused() or orb_menu:
		return HudPart.NONE
	if sim.heavy.counter_until > sim.time:
		return null                       # its word blinks
	var A := sim.arcane
	return [A.charge, A.flawless, A.lost_n if A.lost > 0.0 else 0, Arcane.has_flawless(sim)] if A.enabled and Arcane.has_charge(sim) else HudPart.NONE

## Under the packages at the right end: the charges of the Arkanistin's discharges (blue for the Arkane Welle, golden for
## the Sternenstrahl, red for a moment when a hit clears them). The Samurai's counter as a word over the packages.
func _charges(ci: CanvasItem) -> void:
	if sim.heavy.counter_until > sim.time:
		Ui.text(ci, Ui.hud_b(), W * 0.5, PackSigns.Y - 48.0, "KONTER", 18, Color(Ui.GOLD_HI, 0.75 + 0.25 * sin(time * 14.0)), 1, 0.8)
	var A := sim.arcane
	if not A.enabled or not Arcane.has_charge(sim):
		return
	var x := PackSigns.spot(2).x + 146.0
	for row in 2 if Arcane.has_flawless(sim) else 1:
		var y := PackSigns.Y - 13.0 + row * 26.0
		var lost: int = A.lost_n if row == 1 and A.lost > 0.0 else 0
		var lit: int = A.charge if row == 0 else A.flawless
		Ui.fade_h(ci, Rect2(x - 14.0, y - 12.0, 150.0, 24.0), Color(0.02, 0.015, 0.025, 0.76), 0.15)
		var bright := PackSigns.RED if lost > 0 else (Arcane.CHARGE_COL if row == 0 else Arcane.FLAWLESS_COL)
		for j in 3:
			PackSigns.point(ci, Vector2(x + j * 19.0, y), 7.5, bright if j < lit else PackSigns.EMPTY, Color("8A6C40"), j >= lit and j < lost)
		Ui.text(ci, Ui.cond_b(), x + 54.0, y, "WELLE" if row == 0 else "MAKELLOS", 16, Color(bright, 0.95), 0, 0.9)

func _plate(ci: CanvasItem) -> void:
	_stone(ci, PLATE)
	if sim.runes.on:
		return
	# the golden seam between the abilities and her hits
	var seam := PLATE.end.x - 106.0
	ci.draw_line(Vector2(seam, PLATE.position.y + 24), Vector2(seam, PLATE.end.y - 24), Color(Ui.GOLD, 0.55), 1.0)
	Ui.diamond(ci, seam, PLATE.get_center().y, 4.0, Ui.GOLD)

## Experience: a golden line on the upper edge of the plate, the level in the medallion on it.
func _level(ci: CanvasItem) -> void:
	var P := sim.progress
	var x0 := PLATE_X + 18.0
	var x1 := PLATE_X + PLATE_W - 18.0
	var y := PLATE_Y - 3.0
	ci.draw_rect(Rect2(x0, y - 3, x1 - x0, 7), Color(0.03, 0.02, 0.03, 0.9))
	var part := clampf(P.xp / maxf(1.0, P.xp_needed), 0.0, 1.0)
	if part > 0.0:
		Ui.fade_v(ci, Rect2(x0, y - 3, (x1 - x0) * part, 7), Ui.GOLD_HI, Color("D6A955"))
		ci.draw_rect(Rect2(x0 + (x1 - x0) * part - 2, y - 4, 3, 9), Color(1, 0.97, 0.85, 0.9))
	ci.draw_rect(Rect2(x0, y - 3, x1 - x0, 7), Color(Ui.GOLD_LO, 0.8), false, 1.0)
	var pop := 1.0 + 0.35 * level_pop / 0.6
	var mt := Ui.tex("medal")
	var ms := Vector2(70, 70) * pop
	ci.draw_texture_rect(mt, Rect2(Vector2(W * 0.5, y) - ms * 0.5, ms), false)
	Ui.text(ci, Ui.serif_b(), W * 0.5, y - 1, str(P.level), int(22 * pop), Ui.GOLD_HI.lerp(Color.WHITE, level_pop / 0.6), 1, 0.8)

## Place i of the bar: g 0 the active ones, 1 the passive ones.
static func place(g: int, i: int) -> Rect2:
	return Rect2(ACTIVE_X + i * PITCH, SLOT_Y, SIZE, SIZE) if g == 0 else Rect2(PASSIVE_X + i * PASSIVE_PITCH, PASSIVE_Y, SMALL, SMALL)

## The dark stone plate with its golden corners in any size: the drawn piece (600 x 104), its corners kept.
func _stone(ci: CanvasItem, r: Rect2) -> void:
	if _plate_box == null:
		_plate_box = StyleBoxTexture.new()
		_plate_box.texture = Ui.tex("plate")
		_plate_box.texture_margin_left = 2.0 * (44.0 + 24.0)
		_plate_box.texture_margin_right = 2.0 * (44.0 + 24.0)
		_plate_box.texture_margin_top = 2.0 * (30.0 + 24.0)
		_plate_box.texture_margin_bottom = 2.0 * (56.0 + 24.0)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2(0.5, 0.5))         # the pieces are drawn at twice their size
	ci.draw_style_box(_plate_box, Rect2((r.position - Vector2(44.0, 30.0)) * 2.0, (r.size + Vector2(88.0, 86.0)) * 2.0))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## Her weapon and the orb in its socket (K85).
func _hits(ci: CanvasItem) -> void:
	var r := Rect2(HITS - Vector2(SIZE, SIZE) * 0.5, Vector2(SIZE, SIZE))
	ci.draw_texture_rect(Ui.tex("slot"), r.grow(4.0), false)
	ci.draw_texture_rect(Ui.tex("eqi_weapon_%s_0" % sim.hero.klass), r.grow(-6.0), false)
	Ui.gem(ci, r.position + Vector2(12.0, 3.0), sim.elements.weapon_el, 6.0)

## The ability in place k of the bar (0..2 active, 3..5 passive), in the order they were learned; null for none.
func _placed(k: int) -> Form:
	var list: Array = sim.abilities.active if k < 3 else sim.abilities.passive
	return list[k % 3] if k % 3 < list.size() else null

## A place of the plate with the symbol of its ability.
func _slot(ci: CanvasItem, r: Rect2, k: int) -> void:
	ci.draw_texture_rect(Ui.tex("slot"), r.grow(4.0 * r.size.x / SIZE), false)
	var f := _placed(k)
	if f == null:
		return
	var at := _inner(r)
	ci.draw_rect(at, Color("07060a"))
	ci.draw_texture_rect(Ui.ability_icon(f.id), at, false)

## The symbol in a place of the bar.
static func _inner(r: Rect2) -> Rect2:
	var q := r.size.x - (SIZE - ICON)
	return Rect2(r.position + Vector2(4, 4), Vector2(q, q))

func _slot_state(k: int) -> Array:
	var f := _placed(k)
	return [-1] if f == null else [f.id]

## What runs on it. An active one shows the wind-up of the hit that throws it: what is still to come is dark, heavy
## abilities open slowly; the next one to be thrown has a bright frame. A shield shows how much it still takes (the part
## it lost is dark, it lights up when it closes again).
func _clock(ci: CanvasItem, r: Rect2, k: int) -> void:
	var f := _placed(k)
	var x := r.position.x
	var y := r.position.y
	var s := r.size.x                                     # its place, and the symbol in it
	var q0 := s - (SIZE - ICON)
	if f.active:
		var q := _wind(f)
		if q < 1.0:
			var h := q * (r.size.y - 8.0)
			ci.draw_rect(Rect2(x + 4, y + 4, q0, r.size.y - 8.0 - h), Color(0.02, 0.015, 0.03, 0.66))
			ci.draw_rect(Rect2(x + 4, y + s - 5.0 - h, q0, 2.0), Ui.GOLD_HI)
		if sim.packs.shows(sim, f):
			ci.draw_rect(Rect2(x + 3, y + 3, q0 + 2, q0 + 2), Color(Ui.GOLD_HI, 0.9), false, 2.0)
			ci.draw_rect(Rect2(x + 1, y + 1, q0 + 6, q0 + 6), Color(Ui.GOLD_HI, 0.25), false, 2.0)
	else:
		var part := clampf(f.cur / maxf(1.0, f.cap), 0.0, 1.0)
		if part < 1.0:
			ci.draw_rect(Rect2(x + 4, y + 4, q0, q0 * (1.0 - part)), Color(0.02, 0.015, 0.03, 0.74))
			ci.draw_rect(Rect2(x + 4, y + 4 + q0 * (1.0 - part) - 1.0, q0, 2.0), Color(Ui.element_col(f.el), 0.9))
		if f.flash > 0.0:
			ci.draw_rect(Rect2(x + 3, y + 3, q0 + 2, q0 + 2), Color(Ui.element_col(f.el), clampf(f.flash / 0.3, 0.0, 1.0)), false, 2.0)

## How far the hit that throws f is wound up, in steps of a picture row: 1 when none runs or it is out.
func _wind(f: Form) -> float:
	var now := sim.packs.now
	if now.is_empty() or not (now["forms"] as Array).has(f):
		return 1.0
	return floorf(float(now.get("q", 0.0)) * 32.0) / 32.0

func _clock_state(k: int) -> Array:
	var f := _placed(k)
	if f == null or not (f.active or f.key == "schild"):
		return HudPart.NONE
	if f.active:
		return [_wind(f), sim.packs.shows(sim, f)]
	return [f.cur, f.cap, f.flash, f.el]

## Its rank in a diamond at the corner and its sockets on the upper edge, the orbs
## as stones (K85: two for an active ability, one for a passive one).
func _badge(ci: CanvasItem, r: Rect2, k: int) -> void:
	var f := _placed(k)
	var x := r.position.x
	var y := r.position.y
	var s := r.size.x
	Ui.piece(ci, "rank", x + s - 4.0, y + s - 4.0)
	Ui.text(ci, Ui.serif_b(), x + s - 4.0, y + s - 5.0, str(f.rank), 15, Ui.GOLD_HI, 1, 0.8)
	for j in Abilities.sockets(f):
		Ui.gem(ci, Vector2(x + 12.0 + j * 16.0, y + 3.0), f.el if j == 0 else f.el2, 6.0)

## An ability with orbs of two elements: the name of its reaction on a band over its symbol; it lights up when it goes off.
func _reaction_state(k: int) -> Variant:
	var f := _placed(k)
	if not Reactions.reacts(f):
		return HudPart.NONE
	return null if react_pop.has(Reactions.key(f.el, f.el2)) else [f.el, f.el2]

func _reaction(ci: CanvasItem, r: Rect2, k: int) -> void:
	var f := _placed(k)
	var hot: float = float(react_pop.get(Reactions.key(f.el, f.el2), 0.0)) / REACT_POP
	var band := Rect2(r.position + Vector2(4.0, 12.0), Vector2(ICON, 17.0))
	ci.draw_rect(band, Color(0.03, 0.02, 0.04, 0.82).lerp(Color(Ui.gem_col(f.el2), 0.95), hot))
	ci.draw_rect(Rect2(band.position + Vector2(0, 16.0), Vector2(ICON * 0.5, 1.5)), Ui.gem_col(f.el))
	ci.draw_rect(Rect2(band.position + Vector2(ICON * 0.5, 16.0), Vector2(ICON * 0.5, 1.5)), Ui.gem_col(f.el2))
	var t := String(Reactions.pair(f.el, f.el2)["name"])
	Ui.text(ci, Ui.cond_b(), band.get_center().x, band.position.y + 8.0, t, Ui.fit_size(Ui.cond_b(), t, 16, ICON - 4.0, 11), Color.WHITE, 1, 0.9)

func _badge_state(k: int) -> Array:
	var f := _placed(k)
	return HudPart.NONE if f == null else [f.rank, Abilities.sockets(f), f.el, f.el2]

## How strongly the red ring round the life globe glows: a hit, or a life below 30 % (it pulses).
func _globe_red() -> float:
	var hero := sim.hero
	var low := clampf(hero.hp / maxf(1.0, hero.max_hp), 0.0, 1.0) <= 0.3
	return maxf(clampf(hero.hurt_flash / 0.2, 0.0, 1.0) * 0.6, (0.5 + 0.5 * sin(time * 9.0)) * 0.45 if low else 0.0)

func _globe_back(ci: CanvasItem) -> void:
	var red := _globe_red()
	if red > 0.0:
		for i in 5:
			ci.draw_arc(Vector2(GLOBE_X, GLOBE_Y), RING_R + 3.0 + i * 3.0, 0.0, TAU, 48, Color(1.0, 0.23, 0.19, red * (0.5 - i * 0.09)), 3.0, true)
	Ui.piece(ci, "globe_0", GLOBE_X - 130.0, GLOBE_Y - 130.0, true)

func _globe_life(ci: CanvasItem) -> void:
	var hero := sim.hero
	var part := clampf(hero.hp / maxf(1.0, hero.max_hp), 0.0, 1.0)
	var trail := clampf(hero.hp_trail / maxf(1.0, hero.max_hp), 0.0, 1.0)
	if trail > part:
		Ui.liquid(ci, GLOBE_X, GLOBE_Y, GLOBE_R, trail, Ui.GOLD_HI, Ui.GOLD_LO, time * 2.0, 3.0)
	if part > 0.0:
		Ui.liquid(ci, GLOBE_X, GLOBE_Y, GLOBE_R, part, Color("FF5A48"), Color("4A050A"), time * 2.6, 4.0)

func _globe_front(ci: CanvasItem) -> void:
	var hero := sim.hero
	var flash := clampf(hero.hurt_flash / 0.2, 0.0, 1.0)
	if flash > 0.0:
		ci.draw_circle(Vector2(GLOBE_X, GLOBE_Y), GLOBE_R, Color(1, 1, 1, 0.3 * flash))
	Ui.piece(ci, "globe_1", GLOBE_X - 130.0, GLOBE_Y - 130.0, true)
	if hero.guard_time > 0.0:
		ci.draw_arc(Vector2(GLOBE_X, GLOBE_Y), RING_R + 7.0, -PI * 0.5, -PI * 0.5 + TAU * hero.guard_time / Sim.REVIVE_GUARD, 48, Color(0.7, 0.85, 1.0, 0.9), 4.0, true)
	Ui.text(ci, Ui.serif_b(), GLOBE_X, GLOBE_Y - 10, str(int(ceilf(hero.hp))), 40, Color("FFF6E2").lerp(Color.WHITE, flash), 1, 0.9)
	Ui.text(ci, Ui.serif_b(), GLOBE_X, GLOBE_Y + 21, "VON %d" % int(ceilf(hero.max_hp)), 13, Color("F1C9B8"), 1, 0.8)
	# the lives of the run as hearts above the globe
	for i in Sim.LIVES:
		Ui.piece(ci, "heart_0" if i < sim.lives else "heart_1", GLOBE_X + (i - (Sim.LIVES - 1) * 0.5) * 32.0, GLOBE_Y - RING_R - 24.0)

# ---------------------------------------------------------------- the element containers

## Middle of the container of element el: one in the middle, six around it.
static func orb_pos(el: int) -> Vector2:
	if el == ROSE_MID:
		return Vector2(EX, EY)
	return Vector2(EX, EY) + Vector2(0.0, -ROSE_R).rotated((el if el < ROSE_MID else el - 1) * TAU / 6.0)

## The container under a point of the 1920 x 1080 surface, -1 for none.
static func orb_at(p: Vector2) -> int:
	for el in Elements.COUNT:
		if p.distance_to(orb_pos(el)) <= ORB_R + 5.0:
			return el
	return -1

## The seven containers (hud_orbs_draw). held: the element out in the drag menu (an empty socket). The element account
## stands in the talent window only, where it is spent (user 25.12.2026).
static func draw_orbs(ci: CanvasItem, s: Sim, held: int, t: float) -> void:
	_orb_frame(ci)
	var E: Elements = s.elements
	for el in Elements.COUNT:
		if E.count(el) > 0 and el != held:
			_orb_glow(ci, el, orb_pos(el), _orb_breath(t, E.pulse[el]))
		_orb_body(ci, el, orb_pos(el), E.count(el) > 0, E.fill(el), el == held)
	for el in Elements.COUNT:
		if el != held:
			_orb_count(ci, orb_pos(el), E.count(el))

static func _orb_frame(ci: CanvasItem) -> void:
	Ui.piece(ci, "globe_0", EX - 130.0, EY - 130.0, true)

## One container (hud_orb_draw), full it glows (below it). The strength of the glow:
static func _orb_breath(t: float, pulse: float) -> float:
	return 0.3 + 0.12 * sin(t * 3.85) + 0.3 * pulse

static func _orb_glow(ci: CanvasItem, el: int, c: Vector2, a: float) -> void:
	for k in 4:
		ci.draw_circle(c, 25.0 - k * 3.0, Color(AbilityData.ramp(el)[2] as Color, a * 0.22))

## Glass, the liquid of its element, its sign (muted while it is empty); held: the element is out in the drag menu, an empty socket.
static func _orb_body(ci: CanvasItem, el: int, c: Vector2, full: bool, f: float, held: bool) -> void:
	var R: Array = AbilityData.ramp(el)
	var col: Color = R[2]
	var deep: Color = (R[3] as Color).lerp(Color.BLACK, 0.45)
	Ui.piece(ci, "phial_0", c.x, c.y)
	if held:
		for k in 8:
			var a0 := -TAU * k / 8.0
			ci.draw_arc(c, ORB_R - 3.0, a0 - TAU / 16.0, a0, 6, col, 1.6, true)
		return
	if full or f > 0.0:
		Ui.liquid(ci, c.x, c.y, ORB_R, 1.0 if full else f, deep.lerp(col, 0.35), deep, 0.0, 0.0)
	if full:
		ci.draw_arc(c, ORB_R, 0.0, TAU, 40, col, 2.0, true)
	var lit := full or f > 0.0
	var sign := Ui.tex("elem_%d" % el)
	if lit:
		ci.draw_texture_rect(sign, Rect2(c.x - 10.5, c.y - 9.5, 21, 21), false, Color(0, 0, 0, 0.7))
	ci.draw_texture_rect(sign, Rect2(c.x - 10, c.y - 10, 20, 20), false, ((R[1] as Color) if full else col) if lit else Color(col.lerp(Color("8F8778"), 0.45), 0.6))
	Ui.piece(ci, "phial_1", c.x, c.y)

## How many charges it holds, from two on.
static func _orb_count(ci: CanvasItem, c: Vector2, n: int) -> void:
	if n > 1:
		var p := c + Vector2(14.0, 13.0)
		ci.draw_circle(p, 9.0, Color(0.05, 0.04, 0.06, 0.9))
		Ui.text(ci, Ui.serif_b(), p.x, p.y - 1.0, str(n), 14, Ui.GOLD_HI, 1, 0.9)

## The pointer over a container: its name and what a click does (hud_orb_tip).
func _orb_tip(ci: CanvasItem) -> void:
	var el := orb_at(Ui.mouse(self))
	var n: int = sim.elements.count(el)
	var txt: String = AbilityData.element_name(el) + (": %d %s - Klick oder E zum Einsetzen" % [n, "Aufladung" if n == 1 else "Aufladungen"] if n > 0 else ": leer")
	var w := Ui.text_w(Ui.hud(), txt, 18) + 28.0
	var x1 := minf(W - 12.0, EX + w * 0.5)
	var y1 := EY - RING_R - 12.0
	var r := Rect2(x1 - w, y1 - 34.0, w, 34.0)
	ci.draw_rect(Rect2(r.position + Vector2(0, 4), r.size), Color(0, 0, 0, 0.5))
	ci.draw_rect(r, Color(Color("0F0C11"), 0.94))
	ci.draw_rect(r, Color(AbilityData.ramp(el)[2], 0.9), false, 1.0)
	Ui.text(ci, Ui.hud(), r.get_center().x, r.get_center().y, txt, 18, Color("F3EAD8"), 1, 0.5)

