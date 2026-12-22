## probe-secs: 1200
## v2.11, what the first round of fresh players hit, staged from their own kept wars (22 Dec): a Capital war with three
## crowns held (the map, the advisor's words, the roster), a war for points at its last orders (the advisor's plan), the
## odds on the PRESS ON button, and the lost war's ending and its paper. At Large text, as the sharpest of them
## played. Its pictures are the "after" of docs/v210/pictures; run on the tree before, they are the "before" (the facts that
## read what isn't there yet go red, none stops it).
##   SHOT_DIR=/dir ./scripts/shot.sh v211r
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Style := preload("res://game/core/style.gd")
const DOM := "res://wars/20261222T045429-1797916190.json"
const CAP := "res://wars/20261222T045308-1797915774.json"

var p
var main: Control
var gs: Control
var s: Node
var vp: Viewport


func run(probe) -> void:
	p = probe
	vp = p.get_viewport()
	for k in ["music", "sfx", "ambience", "voices"]:
		Settings.data[k] = 0.0
	Settings.data["speed"] = "fast"
	Settings.data["battles"] = "mine"
	Settings.data["roll_yourself"] = true
	Settings.data["dice_help_seen"] = 2
	Settings.data["gazette"] = false
	Settings.data["ui_scale"] = 1.15
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	p.get_window().size = Vector2i(1440, 900)
	Settings.apply()
	await p.secs(1.0)
	await _snap("0_title")
	await _crowns()
	await _last_orders()
	await _call()
	await _ending()
	if s != null:
		s.clear_save()
	p.log("v211r probe done")


func _open(path: String, rounds: int) -> bool:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	for k in ["sheets", "maneuvers", "hashes"]:
		d[k] = (d[k] as Array).slice(0, rounds)
	d["winner"] = ""
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	main.continue_game()
	await p.frames(10)
	s = main.session
	gs = main.current
	var guard := 0
	while not (s.phase == Session.Phase.PLANNING and s.is_human(s.planner) and not bool(gs.cinema.get("_active"))) and guard < 1500:
		guard += 1
		await p.frames(1)
	gs._clear_banner()
	await p.secs(1.0)
	return s.phase == Session.Phase.PLANNING


func _crowns() -> void:
	p.ok(await _open(CAP, 2), "the Capital war stands at round 3's recruits, the claim made")
	p.ok(gs.board.drawn_crowns.size() == 3, "all three crowns stand on the map, the two taken ones too (%s)" % str(gs.board.drawn_crowns.keys()))
	var bar: Control = gs.bar
	var cut: Array = []
	var seen := 0
	for i in 12:
		await p.frames(4)
		seen += 1
		if str(bar._counsel.text).ends_with("…"):
			cut.append(str(bar._counsel.text).right(40))
		if i == 0:
			await _snap("1_crowns_and_counsel")
		bar._step(1)
		if bar._item_i == 0:
			break
	p.ok(cut.is_empty() and seen > 1, "no page of his advice is cut off (%d pages; %s)" % [seen, str(cut)])
	for pid in gs.roster._rows.keys():
		var ui: Dictionary = gs.roster._rows[pid]
		var card: Rect2 = (ui["panel"] as Control).get_global_rect()
		var nm: Rect2 = (ui["name"] as Control).get_global_rect()
		var sb: Rect2 = (ui["sub"] as Control).get_global_rect()
		var above: float = nm.position.y - card.position.y
		var below: float = card.end.y - sb.end.y
		p.ok(absf(above - below) <= 10.0, "the card of %s holds its two lines in its middle (%.0f above, %.0f below)" % [str(pid), above, below])


func _last_orders() -> void:
	p.ok(await _open(DOM, 3), "the war for points stands at its last round, the player a point behind")
	gs.open_plan()
	await p.secs(1.0)
	await _snap("2_the_plan_when_behind")
	var words := ""
	for l in gs.find_children("*", "Label", true, false):
		if (l as Label).is_visible_in_tree():
			words += (l as Label).text + "\n"
	p.ok(not words.contains("Hold this round") and words.contains("holding loses the war"), "his plan doesn't hold the war away, and says why")
	for c in gs.get_children():
		if c.get_script() != null and str(c.get_script().resource_path).ends_with("plan_dialog.gd"):
			c.queue_free()
	await p.frames(4)


