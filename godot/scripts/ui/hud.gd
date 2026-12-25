class_name Hud
extends Control
## The HUD of a run after concept B of K75 (docs/Systeme/UI, HUD & Menues.md): the stone plate with the abilities, the
## line of experience with the level, the hits of the combo with the charges, the life globe with the lives, the time
## and the messages; right of the plate the element globe with the seven containers on an arc around it (concept "B
## Bogen" of K57, hud_orbs_draw). Reads the game logic, never changes it.

const W := 1920.0
const H := 1080.0
const SIZE := 72.0
const ICON := 64.0
const PITCH := 84.0
## The bar (user 25.12.2026): the three active abilities below, the three passive ones smaller above them, beside both
## her hits (the weapon; in the prototype of the test room the form of the package).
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
const HITS := Vector2(1097.0, 972.0)   # middle of the place of her hits
const STORY_Y := 778.0             # the sentences of the story, above her lives and the arc of the containers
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
var charge_pop := 0.0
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
		"rx_fusion":
			toast(("Fusion: %s" % e["title"]) if int(e["rank"]) <= 1 else ("Fusion: %s, Rang %d" % [e["title"], int(e["rank"])]), Ui.element_col(e["el"]))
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
			elif String(e["mix"]) != "":
				toast("%s + %s: der Ladungshieb mischt %s dazu" % [e["title"], AbilityData.element_name(e["el2"]), e["mix"]], Ui.element_col(e["el2"]))
			else:
				toast("%s + %s: zuendet %s selbst" % [e["title"], AbilityData.element_name(e["el2"]), e["react"]], Ui.element_col(e["el2"]))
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
	_boss_bar()
	_minimap()
	Buffs.hud_draw(self, sim, MAP_FX - 18.0)   # what works on her, from the minimap to the left (buff_hud_draw, K78)
	_stage_line()
	_banner()
	messages_end = 0.0
	if not sim.paused():          # a window is open: its lines stand where messages and combo are
		_messages()
		_combo()
		_story()
	_plate()
	_globe()
	draw_orbs(self, sim, -1, time)
	_orb_tip()
	if hint != "":                  # the key hint in as many lines as fit left of the ring of the life orb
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
			Ui.text(self, Ui.hud(), 28, H - 26 - (_hint_lines.size() - 1 - i) * 22, _hint_lines[i], 17, Color(Ui.MUTED, lerpf(0.75, 0.3, clampf((sim.time - 60.0) / 10.0, 0.0, 1.0))), 0, 0.6)     # quieter after the first minute
	var free := sim.talents.points_free(sim)
	if free > 0 and not sim.over:          # free talent points wait in the window [T]
		Ui.text(self, Ui.hud_b(), W - 28, H - 26, "Talentpunkte frei: %d   [T]" % free, 18, Color(TalentWindow.POINT_COL, 0.7 + 0.3 * sin(time * 3.0)), 2, 0.7)
	var ty := 34.0
	# the test helpers of the pause (Optionen) say what is on (hud_cheat_draw)
	var cheats: Array = []
	if sim.cheat_god:
		cheats.append("Testhilfe: Unverwundbar")
	if sim.cheat_oneshot:
		cheats.append("Testhilfe: Jeder Treffer toetet")
	var lines: Array = cheats + ([test_line] if test_line != "" else []) + test_keys
	if not lines.is_empty():
		draw_rect(Rect2(0, 12, 620, 24.0 * lines.size() + 12.0), Color(0.03, 0.02, 0.03, 0.78))
	for line in lines:
		var col := Color("FFAA78") if cheats.has(line) else (Color("A7DEDC") if line == test_line else Color(Ui.TEXT, 0.92))
		Ui.text(self, Ui.hud(), 28, ty, line, 18, col, 0, 0.6)
		ty += 24.0
	# the small damage meter (dmeter_hud_draw, K70), below those lines while they stand
	if sim.room == null or not sim.room.show_list:   # the list of the test room stands there
		DamageMeter.hud_draw(self, sim, 28.0 if lines.is_empty() else 12.0 + 24.0 * lines.size() + 28.0)

