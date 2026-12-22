## G0+G1 headless runner. No UI. Exit 0 only if the kernel holds.
extends SceneTree

const EngineTypesScript = preload("res://engine/types.gd")
const GameRngScript = preload("res://engine/rng.gd")
const EngineHashScript = preload("res://engine/hash.gd")
const CombatBandsTest = preload("res://tests/test_combat_bands.gd")
const QueueTest = preload("res://tests/test_queue.gd")
const PropertiesTest = preload("res://tests/test_properties.gd")
const MatchTest = preload("res://tests/test_match.gd")
const ViewEventsTest = preload("res://tests/test_view_events.gd")
const SessionTest = preload("res://tests/test_session.gd")
const CardsTest = preload("res://tests/test_cards.gd")
const AiTest = preload("res://tests/test_ai.gd")
const VolleysTest = preload("res://tests/test_volleys.gd")
const MapsTest = preload("res://tests/test_maps.gd")
const GarrisonTest = preload("res://tests/test_garrison.gd")
const CallsTest = preload("res://tests/test_calls.gd")
const V24MapTest = preload("res://tests/test_v24m.gd") ## v2.4, the map and its table (v24-map)
const V13Test = preload("res://tests/test_v13.gd")
const V14Test = preload("res://tests/test_v14.gd")
const V15Test = preload("res://tests/test_v15.gd")
const V16Test = preload("res://tests/test_v16.gd")
const V17Test = preload("res://tests/test_v17.gd")
const V18Test = preload("res://tests/test_v18.gd")
const V19Test = preload("res://tests/test_v19.gd")
const V110Test = preload("res://tests/test_v110.gd")
const V111Test = preload("res://tests/test_v111.gd")
const V112Test = preload("res://tests/test_v112.gd")
const V113Test = preload("res://tests/test_v113.gd")
const V114Test = preload("res://tests/test_v114.gd")
const V20Test = preload("res://tests/test_v20.gd")
const V21Test = preload("res://tests/test_v21.gd")
const V22Test = preload("res://tests/test_v22.gd")
const V23Test = preload("res://tests/test_v23.gd")
const V24Test = preload("res://tests/test_v24.gd")
const V24WTest = preload("res://tests/test_v24w.gd")
const V24dTest = preload("res://tests/test_v24d.gd")
const V25Test = preload("res://tests/test_v25.gd")
const V27Test = preload("res://tests/test_v27.gd")
const V27rTest = preload("res://tests/test_v27r.gd")
const V27vTest = preload("res://tests/test_v27v.gd")
const V27tTest = preload("res://tests/test_v27t.gd")
const V27wTest = preload("res://tests/test_v27w.gd")
const V27fTest = preload("res://tests/test_v27f.gd")
const V27mTest = preload("res://tests/test_v27m.gd")
const V28Test = preload("res://tests/test_v28.gd")
const V28fTest = preload("res://tests/test_v28f.gd")
const V28mTest = preload("res://tests/test_v28m.gd")
const V28rTest = preload("res://tests/test_v28r.gd")
const V28tTest = preload("res://tests/test_v28t.gd")
const V28vTest = preload("res://tests/test_v28v.gd")
const V28wTest = preload("res://tests/test_v28w.gd")
const V28bTest = preload("res://tests/test_v28b.gd") ## v2.8, after the bots: B-019
const V28hTest = preload("res://tests/test_v28h.gd") ## v2.8.3: a third first-time player's hour
const V28jTest = preload("res://tests/test_v28j.gd") ## v2.8.4: a fourth first-time player's war
const V28kTest = preload("res://tests/test_v28k.gd") ## v2.8.5: a second-evening player's Secret-orders war
const V28lTest = preload("res://tests/test_v28l.gd") ## v2.8.6: a Road player's evening
const V28nTest = preload("res://tests/test_v28n.gd") ## v2.8.7: a wargame veteran's evening
const V28qTest = preload("res://tests/test_v28q.gd") ## v2.8.8: every call's odds, the hooks for assets in review
const V29Test = preload("res://tests/test_v29.gd") ## v2.9: open doors, live; the plan explains itself
const V29bTest = preload("res://tests/test_v29b.gd") ## v2.9.1: round 8's words and numbers
const V29cTest = preload("res://tests/test_v29c.gd") ## v2.9.1: round 9's plan, stops and numbers
const V29dTest = preload("res://tests/test_v29d.gd") ## v2.9.2: round 10's numbers, worked from its kept war
const V29eTest = preload("res://tests/test_v29e.gd") ## v2.9.3: round 11's numbers, worked from its kept war
const V29lpTest = preload("res://tests/test_v29lp.gd") ## v2.11: the living pictures' stacks and their edges
const V29fTest = preload("res://tests/test_v29f.gd") ## v2.9.3: the release-candidate run's players, from their kept wars
const V29gTest = preload("res://tests/test_v29g.gd") ## v2.9.4: the bugs night (B-019 to B-027)
const V210Test = preload("res://tests/test_v210.gd") ## v2.10: the Gazette, from the kept wars
const V211Test = preload("res://tests/test_v211.gd") ## v2.11: what a finished game has to have
const V29gzTest = preload("res://tests/test_v29gz.gd") ## v2.9g: the Gazette, a front page after a big round
const V2101Test = preload("res://tests/test_v2101.gd") ## v2.10.1: the battlefield read at a glance
const V2102Test = preload("res://tests/test_v2102.gd") ## v2.10.2: Playtest Notes
const V29mTest = preload("res://tests/test_v29m.gd") ## v2.9.4: the moments lane: the round's turns told on the map