func _call() -> void:
	## the battlefield's dial as it stands at a call, with the longest odds it is ever given
	var root := ColorRect.new()
	root.color = Color(0.07, 0.08, 0.11)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.z_index = 100
	root.top_level = true
	gs.add_child(root)
	var i := 0
	for words in ["NEAR CERTAIN 96%", "long shot 13%", "likely 87%"]:
		var d: Control = load("res://game/ui/command_bar.gd")._Dial.new()
		d.size = Vector2(96, 96)
		d.position = Vector2(150 + 330 * i, 220)
		d.set_label("PRESS ON", words)
		root.add_child(d)
		d.label = "PRESS ON"
		d.sub = words
		i += 1
	await p.secs(0.6)
	for d in root.get_children():
		(d as Control).pivot_offset = Vector2.ZERO
		(d as Control).scale = Vector2(3.0, 3.0)
		(d as Control).queue_redraw()
	await p.frames(4)
	await _snap("3_the_call")
	var f: Font = Style.font("italic")
	p.ok(f.get_string_size("NEAR CERTAIN", HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x < 96.0 and FileAccess.get_file_as_string("res://game/ui/command_bar.gd").contains("word over number"), "the longest odds stand on the button in two lines, inside its rim")
	root.queue_free()


func _ending() -> void:
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(FileAccess.get_file_as_string(DOM))
	f.close()
	var s2: Node = Session.new()
	s2.instant = true
	p.get_tree().root.add_child(s2)
	s2.load_save()
	main.visible = false
	var go: Control = load("res://game/ui/game_over.gd").new()
	go.theme = Style.theme()
	p.get_tree().root.add_child(go)
	go.session = s2
	go.show_result()
	go.picture_veil.set_meta("shown", Time.get_ticks_msec() + 60000) ## (held for the picture: a slow box's frame outlasts the beat)
	await p.steady(true, 0.1)
	await p.secs(0.9)
	var row: Control = go.content.get_child(0).get_child(go.content.get_child(0).get_child_count() - 1)
	p.ok(go.picture_veil != null and row.modulate.a < 0.05 and (go.find_child("Shade", true, false) as ColorRect).color.a < 0.1, "the ending opens on its painting, the headline over it, the tally not yet there")
	await _snap("4a_the_painting_first")
	await p.steady(false)
	go.finish()
	await p.frames(3)
	p.ok(go.picture_veil == null and is_equal_approx(row.modulate.a, 1.0) and (go.find_child("Shade", true, false) as ColorRect).color.a > 0.3, "...and a click brings the tally in, whole")
	await p.secs(1.0)
	await _snap("4_the_ending")
	var words := ""
	for l in go.find_children("*", "Label", true, false):
		words += (l as Label).text + "\n"
	p.ok(words.contains("great battle, at The Gate"), "the ending tells the war's last stand")
	var page: Control = go.open_gazette()
	page.finish()
	await p.secs(1.0)
	await _snap("5_the_gazette")
	var fold: Button = page.find_child("Fold", true, false)
	p.ok(fold != null and fold.get_theme_stylebox("normal") is StyleBoxFlat and fold.size.y >= 38.0, "Fold the paper is a whole dark button on the cream (%s)" % (str(fold.size) if fold else "none"))
	var cols: Array = []
	for n in ["Lead", "Middle", "Right"]:
		var c: Control = page.find_child(n, true, false)
		var used := 0.0
		for ch in c.get_children():
			used = maxf(used, (ch as Control).position.y + (ch as Control).size.y)
		cols.append(used / maxf(1.0, c.size.y))
	p.ok(cols.min() > 0.45, "no column of the paper is mostly bare (%s of their height used)" % str(cols.map(func(x): return "%d%%" % int(100.0 * x))))
	go.queue_free()
	s2.queue_free()


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(OS.get_environment("SHOT_DIR") + "/v211r_" + name + ".png")
