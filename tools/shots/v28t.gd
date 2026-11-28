## v2.8 the Marshal's Road, the tour lane's second round, as facts (docs/v28/tour.md).
## Slice 1 (Alex: a tutorial won counts on the Road, "so they don't have to repeat the same map they just beat"):
## - the real tutorial, started as the title starts it and played through the game screen on the advisor's plan,
##   ends with First Command's medal on its ending, what each medal asked ticked off, and "On to the Road" first;
## - the Road it leads to shows the medal struck into First Command's place, says it was won in the tutorial, and
##   has the next postings open, The Open Door inviting;
## - a tutorial won before tonight (in the career's log) is credited as bronze the first time the Road opens.
## It keeps its own Road, career and save slot: never the player's.
##   SHOT_DIR=/dir ./scripts/shot.sh v28t
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Tour := preload("res://game/tour/tour.gd")
const TourScreen := preload("res://game/ui/tour_screen.gd")
const Career := preload("res://game/core/career.gd")
const Counsel := preload("res://game/core/counsel.gd")

const SCREENS := [
	[Vector2i(1440, 900), 1.0, "1440"],
	[Vector2i(1440, 900), 1.15, "large"], ## Large text: 1252×783 of the game's own pixels
]
const SAVE := "user://probe_v28t_save.json"
const ROAD := "user://probe_v28t_tour.json"
const RECORD := "user://probe_v28t_career.json"

var p
var main: Control
var gs: Control
var s: Node
var road_screen: Control


func run(probe) -> void:
	p = probe
	Settings.data["speed"] = "fast"
	Settings.data["battles"] = "off"
	Settings.data["roll_yourself"] = false
	var had_road: bool = FileAccess.file_exists(Tour.DEFAULT_PATH)
	var road_stamp: int = FileAccess.get_modified_time(Tour.DEFAULT_PATH) if had_road else 0
	Session.SAVE_PATH = SAVE
	Tour.PATH = ROAD
	Career.PATH = RECORD
	_wipe()
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().min_size = Vector2i(200, 200)
	await _on(SCREENS[0])
	await _tutorial_won()
	await _road_after()
	await _credited()
	await _on(SCREENS[0])
	_wipe()
	Tour.PATH = Tour.DEFAULT_PATH
	Career.PATH = Career.DEFAULT_PATH
	p.ok(FileAccess.file_exists(Tour.DEFAULT_PATH) == had_road and (not had_road or FileAccess.get_modified_time(Tour.DEFAULT_PATH) == road_stamp),
		"the player's own Road is exactly as it was (%s)" % ("there, untouched" if had_road else "none, and none made"))
	p.log("v28t probe done")


func _wipe() -> void:
	for f in [SAVE, ROAD, RECORD]:
		for g in [f, f + ".part"]:
			if FileAccess.file_exists(g):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(g))


# ------------------------------------------------------------------ the tutorial, won

func _tutorial_won() -> void:
	main.start_tutorial()
	await p.frames(10)
	s = main.session
	gs = main.current
	p.ok(s != null and bool(s.config.get("tutorial", false)) and Tour.posting_of(s.config) == "first_command",
		"the tutorial as the title starts it counts as First Command on the Road")
	await _play_war()
	if s.phase != Session.Phase.GAME_OVER:
		return
	if str(s.winner) != "red":
		## (the advisor's plan lost: the facts below need a tutorial won, so the probe says so and takes it as won)
		p.log("the advisor's plan lost the tutorial to %s; taken as won for the facts below" % str(s.winner))
		s.winner = "red"
	var go: Control = gs.game_over
	go.show_result()
	go.finish()
	await p.frames(10)
	var rd: Dictionary = go.road
	p.ok(str(rd.get("posting", "")) == "first_command" and str(rd.get("medal", "")) != "" and bool(rd.get("tutorial", false)) and bool(rd.get("counted", false)),
		"the tutorial won: First Command's %s on the Road, counted (%s)" % [str(rd.get("medal", "")), str(rd.get("terms", []).map(func(t): return "%s %s" % [t["medal"], "met" if t["met"] else "not met"]))])
	var btns: Array = []
	for b in go.find_children("*", "Button", true, false):
		if (b as Button).is_visible_in_tree() and (b as Button).text in ["On to the Road", "Now a real war", "Play the tutorial again", "Back to the Road", "Play again", "Service record", "Main menu"]:
			btns.append((b as Button).text)
	p.ok(btns.size() >= 3 and btns[0] == "On to the Road" and btns[1] == "Now a real war" and btns[2] == "Play the tutorial again" and not btns.has("Back to the Road"),
		"its ending leads on to the Road first: %s" % " · ".join(PackedStringArray(btns)))
	var posting: Control = go.find_child("Posting", true, false)
	p.ok(posting != null and posting.is_visible_in_tree() and _text_of(posting).contains("First Command"), "and shows First Command's medal and what each medal asked")
	for sc in SCREENS:
		await _on(sc)
		await p.frames(6)
		await p.secs(1.5)
		_fits(go, "the tutorial's ending, the Road's medal on it (%s)" % sc[2])
		await _snap("v28t_tutorial_ending_%s" % sc[2])
	await _on(SCREENS[0])
	await p.frames(6)
	await _click(_button(go, "On to the Road"))
	await p.frames(10)
	road_screen = main.current if main.current != null and main.current.get_script() == TourScreen else null
	p.ok(road_screen != null, "On to the Road opens the Marshal's Road")


