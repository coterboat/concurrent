## v2.9.3, the release-candidate run: what its fresh players could not square, worked from their kept wars.
##   S1  the Secret-orders player's round 4 (wars/20261211T081404-1796977730.json): 17 sent at Sound, where the order
##       card said 3; Quill had put 3 more in before the battle, and 10 of the 17 fell. The report's line says the 3 more
##   H3  the hotseat player: "Peak to Pass, 7 sent: 3 fell, 4 came through" beside "held Pass … (4 fell back to Peak)". A
##       column beaten off and fallen back says so
##   R3  the second Road player (wars/20261211T112746-1796988857.json, round 2): "96% to take Docks" (7 against 3 on the
##       bar, mid-fight), then "Captain Oren held Docks against you, 8 against 10": the orders saw 5, he put in 3 more
##   C6  the second Capital-war player (wars/20261211T125619-1796994469.json, round 3): "Throne to Keep, 3 sent: all 3 fell;
##       Vale to Keep, 2 sent: 1 fell, 1 came through" when both stood as one front in the scramble and all 4 fell
##   H5  the second hotseat player: "Marsh: 12, 8 marched out, 3 fell" with nobody attacking Marsh: the 3 were reserves
##       called up into a fight elsewhere. A land's line says them as that (round 10's kept war, round 4: Cape's reserve
##       for Oasis)
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const Resolve := preload("res://engine/resolve.gd")
const Recap := preload("res://game/ui/recap.gd")

const WAR := "res://wars/20261211T081404-1796977730.json"

var _save_was := ""
var _d: Dictionary = {}


func run(report: Callable, tree: SceneTree = null) -> void:
	if tree == null:
		return
	_save_was = Session.SAVE_PATH
	Session.SAVE_PATH = "user://test_v29f_save_%d.json" % OS.get_process_id()
	_d = JSON.parse_string(FileAccess.get_file_as_string(WAR))
	_sound(report, tree)
	_fell_back(report, tree)
	_called_up(report, tree)
	_held_grew(report, tree)
	_joined_front(report, tree)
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


func _sound(report: Callable, tree: SceneTree) -> void:
	var s: Node = _at_round(tree, 3)
	var sheets: Array = []
	for raw in (_d["sheets"] as Array)[3]:
		sheets.append(Types.Sheet.from_dict(raw))
	s.pre_world = s.world.clone()
	var res: Dictionary = Resolve.resolve_round(s.world.clone(), s.map, sheets, s.match_seed)
	var fights: Array = (res["events"] as Array).filter(func(e): return str(e.get("kind", "")) == Types.EVENT_INVASION and str(e.get("to", "")) == "sound")
	var said: String = Recap.taken_said(s, fights, "red", "green")
	report.call(said == ", 17 against 6 (3 there when the orders were written; Governor Quill put in 3 more)",
		"S1 round 4: Sound taken 17 against 6 says the 3 Quill put in after the orders (\"%s\")" % said)
	## and a land that held what the orders saw says nothing more (Reef: Quill's 8 + 2 placed is the held side, not this)
	var none: String = Recap.taken_said(s, [{"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "green", "to": "sound",
		"attackerSize": 17, "defenderSize": s.pre_world.get_territory("sound").held()}], "red", "green")
	report.call(not none.contains("("), "S1: a land that held what the orders saw says only the numbers (\"%s\")" % none)
	s.clear_save()
	s.queue_free()


