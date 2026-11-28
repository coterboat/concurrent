## v2.8 (map lane): the Globe, the eighth map: the world as it stood in 1812, 48 lands in seven regions, its
## oceans opened by islands (the Sandwich Islands, Iceland, St Helena, Mauritius, New Zealand) and its Pacific
## wrapping round. Its graph is sound, no region is a shell with one or two gates, its names stand where they
## are on the globe, its art agrees with its rules (the crossings over the seam drawn as two halves off opposite
## edges), whole wars on it replay to their hashes, and a session boots on it.
##   $G --headless --path . --script res://tools/test_one.gd -- tests/test_v28m.gd
extends RefCounted

const Types := preload("res://engine/types.gd")
const Setup := preload("res://engine/setup.gd")
const MapLib := preload("res://engine/map.gd")
const Income := preload("res://engine/income.gd")
const Resolve := preload("res://engine/resolve.gd")
const Hash := preload("res://engine/hash.gd")
const Bot := preload("res://engine/bot.gd")
const Autoplay := preload("res://engine/autoplay.gd")
const Combat := preload("res://engine/combat.gd")
const ViewEvents := preload("res://game/view_events.gd")
const Session := preload("res://game/core/session.gd")
const MapArt := preload("res://game/board/map_art.gd")

const ID := "globe47"
const PATH := "res://maps/globe47.json"
const LANDS := 48 ## (the id, globe47, was named before Prussia joined)
## the islands that make the oceans doors, and where each one leads
const DOORS := {
	"sandwich": ["japan", "newspain", "oregon", "philippines"],
	"iceland": ["britain", "rupertsland", "sweden"],
	"sthelena": ["brazil", "cape", "guinea"],
	"mauritius": ["hindostan", "madagascar", "newholland"],
	"newzealand": ["chile", "newsouthwales"],
}
## the crossings over the Pacific's seam
const WRAP := [["sandwich", "japan"], ["sandwich", "philippines"], ["russianamerica", "kamchatka"], ["chile", "newzealand"]]
const OTHERS := ["knife7", "alps23", "marches18", "known24", "isles24", "ring26", "world30"]


func run(report: Callable, tree: SceneTree) -> void:
	var map: Types.MapDef = Types.MapDef.from_file(PATH)
	report.call(map != null and map.id == ID and map.display_name == "The Globe", "the Globe loads (%s)" % (map.display_name if map else "none"))
	if map == null:
		return
	var art: RefCounted = MapArt.load_for(ID)
	report.call(art != null and art.data_image != null, "its art loads (the data texture read raw)")
	if art == null:
		return
	_graph(report, map)
	_doors(report, map)
	_names(report, map, art)
	_art(report, map, art)
	_wrap(report, map, art)
	_deal(report, map)
	_wars(report)
	_session(report, tree)
	Combat.use_rules(null)


func _graph(report: Callable, map: Types.MapDef) -> void:
	var ids: Array = Array(map.territory_ids())
	var sym := true
	for t in ids:
		for n in (map.get_territory(t) as Types.TerritoryDef).adjacent:
			sym = sym and n != t and map.get_territory(n) != null and map.is_adjacent(n, t)
	var seen := {ids[0]: true}
	var todo: Array = [ids[0]]
	while not todo.is_empty():
		var c: String = todo.pop_back()
		for n in (map.get_territory(c) as Types.TerritoryDef).adjacent:
			if not seen.has(n):
				seen[n] = true
				todo.append(n)
	report.call(ids.size() == LANDS and sym and seen.size() == LANDS, "%d lands, every road both ways, every land reached from every other" % ids.size())
	var regions := {}
	for t in ids:
		regions[map.get_territory(t).region] = int(regions.get(map.get_territory(t).region, 0)) + 1
	report.call(regions.size() == 7 and map.region_bonus.size() == 7 and map.min_players == 2 and map.max_players >= 5,
		"seven regions (%s), two to %d players" % [", ".join(regions.keys().map(func(r): return "%s %d" % [r, regions[r]])), map.max_players])
	var names := {}
	for t in ids:
		names[map.get_territory(t).display_name] = true
	report.call(names.size() == LANDS, "every land has a name of its own")


