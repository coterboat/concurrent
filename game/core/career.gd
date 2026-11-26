## v2.7: what a war leaves behind. A war used to end in a table and "Play again", and nothing carried to
## the next. The service record is kept here: wars fought and won, a rank that climbs from ensign to marshal,
## the decorations a war can earn, and the score against each of the six commanders.
##
## Static functions, no autoload (docs/V27_PLAN.md, contract 3). Kept in `user://career.json`, and written
## **only when the save slot is the player's own** (the WarRecords rule): the tests, the probes and the export
## smoke each move the save slot aside, so none of them ever writes a career. A test points `PATH` at a file
## of its own and keeps its career there.
##
##   Career.war_ended(session) -> {"rank_before", "rank_after", "medals": [id], "first": bool, …}
##   Career.read() -> Dictionary        Career.rank() -> {"id", "name", "next", "progress", …}
##   Career.versus(ai_id) -> {"wars", "won", "lost", "last": "won" | "lost" | ""}
##
## Whose career: a war with exactly one human at the table is that human's. An all-AI war writes nothing.
## A hotseat war (two humans or more) is the table's, nobody's alone: it goes in the list of wars fought,
## and earns no merit, no decoration and no score against a commander.
extends RefCounted

const Types := preload("res://engine/types.gd")
const Resolve := preload("res://engine/resolve.gd")
const Maneuver := preload("res://engine/maneuver.gd")
const Hash := preload("res://engine/hash.gd")
const Combat := preload("res://engine/combat.gd")
const MapLib := preload("res://engine/map.gd")
const Income := preload("res://engine/income.gd")
const Ai := preload("res://engine/ai.gd")
const SessionScript := preload("res://game/core/session.gd")

const PLAYERS_SLOT := "user://savegame.json" ## Session.SAVE_PATH as the game ships
const DEFAULT_PATH := "user://career.json"
const TOUR := "res://game/tour/tour.gd" ## the Marshal's Road (contract 3b), when that lane's file is there
static var PATH := DEFAULT_PATH ## a test points this at a file of its own
static var road_stub: Variant = null ## a test's stand-in for the Road: {posting_id: {"medal": …}} (and "postings": n)

const VERSION := 1
const LOG_MOST := 80 ## wars kept in the list (the counts go on past it)
const SEEN_MOST := 300

## ---------------------------------------------------------------- merit, and the ranks it buys
## A war seen through to its end is worth 1, won or lost. Winning adds each rival commander beaten, by how
## hard he is. A decoration is worth 2 the first time. A posting's medal on the Road is worth 1, 2 or 3.
const MERIT_WAR := 1
const MERIT_LEVEL := {"recruit": 1, "veteran": 2, "general": 3}
const MERIT_MEDAL := 2
const MERIT_ROAD := {"bronze": 1, "silver": 2, "gold": 3}

const RANKS := [
	{"id": "ensign", "name": "Ensign", "merit": 0, "line": "You carry the colours, and learn to keep them."},
	{"id": "lieutenant", "name": "Lieutenant", "merit": 1, "line": "A platoon answers to you, and watches to see if you flinch."},
	{"id": "captain", "name": "Captain", "merit": 5, "line": "A company of your own. Its dead are yours too."},
	{"id": "major", "name": "Major", "merit": 12, "line": "The colonel's right hand, and the one who counts the cost."},
	{"id": "colonel", "name": "Colonel", "merit": 22, "line": "A regiment marches under your name."},
	{"id": "brigadier", "name": "Brigadier", "merit": 35, "line": "Three regiments, and the first map that is yours to mark."},
	{"id": "general", "name": "General", "merit": 50, "line": "The army is yours. So is the blame."},
	{"id": "marshal", "name": "Marshal", "merit": 70, "road": true, "line": "The baton. There is nobody left to ask."},
]

