## After the cinema: what happened this round, who leads, what comes next.
## v2.7 (the review of Dad's first hour: "the report says who, never why", and his best moments were one
## line among five): his own lines first, his fights with how many against how many, his triumphs (a region
## won, his walk-in, a capital taken) larger and in gold, his losses in red, the turns that used to pass in
## silence told, and the round's best quip quoted at the foot.
extends Control

const COURT_SAID := "; the court fled to %s, the new capital."
const SCORE_RULE := "Score: a point for each land you hold, and a region's bonus for each region you hold whole, counted the same way every round. Armies don't count."
const SCORE_SAID := "Score: a point for every land you hold, and a region's bonus on top for every region you hold whole (+3 for a whole +3 region). Armies don't count: it is how much of the map is yours."


static func chart_grid(max_v: int) -> Array:
	## v2.9.1 (round 8, F11: the lands chart began "between gridlines, ~3.4 for me, ~2.6 for Oren" when we had 3 and
	## 2): [step, top], the chart's lines at whole steps and its top on one, so every line's label is its own height
	## (the labels were max/4 rounded: 7 lands put "2" on the 1.75 line)
	var step: int = maxi(1, ceili(float(maxi(1, max_v)) / 4.0))
	return [step, step * ceili(float(maxi(1, max_v)) / float(step))]


static func score_said(map: Types.MapDef) -> String:
	## v2.9.1 (round 8, F11: "+3 for a whole +3 region" on a map whose regions pay 2): the rule, with this map's figure
	if map == null or map.region_bonus.is_empty():
		return SCORE_SAID
	var vals: Array = []
	for v in map.region_bonus.values():
		if not vals.has(int(v)):
			vals.append(int(v))
	vals.sort()
	var eg: String = ("every region here pays +%d whole" % int(vals[0])) if vals.size() == 1 else ("a whole region here pays +%d to +%d" % [int(vals[0]), int(vals[-1])])
	return "Score: a point for every land you hold, and a region's bonus on top for every region you hold whole (%s). Armies don't count: it is how much of the map is yours." % eg

const Style := preload("res://game/core/style.gd")
const Types := preload("res://engine/types.gd")
const Cards := preload("res://engine/cards.gd")
const Moments := preload("res://game/ui/moments.gd")
const Banter := preload("res://game/core/banter.gd")
const Session := preload("res://game/core/session.gd")
const Victory := preload("res://engine/victory.gd")
const Weather := preload("res://engine/weather.gd")
const Income := preload("res://engine/income.gd")

signal continue_pressed

var session: Node
var _panel: PanelContainer
var _box: VBoxContainer
var _since := 0 ## v2.7: when this round's report began (the quote is of a line said after it)

## The report's order: his triumphs, the lead his or a claim on the war, the rest of his round, a rival
## taking the lead, the others' moments, the others' fights
const TRIUMPH := 0
const LEAD := 1
const HIS := 2
const RIVAL_LEAD := 3 ## v2.7: a rival's lead comes after his own fights (the walk: "your own fights first")
const MOMENT := 4
const OTHERS := 5
## Its colours say what a line is to the table, never whose seat it is (a red seat's gain read as the loss
## colour): GOOD for a commander at the table's gain, bad (CRIMSON lightened) for his loss, PARCH for the others'.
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
			Style.GOLD if ours else Style.PARCH, ours, ours]) ## (a rival's in the others' parchment, not his seat's colour)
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
			out.append(["skull", "%s only %s left." % [Style.says(s.name_of(str(st["id"])), "has"), Style.plural(n, "land")], Style.CRIMSON.lightened(0.35) if s.is_human(str(st["id"])) else Style.PARCH, s.is_human(str(st["id"])), false])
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


static func weather_said(s: Node, e: Dictionary) -> Array:
	## v2.8 (rules 25, engine/weather.gd): the round's weather as lines of the report, one a region: what it did,
	## naming the region, and where it touched the round of a commander at the table (his ports it shut,
	## his columns into the mud held to six, no second wave behind his attack into the snow). The sky was known
	## a round ahead and the orders were given under it (the order card refuses what it forbids), so it never
	## undoes an order: the line says what it cost him. His, after his fights; else among the round's moments.
	var out: Array = []
	var map = s.map
	if map == null:
		return out
	var before: Types.World = s.pre_world if s.pre_world != null else s.world
	for w in e.get("weather", []):
		var kind: String = str((w as Dictionary).get("kind", ""))
		var region: String = str((w as Dictionary).get("region", ""))
		## the engine's own headline ("Storm over the Midsea", as the forecast plate says it), then what it did
		var text: String = Weather.line(map, w as Dictionary)
		var icon := ""
		match kind:
			Weather.STORM:
				text += ": its crossings by sea were closed."
				icon = "port"
			Weather.MUD:
				text += ": every road into it held six at a time, like a pass."
				icon = "pass"
			Weather.SNOW:
				text += ": no surge went into its lands."
				icon = "pass"
			_:
				continue
		var touched: Array = []
		for st in s.seats:
			var pid: String = str(st["id"])
			if s.is_human(pid):
				var said: String = weather_touched(s, before, kind, region, pid)
				if said != "":
					touched.append(said)
		if not touched.is_empty():
			text += " " + " ".join(touched)
		var l: Dictionary = _l(icon, text, Style.PARCH, HIS if not touched.is_empty() else MOMENT)
		l["weather"] = kind
		out.append(l)
	return out


static func weather_touched(s: Node, before: Types.World, kind: String, region: String, pid: String) -> String:
	## the sentence for where this sky touched pid's round, "" where it didn't
	var map = s.map
	var nm: String = s.name_of(pid)
	var lands: Array = []
	if kind == Weather.STORM:
		## his lands at an end of a crossing the storm closed: it shut his ports there. (v2.8.1: it said his ships
		## "stayed in harbour" there, which read as a loss when he had ordered no ship anywhere; the play critic on
		## b2a5766. An order across a storm is refused where it's given, so the sky only ever shut a way, never an order)
		for k in Weather.lanes_of(map).keys():
			var pair: PackedStringArray = str(k).split("|")
			if pair.size() != 2 or not map.is_adjacent(pair[0], pair[1]):
				continue
			if Weather.region_of(map, pair[0]) != region and Weather.region_of(map, pair[1]) != region:
				continue
			for t in pair:
				var ts: Types.TerritoryState = before.get_territory(str(t))
				if ts != null and ts.owner == pid and not lands.has(str(t)):
					lands.append(str(t))
		if lands.is_empty():
			return ""
		if lands.size() > 2:
			return "It shut %d of %s ports." % [lands.size(), Style.owns(nm)]
		return "It shut %s %s at %s." % [Style.owns(nm), "port" if lands.size() == 1 else "ports", _lands_said(s, lands)]
	## mud and snow: his attacks into its lands this round
	for e in s.events:
		var to: String = str(e.get("to", ""))
		if to == "" or Weather.region_of(map, to) != region or lands.has(to):
			continue
		match str(e.get("kind", "")):
			Types.EVENT_INVASION:
				if str(e.get("attackerId", "")) == pid:
					lands.append(to)
			Types.EVENT_MELEE:
				for f in e.get("fronts", []):
					if str((f as Dictionary).get("attackerId", "")) == pid and not lands.has(to):
						lands.append(to)
	if lands.is_empty():
		return ""
	if kind == Weather.MUD:
		return "%s columns into %s were held to six from each land." % [Style.owns(nm, true), _lands_said(s, lands)]
	return "%s %s on %s had no second wave behind %s." % [Style.owns(nm, true), "attack" if lands.size() == 1 else "attacks", _lands_said(s, lands), "it" if lands.size() == 1 else "them"]


