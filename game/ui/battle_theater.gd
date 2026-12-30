## The battlefield. One or more engagements at one land, played exchange by exchange.
## Every die shown is the engine's own roll from the event log — the theater only
## chooses when to reveal it. After each exchange of an assault the attacker calls:
## PRESS ON, throw in the RESERVES from home, or FALL BACK. A watching commander calls
## it here (the round is paused in the session until they do); everyone else's calls
## come from their sealed standing orders and are shown as they happen.
## Figures are Ludo tin soldiers tinted to each side: they march in, breathe, fire,
## fall, and — if it comes to that — turn and march away.
extends Control

const MapLib := preload("res://engine/map.gd")
const Style := preload("res://game/core/style.gd")
const Types := preload("res://engine/types.gd")
const Lines := preload("res://game/core/lines.gd")
const Combat := preload("res://engine/combat.gd")
const LeaderFace := preload("res://game/ui/leader_face.gd")
const BattleField := preload("res://game/ui/battle_field.gd")
const DiceStage := preload("res://game/ui/dice_stage.gd")
const FortunePips := preload("res://game/ui/fortune_pips.gd")
const Moments := preload("res://game/ui/moments.gd")
const BattleClose := preload("res://game/ui/battle_close.gd") ## v2.9.4: the battle's last word (upset, brink, last man)
const LandField := preload("res://game/world3d/land_field.gd")
const FrontMarks := preload("res://game/ui/front_marks.gd")
const BattleControls := preload("res://game/ui/battle_controls.gd")
const EscSkip := preload("res://game/ui/esc_skip.gd")
const OddsSaid := preload("res://game/ui/odds_said.gd")
const CallOdds := preload("res://game/ui/call_odds.gd") ## v2.11: a call's odds with a rival storming the same land
const CallWords := preload("res://game/ui/call_words.gd") ## v2.8.8: what each call leaves you with, one number a button
const BattleFeel := preload("res://game/ui/battle_feel.gd")
const FeelRules := preload("res://game/ui/feel_rules.gd")
const CrownMoments := preload("res://game/ui/crown_moments.gd")

signal finished(skip_rest: bool)

var session: Node
var on_beat: Callable ## v2.9.1 (round 8, F11): beat -> void, each fight as it opens (the cinema puts its words under the map)
var manual := true ## wait for the commander between exchanges
var _beats: Array = []
var _bi := -1
var _rolls: Array = []
var _ri := 0
var _volley_mode := true
var _state := "idle" ## idle | ready | rolling | call | wait | done
var _auto_t := 0.0
var _a_left := 0
var _b_left := 0
var _a_pid := ""
var _b_pid := ""
var _spoken_attack := false
var _seen_calls := {} ## roll index -> true: calls already shown for this engagement
var _exchange := 0
var _advised := false
var _human := false
var _ex_start := [0, 0] ## v1.8: the counts when this exchange began (for the advisor's roll lines)
var _rolled_line := false ## v1.8: one good/bad-roll remark a battle at most
var _last_stand := false ## v1.13: "one man left" is called once a battle
var closing_kind := "" ## v2.9.4: the last battle's closing moment ("upset", "brink", "last" or ""), for the probes
var _low_was := [1.0, 1.0] ## ...as it stood before the exchange now being thrown (v2.11: Fortune takes that one back)
var _low := [1.0, 1.0] ## v2.9.4: the lowest chance the bar gave each side this battle (attacker, defender): the brink

var _bg: TextureRect
var _title: Label
var _sub: Label
var _face_a: Control
var _face_b: Control
var _advisor: Control
var _count_a: Label
var _count_b: Label
var _name_a: Label
var _name_b: Label
var _field: Control ## BattleField, or v2.0 the LandField when the battle is fought on the land
var _flat_field: Control ## BattleField: the tin soldiers on a painted field
var _land_field: Control ## LandField: the map's own ground in 3D
var _on_land := false ## this battle is on the land
var _shade: TextureRect
var board: Control ## v2.0: the 2D board the land opens out of and closes back into
var land: Node ## v2.0: the game's land in 3D (land.gd), shared with the board
var _melee := false ## several invaders at once (v1.3): fronts, one per invader
var _scramble := false ## v1.4: victors fighting each other for the prize, every army against every other
var _fronts: Array = [] ## the melee's fronts from the event
var _marks: Control ## v2.2: FrontMarks, which front each pair of dice is
var _left: Array = [] ## men standing per army: fronts (or the one attacker) first, the defender last
var _extra: Array = [] ## [{face, name, count}] rings for the second and third invaders
var _tray: Control ## DiceStage: the dice table at the foot of the field
var _reads: Array = [] ## this throw's readouts, one under each die
var _odds_bar: Control ## who the battle favours from here, and why
var _tier_a: Label
var _tier_b: Label
var _help: PanelContainer
var _score: Label ## v2.7 (first): the battle's one plain rule, big enough to read on a laptop; its formula in the tooltip
var _help_now: Label ## v2.7: this battle's edge ("4 men against 4: ..."), in the ? Dice panel, no longer under the bar
var _edge_now := ""
const VERDICT_FOOT := 344.0 ## v2.11: from the foot of the screen to the verdict's band, clear of the "−1"s over the dice
const LONG_SHOT := 0.15 ## v2.7: under this, Fortune's plate says the throw again is a long shot, and doesn't shine
const STILL_SAFE := 0.90 ## v2.7: at or over this after a bad exchange, Fortune isn't offered (the battle is still his)
const DEAR := 0.10 ## v2.7: an exchange that cost less than this is "cost you", not "cost you dear"
var fortune_before := -1.0 ## v2.11: ...and before it, in a melee (every front counted)
var fortune_after := -1.0 ## v2.7: his odds after the last bad exchange Fortune could have answered (probes read it)
var fortune_kept := 0 ## v2.7: how many such exchanges left the battle still his, so Fortune wasn't offered
var _quiet := false ## v2.7: a pause with nothing left to ask him (Fortune held back): it answers itself
var _result: Label
var crown_home := "" ## v2.10: whose capital the battle just decided took ("" when it was no capital): the verdict names it
var _shout: Label
var _dial: Control
var _progress: Label
var _auto_btn: Button
var _ctl: BattleControls ## v2.8.2: to say where the rest of the round goes (tell_skip)
var _calls: HBoxContainer
var _odds: Label
var _btn_reserves: Button
var _btn_fall: Button
var _btn_fortune: Button ## v1.8: throw that exchange again
var _btn_charge: Button ## v2.8 (rules 25, the table's "charge"): one throw settles the rest
var charges := 0 ## v2.8: charges played on this field (probes read it)
var _offered_in := "" ## v2.8: the war the advisor has offered the Charge in (once a war)
const RUN_IN := 1.3 ## v2.8: a charge's run-in: the drum rolls up, the line goes in, the throw comes at its peak
var _call_plate: PanelContainer
var _hint: Label
var view: RefCounted ## v1.9: the world the map shows as these fights begin (Fortune's counts)
var _fort_a: Control ## v1.9: each commander's favours, under their dice
var _fort_b: Control
var _fort_cap_a: Label
var _fort_cap_b: Label
var _f_spent := {} ## pid -> favours spent in the fights shown so far
var _f_used := {} ## pid -> true once they called on Fortune in this battle
var _pieces_final := false
var _voice_hold := 0.0
var feel: Control ## v2.8 (first): the feel of each exchange, picture and sound (battle_feel.gd)
var _start_a := 0 ## v2.8: the men each side brought to this fight (a line nearly spent wavers)
var _start_b := 0
var _throw_s := 0.0 ## v2.8: how much the throw on the table matters (FeelRules.stakes)
var _throw_heard := false ## v2.8: its volley's layers are laid once a throw
var _capital_here := false ## v2.8: a capital is fought over in this battle
var _fortune_ask := false ## v1.10: a Fortune offer is on the plate: it waits for the commander, even on auto-roll ## v1.9: the battle's over: the colours stand, the loser's piece lies


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_bg = TextureRect.new()
	_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in [SIDE_LEFT, SIDE_TOP]: ## v2.8: a little ground past the edges, so a shaken field never shows the map behind it
		_bg.set_offset(side, -20.0)
	for side in [SIDE_RIGHT, SIDE_BOTTOM]:
		_bg.set_offset(side, 20.0)
	add_child(_bg)
	_land_field = LandField.new()
	_land_field.land = land
	_land_field.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_land_field.visible = false
	add_child(_land_field)
	var shade := TextureRect.new()
	shade.texture = _shade_tex()
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	_shade = shade
	_field = BattleField.new()
	_flat_field = _field
	_field.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_field.offset_top = 250
	_field.offset_bottom = -226
	_field.offset_left = 40
	_field.offset_right = -40
	add_child(_field)
	feel = BattleFeel.new() ## v2.8: over the field (its smoke and flash), under the words and the dice
	add_child(feel)
	## title
	var tv := VBoxContainer.new()
	tv.set_anchors_and_offsets_preset(PRESET_CENTER_TOP)
	tv.offset_top = 22
	tv.grow_horizontal = Control.GROW_DIRECTION_BOTH
	tv.alignment = BoxContainer.ALIGNMENT_CENTER
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tv)
	_title = Style.label("", 40, Style.CREAM, "display")
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_constant_override("outline_size", 10)
	_title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	tv.add_child(_title)
	_sub = Style.label("", 20, Style.PARCH, "italic")
	_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub.add_theme_constant_override("outline_size", 6)
	_sub.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	## v2.9.3 (the release-candidate run's Capital-war player: "…rmies storm it at once" under Captain Oren's face): the
	## line keeps between the faces, a second face on the left included, and wraps there when it can't shrink to fit
	_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sub.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	tv.add_child(_sub)
	## the two commanders
	_face_a = LeaderFace.new()
	_face_a.bubble_side = "right"
	_face_a.rests_in = self
	_face_a.bubble_gap = 46.0 ## v2.10.1: past the name under the ring ("GOVERNOR QUIL", cut by his own words)
	add_child(_face_a)
	_face_b = LeaderFace.new()
	_face_b.bubble_side = "left"
	_face_b.rests_in = self
	_face_b.bubble_gap = 46.0
	add_child(_face_b)
	_name_a = _side_label(24)
	_name_b = _side_label(24)
	_count_a = _side_label(44)
	_count_b = _side_label(44)
	## the big shout across the field: RESERVES! / FALL BACK!
	_shout = Style.label("", 64, Style.GOLD, "display")
	_shout.set_anchors_and_offsets_preset(PRESET_CENTER)
	_shout.offset_top = -44.0 ## v2.11: a little over the middle, so the verdict stands under it on a short window
	_shout.offset_bottom = -44.0
	_shout.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_shout.grow_vertical = Control.GROW_DIRECTION_BOTH
	_shout.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_shout.add_theme_constant_override("outline_size", 14)
	_shout.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_shout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shout.modulate.a = 0.0
	add_child(_shout)
	## the dice table, at the foot of the field: the dice fly in over the armies and land on it
	_tray = DiceStage.new()
	_tray.set_anchors_and_offsets_preset(PRESET_BOTTOM_WIDE)
	_tray.offset_top = -430
	_tray.offset_bottom = -100
	_tray.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_tray.width = 21.0
	_tray.table_w = 13.6
	_tray.ground_h = 124.0
	add_child(_tray)
	_marks = FrontMarks.new() ## v2.2: each pair's front, named on the rail and threaded to the field
	add_child(_marks)
	_result = Style.label("", 32, Style.CREAM, "display")
	_result.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM)
	## v2.11 (four players: the verdict over the dice tray, the "−1"s through its words): it stands on a band of its own
	## over the losses' highest mark (a melee's stand 30 higher), where nothing else is written
	_result.offset_bottom = -VERDICT_FOOT
	_result.offset_top = -VERDICT_FOOT - 44.0
	_result.add_theme_stylebox_override("normal", _verdict_band())
	_result.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result.add_theme_constant_override("outline_size", 10)
	_result.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_result.visible = false
	add_child(_result)
	## the odds from here, under the title: a tug of war between the colours
	_odds_bar = _OddsBar.new()
	_odds_bar.set_anchors_and_offsets_preset(PRESET_CENTER_TOP)
	_odds_bar.offset_top = 104
	_odds_bar.offset_bottom = 144 ## v2.7: its words and its bar; the reason under it went to ? Dice
	_odds_bar.offset_left = -300
	_odds_bar.offset_right = 300
	_odds_bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	add_child(_odds_bar)
	_face_a.clear_of = [tv, _odds_bar] ## v2.8.3 (H8): the commanders' words drop below the battle's title
	_face_b.clear_of = [tv, _odds_bar]
	## v2.7 (first): the rule in plain words, at 19 (17 px on a 1366×768 laptop at Large; the formula's 15
	## italic came out about 9 px of x-height there, the smallest type on the screen). "pips × 5 + the men
	## firing" is the tooltip, and ? Dice
	_score = Style.label("", 19, Style.CREAM)
	_score.set_anchors_and_offsets_preset(PRESET_CENTER_TOP)
	_score.offset_top = 148
	_score.offset_bottom = 176
	_score.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_score.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART ## v2.11: between the portraits, wrapped there (it ran under both)
	_score.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_score.add_theme_constant_override("outline_size", 7)
	_score.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_score.mouse_filter = Control.MOUSE_FILTER_PASS
	_face_a.clear_of.append(_score)
	_face_b.clear_of.append(_score)
	add_child(_score)
	_tier_a = _side_label(18) ## v2.7: 15 italic read 13 px on the laptop; v2.10.1: 16 was still called tiny
	_tier_a.mouse_filter = Control.MOUSE_FILTER_PASS
	_tier_b = _side_label(18)
	_tier_b.mouse_filter = Control.MOUSE_FILTER_PASS
	for tl in [_tier_a, _tier_b]:
		tl.add_theme_font_override("font", Style.font("italic"))
		tl.add_theme_color_override("font_color", Style.GOLD)
	## v1.9: Fortune, where everyone can see it: lit stars can be called on right now
	_fort_a = FortunePips.new()
	_fort_b = FortunePips.new()
	_fort_cap_a = _side_label(18) ## v2.7: 14 italic read 12 px on the laptop
	_fort_cap_b = _side_label(18)
	for fp in [_fort_a, _fort_b]:
		fp.star_px = 22.0
		fp.show_bar = false
		fp.visible = false
		add_child(fp)
	for fc in [_fort_cap_a, _fort_cap_b]:
		fc.add_theme_font_override("font", Style.font("italic"))
		fc.add_theme_color_override("font_color", Style.GOLD.lightened(0.25))
		## v2.9.1 (round 8, F8: "Fortune: offered when an exchange goes badly" ran off the right edge under YOU): the
		## caption wraps inside its side's column instead of growing past it
		fc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_help = _dice_help()
	add_child(_help)
	## the battle call: a war-council plate above the dice when the commander must decide
	_call_plate = PanelContainer.new()
	_call_plate.add_theme_stylebox_override("panel", Style.flat(Color(0.07, 0.035, 0.025, 0.93), Color(Style.GOLD, 0.75), 2, 10, 14))
	_call_plate.set_anchors_and_offsets_preset(PRESET_CENTER_BOTTOM)
	_call_plate.offset_bottom = -300
	_call_plate.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_call_plate.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_call_plate.visible = false
	add_child(_call_plate)
	var cv := VBoxContainer.new()
	cv.alignment = BoxContainer.ALIGNMENT_CENTER
	cv.add_theme_constant_override("separation", 8)
	_call_plate.add_child(cv)
	_hint = Style.label(call_hint(true, true), 17, Style.PARCH, "italic")
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cv.add_child(_hint)
	_odds = Style.label("", 20, Style.CREAM, "bold")
	_odds.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_odds.add_theme_constant_override("outline_size", 7)
	_odds.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_odds.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cv.add_child(_odds)
	_calls = HBoxContainer.new()
	_calls.alignment = BoxContainer.ALIGNMENT_CENTER
	_calls.add_theme_constant_override("separation", 16)
	cv.add_child(_calls)
	_btn_reserves = Style.chip("⚑ Reserves", func(): _answer(Combat.CALL_RESERVES), Style.GOLD, 19)
	_btn_reserves.custom_minimum_size = Vector2(250, 48)
	_calls.add_child(_btn_reserves)
	_btn_fall = Style.chip("↩ Fall back", func(): _answer(Combat.CALL_FALL_BACK), Style.PARCH, 19)
	_btn_fall.custom_minimum_size = Vector2(250, 48)
	_calls.add_child(_btn_fall)
	_btn_charge = Style.chip("⚔ Charge", func(): _answer(Combat.CALL_CHARGE), Style.CRIMSON.lightened(0.45), 19)
	_btn_charge.custom_minimum_size = Vector2(230, 48)
	_btn_charge.visible = false
	_calls.add_child(_btn_charge)
	_btn_fortune = Style.chip("✦ Fortune", func(): _answer(Combat.CALL_FORTUNE), Style.GOLD.lightened(0.2), 19)
	_btn_fortune.custom_minimum_size = Vector2(250, 48)
	_btn_fortune.visible = false
	var star: Texture2D = Style.tex("res://assets/hud/fortune_star.png")
	if star != null:
		_btn_fortune.icon = star
		_btn_fortune.expand_icon = false
		_btn_fortune.add_theme_constant_override("icon_max_width", 30)
	_calls.add_child(_btn_fortune)
	## the foot: Auto-roll, the dial, ? Dice, Skip battles (v2.6: battle_controls.gd)
	var ctl := BattleControls.new()
	add_child(ctl)
	ctl.auto_pressed.connect(func(): _set_manual(not manual))
	ctl.dial_pressed.connect(func(): press())
	ctl.help_pressed.connect(func(): _toggle_help())
	ctl.skip_pressed.connect(func(): _skip())
	_auto_btn = ctl.auto_btn
	_dial = ctl.dial
	_ctl = ctl
	## the chief of staff, at your elbow
	_advisor = LeaderFace.new()
	_advisor.bubble_side = "top" ## above his ring, clear of the dice table
	_advisor.set_anchors_and_offsets_preset(PRESET_BOTTOM_LEFT)
	_advisor.offset_left = 18
	_advisor.offset_top = -176
	_advisor.offset_right = 138
	_advisor.offset_bottom = -56
	add_child(_advisor)
	_progress = Style.label("", 16, Style.PARCH, "italic")
	_progress.set_anchors_and_offsets_preset(PRESET_BOTTOM_LEFT)
	_progress.offset_left = 24
	_progress.offset_top = -40
	_progress.add_theme_constant_override("outline_size", 5)
	_progress.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	add_child(_progress)
	resized.connect(_layout)


func _verdict_band() -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.035, 0.03, 0.72)
	sb.border_color = Color(Style.GOLD, 0.55)
	sb.border_width_top = 1
	sb.border_width_bottom = 1
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 26
	sb.content_margin_right = 26
	return sb


func _say_verdict(text: String, col: Color) -> void:
	## the battle's last word, on its band (v2.11), over whatever is on the table: the marks of the men lost, the fronts'
	## tags, and so the dice under them (v2.10.1, four fresh players: "YOU TAKE THE GATE" written through the "−1"s). A long one ("DOCKS HOLDS:
	## QUILL FALLS BACK TO THE GATE, 8 SAVED") shrinks to the window
	_result.add_theme_font_size_override("font_size", BattleClose.verdict_px(text, size.x - 100.0))
	_result.add_theme_color_override("font_color", col)
	_result.text = text
	_result.visible = text != ""
	if text != "":
		_advisor.drop_lines() ## v2.11 (B-033): what he had to say of the fighting is over with it
	var tops: Array = []
	for r in _reads:
		if is_instance_valid(r) and not (r as Node).is_queued_for_deletion() and (r as Node).has_meta("loss"):
			tops.append(float((r as Node).get_meta("loss")))
	for t in _marks.tags:
		if str(t["text"]) != "":
			tops.append((t["node"] as Control).position.y)
	## (never up into the shout over it: v2.10.1 counted dice that weren't on the table, and "TAKES BACK HARBOR, THEIR OWN
	## CAPITAL" was written across "THE LAST MAN STANDING!")
	_result.offset_bottom = maxf(BattleClose.verdict_bottom(tops, size.y - VERDICT_FOOT), size.y * 0.5 + 50.0) - size.y
	_result.offset_top = _result.offset_bottom - 44.0


