## v2.9.4, the moments lane (12-17): the round's turning points told on the map (game/ui/turn_beats.gd), worked from
## the fresh players' kept war (wars/20261217T043806-1797482928.json: the Marches, You against Captain Oren, 8 rounds):
##   round 7  Oren took Blackford and Warmwater and broke the player's South Crown ("only red lines in the report")
##   a rival drawing level at the top (round 4), beside v2.10's lead beat (rounds 1, 3, 5); the battle's last word
## Nothing here changes the war: the beats read what the engine reported, and the war replays to its hashes.
extends RefCounted

const Session := preload("res://game/core/session.gd")
const TurnBeats := preload("res://game/ui/turn_beats.gd")
const Moments := preload("res://game/ui/moments.gd")

const WAR := "res://wars/20261217T043806-1797482928.json"

var _d: Dictionary = {}


func run(report: Callable, tree: SceneTree = null) -> void:
	if tree == null:
		return
	var was := Session.SAVE_PATH
	Session.SAVE_PATH = "user://test_v29m_save_%d.json" % OS.get_process_id()
	_d = JSON.parse_string(FileAccess.get_file_as_string(WAR))
	_broken(report, tree)
	_leads(report, tree)
	_close(report)
	_gamble(report, tree)
	_whose(report, tree)
	_last_war(report)
	_fallen_quiet(report, tree)
	_fortune_told(report, tree)
	_crown_back(report, tree)
	report.call(TurnBeats.bar_words({"caption": "Scramble for The Gate", "sub": "You (4), Captain Oren (2) — every man for himself. You are left standing with 1.", "said": "You (4), Captain Oren (2) — every man for himself."}) == "Scramble for The Gate — You (4), Captain Oren (2) — every man for himself."
		and TurnBeats.bar_words({"caption": "The dust settles", "sub": ""}) == "The dust settles",
		"the bar names a scramble before it is fought, not who is left standing (player C's round 1)")
	Session.SAVE_PATH = was


func _at_round(tree: SceneTree, rounds_played: int) -> Node:
	var d: Dictionary = _d.duplicate(true)
	for k in ["sheets", "maneuvers", "hashes"]:
		d[k] = (d[k] as Array).slice(0, rounds_played)
	d["winner"] = ""
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.load_save()
	return s


func _pair(tree: SceneTree, rn: int) -> Array:
	## [the world the round began on (after the regroup before it), the session with the round played]
	var before: Node = _at_round(tree, rn - 1)
	var pre = before.world.clone()
	before.clear_save()
	before.queue_free()
	return [pre, _at_round(tree, rn)]


func _broken(report: Callable, tree: SceneTree) -> void:
	var pr: Array = _pair(tree, 7)
	var s: Node = pr[1]
	var bs: Array = TurnBeats.broken_beats(s, pr[0], 40)
	var mine: Array = bs.filter(func(b): return s.is_human(str(b["holder"])))
	var b: Dictionary = mine[0] if not mine.is_empty() else {}
	report.call(not b.is_empty() and str(b["caption"]) == "Oren breaks your South Crown",
		"round 7: the South Crown broken is a beat of its own, in the breaker's words (\"%s\")" % str(b.get("caption", bs)))
	report.call(not b.is_empty() and str(b["sub"]).begins_with("Its +") and str(b["sub"]).ends_with("until you hold it whole again."),
		"round 7: it says what the region paid and that it pays again when whole (\"%s\")" % str(b.get("sub", "")))
	var members: Array = Array(load("res://engine/map.gd").region_members(s.map, str(b.get("region", ""))))
	report.call(not b.is_empty() and members.has(str(b.get("flash", ""))) and str(b.get("flash_text", "")) == "BROKEN" and (b["pulse"] as Array).size() == members.size(),
		"round 7: BROKEN over the land it was broken at (%s), every land of the region answering (%d)" % [str(b.get("flash", "")), members.size()])
	report.call(TurnBeats.beats(s, pr[0], 40).size() >= bs.size(), "the round's beats carry the broken ones")
	s.winner = str(s.seats[0]["id"])
	report.call(TurnBeats.beats(s, pr[0], 40).is_empty(), "a war already won tells no turning point (the ending does)")
	s.winner = ""
	s.clear_save()
	s.queue_free()


