## v2.7 The Marshal's Road: a ladder of ten postings, each a war with a briefing, a task and three
## medals, from a first command against Captain Oren to the three hard commanders at one table.
## Risk II's long tail was its tournament ladder; this is ours, and it is what stands between wars.
##
## Static functions and data only (no autoload, no Node, no UI): the Road's screen is
## game/ui/tour_screen.gd, the ending calls `war_ended`, the service record reads `progress`.
## A posting is a config for `main.start_game()` (docs/V27_PLAN.md, contract 1) with
## `config["tour"] = {"posting": id}`, so the ending knows which war it was.
##
## Progress is kept in user://tour.json, and written only when the save slot is the player's own
## (the WarRecords rule): no test, probe or trial ever writes a player's Road. A test points
## `Tour.PATH` at a file of its own.
extends RefCounted

const Session := preload("res://game/core/session.gd")
const WarRecords := preload("res://game/core/war_records.gd")
const MapLib := preload("res://engine/map.gd")
const Rules := preload("res://game/core/rules.gd")
const Ai := preload("res://engine/ai.gd")
const Setup := preload("res://engine/setup.gd")
const Career := preload("res://game/core/career.gd")
const BoardFacts := preload("res://game/core/board_facts.gd") ## v2.8.7 (M6): a region's lands still wanting

static var _places := {} ## a map -> its name
const DEFAULT_PATH := "user://tour.json"
static var PATH := DEFAULT_PATH ## a test points this at a file of its own
const VERSION := 1

const YOU := "red" ## the player's seat in every posting
const MEDALS := ["bronze", "silver", "gold"]
const RANK := {"": 0, "bronze": 1, "silver": 2, "gold": 3}
const MEDAL_NAMES := {"": "No medal", "bronze": "Bronze", "silver": "Silver", "gold": "Gold"}
const OPEN_AHEAD := 2 ## postings not yet won that stand open at a time: nobody is walled in by one war
## v2.8 (Alex: "if the player chooses the tutorial, have that count as progress towards The Marshal's Road so they
## don't have to repeat the same map they just beat"): the tutorial is First Command's ground and rival, so a
## tutorial won is First Command won, its medal scored by the posting's own terms (a war lost counts nothing)
const TUTORIAL_POSTING := "first_command"


