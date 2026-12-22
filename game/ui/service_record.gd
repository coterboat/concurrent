## v2.7: the service record, from the title (docs/V27_PLAN.md, contract 4): the rank and how far to the
## next, the decorations case (the earned ones bright, the rest as outlines with what they ask), your
## record against each of the six commanders beside their face, and the wars fought.
## v2.8: the rank worn (its board beside the name, the name with the rank before it), and two pages more beside the
## record: the ranks (what each one took, what the next asks, how merit comes) and honours of war (the lifetime page:
## wars, battles, lands, capitals, the longest odds won, the map most fought on, the nemesis and the one beaten most).
## `var main`, fills the screen, and leaves by `main.show_title()`. `show_page("record" | "ranks" | "honours")`.
extends Control

## v2.8.3 (H11, a third first-time player played four rounds against both and quit: "not yet met"): a commander
## counts as met when a war with him ends, and the words say so
const NOT_MET := "no war together finished yet"
const Style := preload("res://game/core/style.gd")
const AssetHooks := preload("res://game/core/asset_hooks.gd") ## v2.8.8: the hooks for assets in review
const Career := preload("res://game/core/career.gd")
const Medal := preload("res://game/ui/medal.gd")
const RankBadge := preload("res://game/ui/rank_badge.gd")
const Tour := preload("res://game/tour/tour.gd")

const WARS_SHOWN := 12
const HOW := {"points": "on points", "conquest": "the last standing", "domination": "holding the world", "capitals": "by the capitals", "orders": "by sealed orders"}

var main: Control
var record: Dictionary = {} ## Career.read(), on _ready (a probe may hand one in)
var road_prog: Variant = null ## v2.8.6: the Road's progress (Tour.progress()), on _ready (a probe may hand one in)
var picked := "" ## the decoration shown in the plate under the case
var _cells := {} ## id -> its button in the case
var _plate_name: Label
var _plate_for: Label
var _plate_when: Label
var _plate_medal: Control
var page := "record" ## the page shown (v2.8)
var _pages := {} ## page -> its body
var _page_buttons := {} ## page -> its button


const MERIT_PAD := 28


var _music_was := "" ## v2.8.8: the music playing before the Road's took over ("" when it didn't)


func _exit_tree() -> void:
	AssetHooks.road_music_out(Audio, _music_was)


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	## v2.8.8: its own sound and the Road's music once they're installed (silent and the music playing, until then)
	if Audio.has_sfx("record_open"):
		Audio.sfx("record_open", -4.0)
	_music_was = AssetHooks.road_music_in(Audio)
	if record.is_empty():
		record = Career.read()
	var bg := TextureRect.new()
	bg.name = "Backdrop"
	bg.texture = Style.tex("res://assets/tex/parchment.webp")
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bg.stretch_mode = TextureRect.STRETCH_TILE
	bg.modulate = Color(0.22, 0.2, 0.18)
	var chest: String = AssetHooks.dims("record") ## v2.10: the campaign chest the record is kept in, in the dark
	if chest != "":
		bg.texture = Style.tex(chest)
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.modulate = Color(0.44, 0.41, 0.39)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.03, 0.06, 0.72)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for side in ["left", "right"]:
		m.add_theme_constant_override("margin_" + side, 30)
	for side in ["top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 22)
	add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	m.add_child(v)
	v.add_child(_head())
	v.add_child(_page_row())
	var row := HBoxContainer.new()
	row.name = "RecordPage"
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 16)
	v.add_child(row)
	row.add_child(_case())
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 12)
	row.add_child(right)
	right.add_child(_rivals())
	right.add_child(_road())
	right.add_child(_wars())
	_pages["record"] = row
	_pages["ranks"] = _ranks_page()
	v.add_child(_pages["ranks"])
	_pages["honours"] = _honours_page()
	v.add_child(_pages["honours"])
	show_page(page, true)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.4)


func _back() -> void:
	if main != null:
		if main.has_method("back_from_record") and main.back_from_record():
			return ## v2.8.4 (J5): back to the war's ending it was opened from
		main.show_title()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_back()
	elif event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_LEFT or event.keycode == KEY_RIGHT):
		## (the pages in turn, by the arrows)
		var order := ["record", "ranks", "honours"]
		get_viewport().set_input_as_handled()
		show_page(order[(order.find(page) + (1 if event.keycode == KEY_RIGHT else 2)) % 3])


# ================================================================ the pages (v2.8)

const PAGES := [["record", "The record"], ["ranks", "The ranks"], ["honours", "Honours of war"]]