func _leads(report: Callable, tree: SceneTree) -> void:
	## the war's scores: Oren 6 to 3 (round 1), You 11 to 7 (3), level at 11 (4), You 10 to 6 (5). A new sole leader is
	## round_beats.gd's beat (v2.10); a rival drawing level is this one's, and only in round 4
	var RoundBeats = load("res://game/ui/round_beats.gd")
	var level := {}
	var lead := {}
	for rn in range(1, (_d["sheets"] as Array).size() + 1):
		var s: Node = _at_round(tree, rn)
		var b: Dictionary = TurnBeats.level_beat(s, 40)
		if not b.is_empty():
			level[rn] = "%s · %s" % [str(b["caption"]), str(b["sub"])]
			if not bool(b.get("stand_back", false)) or (b["pulse"] as Array).is_empty():
				level[rn] += " (no stand-back or no lands answering)"
		var lb: Dictionary = RoundBeats.lead_beat(s, rn, 40)
		if not lb.is_empty():
			lead[rn] = true
		s.clear_save()
		s.queue_free()
	report.call(level == {4: "Oren draws level with you · 11 points each at the top."}, "a rival drawing level is told in round 4 alone, in these words (%s)" % str(level))
	report.call(lead.keys() == [1, 3, 5], "the lead taken alone is round_beats.gd's, in rounds 1, 3 and 5, never beside a level beat (%s)" % str(lead.keys()))


func _close(report: Callable) -> void:
	## the battle's last word (game/ui/battle_close.gd): the players' Sunreach, 13 against 3 at 90%, the bar down to 26%, won
	## with 2 left, is the brink; a win at long odds stays an upset; the last man stands; a plain win is "Decided."
	var BC = load("res://game/ui/battle_close.gd")
	var brink: Dictionary = BC.moment(true, 13, 3, true, 0, 2, 0.26)
	report.call(str(brink["kind"]) == "brink" and str(brink["shout"]) == "FROM THE BRINK!" and str(brink["closing"]) == "Decided. It stood at 26% at its worst.",
		"Sunreach: favoured, down to 26%%, won: the brink (%s, \"%s\")" % [str(brink["shout"]), str(brink["closing"])])
	var last_brink: Dictionary = BC.moment(true, 13, 3, true, 0, 1, 0.12)
	report.call(str(last_brink["closing"]) == "Decided by the last man, from 12%.", "and by the last man (\"%s\")" % str(last_brink["closing"]))
	var up: Dictionary = BC.moment(true, 3, 9, true, 0, 1, 0.05)
	report.call(str(up["kind"]) == "upset" and str(up["closing"]).begins_with("Decided, against "), "a win at long odds from the start stays an upset (\"%s\")" % str(up["closing"]))
	var last: Dictionary = BC.moment(true, 9, 3, true, 0, 1, 0.55)
	report.call(str(last["kind"]) == "last" and str(last["shout"]) == "THE LAST MAN STANDING!", "one man left, never near the brink: the last man (%s)" % str(last["kind"]))
	var plain: Dictionary = BC.moment(true, 9, 3, true, 0, 6, 0.8)
	var lost_side: Dictionary = BC.moment(true, 4, 4, false, 0, 2, 0.31)
	report.call(BC.doomed(1, 4, true, false) and BC.doomed(4, 1, true, true) and not BC.doomed(1, 4, false, false) and not BC.doomed(1, 4, true, true),
		"ONE MAN LEFT only for a man who isn't about to fall in the battle's last exchange")
	report.call(BC.shout_color(Color.GOLD, false, true) != Color.GOLD and BC.shout_color(Color.GOLD, true, false) == Color.GOLD and BC.shout_color(Color.GOLD, false, false) == Color.GOLD,
		"a rival's win from the brink over us is shouted in our loss's colour, ours and rivals' between themselves in gold (player D)")
	report.call(BC.live_pct(0.996) == 99 and BC.live_pct(0.003) == 1 and BC.live_pct(0.5) == 50 and BC.live_pct(1.0) == 99,
		"a fight not yet decided is never 100%% or 0%% on the bar (%d, %d)" % [BC.live_pct(0.996), BC.live_pct(0.003)])
	report.call(str(plain["kind"]) == "" and str(plain["closing"]) == "Decided." and str(lost_side["kind"]) == "",
		"a plain win, and a defender who was never under 30%% (%s), are only \"Decided.\"" % str(lost_side["kind"]))


