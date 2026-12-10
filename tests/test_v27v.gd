## v2.7 the voices lane: rivals who remember. The turns that used to pass in silence are found in what
## the engine reports (a region won or broken, a commander falling and who finished him, the comeback,
## the last lands, the war's last round); the grudges are kept from the round's facts; the table's
## memory makes sure nobody repeats himself, one grudge a round, the greeting reads the record; and a
## line with words and no voice holds the floor in silence. Display only: no rules change.
extends RefCounted

const Types := preload("res://engine/types.gd")
const H := preload("res://tests/harness.gd")
const Moments := preload("res://game/ui/moments.gd")
const Banter := preload("res://game/core/banter.gd")
const Lines := preload("res://game/core/lines.gd")
const Session := preload("res://game/core/session.gd")
const Style := preload("res://game/core/style.gd")
const MapLib := preload("res://engine/map.gd")

const NEW_KEYS := ["greet_victor", "greet_beaten", "greet_ahead", "greet_behind", "grudge_capital", "grudge_walkin",
	"grudge_region", "revenge", "region", "rival_out", "finisher", "comeback", "last_round", "quarrel", "retort",
	"claim_crowns", "claim_orders", "claim_lost", "claim_breaker"]
const ADVISOR_KEYS := ["region_them", "region_lost", "comeback_us", "comeback_them", "last_lands", "final_reveal", "capital_back",
	"claim_crowns_us", "claim_orders_us", "claim_crowns_them", "claim_orders_them", "claim_broken_them", "claim_broken_us"]
const CAST := ["varek", "ysolde", "quill", "oren", "hask", "imre"]


func run(report: Callable, tree: SceneTree) -> void:
	_lines(report)
	_regions(report)
	_fallen(report)
	_comeback(report)
	_last(report)
	_offences(report)
	_greeting(report)
	_memory(report, tree)
	_report(report, tree)
	_red_seat(report, tree)
	_drafted(report, tree)
	_claims(report, tree)
	_capital_words(report, tree)
	_war(report, tree)
	_reading(report, tree)


func _knife() -> Types.MapDef:
	return H.knife7()


# ---------------------------------------------------------------- the words

func _lines(report: Callable) -> void:
	var missing: Array = []
	var takes_short: Array = []
	var marks: Array = []
	## (11-26, the owner's call "Install Claude's picks, I review after": the kept takes are in, so a line is on
	## the waiting list exactly while one of its takes has no voice, as el_v27v.py --install keeps it)
	var listed: Array = []
	var voiced := 0
	var lines := 0
	for who in CAST + ["advisor"]:
		for k in (ADVISOR_KEYS if who == "advisor" else NEW_KEYS):
			if not Lines.has(who, k):
				missing.append("%s.%s" % [who, k])
				continue
			lines += 1
			var short: bool = _short_of_voice(who, k)
			if Lines.unvoiced(who, k) != short:
				listed.append("%s.%s (%s)" % [who, k, "listed, yet every take has its voice" if not short else "a take has no voice, yet it isn't listed"])
			if not short:
				voiced += 1
			for t in Lines.takes(who, k):
				if str(t).contains("<") or str(t).contains("[") or str(t).ends_with("..."):
					marks.append("%s.%s" % [who, k])
	report.call(listed.is_empty(), "a new line is on the waiting list exactly while a take of it has no voice (%d of %d speak) %s" % [voiced, lines, str(listed)])
	## two takes where a moment comes round more than once a war
	for who in CAST:
		for k in ["revenge", "region", "rival_out", "quarrel", "retort"]:
			if Lines.takes(who, k).size() < 2:
				takes_short.append("%s.%s" % [who, k])
	report.call(missing.is_empty(), "every commander has all %d new lines, the advisor his %d %s" % [NEW_KEYS.size(), ADVISOR_KEYS.size(), str(missing)])
	report.call(takes_short.is_empty(), "the moments that come round twice have two sets of words %s" % str(takes_short))
	report.call(marks.is_empty(), "no line carries a tag the voice would read aloud, nor ends on a rising '...' (PROMPTING.md) %s" % str(marks))
	report.call(not Lines.unvoiced("varek", "greet") and not Lines.unvoiced("advisor", "reveal"), "a line that has its voice is not on the waiting list")


func _short_of_voice(who: String, key: String) -> bool:
	## a take of the line has no file in the game (Lines._voice_of: the game's own lookup, the commanders' voice13 first)
	for i in Lines.takes(who, key).size():
		if Lines._voice_of(who, key, i) == "":
			return true
	return false


# ---------------------------------------------------------------- a region won, a region broken

func _regions(report: Callable) -> void:
	var m := _knife()
	var pre: Types.World = H.paint(m, {"beacon": ["blue", 3], "ridge": ["blue", 3], "mill": ["red", 2], "gate": ["neutral", 5],
		"harbor": ["red", 3], "docks": ["red", 3], "quarry": ["red", 3]})
	var post: Types.World = pre.clone()
	post.set_hex("mill", "blue", 2)
	var won: Array = Moments.regions_won(pre, post, m)
	report.call(won.size() == 1 and str(won[0]["pid"]) == "blue" and str(won[0]["region"]) == "northshore", "a region won: Varek takes Mill and holds all of Northshore (%s)" % str(won))
	report.call(Moments.regions_won(post, post, m).is_empty(), "...and holding it on is no news")
	var post2: Types.World = pre.clone()
	post2.set_hex("docks", "blue", 2)
	var broken: Array = Moments.regions_broken(pre, post2, m)
	report.call(broken.size() == 1 and str(broken[0]["pid"]) == "red" and str(broken[0]["by"]) == "blue" and str(broken[0]["land"]) == "docks",
		"a region broken: Varek takes Docks out of Dad's Southshore (%s)" % str(broken))
	var post3: Types.World = pre.clone()
	post3.set_hex("docks", Types.UNOCCUPIED, 0)
	var b3: Array = Moments.regions_broken(pre, post3, m)
	report.call(b3.size() == 1 and str(b3[0]["by"]) == "", "a region only left empty is broken by nobody")
	report.call(Moments.region_holder(pre, m, "southshore") == "red" and Moments.region_holder(pre, m, "northshore") == "", "who holds a region whole")


# ---------------------------------------------------------------- a commander falls

func _fallen(report: Callable) -> void:
	var evs := [
		{"kind": Types.EVENT_OCCUPIED, "terrId": "mill", "playerId": "blue", "previousOwner": "green", "armies": 3},
		{"kind": Types.EVENT_BECAME_UNOCCUPIED, "terrId": "beacon", "previousOwner": "green"},
		{"kind": Types.EVENT_OCCUPIED, "terrId": "beacon", "playerId": "red", "armies": 2},
		{"kind": Types.EVENT_PLAYER_ELIMINATED, "playerId": "green"}]
	var f: Array = Moments.fallen(evs)
	report.call(f.size() == 1 and str(f[0]["pid"]) == "green" and str(f[0]["by"]) == "red", "a commander falls, and the one who took his last land finished him (a walk-in counts) %s" % str(f))
	report.call(Moments.fallen([{"kind": Types.EVENT_PLAYER_ELIMINATED, "playerId": "green"}])[0]["by"] == "", "...nobody, when no land was taken from him")


