## v2.7 the shell: everything a player touches before and between wars (docs/v27/shell.md), as facts:
## 1. the title's two new doors (the Marshal's Road, the service record) are there only when their
##    screens are in the build, and the title is laid for the eye: one button lit (the saved war, or a
##    first-timer's tutorial), the Road the largest thing in the column, the version in a corner
## 2. screens arrive: the one being left fades over the one arriving, which takes a click from its first
##    frame; no fade with Films set to still paintings, and none under a probe that doesn't ask
## 3. the game's questions are one dialog: answers in a column, the safe one first and lit, Enter gives
##    the lit one, Esc closes with none; the war's pause menu and its unplaced recruits too
## 4. the setup screen names the way to win, and two seats can't be the same AI commander
## 5. How to Play has its v2.7 pages, every page fits, and the two paintings nobody used are used
## 6. the title carries no dedication (Alex: "keep it like a normal game")
## and every screen here fits 1440×900, Large text (1252×783) and a 1366×768 laptop.
##   SHOT_DIR=/dir ./scripts/shot.sh v27s
extends RefCounted

const Career := preload("res://game/core/career.gd")
const Session := preload("res://game/core/session.gd")
const Style := preload("res://game/core/style.gd")
const TitleScreen := preload("res://game/ui/title_screen.gd")
const SetupScreen := preload("res://game/ui/setup_screen.gd")
const HowToScreen := preload("res://game/ui/howto_screen.gd")
const GameScreen := preload("res://game/ui/game_screen.gd")
const ConfirmDialog := preload("res://game/ui/confirm.gd")
const Rules := preload("res://game/core/rules.gd")

const SAVE := "user://v27s_savegame.json" ## (user:// is every worktree's: a save of this probe's own)
const NOWHERE := "res://tools/shots/v27s_no_such_screen.gd"
const STUB_TOUR := "res://tools/shots/v27s_stub_tour_screen.gd" ## (conjured below: no such files)
const STUB_RECORD := "res://tools/shots/v27s_stub_record_screen.gd"
const STUB_DATA := "res://tools/shots/v27s_stub_tour_data.gd"
const STUB_FRESH := "res://tools/shots/v27s_stub_tour_fresh.gd" ## (v2.8: a Road not begun, so the tutorial is still to win)
## [the window as the game gets it, its text size, a name]
const SCREENS := [
	[Vector2i(1440, 900), 1.0, "1440"],
	[Vector2i(1440, 900), 1.15, "large"],
	[Vector2i(1366, 705), 1.15, "laptop"],
]
const LEAST := 44.0 ## the least a button stands on the title and in a dialog, in the screen's own pixels

var p
var main: Control
var _kept: Array = [] ## the conjured scripts (the cache holds no reference of its own)


var _career_was := ""


func run(probe) -> void:
	p = probe
	if OS.get_cmdline_user_args().has("--gl-dialog"):
		await _gl_child()
		return
	Session.SAVE_PATH = SAVE
	_no_save()
	## (v2.8.5: a war seen through takes the tutorial off the first door, so a first launch reads a career of nobody's,
	## not the one the machine running the probe has; the path is never written: no war is seen through here)
	_career_was = Career.PATH
	Career.PATH = "user://probe_career_v27s_none.json"
	Settings.data["speed"] = "fast"
	Settings.data["battles"] = "off"
	Settings.data["seen_tutorial"] = false
	Settings.data["last_setup"] = {}
	_conjure()
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().min_size = Vector2i(200, 200)
	await _doors()
	p.lap("the doors")
	await _eye()
	p.lap("the title's eye")
	await _arrive()
	p.lap("screens arrive")
	await _questions()
	p.lap("the questions")
	await _pause()
	p.lap("the war's questions")
	await _setup()
	p.lap("the setup screen")
	await _howto()
	p.lap("How to Play")
	await _fits()
	p.lap("every screen fits")
	_gl()
	p.lap("on OpenGL")
	_no_save()
	Career.PATH = _career_was
	p.log("v27s probe done")


# ------------------------------------------------------------------ 1. the doors

func _doors() -> void:
	## shut: neither screen in the build
	main.tour_path = NOWHERE
	main.record_path = NOWHERE
	main.tour_data = NOWHERE
	await _title()
	var t: Control = main.current
	p.ok(_button(t, "Marshal's Road") == null and _button(t, "Service Record") == null and t.road_button == null and t.record_button == null,
		"without their screens in the build the title shows no Road and no Service Record (%s)" % ", ".join(_words(t)))
	await _snap("v27s_title_no_doors")
	## this build, as it stands
	main.tour_path = main.TOUR_SCREEN
	main.record_path = main.RECORD_SCREEN
	await _title()
	t = main.current
	var has_t: bool = ResourceLoader.exists(main.TOUR_SCREEN)
	var has_r: bool = ResourceLoader.exists(main.RECORD_SCREEN)
	p.ok((t.road_button != null) == has_t and (t.record_button != null) == has_r,
		"in this build: tour_screen.gd %s and the Road %s; service_record.gd %s and the record %s" % [
			"is here" if has_t else "isn't here", "is offered" if t.road_button != null else "isn't", "is here" if has_r else "isn't here", "is offered" if t.record_button != null else "isn't"])
	## open: both screens there (two stand-ins, as the contract describes them)
	main.tour_path = STUB_TOUR
	main.record_path = STUB_RECORD
	main.tour_data = STUB_DATA
	await _title()
	t = main.current
	p.ok(_button(t, "The Marshal's Road") == t.road_button and t.road_button != null and _button(t, "Service Record") == t.record_button and t.record_button != null,
		"with their screens in the build both doors are on the title (%s)" % ", ".join(_words(t)))
	await _click(t.road_button)
	await p.frames(6)
	p.ok(main.current.get_script() == load(STUB_TOUR) and main.current.get("main") == main, "the Road's door opens tour_screen.gd, and hands it main")
	await _click(_button(main.current, "Back"))
	await p.frames(6)
	p.ok(main.current.get_script() == TitleScreen, "and it comes back by main.show_title()")
	await _click(main.current.record_button)
	await p.frames(6)
	p.ok(main.current.get_script() == load(STUB_RECORD), "the Service Record's door opens service_record.gd")
	await _click(_button(main.current, "Back"))
	await p.frames(6)


# ------------------------------------------------------------------ 1 and 6. where the eye lands

