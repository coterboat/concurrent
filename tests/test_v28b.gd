## v2.8, after the bots: the playtester's open bugs, each pinned by the test that first went red on it.
## B-019: ordering an attack that is already on the sheet changed nothing the player could see but the order log
## (a second "Attack ordered" line) and, out of sight, put a lowered column back to the most that could march.
## Order entry only: the sheet that is sealed is what resolves, so no rules gate (no kept war's sheets change).
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Weather := preload("res://engine/weather.gd")
const Facts := preload("res://game/ui/weather_facts.gd")
const H := preload("res://tests/harness.gd")
const Counsel := preload("res://game/core/counsel.gd")
const BoardFacts := preload("res://game/core/board_facts.gd")


func run(report: Callable, tree: SceneTree) -> void:
	_b019(report, tree)
	_forecast_words(report)
	_plan_says_its_risk(report, tree)
	_report_joins_up(report, tree)
	_cap_says_why(report, tree)


func _b019(report: Callable, tree: SceneTree) -> void:
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.new_game({"map": "res://maps/known24.json", "seed": 4242, "length": "short", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": ""},
		{"id": "blue", "name": "Oren", "kind": "ai", "ai": "oren"},
		{"id": "green", "name": "Quill", "kind": "ai", "ai": "quill"}]})
	## a land of ours with an enemy beside it, given enough men for a choice of column
	var from := ""
	var to := ""
	for t in MapLib.player_territory_ids(s.world, "red"):
		for n in MapLib.neighbors(s.map, t):
			if from == "" and s.world.get_territory(n).owner != "red":
				from = t
				to = n
	s.world.get_territory(from).armies = 12
	report.call(from != "" and s.set_attack(from, to) == "", "B-019 stage: an attack ordered %s -> %s" % [from, to])
	var idx: int = s.packet_index(from, to)
	var full: int = (s.sheet().packets[idx] as Types.Packet).strength
	s.set_packet_strength(idx, 3)
	var count: int = s.sheet().packets.size()
	var err: String = s.set_attack(from, to)
	var now: int = (s.sheet().packets[s.packet_index(from, to)] as Types.Packet).strength
	report.call(err == "" and full > 3 and now == 3 and s.sheet().packets.size() == count,
		"B-019: ordering the same attack again keeps the column the player lowered (3 of %d, got %d) and adds no packet" % [full, now])
	s.set_attack(from, to, 5)
	report.call((s.sheet().packets[s.packet_index(from, to)] as Types.Packet).strength == 5,
		"B-019: an explicit strength still sets it (5)")
	s.world.get_territory(from).armies = 3
	s.set_attack(from, to)
	var cut: int = (s.sheet().packets[s.packet_index(from, to)] as Types.Packet).strength
	report.call(cut == s.max_attack(from, to, s.packet_index(from, to)) and cut < 5,
		"B-019: a kept column is still held to what can march (%d)" % cut)
	s.queue_free()


func _forecast_words(report: Callable) -> void:
	## the play critic on b2a5766: the plate's NEXT ROUND row said "No crossing by sea touching it this round", as if
	## the storm were already on. The forecast's row says "next round"; THIS ROUND's is the engine's line, unchanged
	var ok := true
	for k in ["storm", "mud", "snow"]:
		var ahead: String = Facts.effect(k, true)
		ok = ok and Facts.effect(k) == Weather.rule_text(k) and not ahead.contains("this round") and ahead != ""
	report.call(ok and Facts.effect("storm", true) == "No crossing by sea touching it next round."
		and Facts.effect("snow", true) == "No surge goes into its lands next round.",
		"the forecast's row says next round (\"%s\"), this round's row the engine's own line (\"%s\")" % [Facts.effect("storm", true), Facts.effect("storm")])


func _plan_says_its_risk(report: Callable, tree: SceneTree) -> void:
	## a first-time player (9 Dec, finding 4): the advisor's dispatch said "Quill could bring up to 16 against Reef", and
	## his plan marched Reef's men off without a word. The plan is the AI's judgment and stays as it is; where it leaves
	## a land for the taking, his explanation says so, with the same numbers as the walk-in warning
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.new_game({"map": "res://maps/knife7.json", "seed": 11, "length": "standard", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": ""},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek"},
		{"id": "green", "name": "Commodore Hask", "kind": "ai", "ai": "hask"}]})
	var m: Types.MapDef = s.map
	var a := ""
	var t := ""
	var g := ""
	for id in m.territories.keys():
		var ns: Array = Array(MapLib.neighbors(m, str(id)))
		if a == "" and ns.size() >= 2:
			a = str(id)
			t = str(ns[0])
			g = str(ns[1])
	var paint := {}
	for id in m.territories.keys():
		paint[str(id)] = ["blue", 1]
	paint[a] = ["red", 10]
	paint[t] = ["blue", 1]
	paint[g] = ["green", 12]
	s.world = H.paint(m, paint)
	s.world.round = 3
	var strip := Types.Sheet.new()
	strip.player_id = "red"
	var pk := Types.Packet.new()
	pk.from_id = a
	pk.to_id = t
	pk.strength = 9
	strip.packets.append(pk)
	var open: Array = Counsel.left_open(s, strip)
	var lines: Array = Counsel.explain(s, strip).map(func(l): return str(l[1]))
	var warn: Array = lines.filter(func(l): return str(l).begins_with("It leaves %s" % s.hex_name(a)))
	report.call(open.size() == 1 and warn.size() == 1 and str(warn[0]).contains("Commodore Hask could bring up to %d" % int(open[0]["max"])),
		"a plan that strips %s with Hask's 12 beside it says so in the plan, with the walk-in's numbers (%s)" % [s.hex_name(a), str(warn)])
	var keep := Types.Sheet.new()
	keep.player_id = "red"
	var pk2 := Types.Packet.new()
	pk2.from_id = a
	pk2.to_id = t
	pk2.strength = 1
	keep.packets.append(pk2)
	var quiet: bool = Counsel.left_open(s, keep).is_empty() == Counsel.explain(s, keep).filter(func(l): return str(l[1]).begins_with("It leaves")).is_empty()
	report.call(quiet, "...and it says it only where the walk-in finds it (a sheet that sends 1 of 10: %d open)" % Counsel.left_open(s, keep).size())
	s.queue_free()