static func charge_said(s: Node, e: Dictionary) -> Dictionary:
	## v2.8 (rules 25, a table's rule): an assault the attacker settled with one throw of the bayonet (the Invasion
	## event's "charge", written only when there was one; the attacker alone charges): who charged, how many against
	## how many as the charge went in, and whether it carried or broke. Its colour is what it was to the table: his
	## charge that carried, or a rival's that broke on him, a gain; the other way round, his loss; the others', parchment.
	var c: Variant = e.get("charge", null)
	if not (c is Dictionary) or (c as Dictionary).is_empty():
		return {}
	var att: String = str(e.get("attackerId", ""))
	var def: String = str(e.get("defenderId", ""))
	var carried: bool = bool(e.get("attackerWon", false))
	var text: String = "%s charged with the bayonet at %s, %d men left against %d, %s" % [s.name_of(att), s.hex_name(str(e.get("to", ""))),
		int((c as Dictionary).get("a", 0)), int((c as Dictionary).get("d", 0)), "and carried it." if carried else "and the charge broke."]
	var col: Color = Style.PARCH
	if s.is_human(att):
		col = Style.GOOD if carried else Style.CRIMSON.lightened(0.35)
	elif s.is_human(def):
		col = Style.CRIMSON.lightened(0.35) if carried else Style.GOOD
	var l: Dictionary = _l("attack", text, col, HIS if s.is_human(att) or s.is_human(def) else OTHERS)
	l["charge"] = carried
	return l


static func _lands_said(s: Node, lands: Array) -> String:
	## "Sable Bay", "Sable Bay and Vane", "three lands"
	var names: Array = lands.map(func(t): return s.hex_name(str(t)))
	if names.size() == 1:
		return str(names[0])
	if names.size() == 2:
		return "%s and %s" % [names[0], names[1]]
	return "%d lands" % names.size()


static func quote(s: Node, since_ms: int) -> Dictionary:
	## v2.7: the round's best quip, under the report: “Ha! A whole capital! With a palace!”  — Captain Oren
	var q: Dictionary = Banter.best_quip(since_ms)
	if q.is_empty() or s.seat(str(q.get("pid", ""))).is_empty():
		return {}
	var to: String = str(q.get("to", ""))
	var text: String = "“%s”  — %s%s" % [str(q["text"]), s.name_of(str(q["pid"])), (", to " + to) if to != "" else ""]
	return {"icon": "scroll", "text": text, "color": Style.seat_color(str(q["pid"])).lightened(0.5), "rank": OTHERS, "big": false, "quote": true}


## v2.8.3 (a third first-time player never learned how a border clash, an assault and a scramble differ): the
## report's line for each says so on hover
const KIND_SAID := {
	"clash": "A border clash: two columns marching on each other's lands met on the road between. They fight it out in the field, with no retreat, before either reaches a land.",
	"assault": "An assault: a column reached a land its owner held. The defenders stand on their ground; the attacker takes it only when none are left.",
	"melee": "A storm from several sides: columns from more than one land reached it at once, each a front. The defenders must hold every front.",
	"scramble": "A scramble: armies of different commanders reached a land nobody held at the same moment. Everyone fires on everyone; the last one standing takes it.",
}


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


static func court_fled_to(evs: Array, pid: String) -> String:
	## v2.8.4 (J7): where a fallen capital's court went this round ("" if it found nowhere)
	for e in evs:
		if str(e.get("kind", "")) == Types.EVENT_CAPITAL_FOUNDED and str(e.get("playerId", "")) == pid and str(e.get("why", "")) == "fallen":
			return str(e.get("terrId", ""))
	return ""


func lines_of_round() -> Array:
	## every line of this round's report, in its order (the quote not among them)
	var s = session
	var lines: Array = _lines(s.events)
	## v1.13: the moments: a capital won back, a new leader
	for rt in Moments.retaken(s.events, s.capital_log):
		var back: bool = s.is_human(str(rt["pid"]))
		if lines.any(func(l): return str(l.get("text", "")).contains("%s back: " % s.hex_name(str(rt["land"])))):
			continue ## (v2.11, round eleven: a Capital war's "took The Throne back: the crown is home" had said it)
		lines.append(_l("crown", "%s won back %s, the capital lost in round %d." % [s.name_of(str(rt["pid"])), s.hex_name(str(rt["land"])), int(rt["round"])], Style.GOLD, TRIUMPH if back else MOMENT, back))
	## v2.7: and the turns the report used to pass over: a region won or broken, a commander's last lands
	for m in moments_said(s):
		lines.append(_l(str(m[0]), str(m[1]), m[2], (TRIUMPH if bool(m[4]) else HIS) if bool(m[3]) else MOMENT, bool(m[4])))
	## v2.8: the round's weather, after his fights where it touched them
	for e in s.events:
		if str(e.get("kind", "")) == Types.EVENT_WEATHER:
			lines.append_array(weather_said(s, e))
	var lc: Dictionary = Moments.lead_change(s.history)
	if not lc.is_empty() and s.winner == "":
		var from: String = str(lc.get("from", ""))
		var lead: String = lead_said(s.name_of(str(lc["to"])), s.name_of(from) if from != "" else "")
		if Moments.comeback(s.history, 0 if s.conquest() else s.rounds_total()) == str(lc["to"]):
			lead += " Last at the halfway mark, first now." ## v2.7: the comeback
		var his: bool = s.is_human(str(lc["to"]))
		var col: Color = Style.GOOD if his else (Style.CRIMSON.lightened(0.35) if s.is_human(from) else Style.PARCH)
		lines.append(_l("crown", lead, col, LEAD if his else RIVAL_LEAD))
	return ordered(lines)


