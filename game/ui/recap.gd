## After the cinema: what happened this round, who leads, what comes next.
## v2.7 (the review of Dad's first hour: "the report says who, never why", and his best moments were one
## line among five): his own lines first, his fights with how many against how many, his triumphs (a region
## won, his walk-in, a capital taken) larger and in gold, his losses in red, the turns that used to pass in
## silence told, and the round's best quip quoted at the foot.
extends Control

const Style := preload("res://game/core/style.gd")
const Types := preload("res://engine/types.gd")
const Moments := preload("res://game/ui/moments.gd")
const Banter := preload("res://game/core/banter.gd")
const Session := preload("res://game/core/session.gd")
const Victory := preload("res://engine/victory.gd")

signal continue_pressed

var session: Node
var _panel: PanelContainer
var _box: VBoxContainer
var _since := 0 ## v2.7: when this round's report began (the quote is of a line said after it)

## The report's order: his triumphs, the lead changing hands, the rest of his round, the others' moments,
## the others' fights
const TRIUMPH := 0
const LEAD := 1
const HIS := 2
const MOMENT := 3
const OTHERS := 4
const MOST := 11 ## lines shown before "…and N more"


static func lead_said(to_name: String, from_name: String) -> String:
	## "Varek takes the lead from you." / "You take the lead from Varek." (B-012: the seat called You)
	if from_name == "":
		return "%s the lead." % Style.says(to_name, "takes")
	return "%s the lead from %s." % [Style.says(to_name, "takes"), Style.who(from_name)]


static func defeat_title(fell: Array) -> String:
	## "You have been defeated", "Dad has been defeated", "Dad and Mum have been defeated" (B-010)
	if fell.size() == 1:
		return "%s been defeated" % Style.says(str(fell[0]), "has")
	return "%s have been defeated" % " and ".join(fell)


static func moments_said(s: Node) -> Array:
	## v2.7: the round's moments that the events alone don't name, as lines of the report
	## ([icon, text, colour, a commander at the table's, his triumph]): a region whole under one flag, a
	## hold on one broken, a last stand
	var out: Array = []
	if s.winner != "" or s.pre_world == null:
		return out
	var map = s.map
	for rw in Moments.regions_won(s.pre_world, s.world, map):
		var r: String = str(rw["region"])
		var pid: String = str(rw["pid"])
		var ours: bool = s.is_human(pid)
		out.append(["flag", "%s all of %s%s +%d recruits every round." % [Style.says(s.name_of(pid), "holds"), str(map.region_names.get(r, r)), "!" if ours else ":", int(map.region_bonus.get(r, 0))],
			Style.GOLD if ours else Style.seat_color(pid).lightened(0.45), ours, ours])
	for br in Moments.regions_broken(s.pre_world, s.world, map):
		if not Moments._real(str(br["by"])):
			continue
		var r2: String = str(br["region"])
		var lost: bool = s.is_human(str(br["pid"]))
		var broke: bool = s.is_human(str(br["by"]))
		out.append(["shield", "%s broke %s hold on %s." % [s.name_of(str(br["by"])), Style.owns(s.name_of(str(br["pid"]))), str(map.region_names.get(r2, r2))],
			Style.CRIMSON.lightened(0.35) if lost else (Style.GOOD if broke else Style.PARCH), lost or broke, false])
	for st in s.seats:
		var n: int = Moments.last_lands(s.history, str(st["id"]))
		if n > 0:
			out.append(["skull", "%s only %s left." % [Style.says(s.name_of(str(st["id"])), "has"), Style.plural(n, "land")], Style.CRIMSON.lightened(0.35), s.is_human(str(st["id"])), false])
	return out


static func order_said(o: Dictionary, s: Node) -> String:
	## v2.7: a revealed order in a few words, for the report and the banner: "The Wide Realm, to hold 14 lands"
	var map = s.map
	var what := ""
	match str(o.get("kind", "")):
		"lands":
			what = "to hold %d lands" % int(o.get("n", 0))
		"regions":
			var rs: Array = (o.get("regions", []) as Array).map(func(r): return str(map.region_names.get(str(r), str(r).capitalize())))
			if rs.is_empty():
				what = "to hold two whole regions"
			elif int(o.get("any", 0)) > 0:
				what = "to hold all of %s and one more region" % " and all of ".join(rs)
			else:
				what = "to hold all of %s" % " and all of ".join(rs)
		"break":
			what = "to take %s capital and hold it" % Style.owns(s.name_of(str(o.get("rival", ""))))
		"road":
			what = "to hold the road from %s to %s" % [s.hex_name(str(o.get("from", ""))), s.hex_name(str(o.get("to", "")))]
		"holds":
			var all: int = (o.get("lands", []) as Array).size()
			var n: int = int(o.get("n", all))
			var kind: String = "ports" if str(o.get("what", "")) == "ports" else "fortresses and passes"
			what = ("to hold every one of the %s" % kind) if n >= all else ("to hold %d of the %d %s" % [n, all, kind])
	var title: String = Victory.title(o)
	return what if title == "" else (title if what == "" else "%s, %s" % [title, what])


