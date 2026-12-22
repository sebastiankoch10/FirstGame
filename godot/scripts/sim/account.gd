class_name Account
extends RefCounted
## The account level (scripts/savegame of the GameMaker version, numbers unchanged): every collected particle adds its
## experience to the account at once, times the experience factor of the campaign level (level_def().xp_mult); level n
## costs 1500 + 400 * (n - 1) experience, and every level is a talent point for every class (savegame_points_total).
## A new level in a run shows at once (savegame_xp_add). The boss test changes no account (dev_session_active).
## Kept in its save game (Saves, package 6) with the levels done: the end boss of a level opens the next one
## (campaign_unlocked, campaign_level_cleared).

const LEVEL_BASE := 1500.0        # experience of the first account level
const LEVEL_STEP := 400.0         # every further level costs this much more
const SAVE_INTERVAL := 20.0       # seconds between two writes while something changed (savegame_step)
const TOAST_COL := Color8(242, 206, 120)

var xp := 0.0                     # experience of the account, all runs
var bonus := 0                    # test points (savegame_bonus)
var runs := 0
var seconds := 0.0                # play time of all counted runs
var cleared := 0                  # levels done in a row: level i is open while i <= cleared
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
## Returns {xp, xp0, xp1, level0, level1, points} for the end screen.
func end_run(run_seconds: float) -> Dictionary:
	if run_open:
		run_open = false
		if not frozen and (run_seconds >= 1.0 or run_xp > 0.0):
			runs += 1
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
	return {"xp": xp, "bonus": bonus, "runs": runs, "seconds": seconds, "cleared": cleared, "created": created, "last": last}

## Reads a written account; a broken or missing file gives an empty one.
func load_from(data: Dictionary) -> void:
	xp = maxf(0.0, float(data.get("xp", 0.0)))
	bonus = maxi(0, int(data.get("bonus", 0)))
	runs = maxi(0, int(data.get("runs", 0)))
	seconds = maxf(0.0, float(data.get("seconds", 0.0)))
	cleared = clampi(int(data.get("cleared", 0)), 0, Campaign.count())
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

## Play time as "3 h 12 min" (savegame_time_text).
static func time_text(s: float) -> String:
	var m := int(s / 60.0)
	@warning_ignore("integer_division")
	return "%d h %d min" % [m / 60, m % 60] if m >= 60 else "%d min" % m
