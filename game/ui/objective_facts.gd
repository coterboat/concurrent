## v2.7 what the war's screen shows of the new ways to win, read from the session in one place (contracts 1 and 2,
## docs/V27_PLAN.md; the rules lane's docs/v27/rules.md has the shapes):
##   config["victory"]       "domination" | "capitals" | "orders"
##   session.orders_of(pid)  {"kind", "title", "text", "lands", "done", "of", "complete"} (+ "rival", "was")
##   session.crowns()        {"need": n, "crowns": [{"land", "home", "holder"}], "claim": {"by", "since"} or {}}
##   session.outcome()       {"winner", "how", "detail"}
## and the claim (rules 24): reaching the goal as a round ends is a claim, told to the table; it wins if it still
## stands as the next round ends. A claim on the orders reveals that order to everyone (claimants, revealed).
## Display only. The screens show a human only their own order, and only on their own turn in a hotseat war (viewer);
## a claimant's order is everyone's to see.
extends RefCounted

const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Session := preload("res://game/core/session.gd")
const Style := preload("res://game/core/style.gd")
const BoardFacts := preload("res://game/core/board_facts.gd")

const CLOSE_SHARE := 0.2 ## a rival is "close to something" with this share of his order (or 1 step) to go


static func victory(s: Node) -> String:
	if s == null:
		return "domination"
	return str(s.config.get("victory", "domination"))


static func orders_war(s: Node) -> bool:
	return victory(s) == "orders"


static func capital_war(s: Node) -> bool:
	return victory(s) == "capitals"


static func crowns_at_deployment(s: Node) -> bool:
	## a Capital war names its capitals at deployment, sealed and all at once: the draft's first claim is no capital
	## (the rules lane's last pass: the last chooser placed his crown knowing where everyone's stood)
	return capital_war(s) and s.map != null and Session.Victory.deploy_capital(s.map)


# ================================================================ Secret orders

static func orders(s: Node, pid: String) -> Dictionary:
	## the sealed order a commander holds ({} in a war without them, or before they're dealt)
	if s == null or s.world == null or pid == "" or not orders_war(s):
		return {}
	return s.orders_of(pid) if s.has_method("orders_of") else {}


static func claim_round(s: Node, pid: String) -> int:
	## the round a commander's standing claim was made (0: none stands)
	if s == null or s.world == null or not s.world.players.has(pid):
		return 0
	return int(s.world.players[pid].get("claim")) if s.world.players[pid].get("claim") != null else 0


static func claimants(s: Node) -> Array:
	## the commanders whose claim stands now, in seat order (a Capital war has one at most)
	var out: Array = []
	if s == null or s.world == null:
		return out
	for seat in s.seats:
		var pid: String = str(seat["id"])
		if s.world.players.has(pid) and s.world.players[pid].alive and claim_round(s, pid) > 0:
			out.append(pid)
	return out


static func revealed(s: Node, pid: String) -> Dictionary:
	## a claimant's order: public once the claim is made ({} for anyone without a standing claim)
	return orders(s, pid) if claim_round(s, pid) > 0 else {}


static func breaks(s: Node, pid: String, o: Dictionary) -> String:
	## what breaks a claim on this order, said to a rival: "Take one of its lands from Varek."
	var t: String = to_break(s, pid, o)
	return t.substr(0, 1).to_upper() + t.substr(1) + "."


static func to_break(s: Node, pid: String, o: Dictionary, who: String = "") -> String:
	## the same as a phrase to go after "To break it, ": "take 2 lands from Varek" (`who`: the name to use, his own
	## by default; never "him", since a commander may be a woman)
	if who == "":
		who = s.name_of(pid)
	var lands: Array = o.get("lands", [])
	match str(o.get("kind", "")):
		"lands":
			var k: int = maxi(1, MapLib.player_territory_ids(s.world, pid).size() - int(o.get("of", 0)) + 1)
			return "take %s from %s" % [Style.plural(k, "land"), who]
		"holds":
			var held := 0
			for t in lands:
				if s.world.get_territory(str(t)) != null and s.world.get_territory(str(t)).owner == pid:
					held += 1
			var k2: int = maxi(1, held - int(o.get("of", 0)) + 1)
			return "take %s of the lands it names from %s" % ["one" if k2 == 1 else str(k2), who]
		"break":
			if not lands.is_empty():
				return "take %s from %s" % [s.hex_name(str(lands[0])), who]
		"regions":
			## v2.11 (a Secret-orders player surged for Eastshore to break Hask's claim, and Hask had made another region whole):
			## the regions it names always break it; the one of his choosing only while he has no other
			var rs: Array = o.get("regions", [])
			var nm: Array = rs.map(func(r): return str(s.map.region_names.get(str(r), str(r))))
			if not nm.is_empty():
				return "take a land of %s from %s" % [" or ".join(PackedStringArray(nm)), who]
		"road":
			return "cut the road: take one of %s lands on it" % Style.owns(who)
	return "take one of its lands from %s" % who


