## The end of the war, as a ceremony (v2.7): who won and how, in the war's own words; what was said over
## it; the standings in plain words and the lands-over-time chart; the war told in a few lines, and played
## back on the map round by round (game/ui/chronicle.gd); and what it leaves behind: the decorations it
## earned, pinned on, a promotion when the rank changes (game/core/career.gd), and a posting's medal on
## the Marshal's Road. Then the way on: play again, a rematch on the same lands, the service record.
extends Control

const Style := preload("res://game/core/style.gd")
const AssetHooks := preload("res://game/core/asset_hooks.gd") ## v2.8.8: the hooks for assets in review
const Career := preload("res://game/core/career.gd")
const Chronicle := preload("res://game/ui/chronicle.gd")
const Medal := preload("res://game/ui/medal.gd")
const RankBadge := preload("res://game/ui/rank_badge.gd")
const ServiceRecord := preload("res://game/ui/service_record.gd")
const Lines := preload("res://game/core/lines.gd")
const Recap := preload("res://game/ui/recap.gd")
const Victory := preload("res://engine/victory.gd")
const MapLib := preload("res://engine/map.gd")
const GazettePage := preload("res://game/ui/war_gazette_page.gd")
const CrownMoments := preload("res://game/ui/crown_moments.gd")
const ObjectiveFacts := preload("res://game/ui/objective_facts.gd")

const TOUR := "res://game/tour/tour.gd"
const TOUR_SCREEN := "res://game/ui/tour_screen.gd"
const SHOWN := 6 ## decorations pinned on the ending; the rest wait in the service record

signal again_pressed
signal menu_pressed

var session: Node
var career: Dictionary = {} ## what Career.war_ended said for this war ({} for an all-AI war, or one not over)
var road: Dictionary = {} ## what Tour.war_ended said ({} unless the war was a posting)
var road_given: Dictionary = {} ## a probe's own Road result, used in place of asking the Road (tools/shots/v27r.gd)
var told: Array = [] ## the chronicle's lines
var film: Control ## the map played back, while it is open
var gazette: Control ## v2.10: the war's front page, while it is open
var said: Array = [] ## [[who, text]] the closing words printed under the headline
var _an: Dictionary = {}
var _tweens: Array = []
var _faces: Array = []


func show_result() -> void:
	for c in get_children():
		remove_child(c) ## (out of the tree at once: the new ending's parts take their names, not "@Control@…")
		c.queue_free()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_tweens.clear()
	_shown_ms = Time.get_ticks_msec()
	picture_veil = null
	film = null
	gazette = null
	var s = session
	var humans_won: bool = s.is_human(s.winner)
	var any_human := false
	for seat in s.seats:
		if seat["kind"] == "human":
			any_human = true
	var over: bool = str(s.winner) != ""
	## v2.7: what the war leaves behind is counted the once, when it is over (an older probe shows this mid-war)
	## (the Road's medal written before the war is counted, so the rank it ends at has it in it: RV-009 F3)
	var both: Array = Career.war_and_road(s, func() -> Dictionary: return road_given if not road_given.is_empty() else _road_result()) if over else [{}, {}]
	career = both[0]
	road = both[1]
	_an = Career.annals(s)
	told = Chronicle.lines(s, _an)
	_hush_faces()
	## v1.9: the victory (or defeat) painting breathes behind the tally
	var good: bool = humans_won or not any_human or medal_led()
	var art: Control = load("res://game/ui/living_painting.gd").new()
	art.name = "Backdrop"
	## (v2.8.8: a Capital war's and a Secret Orders war's own ending once installed: asset_hooks.gd)
	var ending: Array = AssetHooks.ending(str((s.config as Dictionary).get("victory", "")), good, str((s.outcome() as Dictionary).get("how", "")) if s.has_method("outcome") else "")
	art.setup(str(ending[0]), str(ending[1]), Color(0.55, 0.55, 0.6))
	add_child(art)
	var shade := ColorRect.new()
	shade.name = "Shade"
	shade.color = Color(0.01, 0.02, 0.04, 0.36) ## (v2.10: 0.55 left the endings' paintings all but black behind the panels)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for side in ["left", "right"]:
		m.add_theme_constant_override("margin_" + side, 30)
	for side in ["top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 14)
	add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	m.add_child(v)
	var head: String
	## v2.7 (the tour lane): a posting can give its medal for a task done in a war lost (the pass held, the
	## Crown kept). Then the ending leads with the medal, not the defeat
	var medal_first: bool = medal_led()
	if s.winner == "":
		head = "The war ends"
	elif medal_first:
		head = "%s for %s" % [str(road["medal"]).capitalize(), str(road.get("name", "the posting"))]
	elif humans_won:
		head = "Victory for %s!" % Style.who(worn_name(str(s.winner), s.name_of(s.winner), true))
	else:
		head = "%s the war" % Style.says(s.name_of(s.winner), "wins")
	var t := Style.label(head, 48, Style.GOLD if medal_first else Style.CREAM, "display")
	t.name = "Headline"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_constant_override("outline_size", 10)
	t.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	v.add_child(t)
	var how_line: String = how_words()
	if medal_first:
		how_line += " Your task was done all the same."
	var sub := Style.label(how_line, 22, Style.PARCH, "italic")
	sub.name = "How"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(sub)
	## v2.7 (the director's review of Dad's first hour): the closing words were heard and never seen
	said = closing_words(any_human)
	if not said.is_empty():
		v.add_child(_said_row())

	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 16)
	v.add_child(row)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 1.3
	left.add_theme_constant_override("separation", 10)
	row.add_child(left)
	left.add_child(_standings())
	left.add_child(_chart_panel())
	## (v2.7: the honours under the chart and the chronicle the full height beside them: at Large text a strip
	## of its own across the bottom pushed the buttons off the screen and cut the chronicle short)
	if over and not career.is_empty():
		left.add_child(_honours())
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 10)
	row.add_child(right)
	if not road.is_empty():
		right.add_child(_posting_panel())
	## v2.7: a Capital war's crowns and who holds them; a Secret orders war's orders, every one opened
	var claim: Control = _crowns_panel() if over else null
	if claim == null and over:
		claim = _orders_panel()
	if claim != null:
		right.add_child(claim)
	right.add_child(_chronicle_panel())
	var btns := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 14)
	for spec in way_on():
		var b := Style.button(str(spec[0]), spec[1], 230, 21)
		b.custom_minimum_size.y = 54
		if spec.size() > 2:
			b.tooltip_text = str(spec[2])
		btns.add_child(b)
	v.add_child(btns)
	visible = true
	## v2.9.1 (round 9, F: "for a few seconds the results panel was half-transparent over the board, with the map,
	## tokens and advisor bar all showing through"): the painting and its shade cover the war from the first frame;
	## only the tally fades in over them
	content = m
	m.modulate.a = 0.0
	## (the fade in is the ceremony's too: finish() brings it to its end with the rest, so a click while it fades
	## settles the whole ending at once)
	var fade := create_tween()
	fade.tween_property(m, "modulate:a", 1.0, 0.6)
	_tweens.append(fade)
	if over and str(Settings.get_value("motion", "all")) != "off":
		_picture_first(shade, [row, btns])
	set_process(true)


const PICTURE_S := 2.6 ## v2.11: how long the ending's painting has the screen, the headline over it, before the tally
var picture_veil: Control ## up while it does (null after): a click anywhere on it brings the tally in


func _picture_first(shade: ColorRect, parts: Array) -> void:
	## v2.11 (the director, 22 Dec: each way a war ends has its own painting now, and the panels hid all of it but a strip):
	## the painting alone under the headline for a moment, undimmed; then its shade falls and the tally comes in, and only
	## then does the ceremony (the chronicle's lines, the medals) begin. Set to Still paintings, all of it is there at once
	var dark: float = shade.color.a
	shade.color.a = 0.06
	var art: Control = get_node_or_null("Backdrop")
	if art != null:
		art.modulate = Color(1.7, 1.7, 1.56) ## (its tint under the tally is about half: whole light for its moment)
	for c in parts:
		(c as Control).modulate.a = 0.0
	var waiting: Array = _tweens.slice(0, _tweens.size() - 1) ## (all but the headline's own fade)
	for tw in waiting:
		if tw != null and tw.is_valid():
			tw.pause()
	picture_veil = Control.new()
	picture_veil.name = "Picture"
	picture_veil.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	picture_veil.mouse_filter = Control.MOUSE_FILTER_STOP ## (the buttons under it are not there yet)
	picture_veil.set_meta("shown", Time.get_ticks_msec())
	picture_veil.set_meta("end", func():
		for tw2 in waiting:
			if tw2 != null and tw2.is_valid():
				tw2.play()
		_shown_ms = Time.get_ticks_msec()
		var come := create_tween().set_parallel(true)
		come.tween_property(shade, "color:a", dark, 0.5)
		if art != null and is_instance_valid(art):
			come.tween_property(art, "modulate", Color.WHITE, 0.5)
		for c2 in parts:
			come.tween_property(c2, "modulate:a", 1.0, 0.5)
		_tweens.append(come))
	picture_veil.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			end_picture())
	add_child(picture_veil)
	_shown_ms = 0


