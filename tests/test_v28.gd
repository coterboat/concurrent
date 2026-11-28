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
const Ai := preload("res://engine/ai.gd")
const Rng := preload("res://engine/rng.gd")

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
	_charge_gate(report)
	_charge_odds(report)
	_charge_battle(report)
	_charge_doctrine(report)
	_charge_wars(report)
	_charge_session(report, tree)
	_one_border(report)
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
	var sky: Array = Weather.at(m, 3)
	var told: Array = first.get("weather", [])
	report.call(str(first.get("kind", "")) == Types.EVENT_WEATHER and int(first.get("round", 0)) == 3 and told.size() == sky.size()
		and str(told[0]["region"]) == str(sky[0]["region"]) and str(told[0]["kind"]) == str(sky[0]["kind"]) and str(told[0]["line"]) == Weather.line(m, sky[0])
		and H.all_of(evs, Types.EVENT_WEATHER).size() == 1 and _conserved(w, res) and _view_agrees(w, res),
		"the round's weather is its first event, once, naming what applied (%s); conserved, the report agreeing" % str(first.get("weather", [])))
	var off: Types.MapDef = _war_map("known24", 25, false)
	var res2: Dictionary = H.resolve(w, off, [H.sheet("red"), H.sheet("blue")])
	report.call(H.index_of_kind(res2["events"], Types.EVENT_WEATHER) < 0 and str(Hash.world_hash(res2["world"])) == str(Hash.world_hash(res["world"])),
		"without weather there is no weather event, and an idle round's world is the same")
	report.call(ViewEvents.caption(first).contains(Weather.line(m, sky[0])), "the report's caption says what the plate says: %s" % ViewEvents.caption(first))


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
				var borders := {}
				for raw in sh.packets:
					var p: Types.Packet = raw
					if borders.has(p.from_id + "|" + p.to_id):
						obeyed = false ## (RV-012: the AI writes one order a border)
					borders[p.from_id + "|" + p.to_id] = true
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
		if p != "foul_weather":
			presets_fair = presets_fair and (Rules.PRESETS[p] as Dictionary).get("weather", null) == false
	## Foul Weather is Standard with the weather, nothing else
	var foul: Dictionary = Rules.values_of("foul_weather")
	var same := true
	for k in Rules.values_of("standard").keys():
		if k != "weather":
			same = same and foul.get(k) == Rules.values_of("standard")[k]
	report.call(same and foul.get("weather") == true and Rules.preset_of(foul) == "foul_weather" and Rules.PRESET_NAMES.has("foul_weather"),
		"Foul Weather is Standard's war with the weather on, and reads as itself (%s)" % str(Rules.PRESET_NAMES.get("foul_weather", "")))
	var std: Dictionary = Rules.values_of("standard")
	var kept: Dictionary = std.duplicate()
	kept.erase("weather") ## rules remembered from before v2.8
	var wet: Dictionary = std.duplicate()
	wet["weather"] = true
	var wet_capitals: Dictionary = Rules.values_of("capital_war")
	wet_capitals["weather"] = true
	report.call(not r.is_empty() and presets_fair and Rules.preset_of(std) == "standard" and Rules.preset_of(kept) == "standard"
		and Rules.preset_of(wet) == "foul_weather" and Rules.preset_of(wet_capitals) == "custom" and Rules.summary(wet).contains("weather") and not Rules.summary(std).contains("weather"),
		"the Weather rule: off in every other preset, rules kept from before it still read Standard, Standard with it is Foul Weather and a Capital war with it Custom (%s)" % Rules.summary(wet))


# ================================================================ v2.8 the Charge (rules 25, the table's "charge")

func _charge_map(id: String = "known24", rules: int = 25, charge: bool = true) -> Types.MapDef:
	var m: Types.MapDef = _war_map(id, rules, false)
	m.charge = charge
	m.fortune = false ## (no Fortune pause in the way of the call)
	m.capitals = false
	return m


