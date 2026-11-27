## v2.8 (rules 25): weather, a table rule (engine/weather.gd, docs/v28/rules.md). Never a surprise: the sky is a
## pure function of the map, the match seed and the round, shown while a round is planned with the next one's
## forecast. A storm closes the sea crossings touching its region; mud holds every border into its region to a
## pass's six; snow lets no surge into its lands. Off in Standard and every preset, so a war without it
## resolves under rules 25 exactly as under 24, and every war before v2.8 replays untouched.
extends RefCounted

const Types := preload("res://engine/types.gd")
const H := preload("res://tests/harness.gd")
const Combat := preload("res://engine/combat.gd")
const Resolve := preload("res://engine/resolve.gd")
const MapLib := preload("res://engine/map.gd")
const Hash := preload("res://engine/hash.gd")
const Bot := preload("res://engine/bot.gd")
const Autoplay := preload("res://engine/autoplay.gd")
const Maneuver := preload("res://engine/maneuver.gd")
const Validate := preload("res://engine/validate.gd")
const Weather := preload("res://engine/weather.gd")
const Rules := preload("res://game/core/rules.gd")
const ViewEvents := preload("res://game/view_events.gd")
const Session := preload("res://game/core/session.gd")

const BRAINS := ["general", "veteran", "recruit", "hask", "quill"]
const IDS := ["red", "blue", "green", "gold", "purple"]
const MAPS := ["known24", "ring26", "world30", "isles24", "marches18", "alps23"]

var _save_was := ""


func run(report: Callable, tree: SceneTree) -> void:
	_save_was = Session.SAVE_PATH
	Session.SAVE_PATH = "user://test_v28_save_%d.json" % OS.get_process_id()
	_gate(report)
	_sky(report)
	_storm(report)
	_mud(report)
	_snow(report)
	_event(report)
	_whole_wars(report)
	_session_weather(report, tree)
	_table_rule(report)
	Session.new().clear_save()
	Session.SAVE_PATH = _save_was
	Combat.use_rules(null)


# ---------------------------------------------------------------- helpers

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
	return true


func _war_map(id: String, rules: int = 25, weather: bool = true, seed: int = 2801) -> Types.MapDef:
	var m: Types.MapDef = Types.MapDef.from_file("res://maps/%s.json" % id)
	m.battle = Combat.MODE_VOLLEYS
	m.scramble = true
	m.maneuvers = true
	m.dig_cap = 3
	m.rules = rules
	m.fire_line = true
	m.capitals = true
	m.fortune = true
	m.levee = 3
	m.weather = weather
	m.weather_seed = seed
	return m


func _seats(n: int) -> Array:
	var out: Array = []
	for k in n:
		out.append({"id": IDS[k], "name": BRAINS[k], "ai": BRAINS[k]})
	return out


func _find(m: Types.MapDef, kind: String, ok: Callable = Callable()) -> Dictionary:
	## the first round (and its region) with this weather, where `ok` (region) agrees
	for r in range(1, 600):
		for w in Weather.at(m, r):
			if str(w["kind"]) == kind and (not ok.is_valid() or bool(ok.call(str(w["region"])))):
				return {"round": r, "region": str(w["region"])}
	return {}


func _clear_round(m: Types.MapDef, regions: Array) -> int:
	## a round whose weather touches none of these regions
	for r in range(1, 600):
		var hit := false
		for w in Weather.at(m, r):
			if regions.has(str(w["region"])):
				hit = true
		if not hit:
			return r
	return 0


func _in(m: Types.MapDef, region: String) -> Array:
	var out: Array = []
	for t in m.territory_ids():
		if Weather.region_of(m, t) == region:
			out.append(str(t))
	return out


