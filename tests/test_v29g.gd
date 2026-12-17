## v2.9.4, the bugs night (17 Dec 2026): the playtester's nine against bb21007, where a kernel test can see them.
##   B-021  the capital chip's guard counts frames as well as the clock (land_card.gd capital_guarded)
##   B-022  the designed tutorial's rounds 1 and 2 say a threatened land's men without "dug in", round 3's lesson
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const Counsel := preload("res://game/core/counsel.gd")
const Tutorial := preload("res://game/core/tutorial.gd")

var _save_was := ""


func run(report: Callable, tree: SceneTree = null) -> void:
	if tree == null:
		return
	_save_was = Session.SAVE_PATH
	Session.SAVE_PATH = "user://test_v29g_save_%d.json" % OS.get_process_id()
	_held_words(report)
	_tutorial_words(report, tree)
	Session.new().clear_save()
	Session.SAVE_PATH = _save_was


func _held_words(report: Callable) -> void:
	var t := Types.TerritoryState.new()
	t.owner = "red"
	t.armies = 2
	t.garrison = 2
	var t1 := Types.TerritoryState.new()
	t1.owner = "red"
	t1.armies = 1
	t1.garrison = 1
	report.call(Counsel.held_said(t) == "2 and 2 dug in" and Counsel.held_said(t, true) == "2 and 2 dug in",
		"B-022: a war that has taught digging in says it as before (\"%s\")" % Counsel.held_said(t))
	var early: String = Counsel.held_said(t, false)
	var one: String = Counsel.held_said(t1, false)
	report.call(early == "2 and 2 who stay home" and not early.contains("dug in") and not one.contains("dug in") and one.contains("1"),
		"B-022: before its lesson the same two numbers, said without \"dug in\" (\"%s\", \"%s\")" % [early, one])


func _tutorial_words(report: Callable, tree: SceneTree) -> void:
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.new_game(Tutorial.config("Dad"))
	report.call(Tutorial.staged(s) and int(s.world.round) == 1 and not Tutorial.dug_in_taught(s),
		"B-022: the designed war's round 1 hasn't taught digging in")
	## every word the advisor's counsel could say in round 1, with Oren able to bring far more than we hold
	s.world.get_territory("ridge").armies = 12
	var said: Array = []
	for it in Counsel.advice(s):
		said.append(str((it as Dictionary).get("text", "")))
	var threat: Array = said.filter(func(x): return str(x).contains("could bring up to"))
	var named: Array = said.filter(func(x): return str(x).to_lower().contains("dug in") or str(x).to_lower().contains("shield"))
	report.call(not threat.is_empty() and named.is_empty(),
		"B-022: round 1's threat line says the men without the shield or \"dug in\" (%s)" % str(threat))
	s.world.round = 3
	report.call(Tutorial.dug_in_taught(s), "B-022: from round 3, its lesson's round, the advisor may say it")
	var later: Array = []
	for it in Counsel.advice(s):
		later.append(str((it as Dictionary).get("text", "")))
	report.call(not later.filter(func(x): return str(x).contains("dug in")).is_empty(),
		"B-022: ...and round 3's threat line does (%s)" % str(later.filter(func(x): return str(x).contains("could bring up to"))))
	s.queue_free()
	## an ordinary war says it from the first round
	var o: Node = Session.new()
	o.instant = true
	tree.root.add_child(o)
	o.new_game({"map": "res://maps/knife7.json", "seed": 7, "timer": 0, "deal": "random", "seats": [{"id": "red", "name": "Dad", "kind": "human", "ai": ""}, {"id": "blue", "name": "Oren", "kind": "ai", "ai": "oren"}]})
	report.call(Tutorial.dug_in_taught(o), "B-022: an ordinary war knows nothing of the lesson order")
	o.queue_free()
