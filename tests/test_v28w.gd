## v2.8 the war lane (docs/v28/war.md): the weather as the war's screen reads it (WeatherFacts) and marks it on the
## board (WeatherMarks). Display only: what the weather does is the rules lane's (engine/weather.gd), and these
## facts are checked against it, never against a guess.
##   the rule off: nothing (the screen is v2.7's)
##   the seam's answer taken as the contract has it; the forecast plate's words; the round the screen is on
##   an order the weather blocks or caps says why, as the engine has it
##   the board's flags: the weather's bits beside v2.7's, never on them
extends RefCounted

const Types := preload("res://engine/types.gd")
const H := preload("res://tests/harness.gd")
const MapLib := preload("res://engine/map.gd")
const Session := preload("res://game/core/session.gd")
const Weather := preload("res://engine/weather.gd")
const Facts := preload("res://game/ui/weather_facts.gd")
const WeatherMarks := preload("res://game/board/weather_marks.gd")
const BoardFacts := preload("res://game/core/board_facts.gd")
const Combat := preload("res://engine/combat.gd")


func run(report: Callable, _tree: SceneTree = null) -> void:
	_off(report)
	_seam(report)
	_words(report)
	_why(report)
	_round_shown(report)
	_flags(report)
	_threats(report)
	_charge(report)


func _session(weather: bool) -> Node:
	## a war on the Known World, set by hand (no new_game: nothing is played or saved)
	var s: Node = Session.new()
	s.config = {"weather": true} if weather else {}
	s.seats = [{"id": "red", "name": "Dad", "kind": "human", "ai": "veteran", "portrait": "player"}, {"id": "blue", "name": "Varek", "kind": "ai", "ai": "veteran", "portrait": "player"}]
	s.map = Types.MapDef.from_file("res://maps/known24.json")
	s.match_seed = 2808
	s.map.rules = 25
	s.map.surges = true
	s.map.weather = weather
	s.map.weather_seed = s.match_seed
	var hexes := {}
	var i := 0
	for id in s.map.territories.keys():
		hexes[id] = ["red" if i % 2 == 0 else "blue", 3]
		i += 1
	s.world = H.paint(s.map, hexes)
	s.phase = Session.Phase.PLANNING
	return s


func _lanes() -> Array:
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://maps/art/known24_art.json"))
	return meta["lanes"]


func _off(report: Callable) -> void:
	var s: Node = _session(false)
	var lanes: Array = _lanes()
	var why := ""
	for l in lanes:
		why += Facts.why(s, str(l["a"]), str(l["b"]))
	report.call(not Facts.on(s) and Facts.now(s).is_empty() and Facts.next(s).is_empty(), "weather off: the screen reads no weather, now or next")
	report.call(why == "" and Facts.closed_lanes(s, lanes).is_empty() and Facts.lands(s, Facts.now(s)).is_empty(), "...no order is said to be blocked, no crossing drawn closed, no land wears any")
	s.free()


func _seam(report: Callable) -> void:
	## the plate shows the seam's answer, and only entries that name this map's region and a kind it knows
	var s: Node = _session(true)
	var same := true
	for r in range(1, 13):
		s.world.round = r
		var raw: Array = s.weather_now()
		if Facts.now(s) != Facts._clean(s, raw) or Facts.next(s) != Facts._clean(s, s.weather_next()):
			same = false
	report.call(same, "weather on: this round's and next round's weather are the session's, rounds 1 to 12")
	var junk: Array = [{"region": "nowhere", "kind": "storm"}, {"region": str(s.map.region_names.keys()[0]), "kind": "hail"}, "storm", {"kind": "mud"}]
	var good := {"region": str(s.map.region_names.keys()[0]), "kind": "mud"}
	report.call(Facts._clean(s, junk + [good]) == [good] and Facts._clean(s, null).is_empty(), "an answer off the contract (no such region, no such kind, not a dictionary) is left off the table, not shown wrong")
	var ws: Array = [good]
	var lands: Dictionary = Facts.lands(s, ws)
	var members: PackedStringArray = MapLib.region_members(s.map, str(good["region"]))
	report.call(lands.size() == members.size() and lands.values().all(func(k): return k == "mud"), "the region's every land wears its weather (%d lands)" % lands.size())
	s.free()