# ---------------------------------------------------------------- the comeback

func _comeback(report: Callable) -> void:
	## an eight-round war: halfway is round 4. Varek is last there, and leads after round 6
	var h: Array = []
	for r in 7:
		h.append({"round": r, "score": {"red": 5 + r, "blue": 4 + r, "green": 3 + r}, "terr": {"red": 4, "blue": 4, "green": 3}})
	h[6]["score"] = {"red": 9, "blue": 8, "green": 12}
	report.call(Moments.comeback(h, 8) == "green", "the comeback: last at the halfway mark, leading now")
	var h2: Array = h.duplicate(true)
	h2[4]["score"]["green"] = 99
	report.call(Moments.comeback(h2, 8) == "", "...not for one who was ahead at halfway")
	var h3: Array = h.duplicate(true)
	h3[6]["score"] = {"red": 12, "blue": 8, "green": 9}
	report.call(Moments.comeback(h3, 8) == "", "...nor without a change of leader")
	var h4: Array = h.duplicate(true)
	h4[4]["terr"]["blue"] = 0
	h4[4]["score"]["blue"] = 0
	report.call(Moments.comeback(h4, 8) == "green", "...a commander already out doesn't count as last")
	report.call(Moments.comeback(h.slice(0, 5), 8) == "", "...and not before the halfway mark has passed")


# ---------------------------------------------------------------- the last lands, the last round

func _last(report: Callable) -> void:
	var h := [{"terr": {"red": 6}}, {"terr": {"red": 5}}, {"terr": {"red": 2}}]
	report.call(Moments.last_lands(h, "red") == 2, "down to the last two lands, from five")
	report.call(Moments.last_lands([{"terr": {"red": 2}}, {"terr": {"red": 2}}], "red") == 0, "...said once, when he gets there")
	report.call(Moments.last_lands([{"terr": {"red": 3}}, {"terr": {"red": 3}}, {"terr": {"red": 2}}], "red") == 0, "...and not for one who never held more than three")
	report.call(Moments.last_lands([{"terr": {"red": 5}}, {"terr": {"red": 0}}], "red") == 0, "...nor for one wiped out")
	report.call(Moments.last_round(8, 8, false) and not Moments.last_round(7, 8, false) and not Moments.last_round(60, 60, true), "the last round: by the war's length (a conquest has none)")


# ---------------------------------------------------------------- the round's offences

func _offences(report: Callable) -> void:
	var m := _knife()
	var pre: Types.World = H.paint(m, {"beacon": ["blue", 3], "ridge": ["blue", 3], "mill": ["blue", 2], "gate": ["neutral", 5],
		"harbor": ["red", 3], "docks": ["red", 3], "quarry": ["red", 3]})
	var evs := [
		{"kind": Types.EVENT_VACATED, "from": "mill", "to": "gate", "playerId": "blue", "strength": 2},
		{"kind": Types.EVENT_BECAME_UNOCCUPIED, "terrId": "mill", "previousOwner": "blue"},
		{"kind": Types.EVENT_OCCUPIED, "terrId": "mill", "playerId": "red", "armies": 1},
		{"kind": Types.EVENT_OCCUPIED, "terrId": "beacon", "playerId": "red", "previousOwner": "blue", "armies": 2},
		{"kind": Types.EVENT_CAPITAL_TAKEN, "terrId": "beacon", "playerId": "blue", "by": "red", "cards": [], "levy": 0}]
	var o: Array = Moments.offences(evs, pre, m)
	var kinds: Array = o.map(func(f): return str(f["kind"]))
	report.call(kinds == ["walkin", "took", "capital"], "the round's offences in order: a walk-in, a land taken, a capital (%s)" % str(kinds))
	report.call(str(o[0].get("region", "")) == "northshore" and not o[1].has("region"), "the first land out of a region its owner held whole breaks it; the second doesn't again")
	report.call(str(o[0]["by"]) == "red" and str(o[0]["from"]) == "blue", "...who did it, to whom")


# ---------------------------------------------------------------- the greeting

func _greeting(report: Callable) -> void:
	report.call(Banter.greeting_key("varek", {}) == "greet" and Banter.greeting_key("varek", {"wars": 0}) == "greet", "a first meeting keeps the greeting")
	report.call(Banter.greeting_key("varek", {"wars": 1, "won": 0, "lost": 1, "last": "lost"}) == "greet_victor", "he won the last war: he says so")
	report.call(Banter.greeting_key("varek", {"wars": 1, "won": 1, "lost": 0, "last": "won"}) == "greet_beaten", "he lost it: he says that")
	report.call(Banter.greeting_key("varek", {"wars": 3, "won": 0, "lost": 3, "last": "lost"}) == "greet_ahead", "three up over three wars: the score")
	report.call(Banter.greeting_key("varek", {"wars": 4, "won": 0, "lost": 4, "last": "lost"}) == "greet_victor", "...every other meeting, so the last war still has its word")
	report.call(Banter.greeting_key("varek", {"wars": 5, "won": 4, "lost": 1, "last": "won"}) == "greet_behind", "...and the score when it's yours")
	report.call(Banter.greeting_key("nobody", {"wars": 1, "last": "lost"}) == "greet", "a commander without the line keeps his greeting")
	report.call(Banter.versus_said({}) == "" and Banter.versus_said({"wars": 1, "won": 1, "lost": 0}) == "Met once before: you won." \
		and Banter.versus_said({"wars": 5, "won": 3, "lost": 2}) == "5 wars between you: you won 3, lost 2.", "the record in words under his name")
	var was: String = Banter.career_path
	Banter.career_path = "res://nowhere/career.gd"
	report.call(Banter.versus("varek").is_empty(), "without a service record in the game, every meeting is a first one")
	Banter.career_path = was
	## the record lane's career.gd, on a record of the test's own
	if ResourceLoader.exists(Banter.career_path):
		var career: Script = load(Banter.career_path)
		var path := "user://test_v27v_career.json"
		var f := FileAccess.open(path, FileAccess.WRITE)
		f.store_string(JSON.stringify({"versus": {"varek": {"wars": 2, "won": 1, "lost": 1, "last": "lost"}}}))
		f.close()
		var was_path: String = career.get("PATH")
		career.set("PATH", path)
		var v: Dictionary = Banter.versus("varek")
		report.call(int(v.get("wars", 0)) == 2 and str(v.get("last", "")) == "lost" and Banter.greeting_key("varek", v) == "greet_victor" and Banter.versus("hask").get("wars", -1) == 0,
			"the service record's score (career.gd) gives the greeting: Varek won the last war (%s)" % str(v))
		career.set("PATH", was_path)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


# ---------------------------------------------------------------- the table's memory