## The ladder, in order. Each posting:
##   id, name, place (a line for the Road), map, rivals (AI commander ids, in seat order after you),
##   length, rules (a preset of game/core/rules.gd) and table (rules changed from it),
##   victory and scenario (contract 1; absent in an ordinary war), needs ("seam" when it can't be
##   played without the rules lane's scenario seam),
##   icon (assets/icons), brief (the advisor's dispatch, two sentences), task (one line),
##   terms: what bronze, silver and gold ask. They build on one another: silver is bronze's
##   conditions and its own, gold is all three. A condition is [kind, argument...] (see `_holds`).
const POSTINGS := [
	{
		"id": "first_command", "name": "First Command", "place": "The Isthmus",
		"map": "res://maps/knife7.json", "rivals": ["oren"], "length": "standard", "rules": "standard",
		"icon": "flag",
		"brief": "Seven lands and one road between them, Commander, with Captain Oren at the far end of it. He charges at whatever he sees first, so let him, and take what he leaves behind.",
		"task": "Win your first war.",
		"terms": [
			{"medal": "bronze", "text": "Win the war.", "all": [["win"]]},
			{"medal": "silver", "text": "Take Captain Oren's capital.", "all": [["capitals", 1]]},
			{"medal": "gold", "text": "Take a land in the round he marches out of it.", "all": [["walkins", 1]]},
		],
	},
	{
		"id": "open_door", "name": "The Open Door", "place": "The Ring",
		"map": "res://maps/ring26.json", "rivals": ["hask", "oren"], "length": "standard", "rules": "standard",
		"icon": "move",
		"brief": "Commodore Hask attacks everything and garrisons nothing, and Captain Oren is little better. Watch where their columns come from, Commander: the land behind each one is left thin, and it is ours for the walking.",
		"task": "Take the lands they march out of.",
		"terms": [
			{"medal": "bronze", "text": "Win the war.", "all": [["win"]]},
			{"medal": "silver", "text": "Take three lands in the round their men march out.", "all": [["walkins", 3]]},
			{"medal": "gold", "text": "Make it five, and lose no more than one of yours that way.", "all": [["walkins", 5], ["unwalked", 1]]},
		],
	},
	{
		"id": "company_ledger", "name": "The Company's Ledger", "place": "The Wide World",
		"map": "res://maps/world30.json", "rivals": ["quill", "oren"], "length": "standard", "rules": "standard",
		"icon": "coins",
		"brief": "Governor Quill has come for the Heartlands, and he has counted what they pay to the last coin. Take them before he does, and be holding them on the day the war ends.",
		"task": "Keep a region to the end.",
		"terms": [
			{"medal": "bronze", "text": "Win the war.", "all": [["win"]]},
			{"medal": "silver", "text": "Hold the Heartlands when it ends.", "all": [["region", "heartlands"]]},
			{"medal": "gold", "text": "Hold them whole from the seventh round to the end.", "all": [["region_from", "heartlands", 7]]},
		],
	},
	{
		"id": "highford", "name": "The Pass at Highford", "place": "The Marches",
		"map": "res://maps/marches18.json", "rivals": ["hask"], "length": "standard", "rules": "standard",
		"needs": "start", "icon": "pass",
		"scenario": {
			"hold": {
				"you": {"highford": [4, 2], "briargate": [4, 2], "blackford": [3, 1], "sunreach": [3, 1], "boarfield": [2, 1], "olivespire": [2, 1],
					"queensholt": [2, 1], "southhaven": [2, 1], "warmwater": [2, 1]},
				"hask": {"lowmeadow": [7, 1], "ironford": [4, 2], "redgate": [4, 2], "thornreach": [3, 1], "coldwater": [2, 1], "elmspire": [2, 1],
					"kingsholt": [2, 1], "northhaven": [2, 1], "stagfield": [2, 1]},
			},
			"capitals": {"you": "queensholt", "hask": "kingsholt"},
		},
		"brief": "Highford is a pass: six men abreast and no more, however many stand behind them. The Commodore has massed his army at Lowmeadow across from it, and he has no patience at all, so hold the pass and let him break on it.",
		"task": "Hold a pass against the odds.",
		"terms": [
			{"medal": "bronze", "text": "Hold Highford when the war ends.", "all": [["land", "highford"]]},
			{"medal": "silver", "text": "Never lose it, not for a single round.", "all": [["kept", "highford"]]},
			{"medal": "gold", "text": "Win the war as well.", "all": [["win"]]},
		],
	},
	{
		"id": "crown_for_taking", "name": "A Crown for the Taking", "place": "The Known World",
		"map": "res://maps/known24.json", "rivals": ["quill", "hask", "oren"], "length": "standard", "rules": "standard",
		"victory": "capitals", "needs": "capitals", "icon": "crown",
		"brief": "Nobody will count lands in this war, Commander: it goes to whoever holds the capitals. Guard our own as if it were the only land we had, and go and fetch two more.",
		"task": "Win a Capital war.",
		"terms": [
			{"medal": "bronze", "text": "Win the war.", "all": [["win"]]},
			{"medal": "silver", "text": "Take two capitals with your own hand.", "all": [["capitals", 2]]},
			{"medal": "gold", "text": "Win it before the last round.", "all": [["early"]]},
		],
	},
	{
		"id": "duel", "name": "The Duel", "place": "The Marches",
		"map": "res://maps/marches18.json", "rivals": ["ysolde"], "length": "standard", "rules": "standard",
		"needs": "seam", "icon": "attack",
		## even, the veteran's brain won 10-23% against her and the general's 47-53%; a recruit a round more for us
		## made it 33-47% and 70% (docs/v27/tour.md)
		"scenario": {"income": {"you": 1}},
		"brief": "Viceroy Ysolde holds what she takes, and throws in every reserve to keep it. There is no third army to hide behind on the Marches, Commander: it is her crown or ours.",
		"task": "Beat a hard commander, one against one.",
		"terms": [
			{"medal": "bronze", "text": "Win the war.", "all": [["win"]]},
			{"medal": "silver", "text": "Never lose our own capital.", "all": [["capital_safe"]]},
			{"medal": "gold", "text": "Win it before the last round.", "all": [["early"]]},
		],
	},
	{
		"id": "sealed_orders", "name": "Sealed Orders", "place": "The Thousand Isles",
		"map": "res://maps/isles24.json", "rivals": ["imre", "quill"], "length": "standard", "rules": "standard",
		"victory": "orders", "needs": "orders", "icon": "scroll",
		## on the final rules (the AI chases its order and blocks a claim) the veteran's brain won 20% and the
		## general's 37%; a recruit a round more for us made it 30% and 47% (27% and 43% on the last draft, 11-26)
		"scenario": {"income": {"you": 1}},
		"brief": "The War Office has sent our orders under seal, and the Admiral and the Governor have theirs. Carry ours out before they carry out their own, and give neither of them cause to guess what ours say.",
		"task": "Carry out secret orders.",
		"terms": [
			{"medal": "bronze", "text": "Win the war.", "all": [["win"]]},
			{"medal": "silver", "text": "Win it by our orders: carry them out, and hold them a round.", "all": [["how", "orders"]]},
			{"medal": "gold", "text": "Hold Great Vane when it ends.", "all": [["region", "vane"]]},
		],
	},
	{
		"id": "third_of_map", "name": "A Third of the Map", "place": "The Wide World",
		"map": "res://maps/world30.json", "rivals": ["varek"], "length": "standard", "rules": "standard",
		"needs": "start", "icon": "shield",
		"scenario": {
			"hold": {
				"you": {"ambergate": [5, 2], "scorchpass": [3, 1], "mirage": [5, 2], "kelwell": [2, 1], "glasswaste": [2, 1], "sunspire": [2, 1],
					"coralreach": [4, 2], "pearlbay": [4, 2], "tidewatch": [2, 1], "lanternfall": [2, 1]},
				"varek": {"hollowmere": [1, 0], "fenwick": [1, 0], "briarhold": [1, 0], "oakhaven": [3, 1], "frosthelm": [1, 0], "skaldmoor": [1, 0],
					"wolfsgate": [1, 0], "icewater": [1, 0], "greyharbor": [1, 0], "millbrook": [1, 0], "kingsreach": [2, 1], "stonebridge": [1, 0],
					"highcourt": [3, 1], "redfield": [1, 0], "cinderplain": [1, 0], "khartor": [1, 0], "emberwatch": [1, 0], "saltmarsh": [1, 0],
					"farwatch": [1, 0], "dustmere": [3, 1]},
			},
			"capitals": {"you": "sunspire", "varek": "kingsreach"},
			"income": {"you": 2, "varek": -3},
		},
		"brief": "The Grand Marshal holds two lands in every three, and his line is long and thinly held. Ours is short and the reserves come to us, Commander, so make him come to us, and make every mile cost him.",
		"task": "Win a war begun from behind.",
		"terms": [
			{"medal": "bronze", "text": "Win the war.", "all": [["win"]]},
			{"medal": "silver", "text": "End it holding twenty lands: the map turned round.", "all": [["lands", 20]]},
			{"medal": "gold", "text": "Take his capital.", "all": [["capitals", 1]]},
		],
	},
	{
		"id": "crown_besieged", "name": "The Crown Besieged", "place": "The Ring",
		"map": "res://maps/ring26.json", "rivals": ["ysolde", "imre", "hask", "quill"], "length": "standard", "rules": "standard",
		"needs": "start", "icon": "fort",
		"scenario": {
			"hold": {
				"you": {"thethrone": [6, 3], "ambermarch": [2, 1], "goldmarch": [2, 1], "ivorymarch": [2, 1], "jademarch": [2, 1], "silvermarch": [2, 1],
					"greygate": [4, 2], "thorngate": [4, 2], "saltgate": [4, 2], "windgate": [3, 2], "embergate": [4, 2]},
				"ysolde": {"greywatch": [5, 1], "slatemoor": [5, 1], "stonehold": [3, 1]},
				"imre": {"kelpmoor": [5, 1], "saltwatch": [5, 1], "brinehold": [3, 1]},
				"hask": {"cinderhow": [5, 1], "emberwatch": [5, 1], "ashfield": [3, 1]},
				"quill": {"oakmoot": [5, 1], "thornwatch": [5, 1], "briarhold": [3, 1]},
				"neutral": {"fenmoor": [3, 0], "galehold": [3, 0], "windwatch": [3, 0]},
			},
			"capitals": {"you": "thethrone", "ysolde": "stonehold", "imre": "brinehold", "hask": "ashfield", "quill": "briarhold"},
			"pact": [["ysolde", "imre", "hask", "quill"]],
			"income": {"you": 1},
		},
		"brief": "We hold the Crown, and four commanders have sworn to take it from us before they turn on one another. Every road to the Throne goes through a gate, Commander. Hold the gates.",
		"task": "Outlast a coalition.",
		"terms": [
			{"medal": "bronze", "text": "Still hold The Throne when the war ends.", "all": [["land", "thethrone"]]},
			{"medal": "silver", "text": "Never lose it, not for a single round.", "all": [["kept", "thethrone"]]},
			{"medal": "gold", "text": "Win the war with the whole Crown in hand.", "all": [["win"], ["region", "crown"]]},
		],
	},
	{
		"id": "baton", "name": "The Marshal's Baton", "place": "Breckenridge and Vail",
		"map": "res://maps/alps23.json", "rivals": ["varek", "ysolde", "imre"], "length": "standard", "rules": "standard",
		"icon": "horn",
		## fought even: on the final rules, on Breckenridge and Vail, the veteran's brain won 23% and the general's 25%
		## (44 wars each; 16% and 32% on the map before its rename); a recruit a round more for us made it 36% and 34%
		## on the old map, as easy as the middle of the Road
		## (Camp Hale is the middle of the board, and on the real ground where the 10th Mountain Division trained for
		## war in the mountains: hence the last words)
		"brief": "Varek, Ysolde and Imre at one table, with Camp Hale in the middle of it: the three best commanders alive, and not one of them gives a second chance. Win this, Commander, and there is nothing left that we can teach you.",
		"task": "Beat the three hard commanders together.",
		"terms": [
			{"medal": "bronze", "text": "Win the war.", "all": [["win"]]},
			{"medal": "silver", "text": "Put one of them out of the war.", "all": [["out", 1]]},
			{"medal": "gold", "text": "Put two of them out.", "all": [["out", 2]]},
		],
	},
]


