class_name Gear
extends RefCounted
## Her equipment (scripts/equipment and scripts/equipment_ui of GameMaker, K71; all numbers unchanged, first untested
## values there). Seven places and a backpack of 99. Finds come from bosses only: the end boss of the level always
## leaves one (rarity as if the level were three higher), the main bosses of minutes 10 and 20 one in four (two
## higher); the arenas follow with the world of package 5 (arena_drop). Walking over a find picks it up: an empty place
## takes it, a clearly better piece replaces the worn one, everything else goes to the backpack. Every value changes the
## build (cooldown, damage of one element, reactions, area, duration of fields, the finishing hit 3/6/9, healing, one
## more projectile, impact, creature or jump of a form); none is a base value. The gear stays per class: main writes it
## for a real game only (snapshot, load_from), until the save games of package 6 hold it.

const SLOTS := ["weapon", "head", "chest", "hands", "feet", "trinket", "ring"]
const SLOT_LABEL := {"weapon": "Waffe", "head": "Kopf", "chest": "Brust", "hands": "Haende", "feet": "Fuesse", "trinket": "Talisman", "ring": "Ring"}
const RARITY := ["Gewoehnlich", "Magisch", "Selten", "Legendaer"]
const RARITY_COL := [Color8(232, 236, 240), Color8(104, 162, 255), Color8(246, 208, 84), Color8(255, 140, 46)]
const BOSS_CHANCE := 0.25          # equipment_config
const ARENA_CHANCE := 0.2
const BAG := 99
const PICKUP_R := 34.0
const MAX_DROPS := 24
const ILVL_PER_LEVEL := 4          # item level: 1, plus 4 per campaign level, plus 1 every 7.5 minutes of the run
const ILVL_MINUTES := 7.5
const POWER := 1.0
const RARITY_MULT := [1.0, 1.25, 1.6, 2.1]
const RARITY_STATS := [1, 2, 3, 4]
## chances of white / blue / yellow / legendary per campaign level; bosses roll some levels higher (luck)
const WEIGHTS := [[100, 0, 0, 0], [86, 14, 0, 0], [72, 26, 2, 0], [58, 36, 6, 0], [46, 42, 11, 1], [36, 46, 16, 2],
	[28, 46, 22, 4], [22, 44, 28, 6], [16, 42, 34, 8]]
## equipment_stat_info: key -> [label, base, per item level, decimals, percent, shown with a minus, fixed]
const STATS := {
	"cdr_pct": ["Abklingzeit der Faehigkeiten", 0.04, 0.001, 1, true, true, false],
	"el0_pct": ["Schaden mit Feuer", 0.08, 0.002, 1, true, false, false],
	"el1_pct": ["Schaden mit Eis", 0.08, 0.002, 1, true, false, false],
	"el2_pct": ["Schaden mit Blitz", 0.08, 0.002, 1, true, false, false],
	"el3_pct": ["Schaden mit Wind", 0.08, 0.002, 1, true, false, false],
	"el4_pct": ["Schaden mit Erde", 0.08, 0.002, 1, true, false, false],
	"el5_pct": ["Schaden mit Licht", 0.08, 0.002, 1, true, false, false],
	"el6_pct": ["Schaden mit Dunkelheit", 0.08, 0.002, 1, true, false, false],
	"rx_pct": ["Reaktionsschaden", 0.10, 0.002, 1, true, false, false],
	"area_pct": ["Wirkflaeche", 0.06, 0.002, 1, true, false, false],
	"dur_pct": ["Dauer von Feldern", 0.08, 0.002, 1, true, false, false],
	"fin_pct": ["Schaden des Abschlusses (Hit 3, 6, 9)", 0.10, 0.002, 1, true, false, false],
	"heal_pct": ["Heilung der Faehigkeiten", 0.08, 0.002, 1, true, false, false],
	"pj_geschoss": ["Geschoss der Form Geschoss", 1.0, 0.0, 0, false, false, true],
	"pj_faecher": ["Geschoss der Form Faecher", 1.0, 0.0, 0, false, false, true],
	"pj_regen": ["Einschlag der Form Regen", 1.0, 0.0, 0, false, false, true],
	"pj_beschwoerung": ["Wesen der Form Beschwoerung", 1.0, 0.0, 0, false, false, true],
	"pj_kette": ["Sprung der Form Kette", 1.0, 0.0, 0, false, false, true],
}
## The values a place can roll (equipment_slot_pool): the first is sure; "el" is one element, "pj" one form.
const POOLS := {"weapon": ["fin_pct", "el", "pj", "rx_pct", "cdr_pct"], "head": ["cdr_pct", "el", "area_pct", "dur_pct"],
	"chest": ["heal_pct", "el", "dur_pct", "rx_pct"], "hands": ["fin_pct", "rx_pct", "el", "area_pct", "pj"],
	"feet": ["dur_pct", "cdr_pct", "el", "heal_pct"], "ring": ["el", "cdr_pct", "heal_pct", "fin_pct"],
	"trinket": ["el", "rx_pct", "area_pct", "dur_pct", "pj"]}
