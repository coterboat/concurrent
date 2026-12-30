## v2.9.2, round 10: a second-evening player's full war on aae5367 (kept: wars/20261210T094427-1796896595.json),
## its number questions worked from the replay, not from reading code:
##   F3  "took Oasis 9 against 6" beside "Cape to Oasis, 8 sent" (round 4), "took Keep 11 against 8" beside "9 sent: 7 fell,
##       2 came through" (round 5): the officers called up reserves from home (1, then 2), the game's numbers are right,
##       the words left them out, and the column's "came through" left the reserves out of a count that held them.
##       "held Keep 6 against 9" beside "4, +2 recruits, +1 fresh to the garrison, 5 fell" (round 6): the fresh man joins
##       after the battles; the line now says him last
##   F4  "Oren could bring up to 15 against Reef" (the strip) while the plan and the seal said 9 (round 2): the strip
##       counted Lagoon, the land Reef's column marched on; both are said now, each for what it is. And Cape, lost in
##       round 8 unflagged: not a walk-in (with its column home it would still have fallen, 14 against 11), so the plan
##       now says so in its own words
##   F5  Quill's +8 a round after the player's +4 with "4, 6, 8" on the cards screen (round 5-6): both traded in round 5,
##       each at that round's price (4), and each counted, so the next was 8. The game is right; the words say it now
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const Resolve := preload("res://engine/resolve.gd")
const Recap := preload("res://game/ui/recap.gd")
const Counsel := preload("res://game/core/counsel.gd")
const BoardFacts := preload("res://game/core/board_facts.gd")
const Moments := preload("res://game/ui/moments.gd")

const WAR := "res://wars/20261210T094427-1796896595.json"

var _save_was := ""
var _d: Dictionary = {}


func run(report: Callable, tree: SceneTree = null) -> void:
	if tree == null:
		return
	_save_was = Session.SAVE_PATH
	Session.SAVE_PATH = "user://test_v29d_save_%d.json" % OS.get_process_id()
	_d = JSON.parse_string(FileAccess.get_file_as_string(WAR))
	_reserves(report, tree)
	_fresh(report, tree)
	_cards(report, tree)
	_strip(report, tree)
	_either(report, tree)
	_favour(report)
	_version(report)
	Session.SAVE_PATH = _save_was


func _at_round(tree: SceneTree, rounds_played: int) -> Node:
	var d: Dictionary = _d.duplicate(true)
	d["sheets"] = (d["sheets"] as Array).slice(0, rounds_played)
	d["maneuvers"] = (d["maneuvers"] as Array).slice(0, rounds_played)
	d["hashes"] = (d["hashes"] as Array).slice(0, rounds_played)
	d["winner"] = ""
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.load_save()
	return s


func _resolved(s: Node, i: int) -> Dictionary:
	## round i+1 of the kept war, resolved on the world it was played on ({world, events}); s.pre_world set as the
	## game sets it, and s.world left as it stands after, as the report reads it
	var sheets: Array = []
	for raw in (_d["sheets"] as Array)[i]:
		sheets.append(Types.Sheet.from_dict(raw))
	s.pre_world = s.world.clone()
	var res: Dictionary = Resolve.resolve_round(s.world.clone(), s.map, sheets, s.match_seed)
	return res


func _done(s: Node) -> void:
	s.clear_save()
	s.queue_free()


func _reserves(report: Callable, tree: SceneTree) -> void:
	var s: Node = _at_round(tree, 3)
	var ev: Array = _resolved(s, 3)["events"]
	var fights: Array = ev.filter(func(e): return str(e.get("kind", "")) in [Types.EVENT_INVASION, Types.EVENT_MELEE] and str(e.get("to", "")) == "oasis")
	var prev: String = str(fights[0].get("defenderId", "")) if not fights.is_empty() else ""
	var said: String = Recap.taken_said(s, fights, "red", prev)
	report.call(said.begins_with(", 9 against 6") and said.contains("8 marched, and 1 reserve called up from Cape"),
		"F3 round 4: Oasis taken 9 against 6 says where the ninth came from (\"%s\")" % said)
	_done(s)
	s = _at_round(tree, 4)
	ev = _resolved(s, 4)["events"]
	var cols: String = Recap.columns_said(s, ev, "red")
	report.call(cols.contains("Pass to Keep, 9 sent and 2 reserves called up: 7 fell, 4 came through"),
		"F3 round 5: the column to Keep counts the reserves it took up, and who came through with them (\"%s\")" % cols)
	_done(s)


func _fresh(report: Callable, tree: SceneTree) -> void:
	var s: Node = _at_round(tree, 5)
	var before: Types.World = s.world.clone()
	var res: Dictionary = _resolved(s, 5)
	var lines: Array = Recap.men_said(s, before, res["world"], res["events"], "red")
	var keep: Array = lines.filter(func(l): return str(l).begins_with("Keep:"))
	report.call(keep.size() == 1 and str(keep[0]) == "Keep: 4, +2 recruits, 5 fell, then +1 fresh to the garrison: now 2 men in all.",
		"F3 round 6: Keep's line says the fresh man after the battle, so the 6 who held it add up (%s)" % str(keep))
	_done(s)


