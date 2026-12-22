## v2.7, the record lane: what a war leaves behind. A real war played through the game screen to its end
## (Dad against Varek and Oren on the Known World, the advisor's plan every round), then, as facts, at
## 1440×900 and at Large text (1252×783):
## - the ending: the headline whole and nothing over it (a rival's bubble put up on purpose is taken down),
##   how it was won in the war's own words, the closing words printed, the standings in plain words, the
##   chronicle of six to ten lines, the decorations pinned on and the rank, every button whole on the screen;
## - after the tutorial: "Now a real war" first, "Play the tutorial again" second, the short standings;
## - the map played back: it plays on its own, the board's lands are each round's, the scrubber takes a
##   click, the chronicle's line lands on its round, the last round is the world the war ended on, Esc closes;
## - a Capital war and a Secret orders war, each won by a claim held through a round (played by the commanders,
##   Dad's chair handed back for the ending): the claim in a sentence, the crowns and who holds them, every order
##   opened, the claim told in the chronicle and marked on the reel and beside the winner's name;
## - the service record, through the ending's own button: the rank, the case of 29 (the won ones lit), the
##   six commanders, the war in the list, Back to the title; and a seasoned record, to see it full.
## The career is kept in a file of the probe's own: the player's is never touched (a fact at the end).
##   SHOT_DIR=/dir ./scripts/shot.sh v27r
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Counsel := preload("res://game/core/counsel.gd")
const Career := preload("res://game/core/career.gd")
const Chronicle := preload("res://game/ui/chronicle.gd")
const ServiceRecord := preload("res://game/ui/service_record.gd")
const Medal := preload("res://game/ui/medal.gd")
const Style := preload("res://game/core/style.gd")

const SCREENS := [
	[Vector2i(1440, 900), 1.0, "1440"],
	[Vector2i(1440, 900), 1.15, "large"], ## Large text: 1252×783 of the game's own pixels
]
const PROBE_CAREER := "user://probe_career_v27r.json"

var p
var main: Control
var gs: Control
var s: Node


