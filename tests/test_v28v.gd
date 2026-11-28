## v2.8 the voices lane: the weather's words (rules 25, engine/weather.gd). The round report says the round's
## weather in a sentence a kind, naming the region, and where it touched the round of a commander at the table:
## his ships kept in harbour by a storm, his columns into the mud held to six, no second wave behind his attack
## into the snow. Display only: no rules change.
extends RefCounted

const Types := preload("res://engine/types.gd")
const H := preload("res://tests/harness.gd")
const Session := preload("res://game/core/session.gd")
const Style := preload("res://game/core/style.gd")
const Weather := preload("res://engine/weather.gd")
const Lines := preload("res://game/core/lines.gd")


func run(report: Callable, tree: SceneTree) -> void:
	_report(report, tree)
	_words(report)
	_forecast(report, tree)


func _words(report: Callable) -> void:
	## the advisor's forecast for every kind of weather, in two wordings, by the playbook (no tag read aloud, no
	## rising "..." at the end), on the waiting list exactly while a take of it has no voice
	var bad: Array = []
	for k in Weather.KINDS:
		var key: String = "forecast_" + str(k)
		var takes: Array = Lines.takes("advisor", key)
		if takes.size() != 2:
			bad.append("%s: %d wordings" % [key, takes.size()])
		for t in takes:
			if str(t).contains("<") or str(t).contains("[") or str(t).ends_with("...") or str(t).ends_with("!"):
				bad.append("%s: %s" % [key, t])
		var short := false
		for i in takes.size():
			short = short or Lines._voice_of("advisor", key, i) == ""
		if Lines.unvoiced("advisor", key) != short:
			bad.append("%s: %s" % [key, "a take has no voice, yet it isn't listed" if short else "listed, yet every take has its voice"])
	report.call(bad.is_empty(), "the advisor has a forecast for each kind of weather, two wordings each, by the playbook %s" % str(bad))


func _forecast(report: Callable, tree: SceneTree) -> void:
	## when the advisor gives a forecast: next round's sky touches a living commander at the table
	var TableTalk: Script = load("res://game/ui/weather_said.gd")
	var s := _table(tree)
	report.call(TableTalk.skies(null).is_empty() and TableTalk.skies([]).is_empty() and TableTalk.skies({"region": "", "kind": ""}).is_empty()
		and TableTalk.skies({"region": "midsea", "kind": "storm"}).size() == 1 and TableTalk.skies([{"region": "midsea", "kind": "storm"}, {"region": "spine", "kind": "snow"}]).size() == 2,
		"the session's sky is read whole: nothing, one, or a list (a clear round is nothing)")
	var storm_his: bool = TableTalk.touches_table(s, Weather.STORM, "midsea") ## (Dad holds The Throne, at the Strait's crossing)
	var mud_his: bool = TableTalk.touches_table(s, Weather.MUD, "crownlands") ## (Keep and The Throne are his)
	var snow_his: bool = TableTalk.touches_table(s, Weather.SNOW, "spine") ## (Peak is his)
	s.world.set_hex("throne", "blue", 5)
	var storm_not: bool = TableTalk.touches_table(s, Weather.STORM, "midsea")
	var mud_border: bool = TableTalk.touches_table(s, Weather.MUD, "crownlands") ## (Keep still his)
	s.world.set_hex("keep", "blue", 5)
	s.world.set_hex("peak", "blue", 5)
	var far: bool = TableTalk.touches_table(s, Weather.MUD, "southrim")
	report.call(storm_his and mud_his and snow_his and not storm_not and mud_border and not far,
		"the advisor forecasts a sky that touches the table: a storm on his crossing, mud or snow on or beside his lands; not one far off (%s)"
		% str([storm_his, mud_his, snow_his, storm_not, mud_border, far]))
	s.queue_free()


func _table(tree: SceneTree, dad := "Dad") -> Node:
	## a session telling round 4 of a war on the Known World, set by hand: Dad (red), Varek (blue), Hask (green).
	## Dad holds The Throne, at the end of the Strait's crossing into the Midsea.
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.new_game({"map": "res://maps/known24.json", "seed": 11, "length": "standard", "seats": [
		{"id": "red", "name": dad, "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"},
		{"id": "green", "name": "Commodore Hask", "kind": "ai", "ai": "hask", "portrait": "hask"}]})
	var m: Types.MapDef = s.map
	s.world = H.paint(m, {"throne": ["red", 5], "keep": ["red", 6], "peak": ["red", 8], "strait": ["blue", 4], "vale": ["blue", 3],
		"pass": ["green", 3], "wold": ["green", 3], "shoal": ["green", 2]})
	s.world.round = 5
	s.pre_world = s.world.clone()
	s.history = []
	for r in 6:
		s.history.append({"round": r, "score": {"red": 3, "blue": 3, "green": 3}, "terr": {"red": 3, "blue": 2, "green": 3}, "story": []})
	return s


func _sky(region: String, kind: String) -> Dictionary:
	return {"kind": Types.EVENT_WEATHER, "round": 4, "weather": [{"region": region, "kind": kind}]}