func show_round() -> void:
	for c in _box.get_children():
		## (v2.9.2, round 11: taken out now, not at the frame's end: the list's fit measures the box, and round 1's
		## lines, still in it, left round 2's list 3 lines tall)
		_box.remove_child(c)
		c.queue_free()
	var s = session
	var n: int = s.world.round - 1
	var title := "Round %d report" % n
	if s.winner != "":
		title = "The final count"
	_box.add_child(_center(Style.label(title, 34, Style.CREAM, "display")))
	var lines: Array = lines_of_round()
	if lines.all(func(l): return l.has("weather")): ## (v2.8: the weather alone is still a quiet round)
		lines.append(_l("scroll", "A quiet round. Nobody lost an inch.", Style.MUTED, OTHERS))
	## v2.9.2 (round 10, F2: "…and 15 more", and nothing opened them; the wheel did nothing): every line, in a list
	## the wheel scrolls once it is taller than the screen leaves room for, and a line under it while more wait below
	var list := VBoxContainer.new()
	list.name = "Lines"
	list.add_theme_constant_override("separation", 4)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for l in lines:
		list.add_child(_line(l))
	var q: Dictionary = quote(s, _since)
	if not q.is_empty():
		list.add_child(_line(q))
	var sc := ScrollContainer.new()
	sc.name = "LinesScroll"
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.scroll_vertical_custom_step = 56.0 ## (round 11: "the wheel moves one line per ~5 notches"; about two lines a notch)
	sc.add_child(list)
	_box.add_child(sc)
	var more := Style.label(" ", 15, Style.MUTED, "italic")
	more.name = "MoreBelow" ## (always in its place, empty when nothing waits: showing and hiding it moved the box under a drag)
	_box.add_child(_center(more))
	_fit_lines.call_deferred(sc, list, more, s.winner != "" or s.rounds_log.size() == 1)
	_box.add_child(HSeparator.new())
	## v2.10: the war's last report counts the scores out, the winner last (game/ui/final_count.gd): the table
	## used to say who won above a button that offered to
	final_count = null
	if s.winner != "":
		final_count = load("res://game/ui/final_count.gd").new()
		final_count.name = "FinalCount"
		final_count.session = s
		_box.add_child(final_count)
	else:
		_box.add_child(_standings())
	if s.rounds_log.size() == 1 and s.winner == "":
		## v2.8.4 (J6): the first report says how the score is counted, where the score is first seen (a first-time
		## player found the rule only under the final standings, and an (i) a slow box never showed him)
		var rule := Style.label(SCORE_RULE, 15, Style.PARCH, "italic")
		rule.name = "ScoreRule"
		rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rule.custom_minimum_size = Vector2(560, 0)
		_box.add_child(rule)
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	var label := "The war is over" if s.winner != "" else ("On to the regroup" if s.map.maneuvers else ("Begin the final round" if s.world.round == s.rounds_total() and not s.conquest() else "Next round"))
	var b := Style.button(label + "  ▶", func(): go_on(), 320, 24)
	b.name = "Continue"
	b.custom_minimum_size = Vector2(320, 60)
	foot.add_child(b)
	_box.add_child(foot)
	visible = true
	if not is_in_group("veil"):
		add_to_group("veil") ## v2.11 (three players: a commander's bubble over the report's title): his words wait under it
	_panel.modulate.a = 0.0
	create_tween().tween_property(_panel, "modulate:a", 1.0, 0.25)


var final_count: Control ## v2.10: the last report's count, while it is up


func counting() -> bool:
	## the war's last count is up and still running
	return visible and final_count != null and is_instance_valid(final_count) and not bool(final_count.settled)


func go_on() -> void:
	## the report's button (and the key that stands for it): a count still running is brought to its end first,
	## so nobody leaves the war's last table before it says who won
	if counting():
		final_count.finish()
		return
	continue_pressed.emit()


func _fit_lines(sc: ScrollContainer, list: Control, more: Label, tall_foot: bool) -> void:
	## the list as tall as its lines, but no taller than the screen leaves once the title, the standings and the
	## button have their room; past that it scrolls, and says how many lines wait below
	if not is_instance_valid(sc):
		return
	var room: float = get_viewport_rect().size.y - (_box.get_combined_minimum_size().y - sc.get_combined_minimum_size().y) - 110.0
	var want: float = list.get_combined_minimum_size().y
	sc.custom_minimum_size = Vector2(0, clampf(minf(want, room), 120.0, want))
	var said := func():
		if not is_instance_valid(sc) or not is_instance_valid(more):
			return
		var below := 0
		var bottom: float = sc.scroll_vertical + sc.size.y
		for c in list.get_children():
			if (c as Control).position.y + (c as Control).size.y > bottom + 1.0:
				below += 1
		more.text = ("%s below: scroll for %s" % [Style.plural(below, "more line"), "it" if below == 1 else "them"]) if below > 0 else " "
	sc.get_v_scroll_bar().value_changed.connect(func(_v): said.call())
	await get_tree().process_frame
	said.call()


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
	if str(l.get("tip", "")) != "":
		lab.tooltip_text = str(l["tip"]) ## v2.8.3: what a clash, a storm or a scramble is
		lab.mouse_filter = Control.MOUSE_FILTER_PASS
	h.add_child(lab)
	return h


