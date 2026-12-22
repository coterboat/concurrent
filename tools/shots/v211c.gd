## v2.11, the finish lane: the credits. From the title, at 1440×900, at Large text and on a 1366×768 laptop at Large:
## the Credits chip stands whole beside the version and on nothing else; it opens the page; every credit is whole inside
## the window; the Licences page carries Godot's notice, both typefaces' licences and the engine's libraries, and scrolls;
## Esc goes back to the title.
##   SHOT_DIR=/dir ./scripts/shot.sh v211c
extends RefCounted

const SCALES := [[1.0, "1440", Vector2i(1440, 900)], [1.15, "large", Vector2i(1440, 900)], [1.15, "laptop", Vector2i(1366, 768)]]

var p
var main: Control
var vp: Viewport


func run(probe) -> void:
	p = probe
	vp = p.get_viewport()
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().min_size = Vector2i(200, 200)
	for sc in SCALES:
		p.get_window().mode = Window.MODE_WINDOWED
		p.get_window().size = sc[2]
		Settings.data["ui_scale"] = sc[0]
		Settings.apply()
		main.show_title()
		await p.secs(1.0)
		await _one(str(sc[1]))


func _one(tag: String) -> void:
	var view := Rect2(Vector2.ZERO, vp.get_visible_rect().size)
	var t: Control = main.current
	var b: Button = t.credits_button
	var hits: Array = []
	for c in _all(t, []):
		if c != b and (c is Button or c is Label) and (c as Control).is_visible_in_tree() and (c as Control).get_global_rect().intersects(b.get_global_rect()):
			hits.append(str(c.name))
	await _snap(tag + "_title")
	p.ok(view.encloses(b.get_global_rect()) and hits.is_empty(), "%s: the title's Credits stands whole and on nothing else (%s, %s)" % [tag, str(b.get_global_rect()), str(hits)])
	b.pressed.emit()
	await p.secs(1.0)
	var s: Control = main.current
	var page: Control = s.find_child("CreditsPage", true, false)
	var cut: Array = []
	if page != null:
		for l in _all(page, []):
			if l is Label and not (s._scroll as Control).get_global_rect().encloses((l as Control).get_global_rect()):
				cut.append((l as Label).text)
	await _snap(tag + "_credits")
	p.ok(page != null and cut.is_empty(), "%s: the page opens and every credit is inside the window without scrolling (%s)" % [tag, str(cut)])
	s.show_page(true)
	await p.frames(6)
	var text: String = s.licence_text()
	p.ok(text.contains("Permission is hereby granted") and text.count("SIL OPEN FONT LICENSE") >= 2 and text.contains("FreeType") and text.length() > 60000,
		"%s: the licences: Godot's, both typefaces', the libraries' (%d characters)" % [tag, text.length()])
	var bar: VScrollBar = s._scroll.get_v_scroll_bar()
	s._scroll.scroll_vertical = 2000
	await p.frames(4)
	p.ok(bar.max_value > 4.0 * bar.page and s._scroll.scroll_vertical > 1000, "%s: and they scroll to their end (%d px of them)" % [tag, int(bar.max_value)])
	await _snap(tag + "_licences")
	var ev := InputEventKey.new()
	ev.keycode = KEY_ESCAPE
	ev.pressed = true
	Input.parse_input_event(ev)
	await p.secs(1.0)
	p.ok(main.current != null and main.current.get("credits_button") != null, "%s: Esc goes back to the title" % tag)


func _all(n: Node, out: Array) -> Array:
	for c in n.get_children():
		out.append(c)
		_all(c, out)
	return out


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(OS.get_environment("SHOT_DIR") + "/v211c_" + name + ".png")