func _eye() -> void:
	## a first launch: nothing saved, the tutorial never played (v2.8: the Road not begun, so the tutorial is
	## still to win)
	main.tour_data = STUB_FRESH
	Settings.data["seen_tutorial"] = false
	await _title()
	var t: Control = main.current
	var col: Array = _column(t)
	p.ok(t.primary != null and t.primary.text == "First time? Play the Tutorial" and col[0] == t.primary and _is_lit(t.primary) and _lit_count(t) == 1,
		"a first launch: the tutorial is the first button and the one lit (%s)" % ", ".join(_words(t)))
	await _snap("v27s_title_first_launch")
	## the Road's card: the largest thing in the column, its postings read from the tour's own file
	var tallest: Button = col[0]
	for b in col:
		if (b as Button).size.y > tallest.size.y:
			tallest = b
	var line: String = TitleScreen.road_line(TitleScreen.road_state(STUB_DATA))
	var pips: Array = t.road_button.find_children("*", "Control", true, false).filter(func(c): return c.get("posts") != null)
	p.ok(tallest == t.road_button and line == "3 of 10 won. Next: The Fourth Posting." and pips.size() == 1 and (pips[0].posts as Array).size() == 10,
		"the Road is the tallest button in the column (%d px), says where the player stands (\"%s\") and shows its %d postings" % [int(t.road_button.size.y), line, (pips[0].posts as Array).size() if pips.size() == 1 else 0])
	p.ok(TitleScreen.road_line({}) != "" and TitleScreen.road_state(NOWHERE).is_empty() and TitleScreen.road_line({"postings": [{}, {}], "won": 0}).begins_with("Two postings")
		and TitleScreen.road_line({"postings": [{}, {}], "won": 2}).begins_with("Every posting won"),
		"the card has words for a Road not begun (\"%s\"), one finished, and a tour file that isn't there (\"%s\")" % [TitleScreen.road_line({"postings": [{}, {}], "won": 0}), TitleScreen.road_line({})])
	## the corners: the version and the credit in one; no dedication (Alex: "don't address him directly just
	## keep it like a normal game")
	var credit: Label = t.get_node_or_null("Credit")
	var vis: Rect2 = main.get_viewport().get_visible_rect()
	var dad: Array = t.find_children("*", "Label", true, false).filter(func(l): return (l as Label).text.containsn("dad") or (l as Label).text.containsn("dedicat"))
	p.ok(t.get_node_or_null("Dedication") == null and not "DEDICATION" in (load("res://game/ui/title_screen.gd") as Script).get_script_constant_map() and dad.is_empty(),
		"the title carries no dedication: no line speaks to anyone by name (%s)" % (", ".join(dad.map(func(l): return "\"%s\"" % l.text)) if not dad.is_empty() else "none found"))
	## B-024: the corner says the build's own version (285fa05: project.godot's, which test_v29d holds to the CHANGELOG)
	p.ok(credit != null and credit.text.begins_with("v%s " % str(ProjectSettings.get_setting("application/config/version", "?"))) and credit.text.contains("Ludo.ai") and vis.encloses(credit.get_global_rect()) and t.credits_button.get_global_rect().end.x > vis.size.x - 60.0 and credit.get_global_rect().end.x > t.credits_button.position.x - 40.0,
		"the version is in the corner with the credit, the credits page beside it (v2.11): \"%s\"" % (credit.text if credit else "none"))
	## a war is saved: Continue is lit, the first-timer's tutorial stands under it unlit
	await _save_a_war()
	await _title()
	t = main.current
	col = _column(t)
	p.ok(t.primary != null and t.primary.text.begins_with("Continue") and t.primary.text.contains("round") and col[0] == t.primary and _is_lit(t.primary) and _lit_count(t) == 1
		and _button(t, "First time? Play the Tutorial") != null and not _is_lit(_button(t, "First time? Play the Tutorial")),
		"a war saved: Continue is first and lit (\"%s\"), the tutorial under it unlit" % (t.primary.text if t.primary else "none"))
	await _snap("v27s_title_war_saved")
	## a returning player with nothing saved, the tutorial won (v2.8: the Road's First Command earned): the Road is
	## the lit door, first in the column (its plate lit, its own words still drawn by the card), New War under it,
	## the tutorial among the small ones (v28s has the rest of v2.8's lit door)
	_no_save()
	Settings.data["seen_tutorial"] = true
	main.tour_data = STUB_DATA
	await _title()
	t = main.current
	col = _column(t)
	p.ok(t.primary == t.road_button and col[0] == t.road_button and t.road_button.has_theme_stylebox_override("normal") and t.road_button.get_theme_color("font_color").a == 0.0
		and (col[1] as Button).text == "New War" and _button(t, "Tutorial") != null and _button(t, "First time?") == null and _lit_count(t) == 0,
		"the tutorial won and nothing saved: the Road is first and lit, New War under it (%s)" % ", ".join(_words(t)))
	await _snap("v27s_title_returning")


# ------------------------------------------------------------------ 2. screens arrive

func _arrive() -> void:
	## a probe that doesn't ask sees no fade (every other probe's screenshots are of whole screens)
	await _title()
	main.show_setup()
	p.ok(main._veil == null, "under a probe that doesn't ask, a screen cuts to the next as before")
	main.probe_transitions = true
	await _title()
	var title: Control = main.current
	## New War, and a click on the setup screen's Back before the fade is half done
	await _click(_button(title, "New War"), 0)
	var setup: Control = main.current
	var veil: Control = main._veil
	p.ok(setup.get_script() == SetupScreen and veil != null and is_instance_valid(veil) and veil.mouse_filter == Control.MOUSE_FILTER_IGNORE and veil.modulate.a > 0.9
		and veil.get_index() > setup.get_index(),
		"New War: the setup screen is there at once, whole, under a picture of the title that takes no click (the picture's alpha %.2f)" % (veil.modulate.a if veil != null and is_instance_valid(veil) else -1.0))
	## the fade on its way (on the slowest box, one frame of a tenth of a second: about 0.7)
	var guard := 0
	while is_instance_valid(veil) and veil.modulate.a > 0.9 and guard < 240:
		guard += 1
		await p.frames(1)
	var mid: float = veil.modulate.a if is_instance_valid(veil) else -1.0
	var slid: float = veil.position.x if is_instance_valid(veil) else 0.0
	_click_now(_button(setup, "Back")) ## (pressed and let go within this frame, the picture as it was measured)
	p.ok(mid > 0.2 and mid <= 0.9 and slid < -1.0 and main.current.get_script() == TitleScreen,
		"a click on Back with the title's picture still over it (alpha %.2f, slid %.0f px left) lands: the fade never eats a click" % [mid, slid])
	await _snap("v27s_arrive_mid")
	p.ok(main.current.fade_in == false and main.current.modulate.a == 1.0 and main._veil != null and main._veil != veil,
		"the title arrives whole under the setup screen's picture (it comes up out of the dark only at a launch)")
	## (the run of 10 Dec) counted with the game's time held to a 60th a frame: the picture takes its age a frame at a
	## time (at most a tenth of a second each), so on a box drawing 20 frames a second its 0.28 s went in 5 frames and
	## "at least 8" was a count of this box's speed, not of the fade. Held to a 60th, a fade that is there at all takes
	## ARRIVE_SECS * 60 frames on any box, and one cut in a frame (or none) still takes one or two
	p.steady(true)
	var t0: int = Time.get_ticks_msec()
	var frames := 0
	while main._veil != null and is_instance_valid(main._veil) and frames < 240:
		frames += 1
		await p.frames(1)
	var took: float = (Time.get_ticks_msec() - t0) / 1000.0
	p.steady(false)
	p.ok(frames < 240 and frames >= int(main.ARRIVE_SECS * 60.0 * 0.5) and main.get_children().filter(func(c): return c is TextureRect).is_empty(),
		"the fade is over in %d frames at a 60th of the game's time each (%.2f s here; %.2f s of the game's time), and the picture is gone" % [frames, took, main.ARRIVE_SECS])
	## into a war: longer, toward the map
	main.start_game(_war("res://maps/knife7.json", 2))
	var gs: Control = main.current
	veil = main._veil
	p.ok(gs.get_script() == GameScreen and veil != null and veil.secs == main.WAR_SECS and veil.grow > 0.0, "into a war the picture goes more slowly (%.2f s) and toward the map" % (veil.secs if veil else 0.0))
	await p.frames(8)
	await _snap("v27s_arrive_war")
	await p.secs(0.8)
	p.ok(not is_instance_valid(veil), "and is gone, the war under it")
	gs.intro._done()
	## Films set to still paintings: no motion here either
	var motion: String = str(Settings.data["motion"])
	Settings.data["motion"] = "off"
	main.show_title()
	p.ok(main._veil == null and main.current.fade_in, "with Films set to still paintings a screen cuts to the next")
	Settings.data["motion"] = motion
	main.probe_transitions = false
	await p.frames(4)


# ------------------------------------------------------------------ 3. the questions

