class_name Hud
extends Control
## The HUD of a run (user 26.12.2026, replaces concept B of K75): a slim bar of dark stone in a metal frame with the three
## active abilities and their runes as set stones below each, the experience in a line under it and the level on its upper
## edge, over it the row of her hits; left of it the life in its ring with the lives, right the ability that protects her
## (RuneHud draws the abilities); the time, the boss, the messages. Reads the game logic, never changes it.

const W := 1920.0
const H := 1080.0
const SIZE := 88.0
const PITCH := 172.0
const ACTIVE_X := W * 0.5 - PITCH - SIZE * 0.5   # three places in the middle of the bar
const SLOT_Y := 924.0
const BAR := Rect2(W * 0.5 - 322.0, 912.0, 644.0, 142.0)
const LINE_Y := 1066.0             # the experience
const HINT_W := 410.0              # widest line of the key hint, short of the ring of the life
const HITS_Y := 852.0              # the three points of her row of hits, over the level
const SIGNS := Rect2(W * 0.5 - 60.0, 806.0, 330.0, 62.0)     # they and the charges: the plates of the map keep off (Overlay)
const RED := Color("E64646")
const HOLLOW := Color(0.17, 0.145, 0.15, 0.95)
const STORY_Y := 756.0             # the sentences of the story, above the row of her hits
const GLOBE_X := 582.0
const GLOBE_Y := 956.0
const GLOBE_R := 82.0
const RING_R := 98.0               # the middle of the metal ring
const EX := W - GLOBE_X            # the ability that protects her, in the same ring
const EY := GLOBE_Y
const GUARD_R := 82.0
## The minimap top right in its stone frame, 236 wide: the outline of the land round her (MapLand), mist over the rest.
const MAP_FX := W - 28.0 - 236.0
const MAP_FY := 28.0
const MAP_SIZE := 220.0
const MAP_LAND := Rect2(MAP_FX + 8.0, MAP_FY + 8.0, MAP_SIZE, MAP_SIZE)
const MAP_K := 0.074               # picture points a unit: her square and the openings to the next ones
const MAP_SIGN := 25.0
## No mark of the run and no arrow lies in the corner of the minimap (map_marker_screen hole).
const MAP_HOLE := Rect2(MAP_FX - 44.0, 0.0, W - MAP_FX + 44.0, MAP_FY + 236.0 + 30.0)

var sim: Sim
var toasts: Array = []            # {text, t, col}
var time := 0.0
var level_pop := 0.0
var charge_pop := 0.0             # a third hit went off: the points of her row swell
var hint := ""
var _hint_src := ""
var _hint_lines: Array[String] = []
var test_line := ""                # the boss test: what it tests (top left, above its keys)
var test_keys: Array = []          # the boss test: its keys, a line each
var land: MapLand                  # the picture of the land, shared with the world map
var map_back := MapLand.ground(1.0)
var map_on := false                # the map lies over the game (MapOverlay): its column stands where the minimap is
var map_hole := MAP_HOLE           # the corner of the minimap, or the column: no mark and no arrow lies there (Overlay)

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
	_part(_time, func(): return [int(sim.clock()) if sim.room == null else sim.room.minute * 60])
	_part(_boss_bar, _boss_state)
	_part(func(ci): Ui.piece(ci, "mapframe_0", MAP_FX - 44.0, MAP_FY - 30.0, true), func(): return [1] if _map_shown() else HudPart.NONE)
	map_back.position = MAP_LAND.position
	map_back.size = MAP_LAND.size
	add_child(map_back)
	_part(_minimap, _live.bind(_map_shown))
	_part(func(ci): Buffs.hud_draw(ci, sim, MAP_FX - 18.0), _live.bind(func(): return not Buffs.cached(sim).is_empty()))   # what works on her, from the minimap to the left (buff_hud_draw, K78)
	_part(_stage_line, _stage_state)
	_part(_banner, _banner_state)
	# a window is open: its lines stand where messages and combo are
	_part(_messages, _messages_state)
	_part(_row, _row_state)
	_part(_charges, _charges_state)
	_part(_story, func(): return HudPart.NONE if sim.paused() or sim.story.line.is_empty() else [sim.story.line["text"], sim.story.line["a"], sim.story.line["final"]])
	_part(_plate)
	RuneHud.build(self)
	_part(_level, func(): return [sim.progress.xp, sim.progress.xp_needed, sim.progress.level, level_pop])
	_part(_globe_back, func(): return [_globe_red()])
	_part(_globe_life, _live.bind(func(): return true))      # its surface always moves
	_part(_globe_front, func(): return [ceilf(sim.hero.hp), ceilf(sim.hero.max_hp), sim.hero.hurt_flash, sim.hero.guard_time, sim.lives])
	RuneHud.build_guard(self)
	_part(_hint, func(): return HudPart.NONE if hint == "" or _hint_alpha() <= 0.0 else [hint, _hint_alpha()])
	_part(_points, _live.bind(func(): return sim.talents.points_free(sim) > 0 and not sim.over))
	_part(_lines, func(): return _line_list())