func _gamble(report: Callable, tree: SceneTree) -> void:
	## the seal's walk-in warning, answered at the report's end: the players' rounds 2 (Olivespire left open, nobody came),
	## 4 (Blackford walked into, Ironford not) and 5 (Olivespire walked into; Warmwater and Ironford not), sealed as they
	## sealed them and resolved live (Oren plans as he did: each round ends on its kept hash)
	var SealSaid = load("res://game/ui/seal_said.gd")
	var Hash = load("res://engine/hash.gd")
	var Types = load("res://engine/types.gd")
	var got := {}
	var hashes_ok := true
	for rn in [2, 4, 5]:
		var s: Node = _at_round(tree, rn - 1)
		var me: String = s.planner
		for raw in (_d["sheets"] as Array)[rn - 1]:
			if str(raw.get("playerId", "")) == me:
				s.drafts[me] = Types.Sheet.from_dict(raw)
		SealSaid.remember(s, SealSaid.found(s))
		s.lock() ## (instant: the round resolves at once)
		hashes_ok = hashes_ok and Hash.world_hash(s.world) == str((_d["hashes"] as Array)[rn - 1])
		var bs: Array = TurnBeats.gamble_beats(s, s.pre_world, 40)
		got[rn] = bs.map(func(b): return "%s · %s" % [str(b["caption"]), str(b["sub"])])
		if rn == 5:
			## staged: two more of his lands, untouched this round, on the list the seal kept
			var kept: Dictionary = s.get_meta(SealSaid.OPEN)
			var more: Array = (kept[me] as Array).duplicate()
			var touched := {}
			for e in s.events:
				if str(e.get("kind", "")) in [Types.EVENT_INVASION, Types.EVENT_MELEE, Types.EVENT_SCRAMBLE, Types.EVENT_OCCUPIED, Types.EVENT_SPOILS, Types.EVENT_CLASH]:
					for key in ["to", "terrId", "hexA", "hexB"]:
						touched[str(e.get(key, ""))] = true
			for t in load("res://engine/map.gd").player_territory_ids(s.world, me):
				if more.size() < 4 and not touched.has(str(t)) and not more.has(str(t)):
					more.append(str(t))
			got["four_lands"] = more
			kept[me] = more
			var four: Array = TurnBeats.gamble_beats(s, s.pre_world, 40)
			got["four"] = four.map(func(b): return "%s · %s" % [str(b["caption"]), str(b["sub"])])
		s.clear_save()
		s.queue_free()
	report.call(hashes_ok, "the rounds sealed as the players sealed them end on their kept hashes")
	report.call(got.get(2, []) == ["Nobody walked into Olivespire · You left it open, and the gamble held."], "round 2: Olivespire left open and nobody came (%s)" % str(got.get(2)))
	report.call(got.get(4, []) == ["Nobody walked into Ironford · You left it open, and the gamble held."], "round 4: Ironford held untouched; Blackford, walked into, is not said (%s)" % str(got.get(4)))
	report.call(got.get(5, []) == ["Nobody walked into Warmwater or Ironford · You left them open, and the gamble held."], "round 5: two held, the one walked into left out (%s)" % str(got.get(5)))
	## (Olivespire, walked into, is on the seal's list and not in the words)
	var names: Array = (got.get("four_lands", []) as Array).filter(func(l): return l != "olivespire").map(func(l): return l.capitalize())
	report.call(names.size() == 3 and got.get("four", []) == ["Nobody walked in · You left %s, %s and %s open, and the gamble held." % names],
		"three lands held: the names go under the banner's line (%s; %s)" % [str(got.get("four")), str(got.get("four_lands"))])


func _whose(report: Callable, tree: SceneTree) -> void:
	## the reveal says whose the attacks are, in seat order; a commander with no attack "held"
	var s: Node = _at_round(tree, 2)
	var red: String = str(s.seats[0]["id"])
	var blue: String = str(s.seats[1]["id"])
	var two: String = TurnBeats.whose(s, [{"owner": red}, {"owner": blue}, {"owner": blue}])
	var one: String = TurnBeats.whose(s, [{"owner": red}])
	report.call(two == "You 1 · Oren 2." and one == "You 1 · Oren held.", "the reveal: \"%s\", and \"%s\" (the first session's player: 1 attack, and it was his)" % [two, one])
	s.clear_save()
	s.queue_free()


