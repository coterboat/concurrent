## v2.7 The Marshal's Road (game/tour/tour.gd): the ladder's shape, which postings stand open, what a war
## earns, the progress kept between wars, and every posting's war played to its end headless.
## No rule changes here: a posting is a config, and the engine never reads `config["tour"]`.
extends RefCounted

const Tour := preload("res://game/tour/tour.gd")
const Session := preload("res://game/core/session.gd")
const WarRecords := preload("res://game/core/war_records.gd")
const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Ai := preload("res://engine/ai.gd")
const Rules := preload("res://game/core/rules.gd")

const KINDS := ["win", "alive", "early", "by_round", "walkins", "unwalked", "land", "lands", "region", "regions",
	"rival_regions", "capitals", "capital_safe", "kept", "out", "order", "how", "region_from"]


func run(report: Callable, tree: SceneTree) -> void:
	var keep_path: String = Tour.PATH
	Tour.PATH = "user://test_v27t_tour_%d.json" % OS.get_process_id()
	_wipe()
	_ladder(report)
	_configs(report)
	_unlocking(report)
	_conditions(report, tree)
	_progress(report, tree)
	_fences(report, keep_path)
	_wars(report, tree)
	_wipe()
	Tour.PATH = keep_path


func _wipe() -> void:
	for f in [Tour.PATH, Tour.PATH + ".part"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))


# ------------------------------------------------------------------ the ladder as written

func _ladder(report: Callable) -> void:
	var ids := {}
	var wrong: Array = []
	var maps := {}
	for p in Tour.POSTINGS:
		var id: String = str(p["id"])
		if ids.has(id):
			wrong.append(id + " twice")
		ids[id] = true
		for key in ["name", "place", "map", "brief", "task", "icon"]:
			if str(p.get(key, "")).strip_edges() == "":
				wrong.append("%s has no %s" % [id, key])
		if not FileAccess.file_exists(str(p["map"])):
			wrong.append("%s: no map %s" % [id, p["map"]])
		maps[str(p["map"])] = true
		if not ResourceLoader.exists("res://assets/icons/%s.png" % str(p["icon"])):
			wrong.append("%s: no icon %s" % [id, p["icon"]])
		for a in p["rivals"]:
			if not Ai.COMMANDERS.has(str(a)):
				wrong.append("%s: no commander %s" % [id, a])
		## the briefing is two or three sentences of the advisor's, short enough for the dispatch
		var sentences: int = str(p["brief"]).count(". ") + 1
		if sentences < 2 or sentences > 3 or str(p["brief"]).length() > 230 or not str(p["brief"]).ends_with("."):
			wrong.append("%s: its briefing is %d sentences, %d characters" % [id, sentences, str(p["brief"]).length()])
		## bronze, silver, gold, in that order, each with words and conditions the judge knows
		var terms: Array = p["terms"]
		if terms.size() != 3 or str(terms[0]["medal"]) != "bronze" or str(terms[1]["medal"]) != "silver" or str(terms[2]["medal"]) != "gold":
			wrong.append("%s: its medals aren't bronze, silver, gold" % id)
		var m: Types.MapDef = Types.MapDef.from_file(str(p["map"]))
		for t in terms:
			if str(t["text"]).strip_edges() == "" or (t["all"] as Array).is_empty():
				wrong.append("%s: %s asks nothing" % [id, t["medal"]])
			for c in t["all"]:
				if not KINDS.has(str(c[0])):
					wrong.append("%s: no such condition %s" % [id, c[0]])
				if str(c[0]) in ["land", "kept"] and m.get_territory(str(c[1])) == null:
					wrong.append("%s: no land %s on %s" % [id, c[1], m.display_name])
				if str(c[0]) in ["region", "region_from"] and not m.region_bonus.has(str(c[1])):
					wrong.append("%s: no region %s on %s" % [id, c[1], m.display_name])
				if str(c[0]) == "rival_regions" and not (p["rivals"] as Array).has(str(c[1])):
					wrong.append("%s: %s isn't in this war" % [id, c[1]])
	report.call(Tour.POSTINGS.size() == 10 and wrong.is_empty(), "the Road is ten postings, each with a name, a place, a briefing, a task and three medals the judge can read (%s)" % ("all right" if wrong.is_empty() else "; ".join(wrong)))
	report.call(maps.size() == 7, "the ten postings go to all seven maps, Breckenridge and Vail among them (%d)" % maps.size())
	## it climbs: Captain Oren alone first, the three hard commanders together last
	var first: Dictionary = Tour.POSTINGS[0]
	var last: Dictionary = Tour.POSTINGS[-1]
	var hard := 0
	for r in Tour.rivals_of(last):
		if str(r["level"]) == "general":
			hard += 1
	report.call(first["rivals"] == ["oren"] and hard == 3 and (last["rivals"] as Array).size() == 3,
		"it climbs from Captain Oren alone to the three hard commanders together (%s ... %s)" % [str(first["rivals"]), str(last["rivals"])])
	report.call(Tour.numeral(0) == "I" and Tour.numeral(3) == "IV" and Tour.numeral(9) == "X", "the postings are numbered I to X")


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
	var held := {}
	for t in lands.keys():
		var e: Dictionary = lands[t]
		if m.get_territory(str(t)) == null:
			wrong.append("%s: no land %s" % [id, t])
		if not (seat_ids.has(str(e["owner"])) or str(e["owner"]) == "neutral"):
			wrong.append("%s: %s held by %s, who isn't at the table" % [id, t, e["owner"]])
		if int(e["armies"]) < 1 or int(e["garrison"]) < 0 or int(e["garrison"]) > 3:
			wrong.append("%s: %s holds %d and %d dug in" % [id, t, e["armies"], e["garrison"]])
		held[str(e["owner"])] = int(held.get(str(e["owner"]), 0)) + 1
	for sid in seat_ids:
		if int(held.get(sid, 0)) == 0:
			wrong.append("%s: %s holds no land" % [id, sid])
	for sid in (sc["start"]["capitals"] as Dictionary).keys():
		var c: String = str(sc["start"]["capitals"][sid])
		if not lands.has(c) or str(lands[c]["owner"]) != str(sid):
			wrong.append("%s: %s's crown at %s, not his land" % [id, sid, c])
	if (sc["start"]["capitals"] as Dictionary).size() != seat_ids.size():
		wrong.append("%s: %d crowns for %d seats" % [id, (sc["start"]["capitals"] as Dictionary).size(), seat_ids.size()])
	return wrong


