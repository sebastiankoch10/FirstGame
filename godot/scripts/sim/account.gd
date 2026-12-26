class_name Account
extends RefCounted
## The account level (scripts/savegame of the GameMaker version, numbers unchanged): every collected particle adds its
## experience to the account at once, times the experience factor of the campaign level (level_def().xp_mult); level n
## costs 1500 + 400 * (n - 1) experience, and every level is a talent point for every class (savegame_points_total).
## A new level in a run shows at once (savegame_xp_add). The boss test changes no account (dev_session_active).
## Kept in its save game (Saves, package 6) with the levels done: the end boss of a level opens the next one
## (campaign_unlocked, campaign_level_cleared).
## Every heroine goes through the story for herself (user 26.12.2026): the levels done, her Zwischenlevel (Interlude) and
## the place where she stands belong to her class (`by`); experience, talent points and play time stay common.
## `cleared` is always that of the class in play (use), without a class the farthest of all.

const LEVEL_BASE := 1500.0        # experience of the first account level
const LEVEL_STEP := 400.0         # every further level costs this much more
const SAVE_INTERVAL := 20.0       # seconds between two writes while something changed (savegame_step)
const TOAST_COL := Color8(242, 206, 120)

var xp := 0.0                     # experience of the account, all runs
var bonus := 0                    # test points (savegame_bonus)
var runs := 0
var seconds := 0.0                # play time of all counted runs
var cleared := 0                  # levels done in a row: level i is open while i <= cleared
var klass := ""                   # the class in play (use); "": none chosen yet
var by := {}                      # class -> {"cleared", "inter": {level index as text: "open" | "won" | "lost"}, "at": the level she stands at, "beyond": in the Zwischenlevel behind it}
var created := ""
var last := ""                    # the time of the last write
var frozen := false               # the boss test: nothing goes to the account
var changed := false              # something to write (main.gd)
var save_timer := 0.0
# the open run
var run_open := true
var run_xp := 0.0
var run_level := 0                # her account level when the run began
var run_xp0 := 0.0

## Experience the account needs for level n in total (level 0 = 0).
static func level_total(n: int) -> float:
	return n * LEVEL_BASE + LEVEL_STEP * n * (n - 1) / 2.0

static func level_of(amount: float) -> int:
	var n := 0
	while level_total(n + 1) <= amount:
		n += 1
	return n

## [level, into, need]: experience inside the current level and its size, for bars.
static func progress_of(amount: float) -> Array:
	var n := level_of(amount)
	var t0 := level_total(n)
	return [n, amount - t0, level_total(n + 1) - t0]

func level() -> int:
	return level_of(xp)

## Talent points the account has earned so far (each class spends them in its own part of the net).
func points_total() -> int:
	return level_of(xp) + bonus

## A new run begins: what the end screen counts from here (savegame_run_begin).
func begin_run() -> void:
	run_open = true
	run_xp = 0.0
	run_xp0 = xp
	run_level = level_of(xp)

## Experience of collected particles (savegame_xp_add): `factor` is the experience factor of the campaign level.
func add(sim, amount: float, factor: float) -> void:
	if amount <= 0.0 or frozen or not run_open:
		return
	var gain := amount * factor
	var n0 := level_of(xp)
	xp += gain
	run_xp += gain
	changed = true
	var n1 := level_of(xp)
	if n1 > n0:
		sim.emit({"t": "account_level", "level": n1, "points": n1 - n0})

## The run is over, however it ended (savegame_run_end): it counts once, a run without time and experience not at all.
## count 0: its last part, the Zwischenlevel; the run itself has counted at the end of its level.
## Returns {xp, xp0, xp1, level0, level1, points} for the end screen.
func end_run(run_seconds: float, count: int = 1) -> Dictionary:
	if run_open:
		run_open = false
		if not frozen and (run_seconds >= 1.0 or run_xp > 0.0):
			runs += count
			seconds += run_seconds
			changed = true
	return summary()

func summary() -> Dictionary:
	var l1 := level_of(xp)
	return {"xp": run_xp, "xp0": run_xp0, "xp1": xp, "level0": run_level, "level1": l1, "points": l1 - run_level}

## Time to write (savegame_step): every 20 seconds while something changed.
func due(dt: float) -> bool:
	if not changed:
		save_timer = 0.0
		return false
	save_timer += dt
	return save_timer >= SAVE_INTERVAL