const PJ := ["pj_geschoss", "pj_faecher", "pj_regen", "pj_beschwoerung", "pj_kette"]
const EL_COUNT := 7
## equipment_base_name: four names per place, one per act (twelve item levels each)
const NAMES := {"weapon_mage": ["Eichenstab", "Kristallstab", "Sternenzepter", "Leerenfokus"],
	"weapon_samurai": ["Wanderklinge", "Nodachi", "Mondklinge", "Drachenklinge"],
	"head": ["Lederkappe", "Eisenhelm", "Runenhelm", "Schuppenhelm"], "chest": ["Lederwams", "Kettenhemd", "Plattenpanzer", "Schuppenpanzer"],
	"hands": ["Lederhandschuhe", "Eisenhandschuhe", "Runenhandschuhe", "Klauenhandschuhe"],
	"feet": ["Lederstiefel", "Wanderstiefel", "Runenstiefel", "Schattentreter"], "ring": ["Kupferring", "Silberring", "Mondring", "Drachenring"],
	"trinket": ["Knochenamulett", "Silberamulett", "Mondtalisman", "Phoenixamulett"]}
const SUFFIX := {"cdr_pct": " der Weisheit", "rx_pct": " der Reaktion", "area_pct": " der Weite", "dur_pct": " der Dauer",
	"fin_pct": " des Abschlusses", "heal_pct": " der Heilung", "el0_pct": " der Glut", "el1_pct": " des Frosts", "el2_pct": " des Sturms",
	"el3_pct": " des Windes", "el4_pct": " der Erde", "el5_pct": " des Lichts", "el6_pct": " der Schatten"}
const TALE_COL := Color8(214, 200, 168)
const NOTE_BAD := Color8(232, 128, 112)

var klass := "samurai"
var level_index := 2               # the campaign level (Sim.level_index; 2: Versunkener Tempel)
var worn := {}                     # place -> item (or null)
var bag: Array = []
var drops: Array = []              # finds on the ground: {id, x, y, item, age, blocked}
var cache := {}                    # the sum of every worn value (equipment_rebuild_cache)
var found := 0
var seed := 1
var next_id := 1
var changed := false               # something changed: main saves a real game
var note := ""                     # what the last refused change said (the window shows it)

func setup(seed_value: int, cls: String = "samurai") -> void:
	klass = cls
	seed = maxi(1, absi(seed_value * 48271 + 12345) % 2147483646)
	for s in SLOTS:
		worn[s] = null
	bag = []
	drops = []
	cache = {}

## The run's own stream of numbers for finds (equipment_rng: Park-Miller, independent of the rest of the run).
func rng() -> float:
	seed = (seed * 16807) % 2147483647
	return float(seed) / 2147483647.0

## Rarity of a find in the campaign level; `luck` rolls as if the level were that much higher.
func roll_rarity(luck: int = 0) -> int:
	var row: Array = WEIGHTS[clampi(level_index + luck, 0, WEIGHTS.size() - 1)]
	var roll := rng() * 100.0
	var acc := 0.0
	for r in 4:
		acc += float(row[r])
		if roll < acc:
			return r
	return 0

func item_level(sim) -> int:
	return 1 + level_index * ILVL_PER_LEVEL + int(floorf(sim.time / 60.0 / ILVL_MINUTES))

func random_slot() -> String:
	return SLOTS[mini(SLOTS.size() - 1, int(floorf(rng() * SLOTS.size())))]

