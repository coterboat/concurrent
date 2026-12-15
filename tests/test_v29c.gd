## v2.9.1, round 9: a second-evening player's full war on cd2284b (kept: wars/20261210T051608-1796880634.json).
## The words and the stops, with no screen (the pictures are probe v29b's):
##   A  round 4: the advisor's plan "Attack Wold with 10 from Cairn and Moor and Shoal" emptied Cairn with no word, no
##      ring and no stop, and Quill walked in. His plan says it ("It leaves Cairn with …"), and the seal's walk-in
##      stop judges his sheet as it judges the player's own
##   B  a traded set whose recruits cannot all stand: the plan's card says how many would go home; the advisor keeps
##      the cards unless it is the last round; the seal asks; the report says what was placed and what went home
##   C  round 6: "We will have 4 there" while Shoal's token read 2 and a shield of 2; and the report never added up his
##      men. The advisor says a land's men as the token draws them, and the report gives a line per land of his that
##      changed: before, recruits, marched out, fell, now
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const BoardFacts := preload("res://game/core/board_facts.gd")
const Counsel := preload("res://game/core/counsel.gd")
const SealWarning := preload("res://game/ui/seal_said.gd") ## v2.9.2: the stops' finding and words, not the stops (they name Audio)
const SealRecruits := preload("res://game/ui/seal_said.gd")
const Recap := preload("res://game/ui/recap.gd")
const Resolve := preload("res://engine/resolve.gd")

const WAR := "res://wars/20261210T051608-1796880634.json"

var _save_was := ""


func run(report: Callable, tree: SceneTree = null) -> void:
	if tree == null:
		return
	_save_was = Session.SAVE_PATH
	Session.SAVE_PATH = "user://test_v29c_save_%d.json" % OS.get_process_id()
	_round4(report, tree)
	_cards(report, tree)
	_men(report, tree)
	Session.SAVE_PATH = _save_was


func _at_round(tree: SceneTree, rounds_played: int) -> Node:
	## the kept war, replayed through its first `rounds_played` rounds, at the next round's orders
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(WAR))
	d["sheets"] = (d["sheets"] as Array).slice(0, rounds_played)
	d["maneuvers"] = (d["maneuvers"] as Array).slice(0, rounds_played)
	d["hashes"] = (d["hashes"] as Array).slice(0, rounds_played)
	d["winner"] = ""
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.load_save()
	return s


func _human(s: Node) -> String:
	for seat in s.seats:
		if str(seat.get("kind", "")) == "human":
			return str(seat["id"])
	return ""


# ---------------------------------------------------------------- A: round 4, Cairn

func _round4(report: Callable, tree: SceneTree) -> void:
	var s: Node = _at_round(tree, 3)
	var me: String = _human(s)
	report.call(s.world.round == 4 and s.phase == Session.Phase.PLANNING and s.planner == me,
		"A: the kept war replays to round 4's orders, %s's to write (round %d, phase %d)" % [me, s.world.round, s.phase])
	var d: Types.Sheet = Counsel.draft(s)
	var into_wold := 0
	var froms: Array = []
	for raw in d.packets:
		var p: Types.Packet = raw
		if p.to_id == "wold":
			into_wold += p.strength
			froms.append(p.from_id)
	report.call(into_wold == 10 and froms.has("cairn"), "A: the advisor's round-4 plan is the one the player took: Wold with %d from %s" % [into_wold, ", ".join(PackedStringArray(froms))])
	var lines: Array = Counsel.explain(s, d)
	var says: Array = lines.filter(func(l): return str(l[1]).begins_with("It leaves Cairn"))
	report.call(says.size() == 1 and str(says[0][1]).contains("Quill") and str(says[0][1]).contains("could bring up to"),
		"A: his plan says what it leaves: \"%s\"" % (str(says[0][1]) if not says.is_empty() else "nothing; " + str(lines.map(func(l): return l[1]))))
	var open: Array = Counsel.left_open(s, d)
	report.call(open.any(func(o): return str(o["land"]) == "cairn"), "A: ...and Cairn is among the lands his plan's map rings (%s)" % str(open.map(func(o): return o["land"])))
	## the player takes it, and seals: the stop judges the sheet whoever wrote it
	Counsel.adopt(s, d)
	var found: Array = SealWarning.found(s)
	var said := {}
	var fresh: Array = SealWarning.to_say(s, found, said)
	report.call(fresh.any(func(o): return str(o["land"]) == "cairn"),
		"A: the advisor's own sheet goes through the seal's walk-in stop, and it stops for Cairn (%s)" % str(fresh.map(func(o): return o["land"])))
	s.clear_save()
	s.queue_free()