var parts: Array[HudPart] = []

func _part(paint: Callable, state: Callable = Callable()) -> HudPart:
	var p := HudPart.make(paint, state)
	parts.append(p)
	add_child(p)
	return p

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
		"third_hit":
			charge_pop = POP
		"blows_open":
			toast("Auto-Hits %d bis %d sind da" % [int(e["row"]) * 3 + 1, int(e["row"]) * 3 + 3], Ui.GOLD_HI)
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
		"mev_found", "portal_open", "stage_next", "run_resumed", "test_start":   # an event of the map, the portal, the next stage, a resumed run, a test
			toast(e["text"], e["col"])
		"revive":
			toast("Weiter! Noch %d Leben" % int(e["lives"]), Ui.UP)
		"ab_learn":
			toast(("Neu: %s" % e["title"]) if e["new"] else ("%s Rang %d" % [e["title"], int(e["rank"])]), Ui.element_col(e["el"]))
		"rune_set":
			toast("%s: %s eingesetzt" % [e["title"], Runes.stone(e["rune"])], RuneSigns.col(e["rune"]))
		"gear_get":
			toast(e["text"], Gear.RARITY_COL[int(e["rarity"])])
		"gear_full":
			toast(e["text"], Gear.NOTE_BAD)
		"discharge":
			toast(e["name"], Arcane.FLAWLESS_COL if e["flawless"] else Arcane.CHARGE_COL)
		"talent_stage":
			toast("Klassenbaum: %s" % e["name"], TalentWindow.POINT_COL)
		"account_level":
			var np := int(e["points"])
			toast("Kontostufe %d: +%d Talentpunkt%s" % [int(e["level"]), np, "e" if np > 1 else ""], Account.TOAST_COL)
		"pickup":
			match e["kind"]:
				"heal":
					if float(e["amount"]) >= 0.5:             # at full life there is nothing to tell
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
	if sim == null:
		return
	map_back.visible = _map_shown()
	if map_back.visible:
		land.lay(map_back, map_look(), time)
	for p in parts:
		p.look()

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
	var h := _hint_lines.size() * 22.0 + 18.0
	Ui.fade_x(ci, Rect2(0, H - 15 - h, HINT_W + 60.0, h), Color(0, 0, 0, 0.6 * _hint_alpha()), Color(0, 0, 0, 0.0))
	for i in _hint_lines.size():
		Ui.text(ci, Ui.hud(), 28, H - 26 - (_hint_lines.size() - 1 - i) * 22, _hint_lines[i], 17, Color(Ui.TEXT, _hint_alpha()), 0, 0.9)

## Gone after the first minute: then she knows them, and the pause has them.
func _hint_alpha() -> float:
	return 0.9 * (1.0 - clampf((sim.time - 60.0) / 10.0, 0.0, 1.0))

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

## Where the damage meter of the map begins (MeterPanel): below those lines while they stand.
func meter_y() -> float:
	var n := _line_list().size()
	return 28.0 if n == 0 else 12.0 + 24.0 * n + 28.0

