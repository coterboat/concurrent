## The ways to play, each walked end to end as a fresh player meets it (v2.9.3, the release-candidate run; v2.11
## added the war for points, the tutorial and Settings): a war for points, a Capital war, Secret orders, the Marshal's
## Road, hotseat (two people at one computer) and the tutorial. `settings` turns every control of the Settings panel,
## closes the game, and finds each as it was left. Each mode is
## started through the screens a player uses (the title, the setup or the Road), three rounds are played,
## the war is left from the pause menu, the game is closed; opened again, the title offers the war, Continue
## picks it up at the round it was left on, and one more round is played. Its lines are facts: `MODES ok`,
## `MODES FAIL`. Run it in the editor's tree or inside the exported game (tools/ isn't in the pack: give the
## file's own path), windowed, one mode to a fresh user folder:
##   XDG_DATA_HOME=<empty folder> godot --path . --script res://tools/modes_walk.gd -- mode=capital step=1
##   XDG_DATA_HOME=<same folder>  godot --path . --script res://tools/modes_walk.gd -- mode=capital step=2
## (Windows: APPDATA=<folder>; macOS: HOME=<folder>.) `scripts/export.sh --walk` runs them all on the Linux build.
##
## It plays in the REAL save slot and settings of the user folder it is given, so it refuses one that isn't fresh,
## exactly as tools/first_war.gd does. Silent: the master bus is muted (`sound` among the arguments to hear it).
## Films are left on (a fresh install's), so the walk loads what an exported player's game loads.
extends SceneTree

const Session := preload("res://game/core/session.gd")
const Counsel := preload("res://game/core/counsel.gd")
const Rules := preload("res://game/core/rules.gd")
const Tutorial := preload("res://game/core/tutorial.gd")

const MODES := ["points", "capital", "orders", "road", "hotseat", "tutorial", "settings"]
const ROWS := "user://walk_rows.json" ## the settings walk's note to its second step: each control as it was left

var _fails := 0
var _step := 1
var _mode := "capital"
var _rounds := 3 ## rounds played in step 1 (step 2 plays one more)
var main: Control
var s: Node
var gs: Control
var t0 := 0


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("step="):
			_step = int(a.trim_prefix("step="))
		elif a.begins_with("mode="):
			_mode = a.trim_prefix("mode=")
		elif a.begins_with("rounds="):
			_rounds = maxi(1, int(a.trim_prefix("rounds=")))
	_run.call_deferred()


func ok(cond: bool, msg: String) -> void:
	if not cond:
		_fails += 1
	print("MODES %s [%s] %s" % ["ok  " if cond else "FAIL", _mode, msg])


func _run() -> void:
	t0 = Time.get_ticks_msec()
	if not MODES.has(_mode):
		print("MODES refuses: no mode %s (%s)" % [_mode, ", ".join(MODES)])
		quit(3)
		return
	var udir := OS.get_user_data_dir()
	var fresh: bool = not FileAccess.file_exists("user://settings.cfg") and not FileAccess.file_exists("user://savegame.json") and not DirAccess.dir_exists_absolute("user://wars")
	if _step == 1 and not fresh:
		print("MODES refuses: %s isn't a fresh install (give it an empty folder through XDG_DATA_HOME or APPDATA)" % udir)
		quit(3)
		return
	if _step == 2 and not FileAccess.file_exists(ROWS if _mode == "settings" else "user://savegame.json"):
		print("MODES refuses: %s has no war saved by step 1" % udir)
		quit(3)
		return
	print("MODES step %d of %s in %s (%s, %s)" % [_step, _mode, udir, RenderingServer.get_current_rendering_method(), "the exported pack" if ProjectSettings.globalize_path("res://").is_empty() else "the project"])
	if not OS.get_cmdline_user_args().has("sound"):
		AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), true)
	change_scene_to_file("res://game/main.tscn")
	await _frames(40)
	main = current_scene
	## (v2.11: at a launch the title's painting has the screen for a breath, and the first click only brings the title: wait it
	## out, as a player reading it would)
	var opened: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - opened < 6000 or is_instance_valid(main.current.get("_curtain")):
		await process_frame
		if Time.get_ticks_msec() - opened > 60000:
			break
	s = main.session
	if _mode == "settings":
		await _settings()
	elif _step == 1:
		await _first()
	else:
		await _again()
	print("MODES done, %d failed, %.0f s" % [_fails, (Time.get_ticks_msec() - t0) / 1000.0])
	quit(1 if _fails > 0 else 0)


# ------------------------------------------------------------------ step 1: a fresh install, the mode begun