func _words(report: Callable) -> void:
	## the plate's words are the engine's: the kind, where, and what it does
	var s: Node = _session(true)
	var lines: Array = []
	var ok := true
	for r in s.map.region_names.keys():
		for k in ["storm", "mud", "snow"]:
			var w := {"region": str(r), "kind": k}
			var line: String = Facts.headline(s, w)
			var name: String = str(s.map.region_names[r]).trim_prefix("The ")
			ok = ok and line == Weather.line(s.map, w) and line.begins_with(Weather.word(k)) and line.ends_with(name)
			if r == s.map.region_names.keys()[0]:
				lines.append(line)
	report.call(ok, "the plate names the kind and the land in the engine's words, on every region (%s)" % str(lines))
	report.call(["storm", "mud", "snow"].all(func(k): return Facts.effect(k) == Weather.rule_text(k) and Facts.effect(k) != "" and Facts.colour(k) != Facts.colour("")), "each kind says what it does (the engine's line), in its own colour")
	report.call(Facts.count_word(6) == "six" and Facts.count_word(14) == "14", "a cap in words: six, and a figure past twelve")
	s.free()


func _why(report: Callable) -> void:
	## where the weather blocks or caps an order, the card says so, as the engine has it, over 40 rounds
	var s: Node = _session(true)
	var lanes: Array = _lanes()
	var stormed := 0
	var capped := 0
	var snowed := 0
	var agree := true
	var said := ""
	for r in range(1, 41):
		s.world.round = r
		for l in lanes:
			for pr in [[str(l["a"]), str(l["b"])], [str(l["b"]), str(l["a"])]]:
				var shut: bool = Weather.closed(s.map, r, pr[0], pr[1])
				var w: String = Facts.why(s, pr[0], pr[1])
				if shut:
					stormed += 1
					agree = agree and w == "Storm: no crossing this round" and Facts.closed(s, pr[0], pr[1])
		for id in s.map.territories.keys():
			for nb in MapLib.neighbors(s.map, str(id)):
				var n: int = Weather.cap(s.map, r, str(nb), str(id))
				var shut2: bool = Weather.closed(s.map, r, str(nb), str(id))
				if Weather.no_surge(s.map, r, str(id)):
					snowed += 1
					agree = agree and Facts.why_surge(s, str(nb), str(id)) == ("Storm: no crossing this round" if shut2 else "Snow: no surge this round")
				if n > 0 and not shut2:
					capped += 1
					var w2: String = Facts.why(s, str(nb), str(id))
					agree = agree and w2.ends_with(": %s at a time" % Facts.count_word(n))
					if said == "":
						said = w2
				elif n == 0 and not shut2:
					agree = agree and Facts.why(s, str(nb), str(id)) == ""
	report.call(stormed > 0 and capped > 0 and snowed > 0, "over 40 rounds the weather closes crossings (%d), caps borders (%d) and stops surges (%d)" % [stormed, capped, snowed])
	report.call(agree, "every order the engine blocks says \"Storm: no crossing this round\", every cap its number (\"%s\"), a surge into snow \"Snow: no surge this round\", and nothing else says a word" % said)
	s.free()


func _round_shown(report: Callable) -> void:
	## at the round's report the plate is on the round fought, as the round's plate is; the forecast is the world's now
	var s: Node = _session(true)
	s.world.round = 5
	s.pre_world = s.world.clone()
	s.pre_world.round = 4
	s.phase = Session.Phase.RECAP
	var fought: Array = Facts._clean(s, Weather.at(s.map, 4))
	report.call(Facts.round_shown(s) == 4 and Facts.now(s) == fought and Facts.next(s) == Facts._clean(s, s.weather_now()), "at the report: this round is the one fought (4), next round the one coming (5)")
	s.phase = Session.Phase.PLANNING
	report.call(Facts.round_shown(s) == 5 and Facts.now(s) == Facts._clean(s, s.weather_now()), "...and writing round 5's orders, round 5's")
	s.free()


