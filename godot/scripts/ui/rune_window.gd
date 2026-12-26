class_name RuneWindow
extends RefCounted
## The cards of the runes in the windows of a run (Screens draws the window, the runes choose: Runes): a rune to take,
## "in which ability?" and "which rune does it write over?". Every card shows the ability with its runes as a small
## moving picture (RuneSigns.scene), as it would be with the new one.

const WIDE := 410.0
const TALL := 560.0
const GAP := 28.0

## Title and line below it of the open window: [title, line], empty for a window that is none of the runes.
static func head(sim: Sim) -> Array:
	var P := sim.progress
	var c: Dictionary = P.choice[0]
	match String(c.get("type", "")):
		"socket":
			var full: bool = P.choice.all(func(x): return x["has"] or x["free"] == 0)
			return [Runes.stone(c["rune"]).to_upper(), ("Gefunden: " if P.choice_source == "found" else "") + (
				"Alle Runenplaetze sind belegt. In welchem Zauber ersetzt sie eine andere?" if full else "In welchen Zauber? Sie bleibt dort sitzen.")]
		"swap":
			return ["RUNE ERSETZEN", "%s: Welche Rune weicht der %s?" % [sim.abilities.find(c["id"]).title(), Runes.stone(c["rune"])]]
	match P.choice_source:
		"place":
			return ["NEUER ZAUBERPLATZ", "Welcher Zauber kommt dazu? Jeder Hieb wirft den naechsten Zauber."]
		"rune":
			return ["RUNE", "Waehle eine Rune. Danach entscheidest du, in welchen Zauber sie kommt."]
	return []

## Is the window one of the two that ask about sockets?
static func asks(sim: Sim) -> bool:
	return String(sim.progress.choice[0].get("type", "")) in ["socket", "swap"]

## The cards of these two windows: [{r, c}].
static func rects(sim: Sim, y: float) -> Array:
	var n := sim.progress.choice.size()
	var w := minf(WIDE, (Screens.W - 80.0 - (n - 1) * GAP) / n)
	var x0 := Screens.W * 0.5 - (n * w + (n - 1) * GAP) * 0.5
	return range(n).map(func(i): return Rect2(roundf(x0 + i * (w + GAP)), y, roundf(w), TALL))

## A card "in this ability" or "over this rune"; returns the label of its button.
static func ask_card(ci: Control, sim: Sim, r: Rect2, c: Dictionary, on: bool, t: float) -> String:
	var f: Form = sim.abilities.find(c["id"])
	var swap: bool = c["type"] == "swap"
	var had: bool = c.get("has", false)
	Ui.panel(ci, r, Ui.CARD, Ui.GOLD if on and not had else Ui.GOLD_LO, 1.0 if on and not had else 0.0)
	var cx := r.get_center().x
	var y := r.position.y
	var runes: Array = (c["runes"] as Array).duplicate()
	var blink := 0.5 + 0.5 * sin(t * 6.0)
	if swap:
		runes[runes.find(c["out"])] = c["rune"]
	elif not had and c["free"] > 0:
		runes.append(c["rune"])
	RuneSigns.scene(ci, Rect2(r.position + Vector2(20, 20), Vector2(r.size.x - 40.0, 210.0)), runes, t, f.el, not f.active)
	if swap:
		RuneSigns.stone(ci, Vector2(cx - 58.0, y + 280.0), 30.0, c["out"])
		_arrow(ci, Vector2(cx, y + 280.0))
		RuneSigns.stone(ci, Vector2(cx + 58.0, y + 280.0), 30.0, c["rune"], 0.5 + 0.5 * blink)
		Ui.text(ci, Ui.serif_b(), cx, y + 344.0, "%s weicht" % c["title"], 26, Ui.GOLD_HI if on else Ui.TEXT, 1, 0.8)
		ci.draw_multiline_string(Ui.sans(), Vector2(r.position.x + 28, y + 386.0), c["text"], HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 56.0, 17, 4, Ui.MUTED)
		return "ERSETZEN"
	var name := String(c["title"])
	Ui.text(ci, Ui.serif_b(), cx, y + 264.0, name, Ui.fit_size(Ui.serif_b(), name, 30, r.size.x - 40.0, 18), Ui.GOLD_HI if on and not had else Ui.TEXT, 1, 0.8)
	Ui.text(ci, Ui.cond_b(), cx, y + 296.0, ("RANG %d  -  %s" % [c["rank"], AbilityData.element_name(c["el"]) if c["active"] else "SCHUTZZAUBER"]).to_upper(), 16, Ui.MUTED, 1, 0.6)
	RuneSigns.honeycomb(ci, Vector2(cx, y + 382.0), 27.0, c["runes"], c["sockets"], "" if had or c["free"] == 0 else c["rune"], blink)
	var line: String = c["text"]
	if line == "":
		var after: int = c["free"] - 1          # the stone above already sits in its place
		line = "Damit sind alle Plaetze voll." if after <= 0 else "Danach %s frei." % ("ist noch 1 Platz" if after == 1 else "sind noch %d Plaetze" % after)
		if not c["active"]:
			line = Runes.text_in(f, c["rune"]) + "\n" + line
	ci.draw_multiline_string(Ui.sans(), Vector2(r.position.x + 28, y + 446.0), line, HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 56.0, 17, 3, Ui.MUTED if had else Ui.TEXT2)
	return "" if had else ("EINSETZEN" if c["free"] > 0 else "RUNE WAEHLEN")

