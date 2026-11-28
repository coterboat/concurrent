## v2.8, the record lane: what a career gives the player. A Colonel's record (fourteen wars, some of them before v2.8
## began to count) kept in a file of the probe's own, then, as facts, at 1440×900 and at Large text (1252×783):
## - the setup card: the Colonel's board pinned on the player's face, the rank and the name on hover;
## - at the table: the board on the player's face in the roll call, "Colonel Dad" on the war's ribbon;
## - the ending (a real war played through the game screen): the standings and the headline wear the rank the war was
##   fought at; a posting's medal on the shelf painted (gold, and the empty place as the bronze in shadow);
## - the service record: the board beside the name, the name worn; the ranks page (eight boards, what each took and the
##   war it came in, what the next asks, how merit comes); honours of war (wars, battles, lands, capitals, the longest
##   odds won, the map most fought on, the nemesis and the one beaten most, and since when the counts were kept); the
##   pages by the arrows;
## - a fresh record: nothing worn, nothing to name.
## The player's own career is never touched (a fact at the end).
##   SHOT_DIR=/dir ./scripts/shot.sh v28r
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Counsel := preload("res://game/core/counsel.gd")
const Career := preload("res://game/core/career.gd")
const ServiceRecord := preload("res://game/ui/service_record.gd")
const Medal := preload("res://game/ui/medal.gd")
const RankBadge := preload("res://game/ui/rank_badge.gd")
const Tour := preload("res://game/tour/tour.gd")

const SCREENS := [
	[Vector2i(1440, 900), 1.0, "1440"],
	[Vector2i(1440, 900), 1.15, "large"], ## Large text: 1252×783 of the game's own pixels
]
const PROBE_CAREER := "user://probe_career_v28r.json"
const PROBE_TOUR := "user://probe_tour_v28r.json" ## the Road's file for the Far Postings' facts: never the player's

var p
var main: Control
var gs: Control
var s: Node


func run(probe) -> void:
	p = probe
	Settings.data["speed"] = "fast"
	Settings.data["battles"] = "off"
	Settings.data["roll_yourself"] = false
	var had: bool = FileAccess.file_exists(Career.DEFAULT_PATH)
	var stamp: int = FileAccess.get_modified_time(Career.DEFAULT_PATH) if had else 0
	var had_road: bool = FileAccess.file_exists(Tour.DEFAULT_PATH)
	var road_stamp: int = FileAccess.get_modified_time(Tour.DEFAULT_PATH) if had_road else 0
	_rm(PROBE_CAREER)
	Career.PATH = PROBE_CAREER
	Career._write(_colonel())
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().min_size = Vector2i(200, 200)
	await _on(SCREENS[0])
	await _setup()
	await _war()
	if s == null or s.phase != Session.Phase.GAME_OVER:
		_rm(PROBE_CAREER)
		Career.PATH = Career.DEFAULT_PATH
		return
	await _ending()
	await _record()
	await _far_leg()
	await _fresh()
	await _on(SCREENS[0])
	_rm(PROBE_CAREER)
	Career.PATH = Career.DEFAULT_PATH
	p.ok(FileAccess.file_exists(Career.DEFAULT_PATH) == had and (not had or FileAccess.get_modified_time(Career.DEFAULT_PATH) == stamp),
		"the player's own service record is exactly as it was (%s)" % ("there, untouched" if had else "none, and none made"))
	p.ok(FileAccess.file_exists(Tour.DEFAULT_PATH) == had_road and (not had_road or FileAccess.get_modified_time(Tour.DEFAULT_PATH) == road_stamp),
		"and the player's own Road too (%s)" % ("there, untouched" if had_road else "none, and none made"))
	p.log("v28r probe done")