func end_picture() -> void:
	if picture_veil == null or not is_instance_valid(picture_veil):
		return
	var v: Control = picture_veil
	picture_veil = null
	(v.get_meta("end") as Callable).call()
	v.queue_free()


# ================================================================ the words

func how_words() -> String:
	## how the war was won, in a sentence under the headline: from the session's own account (outcome().how) for all
	## five ways a war ends, a claim held through a round said as one (game/ui/chronicle.gd `how_said`)
	return Chronicle.how_said(session)


func closing_words(any_human: bool) -> Array:
	## what is said over the ending (game_screen.gd `_game_over_voice` speaks the same lines a moment
	## later; Lines keeps the take it picks for both): the winner's boast when a rival won, then the
	## advisor to the table
	var s = session
	var out: Array = []
	if str(s.winner) == "":
		return out
	var w: String = str(s.winner)
	var who: String = str(s.seat(w).get("portrait", ""))
	if not s.is_human(w) and Lines.has(who, "victory"):
		out.append([w, Lines.text(who, "victory")])
		if any_human and Lines.has("advisor", "defeat"):
			out.append(["advisor", Lines.text("advisor", "defeat")])
	elif s.is_human(w) and Lines.has("advisor", "victory"):
		out.append(["advisor", Lines.text("advisor", "victory")])
	elif any_human and Lines.has("advisor", "defeat"):
		out.append(["advisor", Lines.text("advisor", "defeat")])
	return out


func _said_row() -> Control:
	var box := VBoxContainer.new()
	box.name = "Said"
	box.add_theme_constant_override("separation", 0)
	for pair in said:
		var who: String = str(pair[0])
		var by: String = "your advisor" if who == "advisor" else str(session.name_of(who))
		var l := Style.label("“%s”  —  %s" % [str(pair[1]), by], 18, Style.CREAM if who == "advisor" else Style.seat_color(who).lightened(0.55), "italic")
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_constant_override("outline_size", 6)
		l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
		box.add_child(l)
	return box


func way_on() -> Array:
	## [[words, what it does, (tooltip)]], the first the one a player most likely wants
	var s = session
	var cfg: Dictionary = s.config
	var out: Array = []
	var main_node: Node = _main()
	if bool(cfg.get("tutorial", false)):
		## v2.7 (the review of Dad's first hour): after the tutorial, the real thing comes first
		## v2.8 (the tour lane, Alex's ask): a tutorial won is First Command won on the Road, so the Road leads on
		if not road.is_empty() and str(road.get("medal", "")) != "" and main_node != null and (main_node.has_method("show_tour") or ResourceLoader.exists(TOUR_SCREEN)):
			out.append(["On to the Road", func(): _go_road(), "The Marshal's Road: First Command is yours, and the next postings are open"])
		out.append(["Now a real war", func(): _go_setup(), "Choose a map and your rivals"])
		out.append(["Play the tutorial again", func(): again_pressed.emit()])
	elif not road.is_empty() or typeof(cfg.get("tour")) == TYPE_DICTIONARY:
		if main_node != null and (main_node.has_method("show_tour") or ResourceLoader.exists(TOUR_SCREEN)):
			out.append(["Back to the Road", func(): _go_road(), "The Marshal's Road: your postings"])
		out.append(["Fight it again", func(): again_pressed.emit(), "The same posting, from the start"])
	else:
		out.append(["Play again", func(): again_pressed.emit(), "The same table and rules, a new deal"])
		out.append(["Rematch", func(): _rematch(), "The same table on the same lands: the deal (and the dice's first throws) as they were"])
	if not career.is_empty() and not bool(career.get("table", false)):
		out.append(["Service record", func(): _go_record()])
	out.append(["Main menu", func(): menu_pressed.emit()])
	return out


func _sentence(t: String) -> String:
	return t if t.ends_with(".") else t + "."


# ================================================================ the table and the chart

var content: Control ## v2.9.1: the tally over the painting (it fades in; the painting doesn't)


func worn_name(pid: String, name: String, prose: bool = false) -> String:
	## v2.8: the player's rank before their name, the rank the war was fought at (the promotion is the plate's to tell).
	## Only the record's own player, at a war that isn't their first, on their own save slot (Career.on: never a probe's)
	if career.is_empty() or bool(career.get("table", false)) or bool(career.get("first", false)) or not Career.on():
		return name
	if pid != Career.player_of(session) or (career.get("rank_before", {}) as Dictionary).is_empty():
		return name
	if prose and name.strip_edges().to_lower() == "you":
		return name
	return Career.worn(name, rank_shown(career, not prose))


static func rank_shown(rec: Dictionary, now: bool) -> Dictionary:
	## v2.9.1 (round 9, F: "my row in Final Standings says Captain (you), while the same screen says I was promoted to
	## MAJOR"): the standings wear the rank the war ends at; the prose (the headline) the rank it was fought at
	var after: Dictionary = rec.get("rank_after", {})
	if now and not after.is_empty():
		return after
	return rec.get("rank_before", {})


func _standings() -> Control:
	var s = session
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Style.panel_box(14))
	panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 6)
	panel.add_child(lv)
	lv.add_child(Style.label("Final standings", 22, Style.GOLD, "display"))
	## v2.7 (the review): plain words, and in the tutorial's two-seat war only what a first war needs
	var short: bool = bool(s.config.get("tutorial", false)) or s.seats.size() <= 2
	var cols: Array = ["", "Commander", "Points", "Lands taken", "Walked into", "Battles won", "The dice"]
	if short:
		cols = ["", "Commander", "Points", "Lands taken", "Battles won"]
	## v2.11 (a Capital war won with 6 points over 17, and no crowns in the table): what decided it stands first
	var cr: Array = ObjectiveFacts.crowns(s)
	if not cr.is_empty():
		cols.insert(2, "Crowns")
		cols.erase("Walked into")
	var g := GridContainer.new()
	g.name = "Standings"
	g.columns = cols.size()
	g.add_theme_constant_override("h_separation", 16)
	g.add_theme_constant_override("v_separation", 3)
	var tips := {
		"Crowns": "The capitals held as the war ended: the most of them wins a Capital war's last round.",
		"Points": "A point for every land held, and each region's bonus once it is all yours.",
		"Lands taken": "Lands taken from another commander, or from nobody, over the whole war.",
		"Walked into": "Lands taken in the round their own commander marched men out of them.",
		"Battles won": "Battles won, of the battles that commander fought: a battle between two commanders is in both their counts, one against the neutral lands in one.",
		"The dice": "Did the dice give a commander more battles than the odds said, or fewer?",
	}
	for h in cols:
		var hl := Style.label(h, 15, Style.GOLD, "bold")
		if tips.has(h):
			hl.tooltip_text = tips[h]
			hl.mouse_filter = Control.MOUSE_FILTER_PASS
		g.add_child(hl)
	var place := 1
	## v2.10: the winner heads the table, whatever the points say (a war won by a claim ranked its winner second)
	for r in CrownMoments.winner_first(s.standings(), str(s.winner)):
		var st: Dictionary = s.stats.get(r["id"], {})
		var col: Color = Style.seat_color(r["id"]).lightened(0.35)
		g.add_child(Style.label("%d." % place, 18, Style.PARCH, "display"))
		var nm := Style.label(worn_name(str(r["id"]), str(r["name"])) + ("" if r["alive"] else " (out)"), 18, col, "bold")
		nm.name = "Name_" + str(r["id"])
		nm.clip_text = true
		nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		nm.custom_minimum_size = Vector2(120, 0)
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sets: int = int(st.get("sets", 0))
		nm.tooltip_text = "%s\n%s turned in." % [str(r["name"]), Style.plural(sets, "set of cards", "sets of cards")] if sets > 0 else str(r["name"])
		nm.mouse_filter = Control.MOUSE_FILTER_PASS
		g.add_child(nm)
		if not cr.is_empty():
			g.add_child(Style.label("%d" % ObjectiveFacts.held(cr, str(r["id"])).size(), 18, Style.GOLD, "display"))
		g.add_child(Style.label("%d" % r["score"], 18, Style.CREAM, "display"))
		g.add_child(Style.label("%d" % int(st.get("captures", 0)), 17, Style.CREAM))
		if not short and cr.is_empty():
			g.add_child(Style.label("%d" % int(st.get("walkins", 0)), 17, Style.CREAM))
		g.add_child(Style.label("%d of %d" % [int(st.get("won", 0)), int(st.get("battles", 0))], 17, Style.CREAM))
		if not short:
			g.add_child(_dice(str(r["id"])))
		place += 1
	lv.add_child(g)
	## v2.9.1 (round 8, F6): "Battles won 5 of 8 / 4 of 8" read as nine wins of eight battles. Each count is that
	## commander's own; in a two-commander war the line under them says how they add up
	var bl: String = Career.battles_said(s, Career.annals(s).get("rounds", [])) if s.seats.size() == 2 else ""
	if bl != "":
		var bll := Style.label(bl, 14, Style.PARCH, "italic")
		bll.name = "BattlesLine"
		bll.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bll.custom_minimum_size = Vector2(200, 0)
		lv.add_child(bll)
	var key := Style.label("Points: a land each, and a region's bonus once all of it is yours." + ("" if short else " The dice: kinder or crueller than the odds."), 14, Style.MUTED, "italic")
	key.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	key.custom_minimum_size = Vector2(200, 0)
	lv.add_child(key)
	return panel