func _questions() -> void:
	## a new war over a saved one, asked from the title
	await _save_a_war()
	await _title()
	var before: String = FileAccess.get_file_as_string(SAVE)
	var started: Array = [0]
	var ask := func(): main.new_war(func(): started[0] += 1)
	ask.call()
	await p.frames(10)
	var q: Control = _question(main)
	p.ok(q != null and q.title == "Start a new war?" and _in_column(q.buttons) and (q.buttons[0] as Button).text == "Keep my war" and q.lit == 0 and _is_lit(q.buttons[0]) and not _is_lit(q.buttons[1]),
		"a new war over a saved one: the answers stand in a column, Keep my war first and lit (%s)" % ", ".join(q.buttons.map(func(b): return b.text) if q else []))
	await _snap("v27s_question_new_war")
	await p.secs(0.5)
	await _key(KEY_ENTER)
	p.ok(_question(main) == null and started[0] == 0, "Enter gives the lit answer: the war is kept")
	ask.call()
	_key_now(KEY_ENTER)
	_key_now(KEY_SPACE)
	await p.frames(2)
	p.ok(_question(main) != null and started[0] == 0, "an Enter or a Space in the question's first moment answers nothing (a key still coming down from the battles)")
	await _key(KEY_ESCAPE)
	p.ok(_question(main) == null and started[0] == 0 and FileAccess.get_file_as_string(SAVE) == before, "Esc closes it with no answer given: the war is kept, the save untouched")
	ask.call()
	await p.secs(0.5)
	await _key(KEY_DOWN)
	q = _question(main)
	p.ok(q != null and q.lit == 1 and _is_lit(q.buttons[1]) and not _is_lit(q.buttons[0]), "the down arrow moves the light to Start the new war")
	await _key(KEY_ENTER)
	p.ok(_question(main) == null and started[0] == 1, "and Enter there starts it")
	## the mouse moves the light too, and a click answers
	ask.call()
	await p.secs(0.2)
	q = _question(main)
	await _point(q.buttons[1])
	var lit_by_mouse: int = q.lit
	await _click(q.buttons[0])
	p.ok(lit_by_mouse == 1 and _question(main) == null and started[0] == 1, "the mouse moves the light as it points, and a click on Keep my war keeps it")
	## a question that lays out its own card (the tutorial's stop, the walk-in warning) answers the same way:
	## ConfirmDialog.answers() over its row lights the safe answer, and Enter gives it
	var said: Array = []
	var stop := PanelContainer.new()
	var row := HBoxContainer.new()
	stop.add_child(row)
	var row_b: Array = []
	for w in ["Hold Ridge", "Seal anyway", "Go back"]:
		var word: String = w
		var b: Button = Style.button(word, func(): said.append(word), 0, 19)
		row.add_child(b)
		row_b.append(b)
	main.add_child(stop)
	ConfirmDialog.answers(stop, row_b)
	await p.frames(2)
	var first_lit: bool = ConfirmDialog.lit_answer(stop) == row_b[0] and _is_lit(row_b[0]) and not _is_lit(row_b[1]) and not _is_lit(row_b[2])
	_key_now(KEY_ENTER)
	await p.frames(2)
	var early: int = said.size()
	await p.secs(0.45)
	await _key(KEY_RIGHT)
	var moved: bool = ConfirmDialog.lit_answer(stop) == row_b[1] and not _is_lit(row_b[0])
	await _key(KEY_LEFT)
	await _key(KEY_ENTER)
	p.ok(first_lit and early == 0 and moved and said == ["Hold Ridge"],
		"a card's own row of answers, through ConfirmDialog.answers(): the safe one first and lit, the arrows move the light, Enter gives the lit one (not in its first moment) (%s)" % ", ".join(said))
	stop.queue_free()
	await p.frames(2)


func _pause() -> void:
	## the war's own questions are the same dialog: the pause menu, and recruits left unplaced
	main.start_game(_war("res://maps/known24.json", 3))
	await p.frames(10)
	var s: Node = main.session
	var gs: Control = main.current
	gs.intro._done()
	var guard := 0
	while guard < 2000 and s.phase != Session.Phase.PLANNING:
		guard += 1
		if s.phase == Session.Phase.OPENING and s.is_human(s.planner):
			s.auto_deploy()
			s.lock()
		await p.frames(2)
	await p.frames(20)
	gs.open_menu()
	await p.frames(10)
	var q: Control = gs._modal
	var words: Array = q.buttons.map(func(b): return b.text) if q != null and q.get_script() == ConfirmDialog else []
	p.ok(words == ["Resume", "How to play", "Settings", "Quit to title", "Quit game"] and _in_column(q.buttons) and _is_lit(q.buttons[0]) and q.title == "Paused",
		"the pause menu is the game's dialog: its answers in a column, Resume first and lit (%s)" % ", ".join(words))
	var kick: Array = q.find_children("*", "Label", true, false).filter(func(l): return (l as Label).text.contains("KNOWN WORLD"))
	p.ok(kick.size() == 1 and (kick[0] as Label).text.contains("ROUND 1"), "it says which war is paused: \"%s\"" % ((kick[0] as Label).text if kick.size() == 1 else "nothing"))
	await _snap("v27s_pause")
	await _key(KEY_ENTER, true)
	p.ok(gs._modal == q and s.plan_step == "reinforce", "ctrl-enter (the war's seal) answers nothing and seals nothing behind it")
	await _key(KEY_ESCAPE)
	p.ok(gs._modal == null and main.current == gs, "Esc closes the pause menu: back in the war")
	var presses := 0
	while gs._modal == null and presses < 5:
		presses += 1 ## (Esc first puts away a drawer or a picked land, as it always has)
		await _key(KEY_ESCAPE)
	await p.secs(0.5)
	p.ok(gs._modal != null and gs._modal != q, "Esc again opens it (%d presses: one for each thing open before it)" % presses)
	await _key(KEY_ENTER)
	p.ok(gs._modal == null and main.current == gs, "and Enter there is Resume")
	## recruits unplaced: the question the dial asks
	gs.begin_orders()
	await p.secs(0.5)
	q = gs._modal
	words = q.buttons.map(func(b): return b.text) if q != null and q.get_script() == ConfirmDialog else []
	p.ok(words == ["Place them for me", "On to the orders", "Go back"] and q.has_meta("planning") and s.placeable_left() > 0, "recruits unplaced: %s (%s)" % [q.title if q else "no question", ", ".join(words)])
	await _snap("v27s_unplaced")
	await _key(KEY_ESCAPE)
	p.ok(gs._modal == null and s.plan_step == "reinforce" and s.placeable_left() > 0, "Esc is Go back: still placing, nothing placed for him")
	gs.begin_orders()
	await p.secs(0.5)
	await _key(KEY_ENTER)
	p.ok(gs._modal == null and s.plan_step == "orders" and s.placeable_left() == 0, "Enter is the lit answer, Place them for me: every recruit placed, on to the orders")
	## a knocked-out player's ways on (the war lane's three, each with a line of what it does, and the menu)
	gs._confirm("Dad has fallen", "The war goes on without you. Captain Oren and Governor Quill fight on.", _ways_on())
	await p.frames(10)
	q = gs._modal
	var tall: bool = q != null and q.buttons.size() == 4 and (q.buttons[0] as Control).size.y >= q.LINED_H - 1 and (q.buttons[3] as Control).size.y >= q.BTN_H - 1
	p.ok(_in_column(q.buttons) and (q.buttons[0] as Button).text == "Watch on" and q.is_lit(0) and not q.is_lit(1) and tall,
		"four ways on, three of them with a line of what they do, stand in one column, Watch on first and lit")
	await _key(KEY_DOWN)
	p.ok(q.is_lit(1) and not q.is_lit(0), "the down arrow lights See how it ends, its name in gold")
	await _snap("v27s_defeat")
	await _key(KEY_ESCAPE)
	## and out by the pause menu's own button
	gs.open_menu()
	await p.frames(10)
	await _click(_button(gs, "Quit to title"))
	await p.frames(6)
	p.ok(main.current.get_script() == TitleScreen and _button(main.current, "Continue") != null, "Quit to title, by a click: the title, the war on its Continue")


# ------------------------------------------------------------------ 4. the setup screen

