## v2.8, after the bots: the playtester's open bugs, each pinned by the test that first went red on it.
## B-019: ordering an attack that is already on the sheet changed nothing the player could see but the order log
## (a second "Attack ordered" line) and, out of sight, put a lowered column back to the most that could march.
## Order entry only: the sheet that is sealed is what resolves, so no rules gate (no kept war's sheets change).
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Weather := preload("res://engine/weather.gd")
const Facts := preload("res://game/ui/weather_facts.gd")


func run(report: Callable, tree: SceneTree) -> void:
	_b019(report, tree)
	_forecast_words(report)


func _b019(report: Callable, tree: SceneTree) -> void:
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.new_game({"map": "res://maps/known24.json", "seed": 4242, "length": "short", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": ""},
		{"id": "blue", "name": "Oren", "kind": "ai", "ai": "oren"},
		{"id": "green", "name": "Quill", "kind": "ai", "ai": "quill"}]})
	## a land of ours with an enemy beside it, given enough men for a choice of column
	var from := ""
	var to := ""
	for t in MapLib.player_territory_ids(s.world, "red"):
		for n in MapLib.neighbors(s.map, t):
			if from == "" and s.world.get_territory(n).owner != "red":
				from = t
				to = n
	s.world.get_territory(from).armies = 12
	report.call(from != "" and s.set_attack(from, to) == "", "B-019 stage: an attack ordered %s -> %s" % [from, to])
	var idx: int = s.packet_index(from, to)
	var full: int = (s.sheet().packets[idx] as Types.Packet).strength
	s.set_packet_strength(idx, 3)
	var count: int = s.sheet().packets.size()
	var err: String = s.set_attack(from, to)
	var now: int = (s.sheet().packets[s.packet_index(from, to)] as Types.Packet).strength
	report.call(err == "" and full > 3 and now == 3 and s.sheet().packets.size() == count,
		"B-019: ordering the same attack again keeps the column the player lowered (3 of %d, got %d) and adds no packet" % [full, now])
	s.set_attack(from, to, 5)
	report.call((s.sheet().packets[s.packet_index(from, to)] as Types.Packet).strength == 5,
		"B-019: an explicit strength still sets it (5)")
	s.world.get_territory(from).armies = 3
	s.set_attack(from, to)
	var cut: int = (s.sheet().packets[s.packet_index(from, to)] as Types.Packet).strength
	report.call(cut == s.max_attack(from, to, s.packet_index(from, to)) and cut < 5,
		"B-019: a kept column is still held to what can march (%d)" % cut)
	s.queue_free()


func _forecast_words(report: Callable) -> void:
	## the play critic on b2a5766: the plate's NEXT ROUND row said "No crossing by sea touching it this round", as if
	## the storm were already on. The forecast's row says "next round"; THIS ROUND's is the engine's line, unchanged
	var ok := true
	for k in ["storm", "mud", "snow"]:
		var ahead: String = Facts.effect(k, true)
		ok = ok and Facts.effect(k) == Weather.rule_text(k) and not ahead.contains("this round") and ahead != ""
	report.call(ok and Facts.effect("storm", true) == "No crossing by sea touching it next round."
		and Facts.effect("snow", true) == "No surge goes into its lands next round.",
		"the forecast's row says next round (\"%s\"), this round's row the engine's own line (\"%s\")" % [Facts.effect("storm", true), Facts.effect("storm")])