func _crowns_panel() -> Control:
	## a Capital war's crowns as the war ended: where each stands, whose it was, who holds it now ({} -> null)
	var s = session
	var cr: Dictionary = s.crowns() if s.has_method("crowns") else {}
	if (cr.get("crowns", []) as Array).is_empty():
		return null
	var panel := PanelContainer.new()
	panel.name = "Crowns"
	panel.add_theme_stylebox_override("panel", Style.panel_box(14))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	panel.add_child(v)
	var top := HBoxContainer.new()
	var title := Style.label("The crowns", 22, Style.GOLD, "display")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	top.add_child(Style.label("%d of them make a claim" % int(cr.get("need", 0)), 15, Style.MUTED, "italic"))
	v.add_child(top)
	var g := GridContainer.new()
	g.name = "CrownList"
	g.columns = 2
	g.add_theme_constant_override("h_separation", 18)
	g.add_theme_constant_override("v_separation", 0)
	v.add_child(g)
	for c in cr["crowns"]:
		var home: String = str(c.get("home", ""))
		var holder: String = str(c.get("holder", ""))
		var whose: String
		if holder == "" or not s.world.players.has(holder):
			whose = "nobody's now"
		elif holder == home:
			var nm: String = Chronicle.short_name(s, home)
			whose = "still yours" if Style.who(nm) == "you" else "still %s's" % nm
		else:
			whose = "held by %s" % Style.who(Chronicle.short_name(s, holder))
		var l := Style.label("♛ %s, %s crown: %s" % [s.hex_name(str(c["land"])), Style.owns(Chronicle.short_name(s, home)), whose], 15,
			Style.seat_color(holder).lightened(0.45) if holder != "" and s.world.players.has(holder) else Style.MUTED, "bold" if holder == str(s.winner) else "body")
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(180, 0)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g.add_child(l)
	return panel


func _orders_panel() -> Control:
	## a Secret orders war: every commander's sealed order, opened at the end, ticked off as far as it got (null in
	## any other war; contract 2: orders_of)
	var s = session
	var opened: Array = []
	if s.has_method("orders_of"):
		for seat in s.seats:
			var o: Dictionary = s.orders_of(str(seat["id"]))
			if not o.is_empty() and str(o.get("text", "")) != "":
				opened.append([str(seat["id"]), o])
	if opened.is_empty():
		return null
	var panel := PanelContainer.new()
	panel.name = "Orders"
	panel.add_theme_stylebox_override("panel", Style.panel_box(14))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	panel.add_child(v)
	v.add_child(Style.label("The sealed orders, opened", 22, Style.GOLD, "display"))
	var g := GridContainer.new()
	g.name = "OrderList"
	g.columns = 2
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 2)
	v.add_child(g)
	for pair in opened:
		var pid: String = str(pair[0])
		var o2: Dictionary = pair[1]
		var done: bool = bool(o2.get("complete", false)) or (int(o2.get("of", 0)) > 0 and int(o2.get("done", 0)) >= int(o2.get("of", 0)))
		var won: bool = pid == str(s.winner) and done
		var mark := Style.label("✔" if done else "✘", 15, Style.GOOD if done else Style.MUTED, "bold")
		mark.name = "Mark"
		g.add_child(mark)
		var how_far: String = "carried out" if won else ("done" if done else "%d of %d" % [int(o2.get("done", 0)), int(o2.get("of", 0))])
		var line := Style.label("%s, %s: “%s”  (%s)" % [Style.who(Chronicle.short_name(s, pid), true), str(o2.get("title", "")), whose_capital(s, pid, order_words(str(o2["text"]))) + _was_said(s, o2), how_far], 15,
			Style.GOOD if done else Style.seat_color(pid).lightened(0.5), "bold" if won else "body")
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.custom_minimum_size = Vector2(200, 0)
		line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.tooltip_text = str(o2["text"])
		line.mouse_filter = Control.MOUSE_FILTER_PASS
		g.add_child(line)
	return panel


static func _was_said(s: Node, o: Dictionary) -> String:
	## v2.11 (a player who held The Reckoning all war found another man's order against their name): the order this one replaced
	if str(o.get("was", "")) != "break":
		return ""
	return " Dealt when %s fell to another; first, The Reckoning: take %s capital." % [s.name_of(str(o.get("rival", ""))), Style.owns(s.name_of(str(o.get("rival", ""))))]


static func order_words(text: String) -> String:
	## an order in the packet's own words, as the ending opens it: the order itself (a replaced one's new orders),
	## its first sentence, and without the "as a round ends" every order shares
	var t: String = text
	var k: int = t.find("New orders: ")
	if k >= 0:
		t = t.substr(k + 12)
		t = t.substr(0, 1).to_upper() + t.substr(1)
	var dot: int = t.find(". ")
	if dot >= 0:
		t = t.substr(0, dot + 1)
	return t.replace(", as a round ends.", ".").replace(" as a round ends.", ".")


static func whose_capital(s: Node, pid: String, text: String) -> String:
	## v2.11 (round ten, of Oren's order: "Take your capital and hold it": whose?): in another commander's order, the
	## player's capital is named
	if s.world == null or s.is_human(pid) or not text.contains("your capital"):
		return text
	var rival: String = str(Victory.order_of(s.world, pid).get("rival", ""))
	var cap: String = MapLib.capital_of(s.world, s.map, rival) if rival != "" else ""
	return text.replace("your capital", "your own capital, %s," % s.hex_name(cap) if cap != "" else "your own capital")


func _dice(pid: String) -> Label:
	## v1.8: the luck ledger, in words (v2.7: "+2.1" read as a spreadsheet); the numbers stay in the tooltip
	var lk: Dictionary = session.luck_of(pid)
	var sw: float = snappedf(float(lk["swing"]), 0.1)
	if is_zero_approx(sw):
		sw = 0.0
	var word := "fair"
	var lcol: Color = Style.CREAM
	if int(lk["n"]) == 0:
		word = "—"
	elif sw >= 2.5:
		word = "blessed"
		lcol = Style.GOOD
	elif sw >= 0.75:
		word = "kind"
		lcol = Style.GOOD
	elif sw <= -2.5:
		word = "cursed"
		lcol = Style.CRIMSON.lightened(0.35)
	elif sw <= -0.75:
		word = "cruel"
		lcol = Style.CRIMSON.lightened(0.35)
	var ll := Style.label(word, 17, lcol, "bold")
	if int(lk.get("measured", 0)) > 0:
		ll.tooltip_text = "The dice's swing over %d battles, weighed exchange by exchange against the odds: %+.1f battles' worth.\n(A battle you fell back from counts for the volleys fought.)" % [int(lk["n"]), sw]
	elif int(lk["n"]) > 0:
		ll.tooltip_text = "Won %d of %d one-on-one battles; the odds said %.1f." % [int(lk["won"]), int(lk["n"]), float(lk["expected"])]
	ll.mouse_filter = Control.MOUSE_FILTER_PASS
	return ll