func _setup() -> void:
	## a setup saved with two seats the same AI commander (as v2.6 let it be)
	var Ai: Script = load("res://engine/ai.gd")
	Settings.data["last_setup"] = {"map": "res://maps/world30.json", "length": "standard", "timer": 0, "rules": Rules.values_of("standard"), "seats": [
		{"kind": "human", "name": "Dad", "ai": ""},
		{"kind": "ai", "name": "Captain Oren", "ai": "oren"},
		{"kind": "ai", "name": "Captain Oren", "ai": "oren"},
		{"kind": "ai", "name": "Governor Quill", "ai": "quill"},
		{"kind": "human", "name": "Alex", "ai": ""}]}
	main.show_setup()
	await p.frames(12)
	var st: Control = main.current
	var ais: Array = st.seats.filter(func(x): return str(x["kind"]) == "ai").map(func(x): return str(x["ai"]))
	var names: Array = st.seats.map(func(x): return str(x["name"]))
	p.ok(ais.size() == 3 and ais[0] == "oren" and ais[1] != "oren" and ais[2] == "quill" and names[2] == str(Ai.COMMANDERS[ais[1]]["name"]),
		"a setup saved with Captain Oren in two seats opens with the second given a commander of his own (%s)" % ", ".join(names))
	## each seat's list: a commander already at the table can't be picked
	var whos: Array = st.find_children("*", "OptionButton", true, false).filter(func(o): return (o as OptionButton).get_item_text(0) == "Human at this computer")
	var blocked: Array = []
	for o in whos:
		var ob: OptionButton = o
		var off: Array = []
		for i in range(1, ob.item_count):
			if ob.is_item_disabled(i):
				off.append(ob.get_item_text(i).get_slice("  (", 0))
		blocked.append(off)
	var fair: bool = whos.size() == 5
	for i in whos.size():
		var mine: String = str(st.seats[i]["ai"])
		var want: Array = []
		for s2 in st.seats:
			if str(s2["kind"]) == "ai" and str(s2["ai"]) != mine:
				want.append(str(Ai.COMMANDERS[str(s2["ai"])]["name"]))
		want.sort()
		var got: Array = (blocked[i] as Array).duplicate()
		got.sort()
		fair = fair and got == want
	p.ok(fair, "every seat's list greys out the commanders the other seats hold, and only those (Dad's: %s)" % ", ".join(blocked[0] if not blocked.is_empty() else []))
	## the way to win, in words, under the Rules row
	var line: Label = st._win_line
	p.ok(line != null and line.is_visible_in_tree() and line.text.begins_with("To win:") and line.text.contains("Lead on points") and line.text.contains("80%"),
		"the setup says how this war is won: \"%s\"" % (line.text if line else "no line"))
	## both new ways are won by a claim held a round; a Capital war's crowns counted for this table
	var said_crowns: Array = []
	for n in [2, 3, 4, 5]:
		said_crowns.append(SetupScreen.win_words({"victory": "capitals"}, "standard", n))
	var cap_ok: bool = str(said_crowns[0]).contains("both crowns") and str(said_crowns[1]).contains("all three crowns") \
		and str(said_crowns[2]).contains("three of the four crowns") and str(said_crowns[3]).contains("three of the five crowns")
	cap_ok = cap_ok and said_crowns.all(func(s): return str(s).contains("hold them a round") and str(s).contains("one round to stop you") and str(s).contains("most crowns at the last round") and str(s).ends_with("80% of the map, or standing alone, still wins at once."))
	var ord_words: String = SetupScreen.win_words({"victory": "orders"}, "standard", 4)
	var endless: String = SetupScreen.win_words({"victory": "capitals"}, "conquest", 4)
	## (the rules lane's RV-008: an order completed in the last round wins too, unless a claim has already stood its
	## round; and the map ends every war first, whichever way it's won)
	p.ok(cap_ok and ord_words.contains("secret order") and ord_words.contains("keep it a round") and ord_words.contains("In the last round, carrying it out is enough, unless a claim already stands. Otherwise points.")
		and ord_words.ends_with("still wins at once.")
		and endless.contains("No round limit") and not endless.contains("last round") and endless.ends_with("still wins at once.") and SetupScreen.win_words({}, "conquest").contains("No round limit"),
		"and words for a Capital war, its crowns counted for the table (\"%s\"), Secret orders (\"%s\") and a war with no round limit (\"%s\")" % [said_crowns[2], ord_words, endless])
	## the setup's count is the engine's (engine/victory.gd crowns_needed, on a world of n crowns)
	if ResourceLoader.exists("res://engine/victory.gd"):
		var victory: GDScript = load("res://engine/victory.gd")
		var types: GDScript = load("res://engine/types.gd")
		var counts: Array = []
		var same := true
		for n in range(2, 7):
			var w: RefCounted = types.World.new()
			for i in n:
				var ps: RefCounted = types.PlayerState.new()
				ps.capital = "land%d" % i
				w.players["p%d" % i] = ps
			var need: int = victory.crowns_needed(w)
			counts.append("%d of %d" % [need, n])
			same = same and need == SetupScreen.crowns_needed(n)
		p.ok(same, "the setup counts a Capital war's crowns as the engine does (%s)" % ", ".join(counts))
	var rule_here: bool = not Rules.rule("victory").is_empty()
	var picks: Array = []
	for i in st._rules_pick.item_count:
		picks.append(st._rules_pick.get_item_text(i))
	p.ok(picks.size() == Rules.PRESET_ORDER.size() + 1, "the Rules row offers every preset rules.gd has%s (%s)" % ["" if rule_here else " (the ways to win aren't in this build's rules.gd yet)", ", ".join(picks)])
	## the line under the Rules row: a sentence for a preset, the list only for Custom (Dad's first hour)
	var said: Array = []
	var plain := true
	for pk in Rules.PRESET_ORDER:
		var words: String = SetupScreen.rules_words(Rules.values_of(pk))
		said.append(words)
		plain = plain and not words.contains("·") and words.ends_with(".") and not words.contains("levée") and not words.contains("firing line")
	var mix: Dictionary = Rules.values_of("standard")
	mix["fortune"] = false
	var own: String = SetupScreen.rules_words(mix)
	p.ok(plain and st._rules_line.text == said[0] and own.begins_with("Your own mix:") and own.contains("·"),
		"under the Rules row, Standard is a sentence (\"%s\"), as is every preset (%d); only Custom lists its rules (\"%s\")" % [said[0], said.size(), own.left(60)])
	## one name for one game: a war (a campaign is the Road)
	var heads: Array = st.find_children("*", "Label", true, false).filter(func(l): return (l as Label).text.to_lower().contains("campaign"))
	var begin_words: String = st.begin_button.text
	p.ok(heads.is_empty() and begin_words == "Begin the War" and st.find_children("*", "Label", true, false).any(func(l): return (l as Label).text == "New War"),
		"the setup screen is \"New War\" and its button \"%s\": no campaign on it (%d labels say campaign)" % [begin_words, heads.size()])
	if rule_here:
		## (the rules lane's victory rule: each preset's line names its way to win)
		for pk in Rules.PRESET_ORDER:
			st.rules = Rules.values_of(pk)
			st._refresh_rules()
			p.ok(st._win_line.text == "To win:  " + SetupScreen.win_words(st.rules, st.length, st.seats.size()), "%s: \"%s\"" % [Rules.PRESET_NAMES[pk], st._win_line.text])
		## a Capital war's line counts the crowns again when a seat goes
		st.rules = Rules.values_of("capital_war")
		st._refresh_rules()
		var five: String = st._win_line.text
		var gone: Dictionary = st.seats.pop_back()
		st._refresh()
		var four: String = st._win_line.text
		st.seats.append(gone)
		st._refresh()
		p.ok(five.contains("three of the five crowns") and four.contains("three of the four crowns"),
			"a Capital war's \"To win\" line counts the table's crowns, and again when a commander leaves (\"%s\")" % four)
		st.rules = Rules.values_of("standard")
		st._refresh_rules()
	await p.frames(4)
	await _snap("v27s_setup")
	## a Capital war's rules card keeps its capitals
	st.rules["victory"] = "capitals"
	st._open_custom()
	await p.frames(4)
	var cap: Array = st._custom.find_children("*", "OptionButton", true, false).filter(func(o): return (o as OptionButton).get_item_text(0) == "Every commander keeps a capital")
	if not cap.is_empty():
		(cap[0] as OptionButton).item_selected.emit(1)
	await p.frames(4)
	p.ok(cap.size() == 1 and str(st.rules.get("victory")) == "domination" and not bool(st.rules["capitals"]),
		"in the rules card, No capitals in a Capital war makes it a war for domination (a Capital war has capitals)")
	if st._custom != null and is_instance_valid(st._custom):
		st._custom.queue_free()
	st._custom = null
	st.rules = Rules.values_of("standard")
	st._refresh_rules()
	Settings.data["last_setup"] = {}


# ------------------------------------------------------------------ 5. How to Play

