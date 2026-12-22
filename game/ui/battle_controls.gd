## The battlefield's foot, under the dice: Auto-roll, the dial (ROLL, PRESS ON, NEXT), ? Dice and Skip battles.
## v2.6 (Alex's call C17; peeled out of battle_theater.gd): the chips stand Style.CHIP_H tall, about 32 px on a
## 1366×768 laptop at Large text (they were 22 to 24), and the strip is as tall as the dial, whose rim it used
## to hang 4 px below the foot of the screen. Space, Enter and Esc stay the battlefield's (battle_theater.gd).
extends HBoxContainer

const Style := preload("res://game/core/style.gd")

signal auto_pressed
signal dial_pressed
signal help_pressed
signal skip_pressed

const DIAL := 96.0
const HINT_W := 330.0 ## the hint beside the chips: two lines of it
const FOOT := 6.0 ## from the foot of the screen to the strip's

var auto_btn: Button
var dial: Control
var skip_btn: Button
var skip_told := false ## v2.8.2: the hint below is given once a war (the theater lives as long as the war's screen)
var skip_hint: Label

## v2.9.3 (two first-time players in a row, round 11's #12 and the release-candidate run's Capital war: "Skip battles
## didn't make it faster"): it puts the battlefield away, and the round's fights still left play out on the map's report,
## which its own Skip ▶▶ ends. The words say so (whether it should end the report too is the owner's question)
const AUTO_SAID := "Roll this battle to its end without you. The next battle asks again: Skip battles ▶▶ puts the battlefield away for the round, and the fights still left play out on the map (the report's Skip ▶▶ ends it)."
const MANUAL_SAID := "Take the dice back: you press ROLL for every throw of this battle."
const SKIP_HINT := "This battle rolls to its end on its own. The next asks again: Skip battles ▶▶ shows the rest on the map."


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM)
	offset_bottom = -FOOT
	offset_top = -FOOT - DIAL - 2.0
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 18)
	auto_btn = _chip("Auto-roll ▶", func(): auto_pressed.emit(), Style.CREAM)
	auto_btn.tooltip_text = AUTO_SAID
	add_child(auto_btn)
	dial = load("res://game/ui/command_bar.gd")._Dial.new()
	dial.custom_minimum_size = Vector2(DIAL, DIAL)
	dial.size = Vector2(DIAL, DIAL)
	dial.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	dial.pressed.connect(func(): dial_pressed.emit())
	add_child(dial)
	var dh := _chip("? Dice", func(): help_pressed.emit(), Style.PARCH)
	dh.tooltip_text = "How a throw is scored, and why big armies roll finer dice"
	add_child(dh)
	var skip := _chip("Skip battles ▶▶", func(): skip_pressed.emit(), Style.PARCH)
	skip.tooltip_text = "Put the battlefield away for this round (Esc): the fights still left play out on the map, your standing orders deciding the calls. Fortune's favours (✦) are never spent for you. The report's own Skip ▶▶ then ends it"
	add_child(skip)
	skip_btn = skip


func say(text: String) -> void:
	## a line beside the strip for a few seconds (the skip hint's place), e.g. EscSkip's question
	var told: bool = skip_told
	skip_told = false
	tell_skip()
	skip_told = told or skip_told
	if skip_hint != null:
		skip_hint.text = text


func tell_skip() -> void:
	## v2.8.2 (a first-time player, 9 Dec, round 2: pressed Auto-roll, watched the fight end, and the next fight asked
	## for the dice again; "Skip battles" was found late). The first time a battle of yours runs on its own, a line
	## beside the strip says that Auto-roll is this battle's and where the rest of the round goes, and Skip battles glows.
	if skip_told or not is_inside_tree():
		return
	skip_told = true
	if skip_hint == null:
		skip_hint = Style.label(SKIP_HINT, 17, Style.CREAM, "italic")
		skip_hint.name = "SkipHint"
		skip_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		skip_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		skip_hint.custom_minimum_size = Vector2(HINT_W, DIAL)
		skip_hint.clip_text = true ## (its box is the size it's given: measured before it had a width, it was 2,200 px tall)
		skip_hint.add_theme_color_override("font_outline_color", Color(0.04, 0.03, 0.02, 0.9))
		skip_hint.add_theme_constant_override("outline_size", 6)
		skip_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		get_parent().add_child(skip_hint)
		item_rect_changed.connect(_place_hint) ## (first told as the field opens, before the strip is laid out)
	_place_hint()
	skip_hint.visible = true
	skip_hint.modulate.a = 1.0
	var tw := skip_hint.create_tween()
	tw.tween_interval(7.0)
	tw.tween_property(skip_hint, "modulate:a", 0.0, 0.8)
	tw.tween_callback(func(): skip_hint.visible = false)
	var glow := skip_btn.create_tween().set_loops(3)
	glow.tween_property(skip_btn, "modulate", Color(1.35, 1.2, 0.8), 0.45)
	glow.tween_property(skip_btn, "modulate", Color.WHITE, 0.45)


func _place_hint() -> void:
	## v2.11 (B-029, and the critic: over the strip it pushed the plates up on to the dice): beside the chips, on two lines
	skip_hint.size = Vector2(HINT_W, DIAL)
	skip_hint.position = position + Vector2(size.x + 20.0, (size.y - DIAL) * 0.5)


func said_auto(manual: bool) -> void:
	## the Auto-roll chip's words for what pressing it would do now
	auto_btn.tooltip_text = AUTO_SAID if manual else MANUAL_SAID


func _chip(t: String, cb: Callable, color: Color) -> Button:
	var b := Style.chip(t, cb, color, 16)
	b.custom_minimum_size.y = Style.CHIP_H
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return b
