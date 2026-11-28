## v2.8 the Marshal's Road, the tour lane's second round (docs/v28/tour.md).
## Slice 1 (Alex: "if the player chooses the tutorial, have that count as progress towards The Marshall's Road so
## they don't have to repeat the same map they just beat"): the tutorial is First Command's ground and rival, so a
## tutorial won counts as First Command, scored by the posting's own terms; a tutorial lost counts nothing; a
## tutorial won before tonight is found in the career's log and credited, once, as bronze.
## Slice 2: the Far Postings, the Road's second leg: its shape, its fixed starts, when its seals break (five of the
## Road won, then two at a time), the two new conditions (patient, spared), its progress kept apart from the Road's
## (the baton and the record's count stay the first ten), and each of its wars played to its end headless.
## No rule changes: a posting is a config, and the engine never reads `config["tour"]`.
extends RefCounted

const Tour := preload("res://game/tour/tour.gd")
const Session := preload("res://game/core/session.gd")
const Career := preload("res://game/core/career.gd")
const Tutorial := preload("res://game/core/tutorial.gd")
const Types := preload("res://engine/types.gd")
const Ai := preload("res://engine/ai.gd")

const FIRST := "first_command"


func run(report: Callable, tree: SceneTree) -> void:
	var keep_path: String = Tour.PATH
	var keep_career: String = Career.PATH
	Tour.PATH = "user://test_v28t_tour_%d.json" % OS.get_process_id()
	Career.PATH = "user://test_v28t_career_%d.json" % OS.get_process_id()
	_wipe()
	_tutorial_counts(report, tree)
	_credit(report)
	_leg2_shape(report)
	_leg2_unlocking(report)
	_leg2_conditions(report, tree)
	_leg2_progress(report, tree)
	_leg2_wars(report, tree)
	_wipe()
	Tour.PATH = keep_path
	Career.PATH = keep_career


func _wipe() -> void:
	for f in [Tour.PATH, Tour.PATH + ".part", Career.PATH, Career.PATH + ".part"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))


func _tutorial_war(tree: SceneTree) -> Node:
	## the tutorial as the title starts it, to its end, an AI in the player's seat (the staged rounds play as written)
	var cfg: Dictionary = Tutorial.config("Trial")
	cfg["seats"][0]["kind"] = "ai"
	cfg["seats"][0]["ai"] = "veteran"
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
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
	return s


func _as(s: Node, won: bool, walkins: int, took_capital: bool) -> void:
	s.winner = "red" if won else "blue"
	s.stats["red"]["walkins"] = walkins
	s.capital_log = [{"round": 2, "pid": "blue", "by": "red", "land": "mill"}] if took_capital else []


# ------------------------------------------------------------------ the tutorial won is First Command won