## ---------------------------------------------------------------- the decorations
## `for` is the citation read out when it is pinned on; `hint` is what the empty place in the case says.
## `ribbon`, `metal`, `shape` and `device` are how game/ui/medal.gd draws it until its picture is installed
## (assets/medals/<id>.webp). `once`: the career earns it a single time; the rest can be won again.
const MEDALS := [
	{"id": "ribbon", "name": "The Campaign Ribbon", "for": "For a first war seen through to its end.", "hint": "See a war through to its end, won or lost.",
		"ribbon": ["9c2b22", "e6dcc4", "9c2b22"], "metal": "bronze", "shape": "disc", "device": "flag", "once": true},
	{"id": "laurel", "name": "The Victor's Laurel", "for": "For a first war won.", "hint": "Win a war.",
		"ribbon": ["2f6b3c", "d9b45a", "2f6b3c"], "metal": "gold", "shape": "wreath", "device": "star", "once": true},
	{"id": "latchkey", "name": "The Latchkey", "for": "For three lands walked into in one war, each left without a man to hold it.", "hint": "Walk into three undefended lands in one war.",
		"ribbon": ["1f3558", "e6dcc4", "1f3558"], "metal": "silver", "shape": "disc", "device": "key"},
	{"id": "bolted_door", "name": "The Bolted Door", "for": "For a war won without one land lost to a walk-in.", "hint": "Win a war of five rounds or more and never leave a door open.",
		"ribbon": ["5a3b22", "d9b45a", "5a3b22"], "metal": "iron", "shape": "shield", "device": "bar"},
	{"id": "forlorn_hope", "name": "The Forlorn Hope", "for": "For a battle won at worse than one chance in four.", "hint": "Win a battle the odds gave you less than one chance in four of.",
		"ribbon": ["9c2b22", "16161a", "9c2b22"], "metal": "silver", "shape": "cross", "device": "flame"},
	{"id": "restoration", "name": "The Restoration Cross", "for": "For a capital lost and taken back.", "hint": "Lose your capital, then take it back.",
		"ribbon": ["5b3a7e", "d9b45a", "5b3a7e"], "metal": "gold", "shape": "cross", "device": "crown"},
	{"id": "ember_star", "name": "The Ember Star", "for": "For a war won after standing last on the table past its midpoint.", "hint": "Win a war after standing last at its midpoint or later.",
		"ribbon": ["16161a", "d2691e", "16161a"], "metal": "bronze", "shape": "star", "device": "ember"},
	{"id": "honest_die", "name": "The Honest Die", "for": "For a war won without once calling on Fortune.", "hint": "Win a war with Fortune at the table and never ask her for a second throw.",
		"ribbon": ["e6dcc4", "1f3558", "e6dcc4"], "metal": "silver", "shape": "disc", "device": "die"},
	{"id": "black_dice", "name": "The Black Dice", "for": "For a war won with the dice against you from the first throw to the last.", "hint": "Win a war the dice did their best to lose you.",
		"ribbon": ["16161a", "9c2b22", "16161a"], "metal": "iron", "shape": "disc", "device": "dice"},
	{"id": "iron_crown", "name": "The Iron Crown", "for": "For a war ended early: the world held, or no rival left standing.", "hint": "End a war before its last round.",
		"ribbon": ["6b6f76", "9c2b22", "6b6f76"], "metal": "iron", "shape": "disc", "device": "crown"},
	{"id": "crownbreaker", "name": "The Crownbreaker", "for": "For two capitals taken in one war.", "hint": "Take two capitals in one war.",
		"ribbon": ["5b3a7e", "16161a", "5b3a7e"], "metal": "gold", "shape": "star", "device": "crown_cut"},
	{"id": "broken_sword", "name": "The Broken Sword", "for": "For a commander driven from the war by your hand.", "hint": "Take a rival's last land.",
		"ribbon": ["9c2b22", "6b6f76", "9c2b22"], "metal": "silver", "shape": "shield", "device": "sword"},
	{"id": "hairs_breadth", "name": "The Hair's Breadth", "for": "For a war won on points by three or fewer.", "hint": "Win on points by three or fewer.",
		"ribbon": ["e6dcc4", "d9b45a", "e6dcc4"], "metal": "silver", "shape": "disc", "device": "scales"},
	{"id": "last_square", "name": "The Last Square", "for": "For a lost war fought to its last round, the capital never taken.", "hint": "Lose a war on points with your capital still your own.",
		"ribbon": ["1f3558", "6b6f76", "1f3558"], "metal": "bronze", "shape": "shield", "device": "square"},
	{"id": "sabres", "name": "The Crossed Sabres", "for": "For ten battles won in one war.", "hint": "Win ten battles in one war.",
		"ribbon": ["9c2b22", "d9b45a", "9c2b22"], "metal": "gold", "shape": "disc", "device": "sabres"},
	{"id": "grand_table", "name": "The Grand Table", "for": "For a war won against three rivals or more.", "hint": "Win a war with three or more rivals at the table.",
		"ribbon": ["2f6b3c", "e6dcc4", "2f6b3c"], "metal": "gold", "shape": "star", "device": "IV"},
	{"id": "sealed_packet", "name": "The Sealed Packet", "for": "For secret orders carried out to the letter.", "hint": "Win a Secret orders war.",
		"ribbon": ["e6dcc4", "9c2b22", "e6dcc4"], "metal": "silver", "shape": "disc", "device": "packet"},
	{"id": "throne_room", "name": "The Throne Room", "for": "For a Capital war won: the crowns held, and the war with them.", "hint": "Win a Capital war.",
		"ribbon": ["5b3a7e", "d9b45a", "5b3a7e"], "metal": "gold", "shape": "shield", "device": "tower"},
	## v2.7: the turn of a Capital war or a Secret orders war: a rival's claim to it, broken
	{"id": "reprieve", "name": "The Reprieve", "for": "For a rival's claim to the war broken by your hand, with a round to do it in.", "hint": "Break a rival's claim to the war: take back a crown, or undo an order carried out.",
		"ribbon": ["6b6f76", "9c2b22", "e6dcc4", "9c2b22", "6b6f76"], "metal": "silver", "shape": "cross", "device": "seal_broken"},
	{"id": "triple_laurel", "name": "The Triple Laurel", "for": "For three wars won running.", "hint": "Win three wars running.",
		"ribbon": ["2f6b3c", "d9b45a", "2f6b3c", "d9b45a", "2f6b3c"], "metal": "gold", "shape": "wreath", "device": "III", "once": true},
	{"id": "long_service", "name": "The Long Service Stripe", "for": "For ten wars seen through.", "hint": "See ten wars through.",
		"ribbon": ["1f3558", "d9b45a", "1f3558"], "metal": "bronze", "shape": "disc", "device": "X", "once": true},
	{"id": "compass", "name": "The Wanderer's Compass", "for": "For wars won on five different maps.", "hint": "Win on five different maps.",
		"ribbon": ["2a6a70", "e6dcc4", "2a6a70"], "metal": "silver", "shape": "star", "device": "compass", "once": true},
	{"id": "six_standards", "name": "The Six Standards", "for": "For every commander beaten at least once.", "hint": "Beat all six commanders.",
		"ribbon": ["9c2b22", "1f3558", "d9b45a", "1f3558", "9c2b22"], "metal": "gold", "shape": "star", "device": "VI", "once": true},
	## the trophies: something of his, taken off each commander the first time he is beaten
	{"id": "trophy_oren", "name": "The Captain's Spurs", "for": "Taken from Captain Oren, beaten in the field.", "hint": "Win a war with Captain Oren at the table.",
		"ribbon": ["2f6b3c", "e6dcc4"], "metal": "silver", "shape": "disc", "device": "spur", "trophy": "oren"},
	{"id": "trophy_hask", "name": "The Commodore's Pennant", "for": "Struck from Commodore Hask's mast, the day he lost.", "hint": "Win a war with Commodore Hask at the table.",
		"ribbon": ["1f3558", "9c2b22"], "metal": "bronze", "shape": "disc", "device": "pennant", "trophy": "hask"},
	{"id": "trophy_quill", "name": "The Governor's Ledger", "for": "Governor Quill's own book, closed for him.", "hint": "Win a war with Governor Quill at the table.",
		"ribbon": ["5a3b22", "d9b45a"], "metal": "bronze", "shape": "disc", "device": "book", "trophy": "quill"},
	{"id": "trophy_varek", "name": "The Marshal's Baton", "for": "Grand Marshal Varek's baton, handed over without a word.", "hint": "Win a war with Grand Marshal Varek at the table.",
		"ribbon": ["9c2b22", "d9b45a"], "metal": "gold", "shape": "disc", "device": "baton", "trophy": "varek"},
	{"id": "trophy_ysolde", "name": "The Viceroy's Seal", "for": "Viceroy Ysolde's seal, off her own hand.", "hint": "Win a war with Viceroy Ysolde at the table.",
		"ribbon": ["5b3a7e", "16161a"], "metal": "gold", "shape": "disc", "device": "signet", "trophy": "ysolde"},
	{"id": "trophy_imre", "name": "The Admiral's Glass", "for": "Admiral Imre's spyglass. She saw it coming, and it came.", "hint": "Win a war with Admiral Imre at the table.",
		"ribbon": ["2a6a70", "d9b45a"], "metal": "gold", "shape": "disc", "device": "glass", "trophy": "imre"},
]