## v2.8 the Far Postings: the Road's second leg (docs/v28/tour.md). Its seals break once LEG2_OPENS postings of the
## first ten are won, and then two at a time, as on the Road. It teaches what the first ten don't: two rivals who hate
## each other more than they hate us, a treaty that ties one hand, a capital lost before the war begins, and a
## retreat against the clock. Kept apart from POSTINGS so the Road's own count (the baton, the record's last rank)
## is the first ten, as it was. A posting whose map or rule isn't in the build (`present`) isn't on the leg at all.
const LEG2_OPENS := 5
const LEG2_NAME := "The Far Postings"
const LEG2 := [
	{
		"id": "quarrel", "name": "The Quarrel", "place": "The Known World",
		"map": "res://maps/known24.json", "rivals": ["hask", "imre"], "length": "standard", "rules": "standard",
		"victory": "capitals", "needs": "capitals", "icon": "skull",
		## the Commodore and the Admiral meet along the Midsea and the Spine, and each strikes the other in round 1
		## (the script): in a Capital war a commander's planning leans on his grudges (rules 24), so the feud is lit
		## before we have struck anyone
		"scenario": {
			"hold": {
				"you": {"firth": [3, 2], "cairn": [2, 1], "moor": [2, 1], "wold": [4, 1], "vale": [3, 1], "keep": [4, 1], "marsh": [4, 1], "throne": [3, 1]},
				"hask": {"pass": [3, 1], "peak": [2, 1], "rift": [2, 1], "crest": [2, 1], "haven": [2, 1], "silk": [2, 1], "steppe": [6, 1], "lantern": [3, 2]},
				"imre": {"shoal": [3, 1], "strait": [3, 1], "sound": [6, 1], "reef": [2, 1], "dune": [2, 1], "oasis": [2, 1], "cape": [2, 1], "lagoon": [3, 2]},
			},
			"capitals": {"you": "firth", "hask": "lantern", "imre": "lagoon"},
			"script": {
				"1": {
					"hask": {"place": {"steppe": 2, "pass": 1}, "attacks": [{"from": "steppe", "to": "reef", "n": 99}]},
					"imre": {"place": {"sound": 2, "shoal": 1}, "attacks": [{"from": "sound", "to": "rift", "n": 99}]},
				},
			},
		},
		"brief": "The Commodore and the Admiral have hated each other since before either had a ship, and both want the crowns. Let them go at each other first, Commander: the crowns will keep.",
		"task": "Let two rivals bleed each other.",
		"terms": [
			{"medal": "bronze", "text": "Win the war.", "all": [["win"]]},
			{"medal": "silver", "text": "Take no land of theirs before the fourth round.", "all": [["patient", 4]]},
			{"medal": "gold", "text": "Win it before the last round.", "all": [["early"]]},
		],
	},
	{
		"id": "treaty", "name": "The Treaty", "place": "The Known World",
		"map": "res://maps/known24.json", "rivals": ["quill", "ysolde"], "length": "standard", "rules": "standard",
		"icon": "book",
		"brief": "The Emperor has signed a treaty with Governor Quill, and the ink is not yet dry. Not one of his lands, Commander, whatever he does to ours: it is the Viceroy we are here to beat.",
		"task": "Win with one hand tied.",
		"terms": [
			{"medal": "bronze", "text": "Win the war.", "all": [["win"]]},
			{"medal": "silver", "text": "Take not one of Governor Quill's lands.", "all": [["spared", "quill"]]},
			{"medal": "gold", "text": "Take the Viceroy's capital as well.", "all": [["capitals", 1]]},
		],
	},
	{
		"id": "crown_retaken", "name": "The Crown Retaken", "place": "The Marches",
		"map": "res://maps/marches18.json", "rivals": ["varek"], "length": "standard", "rules": "standard",
		"needs": "start", "icon": "reinforce",
		## Queensholt (the south's crown) is the Grand Marshal's when the war opens, and the court has fled to Southhaven
		"scenario": {
			"hold": {
				"you": {"southhaven": [5, 2], "boarfield": [4, 1], "highford": [5, 2], "briargate": [5, 1], "warmwater": [4, 1], "sunreach": [4, 1]},
				"varek": {"queensholt": [4, 2], "olivespire": [2, 1], "blackford": [3, 1], "redgate": [2, 1], "ironford": [2, 1], "thornreach": [2, 1],
					"lowmeadow": [2, 1], "coldwater": [1, 0], "elmspire": [1, 0], "kingsholt": [3, 1], "northhaven": [1, 0], "stagfield": [1, 0]},
			},
			"capitals": {"you": "southhaven", "varek": "kingsholt"},
			"income": {"you": 2},
		},
		"brief": "The Grand Marshal took Queensholt while we slept, and the court has fled to Southhaven with the colours. Take the crown back, Commander, and do not let him find the court.",
		"task": "Come back from a fallen capital.",
		"terms": [
			{"medal": "bronze", "text": "Hold Queensholt when the war ends.", "all": [["land", "queensholt"]]},
			{"medal": "silver", "text": "Never lose Southhaven, where the court has fled.", "all": [["kept", "southhaven"]]},
			{"medal": "gold", "text": "Win the war as well.", "all": [["win"]]},
		],
	},
	{
		"id": "long_retreat", "name": "The Long Retreat", "place": "The Wide World",
		"map": "res://maps/world30.json", "rivals": ["varek", "hask"], "length": "standard", "rules": "standard",
		"needs": "start", "icon": "hourglass",
		## half the world thinly held, the Grand Marshal and the Commodore sworn to take it, and six rounds to the end of
		## the campaign season: a medal for what is kept, not for the war
		"scenario": {
			"hold": {
				"you": {"millbrook": [1, 0], "kingsreach": [2, 1], "stonebridge": [1, 0], "highcourt": [3, 1], "redfield": [2, 1], "ambergate": [1, 0],
					"hollowmere": [1, 0], "fenwick": [2, 1], "briarhold": [1, 0], "oakhaven": [1, 0],
					"mirage": [1, 0], "kelwell": [1, 0], "scorchpass": [2, 1], "glasswaste": [1, 0], "sunspire": [2, 1]},
				"varek": {"frosthelm": [3, 1], "skaldmoor": [3, 1], "wolfsgate": [6, 1], "icewater": [3, 2], "greyharbor": [2, 1],
					"cinderplain": [3, 1], "khartor": [2, 1], "emberwatch": [2, 1], "saltmarsh": [5, 1], "farwatch": [3, 1], "dustmere": [4, 1]},
				"hask": {"coralreach": [4, 1], "pearlbay": [3, 1], "tidewatch": [4, 1], "lanternfall": [3, 2]},
			},
			"capitals": {"you": "highcourt", "varek": "icewater", "hask": "lanternfall"},
			"pact": [["varek", "hask"]],
			"rounds": 6,
		},
		"brief": "The army is spread across half the world, and the Grand Marshal is coming for all of it. We cannot hold everything, Commander: choose what matters, and keep it until the season ends.",
		"task": "Give ground, and keep what matters.",
		"terms": [
			{"medal": "bronze", "text": "Still hold Highcourt when the war ends.", "all": [["land", "highcourt"]]},
			{"medal": "silver", "text": "Keep a whole region to the end.", "all": [["regions", 1]]},
			{"medal": "gold", "text": "Keep thirteen lands or more.", "all": [["lands", 13]]},
		],
	},
	{
		"id": "ocean_road", "name": "The Ocean Road", "place": "The Globe",
		"map": "res://maps/globe47.json", "rivals": ["imre", "quill", "hask"], "length": "standard", "rules": "standard",
		"table": {"weather": true}, "needs_rule": "weather", "icon": "port",
		## the map lane's Globe (1812, the islands as doors, the Pacific wrapping) with the rules lane's weather on: a
		## storm closes the crossings it touches. On the leg only when both are in the build (`present`); without them
		## the Far Postings are the four above, whole
		"brief": "The whole world, Commander, and every ocean a door: the islands carry our columns across when the storms allow. Hold the Sandwich Islands, and the Pacific is a road and not a wall.",
		"task": "Win across the oceans, in any weather.",
		"terms": [
			{"medal": "bronze", "text": "Win the war.", "all": [["win"]]},
			{"medal": "silver", "text": "End it holding lands in five of the seven regions.", "all": [["spread", 5]]},
			{"medal": "gold", "text": "Hold the Sandwich Islands from the eighth round to the end.", "all": [["land_from", "sandwich", 8]]},
		],
	},
]
const NUMERALS := ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII", "XIII", "XIV", "XV"]


# ================================================================ the ladder

static func posting(id: String) -> Dictionary:
	for p in POSTINGS:
		if str(p["id"]) == id:
			return p
	for p in LEG2:
		if str(p["id"]) == id:
			return p
	return {}


static func leg_of(id: String) -> int:
	## 1: the Road's ten; 2: the Far Postings; 0: no such posting
	for p in POSTINGS:
		if str(p["id"]) == id:
			return 1
	for p in leg2():
		if str(p["id"]) == id:
			return 2
	return 0