func _pair(m: Types.MapDef) -> Array:
	## two neighbouring lands on open ground (no fortress, no pass): [from, to]
	for t in m.territory_ids():
		if MapLib.has_trait(m, t, "fort") or MapLib.has_trait(m, t, "pass"):
			continue
		for n in MapLib.neighbors(m, t):
			if not MapLib.has_trait(m, str(n), "fort") and not MapLib.has_trait(m, str(n), "pass"):
				return [str(t), str(n)]
	return []


func _charge_gate(report: Callable) -> void:
	var on: Types.MapDef = _charge_map()
	var off: Types.MapDef = _charge_map("known24", 25, false)
	var old: Types.MapDef = _charge_map("known24", 24, true)
	var one: Types.MapDef = _charge_map()
	one.battle = Combat.MODE_DECISIVE
	report.call(Combat.charge_on(on) and not Combat.charge_on(off) and not Combat.charge_on(old) and not Combat.charge_on(one)
		and Combat.stances_for(on).size() == 5 and Combat.stances_for(on).has(Combat.STANCE_CHARGE) and Combat.stances_for(off) == Combat.STANCES,
		"the Charge is the table's rule, from rules 25, in volley battles only; its standing order is offered only where it is played")
	## the switch does nothing under rules 24, and nothing with the rule off under 25: the same war every round
	var seats := [{"id": "red", "name": "hask", "ai": "hask"}, {"id": "blue", "name": "oren", "ai": "oren"}, {"id": "green", "name": "general", "ai": "general"}]
	var r24: Dictionary = Autoplay.play(_charge_map("known24", 24, false), seats, 2851, 0, true)
	var r24c: Dictionary = Autoplay.play(_charge_map("known24", 24, true), seats, 2851, 0, true)
	var r25: Dictionary = Autoplay.play(_charge_map("known24", 25, false), seats, 2851, 0, true)
	report.call(r24["ok"] and str(r24["hashes"]) == str(r24c["hashes"]) and str(r24["hashes"]) == str(r25["hashes"]),
		"Hask, Oren and a general: the same war, every round, under rules 24 with the switch on or off and under 25 with it off (%d rounds)" % (r24["hashes"] as Array).size())


func _charge_odds(report: Callable) -> void:
	var r57: float = Combat.charge_rate(5, 7)
	var r84: float = Combat.charge_rate(8, 4)
	var r67: float = Combat.charge_rate(6, 7)
	report.call(absf(r57 - 10.0 / 31.0) < 0.0001 and absf(r84 - 26.0 / 32.0) < 0.0001 and absf(r67 - 15.0 / 36.0) < 0.0001
		and Combat.charge_rate(6, 6, 1) < Combat.charge_rate(6, 6, 0) and absf(Combat.charge_rate(6, 6) - 0.5) < 0.0001
		and Combat.charge_rate(4, 16) == 0.0 and Combat.charge_rate(16, 4) == 1.0,
		"a charge's odds: men + two a pip, an even throw thrown again (5 v 7 %.0f%%, 8 v 4 %.0f%%, 6 v 7 %.0f%%); walls a pip for the defenders" % [r57 * 100, r84 * 100, r67 * 100])
	## the underdog's swing, the favourite's risk, against fighting it out with the firing line
	Combat.use_rules(_charge_map())
	var p57: float = Combat.volley_capture_rate(5, 7, true, 0)
	var p84: float = Combat.volley_capture_rate(8, 4, true, 0)
	report.call(r57 > p57 and r84 < p84, "the underdog's charge is the better chance (5 v 7: %.0f%% against %.0f%% fought out), the favourite's a risk (8 v 4: %.0f%% against %.0f%%)" % [r57 * 100, p57 * 100, r84 * 100, p84 * 100])


func _assault(m: Types.MapDef, a: int, d: int, calls: Array, live: Array = [], round: int = 2) -> Dictionary:
	var pr: Array = _pair(m)
	var w: Types.World = H.paint(m, {pr[0]: ["red", a + 1], pr[1]: ["blue", d]})
	w.round = round
	var sh: Types.Sheet = H.sheet("red", [H.pkt(pr[0], pr[1], a)])
	(sh.packets[0] as Types.Packet).stance = Combat.STANCE_HOLD
	if not calls.is_empty():
		sh.calls["invasion|%s|%s|%s" % [pr[1], "red", pr[0]]] = calls
	var res: Dictionary = Resolve.resolve_round(w, m, [sh, H.sheet("blue")], 2861, live)
	res["before"] = w
	res["pair"] = pr
	return res


