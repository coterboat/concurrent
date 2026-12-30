## v2.11, the finish lane: what a finished game has to have, as facts (docs/v210/FINISHED.md).
extends RefCounted

const SettingsPanel := "res://game/ui/settings_panel.gd"
const Credits := preload("res://game/ui/credits_screen.gd")


const Session := preload("res://game/core/session.gd")
const Counsel := preload("res://game/core/counsel.gd")
const Gazette := preload("res://game/ui/war_gazette.gd")
const Chronicle := preload("res://game/ui/chronicle.gd")
const Tutorial := preload("res://game/core/tutorial.gd")
const DOM := "res://wars/20261222T045429-1797916190.json" ## round 1's players, 22 Dec: a war for points, lost 5 to 6
const CAP := "res://wars/20261222T045308-1797915774.json" ## ...a Capital war, won in round 3
const SEC := "res://wars/20261222T055656-1797919331.json" ## ...Secret orders, lost to Hask's claim in round 4
const WIDE := "res://wars/20261222T072515-1797924489.json" ## round 3's players: Secret orders, 14 lands wanted, 8 at the end
const EMPTY := "res://wars/20261222T072449-1797924510.json" ## ...First Command, lost in round 4, Docks taken as Oren marched out
const MELEE := "res://wars/20261222T084359-1797929864.json" ## ...a war for points, four commanders, third of them
const CROWNS := "res://wars/20261222T084731-1797929439.json" ## ...a Capital war, won in round 4
const CROWNS3 := "res://wars/20261223T055800-1798006354.json" ## round 8's: a Capital war won in its last round, two crowns to one each, 6 points to 17
const CROWNS9 := "res://wars/20261223T152206-1798039770.json" ## round 9's Capital war, won on a claim: Oasis, Quill's, taken from Hask in round 5
const RING9 := "res://wars/20261223T152200-1798039564.json" ## round 9's: The Ring for points, second to Quill, 10 to 16
const RING := "res://wars/20261222T095924-1797933846.json" ## round 4's: The Ring for points, third of four, Hask out in round 6
const CROWNS2 := "res://wars/20261222T095954-1797934245.json" ## ...round 4's Capital war, two crowns to one at the last round, never a claim
const RECKON := "res://wars/20261222T100246-1797934490.json" ## ...round 4's Secret orders, The Reckoning: claimed, broken by Oren, claimed again, won
const DOOR := "res://wars/20261222T123425-1797943134.json" ## ...round 4's posting II, The Open Door, lost 13 to 21 on his plans
const FIRST := "res://wars/20261222T113454-1797940261.json" ## ...round 4's First Command, won 7 to 2, Harbor taken, lost and taken again
const WIDE5 := "res://wars/20261222T131327-1797946190.json" ## ...round 5's Secret orders, nobody's carried out, lost 6 to 17
const PAIR := "res://wars/20261222T131151-1797945667.json" ## ...round 5's Capital war for two at one computer, lost to Quill, 28 dead in one border clash
const DOOR2 := "res://wars/20261222T132915-1797946169.json" ## ...round 5's Open Door, won 21 to 15, whose story quit at round 4
const CREST := "res://wars/20261222T144448-1797950750.json" ## ...round 6's Capital war, won: Crest taken from Varek in round 3, the round he took it back from Oren
const LAST6 := "res://wars/20261222T144553-1797951489.json" ## ...round 6's points war, 8 to 17 at the last
const TWO10 := "res://wars/20261230T044939-1798606267.json" ## round 10's Secret orders: Two Regions, nobody's carried out, won 22 to 20
const SECRET11 := "res://wars/20261230T084545-1798621144.json" ## round eleven: Secret orders on The Known World, won in its last round
const CROWNS11 := "res://wars/20261230T084550-1798621232.json" ## round eleven: a Capital war on The Ring
const POINTS10 := "res://wars/20261230T044621-1798606058.json" ## round ten: a war for points, whole
const TUT := "res://wars/20261222T045011-1831.json" ## ...the tutorial, won in round 4


func run(ok: Callable, tree: Object = null) -> void:
	if tree != null:
		_players(ok, tree)
		_ring(ok, tree)
	_settings(ok)
	_assets(ok)
	_road(ok)
	_credits(ok)
	_version(ok)
	_said_right(ok)


func _files(dir: String, ext: Array, out: Array) -> Array:
	for f in DirAccess.get_files_at(dir):
		if ext.has(f.get_extension()):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		_files(dir.path_join(d), ext, out)
	return out


func _settings(ok: Callable) -> void:
	## every row of the settings has a default, and something in the game reads it
	var src: String = FileAccess.get_file_as_string(SettingsPanel)
	var defaults: String = FileAccess.get_file_as_string("res://game/core/settings.gd")
	var keys: Array = []
	for pat in ["_slider\\(\"[^\"]+\", \"(\\w+)\"", "_choice\\(\"[^\"]+\", \"(\\w+)\"", "_toggle\\(\"[^\"]+\", \"(\\w+)\"", "\\[\"[^\"]+\", \"(\\w+)\""]:
		for m in RegEx.create_from_string(pat).search_all(src):
			if not keys.has(m.get_string(1)) and defaults.contains("\"%s\":" % m.get_string(1)):
				keys.append(m.get_string(1))
	var rest := ""
	for f in _files("res://game", ["gd"], []):
		if f != SettingsPanel:
			rest += FileAccess.get_file_as_string(f)
	var unread: Array = keys.filter(func(k): return rest.count("get_value(\"%s\"" % k) + rest.count("data[\"%s\"]" % k) + rest.count("Settings.data.get(\"%s\"" % k) == 0)
	ok.call(keys.size() >= 16 and unread.is_empty(), "every settings row (%d) has a default and is read by the game (unread: %s)" % [keys.size(), str(unread)])


func _assets(ok: Callable) -> void:
	## no picture, sound, film or script named in the game's code or data is missing from it
	var named := {}
	for f in _files("res://game", ["gd", "json", "tscn"], []) + _files("res://maps", ["json"], []) + _files("res://engine", ["gd"], []):
		for m in RegEx.create_from_string("res://[\\w/.\\-]+\\.\\w+").search_all(FileAccess.get_file_as_string(f)):
			named[m.get_string()] = f
	var missing: Array = named.keys().filter(func(r): return not ResourceLoader.exists(r) and not FileAccess.file_exists(r))
	ok.call(named.size() > 150 and missing.is_empty(), "every file the game names is in it (%d named, missing %s)" % [named.size(), str(missing)])


