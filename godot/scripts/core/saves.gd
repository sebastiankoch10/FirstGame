class_name Saves
extends RefCounted
## Three save games (savegame of the GameMaker version, K81 package 6): saved by themselves, there is no save button.
## A slot holds the account (experience, runs, play time, test points, the levels done), the talents and the
## equipment of every class and the element account, each in its file under user://slot<N>/. The files of the time
## before the slots (packages 4 and 5: user://account.json and the others) become slot 1 once (savegame_adopt_old);
## they stay where they are. What the title chose for the next run lies in `launch`.

const SLOTS := 3
const ACCOUNT := "account.json"
const ELEMENTS := "elements.json"
const STORY := "story.json"       # the sentences of the story it has found (Story)
const RUN := "run.json"           # the run that was left, for "Spiel fortsetzen" (RunSave, K74); since 26.12.2026 every
                                  # heroine has one of her own (run_file), a file of before is still read
const CLASSES := ["samurai", "mage"]
## The files of a slot that came before the slots: the same names in user:// itself.
const OLD := ["account.json", "elements.json", "talents_samurai.json", "talents_mage.json", "gear_samurai.json", "gear_mage.json"]
const ADOPTED := "slots_adopted"   # written once the old files were taken: a deleted slot 1 does not come back

static var root := "user://"      # where the slots lie (the tests use a folder of their own)
static var slot := 1              # the save game in play
static var launch := {}           # the run the title chose: {class, level}; empty for a start with options
static var from_title := false    # the game came from the title: its end leads back there
static var note := ""             # what the title says once when it opens (a run that was kept)

static func dir(n: int = slot) -> String:
	return "%sslot%d" % [root, n]

static func path(file: String, n: int = slot) -> String:
	return "%s/%s" % [dir(n), file]

static func talents_file(klass: String) -> String:
	return "talents_%s.json" % klass

static func gear_file(klass: String) -> String:
	return "gear_%s.json" % klass

## A file of the slot; nothing or a broken file gives an empty one.
static func read(file: String, n: int = slot) -> Dictionary:
	return read_path(path(file, n))

static func read_path(p: String) -> Dictionary:
	if not FileAccess.file_exists(p):
		return {}
	var j := JSON.new()            # quietly: a broken file is no error of the game
	if j.parse(FileAccess.get_file_as_string(p)) != OK:
		return {}
	return j.data if j.data is Dictionary else {}

static func write(file: String, data: Dictionary, n: int = slot) -> void:
	DirAccess.make_dir_recursive_absolute(dir(n))
	var f := FileAccess.open(path(file, n), FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data))

static func exists(n: int) -> bool:
	return FileAccess.file_exists(path(ACCOUNT, n))

## What the title shows of a slot without loading it (savegame_peek): {exists, level, runs, seconds, last, cleared,
## name (what the story calls it, empty before its end)}.
static func peek(n: int) -> Dictionary:
	if n == 1:
		adopt_old()                     # the card of slot 1 shows the game from before the slots
	if not exists(n):
		return {"exists": false, "level": 0, "runs": 0, "seconds": 0.0, "last": "", "cleared": 0, "name": ""}
	var a := read(ACCOUNT, n)
	return {"exists": true, "level": Account.level_of(float(a.get("xp", 0.0))), "runs": int(a.get("runs", 0)),
		"seconds": float(a.get("seconds", 0.0)), "last": String(a.get("last", "")), "cleared": int(a.get("cleared", 0)),
		"name": String(read(STORY, n).get("name", ""))}

## What a save game is called: "Spielstand n", or the name she gave at the end of the story.
static func title(given: String, n: int = slot) -> String:
	return given if given != "" else "Spielstand %d" % n

## Make slot n the save game in play (savegame_select): an empty slot starts a new game; slot 1 takes the files of
## the time before the slots once.
static func select(n: int) -> void:
	slot = clampi(n, 1, SLOTS)
	if exists(slot):
		return
	if slot == 1:
		adopt_old()
	if not exists(slot):
		var a := Account.new()
		a.created = stamp()
		write(ACCOUNT, a.snapshot())

static func adopt_old() -> void:
	if FileAccess.file_exists(root + ADOPTED):
		return
	var any := false
	for f in OLD:
		any = any or FileAccess.file_exists(root + f)
	if any and not exists(1):
		DirAccess.make_dir_recursive_absolute(dir(1))
		for f in OLD:
			var old: String = root + f
			if FileAccess.file_exists(old):
				DirAccess.copy_absolute(old, path(f, 1))
	DirAccess.make_dir_recursive_absolute(root)
	var mark := FileAccess.open(root + ADOPTED, FileAccess.WRITE)
	if mark != null:
		mark.store_string("the files of user:// itself became slot 1 (K81 package 6)")

## Delete a slot for good (savegame_delete: only from the title, after the player confirmed it).
static func delete(n: int) -> void:
	var d := DirAccess.open(dir(n))
	if d == null:
		return
	for f in d.get_files():
		d.remove(f)
	DirAccess.remove_absolute(dir(n))

static func run_file(klass: String) -> String:
	return "run_%s.json" % klass

## The files of slot n that may hold a saved run of this class ("": of any).
static func _run_files(n: int, klass: String) -> Array:
	var out: Array = []
	for f: String in [RUN] + CLASSES.map(run_file):
		if FileAccess.file_exists(path(f, n)) and (klass == "" or String(read(f, n).get("cls", "")) == klass):
			out.append(f)
	return out

## The saved run of slot n (run_resume_read): its data, or empty without one or with a file of another version. Every
## heroine has one; without a class the one written last.
static func run_read(n: int = slot, klass: String = "") -> Dictionary:
	var best := {}
	var at := -1
	for f: String in _run_files(n, klass):
		var S := read(f, n)
		var t := FileAccess.get_modified_time(path(f, n))
		if RunSave.valid(S) and t >= at:
			best = S
			at = t
	return best

static func run_exists(n: int = slot, klass: String = "") -> bool:
	return not run_read(n, klass).is_empty()

## Keeps a run for its heroine; one of hers from before goes.
static func run_write(S: Dictionary, n: int = slot) -> void:
	for f: String in _run_files(n, String(S["cls"])):
		if f != run_file(String(S["cls"])):
			DirAccess.remove_absolute(path(f, n))
	write(run_file(String(S["cls"])), S, n)

## The run of a class goes; without a class the one run_read finds.
static func run_delete(n: int = slot, klass: String = "") -> void:
	if klass == "":
		klass = String(run_read(n).get("cls", ""))
	for f: String in _run_files(n, klass):
		DirAccess.remove_absolute(path(f, n))

## The time of a write, as the title shows it ("22.12.2026 06:40").
static func stamp() -> String:
	var t := Time.get_datetime_dict_from_system()
	return "%02d.%02d.%04d %02d:%02d" % [t["day"], t["month"], t["year"], t["hour"], t["minute"]]
