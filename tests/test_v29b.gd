## v2.9.1: round 8's first-time player (the tutorial, five rounds, on cd2284b), the words and numbers. The screen only:
## no rule changed, new games are still rules 25. Here, with no screen (the pictures are probe v29b's):
##   F3/F10 a land taken with men in it is a fight, never a walk-in ("left nobody behind" was told of Ridge with 3
##          standing): the report, the moments, the chronicle; every column's losses; a favour spent is named
##   F4     one definition of a land left open (BoardFacts.walk_ins, could_take), for the plan's rings, the doors, the
##          seal's warning and the tutorial's stop; the stop comes every turn, not once a tutorial
##   F5     the tutorial's words follow the advisor's plan once it is on the sheet
##   F6     "up to N" names every land N is summed over, and the map's ⚔ when it counts more; the token's numbers
##          first on the order card; the battles won add up
##   F7     the standing order's meaning on the card, and the reserves it may call: from where, and what stays
##   F11    the score's rule with this map's figure; the chart's lines on whole steps
##   marks  the plan's odds are a chance ("70% if he doesn't reinforce"), never "LIKELY"
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const BoardFacts := preload("res://game/core/board_facts.gd")
const Counsel := preload("res://game/core/counsel.gd")
const Tutorial := preload("res://game/core/tutorial.gd")
const Career := preload("res://game/core/career.gd")
const Recap := preload("res://game/ui/recap.gd")
const Moments := preload("res://game/ui/moments.gd")
const Chronicle := preload("res://game/ui/chronicle.gd")
const PlanPreview := preload("res://game/ui/plan_preview.gd")
const Style := preload("res://game/core/style.gd")

var _save_was := ""


func run(report: Callable, tree: SceneTree = null) -> void:
	_pure(report)
	if tree == null:
		return
	_save_was = Session.SAVE_PATH
	Session.SAVE_PATH = "user://test_v29b_save_%d.json" % OS.get_process_id()
	var s: Node = _tutorial(tree)
	_report_words(report, s)
	_story(report, s)
	_open(report, s, tree)
	_plan_words(report, tree)
	_card_words(report, tree)
	_battles(report, s)
	s.clear_save()
	s.queue_free()
	Session.SAVE_PATH = _save_was


func _pure(report: Callable) -> void:
	## F4: more could come than stand: open; as many as could come: not
	report.call(BoardFacts.could_take(5, 3) and not BoardFacts.could_take(3, 3) and not BoardFacts.could_take(2, 3),
		"F4: a land a rival could take is one more could come at than stand in it (5 against 3 yes, 3 against 3 no)")
	## F6: every land the number is summed over
	var names := func(x: String) -> String: return x.capitalize()
	report.call(BoardFacts.froms_said(["beacon"], names) == "Beacon" and BoardFacts.froms_said(["beacon", "mill"], names) == "Beacon and Mill"
		and BoardFacts.froms_said(["a", "b", "c"], names) == "A, B and C", "F6: \"from Beacon and Mill\", every land the punch is summed over")
	## F11: the chart's lines at whole steps, the top on one
	var ok_grid := true
	for mx in [1, 2, 3, 4, 5, 7, 9, 13, 24]:
		var g: Array = Recap.chart_grid(mx)
		ok_grid = ok_grid and int(g[0]) >= 1 and int(g[1]) >= mx and int(g[1]) % int(g[0]) == 0 and int(g[1]) / int(g[0]) <= 4
	report.call(ok_grid and Recap.chart_grid(3) == [1, 3] and Recap.chart_grid(7) == [2, 8],
		"F11: the chart's lines are whole steps, its top on one (3 lands: lines 0..3; 7: 0, 2, 4, 6, 8; was 7/4 = 1.75 a line)")
	## F8: a tooltip's lines fit the screen
	var long: String = Style.tip_lines("word ".repeat(80).strip_edges() + "\nshort line", 88)
	var widest := 0
	for ln in long.split("\n"):
		widest = maxi(widest, ln.length())
	report.call(widest <= 88 and long.ends_with("\nshort line") and long.replace("\n", " ").split(" ", false).size() == 82,
		"F8: a long tooltip is broken into lines of at most 88 characters, every word kept (widest %d)" % widest)
	## the promise marks: a chance, never "LIKELY"
	var c1: String = PlanPreview.chance_said(0.86, true)
	var c2: String = PlanPreview.chance_said(0.7, false)
	report.call(c1 == "86% if he doesn't reinforce" and c2 == "70% as it stands" and not c1.to_upper().contains("LIKELY"),
		"marks: the plan's odds on the map are a chance and say what it hangs on (\"%s\", \"%s\")" % [c1, c2])