func _lane_of(m: Types.MapDef, region: String) -> Array:
	## a drawn sea crossing with an end in this region: [in the region, across the sea]
	var keys: Array = Weather.lanes_of(m).keys()
	keys.sort()
	for k in keys:
		var p: PackedStringArray = str(k).split("|")
		if not m.is_adjacent(p[0], p[1]):
			continue
		if Weather.region_of(m, p[0]) == region:
			return [p[0], p[1]]
		if Weather.region_of(m, p[1]) == region:
			return [p[1], p[0]]
	return []


func _errs(w: Types.World, m: Types.MapDef, sheet: Types.Sheet) -> String:
	return " ".join(Validate.validate_sheet(w, m, sheet))


# ---------------------------------------------------------------- the gate

func _gate(report: Callable) -> void:
	var off: Types.MapDef = _war_map("known24", 25, false)
	var old: Types.MapDef = _war_map("known24", 24, true)
	var on: Types.MapDef = _war_map("known24", 25, true)
	var none := true
	for r in range(1, 40):
		none = none and Weather.at(off, r).is_empty() and Weather.at(old, r).is_empty()
	report.call(none and not Weather.on(off) and not Weather.on(old) and Weather.on(on) and not Weather.at(on, 1).is_empty(),
		"the weather is off without the table's switch, and under rules 24 whatever the switch says; on, round 1 has weather")
	## a war without weather resolves under rules 25 exactly as under 24, round for round
	for id in ["known24", "ring26"]:
		var r24: Dictionary = Autoplay.play(_war_map(id, 24, false), _seats(4), 2811, 0, true)
		var r25: Dictionary = Autoplay.play(_war_map(id, 25, false), _seats(4), 2811, 0, true)
		## ...and the switch is nothing under rules 24: an old save that somehow carried it replays as it was
		var r24w: Dictionary = Autoplay.play(_war_map(id, 24, true), _seats(4), 2811, 0, true)
		report.call(r24["ok"] and r25["ok"] and r24w["ok"] and str(r24["hashes"]) == str(r25["hashes"]) and str(r24["hashes"]) == str(r24w["hashes"]),
			"%s: a war without weather under rules 25 is the rules 24 war, every round's world (%d rounds), and the switch does nothing under 24" % [id, (r24["hashes"] as Array).size()])


# ---------------------------------------------------------------- the sky

func _sky(report: Callable) -> void:
	var fits := true
	var one := true
	var pure := true
	var bad: Array = []
	var seen := {}
	for id in MAPS:
		for seed in [11, 12, 13, 14, 15, 16, 17, 18]:
			var m: Types.MapDef = _war_map(id, 25, true, seed)
			for r in range(1, 16):
				var sky: Array = Weather.at(m, r)
				one = one and sky.size() == 1
				pure = pure and str(sky) == str(Weather.at(m, r))
				for w in sky:
					var region: String = str(w["region"])
					var kind: String = str(w["kind"])
					seen[kind] = int(seen.get(kind, 0)) + 1
					var ground: String = str(m.region_terrain.get(region, "grass"))
					var ok: bool = Weather.fits(m, region).has(kind)
					if kind == Weather.STORM:
						ok = ok and not _lane_of(m, region).is_empty()
					elif kind == Weather.MUD:
						ok = ok and Weather.MUD_GROUND.has(ground)
					elif kind == Weather.SNOW:
						ok = ok and Weather.SNOW_GROUND.has(ground)
					if not ok and bad.size() < 4:
						bad.append("%s r%d %s %s (%s)" % [id, r, region, kind, ground])
					fits = fits and ok
	report.call(fits and one and pure, "every map, 8 seeds, 15 rounds: one region a round, the same every time it is asked, and the weather fits the ground (storms only where a sea lane touches, mud on open ground, snow in the mountains) %s" % str(bad))
	report.call(int(seen.get("storm", 0)) > 0 and int(seen.get("mud", 0)) > 0 and int(seen.get("snow", 0)) > 0,
		"all three kinds fall across the maps (%s)" % str(seen))
	## the seed decides it: two wars on one map see different skies, and the next round is known now
	var a: Types.MapDef = _war_map("known24", 25, true, 101)
	var b: Types.MapDef = _war_map("known24", 25, true, 102)
	var differ := false
	for r in range(1, 12):
		differ = differ or str(Weather.at(a, r)) != str(Weather.at(b, r))
	report.call(differ, "two match seeds give two skies over the same map")
	## no snow in a war without surges: it would do nothing
	var still: Types.MapDef = _war_map("known24", 25, true, 101)
	still.surges = false
	var snowless := true
	for r in range(1, 200):
		for w in Weather.at(still, r):
			snowless = snowless and str(w["kind"]) != Weather.SNOW
	report.call(snowless, "a war without surges has no snow")
	## the words
	var mid: Dictionary = {"region": "midsea", "kind": "storm"}
	report.call(Weather.word("mud") == "Mud" and Weather.line(a, mid).begins_with("Storm over ") and Weather.rule_text("snow") != "",
		"the words: %s; %s" % [Weather.line(a, mid), Weather.rule_text("storm")])