func _configs(report: Callable) -> void:
	var wrong: Array = []
	for p in Tour.POSTINGS:
		var id: String = str(p["id"])
		var cfg: Dictionary = Tour.config_for(id, "Dad", "you_ironduke")
		var seats: Array = cfg.get("seats", [])
		if seats.is_empty() or str(seats[0]["id"]) != "red" or str(seats[0]["kind"]) != "human" or str(seats[0]["name"]) != "Dad" or str(seats[0]["portrait"]) != "you_ironduke":
			wrong.append("%s: the first seat isn't the player's" % id)
		if seats.size() != (p["rivals"] as Array).size() + 1:
			wrong.append("%s: %d seats" % [id, seats.size()])
		for i in range(1, seats.size()):
			if str(seats[i]["kind"]) != "ai" or str(seats[i]["ai"]) != str(p["rivals"][i - 1]) or str(seats[i]["name"]) != str(Ai.COMMANDERS[str(seats[i]["ai"])]["name"]):
				wrong.append("%s: seat %d isn't %s" % [id, i, p["rivals"][i - 1]])
		if str((cfg.get("tour", {}) as Dictionary).get("posting", "")) != id:
			wrong.append("%s: the war doesn't say which posting it is" % id)
		for k in Rules.values_of("standard").keys():
			if not cfg.has(k):
				wrong.append("%s: no rule %s" % [id, k])
		if cfg.has("seed"):
			wrong.append("%s: a fixed seed (every try would be the same war)" % id)
		## an ordinary posting seats no more than its map holds
		var m: Types.MapDef = Types.MapDef.from_file(str(cfg["map"]))
		if not p.has("needs") and (seats.size() < m.min_players or seats.size() > m.max_players):
			wrong.append("%s: %d seats on %s (%d to %d)" % [id, seats.size(), m.display_name, m.min_players, m.max_players])
		var needs: String = str(p.get("needs", ""))
		var held: bool = p.has("scenario") and (p["scenario"] as Dictionary).has("hold")
		## a fixed start needs "start"; another way to win needs it by name; a handicap alone needs "seam"
		if (needs in ["capitals", "orders"]) != p.has("victory") or (needs == "start") != held or (needs == "") != (not p.has("scenario") and not p.has("victory")) or not needs in ["", "start", "seam", "capitals", "orders"]:
			wrong.append("%s: what it needs (%s) went astray" % [id, needs])
		## (a war for domination may say so, once the way to win is a table rule)
		if str(cfg.get("victory", "domination")) != str(p.get("victory", "domination")):
			wrong.append("%s: won by %s" % [id, cfg.get("victory")])
		if p.has("scenario"):
			wrong.append_array(_start_wrong(id, cfg, m))
	report.call(wrong.is_empty(), "every posting is a war's config: the player in the first seat, its commanders after, the table's rules, and its own name on it (%s)" % ("all right" if wrong.is_empty() else "; ".join(wrong)))
	var hf: Dictionary = Tour.config_for("highford")["scenario"]
	var cb: Dictionary = Tour.config_for("crown_besieged")["scenario"]
	report.call(str(hf["id"]) == "highford" and str(hf["start"]["lands"]["highford"]["owner"]) == "red" and str(hf["start"]["lands"]["lowmeadow"]["owner"]) == "blue" and int(hf["start"]["lands"]["highford"]["armies"]) == 4 and int(hf["start"]["lands"]["highford"]["garrison"]) == 2
		and int(hf["start"]["lands"]["lowmeadow"]["armies"]) == 7 and hf["start"]["capitals"] == {"red": "queensholt", "blue": "kingsholt"}
		and cb["pact"] == [["blue", "green", "gold", "purple"]] and str(cb["start"]["lands"]["fenmoor"]["owner"]) == "neutral",
		"a fixed start is written in contract 1's shape: seats by their ids, the neutral as 'neutral', the pact on the right seats")
	var inc: Dictionary = Tour.scenario_of({"id": "x", "scenario": {"income": {"you": 2, "varek": -3}}}, [{"id": "red", "kind": "human"}, {"id": "blue", "kind": "ai", "ai": "varek"}])
	report.call(inc == {"id": "x", "income": {"red": 2, "blue": -3}}, "a handicap is written on the right seats (%s)" % str(inc))
	report.call(Tour.config_for("no_such_posting").is_empty() and str(Tour.config_for("first_command", "  ")["seats"][0]["name"]) == "You",
		"a posting that isn't there is no war, and a blank name is You")
	## the summit is on Breckenridge and Vail (the map lane's alpine map), fought even
	var summit: Dictionary = Tour.POSTINGS[-1]
	var cfg_x: Dictionary = Tour.config_for("baton")
	report.call(Tour.map_of(summit) == "res://maps/alps23.json" and str(cfg_x["map"]).ends_with("alps23.json") and not cfg_x.has("scenario")
		and Tour.place_of(summit) == "Breckenridge and Vail" and str(summit["place"]) == "Breckenridge and Vail",
		"the summit is fought on Breckenridge and Vail, even, and its fallback place says so too")
	var alps: Types.MapDef = Types.MapDef.from_file(Tour.map_of(summit))
	var hale := ""
	for t in alps.territories.keys():
		if str((alps.territories[t] as Types.TerritoryDef).display_name) == "Camp Hale":
			hale = str(t)
	report.call(str(summit["brief"]).contains("Camp Hale") and hale != "",
		"the summit's briefing names Camp Hale, a land on its map (%s)" % hale)
	## a posting's place is its map's own name (a renamed map renames it)
	var places_ok := true
	for q in Tour.POSTINGS:
		if Tour.place_of(q) != Types.MapDef.from_file(Tour.map_of(q)).display_name:
			places_ok = false
	report.call(places_ok and Tour.place_of({"map": "res://maps/no_such.json", "place": "Somewhere"}) == "Somewhere", "every posting's place is its map's own name, and the ladder's word where a map can't be read")