func _map_shown() -> bool:
	return land != null and land.seen_tex != null and not map_on

## How the minimap looks at the land: she in its middle.
func map_look() -> MapLand.Look:
	return MapLand.Look.new(MAP_LAND.get_center(), Vector2(sim.hero.x, sim.hero.y), MAP_K)

## The point of the land under a point of the minimap, or Vector2.INF beside it.
func minimap_at(p: Vector2) -> Vector2:
	return map_look().land(p) if MAP_LAND.has_point(p) and not map_on else Vector2.INF

## The signs of the minimap over its ground: what matters most (the way on, a boss, her marks) stays at its rim.
func _minimap(ci: CanvasItem) -> void:
	land.draw_signs(ci, map_look(), MAP_SIGN, MAP_LAND, MAP_LAND, time)
	Ui.piece(ci, "mapframe_1", MAP_FX - 44.0, MAP_FY - 30.0, true)   # the shade over the edge and the corners of the frame

func _time(ci: CanvasItem) -> void:
	var t := int(sim.clock() + 0.001) if sim.room == null else sim.room.minute * 60   # the test room: the minute of its strength
	@warning_ignore("integer_division")
	var stands := sim.course.holding() or sim.course.passing()     # it stands in the boss place: paler, in the violet of the portal
	Ui.text(ci, Ui.serif_b(), W * 0.5, 25, "%02d:%02d" % [t / 60, t % 60], 21, Color("B9A6DC") if stands else Color("F3E8CE"), 1, 0.95)

## The course of the level: a band under the top block counts the last seconds before the jump into the boss place, or
## says what holds it up; the messages stand below it.
func _course(ci: CanvasItem, y: float) -> bool:
	var line := sim.course.hud(sim)
	if line.is_empty():
		return false
	var w := maxf(420.0, Ui.text_w(Ui.hud_b(), line["text"], 24) + 200.0)
	var col: Color = line["col"]
	Ui.fade_h(ci, Rect2(W * 0.5 - w * 0.5, y - 18, w, 36), Color(0.03, 0.025, 0.04, 0.8))
	Ui.fade_h(ci, Rect2(W * 0.5 - w * 0.5, y - 19, w, 1), Color(col, 0.75))
	Ui.fade_h(ci, Rect2(W * 0.5 - w * 0.5, y + 18, w, 1), Color(col, 0.75))
	Ui.text(ci, Ui.hud_b(), W * 0.5, y, line["text"], 24, col, 1, 0.85)
	return true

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

## Under the minimap (user 26.12.2026, readable): the floor, below it each of its tasks with how far it is; once the
## portal is open, only that.
func _stage_state() -> Array:
	var M := sim.mev
	if not M.on or sim.over or map_on:
		return HudPart.NONE
	var open: bool = sim.course.goal() != Vector2.INF
	var out: Array = ["Etage %d" % sim.stage, open]
	if not open:
		for g in sim.places.goals:
			out.append([g["text"], mini(int(g["progress"]), int(g["target"])), int(g["target"]), g["done"]])
	return out

func _stage_line(ci: CanvasItem) -> void:
	var st := _stage_state()
	var x1 := W - 26.0
	var y := MAP_FY + 262.0
	Ui.fade_x(ci, Rect2(W - 400.0, y - 18.0, 400.0, 36.0 + 27.0 * maxi(1, st.size() - 2)), Color(0.01, 0.01, 0.016, 0.0), Color(0.01, 0.01, 0.016, 0.62))
	Ui.text(ci, Ui.serif_b(), x1, y, st[0], 19, Ui.GOLD, 2, 0.9)
	y += 29.0
	if st[1]:
		Ui.text(ci, Ui.sans_b(), x1, y, "Das Portal ist offen", 19, Color("d9bfff"), 2, 0.9)
		return
	for g in st.slice(2):
		var done: bool = g[3]
		var note := "geschafft" if done else "%d / %d" % [g[1], g[2]]
		var w := Ui.text(ci, Ui.sans_b(), x1, y, note, 18, Ui.UP if done else Ui.GOLD_HI, 2, 0.9)
		Ui.text(ci, Ui.sans_b(), x1 - w - 14.0, y, g[0], 18, Color(Ui.TEXT, 0.6 if done else 0.95), 2, 0.9)
		y += 27.0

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
	_boss_trail = U.trail(_boss_trail, ratio, 1.0, get_process_delta_time())
	_boss_ratio = ratio
	return [b["name"], ratio, _boss_trail, b["state"] == "transition"]