func _flags(report: Callable) -> void:
	var bits: Array = ["storm", "mud", "snow"].map(func(k): return WeatherMarks.flag(k))
	var clear: bool = bits.all(func(b): return (b & 31) == 0 and b > 0)
	report.call(bits == [32, 64, 96] and WeatherMarks.flag("") == 0 and WeatherMarks.flag("hail") == 0, "the board's flags: storm 32, mud 64, snow 96, nothing else")
	report.call(clear and 96 + 31 < 256, "...beside v2.7's five (target, dim, battle, owned, empty: 1 to 16), never on them, and inside the byte")


func _threats(report: Callable) -> void:
	## what could come at a land (the sword plates, the walk-in warning, the order card's danger line) holds to the
	## round's weather: nothing over a crossing the storm closes, six at most through mud; with the rule off, as v2.7
	var m: Types.MapDef = Types.MapDef.from_file("res://maps/known24.json")
	m.rules = 25
	m.surges = true
	m.weather = true
	m.weather_seed = 2808
	var storm: Array = []
	var mud: Array = []
	for r in range(1, 41):
		for id in m.territories.keys():
			for nb in MapLib.neighbors(m, str(id)):
				if storm.is_empty() and Weather.closed(m, r, str(nb), str(id)):
					storm = [r, str(nb), str(id)]
				if mud.is_empty() and Weather.cap(m, r, str(nb), str(id)) > 0 and not Weather.closed(m, r, str(nb), str(id)):
					mud = [r, str(nb), str(id)]
	var said: Array = []
	for case in [storm, mud]:
		var w: Types.World = H.paint(m, {case[1]: ["blue", 20], case[2]: ["red", 1]})
		w.round = int(case[0])
		var on: Dictionary = BoardFacts.threat_on(w, m, "red", case[2])
		m.weather = false
		var off: Dictionary = BoardFacts.threat_on(w, m, "red", case[2])
		m.weather = true
		said.append([on, off])
	report.call(not storm.is_empty() and said[0][0].is_empty() and int(said[0][1].get("max", 0)) > 6, "a storm: nothing could come at %s over the crossing it closes from %s (with the rule off: %d)" % [storm[2], storm[1], int(said[0][1].get("max", 0))])
	report.call(not mud.is_empty() and int(said[1][0].get("max", 0)) == 6 and int(said[1][1].get("max", 0)) > 6, "mud: six at most could come at %s from %s (with the rule off: %d)" % [mud[2], mud[1], int(said[1][1].get("max", 0))])


func _charge(report: Callable) -> void:
	## v2.8 the Charge (the rules lane's table rule): the sword plates and the seal's warning count men, and say nothing
	## of a rival's standing orders. Pinned here so a retune of the charge flags the decision (docs/v28/war.md): where
	## the threat line warns, a charging rival takes the land LESS often than one who fights it out; where the charge
	## lifts his odds, he is behind and stays under even odds
	var raised := 0
	var warned := 0
	var ok_raised := true
	var ok_warned := true
	var worst := 0.0
	for held in range(1, 16):
		for a in range(1, held + 10):
			var v: float = Combat.volley_capture_rate(a, held, true, 0)
			var c: float = Combat.charge_rate(a, held, 0)
			if c > v:
				raised += 1
				worst = maxf(worst, c)
				ok_raised = ok_raised and a < held and c < 0.5
			for cap in [false, true]:
				if BoardFacts.in_danger(a, held, cap):
					warned += 1
					ok_warned = ok_warned and c <= v
	report.call(ok_warned and warned > 0, "the charge: wherever the threat line warns (%d cases, capitals too), a charging rival takes the land no more often than one who fights it out" % warned)
	report.call(ok_raised and raised > 0, "...and wherever it lifts a rival's odds (%d cases) he is behind and stays under even odds (at most %d%%): the plates count men and say nothing of it" % [raised, int(round(worst * 100))])
