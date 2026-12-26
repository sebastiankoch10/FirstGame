extends RefCounted
## Tests of the save games and the campaign doors (K81 package 6, Teil 1; savegame and campaign_unlocked of the
## GameMaker version): three slots in a folder of the tests (never the real ones), an empty slot starts a new game,
## slot 1 takes the files of the time before the slots once, a deleted slot is gone; a level opens after the end boss
## of the level before, the end screen offers the next one, every level has its line and picture in the level choice.

const ROOT := "user://_tests_saves/"

var T

func run_all(runner) -> void:
	T = runner
	var root0 := Saves.root
	var slot0 := Saves.slot
	Saves.root = ROOT
	_clean()
	test_slots()
	test_adopt()
	test_unlock()
	test_level_done()
	test_next_level()
	test_level_choice()
	_clean()
	Saves.root = root0
	Saves.slot = slot0

func _clean() -> void:
	for n in range(1, Saves.SLOTS + 1):
		Saves.delete(n)
	for f in Saves.OLD + [Saves.ADOPTED]:
		DirAccess.remove_absolute(ROOT + f)
	DirAccess.remove_absolute(ROOT)

func test_slots() -> void:
	T.check("saves: an empty slot shows nothing (savegame_peek)", not Saves.peek(2)["exists"] and not Saves.exists(2))
	Saves.select(2)
	var p := Saves.peek(2)
	T.check("saves: choosing an empty slot starts a new game there: account level 0, no runs, its time of creation (savegame_select)",
		Saves.slot == 2 and p["exists"] and int(p["level"]) == 0 and int(p["runs"]) == 0 and String(Saves.read(Saves.ACCOUNT, 2).get("created", "")) != "", str(p))
	var a := Account.new()
	a.load_from({"xp": 3400.0, "runs": 5, "seconds": 3720.0, "cleared": 2, "last": "22.12.2026 07:10"})
	Saves.write(Saves.ACCOUNT, a.snapshot(), 2)
	p = Saves.peek(2)
	T.check("saves: the slot card reads level, runs, time, levels done and the last write of the file",
		int(p["level"]) == 2 and int(p["runs"]) == 5 and absf(float(p["seconds"]) - 3720.0) < 0.1 and int(p["cleared"]) == 2 and p["last"] == "22.12.2026 07:10", str(p))
	Saves.select(2)
	T.check("saves: choosing a used slot keeps what it holds", int(Saves.peek(2)["runs"]) == 5)
	T.check("saves: the files of a class lie in the slot in play (talents_<class>, gear_<class>)",
		Saves.path(Saves.talents_file("mage")) == ROOT + "slot2/talents_mage.json" and Saves.path(Saves.gear_file("samurai")) == ROOT + "slot2/gear_samurai.json")
	Saves.delete(2)
	T.check("saves: a deleted slot is gone with all its files (savegame_delete)", not Saves.exists(2) and not DirAccess.dir_exists_absolute(Saves.dir(2)))
	var broken := FileAccess.open(ROOT + "broken.json", FileAccess.WRITE)
	broken.store_string("{not json")
	broken.close()
	T.check("saves: a broken file reads as an empty one", Saves.read_path(ROOT + "broken.json").is_empty())
	DirAccess.remove_absolute(ROOT + "broken.json")

