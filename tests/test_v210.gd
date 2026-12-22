## v2.10, the Gazette (game/ui/war_gazette.gd): the war's front page, written only from what the war keeps.
##   - every kept war (wars/) prints an edition: a masthead, a headline, a lead, no stray format marks, the
##     default seat's grammar kept ("You carry", never "You carries"), and the same words when told twice
##   - the turn is the round the scores say: the winner not ahead after the round before it, ahead alone
##     after it and after every round since; a war won by a claim turns the round the claim was made
##   - the quarrel is counted from the story's own facts, uncooled; a single land taken is not a quarrel
##   - Fortune's column names the largest swings in session.luck_of, and nobody inside LUCK_SAID
##   - reading changes nothing: the war's hashes and its world are as they were
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Gazette := preload("res://game/ui/war_gazette.gd")
const Hash := preload("res://engine/hash.gd")
const CrownMoments := preload("res://game/ui/crown_moments.gd")
const Types := preload("res://engine/types.gd")
const RoundBeats := preload("res://game/ui/round_beats.gd")

const WARS := "res://wars"

var _save_was := ""


func run(report: Callable, tree: SceneTree = null) -> void:
	_quarrels(report)
	_turns(report)
	_crowns(report)
	_round_beats(report)
	if tree == null:
		return
	_save_was = Session.SAVE_PATH
	Session.SAVE_PATH = "user://test_v210_save_%d.json" % OS.get_process_id()
	var n := 0
	var kinds := {}
	for f in DirAccess.get_files_at(WARS):
		if not f.ends_with(".json"):
			continue
		var s: Node = _load(tree, WARS.path_join(f))
		if s == null:
			report.call(false, "the kept war %s loads" % f)
			continue
		n += 1
		_edition(report, s, f.get_basename().right(10))
		kinds[str(Gazette.edition(s)["facts"]["turn_how"])] = true
		s.free()
	report.call(n >= 9 and kinds.has("lead") and kinds.has("claim") and kinds.has("late") and kinds.has("never"),
		"every kept war prints a Gazette, and between them every kind of turn is told (%d wars: %s)" % [n, ", ".join(PackedStringArray(kinds.keys()))])
	if FileAccess.file_exists(Session.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Session.SAVE_PATH))
	Session.SAVE_PATH = _save_was


func _load(tree: SceneTree, path: String) -> Node:
	var text: String = FileAccess.get_file_as_string(path)
	if typeof(JSON.parse_string(text)) != TYPE_DICTIONARY:
		return null
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(text)
	f.close()
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	if not s.load_save():
		s.free()
		return null
	return s


func _words(ed: Dictionary) -> String:
	var out: String = "%s\n%s\n%s\n%s\n%s\n" % [ed["masthead"], ed["dateline"], ed["headline"], ed["deck"], ed["caption"]]
	for para in ed["lead"]:
		out += str(para) + "\n"
	for c in ed["columns"]:
		out += str(c["head"]) + "\n"
		for para in c["body"]:
			out += str(para) + "\n"
	return out


func _leads(sc: Dictionary, w: String) -> bool:
	for pid in sc.keys():
		if str(pid) != w and int(sc[pid]) >= int(sc.get(w, 0)):
			return false
	return true