## the six commanders, easiest first (the setup screen's order)
const COMMANDERS := ["oren", "hask", "quill", "varek", "imre", "ysolde"]


# ================================================================ the file

static func on() -> bool:
	## only a player's wars: whatever moves the save slot aside (the tests, the probes, the export smoke)
	## writes no career, unless it has pointed PATH at a file of its own
	return PATH != DEFAULT_PATH or SessionScript.SAVE_PATH == PLAYERS_SLOT


static func _blank() -> Dictionary:
	return {"v": VERSION, "name": "", "wars": 0, "won": 0, "merit": 0, "rank": 0, "streak": 0, "best_streak": 0,
		"medals": {}, "versus": {}, "maps": {}, "log": [], "seen": [], "last": {}}


static func read() -> Dictionary:
	## the record as it stands: every key there, whatever the file holds (none, an older one, a damaged one)
	var c: Dictionary = _blank()
	if not FileAccess.file_exists(PATH):
		return c
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(PATH)) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return c
	var d: Dictionary = json.data
	for k in c.keys():
		if d.has(k) and typeof(d[k]) == typeof(c[k]):
			c[k] = d[k]
		elif d.has(k) and typeof(c[k]) == TYPE_INT and typeof(d[k]) == TYPE_FLOAT:
			c[k] = int(d[k]) ## (JSON's numbers come back as floats)
	return c


static func _write(c: Dictionary) -> bool:
	## written whole beside the record, then put in its place (as the save is, v2.5). False when it couldn't be:
	## the record as it was is left whole, and the caller mustn't say the war was kept (RV-009 F2)
	var part: String = PATH + ".part"
	var f := FileAccess.open(part, FileAccess.WRITE)
	if f == null:
		push_warning("career: couldn't write %s (%s)" % [part, error_string(FileAccess.get_open_error())])
		return false
	f.store_string(JSON.stringify(c, "\t"))
	var stored: bool = f.get_error() == OK
	f.close()
	if not stored:
		push_warning("career: couldn't write all of %s" % part)
		DirAccess.remove_absolute(ProjectSettings.globalize_path(part))
		return false
	var err: Error = DirAccess.rename_absolute(ProjectSettings.globalize_path(part), ProjectSettings.globalize_path(PATH))
	if err != OK:
		push_warning("career: couldn't put %s in place of %s (%s)" % [part, PATH, error_string(err)])
		return false
	return true


# ================================================================ lookups

static func medal(id: String) -> Dictionary:
	for m in MEDALS:
		if str(m["id"]) == id:
			return m
	return {}


static func trophy_of(ai_id: String) -> String:
	## the decoration taken off a commander ("" for a seat that isn't one of the six)
	return "trophy_" + ai_id if COMMANDERS.has(ai_id) else ""


static func holds(id: String, c: Dictionary = {}) -> int:
	## how many times the record holds a decoration
	var rec: Dictionary = c if not c.is_empty() else read()
	return int(((rec.get("medals", {}) as Dictionary).get(id, {}) as Dictionary).get("n", 0))


static func commander_name(ai_id: String) -> String:
	return str((Ai.COMMANDERS.get(ai_id, {}) as Dictionary).get("name", ai_id.capitalize()))


static func versus(ai_id: String, c: Dictionary = {}) -> Dictionary:
	## the score against a commander. "won": wars you won with him at the table; "lost": wars he won;
	## "last": how the last war you shared went ("" if you never met, or somebody else took it)
	var rec: Dictionary = c if not c.is_empty() else read()
	var v: Dictionary = (rec.get("versus", {}) as Dictionary).get(ai_id, {})
	return {"wars": int(v.get("wars", 0)), "won": int(v.get("won", 0)), "lost": int(v.get("lost", 0)), "last": str(v.get("last", ""))}


