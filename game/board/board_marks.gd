## v2.7 (the first lane): which marks a land wears while you plan. The fresh-eyes walk of Dad's first hour
## counted up to five on one land in round 1 (the shield, the number, the recruits' +N, the ≤ or the sword
## plate, the crown) and sword plates on four lands before a shot was fired. The board now points where it
## matters:
## - the sword plate (what could land on a land of yours) in the reinforcement step on the two lands in the
##   worst danger and the capital, and not before the first battles but on the capital; in the orders step
##   only on the lands your sheet marches out of, and the capital: where your orders make the danger;
## - the ≤ (the most an enemy land could hold once its owner places his recruits) stays where it was since
##   v1.13.2, on the enemy lands beside yours: it is on theirs, never one of the five on yours, and it tells
##   you where to put the men you mean to attack with;
## - in the tutorial, each arrives with the lesson that explains it (Tutorial.marks).
## Display only: BoardFacts still knows every threat (the advisor and the tooltip say them).
extends RefCounted

const MapLib := preload("res://engine/map.gd")
const Types := preload("res://engine/types.gd")
const Session := preload("res://game/core/session.gd")
const Tutorial := preload("res://game/core/tutorial.gd")

const WORST := 2 ## sword plates in the reinforcement step, besides the capital's


static func apply(gs: Control) -> void:
	gs.board.marks = of(gs.session, gs.board.threats)


static func of(s: Node, threats: Dictionary) -> Dictionary:
	## {threat: {land: true} (the plates that show; null: all), ceiling: "border" | "hover" | "none"}
	var m := {"threat": null, "ceiling": "border"}
	if s == null or s.world == null:
		return m
	if s.phase == Session.Phase.PLANNING:
		var pid: String = s.planner
		var cap: String = MapLib.capital_of(s.world, s.map, pid)
		var show := {}
		if s.plan_step == "orders":
			for raw in s.sheet().packets:
				show[(raw as Types.Packet).from_id] = true
		elif not s.rounds_log.is_empty():
			## the worst few: what could land on it against what will stand there
			var ranked: Array = []
			for t in threats.keys():
				var th: Dictionary = threats[t]
				if bool(th.get("danger", false)) and str(t) != cap:
					ranked.append([float(th["max"]) / float(maxi(1, int(th["held"]))), str(t)])
			ranked.sort_custom(func(a, b): return float(a[0]) > float(b[0]) or (float(a[0]) == float(b[0]) and str(a[1]) < str(b[1])))
			for i in mini(WORST, ranked.size()):
				show[ranked[i][1]] = true
		if cap != "":
			show[cap] = true
		m["threat"] = show
	var t: Dictionary = Tutorial.marks(s)
	if not t.is_empty():
		if not bool(t.get("threat", true)):
			m["threat"] = {}
		if not bool(t.get("ceiling", true)):
			m["ceiling"] = "none"
	return m
