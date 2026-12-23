## v2.9.3, round 11: a careful first-time player's war on e57270a (kept: wars/20261210T124851-1796907404.json),
## its number questions worked from the replay:
##   F3  "You held Shoal against Captain Oren's two columns at once, 11 against 11" (round 6) and Shoal stood at 3 + 1
##       next round: a melee held never said what it cost the side at the table. It does now ("; you lost N"), as an
##       assault held has since v2.9
##   F8  "Captain Oren won the scramble for Haven against you" (round 5): the word was never explained; the line says
##       what the scramble was (a land stormed by two, its defenders gone, the columns turning on each other)
##   F6  "Shoal took only 1" (round 6): the cap was said only when he hit it; the plan's recruits line says a land it
##       fills is full, and the rule once
##   F11 "Fortune for me was never offered": in round 1 the engine did offer it (the exchange that ended Peak's defence),
##       and the player's sheet answered it "n" (let it stand); the test pins that, so the rule worked as written
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const Resolve := preload("res://engine/resolve.gd")
const Recap := preload("res://game/ui/recap.gd")
const Combat := preload("res://engine/combat.gd")
const Counsel := preload("res://game/core/counsel.gd")
const BoardFacts := preload("res://game/core/board_facts.gd")
const PlanPreview := preload("res://game/ui/plan_preview.gd")

const WAR := "res://wars/20261210T124851-1796907404.json"

var _save_was := ""
var _d: Dictionary = {}


func run(report: Callable, tree: SceneTree = null) -> void:
	if tree == null:
		return
	_save_was = Session.SAVE_PATH
	Session.SAVE_PATH = "user://test_v29e_save_%d.json" % OS.get_process_id()
	_d = JSON.parse_string(FileAccess.get_file_as_string(WAR))
	_melee_held(report, tree)
	_fortune_offered(report)
	_scramble(report, tree)
	_capped(report, tree)
	_haven_card(report, tree)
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


func _melee_held(report: Callable, tree: SceneTree) -> void:
	var s: Node = _at_round(tree, 5)
	var sheets: Array = []
	for raw in (_d["sheets"] as Array)[5]:
		sheets.append(Types.Sheet.from_dict(raw))
	var res: Dictionary = Resolve.resolve_round(s.world.clone(), s.map, sheets, s.match_seed)
	var held: Array = (res["events"] as Array).filter(func(e): return str(e.get("kind", "")) == Types.EVENT_MELEE and str(e.get("to", "")) == "shoal")
	var said := ""
	var lost := -1
	if held.size() == 1:
		var e: Dictionary = held[0]
		said = Recap.melee_cost(s, e)
		lost = int(e.get("defenderSize", 0)) - int(e.get("defenderLeft", 0))
	report.call(held.size() == 1 and lost > 0 and said == "; you lost %d" % lost,
		"F3 round 6: Shoal held against two columns says what it cost (%d fell; said \"%s\")" % [lost, said])
	## a melee nobody at the table fought in says nothing of losses
	var other := {"defenderId": "blue", "defenderSize": 5, "defenderLeft": 2, "fronts": [{"attackerId": "green", "size": 4, "left": 0}]}
	report.call(Recap.melee_cost(s, other) == "", "F3: a melee between two others has no cost line for the table")
	var att := {"defenderId": "blue", "defenderSize": 5, "defenderLeft": 2, "fronts": [{"attackerId": "red", "size": 4, "left": 0},
		{"attackerId": "red", "size": 3, "left": 2, "fellBack": true}]}
	report.call(Recap.melee_cost(s, att) == "; you lost 5", "F3: the player's columns thrown back count those that fell, not those that fell back (\"%s\")" % Recap.melee_cost(s, att))
	s.clear_save()
	s.queue_free()


func _fortune_offered(report: Callable) -> void:
	var calls: Dictionary = {}
	for raw in (_d["sheets"] as Array)[0]:
		if str(raw.get("playerId", "")) == "red":
			calls = raw.get("calls", {})
	var c: Array = calls.get("invasion|peak|green|haven", [])
	report.call(c.size() == 1 and str(c[0]) == Combat.CALL_STAND,
		"F11 round 1: Fortune was offered at Peak and the player's answer was let it stand (%s)" % str(calls))


func _scramble(report: Callable, tree: SceneTree) -> void:
	var s: Node = _at_round(tree, 4)
	var sheets: Array = []
	for raw in (_d["sheets"] as Array)[4]:
		sheets.append(Types.Sheet.from_dict(raw))
	var res: Dictionary = Resolve.resolve_round(s.world.clone(), s.map, sheets, s.match_seed)
	var sc: Array = (res["events"] as Array).filter(func(e): return str(e.get("kind", "")) == Types.EVENT_SCRAMBLE and str(e.get("to", "")) == "haven")
	var said: String = Recap.scramble_said(s, sc[0], "you", 1) if sc.size() == 1 else ""
	report.call(said.begins_with("Captain Oren won the scramble for Haven against you: ") and said.ends_with(": its defenders fell, and the columns left standing turned on each other."),
		"F8 round 5: the scramble for Haven says what a scramble is (\"%s\", after %s)" % [said, str(sc[0].get("after", "")) if sc.size() == 1 else "none"])
	s.clear_save()
	s.queue_free()


func _capped(report: Callable, tree: SceneTree) -> void:
	var s: Node = _at_round(tree, 5)
	var d: Types.Sheet = Counsel.draft(s)
	var line: String = ""
	for l in Counsel.explain(s, d):
		if str(l[0]) == "reinforce":
			line = str(l[1])
	var full: Array = []
	var said_ok := true
	for k in d.placements.keys():
		var cap: int = s.place_cap(str(k))
		var n: int = int(d.placements[k])
		var says: bool = line.contains("%d on %s (all it can take)" % [n, s.hex_name(str(k))])
		if n >= cap:
			full.append(str(k))
		if says != (n >= cap):
			said_ok = false
	report.call(full.has("shoal") and said_ok and line.contains("1 on Shoal (all it can take)") and line.ends_with(" A land can take 1 recruit a round, plus 1 for each land of ours beside it."),
		"F6 round 6: the plan says Shoal is full and why, and says it of every land it fills and no other (\"%s\")" % line)
	s.clear_save()
	s.queue_free()


func _haven_card(report: Callable, tree: SceneTree) -> void:
	## F8, the card's half: "94% against the 2 there" read as a promise while Oren's men stood beside Haven
	var s: Node = _at_round(tree, 4)
	var line: String = str(PlanPreview.reason(s, "haven", {"peak": 5})[1])
	report.call(line.ends_with("if nobody else marches on it.") and BoardFacts.rival_beside(s, "haven", s.world.get_territory("haven").owner),
		"F8 round 5: the plan's line for Haven says the chance holds only if nobody else marches on it (\"%s\")" % line)
	var quiet: Array = []
	for id in s.world.territories.keys():
		var ts: Types.TerritoryState = s.world.get_territory(str(id))
		if ts.owner != s.planner and ts.owner != Types.UNOCCUPIED and not BoardFacts.rival_beside(s, str(id), ts.owner):
			var l2: String = str(PlanPreview.reason(s, str(id), {"x": 3})[1])
			if l2.contains("nobody else"):
				quiet.append(str(id))
	report.call(quiet.is_empty(), "F8: a land with no third commander beside it says nothing of anyone else (%s)" % str(quiet))
	s.clear_save()
	s.queue_free()
