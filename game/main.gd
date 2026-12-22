## Root: theme, backdrop and screen switching. Screens are plain Controls.
extends Control

const Style := preload("res://game/core/style.gd")
const SessionScript := preload("res://game/core/session.gd")
const TitleScreen := preload("res://game/ui/title_screen.gd")
const SetupScreen := preload("res://game/ui/setup_screen.gd")
const HowToScreen := preload("res://game/ui/howto_screen.gd")
const GameScreen := preload("res://game/ui/game_screen.gd")
const SettingsPanel := preload("res://game/ui/settings_panel.gd")
const WindowFit := preload("res://game/core/window_fit.gd")
const Confirm := preload("res://game/ui/confirm.gd")
const PlaytestNotes := preload("res://game/core/playtest_notes.gd")

## v2.7: the two doors the other lanes hang (docs/V27_PLAN.md, contract 4). Each is on the title only
## when its screen's file is in the build, so a branch without one still runs
const TOUR_SCREEN := "res://game/ui/tour_screen.gd"
const RECORD_SCREEN := "res://game/ui/service_record.gd"
## v2.9.2 (the director, on round 11's title: "v2.8" on a v2.9.2 build): the version is the project's own
## (`application/config/version`, which an export carries), and test_v29d holds it to docs/CHANGELOG.md's newest heading
var VERSION: String = "v" + str(ProjectSettings.get_setting("application/config/version", "?"))
## v2.7: screens arrive. The screen being left stays a moment as a picture over the one arriving, and
## fades (drifting the way the player is going); the new screen is whole and live under it from its
## first frame, so the picture is never in the way of a click
const ARRIVE_SECS := 0.28
const WAR_SECS := 0.5
const DRIFT := 44.0

var session: Node
var current: Control
var settings_panel: Control
var tour_path := TOUR_SCREEN ## (vars, so probe v27s can open and shut the doors whatever the build holds)
var record_path := RECORD_SCREEN
var tour_data := "res://game/tour/tour.gd" ## where the Road's card reads its postings and medals (contract 3b)
## a probe (not the main scene) cuts from screen to screen as before v2.7, so no probe's screenshot is of
## a picture half faded. Probe v27s sets this to see the screens arrive
var probe_transitions := false
var _veil: Control


func _ready() -> void:
	theme = Style.theme()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	get_window().min_size = WindowFit.LEAST ## (v2.5: no more than the screen holds, once it's placed)
	var bg := ColorRect.new()
	bg.color = Style.INK
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	session = SessionScript.new()
	session.name = "Session"
	add_child(session)
	show_title()
	_fit_window.call_deferred()
	PlaytestNotes.attach(self, SessionScript.SAVE_PATH) ## (a player's sitting from the project only: never a probe's, a test's, or a plain build's)


func _fit_window() -> void:
	## v2.3: open at a size that fits the screen it's on. The project asks for 1440×900: more than a
	## 1366×768 laptop has, and a postage stamp on a 4K monitor. On Windows and Linux the window takes
	## 85% of the usable screen, or (v2.5) a small screen's all, maximized (game/core/window_fit.gd).
	## The Mac sizes its windows in points and already fits; a probe (not the main scene) is left alone.
	if OS.get_name() == "macOS" or get_tree().current_scene != self or DisplayServer.get_name().begins_with("headless"):
		return
	first_text_size(WindowFit.apply(get_window(), true))


func first_text_size(small_screen: bool) -> void:
	## v2.5: a laptop's first launch reads Large (Settings, Text size: the player can go back to Normal).
	## Dad's 14-inch Lenovo (Alex, 11-03): at 1366x768 the words came out at 78% of their size, and at a
	## 1920x1080 panel's 150% at 111% where Windows gives everything else 150%. Large makes them 90% and
	## 128%, and every screen holds it (probe v25). Only before a text size was ever saved: never a choice
	## made, nor a desktop's screen
	if small_screen and not Settings.ui_scale_kept:
		Settings.set_value("ui_scale", Settings.UI_SCALE_MAX)
		Settings.ui_scale_kept = true


func _swap(next: Control, how: String = "fade") -> void:
	if _parked != null and is_instance_valid(_parked) and next != _parked and str(next.get_script().resource_path if next.get_script() != null else "") != record_path:
		_parked.queue_free() ## (gone somewhere else from the record: the parked ending isn't coming back)
		_parked = null
	var veil: _Veil = _picture() if arrives() else null
	if current != null:
		current.queue_free()
	current = next
	current.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(current)
	if _veil != null and is_instance_valid(_veil):
		_veil.queue_free() ## (a second screen within the quarter second: the new picture has the old one in it)
	_veil = veil
	if veil != null:
		veil.secs = WAR_SECS if how == "war" or how == "home" else ARRIVE_SECS
		veil.drift = Vector2(-DRIFT if how == "forward" else (DRIFT if how == "back" else 0.0), 0.0)
		veil.grow = 0.05 if how == "war" else 0.0
		veil.centre = size * 0.5
		veil.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		add_child(veil)
	if settings_panel != null:
		move_child(settings_panel, get_child_count() - 1)


func arrives() -> bool:
	## will the next screen fade in over this one? Not the first screen of a launch (the title comes up
	## out of the dark by itself), not with Films set to still paintings (where a player turns motion
	## off), not without a screen to draw on, and not under a probe unless it asks
	if current == null or DisplayServer.get_name().begins_with("headless"):
		return false
	if str(Settings.get_value("motion", "all")) == "off":
		return false
	return probe_transitions or get_tree().current_scene == self