# ---------------------------------------------------------------- B: the cards that buy men who cannot stand

func _cards(report: Callable, tree: SceneTree) -> void:
	## round 8 of the kept war (the last): the plan traded a set for 15 and 9 went home
	var s: Node = _at_round(tree, 7)
	var me: String = _human(s)
	report.call(s.world.round == 8 and s.planner == me and s.is_last_round(), "B: the kept war at its last round's orders (round %d)" % s.world.round)
	var d: Types.Sheet = Counsel.draft(s)
	var g: Dictionary = Counsel.trade_fit(s, d)
	var line: String = ""
	for l in Counsel.explain(s, d):
		if str(l[0]) == "coins":
			line = str(l[1])
	## (the war's own numbers, stated: a probe must not read its expectation out of what it tests. Round 8: a set
	## worth 15, room for 6 of it; round 5: a set worth 8, room for 3)
	report.call(not d.cash_set.is_empty() and int(g.get("trade", 0)) == 15 and int(g.get("home", 0)) == 9
		and line.contains("6 of them fit") and line.contains("9 would go home") and line.contains("last round"),
		"B: the last round's plan still trades (the cards are worth nothing after it) and says 6 of the 15 fit, 9 go home: \"%s\"" % line)
	## a round that isn't the last: the same war's round 5, where the plan traded for 8 and 5 went home
	var s5: Node = _at_round(tree, 4)
	var d5: Types.Sheet = Counsel.draft(s5)
	var placed := 0
	for k in d5.placements.keys():
		placed += int(d5.placements[k])
	var traded5 := Types.Sheet.from_dict(d5.to_dict())
	traded5.cash_set = s5.best_set()
	var g5: Dictionary = Counsel.trade_fit(s5, traded5)
	report.call(int(g5.get("trade", 0)) == 8 and int(g5.get("home", 0)) == 5,
		"B: round 5's set would buy 8 and 5 of them would go home (%s)" % str(g5))
	report.call(s5.world.round == 5 and d5.cash_set.is_empty(),
		"B: round 5's plan keeps the cards when the set's men would go home (trade %s, %d placed)" % [str(d5.cash_set), placed])
	## the player trades anyway: the seal asks, once
	s5.toggle_cash()
	var gh: Dictionary = SealRecruits.going_home(s5)
	if not s5.sheet().cash_set.is_empty() and s5.no_room() > 0:
		var w: String = SealRecruits.words(s5, gh)
		report.call(int(gh["home"]) == s5.no_room() and w.contains("%d of them have no room" % int(gh["home"])) and w.contains("Keep the cards"),
			"B: a set traded whose men can't all stand: the seal asks (\"%s\")" % w)
	else:
		report.call(gh.is_empty(), "B: a set that fits: the seal has nothing to ask")
	s5.set_cash(PackedStringArray())
	report.call(SealRecruits.going_home(s5).is_empty(), "B: no set traded: the seal asks nothing about recruits (v2.3: lone lands' men go home without a question)")
	s5.clear_save()
	s5.queue_free()
	s.clear_save()
	s.queue_free()
	## the report: what was placed and what went home (the last round's own sheets, resolved on its world)
	var s8: Node = _at_round(tree, 7)
	var d8: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(WAR))
	var sheets: Array = []
	for raw in (d8["sheets"] as Array)[7]:
		sheets.append(Types.Sheet.from_dict(raw))
	s8.pre_world = s8.world.clone()
	var res: Dictionary = Resolve.resolve_round(s8.world.clone(), s8.map, sheets, s8.match_seed)
	var ev: Array = res["events"]
	var cashed: Array = ev.filter(func(e): return str(e.get("kind", "")) == Types.EVENT_SET_CASHED and str(e.get("playerId", "")) == me)
	var said: String = Recap.cashed_said(s8, cashed[0], ev) if not cashed.is_empty() else ""
	report.call(not cashed.is_empty() and said.contains("15 of 24 recruits placed") and said.contains("9 went home"),
		"B: the report's trade line says what was placed and what went home (\"%s\")" % said)
	s8.clear_save()
	s8.queue_free()