func _chart_panel() -> Control:
	var s = session
	var right := PanelContainer.new()
	right.add_theme_stylebox_override("panel", Style.panel_box(14))
	right.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.clip_contents = true
	var rv := VBoxContainer.new()
	right.add_child(rv)
	var ch_head := HBoxContainer.new()
	ch_head.add_theme_constant_override("separation", 8)
	var ch_title := Style.label("Lands, round by round", 22, Style.GOLD, "display")
	ch_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	## v1.10: the title never widens the panel, so every mode draws the chart at the same size
	ch_title.clip_text = true
	ch_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	ch_title.custom_minimum_size = Vector2(120, 0)
	ch_head.add_child(ch_title)
	rv.add_child(ch_head)
	var chart := _Chart.new()
	chart.session = s
	chart.size_flags_vertical = Control.SIZE_EXPAND_FILL
	chart.custom_minimum_size = Vector2(0, 110)
	## v1.6: the chart by lands, armies or score; card sets turned in are marked on it
	var modes := [["terr", "Lands", "Lands, round by round"], ["armies", "Armies", "Armies, round by round"], ["score", "Score", "Score, round by round"]]
	var chips: Array = []
	for md in modes:
		var mkey: String = md[0]
		var chip := Style.chip(md[1], func():
			chart.mode = mkey
			ch_title.text = md[2]
			for c2 in chips:
				(c2 as Button).modulate = Color(1, 1, 1, 0.55)
			chips[modes.find(md)].modulate = Color.WHITE
			chart.queue_redraw()
			Audio.sfx("click", -6.0), Style.CREAM, 14)
		chip.custom_minimum_size = Vector2(0, 34)
		if mkey == "score":
			chip.tooltip_text = Recap.score_said(session.map) ## v2.8.2; v2.9.1: this map's figure
		chip.modulate = Color.WHITE if mkey == "terr" else Color(1, 1, 1, 0.55)
		chips.append(chip)
		ch_head.add_child(chip)
	rv.add_child(chart)
	var keys: Array = []
	if not s.cash_log.is_empty():
		keys.append("▣ +N: a set of cards turned in")
	if not s.capital_log.is_empty():
		keys.append("♛ a capital taken, ringed in the captor's colour")
	if not keys.is_empty():
		var key := Style.label("    ".join(keys), 13, Style.MUTED, "italic")
		key.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rv.add_child(key)
	return right


# ================================================================ the chronicle

func _chronicle_panel() -> Control:
	var panel := PanelContainer.new()
	panel.name = "Chronicle"
	panel.add_theme_stylebox_override("panel", Style.panel_box(16))
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.custom_minimum_size = Vector2(380, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	panel.add_child(v)
	v.add_child(Style.label("The war, as it will be told", 22, Style.GOLD, "display"))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	## (the lines in a box whose bottom margin is the room the chronicle needs to come to rest on a line's top)
	var box := MarginContainer.new()
	box.name = "LinesBox"
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	var list := VBoxContainer.new()
	list.name = "Lines"
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 5)
	box.add_child(list)
	var can_film: bool = Chronicle.can_show(_an)
	_chron_scroll = scroll
	_chron_box = box
	_chron_last = null
	## (and again whenever the panel or its lines change size: the window, the text size)
	scroll.resized.connect(_refollow)
	list.resized.connect(_refollow)
	box.resized.connect(_refollow)
	var k := 0
	for l in told:
		var rn: int = int(l["round"])
		var line := _Line.new()
		line.round_n = rn
		line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_theme_constant_override("separation", 8)
		var tag := Style.label("" if str(l["kind"]) == "open" else ("—" if str(l["kind"]) == "end" else "R%d" % rn), 14, Style.GOLD, "bold")
		tag.custom_minimum_size = Vector2(30, 0)
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_child(tag)
		var words := Style.label(str(l["text"]), 17, Style.CREAM if str(l["kind"]) not in ["open", "end"] else Style.PARCH, "italic" if str(l["kind"]) in ["open", "end"] else "body")
		words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.custom_minimum_size = Vector2(200, 0)
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_child(words)
		if can_film and str(l["kind"]) != "end":
			line.tooltip_text = "See it on the map" if rn > 0 else "See the war played back from the start"
			line.clicked.connect(func(): open_film(_index_of_round(rn)))
		else:
			line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		list.add_child(line)
		## the lines are written in, one after another
		line.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_interval(0.5 + 0.16 * k)
		tw.tween_callback(_follow.bind(line))
		tw.tween_property(line, "modulate:a", 1.0, 0.4)
		_tweens.append(tw)
		k += 1
	## v2.10: the two other tellings, side by side under the lines: the map played back, and the Gazette
	var tellings := HBoxContainer.new()
	tellings.name = "Tellings"
	tellings.add_theme_constant_override("separation", 10)
	if can_film:
		var b := Style.button("▶  Watch it played back", func(): open_film(0), 0, 20)
		b.name = "Watch"
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.tooltip_text = "The map, round by round: the lands as they changed hands"
		tellings.add_child(b)
	if can_gazette():
		var g := Style.button("Read the Gazette", func(): open_gazette(), 0, 20)
		g.name = "GazetteButton"
		g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		g.tooltip_text = "The war's front page: the round it turned on, its bitterest quarrel, who the dice loved"
		tellings.add_child(g)
	if tellings.get_child_count() > 0:
		v.add_child(tellings)
	else:
		tellings.free()
	return panel


var _chron_scroll: ScrollContainer
var _chron_box: MarginContainer
var _chron_last: Control ## the newest line written


func _follow(line: Control) -> void:
	## v2.7: the chronicle follows the pen. Where its lines run past the panel (at Large text, beside a war's crowns
	## or its sealed orders), the newest one written is scrolled into sight, so the ceremony comes to rest on the
	## claim and the ending, and the opening scrolls off the top
	_chron_last = line
	_refollow()


func _refollow() -> void:
	if not is_inside_tree() or _chron_last == null:
		return
	get_tree().process_frame.connect(func(): _rest_chronicle(), CONNECT_ONE_SHOT)


func _rest_chronicle() -> void:
	## where the chronicle comes to rest with the newest line in sight: the least scroll that shows all of it, moved
	## on to the top of a line, so the line at the top of the panel is whole and not half cut off (the pre-walk's
	## 03b at Large). The box under the lines gives the room to scroll that far
	if not (is_instance_valid(_chron_scroll) and is_instance_valid(_chron_last) and is_instance_valid(_chron_box)):
		return
	var list: Control = _chron_last.get_parent()
	var view_h: float = _chron_scroll.size.y
	var need: float = _chron_last.position.y + _chron_last.size.y - view_h
	var rest := 0.0
	if need > 0.0:
		rest = need
		for c in list.get_children():
			if (c as Control).position.y >= need - 0.5:
				rest = (c as Control).position.y
				break
	var pad: int = int(ceil(maxf(0.0, rest - (list.size.y - view_h))))
	if _chron_box.get_theme_constant("margin_bottom") != pad:
		_chron_box.add_theme_constant_override("margin_bottom", pad) ## (and the box's resize rests it again)
	_chron_scroll.scroll_vertical = int(ceil(rest))


func _index_of_round(rn: int) -> int:
	var rounds: Array = _an.get("rounds", [])
	for i in rounds.size():
		if int(rounds[i]["round"]) == rn:
			return i
	return 0


func open_film(at: int = 0) -> Control:
	## the map played back (game/ui/chronicle.gd), over the ending; Esc or its button brings it back
	if film != null and is_instance_valid(film):
		return film
	finish()
	film = Chronicle.new()
	film.session = session
	film.an = _an
	film.told = told
	add_child(film)
	if at > 0:
		film.pause()
		film.show_round(at, true)
	film.closed.connect(func(): film = null)
	return film


func can_gazette() -> bool:
	## a war that is over and was fought: a round played, and its rounds kept
	return str(session.winner) != "" and (session.rounds_log as Array).size() > 0 and (_an.get("rounds", []) as Array).size() > 1


func open_gazette() -> Control:
	## v2.10 the war's front page (game/ui/war_gazette_page.gd), over the ending; Esc or its button folds it away
	if gazette != null and is_instance_valid(gazette):
		return gazette
	finish()
	gazette = GazettePage.new()
	gazette.name = "Gazette"
	gazette.session = session
	gazette.an = _an
	gazette.said = said
	add_child(gazette)
	gazette.closed.connect(func(): gazette = null)
	return gazette


# ================================================================ what the war leaves behind

func _road_result() -> Dictionary:
	## contract 3b: a posting's medal, when the war was one and the Road's file is there (v2.8: or the tutorial, which
	## the Road counts as First Command when it's won; Tour answers {} for a tutorial lost)
	if (typeof(session.config.get("tour")) != TYPE_DICTIONARY and not bool(session.config.get("tutorial", false))) or not ResourceLoader.exists(TOUR):
		return {}
	var t: Variant = load(TOUR)
	if not (t is Script):
		return {}
	for m in (t as Script).get_script_method_list():
		if str(m.get("name", "")) == "war_ended":
			var r: Variant = t.call("war_ended", session)
			return r if typeof(r) == TYPE_DICTIONARY else {}
	return {}


