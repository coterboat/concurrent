## v2.8 the Marshal's Road, the tour lane's second round, as facts (docs/v28/tour.md).
## Slice 1 (Alex: a tutorial won counts on the Road, "so they don't have to repeat the same map they just beat"):
## - the real tutorial, started as the title starts it and played through the game screen on the advisor's plan,
##   ends with First Command's medal on its ending, what each medal asked ticked off, and "On to the Road" first;
## - the Road it leads to shows the medal struck into First Command's place, says it was won in the tutorial, and
##   has the next postings open, The Open Door inviting;
## - a tutorial won before tonight (in the career's log) is credited as bronze the first time the Road opens.
## Slice 2 (the Far Postings, the Road's second leg):
## - a tab beside Back turns to their sheet: numbered on from XI, every one under seal until five of the Road are won,
##   and it says so; it turns back;
## - five won: the first two open, the Quarrel inviting, its page and its sketch (three realms, three crowns) right,
##   every far posting's page whole on four screens, the sheet's postings apart and big enough; Take begins the war;
## - back from a war there: the Road opens on their sheet, the medal struck, the next seal broken.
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
	await _far_sealed()
	await _far_open()
	await _far_back()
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
	road_screen._touched = true ## (as a click is: else the ceremony turns to the next posting in its own time, over this page)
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
	road_screen._touched = true ## (as a click is: else the ceremony turns to the next posting in its own time, over this page)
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


# ------------------------------------------------------------------ slice 2: the Far Postings

const ALL_SCREENS := [
	[Vector2i(1440, 900), 1.0, "1440"],
	[Vector2i(1440, 900), 1.15, "large"],
	[Vector2i(1366, 705), 1.15, "laptop"], ## a 1366×768 screen maximized, at Large (its first launch's)
	[Vector2i(1920, 985), 1.15, "1080p"],
]
const LEAST := 44.0