func _memory(report: Callable, tree: SceneTree) -> void:
	var b := Banter.new()
	report.call(b.can_say("varek", "revenge"), "a line not yet said can be said")
	b.note_said("varek", "revenge")
	report.call(b.can_say("varek", "revenge"), "...twice, when it has two sets of words")
	b.note_said("varek", "revenge")
	report.call(not b.can_say("varek", "revenge"), "...and never a third time in a war")
	b.unsay({"voice": "varek", "key": "revenge"})
	report.call(b.can_say("varek", "revenge"), "a line the voice queue dropped isn't spent: he may say it another time")
	b.note_said("varek", "revenge")
	b.note_said("varek", "finisher")
	report.call(not b.can_say("varek", "finisher") and not b.can_say("varek", "nothing"), "a line with one set of words, once; a line he hasn't got, never")
	## the grudge: Dad took Varek's capital last round, Varek marches on Dad now (a war for points, Standard's)
	var s := _table(tree, 3)
	var g: Dictionary = b.grudge(s)
	report.call(str(g.get("key", "")) == "grudge_capital" and str(g.get("pid", "")) == "blue" and str(g.get("to", "")) == "red", "a grudge: Varek marches on the commander sitting in his capital (%s)" % str(g))
	report.call(not Banter.leans(s) and not s.rivals_lean() and s.grudge_of("blue").is_empty() and b.acting_on(s, "blue") == "",
		"...in a war for points his plans lean on no grudge, as v2.6's didn't (session.grudge_of: %s): his march is the deed" % str(s.grudge_of("blue")))
	## where the rivals plan by their grudges (rules 24: a Capital war, or Secret orders), the one he speaks of is
	## the one his plans leaned on as the orders were sealed
	for victory in ["capitals", "orders"]:
		var b5 := Banter.new()
		var s5 := _table(tree, 3, false, victory)
		var g5: Dictionary = b5.grudge(s5)
		report.call(Banter.leans(s5) and b5.acting_on(s5, "blue") == "red" and str(s5.grudge_of("blue").get("on", "")) == "red" \
			and str(g5.get("key", "")) == "grudge_capital" and str(g5.get("to", "")) == "red",
			"in a war for %s his plans lean on that grudge (session.grudge_of: %s), and it is the one he speaks of (%s)" % [victory, str(s5.grudge_of("blue")), str(g5.get("key", ""))])
		s5.queue_free()
	b.spoke(g, Banter.round_fought(s))
	report.call(b.grudge(s).is_empty(), "one grudge a round")
	b.grudge_round = -99
	report.call(b.grudge(s).is_empty(), "...and a grudge once a war (he has said it)")
	## he isn't marching on Dad: no word
	var b2 := Banter.new()
	s.rounds_log[-1] = [{"playerId": "blue", "packets": []}]
	report.call(b2.grudge(s).is_empty(), "no march on the one who hurt him, no grudge: what he says is what he does")
	## he marches on Dad, but stands far above him: in a Capital war revenge isn't piling on the weak, so his
	## plans lean on no grudge, and he doesn't speak of one
	var b4 := Banter.new()
	var s3 := _table(tree, 3, false, "capitals")
	for t in ["harbor", "docks", "quarry"]:
		s3.world.set_hex(t, "blue", 3)
	s3.pre_world = s3.world.clone()
	report.call(b4.acting_on(s3, "blue") == "" and s3.grudge_of("blue").is_empty() and b4.grudge(s3).is_empty(),
		"in a Capital war, a grudge he doesn't act on (Dad stands far beneath him: grudge_of is empty) goes unsaid, though he marches on Dad")
	## a war for points, and an older war: the rivals plan by no grudge, and the same march is the deed
	s3.map.victory = "domination"
	report.call(not Banter.leans(s3) and str(b4.grudge(s3).get("key", "")) == "grudge_capital", "...in a war for points the same march is spoken: his march is the deed")
	s3.map.victory = "capitals"
	s3.map.rules = 23
	report.call(not Banter.leans(s3) and str(b4.grudge(s3).get("key", "")) == "grudge_capital", "...and in a war under rules 23, as before")
	s3.queue_free()
	## the quarrel: Hask has taken two of Varek's lands, Varek marches on Hask (a war for points, then a Capital war)
	var b3 := Banter.new()
	var s2 := _table(tree, 3, true)
	var q: Dictionary = b3.grudge(s2)
	report.call(str(q.get("key", "")) == "quarrel" and str(q.get("pid", "")) == "blue" and str(q.get("to", "")) == "green" and str(q.get("reply", {}).get("key", "")) == "retort",
		"two rivals quarrel, and the other answers (%s)" % str(q))
	var b6 := Banter.new()
	var s6 := _table(tree, 3, true, "capitals")
	var q6: Dictionary = b6.grudge(s6)
	report.call(b6.acting_on(s6, "blue") == "green" and str(q6.get("key", "")) == "quarrel" and str(q6.get("to", "")) == "green",
		"...and in a Capital war, the rival his plans leaned on (session.grudge_of: %s) is the one he quarrels with" % str(s6.grudge_of("blue")))
	s6.queue_free()
	b3.spoke(q, 3)
	report.call(b3.quarrelled.has("blue|green") and int(b3.said.get("hask|retort", 0)) == 1 and b3.grudge(s2).is_empty(),
		"the quarrel is had, the answer counted, and the round has had its word")
	s.queue_free()
	s2.queue_free()


func _table(tree: SceneTree, round_n: int, quarrel := false, victory := "domination") -> Node:
	## a session telling round round_n, set by hand: Dad (red), Varek (blue), Hask (green). The hurts
	## were done in the rounds before it. A war for points unless `victory` says otherwise.
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.new_game({"map": "res://maps/knife7.json", "seed": 11, "length": "standard", "victory": victory, "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"},
		{"id": "green", "name": "Commodore Hask", "kind": "ai", "ai": "hask", "portrait": "hask"}]})
	var m: Types.MapDef = s.map
	s.world = H.paint(m, {"beacon": ["red", 4], "ridge": ["blue", 6], "mill": ["green", 3] if quarrel else ["blue", 2], "gate": ["green", 4] if quarrel else ["neutral", 5],
		"harbor": ["red", 3], "docks": ["green", 3], "quarry": ["green", 3]})
	s.world.round = round_n
	(s.world.players["blue"] as Types.PlayerState).capital = "ridge" ## (his court fled here when Dad took Beacon)
	s.pre_world = s.world.clone()
	s.history = []
	for r in round_n + 1:
		s.history.append({"round": r, "score": {"red": 3, "blue": 3, "green": 3}, "terr": {"red": 2, "blue": 2, "green": 3}, "story": []})
	if quarrel:
		s.history[round_n - 1]["story"] = [{"kind": "took", "by": "green", "from": "blue", "land": "mill"}, {"kind": "took", "by": "green", "from": "blue", "land": "gate"}]
		s.history[round_n - 2]["story"] = [{"kind": "took", "by": "green", "from": "blue", "land": "docks"}]
	else:
		s.history[round_n - 1]["story"] = [{"kind": "capital", "by": "red", "from": "blue", "land": "beacon"}]
	s.rounds_log = [[{"playerId": "blue", "packets": [{"from": "ridge", "to": "mill" if quarrel else "beacon", "strength": 3}]}]]
	return s


