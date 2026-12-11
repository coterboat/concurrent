## v2.8 the voices lane: the weather's words (rules 25, engine/weather.gd). The round report says the round's
## weather in a sentence a kind, naming the region, and where it touched the round of a commander at the table:
## his ports a storm shut, his columns into the mud held to six, no second wave behind his attack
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
	_rivals(report, tree)
	_charge_words(report)
	_charge_report(report, tree)


func _charge_report(report: Callable, tree: SceneTree) -> void:
	## the round report's line for a battle the attacker settled with the bayonet (the Invasion event's "charge"):
	## who charged, how many against how many, carried or broke, just before how the battle ended; its colour what it
	## was to the table
	var s := _table(tree)
	var Recap: Script = load("res://game/ui/recap.gd")
	var rc: Control = Recap.new()
	rc.session = s
	var bad: Color = Style.CRIMSON.lightened(0.35)
	var ch := func(a: int, d: int, w: String) -> Dictionary:
		return {"at": 1, "a": a, "d": d, "da": 4, "db": 2, "pip": 2, "fort": 0, "w": w, "left": 3, "rethrown": 0}
	## (v2.9.3: the board as the orders saw it agrees with the staged fight at Vale, 4 defending: since v2.9.3 the report
	## says when a land held more than the orders saw, and the table's 3 there read as Varek putting in 1 more)
	s.pre_world.set_hex("vale", "blue", 4)
	s.events = [
		{"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "blue", "attackerSize": 8, "defenderSize": 4, "attackerWon": true, "winnerRemaining": 4, "to": "vale", "from": "keep", "charge": ch.call(6, 3, "a")},
		{"kind": Types.EVENT_OCCUPIED, "terrId": "vale", "playerId": "red", "previousOwner": "blue", "armies": 4},
		{"kind": Types.EVENT_INVASION, "attackerId": "blue", "defenderId": "red", "attackerSize": 6, "defenderSize": 5, "attackerWon": false, "winnerRemaining": 3, "to": "throne", "from": "strait", "charge": ch.call(4, 5, "b")},
		{"kind": Types.EVENT_INVASION, "attackerId": "green", "defenderId": "blue", "attackerSize": 5, "defenderSize": 3, "attackerWon": true, "winnerRemaining": 2, "to": "strait", "from": "shoal", "charge": ch.call(5, 3, "a")},
		{"kind": Types.EVENT_OCCUPIED, "terrId": "strait", "playerId": "green", "previousOwner": "blue", "armies": 2},
		{"kind": Types.EVENT_INVASION, "attackerId": "blue", "defenderId": "red", "attackerSize": 4, "defenderSize": 2, "attackerWon": false, "winnerRemaining": 1, "to": "peak", "from": "crest"}]
	var lines: Array = rc.lines_of_round()
	var texts: Array = lines.map(func(l): return str(l["text"]))
	var by := {}
	for l in lines:
		by[str(l["text"])] = l
	var mine: Dictionary = by.get("Dad charged with the bayonet at %s, 6 men left against 3, and carried it." % s.hex_name("vale"), {})
	## v2.8.1: a charge that broke is one line with the land held, not a second line with other numbers beside it
	## (v2.9.1, round 9's rulings: a held assault says what it cost, and a land taken the road it was taken by)
	var theirs: Dictionary = by.get("Dad held %s against Grand Marshal Varek, 5 against 6, and broke Grand Marshal Varek's bayonet charge: 4 men left against 5; Dad lost 2." % s.hex_name("throne"), {})
	var others: Dictionary = by.get("Commodore Hask charged with the bayonet at %s, 5 men left against 3, and carried it." % s.hex_name("strait"), {})
	var took: int = texts.find("Dad took %s from Grand Marshal Varek, 8 against 4, marching from %s." % [s.hex_name("vale"), s.hex_name("keep")])
	report.call(not mine.is_empty() and (mine["color"] as Color).is_equal_approx(Style.GOOD) and int(mine["rank"]) == Recap.HIS and took > texts.find(mine["text"]),
		"Dad's charge that carried: who, how many against how many, carried; a gain, his line, just before the land taken (%s)" % str(texts))
	report.call(not theirs.is_empty() and (theirs["color"] as Color).is_equal_approx(Style.GOOD) and int(theirs["rank"]) == Recap.HIS,
		"a rival's charge that broke on Dad's land: his gain, in one line with the land he held, no second line for the fight (%s)" % str(texts.filter(func(t): return str(t).contains(s.hex_name("throne")))))
	report.call(texts.filter(func(t): return str(t).contains(s.hex_name("throne"))).size() == 1, "...one line for the fight at %s" % s.hex_name("throne"))
	report.call(not others.is_empty() and (others["color"] as Color).is_equal_approx(Style.PARCH) and int(others["rank"]) == Recap.OTHERS,
		"a charge between rivals: the others' parchment, among the others' lines")
	report.call(texts.filter(func(t): return str(t).contains("bayonet")).size() == 3, "a battle fought by volleys alone says no charge")
	s.events = [{"kind": Types.EVENT_INVASION, "attackerId": "blue", "defenderId": "red", "attackerSize": 6, "defenderSize": 5, "attackerWon": true, "winnerRemaining": 3, "to": "throne", "from": "strait", "charge": ch.call(6, 5, "a")},
		{"kind": Types.EVENT_OCCUPIED, "terrId": "throne", "playerId": "blue", "previousOwner": "red", "armies": 3}]
	var lost: Array = rc.lines_of_round().filter(func(l): return str(l["text"]).contains("bayonet"))
	report.call(lost.size() == 1 and (lost[0]["color"] as Color).is_equal_approx(bad), "a rival's charge that carried Dad's land: his loss (%s)" % str(lost.map(func(l): return str(l["text"]))))
	rc.free()
	s.queue_free()


func _charge_words(report: Callable) -> void:
	## v2.8 wave 2, the Charge: the officers' shout (the advisor's, on the player's click), a rival's own only where it
	## sounds like him (Hask, Oren, Varek; never Quill), and the advisor's word the first time the call is offered.
	## A bark plays over the charge's run-in, 1.3 s of drum before its one throw (the first-hour lane's cap): every
	## voiced take fits it.
	var bad: Array = []
	var longest := 0.0
	for who in ["advisor", "hask", "oren", "varek"]:
		if not Lines.has(who, "charge"):
			bad.append("%s.charge missing" % who)
			continue
		var takes: Array = Lines.takes(who, "charge")
		for i in takes.size():
			var t: String = str(takes[i])
			if t.contains("<") or t.contains("[") or t.ends_with("..."):
				bad.append("%s.charge: %s" % [who, t])
			var path: String = Lines._voice_of(who, "charge", i)
			var st: AudioStream = load(path) if path != "" else null
			if st == null:
				bad.append("%s.charge take %d has no voice" % [who, i + 1])
			else:
				longest = maxf(longest, st.get_length())
				if st.get_length() > 1.301:
					bad.append("%s.charge take %d runs %.2f s" % [who, i + 1, st.get_length()])
	for who in ["quill", "ysolde", "imre"]:
		if Lines.has(who, "charge"):
			bad.append("%s has a charge: it doesn't sound like him" % who)
	report.call(bad.is_empty() and Lines.takes("advisor", "charge").size() == 2,
		"the Charge's barks: ours in two wordings, Hask's, Oren's and Varek's, none for Quill, Ysolde or Imre; every take voiced and under the run-in's 1.3 s (the longest %.2f s) %s" % [longest, str(bad)])
	var offer: Array = Lines.takes("advisor", "charge_offer")
	report.call(offer.size() == 1 and not Lines.unvoiced("advisor", "charge_offer") and not str(offer[0]).ends_with("...") and str(offer[0]).contains("Commander"),
		"the advisor's word the first time the Charge is offered: voiced, by the playbook (%s)" % str(offer))


func _rivals(report: Callable, tree: SceneTree) -> void:
	## a rival's word on the weather over his own lands as the orders open: one rival a kind, the one it sounds like
	## (the storm Hask's, the mud Oren's, the snow Varek's), once a war, and only over land he held
	var Banter: Script = load("res://game/core/banter.gd")
	var bad: Array = []
	for kind in Banter.WEATHER_VOICE:
		var who: String = str(Banter.WEATHER_VOICE[kind])
		var key: String = "weather_" + str(kind)
		if not Lines.has(who, key):
			bad.append("%s.%s missing" % [who, key])
		for t in Lines.takes(who, key):
			if str(t).contains("<") or str(t).contains("[") or str(t).ends_with("..."):
				bad.append("%s.%s: %s" % [who, key, t])
	report.call(bad.is_empty() and Banter.WEATHER_VOICE.size() == Weather.KINDS.size(), "each kind of weather has one rival's word, by the playbook %s" % str(bad))
	var s := _table(tree) ## (Varek blue, Hask green: Hask holds Shoal, in the Midsea)
	var b: RefCounted = Banter.new()
	s.events = [_sky("midsea", Weather.STORM)]
	var hask: Dictionary = b.weather(s)
	s.events = [_sky("spine", Weather.SNOW)]
	var none_held: Dictionary = b.weather(s) ## (Varek holds nothing on the Spine)
	s.pre_world.set_hex("crest", "blue", 3)
	var varek: Dictionary = b.weather(s)
	s.events = [_sky("crownlands", Weather.MUD)]
	var no_oren: Dictionary = b.weather(s) ## (no Oren at this table)
	report.call(str(hask.get("pid", "")) == "green" and str(hask.get("key", "")) == "weather_storm" and none_held.is_empty()
		and str(varek.get("pid", "")) == "blue" and str(varek.get("key", "")) == "weather_snow" and no_oren.is_empty(),
		"the storm is Hask's word over his harbour, the snow Varek's once he holds land under it; no word for a rival not at the table (%s)" % str([hask, none_held, varek, no_oren]))
	b.spoke(hask, 4)
	s.events = [_sky("midsea", Weather.STORM)]
	report.call(b.weather(s).is_empty(), "...and once a war")
	s.queue_free()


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
	## where he says it: the reinforcement phase's chain, after a claim, the last round, round 1 and the last stand,
	## before his remark on the standings (the line in game_screen.gd is the voices lane's: docs/v28/war.md)
	var src: String = FileAccess.get_file_as_string("res://game/ui/game_screen.gd")
	var hook: int = src.find("elif not talk.planning() and not talk.forecast():")
	var claim: int = src.find("if talk.claim_at_hand():")
	var after: int = src.find("
", hook) ## (the line after the hook's, whatever its comment says)
	var next_line: String = src.substr(after + 1, maxi(0, src.find("
", after + 1) - after - 1)).strip_edges() if hook > 0 and after > 0 else ""
	report.call(hook > claim and claim > 0 and next_line == "_standing_remark()",
		"the forecast is asked at the reinforcement phase after a claim and the last stand, before the remark on the standings")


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

	## a storm over the Midsea: it shut Dad's port at The Throne (v2.8.1: not "his ships stayed in harbour"); his line, after his fights
	s.events = [_sky("midsea", Weather.STORM),
		{"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "blue", "attackerSize": 6, "defenderSize": 3, "attackerWon": false, "winnerRemaining": 1, "to": "vale", "from": "keep"}]
	var lines: Array = rc.lines_of_round()
	var texts: Array = lines.map(func(l): return str(l["text"]))
	var storm: Array = lines.filter(func(l): return l.has("weather"))
	var want: String = "Storm over Midsea: its crossings by sea were closed. It shut Dad's port at %s." % throne
	report.call(storm.size() == 1 and str(storm[0]["text"]) == want and int(storm[0]["rank"]) == Recap.HIS and (storm[0]["color"] as Color).is_equal_approx(Style.PARCH),
		"a storm: one sentence naming the region, and the ports of his it shut, his line in parchment (%s)" % str(texts))
	var fought := -1
	for i in lines.size():
		if fought < 0 and not lines[i].has("weather") and str(lines[i]["text"]).contains(vale):
			fought = i
	report.call(fought >= 0 and fought < texts.find(want), "...after his own fights (%s)" % str(texts))

	## ...and where he holds no end of a closed crossing, the sky is a moment of the round, no more
	s.pre_world.set_hex("throne", "blue", 5)
	s.world.set_hex("throne", "blue", 5) ## (v2.9.2: before and after alike: a land can't change hands with no event, and since round 9 (C) the report reads each land of his that changed)
	s.events = [_sky("midsea", Weather.STORM)]
	lines = rc.lines_of_round()
	report.call(lines.size() == 1 and str(lines[0]["text"]) == "Storm over Midsea: its crossings by sea were closed." and int(lines[0]["rank"]) == Recap.MOMENT,
		"a storm that touched nothing of his is the round's moment, no more (%s)" % str(lines.map(func(l): return str(l["text"]))))
	s.pre_world.set_hex("throne", "red", 5)
	s.world.set_hex("throne", "red", 5)

	## mud in the Crownlands: his columns into Vale came six at most from each land
	s.events = [_sky("crownlands", Weather.MUD),
		{"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "blue", "attackerSize": 6, "defenderSize": 3, "attackerWon": true, "winnerRemaining": 4, "to": "vale", "from": "keep"},
		{"kind": Types.EVENT_OCCUPIED, "terrId": "vale", "playerId": "red", "previousOwner": "blue", "armies": 4}]
	lines = rc.lines_of_round().filter(func(l): return l.has("weather"))
	report.call(lines.size() == 1 and str(lines[0]["text"]) == "Mud in Crownlands: every road into it held six at a time, like a pass. Dad's columns into %s were held to six from each land." % vale
		and int(lines[0]["rank"]) == Recap.HIS, "mud: the region named, and his columns into it held to six (%s)" % str(lines.map(func(l): return str(l["text"]))))

	## snow on the Spine: no second wave behind his attack on the Pass (a melee he was a front of)
	s.events = [_sky("spine", Weather.SNOW),
		{"kind": Types.EVENT_MELEE, "to": "pass", "defenderId": "green", "defenderSize": 3, "defenderLeft": 1, "fronts": [{"attackerId": "red", "size": 5, "left": 0}, {"attackerId": "blue", "size": 2, "left": 0}]}]
	lines = rc.lines_of_round().filter(func(l): return l.has("weather"))
	report.call(lines.size() == 1 and str(lines[0]["text"]) == "Snow on the Spine: no surge went into its lands. Dad's attack on %s had no second wave behind it." % pass_name,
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
	report.call(t1.size() == 1 and str(t1[0]).ends_with("It shut your port at %s." % throne) and not str(t1[0]).contains("harbour") and t2.size() == 1 and str(t2[0]).ends_with("Your attack on %s had no second wave behind it." % pass_name),
		"the seat called You reads \"your port\" and \"your attack\" (%s / %s)" % [str(t1), str(t2)])
	rc2.free()
	y.queue_free()