func _first() -> void:
	var title: Control = main.current
	ok(_button(title, "First time? Play the Tutorial") != null and _button(title, "Continue") == null,
		"a fresh install opens on the title: the tutorial offered first, nothing to continue")
	match _mode:
		"tutorial":
			await _click(_button(title, "First time? Play the Tutorial"))
			var since: int = Time.get_ticks_msec()
			while (main.current == title or s.world == null) and Time.get_ticks_msec() - since < 60000:
				await process_frame
		"points":
			await _click(_button(title, "New War"))
			await _frames(10)
			await _click(main.current.begin_button)
		"capital", "orders":
			await _click(_button(title, "New War"))
			await _frames(10)
			var setup: Control = main.current
			## the Rules row's preset, as the dialog sets it (Capital War, Secret Orders)
			setup.rules = (Rules.PRESETS["capital_war" if _mode == "capital" else "secret_orders"] as Dictionary).duplicate()
			setup._refresh_rules()
			await _frames(5)
			await _click(setup.begin_button)
		"hotseat":
			await _click(_button(title, "New War"))
			await _frames(10)
			var setup: Control = main.current
			## the second seat turned to a person, as its "who" picker does
			setup.seats[1] = {"kind": "human", "name": "Second Player", "ai": "", "portrait": "player"}
			setup._refresh()
			await _frames(5)
			await _click(setup.begin_button)
		"road":
			await _click(_button(title, "The Marshal's Road"))
			await _frames(20)
			var take: Button = _button(main.current, "Take the posting")
			ok(take != null, "the Road opens with a posting to take (%s)" % ("found" if take else "no Take the posting"))
			await _click(take)
	await _frames(20)
	gs = main.current
	ok(gs != null and gs.get("session") != null and s.world != null, "the war begins (%s)" % (s.map.id if s.map else "no map"))
	_the_mode()
	await _play_until(func(): return s.phase == Session.Phase.PLANNING and s.world.round >= 1 + _rounds or s.phase == Session.Phase.GAME_OVER, 3600.0 * _rounds)
	if s.phase == Session.Phase.GAME_OVER:
		## (a Secret orders war can be won by round 3: a mission completed and held a round. The walk then has no war
		## to save; run it again, or with rounds=2)
		ok(false, "the war was won as round %d ended, before the walk's %d rounds and a Continue: %s (a fair ending; run the walk again, or with fewer rounds)" % [maxi(1, s.world.round - 1), _rounds, s.name_of(s.winner) if s.winner != "" else "nobody"])
		return
	ok(s.phase == Session.Phase.PLANNING and s.world.round == 1 + _rounds, "%d rounds played, at round %d's orders" % [_rounds, s.world.round])
	await _quit_to_title()
	var cont: Button = _button(main.current, "Continue")
	ok(cont != null and cont.text.contains("round %d" % (1 + _rounds)), "left from the pause menu, the title offers the war at round %d (%s)" % [1 + _rounds, cont.text if cont else "no Continue"])
	ok(FileAccess.file_exists("user://savegame.json"), "the war is saved in the user folder")


# ------------------------------------------------------------------ step 2: opened again, continued

func _again() -> void:
	var cont: Button = _button(main.current, "Continue")
	var at: int = 1 + _rounds
	ok(cont != null and cont.text.contains("round %d" % at), "opened again, the title offers the war at round %d (%s)" % [at, cont.text if cont else "no Continue"])
	await _click(cont)
	await _frames(20)
	gs = main.current
	ok(s.world != null and s.world.round == at, "Continue picks the war up at round %d" % (s.world.round if s.world else -1))
	_the_mode()
	await _play_until(func(): return s.phase == Session.Phase.PLANNING and s.world.round >= at + 1 or s.phase == Session.Phase.GAME_OVER, 3600.0)
	if s.phase == Session.Phase.GAME_OVER:
		## (v2.11: a small war can be won in the round played after Continue: Oren held six of the Isthmus's seven lands. That is
		## a fair ending, and then the title has nothing to continue)
		ok(s.winner != "", "the round played after Continue ended the war: %s won it" % s.name_of(s.winner))
		main.show_title()
		await _frames(30)
		ok(_button(main.current, "Continue") == null, "and the title has no war to continue")
		return
	ok(s.phase == Session.Phase.PLANNING and s.world.round == at + 1, "one more round played after Continue (round %d)" % s.world.round)
	await _quit_to_title()
	var c2: Button = _button(main.current, "Continue")
	ok(c2 != null and c2.text.contains("round %d" % (at + 1)), "and left again at round %d (%s)" % [at + 1, c2.text if c2 else "no Continue"])


# ------------------------------------------------------------------ every row of Settings, turned and remembered

