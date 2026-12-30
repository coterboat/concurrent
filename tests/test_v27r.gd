## v2.7, the record lane: what a war leaves behind (game/core/career.gd) and how it is told
## (game/ui/chronicle.gd).
## - the tests' own wars never write a career: the save slot is moved aside, and the player's file is left
##   exactly as it was;
## - the career's arithmetic: merit, the ranks it buys, the Road the last rank asks for, a rank kept;
## - every decoration's condition, on a hand-written war that earns it and one that just misses;
## - a real war read back: replayed round by round to the hashes it was played to, its facts in the
##   contract's shape, the record written once however often the ending is shown;
## - the chronicle: six to ten lines, the opening first and the ending last, no line left unfilled.
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Career := preload("res://game/core/career.gd")
const Chronicle := preload("res://game/ui/chronicle.gd")
const Hash := preload("res://engine/hash.gd")
const Medal := preload("res://game/ui/medal.gd")

var _path := "" ## a career file for this run alone


func run(report: Callable, tree: SceneTree) -> void:
	_path = "user://test_career_%d.json" % OS.get_process_id()
	Career.PATH = Career.DEFAULT_PATH
	Career.road_stub = null
	_fenced(report, tree)
	_ranks(report)
	_decorations(report)
	_pictures(report)
	_real_war(report, tree)
	_road_first(report, tree)
	_unsaved(report, tree)
	_tables(report, tree)
	_words(report, tree)
	_claims(report, tree)
	_clean()
	Career.PATH = Career.DEFAULT_PATH
	Career.road_stub = null