# ------------------------------------------------------------------ which seals are broken

func _prog(medals: Dictionary) -> Dictionary:
	var out := {}
	for p in Tour.POSTINGS:
		out[str(p["id"])] = {"medal": str(medals.get(str(p["id"]), "")), "rounds": 0, "tries": 0, "wins": 0}
	return out


func _unlocking(report: Callable) -> void:
	var ids: Array = []
	for p in Tour.POSTINGS:
		ids.append(str(p["id"]))
	var fresh: Dictionary = _prog({})
	report.call(Tour.open_ids(fresh) == [ids[0], ids[1]] and Tour.next_id(fresh) == ids[0],
		"a Road not yet begun has its first two postings open, the first inviting (%s)" % str(Tour.open_ids(fresh)))
	var one: Dictionary = _prog({ids[0]: "bronze"})
	report.call(Tour.open_ids(one) == [ids[0], ids[1], ids[2]] and Tour.next_id(one, ids[0]) == ids[1],
		"winning the first breaks the third's seal: two stand open ahead (%s)" % str(Tour.open_ids(one)))
	var skipped: Dictionary = _prog({ids[1]: "gold"})
	report.call(Tour.open_ids(skipped) == [ids[0], ids[1], ids[2]] and Tour.next_id(skipped, ids[1]) == ids[2] and Tour.next_id(skipped) == ids[0],
		"a posting may be passed over: with the second won and the first not, the third is open and invites, the first still waits")
	var stuck: Dictionary = _prog({ids[0]: "bronze", ids[1]: "bronze", ids[2]: "silver"})
	report.call(Tour.open_ids(stuck) == ids.slice(0, 5) and not Tour.is_open(stuck, ids[5]),
		"no more than two unwon postings are open at a time (%d open)" % Tour.open_ids(stuck).size())
	var eight := {}
	for i in 8:
		eight[ids[i]] = "bronze"
	var late: Dictionary = _prog(eight)
	report.call(Tour.is_open(late, ids[8]) and Tour.is_open(late, ids[9]) and not Tour.baton(late), "with eight won the last two are open, and the baton still waits")
	var all := {}
	for id in ids:
		all[id] = "silver"
	all[ids[4]] = "gold"
	var done: Dictionary = _prog(all)
	var m: Dictionary = Tour.medals(done)
	report.call(Tour.baton(done) and Tour.next_id(done) == "" and int(m["won"]) == 10 and int(m["gold"]) == 1 and int(m["silver"]) == 9 and int(m["bronze"]) == 0,
		"every posting won is the baton, with nothing left to invite (%s)" % str(m))
	var nine := all.duplicate()
	nine.erase(ids[3])
	report.call(not Tour.baton(_prog(nine)) and Tour.next_id(_prog(nine), ids[9]) == ids[3], "one posting passed over keeps the baton back, and the Road points to it")