func _honours() -> Control:
	var panel := PanelContainer.new()
	panel.name = "Honours"
	panel.add_theme_stylebox_override("panel", Style.flat(Color(0.04, 0.05, 0.08, 0.9), Color(Style.GOLD, 0.45), 1, 8, 12))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	panel.add_child(h)
	if bool(career.get("table", false)):
		var l := Style.label("A war of the table's, and nobody's honours. The service record couldn't be written, so it isn't in it." if bool(career.get("unsaved", false))
			else "A war of the table's: it goes in the service record as fought, and nobody's honours.", 17, Style.PARCH, "italic")
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		h.add_child(l)
		return panel
	if not (career.get("rank_before", {}) as Dictionary).is_empty():
		## v2.8: the rank worn, its board beside the plate (the rank the war began at, until the promotion steps it on)
		_rank_board = RankBadge.new()
		_rank_board.name = "RankBoard"
		_rank_board.rank_id = str(career["rank_before"].get("id", "ensign"))
		_rank_board.words = false
		_rank_board.font_size = 15
		_rank_board.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(_rank_board)
	h.add_child(_rank_plate())
	var sep := ColorRect.new()
	sep.color = Color(Style.GOLD, 0.3)
	sep.custom_minimum_size = Vector2(1, 0)
	h.add_child(sep)
	var medals: Array = career.get("medals", [])
	var fresh: Array = career.get("new", [])
	var shelf := _Shelf.new()
	shelf.name = "Medals"
	shelf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(shelf)
	if medals.is_empty() and road.is_empty():
		var none := Style.label("No decoration this war. Your service record holds what each one asks.", 16, Style.MUTED, "italic")
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		none.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		none.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		shelf.add_child(none)
	## the new ones first: they are the ones pinned on
	var order: Array = []
	for id in medals:
		if fresh.has(id):
			order.append(id)
	for id in medals:
		if not fresh.has(id):
			order.append(id)
	var delay := 1.4
	if not road.is_empty():
		shelf.add_child(_road_medal(delay))
		delay += 0.6
	for id in order.slice(0, SHOWN):
		shelf.add_child(_pinned(str(id), fresh.has(id), delay))
		delay += 0.55 if fresh.has(id) else 0.25
	## as many as the shelf holds at the size the ending is drawn; the rest are counted (the shelf lays them out
	## again when the window or the text size changes)
	shelf.total = order.size() + (1 if not road.is_empty() else 0)
	shelf.more = Style.label("", 14, Style.PARCH, "italic")
	shelf.more.name = "More"
	shelf.more.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	shelf.more.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	shelf.kept = not bool(career.get("unsaved", false))
	shelf.add_child(shelf.more)
	## the count of the rest comes in once the last decoration shown is pinned on, not before them: alone in an
	## empty strip, "and 3 more" read as a mistake (the pre-walk's v23 shot, mid-ceremony)
	shelf.more.modulate.a = 0.0
	var tw_more := create_tween()
	tw_more.tween_interval(delay)
	tw_more.tween_property(shelf.more, "modulate:a", 1.0, 0.3)
	_tweens.append(tw_more)
	_promotion_at(delay)
	return panel


func medal_led() -> bool:
	## a posting's medal earned in a war the player lost: the ending leads with it
	return not road.is_empty() and str(road.get("medal", "")) != "" and str(session.winner) != "" and not session.is_human(str(session.winner))


func _posting_panel() -> Control:
	## the posting on the Road: its medal, and what each medal asked, ticked off (the tour lane's terms)
	var panel := PanelContainer.new()
	panel.name = "Posting"
	panel.add_theme_stylebox_override("panel", Style.panel_box(14))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	panel.add_child(v)
	var medal: String = str(road.get("medal", ""))
	var was: String = str(road.get("was", ""))
	var best: String = str(road.get("best", medal))
	var top := HBoxContainer.new()
	var title := Style.label(str(road.get("name", "The posting")), 22, Style.GOLD, "display")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.clip_text = true
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	top.add_child(title)
	var verdict: String = "no medal this time" if medal == "" else medal.capitalize()
	if medal != "" and was != "" and was != medal and best == medal:
		verdict += ", up from %s" % was.capitalize()
	elif medal != "" and best != "" and best != medal:
		verdict += " (you hold %s)" % best.capitalize()
	elif medal == "" and best != "":
		verdict += " (you hold %s)" % best.capitalize()
	top.add_child(Style.label(verdict, 17, Style.CREAM if medal != "" else Style.MUTED, "bold"))
	v.add_child(top)
	for tm in road.get("terms", []):
		var met: bool = bool(tm.get("met", false))
		var line := Style.label(term_said(tm), 15, Style.GOOD if met else Style.MUTED, "bold" if met else "body")
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.custom_minimum_size = Vector2(200, 0)
		v.add_child(line)
	var news: Array = []
	if bool(road.get("baton", false)):
		news.append("The Marshal's Road is walked to its end. The baton is yours.")
	var names: Array = []
	for id in road.get("opened", []):
		names.append(_posting_name(str(id)))
	if not names.is_empty():
		news.append(("A new posting opens on the Road: %s." if names.size() == 1 else "New postings open on the Road: %s.") % ", ".join(PackedStringArray(names)))
	## (the Road says when its file couldn't be written, RV-009 F2: the medal earned in this war isn't kept, and
	## nothing it would have opened or finished is claimed)
	var unkept: bool = bool(road.get("unsaved", false))
	if unkept:
		news = ["The Road couldn't be written, so this medal isn't kept, and nothing opens on it yet."]
	if not news.is_empty():
		var nl := Style.label(" ".join(PackedStringArray(news)), 15, Style.PARCH if unkept else Style.GOLD, "italic")
		nl.name = "RoadNews"
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nl.custom_minimum_size = Vector2(200, 0)
		v.add_child(nl)
	return panel


func _posting_name(id: String) -> String:
	if not ResourceLoader.exists(TOUR):
		return id
	var p: Variant = load(TOUR).call("posting", id)
	return str((p as Dictionary).get("name", id)) if typeof(p) == TYPE_DICTIONARY else id


const CEREMONY_MS := 8000 ## the longest the ending's ceremony runs on the clock before it is shown at its end
var _shown_ms := 0 ## when the ending was shown (0: its ceremony is over)
var _rank_name: Label
var _rank_board: Control ## v2.8: the rank's board on the plate, stepped through the ranks with its name
var _rank_note: Label
var _rank_bar: Control
var _promoted: Label


func _rank_plate() -> Control:
	var before: Dictionary = career.get("rank_before", {})
	var after: Dictionary = career.get("rank_after", {})
	var v := VBoxContainer.new()
	v.name = "Rank"
	v.custom_minimum_size = Vector2(205, 0)
	v.add_theme_constant_override("separation", 2)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	_promoted = Style.label("", 14, Style.GOLD, "bold")
	v.add_child(_promoted)
	_rank_name = Style.label(str(before.get("name", "")).to_upper(), 28, Style.CREAM, "display")
	v.add_child(_rank_name)
	_rank_bar = _Progress.new()
	_rank_bar.custom_minimum_size = Vector2(200, 8)
	_rank_bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	## the plate counts up as the ceremony unfolds: it stands at the rank the war began at, its bar and its line
	## said from there, until the promotion beat steps it through each rank passed (_promotion_at)
	## (a war the record couldn't be written for claims nothing: the plate stays at the rank the war began at)
	var unsaved: bool = bool(career.get("unsaved", false))
	var promoted: bool = int(after.get("index", 0)) > int(before.get("index", 0)) and not unsaved
	(_rank_bar as _Progress).value = float(before.get("progress", 0.0))
	(_rank_bar as _Progress).aim = float(before.get("progress", 0.0)) if promoted or unsaved else float(after.get("progress", 0.0))
	v.add_child(_rank_bar)
	_rank_note = Style.label((("%s %s" % [ranks_words(before, after).replace(" this war.", "."), _merit_words()]) + _lost_too()) if promoted else _rank_words(after), 14, Style.PARCH, "italic")
	_rank_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_rank_note.custom_minimum_size = Vector2(200, 0)
	v.add_child(_rank_note)
	var lines: Array = []
	var gained := 0
	for m in career.get("merit", []):
		lines.append("+%d  %s" % [int(m["n"]), str(m["what"])])
		gained += int(m["n"])
	## v2.11 ("Merit this war: 14", and 17 on the ranks' page after one war): a posting's medal pays merit too
	var pays: Dictionary = Career.MERIT_ROAD
	var medal_n: int = int(pays.get(str(road.get("medal", "")), 0)) - int(pays.get(str(road.get("was", "")), 0))
	if medal_n > 0:
		lines.append("+%d  %s: %s" % [medal_n, str(road.get("name", "The posting")), str(road["medal"]).capitalize()])
		gained += medal_n
	v.tooltip_text = "Merit this war: %d\n%s" % [gained, "\n".join(PackedStringArray(lines))] if not lines.is_empty() else ""
	v.mouse_filter = Control.MOUSE_FILTER_PASS
	if unsaved:
		_promoted.text = "NOT KEPT"
		_rank_note.text = "%s Your service record couldn't be written, so this war isn't in it." % _merit_words()
	elif bool(career.get("first", false)):
		_promoted.text = "YOUR SERVICE RECORD BEGINS"
	return v