func _page_row() -> Control:
	var h := HBoxContainer.new()
	h.name = "Pages"
	h.add_theme_constant_override("separation", 8)
	for pg in PAGES:
		var b := Style.chip(str(pg[1]), func(): show_page(str(pg[0])), Style.CREAM, 17)
		b.name = "Page_" + str(pg[0])
		b.toggle_mode = true
		b.custom_minimum_size = Vector2(170, 44)
		h.add_child(b)
		_page_buttons[str(pg[0])] = b
	return h


func show_page(id: String, quiet: bool = false) -> void:
	if not _pages.has(id):
		return
	page = id
	for k in _pages.keys():
		(_pages[k] as Control).visible = k == id
	for k in _page_buttons.keys():
		(_page_buttons[k] as Button).set_pressed_no_signal(k == id)
		(_page_buttons[k] as Button).add_theme_color_override("font_color", Style.GOLD if k == id else Style.CREAM)
	if not quiet and is_inside_tree():
		var a: Node = get_tree().root.get_node_or_null("Audio")
		if a != null:
			a.sfx("card", -12.0)


# ================================================================ the head: who, and what rank

func _head() -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 24)
	var r: Dictionary = Career.rank(record)
	var wars: int = int(record.get("wars", 0))
	if wars >= 1:
		## v2.8: the rank worn, its board beside the name
		var badge: Control = RankBadge.new()
		badge.name = "Badge"
		badge.rank_id = str(r["id"])
		badge.words = false
		badge.font_size = 24
		badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(badge)
	var who := VBoxContainer.new()
	who.add_theme_constant_override("separation", -2)
	who.custom_minimum_size = Vector2(300, 0)
	who.add_child(Style.label("SERVICE RECORD", 16, Style.GOLD, "bold"))
	var name: String = str(record.get("name", ""))
	var shown: String = name if name != "" else "Commander"
	if name.strip_edges().to_lower() == "you":
		shown = "Your war record" ## (v2.11: "Colonel (you)", under the rank's own Colonel)
	elif wars >= 1 and name != "":
		shown = Career.worn(name, r)
	var nm := Style.label(shown, 36, Style.CREAM, "display")
	nm.name = "Name"
	nm.clip_text = true
	nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	nm.custom_minimum_size = Vector2(300, 0)
	who.add_child(nm)
	var won: int = int(record.get("won", 0))
	var tally := "No wars yet: a war is kept here when it ends, won or lost (one left unfinished isn't)." if wars == 0 else "%s fought, %d won%s" % [Style.plural(wars, "war"), won,
		(" · the best run %d in a row" % int(record.get("best_streak", 0))) if int(record.get("best_streak", 0)) >= 2 else ""]
	var shared: int = (record.get("log", []) as Array).size()
	if wars == 0 and shared > 0:
		## v2.11 ("No wars yet", over the war two players had just finished, listed on the same page)
		tally = "%s fought at a shared table: kept below, but nobody's own, so no rank or honours." % Style.plural(shared, "war")
	var tl := Style.label(tally, 17, Style.PARCH, "italic")
	tl.name = "Tally"
	who.add_child(tl)
	h.add_child(who)
	## the rank, its line, and the way to the next
	var rank := VBoxContainer.new()
	rank.name = "Rank"
	rank.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rank.add_theme_constant_override("separation", 3)
	rank.add_child(_ladder(int(r["index"])))
	var rn := Style.label(str(r["name"]).to_upper(), 34, Style.GOLD, "display")
	rn.name = "RankName"
	rank.add_child(rn)
	var bar := _Bar.new()
	bar.value = float(r["progress"])
	bar.custom_minimum_size = Vector2(320, 9)
	bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	rank.add_child(bar)
	var nx := Style.label("%s  %s" % [str(r["line"]), _next_words(r)], 16, Style.PARCH, "italic")
	nx.name = "Next"
	nx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nx.custom_minimum_size = Vector2(300, 0)
	rank.add_child(nx)
	rank.tooltip_text = "Merit: %d\nA war seen through is worth 1, won or lost. A win adds each rival beaten: 1 for an easy one, 2 medium, 3 hard.\nA decoration is worth 2 the first time; a medal on the Marshal's Road 1, 2 or 3." % int(r["merit"])
	rank.mouse_filter = Control.MOUSE_FILTER_PASS
	h.add_child(rank)
	var back := Style.button("Back", func(): _back(), 160, 21)
	back.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	h.add_child(back)
	return h


func _ladder(at: int) -> Control:
	## the eight ranks as chevrons, the ones reached lit
	var h := HBoxContainer.new()
	h.name = "Ladder"
	h.add_theme_constant_override("separation", 4)
	for i in Career.RANKS.size():
		var c := _Chevron.new()
		c.lit = i <= at
		c.current = i == at
		c.custom_minimum_size = Vector2(30, 18)
		c.tooltip_text = "%s%s" % [str(Career.RANKS[i]["name"]), "" if i <= at else ("  (%d merit%s)" % [int(Career.RANKS[i]["merit"]), ", and the Marshal's Road walked" if bool(Career.RANKS[i].get("road", false)) else ""])]
		c.mouse_filter = Control.MOUSE_FILTER_PASS
		h.add_child(c)
	return h