# ---------------------------------------------------------------- the round's report

func _report(report: Callable, tree: SceneTree) -> void:
	## Dad's own lines first, his fights with numbers, his walk-in and region as triumphs, the quip quoted
	var s := _table(tree, 3)
	var pre: Types.World = s.world.clone()
	pre.set_hex("ridge", "blue", 3)
	pre.set_hex("quarry", "red", 3)
	var post: Types.World = s.world.clone()
	for t in ["beacon", "ridge", "mill"]:
		post.set_hex(t, "red", 3)
	post.set_hex("quarry", "blue", 5)
	s.pre_world = pre
	s.world = post
	s.events = [
		{"kind": Types.EVENT_VACATED, "from": "ridge", "to": "gate", "playerId": "blue", "strength": 2},
		{"kind": Types.EVENT_CLASH, "playerA": "blue", "playerB": "red", "sizeA": 8, "sizeB": 9, "winnerId": "blue", "winnerRemaining": 3, "hexA": "gate", "hexB": "harbor"},
		{"kind": Types.EVENT_INVASION, "attackerId": "green", "defenderId": "blue", "attackerSize": 3, "defenderSize": 2, "attackerWon": false, "winnerRemaining": 1, "to": "mill", "from": "gate"},
		{"kind": Types.EVENT_INVASION, "attackerId": "blue", "defenderId": "red", "attackerSize": 8, "defenderSize": 3, "attackerWon": true, "winnerRemaining": 5, "to": "quarry", "from": "gate"},
		{"kind": Types.EVENT_OCCUPIED, "terrId": "quarry", "playerId": "blue", "previousOwner": "red", "armies": 5},
		{"kind": Types.EVENT_OCCUPIED, "terrId": "ridge", "playerId": "red", "armies": 1}]
	var rc: Control = load("res://game/ui/recap.gd").new()
	rc.session = s
	var lines: Array = rc.lines_of_round()
	var texts: Array = lines.map(func(l): return str(l["text"]))
	report.call(texts.size() >= 4 and texts[0] == "Walk-in! Dad marched into Ridge while Grand Marshal Varek was away." and texts[1] == "Dad holds all of Northshore! +2 recruits every round."
		and bool(lines[0]["big"]) and bool(lines[1]["big"]), "the report opens on his triumphs: his walk-in, his region (%s)" % str(texts.slice(0, 2)))
	report.call(texts.has("Grand Marshal Varek beat Dad's column on the road between The Gate and Harbor, 8 against 9.") and texts.has("Grand Marshal Varek took Quarry from Dad, 8 against 3, marching from The Gate."),
		"his fights say how many against how many, and a land he lost reads as his loss (%s)" % str(texts))
	var ranks: Array = lines.map(func(l): return int(l["rank"]))
	var sorted_ok := true
	for i in range(1, ranks.size()):
		sorted_ok = sorted_ok and int(ranks[i]) >= int(ranks[i - 1])
	report.call(sorted_ok and str(texts[-1]) == "Grand Marshal Varek held Mill against Commodore Hask, 2 against 3.", "his lines first, the others' fights last (%s)" % str(ranks))
	## the round's best quip, quoted
	Banter.quips.clear()
	Banter.quip_said({"who": "hask", "pid": "green", "key": "win", "text": "Ha ha! Too easy!", "to": "", "t": 100})
	Banter.quip_said({"who": "varek", "pid": "blue", "key": "capital_took", "text": "A capital is only stone. You should have held it.", "to": "", "t": 120})
	Banter.quip_said({"who": "hask", "pid": "green", "key": "taunt", "text": "Hide your ships and lock your doors!", "to": "", "t": 130})
	Banter.quip_said({"who": "varek", "pid": "blue", "key": "greet", "text": "Grand Marshal Varek.", "to": "", "t": 140})
	var q: Dictionary = rc.quote(s, 50)
	report.call(str(q.get("text", "")) == "“A capital is only stone. You should have held it.”  — Grand Marshal Varek", "the round's best quip is quoted: the most telling kind (%s)" % str(q.get("text", "")))
	report.call(rc.quote(s, 150).is_empty() and Banter.best_quip(135).is_empty(), "...said in this round's report only, and never a greeting or chatter")
	Banter.quips.clear()
	rc.free()
	s.queue_free()


