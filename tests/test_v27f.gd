## v2.7 (the first lane): the tutorial as a designed war, and the board's marks (game/core/tutorial.gd,
## game/board/board_marks.gd). The same position every time; the lessons one idea a round in the order Dad needs
## them; the seal's guard that stops a sheet leaving a land for Oren, once, and mends it; the marks arriving
## with their lessons; and an ordinary war untouched by any of it. Oren's staged sheets are played here as the
## rules lane's scenario.script plays them (Tutorial.SCRIPT, made legal), so the war is the one Dad will meet.
extends RefCounted

const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Income := preload("res://engine/income.gd")
const Validate := preload("res://engine/validate.gd")
const Session := preload("res://game/core/session.gd")
const Tutorial := preload("res://game/core/tutorial.gd")
const Counsel := preload("res://game/core/counsel.gd")
const BoardMarks := preload("res://game/board/board_marks.gd")
const BoardFacts := preload("res://game/core/board_facts.gd")

var _save_was := ""


func run(report: Callable, tree: SceneTree) -> void:
	_save_was = Session.SAVE_PATH
	Session.SAVE_PATH = "user://test_v27f_save_%d.json" % OS.get_process_id()
	_config(report)
	_designed_war(report, tree)
	_marks_any_war(report, tree)
	_old_tutorial(report, tree)
	Session.new().clear_save()
	Session.SAVE_PATH = _save_was


func _session(tree: SceneTree, cfg: Dictionary) -> Node:
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.new_game(cfg)
	return s


func _key(s: Node) -> String:
	return str(Counsel.lesson(s, -1).get("key", ""))


func _text(s: Node) -> String:
	return str(Counsel.lesson(s, -1).get("text", ""))


func _staged(s: Node, r: int) -> Types.Sheet:
	## Oren's staged sheet for round r, made legal as scenario.script makes it (placements within the room,
	## "n" no more than can march)
	var sh := Types.Sheet.new()
	sh.player_id = "blue"
	var st: Dictionary = Tutorial.SCRIPT[str(r)]["blue"]
	var budget: int = Income.income_of(s.world, s.map, "blue")
	for t in (st["place"] as Dictionary).keys():
		if s.world.get_territory(str(t)).owner == "blue":
			var n: int = mini(int(st["place"][t]), mini(budget, Income.cap_of(s.world, s.map, str(t))))
			if n > 0:
				sh.placements[str(t)] = n
				budget -= n
	var after: Types.World = s.world.clone()
	Validate._apply_placements_to(after, s.map, sh)
	for a in st["attacks"]:
		var fs: Types.TerritoryState = after.get_territory(str(a["from"]))
		if fs.owner != "blue" or after.get_territory(str(a["to"])).owner == "blue":
			continue
		var p := Types.Packet.new()
		p.from_id = str(a["from"])
		p.to_id = str(a["to"])
		p.strength = mini(int(a["n"]), Income.max_send(fs))
		p.stance = "hold"
		if p.strength >= 1:
			sh.packets.append(p)
	return sh


func _config(report: Callable) -> void:
	var c: Dictionary = Tutorial.config("Dad")
	var sc: Dictionary = c["scenario"]
	report.call(str(c["map"]).ends_with("knife7.json") and int(c["seed"]) == Tutorial.SEED and bool(c["tutorial"]) and str(sc["id"]) == Tutorial.ID and int(sc["rounds"]) == 5,
		"the tutorial is a designed war: the Isthmus, a fixed seed, five rounds, a scenario of its own")
	report.call((sc["start"]["lands"] as Dictionary).size() == 7 and str(sc["start"]["capitals"]["red"]) == "harbor" and (sc["script"] as Dictionary).has("1") and (sc["script"] as Dictionary).has("2"),
		"the same position every time (all seven lands drawn, our capital Harbor), and Oren's first two rounds staged")
	report.call(str(c["seats"][0]["name"]) == "Dad" and str(c["seats"][1]["ai"]) == "oren", "the player's name, against Captain Oren")


