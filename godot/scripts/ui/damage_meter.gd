class_name DamageMeter
extends RefCounted
## The damage meter (scripts/damage_meter of the GameMaker version, K70, user 17.12.2026: "wie in World of Warcraft
## dieser DPS-Meter ... wo man die Faehigkeiten sieht, wie viel Schaden die gemacht haben, bei Passiven wie viel die
## geheilt haben"): one row per source of the run with its total, its rate per second since its first hit and its
## share, on three pages (damage, healing, shielding), in the status tab of the pause and beside the end of the run; on
## the map of a run it stands as MeterPanel. The numbers come from RunStats.

const ROW_H := 34.0
const TAB_H := 34.0
const COL_GAP := 14.0
const BAR_MIX := 0.36             # the share of a row's colour in its bar over the dark track
const STEEL := Color8(150, 160, 182)      # the weapon
const VIOLET := Color8(166, 136, 232)     # the discharges
const AMBER := Color8(226, 172, 56)       # the reactions
const HEAL := Color8(96, 190, 108)        # healing without an element
const SHIELD := Color8(106, 158, 226)     # shielding without an element
const PLAIN := Color8(186, 164, 124)

static var mode := 0              # the page of the large meter: the status tab and the end of the run share it

## The colour of a row: its element, steel for the weapon, violet for discharges, amber for reactions, green or blue
## for healing or shielding without an element (dmeter_color).
static func color(r: Dictionary, m: int = 0) -> Color:
	var el: int = r["el"]
	if el >= 0:
		return Ui.element_col(el)
	match int(r["sid"]):
		RunStats.WEAPON:
			return STEEL
		RunStats.DISCHARGE:
			return VIOLET
		RunStats.REACTION:
			return AMBER
	return HEAL if m == 1 else (SHIELD if m == 2 else PLAIN)

## Short numbers for the map: 950, 12.3k, 1.20M (dmeter_short).
static func short(v: float) -> String:
	var n := roundi(v)
	if n < 1000:
		return str(n)
	if n < 1000000:
		return "%.1fk" % (n / 1000.0)
	return "%.2fM" % (n / 1000000.0)

## t cut with ".." until it fits w (dmeter_fit).
static func fit(f: Font, t: String, w: float, size: int) -> String:
	if Ui.text_w(f, t, size) <= w:
		return t
	while t.length() > 1 and Ui.text_w(f, t + "..", size) > w:
		t = t.substr(0, t.length() - 1)
	return t + ".."

# ---------------------------------------------------------------- large, in menus

static func tab_rect(x: float, y: float, w: float, m: int) -> Rect2:
	var bw := minf(150.0, (w - 16.0) / 3.0)
	return Rect2(x + m * (bw + 8.0), y, bw, TAB_H)

## A click on a page button of a meter drawn at (x, y, w) (dmeter_menu_step).
static func click(p: Vector2, x: float, y: float, w: float) -> bool:
	for m in 3:
		if tab_rect(x, y, w, m).has_point(p):
			mode = m
			return true
	return false