static func leg2() -> Array:
	## the Far Postings this build has (a posting whose map or rule is missing isn't on the leg)
	return LEG2.filter(func(p): return present(p))


static func present(p: Dictionary) -> bool:
	## the posting's ground is in this build: its map, and its rule when it asks one (the table's `needs_rule`)
	if not FileAccess.file_exists(map_of(p)):
		return false
	var rule: String = str(p.get("needs_rule", ""))
	return rule == "" or Rules.values_of("standard").has(rule) or _rule_known(rule)


static func _rule_known(id: String) -> bool:
	for r in Rules.RULES:
		if str((r as Dictionary).get("id", "")) == id:
			return true
	return false


static func postings_of(leg: int) -> Array:
	return POSTINGS if leg == 1 else leg2()


static func index_of(id: String) -> int:
	## where the posting stands on its own leg (0 is its first)
	for i in POSTINGS.size():
		if str(POSTINGS[i]["id"]) == id:
			return i
	var far: Array = leg2()
	for i in far.size():
		if str(far[i]["id"]) == id:
			return i
	return -1


static func number_of(id: String) -> String:
	## the posting's number: I to X on the Road, XI on along the Far Postings
	return numeral(index_of(id) + (POSTINGS.size() if leg_of(id) == 2 else 0))


static func numeral(i: int) -> String:
	## a posting's number, I to XV
	return NUMERALS[clampi(i, 0, NUMERALS.size() - 1)]


static func map_of(p: Dictionary) -> String:
	return str(p.get("map", ""))


static func place_of(p: Dictionary) -> String:
	## where the posting is fought: its map's own name (so a map renamed renames the posting's place), or the
	## ladder's word for it if the map can't be read
	var path: String = map_of(p)
	if not _places.has(path):
		var m: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
		_places[path] = str((m as Dictionary).get("name", "")) if typeof(m) == TYPE_DICTIONARY else ""
	return str(_places[path]) if str(_places[path]) != "" else str(p.get("place", ""))


static func seam() -> bool:
	## the rules lane's scenario seam (contracts 1 and 2): there when the session can open on a fixed start
	return _has(Session, "scenario") and _has(Session, "outcome")


static func ways() -> bool:
	## the rules lane's ways to win (a Capital war, Secret orders): there when the engine can tell them
	const VICTORY := "res://engine/victory.gd"
	return ResourceLoader.exists(VICTORY) and _has(load(VICTORY), "capital_war") and _has(load(VICTORY), "orders_war")


static func _has(script: Script, method: String) -> bool:
	for m in script.get_script_method_list():
		if str(m.get("name", "")) == method:
			return true
	return false


static func playable(p: Dictionary) -> bool:
	## a posting that opens on a fixed start, or has a handicap, needs the seam; one won another way needs the
	## ways to win too.
	## (A coalition's pact is the AI's to keep: without it the commanders fight one another as well, and the
	## posting is still a war)
	match str(p.get("needs", "")):
		"start", "seam":
			return seam()
		"capitals", "orders":
			return seam() and ways()
	return true


static func rivals_of(p: Dictionary) -> Array:
	## [{id (the AI commander), name, level, blurb}] in seat order
	var out: Array = []
	for a in p.get("rivals", []):
		var c: Dictionary = Ai.COMMANDERS.get(str(a), {})
		out.append({"id": str(a), "name": str(c.get("name", str(a).capitalize())), "level": str(c.get("level", "veteran")), "blurb": str(c.get("blurb", ""))})
	return out


static func config_for(id: String, your_name: String = "You", your_face: String = "player") -> Dictionary:
	## the war this posting is: a config for main.start_game(). Empty for a posting that isn't there
	var p: Dictionary = posting(id)
	if p.is_empty():
		return {}
	var seats: Array = [{"id": YOU, "name": your_name if your_name.strip_edges() != "" else "You", "kind": "human", "ai": "", "portrait": your_face}]
	var k := 1
	for r in rivals_of(p):
		seats.append({"id": Setup.SEAT_IDS[k], "name": str(r["name"]), "kind": "ai", "ai": str(r["id"]), "portrait": str(r["id"])})
		k += 1
	var rules: Dictionary = Rules.values_of(str(p.get("rules", "standard")))
	var table: Dictionary = p.get("table", {})
	for key in table.keys():
		rules[key] = table[key]
	var cfg := {"map": map_of(p), "seats": seats, "length": str(p.get("length", "standard")), "timer": 0, "tutorial": false, "preset": Rules.preset_of(rules)}
	for key in rules.keys():
		cfg[key] = rules[key]
	if p.has("victory"):
		cfg["victory"] = str(p["victory"])
	if p.has("scenario"):
		cfg["scenario"] = scenario_of(p, seats)
	cfg["tour"] = {"posting": id}
	return cfg


static func spec_of(p: Dictionary) -> Dictionary:
	## the posting's scenario as the ladder writes it (holdings and handicaps by who holds them)
	return p.get("scenario", {})


static func scenario_of(p: Dictionary, seats: Array) -> Dictionary:
	## the posting's scenario in contract 1's shape: its holdings written by who holds them ("you", a
	## commander's id, "neutral") become {"start": {"lands": {land: {owner, armies, garrison}}, "capitals":
	## {seat: land}}, "income": {seat: n}, "pact": [[seat...]], "rounds": n}
	var seat_of := {"you": YOU, "neutral": "neutral"}
	for s in seats:
		if str(s.get("kind", "")) == "ai":
			seat_of[str(s["ai"])] = str(s["id"])
	var sc: Dictionary = p["scenario"]
	var out := {"id": str(p["id"])}
	if sc.has("hold"):
		var lands := {}
		for who in (sc["hold"] as Dictionary).keys():
			var held: Dictionary = sc["hold"][who]
			for land in held.keys():
				lands[land] = {"owner": str(seat_of.get(who, who)), "armies": int(held[land][0]), "garrison": int(held[land][1])}
		var crowns := {}
		for who in (sc.get("capitals", {}) as Dictionary).keys():
			crowns[str(seat_of.get(who, who))] = str(sc["capitals"][who])
		out["start"] = {"lands": lands, "capitals": crowns}
	if sc.has("income"):
		var inc := {}
		for who in (sc["income"] as Dictionary).keys():
			inc[str(seat_of.get(who, who))] = int(sc["income"][who])
		out["income"] = inc
	if sc.has("pact"):
		var pacts: Array = []
		for side in sc["pact"]:
			pacts.append((side as Array).map(func(who): return str(seat_of.get(str(who), str(who)))))
		out["pact"] = pacts
	if sc.has("script"):
		## v2.8: a staged round's sheets written by who stages them ("hask"), as the holdings are
		var script := {}
		for rd in (sc["script"] as Dictionary).keys():
			var sheets := {}
			for who in (sc["script"][rd] as Dictionary).keys():
				sheets[str(seat_of.get(who, who))] = (sc["script"][rd][who] as Dictionary).duplicate(true)
			script[str(rd)] = sheets
		out["script"] = script
	for k in ["rounds", "orders"]:
		if sc.has(k):
			out[k] = (sc[k] as Variant)
	return out


static func terms_of(p: Dictionary, medal: String) -> Array:
	## every condition a medal asks: its own and those of the medals under it
	var out: Array = []
	for t in p.get("terms", []):
		out.append_array(t.get("all", []))
		if str(t.get("medal", "")) == medal:
			break
	return out


# ================================================================ progress

static func writes() -> bool:
	## only a player's own wars move the Road on: whatever moves the save slot aside (tests, probes,
	## the export smoke, a trial) writes nothing, unless it has pointed PATH at a file of its own
	return Session.SAVE_PATH == WarRecords.PLAYERS_SLOT or PATH != DEFAULT_PATH


static func _read() -> Dictionary:
	if not FileAccess.file_exists(PATH):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(PATH)) != OK or typeof(json.data) != TYPE_DICTIONARY:
		return {} ## a file cut short reads as a Road not yet begun; the next win writes it whole
	return json.data