func _doors(report: Callable, map: Types.MapDef) -> void:
	## no region is a turtle shell: each has at least three lands with a road out of it
	var shells: Array = []
	var told: Array = []
	for r in map.region_bonus.keys():
		var gates := 0
		for t in map.territory_ids():
			var d: Types.TerritoryDef = map.get_territory(t)
			if d.region != r:
				continue
			for n in d.adjacent:
				if map.get_territory(n).region != r:
					gates += 1
					break
		told.append("%s %d" % [r, gates])
		if gates < 3:
			shells.append(r)
	report.call(shells.is_empty(), "no region is a shell: every one has three gates or more (%s)" % ", ".join(told))
	var wrong: Array = []
	for isle in DOORS.keys():
		var have: Array = Array((map.get_territory(isle) as Types.TerritoryDef).adjacent)
		have.sort()
		if have != DOORS[isle]:
			wrong.append("%s: %s" % [isle, ", ".join(have)])
	report.call(wrong.is_empty(), "the islands open the oceans: the Sandwich Islands America to Japan and the Philippines, Iceland the North Atlantic, St Helena the South, Mauritius the Indian Ocean, New Zealand the South Pacific%s" % ("" if wrong.is_empty() else " (" + "; ".join(wrong) + ")"))


func _names(report: Callable, map: Types.MapDef, art: RefCounted) -> void:
	## the names of 1812, where they are on the globe (west is left; the Americas west of Europe, Europe north of
	## Africa, Japan east of China, the Sandwich Islands by America on the west edge, New Zealand south-east)
	var want := {"sandwich": "Sandwich Islands", "newspain": "New Spain", "rupertsland": "Rupert's Land", "porte": "",
		"cape": "Cape Colony", "newholland": "New Holland", "newsouthwales": "New South Wales", "hindostan": "Hindostan",
		"laplata": "Río de la Plata", "russianamerica": "Russian America", "sthelena": "St Helena", "prussia": "Prussia"}
	var off: Array = []
	for t in want.keys():
		if want[t] != "" and (map.get_territory(t) == null or map.get_territory(t).display_name != want[t]):
			off.append(t)
	report.call(off.is_empty() and map.region_names.get("porte", "") == "The Porte" and map.region_names.get("southseas", "") == "Oceania", "the names are 1812's: New Spain, Rupert's Land, the Porte, the Cape Colony, New Holland, the Sandwich Islands, Oceania%s" % ("" if off.is_empty() else " (off: " + ", ".join(off) + ")"))
	var at := func(t: String) -> Vector2: return art.anchors[t]
	var order: bool = at.call("newengland").x < at.call("britain").x and at.call("britain").x < at.call("russia").x
	order = order and at.call("china").x < at.call("japan").x and at.call("france").y < at.call("barbary").y and at.call("barbary").y < at.call("congo").y
	order = order and at.call("sandwich").x < at.call("oregon").x and at.call("rupertsland").y < at.call("newspain").y
	order = order and at.call("newspain").y < at.call("brazil").y and at.call("newholland").x < at.call("newsouthwales").x
	order = order and at.call("siberia").y < at.call("hindostan").y and at.call("egypt").x > at.call("barbary").x
	order = order and at.call("france").x < at.call("prussia").x and at.call("prussia").x < at.call("russia").x and at.call("prussia").y < at.call("austria").y
	report.call(order, "every land lies where it is on the globe: the Americas west, Japan east of China, Africa south of the Porte, New South Wales east of New Holland")