func _edition(report: Callable, s: Node, tag: String) -> void:
	var hashes: Array = (s.hashes as Array).duplicate()
	var world: String = str(Hash.world_hash(s.world))
	var ed: Dictionary = Gazette.edition(s)
	var words: String = _words(ed)
	var again: String = _words(Gazette.edition(s))
	var bad: Array = []
	for mark in ["%s", "%d", "  .", " ,", "You is", "You was", "You takes", "You stands", "You carries", "you was", "nobody's", "()", ", ."]:
		if words.contains(mark):
			bad.append(mark)
	report.call(str(ed["masthead"]).ends_with("Gazette") and str(ed["headline"]) != "" and not (ed["lead"] as Array).is_empty() and bad.is_empty() and words == again,
		"%s: a front page in clean words, the same told twice (\"%s\"%s)" % [tag, str(ed["headline"]), "" if bad.is_empty() else "; stray: " + ", ".join(PackedStringArray(bad))])
	report.call(hashes == s.hashes and world == str(Hash.world_hash(s.world)), "%s: reading the war changed nothing in it" % tag)
	## the art lane (cloud run 1222): the engraving it runs is one of six, the one the war was, with a caption of its own
	var pl: Dictionary = ed.get("plate", {})
	var how: String = str((s.outcome() as Dictionary).get("how", ""))
	var own: String = str({"capitals": "crowns", "orders": "orders"}.get(how, ""))
	report.call(str(pl.get("id", "")) in ["storm", "held", "capital", "crowns", "orders", "walkin"] and (own == "" or str(pl["id"]) == own) and str(pl["caption"]).ends_with(".")
		and not str(pl["caption"]).contains("%") and pl == Gazette.edition(s)["plate"], "%s: a war won by %s runs the plate \"%s\": %s" % [tag, how, str(pl.get("id", "")), str(pl.get("caption", ""))])
	var facts: Dictionary = ed["facts"]
	var w: String = str(s.winner)
	var tr: int = int(facts["turn_round"])
	var ok := true
	match str(facts["turn_how"]):
		"lead":
			for h in s.history:
				var rn: int = int(h["round"])
				if rn == tr - 1:
					ok = ok and not _leads(h["score"], w)
				elif rn >= tr:
					ok = ok and _leads(h["score"], w)
		"claim":
			ok = int((s.outcome()["detail"] as Dictionary).get("since", -1)) == tr
		"never":
			for h in s.history:
				if int(h["round"]) >= 1:
					ok = ok and _leads(h["score"], w)
		"late":
			var last := 0
			var before_last := true
			for h in s.history:
				last = maxi(last, int(h["round"]))
			for h in s.history:
				if int(h["round"]) == last - 1:
					before_last = not _leads(h["score"], w)
			ok = tr == last and before_last
	report.call(ok and (w == "" or (tr >= 1 and tr <= (s.rounds_log as Array).size())), "%s: the turn is the round the scores say (round %d, %s)" % [tag, tr, str(facts["turn_how"])])
	var best := ""
	var worst := ""
	var hi := Gazette.LUCK_SAID
	var lo := -Gazette.LUCK_SAID
	for seat in s.seats:
		var lk: Dictionary = s.luck_of(str(seat["id"]))
		if int(lk["n"]) > 0 and snappedf(float(lk["swing"]), 0.1) >= hi:
			hi = snappedf(float(lk["swing"]), 0.1) + 0.0001
			best = str(seat["id"])
		if int(lk["n"]) > 0 and snappedf(float(lk["swing"]), 0.1) <= lo:
			lo = snappedf(float(lk["swing"]), 0.1) - 0.0001
			worst = str(seat["id"])
	report.call(str(facts["lucky"]) == best and str(facts["unlucky"]) == worst, "%s: Fortune's favourite and Fortune's fool are the ledger's (%s / %s)" % [tag, best if best != "" else "nobody", worst if worst != "" else "nobody"])


# ---------------------------------------------------------------- by hand

func _quarrels(report: Callable) -> void:
	var seats := ["red", "blue", "green"]
	## blue takes three of red's lands and his capital; red takes one back; green takes one of blue's, once
	var stories := [
		[1, [{"kind": "took", "by": "blue", "from": "red", "land": "a", "n": 3}, {"kind": "took", "by": "green", "from": "blue", "land": "x", "n": 2}]],
		[2, [{"kind": "walkin", "by": "blue", "from": "red", "land": "b", "n": 1}, {"kind": "took", "by": "red", "from": "blue", "land": "a", "n": 2}]],
		[3, [{"kind": "took", "by": "blue", "from": "red", "land": "c", "n": 4}, {"kind": "capital", "by": "blue", "from": "red", "land": "c"}]],
	]
	var q: Dictionary = Gazette.quarrel(stories, seats)
	report.call(str(q.get("a", "")) == "blue" and str(q.get("b", "")) == "red" and int(q["ab"]["lands"]) == 3 and int(q["ab"]["walkins"]) == 1 and q["ab"]["capital"] == ["c", 3] and int(q["ba"]["lands"]) == 1,
		"the quarrel: the pair who hurt each other most, the one who did more of it first (blue on red: 3 lands, a walk-in among them, the capital in round 3; red took 1 back)")
	var cooled: Dictionary = Gazette.quarrel([[1, stories[2][1]], [2, []], [3, []], [4, []], [5, []], [6, []], [7, []], [8, [{"kind": "took", "by": "green", "from": "blue", "land": "x", "n": 2}]]], seats)
	report.call(str(cooled.get("a", "")) == "blue" and str(cooled.get("b", "")) == "red", "the paper remembers all of it: a capital taken in round 1 outweighs a land taken in round 8")
	report.call(Gazette.quarrel([[1, [{"kind": "took", "by": "green", "from": "blue", "land": "x", "n": 2}]]], seats).is_empty(), "one land, taken once, is not a quarrel")
	report.call(Gazette.quarrel([[1, [{"kind": "took", "by": "green", "from": "neutral", "land": "x", "n": 2}, {"kind": "took", "by": "green", "from": "neutral", "land": "y", "n": 2}, {"kind": "took", "by": "green", "from": "neutral", "land": "z", "n": 2}]]], seats).is_empty(),
		"lands taken from the neutral garrison are nobody's quarrel")