func _tutorial_counts(report: Callable, tree: SceneTree) -> void:
	_wipe()
	var cfg: Dictionary = Tutorial.config("Trial")
	report.call(Tour.posting_of(cfg) == FIRST and Tour.tutorial(cfg), "the tutorial's war counts as First Command on the Road")
	report.call(Tour.brief(cfg).is_empty(), "but its own screens aren't a posting's: the tutorial teaches, and the posting's card stays out of it")
	var plain: Dictionary = Tour.config_for(FIRST, "Trial")
	plain.erase("tour")
	report.call(Tour.posting_of(plain) == "", "an ordinary war on the same map counts as nothing")
	var other: Dictionary = cfg.duplicate(true)
	other["map"] = "res://maps/ring26.json"
	report.call(Tour.posting_of(other) == "", "nor does a tutorial on another map (an old save dealt at random): it isn't the ground the posting asks")
	report.call(Tour.posting_of(Tour.config_for("duel", "Trial")) == "duel", "a posting's war counts as itself")

	var s: Node = _tutorial_war(tree)
	report.call(s.phase == Session.Phase.GAME_OVER and Tour.rounds_played(s) >= 1, "the tutorial plays to its end headless (%d rounds)" % Tour.rounds_played(s))
	## lost: nothing moves
	s.war_id = "v28t-tutorial-lost"
	_as(s, false, 1, false)
	var r: Dictionary = Tour.war_ended(s)
	report.call(r.is_empty() and not FileAccess.file_exists(Tour.PATH) and str(Tour.progress()[FIRST]["medal"]) == "" and int(Tour.progress()[FIRST]["tries"]) == 0,
		"a tutorial lost counts nothing on the Road: no medal, no try, nothing written")
	## won as the tutorial is taught: the walk-in on Ridge and Oren's capital
	s.war_id = "v28t-tutorial-won"
	_as(s, true, 1, true)
	r = Tour.war_ended(s)
	var prog: Dictionary = Tour.progress()
	report.call(str(r.get("posting", "")) == FIRST and str(r.get("medal", "")) == "gold" and bool(r.get("tutorial", false)) and bool(r.get("won", false)) and bool(r.get("counted", false)),
		"the tutorial won as it teaches (a walk-in, Oren's capital): First Command's gold, by the posting's own terms (%s)" % str(r))
	var met: Array = (r.get("terms", []) as Array).filter(func(t): return bool(t["met"]))
	report.call(met.size() == 3, "and the ending can tick off what each medal asked (%d of 3)" % met.size())
	report.call(str(prog[FIRST]["medal"]) == "gold" and bool(prog[FIRST]["tutorial"]) and int(prog[FIRST]["tries"]) == 1 and int(prog[FIRST]["wins"]) == 1,
		"the Road keeps it, marked as the tutorial's (%s)" % str(prog[FIRST]))
	report.call(Tour.is_open(prog, "open_door") and Tour.is_open(prog, "company_ledger") and Tour.next_id(prog) == "open_door" and r.get("opened", []) == ["company_ledger"] and str(r.get("next", "")) == "open_door",
		"the Road opens past it: the next two postings open, The Open Door next")
	report.call(Tour.fresh().get("tutorial", false) == true and str(Tour.fresh().get("medal", "")) == "gold", "the Road has it to show when it's next opened")
	Tour.seen()
	## a plainer tutorial won: silver (Oren's capital, no walk-in) and bronze
	_wipe()
	s.war_id = "v28t-tutorial-silver"
	_as(s, true, 0, true)
	report.call(str(Tour.war_ended(s).get("medal", "")) == "silver", "a tutorial won with Oren's capital and no walk-in is silver")
	_wipe()
	s.war_id = "v28t-tutorial-bronze"
	_as(s, true, 0, false)
	report.call(str(Tour.war_ended(s).get("medal", "")) == "bronze", "a tutorial won and no more is bronze")
	## the posting's own war at the medal or above takes the record over; the tutorial never lowers or rewrites it
	var rounds_t: int = Tour.rounds_played(s)
	var war: Node = _posting_war(tree, 2810)
	war.war_id = "v28t-posting-1"
	_as(war, true, 1, true)
	var wr: Dictionary = Tour.war_ended(war)
	prog = Tour.progress()
	report.call(str(wr["medal"]) == "gold" and str(wr["was"]) == "bronze" and not bool(prog[FIRST]["tutorial"]) and not wr.has("tutorial"),
		"First Command fought as a posting, gold over the tutorial's bronze: the record is the posting's own now")
	s.war_id = "v28t-tutorial-after"
	_as(s, true, 1, true)
	var again: Dictionary = Tour.war_ended(s)
	prog = Tour.progress()
	report.call(str(again["medal"]) == "gold" and str(again["was"]) == "gold" and not bool(prog[FIRST]["tutorial"]) and int(prog[FIRST]["rounds"]) == Tour.rounds_played(war),
		"a tutorial won after it leaves the posting's own record as it was (%d rounds, not the tutorial's %d)" % [int(prog[FIRST]["rounds"]), rounds_t])
	s.war_id = "v28t-tutorial-worse"
	_as(s, true, 0, false)
	report.call(str(Tour.war_ended(s)["best"]) == "gold" and str(Tour.progress()[FIRST]["medal"]) == "gold", "and a plainer tutorial never lowers the medal")
	## the tutorial's bronze, then the posting's own war at bronze: the record becomes the posting's
	_wipe()
	s.war_id = "v28t-tutorial-b2"
	_as(s, true, 0, false)
	Tour.war_ended(s)
	war.war_id = "v28t-posting-b2"
	_as(war, true, 0, false)
	Tour.war_ended(war)
	prog = Tour.progress()
	report.call(str(prog[FIRST]["medal"]) == "bronze" and not bool(prog[FIRST]["tutorial"]) and int(prog[FIRST]["rounds"]) == Tour.rounds_played(war),
		"the posting fought at the medal the tutorial gave: its own war is the record")
	## a probe's or test's tutorial with the save slot aside writes nothing
	var path_was: String = Tour.PATH
	Tour.PATH = Tour.DEFAULT_PATH
	var slot: String = Session.SAVE_PATH
	Session.SAVE_PATH = "user://v28t_not_the_slot.json"
	s.war_id = "v28t-tutorial-fenced"
	_as(s, true, 1, true)
	var fenced: Dictionary = Tour.war_ended(s)
	Session.SAVE_PATH = slot
	Tour.PATH = path_was
	report.call(str(fenced.get("medal", "")) == "gold" and not bool(fenced.get("counted", true)) and not fenced.has("unsaved"), "with the save slot aside it says what it would earn, and writes nothing")
	war.free()
	s.free()
	_wipe()


