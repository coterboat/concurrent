## v2.7 (map lane): Breckenridge and Vail, the seventh map. Its graph is sound and fair by construction (four
## valleys alike round the Divide's passes), its traits stand where docs/v27/map.md says, its art agrees with
## its rules, a whole war on it replays to its hash at 2 and 4 seats, a session boots on it, and its alpine
## land is its own (no other map's art asks for one, so their land is drawn as before).
##   $G --headless --path . --script res://tools/test_one.gd -- tests/test_v27m.gd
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
const Terrain := preload("res://game/world3d/terrain.gd")

const PATH := "res://maps/alps23.json"
const VALLEYS := ["gore", "tenmile", "eagle", "blue"] ## NW, NE, SW, SE
## (ids, fixed whatever the names: the draft's tie-breaks follow their order. Two read differently now: the NE
## valley's pass `fremontpass` is Searle Pass, the south pass over the top `boreaspass` is Fremont Pass)
const STAIRS := ["shrinepass", "fremontpass", "tennesseepass", "hoosierpass"]
const FORTS := ["rivaridge", "mountroyal", "battlemountain", "imperialbowl"]
const ROOF := ["vailpass", "camphale", "boreaspass"] ## the road over the top, north to south
const TOP := "divide" ## their region
const CAMP := "camphale" ## the middle of the road, held by a neutral in a duel
const MAPS := ["knife7", "marches18", "known24", "isles24", "ring26", "world30"]


func run(report: Callable, tree: SceneTree) -> void:
	var map: Types.MapDef = Types.MapDef.from_file(PATH)
	report.call(map != null and map.id == "alps23" and map.display_name != "", "Breckenridge and Vail loads (%s)" % (map.display_name if map else "none"))
	if map == null:
		return
	_names(report, map)
	_graph(report, map)
	_traits(report, map)
	_art(report, map)
	_deal(report, map)
	_wars(report)
	_session(report, tree)
	_land(report, map)
	Combat.use_rules(null)


func _names(report: Callable, map: Types.MapDef) -> void:
	## Alex's names: where he and his dad ski. Vail and Breckenridge are two of the four home towns, at the far
	## ends of opposite valleys, Vail to the north-west as on the real ground; a duel's capitals are drafted, so
	## no land is a fixed start
	var art: RefCounted = MapArt.load_for("alps23")
	var vail: Types.TerritoryDef = map.get_territory("vail")
	var breck: Types.TerritoryDef = map.get_territory("breckenridge")
	var ok: bool = map.display_name == "Breckenridge and Vail" and vail != null and breck != null
	if ok:
		var va: Vector2 = art.anchors["vail"]
		var ba: Vector2 = art.anchors["breckenridge"]
		ok = vail.region == VALLEYS[0] and breck.region == VALLEYS[3] and va.x < ba.x and va.y < ba.y
		ok = ok and map.is_adjacent("vail", "shrinepass") and map.is_adjacent("breckenridge", "hoosierpass")
	report.call(ok, "named for Breckenridge and Vail: Vail at the head of Gore Creek, Breckenridge of the Blue River, across the map from each other, Vail to the north-west")
	var real := true
	for id in map.territory_ids():
		var td: Types.TerritoryDef = map.get_territory(id)
		if td.has_trait("pass") and id != CAMP and not td.display_name.ends_with(" Pass"):
			real = false
	report.call(real, "every pass but Camp Hale says so in its name")
	_ground(report, map, art)