func _lines(evs: Array) -> Array:
	## The round's events as lines of the report. A fight a commander at the table was in says how many
	## against how many (as the land's tip does: "Oren's 8 took it"), and a land he lost reads as his loss.
	var s = session
	var out: Array = []
	var vacated := {}
	var away := {} ## land -> [its columns' Vacated events]
	var won_at := {} ## land -> [the fights that took it this round: an assault won, a melee stormed, spoils] (their numbers)
	var took := {} ## pid -> [hex names]: lands taken that need no line of their own
	var bad: Color = Style.CRIMSON.lightened(0.35)
	## v2.8.1 (a first-time player, 9 Dec): "You beat Oren's column on the road between Marsh and Shoal, 10 against 8",
	## then "Oren held Marsh against you, 5 against 1" read as a contradiction. A column that won a clash on the road
	## and went on to the walls is told as what was left of it: {attacker|a|b: [sent, left]}
	var on_road := {}
	for e in evs:
		if str(e.get("kind", "")) == Types.EVENT_CLASH:
			var wid: String = str(e.get("winnerId", ""))
			var sent: int = int(e.get("sizeA", 0)) if wid == str(e.get("playerA", "")) else int(e.get("sizeB", 0))
			on_road["%s|%s|%s" % [wid, str(e.get("hexA", "")), str(e.get("hexB", ""))]] = [sent, int(e.get("winnerRemaining", 0))]
			on_road["%s|%s|%s" % [wid, str(e.get("hexB", "")), str(e.get("hexA", ""))]] = [sent, int(e.get("winnerRemaining", 0))]
	for e in evs:
		var k: String = str(e["kind"])
		match k:
			Types.EVENT_VACATED:
				vacated[str(e["from"])] = str(e["playerId"])
				if not away.has(str(e["from"])):
					away[str(e["from"])] = []
				(away[str(e["from"])] as Array).append(e)
			Types.EVENT_OCCUPIED:
				var hex: String = str(e["terrId"])
				var who: String = str(e["playerId"])
				var prev: String = str(e.get("previousOwner", ""))
				var mine0: bool = s.is_human(who) or s.is_human(prev)
				var nums: String = taken_said(s, won_at.get(hex, []), who, prev) if Moments._real(prev) and prev != who and mine0 else ""
				## v2.9.1 (round 8, F3 and F10): a walk-in is a land taken with nobody there to fight for it. Ridge with 3
				## standing (its garrison among them) was told as "Walk-in: Oren took Ridge while you were away"; a fight
				## is told as a fight, with its numbers, the land the column came from, and where his men had gone
				var stood: int = stood_at(won_at.get(hex, []), prev)
				if vacated.has(hex) and vacated[hex] != who and stood > 0 and Moments._real(prev) and prev != who:
					var gone: String = away_said(s, away.get(hex, []), prev)
					out.append(_l("attack", "%s took %s from %s%s%s%s." % [s.name_of(who), s.hex_name(hex), Style.who(s.name_of(prev)), nums, came_from(s, won_at.get(hex, []), who), gone],
						Style.GOOD if s.is_human(who) else (bad if s.is_human(prev) else Style.PARCH), HIS if mine0 else OTHERS)) ## (v2.11: Hask's gain from Oren read in the red of a loss of ours)
				elif vacated.has(hex) and vacated[hex] != who:
					var victim: String = str(vacated[hex])
					if s.is_human(who):
						out.append(_l("flag", "Walk-in! %s into %s while %s away." % [Style.says(s.name_of(who), "marched"), s.hex_name(hex), Style.says(Style.who(s.name_of(victim)), "was")], Style.GOLD, TRIUMPH, true))
					else:
						## v2.7: the loss colour only when it is a loss at the table
						out.append(_l("skull", "Walk-in: %s took %s while %s away." % [s.name_of(who), s.hex_name(hex), Style.says(Style.who(s.name_of(victim)), "was")],
							bad if s.is_human(victim) else Style.PARCH, HIS if s.is_human(victim) else OTHERS))
				elif nums != "" or (Moments._real(prev) and prev != who and s.is_human(prev)):
					## v2.7: his gain reads as a gain whatever his seat's colour (a red seat's was the loss colour), and a
					## land taken in a melee or a scramble for spoils says its numbers too
					out.append(_l("attack", "%s took %s from %s%s%s." % [s.name_of(who), s.hex_name(hex), Style.who(s.name_of(prev)), nums, came_from(s, won_at.get(hex, []), who)],
						Style.GOOD if s.is_human(who) else bad, HIS))
				else:
					if not took.has(who):
						took[who] = []
					took[who].append(s.hex_name(hex))
			Types.EVENT_SPOILS:
				_fought(won_at, e)
			Types.EVENT_INVASION:
				var att: String = str(e["attackerId"])
				var def: String = str(e["defenderId"])
				var ch: Dictionary = charge_said(s, e) ## v2.8: a battle the attacker settled with the bayonet, told just before how it ended
				if not ch.is_empty() and bool(e["attackerWon"]):
					out.append(ch)
				if bool(e["attackerWon"]):
					_fought(won_at, e)
				else:
					var fell: String = ""
					if bool(e.get("fellBack", false)):
						fell = " (%d fell back to %s)" % [int(e.get("attackerLeft", 0)), s.hex_name(str(e.get("refuge", "")))]
					var mine: bool = s.is_human(att) or s.is_human(def)
					## v2.8.1: a charge that broke is told in the same line as the land held (the play critic on b2a5766:
					## "charged … 6 men left against 2, and the charge broke" beside "held … 5 against 6" read as two fights)
					var broke: String = ""
					var road: Array = on_road.get("%s|%s|%s" % [att, str(e.get("from", "")), str(e.get("to", ""))], [])
					if not road.is_empty() and int(road[0]) > int(e.get("attackerSize", 0)):
						fell = " (all that was left of %s %d after the clash on the road)%s" % [Style.owns(s.name_of(att)), int(road[0]), fell]
					if not ch.is_empty():
						var c: Dictionary = e["charge"]
						broke = ", and broke %s bayonet charge: %d men left against %d" % [Style.owns(s.name_of(att)), int(c.get("a", 0)), int(c.get("d", 0))]
					## (v2.9.3, the second Road player: "You: 96% to take Docks", 7 against 3, then "Captain Oren held Docks
					## against you, 8 against 10": he had put 5 more in. Said to the one whose orders didn't see them)
					var grew: String = grew_said(s, e, def) if s.is_human(att) else ""
					var held := _l("shield", "%s held %s against %s, %d against %d%s%s%s%s." % [s.name_of(def), s.hex_name(str(e["to"])), Style.who(s.name_of(att)),
						int(e.get("defenderSize", 0)), int(e.get("attackerSize", 0)) + int(e.get("reservesAdded", 0)), grew, fell, broke, held_cost(s, e)],
						Style.GOOD if s.is_human(def) else (bad if s.is_human(att) else Style.PARCH), HIS if mine else OTHERS)
					if not ch.is_empty():
						held["charge"] = false
					held["tip"] = KIND_SAID["assault"]
					out.append(held)
			Types.EVENT_MELEE:
				## v1.13: several at once against one land
				if int(e.get("defenderLeft", 0)) <= 0 and not bool(e.get("pending", false)):
					_fought(won_at, e) ## stormed: whoever takes it says its numbers
					## v2.11 (a player whose four stormed Vale beside Hask's six and died in it: "the report never says how I lost"):
					## a column of the table's that fell in a storm that carried
					for f in e.get("fronts", []):
						var ap0: String = str(f.get("attackerId", ""))
						if s.is_human(ap0) and int(f.get("left", 0)) <= 0:
							## (round eleven: "with the others", who were his own other column)
							var alone: bool = (e.get("fronts", []) as Array).all(func(x): return str(x.get("attackerId", "")) == ap0)
							var from0: String = s.hex_name(str(f.get("from", "")))
							out.append(_l("attack", ("%s %d from %s fell storming %s, before the land did." if alone else "%s %d from %s stormed %s with the others, and fell before it did.") % [Style.owns(s.name_of(ap0), true), int(f.get("size", 0)) + int(f.get("reservesAdded", 0)), from0, s.hex_name(str(e.get("to", "")))], bad, HIS))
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
					## v2.8.1 (a first-time player, 9 Dec: "held Sound against you at once" meant nothing to him): one
					## commander's columns from several lands are named as columns; several commanders, as before
					var against: String = ("%s at once" % _join(foes)) if foes.size() > 1 else _join(foes)
					var fronts: int = (e.get("fronts", []) as Array).size()
					if foes.size() == 1 and fronts > 1:
						var one: String = str(e.get("fronts", [{}])[0].get("attackerId", ""))
						against = "%s %s columns at once" % [Style.owns(s.name_of(one)), ["two", "three", "four", "five", "six"][fronts - 2] if fronts <= 6 else str(fronts)]
					## v2.9.3 (round 11, F3: "held Shoal against Captain Oren's two columns at once, 11 against 11" and Shoal
					## stood at 3 + 1 next round): a melee held says what it cost, as an assault held does
					out.append(_l("shield", "%s held %s against %s, %d against %s%s." % [s.name_of(dp), s.hex_name(str(e.get("to", ""))), against, int(e.get("defenderSize", 0)), _join(ns), melee_cost(s, e)],
						Style.GOOD if s.is_human(dp) else (bad if mine2 else Style.PARCH), HIS if mine2 else OTHERS))
					out[-1]["tip"] = KIND_SAID["melee"]
			Types.EVENT_SCRAMBLE:
				var rivals: Array = []
				var mine3: bool = s.is_human(str(e.get("winnerId", "")))
				for f in e.get("fronts", []):
					mine3 = mine3 or s.is_human(str(f.get("playerId", "")))
					if str(f.get("playerId", "")) != str(e.get("winnerId", "")):
						rivals.append(Style.who(s.name_of(str(f.get("playerId", "")))))
				## v2.9.3 (round 11, F8: "scramble" was never explained): the line says what one is, where the word is
				out.append(_l("attack", scramble_said(s, e, _join(rivals), rivals.size()),
					Style.GOOD if s.is_human(str(e.get("winnerId", ""))) else (bad if mine3 else Style.PARCH), HIS if mine3 else OTHERS))
				out[-1]["tip"] = KIND_SAID["scramble"]
			Types.EVENT_CAPITAL_TAKEN:
				var by: String = str(e.get("by", ""))
				var lost: String = str(e.get("playerId", ""))
				var txt: String = load("res://game/ui/crown_moments.gd").took_line(s, lost, by, s.hex_name(str(e.get("terrId", ""))), str(e.get("heldBy", ""))) ## (v2.10: a crown taken back said so)
				## v2.8.4 (J7): and where the court went (a first-time player read Reef, then The Strait, as two capitals)
				var fled: String = court_fled_to(evs, lost)
				if fled != "":
					txt = txt.trim_suffix(".") + COURT_SAID % s.hex_name(fled)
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
				out[-1]["tip"] = KIND_SAID["clash"]
			Types.EVENT_PLAYER_ELIMINATED:
				var gone: String = str(e["playerId"])
				out.append(_l("skull", "%s been eliminated." % Style.says(s.name_of(gone), "has"), Style.CRIMSON.lightened(0.3), HIS if s.is_human(gone) else MOMENT))
			Types.EVENT_SET_CASHED:
				out.append(_l("coins", cashed_said(s, e, evs), Style.GOLD, HIS if s.is_human(str(e["playerId"])) else OTHERS))
			Types.EVENT_CARDS_CAPTURED:
				var mine5: bool = s.is_human(str(e["to"])) or s.is_human(str(e["from"]))
				## v2.11 ("Governor Quill seized your cards": one of the two): how many
				var nc: int = (e.get("cards", []) as Array).size()
				var seized: String = "%s seized %s%s cards." % [s.name_of(str(e["to"])), "" if nc == 0 else ("one of " if nc == 1 else "%d of " % nc), Style.owns(s.name_of(str(e["from"])))]
				## v2.11: once (a commander whose crown and last land both fell in a round was robbed twice running)
				if not out.any(func(l): return str(l.get("text", "")) == seized):
					out.append(_l("coins", seized, Style.GOLD, HIS if mine5 else OTHERS))
			Types.EVENT_CLAIMED:
				out.append(claim_said(s, e)) ## v2.7: a claim to the war
			Types.EVENT_CLAIM_BROKEN:
				out.append(broken_said(s, e, Banter.told_facts(s)))
	for who in took.keys():
		var names: Array = took[who]
		out.insert(0, _l("flag", "%s captured %s." % [s.name_of(who), _join(names)], Style.GOOD if s.is_human(str(who)) else Style.PARCH, HIS if s.is_human(str(who)) else OTHERS))
	## v2.9.1 (round 8, F10): every column he sent, and what it cost; and Fortune's favour wherever it was spent
	for seat in s.seats:
		var pid: String = str(seat["id"])
		if not s.is_human(pid):
			continue
		var cols: String = columns_said(s, evs, pid)
		if cols != "":
			var cl := _l("attack", cols, Style.PARCH, HIS)
			cl["tip"] = "Every column you sent this round: how many went, and how many of them are still standing."
			out.append(cl)
	for line in fortune_said(s, evs):
		out.append(_l("coins", str(line[0]), Style.GOLD if bool(line[1]) else Style.PARCH, HIS if bool(line[1]) else OTHERS))
	## v2.9.1 (round 9, C: "I could account for every point of score; I could not account for every man"): his men,
	## land by land, where any changed
	for seat in s.seats:
		var pid2: String = str(seat["id"])
		if not s.is_human(pid2) or s.pre_world == null:
			continue
		for ml in men_said(s, s.pre_world, s.world, evs, pid2):
			var ll := _l("shield", str(ml), Style.PARCH, HIS)
			ll["tip"] = "Your men on this land: before the round, the recruits placed, the columns that marched out and came back, those who fell, and how many stand there now (the token and its shield together)."
			out.append(ll)
	return out


