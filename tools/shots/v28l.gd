## v2.8.6, a Road player's evening (9 Dec 2026, round 6; docs/playtests/1209-ledger.md, "Round 6"): a war on
## Posting II, The Open Door, staged to the moments it was lost, as facts at 1440×900.
##   plate   L1  the round's plate names the posting and its task; a look shows the medals as they stand, a click the
##               Rules, which open on them
##   marks       the gold +N square says what it is in the land's tip; Reading the map names the token's marks
##   plan    L6  the plan's buttons stand where they stood, a short plan or a long one
##   over    L5  once the war is decided, the advisor's box asks for nothing (the stale "this round only" planted first)
##   lost    L2  a lost war's promotion says why
##   record  L4  the record's Road block, and a posting's war named as the posting
##   road    L3  both open postings look open and say the rule; L7: Fight it again doesn't wear the seal
##   SHOT_DIR=/dir ./scripts/shot.sh v28l
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const LandTip := preload("res://game/ui/land_tip.gd")
const Style := preload("res://game/core/style.gd")
const Tour := preload("res://game/tour/tour.gd")
const Career := preload("res://game/core/career.gd")
const HowTo := preload("res://game/ui/howto_screen.gd")
const PlanDialog := preload("res://game/ui/plan_dialog.gd")
const ServiceRecord := preload("res://game/ui/service_record.gd")

const ROAD := "user://probe_tour_v28l.json"
const RECORD := "user://probe_career_v28l.json"

var p
var main: Control
var gs: Control
var s: Node


func run(probe) -> void:
	p = probe
	Settings.data["speed"] = "normal"
	Settings.data["battles"] = "off"
	Settings.data["tips"] = true
	Settings.data["map_land"] = false
	Tour.PATH = ROAD
	Career.PATH = RECORD
	## the Road as this player left it: First Command fought and lost, nothing won
	var f := FileAccess.open(ROAD, FileAccess.WRITE)
	f.store_string(JSON.stringify({"version": 1, "postings": {"first_command": {"medal": "", "tries": 1}}}))
	f.close()
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().size = Vector2i(1440, 900)
	await _war(6106)
	await _plate()
	await _marks()
	await _plan()
	await _over()
	await _lost()
	await _record()
	await _road()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(ROAD))
	Tour.PATH = Tour.DEFAULT_PATH
	Career.PATH = Career.DEFAULT_PATH
	p.log("v28l probe done")


# ------------------------------------------------------------------ L1

func _plate() -> void:
	var plate: PanelContainer = gs.get("_plate")
	var post: Label = gs.get("_plate_post")
	var task: Label = gs.get("_plate_task")
	(s.stats as Dictionary)["red"] = {"walkins": 1, "walked": 1}
	gs._refresh()
	await p.frames(4)
	var r: Rect2 = plate.get_global_rect()
	p.log("L1: plate %s [%s] [%s]" % [str(r), post.text, task.text])
	p.ok(post.is_visible_in_tree() and post.text == "POSTING II · THE OPEN DOOR" and task.is_visible_in_tree() and task.text.begins_with("Take the lands they march out of"),
		"L1: the round's plate names the posting and its task (\"%s\", \"%s\")" % [post.text, task.text])
	var roster_x: float = gs.roster.get_global_rect().position.x if gs.get("roster") != null else 1440.0
	p.ok(r.end.x < roster_x - 8.0 and r.end.y < 260.0, "L1: the plate stays in its corner, clear of the roster (%.0f < %.0f)" % [r.end.x, roster_x])
	var tip: String = plate.tooltip_text
	p.ok(plate.mouse_filter == Control.MOUSE_FILTER_STOP and tip.contains("SILVER: Take three lands in the round their men march out.") and tip.contains("now: lands taken as their men marched out: 1 of 3")
		and tip.contains("now: lost as our men marched out: 1 of 1 allowed") and tip.contains("BRONZE: Win the war.") and tip.contains("now: settled when the war ends"),
		"L1: a look at the plate shows the three medals with where each stands now")
	## the hover reaches the plate itself (nothing over it takes the pointer)
	var at: Vector2 = r.get_center()
	_move(at)
	await p.frames(2)
	var under: Control = p.get_viewport().gui_get_hovered_control()
	p.ok(under == plate, "L1: the pointer on the plate is on the plate (%s)" % (str(under.name) if under != null else "nothing"))
	await p.secs(1.2)
	await _snap("v28l_plate")
	## a click opens the Rules, on the posting's task and medals, above the rules, all of it on the screen
	_click(at)
	await p.frames(8)
	var h: Control = _howto()
	var note: Control = h.find_child("PostingNote", true, false) if h != null else null
	var nt: String = _texts(note)
	p.ok(h != null and note != null and nt.begins_with("Posting II, The Open Door: Take the lands they march out of.") and nt.contains("Gold: Make it five") and nt.contains("lost as our men marched out: 1 of 1 allowed"),
		"L1: a click on the plate opens the Rules on the posting's task and medals")
	if h != null:
		## the Rules' longest page, Reading the map, with the note above it, still fits
		var at_map := -1
		for i in (h.pages as Array).size():
			if str(h.pages[i][0]) == "Reading the map":
				at_map = i
		h.page = at_map
		h.call("_show")
		await p.frames(6)
		var room: float = 900.0 - 96.0 - h.get("_head").get_combined_minimum_size().y - h.get("_nav").get_combined_minimum_size().y - 32.0 \
			- h.get("_title").get_combined_minimum_size().y - 14.0 - note.get_combined_minimum_size().y - 16.0
		var body: Label = h.get("_body")
		p.ok(at_map >= 0 and h.body_height() <= room + 1.0 and note.get_global_rect().end.y < 900.0 and h.get("_nav").get_global_rect().end.y <= 900.0,
			"L1: Reading the map, under the posting's note, fits 1440×900 (%.0f in %.0f, at %d px)" % [h.body_height(), room, body.get_theme_font_size("font_size")])
		await _snap("v28l_rules")
		h.page = at_map + 1 ## (v2.11: its token half is the page after)
		h.call("_show")
		await p.frames(4)
		body = h.get("_body")
		p.ok(body.text.contains("A gold +N square: recruits you are placing there") and body.text.contains("the small one on the shield is the garrison") and body.text.contains("+N BY A REGION'S NAME"),
			"marks: Reading a token names the token's marks and the region's +N")
		h.call("_close")
		await p.frames(6)
	## any other war: the plate says nothing of postings and lets the pointer through, as before
	var tour: Variant = s.config.get("tour")
	s.config.erase("tour")
	gs._refresh()
	await p.frames(2)
	p.ok(not post.is_visible_in_tree() and not task.is_visible_in_tree() and plate.mouse_filter == Control.MOUSE_FILTER_IGNORE and plate.tooltip_text == "",
		"L1: in a war that isn't a posting the plate is as it was")
	s.config["tour"] = tour
	gs._refresh()
	await p.frames(2)