func _cards(report: Callable, tree: SceneTree) -> void:
	var s: Node = _at_round(tree, 4)
	var res: Dictionary = _resolved(s, 4)
	var ev: Array = res["events"]
	var cashed: Array = ev.filter(func(e): return str(e.get("kind", "")) == Types.EVENT_SET_CASHED)
	report.call(cashed.size() == 2 and int(cashed[0]["value"]) == 4 and int(cashed[1]["value"]) == 4,
		"F5 round 5: two sets turned in, both at 4 (%s)" % str(cashed.map(func(e): return "%s %d" % [str(e["playerId"]), int(e["value"])])))
	s.world = res["world"]
	var last: String = Recap.cashed_said(s, cashed[cashed.size() - 1], ev)
	var first: String = Recap.cashed_said(s, cashed[0], ev)
	report.call(last.contains("Two sets were turned in this round, each at this round's price; the next is worth +8.") and not first.contains("Two sets"),
		"F5 round 5: the report says both sets paid this round's price and the next is worth 8, once (\"%s\")" % last)
	_done(s)
	s = _at_round(tree, 5)
	ev = _resolved(s, 5)["events"]
	cashed = ev.filter(func(e): return str(e.get("kind", "")) == Types.EVENT_SET_CASHED)
	report.call(cashed.size() == 1 and str(cashed[0]["playerId"]) == "green" and int(cashed[0]["value"]) == 8,
		"F5 round 6: Quill's +8 is the next step after the two of round 5 (%s)" % str(cashed.map(func(e): return int(e["value"]))))
	_done(s)


func _strip(report: Callable, tree: SceneTree) -> void:
	var s: Node = _at_round(tree, 1)
	for raw in (_d["sheets"] as Array)[1]:
		if str(raw.get("playerId", "")) == "red":
			Counsel.adopt(s, Types.Sheet.from_dict(raw))
	var th: Dictionary = BoardFacts.threat_on(s.world, s.map, "red", "reef")
	var said: String = Counsel.threat_said(s, s.world, "reef", th)
	var open: Array = Counsel.left_open(s, s.sheet()).filter(func(o): return str(o["land"]) == "reef")
	report.call(int(th.get("max", 0)) == 15 and not open.is_empty() and int(open[0]["max"]) == 9
		and said == "Captain Oren could bring up to 9 against Reef from Sound; counting Lagoon too, the land our column marches on, up to 15.",
		"F4 round 2: the strip's 15 and the plan's 9 against Reef, said as one sentence, each for what it is (\"%s\")" % said)
	_done(s)


func _either(report: Callable, tree: SceneTree) -> void:
	var s: Node = _at_round(tree, 7)
	var mine: Types.Sheet = null
	for raw in (_d["sheets"] as Array)[7]:
		if str(raw.get("playerId", "")) == "red":
			mine = Types.Sheet.from_dict(raw)
	var walk: Array = Counsel.left_open(s, mine).map(func(o): return str(o["land"]))
	var either: Array = Counsel.at_risk_either(s, mine)
	var words: Array = Counsel.explain(s, mine).map(func(l): return str(l[1]))
	var cape: Array = words.filter(func(w): return w.begins_with("Cape could fall whether its column goes or not"))
	report.call(not walk.has("cape") and either.any(func(o): return str(o["land"]) == "cape") and cape.size() == 1,
		"F4 round 8: Cape (8 marched out, Quill's Sound beside it) is not a walk-in, and the plan says it could fall either way (%s)" % str(cape))
	_done(s)
	## every round of the war: the advisor's plan names every land BoardFacts.walk_ins says it leaves open
	var missed: Array = []
	for r in 8:
		var sr: Node = _at_round(tree, r)
		if sr.is_human(sr.planner):
			var d: Types.Sheet = Counsel.draft(sr)
			var ex: Array = Counsel.explain(sr, d).map(func(l): return str(l[1]))
			for o in Counsel.left_open(sr, d):
				var nm: String = "It leaves %s with" % sr.hex_name(str(o["land"]))
				if not ex.any(func(w): return w.begins_with(nm)):
					missed.append("round %d %s" % [r + 1, str(o["land"])])
		_done(sr)
	report.call(missed.is_empty(), "F4: in every round of the war, the plan names every land it leaves open (%s)" % ("all" if missed.is_empty() else ", ".join(PackedStringArray(missed))))


func _favour(report: Callable) -> void:
	## F7: the final round's reckoning offered a favour to throw again with no battle left
	var last: String = Moments.favour_said(3, true)
	var mid: String = Moments.favour_said(3, false)
	report.call(not last.contains("throw it again.") and last.contains("the war ends with this round") and mid.contains("throw it again."),
		"F7: a favour paid on the war's last round says there is no battle left to spend it on (\"%s\")" % last)


func _version(report: Callable) -> void:
	## the title's corner said "v2.8" on a v2.9.2 build: the project's version is the CHANGELOG's newest
	var newest := ""
	for line in FileAccess.get_file_as_string("res://docs/CHANGELOG.md").split("\n"):
		if line.begins_with("## v"):
			newest = line.trim_prefix("## v").get_slice(" ", 0)
			break
	var mine: String = str(ProjectSettings.get_setting("application/config/version", ""))
	report.call(newest != "" and mine == newest, "the build's version (%s, on the title) is the CHANGELOG's newest (%s)" % [mine, newest])
