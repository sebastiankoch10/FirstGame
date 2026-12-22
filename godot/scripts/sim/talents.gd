class_name Talents
extends RefCounted
## The talent net (K80, package 4 of K81; docs/Design/Progression & Builds.md): one net for every class as in Path of
## Exile 2, every class starts at its own point (godot/data/talent_net.json, written by tests/tools/godot/talent_net.py).
## A talent point buys one node next to the start or to a learned node; a far node can be bought with the whole way to
## it at once, or planned first and learned later. A node is given back when everything else stays joined to the start
## and the auto-hit stages keep the net points they ask for. The class tree beside the net holds the auto-hit stages
## in their order (weapon_hits_unlocked, scripts/talents of the GameMaker version); each asks for talent points spent in
## the net before, as many as GameMaker's small nodes in front of it, so the stages come at the same account levels.
## The points come from the account level (Account.points_total), each class spends them on its own (talent_account_sync).

const DATA_PATH := "res://data/talent_net.json"
const ACT_POINTS := [25, 50, 75]   # talent_act_points: what a save game has at the end of act 1, 2 and 3 (estimate)

static var _data := {}
static var _adj := {}
static var _by_id := {}

var klass := "samurai"
var learned := {}                  # node id -> true (the net)
var tree := 0                      # learned stages of the class tree, in their order
var plan: Array = []               # planned node ids (not bought)
var cache := {}                    # value key -> sum of learned nodes and stages
var changed := false               # something to write (main.gd)
var note := ""                     # why the last change was refused (the window shows it)
var refunded := false              # a written net of an older version gave its points back

static func data() -> Dictionary:
	if _data.is_empty():
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
		_data = parsed if parsed is Dictionary else {"version": 0, "starts": {}, "nodes": [], "links": [], "trees": {}}
		for n in _data["nodes"]:
			_by_id[n["id"]] = n
			_adj[n["id"]] = []
		for l in _data["links"]:
			_adj[l[0]].append(l[1])
			_adj[l[1]].append(l[0])
	return _data

static func node(id: String) -> Dictionary:
	data()
	return _by_id.get(id, {})

static func neighbours(id: String) -> Array:
	data()
	return _adj.get(id, [])

static func version() -> int:
	return int(data()["version"])

func start_id() -> String:
	return String(data()["starts"].get(klass, ""))

## The class tree of her class: [{id, name, stats, need, text, icon}] in its order.
func stages() -> Array:
	return data()["trees"].get(klass, [])

func spent_net() -> int:
	return learned.size()

func spent() -> int:
	return learned.size() + tree

func points_free(sim) -> int:
	return sim.account.points_total() - spent()

func stat(key: String) -> float:
	return float(cache.get(key, 0.0))

func is_learned(id: String) -> bool:
	return id == start_id() or learned.has(id)

## Auto hits of the weapon (weapon_hits_unlocked): hit 1 is free, the first stages add hits 2 and 3, then 4 to 6 and 7 to 9.
func hits() -> int:
	if stat("weapon_flow") > 0.0:
		return 9 if stat("weapon_nine") > 0.0 else 6
	return clampi(1 + roundi(stat("weapon_hit")), 1, 3)

## The group of a stage (a large node of the template with its ranks): "k_core_2" -> "k_core".
static func group_of(stage_id: String) -> String:
	if stage_id.ends_with("_1") or stage_id.ends_with("_2"):
		return stage_id.substr(0, stage_id.length() - 2)
	return stage_id

## The group of a family of her class: "core", "flow", "form2", "form3" -> "k_core" ...
func group_id(family: String) -> String:
	return ("m_" if klass == "mage" else "k_") + family

## The groups of her class tree in their order.
func groups() -> Array:
	var out: Array = []
	for s in stages():
		var g := group_of(String(s["id"]))
		if not out.has(g):
			out.append(g)
	return out

## All ranks of a group learned (talent_big_reached): only then it plays its element version.
func reached(group: String) -> bool:
	var st := stages()
	var any := false
	for i in st.size():
		if group_of(String(st[i]["id"])) == group:
			any = true
			if i >= tree:
				return false
	return any