# ---------------------------------------------------------------- C: his men, as the token says them, land by land

func _men(report: Callable, tree: SceneTree) -> void:
	var s: Node = _at_round(tree, 5)
	var me: String = _human(s)
	## the token's words: who can march, then the shield
	var t := Types.TerritoryState.new()
	t.owner = me
	t.armies = 2
	t.garrison = 2
	var t1 := Types.TerritoryState.new()
	t1.owner = me
	t1.armies = 1
	report.call(Counsel.held_said(t) == "2 and 2 dug in" and Counsel.held_said(t1) == "the 1 who stays",
		"C: a land's men said as the token draws them (\"%s\", \"%s\")" % [Counsel.held_said(t), Counsel.held_said(t1)])
	var threat: Array = Counsel.advice(s).filter(func(it): return str(it["key"]).begins_with("threat_"))
	var bad: Array = threat.filter(func(it): return not (str(it["text"]).contains(" dug in there") or str(it["text"]).contains(" who stays there") or not str(it["text"]).contains("We will have")))
	report.call(bad.is_empty(), "C: the advisor's threat lines say the shield apart (%s)" % str(threat.map(func(it): return it["text"])))
	## round 6 resolved as it was played: Oren took Shoal
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(WAR))
	var sheets: Array = []
	for raw in (d["sheets"] as Array)[5]:
		sheets.append(Types.Sheet.from_dict(raw))
	var before: Types.World = s.world.clone()
	var res: Dictionary = Resolve.resolve_round(s.world.clone(), s.map, sheets, s.match_seed)
	var after: Types.World = res["world"]
	var lines: Array = Recap.men_said(s, before, after, res["events"], me)
	var shoal: Array = lines.filter(func(l): return str(l).begins_with("Shoal:"))
	report.call(shoal.size() == 1 and str(shoal[0]).contains("lost to") and str(shoal[0]).contains("fell"),
		"C: the report says what became of Shoal's men (%s)" % str(shoal))
	## every line adds up: before + recruits + taken + came back - marched out - fell (+ joined) = now
	var sums_ok := true
	for l in lines:
		var txt: String = str(l)
		var n := 0
		var parts: PackedStringArray = txt.split(": ", false)
		var terms: PackedStringArray = parts[1].split(", ")
		for term in terms:
			var m := RegEx.create_from_string("(\\d+)").search(term)
			if m == null:
				continue
			var v: int = int(m.get_string(1))
			if term.contains("marched out") or term.contains("fell"):
				n -= v
			else:
				n += v
		var now_m := RegEx.create_from_string("now (\\d+)").search(parts[2] if parts.size() > 2 else "")
		var now: int = int(now_m.get_string(1)) if now_m != null else 0
		if n != now:
			sums_ok = false
	report.call(not lines.is_empty() and sums_ok, "C: every land's line adds up to what stands there now (%s)" % " | ".join(PackedStringArray(lines.map(func(l): return str(l)))))
	s.clear_save()
	s.queue_free()