static func men_said(s: Node, before: Types.World, after: Types.World, evs: Array, pid: String) -> Array:
	## one line per land of his whose men changed this round: "Wold: 6, +4 recruits, 8 marched out, 2 fell: now 0".
	## Every term from the round's events and the two worlds; `fell` is what is left over (men lost defending it, or
	## lost with it), so the line always adds up
	var lands := {}
	for id in before.territories.keys():
		if before.get_territory(str(id)).owner == pid:
			lands[str(id)] = true
	for id in after.territories.keys():
		if after.get_territory(str(id)).owner == pid:
			lands[str(id)] = true
	var recruits := {}
	var court := {} ## land -> the men a fleeing court brought with it
	var out_of := {}
	var back := {}
	var came := {}
	var called := {} ## v2.9.3: reserves the officers called up from it, into a column's fight elsewhere
	var fresh := {} ## a fresh man to the garrison, free, each round a land is kept (Entrenched; not the first man of a
	## land's own field army digging in, where first_digs_in moves one from the token to the shield)
	for e in evs:
		if str(e.get("kind", "")) == Types.EVENT_ENTRENCHED and not (bool(s.map.first_digs_in) and int(e.get("garrison", 0)) == 1):
			fresh[str(e["terrId"])] = int(fresh.get(str(e["terrId"]), 0)) + 1
		## (v2.9.3, the second hotseat player: "Marsh: 12, 8 marched out, 3 fell" when nobody attacked Marsh: the 3 were
		## reserves called up into the fight at Shoal; said as what they were)
		if str(e.get("attackerId", "")) == pid:
			for rv in e.get("reserves", []):
				called[str(rv.get("from", ""))] = int(called.get(str(rv.get("from", "")), 0)) + int(rv.get("n", 0))
		for fd in e.get("fronts", []):
			if str(fd.get("attackerId", "")) == pid:
				for rv in fd.get("reserves", []):
					called[str(rv.get("from", ""))] = int(called.get(str(rv.get("from", "")), 0)) + int(rv.get("n", 0))
			if str(fd.get("attackerId", "")) == pid and bool(fd.get("fellBack", false)):
				var rf2: String = str(fd.get("refuge", fd.get("from", "")))
				back[rf2] = int(back.get(rf2, 0)) + int(fd.get("left", 0))
		match str(e.get("kind", "")):
			Types.EVENT_PLACED:
				if str(e.get("playerId", "")) == pid and (bool(e.get("courtGuard", false)) or bool(e.get("court", false))):
					court[str(e["terrId"])] = int(court.get(str(e["terrId"]), 0)) + int(e.get("added", 0)) ## (v2.11: "+1 recruit" where nobody had placed one)
				elif str(e.get("playerId", "")) == pid:
					recruits[str(e["terrId"])] = int(recruits.get(str(e["terrId"]), 0)) + int(e.get("added", 0))
			Types.EVENT_VACATED, Types.EVENT_SURGE:
				if str(e.get("playerId", "")) == pid:
					out_of[str(e["from"])] = int(out_of.get(str(e["from"]), 0)) + int(e.get("strength", 0))
			Types.EVENT_INVASION:
				if str(e.get("attackerId", "")) == pid and bool(e.get("fellBack", false)):
					var rf: String = str(e.get("refuge", e.get("from", "")))
					back[rf] = int(back.get(rf, 0)) + int(e.get("attackerLeft", 0))
			Types.EVENT_OCCUPIED:
				if str(e.get("playerId", "")) == pid:
					came[str(e["terrId"])] = int(came.get(str(e["terrId"]), 0)) + int(e.get("armies", 0))
	var ids: Array = lands.keys()
	ids.sort()
	var out: Array = []
	for id in ids:
		var b: Types.TerritoryState = before.get_territory(id)
		var a: Types.TerritoryState = after.get_territory(id)
		var n0: int = b.held() if b.owner == pid else 0
		var n1: int = a.held() if a.owner == pid else 0
		var r: int = int(recruits.get(id, 0))
		var o: int = int(out_of.get(id, 0))
		var k: int = int(back.get(id, 0))
		var c: int = int(came.get(id, 0))
		var f: int = int(fresh.get(id, 0)) if a.owner == pid else 0
		if n0 == n1 and r == 0 and int(court.get(id, 0)) == 0 and o == 0 and c == 0 and int(called.get(id, 0)) == 0:
			continue
		var up: int = int(called.get(id, 0))
		var g: int = int(court.get(id, 0))
		var fell: int = n0 + r + g + c + k + f - o - up - n1
		var bits: Array = []
		if b.owner == pid:
			bits.append("%d" % n0)
		else:
			bits.append("taken with %d" % c)
		if r > 0:
			bits.append("+%d recruit%s" % [r, "" if r == 1 else "s"])
		if g > 0:
			bits.append("+%d with the court" % g)
		if o > 0:
			bits.append("%d marched out" % o)
		if up > 0:
			bits.append("%d called up as reserves" % up)
		if k > 0:
			bits.append("%d came back" % k)
		if fell > 0:
			bits.append("%d fell" % fell)
		elif fell < 0:
			bits.append("%d joined" % -fell)
		## (v2.9.2, round 10, F3: "held Keep 6 against 9" beside "4, +2 recruits, +1 fresh to the garrison, 5 fell", which
		## reads as 7 who fought: the fresh man comes after the battles, so he is said after them)
		if f > 0:
			bits.append("then +%d fresh to the garrison" % f)
		## (v2.11, round ten: "+1 fresh to the garrison: now 2" beside a shield of 1: the figure is everyone there)
		var now: String = ("now %d%s" % [n1, " men in all" if f > 0 else ""]) if a.owner == pid else "lost to %s" % s.name_of(a.owner) if a.owner != Types.UNOCCUPIED else "left empty"
		out.append("%s: %s: %s." % [s.hex_name(id), ", ".join(PackedStringArray(bits)), now])
	return out