## The group that owns auto hit k (talent_big_for_hit): 1-3 the first, 4-6 the second, 7-9 the finale.
func group_for_hit(k: int) -> String:
	if k <= 0:
		return ""
	return group_id("core" if k <= 3 else ("flow" if k <= 6 else "form3"))

## Rank of a stage family (talent_rank): "form2" (the charge) or "form3" (the finale / hits 7-9).
func rank(family: String) -> int:
	return roundi(stat({"form2": "combo_charge", "form3": "weapon_nine", "core": "weapon_hit", "flow": "weapon_flow"}[family]))

func set_class(name: String) -> void:
	klass = name
	learned = {}
	tree = 0
	plan = []
	cache = {}

## Sums the values of the learned nodes and stages and lets the run take them (talent_net_sync, apply_passives).
func rebuild(sim) -> void:
	var c := {}
	for id in learned:
		for k in node(id).get("stats", {}):
			c[k] = float(c.get(k, 0.0)) + float(node(id)["stats"][k])
	var st := stages()
	for i in mini(tree, st.size()):
		for k in st[i]["stats"]:
			c[k] = float(c.get(k, 0.0)) + float(st[i]["stats"][k])
	cache = c
	if sim != null:
		sim.refresh_stats()

# ---------------------------------------------------------------- the net
## Why the node cannot be learned now; "" when it can (talent_node_block_reason).
func learn_reason(sim, id: String) -> String:
	var n := node(id)
	if n.is_empty() or n["kind"] == "start":
		return "Kein Knoten"
	if is_learned(id):
		return "Schon gelernt"
	if points_free(sim) < 1:
		return "Kein freier Talentpunkt"
	for m in neighbours(id):
		if is_learned(m):
			return ""
	return "Nicht verbunden: nur neben einem gelernten Knoten"

func learn(sim, id: String) -> bool:
	note = learn_reason(sim, id)
	if note != "":
		return false
	learned[id] = true
	plan.erase(id)
	changed = true
	rebuild(sim)
	sim.emit({"t": "talent_learn", "id": id})
	return true

## Why the node cannot be given back; "" when it can (talent_node_refund_block_reason).
func unlearn_reason(id: String) -> String:
	if not learned.has(id):
		return "Nicht gelernt"
	var need := 0
	var st := stages()
	for i in mini(tree, st.size()):
		need = maxi(need, int(st[i]["need"]))
	if learned.size() - 1 < need:
		return "Die Stufen der Klasse brauchen %d Punkte im Netz" % need
	# everything else must stay joined to the start
	var seen := {start_id(): true}
	var todo: Array = [start_id()]
	while not todo.is_empty():
		for m in neighbours(todo.pop_back()):
			if m != id and learned.has(m) and not seen.has(m):
				seen[m] = true
				todo.append(m)
	if seen.size() - 1 < learned.size() - 1:
		return "Andere Knoten haengen daran"
	return ""

func unlearn(sim, id: String) -> bool:
	note = unlearn_reason(id)
	if note != "":
		return false
	learned.erase(id)
	changed = true
	rebuild(sim)
	sim.emit({"t": "talent_unlearn", "id": id})
	return true

## The shortest way from what she has to the node: the nodes still to buy, nearest first, the node last; empty when it
## is learned or unreachable (talent_net_path). `also` counts as learned (a plan grows from itself).
func path_to(id: String, also: Array = []) -> Array:
	if node(id).is_empty() or is_learned(id) or node(id)["kind"] == "start":
		return []
	var from := {}
	var todo: Array = []
	for s in [start_id()] + learned.keys() + also:
		from[s] = ""
		todo.append(s)
	var head := 0
	while head < todo.size():
		var cur: String = todo[head]
		head += 1
		if cur == id:
			break
		for m in neighbours(cur):
			if not from.has(m) and node(m)["kind"] != "start":
				from[m] = cur
				todo.append(m)
	if not from.has(id):
		return []
	var out: Array = []
	var c := id
	while from[c] != "":
		out.push_front(c)
		c = from[c]
	return out