func _posting_war(tree: SceneTree, seed_n: int) -> Node:
	var cfg: Dictionary = Tour.config_for(FIRST, "Trial")
	cfg["seed"] = seed_n
	cfg["seats"][0]["kind"] = "ai"
	cfg["seats"][0]["ai"] = "veteran"
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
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


# ------------------------------------------------------------------ a tutorial won before tonight

func _career(entries: Array) -> void:
	var c: Dictionary = Career.read()
	c["log"] = entries
	var f := FileAccess.open(Career.PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(c))
	f.close()


func _credit(report: Callable) -> void:
	_wipe()
	_career([{"id": "w1", "map": "knife7", "tutorial": true, "won": false, "rounds": 5},
		{"id": "w2", "map": "ring26", "tutorial": false, "won": true, "rounds": 9},
		{"id": "w3", "map": "knife7", "tutorial": true, "won": true, "rounds": 5}])
	var r: Dictionary = Tour.credit_tutorial()
	var prog: Dictionary = Tour.progress()
	report.call(str(r.get("medal", "")) == "bronze" and bool(r.get("tutorial", false)) and str(r.get("posting", "")) == FIRST and str(prog[FIRST]["medal"]) == "bronze" and bool(prog[FIRST]["tutorial"]) and int(prog[FIRST]["rounds"]) == 5,
		"a tutorial won before tonight, in the career's log: First Command's bronze when the Road next opens (%s)" % str(prog[FIRST]))
	report.call(Tour.is_open(prog, "company_ledger") and r.get("opened", []) == ["company_ledger"] and str(Tour.fresh().get("medal", "")) == "bronze",
		"the Road opens past it, and shows it as it would a war's")
	report.call(Tour.credit_tutorial().is_empty() and int(Tour.progress()[FIRST]["tries"]) == 1, "credited once: opening the Road again counts nothing twice")
	## nothing to credit
	_wipe()
	_career([{"id": "w1", "map": "knife7", "tutorial": true, "won": false, "rounds": 5}, {"id": "w4", "map": "ring26", "tutorial": true, "won": true, "rounds": 5}])
	report.call(Tour.credit_tutorial().is_empty() and str(Tour.progress()[FIRST]["medal"]) == "", "a tutorial lost, or won on other ground, credits nothing")
	## First Command already won: the medal held stands
	_wipe()
	var f := FileAccess.open(Tour.PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify({"postings": {FIRST: {"medal": "silver", "rounds": 8, "tries": 2, "wins": 1}}}))
	f.close()
	_career([{"id": "w3", "map": "knife7", "tutorial": true, "won": true, "rounds": 5}])
	report.call(Tour.credit_tutorial().is_empty() and str(Tour.progress()[FIRST]["medal"]) == "silver" and int(Tour.progress()[FIRST]["tries"]) == 2 and not bool(Tour.progress()[FIRST]["tutorial"]),
		"First Command already won: the medal held stands, untouched")
	## a probe or test (the save slot aside, the Road's own file) credits nothing
	_wipe()
	_career([{"id": "w3", "map": "knife7", "tutorial": true, "won": true, "rounds": 5}])
	var path_was: String = Tour.PATH
	Tour.PATH = Tour.DEFAULT_PATH
	var slot: String = Session.SAVE_PATH
	Session.SAVE_PATH = "user://v28t_not_the_slot.json"
	var fenced: Dictionary = Tour.credit_tutorial()
	Session.SAVE_PATH = slot
	Tour.PATH = path_was
	report.call(fenced.is_empty() and not FileAccess.file_exists(Tour.PATH), "with the save slot aside nothing is credited or written")
	_wipe()


