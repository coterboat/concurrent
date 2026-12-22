## v2.9g THE GAZETTE's front page (game/core/gazette.gd picks it and writes its words). Over the round's report as it
## opens: a broadsheet with its masthead, the round for a dateline, one headline, the engraving for the kind of moment,
## and two lines of copy. Up HOLD_SECS, then gone; one click or one key puts it away sooner, and that click or key does
## nothing else. It speaks no line: a voice the round starts plays under it, and its rustle stays quiet while one does.
## Off in Settings ("The Gazette"), and never in the tutorial's war. With no engraving accepted (none is installed until
## the owner's review), the plate is drawn: engraved rules, hatching and a cartouche naming the place.
extends Control

const Style := preload("res://game/core/style.gd")
const Gazette := preload("res://game/core/gazette.gd")

const INK := Color(0.12, 0.1, 0.08)
const PAPER := Color(0.93, 0.89, 0.79)
const PAPER_EDGE := Color(0.78, 0.71, 0.58)
const FADE_IN := 0.22
const FADE_OUT := 0.35

signal gone

var data: Dictionary = {}
var _sheet: PanelContainer
var _leaving := false
var _shown_at := 0
var _hold_ms := 2420
var left_after := -1.0 ## seconds of the wall clock it was up (a probe reads it)
var plate: Control ## the engraving, or the drawn plate (a probe reads which)
var headline_label: Label
var copy_labels: Array = []


static func offer(gs: Control, session: Node) -> Control:
	## the one call from the round's report (game_screen.gd `_on_phase`, RECAP): the page for the round just played,
	## or null when the round printed nothing, the Gazette is off, or this is the tutorial's war
	if session == null or bool(session.config.get("tutorial", false)) or session.winner != "":
		return null
	var st: Node = gs.get_node_or_null("/root/Settings")
	if st != null and not bool(st.get_value("gazette", true)):
		return null
	var d: Dictionary = Gazette.front_page(session)
	if d.is_empty():
		return null
	var old: Node = gs.get_node_or_null("Gazette")
	if old != null:
		old.free()
	var page: Control = load("res://game/ui/gazette_page.gd").new()
	page.name = "Gazette"
	page.data = d
	gs.add_child(page)
	return page