func _howto() -> void:
	var book: Array = HowToScreen.pages_here(main)
	var titles: Array = HowToScreen.PAGES.map(func(pg): return str(pg[0]))
	var here: Array = book.map(func(pg): return str(pg[0]))
	var ways: bool = not Rules.rule("victory").is_empty()
	p.ok(titles.has("Capital war") and titles.has("Secret orders") and titles.has("The Marshal's Road") and titles.has("The service record"),
		"How to Play has its v2.7 pages: Capital war, Secret orders, the Marshal's Road, the service record (%d pages in all)" % titles.size())
	p.ok(here.has("The Marshal's Road") and here.has("The service record") and here.has("Capital war") == ways and here.has("Secret orders") == ways,
		"a page about something the build doesn't have is left out: with both doors on the title the Road's and the record's are in, the ways to win %s (%d pages here)" % ["too" if ways else "out (not in this build's rules.gd)", here.size()])
	var cards: Array = book.filter(func(pg): return str(pg[0]) == "Cards and winning")
	p.ok(cards.size() == 1 and str(cards[0][2]).contains("the next two pages") == ways, "\"Cards and winning\" points to the ways to win only when they're in the book")
	main.tour_path = NOWHERE
	main.record_path = NOWHERE
	here = HowToScreen.pages_here(main).map(func(pg): return str(pg[0]))
	p.ok(not here.has("The Marshal's Road") and not here.has("The service record"), "without the doors, no Road and no record in the book")
	## a page asked for by its place in the whole book (as the older probes and the war do) opens on that page
	var at: int = titles.find("Reading the map")
	main.show_howto(at)
	await p.frames(6)
	p.ok(main.current._title.text == "Reading the map", "show_howto(%d) opens \"Reading the map\" whatever this build leaves out of the book (it opened \"%s\")" % [at, main.current._title.text])
	main.tour_path = STUB_TOUR
	main.record_path = STUB_RECORD
	## the paintings: the two nobody used are used, and the march's painting no longer on four pages
	var arts: Array = HowToScreen.PAGES.map(func(pg): return str(pg[1]))
	var marches: int = arts.count("howto_march")
	p.ok(arts.has("howto_pass") and arts.has("howto_port") and marches <= 2, "howto_pass and howto_port are on pages (%s, %s); howto_march is on %d" % [
		titles[arts.find("howto_pass")] if arts.has("howto_pass") else "none", titles[arts.find("howto_port")] if arts.has("howto_port") else "none", marches])
	var bare: Array = HowToScreen.PAGES.filter(func(pg): return not ResourceLoader.exists("res://assets/art/%s.webp" % str(pg[1])))
	p.ok(bare.is_empty(), "every page has its painting (%d without)" % bare.size())
	## the pages say what the rules, the Road and the record do (docs/v27/rules.md, tour.md, record.md)
	var words := {}
	for pg in HowToScreen.PAGES:
		words[str(pg[0])] = str(pg[2])
	var cw: String = words["Capital war"]
	var so: String = words["Secret orders"]
	p.ok(cw.contains("claim") and cw.contains("one round to take a crown back") and cw.contains("three at least, both in a duel") and cw.contains("the most crowns win"),
		"Capital war: more than half the crowns (three at least, both in a duel) is a claim, held a round; else the most crowns")
	p.ok(so.contains("claim") and so.contains("shown to the table") and so.contains("one round to break it") and so.contains("points decide") and not so.contains("road"),
		"Secret orders: a completed order is a claim that shows it to the table, held a round; else points (and no road: a posting's order only)")
	## (the rules lane's RV-008, the director's sentence: the map ends every war first; in Secret orders an order
	## completed in the last round wins too, unless a claim has already stood its round)
	var at_once := "whichever way to win you choose, taking four-fifths of the map, or being the last one standing, wins at once"
	p.ok(cw.contains(at_once) and so.contains(at_once) and so.contains("an order completed in it wins too, unless someone's claim has already stood its round")
		and not cw.contains("80% of the map or the last one standing still ends it"),
		"both ways-to-win pages: four-fifths of the map, or the last one standing, wins at once whichever the way; Secret orders' last round, an order completed in it winning unless a claim has stood its round")
	var road: String = words["The Marshal's Road"]
	p.ok(road.contains("ten postings") and road.contains("bronze") and road.contains("Two are always open") and road.contains("baton"),
		"the Marshal's Road: ten postings, three medals, two always open, the baton")
	var rec: String = words["The service record"]
	var named := true
	if ResourceLoader.exists("res://game/core/career.gd"):
		var career: GDScript = load("res://game/core/career.gd")
		var ids: Array = (career.get("MEDALS") as Array).map(func(m): return str(m["id"]))
		var ranks: Array = (career.get("RANKS") as Array).map(func(r): return str(r["name"]))
		named = ids.has("latchkey") and ids.has("forlorn_hope") and ids.has("restoration") and ranks.front() == "Ensign" and ranks[ranks.size() - 2] == "General" and ranks.back() == "Marshal"
	p.ok(named and rec.contains("from Ensign to General") and rec.contains("Marshal's Road") and rec.contains("three undefended lands") and rec.contains("one chance in four") and rec.contains("take your capital back"),
		"the service record: Ensign to General, the Marshal at the Road's end, and three decorations the case really has")
	## (the voices lane: "name our capital" read to a first-timer as typing a name; the advisor says "Choose")
	var caps: String = words["Capitals"]
	p.ok(caps.contains("you choose yours at deployment") and caps.contains("marks one with the crown") and not caps.contains("name yours") and not caps.contains("pencils"),
		"Capitals: you choose yours at deployment, the advisor marking one with the crown, as his card says (no naming it)")
	## (the rules lane's last pass: a Capital war's capitals are chosen at deployment, sealed and at once, never by
	## the first claim, engine/victory.gd cap_deploy; and a Capital war's crown never flees)
	var deploy: bool = float((load("res://engine/victory.gd") as GDScript).call("k", "cap_deploy")) >= 1.0
	p.ok(deploy and caps.contains("When lands are claimed in turn, your first claim is your capital") and caps.contains("In a Capital war everyone chooses at deployment")
		and caps.contains("In a Capital war the court never flees")
		and cw.contains("THE CROWNS ARE CHOSEN UNSEEN") and cw.contains("your first claim is no capital here") and cw.contains("Every crown is shown when the deployment is sealed")
		and not cw.contains("names one"),
		"each mode's capital as the engine has it: the first claim in a war for points, chosen at deployment and sealed in a Capital war (cap_deploy %s), its crown never fleeing" % ("on" if deploy else "OFF"))
	var card_src: String = FileAccess.get_file_as_string("res://game/ui/order_card.gd")
	p.ok(card_src.contains("\"%s · %s keeps %d at home\"") and words["Attack — and leave home"].contains("\"5 go · Wold keeps 1 at home\""),
		"\"Attack — and leave home\" quotes the attack's card as it reads (order_card.gd)")
	## the new pages, shown
	HowToScreen.every_page = true
	for t in ["Capital war", "Secret orders", "The Marshal's Road", "The service record"]:
		main.show_howto(titles.find(t))
		await p.frames(6)
		await _snap("v27s_howto_%s" % t.to_lower().replace(" ", "_").replace("'", ""))
	HowToScreen.every_page = false


# ------------------------------------------------------------------ every screen on the screen

