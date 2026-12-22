## The phase's banner across the map ("REINFORCEMENT PHASE", "THE ASSAULTS", a claim revealed), peeled out of
## game_screen.gd in v2.8.7 (round 7, M3: "REINFORCEMENT PHASE" sat across the Heartlands for several seconds on a slow
## machine). Its hold was a tween's, counted in the game's time, which runs slow where frames are slow: it now goes up
## and away at HOLD_MS of the wall clock, or at the first click or key (game_screen.gd `_input`), whichever comes
## first, and is off the screen GONE_MS after that on any machine. It never takes a click or a hover.
## game_screen.gd keeps `_banner_node` (the probes read it) and asks this file to build, send away and time it.
extends RefCounted

const Style := preload("res://game/core/style.gd")

const HOLD_MS := 2000
const GONE_MS := 400


static func make(title: String, sub: String, top: float) -> Control:
	## v1.5: every phase opens with a banner across the map, so it is always clear when a new phase begins
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	root.offset_top = top ## over the heart of the map, clear of the report's caption
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.set_meta("born", Time.get_ticks_msec())
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", Style.flat(Color(0.05, 0.035, 0.03, 0.9), Color(Style.GOLD, 0.85), 2, 6, 22))
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_to_group("headline") ## v2.11 (leader_face.gd)
	root.add_child(pc)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE ## the banner never eats a click meant for the map
	pc.add_child(v)
	var t := Style.label(title, 46, Style.GOLD, "display")
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_constant_override("outline_size", 10)
	t.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	v.add_child(t)
	if sub != "":
		var sl := Style.label(sub, 19, Style.PARCH, "italic")
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(sl)
	return root


static func arrive(root: Control) -> void:
	## (once it is in the tree) it comes in, and on a fast machine fades by itself a little before the clock's call
	var pc: Control = root.get_child(0)
	pc.reset_size()
	pc.position = Vector2(-pc.size.x * 0.5, 0)
	pc.pivot_offset = pc.size * 0.5
	pc.scale = Vector2(1.25, 1.25)
	pc.modulate.a = 0.0
	var tw := pc.create_tween()
	tw.tween_property(pc, "modulate:a", 1.0, 0.18)
	tw.parallel().tween_property(pc, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.6)
	tw.tween_property(pc, "modulate:a", 0.0, 0.5)
	tw.tween_callback(root.queue_free)


static func up(root: Variant) -> bool:
	## (untyped: the banner it asks about may be freed already, and a typed argument refuses a freed object)
	return root != null and is_instance_valid(root) and not (root as Control).has_meta("leaving")


static func leave(root: Variant) -> void:
	## v2.0.2: up and out of the way (it sat over the fights the report was leaning in on)
	if not up(root):
		return
	var r: Control = root
	r.set_meta("leaving", true)
	r.set_meta("left_at", Time.get_ticks_msec())
	if r.get_child_count() == 0:
		r.queue_free()
		return
	var pc: Control = r.get_child(0)
	var tw := r.create_tween()
	tw.tween_property(pc, "modulate:a", 0.0, 0.22)
	tw.parallel().tween_property(pc, "position:y", pc.position.y - 26.0, 0.22).set_ease(Tween.EASE_IN)
	tw.tween_callback(r.queue_free)


static func tick(root: Variant) -> bool:
	## every frame, on the wall clock: sends it away at HOLD_MS, frees it GONE_MS after it left. True once it is freed
	if root == null or not is_instance_valid(root):
		return false
	var r: Control = root
	var now: int = Time.get_ticks_msec()
	if up(r):
		if now - int(r.get_meta("born", now)) >= HOLD_MS:
			leave(r)
	elif now - int(r.get_meta("left_at", now)) >= GONE_MS:
		r.queue_free()
		return true
	return false