func _side_label(sz: int) -> Label:
	var l := Style.label("", sz, Style.CREAM, "display")
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func _layout() -> void:
	var w: float = size.x
	_face_a.position = Vector2(46, 24)
	_face_a.size = Vector2(170, 170)
	_face_b.position = Vector2(w - 216, 24)
	_face_b.size = Vector2(170, 170)
	_name_a.position = Vector2(10, 192)
	_name_a.size = Vector2(242, 30)
	_name_b.position = Vector2(w - 252, 192)
	_name_b.size = Vector2(242, 30)
	_count_a.position = Vector2(10, 222)
	_count_a.size = Vector2(242, 56)
	_count_b.position = Vector2(w - 252, 222)
	_count_b.size = Vector2(242, 56)
	_tier_a.position = Vector2(10, 274)
	_tier_a.size = Vector2(242, 24)
	_tier_b.position = Vector2(w - 252, 274)
	_tier_b.size = Vector2(242, 24)
	_fort_a.position = Vector2(10, 300)
	_fort_a.size = Vector2(242, 24)
	_fort_b.position = Vector2(w - 252, 300)
	_fort_b.size = Vector2(242, 24)
	_fort_cap_a.position = Vector2(10, 326)
	_fort_cap_a.size = Vector2(242, 52)
	_fort_cap_b.position = Vector2(w - 252, 326)
	_fort_cap_b.size = Vector2(242, 52)
	_fit_rule()


func _shade_tex() -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, Color(0.02, 0.03, 0.05, 0.78))
	g.set_color(1, Color(0.02, 0.03, 0.05, 0.82))
	g.add_point(0.3, Color(0.02, 0.03, 0.05, 0.12))
	g.add_point(0.7, Color(0.02, 0.03, 0.05, 0.2))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill_from = Vector2(0.5, 0)
	t.fill_to = Vector2(0.5, 1)
	t.width = 8
	t.height = 256
	return t


# ------------------------------------------------------------------ flow

# ------------------------------------------------------------------ flow

func play(p_session: Node, beats: Array, human_involved: bool) -> void:
	session = p_session
	_sitting += 1
	_closing = false
	var my: int = _sitting
	_beats = beats
	_bi = -1
	_spoken_attack = false
	_human = human_involved
	_f_spent = {}
	DiceStage.warm_pieces()
	manual = human_involved and bool(Settings.get_value("roll_yourself", true))
	_auto_btn.text = "Auto-roll ▶" if manual else "Roll myself ✋"
	_ctl.said_auto(manual)
	if human_involved and not manual:
		_ctl.tell_skip()
	_layout()
	_advisor.visible = human_involved ## (in _enter, not in a fight between two at one table: v2.11)
	if human_involved:
		_advisor.setup("advisor", "", "Chief of Staff")
	visible = true
	_on_land = _land_wanted()
	_field = _land_field if _on_land else _flat_field
	_flat_field.visible = not _on_land
	_bg.visible = not _on_land
	feel.begin([] if _on_land else [_flat_field, _bg], _land_field if _on_land else null)
	if _on_land:
		## v2.0: the map tips up and the land rises; the battle's words come in over it
		modulate.a = 1.0
		scale = Vector2.ONE
		_ui_alpha(0.0)
		_state = "idle"
		Audio.sfx("charge", -3.0)
		var first: Dictionary = beats[0]
		var land: String = _land_of(first)
		await _land_field.open(land, _land_field.spots_for(land, first["event"], first))
		if session == null or not visible or _closing or my != _sitting:
			return ## (skipped as it opened: nothing of it plays under the closing)
		var ui := create_tween()
		ui.tween_method(_ui_alpha, 0.0, 1.0, 0.35)
	else:
		## the camera has swooped down on the map; the field opens out of it
		modulate.a = 0.0
		pivot_offset = size * 0.5
		scale = Vector2(1.1, 1.1)
		var tw := create_tween().set_parallel(true)
		tw.tween_property(self, "modulate:a", 1.0, 0.35)
		tw.tween_property(self, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	Audio.ambience(true, "ambience_battle")
	Audio.music("charge")
	if not _on_land:
		## v2.4: the charge is sounded once. On the land it sounded as the land rose (above), and this
		## second bugle a moment later stacked on it (the owner, 10-21: "two versions play behind each
		## other"); its level is a tad lower in the mix too (tools/audio/levels.py, EAR)
		Audio.sfx("charge", -3.0)
	## the scoring rules for this game's battles (the firing line is per game)
	_help.queue_free()
	_help = _dice_help()
	add_child(_help)
	## v2.7: the scoring rules wait for ? Dice. They used to open beside the table by themselves the first two
	## times (Settings `dice_help_seen`), and in his first battle they covered Captain Oren's name, count and dice;
	## the plain line under the odds says the rule now (the pre-walk of 26 Nov)
	_help.visible = false
	_next_engagement()


func prepare_land() -> void:
	## v2.0: build this map's land in the background, ready for the first battle
	if board != null and _land_field != null and _land_wanted_setting():
		_land_field.prepare(board)


func _land_wanted_setting() -> bool:
	return bool(Settings.get_value("battle_land", true))


func _land_wanted() -> bool:
	if _land_wanted_setting() and board != null and not _land_field.prepared:
		_land_field.prepare(board) ## turned on mid-game: ready for the next battle
	return _land_wanted_setting() and board != null and _land_field.prepared


func _land_of(b: Dictionary) -> String:
	var land: String = str(b.get("resolves", ""))
	if land == "":
		land = str((b.get("focus", [""]) as Array)[0])
	return land


func _ui_alpha(v: float) -> void:
	## the battle's words, faces and dice over the land (not the land itself; the shout keeps its
	## own fade: v2.0.2, this used to bring a faded "THE LAST MAN STANDING!" back at full strength
	## when the battle closed, and it was still up when the next battle opened)
	for c in get_children():
		if c is CanvasItem and c != _land_field and c != _bg and c != _shout:
			(c as CanvasItem).modulate.a = v


func _wipe_words() -> void:
	## v2.0.2: every battle starts and ends with nothing shouted ("FALL BACK!", "THE LAST MAN
	## STANDING!" stayed into the next battle)
	if _shout_tw != null and _shout_tw.is_valid():
		_shout_tw.kill()
	_shout.text = ""
	if _marks != null:
		_marks.clear() ## v2.2: and no front's tag outlives its dice
	_shout.modulate.a = 0.0


func extend(beats: Array) -> void:
	## The session resolved further after a call: same fights, longer log.
	_beats = beats
	if _bi >= 0 and _bi < _beats.size():
		var e: Dictionary = _beats[_bi]["event"]
		_rolls = e.get("salvos", []) if _melee else e.get("rolls", [])
		if _melee:
			_fronts = e.get("fronts", [])


func _set_manual(m: bool) -> void:
	manual = m
	_auto_btn.text = "Auto-roll ▶" if manual else "Roll myself ✋"
	_ctl.said_auto(manual)
	if not manual and _human:
		_ctl.tell_skip()
	_auto_t = 0.2
	if not manual and _state == "call":
		_call_plate.visible = false


func _skip() -> void:
	_close(true)


func abort() -> void:
	## Closed from outside (the whole report was skipped): no signal, no fade.
	_sitting += 1
	_closing = false
	_state = "idle"
	feel.settle()
	_wipe_words()
	visible = false
	if _on_land:
		_land_field.abort()
		_ui_alpha(1.0)
		_on_land = false
	scale = Vector2.ONE
	_face_a.hush()
	_face_b.hush()
	_advisor.hush()
	Audio.ambience(true, Audio.tent_now)
	Audio.music(Audio.battle_music())


## v2.11 (a posting's player, 22 Dec: every token, number and name gone from the map for a round and a half): Skip battles
## pressed as Auto-roll was already closing the field closed it twice. The first close told the report to go on, which
## opened the next battle; the second told it that one was over too, and its field, still opening, then hid the map's
## pieces (land_field.gd _cover) with nothing left to bring them back. A field closes once, and says once what was asked
var _closing := false
var _closing_skip := false
var _sitting := 0 ## counts play() and abort(): what was waiting on an earlier one lets go


func _close(skip_rest: bool) -> void:
	if _closing:
		_closing_skip = _closing_skip or skip_rest
		return
	_closing = true
	_closing_skip = skip_rest
	var my: int = _sitting
	_state = "idle"
	feel.settle()
	_wipe_words()
	_call_plate.visible = false
	Audio.ambience(true, Audio.tent_now)
	Audio.music(Audio.battle_music())
	if _on_land:
		## v2.0: the words go, the pieces come off the table, and the land sinks back into the map
		var ui := create_tween()
		ui.tween_method(_ui_alpha, 1.0, 0.0, 0.25)
		await ui.finished
		await _land_field.close()
		if my != _sitting:
			return
		_on_land = false
		visible = false
		_ui_alpha(1.0)
		_face_a.hush()
		_face_b.hush()
		_advisor.hush()
		_closing = false
		finished.emit(_closing_skip)
		return
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.25)
	tw.tween_callback(func():
		if my != _sitting:
			return
		visible = false
		scale = Vector2.ONE
		_face_a.hush()
		_face_b.hush()
		_advisor.hush()
		_closing = false
		finished.emit(_closing_skip))


func press() -> void:
	match _state:
		"ready":
			_roll_exchange()
		"call":
			_answer(Combat.CALL_PRESS)
		"done":
			_next_engagement()


func _unhandled_input(e: InputEvent) -> void:
	if not visible:
		return
	if e is InputEventKey and e.pressed and not e.echo:
		## v1.14: a call's letter is a bare key (macOS's fullscreen, ctrl-cmd-F, used to sound the retreat)
		var bare: bool = not (e.ctrl_pressed or e.meta_pressed or e.alt_pressed)
		if e.keycode == KEY_ESCAPE and _help.visible:
			_help.visible = false ## v1.14: Esc closes the dice help; it used to skip every battle left
			get_viewport().set_input_as_handled()
		elif e.keycode == KEY_SPACE or e.keycode == KEY_ENTER or e.keycode == KEY_KP_ENTER:
			press()
			get_viewport().set_input_as_handled()
		elif not bare and e.keycode in [KEY_R, KEY_F, KEY_T, KEY_C]:
			return
		elif e.keycode == KEY_C and _state == "call" and _btn_charge.visible and not _btn_charge.disabled:
			_answer(Combat.CALL_CHARGE) ## v2.8
			get_viewport().set_input_as_handled()
		elif e.keycode == KEY_R and _state == "call" and not _btn_reserves.disabled:
			_answer(Combat.CALL_RESERVES)
			get_viewport().set_input_as_handled()
		elif e.keycode == KEY_F and _state == "call" and _btn_fall.visible and not _btn_fall.disabled:
			_answer(Combat.CALL_FALL_BACK)
			get_viewport().set_input_as_handled()
		elif e.keycode == KEY_T and _state == "call" and _btn_fortune.visible:
			_answer(Combat.CALL_FORTUNE)
			get_viewport().set_input_as_handled()
		elif e.keycode == KEY_ESCAPE:
			if EscSkip.now(session):
				_skip()
			else:
				_ctl.say(EscSkip.ASK) ## v2.8.3: the first Esc of a war asks
			get_viewport().set_input_as_handled()


var _bed_t := 3.0 ## the battle beyond this one: now and then, far off and quiet


func _process(delta: float) -> void:
	if not visible:
		return
	if _help.visible and _help.get_index() != get_child_count() - 1:
		move_child(_help, -1) ## v1.14: the dice help stays over the fronts a melee adds after it opens
	_lift_plates()
	_bed_t -= delta
	if _bed_t <= 0.0:
		_bed_t = randf_range(4.5, 9.0)
		Audio.sfx("far", randf_range(-21.0, -16.0), 0.06)
	if _state == "ready" and not _hands_on():
		_auto_t -= delta
		if _auto_t <= 0.0:
			## v1.10: nobody is cut off mid-taunt by an auto-rolled volley (three seconds at most)
			if Audio.voice_playing() and _voice_hold < 3.0:
				_voice_hold += delta
				return
			_voice_hold = 0.0
			_roll_exchange()
	elif _state == "call" and (not manual or _quiet) and not _fortune_ask:
		_auto_t -= delta
		if _auto_t <= 0.0:
			_answer(_officer_call())
	elif _state == "done":
		## v2.4: the battle moves on by itself once everyone has had their say, whoever rolls the dice
		## (the owner, 10-21: it waited for Space whenever you still had men on the field, which is
		## when the advisor has his word after it). Space still moves on at once.
		_auto_t -= delta
		_done_t += delta
		if _lines_due() and _done_t < DONE_MAX:
			_quiet_t = 0.0
		else:
			_quiet_t += delta
		if _auto_t <= 0.0 and (_quiet_t >= 0.5 or _done_t >= DONE_MAX):
			_next_engagement()


const DONE_MAX := 12.0 ## the longest a finished battle waits on a line before it moves on anyway
var _done_t := 0.0 ## seconds since this battle ended
var _quiet_t := 0.0 ## seconds since its last line ended
var _verdict_at := -1.0 ## v2.4: when the advisor's verdict is due (seconds of _done_t), -1 for none


func _lines_due() -> bool:
	## a line is being spoken, waits its turn, or the advisor's verdict is still to come
	return Audio.voice_playing() or Audio.voice_waiting() or (_verdict_at >= 0.0 and _done_t < _verdict_at + 0.3)


func _officer_call() -> String:
	## what the sealed standing order calls for the paused battle (auto-roll). v2.4: the engine puts
	## it on the pause, the very call its officers make unwatched (a commander's fronts judged together
	## under rules 23, a fortress's longer line counted); the session's own is only a fallback
	var p: Dictionary = session.pending
	if p.has("officer") and not bool(p.get("fortune", false)):
		return str(p["officer"])
	return session.officer_call()


func _event() -> Dictionary:
	return _beats[_bi]["event"] if _bi >= 0 and _bi < _beats.size() else {}


func _hands_on() -> bool:
	## v1.8: you roll only while you have men on this field. Once your army is gone, the
	## victors fight over the spoils without waiting on you.
	return manual and _human_standing()


func _human_standing() -> bool:
	if session == null or _bi < 0 or _bi >= _beats.size():
		return false
	if _melee or _scramble:
		for i in _fronts.size():
			if session.is_human(_front_pid(i)) and i < _left.size() and int(_left[i]) > 0 and not _fled(i):
				return true
		return _melee and session.is_human(_b_pid) and int(_left[_def()]) > 0
	return (session.is_human(_a_pid) and int(_left[0]) > 0) or (session.is_human(_b_pid) and int(_left[_left.size() - 1]) > 0)


func _beat_has_human(b: Dictionary) -> bool:
	var e: Dictionary = b.get("event", {})
	if session.is_human(str(b.get("a", ""))) or session.is_human(str(b.get("b", ""))) or session.is_human(str(e.get("defenderId", ""))):
		return true
	for f in e.get("fronts", []):
		if session.is_human(str(f.get("attackerId", f.get("playerId", "")))):
			return true
	return false


var press_words := "" ## v2.8.8: what the dial says under PRESS ON at the last call (probes read it)


func pr2_for(a: int, d: int, res: int, together: bool, mine: Array, d_all: int) -> float:
	## the odds to take the land with the reserves thrown in (a melee's columns together, as the plate quotes them)
	if together:
		var more: Array = mine.duplicate()
		more[0] = int(more[0]) + res
		return Combat.fronts_capture_rate(more, d_all, Combat.MODE_VOLLEYS, _fort_bonus())
	return Combat.capture_rate(a + res, d, Combat.MODE_VOLLEYS, _fort_bonus())


func _home_keeps(src: Array) -> int:
	## what the reserves' home keeps once they march (Income.max_send: its garrison if it has dug in, else one man)
	if src.is_empty() or session.world == null:
		return -1
	var ts: Types.TerritoryState = session.world.get_territory(str(src[0]["from"]))
	if ts == null:
		return -1
	return ts.garrison if ts.garrison >= 1 else 1


func _fort_bonus() -> int:
	## v1.7: the bar has to quote the odds of the land actually being fought over, and in a
	## fortress the defenders fire a longer line.
	if _bi < 0 or _bi >= _beats.size() or session == null:
		return 0
	return MapLib.defender_bonus(session.world, session.map, str(_beats[_bi].get("resolves", "")))


func _def() -> int:
	## the defender's army index on the field
	return _left.size() - 1