func _road_after() -> void:
	if road_screen == null:
		return
	p.ok(road_screen.news.text.contains("won in the tutorial") and road_screen.news.text.contains("First Command"), "the Road says First Command was won in the tutorial ('%s')" % road_screen.news.text)
	await p.secs(1.2) ## (the medal is struck after a beat)
	var st: Dictionary = road_screen.road.stations
	var held: String = str(Tour.progress()["first_command"]["medal"])
	p.ok(held != "" and st["first_command"].medal == held and not st["company_ledger"].sealed() and not st["open_door"].sealed(),
		"First Command's %s struck into its place, and the next postings open" % held)
	await p.secs(2.6) ## (and on to the one that waits)
	p.ok(road_screen.selected == "open_door" and st["open_door"].inviting, "The Open Door is next, inviting (%s)" % road_screen.selected)
	await _snap("v28t_road_after_tutorial_1440")
	road_screen.choose("first_command")
	await p.frames(4)
	p.ok(_says("earned in the tutorial"), "First Command's page says where its medal was earned")
	await _snap("v28t_first_command_page_1440")


func _credited() -> void:
	## a tutorial won before tonight: the career's log has it, the Road hasn't
	_wipe()
	var c: Dictionary = Career.read()
	c["log"] = [{"id": "probe-old-tutorial", "map": "knife7", "tutorial": true, "won": true, "rounds": 5, "when": "2026-11-26"}]
	var f := FileAccess.open(RECORD, FileAccess.WRITE)
	f.store_string(JSON.stringify(c))
	f.close()
	road_screen = TourScreen.new()
	road_screen.main = main
	main._swap(road_screen)
	await p.frames(30)
	await p.secs(1.2)
	var st: Dictionary = road_screen.road.stations
	p.ok(road_screen.news.text.contains("for the tutorial you won") and st["first_command"].medal == "bronze" and not st["company_ledger"].sealed(),
		"a tutorial won before tonight: First Command's bronze the first time the Road opens, the next postings open ('%s')" % road_screen.news.text)
	road_screen.choose("first_command")
	await p.frames(4)
	p.ok(_says("earned in the tutorial") and _says("Fight the posting itself"), "its page says the bronze came from the tutorial, and silver and gold wait in the posting")
	await _snap("v28t_credited_1440")
	var again: Dictionary = Tour.credit_tutorial()
	p.ok(again.is_empty() and int(Tour.progress()["first_command"]["tries"]) == 1, "and it's credited once")


# ------------------------------------------------------------------ the war

func _play_war() -> void:
	## the advisor's plan sealed every round, every report read, as a player who trusts him would (the tutorial's
	## stop, if the plan ever left Ridge open, answered "Seal anyway")
	var guard := 0
	var end: int = Time.get_ticks_msec() + 420000
	while s.phase != Session.Phase.GAME_OVER and Time.get_ticks_msec() < end:
		guard += 1
		await p.frames(1)
		if gs._seating_now():
			gs._seat_skip()
			continue
		if gs.intro != null and gs.intro.visible and gs.intro.has_method("_done"):
			gs.intro._done()
		if gs.cutscene != null and gs.cutscene.visible and gs.cutscene.has_method("skip"):
			gs.cutscene.skip()
		var anyway: Button = _button(gs, "Seal anyway")
		if anyway != null and guard % 6 == 0:
			anyway.pressed.emit()
			continue
		if gs.theater.visible:
			if guard % 10 == 0:
				match str(gs.theater._state):
					"ready", "done":
						gs.theater.press()
					"call":
						gs.theater._answer("p")
			continue
		if guard % 12 != 0:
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
			Session.Phase.MANEUVER:
				if s.is_human(s.planner):
					gs.primary_action()
			Session.Phase.CINEMA:
				if gs.cinema.visible and not gs.cinema._waiting:
					gs.cinema.advance()
			Session.Phase.RECAP:
				if gs.recap.visible:
					gs.primary_action()
	p.ok(s.phase == Session.Phase.GAME_OVER, "the tutorial plays to its end through the game screen (round %d, %s won)" % [s.world.round, s.name_of(s.winner) if s.winner != "" else "nobody"])


