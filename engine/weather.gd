## v2.8 (rules 25) WEATHER, a table rule (game/core/rules.gd "weather"; MapDef.weather).
##
## Never a surprise: the weather is a pure function of the map, the match seed and the round
## (Rng.derive_stream(match_seed, round, "weather")), so nothing is saved for it, a replay has it as
## played, and next round's forecast is known while this round is planned. It reuses what a player
## already knows instead of new arithmetic:
##
##   STORM  over a region: every sea crossing touching it is closed this round (no attack, no surge,
##          no regroup march across it, either way). Only where a drawn sea lane touches the region.
##   MUD    in a region: every border into its lands holds six, like a pass (a column of six from
##          each land, reserves and surges too). Grass, forest, moor, coast and ash.
##   SNOW   in a region: no surge (no second wave) goes into its lands. Mountains and snowfields,
##          and only in a war with surges.
##
## One region a round (Weather.tune "regions" for more). `world.round` is the round being planned, so
## the sky over an order is `at(map, world.round)`, and the forecast `at(map, world.round + 1)`. The
## regroup phase after a round's battles comes when the world is already on the next round, so it
## marches under the coming round's sky. Off unless MapDef.weather and map.rules >= 25, so every war
## before v2.8 replays untouched. No Node. No UI. Seeded RNG only.
extends RefCounted

const Types := preload("res://engine/types.gd")
const Rng := preload("res://engine/rng.gd")

const STORM := "storm"
const MUD := "mud"
const SNOW := "snow"
const KINDS := [STORM, MUD, SNOW]
const RULES := 25

const MUD_GROUND := ["grass", "forest", "moor", "coast", "ash"]
const SNOW_GROUND := ["mountain", "snow"]

## the arena's dials (tools/arena.gd wx=): regions under weather a round, the chance in a hundred
## that a round is clear, and the most lands a map may have before a second region gets weather
static var tune := {"regions": 1, "clear": 0, "big": 0}

static var _lanes := {} ## map id -> {"a|b": true}: the drawn sea crossings (maps/art/<id>_art.json)
static var _memo := {}


static func on(map: Types.MapDef) -> bool:
	return map != null and map.weather and map.rules >= RULES


static func word(kind: String) -> String:
	return {STORM: "Storm", MUD: "Mud", SNOW: "Snow"}.get(kind, kind.capitalize())


static func rule_text(kind: String) -> String:
	## what the weather does, in a line
	match kind:
		STORM:
			return "No crossing by sea touching it this round."
		MUD:
			return "Every border into it holds six, like a pass."
		SNOW:
			return "No surge goes into its lands this round."
	return ""


static func line(map: Types.MapDef, w: Dictionary) -> String:
	## "Storm over the Midsea", "Mud in the Crownlands", "Snow on the Spine"
	var kind: String = str(w.get("kind", ""))
	var region: String = str(w.get("region", ""))
	var name: String = str(map.region_names.get(region, region.capitalize())) if map != null else region
	if name.begins_with("The "):
		name = "the " + name.substr(4) ## "Snow on the Spine"
	var on_word: String = {STORM: "over", MUD: "in", SNOW: "on"}.get(kind, "in")
	return "%s %s %s" % [word(kind), on_word, name]


# ---------------------------------------------------------------- the sky

static func at(map: Types.MapDef, round: int) -> Array:
	## [{"region", "kind"}] for this round: [] when the rule is off or the round is clear
	if not on(map) or round < 1:
		return []
	var key := "%s|%d|%d|%d|%s|%s" % [map.id, map.weather_seed, round, map.rules, map.surges, str(tune)]
	if _memo.has(key):
		return (_memo[key] as Array).duplicate(true)
	var out: Array = _pick(map, round)
	if _memo.size() > 8192:
		_memo.clear()
	_memo[key] = out
	return out.duplicate(true)


static func _pick(map: Types.MapDef, round: int) -> Array:
	var rng: RefCounted = Rng.derive_stream(map.weather_seed, round, "weather")
	var clear: int = int(tune.get("clear", 0))
	if clear > 0 and rng.roll_int(0, 99) < clear:
		return []
	var open: Array = []
	for r in regions(map):
		if not fits(map, str(r)).is_empty():
			open.append(str(r))
	var n: int = maxi(1, int(tune.get("regions", 1)))
	var big: int = int(tune.get("big", 0))
	if big > 0 and map.territories.size() >= big:
		n += 1
	var out: Array = []
	while out.size() < n and not open.is_empty():
		var region: String = str(open[rng.rand_index(open.size())])
		open.erase(region)
		var kinds: Array = fits(map, region)
		out.append({"region": region, "kind": str(kinds[rng.rand_index(kinds.size())])})
	return out