static func _write(data: Dictionary) -> int:
	## 1: written and in its place; 0: not written (not the player's own war: a test, a probe, a trial);
	## -1: tried and failed (the folder can't be written, the disk is full), and the file that was there stands
	if not writes():
		return 0
	data["version"] = VERSION
	## written whole beside the file, then put in its place (as the save is, v2.5)
	var part: String = PATH + ".part"
	var f := FileAccess.open(part, FileAccess.WRITE)
	if f == null:
		return -1
	f.store_string(JSON.stringify(data))
	var bad: bool = f.get_error() != OK
	f.close()
	if bad:
		return -1
	return 1 if DirAccess.rename_absolute(ProjectSettings.globalize_path(part), ProjectSettings.globalize_path(PATH)) == OK else -1


static func _progress_in(data: Dictionary, list: Array = POSTINGS) -> Dictionary:
	var kept: Variant = data.get("postings", {})
	var out := {}
	for p in list:
		var id: String = str(p["id"])
		var e: Dictionary = (kept as Dictionary).get(id, {}) if typeof(kept) == TYPE_DICTIONARY and typeof((kept as Dictionary).get(id)) == TYPE_DICTIONARY else {}
		var medal: String = str(e.get("medal", ""))
		out[id] = {"medal": medal if RANK.has(medal) else "", "rounds": int(e.get("rounds", 0)), "tries": int(e.get("tries", 0)), "wins": int(e.get("wins", 0)),
			"tutorial": medal != "" and bool(e.get("tutorial", false))}
	return out


static func progress() -> Dictionary:
	## {posting id: {"medal": "" | "bronze" | "silver" | "gold", "rounds": n, "tries": n, "wins": n, "tutorial": bool}},
	## every posting present. `rounds` is the fewest rounds the medal held was earned in (0: none yet); `tries` the
	## wars fought there, `wins` the wars won (a medal can come without a win: Highford, the Crown); `tutorial`: the
	## medal held was earned in the tutorial (First Command's, v2.8)
	return _progress_in(_read())


static func leg2_progress() -> Dictionary:
	## the Far Postings' progress, as progress() is the Road's (the same shape, keyed by their ids)
	return _progress_in(_read(), leg2())


static func won(prog: Dictionary, id: String) -> bool:
	return str((prog.get(id, {}) as Dictionary).get("medal", "")) != ""


static func open_rule_words(far: bool = false) -> String:
	## v2.8.6 (round 6, L3: a player who lost the first posting found the second open, and the trail read as a strict
	## order): the rule, as _open_in keeps it, in a line
	return "%s postings stand open at a time, in any order: win one, and the next seal breaks." % ("Two" if OPEN_AHEAD == 2 else str(OPEN_AHEAD)) if not far \
		else "Two far postings stand open at a time, in any order: win one, and the next seal breaks."


static func open_ids(prog: Dictionary) -> Array:
	## the postings whose seals are broken: every one won, and the first two not yet won
	return _open_in(POSTINGS, prog)


static func leg2_open(prog: Dictionary) -> bool:
	## the Far Postings stand open once LEG2_OPENS of the Road's postings are won (prog: the Road's progress)
	return int(medals(prog)["won"]) >= LEG2_OPENS and not leg2().is_empty()


static func leg2_open_ids(prog: Dictionary, prog2: Dictionary) -> Array:
	## the Far Postings whose seals are broken (none until the leg itself is open)
	return _open_in(leg2(), prog2) if leg2_open(prog) else []


static func leg2_next(prog: Dictionary, prog2: Dictionary, after: String = "") -> String:
	return _next_in(leg2(), leg2_open_ids(prog, prog2), prog2, after)


static func leg2_done(prog2: Dictionary) -> bool:
	## every one of the Far Postings won
	var far: Array = leg2()
	return not far.is_empty() and int(medals_in(far, prog2)["won"]) == far.size()


static func _open_in(list: Array, prog: Dictionary) -> Array:
	var out: Array = []
	var ahead := 0
	for p in list:
		var id: String = str(p["id"])
		if won(prog, id):
			out.append(id)
		elif ahead < OPEN_AHEAD:
			ahead += 1
			out.append(id)
	return out


static func is_open(prog: Dictionary, id: String) -> bool:
	return open_ids(prog).has(id)


static func next_id(prog: Dictionary, after: String = "") -> String:
	## the posting that invites a click: the first open one not yet won after `after` (the one just
	## fought), else the first of them all; "" when every posting is won
	return _next_in(POSTINGS, open_ids(prog), prog, after)


static func _next_in(list: Array, open: Array, prog: Dictionary, after: String) -> String:
	var from := -1
	for i in list.size():
		if str(list[i]["id"]) == after:
			from = i
	var first := ""
	for i in list.size():
		var id: String = str(list[i]["id"])
		if not open.has(id) or won(prog, id):
			continue
		if i > from:
			return id
		if first == "":
			first = id
	return first


static func medals(prog: Dictionary) -> Dictionary:
	## {"won": postings won, "bronze": n, "silver": n, "gold": n} (each posting counts once, at its best)
	return medals_in(POSTINGS, prog)


static func medals_in(list: Array, prog: Dictionary) -> Dictionary:
	var out := {"won": 0, "bronze": 0, "silver": 0, "gold": 0}
	for p in list:
		var m: String = str((prog.get(str(p["id"]), {}) as Dictionary).get("medal", ""))
		if m != "":
			out["won"] += 1
			out[m] += 1
	return out


static func baton(prog: Dictionary) -> bool:
	## the end of the Road: every posting won. The promotion the record's rank counts
	return int(medals(prog)["won"]) == POSTINGS.size()


# ================================================================ the medal

static func posting_of(config: Dictionary) -> String:
	## the posting a war counts as on the Road: the one it was started as, or First Command for the tutorial
	## (fought on its map against its rival, v2.8); "" for any other war
	var t: Variant = config.get("tour")
	if typeof(t) == TYPE_DICTIONARY:
		return str((t as Dictionary).get("posting", ""))
	if tutorial(config):
		return TUTORIAL_POSTING
	return ""


static func tutorial(config: Dictionary) -> bool:
	## the tutorial's war, on First Command's ground (a tutorial saved before v2.7 was dealt at random on it too)
	return bool(config.get("tutorial", false)) and typeof(config.get("tour")) != TYPE_DICTIONARY 		and str(config.get("map", "")) == map_of(posting(TUTORIAL_POSTING))


static func judge(session: Node) -> Dictionary:
	## what a war that has ended earned on its posting: {"posting", "medal", "rounds", "met": {medal: bool}}.
	## Empty when the war wasn't a posting
	var p: Dictionary = posting(posting_of(session.config))
	if p.is_empty():
		return {}
	var medal := ""
	var met := {}
	var own := {} ## v2.11: a medal's own conditions, whether or not the ones before it held
	var holding := true
	for term in p["terms"]:
		own[str(term["medal"])] = (term["all"] as Array).all(func(c): return _holds(c, session))
		if not bool(own[str(term["medal"])]):
			holding = false
		met[str(term["medal"])] = holding
		if holding:
			medal = str(term["medal"])
	return {"posting": str(p["id"]), "medal": medal, "rounds": rounds_played(session), "met": met, "own": own}


# ================================================================ the medals as they stand (v2.8.6)

## v2.8.6 (round 6, L1: a player on its eighth posting couldn't see, in the war, what it was fighting for). The
## posting's medals with where each condition stands now, for the war's plate and its Rules. Every yes or no is
## `_holds`, the ending's own evaluator; this only adds the counts and the words. A condition only the end can
## settle (the win, how, by when) says so.