func _credits(ok: Callable) -> void:
	var t: String = Credits.licence_text()
	ok.call(t.contains("Permission is hereby granted") and t.count("SIL OPEN FONT LICENSE") >= 2, "the credits carry Godot's notice and both typefaces' licences")
	var presets: String = FileAccess.get_file_as_string("res://export_presets.cfg")
	ok.call(presets.count("include_filter=") == presets.count("assets/fonts/*.txt"), "every export preset ships the typefaces' licences")
	ok.call(FileAccess.get_file_as_string("res://game/ui/title_screen.gd").contains("main.show_credits()"), "the title opens the credits")


func _version(ok: Callable) -> void:
	var v: String = str(ProjectSettings.get_setting("application/config/version"))
	ok.call(FileAccess.get_file_as_string("res://PLAYTEST.md").contains("\n## v%s" % v), "PLAYTEST tells this version (v%s)" % v)


func _war(tree: Object, path: String, rounds: int = -1) -> Node:
	## a kept war, whole or as it stood at the orders of round `rounds` + 1
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	if rounds >= 0:
		for k in ["sheets", "maneuvers", "hashes"]:
			d[k] = (d[k] as Array).slice(0, rounds)
		d["winner"] = ""
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.load_save()
	return s


func _players(ok: Callable, tree: Object) -> void:
	var was: String = Session.SAVE_PATH
	Session.SAVE_PATH = "user://test_v211_save.json"
	var s: Node = _war(tree, DOM)
	var told: Array = Chronicle.lines(s)
	ok.call(told.any(func(l): return str(l["kind"]) == "battle" and int(l["round"]) == 4 and str(l["text"]).contains("The Gate")), "the war's biggest battle is in its chronicle, at its round")
	ok.call(not told.any(func(l): return int(l["round"]) == 1 and str(l["text"]).contains("never headed")), "nobody is called never headed at round 1")
	ok.call(not str(Gazette.edition(s)).contains("beyond doubt"), "a war won by a point was never beyond doubt")
	s.free()
	s = _war(tree, CAP)
	var ed: String = str(Gazette.edition(s))
	ok.call(not ed.contains("one quarry") and ed.contains("bore hardest on Oren"), "a commander who took two rivals' capitals had more than one quarry")
	ok.call(not str(Chronicle.lines(s)).contains("the round it swung"), "a war won by its crowns didn't swing on points")
	s.free()
	s = _war(tree, TUT)
	ok.call(str(Gazette.edition(s)).contains("Ridge and Mill, Oren"), "a capital named among the lands closes its commas")
	s.free()
	## the last round, a point behind: the advisor sends the one attack left rather than hold and lose
	s = _war(tree, DOM, 3)
	ok.call(s.is_last_round() and Counsel.behind_at_last(s), "the last round of that war, the player behind")
	var sheet = Counsel.draft(s)
	ok.call(sheet.packets.size() >= 1 and str(Counsel.explain(s, sheet)).contains("holding loses the war"), "behind at the last, the plan throws what it has, and says why (%s)" % str(Counsel.explain(s, sheet)))
	Counsel.adopt(s, sheet)
	ok.call(s.lock() == "", "and the plan's sheet seals")
	s.free()
	## a rival's claim stands: the plan strikes at it
	s = _war(tree, SEC, 3)
	var c: Dictionary = Counsel.claim_lands(s)
	sheet = Counsel.draft(s)
	ok.call(not c.is_empty() and s.name_of(str(c["by"])).contains("Hask"), "the war of Secret orders stands with Hask's claim made (%s)" % str(c))
	ok.call(Counsel.strikes(sheet, c.get("lands", [])).size() >= int(c.get("k", 1)), "the advisor's plan strikes at the claim (%s)" % str(Counsel.explain(s, sheet)))
	Counsel.adopt(s, sheet)
	ok.call(s.lock() == "", "and seals")
	s.free()
	s = _war(tree, SEC)
	ok.call(Chronicle.how_said(s).contains("one region more") and not Chronicle.how_said(s).contains("Crownlands"), "the ending names only the region he held throughout (%s)" % Chronicle.how_said(s))
	s.free()
	for rounds in [1, 2, 3, 5]:
		s = _war(tree, WIDE, rounds)
		var o: Dictionary = Counsel.own_order(s)
		sheet = Counsel.draft(s)
		var words: String = str(Counsel.explain(s, sheet))
		var hits: Array = Counsel.serving(s, sheet, o)
		print("      round %d: %s, %s" % [s.world.round, str(o), words])
		if bool(o["reach"]):
			ok.call(words.contains("your order, The Wide Realm") and (not hits.is_empty() or words.contains("builds up for the next")), "round %d: the advisor's plan serves the sealed order, or says it can't this round (%d attacks for it)" % [s.world.round, hits.size()])
		else:
			ok.call(words.contains("out of reach in the") and words.contains("plays for the points"), "round %d: the order past reach, the plan says it plays for points" % s.world.round)
		if rounds == 2:
			ok.call(not hits.is_empty(), "at round 3, 8 of 14 lands, it no longer only holds")
		if s.is_last_round():
			var last: String = str(Counsel.final_item(s, "red")["text"])
			ok.call(last.contains("The Wide Realm") and last.contains("If nobody carries an order out"), "the last round's word is about this war (%s)" % last)
			ok.call(not str(Counsel.advice(s)).contains("every round"), "and promises no troops for rounds that aren't coming")
		Counsel.adopt(s, sheet)
		ok.call(s.lock() == "", "round %d: the plan seals" % (rounds + 1))
		s.free()
	for rounds in [1, 2, 3]:
		s = _war(tree, CROWNS, rounds)
		var goal: Dictionary = Counsel.own_order(s)
		sheet = Counsel.draft(s)
		var say: String = str(Counsel.explain(s, sheet))
		print("      crowns, round %d: %s, %s" % [s.world.round, str(goal), say])
		if rounds == 3:
			var mine: Array = Counsel.own_claim_lands(s)
			ok.call(goal.is_empty() and mine.size() >= 3 and not sheet.packets.any(func(x): return mine.has(x.from_id)) and say.contains("Our claim wins the war if it stands"), "his claim made, no column leaves a crown it stands on (%s)" % str(mine))
			ok.call(mine.all(func(t): return int(sheet.placements.get(t, 0)) > 0), "and each crown takes recruits (%s)" % str(sheet.placements))
		else:
			ok.call(say.contains("the crowns (") and (not Counsel.serving(s, sheet, goal).is_empty() or say.contains("builds up for the next")), "round %d of the Capital war: the plan goes for a crown, or says it can't this round" % s.world.round)
			if rounds == 2:
				ok.call(not Counsel.serving(s, sheet, goal).is_empty(), "one crown from the war, it goes for one (%s)" % str(Counsel.serving(s, sheet, goal)))
		Counsel.adopt(s, sheet)
		ok.call(s.lock() == "", "crowns, round %d: the plan seals" % (rounds + 1))
		s.free()
	s = _war(tree, MELEE)
	var paper: String = str(Gazette.edition(s))
	ok.call(paper.contains("men came for Pass. Four of Hask") and paper.contains("sent them back") and not paper.contains("against the odds, and took it"), "a land held against the odds is not told as one taken, and the longest shot has its numbers")
	s.free()
	s = _war(tree, EMPTY)
	ok.call(int(s.stats["red"]["walkins"]) == 1 and str(load("res://game/tour/tour.gd").posting("first_command")["terms"][2]["text"]).contains("in the round he marches out"), "Docks, taken as Oren marched out of it, counts for the gold, and the gold says so")
	s.free()
	if FileAccess.file_exists(Session.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Session.SAVE_PATH))
	Session.SAVE_PATH = was
	ok.call(FileAccess.get_file_as_string("res://game/core/tutorial.gd").contains("The most points after five rounds wins"), "the tutorial says how the war is won, in its first words")