## A new piece (equipment_generate): the sure value of its place, then as many others as its rarity has, each from
## base and growth by item level, times the rarity, times 0.88..1.12; one element, one form for "el" and "pj".
func generate(slot: String, rarity: int, ilvl: int) -> Dictionary:
	var pool: Array = POOLS[slot]
	var r := clampi(rarity, 0, 3)
	var n := mini(pool.size(), RARITY_STATS[r])
	var chosen: Array = [pool[0]]
	var rest: Array = pool.slice(1)
	while chosen.size() < n and not rest.is_empty():
		var k := int(floorf(rng() * rest.size()))
		chosen.append(rest[k])
		rest.remove_at(k)
	var stats := {}
	for i in chosen.size():
		if chosen[i] == "el":
			chosen[i] = "el%d_pct" % mini(EL_COUNT - 1, int(floorf(rng() * EL_COUNT)))
		if chosen[i] == "pj":
			chosen[i] = PJ[mini(4, int(floorf(rng() * 5)))]
		var key: String = chosen[i]
		var s: Array = STATS[key]
		var v: float = (s[1] + s[2] * ilvl) * POWER * RARITY_MULT[r] * (0.88 + rng() * 0.24)
		if s[6]:
			v = s[1]
		elif s[3] == 0:
			v = maxf(1.0, roundf(v))
		stats[key] = v
	@warning_ignore("integer_division")
	var name := base_name(slot, (ilvl - 1) / 12)
	if r >= 1 and n >= 2:
		name += SUFFIX.get(chosen[1], " der Vielfalt" if (chosen[1] as String).begins_with("pj_") else " der Klinge")
	return {"slot": slot, "rarity": r, "ilvl": ilvl, "stats": stats, "name": name, "order": chosen}

func base_name(slot: String, tier: int) -> String:
	var names: Array = NAMES["weapon_" + klass] if slot == "weapon" else NAMES[slot]
	return names[clampi(tier, 0, 3)]

# ---------------------------------------------------------------- state

func rebuild(sim = null) -> void:
	cache = {}
	for s in SLOTS:
		var it = worn[s]
		if it == null:
			continue
		for k in it["stats"]:
			cache[k] = cache.get(k, 0.0) + float(it["stats"][k])
	changed = true
	if sim != null:
		sim.refresh_stats()

func stat(key: String) -> float:
	return cache.get(key, 0.0)

## One more projectile, impact, creature or jump of a form (equipment_form_extra).
func form_extra(form_key: String) -> int:
	return int(roundf(stat("pj_" + form_key)))

## The finishing hit of the weapon (3, 6, 9) strikes harder (equipment_hit_bonus with rx_is_finisher).
func finish_factor(hit: int) -> float:
	return 1.0 + stat("fin_pct") if hit > 0 and hit % 3 == 0 else 1.0

## The rating of the automatic swap and of the arrow in the backpack (equipment_score).
static func score(item) -> float:
	if item == null:
		return 0.0
	var total := 0.0
	for k in item["stats"]:
		total += float(item["stats"][k]) / float(STATS[k][1])
	return total

func count() -> int:
	var n := bag.size()
	for s in SLOTS:
		if worn[s] != null:
			n += 1
	return n

func bag_full() -> bool:
	return bag.size() >= BAG

## An item of the backpack beats what is worn in its place, or the place is empty (equipment_is_upgrade).
func is_upgrade(item) -> bool:
	if item == null:
		return false
	var cur = worn[item["slot"]]
	return cur == null or score(item) > score(cur) + 0.0001

## Put an item into its place; the one worn there goes to the backpack.
func equip(sim, item: Dictionary) -> void:
	var old = worn[item["slot"]]
	worn[item["slot"]] = item
	if old != null:
		bag.append(old)
	rebuild(sim)

## Picking a find up (equipment_receive): an empty place takes it; a clearly better piece (higher rarity or a fifth
## stronger) replaces the worn one, which goes to the backpack (a common one is left behind when it is full);
## otherwise the backpack. False only when the backpack is full.
func receive(sim, item: Dictionary) -> bool:
	var cur = worn[item["slot"]]
	var text := ""
	if cur == null:
		equip(sim, item)
		text = "Angelegt: " + item["name"]
	elif (item["rarity"] > cur["rarity"] or score(item) >= score(cur) * 1.2) and (bag.size() < BAG or int(cur["rarity"]) == 0):
		worn[item["slot"]] = null
		if bag.size() < BAG:
			bag.append(cur)
		equip(sim, item)
		text = "Besser - angelegt: " + item["name"]
	elif bag.size() < BAG:
		bag.append(item)
		changed = true
		text = "Gefunden: %s (Rucksack, [T])" % item["name"]
	else:
		return false
	found += 1
	sim.story.take(item)
	sim.emit({"t": "gear_get", "text": text, "rarity": item["rarity"]})
	return true