func _fits() -> void:
	main.tour_path = STUB_TOUR
	main.record_path = STUB_RECORD
	main.tour_data = STUB_FRESH ## (the tutorial still to win: its door is in the column, the title at its fullest)
	for sc in SCREENS:
		var tag: String = str(sc[2])
		p.get_window().size = sc[0]
		Settings.data["ui_scale"] = float(sc[1])
		Settings.apply()
		await p.frames(8)
		## the title at its fullest: a war saved, the tutorial unplayed, both doors
		Settings.data["seen_tutorial"] = false
		await _title()
		var t: Control = main.current
		await _on_screen("%s: the title at its fullest (%d buttons)" % [tag, _column(t).size()], "v27s_%s_title" % tag, t)
		## the Road's card holds its words: its name on one line, a fresh Road's line on one line, and any line (a
		## long posting's name) wrapped inside the card, which grows for it
		var rb: Button = t.road_button
		var rl: Label = rb.find_child("RoadLine", true, false) if rb != null else null
		var road_bad: Array = []
		if rl == null:
			road_bad.append("no card")
		else:
			var ten: Array = []
			for i in 10:
				ten.append({"name": "Posting %d" % (i + 1), "medal": ""})
			var shown: String = rl.text
			var fresh: String = TitleScreen.road_line({"postings": ten, "won": 0})
			for words in [fresh, TitleScreen.road_line({"postings": ten, "won": 3, "next": "The Long Descent from the Pass at Highford"}), TitleScreen.road_line({"postings": ten, "won": 10})]:
				rl.text = words
				await p.frames(4)
				var whole: bool = rb.get_global_rect().grow(1.0).encloses(rl.get_global_rect()) and rl.get_visible_line_count() == rl.get_line_count() and rl.get_combined_minimum_size().y <= rl.size.y + 1.0
				if not whole:
					road_bad.append("\"%s\" cut" % words)
			if SetupScreen.text_width(rl, fresh) > rl.size.x:
				road_bad.append("a fresh Road's line on two lines (%.0f px of %.0f)" % [SetupScreen.text_width(rl, fresh), rl.size.x])
			var name_l: Label = rb.find_children("*", "Label", true, false).filter(func(l): return (l as Label).text == "The Marshal's Road").front()
			if SetupScreen.text_width(name_l, name_l.text) > name_l.size.x + 1.0:
				road_bad.append("its name cut")
			rl.text = shown
			await p.frames(4)
		p.ok(road_bad.is_empty(), "%s: the Road's card holds its words, a fresh Road's line on one line and a long posting's wrapped inside it (%s)" % [tag, ", ".join(road_bad) if not road_bad.is_empty() else "all whole"])
		## and with the line a save that couldn't be opened leaves (no Continue then)
		Session.SAVE_PATH = SAVE + ".none"
		main.show_title("That saved war couldn't be opened. It's kept for Alex to look at.")
		await p.secs(0.7)
		await p.frames(2)
		await _on_screen("%s: the title with a notice" % tag, "v27s_%s_title_notice" % tag, main.current)
		Session.SAVE_PATH = SAVE
		Settings.data["seen_tutorial"] = true
		main.new_war(func(): pass)
		await p.frames(12)
		await _on_screen("%s: a question over the title" % tag, "v27s_%s_question" % tag, _question(main))
		await _key(KEY_ESCAPE)
		## the tallest question the game asks: four ways on, three of them lined
		var ways: Control = ConfirmDialog.new()
		ways.title = "Dad has fallen"
		ways.body = "The war goes on without you. Grand Marshal Varek, Viceroy Ysolde and Admiral Imre fight on."
		ways.choices = _ways_on()
		main.add_child(ways)
		await p.frames(12)
		await _on_screen("%s: four ways on" % tag, "v27s_%s_ways_on" % tag, ways)
		await _key(KEY_ESCAPE)
		## the setup at its fullest: five commanders, two of them at this computer, no round limit
		Settings.data["last_setup"] = {"map": "res://maps/world30.json", "length": "conquest", "timer": 0, "rules": Rules.values_of("standard"), "seats": [
			{"kind": "human", "name": "Dad", "ai": ""}, {"kind": "ai", "name": "Grand Marshal Varek", "ai": "varek"},
			{"kind": "ai", "name": "Viceroy Ysolde", "ai": "ysolde"}, {"kind": "ai", "name": "Admiral Imre", "ai": "imre"},
			{"kind": "human", "name": "Alex", "ai": ""}]}
		main.show_setup()
		await p.frames(12)
		await _on_screen("%s: the setup with five commanders" % tag, "v27s_%s_setup" % tag, main.current)
		## the longest "To win" line (a Capital war of five, with a last round) and the rules card with every row
		Settings.data["last_setup"] = {"map": "res://maps/world30.json", "length": "long", "timer": 0, "rules": Rules.values_of("capital_war"), "seats": [
			{"kind": "human", "name": "Dad", "ai": ""}, {"kind": "ai", "name": "Grand Marshal Varek", "ai": "varek"},
			{"kind": "ai", "name": "Viceroy Ysolde", "ai": "ysolde"}, {"kind": "ai", "name": "Admiral Imre", "ai": "imre"},
			{"kind": "human", "name": "Alex", "ai": ""}]}
		main.show_setup()
		await p.frames(12)
		var cw: Control = main.current
		await _on_screen("%s: a Capital war of five (\"%s\")" % [tag, cw._win_line.text], "v27s_%s_setup_capital" % tag, cw)
		p.ok(cw._win_line.get_visible_line_count() == cw._win_line.get_line_count() and cw._win_line.get_line_count() <= 3,
			"%s: the \"To win\" line is whole, in %d lines" % [tag, cw._win_line.get_line_count()])
		## and Secret orders' line, the longest the screen says (its last round, and the map ending any war)
		var cap_rules: Dictionary = cw.rules
		cw.rules = Rules.values_of("secret_orders")
		cw._refresh_rules()
		await p.frames(6)
		var ord_seal: bool = main.get_viewport().get_visible_rect().encloses(cw.begin_button.get_global_rect())
		p.ok(cw._win_line.text.contains("carrying it out is enough") and cw._win_line.get_visible_line_count() == cw._win_line.get_line_count() and cw._win_line.get_line_count() <= 3 and ord_seal,
			"%s: Secret orders' \"To win\" line whole in %d lines, Begin the War on the screen (\"%s\")" % [tag, cw._win_line.get_line_count(), cw._win_line.text])
		await _snap("v27s_%s_setup_orders" % tag)
		cw.rules = cap_rules
		cw._refresh_rules()
		await p.frames(4)
		## the column gives way only on a screen too short for it (the Options heading first)
		var seal_in: bool = main.get_viewport().get_visible_rect().encloses(cw.begin_button.get_global_rect())
		var gave: String = "nothing" if cw._options_head.visible else ("the Options heading" + (", some air" if cw._column.get_theme_constant("separation") < 8 else "") + (", the seal's height" if cw.begin_button.custom_minimum_size.y < 70 else ""))
		p.ok(seal_in and (tag != "1440" or cw._options_head.visible), "%s: Begin the War whole on the screen; the column gave way: %s" % [tag, gave])
		cw._open_custom()
		await p.frames(8)
		var way: Array = cw._custom.find_children("*", "OptionButton", true, false).filter(func(o): return (o as OptionButton).get_item_text(0) == "Points")
		await _on_screen("%s: the rules card, the Way to win first of %d rows" % [tag, Rules.RULES.size()], "v27s_%s_rules_card" % tag, cw._custom)
		p.ok(way.size() == 1 and (way[0] as OptionButton).selected == 1 and (way[0] as OptionButton).item_count == 3,
			"%s: the rules card has its Way to win row, set to Capital war" % tag)
		cw._custom.queue_free()
		cw._custom = null
		await p.frames(2)
		## the seven maps: every card holds its words at every size (the gate's pre-walk: at Large text every name ran
		## past its card, "BRECKENRII"; v2.5's C13 had let it stand): each name whole on one line, the facts and the
		## blurb wrapped inside the card and the list, none past its bottom. Breckenridge and Vail second
		var spilt: Array = []
		var alps: Button = cw._map_cards.get("res://maps/alps23.json")
		var scroll: ScrollContainer = alps.get_parent().get_parent() if alps != null else null
		var list_r: Rect2 = scroll.get_global_rect() if scroll != null else Rect2()
		for path in SetupScreen.MAPS:
			var card: Button = cw._map_cards[path]
			var cr: Rect2 = card.get_global_rect().grow(1.0)
			var lw: Dictionary = cw.card_words(path)
			var nl: Label = lw["name"]
			var why: Array = []
			if nl == null:
				why.append("no name")
			else:
				if nl.get_line_count() > 1 or SetupScreen.text_width(nl, nl.text) > nl.size.x + 1.0:
					why.append("its name on %d lines" % nl.get_line_count())
				if not cw.cards_narrow and (lw["facts"] as Label).get_line_count() > 1:
					why.append("its facts on %d lines beside the picture" % (lw["facts"] as Label).get_line_count())
				for k in ["name", "facts", "blurb"]:
					var l: Label = lw[k]
					var r: Rect2 = l.get_global_rect()
					if r.position.x < cr.position.x or r.end.x > cr.end.x or r.end.y > cr.end.y or r.end.x > list_r.end.x + 1.0:
						why.append("its %s past the card" % k)
					elif l.get_visible_line_count() < l.get_line_count() or l.get_combined_minimum_size().y > l.size.y + 1.0:
						why.append("its %s cut" % k)
			if not why.is_empty():
				spilt.append("%s: %s" % [cw._mapdefs[path].display_name, ", ".join(why)])
		p.ok(SetupScreen.MAPS.size() >= 7 and SetupScreen.MAPS[1] == "res://maps/alps23.json" and alps != null and alps.get_index() == 1 and spilt.is_empty(),
			"%s: seven maps or more, Breckenridge and Vail second, every card holding its words, the names %s (%s)" % [tag, "across the top" if cw.cards_narrow else "beside the pictures", "; ".join(spilt) if not spilt.is_empty() else "all whole"])
		await _snap("v27s_%s_setup_maps" % tag)
		alps.pressed.emit()
		await p.frames(2)
		scroll.ensure_control_visible(alps)
		await p.frames(6)
		var shown: bool = scroll.get_global_rect().encloses(alps.get_global_rect().grow(-1.0))
		p.ok(shown and alps.button_pressed, "%s: the High Passes chosen, its card whole in the list" % tag)
		## (it seats four: the fifth commander goes, and the column has its room back)
		p.ok(cw.seats.size() == 4 and cw._options_head.visible and cw.begin_button.custom_minimum_size.y == 70.0 and cw._column.get_theme_constant("separation") == 8,
			"%s: with four at the table the column takes back what it gave (the Options heading %s)" % [tag, "shown" if cw._options_head.visible else "still hidden"])
		await _snap("v27s_%s_setup_alps" % tag)
		Settings.data["last_setup"] = {}
		## every page of How to Play, the new ones too: its words and Previous/Next on the screen
		HowToScreen.every_page = true
		var off: Array = []
		for i in HowToScreen.PAGES.size():
			main.show_howto(i)
			await p.frames(6)
			var hs: Control = main.current
			if not _off_screen().is_empty() or hs._body.get_visible_line_count() < hs._body.get_line_count():
				off.append(str(HowToScreen.PAGES[i][0]))
		HowToScreen.every_page = false
		p.ok(off.is_empty(), "%s: all %d How to Play pages fit (%s)" % [tag, HowToScreen.PAGES.size(), ", ".join(off) if not off.is_empty() else "none off"])
		main.show_howto(HowToScreen.PAGES.size() - 1)
		await p.frames(6)
		await _snap("v27s_%s_howto_record" % tag)
	Settings.data["ui_scale"] = 1.0
	Settings.apply()
	p.get_window().size = Vector2i(1440, 900)
	await p.frames(6)