func _charge_battle(report: Callable) -> void:
	var m: Types.MapDef = _charge_map()
	var res: Dictionary = _assault(m, 12, 12, [Combat.CALL_CHARGE])
	var ev: Dictionary = H.first(res["events"], Types.EVENT_INVASION)
	var c: Dictionary = Combat.charge_of(ev)
	var pr: Array = res["pair"]
	var w: Types.World = res["world"]
	var sums := false
	var held := false
	if not c.is_empty():
		var sa: int = int(c["a"]) + int(c["pip"]) * int(c["da"])
		var sd: int = int(c["d"]) + int(c["pip"]) * (int(c["db"]) + int(c["fort"]))
		sums = (sa > sd) == (str(c["w"]) == "a") and sa != sd and bool(c["carried"]) == (str(c["w"]) == "a") and str(c["by"]) == "red"
		if bool(c["carried"]):
			held = H.owner_of(w, pr[1]) == "red" and H.armies_of(w, pr[1]) == int(c["left"]) and int(c["left"]) == Combat.remaining_after_win(int(c["a"]), int(c["d"]))
		else:
			held = H.owner_of(w, pr[1]) == "blue" and H.armies_of(w, pr[1]) == int(c["left"]) and int(c["left"]) == Combat.remaining_after_win(int(c["d"]), int(c["a"]))
	report.call(not c.is_empty() and int(c.get("at", 0)) >= 3 and sums and held and bool(ev["attackerWon"]) == bool(c.get("carried", false))
		and str((ev["calls"] as Array)[-1].get("call", "")) == Combat.CALL_CHARGE and ev.has("luck") and _conserved(res["before"], res) and _view_agrees(res["before"], res),
		"a recorded charge settles the battle in one throw after the first exchange (%s); the land is the winner's with half the loser's men gone; luck kept; conserved, the report agreeing" % str(c))
	## the rule off: the same recorded call is a press, the battle fought out as if never called
	var off: Types.MapDef = _charge_map("known24", 25, false)
	var r_off: Dictionary = _assault(off, 12, 12, [Combat.CALL_CHARGE])
	var r_none: Dictionary = _assault(off, 12, 12, [])
	report.call(Combat.charge_of(H.first(r_off["events"], Types.EVENT_INVASION)).is_empty() and Hash.world_hash(r_off["world"]) == Hash.world_hash(r_none["world"]),
		"with the rule off a recorded charge is a press: the battle is fought out exactly as with no call")
	## mud or snow on the land attacked: no charge (the bayonets bog down)
	var wm: Types.MapDef = _charge_map()
	wm.weather = true
	wm.weather_seed = 2801
	var pr2: Array = _pair(wm)
	var region: String = Weather.region_of(wm, pr2[1])
	var muddy := 0
	var clear := 0
	for r in range(2, 400):
		var k: String = Weather.kind_in(wm, r, region)
		if muddy == 0 and (k == Weather.MUD or k == Weather.SNOW):
			muddy = r
		if clear == 0 and k == "" and not Weather.closed(wm, r, pr2[0], pr2[1]):
			clear = r
	var r_mud: Dictionary = _assault(wm, 6, 6, [Combat.CALL_CHARGE], [], muddy)
	var r_clear: Dictionary = _assault(wm, 6, 6, [Combat.CALL_CHARGE], [], clear)
	report.call(muddy > 0 and Weather.no_charge(wm, muddy, pr2[1]) and r_mud["errors"].is_empty() and Combat.charge_of(H.first(r_mud["events"], Types.EVENT_INVASION)).is_empty()
		and not Combat.charge_of(H.first(r_clear["events"], Types.EVENT_INVASION)).is_empty(),
		"no charge into mud or snow (round %d on %s), and the same charge goes in clear weather (round %d)" % [muddy, region, clear])
	## watched: the plate offers it, with its odds
	var r_live: Dictionary = _assault(m, 12, 12, [], ["red"])
	var pend: Dictionary = r_live.get("pending", {})
	var r_live_off: Dictionary = _assault(off, 12, 12, [], ["red"])
	report.call(bool(pend.get("charge", false)) and absf(float(pend.get("chargeOdds", 0.0)) - Combat.charge_rate(int(pend.get("a", 0)), int(pend.get("d", 0)), int(pend.get("fort", 0)))) < 0.0001
		and not bool((r_live_off.get("pending", {}) as Dictionary).get("charge", false)),
		"a watched battle's call offers the charge with its odds (%d v %d: %.0f%%); not with the rule off" % [int(pend.get("a", 0)), int(pend.get("d", 0)), float(pend.get("chargeOdds", 0.0)) * 100])