func drop(x: float, y: float, item: Dictionary, sim = null) -> void:
	if drops.size() >= MAX_DROPS:
		drops.pop_front()
	var px := x
	var py := y
	if sim != null:
		var play: Rect2 = sim.map.play
		px = clampf(x, play.position.x + 24.0, play.end.x - 24.0)
		py = clampf(y, play.position.y + 24.0, play.end.y - 24.0)
	drops.append({"id": next_id, "x": px, "y": py, "item": item, "age": 0.0, "blocked": false})
	next_id += 1
	if sim != null:
		sim.emit({"t": "gear_drop", "x": px, "y": py, "rarity": item["rarity"]})

## The find of a boss (equipment_boss_drop) beside the place its chest falls: the end boss of the level always, the
## main bosses of minutes 10 and 20 one in four.
func boss_drop(sim, final: bool, main: bool, at: Vector2) -> bool:
	var ilvl := item_level(sim)
	if final:
		drop(at.x - 36.0, at.y + 18.0, generate(random_slot(), roll_rarity(3), ilvl + 2), sim)
		return true
	if main and rng() < BOSS_CHANCE:
		drop(at.x - 36.0, at.y + 18.0, generate(random_slot(), roll_rarity(2), ilvl + 1), sim)
		return true
	return false

## The find of an arena (equipment_arena_drop, for the world of package 5): one in five, rarity as for a main boss.
func arena_drop(sim, x: float, y: float) -> bool:
	if rng() >= ARENA_CHANCE:
		return false
	drop(x, y, generate(random_slot(), roll_rarity(2), item_level(sim) + 1), sim)
	return true

## Finds lie until she walks over them (equipment_step); with the backpack full one stays and says so once.
func step(sim) -> void:
	if drops.is_empty():
		return
	var hero: Hero = sim.hero
	for i in range(drops.size() - 1, -1, -1):
		var d: Dictionary = drops[i]
		d["age"] += U.DT
		var near := U.pdist(hero.x, hero.y, d["x"], d["y"]) <= PICKUP_R
		if near and not d["blocked"]:
			if receive(sim, d["item"]):
				sim.emit({"t": "gear_pick", "x": d["x"], "y": d["y"], "rarity": d["item"]["rarity"]})
				drops.remove_at(i)
				continue
			d["blocked"] = true
			sim.emit({"t": "gear_full", "text": "Rucksack voll - im Charaktermenue [T] Platz schaffen"})
		if not near:
			d["blocked"] = false

# ---------------------------------------------------------------- changes in the window (equipment_tx_*)
# Every change succeeds whole or changes nothing; none loses or doubles an item (count stays).

func _fail(text: String) -> bool:
	note = text
	return false

## Backpack item i into place `slot`; the worn one takes its position in the backpack.
func tx_equip_from_bag(sim, i: int, slot: String) -> bool:
	if i < 0 or i >= bag.size():
		return false
	var it: Dictionary = bag[i]
	if it["slot"] != slot:
		return _fail("Passt nicht in diesen Platz (%s)" % SLOT_LABEL[it["slot"]])
	var old = worn[slot]
	worn[slot] = it
	if old != null:
		bag[i] = old
	else:
		bag.remove_at(i)
	rebuild(sim)
	return true

## The worn item of `slot` into the backpack (at position `at` if given); refused when the backpack is full.
func tx_unequip(sim, slot: String, at: int = -1) -> bool:
	var it = worn[slot]
	if it == null:
		return false
	if bag_full():
		return _fail("Rucksack voll - nichts abgelegt")
	worn[slot] = null
	if at >= 0 and at < bag.size():
		bag.insert(at, it)
	else:
		bag.append(it)
	rebuild(sim)
	return true

## A worn item dropped on backpack cell j: a swap when the item there fits the place, otherwise it goes in there.
func tx_slot_to_bag(sim, slot: String, j: int) -> bool:
	if j >= 0 and j < bag.size() and bag[j]["slot"] == slot:
		return tx_equip_from_bag(sim, j, slot)
	return tx_unequip(sim, slot, j)

## Inside the backpack: swap with a full cell, to the end on an empty one.
func tx_bag_move(i: int, j: int) -> bool:
	var n := bag.size()
	if i < 0 or i >= n or i == j:
		return false
	if j < n:
		var t = bag[i]
		bag[i] = bag[j]
		bag[j] = t
	else:
		bag.append(bag.pop_at(i))
	changed = true
	return true