# ------------------------------------------------------------------ what a war earns

func _war(tree: SceneTree, id: String, brain: String, seed_n: int, strip_tour: bool = false) -> Node:
	## a posting's war to its end, an AI in the player's seat
	var cfg: Dictionary = Tour.config_for(id, "Trial")
	cfg["seed"] = seed_n
	cfg["seats"][0]["kind"] = "ai"
	cfg["seats"][0]["ai"] = brain
	if strip_tour:
		cfg.erase("tour")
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


func _conditions(report: Callable, tree: SceneTree) -> void:
	## a real war on the Isthmus, then its ending rewritten a fact at a time: each condition reads its own fact
	var s: Node = _war(tree, "first_command", "veteran", 2700)
	report.call(s.phase == Session.Phase.GAME_OVER and s.winner != "", "the first posting's war plays to its end (%s wins)" % s.name_of(s.winner))
	var other: String = "blue"
	s.winner = other
	report.call(str(Tour.judge(s)["medal"]) == "" and not Tour._holds(["win"], s), "a war lost earns no medal, whatever else went well")
	s.winner = "red"
	s.stats["red"]["walkins"] = 0
	s.capital_log = []
	var j: Dictionary = Tour.judge(s)
	report.call(str(j["medal"]) == "bronze" and j["met"] == {"bronze": true, "silver": false, "gold": false}, "a war won and no more is bronze (%s)" % str(j["met"]))
	s.stats["red"]["walkins"] = 1
	report.call(str(Tour.judge(s)["medal"]) == "bronze", "gold's own condition without silver's is still bronze: the medals build on one another")
	s.stats["red"]["walkins"] = 0
	s.capital_log = [{"round": 3, "pid": other, "by": "red", "land": "harbor"}]
	report.call(str(Tour.judge(s)["medal"]) == "silver", "Captain Oren's capital taken on top of the win is silver")
	s.stats["red"]["walkins"] = 1
	j = Tour.judge(s)
	report.call(str(j["medal"]) == "gold" and int(j["rounds"]) == s.history.size() - 1 and str(j["posting"]) == "first_command", "and a walk-in as well is gold (%d rounds)" % int(j["rounds"]))
	## the other conditions, each against its fact
	s.stats["red"]["walkins"] = 4
	s.stats["red"]["walked"] = 1
	report.call(Tour._holds(["walkins", 4], s) and not Tour._holds(["walkins", 5], s) and not Tour._holds(["unwalked"], s) and Tour._holds(["unwalked", 1], s), "walk-ins are counted, and being walked in on is remembered (once is within 'no more than once')")
	s.stats["red"]["walked"] = 2
	report.call(not Tour._holds(["unwalked", 1], s), "...twice is not")
	s.stats["red"]["walked"] = 0
	report.call(Tour._holds(["unwalked"], s), "nobody walked in on us")
	for t in s.map.territory_ids():
		s.world.set_hex(str(t), "red", 1)
	report.call(Tour._holds(["region", "northshore"], s) and Tour._holds(["regions", 2], s) and Tour._holds(["lands", 7], s) and not Tour._holds(["lands", 8], s) and Tour._holds(["rival_regions", "oren", 0], s),
		"regions and lands are read from the map as the war ended")
	## a region kept whole from a round on: read from the round-by-round holdings
	for snap in s.history:
		(snap as Dictionary)["own"] = {"beacon": "red", "ridge": "red", "mill": "red"}
	(s.history[2] as Dictionary)["own"] = {"beacon": other, "ridge": "red", "mill": "red"}
	report.call(int((s.history[2] as Dictionary)["round"]) == 2 and not Tour._holds(["region_from", "northshore", 2], s) and Tour._holds(["region_from", "northshore", 3], s),
		"a region kept from a round on: lost in round 2, it wasn't kept from round 2, but was from round 3")
	## RV-009 F4: "from the seventh round to the end" needs a seventh round. A war won sooner, the region held all
	## through it, hasn't held it from a round it never reached
	var last: int = Tour.rounds_played(s)
	report.call(Tour._holds(["region_from", "northshore", last], s) and not Tour._holds(["region_from", "northshore", last + 1], s),
		"a region held from round %d to the end counts; from round %d, a round the war never reached, it doesn't" % [last, last + 1])
	s.world.set_hex("beacon", other, 1)
	report.call(not Tour._holds(["region_from", "northshore", 3], s), "...and not if it's lost at the end")
	s.world.set_hex("ridge", other, 1)
	s.world.set_hex("mill", other, 1)
	report.call(not Tour._holds(["region", "northshore"], s) and Tour._holds(["regions", 1], s) and not Tour._holds(["rival_regions", "oren", 0], s) and Tour._holds(["rival_regions", "oren", 1], s) and Tour._holds(["rival_regions", "nobody", 0], s),
		"a rival's regions are counted against him (and a commander who isn't in the war holds none)")
	s.capital_log = [{"round": 2, "pid": other, "by": "red", "land": "harbor"}]
	report.call(Tour._holds(["capitals", 1], s) and not Tour._holds(["capitals", 2], s) and Tour._holds(["capital_safe"], s), "a capital taken by our own hand counts, and ours never fell")
	s.capital_log.append({"round": 3, "pid": "red", "by": other, "land": "beacon"})
	report.call(not Tour._holds(["capital_safe"], s), "a capital lost is remembered even if it's won back")
	s.early = false
	report.call(not Tour._holds(["early"], s) and Tour._holds(["by_round", 5], s) and Tour._holds(["by_round", int(j["rounds"])], s) and not Tour._holds(["by_round", int(j["rounds"]) - 1], s), "a war won on the last round isn't won early; the rounds it took are counted")
	s.early = true
	s.history.pop_back()
	report.call(Tour._holds(["early"], s) == (Tour.rounds_played(s) < s.rounds_total()), "a war ended before the round limit is won early")
	## a land kept every round: read from the round-by-round holdings when the session keeps them
	s.world.set_hex("gate", "red", 1)
	for snap in s.history:
		(snap as Dictionary).erase("own")
	report.call(Tour._holds(["kept", "gate"], s), "a land ours at the end counts as kept where no round-by-round holdings are kept")
	(s.history[1] as Dictionary)["own"] = {"gate": other}
	report.call(not Tour._holds(["kept", "gate"], s), "a land that changed hands for a round wasn't kept")
	for snap in s.history:
		(snap as Dictionary)["own"] = {"gate": "red"}
	report.call(Tour._holds(["kept", "gate"], s) and Tour._holds(["alive"], s) and Tour._holds(["out", 0], s) and not Tour._holds(["order"], s),
		"and one that never did was (and a war without secret orders never carries one out)")
	## RV-009 F1: "put one of them out" means by our own hand. A rival who fell to another commander (the story's
	## "out" fact says who did it) doesn't count; one who fell to us does, once however often it's told
	(s.world.players[other] as Types.PlayerState).alive = false
	for snap in s.history:
		(snap as Dictionary)["story"] = []
	(s.history[2] as Dictionary)["story"] = [{"kind": "out", "from": other, "by": "green", "land": "harbor"}]
	report.call(not Tour._holds(["out", 1], s), "a rival put out by another commander's hand isn't ours to count")
	(s.history[2] as Dictionary)["story"] = [{"kind": "out", "from": other, "by": "red", "land": "harbor"}]
	(s.history[3] as Dictionary)["story"] = [{"kind": "out", "from": other, "by": "red", "land": "harbor"}]
	report.call(Tour._holds(["out", 1], s) and not Tour._holds(["out", 2], s), "one put out by ours is one, however often the story tells it")
	(s.history[2] as Dictionary)["story"] = [{"kind": "out", "from": "red", "by": "red", "land": "harbor"}]
	(s.history[3] as Dictionary)["story"] = []
	report.call(not Tour._holds(["out", 1], s), "and we never count ourselves")
	(s.world.players[other] as Types.PlayerState).alive = true
	for snap in s.history:
		(snap as Dictionary)["story"] = []
	## an order is judged by the session's answer, whatever the build: none, half done, done, and a count of nought
	report.call(Tour._order_done({}) == false and Tour._order_done({"done": 1, "of": 2}) == false and Tour._order_done({"done": 2, "of": 2}) == true and Tour._order_done({"done": 0, "of": 0}) == false,
		"a secret order counts only when the session says it's done (done == of, of > 0)")
	## how the war was won (the seam's outcome): on the Isthmus a war won is won on points, by the map, or by conquest
	var how: String = str(s.outcome().get("how", "")) if s.has_method("outcome") else ""
	report.call(how == "" or (Tour._holds(["how", how], s) and not Tour._holds(["how", "orders"], s)), "how a war was won is read from its outcome ('%s')" % how)
	## a war that isn't a posting
	s.config.erase("tour")
	report.call(Tour.judge(s).is_empty() and Tour.war_ended(s).is_empty() and Tour.brief(s.config).is_empty(), "an ordinary war is no posting: nothing judged, nothing kept")
	s.free()