## The large meter on a dark card (dmeter_menu_draw): page buttons, a line of totals, one row per source with its
## symbol, a bar, the total, the rate and the share; what does not fit is counted. icons takes the symbols of the
## abilities ([texture, rect]) for a layer with sharp pixels. Returns the y below it.
static func menu_draw(ci: CanvasItem, sim, r: Rect2, m: int, mouse: Vector2, icons: Array, tabs: bool = true) -> float:
	var D: Dictionary = sim.stats.rows(sim, m)
	var x := r.position.x
	var w := r.size.x
	var yy := r.position.y
	if tabs:
		for k in 3:
			var t := tab_rect(x, r.position.y, w, k)
			var lit := k == m
			var over := not lit and t.has_point(mouse)
			if lit:
				ci.draw_rect(t, PauseMenu.SEL)
				ci.draw_rect(t, Color(Ui.ACCENT, 0.6), false, 1.5)
			else:
				ci.draw_rect(t, Color(PauseMenu.CARD_HI if over else Color("161A23"), 0.95 if over else 0.7))
				ci.draw_rect(t, Color(1, 1, 1, 0.16 if over else 0.06), false, 1.0)
			Ui.text(ci, Ui.hud_b(), t.get_center().x, t.get_center().y, String(RunStats.MODES[k]).to_upper(), 16, Ui.ACCENT if lit else (Ui.TEXT if over else Ui.TEXT2), 1, 0.5)
		yy += TAB_H + 14.0
	var head := "%s gesamt %s   |   %s pro Sekunde" % [RunStats.MODES[m], PauseMenu.number(D["total"]), PauseMenu.number(D["dps"])]
	Ui.text(ci, Ui.hud(), x, yy + 10, head, 17, Ui.MUTED, 0, 0.3)
	yy += 34.0
	var R: Array = D["rows"]
	var n := R.size()
	if n == 0:
		Ui.text(ci, Ui.hud(), x, yy + 12, RunStats.EMPTY[m], 18, Ui.MUTED, 0, 0.3)
		return yy + 36.0
	var room := maxi(0, floori((r.end.y - yy) / ROW_H))
	var top := maxf(1.0, R[0]["amount"])
	# three columns at fixed places, as wide as their widest entry: total, rate, share
	var cols: Array = []
	var cw := [0.0, 0.0, 0.0]
	for i in mini(n, room):
		var row: Dictionary = R[i]
		var c3 := [PauseMenu.number(row["amount"]), PauseMenu.number(row["dps"]) + "/s", "%d %%" % roundi(row["share"] * 100.0)]
		cols.append(c3)
		for k in 3:
			cw[k] = maxf(cw[k], Ui.text_w(Ui.hud(), c3[k], 16))
	for i in mini(n, room):
		var row: Dictionary = R[i]
		var ry := yy + i * ROW_H
		var col := color(row, m)
		var bx := x + 40.0
		var bw := w - 40.0
		var bh := ROW_H - 6.0
		var fw: float = bw * row["amount"] / top
		# a muted bar over the dark track, its colour in full only as a line along its foot: white type reads on every
		# element, also on the light ones of lightning and ice (darker than dmeter_menu_draw's 0.32)
		ci.draw_rect(Rect2(bx, ry, bw, bh), PauseMenu.TRACK)
		ci.draw_rect(Rect2(bx, ry, fw, bh), PauseMenu.TRACK.lerp(col, BAR_MIX))
		ci.draw_rect(Rect2(bx, ry + bh - 3.0, fw, 3.0), col)
		var sid: int = row["sid"]
		var f: Form = sim.abilities.find(sid) if sid > 0 else null
		if f != null:
			icons.append([Ui.ability_icon(f.id), Rect2(x, ry - 1, 30, 30)])
		elif sid == RunStats.WEAPON:                       # her weapon: the picture of her class's first one
			icons.append([Ui.tex("eqi_weapon_%s_0" % sim.hero.klass), Rect2(x, ry - 1, 30, 30)])
		else:
			var c := Vector2(x + 15, ry + bh * 0.5)
			ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -9), c + Vector2(9, 0), c + Vector2(0, 9), c + Vector2(-9, 0)]), col)
		var cy := ry + bh * 0.5 - 1.0
		var cx := bx + bw - 8.0
		for k in [2, 1, 0]:
			Ui.text(ci, Ui.hud(), cx, cy, cols[i][k], 16, Ui.TEXT if k == 0 else Ui.TEXT2, 2, 0.7)
			cx -= cw[k] + COL_GAP
		var fs := Ui.fit_size(Ui.hud(), String(row["name"]), 17, cx - bx - 8.0 - 6.0, 14)
		Ui.text(ci, Ui.hud(), bx + 8, cy, fit(Ui.hud(), String(row["name"]), cx - bx - 8.0 - 6.0, fs), fs, Ui.TEXT, 0, 0.7)
	if n > room and room > 0:
		Ui.text(ci, Ui.hud(), x + w, yy + room * ROW_H + 4, "+%d weitere" % (n - room), 15, Ui.MUTED, 2, 0.3)
	return yy + mini(n, room) * ROW_H