func _charge_doctrine(report: Callable) -> void:
	Combat.use_rules(_charge_map())
	var bold_ok := true
	var judgment_ok := true
	var never := true
	var charge_ok := true
	var all_in := true
	for a in range(2, 14):
		for d in range(2, 14):
			var c: float = Combat.charge_rate(a, d, 0)
			var p: float = Combat.volley_capture_rate(a, d, true, 0)
			bold_ok = bold_ok and (Combat.doctrine(Combat.STANCE_BOLD, a, d, 0, true, 0, true) == Combat.CALL_CHARGE) == (c > p)
			judgment_ok = judgment_ok and (Combat.doctrine(Combat.STANCE_JUDGMENT, a, d, 0, false, 0, true) == Combat.CALL_CHARGE) == (c >= p + 0.1 and c >= 0.25)
			charge_ok = charge_ok and (Combat.doctrine(Combat.STANCE_CHARGE, a, d, 0, true, 0, true) == Combat.CALL_CHARGE) == (c >= 0.33)
			never = never and Combat.doctrine(Combat.STANCE_CAREFUL, a, d, 0, true, 0, true) != Combat.CALL_CHARGE and Combat.doctrine(Combat.STANCE_HOLD, a, d, 3, true, 0, true) != Combat.CALL_CHARGE
			## and with no charge to call, every order is what it always was, and the Charge fights All in
			for st in Combat.STANCES:
				never = never and Combat.doctrine(st, a, d, 2, true, 0, false) != Combat.CALL_CHARGE
			all_in = all_in and Combat.doctrine(Combat.STANCE_CHARGE, a, d, 2, true, 0, false) == Combat.doctrine(Combat.STANCE_BOLD, a, d, 2, true, 0, false)
			all_in = all_in and Combat.fronts_doctrine(Combat.STANCE_CHARGE, [a, 3], d, [2, 0], true) == Combat.fronts_doctrine(Combat.STANCE_BOLD, [a, 3], d, [2, 0], true)
	report.call(bold_ok and judgment_ok and charge_ok and never,
		"the standing orders: the Charge charges at one chance in three, All in when the charge is the better chance, Officer's judgment when it is clearly better; Fall back if it turns and To the last man never")
	report.call(all_in, "where no charge can be called (a melee, mud, snow) the Charge's officers fight All in: its reserves thrown in, never falling back")
	## the commanders' tempers: Hask and Oren fight under the Charge where it is played, Quill never
	var m: Types.MapDef = _charge_map()
	var w: Types.World = Autoplay.play(_charge_map(), [{"id": "red", "name": "hask", "ai": "hask"}, {"id": "blue", "name": "quill", "ai": "quill"}], 2871, 2, true)["world"]
	w = w.clone()
	w.round = 1
	var stances := {}
	for pid in ["red", "blue"]:
		var prof: Dictionary = Ai.profile_for("hask" if pid == "red" else "quill")
		var sh: Types.Sheet = Ai.plan(w, m, pid, Rng.derive_stream(1, w.round, pid), prof)
		var st: Array = []
		for raw in sh.packets:
			st.append((raw as Types.Packet).stance)
		stances[pid] = st
	var off_sheet: Types.Sheet = Ai.plan(w, _charge_map("known24", 25, false), "red", Rng.derive_stream(1, w.round, "red"), Ai.profile_for("hask"))
	var off_st: Array = []
	for raw in off_sheet.packets:
		off_st.append((raw as Types.Packet).stance)
	var red_st: Array = stances["red"]
	var blue_st: Array = stances["blue"]
	report.call((red_st.is_empty() or (red_st.has(Combat.STANCE_CHARGE) and not red_st.has("bold"))) and not blue_st.has(Combat.STANCE_CHARGE) and not off_st.has(Combat.STANCE_CHARGE)
		and str(Ai.profile_for("oren").get("charge", "")) == Combat.STANCE_CHARGE and str(Ai.profile_for("hask").get("charge", "")) == Combat.STANCE_CHARGE,
		"Hask (and Oren) fight under the Charge where it is played (%s), Quill never (%s); with the rule off Hask is All in again (%s)" % [str(red_st), str(blue_st), str(off_st)])