func snapshot() -> Dictionary:
	changed = false
	save_timer = 0.0
	_keep()
	return {"xp": xp, "bonus": bonus, "runs": runs, "seconds": seconds, "cleared": _farthest(), "by": by.duplicate(true), "created": created, "last": last}

## Reads a written account; a broken or missing file gives an empty one.
func load_from(data: Dictionary) -> void:
	xp = maxf(0.0, float(data.get("xp", 0.0)))
	bonus = maxi(0, int(data.get("bonus", 0)))
	runs = maxi(0, int(data.get("runs", 0)))
	seconds = maxf(0.0, float(data.get("seconds", 0.0)))
	by = {}
	var each: Dictionary = data.get("by", {}) if data.get("by") is Dictionary else {}
	for k: String in Saves.CLASSES:                # an account from before counts its levels for every heroine
		var one: Dictionary = each.get(k, {}) if each.get(k) is Dictionary else {}
		var inter := {}
		var from: Dictionary = one.get("inter", {}) if one.get("inter") is Dictionary else {}
		for i in from:
			if String(from[i]) in ["open", "won", "lost"]:
				inter[String(i)] = String(from[i])
		by[k] = {"cleared": clampi(int(one.get("cleared", data.get("cleared", 0))), 0, Campaign.count()), "inter": inter,
			"at": clampi(int(one.get("at", -1)), -1, Campaign.count() - 1), "beyond": bool(one.get("beyond", false))}
	cleared = _own()["cleared"] if klass != "" else _farthest()
	created = String(data.get("created", ""))
	last = String(data.get("last", ""))
	changed = false
	begin_run()

## Level i can be chosen (campaign_unlocked): the first always, the others once the end boss of the level before
## fell in this save game; `dev` (test mode, boss test) may enter every level.
func unlocked(i: int, dev: bool = false) -> bool:
	return i <= 0 or dev or i <= cleared

## The end boss of level i fell (campaign_level_cleared): the next level opens. A level entered ahead of the
## campaign (a start with campaign=) moves nothing, nor does the boss test. True when a next level exists.
func clear_level(i: int) -> bool:
	if frozen or i + 1 <= cleared or i > cleared:
		return false
	cleared = i + 1
	changed = true
	return i + 1 < Campaign.count()

# ---------------------------------------------------------------- the way of one heroine

## The heroine whose way counts from here on (Sim.set_class, the title): `cleared` is hers.
func use(name: String) -> void:
	_keep()
	klass = name
	if name != "":
		cleared = _own()["cleared"]

func _own(name: String = klass) -> Dictionary:
	if not by.has(name):
		by[name] = {"cleared": 0, "inter": {}, "at": -1, "beyond": false}
	return by[name]

## What was done goes to her entry; done without a class (tests) it is every heroine's.
func _keep() -> void:
	if klass != "":
		_own()["cleared"] = cleared
	elif cleared > _farthest():
		for k: String in Saves.CLASSES:
			_own(k)["cleared"] = cleared

func _farthest() -> int:
	var n := 0
	for k in by:
		n = maxi(n, int(by[k]["cleared"]))
	return n

## The levels a heroine has done.
func cleared_of(name: String) -> int:
	return cleared if name == klass else int(_own(name)["cleared"])

## Her Zwischenlevel behind level i: "" its level was never won, "open" it waits for the build that won the level,
## "won", "lost".
func inter_of(i: int, name: String = klass) -> String:
	return String((_own(name)["inter"] as Dictionary).get(str(i), ""))

## A victory stays, whatever comes after it.
func set_inter(i: int, state: String) -> void:
	var I: Dictionary = _own()["inter"]
	if frozen or klass == "" or I.get(str(i), "") in ["won", state]:
		return
	I[str(i)] = state
	changed = true

## She enters level i (beyond: the Zwischenlevel behind it): there she stands on the map until she goes on.
func went(i: int, beyond: bool = false) -> void:
	if frozen or klass == "":
		return
	var o := _own()
	o["at"] = i
	o["beyond"] = beyond
	changed = true

## Where a heroine stands on the map: {"level", "beyond"}; one who never set out stands at her farthest open level.
func place_of(name: String) -> Dictionary:
	var o := _own(name)
	return {"level": int(o["at"]) if int(o["at"]) >= 0 else mini(cleared_of(name), Campaign.count() - 1), "beyond": bool(o["beyond"])}

## Play time as "3 h 12 min" (savegame_time_text).
static func time_text(s: float) -> String:
	var m := int(s / 60.0)
	@warning_ignore("integer_division")
	return "%d h %d min" % [m / 60, m % 60] if m >= 60 else "%d min" % m