## The boss under the time: its name, below it its life in a slim bar with a mark at every change of phase and the part
## just lost behind it.
func _boss_bar(ci: CanvasItem) -> void:
	var b := sim.bosses.lead()
	var ratio := _boss_ratio
	var cx := W * 0.5
	var bw := 804.0
	var bx := cx - bw * 0.5
	var by := 94.0
	var bh := 18.0
	if b["name"] == "":
		_nameless(ci, cx, 66.0, 170.0, 17.0, 1.0)
	else:
		Ui.fade_h(ci, Rect2(cx - 330, 44, 660, 44), Color(0.02, 0.015, 0.03, 0.5), 0.35)
		Ui.text(ci, Ui.serif_b(), cx, 67, String(b["name"]), 34, Color("FBEAB8"), 1, 0.95)
	ci.draw_rect(Rect2(bx - 5, by - 5, bw + 10, bh + 10), Color(0, 0, 0, 0.55))
	ci.draw_rect(Rect2(bx - 2, by - 2, bw + 4, bh + 4), Color("7D6E52"))
	ci.draw_rect(Rect2(bx - 1, by - 1, bw + 2, bh + 2), Color("0A080C"))
	if _boss_trail > ratio:
		Ui.fade_v(ci, Rect2(bx, by, bw * _boss_trail, bh), Color("F6D98F"), Color("A97B38"))
	if ratio > 0.0:
		Ui.fade_v(ci, Rect2(bx, by, bw * ratio, bh), Color("E0383C"), Color("7C1218"))
		ci.draw_rect(Rect2(bx, by + 2, bw * ratio, 2), Color(1, 0.75, 0.7, 0.35))
	for m in [0.75, 0.5, 0.25]:                       # its changes of phase (75 / 50 / 25 %)
		var px: float = bx + bw * m
		ci.draw_rect(Rect2(px - 2, by - 3, 4, bh + 6), Color(0, 0, 0, 0.8))
		ci.draw_rect(Rect2(px - 1, by - 3, 2, bh + 6), Color("F0D28C"))
	Ui.text(ci, Ui.sans_b(), bx + bw + 16, by + bh * 0.5, "%d %%" % ceili(ratio * 100.0), 18, Color("FFF3D8"), 0, 0.9)
	if b["state"] == "transition":
		Ui.text(ci, Ui.hud_b(), cx, 136, "Phasenwechsel", 22, Color("FFB38A"), 1, 0.8)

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

## Where she is in the row of three hits: a point for each, golden up to the next one, the third larger, since every third
## hit is the strong one (talents, equipment, the charges of the Arkanistin).
func _row_state() -> Variant:
	if sim.paused() or sim.abilities.active.is_empty():
		return HudPart.NONE
	return null if charge_pop > 0.0 else [_hit()]

## The hit that runs, else the next one: 0-2.
func _hit() -> int:
	var B := sim.blows
	return B.step if B.now.is_empty() else int(B.now["hit"])

func _row(ci: CanvasItem) -> void:
	var at := _hit()
	Ui.fade_h(ci, Rect2(W * 0.5 - 58.0, HITS_Y - 13.0, 116.0, 26.0), Color(0.02, 0.015, 0.025, 0.7), 0.25)
	for j in 3:
		var strong := j == 2
		var r := (9.5 if strong else 6.5) + (4.0 * charge_pop / POP if strong else 0.0)
		point(ci, Vector2(W * 0.5 + (j - 1) * 25.0, HITS_Y), r, (Color.WHITE if strong else Ui.GOLD_HI) if j <= at else HOLLOW, Ui.GOLD if strong else Ui.GOLD_LO.lightened(0.15), false)