static func road() -> Dictionary:
	## the Marshal's Road as the rank counts it: {"known", "postings", "done", "merit", "finished"}.
	## Not known when that lane's file isn't there: the last rank then asks for merit alone
	var prog: Dictionary = {}
	var postings := 0
	var known := false
	if typeof(road_stub) == TYPE_DICTIONARY:
		prog = (road_stub as Dictionary).duplicate()
		postings = int(prog.get("postings", prog.size()))
		prog.erase("postings")
		known = true
	elif ResourceLoader.exists(TOUR):
		var t: Variant = load(TOUR)
		if t is Script:
			var consts: Dictionary = (t as Script).get_script_constant_map()
			if typeof(consts.get("POSTINGS")) == TYPE_ARRAY:
				postings = (consts["POSTINGS"] as Array).size()
			var has_progress := false
			for m in (t as Script).get_script_method_list():
				if str(m.get("name", "")) == "progress":
					has_progress = true
			if has_progress:
				var got: Variant = t.call("progress")
				if typeof(got) == TYPE_DICTIONARY:
					prog = got
					known = true
	var done := 0
	var merit := 0
	for id in prog.keys():
		var medal_won: String = str((prog[id] as Dictionary).get("medal", "")) if typeof(prog[id]) == TYPE_DICTIONARY else ""
		if medal_won != "":
			done += 1
			merit += int(MERIT_ROAD.get(medal_won, 1))
	return {"known": known, "postings": postings, "done": done, "merit": merit, "finished": known and postings > 0 and done >= postings}


static func merit_of(c: Dictionary = {}) -> int:
	## the record's own merit and the Road's
	var rec: Dictionary = c if not c.is_empty() else read()
	return int(rec.get("merit", 0)) + int(road()["merit"])


static func rank(c: Dictionary = {}) -> Dictionary:
	## {"id", "name", "next", "progress"} (the contract), and: "index", "line", "merit", "need" (the merit the
	## next rank asks, 0 at the top), "asks" (in words, what stands between you and it)
	var rec: Dictionary = c if not c.is_empty() else read()
	var rd: Dictionary = road()
	var merit: int = int(rec.get("merit", 0)) + int(rd["merit"])
	var i: int = _rank_index(merit, rd, int(rec.get("rank", 0)))
	var cur: Dictionary = RANKS[i]
	var out := {"id": cur["id"], "name": cur["name"], "index": i, "line": cur["line"], "merit": merit, "next": "", "need": 0, "progress": 1.0, "asks": ""}
	if i + 1 < RANKS.size():
		var nx: Dictionary = RANKS[i + 1]
		var need: int = int(nx["merit"])
		out["next"] = nx["name"]
		out["need"] = need
		out["progress"] = clampf(float(merit - int(cur["merit"])) / float(maxi(1, need - int(cur["merit"]))), 0.0, 1.0)
		var left: int = need - merit
		var wants_road: bool = bool(nx.get("road", false)) and bool(rd["known"]) and not bool(rd["finished"])
		if left > 0 and wants_road:
			out["asks"] = "%d more merit, and the Marshal's Road walked to its end" % left
		elif left > 0:
			out["asks"] = "%d more merit" % left
		elif wants_road:
			out["asks"] = "The baton waits at the end of the Marshal's Road (%d of %d postings)" % [int(rd["done"]), int(rd["postings"])]
	return out


static func _rank_index(merit: int, rd: Dictionary, floor_i: int) -> int:
	## the highest rank the merit has reached. The last asks for the Road finished too, when there is a
	## Road. A rank once held is kept (`floor_i`: the record's own)
	var i := 0
	for k in RANKS.size():
		var r: Dictionary = RANKS[k]
		if merit < int(r["merit"]):
			break
		if bool(r.get("road", false)) and bool(rd["known"]) and not bool(rd["finished"]):
			break
		i = k
	return clampi(maxi(i, floor_i), 0, RANKS.size() - 1)


# ================================================================ a war, read back

static var _annals_key := ""
static var _annals := {}


static func annals(session: Node) -> Dictionary:
	## The war round by round, for the chronicle, the map played back and the decorations:
	##   {"ok": bool, "rounds": [{"round", "own": {land: pid}, "story": [facts], "world", "events", "told"}]}
	## rounds[0] is the deployment. `own` and `story` are the session's own when it keeps them (contract 2:
	## history[i]["own"] and ["story"]). Where it doesn't, and for `world` and `events` always, the war is
	## replayed from its setup and its sheets, as a save is, and every round checked against the hash it
	## was played to: `ok` says the replay held. A replay that doesn't hold is thrown away whole.
	var key: String = "%s|%d|%s|%d" % [str(session.war_id), (session.rounds_log as Array).size(), str(session.winner), (session.history as Array).size()]
	if key == _annals_key and not _annals.is_empty():
		return _annals
	var hist: Array = session.history
	var replay: Array = _replay(session)
	var out := {"ok": not replay.is_empty(), "rounds": []}
	for i in maxi(hist.size(), replay.size()):
		var h: Dictionary = hist[i] if i < hist.size() else {}
		var r: Dictionary = replay[i] if i < replay.size() else {}
		var rec := {"round": int(h.get("round", r.get("round", i))), "world": r.get("world"), "events": r.get("events", [])}
		rec["own"] = h["own"] if typeof(h.get("own")) == TYPE_DICTIONARY else r.get("own", {})
		rec["story"] = h["story"] if typeof(h.get("story")) == TYPE_ARRAY else r.get("story", [])
		rec["told"] = "session" if typeof(h.get("story")) == TYPE_ARRAY else ("replay" if not r.is_empty() else "")
		## the replay's own reading, which keeps the odds each upset was won at (the session's story says only
		## that they were long): what the decorations weigh a battle by
		rec["mine"] = r.get("story", [])
		(out["rounds"] as Array).append(rec)
	_annals_key = key
	_annals = out
	return out