func _art(report: Callable, map: Types.MapDef, art: RefCounted) -> void:
	var order: Array = Array(art.order)
	order.sort()
	report.call(order == Array(map.territory_ids()) and art.anchors.size() == LANDS, "the art knows every land, and only those")
	var hits := 0
	var thin: Array = []
	for t in map.territory_ids():
		if art.territory_at(art.anchors[t]) == t:
			hits += 1
		if float(art.depth[t]) < 28.0:
			thin.append(t)
	report.call(hits == LANDS and thin.is_empty(), "every land's token stands on its own land, with room round it (%d of %d%s)" % [hits, LANDS, "" if thin.is_empty() else "; thin: " + ", ".join(thin)])
	var lanes := {}
	for l in art.lanes:
		lanes["%s-%s" % [l["a"], l["b"]]] = true
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://maps/art/%s_art.json" % ID))
	var land_pairs := {}
	for pr in meta["landAdjacency"]:
		land_pairs["%s|%s" % pr] = true
	var missing: Array = []
	for t in map.territory_ids():
		for n in (map.get_territory(t) as Types.TerritoryDef).adjacent:
			if t < n and not land_pairs.has("%s|%s" % [t, n]) and not lanes.has("%s-%s" % [t, n]):
				missing.append("%s-%s" % [t, n])
	report.call(missing.is_empty(), "every road is a border on the land or a crossing on the chart (%d borders, %d crossings)%s" % [land_pairs.size(), lanes.size(), "" if missing.is_empty() else " missing " + ", ".join(missing)])
	var imp: String = FileAccess.get_file_as_string("res://maps/art/%s_data.png.import" % ID)
	report.call(imp.contains("importer=\"keep\""), "its data texture imports as Keep File (exports carry the raw bytes)")
	var named := true
	for r in map.region_bonus.keys():
		named = named and art.regions.has(r)
	report.call(named, "every region has a place for its name")


func _wrap(report: Callable, map: Types.MapDef, art: RefCounted) -> void:
	## the Pacific wraps: each crossing over the seam is drawn as two halves, one from a land's coast to an edge
	## and one from the opposite edge, at the same height, to the other land's coast; a march aims off the edge
	var w: float = art.size.x
	var bad: Array = []
	for pr in WRAP:
		var halves: Array = []
		for l in art.lanes:
			if bool(l.get("wrap", false)) and ((l["a"] == pr[0] and l["b"] == pr[1]) or (l["a"] == pr[1] and l["b"] == pr[0])):
				halves.append(l)
		var ok: bool = halves.size() == 2 and map.is_adjacent(pr[0], pr[1]) and art.wraps_round(pr[0], pr[1]) and art.wraps_round(pr[1], pr[0])
		if ok:
			var edges: Array = []
			for h in halves:
				for p in [h["pa"], h["pb"]]:
					if p.x <= 0.5 or p.x >= w - 0.5:
						edges.append(p)
			ok = edges.size() == 2 and absf(edges[0].x - edges[1].x) > w - 1.0 and absf(edges[0].y - edges[1].y) < 1.0
		if ok:
			## aimed from either end, the other lies beyond the edge it leaves by, a map's width over
			var a: Vector2 = art.anchors[pr[0]]
			var b2: Vector2 = art.toward(pr[0], pr[1])
			var a2: Vector2 = art.toward(pr[1], pr[0])
			ok = (b2.x < 0.0 or b2.x > w) and (a2.x < 0.0 or a2.x > w) and a.distance_to(b2) < w * 0.5
		if not ok:
			bad.append("%s-%s" % pr)
	report.call(bad.is_empty(), "the Pacific wraps: Sandwich Islands to Japan and to the Philippines, Russian America to Kamchatka, Chile to New Zealand, each off one edge and on at the other%s" % ("" if bad.is_empty() else " (wrong: " + ", ".join(bad) + ")"))
	var straight := 0
	for l in art.lanes:
		if not bool(l.get("wrap", false)) and l["pa"].distance_to(l["pb"]) > w * 0.25:
			straight += 1
	report.call(straight == 0 and art.toward("france", "spain") == art.anchors["spain"], "no other crossing runs across the map, and a road that doesn't wrap aims at its land")
	var none := true
	for mid in OTHERS:
		var a3: RefCounted = MapArt.load_for(mid)
		none = none and a3 != null and a3.wraps.is_empty()
	report.call(none, "no other map wraps, so their charts are as they were")


func _deal(report: Callable, map: Types.MapDef) -> void:
	var w: Types.World = Setup.deal_two_player(map, 11, true)
	var neutral := 0
	for t in map.territory_ids():
		if w.get_territory(t).owner == Income.NEUTRAL_ID:
			neutral += 1
	report.call(MapLib.player_territory_ids(w, "red").size() == 14 and MapLib.player_territory_ids(w, "blue").size() == 14 and neutral == 20,
		"a duel's deal: fourteen lands each, twenty neutral")
	report.call(Setup.draft_quota(map, 2) == 14 and Setup.draft_quota(map, 3) == 16 and Setup.draft_quota(map, 4) == 12
		and Setup.draft_quota(map, 5) == 9 and Setup.draft_quota(map, 6) == 8, "lands claimed in turn: 14 each at 2 seats, 16 at 3, 12 at 4, 9 at 5, 8 at 6")