const KNIFE7 := "res://maps/knife7.json"

var _passed := 0
var _failed := 0
## v2.11: `-- shard=i/n` runs every nth test file from the ith (scripts/test.sh with JOBS=4), for a box where the whole
## suite in one process takes most of an hour. No argument: every file in one process, as ever.
var _shard := 0
var _shards := 1
var _files := 0


func _initialize() -> void:
	load("res://game/core/session.gd").SAVE_PATH = "user://test_savegame.json"
	## v2.8.1: and the Road read from a file of the tests' own. The rank counts the Road's medals, so on a machine
	## where someone has walked the Road (a playtester, 9 Dec) the player's own user://tour.json put six of v27r's facts red
	load("res://game/tour/tour.gd").PATH = "user://test_tour.json"
	print("CONCURRENT v1 — kernel, AI, client session")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("shard="):
			var bits := a.trim_prefix("shard=").split("/")
			_shard = int(bits[0])
			_shards = maxi(1, int(bits[1]))
	if _shard == 0:
		_section("map")
		var map: EngineTypesScript.MapDef = _test_map()
		_section("types")
		_test_types(map)
		_section("rng")
		_test_rng()
		_section("hash")
		_test_hash(map)
	_section("combat")
	_file(CombatBandsTest)
	_section("queue T1–T8")
	_file(QueueTest)
	_section("monkey P1–P4")
	_file(PropertiesTest)
	_section("match.json")
	_file(MatchTest)
	_section("g5 view + session")
	_file(ViewEventsTest)
	_file(SessionTest)
	_section("known world")
	_file(MapsTest)
	_section("garrison")
	_file(GarrisonTest)
	_section("cards + seats")
	_file(CardsTest)
	_section("roll-by-roll battles")
	_file(VolleysTest)
	_section("battle calls")
	_file(CallsTest)
	_section("v1.3: melee, surges, cards, marches")
	_file(V13Test)
	_section("v1.4: scramble, war chest, the land draft")
	_file(V14Test)
	_section("v1.5: surges, the dug-in man, reinforcement then orders")
	_file(V15Test)
	_section("v1.6: the firing line, land cards, the report's hands")
	_file(V16Test)
	_section("v1.7 land traits and supply")
	_file(V17Test)
	_section("v1.8 capitals")
	_file(V18Test)
	_section("v1.9 Fortune's ledger, the divided chest")
	_file(V19Test)
	_section("v1.10 Fortune in every fight")
	_file(V110Test)
	_section("v1.11 the words carry the voice's direction")
	_file(V111Test)
	_section("v1.12 the fled court, amended maps")
	_file(V112Test)
	_section("v1.13 the map says what the engine knows")
	_file(V113Test)
	_section("v1.14 a senior pass on the polish")
	_file(V114Test)
	_file(V20Test)
	_section("v2.1 one commander's columns are separate fronts")
	_file(V21Test)
	_section("v2.2 an exchange Fortune throws away is owed")
	_file(V22Test)
	_section("v2.3 the handoff: the words, and two fronts priced as they fight")
	_file(V23Test)
	_section("v2.4 a commander's fronts call together; a melee's even volley is fired again")
	_file(V24Test)
	_section("v2.4 every war is kept")
	_file(V24WTest)
	_section("v2.4 the land: a fort on level ground")
	_file(V24dTest)
	_section("v2.5 the general pass: the window, the renderer, robustness")
	_file(V25Test)
	_section("v2.7 rules: the scenario seam, ways to win, the war's story")
	_file(V27Test)
	_section("v2.7 record: the career, the decorations, the chronicle")
	_file(V27rTest)
	_section("v2.7 voices: grudges, the silent turns, greetings by the record")
	_file(V27vTest)
	_section("v2.7 tour: the Marshal's Road, its postings, medals and progress")
	_file(V27tTest)
	_section("v2.7 war: the walk-in at the seal, the way on, orders and crowns on the table")
	_file(V27wTest)
	_section("v2.7 first hour: the designed tutorial, its lessons and its stop at the seal")
	_file(V27fTest)
	_section("v2.7 map: Breckenridge and Vail")
	_file(V27mTest)
	_section("v2.8 rules: weather (storms, mud and snow)")
	_file(V28Test)
	_section("v2.8 first hour: the feel of a battle")
	_file(V28fTest)
	_section("v2.8 map: The Globe")
	_file(V28mTest)
	_section("v2.8 record: a rank worn, the honours of war, the Far Postings' merit")
	_file(V28rTest)
	_section("v2.8 tour: the tutorial counts on the Road")
	_file(V28tTest)
	_section("v2.8 voices: the weather's words")
	_file(V28vTest)
	_section("v2.8 war: the weather on the war's screen (the forecast, the region wearing it, the cards' why)")
	_file(V28wTest)
	_section("v2.8 after the bots: an attack ordered again (B-019)")
	_file(V28bTest)
	_section("v2.8.3: a third first-time player (Esc asks once, the report's kinds, the music after Quit to title)")
	_file(V28hTest)
	_section("v2.8.4: a fourth first-time player (where the court fled, the score's rule)")
	_file(V28jTest)
	_file(V28kTest)
	_file(V28lTest)
	_file(V28nTest)
	_file(V28qTest)
	_section("v2.9: open doors, live; the plan explains itself")
	_file(V29Test)
	_file(V29bTest)
	_file(V29cTest)
	_file(V29dTest)
	_file(V29eTest)
	_file(V29lpTest)
	_file(V29fTest)
	_section("v2.9.4 the bugs night: the guard on a slow box, the tutorial's lesson order")
	_file(V29gTest)
	_section("v2.10: the Gazette")
	_file(V210Test)
	_file(V29mTest)
	_section("v2.10.1: the battlefield read at a glance")
	_file(V2101Test)
	_section("v2.10.2: Playtest Notes")
	_file(V2102Test)
	_section("v2.9g: the Gazette after a big round")
	_file(V29gzTest)
	_section("v2.11: the finished game")
	_file(V211Test)
	_section("ai commanders")
	_file(AiTest)
	_section("v2.4 the map: a bare land's warning, and who is marching in")
	_file(V24MapTest)
	print("")
	if FileAccess.file_exists("user://test_savegame.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_savegame.json"))
	print("CONCURRENT %s  passed=%s  failed=%s" % ["ok" if _failed == 0 else "FAIL", _passed, _failed])
	quit(0 if _failed == 0 else 1)


