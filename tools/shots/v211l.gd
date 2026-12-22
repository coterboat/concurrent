## v2.11, the living pictures where a player meets them, as facts (docs/v210/cloud-run-1222-motion.md):
## - the title is the living picture with "Moving paintings" Full or Gentle, the v1.9 film with The old films, and the
##   flat painting with Still or with Films set to Still paintings; changing it in Settings changes the title at once;
## - at a launch the picture has the screen to itself, then the title comes; a click brings it at once and opens no door;
## - it moves (two moments differ), the same moment is the same picture, Gentle moves less;
## - the hotseat cover and the Gazette's plate stir where the painting was, in its own place;
## - How to Play's pages with smoke and candles stir, and a page turned leaves nothing of the last one;
## - and what a frame costs, living, film and still, in the log.
##   SHOT_DIR=/dir ./scripts/shot.sh v211l
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Style := preload("res://game/core/style.gd")
const LP := preload("res://game/ui/living_picture.gd")
const Title := preload("res://game/ui/title_screen.gd")
const WAR := "res://wars/20261209T112957-1796816431.json" ## won on points: its Gazette runs an engraving that stirs

var p
var main: Control


func run(probe) -> void:
	p = probe
	p.get_window().min_size = Vector2i(200, 200)
	p.get_window().size = Vector2i(1440, 900)
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(6)
	await _title()
	await _curtain()
	await _cost()
	await _settings()
	await _howto()
	await _hotseat()
	main.queue_free()
	await p.frames(3)
	await _paper()
	Settings.data["living"] = "full"
	p.log("v211l probe done")


func _picture() -> Image:
	await p.frames(2)
	await RenderingServer.frame_post_draw
	return p.get_viewport().get_texture().get_image()


func _apart(a: Image, b: Image) -> float:
	## how far two pictures are apart, over the right half (clear of the title's words), 0..255
	var sum := 0.0
	var n := 0
	for x in range(760, 1420, 11):
		for y in range(20, 820, 11):
			var ca := a.get_pixel(x, y)
			var cb := b.get_pixel(x, y)
			sum += absf(ca.r - cb.r) + absf(ca.g - cb.g) + absf(ca.b - cb.b)
			n += 3
	return sum / float(n) * 255.0


func _snap(n: String) -> void:
	(await _picture()).save_png("%s/v211l_%s.png" % [OS.get_environment("SHOT_DIR") if OS.get_environment("SHOT_DIR") != "" else "/tmp", n])


func _title() -> void:
	main.show_title()
	await p.secs(2.0)
	var art: Control = main.current.get("_art")
	if LP.read("splash_title").is_empty():
		p.log("  (the title's stack is not in the build)")
		p.ok(art.shows() != "living", "the title shows what it did before")
		return
	p.ok(art.shows() == "living" and art.living != null and art.living.visible, "the title is the living picture")
	p.ok(art.get_node_or_null("RoomTone") != null and (art.get_node("RoomTone") as AudioStreamPlayer).playing, "...with the harbour's sound under it, as the film had")
	art.living.opening = false
	art.living.seek(3.0)
	var a: Image = await _picture()
	art.living.seek(11.0, Vector2(1, 0))
	var b: Image = await _picture()
	art.living.seek(3.0)
	var c: Image = await _picture()
	if OS.get_environment("LIVING_KEEP") != "":
		a.save_png(OS.get_environment("LIVING_KEEP") + "/a.png")
		c.save_png(OS.get_environment("LIVING_KEEP") + "/c.png")
	p.ok(_apart(a, b) > 1.0 and _apart(a, c) < 0.02, "it moves, and the same moment is the same picture (%.2f apart, then %.3f)" % [_apart(a, b), _apart(a, c)])
	var full: float = (art.living.camera(7.0)["lean"] as Vector2).length()
	Settings.set_value("living", "gentle")
	await p.frames(2)
	p.ok(art.living != null and art.living.mode == "gentle" and (art.living.camera(7.0)["lean"] as Vector2).length() < full * 0.6, "Gentle: the same picture moves half as far")
	for w in [["films", "all", "film"], ["still", "all", "still"], ["full", "off", "still"], ["full", "all", "living"]]:
		Settings.data["motion"] = w[1]
		Settings.set_value("living", w[0])
		await p.secs(1.0)
		p.ok(art.shows() == w[2] and (art.living != null) == (w[2] == "living") and (art.get("_vp") != null) == (w[2] == "film"), "Moving paintings %s, Films %s: the title is the %s, at once" % w)
		await _snap("title_%s_%s" % [w[0], w[1]])
		if w[2] == "still":
			var s0: Image = await _picture()
			await p.secs(1.5)
			p.ok(_apart(s0, await _picture()) < 0.02, "...and a still is still")


func _curtain() -> void:
	var t: Control = Title.new()
	t.main = main
	t.solo = true
	main._swap(t)
	await p.frames(3)
	var cu: Control = t.get("_curtain")
	if cu == null:
		p.ok(LP.read("splash_title").is_empty(), "no living picture, no curtain")
		return
	var door: Control = t.settings_button
	p.ok(t.get_node("Foot").modulate.a < 0.05, "at a launch the picture has the screen to itself")
	await _snap("launch")
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = door.get_global_rect().get_center()
	e.global_position = e.position
	p.get_viewport().push_input(e)
	var u: InputEventMouseButton = e.duplicate()
	u.pressed = false
	p.get_viewport().push_input(u)
	await p.secs(0.6)
	p.ok(main.settings_panel == null and main.current == t, "a click on the bare picture opens no door")
	p.ok(t.get_node("Foot").modulate.a > 0.95 and not is_instance_valid(t.get("_curtain")), "...and brings the title at once")
	t = Title.new()
	t.main = main
	t.solo = true
	main._swap(t)
	await p.secs(Title.SOLO_SECS + 1.6)
	p.ok(t.get_node("Foot").modulate.a > 0.95, "left alone, the title comes up by itself")