static func regions(map: Types.MapDef) -> Array:
	var seen := {}
	for t in map.territory_ids():
		var r: String = (map.get_territory(t) as Types.TerritoryDef).region
		if r != "":
			seen[r] = true
	var out: Array = seen.keys()
	out.sort()
	return out


static func fits(map: Types.MapDef, region: String) -> Array:
	## the kinds of weather this region's ground can have, in KINDS order
	var ground: String = str(map.region_terrain.get(region, "grass"))
	var out: Array = []
	if _touches_sea(map, region):
		out.append(STORM)
	if MUD_GROUND.has(ground):
		out.append(MUD)
	if SNOW_GROUND.has(ground) and map.surges:
		out.append(SNOW)
	return out


static func region_of(map: Types.MapDef, terr_id: String) -> String:
	var t: Types.TerritoryDef = map.get_territory(terr_id)
	return t.region if t != null else ""


static func kind_in(map: Types.MapDef, round: int, region: String) -> String:
	## the weather over a region this round ("" for none)
	if region == "":
		return ""
	for w in at(map, round):
		if str(w["region"]) == region:
			return str(w["kind"])
	return ""


# ---------------------------------------------------------------- what it does

static func closed(map: Types.MapDef, round: int, from: String, to: String) -> bool:
	## STORM: a sea crossing with either end in a stormed region is closed both ways this round
	if not on(map) or not sea_lane(map, from, to):
		return false
	return kind_in(map, round, region_of(map, from)) == STORM or kind_in(map, round, region_of(map, to)) == STORM


static func cap(map: Types.MapDef, round: int, _from: String, to: String) -> int:
	## MUD: most men in one column into this land from any one land (0 = the weather sets none)
	if not on(map) or kind_in(map, round, region_of(map, to)) != MUD:
		return 0
	return map.pass_cap if map.pass_cap > 0 else 6


static func no_surge(map: Types.MapDef, round: int, to: String) -> bool:
	## SNOW: no surge may go into this land this round
	return on(map) and kind_in(map, round, region_of(map, to)) == SNOW


static func no_charge(map: Types.MapDef, round: int, to: String) -> bool:
	## v2.8, with the Charge: the bayonets bog down; no charge into a land under mud or snow
	if not on(map):
		return false
	var k: String = kind_in(map, round, region_of(map, to))
	return k == MUD or k == SNOW


# ---------------------------------------------------------------- the sea

static func sea_lane(map: Types.MapDef, a: String, b: String) -> bool:
	## a border that is a drawn sea crossing (and is a border under these rules)
	if not map.is_adjacent(a, b):
		return false
	return lanes_of(map).has(a + "|" + b if a < b else b + "|" + a)


static func lanes_of(map: Types.MapDef) -> Dictionary:
	if _lanes.has(map.id):
		return _lanes[map.id]
	var out := {}
	var path := "res://maps/art/%s_art.json" % map.id
	if FileAccess.file_exists(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if typeof(parsed) == TYPE_DICTIONARY:
			for l in (parsed as Dictionary).get("lanes", []):
				if typeof(l) != TYPE_DICTIONARY:
					continue
				var a: String = str(l.get("a", ""))
				var b: String = str(l.get("b", ""))
				if a != "" and b != "":
					out[a + "|" + b if a < b else b + "|" + a] = true
	_lanes[map.id] = out
	return out


static func _touches_sea(map: Types.MapDef, region: String) -> bool:
	for k in lanes_of(map).keys():
		var pair: PackedStringArray = str(k).split("|")
		if pair.size() != 2 or not map.is_adjacent(pair[0], pair[1]):
			continue
		if region_of(map, pair[0]) == region or region_of(map, pair[1]) == region:
			return true
	return false


# ---------------------------------------------------------------- the report

static func event(map: Types.MapDef, round: int) -> Dictionary:
	## the round's one weather event (the report names what applied): [{"region", "kind", "line"}], the line
	## in the words the plate and the report use ("Storm over Midsea"); {} when there is none to tell
	if not on(map):
		return {}
	var sky: Array = at(map, round)
	for w in sky:
		w["line"] = line(map, w)
	return {"kind": Types.EVENT_WEATHER, "round": round, "weather": sky}