func _ready() -> void:
	add_to_group("veil") ## faces' words wait under it (leader_face.gd veiled)
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.02, 0.04, 0.55)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var c := CenterContainer.new()
	c.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	_sheet = PanelContainer.new()
	var box := StyleBoxFlat.new()
	box.bg_color = PAPER
	box.border_color = PAPER_EDGE
	box.set_border_width_all(3)
	box.shadow_color = Color(0, 0, 0, 0.55)
	box.shadow_size = 18
	box.set_content_margin_all(26)
	box.content_margin_top = 18
	_sheet.add_theme_stylebox_override("panel", box)
	_sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(_sheet)
	var room: Vector2 = get_viewport_rect().size
	var w: float = minf(680.0, room.x - 120.0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	v.custom_minimum_size = Vector2(w, 0)
	_sheet.add_child(v)
	## the masthead, its ornament (or a rule) above
	var orn: String = Gazette.art_path("masthead")
	if orn != "":
		var o := TextureRect.new()
		o.texture = Style.tex(orn)
		o.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		o.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		o.custom_minimum_size = Vector2(0, 46)
		v.add_child(o)
	var mast := Style.label(str(data.get("masthead", Gazette.MASTHEAD)), 40, INK, "display")
	mast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(mast)
	v.add_child(_Rule.new(true))
	var date := Style.label(str(data.get("dateline", "")).to_upper(), 15, INK.lightened(0.15), "bold")
	date.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(date)
	v.add_child(_Rule.new(false))
	headline_label = Style.label(str(data.get("headline", "")), 34, INK, "display")
	headline_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	headline_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	headline_label.custom_minimum_size = Vector2(w, 0)
	v.add_child(headline_label)
	## the engraving: the accepted one for this kind, else the drawn plate
	var ph: float = clampf(room.y - 470.0, 150.0, 300.0)
	var art: String = Gazette.art_path(str(data.get("art", "")))
	if art != "" and Style.tex(art) != null:
		var t := TextureRect.new()
		t.texture = Style.tex(art)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		t.self_modulate = Color(1.0, 0.97, 0.9)
		plate = t
	else:
		var p := _Plate.new()
		p.caption = _place()
		p.kind = str(data.get("kind", ""))
		plate = p
	plate.custom_minimum_size = Vector2(w, ph)
	plate.clip_contents = true
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.name = "Plate"
	v.add_child(plate)
	for line in data.get("lines", []):
		var l := Style.label(str(line), 19, INK, "italic")
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(w, 0)
		v.add_child(l)
		copy_labels.append(l)
	var hint := Style.label("Click or press any key", 13, INK.lightened(0.45), "body")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(hint)
	## it arrives: a broadsheet tossed on the table (at once with Films set to stills)
	_shown_at = Time.get_ticks_msec()
	var still: bool = _setting("motion", "all") == "off"
	_sheet.pivot_offset = Vector2(w * 0.5 + 26.0, 300.0)
	_sheet.rotation_degrees = -1.2
	if not still:
		modulate.a = 0.0
		_sheet.scale = Vector2(0.92, 0.92)
		var tw := create_tween().set_parallel(true)
		tw.tween_property(self, "modulate:a", 1.0, FADE_IN)
		tw.tween_property(_sheet, "scale", Vector2.ONE, FADE_IN + 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var au: Node = get_node_or_null("/root/Audio")
	if au != null and not bool(au.call("voice_playing")):
		au.call("sfx", "reveal", -9.0) ## (never over a voice: the advisor's word comes first)
	_hold_ms = int((Gazette.HOLD_SECS + (0.0 if still else FADE_IN)) * 1000.0)


func _process(_delta: float) -> void:
	## its hold is the wall clock's, read every frame as the phase banner's is (phase_banner.gd, M3): a timer counts
	## the frames' steps, and came out 1.9 s for 2.2 on a slow box
	if not _leaving and Time.get_ticks_msec() - _shown_at >= _hold_ms:
		leave()


func _setting(key: String, fallback: String) -> String:
	var st: Node = get_node_or_null("/root/Settings")
	return str(st.get_value(key, fallback)) if st != null else fallback


func _place() -> String:
	## the plate's cartouche: the land, else the region, the headline names
	return str(data.get("place", ""))


func up() -> bool:
	return is_inside_tree() and not _leaving


func leave() -> void:
	## gone: its hold over, or a click or key
	if _leaving or not is_inside_tree():
		return
	_leaving = true
	left_after = (Time.get_ticks_msec() - _shown_at) / 1000.0
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	remove_from_group("veil")
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, FADE_OUT if Time.get_ticks_msec() - _shown_at > 1000 else 0.12)
	tw.tween_callback(func():
		gone.emit()
		queue_free())


func _input(e: InputEvent) -> void:
	## one click or one key puts it away, and does nothing else (not the report's Continue, not the voice's skip)
	if _leaving:
		return
	var press: bool = (e is InputEventKey and (e as InputEventKey).pressed and not (e as InputEventKey).echo) \
		or (e is InputEventMouseButton and (e as InputEventMouseButton).pressed)
	if press:
		get_viewport().set_input_as_handled()
		leave()


class _Rule extends Control:
	## a broadsheet's rule: a thick and a thin line (double), or one hairline
	var double := false

	func _init(d: bool) -> void:
		double = d
		custom_minimum_size = Vector2(0, 8 if d else 4)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var ink := Color(0.12, 0.1, 0.08)
		if double:
			draw_rect(Rect2(0, 0, size.x, 3), ink)
			draw_rect(Rect2(0, 5, size.x, 1), ink)
		else:
			draw_rect(Rect2(0, 1, size.x, 1), ink)


class _Plate extends Control:
	## the fallback engraving: a double-ruled frame, fine diagonal hatching growing darker to the edges, and a
	## cartouche in the middle with the place named in it
	var caption := ""
	var kind := ""

	func _draw() -> void:
		var ink := Color(0.12, 0.1, 0.08)
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, Color(0.89, 0.85, 0.74))
		## hatching: lines at 45 degrees, closer near the frame
		var step := 7.0
		var x := -size.y
		while x < size.x:
			draw_line(Vector2(x, size.y), Vector2(x + size.y, 0), Color(ink, 0.13), 1.0)
			x += step
		var x2 := 0.0
		while x2 < size.x + size.y:
			draw_line(Vector2(x2, size.y), Vector2(x2 - size.y, 0), Color(ink, 0.07), 1.0)
			x2 += step * 2.0
		## a burst of engraved rays from the middle, as behind a period vignette's cartouche
		var mid := size * 0.5
		var reach: float = size.length()
		for k in 72:
			var ang: float = TAU * float(k) / 72.0
			var dir := Vector2(cos(ang), sin(ang))
			draw_line(mid + dir * 60.0, mid + dir * reach, Color(ink, 0.16 if k % 2 == 0 else 0.08), 1.0)
		## a vignette of heavier lines in the corners
		for i in 6:
			var inset := 10.0 + i * 3.0
			draw_rect(Rect2(Vector2(inset, inset), size - Vector2(inset, inset) * 2.0), Color(ink, 0.05), false, 1.0)
		## the frame
		draw_rect(Rect2(Vector2(2, 2), size - Vector2(4, 4)), ink, false, 3.0)
		draw_rect(Rect2(Vector2(9, 9), size - Vector2(18, 18)), ink, false, 1.0)
		## the cartouche
		var c := size * 0.5
		var cw: float = minf(size.x * 0.62, 420.0)
		var ch := 74.0
		var box := Rect2(c - Vector2(cw, ch) * 0.5, Vector2(cw, ch))
		draw_rect(box, Color(0.93, 0.89, 0.79))
		draw_rect(box, ink, false, 2.0)
		draw_rect(box.grow(-5), ink, false, 1.0)
		for side in [-1.0, 1.0]:
			var tip := Vector2(c.x + side * (cw * 0.5 + 26.0), c.y)
			var base := Vector2(c.x + side * cw * 0.5, c.y)
			draw_colored_polygon(PackedVector2Array([base + Vector2(0, -16), tip, base + Vector2(0, 16)]), Color(0.93, 0.89, 0.79))
			draw_polyline(PackedVector2Array([base + Vector2(0, -16), tip, base + Vector2(0, 16)]), ink, 1.5)
		var f: Font = Style.font("display")
		var word: String = caption.to_upper() if caption != "" else "EXTRAORDINARY"
		var fs := 22
		while fs > 12 and f.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > cw - 30.0:
			fs -= 1
		var ws: Vector2 = f.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
		draw_string(f, Vector2(c.x - ws.x * 0.5, c.y + fs * 0.35), word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ink)