func _crowns(ok: Callable, tree: Object) -> void:
	## round four's Capital war: "the advisor had the winning rule wrong"
	var s: Node = _war(tree, CROWNS2)
	var paper: String = str(Gazette.edition(s))
	ok.call(not paper.contains("laid claim") and not paper.contains("made the claim") and paper.contains("Nobody held enough crowns to claim it"), "a war won on the count is not told as one won by a claim")
	s.free()
	var struck := {}
	for rounds in range(1, 8):
		s = _war(tree, CROWNS2, rounds)
		var sheet = Counsel.draft(s)
		var say: String = str(Counsel.explain(s, sheet))
		var held: Array = Counsel._own_crowns(s)
		print("      crowns II, round %d, ours %s: %s\n        %s" % [s.world.round, str(held), str(sheet.packets.map(func(x): return "%s>%s %d%s" % [x.from_id, x.to_id, x.strength, "" if x.surge_to == "" else " >" + x.surge_to])), say])
		struck[s.world.round] = Counsel.serving(s, sheet, Counsel.own_order(s)) if not Counsel.own_order(s).is_empty() else []
		if s.is_last_round():
			var last: String = str(Counsel.final_item(s, "red")["text"])
			ok.call(last.contains("the most crowns") and not last.contains("the points decide") and last.contains("We hold the most, 2"), "the last round's word is the rule (%s)" % last)
			ok.call(not sheet.packets.any(func(x): return held.has(x.from_id)) and held.all(func(t): return int(sheet.placements.get(t, 0)) > 0), "ahead on crowns at the last, nobody marches out of one and each takes recruits")
		Counsel.adopt(s, sheet)
		ok.call(s.lock() == "", "crowns II, round %d: the plan seals" % s.world.round)
		s.free()
	## the last sweep (22 Dec): "We hold 1, and so does Commodore Hask and Captain Oren"
	s = _war(tree, CROWNS2, 7)
	var ids: Array = s.world.players.keys()
	for pid in ids:
		s.world.players[pid].alive = true
		s.world.get_territory(s.world.players[pid].capital).owner = str(pid)
	var level: String = str(Counsel._crowns_final(s, "red", ""))
	var rivals: Array = ids.filter(func(x): return str(x) != "red").map(func(x): return s.name_of(str(x)))
	ok.call(rivals.size() > 1 and level.contains("We hold 1, and so do ") and level.contains(" and %s: take one more" % rivals[-1]), "a crown each: the others \"do\", not \"does\" (%s)" % level)
	s.free()
	ok.call(not (struck.get(6, []) as Array).is_empty(), "round 6: a crown two lands can take together is struck at (%s)" % str(struck))


func _reckoning(ok: Callable, tree: Object) -> void:
	## round four's Secret orders: "being told Quill broke my claim just after watching Oren do it"
	var s: Node = _war(tree, RECKON)
	var told: String = str(Chronicle.lines(s))
	ok.call(told.contains("At Thorn Gate, Oren broke your sealed orders") and not told.contains("Quill broke"), "the one who took the land the claim stood on broke it, not the first to take any land")
	var f: Array = (s.stories()[2] as Array).filter(func(x): return str(x["kind"]) == "claim_broken")
	var raw: Array = (s.felt()[2] as Array).filter(func(x): return str(x["kind"]) == "claim_broken")
	ok.call(f.size() == 1 and str(f[0]["by"]) == "blue" and str(f[0]["land"]) == "thorngate" and str(raw[0]["by"]) == "green", "every page reads the same fact; the rivals' grudges read the engine's, as before")
	var big: Dictionary = Gazette.great_battle(load("res://game/core/career.gd").annals(s)["rounds"])
	ok.call(int(big["a"]) + int(big["d"]) >= 23, "one commander's columns from two lands are one assault, and may be the war's greatest (%s)" % str(big))
	s.free()
	const Facts := preload("res://game/ui/objective_facts.gd")
	s = _war(tree, RECKON, 2)
	ok.call(Facts.progress_words(s, s.orders_of("red")) == "Thorn Gate, the capital we took, is lost: take it back", "the capital taken and lost again is named (\"%s\")" % Facts.progress_words(s, s.orders_of("red")))
	s.free()
	s = _war(tree, RECKON, 3)
	var sheet = Counsel.draft(s)
	var say: String = str(Counsel.explain(s, sheet))
	ok.call(say.contains("nobody marches out of Thorn Gate") and say.contains("the recruits go there first") == (int(sheet.placements.get("thorngate", 0)) > 0), "the plan says recruits go to the claim only when they do (%s)" % str(sheet.placements))
	s.free()