## A point of a row; `broken`: a hit on her just took it, its two halves lie apart, red and hollow.
static func point(ci: CanvasItem, c: Vector2, r: float, col: Color, rim: Color, broken: bool) -> void:
	if not broken:
		Ui.diamond(ci, c.x, c.y, r, col, rim)
		return
	for side in [-1.0, 1.0]:
		var o := c + Vector2(side * 2.5, -side * 1.5)
		ci.draw_polyline(PackedVector2Array([o + Vector2(0, -r), o + Vector2(side * r, 0), o + Vector2(0, r)]), RED, 2.0, true)

func _charges_state() -> Variant:
	if sim.paused():
		return HudPart.NONE
	var A := sim.arcane
	return [A.charge, A.flawless, A.lost_n if A.lost > 0.0 else 0, Arcane.has_flawless(sim)] if A.enabled and Arcane.has_charge(sim) else HudPart.NONE

## Right of the row: the charges of the Arkanistin's discharges (blue for the Arkane Welle, golden for the Sternenstrahl,
## red for a moment when a hit clears them).
func _charges(ci: CanvasItem) -> void:
	var A := sim.arcane
	if not A.enabled or not Arcane.has_charge(sim):
		return
	var x := W * 0.5 + 92.0
	for row in 2 if Arcane.has_flawless(sim) else 1:
		var y := HITS_Y - row * 26.0
		var lost: int = A.lost_n if row == 1 and A.lost > 0.0 else 0
		var lit: int = A.charge if row == 0 else A.flawless
		Ui.fade_h(ci, Rect2(x - 14.0, y - 12.0, 150.0, 24.0), Color(0.02, 0.015, 0.025, 0.76), 0.15)
		var bright := RED if lost > 0 else (Arcane.CHARGE_COL if row == 0 else Arcane.FLAWLESS_COL)
		for j in 3:
			point(ci, Vector2(x + j * 19.0, y), 7.5, bright if j < lit else HOLLOW, Color("8A6C40"), j >= lit and j < lost)
		Ui.text(ci, Ui.cond_b(), x + 54.0, y, "WELLE" if row == 0 else "MAKELLOS", 16, Color(bright, 0.95), 0, 0.9)

func _plate(ci: CanvasItem) -> void:
	ci.draw_rect(BAR.grow(10.0), Color(0, 0, 0, 0.4))
	Ui.slate(ci, BAR, 0.35)
	Ui.metal(ci, BAR, "s")

## Experience: a golden line under the bar; the level in a small ring on its upper edge.
func _level(ci: CanvasItem) -> void:
	var P := sim.progress
	var x0 := GLOBE_X + 58.0         # its ends lie under the two rings
	var x1 := EX - 58.0
	ci.draw_rect(Rect2(x0, LINE_Y - 4, x1 - x0, 8), Color(0.02, 0.018, 0.03, 0.92))
	ci.draw_rect(Rect2(x0, LINE_Y + 3, x1 - x0, 1), Color(Ui.GOLD_LO, 0.7))
	var part := clampf(P.xp / maxf(1.0, P.xp_needed), 0.0, 1.0)
	if part > 0.0:
		Ui.fade_v(ci, Rect2(x0, LINE_Y - 2.5, (x1 - x0) * part, 5), Ui.GOLD_HI, Color("C08F3E"))
		ci.draw_rect(Rect2(x0 + (x1 - x0) * part - 2, LINE_Y - 4, 3, 8), Color(1, 0.97, 0.85, 0.9))
	var pop := 1.0 + 0.3 * level_pop / 0.6
	var c := Vector2(W * 0.5, BAR.position.y - 15.0)
	if level_pop > 0.0:
		for i in 4:
			ci.draw_circle(c, (30.0 + i * 9.0) * pop, Color(Ui.GOLD_HI, 0.16 * level_pop / 0.6))
	ci.draw_circle(c, 20.0 * pop, Color("0B0C11"))
	var ms := Vector2(56, 54.6) * pop
	ci.draw_texture_rect(Ui.tex("metal_ring_s"), Rect2(c - ms * 0.5, ms), false)
	Ui.text(ci, Ui.serif_b(), c.x, c.y, str(P.level), int(21 * pop), Ui.GOLD_HI.lerp(Color.WHITE, level_pop / 0.6), 1, 0.8)