static func standing(s: Node) -> Array:
	## [{"medal", "text", "now": [lines]}] for the war's posting (each medal's own conditions); [] for any other war
	var p: Dictionary = posting(posting_of(s.config))
	if p.is_empty():
		return []
	var out: Array = []
	for term in p.get("terms", []):
		var now: Array = []
		for c in term.get("all", []):
			now.append(term_now(c, s))
		out.append({"medal": str(term["medal"]), "text": str(term["text"]), "now": now})
	return out


static func standing_words(s: Node) -> String:
	## the posting's task and medals, a line each, for a tooltip or a page
	var p: Dictionary = posting(posting_of(s.config))
	if p.is_empty():
		return ""
	var lines: Array = ["Posting %s, %s: %s" % [number_of(str(p["id"])), str(p["name"]), str(p.get("task", ""))]]
	for t in standing(s):
		lines.append("%s: %s" % [str(MEDAL_NAMES.get(str(t["medal"]), t["medal"])).to_upper(), str(t["text"])])
		for n in t["now"]:
			lines.append("    now: " + str(n))
	lines.append("Each medal asks its own and those below it. They are judged when the war ends.")
	return "\n".join(PackedStringArray(lines))


static func standing_brief(s: Node) -> String:
	## the same in two or three lines, for the Rules' head (a page's words have to fit under it at 1440×900)
	var p: Dictionary = posting(posting_of(s.config))
	if p.is_empty():
		return ""
	var medals: Array = []
	for t in standing(s):
		medals.append("%s: %s (now: %s)" % [str(MEDAL_NAMES.get(str(t["medal"]), t["medal"])), str(t["text"]).trim_suffix("."), "; ".join(PackedStringArray(t["now"]))])
	return "Posting %s, %s: %s\n%s.   Each medal asks its own and those below it, judged when the war ends." % [number_of(str(p["id"])), str(p["name"]), str(p.get("task", "")),
		".   ".join(PackedStringArray(medals))]


static func _yes(b: bool) -> String:
	return "yes" if b else "no"


static func _yes_but(held: bool, s: Node, region: String) -> String:
	## "yes", or "no: Redfield is Captain Oren's" (v2.8.7, M6: the lands still wanting, when three or fewer)
	if held:
		return "yes"
	var want: String = BoardFacts.missing_words(s.world, s.map, region, YOU, s.name_of, s.hex_name)
	return "no" if want == "" else "no: " + want


static func _wanting(s: Node, region: String) -> String:
	var want: String = BoardFacts.missing_words(s.world, s.map, region, YOU, s.name_of, s.hex_name)
	return "" if want == "" else "; now " + want


static func _land_name(s: Node, id: String) -> String:
	var td: Variant = s.map.get_territory(id)
	return str(td.display_name) if td != null and str(td.display_name) != "" else id


static func _so_far(term: Dictionary, s: Node) -> String:
	## v2.11 (three crosses, and nothing of how near he came): "1 of 3", for what a medal counts
	for c in term.get("all", []):
		if str(c[0]) in ["walkins", "capitals", "lands"] and not _holds(c, s):
			var m: RegExMatch = RegEx.create_from_string("\\d+ of \\d+").search(term_now(c, s))
			if m != null:
				return m.get_string()
	return ""


static func term_now(c: Array, s: Node) -> String:
	## one condition as it stands this round, in words
	var st: Dictionary = s.stats.get(YOU, {})
	var played: int = rounds_played(s)
	match str(c[0]):
		"win":
			return "settled when the war ends"
		"alive":
			return "still on the map: " + _yes(_holds(c, s))
		"early":
			return "settled when the war ends (won before round %d)" % int(s.rounds_total())
		"by_round":
			return "won by round %d; %s played so far" % [int(c[1]), "1 round" if played == 1 else "%d rounds" % played]
		"walkins":
			return "lands taken as their men marched out: %d of %d" % [int(st.get("walkins", 0)), int(c[1])]
		"unwalked":
			return "lost as our men marched out: %d of %d allowed" % [int(st.get("walked", 0)), int(c[1]) if c.size() > 1 else 0]
		"land":
			return "%s yours: %s" % [_land_name(s, str(c[1])), _yes(_holds(c, s))]
		"lands":
			return "lands held: %d of %d" % [MapLib.player_territory_ids(s.world, YOU).size(), int(c[1])]
		"region":
			return "%s held whole: %s" % [str(s.map.region_names.get(str(c[1]), str(c[1]).capitalize())), _yes_but(_holds(c, s), s, str(c[1]))]
		"regions":
			return "whole regions held: %d of %d" % [_regions(s, YOU), int(c[1])]
		"rival_regions":
			var pid: String = _seat_of(s, str(c[1]))
			return "%s's whole regions: %d (at most %d)" % [Career.commander_name(str(c[1])), _regions(s, pid) if pid != "" else 0, int(c[2])]
		"capitals":
			var n := 0
			for e in s.capital_log:
				if str(e.get("by", "")) == YOU:
					n += 1
			return "capitals taken: %d of %d" % [n, int(c[1])]
		"capital_safe":
			return "your capital never fallen: " + _yes(_holds(c, s))
		"kept":
			return "%s yours every round so far: %s" % [_land_name(s, str(c[1])), _yes(_holds(c, s))]
		"region_from":
			if played < int(c[2]):
				return "%s held whole from round %d (round %d now)%s" % [str(s.map.region_names.get(str(c[1]), str(c[1]).capitalize())), int(c[2]), played + 1, _wanting(s, str(c[1]))]
			return "%s held whole from round %d, so far: %s" % [str(s.map.region_names.get(str(c[1]), str(c[1]).capitalize())), int(c[2]), _yes_but(_holds(c, s), s, str(c[1]))]
		"land_from":
			if played < int(c[2]):
				return "%s yours from round %d (round %d now)" % [_land_name(s, str(c[1])), int(c[2]), played + 1]
			return "%s yours from round %d: %s so far" % [_land_name(s, str(c[1])), int(c[2]), _yes(_holds(c, s))]
		"out":
			return "%s put out by your hand: %s so far" % ["a rival" if int(c[1]) == 1 else "%d rivals" % int(c[1]), _yes(_holds(c, s))]
		"patient":
			return "no rival's land taken before round %d: %s so far" % [int(c[1]), _yes(_holds(c, s))]
		"spread":
			var where := {}
			for t in MapLib.player_territory_ids(s.world, YOU):
				var td: Variant = s.map.get_territory(str(t))
				if td != null:
					where[str(td.region)] = true
			return "regions with a land of yours: %d of %d" % [where.size(), int(c[1])]
		"spared":
			return "no land taken from %s: %s so far" % [Career.commander_name(str(c[1])), _yes(_holds(c, s))]
		"how":
			return "settled when the war ends"
		"order":
			var o: Dictionary = s.call("orders_of", YOU) if s.has_method("orders_of") else {}
			return "secret order: %d of %d done" % [int(o.get("done", 0)), int(o.get("of", 0))] if int(o.get("of", 0)) > 0 else "secret order: not dealt yet"
	return "settled when the war ends"


static func rounds_played(session: Node) -> int:
	var h: Array = session.history
	return int((h[-1] as Dictionary).get("round", h.size() - 1)) if not h.is_empty() else 0