## Throw away an item of the backpack (right click).
func tx_discard(i: int) -> bool:
	if i < 0 or i >= bag.size():
		return false
	bag.remove_at(i)
	changed = true
	return true

# ---------------------------------------------------------------- text

static func stat_text(key: String, value: float) -> String:
	var s: Array = STATS[key]
	var v: float = value * 100.0 if s[4] else value
	return "%s%s%s %s" % ["-" if s[5] else "+", _num(v, s[3]), "%" if s[4] else "", s[0]]

static func stat_delta(key: String, delta: float) -> String:
	var s: Array = STATS[key]
	var v: float = absf(delta * 100.0 if s[4] else delta)
	return "%s%s%s" % ["+" if delta > 0.0 else "-", _num(v, s[3]), "%" if s[4] else ""]

static func _num(v: float, dec: int) -> String:
	return str(int(roundf(v))) if dec == 0 else ("%." + str(dec) + "f") % v

## The lines of a tooltip (equipment_tooltip_lines): [text, colour, size], a line of the story with "book" behind. With `cmp` every value shows its
## difference; values only `cmp` has are lost ("entfaellt"), new ones say "(neu)".
static func tooltip(item: Dictionary, cmp = null, title: String = "") -> Array:
	var grey := Color8(170, 182, 196)
	var good := Color8(126, 224, 140)
	var L: Array = []
	if title != "":
		L.append([title, Color8(238, 207, 133), 14])
	L.append([item["name"], RARITY_COL[int(item["rarity"])], 22])
	L.append(["%s  |  %s  |  Stufe %d" % [RARITY[int(item["rarity"])], SLOT_LABEL[item["slot"]], int(item["ilvl"])], grey, 15])
	L.append(["", grey, 8])
	var keys: Array = (item["order"] as Array).duplicate()
	if cmp != null:
		for k in cmp["order"]:
			if not keys.has(k):
				keys.append(k)
	for k in keys:
		if not item["stats"].has(k):
			if cmp != null:
				L.append(["entfaellt: " + stat_text(k, float(cmp["stats"][k])), NOTE_BAD, 16])
			continue
		var a := float(item["stats"][k])
		var line := stat_text(k, a)
		var col := Color.WHITE
		if cmp != null:
			if not cmp["stats"].has(k):
				line += "   (neu)"
				col = good
			elif absf(a - float(cmp["stats"][k])) > 0.0001:
				var b := float(cmp["stats"][k])
				line += "   (%s)" % stat_delta(k, a - b)
				col = good if a > b else NOTE_BAD
		L.append([line, col, 16])
	if keys.is_empty():
		L.append(["Keine Werte", grey, 16])
	var tale := Story.item_entry(item["name"])        # eleven items carry a line of the story
	if not tale.is_empty():
		L.append(["", grey, 6])
		L.append([tale["text"], TALE_COL, 19, "book"])
	return L

# ---------------------------------------------------------------- keeping it

func snapshot() -> Dictionary:
	return {"worn": worn.duplicate(true), "bag": bag.duplicate(true)}

## Only items of the present values come back (equipment_item_valid); anything else is dropped.
static func valid(item) -> bool:
	if not (item is Dictionary) or not item.has("stats") or not (item["stats"] is Dictionary) or not SLOTS.has(item.get("slot", "")):
		return false
	for k in item["stats"]:
		if not STATS.has(k):
			return false
	return true

static func _clean(item: Dictionary) -> Dictionary:
	var it := item.duplicate(true)
	it["rarity"] = clampi(int(it.get("rarity", 0)), 0, 3)
	it["ilvl"] = maxi(1, int(it.get("ilvl", 1)))
	it["name"] = String(it.get("name", "?"))
	if not (it.get("order") is Array):
		it["order"] = it["stats"].keys()
	return it

func load_from(data: Dictionary, sim = null) -> void:
	var w = data.get("worn", {})
	if w is Dictionary:
		for s in SLOTS:
			if valid(w.get(s)) and w[s]["slot"] == s:
				worn[s] = _clean(w[s])
	var b = data.get("bag", [])
	if b is Array:
		for it in b:
			if bag.size() < BAG and valid(it):
				bag.append(_clean(it))
	rebuild(sim)
	changed = false