func _door(ok: Callable, tree: Object) -> void:
	## round four's posting: "Hold this round" while its task was the lands they march out of
	var s: Node = _war(tree, FIRST)
	var told: String = str(Chronicle.lines(s).map(func(l): return l["text"]))
	ok.call(told.contains("You took Harbor again") and not (told.contains("never caught") and told.contains("never headed")), "a land taken, lost and taken again is told to its end, and one lead once (%s)" % told)
	s.free()
	s = _war(tree, DOOR)
	var road: Dictionary = load("res://game/tour/tour.gd").posting("open_door")
	ok.call(load("res://game/tour/tour.gd")._so_far(road["terms"][1], s) == "1 of 3", "a medal not won says how near he came")
	s.free()
	var held := 0
	for rounds in range(1, 10):
		s = _war(tree, DOOR, rounds)
		var sheet = Counsel.draft(s)
		var say: String = str(Counsel.explain(s, sheet))
		var task: Dictionary = Counsel.posting_task(s)
		print("      door, round %d: %s\n        %s" % [s.world.round, str(sheet.packets.map(func(x): return "%s>%s %d" % [x.from_id, x.to_id, x.strength])), say.right(420)])
		ok.call(task.is_empty() or say.contains("the posting's task") or say.contains("for the posting"), "round %d: the plan says what it does for the posting (%s)" % [s.world.round, str(task.get("lands", []))])
		held += 1 if sheet.packets.is_empty() else 0
		if s.is_last_round():
			var gain := 0
			for x in sheet.packets:
				gain += Counsel._worth_at_last(s, x.to_id)
			for t in ["silvermarch", "goldmarch", "ivorymarch"]:
				print("        %s %d: %s" % [t, s.world.get_territory(t).held(), str(Counsel.best_throw(s, [t]))])
			ok.call(sheet.packets.size() >= 2 and gain >= -Counsel._lead_at_last(s), "the last round's plan throws all that has a chance (%d behind, %d to gain, %d attacks; he sent two)" % [-Counsel._lead_at_last(s), gain, sheet.packets.size()])
		Counsel.adopt(s, sheet)
		var err: String = s.lock()
		ok.call(err == "", "door, round %d: the plan seals %s" % [rounds + 1, err])
		s.free()
	ok.call(held <= 2, "he says hold in %d of nine rounds (it was three running, and the task never named)" % held)


func _undone(ok: Callable, tree: Object) -> void:
	## round five: "a Secret orders war ends with a story that forgets the secret orders"
	var s: Node = _war(tree, WIDE5)
	var last: String = str(Chronicle.lines(s)[-1]["text"])
	ok.call(last.contains("Nobody carried a sealed order out.") and last.contains("came nearest") and last.contains("You wanted twelve lands, and had four of twelve."), "the war's story says who was after what (%s)" % last)
	var cols: Array = Gazette.edition(s)["columns"].filter(func(c): return str(c["id"]) == "orders")
	ok.call(cols.size() == 1 and (cols[0]["body"] as Array).size() == 4, "and so does the paper (%s)" % str(cols))
	var quiet: Array = []
	for rec in load("res://game/core/career.gd").annals(s)["rounds"]:
		if int(rec["round"]) > 0:
			var t: String = Chronicle.round_said(s, rec)
			if t == "":
				quiet.append(int(rec["round"]))
			elif int(rec["round"]) == 5:
				print("      " + t)
	ok.call(quiet.is_empty(), "every round played back has words")
	s.free()


func _pair(ok: Callable, tree: Object) -> void:
	## round five, two at one computer: "the Gazette's death count leaves out the round 4 border clash"
	var s: Node = _war(tree, PAIR)
	ok.call(int(s.stats["red"]["armies_lost"]) == 34, "the men who fell on the road are in the bill (Gwen lost %d)" % int(s.stats["red"]["armies_lost"]))
	s.free()
	const Plate := preload("res://game/ui/objective_facts.gd") ## (never the plate itself: it names an autoload)
	s = _war(tree, PAIR, 3)
	ok.call(Plate.last_now(s) and Plate.last_said(s) == "The most crowns wins as this round ends.", "the last round's rule, in the last round")
	s.phase = Session.Phase.CINEMA
	ok.call(not Plate.last_now(s), "and not while the round before it is still being told")
	s.free()


func _eighth_player(ok: Callable, tree: Object) -> void:
	## round eight, a Capital war won on crowns with a third of the leader's points
	const Career := preload("res://game/core/career.gd")
	const Facts := preload("res://game/ui/objective_facts.gd")
	var Cinema: GDScript = load("res://game/ui/cinema.gd") ## (loaded: it names an autoload)
	var s: Node = _war(tree, CROWNS3)
	var f: Dictionary = Career.war_facts(s, "red")
	ok.call(int((f["longest"] as Dictionary).get("a", 0)) == 2 and str(f["longest"].get("land", "")) == "keep" and absf(float(f["longest"].get("p", 0.0)) - 0.26) < 0.01,
		"Keep, taken by two men at 26%%, is the longest odds he has won (%s)" % str(f["longest"]))
	var told: Array = Chronicle.lines(s)
	var keep: Array = told.filter(func(l): return int(l["round"]) == 1 and str(l["text"]).contains("Keep"))
	ok.call(keep.size() == 1 and str(keep[0]["text"]).contains("crown") and str(keep[0]["text"]).contains("odds"), "Keep's fall is told once, the crown and the odds together (%s)" % str(keep.map(func(l): return l["text"])))
	ok.call(Chronicle.how_said(s).contains("one each for Oren and Hask") or Chronicle.how_said(s).contains("one each for Hask and Oren"), "both who held one crown are named (%s)" % Chronicle.how_said(s))
	var ed: String = str(Gazette.edition(s))
	var hit: int = ed.find("Keep (round 2)")
	ok.call(hit >= 0 and ed.find("Keep (round 1)") >= 0 and ed.find("Keep (round 1)") < hit, "the quarrel is told in the order it happened: round 1 is no answer to round 2")
	s.free()
	s = _war(tree, CROWNS3, 5)
	ok.call(s.is_last_round() and Facts.last_leads(s, Facts.crowns(s), "red") == "You hold the most, 2.", "the last round's plate says who has the most (%s)" % Facts.last_leads(s, Facts.crowns(s), "red"))
	var said: Array = Counsel.advice(s)
	ok.call(str(said[0]["text"]).begins_with("Final round. Whoever holds the most crowns"), "the advisor's first word in it is the rule (%s)" % str(said[0]["text"]))
	ok.call(not said.any(func(x): return str(x["text"]).contains("on the final count")), "and he sells no region's points")
	ok.call(Cinema.last_round_said(false, "capitals").contains("most crowns") and not Cinema.last_round_said(true, "capitals").contains("score"), "the report's last orders name the crowns")
	ok.call(Cinema.last_round_said(false, "orders").contains("sealed order") and Cinema.last_round_said(false).contains("final score"), "a war of orders its orders, a war for points its score")
	s.free()