static func claim_said(s: Node, e: Dictionary) -> Dictionary:
	## v2.7 (rules 24): a claim to the war, made as the round ended. The round's biggest news: his own a
	## triumph, a rival's the line he must act on (it wins if it stands through the next round)
	var pid: String = str(e.get("playerId", ""))
	var nm: String = s.name_of(pid)
	var ours: bool = s.is_human(pid)
	var text := ""
	if str(e.get("how", "")) == "orders":
		var o: String = order_said(e.get("order", {}) as Dictionary, s)
		if ours:
			text = "%s orders are done: %s! The table knows them now. Hold on through the next round to win." % [Style.owns(nm, true), o]
		else:
			text = "%s orders are done, and revealed: %s. Break them next round, or it's over." % [Style.owns(nm, true), o]
	else:
		var all: int = (s.crowns().get("crowns", []) as Array).size() if s.has_method("crowns") else 0
		var held: String = ("%d of the %d crowns" % [int(e.get("held", 0)), all]) if all > 0 else Style.plural(int(e.get("held", 0)), "crown")
		if ours:
			text = "%s the war with %s! Hold them through the next round to win it." % [Style.says(nm, "claims"), held]
		else:
			text = "%s the war with %s. Take one back next round, or it's over." % [Style.says(nm, "claims"), held]
	if ours:
		return _l("crown", text, Style.GOLD, TRIUMPH, true)
	return _l("crown", text, Style.CRIMSON.lightened(0.35), LEAD, true)


static func broken_said(s: Node, e: Dictionary, facts: Array) -> Dictionary:
	## v2.7: ...and a claim broken: a rival's is relief (his own doing, a triumph), his own a loss
	var pid: String = str(e.get("playerId", ""))
	var by: String = Moments.breaker(facts, pid)
	var nm: String = s.name_of(pid)
	var text: String = ("%s broke %s claim" % [s.name_of(by), Style.owns(nm)]) if Moments._real(by) else ("%s claim is broken" % Style.owns(nm, true))
	if s.is_human(pid):
		return _l("shield", text + ".", Style.CRIMSON.lightened(0.35), LEAD, true)
	if Moments._real(by) and s.is_human(by):
		return _l("shield", text + "! The war goes on.", Style.GOLD, TRIUMPH, true)
	return _l("shield", text + ". The war goes on.", Style.GOOD, LEAD, true)


static func quote(s: Node, since_ms: int) -> Dictionary:
	## v2.7: the round's best quip, under the report: “Ha! A whole capital! With a palace!”  — Captain Oren
	var q: Dictionary = Banter.best_quip(since_ms)
	if q.is_empty() or s.seat(str(q.get("pid", ""))).is_empty():
		return {}
	var to: String = str(q.get("to", ""))
	var text: String = "“%s”  — %s%s" % [str(q["text"]), s.name_of(str(q["pid"])), (", to " + to) if to != "" else ""]
	return {"icon": "scroll", "text": text, "color": Style.seat_color(str(q["pid"])).lightened(0.5), "rank": OTHERS, "big": false, "quote": true}


static func _l(icon: String, text: String, color: Color, rank: int, big: bool = false) -> Dictionary:
	return {"icon": icon, "text": text, "color": color, "rank": rank, "big": big}


static func ordered(lines: Array) -> Array:
	## by rank, keeping the round's own order within one (a stable sort)
	for i in lines.size():
		lines[i]["i"] = i
	lines.sort_custom(func(a, b): return int(a["rank"]) < int(b["rank"]) or (int(a["rank"]) == int(b["rank"]) and int(a["i"]) < int(b["i"])))
	return lines


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.02, 0.04, 0.55)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(center)
	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", Style.panel_box(24))
	_panel.custom_minimum_size = Vector2(760, 0)
	center.add_child(_panel)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 10)
	_panel.add_child(_box)
	Banter.quips.clear() ## a new war's table
	if session != null and session.has_signal("phase_changed"):
		session.phase_changed.connect(func(ph: int):
			if ph == Session.Phase.CINEMA:
				_since = Time.get_ticks_msec())