func _charge_wars(report: Callable) -> void:
	var was: bool = Autoplay.keep_events
	Autoplay.keep_events = true
	var total := 0
	var moved := 0
	for g in [["known24", 2881, 4], ["ring26", 2882, 4], ["world30", 2883, 3]]:
		var id: String = str(g[0])
		var seed: int = int(g[1])
		var seats: Array = [{"id": "red", "name": "hask", "ai": "hask"}, {"id": "blue", "name": "general", "ai": "general"},
			{"id": "green", "name": "veteran", "ai": "veteran"}, {"id": "gold", "name": "ysolde", "ai": "ysolde"}].slice(0, int(g[2]))
		var mc: Types.MapDef = _charge_map(id)
		mc.fortune = true
		mc.weather = id == "world30" ## (and once with the weather)
		var r: Dictionary = Autoplay.play(mc, seats, seed, 0, true)
		var mo: Types.MapDef = _charge_map(id, 25, false)
		mo.fortune = true
		mo.weather = mc.weather
		var plain: Dictionary = Autoplay.play(mo, seats, seed, 0, true)
		if str(plain["hashes"]) != str(r["hashes"]):
			moved += 1
		var charges := 0
		for e in r.get("events", []):
			if (e as Dictionary).has("charge"):
				charges += 1
		total += charges
		## replay from the sheets
		var mr: Types.MapDef = _charge_map(id)
		mr.fortune = true
		mr.weather = mc.weather
		mr.weather_seed = seed
		var w: Types.World = Types.World.from_dict(r["setup"])
		var same := true
		var books := true
		for k in (r["sheets"] as Array).size():
			var sheets: Array = []
			for dd in r["sheets"][k]:
				sheets.append(Types.Sheet.from_dict(dd))
			var res: Dictionary = Resolve.resolve_round(w, mr, sheets, seed)
			books = books and res["errors"].is_empty() and _conserved(w, res) and _view_agrees(w, res)
			w = res["world"]
			if k < (r["maneuvers"] as Array).size() and not (r["maneuvers"][k] as Dictionary).is_empty():
				Maneuver.apply(w, mr, r["maneuvers"][k])
			same = same and Hash.world_hash(w) == str(r["hashes"][k])
		report.call(r["ok"] and (r["violations"] as Array).is_empty() and same and books,
			"%s, %d commanders, with charges%s: %d battles settled by a charge; the war replays from its sheets to the same world every round, conserved, the report agreeing" % [id, int(g[2]), " and weather" if mc.weather else "", charges])
	Autoplay.keep_events = was
	report.call(total > 0 and moved >= 2, "the commanders charge (%d charges in three wars), and it changes the war (%d of 3 end differently)" % [total, moved])