func _report_joins_up(report: Callable, tree: SceneTree) -> void:
	## a first-time player (9 Dec, finding 5): "You beat Oren's column on the road between Marsh and Shoal, 10 against
	## 8" then "Oren held Marsh against you, 5 against 1" read as a contradiction, and "held Sound against you at once"
	## meant nothing to him. The held line says what was left after the road; one commander's columns are columns
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.new_game({"map": "res://maps/known24.json", "seed": 11, "length": "standard", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"},
		{"id": "green", "name": "Governor Quill", "kind": "ai", "ai": "quill", "portrait": "quill"}]})
	var m: Types.MapDef = s.map
	s.world = H.paint(m, {"shoal": ["red", 2], "marsh": ["blue", 5], "cape": ["red", 3], "reef": ["red", 2], "strait": ["red", 2], "sound": ["green", 8]})
	s.world.round = 4
	s.pre_world = s.world.clone()
	s.history = []
	for r in 5:
		s.history.append({"round": r, "score": {"red": 3, "blue": 3, "green": 3}, "terr": {"red": 3, "blue": 2, "green": 3}, "story": []})
	var rc: Control = load("res://game/ui/recap.gd").new()
	rc.session = s
	s.events = [
		{"kind": Types.EVENT_CLASH, "hexA": "shoal", "hexB": "marsh", "playerA": "red", "playerB": "blue", "sizeA": 10, "sizeB": 8, "winnerId": "red", "winnerRemaining": 1},
		{"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "blue", "attackerSize": 1, "defenderSize": 5, "attackerWon": false, "winnerRemaining": 5, "to": "marsh", "from": "shoal"},
		{"kind": Types.EVENT_MELEE, "to": "sound", "defenderId": "green", "defenderSize": 8, "defenderLeft": 3, "fronts": [
			{"attackerId": "red", "size": 4, "left": 0}, {"attackerId": "red", "size": 4, "left": 0}, {"attackerId": "red", "size": 4, "left": 0}]}]
	var texts: Array = rc.lines_of_round().map(func(l): return str(l["text"]))
	var held: String = "Captain Oren held %s against Dad, 5 against 1 (all that was left of Dad's 10 after the clash on the road); Dad lost 1." % s.hex_name("marsh") ## v2.9.1 (F10): a thrown-back assault states its cost
	report.call(texts.has(held), "a column that won on the road and lost at the walls says what was left of it (%s)" % str(texts))
	var melee: String = "Governor Quill held %s against Dad's three columns at once, 8 against 12; Dad lost 12." % s.hex_name("sound") ## v2.9.3 (round 11, F3): a held melee states its cost
	report.call(texts.has(melee), "one commander's three columns are named as columns (%s)" % str(texts.filter(func(t): return str(t).contains(s.hex_name("sound")))))
	rc.free()
	s.queue_free()


func _cap_says_why(report: Callable, tree: SceneTree) -> void:
	## v2.8.1 (a first-time player, 9 Dec): "Reef can take at most 2 (1 + your 1 neighboring land)" felt arbitrary on his
	## most threatened land. The refusal gives the rule and its reason
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.new_game({"map": "res://maps/known24.json", "seed": 4242, "length": "short", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": ""},
		{"id": "blue", "name": "Oren", "kind": "ai", "ai": "oren"},
		{"id": "green", "name": "Quill", "kind": "ai", "ai": "quill"}]})
	if s.plan_step != "reinforce":
		s.back_to_reinforce()
	var land: String = MapLib.player_territory_ids(s.world, "red")[0]
	var said := ""
	for i in 30:
		var e: String = s.add_place(land, 1)
		if e != "":
			said = e
			break
	report.call(said.contains("plus 1 for each land of yours touching it") and said.contains("a lonely outpost can't become a fortress overnight"),
		"the recruit cap's refusal gives the rule and its reason (\"%s\")" % said)
	s.queue_free()