# ================================================================ the ranks (v2.8)

func _ranks_page() -> Control:
	## the eight ranks, each with its board, what it took (the merit, and the war it came in) and, for the next, what
	## it asks; beside them how merit comes
	var row := HBoxContainer.new()
	row.name = "RanksPage"
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 16)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Style.panel_box(16))
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_stretch_ratio = 1.7
	row.add_child(panel)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var v := VBoxContainer.new()
	v.name = "Ladder"
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 4)
	scroll.add_child(v)
	v.add_child(Style.label("The ranks", 22, Style.GOLD, "display"))
	var r: Dictionary = Career.rank(record)
	var at: int = int(r["index"])
	var came: Dictionary = Career.rank_history(record) if int(record.get("wars", 0)) >= 1 else {}
	for i in Career.RANKS.size():
		var rk: Dictionary = Career.RANKS[i]
		var line := HBoxContainer.new()
		line.name = "Rank_" + str(rk["id"])
		line.add_theme_constant_override("separation", 12)
		if i == at:
			var hi := StyleBoxFlat.new()
			hi.bg_color = Color(Style.GOLD, 0.1)
			hi.border_color = Color(Style.GOLD, 0.6)
			hi.set_border_width_all(1)
			hi.set_corner_radius_all(6)
			hi.content_margin_left = 8
			hi.content_margin_right = 8
			hi.content_margin_top = 3
			hi.content_margin_bottom = 3
			var box := PanelContainer.new()
			box.add_theme_stylebox_override("panel", hi)
			box.name = line.name
			line.name = "Line"
			box.add_child(line)
			v.add_child(box)
		else:
			v.add_child(line)
		var badge: Control = RankBadge.new()
		badge.rank_id = str(rk["id"])
		badge.words = false
		badge.font_size = 13
		badge.dim = i > at
		badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(badge)
		var nv := VBoxContainer.new()
		nv.add_theme_constant_override("separation", -2)
		nv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.add_child(nv)
		var nm := Style.label(str(rk["name"]), 19, Style.GOLD if i == at else (Style.CREAM if i < at else Style.MUTED), "display")
		nv.add_child(nm)
		var said := Style.label(str(rk["line"]), 14, Style.PARCH if i <= at else Style.MUTED, "italic")
		said.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		said.custom_minimum_size = Vector2(220, 0)
		nv.add_child(said)
		var st := Style.label(_rank_status(i, at, r, came), 14, Style.CREAM if i <= at else Style.PARCH, "bold")
		st.name = "Status"
		st.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		st.custom_minimum_size = Vector2(250, 0)
		st.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(st)
	## how merit comes
	var side := PanelContainer.new()
	side.name = "Merit"
	## v2.8.4 (J9): room for the frame's corners (at 16 its last line ran into the bottom ones)
	side.add_theme_stylebox_override("panel", Style.panel_box(MERIT_PAD))
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(side)
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 6)
	side.add_child(sv)
	sv.add_child(Style.label("Merit", 22, Style.GOLD, "display"))
	var yours := Style.label("Yours: %d" % int(r["merit"]), 26, Style.CREAM, "display")
	yours.name = "Yours"
	sv.add_child(yours)
	for ways in [["A war seen through, won or lost", "1"], ["Each rival beaten in a war you win", "1 easy, 2 medium, 3 hard"],
			["A decoration, the first time", "2"], ["A posting's medal on the Marshal's Road (the Far Postings' too)", "1 bronze, 2 silver, 3 gold"]]:
		var w := Style.label("%s:  %s" % [ways[0], ways[1]], 15, Style.PARCH)
		w.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		w.custom_minimum_size = Vector2(200, 0)
		sv.add_child(w)
	var kept := Style.label("A rank once held is kept. The last of them asks for the Marshal's Road walked to its end as well.", 14, Style.MUTED, "italic")
	kept.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kept.custom_minimum_size = Vector2(200, 0)
	sv.add_child(kept)
	return row


func _rank_status(i: int, at: int, r: Dictionary, came: Dictionary) -> String:
	## what a rank took (held), or what it asks (to come)
	var rk: Dictionary = Career.RANKS[i]
	var road: bool = bool(rk.get("road", false))
	if i <= at:
		var c: Dictionary = came.get(str(rk["id"]), {})
		var when: String = ""
		if int(c.get("war", 0)) >= 1:
			when = "in your %s war" % _nth(int(c["war"]))
			if str(c.get("when", "")) != "":
				when += ", " + _date(str(c["when"]), true)
		var took: String = "%d merit" % int(rk["merit"]) if i > 0 else "Your first rank"
		var held: String = "Held now" if i == at else "Held"
		return "%s · %s%s" % [held, took, (" · " + when) if when != "" else ""]
	if i == at + 1:
		return _next_words(r).trim_suffix(".")
	return "Asks %d merit%s" % [int(rk["merit"]), ", and the Marshal's Road walked" if road else ""]