static func _holds(c: Array, s: Node) -> bool:
	## one condition, read from the war as it ended
	var st: Dictionary = s.stats.get(YOU, {})
	match str(c[0]):
		"win": ## the war is ours
			return str(s.winner) == YOU
		"alive": ## still on the map
			return s.world.players.has(YOU) and s.world.players[YOU].alive
		"early": ## won before the round limit (80% of the map, or the last standing)
			return str(s.winner) == YOU and bool(s.early) and rounds_played(s) < s.rounds_total()
		"by_round": ## won in n rounds or fewer
			return str(s.winner) == YOU and rounds_played(s) <= int(c[1])
		"walkins": ## lands walked into that another commander had marched out of
			return int(st.get("walkins", 0)) >= int(c[1])
		"unwalked": ## nobody walked into a land of ours (or no more than n times)
			return int(st.get("walked", 0)) <= (int(c[1]) if c.size() > 1 else 0)
		"land": ## ours at the end
			return _owner(s, str(c[1])) == YOU
		"lands": ## n lands or more at the end
			return MapLib.player_territory_ids(s.world, YOU).size() >= int(c[1])
		"region": ## a whole region ours at the end
			return MapLib.holds_region(s.world, s.map, YOU, str(c[1]))
		"regions": ## n whole regions ours at the end
			return _regions(s, YOU) >= int(c[1])
		"rival_regions": ## the commander (by AI id) holds no more than n whole regions at the end
			var pid: String = _seat_of(s, str(c[1]))
			return pid == "" or _regions(s, pid) <= int(c[2])
		"capitals": ## capitals taken by our own hand
			var n := 0
			for e in s.capital_log:
				if str(e.get("by", "")) == YOU:
					n += 1
			return n >= int(c[1])
		"capital_safe": ## ours never fell
			for e in s.capital_log:
				if str(e.get("pid", "")) == YOU:
					return false
			return true
		"kept": ## a land ours at the end of every round (the round-by-round holdings are the seam's; without them, at the end)
			for snap in s.history:
				var own: Variant = (snap as Dictionary).get("own")
				if typeof(own) == TYPE_DICTIONARY and str((own as Dictionary).get(str(c[1]), YOU)) != YOU:
					return false
			return _owner(s, str(c[1])) == YOU
		"region_from": ## a whole region ours at the end of every round from round n (the seam's holdings; without them, at the end).
			## Round n has to have been played: a war won before it never held the region "from round n" (RV-009 F4)
			if rounds_played(s) < int(c[2]) or not MapLib.holds_region(s.world, s.map, YOU, str(c[1])):
				return false
			var members: PackedStringArray = MapLib.region_members(s.map, str(c[1]))
			for snap in s.history:
				var own2: Variant = (snap as Dictionary).get("own")
				if int((snap as Dictionary).get("round", 0)) < int(c[2]) or typeof(own2) != TYPE_DICTIONARY:
					continue
				for land in members:
					if str((own2 as Dictionary).get(land, YOU)) != YOU:
						return false
			return true
		"out": ## n rivals put out of the war by our own hand: the story's "out" facts (engine/story.gd: who fell, and
			## who took his last land), each rival counted once. One who fell to another commander isn't ours (RV-009 F1);
			## a war without the story (a build before it) can't say, so it counts none
			var ours := {}
			for snap in s.history:
				var story: Variant = (snap as Dictionary).get("story")
				if typeof(story) != TYPE_ARRAY:
					continue
				for f in story:
					if typeof(f) == TYPE_DICTIONARY and str(f.get("kind", "")) == "out" and str(f.get("by", "")) == YOU and str(f.get("from", "")) not in ["", YOU]:
						ours[str(f["from"])] = true
			return ours.size() >= int(c[1])
		"patient": ## v2.8: no land taken from a rival commander before round n (the story's "took", "walkin" and "capital"
			## facts by us; a neutral land is fair game). A war without the story can't say, so it holds
			for snap in s.history:
				if int((snap as Dictionary).get("round", 0)) >= int(c[1]):
					continue
				if _struck(snap, YOU, ""):
					return false
			return true
		"land_from": ## v2.8: a land ours at the end of every round from round n (which has to have been played), and at the end
			if rounds_played(s) < int(c[2]) or _owner(s, str(c[1])) != YOU:
				return false
			for snap in s.history:
				var own3: Variant = (snap as Dictionary).get("own")
				if int((snap as Dictionary).get("round", 0)) >= int(c[2]) and typeof(own3) == TYPE_DICTIONARY and str((own3 as Dictionary).get(str(c[1]), YOU)) != YOU:
					return false
			return true
		"spread": ## v2.8: lands held in n regions or more at the end (one land is enough in each)
			var where := {}
			for t in MapLib.player_territory_ids(s.world, YOU):
				var td: Variant = s.map.get_territory(str(t))
				if td != null:
					where[str(td.region)] = true
			return where.size() >= int(c[1])
		"spared": ## v2.8: never a land taken from this commander (by AI id), the whole war through
			var them: String = _seat_of(s, str(c[1]))
			if them == "":
				return true
			for snap in s.history:
				if _struck(snap, YOU, them):
					return false
			return true
		"how": ## won this way: "capitals" (by the crowns), "orders" (by the sealed orders), "domination", "conquest", "points" (the seam's outcome)
			if str(s.winner) != YOU or not s.has_method("outcome"):
				return false
			return str((s.outcome() as Dictionary).get("how", "")) == str(c[1])
		"order": ## the secret order carried out, by the session's answer: {} is no order (a war without them, or a
			## build before Secret orders), and an order is done when done == of with of > 0
			return _order_done(s.call("orders_of", YOU) if s.has_method("orders_of") else {})
	push_warning("tour: no such condition '%s'" % str(c[0]))
	return false


static func _struck(snap: Variant, by: String, from: String) -> bool:
	## whether `by` took a land this round (snap: a history entry) from `from`, or from any rival commander when ""
	var story: Variant = (snap as Dictionary).get("story") if typeof(snap) == TYPE_DICTIONARY else null
	if typeof(story) != TYPE_ARRAY:
		return false
	for f in story:
		if typeof(f) != TYPE_DICTIONARY or not (str(f.get("kind", "")) in ["took", "walkin", "capital"]) or str(f.get("by", "")) != by:
			continue
		var whose: String = str(f.get("from", ""))
		if from != "" and whose == from:
			return true
		if from == "" and whose != by and whose != "" and whose != "neutral" and not whose.begins_with("__"):
			return true
	return false


static func _order_done(o: Dictionary) -> bool:
	return int(o.get("of", 0)) > 0 and int(o.get("done", 0)) >= int(o.get("of", 0))


static func _owner(s: Node, land: String) -> String:
	var ts: Variant = s.world.get_territory(land)
	return str(ts.owner) if ts != null else ""


static func _regions(s: Node, pid: String) -> int:
	var n := 0
	for r in s.map.region_bonus.keys():
		if MapLib.holds_region(s.world, s.map, pid, str(r)):
			n += 1
	return n


static func _seat_of(s: Node, ai_id: String) -> String:
	for seat in s.seats:
		if str(seat.get("ai", "")) == ai_id:
			return str(seat["id"])
	return ""


# ================================================================ the war's end

