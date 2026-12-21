## v2.10.2: Playtest Notes, as a player's hand finds them. F2 on the title and in a war, with real keys and clicks:
##   a) a probe's own run keeps none (nothing attaches itself), and the title says the key only when notes are on
##   b) F2 stops the game and opens the box; the words typed are kept with a picture without the box on it
##   c) Esc keeps nothing; the game goes on after either; the save and the war's hashes are what they were
##   d) a click on bare screen is logged as one that did nothing, a click on a button is not
extends RefCounted

const Notes := preload("res://game/core/playtest_notes.gd")
const Session := preload("res://game/core/session.gd")
const DIR := "user://probe_playtest"

var p
var main: Control
var notes: Node


func run(probe) -> void:
	p = probe
	_wipe()
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.secs(1.0)
	p.ok(p.get_tree().root.find_children("*", "CanvasLayer", true, false).all(func(n): return n.get_script() != Notes), "a probe's run attaches no notes of its own")
	notes = Notes.new()
	notes.main = main
	notes.save_path = Session.SAVE_PATH
	notes.dir = DIR
	p.get_tree().root.add_child(notes)
	await p.secs(1.0)
	p.ok(notes.hint.visible and _inside(notes.hint), "the title says the key: %s" % notes.hint.text)
	_shot("title")

	## the title: words and a picture
	await _key(KEY_F2)
	p.ok(notes.open and p.get_tree().paused and notes.field.has_focus(), "F2 stops the game and the box takes the typing")
	await _type("the title music is lovely")
	p.ok(notes.field.text == "the title music is lovely", "what is typed is in the box: %s" % notes.field.text)
	p.ok(_inside(notes.box), "the box is inside the window")
	_shot("box")
	await _key(KEY_ENTER)
	var one: Dictionary = _read("001.json")
	p.ok(not notes.open and not p.get_tree().paused, "Enter shuts the box and the game goes on")
	p.ok(str(one.get("words", "")) == "the title music is lovely" and str(one.get("state", "")) == "title_screen", "the note has the words and the screen: %s" % [one])
	var img := Image.load_from_file(ProjectSettings.globalize_path(DIR.path_join("001.png")))
	p.ok(img != null and img.get_size() == p.get_tree().root.get_texture().get_image().get_size(), "and a picture of the whole window")

	## a war
	main.start_game({"map": "res://maps/marches18.json", "seed": 1221, "length": "standard", "timer": 0, "deal": "random",
		"seats": [{"id": "red", "name": "You", "kind": "human", "ai": "", "portrait": "player"},
			{"id": "blue", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"}]})
	await p.secs(3.0)
	var s: Node = main.session
	s.save()
	var save_was: String = FileAccess.get_file_as_string(Session.SAVE_PATH)
	var hashes_was: String = str(s.hashes)
	var phase_was: int = s.phase
	p.ok(not notes.hint.visible, "in a war nothing of the notes is on the screen")
	await _key(KEY_F2)
	await _type("esc")
	await _key(KEY_ESCAPE)
	p.ok(not notes.open and not FileAccess.file_exists(DIR.path_join("002.json")), "Esc keeps nothing")
	p.ok(is_instance_valid(main.current) and main.current.get_script().resource_path.ends_with("game_screen.gd"), "and Esc went no further than the box: the war is still on the screen")
	await _key(KEY_F2)
	await _key(KEY_ENTER)
	var two: Dictionary = _read("002.json")
	p.ok(str(two.get("words", "x")) == "" and FileAccess.file_exists(DIR.path_join("002.png")), "a note with no words still keeps the picture")
	p.ok(str(two.get("state", "")).begins_with("war on marches18, round 1"), "the note says where the war was: %s" % two.get("state", ""))
	p.ok(FileAccess.get_file_as_string(DIR.path_join("002.war.json")) == save_was, "and carries the war's save as it stood")
	p.ok(FileAccess.get_file_as_string(Session.SAVE_PATH) == save_was and str(s.hashes) == hashes_was and s.phase == phase_was, "the save, the hashes and the phase are what they were")
	_shot("war")

	## clicks: one on bare screen, one on a button
	main.show_title()
	await p.secs(1.5)
	var bare := Vector2(1300, 450)
	await _click(bare)
	await p.secs(2.0)
	var log: String = FileAccess.get_file_as_string(DIR.path_join("session.jsonl"))
	p.ok(log.count("dead_click") == 1, "a click on bare screen is logged as one that did nothing (%d)" % log.count("dead_click"))
	for b in main.current.find_children("*", "Button", true, false):
		if str(b.text).begins_with("How to Play"):
			await _click(b.get_global_rect().get_center())
			break
	await p.secs(2.0)
	log = FileAccess.get_file_as_string(DIR.path_join("session.jsonl"))
	p.ok(log.count("dead_click") == 1 and log.contains("howto_screen"), "a click on How to Play is not, and the log follows it there")
	notes.queue_free()
	await p.secs(0.5)
	log = FileAccess.get_file_as_string(DIR.path_join("session.jsonl"))
	p.ok(log.contains("\"quit\"") and not log.contains("title music is lovely\",\"did"), "the log ends when the game does")
	var kept: String = OS.get_environment("SHOT_DIR")
	if kept != "": ## (for reading the page by eye: tools/playtest/read.py)
		for f in DirAccess.get_files_at(DIR):
			DirAccess.copy_absolute(ProjectSettings.globalize_path(DIR.path_join(f)), kept.path_join("sitting_" + f))
	_wipe()


func _shot(name: String) -> void:
	var out: String = OS.get_environment("SHOT_DIR")
	if out != "":
		p.get_tree().root.get_texture().get_image().save_png(out.path_join("v210n_%s.png" % name))


func _inside(c: Control) -> bool:
	return Rect2(Vector2.ZERO, main.get_viewport_rect().size).encloses(c.get_global_rect())


func _read(f: String) -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR.path_join(f)))
	return d if typeof(d) == TYPE_DICTIONARY else {}


func _key(code: Key, uni := 0) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.unicode = uni if down else 0
		e.pressed = down
		Input.parse_input_event(e)
		await p.frames(2)


func _type(words: String) -> void:
	for ch in words:
		await _key(OS.find_keycode_from_string(ch.to_upper()) if ch != " " else KEY_SPACE, ch.unicode_at(0))


func _click(at: Vector2) -> void:
	var move := InputEventMouseMotion.new()
	var px: Vector2 = p.get_tree().root.get_final_transform() * at
	move.position = px
	move.global_position = px
	move.relative = Vector2(5, 5)
	Input.parse_input_event(move)
	await p.frames(3)
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = px
		e.global_position = px
		e.pressed = down
		Input.parse_input_event(e)
		await p.frames(2)


func _wipe() -> void:
	for f in DirAccess.get_files_at(DIR):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(DIR.path_join(f)))