func _ground(report: Callable, map: Types.MapDef, art: RefCounted) -> void:
	## The names sit as on the real ground (Alex and his dad ski there, so they'll see it): by name, who borders
	## whom and which way is north and east, so a rename can't put a pass back where it isn't. (A fresh-eyes walk
	## found Boreas Pass where Fremont Pass is, and Fremont Pass between Vail Pass and Copper, 11-26.)
	var by_name := {}
	for id in map.territory_ids():
		by_name[(map.get_territory(id) as Types.TerritoryDef).display_name] = id
	var wrong: Array = []
	var want: Array = [
		["Vail Pass", "Shrine Pass"], ["Vail Pass", "Searle Pass"], ["Vail Pass", "Camp Hale"], ["Camp Hale", "Fremont Pass"],
		["Searle Pass", "Copper Mountain"], ["Copper Mountain", "Officers Gulch"], ["Officers Gulch", "Frisco"], ["Frisco", "Dillon"],
		["Fremont Pass", "Tennessee Pass"], ["Fremont Pass", "Hoosier Pass"], ["Hoosier Pass", "Breckenridge"], ["Breckenridge", "Peak 8"],
		["Peak 8", "Imperial Bowl"], ["Tennessee Pass", "Red Cliff"], ["Red Cliff", "Minturn"], ["Minturn", "Battle Mountain"],
		["Minturn", "Beaver Creek"], ["Beaver Creek", "Lionshead"], ["Lionshead", "Vail"], ["Vail", "Shrine Pass"],
		["Back Bowls", "Riva Ridge"]]
	for pr in want:
		if not by_name.has(pr[0]) or not by_name.has(pr[1]) or not map.is_adjacent(by_name[pr[0]], by_name[pr[1]]):
			wrong.append("%s-%s" % pr)
	var at := func(nm: String) -> Vector2: return art.anchors[by_name[nm]] if by_name.has(nm) else Vector2(-1, -1)
	## west to east along the south: Tennessee, Fremont, Hoosier; up the Eagle, Minturn north of Red Cliff; Lionshead
	## at Vail's west end; Searle Pass between Vail Pass and Copper; Fremont Pass south of Copper
	var order: bool = at.call("Tennessee Pass").x < at.call("Fremont Pass").x and at.call("Fremont Pass").x < at.call("Hoosier Pass").x
	order = order and at.call("Minturn").y < at.call("Red Cliff").y and at.call("Lionshead").x < at.call("Vail").x
	order = order and at.call("Vail Pass").x < at.call("Searle Pass").x and at.call("Searle Pass").x < at.call("Copper Mountain").x
	order = order and at.call("Copper Mountain").y < at.call("Fremont Pass").y
	report.call(wrong.is_empty() and order and not by_name.has("Boreas Pass"),
		"the names sit as on the real ground: Fremont Pass between Tennessee and Hoosier, Searle Pass up from Copper, Minturn then Red Cliff up the Eagle, Lionshead towards Beaver Creek; no Boreas Pass (%s)" % (", ".join(wrong) if wrong else "every border right"))


func _graph(report: Callable, map: Types.MapDef) -> void:
	report.call(map.territories.size() == 23 and map.region_bonus.size() == 5, "23 lands in 5 regions (%d, %d)" % [map.territories.size(), map.region_bonus.size()])
	var sum := 0
	var sizes := {}
	for r in map.region_bonus.keys():
		var n: int = MapLib.region_members(map, str(r)).size()
		sizes[r] = n
		sum += n
	var every_land_in_one := true
	for t in map.territory_ids():
		if not map.region_bonus.has((map.get_territory(t) as Types.TerritoryDef).region):
			every_land_in_one = false
	report.call(sum == 23 and every_land_in_one and int(sizes.get(TOP, 0)) == 3 and VALLEYS.all(func(v): return int(sizes.get(v, 0)) == 5),
		"the regions sum to the map: the Divide 3, four valleys of 5, every land in one (%s)" % str(sizes))
	report.call(int(map.region_bonus[TOP]) == 2 and VALLEYS.all(func(v): return int(map.region_bonus[v]) == 3), "the Divide pays 2, every valley 3")
	report.call(map.min_players == 2 and map.max_players == 4 and Setup.pool_for(map, 2) == 26 and Setup.pool_for(map, 3) == 22 and Setup.pool_for(map, 4) == 18,
		"for 2 to 4 commanders, pools 26 / 22 / 18")
	var undirected := true
	var known := true
	var no_self := true
	for t in map.territory_ids():
		for n in (map.get_territory(t) as Types.TerritoryDef).adjacent:
			if not map.territories.has(n):
				known = false
			elif not map.is_adjacent(n, t):
				undirected = false
			if n == t:
				no_self = false
	report.call(undirected and known and no_self, "every road runs both ways, to a land that exists, never to itself")
	## every land reachable from every other
	var seen := {CAMP: true}
	var q: Array = [CAMP]
	while not q.is_empty():
		var c: String = q.pop_front()
		for n in MapLib.neighbors(map, c):
			if not seen.has(n):
				seen[n] = true
				q.append(n)
	report.call(seen.size() == 23, "every land can be reached (%d of 23)" % seen.size())
	## the four valleys are one valley: the same shape, the same traits, the same ways up
	var shapes := {}
	for v in VALLEYS:
		var shape: Array = []
		for t in MapLib.region_members(map, v):
			var td: Types.TerritoryDef = map.get_territory(t)
			var inside := 0
			var roof := 0
			var out := 0
			for n in td.adjacent:
				var nr: String = (map.get_territory(n) as Types.TerritoryDef).region
				if nr == v:
					inside += 1
				elif nr == TOP:
					roof += 1
				else:
					out += 1
			shape.append("%d/%d/%d/%s" % [inside, roof, out, ",".join(td.traits)])
		shape.sort()
		shapes[v] = "|".join(shape)
	report.call(shapes.values().all(func(s): return s == shapes[VALLEYS[0]]), "the four valleys are the same valley (%s)" % shapes[VALLEYS[0]])
	## and each touches the Divide at one pass only, and one other valley only, across its lake
	var touch_ok := true
	for v in VALLEYS:
		var cols := {}
		var others := {}
		for t in MapLib.region_members(map, v):
			for n in MapLib.neighbors(map, t):
				var nr: String = (map.get_territory(n) as Types.TerritoryDef).region
				if nr == TOP:
					cols[n] = true
				elif nr != v:
					others[nr] = true
		touch_ok = touch_ok and cols.size() == 1 and others.size() == 1 and not cols.has(CAMP)
	report.call(touch_ok, "each valley climbs to one pass over the top (never straight to Camp Hale), and meets one other valley, across its lake")