# ------------------------------------------------------------------ slice 2: the Far Postings

const KINDS := ["win", "alive", "early", "by_round", "walkins", "unwalked", "land", "lands", "region", "regions",
	"rival_regions", "capitals", "capital_safe", "kept", "out", "order", "how", "region_from", "patient", "spared", "spread", "land_from"]


func _leg2_shape(report: Callable) -> void:
	var wrong: Array = []
	var ids := {}
	for p in Tour.POSTINGS:
		ids[str(p["id"])] = true
	for p in Tour.LEG2:
		var id: String = str(p["id"])
		if ids.has(id):
			wrong.append(id + " twice")
		ids[id] = true
		for key in ["name", "place", "map", "brief", "task", "icon"]:
			if str(p.get(key, "")).strip_edges() == "":
				wrong.append("%s has no %s" % [id, key])
		if not ResourceLoader.exists("res://assets/icons/%s.png" % str(p["icon"])):
			wrong.append("%s: no icon %s" % [id, p["icon"]])
		for a in p["rivals"]:
			if not Ai.COMMANDERS.has(str(a)):
				wrong.append("%s: no commander %s" % [id, a])
		var sentences: int = str(p["brief"]).count(". ") + 1
		if sentences < 2 or sentences > 3 or str(p["brief"]).length() > 230 or not str(p["brief"]).ends_with("."):
			wrong.append("%s: its briefing is %d sentences, %d characters" % [id, sentences, str(p["brief"]).length()])
		var terms: Array = p["terms"]
		if terms.size() != 3 or str(terms[0]["medal"]) != "bronze" or str(terms[1]["medal"]) != "silver" or str(terms[2]["medal"]) != "gold":
			wrong.append("%s: its medals aren't bronze, silver, gold" % id)
		if not FileAccess.file_exists(str(p["map"])):
			continue
		var m: Types.MapDef = Types.MapDef.from_file(str(p["map"]))
		for t in terms:
			for c in t["all"]:
				if not KINDS.has(str(c[0])):
					wrong.append("%s: no such condition %s" % [id, c[0]])
				if str(c[0]) in ["land", "kept", "land_from"] and m.get_territory(str(c[1])) == null:
					wrong.append("%s: no land %s" % [id, c[1]])
				if str(c[0]) in ["region", "region_from"] and not m.region_bonus.has(str(c[1])):
					wrong.append("%s: no region %s" % [id, c[1]])
				if str(c[0]) == "spared" and not (p["rivals"] as Array).has(str(c[1])):
					wrong.append("%s: %s isn't in this war" % [id, c[1]])
		var cfg: Dictionary = Tour.config_for(id, "Dad", "player")
		if str((cfg.get("tour", {}) as Dictionary).get("posting", "")) != id or (cfg["seats"] as Array).size() != (p["rivals"] as Array).size() + 1 or str(cfg["seats"][0]["id"]) != "red":
			wrong.append("%s: its war isn't its own" % id)
		if str(cfg.get("victory", "domination")) != str(p.get("victory", "domination")):
			wrong.append("%s: won by %s" % [id, cfg.get("victory")])
		if p.has("scenario"):
			wrong.append_array(_start_wrong(id, cfg, m))
	report.call(Tour.LEG2.size() >= 4 and Tour.LEG2.size() <= 5 and wrong.is_empty(),
		"the Far Postings: %d postings, each a war of its own with a briefing, a task and three medals the judge can read, every fixed start whole (%s)" % [Tour.LEG2.size(), "all right" if wrong.is_empty() else "; ".join(wrong)])
	var far: Array = Tour.leg2()
	report.call(Tour.POSTINGS.size() == 10 and far.size() >= 4 and Tour.leg_of(str(far[0]["id"])) == 2 and Tour.leg_of("baton") == 1 and Tour.leg_of("no_such") == 0,
		"the Road is still ten; the Far Postings are a leg of their own")
	report.call(Tour.number_of(str(far[0]["id"])) == "XI" and Tour.number_of(str(far[-1]["id"])) == Tour.numeral(9 + far.size()) and Tour.number_of("baton") == "X" and Tour.numeral(0) == "I",
		"numbered on from the Road: XI to %s" % Tour.number_of(str(far[-1]["id"])))
	report.call(not Tour.present({"map": "res://maps/no_such.json"}) and not Tour.present({"map": "res://maps/known24.json", "needs_rule": "no_such_rule"}) and Tour.present({"map": "res://maps/known24.json"}),
		"a posting whose map or rule isn't in the build isn't on the leg")
	## the staged round is written on the seats that stage it, as the holdings are
	var q: Dictionary = Tour.config_for("quarrel")["scenario"]
	report.call(q.has("script") and (q["script"]["1"] as Dictionary).has("blue") and (q["script"]["1"] as Dictionary).has("green") and str(q["script"]["1"]["blue"]["attacks"][0]["to"]) == "reef",
		"the Quarrel's first round is staged on the Commodore's and the Admiral's seats (%s)" % str((q.get("script", {}).get("1", {}) as Dictionary).keys()))


