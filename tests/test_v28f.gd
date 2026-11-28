## v2.8 (the first lane): the feel of a battle (game/ui/feel_rules.gd, played by game/ui/battle_feel.gd). How much a
## throw matters and what that buys it: three against two stays quick (no shake, no flash), a capital's last stand gets
## the full treatment; a throw that can end the battle is known before the dice land; a line nearly spent is told from
## one that has only begun; Still paintings shakes and flashes nothing; the end is heard from the player's side. And
## it is picture and sound only: the feel's two files read no session, world or dice of the engine's.
extends RefCounted

const Rules := preload("res://game/ui/feel_rules.gd")


func run(report: Callable) -> void:
	_stakes(report)
	_deciding(report)
	_spent(report)
	_motion(report)
	_layers(report)
	_heard(report)
	_picture_only(report)


func _stakes(report: Callable) -> void:
	var small: float = Rules.stakes(3, 2, false, false)
	report.call(small < Rules.QUIET and Rules.shake_px(small, 1.0) == 0.0 and Rules.flash_alpha(small, 1.0) == 0.0,
		"three against two, its opening throw: no shake, no flash (stakes %.2f under %.2f)" % [small, Rules.QUIET])
	var small_end: float = Rules.stakes(3, 2, true, false)
	report.call(Rules.shake_px(small_end, 1.0) > 0.0 and Rules.shake_px(small_end, 1.0) < 4.0, "three against two, the throw that can end it: felt, lightly (%.2f, %.1f px)" % [small_end, Rules.shake_px(small_end, 1.0)])
	report.call(Rules.stakes(20, 3, true, false) < Rules.stakes(12, 10, true, false), "a mop-up (20 against 3) matters less than a close fight (12 against 10)")
	var big: float = Rules.stakes(25, 20, false, false)
	report.call(big > small and big <= 0.45 + 0.001, "twenty-five against twenty matters more than three against two (%.2f > %.2f), short of a decider" % [big, small])
	var cap: float = Rules.stakes(4, 3, false, true)
	report.call(cap > Rules.stakes(4, 3, false, false), "a capital's battle matters more than the same battle elsewhere (%.2f)" % cap)
	report.call(Rules.stakes(4, 1, true, true) == 1.0 and Rules.shake_px(1.0, 1.0) == Rules.SHAKE_PX,
		"a capital's last stand gets the full treatment: stakes 1, the whole shake (%.0f px)" % Rules.SHAKE_PX)
	var ok := true
	for a in [1, 3, 8, 20, 60]:
		for b in [1, 2, 9, 30]:
			for d in [false, true]:
				for c in [false, true]:
					var v: float = Rules.stakes(a, b, d, c)
					ok = ok and v >= 0.0 and v <= 1.0 and (not d or v >= Rules.stakes(a, b, false, c))
	report.call(ok, "stakes stay between 0 and 1, and a deciding throw never matters less than the same throw undecided")


func _deciding(report: Callable) -> void:
	report.call(Rules.deciding(3, 2, 3) and Rules.deciding(1, 9, 1) and Rules.deciding(6, 3, 3),
		"a throw can end it when a side has no more men than the volleys being fired (3 v 2 in three volleys; 1 v 9 in one)")
	report.call(not Rules.deciding(10, 10, 3) and not Rules.deciding(4, 4, 3), "ten against ten, or four against four, can't be decided in three volleys")
	report.call(not Rules.deciding(0, 5, 3) and not Rules.deciding(5, 0, 3), "a side already gone has nothing left to decide")


func _spent(report: Callable) -> void:
	report.call(Rules.spent(1, 2) and not Rules.spent(2, 2), "a garrison of two wavers at its last man, not before it has lost one")
	report.call(Rules.spent(3, 12) and not Rules.spent(4, 12), "twelve men waver at three (a quarter)")
	report.call(Rules.spent(5, 40) and not Rules.spent(6, 40), "a great army of forty wavers at five at most")
	report.call(not Rules.spent(0, 5) and not Rules.spent(1, 1), "a line that's gone, or never lost a man, doesn't waver")


func _motion(report: Callable) -> void:
	report.call(Rules.strength("all") == 1.0 and Rules.strength("paintings") == 0.6 and Rules.strength("off") == 0.0,
		"Films: cutscenes shake in full, living paintings at 60%, still paintings not at all")
	report.call(Rules.shake_px(1.0, Rules.strength("off")) == 0.0 and Rules.flash_alpha(1.0, Rules.strength("off")) == 0.0,
		"under Still paintings even a capital's last stand neither shakes nor flashes")
	report.call(Rules.shake_px(0.8, 0.6) < Rules.shake_px(0.8, 1.0) and Rules.flash_alpha(0.8, 0.6) > 0.0, "Living paintings shakes less, and still flashes")


func _layers(report: Callable) -> void:
	var counts: Array = []
	for men in [5, 8, 15, 30, 50]:
		counts.append(Rules.layers(men).size())
	report.call(counts == [0, 0, 1, 2, 3], "a volley's layers grow with the men firing: skirmish 0, company 1, brigade 2, army 3 (%s)" % str(counts))
	var names_ok := true
	for men in [15, 30, 50]:
		for l in Rules.layers(men):
			names_ok = names_ok and (ResourceLoader.exists("res://assets/audio/sfx/%s.wav" % l[0]) or ResourceLoader.exists("res://assets/audio/sfx/%s.mp3" % l[0]))
	report.call(names_ok, "every layer is a sound the game has")


func _heard(report: Callable) -> void:
	report.call(Rules.heard(true, false) == "cheer" and Rules.heard(false, true) == "groan", "his men cheer when they win, and groan when they lose")
	report.call(Rules.heard(false, false) == "" and Rules.heard(true, true) == "", "a battle that isn't his, or two players' at one table, is the winner's cheer as before")


func _picture_only(report: Callable) -> void:
	## outcomes can't move: neither file names the session, the world, the engine or the dice's streams
	var bad: Array = []
	for path in ["res://game/ui/feel_rules.gd", "res://game/ui/battle_feel.gd"]:
		var src: String = FileAccess.get_file_as_string(path)
		for word in ["session", "res://engine/", "Rng", "world", "pending", "answer("]:
			if src.find(word) >= 0:
				bad.append("%s names %s" % [path.get_file(), word])
	report.call(bad.is_empty(), "the feel is picture and sound only: it names no session, world, engine or dice stream %s" % str(bad))
	var feel: String = FileAccess.get_file_as_string("res://game/ui/battle_feel.gd")
	report.call(feel.count("randf(") == feel.count("_rng.randf(") and feel.count("randf_range(") == feel.count("_rng.randf_range(") and feel.find("randi(") < 0,
		"its shake and smoke throw their own dice, never the game's randf()")
	## and it waits on nothing: no await, no hold on the battle's state, so a battle is as long with it as without
	report.call(feel.find("await") < 0 and feel.find("_state") < 0 and feel.find("_auto_t") < 0,
		"the feel waits on nothing: no await, and it never touches the battle's state or its clock")