func _nth(n: int) -> String:
	var suffix := "th"
	if n % 100 < 11 or n % 100 > 13:
		suffix = {1: "st", 2: "nd", 3: "rd"}.get(n % 10, "th")
	return "%d%s" % [n, suffix]


# ================================================================ honours of war (v2.8)

func _honours_page() -> Control:
	var panel := PanelContainer.new()
	panel.name = "HonoursPage"
	panel.add_theme_stylebox_override("panel", Style.panel_box(16))
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 10)
	scroll.add_child(v)
	v.add_child(Style.label("Honours of war", 22, Style.GOLD, "display"))
	var h: Dictionary = Career.honours(record)
	var life: Dictionary = h["life"]
	var wars: int = int(h["wars"])
	if wars == 0:
		var none := Style.label("No wars finished yet. A whole career is told here: the wars, the battles, the lands and the capitals taken, the longest odds you beat, and the commanders you've met most.", 16, Style.MUTED, "italic")
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		none.custom_minimum_size = Vector2(200, 0)
		v.add_child(none)
		return panel
	var g := GridContainer.new()
	g.name = "Cards"
	g.columns = 3
	g.add_theme_constant_override("h_separation", 12)
	g.add_theme_constant_override("v_separation", 12)
	v.add_child(g)
	var counted: bool = not life.is_empty()
	var dash := "—"
	g.add_child(_card("wars", "Wars", str(wars), "%d won%s" % [int(h["won"]), (" · the best run %d in a row" % int(h["best_streak"])) if int(h["best_streak"]) >= 2 else ""]))
	g.add_child(_card("battles", "Battles won", str(int(life.get("battles_won", 0))) if counted else dash,
		("of %s fought" % Style.plural(int(life.get("battles", 0)), "battle")) if counted else "Counted from your next war on"))
	g.add_child(_card("lands", "Lands taken", str(int(life.get("lands", 0))) if counted else dash,
		("%d of them as their own men were marching out" % int(life.get("walkins", 0))) if counted and int(life.get("walkins", 0)) > 0 else ("" if counted else "Counted from your next war on")))
	g.add_child(_card("capitals", "Capitals", ("%d taken" % int(life.get("capitals_taken", 0))) if counted else dash,
		("%s of your own lost" % ("none" if int(life.get("capitals_lost", 0)) == 0 else str(int(life.get("capitals_lost", 0))))) if counted else "Counted from your next war on"))
	var lo: Dictionary = life.get("longest", {})
	var odds_sub := "No battle yet won against the odds" if counted else "Counted from your next war on"
	if not lo.is_empty():
		odds_sub = "%d against %d at %s, %s, %s" % [int(lo.get("a", 0)), int(lo.get("d", 0)), str(lo.get("land_name", "")) if str(lo.get("land_name", "")) != "" else "a land",
			str(lo.get("map_name", "")), _date(str(lo.get("when", "")), true)]
	g.add_child(_card("odds", "The longest odds won", ("1 in %d" % maxi(2, int(round(1.0 / maxf(0.01, float(lo["p"])))))) if not lo.is_empty() else dash, odds_sub))
	var mp: Dictionary = h["map"]
	g.add_child(_card("map", "The map most fought on", str(mp.get("name", dash)) if not mp.is_empty() else dash,
		("%s, %d won" % [Style.plural(int(mp["wars"]), "war"), int(mp["won"])]) if not mp.is_empty() else ""))
	var ne: Dictionary = h["nemesis"]
	g.add_child(_face_card("nemesis", "Your nemesis", ne, ("has beaten you %s in %s" % [Style.plural(int(ne.get("n", 0)), "time"), Style.plural(int(ne.get("wars", 0)), "war")]) if not ne.is_empty() else "Nobody has beaten you twice yet" if wars > 0 else ""))
	var be: Dictionary = h["beaten"]
	g.add_child(_face_card("beaten", "Beaten most", be, ("beaten %s in %s" % [Style.plural(int(be.get("n", 0)), "time"), Style.plural(int(be.get("wars", 0)), "war")]) if not be.is_empty() else "Win a war, and the commander you beat is named here"))
	var rd: Dictionary = Career.road()
	var road_words: String = ""
	if bool(rd["known"]) and int(rd["postings"]) > 0:
		road_words = "; the Marshal's Road walked to its end" if bool(rd["finished"]) else "; on the Marshal's Road, %d of %d postings won" % [int(rd["done"]), int(rd["postings"])]
		var far: Dictionary = rd.get("far", {})
		if int(far.get("won", 0)) > 0:
			road_words += ", and %d of the Far Postings" % int(far["won"])
	g.add_child(_card("decorations", "Decorations", "%d of %d" % [int(h["medals"]), Career.MEDALS.size()], "won at least once" + road_words))
	if counted and int(life.get("from", 0)) > 0:
		var note := Style.label("The battles, lands, capitals and odds are counted from your %s war on, when the record began to keep them." % _nth(int(life["from"]) + 1), 14, Style.MUTED, "italic")
		note.name = "Since"
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.custom_minimum_size = Vector2(200, 0)
		v.add_child(note)
	return panel