## The world point under a point of the minimap, or Vector2.INF off its land (hud_minimap_hit).
static func minimap_at(p: Vector2) -> Vector2:
	if not MAP_LAND.has_point(p):
		return Vector2.INF
	return (p - MAP_LAND.position) / MAP_LAND.size.x * U.size

## The world map in small (hud_minimap): the land, the unexplored part dark, the found places, the goal, the dropped
## gear, the boss place, what the camera sees, her marks and her pin; a left click sets a mark, a right click removes one.
func _minimap() -> void:
	if land == null:
		return
	Ui.piece(self, "mapframe_0", MAP_FX - 44.0, MAP_FY - 30.0, true)
	draw_rect(Rect2(MAP_FX + 8.0, MAP_FY + 8.0, MAP_SIZE, MAP_SIZE), Color(Color("0c0a0e"), 0.8))
	var L := MAP_LAND
	var k := L.size.x / U.size
	draw_texture_rect(land.tex(), L, false, Color(1, 1, 1, 0.85))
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
		draw_texture_rect_region(fog_tex, L, Rect2(0, 0, span, span), Color(1, 1, 1, 0.72))
		for pl in P.list:
			if pl["found"]:
				MapLand.icon(self, pl["kind"], L.position.x + pl["x"] * k, L.position.y + pl["y"] * k, 0.6, sim.map.world)
	MapLand.event_icons(self, sim, L.position.x, L.position.y, k, 0.6)
	var g := MapLand.goal(sim)
	if not g.is_empty():
		MapLand.icon(self, "goal", L.position.x + float(g["x"]) * k, L.position.y + float(g["y"]) * k, 0.66)
	for d in sim.gear.drops:                     # equipment_minimap_draw
		Ui.diamond(self, L.position.x + d["x"] * k, L.position.y + d["y"] * k, 4.0, Gear.RARITY_COL[int(d["item"]["rarity"])], Color(0, 0, 0, 0.8))
	if sim.course.enabled(sim):                  # the boss place, a small gate
		var c := L.position + sim.map.hall.get_center() * k
		var tc := Color(Color("ecc880"), 0.9)
		draw_rect(Rect2(c.x - 5.0, c.y - 3.0, 10.0, 7.0), tc, false, 1.5)
		draw_rect(Rect2(c.x - 1.5, c.y - 6.0, 3.0, 3.0), tc)
	var v := U.view_rect(sim.hero.x, sim.hero.y)
	var v0 := Vector2(maxf(0.0, v.position.x), maxf(0.0, v.position.y))
	var v1 := Vector2(minf(U.size, v.end.x), minf(U.size, v.end.y))
	draw_rect(Rect2(L.position + v0 * k, (v1 - v0) * k), Color(Color("e9dcc0"), 0.45), false, 1.5)   # what the camera sees
	var now := Time.get_ticks_msec()
	for m in sim.markers.list:                   # inside the frame
		MapLand.marker(self, m, clampf(L.position.x + m["x"] * k, MAP_FX + 20.0, MAP_FX + 8.0 + MAP_SIZE - 12.0),
			clampf(L.position.y + m["y"] * k, MAP_FY + 32.0, MAP_FY + 8.0 + MAP_SIZE - 2.0), now, true)
	MapLand.icon(self, "player", L.position.x + clampf(sim.hero.x, 0.0, U.size) * k, L.position.y + clampf(sim.hero.y, 0.0, U.size) * k - 3.0, 0.6)
	Ui.piece(self, "mapframe_1", MAP_FX - 44.0, MAP_FY - 30.0, true)   # the shade over the edge and the corners of the frame

func _time() -> void:
	var t := int(sim.time) if sim.room == null else sim.room.minute * 60   # the test room: the minute of its strength
	@warning_ignore("integer_division")
	Ui.text(self, Ui.serif(), W * 0.5, 25, "%02d:%02d" % [t / 60, t % 60], 21, Color("E9DCC0"), 1, 0.8)
	Ui.piece(self, "divider", W * 0.5, 44)