class _War extends Node:
	var winner := ""
	var history: Array = []
	var early := false

	func standings() -> Array:
		return []


func _turns(report: Callable) -> void:
	var w := _War.new()
	w.winner = "red"
	## red trails through round 2, leads from round 3
	for row in [[0, 3, 3], [1, 3, 5], [2, 5, 5], [3, 7, 5], [4, 8, 6]]:
		w.history.append({"round": row[0], "score": {"red": row[1], "blue": row[2]}})
	var t: Dictionary = Gazette.turning_point(w, [])
	report.call(str(t["how"]) == "lead" and int(t["round"]) == 3 and str(t["from"]) == "blue", "the turn: level after round 2, ahead alone from round 3, so round 3, from blue (%s, round %d)" % [str(t["how"]), int(t["round"])])
	w.history.clear()
	for row in [[0, 3, 3], [1, 5, 3], [2, 6, 5], [3, 10, 5]]:
		w.history.append({"round": row[0], "score": {"red": row[1], "blue": row[2]}})
	t = Gazette.turning_point(w, [])
	report.call(str(t["how"]) == "never" and int(t["round"]) == 3, "never headed after the first count: the round told is the one the lead grew most (%s, round %d)" % [str(t["how"]), int(t["round"])])
	w.history.clear()
	for row in [[0, 3, 3], [1, 3, 5], [2, 4, 6], [3, 7, 6]]:
		w.history.append({"round": row[0], "score": {"red": row[1], "blue": row[2]}})
	t = Gazette.turning_point(w, [])
	report.call(str(t["how"]) == "lead" and int(t["round"]) == 3, "behind until the last round and ahead after it: the last round is the turn (%s, round %d)" % [str(t["how"]), int(t["round"])])
	w.history.clear()
	for row in [[0, 3, 3], [1, 3, 5], [2, 4, 6], [3, 6, 6]]:
		w.history.append({"round": row[0], "score": {"red": row[1], "blue": row[2]}})
	t = Gazette.turning_point(w, [])
	report.call(str(t["how"]) == "late" and int(t["round"]) == 3, "level on points at the end (won on the regions): told as taken at the close (%s, round %d)" % [str(t["how"]), int(t["round"])])
	w.free()


# ---------------------------------------------------------------- the crown and the claim (crown_moments.gd)

class _Table extends Node:
	var names := {"red": "You", "blue": "Captain Oren", "green": "Governor Quill"}
	var lands := {"a": "Highford", "b": "Briargate", "c": "Keep"}
	var map: Types.MapDef = Types.MapDef.new()

	func name_of(pid: String) -> String:
		return str(names.get(pid, pid))

	func hex_name(t: String) -> String:
		return str(lands.get(t, t))

	func is_human(pid: String) -> bool:
		return pid == "red"

	var history: Array = []
	var winner := ""

	func seat(pid: String) -> Dictionary:
		return {"id": pid, "name": names[pid]} if names.has(pid) else {}

	func conquest() -> bool:
		return false

	func rounds_total() -> int:
		return 8