static func _replay(session: Node) -> Array:
	var setup: Dictionary = session.setup_dict
	if setup.is_empty() or session.map == null:
		return []
	var map: Types.MapDef = session.map
	Combat.use_rules(map)
	var world: Types.World = Types.World.from_dict(setup)
	var seat_ids: Array = []
	for s in session.seats:
		seat_ids.append(str(s["id"]))
	var out: Array = [{"round": 0, "world": world.clone(), "events": [], "own": _own(world), "story": []}]
	var logs: Array = session.rounds_log
	var moves: Array = session.maneuvers_log
	var hashes: Array = session.hashes
	for k in logs.size():
		var sheets: Array = []
		for raw in logs[k]:
			sheets.append(Types.Sheet.from_dict(raw))
		var before: Types.World = world.clone()
		var result: Dictionary = Resolve.resolve_round(world, map, sheets, int(session.match_seed))
		if not (result.get("errors", []) as Array).is_empty() or result.has("pending"):
			return []
		world = result["world"]
		if k >= hashes.size() or str(Hash.world_hash(world)) != str(hashes[k]):
			return []
		var evs: Array = result["events"]
		out.append({"round": before.round, "world": world.clone(), "events": evs, "own": _own(world), "story": _story(before, world, evs, map, seat_ids)})
		if k < moves.size() and typeof(moves[k]) == TYPE_DICTIONARY and not (moves[k] as Dictionary).is_empty():
			Maneuver.apply(world, map, moves[k])
	return out


static func _own(world: Types.World) -> Dictionary:
	## every land, as the session keeps it (contract 2): "" for nobody's
	var own := {}
	for t in world.territories.keys():
		var o: String = str((world.territories[t] as Types.TerritoryState).owner)
		own[str(t)] = "" if o == Types.UNOCCUPIED else o
	return own


static func _story(before: Types.World, after: Types.World, evs: Array, map: Types.MapDef, seat_ids: Array) -> Array:
	## a round's plain facts in the order they happened, in the contract's shape ({"kind", "by", "from",
	## "land", "region", "n"}): what the chronicle draws on when the session keeps no story of its own
	var out: Array = []
	var vacated := {}
	var last_from := {} ## who last took a land off whom, for the commander who is driven out
	for e in evs:
		match str(e.get("kind", "")):
			Types.EVENT_VACATED:
				vacated[str(e.get("from", ""))] = str(e.get("playerId", ""))
			Types.EVENT_OCCUPIED:
				var who: String = str(e.get("playerId", ""))
				var prev: String = str(e.get("previousOwner", ""))
				var land: String = str(e.get("terrId", ""))
				if vacated.has(land) and str(vacated[land]) != who:
					out.append({"kind": "walkin", "by": who, "from": str(vacated[land]), "land": land})
					last_from[str(vacated[land])] = who
				elif prev != who and prev != "" and prev != Types.UNOCCUPIED:
					out.append({"kind": "took", "by": who, "from": prev, "land": land})
					last_from[prev] = who
			Types.EVENT_CAPITAL_TAKEN:
				out.append({"kind": "capital", "by": str(e.get("by", "")), "from": str(e.get("playerId", "")), "land": str(e.get("terrId", ""))})
			Types.EVENT_PLAYER_ELIMINATED:
				var gone: String = str(e.get("playerId", ""))
				out.append({"kind": "out", "from": gone, "by": str(last_from.get(gone, ""))})
			Types.EVENT_INVASION:
				if bool(e.get("fellBack", false)):
					continue
				var to: String = str(e.get("to", ""))
				var a: int = int(e.get("attackerSize", 0))
				var d: int = int(e.get("defenderSize", 0))
				var p: float = Combat.capture_rate(a, d, map.battle, MapLib.defender_bonus(before, map, to))
				var won: bool = bool(e.get("attackerWon", false))
				if (won and p < 0.3) or (not won and p > 0.7):
					out.append({"kind": "upset", "by": str(e.get("attackerId" if won else "defenderId", "")), "from": str(e.get("defenderId" if won else "attackerId", "")),
						"land": to, "n": a if won else d, "a": a, "d": d, "side": "a" if won else "d", "p": p if won else 1.0 - p})
	for r in map.region_bonus.keys():
		var was: String = _holder(before, map, str(r))
		var now: String = _holder(after, map, str(r))
		if now != "" and now != was:
			out.append({"kind": "region", "by": now, "from": was, "region": str(r), "n": int(map.region_bonus[r])})
	var lead_was: String = _leader(before, map, seat_ids)
	var lead_now: String = _leader(after, map, seat_ids)
	if lead_now != "" and lead_was != "" and lead_now != lead_was:
		out.append({"kind": "lead", "by": lead_now, "from": lead_was})
	return out


static func _holder(world: Types.World, map: Types.MapDef, region: String) -> String:
	## the one commander who holds every land of a region ("" for nobody, or the neutral)
	var holder := ""
	for m in MapLib.region_members(map, region):
		var ts: Types.TerritoryState = world.get_territory(m)
		var o: String = ts.owner if ts != null else ""
		if o == "" or o == Types.UNOCCUPIED or o == Income.NEUTRAL_ID or (holder != "" and o != holder):
			return ""
		holder = o
	return holder


static func _leader(world: Types.World, map: Types.MapDef, seat_ids: Array) -> String:
	## the commander alone at the top of the score ("" while two share it)
	var best := -1
	var who := ""
	for pid in seat_ids:
		var sc: int = Income.score_of(world, map, str(pid))
		if sc > best:
			best = sc
			who = str(pid)
		elif sc == best:
			who = ""
	return who


# ================================================================ whose war, and what it was

static func humans_of(session: Node) -> Array:
	var out: Array = []
	for s in session.seats:
		if str(s.get("kind", "ai")) == "human":
			out.append(str(s["id"]))
	return out


static func player_of(session: Node) -> String:
	## the seat whose career this war belongs to: the one human at the table ("" for none, or for two)
	var h: Array = humans_of(session)
	return str(h[0]) if h.size() == 1 else ""