func _tutorial(tree: SceneTree) -> Node:
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.new_game(Tutorial.config("You"))
	return s


# ---------------------------------------------------------------- F3, F10: the report's words

func _report_words(report: Callable, s: Node) -> void:
	var post: Types.World = s.world.clone()
	post.set_hex("ridge", "blue", 2)
	post.set_hex("docks", "blue", 3)
	s.pre_world = s.world.clone()
	s.pre_world.set_hex("ridge", "red", 3)
	s.world = post
	s.history = []
	for r in 3:
		s.history.append({"round": r, "score": {"red": 3, "blue": 3}, "terr": {"red": 3, "blue": 2}, "story": []})
	## round 8's round 5: Ridge sent 5 on Beacon and kept 3; Oren's 4 from Mill took it against the 3; Docks was
	## emptied, and nobody stood in it when Oren's 3 walked in; Ridge's 5 took Beacon with 1 left; Oren called on
	## Fortune's favour defending Beacon; a column thrown back at Mill (6 against 6) cost 6
	s.events = [
		{"kind": Types.EVENT_VACATED, "from": "ridge", "to": "beacon", "playerId": "red", "strength": 5},
		{"kind": Types.EVENT_VACATED, "from": "docks", "to": "quarry", "playerId": "red", "strength": 2},
		{"kind": Types.EVENT_VACATED, "from": "gate", "to": "mill", "playerId": "red", "strength": 6},
		{"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "blue", "attackerSize": 5, "defenderSize": 2, "attackerWon": true, "winnerRemaining": 1, "to": "beacon", "from": "ridge",
			"defCalls": [{"at": 1, "call": "F", "by": "blue", "side": "d"}]},
		{"kind": Types.EVENT_OCCUPIED, "terrId": "beacon", "playerId": "red", "previousOwner": "blue", "armies": 1},
		{"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "blue", "attackerSize": 6, "defenderSize": 6, "attackerWon": false, "winnerRemaining": 2, "to": "mill", "from": "gate"},
		{"kind": Types.EVENT_INVASION, "attackerId": "blue", "defenderId": "red", "attackerSize": 4, "defenderSize": 3, "attackerWon": true, "winnerRemaining": 2, "to": "ridge", "from": "mill"},
		{"kind": Types.EVENT_OCCUPIED, "terrId": "ridge", "playerId": "blue", "previousOwner": "red", "armies": 2},
		{"kind": Types.EVENT_OCCUPIED, "terrId": "docks", "playerId": "blue", "previousOwner": "red", "armies": 3}]
	var rc: Control = Recap.new()
	rc.session = s
	var texts: Array = rc.lines_of_round().map(func(l): return str(l["text"]))
	rc.free()
	var ridge: Array = texts.filter(func(t): return str(t).contains("Ridge from you"))
	report.call(ridge.size() == 1 and str(ridge[0]).contains("4 against 3") and str(ridge[0]).contains("marching from Mill") and str(ridge[0]).contains("Beacon")
		and not texts.any(func(t): return str(t).contains("Walk-in") and str(t).contains("Ridge")),
		"F3: Ridge, taken 4 against its 3, is a fight with its numbers, the road it came by and where Ridge's men had gone, never a walk-in (%s)" % str(ridge))
	report.call(texts.any(func(t): return str(t).begins_with("Walk-in") and str(t).contains("Docks")),
		"F3: Docks, which nobody stood in, is still the walk-in it was (%s)" % str(texts.filter(func(t): return str(t).contains("Docks"))))
	var cols: Array = texts.filter(func(t): return str(t).begins_with("Your columns"))
	report.call(cols.size() == 1 and str(cols[0]).contains("Ridge to Beacon, 5 sent: 4 fell, 1 came through") and str(cols[0]).contains("Docks to Quarry, 2 sent")
		and str(cols[0]).contains("The Gate to Mill, 6 sent: all 6 fell"),
		"F10: every column the sheet sent is accounted for, how many went and how many came through (%s)" % str(cols))
	report.call(texts.any(func(t): return str(t).contains("held Mill against you") and str(t).contains("6 against 6") and str(t).contains("you lost 6")),
		"F10: an assault thrown back says what it cost (%s)" % str(texts.filter(func(t): return str(t).contains("Mill"))))
	report.call(texts.any(func(t): return str(t).contains("Captain Oren called on Fortune's favour at Beacon")),
		"F10: a favour spent is named in the report, the defender's too (%s)" % str(texts.filter(func(t): return str(t).contains("Fortune"))))


func _story(report: Callable, s: Node) -> void:
	## F3: the moments and the chronicle tell a land fought for as taken, never "left nobody behind"
	var facts: Array = Moments.offences(s.events, s.pre_world, s.map)
	var kind_of := {}
	for f in facts:
		kind_of[str(f.get("land", ""))] = str(f.get("kind", ""))
	report.call(str(kind_of.get("ridge", "")) == "took" and str(kind_of.get("docks", "")) == "walkin",
		"F3: the war's story: Ridge (3 stood) was taken, Docks (nobody) walked into (%s)" % str(kind_of))
	## the engine's story calls every land its owner marched out of a "walkin" (engine/story.gd, untouched): the
	## chronicle tells it as a walk-in only where the round's events say nobody stood
	var an := {"rounds": [{"round": 5, "story": [{"kind": "walkin", "by": "blue", "from": "red", "land": "ridge", "n": 2}], "events": s.events}]}
	var said: Array = Chronicle.lines(s, an).map(func(l): return str(l["text"]))
	report.call(not said.any(func(t): return str(t).contains("left nobody behind") or str(t).contains("walked in") or str(t).contains("stripped")),
		"F3: the chronicle never says \"left nobody behind\" of a land men stood in (%s)" % str(said))
	an["rounds"][0]["events"] = []
	var said2: Array = Chronicle.lines(s, an).map(func(l): return str(l["text"]))
	report.call(said2.any(func(t): return str(t).contains("walked in") or str(t).contains("walked right in")),
		"F3: ...and still tells a true walk-in as one (%s)" % str(said2))


# ---------------------------------------------------------------- F4, F5: one definition, the stop, the plan

func _open(report: Callable, s0: Node, tree: SceneTree) -> void:
	var s: Node = _tutorial(tree)
	## round 8's round 5 on the tutorial's map: Ridge ours with 7 and its shield, Beacon and Mill Oren's with 4
	s.world.set_hex("ridge", "red", 7)
	s.world.get_territory("ridge").garrison = 1
	s.world.set_hex("beacon", "blue", 4)
	s.world.set_hex("mill", "blue", 4)
	s.world.get_territory("mill").garrison = 1
	s.auto_deploy()
	s.begin_orders()
	for raw in s.sheet().packets.duplicate():
		s.remove_packet(0)
	## (what Ridge holds once the recruits are in: the column takes all but two who could march, so 3 stay with the
	## shield, as round 8's round 5 left it)
	var can: int = s.projected_world().get_territory("ridge").armies
	s.set_attack("ridge", "beacon")
	var i: int = s.packet_index("ridge", "beacon")
	s.set_packet_strength(i, can - 2)
	var left: int = s.projected_world().get_territory("ridge").held()
	var wi: Array = BoardFacts.walk_ins(s.projected_world(), s.map, s.planner, s.sheet())
	var ridge: Dictionary = {}
	for o in wi:
		if str(o["land"]) == "ridge":
			ridge = o
	report.call(not ridge.is_empty() and int(ridge["max"]) > left and (ridge["froms"] as Array) == ["mill"],
		"F4: the column on Beacon leaves Ridge open to Mill: %d could come against %d (under the old threat line, a clear 3 over, no ring and no stop) (%s)" % [int(ridge.get("max", 0)), left, str(ridge)])
	var tut: Array = Tutorial.open_lands(s).map(func(o): return str(o["land"]))
	var rings: Array = Counsel.left_open(s, s.sheet()).map(func(o): return str(o["land"]))
	report.call(tut == wi.map(func(o): return str(o["land"])) and rings == tut,
		"F4: the tutorial's stop and the plan's rings name the same lands as the doors and the seal's warning (%s, %s)" % [str(tut), str(rings)])
	## the stop: every turn, not once a tutorial (round 4's caught it, round 5's didn't)
	var gs := _Gs.new()
	gs.session = s
	gs.set_meta(Tutorial.TAUGHT, true)
	var o1: Dictionary = Tutorial.to_stop(gs)
	report.call(str(o1.get("land", "")) == "ridge", "F4: a tutorial already taught still stops a sheet that leaves Ridge open (%s)" % str(o1.get("land", "none")))
	gs.free()
	## F5: the tutorial's words follow the plan once it is on the sheet
	var s2: Node = _tutorial(tree)
	s2.auto_deploy()
	s2.begin_orders()
	Counsel.adopt(s2, Counsel.draft(s2))
	var after: Dictionary = Counsel.lesson(s2, -1)
	var into_ridge := 0
	for raw in s2.sheet().packets:
		if (raw as Types.Packet).to_id == "ridge":
			into_ridge += (raw as Types.Packet).strength
	report.call(into_ridge > 0 or (str(after.get("key", "")) == "t-r1p" and str(after.get("text", "")).begins_with("The advisor's plan is on your sheet") and not str(after.get("text", "")).contains("Strike Ridge")),
		"F5: with the plan taken, round 1's words say what is on the sheet, not \"Strike Ridge\" (%s: \"%s\")" % [str(after.get("key", "")), str(after.get("text", ""))])
	s2.clear_save()
	s2.queue_free()
	s.clear_save()
	s.queue_free()


func _plan_words(report: Callable, tree: SceneTree) -> void:
	var s: Node = _tutorial(tree)
	s.world.set_hex("ridge", "red", 7)
	s.world.get_territory("ridge").garrison = 1
	s.world.set_hex("beacon", "blue", 4)
	s.world.set_hex("mill", "blue", 4)
	s.auto_deploy()
	s.begin_orders()
	var sh := Types.Sheet.new()
	sh.player_id = s.planner
	var p := Types.Packet.new()
	p.from_id = "ridge"
	p.to_id = "beacon"
	p.strength = 5
	sh.packets.append(p)
	var v: Dictionary = PlanPreview.of(s, sh)
	var notes: Array = v["open_notes"]
	report.call(notes.size() == 1 and str(notes[0]["land"]) == "ridge" and str(notes[0]["text"]).begins_with("Ridge keeps ") and str(notes[0]["text"]).contains("could bring up to")
		and str(notes[0]["text"]).ends_with("?") and (v["open"] as Array) == ["ridge"],
		"F4: a ringed land's note says how many against how many, a question (%s)" % str(notes))
	var n0: String = str((v["notes"] as Array)[0]["short"]) if not (v["notes"] as Array).is_empty() else ""
	report.call(n0.contains("%") and not n0.to_upper().contains("LIKELY"), "marks: the plan's note on the map is a chance (\"%s\")" % n0)
	s.clear_save()
	s.queue_free()


# ---------------------------------------------------------------- F6, F7: the order card's words

func _card_words(report: Callable, tree: SceneTree) -> void:
	var OC: Script = load("res://game/ui/order_card.gd")
	var s: Node = _tutorial(tree)
	s.world.set_hex("ridge", "red", 7)
	s.world.get_territory("ridge").garrison = 1
	s.world.set_hex("beacon", "blue", 2)
	s.world.set_hex("mill", "blue", 4)
	s.auto_deploy()
	s.begin_orders()
	for raw in s.sheet().packets.duplicate():
		s.remove_packet(0)
	s.set_attack("ridge", "mill")
	s.set_packet_strength(s.packet_index("ridge", "mill"), 3)
	var th: Dictionary = BoardFacts.threat_on(s.world, s.map, s.planner, "ridge", {"mill": true})
	var said: String = OC.reach_said(s, "ridge", "mill", th)
	var all: Dictionary = BoardFacts.threat_on(s.projected_world(), s.map, s.planner, "ridge")
	report.call(said.contains("against Ridge, from Beacon") and said.contains("Counting Mill too") and said.contains("up to %d (the map's ⚔)" % int(all["max"])),
		"F6: the card's \"up to %d\" names the land it threatens and where from, and why the map's ⚔%d is bigger (\"%s\")" % [int(th["max"]), int(all["max"]), said])
	report.call(str(OC.home_words("The Gate", 5, 1)) == "The Gate keeps 5 who could march + 1 in the garrison: 6 at home",
		"F6: the card says the token's own numbers first, the badge's 5 and the shield's 1, then their sum as what it is")
	var st: String = OC.stance_said(s, "judgment", "ridge")
	var res: int = s.reserves_at("ridge")
	report.call(st.begins_with("Calls the reserves") and (res <= 0 or (st.contains("the %d still in Ridge" % res) and st.contains("Ridge keeps"))),
		"F7: the standing order's meaning stands on the card, and the reserves it may call: from where, and what stays (\"%s\")" % st)
	report.call(str(OC.stance_said(s, "hold", "ridge")) == "Never falls back, never calls the reserves.", "F7: To the last man calls no reserves, and says only that")
	s.clear_save()
	s.queue_free()


# ---------------------------------------------------------------- F6: the battles won add up; F11: the score's figure

func _battles(report: Callable, s: Node) -> void:
	var evs: Array = [
		{"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "neutral", "attackerSize": 6, "defenderSize": 3, "attackerWon": true, "winnerRemaining": 5, "to": "quarry"},
		{"kind": Types.EVENT_INVASION, "attackerId": "blue", "defenderId": "neutral", "attackerSize": 4, "defenderSize": 1, "attackerWon": true, "winnerRemaining": 3, "to": "beacon"},
		{"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "blue", "attackerSize": 3, "defenderSize": 1, "attackerWon": true, "winnerRemaining": 2, "to": "ridge"},
		{"kind": Types.EVENT_INVASION, "attackerId": "blue", "defenderId": "red", "attackerSize": 5, "defenderSize": 5, "attackerWon": false, "winnerRemaining": 2, "to": "ridge"},
		{"kind": Types.EVENT_CLASH, "playerA": "red", "playerB": "blue", "sizeA": 5, "sizeB": 4, "winnerId": "red", "winnerRemaining": 1},
		{"kind": Types.EVENT_INVASION, "attackerId": "blue", "defenderId": "red", "attackerSize": 4, "defenderSize": 3, "attackerWon": true, "winnerRemaining": 2, "to": "ridge"}]
	var l: Dictionary = Career.battle_ledger([{"events": evs}], "red", "blue")
	report.call(int(l["shared"]) == 4 and int(l["won"]["red"]) + int(l["won"]["blue"]) == int(l["shared"]) and int(l["won"]["red"]) == 3
		and (l["own"]["red"] as Array) == [1, 1] and (l["own"]["blue"] as Array) == [1, 1],
		"F6: the battles split as they add up: 4 between them (3 and 1), one each against the neutral lands (%s)" % str(l))
	var side: Dictionary = Career.battle_ledger([{"events": [{"kind": Types.EVENT_MELEE, "defenderId": "neutral", "defenderLeft": 0, "fronts": [
		{"attackerId": "red", "left": 5}, {"attackerId": "blue", "left": 3}]}]}], "red", "blue")
	report.call(int(side["shared"]) == 0 and (side["own"]["red"] as Array) == [1, 1] and (side["own"]["blue"] as Array) == [1, 1], "v2.11: two who storm the neutral land side by side fought the garrison, not each other (%s)" % str(side))
	var line: String = Career.battles_said(s, [{"events": evs}])
	report.call(line.begins_with("You and Captain Oren fought 4 battles against each other: you won 3, Captain Oren 1.") and line.contains("Against the neutral lands, you won 1 of 1, Captain Oren won 1 of 1."),
		"F6: the standings' line says how \"5 of 8\" and \"4 of 8\" add up (\"%s\")" % line)
	var sc: String = Recap.score_said(s.map)
	report.call(not sc.contains("+3") and sc.contains("+2"), "F11: the Score rule's figure is this map's (the Isthmus pays +2 a region): \"%s\"" % sc)


class _Gs extends Control:
	var session: Node