# ---------------------------------------------------------------- storm

func _storm(report: Callable) -> void:
	var m: Types.MapDef = _war_map("known24")
	var found: Dictionary = _find(m, Weather.STORM)
	if found.is_empty():
		report.call(false, "a storm falls on the Known World within 600 rounds")
		return
	var lane: Array = _lane_of(m, str(found["region"]))
	var a: String = str(lane[0])
	var b: String = str(lane[1])
	var calm: int = _clear_round(m, [Weather.region_of(m, a), Weather.region_of(m, b)])
	var w: Types.World = H.paint(m, {a: ["red", 8], b: ["blue", 3]})
	w.round = int(found["round"])
	var e_storm: String = _errs(w, m, H.sheet("red", [H.pkt(a, b, 3)]))
	var e_back: String = _errs(w, m, H.sheet("blue", [H.pkt(b, a, 2)]))
	var wc: Types.World = w.clone()
	wc.round = calm
	var e_calm: String = _errs(wc, m, H.sheet("red", [H.pkt(a, b, 3)]))
	report.call(Weather.closed(m, w.round, a, b) and Weather.closed(m, w.round, b, a) and e_storm.contains("storm") and e_back.contains("storm") and e_calm == "",
		"a storm over %s closes the sea between %s and %s both ways in round %d (%s), and the same attack goes in calm round %d" % [found["region"], a, b, w.round, e_storm, calm])
	## a land border in the stormed region stays open
	var land := ""
	for n in MapLib.neighbors(m, a):
		if not Weather.sea_lane(m, a, str(n)):
			land = str(n)
			break
	report.call(land == "" or not Weather.closed(m, w.round, a, land), "a land border out of %s stays open in the storm (%s)" % [a, land])
	## the regroup after the battles marches under the coming round's sky: no march across a stormy sea
	var wr: Types.World = H.paint(m, {a: ["red", 8], b: ["red", 3]})
	wr.round = int(found["round"])
	var e_move: String = " ".join(Maneuver.validate(wr, m, "red", [{"from": a, "to": b, "n": 2}]))
	wr.round = calm
	var e_move2: String = " ".join(Maneuver.validate(wr, m, "red", [{"from": a, "to": b, "n": 2}]))
	report.call(e_move.contains("storm") and e_move2 == "", "no regroup march across the stormy sea (%s), and it marches in calm weather" % e_move)
	## nor a surge across it
	var mid := ""
	for n in MapLib.neighbors(m, a):
		if str(n) != b and not Weather.sea_lane(m, a, str(n)):
			mid = str(n)
			break
	if mid != "":
		var ws: Types.World = H.paint(m, {mid: ["red", 9], a: ["blue", 1], b: ["blue", 1]})
		ws.round = int(found["round"])
		var e_surge: String = _errs(ws, m, H.sheet("red", [H.pkt(mid, a, 6, b)]))
		report.call(e_surge.contains("storm"), "no surge from %s across the stormy sea to %s (%s)" % [a, b, e_surge])


# ---------------------------------------------------------------- mud