func _charge_session(report: Callable, tree: SceneTree) -> void:
	var base := {"map": "res://maps/known24.json", "seed": 2891, "length": "short", "deal": "random", "charge": true, "seats": [
		{"id": "red", "name": "Hask", "kind": "ai", "ai": "hask"}, {"id": "blue", "name": "Oren", "kind": "ai", "ai": "oren"}]}
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.new_game(base)
	var on: bool = s.charge_on() and bool(s.config["charge"])
	s.save()
	s.queue_free()
	var again: Node = Session.new()
	again.instant = true
	tree.root.add_child(again)
	var kept: bool = again.load_save() and again.charge_on()
	again.queue_free()
	var cfg: Dictionary = base.duplicate(true)
	cfg.erase("charge")
	var plain: Node = Session.new()
	plain.instant = true
	tree.root.add_child(plain)
	plain.new_game(cfg)
	var off: bool = not plain.charge_on()
	plain.queue_free()
	var std: Dictionary = Rules.values_of("standard")
	var with: Dictionary = std.duplicate()
	with["charge"] = true
	var kept_rules: Dictionary = std.duplicate()
	kept_rules.erase("charge")
	var fair := true
	for p in Rules.PRESET_ORDER:
		fair = fair and (Rules.PRESETS[p] as Dictionary).has("charge")
	report.call(on and kept and off and not Rules.rule("charge").is_empty() and fair and Rules.preset_of(with) == "custom" and Rules.preset_of(kept_rules) == "standard"
		and Rules.summary(with).contains("charges"),
		"the Charge rule: saved with the war and loaded with it, off without the switch, in every preset's row, Standard with it is Custom (%s)" % Rules.summary(with))


# ================================================================ RV-012: one border's column, all packets together

func _two_packets(m: Types.MapDef, s: String, t: String, round: int, a: int, b: int) -> Dictionary:
	var w: Types.World = H.paint(m, {s: ["red", 14], t: ["blue", 2]})
	w.round = round
	var sh: Types.Sheet = H.sheet("red", [H.pkt(s, t, a), H.pkt(s, t, b)])
	return {"world": w, "sheet": sh, "errors": _errs(w, m, sh)}


func _one_border(report: Callable) -> void:
	## the outside review (RV-012): two packets of six from one land into one pass, or one muddy land, each
	## passed the column on its own; from rules 25 the men ordered across one border, all packets together,
	## may not exceed it. Rules 24 and under validate as they always did (no kept war's replay changes)
	var p25: Types.MapDef = _war_map("marches18", 25, false)
	var p24: Types.MapDef = _war_map("marches18", 24, false)
	var pass25: Dictionary = _two_packets(p25, "elmspire", "ironford", 2, 6, 6)
	var pass24: Dictionary = _two_packets(p24, "elmspire", "ironford", 2, 6, 6)
	var split25: Dictionary = _two_packets(p25, "elmspire", "ironford", 2, 3, 3)
	## what an older war did with such a sheet: the record
	var res24: Dictionary = Resolve.resolve_round(pass24["world"], p24, [pass24["sheet"], H.sheet("blue")], 7)
	var kinds: Array = []
	for e in res24["events"]:
		var k: String = str(e.get("kind", ""))
		if k == Types.EVENT_MELEE:
			kinds.append("%s of %d fronts" % [k, (e.get("fronts", []) as Array).size()])
		elif k == Types.EVENT_INVASION:
			kinds.append("%s of %d" % [k, int(e.get("attackerSize", 0))])
	report.call(pass25["errors"] != "" and pass24["errors"] == "" and split25["errors"] == "",
		"a pass: two packets of six from Elmspire into Ironford are refused under rules 25 (%s), still accepted under 24 (resolved as %s), and three and three, six in all, go" % [pass25["errors"], ", ".join(kinds)])
	## mud: the same across one border into a muddy land
	var m: Types.MapDef = _war_map("known24")
	var found: Dictionary = _find(m, Weather.MUD)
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
	var mud: Dictionary = _two_packets(m, s, t, int(found["round"]), 6, 6)
	var mud_split: Dictionary = _two_packets(m, s, t, int(found["round"]), 2, 4)
	var calm: int = _clear_round(m, [str(found["region"])])
	var open: Dictionary = _two_packets(m, s, t, calm, 6, 6)
	report.call(mud["errors"] != "" and mud_split["errors"] == "" and open["errors"] == "",
		"mud: two packets of six from %s into %s are refused (%s); two and four go; on firm ground (round %d) both packets go" % [s, t, mud["errors"], calm])