func _ninth_round(ok: Callable, tree: Object) -> void:
	## round nine, a war for points on The Ring
	const Career := preload("res://game/core/career.gd")
	var s: Node = _war(tree, RING9)
	var f: Dictionary = Career.war_facts(s, "red")
	ok.call(not (f["longest"] as Dictionary).is_empty() and absf(float(f["longest"].get("p", 0.0)) - 0.26) < 0.01, "a border clash won at 26%% is a battle won against the odds (%s)" % str(f["longest"]))
	ok.call(not str(Gazette.edition(s)).contains("unbroken"), "a line held in one round and lost in another is not called unbroken")
	s.free()
	s = _war(tree, RING9, 0)
	var said: Array = Counsel.explain(s, Counsel.draft(s)).map(func(l): return str(l[1]))
	ok.call(not said.any(func(x): return x.contains("certain")), "no attack on a land a rival stands beside is called certain (%s)" % str(said.filter(func(x): return x.begins_with("Attack"))))
	ok.call(said.any(func(x): return x.contains("ours, if nobody else marches on it")), "and it says what it hangs on")
	s.free()
	s = _war(tree, RING9, 7)
	said = Counsel.explain(s, Counsel.draft(s)).map(func(l): return str(l[1]))
	ok.call(s.is_last_round() and said.any(func(x): return x.contains("One throw could take first place") and x.contains("Ivorymarch") and x.contains("Salt Gate")), "the one throw that could win the last round is named, and its odds (%s)" % str(said.filter(func(x): return x.contains("last round"))))
	ok.call(not said.any(func(x): return x.contains("nothing in our reach")), "and nobody is told nothing is in reach")
	s.free()


func _crown_passed_on(ok: Callable, tree: Object) -> void:
	## round nine, the Capital war: "Governor Quill's capital falls!", three rounds after he had lost it to Hask
	const Career := preload("res://game/core/career.gd")
	const CM := preload("res://game/ui/crown_moments.gd")
	var s: Node = _war(tree, CROWNS9)
	var seen := 0
	for rec in Career.annals(s)["rounds"]:
		for e in rec["events"]:
			if str(e.get("kind", "")) == "CapitalTaken" and str(e.get("by", "")) == "red" and int(rec["round"]) == 5:
				seen += 1
				var land: String = s.hex_name(str(e["terrId"]))
				var cap: String = CM.fall_caption(s, str(e["playerId"]), "red", land, str(e.get("heldBy", "")))
				var line: String = CM.took_line(s, str(e["playerId"]), "red", land, str(e.get("heldBy", "")))
				var won: String = CM.verdict(s, "red", str(e["terrId"]), str(e["playerId"]), str(e.get("heldBy", "")))
				ok.call(cap == "Oasis falls to you!" and line.contains("from Commodore Hask") and line.contains("Quill's crown") and won == "You take Oasis, once Governor Quill's capital", "a crown taken from the man who took it is not its founder's fall (%s / %s / %s)" % [cap, line, won])
	ok.call(seen == 1, "Oasis fell to him in round 5 (%d)" % seen)
	ok.call(CM.fall_caption(s, "gold", "red", "Keep", "gold") == "Commodore Hask's capital falls!", "and its founder's own fall is still told as one")
	s.free()


func _told_to_the_end(ok: Callable, tree: Object) -> void:
	## round five's Open Door: "the ending's story quits at round 4 and disagrees with the newspaper one click away"
	var s: Node = _war(tree, DOOR2)
	var told: Array = Chronicle.lines(s)
	for l in told:
		print("      R%d %s" % [int(l["round"]), str(l["text"])])
	var late: Array = told.filter(func(l): return int(l["round"]) >= 7 and str(l["kind"]) != "end")
	ok.call(late.size() >= 3 and told.size() <= Chronicle.MOST, "a war of ten rounds is told to its end (%d of %d lines from round 7 on)" % [late.size(), told.size()])
	var swung: Array = told.filter(func(l): return str(l["kind"]) == "swung")
	var facts: Dictionary = Gazette.edition(s)["facts"]
	ok.call(swung.size() == 1 and int(swung[0]["round"]) == int(facts["turn_round"]), "and names the round the paper names (%s, %d)" % [str(swung), int(facts["turn_round"])])
	s.free()


func _crest(ok: Callable, tree: Object) -> void:
	## round six: "the Gazette and war story misreporting the capture that won the war"
	var s: Node = _war(tree, CREST)
	var told: Array = Chronicle.lines(s).map(func(l): return "R%d %s" % [int(l["round"]), str(l["text"])])
	for l in told:
		print("      " + str(l))
	var paper: String = str(Gazette.edition(s)["columns"].filter(func(c): return str(c["id"]) == "feud"))
	print("      " + paper)
	ok.call(told.any(func(l): return str(l).begins_with("R3 Crest, Varek's crown, fell to you")), "the war's story tells the capture that won it")
	ok.call(not paper.contains("twice"), "and the paper names whom each capital was taken from")
	s.free()


func _no_place_lost(ok: Callable, tree: Object) -> void:
	## round six: "following the advisor's final-round plan and dropping a place for nothing"
	var s: Node = _war(tree, LAST6, 5)
	var sheet = Counsel.draft(s)
	var say: String = str(Counsel.explain(s, sheet))
	print("      %s | %s" % [str(sheet.packets.map(func(x): return "%s>%s %d" % [x.from_id, x.to_id, x.strength])), say.right(300)])
	ok.call(not say.contains("we throw what we have") and say.contains("nothing in our reach takes first place"), "nine behind at the last, he says first place is out of reach and keeps the one there is")
	Counsel.adopt(s, sheet)
	ok.call(s.lock() == "", "and the plan seals")
	s.free()