## Buys the whole way to a node at once, or nothing when the points do not reach (a click on a far node).
func learn_path(sim, id: String) -> bool:
	var p := path_to(id)
	if p.is_empty():
		note = "Schon gelernt" if is_learned(id) else "Kein Weg"
		return false
	if p.size() > points_free(sim):
		note = "Der Weg kostet %d Talentpunkte, frei sind %d" % [p.size(), points_free(sim)]
		return false
	for n in p:
		learned[n] = true
		plan.erase(n)
	changed = true
	rebuild(sim)
	sim.emit({"t": "talent_learn", "id": id, "n": p.size()})
	return true

## Plans the way to a node (nothing is bought); a planned node clicked again leaves the plan with what hangs on it.
func toggle_plan(id: String) -> void:
	if plan.has(id):
		plan.erase(id)
		# what is no longer joined to her nodes through the plan leaves it too
		var keep := {}
		var todo: Array = [start_id()] + learned.keys()
		for s in todo:
			keep[s] = true
		while not todo.is_empty():
			for m in neighbours(todo.pop_back()):
				if plan.has(m) and not keep.has(m):
					keep[m] = true
					todo.append(m)
		plan = plan.filter(func(p): return keep.has(p))
	else:
		for p in path_to(id, plan):
			if not plan.has(p):
				plan.append(p)
	changed = true

## Learns the planned nodes in their order, as far as the points reach; how many it learned.
func learn_plan(sim) -> int:
	var n := 0
	var progress := true
	while progress and points_free(sim) > 0:
		progress = false
		for p in plan.duplicate():
			if learn_reason(sim, p) == "":
				learned[p] = true
				plan.erase(p)
				n += 1
				progress = true
				if points_free(sim) <= 0:
					break
	if n > 0:
		changed = true
		rebuild(sim)
		sim.emit({"t": "talent_learn", "id": "", "n": n})
	else:
		note = "Nichts im Plan ist erreichbar" if not plan.is_empty() else "Kein Plan"
	return n

# ---------------------------------------------------------------- the class tree
## Why the stage cannot be learned now; "" when it can. The stages come in their order, each asks for net points.
func stage_reason(sim, i: int) -> String:
	var st := stages()
	if i < 0 or i >= st.size():
		return "Keine Stufe"
	if i < tree:
		return "Schon gelernt"
	if i > tree:
		return "Zuerst: " + String(st[tree]["name"])
	if spent_net() < int(st[i]["need"]):
		return "Braucht %d Punkte im Netz (bisher %d)" % [int(st[i]["need"]), spent_net()]
	if points_free(sim) < 1:
		return "Kein freier Talentpunkt"
	return ""

func learn_stage(sim, i: int) -> bool:
	note = stage_reason(sim, i)
	if note != "":
		return false
	tree += 1
	changed = true
	rebuild(sim)
	sim.emit({"t": "talent_stage", "i": i, "name": stages()[i]["name"]})
	return true

## Only the last learned stage can be given back.
func unlearn_stage(sim, i: int) -> bool:
	if i != tree - 1 or tree <= 0:
		note = "Nur die letzte Stufe kann zurueck"
		return false
	tree -= 1
	changed = true
	rebuild(sim)
	sim.emit({"t": "talent_unlearn", "id": stages()[i]["id"]})
	return true

## Everything back (talent_respec).
func respec(sim) -> void:
	learned = {}
	tree = 0
	changed = true
	rebuild(sim)

# ---------------------------------------------------------------- bots and tests
## Spends the free points as the bots of GameMaker do (talent_bot_invest): the next stage of the class whenever it can
## be learned, otherwise the learnable node nearest to her start, nodes of her class first.
func bot_invest(sim) -> void:
	var guard := 0
	while points_free(sim) > 0 and guard < 600:
		guard += 1
		if stage_reason(sim, tree) == "":
			tree += 1
			continue
		if not _bot_node(sim):
			break
	changed = true
	rebuild(sim)

## One node as a bot buys it: the learnable one nearest her start, nodes of her class first, keystones last.
func _bot_node(sim) -> bool:
	var best := ""
	var best_key := []
	var sx: float = node(start_id()).get("x", 0.0)
	var sy: float = node(start_id()).get("y", 0.0)
	for id in _by_id:
		if learn_reason(sim, id) != "":
			continue
		var n := node(id)
		var key := [0 if n["klass"] == klass else 1, 1 if n["kind"] == "keystone" else 0, snappedf(Vector2(n["x"] - sx, n["y"] - sy).length(), 0.1), id]
		if best == "" or key < best_key:
			best = id
			best_key = key
	if best == "":
		return false
	learned[best] = true
	return true

