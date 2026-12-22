## A question over the screen, its answers as buttons (v2.5: the title's, How to Play's and the setup's,
## before a new war takes the place of the one that's saved).
##
## v2.7: every question the game asks is this one, the war's pause menu, its defeat and its unplaced
## recruits too (game_screen.gd's _confirm hands them here). Dressed as the game is: the screen behind
## goes soft and dark, the panel has its name and a crimson rule, and the answers stand in a column,
## the safe one first. One answer is lit: Enter (or Space) gives it, the arrow keys and the mouse move
## the light, and Esc closes the question with no answer given, which is every question's "go back"
## (Resume, Keep my war, Watch the rest). Any answer closes it.
extends Control

const Style := preload("res://game/core/style.gd")
const Tour := preload("res://game/tour/tour.gd")
const SessionScript := preload("res://game/core/session.gd")

signal closed ## it has gone (an answer, or Esc), before the answer's own work is done

## an Enter or a Space still coming down from the battles mustn't answer a question nobody has read
const KEY_HOLD_MS := 350
const BTN_W := 360
const BTN_H := 52 ## (47 real pixels on a 1366×768 laptop at Large text, the smallest a dialog is drawn)
const LINED_W := 480 ## the answers when one of them carries a line of what it does
const LINED_H := 80 ## (the plate's borders take 16 px top and bottom: room for a name and its line inside)

var title := ""
var body := ""
var choices: Array = [] ## [[label, Callable], ...] or [[label, Callable, a line of what it does], ...], the safe answer first
var kicker := "" ## a small line over the title; in a war it says which war by itself (the map, the round)
var lit := 0 ## the answer Enter gives
var buttons: Array = []
var _born := 0
var _panel: Control
var _dim: ColorRect

const SOFT := """
shader_type canvas_item;
uniform sampler2D screen : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform float show = 1.0;
void fragment() {
	// the screen behind, out of focus (four taps of a small mip) and darker toward the corners
	vec2 px = SCREEN_PIXEL_SIZE * 3.0;
	float lod = 2.0 * show;
	vec3 c = textureLod(screen, SCREEN_UV + vec2(px.x, px.y), lod).rgb
		+ textureLod(screen, SCREEN_UV + vec2(-px.x, px.y), lod).rgb
		+ textureLod(screen, SCREEN_UV + vec2(px.x, -px.y), lod).rgb
		+ textureLod(screen, SCREEN_UV + vec2(-px.x, -px.y), lod).rgb;
	c *= 0.25;
	float edge = smoothstep(0.2, 0.75, distance(SCREEN_UV, vec2(0.5)));
	float dark = (0.5 + 0.28 * edge) * show;
	COLOR = vec4(mix(c, vec3(0.012, 0.02, 0.045), dark), 1.0);
}
"""
static var _soft: Shader


static func backdrop() -> ColorRect:
	## the screen behind a question, soft and dark (the settings panel and the setup's rules card wear it too)
	if _soft == null:
		_soft = Shader.new()
		_soft.code = SOFT
	var d := ColorRect.new()
	d.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = _soft
	d.material = mat
	return d


static func answers(host: Control, row: Array, first: int = 0) -> Node:
	## v2.7 (the gate's pre-walk: in the seal's stops no answer looked lit, and Dad's readme says "Enter: answer
	## a question with the lit choice"). A question that builds its own card (the tutorial's stop, the walk-in
	## warning) answers as this dialog does: one call after its buttons are made, the safe answer first
	##   Confirm.answers(root, [safe_button, other_button, ...])
	## lights the first, Enter or Space gives the lit one (not in its first moment), the arrows and the mouse move
	## the light. Esc stays the caller's (game_screen.gd closes its _modal). Returns the keeper (a Node in host)
	var keeper := _Answers.new()
	keeper.name = "Answers"
	keeper.buttons = row.filter(func(x): return x is Button)
	keeper.lit = clampi(first, 0, maxi(0, keeper.buttons.size() - 1))
	host.add_child(keeper)
	return keeper


static func lit_answer(host: Node) -> Button:
	## (for the probes) the answer Enter gives under host, drawn lit: this dialog's own, or an answers() keeper's
	## (null when there is none, or it isn't drawn so)
	if host == null:
		return null
	var keeper: Node = host if host is _Answers else host.find_child("Answers", true, false)
	if keeper is _Answers:
		return (keeper as _Answers).lit_button()
	if host.get_script() == load("res://game/ui/confirm.gd"):
		var i: int = int(host.get("lit"))
		return host.buttons[i] if host.is_lit(i) else null
	return null