## The course of the level (dwp_hud_draw): in the mist a red veil pulses at the edges of the screen (150, 40, 90), and a
## band under the top block says where to go, how long the way stays open, or when the boss place wakes; the messages
## stand below it.
func _course(y: float) -> bool:
	var line := sim.course.hud(sim)
	if line.is_empty():
		return false
	if line["veil"] > 0.0:
		var k := 0.25 + 0.15 * sin(time * 1000.0 / 140.0)
		var red := Color8(150, 40, 90)
		var e := 40.0
		Ui.fade_v(self, Rect2(0, 0, W, e), Color(red, k), Color(red, 0.0))
		Ui.fade_v(self, Rect2(0, H - e, W, e), Color(red, 0.0), Color(red, k))
		_fade_x(Rect2(0, 0, e, H), Color(red, k), Color(red, 0.0))
		_fade_x(Rect2(W - e, 0, e, H), Color(red, 0.0), Color(red, k))
	var w := maxf(420.0, Ui.text_w(Ui.hud_b(), line["text"], 24) + 200.0)
	var col: Color = line["col"]
	Ui.fade_h(self, Rect2(W * 0.5 - w * 0.5, y - 18, w, 36), Color(0.03, 0.025, 0.04, 0.8))
	Ui.fade_h(self, Rect2(W * 0.5 - w * 0.5, y - 19, w, 1), Color(col, 0.75))
	Ui.fade_h(self, Rect2(W * 0.5 - w * 0.5, y + 18, w, 1), Color(col, 0.75))
	Ui.text(self, Ui.hud_b(), W * 0.5, y, line["text"], 24, col, 1, 0.85)
	return true

## A box whose colour runs from the left to the right.
func _fade_x(r: Rect2, left: Color, right: Color) -> void:
	draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
		PackedColorArray([left, right, right, left]))

## Where the messages end this picture (0: none): a cast bar of a boss high on the screen stays below them (overlay).
var messages_end := 0.0

func _messages() -> void:
	var y := 196.0 if not sim.bosses.lead().is_empty() else 78.0     # under the bar of a boss
	var bottom := 0.0
	if _course(y):
		bottom = y + 18.0
		y += 48.0
	for m in toasts:
		var t: float = m["t"]
		var a := clampf(t / 0.18, 0.0, 1.0) * clampf((3.2 - t) / 0.5, 0.0, 1.0)
		var w := maxf(360.0, Ui.text_w(Ui.hud_b(), m["text"], 24) + 180.0)
		Ui.fade_h(self, Rect2(W * 0.5 - w * 0.5, y - 17, w, 34), Color(0.03, 0.025, 0.04, 0.72 * a))
		Ui.fade_h(self, Rect2(W * 0.5 - w * 0.5, y - 18, w, 1), Color(Ui.GOLD, 0.7 * a))
		Ui.fade_h(self, Rect2(W * 0.5 - w * 0.5, y + 17, w, 1), Color(Ui.GOLD, 0.7 * a))
		var col: Color = m["col"]
		Ui.text(self, Ui.hud_b(), W * 0.5, y, m["text"], 24, Color(col, a), 1, 0.8)
		bottom = y + 17.0
		y += 46.0
	var M := sim.mev                             # the message of an event of the map, below the stack (mev_hud_draw)
	if M.on and M.msg_t > 0.0:
		var a := clampf(M.msg_t / 0.3, 0.0, 1.0)
		var w := maxf(360.0, Ui.text_w(Ui.hud_b(), M.msg, 24) + 180.0)
		Ui.fade_h(self, Rect2(W * 0.5 - w * 0.5, y - 17, w, 34), Color(0.03, 0.025, 0.04, 0.8 * a))
		Ui.fade_h(self, Rect2(W * 0.5 - w * 0.5, y - 18, w, 1), Color(MapEvents.MSG_COL, 0.75 * a))
		Ui.fade_h(self, Rect2(W * 0.5 - w * 0.5, y + 17, w, 1), Color(MapEvents.MSG_COL, 0.75 * a))
		Ui.text(self, Ui.hud_b(), W * 0.5, y, M.msg, 24, Color(MapEvents.MSG_COL, a), 1, 0.85)
		bottom = y + 17.0
	messages_end = bottom + 38.0 if bottom > 0.0 else 0.0