func _wars(report: Callable) -> void:
	## Standard, as a new game plays it, at 2, 4 and 6 seats: every round legal, conserved and told truly by its
	## report, and the whole war replayed from its sheets to the same hash (a sixth seat's id is any id: the engine
	## takes it)
	for spec in [[["general", "veteran"], 27, true], [["general", "hask", "quill", "veteran"], 28, true],
			[["veteran", "recruit", "general", "hask", "quill", "varek"], 29, false]]:
		var m: Types.MapDef = _standard()
		var seats: Array = []
		for k in (spec[0] as Array).size():
			seats.append({"id": Setup.SEAT_IDS[k] if k < Setup.SEAT_IDS.size() else "white", "name": spec[0][k], "ai": spec[0][k]})
		var r: Dictionary = Autoplay.play(m, seats, int(spec[1]), 0, bool(spec[2]))
		var w: Types.World = Types.World.from_dict(r["setup"])
		var ok := true
		var hashes_ok := true
		for k in (r["sheets"] as Array).size():
			var sheets: Array = []
			for dd in r["sheets"][k]:
				sheets.append(Types.Sheet.from_dict(dd))
			var res: Dictionary = Resolve.resolve_round(w, m, sheets, int(spec[1]))
			if not _view_agrees(w, res) or not _conserved(w, res):
				ok = false
			w = res["world"]
			if k < (r["maneuvers"] as Array).size() and not (r["maneuvers"][k] as Dictionary).is_empty():
				load("res://engine/maneuver.gd").apply(w, m, r["maneuvers"][k])
			if k < (r["hashes"] as Array).size() and Hash.world_hash(w) != str(r["hashes"][k]):
				hashes_ok = false
		report.call(r["ok"] and ok and hashes_ok and Hash.world_hash(w) == Hash.world_hash(r["world"]),
			"a %d-seat war (%s): %d rounds legal, conserved, its report true, replayed round by round to the same hash %s" % [seats.size(),
			"claimed in turn" if spec[2] else "dealt", int(r["roundsPlayed"]), " ".join(r["violations"])])


func _standard() -> Types.MapDef:
	var m: Types.MapDef = Types.MapDef.from_file(PATH)
	m.battle = Combat.MODE_VOLLEYS
	m.maneuvers = true
	m.wild_cards = false
	m.scramble = true
	m.dig_cap = 3
	m.rules = 24
	m.fire_line = true
	m.capitals = true
	m.fortune = true
	m.levee = 3
	return m


func _session(report: Callable, tree: SceneTree) -> void:
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.new_game({"map": PATH, "seed": 11, "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": ""},
		{"id": "blue", "name": "Varek", "kind": "ai", "ai": "varek"},
		{"id": "green", "name": "Quill", "kind": "ai", "ai": "quill"}]})
	report.call(s.map.id == ID and s.map.rules >= 24 and s.map.capitals, "a new war boots on the Globe, under the newest rules (%d), with capitals" % s.map.rules)
	s.queue_free()


func _conserved(before: Types.World, result: Dictionary) -> bool:
	var evs: Array = result["events"]
	return MapLib.sum_armies(result["world"]) == MapLib.sum_armies(before) + Bot._placed_added(evs) + Bot._entrenched_added(evs) - Bot._combat_deaths(evs)


func _view_agrees(before: Types.World, result: Dictionary) -> bool:
	var seen: Types.World = ViewEvents.apply_through(before, result["events"], (result["events"] as Array).size() - 1)
	var real: Types.World = result["world"]
	for t in real.territories.keys():
		var a: Types.TerritoryState = real.get_territory(t)
		var b: Types.TerritoryState = seen.get_territory(t)
		if a.owner != b.owner or a.armies != b.armies or a.garrison != b.garrison:
			return false
	for pid in real.players.keys():
		if str(real.players[pid].capital) != str(seen.players[pid].capital):
			return false
	return true