func lines_of_round() -> Array:
	## every line of this round's report, in its order (the quote not among them)
	var s = session
	var lines: Array = _lines(s.events)
	## v1.13: the moments: a capital won back, a new leader
	for rt in Moments.retaken(s.events, s.capital_log):
		var back: bool = s.is_human(str(rt["pid"]))
		lines.append(_l("crown", "%s won back %s, the capital lost in round %d." % [s.name_of(str(rt["pid"])), s.hex_name(str(rt["land"])), int(rt["round"])], Style.GOLD, TRIUMPH if back else MOMENT, back))
	## v2.7: and the turns the report used to pass over: a region won or broken, a commander's last lands
	for m in moments_said(s):
		lines.append(_l(str(m[0]), str(m[1]), m[2], (TRIUMPH if bool(m[4]) else HIS) if bool(m[3]) else MOMENT, bool(m[4])))
	var lc: Dictionary = Moments.lead_change(s.history)
	if not lc.is_empty() and s.winner == "":
		var from: String = str(lc.get("from", ""))
		var lead: String = lead_said(s.name_of(str(lc["to"])), s.name_of(from) if from != "" else "")
		if Moments.comeback(s.history, 0 if s.conquest() else s.rounds_total()) == str(lc["to"]):
			lead += " Last at the halfway mark, first now." ## v2.7: the comeback
		lines.append(_l("crown", lead, Style.seat_color(str(lc["to"])).lightened(0.45), LEAD))
	return ordered(lines)


func show_round() -> void:
	for c in _box.get_children():
		c.queue_free()
	var s = session
	var n: int = s.world.round - 1
	var title := "Round %d report" % n
	if s.winner != "":
		title = "The final reckoning"
	_box.add_child(_center(Style.label(title, 34, Style.CREAM, "display")))
	var lines: Array = lines_of_round()
	if lines.is_empty():
		lines.append(_l("scroll", "A quiet round. Nobody lost an inch.", Style.MUTED, OTHERS))
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 4)
	for l in lines.slice(0, MOST):
		list.add_child(_line(l))
	if lines.size() > MOST:
		list.add_child(Style.label("…and %d more." % (lines.size() - MOST), 16, Style.MUTED, "italic"))
	var q: Dictionary = quote(s, _since)
	if not q.is_empty():
		list.add_child(_line(q))
	_box.add_child(list)
	_box.add_child(HSeparator.new())
	_box.add_child(_standings())
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	var label := "See who won" if s.winner != "" else ("Begin the final round" if s.world.round == s.rounds_total() and not s.conquest() else "Next round")
	var b := Style.button(label + "  ▶", func(): continue_pressed.emit(), 320, 24)
	b.custom_minimum_size = Vector2(320, 60)
	foot.add_child(b)
	_box.add_child(foot)
	visible = true
	_panel.modulate.a = 0.0
	create_tween().tween_property(_panel, "modulate:a", 1.0, 0.25)


func _center(c: Control) -> Control:
	var h := HBoxContainer.new()
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(c)
	return h


func _line(l: Dictionary) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var big: bool = bool(l.get("big", false))
	var ic := TextureRect.new()
	ic.texture = Style.icon(str(l["icon"]))
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.custom_minimum_size = Vector2(30, 30) if big else Vector2(26, 26)
	h.add_child(ic)
	## v2.7: his triumphs stand out; a quip reads as a quote
	var lab := Style.label(str(l["text"]), 21 if big else 19, l["color"], "bold" if big else ("italic" if bool(l.get("quote", false)) else "body"))
	lab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(lab)
	return h