## The stage of a generated map and its tasks in a line under the minimap (mev_hud_draw): "Etage n", a diamond, the
## tasks done of the stage, or once the way down is open, that it is.
func _stage_line() -> void:
	var M := sim.mev
	if not M.on or sim.over:
		return
	var n := sim.places.goals.size()
	var d := 0
	for g in sim.places.goals:
		if g["done"]:
			d += 1
	var t1 := "Etage %d" % sim.stage
	var t2 := "Der Weg nach unten ist offen" if M.portal_open else "Aufgaben %d/%d" % [d, n]
	var c1 := Color("e9dcc0")
	var c2 := Color("d2b4ff") if M.portal_open else c1
	var w1 := Ui.text_w(Ui.serif_b(), t1, 16)
	var w2 := Ui.text_w(Ui.serif_b(), t2, 16)
	var x0 := minf(MAP_FX + 118.0 - (w1 + 36.0 + w2) * 0.5, W - 16.0 - (w1 + 36.0 + w2))
	var y := MAP_FY + 256.0
	Ui.text(self, Ui.serif_b(), x0, y, t1, 16, c1, 0, 0.8)
	Ui.diamond(self, x0 + w1 + 18.0, y, 5.0, Color("f6dc9a"), Color("120e12"))
	Ui.text(self, Ui.serif_b(), x0 + w1 + 36.0, y, t2, 16, c2, 0, 0.8)

var _boss_trail := 1.0
var _boss_hid := -1