static func how_won(session: Node) -> Dictionary:
	## {"winner", "how", "detail"}: the session's own word when it has one (contract 2: outcome()),
	## else read off what v2.6 keeps: points, conquest (the last commander standing) or domination (80%)
	if session.has_method("outcome"):
		var o: Variant = session.call("outcome")
		if typeof(o) == TYPE_DICTIONARY and str((o as Dictionary).get("how", "")) != "":
			return {"winner": str(o.get("winner", session.winner)), "how": str(o["how"]), "detail": o.get("detail", {})}
	var how := "points"
	if bool(session.early):
		var alive := 0
		for r in session.standings():
			if bool(r["alive"]):
				alive += 1
		how = "domination" if alive > 1 else "conquest"
	return {"winner": str(session.winner), "how": how, "detail": {}}


static func war_facts(session: Node, me: String) -> Dictionary:
	## one commander's war in plain numbers: what `earned` reads. Kept apart from it so every decoration's
	## condition can be tested on a hand-written war
	var an: Dictionary = annals(session)
	var rounds: Array = an["rounds"]
	var st: Dictionary = (session.stats as Dictionary).get(me, {})
	var out_how: Dictionary = how_won(session)
	var won: bool = str(session.winner) == me
	var facts := {
		"ok": bool(an["ok"]), "won": won, "how": str(out_how["how"]), "map": str(session.map.id), "victory": str((session.config as Dictionary).get("victory", "domination")),
		"rounds": (session.rounds_log as Array).size(), "rounds_total": int(session.rounds_total()),
		"walkins": int(st.get("walkins", 0)), "walked": int(st.get("walked", 0)), "captures": int(st.get("captures", 0)),
		"battles": int(st.get("battles", 0)), "battles_won": int(st.get("won", 0)),
		"fortune_on": bool(session.map.fortune), "capitals_on": bool(session.map.capitals),
		"luck": float((session.luck_of(me) as Dictionary).get("swing", 0.0)),
		"tutorial": bool((session.config as Dictionary).get("tutorial", false)),
	}
	## the table
	var rivals: Array = []
	for s in session.seats:
		if str(s["id"]) == me:
			continue
		var ai_id: String = str(s.get("ai", ""))
		var level: String = str((Ai.COMMANDERS.get(ai_id, {}) as Dictionary).get("level", ai_id if MERIT_LEVEL.has(ai_id) else "veteran"))
		rivals.append({"pid": str(s["id"]), "ai": ai_id, "name": str(s.get("name", ai_id)), "level": level, "human": str(s.get("kind", "ai")) == "human"})
	facts["rivals"] = rivals
	var place := 0
	var my_score := 0
	var best_other := 0
	var alive := false
	var k := 0
	for r in session.standings():
		k += 1
		if str(r["id"]) == me:
			place = k
			my_score = int(r["score"])
			alive = bool(r["alive"])
		else:
			best_other = maxi(best_other, int(r["score"]))
	facts["place"] = place
	facts["of"] = k
	facts["alive"] = alive
	facts["score"] = my_score
	facts["margin"] = my_score - best_other
	if won and typeof((out_how.get("detail", {}) as Dictionary).get("margin")) in [TYPE_INT, TYPE_FLOAT]:
		facts["margin"] = int(out_how["detail"]["margin"]) ## (the session's own count, when it gives one)
	## capitals: taken, lost, and taken back. From the story when the war kept one (v2.7: in a Capital war a crown
	## changing hands is told every time, its founder's own taken back among them, which the log counts as a
	## capital lost and taken by the one who took it back)
	var taken := 0
	var lost_lands: Array = [] ## [[round, land]]
	var fell: Array = [] ## {"round", "by", "from", "land", "crown"?}
	for rec in rounds:
		for f in rec["story"]:
			if str(f.get("kind", "")) == "capital":
				fell.append({"round": int(rec["round"]), "by": str(f.get("by", "")), "from": str(f.get("from", "")), "land": str(f.get("land", "")), "crown": str(f.get("crown", f.get("from", "")))})
	if fell.is_empty():
		for cl in session.capital_log:
			fell.append({"round": int(cl.get("round", 0)), "by": str(cl.get("by", "")), "from": str(cl.get("pid", "")), "land": str(cl.get("land", "")), "crown": str(cl.get("pid", ""))})
	for cf in fell:
		## a capital of another's taken (a crown its own founder takes back is no capital taken); his own lost
		if str(cf["by"]) == me and str(cf["crown"]) != me:
			taken += 1
		if str(cf["from"]) == me and str(cf["crown"]) == me:
			lost_lands.append([int(cf["round"]), str(cf["land"])])
	facts["capitals_taken"] = taken
	facts["capital_lost"] = not lost_lands.is_empty()
	var retaken := false
	for ll in lost_lands:
		for rec in rounds:
			if int(rec["round"]) > int(ll[0]) and str((rec["own"] as Dictionary).get(str(ll[1]), "")) == me:
				retaken = true
	facts["capital_retaken"] = retaken
	## last on the table, at the war's midpoint or later (among those still in it)
	var hist: Array = session.history
	var was_last := false
	var half: int = int(ceil(float(maxi(1, hist.size() - 1)) / 2.0))
	for i in range(half, maxi(half, hist.size() - 1)): ## (not the final count: the winner isn't last there)
		var terr: Dictionary = (hist[i] as Dictionary).get("terr", {})
		var score: Dictionary = (hist[i] as Dictionary).get("score", {})
		if int(terr.get(me, 0)) <= 0:
			continue
		var others := 0
		var lowest := true
		for pid in score.keys():
			if str(pid) == me or int(terr.get(pid, 0)) <= 0:
				continue
			others += 1
			if int(score[pid]) <= int(score.get(me, 0)):
				lowest = false
		if others > 0 and lowest:
			was_last = true
	facts["was_last"] = was_last
	## from the war's own events: Fortune called on, battles won against the odds, commanders driven out
	var fortune_calls := 0
	var upsets := 0
	var knockouts := 0
	var claims_broken := 0 ## v2.7: a rival's claim to the war broken by his hand (a crown taken back, an order undone)
	for rec in rounds:
		for e in rec["events"]:
			var kind: String = str(e.get("kind", ""))
			if kind == Types.EVENT_INVASION:
				fortune_calls += _fortune_calls(e.get("calls", []), me)
			elif kind == Types.EVENT_MELEE:
				fortune_calls += _fortune_calls(e.get("defCalls", []), me)
				for f in e.get("fronts", []):
					fortune_calls += _fortune_calls(f.get("calls", []), me)
		for f in rec["story"]:
			if str(f.get("by", "")) == me and str(f.get("kind", "")) == "out":
				knockouts += 1
			if str(f.get("by", "")) == me and str(f.get("kind", "")) == "claim_broken" and str(f.get("from", "")) != me:
				claims_broken += 1
		for f in rec.get("mine", []):
			if str(f.get("by", "")) == me and str(f.get("kind", "")) == "upset" and f.has("p") and float(f["p"]) < 0.25:
				upsets += 1
	facts["fortune_calls"] = fortune_calls
	facts["upsets"] = upsets
	facts["knockouts"] = knockouts
	facts["claims_broken"] = claims_broken
	return facts