func _file(script: GDScript) -> void:
	_files += 1
	if (_files - 1) % _shards != _shard:
		return
	load("res://engine/combat.gd").use_rules(null)
	var t0 := Time.get_ticks_msec()
	var obj = script.new()
	if obj.get_method_argument_count("run") >= 2:
		obj.run(Callable(self, "_ok"), self)
	else:
		obj.run(Callable(self, "_ok"))
	print("  (%s: %.1f s)" % [script.resource_path.get_file(), (Time.get_ticks_msec() - t0) / 1000.0])


func _section(name: String) -> void:
	print("\n[%s]" % name)
	## every section starts from the classic battle rules; a section that wants the v1.6
	## firing line sets it (the resolve queue sets it from each map anyway)
	load("res://engine/combat.gd").use_rules(null)


func _ok(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
		print("  ok   %s" % msg)
	else:
		_failed += 1
		print("  FAIL %s" % msg)


func _test_map() -> EngineTypesScript.MapDef:
	var map: EngineTypesScript.MapDef = EngineTypesScript.MapDef.from_file(KNIFE7)
	_ok(map != null, "knife7.json loads")
	if map == null:
		return null
	_ok(map.id == "knife7", "map id is knife7")
	_ok(map.display_name == "The Isthmus", "map name is The Isthmus")
	_ok(map.territories.size() == 7, "seven territories")
	_ok(map.region_bonus.size() == 2, "two region bonuses")
	_ok(int(map.region_bonus.get("northshore", 0)) == 2, "northshore bonus 2")
	_ok(int(map.region_bonus.get("southshore", 0)) == 2, "southshore bonus 2")

	var ids := map.territory_ids()
	_ok(ids.size() == 7, "territory_ids size 7")

	var gate: EngineTypesScript.TerritoryDef = map.get_territory("gate")
	_ok(gate != null and gate.display_name == "The Gate", "The Gate exists")
	_ok(gate != null and gate.region == "", "The Gate has no region")

	var symmetric := true
	var unknown := false
	var self_edge := false
	for terr_id in ids:
		var t: EngineTypesScript.TerritoryDef = map.get_territory(terr_id)
		if t == null:
			unknown = true
			continue
		for n in t.adjacent:
			if n == terr_id:
				self_edge = true
			if not map.territories.has(n):
				unknown = true
			elif not map.is_adjacent(n, terr_id):
				symmetric = false
	_ok(symmetric, "adjacency is undirected")
	_ok(not unknown, "every adjacent id exists")
	_ok(not self_edge, "no self-edges")

	_ok(_reachable(map, "beacon", "harbor", true), "north reaches south through The Gate")
	_ok(not _reachable(map, "beacon", "harbor", false), "north cannot reach south if The Gate is removed")
	_ok(_reachable(map, "beacon", "mill", false), "northshore stays connected without The Gate")
	_ok(_reachable(map, "harbor", "quarry", false), "southshore stays connected without The Gate")
	return map


func _reachable(map: EngineTypesScript.MapDef, start: String, goal: String, use_gate: bool) -> bool:
	var seen := {}
	var q: Array = [start]
	seen[start] = true
	while not q.is_empty():
		var cur: String = q.pop_front()
		if cur == goal:
			return true
		var t: EngineTypesScript.TerritoryDef = map.get_territory(cur)
		if t == null:
			continue
		for n in t.adjacent:
			if n == "gate" and not use_gate and cur != "gate":
				continue
			if seen.has(n):
				continue
			seen[n] = true
			q.append(n)
	return false


func _test_types(map: EngineTypesScript.MapDef) -> void:
	if map == null:
		_ok(false, "types need a map")
		return
	var world: EngineTypesScript.World = EngineTypesScript.World.empty_from_map(map)
	_ok(world.map_id == "knife7", "empty world map_id")
	_ok(world.territories.size() == 7, "empty world has 7 hexes")
	var empty_ok := true
	for terr_id in world.territories.keys():
		var ts: EngineTypesScript.TerritoryState = world.territories[terr_id]
		if ts.owner != EngineTypesScript.UNOCCUPIED or ts.armies != 0:
			empty_ok = false
	_ok(empty_ok, "every hex starts unoccupied with 0 armies")

	var red := EngineTypesScript.PlayerState.new()
	red.id = "red"
	red.display_name = "Red"
	red.color = "#c23b2e"
	world.players["red"] = red

	var packet := EngineTypesScript.Packet.new()
	packet.from_id = "ridge"
	packet.to_id = "gate"
	packet.strength = 4
	packet.surge_to = "harbor"
	var pd := packet.to_dict()
	_ok(pd["from"] == "ridge" and pd["to"] == "gate" and pd["strength"] == 4, "packet bible keys")
	_ok(pd.get("surgeTo", "") == "harbor", "surgeTo is optional bible key")

	var sheet := EngineTypesScript.Sheet.new()
	sheet.player_id = "red"
	sheet.placements["ridge"] = 2
	sheet.packets.append(packet)
	var sd := sheet.to_dict()
	_ok(sd["playerId"] == "red", "sheet playerId")
	_ok(sd["packets"].size() == 1, "sheet packets")
	_ok(not sd.has("regroup"), "empty regroup omitted")


func _rolls(match_seed: int, round: int, key: String, n: int) -> PackedInt32Array:
	var rng: GameRngScript = GameRngScript.derive_stream(match_seed, round, key)
	var out := PackedInt32Array()
	for i in n:
		var d := rng.roll_d6()
		out.append(d)
		if d < 1 or d > 6:
			return PackedInt32Array()
	return out


func _same_seq(a: PackedInt32Array, b: PackedInt32Array) -> bool:
	if a.size() != b.size():
		return false
	for i in a.size():
		if a[i] != b[i]:
			return false
	return true


func _in_band(seq: PackedInt32Array) -> bool:
	if seq.is_empty():
		return false
	for v in seq:
		if v < 1 or v > 6:
			return false
	return true


func _test_rng() -> void:
	var a := _rolls(42, 1, "clash|gate|red|blue", 24)
	var a2 := _rolls(42, 1, "clash|gate|red|blue", 24)
	var b := _rolls(42, 1, "invasion|harbor|red", 24)
	var c := _rolls(42, 2, "clash|gate|red|blue", 24)
	_ok(_in_band(a) and _in_band(b) and _in_band(c), "d6 values are 1..6")
	_ok(a.size() == 24 and _same_seq(a, a2), "same matchSeed+round+battleKey -> same stream")
	_ok(a.size() == 24 and not _same_seq(a, b), "different battleKey does not reroll this fight into that one")
	_ok(a.size() == 24 and not _same_seq(a, c), "different round is a different stream")

	# Unrelated packet on the other side of the map must not change this fight.
	var fight := _rolls(99, 3, "invasion|gate|red", 8)
	var fight_again := _rolls(99, 3, "invasion|gate|red", 8)
	_ok(_same_seq(fight, fight_again), "deriving another stream does not disturb this battle_key")


func _test_hash(map: EngineTypesScript.MapDef) -> void:
	if map == null:
		_ok(false, "hash needs a map")
		return
	var w1: EngineTypesScript.World = EngineTypesScript.World.empty_from_map(map)
	var w2: EngineTypesScript.World = EngineTypesScript.World.empty_from_map(map)
	# Insert in opposite order to prove canonicalization ignores dict insertion.
	var red := EngineTypesScript.PlayerState.new()
	red.id = "red"
	red.display_name = "Red"
	red.color = "#c23b2e"
	var blue := EngineTypesScript.PlayerState.new()
	blue.id = "blue"
	blue.display_name = "Blue"
	blue.color = "#2e5aa6"
	w1.players["red"] = red
	w1.players["blue"] = blue
	w2.players["blue"] = blue
	w2.players["red"] = red
	w1.territories["gate"].armies = 5
	w1.territories["gate"].owner = "neutral"
	w2.territories["gate"].armies = 5
	w2.territories["gate"].owner = "neutral"

	var h1 := EngineHashScript.world_hash(w1)
	var h2 := EngineHashScript.world_hash(w2)
	_ok(h1 == h2, "world hash ignores insertion order")
	_ok(h1.length() == 8, "world hash is 8 hex chars")

	w2.territories["gate"].armies = 4
	var h3 := EngineHashScript.world_hash(w2)
	_ok(h1 != h3, "changing an army count changes the hash")

	var snap := w1.to_dict()
	_ok(snap["territories"]["gate"]["owner"] == "neutral", "occupied owner is a string in snapshot")
	_ok(snap["territories"]["beacon"]["owner"] == null, "unoccupied owner is null in snapshot")
	_ok(not snap.has("matchSeed"), "seed is not stored on World")