func _clean() -> void:
	for p in [_path, _path + ".part"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func _war(tree: SceneTree, seed: int, map: String = "res://maps/knife7.json", seats: Array = [], victory: String = "", length: String = "short") -> Node:
	## a war played to its end by the commanders themselves
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	if seats.is_empty():
		seats = [{"id": "red", "name": "Dad", "kind": "ai", "ai": "varek", "portrait": "player"},
			{"id": "blue", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"}]
	var cfg := {"map": map, "seed": seed, "length": length, "deal": "random", "seats": seats}
	if victory != "":
		cfg["victory"] = victory
	s.new_game(cfg)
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


# ---------------------------------------------------------------- nothing written under a test's save path

func _fenced(report: Callable, tree: SceneTree) -> void:
	report.call(Session.SAVE_PATH != Career.PLAYERS_SLOT and not Career.on(), "the tests' wars write no career (their save slot is %s)" % Session.SAVE_PATH)
	var had: bool = FileAccess.file_exists(Career.DEFAULT_PATH)
	var was: String = FileAccess.get_file_as_string(Career.DEFAULT_PATH) if had else ""
	var stamp: int = FileAccess.get_modified_time(Career.DEFAULT_PATH) if had else 0
	var s: Node = _war(tree, 271)
	_sit(s, "red")
	var got: Dictionary = Career.war_ended(s)
	report.call(not got.is_empty() and not bool(got["counted"]), "a war ended under a test's save path says what it would have earned, and counts nothing")
	var same: bool = FileAccess.file_exists(Career.DEFAULT_PATH) == had and (not had or (FileAccess.get_file_as_string(Career.DEFAULT_PATH) == was and FileAccess.get_modified_time(Career.DEFAULT_PATH) == stamp))
	report.call(same and not FileAccess.file_exists(Career.DEFAULT_PATH + ".part"), "the player's own record is exactly as it was (%s)" % ("there, untouched" if had else "none, and none made"))
	var saved: String = Session.SAVE_PATH
	Session.SAVE_PATH = Career.PLAYERS_SLOT
	report.call(Career.on(), "the player's own save slot is the one that writes a career")
	Session.SAVE_PATH = saved
	Career.PATH = _path
	report.call(Career.on(), "and a test that points the career at a file of its own keeps one there")
	s.queue_free()


# ---------------------------------------------------------------- merit and the ranks

func _ranks(report: Callable) -> void:
	Career.PATH = _path
	_clean()
	Career.road_stub = null
	var c: Dictionary = Career.read()
	var r: Dictionary = Career.rank(c)
	report.call(str(r["id"]) == "ensign" and str(r["next"]) == "Lieutenant" and is_zero_approx(float(r["progress"])), "an empty record is an ensign's, a lieutenant's next (%s)" % str(r["asks"]))
	var names: Array = []
	var climbing := true
	for i in Career.RANKS.size():
		names.append(str(Career.RANKS[i]["name"]))
		if i > 0 and int(Career.RANKS[i]["merit"]) <= int(Career.RANKS[i - 1]["merit"]):
			climbing = false
	report.call(climbing and str(names[0]) == "Ensign" and str(names[-1]) == "Marshal" and names.size() == 8, "eight ranks, ensign to marshal, each asking more than the last (%s)" % ", ".join(PackedStringArray(names)))
	c["merit"] = 1
	report.call(str(Career.rank(c)["id"]) == "lieutenant", "one war seen through makes a lieutenant")
	c["merit"] = 4
	r = Career.rank(c)
	report.call(str(r["id"]) == "lieutenant" and is_equal_approx(float(r["progress"]), 0.75) and int(r["need"]) == 5, "3 merit of the 4 between lieutenant and captain is three-quarters of the way (%s)" % str(r["asks"]))
	c["merit"] = 49
	report.call(str(Career.rank(c)["id"]) == "brigadier", "49 merit is a brigadier's")
	c["merit"] = 50
	report.call(str(Career.rank(c)["id"]) == "general", "50 a general's")
	## the last rank, with no Road in this build: merit alone
	c["merit"] = 70
	var no_road: bool = not ResourceLoader.exists(Career.TOUR)
	if no_road:
		report.call(str(Career.rank(c)["id"]) == "marshal", "with no Road in the build, 70 merit is the baton")
	## with a Road: the baton waits at its end, and its medals are merit
	Career.road_stub = {"postings": 3, "a": {"medal": "gold", "rounds": 6}, "b": {"medal": "", "rounds": 0}}
	var rd: Dictionary = Career.road()
	report.call(bool(rd["known"]) and int(rd["postings"]) == 3 and int(rd["done"]) == 1 and int(rd["merit"]) == 3 and not bool(rd["finished"]), "the Road counts: one gold of three postings is 3 merit, and not the end of it")
	c["merit"] = 80
	r = Career.rank(c)
	report.call(str(r["id"]) == "general" and int(r["merit"]) == 83 and str(r["asks"]).contains("Marshal's Road"), "merit enough and the Road unfinished: still a general (%s)" % str(r["asks"]))
	c["merit"] = 47
	report.call(str(Career.rank(c)["id"]) == "general", "the Road's medals count toward a rank (47 and 3)")
	Career.road_stub = {"postings": 2, "a": {"medal": "bronze"}, "b": {"medal": "silver"}}
	c["merit"] = 67
	r = Career.rank(c)
	report.call(str(r["id"]) == "marshal" and str(r["next"]) == "" and is_equal_approx(float(r["progress"]), 1.0), "the Road walked and 70 merit: a marshal, with nothing left to ask")
	## a rank once held is kept
	Career.road_stub = null
	c["merit"] = 3
	c["rank"] = 4
	report.call(str(Career.rank(c)["id"]) == "colonel", "a rank once held is kept, whatever becomes of the merit")
	var v: Dictionary = Career.versus("varek", Career.read())
	report.call(int(v["wars"]) == 0 and str(v["last"]) == "", "a commander never met: no wars, no last word")


# ---------------------------------------------------------------- each decoration's condition

func _facts(over: Dictionary = {}) -> Dictionary:
	## a plain war, lost on points in the middle of the table, that earns nothing
	var f := {"ok": true, "won": false, "how": "points", "map": "known24", "rounds": 8, "rounds_total": 8, "walkins": 0, "walked": 1, "captures": 4,
		"battles": 9, "battles_won": 4, "fortune_on": true, "capitals_on": true, "luck": 0.0, "place": 2, "of": 3, "alive": true, "score": 20, "margin": -6,
		"capitals_taken": 0, "capital_lost": true, "capital_retaken": false, "was_last": false, "fortune_calls": 2, "upsets": 0, "knockouts": 0,
		"rivals": [{"pid": "blue", "ai": "veteran", "name": "A rival", "level": "veteran", "human": false}, {"pid": "green", "ai": "recruit", "name": "Another", "level": "recruit", "human": false}]}
	f.merge(over, true)
	return f


func _career(over: Dictionary = {}) -> Dictionary:
	## a record some way in: the once-only decorations already held, so a war's own show alone
	var c := {"wars": 4, "won": 2, "streak": 0, "maps": {"known24": 2}, "medals": {"ribbon": {"n": 1}, "laurel": {"n": 1}}}
	c.merge(over, true)
	return c


func _decorations(report: Callable) -> void:
	report.call(Career.earned(_facts(), _career()).is_empty(), "a plain war lost in the middle of the table earns nothing")
	var win := {"won": true, "place": 1, "margin": 6, "walked": 1, "fortune_calls": 2}
	report.call(Career.earned(_facts(win), _career()).is_empty(), "and a plain war won, against commanders with no name, nothing new")
	## [id, the war that earns it, the war that just misses, the record (or {} for the usual one)]
	var cases := [
		["ribbon", {}, {}, {"wars": 1, "won": 0, "medals": {}}],
		["laurel", win, {}, {"wars": 1, "won": 1, "medals": {"ribbon": {"n": 1}}}],
		["latchkey", {"walkins": 3}, {"walkins": 2}, {}],
		["bolted_door", win.merged({"walked": 0, "rounds": 5}, true), win.merged({"walked": 0, "rounds": 4}, true), {}],
		["forlorn_hope", {"upsets": 1}, {"upsets": 0}, {}],
		["restoration", {"capital_lost": true, "capital_retaken": true}, {"capital_lost": true, "capital_retaken": false}, {}],
		["ember_star", win.merged({"was_last": true}, true), {"was_last": true}, {}],
		["honest_die", win.merged({"fortune_calls": 0, "battles": 5}, true), win.merged({"fortune_calls": 1, "battles": 5}, true), {}],
		["black_dice", win.merged({"luck": -2.0}, true), win.merged({"luck": -1.9}, true), {}],
		["iron_crown", win.merged({"how": "conquest", "rounds": 6}, true), {"how": "conquest", "rounds": 6}, {}],
		["crownbreaker", {"capitals_taken": 2}, {"capitals_taken": 1}, {}],
		["broken_sword", {"knockouts": 1}, {"knockouts": 0}, {}],
		["hairs_breadth", win.merged({"margin": 3}, true), win.merged({"margin": 4}, true), {}],
		["last_square", {"capital_lost": false}, {"capital_lost": false, "rounds": 7}, {}],
		["sabres", {"battles_won": 10}, {"battles_won": 9}, {}],
		["grand_table", win.merged({"rivals": _rivals(["veteran", "veteran", "recruit"])}, true), win.merged({"rivals": _rivals(["veteran", "veteran"])}, true), {}],
		["sealed_packet", win.merged({"how": "orders"}, true), {"how": "orders"}, {}],
		["throne_room", win.merged({"how": "capitals"}, true), {"how": "capitals"}, {}],
		["reprieve", {"claims_broken": 1}, {"claims_broken": 0}, {}],
		["triple_laurel", win, win, {"streak": 3}],
		["long_service", {}, {}, {"wars": 10}],
		["compass", win, win, {"maps": {"a": 1, "b": 1, "c": 2, "d": 1, "e": 1}}],
		["far_postings", {"far_done": true}, {"far_done": false}, {}], ## (v2.8: the Road's second leg; its once in test_v28r)
	]
	var seen := {}
	for cs in cases:
		var id: String = cs[0]
		seen[id] = true
		var rec: Dictionary = _career(cs[3])
		var got: Array = Career.earned(_facts(cs[1]), rec)
		var missed: Array = Career.earned(_facts(cs[2]), _career() if not (cs[3] as Dictionary).is_empty() else rec)
		if (cs[3] as Dictionary).is_empty():
			report.call(got.has(id) and not missed.has(id), "%s: %s" % [str(Career.medal(id)["name"]), str(Career.medal(id)["for"])])
		else:
			## the career's own: earned when the record reaches it, and only the once
			var held: Dictionary = rec.duplicate(true)
			(held["medals"] as Dictionary)[id] = {"n": 1}
			report.call(got.has(id) and not missed.has(id) and not Career.earned(_facts(cs[1]), held).has(id), "%s, once: %s" % [str(Career.medal(id)["name"]), str(Career.medal(id)["for"])])
	report.call(Career.earned(_facts(win.merged({"fortune_calls": 0, "fortune_on": false}, true)), _career()).is_empty() and Career.earned(_facts(win.merged({"fortune_calls": 0, "ok": false}, true)), _career()).is_empty(),
		"The Honest Die wants Fortune at the table, and the war read back to prove she was never called")
	report.call(not Career.earned(_facts(win.merged({"how": "domination"}, true)), _career()).has("hairs_breadth") and Career.earned(_facts(win.merged({"how": "domination", "rounds": 6}, true)), _career()).has("iron_crown") and not Career.earned(_facts(win.merged({"how": "domination"}, true)), _career()).has("iron_crown"),
		"a war ended early is The Iron Crown's, never The Hair's Breadth's, and one won on lands in its last round is neither's")
	report.call(not Career.earned(_facts({"capital_lost": false, "alive": false}), _career()).has("last_square") and not Career.earned(_facts({"capital_lost": false, "capitals_on": false}), _career()).has("last_square"),
		"The Last Square wants a capital to have kept, and its commander still standing")
	## the trophies: something of his, off each commander beaten
	for ai_id in Career.COMMANDERS:
		var t: String = Career.trophy_of(ai_id)
		seen[t] = true
		var beat: Array = Career.earned(_facts(win.merged({"rivals": _rivals([ai_id])}, true)), _career())
		var lost: Array = Career.earned(_facts({"rivals": _rivals([ai_id])}), _career())
		report.call(beat.has(t) and not lost.has(t) and str(Career.medal(t).get("trophy", "")) == ai_id, "%s: %s" % [str(Career.medal(t)["name"]), str(Career.medal(t)["for"])])
	report.call(Career.trophy_of("veteran") == "" and not Career.earned(_facts(win.merged({"rivals": [{"pid": "blue", "ai": "varek", "name": "A friend", "level": "general", "human": true}]}, true)), _career()).has("trophy_varek"),
		"no trophy off a seat that isn't one of the six, nor off a person sitting in a commander's chair")
	var five := {}
	for ai_id in ["oren", "hask", "quill", "varek", "imre"]:
		five[Career.trophy_of(ai_id)] = {"n": 1}
	five["ribbon"] = {"n": 1}
	five["laurel"] = {"n": 1}
	seen["six_standards"] = true
	report.call(Career.earned(_facts(win.merged({"rivals": _rivals(["ysolde"])}, true)), _career({"medals": five})).has("six_standards")
		and not Career.earned(_facts(win.merged({"rivals": _rivals(["imre"])}, true)), _career({"medals": five})).has("six_standards"),
		"The Six Standards: the sixth commander beaten, not the fifth again")
	var all_seen := true
	var words_ok := true
	var ids := {}
	for m in Career.MEDALS:
		all_seen = all_seen and seen.has(str(m["id"]))
		words_ok = words_ok and str(m["name"]).begins_with("The ") and str(m["for"]).ends_with(".") and str(m["hint"]).ends_with(".") and not ids.has(m["id"]) \
			and (m["ribbon"] as Array).size() >= 2 and str(m["metal"]) in ["gold", "silver", "bronze", "iron"] and str(m["shape"]) in ["disc", "cross", "star", "shield", "wreath"]
		ids[m["id"]] = true
	report.call(all_seen and Career.MEDALS.size() == 30, "every one of the %d decorations has its condition tested here" % Career.MEDALS.size())
	report.call(words_ok, "and each has a name, what it was for, a hint for its empty place, and a ribbon, a metal and a shape to be drawn by")


func _pictures(report: Callable) -> void:
	## v2.7: each decoration as its picture where one is installed (assets/medals/<id>.webp), as its drawing in code
	## where not; one not yet won is its shadow either way
	var pictured := 0
	var agree := true
	for spec in Career.MEDALS:
		var mid: String = str(spec["id"])
		var md: Control = Medal.new()
		md.setup(mid)
		var has: bool = ResourceLoader.exists(Medal.ART % mid)
		agree = agree and md.pictured() == has
		pictured += 1 if has else 0
		md.free()
	report.call(agree, "each decoration is its picture where one is installed, its drawing where not (%d of %d pictured)" % [pictured, Career.MEDALS.size()])
	var stray: Array = []
	for f in DirAccess.get_files_at("res://assets/medals"):
		## (v2.8: and the Road's medal in its three metals, road_<metal>, the posting's medal on the ending's shelf)
		if f.ends_with(".webp") and Career.medal(f.get_basename()).is_empty() and not f.get_basename() in ["road_bronze", "road_silver", "road_gold"]:
			stray.append(f)
	report.call(stray.is_empty(), "every picture installed is a decoration's or the Road's (%s)" % (", ".join(PackedStringArray(stray)) if stray else "none stray"))
	var road: Control = Medal.new()
	road.setup("", true, 1, {"ribbon": ["1f3558", "d9b45a"], "metal": "silver", "shape": "star", "device": "flag"})
	report.call(not road.pictured(), "a medal with no picture of its own (a posting's) is drawn")
	road.free()
	var shade_ok := true
	for mid in ["ribbon", "reprieve"]:
		for won in [true, false]:
			var m2: Control = Medal.new()
			m2.setup(mid, won)
			shade_ok = shade_ok and m2.self_modulate == (Color.WHITE if won else Medal.SHADOW)
			m2.free()
	var drawn: Control = Medal.new()
	drawn.setup("", false, 1, {"ribbon": ["1f3558"], "metal": "gold", "shape": "disc", "device": "star"})
	shade_ok = shade_ok and drawn.self_modulate == Medal.SHADOW
	drawn.free()
	report.call(shade_ok, "one not yet won is its shadow, a picture's and a drawing's in the same shade")


func _rivals(ais: Array) -> Array:
	var out: Array = []
	var pids := ["blue", "green", "gold", "purple"]
	for i in ais.size():
		var level: String = str((Career.Ai.COMMANDERS.get(str(ais[i]), {}) as Dictionary).get("level", str(ais[i])))
		out.append({"pid": pids[i], "ai": str(ais[i]), "name": Career.commander_name(str(ais[i])), "level": level, "human": false})
	return out


# ---------------------------------------------------------------- a real war, read back and counted once

func _real_war(report: Callable, tree: SceneTree) -> void:
	Career.PATH = _path
	_clean()
	Career.road_stub = null
	var s: Node = _war(tree, 271)
	report.call(s.phase == Session.Phase.GAME_OVER and s.winner != "", "a war plays to its end (%s won in %d rounds)" % [s.name_of(s.winner), s.rounds_log.size()])
	var an: Dictionary = Career.annals(s)
	var rounds: Array = an["rounds"]
	report.call(bool(an["ok"]) and rounds.size() == s.rounds_log.size() + 1 and rounds.size() == s.history.size(), "read back: replayed to every round's hash, a record for the deployment and each of %d rounds" % s.rounds_log.size())
	var owners_match := true
	for t in s.world.territories.keys():
		var o: String = str(s.world.territories[t].owner)
		var kept: String = str((rounds[-1]["own"] as Dictionary).get(str(t), ""))
		if (o == "" or o == "unoccupied") != (kept == "") and o != kept:
			owners_match = false
		elif kept != "" and o != kept:
			owners_match = false
	report.call(owners_match and Hash.world_hash(rounds[-1]["world"]) == s.hashes[-1], "its last round is the world the war ended on, land for land")
	var kinds := {}
	var shaped := true
	for rec in rounds:
		for f in rec["story"]:
			kinds[str(f.get("kind", ""))] = int(kinds.get(str(f.get("kind", "")), 0)) + 1
			shaped = shaped and str(f.get("kind", "")) in ["took", "walkin", "capital", "out", "region", "lead", "upset", "held"]
	var took_n: int = int(kinds.get("took", 0)) + int(kinds.get("walkin", 0))
	var caps: int = int(s.stats["red"]["captures"]) + int(s.stats["blue"]["captures"])
	report.call(shaped and took_n > 0 and took_n <= caps, "its story is plain facts of the contract's kinds (%s; %d lands taken of the %d captures counted)" % [str(kinds), took_n, caps])
	## the same war, had red been a person: counted once, however often the ending is shown
	_sit(s, "red")
	var won: bool = s.winner == "red"
	var got: Dictionary = Career.war_ended(s)
	var c: Dictionary = Career.read()
	report.call(bool(got["counted"]) and bool(got["first"]) and int(c["wars"]) == 1 and int(c["won"]) == (1 if won else 0) and str(c["name"]) == "Dad",
		"the war goes in Dad's record: 1 fought, %d won" % int(c["won"]))
	var sum := 0
	for m in got["merit"]:
		sum += int(m["n"])
	report.call(sum == int(c["merit"]) and sum >= 3 and (got["new"] as Array).has("ribbon") and (got["medals"] as Array).has("ribbon") and int(Career.holds("ribbon")) == 1,
		"its merit adds up (%d: %s) and The Campaign Ribbon is pinned on" % [sum, str(got["merit"])])
	report.call(str(got["rank_before"]["id"]) == "ensign" and str(got["rank_after"]["id"]) != "ensign" and int(c["rank"]) == int(got["rank_after"]["index"]),
		"an ensign no longer: %s" % str(got["rank_after"]["name"]))
	var v: Dictionary = Career.versus("oren")
	report.call(int(v["wars"]) == 1 and int(v["won"]) == (1 if won else 0) and int(v["lost"]) == (0 if won else 1) and str(v["last"]) == ("won" if won else "lost"),
		"the score against Captain Oren: met once, %s" % str(v["last"]))
	report.call((got["medals"] as Array).has("trophy_oren") == won, "his spurs %s" % ("taken" if won else "still on his boots"))
	var entry: Dictionary = (c["log"] as Array)[-1]
	report.call(str(entry["id"]) == s.war_id and str(entry["map"]) == "knife7" and bool(entry["won"]) == won and int(entry["rounds"]) == s.rounds_log.size() and (entry["rivals"] as Array).size() == 1,
		"and the war is in the list of wars fought (%s, %s, %d rounds)" % [str(entry["map_name"]), str(entry["how"]), int(entry["rounds"])])
	var again: Dictionary = Career.war_ended(s)
	var c2: Dictionary = Career.read()
	report.call(bool(again["again"]) and int(c2["wars"]) == 1 and int(c2["merit"]) == int(c["merit"]) and (again["medals"] as Array) == (got["medals"] as Array) and (c2["log"] as Array).size() == 1,
		"shown again, the ending says what it said and the record counts nothing twice")
	## a second war: nothing is "first" any more, and the once-only ribbon isn't pinned again
	var s2: Node = _war(tree, 272)
	_sit(s2, "red")
	var got2: Dictionary = Career.war_ended(s2)
	var c3: Dictionary = Career.read()
	report.call(not bool(got2["first"]) and int(c3["wars"]) == 2 and not (got2["medals"] as Array).has("ribbon") and int(Career.holds("ribbon")) == 1 and (c3["log"] as Array).size() == 2,
		"a second war: the ribbon stays one ribbon")
	report.call(int(c3["streak"]) == (int(c["streak"]) + 1 if s2.winner == "red" else 0), "the run of wars won is kept (%d)" % int(c3["streak"]))
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(_path))
	report.call(typeof(raw) == TYPE_DICTIONARY and int(raw.get("v", 0)) == Career.VERSION and not FileAccess.file_exists(_path + ".part"), "the record on disk is whole (written beside itself, then put in place)")
	s.queue_free()
	s2.queue_free()


func _road_first(report: Callable, tree: SceneTree) -> void:
	## RV-009 F3: the last posting's medal finishes the Road, and the Road walked to its end is what the Marshal asks
	## for. The ending counts the war only once the Road has written that medal (Career.war_and_road), so the rank it
	## shows has the medal's merit and the Road's end in it, and the rank the war began at hasn't
	Career.PATH = _path
	_clean()
	var c: Dictionary = Career._blank()
	c["name"] = "Dad"
	c["wars"] = 30
	c["won"] = 18
	c["merit"] = 75
	c["rank"] = 6 ## a general's, held
	Career._write(c)
	Career.road_stub = {"postings": 2, "a": {"medal": "gold"}, "b": {"medal": ""}}
	var s: Node = _war(tree, 271)
	_sit(s, "red")
	var road_of := func() -> Dictionary:
		## the Road judges the last posting and writes its bronze, as tour.gd's war_ended writes tour.json
		Career.road_stub = {"postings": 2, "a": {"medal": "gold"}, "b": {"medal": "bronze"}}
		return {"posting": "b", "medal": "bronze", "baton": true}
	var both: Array = Career.war_and_road(s, road_of)
	var got: Dictionary = both[0]
	var gained := 0
	for m in got.get("merit", []):
		gained += int(m["n"])
	var before: Dictionary = got.get("rank_before", {})
	var after: Dictionary = got.get("rank_after", {})
	report.call(str(before.get("id", "")) == "general" and str(after.get("id", "")) == "marshal",
		"the last posting's ending: General before the war, Marshal after it, the Road's end counted (%s to %s)" % [str(before.get("name", "?")), str(after.get("name", "?"))])
	report.call(int(after.get("merit", 0)) == 75 + gained + 4 and int(before.get("merit", 0)) == 78,
		"the rank after has the posting's bronze in its merit, the rank before hasn't (%d, then %d: 75 kept, %d this war, the Road's 3 and 1)" % [int(before.get("merit", 0)), int(after.get("merit", 0)), gained])
	report.call(int(Career.read()["rank"]) == 7 and str((both[1] as Dictionary).get("medal", "")) == "bronze", "and the record keeps the Marshal as a rank held, the Road's answer handed on")
	Career.road_stub = null
	_clean()
	s.queue_free()


func _unsaved(report: Callable, tree: SceneTree) -> void:
	## RV-009 F2: a record that can't be written (here, its folder isn't there). The war isn't said to be kept, the
	## ending is told so ("unsaved"), and nothing is left half-written
	Career.road_stub = null
	Career.PATH = "user://no_such_folder_%d/career.json" % OS.get_process_id()
	var s: Node = _war(tree, 271)
	_sit(s, "red")
	var got: Dictionary = Career.war_ended(s)
	report.call(not got.is_empty() and not bool(got["counted"]) and bool(got.get("unsaved", false)) and not FileAccess.file_exists(Career.PATH) and not FileAccess.file_exists(Career.PATH + ".part"),
		"a record that can't be written: the war isn't said to be kept, the ending is told so, nothing half-written")
	Career.PATH = _path
	_clean()
	var ok: Dictionary = Career.war_ended(s)
	report.call(bool(ok["counted"]) and not ok.has("unsaved") and int(Career.read()["wars"]) == 1, "and where it can be, the same war is kept, and said to be")
	_clean()
	s.queue_free()


func _tables(report: Callable, tree: SceneTree) -> void:
	## whose career: nobody's for a war with no person in it, the table's for a war with two
	Career.PATH = _path
	_clean()
	var s: Node = _war(tree, 273)
	report.call(Career.war_ended(s).is_empty() and not FileAccess.file_exists(_path), "a war with no person at the table writes no career")
	_sit(s, "red")
	_sit(s, "blue")
	var got: Dictionary = Career.war_ended(s)
	var c: Dictionary = Career.read()
	report.call(bool(got["table"]) and (got["medals"] as Array).is_empty() and str(got["rank_after"]["id"]) == "ensign" and int(c["wars"]) == 0 and int(c["merit"]) == 0 and (c["versus"] as Dictionary).is_empty(),
		"a hotseat war is the table's: no merit, no decoration, no score against a commander")
	report.call((c["log"] as Array).size() == 1 and bool((c["log"] as Array)[0].get("table", false)) and ((c["log"] as Array)[0]["names"] as Array).size() == 2,
		"but it is in the list of wars fought, with who sat down")
	s.queue_free()
	## a three-seat war: the commander who didn't win it neither beat you nor was beaten
	_clean()
	var seats := [{"id": "red", "name": "Dad", "kind": "ai", "ai": "quill", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"},
		{"id": "green", "name": "Commodore Hask", "kind": "ai", "ai": "hask", "portrait": "hask"}]
	var s3: Node = _war(tree, 274, "res://maps/marches18.json", seats)
	_sit(s3, "red")
	var got3: Dictionary = Career.war_ended(s3)
	var w: String = s3.winner
	var vv: Dictionary = Career.versus("varek")
	var vh: Dictionary = Career.versus("hask")
	var right := true
	for pair in [["blue", vv], ["green", vh]]:
		var want: String = "won" if w == "red" else ("lost" if w == str(pair[0]) else "")
		right = right and str(pair[1]["last"]) == want and int(pair[1]["wars"]) == 1 and int(pair[1]["lost"]) == (1 if w == str(pair[0]) else 0)
	report.call(s3.phase == Session.Phase.GAME_OVER and right, "three at the table (%s won): Varek %s, Hask %s" % [s3.name_of(w), str(vv), str(vh)])
	var f: Dictionary = got3["facts"]
	report.call(int(f["of"]) == 3 and int(f["place"]) >= 1 and int(f["place"]) <= 3 and (f["rivals"] as Array).size() == 2 and str(f["rivals"][0]["level"]) == "general" and str(f["rivals"][1]["level"]) == "veteran",
		"the war's facts: placed %d of 3, against a general and a veteran (walk-ins %d, battles won %d of %d, Fortune called %d times)" % [int(f["place"]), int(f["walkins"]), int(f["battles_won"]), int(f["battles"]), int(f["fortune_calls"])])
	if w == "red":
		var want_merit: int = 1 + 3 + 2
		var from_rivals := 0
		for m in got3["merit"]:
			if str(m["what"]).ends_with("beaten"):
				from_rivals += int(m["n"])
		report.call(from_rivals == 5 and int(got3["merit"][0]["n"]) == 1 and want_merit == 6, "won: 1 for the war, 3 for the general beaten, 2 for the veteran")
	s3.queue_free()


# ---------------------------------------------------------------- the chronicle

func _words(report: Callable, tree: SceneTree) -> void:
	var worst := ""
	var counts: Array = []
	for seed in [271, 281, 282]:
		var seats := [{"id": "red", "name": "Dad", "kind": "ai", "ai": "quill", "portrait": "player"},
			{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"},
			{"id": "green", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"}]
		var s: Node = _war(tree, seed, "res://maps/known24.json" if seed != 271 else "res://maps/knife7.json", seats if seed != 271 else [])
		_sit(s, "red")
		var lines: Array = Chronicle.lines(s)
		counts.append(lines.size())
		var bad := ""
		if lines.size() < Chronicle.LEAST or lines.size() > Chronicle.MOST:
			bad = "%d lines" % lines.size()
		if str(lines[0]["kind"]) != "open" or int(lines[0]["round"]) != 0 or str(lines[-1]["kind"]) != "end":
			bad = "opening or ending out of place"
		var last := 0
		for l in lines:
			var t: String = str(l["text"])
			if t.contains("%") or t.contains("  ") or t.strip_edges() != t or not (t.ends_with(".") or t.ends_with("!")) or t.contains("nobody's") or t.contains("Neutral ") or t.length() < 12:
				bad = "a line unfinished: " + t
			if t.substr(0, 1) != t.substr(0, 1).to_upper():
				bad = "a line that doesn't open on a capital: " + t
			if int(l["round"]) < last:
				bad = "out of order at round %d" % int(l["round"])
			last = int(l["round"])
		if not str(lines[0]["text"]).begins_with("Dad sat down to "):
			bad = "the opening: " + str(lines[0]["text"])
		if not str(lines[-1]["text"]).contains("The war was %s's." % Chronicle.short_name(s, s.winner)):
			bad = "the ending: " + str(lines[-1]["text"])
		if bad != "" and worst == "":
			worst = "seed %d: %s" % [seed, bad]
		if seed == 281:
			for l in lines:
				print("      r%d  %s" % [int(l["round"]), str(l["text"])])
		report.call(Chronicle.lines(s) == lines, "seed %d: a war is told the same way every time it is read (%d lines)" % [seed, lines.size()])
		s.queue_free()
	report.call(worst == "", "three wars told: six to ten lines each (%s), the opening first, the ending last, every line whole%s" % [str(counts), "" if worst == "" else " — " + worst])
	## the contract's story (docs/V27_PLAN.md, 2), as the rules lane's session will keep it: the same words
	var s2: Node = _war(tree, 283, "res://maps/known24.json", [{"id": "red", "name": "You", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Viceroy Ysolde", "kind": "ai", "ai": "ysolde", "portrait": "ysolde"}, {"id": "green", "name": "Admiral Imre", "kind": "ai", "ai": "imre", "portrait": "imre"}])
	var lands: PackedStringArray = s2.map.territory_ids()
	var region: String = str(s2.map.region_bonus.keys()[0])
	var story := [
		[{"kind": "walkin", "by": "red", "from": "blue", "land": lands[0]}, {"kind": "upset", "by": "red", "from": "green", "land": lands[1], "n": 3}],
		[{"kind": "capital", "by": "blue", "from": "red", "land": lands[2]}, {"kind": "region", "by": "green", "region": region, "n": 4}, {"kind": "lead", "by": "green", "from": "red"}],
		[{"kind": "took", "by": "red", "from": "blue", "land": lands[2]}, {"kind": "held", "by": "red", "from": "green", "land": lands[3], "n": 5}, {"kind": "lead", "by": "red", "from": "green"}],
		[{"kind": "out", "by": "red", "from": "blue", "land": lands[4]}],
	]
	var rounds: Array = [{"round": 0, "own": {}, "story": [], "world": null, "events": []}]
	for i in story.size():
		rounds.append({"round": i + 1, "own": {}, "story": story[i], "world": null, "events": []})
	rounds.append({"round": 5, "own": {}, "story": [], "world": null, "events": []})
	s2.winner = "red"
	var told: Array = Chronicle.lines(s2, {"ok": false, "rounds": rounds})
	var text: String = "\n".join(PackedStringArray(told.map(func(l): return str(l["text"]))))
	for l in told:
		print("      r%d  %s" % [int(l["round"]), str(l["text"])])
	report.call(text.contains("You sat down to the Known World against Viceroy Ysolde and Admiral Imre.") and text.contains("walked") and text.contains(s2.hex_name(lands[0])),
		"the session's own story is told: the opening, and the walk-in by its land")
	report.call(text.contains("your capital, fell to Ysolde") or text.contains("your court fled"), "a capital's fall, in the second person for a seat called You")
	report.call(text.contains("You took %s back." % s2.hex_name(lands[2])) or text.contains("You came back for %s, and got it." % s2.hex_name(lands[2])), "the capital taken back is told as that, not as one more land")
	report.call(text.contains("This was the round it swung: you went past Imre and were never caught."), "the last change of the lead is the round it swung")
	report.call(text.contains("You took the last of Ysolde's lands. One commander fewer at the table.") and text.contains("You threw three men at %s against the odds, and took it." % s2.hex_name(lands[1])),
		"who broke whom, and a battle against the odds with only the contract's keys to go on")
	report.call(not text.contains("You was") and not text.contains("You's") and not text.contains("you's") and text.contains("The war was yours."), "and never 'You was', nor \"You's\"")
	s2.queue_free()
	## no story and no replay: what the session has today
	var s3: Node = _war(tree, 284)
	_sit(s3, "red")
	s3.setup_dict = {} ## (a war that can't be replayed)
	Career._annals_key = ""
	var an3: Dictionary = Career.annals(s3)
	var told3: Array = Chronicle.lines(s3, an3)
	report.call(not bool(an3["ok"]) and told3.size() >= 3 and Chronicle.can_show(an3) and str(an3["rounds"][1]["told"]) == "session",
		"a war that can't be replayed is told from the session's own story (%d lines), and played back from its lands alone" % told3.size())
	for h in s3.history:
		(h as Dictionary).erase("own")
		(h as Dictionary).erase("story")
	Career._annals_key = ""
	var an4: Dictionary = Career.annals(s3)
	var thin: Array = Chronicle.lines(s3, an4)
	report.call(thin.size() >= 2 and str(thin[0]["kind"]) == "open" and str(thin[-1]["kind"]) == "end" and not Chronicle.can_show(an4),
		"with no story and no lands kept (a v2.6 session), still its opening and its ending (%d lines), and no film is offered" % thin.size())
	var an1: Dictionary = Career.annals(_keep(s3, tree))
	report.call(Chronicle.can_show(an1), "a war read back has a film to show")
	s3.queue_free()


var _kept: Node


func _keep(old: Node, tree: SceneTree) -> Node:
	if _kept != null:
		_kept.queue_free()
	_kept = _war(tree, 285)
	return _kept


# ---------------------------------------------------------------- the claim: a Capital war, Secret orders (v2.7)

const FOUR := [{"id": "red", "name": "Dad", "kind": "ai", "ai": "varek", "portrait": "player"},
	{"id": "blue", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"},
	{"id": "green", "name": "Commodore Hask", "kind": "ai", "ai": "hask", "portrait": "hask"},
	{"id": "gold", "name": "Governor Quill", "kind": "ai", "ai": "quill", "portrait": "quill"}]


func _kinds_told(lines: Array) -> Dictionary:
	var k := {}
	for l in lines:
		k[str(l["kind"])] = int(k.get(str(l["kind"]), 0)) + 1
	return k


func _story_has(s: Node, kind: String) -> bool:
	for st in s.stories():
		for f in st:
			if str(f.get("kind", "")) == kind:
				return true
	return false


func _claims(report: Callable, tree: SceneTree) -> void:
	## both new ways are won by a claim held through a round: the ending says so in a sentence, the chronicle tells
	## the claim made and the claim broken, a crown changing hands is told as staying where it stood, and a Capital
	## war's crowns are counted right in the record (its founder taking his own back is no capital taken)
	var crowns_seen := {} ## "claim" | "count" -> the sentence
	var told_claim := false
	var told_broken := false
	var stories_broken := false
	var fled := false
	var counted_right := true
	var bad: Array = []
	for seed in range(70, 82):
		var s: Node = _war(tree, seed, "res://maps/known24.json", FOUR.duplicate(true), "capitals", "standard")
		var o: Dictionary = s.outcome()
		var said: String = Chronicle.how_said(s)
		var lines: Array = Chronicle.lines(s)
		var k: Dictionary = _kinds_told(lines)
		if str(o.get("how", "")) == "capitals":
			var d: Dictionary = o["detail"]
			var key: String = "count" if bool(d.get("count", false)) else "claim"
			if not crowns_seen.has(key):
				crowns_seen[key] = said
			var named: bool = said.begins_with(Chronicle.short_name(s, s.winner))
			var right: bool = said.contains("crown") and named
			if key == "claim" and int(d.get("since", 0)) < int(d.get("round", 0)):
				right = right and said.contains("round %d" % int(d["since"])) and said.contains("round %d" % int(d["round"])) and said.contains("claim stood")
			if key == "count":
				right = right and said.contains("last round ended")
			if not right:
				bad.append(said)
			if key == "claim" and int(d.get("since", 0)) < int(d.get("round", 0)) and not k.has("claim"):
				bad.append("the winning claim untold in seed %d" % seed)
		if _story_has(s, "claim"):
			told_claim = told_claim or k.has("claim")
		if _story_has(s, "claim_broken"):
			stories_broken = true
			told_broken = told_broken or k.has("claim_broken")
		for l in lines:
			if str(l["text"]).contains("court fled"):
				fled = true
		## the record: a crown its own founder took back is neither a capital lost then taken by him, nor counted twice
		for seat in s.seats:
			var pid: String = str(seat["id"])
			var f: Dictionary = Career.war_facts(s, pid)
			var took_others := 0
			for st in s.stories():
				for fx in st:
					if str(fx.get("kind", "")) == "capital" and str(fx.get("by", "")) == pid and str(fx.get("crown", "")) != pid:
						took_others += 1
			if int(f["capitals_taken"]) != took_others:
				counted_right = false
		s.queue_free()
	report.call(crowns_seen.has("claim") and bad.is_empty(), "a Capital war won by a claim says so in a sentence: '%s'%s" % [str(crowns_seen.get("claim", "(none in 12 wars)")), "" if bad.is_empty() else " - wrong: " + str(bad)])
	report.call(told_claim and (told_broken or not stories_broken), "and the chronicle tells the claim made%s" % (" and the claim broken" if stories_broken else " (no claim broken in these wars)"))
	report.call(not fled, "a Capital war's crown stays where it stood: no court flees in its chronicle")
	report.call(counted_right, "a Capital war's crowns counted in the record from the story: a founder's own taken back is no capital taken")
	## Secret orders
	var orders_said := ""
	var opened := true
	var order_told := false
	var bad2: Array = []
	for seed in range(90, 102):
		var s2: Node = _war(tree, seed, "res://maps/known24.json", FOUR.duplicate(true), "orders", "standard")
		var o2: Dictionary = s2.outcome()
		var said2: String = Chronicle.how_said(s2)
		for seat in s2.seats:
			var pid2: String = str(seat["id"])
			if (s2.orders_of(pid2) as Dictionary).is_empty() and bool(s2.world.players[pid2].alive):
				opened = false
		if str(o2.get("how", "")) == "orders":
			if orders_said == "":
				orders_said = said2
			if not said2.contains("sealed orders, carried out:") or said2.contains("%") or said2.contains("your choosing"):
				bad2.append(said2)
			var k2: Dictionary = _kinds_told(Chronicle.lines(s2))
			order_told = order_told or k2.has("claim")
		elif str(o2.get("how", "")) == "points" and not said2.begins_with("No sealed orders stood"):
			bad2.append(said2)
		s2.queue_free()
	report.call(orders_said != "" and bad2.is_empty(), "a Secret orders war won by its order says what was done: '%s'%s" % [orders_said if orders_said != "" else "(none in 12 wars)", "" if bad2.is_empty() else " - wrong: " + str(bad2)])
	report.call(opened, "every commander's sealed order is opened when the war is over")
	report.call(order_told, "and the chronicle tells the order done and opened for all to read")
	## the three older ways, in the sentence's own words
	var plain := {}
	for seed in range(40, 52):
		var s3: Node = _war(tree, seed, "res://maps/knife7.json", [FOUR[1], FOUR[2], FOUR[3]].duplicate(true), "", "standard")
		var how3: String = str(s3.outcome().get("how", ""))
		var said3: String = Chronicle.how_said(s3)
		if not plain.has(how3):
			plain[how3] = said3
		if not said3.begins_with(Chronicle.short_name(s3, s3.winner)) or said3.contains("80%"):
			plain["wrong"] = said3
		s3.queue_free()
	report.call(not plain.has("wrong") and plain.size() >= 2, "and the older ways each in a sentence that names the winner: %s" % str(plain))
