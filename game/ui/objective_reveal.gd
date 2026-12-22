## v2.7 a sealed order, opened. The first time a commander sits down to their own sheet in a war of Secret orders
## (and when an order gives way to a new one), the order comes to the table folded under a wax seal; the seal
## cracks, the parchment opens, and when it's read it flies down onto its plate, where it stays all war.
## Space, Enter, Esc or "To the table" puts it there. objective_plate.gd opens it and catches it. The war lane.
extends Control

const Style := preload("res://game/core/style.gd")
const ObjectiveBar := preload("res://game/ui/objective_bar.gd")

signal done(flew: bool)

const PARCH := Color(0.93, 0.87, 0.74, 0.98)
const INK := Color(0.14, 0.09, 0.05)
const CRIMSON_INK := Color(0.5, 0.12, 0.07)
const BROWN := Color(0.42, 0.26, 0.1)

var order: Dictionary = {}
var who := "" ## the commander's name ("You" is "your")
var heading := "SEALED ORDERS"
var words := "" ## the progress, in the order's own terms
var target: Callable ## -> Rect2: where it flies to (the plate, on the screen)
var card: PanelContainer
var _dim: ColorRect
var _seal: TextureRect
var _content: VBoxContainer
var _closing := false
var opened := false ## the seal has cracked and the order can be read (the probe reads it)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_dim = ColorRect.new()
	_dim.color = Color(0, 0, 0, 0.0)
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)
	card = PanelContainer.new()
	card.add_theme_stylebox_override("panel", Style.flat(PARCH, Color(0.36, 0.18, 0.08), 3, 10, 26))
	card.custom_minimum_size = Vector2(560, 0)
	center.add_child(card)
	_content = VBoxContainer.new()
	_content.add_theme_constant_override("separation", 10)
	card.add_child(_content)
	var top := HBoxContainer.new()
	_content.add_child(top)
	var h := Style.label(heading, 15, BROWN, "display")
	h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(h)
	top.add_child(Style.label("For %s eyes only" % Style.owns(who), 16, INK, "italic"))
	var t := Style.label(str(order.get("title", "")), 40, CRIMSON_INK, "display")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.name = "Title"
	_content.add_child(t)
	var rule := ColorRect.new()
	rule.color = Color(INK, 0.35)
	rule.custom_minimum_size = Vector2(0, 2)
	_content.add_child(rule)
	var body := Style.label(str(order.get("text", "")), 21, INK, "bold")
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(500, 0)
	body.name = "Text"
	_content.add_child(body)
	var prog := HBoxContainer.new()
	prog.add_theme_constant_override("separation", 12)
	_content.add_child(prog)
	var bar := ObjectiveBar.new()
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var of: int = int(order.get("of", 0))
	bar.set_to(float(order.get("done", 0)) / float(maxi(of, 1)), of, true)
	prog.add_child(bar)
	prog.add_child(Style.label(words, 17, INK, "italic"))
	var foot := Style.label("Carry it out, hold it through the round after, and the war is yours (in the last round, carrying it out is enough). Every rival holds an order of their own, sealed.", 16, BROWN, "italic")
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	foot.custom_minimum_size = Vector2(500, 0)
	_content.add_child(foot)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	_content.add_child(row)
	var go := Style.button("To the table", func(): close(true), 240, 21)
	go.name = "Go"
	row.add_child(go)
	_seal = TextureRect.new()
	_seal.texture = Style.icon("seal")
	_seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_seal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_seal.custom_minimum_size = Vector2(132, 132)
	_seal.size = Vector2(132, 132)
	_seal.pivot_offset = Vector2(66, 66)
	_seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_seal)
	_open.call_deferred()


func _open() -> void:
	## folded under its seal, then the seal cracks and the order opens
	card.reset_size()
	await get_tree().process_frame
	card.pivot_offset = card.size * 0.5
	card.scale = Vector2(0.92, 0.06)
	_content.modulate.a = 0.0
	_seal.position = card.get_global_rect().get_center() - _seal.size * 0.5 - global_position
	_seal.scale = Vector2(1.5, 1.5)
	_seal.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(_dim, "color:a", 0.62, 0.25)
	tw.parallel().tween_property(_seal, "modulate:a", 1.0, 0.18)
	tw.parallel().tween_property(_seal, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.45)
	tw.tween_callback(_crack)
	tw.tween_property(_seal, "scale", Vector2(1.45, 1.45), 0.26).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_seal, "rotation", 0.5, 0.26)
	tw.parallel().tween_property(_seal, "modulate:a", 0.0, 0.26)
	tw.parallel().tween_property(card, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_content, "modulate:a", 1.0, 0.35).set_delay(0.12)
	tw.tween_callback(func(): opened = true)


func _crack() -> void:
	Audio.sfx("reveal", -2.0)
	var chips := _Chips.new()
	chips.position = _seal.position + _seal.size * 0.5
	add_child(chips)


func close(fly: bool) -> void:
	## onto its plate (or, without one, away)
	if _closing:
		return
	_closing = true
	Audio.sfx("card", -4.0)
	var to: Rect2 = target.call() if target.is_valid() else Rect2()
	var tw := create_tween()
	tw.tween_property(_dim, "color:a", 0.0, 0.4)
	tw.parallel().tween_property(_seal, "modulate:a", 0.0, 0.1)
	if fly and to.size.x > 4.0:
		var k: float = clampf(to.size.x / maxf(card.size.x, 1.0), 0.1, 1.0)
		var at: Vector2 = to.get_center() - card.size * 0.5
		tw.parallel().tween_property(card, "global_position", at, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		tw.parallel().tween_property(card, "scale", Vector2(k, k), 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		tw.parallel().tween_property(card, "modulate:a", 0.0, 0.18).set_delay(0.36)
	else:
		tw.parallel().tween_property(card, "modulate:a", 0.0, 0.3)
	tw.tween_callback(func():
		done.emit(fly)
		queue_free())


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]:
		close(true)
		get_viewport().set_input_as_handled()


func _gui_input(e: InputEvent) -> void:
	## a click outside the order puts it on the table too
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and opened and not card.get_global_rect().has_point(e.global_position):
		close(true)
		accept_event()


class _Chips extends Control:
	## chips of red wax, flying off the cracked seal
	var _t := 0.0
	var _bits: Array = []

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		for i in 9:
			var a: float = TAU * float(i) / 9.0 + randf_range(-0.25, 0.25)
			_bits.append({"v": Vector2(cos(a), sin(a)) * randf_range(170.0, 300.0), "r": randf_range(3.0, 6.5), "spin": randf_range(-6.0, 6.0)})

	func _process(delta: float) -> void:
		_t += delta
		if _t > 0.75:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		var fade: float = clampf(1.0 - _t / 0.75, 0.0, 1.0)
		for b in _bits:
			var p: Vector2 = (b["v"] as Vector2) * _t + Vector2(0, 420.0) * _t * _t
			var r: float = float(b["r"])
			var a: float = float(b["spin"]) * _t
			var pts := PackedVector2Array()
			for k in 5:
				var ang: float = a + TAU * float(k) / 5.0
				pts.append(p + Vector2(cos(ang), sin(ang)) * r * (1.0 if k % 2 == 0 else 0.7))
			draw_colored_polygon(pts, Color(0.62, 0.08, 0.06, fade))
