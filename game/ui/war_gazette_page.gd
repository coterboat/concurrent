## v2.10 the Gazette's front page, printed: game/ui/war_gazette.gd's edition laid out as a broadsheet over the
## ending. Paper and ink, the masthead between rules, the headline, the winner as an engraving, the lead
## beside it, and the columns (old scores, Fortune's ledger, against the odds, the butcher's bill, notices).
##   var page := GazettePage.new(); page.session = s; add_child(page)     # fills its parent; `closed` when done
## It comes down onto the table (a drop, a quarter-turn settling straight, the press's thump) unless films
## are set to Still paintings (Settings "motion" off), when it is simply there. Esc, a click outside the
## paper or its own button folds it away. Words and picture only: it reads the war and writes nothing.
extends Control

const Style := preload("res://game/core/style.gd")
const Gazette := preload("res://game/ui/war_gazette.gd")
const Chronicle := preload("res://game/ui/chronicle.gd")
const LivingPicture := preload("res://game/ui/living_picture.gd")
const AssetHooks := preload("res://game/core/asset_hooks.gd")

signal closed

const PAPER := Color(0.905, 0.86, 0.745)
const PAPER_EDGE := Color(0.80, 0.74, 0.61)
const INK := Color(0.13, 0.105, 0.085)
const INK_SOFT := Color(0.13, 0.105, 0.085, 0.72)
const PAGE_W := 1120.0 ## the paper's most width; it gives way to a smaller screen
const SIDE := 34.0 ## ...and the least it leaves each side
const TOP := 18.0
const FIT_STEPS := [0.93, 0.87, 0.81, 0.75]

const SEPIA := "shader_type canvas_item;
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float g = dot(c.rgb, vec3(0.3, 0.59, 0.11));
	g = smoothstep(0.05, 0.92, g);
	vec3 ink = vec3(0.13, 0.105, 0.085);
	vec3 paper = vec3(0.905, 0.86, 0.745);
	COLOR = vec4(mix(ink, paper, g), c.a);
}"

var session: Node
var an: Dictionary = {} ## Career.annals(session), when the ending already has it
var edition: Dictionary = {} ## what is printed (Gazette.edition), for probes
var said: Array = [] ## [[who, words]] what was said over the ending (game_over.gd `said`): the paper quotes it
var paper: Panel
var still := false ## no drop: set before it enters the tree, or read from Settings "motion"
var settled := false ## the paper lies flat and whole
var type_scale := 1.0 ## the type's size against the page's own (FIT_STEPS, when a war has much to say)
var fitted := false ## the page has been set in type that fits it
var plate_on := true ## v2.10: the engraving of the war is run (it gives way when the words need the room)
var _inner: MarginContainer
var _music_was := ""
var _tween: Tween


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var st: Node = get_tree().root.get_node_or_null("Settings")
	if st != null and str((st.get("data") as Dictionary).get("motion", "all")) == "off":
		still = true
	if edition.is_empty():
		edition = Gazette.edition(session, an)
	_music_was = AssetHooks.paper_music_in(get_tree().root.get_node_or_null("Audio"))
	var shade := ColorRect.new()
	shade.name = "Shade"
	shade.color = Color(0.01, 0.015, 0.03, 0.82)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	paper = Panel.new()
	paper.name = "Paper"
	var sb := StyleBoxFlat.new()
	sb.bg_color = PAPER
	sb.border_color = PAPER_EDGE
	sb.set_border_width_all(2)
	sb.shadow_color = Color(0, 0, 0, 0.55)
	sb.shadow_size = 18
	sb.shadow_offset = Vector2(4, 8)
	paper.add_theme_stylebox_override("panel", sb)
	add_child(paper)
	## (the paper is a sheet of a set size and the page is laid out inside it: a container would grow to the
	## words' first guess at their height, taken before they know their width)
	var rag: Texture2D = Style.tex("res://assets/gazette/paper.webp") ## v2.10: the sheet's own rag paper
	if rag != null:
		var sheet := TextureRect.new()
		sheet.name = "Rag"
		sheet.texture = rag
		sheet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sheet.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		sheet.set_anchors_and_offsets_preset(PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 2)
		sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sheet.modulate = Color(1.0, 0.965, 0.87) ## (its grey-cream brought to PAPER, which the ink's softer greys are mixed for)
		paper.add_child(sheet)
	var inner := MarginContainer.new()
	inner.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	inner.add_theme_constant_override("margin_left", 30)
	inner.add_theme_constant_override("margin_right", 30)
	inner.add_theme_constant_override("margin_top", 12)
	inner.add_theme_constant_override("margin_bottom", 10)
	paper.add_child(inner)
	_inner = inner
	inner.add_child(_build())
	resized.connect(_place)
	_place()
	if still:
		settled = true
	else:
		_drop()
	_fit()


