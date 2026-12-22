## v2.8.6: a Road player's evening (9 Dec, round 6; docs/playtests/1209-ledger.md, "Round 6"). The pieces that don't
## need a screen: the posting's medals as they stand in the war (L1), the lost war's merit line (L2), the open rule (L3),
## the record's Road and a posting's war named (L4), the war-over words (L5), Fight it again's icon (L7), the gold
## square named (the map's marks). The rest is on screen: probe v28l.
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Tour := preload("res://game/tour/tour.gd")


func run(report: Callable, tree: SceneTree = null) -> void:
	_words(report)
	if tree != null:
		_standing(report, tree)


func _words(report: Callable) -> void:
	## L3: the rule as _open_in keeps it
	report.call(Tour.OPEN_AHEAD == 2 and Tour.open_rule_words().begins_with("Two postings stand open at a time, in any order")
		and Tour.open_ids({}).size() == 2, "L3: \"%s\" (%d open on a fresh Road)" % [Tour.open_rule_words(), Tour.open_ids({}).size()])
	## L7: Fight it again takes the posting's own icon, never the wax seal
	var TS: Script = load("res://game/ui/tour_screen.gd")
	var seal_free := true
	for p in Tour.POSTINGS:
		if str(TS.take_icon(p)) == "seal":
			seal_free = false
	report.call(seal_free and str(TS.take_icon({"icon": "seal"})) == "flag" and str(TS.take_icon({"icon": "move"})) == "move", "L7: no posting's button wears the seal")
	## L4: the record's Road, by number and name with its best medal, and n of 10
	var SR: Script = load("res://game/ui/service_record.gd")
	var prog := {"first_command": {"medal": "", "tries": 2}, "open_door": {"medal": "gold", "tries": 1}}
	var lines: Array = SR.road_lines(prog)
	report.call(lines.size() == 2 and str(lines[0]) == "I  First Command: not won yet (2 tries)" and str(lines[1]) == "II  The Open Door: gold",
		"L4: the Road's lines: %s" % str(lines))
	report.call(str(SR.road_head(prog)) == "The Marshal's Road: 1 of 10 won", "L4: \"%s\"" % SR.road_head(prog))
	var rec: Control = SR.new()
	var words: String = rec._war_words({"map_name": "The Ring", "rounds": 10, "won": true, "how": "points", "posting": "open_door", "rivals": [{"name": "Commodore Hask"}]})
	report.call(words.begins_with("Posting II, The Open Door (The Ring) against Hask"), "L4: a posting's war named as the posting: \"%s\"" % words)
	var plain: String = rec._war_words({"map_name": "The Ring", "rounds": 10, "won": true, "how": "points", "posting": ""})
	report.call(plain.begins_with("The Ring,"), "L4: ...and any other war by its map, as before")
	rec.free()
	## L4: the trophies say what they are for, first
	var Career: Script = load("res://game/core/career.gd")
	report.call(str(Career.medal("trophy_quill").get("for", "")).begins_with("For a war won with Governor Quill at the table"), "L4: The Governor's Ledger says what it is for")
	## L5: once the war is decided, the advisor's box asks for nothing
	var GS: Script = load("res://game/ui/game_screen.gd")
	report.call(str(GS.war_over_words("blue", false)).contains("no more orders") and GS.war_over_words("", false) == "" and str(GS.war_over_words("", true)) != "",
		"L5: the war-over words, only once the war is decided")
	## L2: a lost war's merit, from the career's rule
	var GO: Script = load("res://game/ui/game_over.gd")
	report.call(str(GO.LOST_MERIT) == "Merit counts every war, lost or won." and int(Career.MERIT_WAR) == 1, "L2: the line says the rule (MERIT_WAR = 1, won or lost)")
	## the map's marks: the gold square named
	var LT: Script = load("res://game/ui/land_tip.gd")
	report.call(str(LT.queued_words(2)) == "The gold +2 is recruits you are placing here this round." and str(LT.queued_words(1)).contains("the recruit"), "marks: \"%s\"" % LT.queued_words(2))


func _standing(report: Callable, tree: SceneTree) -> void:
	## L1: a posting war's medals as they stand, from the ending's own evaluator
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	var cfg: Dictionary = Tour.config_for("open_door")
	cfg["seed"] = 61
	s.new_game(cfg)
	var guard := 0
	while s.phase != Session.Phase.PLANNING and guard < 20:
		guard += 1
		match s.phase:
			Session.Phase.OPENING:
				s.auto_deploy()
				s.lock()
			Session.Phase.CINEMA:
				s.cinema_done()
			Session.Phase.RECAP:
				s.next_round()
			_:
				break
	report.call(s.phase == Session.Phase.PLANNING and Tour.posting_of(s.config) == "open_door", "L1: a war on Posting II (%d)" % s.phase)
	var st: Array = Tour.standing(s)
	report.call(st.size() == 3 and str(st[0]["medal"]) == "bronze" and str(st[2]["medal"]) == "gold", "L1: three medals")
	(s.stats as Dictionary)["red"] = {"walkins": 2, "walked": 1}
	st = Tour.standing(s)
	report.call(str(st[0]["now"][0]) == "settled when the war ends", "L1: the win, settled at the end: %s" % str(st[0]["now"]))
	report.call(str(st[1]["now"][0]) == "lands taken as their men marched out: 2 of 3", "L1: silver now: %s" % str(st[1]["now"]))
	report.call(str(st[2]["now"][0]) == "lands taken as their men marched out: 2 of 5" and str(st[2]["now"][1]) == "lost as our men marched out: 1 of 1 allowed", "L1: gold now: %s" % str(st[2]["now"]))
	## every yes or no is _holds: a region condition says what the ending would
	var reg: String = str(s.map.region_bonus.keys()[0])
	var said: String = Tour.term_now(["region", reg], s)
	report.call(said.ends_with(": yes" if Tour._holds(["region", reg], s) else ": no"), "L1: a region's line agrees with the ending: \"%s\"" % said)
	var words: String = Tour.standing_words(s)
	report.call(words.begins_with("Posting II, The Open Door: Take the lands they march out of.") and words.contains("GOLD: Make it five") and words.contains("now: lost as our men marched out: 1 of 1 allowed"),
		"L1: the words for the plate and the Rules")
	var brief: String = Tour.standing_brief(s)
	report.call(brief.begins_with("Posting II, The Open Door: Take the lands they march out of.\nBronze: Win the war (now: settled when the war ends).") and brief.contains("Gold: Make it five, and lose no more than one of yours that way (now: lands taken as their men marched out: 2 of 5; lost as our men marched out: 1 of 1 allowed)")
		and brief.count("\n") == 1, "L1: the Rules' head, in two lines: \"%s\"" % brief.replace("\n", " | "))
	var PP: Script = load("res://game/ui/posting_plate.gd")
	report.call(str(PP.head(s)) == "POSTING II · THE OPEN DOOR" and str(PP.task(s)).begins_with("Take the lands they march out of"), "L1: the plate's head: \"%s\"" % PP.head(s))
	s.config.erase("tour")
	report.call(PP.head(s) == "" and PP.tip(s) == "" and Tour.standing(s).is_empty(), "L1: nothing said in a war that isn't a posting")
	s.queue_free()