func _traits(report: Callable, map: Types.MapDef) -> void:
	var passes: Array = Array(MapLib.trait_ids(map, "pass"))
	var forts: Array = Array(MapLib.trait_ids(map, "fort"))
	var want_p: Array = STAIRS + ROOF
	want_p.sort()
	var want_f: Array = FORTS.duplicate()
	want_f.sort()
	report.call(passes == want_p, "the passes: each valley's own and the three over the top (%s)" % ", ".join(passes))
	report.call(forts == want_f, "the fortresses: Riva Ridge, Mount Royal, Battle Mountain, Imperial Bowl (%s)" % ", ".join(forts))
	report.call(MapLib.trait_ids(map, "port").is_empty() and map.supply and map.fort_bonus == 1 and map.pass_cap == 6,
		"no ports; supply on; a fortress fires one more, a pass takes six at a time")
	report.call(Array(MapLib.neighbors(map, CAMP)) == ["boreaspass", "vailpass"], "Camp Hale is reached only from Vail Pass and Fremont Pass")
	var forts_up := true
	for i in 4:
		var col: String = ROOF[0] if i < 2 else ROOF[2]
		forts_up = forts_up and map.is_adjacent(FORTS[i], col) and map.is_adjacent(STAIRS[i], col)
	report.call(forts_up, "every fortress and every valley's pass looks up at its pass over the top (Vail Pass, Fremont Pass)")
	report.call(map.is_adjacent("backbowls", "beavercreek") and map.is_adjacent("frisco", "dillon"), "the lake crossings: Lionshead to Beaver Creek, Frisco to Dillon")
	report.call(map.pin_neutral == CAMP and map.neutral_armies == 5 and map.neutral_leftover and map.neutral_leftover_armies == 2 and map.deal_each == 5,
		"a duel: Camp Hale held by a neutral five, five lands each, the rest neutral twos")
	report.call(map.amendments.is_empty(), "no amendments: it plays as drawn under every rules version")


func _art(report: Callable, map: Types.MapDef) -> void:
	var art: RefCounted = MapArt.load_for("alps23")
	report.call(art != null and art.data_image != null, "its art loads (the data texture read raw)")
	if art == null:
		return
	var order: Array = Array(art.order)
	order.sort()
	report.call(order == Array(map.territory_ids()) and art.anchors.size() == 23, "the art knows every land, and only those")
	var hits := 0
	var deep := true
	for t in map.territory_ids():
		if art.territory_at(art.anchors[t]) == t:
			hits += 1
		deep = deep and float(art.depth[t]) >= 28.0
	report.call(hits == 23 and deep, "every land's token stands on its own land, with room round it (%d of 23)" % hits)
	var lanes: Array = []
	for l in art.lanes:
		lanes.append("%s-%s" % [l["a"], l["b"]])
	lanes.sort()
	report.call(lanes == ["backbowls-beavercreek", "dillon-frisco"], "the chart draws two crossings, the lakes' (%s)" % ", ".join(lanes))
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://maps/art/alps23_art.json"))
	var land_pairs := {}
	for pr in meta["landAdjacency"]:
		land_pairs["%s|%s" % pr] = true
	var all_drawn := true
	for t in map.territory_ids():
		for n in (map.get_territory(t) as Types.TerritoryDef).adjacent:
			if t < n and not land_pairs.has("%s|%s" % [t, n]) and not lanes.has("%s-%s" % [t, n]):
				all_drawn = false
	report.call(all_drawn and land_pairs.size() == 38, "every road is a border on the land or a crossing on the chart (%d borders)" % land_pairs.size())
	## CLAUDE.md: a map's data texture must import as Keep File, or it is missing from every exported build
	var imp: String = FileAccess.get_file_as_string("res://maps/art/alps23_data.png.import")
	report.call(imp.contains("importer=\"keep\""), "its data texture imports as Keep File (exports carry the raw bytes)")
	for r in map.region_bonus.keys():
		if not art.regions.has(r):
			report.call(false, "every region has a place for its name (%s has none)" % r)
			return
	report.call(true, "every region has a place for its name")