static func stood_at(fights: Array, prev: String) -> int:
	## how many of `prev`'s men stood in the land when it was taken this round (its garrison counts: the shield
	## defends): 0 when it fell with nobody there
	var most := 0
	for e in fights:
		match str(e.get("kind", "")):
			Types.EVENT_INVASION, Types.EVENT_MELEE:
				if str(e.get("defenderId", "")) == prev:
					most = maxi(most, int(e.get("defenderSize", 0)))
	return most


static func came_from(s: Node, fights: Array, who: String) -> String:
	## " from Mill": the land the column that took it marched from (an assault's; a melee names its fronts' own)
	for i in range(fights.size() - 1, -1, -1):
		var e: Dictionary = fights[i]
		if str(e.get("kind", "")) == Types.EVENT_INVASION and str(e.get("attackerId", "")) == who and str(e.get("from", "")) != "":
			return ", marching from %s" % s.hex_name(str(e["from"]))
	return ""


static func away_said(s: Node, cols: Array, pid: String) -> String:
	## ", while 5 of yours marched on Beacon": where the men who could have held it had gone
	var n := 0
	var to: Array = []
	for e in cols:
		if str(e.get("playerId", "")) != pid:
			continue
		n += int(e.get("strength", 0))
		var nm: String = s.hex_name(str(e.get("to", "")))
		if not to.has(nm):
			to.append(nm)
	if n <= 0:
		return ""
	var them: String = str(to[0]) if to.size() == 1 else ", ".join(to.slice(0, to.size() - 1)) + " and " + str(to[-1])
	return ", while %d of %s men marched on %s" % [n, Style.owns(Style.who(s.name_of(pid))), them]


static func cashed_said(s: Node, e: Dictionary, evs: Array) -> String:
	## v2.9.1 (round 9, B: "You traded a card set for +15 armies" over a round where 9 of 24 went home): the set's
	## worth, and for a commander at the table what was placed and what went home (the round's Placed events against
	## his income, which is his lands' before the round, the set on top)
	var pid: String = str(e["playerId"])
	var out: String = "%s traded a card set for +%d armies." % [s.name_of(pid), int(e["value"])]
	## v2.9.2 (round 10, F5: "4, 6, 8", then the player's +4 and Quill's +8 a round later): sets turned in the same
	## round all pay that round's price, and each still counts for the next; said where it happened
	var same: Array = evs.filter(func(x): return str(x.get("kind", "")) == Types.EVENT_SET_CASHED)
	var also: String = ""
	if same.size() > 1:
		also = " %s sets were turned in this round, each at this round's price; the next is worth +%d." % [
			["", "", "Two", "Three", "Four"][mini(same.size(), 4)] if same.size() <= 4 else str(same.size()), Cards.set_value(s.world.sets_cashed) if s.world != null else 0]
		if pid != str(same[same.size() - 1].get("playerId", "")):
			also = "" ## (said once, after the round's last trade)
	if not s.is_human(pid) or s.pre_world == null:
		return out + also
	var placed := 0
	for x in evs:
		## (v2.11: a card's own soldier and a taken capital's levy are no recruits: "23 of 24 placed" of the 21 he had put down)
		if str(x.get("kind", "")) == Types.EVENT_PLACED and str(x.get("playerId", "")) == pid and not bool(x.get("cardBonus", false)) and not bool(x.get("capitalLevy", false)):
			placed += int(x.get("added", 0))
	var income: int = Income.income_of(s.pre_world, s.map, pid) + int(e["value"])
	var home: int = income - placed
	if home > 0 and placed > 0:
		out = "%s traded a card set for +%d armies: %d of %d recruits placed, %d went home with no room on %s lands." % [
			s.name_of(pid), int(e["value"]), placed, income, home, Style.owns(Style.who(s.name_of(pid)))]
	return out + also


static func held_cost(s: Node, e: Dictionary) -> String:
	## "; you lost 6": what an assault that was thrown back cost the side at the table
	var att: String = str(e.get("attackerId", ""))
	var def: String = str(e.get("defenderId", ""))
	if s.is_human(att):
		var sent: int = int(e.get("attackerSize", 0)) + int(e.get("reservesAdded", 0))
		var back: int = int(e.get("attackerLeft", 0)) if bool(e.get("fellBack", false)) else 0
		return "; %s %d" % [Style.says(Style.who(s.name_of(att)), "lost"), sent - back] if sent - back > 0 else ""
	if s.is_human(def):
		var lost: int = int(e.get("defenderSize", 0)) - int(e.get("winnerRemaining", 0))
		return "; %s %d" % [Style.says(Style.who(s.name_of(def)), "lost"), lost] if lost > 0 else "; %s nobody" % Style.says(Style.who(s.name_of(def)), "lost")
	return ""


static func scramble_said(s: Node, e: Dictionary, rivals: String, n: int) -> String:
	## v2.9.3 (round 11, F8: "scramble" was never explained): the line says what one was, where the word is
	var how: String = ("its defenders fell, and the columns left standing turned on each other" if str(e.get("after", "")).contains("melee")
		else "it stood empty, and %s marched on it at once" % ("both" if n == 1 else "all"))
	return "%s won the scramble for %s against %s: %s." % [s.name_of(str(e.get("winnerId", ""))), s.hex_name(str(e.get("to", ""))), rivals, how]


static func melee_cost(s: Node, e: Dictionary) -> String:
	## v2.9.3: "; you lost 8": what a melee that was held cost the side at the table (the defender's men, or the
	## columns of his that went in and didn't fall back)
	var dp: String = str(e.get("defenderId", ""))
	if s.is_human(dp):
		var lost: int = int(e.get("defenderSize", 0)) - int(e.get("defenderLeft", 0))
		return "; %s %d" % [Style.says(Style.who(s.name_of(dp)), "lost"), lost] if lost > 0 else "; %s nobody" % Style.says(Style.who(s.name_of(dp)), "lost")
	var who := ""
	var lost2 := 0
	for f in e.get("fronts", []):
		var ap: String = str(f.get("attackerId", ""))
		if not s.is_human(ap):
			continue
		who = ap
		var sent: int = int(f.get("size", 0)) + int(f.get("reservesAdded", 0))
		lost2 += sent - (int(f.get("left", 0)) if bool(f.get("fellBack", false)) else 0)
	if who != "" and lost2 > 0:
		return "; %s %d" % [Style.says(Style.who(s.name_of(who)), "lost"), lost2]
	return ""