func _mud(report: Callable) -> void:
	var m: Types.MapDef = _war_map("known24")
	var found: Dictionary = _find(m, Weather.MUD)
	if found.is_empty():
		report.call(false, "mud falls on the Known World within 600 rounds")
		return
	var t := ""
	var s := ""
	for x in _in(m, str(found["region"])):
		if MapLib.has_trait(m, x, "pass"):
			continue
		for n in MapLib.neighbors(m, x):
			if not Weather.closed(m, int(found["round"]), str(n), x):
				t = x
				s = str(n)
				break
		if t != "":
			break
	var w: Types.World = H.paint(m, {s: ["red", 14], t: ["blue", 2]})
	w.round = int(found["round"])
	var calm: int = _clear_round(m, [str(found["region"])])
	var e7: String = _errs(w, m, H.sheet("red", [H.pkt(s, t, 7)]))
	var e6: String = _errs(w, m, H.sheet("red", [H.pkt(s, t, 6)]))
	var wc: Types.World = w.clone()
	wc.round = calm
	var e7c: String = _errs(wc, m, H.sheet("red", [H.pkt(s, t, 7)]))
	report.call(MapLib.column_cap(m, t, w.round) == 6 and MapLib.column_cap(m, t) == 0 and MapLib.column_cap(m, t, calm) == 0
		and e7 != "" and e6 == "" and e7c == "",
		"mud in %s (round %d): %s holds six from %s like a pass (seven: %s), and takes seven in calm round %d" % [found["region"], w.round, t, s, e7, calm])
	## the reserves join no deeper than the column, as through a pass: six from the road in, all told
	var room: int = Resolve._column_room(m, w.round, t, PackedStringArray([s]), 6)
	var room_calm: int = Resolve._column_room(m, calm, t, PackedStringArray([s]), 6)
	report.call(room == 0 and room_calm == -1, "a column of six into the mud has no room for reserves (%d); on firm ground no limit (%d)" % [room, room_calm])


# ---------------------------------------------------------------- snow

func _snow(report: Callable) -> void:
	var m: Types.MapDef = _war_map("known24")
	var found: Dictionary = _find(m, Weather.SNOW)
	if found.is_empty():
		report.call(false, "snow falls on the Known World's mountains within 600 rounds")
		return
	var r: int = int(found["round"])
	var t := ""
	var d := ""
	var s := ""
	for x in _in(m, str(found["region"])):
		for n in MapLib.neighbors(m, x):
			for n2 in MapLib.neighbors(m, str(n)):
				if str(n2) != x and not Weather.closed(m, r, str(n2), str(n)) and not Weather.closed(m, r, str(n), x) and MapLib.column_cap(m, str(n), r) == 0:
					t = x
					d = str(n)
					s = str(n2)
					break
			if t != "":
				break
		if t != "":
			break
	var w: Types.World = H.paint(m, {s: ["red", 10], d: ["blue", 1], t: ["blue", 1]})
	w.round = r
	var sheet: Types.Sheet = H.sheet("red", [H.pkt(s, d, 5, t)])
	sheet.surges[d] = t
	var e: String = _errs(w, m, sheet)
	var calm: int = _clear_round(m, [str(found["region"])])
	var wc: Types.World = w.clone()
	wc.round = calm
	var ec: String = _errs(wc, m, sheet)
	## an attack into the snow still goes; only the surge stops
	var e_into: String = _errs(w, m, H.sheet("red", [H.pkt(s, d, 5)])) if Weather.region_of(m, d) != str(found["region"]) else ""
	report.call(Weather.no_surge(m, r, t) and e.contains("snow") and ec == "" and e_into == "",
		"snow on %s (round %d): no surge from %s into %s (%s); it surges in calm round %d" % [found["region"], r, d, t, e, calm])


# ---------------------------------------------------------------- the report