func _fit() -> void:
	## a long war with five commanders has more to say than the sheet holds at Large text: the page is set again
	## in smaller type, a step at a time, until every column holds its words (the first frames of the drop cover it)
	for step in FIT_STEPS:
		await get_tree().process_frame
		if not is_inside_tree():
			return
		var page: Control = _inner.get_child(0)
		if not _runs_over(page):
			break
		if plate_on:
			plate_on = false ## (v2.10: the plate gives way to the words before the type does)
			_inner.remove_child(page)
			page.queue_free()
			_inner.add_child(_build())
			await get_tree().process_frame
			if not is_inside_tree():
				return
			page = _inner.get_child(0)
			if not _runs_over(page):
				break
		type_scale = step
		_inner.remove_child(page)
		page.queue_free()
		_inner.add_child(_build())
	fitted = true


func _runs_over(page: Control) -> bool:
	for col in page.find_child("Columns", true, false).get_children():
		if col is VBoxContainer and (col as Control).get_combined_minimum_size().y > (col as Control).size.y + 0.5:
			return true
	return page.get_combined_minimum_size().y > paper.size.y - 22.0 + 0.5 ## (the sheet's height less its margins: the margin box itself grows with the words)


func _place() -> void:
	## the paper: as wide as PAGE_W where the screen has it, the height of the screen less a margin
	var w: float = minf(PAGE_W, size.x - 2.0 * SIDE)
	var h: float = size.y - 2.0 * TOP
	paper.size = Vector2(w, h)
	paper.position = Vector2((size.x - w) * 0.5, TOP)
	paper.pivot_offset = paper.size * 0.5