func _cost() -> void:
	## (software GL here: read the three against each other, not as a player's frame)
	Engine.max_fps = 0
	var said := PackedStringArray()
	for w in ["living", "films", "still"]:
		Settings.set_value("living", "full" if w == "living" else w)
		await p.secs(1.0)
		var t0: int = Time.get_ticks_usec()
		await p.frames(40)
		said.append("%s %.1f ms" % [w, float(Time.get_ticks_usec() - t0) / 40000.0])
	Engine.max_fps = 60
	Settings.set_value("living", "full")
	p.log("a frame of the title: %s" % ", ".join(said))


func _settings() -> void:
	main.open_settings()
	await p.frames(4)
	var row: Array = main.settings_panel.find_children("*", "OptionButton", true, false).filter(func(o): return o.item_count == 4 and o.get_item_text(1) == "Gentle")
	p.ok(row.size() == 1, "Settings has its row, Moving paintings")
	p.ok(p.get_viewport().get_visible_rect().encloses((main.settings_panel.get("_done") as Control).get_global_rect()), "...and Done is still on the screen")
	var sc: ScrollContainer = main.settings_panel.get("_scroll")
	p.ok(sc.size.y >= (main.settings_panel.get("_rows") as Control).get_combined_minimum_size().y - 1.0, "...and every row is on the screen without scrolling")
	await _snap("settings")
	main.settings_panel.closed.emit()
	await p.frames(2)


func _howto() -> void:
	## the pages with a stack stir in their own frame; every other page is its painting, with nothing left over it
	var h: Control = load("res://game/ui/howto_screen.gd").new()
	h.main = main
	h.every_page = true
	main._swap(h)
	await p.frames(4)
	var art: TextureRect = h.get("_art")
	var moving := PackedStringArray()
	var wrong := PackedStringArray()
	for i in h.pages.size():
		h.page = i
		h._show()
		await p.frames(2)
		var id: String = LP.name_for(art.texture.resource_path)
		var lps: Array = art.get_children().filter(func(c): return c.get_script() == LP)
		var due: bool = not LP.read(id).is_empty()
		if lps.size() != (1 if due else 0) or art.self_modulate.a != (0.0 if due else 1.0) or (due and not art.get_global_rect().grow(1.0).encloses(lps[0].get_global_rect())):
			wrong.append("%s (%d)" % [id, lps.size()])
		if due:
			moving.append(id)
			if moving.size() in [1, 3]:
				await _snap("howto_%s" % id)
	p.ok(wrong.is_empty(), "How to Play: %d of %d pages stir in their own frame (%s), the rest are still (wrong: %s)" % [moving.size(), h.pages.size(), ", ".join(moving), ", ".join(wrong)])


func _hotseat() -> void:
	main.start_game({"map": "res://maps/knife7.json", "seed": 5, "length": "standard", "timer": 0, "deal": "random", "tutorial": false,
		"seats": [{"id": "red", "name": "Anna", "kind": "human", "ai": "", "portrait": "player"}, {"id": "blue", "name": "Ben", "kind": "human", "ai": "", "portrait": "you_corsair"}]})
	await p.frames(20)
	var s: Node = main.session
	var gs: Control = main.current
	for k in 200:
		if s.phase == Session.Phase.PASS:
			break
		if gs._seating_now():
			gs._seat_skip()
		await p.frames(4)
	var bd: TextureRect = gs._cover.find_child("PassCover", true, false)
	var lp: Control = bd.get_node_or_null("Living") if bd != null else null
	if LP.read("pass_cover").is_empty():
		p.ok(lp == null and bd != null and bd.self_modulate.a == 1.0, "no stack: the cover is its painting")
		return
	p.ok(lp != null and lp.visible and lp.get_global_rect().is_equal_approx(bd.get_global_rect()), "the hotseat cover is the living camp, over the whole table")
	lp.seek(5.0)
	await _snap("cover")
	Settings.set_value("living", "still")
	await p.frames(2)
	p.ok(not lp.visible and bd.self_modulate.a == 1.0, "Still: the cover is its painting")
	Settings.set_value("living", "full")


func _paper() -> void:
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(FileAccess.get_file_as_string(WAR))
	f.close()
	var s: Node = Session.new()
	s.instant = true
	p.get_tree().root.add_child(s)
	var loaded: bool = s.load_save()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Session.SAVE_PATH))
	p.ok(loaded and str(s.winner) != "", "a kept war loads to its end")
	var go: Control = load("res://game/ui/game_over.gd").new()
	go.session = s
	p.get_tree().root.add_child(go)
	go.show_result()
	go.finish()
	await p.frames(4)
	var page: Control = go.open_gazette()
	page.finish()
	await p.frames(12)
	var art: TextureRect = page.find_child("PlateArt", true, false)
	var id: String = LP.name_for(art.texture.resource_path) if art != null else ""
	p.ok(art != null, "its Gazette runs a plate (%s)" % id)
	if art != null and not LP.read(id).is_empty():
		var lp: Control = art.get_node_or_null("Living")
		p.ok(lp != null and lp.visible and art.get_global_rect().grow(1.0).encloses(lp.get_global_rect()) and page.paper.get_global_rect().encloses(lp.get_global_rect()),
			"...and it stirs, inside its own frame on the paper")
		await _snap("gazette")
	page.close()
	go.queue_free()
	s.queue_free()
	await p.frames(3)