func _picture() -> _Veil:
	## the screen as the player sees it now, as a picture
	var tex: Texture2D = get_viewport().get_texture()
	var img: Image = tex.get_image() if tex != null else null
	if img == null or img.is_empty():
		return null
	var v := _Veil.new()
	v.texture = ImageTexture.create_from_image(img)
	return v


func _leaving_war() -> bool:
	return current != null and current.get_script() == GameScreen


func show_title(notice: String = "") -> void:
	var t: Control = TitleScreen.new()
	t.main = self
	t.notice = notice
	t.fade_in = not arrives()
	_swap(t, "home" if _leaving_war() else "back")
	Audio.music("menu")
	Audio.ambience(false)


func show_setup(tutorial: bool = false) -> void:
	var s: Control = SetupScreen.new()
	s.main = self
	s.tutorial = tutorial
	_swap(s, "home" if _leaving_war() else "forward")
	Audio.music("menu")


func show_howto(page: int = 0) -> void:
	var h: Control = HowToScreen.new()
	h.main = self
	h.start_page = page
	_swap(h, "forward")


func show_credits() -> void:
	## v2.11: who made it, and the licences of what it is made with
	_show_door("res://game/ui/credits_screen.gd")


func has_tour() -> bool:
	return ResourceLoader.exists(tour_path)


func has_record() -> bool:
	return ResourceLoader.exists(record_path)


func show_tour() -> void:
	## v2.7: the Marshal's Road (the tour lane's screen). It leaves by show_title()
	_show_door(tour_path)


func show_record() -> void:
	## v2.7: the service record (the record lane's screen)
	_show_door(record_path)


var _parked: Control ## v2.8.4 (J5): the war's ending, set aside (not freed) while its service record is open


func show_record_from(screen: Control) -> void:
	## v2.8.4 (J5): the ending's Service record. Back used to lead to the title, and the war's report, chart and
	## chronicle were gone with it; now the ending waits out of the tree and Back brings it back as it was
	if current == screen and screen != null:
		remove_child(screen)
		current = null
		_parked = screen
	show_record()


func back_from_record() -> bool:
	## the record's Back: to the ending it was opened from, if one is waiting (false: nothing parked)
	if _parked == null or not is_instance_valid(_parked):
		_parked = null
		return false
	var w: Control = _parked
	_parked = null
	_swap(w, "back")
	return true


func _show_door(path: String) -> void:
	if not ResourceLoader.exists(path):
		return
	var script: Script = load(path)
	if script == null or not script.can_instantiate():
		return
	var s: Control = script.new()
	s.set("main", self)
	_swap(s, "home" if _leaving_war() else "forward")
	Audio.music("menu")
	Audio.ambience(false)


func new_war(start: Callable, tutorial: bool = false) -> void:
	## v2.5: a new war (or the tutorial, a war too) takes the saved war's place on the title's Continue,
	## and nothing said so: a war played over three evenings went at a click on Tutorial. Asked first now
	var line: String = Confirm.saved_war_line()
	if line == "":
		start.call()
		return
	var c: Control = Confirm.new()
	c.title = "Start a new war?"
	c.body = line + (" The tutorial is a war too: starting it ends yours." if tutorial else " Starting a new war ends it.")
	## (v2.7: the safe answer first, and the one Enter gives; Esc keeps the war too)
	c.choices = [["Keep my war", func(): pass], ["Start the tutorial" if tutorial else "Start the new war", start]]
	add_child(c)


func start_game(config: Dictionary) -> void:
	var g: Control = GameScreen.new()
	g.main = self
	g.session = session
	_swap(g, "war")
	session.new_game(config)


func continue_game() -> void:
	var g: Control = GameScreen.new()
	g.main = self
	g.session = session
	g.resuming = true ## v2.4: back on the view it was left on (the land, or the chart)
	_swap(g, "war")
	if not session.load_save():
		## v2.5: set aside rather than offered again (Continue led back to the title, every time)
		SessionScript.set_aside_save()
		show_title("That saved war couldn't be opened. It's kept for Alex to look at.")


func start_tutorial() -> void:
	## v2.7 (the first lane): a designed war, the same every time (game/core/tutorial.gd)
	start_game(preload("res://game/core/tutorial.gd").config(str(Settings.get_value("last_setup", {}).get("name", "You"))))


func open_settings() -> void:
	if settings_panel != null:
		return
	settings_panel = SettingsPanel.new()
	settings_panel.closed.connect(func():
		settings_panel.queue_free()
		settings_panel = null)
	settings_panel.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(settings_panel)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F11 or (event.keycode == KEY_F and event.meta_pressed and event.ctrl_pressed):
			Settings.set_value("fullscreen", not bool(Settings.get_value("fullscreen", false)))


class _Veil extends TextureRect:
	## v2.7: the screen just left, as a picture over the one arriving. It takes no click and no key: the
	## new screen is live under it. Its time is its own, a frame at a time, so one slow frame (a war
	## building its land) can't swallow the fade whole
	var secs := 0.28
	var drift := Vector2.ZERO ## where it has slid to by the end
	var grow := 0.0 ## how much larger it is by the end (into a war: toward the map)
	var centre := Vector2.ZERO
	var age := 0.0
	var _held := 1 ## the arriving screen draws once under the picture before it starts to go

	func _init() -> void:
		expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		stretch_mode = TextureRect.STRETCH_SCALE
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		if _held > 0:
			_held -= 1
			return
		age += minf(delta, 0.1)
		var k: float = clampf(age / secs, 0.0, 1.0)
		var out: float = 1.0 - pow(1.0 - k, 3.0)
		modulate.a = 1.0 - k * k * (3.0 - 2.0 * k)
		position = drift * out
		if grow != 0.0:
			pivot_offset = centre
			scale = Vector2.ONE * (1.0 + grow * out)
		if k >= 1.0:
			queue_free()