func _on_screen(what: String, shot: String, from: Node) -> void:
	await RenderingServer.frame_post_draw
	var bad: Array = _off_screen()
	p.ok(bad.is_empty(), "%s: nothing runs off the screen (%s)" % [what, "; ".join(bad.slice(0, 3)) if not bad.is_empty() else "all on it"])
	var k: float = main.get_viewport().get_final_transform().get_scale().y
	var least := 9999.0
	var which := ""
	for c in from.find_children("*", "BaseButton", true, false):
		var b: BaseButton = c
		if b.is_visible_in_tree() and not b.disabled and b.get_global_rect().size.y * k < least:
			least = b.get_global_rect().size.y * k
			which = str(b.get("text"))
	if from != null and (from.get_script() == TitleScreen or from.get_script() == ConfirmDialog):
		p.ok(least >= LEAST, "%s: its smallest button stands %.0f px in the screen's own pixels ('%s')" % [what, least, which])
	else:
		p.log("%s: its smallest button stands %.0f px ('%s')" % [what, least, which])
	var img: Image = p.get_viewport().get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR") + "/" + shot + ".png")


func _off_screen() -> Array:
	## (as v25's: every visible control's box inside the screen; a backdrop as big as the screen is let
	## off, and what a scroll or a clipping parent holds; 8 px of grace)
	var out: Array = []
	var vis: Rect2 = main.get_viewport().get_visible_rect()
	_walk(p.get_tree().root, vis.grow(8.0), out)
	return out


func _walk(n: Node, vis: Rect2, out: Array) -> void:
	if n is CanvasItem and (not (n as CanvasItem).visible or (n as CanvasItem).modulate.a < 0.05):
		return
	if n is ScrollContainer or (n is Window and n != p.get_window()):
		return
	if n is Control:
		var r: Rect2 = (n as Control).get_global_rect()
		var backdrop: bool = r.size.x >= vis.size.x * 0.9 and r.size.y >= vis.size.y * 0.9
		if r.size.x > 2 and r.size.y > 2 and not backdrop and not vis.encloses(r) and not _clipped(n as Control, vis):
			var txt: Variant = n.get("text")
			out.append("%s %s%s" % [n.get_class(), str(Rect2i(r)), (" '" + str(txt).left(20) + "'") if txt != null and str(txt) != "" else ""])
	for c in n.get_children():
		_walk(c, vis, out)


func _clipped(c: Control, vis: Rect2) -> bool:
	var q: Node = c.get_parent()
	while q != null:
		if q is Control and (q as Control).clip_contents:
			return vis.encloses((q as Control).get_global_rect())
		q = q.get_parent()
	return false


# ------------------------------------------------------------------ on the Compatibility renderer

func _gl() -> void:
	## a second Godot on OpenGL (the path a PC without Vulkan or Direct3D 12 takes): the question's soft
	## backdrop reads the screen behind it, and must darken it there too (no blank, no magenta)
	var out: Array = []
	var args := ["--rendering-driver", "opengl3", "--path", ProjectSettings.globalize_path("res://"), "res://tools/probe.tscn", "--", "--script=res://tools/shots/v27s.gd", "--gl-dialog"]
	var code: int = OS.execute(OS.get_executable_path(), args, out, true)
	var text: String = "\n".join(out)
	var facts := 0
	for line in text.split("\n"):
		if line.begins_with("PROBE ok") or line.begins_with("PROBE FAIL"):
			facts += 1
			p.ok(line.begins_with("PROBE ok"), "OpenGL: " + line.substr(10).strip_edges())
	p.ok(code == 0 and facts >= 3 and not text.contains("SCRIPT ERROR") and not text.contains("SHADER ERROR"),
		"the OpenGL game ran its %d checks and closed cleanly (exit %d)" % [facts, code])


func _gl_child() -> void:
	Session.SAVE_PATH = SAVE + ".gl.json"
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().min_size = Vector2i(200, 200)
	p.get_window().size = Vector2i(1440, 900)
	Settings.data["ui_scale"] = 1.0
	Settings.apply()
	main.show_title()
	await p.secs(0.8)
	await RenderingServer.frame_post_draw
	var before: Image = p.get_viewport().get_texture().get_image()
	var c: Control = ConfirmDialog.new()
	c.title = "Start a new war?"
	c.body = "Your war on The Known World is saved at round 3. Starting a new war ends it."
	c.choices = [["Keep my war", func(): pass], ["Start the new war", func(): pass]]
	main.add_child(c)
	await p.secs(0.4)
	await RenderingServer.frame_post_draw
	var after: Image = p.get_viewport().get_texture().get_image()
	after.save_png(OS.get_environment("SHOT_DIR") + "/v27s_gl_question.png")
	var method: String = RenderingServer.get_current_rendering_method()
	p.ok(method == "gl_compatibility", "this Godot draws with %s" % method)
	## the painting at the right of the title (the lit part: the left is under the title's own dark shade), a
	## patch at a time (the painting drifts slowly between the two pictures), before and behind the question
	var k: Vector2 = Vector2(before.get_size()) / Vector2(1440, 900)
	## (a lit patch, 0.1 or brighter, must go a quarter darker; a dim one only mustn't brighten: near the
	## backdrop's own navy, a quarter of 0.07 is lost in the painting's drift, as M3's run found, 0.07→0.06)
	var lit := 0
	var dark := 0
	var wrong := 0
	var odd := 0
	var seen: Array = []
	## (the painting's frame, the table's edge, the map twice, the globe: right of the question's panel)
	var spots := [Vector2(1200, 200), Vector2(1300, 620), Vector2(1080, 700), Vector2(1010, 650), Vector2(1240, 410)]
	for at in spots:
		var a: float = _patch(before, at * k).get_luminance()
		var bc: Color = _patch(after, at * k)
		var b: float = bc.get_luminance()
		seen.append("%.2f→%.2f" % [a, b])
		if a >= 0.1:
			lit += 1
			if b < a * 0.75:
				dark += 1
			else:
				wrong += 1
		elif b > a + 0.005:
			wrong += 1
		if (bc.r > 0.6 and bc.b > 0.6 and bc.g < 0.35) or b > 0.85:
			odd += 1
	p.ok(lit >= 3 and wrong == 0 and odd == 0, "behind a question the title's painting goes dark: %d of %d lit patches a quarter darker or more, no dim one brighter (%s), %d blank or magenta" % [dark, lit, ", ".join(seen), odd])
	## (inside the panel's frame, beside the words: its navy ground)
	var r: Rect2 = c._panel.get_global_rect()
	var navy := 0
	for at in [Vector2(r.position.x + 22, r.get_center().y), Vector2(r.end.x - 22, r.get_center().y)]:
		var px: Color = after.get_pixelv(Vector2i(at * k))
		if px.b > px.r and px.get_luminance() < 0.3:
			navy += 1
	p.ok(navy >= 1, "and the question's panel stands over it on its navy ground (%d of 2 spots)" % navy)
	p.ok(main._picture() != null, "a screen change can take its picture here too")
	if FileAccess.file_exists(Session.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Session.SAVE_PATH))