## Tests: the stages up to n hits without the net points they ask for and without points, so no value of the net
## changes the numbers under test.
func force_hits(sim, n: int) -> void:
	tree = 0
	rebuild(null)
	while hits() < n and tree < stages().size():
		tree += 1
		rebuild(null)
	rebuild(sim)

## Tests and the boss test: learns the stages, and the net points nearest her start they ask for, until her weapon has
## n hits; missing points come as test points of the account.
func open_hits(sim, n: int) -> void:
	var guard := 0
	while hits() < n and tree < stages().size() and guard < 200:
		guard += 1
		if points_free(sim) < 1:
			sim.account.bonus += 1
		if stage_reason(sim, tree) == "":
			tree += 1
			rebuild(null)
		elif not _bot_node(sim):
			break
	changed = true
	rebuild(sim)

## A test preset (talent_test_preset): stage 1-3 the points of the end of act 1, 2 or 3, 4 every node; test points of
## the account carry them, a real account is not touched (the account of a test run lives in memory). Without `invest`
## the points stay free for her to spend (the run from minute X: "Selbst verteilen").
func preset(sim, stage: int, invest: bool = true) -> void:
	learned = {}
	tree = 0
	var want: int = (data()["nodes"].size() - 2 + stages().size()) if stage >= 4 else int(ACT_POINTS[clampi(stage, 1, 3) - 1])
	sim.account.bonus = maxi(0, want - sim.account.level())
	if invest:
		bot_invest(sim)
	else:
		changed = true
		rebuild(sim)

# ---------------------------------------------------------------- keeping it
func snapshot() -> Dictionary:
	changed = false
	var ids := learned.keys()
	ids.sort()
	return {"version": version(), "klass": klass, "nodes": ids, "tree": tree, "plan": plan.duplicate()}

## Reads written talents; unknown nodes, nodes cut off from the start and more than the points allow fall away; a net
## of an older version gives every point back once (talent_load).
func load_from(data_in: Dictionary, sim) -> void:
	learned = {}
	tree = 0
	plan = []
	refunded = false
	if data_in.is_empty():
		rebuild(sim)
		return
	if int(data_in.get("version", -1)) != version():
		refunded = data_in.get("nodes", []) is Array and not (data_in.get("nodes", []) as Array).is_empty()
		changed = refunded
		rebuild(sim)
		return
	var want := {}
	for id in data_in.get("nodes", []):
		if node(String(id)).get("kind", "start") != "start":
			want[String(id)] = true
	# keep what is joined to the start
	var todo: Array = [start_id()]
	while not todo.is_empty():
		for m in neighbours(todo.pop_back()):
			if want.has(m) and not learned.has(m):
				learned[m] = true
				todo.append(m)
	tree = clampi(int(data_in.get("tree", 0)), 0, stages().size())
	while tree > 0 and spent_net() < int(stages()[tree - 1]["need"]):
		tree -= 1
	for id in data_in.get("plan", []):
		if not node(String(id)).is_empty() and not learned.has(String(id)):
			plan.append(String(id))
	if spent() > sim.account.points_total():
		learned = {}
		tree = 0
		refunded = true
	changed = refunded
	rebuild(sim)

## The text of a value with amount v, as the node texts write it (talent_net.py fmt): the window sums them.
static func value_text(key: String, v: float) -> String:
	var row: Array = data().get("values", {}).get(key, [key + " {v}", "num"])
	var text: String = row[0]
	var kind: String = row[1]
	if kind == "flag":
		return text
	var s := ""
	if kind == "pct" or kind == "more":
		var n := v * 100.0
		s = str(roundi(n)) if absf(n - roundf(n)) < 0.000001 else ("%.1f" % n).replace(".", ",")
		if kind == "more" and v > 0.0:
			s = "+" + s
	elif kind == "secv":
		s = ("%.1f" % v).replace(".", ",")
	else:
		s = str(roundi(v)) if absf(v - roundf(v)) < 0.000001 else ("%.2f" % v).rstrip("0").replace(".", ",")
	return text.replace("{v}", s)