static func _fortune_calls(calls: Variant, me: String) -> int:
	var n := 0
	if typeof(calls) != TYPE_ARRAY:
		return 0
	for c in calls:
		if str(c.get("call", "")) == Combat.CALL_FORTUNE and str(c.get("by", "")) == me:
			n += 1
	return n


static func earned(f: Dictionary, c: Dictionary) -> Array:
	## the decorations a war earned: `f` the war's facts (war_facts), `c` the record with this war already
	## counted in it (wars, won, streak, maps, versus) and its decorations as they stood before
	var out: Array = []
	var won: bool = bool(f.get("won", false))
	var how: String = str(f.get("how", "points"))
	var rivals: Array = f.get("rivals", [])
	var held: Dictionary = c.get("medals", {})
	if int(c.get("wars", 0)) >= 1 and not held.has("ribbon"):
		out.append("ribbon")
	if int(c.get("won", 0)) >= 1 and not held.has("laurel"):
		out.append("laurel")
	if int(f.get("walkins", 0)) >= 3:
		out.append("latchkey")
	if won and int(f.get("walked", 0)) == 0 and int(f.get("rounds", 0)) >= 5:
		out.append("bolted_door")
	if int(f.get("upsets", 0)) >= 1:
		out.append("forlorn_hope")
	if bool(f.get("capital_retaken", false)):
		out.append("restoration")
	if won and bool(f.get("was_last", false)):
		out.append("ember_star")
	if won and bool(f.get("ok", false)) and bool(f.get("fortune_on", false)) and int(f.get("fortune_calls", 0)) == 0 and int(f.get("battles", 0)) >= 5:
		out.append("honest_die")
	if won and float(f.get("luck", 0.0)) <= -2.0:
		out.append("black_dice")
	if won and (how == "conquest" or how == "domination"):
		out.append("iron_crown")
	if int(f.get("capitals_taken", 0)) >= 2:
		out.append("crownbreaker")
	if int(f.get("knockouts", 0)) >= 1:
		out.append("broken_sword")
	if won and how == "points" and int(f.get("margin", 99)) <= 3:
		out.append("hairs_breadth")
	if not won and how == "points" and bool(f.get("alive", false)) and bool(f.get("capitals_on", false)) and not bool(f.get("capital_lost", false)) \
			and int(f.get("rounds", 0)) >= int(f.get("rounds_total", 1)):
		out.append("last_square")
	if int(f.get("battles_won", 0)) >= 10:
		out.append("sabres")
	if won and rivals.size() >= 3:
		out.append("grand_table")
	if won and how == "orders":
		out.append("sealed_packet")
	if won and how == "capitals":
		out.append("throne_room")
	if int(f.get("claims_broken", 0)) >= 1:
		out.append("reprieve")
	if int(c.get("streak", 0)) >= 3 and not held.has("triple_laurel"):
		out.append("triple_laurel")
	if int(c.get("wars", 0)) >= 10 and not held.has("long_service"):
		out.append("long_service")
	if (c.get("maps", {}) as Dictionary).size() >= 5 and not held.has("compass"):
		out.append("compass")
	var all_six := true
	for ai_id in COMMANDERS:
		var beaten: bool = held.has(trophy_of(ai_id))
		if won:
			for r in rivals:
				if str(r.get("ai", "")) == ai_id and not bool(r.get("human", false)):
					beaten = true
					out.append(trophy_of(ai_id))
		all_six = all_six and beaten
	if all_six and not held.has("six_standards"):
		out.append("six_standards")
	return out


# ================================================================ the war ends

static func war_and_road(session: Node, road_of: Callable) -> Array:
	## [the career's answer (war_ended), the Road's (road_of: tour.gd's war_ended, or a probe's own)], in the order
	## the ending needs them (RV-009 F3): the rank the war began at is read first, then the Road writes the posting's
	## medal, and only then is the war counted, so the rank it ends at has that medal's merit in it, and the Road's
	## end when this posting was its last (the Marshal asks for it). Counted the other way, the last posting's
	## promotion went unshown, and the record kept the rank below as the one held
	var before: Dictionary = rank()
	var rd: Variant = road_of.call()
	return [war_ended(session, before), rd if typeof(rd) == TYPE_DICTIONARY else {}]