func _last_war(report: Callable) -> void:
	## the title's line for the last war (game/ui/last_war.gd), from the career log's own entry
	var LW = load("res://game/ui/last_war.gd")
	var won: String = LW.said({"map_name": "The Marches", "rounds": 8, "winner": "You", "won": true, "place": 1, "of": 2, "rivals": [{"ai": "oren", "name": "Captain Oren"}]})
	var two: String = LW.said({"map_name": "The Isthmus", "rounds": 6, "winner": "Dad", "won": true, "rivals": [{"name": "Captain Oren"}, {"name": "Governor Quill"}]})
	var lost: String = LW.said({"map_name": "The Known World", "rounds": 10, "winner": "Governor Quill", "won": false, "place": 2, "of": 3, "rivals": []})
	var table: String = LW.said({"map_name": "The Marches", "rounds": 9, "winner": "Anna", "table": true})
	report.call(won == "Last war · Victory on the Marches over Captain Oren, in 8 rounds.", "the title's last war, won: \"%s\"" % won)
	report.call(two == "Last war · Victory on The Isthmus over Captain Oren and Governor Quill, in 6 rounds.".replace("The Isthmus", "the Isthmus"), "won over two: \"%s\"" % two)
	report.call(lost == "Last war · Governor Quill took the Known World, in 10 rounds. You came 2nd of 3.", "lost: \"%s\"" % lost)
	report.call(table == "Last war · Anna won the Marches, in 9 rounds.", "a table's war: \"%s\"" % table)
	report.call(LW.of_career({}) == "" and LW.of_career({"log": []}) == "" and LW.said({}) == "", "no war seen through: nothing said")


func _fallen_quiet(report: Callable, tree: SceneTree) -> void:
	## player C's war (wars/20261217T072920-1797492837.json): Captain Oren wiped out in round 1, then "Ready or not, here
	## I come!" in round 2's report. A commander out of the war neither taunts nor mourns a capital (rival_words.gd)
	var RW = load("res://game/ui/rival_words.gd")
	var keep: Dictionary = _d
	_d = JSON.parse_string(FileAccess.get_file_as_string("res://wars/20261217T072920-1797492837.json"))
	## (round 2 paused on a battle's call: the log's last sheets are round 1's, read against round 2's map, where Oren's
	## round-1 column was aimed at a land that had become yours)
	var s: Node = _at_round(tree, 1)
	var pre = s.world.clone()
	var oren := ""
	for seat in s.seats:
		if str(seat.get("ai", "")) == "oren":
			oren = str(seat["id"])
	var marched_on_you := false
	for d in s.rounds_log[-1]:
		if str(d.get("playerId", "")) == oren:
			for pk in d.get("packets", []):
				var ts = pre.get_territory(str(pk.get("to", "")))
				if ts != null and s.is_human(ts.owner):
					marched_on_you = true
	var all: Array = RW.taunters(s, pre, func(_pid): return true)
	report.call(oren != "" and marched_on_you and not RW.in_war(s, oren) and not all.has(oren),
		"Oren, out after round 1, is not among the rivals who taunt (he marched on you: %s; taunters %s)" % [str(marched_on_you), str(all)])
	s.clear_save()
	s.queue_free()
	_d = keep