static func _arrow(ci: CanvasItem, c: Vector2) -> void:
	ci.draw_line(c - Vector2(13, 0), c + Vector2(9, 0), Ui.GOLD, 3.0, true)
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(15, 0), c + Vector2(5, -7), c + Vector2(5, 7)]), Ui.GOLD)

## A rune among the cards of a level-up, a chest or a boss: what it does with her first ability that can take it.
static func stone_card(ci: Control, sim: Sim, r: Rect2, c: Dictionary, on: bool, t: float) -> void:
	Ui.panel(ci, r, Ui.CARD, Ui.GOLD if on else Ui.GOLD_LO, 1.0 if on else 0.0)
	var cx := r.get_center().x
	var y := r.position.y
	var A: Array = (sim.abilities.active + sim.abilities.passive).filter(func(f: Form): return Runes.may(f, c["rune"]))
	var f: Form = A[0] if not A.is_empty() else null
	RuneSigns.scene(ci, Rect2(r.position + Vector2(20, 20), Vector2(r.size.x - 40.0, 202.0)), [c["rune"]], t, -1 if f == null else f.el, f != null and not f.active)
	RuneSigns.stone(ci, Vector2(cx, y + 268.0), 33.0, c["rune"], 1.0 if on else 0.4)
	Ui.text(ci, Ui.serif_b(), cx, y + 334.0, c["title"], 30, Ui.GOLD_HI if on else Ui.TEXT, 1, 0.8)
	Ui.text(ci, Ui.cond_b(), cx, y + 366.0, "RUNE  -  PASST IN JEDEN ZAUBER" if c["guard"] else "RUNE  -  NUR FUER ANGREIFENDE ZAUBER", 15, RuneSigns.col(c["rune"]), 1, 0.6)
	ci.draw_multiline_string(Ui.sans(), Vector2(r.position.x + 32, y + 412.0), c["text"], HORIZONTAL_ALIGNMENT_CENTER, r.size.x - 64.0, 19, 4, Ui.TEXT)
	var ry := r.end.y - 128.0
	var free := A.filter(func(g: Form): return Runes.empty_in(g) > 0)
	if free.is_empty():
		Ui.text(ci, Ui.sans(), cx, ry + 26.0, "Kein Runenplatz frei: Sie ersetzt eine andere.", 15, Ui.ACCENT, 1, 0.5)
		return
	Ui.text(ci, Ui.sans(), cx, ry, "Platz frei in:", 15, Ui.MUTED, 1, 0.5)
	var step := 46.0
	for i in free.size():
		var at := Rect2(cx + (i - (free.size() - 1) * 0.5) * step - 18.0, ry + 14.0, 36.0, 36.0)
		ci.draw_texture_rect(Ui.ability_icon((free[i] as Form).id), at, false)
		ci.draw_rect(at, Ui.GOLD_LO, false, 1.0)