static func war_ended(session: Node) -> Dictionary:
	## Called once by the ending (game/ui/game_over.gd) when `session.config` has "tour". Judges the
	## war, keeps the best medal, and says what the ceremony and the Road should show:
	##   {"posting", "name", "medal" (this war's), "was" (held before), "next" (the posting to go on to),
	##    "best" (held now), "won" (the war itself: a medal can be earned in a war lost, holding a pass),
	##    "rounds", "opened": [ids whose seals this broke], "baton" (the Road
	##    finished by this war), "terms": [{"medal", "text", "met"}], "counted" (written to the Road),
	##    "unsaved" (only when the write was tried and failed: the ending can say the medal wasn't kept),
	##    "tutorial" (only when the war was the tutorial, won: First Command's, v2.8)}
	## Empty when the war wasn't a posting, or was the tutorial lost. Asked again for the same war, it answers the same and
	## counts nothing twice.
	var j: Dictionary = judge(session)
	if j.is_empty():
		return {}
	## v2.8: the tutorial counts as First Command when it's won. A tutorial lost moves nothing on the Road (it isn't
	## a try at the posting: the player chose to learn, not to take it)
	var from_tutorial: bool = tutorial(session.config)
	if from_tutorial and str(j["medal"]) == "":
		return {}
	var id: String = str(j["posting"])
	var p: Dictionary = posting(id)
	var leg: int = maxi(1, leg_of(id))
	var data: Dictionary = _read()
	var last: Variant = data.get("last", {})
	var war: String = str(session.war_id)
	if war != "" and typeof(last) == TYPE_DICTIONARY and str((last as Dictionary).get("war", "")) == war and typeof((last as Dictionary).get("result")) == TYPE_DICTIONARY:
		return _result((last as Dictionary)["result"])
	var road_before: Dictionary = _progress_in(data)
	var before: Dictionary = _progress_in(data, postings_of(leg))
	var open_before: Array = open_ids(before) if leg == 1 else leg2_open_ids(road_before, before)
	var was: String = str(before[id]["medal"])
	var medal: String = str(j["medal"])
	var rounds: int = int(j["rounds"])
	var entry: Dictionary = (before[id] as Dictionary).duplicate()
	var won_war: bool = str(session.winner) == YOU
	entry["tries"] = int(entry["tries"]) + 1
	if won_war:
		entry["wins"] = int(entry["wins"]) + 1
	if medal != "":
		if int(RANK[medal]) > int(RANK[was]):
			entry["medal"] = medal
			entry["rounds"] = rounds
			if from_tutorial:
				entry["tutorial"] = true
			else:
				entry.erase("tutorial")
		elif medal == was and not from_tutorial and (int(entry["rounds"]) == 0 or rounds < int(entry["rounds"]) or bool(entry.get("tutorial", false))):
			## (the tutorial only ever raises the medal: its five staged rounds never stand for the posting's own war,
			## and the posting's own war at the medal the tutorial gave becomes the record)
			entry["rounds"] = rounds
			entry.erase("tutorial")
	var kept: Dictionary = data.get("postings", {}) if typeof(data.get("postings")) == TYPE_DICTIONARY else {}
	kept[id] = entry
	data["postings"] = kept
	var after: Dictionary = _progress_in(data, postings_of(leg))
	var road_after: Dictionary = _progress_in(data)
	var opened: Array = []
	for o in (open_ids(after) if leg == 1 else leg2_open_ids(road_after, after)):
		if not open_before.has(o):
			opened.append(o)
	var terms: Array = []
	for term in p["terms"]:
		terms.append({"medal": str(term["medal"]), "text": str(term["text"]), "met": bool((j["met"] as Dictionary).get(str(term["medal"]), false)),
			"done": bool((j["own"] as Dictionary).get(str(term["medal"]), false)), "so_far": _so_far(term, session)})
	var result := {"posting": id, "name": str(p["name"]), "medal": medal, "was": was,
		"next": next_id(after, id) if leg == 1 else leg2_next(road_after, after, id),
		"best": str(entry["medal"]), "won": won_war, "rounds": rounds, "opened": opened,
		"baton": leg == 1 and baton(after) and not baton(before), "terms": terms}
	if leg == 2:
		result["leg"] = 2 ## (the Road shows its second sheet)
		if leg2_done(after) and not leg2_done(before):
			result["leg2_done"] = true
	elif leg2_open(road_after) and not leg2_open(road_before):
		result["leg2_opened"] = true ## (the Far Postings' seals break with this war)
	if from_tutorial:
		result["tutorial"] = true ## (the ending offers the Road; the Road says where the medal was won)
	data["last"] = {"war": war, "result": result}
	data["fresh"] = result ## what the Road hasn't shown yet: the medal set in its place, the seal broken
	## RV-009 F2: the ending is told whether the medal was kept. "counted": written to the Road; "unsaved": the
	## write was tried and failed (a test or probe writes nothing, and is neither)
	var saved: int = _write(data)
	var out: Dictionary = result.duplicate()
	out["counted"] = saved == 1
	if saved < 0:
		out["unsaved"] = true
		push_warning("tour: the Road couldn't be written to %s; this war's result isn't kept" % PATH)
	return out


static func credit_tutorial() -> Dictionary:
	## v2.8: a tutorial won before the Road counted it is First Command's, the first time the Road opens after. The
	## career's log (game/core/career.gd, the last 80 wars) says a war was the tutorial, on First Command's map, and
	## won; it doesn't say what was done in it, so the credit is bronze and silver and gold are left to earn. Looked
	## for once. Returns the result it set for the Road to show (as `fresh`), or {} when there was nothing to credit.
	## Only a player's own Road: a test, probe or trial writes none, and so credits none
	if not writes():
		return {}
	var data: Dictionary = _read()
	if data.has("tutorial_credit"):
		return {}
	var ground: String = map_of(posting(TUTORIAL_POSTING)).get_file().get_basename()
	var won_one: Dictionary = {}
	var wars: Variant = Career.read().get("log", [])
	if typeof(wars) == TYPE_ARRAY:
		for e in wars:
			if typeof(e) == TYPE_DICTIONARY and bool(e.get("tutorial", false)) and bool(e.get("won", false)) and str(e.get("map", "")) == ground:
				if won_one.is_empty() or int(e.get("rounds", 0)) < int(won_one.get("rounds", 0)):
					won_one = e
	var before: Dictionary = _progress_in(data)
	data["tutorial_credit"] = str(won_one.get("id", "")) ## (looked: never again)
	if won_one.is_empty() or won(before, TUTORIAL_POSTING):
		_write(data)
		return {}
	var id := TUTORIAL_POSTING
	var p: Dictionary = posting(id)
	var entry: Dictionary = (before[id] as Dictionary).duplicate()
	entry["medal"] = "bronze"
	entry["rounds"] = maxi(1, int(won_one.get("rounds", 0)))
	entry["tries"] = int(entry["tries"]) + 1
	entry["wins"] = int(entry["wins"]) + 1
	entry["tutorial"] = true
	var kept: Dictionary = data.get("postings", {}) if typeof(data.get("postings")) == TYPE_DICTIONARY else {}
	kept[id] = entry
	data["postings"] = kept
	var after: Dictionary = _progress_in(data)
	var opened: Array = []
	for o in open_ids(after):
		if not open_ids(before).has(o):
			opened.append(o)
	var terms: Array = []
	for term in p["terms"]:
		terms.append({"medal": str(term["medal"]), "text": str(term["text"]), "met": str(term["medal"]) == "bronze"})
	var result := {"posting": id, "name": str(p["name"]), "medal": "bronze", "was": "", "next": next_id(after, id), "best": "bronze",
		"won": true, "rounds": int(entry["rounds"]), "opened": opened, "baton": baton(after), "terms": terms, "tutorial": true, "credited": true}
	if typeof(data.get("fresh")) != TYPE_DICTIONARY or (data["fresh"] as Dictionary).is_empty():
		data["fresh"] = result ## (the Road shows it as it would a war's, unless a war's result is still waiting there)
	return result if _write(data) == 1 else {}


static func fresh() -> Dictionary:
	## the last war's result, if the Road hasn't shown it yet (`seen` puts it away)
	var f: Variant = _read().get("fresh", {})
	return _result(f) if typeof(f) == TYPE_DICTIONARY else {}


static func _result(d: Dictionary) -> Dictionary:
	## a result read back from the file is the one that was written (JSON keeps every number as a float), and
	## counted: it's there
	if d.is_empty():
		return d ## (nothing to show stays nothing)
	if d.has("rounds"):
		d["rounds"] = int(d["rounds"])
	d["counted"] = true
	return d


static func seen() -> void:
	var data: Dictionary = _read()
	if data.has("fresh"):
		data.erase("fresh")
		_write(data)


static func brief(config: Dictionary) -> Dictionary:
	## for the war's own screens (the pause menu, an objective card): the posting a war is, with its
	## task and what each medal asks. Empty in an ordinary war
	var t: Variant = config.get("tour", {})
	if typeof(t) != TYPE_DICTIONARY:
		return {}
	var p: Dictionary = posting(str((t as Dictionary).get("posting", "")))
	if p.is_empty():
		return {}
	var terms: Array = []
	for term in p["terms"]:
		terms.append({"medal": str(term["medal"]), "text": str(term["text"])})
	return {"posting": str(p["id"]), "number": number_of(str(p["id"])), "name": str(p["name"]), "place": place_of(p), "task": str(p["task"]), "brief": str(p["brief"]), "terms": terms}