func _tenth_round(ok: Callable, tree: Object) -> void:
	## round ten, 30 Dec: the Secret-orders player's four, and what was small beside them
	const CallOdds := preload("res://game/ui/call_odds.gd")
	const OddsSaid := preload("res://game/ui/odds_said.gd")
	const LandTip := preload("res://game/ui/land_tip.gd")
	var OrderCard: Script = load("res://game/ui/order_card.gd") ## (loaded, not preloaded: it names the Audio autoload)
	const BoardFacts := preload("res://game/core/board_facts.gd")
	const Combat := preload("res://engine/combat.gd")
	const Validate := preload("res://engine/validate.gd")
	const Income := preload("res://engine/income.gd")
	var s: Node = _war(tree, TWO10)
	var end: String = str(Chronicle.lines(s)[-1]["text"])
	print("      " + end)
	ok.call(end.contains("You wanted all of Eastshore and one region more, and had four of eight") and not end.contains("Crownlands"), "his own order is told as it was given, whatever else he held whole")
	## the melee at Sound, round 7: 10 of his and 8 of Quill's over Oren's last man
	Combat.use_rules(s.map)
	var st: Dictionary = CallOdds.storm([["a", 7], ["b", 10], ["a", 1]], 1)
	var mine: float = float(st["takes"]["b"])
	print("      he falls %.3f, mine %.3f, Quill's %.3f" % [float(st["falls"]), mine, float(st["takes"]["a"])])
	ok.call(float(st["falls"]) > 0.97 and mine > 0.6 and mine < 0.9 and absf(mine + float(st["takes"]["a"]) - float(st["falls"])) < 0.02, "with a rival storming it too, the odds to hold the land aren't the odds its defenders fall")
	ok.call(absf(float(CallOdds.storm([["a", 3], ["a", 5]], 6)["takes"]["a"]) - Combat.fronts_capture_rate([3, 5], 6)) < 0.0001, "one commander's columns are priced as they always were")
	var wide: Array = CallOdds.last_standing([10, 0, 7])
	ok.call(absf(float(wide[0]) - 0.817) < 0.01 and absf(float(wide[0]) + float(wide[2]) - 1.0) < 0.0001 and float(wide[1]) == 0.0, "two armies over a fallen land: 10 against 7 is 82%%, counted, not guessed (%s)" % str(wide))
	## the Fortune at The Strait: his 1 against both of Oren's columns
	var alone: float = 1.0 - Combat.capture_rate(2, 1, Combat.MODE_VOLLEYS)
	var both: float = 1.0 - float(CallOdds.storm([["o", 2], ["o", 5]], 1)["falls"])
	ok.call(both < alone, "a defender's odds are against every column at once (%.2f, not %.2f)" % [both, alone])
	## numbers
	ok.call(OddsSaid.pct(0.9996) == 99 and OddsSaid.pct(1.0) == 100 and OddsSaid.pct(0.0004) == 1 and OddsSaid.pct(0.0) == 0, "a hundred is only for what can't fail, and nought for what can't succeed")
	s.free()
	## his last orders: a set turned in whose card is Vale's
	s = _war(tree, TWO10, 7)
	var set_: PackedStringArray = s.best_set()
	ok.call(not set_.is_empty() and s.set_cash(set_) == "", "the last round's set turns in")
	var lands: Array = s.card_bonus_lands()
	ok.call(not lands.is_empty(), "and it brings a free soldier to a land of his (%s)" % str(lands))
	var agree := true
	for t in lands:
		var ts = s.world.get_territory(t)
		var with_: Array = Income.home_split(LandTip.with_placed(ts, s.placed_on(t) + lands.count(t)))
		agree = agree and int(with_[0]) == s.max_send(t)
	ok.call(agree, "the land's sum counts him: those who can march are the same men on both lines")
	ok.call(LandTip.new_words(1, 1) == "  (1 of them just placed, 1 from its card)" and LandTip.new_words(0, 1) == "  (1 of them from its card)" and LandTip.new_words(2, 0) == "  (2 of them just placed)" and LandTip.new_words(0, 0) == "", "and says who is new")
	var sound: Dictionary = s.expected_defense("sound")
	var ts2 = s.world.get_territory("sound")
	ok.call(int(sound["ceiling"]) == ts2.held() + Income.cap_of(s.world, s.map, "sound") + 1 and s.world.players[ts2.owner].cards.size() >= 3, "a commander with a set in hand may bring one man more than a land's limit (%s)" % str(sound))
	s.free()
	## round 2: Shoal marches on The Strait, and Oren holds Dune beside it as well
	s = _war(tree, TWO10, 1)
	var th: Dictionary = BoardFacts.threat_on(s.world, s.map, s.planner, "shoal", {"dune": true})
	var said: String = OrderCard.reach_said(s, "shoal", "strait", th)
	print("      " + said)
	ok.call(said.contains("from The Strait. Counting Dune too: up to") and not said.contains("Counting The Strait"), "the lands added to a threat are the ones not said yet")
	s.free()