static func war_ended(session: Node, rank_before: Dictionary = {}) -> Dictionary:
	## Called once by the ending. Counts the war into the record and says what it earned:
	##   {"rank_before", "rank_after", "medals": [id], "first": bool}   (the contract; ranks as rank() gives them)
	## and: "new" (the decorations never held before), "merit" ([{"what", "n"}], how this war's merit adds
	## up), "counted" (written to the record), "again" (this war was already counted: the same answer as
	## then), "table" (a hotseat war: listed, nothing earned), "unsaved" (a player's war the record couldn't be
	## written for: nothing of it is kept, and the ending says so). {} for a war with no human in it.
	## `rank_before`: the rank as the war began, read before the Road wrote this war's medal (war_and_road)
	var humans: Array = humans_of(session)
	if humans.is_empty() or session.map == null:
		return {}
	var c: Dictionary = read()
	var war: String = str(session.war_id)
	if war != "" and (c["seen"] as Array).has(war):
		var last: Dictionary = c["last"]
		if str(last.get("war", "")) == war and typeof(last.get("result")) == TYPE_DICTIONARY:
			var again: Dictionary = (last["result"] as Dictionary).duplicate(true)
			again["again"] = true
			return again
		var r_now: Dictionary = rank(c)
		return {"rank_before": r_now, "rank_after": r_now, "medals": [], "new": [], "first": false, "merit": [], "counted": false, "again": true, "table": humans.size() > 1}
	var before: Dictionary = rank_before if not rank_before.is_empty() else rank(c)
	var first: bool = int(c["wars"]) == 0 and (c["log"] as Array).is_empty()
	var me: String = player_of(session)
	var entry := {"id": war, "when": Time.get_date_string_from_system(), "map": str(session.map.id), "map_name": str(session.map.display_name),
		"rounds": (session.rounds_log as Array).size(), "winner": session.name_of(str(session.winner)) if str(session.winner) != "" else "",
		"how": str(how_won(session)["how"]), "victory": str((session.config as Dictionary).get("victory", "domination")),
		"posting": str(((session.config as Dictionary).get("tour", {}) as Dictionary).get("posting", "")) if typeof((session.config as Dictionary).get("tour")) == TYPE_DICTIONARY else ""}
	var result := {"rank_before": before, "rank_after": before, "medals": [], "new": [], "first": first, "merit": [], "counted": false, "again": false, "table": me == ""}
	if me == "":
		## the table's war: who sat down, who took it
		var names: Array = []
		for s in session.seats:
			names.append(str(s.get("name", s["id"])))
		entry["table"] = true
		entry["names"] = names
	else:
		var f: Dictionary = war_facts(session, me)
		var won: bool = bool(f["won"])
		c["name"] = session.name_of(me)
		c["wars"] = int(c["wars"]) + 1
		var merit: Array = [{"what": "A war seen through", "n": MERIT_WAR}]
		if won:
			c["won"] = int(c["won"]) + 1
			c["streak"] = int(c["streak"]) + 1
			c["best_streak"] = maxi(int(c["best_streak"]), int(c["streak"]))
			(c["maps"] as Dictionary)[str(f["map"])] = int((c["maps"] as Dictionary).get(str(f["map"]), 0)) + 1
		else:
			c["streak"] = 0
		var rivals_log: Array = []
		for r in f["rivals"]:
			var ai_id: String = str(r["ai"])
			rivals_log.append({"ai": ai_id, "name": str(r["name"])})
			if bool(r["human"]):
				continue
			if won:
				merit.append({"what": "%s beaten" % str(r["name"]), "n": int(MERIT_LEVEL.get(str(r["level"]), 2))})
			if not COMMANDERS.has(ai_id):
				continue
			var v: Dictionary = (c["versus"] as Dictionary).get(ai_id, {"wars": 0, "won": 0, "lost": 0, "last": ""})
			v["wars"] = int(v.get("wars", 0)) + 1
			var his: bool = str(session.winner) == str(r["pid"])
			v["won"] = int(v.get("won", 0)) + (1 if won else 0)
			v["lost"] = int(v.get("lost", 0)) + (1 if his else 0)
			v["last"] = "won" if won else ("lost" if his else "")
			(c["versus"] as Dictionary)[ai_id] = v
		var medals: Array = earned(f, c)
		var fresh: Array = []
		for id in medals:
			var held: Dictionary = (c["medals"] as Dictionary).get(id, {})
			if held.is_empty():
				fresh.append(id)
				merit.append({"what": str(medal(str(id)).get("name", id)), "n": MERIT_MEDAL})
				held = {"n": 0, "first": entry["when"], "war": war}
			held["n"] = int(held.get("n", 0)) + 1
			held["last"] = entry["when"]
			(c["medals"] as Dictionary)[id] = held
		var gained := 0
		for m in merit:
			gained += int(m["n"])
		c["merit"] = int(c["merit"]) + gained
		var after: Dictionary = rank(c)
		c["rank"] = maxi(int(c["rank"]), int(after["index"]))
		entry.merge({"name": session.name_of(me), "won": won, "place": int(f["place"]), "of": int(f["of"]), "score": int(f["score"]),
			"rivals": rivals_log, "medals": medals, "merit": gained, "tutorial": bool(f["tutorial"])})
		result["rank_after"] = after
		result["medals"] = medals
		result["new"] = fresh
		result["merit"] = merit
		result["won"] = won
		result["facts"] = f
	(c["log"] as Array).append(entry)
	while (c["log"] as Array).size() > LOG_MOST:
		(c["log"] as Array).pop_front()
	if war != "":
		(c["seen"] as Array).append(war)
		while (c["seen"] as Array).size() > SEEN_MOST:
			(c["seen"] as Array).pop_front()
	var kept: Dictionary = result.duplicate(true)
	kept.erase("facts") ## (the war's numbers are the ending's, not the record's)
	kept["counted"] = true ## (as the file that holds it will say, asked again)
	c["last"] = {"war": war, "result": kept}
	## counted only once the record is written: a war the file doesn't hold isn't said to be kept (RV-009 F2)
	result["counted"] = on() and _write(c)
	if on() and not bool(result["counted"]):
		result["unsaved"] = true
	return result