func _event(report: Callable) -> void:
	var m: Types.MapDef = _war_map("known24")
	var w: Types.World = H.paint(m, {"firth": ["red", 4], "silk": ["blue", 4]})
	w.round = 3
	var res: Dictionary = H.resolve(w, m, [H.sheet("red"), H.sheet("blue")])
	var evs: Array = res["events"]
	var first: Dictionary = evs[0] if not evs.is_empty() else {}
	report.call(str(first.get("kind", "")) == Types.EVENT_WEATHER and int(first.get("round", 0)) == 3 and str(first.get("weather", [])) == str(Weather.at(m, 3))
		and H.all_of(evs, Types.EVENT_WEATHER).size() == 1 and _conserved(w, res) and _view_agrees(w, res),
		"the round's weather is its first event, once, naming what applied (%s); conserved, the report agreeing" % str(first.get("weather", [])))
	var off: Types.MapDef = _war_map("known24", 25, false)
	var res2: Dictionary = H.resolve(w, off, [H.sheet("red"), H.sheet("blue")])
	report.call(H.index_of_kind(res2["events"], Types.EVENT_WEATHER) < 0 and str(Hash.world_hash(res2["world"])) == str(Hash.world_hash(res["world"])),
		"without weather there is no weather event, and an idle round's world is the same")
	report.call(ViewEvents.caption(first).contains("weather"), "the report's caption: %s" % ViewEvents.caption(first))


# ---------------------------------------------------------------- whole wars

func _whole_wars(report: Callable) -> void:
	var ai_script: GDScript = load("res://engine/ai.gd")
	var moved := 0
	for g in [["known24", 2821, 4], ["ring26", 2822, 4], ["world30", 2823, 3], ["isles24", 2824, 3]]:
		var id: String = str(g[0])
		var seed: int = int(g[1])
		var m: Types.MapDef = _war_map(id, 25, true, 0)
		var repairs_was: int = ai_script.repairs
		var r: Dictionary = Autoplay.play(m, _seats(int(g[2])), seed, 0, true)
		var repaired: int = ai_script.repairs - repairs_was
		var clear: Dictionary = Autoplay.play(_war_map(id, 25, false), _seats(int(g[2])), seed, 0, true)
		if str(clear["hashes"]) != str(r["hashes"]):
			moved += 1
		## replay it from its sheets: the same world every round, conserved, the report agreeing, and every
		## order one the weather allowed
		var mr: Types.MapDef = _war_map(id, 25, true, seed)
		var w: Types.World = Types.World.from_dict(r["setup"])
		var same := true
		var books := true
		var obeyed := true
		var told := 0
		for k in (r["sheets"] as Array).size():
			var sheets: Array = []
			for dd in r["sheets"][k]:
				var sh: Types.Sheet = Types.Sheet.from_dict(dd)
				for raw in sh.packets:
					var p: Types.Packet = raw
					if Weather.closed(mr, w.round, p.from_id, p.to_id) or (p.surge_to != "" and (Weather.closed(mr, w.round, p.to_id, p.surge_to) or Weather.no_surge(mr, w.round, p.surge_to))):
						obeyed = false
					var col: int = MapLib.column_cap(mr, p.to_id, w.round)
					if col > 0 and p.strength > col:
						obeyed = false
				sheets.append(sh)
			var res: Dictionary = Resolve.resolve_round(w, mr, sheets, seed)
			books = books and res["errors"].is_empty() and _conserved(w, res) and _view_agrees(w, res)
			told += H.all_of(res["events"], Types.EVENT_WEATHER).size()
			var moves_ok := true
			w = res["world"]
			if k < (r["maneuvers"] as Array).size() and not (r["maneuvers"][k] as Dictionary).is_empty():
				for pid in (r["maneuvers"][k] as Dictionary).keys():
					for mv in r["maneuvers"][k][pid]:
						if Weather.closed(mr, w.round, str(mv["from"]), str(mv["to"])):
							moves_ok = false
				Maneuver.apply(w, mr, r["maneuvers"][k])
			obeyed = obeyed and moves_ok
			same = same and Hash.world_hash(w) == str(r["hashes"][k])
		var n: int = (r["sheets"] as Array).size()
		report.call(r["ok"] and (r["violations"] as Array).is_empty() and repaired == 0 and obeyed,
			"%s, %d commanders, with weather: the AI orders nothing the weather forbids, in battle or in the regroup (%d rounds, %d sheets repaired)" % [id, int(g[2]), n, repaired])
		report.call(same and books and told == n,
			"%s: the weather war replays from its sheets to the same world every round, conserved, the report agreeing, one weather event a round (%d of %d)" % [id, told, n])
	report.call(moved >= 3, "the weather changes the war: %d of 4 wars end differently with it on the same seeds" % moved)