func _eleventh(ok: Callable, tree: Object) -> void:
	## round eleven, 30 Dec: the lines of the battlefield and the threat's sum
	const BoardFacts := preload("res://game/core/board_facts.gd")
	const Income := preload("res://engine/income.gd")
	const Lines := preload("res://game/core/lines.gd")
	var BT: GDScript = load("res://game/ui/battle_theater.gd")
	ok.call(BT.opening_key(3, 0, 0.09, false) == "opening_bad" and BT.opening_key(2, 0, 0.87, false) == "" and BT.opening_key(2, 1, 0.17, false) == "opening_bad",
		"a bloody opening is called one, and nobody is told to fall back at 87%")
	ok.call(BT.opening_key(2, 2, 0.5, false) == "opening_even" and BT.opening_key(1, 1, 0.5, false) == "" and BT.opening_key(0, 3, 0.7, false) == "opening_good" and BT.opening_key(2, 1, 0.5, true) == "cut_off",
		"an even one, a fine one, and one with no way home are each called so")
	ok.call(not str(Lines.takes("advisor", "opening_bad")).contains("as good as they get") and str(Lines.takes("advisor", "opening_even")).contains("as good as they get"), "\"as good as they get\" is an even opening's line")
	for k in ["opening_bad", "opening_even"]:
		for i in Lines.takes("advisor", k).size():
			ok.call(Lines._voice_of("advisor", k, i) != "", "%s, take %d, has its recording" % [k, i + 1])
	ok.call(BT.call_hint(false, true) == "Your call, Commander: PRESS ON (Space) or FALL BACK to save the men." and not BT.call_hint(false, true).contains("RESERVES"), "no reserves at home, none offered (%s)" % BT.call_hint(false, true))
	ok.call(BT.call_hint(true, true) == "Your call, Commander: PRESS ON (Space), throw in the RESERVES still at home, or FALL BACK to save the men." and BT.call_hint(false, false).contains("nowhere to fall back"), "all three, and the one")
	ok.call(BT.decided_said([]) == "Decided." and BT.decided_said(["Governor Quill"]) == "Decided, unless Governor Quill calls on Fortune." and BT.decided_said(["you"]) == "Decided, unless you call on Fortune.", "a battle Fortune can still throw again says so")
	## the threat's sum, over a whole war: never more than the men who can march and one purse of recruits
	var lands := 0
	var bad: Array = []
	for n in range(1, 8):
		var s: Node = _war(tree, POINTS10, n)
		for t in s.map.ids if "ids" in s.map else s.world.territories.keys():
			var me: String = s.world.get_territory(str(t)).owner
			var th: Dictionary = BoardFacts.threat_on(s.world, s.map, me, str(t))
			if th.is_empty():
				continue
			var men := 0
			for f in th["froms"]:
				men += Income.max_send(s.world.get_territory(str(f)))
			var most: int = men + BoardFacts.purse(s.world, s.map, str(th["owner"])) + 3 * BoardFacts.card_man(s.world, s.map, str(th["owner"]))
			lands += 1
			if int(th["max"]) > most or int(th["max"]) < men:
				bad.append([n, t, th, most])
		s.free()
	## a Capital war's throne lost in round 1 and taken back in round 2: the report tells it once
	var c: Node = _war(tree, CROWNS11, 2)
	for rec in load("res://game/core/career.gd").annals(c)["rounds"]:
		if int(rec["round"]) == 2:
			c.events = rec["events"]
	var rc: Control = load("res://game/ui/recap.gd").new()
	rc.session = c
	var throne: Array = rc.lines_of_round().map(func(l): return str(l["text"])).filter(func(t): return str(t).contains("The Throne") and str(t).contains(" back"))
	rc.free()
	c.free()
	## round 5 of it: his march into Oren's crown, out of Quill's hands; and the scramble he won 2 against 4 in round 1
	var w5: Node = _war(tree, CROWNS11, 5)
	var pg: Dictionary = load("res://game/core/gazette.gd").front_page(w5)
	ok.call((pg.get("lines", ["", ""]) as Array)[1] == "You took The Throne, Captain Oren's crown, from Governor Quill.", "the paper names whose crown the Throne is (%s)" % str(pg.get("lines", [])))
	w5.free()
	w5 = _war(tree, CROWNS11)
	var facts: Dictionary = load("res://game/core/career.gd").war_facts(w5, "red")
	var lo: Dictionary = facts.get("longest", {})
	ok.call(int(lo.get("a", 0)) == 2 and int(lo.get("d", 0)) == 4 and absf(float(lo.get("p", 0.0)) - 0.13) < 0.01 and str(lo.get("land", "")) == "oakmoot", "his longest odds are the scramble's, 2 against 4 (%s)" % str(lo))
	w5.free()
	## the Secret-orders war's round 5: Oren put 2 into Lagoon and one of his marched off; its round 8: Silk, his order, taken last of all
	var Sheets: GDScript = load("res://engine/types.gd")
	var q: Node = _war(tree, SECRET11, 4)
	var raw: Array = JSON.parse_string(FileAccess.get_file_as_string(SECRET11))["sheets"][4]
	q.round_sheets = raw.map(func(d): return Sheets.Sheet.from_dict(d))
	q.pre_world = q.world.clone()
	q.events = load("res://engine/resolve.gd").resolve_round(q.world, q.map, q.round_sheets, q.match_seed)["events"]
	var lag := ""
	for e in q.events:
		if str(e.get("kind", "")) in ["Invasion", "Melee"] and str(e.get("to", "")) == "lagoon":
			lag = load("res://game/ui/recap.gd").grew_said(q, e, "blue")
	ok.call(lag.contains("put in 2, and 1 had gone by the battle"), "what a rival put in is what he put in (%s)" % lag)
	q.free()
	q = _war(tree, SECRET11)
	var Facts: GDScript = load("res://game/ui/objective_facts.gd")
	var done: String = Facts.progress_words(q, {"kind": "break", "complete": true})
	ok.call(done == "the capital is taken", "nothing is left to hold for after the last round (\"%s\")" % done)
	q.free()
	q = _war(tree, SECRET11, 5)
	ok.call(Facts.progress_words(q, {"kind": "break", "complete": true}).ends_with("hold it"), "...and before it there is")
	q.free()
	ok.call(throne.size() == 1 and str(throne[0]).contains("the crown is home"), "the Throne taken back is told once (%s)" % str(throne))
	ok.call(lands > 60 and bad.is_empty(), "%d threats over a war: each the men who can march and one purse of recruits (%s)" % [lands, str(bad.slice(0, 2))])


func _tenth_points(ok: Callable, tree: Object) -> void:
	## round ten, 30 Dec: the points player's three lines that weren't so, on the war itself
	const BoardFacts := preload("res://game/core/board_facts.gd")
	const PlanPreview := preload("res://game/ui/plan_preview.gd")
	const Counsel := preload("res://game/core/counsel.gd")
	const Types := preload("res://engine/types.gd")
	var s: Node = _war(tree, POINTS10, 5)
	var sh := Types.Sheet.new()
	sh.player_id = "red"
	sh.placements = {"strait": 3, "dune": 2}
	for x in [["dune", "shoal", 17], ["strait", "shoal", 5]]:
		var pk := Types.Packet.new()
		pk.from_id = str(x[0])
		pk.to_id = str(x[1])
		pk.strength = int(x[2])
		sh.packets.append(pk)
	var open: Array = Counsel.left_open(s, sh).filter(func(o): return str(o["land"]) == "strait")
	var whole: int = int(BoardFacts.threat_on(s.world, s.map, "red", "strait")["max"])
	ok.call(open.size() == 1 and int(open[0]["max"]) == whole and whole == 25 and (open[0]["froms"] as Array).size() == 2, "the plan's threat to The Strait is the badge's: Shoal's men and Throne's (%s, the badge %d)" % [str(open), whole])
	s.free()
	s = _war(tree, POINTS10, 4)
	var why: String = str(PlanPreview.reason(s, "dune", {"oasis": 10})[1])
	print("      " + why)
	ok.call(PlanPreview.last_land(s, "blue") and why.contains("out of the war") and not why.contains("flees"), "a commander's last land: taking it puts him out, no court flees")
	s.free()
	s = _war(tree, POINTS10, 1)
	ok.call(not PlanPreview.last_land(s, "blue") and str(PlanPreview.reason(s, str(s.world.players["blue"].capital), {"oasis": 10})[1]).contains("his court flees"), "with other lands left, it does")
	s.free()
	s = _war(tree, POINTS10)
	var told: Array = Chronicle.lines(s).filter(func(l): return int(l["round"]) == 8).map(func(l): return str(l["text"]))
	ok.call(not told.is_empty() and told.all(func(t): return not str(t).contains("men a round")), "nothing won in the last round pays men a round (%s)" % str(told))
	s.free()


