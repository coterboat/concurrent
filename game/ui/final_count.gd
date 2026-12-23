## v2.10 the final count. Three fresh players in a row (cloud run 12-17): "THE FINAL RECKONING was a garrison ledger
## with the table 'Captain Oren 7 / You 4' and a button 'See who won'"; "'See who won' sits under a table already
## reading 7–2". The war's last report gave the result away in a table and then offered to reveal it.
##
## On the final reckoning the table is counted out instead: every commander stands at the score he took into the
## last round, in the order they stood then, and they are counted up one at a time from the foot of the table,
## the war's winner kept for last, a drum tap a point; then the verdict is written under it in the war's own
## sentence (Chronicle.how_said) and the winner's row is lit. The button says
## what it does ("The war is over"), and a click while the count runs brings it to its end.
## With films set to Still paintings (Settings "motion" off) the count is simply made: final numbers, the verdict.
## It takes its seconds by the clock, however slowly the frames come. Picture and words only: the scores are the
## session's (standings(), history), and nothing here changes one.
extends VBoxContainer

const Style := preload("res://game/core/style.gd")
const Chronicle := preload("res://game/ui/chronicle.gd")
const ObjectiveFacts := preload("res://game/ui/objective_facts.gd")
const CrownMoments := preload("res://game/ui/crown_moments.gd")

const OPEN := 0.7 ## seconds before the first commander is counted
const EACH := 0.9 ## seconds a commander's count takes
const GAP := 0.25 ## ...and between two of them
const HELD := 0.7 ## the held beat before the winner's
const VERDICT := 0.5 ## ...and after it, before the verdict is written

var session: Node
var still := false
var settled := false
var rows: Array = [] ## {"id", "from", "to", "score": Label, "name": Label, "change": Label, "at": seconds it starts, "done": bool}
var verdict: Label
var counted: Array = [] ## the order the commanders were counted in (pids), as it happened
var _t0 := -1
var _turn: Array = [] ## the rows' indices in the order they are counted
var _plate: PanelContainer


static func button_words(s: Node) -> String:
	return "The war is over"


func _ready() -> void:
	add_theme_constant_override("separation", 8)
	var s: Node = session
	var st: Node = get_tree().root.get_node_or_null("Settings")
	if st != null and str((st.get("data") as Dictionary).get("motion", "all")) == "off":
		still = true
	var head := Style.label("The count", 20, Style.GOLD, "display")
	head.name = "CountHead"
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(head)
	var g := GridContainer.new()
	g.name = "Standings"
	var cr: Array = ObjectiveFacts.crowns(s) ## v2.11: a Capital war is counted in crowns first
	g.columns = 3 if cr.is_empty() else 4 ## (no lands, no armies: a point is a land, and the table would give the count away as it opened)
	g.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	g.add_theme_constant_override("h_separation", 40)
	g.add_theme_constant_override("v_separation", 4)
	var prev: Dictionary = s.history[s.history.size() - 2]["score"] if s.history.size() >= 2 else {}
	for h in ["Commander", "Score", "This round"] if cr.is_empty() else ["Commander", "Crowns", "Score", "This round"]:
		g.add_child(Style.label(h, 16, Style.GOLD, "bold"))
	## the rows stand in the order the commanders went into the last round (so the table's order gives nothing
	## away), the session's own order between equals
	var order: Array = s.standings().duplicate()
	var place := {}
	for i in order.size():
		place[str(order[i]["id"])] = i
	order.sort_custom(func(a, b):
		var pa: int = int(prev.get(str(a["id"]), a["score"]))
		var pb: int = int(prev.get(str(b["id"]), b["score"]))
		return pa > pb if pa != pb else int(place[str(a["id"])]) < int(place[str(b["id"])]))
	for r in order:
		var pid: String = str(r["id"])
		var col: Color = Style.seat_color(pid).lightened(0.35) if r["alive"] else Style.MUTED
		var nm := Style.label(str(r["name"]) + ("" if r["alive"] else "  (out)"), 20, col, "bold")
		nm.name = "Name_" + pid
		g.add_child(nm)
		var crn: Label = null
		if not cr.is_empty():
			crn = Style.label("%d" % ObjectiveFacts.held(cr, pid).size(), 24, Style.GOLD, "display")
			crn.name = "Crowns_" + pid
			g.add_child(crn)
		var from: int = int(prev.get(pid, r["score"]))
		var sc := Style.label(str(from), 24, Style.CREAM, "display")
		sc.name = "Score_" + pid
		sc.custom_minimum_size = Vector2(44, 0)
		g.add_child(sc)
		var ch := Style.label(" ", 18, Style.MUTED, "bold")
		ch.name = "Change_" + pid
		ch.custom_minimum_size = Vector2(40, 0)
		g.add_child(ch)
		rows.append({"id": pid, "from": from, "to": int(r["score"]), "score": sc, "name": nm, "change": ch, "crowns": crn, "at": 0.0, "done": false})
	add_child(g)
	_plate = PanelContainer.new()
	_plate.name = "VerdictPlate"
	_plate.add_theme_stylebox_override("panel", Style.flat(Color(Style.INK, 0.0), Color(Style.GOLD, 0.0), 1, 6, 8))
	verdict = Style.label(Chronicle.how_said(s), 21, Style.GOLD, "bold")
	verdict.name = "Verdict"
	verdict.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	verdict.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	verdict.custom_minimum_size = Vector2(560, 0)
	verdict.modulate.a = 0.0
	_plate.add_child(verdict)
	add_child(_plate)
	## the order of the count: from the foot of the table up, the war's winner kept for last, after a held beat
	var turn: Array = []
	for i in range(rows.size() - 1, -1, -1):
		if str(rows[i]["id"]) != str(s.winner):
			turn.append(i)
	for i in rows.size():
		if str(rows[i]["id"]) == str(s.winner):
			turn.append(i)
	var t := OPEN
	for k in turn.size():
		if k == turn.size() - 1 and turn.size() > 1:
			t += HELD
		rows[turn[k]]["at"] = t
		t += EACH + GAP
	_turn = turn
	if still:
		finish()
	else:
		_t0 = Time.get_ticks_msec()
		set_process(true)