func _crowns(report: Callable) -> void:
	var t := _Table.new()
	var w := Types.World.new()
	for pid in ["red", "blue", "green"]:
		w.players[pid] = Types.PlayerState.new()
	(w.players["red"] as Types.PlayerState).capital = "a"
	(w.players["blue"] as Types.PlayerState).capital = "b"
	(w.players["green"] as Types.PlayerState).capital = "c"
	w.set_hex("a", "red", 5)
	w.set_hex("b", "red", 3)
	w.set_hex("c", "green", 4)
	w.set_hex("d", "blue", 2)
	report.call(CrownMoments.capital_of(w, "b") == "blue" and CrownMoments.capital_of(w, "d") == "" and CrownMoments.capital_of(null, "b") == "",
		"a capital is its founder's wherever it stands, and a plain land nobody's")
	var v: String = CrownMoments.verdict(t, "red", "b", "blue")
	var v2: String = CrownMoments.verdict(t, "blue", "a", "red")
	var v3: String = CrownMoments.verdict(t, "red", "a", "red")
	report.call(v == "You take Briargate, Captain Oren's capital" and v2 == "Captain Oren takes Highford, your capital" and v3 == "You take back Highford, your own capital",
		"the battlefield's verdict names the capital it took (\"%s\"; \"%s\"; \"%s\")" % [v, v2, v3])
	report.call(CrownMoments.crowns_of(w, "red") == ["a", "b"] and CrownMoments.crowns_of(w, "green") == ["c"] and CrownMoments.crowns_of(w, "blue").is_empty(), "the crowns a commander holds, his own first")
	var cb: Dictionary = CrownMoments.claim_beat(t, {"kind": Types.EVENT_CLAIMED, "how": "capitals", "playerId": "red", "held": 2, "need": 2}, w, 9)
	report.call(str(cb["caption"]) == "You claim the war!" and str(cb["sub"]) == "You hold 2 of the 3 crowns. Hold them through the next round and the war is won." and cb["focus"] == ["a", "b"] and float(cb["delay"]) >= 3.0 and int(cb["upto"]) == 9 and str(cb["claim"]) == "red",
		"our claim's beat: who, what he holds, what happens next, both crowns in sight (\"%s\" / \"%s\")" % [str(cb["caption"]), str(cb["sub"])])
	w.set_hex("a", "green", 5)
	w.set_hex("b", "green", 3)
	var rb: Dictionary = CrownMoments.claim_beat(t, {"kind": Types.EVENT_CLAIMED, "how": "capitals", "playerId": "green", "held": 3, "need": 2}, w, 4)
	report.call(str(rb["caption"]) == "Governor Quill claims the war!" and str(rb["sub"]) == "Governor Quill holds 3 of the 3 crowns. Take one back next round, or the war is over.",
		"a rival's claim says what must be done about it (\"%s\")" % str(rb["sub"]))
	var ob: Dictionary = CrownMoments.claim_beat(t, {"kind": Types.EVENT_CLAIMED, "how": "orders", "playerId": "green"}, w, 4, "hold all of Midsea")
	report.call(str(ob["sub"]) == "Governor Quill's sealed orders are done: hold all of Midsea. Break them next round, or the war is over." and (ob["focus"] as Array).is_empty(),
		"sealed orders done: the order is read out (\"%s\")" % str(ob["sub"]))
	var bb: Dictionary = CrownMoments.broken_beat(t, {"kind": Types.EVENT_CLAIM_BROKEN, "playerId": "green"}, "red", 7)
	var bb2: Dictionary = CrownMoments.broken_beat(t, {"kind": Types.EVENT_CLAIM_BROKEN, "playerId": "red"}, "", 7)
	report.call(str(bb["caption"]) == "Governor Quill's claim is broken!" and str(bb["sub"]) == "You broke it. The war goes on." and str(bb2["caption"]) == "Your claim is broken!" and str(bb2["sub"]) == "The war goes on.",
		"a claim broken: whose, and who broke it (\"%s\" / \"%s\"; \"%s\")" % [str(bb["caption"]), str(bb["sub"]), str(bb2["caption"])])
	var rows := [{"id": "blue", "score": 7}, {"id": "red", "score": 4}, {"id": "green", "score": 2}]
	var first: Array = CrownMoments.winner_first(rows, "red")
	report.call(str(first[0]["id"]) == "red" and str(first[1]["id"]) == "blue" and str(first[2]["id"]) == "green" and CrownMoments.winner_first(rows, "") == rows and CrownMoments.winner_first(rows, "blue") == rows,
		"the ending's table: the winner at its head, the rest as the points have them; a war nobody won, as it was")
	t.free()


