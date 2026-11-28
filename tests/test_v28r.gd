## v2.8, the record lane: what a career gives the player (game/core/career.gd, game/ui/rank_badge.gd,
## game/ui/service_record.gd).
## - RV-011 F1: an ending shown again after the Road's write failed shows the promotion the Road's medal brings;
## - a rank is worn: before the player's name once the record holds a war, never on a name that is no name;
## - the ladder: what each rank took, and what the next one asks;
## - honours of war: the lifetime counts kept from tonight on (lands, capitals, the longest odds, the maps), the
##   nemesis and the commander beaten most, from a record written before them too;
## - the rank badge: what it wears, and that it stands aside when there is nothing to wear.
## The tests' own wars never write a career: the save slot is moved aside, and the career is kept in a file of this run's.
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Career := preload("res://game/core/career.gd")
const RankBadge := preload("res://game/ui/rank_badge.gd")

var _path := "" ## a career file for this run alone


func run(report: Callable, tree: SceneTree) -> void:
	_path = "user://test_career28_%d.json" % OS.get_process_id()
	Career.PATH = Career.DEFAULT_PATH
	Career.road_stub = null
	report.call(Session.SAVE_PATH != Career.PLAYERS_SLOT and not Career.on(), "the tests' wars write no career (their save slot is %s)" % Session.SAVE_PATH)
	_shown_again(report, tree)
	_worn(report, tree)
	_life(report, tree)
	_history(report)
	_honours(report)
	_badge(report, tree)
	_far(report, tree)
	_clean()
	Career.PATH = Career.DEFAULT_PATH
	Career.road_stub = null
	Career.far_stub = null