static func columns_said(s: Node, evs: Array, pid: String) -> String:
	## "Your columns: The Gate to Quarry, 6 sent, 6 came through. Docks to Quarry, 2 sent, both fell." Each column
	## the sheet sent, followed through the round: a clash on the road, then the walls; a melee's own front
	var cols: Array = []
	for e in evs:
		if str(e.get("kind", "")) == Types.EVENT_VACATED and str(e.get("playerId", "")) == pid:
			cols.append({"from": str(e["from"]), "to": str(e["to"]), "sent": int(e.get("strength", 0)), "left": int(e.get("strength", 0)), "called": 0, "seen": false})
	if cols.is_empty():
		return ""
	for e in evs:
		var k: String = str(e.get("kind", ""))
		for c in cols:
			var from: String = c["from"]
			var to: String = c["to"]
			match k:
				Types.EVENT_CLASH:
					if (str(e["hexA"]) == from and str(e["hexB"]) == to and str(e["playerA"]) == pid) or (str(e["hexB"]) == from and str(e["hexA"]) == to and str(e["playerB"]) == pid):
						c["left"] = int(e.get("winnerRemaining", 0)) if str(e["winnerId"]) == pid else 0
						c["seen"] = true
				Types.EVENT_INVASION:
					if str(e.get("attackerId", "")) == pid and str(e.get("from", "")) == from and str(e.get("to", "")) == to:
						## (v2.9.2, round 10, F3: "Pass to Keep, 9 sent: 7 fell, 2 came through" when 2 reserves had joined and
						## 4 came through: the reserves called up are said, and who came through counts them)
						c["called"] = int(e.get("reservesAdded", 0))
						if bool(e["attackerWon"]):
							c["left"] = int(e.get("winnerRemaining", 0))
						else:
							c["left"] = int(e.get("attackerLeft", 0)) if bool(e.get("fellBack", false)) else 0
							c["back"] = bool(e.get("fellBack", false))
						c["seen"] = true
				Types.EVENT_MELEE, Types.EVENT_SCRAMBLE:
					if str(e.get("to", "")) == to:
						for f in e.get("fronts", []):
							if str(f.get("attackerId", f.get("playerId", ""))) != pid:
								continue
							var ids: Array = f.get("fromIds", [f.get("from", "")])
							if str(f.get("from", "")) == from and ids.size() <= 1:
								c["left"] = int(f.get("left", 0))
								c["back"] = bool(f.get("fellBack", false)) ## (v2.11: "2 came through" at Crest, which held: they had come home)
								c["seen"] = true
							elif ids.has(from):
								## v2.9.3 (the second Capital-war player: "Throne to Keep, all 3 fell; Vale to Keep, 1 fell, 1 came
								## through" when both stood together in the scramble after the melee and all 4 fell): a front of
								## his columns joined shares out its survivors, the columns in the order they joined
								var pool: int = int(f.get("left", 0))
								for id2 in ids:
									for c2 in cols:
										if str(c2["to"]) == to and str(c2["from"]) == str(id2):
											var keep: int = mini(int(c2["left"]), pool)
											c2["left"] = keep
											c2["back"] = bool(f.get("fellBack", false))
											c2["seen"] = true
											pool -= keep
	var said: Array = []
	for c in cols:
		var sent: int = int(c["sent"]) + int(c["called"])
		var left: int = clampi(int(c["left"]), 0, sent)
		var fate: String
		if bool(c.get("back", false)) and left > 0:
			## v2.9.3 (the release-candidate run's hotseat player: "7 sent: 3 fell, 4 came through" beside "Bert held Pass
			## against Anna … (4 fell back to Peak)": a column beaten off didn't come through, it came home)
			var home: String = s.hex_name(str(c["from"]))
			fate = ("%d fell, %d fell back to %s" % [sent - left, left, home]) if left < sent else ("all fell back to %s" % home)
		elif left == sent:
			fate = "all %d came through" % sent if sent > 2 else ("both came through" if sent == 2 else "he came through")
		elif left == 0:
			fate = "all %d fell" % sent if sent > 2 else ("both fell" if sent == 2 else "he fell")
		else:
			fate = "%d fell, %d came through" % [sent - left, left]
		var how: String = ("%d sent" % int(c["sent"])) if int(c["called"]) == 0 else ("%d sent and %d reserve%s called up" % [int(c["sent"]), int(c["called"]), "" if int(c["called"]) == 1 else "s"])
		said.append("%s to %s, %s: %s" % [s.hex_name(str(c["from"])), s.hex_name(str(c["to"])), how, fate])
	return "%s columns: " % Style.owns(s.name_of(pid), true) + "; ".join(said) + "."


static func fortune_said(s: Node, evs: Array) -> Array:
	## [[line, his]]: every exchange thrown again on Fortune's favour this round, named with the land
	var out: Array = []
	for e in evs:
		## (the attacker's calls, the defender's, and each front's of a melee: whoever spent it)
		var calls: Array = []
		for key in ["calls", "defCalls"]:
			if typeof(e.get(key, [])) == TYPE_ARRAY:
				calls.append_array(e.get(key, []))
		if typeof(e.get("fronts", [])) == TYPE_ARRAY:
			for f in e.get("fronts", []):
				if typeof(f) == TYPE_DICTIONARY and typeof(f.get("calls", [])) == TYPE_ARRAY:
					calls.append_array(f.get("calls", []))
		for c in calls:
			if str((c as Dictionary).get("call", "")) != "F":
				continue
			var by: String = str(c.get("by", ""))
			var land: String = s.hex_name(str(e.get("to", e.get("terrId", ""))))
			out.append(["%s on Fortune's favour at %s: an exchange thrown again." % [Style.says(s.name_of(by), "called"), land], s.is_human(by)])
	return out


static func _fought(won_at: Dictionary, e: Dictionary) -> void:
	var to: String = str(e.get("to", ""))
	if not won_at.has(to):
		won_at[to] = []
	(won_at[to] as Array).append(e)


static func grew_said(s: Node, e: Dictionary, def: String) -> String:
	## v2.9.3: " (3 there when the orders were written; Governor Quill put in 3 more)": an assault's land held more when the
	## battle came than the orders saw (the battlefield's first line says it since v2.8.4, J3; a skipped battle never did)
	var pw: Variant = s.get("pre_world")
	if pw == null or (pw as Types.World).get_territory(str(e.get("to", ""))) == null:
		return ""
	var was: int = (pw as Types.World).get_territory(str(e.get("to", ""))).held()
	var now: int = int(e.get("defenderSize", 0))
	if was < 0 or was >= now:
		return ""
	## v2.11 (round eleven: "Captain Oren put in 1 more", who had put in 2 and marched one off): what he put in is his sheet's
	var put: int = now - was
	for sh in (s.get("round_sheets") if s.get("round_sheets") is Array else []):
		if str(sh.player_id) == def:
			put = maxi(put, int(sh.placements.get(str(e.get("to", "")), 0)))
	if put > now - was:
		return " (%d there when the orders were written; %s put in %d, and %d had gone by the battle)" % [was, Style.who(s.name_of(def)), put, put - (now - was)]
	return " (%d there when the orders were written; %s put in %d more)" % [was, Style.who(s.name_of(def)), now - was]