func _lines(evs: Array) -> Array:
	## The round's events as lines of the report. A fight a commander at the table was in says how many
	## against how many (as the land's tip does: "Oren's 8 took it"), and a land he lost reads as his loss.
	var s = session
	var out: Array = []
	var vacated := {}
	var won_at := {} ## land -> the assault that has just taken it (its numbers)
	var took := {} ## pid -> [hex names]: lands taken that need no line of their own
	var bad: Color = Style.CRIMSON.lightened(0.35)
	for e in evs:
		var k: String = str(e["kind"])
		match k:
			Types.EVENT_VACATED:
				vacated[str(e["from"])] = str(e["playerId"])
			Types.EVENT_OCCUPIED:
				var hex: String = str(e["terrId"])
				var who: String = str(e["playerId"])
				var prev: String = str(e.get("previousOwner", ""))
				if vacated.has(hex) and vacated[hex] != who:
					var victim: String = str(vacated[hex])
					if s.is_human(who):
						out.append(_l("flag", "Walk-in! %s into %s while %s away." % [Style.says(s.name_of(who), "marched"), s.hex_name(hex), Style.says(Style.who(s.name_of(victim)), "was")], Style.GOLD, TRIUMPH, true))
					else:
						out.append(_l("skull", "Walk-in: %s took %s while %s away." % [s.name_of(who), s.hex_name(hex), Style.says(Style.who(s.name_of(victim)), "was")], bad, HIS if s.is_human(victim) else OTHERS))
				elif won_at.has(hex) and Moments._real(prev) and prev != who and (s.is_human(who) or s.is_human(prev)):
					var inv: Dictionary = won_at[hex]
					out.append(_l("attack", "%s took %s from %s, %d against %d." % [s.name_of(who), s.hex_name(hex), Style.who(s.name_of(prev)),
						int(inv.get("attackerSize", 0)) + int(inv.get("reservesAdded", 0)), int(inv.get("defenderSize", 0))],
						Style.seat_color(who).lightened(0.4) if s.is_human(who) else bad, HIS))
				elif Moments._real(prev) and prev != who and s.is_human(prev):
					out.append(_l("attack", "%s took %s from %s." % [s.name_of(who), s.hex_name(hex), Style.who(s.name_of(prev))], bad, HIS))
				else:
					if not took.has(who):
						took[who] = []
					took[who].append(s.hex_name(hex))
			Types.EVENT_INVASION:
				var att: String = str(e["attackerId"])
				var def: String = str(e["defenderId"])
				if bool(e["attackerWon"]):
					won_at[str(e["to"])] = e
				else:
					var fell: String = ""
					if bool(e.get("fellBack", false)):
						fell = " (%d fell back to %s)" % [int(e.get("attackerLeft", 0)), s.hex_name(str(e.get("refuge", "")))]
					var mine: bool = s.is_human(att) or s.is_human(def)
					out.append(_l("shield", "%s held %s against %s, %d against %d%s." % [s.name_of(def), s.hex_name(str(e["to"])), Style.who(s.name_of(att)),
						int(e.get("defenderSize", 0)), int(e.get("attackerSize", 0)) + int(e.get("reservesAdded", 0)), fell],
						Style.GOOD if s.is_human(def) else (bad if s.is_human(att) else Style.PARCH), HIS if mine else OTHERS))
			Types.EVENT_MELEE:
				## v1.13: several at once against one land
				if int(e.get("defenderLeft", 0)) > 0:
					var foes: Array = []
					var sizes := {}
					var dp: String = str(e.get("defenderId", ""))
					var mine2: bool = s.is_human(dp)
					for f in e.get("fronts", []):
						var ap: String = str(f.get("attackerId", ""))
						var foe: String = Style.who(s.name_of(ap))
						mine2 = mine2 or s.is_human(ap)
						if not foes.has(foe):
							foes.append(foe) ## v2.1: a commander on two fronts is named once
						sizes[foe] = int(sizes.get(foe, 0)) + int(f.get("size", 0)) + int(f.get("reservesAdded", 0))
					var ns: Array = foes.map(func(x): return str(sizes[x]))
					out.append(_l("shield", "%s held %s against %s at once, %d against %s." % [s.name_of(dp), s.hex_name(str(e.get("to", ""))), _join(foes), int(e.get("defenderSize", 0)), _join(ns)],
						Style.GOOD if s.is_human(dp) else (bad if mine2 else Style.PARCH), HIS if mine2 else OTHERS))
			Types.EVENT_SCRAMBLE:
				var rivals: Array = []
				var mine3: bool = s.is_human(str(e.get("winnerId", "")))
				for f in e.get("fronts", []):
					mine3 = mine3 or s.is_human(str(f.get("playerId", "")))
					if str(f.get("playerId", "")) != str(e.get("winnerId", "")):
						rivals.append(Style.who(s.name_of(str(f.get("playerId", "")))))
				out.append(_l("attack", "%s won the scramble for %s against %s." % [s.name_of(str(e.get("winnerId", ""))), s.hex_name(str(e.get("to", ""))), _join(rivals)], Style.PARCH, HIS if mine3 else OTHERS))
			Types.EVENT_CAPITAL_TAKEN:
				var by: String = str(e.get("by", ""))
				var lost: String = str(e.get("playerId", ""))
				var txt: String = "%s took %s capital, %s." % [s.name_of(by), Style.owns(s.name_of(lost)), s.hex_name(str(e.get("terrId", "")))]
				if s.is_human(by):
					out.append(_l("crown", txt, Style.GOLD, TRIUMPH, true))
				else:
					out.append(_l("crown", txt, bad if s.is_human(lost) else Style.GOLD, HIS if s.is_human(lost) else MOMENT))
			Types.EVENT_CLASH:
				## v1.13: named by the road it was fought on (hexB was one end of it, not "where" it was)
				var wid: String = str(e["winnerId"])
				var a_won: bool = wid == str(e["playerA"])
				var loser: String = str(e["playerB"]) if a_won else str(e["playerA"])
				var wn: int = int(e.get("sizeA", 0)) if a_won else int(e.get("sizeB", 0))
				var ln: int = int(e.get("sizeB", 0)) if a_won else int(e.get("sizeA", 0))
				var mine4: bool = s.is_human(wid) or s.is_human(loser)
				out.append(_l("attack", "%s beat %s column on the road between %s and %s, %d against %d." % [s.name_of(wid), Style.owns(s.name_of(loser)), s.hex_name(str(e["hexA"])), s.hex_name(str(e["hexB"])), wn, ln],
					Style.GOOD if s.is_human(wid) else (bad if s.is_human(loser) else Style.PARCH), HIS if mine4 else OTHERS))
			Types.EVENT_PLAYER_ELIMINATED:
				var gone: String = str(e["playerId"])
				out.append(_l("skull", "%s been eliminated." % Style.says(s.name_of(gone), "has"), Style.CRIMSON.lightened(0.3), HIS if s.is_human(gone) else MOMENT))
			Types.EVENT_SET_CASHED:
				out.append(_l("coins", "%s traded a card set for +%d armies." % [s.name_of(str(e["playerId"])), int(e["value"])], Style.GOLD, HIS if s.is_human(str(e["playerId"])) else OTHERS))
			Types.EVENT_CARDS_CAPTURED:
				var mine5: bool = s.is_human(str(e["to"])) or s.is_human(str(e["from"]))
				out.append(_l("coins", "%s seized %s cards." % [s.name_of(str(e["to"])), Style.owns(s.name_of(str(e["from"])))], Style.GOLD, HIS if mine5 else OTHERS))
			Types.EVENT_CLAIMED:
				out.append(claim_said(s, e)) ## v2.7: a claim to the war
			Types.EVENT_CLAIM_BROKEN:
				out.append(broken_said(s, e, Banter.told_facts(s)))
	for who in took.keys():
		var names: Array = took[who]
		out.insert(0, _l("flag", "%s captured %s." % [s.name_of(who), _join(names)], Style.seat_color(who).lightened(0.4), HIS if s.is_human(str(who)) else OTHERS))
	return out