func length() -> float:
	## the whole count, in seconds
	return (float(rows[_turn[-1]]["at"]) if not _turn.is_empty() else 0.0) + EACH + VERDICT


func _process(_d: float) -> void:
	if settled or _t0 < 0:
		return
	var t: float = float(Time.get_ticks_msec() - _t0) / 1000.0
	for r in rows:
		if bool(r["done"]):
			continue
		var k: float = (t - float(r["at"])) / EACH
		if k < 0.0:
			continue
		var now: int = int(round(lerpf(float(r["from"]), float(r["to"]), clampf(k, 0.0, 1.0))))
		var lab: Label = r["score"]
		if lab.text != str(now):
			lab.text = str(now)
			_sfx("drum_tap", -8.0)
		if not counted.has(str(r["id"])):
			counted.append(str(r["id"]))
			if str(r["id"]) == str(session.winner) and rows.size() > 1:
				_sfx("count_roll", -6.0)
		if k >= 1.0:
			_land(r)
	if t >= length():
		_say_verdict()


func _land(r: Dictionary) -> void:
	r["done"] = true
	(r["score"] as Label).text = str(int(r["to"]))
	var d: int = int(r["to"]) - int(r["from"])
	var ch: Label = r["change"]
	ch.text = ("+%d" % d) if d > 0 else (str(d) if d < 0 else "–")
	ch.add_theme_color_override("font_color", Style.GOOD if d > 0 else (Style.CRIMSON.lightened(0.3) if d < 0 else Style.MUTED))


func _say_verdict() -> void:
	if settled:
		return
	settled = true
	set_process(false)
	for i in _turn:
		var r: Dictionary = rows[i]
		if not bool(r["done"]):
			_land(r)
		if not counted.has(str(r["id"])):
			counted.append(str(r["id"]))
	## v2.11 ("I'm on 9, listed above Hask on 10"): the count told, the rows stand in its order
	var grid: GridContainer = (rows[0]["name"] as Label).get_parent() if not rows.is_empty() else null
	if grid != null:
		var at: int = grid.columns
		for st in (CrownMoments.winner_first(session.standings(), str(session.winner)) if grid.columns == 4 else session.standings()):
			for r in rows:
				if str(r["id"]) == str(st["id"]):
					for k in ["name", "crowns", "score", "change"]:
						if r[k] == null:
							continue
						grid.move_child(r[k], at)
						at += 1
	verdict.modulate.a = 1.0
	_plate.add_theme_stylebox_override("panel", Style.flat(Color(Style.INK, 0.55), Style.GOLD, 1, 6, 8))
	for r in rows:
		if str(r["id"]) == str(session.winner):
			(r["score"] as Label).add_theme_color_override("font_color", Style.GOLD)
			(r["name"] as Label).add_theme_font_size_override("font_size", 22)
	if not still:
		_sfx("banner", -4.0)


func finish() -> void:
	## the count brought to its end (a click on the button while it runs; Still paintings; a probe)
	_say_verdict()


func _sfx(name_in: String, db: float) -> void:
	var a: Node = get_tree().root.get_node_or_null("Audio") if is_inside_tree() else null
	if a != null:
		a.call("sfx", name_in, db)