func _lost_too() -> String:
	## v2.8.6 (round 6: "PROMOTED COLONEL" on a lost war read as a contradiction): on a loss, why
	var s = session
	if s == null or str(s.winner) == "" or s.is_human(str(s.winner)):
		return ""
	return " " + LOST_MERIT


const LOST_MERIT := "Merit counts every war, lost or won."


func _rank_words(r: Dictionary) -> String:
	return "%s %s" % [_merit_words(), next_words(r)]


func _merit_words() -> String:
	var gained := 0
	for m in career.get("merit", []):
		gained += int(m["n"])
	return "+%d merit this war." % gained


static func ranks_words(before: Dictionary, after: Dictionary) -> String:
	## v2.8.4 (J1): the promotion in words from the first frame, before the ceremony steps through it: "Ensign to
	## Major: three ranks this war."
	var n: int = int(after.get("index", 0)) - int(before.get("index", 0))
	if n <= 0:
		return ""
	var count: Array = ["", "one rank", "two ranks", "three ranks", "four ranks", "five ranks", "six ranks"]
	return "%s to %s: %s this war." % [str(before.get("name", "")), str(after.get("name", "")), count[n] if n < count.size() else "%d ranks" % n]


static func next_words(r: Dictionary) -> String:
	## what stands between a rank and the next, in a sentence: "7 more merit to Major."
	if str(r.get("next", "")) == "":
		return "The highest rank there is."
	var left: int = int(r.get("need", 0)) - int(r.get("merit", 0))
	var road: bool = str(r.get("asks", "")).contains("Marshal's Road")
	if left > 0 and road:
		return "%d more merit, and the Marshal's Road walked, to %s." % [left, str(r["next"])]
	if left > 0:
		return "%d more merit to %s." % [left, str(r["next"])]
	if road:
		return "The baton waits at the end of the Marshal's Road."
	return "%s next." % str(r["next"])


