extends RefCounted
## Tests of the buffs (K81 package 6, Teil 3c; scripts/buffs of the GameMaker version, K78): what works on the heroine
## in the order of the bar (timed and charged, lasting, debuffs), the abilities carried as passives with their shield
## points, Lichtschwingen, Unverwundbar, the special and key nodes of the talents, regeneration and healing of the
## equipment, poison and roots, the full time of a sign, the rows of the HUD and the status tab and the hint.

var T

func run_all(runner) -> void:
	T = runner
	test_list()
	test_talents()
	test_layout()
	test_tip()

func _form(s: Sim, key: String) -> Form:
	for id in Abilities.pool():
		if Abilities.make(id).key == key and not AbilityData.is_active(id):
			return s.abilities.give(s, id)
	return null

func _keys(L: Array) -> Array:
	return L.map(func(o): return o["key"])

func test_list() -> void:
	var s := Sim.new(Campaign.DEFAULT, 1)
	var none := Buffs.list(s).is_empty()
	var sh := _form(s, "schild")
	sh.cur = 0.0
	var plain := Buffs.list(s)
	var lasting: bool = plain.size() == 1 and plain[0]["kind"] == 1 and plain[0]["n"] == 0
	sh.cur = 15.2
	s.hero.poison_time = 4.0
	s.hero.poison_dps = 2.5
	s.hero.root_time = 1.0
	s.reactions.wings_until = s.time + 3.0
	s.hero.guard_time = 1.0
	s.hero.regen = 0.25
	var L := Buffs.list(s)
	var kinds: Array = L.map(func(o): return o["kind"])
	var ordered := kinds == [0, 0, 0, 1, 2, 2]
	var shield: Dictionary = L[0]
	var poison: Dictionary = L[4]
	var ok: bool = ordered and shield["key"] == "p%d" % sh.id and shield["n"] == 16 and shield["text"].contains("16 Schaden") \
		and _keys(L) == ["p%d" % sh.id, "wings", "guard", "regen", "poison", "root"] and poison["text"] == "Du verlierst 2,5 Leben pro Sekunde." \
		and poison["src"] == "Gegner" and L[2]["d"] == 1.5 and L[3]["text"] == "+0,25 Leben pro Sekunde."
	T.check("buffs: a shield that stands is charged with its points, else the passive lasts; the bar runs timed, lasting, debuffs (buff_list)",
		none and lasting and ok, str(_keys(L)) + " " + str(kinds))
	var d0: float = L[1]["d"]
	s.reactions.wings_until = s.time + 1.0
	var d1: float = Buffs.list(s)[1]["d"]
	s.reactions.wings_until = s.time + 5.0
	var d2: float = Buffs.list(s)[1]["d"]
	T.check("buffs: a sign without a full time takes the longest time seen while it stands", d0 == 3.0 and d1 == 3.0 and d2 == 5.0, "%f %f %f" % [d0, d1, d2])
	s.gear.worn["ring"] = {"slot": "ring", "rarity": 1, "ilvl": 1, "stats": {"heal_pct": 0.12}, "name": "Test", "order": []}
	s.gear.rebuild(s)
	var heal: Array = Buffs.list(s).filter(func(o): return o["key"] == "eqheal")
	T.check("buffs: healing of the equipment lasts with the sign of the item that carries it (buff_item_icon)",
		heal.size() == 1 and heal[0]["text"].contains("12 %") and (heal[0]["icon"] as Texture2D).resource_path.contains("eqi_ring_"), str(heal))