static func taken_said(s: Node, fights: Array, who: String, prev: String) -> String:
	## ", 6 against 4": the numbers of the fight in which `who` took a land from `prev` this round (the last one
	## between them), or "" when none was fought. A melee counts all his columns, and names the others who
	## stormed it with him: ", 6 against 4, with Captain Oren's 3 storming it too".
	for i in range(fights.size() - 1, -1, -1):
		var e: Dictionary = fights[i]
		match str(e.get("kind", "")):
			Types.EVENT_INVASION:
				if str(e.get("attackerId", "")) == who and str(e.get("defenderId", "")) == prev:
					## (v2.9.2, round 10, F3: "took Oasis 9 against 6" beside "Cape to Oasis, 8 sent": the ninth was a reserve
					## the officers called up from Cape; said where it came from)
					var called: int = int(e.get("reservesAdded", 0))
					var whence: String = ""
					if called > 0:
						var fr: Array = []
						for rv in e.get("reserves", []):
							if not fr.has(s.hex_name(str(rv.get("from", "")))):
								fr.append(s.hex_name(str(rv.get("from", ""))))
						whence = " (%d marched, and %s called up from %s)" % [int(e.get("attackerSize", 0)), Style.plural(called, "reserve"), " and ".join(PackedStringArray(fr)) if not fr.is_empty() else s.hex_name(str(e.get("from", "")))]
					## v2.9.3 (the release-candidate run's Secret-orders player: 17 sent at "3 in Sound", 10 fell, "the report
					## doesn't say how"): Quill had put 3 more in before the battle. The battlefield's first line says so
					## (v2.8.4, J3); a skipped battle never showed it, so the report says it too
					var grew: String = grew_said(s, e, prev)
					return ", %d against %d%s%s" % [int(e.get("attackerSize", 0)) + called, int(e.get("defenderSize", 0)), whence, grew]
			Types.EVENT_SPOILS:
				var a: String = str(e.get("playerA", ""))
				var b: String = str(e.get("playerB", ""))
				if str(e.get("winnerId", "")) == who and (a == prev or b == prev):
					return ", %d against %d" % [int(e.get("sizeA", 0)) if a == who else int(e.get("sizeB", 0)), int(e.get("sizeB", 0)) if a == who else int(e.get("sizeA", 0))]
			Types.EVENT_MELEE:
				if str(e.get("defenderId", "")) != prev:
					continue
				var men := {}
				var order: Array = []
				for f in e.get("fronts", []):
					var ap: String = str(f.get("attackerId", ""))
					if not men.has(ap):
						men[ap] = 0
						order.append(ap)
					men[ap] = int(men[ap]) + int(f.get("size", 0)) + int(f.get("reservesAdded", 0))
				if not men.has(who):
					continue
				var others: Array = []
				for ap in order:
					if ap != who:
						others.append("%s %d" % [Style.owns(s.name_of(ap)), int(men[ap])])
				var also := ""
				if not others.is_empty():
					var them: String = str(others[0]) if others.size() == 1 else ", ".join(others.slice(0, others.size() - 1)) + " and " + str(others[-1])
					also = ", with %s storming it too" % them
				return ", %d against %d%s" % [int(men[who]), int(e.get("defenderSize", 0)), also]
	return ""


func _join(names: Array) -> String:
	if names.size() == 1:
		return names[0]
	return ", ".join(names.slice(0, names.size() - 1)) + " and " + str(names[-1])


func _standings() -> Control:
	var s = session
	var g := GridContainer.new()
	g.name = "Standings"
	## v2.9.1 (round 9, F: "Next income" on the final reckoning, with no round to come): the column only while
	## there is a next round
	var heads: Array = ["Commander", "Score", "Change", "Lands", "Armies"]
	if s.winner == "":
		heads.append("Next income")
	g.columns = heads.size()
	g.add_theme_constant_override("h_separation", 22)
	g.add_theme_constant_override("v_separation", 4)
	for h in heads:
		var hl: Label = Style.label(h, 16, Style.GOLD, "bold")
		if h == "Score":
			## v2.8.2 (a first-time player, 9 Dec, round 2: "how is Score counted?")
			hl.name = "ScoreHead"
			hl.text = "Score ⓘ"
			hl.mouse_filter = Control.MOUSE_FILTER_STOP
			## v2.8.5 (K7, a second-evening player): the engine's tooltip opened under the pointer, across the table's
			## first row, the leader's. The rule now opens above the table, clear of every row
			hl.set_meta("said", score_said(s.map))
			hl.mouse_entered.connect(func(): _score_note(hl, true))
			hl.mouse_exited.connect(func(): _score_note(hl, false))
		g.add_child(hl)
	var prev: Dictionary = s.history[s.history.size() - 2]["score"] if s.history.size() >= 2 else {}
	for r in s.standings():
		var col: Color = Style.seat_color(r["id"]).lightened(0.35) if r["alive"] else Style.MUTED
		g.add_child(Style.label(("%s" % r["name"]) + ("" if r["alive"] else "  (out)"), 19, col, "bold"))
		g.add_child(Style.label("%d" % r["score"], 19, Style.CREAM, "display"))
		var d: int = int(r["score"]) - int(prev.get(r["id"], r["score"]))
		g.add_child(Style.label(("+%d" % d) if d > 0 else ("%d" % d if d < 0 else "–"), 18, Style.GOOD if d > 0 else (Style.CRIMSON.lightened(0.3) if d < 0 else Style.MUTED), "bold"))
		g.add_child(Style.label("%d" % r["lands"], 18, Style.CREAM))
		g.add_child(Style.label("%d" % r["armies"], 18, Style.CREAM))
		if s.winner == "":
			g.add_child(Style.label("%d" % r["income"] if r["alive"] else "–", 18, Style.CREAM))
	return g


var score_note: PanelContainer = null ## v2.8.5 (K7): the score's rule, shown above the standings


func _score_note(head: Control, on: bool) -> void:
	if not on:
		if score_note != null:
			score_note.visible = false
		return
	if score_note == null:
		score_note = PanelContainer.new()
		score_note.name = "ScoreNote"
		score_note.top_level = true
		score_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
		score_note.add_theme_stylebox_override("panel", Style.flat(Color(Style.INK, 0.96), Style.GOLD, 1, 6, 10))
		var l := Style.label(score_said(session.map) if session != null else SCORE_SAID, 16, Style.CREAM)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(460, 0)
		score_note.add_child(l)
		add_child(score_note)
	score_note.visible = true
	score_note.reset_size()
	var table: Control = head.get_parent()
	score_note.global_position = note_at(table.get_global_rect(), head.get_global_rect(), score_note.size, get_viewport_rect())


static func note_at(table: Rect2, head: Rect2, note: Vector2, view: Rect2) -> Vector2:
	## above the table, from the header's left; no room above: beside it, right or left; else under it. Never over a row
	var x: float = clampf(head.position.x, view.position.x, maxf(view.position.x, view.end.x - note.x))
	var y: float = table.position.y - note.y - 6.0
	if y >= view.position.y:
		return Vector2(x, y)
	if table.end.x + 10.0 + note.x <= view.end.x:
		return Vector2(table.end.x + 10.0, table.position.y)
	if table.position.x - 10.0 - note.x >= view.position.x:
		return Vector2(table.position.x - 10.0 - note.x, table.position.y)
	return Vector2(x, table.end.y + 6.0)
