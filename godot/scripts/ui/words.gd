class_name Words
extends RefCounted
## The words of the interface (user 26.12.2026): real umlauts, and sentences with keywords.
## - The texts in the code keep ae, oe, ue and ss; de() writes them as they are read, once per text (Ui.line keeps it).
## - A sentence marks its keywords with [ ]: they are lit with a dotted line, and pointing at one opens a small window
##   with what it means (KEYS). Nothing is explained on the card itself.

const KEYS := {
	"stun": ["Betaeubt", "Steht still und greift nicht an."],
	"freeze": ["Eingefroren", "Steht starr im Eis. Bosse frieren nicht ein."],
	"slow": ["Verlangsamt", "Laeuft langsamer."],
	"burn": ["Brennt", "Nimmt weiter Schaden, bis das Feuer erlischt."],
	"curse": ["Verflucht", "Nimmt 20 % mehr Schaden."],
	"mark": ["Markiert", "Nimmt 15 % mehr Schaden."],
	"stagger": ["Taumelt", "Kommt kurz aus dem Tritt und greift nicht an."],
	"slick": ["Glatt", "Gegner rutschen weg und kommen kaum voran."],
	"shock": ["Geschockt", "Zuckt und laeuft langsamer."],
	"shield": ["Schild", "Faengt Schaden ab. Ohne Treffer laedt er sich wieder auf."],
	"dodge": ["Perfekt ausweichen", "Im letzten Moment durch einen Angriff rollen."],
}
## The beginning of a marked word -> its key.
const STEMS := {"betäub": "stun", "fr": "freeze", "gefror": "freeze", "einfr": "freeze", "verlangsam": "slow", "brenn": "burn",
	"brand": "burn", "verfluch": "curse", "markier": "mark", "taumel": "stagger", "glatt": "slick", "schock": "shock",
	"schild": "shield", "perfekt": "dodge"}
const KEY_COL := Color("FFE2A0")

## Words whose ae, oe or ue is no umlaut.
const AS_IS := ["zuer", "statue", "natanael", "huerta", "magmaeruption", "aktuell", "manuell", "individuell", "duell", "eventuell",
	"visuell", "true", "blue", "value", "kontoe", "soeben"]
static var _word: RegEx
static var _need: RegEx
static var _sharp: RegEx
static var _point: RegEx

static func _ready_rules() -> void:
	_word = RegEx.create_from_string("[A-Za-zÄÖÜäöüß]+")
	_need = RegEx.create_from_string("(?i)ae|oe|ue|ss")
	_point = RegEx.create_from_string("(?<![\\d./]|Attribution |LICENSE |Step )(\\d+)\\.(\\d+)(?![\\d.])")
	_sharp = RegEx.create_from_string("(?<=[Gg]ro|[Gg]rö|[Ss]to|[Ss]tö|[Rr]ei|chie|chlie|[Hh]ei|[Ww]ei|[Ff]lie|[Ff]ü|[Bb]ei|[Dd]rei|mä|[Ss]ü|[Ff]u|[Gg]ie)ss|(?<=\\b[Aa]u)ss(?=en(?!d)|er)")

## A text as it is read: ä, ö, ü and ß for ae, oe, ue and ss where German writes them so, a comma in its numbers.
static func de(s: String) -> String:
	if _word == null:
		_ready_rules()
	if s.contains("."):
		s = _point.sub(s, "$1,$2", true)       # the decimal comma; a date, a version keep their points
	if _need.search(s) == null:
		return s
	var out := ""
	var at := 0
	for m in _word.search_all(s):
		out += s.substr(at, m.get_start() - at) + _one(m.get_string())
		at = m.get_end()
	return out + s.substr(at)

static func _one(w: String) -> String:
	if _need.search(w) == null:
		return w
	var low := w.to_lower()
	for a in AS_IS:
		if low.contains(a):
			return w
	var out := ""
	var i := 0
	while i < w.length():
		var two := low.substr(i, 2)
		var hit := ""
		if two == "ae":
			hit = "ä"
		elif two == "oe":
			hit = "ö"
		elif two == "ue" and not (i > 0 and low[i - 1] in ["a", "e", "o", "q"]):
			hit = "ü"
		if hit == "":
			out += w[i]
			i += 1
		else:
			out += hit.to_upper() if w[i] != low[i] else hit
			i += 2
	return _sharp.sub(out, "ß", true)

# ---------------------------------------------------------------- sentences with keywords

## The key of a marked word ("" for none).
static func key_of(word: String) -> String:
	var low := de(word).to_lower()
	for stem in STEMS:
		if low.begins_with(stem):
			return STEMS[stem]
	return ""

## The sentence without its marks.
static func plain(s: String) -> String:
	return s.replace("[", "").replace("]", "")

