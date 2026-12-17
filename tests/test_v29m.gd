## v2.9.4, the moments lane (12-17): the round's turning points told on the map (game/ui/turn_beats.gd), worked from
## the fresh players' kept war (wars/20261217T043806-1797482928.json: the Marches, You against Captain Oren, 8 rounds):
##   round 7  Oren took Blackford and Warmwater and broke the player's South Crown ("only red lines in the report")
##   the lead changing hands, round by round, as the score history has it, with each beat's words
## Nothing here changes the war: the beats read what the engine reported, and the war replays to its hashes.
extends RefCounted

const Session := preload("res://game/core/session.gd")
const TurnBeats := preload("res://game/ui/turn_beats.gd")
const Moments := preload("res://game/ui/moments.gd")

const WAR := "res://wars/20261217T043806-1797482928.json"

var _d: Dictionary = {}


func run(report: Callable, tree: SceneTree = null) -> void:
	if tree == null:
		return
	var was := Session.SAVE_PATH
	Session.SAVE_PATH = "user://test_v29m_save_%d.json" % OS.get_process_id()
	_d = JSON.parse_string(FileAccess.get_file_as_string(WAR))
	_broken(report, tree)
	_leads(report, tree)
	_close(report)
	Session.SAVE_PATH = was


func _at_round(tree: SceneTree, rounds_played: int) -> Node:
	var d: Dictionary = _d.duplicate(true)
	for k in ["sheets", "maneuvers", "hashes"]:
		d[k] = (d[k] as Array).slice(0, rounds_played)
	d["winner"] = ""
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.load_save()
	return s


func _pair(tree: SceneTree, rn: int) -> Array:
	## [the world the round began on (after the regroup before it), the session with the round played]
	var before: Node = _at_round(tree, rn - 1)
	var pre = before.world.clone()
	before.clear_save()
	before.queue_free()
	return [pre, _at_round(tree, rn)]


func _broken(report: Callable, tree: SceneTree) -> void:
	var pr: Array = _pair(tree, 7)
	var s: Node = pr[1]
	var bs: Array = TurnBeats.broken_beats(s, pr[0], 40)
	var mine: Array = bs.filter(func(b): return s.is_human(str(b["holder"])))
	var b: Dictionary = mine[0] if not mine.is_empty() else {}
	report.call(not b.is_empty() and str(b["caption"]) == "Oren breaks your South Crown",
		"round 7: the South Crown broken is a beat of its own, in the breaker's words (\"%s\")" % str(b.get("caption", bs)))
	report.call(not b.is_empty() and str(b["sub"]).begins_with("Its +") and str(b["sub"]).ends_with("until you hold it whole again."),
		"round 7: it says what the region paid and that it pays again when whole (\"%s\")" % str(b.get("sub", "")))
	var members: Array = Array(load("res://engine/map.gd").region_members(s.map, str(b.get("region", ""))))
	report.call(not b.is_empty() and members.has(str(b.get("flash", ""))) and str(b.get("flash_text", "")) == "BROKEN" and (b["pulse"] as Array).size() == members.size(),
		"round 7: BROKEN over the land it was broken at (%s), every land of the region answering (%d)" % [str(b.get("flash", "")), members.size()])
	report.call(TurnBeats.beats(s, pr[0], 40).size() >= bs.size(), "the round's beats carry the broken ones")
	s.winner = str(s.seats[0]["id"])
	report.call(TurnBeats.beats(s, pr[0], 40).is_empty(), "a war already won tells no turning point (the ending does)")
	s.winner = ""
	s.clear_save()
	s.queue_free()