func _designed_war(report: Callable, tree: SceneTree) -> void:
	var s: Node = _session(tree, Tutorial.config("You"))
	report.call(Tutorial.staged(s) and s.phase == Session.Phase.PLANNING and s.world.round == 1 and s.plan_step == "reinforce",
		"it opens on round 1's recruits, with no deployment (phase %d)" % s.phase)
	## round 1: where recruits go, before any of them could vanish
	report.call(_key(s) == "t-r1a" and _text(s).contains("The Gate can take 3"), "round 1 begins with where recruits can go: \"%s\"" % _text(s))
	var m1: Dictionary = BoardMarks.of(s, BoardFacts.threats(s.projected_world(), s.map, "red"))
	report.call(m1["threat"] is Dictionary and (m1["threat"] as Dictionary).is_empty() and str(m1["ceiling"]) == "none", "round 1: no sword plates and no ≤ yet (%s)" % str(m1))
	while s.placed_on("gate") < s.place_cap("gate"):
		s.add_place("gate", 1)
	report.call(_key(s) == "t-r1a3", "The Gate full, the lesson says where the rest go: \"%s\"" % _text(s))
	for t in ["docks", "harbor"]:
		while s.placeable_left() > 0 and s.add_place(t, 1) == "":
			pass
	report.call(_key(s) == "t-placed" and s.no_room() == 0 and s.placed_total() == s.income_total(), "every recruit has room in round 1 (%d of %d)" % [s.placed_total(), s.income_total()])
	s.begin_orders()
	report.call(_key(s) == "t-r1b" and _text(s).begins_with("Now the heart of the game: every order happens at once"), "the orders open on the game's one idea: \"%s\"" % _text(s))
	s.set_attack("gate", "ridge")
	report.call(_key(s) == "t-r1c" and _text(s).contains("The Gate keeps 1") and Tutorial.open_lands(s).is_empty(),
		"striking Ridge with everyone, the lesson says what The Gate keeps, and no rival could walk in (Quarry's locals never march)")
	for raw in s.sheet().packets:
		(raw as Types.Packet).stance = "hold"
	var oren1: Types.Sheet = _staged(s, 1)
	if s.has_method("staged_for"):
		report.call(not (s.staged_for("blue") as Dictionary).is_empty(), "the session stages Oren's round 1 itself (the rules lane's scenario.script)")
	else:
		s.locked["blue"] = oren1 ## (until the seam is in: played as it will play it)
	report.call(oren1.packets.size() == 1 and oren1.packets[0].from_id == "ridge" and oren1.packets[0].to_id == "beacon",
		"Oren's round 1: he marches out of Ridge onto Beacon")
	report.call(s.lock() == "", "round 1 seals")
	if s.phase == Session.Phase.CINEMA:
		s.cinema_done()
	var walked := false
	for f in (s.history[1] as Dictionary).get("story", []):
		walked = walked or (str(f.get("kind", "")) == "walkin" and str(f.get("by", "")) == "red" and str(f.get("land", "")) == "ridge")
	report.call(s.world.get_territory("ridge").owner == "red" and walked and s.world.get_territory("harbor").owner == "red",
		"round 1: he walks into Ridge while Oren is away, and his capital stands (the story: %s)" % str((s.history[1] as Dictionary).get("story", [])))
	s.next_round()
	## v2.9.1 (round 8, F3): Oren's garrison stays in Ridge when he marches, so it is a fight, told as the open door
	var stood_r := 0
	for e in s.events:
		if str(e.get("kind", "")) == Types.EVENT_INVASION and str(e.get("to", "")) == "ridge":
			stood_r = int(e.get("defenderSize", 0))
	var lead_t: String = str(Tutorial.march_item(s).get("text", ""))
	report.call(s.phase == Session.Phase.MANEUVER and (lead_t.begins_with("That was the open door") if stood_r > 0 else lead_t.begins_with("That was a walk-in")) and (stood_r == 0 or not "walk-in" in lead_t),
		"the regroup names the open door, a walk-in only when nobody stood (%d stood): \"%s\"" % [stood_r, lead_t])
	s.lock()
	## round 2: the danger
	report.call(s.world.round == 2 and _key(s) == "t-r2a" and _text(s).contains("Ridge can take 2"), "round 2 begins with Ridge's room and what faces it: \"%s\"" % _text(s))
	var m2: Dictionary = BoardMarks.of(s, {})
	report.call(not (m2["threat"] is Dictionary and (m2["threat"] as Dictionary).is_empty() and s.plan_step == "orders") and str(m2["ceiling"]) == "none", "round 2: the sword plates come in; the ≤ waits for round 4 (%s)" % str(m2))
	while s.placed_on("ridge") < s.place_cap("ridge"):
		s.add_place("ridge", 1)
	s.auto_deploy()
	s.begin_orders()
	report.call(_key(s) == "t-r2b", "round 2's orders point at Mill, Oren's capital: \"%s\"" % _text(s))
	s.set_attack("ridge", "mill")
	var open: Array = Tutorial.open_lands(s)
	report.call(open.size() == 1 and str(open[0]["land"]) == "ridge" and str(open[0]["from"]) == "beacon" and int(open[0]["left"]) == 1 and _key(s) == "t-r2d",
		"sending everyone from Ridge leaves it open to Beacon's men: the seal will stop (%s)" % str(open))
	var said: Array = Tutorial.words(s, open[0])
	report.call(str(said[0]) == "Ridge would keep 1" and str(said[1]).contains("Beacon") and str(said[1]).contains("one man won't stop him"), "the stop says it plainly: \"%s\" / \"%s\" / [%s]" % said)
	Tutorial.mend(s, open[0])
	report.call(Tutorial.open_lands(s).is_empty() and s.projected_world().get_territory("ridge").held() >= int(open[0]["keep"]) and (_key(s) == "t-r2e" or _key(s) == "t-r2c"),
		"its first button mends the sheet: Ridge keeps %d, and the lesson says so (\"%s\")" % [s.projected_world().get_territory("ridge").held(), _text(s)])
	for raw in s.sheet().packets:
		(raw as Types.Packet).stance = "hold"
	if not s.has_method("staged_for"):
		s.locked["blue"] = _staged(s, 2)
	report.call(s.lock() == "", "round 2 seals")
	if s.phase == Session.Phase.CINEMA:
		s.cinema_done()
	report.call(s.world.get_territory("ridge").owner == "red", "round 2: Oren's staged attack from Beacon breaks on a Ridge that kept its men (%d there)" % s.world.get_territory("ridge").held())
	## the rest of the war: the advisor's plan, and the capital guard
	var capital_held := true
	var g := 0
	while s.phase != Session.Phase.GAME_OVER and g < 60:
		g += 1
		match s.phase:
			Session.Phase.RECAP:
				s.next_round()
			Session.Phase.MANEUVER:
				s.lock()
			Session.Phase.PLANNING:
				s.auto_deploy()
				s.begin_orders()
				Counsel.adopt(s, Counsel.draft(s))
				for o in Tutorial.open_lands(s):
					if bool(o["capital"]):
						Tutorial.mend(s, o)
				for raw in s.sheet().packets:
					(raw as Types.Packet).stance = "hold"
				s.lock()
			Session.Phase.CINEMA:
				s.cinema_done()
		capital_held = capital_held and s.world.get_territory("harbor").owner == "red"
	var rows: Array = s.standings()
	var me: Dictionary = rows[0] if str(rows[0]["id"]) == "red" else rows[1]
	var him: Dictionary = rows[0] if str(rows[0]["id"]) == "blue" else rows[1]
	report.call(capital_held and (s.winner == "red" or int(me["score"]) >= int(him["score"]) - 1),
		"the player who follows holds his capital and wins, or comes within a point (%s, %d to %d after %d rounds)" % [s.name_of(s.winner), int(me["score"]), int(him["score"]), s.rounds_log.size()])
	s.queue_free()