## The boss under the time (hud_boss_draw): its name in gold, its life between two jewelled ends with a mark at every
## change of phase and the part just lost behind it.
func _boss_bar() -> void:
	var b := sim.bosses.lead()
	if b.is_empty():
		_boss_hid = -1
		return
	var H := sim.horde
	var i := H.index_of(b["hid"])
	if i < 0:
		return
	var ratio := clampf(H.hp[i] / maxf(1.0, H.max_hp[i]), 0.0, 1.0)
	if _boss_hid != int(b["hid"]):
		_boss_hid = b["hid"]
		_boss_trail = ratio
	_boss_trail = maxf(ratio, lerpf(_boss_trail, ratio, 0.04)) if _boss_trail > ratio else ratio
	var cx := W * 0.5
	var bw := 860.0
	var bx := cx - bw * 0.5
	var by := 107.0
	var bh := 22.0
	if b["name"] == "":
		_nameless(cx, 76.0, 170.0, 17.0, 1.0)
	else:
		Ui.text(self, Ui.serif_b(), cx, 76, String(b["name"]).to_upper(), 31, Color("FBEAB8"), 1, 0.85)
	draw_rect(Rect2(bx, by + 6, bw, bh), Color(0, 0, 0, 0.45))
	draw_rect(Rect2(bx - 3, by - 3, bw + 6, bh + 6), Ui.VOID)
	draw_rect(Rect2(bx - 2, by - 2, bw + 4, bh + 4), Ui.BRONZE)
	draw_rect(Rect2(bx - 1, by - 1, bw + 2, bh + 2), Ui.VOID)
	Ui.fade_v(self, Rect2(bx, by, bw, bh), Color("050406"), Color("17121a"))
	var fill := Ui.tex("fill_1")
	if _boss_trail > ratio:
		draw_texture_rect_region(fill, Rect2(bx, by, bw * _boss_trail, bh), Rect2(6, 1, 4, 42))
	if ratio > 0.0:
		draw_texture_rect_region(Ui.tex("fill_0"), Rect2(bx, by, bw * ratio, bh), Rect2(6, 1, 4, 42))
	for m in [0.75, 0.5, 0.25]:                       # its changes of phase (75 / 50 / 25 %)
		var px: float = bx + bw * m
		draw_rect(Rect2(px - 1, by - 4, 2, bh + 8), Ui.VOID)
		Ui.diamond(self, px, by - 5, 5.5, Color("F0D28C"), Ui.VOID)
	Ui.text(self, Ui.serif_b(), bx + bw - 10, by + bh * 0.5, "%d %%" % ceili(ratio * 100.0), 15, Color("FFF3D8"), 2, 0.8)
	var cap := Ui.tex("bosscap")
	var cs := Vector2(cap.get_width(), cap.get_height()) * 0.5
	draw_texture_rect(cap, Rect2(Vector2(bx - 54, 99), cs), false)
	draw_set_transform(Vector2(bx + bw + 54, 99), 0.0, Vector2(-1, 1))
	draw_texture_rect(cap, Rect2(Vector2.ZERO, cs), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if b["state"] == "transition":
		Ui.text(self, Ui.hud_b(), cx, 152, "Phasenwechsel", 22, Color("FFB38A"), 1, 0.8)

## Where the name of the boss without one would stand: an empty plate between two diamonds (Story.boss_name).
func _nameless(cx: float, y: float, half: float, tall: float, a: float) -> void:
	Ui.fade_h(self, Rect2(cx - half, y - tall, half * 2.0, tall * 2.0), Color(0.02, 0.015, 0.03, 0.7 * a), 0.3)
	for s in [-1.0, 1.0]:
		Ui.fade_h(self, Rect2(cx - half, y + tall * s, half * 2.0, 1), Color(Ui.GOLD, 0.45 * a), 0.4)
		Ui.diamond(self, cx + half * s, y, 4.0 + tall * 0.1, Color(Color("F0D28C"), a), Color(Ui.VOID, a))

var _banner_y := 300.0

## The names of phases and mechanics, big in the middle (dult_banner_draw): a phase title in gold, a mechanic below.
func _banner() -> void:
	var title := {}
	var mech := {}
	for e in sim.bosses.banner:
		if e["phase"]:
			title = e
		else:
			mech = e
	# below the stack of the course line and the messages when it reaches down this far
	var stack := (196.0 if not sim.bosses.lead().is_empty() else 78.0) + 48.0 * (toasts.size() + (0 if sim.course.hud(sim).is_empty() else 1))
	_banner_y = lerpf(_banner_y, maxf(300.0, stack + 40.0), 0.15)   # it glides when a message comes or goes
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
			_nameless(W * 0.5, y, 240.0, 34.0, a)
			continue
		var w := Ui.text_w(Ui.serif_b() if big else Ui.hud_b(), e["text"], size) + 220.0
		Ui.fade_h(self, Rect2(W * 0.5 - w * 0.5, y - size * 0.75, w, size * 1.5), Color(0.03, 0.02, 0.03, 0.6 * a))
		Ui.fade_h(self, Rect2(W * 0.5 - w * 0.5, y + size * 0.75, w, 1), Color(Ui.GOLD, 0.8 * a))
		Ui.text(self, Ui.serif_b() if big else Ui.hud_b(), W * 0.5, y, e["text"], size, Color(Color("FBEAB8") if big else Color("FFB38A"), a), 1, 0.9)

## The sentence of the story that stands (Story): small, in the lower part of the picture above the combo, no frame and
## no sound; the last words of a final boss a little larger.
func _story() -> void:
	var L := sim.story.line
	if L.is_empty() or L["a"] <= 0.0:
		return
	var a: float = L["a"]
	var size := 38 if L["final"] else 32
	var w := Ui.text_w(Ui.book(), L["text"], size) + 260.0
	Ui.fade_h(self, Rect2(W * 0.5 - w * 0.5, STORY_Y - size * 0.85, w, size * 1.7), Color(0.02, 0.015, 0.02, 0.5 * a), 0.3)
	Ui.text(self, Ui.book(), W * 0.5, STORY_Y, L["text"], size, Color(Chronicle.INK, a), 1, 0.85)

## The hits of the combo as slanted bars: done ones gold, the running one bright and lifted, red for a moment when
## damage set the combo back. The charges sit in the gaps between the combos. The Arkanistin's spells show the same
## way, without charges.
func _combo() -> void:
	if sim.heavy.packs != null and not sim.arcane.enabled:
		return                         # the prototype shows it on the bar (PacksStrip)
	var hv = sim.arcane if sim.arcane.enabled else sim.heavy
	var n: int = hv.unlocked()
	@warning_ignore("integer_division")
	var groups := n / 3
	var sw := 34.0
	var gap := 6.0
	var bg := 40.0 if n >= 6 else gap
	var hh := 8.0
	var yy := PLATE_Y - 48.0
	var k: int = hv.seq
	var flow := n >= 6 and k >= 4
	var wide := n * sw + (n - 1) * gap + (groups - 1) * (bg - gap)
	var bx := W * 0.5 - wide * 0.5
	var broken: bool = hv.seq_broken_at > 0.0 and sim.time - hv.seq_broken_at < 0.8
	for b in range(1, groups if hv.has_charge() else 1):
		# the charge points in the gap after combo b: charges c0 + 1 .. c0 + cnt
		var c0 := 0 if b == 1 else 2
		var cnt := 2 if b == 1 else 1
		var gx := bx + 3 * b * (sw + gap) + (b - 1) * (bg - gap) - gap + bg * 0.5
		var ready: bool = hv.charge >= c0 + cnt
		for j in cnt:
			var on: bool = c0 + j < hv.charge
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
	if sim.arcane.enabled and sim.arcane.has_nine():
		# her flawless charges: three golden stones right of the bars, red for a moment when a hit clears them
		for j in 3:
			var on: bool = j < sim.arcane.flawless
			var c := Arcane.FLAWLESS_COL if on else Color(0.07, 0.055, 0.07, 0.9)
			if sim.arcane.lost > 0.0:
				c = c.lerp(Color("E64646"), 0.7)
			Ui.diamond(self, bx + wide + 22.0 + j * 18.0, yy + hh * 0.5, 6.0, c, Color("6B5431"))
	if hv.counter_until > sim.time:
		Ui.text(self, Ui.hud_b(), W * 0.5, yy - 22, "KONTER", 18, Color(Ui.GOLD_HI, 0.75 + 0.25 * sin(time * 14.0)), 1, 0.8)

func _plate() -> void:
	var P := sim.progress
	_stone(PLATE)
	# the golden seam between the abilities and her hits
	var seam := PLATE.end.x - 106.0
	draw_line(Vector2(seam, PLATE.position.y + 24), Vector2(seam, PLATE.end.y - 24), Color(Ui.GOLD, 0.55), 1.0)
	Ui.diamond(self, seam, PLATE.get_center().y, 4.0, Ui.GOLD)
	# three active places below, three passive ones above them, in the order they were learned
	for g in 2:
		var list: Array = sim.abilities.active if g == 0 else sim.abilities.passive
		for i in 3:
			var r := place(g, i)
			draw_texture_rect(Ui.tex("slot"), r.grow(4.0 * r.size.x / SIZE), false)
			if i < list.size():
				_ability(r, list[i])
	if sim.heavy.packs == null:        # the prototype shows the form of the package there (PacksStrip)
		_hits()
	# experience: a golden line on the upper edge, the level in the medallion on it
	var x0 := PLATE_X + 18.0
	var x1 := PLATE_X + PLATE_W - 18.0
	var y := PLATE_Y - 3.0
	draw_rect(Rect2(x0, y - 3, x1 - x0, 7), Color(0.03, 0.02, 0.03, 0.9))
	var part := clampf(P.xp / maxf(1.0, P.xp_needed), 0.0, 1.0)
	if part > 0.0:
		Ui.fade_v(self, Rect2(x0, y - 3, (x1 - x0) * part, 7), Ui.GOLD_HI, Color("D6A955"))
		draw_rect(Rect2(x0 + (x1 - x0) * part - 2, y - 4, 3, 9), Color(1, 0.97, 0.85, 0.9))
	draw_rect(Rect2(x0, y - 3, x1 - x0, 7), Color(Ui.GOLD_LO, 0.8), false, 1.0)
	var pop := 1.0 + 0.35 * level_pop / 0.6
	var mt := Ui.tex("medal")
	var ms := Vector2(70, 70) * pop
	draw_texture_rect(mt, Rect2(Vector2(W * 0.5, y) - ms * 0.5, ms), false)
	Ui.text(self, Ui.serif_b(), W * 0.5, y - 1, str(P.level), int(22 * pop), Ui.GOLD_HI.lerp(Color.WHITE, level_pop / 0.6), 1, 0.8)

## Place i of the bar: g 0 the active ones, 1 the passive ones.
static func place(g: int, i: int) -> Rect2:
	return Rect2(ACTIVE_X + i * PITCH, SLOT_Y, SIZE, SIZE) if g == 0 else Rect2(PASSIVE_X + i * PASSIVE_PITCH, PASSIVE_Y, SMALL, SMALL)

## The dark stone plate with its golden corners in any size: the drawn piece (600 x 104), its corners kept.
func _stone(r: Rect2) -> void:
	if _plate_box == null:
		_plate_box = StyleBoxTexture.new()
		_plate_box.texture = Ui.tex("plate")
		_plate_box.texture_margin_left = 2.0 * (44.0 + 24.0)
		_plate_box.texture_margin_right = 2.0 * (44.0 + 24.0)
		_plate_box.texture_margin_top = 2.0 * (30.0 + 24.0)
		_plate_box.texture_margin_bottom = 2.0 * (56.0 + 24.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(0.5, 0.5))         # the pieces are drawn at twice their size
	draw_style_box(_plate_box, Rect2((r.position - Vector2(44.0, 30.0)) * 2.0, (r.size + Vector2(88.0, 86.0)) * 2.0))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## Her hits: the weapon and the orb in its socket (K85).
func _hits() -> void:
	var r := Rect2(HITS - Vector2(SIZE, SIZE) * 0.5, Vector2(SIZE, SIZE))
	draw_texture_rect(Ui.tex("slot"), r.grow(4.0), false)
	draw_texture_rect(Ui.tex("eqi_weapon_%s_0" % sim.hero.klass), r.grow(-6.0), false)
	Ui.gem(self, r.position + Vector2(12.0, 3.0), sim.elements.weapon_el, 6.0)

## An ability in its place: its symbol (of a fusion both, with the rank of the fusion), the rank in a diamond at the corner. An active
## one shows its cooldown as a dark part that opens clockwise (with seconds from 1.5 s) and a bright frame when it is
## ready; a shield shows how much it still takes (the part it lost is dark, it lights up when it closes again).
func _ability(r: Rect2, f: Form) -> void:
	var x := r.position.x
	var y := r.position.y
	var s := r.size.x                                     # its place, and the symbol in it
	var q := s - (SIZE - ICON)
	draw_rect(Rect2(x + 4, y + 4, q, q), Color("07060a"))
	for it in Ui.ability_icons(f, Rect2(x + 4, y + 4, q, q)):
		draw_texture_rect(it[0], it[1], false)
	if f.active:
		var p: Form = sim.reactions.partner(f) if f.fused != 0 else null
		var full: float = f.values(sim)["cooldown"] if p == null else sim.reactions.joint_cooldown(sim, f, p)
		var left := f.cooldown
		var lit: bool = sim.heavy.packs == null or sim.heavy.packs.shows(sim, f)     # prototype: only what the hit throws
		if left > 0.0:
			Ui.pie(self, x + s * 0.5, y + s * 0.5, q * 0.5, 1.0 - left / maxf(1.0, full), Color(0.02, 0.015, 0.03, 0.74))
			if full >= 90.0 and left > 6.0:
				Ui.text(self, Ui.serif_b(), x + s * 0.5, y + s * 0.5, "%.1f" % (left / 60.0), 20, Ui.TEXT, 1, 0.9)
		elif lit:
			draw_rect(Rect2(x + 3, y + 3, q + 2, q + 2), Color(Ui.GOLD_HI, 0.9), false, 2.0)
			draw_rect(Rect2(x + 1, y + 1, q + 6, q + 6), Color(Ui.GOLD_HI, 0.25), false, 2.0)
	elif f.key == "schild":
		var part := clampf(f.cur / maxf(1.0, f.cap), 0.0, 1.0)
		if part < 1.0:
			draw_rect(Rect2(x + 4, y + 4, q, q * (1.0 - part)), Color(0.02, 0.015, 0.03, 0.74))
			draw_rect(Rect2(x + 4, y + 4 + q * (1.0 - part) - 1.0, q, 2.0), Color(Ui.element_col(f.el), 0.9))
		if f.flash > 0.0:
			draw_rect(Rect2(x + 3, y + 3, q + 2, q + 2), Color(Ui.element_col(f.el), clampf(f.flash / 0.3, 0.0, 1.0)), false, 2.0)
	Ui.piece(self, "rank", x + s - 4.0, y + s - 4.0)
	Ui.text(self, Ui.serif_b(), x + s - 4.0, y + s - 5.0, str(f.rank if f.fused == 0 else f.frank), 15, Ui.GOLD_HI, 1, 0.8)
	# K85: its sockets on the upper edge, the orbs as stones (two for an active ability, one for a passive one)
	for j in Abilities.sockets(f):
		Ui.gem(self, Vector2(x + 12.0 + j * 16.0, y + 3.0), f.el if j == 0 else f.el2, 6.0)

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
	Ui.piece(ci, "globe_0", EX - 130.0, EY - 130.0, true)
	var E: Elements = s.elements
	for el in Elements.COUNT:
		_orb(ci, el, orb_pos(el), E.count(el) > 0, E.fill(el), el == held, t, E.pulse[el])
	for el in Elements.COUNT:
		if E.count(el) > 1 and el != held:
			var p := orb_pos(el) + Vector2(14.0, 13.0)
			ci.draw_circle(p, 9.0, Color(0.05, 0.04, 0.06, 0.9))
			Ui.text(ci, Ui.serif_b(), p.x, p.y - 1.0, str(E.count(el)), 14, Ui.GOLD_HI, 1, 0.9)

## One container (hud_orb_draw): glass, the liquid of its element, its sign (muted while it is empty); full it glows.
static func _orb(ci: CanvasItem, el: int, c: Vector2, full: bool, f: float, held: bool, t: float, pulse: float) -> void:
	var R: Array = AbilityData.ramp(el)
	var col: Color = R[2]
	var deep: Color = (R[3] as Color).lerp(Color.BLACK, 0.45)
	if full and not held:
		var a := 0.3 + 0.12 * sin(t * 3.85) + 0.3 * pulse
		for k in 4:
			ci.draw_circle(c, 25.0 - k * 3.0, Color(col, a * 0.22))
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

## The pointer over a container: its name and what a click does (hud_orb_tip).
func _orb_tip() -> void:
	if sim.paused():
		return
	var el := orb_at(Ui.mouse(self))
	if el < 0:
		return
	var n: int = sim.elements.count(el)
	var txt: String = AbilityData.element_name(el) + (": %d %s - Klick oder E zum Einsetzen" % [n, "Aufladung" if n == 1 else "Aufladungen"] if n > 0 else ": leer")
	var w := Ui.text_w(Ui.hud(), txt, 18) + 28.0
	var x1 := minf(W - 12.0, EX + w * 0.5)
	var y1 := EY - RING_R - 12.0
	var r := Rect2(x1 - w, y1 - 34.0, w, 34.0)
	draw_rect(Rect2(r.position + Vector2(0, 4), r.size), Color(0, 0, 0, 0.5))
	draw_rect(r, Color(Color("0F0C11"), 0.94))
	draw_rect(r, Color(AbilityData.ramp(el)[2], 0.9), false, 1.0)
	Ui.text(self, Ui.hud(), r.get_center().x, r.get_center().y, txt, 18, Color("F3EAD8"), 1, 0.5)