func _fell_back(report: Callable, tree: SceneTree) -> void:
	var s: Node = _at_round(tree, 1)
	var ev := [
		{"kind": Types.EVENT_VACATED, "playerId": "red", "from": "peak", "to": "pass", "strength": 7},
		{"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "blue", "from": "peak", "to": "pass", "attackerSize": 7,
			"defenderSize": 6, "attackerWon": false, "fellBack": true, "attackerLeft": 4, "winnerRemaining": 3}]
	var said: String = Recap.columns_said(s, ev, "red")
	report.call(said.contains("Peak to Pass, 7 sent: 3 fell, 4 fell back to Peak") and not said.contains("came through"),
		"H3: a column beaten off says it fell back, not that it came through (\"%s\")" % said)
	ev[1]["attackerLeft"] = 7
	said = Recap.columns_said(s, ev, "red")
	report.call(said.contains("Peak to Pass, 7 sent: all fell back to Peak"), "H3: and one that fell back whole says so (\"%s\")" % said)
	ev[1].merge({"attackerWon": true, "fellBack": false, "winnerRemaining": 5}, true)
	said = Recap.columns_said(s, ev, "red")
	report.call(said.contains("7 sent: 2 fell, 5 came through"), "H3: a column that took the land still came through (\"%s\")" % said)
	s.clear_save()
	s.queue_free()


func _called_up(report: Callable, tree: SceneTree) -> void:
	var keep: Dictionary = _d
	_d = JSON.parse_string(FileAccess.get_file_as_string("res://wars/20261210T094427-1796896595.json"))
	var s: Node = _at_round(tree, 3)
	var sheets: Array = []
	for raw in (_d["sheets"] as Array)[3]:
		sheets.append(Types.Sheet.from_dict(raw))
	var before: Types.World = s.world.clone()
	s.pre_world = s.world.clone()
	var res: Dictionary = Resolve.resolve_round(s.world.clone(), s.map, sheets, s.match_seed)
	var lines: Array = Recap.men_said(s, before, res["world"], res["events"], "red")
	var cape: Array = lines.filter(func(l): return str(l).begins_with("Cape:"))
	report.call(cape.size() == 1 and str(cape[0]).contains("1 called up as reserves") and not str(cape[0]).contains("fell"),
		"H5 round 10's war, round 4: Cape's line says the reserve the officers called up for Oasis, not that he fell (%s)" % str(cape))
	s.clear_save()
	s.queue_free()
	_d = keep


func _held_grew(report: Callable, tree: SceneTree) -> void:
	var keep: Dictionary = _d
	_d = JSON.parse_string(FileAccess.get_file_as_string("res://wars/20261211T112746-1796988857.json"))
	var said := ""
	for r in (_d["sheets"] as Array).size():
		var s: Node = _at_round(tree, r)
		var sheets: Array = []
		for raw in (_d["sheets"] as Array)[r]:
			sheets.append(Types.Sheet.from_dict(raw))
		s.pre_world = s.world.clone()
		var res: Dictionary = Resolve.resolve_round(s.world.clone(), s.map, sheets, s.match_seed)
		var rc: Control = Recap.new()
		rc.session = s
		s.events = res["events"]
		for l in rc.lines_of_round():
			if str(l["text"]).begins_with("Captain Oren held Docks against you"):
				said = str(l["text"])
		rc.free()
		s.clear_save()
		s.queue_free()
		if said != "":
			break
	report.call(said.contains("8 against 10 (5 there when the orders were written; Captain Oren put in 3 more)"),
		"R3: the assault held at Docks says the men Oren put in after the orders (\"%s\")" % said)
	_d = keep


func _joined_front(report: Callable, tree: SceneTree) -> void:
	var keep: Dictionary = _d
	_d = JSON.parse_string(FileAccess.get_file_as_string("res://wars/20261211T125619-1796994469.json"))
	var s: Node = _at_round(tree, 2)
	var sheets: Array = []
	for raw in (_d["sheets"] as Array)[2]:
		sheets.append(Types.Sheet.from_dict(raw))
	s.pre_world = s.world.clone()
	var res: Dictionary = Resolve.resolve_round(s.world.clone(), s.map, sheets, s.match_seed)
	var cols: String = Recap.columns_said(s, res["events"], "red")
	report.call(cols.contains("Throne to Keep, 3 sent: all 3 fell") and cols.contains("Vale to Keep, 2 sent: both fell"),
		"C6 round 3: two columns joined in the scramble and lost together are both said lost (\"%s\")" % cols)
	s.clear_save()
	s.queue_free()
	_d = keep