func _progress(report: Callable, tree: SceneTree) -> void:
	_wipe()
	var ids: Array = []
	for p in Tour.POSTINGS:
		ids.append(str(p["id"]))
	var blank: Dictionary = Tour.progress()
	report.call(blank.size() == 10 and str(blank[ids[0]]["medal"]) == "" and int(blank[ids[0]]["rounds"]) == 0, "a Road not yet begun reads as ten postings without a medal")
	var s: Node = _war(tree, "first_command", "veteran", 2700)
	s.winner = "red"
	s.stats["red"]["walkins"] = 0
	s.capital_log = []
	var r: Dictionary = Tour.war_ended(s)
	var rounds: int = int(r["rounds"])
	report.call(str(r["posting"]) == ids[0] and str(r["name"]) == "First Command" and str(r["medal"]) == "bronze" and str(r["was"]) == "" and str(r["next"]) == ids[1] and r["opened"] == [ids[2]] and bool(r["won"]) and not bool(r["baton"]),
		"the first war won: bronze where there was none, the third posting's seal broken, the second next (%s)" % str(r))
	var prog: Dictionary = Tour.progress()
	report.call(str(prog[ids[0]]["medal"]) == "bronze" and int(prog[ids[0]]["rounds"]) == rounds and int(prog[ids[0]]["tries"]) == 1 and int(prog[ids[0]]["wins"]) == 1 and FileAccess.file_exists(Tour.PATH) and not FileAccess.file_exists(Tour.PATH + ".part"),
		"and it's kept: written whole, nothing left beside it (%s)" % str(prog[ids[0]]))
	report.call(bool(r.get("counted", false)) and not bool(r.get("unsaved", false)), "and the ending is told it was counted (RV-009 F2)")
	var again: Dictionary = Tour.war_ended(s)
	report.call(again == r and int(Tour.progress()[ids[0]]["tries"]) == 1, "asked again about the same war, the Road answers the same and counts nothing twice")
	report.call(Tour.fresh() == r, "the Road has the war's result to show when it's next opened")
	Tour.seen()
	report.call(Tour.fresh().is_empty() and str(Tour.progress()[ids[0]]["medal"]) == "bronze", "once shown it's put away, the medal kept")
	## a better war raises the medal; a worse one never lowers it; a lost one is a try
	s.war_id = "test-war-2"
	s.stats["red"]["walkins"] = 2
	s.capital_log = [{"round": 3, "pid": "blue", "by": "red", "land": "harbor"}]
	r = Tour.war_ended(s)
	report.call(str(r["medal"]) == "gold" and str(r["was"]) == "bronze" and str(r["best"]) == "gold" and (r["opened"] as Array).is_empty() and str(Tour.progress()[ids[0]]["medal"]) == "gold",
		"a better war raises the medal (bronze to gold), and breaks no new seal")
	s.war_id = "test-war-3"
	s.stats["red"]["walkins"] = 0
	s.capital_log = []
	r = Tour.war_ended(s)
	report.call(str(r["medal"]) == "bronze" and str(r["was"]) == "gold" and str(r["best"]) == "gold" and str(Tour.progress()[ids[0]]["medal"]) == "gold", "a plainer win afterwards leaves the gold where it is")
	s.war_id = "test-war-4"
	s.winner = "blue"
	r = Tour.war_ended(s)
	prog = Tour.progress()
	report.call(str(r["medal"]) == "" and not bool(r["won"]) and str(r["best"]) == "gold" and int(prog[ids[0]]["tries"]) == 4 and int(prog[ids[0]]["wins"]) == 3, "a war lost is a try and no more (%d tries, %d won)" % [int(prog[ids[0]]["tries"]), int(prog[ids[0]]["wins"])])
	## RV-009 F2: a Road that can't be written says so. The medal is still told, but not as counted, and the file
	## that was there stands as it was (here: a folder that isn't there, so the file can't even be opened)
	var path_was: String = Tour.PATH
	var kept_was: Dictionary = Tour.progress()
	Tour.PATH = "user://v27t_no_such_folder/tour.json"
	s.war_id = "test-war-unwritable"
	s.winner = "red"
	r = Tour.war_ended(s)
	Tour.PATH = path_was
	report.call(str(r["medal"]) != "" and not bool(r.get("counted", true)) and bool(r.get("unsaved", false)) and Tour.progress() == kept_was,
		"a Road that can't be written says so: the %s medal told, not counted, and the file as it was" % str(r["medal"]))
	s.winner = "blue"
	## a medal earned in a war lost (holding a pass): "won" says the war, "medal" the medal
	if Tour.playable(Tour.posting("highford")):
		var hold: Node = _war(tree, "highford", "veteran", 2701)
		hold.war_id = "test-war-hold"
		hold.winner = "blue"
		hold.world.set_hex("highford", "red", 3)
		for snap in hold.history:
			(snap as Dictionary)["own"] = {"highford": "red"}
		var hr: Dictionary = Tour.war_ended(hold)
		var hp: Dictionary = Tour.progress()["highford"]
		report.call(not bool(hr["won"]) and str(hr["medal"]) == "silver" and str(hp["medal"]) == "silver" and int(hp["wins"]) == 0 and int(hp["tries"]) == 1,
			"Highford lost but the pass held every round: silver, and the war not counted as won (%s, %s)" % [str(hr["won"]), str(hr["medal"])])
		hold.free()
	## the fewest rounds at the medal held
	s.war_id = "test-war-5"
	s.winner = "red"
	s.stats["red"]["walkins"] = 2
	s.capital_log = [{"round": 3, "pid": "blue", "by": "red", "land": "harbor"}]
	s.history.pop_back()
	r = Tour.war_ended(s)
	report.call(int(Tour.progress()[ids[0]]["rounds"]) == rounds - 1, "the same medal won faster keeps the faster war (%d rounds, then %d)" % [rounds, rounds - 1])
	## a file cut short is a Road not yet begun, not a crash
	var text: String = FileAccess.get_file_as_string(Tour.PATH)
	var f := FileAccess.open(Tour.PATH, FileAccess.WRITE)
	f.store_string(text.left(text.length() / 2))
	f.close()
	report.call(str(Tour.progress()[ids[0]]["medal"]) == "" and Tour.fresh().is_empty() and Tour.open_ids(Tour.progress()).size() == 2, "a progress file cut short reads as a Road not yet begun")
	f = FileAccess.open(Tour.PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify({"postings": {ids[0]: {"medal": "platinum", "rounds": "x"}, ids[1]: "gold", "nonsense": 4}, "fresh": 3, "last": "x"}))
	f.close()
	prog = Tour.progress()
	s.war_id = "test-war-6"
	r = Tour.war_ended(s)
	report.call(str(prog[ids[0]]["medal"]) == "" and str(prog[ids[1]]["medal"]) == "" and str(r["medal"]) == "gold" and str(Tour.progress()[ids[0]]["medal"]) == "gold", "and one with nonsense in it is read for what's sound, then written sound")
	## the last posting won with the other nine is the baton
	var all := {}
	for id in ids:
		all[id] = {"medal": "bronze", "rounds": 5, "tries": 1, "wins": 1}
	all.erase(ids[0])
	f = FileAccess.open(Tour.PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify({"postings": all}))
	f.close()
	s.war_id = "test-war-7"
	r = Tour.war_ended(s)
	report.call(bool(r["baton"]) and str(r["next"]) == "" and Tour.baton(Tour.progress()), "the war that wins the last unwon posting is the baton's")
	s.war_id = "test-war-8"
	report.call(not bool(Tour.war_ended(s)["baton"]), "...given once")
	var b: Dictionary = Tour.brief(s.config)
	report.call(str(b["name"]) == "First Command" and str(b["number"]) == "I" and (b["terms"] as Array).size() == 3 and str(b["task"]) != "", "the war's own screens can ask what its posting is")
	s.free()
	_wipe()