static func holding(s: Node, o: Dictionary) -> String:
	## the same, said to the claimant: what he must keep
	match str(o.get("kind", "")):
		"lands":
			return "Hold %d lands or more: every one they take counts." % int(o.get("of", 0))
		"break":
			return "Hold the capital you took."
	return "Hold every land of it: one taken, and the claim is broken."


static func viewer(s: Node) -> String:
	## whose order the screen may show now. One human at the table: theirs, all war, while they're in it. Two or
	## more (hotseat): the commander whose turn it is, and only on their turn (deploying, writing, marching)
	if s == null or s.world == null:
		return ""
	var humans: Array = []
	for seat in s.seats:
		if str(seat.get("kind", "")) == "human":
			humans.append(str(seat["id"]))
	if humans.size() == 1:
		var pid: String = humans[0]
		var alive: bool = s.world.players.has(pid) and s.world.players[pid].alive
		return pid if alive and s.phase != Session.Phase.NONE and s.phase != Session.Phase.DRAFT and s.phase != Session.Phase.GAME_OVER else ""
	if s.phase in [Session.Phase.OPENING, Session.Phase.PLANNING, Session.Phase.MANEUVER] and s.is_human(s.planner):
		return str(s.planner)
	return ""


static func to_go(o: Dictionary) -> int:
	return maxi(0, int(o.get("of", 0)) - int(o.get("done", 0)))


static func close(o: Dictionary) -> bool:
	## nearly there: a rival the advisor may say is "close to something". Only an order of three steps or more: a
	## Reckoning is one step (take the capital), and its claim tells the table the moment it's taken
	var of: int = int(o.get("of", 0))
	return of >= 3 and not bool(o.get("complete", false)) and to_go(o) <= maxi(1, ceili(of * CLOSE_SHARE))


static func progress_words(s: Node, o: Dictionary) -> String:
	## the order's progress in its own terms: "4 of 9 lands held", "2 lands still to take", "Varek has 3 lands left"
	var done: int = int(o.get("done", 0))
	var of: int = int(o.get("of", 0))
	var left: int = to_go(o)
	match str(o.get("kind", "")):
		"regions", "lands":
			return "%d of %d lands held" % [done, of]
		"holds":
			return "%d of %d held" % [done, of]
		"road":
			return "the road is open" if left == 0 else "%s still to take" % Style.plural(left, "land")
		"break":
			## a Reckoning: take a named rival's capital and hold it as a round ends
			if bool(o.get("complete", false)):
				return "the capital is taken" + ("" if s.phase == Session.Phase.GAME_OVER or s.phase != Session.Phase.PLANNING and s.pre_world != null and not s.conquest() and int(s.pre_world.round) >= s.rounds_total() else ": hold it")
			var rival: String = str(o.get("rival", ""))
			if s.world != null and s.world.players.has(rival) and not s.world.players[rival].alive and s.phase == Session.Phase.RECAP:
				return "%s is out of the war" % s.name_of(rival)
			var at: Array = o.get("lands", [])
			if str(o.get("took", "")) != "":
				## (taken once and lost again: that land is the order's, wherever the court has fled to)
				return "%s, the capital we took, is lost: take it back" % s.hex_name(str(o["took"]))
			## v2.11 (a player with this order all war: "the card never names the land"): where it stands, and it moves
			return "%s capital, %s, still stands" % [Style.owns(s.name_of(rival), true), s.hex_name(str(at[0]))] if at.size() == 1 else "%s capital still stands" % Style.owns(s.name_of(rival), true)
	return "%d of %d" % [done, of]


# ================================================================ a Capital war

static func crowns(s: Node, view: Types.World = null) -> Array:
	## the crowns, in seat order: [{"land", "founder", "holder"}]. `view`: the world the table is showing (the battle
	## report's), so a crown changes hands on the plate as it falls in the report, not before
	var out: Array = []
	if s == null or s.world == null or not capital_war(s):
		return out
	out = _real_crowns(s)
	if view != null:
		for c in out:
			var ts: Types.TerritoryState = view.get_territory(str(c["land"]))
			if ts != null:
				c["holder"] = ts.owner
	for c in out:
		if str(c["holder"]) == Types.UNOCCUPIED:
			c["holder"] = ""
	return out