func red_seat_events() -> Array:
	## a round for Dad in the red seat on knife7: his assault won, his melee won on two fronts, a melee he lost
	## (two rivals storming it, then their spoils), a walk-in between rivals, a rival's land taken unopposed
	return [
		{"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "blue", "attackerSize": 3, "defenderSize": 3, "attackerWon": true, "winnerRemaining": 1, "to": "ridge", "from": "beacon"},
		{"kind": Types.EVENT_OCCUPIED, "terrId": "ridge", "playerId": "red", "previousOwner": "blue", "armies": 1},
		{"kind": Types.EVENT_MELEE, "to": "quarry", "defenderId": "green", "defenderSize": 3, "defenderLeft": 0, "fronts": [{"attackerId": "red", "size": 3, "left": 2}, {"attackerId": "red", "size": 2, "reservesAdded": 1, "left": 2}]},
		{"kind": Types.EVENT_OCCUPIED, "terrId": "quarry", "playerId": "red", "previousOwner": "green", "armies": 4},
		{"kind": Types.EVENT_MELEE, "to": "harbor", "defenderId": "red", "defenderSize": 3, "defenderLeft": 0, "fronts": [{"attackerId": "green", "size": 4, "left": 2}, {"attackerId": "blue", "size": 2, "left": 1}]},
		{"kind": Types.EVENT_SPOILS, "to": "harbor", "playerA": "green", "playerB": "blue", "sizeA": 2, "sizeB": 1, "winnerId": "green", "winnerRemaining": 2},
		{"kind": Types.EVENT_OCCUPIED, "terrId": "harbor", "playerId": "green", "previousOwner": "red", "armies": 2},
		{"kind": Types.EVENT_VACATED, "from": "docks", "to": "quarry", "playerId": "green", "strength": 3},
		{"kind": Types.EVENT_OCCUPIED, "terrId": "docks", "playerId": "blue", "previousOwner": "green", "armies": 2},
		{"kind": Types.EVENT_OCCUPIED, "terrId": "gate", "playerId": "green", "previousOwner": "neutral", "armies": 2}]


func _red_seat(report: Callable, tree: SceneTree) -> void:
	## v2.7 (the pre-walk): the report read wrongly for a red seat, Dad's by default. His gains were in his seat's
	## colour, the same pink as a loss; a melee he lost had no numbers; a walk-in between rivals was in the loss
	## colour; a rival's lead came before his own fights.
	var s := _table(tree, 3)
	var Recap: Script = load("res://game/ui/recap.gd")
	var bad: Color = Style.CRIMSON.lightened(0.35)
	s.events = red_seat_events()
	s.history[2]["score"] = {"red": 9, "blue": 7, "green": 4}
	s.history[3]["score"] = {"red": 9, "blue": 10, "green": 4} ## Varek takes the lead from Dad
	var rc: Control = Recap.new()
	rc.session = s
	var lines: Array = rc.lines_of_round()
	var by := {}
	for l in lines:
		by[str(l["text"])] = l
	var took: Dictionary = by.get("Dad took Ridge from Grand Marshal Varek, 3 against 3, marching from Beacon.", {})
	var stormed: Dictionary = by.get("Dad took Quarry from Commodore Hask, 6 against 3.", {})
	report.call(not took.is_empty() and (took["color"] as Color).is_equal_approx(Style.GOOD) and not stormed.is_empty() and (stormed["color"] as Color).is_equal_approx(Style.GOOD),
		"a red seat's gains read as gains, never the loss colour: his assault won and his melee won on two fronts, with its numbers (%s)" % str(lines.map(func(l): return str(l["text"]))))
	var lost: Dictionary = by.get("Commodore Hask took Harbor from Dad, 4 against 3, with Grand Marshal Varek's 2 storming it too.", {})
	report.call(not lost.is_empty() and (lost["color"] as Color).is_equal_approx(bad) and int(lost["rank"]) == Recap.HIS,
		"a melee he lost carries its numbers, and the others who stormed it, in the loss colour")
	var walk: Dictionary = by.get("Walk-in: Grand Marshal Varek took Docks while Commodore Hask was away.", {})
	var cap: Dictionary = by.get("Commodore Hask captured The Gate.", {})
	report.call(not walk.is_empty() and (walk["color"] as Color).is_equal_approx(Style.PARCH) and int(walk["rank"]) == Recap.OTHERS and not cap.is_empty() and (cap["color"] as Color).is_equal_approx(Style.PARCH),
		"a walk-in between rivals, and a rival's land taken, in the others' parchment: nobody at the table lost anything")
	var li: int = lines.find(by.get("Grand Marshal Varek takes the lead from Dad.", {}))
	var last_his := -1
	var first_rest := lines.size()
	for i in lines.size():
		if int(lines[i]["rank"]) <= Recap.HIS:
			last_his = i
		elif i != li:
			first_rest = mini(first_rest, i)
	report.call(li >= 0 and last_his < li and li < first_rest and int(lines[li]["rank"]) == Recap.RIVAL_LEAD and (lines[li]["color"] as Color).is_equal_approx(bad),
		"a rival taking the lead comes after Dad's own fights and before the others' (line %d of %d), in the loss colour: it was his" % [li + 1, lines.size()])
	s.history[3]["score"] = {"red": 11, "blue": 10, "green": 4} ## Dad keeps it
	s.history[2]["score"] = {"red": 9, "blue": 10, "green": 4} ## ...having taken it this round
	var lines2: Array = rc.lines_of_round()
	report.call(not lines2.is_empty() and str(lines2[0]["text"]) == "Dad takes the lead from Grand Marshal Varek." and int(lines2[0]["rank"]) == Recap.LEAD and (lines2[0]["color"] as Color).is_equal_approx(Style.GOOD),
		"Dad taking the lead stays high, above his fights, and reads as a gain (%s)" % (str(lines2[0]["text"]) if not lines2.is_empty() else "none"))
	## a land taken in the scramble for spoils from the one who had just taken it, and an assault's numbers
	## never lent to another who took the land after it
	s.events = [
		{"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "blue", "attackerSize": 5, "defenderSize": 2, "attackerWon": true, "winnerRemaining": 4, "to": "ridge", "from": "beacon"},
		{"kind": Types.EVENT_OCCUPIED, "terrId": "ridge", "playerId": "red", "previousOwner": "blue", "armies": 4},
		{"kind": Types.EVENT_SPOILS, "to": "ridge", "playerA": "green", "playerB": "red", "sizeA": 6, "sizeB": 4, "winnerId": "green", "winnerRemaining": 3},
		{"kind": Types.EVENT_OCCUPIED, "terrId": "ridge", "playerId": "green", "previousOwner": "red", "armies": 3}]
	var texts3: Array = rc.lines_of_round().map(func(l): return str(l["text"]))
	report.call(texts3.has("Dad took Ridge from Grand Marshal Varek, 5 against 2, marching from Beacon.") and texts3.has("Commodore Hask took Ridge from Dad, 6 against 4."),
		"spoils say their own numbers, and Dad's assault's numbers stay his (%s)" % str(texts3))
	## a rival's region whole: the others' parchment, not his seat's green (which read as a gain at the table)
	var m: Types.MapDef = s.map
	var r0: String = ""
	for r in m.region_bonus.keys():
		if Moments.region_holder(s.world, m, str(r)) != "green":
			r0 = str(r)
			break
	var post: Types.World = s.world.clone()
	for t in MapLib.region_members(m, r0):
		post.set_hex(str(t), "green", 2)
	s.pre_world = s.world.clone()
	s.world = post
	var told: Array = Recap.moments_said(s).filter(func(x): return str(x[1]).begins_with("Commodore Hask holds all of"))
	report.call(told.size() == 1 and (told[0][2] as Color).is_equal_approx(Style.PARCH), "a rival's region, won: the others' parchment, not his seat's colour (%s)" % str(told))
	rc.free()
	s.queue_free()


# ---------------------------------------------------------------- the advisor's plan

func _card_word(s: Node, sheet: Types.Sheet, to: String) -> String:
	## what the order card says for this sheet's attack on `to` (order_card.gd: odds_into against what it holds now)
	var OddsSaid: Script = load("res://game/ui/odds_said.gd")
	s.planner = "red"
	s.drafts["red"] = sheet
	return OddsSaid.of(s.odds_into(to, int(s.expected_defense(to)["now"])))


func _drafted(report: Callable, tree: SceneTree) -> void:
	## v2.7 (the gate's pre-walk, with the first lane's OddsSaid): the advisor's plan said "Attack X with N from Y —
	## lock." where the order card says "near certain". His word is now the card's for the same attack, never "lock".
	var Counsel: Script = load("res://game/core/counsel.gd")
	var Combat: Script = load("res://engine/combat.gd")
	var s := _table(tree, 3)
	var m: Types.MapDef = s.map
	## a land two of Dad's border, for one front and for two
	var to := ""
	var froms: Array = []
	for t in m.territories.keys():
		var ns: Array = Array(MapLib.neighbors(m, str(t)))
		if ns.size() >= 2:
			to = str(t)
			froms = [str(ns[0]), str(ns[1])]
			break
	var paint := {}
	for t in m.territories.keys():
		paint[str(t)] = ["green", 2]
	paint[froms[0]] = ["red", 25]
	paint[froms[1]] = ["red", 12]
	paint[to] = ["blue", 1]
	s.world = H.paint(m, paint)
	s.world.round = 3
	var one := Types.Sheet.new()
	one.player_id = "red"
	var pk := Types.Packet.new()
	pk.from_id = froms[0]
	pk.to_id = to
	pk.strength = 20
	one.packets.append(pk)
	var bonus: int = MapLib.defender_bonus(s.world, m, to)
	var was: String = Combat.odds_word(20, 1, m.battle, bonus)
	var said: Array = Counsel.explain(s, one).filter(func(l): return str(l[0]) == "attack").map(func(l): return str(l[1]))
	var card: String = _card_word(s, one, to)
	report.call(was == Combat.ODDS_LOCK and said.size() == 1 and str(said[0]).ends_with("— %s." % card) and card == "near certain" and not str(said[0]).contains("lock"),
		"an attack Combat calls a lock: the advisor says the order card's word, “near certain” (%s; the card: %s)" % [str(said), card])
	## two fronts, priced as the card prices them (rules 21)
	s.world.set_hex(to, "blue", 10)
	var two := Types.Sheet.new()
	two.player_id = "red"
	for f in [[froms[0], 7], [froms[1], 7]]:
		var q := Types.Packet.new()
		q.from_id = str(f[0])
		q.to_id = to
		q.strength = int(f[1])
		two.packets.append(q)
	var said2: Array = Counsel.explain(s, two).filter(func(l): return str(l[0]) == "attack").map(func(l): return str(l[1]))
	var card2: String = _card_word(s, two, to)
	report.call(said2.size() == 1 and str(said2[0]).contains("— %s." % card2) and card2 != "near certain", "an attack from two lands: his word is the card's for the two fronts (%s; the card: %s)" % [str(said2), card2])
	## his own plan, on the table as it stands: no line says "lock", each attack the card's word
	s.world = H.paint(m, {"beacon": ["red", 14], "ridge": ["blue", 2], "mill": ["blue", 1], "gate": ["neutral", 2], "harbor": ["red", 12], "docks": ["green", 1], "quarry": ["green", 3]})
	s.world.round = 3
	var plan: Types.Sheet = Counsel.draft(s)
	var lines: Array = Counsel.explain(s, plan).map(func(l): return str(l[1]))
	var agree := true
	var targets := {}
	for raw in plan.packets:
		targets[(raw as Types.Packet).to_id] = true
	for t in targets.keys():
		var w: String = _card_word(s, plan, str(t))
		agree = agree and lines.any(func(l): return str(l).begins_with("Attack %s with" % s.hex_name(str(t))) and str(l).contains("— %s." % w))
	report.call(not targets.is_empty() and agree and not lines.any(func(l): return str(l).contains("lock")),
		"his own plan: %d attack(s), each in the order card's word, none “lock” (%s)" % [targets.size(), " / ".join(lines)])
	s.queue_free()


# ---------------------------------------------------------------- the claim (rules 24)

func _claims(report: Callable, tree: SceneTree) -> void:
	## A Capital war's claim, and an order done and revealed: the report's lines, who broke one, the words
	var s := _table(tree, 3)
	var Recap: Script = load("res://game/ui/recap.gd")
	s.map.capitals = true
	s.map.victory = "capitals"
	(s.world.players["red"] as Types.PlayerState).capital = "harbor"
	(s.world.players["green"] as Types.PlayerState).capital = "docks"
	var made := {"kind": Types.EVENT_CLAIMED, "how": "capitals", "playerId": "blue", "held": 2, "need": 2, "round": 3}
	report.call(Moments.claims([{"kind": Types.EVENT_OCCUPIED}, made]) == [made] and Moments.claims([made], Types.EVENT_CLAIM_BROKEN).is_empty(), "the round's claims, from its events")
	var l: Dictionary = Recap.claim_said(s, made)
	report.call(str(l["text"]) == "Grand Marshal Varek claims the war with 2 of the 3 crowns. Take one back next round, or it's over." and int(l["rank"]) == Recap.LEAD and bool(l["big"]),
		"a rival's claim: the report says it, large, beside the lead (%s)" % str(l["text"]))
	made["playerId"] = "red"
	var l2: Dictionary = Recap.claim_said(s, made)
	report.call(str(l2["text"]) == "Dad claims the war with 2 of the 3 crowns! Hold them through the next round to win it." and int(l2["rank"]) == Recap.TRIUMPH,
		"...his own, a triumph that says what comes next (%s)" % str(l2["text"]))
	s.map.victory = "orders"
	var o := {"kind": Types.EVENT_CLAIMED, "how": "orders", "playerId": "blue", "order": {"kind": "lands", "n": 5}, "done": 5, "of": 5, "round": 3}
	report.call(str(Recap.claim_said(s, o)["text"]) == "Grand Marshal Varek's orders are done, and revealed: The Wide Realm, to hold 5 lands. Break them next round, or it's over.",
		"an order done is revealed in the report: %s" % str(Recap.claim_said(s, o)["text"]))
	var region: String = str(s.map.region_bonus.keys()[0])
	var rname: String = str(s.map.region_names.get(region, region))
	report.call(Recap.order_said({"kind": "regions", "regions": [region], "any": 1}, s) == "Two Regions, to hold all of %s and one more region" % rname
		and Recap.order_said({"kind": "break", "rival": "red"}, s) == "The Reckoning, to take Dad's capital and hold it"
		and Recap.order_said({"kind": "holds", "lands": ["harbor", "docks", "quarry"], "n": 2, "what": "ports"}, s) == "The Harbours, to hold 2 of the 3 ports",
		"every kind of order in a few words: %s / %s" % [Recap.order_said({"kind": "regions", "regions": [region], "any": 1}, s), Recap.order_said({"kind": "break", "rival": "red"}, s)])
	## broken: who did it comes from the story's claim_broken fact (else the first to take a land of his)
	var broke := {"kind": Types.EVENT_CLAIM_BROKEN, "how": "capitals", "playerId": "blue", "held": 1, "need": 2, "round": 4}
	var by_dad := [{"kind": "took", "by": "red", "from": "blue", "land": "ridge"}, {"kind": "claim_broken", "from": "blue", "by": "red", "how": "capitals"}]
	report.call(Moments.breaker(by_dad, "blue") == "red" and Moments.breaker(by_dad.slice(0, 1), "blue") == "red" and Moments.breaker([], "blue") == "",
		"who broke a claim: the story says, or the first to take a land of his, or nobody")
	var l3: Dictionary = Recap.broken_said(s, broke, by_dad)
	report.call(str(l3["text"]) == "Dad broke Grand Marshal Varek's claim! The war goes on." and int(l3["rank"]) == Recap.TRIUMPH,
		"a rival's claim broken by his hand: a triumph (%s)" % str(l3["text"]))
	var l4: Dictionary = Recap.broken_said(s, broke, [{"kind": "claim_broken", "from": "blue", "by": "green", "how": "capitals"}])
	report.call(str(l4["text"]) == "Commodore Hask broke Grand Marshal Varek's claim. The war goes on." and int(l4["rank"]) == Recap.LEAD,
		"...by another's, relief (%s)" % str(l4["text"]))
	broke["playerId"] = "red"
	var l5: Dictionary = Recap.broken_said(s, broke, [{"kind": "claim_broken", "from": "red", "by": "blue", "how": "capitals"}])
	report.call(str(l5["text"]) == "Grand Marshal Varek broke Dad's claim." and int(l5["rank"]) == Recap.LEAD and bool(l5["big"]),
		"...and his own broken, a loss he sees at once (%s)" % str(l5["text"]))
	## the words: the claimant's, the breaker's, the broken claimant's, each once a war
	var b := Banter.new()
	var c: Dictionary = b.claim(s, "blue", "capitals")
	var c2: Dictionary = b.claim(s, "green", "orders")
	var c3: Dictionary = b.claim_breaker(s, "blue", "red")
	var c4: Dictionary = b.claim_lost(s, "green")
	report.call(str(c.get("key", "")) == "claim_crowns" and str(c2.get("key", "")) == "claim_orders" and str(c3.get("key", "")) == "claim_breaker" and str(c3.get("to", "")) == "red"
		and str(c4.get("key", "")) == "claim_lost" and b.claim(s, "red", "capitals").is_empty() and b.claim_breaker(s, "blue", "green").is_empty(),
		"the claimant has his word, the rival who breaks a claim at the table his, a broken claimant his (and the table's own seats none)")
	b.spoke(c, 3)
	report.call(b.claim(s, "blue", "capitals").is_empty(), "...once a war")
	## what the table has told, for others who would show a claim (the war lane's plate stays quiet then)
	report.call(not b.told_claim("red", "blue", 4), "a claim nobody has been told of yet")
	b.tell_claim("red", "blue", 4)
	report.call(b.told_claim("red", "blue", 4) and not b.told_claim("red", "blue", 6) and not b.told_claim("green", "blue", 4),
		"told_claim: told to this commander, of this claim (the one standing since round 4), not a later claim of his nor another viewer")
	var now: int = Banter.round_fought(s)
	b.tell_broken("blue", now)
	report.call(b.told_broken("blue", now) and not b.told_broken("blue", now + 1) and not b.told_broken("green", now),
		"told_broken: this commander's claim, told as broken in this round only")
	_told_by_the_table(report, tree, s)
	s.queue_free()


func _capital_words(report: Callable, tree: SceneTree) -> void:
	## the review of Dad's first hour: "Name our capital" read as typing one. At an ordinary war's deployment
	## the advisor asks him to choose it, and says the crown is already on one
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.new_game({"map": "res://maps/known24.json", "seed": 27, "length": "standard", "deal": "random", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"},
		{"id": "green", "name": "Commodore Hask", "kind": "ai", "ai": "hask", "portrait": "hask"}]})
	var item := {}
	for it in load("res://game/core/counsel.gd").advice(s):
		if str(it.get("key", "")) == "capital":
			item = it
	var text: String = str(item.get("text", ""))
	var cap: String = s.hex_name(s.capital_shown("red")) if s.phase == Session.Phase.OPENING else "?"
	report.call(s.capital_choosable() and text.begins_with("Choose our capital, Commander. I have marked %s with the crown" % cap) and not text.contains("Name ")
		and text.contains("'Make this our capital'") and str(item.get("voice", "")) == "capital_choose",
		"deployment: the advisor asks us to choose our capital, the crown already on one (%s)" % text)
	## his spoken line (capital_choose, voiced since v1.8) never said "name": its words and its takes still agree
	var said: Array = Lines.takes("advisor", "capital_choose")
	report.call(not said.is_empty() and said.all(func(t): return not str(t).to_lower().contains("name")) and not Lines.unvoiced("advisor", "capital_choose"),
		"...and the words he speaks with it, unchanged and voiced, never said \"name\" (%s)" % str(said))
	s.queue_free()


func _told_by_the_table(report: Callable, tree: SceneTree, s: Node) -> void:
	## table_talk.gd's own two questions (it names the Audio autoload: loaded only where the runner has it)
	if tree.root.get_node_or_null("Audio") == null:
		report.call(true, "(no Audio autoload in this runner: the probe asks the table's told_claim and told_broken)")
		return
	var tt: Node = load("res://game/ui/table_talk.gd").new()
	tt.session = s
	report.call(not tt.told_claim("red", "blue", 4) and not tt.told_broken("blue"), "the table: nothing told yet")
	tt.banter.tell_claim("red", "blue", 4)
	tt.banter.tell_broken("blue", Banter.round_fought(s))
	report.call(tt.told_claim("red", "blue", 4) and not tt.told_claim("red", "blue", 5) and tt._claims_told.has("red|blue|4"),
		"the table's told_claim(me, pid, since) answers for the claim the round opened on (and the old name still reads)")
	var h: Array = s.history.duplicate()
	report.call(tt.told_broken("blue") and not tt.told_broken("green"), "the table's told_broken(pid): his claim, broken in the round being told")
	s.history.append({"round": int(h[-1]["round"]) + 1, "story": []})
	report.call(not tt.told_broken("blue"), "...and no longer once the next round has been fought")
	s.history = h
	tt.free()


# ---------------------------------------------------------------- a whole war

const WARS := [["domination", "short", 3], ["domination", "short", 8], ["domination", "short", 21],
	["capitals", "standard", 5], ["capitals", "standard", 9], ["orders", "standard", 5], ["orders", "standard", 12]]


func _war(report: Callable, tree: SceneTree) -> void:
	## AI wars (Dad's seat played by his counsel): the facts and the moments agree with the world, every
	## grudge spoken is said by one marching on the one who gave it, and where the war's rivals plan by their
	## grudges (a Capital war, Secret orders) it is the one his plans leaned on as the orders were sealed
	## (session.grudge_of); in a war for points grudge_of names nobody. A claim and a broken claim have their
	## lines, and the table never repeats itself
	var st := {"regions": 0, "falls": 0, "grudges": 0, "grudges_lean": 0, "leant": 0, "compared": 0, "compared_pts": 0, "leant_pts": 0,
		"claims": 0, "broken": 0, "bad": []}
	for w in WARS:
		_war_one(tree, str(w[0]), str(w[1]), int(w[2]), st)
	var bad: Array = st["bad"]
	report.call(bad.is_empty(), "%d AI wars: every region won is held, every fallen commander is out, every grudge spoken is the one acted on, nobody says the same words twice %s" % [WARS.size(), str(bad.slice(0, 6))])
	report.call(int(st["regions"]) > 0 and int(st["grudges"]) > 0 and int(st["grudges_lean"]) > 0,
		"...regions were won (%d), commanders fell (%d), grudges and quarrels were spoken: %d in the wars for points (on the march), %d where the rivals lean (the grudge leaned on)" % [st["regions"], st["falls"], st["grudges"], st["grudges_lean"]])
	report.call(int(st["compared"]) > 0 and int(st["leant"]) > 0 and int(st["compared_pts"]) > 0 and int(st["leant_pts"]) == 0,
		"...and in the Capital wars and Secret orders every rival's grudge, round by round, as the table reads it matches session.grudge_of as his orders were sealed (%d rivals' rounds, %d leaning on someone); in the wars for points grudge_of named nobody in %d rivals' rounds (%d did)" % [st["compared"], st["leant"], st["compared_pts"], st["leant_pts"]])
	report.call(int(st["claims"]) > 0, "...claims made (%d) and broken (%d) in the Capital wars and Secret orders, each with its line in the report" % [st["claims"], st["broken"]])


func _war_one(tree: SceneTree, victory: String, length: String, seed: int, st: Dictionary) -> void:
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.new_game({"map": "res://maps/known24.json", "seed": seed, "length": length, "victory": victory, "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"},
		{"id": "green", "name": "Commodore Hask", "kind": "ai", "ai": "hask", "portrait": "hask"},
		{"id": "gold", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"}]})
	var Recap: Script = load("res://game/ui/recap.gd")
	var b := Banter.new()
	var bad: Array = st["bad"]
	var tag: String = "%s %d" % [victory, seed]
	var want := {} ## round -> {rival: session.grudge_of(rival).on, as that round's orders were sealed}
	var guard := 0
	while s.phase != Session.Phase.GAME_OVER and guard < 300:
		guard += 1
		match s.phase:
			Session.Phase.OPENING, Session.Phase.PLANNING:
				if s.phase == Session.Phase.PLANNING and not want.has(s.world.round):
					var lean := {}
					for seat in s.seats:
						if str(seat["kind"]) == "ai" and s.world.players[str(seat["id"])].alive:
							lean[str(seat["id"])] = str(s.grudge_of(str(seat["id"])).get("on", ""))
					want[s.world.round] = lean
				s.auto_deploy()
				if s.phase == Session.Phase.PLANNING and s.is_human(s.planner):
					var adv = load("res://game/core/counsel.gd").draft(s)
					load("res://game/core/counsel.gd").adopt(s, adv)
				s.lock()
			Session.Phase.MANEUVER:
				s.advise_moves()
				s.lock()
			Session.Phase.CINEMA:
				if s.pre_world != null and not s.history.is_empty():
					_round_told(s, b, Recap, want, st, tag)
				s.cinema_done()
			Session.Phase.RECAP:
				s.next_round()
			Session.Phase.DRAFT:
				s.ai_claim() if not s.is_human(s.draft_turn()) else s.claim(s.draft_pick_for("red"))
			_:
				break
	for k in b.said.keys():
		var who: String = str(k).split("|")[0]
		var key: String = str(k).split("|")[1]
		if int(b.said[k]) > Lines.takes(who, key).size():
			bad.append("%s: %s said %d times" % [tag, k, int(b.said[k])])
	s.queue_free()


func _round_told(s: Node, b: RefCounted, Recap: Script, want: Dictionary, st: Dictionary, tag: String) -> void:
	var bad: Array = st["bad"]
	var r: int = Banter.round_fought(s)
	b.take_in(s)
	for rw in Moments.regions_won(s.pre_world, s.world, s.map):
		st["regions"] = int(st["regions"]) + 1
		if Moments.region_holder(s.world, s.map, str(rw["region"])) != str(rw["pid"]):
			bad.append("%s: region %s" % [tag, str(rw)])
	for f in Moments.fallen(s.events):
		st["falls"] = int(st["falls"]) + 1
		if s.world.players[str(f["pid"])].alive:
			bad.append("%s: fallen but alive %s" % [tag, str(f)])
	## the grudge each rival acted on, as the table reads it a round on, is the one grudge_of named then (and in a
	## war for points, where they plan as v2.6's did, grudge_of names nobody and the table reads nobody)
	var leaning: bool = Banter.leans(s)
	var lean: Dictionary = want.get(r, {})
	for pid in lean.keys():
		st["compared" if leaning else "compared_pts"] = int(st["compared" if leaning else "compared_pts"]) + 1
		if str(lean[pid]) != "":
			st["leant" if leaning else "leant_pts"] = int(st["leant" if leaning else "leant_pts"]) + 1
		if b.acting_on(s, str(pid)) != str(lean[pid]):
			bad.append("%s r%d: %s acted on %s, read as %s" % [tag, r, pid, lean[pid], b.acting_on(s, str(pid))])
	var g: Dictionary = b.grudge(s)
	if not g.is_empty():
		st["grudges_lean" if leaning else "grudges"] = int(st["grudges_lean" if leaning else "grudges"]) + 1
		var marching: Dictionary = Banter.marching(s.rounds_log[-1], s.pre_world)
		if (leaning and want.has(r) and str(lean.get(str(g["pid"]), "")) != str(g["to"])) or not (marching.get(str(g["pid"]), {}) as Dictionary).has(str(g["to"])):
			bad.append("%s r%d: %s spoke of %s (%s) but acted on %s" % [tag, r, g["pid"], g["to"], g["key"], lean.get(str(g["pid"]), "?") if leaning else "his march"])
		b.spoke(g, r)
	## a claim made, or broken: its line in the report, and the claimant's (or the breaker's) word
	for e in Moments.claims(s.events):
		st["claims"] = int(st["claims"]) + 1
		var l: Dictionary = Recap.claim_said(s, e)
		var pid2: String = str(e["playerId"])
		if not str(l.get("text", "")).begins_with(s.name_of(pid2)) or not bool(l.get("big", false)):
			bad.append("%s r%d: claim line %s" % [tag, r, str(l)])
		if not s.is_human(pid2) and b.can_say(Banter.voice_of(s, pid2), "claim_crowns" if str(e["how"]) == "capitals" else "claim_orders") and b.claim(s, pid2, str(e["how"])).is_empty():
			bad.append("%s r%d: %s has no word for his claim" % [tag, r, pid2])
	for e in Moments.claims(s.events, Types.EVENT_CLAIM_BROKEN):
		st["broken"] = int(st["broken"]) + 1
		var by: String = Moments.breaker(Banter.told_facts(s), str(e["playerId"]))
		var l2: Dictionary = Recap.broken_said(s, e, Banter.told_facts(s))
		if not str(l2.get("text", "")).contains("claim") or (by != "" and not str(l2["text"]).begins_with(s.name_of(by))):
			bad.append("%s r%d: broken line %s (by %s)" % [tag, r, str(l2), by])


# ---------------------------------------------------------------- a line with no voice

func _reading(report: Callable, tree: SceneTree) -> void:
	var au: Node = tree.root.get_node_or_null("Audio")
	if au == null:
		report.call(true, "(no Audio autoload in this runner: the probe checks the silent line)")
		return
	report.call(au.read_secs("Noted.") >= 1.8 and au.read_secs("x".repeat(400)) <= 6.5 and au.read_secs("A line of some forty letters, give or take.") > au.read_secs("Noted."),
		"a line's reading time grows with its words, between 1.8 and 6.5 seconds")