func _join(names: Array) -> String:
	if names.size() == 1:
		return names[0]
	return ", ".join(names.slice(0, names.size() - 1)) + " and " + str(names[-1])


func _standings() -> Control:
	var s = session
	var g := GridContainer.new()
	g.columns = 6
	g.add_theme_constant_override("h_separation", 22)
	g.add_theme_constant_override("v_separation", 4)
	for h in ["Commander", "Score", "Change", "Lands", "Armies", "Next income"]:
		g.add_child(Style.label(h, 16, Style.GOLD, "bold"))
	var prev: Dictionary = s.history[s.history.size() - 2]["score"] if s.history.size() >= 2 else {}
	for r in s.standings():
		var col: Color = Style.seat_color(r["id"]).lightened(0.35) if r["alive"] else Style.MUTED
		g.add_child(Style.label(("%s" % r["name"]) + ("" if r["alive"] else "  (out)"), 19, col, "bold"))
		g.add_child(Style.label("%d" % r["score"], 19, Style.CREAM, "display"))
		var d: int = int(r["score"]) - int(prev.get(r["id"], r["score"]))
		g.add_child(Style.label(("+%d" % d) if d > 0 else ("%d" % d if d < 0 else "–"), 18, Style.GOOD if d > 0 else (Style.CRIMSON.lightened(0.3) if d < 0 else Style.MUTED), "bold"))
		g.add_child(Style.label("%d" % r["lands"], 18, Style.CREAM))
		g.add_child(Style.label("%d" % r["armies"], 18, Style.CREAM))
		g.add_child(Style.label("%d" % r["income"] if r["alive"] else "–", 18, Style.CREAM))
	return g