func _fences(report: Callable, players_path: String) -> void:
	## only a player's own wars move the Road on (players_path: the path before this test, the player's own, or since
	## v2.8.1 the runner's fence, user://test_tour.json)
	var test_path: String = Tour.PATH
	var slot: String = Session.SAVE_PATH
	Tour.PATH = Tour.DEFAULT_PATH
	var fenced: bool = not Tour.writes()
	Session.SAVE_PATH = WarRecords.PLAYERS_SLOT
	var players: bool = Tour.writes()
	Session.SAVE_PATH = slot
	Tour.PATH = test_path
	report.call(slot != WarRecords.PLAYERS_SLOT and fenced and players and Tour.writes() and (players_path == Tour.DEFAULT_PATH or players_path == "user://test_tour.json"),
		"the Road is written only when the save slot is the player's own (a test, a probe or a trial writes none), or to a file a test has named")


# ------------------------------------------------------------------ every posting's war, to its end

func _wars(report: Callable, tree: SceneTree) -> void:
	var waiting: Array = []
	for p in Tour.POSTINGS:
		var id: String = str(p["id"])
		if not Tour.playable(p):
			waiting.append(id)
			continue
		var t0 := Time.get_ticks_msec()
		var s: Node = _war(tree, id, "veteran", 2707)
		var j: Dictionary = Tour.judge(s)
		report.call(s.phase == Session.Phase.GAME_OVER and s.winner != "" and Tour.RANK.has(str(j.get("medal", "x"))) and int(j["rounds"]) >= 1 and int(j["rounds"]) <= s.rounds_total(),
			"%s: its war plays to an end headless (%s wins in %d rounds; a veteran in our seat earns '%s'; %.1f s)" % [str(p["name"]), s.name_of(s.winner), int(j.get("rounds", 0)), str(j.get("medal", "")), float(Time.get_ticks_msec() - t0) / 1000.0])
		## the posting's name on the config changes nothing in the war: round for round, the same world
		if not p.has("needs") and id in ["first_command", "company_ledger"]:
			var plain: Node = _war(tree, id, "veteran", 2707, true)
			report.call(plain.hashes == s.hashes and not s.hashes.is_empty(), "%s: the same war without the posting's name on it plays to the same hashes (%d rounds)" % [str(p["name"]), s.hashes.size()])
			plain.free()
		s.free()
	if not waiting.is_empty():
		report.call(not Tour.seam() or not Tour.ways(), "%d postings wait on the rules lane's seam (a fixed start %s, the ways to win %s): %s" % [waiting.size(), "in" if Tour.seam() else "not in", "in" if Tour.ways() else "not in", ", ".join(waiting)])