func _settings() -> void:
	await _click(_button(main.current, "Settings"))
	await _frames(20)
	var panel: Control = null
	for c in root.find_children("*", "Control", true, false):
		if c.get_script() != null and str(c.get_script().resource_path).ends_with("settings_panel.gd"):
			panel = c
	ok(panel != null, "Settings opens from the title")
	if panel == null:
		return
	var rows: Array = panel._rows.get_children()
	if _step == 1:
		var was: Array = _controls(rows).map(_shown)
		for i in _controls(rows).size():
			var c: Control = _controls(rows)[i]
			if c is HSlider:
				c.value = 0.25 ## (its own signal says so, as a drag does)
			elif c is OptionButton:
				var to: int = (c.selected + 1) % c.item_count
				c.select(to)
				c.item_selected.emit(to)
			elif c is CheckButton:
				c.button_pressed = not c.button_pressed
			await _frames(3)
		var now: Array = _controls(rows).map(_shown)
		var same: Array = range(now.size()).filter(func(i): return now[i] == was[i])
		ok(now.size() >= 18 and same.is_empty(), "every control of the panel turned: %d on %d rows (not turned: %s)" % [now.size(), rows.size(), str(same)])
		var f := FileAccess.open(ROWS, FileAccess.WRITE)
		f.store_string(JSON.stringify(now))
		f.close()
	else:
		var left: Array = JSON.parse_string(FileAccess.get_file_as_string(ROWS))
		var found: Array = _controls(rows).map(_shown)
		var lost: Array = []
		for i in maxi(left.size(), found.size()):
			if i >= left.size() or i >= found.size() or str(left[i]) != str(found[i]):
				lost.append("%s, was left %s" % [str(found[i]) if i < found.size() else "gone", str(left[i]) if i < left.size() else "nothing"])
		ok(found.size() >= 18 and lost.is_empty(), "closed and opened again, all %d are as they were left (lost: %s)" % [found.size(), str(lost)])
	await _click(_button(panel, "Done"))
	await _frames(10)
	ok(not is_instance_valid(panel) or not panel.is_visible_in_tree(), "Done closes it")


func _controls(rows: Array) -> Array:
	var out: Array = []
	for r in rows:
		for c in r.get_children():
			if c is HSlider or c is OptionButton or c is CheckButton:
				out.append(c)
	return out


func _shown(c: Control) -> String:
	var row: String = str((c.get_parent().get_child(0) as Label).text)
	if c is HSlider:
		return "%s: %.2f" % [row, c.value]
	if c is OptionButton:
		return "%s: %s" % [row, c.get_item_text(c.selected)]
	return "%s %s: %s" % [row, c.text, "on" if c.button_pressed else "off"]


func _the_mode() -> void:
	## the war is the mode it was started as, before and after the save
	if s.world == null:
		return
	var humans: int = s.config.get("seats", []).filter(func(x): return str(x.get("kind", "")) == "human").size()
	match _mode:
		"points":
			ok(str(s.config.get("victory", "")) in ["", "domination"], "a war for points (victory \"%s\")" % str(s.config.get("victory", "")))
		"tutorial":
			ok(Tutorial.on(s), "the tutorial's own war (%s)" % s.map.id)
		"capital":
			ok(str(s.config.get("victory", "")) == "capitals", "a Capital war (victory %s)" % str(s.config.get("victory", "")))
		"orders":
			ok(str(s.config.get("victory", "")) == "orders", "a war of Secret orders (victory %s)" % str(s.config.get("victory", "")))
		"road":
			var tour: Variant = s.config.get("tour")
			var posting: String = str((tour as Dictionary).get("posting", "")) if typeof(tour) == TYPE_DICTIONARY else ""
			ok(posting != "", "a posting of the Road (%s)" % (posting if posting != "" else "no config[\"tour\"]"))
		"hotseat":
			ok(humans == 2, "two people at one computer (%d human seats)" % humans)


# ------------------------------------------------------------------ playing (tools/first_war.gd's hand)

