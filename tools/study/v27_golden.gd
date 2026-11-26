## Study (v2.7): the worlds a handful of AI wars end on, to pin in tests/test_v27.gd (its GOLDEN list).
## Run on the code a version starts from, the lines go into the test, and the version must leave them be.
##   $G --headless --path . --script res://tools/study/v27_golden.gd -- rules=23
extends SceneTree

const Types := preload("res://engine/types.gd")
const Autoplay := preload("res://engine/autoplay.gd")
const Combat := preload("res://engine/combat.gd")
const Hash := preload("res://engine/hash.gd")

const WARS := [["known24", 71, 5], ["ring26", 72, 4], ["world30", 73, 4], ["isles24", 74, 3], ["marches18", 75, 2]]
const BRAINS := ["general", "quill", "hask", "imre", "veteran"]
const IDS := ["red", "blue", "green", "gold", "purple"]


func _initialize() -> void:
	var args := {"rules": "23"}
	for a in OS.get_cmdline_user_args():
		var kv: PackedStringArray = str(a).split("=")
		if kv.size() == 2:
			args[kv[0]] = kv[1]
	for g in WARS:
		var m: Types.MapDef = Types.MapDef.from_file("res://maps/%s.json" % g[0])
		m.battle = Combat.MODE_VOLLEYS
		m.scramble = true
		m.maneuvers = true
		m.dig_cap = 3
		m.rules = int(args["rules"])
		m.fire_line = true
		m.capitals = true
		m.fortune = true
		m.levee = 3
		var seats: Array = []
		for k in int(g[2]):
			seats.append({"id": IDS[k], "name": BRAINS[k], "ai": BRAINS[k]})
		var r: Dictionary = Autoplay.play(m, seats, int(g[1]), 0, true)
		print("GOLDEN [\"%s\", %d, %d, \"%s\"]  winner=%s rounds=%d ok=%s" % [g[0], int(g[1]), int(g[2]), Hash.world_hash(r["world"]), r["winner"], int(r["roundsPlayed"]), r["ok"]])
	quit(0)
