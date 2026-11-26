## v2.7: the service record, from the title (docs/V27_PLAN.md, contract 4): the rank and how far to the
## next, the decorations case (the earned ones bright, the rest as outlines with what they ask), your
## record against each of the six commanders beside their face, and the wars fought.
## `var main`, fills the screen, and leaves by `main.show_title()`.
extends Control

const Style := preload("res://game/core/style.gd")
const Career := preload("res://game/core/career.gd")
const Medal := preload("res://game/ui/medal.gd")

const WARS_SHOWN := 12
const HOW := {"points": "on points", "conquest": "the last standing", "domination": "holding the world", "capitals": "by the capitals", "orders": "by sealed orders"}

var main: Control
var record: Dictionary = {} ## Career.read(), on _ready (a probe may hand one in)
var picked := "" ## the decoration shown in the plate under the case
var _cells := {} ## id -> its button in the case
var _plate_name: Label
var _plate_for: Label
var _plate_when: Label
var _plate_medal: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if record.is_empty():
		record = Career.read()
	var bg := TextureRect.new()
	bg.texture = Style.tex("res://assets/tex/parchment.webp")
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bg.stretch_mode = TextureRect.STRETCH_TILE
	bg.modulate = Color(0.22, 0.2, 0.18)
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
	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 16)
	v.add_child(row)
	row.add_child(_case())
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 12)
	row.add_child(right)
	right.add_child(_rivals())
	right.add_child(_wars())
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.4)


func _back() -> void:
	if main != null:
		main.show_title()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_back()


# ================================================================ the head: who, and what rank

func _head() -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 24)
	var who := VBoxContainer.new()
	who.add_theme_constant_override("separation", -2)
	who.custom_minimum_size = Vector2(300, 0)
	who.add_child(Style.label("SERVICE RECORD", 16, Style.GOLD, "bold"))
	var name: String = str(record.get("name", ""))
	var nm := Style.label(name if name != "" else "Commander", 36, Style.CREAM, "display")
	nm.clip_text = true
	nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	nm.custom_minimum_size = Vector2(300, 0)
	who.add_child(nm)
	var wars: int = int(record.get("wars", 0))
	var won: int = int(record.get("won", 0))
	var tally := "No wars yet: every war you see through is kept here." if wars == 0 else "%s fought, %d won%s" % [Style.plural(wars, "war"), won,
		(" · the best run %d in a row" % int(record.get("best_streak", 0))) if int(record.get("best_streak", 0)) >= 2 else ""]
	var tl := Style.label(tally, 17, Style.PARCH, "italic")
	tl.name = "Tally"
	who.add_child(tl)
	h.add_child(who)
	## the rank, its line, and the way to the next
	var r: Dictionary = Career.rank(record)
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
		return "not yet met"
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