func _start_wrong(id: String, cfg: Dictionary, m: Types.MapDef) -> Array:
	## a fixed start holds every land of its map, once, in men at the table; each crown on its own land
	var wrong: Array = []
	var sc: Dictionary = cfg["scenario"]
	if not sc.has("start"):
		return wrong
	var lands: Dictionary = sc["start"]["lands"]
	var seat_ids: Array = (cfg["seats"] as Array).map(func(x): return str(x["id"]))
	for t in m.territory_ids():
		if not lands.has(str(t)):
			wrong.append("%s: %s held by nobody" % [id, t])
	for t in lands.keys():
		var e: Dictionary = lands[t]
		if m.get_territory(str(t)) == null:
			wrong.append("%s: no land %s" % [id, t])
		if not (seat_ids.has(str(e["owner"])) or str(e["owner"]) == "neutral"):
			wrong.append("%s: %s held by %s, who isn't at the table" % [id, t, e["owner"]])
		if int(e["armies"]) < 1 or int(e["garrison"]) < 0 or int(e["garrison"]) > 3:
			wrong.append("%s: %s holds %d and %d dug in" % [id, t, e["armies"], e["garrison"]])
	for sid in (sc["start"]["capitals"] as Dictionary).keys():
		var c: String = str(sc["start"]["capitals"][sid])
		if not lands.has(c) or str(lands[c]["owner"]) != str(sid):
			wrong.append("%s: %s's crown at %s, not his land" % [id, sid, c])
	if (sc["start"]["capitals"] as Dictionary).size() != seat_ids.size():
		wrong.append("%s: %d crowns for %d seats" % [id, (sc["start"]["capitals"] as Dictionary).size(), seat_ids.size()])
	return wrong


func _leg_prog(list: Array, medals: Dictionary) -> Dictionary:
	var out := {}
	for p in list:
		out[str(p["id"])] = {"medal": str(medals.get(str(p["id"]), "")), "rounds": 0, "tries": 0, "wins": 0, "tutorial": false}
	return out


func _leg2_unlocking(report: Callable) -> void:
	var road: Array = Tour.POSTINGS.map(func(p): return str(p["id"]))
	var far: Array = Tour.leg2().map(func(p): return str(p["id"]))
	var none2: Dictionary = _leg_prog(Tour.leg2(), {})
	var four := {}
	for i in 4:
		four[road[i]] = "bronze"
	report.call(not Tour.leg2_open(_leg_prog(Tour.POSTINGS, four)) and Tour.leg2_open_ids(_leg_prog(Tour.POSTINGS, four), none2).is_empty(),
		"four of the Road won: the Far Postings are still under seal")
	var five := four.duplicate()
	five[road[6]] = "silver" ## (any five: one passed over counts the same)
	var r5: Dictionary = _leg_prog(Tour.POSTINGS, five)
	report.call(Tour.leg2_open(r5) and Tour.leg2_open_ids(r5, none2) == [far[0], far[1]] and Tour.leg2_next(r5, none2) == far[0],
		"five won, any five: the Far Postings open, two at a time, the first inviting (%s)" % str(Tour.leg2_open_ids(r5, none2)))
	var one2: Dictionary = _leg_prog(Tour.leg2(), {far[0]: "gold"})
	report.call(Tour.leg2_open_ids(r5, one2) == far.slice(0, 3) and Tour.leg2_next(r5, one2, far[0]) == far[1], "and one won there breaks the next seal along")
	var all2 := {}
	for id in far:
		all2[id] = "bronze"
	var done2: Dictionary = _leg_prog(Tour.leg2(), all2)
	report.call(Tour.leg2_done(done2) and not Tour.leg2_done(one2) and Tour.leg2_next(r5, done2) == "" and not Tour.baton(r5),
		"every one of them won is the leg done; the baton is still the Road's own")