func _colonel() -> Dictionary:
	## fourteen wars, a Colonel five merit short of Brigadier; the lifetime counts begun at the seventh war
	var c: Dictionary = Career._blank()
	c["name"] = "Dad"
	c["wars"] = 14
	c["won"] = 9
	c["merit"] = 30
	c["rank"] = 4
	c["streak"] = 1
	c["best_streak"] = 4
	var held := {}
	for id in ["ribbon", "laurel", "latchkey", "forlorn_hope", "iron_crown", "broken_sword", "trophy_oren", "trophy_hask", "trophy_quill"]:
		held[id] = {"n": 1, "first": "2026-11-26", "last": "2026-11-27"}
	c["medals"] = held
	c["versus"] = {"oren": {"wars": 6, "won": 5, "lost": 1, "last": "won"}, "hask": {"wars": 5, "won": 3, "lost": 1, "last": "won"},
		"quill": {"wars": 4, "won": 1, "lost": 2, "last": "lost"}, "varek": {"wars": 5, "won": 0, "lost": 3, "last": "lost"}}
	var maps := [["known24", "The Known World"], ["ring", "The Ring"], ["known24", "The Known World"], ["isles", "The Thousand Isles"]]
	for i in 14:
		var won: bool = i % 3 != 1
		var m: Array = maps[i % maps.size()]
		c["log"].append({"id": "w%d" % i, "when": "2026-11-%02d" % (10 + i), "map": m[0], "map_name": m[1], "rounds": 6 + i % 4, "won": won, "place": 1 if won else 2, "of": 3,
			"winner": "Dad" if won else "Grand Marshal Varek", "how": "points", "rivals": [{"ai": "varek", "name": "Grand Marshal Varek"}, {"ai": "hask", "name": "Commodore Hask"}],
			"medals": [], "merit": 2})
	c["life"] = {"from": 6, "when": "2026-11-16", "lands": 61, "walkins": 17, "battles": 52, "battles_won": 34, "capitals_taken": 3, "capitals_lost": 1,
		"longest": {"p": 0.11, "land": "", "land_name": "Vail", "a": 2, "d": 6, "map": "alps23", "map_name": "Breckenridge and Vail", "when": "2026-11-21", "war": 11},
		"maps": {"known24": {"name": "The Known World", "wars": 7, "won": 5}, "ring": {"name": "The Ring", "wars": 4, "won": 2}, "isles": {"name": "The Thousand Isles", "wars": 3, "won": 2}}}
	return c


# ------------------------------------------------------------------ the setup card

func _setup() -> void:
	main.show_setup()
	await p.frames(20)
	var su: Control = main.current
	var badge: Control = su.find_child("RankBadge", true, false) if su != null else null
	var pic: Control = badge.get_parent() if badge != null else null
	p.ok(badge != null and badge.visible and pic is TextureButton and str((pic as TextureButton).tooltip_text).begins_with("Colonel"),
		"the setup card: the Colonel's board pinned on the player's face, the rank and the name on hover (\"%s\")" % (str((pic as TextureButton).tooltip_text).get_slice("\n", 0) if pic is TextureButton else "none"))
	for sc in SCREENS:
		await _on(sc)
		await p.frames(8)
		await _snap("01_setup_" + sc[2])
		p.ok(badge != null and _inside(badge) and (pic as Control).get_global_rect().grow(6.0).encloses(badge.get_global_rect()),
			"the setup card at %s: the board on the face, whole on the screen" % sc[2])
	await _on(SCREENS[0])


# ------------------------------------------------------------------ the table

