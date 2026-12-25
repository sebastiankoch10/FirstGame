extends RefCounted
## Every attack of every boss has its picture (BossCraft, Boss-Design E6): a block without one would strike unseen, for
## BossView draws only the figures. Each boss fights a while in each of its phases, then its last great attack comes.

const KEYS := ["dragon", "behemoth", "twins", "silk", "hydra", "glass", "grave", "ash", "masks", "sentinel", "warden", "thornkeeper"]
const SPAN := 45.0                # seconds of the fight in each phase

func run_all(T) -> void:
	for key in KEYS:
		test_boss(T, key)

func test_boss(T, key: String) -> void:
	var seen := {}
	var bare := {}
	for share in [1.0, 0.55, 0.2]:
		var s: Sim = T.quiet(5)
		s.bosses.on = true
		s.test_no_death = true
		s.test_invulnerable = true
		var b := s.bosses.start_test(s, key, 3)
		var bot := Bot.new()
		var n := 0
		while n < int(SPAN * 60.0) and not b["dying"]:
			n += 1
			var i := s.horde.index_of(b["hid"])
			if i < 0:
				break
			s.horde.hp[i] = s.horde.max_hp[i] * share         # it never falls
			s.step(bot.input(s))
			s.take_events()
			for z in s.hazards.list:
				if int(z["owner"]) == int(b["hid"]) and z["kind"] != "enrage":
					seen[z["kind"]] = true
					if not BossCraft.owns(z):
						bare[z["kind"]] = true
	T.check("picture: every attack of %s has its picture" % key, bare.is_empty() and seen.size() >= 4, "%s of %d kinds" % [bare.keys(), seen.size()])
