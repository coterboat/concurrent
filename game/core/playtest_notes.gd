## Playtest Notes: F2 on any screen keeps a picture of it and a line about what just happened, and the
## sitting is logged beside them (screens, wars, long stops, clicks that did nothing, errors). For the
## people who make the game, to read later with tools/playtest/read.py. It only watches: no rule, save,
## replay or setting is touched, and nothing leaves the machine.
##
## On when the game is run from its project (Play, or Godot's own Run), or a build started with
## `-- --notes`. Never in a probe, a test or a tool's run, and not in a plain exported build.
extends CanvasLayer

const DEFAULT_DIR := "user://playtest"
const STILL_SECS := 20.0 ## no hand on the game for this long is worth a line
const KEEP_ACTIONS := 20
const LOOK_SECS := 0.5 ## how often the screen and the war's phase are looked at
const DEAD_SECS := 0.6 ## a click that changed nothing in this long may have done nothing
const PHASES := ["none", "opening", "pass", "planning", "resolving", "report", "recap", "war over", "maneuver", "draft"]

var main: Node ## game/main.gd: its `current` is the screen, its `session` the war
var save_path := "user://savegame.json"
var dir := "" ## this sitting's folder; made when the first line is written
var open := false
var count := 0
var actions: Array = []
var box: PanelContainer
var field: LineEdit
var hint: Label

var _began_ms := 0
var _shot: Image
var _was_paused := false
var _state := ""
var _look := 0.0
var _last_hand_ms := 0
var _clicks: Array = [] ## clicks waiting to be judged
var _err: Watch
var _said: Label


class Watch extends Logger:
	## the engine's own errors, as they are printed (4.5). Called from any thread
	var lines: Array = []
	var lock := Mutex.new()

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor: bool, type: int, _back: Array[ScriptBacktrace]) -> void:
		lock.lock()
		if lines.size() < 200:
			lines.append({"kind": "error", "warning": type == ERROR_TYPE_WARNING, "what": rationale if rationale != "" else code, "at": "%s:%d" % [file, line]})
		lock.unlock()

	func take() -> Array:
		lock.lock()
		var out: Array = lines
		lines = []
		lock.unlock()
		return out


static func wanted(args: PackedStringArray, user_args: PackedStringArray, from_project: bool, headless: bool, players_slot: bool) -> bool:
	## a run of a script or a probe is not a player's sitting, whoever started it
	if headless or not players_slot or args.has("--script") or args.has("-s"):
		return false
	return from_project or user_args.has("--notes")


static func attach(to: Node, slot: String) -> Node:
	var is_players: bool = slot == "user://savegame.json" and to.get_tree().current_scene == to
	if not wanted(OS.get_cmdline_args(), OS.get_cmdline_user_args(), OS.has_feature("editor"), DisplayServer.get_name().begins_with("headless"), is_players):
		return null
	var n: Node = load("res://game/core/playtest_notes.gd").new()
	n.main = to
	n.save_path = slot
	to.get_tree().root.add_child.call_deferred(n)
	return n


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	_began_ms = Time.get_ticks_msec()
	_last_hand_ms = _began_ms
	if dir == "":
		dir = DEFAULT_DIR.path_join(Time.get_datetime_string_from_system(true).replace("-", "").replace(":", ""))
	_err = Watch.new()
	OS.add_logger(_err)
	_build()
	write({"kind": "start", "build": build(), "screen_px": str(DisplayServer.window_get_size()), "os": OS.get_name()})


func _exit_tree() -> void:
	if _err != null:
		OS.remove_logger(_err)
		_errors()
		_err = null
		write({"kind": "quit", "state": _state})
	if open:
		get_tree().paused = _was_paused