# ------------------------------------------------------------------ the marks

func _marks() -> void:
	if s.plan_step != "reinforce":
		s.back_to_reinforce()
	s.clear_placements()
	var land := ""
	for t in MapLib.player_territory_ids(s.world, "red"):
		if s.place_cap(str(t)) >= 2:
			land = str(t)
			break
	var err: String = s.add_place(land, 1) if land != "" else "no land"
	var err2: String = s.add_place(land, 1) if land != "" else "no land"
	gs._refresh()
	await p.frames(3)
	var said: String = "\n".join(PackedStringArray(LandTip.lines(s, gs.board, land))) if land != "" else ""
	p.log("marks: %s [%s %s] %s" % [land, err, err2, said.replace("\n", " | ")])
	p.ok(err == "" and err2 == "" and int(gs.board.placements.get(land, 0)) == 2 and said.contains("The gold +2 is recruits you are placing here this round."),
		"marks: a land with 2 recruits placed says what its gold +2 is")
	s.clear_placements()
	gs._refresh()
	await p.frames(2)


# ------------------------------------------------------------------ L6

func _plan() -> void:
	gs.open_plan()
	await p.frames(10)
	var d: Control = _dialog()
	var use: Button = _button(d, "Use this plan")
	var y0: float = use.get_global_rect().position.y if use != null else -1.0
	var room: ScrollContainer = d.find_child("PlanRoom", true, false) if d != null else null
	var lines: VBoxContainer = room.get_child(0) if room != null else null
	var n0: int = lines.get_child_count() if lines != null else 0
	var snug: bool = room != null and lines != null and absf(room.size.y - lines.get_combined_minimum_size().y) <= 2.0
	await _snap("v28l_plan_short")
	## a long plan: the same plan with ten lines more of its own kind (the longest seen ran seven)
	if lines != null:
		for i in 10:
			var extra: Control = lines.get_child(0).duplicate()
			lines.add_child(extra)
	await p.frames(6)
	var y1: float = use.get_global_rect().position.y if use != null else -2.0
	var panel_end: float = 0.0
	var panel_top: float = 900.0
	for c in d.find_children("*", "PanelContainer", true, false):
		panel_end = maxf(panel_end, (c as Control).get_global_rect().end.y)
		panel_top = minf(panel_top, (c as Control).get_global_rect().position.y)
	p.log("L6: %d lines: y %.1f; %d lines: y %.1f; dialog ends %.0f" % [n0, y0, lines.get_child_count() if lines != null else 0, y1, panel_end])
	p.ok(use != null and n0 >= 1 and absf(y0 - y1) < 0.5 and panel_end <= 900.0 and panel_top >= 0.0,
		"L6: Use this plan stands at y %.0f with %d lines and with %d (dialog %.0f to %.0f)" % [y0, n0, n0 + 10, panel_top, panel_end])
	p.ok(snug, "L6: a short plan's dialog is as tall as its lines, not a fixed box")
	await _snap("v28l_plan_long")
	d.queue_free()
	await p.frames(4)