func _leg2_conditions(report: Callable, tree: SceneTree) -> void:
	## patient and spared, read from the war's story
	var s: Node = _posting_war_of(tree, "treaty", 2820)
	var quill: String = Tour._seat_of(s, "quill")
	var ysolde: String = Tour._seat_of(s, "ysolde")
	var kept: Array = s.history.duplicate(true)
	report.call(s.history.size() >= 4, "the Treaty's war has rounds to read (%d)" % s.history.size())
	for snap in s.history:
		(snap as Dictionary)["story"] = []
	var at := func(r: int) -> Dictionary:
		for snap in s.history:
			if int((snap as Dictionary).get("round", -1)) == r:
				return snap
		return {}
	(at.call(1) as Dictionary)["story"] = [{"kind": "took", "by": "red", "from": "neutral", "land": "firth", "n": 2}]
	report.call(Tour._holds(["patient", 3], s) and Tour._holds(["spared", "quill"], s), "a neutral land taken is no blow struck at a rival: patient, and Quill spared")
	(at.call(2) as Dictionary)["story"] = [{"kind": "walkin", "by": "red", "from": ysolde, "land": "keep", "n": 3}]
	report.call(not Tour._holds(["patient", 3], s) and Tour._holds(["patient", 2], s) and Tour._holds(["spared", "quill"], s),
		"a land walked into in round 2 breaks 'none before round 3' and keeps 'none before round 2'; Quill still spared")
	(s.history[s.history.size() - 1] as Dictionary)["story"] = [{"kind": "capital", "by": "red", "from": quill, "land": "x"}]
	report.call(not Tour._holds(["spared", "quill"], s), "a crown taken from Quill breaks the treaty")
	for snap in s.history:
		(snap as Dictionary)["story"] = [{"kind": "took", "by": quill, "from": "red", "land": "y", "n": 1}]
	report.call(Tour._holds(["spared", "quill"], s) and Tour._holds(["patient", 99], s), "what Quill takes from us breaks nothing of ours")
	## land_from and spread
	s.history = kept.duplicate(true)
	s.world.set_hex("firth", "red", 3)
	var last: int = Tour.rounds_played(s)
	for snap in s.history:
		(snap as Dictionary)["own"] = {"firth": "red"}
	report.call(Tour._holds(["land_from", "firth", 2], s) and not Tour._holds(["land_from", "firth", last + 1], s),
		"a land held every round from round n holds 'from round n'; a round never played can't be held from")
	for snap in s.history:
		if int((snap as Dictionary).get("round", 0)) == 3:
			(snap as Dictionary)["own"] = {"firth": ysolde}
	report.call(not Tour._holds(["land_from", "firth", 2], s) and (last < 4 or Tour._holds(["land_from", "firth", 4], s)),
		"lost in round 3: not held from round 2, still held from round 4")
	report.call(Tour._holds(["spread", 1], s) and not Tour._holds(["spread", 7], s), "spread counts the regions we hold a land in (known24 has six)")
	s.history = kept
	s.free()


func _posting_war_of(tree: SceneTree, id: String, seed_n: int, brain: String = "veteran") -> Node:
	var cfg: Dictionary = Tour.config_for(id, "Trial")
	cfg["seed"] = seed_n
	cfg["seats"][0]["kind"] = "ai"
	cfg["seats"][0]["ai"] = brain
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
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