func _report(report: Callable, tree: SceneTree) -> void:
	var s := _table(tree)
	var Recap: Script = load("res://game/ui/recap.gd")
	var rc: Control = Recap.new()
	rc.session = s
	var throne: String = s.hex_name("throne")
	var vale: String = s.hex_name("vale")
	var pass_name: String = s.hex_name("pass")

	## a storm over the Midsea: Dad's ships at The Throne stayed in harbour; his line, after his fights
	s.events = [_sky("midsea", Weather.STORM),
		{"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "blue", "attackerSize": 6, "defenderSize": 3, "attackerWon": false, "winnerRemaining": 1, "to": "vale", "from": "keep"}]
	var lines: Array = rc.lines_of_round()
	var texts: Array = lines.map(func(l): return str(l["text"]))
	var storm: Array = lines.filter(func(l): return l.has("weather"))
	var want: String = "A storm over Midsea closed its crossings by sea. Dad's ships at %s stayed in harbour." % throne
	report.call(storm.size() == 1 and str(storm[0]["text"]) == want and int(storm[0]["rank"]) == Recap.HIS and (storm[0]["color"] as Color).is_equal_approx(Style.PARCH),
		"a storm: one sentence naming the region, and the ships of his it kept in harbour, his line in parchment (%s)" % str(texts))
	var fought := -1
	for i in lines.size():
		if fought < 0 and not lines[i].has("weather") and str(lines[i]["text"]).contains(vale):
			fought = i
	report.call(fought >= 0 and fought < texts.find(want), "...after his own fights (%s)" % str(texts))

	## ...and where he holds no end of a closed crossing, the sky is a moment of the round, no more
	s.pre_world.set_hex("throne", "blue", 5)
	s.events = [_sky("midsea", Weather.STORM)]
	lines = rc.lines_of_round()
	report.call(lines.size() == 1 and str(lines[0]["text"]) == "A storm over Midsea closed its crossings by sea." and int(lines[0]["rank"]) == Recap.MOMENT,
		"a storm that touched nothing of his is the round's moment, no more (%s)" % str(lines.map(func(l): return str(l["text"]))))
	s.pre_world.set_hex("throne", "red", 5)

	## mud in the Crownlands: his columns into Vale came six at most from each land
	s.events = [_sky("crownlands", Weather.MUD),
		{"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "blue", "attackerSize": 6, "defenderSize": 3, "attackerWon": true, "winnerRemaining": 4, "to": "vale", "from": "keep"},
		{"kind": Types.EVENT_OCCUPIED, "terrId": "vale", "playerId": "red", "previousOwner": "blue", "armies": 4}]
	lines = rc.lines_of_round().filter(func(l): return l.has("weather"))
	report.call(lines.size() == 1 and str(lines[0]["text"]) == "Mud in Crownlands held every road into it to six men, like a pass. Dad's columns into %s were held to six from each land." % vale
		and int(lines[0]["rank"]) == Recap.HIS, "mud: the region named, and his columns into it held to six (%s)" % str(lines.map(func(l): return str(l["text"]))))

	## snow on the Spine: no second wave behind his attack on the Pass (a melee he was a front of)
	s.events = [_sky("spine", Weather.SNOW),
		{"kind": Types.EVENT_MELEE, "to": "pass", "defenderId": "green", "defenderSize": 3, "defenderLeft": 1, "fronts": [{"attackerId": "red", "size": 5, "left": 0}, {"attackerId": "blue", "size": 2, "left": 0}]}]
	lines = rc.lines_of_round().filter(func(l): return l.has("weather"))
	report.call(lines.size() == 1 and str(lines[0]["text"]) == "Snow on The Spine: no surge went into its lands. Dad's attack on %s had no second wave behind it." % pass_name,
		"snow: the region named, and no second wave behind his attack (%s)" % str(lines.map(func(l): return str(l["text"]))))

	## a round with no weather event (every war before rules 25, and a war without the rule) says none
	s.events = [{"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "blue", "attackerSize": 6, "defenderSize": 3, "attackerWon": false, "winnerRemaining": 1, "to": "vale", "from": "keep"}]
	report.call(rc.lines_of_round().filter(func(l): return l.has("weather")).is_empty(), "no weather event, no weather line")
	rc.free()
	s.queue_free()

	## the seat called You: "Your ships", "your attack"
	var y := _table(tree, "You")
	var rc2: Control = Recap.new()
	rc2.session = y
	y.events = [_sky("midsea", Weather.STORM)]
	var t1: Array = rc2.lines_of_round().map(func(l): return str(l["text"]))
	y.events = [_sky("spine", Weather.SNOW),
		{"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "green", "attackerSize": 5, "defenderSize": 3, "attackerWon": false, "winnerRemaining": 1, "to": "pass", "from": "peak"}]
	var t2: Array = rc2.lines_of_round().filter(func(l): return l.has("weather")).map(func(l): return str(l["text"]))
	report.call(t1.size() == 1 and str(t1[0]).ends_with("Your ships at %s stayed in harbour." % throne) and t2.size() == 1 and str(t2[0]).ends_with("Your attack on %s had no second wave behind it." % pass_name),
		"the seat called You reads \"Your ships\" and \"your attack\" (%s / %s)" % [str(t1), str(t2)])
	rc2.free()
	y.queue_free()