# ------------------------------------------------------------------ L5

func _over() -> void:
	## the fault, planted: the last round's capital prompt in the advisor's box, and the war decided under it
	var stale := "Our capital has fallen. The court has fled to Ashfield. Keep it there, or select another of our lands and make it the capital: this round only."
	gs.bar.set_message(stale, "alarmed")
	var was_phase: int = s.phase
	s.winner = "blue"
	s.phase = Session.Phase.RECAP
	gs._refresh()
	await p.frames(3)
	var said: String = str(gs.bar.get("_said"))
	p.log("L5: the box says [%s]" % said)
	p.ok(not said.contains("this round only") and not said.contains("select another") and said.contains("no more orders"),
		"L5: once the war is decided the advisor's box asks for nothing (\"%s\")" % said)
	s.phase = Session.Phase.GAME_OVER
	gs.bar.set_message(stale, "alarmed")
	gs._refresh()
	await p.frames(3)
	p.ok(not str(gs.bar.get("_said")).contains("this round only"), "L5: ...and behind the war's end")
	s.winner = ""
	s.phase = was_phase
	gs._refresh()
	await p.frames(3)


# ------------------------------------------------------------------ L2

func _lost() -> void:
	var GO: Script = load("res://game/ui/game_over.gd")
	var go: Control = GO.new()
	go.session = s
	s.winner = "blue"
	var lost: String = go._lost_too()
	s.winner = "red"
	var won: String = go._lost_too()
	s.winner = ""
	go.free()
	p.ok(lost.contains("Merit counts every war, lost or won.") and won == "", "L2: a lost war's promotion says why (\"%s\"); a won one doesn't" % lost.strip_edges())


# ------------------------------------------------------------------ L4

func _record() -> void:
	var c: Dictionary = Career._blank()
	c["wars"] = 3
	c["merit"] = 6
	c["log"] = [
		{"id": "w1", "when": "2026-12-09", "map": "knife7", "map_name": "The Isthmus", "rounds": 8, "won": false, "place": 2, "of": 2, "winner": "Captain Oren", "how": "points", "posting": "first_command", "rivals": [{"ai": "oren", "name": "Captain Oren"}]},
		{"id": "w2", "when": "2026-12-09", "map": "ring26", "map_name": "The Ring", "rounds": 10, "won": true, "place": 1, "of": 3, "winner": "You", "how": "points", "posting": "open_door", "rivals": [{"ai": "hask", "name": "Commodore Hask"}, {"ai": "oren", "name": "Captain Oren"}]},
		{"id": "w3", "when": "2026-12-09", "map": "known24", "map_name": "The Known World", "rounds": 9, "won": true, "place": 1, "of": 3, "winner": "You", "how": "points", "posting": "", "rivals": [{"ai": "quill", "name": "Governor Quill"}]}]
	var rec: Control = ServiceRecord.new()
	rec.main = main
	rec.record = c
	rec.road_prog = {"first_command": {"medal": "", "tries": 2}, "open_door": {"medal": "gold", "tries": 1}, "company_ledger": {"medal": "", "tries": 0}}
	main._swap(rec)
	await p.frames(12)
	var head: Label = rec.find_child("RoadHead", true, false)
	var body: Label = rec.find_child("RoadLines", true, false)
	p.ok(head != null and head.text == "The Marshal's Road: 1 of 10 won" and body != null and body.text.contains("I  First Command: not won yet (2 tries)") and body.text.contains("II  The Open Door: gold")
		and not body.text.contains("Company"), "L4: the record's Road: n of 10 won, each posting fought with its best medal")
	var words: String = ""
	for w in rec.find_children("Words", "Label", true, false):
		words += (w as Label).text + "\n"
	p.ok(words.contains("Posting II, The Open Door (The Ring)") and words.contains("Posting I, First Command (The Isthmus)") and words.contains("The Known World against Quill"),
		"L4: a posting's war is named as the posting in the wars fought; any other by its map")
	var road_r: Rect2 = (rec.find_child("Road", true, false) as Control).get_global_rect()
	var wars_r: Rect2 = (rec.find_child("Wars", true, false) as Control).get_global_rect()
	p.ok(road_r.end.y <= wars_r.position.y and wars_r.end.y <= 900.0 and wars_r.size.y >= 120.0, "L4: the Road block sits above the wars, all within 1440×900 (wars %.0f tall)" % wars_r.size.y)
	await _snap("v28l_record")