func _leads(report: Callable, tree: SceneTree) -> void:
	## the war's scores: Oren 6 to 3 (round 1), You 11 to 7 (3), level at 11 (4), You 10 to 6 (5), You ahead after
	var want := {1: "Oren takes the lead", 3: "You take the lead", 4: "Oren draws level with you", 5: "You take the lead"}
	var got := {}
	var subs := {}
	for rn in range(1, (_d["sheets"] as Array).size() + 1):
		var s: Node = _at_round(tree, rn)
		var b: Dictionary = TurnBeats.lead_beat(s, 40)
		if not b.is_empty():
			got[rn] = str(b["caption"])
			subs[rn] = str(b["sub"])
			if not bool(b.get("stand_back", false)) or (b["pulse"] as Array).is_empty():
				got[rn] += " (no stand-back or no lands answering)"
		if rn == 5:
			## the same round, staged: Oren the sole leader before it and You after, then the other way about
			var red: String = str(s.seats[0]["id"])
			var blue: String = str(s.seats[1]["id"])
			var h: Array = s.history
			var keep_before: Dictionary = (h[h.size() - 2]["score"] as Dictionary).duplicate()
			var keep_now: Dictionary = (h[h.size() - 1]["score"] as Dictionary).duplicate()
			h[h.size() - 2]["score"] = {red: 5, blue: 9}
			h[h.size() - 1]["score"] = {red: 7, blue: 12}
			var none: Dictionary = TurnBeats.lead_beat(s, 40)
			h[h.size() - 2]["score"] = {red: 9, blue: 5}
			h[h.size() - 1]["score"] = {red: 7, blue: 12}
			var lost: Dictionary = TurnBeats.lead_beat(s, 40)
			h[h.size() - 2]["score"] = keep_before
			h[h.size() - 1]["score"] = keep_now
			report.call(none.is_empty(), "a leader who stays ahead is no turning point")
			report.call(str(lost.get("caption", "")) == "Oren takes the lead from you" and str(lost.get("sub", "")) == "12 points to your 7.",
				"a rival taking the lead from you says so, with the points (\"%s · %s\")" % [str(lost.get("caption", "")), str(lost.get("sub", ""))])
		s.clear_save()
		s.queue_free()
	report.call(got == want, "the lead's beats come in exactly the rounds it changed hands or was caught, in these words (%s)" % str(got))
	report.call(str(subs.get(3, "")) == "11 points to Captain Oren's 7." and str(subs.get(4, "")) == "11 points each at the top." and str(subs.get(5, "")) == "10 points to Captain Oren's 6.",
		"with the points, a lead taken out of a tie against the next best (\"%s\", \"%s\", \"%s\")" % [str(subs.get(3, "")), str(subs.get(4, "")), str(subs.get(5, ""))])


func _close(report: Callable) -> void:
	## the battle's last word (game/ui/battle_close.gd): the players' Sunreach, 13 against 3 at 90%, the bar down to 26%, won
	## with 2 left, is the brink; a win at long odds stays an upset; the last man stands; a plain win is "Decided."
	var BC = load("res://game/ui/battle_close.gd")
	var brink: Dictionary = BC.moment(true, 13, 3, true, 0, 2, 0.26)
	report.call(str(brink["kind"]) == "brink" and str(brink["shout"]) == "FROM THE BRINK!" and str(brink["closing"]) == "Decided, from 26% down.",
		"Sunreach: favoured, down to 26%%, won: the brink (%s, \"%s\")" % [str(brink["shout"]), str(brink["closing"])])
	var last_brink: Dictionary = BC.moment(true, 13, 3, true, 0, 1, 0.12)
	report.call(str(last_brink["closing"]) == "Decided by the last man, from 12%.", "and by the last man (\"%s\")" % str(last_brink["closing"]))
	var up: Dictionary = BC.moment(true, 3, 9, true, 0, 1, 0.05)
	report.call(str(up["kind"]) == "upset" and str(up["closing"]).begins_with("Decided, against "), "a win at long odds from the start stays an upset (\"%s\")" % str(up["closing"]))
	var last: Dictionary = BC.moment(true, 9, 3, true, 0, 1, 0.55)
	report.call(str(last["kind"]) == "last" and str(last["shout"]) == "THE LAST MAN STANDING!", "one man left, never near the brink: the last man (%s)" % str(last["kind"]))
	var plain: Dictionary = BC.moment(true, 9, 3, true, 0, 6, 0.8)
	var lost_side: Dictionary = BC.moment(true, 4, 4, false, 0, 2, 0.31)
	report.call(str(plain["kind"]) == "" and str(plain["closing"]) == "Decided." and str(lost_side["kind"]) == "",
		"a plain win, and a defender who was never under 30%% (%s), are only \"Decided.\"" % str(lost_side["kind"]))