func run(probe) -> void:
	p = probe
	Settings.data["speed"] = "fast"
	Settings.data["battles"] = "off"
	Settings.data["roll_yourself"] = false
	## the player's own record, as it stands before: the probe keeps its career in a file of its own
	var had: bool = FileAccess.file_exists(Career.DEFAULT_PATH)
	var stamp: int = FileAccess.get_modified_time(Career.DEFAULT_PATH) if had else 0
	_rm(PROBE_CAREER)
	Career.PATH = PROBE_CAREER
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().min_size = Vector2i(200, 200)
	await _on(SCREENS[0])
	main.start_game({"map": "res://maps/known24.json", "seed": 2707, "length": "short", "timer": 0, "deal": "random", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"},
		{"id": "green", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"}]})
	await p.frames(10)
	s = main.session
	gs = main.current
	await _play_war()
	p.lap("the war")
	if s.phase != Session.Phase.GAME_OVER:
		return
	await _ending()
	await _tutorial_ending()
	await _posting_endings()
	await _film()
	await _claim_endings()
	await _record()
	await _seasoned()
	await _on(SCREENS[0])
	_rm(PROBE_CAREER)
	Career.PATH = Career.DEFAULT_PATH
	p.ok(FileAccess.file_exists(Career.DEFAULT_PATH) == had and (not had or FileAccess.get_modified_time(Career.DEFAULT_PATH) == stamp),
		"the player's own service record is exactly as it was (%s)" % ("there, untouched" if had else "none, and none made"))
	p.log("v27r probe done")


# ------------------------------------------------------------------ the war

func _play_war() -> void:
	## the advisor's plan sealed every round, every report read, as a player who trusts him would
	var guard := 0
	var end: int = Time.get_ticks_msec() + 600000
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
	p.ok(s.phase == Session.Phase.GAME_OVER, "a real war plays to its end through the game screen (round %d, %s won)" % [s.world.round, s.name_of(s.winner) if s.winner != "" else "nobody"])


# ------------------------------------------------------------------ the ending

func _ending() -> void:
	var go: Control = gs.game_over
	await _until(func(): return go.visible, 900)
	p.ok(go.visible, "the ending is shown")
	await p.secs(1.0)
	await _snap("01_ending_unfolding")
	await _count_after_medals(go)
	go.finish()
	await p.frames(10)
	var o: Dictionary = s.outcome()
	var c: Dictionary = go.career
	p.ok(not c.is_empty() and bool(c["counted"]) and int(Career.read()["wars"]) == 1, "the war goes in the service record, once (%d merit: %s)" % [int(Career.read()["merit"]), str(c.get("merit", []))])
	var how: Label = go.find_child("How", true, false)
	p.ok(how != null and how.text != "" and how.text == go.how_words() and not o.is_empty(), "how it was won, in the war's own words (%s: \"%s\")" % [str(o.get("how", "")), how.text if how else ""])
	var said: Control = go.find_child("Said", true, false)
	p.ok(said != null and said.is_visible_in_tree() and not go.said.is_empty() and _text_of(said).contains(str(go.said[-1][1])), "the closing words are printed, not only heard (\"%s\")" % (str(go.said[-1][1]) if not go.said.is_empty() else ""))
	var grid: GridContainer = go.find_child("Standings", true, false)
	var heads: Array = []
	if grid != null:
		for i in grid.columns:
			heads.append((grid.get_child(i) as Label).text)
	p.ok(grid != null and heads.has("The dice") and heads.has("Lands taken") and not heads.has("Luck") and not heads.has("Sets"), "the standings in plain words (%s)" % ", ".join(PackedStringArray(heads)))
	var lines: Control = go.find_child("Lines", true, false)
	var n: int = lines.get_child_count() if lines != null else 0
	p.ok(n >= Chronicle.LEAST and n <= Chronicle.MOST and n == go.told.size(), "the chronicle: %d lines, the opening first and the ending last" % n)
	for l in go.told:
		p.log("  chronicle r%d  %s" % [int(l["round"]), str(l["text"])])
	var medals: Array = c.get("medals", [])
	_shelf_facts(go, medals, "1440")
	var rank_box: Control = go.find_child("Rank", true, false)
	p.ok(rank_box != null and _text_of(rank_box).contains(str(c["rank_after"]["name"]).to_upper()) and int(c["rank_after"]["index"]) > int(c["rank_before"]["index"]),
		"the rank: %s to %s, and how far to the next" % [str(c["rank_before"]["name"]), str(c["rank_after"]["name"])])
	## settled, the plate's line names the next rank from the rank it now shows (it counts up through the ranks
	## as the ceremony unfolds: until the promotion beat, it says only the merit)
	var words: String = go.next_words(c["rank_after"])
	p.ok(_text_of(rank_box).contains(words) and not _text_of(rank_box).contains(str(c["rank_before"]["name"]).to_upper() + "
"),
		"settled, the rank's line follows the rank it shows: \"%s\"" % words)
	## a rival's bubble put up over the ending is taken down before it can stand over the headline
	var face: Control = null
	for f in gs.roster.faces.values():
		face = f
	if face != null:
		face.say_text("I won? I won! Somebody tell my mother!", 4.0)
	await p.frames(3)
	var bubble_up := false
	for f in gs.roster.faces.values():
		var b: Variant = f.get("_bubble")
		bubble_up = bubble_up or (b is Control and (b as Control).visible)
	p.ok(face != null and not bubble_up, "nothing stands over the ending's headline: a rival's bubble is taken down")
	for sc in SCREENS:
		await _on(sc)
		go.finish()
		await p.frames(6)
		_settled(go, "the ending at %s" % sc[2])
		await _snap("02_ending_" + sc[2])
		_fits(go, "the ending at %s" % sc[2])
		var head: Label = go.find_child("Headline", true, false)
		var hw: float = head.get_theme_font("font").get_string_size(head.text, HORIZONTAL_ALIGNMENT_LEFT, -1, head.get_theme_font_size("font_size")).x
		p.ok(head.get_global_rect().size.x >= hw - 1.0 and _inside(head), "%s: the headline whole (\"%s\")" % [sc[2], head.text])
		_shelf_facts(go, c.get("medals", []), sc[2])
		var lines_box: Control = go.find_child("Lines", true, false)
		var last_line: Control = lines_box.get_child(lines_box.get_child_count() - 1) if lines_box != null and lines_box.get_child_count() > 0 else null
		var scroll: Control = go.get("_chron_scroll")
		p.ok(last_line != null and scroll != null and last_line.get_global_rect().end.y <= scroll.get_global_rect().end.y + 1.0,
			"%s: the chronicle whole, its ending line in sight" % sc[2])
		_chron_top(go, sc[2])
		var chart: Control = null
		for k in go.find_children("*", "", true, false):
			if k.get("mode") != null and k.get("session") != null and k.has_method("_draw"):
				chart = k
		p.ok(chart != null and chart.size.y >= 110.0, "%s: the chart has room (%d px tall)" % [sc[2], int(chart.size.y) if chart else 0])
	await _on(SCREENS[0])
	await _unsaved(go)


func _chron_top(go: Control, tag: String) -> void:
	## (the pre-walk's 03b at Large) the chronicle at rest: no line cut across the top of its panel, the newest whole
	var scroll: ScrollContainer = go.get("_chron_scroll")
	var lines_box: Control = go.find_child("Lines", true, false)
	if scroll == null or lines_box == null or lines_box.get_child_count() == 0:
		p.fail("%s: the chronicle's scroll and lines" % tag)
		return
	var top: float = float(scroll.scroll_vertical)
	var cut := 0
	var first_seen := ""
	for ln in lines_box.get_children():
		var y0: float = (ln as Control).position.y
		var y1: float = y0 + (ln as Control).size.y
		if y0 < top - 0.5 and y1 > top + 0.5:
			cut += 1
		if first_seen == "" and y0 >= top - 0.5:
			first_seen = _text_of(ln).strip_edges().left(40)
	var last: Control = lines_box.get_child(lines_box.get_child_count() - 1)
	var whole_last: bool = last.position.y + last.size.y <= top + scroll.size.y + 1.0
	p.ok(cut == 0 and whole_last, "%s: the chronicle at rest, its top line whole (scrolled %d px, from \"%s…\") and its last in sight" % [tag, int(top), first_seen])


func _count_after_medals(go: Control) -> void:
	## (the pre-walk's v23 shot) the count of the rest ("and 3 more in your service record") comes in only once the
	## decorations it follows are on the shelf: never alone in an empty strip while the ceremony unfolds
	var shelf: Control = go.find_child("Medals", true, false)
	var more: Label = go.find_child("More", true, false)
	if shelf == null or more == null:
		p.fail("the shelf and its count")
		return
	var early := 0
	var frames := 0
	while frames < 600 and more.modulate.a < 0.99:
		var room: Rect2 = shelf.get_global_rect().grow(1.0)
		var any_waiting := false
		for k in shelf.get_children():
			if k == more or not (k is Control) or not room.encloses((k as Control).get_global_rect()):
				continue
			for md in (k as Control).get_children():
				if md.get_script() == Medal and (md as Control).modulate.a < 0.01:
					any_waiting = true
		if any_waiting and more.modulate.a > 0.01:
			early += 1
		frames += 1
		await p.frames(1)
	p.ok(early == 0 and more.modulate.a >= 0.99, "the count of the rest comes in after the decorations on the shelf, never before them (%d frames watched, \"%s\")" % [frames, more.text])


func _unsaved(go: Control) -> void:
	## (RV-009 F2) a record that can't be written: the ending says so, and claims neither the rank nor the record
	var keep: String = Career.PATH
	Career.PATH = "user://no_such_folder_v27r/career.json"
	go.show_result()
	go.finish()
	await p.frames(6)
	var c: Dictionary = go.career
	var rank_box: Control = go.find_child("Rank", true, false)
	var said: String = _text_of(rank_box) if rank_box != null else ""
	var more: Label = go.find_child("More", true, false)
	p.ok(bool(c.get("unsaved", false)) and not bool(c.get("counted", true)) and said.contains("NOT KEPT") and said.contains("couldn't be written") and not said.contains("PROMOTED")
		and said.contains(str(c["rank_before"]["name"]).to_upper()) and (more == null or not more.text.contains("service record")) and not FileAccess.file_exists(Career.PATH),
		"a record that can't be written: the ending says the war isn't kept, and claims no promotion (\"%s\")" % said.replace("\n", " / ").strip_edges())
	Career.PATH = keep
	go.show_result()
	go.finish()
	await p.frames(6)


func _settled(go: Control, tag: String) -> void:
	## a settled ending covers the war: the ending itself fully drawn (not part-way through its fade), its painting
	## and the shade over it whole-screen and opaque, and the ending the last thing the game screen draws
	var vis: Rect2 = main.get_viewport().get_visible_rect().grow(-1.0)
	var art: Control = go.get_node_or_null("Backdrop")
	var shade: Control = go.get_node_or_null("Shade")
	var art_full: bool = art != null and art.is_visible_in_tree() and art.get_global_rect().encloses(vis) and is_equal_approx(art.modulate.a, 1.0)
	var shade_full: bool = shade != null and shade.get_global_rect().encloses(vis)
	var tex: Texture2D = null
	for c in ([art] + (art.find_children("*", "TextureRect", true, false) if art != null else [])):
		if c is TextureRect and (c as TextureRect).texture != null:
			tex = (c as TextureRect).texture
	var above := 0
	var gp: Node = go.get_parent()
	for i in range(go.get_index() + 1, gp.get_child_count()):
		var sib: Node = gp.get_child(i)
		if sib is Control and (sib as Control).is_visible_in_tree() and (sib as Control).mouse_filter != Control.MOUSE_FILTER_IGNORE and (sib as Control).get_global_rect().size.x > 10.0:
			above += 1
	p.ok(is_equal_approx(go.modulate.a, 1.0) and art_full and shade_full and tex != null and above == 0,
		"%s: nothing of the war shows through the settled ending (drawn at %.2f, its painting %s, nothing over it: %d)" % [tag, go.modulate.a, "whole-screen and opaque" if art_full and tex != null else "MISSING or short", above])


func _shelf_facts(go: Control, medals: Array, tag: String) -> void:
	## every decoration on the shelf is pinned on (at its full size, not see-through), those that don't fit are
	## counted in "and N more", and every one is either on the shelf or in that count
	var shelf: Control = go.find_child("Medals", true, false)
	if shelf == null:
		p.fail("%s: the decorations' shelf" % tag)
		return
	var room: Rect2 = shelf.get_global_rect().grow(1.0)
	var on_shelf: Array = []
	var pinned := true
	for id in medals.slice(0, go.SHOWN):
		var md: Control = go.find_child("Medal_" + str(id), true, false)
		if md != null and room.encloses(md.get_global_rect()):
			on_shelf.append(str(Career.medal(str(id)).get("name", id)))
			pinned = pinned and is_equal_approx(md.modulate.a, 1.0) and md.scale.is_equal_approx(Vector2.ONE)
	var more: Label = shelf.get("more")
	var left: int = int(more.text.get_slice(" ", 1)) if more != null and more.text != "" else 0
	if more != null and more.text != "" and left == 0:
		## v2.8.4 (J1): the ones the shelf can't hold are named, not counted
		for id in medals:
			if not on_shelf.has(str(Career.medal(str(id)).get("name", id))) and more.text.contains(str(Career.medal(str(id)).get("name", id)).trim_prefix("The ")):
				left += 1
	var road_n: int = 1 if not go.road.is_empty() else 0
	p.ok(pinned and medals.has("ribbon") and not on_shelf.is_empty() and on_shelf.size() + left + road_n >= medals.size() + road_n and _inside(shelf),
		"%s: the decorations pinned on: %s%s" % [tag, ", ".join(PackedStringArray(on_shelf)), (" (and %d more)" % left) if left > 0 else ""])
	var pics := _pictured_as_installed(go, medals.slice(0, go.SHOWN))
	p.ok(pics[0], "%s: each decoration on the shelf as its picture where one is installed, its drawing where not (%d of %d pictured)" % [tag, pics[1], pics[2]])


func _pictured_as_installed(root: Node, ids: Array) -> Array:
	## [every medal found shows its picture exactly when one is installed, how many pictured, how many found]
	var agree := true
	var n := 0
	var found := 0
	for id in ids:
		var md: Control = root.find_child("Medal_" + str(id), true, false)
		if md == null:
			continue
		found += 1
		var has: bool = ResourceLoader.exists(Medal.ART % str(id))
		agree = agree and md.pictured() == has
		n += 1 if has else 0
	return [agree and found > 0, n, found]


func _posting_endings() -> void:
	## a posting on the Marshal's Road: the Road's own answer (the tour lane's Tour.war_ended), its terms
	## ticked off above the chronicle, and Back to the Road first. Then a medal earned in a war lost: the
	## ending leads with it (a Road answer handed in, as Highford's would be)
	var go: Control = gs.game_over
	var had_road: bool = FileAccess.file_exists("user://tour.json")
	var road_stamp: int = FileAccess.get_modified_time("user://tour.json") if had_road else 0
	s.config["tour"] = {"posting": "first_command"}
	go.show_result()
	go.finish()
	await p.frames(10)
	var r: Dictionary = go.road
	var panel: Control = go.find_child("Posting", true, false)
	var ticks := 0
	for l in (panel.find_children("*", "Label", true, false) if panel != null else []):
		ticks += 1 if (l as Label).text.begins_with("✔") or (l as Label).text.begins_with("✘") or (l as Label).text.begins_with("–  ") else 0
	p.ok(not r.is_empty() and panel != null and ticks == (r.get("terms", []) as Array).size() and ticks == 3, "a posting's ending: the Road's answer (%s, medal \"%s\") and its three terms ticked off" % [str(r.get("name", "")), str(r.get("medal", ""))])
	var first := ""
	for b in go.find_children("*", "Button", true, false):
		if (b as Button).text in ["Back to the Road", "Fight it again", "Play again", "Now a real war"] and first == "":
			first = (b as Button).text
	var door: bool = main.has_method("show_tour") or ResourceLoader.exists("res://game/ui/tour_screen.gd")
	p.ok(first == ("Back to the Road" if door else "Fight it again"), "and the first way on is %s (%s)" % [first, "the Road's screen is in this build" if door else "no Road screen in this branch: it shows once the shell's door is merged"])
	p.ok(FileAccess.file_exists("user://tour.json") == had_road and (not had_road or FileAccess.get_modified_time("user://tour.json") == road_stamp), "the player's own Road is untouched")
	## Highford: the pass held, the war lost
	go.road_given = {"posting": "highford", "name": "The Pass at Highford", "medal": "bronze", "was": "", "best": "bronze", "won": true, "next": "crown_for_taking",
		"opened": ["crown_for_taking"], "baton": false, "rounds": 7, "terms": [
			{"medal": "bronze", "text": "Hold Highford when the war ends.", "met": true},
			{"medal": "silver", "text": "Never lose it, not for a single round.", "met": false},
			{"medal": "gold", "text": "Win the war as well.", "met": false}]}
	s.config["tour"] = {"posting": "highford"}
	go.show_result()
	go.finish()
	await p.frames(10)
	var head: Label = go.find_child("Headline", true, false)
	var how: Label = go.find_child("How", true, false)
	p.ok(not s.is_human(s.winner) and head.text == "Bronze for The Pass at Highford" and how.text.begins_with(Chronicle.short_name(s, s.winner)) and how.text.contains("done all the same"),
		"a medal earned in a war lost leads: \"%s\" / \"%s\"" % [head.text, how.text])
	var road_md: Control = go.find_child("Medal_road", true, false)
	p.ok(road_md != null and bool(road_md.get("earned")) and go.find_child("Posting", true, false) != null, "the posting's bronze on the shelf, its terms above the chronicle")
	for sc in SCREENS:
		await _on(sc)
		go.finish()
		await p.frames(8)
		_settled(go, "the posting's ending at %s" % sc[2])
		await p.frames(3) ## (the chronicle comes to rest a frame or two after the window's size changes)
		await _snap("03b_posting_" + sc[2])
		_fits(go, "the posting's ending at %s" % sc[2])
		_chron_top(go, "the posting's ending at %s" % sc[2])
	await _on(SCREENS[0])
	## (RV-009 F2, the Road's half) the Road couldn't write its file: the medal earned isn't claimed as kept, nor what
	## it would have opened
	var opened_before: bool = not (go.road.get("opened", []) as Array).is_empty()
	go.road_given = go.road_given.merged({"unsaved": true, "counted": false}, true)
	go.show_result()
	go.finish()
	await p.frames(6)
	var news: Label = go.find_child("RoadNews", true, false)
	var road_box: Control = go.find_child("RoadMedal", true, false)
	p.ok(opened_before and news != null and news.text.contains("isn't kept") and not news.text.contains("opens on the Road") and road_box != null and _text_of(road_box).contains("not kept"),
		"the Road couldn't be written: the posting's medal said not kept, nothing claimed opened (\"%s\")" % (news.text if news else ""))
	go.road_given = {}
	s.config.erase("tour")
	go.show_result()
	go.finish()
	await p.frames(6)


func _tutorial_ending() -> void:
	## (the review of Dad's first hour) after the tutorial, the ending leads on to a real war
	var go: Control = gs.game_over
	s.config["tutorial"] = true
	go.show_result()
	go.finish()
	await p.frames(10)
	_settled(go, "the tutorial's ending")
	var btns: Array = []
	for b in go.find_children("*", "Button", true, false):
		if (b as Button).text in ["Now a real war", "Play the tutorial again", "Play again", "Rematch", "Service record", "Main menu"]:
			btns.append((b as Button).text)
	p.ok(btns.size() >= 3 and btns[0] == "Now a real war" and btns[1] == "Play the tutorial again" and not btns.has("Play again") and not btns.has("Rematch"), "after the tutorial: %s" % " · ".join(PackedStringArray(btns)))
	var grid: GridContainer = go.find_child("Standings", true, false)
	p.ok(grid != null and grid.columns == 5, "and the short standings (%d columns)" % (grid.columns if grid else 0))
	await _on(SCREENS[1])
	await p.frames(4)
	_settled(go, "the tutorial's ending at large")
	await _snap("03_tutorial_ending_large")
	_fits(go, "the tutorial's ending at large")
	s.config.erase("tutorial")
	go.show_result()
	go.finish()
	await _on(SCREENS[0])
	await p.frames(6)
	var rematch: Button = _button(go, "Rematch")
	p.ok(rematch != null and _button(go, "Play again") != null and _button(go, "Service record") != null, "an ordinary war: Play again, Rematch, Service record, Main menu")


# ------------------------------------------------------------------ the map played back

func _film() -> void:
	var go: Control = gs.game_over
	var watch: Button = _button(go, "Watch it played back")
	p.ok(watch != null, "the ending offers the war played back")
	await _click(watch)
	await p.frames(10)
	var film: Control = go.film
	p.ok(film != null and film.is_visible_in_tree() and film.at == 0, "it opens on the deployment")
	if film == null:
		return
	var rounds: Array = film.an["rounds"]
	await p.secs(7.0)
	p.ok(film.at >= 1, "and plays on by itself (round %d of %d after 7 s)" % [film.at, rounds.size() - 1])
	film.playing = false
	## the scrubber takes a click: its middle is the middle of the war
	var mid: int = (rounds.size() - 1) / 2
	var sc_rect: Rect2 = film._scrub.get_global_rect()
	var x: float = sc_rect.position.x + 18.0 + (sc_rect.size.x - 36.0) * float(mid) / float(rounds.size() - 1)
	await _click_at(Vector2(x, sc_rect.get_center().y))
	await p.frames(6)
	p.ok(film.at == mid and _owners_match(film.board.world, rounds[mid]["own"]), "a click on the reel shows round %d, its lands as they stood" % int(rounds[mid]["round"]))
	film.show_round(0)
	film.show_round(rounds.size() - 1)
	film.show_round(mid)
	await p.frames(2)
	p.ok((film.board.get("fx") as Array).is_empty(), "dragged along the reel, the board keeps none of a round's flourishes over another's")
	## each of the chronicle's lines lands on its round
	var lands_right := true
	var landed := 0
	for i in rounds.size():
		film.show_round(i, true)
		var rn: int = int(rounds[i]["round"])
		for l in film.told:
			if int(l["round"]) == rn and (rn > 0 or i == 0):
				landed += 1
				lands_right = lands_right and film._caption.text.contains(str(l["text"]))
	p.ok(lands_right and landed >= film.told.size() - 1, "every line of the chronicle lands on its own round (%d of %d)" % [landed, film.told.size()])
	film.show_round(rounds.size() - 1)
	await p.frames(4)
	var last_ok := true
	for t in s.world.territories.keys():
		var o: String = str(s.world.territories[t].owner)
		var shown: String = str(film.board.world.territories[t].owner) if film.board.world.territories.has(t) else "?"
		last_ok = last_ok and o == shown
	p.ok(last_ok, "its last round is the world the war ended on, land for land")
	film.show_round(mid)
	await p.secs(1.2)
	for sc in SCREENS:
		await _on(sc)
		await p.frames(10)
		await _snap("04_played_back_" + sc[2])
		_fits(film, "the playback at %s" % sc[2])
		p.ok(film.board.size.x >= 500.0 and film.board.size.y >= 280.0, "%s: the map has room (%s)" % [sc[2], str(Vector2i(film.board.size))])
	await _on(SCREENS[0])
	await _key(KEY_ESCAPE)
	await p.frames(10)
	p.ok(go.film == null and go.visible, "Esc puts it away, back on the ending")


# ------------------------------------------------------------------ the claim: a Capital war, Secret orders

const CLAIM_CAREER := "user://probe_career_v27r_claims.json"
const FOUR := [{"id": "red", "name": "Dad", "kind": "ai", "ai": "varek", "portrait": "player"},
	{"id": "blue", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"},
	{"id": "green", "name": "Commodore Hask", "kind": "ai", "ai": "hask", "portrait": "hask"},
	{"id": "gold", "name": "Governor Quill", "kind": "ai", "ai": "quill", "portrait": "quill"}]


func _claim_war(victory: String, seeds: Array) -> Node:
	## a war won the table's own way, by a claim held through a round: played by the commanders themselves on the
	## Known World (Dad's chair handed back to him for the ending, as a test reads a war), the first of the seeds
	## that ends so
	for seed in seeds:
		var w: Node = Session.new()
		w.instant = true
		p.get_tree().root.add_child(w)
		w.new_game({"map": "res://maps/known24.json", "seed": int(seed), "length": "standard", "deal": "random", "victory": victory, "seats": FOUR.duplicate(true)})
		var guard := 0
		while w.phase != Session.Phase.GAME_OVER and guard < 400:
			guard += 1
			if w.phase == Session.Phase.CINEMA:
				w.cinema_done()
			elif w.phase == Session.Phase.RECAP:
				w.next_round()
			else:
				break
		var o: Dictionary = w.outcome()
		var d: Dictionary = o.get("detail", {})
		if str(o.get("how", "")) == victory and not bool(d.get("count", false)) and int(d.get("since", 0)) < int(d.get("round", 0)):
			w.seats[0]["kind"] = "human"
			p.log("  a %s war won by a claim: seed %d, %s, claim made in round %d and held through round %d" % [victory, int(seed), str(w.name_of(w.winner)), int(d["since"]), int(d["round"])])
			return w
		w.queue_free()
	return null


func _claim_endings() -> void:
	## both new ways to win end on a claim held through a round: the ending says so in a sentence; a Capital war
	## shows each crown where it stands and who holds it, a Secret orders war every order opened; the chronicle
	## tells the claim, and the playback marks it on the reel and beside the claimant's name. (A career file of
	## their own: the war in Dad's record stays the one he played.)
	var go: Control = gs.game_over
	_rm(CLAIM_CAREER)
	Career.PATH = CLAIM_CAREER
	for spec in [["capitals", range(70, 100), "08_capital_war"], ["orders", range(90, 120), "09_secret_orders"]]:
		var victory: String = spec[0]
		var w: Node = _claim_war(victory, spec[1])
		p.ok(w != null, "a %s war played by the commanders to a claim held" % ("Capital" if victory == "capitals" else "Secret orders"))
		if w == null:
			continue
		go.session = w
		go.show_result()
		go.finish()
		await p.frames(10)
		var o: Dictionary = w.outcome()
		var d: Dictionary = o["detail"]
		var how: Label = go.find_child("How", true, false)
		var want: String = "claim stood" if victory == "capitals" else "sealed orders, carried out:"
		p.ok(how != null and how.text == Chronicle.how_said(w) and how.text.contains(want) and how.text.contains("round %d" % int(d["since"])) and not how.text.contains("80%"),
			"%s: how it was won, the claim in a sentence (\"%s\")" % [victory, how.text if how else ""])
		if victory == "capitals":
			var list: Control = go.find_child("CrownList", true, false)
			var crowns: Array = (w.crowns() as Dictionary).get("crowns", [])
			var right: bool = list != null and list.get_child_count() == crowns.size() and crowns.size() >= 3
			var said: Array = []
			for i in (crowns.size() if right else 0):
				var c: Dictionary = crowns[i]
				var t: String = (list.get_child(i) as Label).text
				var holder: String = str(c["holder"])
				var who: String = "yours" if holder == "red" and holder == str(c["home"]) else (Style.who(Chronicle.short_name(w, holder)) if holder != "" else "nobody")
				right = right and t.contains(w.hex_name(str(c["land"]))) and t.contains(who)
				said.append(t)
			p.ok(right, "the crowns: each where it stands, whose it was and who holds it (%s)" % " | ".join(PackedStringArray(said)))
			p.ok(go.find_child("Orders", true, false) == null, "and no sealed orders in a Capital war")
		else:
			var grid_o: Control = go.find_child("OrderList", true, false)
			var lines_o: Array = []
			for i in (range(0, grid_o.get_child_count() - 1, 2) if grid_o != null else []):
				lines_o.append("%s %s" % [(grid_o.get_child(i) as Label).text, (grid_o.get_child(i + 1) as Label).text])
			var dealt := 0
			for seat in w.seats:
				dealt += 0 if (w.orders_of(str(seat["id"])) as Dictionary).is_empty() else 1
			var winner_line := ""
			for t in lines_o:
				if str(t).contains(Style.who(Chronicle.short_name(w, w.winner), true) + ","):
					winner_line = str(t)
			p.ok(dealt >= 3 and lines_o.size() == dealt and winner_line.begins_with("✔") and winner_line.contains("carried out"),
				"every sealed order opened, the winner's carried out (%s)" % " | ".join(PackedStringArray(lines_o)))
			p.ok(go.find_child("Crowns", true, false) == null, "and no crowns in a Secret orders war")
		var claim_line := ""
		for l in go.told:
			if str(l["kind"]) == "claim" and int(l["round"]) == int(d["since"]):
				claim_line = str(l["text"])
		p.ok(claim_line != "", "the chronicle tells the claim, in round %d (\"%s\")" % [int(d["since"]), claim_line])
		for l in go.told:
			p.log("  %s chronicle r%d  %s" % [victory, int(l["round"]), str(l["text"])])
		for sc in SCREENS:
			await _on(sc)
			go.finish()
			await p.frames(8)
			_settled(go, "the %s ending at %s" % [victory, sc[2]])
			await _snap("%s_%s" % [spec[2], sc[2]])
			_fits(go, "the %s ending at %s" % [victory, sc[2]])
			var lines_box: Control = go.find_child("Lines", true, false)
			var last_line: Control = lines_box.get_child(lines_box.get_child_count() - 1) if lines_box != null and lines_box.get_child_count() > 0 else null
			var scroll: Control = go.get("_chron_scroll")
			p.ok(last_line != null and scroll != null and scroll.size.y >= 120.0, "%s: the chronicle has room beside the %s (%d px)" % [sc[2], "crowns" if victory == "capitals" else "orders", int(scroll.size.y) if scroll else 0])
			## the chronicle follows the pen: settled, the claim's line and the ending's are both in sight
			var claim_ctl: Control = null
			for ln in (lines_box.get_children() if lines_box != null else []):
				if _text_of(ln).contains(claim_line) and claim_line != "":
					claim_ctl = ln
			await p.frames(2)
			var view: Rect2 = scroll.get_global_rect().grow(1.0) if scroll != null else Rect2()
			p.ok(claim_ctl != null and last_line != null and view.encloses(claim_ctl.get_global_rect()) and view.encloses(last_line.get_global_rect()),
				"%s: settled, the chronicle rests on the claim and the ending, both in sight" % sc[2])
			_chron_top(go, "the %s ending at %s" % [victory, sc[2]])
		await _on(SCREENS[0])
		## the playback, at the claim: a seal on the reel, and the claim (and a Capital war's crowns) beside the name
		var film: Control = go.open_film(go._index_of_round(int(d["since"])))
		await p.secs(0.6) ## (its fade in done: nothing of the ending through it)
		await p.frames(4)
		p.ok(not film.playing and film._play.text.contains("Play"), "opened at a line's round, the playback waits there, its button saying Play")
		var tag: String = (film._ledger[str(w.winner)]["tag"] as Label).text
		var mark: String = str(film._scrub.marks.get(film.at, ""))
		p.ok(tag.contains("CLAIM") and (victory != "capitals" or tag.contains("♛")) and mark == "claim" and film._caption.text.contains(claim_line),
			"%s, played back at round %d: \"%s\" beside %s, a seal on the reel, the claim in the caption" % [victory, int(d["since"]), tag, Chronicle.short_name(w, w.winner)])
		await _snap("%s_played_back" % spec[2])
		film.show_round(film.an["rounds"].size() - 1, true)
		await p.frames(2)
		p.ok((film._ledger[str(w.winner)]["tag"] as Label).text.contains("CLAIM"), "and the claim still stands beside the winner's name as the war ends")
		film.close()
		await p.frames(6)
		w.queue_free()
	go.session = s
	Career.PATH = PROBE_CAREER
	_rm(CLAIM_CAREER)
	go.show_result()
	go.finish()
	await p.frames(6)


func _owners_match(w, own: Dictionary) -> bool:
	for land in own.keys():
		var ts = w.get_territory(str(land))
		var o: String = str(ts.owner) if ts != null else ""
		if (o if o != "unoccupied" else "") != str(own[land]):
			return false
	return true


# ------------------------------------------------------------------ the service record

func _record() -> void:
	var go: Control = gs.game_over
	await _click(_button(go, "Service record"))
	await p.frames(20)
	var rec: Control = main.current
	p.ok(rec != null and rec.get_script() == ServiceRecord, "the ending's Service record opens the service record")
	if rec == null or rec.get_script() != ServiceRecord:
		return
	var c: Dictionary = Career.read()
	await _record_facts(rec, c, "Dad's")
	for sc in SCREENS:
		await _on(sc)
		await p.frames(8)
		await _snap("05_record_" + sc[2])
		_fits(rec, "Dad's service record at %s" % sc[2])
		_wars_whole(rec, "Dad's service record at %s" % sc[2])
	var list: Control = rec.find_child("List", true, false)
	p.ok(list != null and list.get_child_count() == 1 and _text_of(list).contains("Known World"), "the war is in the list of wars fought (%s)" % (_text_of(list).strip_edges() if list else ""))
	await _on(SCREENS[0])
	await _click(_button(rec, "Back"))
	await p.frames(20)
	p.ok(main.current != null and main.current == gs and gs.game_over.visible, "Back leads back to the war's ending (v2.8.4, J5)")


func _wars_whole(rec: Control, tag: String) -> void:
	## (the pre-walk's 05_record at Large) each war in the list in its words whole: wrapped where the row is short of
	## room, never trimmed to "Oren won, o…"
	var list: Control = rec.find_child("List", true, false)
	var n := 0
	var whole := true
	var most := 1
	for row in (list.get_children() if list != null else []):
		var w: Label = row.find_child("Words", false, false)
		if w == null:
			continue
		n += 1
		most = maxi(most, w.get_line_count())
		whole = whole and not w.clip_text and w.text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING and w.get_visible_line_count() >= w.get_line_count() \
			and w.get_global_rect().end.x <= list.get_global_rect().end.x + 1.0
	p.ok(n > 0 and whole, "%s: each war in the list in its words whole (%d of them, up to %d lines)" % [tag, n, most])


func _record_facts(rec: Control, c: Dictionary, whose: String) -> void:
	var r: Dictionary = Career.rank(c)
	var rn: Label = rec.find_child("RankName", true, false)
	p.ok(rn != null and rn.text == str(r["name"]).to_upper(), "%s record: the rank, %s, and the way to the next (%s)" % [whose, str(r["name"]), str(r["asks"])])
	var grid: Control = rec.find_child("Grid", true, false)
	var lit := 0
	var cells := 0
	if grid != null:
		for cell in grid.get_children():
			cells += 1
			for md in cell.get_children():
				if md.get_script() == Medal and bool(md.get("earned")):
					lit += 1
	p.ok(cells == Career.MEDALS.size() and lit == (c["medals"] as Dictionary).size(), "%s record: the case of %d, %d of them won and lit" % [whose, cells, lit])
	## v2.7: each as its picture where one is installed, its drawing where not; one not yet won its shadow either way
	var agree := true
	var pictured := 0
	var shaded := true
	if grid != null:
		for cell in grid.get_children():
			var mid: String = str(cell.name).trim_prefix("Cell_")
			for md in cell.get_children():
				if md.get_script() != Medal:
					continue
				var has: bool = ResourceLoader.exists(Medal.ART % mid)
				agree = agree and md.pictured() == has
				pictured += 1 if has else 0
				shaded = shaded and (md as CanvasItem).self_modulate == (Color.WHITE if bool(md.get("earned")) else Medal.SHADOW)
	p.ok(agree and shaded, "%s record: each decoration as its picture where one is installed, its drawing where not (%d of %d pictured), the ones not won in shadow" % [whose, pictured, cells])
	var rivals := 0
	for ai_id in Career.COMMANDERS:
		rivals += 1 if rec.find_child("Rival_" + ai_id, true, false) != null else 0
	p.ok(rivals == 6, "%s record: the six commanders, each beside his face" % whose)


func _seasoned() -> void:
	## a record some way in, to see the screen full: handed in, never written
	var c: Dictionary = Career._blank()
	c["name"] = "Dad"
	c["wars"] = 14
	c["won"] = 9
	c["merit"] = 41
	c["rank"] = 5
	c["streak"] = 2
	c["best_streak"] = 4
	var held := {}
	for id in ["ribbon", "laurel", "latchkey", "forlorn_hope", "restoration", "iron_crown", "broken_sword", "hairs_breadth", "sabres", "grand_table", "long_service",
			"trophy_oren", "trophy_hask", "trophy_quill", "trophy_varek"]:
		held[id] = {"n": 3 if id in ["latchkey", "broken_sword"] else 1, "first": "2026-11-26", "last": "2026-12-04"}
	c["medals"] = held
	c["versus"] = {"oren": {"wars": 6, "won": 5, "lost": 1, "last": "won"}, "hask": {"wars": 5, "won": 3, "lost": 1, "last": "won"},
		"quill": {"wars": 4, "won": 2, "lost": 2, "last": "lost"}, "varek": {"wars": 5, "won": 2, "lost": 3, "last": "lost"}, "imre": {"wars": 2, "won": 0, "lost": 1, "last": ""}}
	var maps := ["The Known World", "The Isthmus", "The Ring", "The Thousand Isles", "The Marches"]
	for i in 14:
		var won: bool = i % 3 != 1
		c["log"].append({"id": "w%d" % i, "when": "2026-12-%02d" % (i + 1), "map_name": maps[i % maps.size()], "rounds": 6 + i % 4, "won": won, "place": 1 if won else 2, "of": 3,
			"winner": "Dad" if won else "Grand Marshal Varek", "how": "points" if i % 4 else "domination", "rivals": [{"ai": "varek", "name": "Grand Marshal Varek"}, {"ai": "hask", "name": "Commodore Hask"}],
			"medals": ["latchkey", "sabres"] if i % 5 == 0 else ([] if not won else ["broken_sword"])})
	var rec: Control = ServiceRecord.new()
	rec.main = main
	rec.record = c
	main._swap(rec)
	await p.frames(12)
	await _record_facts(rec, c, "a seasoned")
	for sc in SCREENS:
		await _on(sc)
		await p.frames(8)
		await _snap("06_seasoned_" + sc[2])
		_fits(rec, "a seasoned record at %s" % sc[2])
		_wars_whole(rec, "a seasoned record at %s" % sc[2])
	## the plate under the case says what a decoration was for, or what it asks
	rec.pick("restoration")
	await p.frames(2)
	var plate: Control = rec.find_child("Plate", true, false)
	p.ok(_text_of(plate).contains("For a capital lost and taken back."), "a decoration picked: what it was for")
	var pm: Control = rec.get("_plate_medal")
	p.ok(pm != null and pm.pictured() == ResourceLoader.exists(Medal.ART % "restoration"), "the plate shows the decoration as the case does (%s)" % ("its picture" if pm != null and pm.pictured() else "its drawing"))
	rec.pick("throne_room")
	await p.frames(2)
	p.ok(_text_of(plate).contains("Not yet won.") and _text_of(plate).contains("Win a Capital war."), "one not won: what it asks")
	await p.frames(4)
	await _snap("07_seasoned_plate")
	main.show_title()
	await p.frames(10)


# ------------------------------------------------------------------ facts about the picture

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
			if not _inside(ctl):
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


func _inside(c: Control) -> bool:
	var vis: Rect2 = main.get_viewport().get_visible_rect().grow(1.0)
	return vis.encloses(c.get_global_rect())


func _scrolled(c: Control, root: Control) -> bool:
	## inside a scroll box: it may run past the screen, and is scrolled to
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


# ------------------------------------------------------------------ the window, the mouse and the keys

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
	await _click_at(c.get_global_rect().get_center())


func _click_at(at: Vector2) -> void:
	var vp: Viewport = p.get_viewport()
	var pos: Vector2 = vp.get_final_transform() * at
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


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = pressed
		p.get_viewport().push_input(e)
		await p.frames(1)


func _button(from: Node, words: String) -> Button:
	for c in from.find_children("*", "Button", true, false):
		var b: Button = c
		if b.is_visible_in_tree() and not b.is_queued_for_deletion() and b.text.contains(words):
			return b
	return null


func _until(cond: Callable, most: int) -> void:
	var guard := 0
	while not cond.call() and guard < most:
		guard += 1
		await p.frames(1)


func _rm(path: String) -> void:
	for f in [path, path + ".part"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