func _deal(report: Callable, map: Types.MapDef) -> void:
	var w: Types.World = Setup.deal_two_player(map, 11, true)
	var neutral_twos := 0
	for t in map.territory_ids():
		var ts: Types.TerritoryState = w.get_territory(t)
		if ts.owner == Income.NEUTRAL_ID and t != CAMP and ts.armies == 2:
			neutral_twos += 1
	report.call(w.get_territory(CAMP).owner == Income.NEUTRAL_ID and w.get_territory(CAMP).armies == 5
		and MapLib.player_territory_ids(w, "red").size() == 5 and MapLib.player_territory_ids(w, "blue").size() == 5 and neutral_twos == 12,
		"a duel's deal: Camp Hale a neutral five, five lands each, twelve neutral twos")
	report.call(Setup.draft_quota(map, 2) == 5 and Setup.draft_quota(map, 3) == 7 and Setup.draft_quota(map, 4) == 5,
		"lands claimed in turn: 5 each at 2 seats, 7 at 3, 5 at 4")
	var w4: Types.World = Setup.deal(map, [{"id": "red"}, {"id": "blue"}, {"id": "green"}, {"id": "gold"}], 7)
	var each := true
	for pid in ["red", "blue", "green", "gold"]:
		each = each and MapLib.player_territory_ids(w4, pid).size() == 5
	report.call(each, "four commanders are dealt five lands each")


func _wars(report: Callable) -> void:
	## Standard, as a new game plays it (session.gd _apply_length), at 2 and 4 seats: every round legal,
	## conserved and told truly by its report, and the whole war replayed from its sheets to the same hash
	for spec in [[["general", "veteran"], 27, true], [["general", "hask", "quill", "veteran"], 28, true], [["veteran", "recruit", "general"], 29, false]]:
		var m: Types.MapDef = _standard()
		var seats: Array = []
		for k in (spec[0] as Array).size():
			seats.append({"id": Setup.SEAT_IDS[k], "name": spec[0][k], "ai": spec[0][k]})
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
	m.rules = 23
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
		{"id": "blue", "name": "Varek", "kind": "ai", "ai": "varek"}]})
	report.call(s.map.id == "alps23" and s.map.rules >= 23 and s.map.capitals and s.map.supply, "a new war boots on Breckenridge and Vail, under the newest rules (%d), with capitals and supply" % s.map.rules)
	report.call(s.world.get_territory(CAMP).owner == Income.NEUTRAL_ID, "...and in a duel Camp Hale starts neutral")
	s.queue_free()


func _land(report: Callable, map: Types.MapDef) -> void:
	var art: RefCounted = MapArt.load_for("alps23")
	report.call(bool(art.look.get("glacier", false)) and float(art.look.get("alpine", 0.0)) > 0.0 and float(art.look.get("snowLine", 0.0)) > 0.0,
		"its art asks for an alpine land: snow, pines, glacier lakes (%s)" % str(art.look))
	var others := true
	for mid in MAPS:
		var a2: RefCounted = MapArt.load_for(mid)
		others = others and a2 != null and (a2.look as Dictionary).is_empty()
	report.call(others, "no other map's art asks for a look of its own, so their land is drawn as it was")
	var t: RefCounted = Terrain.build(art, map, 3)
	var snow_line: float = float(art.look["snowLine"])
	var above := 0
	for v in t.heights:
		if v > snow_line:
			above += 1
	var share: float = float(above) / float(t.heights.size())
	var stage_hi := 0.0
	var stage_lo := 1.0e9
	for id in map.territory_ids():
		var h: float = t.height_at(art.anchors[id])
		stage_hi = maxf(stage_hi, h)
		stage_lo = minf(stage_lo, h)
	report.call(t.alpine > 0.0 and share > 0.03 and share < 0.45, "the land climbs to peaks above the snow line (%.0f%% of it), built in %d ms" % [share * 100.0, t.millis])
	report.call(t.height_at(art.anchors[CAMP]) > t.height_at(art.anchors["lionshead"]) + 20.0,
		"Camp Hale stands high over the valleys (%.0f, the Back Bowls' floor %.0f)" % [t.height_at(art.anchors[CAMP]), t.height_at(art.anchors["lionshead"])])
	report.call(stage_hi < snow_line + 40.0 and stage_lo >= 1.0, "every land's battlefield is a stage the armies can stand on (%.0f to %.0f)" % [stage_lo, stage_hi])
	var m2: Types.MapDef = Types.MapDef.from_file("res://maps/marches18.json")
	var t2: RefCounted = Terrain.build(MapArt.load_for("marches18"), m2, 3)
	report.call(t2.alpine == 0.0, "the Marches' land is not alpine")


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