func _patch(img: Image, at: Vector2) -> Color:
	## the mean of a 15×15 patch of the picture around a point
	var sum := Color(0, 0, 0, 0)
	var n := 0
	for dy in range(-7, 8):
		for dx in range(-7, 8):
			var q := Vector2i(clampi(int(at.x) + dx, 0, img.get_width() - 1), clampi(int(at.y) + dy, 0, img.get_height() - 1))
			sum += img.get_pixelv(q)
			n += 1
	return sum / float(n)


# ------------------------------------------------------------------ helpers

func _conjure() -> void:
	## the other lanes' screens aren't in this branch: two stand-ins shaped as contract 4 says (extends
	## Control, var main, leaves by main.show_title()), and a tour file shaped as contract 3b says, held
	## in the resource cache under paths of this probe's own
	var screen := "extends Control\nvar main\nfunc _ready() -> void:\n\tset_anchors_and_offsets_preset(PRESET_FULL_RECT)\n\tvar bg := ColorRect.new()\n\tbg.color = Color(0.05, 0.08, 0.13)\n\tbg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)\n\tadd_child(bg)\n\tvar l := Label.new()\n\tl.text = \"%s (a stand-in: probe v27s)\"\n\tl.position = Vector2(90, 90)\n\tadd_child(l)\n\tvar b := Button.new()\n\tb.text = \"Back\"\n\tb.position = Vector2(90, 150)\n\tb.custom_minimum_size = Vector2(200, 60)\n\tb.pressed.connect(func(): main.show_title())\n\tadd_child(b)\n"
	_script(STUB_TOUR, screen % "The Marshal's Road")
	_script(STUB_RECORD, screen % "Service Record")
	var data := "extends RefCounted\nconst POSTINGS := [%s]\nstatic func progress() -> Dictionary:\n\treturn {\"p1\": {\"medal\": \"gold\", \"rounds\": 6}, \"p2\": {\"medal\": \"silver\", \"rounds\": 9}, \"p3\": {\"medal\": \"bronze\", \"rounds\": 12}}\n"
	var posts: Array = []
	var names := ["First", "Second", "Third", "Fourth", "Fifth", "Sixth", "Seventh", "Eighth", "Ninth", "Tenth"]
	for i in names.size():
		posts.append("{\"id\": \"p%d\", \"name\": \"The %s Posting\", \"map\": \"knife7\"}" % [i + 1, names[i]])
	_script(STUB_DATA, data % ", ".join(posts))
	_script(STUB_FRESH, "extends RefCounted
const POSTINGS := [%s]
static func progress() -> Dictionary:
	return {}
" % ", ".join(posts))


func _script(path: String, source: String) -> void:
	var sc := GDScript.new()
	sc.source_code = source
	var err: int = sc.reload()
	if err != OK:
		p.fail("the stand-in for %s didn't compile (%d)" % [path, err])
	sc.take_over_path(path)
	_kept.append(sc)


func _ways_on() -> Array:
	return [
		["Watch on", func(): pass, "The reports run by themselves, at speed. Stop when you've seen enough."],
		["See how it ends", func(): pass, "They fight it out in moments, and the ending opens."],
		["A new war", func(): pass, "Leave this field and set up another."],
		["Main menu", func(): pass],
	]


func _war(map: String, seats: int) -> Dictionary:
	var all := [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"},
		{"id": "green", "name": "Governor Quill", "kind": "ai", "ai": "quill", "portrait": "quill"}]
	return {"map": map, "seed": 27, "length": "standard", "timer": 0, "deal": "random", "seats": all.slice(0, seats)}


func _save_a_war() -> void:
	## a war begun and left at its first orders: the save a title's Continue offers
	main.start_game(_war("res://maps/knife7.json", 2))
	await p.frames(6)
	var s: Node = main.session
	main.current.intro._done()
	var guard := 0
	while guard < 2000 and s.phase != Session.Phase.PLANNING:
		guard += 1
		if s.phase == Session.Phase.OPENING and s.is_human(s.planner):
			s.auto_deploy()
			s.lock()
		await p.frames(2)
	if not FileAccess.file_exists(SAVE):
		p.fail("no war was saved at %s" % SAVE)


func _no_save() -> void:
	for f in [SAVE, SAVE + ".part", SAVE.get_basename() + ".unreadable.json"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))


func _title() -> void:
	main.show_title()
	await p.secs(0.7) ## (a launch's title comes up out of the dark in 0.6 s)
	await p.frames(2)


func _column(t: Control) -> Array:
	## the title's buttons as the eye meets them: top to bottom, then left to right
	var out: Array = []
	for c in t.find_children("*", "Button", true, false):
		if (c as Button).is_visible_in_tree():
			out.append(c)
	out.sort_custom(func(a, b):
		var ra: Rect2 = a.get_global_rect()
		var rb: Rect2 = b.get_global_rect()
		return ra.position.y < rb.position.y - 4.0 or (absf(ra.position.y - rb.position.y) <= 4.0 and ra.position.x < rb.position.x))
	return out


func _words(t: Control) -> Array:
	return _column(t).map(func(b): return (b as Button).text.left(26))


func _is_lit(b: Button) -> bool:
	return b != null and b.has_theme_color_override("font_color") and b.get_theme_color("font_color") == Style.GOLD and b.has_theme_stylebox_override("normal")


func _lit_count(t: Control) -> int:
	return _column(t).filter(func(b): return _is_lit(b)).size()


func _in_column(buttons: Array) -> bool:
	## one under another, the same width, none beside another
	if buttons.size() < 2:
		return false
	for i in range(1, buttons.size()):
		var a: Rect2 = (buttons[i - 1] as Control).get_global_rect()
		var b: Rect2 = (buttons[i] as Control).get_global_rect()
		if absf(a.position.x - b.position.x) > 1.0 or absf(a.size.x - b.size.x) > 1.0 or b.position.y < a.end.y:
			return false
	return true


func _question(from: Node) -> Control:
	for c in from.get_children():
		if c.get_script() == ConfirmDialog and not c.is_queued_for_deletion():
			return c
	return null


func _click(b: Control, after: int = 1) -> void:
	if b == null:
		p.fail("a button to click was missing")
		return
	var vp: Viewport = p.get_viewport()
	var pos: Vector2 = vp.get_final_transform() * b.get_global_rect().get_center()
	var mv := InputEventMouseMotion.new()
	mv.position = pos
	mv.global_position = pos
	vp.push_input(mv)
	await p.frames(1)
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = pos
		e.global_position = pos
		vp.push_input(e)
		if pressed or after > 0:
			await p.frames(1)


func _click_now(b: Control) -> void:
	if b == null:
		p.fail("a button to click was missing")
		return
	var vp: Viewport = p.get_viewport()
	var pos: Vector2 = vp.get_final_transform() * b.get_global_rect().get_center()
	var mv := InputEventMouseMotion.new()
	mv.position = pos
	mv.global_position = pos
	vp.push_input(mv)
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = pos
		e.global_position = pos
		vp.push_input(e)


func _point(b: Control) -> void:
	var vp: Viewport = p.get_viewport()
	var pos: Vector2 = vp.get_final_transform() * b.get_global_rect().get_center()
	for d in [Vector2(3, 3), Vector2.ZERO]:
		var mv := InputEventMouseMotion.new()
		mv.position = pos + d
		mv.global_position = pos + d
		vp.push_input(mv)
		await p.frames(2)


func _key_now(code: Key) -> void:
	## a key pressed and let go within this frame: the same moment as whatever was just opened
	for down in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = down
		Input.parse_input_event(ev)
		Input.flush_buffered_events()


func _key(code: Key, ctrl: bool = false, wait: int = 2) -> void:
	## a real key press and release, through the viewport (as a player's hand would)
	for down in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = down
		ev.ctrl_pressed = ctrl
		Input.parse_input_event(ev)
		await p.frames(wait)


func _button(from: Node, words: String) -> Button:
	if from == null:
		return null
	for c in from.find_children("*", "Button", true, false):
		var b: Button = c
		if b.is_visible_in_tree() and b.text.contains(words):
			return b
	return null


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = p.get_viewport().get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR") + "/" + name + ".png")
