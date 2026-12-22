## v2.7 The Marshal's Road, as facts (game/ui/tour_screen.gd, game/tour/tour.gd): the screen between wars.
## - a Road not yet begun: two postings open, eight under seal, the first inviting, its dispatch ready to take;
## - on every screen below: each posting on the sheet, a touchpad's size, none over another; every posting's
##   page (the four-commander one too) inside the screen with its button whole;
## - a sealed posting can be looked at and not taken; an open one is taken with a click, and its war begins
##   as that posting (the player's seat first, its commanders after);
## - back from a war won: the medal struck into its place, the seal broken on the posting it opens, the next
##   one chosen, and the result shown once;
## - every posting won: the baton, and nothing left under seal;
## - a posting's page opened by hand reads its briefing once a visit when it has a voice, and asks for nothing
##   when it has none; the keys (arrows, Esc) work.
## It keeps its own Road and its own save slot: never the player's.
##   SHOT_DIR=/dir ./scripts/shot.sh v27t
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Tour := preload("res://game/tour/tour.gd")
const TourScreen := preload("res://game/ui/tour_screen.gd")
const GameScreen := preload("res://game/ui/game_screen.gd")
const TitleScreen := preload("res://game/ui/title_screen.gd")

## [the window as the game gets it, its text size, a name]
const SCREENS := [
	[Vector2i(1440, 900), 1.0, "1440"], ## the house standard, Normal text
	[Vector2i(1440, 900), 1.15, "1440 Large"], ## 1252×783 to lay out in
	[Vector2i(1366, 705), 1.15, "laptop"], ## a 1366×768 screen maximized, at Large (its first launch's)
	[Vector2i(1920, 985), 1.15, "1080p 150%"],
]
const LEAST := 44.0 ## a target's least size, in the screen's own pixels

var p
var main: Control
var road_screen: Control


func run(probe) -> void:
	p = probe
	Session.SAVE_PATH = "user://probe_v27t_save.json"
	Tour.PATH = "user://probe_v27t_tour.json"
	_wipe()
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().min_size = Vector2i(200, 200)
	await _fresh()
	await _midway()
	await _take()
	await _back_from_a_war()
	await _baton()
	await _voices()
	await _keys()
	await _on(SCREENS[0])
	_wipe()
	p.log("v27t probe done")


func _wipe() -> void:
	for f in [Tour.PATH, Tour.PATH + ".part", Session.SAVE_PATH, Session.SAVE_PATH + ".part"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))


func _open() -> void:
	## the Road, as the title's door opens it
	road_screen = TourScreen.new()
	road_screen.main = main
	main._swap(road_screen)
	await p.frames(40) ## (it fades in)