func _drop() -> void:
	## the paper comes down onto the table: from above and a little turned, settling straight, then the thump
	paper.modulate.a = 0.0
	paper.scale = Vector2(1.12, 1.12)
	paper.rotation = deg_to_rad(-5.0)
	var rest: float = paper.position.y
	paper.position.y = rest - 70.0
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(paper, "modulate:a", 1.0, 0.18)
	_tween.tween_property(paper, "position:y", rest, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.tween_property(paper, "scale", Vector2.ONE, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.tween_property(paper, "rotation", 0.0, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.chain().tween_callback(func():
		settled = true
		_sfx("press_thump", -7.0))
	_sfx("card", -8.0)


func _exit_tree() -> void:
	AssetHooks.paper_music_out(get_tree().root.get_node_or_null("Audio"), _music_was)


func finish() -> void:
	## the drop brought to its end (a click while it falls; a probe)
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_place()
	paper.modulate.a = 1.0
	paper.scale = Vector2.ONE
	paper.rotation = 0.0
	settled = true


# ---------------------------------------------------------------- the page

func _ink(text: String, size_px: int, kind: String = "body", col: Color = INK) -> Label:
	var l := Style.label(text, int(round(float(size_px) * type_scale)), col, kind)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(160, 0) ## (a wrapping label with no least width asks for a line a word: the paper stood 11,000 px tall)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _rule(thick: int = 1, name_in: String = "") -> ColorRect:
	var r := ColorRect.new()
	if name_in != "":
		r.name = name_in
	r.color = INK
	r.custom_minimum_size = Vector2(0, thick)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


func _vrule() -> ColorRect:
	var r := ColorRect.new()
	r.color = INK_SOFT
	r.custom_minimum_size = Vector2(1, 0)
	r.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


func _build() -> Control:
	var v := VBoxContainer.new()
	v.name = "Page"
	v.add_theme_constant_override("separation", 4)
	var mast := _ink(str(edition.get("masthead", "The Gazette")), 46, "display")
	mast.name = "Masthead"
	mast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mast.autowrap_mode = TextServer.AUTOWRAP_OFF
	var crest: Texture2D = Style.tex("res://assets/gazette/crest.webp") ## v2.10: the paper's device, either side of its name
	if crest == null:
		v.add_child(mast)
	else:
		var top := HBoxContainer.new()
		top.name = "Top"
		mast.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for part in ["CrestLeft", "", "CrestRight"]:
			if part == "":
				top.add_child(mast)
				continue
			var d := TextureRect.new()
			d.name = part
			d.texture = crest
			d.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			d.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			d.custom_minimum_size = Vector2(66, 56) * type_scale
			d.mouse_filter = Control.MOUSE_FILTER_IGNORE
			top.add_child(d)
		v.add_child(top)
	v.add_child(_rule(3))
	var date := _ink(str(edition.get("dateline", "")), 15, "italic")
	date.name = "Dateline"
	date.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(date)
	v.add_child(_rule(1))
	var head := _ink(str(edition.get("headline", "")).to_upper(), 40, "display")
	head.name = "Headline"
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(head)
	var deck := _ink(str(edition.get("deck", "")), 19, "italic")
	deck.name = "Deck"
	deck.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(deck)
	v.add_child(_rule(1))

	var row := HBoxContainer.new()
	row.name = "Columns"
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 16)
	v.add_child(row)
	var cols: Dictionary = {}
	for c in edition.get("columns", []):
		cols[str(c["id"])] = c
	## the lead column: the engraving, the lead story, the long shot
	var c1 := _column(1.25)
	c1.name = "Lead"
	row.add_child(c1)
	var pic: Control = _engraving()
	if pic != null:
		c1.add_child(pic)
	var first := true
	for para in edition.get("lead", []):
		var l := _ink(str(para), 20 if first else 18, "bold" if first else "body")
		l.name = "LeadFirst" if first else "LeadMore"
		c1.add_child(l)
		first = false
	## v2.11 (three players: the middle and right columns half empty after a short war): with no engraving of its own the
	## middle column takes the count, and with no notices the right one takes the great battle
	var plate: Control = _plate() if plate_on else null
	var chart: Control = _count_chart()
	if cols.has("notices"):
		_story(c1, cols.get("battle", {}))
	if chart != null and plate != null:
		c1.add_child(chart)
	row.add_child(_vrule())
	var c2 := _column(1.0)
	c2.name = "Middle"
	row.add_child(c2)
	_story(c2, cols.get("feud", {}))
	_story(c2, cols.get("fortune", {}))
	_story(c2, cols.get("odds", {}))
	if plate != null:
		c2.add_child(plate)
	elif chart != null:
		c2.add_child(chart)
	row.add_child(_vrule())
	var c3 := _column(1.0)
	c3.name = "Right"
	row.add_child(c3)
	if not cols.has("notices"):
		_story(c3, cols.get("battle", {}))
	_story(c3, cols.get("bill", {}))
	_story(c3, cols.get("notices", {}))
	_quotes(c3)

	v.add_child(_rule(1))
	var foot := HBoxContainer.new()
	foot.name = "Foot"
	foot.add_theme_constant_override("separation", 12)
	var imprint := _ink("Printed from the war's own record: every word of it happened.", 14, "italic", INK_SOFT)
	imprint.autowrap_mode = TextServer.AUTOWRAP_OFF
	imprint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	imprint.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	foot.add_child(imprint)
	var b := Style.ink_button("Fold the paper", func(): close(), 18)
	b.name = "Fold"
	b.custom_minimum_size = Vector2(170, 40)
	b.tooltip_text = "Back to the ending (Esc)"
	foot.add_child(b)
	v.add_child(foot)
	return v


func _column(ratio: float) -> VBoxContainer:
	var c := VBoxContainer.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_stretch_ratio = ratio
	c.add_theme_constant_override("separation", 5)
	c.clip_contents = true
	return c


func _story(col: VBoxContainer, c: Dictionary) -> void:
	if c.is_empty():
		return
	if col.get_child_count() > 0:
		var gap := Control.new()
		gap.custom_minimum_size = Vector2(0, 4)
		col.add_child(gap)
		col.add_child(_rule(1))
	var h := _ink(str(c.get("head", "")).to_upper(), 20, "display")
	h.name = "Head_" + str(c.get("id", ""))
	col.add_child(h)
	var k := 0
	for para in c.get("body", []):
		if str(para) == "":
			continue
		var l := _ink(str(para), 18)
		l.name = "Body_%s_%d" % [str(c.get("id", "")), k]
		col.add_child(l)
		k += 1


func _quotes(col: VBoxContainer) -> void:
	## what was said over the ending (the ending prints the same words under its headline), as the paper quotes it
	if said.is_empty() or session == null:
		return
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 4)
	col.add_child(gap)
	col.add_child(_rule(1))
	var h := _ink("HEARD AT THE TABLE", 20, "display")
	h.name = "Head_said"
	col.add_child(h)
	var k := 0
	for pair in said:
		var who: String = str(pair[0])
		var by: String = "the advisor" if who == "advisor" else str(session.name_of(who))
		var q := _ink("“%s”" % str(pair[1]), 19, "italic")
		q.name = "Quote_%d" % k
		col.add_child(q)
		var a := _ink("— %s" % by, 15, "body", INK_SOFT)
		a.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		col.add_child(a)
		k += 1


func _count_chart() -> Control:
	## the count round by round, as the paper's engraver cut it: a line a commander, the winner's the heavy
	## one, and a dashed rule on the round the war turned
	if session == null or (session.history as Array).size() < 3:
		return null
	var box := VBoxContainer.new()
	box.name = "Count"
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 2)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 4)
	box.add_child(gap)
	box.add_child(_rule(1))
	var h := _ink("THE COUNT, ROUND BY ROUND", 20, "display")
	h.name = "Head_count"
	box.add_child(h)
	var ch := _Chart.new()
	ch.name = "CountChart"
	ch.custom_minimum_size = Vector2(0, 110)
	ch.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ch.winner = str(session.winner)
	## (v2.11: "the turn" at round 3 beside "Hask led from the first count to the last": a war never in doubt has none to mark)
	ch.turn = int((edition.get("facts", {}) as Dictionary).get("turn_round", 0)) if str((edition.get("facts", {}) as Dictionary).get("turn_how", "")) != "never" else 0
	for hrec in session.history:
		ch.rounds.append(int(hrec.get("round", 0)))
	for seat in session.seats:
		var pid: String = str(seat["id"])
		var pts: Array = []
		for hrec in session.history:
			pts.append(int((hrec.get("score", {}) as Dictionary).get(pid, 0)))
		ch.series.append({"pid": pid, "name": Chronicle.short_name(session, pid), "pts": pts, "color": Style.seat_color(pid).darkened(0.45)})
	box.add_child(ch)
	return box