## The files of packages 4 and 5 lay in user:// itself: slot 1 takes them once, they stay where they are.
func test_adopt() -> void:
	DirAccess.make_dir_recursive_absolute(ROOT)
	var f := FileAccess.open(ROOT + "account.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"xp": 1600.0, "runs": 3}))
	f.close()
	f = FileAccess.open(ROOT + "talents_samurai.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"learned": ["x"]}))
	f.close()
	Saves.select(1)
	T.check("saves: slot 1 takes the account and the talents from before the slots (savegame_adopt_old)",
		int(Saves.peek(1)["runs"]) == 3 and int(Saves.peek(1)["level"]) == 1 and Saves.read(Saves.talents_file("samurai"), 1).has("learned")
		and FileAccess.file_exists(ROOT + "account.json"))
	Saves.write(Saves.ACCOUNT, {"xp": 0.0, "runs": 9}, 1)
	Saves.select(1)
	T.check("saves: only once: a slot 1 that exists is not overwritten by the old files", int(Saves.peek(1)["runs"]) == 9)
	Saves.select(3)
	T.check("saves: the other slots start empty, without the old files", int(Saves.peek(3)["runs"]) == 0)
	Saves.delete(1)
	T.check("saves: a deleted slot 1 stays empty: the old files are taken only once", not Saves.peek(1)["exists"])

func test_unlock() -> void:
	var a := Account.new()
	T.check("campaign: the first level is always open, the next only after the end boss before it (campaign_unlocked)",
		a.unlocked(0) and not a.unlocked(1) and a.unlocked(1, true))
	var more := a.clear_level(0)
	T.check("campaign: the end boss of level 1 opens level 2 and the account is to be written (campaign_level_cleared)",
		more and a.cleared == 1 and a.unlocked(1) and not a.unlocked(2) and a.changed)
	T.check("campaign: a level done again moves nothing, nor does one entered ahead of the campaign",
		not a.clear_level(0) and not a.clear_level(3) and a.cleared == 1)
	var b := Account.new()
	b.frozen = true
	T.check("campaign: the boss test opens nothing", not b.clear_level(0) and b.cleared == 0)
	var c := Account.new()
	c.load_from({"cleared": 8})
	T.check("campaign: the last level done opens no further one", not c.clear_level(8) and c.cleared == 9)
	c.load_from({"cleared": 40})
	T.check("campaign: a written account with too many levels is cut to the campaign", c.cleared == Campaign.count())
	c.load_from(c.snapshot())
	T.check("campaign: the levels done are kept in the account file", c.cleared == Campaign.count())

func test_level_done() -> void:
	var s := Sim.new(0, 1)
	s.level_done("WALD BEZWUNGEN")
	T.check("campaign: the end of the forest opens the temple of the same save game", s.account.cleared == 1 and s.won and s.done_title == "WALD BEZWUNGEN")
	var s2 := Sim.new(Campaign.DEFAULT, 1)
	s2.level_done("X")
	T.check("campaign: the Versunkener Tempel entered ahead (campaign=3) opens nothing", s2.account.cleared == 0)

func test_next_level() -> void:
	var s := Sim.new(0, 1)
	var scr := Screens.new()
	scr.sim = s
	s.won = true
	s.done_title = "WALD BEZWUNGEN"
	s.account.cleared = 1
	var open := scr.next_open()
	s.account.cleared = 0
	var shut := not scr.next_open()
	scr.dev = true
	var dev := scr.next_open()
	s.done_title = ""
	var clock := not scr.next_open()
	T.check("end screen: after a level done the next one is offered when it is open, in a test session always; not after a run of the clock (campaign_next_available)",
		open and shut and dev and clock)
	var last := Sim.new(Campaign.count() - 1, 1)
	scr.sim = last
	last.won = true
	last.done_title = "X"
	T.check("end screen: after the last level there is no next one", not scr.next_open())
	for c in [scr.pix, scr.gear_win, scr.talent_win]:
		c.free()
	scr.free()

func test_level_choice() -> void:
	var ok := true
	var why := ""
	for i in Campaign.count():
		var d := Campaign.level(i)
		if String(d["desc"]) == "" or not ResourceLoader.exists("res://assets/ui/%s.png" % d["preview"]):
			ok = false
			why = str(i)
	T.check("title: every level has its line and a picture of its world in the level choice (run.py previews)", ok, why)
	var m := TitleMenu.new()
	var inside := true
	var win := Rect2(TitleMenu.MAP_W, 0, 1920 - TitleMenu.MAP_W, 1080)
	var R: Array = [m._class_rect(0), m._class_rect(1), m._enter_rect()]
	for i in R.size():
		inside = inside and win.encloses(R[i])
		for j in range(i + 1, R.size()):
			inside = inside and not (R[i] as Rect2).intersects(R[j])
	for i in Saves.SLOTS:
		inside = inside and m._slot_rect(i).encloses(m._delete_rect(i)) and not m._load_rect(i, true).intersects(m._delete_rect(i))
	T.check("title: classes and the way in lie beside the map without overlapping, the buttons of a slot inside its card", inside)
	# every level can be entered from the level choice, a locked one too (user 24.12.2026); its mark stays
	Saves.select(3)
	m.audio = Sfx.new()
	m.audio.muted = true
	m._go("levels", 0)
	var got := []
	m.start_run.connect(func(_k, i): got.append(i))
	var last := Campaign.count() - 1
	var locked: bool = not m.account.unlocked(last)
	m._activate(TitleMenu._node(last))
	T.check("title: the level choice starts a locked level too, and it stays marked as locked", locked and got == [last] and not m.account.unlocked(last), "%s %s" % [locked, got])
	m.tabs.free()
	m.free()