# ---------------------------------------------------------------- the herald and the lead (round_beats.gd)

func _round_beats(report: Callable) -> void:
	var t := _Table.new()
	var fight := {"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "green", "attackerSize": 17, "defenderSize": 16, "from": "a", "to": "c"}
	var h: Dictionary = RoundBeats.herald(t, fight, null, 6)
	report.call(str(h.get("caption", "")) == "A great battle at Keep" and str(h.get("sub", "")).begins_with("17 of your men against 16 of Governor Quill's. ") and str(h["sub"]).ends_with("% to take it.") and h["focus"] == ["a", "c"] and int(h["upto"]) == 6 and float(h["delay"]) >= 2.0,
		"a great battle is heralded: the men on each side and the odds, both lands in sight (\"%s\" / \"%s\")" % [str(h.get("caption", "")), str(h.get("sub", ""))])
	var small := fight.duplicate()
	small["attackerSize"] = 20
	small["defenderSize"] = 4
	var skirmish := fight.duplicate()
	skirmish["attackerSize"] = 3
	skirmish["defenderSize"] = 2
	report.call(RoundBeats.herald(t, small, null, 6).is_empty() and RoundBeats.herald(t, skirmish, null, 6).is_empty() and RoundBeats.herald(t, {"kind": Types.EVENT_CLASH}, null, 6).is_empty(),
		"twenty against four is a mop-up and three against two a skirmish: neither is heralded, nor is a border clash")
	var w := Types.World.new()
	w.players["green"] = Types.PlayerState.new()
	(w.players["green"] as Types.PlayerState).capital = "c"
	report.call(RoundBeats.capital_at_stake(w, "c", "green", 3) and not RoundBeats.capital_at_stake(w, "c", "green", 2) and not RoundBeats.capital_at_stake(w, "a", "green", 9) and not RoundBeats.capital_at_stake(w, "c", "neutral", 9),
		"a capital is at stake when its own commander stands in it three strong or more")
	t.history = [{"round": 0, "score": {"red": 3, "blue": 3, "green": 3}}, {"round": 1, "score": {"red": 4, "blue": 6, "green": 3}}, {"round": 2, "score": {"red": 8, "blue": 6, "green": 3}}]
	var lb: Dictionary = RoundBeats.lead_beat(t, 2, 30)
	report.call(str(lb.get("caption", "")) == "You take the lead" and str(lb.get("sub", "")) == "Captain Oren led until now. 8 points to 6." and str(lb["lead"]) == "red" and int(lb["upto"]) == 30,
		"a new leader on points closes the round on the map (\"%s\" / \"%s\")" % [str(lb.get("caption", "")), str(lb.get("sub", ""))])
	## v2.11 (B-031): the one who led has fallen to third: the count is the second's, and says whose
	t.history = [{"round": 1, "score": {"red": 4, "blue": 6, "green": 3}}, {"round": 2, "score": {"red": 12, "blue": 5, "green": 7}}]
	var third: String = str(RoundBeats.lead_beat(t, 2, 30).get("sub", ""))
	report.call(third == "Captain Oren led until now. 12 points to Governor Quill's 7.", "B-031: the count beside a fallen leader names whose it is (\"%s\")" % third)
	t.history = [{"round": 0, "score": {"red": 3, "blue": 3, "green": 3}}, {"round": 1, "score": {"red": 4, "blue": 6, "green": 3}}, {"round": 2, "score": {"red": 8, "blue": 6, "green": 3}}]
	report.call(RoundBeats.lead_beat(t, 3, 30).is_empty(), "...but not while the round's count is still to be made (a report waiting on a battle's call)")
	t.history.append({"round": 3, "score": {"red": 9, "blue": 7, "green": 3}})
	report.call(RoundBeats.lead_beat(t, 3, 30).is_empty(), "...nor when the leader is who it was")
	t.winner = "red"
	t.history.append({"round": 4, "score": {"red": 9, "blue": 12, "green": 3}})
	report.call(RoundBeats.lead_beat(t, 4, 30).is_empty(), "...nor when the war is over: the final count says it")
	t.free()