class _Chart extends Control:
	var series: Array = [] ## {"pid", "name", "pts": [score a round], "color"}
	var rounds: Array = []
	var winner := ""
	var turn := 0
	var turn_x := -1.0 ## where the turn's rule was drawn (for the probe)
	var turn_slip := Rect2()

	func _draw() -> void:
		var f: Font = Style.font("body")
		var fi: Font = Style.font("italic")
		var top := 1
		for sr in series:
			for v in sr["pts"]:
				top = maxi(top, int(v))
		var n: int = rounds.size()
		if n < 2:
			return
		var left := 26.0
		var right := 78.0
		var area := Rect2(left, 20.0, size.x - left - right, size.y - 42.0) ## (room above for the turn's words, clear of every line)
		## the frame: a floor and a wall, and the top figure
		draw_line(area.position + Vector2(0, area.size.y), area.end, INK, 1.0)
		draw_line(area.position, area.position + Vector2(0, area.size.y), INK, 1.0)
		draw_string(f, Vector2(0, area.position.y + 6.0), str(top), HORIZONTAL_ALIGNMENT_LEFT, left - 6.0, 13, INK_SOFT)
		draw_string(f, Vector2(0, area.end.y + 3.0), "0", HORIZONTAL_ALIGNMENT_LEFT, left - 6.0, 13, INK_SOFT)
		for i in n:
			var x: float = area.position.x + area.size.x * float(i) / float(n - 1)
			var rn: int = int(rounds[i])
			if rn > 0 and (n <= 10 or rn % 2 == 0):
				draw_string(f, Vector2(x - 10.0, area.end.y + 16.0), str(rn), HORIZONTAL_ALIGNMENT_CENTER, 20.0, 13, INK_SOFT)
			if rn == turn and turn > 0:
				turn_x = x
				draw_dashed_line(Vector2(x, area.position.y), Vector2(x, area.end.y), INK, 1.5, 5.0)
				var tw: float = fi.get_string_size("the turn", HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
				var at := Vector2(clampf(x - tw * 0.5, area.position.x, area.end.x - tw), area.position.y - 5.0)
				turn_slip = Rect2(at + Vector2(-2, -12), Vector2(tw + 4.0, 16.0))
		## the lines, the winner's last and heaviest; each named at its end, the names kept off one another
		var order: Array = series.duplicate()
		order.sort_custom(func(a, b): return (str(a["pid"]) == winner) < (str(b["pid"]) == winner))
		var ends: Array = []
		for sr in order:
			var pts := PackedVector2Array()
			for i in n:
				pts.append(Vector2(area.position.x + area.size.x * float(i) / float(n - 1), area.end.y - area.size.y * float(int(sr["pts"][i])) / float(top)))
			var heavy: bool = str(sr["pid"]) == winner
			draw_polyline(pts, sr["color"], 3.0 if heavy else 1.6, true)
			for pt in pts:
				draw_circle(pt, 3.0 if heavy else 2.0, sr["color"])
			ends.append([pts[n - 1].y, sr])
		ends.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
		if turn_slip.size.x > 0.0:
			draw_string(fi, turn_slip.position + Vector2(2, 12), "the turn", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK)
		var last_y := -100.0
		for e in ends:
			var y: float = maxf(float(e[0]) + 4.0, last_y + 14.0)
			last_y = y
			var sr2: Dictionary = e[1]
			draw_string(Style.font("bold") if str(sr2["pid"]) == winner else f, Vector2(area.end.x + 6.0, y), str(sr2["name"]), HORIZONTAL_ALIGNMENT_LEFT, right - 8.0, 14, sr2["color"])


func _plate() -> Control:
	## v2.10: the engraving of the war (war_gazette.gd `_plate` says which), at the foot of the middle column
	var pl: Dictionary = edition.get("plate", {})
	var tex: Texture2D = Style.tex("res://assets/gazette/plate_%s.webp" % str(pl.get("id", ""))) if not pl.is_empty() else null
	if tex == null:
		return null
	var box := VBoxContainer.new()
	box.name = "Plate"
	box.add_theme_constant_override("separation", 2)
	box.add_child(_rule(1))
	var t := TextureRect.new()
	t.name = "PlateArt"
	t.texture = tex
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.custom_minimum_size = Vector2(0, 172)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(t)
	LivingPicture.over(t, tex.resource_path) ## v2.11: the engraving stirs a little
	var cap := _ink(str(pl["caption"]), 14, "italic", INK_SOFT)
	cap.name = "PlateCaption"
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(cap)
	return box


func _engraving() -> Control:
	## the winner, as the paper's engraver had him: the portrait in ink on the paper, a caption under it
	var w: String = str(edition.get("portrait", ""))
	if w == "" or session == null:
		return null
	var who: String = str(session.seat(w).get("portrait", ""))
	var tex: Texture2D = Style.portrait(who + "_triumphant") if who != "" else null
	if tex == null and who != "":
		tex = Style.portrait(who)
	if tex == null:
		return null
	var box := VBoxContainer.new()
	box.name = "Engraving"
	box.add_theme_constant_override("separation", 2)
	var frame := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(PAPER.r * 0.95, PAPER.g * 0.95, PAPER.b * 0.94)
	sb.border_color = INK
	sb.set_border_width_all(1)
	sb.set_content_margin_all(3)
	frame.add_theme_stylebox_override("panel", sb)
	frame.custom_minimum_size = Vector2(0, 200 if size.y >= 860.0 else 130) ## (Large text: the page is 783 tall, and the words come first)
	var t := TextureRect.new()
	t.name = "Portrait"
	t.texture = tex
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = SEPIA
	var mat := ShaderMaterial.new()
	mat.shader = sh
	t.material = mat
	frame.add_child(t)
	box.add_child(frame)
	var cap := _ink(str(edition.get("caption", "")), 14, "italic", INK_SOFT)
	cap.name = "Caption"
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(cap)
	return box


# ---------------------------------------------------------------- the way out

func close() -> void:
	closed.emit()
	queue_free()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not settled:
			finish()
		elif not paper.get_global_rect().has_point(event.global_position):
			close()
		accept_event()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if Style.is_fullscreen_key(event):
		return
	if event.keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()


func _sfx(name_in: String, db: float) -> void:
	var a: Node = get_tree().root.get_node_or_null("Audio") if is_inside_tree() else null
	if a != null:
		a.call("sfx", name_in, db)