func _card(id: String, caption: String, value: String, sub: String) -> Control:
	var p := PanelContainer.new()
	p.name = "Honour_" + id
	p.add_theme_stylebox_override("panel", Style.flat(Color(0.03, 0.045, 0.075, 0.9), Color(Style.GOLD, 0.35), 1, 6, 12))
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	p.custom_minimum_size = Vector2(300, 112)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	p.add_child(v)
	v.add_child(Style.label(caption.to_upper(), 14, Style.GOLD, "bold"))
	var val := Style.label(value, 30 if value.length() <= 12 else 22, Style.CREAM, "display")
	val.name = "Value"
	val.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	val.custom_minimum_size = Vector2(240, 0)
	v.add_child(val)
	var sl := Style.label(sub, 14, Style.PARCH, "italic")
	sl.name = "Sub"
	sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sl.custom_minimum_size = Vector2(240, 0)
	v.add_child(sl)
	return p


func _face_card(id: String, caption: String, who: Dictionary, sub: String) -> Control:
	var p: Control = _card(id, caption, str(who.get("name", "—")) if not who.is_empty() else "—", sub)
	if who.is_empty():
		return p
	## the commander's face beside the words
	var v: VBoxContainer = p.get_child(0)
	p.remove_child(v)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	p.add_child(hb)
	var face := TextureRect.new()
	face.name = "Face"
	face.texture = Style.portrait(str(who["ai"]))
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.custom_minimum_size = Vector2(64, 64)
	face.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(face)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.add_child(v)
	(v.get_node("Value") as Label).add_theme_font_size_override("font_size", 22)
	(v.get_node("Value") as Label).custom_minimum_size = Vector2(180, 0)
	(v.get_node("Sub") as Label).custom_minimum_size = Vector2(180, 0)
	return p


# ================================================================ the decorations case

func _case() -> Control:
	var panel := PanelContainer.new()
	panel.name = "Case"
	panel.add_theme_stylebox_override("panel", Style.panel_box(16))
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_stretch_ratio = 1.15
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	panel.add_child(v)
	var held: Dictionary = record.get("medals", {})
	var top := HBoxContainer.new()
	var t := Style.label("The decorations", 22, Style.GOLD, "display")
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(t)
	top.add_child(Style.label("%d of %d" % [held.size(), Career.MEDALS.size()], 17, Style.PARCH, "bold"))
	v.add_child(top)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var g := HFlowContainer.new()
	g.name = "Grid"
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 6)
	scroll.add_child(g)
	var latest := ""
	var latest_when := ""
	for spec in Career.MEDALS:
		var id: String = str(spec["id"])
		var h: Dictionary = held.get(id, {})
		var cell := Button.new()
		cell.name = "Cell_" + id
		cell.focus_mode = Control.FOCUS_NONE
		cell.custom_minimum_size = Vector2(76, 100)
		cell.add_theme_stylebox_override("normal", Style.flat(Color(0, 0, 0, 0.2), Color(Style.GOLD, 0.0), 0, 6, 2))
		cell.add_theme_stylebox_override("hover", Style.flat(Color(1, 1, 1, 0.06), Color(Style.GOLD, 0.5), 1, 6, 2))
		cell.add_theme_stylebox_override("pressed", Style.flat(Color(1, 1, 1, 0.1), Style.GOLD, 2, 6, 2))
		cell.tooltip_text = "%s\n%s" % [str(spec["name"]), str(spec["for"]) if not h.is_empty() else str(spec["hint"])]
		var md: Control = Medal.new()
		md.setup(id, not h.is_empty(), int(h.get("n", 1)))
		md.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		md.offset_left = 6
		md.offset_right = -6
		md.offset_top = 6
		md.offset_bottom = -6
		md.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(md)
		cell.pressed.connect(func(): pick(id))
		g.add_child(cell)
		_cells[id] = cell
		if not h.is_empty() and str(h.get("last", "")) >= latest_when:
			latest = id
			latest_when = str(h.get("last", ""))
	## the plate: the one picked, what it was for (or what it asks)
	var plate := PanelContainer.new()
	plate.name = "Plate"
	plate.add_theme_stylebox_override("panel", Style.flat(Color(0.03, 0.045, 0.075, 0.95), Color(Style.GOLD, 0.4), 1, 6, 12))
	plate.custom_minimum_size = Vector2(0, 92)
	var ph := HBoxContainer.new()
	ph.add_theme_constant_override("separation", 12)
	plate.add_child(ph)
	_plate_medal = Medal.new()
	_plate_medal.custom_minimum_size = Vector2(48, 68)
	_plate_medal.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	ph.add_child(_plate_medal)
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 1)
	pv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ph.add_child(pv)
	_plate_name = Style.label("", 21, Style.CREAM, "display")
	pv.add_child(_plate_name)
	_plate_for = Style.label("", 17, Style.PARCH, "italic")
	_plate_for.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_plate_for.custom_minimum_size = Vector2(200, 0)
	pv.add_child(_plate_for)
	_plate_when = Style.label("", 14, Style.MUTED, "bold")
	pv.add_child(_plate_when)
	v.add_child(plate)
	pick(latest if latest != "" else str(Career.MEDALS[0]["id"]), true)
	return panel