func _build() -> void:
	var look: Theme = main.get("theme") if main != null else null
	hint = Label.new()
	hint.name = "NotesHint"
	hint.theme = look
	hint.text = "Playtest: F2 keeps a picture and a note"
	hint.add_theme_font_size_override("font_size", 15)
	hint.modulate.a = 0.6
	hint.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	hint.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	hint.offset_right = -28
	hint.offset_left = -28
	hint.offset_top = 14
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.visible = false
	add_child(hint)
	box = PanelContainer.new()
	box.theme = look
	box.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	box.offset_bottom = -90
	box.offset_top = -90
	box.visible = false
	var pad := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		pad.add_theme_constant_override("margin_" + side, 18)
	box.add_child(pad)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	pad.add_child(col)
	var ask := Label.new()
	ask.text = "What just happened?"
	ask.add_theme_font_size_override("font_size", 24)
	col.add_child(ask)
	field = LineEdit.new()
	field.custom_minimum_size = Vector2(720, 48)
	field.placeholder_text = "Type or dictate. The picture is already taken."
	field.max_length = 2000
	field.add_theme_font_size_override("font_size", 20)
	field.text_submitted.connect(func(_t: String): keep())
	col.add_child(field)
	var keys := Label.new()
	keys.text = "Enter keeps it  ·  Esc throws it away"
	keys.add_theme_font_size_override("font_size", 16)
	keys.modulate.a = 0.7
	col.add_child(keys)
	add_child(box)
	_said = Label.new()
	_said.theme = look
	_said.add_theme_font_size_override("font_size", 20)
	_said.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_said.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_said.offset_top = -120
	_said.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_said.modulate.a = 0.0
	add_child(_said)


func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if open:
			if e.keycode == KEY_ESCAPE:
				get_viewport().set_input_as_handled()
				drop()
			return ## (the words are the field's, and nobody's log)
		if e.keycode == KEY_F2:
			get_viewport().set_input_as_handled()
			ask_now()
			return
		_hand()
		if not get_viewport().gui_get_focus_owner() is LineEdit: ## (a name being typed is not logged)
			_did("key " + e.as_text_keycode())
	elif e is InputEventMouseButton and e.pressed and not open:
		_hand()
		if e.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			var over: Control = get_viewport().gui_get_hovered_control()
			var what: String = named(over)
			_did("%s on %s" % ["click" if e.button_index == MOUSE_BUTTON_LEFT else "right-click", what])
			if e.button_index == MOUSE_BUTTON_LEFT and not over is BaseButton and not over is LineEdit and not over is Range:
				_clicks.append({"ms": Time.get_ticks_msec(), "x": int(e.position.x), "y": int(e.position.y), "on": what, "sign": _sign()})
	elif e is InputEventMouseMotion and not open and e.relative.length() > 2.0:
		_hand()


func _process(delta: float) -> void:
	_look += delta
	if _look < LOOK_SECS:
		return
	_look = 0.0
	_errors()
	var now: String = state()
	if now != _state:
		_state = now
		write({"kind": "screen", "state": now})
	hint.visible = _screen() == "title_screen" and not open
	for c in _clicks.duplicate():
		if Time.get_ticks_msec() - int(c["ms"]) >= int(DEAD_SECS * 1000.0):
			_clicks.erase(c)
			if _sign() == str(c["sign"]):
				write({"kind": "dead_click", "x": c["x"], "y": c["y"], "on": c["on"], "state": now})


func _errors() -> void:
	if _err != null:
		for line in _err.take():
			write(line)


func _hand() -> void:
	## a hand on the game; if there had been none for a while, say how long
	var now: int = Time.get_ticks_msec()
	var still: float = (now - _last_hand_ms) / 1000.0
	_last_hand_ms = now
	if still >= STILL_SECS:
		write({"kind": "still", "secs": int(still), "state": state()})


func _did(what: String) -> void:
	actions.append({"t": secs(), "did": what})
	if actions.size() > KEEP_ACTIONS:
		actions.pop_front()


func _sign() -> String:
	## changes when a click opens, closes or alters something: the scene's nodes, the words on the screen
	## under the mouse, and the war's own state
	var words := 0
	if main != null and main.get("current") != null:
		for l in (main.get("current") as Node).find_children("*", "Label", true, false):
			if (l as Label).is_visible_in_tree():
				words = hash([words, (l as Label).text])
	return "%d %d %s" % [int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), words, state()]


static func named(c: Control) -> String:
	if c == null:
		return "nothing"
	if c is Button and (c as Button).text != "":
		return "“%s”" % (c as Button).text.left(60)
	var script: Script = c.get_script()
	var kind: String = script.resource_path.get_file().get_basename() if script != null and script.resource_path != "" else c.get_class()
	return kind if str(c.name).begins_with("@") else "%s (%s)" % [c.name, kind]


func _screen() -> String:
	var at: Variant = main.get("current") if main != null else null
	if at == null or not is_instance_valid(at) or (at as Node).get_script() == null:
		return "?"
	return ((at as Node).get_script() as Script).resource_path.get_file().get_basename()


func _war() -> Node:
	var s: Variant = main.get("session") if main != null else null
	return s if s != null and _screen() == "game_screen" and s.map != null else null


