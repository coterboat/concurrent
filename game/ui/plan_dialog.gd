## "Here is what I would do, Commander." The advisor's drafted sheet, in plain words.
extends Control

const Style := preload("res://game/core/style.gd")
const Counsel := preload("res://game/core/counsel.gd")
const LeaderFace := preload("res://game/ui/leader_face.gd")
const PlanPreview := preload("res://game/ui/plan_preview.gd") ## v2.9 (pitch 4): the plan on the map while this is up

var session: Node
var _sheet
var _box: VBoxContainer
const PLAN_H := 420.0 ## the plan's room at most (L6): the longest plans seen run ~360 at 1440×900; past it, it scrolls
const BOTTOM := 180.0 ## the dialog's foot above the screen's (L6): the buttons stand at one height
const SIDE := 16.0 ## v2.9: its edge in from the screen's, on the side away from the plan
var view: Dictionary = {} ## v2.9: PlanPreview.of this plan (the probe reads it)


func _ready() -> void:
	add_to_group("veil") ## v2.8.1 (F13): faces' words stay under it (leader_face.gd veiled)
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.12) ## (v2.9: light, so the plan drawn on the map reads through it)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	dim.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed:
			queue_free())
	add_child(dim)
	## v2.8.6 (round 6, L6): the dialog stands on one line, its foot BOTTOM above the screen's foot, and grows upward
	## with the plan, so its buttons are where they were whatever the plan's length
	var p := PanelContainer.new()
	p.name = "Plan"
	p.add_theme_stylebox_override("panel", Style.flat(Color(0.93, 0.87, 0.74, 0.98), Color(0.36, 0.26, 0.14), 3, 10, 22))
	## v2.9 (pitch 4): at the right-hand side, not across the middle of the map, where the plan is drawn
	p.anchor_left = 1.0
	p.anchor_right = 1.0
	p.anchor_top = 1.0
	p.anchor_bottom = 1.0
	p.offset_left = -SIDE
	p.offset_right = -SIDE
	p.offset_top = -BOTTOM
	p.offset_bottom = -BOTTOM
	p.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(p)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	p.add_child(h)
	var face := LeaderFace.new()
	face.custom_minimum_size = Vector2(96, 96) ## (v2.9: smaller, the dialog at the side)
	face.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	face.bubble_side = "none"
	h.add_child(face)
	face.setup("advisor", "", "Your advisor")
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 8)
	_box.custom_minimum_size = Vector2(470, 0)
	h.add_child(_box)
	_sheet = Counsel.draft(session)
	view = PlanPreview.of(session, _sheet)
	_dock(p)
	_box.add_child(Style.label("Here is what I would do, Commander.", 26, Color(0.25, 0.12, 0.06), "display"))
	## v2.8.6 (round 6, L6): "Use this plan" stood anywhere from y 530 to 643 as the plan ran longer or shorter, and a
	## hand going back to where it was missed it. The dialog's foot stands still (above), and the plan's lines take
	## the room they need up to PLAN_H, scrolling past it
	var room := ScrollContainer.new()
	room.name = "PlanRoom"
	room.custom_minimum_size = Vector2(470, 0)
	room.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_box.add_child(room)
	var lines_box := VBoxContainer.new()
	lines_box.add_theme_constant_override("separation", 8)
	lines_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	room.add_child(lines_box)
	lines_box.minimum_size_changed.connect(func(): room.custom_minimum_size.y = minf(lines_box.get_combined_minimum_size().y, PLAN_H))
	var k := 0
	for line in Counsel.explain(session, _sheet):
		var attack: bool = str(line[0]) == "attack"
		if attack:
			k += 1 ## v2.9: numbered as the map numbers it, its reason under it
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", 10)
		var ic := TextureRect.new()
		ic.texture = Style.icon(str(line[0]))
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.custom_minimum_size = Vector2(28, 28)
		r.add_child(ic)
		var l := Style.label(("%d · %s" % [k, str(line[1])]) if attack else str(line[1]), 18, Color(0.14, 0.09, 0.05))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if attack and k <= (view["notes"] as Array).size():
			var col := VBoxContainer.new()
			col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			col.add_child(l)
			var why := Style.label(str(view["notes"][k - 1]["line"]), 15, Color(0.32, 0.2, 0.1), "italic")
			why.name = "Why%d" % k
			why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			col.add_child(why)
			r.add_child(col)
		else:
			r.add_child(l)
		lines_box.add_child(r)
	var foot := Style.label("Drawn on the map, numbered; a ringed land is one it leaves open. It replaces what you have drafted this round. You can still change anything before sealing." if not (view["arrows"] as Array).is_empty() else "It replaces what you have drafted this round. You can still change anything before sealing.", 15, Color(0.35, 0.25, 0.15), "italic")
	foot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_box.add_child(foot)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.add_child(Style.ink_button("Use this plan", func():
		Counsel.adopt(session, _sheet)
		## v2.8.1 (a first-time player, 9 Dec): it went straight on to the orders here, so the dial under the hand that
		## had just pressed ORDERS a round before said SEAL, and one press sealed attacks never seen. The plan stays on
		## the sheet in the phase it was adopted in; ORDERS goes on to the orders, as it always does
		var gs: Node = get_parent()
		if gs != null and gs.has_method("plan_adopted"):
			gs.plan_adopted()
		Audio.sfx("seal", -6.0)
		queue_free(), 20))
	row.add_child(Style.ink_button("Keep my own", func(): queue_free(), 20))
	_box.add_child(row)
	face.react("happy", "plan", 2.0)
	var gs: Node = get_parent()
	if gs != null and gs.has_method("show_plan"):
		view["clear_of"] = p ## (its notes on the map keep clear of this panel)
		gs.show_plan(view) ## v2.9: drawn on the map while this is up (taken away when it goes: game_screen.gd open_plan)


var docked_left := false ## v2.9: the probe reads which side it took


func _dock(p: Control) -> void:
	## v2.9 (pitch 4): the dialog stands on the side of the screen away from the lands its plan attacks, so the plan
	## drawn on the map is not under it
	var gs: Node = get_parent()
	var board: Control = gs.get("board") if gs != null else null
	var xs := 0.0
	var n := 0
	if board != null:
		for a in view["arrows"]:
			xs += (board.anchor(str(a["to"])) as Vector2).x
			n += 1
	docked_left = n > 0 and xs / float(n) > board.size.x * 0.5
	if docked_left:
		p.anchor_left = 0.0
		p.anchor_right = 0.0
		p.offset_left = SIDE
		p.offset_right = SIDE
		p.grow_horizontal = Control.GROW_DIRECTION_END


func _unhandled_input(e: InputEvent) -> void:
	## v1.14: Esc keeps your own sheet (it used to put the pause menu over the plan)
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		queue_free()
		get_viewport().set_input_as_handled()