func _play_until(done: Callable, secs: float) -> void:
	## the advisor's plan sealed every round, a person's battles opened and rolled, every report read; in hotseat
	## the cover passed to the next commander
	var th: Control = gs.theater
	var guard := 0
	var since := Time.get_ticks_msec()
	var still := 0
	var mark := ""
	var passes := 0
	var end: int = Time.get_ticks_msec() + int(secs * 1000.0)
	while not done.call() and Time.get_ticks_msec() < end:
		guard += 1
		await _frames(1)
		var reel: String = "%s %d/%d" % [str(gs.cinema._waiting), gs.cinema.index, gs.cinema.beats.size()] if gs.cinema.visible else "-"
		var claimed := 0 ## (the claiming moves on land by land: tools/first_war.gd's count)
		if s.world != null:
			for t in s.world.territories.values():
				claimed += 1 if str(t.owner) != "" else 0
		var now: String = "%d|%d|%s|%s|%s|%s|%d|%d|%s" % [s.phase, s.world.round if s.world else -1, s.plan_step, s.planner, str(th._state) if th.visible else "-", reel, passes,
			claimed, str(gs._draft_state)]
		if now != mark:
			since = Time.get_ticks_msec()
			still = 0
		mark = now
		still += 1
		if Time.get_ticks_msec() - since > 60000 and still >= 120:
			ok(false, "the war stood still for %d s and %d frames at %s (%.1f fps; modal %s; intro done %s, draft %s, rolling %s, seating %s, claim wait %s, voice %s, intro %s, film %s, cover %s)" % [
				(Time.get_ticks_msec() - since) / 1000, still, mark, Engine.get_frames_per_second(), _modal_words(), str(gs._intro_done), str(gs._draft_state),
				str(gs._seat_rolling), str(gs._seating), str(gs._claim_wait), str(root.get_node("Audio").voice_playing()),
				str(gs.intro != null and gs.intro.visible), str(gs.cutscene != null and gs.cutscene.visible), str(gs._cover.visible)])
			return
		if gs._seating_now():
			gs._seat_skip()
			continue
		if gs.intro != null and gs.intro.visible and gs.intro.has_method("_done"):
			gs.intro._done()
		if gs.cutscene != null and gs.cutscene.visible and gs.cutscene.has_method("skip"):
			gs.cutscene.skip()
		if th.visible:
			if guard % 10 == 0:
				match str(th._state):
					"ready", "done":
						th.press()
					"call":
						th._answer("p")
			continue
		if guard % 15 != 0:
			continue
		if gs._cover.visible:
			var me: Button = _button(gs._cover, "show my map")
			if me != null:
				passes += 1
				await _click(me)
				await _frames(5)
			continue
		match s.phase:
			Session.Phase.DRAFT:
				if s.is_human(s.draft_turn()):
					gs.draft_advise()
			Session.Phase.OPENING:
				if s.is_human(s.planner):
					s.auto_deploy()
					gs.primary_action()
			Session.Phase.PLANNING:
				if s.is_human(s.planner):
					Counsel.adopt(s, Counsel.draft(s))
					if s.plan_step != "orders":
						s.begin_orders()
					gs.primary_action()
					await _frames(4)
					var place: Button = _button(gs._modal, "Place them for me") if gs._modal != null and is_instance_valid(gs._modal) else null
					if place != null:
						await _click(place)
					elif _mode == "tutorial" and gs._modal != null and is_instance_valid(gs._modal):
						## (the lesson's stop at the seal: a player who goes his own way)
						var anyway: Button = _button(gs._modal, "Seal anyway")
						if anyway != null:
							await _click(anyway)
			Session.Phase.MANEUVER:
				if s.is_human(s.planner):
					gs.primary_action()
			Session.Phase.CINEMA:
				if gs.cinema.visible and not gs.cinema._waiting:
					gs.cinema.advance()
			Session.Phase.RECAP:
				if gs.recap.visible:
					gs.primary_action()
	if _mode == "hotseat" and passes > 0:
		print("MODES      [hotseat] the cover passed the computer %d times" % passes)


func _modal_words() -> String:
	if gs._modal == null or not is_instance_valid(gs._modal):
		return "none"
	var words: Array = []
	for c in gs._modal.find_children("*", "Button", true, false):
		words.append((c as Button).text)
	return ", ".join(words)


func _quit_to_title() -> void:
	gs.open_menu()
	await _frames(6)
	await _click(_button(gs, "Quit to title"))
	await _frames(20)


func _click(b: Control) -> void:
	if b == null:
		ok(false, "a button to click was missing")
		return
	var vp: Viewport = root
	var pos: Vector2 = vp.get_final_transform() * b.get_global_rect().get_center()
	var mv := InputEventMouseMotion.new()
	mv.position = pos
	mv.global_position = pos
	vp.push_input(mv)
	await _frames(2)
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = pos
		e.global_position = pos
		vp.push_input(e)
		await _frames(1)


func _button(from: Node, words: String) -> Button:
	if from == null:
		return null
	for c in from.find_children("*", "Button", true, false):
		var b: Button = c
		if b.is_visible_in_tree() and b.text.contains(words):
			return b
	return null


func _frames(n: int) -> void:
	for i in maxi(1, n):
		await process_frame