class _Answers extends Node:
	## the light and the keys over a row of answers someone else laid out (answers() above)
	var buttons: Array = []
	var lit := 0
	var _born := 0

	func _ready() -> void:
		_born = Time.get_ticks_msec()
		for i in buttons.size():
			(buttons[i] as Button).mouse_entered.connect(func(): light(i))
		light(lit)

	func light(i: int) -> void:
		if buttons.is_empty():
			return
		lit = posmod(i, buttons.size())
		for j in buttons.size():
			if is_instance_valid(buttons[j]):
				Style.light(buttons[j], j == lit)

	func lit_button() -> Button:
		if lit >= buttons.size() or not is_instance_valid(buttons[lit]):
			return null
		var b: Button = buttons[lit]
		return b if b.get_theme_color("font_color") == Style.GOLD and b.has_theme_stylebox_override("normal") else null

	func _input(e: InputEvent) -> void:
		if not (e is InputEventKey) or not e.pressed or e.echo or buttons.is_empty():
			return
		var host: Node = get_parent()
		if host == null or host.is_queued_for_deletion() or not (host is CanvasItem and (host as CanvasItem).is_visible_in_tree()):
			return
		var k: InputEventKey = e
		if k.ctrl_pressed or k.meta_pressed or k.alt_pressed:
			return ## (ctrl-enter is the war's seal: never an answer)
		if k.keycode == KEY_UP or k.keycode == KEY_LEFT or (k.keycode == KEY_TAB and k.shift_pressed):
			light(lit - 1)
		elif k.keycode == KEY_DOWN or k.keycode == KEY_RIGHT or k.keycode == KEY_TAB:
			light(lit + 1)
		elif k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER or k.keycode == KEY_SPACE:
			if Time.get_ticks_msec() - _born >= KEY_HOLD_MS and is_instance_valid(buttons[lit]):
				(buttons[lit] as Button).pressed.emit()
		else:
			return
		get_viewport().set_input_as_handled()


static func saved_war_line() -> String:
	## the saved war, as the title's Continue names it ("" when there is none)
	if not SessionScript.has_save():
		return ""
	var info: Dictionary = SessionScript.save_summary()
	if info.is_empty():
		return ""
	var post: Dictionary = Tour.posting(Tour.posting_of(info))
	if not post.is_empty():
		return "Your posting, %s, is saved at round %s." % [str(post["name"]), info.get("round", "?")]
	return "Your war on %s is saved at round %s." % [info.get("map", ""), info.get("round", "?")]


func _ready() -> void:
	add_to_group("veil") ## v2.8.1 (F13): faces' words stay under it (leader_face.gd veiled)
	_born = Time.get_ticks_msec()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_dim = backdrop()
	var mat: ShaderMaterial = _dim.material
	add_child(_dim)
	var c := CenterContainer.new()
	c.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Style.panel_box(30))
	c.add_child(p)
	_panel = p
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	p.add_child(v)
	var kick: String = kicker if kicker != "" else _war_line()
	if kick != "":
		var k := Style.label(kick.to_upper(), 14, Style.GOLD, "bold")
		k.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(k)
	var t := Style.label(title, 32, Style.CREAM, "display")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var rule := Style.rule(72, 3)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(rule)
	if body != "":
		var b := Style.label(body, 19, Style.PARCH)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.custom_minimum_size = Vector2(440, 0)
		v.add_child(b)
	var air := Control.new()
	air.custom_minimum_size = Vector2(0, 2)
	v.add_child(air)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	col.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(col)
	## (a choice may carry a line of what it does, third: then every answer is a little wider, and the lined
	## ones taller, its name over its line)
	var lined := false
	for ch in choices:
		lined = lined or ((ch as Array).size() > 2 and str(ch[2]) != "")
	var w: int = LINED_W if lined else BTN_W
	for i in choices.size():
		var cb: Callable = choices[i][1]
		var btn := Style.button(str(choices[i][0]), func(): _answer(cb), w, 20)
		btn.custom_minimum_size = Vector2(w, BTN_H)
		if (choices[i] as Array).size() > 2 and str(choices[i][2]) != "":
			_line_under(btn, str(choices[i][0]), str(choices[i][2]))
		btn.mouse_entered.connect(func(): _light(i))
		col.add_child(btn)
		buttons.append(btn)
	var hint := Style.label("Enter chooses  ·  Esc goes back", 14, Color(Style.MUTED, 0.85), "italic")
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(hint)
	_light(clampi(lit, 0, maxi(0, buttons.size() - 1)))
	## it arrives: an eighth of a second, and nothing in the way of the mouse meanwhile (still, with Films
	## set to still paintings)
	if str(Settings.get_value("motion", "all")) != "off":
		mat.set_shader_parameter("show", 0.0)
		p.modulate.a = 0.0
		var tw := create_tween().set_parallel(true)
		tw.tween_method(func(x: float): mat.set_shader_parameter("show", x), 0.0, 1.0, 0.14)
		tw.tween_property(p, "modulate:a", 1.0, 0.12)