func _leg2_progress(report: Callable, tree: SceneTree) -> void:
	_wipe()
	var road: Array = Tour.POSTINGS.map(func(p): return str(p["id"]))
	## four of the Road won, then a fifth: the war that breaks the Far Postings' seals says so
	var four := {}
	for i in 4:
		four[road[i]] = {"medal": "bronze", "rounds": 5, "tries": 1, "wins": 1}
	var f := FileAccess.open(Tour.PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify({"postings": four}))
	f.close()
	var s: Node = _posting_war_of(tree, "duel", 2830)
	s.war_id = "v28t-fifth"
	s.winner = "red"
	var r: Dictionary = Tour.war_ended(s)
	report.call(bool(r.get("leg2_opened", false)) and str(r.get("medal", "")) != "" and Tour.leg2_open(Tour.progress()),
		"the fifth posting of the Road won breaks the Far Postings' seals, and says so (%s)" % str(r.get("medal", "")))
	s.free()
	## a war there keeps its medal there, and the Road's count is the Road's
	var far: Array = Tour.leg2()
	var q: Node = _posting_war_of(tree, str(far[0]["id"]), 2831)
	q.war_id = "v28t-far-1"
	q.winner = "red"
	var qr: Dictionary = Tour.war_ended(q)
	var p2: Dictionary = Tour.leg2_progress()
	var p1: Dictionary = Tour.progress()
	report.call(int(qr.get("leg", 0)) == 2 and str(qr["medal"]) != "" and str(p2[str(far[0]["id"])]["medal"]) == str(qr["medal"]) and not p1.has(str(far[0]["id"])) and p1.size() == 10
		and int(Tour.medals(p1)["won"]) == 5 and (qr["opened"] as Array) == [str(far[2]["id"])] and str(qr["next"]) == str(far[1]["id"]) and not bool(qr["baton"]),
		"a war on the Far Postings keeps its medal there: the Road still counts five, the next seal there breaks (%s)" % str(qr))
	report.call(int(Tour.fresh().get("leg", 0)) == 2, "and the Road has it to show on its second sheet")
	q.free()
	## the record's count of the Road is the first ten, as before
	var rd: Dictionary = Career.road()
	report.call(int(rd.get("postings", 0)) == 10 and int(rd.get("done", 0)) == 5 and not bool(rd.get("finished", true)), "the service record still counts the Road's ten (%s)" % str(rd))
	## the leg done
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Tour.PATH))
	var kept_postings: Dictionary = data["postings"]
	for i in range(1, far.size()):
		kept_postings[str(far[i]["id"])] = {"medal": "bronze", "rounds": 5, "tries": 1, "wins": 1}
	kept_postings.erase(str(far[0]["id"]))
	data.erase("last")
	f = FileAccess.open(Tour.PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	q = _posting_war_of(tree, str(far[0]["id"]), 2832)
	q.war_id = "v28t-far-last"
	q.winner = "red"
	var last: Dictionary = Tour.war_ended(q)
	report.call(bool(last.get("leg2_done", false)) and Tour.leg2_done(Tour.leg2_progress()), "the last of them won finishes the leg, and says so (%s)" % str(last.get("medal", "")))
	q.free()
	_wipe()


func _leg2_wars(report: Callable, tree: SceneTree) -> void:
	## every posting of the leg plays to its end through the real Session, and is judged
	var wrong: Array = []
	for p in Tour.leg2():
		var id: String = str(p["id"])
		var s: Node = _posting_war_of(tree, id, 2840)
		if s.phase != Session.Phase.GAME_OVER:
			wrong.append("%s didn't end" % id)
		var j: Dictionary = Tour.judge(s)
		if str(j.get("posting", "")) != id:
			wrong.append("%s judged as %s" % [id, j.get("posting", "")])
		if id == "quarrel":
			## the staged first round: the Commodore and the Admiral strike each other, so the feud is theirs
			var hask: String = Tour._seat_of(s, "hask")
			var imre: String = Tour._seat_of(s, "imre")
			var struck := {}
			for snap in s.history:
				if int((snap as Dictionary).get("round", 0)) != 1 or typeof((snap as Dictionary).get("story")) != TYPE_ARRAY:
					continue
				for f in snap["story"]:
					if str(f.get("kind", "")) in ["took", "walkin", "held", "upset"]:
						struck["%s>%s" % [f.get("by", ""), f.get("from", "")]] = true
			if not (struck.has("%s>%s" % [hask, imre]) or struck.has("%s>%s" % [imre, hask])):
				wrong.append("quarrel: round 1's story has no blow between them (%s)" % str(struck.keys()))
		if id == "long_retreat" and Tour.rounds_played(s) > 6:
			wrong.append("long_retreat ran %d rounds" % Tour.rounds_played(s))
		s.free()
	report.call(wrong.is_empty(), "every posting of the Far Postings plays to its end and is judged as itself (%s)" % ("all right" if wrong.is_empty() else "; ".join(wrong)))