func pick(id: String, quiet: bool = false) -> void:
	picked = id
	var spec: Dictionary = Career.medal(id)
	var h: Dictionary = (record.get("medals", {}) as Dictionary).get(id, {})
	_plate_medal.setup(id, not h.is_empty(), int(h.get("n", 1)))
	_plate_name.text = str(spec.get("name", id))
	_plate_name.add_theme_color_override("font_color", Style.CREAM if not h.is_empty() else Style.MUTED)
	_plate_for.text = str(spec.get("for", "")) if not h.is_empty() else "Not yet won. " + str(spec.get("hint", ""))
	if h.is_empty():
		_plate_when.text = "The trophy of a commander you have yet to beat." if spec.has("trophy") else ""
	elif int(h.get("n", 1)) > 1:
		_plate_when.text = "Won %d times, the first on %s." % [int(h["n"]), _date(str(h.get("first", "")))]
	else:
		_plate_when.text = "Won on %s." % _date(str(h.get("first", "")))
	for k in _cells.keys():
		(_cells[k] as Button).add_theme_stylebox_override("normal", Style.flat(Color(1, 1, 1, 0.08) if k == id else Color(0, 0, 0, 0.2), Color(Style.GOLD, 0.8 if k == id else 0.0), 1 if k == id else 0, 6, 2))
	if not quiet:
		var a: Node = get_tree().root.get_node_or_null("Audio") if is_inside_tree() else null
		if a != null:
			a.sfx("card", -12.0)


# ================================================================ the six commanders

func _rivals() -> Control:
	var panel := PanelContainer.new()
	panel.name = "Rivals"
	panel.add_theme_stylebox_override("panel", Style.panel_box(14))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	panel.add_child(v)
	v.add_child(Style.label("Against the commanders", 22, Style.GOLD, "display"))
	var held: Dictionary = record.get("medals", {})
	for ai_id in Career.COMMANDERS:
		var vs: Dictionary = Career.versus(ai_id, record)
		var row := HBoxContainer.new()
		row.name = "Rival_" + ai_id
		row.add_theme_constant_override("separation", 10)
		var face := TextureRect.new()
		face.texture = Style.portrait(ai_id)
		face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.custom_minimum_size = Vector2(48, 48)
		if int(vs["wars"]) == 0:
			face.modulate = Color(0.45, 0.45, 0.48)
		row.add_child(face)
		var nv := VBoxContainer.new()
		nv.add_theme_constant_override("separation", -3)
		nv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var level: String = str((Career.Ai.COMMANDERS.get(ai_id, {}) as Dictionary).get("level", "veteran"))
		nv.add_child(Style.label(Career.commander_name(ai_id), 18, Style.CREAM if int(vs["wars"]) > 0 else Style.MUTED, "bold"))
		nv.add_child(Style.label({"recruit": "Easy", "veteran": "Medium", "general": "Hard"}.get(level, "") + "  ·  " + _last_words(vs), 14, Style.PARCH, "italic"))
		nv.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(nv)
		var score := Style.label("—" if int(vs["wars"]) == 0 else "%d – %d" % [int(vs["won"]), int(vs["lost"])], 22, _score_color(vs), "display")
		score.custom_minimum_size = Vector2(70, 0)
		score.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		score.tooltip_text = "Won %d, lost %d, of %s with him at the table.\n(A war somebody else won counts for neither.)" % [int(vs["won"]), int(vs["lost"]), Style.plural(int(vs["wars"]), "war")] if int(vs["wars"]) > 0 else "Not yet met."
		score.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(score)
		var trophy: Control = Medal.new()
		var tid: String = Career.trophy_of(ai_id)
		trophy.setup(tid, held.has(tid), 1)
		trophy.custom_minimum_size = Vector2(26, 38)
		trophy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		trophy.tooltip_text = str(Career.medal(tid).get("name", "")) + ("" if held.has(tid) else ": not yet taken")
		row.add_child(trophy)
		v.add_child(row)
	return panel