# ------------------------------------------------------------------ L3, L7

func _road() -> void:
	main.show_tour()
	await p.frames(20)
	var ts: Control = main.current
	var road: Control = ts.find_child("*", true, false) if ts == null else null
	var stations: Dictionary = {}
	for c in ts.find_children("*", "Control", true, false):
		if c.get("stations") is Dictionary and not (c.get("stations") as Dictionary).is_empty():
			stations = c.get("stations")
			road = c
	var a: Variant = stations.get("first_command")
	var b: Variant = stations.get("open_door")
	var c3: Variant = stations.get("company_ledger")
	p.ok(a != null and b != null and bool(a.open) and bool(b.open) and c3 != null and not bool(c3.open), "L3: First Command and The Open Door both stand open; the third under seal")
	p.ok(a != null and str(a.tooltip_text).contains("in any order") and b != null and str(b.tooltip_text).contains("in any order"), "L3: each open station says the rule: \"%s\"" % (str(b.tooltip_text).replace("\n", " ") if b != null else ""))
	ts.choose("first_command")
	await p.frames(6)
	var rule: Label = null
	## (by its words: the page is built afresh on each choice, and a name the old page still holds is taken)
	for c in ts.find_children("*", "Label", true, false):
		if not c.is_queued_for_deletion() and (c as Label).text == Tour.open_rule_words() and (c as Label).is_visible_in_tree():
			rule = c
	p.ok(rule != null and rule.is_visible_in_tree() and rule.text == Tour.open_rule_words() and rule.get_global_rect().end.y < 900.0, "L3: the open posting's page says it too")
	var take: Button = _button(ts, "Fight it again")
	p.ok(take != null and take.icon != null and take.icon != Style.icon("seal"), "L7: Fight it again doesn't wear the wax seal")
	await _snap("v28l_road")


# ------------------------------------------------------------------ the war

func _war(seed: int) -> void:
	var cfg: Dictionary = Tour.config_for("open_door")
	cfg["seed"] = seed
	cfg["timer"] = 0
	main.start_game(cfg)
	await p.frames(10)
	s = main.session
	gs = main.current
	await _until(func(): return gs._seating_now() or s.phase == Session.Phase.PLANNING, 300)
	if gs._seating_now():
		await _key(KEY_ESCAPE)
	## The Open Door's lands are claimed in turn: ours by the advisor's pick, theirs as the table takes them
	var guard := 0
	while (s.phase == Session.Phase.DRAFT or s.phase == Session.Phase.NONE) and guard < 600:
		guard += 1
		if s.phase == Session.Phase.DRAFT and s.draft_turn() != "" and s.is_human(s.draft_turn()):
			s.claim(s.draft_pick_for("red"))
		elif s.phase == Session.Phase.DRAFT and s.draft_turn() != "":
			s.ai_claim()
		await p.frames(1)
	await _until(func(): return s.phase == Session.Phase.OPENING and s.is_human(s.planner) and not gs._seating_now(), 600)
	await p.frames(10)
	s.auto_deploy()
	s.lock()
	await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")), 900)
	gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 900)
	await _until(func(): return _howto() == null and _dialog() == null, 300)
	await p.frames(20)
	p.ok(s.phase == Session.Phase.PLANNING and Tour.posting_of(s.config) == "open_door", "a war on Posting II, The Open Door, at its first orders (round %d)" % s.world.round)


func _howto() -> Control:
	for c in gs.get_children():
		if c is HowTo and not c.is_queued_for_deletion():
			return c
	return null


func _dialog() -> Control:
	for c in gs.get_children():
		if c is PlanDialog and not c.is_queued_for_deletion():
			return c
	return null


func _button(root: Node, words: String) -> Button:
	if root == null:
		return null
	for c in root.find_children("*", "Button", true, false):
		if (c as Button).is_visible_in_tree() and (c as Button).text.contains(words):
			return c
	return null


func _texts(c: Node) -> String:
	if c == null or not is_instance_valid(c):
		return ""
	var out := ""
	if c is Label:
		out += (c as Label).text + "\n"
	for k in c.get_children():
		out += _texts(k)
	return out


func _move(at: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = at
	e.global_position = at
	e.relative = Vector2(4, 0)
	p.get_viewport().warp_mouse(at)
	p.get_viewport().push_input(e)


func _click(at: Vector2) -> void:
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.position = at
		e.global_position = at
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		p.get_viewport().push_input(e)


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = p.get_viewport().get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR") + "/" + name + ".png")


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = pressed
		p.get_viewport().push_input(e)
		await p.frames(1)


func _until(cond: Callable, most: int) -> void:
	var guard := 0
	while not cond.call() and guard < most:
		guard += 1
		await p.frames(1)