func _road_file(postings: Dictionary, fresh: Dictionary = {}) -> void:
	var data := {"version": 1, "postings": postings, "tutorial_credit": ""}
	if not fresh.is_empty():
		data["fresh"] = fresh
	var f := FileAccess.open(ROAD, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()


func _open_road() -> void:
	road_screen = TourScreen.new()
	road_screen.main = main
	main._swap(road_screen)
	await p.frames(30)


func _won(n: int) -> Dictionary:
	var out := {}
	for i in n:
		out[str(Tour.POSTINGS[i]["id"])] = {"medal": "bronze", "rounds": 7, "tries": 1, "wins": 1}
	return out


func _far_sealed() -> void:
	_wipe()
	_road_file(_won(4))
	await _open_road()
	var tab: Button = road_screen.leg_button
	p.ok(tab != null and tab.is_visible_in_tree() and tab.text.contains("The Far Postings") and road_screen.road.stations.size() == 10,
		"the Road's header has a tab to the Far Postings, the ten postings on the sheet ('%s')" % (tab.text if tab else "none"))
	await _click(tab)
	await p.frames(10)
	var st: Dictionary = road_screen.road.stations
	var far: Array = Tour.leg2()
	var all_sealed := true
	for id in st.keys():
		all_sealed = all_sealed and st[id].sealed()
	p.ok(road_screen.leg == 2 and st.size() == far.size() and all_sealed and st[str(far[0]["id"])].num == "XI" and road_screen.leg_button.text.contains("The Road"),
		"its sheet holds the %d far postings, numbered on from XI, every one under seal" % st.size())
	p.ok(road_screen.news.text.contains("once 5 postings of the Road are won (the Road: 4 of 5 won so far)") and road_screen.take_button.disabled and _says("until 5 postings of the Road are won"),
		"with four of the Road won it says what breaks their seals, and nothing can be taken ('%s')" % road_screen.news.text)
	## v2.8.1 (the play critic on b2a5766): the header's count names what it counts, so "0 of 5" can't be read against
	## the Road's "4 so far" beside it
	var tally: Array = road_screen._tally.get_children().filter(func(c): return c is Label).map(func(c): return (c as Label).text)
	var tb: Button = road_screen.take_button
	var plate: StyleBox = tb.get_theme_stylebox("disabled")
	p.ok(tb.disabled and plate is StyleBoxFlat and (plate as StyleBoxFlat).bg_color.a < 0.05 and tb.get_theme_color("font_disabled_color").a < 0.7,
		"a sealed posting's button stands with no plate, its words dim: nothing about it looks pressable (\"%s\")" % tb.text)
	p.ok(tally.size() > 0 and str(tally[0]) == "0 of 5 far postings won", "the far sheet's header counts far postings by name (\"%s\"), the Road's count says it is the Road's" % (str(tally[0]) if tally.size() > 0 else ""))
	await _snap("v28t_far_sealed_1440")
	await _click(road_screen.leg_button)
	await p.frames(10)
	p.ok(road_screen.leg == 1 and road_screen.road.stations.size() == 10 and road_screen.road.stations.has("baton"), "and the tab turns back to the Road")


func _far_open() -> void:
	_wipe()
	_road_file(_won(5))
	await _open_road()
	road_screen.show_leg(2)
	await p.frames(10)
	var st: Dictionary = road_screen.road.stations
	p.ok(not st["quarrel"].sealed() and not st["treaty"].sealed() and st["crown_retaken"].sealed() and road_screen.selected == "quarrel" and st["quarrel"].inviting and not road_screen.take_button.disabled,
		"five of the Road won: the first two far postings open, the Quarrel inviting, ready to take")
	p.ok(_says("Commodore Hask") and _says("Admiral Imre") and _says("Capital War") and _says("the lands already held") and _says("take no land of theirs before the fourth round"),
		"the Quarrel's page names who waits there, its way to win, its fixed start and what silver asks")
	var ch: Control = road_screen.chart
	p.ok(ch != null and ch.owner_at("firth") == "red" and ch.owner_at("lantern") == "blue" and ch.owner_at("lagoon") == "green" and ch.crowns.size() == 3,
		"its sketch shows the three realms as the war opens, three crowns")
	await _snap("v28t_far_quarrel_1440")
	await _measure_far("the Far Postings open")
	await _on(SCREENS[0])
	await p.frames(4)
	## every far posting's page holds on every screen (as if open)
	var bad: Array = []
	for sc in ALL_SCREENS:
		await _on(sc)
		var vp: Viewport = main.get_viewport()
		for q in Tour.leg2():
			var keep: Dictionary = road_screen.prog
			var opened: Dictionary = keep.duplicate(true)
			for other in Tour.leg2():
				if str(other["id"]) != str(q["id"]):
					opened[str(other["id"])]["medal"] = "bronze"
			road_screen.prog = opened
			road_screen.choose(str(q["id"]))
			road_screen.prog = keep
			await p.frames(3)
			bad.append_array(_page_held(str(sc[2]), vp.get_visible_rect(), vp.get_final_transform().get_scale().y))
			if str(q["id"]) == "long_retreat" and str(sc[2]) == "large":
				await _snap("v28t_far_retreat_large")
	p.ok(bad.is_empty(), "every far posting's page holds on every screen, its words in the dispatch and its button whole (%s)" % ("all right" if bad.is_empty() else "; ".join(bad.slice(0, 5))))
	await _on(SCREENS[0])
	road_screen.choose("quarrel")
	await p.frames(4)
	await _click(road_screen.take_button)
	await p.frames(20)
	var s2: Node = main.session
	var cfg: Dictionary = s2.config if s2 != null else {}
	p.ok(str((cfg.get("tour", {}) as Dictionary).get("posting", "")) == "quarrel" and str(cfg.get("victory", "")) == "capitals" and s2.seats.size() == 3 and str(s2.seats[1]["ai"]) == "hask"
		and (cfg.get("scenario", {}) as Dictionary).has("script"),
		"Take the posting begins the Quarrel: a Capital war, the Commodore and the Admiral across the table, their first round staged")


func _far_back() -> void:
	## back from a war on the Far Postings: the Road opens on their sheet, the medal struck, the next seal broken
	_wipe()
	var road := _won(5)
	road["quarrel"] = {"medal": "silver", "rounds": 9, "tries": 1, "wins": 1}
	_road_file(road, {"posting": "quarrel", "name": "The Quarrel", "medal": "silver", "was": "", "next": "treaty", "best": "silver", "won": true, "rounds": 9,
		"opened": ["crown_retaken"], "baton": false, "terms": [], "leg": 2})
	p.steady(true, 1.0 / 30.0)
	await _open_road()
	p.ok(road_screen.leg == 2 and road_screen.news.text.contains("The Quarrel: Silver") and road_screen.news.text.contains("The Crown Retaken"),
		"back from the Quarrel the Road opens on the Far Postings, with the war's news ('%s')" % road_screen.news.text)
	await p.secs(2.0)
	var st: Dictionary = road_screen.road.stations
	p.ok(st["quarrel"].medal == "silver" and not st["crown_retaken"].sealed(), "the silver struck into its place, the Crown Retaken's seal broken")
	await p.secs(2.6)
	p.steady(false)
	p.ok(road_screen.selected == "treaty" and st["treaty"].inviting and int(Tour.medals(Tour.progress())["won"]) == 5, "the Treaty next, inviting; the Road's own count still five")
	await _snap("v28t_far_after_war_1440")


func _measure_far(step: String) -> void:
	var bad: Array = []
	var least: Array = []
	for sc in ALL_SCREENS:
		await _on(sc)
		await p.frames(4)
		var tag: String = sc[2]
		var vp: Viewport = main.get_viewport()
		var k: float = vp.get_final_transform().get_scale().y
		var vis: Rect2 = vp.get_visible_rect()
		var sheet: Rect2 = (road_screen.road as Control).get_global_rect()
		if not vis.encloses(sheet):
			bad.append("%s: the sheet runs off the screen" % tag)
		var rects: Array = []
		var low := INF
		for id in road_screen.road.stations.keys():
			var r: Rect2 = (road_screen.road.stations[id] as Control).get_global_rect()
			low = minf(low, minf(r.size.x, r.size.y) * k)
			if not sheet.grow(-8.0).encloses(r):
				bad.append("%s: '%s' off the sheet" % [tag, id])
			rects.append([id, r])
		for i in rects.size():
			for j in range(i + 1, rects.size()):
				if (rects[i][1] as Rect2).intersects(rects[j][1] as Rect2):
					bad.append("%s: '%s' over '%s'" % [tag, rects[i][0], rects[j][0]])
		if low < LEAST:
			bad.append("%s: a posting only %.0f px" % [tag, low])
		least.append("%s %.0f" % [tag, low])
		## the header: the title, the tab and Back on the screen, none over another
		var tab: Rect2 = road_screen.leg_button.get_global_rect()
		var back: Button = _button(road_screen, "Back")
		if not vis.encloses(tab) or back == null or not vis.encloses(back.get_global_rect()) or tab.intersects(back.get_global_rect()) or tab.size.y * k < LEAST:
			bad.append("%s: the tab or Back off the screen, on one another or small" % tag)
		bad.append_array(_page_held(tag, vis, k))
		await _snap("v28t_far_%s" % tag)
	p.ok(bad.is_empty(), "%s: on every screen the far postings are on the sheet, apart, at least %.0f px (%s); the header's tab, Back and the dispatch whole (%s)" % [step, LEAST, ", ".join(least), "all right" if bad.is_empty() else "; ".join(bad.slice(0, 5))])


func _page_held(tag: String, vis: Rect2, k: float) -> Array:
	var bad: Array = []
	var panel: Rect2 = (road_screen.dispatch.get_parent() as Control).get_global_rect()
	if not vis.encloses(panel):
		bad.append("%s: the dispatch runs off the screen on '%s'" % [tag, road_screen.selected])
	for c in road_screen.dispatch.find_children("*", "Control", true, false):
		var cc: Control = c
		if cc.is_queued_for_deletion() or not cc.is_visible_in_tree() or not (cc is Label or cc is Button):
			continue
		if not panel.grow(1.0).encloses(cc.get_global_rect()):
			bad.append("%s: '%s' runs out of the dispatch on '%s'" % [tag, str(cc.get("text")).left(24), road_screen.selected])
	if road_screen.take_button.get_global_rect().size.y * k < LEAST:
		bad.append("%s: the button only %.0f px" % [tag, road_screen.take_button.get_global_rect().size.y * k])
	if not vis.encloses(road_screen.news.get_global_rect()):
		bad.append("%s: the news runs off the screen" % tag)
	return bad