func _last_words(vs: Dictionary) -> String:
	if int(vs["wars"]) == 0:
		return NOT_MET
	match str(vs["last"]):
		"won":
			return "you won the last war"
		"lost":
			return "took the last war from you"
	return "the last war went to another"


func _score_color(vs: Dictionary) -> Color:
	if int(vs["wars"]) == 0:
		return Style.MUTED
	if int(vs["won"]) > int(vs["lost"]):
		return Style.GOOD
	if int(vs["won"]) < int(vs["lost"]):
		return Style.CRIMSON.lightened(0.35)
	return Style.CREAM


# ================================================================ the Marshal's Road (v2.8.6)

## v2.8.6 (round 6, L4: a player eight postings into the Road found nothing of it on its own record): the Road
## as the record keeps it, in a line a posting: every posting fought, by its number and name, with its best medal,
## and how many of the ten are won (a medal held, as Tour.medals counts them)
static func road_lines(prog: Dictionary) -> Array:
	var out: Array = []
	for p in Tour.POSTINGS:
		var e: Dictionary = prog.get(str(p["id"]), {}) if typeof(prog.get(str(p["id"]))) == TYPE_DICTIONARY else {}
		var medal: String = str(e.get("medal", ""))
		if medal == "" and int(e.get("tries", 0)) == 0:
			continue
		out.append("%s  %s: %s" % [Tour.number_of(str(p["id"])), str(p["name"]),
			str(Tour.MEDAL_NAMES.get(medal, medal)).to_lower() if medal != "" else "not won yet (%s)" % Style.plural(int(e.get("tries", 0)), "try", "tries")])
	return out


static func road_head(prog: Dictionary) -> String:
	return "The Marshal's Road: %d of %d won" % [int(Tour.medals(prog)["won"]), Tour.POSTINGS.size()]


func _road() -> Control:
	var prog: Dictionary = road_prog if typeof(road_prog) == TYPE_DICTIONARY else Tour.progress()
	var panel := PanelContainer.new()
	panel.name = "Road"
	panel.add_theme_stylebox_override("panel", Style.panel_box(14))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	panel.add_child(v)
	var head := Style.label(road_head(prog), 22, Style.GOLD, "display")
	head.name = "RoadHead"
	v.add_child(head)
	var lines: Array = road_lines(prog)
	var body := Style.label("   ·   ".join(PackedStringArray(lines)) if not lines.is_empty() else "No posting fought yet. The Road is on the title, above New War.", 15, Style.CREAM if not lines.is_empty() else Style.MUTED, "body")
	body.name = "RoadLines"
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(200, 0)
	v.add_child(body)
	return panel


# ================================================================ the wars fought