func _ring(ok: Callable, tree: Object) -> void:
	## round four's points war, 22 Dec: the paper's quarrel (the reel and the map are probe v211z's)
	var was: String = Session.SAVE_PATH
	Session.SAVE_PATH = "user://test_v211_save.json"
	var s: Node = _war(tree, RING)
	var paper: String = str(Gazette.edition(s))
	var from := RegEx.create_from_string("\\(from [^)]*( and |, )[^)]*\\)").search_all(paper).map(func(m): return m.get_string())
	ok.call(not from.is_empty() and from.all(func(t): return str(t).ends_with("between them)")), "lands from several commanders are theirs between them, not each in turn %s" % str(from))
	s.free()
	_crowns(ok, tree)
	_reckoning(ok, tree)
	_door(ok, tree)
	_undone(ok, tree)
	_pair(ok, tree)
	_told_to_the_end(ok, tree)
	_eighth_player(ok, tree)
	_ninth_round(ok, tree)
	_crown_passed_on(ok, tree)
	_crest(ok, tree)
	_no_place_lost(ok, tree)
	_tenth_round(ok, tree)
	_tenth_points(ok, tree)
	_eleventh(ok, tree)
	_every_capital(ok, tree)
	if FileAccess.file_exists(Session.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Session.SAVE_PATH))
	Session.SAVE_PATH = was
	var st := [[1, [{"kind": "took", "by": "blue", "from": "red", "land": "a", "n": 3}, {"kind": "capital", "by": "blue", "from": "red", "land": "a"}]],
		[2, [{"kind": "took", "by": "blue", "from": "red", "land": "b", "n": 3}, {"kind": "capital", "by": "blue", "from": "red", "land": "b"}, {"kind": "took", "by": "blue", "from": "red", "land": "c", "n": 3}]]]
	var tally: Dictionary = Gazette.quarrel(st, ["red", "blue"])["ab"]
	ok.call(tally["capital"] == ["a", 1, "b", 2], "a quarrel remembers every capital taken (%s)" % str(tally["capital"]))


func _road(ok: Callable) -> void:
	## round two's posting, 22 Dec: the paper speaks to you, and the ending says what was done
	const Paper := preload("res://game/core/gazette.gd")
	var ctx := {"name": func(p): return "You" if str(p) == "red" else "Captain Oren", "land": func(x): return str(x).capitalize(), "region": func(x): return str(x).capitalize()}
	var a: String = Paper.copy({"kind": "capital", "by": "red", "from": "blue", "land": "quarry"}, ctx)
	var b: String = Paper.copy({"kind": "walkin", "by": "red", "from": "blue", "land": "quarry", "n": 4}, ctx)
	var c: String = Paper.copy({"kind": "capital", "by": "blue", "from": "red", "land": "ridge"}, ctx)
	ok.call(a == "You have marched into Quarry, Captain Oren's capital." and b == "Captain Oren marched out of Quarry, and you marched in with 4." and c == "Captain Oren has marched into Ridge, your capital.", "the round's paper has its verbs right for you (%s | %s | %s)" % [a, b, c])
	var bad: Array = []
	for k in Paper.HEADLINES:
		for h in Paper.HEADLINES[k]:
			var t: String = Paper._fill(str(h), {"by": "red", "from": "red", "land": "quarry", "region": "north"}, ctx)
			if RegEx.create_from_string("You (Is|Claims|Quits|Defies|Walks|Master|Has)\\b").search(t) != null:
				bad.append(t)
	ok.call(bad.is_empty(), "and so have its headlines %s" % str(bad))
	const Over := preload("res://game/tour/tour.gd")
	ok.call(Over.posting_of({"tour": {"posting": "first_command"}}) == "first_command", "a saved posting is known by its config")


func _every_capital(ok: Callable, tree: Object) -> void:
	## the last player: "I took Hask's capital, Keep, in the last round, and the story of my war never says so"
	const Odds := preload("res://game/ui/odds_said.gd")
	var s: Node = _war(tree, "res://wars/20261222T160926-1797955925.json")
	var told: Array = Chronicle.lines(s).map(func(l): return str(l["text"]))
	ok.call(told.any(func(t): return str(t).contains("Keep") and str(t).contains("Hask")) and told.any(func(t): return str(t).contains("Lagoon")) and told.any(func(t): return str(t).contains("last of Oren's lands")),
		"two capitals and a commander out in one round are all in the story (%s)" % str(told))
	var paper: Dictionary = Gazette.edition(s)
	var notes: Array = (paper["columns"] as Array).filter(func(c): return str(c["id"]) == "notices")
	ok.call(notes.size() == 1 and str(notes[0]["body"]).contains("Keep from Hask, by you (round 6)") and str(notes[0]["body"]).contains("The Strait from Quill, by Hask (round 2)"), "and the paper's notices name every capital taken (%s)" % str(notes))
	s.free()
	var off: Array = []
	for a in range(1, 40):
		for n in [2, 3, 5]:
			var o: Array = []
			for k in n:
				o.append(float((a * (k + 3)) % 17 + 1) / 100.0 * 1.25)
			var total := 0
			for x in Odds.shares(o):
				total += int(x)
			if total != 100:
				off.append([o, total])
	ok.call(off.is_empty() and Odds.shares([0.375, 0.625]) == [38, 62] and Odds.shares([1.0, 0.0]) == [100, 0], "the chances of a free-for-all add up to a hundred (%s; 37.5 and 62.5 are %s)" % [str(off), str(Odds.shares([0.375, 0.625]))])


func _said_right(ok: Callable) -> void:
	## round ten: "Reef lost men before you arrived: 7 became 1" when six had marched on Sound; "a favour" over three stars
	const Moments := preload("res://game/ui/moments.gd")
	const Types := preload("res://engine/types.gd")
	var sheets: Array = []
	for who in [["blue", [["reef", "sound", 4], ["reef", "cape", 2], ["cape", "sound", 5]]], ["red", [["reef", "sound", 9]]]]:
		var sh := Types.Sheet.new()
		sh.player_id = str(who[0])
		for x in who[1]:
			var pk := Types.Packet.new()
			pk.from_id = str(x[0])
			pk.to_id = str(x[1])
			pk.strength = int(x[2])
			sh.packets.append(pk)
		sheets.append(sh)
	ok.call(Moments.marched_out(sheets, "blue", "reef") == 6 and Moments.marched_out(sheets, "blue", "sound") == 0, "a commander's own columns out of a land are counted, and nobody else's")
	ok.call(Moments.since_orders("Oren", "Oren", "Reef", 7, 1, true, 6) == "6 marched out of Reef before you arrived: 1 stayed"
		and Moments.since_orders("Oren", "Oren", "Lagoon", 5, 1, true, 6) == "6 marched out of Lagoon before you arrived: 1 stayed"
		and Moments.since_orders("Oren", "Oren", "Reef", 9, 1, true, 5) == "5 marched out of Reef and more fell before you arrived: 9 became 1"
		and Moments.since_orders("Oren", "Oren", "Reef", 9, 4, true) == "Reef lost men before you arrived: 9 became 4", "men who marched away are not told as lost")
	ok.call(Moments.favours_owed("Captain Oren", 1) == "Fortune owes Captain Oren a favour" and Moments.favours_owed("Captain Oren", 3) == "Fortune owes Captain Oren 3 favours", "as many favours as Fortune paid")