## The keywords of a sentence, each once, in their order.
static func keys_in(s: String) -> Array:
	var out: Array = []
	for part in s.split("[").slice(1):
		var k := key_of(part.get_slice("]", 0))
		if k != "" and not out.has(k):
			out.append(k)
	return out

## The sentence in lines at most w wide: each line a list of [text, key or "", x, width] and its own width at the end.
static func lines(f: Font, s: String, size: int, w: float) -> Array:
	var out: Array = []
	var row: Array = []
	var x := 0.0
	var gap := Ui.text_w(f, "a a", size) - Ui.text_w(f, "aa", size)
	var key := ""
	for token in s.split(" ", false):
		var starts := token.begins_with("[")
		if starts:
			key = key_of(token.substr(1).get_slice("]", 0))
		var tail := ""
		var body := token.trim_prefix("[")
		var ends := body.contains("]")
		if ends:
			tail = body.get_slice("]", 1)
			body = body.get_slice("]", 0)
		var bw := Ui.text_w(f, body, size)
		var tw := Ui.text_w(f, tail, size) if tail != "" else 0.0
		if x > 0.0 and x + bw + tw > w:
			out.append([row, x - gap])
			row = []
			x = 0.0
		row.append([body, key, x, bw])
		x += bw
		if tail != "":
			row.append([tail, "", x, tw])
			x += tw
		x += gap
		if ends:
			key = ""
	if not row.is_empty():
		out.append([row, x - gap])
	return out

## Draws the sentence from x (align 0) or round x (align 1), its first middle line at y; returns the y of the next line.
## Every keyword is added to `hits` as [Rect2, key]; the one under `m` is lit.
static func draw(ci: CanvasItem, f: Font, s: String, x: float, y: float, size: int, w: float, col: Color, align: int = 0,
		hits: Array = [], m: Vector2 = Vector2.INF, leading: float = 1.36) -> float:
	for l in lines(f, s, size, w):
		var x0: float = x if align == 0 else x - l[1] * 0.5
		var mark := {}                     # key -> [from, to] on this line
		for run in l[0]:
			var k: String = run[1]
			Ui.text(ci, f, x0 + run[2], y, run[0], size, col if k == "" else Color(KEY_COL, col.a), 0, 0.55)
			if k != "":
				var was: Array = mark.get(k, [x0 + run[2], 0.0])
				mark[k] = [was[0], x0 + run[2] + run[3]]
		for k in mark:
			var r := Rect2(mark[k][0] - 3.0, y - size * 0.68, mark[k][1] - mark[k][0] + 6.0, size * 1.36)
			hits.append([r, k])
			var on := r.has_point(m)
			if on:
				ci.draw_rect(r, Color(KEY_COL, 0.12))
			var px: float = mark[k][0]
			while px < mark[k][1] - 1.0:
				ci.draw_rect(Rect2(px, y + size * 0.58, 2.0, 1.5), Color(KEY_COL, (0.95 if on else 0.55) * col.a))
				px += 5.0
		y += roundf(size * leading)
	return y

## The key under the pointer, "" for none.
static func hit(hits: Array, m: Vector2) -> String:
	for h in hits:
		if (h[0] as Rect2).has_point(m):
			return h[1]
	return ""

## A plain paragraph (no keywords): returns the y under it.
static func para(ci: CanvasItem, f: Font, s: String, x: float, y: float, size: int, w: float, col: Color, align: int = 0) -> float:
	return draw(ci, f, plain(s), x, y, size, w, col, align)

## The small window of a keyword, beside `at` and inside the picture.
static func tip(ci: CanvasItem, key: String, at: Vector2) -> void:
	if KEYS.has(key):
		note(ci, at, KEYS[key][0], KEYS[key][1])

## A small window with a title and a sentence; els: up to two elements beside the title (a reaction).
static func note(ci: CanvasItem, at: Vector2, title: String, text: String, els: Array = []) -> void:
	const TW := 330.0
	var body := lines(Ui.sans(), text, 20, TW - 44.0)
	var th := 62.0 + body.size() * 27.0 + 16.0
	var r := Rect2(clampf(at.x + 26.0, 14.0, 1906.0 - TW), clampf(at.y - th - 14.0, 14.0, 1066.0 - th), TW, th)
	Ui.tip_box(ci, r)
	var x := r.position.x + 22.0
	var y := r.position.y + 32.0
	var room := TW - 44.0 - els.size() * 27.0
	Ui.text(ci, Ui.serif_b(), x, y, title, Ui.fit_size(Ui.serif_b(), title, 25, room, 18), Ui.GOLD_HI, 0, 0.8)
	for i in els.size():
		Ui.element_gem(ci, r.end.x - 24.0 - (els.size() - 1 - i) * 27.0, y, 10.0, int(els[i]))
	draw(ci, Ui.sans(), text, x, y + 38.0, 20, TW - 44.0, Ui.TEXT)