func _fortune_told(report: Callable, tree: SceneTree) -> void:
	## player C's war, whole: "The war, as it will be told" now tells the Fortune favour that saved Beacon (round 4)
	var Chronicle = load("res://game/ui/chronicle.gd")
	var keep: Dictionary = _d
	_d = JSON.parse_string(FileAccess.get_file_as_string("res://wars/20261217T072920-1797492837.json"))
	var s: Node = _at_round(tree, (_d["sheets"] as Array).size())
	var lines: Array = Chronicle.lines(s)
	var told: Array = lines.filter(func(l): return str(l.get("text", "")).contains("Fortune"))
	report.call(told.size() == 1 and int(told[0]["round"]) == 4 and str(told[0]["text"]).contains("Beacon"),
		"player C's war tells the Fortune favour that saved Beacon, in round 4 (%s)" % str(told))
	var back: Dictionary = {}
	for rec in load("res://game/core/career.gd").annals(s).get("rounds", []):
		if int(rec.get("round", 0)) == 2:
			back = Chronicle.fell_back(s, rec.get("events", []))
	report.call(str(back.get("land", "")) == "ridge" and int(back.get("sent", 0)) == 12 and int(back.get("against", 0)) == 16 and int(back.get("home", 0)) == 9 and not lines.filter(func(l): return str(l.get("kind", "")) == "fell_back").is_empty(),
		"round 2's Ridge: 12 thrown at Quill's 16, beaten off, 9 brought home (%s; told when the chronicle has room: %s)" % [str(back),
		str(lines.filter(func(l): return str(l.get("kind", "")) == "fell_back"))])
	var none: Dictionary = Chronicle.fortune_paid([{"kind": "Invasion", "attackerId": "red", "defenderId": "green", "to": "beacon", "attackerWon": false, "calls": [{"call": "F", "by": "red"}]}])
	report.call(none.is_empty(), "a favour spent on a fight then lost is not told as one that paid")
	s.clear_save()
	s.queue_free()
	_d = keep


func _crown_back(report: Callable, tree: SceneTree) -> void:
	## player D's Capital war (wars/20261217T101525-1797503383.json): retaking their own capital read "YOUR CAPITAL FALLS!",
	## and the summary "You took your capital, Docks." / "Captain Oren took Captain Oren's capital, Harbor."
	var CM = load("res://game/ui/crown_moments.gd")
	var Recap = load("res://game/ui/recap.gd")
	var keep: Dictionary = _d
	_d = JSON.parse_string(FileAccess.get_file_as_string("res://wars/20261217T101525-1797503383.json"))
	var said: Array = []
	var captions: Array = []
	for rn in range(1, (_d["sheets"] as Array).size() + 1):
		var s: Node = _at_round(tree, rn)
		for rec in load("res://game/core/career.gd").annals(s).get("rounds", []):
			if int(rec.get("round", 0)) != rn:
				continue
			for e in rec.get("events", []):
				if str(e.get("kind", "")) == "CapitalTaken" and str(e.get("playerId", "")) == str(e.get("by", "")):
					captions.append("%d: %s" % [rn, CM.fall_caption(s, str(e["playerId"]), str(e["by"]), s.hex_name(str(e["terrId"])))])
					said.append("%d: %s" % [rn, CM.took_line(s, str(e["playerId"]), str(e["by"]), s.hex_name(str(e["terrId"])))])
		s.clear_save()
		s.queue_free()
	report.call(captions.has("2: You take Docks back!") and said.has("2: You took Docks back: your crown is home.") and said.has("2: Captain Oren took Harbor back: the crown is home."),
		"player D's round 2: Docks taken back is told so on the banner and in the summary (%s; %s)" % [str(captions), str(said)])
	var r1: Node = _at_round(tree, 1)
	var lb: Dictionary = load("res://game/ui/round_beats.gd").lead_beat(r1, 1, 40)
	report.call(str(lb.get("caption", "")) == "Quill takes the lead on points" and str(lb.get("sub", "")).contains("The crowns come first"),
		"player D's Capital war: the lead is told as on points, the crowns first (\"%s · %s\")" % [str(lb.get("caption", "")), str(lb.get("sub", ""))])
	r1.clear_save()
	r1.queue_free()
	var full: Node = _at_round(tree, (_d["sheets"] as Array).size())
	var paper: String = JSON.stringify(load("res://game/ui/war_gazette.gd").edition(full))
	report.call(not paper.contains("every one a walk-in") and not paper.contains("Harbor by walking in"),
		"player D's Gazette no longer calls Harbor's two fights walk-ins (%s)" % paper.substr(maxi(0, paper.find("walk") - 120), 240))
	full.clear_save()
	full.queue_free()
	report.call(not str(captions).contains("falls") and not str(said).contains("took Captain Oren's capital") and not str(said).contains("took your capital") and not str(captions + said).contains("their own"),
		"no crown taken back by its founder is told as a fall (%s)" % str(said))
	_d = keep