func _clean() -> void:
	for p in [_path, _path + ".part"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func _war(tree: SceneTree, seed: int, map: String = "res://maps/knife7.json", seats: Array = []) -> Node:
	## a war played to its end by the commanders themselves
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	if seats.is_empty():
		seats = [{"id": "red", "name": "Dad", "kind": "ai", "ai": "varek", "portrait": "player"},
			{"id": "blue", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"}]
	s.new_game({"map": map, "seed": seed, "length": "short", "deal": "random", "seats": seats})
	var guard := 0
	while s.phase != Session.Phase.GAME_OVER and guard < 400:
		guard += 1
		if s.phase == Session.Phase.CINEMA:
			s.cinema_done()
		elif s.phase == Session.Phase.RECAP:
			s.next_round()
		else:
			break
	return s


func _sit(s: Node, pid: String) -> void:
	## the war was the commanders'; the record is asked whose it would be had this seat been a person's
	for seat in s.seats:
		if str(seat["id"]) == pid:
			seat["kind"] = "human"


func _general(c: Dictionary = {}) -> Dictionary:
	## a General with the Road one posting short of its end
	var r: Dictionary = c if not c.is_empty() else Career._blank()
	r["name"] = "Dad"
	r["wars"] = 30
	r["won"] = 18
	r["merit"] = 75
	r["rank"] = 6
	return r


# ---------------------------------------------------------------- RV-011 F1

func _shown_again(report: Callable, tree: SceneTree) -> void:
	## The last posting's war, and the Road's file couldn't be written the first time the ending was shown: no medal
	## kept, so no Marshal. Shown again (the same war), the Road writes it this time; the career already holds the war
	## and hands back its answer, which must now carry the promotion the Road's end brings, not the General it said
	Career.PATH = _path
	_clean()
	Career._write(_general())
	Career.road_stub = {"postings": 2, "a": {"medal": "gold"}, "b": {"medal": ""}}
	var s: Node = _war(tree, 271)
	_sit(s, "red")
	var failed := func() -> Dictionary:
		return {"posting": "b", "medal": "bronze", "baton": true, "counted": false, "unsaved": true}
	var first: Dictionary = Career.war_and_road(s, failed)[0]
	report.call(str((first.get("rank_after", {}) as Dictionary).get("id", "")) == "general",
		"the first showing, the Road unsaved: the war counted, still a General (%s)" % str((first.get("rank_after", {}) as Dictionary).get("name", "?")))
	var wrote := func() -> Dictionary:
		Career.road_stub = {"postings": 2, "a": {"medal": "gold"}, "b": {"medal": "bronze"}}
		return {"posting": "b", "medal": "bronze", "baton": true, "counted": true}
	var second: Dictionary = Career.war_and_road(s, wrote)[0]
	var before: Dictionary = second.get("rank_before", {})
	var after: Dictionary = second.get("rank_after", {})
	report.call(bool(second.get("again", false)) and str(before.get("id", "")) == "general" and str(after.get("id", "")) == "marshal",
		"RV-011 F1: shown again once the Road has written its medal, the ending's rank is the Marshal's, the war not counted twice (%s to %s)" % [str(before.get("name", "?")), str(after.get("name", "?"))])
	var c: Dictionary = Career.read()
	report.call(int(c["wars"]) == 31 and int(c["rank"]) == 7 and str(((c["last"] as Dictionary).get("result", {}) as Dictionary).get("rank_after", {}).get("id", "")) == "marshal",
		"and the record holds the war once, the Marshal as the rank held, and the answer a third showing gives (wars %d, rank %d)" % [int(c["wars"]), int(c["rank"])])
	var third: Dictionary = Career.war_and_road(s, wrote)[0]
	report.call(str((third.get("rank_after", {}) as Dictionary).get("id", "")) == "marshal" and int(Career.read()["wars"]) == 31, "a third showing says the same")
	Career.road_stub = null
	_clean()
	s.queue_free()


# ---------------------------------------------------------------- a rank worn

func _worn(report: Callable, tree: SceneTree) -> void:
	var col: Dictionary = {"id": "colonel", "name": "Colonel"}
	report.call(Career.worn("Dad", col) == "Colonel Dad", "the rank stands before the name: %s" % Career.worn("Dad", col))
	report.call(Career.worn("You", col) == "Colonel (you)" and Career.worn("", col) == "Colonel" and Career.worn("Player 2", col) == "Colonel",
		"a name that is no name: \"%s\", \"%s\", \"%s\"" % [Career.worn("You", col), Career.worn("", col), Career.worn("Player 2", col)])
	report.call(Career.worn("General Alex", col) == "General Alex" and Career.worn("Sir Hugh", col) == "Sir Hugh" and Career.worn("  Dad ", col) == "Colonel Dad",
		"a name that already carries a rank or a title keeps as it is")
	Career.PATH = Career.DEFAULT_PATH
	report.call(not Career.wears(), "under a test (the save slot moved aside) there is no rank to wear")
	Career.PATH = _path
	_clean()
	report.call(not Career.wears(), "nor before the record holds a war")
	var c: Dictionary = Career._blank()
	c["wars"] = 1
	c["merit"] = 2
	Career._write(c)
	report.call(Career.wears() and str(Career.rank()["id"]) == "lieutenant", "after one: a Lieutenant, worn")
	var s: Node = _war(tree, 271)
	report.call(Career.wearer(s) == "", "nobody wears it at a table of commanders alone")
	_sit(s, "red")
	report.call(Career.wearer(s) == "red", "the one person at the table wears it")
	_sit(s, "blue")
	report.call(Career.wearer(s) == "", "and nobody at a table of two people (the table's war, nobody's career)")
	s.queue_free()
	_clean()


# ---------------------------------------------------------------- honours of war

func _life(report: Callable, tree: SceneTree) -> void:
	Career.PATH = _path
	_clean()
	var s: Node = _war(tree, 271)
	_sit(s, "red")
	var got: Dictionary = Career.war_ended(s)
	var f: Dictionary = got.get("facts", {})
	var c: Dictionary = Career.read()
	var life: Dictionary = c["life"]
	report.call(int(life.get("from", -1)) == 0 and int(life["lands"]) == int(f["captures"]) and int(life["battles"]) == int(f["battles"]) and int(life["battles_won"]) == int(f["battles_won"])
		and int(life["capitals_taken"]) == int(f["capitals_taken"]) and int(life["capitals_lost"]) == int(f["capitals_lost"]),
		"a first war's numbers are the lifetime's (lands %d, battles %d of %d)" % [int(life["lands"]), int(life["battles_won"]), int(life["battles"])])
	var maps: Dictionary = life["maps"]
	report.call(maps.size() == 1 and int((maps.values()[0] as Dictionary)["wars"]) == 1 and str((maps.values()[0] as Dictionary)["name"]) == str(s.map.display_name),
		"the map it was fought on, by name")
	report.call((c["ranks"] as Dictionary).has("lieutenant") and int(((c["ranks"] as Dictionary)["lieutenant"] as Dictionary)["war"]) == 1,
		"the rank it brought is written down with the war it came in (%s)" % str(c["ranks"]))
	## the longest odds: kept at the least chance of all the wars'
	var held: Dictionary = c.duplicate(true)
	for p in [0.2, 0.08, 0.15]:
		Career._count_life(held, {"map": "knife7", "longest": {"p": p, "land": str(s.map.regions.keys()[0]) if s.map.get("regions") is Dictionary else "", "a": 2, "d": 6}}, s, {"map_name": "The Knife", "when": "2026-11-27"})
	report.call(is_equal_approx(float((held["life"] as Dictionary)["longest"]["p"]), 0.08) and str((held["life"] as Dictionary)["longest"]["map_name"]) == "The Knife",
		"the longest odds won are the least chance of all, with the map they came on (%.2f)" % float((held["life"] as Dictionary)["longest"]["p"]))
	report.call(int((held["life"] as Dictionary)["maps"]["knife7"]["wars"]) == 4, "and every war counted on its map")
	s.queue_free()
	_clean()
	## a record from before v2.8: the maps read back from its list, the rest counted from its next war on
	var old: Dictionary = Career._blank()
	old["wars"] = 3
	old["log"] = [{"map": "known24", "map_name": "The Known World", "won": true, "merit": 4}, {"map": "known24", "map_name": "The Known World", "won": false, "merit": 1},
		{"map": "ring", "map_name": "The Ring", "won": true, "merit": 3}, {"table": true, "map": "ring", "map_name": "The Ring", "names": ["A", "B"]}]
	var begun: Dictionary = Career._life_begun(old)
	report.call(int(begun["from"]) == 3 and int(begun["maps"]["known24"]["wars"]) == 2 and int(begun["maps"]["known24"]["won"]) == 1 and int(begun["maps"]["ring"]["wars"]) == 1,
		"a record from before: its maps read back from the wars listed (the table's war not among them), its lands counted from war 4 on")


func _history(report: Callable) -> void:
	var c: Dictionary = Career._blank()
	c["wars"] = 3
	c["merit"] = 13
	c["log"] = [{"when": "2026-11-25", "merit": 3, "won": true}, {"when": "2026-11-26", "merit": 4, "won": false}, {"when": "2026-11-27", "merit": 6, "won": true}]
	var h: Dictionary = Career.rank_history(c)
	report.call(int(h["lieutenant"]["war"]) == 1 and int(h["captain"]["war"]) == 2 and int(h["major"]["war"]) == 3 and str(h["major"]["when"]) == "2026-11-27" and not h.has("colonel"),
		"each rank held, read back from the wars listed: Lieutenant in the 1st, Captain the 2nd, Major the 3rd (%s)" % str(h))
	c["ranks"] = {"major": {"when": "2026-11-28", "war": 9}}
	report.call(int(Career.rank_history(c)["major"]["war"]) == 9, "a rank written down as it came is told as written")
	var short: Dictionary = c.duplicate(true)
	short["ranks"] = {}
	short["wars"] = 90
	short["merit"] = 51
	short["log"] = [{"when": "2026-11-27", "merit": 2, "won": true}]
	var hs: Dictionary = Career.rank_history(short)
	report.call(int(hs["general"]["war"]) == 90 and (hs["captain"] as Dictionary).is_empty(),
		"a long record whose list has lost its first wars: what the list can place, placed; the rest held without a day")


func _honours(report: Callable) -> void:
	var c: Dictionary = Career._blank()
	c["wars"] = 9
	c["won"] = 4
	c["versus"] = {"oren": {"wars": 4, "won": 3, "lost": 1, "last": "won"}, "quill": {"wars": 3, "won": 0, "lost": 2, "last": "lost"}, "varek": {"wars": 3, "won": 1, "lost": 2, "last": "lost"}}
	c["log"] = [{"map": "known24", "map_name": "The Known World", "won": true, "merit": 4}, {"map": "ring", "map_name": "The Ring", "won": false, "merit": 1},
		{"map": "ring", "map_name": "The Ring", "won": true, "merit": 3}]
	var h: Dictionary = Career.honours(c)
	report.call(str(h["nemesis"].get("ai", "")) == "varek" and int(h["nemesis"]["n"]) == 2, "the nemesis: the commander who has beaten you most, the harder of two even (%s)" % str(h["nemesis"].get("name", "")))
	report.call(str(h["beaten"].get("ai", "")) == "oren" and int(h["beaten"]["n"]) == 3, "and the one you've beaten most (%s)" % str(h["beaten"].get("name", "")))
	report.call(str(h["map"].get("id", "")) == "ring" and int(h["map"]["wars"]) == 2, "the map most fought on, from the wars listed when the counts are new (%s)" % str(h["map"].get("name", "")))
	var none: Dictionary = Career.honours(Career._blank())
	report.call(none["nemesis"].is_empty() and none["beaten"].is_empty() and none["map"].is_empty() and none["life"].is_empty(), "a fresh record: nothing to name")


# ---------------------------------------------------------------- the rank badge

func _badge(report: Callable, tree: SceneTree) -> void:
	Career.PATH = Career.DEFAULT_PATH
	var b: Control = RankBadge.new()
	tree.root.add_child(b)
	b.refresh()
	report.call(not b.visible and not RankBadge.worn(), "with nothing to wear (a test, a fresh player) the badge stands aside")
	b.queue_free()
	var all_drawn := true
	for r in Career.RANKS:
		var one: Control = RankBadge.new()
		one.rank_id = str(r["id"])
		tree.root.add_child(one)
		one.refresh()
		var words: Label = one.get_node_or_null("Words")
		var board: Control = one.get_node_or_null("Board")
		all_drawn = all_drawn and one.visible and words != null and words.text == str(r["name"]) and board != null and board.custom_minimum_size.y >= 26.0
		one.queue_free()
	report.call(all_drawn, "each of the eight ranks has its board and its name")
	Career.PATH = _path
	_clean()
	var c: Dictionary = Career._blank()
	c["wars"] = 12
	c["merit"] = 23
	Career._write(c)
	var worn: Control = RankBadge.new()
	worn.words = false
	tree.root.add_child(worn)
	worn.refresh()
	var wl: Label = worn.get_node("Words")
	report.call(worn.visible and not wl.visible and worn.tooltip_text.begins_with("Colonel.") and worn.tooltip_text.contains("Brigadier"),
		"the player's own: a Colonel's board, its name in the tooltip with what the Brigadier asks (\"%s\")" % worn.tooltip_text.replace("\n", " / "))
	## the title's way (the shell lane): `main` set, a click opens the service record
	var opened := [0]
	var fake := _Main.new()
	fake.opened = opened
	worn.main = fake
	worn.refresh()
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	worn._gui_input(click)
	report.call(opened[0] == 1 and worn.mouse_default_cursor_shape == Control.CURSOR_POINTING_HAND and worn.custom_minimum_size.y >= 44.0,
		"given the game's main, a click opens the service record, and the badge is a 44 px target")
	worn.main = null
	fake.free()
	worn.queue_free()
	_clean()


class _Main:
	extends Node
	var opened: Array = []

	func show_record() -> void:
		opened[0] += 1


# ---------------------------------------------------------------- the Far Postings (the Road's second leg)

func _far(report: Callable, tree: SceneTree) -> void:
	## the tour lane's second leg: its medals add merit at the Road's rates; every one won is a decoration of its own;
	## the baton, and so the last rank, stays the first leg's
	Career.PATH = _path
	_clean()
	Career.road_stub = {"postings": 2, "a": {"medal": "gold"}, "b": {"medal": ""}}
	Career.far_stub = {"postings": 2, "x": {"medal": "silver"}, "y": {"medal": ""}}
	var rd: Dictionary = Career.road()
	report.call(int(rd["merit"]) == 5 and int(rd["far"]["merit"]) == 2 and int(rd["far"]["won"]) == 1 and not bool(rd["far"]["done"]) and int(rd["done"]) == 1 and int(rd["postings"]) == 2,
		"a Far Posting's silver adds 2 merit beside the Road's gold, the Road's own count unmoved (merit %d)" % int(rd["merit"]))
	Career.far_stub = {"postings": 2, "x": {"medal": "silver"}, "y": {"medal": "bronze"}}
	rd = Career.road()
	var c: Dictionary = Career._blank()
	c["merit"] = 80
	c["rank"] = 6
	report.call(bool(rd["far"]["done"]) and not bool(rd["finished"]) and str(Career.rank(c)["id"]) == "general",
		"every Far Posting won, the first leg not: no baton, and the Marshal still waits on the Road (%s)" % str(Career.rank(c)["name"]))
	report.call(Career.earned({"far_done": true}, Career._blank()).has("far_postings") and not Career.earned({"far_done": true}, {"medals": {"far_postings": {"n": 1}}}).has("far_postings"),
		"The Far Postings: earned once, when every one of them is won")
	## at a war's end: pinned on the war that finishes the leg, and only that once
	var s: Node = _war(tree, 271)
	_sit(s, "red")
	Career.far_stub = {"postings": 2, "x": {"medal": "silver"}, "y": {"medal": ""}}
	var finish := func() -> Dictionary:
		Career.far_stub = {"postings": 2, "x": {"medal": "silver"}, "y": {"medal": "gold"}}
		return {"posting": "y", "medal": "gold"}
	var got: Dictionary = Career.war_and_road(s, finish)[0]
	report.call((got.get("medals", []) as Array).has("far_postings") and (got.get("new", []) as Array).has("far_postings"), "the war that wins the last Far Posting pins the decoration on (%s)" % str(got.get("medals", [])))
	var s2: Node = _war(tree, 273)
	_sit(s2, "red")
	var again: Dictionary = Career.war_ended(s2)
	report.call(not (again.get("medals", []) as Array).has("far_postings") and int(((Career.read()["medals"] as Dictionary).get("far_postings", {}) as Dictionary).get("n", 0)) == 1,
		"and the next war doesn't pin it again")
	s.queue_free()
	s2.queue_free()
	Career.road_stub = null
	Career.far_stub = null
	_clean()