## Place i of the bar: g 0 the active ones, 1 the one that protects her (the square round its frame).
static func place(g: int, i: int) -> Rect2:
	return Rect2(ACTIVE_X + i * PITCH, SLOT_Y, SIZE, SIZE) if g == 0 else Rect2(EX - GUARD_R, EY - GUARD_R, GUARD_R * 2.0, GUARD_R * 2.0)

## The metal ring with its dragon round c, `turned` for the right side.
static func ring(ci: CanvasItem, c: Vector2, turned: bool = false) -> void:
	ci.draw_arc(c, GLOBE_R - 3.0, 0.0, TAU, 64, Color(0, 0, 0, 0.5), 7.0, true)       # it throws its shadow on what lies in it
	ci.draw_set_transform(c, 0.0, Vector2(-1.0 if turned else 1.0, 1.0))
	ci.draw_texture(Ui.tex("metal_ring"), Vector2(-121.8, -119.2))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## How far the hit that throws f is wound up, in steps of a picture row: 1 when none runs or it is out.
func _wind(f: Form) -> float:
	var now := sim.blows.now
	if now.is_empty() or not (now["forms"] as Array).has(f):
		return 1.0
	return floorf(float(now.get("q", 0.0)) * 32.0) / 32.0

## How strongly the red ring round the life globe glows: a hit, or a life below 30 % (it pulses).
func _globe_red() -> float:
	var hero := sim.hero
	var low := clampf(hero.hp / maxf(1.0, hero.max_hp), 0.0, 1.0) <= 0.3
	return maxf(clampf(hero.hurt_flash / 0.2, 0.0, 1.0) * 0.6, (0.5 + 0.5 * sin(time * 9.0)) * 0.45 if low else 0.0)

func _globe_back(ci: CanvasItem) -> void:
	var red := _globe_red()
	if red > 0.0:
		for i in 5:
			ci.draw_arc(Vector2(GLOBE_X, GLOBE_Y), RING_R + 12.0 + i * 3.0, 0.0, TAU, 48, Color(1.0, 0.23, 0.19, red * (0.5 - i * 0.09)), 3.0, true)
	ci.draw_circle(Vector2(GLOBE_X, GLOBE_Y), GLOBE_R + 2.0, Color("0A0608"))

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
	for i in 3:                       # the glass: light at its top
		ci.draw_circle(Vector2(GLOBE_X - 20.0, GLOBE_Y - 46.0), 26.0 - i * 7.0, Color(1, 1, 1, 0.035))
	ring(ci, Vector2(GLOBE_X, GLOBE_Y))
	if hero.guard_time > 0.0:
		ci.draw_arc(Vector2(GLOBE_X, GLOBE_Y), RING_R + 14.0, -PI * 0.5, -PI * 0.5 + TAU * hero.guard_time / Sim.REVIVE_GUARD, 48, Color(0.7, 0.85, 1.0, 0.9), 4.0, true)
	Ui.text(ci, Ui.serif_b(), GLOBE_X, GLOBE_Y - 6, str(int(ceilf(hero.hp))), 42, Color("FFF6E2").lerp(Color.WHITE, flash), 1, 0.9)
	Ui.text(ci, Ui.sans(), GLOBE_X, GLOBE_Y + 26, "von %d" % int(ceilf(hero.max_hp)), 16, Color("F1C9B8"), 1, 0.8)
	# the lives of the run as hearts above the globe
	for i in Sim.LIVES:
		Ui.piece(ci, "heart_0" if i < sim.lives else "heart_1", GLOBE_X + (i - (Sim.LIVES - 1) * 0.5) * 30.0, GLOBE_Y - RING_R - 30.0)