func state() -> String:
	var s: Node = _war()
	if s == null:
		return _screen()
	return "war on %s, round %d, %s" % [s.map.id, (s.rounds_log as Array).size() + 1, PHASES[clampi(int(s.phase), 0, PHASES.size() - 1)]]


func secs() -> float:
	return snappedf((Time.get_ticks_msec() - _began_ms) / 1000.0, 0.1)


func ask_now() -> void:
	if open:
		return
	var tex: Texture2D = get_viewport().get_texture()
	_shot = tex.get_image() if tex != null else null ## the last frame drawn: what the player was looking at
	open = true
	_was_paused = get_tree().paused
	get_tree().paused = true
	hint.visible = false
	box.visible = true
	field.text = ""
	field.grab_focus()


func _shut() -> void:
	open = false
	box.visible = false
	field.release_focus()
	get_tree().paused = _was_paused
	_last_hand_ms = Time.get_ticks_msec()


func drop() -> void:
	_shot = null
	_shut()


func keep() -> void:
	if not open:
		return
	count += 1
	var stem := "%03d" % count
	var note := {"n": count, "words": field.text.strip_edges(), "t": secs(), "state": state(), "build": build(), "actions": actions.duplicate()}
	_folder()
	if _shot != null and not _shot.is_empty():
		_shot.save_png(dir.path_join(stem + ".png"))
		note["picture"] = stem + ".png"
	var s: Node = _war()
	if s != null:
		note["war"] = str(s.war_id)
		note["round"] = (s.rounds_log as Array).size() + 1
		## the save as it stands on disk (the war to the last round finished): copied, never written
		if FileAccess.file_exists(save_path):
			var out := FileAccess.open(dir.path_join(stem + ".war.json"), FileAccess.WRITE)
			if out:
				out.store_string(FileAccess.get_file_as_string(save_path))
				note["save"] = stem + ".war.json"
	var f := FileAccess.open(dir.path_join(stem + ".json"), FileAccess.WRITE)
	var ok: bool = f != null and f.store_string(JSON.stringify(note, "  "))
	if f != null:
		f.close()
	write({"kind": "note", "n": count, "words": note["words"], "state": note["state"]})
	_shot = null
	_shut()
	_say("Kept. That's note %d." % count if ok else "That note couldn't be saved.")


func _say(words: String) -> void:
	_said.text = words
	_said.modulate.a = 1.0
	var t := create_tween()
	t.tween_interval(1.2)
	t.tween_property(_said, "modulate:a", 0.0, 0.5)


func _folder() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))


func write(line: Dictionary) -> void:
	_folder()
	line["t"] = secs()
	var path: String = dir.path_join("session.jsonl")
	var f := FileAccess.open(path, FileAccess.READ_WRITE if FileAccess.file_exists(path) else FileAccess.WRITE)
	if f:
		f.seek_end()
		f.store_line(JSON.stringify(line))


static func build() -> String:
	var v: String = "v" + str(ProjectSettings.get_setting("application/config/version", "?"))
	var c: String = commit(ProjectSettings.globalize_path("res://.git"))
	return v + (" " + c if c != "" else "")


static func commit(git: String) -> String:
	## the checkout's commit, read from git's own files (a worktree's .git is a file that names its folder)
	if FileAccess.file_exists(git):
		var to: String = FileAccess.get_file_as_string(git).strip_edges().trim_prefix("gitdir: ")
		git = to if to.is_absolute_path() else git.get_base_dir().path_join(to).simplify_path()
	if not FileAccess.file_exists(git.path_join("HEAD")):
		return ""
	var head: String = FileAccess.get_file_as_string(git.path_join("HEAD")).strip_edges()
	if not head.begins_with("ref: "):
		return head.left(8)
	var ref: String = head.trim_prefix("ref: ")
	var common: String = git
	if FileAccess.file_exists(git.path_join("commondir")):
		common = git.path_join(FileAccess.get_file_as_string(git.path_join("commondir")).strip_edges()).simplify_path()
	if FileAccess.file_exists(common.path_join(ref)):
		return FileAccess.get_file_as_string(common.path_join(ref)).strip_edges().left(8)
	if FileAccess.file_exists(common.path_join("packed-refs")):
		for l in FileAccess.get_file_as_string(common.path_join("packed-refs")).split("\n"):
			if l.ends_with(" " + ref):
				return l.left(8)
	return ""
