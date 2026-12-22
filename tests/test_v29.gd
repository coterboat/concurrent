## v2.9: the two the owner asked for from the pitch book (10 Dec: "these are all good"). The screen only: no rule
## changed, new games are still rules 25. Here, with no screen:
##   doors  pitch 1: the open doors a sheet leaves, live: the seal's walk-ins, worst first, at most three, from what
##          anyone can see (never a rival's orders), gone with the setting off, before the orders step, and with no
##          column out; changing as the sheet does
##   plan   pitch 4: the advisor's plan as the map draws it: each attack numbered, a reason from public facts, the lands
##          it leaves open (Counsel.left_open)
## On screen: probe v29.
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const BoardFacts := preload("res://game/core/board_facts.gd")
const Counsel := preload("res://game/core/counsel.gd")
const OpenDoors := preload("res://game/board/open_doors.gd")
const PlanPreview := preload("res://game/ui/plan_preview.gd")


func run(report: Callable, tree: SceneTree = null) -> void:
	report.call(OpenDoors.words(7) == "up to 7?", "doors: a question at the arrow's head, never a count of men coming (\"%s\")" % OpenDoors.words(7))
	if tree == null:
		return
	var s: Node = _war(tree, 4242)
	report.call(s.phase == Session.Phase.PLANNING, "a war at its orders (%d)" % s.phase)
	_doors(report, s)
	_plan(report, s)
	s.queue_free()


func _war(tree: SceneTree, seed: int) -> Node:
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.new_game({"map": "res://maps/known24.json", "seed": seed, "length": "standard", "timer": 0, "deal": "random", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"},
		{"id": "green", "name": "Governor Quill", "kind": "ai", "ai": "quill", "portrait": "quill"}]})
	var guard := 0
	while s.phase != Session.Phase.PLANNING and guard < 40:
		guard += 1
		match s.phase:
			Session.Phase.DRAFT:
				if s.is_human(s.draft_turn()):
					s.claim(s.draft_pick_for("red"))
				else:
					s.ai_claim()
			Session.Phase.OPENING:
				s.auto_deploy()
				s.lock()
			Session.Phase.CINEMA:
				s.cinema_done()
			Session.Phase.RECAP:
				s.next_round()
			_:
				break
	return s


func _open_pair(s: Node) -> Array:
	## a land of ours beside a rival, and the rival land it can attack: one we can strip bare
	for t in MapLib.player_territory_ids(s.world, "red"):
		var rivals: Array = []
		for n in MapLib.neighbors(s.map, t):
			if s.world.get_territory(n).owner not in ["red", Types.UNOCCUPIED, "neutral"]:
				rivals.append(n)
		if rivals.size() >= 2:
			return [t, rivals[0], rivals[1]]
	return []