func test_talents() -> void:
	var s := Sim.new(Campaign.DEFAULT, 1)
	var nodes := Buffs.talent_nodes()
	var kinds_ok := not nodes.is_empty() and nodes.all(func(n): return n["kind"] == "notable" or n["kind"] == "keystone")
	s.talents.learned = {"g_last": true, "g_despair": true}
	var keystone := ""
	for n in nodes:
		if n["kind"] == "keystone" and String(n["downside"]) != "":
			keystone = n["id"]
			break
	s.talents.learned[keystone] = true
	var L := Buffs.list(s)
	var has := _keys(L).has("tg_last") and _keys(L).has("tg_despair") and _keys(L).has("t" + keystone)
	var key: Dictionary = L.filter(func(o): return o["key"] == "t" + keystone)[0]
	var down: bool = key["text"].contains("Nachteil:") and key["src"] == "Schluesselknoten"
	s.hero.last_stand_used = true
	s.hero.despair = true
	s.hero.hp = s.hero.max_hp * 0.2
	var L2 := Buffs.list(s)
	var despair: Dictionary = L2.filter(func(o): return o["key"] == "tg_despair")[0]
	T.check("buffs: the special and key nodes she learned last (a key node with its downside); Notwehr is active below its line, a spent Ueberlebenswille is gone",
		kinds_ok and has and down and not _keys(L2).has("tg_last") and despair["kind"] == 0, "%s %s %s" % [has, down, str(_keys(L2))])

func test_layout() -> void:
	var L: Array = []
	for i in 10:
		L.append(Buffs.make("b%d" % i, 0, "B", "", "", null, 5.0 if i == 0 else -1.0))
	for i in 3:
		L.append(Buffs.make("l%d" % i, 1, "L", "", "", null))
	L.append(Buffs.make("d", 2, "D", "", "", null, 2.0))
	var x1 := Hud.MAP_FX - 18.0
	var P := Buffs.hud_layout(L, x1)
	var first: Rect2 = P[0][1]
	var ninth: Rect2 = P[8][1]
	var last: Rect2 = P[13][1]
	var row2_y := ninth.position.y
	var right := P.all(func(e): return (e[1] as Rect2).end.x <= x1 and (e[1] as Rect2).position.x > 900.0)
	var gap_ok: bool = absf((P[10][1] as Rect2).end.x - ((P[9][1] as Rect2).position.x - Buffs.GAP - 10.0)) < 0.01
	T.check("buffs: the HUD sets eight signs a row from the minimap to the left, a gap before the lasting ones, the debuffs in a row of their own (buff_hud_draw)",
		first.end.x == x1 and row2_y > first.end.y + 30.0 and ninth.end.x == x1 and last.position.y > row2_y and last.end.x == x1 and right and gap_ok,
		"%s %s %s" % [first, ninth, last])
	var s := Sim.new(Campaign.DEFAULT, 1)
	var M := PauseMenu.new()
	M.sim = s
	var B := M.buff_area()
	var Q := Buffs.menu_layout(L, B.position.x, B.position.y, B.size.x)
	var inside := Q.all(func(e): return (e[1] as Rect2).position.x >= B.position.x and (e[1] as Rect2).end.x <= B.end.x and (e[1] as Rect2).end.y <= B.end.y)
	var below := B.position.y > PauseMenu.AREA.position.y + 620.0 and B.end.x <= PauseMenu.AREA.position.x + 420.0
	T.check("buffs: on the status tab the signs stand in rows under her values, inside her card (buff_menu_draw)", inside and below, str(B))
	M.icons.free()
	M.free()

func test_tip() -> void:
	var a := Buffs.tip_lines(Buffs.make("x", 1, "Regeneration", "Text", "Talente", null))
	var b := Buffs.tip_lines(Buffs.make("y", 2, "Gift", "Text", "Gegner", null, 4.4))
	var c := Buffs.tip_lines(Buffs.make("z", 0, "Schild", "Text", "Faehigkeit", null, -1.0, 0.0, 16))
	T.check("buffs: the hint names it, says what it does, where it comes from and how long it lasts (buff_tip_draw)",
		a[2] == "Talente | dauerhaft" and b[2] == "Gegner | noch 4 s" and c[2] == "Faehigkeit" and Buffs.time_text(2.27) == "2,3" and Buffs.time_text(7.6) == "8",
		"%s %s %s %s" % [a[2], b[2], c[2], Buffs.time_text(2.27)])