func _marks_any_war(report: Callable, tree: SceneTree) -> void:
	## an ordinary war: no tutorial gating, and round 1's sword plates only on the capital
	var s: Node = _session(tree, {"map": "res://maps/known24.json", "seed": 27, "timer": 0, "deal": "random", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": ""}, {"id": "blue", "name": "Oren", "kind": "ai", "ai": "oren"}, {"id": "green", "name": "Quill", "kind": "ai", "ai": "quill"}]})
	report.call(not Tutorial.staged(s) and Tutorial.marks(s).is_empty() and Tutorial.lesson(s).is_empty() and s.scenario().is_empty(),
		"an ordinary war knows nothing of the tutorial: no scenario, no lessons, every mark")
	s.auto_deploy()
	s.lock()
	if s.phase == Session.Phase.CINEMA:
		s.cinema_done()
	report.call(s.phase == Session.Phase.PLANNING and s.world.round == 1, "the war reaches round 1's recruits (phase %d)" % s.phase)
	var cap: String = MapLib.capital_of(s.world, s.map, "red")
	var th: Dictionary = BoardFacts.threats(s.projected_world(), s.map, "red")
	var m: Dictionary = BoardMarks.of(s, th)
	var danger := 0
	for t in th.keys():
		if bool(th[t]["danger"]):
			danger += 1
	report.call(m["threat"] is Dictionary and (m["threat"] as Dictionary).keys().all(func(t): return str(t) == cap) and str(m["ceiling"]) == "border",
		"round 1, before a shot: a sword plate only on the capital (of %d lands the threats call in danger), the ≤ as before" % danger)
	s.auto_deploy()
	s.begin_orders()
	Counsel.adopt(s, Counsel.draft(s))
	var sent := {}
	for raw in s.sheet().packets:
		sent[(raw as Types.Packet).from_id] = true
	var m2: Dictionary = BoardMarks.of(s, BoardFacts.threats(s.projected_world(), s.map, "red"))
	report.call((m2["threat"] as Dictionary).keys().all(func(t): return str(t) == cap or sent.has(str(t))), "the orders: a plate only where the sheet marches out, and the capital (%s)" % str((m2["threat"] as Dictionary).keys()))
	report.call(Tutorial.open_lands(s).all(func(o): return sent.has(str(o["land"]))), "a land is left open only if the sheet marches out of it")
	s.queue_free()


func _old_tutorial(report: Callable, tree: SceneTree) -> void:
	## a tutorial saved before v2.7 (dealt at random, no scenario) keeps its own lessons
	var s: Node = _session(tree, {"map": "res://maps/knife7.json", "seed": 7, "timer": 0, "tutorial": true, "battle": "volleys", "seats": [
		{"id": "red", "name": "You", "kind": "human", "ai": ""}, {"id": "blue", "name": "Captain Oren", "kind": "ai", "ai": "oren"}]})
	report.call(not Tutorial.staged(s) and Tutorial.on(s) and _key(s).begins_with("t-open"), "a tutorial from before v2.7 keeps its old lessons (%s)" % _key(s))
	s.queue_free()