func _wars() -> Control:
	var panel := PanelContainer.new()
	panel.name = "Wars"
	panel.add_theme_stylebox_override("panel", Style.panel_box(14))
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	panel.add_child(v)
	v.add_child(Style.label("Wars fought", 22, Style.GOLD, "display"))
	var log: Array = record.get("log", [])
	if log.is_empty():
		var none := Style.label("None yet. Win or lose, every war you see through to its end is written here, and the next one starts from it.", 16, Style.MUTED, "italic")
		none.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		none.custom_minimum_size = Vector2(200, 0)
		v.add_child(none)
		return panel
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var list := VBoxContainer.new()
	list.name = "List"
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 3)
	scroll.add_child(list)
	var n := 0
	for i in range(log.size() - 1, -1, -1):
		if n >= WARS_SHOWN:
			break
		n += 1
		var e: Dictionary = log[i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var when := Style.label(_date(str(e.get("when", "")), true), 14, Style.MUTED, "bold")
		when.custom_minimum_size = Vector2(52, 0)
		row.add_child(when)
		var won: bool = bool(e.get("won", false))
		var mark := Style.label("WON" if won else ("" if bool(e.get("table", false)) else _place(e)), 14, Style.GOOD if won else Style.PARCH, "bold")
		mark.custom_minimum_size = Vector2(40, 0)
		row.add_child(mark)
		## (in its words whole, wrapped where the row is short of room: trimmed to "Oren won, o…" at Large, the
		## pre-walk's 05_record, it said nothing of how the war went)
		var words := Style.label(_war_words(e), 15, Style.CREAM, "body")
		words.name = "Words"
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.custom_minimum_size = Vector2(160, 0)
		words.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(words)
		for id in (e.get("medals", []) as Array).slice(0, 4):
			var md: Control = Medal.new()
			md.setup(str(id), true, 1)
			md.custom_minimum_size = Vector2(16, 24)
			md.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			md.tooltip_text = str(Career.medal(str(id)).get("name", id))
			row.add_child(md)
		list.add_child(row)
	return panel


func _war_words(e: Dictionary) -> String:
	var map_name: String = str(e.get("map_name", e.get("map", "")))
	## v2.8.6 (round 6, L4): a war fought as a posting is named as that posting, on its ground
	var post: Dictionary = Tour.posting(str(e.get("posting", ""))) if str(e.get("posting", "")) != "" else {}
	if not post.is_empty():
		map_name = "Posting %s, %s (%s)" % [Tour.number_of(str(post["id"])), str(post["name"]), map_name]
	var rounds: int = int(e.get("rounds", 0))
	if bool(e.get("table", false)):
		return "%s, at one table with %s: %s won in %d rounds" % [map_name, ", ".join(PackedStringArray(e.get("names", []))), str(e.get("winner", "nobody")), rounds]
	var rivals: Array = []
	for r in e.get("rivals", []):
		rivals.append(str(r.get("name", "")).get_slice(" ", str(r.get("name", "")).get_slice_count(" ") - 1))
	var vs: String = (" against " + ", ".join(PackedStringArray(rivals))) if not rivals.is_empty() else ""
	var tut: String = " (the tutorial)" if bool(e.get("tutorial", false)) else ""
	if bool(e.get("won", false)):
		return "%s%s%s, %s in %d rounds" % [map_name, vs, tut, HOW.get(str(e.get("how", "")), "won"), rounds]
	return "%s%s%s: %s won, %s, in %d rounds" % [map_name, vs, tut, str(e.get("winner", "nobody")).get_slice(" ", str(e.get("winner", "")).get_slice_count(" ") - 1), HOW.get(str(e.get("how", "")), ""), rounds]


func _place(e: Dictionary) -> String:
	var p: int = int(e.get("place", 0))
	if p <= 0:
		return ""
	return ["", "1st", "2nd", "3rd", "4th", "5th"][mini(p, 5)]


func _date(iso: String, short: bool = false) -> String:
	## "2026-11-25" -> "25 November 2026" ("25 Nov" when short)
	var parts: PackedStringArray = iso.split("-")
	if parts.size() < 3:
		return iso
	var months := ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
	var mo: String = str(months[clampi(int(parts[1]) - 1, 0, 11)])
	if short:
		return "%d %s" % [int(parts[2]), mo.substr(0, 3)]
	return "%d %s %s" % [int(parts[2]), mo, parts[0]]


func _next_words(r: Dictionary) -> String:
	## what stands between this rank and the next, in a sentence: "7 more merit to Major."
	if str(r.get("next", "")) == "":
		return "The highest rank there is."
	var left: int = int(r.get("need", 0)) - int(r.get("merit", 0))
	var road: bool = str(r.get("asks", "")).contains("Marshal's Road")
	if left > 0 and road:
		return "%d more merit, and the Marshal's Road walked, to %s." % [left, str(r["next"])]
	if left > 0:
		return "%d more merit to %s." % [left, str(r["next"])]
	if road:
		var rd: Dictionary = Career.road()
		return "The baton waits at the end of the Marshal's Road (%d of %d postings won)." % [int(rd["done"]), int(rd["postings"])]
	return "%s next." % str(r["next"])


class _Bar extends Control:
	const Style := preload("res://game/core/style.gd")
	var value := 0.0

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.1), true)
		draw_rect(Rect2(Vector2.ZERO, Vector2(size.x * clampf(value, 0.0, 1.0), size.y)), Style.GOLD, true)
		draw_rect(Rect2(Vector2.ZERO, size), Color(Style.GOLD, 0.5), false, 1.0)


class _Chevron extends Control:
	const Style := preload("res://game/core/style.gd")
	var lit := false
	var current := false

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var pts := PackedVector2Array([Vector2(0, 0), Vector2(w * 0.5, h * 0.55), Vector2(w, 0), Vector2(w, h * 0.45), Vector2(w * 0.5, h), Vector2(0, h * 0.45)])
		var col: Color = Style.GOLD if lit else Color(1, 1, 1, 0.12)
		if current:
			col = Color(1.0, 0.86, 0.5)
		draw_colored_polygon(pts, col)
		if not lit:
			var closed := pts.duplicate()
			closed.append(pts[0])
			draw_polyline(closed, Color(Style.GOLD, 0.35), 1.0, true)