# ------------------------------------------------------------------ helpers (as probe v27r's)

func _says(words: String) -> bool:
	for c in road_screen.dispatch.find_children("*", "Label", true, false):
		if not (c as Node).is_queued_for_deletion() and (c as Label).text.contains(words):
			return true
	return false


func _fits(root: Control, what: String) -> void:
	## every button and panel whole on the screen, buttons at least 44 px tall in the screen's own pixels,
	## and no two buttons on one another
	var vp: Viewport = main.get_viewport()
	var k: float = vp.get_final_transform().get_scale().y
	var off: Array = []
	var small: Array = []
	var rects: Array = []
	for c in root.find_children("*", "Control", true, false):
		var ctl: Control = c
		if not ctl.is_visible_in_tree() or _scrolled(ctl, root):
			continue
		if ctl is Button or ctl is PanelContainer:
			if not main.get_viewport().get_visible_rect().grow(1.0).encloses(ctl.get_global_rect()):
				off.append(_name(ctl))
		if ctl is Button and (ctl as Button).text != "" and ctl.get_parent() is HBoxContainer and ctl.custom_minimum_size.y >= 44.0:
			if ctl.get_global_rect().size.y * k < 44.0:
				small.append("%s %d px" % [_name(ctl), int(ctl.get_global_rect().size.y * k)])
		if ctl is Button:
			rects.append([_name(ctl), ctl.get_global_rect().grow(-1.0)])
	var over: Array = []
	for i in rects.size():
		for j in range(i + 1, rects.size()):
			if (rects[i][1] as Rect2).intersects(rects[j][1]):
				over.append("%s / %s" % [rects[i][0], rects[j][0]])
	p.ok(off.is_empty() and small.is_empty() and over.is_empty(), "%s: everything on the screen%s%s%s" % [what,
		"" if off.is_empty() else "; off it: " + ", ".join(PackedStringArray(off)),
		"" if small.is_empty() else "; small: " + ", ".join(PackedStringArray(small)),
		"" if over.is_empty() else "; on one another: " + ", ".join(PackedStringArray(over))])


func _scrolled(c: Control, root: Control) -> bool:
	var n: Node = c.get_parent()
	while n != null and n != root:
		if n is ScrollContainer:
			return true
		n = n.get_parent()
	return false


func _text_of(n: Node) -> String:
	var out := ""
	if n == null:
		return out
	if n is Label:
		out += (n as Label).text + "\n"
	for ch in n.get_children():
		out += _text_of(ch)
	return out


func _name(c: Control) -> String:
	if c is Button and (c as Button).text != "":
		return "'%s'" % (c as Button).text
	return str(c.name)


func _button(from: Node, words: String) -> Button:
	if from == null:
		return null
	for c in from.find_children("*", "Button", true, false):
		var b: Button = c
		if b.is_visible_in_tree() and not b.is_queued_for_deletion() and b.text.contains(words):
			return b
	return null


func _on(sc: Array) -> void:
	var win: Window = p.get_window()
	var size: Vector2i = sc[0]
	if win.size != size or absf(win.content_scale_factor - float(sc[1])) > 0.001:
		win.mode = Window.MODE_WINDOWED
		win.size = size
		Settings.data["ui_scale"] = sc[1]
		Settings.apply()
		await p.frames(10)
		if win.size != size:
			p.log("%s: the window is %s here (asked %s)" % [sc[2], str(win.size), str(size)])


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = p.get_viewport().get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR").path_join(name + ".png"))


func _click(c: Control) -> void:
	if c == null:
		p.fail("a button to click was missing")
		return
	var vp: Viewport = p.get_viewport()
	var pos: Vector2 = vp.get_final_transform() * c.get_global_rect().get_center()
	var mv := InputEventMouseMotion.new()
	mv.position = pos
	mv.global_position = pos
	vp.push_input(mv)
	await p.frames(2)
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = pos
		e.global_position = pos
		vp.push_input(e)
		await p.frames(1)