func _war() -> void:
	main.start_game({"map": "res://maps/knife7.json", "seed": 2808, "length": "short", "timer": 0, "deal": "random", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"}]})
	await p.frames(10)
	s = main.session
	gs = main.current
	await p.frames(20)
	var roster: Control = gs.get("roster")
	var faces: Dictionary = roster.get("faces") if roster != null else {}
	var mine: Control = (faces.get("red") as Control).find_child("RankBadge", true, false) if faces.has("red") else null
	var theirs: Control = (faces.get("blue") as Control).find_child("RankBadge", true, false) if faces.has("blue") else null
	p.ok(mine != null and mine.visible and theirs == null, "at the table: the Colonel's board on the player's face in the roll call, none on the commander's")
	p.ok(mine != null and mine.get_index() == mine.get_parent().get_child_count() - 1, "and drawn over the face's frame, not under it")
	await _until(func(): return s.phase == Session.Phase.PLANNING or s.phase == Session.Phase.OPENING or s.phase == Session.Phase.DRAFT, 600)
	await p.frames(10)
	var ribbon: Label = gs.bar.get("_ribbon") if gs.get("bar") != null else null
	if ribbon != null and ribbon.text != "Colonel Dad":
		## (the ribbon names whoever plans: wait for the player's turn)
		await _until(func(): return ribbon.text == "Colonel Dad", 600)
	p.ok(ribbon != null and ribbon.text == "Colonel Dad", "and the war's ribbon reads \"%s\"" % (ribbon.text if ribbon else "none"))
	for sc in SCREENS:
		await _on(sc)
		await p.frames(8)
		await _snap("02_table_" + sc[2])
		p.ok(mine != null and _inside(mine) and ribbon != null and _fits_label(ribbon), "the table at %s: the board on the screen, the ribbon's words whole" % sc[2])
	await _on(SCREENS[0])
	await _play_war()


func _play_war() -> void:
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
	go.finish()
	await p.frames(10)
	var before: Dictionary = go.career.get("rank_before", {})
	var row: Label = go.find_child("Name_red", true, false)
	p.ok(str(before.get("id", "")) == "colonel" and row != null and row.text.begins_with("Colonel Dad"),
		"the ending's standings: the player as \"%s\", the rank the war was fought at" % (row.text if row else "none"))
	var head: Label = go.find_child("Headline", true, false)
	var dad_won: bool = str(s.winner) == "red"
	p.ok(head != null and (head.text == "Victory for Colonel Dad!" if dad_won else not head.text.contains("Colonel")),
		"the headline: \"%s\" (%s)" % [head.text if head else "", "Dad won" if dad_won else "the rank only on a victory of his"])
	var board_box: Control = go.find_child("RankBoard", true, false)
	var board: Object = board_box.get_node_or_null("Board") if board_box != null else null
	var after: Dictionary = go.career.get("rank_after", {})
	p.ok(board != null and str(board.get("id")) == str(after.get("id", "?")) and board_box.visible, "the rank plate wears its board, at the rank the war ended at (%s)" % str(after.get("name", "")))
	var blue: Label = go.find_child("Name_blue", true, false)
	p.ok(blue != null and blue.text.begins_with("Captain Oren"), "and the commander's name as it was (\"%s\")" % (blue.text if blue else ""))
	for sc in SCREENS:
		await _on(sc)
		go.finish()
		await p.frames(8)
		await _snap("03_ending_" + sc[2])
		_fits(go, "the ending at %s" % sc[2])
		p.ok(row != null and _fits_label(row), "the ending at %s: the player's name and rank whole in the standings" % sc[2])
	await _on(SCREENS[0])
	## a posting's medal, painted: the gold on the shelf, and the empty place as the bronze in shadow
	s.config["tour"] = {"posting": "first_command"}
	for medal in ["gold", ""]:
		go.road_given = {"posting": "first_command", "name": "First Command", "medal": medal, "was": "", "best": medal, "won": true, "next": "", "opened": [], "baton": false, "rounds": 6,
			"terms": [{"medal": "bronze", "text": "Win the war.", "met": medal != ""}]}
		go.show_result()
		go.finish()
		await p.frames(10)
		var md: Control = go.find_child("Medal_road", true, false)
		var id: String = "road_" + (medal if medal != "" else "bronze")
		var has: bool = ResourceLoader.exists(Medal.ART % id)
		p.ok(md != null and str(md.get("id")) == id and md.pictured() == has and (md as CanvasItem).self_modulate == (Color.WHITE if medal != "" else Medal.SHADOW),
			"a posting's %s on the shelf: %s%s" % [medal if medal != "" else "medal not won", "painted" if has else "drawn in code (no picture in this build)", "" if medal != "" else ", in shadow"])
		if medal == "gold":
			for sc in SCREENS:
				await _on(sc)
				go.finish()
				await p.frames(8)
				await _snap("04_posting_gold_" + sc[2])
				_fits(go, "the posting's ending at %s" % sc[2])
			await _on(SCREENS[0])
	go.road_given = {}
	s.config.erase("tour")
	go.show_result()
	go.finish()
	await p.frames(6)
	p.ok(int(Career.read()["wars"]) == 15, "the war counted once, however often its ending is shown (%d wars)" % int(Career.read()["wars"]))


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
	var r: Dictionary = Career.rank(c)
	var nm: Label = rec.find_child("Name", true, false)
	var badge: Control = rec.find_child("Badge", true, false)
	var board: Object = badge.get_node_or_null("Board") if badge != null else null
	p.ok(nm != null and nm.text == "%s Dad" % str(r["name"]) and badge != null and badge.visible and board != null and str(board.get("id")) == str(r["id"]),
		"the record's head: \"%s\", the %s's board beside it" % [nm.text if nm else "", str(r["name"])])
	var pages := 0
	for id in ["record", "ranks", "honours"]:
		pages += 1 if rec.find_child("Page_" + id, true, false) != null else 0
	p.ok(pages == 3 and rec.page == "record" and (rec.find_child("RecordPage", true, false) as Control).visible, "three pages, the record first")
	for sc in SCREENS:
		await _on(sc)
		await p.frames(8)
		await _snap("05_record_" + sc[2])
		_fits(rec, "the record at %s" % sc[2])
		p.ok(nm != null and _fits_label(nm), "the record at %s: the name and its rank whole" % sc[2])
	await _on(SCREENS[0])
	## the ranks
	await _click(rec.find_child("Page_ranks", true, false))
	await p.frames(6)
	var ranks: Control = rec.find_child("RanksPage", true, false)
	p.ok(rec.page == "ranks" and ranks != null and ranks.visible and not (rec.find_child("RecordPage", true, false) as Control).visible, "The ranks opens its page")
	var rows := 0
	var held_said := true
	var asks_said := true
	var at: int = int(r["index"])
	for i in Career.RANKS.size():
		var line: Control = ranks.find_child("Rank_" + str(Career.RANKS[i]["id"]), true, false)
		if line == null:
			continue
		rows += 1
		var st: Label = line.find_child("Status", true, false)
		if i <= at:
			held_said = held_said and st != null and st.text.begins_with("Held")
		elif i == at + 1:
			asks_said = asks_said and st != null and st.text.contains("more merit")
		else:
			asks_said = asks_said and st != null and st.text.begins_with("Asks")
	p.ok(rows == 8 and held_said and asks_said, "eight ranks, each with its board: the held ones say so, the next what it asks, the rest their merit")
	var capt: Label = ranks.find_child("Rank_captain", true, false).find_child("Status", true, false)
	p.ok(capt != null and capt.text.contains("5 merit") and capt.text.contains("in your 2nd war"), "what a rank took, read back from the wars listed (\"%s\")" % (capt.text if capt else ""))
	var current: Control = ranks.find_child("Rank_" + str(r["id"]), true, false)
	p.ok(current is PanelContainer, "the rank held now marked out (%s)" % str(r["name"]))
	var yours: Label = rec.find_child("Yours", true, false)
	p.ok(yours != null and yours.text == "Yours: %d" % int(r["merit"]), "and the merit beside how merit comes (%s)" % (yours.text if yours else ""))
	for sc in SCREENS:
		await _on(sc)
		await p.frames(8)
		await _snap("06_ranks_" + sc[2])
		_fits(rec, "the ranks at %s" % sc[2])
		_whole(ranks, "the ranks at %s" % sc[2])
	await _on(SCREENS[0])
	## honours of war, by the arrow
	await _key(KEY_RIGHT)
	await p.frames(6)
	var hon: Control = rec.find_child("HonoursPage", true, false)
	p.ok(rec.page == "honours" and hon != null and hon.visible, "the arrow turns to Honours of war")
	var h: Dictionary = Career.honours(c)
	var life: Dictionary = h["life"]
	p.ok(_value(hon, "wars") == str(int(c["wars"])) and _value(hon, "battles") == str(int(life["battles_won"])) and _value(hon, "lands") == str(int(life["lands"])),
		"wars %s, battles won %s, lands taken %s: the record's own counts" % [_value(hon, "wars"), _value(hon, "battles"), _value(hon, "lands")])
	p.ok(_value(hon, "capitals").begins_with("%d taken" % int(life["capitals_taken"])) and _value(hon, "odds").begins_with("1 in ") and _sub(hon, "odds").contains("Vail"),
		"capitals \"%s\", the longest odds \"%s\" (%s)" % [_value(hon, "capitals"), _value(hon, "odds"), _sub(hon, "odds")])
	p.ok(_value(hon, "map") == str(h["map"]["name"]) and _value(hon, "nemesis") == str(h["nemesis"]["name"]) and _value(hon, "beaten") == str(h["beaten"]["name"]),
		"the map most fought on (%s), the nemesis (%s), the one beaten most (%s)" % [_value(hon, "map"), _value(hon, "nemesis"), _value(hon, "beaten")])
	var rd: Dictionary = Career.road()
	p.ok(_sub(hon, "decorations").contains("Marshal's Road") == (bool(rd["known"]) and int(rd["postings"]) > 0), "the decorations, and how far along the Marshal's Road (\"%s\")" % _sub(hon, "decorations"))
	var nem_face: Control = hon.find_child("Honour_nemesis", true, false).find_child("Face", true, false)
	p.ok(nem_face != null, "the nemesis beside his face")
	var since: Label = hon.find_child("Since", true, false)
	p.ok(since != null and since.text.contains("7th war"), "and since when the counts were kept (\"%s\")" % (since.text if since else ""))
	for sc in SCREENS:
		await _on(sc)
		await p.frames(8)
		await _snap("07_honours_" + sc[2])
		_fits(rec, "honours of war at %s" % sc[2])
		_whole(hon, "honours of war at %s" % sc[2])
	await _on(SCREENS[0])
	await _key(KEY_LEFT)
	await p.frames(4)
	p.ok(rec.page == "ranks", "and back by the other")
	await _click(_button(rec, "Back"))
	await p.frames(20)


func _value(root: Control, id: String) -> String:
	var card: Node = root.find_child("Honour_" + id, true, false)
	var v: Label = card.find_child("Value", true, false) if card != null else null
	return v.text if v != null else ""


func _sub(root: Control, id: String) -> String:
	var card: Node = root.find_child("Honour_" + id, true, false)
	var v: Label = card.find_child("Sub", true, false) if card != null else null
	return v.text if v != null else ""


func _far_leg() -> void:
	## the Far Postings against the tour lane's real second leg (Tour.leg2_progress, Tour.leg2_done): a Road of the
	## probe's own with five of the ten won and every Far Posting won. Their medals count as merit, the baton still
	## waits on the ten, and a war's end pins The Far Postings, which the record then shows
	var postings := {}
	for i in 5:
		postings[str(Tour.POSTINGS[i]["id"])] = {"medal": "gold", "rounds": 6, "tries": 1, "wins": 1}
	var far: Array = Tour.leg2()
	for fp in far:
		postings[str(fp["id"])] = {"medal": "silver", "rounds": 8, "tries": 1, "wins": 1}
	_rm(PROBE_TOUR)
	var f := FileAccess.open(PROBE_TOUR, FileAccess.WRITE)
	f.store_string(JSON.stringify({"version": 1, "postings": postings}))
	f.close()
	Tour.PATH = PROBE_TOUR
	var rd: Dictionary = Career.road()
	var fr: Dictionary = rd.get("far", {})
	p.ok(not far.is_empty() and bool(fr.get("known", false)) and int(fr.get("won", 0)) == far.size() and int(fr.get("merit", 0)) == 2 * far.size() and bool(fr.get("done", false)),
		"the real second leg read: %d Far Postings won, %d merit, the leg done" % [int(fr.get("won", 0)), int(fr.get("merit", 0))])
	p.ok(int(rd["done"]) == 5 and int(rd["postings"]) == 10 and not bool(rd["finished"]) and int(rd["merit"]) == 15 + 2 * far.size(),
		"the Road's own count unmoved (5 of 10, no baton), the Far Postings' merit beside it (%d in all)" % int(rd["merit"]))
	## a war's end against it: The Far Postings pinned on
	var w: Node = Session.new()
	w.instant = true
	p.get_tree().root.add_child(w)
	w.new_game({"map": "res://maps/knife7.json", "seed": 2811, "length": "short", "deal": "random", "seats": [
		{"id": "red", "name": "Dad", "kind": "ai", "ai": "varek", "portrait": "player"},
		{"id": "blue", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"}]})
	## (the commanders play it out; Dad's chair handed back for the ending)
	var guard := 0
	while w.phase != Session.Phase.GAME_OVER and guard < 400:
		guard += 1
		if w.phase == Session.Phase.CINEMA:
			w.cinema_done()
		elif w.phase == Session.Phase.RECAP:
			w.next_round()
		else:
			break
	for seat in w.seats:
		if str(seat["id"]) == "red":
			seat["kind"] = "human"
	var got: Dictionary = Career.war_ended(w) if w.phase == Session.Phase.GAME_OVER else {}
	p.ok((got.get("medals", []) as Array).has("far_postings") and (got.get("new", []) as Array).has("far_postings"),
		"a war's end with every Far Posting won pins The Far Postings on (%s)" % str(got.get("medals", [])))
	w.queue_free()
	main.show_record()
	await p.frames(20)
	var rec: Control = main.current
	var cell: Control = rec.find_child("Cell_far_postings", true, false) if rec != null else null
	var md: Control = null
	for c in (cell.get_children() if cell != null else []):
		if c.get_script() == Medal:
			md = c
	p.ok(md != null and bool(md.get("earned")) and md.pictured() == ResourceLoader.exists(Medal.ART % "far_postings"),
		"the record's case: The Far Postings won and lit, %s" % ("painted" if md != null and md.pictured() else "drawn"))
	rec.show_page("honours")
	await p.frames(6)
	var hon: Control = rec.find_child("HonoursPage", true, false)
	p.ok(_sub(hon, "decorations").contains("and %d of the Far Postings" % far.size()) and _value(hon, "decorations") == "%d of %d" % [(Career.read()["medals"] as Dictionary).size(), Career.MEDALS.size()],
		"honours of war: \"%s\", \"%s\"" % [_value(hon, "decorations"), _sub(hon, "decorations")])
	for sc in SCREENS:
		await _on(sc)
		await p.frames(8)
		await _snap("09_far_honours_" + sc[2])
		_whole(hon, "honours with the Far Postings at %s" % sc[2])
	await _on(SCREENS[0])
	rec.show_page("record")
	rec.pick("far_postings")
	await p.frames(4)
	await _snap("10_far_case")
	Tour.PATH = Tour.DEFAULT_PATH
	_rm(PROBE_TOUR)
	main.show_title()
	await p.frames(10)


func _fresh() -> void:
	## a record with no war in it: nothing worn, nothing to name
	_rm(PROBE_CAREER)
	Career._write(Career._blank())
	main.show_record()
	await p.frames(20)
	var rec: Control = main.current
	var nm: Label = rec.find_child("Name", true, false) if rec != null else null
	p.ok(rec != null and rec.find_child("Badge", true, false) == null and nm != null and not nm.text.contains("Ensign"), "a fresh record: no board, no rank before the name (\"%s\")" % (nm.text if nm else ""))
	rec.show_page("honours")
	await p.frames(4)
	var hon: Control = rec.find_child("HonoursPage", true, false)
	p.ok(hon != null and _text_of(hon).contains("No wars yet") and hon.find_child("Cards", true, false) == null, "and Honours of war says what it will hold")
	await _snap("08_fresh_honours")
	main.show_setup()
	await p.frames(20)
	p.ok(main.current != null and main.current.find_child("RankBadge", true, false) == null, "and the setup card wears nothing")
	main.show_title()
	await p.frames(10)


# ------------------------------------------------------------------ facts about the picture

func _whole(root: Control, what: String) -> void:
	## every label's words whole: none trimmed, none with lines hidden, none past the right of its page
	var cut: Array = []
	var right: float = root.get_global_rect().end.x + 1.0
	for c in root.find_children("*", "Label", true, false):
		var l: Label = c
		if not l.is_visible_in_tree() or l.text == "":
			continue
		if l.get_visible_line_count() < l.get_line_count() or l.get_global_rect().end.x > right or (l.clip_text and not _fits_label(l)):
			cut.append(l.text.left(30))
	p.ok(cut.is_empty(), "%s: every word whole%s" % [what, "" if cut.is_empty() else "; cut: " + " | ".join(PackedStringArray(cut))])


func _fits_label(l: Label) -> bool:
	var f: Font = l.get_theme_font("font")
	var fs: int = l.get_theme_font_size("font_size")
	return f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= l.size.x + 1.0 and _inside(l)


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