func _next_engagement() -> void:
	_bi += 1
	if _bi >= _beats.size():
		_close(false)
		return
	if _human and _bi > 0:
		## v1.8: your part in this fight is over (your men are gone): nothing left here is
		## yours to roll or to watch, so the field closes and the map shows who took the spoils
		var still := false
		for k in range(_bi, _beats.size()):
			if _beat_has_human(_beats[k]):
				still = true
				break
		if not still:
			_close(false)
			return
	var b: Dictionary = _beats[_bi]
	if on_beat.is_valid():
		on_beat.call(b)
	var e: Dictionary = b["event"]
	var kind: String = str(e["kind"])
	var land: String = str(b.get("resolves", ""))
	if land == "":
		land = str((b.get("focus", [""]) as Array)[0])
	_melee = kind == Types.EVENT_MELEE
	_scramble = kind == Types.EVENT_SCRAMBLE
	_wipe_words()
	_seen_calls = {}
	_f_used = {}
	_exchange = 0
	_rolled_line = false
	_last_stand = false
	_low = [1.0, 1.0]
	_low_was = [1.0, 1.0]
	_advised = false
	_ri = 0
	_call_plate.visible = false
	var list: Array = []
	if _melee:
		_fronts = e.get("fronts", [])
		_rolls = e.get("salvos", [])
		_volley_mode = true
		_left = []
		for f in _fronts:
			list.append({"pid": str(f["attackerId"]), "side": 0, "n": int(f["size"])})
			_left.append(int(f["size"]))
		list.append({"pid": str(e["defenderId"]), "side": 1, "n": int(e["defenderSize"])})
		_left.append(int(e["defenderSize"]))
		## the lead ring goes to a watching commander if there is one
		_a_pid = str(b["a"])
		_b_pid = str(e["defenderId"])
	elif _scramble:
		## no defender: every army against every other. v1.12: each on its own ground (the lead on
		## the left, the next on the right, any others in a row at the back, facing whoever they
		## fire at), never two on one side as if they were allies
		_fronts = e.get("fronts", [])
		_rolls = e.get("salvos", [])
		_volley_mode = true
		_left = []
		_a_pid = str(b["a"])
		for i in _fronts.size():
			list.append({"pid": _front_pid(i), "side": _station(i), "n": int(_fronts[i]["size"])})
			_left.append(int(_fronts[i]["size"]))
		_b_pid = _front_pid(_b_front())
	else:
		_fronts = []
		_a_pid = str(b["a"])
		_b_pid = str(b["b"])
		_rolls = e.get("rolls", [])
		_volley_mode = not _rolls.is_empty() and (_rolls[0] as Dictionary).has("sa")
		_left = [int(b["a_size"]), int(b["b_size"])]
		list = [{"pid": _a_pid, "side": 0, "n": _left[0]}, {"pid": _b_pid, "side": 1, "n": _left[1]}]
	_a_left = _left[0]
	_b_left = _left[_def()] if not _scramble else _left[_b_front()]
	_start_a = _attackers_up() if _melee else _a_left
	_start_b = _b_left
	_capital_here = _capital_at(land)
	feel.settle()
	feel.sky(_weather_at(land))
	## the ground under this fight
	var region: String = session.map.get_territory(land).region if land != "" else ""
	var terrain: String = str(session.map.region_terrain.get(region, "grass"))
	_bg.texture = Style.tex("res://assets/battle/field_%s.webp" % terrain)
	_title.text = str(b["caption"]).to_upper()
	## v2.11 ("The victors turn on each other at The Gate" ran into both portraits): as large as its room between them
	var tf: Font = _title.get_theme_font("font")
	var tw: float = tf.get_string_size(_title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x
	_title.add_theme_font_size_override("font_size", clampi(int(40.0 * TITLE_ROOM / maxf(tw, 1.0)), 22, 40))
	## v2.11 (two at one computer: "A fine start! They are wavering, Commander", as the panel asked the other one about Fortune):
	## in a fight between two players at the table the advisor is neither's, and keeps out of it
	_advisor.visible = _human and not _two_at_table(b)
	match kind:
		"Clash":
			_sub.text = "Border clash! Both columns march at once and meet in the field — no retreat"
		"Spoils":
			_sub.text = "Two invaders, one prize — no retreat"
		Types.EVENT_MELEE:
			if _one_commander():
				## v2.1: one commander's columns from several lands, each its own front
				_sub.text = "%s it from %s sides at once — the defenders must hold every front" % [Style.says(session.name_of(_front_pid(0)), "storms"), ["", "one", "two", "three", "four", "five", "six"][mini(_fronts.size(), 6)]]
			else:
				var who: Dictionary = {}
				for i in _fronts.size():
					who[_front_pid(i)] = true
				if who.size() < _fronts.size():
					## v2.1: a commander on two fronts is one army (RV-004 F2)
					_sub.text = "%d armies storm it from %s sides at once — the defenders must hold every front" % [who.size(), ["", "one", "two", "three", "four", "five", "six"][mini(_fronts.size(), 6)]]
				else:
					_sub.text = "%d armies storm it at once — the defenders must hold every front" % _fronts.size()
		Types.EVENT_SCRAMBLE:
			_sub.text = "%d armies, one prize — every man for himself" % _fronts.size()
		_:
			_sub.text = "%s from %s" % [Style.says(session.name_of(_a_pid), "attacks"), session.hex_name(str(e.get("from", "")))]
			## v2.8.4 (J3): the order card quoted the land as it stood when the orders were written; when the battle
			## opens on other numbers, its first line says why (a first-time player: "42% against 17", then 23% against 20)
			var pw: Variant = session.get("pre_world")
			if session.is_human(_a_pid) and pw != null and land != "" and (pw as Types.World).get_territory(land) != null:
				var was: Types.TerritoryState = (pw as Types.World).get_territory(land)
				var said: String = Moments.since_orders(session.name_of(was.owner), session.name_of(_b_pid), session.hex_name(land), was.held(), _start_b, was.owner == _b_pid, Moments.marched_out(session.round_sheets, was.owner, land))
				if said != "":
					_sub.text += " · " + said
	## v2.8.3 (H13, a third first-time player read a red-coat figure on a blue base as the red side): the first
	## battle of a war says once that the base is the side
	if session != null and not bool(session.get_meta("bases_told", false)):
		session.set_meta("bases_told", true)
		_sub.text += BASES_SAID
	_fit_sub()
	_pieces_final = false
	_tray.clear_pieces()
	_setup_side(_face_a, _name_a, _melee_lead_pid() if (_melee or _scramble) else _a_pid, true)
	_setup_side(_face_b, _name_b, _b_pid, false)
	_setup_extras()
	_fit_sub() ## (v2.9.3: the faces beside the lead are up now: the line keeps clear of them)
	_update_counts()
	if _on_land:
		_land_field.setup_at(list, land, e, b)
		if _melee or _scramble:
			for i in _fronts.size():
				_land_field.set_tag(i, _front_tag(i))
	else:
		_field.setup(list)
	_say_verdict("", Style.CREAM)
	## v2.5: behind a fortress's or a capital's walls the defenders fire a longer line, and the
	## line under the title says so (it said "at most 5 a side" at a capital too)
	var walls: String = ("; %d behind these walls" % Combat.fire(99, _fort_bonus())) if _fort_bonus() > 0 and Combat.line > 0 else ""
	var formula: String
	if _melee and Combat.line > 0 and _evens_refired():
		formula = "Every front throws at once: pips × 5 + its firing line, against the defenders' whole line (at most %d a side%s). Even volleys are fired again." % [Combat.line, walls]
	elif _melee and Combat.line > 0:
		formula = "Every front throws at once: pips × 5 + its firing line, against pips × 5 + the defenders' whole firing line (at most %d a side%s)." % [Combat.line, walls]
	elif _melee:
		formula = "Every front throws at once: pips × 5 + its men, against pips × 5 + the defenders' share of the wall there."
	elif _scramble:
		formula = "Every army duels every other at once, its men split among its foes: pips × 5 + men. Last army standing takes it."
	elif _volley_mode and Combat.line > 0:
		formula = "Each volley: pips × 5 + the men firing (at most %d a side%s). The higher total wins; the loser loses a man; an even volley is fired again." % [Combat.line, walls]
	elif _volley_mode:
		formula = "Each volley: pips × 5 + men standing, both sides. The higher total wins; the loser loses a man."
	else:
		formula = "One throw: men + pips. The higher total wins."
	_score.text = plain_rule(_melee, _scramble, _volley_mode, _fort_bonus() > 0 and Combat.line > 0)
	_score.offset_top = 168.0 if _melee else 148.0 ## (a storm's reason sits between the bar and the rule)
	_fit_rule()
	_score.tooltip_text = formula
	_clear_dice()
	_update_odds()
	_update_fortune()
	_progress.text = "Battle %d of %d at this land" % [_bi + 1, _beats.size()] if _beats.size() > 1 else ""
	if not _spoken_attack:
		_spoken_attack = true
		var who: String = _who(_melee_lead_pid() if (_melee or _scramble) else _a_pid)
		if Lines.has(who, "attack"):
			_face_a.react("win", "attack", 2.4)
		else:
			_face_a.react("happy")
		if _melee:
			Audio.sfx("melee", -4.0)
			if _advisor.visible:
				get_tree().create_timer(1.2).timeout.connect(func(): _advisor.react("alarm", "melee", 3.0))
	if _scramble:
		Audio.sfx("melee", -5.0)
		## (v2.11: "The defenders are finished. Now the victors turn on each other" over a land nobody had held: his lines
		## are for a scramble that follows a fight for the land)
		if _advisor.visible and _bi > 0 and str((_beats[_bi - 1]["event"] as Dictionary).get("kind", "")) == Types.EVENT_MELEE:
			get_tree().create_timer(0.8).timeout.connect(func(): _advisor.react("alarm", "scramble", 3.2))
	_state = "ready"
	_update_fortune()
	_auto_t = 1.4 ## let them march in
	if _on_land:
		_auto_t = maxf(_auto_t, _land_field.arrival()) ## v2.0: and row ashore
	_dial.set_label("ROLL", "Space")


func _melee_lead_pid() -> String:
	return _front_pid(_lead_front()) if not _fronts.is_empty() else _a_pid


func _front_pid(i: int) -> String:
	var f: Dictionary = _fronts[i]
	return str(f.get("attackerId", f.get("playerId", "")))


func _lead_front() -> int:
	for i in _fronts.size():
		if _front_pid(i) == _a_pid:
			return i
	return 0


func _station(i: int) -> int:
	## a scramble army's ground on the field: 0 left (the lead), 1 right, 2 the back row
	if i == _lead_front():
		return 0
	if i == _b_front():
		return 1
	return 2


func _back_rank(i: int) -> Array:
	## [its place in the back row, how many stand there]
	var k := 0
	var n := 0
	for j in _fronts.size():
		if _station(j) == 2:
			if j < i:
				k += 1
			n += 1
	return [k, n]


func _b_front() -> int:
	## the scramble's second ring: the first army that isn't the lead
	var lead: int = _lead_front()
	for i in _fronts.size():
		if i != lead:
			return i
	return 0


func _army_of_front(i: int) -> int:
	return i


func _setup_extras() -> void:
	## rings for the other invaders in a melee, beside the lead one
	for x in _extra:
		(x["face"] as Control).queue_free()
		(x["name"] as Control).queue_free()
		(x["count"] as Control).queue_free()
		for part in ["face", "name", "count"]:
			_face_a.clear_of.erase(x[part])
	_extra = []
	_joined = {}
	if not _melee and not _scramble:
		return
	var k := 0
	for i in _fronts.size():
		if i == _lead_front() or (_scramble and i == _b_front()):
			continue
		var pid: String = _front_pid(i)
		if _melee:
			## v2.1: a commander's second front joins his own ring: no second face, its men counted
			## beside his ("8 + 8"), so the row of rings never runs into the words in the middle
			var host := -2
			if pid == _melee_lead_pid():
				host = -1
			for xi in _extra.size():
				if _front_pid(int(_extra[xi]["front"])) == pid:
					host = xi
			if host != -2:
				_joined[i] = host
				continue
		var face: Control = LeaderFace.new()
		face.bubble_side = "bottom"
		var at := Vector2(236 + k * 138, 40)
		if _scramble:
			## v1.12: over its own army in the back row, not beside the lead as if allied
			var br: Array = _back_rank(i)
			var cx: float = 40.0 + (size.x - 80.0) * (0.5 + (float(br[0]) - float(int(br[1]) - 1) * 0.5) * 0.26)
			at = Vector2(cx - 62.0, 196)
		face.position = at
		face.size = Vector2(124, 124)
		add_child(face)
		face.setup(_who(pid), pid, session.name_of(pid))
		var nm := _side_label(18)
		nm.text = session.name_of(pid)
		nm.add_theme_color_override("font_color", Style.seat_color(pid).lightened(0.45))
		nm.position = at + Vector2(-30, 124)
		nm.size = Vector2(184, 26)
		var ct := _side_label(34)
		ct.position = at + Vector2(-30, 148)
		ct.size = Vector2(184, 44)
		_extra.append({"face": face, "name": nm, "count": ct, "front": i})
		_face_a.clear_of.append_array([face, nm, ct]) ## v2.11: and the lead's words beside him never over the next man's
		face.clear_of = [nm, ct] ## v2.11: his words under his own name and count
		k += 1


var _joined := {} ## v2.1: a commander's second (third…) front -> the ring it joins: -1 the lead's, else its index in _extra


func _count_of(host: int, front: int) -> String:
	## a ring's count: its own front's men, and any of the same commander's other fronts beside them
	## ("8 + 8"). v2.4: a front that fell back comes off it and shows as gone home ("8  ↩5"), so a
	## column's retreat can't leave the count as it was (the owner, 10-21)
	var on: Array = []
	var home := 0
	for i in _ring_fronts(host, front):
		if _fled(i):
			home += maxi(0, int(_left[i]))
		else:
			on.append(str(maxi(0, int(_left[i]))))
	var txt: String = " + ".join(on)
	if home > 0:
		txt = (txt + "  " if txt != "" else "") + "↩%d" % home
	return txt if txt != "" else "0"


func _ring_fronts(host: int, front: int) -> Array:
	## the fronts a ring counts: its own, then the same commander's others that joined it
	var out: Array = [front]
	for fi in _joined.keys():
		if int(_joined[fi]) == host:
			out.append(int(fi))
	return out


func _salvo_read(s: int) -> bool:
	## v2.4: one more of salvo s's volleys read off the table; true once they all are
	if s < 0 or not _salvo_due.has(s):
		return false
	_salvo_due[s] = int(_salvo_due[s]) - 1
	return int(_salvo_due[s]) <= 0


func _attackers_up() -> int:
	## a melee's attackers still in the fight: every front's men but those who fell back
	var n := 0
	for i in range(0, _def()):
		if not _fled(i):
			n += maxi(0, int(_left[i]))
	return n


func _fronts_of(pid: String) -> int:
	var n := 0
	for i in _fronts.size():
		if _front_pid(i) == pid:
			n += 1
	return n


func _one_commander() -> bool:
	## every front of this melee is one commander's (v2.1: his columns from several lands)
	for i in _fronts.size():
		if _front_pid(i) != _front_pid(0):
			return false
	return _fronts.size() >= 2


func _face_of_front(i: int) -> Control:
	if (not _melee and not _scramble) or i == _lead_front():
		return _face_a
	if _joined.has(i):
		return _face_a if int(_joined[i]) < 0 else (_extra[int(_joined[i])]["face"] as Control)
	if _scramble and i == _b_front():
		return _face_b
	for x in _extra:
		if int(x["front"]) == i:
			return x["face"]
	return _face_a


func _who(pid: String) -> String:
	if pid == "neutral" or pid == "":
		return "garrison" ## v2.11: the fort's crest (it wore the player's own face, and he seemed to fight himself)
	return str(session.seat(pid).get("portrait", "player"))


func _setup_side(face: Control, name_l: Label, pid: String, left: bool) -> void:
	var nm: String = session.name_of(pid) if pid != "neutral" else "Neutral garrison"
	face.setup(_who(pid), pid, nm)
	face.scale = Vector2.ONE
	face.rotation = 0.0
	face.modulate = Color(1, 1, 1)
	face.set_dead(false)
	name_l.text = nm
	name_l.add_theme_color_override("font_color", Style.seat_color(pid).lightened(0.45))
	## long imperial titles shrink to fit under the ring
	var fs := 24
	while fs > 13 and Style.font("display").get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > 226.0:
		fs -= 1
	name_l.add_theme_font_size_override("font_size", fs)
	name_l.size = Vector2(242, 30) ## a label grows to its text; pin it back under the ring


func _roll_said() -> String:
	## v2.11 (round nine, "3 vs 3" on the button with one man left against three: a free-for-all counts its fronts, and
	## these two kept the numbers it began with): what the two faces say
	return "%s vs %s" % ([_count_a.text, _count_b.text] if _melee or _scramble else [str(_a_left), str(_b_left)])


func _update_counts() -> void:
	var na: int = maxi(0, _a_left)
	var nb: int = maxi(0, _b_left)
	var a_text := ""
	if _melee or _scramble:
		na = maxi(0, int(_left[_lead_front()]))
		if _melee:
			## v2.4: the lead ring's dice are its biggest column still in the fight
			na = 0
			for i in _ring_fronts(-1, _lead_front()):
				if not _fled(i):
					na = maxi(na, int(_left[i]))
		for xi in _extra.size():
			var x: Dictionary = _extra[xi]
			(x["count"] as Label).text = _count_of(xi, int(x["front"]))
		if _scramble:
			nb = maxi(0, int(_left[_b_front()]))
		a_text = _count_of(-1, _lead_front())
	_count_a.text = a_text if a_text != "" else str(na)
	_count_b.text = str(nb)
	## the dice each side throws, by the men it has left
	_tier_a.text = (DiceStage.tier_name(na) + " dice") if na > 0 else ""
	_tier_b.text = (DiceStage.tier_name(nb) + " dice") if nb > 0 else ""
	## v2.8.3 (a third first-time player: "Company dice" meant nothing until ? Dice): the name's own tooltip
	_tier_a.tooltip_text = tier_said(na) if na > 0 else ""
	_tier_b.tooltip_text = tier_said(nb) if nb > 0 else ""
	if _fort_a != null:
		_update_fortune()
	## v1.9: the painted pieces on the table: what each side's men are worth (v1.10: in a melee
	## and a free-for-all too, the lead army against the one across the field)
	if DiceStage.has_pieces() and not _pieces_final:
		if na > 0:
			_tray.set_piece(0, DiceStage.piece_for(na), Style.seat_color(_melee_lead_pid() if (_melee or _scramble) else _a_pid))
		if nb > 0:
			_tray.set_piece(1, DiceStage.piece_for(nb), Style.seat_color(_b_pid))


func _clear_dice() -> void:
	_tray.clear()
	_marks.clear()
	for r in _reads:
		(r as Node).queue_free()
	_reads = []


func _roll_exchange() -> void:
	if _ri >= _rolls.size():
		_after_exchange()
		return
	_state = "rolling"
	_call_plate.visible = false
	_dial.set_label("…", "")
	## one exchange: three volleys thrown together (a melee or scramble: three salvos,
	## one throw each; the decisive style: its one throw)
	var throws: Array = []
	if _melee or _scramble:
		## salvos share a throw while it holds four duels or fewer, so a two-army scramble
		## throws three pairs at once like any exchange, and a three-way melee one salvo a throw
		var n := 0
		var cur: Array = []
		_salvo_due = {}
		while _ri < _rolls.size() and n < Combat.EXCHANGE:
			if n > 0 and _melee and _call_boundary(_ri):
				break ## v1.10: a call was made here (Fortune may have cut an exchange short)
			var salvo: Array = _rolls[_ri]
			## v2.4 (rules 23): a melee's even volleys are fired again within the salvo, a throw of their own
			var rounds: Array = _rounds_of(salvo) if _melee else [salvo]
			_salvo_due[_ri] = salvo.size()
			if not cur.is_empty() and cur.size() + (rounds[0] as Array).size() > 4:
				throws.append(cur)
				cur = []
			cur.append_array(_tagged(rounds[0], _ri, false))
			if rounds.size() > 1:
				throws.append(cur)
				cur = []
				for r in range(1, rounds.size()):
					throws.append(_tagged(rounds[r], _ri, true))
			_ri += 1
			n += 1
		if not cur.is_empty():
			throws.append(cur)
	elif _volley_mode:
		## v1.10: three pairs are thrown; any even volleys among them are fired again as a
		## throw of their own, until three volleys are decided (or the battle is)
		_ex_start = [_a_left, _b_left]
		_low_was = _low.duplicate()
		var decided := 0
		var want: int = Combat.EXCHANGE
		var first := true
		while _ri < _rolls.size() and decided < Combat.EXCHANGE and want > 0:
			if not first and _call_boundary(_ri):
				break
			var chunk: Array = []
			var k: int = want
			while _ri < _rolls.size() and k > 0:
				if not chunk.is_empty() and _call_boundary(_ri):
					break
				chunk.append(_rolls[_ri])
				_ri += 1
				k -= 1
				if str(chunk[-1].get("w", "")) != "":
					decided += 1
			throws.append(chunk)
			want = Combat.EXCHANGE - decided
			first = false
	else:
		throws.append([_rolls[-1]])
		_ri = _rolls.size()
	## the dice keep the battle speed from Settings (and hurry a little when they roll themselves)
	var sp: float = clampf(1.4 / maxf(0.3, Settings.battle_delay()), 0.8, 1.8) * (1.0 if _hands_on() else 1.3)
	_tray.pace = sp
	_tray.gravity = 34.0 * sp
	Audio.sfx("dice_shake", -4.0)
	get_tree().create_timer(0.3 if _hands_on() else 0.18).timeout.connect(func(): _next_throw(throws, 0))


func _next_throw(throws: Array, k: int) -> void:
	if not visible or _state != "rolling":
		return
	if k >= throws.size():
		_after_exchange()
		return
	var pairs: Array = _in_field_order(_pairs_of(throws[k]))
	_clear_dice()
	if k > 0 and _volley_mode and not _melee and not _scramble:
		_tray_note("EVEN VOLLEYS ARE FIRED AGAIN")
	elif _melee and not (throws[k] as Array).is_empty() and bool((throws[k][0] as Dictionary).get("again", false)):
		_tray_note("EVEN VOLLEYS ARE FIRED AGAIN") ## v2.4 (rules 23): a melee's too
	if k > 0:
		Audio.sfx("dice_shake", -5.0)
	var specs: Array = []
	var m: int = pairs.size()
	var span: float = minf(3.6, 12.6 / float(maxi(1, m)))
	for i in m:
		var pr: Dictionary = pairs[i]
		var cx: float = (float(i) - float(m - 1) * 0.5) * span
		var zl: float = -0.35 + randf_range(-0.12, 0.12)
		specs.append({"value": int(pr["lv"]), "n": int(pr["ln"]), "tint": Style.seat_color(str(pr["lp"])), "to": Vector2(cx - 0.72, zl),
			"from": Vector3(-11.0, 2.6 + randf() * 0.6, randf_range(-1.0, 0.4)), "delay": 0.05 * i})
		specs.append({"value": int(pr["rv"]), "n": int(pr["rn"]), "tint": Style.seat_color(str(pr["rp"])), "to": Vector2(cx + 0.72, -0.35 + randf_range(-0.12, 0.12)),
			"from": Vector3(11.0, 2.6 + randf() * 0.6, randf_range(-1.0, 0.4)), "delay": 0.03 + 0.05 * i})
	## v2.8: how much this throw matters; a throw that can end the battle holds its breath while the dice fly
	var men_a: int = _attackers_up() if _melee else _a_left
	var dec: bool = not _volley_mode or FeelRules.deciding(men_a, _b_left, m)
	_throw_s = FeelRules.stakes(_start_a, _start_b, dec, _capital_here) ## (the men the fight began with: it only climbs)
	_throw_heard = false
	if dec:
		feel.anticipate(_throw_s)
	var dur: float = _tray.throw(specs)
	if _melee or _scramble:
		_marks.place(_tray, _pair_marks(pairs))
	get_tree().create_timer(dur + 0.05).timeout.connect(func(): _reveal(pairs, 0, func(): _next_throw(throws, k + 1)))


var _salvo_due := {} ## v2.4: salvo index -> its volleys not yet read off the table (the melee's odds wait for a whole salvo)


func _rounds_of(salvo: Array) -> Array:
	## v2.4 (rules 23): a melee salvo's volleys by throw: every front's first, then the even ones
	## fired again (a front's second volley in a salvo is always its first one thrown again)
	var rounds: Array = []
	var seen := {}
	for v in salvo:
		var k: int = int(seen.get(int(v["i"]), 0))
		seen[int(v["i"])] = k + 1
		if rounds.size() <= k:
			rounds.append([])
		(rounds[k] as Array).append(v)
	return rounds


func _tagged(volleys: Array, salvo: int, again: bool) -> Array:
	## the volleys of one throw, each knowing its salvo (and whether it's an even volley fired again)
	var out: Array = []
	for v in volleys:
		var c: Dictionary = (v as Dictionary).duplicate()
		c["s"] = salvo
		if again:
			c["again"] = true
		out.append(c)
	return out


func _in_field_order(pairs: Array) -> Array:
	## v2.2: a melee's pairs lie on the table as their fronts stand on the field, left to right,
	## so a front's dice sit under it (each pair's thread then runs up to its own side); a
	## free-for-all's by the middle of its two armies
	if not (_melee or _scramble) or not _on_land or pairs.size() < 2:
		return pairs
	var keyed: Array = []
	for i in pairs.size():
		var x: float = _land_field.screen_of(int(pairs[i]["la"])).x
		if _scramble:
			x = (x + _land_field.screen_of(int(pairs[i]["ra"])).x) * 0.5 ## (RV-005 F3) between its two armies
		keyed.append([x, i, pairs[i]])
	keyed.sort_custom(func(x, y): return x[0] < y[0] or (x[0] == y[0] and x[1] < y[1]))
	return keyed.map(func(x): return x[2])


func sub_room() -> float:
	## v2.9.3: the width the line under the title has between the faces: 300 from each edge for the two leads, or
	## clear of the furthest face (with its name) beside the lead on the left, in a melee of three or more. A
	## scramble's faces stand over their armies, below the line
	var edge := 300.0
	for x in _extra:
		var f: Control = x["face"]
		if is_instance_valid(f) and f.position.y < 150.0:
			edge = maxf(edge, f.position.x + 154.0 + 16.0)
	return maxf(400.0, size.x - 2.0 * edge)


func _fit_sub() -> void:
	## v2.2: a long line (two commanders' full titles) shrinks rather than run under a face's words; v2.9.3: between
	## the faces actually there, and wrapped there when even 14 px won't hold it
	var room: float = sub_room()
	var fs := 20
	while fs > 14 and Style.font("italic").get_string_size(_sub.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room:
		fs -= 1
	_sub.custom_minimum_size.x = room
	_sub.add_theme_font_size_override("font_size", fs)


func _owed_said(line: String, owed_to: Array) -> String:
	## v2.3: "— you are owed for it" for the seat called You (it read "You is owed")
	var owed_names: Array = owed_to.map(func(nm): return Style.who(str(nm)))
	line += " — %s owed for it" % (Style.says(str(owed_names[0]), "is") if owed_names.size() == 1 else " and ".join(owed_names) + " are")
	## v2.9.2 (round 10, F9: "I did not know what 'owed' would cost me"): what owed is, said where it is said.
	## v2.9.3 (round 11, F13: the line ran off both edges, and "it costs you nothing more" spoke to the one owed):
	## short, and to the one owed; the Fortune button's tooltip keeps the whole of it for the one calling
	## v2.11 (round nine: beside a melee's third face it wrapped, "own" under the odds): said whole where one line holds it
	var worth: String = ": half its worth, toward a favour of %s own" % ("your" if owed_names.size() == 1 and str(owed_names[0]) == "you" else "their")
	if Style.font("italic").get_string_size(line + worth, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x <= sub_room():
		line += worth
	return line


func _fit_rule() -> void:
	## v2.10.1 (four fresh players: the rule ran under both portraits): the line under the bar wraps between the faces
	var room: float = sub_room()
	_score.offset_left = -room * 0.5
	_score.offset_right = room * 0.5
	_score.offset_bottom = _score.offset_top + 28.0


func _front_tag(i: int) -> String:
	## v2.2: a front by the land (or lands) it came from: "from Ridge"
	if i < 0 or i >= _fronts.size():
		return ""
	var ids: Array = _fronts[i].get("fromIds", [])
	if ids.is_empty() and str(_fronts[i].get("from", "")) != "":
		ids = [_fronts[i]["from"]]
	var names: Array = []
	for id in ids:
		names.append(session.hex_name(str(id)))
	return ("from " + " & ".join(names)) if not names.is_empty() else ""


func _pair_marks(pairs: Array) -> Array:
	## what each pair on the table is, for its tag: a melee's front (the defenders answer every
	## one), or a free-for-all's two armies
	var out: Array = []
	for pr in pairs:
		var la: int = int(pr["la"])
		if _scramble:
			var ra: int = int(pr["ra"])
			var a: String = _front_tag(la).trim_prefix("from ")
			var b: String = _front_tag(ra).trim_prefix("from ")
			out.append({"text": ("%s vs %s" % [a, b]) if a != "" and b != "" else "", "col": Style.seat_color(str(pr["lp"])), "armies": [la, ra]})
		else:
			out.append({"text": _front_tag(la), "col": Style.seat_color(str(pr["lp"])), "armies": [la]})
	return out


func _pairs_of(r: Variant) -> Array:
	## The duels in one throw, left die against right die, with the sums each side made.
	##   l*/r*: pid, pip value, men (picks the dice), what the men count for; w: "a" left won,
	##   "b" right won, "" tie; la/ra: the army index on the field
	var out: Array = []
	if _scramble:
		for v in r:
			var i: int = int(v["i"])
			var j: int = int(v["j"])
			out.append({"lp": _front_pid(i), "lv": int(v["a"]), "ln": int(_left[i]), "lw": float(v["si"]), "la": i,
				"rp": _front_pid(j), "rv": int(v["b"]), "rn": int(_left[j]), "rw": float(v["sj"]), "ra": j, "w": str(v.get("w", ""))})
	elif _melee:
		for v in r:
			var fi: int = int(v["i"])
			## (v2.11: the men who fired, not the men left as the plate is read: it said "4+1 wall" at Ridge, which has none)
			out.append({"lp": _front_pid(fi), "lv": int(v["a"]), "ln": int(v["sa"]), "lw": float(v.get("fa", v["sa"])), "la": fi,
				"rp": _b_pid, "rv": int(v["b"]), "rn": int(v["sd"]), "rw": float(v.get("fd", v["sd"])), "ra": _def(), "w": str(v.get("w", "")),
				"s": int(v.get("s", -1))})
	elif _volley_mode:
		## v1.6: the men term is the firing line (fa/fd), at most five
		for v in r:
			out.append({"lp": _a_pid, "lv": int(v["a"]), "ln": int(v["sa"]), "lw": float(v.get("fa", v["sa"])), "la": 0,
				"rp": _b_pid, "rv": int(v["b"]), "rn": int(v["sd"]), "rw": float(v.get("fd", v["sd"])), "ra": _def(), "w": str(v.get("w", ""))})
	else:
		var bt: Dictionary = _beats[_bi]
		var last: Dictionary = r[0]
		var a_won: bool = bool(bt["a_won"])
		out.append({"lp": _a_pid, "lv": int(last["a"]), "ln": int(bt["a_size"]), "lw": float(bt["a_size"]), "la": 0,
			"rp": _b_pid, "rv": int(last["b"]), "rn": int(bt["b_size"]), "rw": float(bt["b_size"]), "ra": 1, "w": "a" if a_won else "b", "decisive": true})
	return out


func _reveal(pairs: Array, k: int, done: Callable) -> void:
	## the dice are down: settle each duel in turn, left to right
	if not visible or _state != "rolling":
		return
	if k >= pairs.size():
		done.call()
		return
	_settle_pair(pairs[k], k)
	var gap: float = (0.34 if _hands_on() else 0.24) if pairs.size() <= 3 else 0.2
	get_tree().create_timer(gap).timeout.connect(func(): _reveal(pairs, k + 1, done))


func _num(x: float) -> String:
	return str(int(x)) if absf(x - round(x)) < 0.05 else "%.1f" % x


func _settle_pair(pr: Dictionary, k: int) -> void:
	var w: String = str(pr["w"])
	var dec: bool = bool(pr.get("decisive", false))
	var sl: float = (float(pr["lv"]) + float(pr["lw"])) if dec else (5.0 * float(pr["lv"]) + float(pr["lw"]))
	var sr: float = (float(pr["rv"]) + float(pr["rw"])) if dec else (5.0 * float(pr["rv"]) + float(pr["rw"]))
	var tl: String = ("%s + %d = %s" % [_num(float(pr["lw"])), int(pr["lv"]), _num(sl)]) if dec else ("%d×5 + %s = %s" % [int(pr["lv"]), _num(float(pr["lw"])), _num(sl)])
	var tr: String = ("%s + %d = %s" % [_num(float(pr["rw"])), int(pr["rv"]), _num(sr)]) if dec else ("%d×5 + %s = %s" % [int(pr["rv"]), _num(float(pr["rw"])), _num(sr)])
	var terms: String = ""
	if not dec and not _scramble:
		## v2.9.1 (round 9, D: "I couldn't rebuild 29 beats 18 from the dice I could see"): every term of each total on
		## the plate itself, the walls' extra man named
		var ls: String = terms_said(int(pr["lv"]), int(pr["ln"]), float(pr["lw"]), Combat.line)
		var rs: String = terms_said(int(pr["rv"]), int(pr["rn"]), float(pr["rw"]), Combat.line)
		terms = "%s  ·  %s" % [ls, rs]
		tl = "%s = %s" % [ls, _num(sl)]
		tr = "%s = %s" % [rs, _num(sr)]
	_plaque(k, sl, sr, tl, tr, w, str(pr["lp"]), str(pr["rp"]), terms)
	_marks.read(k, _field, str(pr["lp"]) if w == "a" else (str(pr["rp"]) if w == "b" else "")) ## v2.2: which front it was, in the winner's colours
	var salvo_done: bool = _salvo_read(int(pr.get("s", -1)))
	if w == "":
		_tray.mark(k * 2, "tie")
		_tray.mark(k * 2 + 1, "tie")
		_float_at(k * 2, "tie!", Style.PARCH)
		if salvo_done:
			_update_odds()
		return
	_tray.mark(k * 2, "win" if w == "a" else "lose")
	_tray.mark(k * 2 + 1, "win" if w == "b" else "lose")
	if dec:
		return ## the decisive throw's losses land all at once (_after_exchange)
	var la: int = int(pr["la"])
	var ra: int = int(pr["ra"])
	var winner_army: int = la if w == "a" else ra
	var loser_army: int = ra if w == "a" else la
	_left[loser_army] = int(_left[loser_army]) - 1
	## v2.9.1 (round 9, D: "three exchanges all went against me but only two -1 markers showed over my dice"): the
	## mark stays over the losing die until the dice are taken up (it faded in 0.8 s, so a throw's first was gone
	## by its third)
	## (v2.11: and never more marks than there were men: a lone defender stormed from three sides lost "−1" three times over)
	if int(_left[loser_army]) >= 0:
		_float_at(k * 2 + (1 if w == "a" else 0), "−1", Style.CRIMSON.lightened(0.35), _throw_s, true)
	var sound: String = _field.volley(winner_army, loser_army)
	_field.set_count(loser_army, maxi(0, int(_left[loser_army])))
	if _scramble:
		_flinch(_face_of_front(loser_army))
	elif loser_army == _def():
		_flinch(_face_b)
	else:
		_flinch(_face_of_front(loser_army) if _melee else _face_a)
	_a_left = _attackers_up() if _melee else int(_left[0])
	_b_left = int(_left[_def()]) if not _scramble else int(_left[_b_front()])
	_update_counts()
	## v2.8: the hit lands: its volley heard by the men in it (once a throw), the field takes it (the stakes say how
	## hard), the count pops, and a line nearly spent wavers
	if not _throw_heard:
		_throw_heard = true
		feel.volley(int(pr["ln"]) + int(pr["rn"]))
	feel.impact(_throw_s, int(_left[loser_army]) <= 0)
	feel.pop(_count_b if loser_army == (_b_front() if _scramble else _def()) else _count_a, _throw_s)
	_feel_wavers()
	if not _melee or salvo_done:
		_update_odds() ## v2.4: a melee's odds once its salvo is all read (a half-read salvo is a state the price never meets)
	if sound != "": ## on the land the field plays its own (a crack per musket), and hands back none
		Audio.sfx(sound, -1.5 if sound == "volley" or sound == "shot" else -3.0, 0.08)
	get_tree().create_timer(0.12).timeout.connect(func(): Audio.sfx("hit", -9.0, 0.15))


func _read(i: int, text: String, won: bool, tie: bool) -> void:
	## the sum a die made, written on the felt in front of it
	var l := Style.label(text, 17, Style.CREAM, "bold")
	l.add_theme_constant_override("outline_size", 7)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.add_theme_color_override("font_color", Style.GOLD if won else (Style.PARCH if tie else Color(0.85, 0.55, 0.5)))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.size = Vector2(170, 24)
	## the two sums of a duel lean away from each other, so they never overlap
	var at: Vector2 = _tray.position + _tray.die_screen(i)
	var mate: Vector2 = _tray.position + _tray.die_screen(i + 1 if i % 2 == 0 else i - 1)
	var mid: float = (at.x + mate.x) * 0.5
	if i % 2 == 0:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		l.position = Vector2(mid - 6.0 - l.size.x, at.y + 28)
	else:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		l.position = Vector2(mid + 6.0, at.y + 28)
	add_child(l)
	_reads.append(l)
	l.modulate.a = 0.0
	create_tween().tween_property(l, "modulate:a", 1.0, 0.12)


static func terms_said(die: int, men: int, fired: float, line: int) -> String:
	## a volley's total, term by term: "6×5+4 men", and where walls give the defenders one more in the line, "6×5+4+1 wall"
	## (the men term is the firing line: every man, up to the line; Combat.fire)
	var base: int = mini(men, line) if line > 0 else men
	var extra: int = int(round(fired)) - base
	var out: String = "%d×5+%d %s" % [die, base, "man" if base == 1 else "men"]
	if extra > 0:
		out = "%d×5+%d+%d %s" % [die, base, extra, "wall" if extra == 1 else "walls"] ## v2.11: short enough for its half of the plate
	return out


func _plaque(k: int, sl: float, sr: float, tl: String, tr: String, w: String, lp: String, rp: String, terms: String = "") -> void:
	## v1.9: a brass score plate on the front rail under each duel: the two totals, the
	## winner's lit in their colour, the loser's dimmed (how each was made: hover it)
	var tx: float = (_tray.table_x(k * 2) + _tray.table_x(k * 2 + 1)) * 0.5
	var at: Vector2 = _tray.position + _tray.rail_screen(tx)
	var pw := 196.0 if terms == "" else 224.0
	## v2.11: a free-for-all of four or five throws six or ten pairs, and their plates lay over one another (five armies: one
	## total of each pair could be read). A plate is no wider than its pair's share of the rail
	var next: int = k + 1 if k * 2 + 3 < _tray.dice_count() else k - 1
	if next >= 0:
		var nx: float = (_tray.table_x(next * 2) + _tray.table_x(next * 2 + 1)) * 0.5
		pw = minf(pw, absf(_tray.rail_screen(nx).x - _tray.rail_screen(tx).x) - 2.0)
	var tight: bool = terms == "" and pw < 180.0
	var ph := 42.0 if terms == "" else 76.0 ## v2.10.1: at 56 the terms stood on the dark frame, not the parchment
	var paper := Rect2(Vector2(pw, ph) * BattleClose.PAPER.position, Vector2(pw, ph) * BattleClose.PAPER.size)
	var plate := TextureRect.new()
	var pt: Texture2D = Style.tex("res://assets/hud/plaque.png")
	plate.texture = pt
	plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plate.stretch_mode = TextureRect.STRETCH_SCALE
	plate.size = Vector2(pw, ph)
	plate.position = plate_spot(at, Vector2(pw, ph), foot_top())
	plate.mouse_filter = Control.MOUSE_FILTER_PASS
	plate.tooltip_text = (plate_winner(w, _who_plate(lp), _who_plate(rp)) + "\n%s   against   %s" % [tl, tr]) if w != "" else ("An even volley: fired again, nobody falls." if _evens_refired() else "An even volley: nobody falls.")
	add_child(plate)
	_reads.append(plate)
	if pt == null:
		var bg := Panel.new()
		bg.add_theme_stylebox_override("panel", Style.flat(Color(0.9, 0.84, 0.7, 0.95), Style.GOLD, 2, 8, 0))
		bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		plate.add_child(bg)
	var ink := Color(0.2, 0.12, 0.06)
	var dim := Color(0.42, 0.35, 0.28, 0.7)
	var lc: Color = Style.seat_color(lp).darkened(0.3) if w == "a" else (ink if w == "" else dim)
	var rc: Color = Style.seat_color(rp).darkened(0.3) if w == "b" else (ink if w == "" else dim)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 5 if tight else 12)
	row.position = Vector2(0, 0.0 if terms == "" else paper.position.y)
	row.size = Vector2(pw, 42.0 if terms == "" else 24.0)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.add_child(row)
	if terms != "":
		## v2.11 (four players: too small to read at 11, and cut by the plate's rim): each total's own terms under it (v2.10.1
		## had them in one line: which sum was whose had to be worked out), on the parchment and as large as it holds
		plate.set_meta("terms", terms)
		var halves: PackedStringArray = terms.split("  ·  ")
		var half_w: float = paper.size.x / float(maxi(1, halves.size()))
		for hi in halves.size():
			var tm := Style.label(halves[hi], BattleClose.terms_px(halves[hi], half_w - 2.0), Color(0.24, 0.15, 0.08), "bold")
			tm.name = "Terms%d" % hi
			tm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			tm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			tm.mouse_filter = Control.MOUSE_FILTER_IGNORE
			plate.add_child(tm)
			tm.position = Vector2(paper.position.x + hi * half_w, paper.end.y - 20.0)
			tm.size = Vector2(half_w, 20) ## (once it's in: a label sized before its font is known keeps a wider box)
	var l1 := Style.label(_num(sl), 24 if w == "a" else 19, lc, "display")
	var vs := Style.label(plate_word(w), 16, Color(0.4, 0.3, 0.2), "italic")
	var r1 := Style.label(_num(sr), 24 if w == "b" else 19, rc, "display")
	if tight:
		## (no room for "loses to": the winner's total is the larger and in his colour, and the words are in the tooltip)
		vs.visible = false
		var fs := 24
		while fs > 13 and Style.font("display").get_string_size(_num(sl), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + Style.font("display").get_string_size(_num(sr), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > pw * 0.8 - 5.0:
			fs -= 1
		l1.add_theme_font_size_override("font_size", fs if w == "a" else fs - 2)
		r1.add_theme_font_size_override("font_size", fs if w == "b" else fs - 2)
	for lb in [l1, vs, r1]:
		(lb as Label).vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		(lb as Label).size_flags_vertical = Control.SIZE_FILL
		(lb as Label).mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(lb)
	plate.pivot_offset = plate.size * 0.5
	plate.scale = Vector2(0.6, 0.6)
	plate.modulate.a = 0.0
	var tw := create_tween().set_parallel(true)
	tw.tween_property(plate, "modulate:a", 1.0, 0.12)
	tw.tween_property(plate, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _lift_plates() -> void:
	## v2.9.2 (round 11, shot 083: the hint came up over plates already hung, "This battle rolls to its end on its own"
	## across "28 loses to 30"): while the line over the strip is up, a plate on the rail stands above it
	var foot: float = foot_top()
	for r in _reads:
		if r is TextureRect and is_instance_valid(r) and (r as Control).visible and (r as Control).position.y + (r as Control).size.y > foot - 4.0:
			(r as Control).position.y = foot - 4.0 - (r as Control).size.y


static func plate_spot(at: Vector2, sz: Vector2, foot: float) -> Vector2:
	## v2.9.1 (round 8, F8: "the brass plates sit over ROLL/DONE and half-hide LET IT STAND and PRESS ON"): a plate
	## hangs from the front rail, and rises as far as it must to clear the foot's dial and chips
	var p: Vector2 = at - Vector2(sz.x * 0.5, sz.y * 0.35)
	if p.y + sz.y > foot - 4.0:
		p.y = foot - 4.0 - sz.y
	return p


func foot_top() -> float:
	## the top of what stands at the battlefield's foot (the dial and its chips), in this Control's coordinates
	var top: float = size.y
	if _ctl != null and is_instance_valid(_ctl):
		for c in _ctl.get_children():
			if (c == _ctl.dial or c is BaseButton) and (c as Control).visible:
				top = minf(top, (get_global_transform().affine_inverse() * (c as Control).get_global_rect().position).y)
		## (v2.11, B-029: the skip hint stood over the strip, and the plates rose off it on to the dice; it stands
		## beside the chips now, battle_controls.gd)
	return top


static func plate_word(w: String) -> String:
	## v2.8.3 (H9, a third first-time player read "35 v 7" and "10 v 16" and couldn't tell who had won): the
	## plate's middle word reads left to right, the left total first
	match w:
		"a":
			return "beats"
		"b":
			return "loses to"
	return "even"


static func plate_winner(w: String, left: String, right: String) -> String:
	var won: String = left if w == "a" else right
	var lost: String = right if w == "a" else left
	var tail: String = Style.says(lost, "loses")
	if lost == "You":
		tail = "you lose"
	return "%s the duel: %s a man." % [Style.says(won, "wins"), tail]


func _who_plate(pid: String) -> String:
	if session == null or pid == "" or pid == "neutral":
		return "The garrison"
	return session.name_of(pid)


func _evens_refired() -> bool:
	## an even volley is fired again in this fight: an assault's since v1.7, a melee's since rules 23
	## (before, a melee's even volley just cost nobody and was one of the exchange's three). v2.5:
	## never a scramble's, where an even volley costs nobody and isn't fired again (Combat's scramble)
	if _scramble:
		return false
	return not _melee or (session != null and session.map != null and session.map.rules >= 23)


func _tray_note(text: String) -> void:
	## a word over the table between throws of one exchange
	var l := Style.label(text, 18, Style.PARCH, "display")
	l.add_theme_constant_override("outline_size", 7)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.size = Vector2(size.x, 26)
	l.position = Vector2(0, _tray.position.y + _tray.rail_screen(0.0).y - 150.0)
	if _melee or _scramble:
		l.position.y -= 34.0 ## v2.4: over the fronts' tags on the rail, not on them
	add_child(l)
	l.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(l, "modulate:a", 1.0, 0.15)
	tw.tween_interval(1.1)
	tw.tween_property(l, "modulate:a", 0.0, 0.4)
	tw.tween_callback(l.queue_free)


func _feel_wavers() -> void:
	## v2.8: each side's count trembles while its line is nearly spent (FeelRules.spent)
	var wa: bool = FeelRules.spent(_a_left, _start_a)
	var wb: bool = FeelRules.spent(_b_left, _start_b)
	feel.waver(_count_a, wa)
	feel.waver(_count_b, wb)
	if not _on_land and not _scramble and feel.enabled:
		## the painted line sways too (not under Still paintings); on the land the plates and counts carry it
		_flat_field.waver(0 if not _melee else _lead_front(), wa and feel.power > 0.0)
		_flat_field.waver(_def(), wb and feel.power > 0.0)


func _weather_at(land: String) -> String:
	## v2.8: the sky over this battle when the table plays with weather (engine/weather.gd, rules 25): the round
	## being fought is the view's, the world as these fights began. Loaded, not preloaded, and asked only of a map
	## that has the rule, so a war without weather (and a build without the file) never asks
	if land == "" or session == null or view == null or session.map.get("weather") != true:
		return ""
	if not ResourceLoader.exists("res://engine/weather.gd"):
		return ""
	var wx: Script = load("res://engine/weather.gd")
	return str(wx.kind_in(session.map, int(view.round), wx.region_of(session.map, land)))


func _capital_at(land: String) -> bool:
	## v2.8: someone's capital is the prize of this battle
	if land == "" or session == null or not session.map.capitals or view == null:
		return false
	for pid in view.players:
		if str(view.players[pid].capital) == land:
			return true
	return false


func _float_at(i: int, text: String, col: Color, big: float = 0.0, stay: bool = false) -> void:
	## (v2.8: a man lost at high stakes is written bigger, and pops; v2.9.1: a man lost `stay`s over his die, with the
	## throw's readouts, until the dice are taken up)
	var l := Style.label(text, 26 + int(round(16.0 * big)), col, "display")
	if stay:
		l.set_meta("loss", 0.0) ## (not a name: a second sibling of one name is renamed)
		_reads.append(l)
	l.add_theme_constant_override("outline_size", 7)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var at: Vector2 = _tray.position + _tray.die_screen(i)
	l.position = at + Vector2(-16, -64)
	if not _marks.tags.is_empty():
		l.position.y -= 30.0 ## v2.2: over the pair's front tag on the rail, not on it
	if stay:
		l.set_meta("loss", l.position.y - 16.0) ## (v2.10.1: where it comes to rest)
	add_child(l)
	if big >= FeelRules.QUIET and feel.enabled and feel.power > 0.0:
		l.reset_size()
		l.pivot_offset = l.size * 0.5
		l.scale = Vector2.ONE * (1.0 + 0.5 * big)
		create_tween().tween_property(l, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var tw := create_tween().set_parallel(true)
	if stay:
		tw.tween_property(l, "position:y", l.position.y - 16.0, 0.4)
		return
	tw.tween_property(l, "position:y", l.position.y - 34.0, 0.8)
	tw.tween_property(l, "modulate:a", 0.0, 0.8).set_delay(0.3)
	tw.chain().tween_callback(l.queue_free)


func loss_marks() -> int:
	## v2.9.1 (round 9, D): the "−1"s on the table now, one over each die that lost a man this throw (the probe reads it)
	var n := 0
	for r in _reads:
		if is_instance_valid(r) and not (r as Node).is_queued_for_deletion() and (r as Node).has_meta("loss"):
			n += 1
	return n


static func plain_rule(melee: bool, scramble: bool, volleys: bool, walls: bool) -> String:
	## v2.7 (first): the battle in one plain line, under the odds (the formula is the line's tooltip and ? Dice)
	if scramble:
		return "Every army fires on the others at once; the last one standing takes it."
	if melee:
		return "Every front throws at the defenders at once; each higher throw kills a man."
	if not volleys:
		return "One throw each: the higher total wins."
	## v2.8.2 (a second first-time player never learned what "33 vs 35" on the rail were): the rule names them
	## v2.11: short enough to stand between the portraits at 19 (it ran 1130 px, under both)
	return "The higher total kills a man: the die × 5 + the men firing (the numbers on the rail)." + (" Walls let a sixth defender fire." if walls else "")


func _bar_odds(np: float, a: String, b: String, head: String, edge: String) -> void:
	## v2.7: the bar shows who's favoured; the reason ("4 men against 4: ...") goes to ? Dice and the rule
	## line's tooltip, and the line under the bar stays the plain rule until the battle is decided. A storm on
	## more than one front keeps its reason under the bar too, at 17: who still fights on how many fronts against
	## how many is what a commander with two columns needs as one falls back (probe v24b), and it changes
	## mid-battle where a duel's doesn't
	var shown := ""
	if edge.begins_with("Decided"):
		_score.text = edge
	else:
		_edge_now = edge
		if _help_now != null and is_instance_valid(_help_now):
			_help_now.text = edge
			_help_now.visible = edge != ""
		if _melee:
			shown = edge
	_odds_bar.show_odds(np, a, b, head, shown)


func may_call(taken: bool) -> Array:
	## v2.11 (round eleven: "You take Sound. Decided.", and ten seconds later Quill called on Fortune and it was 2 v 2): the
	## names of the losers who hold a favour and haven't used one here: they can still have the last exchange thrown again
	var kind_ok: bool = _event_kind() == Types.EVENT_INVASION or (_melee and session.map.rules >= 19)
	if not session.map.fortune or not _volley_mode or not kind_ok or _state == "done":
		return []
	var losers: Array = [_b_pid] if taken else (commanders_of(range(_fronts.size())).keys() if _melee else [_a_pid])
	return losers.filter(func(pid): return str(pid) != "neutral" and str(pid) != "" and fortune_held(str(pid)) > 0 and not bool(_f_used.get(str(pid), false))).map(
		func(pid): return Style.who(session.name_of(str(pid))))


static func decided_said(callers: Array) -> String:
	return "Decided." if callers.is_empty() else "Decided, unless %s on Fortune." % (Style.says(str(callers[0]), "calls") if callers.size() == 1 else " or ".join(callers) + " calls")


func _update_odds() -> void:
	## who this fight favours from here, in plain numbers
	var bar: _OddsBar = _odds_bar
	if not _volley_mode and not _melee:
		bar.show_odds(-1.0, _a_pid, _b_pid, "", "")
		return
	if _scramble:
		## v1.10: every army's chance of being the last standing, in its colours
		var sizes: Array = []
		for i in _fronts.size():
			sizes.append(maxi(0, int(_left[i])))
		var odds: Array = CallOdds.last_standing(sizes)
		var parts: Array = []
		var bits: Array = []
		## v2.11 (the last player, on the left, read "Commodore Hask 47% · You 53%" with Hask's colour on the left): in the
		## order the portraits stand, left to right, and adding up to a hundred
		var order: Array = range(_fronts.size()).filter(func(i): return int(sizes[i]) > 0)
		var place := func(i: int) -> int: return 0 if _station(i) == 0 else (2 if _station(i) == 1 else 1)
		order.sort_custom(func(a1, b1): return place.call(a1) < place.call(b1) if place.call(a1) != place.call(b1) else a1 < b1)
		var pcts: Array = OddsSaid.shares(order.map(func(i): return float(odds[i])))
		for k in order.size():
			var i: int = order[k]
			parts.append({"pid": _front_pid(i), "p": float(odds[i])})
			bits.append("%s %d%%" % [session.name_of(_front_pid(i)), int(pcts[k])])
		var standing := parts.size()
		if standing <= 1:
			var wn2: String = session.name_of(str(parts[0]["pid"])) if standing == 1 else "Nobody"
			bar.show_multi(parts, "%s %s" % [Style.says(wn2, "takes"), session.hex_name(str(_beats[_bi].get("resolves", "")))], "")
			_score.text = "Decided."
			return
		bar.show_multi(parts, "  ·  ".join(bits), "") ## v2.7: each army's chance above the bar; the rule under it
		return
	var a := 0
	if _melee:
		for i in _fronts.size():
			if not _fled(i):
				a += maxi(0, int(_left[i]))
	else:
		a = maxi(0, int(_left[0]))
	var d: int = maxi(0, int(_left[_def()]))
	var land0: String = session.hex_name(str(_beats[_bi].get("resolves", ""))) if _bi >= 0 else ""
	if a <= 0 or d <= 0:
		## decided: the bar goes all the way, and says so (it used to keep the last odds)
		var taken: bool = d <= 0
		var winner0: String = (_melee_lead_pid() if _melee else _a_pid) if taken else _b_pid
		var wn: String = session.name_of(winner0) if winner0 != "neutral" else "The garrison"
		var what: String = ("%s %s" % [Style.says(wn, "takes"), land0]) if _event_kind() == Types.EVENT_INVASION or _melee else ("%s the field" % Style.says(wn, "wins"))
		if not taken and (_event_kind() == Types.EVENT_INVASION or _melee):
			what = "%s %s" % [Style.says(wn, "holds"), land0]
		if taken and _melee:
			## v2.11 ("You take Cape. Decided", and Quill took it in the scramble that followed): two commanders' columns
			## standing over the fallen garrison have decided nothing yet
			var up: Array = range(_fronts.size()).filter(func(i): return int(_left[i]) > 0 and not _fled(i))
			if commanders_of(up).size() >= 2:
				_bar_odds(1.0, _melee_lead_pid(), _b_pid, "The defenders of %s are overrun" % land0, "Whose it is, the attackers fight out next.")
				return
		_bar_odds(1.0 if taken else 0.0, _melee_lead_pid() if _melee else _a_pid, _b_pid, what, decided_said(may_call(taken)))
		return
	var ties: bool = _event_kind() == Types.EVENT_INVASION or _melee
	## v2.4: a melee priced as the fronts it is (Combat.fronts_capture_rate, as the order card and the
	## AI price it since v2.3), not as one army of their sum, and without a column that fell back
	var p: float = Combat.fronts_capture_rate(_fronts_left(""), d, Combat.MODE_VOLLEYS, _fort_bonus()) if _melee else Combat.volley_capture_rate(a, d, ties, _fort_bonus())
	_low = [minf(float(_low[0]), p), minf(float(_low[1]), 1.0 - p)]
	var land: String = session.hex_name(str(_beats[_bi].get("resolves", ""))) if _bi >= 0 else ""
	var head: String
	var who: String = session.name_of(_melee_lead_pid() if _melee else _a_pid)
	if _melee and commanders_of(range(_fronts.size()).filter(func(i): return int(_left[i]) > 0 and not _fled(i))).size() == 1:
		## (v2.11, round eleven: "All the attackers together" went on with Oren's front down to nobody)
		head = "%s: %d%% to take %s" % [who, BattleClose.live_pct(p), land]
	elif _melee:
		head = "All the attackers together: %d%% to take %s" % [BattleClose.live_pct(p), land]
	elif _event_kind() == Types.EVENT_INVASION:
		head = "%s: %d%% to take %s" % [who, BattleClose.live_pct(p), land]
	else:
		head = "%s: %d%% to win the field" % [who, BattleClose.live_pct(p)]
	var diff: int = a - d
	var edge: String
	var men := func(n: int) -> String: return Style.plural(n, "man", "men")
	var tie_note: String = "  ·  ties go to the attacker" if ties and not _melee and not Combat.fair_ties else ""
	var fa0: int = Combat.fire(a)
	var fd0: int = Combat.fire(d, _fort_bonus()) ## v1.7: a fortress's defenders fire a longer line
	if Combat.line > 0 and not _melee:
		## v1.6: what the firing line means right now
		if fa0 == fd0:
			var deeper: String = who if a > d else (session.name_of(_b_pid) if _b_pid != "neutral" else "The garrison")
			edge = "%s against %d: both fire a full line of %d, so the dice alone decide each volley" % [men.call(a), d, fa0]
			if a != d:
				edge += "; %s %d more to lose" % [Style.says(deeper, "has"), absi(a - d)]
		else:
			var strong: String = who if fa0 > fd0 else (session.name_of(_b_pid) if _b_pid != "neutral" else "The garrison")
			edge = "%s against %d: %d fire against %d, so on equal pips %s the volley" % [men.call(a), d, maxi(fa0, fd0), mini(fa0, fd0), Style.who(strong) + (" win" if Style.who(strong) == "you" else " wins")]
			if fd0 > Combat.LINE:
				edge += " (the fortress fires a line of %d)" % fd0
		_bar_odds(p, _a_pid, _b_pid, head, edge)
		return
	if _melee:
		if Combat.line > 0:
			## (v2.1: since the firing line, the defenders don't split: their whole line answers every front)
			edge = "%s on %s against %s, whose whole firing line answers every front" % [Style.plural(a, "attacker"), Style.plural(_fronts_up(), "front"), Style.plural(d, "defender")]
		else:
			edge = "%s on %s against %s, who must split themselves across every front" % [Style.plural(a, "attacker"), Style.plural(_fronts_up(), "front"), Style.plural(d, "defender")]
	elif diff == 0:
		edge = "%s against %d: even numbers, the dice decide%s" % [men.call(a), d, tie_note]
	else:
		var side: String = who if diff > 0 else (session.name_of(_b_pid) if _b_pid != "neutral" else "The garrison")
		var pips: float = absf(float(diff)) / 5.0
		edge = "%s against %d: %s with a %d-man edge (%s pip%s on every throw)%s" % [men.call(a), d, Style.says(side, "throws"), absi(diff), _num(pips), "" if absf(pips - 1.0) < 0.05 else "s", tie_note]
	_bar_odds(p, _melee_lead_pid() if _melee else _a_pid, _b_pid, head, edge)


func _fronts_up() -> int:
	var n := 0
	for i in _fronts.size():
		if int(_left[i]) > 0 and not _fled(i):
			n += 1
	return n


func _fronts_left(pid: String) -> Array:
	## the men of each front still in the fight (a commander's only, given one; "" every one)
	var out: Array = []
	for i in _fronts.size():
		if int(_left[i]) > 0 and not _fled(i) and (pid == "" or _front_pid(i) == pid):
			out.append(int(_left[i]))
	return out


func fronts_now(more_to: int = -1, more: int = 0) -> Array:
	## [[pid, men]] of every front still in the fight, with `more` men called up to one of them
	var out: Array = []
	for i in _fronts.size():
		if int(_left[i]) > 0 and not _fled(i):
			out.append([_front_pid(i), int(_left[i]) + (more if i == more_to else 0)])
	return out


func fronts_then(sizes: Array) -> Array:
	## [[pid, men]] of the fronts as they stood before the exchange just fought (the call's `fronts0`)
	var out: Array = []
	for i in mini(sizes.size(), _fronts.size()):
		if int(sizes[i]) > 0 and not _fled(i):
			out.append([_front_pid(i), int(sizes[i])])
	return out


func rivals_said(storm: Dictionary, att: String, pr: float) -> String:
	## "likely, 76% to end up holding it. The defenders fall (99%), then Governor Quill fights you for it"
	var others: Array = (storm["takes"] as Dictionary).keys().filter(func(k): return str(k) != att)
	var them: String = str(session.name_of(str(others[0]))) if others.size() == 1 else "the %d of you" % (others.size() + 1)
	var last: String = "%s fights %s for it" % [them, "you" if session.is_human(att) and session.living_humans().size() < 2 else str(session.name_of(att))] if others.size() == 1 else "%s fight for it" % them
	return "%s, %d%% to end up holding it. The defenders fall (%d%%), then %s." % [OddsSaid.word(pr), OddsSaid.pct(pr), OddsSaid.pct(float(storm["falls"])), last]


func _event_kind() -> String:
	return str(_event().get("kind", ""))


const TIER_SAID := "The look of the dice this army throws, by the men it has left: the same die, dressed finer as the army grows (? Dice lists them)."
static func tier_said(n: int) -> String:
	## v2.8.5 (a second-evening player never knew what "Lone holdout dice" meant): the name, said for this army
	var i: int = DiceStage.tier_for(n)
	var lo: int = int(DiceStage.TIERS[i]["min"])
	var hi: int = int(DiceStage.TIERS[i + 1]["min"]) - 1 if i + 1 < DiceStage.TIERS.size() else -1
	var span: String = ("%d or more men" % lo) if hi < 0 else ("%d man" % lo if lo == hi else "%d to %d men" % [lo, hi])
	return "%s dice: what an army of %s throws. The dice dress finer as an army grows, and every one rolls the same: only the look changes (? Dice lists them)." % [str(DiceStage.TIERS[i]["name"]), span]


const BASES_SAID := ". Each figure stands on its commander's colour"
const HELP_W := 560.0 ## v2.8.3: the dice help's width, in the middle of the field


func _dice_help() -> PanelContainer:
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", Style.flat(Color(0.06, 0.04, 0.03, 0.94), Color(Style.GOLD, 0.7), 2, 10, 14))
	## v2.8.3 (H9, a third first-time player: open, it covered his own portrait, his count and his stars on the
	## right): it opens in the middle of the field, under the battle's title, between the two commanders
	pc.set_anchors_and_offsets_preset(PRESET_CENTER_TOP)
	pc.offset_top = 186
	pc.offset_left = -HELP_W * 0.5
	pc.offset_right = HELP_W * 0.5
	pc.grow_horizontal = Control.GROW_DIRECTION_BOTH
	pc.grow_vertical = Control.GROW_DIRECTION_END
	pc.visible = false
	pc.mouse_filter = Control.MOUSE_FILTER_STOP
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	pc.add_child(v)
	v.add_child(Style.label("HOW A THROW IS SCORED", 18, Style.GOLD, "display"))
	## v2.7: this battle's edge, which sat under the odds bar at 14 px
	_help_now = Style.label(_edge_now, 15, Style.GOLD.lightened(0.25), "italic")
	_help_now.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_help_now.custom_minimum_size = Vector2(HELP_W - 40.0, 0)
	_help_now.visible = _edge_now != ""
	v.add_child(_help_now)
	var rule_txt: String = "Each side throws a die. Its pips count five men apiece; add the men in the firing line, at most five a side (six behind a fortress's or a capital's walls). The higher total wins the volley and the loser loses a man; an even volley is fired again.\n\nA big army can't win every volley: only its front rank fires. It wins by staying power, able to lose men long after the other side is gone. Numbers still tell: a lone holdout firing one man against five needs a miracle." if Combat.line > 0 else "Each side throws a die. Its pips count five men apiece; add the men still standing. The higher total wins the volley and the loser loses a man.\n\nSo every five men you bring is worth a whole pip on every throw — a big army wins most volleys even on a bad roll, and a lone holdout needs a miracle."
	rule_txt += "\n\nEach duel's two totals sit on the brass plate on the rail beneath it, the winner's in their colour, and its word says who won: “35 beats 7” (hover a plate to see how each was made)."
	if session != null and session.map != null and session.map.fortune:
		rule_txt += "\n\n✦ Fortune: the stars under each commander are their favours. After an exchange that goes badly for you, spend one and that exchange is thrown again, once a battle. Lit stars can be called on now."
	var t := Style.label(rule_txt, 14, Style.CREAM)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size = Vector2(HELP_W - 40.0, 0)
	v.add_child(t)
	v.add_child(Style.label("THE DICE AN ARMY THROWS", 15, Style.GOLD, "display"))
	var names := ["whittled wood, burnt pips", "old bone", "ivory, enamel pips in its colours", "lacquer in its colours, brass edges", "gold, gem pips and the imperial star"]
	for i in DiceStage.TIERS.size():
		var tdef: Dictionary = DiceStage.TIERS[i]
		var hi: int = int(DiceStage.TIERS[i + 1]["min"]) - 1 if i + 1 < DiceStage.TIERS.size() else -1
		var rng: String = ("%d–%d men" % [int(tdef["min"]), hi]) if hi > int(tdef["min"]) else (("%d+ men" % int(tdef["min"])) if hi < 0 else "%d men" % int(tdef["min"]))
		var row := Style.label("%s  (%s): %s" % [str(tdef["name"]), rng, names[i]], 13, Style.PARCH, "italic")
		row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.custom_minimum_size = Vector2(HELP_W - 40.0, 0)
		v.add_child(row)
	return pc


func _toggle_help() -> void:
	_help.visible = not _help.visible
	_help.z_index = 60 ## (v2.11: over a commander's words, which stand at 50: Oren's covered its title)


func _flinch(face: Control) -> void:
	## the commander who just lost a man winces in the ring
	var tw := create_tween()
	tw.tween_property(face, "rotation", 0.06, 0.04)
	tw.tween_property(face, "rotation", -0.05, 0.05)
	tw.tween_property(face, "rotation", 0.0, 0.05)
	var m: Color = face.modulate
	face.modulate = Color(1.25, 0.8, 0.8)
	create_tween().tween_property(face, "modulate", m, 0.3)


func _after_exchange() -> void:
	if not _volley_mode:
		## the decisive roll: reveal totals, then the loser falls and the winner bleeds
		var b: Dictionary = _beats[_bi]
		var a_won: bool = bool(b["a_won"])
		var left: int = int(b["left"])
		_a_left = left if a_won else 0
		_b_left = 0 if a_won else left
		Audio.sfx("cannon", -4.0)
		_field.volley(0 if a_won else 1)
		feel.impact(FeelRules.stakes(int(b["a_size"]), int(b["b_size"]), true, _capital_here), true) ## v2.8
		get_tree().create_timer(0.35).timeout.connect(func():
			_field.set_count(0, _a_left)
			_field.set_count(1, _b_left))
		_update_counts()
		get_tree().create_timer(1.1).timeout.connect(func(): _finish_engagement())
		return
	_exchange += 1
	if not _scramble:
		_one_man_left()
	_roll_remark()
	_field.reload(0)
	_field.reload(_def())
	## calls already on the log (officers', or replayed) happen here, front by front — before
	## "is anyone standing": v1.8 Fortune can throw back the exchange that ended the battle
	var calls: Array = _calls_at(_ri)
	if not calls.is_empty():
		for c in calls:
			_seen_calls["%d|%d" % [int(c.get("front", 0)), _ri]] = true
		_show_calls(calls)
		return
	if bool(_event().get("pending", false)) and _ri >= _rolls.size():
		_ask()
		return
	if _all_down():
		get_tree().create_timer(0.5).timeout.connect(func(): _finish_engagement())
		return
	if _ri >= _rolls.size():
		get_tree().create_timer(0.4).timeout.connect(func(): _finish_engagement())
		return
	_state = "ready"
	_auto_t = 0.35
	_dial.set_label("ROLL", _roll_said())


func _one_man_left() -> void:
	## v1.13: a side down to its last man against three or more, mid-fight: the drum rolls
	## (v2.10, the first session's player: "ONE MAN LEFT arrives after the count reads 0 and Decided": a man left in the
	## battle's last exchange who falls in it is not a last stand; the verdict has the word. BattleClose.doomed)
	## v2.11 (a posting's player: the shout filled the field while his count read 0): said when the exchange is over, not at
	## each of its throws
	var na: int = int(_left[0])
	var nb: int = int(_left[_def()])
	if not _last_stand and _exchange >= 1 and not _melee and not _scramble and ((na == 1 and nb >= 3) or (nb == 1 and na >= 3)) \
			and not BattleClose.doomed(na, nb, _ri >= _rolls.size(), bool((_beats[_bi] as Dictionary).get("a_won", false)) if _bi >= 0 and _bi < _beats.size() else false):
		_last_stand = true
		_shout_text("ONE MAN LEFT", Style.PARCH)
		Audio.sfx("drumroll", -6.0)
		feel.rolled() ## v2.8: the next throw's drum doesn't stack on this one


func _all_down() -> bool:
	if _scramble:
		var standing := 0
		for v in _left:
			if int(v) > 0:
				standing += 1
		return standing <= 1
	if int(_left[_def()]) <= 0:
		return true
	for i in range(0, _def()):
		if int(_left[i]) > 0 and not _fled(i):
			return false
	return true


func _fled(i: int) -> bool:
	return _melee and bool(_fronts[i].get("fellBack", false)) and _seen_calls.has("fell|%d" % i)


func _call_boundary(at: int) -> bool:
	## an exchange ends where any call on the log was made (Fortune can cut one short)
	if not _melee:
		for c in _event().get("calls", []):
			if int(c.get("at", -1)) == at:
				return true
		return false
	for c in _event().get("defCalls", []):
		if int(c.get("at", -1)) == at:
			return true
	for f in _fronts:
		for c in f.get("calls", []):
			if int(c.get("at", -1)) == at:
				return true
	return false


func _calls_at(at: int) -> Array:
	var out: Array = []
	if _melee:
		## v1.10: the defender's Fortune comes first, as the engine asks it first
		if not _seen_calls.has("-1|%d" % at):
			for c in _event().get("defCalls", []):
				if int(c.get("at", -1)) == at:
					var dc: Dictionary = c.duplicate()
					dc["front"] = -1
					out.append(dc)
		for i in _fronts.size():
			if _seen_calls.has("%d|%d" % [i, at]):
				continue
			for c in _fronts[i].get("calls", []):
				if int(c.get("at", -1)) == at:
					var cc: Dictionary = c.duplicate()
					cc["front"] = i
					out.append(cc)
	else:
		if _seen_calls.has("0|%d" % at):
			return out
		for c in _event().get("calls", []):
			if int(c.get("at", -1)) == at:
				out.append(c)
	return out


const FORTUNE_CAP := "Fortune: offered when an exchange goes badly"
const FORTUNE_HOW := " Nothing to press until then: when it happens the call plate offers it (T), on Auto-roll too."
const ONLY_PRESS := "Cut off, and no reserves at home: your men press on."


func _ask() -> void:
	## Paused in the session: the commander calls it.
	_state = "call"
	var p: Dictionary = session.pending
	var a: int = int(p.get("a", _a_left))
	var d: int = int(p.get("d", _b_left))
	var res: int = int(p.get("reserves", 0))
	var refuge: String = str(p.get("refuge", ""))
	var pr: float = Combat.capture_rate(a, d, Combat.MODE_VOLLEYS, _fort_bonus()) if a > 0 and d > 0 else (1.0 if d <= 0 else 0.0)
	## v2.4: a commander's columns in a melee take the land together, so the call quotes all of theirs
	## (the engine sends them: this column's men first, then his others still fighting)
	var mine: Array = p.get("mine", [])
	var together: bool = _melee and mine.size() >= 2 and a > 0 and d > 0
	var d_all: int = int(p.get("dTotal", d))
	if together:
		pr = Combat.fronts_capture_rate(mine, d_all, Combat.MODE_VOLLEYS, _fort_bonus())
	## v2.11 (round ten): with a rival storming it too, the defenders' fall isn't the land: the call quotes the odds he
	## ends up holding it, and says what comes between (call_odds.gd)
	var att: String = str(p.get("attacker", ""))
	var storm: Dictionary = CallOdds.storm(fronts_now(), d_all, _fort_bonus()) if _melee else {}
	var rivals: bool = _melee and int(storm["rivals"]) >= 2 and (storm["takes"] as Dictionary).has(att)
	if rivals:
		pr = float(storm["takes"][att])
	var who: String = session.name_of(str(p.get("attacker", "")))
	var whose: String = ("%s call · " % Style.owns(who, true)) if _melee else ""
	if _melee and _fronts_of(str(p.get("attacker", ""))) >= 2 and str(p.get("from", "")) != "":
		whose = "%s call for the column from %s · " % [Style.owns(who, true), session.hex_name(str(p["from"]))] ## v2.1: which of his fronts
	if rivals:
		_odds.text = whose + rivals_said(storm, att, pr)
	elif together:
		_odds.text = whose + "%s together: %s — %d%% to take it" % ["both columns" if mine.size() == 2 else "all %d columns" % mine.size(), OddsSaid.word(pr), OddsSaid.pct(pr)]
	else:
		## v2.7: the word from the number beside it (OddsSaid), as on the order card
		_odds.text = whose + "From here: %s — %d%% to take it" % [OddsSaid.word(pr), OddsSaid.pct(pr)]
	## v1.8: Fortune offered (the exchange went badly for the one choosing)
	var fortune: bool = bool(p.get("fortune", false))
	var side: String = str(p.get("side", ""))
	var only_fortune: bool = fortune and (side == "d" or bool(p.get("ended", false)))
	var mine0 := 0.0
	var mine1 := 0.0
	if fortune:
		var a0: int = int(p.get("a0", a))
		var d0: int = int(p.get("d0", d))
		var p0: float = Combat.capture_rate(a0, d0, Combat.MODE_VOLLEYS, _fort_bonus())
		mine0 = p0 if side == "a" else 1.0 - p0
		mine1 = pr if side == "a" else 1.0 - pr
		if _melee and p.has("fronts0"):
			## v2.11 (round ten): every front in it, as the bar above counts them, before the exchange and after
			var was: Dictionary = CallOdds.storm(fronts_then(p.get("fronts0", [])), d0, _fort_bonus())
			mine0 = float((was["takes"] as Dictionary).get(att, 0.0)) if side == "a" else 1.0 - float(was["falls"])
			mine1 = float((storm["takes"] as Dictionary).get(att, 0.0)) if side == "a" else 1.0 - float(storm["falls"])
			fortune_before = mine0
		fortune_after = mine1
		## v2.7 (first): a favour isn't offered on an exchange that left the battle still his (the pre-walk of 26 Nov:
		## the tutorial's round 2, "That exchange cost you dear: 99% → 96%", taught him to spend it on nothing a round
		## before the lesson says to keep it). He lets it stand, as he would; the favour waits for a battle that needs it
		## (v2.11: nor on one with nothing to win back: "0% → 0%. Thrown again, you're back to 0%")
		if (mine1 >= STILL_SAFE or mine0 < 0.005) and session.is_human(str(p.get("chooser", ""))):
			fortune = false
			fortune_kept += 1
	_quiet = only_fortune and not fortune ## nothing left to ask: the exchange stands by itself
	_fortune_ask = fortune and session.is_human(str(p.get("chooser", "")))
	## v2.11 (the hotseat players: "Your call, Commander", with both of them watching): at a shared computer the plate is
	## headed with the name of whoever it asks
	var shared: String = "" if session.living_humans().size() < 2 else str(session.name_of(str(p.get("chooser", p.get("attacker", "")))))
	_btn_fortune.visible = fortune
	_btn_reserves.visible = not only_fortune
	_btn_fall.visible = not only_fortune
	if fortune:
		## v2.7 (first): honest about a long shot (the walk of Dad's first hour: his last man against three, "9% →
		## 0%", and one bright button to throw it again), and saying what Fortune is the moment it's offered
		var held: int = int(p.get("fortunes", 1))
		var long_shot: bool = mine0 < LONG_SHOT
		_btn_fortune.tooltip_text = "Spend a favour (%s): that exchange never happened, and the dice fly again. Once a battle." % ("your only one" if held == 1 else "you hold %d" % held)
		if session.map != null and session.map.rules >= 22:
			_btn_fortune.tooltip_text += "\nIf any of that exchange had gone the other side's way, Fortune owes them for it:" + Moments.OWED_SAID.trim_prefix(":")
		_btn_fortune.modulate = Color(1, 1, 1, 0.72) if long_shot else Color.WHITE
		if long_shot:
			_btn_fortune.text = ("Throw it again anyway   (T)" if _btn_fortune.icon != null else "✦ Throw it again anyway   (T)")
			_odds.text = "That exchange cost you: %d%% → %d%%. Thrown again, you're back to %d%%: still a long shot." % [OddsSaid.pct(mine0), OddsSaid.pct(mine1), OddsSaid.pct(mine0)]
		else:
			_btn_fortune.text = ("Fortune: throw it again   (T)" if _btn_fortune.icon != null else "✦ Fortune: throw it again   (T)")
			## ("dear" only for a real loss: a few points aren't)
			_odds.text = "That exchange cost you%s: %d%% → %d%%. Thrown again, you're back to %d%%." % [" dear" if mine0 - mine1 >= DEAR else "", OddsSaid.pct(mine0), OddsSaid.pct(mine1), OddsSaid.pct(mine0)]
		_hint.text = "✦ Fortune: once a battle, you may have a bad exchange thrown again, as if it never happened. You hold %d." % held
	else:
		_btn_fortune.modulate = Color.WHITE
		_hint.text = call_hint(res > 0, refuge != "")
	if shared != "":
		_hint.text = "%s: %s" % [shared.to_upper(), _hint.text]
	var pr2: float = pr2_for(a, d, res, together, mine, d_all)
	if rivals and res > 0:
		pr2 = float((CallOdds.storm(fronts_now(int(p.get("front", 0)), res), d_all, _fort_bonus())["takes"] as Dictionary).get(att, 0.0))
	if res > 0:
		var keeps: int = _home_keeps(p.get("reserveFrom", []))
		_odds.text += "   ·   with the reserves: %d%%%s" % [OddsSaid.pct(pr2),
			(" (%s keeps %d)" % [session.hex_name(str((p.get("reserveFrom", []) as Array)[0]["from"])), keeps]) if keeps >= 0 else ""]
	var src: Array = p.get("reserveFrom", [])
	var from_name: String = session.hex_name(str(src[0]["from"])) if not src.is_empty() else ""
	## v2.8.8 (pitch 3, round 7's M7: "the attack box said LIKELY 87% ... and I lost 11 against 9"): every call says what
	## it leaves you with, in the order card's form and one number a button: pressing on its odds (on the dial), the
	## reserves theirs and what home keeps (its tip), falling back the men it saves (call_words.gd)
	var cw: Dictionary = CallWords.words(pr, pr2 if res > 0 else -1.0, res, from_name, _home_keeps(src), session.hex_name(refuge) if refuge != "" else "", a)
	_btn_reserves.text = str(cw["reserves"])
	_btn_reserves.tooltip_text = str(cw["reserves_tip"])
	_btn_reserves.disabled = res <= 0
	_btn_fall.text = str(cw["fall"])
	_btn_fall.tooltip_text = str(cw["fall_tip"])
	_btn_fall.disabled = refuge == ""
	press_words = str(cw["press"])
	## v2.8 (rules 25, the table's "charge"): the bayonet, at the odds the engine gives it, beside pressing on's
	var can_charge: bool = bool(p.get("charge", false)) and not only_fortune
	_btn_charge.visible = can_charge
	if can_charge:
		var co: float = float(p.get("chargeOdds", Combat.charge_rate(a, d, mini(1, _fort_bonus()))))
		_btn_charge.text = "⚔ Charge · %s %d%%   (C)" % [OddsSaid.word(co), OddsSaid.pct(co)] ## (the order card's word and number)
		_btn_charge.tooltip_text = "Fix bayonets: one throw settles the rest of this battle. Each side adds its men to twice its die%s; the winner loses half as many men as the loser had. Pressing on instead: %d%%." % [", and the walls add a pip to theirs" if _fort_bonus() > 0 else "", OddsSaid.pct(pr)]
		_odds.text += "   ·   charge: %s, %d%%" % [OddsSaid.word(co), OddsSaid.pct(co)]
	## v2.8.4 (J2): a call with one live choice isn't a call. No reserves at home, no road back, no bayonet and no
	## favour on offer: they press on, and the battle says so instead of waiting on a plate with two dead buttons
	var only_press: bool = not only_fortune and not _fortune_ask and res <= 0 and refuge == "" and not can_charge
	if only_press:
		_quiet = true
		if manual and _ctl != null:
			_ctl.say(ONLY_PRESS)
	if (manual and not _quiet) or _fortune_ask:
		var seen: int = int(Settings.get_value("calls_seen", 0))
		_hint.visible = seen < 4 or fortune ## v2.7: what Fortune is, every time it's offered
		if seen < 4 and not fortune:
			Settings.remember("calls_seen", seen + 1)
		_call_plate.visible = true
		_dial.set_label("LET IT STAND" if only_fortune else "PRESS ON", "Space" if only_fortune else press_words)
		var war_key: String = "%d|%d" % [session.get_instance_id(), int(session.get("match_seed"))]
		if can_charge and _offered_in != war_key and _advisor.visible and session.is_human(str(p.get("attacker", ""))) and Lines.has("advisor", "charge_offer"):
			_offered_in = war_key ## v2.8: once a war, the first time the Charge is his to call (the battle is waiting on him)
			_advisor.react("alarm", "charge_offer", 6.2)
		_call_plate.modulate.a = 0.0
		create_tween().tween_property(_call_plate, "modulate:a", 1.0, 0.15)
		## v2.3: the call is the moment. The dice help that opens by itself in a first battle covered
		## the plate's Fortune button (? Dice brings it back), and the exchange's shout sat across the
		## plate's words: both give way
		_help.visible = false
		if _shout.modulate.a > 0.0:
			if _shout_tw != null and _shout_tw.is_valid():
				_shout_tw.kill()
			_shout_tw = create_tween()
			_shout_tw.tween_property(_shout, "modulate:a", 0.0, 0.15)
	else:
		_auto_t = 0.7
		_call_plate.visible = false ## (v2.7: a pause that asks him nothing shows no plate)
		_dial.set_label("…", "")
	_counsel(a, d, res, refuge, pr)


const TITLE_ROOM := 760.0 ## the title's width between the portraits (px of the 1440-wide design)


func _two_at_table(b: Dictionary) -> bool:
	var who := {}
	for pid in [str(b.get("a", "")), str(b.get("b", ""))]:
		if session.is_human(pid):
			who[pid] = true
	for f in (b.get("event", {}) as Dictionary).get("fronts", []):
		var fp: String = str(f.get("attackerId", f.get("playerId", "")))
		if session.is_human(fp):
			who[fp] = true
	return who.size() > 1


static func call_hint(reserves: bool, refuge: bool) -> String:
	## the calls there are (v2.11, round eleven: "throw in the RESERVES still at home" beside a button reading "No reserves at home")
	var ways: Array = ["PRESS ON (Space)"]
	if reserves:
		ways.append("throw in the RESERVES still at home")
	if refuge:
		ways.append("FALL BACK to save the men")
	if ways.size() == 1:
		return "Your call, Commander: PRESS ON (Space). There is nowhere to fall back to."
	return "Your call, Commander: %s%s or %s." % [", ".join(ways.slice(0, -1)), "," if ways.size() > 2 else "", ways[-1]]


static func opening_key(lost_a: int, lost_d: int, pr: float, cut_off: bool) -> String:
	## what the chief of staff has to say of the first exchange ("" for nothing). v2.11 (round eleven): "They are giving as
	## good as they get" was one of a bad opening's lines, said of three men lost for none; it is an even one's. And no
	## "Fall back now and save the men" beside 87% to take it
	if cut_off and lost_a >= lost_d:
		return "cut_off"
	if (lost_a > 0 and pr < 0.2) or (pr < 0.6 and lost_a - lost_d >= 2):
		return "opening_bad" ## (v2.11: "Their line is buckling" beside "2% to take it")
	if lost_a == lost_d and lost_a >= 2 and pr < 0.8:
		return "opening_even"
	if (lost_d >= 3 or lost_d - lost_a >= 2) and pr >= 0.4:
		return "opening_good"
	return ""


func _counsel(a: int, d: int, res: int, refuge: String, pr: float = 1.0) -> void:
	## The chief of staff reads the opening exchange once per battle.
	var att: String = str(session.pending.get("attacker", _a_pid))
	if _advised or not _advisor.visible or not session.is_human(att):
		return
	if bool(session.pending.get("ended", false)):
		return ## v2.11: a column that has fallen is asked for Fortune alone, and "Nowhere to fall back to" was said for it
	_advised = true
	var fi: int = int(session.pending.get("front", 0))
	var start_a: int = int(_fronts[fi]["size"]) if _melee else int(_beats[_bi]["a_size"])
	var start_d: int = int(_event().get("defenderSize", _beats[_bi].get("b_size", d))) if _melee else int(_beats[_bi]["b_size"])
	var lost_a: int = start_a - a
	var lost_d: int = start_d - (int(session.pending.get("dTotal", d)) if _melee else d)
	var key: String = opening_key(lost_a, lost_d, pr, refuge == "")
	if key != "":
		_advisor.react("happy" if key == "opening_good" else "alarm", key, 3.2)


func _answer(call: String) -> void:
	if _state != "call":
		return
	_fortune_ask = false
	_quiet = false
	_call_plate.visible = false
	_state = "wait"
	_dial.set_label("…", "")
	var p: Dictionary = session.pending.duplicate()
	var at: int = int(p.get("rolls", _ri))
	var fi: int = int(p.get("front", 0))
	session.answer(call) ## re-resolves; the cinema hands us the longer log (extend)
	_seen_calls["%d|%d" % [fi, at]] = true
	if call == Combat.CALL_PRESS:
		if _advised and _advisor.visible and session.is_human(str(p.get("attacker", ""))) and _exchange == 1:
			_advisor.react("happy", "press", 2.0)
		match _field.charge(fi if _melee else 0): ## v1.10: a charge is heard
			"horse":
				Audio.sfx("horse_trample", -5.0, 0.08)
				Audio.sfx("hurrah", -8.0)
				if randf() < 0.45:
					get_tree().create_timer(0.35).timeout.connect(func(): Audio.sfx("neigh", -9.0, 0.1))
			"foot":
				Audio.sfx("hurrah", -5.0)
		## in a melee other fronts may also have called at this moment: show them, then go on
		var rest: Array = _calls_at(at)
		if not rest.is_empty():
			for c in rest:
				_seen_calls["%d|%d" % [int(c.get("front", 0)), at]] = true
			_show_calls(rest)
			return
		if bool(_event().get("pending", false)) and _ri >= _rolls.size():
			_ask()
			return
		_roll_exchange()
		return
	if call == Combat.CALL_STAND:
		## v1.8: Fortune declined: the exchange stands (and if it ended the battle, so be it)
		## (v2.11, two at one computer, 22 Dec: "Finn's last column retreated without asking him", in the battle that lost him the
		## war: in a melee "ended" is that column's end, not the battle's. The field closed, and the officers called the rest)
		if (bool(p.get("ended", false)) and not _melee) or _all_down():
			_finish_engagement()
			return
		var rest2: Array = _calls_at(at)
		if not rest2.is_empty():
			for c in rest2:
				_seen_calls["%d|%d" % [int(c.get("front", 0)), at]] = true
			_show_calls(rest2)
			return
		if bool(_event().get("pending", false)) and _ri >= _rolls.size():
			_ask()
			return
		_roll_exchange()
		return
	var entry := {"call": call, "at": at, "to": str(p.get("refuge", "")), "front": fi}
	entry["n"] = int(p.get("reserves", 0)) if call == Combat.CALL_RESERVES else int(p.get("a", _a_left))
	if call == Combat.CALL_FORTUNE:
		## the counts before the exchange that never happened
		entry["a"] = int(p.get("a0", _a_left))
		entry["d"] = int(p.get("d0", _b_left))
		if p.has("fronts0"):
			entry["fronts"] = p["fronts0"]
		entry["by"] = str(p.get("chooser", ""))
		entry["side"] = str(p.get("side", ""))
	_show_calls([entry])


func _show_calls(calls: Array) -> void:
	## reserves and retreats, shown one after another; then the battle goes on (or ends)
	_state = "wait"
	var delay := 0.0
	var ends := false
	var charge: Dictionary = {}
	for c in _together(calls):
		var cc: Dictionary = c
		if str(cc.get("call", "")) == Combat.CALL_CHARGE:
			charge = cc ## v2.8: the charge is the battle's last word: told after the rest, and it settles the battle
			continue
		get_tree().create_timer(delay).timeout.connect(func(): _show_call(cc))
		delay += 1.5 if str(cc.get("call", "")) == Combat.CALL_RESERVES else (2.4 if str(cc.get("call", "")) == Combat.CALL_FORTUNE else 1.8)
		if str(cc.get("call", "")) == Combat.CALL_FALL_BACK and not _melee:
			ends = true
	if not charge.is_empty():
		get_tree().create_timer(delay).timeout.connect(func(): _charge(charge))
		return
	get_tree().create_timer(delay).timeout.connect(func():
		if _state != "wait":
			return
		if ends or _all_down():
			_finish_engagement()
		elif bool(_event().get("pending", false)) and _ri >= _rolls.size():
			_ask()
		else:
			_state = "ready"
			_auto_t = 0.3
			_dial.set_label("ROLL", _roll_said()))


func _charge(_c: Dictionary) -> void:
	## v2.8 (the Charge, rules 25): the bayonet. One throw settles the rest of the battle. The drum rolls up under a
	## run-in (the line goes in, whoever charged calls it: our side the advisor, a rival his own bark), and the two dice
	## fly at its peak: each side's men and twice its die (the walls a pip more), the loser's men all gone, the winner
	## short half as many. Live (his own click) or off the log (his officers, a rival), the same moment
	var ch: Dictionary = Combat.charge_of(_event())
	if ch.is_empty() or not visible:
		_finish_engagement() ## (a call the log doesn't hold: nothing to throw)
		return
	charges += 1
	_state = "wait"
	_call_plate.visible = false
	_dial.set_label("…", "")
	var a: int = int(ch.get("a", _a_left))
	var d: int = int(ch.get("d", _b_left))
	var s := 1.0 ## the biggest beat a battle has: the top of the feel's scale, whatever the men
	_shout_text("CHARGE!", Style.GOLD)
	## the rule under the bar is the charge's now (it read the volleys' through the charge)
	_score.text = "One throw settles it: each side's men and twice its die%s. The higher takes the field." % (", the walls a pip more" if int(ch.get("fort", 0)) > 0 else "")
	_score.tooltip_text = "A charge: men + %d × the die each side; the winner loses half as many men as the loser had. An even throw is thrown again." % int(ch.get("pip", 2))
	match _field.charge(0):
		"horse":
			Audio.sfx("horse_trample", -4.0, 0.08)
			Audio.sfx("hurrah", -6.0)
		_:
			Audio.sfx("hurrah", -4.0)
	feel.anticipate(s)
	if session.is_human(_a_pid):
		if _advisor.visible and Lines.has("advisor", "charge"):
			_advisor.react("happy", "charge", RUN_IN)
	elif Lines.has(_who(_a_pid), "charge"):
		_face_a.react("win", "charge", RUN_IN)
	var co: float = Combat.charge_rate(a, d, int(ch.get("fort", 0)))
	_bar_odds(co, _a_pid, _b_pid, "Charge! %s %d%% to take %s" % [session.name_of(_a_pid) + ":", OddsSaid.pct(co), session.hex_name(str(_beats[_bi].get("resolves", "")))], "One throw: men + twice the die" + (", the walls a pip more" if int(ch.get("fort", 0)) > 0 else ""))
	get_tree().create_timer(RUN_IN).timeout.connect(func(): _charge_throw(ch, s))


func _charge_throw(ch: Dictionary, s: float) -> void:
	if not visible or _state != "wait":
		return
	_clear_dice()
	if int(ch.get("rethrown", 0)) > 0:
		_tray_note("AN EVEN THROW IS THROWN AGAIN")
	var a: int = int(ch.get("a", 0))
	var d: int = int(ch.get("d", 0))
	var specs: Array = [
		{"value": int(ch.get("da", 1)), "n": a, "tint": Style.seat_color(_a_pid), "to": Vector2(-0.72, -0.35), "from": Vector3(-11.0, 2.8, -0.2), "delay": 0.0},
		{"value": int(ch.get("db", 1)), "n": d, "tint": Style.seat_color(_b_pid), "to": Vector2(0.72, -0.35), "from": Vector3(11.0, 2.8, -0.2), "delay": 0.03}]
	Audio.sfx("dice_shake", -4.0)
	var dur: float = _tray.throw(specs)
	get_tree().create_timer(dur + 0.05).timeout.connect(func(): _charge_land(ch, s))


func _charge_land(ch: Dictionary, s: float) -> void:
	if not visible or _state != "wait":
		return
	var a: int = int(ch.get("a", 0))
	var d: int = int(ch.get("d", 0))
	var pip: int = int(ch.get("pip", 2))
	var fort: int = int(ch.get("fort", 0))
	var da: int = int(ch.get("da", 1))
	var db: int = int(ch.get("db", 1))
	var w: String = str(ch.get("w", "a"))
	var sl: float = float(a + pip * da)
	var sr: float = float(d + pip * (db + fort))
	var tl: String = "%d + %d×%d = %d" % [a, pip, da, int(sl)]
	var tr: String = ("%d + %d×(%d + %d) = %d" % [d, pip, db, fort, int(sr)]) if fort > 0 else ("%d + %d×%d = %d" % [d, pip, db, int(sr)])
	_plaque(0, sl, sr, tl, tr, w, _a_pid, _b_pid)
	_tray.mark(0, "win" if w == "a" else "lose")
	_tray.mark(1, "win" if w == "b" else "lose")
	var left: int = int(ch.get("left", 1))
	_a_left = left if w == "a" else 0
	_b_left = 0 if w == "a" else left
	_left = [_a_left, _b_left]
	_float_at(1 if w == "a" else 0, "−%d" % (d if w == "a" else a), Style.CRIMSON.lightened(0.35), 1.0)
	var lost_w: int = (a if w == "a" else d) - left
	if lost_w > 0:
		_float_at(0 if w == "a" else 1, "−%d" % lost_w, Style.CRIMSON.lightened(0.35), s)
	_field.volley(0 if w == "a" else 1, 1 if w == "a" else 0)
	Audio.sfx("melee_steel", -3.0, 0.05)
	feel.volley(a + d)
	feel.impact(s, true)
	get_tree().create_timer(0.35).timeout.connect(func():
		_field.set_count(0, _a_left)
		_field.set_count(1, _b_left))
	_update_counts()
	feel.pop(_count_b if w == "a" else _count_a, 1.0)
	_feel_wavers()
	get_tree().create_timer(1.1).timeout.connect(func(): _finish_engagement())


func _together(calls: Array) -> Array:
	## v2.4: a commander's fronts that fall back at the same call go as one retreat, told once
	## ("both columns fall back"), not as one column after another
	if not _melee:
		return calls
	var out: Array = []
	var at_k := {}
	for c in calls:
		var fi: int = int(c.get("front", -1))
		if str(c.get("call", "")) != Combat.CALL_FALL_BACK or fi < 0 or fi >= _fronts.size():
			out.append(c)
			continue
		var k: String = "%s|%d" % [_front_pid(fi), int(c.get("at", -1))]
		if at_k.has(k):
			((out[int(at_k[k])] as Dictionary)["together"] as Array).append(fi)
			continue
		var g: Dictionary = (c as Dictionary).duplicate()
		g["together"] = [fi]
		at_k[k] = out.size()
		out.append(g)
	return out


func _retreat_line(pid: String, going: Array, to: String) -> String:
	## v2.4: the line for a retreat. In a melee, which of a commander's columns fell back and which
	## fight on (the owner, 10-21: one column fell back, the count stayed, and the fight went on as if
	## nothing had happened; the next retreat took "the full army")
	var nm: String = session.name_of(pid)
	var plain: String = "%s the retreat to %s" % [Style.says(nm, "sounds"), session.hex_name(to)]
	if not _melee or _fronts_of(pid) < 2:
		return plain
	var staying: Array = []
	var gone_before := false
	for i in _fronts.size():
		if _front_pid(i) != pid or going.has(i):
			continue
		if _fled(i):
			gone_before = true
		elif int(_left[i]) > 0:
			staying.append(i)
	var whence: Callable = func(ids: Array) -> String:
		return " and ".join(ids.map(func(i): return session.hex_name(_front_from(int(i)))))
	if going.size() >= 2 and staying.is_empty():
		return "%s the retreat: %s fall back" % [Style.says(nm, "sounds"), "both columns" if going.size() == 2 else "all %d columns" % going.size()]
	## kept short, clear of the faces' words beside it: a lone commander's column is "the column" (his
	## face and his count are right there), yours is yours, and among several commanders each says whose
	var whose: String = Style.owns(nm, true) if session.is_human(pid) or not _one_commander() else "The"
	var col: String = ("%s column from %s falls back" if going.size() == 1 else "%s columns from %s fall back") % [whose, whence.call(going)]
	if going.size() == 1 and to != "" and to != _front_from(int(going[0])):
		col += " to %s" % session.hex_name(to) ## not home: its own land is lost
	if not staying.is_empty():
		return "%s — the %s from %s %s on" % [col, "column" if staying.size() == 1 else "columns", whence.call(staying), "fights" if staying.size() == 1 else "fight"]
	if gone_before:
		return "%s too: the attack is called off" % col
	return plain


func _front_from(i: int) -> String:
	## the land a front marched from (its first, for a column from several)
	var ids: Array = _fronts[i].get("fromIds", [])
	return str(ids[0]) if not ids.is_empty() else str(_fronts[i].get("from", ""))


func _owed_by(by: String) -> Dictionary:
	## v2.2: whom a commander's Fortune call in this battle owes, from the event (a call answered live
	## is shown from the ask before the event has it: the session's re-resolve has put it there since).
	## A commander calls on Fortune once a battle at most, so his call is the one.
	var e: Dictionary = _event()
	var calls: Array = (e.get("calls", []) as Array) + (e.get("defCalls", []) as Array)
	for f in e.get("fronts", []):
		calls.append_array((f as Dictionary).get("calls", []))
	for c in calls:
		if str(c.get("call", "")) == Combat.CALL_FORTUNE and str(c.get("by", "")) == by:
			return c.get("owed", {})
	return {}


func _show_call(c: Dictionary) -> void:
	var call: String = str(c.get("call", ""))
	var fi: int = int(c.get("front", 0))
	var army: int = fi if _melee else 0
	var pid: String = str(_fronts[fi]["attackerId"]) if _melee else _a_pid
	var who: String = _who(pid)
	var face: Control = _face_of_front(fi)
	match call:
		Combat.CALL_FORTUNE:
			## v1.8: that exchange never happened: the fallen stand, the dice fly again
			var by: String = str(c.get("by", pid))
			_f_spent[by] = int(_f_spent.get(by, 0)) + 1
			_f_used[by] = true
			_low = _low_was.duplicate() ## v2.11 ("It stood at 15% at its worst", of the exchange that never happened)
			if _melee and c.has("fronts"):
				## v1.10: in a melee every front stands where it stood, and the defenders too
				var fr: Array = c["fronts"]
				for i in mini(fr.size(), _fronts.size()):
					_left[i] = int(fr[i])
					_field.set_count(i, int(fr[i]), true)
				_left[_def()] = int(c.get("d", _left[_def()]))
				_field.set_count(_def(), int(_left[_def()]), true)
				_a_left = int(_left[_lead_front()])
				_b_left = int(_left[_def()])
			else:
				_a_left = int(c.get("a", _a_left))
				_b_left = int(c.get("d", _b_left))
				_left[0] = _a_left
				_left[_def()] = _b_left
				_field.set_count(0, _a_left, true)
				_field.set_count(_def(), _b_left, true)
			## v2.9.1 (round 8, F9: after "Fortune! Thrown again" the old dice and "33 beats 22" stayed on the rail, and
			## "Decided." stayed up while the battle went on): the exchange that never happened leaves the table, and
			## the battle is open again under the bar
			_clear_dice()
			if _score.text.begins_with("Decided"):
				_score.text = plain_rule(_melee, _scramble, _volley_mode, _fort_bonus() > 0 and Combat.line > 0)
			_update_fortune()
			_update_counts()
			_update_odds()
			_shout_text("✦ FORTUNE!  THROWN AGAIN", Style.GOLD.lightened(0.25))
			_sub.text = "%s on Fortune: that exchange never happened" % Style.says(session.name_of(by), "calls")
			## v2.2 (rules 22): the exchange it threw away had gone someone's way: Fortune owes them
			var owed: Dictionary = c["owed"] if c.has("owed") else _owed_by(by) ## this call's own (RV-005 F4), never the battle's sum
			var owed_to: Array = []
			for op in owed.keys():
				if str(op) != by and int(owed[op]) > 0:
					owed_to.append(session.name_of(str(op)))
			if not owed_to.is_empty():
				_sub.text = _owed_said(_sub.text, owed_to)
			_fit_sub()
			Audio.sfx("fortune" if Audio.has_sfx("fortune") else "war_chest", -3.0)
			get_tree().create_timer(0.4).timeout.connect(func(): Audio.sfx("dice_shake", -2.0))
			var bw: String = _who(by)
			var bface: Control = _face_b if by == _b_pid else (_face_of_front(int(c.get("front", 0))) if _melee and int(c.get("front", 0)) >= 0 else _face_a)
			if Lines.has(bw, "fortune"):
				bface.react("happy", "fortune", 2.4)
			elif _advisor.visible and session.is_human(by):
				bface.react("happy")
				_advisor.react("happy", "fortune_us", 2.4)
			if _advisor.visible and not session.is_human(by) and (session.is_human(_a_pid) or session.is_human(_b_pid)):
				get_tree().create_timer(2.2).timeout.connect(func():
					if visible:
						_advisor.react("alarm", "fortune_them", 2.4))
		Combat.CALL_RESERVES:
			var n: int = int(c.get("n", 0))
			_left[army] = int(_left[army]) + n
			_a_left = _attackers_up() if _melee else int(_left[0])
			_update_counts()
			_update_odds() ## (v2.11, round ten: 8 against 4 under "50%" until the next dice fell)
			_field.set_count(army, int(_left[army]))
			_shout_text("RESERVES!  +%d" % n, Style.GOLD)
			_sub.text = "%s in the reserves from home" % Style.says(session.name_of(pid), "throws")
			_fit_sub()
			Audio.sfx("reserves", -2.0)
			get_tree().create_timer(0.5).timeout.connect(func(): Audio.sfx("hurrah", -4.0))
			if Lines.has(who, "reserves"):
				face.react("happy", "reserves", 2.4)
			elif _advisor.visible and session.is_human(pid):
				face.react("happy")
				_advisor.react("happy", "reserves", 2.4)
		Combat.CALL_FALL_BACK:
			var going: Array = c.get("together", [fi]) if _melee else [0]
			_shout_text("FALL BACK!", Style.PARCH)
			_sub.text = _retreat_line(pid, going, str(c.get("to", "")))
			_fit_sub()
			Audio.sfx("retreat", -2.0)
			for g in going:
				_field.retreat(int(g))
				_seen_calls["fell|%d" % int(g)] = true
			if _melee:
				## v2.4: that column has left the fight: its men come off the count and the odds
				_a_left = _attackers_up()
				_update_counts()
				_update_odds()
			if Lines.has(who, "retreat"):
				face.react("lose", "retreat", 2.6)
			elif _advisor.visible and session.is_human(pid):
				face.react("lose")
				_advisor.react("alarm", "retreat", 2.6)


func fortune_held(pid: String) -> int:
	## the favours this commander holds as the fight on screen stands
	if session == null or not session.map.fortune or pid == "" or pid == "neutral":
		return 0
	var w: RefCounted = view if view != null and view.players.has(pid) else session.pre_world
	if w == null or not w.players.has(pid):
		return 0
	return maxi(0, int(w.players[pid].fortune) - int(_f_spent.get(pid, 0)))


func _update_fortune() -> void:
	## v1.9: each commander's favours under their dice. An assault (and from v1.10 a melee) can
	## be thrown again, once a battle for each commander, while both sides still stand. In a
	## clash or a free-for-all nobody makes calls: the stars show, dimmed, and say so.
	var on: bool = session != null and session.map.fortune and _volley_mode
	var kind: String = _event_kind()
	var callable_kind: bool = kind == Types.EVENT_INVASION or (_melee and session != null and session.map.rules >= 19)
	var why := ""
	if not callable_kind:
		why = "no calls in a free-for-all" if _scramble else ("no calls in a clash" if kind == "Clash" else ("no calls in a melee (before v1.10)" if _melee else "no calls here"))
	var a_pid: String = _melee_lead_pid() if (_melee or _scramble) else _a_pid
	var sides := [[_fort_a, _fort_cap_a, a_pid], [_fort_b, _fort_cap_b, _b_pid]]
	for sd in sides:
		var fp: Control = sd[0]
		var cap: Label = sd[1]
		var pid: String = sd[2]
		if not on or pid == "neutral" or pid == "":
			fp.visible = false
			cap.text = ""
			continue
		var n: int = fortune_held(pid)
		var used: bool = bool(_f_used.get(pid, false))
		var live: bool = _a_left > 0 and _b_left > 0 and _state != "done"
		fp.visible = true
		var mine: bool = session.is_human(pid)
		if not callable_kind:
			fp.set_state(n, 0.0, false, true)
			cap.text = why if n > 0 else ""
			fp.tooltip_text = "Fortune ✦ %d. Nobody makes calls in this kind of fight, so it can't be thrown again; the dice's swing here still counts toward the next favour." % n
			continue
		fp.set_state(n, 0.0, n > 0 and not used and live, used)
		if used:
			cap.text = "called on Fortune"
		elif n > 0:
			cap.text = (FORTUNE_CAP if mine else "may call on Fortune") if live else "" ## v2.8.4 (J11): when, not what
		else:
			cap.text = "no favours" if mine else ""
		fp.tooltip_text = "Fortune ✦ %d: after an exchange that goes badly for %s (it ends the battle, or costs two more men than it costs the foe), %s can have it thrown again, once a battle." % [n, "you" if Style.who(session.name_of(pid)) == "you" else "them", Style.who(session.name_of(pid))]
		if mine:
			fp.tooltip_text += FORTUNE_HOW


var _shout_tw: Tween


func _shout_text(t: String, col: Color) -> void:
	if _shout_tw != null and _shout_tw.is_valid():
		_shout_tw.kill()
	_shout.text = t
	_shout.add_theme_color_override("font_color", col)
	_shout.pivot_offset = _shout.size * 0.5
	_shout.scale = Vector2(1.4, 1.4)
	_shout.modulate.a = 1.0
	_shout_tw = create_tween()
	_shout_tw.tween_property(_shout, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK)
	_shout_tw.tween_interval(0.9)
	_shout_tw.tween_property(_shout, "modulate:a", 0.0, 0.4)


func _finish_engagement() -> void:
	if _bi < 0 or _bi >= _beats.size():
		return
	if _state == "done":
		return
	_done_t = 0.0
	_quiet_t = 0.0
	_verdict_at = -1.0
	var b: Dictionary = _beats[_bi]
	var e: Dictionary = b["event"]
	var kind: String = str(e["kind"])
	var land: String = str(b.get("resolves", ""))
	if _melee:
		_finish_melee(e, land)
		return
	if _scramble:
		_finish_scramble(e, land)
		return
	var a_won: bool = bool(b["a_won"])
	var fell: bool = bool(e.get("fellBack", false))
	var winner: String = _a_pid if a_won else _b_pid
	var loser: String = _b_pid if a_won else _a_pid
	## make the board agree exactly with the log before the verdict
	if fell:
		_a_left = int(e.get("attackerLeft", 0))
		_b_left = int(b["left"])
		_field.set_count(1, _b_left)
	else:
		_a_left = int(b["left"]) if a_won else 0
		_b_left = 0 if a_won else int(b["left"])
		_field.set_count(0, _a_left)
		_field.set_count(1, _b_left)
	_left = [_a_left, _b_left]
	_last_stand = true ## the verdict has its own word
	_update_counts()
	if fell:
		_result.text = BattleClose.fell_back_said(session, _a_pid, _b_pid, land, str(e.get("refuge", "")), _a_left).to_upper()
		Audio.sfx("hold")
		if session.is_human(_b_pid) and not session.is_human(_a_pid):
			## v2.10 (player D: "My capital held the decisive assault, but the banner read QUILL FALLS BACK"): the land that
			## held is a cheer from the defender's side
			_shout_text("%s HOLDS!" % session.hex_name(land).to_upper(), Style.GOLD)
			_advisor_verdict(false, true, int(b["a_size"]), int(b["b_size"]), int(b["left"]), 0.4)
	elif kind == "Invasion":
		_result.text = ("%s %s" % [Style.says(session.name_of(winner), "takes"), session.hex_name(land)]).to_upper() if a_won else ("%s %s" % [Style.says(session.name_of(winner) if winner != "neutral" else "The garrison", "holds"), session.hex_name(land)]).to_upper()
		Audio.sfx("capture" if a_won else "hold")
		## v2.10: a capital taken is said as one, here where it was won (crown_moments.gd)
		crown_home = CrownMoments.capital_of(view, land) if a_won else ""
		if crown_home != "":
			_result.text = CrownMoments.verdict(session, winner, land, crown_home, str(view.get_territory(land).owner)).to_upper()
		## v1.9: a capital taken burns behind its fallen defenders
		if a_won and session.map.capitals and view != null and view.players.has(_b_pid) and str(view.players[_b_pid].capital) == land:
			_field.burst("capital_fire", Vector2(_field.size.x * 0.78, _field.size.y * 0.72), _field.size.y * 0.95, true, 0.2, 6.0)
			feel.sting(land) ## v2.8: and its sting
	else:
		_result.text = ("%s the field" % Style.says(session.name_of(winner), "wins")).to_upper()
		Audio.sfx("clash")
	_say_verdict(_result.text, Style.seat_color(winner).lightened(0.5))
	## the bar ends where the fight did
	var wn: String = session.name_of(winner) if winner != "neutral" else "The garrison"
	var verdict: String = "%s back" % Style.says(session.name_of(_a_pid), "falls") if fell else (("%s %s" % [Style.says(wn, "takes" if a_won else "holds"), session.hex_name(land)]) if kind == "Invasion" else "%s the field" % Style.says(wn, "wins"))
	## v1.13: the moments, played harder, whoever fights: a win against the odds, or the last man
	## standing (the advisor still has his word when it's ours)
	## (v2.9.4: which moment it is, and its words, peeled into battle_close.gd, with the brink: favoured, nearly lost, won)
	var closing := "Decided."
	var brink := false
	if not fell:
		var inv: bool = kind == "Invasion"
		var mo: Dictionary = BattleClose.moment(inv, int(b["a_size"]), int(b["b_size"]), a_won, _fort_bonus() if inv else 0, int(b["left"]), float(_low[0 if a_won else 1]))
		closing = str(mo["closing"])
		brink = str(mo["kind"]) == "brink"
		closing_kind = str(mo["kind"])
		if str(mo["shout"]) != "":
			## (v2.10, player D: Oren's win from 6% shouted in gold while their six men fell: a rival's moment over ours is
			## said in our loss's colour)
			_shout_text(str(mo["shout"]), BattleClose.shout_color(mo["color"], session.is_human(winner), session.is_human(loser)))
			Audio.sfx(str(mo["sfx"]), float(mo["db"]))
		if str(mo["kind"]) == "" and crown_home != "" and kind == "Invasion":
			_shout_text(CrownMoments.shout(session, crown_home, winner), Style.GOLD) ## v2.10: the crown's own word
	_bar_odds(1.0 if a_won and not fell else 0.0, _a_pid, _b_pid, verdict, closing)
	_field.cheer(0 if a_won else 1)
	## the colours go up on the winner's side of the table; the loser's piece goes over
	if DiceStage.has_pieces() and not fell:
		_tray.set_piece(0 if a_won else 1, "flag", Style.seat_color(winner))
		_tray.topple(1 if a_won else 0)
	_pieces_final = true
	var cheering: int = _a_left if a_won else _b_left
	## v2.8: the end heard from his side: his men cheer, or they groan and the enemy's cheer carries from across the field
	var att_h: bool = session.is_human(_a_pid)
	var def_h: bool = session.is_human(_b_pid)
	var heard: String = "" if fell else FeelRules.heard((a_won and att_h) or (not a_won and def_h), (a_won and def_h) or (not a_won and att_h))
	if not fell:
		var far: float = -16.0 if heard == "groan" and Audio.has_sfx("groan") else -6.0
		get_tree().create_timer(0.35).timeout.connect(func(): Audio.cheer(cheering, far))
	feel.aftermath(FeelRules.stakes(int(b["a_size"]), int(b["b_size"]), true, _capital_here), heard)
	## reactions: winner exults, loser curses; AI commanders speak one line
	var face_w: Control = _face_a if a_won else _face_b
	var face_l: Control = _face_b if a_won else _face_a
	var ww: String = _who(winner)
	var lw: String = _who(loser)
	var spoke := false
	var secs := 0.0
	if Lines.has(ww, "win"):
		secs = face_w.react("win", "win", 2.6)
		spoke = true
	else:
		face_w.react("win")
	if fell:
		pass ## the attacker already had their say when they called the retreat
	elif Lines.has(lw, "lose") and not spoke:
		secs = face_l.react("lose", "lose", 2.6)
	else:
		face_l.react("lose")
		if Lines.has(lw, "lose"):
			face_l.say_text(Lines.text(lw, "lose"), 2.6)
	if not fell:
		_advisor_verdict(a_won, kind == "Invasion", int(b["a_size"]), int(b["b_size"]), int(b["left"]), secs, brink)
	_state = "done"
	_update_fortune()
	_auto_t = 2.6
	_dial.set_label("NEXT" if _bi < _beats.size() - 1 else "DONE", "")


func _advisor_verdict(a_won: bool, invasion: bool, a0: int, d0: int, left: int, after: float, brink: bool = false) -> void:
	## v1.8: the chief of staff has a word when a battle of ours ends — and a louder one when
	## the dice made a mockery of the odds. Waits for the commander's line to finish.
	if not _advisor.visible:
		return
	var att_h: bool = session.is_human(_a_pid)
	var def_h: bool = session.is_human(_b_pid)
	if att_h == def_h:
		return
	var won: bool = a_won if att_h else not a_won
	var p0: float = Combat.capture_rate(a0, d0, Combat.MODE_VOLLEYS, _fort_bonus()) if invasion else Combat.volley_capture_rate(a0, d0, true)
	var p_ours: float = p0 if att_h else 1.0 - p0
	var key := ""
	var mood := "happy"
	if won and p_ours < 0.3:
		key = "upset_win"
	elif not won and p_ours > 0.75:
		key = "upset_loss"
		mood = "alarm"
	elif won and left == 1: ## (v2.11: a fight won back from the brink with four men isn't "One man left, and the land is ours")
		key = "close_win" if att_h else "close_hold"
	elif won and invasion:
		key = "capture" if att_h else "hold"
	elif not won and def_h and invasion:
		key = "lost_land"
		mood = "alarm"
	if key == "" or not Lines.has("advisor", key):
		return
	## the everyday verdicts not every time, or he would never stop talking; the upsets and the
	## last man standing always (v1.13)
	if not key.begins_with("upset") and not key.begins_with("close") and randf() > 0.6:
		return
	_verdict_at = maxf(0.6, after + 0.2) ## v2.4: the battle waits for it before moving on
	get_tree().create_timer(_verdict_at).timeout.connect(func():
		if visible:
			_advisor.react(mood, key, 3.0))


func _roll_remark() -> void:
	## v1.8: a crushing exchange draws a remark (not on the first, which the call reads)
	if _rolled_line or not _advisor.visible or _melee or _scramble or not _volley_mode:
		return
	var att_h: bool = session.is_human(_a_pid)
	var def_h: bool = session.is_human(_b_pid)
	if att_h == def_h or (att_h and _exchange <= 1):
		return
	var lost_a: int = int(_ex_start[0]) - _a_left
	var lost_d: int = int(_ex_start[1]) - _b_left
	var ours_lost: int = lost_a if att_h else lost_d
	var theirs_lost: int = lost_d if att_h else lost_a
	var key := ""
	if theirs_lost >= 3 and ours_lost == 0:
		key = "good_roll"
	elif ours_lost >= 3 and theirs_lost == 0:
		key = "bad_roll"
	if key == "" or randf() > 0.5:
		return
	_rolled_line = true
	_advisor.react("happy" if key == "good_roll" else "alarm", key, 2.0)


func _finish_melee(e: Dictionary, land: String) -> void:
	var held: bool = int(e.get("defenderLeft", 0)) > 0
	for i in _fronts.size():
		_left[i] = int(_fronts[i].get("left", 0))
		if bool(_fronts[i].get("fellBack", false)):
			_seen_calls["fell|%d" % i] = true ## v2.4: counted as gone home, not as fighting
		else:
			_field.set_count(i, int(_left[i]))
	_left[_def()] = int(e.get("defenderLeft", 0))
	_field.set_count(_def(), int(_left[_def()]))
	_a_left = _attackers_up()
	_b_left = int(_left[_def()])
	_update_counts()
	var home: Array = []
	var saved := 0
	if held and _one_commander():
		## v2.4: his whole attack fell back (every column that didn't fall fell back): said as one retreat
		for i in _fronts.size():
			if bool(_fronts[i].get("fellBack", false)):
				var to: String = session.hex_name(str(_fronts[i].get("refuge", "")))
				if not home.has(to):
					home.append(to)
				saved += int(_fronts[i].get("left", 0))
			elif int(_fronts[i].get("left", 0)) > 0:
				home = []
				break
	if held:
		if home.size() == 1:
			_result.text = ("%s back to %s — %d saved" % [Style.says(session.name_of(_front_pid(0)), "falls"), home[0], saved]).to_upper()
		elif not home.is_empty():
			_result.text = ("%s back — %d saved" % [Style.says(session.name_of(_front_pid(0)), "falls"), saved]).to_upper() ## each column to its own land
		else:
			_result.text = ("%s %s against all comers" % [Style.says(session.name_of(_b_pid) if _b_pid != "neutral" else "The garrison", "holds"), session.hex_name(land)]).to_upper()
		_say_verdict(_result.text, Style.seat_color(_b_pid).lightened(0.5))
		Audio.sfx("hold")
		_field.cheer(_def())
		if Lines.has(_who(_b_pid), "win"):
			_face_b.react("win", "win", 2.6)
		else:
			_face_b.react("win")
		_face_a.react("lose")
	else:
		var standing: Array = []
		for i in _fronts.size():
			if int(_left[i]) > 0 and not bool(_fronts[i].get("fellBack", false)):
				standing.append(i)
				_field.cheer(i)
		_result.text = ("THE DEFENDERS OF %s ARE OVERRUN" % session.hex_name(land)).to_upper() + ("" if commanders_of(standing).size() < 2 else " — NOW FOR THE SPOILS")
		_say_verdict(_result.text, Style.GOLD)
		Audio.sfx("capture")
		if Lines.has(_who(_melee_lead_pid()), "win"):
			_face_a.react("win", "win", 2.6)
		else:
			_face_a.react("win")
		_face_b.react("lose")
	var cheering := 0
	var men := 0 ## v2.8: the men the storm began with, for its stakes
	var front_h := false ## a player's front in the storm
	var won_h := false ## a player's front still standing at the end
	if held:
		cheering = int(_left[_def()])
	else:
		for i in _fronts.size():
			if not bool(_fronts[i].get("fellBack", false)):
				cheering += maxi(0, int(_left[i]))
	for i in _fronts.size():
		men += int(_fronts[i].get("size", 0))
		if session.is_human(_front_pid(i)):
			front_h = true
			if not held and int(_left[i]) > 0 and not bool(_fronts[i].get("fellBack", false)):
				won_h = true
	var def_h: bool = session.is_human(_b_pid)
	var heard: String = FeelRules.heard((held and def_h) or won_h, (held and front_h) or (not held and def_h))
	var far: float = -16.0 if heard == "groan" and Audio.has_sfx("groan") else -6.0
	get_tree().create_timer(0.35).timeout.connect(func(): Audio.cheer(cheering, far))
	if not held and _capital_here:
		feel.sting(land) ## v2.8: a capital stormed
	feel.aftermath(FeelRules.stakes(men, int(e.get("defenderSize", 0)), true, _capital_here), heard)
	if DiceStage.has_pieces():
		_tray.set_piece(1 if held else 0, "flag", Style.seat_color(_b_pid if held else _melee_lead_pid()))
		_tray.topple(0 if held else 1)
	_pieces_final = true
	_state = "done"
	_update_fortune()
	_auto_t = 2.6
	_dial.set_label("NEXT" if _bi < _beats.size() - 1 else "DONE", "")


func commanders_of(fronts: Array) -> Dictionary:
	## v2.11 ("NOW FOR THE SPOILS" over two columns of one man's): the commanders behind these fronts
	var out := {}
	for i in fronts:
		out[_front_pid(int(i))] = true
	return out


func _finish_scramble(e: Dictionary, land: String) -> void:
	for i in _fronts.size():
		_left[i] = int(_fronts[i].get("left", 0))
		_field.set_count(i, int(_left[i]))
	var win: String = str(e.get("winnerId", ""))
	var wi := 0
	for i in _fronts.size():
		if _front_pid(i) == win:
			wi = i
	_a_left = int(_left[0])
	_b_left = int(_left[_b_front()])
	_update_counts()
	_update_odds()
	_result.text = ("%s %s — last army standing" % [Style.says(session.name_of(win), "takes"), session.hex_name(land)]).to_upper()
	_say_verdict(_result.text, Style.seat_color(win).lightened(0.5))
	Audio.sfx("capture")
	_field.cheer(wi)
	var face: Control = _face_of_front(wi)
	if Lines.has(_who(win), "win"):
		face.react("win", "win", 2.6)
	else:
		face.react("win")
	for i in _fronts.size():
		if i != wi:
			_face_of_front(i).react("lose")
	var cheering: int = int(_left[wi])
	## v2.8: the end heard from his side (his army took it, or another did)
	var men := 0
	var lost_h := false
	for i in _fronts.size():
		men += int(_fronts[i].get("size", 0))
		if i != wi and session.is_human(_front_pid(i)):
			lost_h = true
	var heard: String = FeelRules.heard(session.is_human(win), lost_h)
	var far: float = -16.0 if heard == "groan" and Audio.has_sfx("groan") else -6.0
	get_tree().create_timer(0.35).timeout.connect(func(): Audio.cheer(cheering, far))
	feel.aftermath(FeelRules.stakes(int(_fronts[wi].get("size", 0)), men - int(_fronts[wi].get("size", 0)), true, _capital_here), heard)
	if DiceStage.has_pieces():
		var left_side: bool = wi == _lead_front() or (wi != _b_front() and win == _melee_lead_pid())
		_tray.set_piece(0 if left_side else 1, "flag", Style.seat_color(win))
		_tray.topple(1 if left_side else 0)
	_pieces_final = true
	_state = "done"
	_update_fortune()
	_auto_t = 2.6
	_dial.set_label("NEXT" if _bi < _beats.size() - 1 else "DONE", "")


class _OddsBar extends Control:
	## a tug of war in the two commanders' colours, the chance in words above it and the
	## reason (the edge in men, and what it is worth in pips) below
	const Style := preload("res://game/core/style.gd")
	var p := -1.0
	var shown := -1.0
	var a_pid := ""
	var b_pid := ""
	var head := ""
	var edge := ""

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	var multi: Array = [] ## v1.10: a free-for-all's shares [{pid, p}]

	func show_multi(parts: Array, h: String, e: String) -> void:
		multi = parts
		p = -2.0
		head = h
		edge = e
		queue_redraw()

	func show_odds(np: float, a: String, b: String, h: String, e: String) -> void:
		multi = []
		p = np
		a_pid = a
		b_pid = b
		head = h
		edge = e
		if shown < 0.0:
			shown = np
		queue_redraw()

	func _process(delta: float) -> void:
		if p >= 0.0 and absf(shown - p) > 0.002:
			shown = move_toward(shown, p, delta * 0.8)
			queue_redraw()

	func _draw() -> void:
		if head == "" and edge == "":
			return
		var f := Style.font("bold")
		var fi := Style.font("italic")
		var w: float = size.x
		var hw: float = f.get_string_size(head, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		draw_string_outline(f, Vector2((w - hw) * 0.5, 16), head, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, 6, Color(0, 0, 0, 0.85))
		draw_string(f, Vector2((w - hw) * 0.5, 16), head, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Style.CREAM)
		if not multi.is_empty():
			var rm := Rect2(Vector2(40, 23), Vector2(w - 80, 12))
			draw_rect(rm.grow(2.0), Color(0, 0, 0, 0.7))
			var x0: float = rm.position.x
			for k in multi.size():
				var seg: float = rm.size.x * clampf(float(multi[k]["p"]), 0.0, 1.0)
				draw_rect(Rect2(Vector2(x0, rm.position.y), Vector2(seg, rm.size.y)), Style.seat_color(str(multi[k]["pid"])).lightened(0.1))
				x0 += seg
				if k < multi.size() - 1:
					draw_rect(Rect2(Vector2(x0 - 1.5, rm.position.y - 3), Vector2(3, rm.size.y + 6)), Style.GOLD)
		if p >= 0.0:
			var r := Rect2(Vector2(40, 23), Vector2(w - 80, 12))
			draw_rect(r.grow(2.0), Color(0, 0, 0, 0.7))
			var split: float = r.size.x * clampf(shown, 0.0, 1.0)
			draw_rect(Rect2(r.position, Vector2(split, r.size.y)), Style.seat_color(a_pid).lightened(0.1))
			draw_rect(Rect2(r.position + Vector2(split, 0), Vector2(r.size.x - split, r.size.y)), Style.seat_color(b_pid).lightened(0.1) if b_pid != "neutral" else Color(0.55, 0.53, 0.5))
			draw_rect(Rect2(r.position + Vector2(split - 2.0, -4), Vector2(4, r.size.y + 8)), Style.GOLD)
		## v2.7: only a storm's reason is drawn here now, at 17 (15 px on the laptop; it was 14)
		var ew: float = fi.get_string_size(edge, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
		var ey: float = 54.0 if (p >= 0.0 or not multi.is_empty()) else 36.0
		draw_string_outline(fi, Vector2((w - ew) * 0.5, ey), edge, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, 5, Color(0, 0, 0, 0.85))
		draw_string(fi, Vector2((w - ew) * 0.5, ey), edge, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Style.PARCH)