# ---------------------------------------------------------------- the session

func _session_weather(report: Callable, tree: SceneTree) -> void:
	var base := {"map": "res://maps/known24.json", "seed": 2831, "length": "short", "deal": "random", "weather": true, "seats": [
		{"id": "red", "name": "Varek", "kind": "ai", "ai": "varek"}, {"id": "blue", "name": "Oren", "kind": "ai", "ai": "oren"}]}
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.new_game(base)
	var now: Array = s.weather_now()
	var nxt: Array = s.weather_next()
	var want_now: Array = Weather.at(s.map, s.world.round)
	report.call(s.weather_on() and s.map.rules == 25 and bool(s.config["weather"]) and now.size() == want_now.size()
		and str(now[0]["region"]) == str(want_now[0]["region"]) and str(now[0]["name"]) == str(s.map.region_names.get(str(want_now[0]["region"]), ""))
		and str(nxt[0]["kind"]) == str(Weather.at(s.map, s.world.round + 1)[0]["kind"]),
		"a new war with weather: rules 25, saved in its config, weather_now() is this round's sky by name (%s) and weather_next() the next round's (%s)" % [str(now), str(nxt)])
	s.save()
	s.queue_free()
	var again: Node = Session.new()
	again.instant = true
	tree.root.add_child(again)
	report.call(again.load_save() and again.weather_on() and again.map.weather_seed == 2831, "a saved war with weather loads with it, the sky read from its match seed")
	again.queue_free()
	## a save from before v2.8 has no such key: fair skies
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Session.SAVE_PATH))
	(d["config"] as Dictionary).erase("weather")
	d["config"]["rules"] = 24
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	var old: Node = Session.new()
	old.instant = true
	tree.root.add_child(old)
	report.call(old.load_save() and not old.weather_on() and old.weather_now().is_empty(), "a save from before v2.8 loads with fair skies")
	old.queue_free()
	var cfg: Dictionary = base.duplicate(true)
	cfg.erase("weather")
	var plain: Node = Session.new()
	plain.instant = true
	tree.root.add_child(plain)
	plain.new_game(cfg)
	report.call(not plain.weather_on() and plain.weather_now().is_empty() and plain.weather_next().is_empty() and plain.map.rules == 25,
		"a new war without the switch has no weather (rules 25)")
	plain.queue_free()


# ---------------------------------------------------------------- the table's rule

func _table_rule(report: Callable) -> void:
	var r: Dictionary = Rules.rule("weather")
	var presets_fair := true
	for p in Rules.PRESET_ORDER:
		presets_fair = presets_fair and (Rules.PRESETS[p] as Dictionary).get("weather", null) == false
	var std: Dictionary = Rules.values_of("standard")
	var kept: Dictionary = std.duplicate()
	kept.erase("weather") ## rules remembered from before v2.8
	var wet: Dictionary = std.duplicate()
	wet["weather"] = true
	report.call(not r.is_empty() and presets_fair and Rules.preset_of(std) == "standard" and Rules.preset_of(kept) == "standard"
		and Rules.preset_of(wet) == "custom" and Rules.summary(wet).contains("weather") and not Rules.summary(std).contains("weather"),
		"the Weather rule: off in every preset, rules kept from before it still read Standard, on it is Custom (%s)" % Rules.summary(wet))