func _war_line() -> String:
	## asked in a war (the pause, a defeat, recruits unplaced): which war, and how far in
	var host: Node = get_parent()
	if host == null or host.has_method("show_title"):
		return "" ## (on the title or the setup the session still holds the last war played, not this question's)
	var s: Variant = host.get("session")
	if s == null or not (s is Node) or (s as Node).get("map") == null or (s as Node).get("world") == null:
		return ""
	var map: Variant = (s as Node).get("map")
	var world: Variant = (s as Node).get("world")
	var name_of: String = str(map.get("display_name"))
	var round_now: int = int(world.get("round"))
	if host.has_method("round_played"):
		round_now = int(host.call("round_played")) ## v2.8.3: the round on the plate, not the world's next one
	return name_of if round_now < 1 else "%s  ·  round %d" % [name_of, round_now]


func _line_under(btn: Button, name_words: String, line: String) -> void:
	## the choice's name, and under it what it does. The button keeps its words (unseen) for whoever looks
	## for it by name; its own two labels are drawn instead
	btn.custom_minimum_size.y = LINED_H
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		btn.add_theme_color_override(c, Color(0, 0, 0, 0))
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	v.offset_left = 26
	v.offset_right = -26
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.offset_top = 4
	v.offset_bottom = -6
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(v)
	var t := Style.label(name_words, 21, Style.CREAM, "bold")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(t)
	var l := Style.label(line, 16, Style.PARCH, "italic")
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(l)
	btn.set_meta("name_label", t)


func _light(i: int) -> void:
	if buttons.is_empty():
		return
	lit = posmod(i, buttons.size())
	for j in buttons.size():
		var b: Button = buttons[j]
		var on: bool = j == lit
		if b.has_meta("name_label"):
			## (a lined choice: its plate lit, and its name in gold; the button's own words stay unseen)
			if on:
				b.add_theme_stylebox_override("normal", Style.theme().get_stylebox("hover", "Button"))
			else:
				b.remove_theme_stylebox_override("normal")
			(b.get_meta("name_label") as Label).add_theme_color_override("font_color", Style.GOLD if on else Style.CREAM)
		else:
			Style.light(b, on)


func is_lit(i: int) -> bool:
	## (for the probes) is answer i the one Enter gives, and drawn so
	if i < 0 or i >= buttons.size() or i != lit:
		return false
	var b: Button = buttons[i]
	var ink: Color = (b.get_meta("name_label") as Label).get_theme_color("font_color") if b.has_meta("name_label") else b.get_theme_color("font_color")
	return ink == Style.GOLD and b.has_theme_stylebox_override("normal")


func _answer(cb: Callable) -> void:
	_close()
	cb.call()


func _close() -> void:
	closed.emit()
	queue_free()


func _input(e: InputEvent) -> void:
	if not (e is InputEventKey) or not e.pressed or e.echo or not is_visible_in_tree() or is_queued_for_deletion():
		return
	var k: InputEventKey = e
	if k.keycode == KEY_ESCAPE:
		_close()
	elif k.ctrl_pressed or k.meta_pressed or k.alt_pressed:
		return ## (ctrl-enter is the war's seal: not an answer here, and the war ignores it under a question)
	elif k.keycode == KEY_UP or k.keycode == KEY_LEFT or (k.keycode == KEY_TAB and k.shift_pressed):
		_light(lit - 1)
	elif k.keycode == KEY_DOWN or k.keycode == KEY_RIGHT or k.keycode == KEY_TAB:
		_light(lit + 1)
	elif k.keycode == KEY_ENTER or k.keycode == KEY_KP_ENTER or k.keycode == KEY_SPACE:
		if Time.get_ticks_msec() - _born >= KEY_HOLD_MS and lit < buttons.size():
			(buttons[lit] as Button).pressed.emit()
	else:
		return
	get_viewport().set_input_as_handled()