static func _real_crowns(s: Node) -> Array:
	## the session's own answer, in either shape, as [{"land", "founder", "holder"}] ([] when it has none)
	if not s.has_method("crowns"):
		return []
	var got: Variant = s.crowns()
	var list: Array = []
	if typeof(got) == TYPE_DICTIONARY:
		list = (got as Dictionary).get("crowns", [])
	elif typeof(got) == TYPE_ARRAY:
		list = got
	var out: Array = []
	for c in list:
		var d: Dictionary = c
		out.append({"land": str(d.get("land", "")), "founder": str(d.get("founder", d.get("home", ""))), "holder": str(d.get("holder", ""))})
	return out


static func need(s: Node, _cr: Array = []) -> int:
	## the crowns that win
	if s == null or not capital_war(s):
		return 0
	if s.has_method("crowns"):
		var got: Variant = s.crowns()
		if typeof(got) == TYPE_DICTIONARY and int((got as Dictionary).get("need", 0)) > 0:
			return int(got["need"])
	if s.has_method("crowns_needed"):
		return int(s.crowns_needed())
	return 0


static func crown_claim(s: Node) -> Dictionary:
	## a Capital war's standing claim: {"by", "since"}, or {}
	if s == null or not capital_war(s) or not s.has_method("crowns"):
		return {}
	var got: Variant = s.crowns()
	if typeof(got) != TYPE_DICTIONARY:
		return {}
	var c: Dictionary = (got as Dictionary).get("claim", {})
	return c if str(c.get("by", "")) != "" else {}


static func held(cr: Array, pid: String) -> Array:
	## the crown lands a commander holds
	return cr.filter(func(c): return str(c["holder"]) == pid).map(func(c): return str(c["land"]))


static func one_short(s: Node, cr: Array, n: int) -> Array:
	## the commanders still in the war who hold all but one of the crowns that win
	var out: Array = []
	if n < 2:
		return out
	for seat in s.seats:
		var pid: String = str(seat["id"])
		if s.world.players.has(pid) and s.world.players[pid].alive and held(cr, pid).size() == n - 1:
			out.append(pid)
	return out


# ================================================================ how it ended

static func how_won(s: Node) -> String:
	## "has taken the crowns", "has carried out the sealed orders", "on points"… ("" when nobody has won yet)
	if s == null or s.winner == "":
		return ""
	var how := ""
	if s.has_method("outcome"):
		how = str((s.outcome() as Dictionary).get("how", ""))
	elif MapLib.living_player_ids(s.world).size() <= 1:
		how = "conquest"
	elif s.early:
		how = "domination"
	else:
		how = "points"
	var w: String = s.name_of(s.winner)
	match how:
		"capitals":
			return "%s the crowns." % Style.says(w, "holds")
		"orders":
			return "%s sealed orders are carried out." % Style.owns(w, true)
		"conquest":
			return "%s alone." % Style.says(w, "stands")
		"domination":
			return "%s four-fifths of the map." % Style.says(w, "holds")
	return "%s it on points." % Style.says(w, "wins")


static func last_now(s: Node) -> bool:
	## the round being written is the last (v2.11: in the report of the round before, the war's own round is already the
	## next one, and the plate said "wins as this round ends" of round 3 of 4)
	return s.is_last_round() and s.phase in [Session.Phase.PLANNING, Session.Phase.RECAP, Session.Phase.MANEUVER]


static func last_leads(s: Node, cr: Array, v: String) -> String:
	## v2.11 (a Capital-war player, two crowns to one each in the last round: the plate still asked a third of him): who
	## holds the most now, as the last round is judged, in the plate's words
	var most := 0
	var by: Array = []
	for seat in s.seats:
		var n: int = held(cr, str(seat["id"])).size()
		if n > most:
			most = n
			by = [str(seat["id"])]
		elif n == most and n > 0:
			by.append(str(seat["id"]))
	if by.is_empty():
		return "Nobody holds one."
	by.sort_custom(func(a, b): return a == v and b != v)
	var names: Array = by.map(func(x): return "You" if x == v else str(s.name_of(x)))
	if by.size() == 1:
		return "%s the most, %d." % ["You hold" if by[0] == v else Style.says(names[0], "holds"), most]
	return "%s hold %d each: points would decide." % [BoardFacts.froms_said(names, func(x): return x), most]


static func last_said(s: Node) -> String:
	return "The most crowns wins as %s ends." % ("this round" if s.phase == Session.Phase.PLANNING else "the next round")