func _doors(report: Callable, s: Node) -> void:
	s.auto_deploy()
	if s.plan_step != "orders":
		s.begin_orders()
	report.call(OpenDoors.of(s, true).is_empty(), "doors: no column out, no door open")
	var pair: Array = _open_pair(s)
	report.call(not pair.is_empty(), "doors: a land of ours with two rivals beside it (%s)" % str(pair))
	if pair.is_empty():
		return
	var land: String = pair[0]
	var ts: Types.TerritoryState = s.world.get_territory(land)
	ts.armies = 12
	ts.garrison = 0
	for n in [pair[1], pair[2]]:
		s.world.get_territory(n).armies = 8
	s.set_attack(land, pair[1], 11)
	var doors: Array = OpenDoors.of(s, true)
	var seal: Array = BoardFacts.walk_ins(s.projected_world(), s.map, s.planner, s.sheet())
	report.call(not doors.is_empty() and str(doors[0]["land"]) == land and str(doors[0]["from"]) == pair[2],
		"doors: eleven of twelve sent at %s, the door is open from %s (%s)" % [land, pair[2], str(doors)])
	report.call(doors.size() <= OpenDoors.MOST and doors.size() == mini(seal.size(), OpenDoors.MOST) and str(doors[0]["land"]) == str(seal[0]["land"]),
		"doors: the seal's walk-ins, worst first, at most %d (%d of %d)" % [OpenDoors.MOST, doors.size(), seal.size()])
	report.call(int(doors[0]["max"]) == int(BoardFacts.threat_on(s.projected_world(), s.map, "red", land, {pair[1]: true})["max"]),
		"doors: its figure is what the rival could bring (all he could march and place), not anything he ordered")
	## a rival's sheet written, or not, changes nothing: the doors read no rival's orders
	var before: String = JSON.stringify(doors)
	var other := Types.Sheet.new()
	other.player_id = str(s.world.get_territory(pair[2]).owner)
	s.drafts[other.player_id] = other
	report.call(JSON.stringify(OpenDoors.of(s, true)) == before, "doors: a rival's sheet in the session changes nothing (public facts only)")
	s.drafts.erase(other.player_id)
	## live: fewer sent, the door shuts
	s.set_packet_strength(s.packet_index(land, pair[1]), 3)
	report.call(OpenDoors.of(s, true).filter(func(d): return str(d["land"]) == land).is_empty(), "doors: three sent, nine kept at %s: the door shuts" % land)
	s.set_packet_strength(s.packet_index(land, pair[1]), 11)
	report.call(OpenDoors.of(s, false).is_empty(), "doors: the setting off, no door drawn")
	s.plan_step = "reinforce"
	report.call(OpenDoors.of(s, true).is_empty(), "doors: none while the recruits are placed (no orders yet)")
	s.plan_step = "orders"
	while not s.sheet().packets.is_empty():
		s.remove_packet(0)


func _plan(report: Callable, s: Node) -> void:
	var sheet: Types.Sheet = Counsel.draft(s)
	var pv: Dictionary = PlanPreview.of(s, sheet)
	var targets := {}
	for raw in sheet.packets:
		targets[(raw as Types.Packet).to_id] = true
	report.call((pv["notes"] as Array).size() == targets.size(), "plan: one note for each land the plan attacks (%d)" % targets.size())
	var numbered := true
	var k := 0
	for nt in pv["notes"]:
		k += 1
		numbered = numbered and int(nt["n"]) == k and str(nt["short"]) != "" and str(nt["line"]) != ""
	report.call(numbered, "plan: numbered 1 to %d, each with its few words and its line" % k)
	var arrows_ok := true
	for a in pv["arrows"]:
		arrows_ok = arrows_ok and targets.has(str(a["to"])) and str(a["owner"]) == "red"
	report.call(arrows_ok and (pv["arrows"] as Array).size() >= targets.size(), "plan: its arrows are its own orders, no one else's")
	var open: Array = Counsel.left_open(s, sheet).map(func(o): return str(o["land"]))
	report.call(pv["open"] == open, "plan: the lands ringed are those it leaves open (%s)" % str(open))
	## the reasons, from public facts
	var cap: String = MapLib.capital_of(s.world, s.map, "blue")
	if cap != "":
		var r: Array = PlanPreview.reason(s, cap, {"x": 5})
		report.call(str(r[0]).begins_with("Varek's capital") and str(r[1]).contains("capital"), "plan: a rival's capital says so (\"%s\")" % r[0])
	var r2: Array = PlanPreview.reason(s, _plain_land(s, cap), {"x": 5})
	report.call(str(r2[0]).contains(" against ") or str(r2[0]).begins_with("completes") or str(r2[0]) == "nobody holds it", "plan: any other land, the odds or the region (\"%s\")" % r2[0])


func _plain_land(s: Node, not_this: String) -> String:
	for t in s.world.territories.keys():
		var ts: Types.TerritoryState = s.world.get_territory(str(t))
		if str(t) != not_this and ts.owner == "green" and MapLib.capital_of(s.world, s.map, "green") != str(t):
			return str(t)
	return not_this