func _promotion_at(delay: float) -> void:
	var before: Dictionary = career.get("rank_before", {})
	var after: Dictionary = career.get("rank_after", {})
	if int(after.get("index", 0)) <= int(before.get("index", 0)) or bool(career.get("unsaved", false)):
		return
	## each rank passed in turn (Ensign, Lieutenant, Captain): a tap of the drum for the ones on the way, the
	## fanfare for the one it stops at, and only then the bar and the line for the way on from there
	var first: bool = bool(career.get("first", false))
	var tw := create_tween()
	tw.tween_interval(delay + 0.2)
	var last: int = int(after["index"])
	for i in range(int(before.get("index", 0)) + 1, last + 1):
		var name: String = str(Career.RANKS[i]["name"]).to_upper()
		var rid: String = str(Career.RANKS[i]["id"])
		var final: bool = i == last
		tw.tween_callback(func():
			_rank_name.text = name
			if is_instance_valid(_rank_board):
				_rank_board.rank_id = rid
				_rank_board.refresh()
				_rank_board.pivot_offset = _rank_board.size * 0.5
				_rank_board.scale = Vector2(1.3, 1.3) if final else Vector2(1.12, 1.12)
				create_tween().tween_property(_rank_board, "scale", Vector2.ONE, 0.45 if final else 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_rank_name.pivot_offset = _rank_name.size * Vector2(0.0, 0.5)
			_rank_name.scale = Vector2(1.35, 1.35) if final else Vector2(1.15, 1.15)
			_rank_name.add_theme_color_override("font_color", Style.GOLD)
			var t2 := create_tween()
			t2.tween_property(_rank_name, "scale", Vector2.ONE, 0.45 if final else 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			if final:
				t2.tween_callback(func(): _rank_name.add_theme_color_override("font_color", Style.CREAM))
				_promoted.text = "FIRST WAR · PROMOTED" if first else "PROMOTED"
				(_rank_bar as _Progress).value = 0.0
				(_rank_bar as _Progress).aim = float(after.get("progress", 0.0))
				_rank_note.text = "%s %s%s" % [ranks_words(before, after), next_words(after), _lost_too()]
				_sfx(AssetHooks.sfx_or("promotion", "fanfare_order", Audio.has_sfx), -5.0) ## (v2.8.8: its own once installed)
			else:
				_sfx("drum_tap", -9.0))
		if not final:
			tw.tween_interval(0.42)
	_tweens.append(tw)


func _pinned(id: String, fresh: bool, delay: float) -> Control:
	## a decoration on the shelf: pinned on with a little weight and a sound when it is new to the
	## record, set down quietly when it was won before
	var spec: Dictionary = Career.medal(id)
	var holder := _Holder.new()
	holder.custom_minimum_size = Vector2(112, 108)
	holder.tooltip_text = "%s\n%s%s" % [str(spec.get("name", id)), str(spec.get("for", "")), "" if fresh else "\n(Held before: once more.)"]
	holder.set_meta("said", [str(spec.get("name", id)).trim_prefix("The "), str(spec.get("for", ""))]) ## (named by the count of the rest when the shelf can't hold it: J1)
	holder.mouse_filter = Control.MOUSE_FILTER_PASS
	var md: Control = Medal.new()
	md.name = "Medal_" + id
	md.setup(id, true, Career.holds(id) if bool(career.get("counted", false)) else 1)
	md.custom_minimum_size = Vector2(52, 74)
	md.size = Vector2(52, 74)
	md.position = Vector2(30, 0)
	md.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(md)
	var nm := Style.label(str(spec.get("name", id)).trim_prefix("The "), 13, Style.GOLD if fresh else Style.PARCH, "bold")
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nm.position = Vector2(0, 74)
	nm.size = Vector2(112, 34)
	nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(nm)
	md.pivot_offset = Vector2(26, 20)
	md.modulate.a = 0.0
	nm.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_interval(delay)
	if fresh:
		md.scale = Vector2(1.9, 1.9)
		md.rotation = -0.3
		tw.tween_callback(func(): _sfx(AssetHooks.sfx_or("medal_pin", "drum_boom", Audio.has_sfx), -7.0))
		tw.tween_property(md, "modulate:a", 1.0, 0.12)
		tw.parallel().tween_property(md, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(md, "rotation", 0.0, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(nm, "modulate:a", 1.0, 0.25)
		tw.parallel().tween_property(md, "glint", 1.0, 0.7).from(0.0)
	else:
		tw.tween_property(md, "modulate:a", 1.0, 0.3)
		tw.parallel().tween_property(nm, "modulate:a", 1.0, 0.3)
	_tweens.append(tw)
	return holder


static func term_said(tm: Dictionary) -> String:
	## a posting's medal at the ending. v2.11 (22 Dec: a cross beside "Take Captain Oren's capital", which he had): a
	## medal's own deed done, and one before it not, is said as that: done, and which it waits on
	var met: bool = bool(tm.get("met", false))
	var done: bool = bool(tm.get("done", met)) and not met
	return "%s  %s: %s%s" % ["✔" if met else ("–" if done else "✘"), str(tm.get("medal", "")).capitalize(), str(tm.get("text", "")), " Done, but it needs the medal before it." if done else ("  (%s)" % str(tm["so_far"]) if not met and str(tm.get("so_far", "")) != "" else "")]


func _road_medal(delay: float) -> Control:
	## the posting's medal (the tour lane's call): bronze, silver or gold, or the empty place for one
	var medal: String = str(road.get("medal", ""))
	var holder := _Holder.new()
	holder.name = "RoadMedal"
	holder.custom_minimum_size = Vector2(140, 108)
	var terms: Array = []
	for tm in road.get("terms", []):
		terms.append(term_said(tm))
	holder.tooltip_text = "%s\n%s" % [str(road.get("name", "The posting")), "\n".join(PackedStringArray(terms))]
	holder.mouse_filter = Control.MOUSE_FILTER_PASS
	var md: Control = Medal.new()
	md.name = "Medal_road"
	## (v2.8: painted, assets/medals/road_<metal>.webp, when its picture is in the build; drawn in code from this spec when not)
	md.setup("road_" + (medal if medal != "" else "bronze"), medal != "", 1, {"ribbon": ["1f3558", "d9b45a", "9c2b22", "d9b45a", "1f3558"], "metal": medal if medal != "" else "bronze", "shape": "star", "device": "flag"})
	md.custom_minimum_size = Vector2(52, 74)
	md.size = Vector2(52, 74)
	md.position = Vector2(44, 0)
	md.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(md)
	var was: String = str(road.get("was", ""))
	var words: String = (str(road.get("name", "")) + ": " + medal.capitalize()) if medal != "" else str(road.get("name", "")) + ": no medal"
	if medal != "" and was != "" and was != medal:
		words += " (was %s)" % was.capitalize()
	if medal != "" and bool(road.get("unsaved", false)):
		words += " (not kept)"
	var nm := Style.label(words, 13, Style.GOLD if medal != "" else Style.MUTED, "bold")
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nm.position = Vector2(0, 74)
	nm.size = Vector2(140, 34)
	nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(nm)
	md.pivot_offset = Vector2(26, 20)
	md.modulate.a = 0.0
	nm.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_interval(delay)
	if medal != "":
		md.scale = Vector2(2.1, 2.1)
		tw.tween_callback(func(): _sfx(AssetHooks.sfx_or("medal_pin", "drum_boom", Audio.has_sfx), -5.0))
		tw.tween_property(md, "modulate:a", 1.0, 0.12)
		tw.parallel().tween_property(md, "scale", Vector2.ONE, 0.36).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(nm, "modulate:a", 1.0, 0.25)
		tw.parallel().tween_property(md, "glint", 1.0, 0.7).from(0.0)
	else:
		tw.tween_property(md, "modulate:a", 1.0, 0.3)
		tw.parallel().tween_property(nm, "modulate:a", 1.0, 0.3)
	_tweens.append(tw)
	return holder


func finish() -> void:
	## the ceremony at its end at once: every line written, every medal on, the rank as it now stands
	end_picture()
	for tw in _tweens:
		if tw != null and tw.is_valid() and tw.is_running():
			tw.custom_step(60.0)
	_tweens.clear()


# ================================================================ the way on

func _main() -> Node:
	var p: Node = get_parent()
	return p.get("main") if p != null and p.get("main") != null else null


func _go_setup() -> void:
	var mn: Node = _main()
	if mn != null:
		mn.show_setup()


func _rematch() -> void:
	## the same table, the same seed: the lands dealt as they were
	var mn: Node = _main()
	if mn == null:
		return
	var cfg: Dictionary = session.config.duplicate(true)
	cfg["seed"] = int(session.match_seed)
	mn.start_game(cfg)


func _go_road() -> void:
	var mn: Node = _main()
	if mn == null:
		return
	if mn.has_method("show_tour"):
		mn.show_tour()
		return
	var t: Control = load(TOUR_SCREEN).new()
	t.set("main", mn)
	mn._swap(t)


func _go_record() -> void:
	var mn: Node = _main()
	if mn == null:
		return
	if mn.has_method("show_record_from") and mn.get("current") == get_parent():
		mn.show_record_from(get_parent()) ## v2.8.4 (J5): and Back returns here
		return
	if mn.has_method("show_record"):
		mn.show_record()
		return
	var r: Control = ServiceRecord.new()
	r.main = mn
	mn._swap(r)


func _hush_faces() -> void:
	## v2.7 (the review of Dad's first hour): a rival's last words floated over the ending's headline.
	## The faces' bubbles are drawn on top of everything (leader_face.gd, top_level); while the ending is
	## up, none is let stand
	_faces.clear()
	var p: Node = get_parent()
	if p == null:
		return
	for n in p.find_children("*", "Control", true, false):
		if n != self and not is_ancestor_of(n) and n.has_method("hush") and n.get("_bubble") != null:
			_faces.append(n)
	_quiet_bubbles()


func _quiet_bubbles() -> void:
	for f in _faces:
		if is_instance_valid(f):
			var b: Variant = f.get("_bubble")
			if b is Control and (b as Control).visible:
				f.hush()


func _process(_delta: float) -> void:
	if visible and not _faces.is_empty():
		_quiet_bubbles()
	## v2.8.4 (J1): the ceremony takes its few seconds by the clock, however slowly the frames come. A first-time
	## player's box drew the ending a frame every second or two (the game's time steps at most an eighth of a
	## second a frame), so after 45 s on the Victory screen it still said Ensign with two medals of six pinned
	## on, and the Service Record said Major: the promotions were the war's biggest news and he never saw them
	## (v2.11: by the clock, not the frames, so a slow box doesn't hold the painting longer)
	if picture_veil != null and is_instance_valid(picture_veil) and visible and Time.get_ticks_msec() - int(picture_veil.get_meta("shown")) > int(PICTURE_S * 1000.0):
		end_picture()
	if _shown_ms > 0 and visible and Time.get_ticks_msec() - _shown_ms > CEREMONY_MS:
		_shown_ms = 0
		finish()


func _gui_input(event: InputEvent) -> void:
	## a click on the ending (not on a button) brings the ceremony to its end
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		finish()


func _sfx(name: String, db: float) -> void:
	Audio.sfx(name, db)


class _Holder extends Control:
	pass


class _Shelf extends Container:
	## the decorations side by side, as many as fit; past that, "and N more in your service record"
	var more: Label
	var total := 0
	var kept := true ## the record was written: the rest are in it (RV-009 F2)

	func _get_minimum_size() -> Vector2:
		var h := 0.0
		for c in get_children():
			if c is Control and c != more:
				h = maxf(h, (c as Control).get_combined_minimum_size().y)
		return Vector2(0, h)

	func _ready() -> void:
		clip_contents = true

	func _notification(what: int) -> void:
		if what != NOTIFICATION_SORT_CHILDREN:
			return
		var items: Array = []
		for c in get_children():
			if c is Control and c != more:
				items.append(c)
		if items.size() == 1 and items[0] is Label:
			fit_child_in_rect(items[0], Rect2(Vector2.ZERO, size))
			return
		var widths: Array = items.map(func(c): return (c as Control).get_combined_minimum_size().x)
		var gap := 6.0
		var fit: int = _fit(widths, size.x, gap)
		if total > fit:
			fit = _fit(widths, size.x - 130.0, gap) ## room for the count of the rest
		var left: int = total - fit
		var x := 0.0
		for i in items.size():
			var w: float = widths[i]
			if i < fit:
				fit_child_in_rect(items[i], Rect2(x, 0, w, size.y))
				x += w + gap
			else:
				fit_child_in_rect(items[i], Rect2(size.x + 2000.0, 0, w, size.y))
		if more != null:
			## v2.8.4 (J1): the ones the shelf can't hold, by name (a first-time player saw two medals of six and never
			## learned the rest were his), each with what it was for on hover
			var rest: Array = []
			var why: Array = []
			for i in range(fit, items.size()):
				if items[i].has_meta("said"):
					rest.append(str(items[i].get_meta("said")[0]))
					why.append("%s: %s" % items[i].get_meta("said"))
			if left > 0 and rest.size() == left:
				more.text = "and %s" % (", ".join(PackedStringArray(rest.slice(0, rest.size() - 1))) + " and " + str(rest[-1]) if rest.size() > 1 else str(rest[0]))
				more.tooltip_text = "\n".join(PackedStringArray(why))
				more.mouse_filter = Control.MOUSE_FILTER_STOP
			else:
				more.text = ("and %d more %s" % [left, "in your service record" if kept else "this war"]) if left > 0 else ""
			fit_child_in_rect(more, Rect2(x + 4.0, 0, maxf(0.0, minf(126.0, size.x - x - 4.0)), size.y))

	func _fit(widths: Array, room: float, gap: float) -> int:
		var x := 0.0
		var n := 0
		for w in widths:
			if x + float(w) > room:
				break
			x += float(w) + gap
			n += 1
		return n


class _Line extends HBoxContainer:
	## a line of the chronicle: lit under the pointer, and a click shows its round on the map
	signal clicked
	var round_n := 0

	func _ready() -> void:
		mouse_entered.connect(func(): modulate = Color(1.15, 1.08, 0.9) if mouse_filter != Control.MOUSE_FILTER_IGNORE else modulate)
		mouse_exited.connect(func(): modulate = Color(1, 1, 1, modulate.a))
		if mouse_filter != Control.MOUSE_FILTER_IGNORE:
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			clicked.emit()
			accept_event()


class _Progress extends Control:
	## the way to the next rank, filling to where this war left it
	const Style := preload("res://game/core/style.gd")
	var value := 0.0
	var aim := 0.0

	func _process(delta: float) -> void:
		if not is_equal_approx(value, aim):
			value = move_toward(value, aim, delta * 0.5)
			queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.1), true)
		draw_rect(Rect2(Vector2.ZERO, Vector2(size.x * clampf(value, 0.0, 1.0), size.y)), Style.GOLD, true)
		draw_rect(Rect2(Vector2.ZERO, size), Color(Style.GOLD, 0.5), false, 1.0)


class _Chart extends Control:
	const Style := preload("res://game/core/style.gd")
	var session: Node
	var mode := "terr" ## terr | armies | score
	var mark_rects: Array = [] ## v2.8.4 (J10): where the markers were drawn, and the names kept clear of them
	var grid_lines: Array = [] ## v2.9.1: [value, y] of each line drawn (the probe reads it)
	var first_points: Dictionary = {} ## v2.9.1: pid -> [value, y] of the first round's point
	var name_rects: Array = []

	static func clear_of(r: Rect2, marks: Array, top: float, bottom: float) -> Rect2:
		## a name's box moved up (or, at the top, down) until it sits on no marker
		var out := r
		for dir in [-1.0, 1.0]:
			out = r
			var tries := 0
			while tries < 8 and marks.any(func(m): return (m as Rect2).intersects(out)):
				out.position.y += dir * 9.0
				tries += 1
			if out.position.y >= top and out.end.y <= bottom and not marks.any(func(m): return (m as Rect2).intersects(out)):
				return out
		return r

	func _draw() -> void:
		mark_rects = []
		name_rects = []
		var h: Array = session.history
		if h.size() < 2:
			return
		var pad := Vector2(40, 16)
		var area := Rect2(pad, size - pad * 2)
		## v2.11 (a posting's player: "You" on Hask's blue line and "Commodore Hask" on the red one, pushed there by a card
		## marker): the names have a margin of their own, past the lines' ends, each level with its line
		var gutter := 0.0
		for seat0 in session.seats:
			gutter = maxf(gutter, Style.font("bold").get_string_size(str(seat0["name"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x)
		area.size.x -= maxf(0.0, gutter + 14.0 - pad.x) + (26.0 if session.cash_log.any(func(c0): return int(c0["round"]) == int(h[-1]["round"])) else 0.0)
		var max_v := 1
		for snap in h:
			var series: Dictionary = snap.get(mode, snap["terr"])
			for pid in series.keys():
				max_v = maxi(max_v, int(series[pid]))
		var f := Style.font("body")
		## v2.9.1 (round 8, F11): the lines at whole steps, the top on one (Recap.chart_grid)
		var grid: Array = Recap.chart_grid(max_v)
		max_v = int(grid[1])
		grid_lines = []
		for k in range(0, max_v + 1, int(grid[0])):
			var y: float = area.end.y - area.size.y * float(k) / float(max_v)
			draw_line(Vector2(area.position.x, y), Vector2(area.end.x, y), Color(1, 1, 1, 0.08), 1.0)
			draw_string(f, Vector2(4, y + 5), str(k), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Style.MUTED)
			grid_lines.append([k, y])
		var ends: Array = []
		for seat in session.seats:
			var pid: String = seat["id"]
			var pts := PackedVector2Array()
			for i in h.size():
				var x: float = area.position.x + area.size.x * float(i) / float(h.size() - 1)
				var v: float = float((h[i] as Dictionary).get(mode, h[i]["terr"]).get(pid, 0))
				pts.append(Vector2(x, area.end.y - area.size.y * v / float(max_v)))
				if i == 0:
					first_points[pid] = [v, pts[0].y]
			var col: Color = Style.seat_color(pid).lightened(0.2)
			draw_polyline(pts, Color(0, 0, 0, 0.5), 6.0, true)
			draw_polyline(pts, col, 3.5, true)
			for p in pts:
				draw_circle(p, 4.0, col)
			ends.append({"y": pts[pts.size() - 1].y, "x": pts[pts.size() - 1].x, "name": str(seat["name"]), "col": col})

		for i in h.size():
			var x2: float = area.position.x + area.size.x * float(i) / float(h.size() - 1)
			draw_string(f, Vector2(x2 - 4, size.y), str(h[i]["round"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Style.MUTED)
		## card sets turned in: a little card in the commander's colour on their line, with its worth
		var stack := {}
		for c in session.cash_log:
			var idx := -1
			for i in h.size():
				if int(h[i]["round"]) == int(c["round"]):
					idx = i
			if idx < 0:
				continue
			var pid2: String = str(c["pid"])
			var series2: Dictionary = (h[idx] as Dictionary).get(mode, h[idx]["terr"])
			var x3: float = area.position.x + area.size.x * float(idx) / float(h.size() - 1)
			var y3: float = area.end.y - area.size.y * float(series2.get(pid2, 0)) / float(max_v)
			var k: int = int(stack.get(idx, 0))
			stack[idx] = k + 1
			var at := Vector2(x3 - 7, maxf(area.position.y + 2.0, y3 - 30 - k * 22))
			## v2.11 (round ten: Quill's round 8 "+8" sat under the player's own: two lines level at the top of the chart, and
			## no room above): a marker that would land on another goes below it
			while mark_rects.any(func(m): return (m as Rect2).intersects(Rect2(at - Vector2(2, 2), Vector2(44, 21)))) and at.y < area.end.y - 24.0:
				at.y += 3.0
			var col2: Color = Style.seat_color(pid2).lightened(0.2)
			mark_rects.append(Rect2(at - Vector2(2, 2), Vector2(18 + 8 + Style.font("bold").get_string_size("+%d" % int(c["value"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x, 23)))
			draw_rect(Rect2(at, Vector2(14, 19)), Color(0.08, 0.05, 0.03), true)
			draw_rect(Rect2(at + Vector2(1.5, 1.5), Vector2(11, 16)), col2, true)
			draw_rect(Rect2(at + Vector2(3.5, 3.5), Vector2(7, 12)), Color(0.97, 0.93, 0.82, 0.9), false, 1.2)
			draw_string_outline(Style.font("bold"), at + Vector2(17, 15), "+%d" % int(c["value"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color(0, 0, 0, 0.85))
			draw_string(Style.font("bold"), at + Vector2(17, 15), "+%d" % int(c["value"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, col2)
		## v1.9: capitals taken: a crown on the fallen commander's line, ringed in the captor's colour
		var crown: Texture2D = Style.tex("res://assets/icons/crown.png")
		for cl in session.capital_log:
			var ci := -1
			for i in h.size():
				if int(h[i]["round"]) == int(cl["round"]):
					ci = i
			if ci < 0:
				continue
			var lost: String = str(cl["pid"])
			var series3: Dictionary = (h[ci] as Dictionary).get(mode, h[ci]["terr"])
			var cx: float = area.position.x + area.size.x * float(ci) / float(h.size() - 1)
			var cy: float = area.end.y - area.size.y * float(series3.get(lost, 0)) / float(max_v)
			var k2: int = int(stack.get(ci, 0))
			stack[ci] = k2 + 1
			var at2 := Vector2(cx, cy + 26 + k2 * 22) if cy < area.position.y + 40 else Vector2(cx, cy - 26 - k2 * 22)
			at2.y = clampf(at2.y, area.position.y + 14.0, area.end.y - 14.0)
			var ring: Color = Style.seat_color(str(cl["by"])).lightened(0.2)
			draw_line(Vector2(cx, cy), at2, Color(ring, 0.7), 2.0, true)
			mark_rects.append(Rect2(at2 - Vector2(16, 16), Vector2(32, 32)))
			draw_circle(at2, 14.0, Color(0.06, 0.04, 0.03, 0.95))
			draw_arc(at2, 14.0, 0.0, TAU, 32, ring, 3.0, true)
			if crown != null:
				draw_texture_rect(crown, Rect2(at2 - Vector2(10, 10), Vector2(20, 20)), false, Style.seat_color(lost).lightened(0.55))
			else:
				draw_string(Style.font("bold"), at2 + Vector2(-6, 6), "♛", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Style.GOLD)
		## v1.10: the names, stacked so two never sit on each other; v2.11: past the lines' ends, in the lines' own order
		ends.sort_custom(func(x, y): return float(x["y"]) < float(y["y"]))
		for k in range(1, ends.size()):
			if float(ends[k]["y"]) - float(ends[k - 1]["y"]) < 17.0:
				ends[k]["y"] = float(ends[k - 1]["y"]) + 17.0
		## v2.9.1 (round 9, F: "Governor Quill" and "You" printed on each other, "Governor Qyou"): a stack pushed past the
		## chart's foot moves up whole, rather than the foot pressing its last names back onto each other
		if not ends.is_empty():
			var over: float = float(ends[-1]["y"]) - (area.end.y - 2.0)
			if over > 0.0:
				for en0 in ends:
					en0["y"] = float(en0["y"]) - over
		var nf := Style.font("bold")
		for en in ends:
			var nw: float = nf.get_string_size(str(en["name"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
			var box := Rect2(Vector2(float(en["x"]) + 9.0, float(en["y"]) - 8.5), Vector2(nw, 17))
			for m in mark_rects:
				if (m as Rect2).intersects(box):
					box.position.x = maxf(box.position.x, (m as Rect2).end.x + 3.0)
			box.position.x = minf(box.position.x, size.x - nw - 2.0)
			var at_n: Vector2 = box.position + Vector2(0, 13)
			name_rects.append(box)
			## v2.11 (a player: "graph lines run through the names"): the name on a little ground of its own, over the lines
			draw_rect(Rect2(at_n + Vector2(-3, -13), Vector2(nw + 6, 17)), Color(0.035, 0.05, 0.085, 0.88))
			draw_string_outline(nf, at_n, str(en["name"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 5, Color(0, 0, 0, 0.8))
			draw_string(nf, at_n, str(en["name"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, en["col"])