func _write(postings: Dictionary, fresh: Dictionary = {}) -> void:
	var data := {"version": 1, "postings": postings}
	if not fresh.is_empty():
		data["fresh"] = fresh
	var f := FileAccess.open(Tour.PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()


# ------------------------------------------------------------------ the Road's states

func _fresh() -> void:
	await _open()
	var open: Array = []
	var sealed: Array = []
	for id in road_screen.road.stations.keys():
		if road_screen.road.stations[id].sealed():
			sealed.append(id)
		else:
			open.append(id)
	p.ok(open == ["first_command", "open_door"] and sealed.size() == 8, "a Road not yet begun: two postings open, eight under seal (%s)" % ", ".join(open))
	p.ok(road_screen.selected == "first_command" and road_screen.road.stations["first_command"].inviting and not road_screen.take_button.disabled and road_screen.take_button.text == "Take the posting",
		"the first posting invites, its dispatch open and ready to take ('%s')" % road_screen.take_button.text)
	p.ok(road_screen.news.text.contains("Ten postings") and _says("Captain Oren") and _says("Seven lands") and _says("Bronze") and _says("Not yet fought"),
		"its page names who waits there, the advisor's word on it, what the medals ask and that it's not yet fought")
	await _measure("fresh", "a Road not yet begun")
	await _on(SCREENS[0])
	## a sealed posting can be looked at, and not taken
	await _click(road_screen.road.stations["crown_besieged"])
	await p.frames(6)
	p.ok(road_screen.selected == "crown_besieged" and road_screen.take_button.disabled and road_screen.take_button.text == "Under seal" and _says("under seal") and not _says("Viceroy Ysolde"),
		"a click on a sealed posting shows its name and its task, its orders still sealed, and nothing to take")
	await _snap("v27t_sealed_1440")
	await _click(road_screen.road.stations["open_door"])
	await p.frames(6)
	p.ok(road_screen.selected == "open_door" and not road_screen.take_button.disabled and _says("Commodore Hask") and _says("Captain Oren"),
		"a click on the second posting opens its dispatch: it may be fought before the first")


func _midway() -> void:
	## half the Road walked: medals of each metal, one posting passed over, the last two under seal
	_write({"first_command": {"medal": "gold", "rounds": 4, "tries": 2, "wins": 2}, "open_door": {"medal": "silver", "rounds": 8, "tries": 3, "wins": 1},
		"company_ledger": {"medal": "bronze", "rounds": 10, "tries": 1, "wins": 1}, "highford": {"medal": "", "rounds": 0, "tries": 2, "wins": 0},
		"crown_for_taking": {"medal": "silver", "rounds": 7, "tries": 1, "wins": 1}, "duel": {"medal": "bronze", "rounds": 9, "tries": 4, "wins": 1},
		"sealed_orders": {"medal": "gold", "rounds": 6, "tries": 1, "wins": 1}})
	await _open()
	var st: Dictionary = road_screen.road.stations
	p.ok(st["first_command"].medal == "gold" and st["open_door"].medal == "silver" and st["company_ledger"].medal == "bronze" and st["highford"].medal == "" and not st["highford"].sealed(),
		"medals hang where they were won, and a posting passed over stays open without one")
	p.ok(road_screen.selected == "highford" and st["highford"].inviting and not st["third_of_map"].sealed() and st["crown_besieged"].sealed() and st["baton"].sealed(),
		"the posting passed over is the one that invites; one more is open beyond the six won, and the last two wait (%s)" % road_screen.selected)
	p.ok(road_screen.news.text.contains("4 postings still") and road_screen.news.text.contains("The Pass at Highford") and _says("Fought 2 times. No medal yet."),
		"the Road says what's left and what's next ('%s')" % road_screen.news.text)
	## the posting's map on its page, as the war opens: Highford's lands already held
	await p.frames(4)
	var ch: Control = road_screen.chart
	var crect: Rect2 = ch.get_global_rect() if ch != null else Rect2()
	p.ok(ch != null and ch.owner_at("highford") == "red" and ch.owner_at("lowmeadow") == "blue" and ch.keys == ["highford"] and ch.crowns.size() == 2 and ch.visible and crect.size.y >= 120.0
		and (road_screen.dispatch.get_parent() as Control).get_global_rect().encloses(crect) and not crect.intersects(road_screen.take_button.get_global_rect()),
		"Highford's page shows its map as the war opens, the pass ours and Lowmeadow the Commodore's, above the seal (%s)" % str(Rect2i(crect)))
	p.ok(_says("2 commanders · 10 rounds · Standard rules · the lands already held"), "Highford's page says its lands are already held")
	## RV-009 pre-walk: the briefing names Lowmeadow, so the sketch writes it (in cream: named, not the prize)
	p.ok(ch.labels.has(["land", "highford", "Highford"]) and ch.labels.has(["land", "lowmeadow", "Lowmeadow", "named"]),
		"Highford's sketch names the pass in gold and Lowmeadow, where the briefing says the Commodore has massed, in cream (%s)" % str(ch.labels))
	await _snap("v27t_highford_page_1440")
	road_screen.choose("third_of_map")
	await p.frames(4)
	p.ok(_says("two more recruits a round for us, three fewer for Varek") and road_screen.chart.owner_at("sunspire") == "red" and road_screen.chart.owner_at("kingsreach") == "blue",
		"A Third of the Map says its handicap in words, and its sketch shows the Grand Marshal's twenty lands")
	await _snap("v27t_third_page_1440")
	road_screen.choose("first_command")
	await p.frames(4)
	var bare: bool = road_screen.chart != null and road_screen.chart.crowns.is_empty()
	if bare:
		for t in road_screen.chart.map.territory_ids():
			if road_screen.chart.owner_at(str(t)) != "":
				bare = false
	p.ok(bare and int(road_screen.chart.tones) == road_screen.chart.map.region_bonus.size() and road_screen.chart.tones >= 2,
		"an ordinary posting's map shows the ground alone (its lands are claimed when the war begins), each of its %d regions in a tone of its own" % int(road_screen.chart.tones))
	await _snap("v27t_first_page_1440")
	road_screen.choose("company_ledger")
	await p.frames(4)
	p.ok(road_screen.chart.keys.size() == 6 and road_screen.chart.labels == [["region", "heartlands", "The Heartlands"]], "the Ledger's sketch picks out the Heartlands in gold, and names them")
	await _snap("v27t_ledger_page_1440")
	road_screen.choose("highford")
	await p.frames(4)
	## every posting's page on every screen, the longest (four commanders) among them
	await _pages("the Road half walked")
	await _on(SCREENS[0])
	road_screen.choose("open_door")
	await p.frames(4)
	p.ok(_says("Your best: silver, in 8 rounds. Fought 3 times.") and road_screen.take_button.text == "Fight it again", "a posting won says how, and offers to be fought again")
	await _measure("midway", "the Road half walked")


func _take() -> void:
	## the seal on the button begins the posting's war
	await _on(SCREENS[0])
	road_screen.choose("first_command")
	await p.frames(4)
	await _click(road_screen.take_button)
	await p.frames(20)
	var s: Node = main.session
	var cfg: Dictionary = s.config
	var gs: Control = main.current
	p.ok(gs is GameScreen and str((cfg.get("tour", {}) as Dictionary).get("posting", "")) == "first_command" and str(cfg.get("map", "")).ends_with("knife7.json"),
		"Take the posting begins its war: the Isthmus, as the first posting (%s)" % str(cfg.get("tour", {})))
	p.ok(s.seats.size() == 2 and s.is_human("red") and str(s.seats[1]["ai"]) == "oren" and str(cfg.get("preset", "")) == "standard" and not bool(cfg.get("tutorial", true)),
		"the player sits first, Captain Oren across the table, the table's rules Standard")
	await _snap("v27t_war_begins")


func _back_from_a_war() -> void:
	## a posting's war played out (an AI in the player's seat, so it ends in a moment), then the Road
	_wipe()
	var cfg: Dictionary = Tour.config_for("first_command", "Dad")
	cfg["seed"] = 2707
	cfg["seats"][0]["kind"] = "ai"
	cfg["seats"][0]["ai"] = "veteran"
	var s: Node = Session.new()
	s.instant = true
	p.get_tree().root.add_child(s)
	s.new_game(cfg)
	var guard := 0
	while s.phase != Session.Phase.GAME_OVER and guard < 200:
		guard += 1
		if s.phase == Session.Phase.CINEMA:
			s.cinema_done()
		elif s.phase == Session.Phase.RECAP:
			s.next_round()
		else:
			break
	var r: Dictionary = Tour.war_ended(s)
	p.ok(s.phase == Session.Phase.GAME_OVER and str(r.get("medal", "")) != "" and r.get("opened", []) == ["company_ledger"],
		"the first posting's war, won, earns its medal and breaks the third's seal (%s in %d rounds)" % [str(r.get("medal", "")), int(r.get("rounds", 0))])
	s.queue_free()
	p.steady(true, 1.0 / 30.0)
	road_screen = TourScreen.new()
	road_screen.main = main
	main._swap(road_screen)
	await p.frames(3)
	var st: Dictionary = road_screen.road.stations
	p.ok(road_screen.selected == "first_command" and st["first_command"].medal == "" and st["company_ledger"].sealed() and road_screen.news.text.contains("First Command: %s" % str(Tour.MEDAL_NAMES[str(r["medal"])])) and road_screen.news.text.contains("The Company's Ledger")
		and _says("Not yet fought") and not _says("Your best"),
		"back on the Road it opens as it stood, with the war's news over it ('%s')" % road_screen.news.text)
	await p.secs(0.95)
	p.ok(st["first_command"].moving() and st["first_command"].medal == str(r["medal"]) and _says("Your best"), "then the medal is struck into its place, and the page holds it")
	await _snap("v27t_medal_struck")
	await p.secs(1.0)
	p.ok(st["company_ledger"].moving() and not st["company_ledger"].sealed(), "and the seal on the posting it opens breaks")
	await _snap("v27t_seal_breaks")
	await p.secs(3.2)
	p.steady(false)
	p.ok(road_screen.road.settled() and road_screen.selected == "open_door" and st["open_door"].inviting and not road_screen.take_button.disabled,
		"when it settles the next posting is chosen and inviting (%s)" % road_screen.selected)
	p.ok(Tour.fresh().is_empty() and str(Tour.progress()["first_command"]["medal"]) == str(r["medal"]), "the war's news is shown once: the medal stays, the ceremony doesn't come again")
	await _snap("v27t_after_the_war")
	## a war lost: no medal, the posting still open, and the Road says so plainly
	_write({"first_command": {"medal": "", "rounds": 0, "tries": 1, "wins": 0}},
		{"posting": "first_command", "name": "First Command", "medal": "", "was": "", "next": "first_command", "best": "", "won": false, "rounds": 5, "opened": [], "baton": false})
	await _open()
	p.ok(road_screen.news.text.contains("No medal on First Command") and road_screen.selected == "first_command" and road_screen.take_button.text == "Fight it again" and not road_screen.take_button.disabled,
		"back from a war lost: no medal, the posting still open to fight again ('%s')" % road_screen.news.text)
	await _snap("v27t_after_a_loss")


func _baton() -> void:
	var all := {}
	var k := 0
	for q in Tour.POSTINGS:
		all[str(q["id"])] = {"medal": ["gold", "silver", "bronze"][k % 3], "rounds": 6, "tries": 2, "wins": 1}
		k += 1
	_write(all, {"posting": "baton", "name": "The Marshal's Baton", "medal": "gold", "was": "", "next": "", "best": "gold", "won": true, "rounds": 9, "opened": [], "baton": true})
	p.steady(true, 1.0 / 30.0)
	await _open()
	await p.secs(1.6)
	await _snap("v27t_baton_handed")
	await p.secs(3.0)
	p.steady(false)
	var sealed := 0
	for id in road_screen.road.stations.keys():
		if road_screen.road.stations[id].sealed():
			sealed += 1
	p.ok(road_screen.road.baton_won and sealed == 0 and road_screen.news.text.contains("The baton is yours"), "every posting won: nothing under seal, and the baton handed over ('%s')" % road_screen.news.text)
	await _measure("baton", "the Road walked")
	await _on(SCREENS[0])
	await _open()
	p.ok(road_screen.news.text.contains("the baton is yours") and road_screen.take_button.text == "Fight it again", "opened again it stands finished, every posting still there to better")
	## RV-009 pre-walk: the summit's briefing names Camp Hale, so its sketch writes it, over the five regions' tones
	road_screen.choose("baton")
	await p.frames(4)
	var cx: Control = road_screen.chart
	p.ok(cx != null and cx.labels.has(["land", "camphale", "Camp Hale", "named"]) and int(cx.tones) == 5,
		"the summit's sketch writes Camp Hale, the land its briefing names, on Breckenridge and Vail's five regions (%s)" % (str(cx.labels) if cx != null else "no sketch"))
	await _snap("v27t_baton_page_1440")


func _voices() -> void:
	## the advisor reads a posting's briefing when its page is opened by hand, once a visit, if the line has a
	## voice (assets/voice/advisor/tour_<id>.mp3, installed from the review batch v27t_briefings); a posting
	## without one opens as words alone, asking for nothing. (Every posting is open here: the baton's Road.)
	Audio.tracing = true
	var voiced: Array = []
	var bad: Array = []
	for q in Tour.POSTINGS:
		var id := str(q["id"])
		var path := "res://assets/voice/advisor/tour_%s.mp3" % id
		var has := ResourceLoader.exists(path)
		if has:
			voiced.append(id)
		Audio.trace.clear()
		road_screen.choose(id, true)
		await p.frames(2)
		var asked: Array = Audio.trace.filter(func(t): return str(t["kind"]) == "voice")
		if has and not (asked.size() == 1 and str(asked[0]["name"]) == path and bool(asked[0]["ok"]) and Audio.voice_playing()):
			bad.append("%s: its voice wasn't played once (%s, playing %s)" % [id, str(asked), str(Audio.voice_playing())])
		elif not has and not asked.is_empty():
			bad.append("%s: no voice, yet one was asked for (%s)" % [id, str(asked)])
	## a page opened again on the same visit isn't read again
	Audio.trace.clear()
	for id in voiced:
		road_screen.choose(str(id), true)
	await p.frames(2)
	var again: Array = Audio.trace.filter(func(t): return str(t["kind"]) == "voice")
	Audio.tracing = false
	Audio.trace.clear()
	Audio.skip_voice()
	p.log("briefings with a voice: %d of %d (%s)" % [voiced.size(), Tour.POSTINGS.size(), ", ".join(voiced)])
	p.ok(bad.is_empty() and again.is_empty(),
		"each posting opened by hand reads its briefing once if it has a voice (%d do) and asks for nothing if not (%d): %s"
		% [voiced.size(), Tour.POSTINGS.size() - voiced.size(), "all right" if bad.is_empty() and again.is_empty() else "; ".join(bad) + (" read again: %s" % str(again) if not again.is_empty() else "")])


func _keys() -> void:
	road_screen.choose("first_command")
	await p.frames(3)
	await _key(KEY_RIGHT)
	p.ok(road_screen.selected == "open_door", "the right arrow goes on to the next posting")
	await _key(KEY_LEFT)
	await _key(KEY_LEFT)
	p.ok(road_screen.selected == "first_command", "the left arrow comes back, and stops at the first")
	await _key(KEY_ESCAPE)
	await p.frames(10)
	p.ok(main.current is TitleScreen, "Esc leaves the Road for the title")


# ------------------------------------------------------------------ the measure

func _says(words: String) -> bool:
	for c in road_screen.dispatch.find_children("*", "Label", true, false):
		if not (c as Node).is_queued_for_deletion() and (c as Label).text.contains(words):
			return true
	return false


func _measure(key: String, step: String) -> void:
	## on every screen: each posting on the sheet and big enough for a touchpad, none over another; the title,
	## the news, Back and the dispatch's button on the screen and whole
	var bad: Array = []
	var least: Array = []
	for sc in SCREENS:
		await _on(sc)
		var tag: String = sc[2]
		var vp: Viewport = main.get_viewport()
		var k: float = vp.get_final_transform().get_scale().y
		var vis: Rect2 = vp.get_visible_rect()
		var sheet: Rect2 = (road_screen.road as Control).get_global_rect()
		if not vis.encloses(sheet):
			bad.append("%s: the sheet runs off the screen %s" % [tag, str(Rect2i(sheet))])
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
		bad.append_array(_page_held(tag, vis, k))
		await _snap("v27t_%s_%s" % [key, tag.replace(" ", "_").replace("%", "")])
	p.ok(bad.is_empty(), "%s: on every screen the ten postings are on the sheet, apart, and at least %.0f px (%s); the title, Back and the dispatch whole (%s)" % [step, LEAST, ", ".join(least), "all right" if bad.is_empty() else "; ".join(bad.slice(0, 5))])


func _page_held(tag: String, vis: Rect2, k: float) -> Array:
	## the dispatch as it stands: every word and its button inside the screen and inside its panel
	var bad: Array = []
	var panel: Rect2 = (road_screen.dispatch.get_parent() as Control).get_global_rect()
	if not vis.encloses(panel):
		bad.append("%s: the dispatch runs off the screen on '%s' %s in %s" % [tag, road_screen.selected, str(Rect2i(panel)), str(Vector2i(vis.size))])
	for c in road_screen.dispatch.find_children("*", "Control", true, false):
		var cc: Control = c
		if cc.is_queued_for_deletion() or not cc.is_visible_in_tree() or not (cc is Label or cc is Button):
			continue
		if not panel.grow(1.0).encloses(cc.get_global_rect()):
			bad.append("%s: '%s' runs out of the dispatch on '%s'" % [tag, str(cc.get("text")).left(24), road_screen.selected])
	var b: Button = road_screen.take_button
	if b.get_global_rect().size.y * k < LEAST:
		bad.append("%s: the button only %.0f px" % [tag, b.get_global_rect().size.y * k])
	for c in [road_screen.news]:
		if not vis.encloses((c as Control).get_global_rect()):
			bad.append("%s: the news runs off the screen" % tag)
	for c in road_screen.find_children("*", "Button", true, false):
		var bb: Button = c
		if bb.is_visible_in_tree() and not bb.is_queued_for_deletion() and (not vis.encloses(bb.get_global_rect()) or bb.get_global_rect().size.y * k < LEAST):
			bad.append("%s: '%s' off the screen or under %.0f px" % [tag, bb.text, LEAST])
	return bad


func _pages(step: String) -> void:
	## every posting's page, on every screen
	var bad: Array = []
	var seen := 0
	var gaps := {} ## B-025: the gap between the Crown's page's lines, by screen
	var room := {} ## ...and what its page needs against what the screen has
	for sc in SCREENS:
		await _on(sc)
		var vp: Viewport = main.get_viewport()
		var k: float = vp.get_final_transform().get_scale().y
		var vis: Rect2 = vp.get_visible_rect()
		for q in Tour.POSTINGS:
			## (as if all were open: the page a posting will show once its seal is broken)
			var keep: Dictionary = road_screen.prog
			var opened: Dictionary = keep.duplicate(true)
			for other in Tour.POSTINGS:
				if str(other["id"]) != str(q["id"]) and str(opened[str(other["id"])]["medal"]) == "":
					opened[str(other["id"])]["medal"] = "bronze"
			road_screen.prog = opened
			road_screen.choose(str(q["id"]))
			road_screen.prog = keep
			await p.frames(3)
			seen += 1
			bad.append_array(_page_held(str(sc[2]), vis, k))
			if str(q["id"]) == "crown_besieged":
				gaps[str(sc[2])] = road_screen.dispatch.get_theme_constant("separation")
				room[str(sc[2])] = "%d of %d" % [int(road_screen.dispatch.get_combined_minimum_size().y), int(road_screen.page_room())]
				if not _says("the other four sworn together"):
					bad.append("%s: the Crown's page doesn't say the four are sworn together" % str(sc[2]))
				await _snap("v27t_page_four_commanders_%s" % str(sc[2]).replace(" ", "_").replace("%", ""))
	p.ok(bad.is_empty() and seen == SCREENS.size() * Tour.POSTINGS.size(), "%s: every posting's page holds on every screen, its words in the dispatch and its button whole (%d pages: %s)" % [step, seen, "all right" if bad.is_empty() else "; ".join(bad.slice(0, 5))])
	## B-025: the Crown Besieged's page (four commanders, two rows of them) is 14 px taller than a 1440×900 screen
	## at Large text has: there it closes up its lines to fit; where it fits it is left as it was
	p.ok(int(gaps.get("1440", -1)) == TourScreen.PAGE_GAP and int(gaps.get("1440 Large", 99)) < TourScreen.PAGE_GAP,
		"%s: the Crown's page stands at its ease on 1440 (%d px between lines, %s px) and closes up at Large to stay on the screen (%d px, %s px)" % [
			step, int(gaps.get("1440", -1)), str(room.get("1440", "?")), int(gaps.get("1440 Large", -1)), str(room.get("1440 Large", "?"))])
	road_screen.choose(Tour.next_id(road_screen.prog))
	await p.frames(3)


# ------------------------------------------------------------------ the screens, the mouse and the keys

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
	img.save_png(OS.get_environment("SHOT_DIR") + "/" + name + ".png")


func _click(c: Control) -> void:
	## a real click at the middle of it, through the window, as a player's
	if c == null:
		p.fail("something to click was missing")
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


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = pressed
		p.get_viewport().push_input(e)
		await p.frames(1)
