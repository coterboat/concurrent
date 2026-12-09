## v2.7 (rules 24) two more ways to win a war. A table chooses one (MapDef.victory; game/core/rules.gd):
##
## The same rule ends both: a CLAIM. The commander who reaches the goal as a round ends has made his
## claim, and everyone is told; if it still stands as the next round ends (or as the last round ends),
## the war is his. Everyone else gets that one round to break it.
##
## A CAPITAL WAR. The crowns stay where they were founded. A capital that is taken doesn't flee: its
## captor holds the crown with the land, its walls and its treasury are his, and its founder must come
## and take it back. The claim: more than half the crowns (both, in a duel).
##
## SECRET ORDERS. Every commander is dealt a sealed order once the lands are settled: hold two named
## regions, hold so many lands, take a named rival's capital and hold it, open a road across the map,
## hold the strongholds. A commander sees only their own, until he claims: completing it reveals it.
## If two claims fall due together, the higher score takes it.
##
## In both, a war nobody has won by the last round is settled on points, and the last one standing or
## four-fifths of the map still ends it, as ever. Neither exists in a war for domination, so every war
## from before v2.7 replays untouched. No Node. No UI. Seeded RNG only.
extends RefCounted

const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Income := preload("res://engine/income.gd")
const Rng := preload("res://engine/rng.gd")
const Events := preload("res://engine/events.gd")
const Capitals := preload("res://engine/capitals.gd")
const Setup := preload("res://engine/setup.gd")

const NEUTRAL := "neutral"
const DOMINATION := "domination"
const CAPITALS := "capitals"
const ORDERS := "orders"

## --- the measures, tuned in the arena (docs/v27/rules.md has the tables). The arena may try others on
## the same seeds through `tune` (tools/arena.gd `vt=key:value,...`); the game never sets it.
const MEASURES := {
	"lands": 0.25, ## "hold N lands": a fair share of the map (one seat's) and this share more; three more than he holds at least
	"regions": 0.06, ## "a region and another": the named region whose lands still to take are nearest this share of the map (two, mostly)
	"road": 0.17, ## "the road": through this share of the map in lands still to take
	"holds_most": 6, ## strongholds: the fortresses and passes, when a map has three to this many...
	"walls": 0.66, ## ...this share of them (4 of 6, 3 of 4)
	"ports": 0.6, ## harbours: this share of the ports, on a map with six or more
	"reach": 2, ## a Reckoning's rival: his capital this many lands off at least (fewer only if none is)
	"not_nearly": 3, ## no order is dealt with fewer lands than this still to take
	"hold": 1, ## a claim must be held a round (0: reaching the goal wins at once)
	"need": 0, ## a Capital war's count: 0 more than half the crowns; 1 half of them (two at least)
	"any2": 0, ## a regions order: 0 one named and one of his choosing; 1 any two of his choosing
	"region_any": 1, ## a regions order: 1 the named region and one more of his choosing; 0 the named region alone
	## how hard a commander leans toward his order's lands, kind by kind (engine/ai.gd ORDER_LAND, ORDER_NEAR)
	"w_regions": 2.5, ## (regions are the hardest to hold: 5% done at 1.0 on the Wide World, 23% at 2.5)
	"w_lands": 1.0,
	"w_break": 1.0,
	"w_holds": 1.0,
	"w_road": 1.0,
	## the rivals' grudges (engine/ai.gd aims): full against a rival at g_floor + g_span of his own score and
	## up, nothing below g_floor; g_k scales every temper
	"g_floor": 0.9, ## (0.6, 0.4 tried: the same drama within noise over 240 wars; this one never takes revenge on the weak)
	"g_span": 0.3,
	"g_k": 1.0,
	"cap_border": 0.0, ## the AI's capital claim in a draft: how much each border weighs, times engine/ai.gd CAPITAL_BORDER. 0: v2.6's claim exactly (0.5–1.4 tried: each moved a losing chair to another, and with variety it cost more than it gave)
	"cap_advisor": 1.4, ## ...and the advisor's pick for a human: the quietest lands (1.4: every pick on three maps within one border of the fewest)
	"cap_deploy": 1, ## a Capital war with lands claimed in turn: 1 the capitals are named at deployment, sealed and at once (the first claim is no capital); 0 the first claim, as in any war. (The last to claim won 38% of four-seat Capital wars on the Ring knowing where every other crown stood; named at deployment, 30%)
	"draft_var": 0.5, ## an AI's claim: any within this share of his best, by lot (0: always his best). With 0.7 above, no place in the draft's order loses (docs/v27/rules.md)
	"final": 1, ## a Capital war nobody claimed by the last round: 1 the most crowns wins (points break a tie); 0 points
}
static var tune := {}


static func k(name: String) -> float:
	return float(tune.get(name, MEASURES[name]))


static func capital_war(map: Types.MapDef) -> bool:
	return MapLib.crown_war(map)


static func deploy_capital(map: Types.MapDef) -> bool:
	## v2.7: is a capital named at deployment rather than by the first claim? (a Capital war, cap_deploy)
	return capital_war(map) and k("cap_deploy") >= 1.0


static func orders_war(map: Types.MapDef) -> bool:
	return map != null and map.rules >= 24 and map.victory == ORDERS


static func _commanders(w: Types.World, living_only: bool = true) -> Array:
	var out: Array = []
	var pids: Array = w.players.keys()
	pids.sort()
	for pid in pids:
		if str(pid) == NEUTRAL or str(pid).begins_with("__"):
			continue
		if living_only and not (w.players[pid] as Types.PlayerState).alive:
			continue
		out.append(str(pid))
	return out


# ================================================================ a Capital war: the crowns

static func crowns(w: Types.World) -> Dictionary:
	## every crown, where it was founded: {land: the commander who founded it} (a commander put out
	## of the war leaves his crown where it stands)
	var out := {}
	for pid in _commanders(w, false):
		var c: String = (w.players[pid] as Types.PlayerState).capital
		if c != "":
			out[c] = pid
	return out


static func crown_holders(w: Types.World) -> Dictionary:
	## {land: who holds it now} ("" while it stands empty)
	var out := {}
	var cr: Dictionary = crowns(w)
	for land in cr.keys():
		var ts: Types.TerritoryState = w.get_territory(str(land))
		out[land] = ts.owner if ts != null else Types.UNOCCUPIED
	return out


static func crowns_held(w: Types.World, pid: String) -> int:
	return MapLib.crowns_held(w, pid)


static func crowns_needed(w: Types.World) -> int:
	## more than half of them, and never fewer than three: three at a table of three to five, both in a duel
	## (two of three was one rival's capital, and the Thousand Isles' wars ended by round 3)
	var n: int = crowns(w).size()
	if k("need") >= 1.0:
		return maxi(2, (n + 1) / 2)
	return mini(n, maxi(3, n / 2 + 1))


static func claimant(w: Types.World) -> String:
	## the first commander whose claim stands ("" if nobody's; a Capital war has one at most)
	for pid in claimants(w):
		return pid
	return ""


static func claimants(w: Types.World) -> Array:
	## every commander whose claim stands, in seat-id order
	var out: Array = []
	for pid in _commanders(w):
		if (w.players[pid] as Types.PlayerState).claim > 0:
			out.append(pid)
	return out


static func crowns_upkeep(before: Types.World, w: Types.World, map: Types.MapDef, events: Array, match_seed: int) -> void:
	## The round's end in a Capital war, in place of Capitals.upkeep: every crown that changed hands
	## this round is told (and stays where it is). Whoever takes one raises the captor's levy in the
	## city; a crown taken from its own founder is plundered too (half his cards), as any capital is.
	var cr: Dictionary = crowns(w)
	var lands: Array = cr.keys()
	lands.sort()
	for land in lands:
		var founder: String = str(cr[land])
		var ts: Types.TerritoryState = w.get_territory(str(land))
		var was_ts: Types.TerritoryState = before.get_territory(str(land))
		var was: String = was_ts.owner if was_ts != null else Types.UNOCCUPIED
		if ts == null or ts.owner == was or ts.owner == Types.UNOCCUPIED:
			continue
		var captor: String = ts.owner
		var loot := PackedStringArray()
		var levy := 0
		if w.players.has(captor) and captor != NEUTRAL:
			if was == founder and w.players.has(founder):
				var ps: Types.PlayerState = w.players[founder]
				var hand: Array = Array(ps.cards)
				var rng: RefCounted = Rng.derive_stream(match_seed, w.round, "plunder|" + founder)
				var take: int = (hand.size() + 1) / 2
				for _k in take:
					var i: int = rng.roll_int(0, hand.size() - 1)
					loot.append(str(hand[i]))
					hand.remove_at(i)
				ps.cards = PackedStringArray(hand)
				(w.players[captor] as Types.PlayerState).cards.append_array(loot)
			levy = Capitals.LEVY
			ts.armies += levy
		var ev: Dictionary = Events.capital_taken(founder, str(land), captor, loot, levy)
		ev["crown"] = founder ## a Capital war's crown: it stays with the land
		ev["heldBy"] = was ## who held it as the round began (its founder, or an earlier captor)
		events.append(ev)
		if levy > 0:
			var pev: Dictionary = Events.placed(captor, str(land), levy, ts.armies, 0)
			pev["capitalLevy"] = true
			events.append(pev)
		if not loot.is_empty():
			var cev: Dictionary = Events.cards_captured(founder, captor, loot)
			cev["plunder"] = true
			events.append(cev)


static func _settle_crowns(w: Types.World, map: Types.MapDef, living: Array, events: Array) -> Dictionary:
	## the claim made, held or broken as the round ends; the war, if a claim was held
	var cr: Dictionary = crowns(w)
	if cr.size() < 2:
		return {}
	var need: int = crowns_needed(w)
	var last: bool = w.round >= Setup.rounds_for(map)
	if last and k("final") >= 1.0:
		## the last round: a claim made now counts, and else the most crowns takes the war, points
		## breaking a tie among those who hold the most
		var best := ""
		var best_key := [-1, -1, -1, -1]
		for pid in living:
			var key: Array = [crowns_held(w, str(pid))] + _rank(w, map, str(pid))
			var better := best == ""
			for i in key.size():
				if int(key[i]) != int(best_key[i]):
					better = int(key[i]) > int(best_key[i])
					break
			if better:
				best = str(pid)
				best_key = key
		if best != "" and int(best_key[0]) >= 1:
			var ps0: Types.PlayerState = w.players[best]
			return {"winner": best, "how": CAPITALS, "detail": {"crowns": crown_holders(w), "held": int(best_key[0]), "need": need, "since": ps0.claim if ps0.claim > 0 else w.round, "count": int(best_key[0]) < need}}
	for pid in _commanders(w, false):
		var ps: Types.PlayerState = w.players[pid]
		var held: int = crowns_held(w, pid) if ps.alive else 0
		if held >= need and living.has(pid):
			if k("hold") <= 0.0 or (ps.claim > 0 and ps.claim < w.round) or last:
				return {"winner": pid, "how": CAPITALS, "detail": {"crowns": crown_holders(w), "held": held, "need": need, "since": ps.claim if ps.claim > 0 else w.round}}
			if ps.claim == 0:
				ps.claim = w.round
				events.append({"kind": Types.EVENT_CLAIMED, "how": CAPITALS, "playerId": pid, "held": held, "need": need, "round": w.round})
		elif ps.claim > 0:
			ps.claim = 0
			events.append({"kind": Types.EVENT_CLAIM_BROKEN, "how": CAPITALS, "playerId": pid, "held": held, "need": need, "round": w.round})
	return {}


# ================================================================ Secret orders: the orders themselves
## An order is a Dictionary on its commander (PlayerState.order), so it is saved with the world:
##   {"kind": "regions", "regions": [a], "any": 1}         hold every land of a, and of one more region of his choosing
##   {"kind": "regions", "regions": [a, b]}                (a posting's) hold every land of both
##   {"kind": "lands", "n": N}                             hold N lands
##   {"kind": "break", "rival": pid}                       take the rival's capital yourself and hold it ("broke": true
##                                                         and "took": the land, once taken; with capitals off, take the
##                                                         last of his lands, you alone, "took": ""). If another takes his
##                                                         capital, the court flees and the order follows it; if he falls
##                                                         to another, or to several at once with no capital to take, new
##                                                         orders are dealt (with "was": "break", "rival")
##   {"kind": "road", "from": A, "to": B, "of": n}         hold both, and an unbroken chain of your lands between them
##   {"kind": "holds", "lands": [...], "n": N, "what": w}  hold N of the named lands (w: "strongholds" | "ports")

static func order_of(w: Types.World, pid: String) -> Dictionary:
	return (w.players[pid] as Types.PlayerState).order if w.players.has(pid) else {}


static func road_cost(w: Types.World, map: Types.MapDef, pid: String, a: String, b: String) -> int:
	## the lands a commander must still take to hold a and b joined by a chain of his own: the cheapest
	## path between them, counting every land on it that isn't his (0: the road is open)
	if map.get_territory(a) == null or map.get_territory(b) == null:
		return 99
	var cost := {a: 0 if w.get_territory(a).owner == pid else 1}
	var front: Array = [a]
	while not front.is_empty():
		## (a small graph: the cheapest known land first)
		var at := 0
		for i in front.size():
			if int(cost[front[i]]) < int(cost[front[at]]):
				at = i
		var cur: String = front[at]
		front.remove_at(at)
		if cur == b:
			return int(cost[cur])
		var links: PackedStringArray = MapLib.supply_links(w, map, cur) if w.get_territory(cur).owner == pid else MapLib.neighbors(map, cur)
		for n in links:
			var step: int = 0 if w.get_territory(n).owner == pid else 1
			if not cost.has(n) or int(cost[cur]) + step < int(cost[n]):
				cost[n] = int(cost[cur]) + step
				if not front.has(n):
					front.append(n)
	return int(cost.get(b, 99))


static func reach_cost(w: Types.World, map: Types.MapDef, pid: String, target: String) -> int:
	## the lands a commander must take to reach `target` and take it: the cheapest way from any land of
	## his, counting every land on it that isn't his, the target too
	var cost := {}
	var front: Array = []
	for t in MapLib.player_territory_ids(w, pid):
		cost[t] = 0
		front.append(t)
	while not front.is_empty():
		var at := 0
		for i in front.size():
			if int(cost[front[i]]) < int(cost[front[at]]):
				at = i
		var cur: String = front[at]
		front.remove_at(at)
		if cur == target:
			return int(cost[cur])
		for n in MapLib.neighbors(map, cur):
			var step: int = 0 if w.get_territory(n).owner == pid else 1
			if not cost.has(n) or int(cost[cur]) + step < int(cost[n]):
				cost[n] = int(cost[cur]) + step
				if not front.has(n):
					front.append(n)
	return int(cost.get(target, 99))


static func _break_target(w: Types.World, map: Types.MapDef, o: Dictionary) -> String:
	## the land a Reckoning is after now: the rival's capital as it stands ("" with capitals off)
	return MapLib.capital_of(w, map, str(o.get("rival", ""))) if map.capitals else ""


static func progress(w: Types.World, map: Types.MapDef, pid: String) -> Dictionary:
	## how far along a commander's order is: {"done": n, "of": n} (done == of: complete)
	var o: Dictionary = order_of(w, pid)
	match str(o.get("kind", "")):
		"regions":
			var done := 0
			var of := 0
			for r in o.get("regions", []):
				for t in MapLib.region_members(map, str(r)):
					of += 1
					if w.get_territory(t).owner == pid:
						done += 1
			for other in _best_others(w, map, pid, o):
				for t in MapLib.region_members(map, str(other)):
					of += 1
					if w.get_territory(t).owner == pid:
						done += 1
			return {"done": done, "of": of}
		"lands":
			var n: int = int(o.get("n", 0))
			return {"done": mini(n, MapLib.player_territory_ids(w, pid).size()), "of": n}
		"break":
			var took: String = str(o.get("took", ""))
			var holds_it: bool = bool(o.get("broke", false)) and (took == "" or w.get_territory(took).owner == pid)
			return {"done": 1 if holds_it else 0, "of": 1}
		"road":
			var of3: int = maxi(1, int(o.get("of", 1)))
			return {"done": clampi(of3 - road_cost(w, map, pid, str(o.get("from", "")), str(o.get("to", ""))), 0, of3), "of": of3}
		"holds":
			var held := 0
			for t in o.get("lands", []):
				if w.get_territory(str(t)) != null and w.get_territory(str(t)).owner == pid:
					held += 1
			var n2: int = int(o.get("n", (o.get("lands", []) as Array).size()))
			return {"done": mini(n2, held), "of": n2}
	return {"done": 0, "of": 0}


static func _best_others(w: Types.World, map: Types.MapDef, pid: String, o: Dictionary) -> Array:
	## a regions order's regions of his choosing ("any" of them): the ones nearest done (fewest lands
	## still to take, then the smaller, then by name), never one it names
	var named: Array = o.get("regions", [])
	var cands: Array = []
	var regions: Array = map.region_bonus.keys()
	regions.sort()
	for r in regions:
		if named.has(str(r)):
			continue
		var members: PackedStringArray = MapLib.region_members(map, str(r))
		if members.is_empty():
			continue
		var miss := 0
		for t in members:
			if w.get_territory(t).owner != pid:
				miss += 1
		cands.append([miss, members.size(), str(r)])
	cands.sort_custom(func(a, b):
		if int(a[0]) != int(b[0]):
			return int(a[0]) < int(b[0])
		if int(a[1]) != int(b[1]):
			return int(a[1]) < int(b[1])
		return str(a[2]) < str(b[2]))
	var out: Array = []
	for i in mini(int(o.get("any", 0)), cands.size()):
		out.append(str(cands[i][2]))
	return out


static func complete(w: Types.World, map: Types.MapDef, pid: String) -> bool:
	var p: Dictionary = progress(w, map, pid)
	return int(p["of"]) > 0 and int(p["done"]) >= int(p["of"])


static func lands_of(w: Types.World, map: Types.MapDef, pid: String) -> Array:
	## the lands an order is about, for the map to mark (a count of lands marks none)
	var o: Dictionary = order_of(w, pid)
	var out: Array = []
	match str(o.get("kind", "")):
		"regions":
			for r in o.get("regions", []):
				out.append_array(Array(MapLib.region_members(map, str(r))))
			for other in _best_others(w, map, pid, o): ## (the ones nearest done, for now)
				out.append_array(Array(MapLib.region_members(map, str(other))))
		"break":
			if bool(o.get("broke", false)):
				return [str(o["took"])] if str(o.get("took", "")) != "" else out
			var cap: String = _break_target(w, map, o)
			out = [cap] if cap != "" else Array(MapLib.player_territory_ids(w, str(o.get("rival", ""))))
		"road":
			out = [str(o.get("from", "")), str(o.get("to", ""))]
		"holds":
			for t in o.get("lands", []):
				out.append(str(t))
	return out


static func wanted(w: Types.World, map: Types.MapDef, pid: String) -> Dictionary:
	## the lands not yet his whose taking brings a commander's order nearer: {land: weight}. What his
	## planning leans on (engine/ai.gd); a count of lands wants them all alike, so names none.
	var o: Dictionary = order_of(w, pid)
	var out := {}
	match str(o.get("kind", "")):
		"regions", "holds":
			for t in lands_of(w, map, pid):
				if w.get_territory(str(t)).owner != pid:
					out[str(t)] = 1.0
		"break":
			if bool(o.get("broke", false)):
				var took: String = str(o.get("took", ""))
				if took != "" and w.get_territory(took).owner != pid:
					out[took] = 1.0 ## the capital he took, lost again
				return out
			var cap: String = _break_target(w, map, o)
			if cap != "":
				## the capital, and the lands that open the way to it
				out[cap] = 1.0
				var now: int = reach_cost(w, map, pid, cap)
				for t in map.territory_ids():
					var ts: Types.TerritoryState = w.get_territory(str(t))
					if str(t) == cap or ts.owner == pid:
						continue
					var was: String = ts.owner
					ts.owner = pid
					if reach_cost(w, map, pid, cap) < now:
						out[str(t)] = 0.6
					ts.owner = was
			else:
				for t in MapLib.player_territory_ids(w, str(o.get("rival", ""))):
					out[str(t)] = 1.0
		"road":
			var a: String = str(o.get("from", ""))
			var b: String = str(o.get("to", ""))
			var now: int = road_cost(w, map, pid, a, b)
			## a land is on the road if taking it leaves a shorter way to go
			for t in map.territory_ids():
				var ts: Types.TerritoryState = w.get_territory(str(t))
				if ts.owner == pid:
					continue
				var was: String = ts.owner
				ts.owner = pid
				if road_cost(w, map, pid, a, b) < now:
					out[str(t)] = 1.0
				ts.owner = was
	return out


static func title(o: Dictionary) -> String:
	match str(o.get("kind", "")):
		"regions":
			return "Two Regions"
		"lands":
			return "The Wide Realm"
		"break":
			return "The Reckoning"
		"road":
			return "The Road"
		"holds":
			return "The Harbours" if str(o.get("what", "")) == "ports" else "The Strongholds"
	return ""


static func text(o: Dictionary, map: Types.MapDef, names: Dictionary = {}) -> String:
	## the order in plain words; names: {pid: the commander's name} (a pid stands for itself without one)
	var lead := ""
	if str(o.get("was", "")) == "break":
		var fell: String = str(names.get(str(o.get("rival", "")), str(o.get("rival", ""))))
		lead = "%s %s fallen, and not to you alone. New orders: " % [fell, "have" if _you(fell) else "has"]
	var s := ""
	match str(o.get("kind", "")):
		"regions":
			var rs: Array = []
			for r in o.get("regions", []):
				rs.append(str(map.region_names.get(str(r), str(r).capitalize())))
			if rs.is_empty():
				s = "Hold %s whole regions of your choosing as a round ends." % ["two", "three"][clampi(int(o.get("any", 2)) - 2, 0, 1)]
			elif int(o.get("any", 0)) > 0:
				s = "Hold all of %s, and all of one more region of your choosing, as a round ends." % " and all of ".join(rs)
			else:
				s = "Hold all of %s as a round ends." % " and all of ".join(rs)
		"lands":
			s = "Hold %d lands as a round ends." % int(o.get("n", 0))
		"break":
			var who: String = str(names.get(str(o.get("rival", "")), str(o.get("rival", ""))))
			if bool(o.get("broke", false)):
				if str(o.get("took", "")) != "":
					return "Hold %s, %s capital, which you took, as a round ends." % [_land(map, str(o["took"])), _owns(who)]
				return "%s %s broken, and by your hand." % [who, "are" if _you(who) else "is"]
			## (v2.8.5, K8: the order is read by everyone at the war's end, and the default human seat is called
			## You: "Take your capital", not "Take You's capital". Words only: no outcome reads them)
			var he: String = "you" if _you(who) else "he"
			if map.capitals:
				return "Take %s capital and hold it as a round ends. If it falls to another, the court flees: go after it. If %s %s to another, you'll get new orders." % [_owns(who), he, "fall" if _you(who) else "falls"]
			return "Take the last of %s lands, you alone. If %s %s to another, or to you and another at once, you'll get new orders." % [_owns(who), he, "fall" if _you(who) else "falls"]
		"road":
			s = "Open the road from %s to %s: hold both, joined by your own lands, as a round ends." % [_land(map, str(o.get("from", ""))), _land(map, str(o.get("to", "")))]
		"holds":
			var all: int = (o.get("lands", []) as Array).size()
			var n: int = int(o.get("n", all))
			if str(o.get("what", "")) == "ports":
				s = "Hold every port as a round ends." if n >= all else "Hold %d of the %d ports as a round ends." % [n, all]
			else:
				s = "Hold every fortress and pass as a round ends." if n >= all else "Hold %d of the %d fortresses and passes as a round ends." % [n, all]
	if lead != "" and s != "":
		return lead + s.substr(0, 1).to_lower() + s.substr(1)
	return s


static func _you(who: String) -> bool:
	return who.strip_edges().to_lower() == "you"


static func _owns(who: String) -> String:
	## "Varek's", but "your" (as game/core/style.gd owns(), which the engine doesn't load)
	return "your" if _you(who) else who + "'s"


static func _land(map: Types.MapDef, t: String) -> String:
	var d: Types.TerritoryDef = map.get_territory(t)
	return d.display_name if d != null else t


# ================================================================ Secret orders: the deal

static func kinds_for(map: Types.MapDef, seats: int) -> Array:
	## the orders a map can deal. A duel has no rival to break but the one across the table. (The road
	## is a posting's order only: dealt, a chain of lands across the map was done in 1 war in 25, and the
	## commanders couldn't keep one: docs/v27/rules.md.)
	var out: Array = ["lands"]
	var regions := 0
	for r in map.region_bonus.keys():
		if not MapLib.region_members(map, str(r)).is_empty():
			regions += 1
	if regions >= 2:
		out.append("regions")
	if seats >= 3:
		out.append("break")
	if not _strongholds(map).is_empty():
		out.append("holds")
	out.sort()
	return out


static func _strongholds(map: Types.MapDef) -> Dictionary:
	## {"lands", "n", "what"} for the map's "holds" order, {} if it has none worth an order
	var walls: Array = []
	for t in map.territory_ids():
		if MapLib.has_trait(map, str(t), "fort") or MapLib.has_trait(map, str(t), "pass"):
			walls.append(str(t))
	if walls.size() >= 3 and walls.size() <= int(k("holds_most")):
		return {"lands": walls, "n": int(ceil(k("walls") * walls.size())), "what": "strongholds"}
	var ports: Array = Array(MapLib.trait_ids(map, "port"))
	if ports.size() >= 6:
		return {"lands": ports, "n": int(ceil(k("ports") * ports.size())), "what": "ports"}
	return {}


static func deal(w: Types.World, map: Types.MapDef, match_seed: int, fixed: Dictionary = {}) -> void:
	## Once the lands are settled (dealt, claimed, or drawn by a posting) and before a man is placed:
	## every commander is dealt a sealed order by lot, a different kind for each while the map has
	## kinds to give, none of them nearly done. `fixed` ({pid: order}) is a posting's own orders.
	if not orders_war(map):
		return
	var pids: Array = _commanders(w)
	var rng: RefCounted = Rng.derive_stream(match_seed, 0, "orders|deal")
	var kinds: Array = kinds_for(map, pids.size())
	_shuffle(kinds, rng)
	var seats: Array = pids.duplicate()
	_shuffle(seats, rng)
	var used := {"pairs": {}, "rivals": {}, "ends": {}}
	for pid in pids:
		if typeof(fixed.get(pid)) == TYPE_DICTIONARY and not (fixed[pid] as Dictionary).is_empty():
			(w.players[pid] as Types.PlayerState).order = _fixed(w, map, str(pid), fixed[pid])
			if str(fixed[pid].get("kind", "")) == "break":
				used["rivals"][str(fixed[pid].get("rival", ""))] = pid
	var dealt := {} ## kind -> times dealt
	for pid in pids:
		var fo: Dictionary = (w.players[pid] as Types.PlayerState).order
		if not fo.is_empty():
			dealt[str(fo.get("kind", ""))] = int(dealt.get(str(fo.get("kind", "")), 0)) + 1
	for i in seats.size():
		var pid: String = str(seats[i])
		var ps: Types.PlayerState = w.players[pid]
		if not ps.order.is_empty():
			continue
		## round the table from his place in the lot, the kinds dealt least so far first
		var order: Array = []
		for j in kinds.size():
			order.append(str(kinds[(i + j) % kinds.size()]))
		var by_least: Array = []
		for times in range(0, seats.size() + 1):
			for kind in order:
				if int(dealt.get(kind, 0)) == times:
					by_least.append(kind)
		for kind in by_least:
			var o: Dictionary = _make(str(kind), w, map, pid, rng, used)
			if not o.is_empty():
				ps.order = o
				break
		if ps.order.is_empty():
			ps.order = _make_lands(w, map, pid)
		dealt[str(ps.order.get("kind", ""))] = int(dealt.get(str(ps.order.get("kind", "")), 0)) + 1


static func _fixed(w: Types.World, map: Types.MapDef, pid: String, raw: Dictionary) -> Dictionary:
	## a posting's order, with the measures a dealt one carries filled in where it left them out
	var o: Dictionary = raw.duplicate(true)
	match str(o.get("kind", "")):
		"road":
			if not o.has("of"):
				o["of"] = maxi(1, road_cost(w, map, pid, str(o.get("from", "")), str(o.get("to", ""))))
		"holds":
			if not o.has("n"):
				o["n"] = (o.get("lands", []) as Array).size()
	## (JSON hands numbers back as floats)
	for key in ["n", "of"]:
		if o.has(key):
			o[key] = int(o[key])
	return o


static func _make(kind: String, w: Types.World, map: Types.MapDef, pid: String, rng: RefCounted, used: Dictionary) -> Dictionary:
	match kind:
		"lands":
			return _make_lands(w, map, pid)
		"regions":
			return _make_regions(w, map, pid, rng, used)
		"break":
			return _make_break(w, map, pid, rng, used)
		"holds":
			return _make_holds(w, map, pid)
	return {}


static func _make_lands(w: Types.World, map: Types.MapDef, pid: String) -> Dictionary:
	## a seat's fair share of the map and a quarter more: half the map at four, three-quarters in a duel
	## (where what he starts with was no measure: three lands among a dozen neutral, done by round 3)
	var have: int = MapLib.player_territory_ids(w, pid).size()
	var seats: int = maxi(1, _commanders(w).size())
	var share: int = int(ceil((1.0 / float(seats) + k("lands")) * map.territories.size()))
	return {"kind": "lands", "n": mini(map.territories.size(), maxi(have + int(k("not_nearly")), share))}


static func _make_regions(w: Types.World, map: Types.MapDef, pid: String, rng: RefCounted, used: Dictionary) -> Dictionary:
	## a region nobody else is ordered to take, whose lands still to take are nearest the measure, and
	## one more of his choosing: together never nearly done
	var regions: Array = []
	for r in map.region_bonus.keys():
		if not MapLib.region_members(map, str(r)).is_empty():
			regions.append(str(r))
	regions.sort()
	var floor_n: int = int(k("not_nearly"))
	if k("any2") >= 1.0:
		## (tried: two of his choosing) never with two of them nearly his already
		var o2 := {"kind": "regions", "regions": [], "any": 2}
		var p2: Dictionary = progress_of_order(w, map, pid, o2)
		return o2 if int(p2["of"]) - int(p2["done"]) >= floor_n else {}
	var want: int = maxi(2, int(round(k("regions") * map.territories.size())))
	var best: Array = []
	var best_off := 999
	for r in regions:
		if (used["pairs"] as Dictionary).has(r):
			continue
		var gap := 0
		for t in MapLib.region_members(map, str(r)):
			if w.get_territory(t).owner != pid:
				gap += 1
		if gap < (2 if k("region_any") >= 1.0 else floor_n):
			continue
		var o := {"kind": "regions", "regions": [r], "any": int(k("region_any"))}
		var p: Dictionary = _regions_gap(w, map, pid, o)
		if int(p["of"]) - int(p["done"]) < floor_n:
			continue
		var off: int = absi(gap - want)
		if off < best_off:
			best_off = off
			best = [r]
		elif off == best_off:
			best.append(r)
	if best.is_empty():
		return {}
	var pick: String = str(best[rng.rand_index(best.size())])
	used["pairs"][pick] = pid
	if k("region_any") < 1.0:
		return {"kind": "regions", "regions": [pick]}
	return {"kind": "regions", "regions": [pick], "any": 1}


static func _regions_gap(w: Types.World, map: Types.MapDef, pid: String, o: Dictionary) -> Dictionary:
	return progress_of_order(w, map, pid, o)


static func progress_of_order(w: Types.World, map: Types.MapDef, pid: String, o: Dictionary) -> Dictionary:
	## progress() for an order not (yet) his: what it would say if it were
	var ps: Types.PlayerState = w.players[pid]
	var keep: Dictionary = ps.order
	ps.order = o
	var p: Dictionary = progress(w, map, pid)
	ps.order = keep
	return p


static func _make_break(w: Types.World, map: Types.MapDef, pid: String, rng: RefCounted, used: Dictionary) -> Dictionary:
	## the rival whose capital lies nearest, not next door (so it isn't nearly done), whom nobody else is
	## ordered to break, and not the one ordered to break this commander
	var cands: Array = []
	var best := 999
	for o in _commanders(w):
		if o == pid or (used["rivals"] as Dictionary).has(o) or str((used["rivals"] as Dictionary).get(pid, "")) == o:
			continue
		if MapLib.player_territory_ids(w, o).size() < int(k("not_nearly")):
			continue
		var cost := 3
		var cap: String = MapLib.capital_of(w, map, o) if map.capitals else ""
		if cap != "":
			cost = reach_cost(w, map, pid, cap)
			if cost < 2:
				continue
		## the nearest at the measure or beyond; nearer only when nobody's that far
		var key: int = cost if cost >= int(k("reach")) else 100 + (int(k("reach")) - cost)
		if key < best:
			best = key
			cands = [o]
		elif key == best:
			cands.append(o)
	if cands.is_empty():
		return {}
	var rival: String = str(cands[rng.rand_index(cands.size())])
	used["rivals"][rival] = pid
	return {"kind": "break", "rival": rival}


static func _make_holds(w: Types.World, map: Types.MapDef, pid: String) -> Dictionary:
	var h: Dictionary = _strongholds(map)
	if h.is_empty():
		return {}
	var held := 0
	for t in h["lands"]:
		if w.get_territory(str(t)).owner == pid:
			held += 1
	if int(h["n"]) - held < int(k("not_nearly")):
		return {}
	return {"kind": "holds", "lands": h["lands"], "n": int(h["n"]), "what": str(h["what"])}


static func _shuffle(arr: Array, rng: RefCounted) -> void:
	for i in range(arr.size() - 1, 0, -1):
		var j: int = rng.rand_index(i + 1)
		var tmp = arr[i]
		arr[i] = arr[j]
		arr[j] = tmp


# ================================================================ the round's end

static func takers_of(events: Array, held: Dictionary, victim: String) -> Array:
	## everyone who took a land from `victim` this round (as the war chest is divided: resolve.gd)
	var out: Array = []
	for e in events:
		if str(e.get("kind", "")) != Types.EVENT_OCCUPIED:
			continue
		var terr_id: String = str(e.get("terrId", ""))
		var from_victim: bool = str(e.get("previousOwner", "")) == victim or (not e.has("previousOwner") and str(held.get(terr_id, "")) == victim)
		var by: String = str(e.get("playerId", ""))
		if from_victim and by != victim and by != NEUTRAL and not out.has(by):
			out.append(by)
	return out


static func after_round(w: Types.World, map: Types.MapDef, events: Array, held: Dictionary) -> void:
	## Secret orders, once the round's dead are counted: a Reckoning is done when its commander himself took
	## the rival's capital this round (with capitals off: the last of his lands, he alone, as the rival fell).
	## If another takes the capital and the rival stands, the court flees and the order follows it. If the
	## rival falls and the Reckoning isn't his (another took the capital, or he fell to several at once with
	## no capital to take), its commander is dealt new orders, from the board as it stands now. (RV-007: it
	## used to credit everyone who took a land of his in the round he fell, and record the capital as taken
	## by whoever held the order.)
	if not orders_war(map):
		return
	var taken := {} ## rival -> who took his capital this round
	var where := {} ## rival -> the land it stood on
	var fell := {}
	for e in events:
		match str(e.get("kind", "")):
			Types.EVENT_CAPITAL_TAKEN:
				taken[str(e.get("playerId", ""))] = str(e.get("by", ""))
				where[str(e.get("playerId", ""))] = str(e.get("terrId", ""))
			Types.EVENT_PLAYER_ELIMINATED:
				fell[str(e.get("playerId", ""))] = true
	if taken.is_empty() and fell.is_empty():
		return
	for pid in _commanders(w):
		var ps: Types.PlayerState = w.players[pid]
		if str(ps.order.get("kind", "")) != "break" or bool(ps.order.get("broke", false)):
			continue
		var rival: String = str(ps.order.get("rival", ""))
		var done := false ## the Reckoning is his
		var lost := false ## the rival fell and it isn't: new orders
		if map.capitals and taken.has(rival):
			if str(taken[rival]) == pid:
				done = true
			elif fell.has(rival):
				lost = true
		elif fell.has(rival):
			var takers: Array = takers_of(events, held, rival)
			done = takers.size() == 1 and str(takers[0]) == pid
			lost = not done
		if not done and not lost:
			continue ## (his court fled: the order follows it)
		if done:
			ps.order["broke"] = true
			ps.order["took"] = str(where.get(rival, "")) if map.capitals and taken.has(rival) else ""
		else:
			var then: Dictionary = _make_lands(w, map, pid)
			then["was"] = "break"
			then["rival"] = rival
			ps.order = then
		events.append({"kind": Types.EVENT_ORDER_CHANGED, "playerId": pid, "order": ps.order.duplicate(true)})


static func settle(w: Types.World, map: Types.MapDef, living: Array, events: Array) -> Dictionary:
	## Has the war been won the table's own way as this round ends? {"winner", "how", "detail"}, or {}.
	## (A Capital war's claims are made and broken here too, told by their events.)
	if capital_war(map):
		return _settle_crowns(w, map, living, events)
	if orders_war(map):
		return _settle_orders(w, map, living, events)
	return {}


static func _settle_orders(w: Types.World, map: Types.MapDef, living: Array, events: Array) -> Dictionary:
	## a completed order is a claim, revealed; a claim that stands a round wins; one that no longer stands is
	## broken. The last round: a claim that has stood its round wins before anything else; with none standing,
	## an order completed in the last round wins (as a crown count made then does); ties go to the higher score.
	## (RV-008: an order first completed in the last round used to beat a claim that had stood its round, on score.)
	var last: bool = w.round >= Setup.rounds_for(map)
	var standing: Array = []
	var fresh: Array = []
	for pid in _commanders(w, false):
		var ps: Types.PlayerState = w.players[pid]
		var done: bool = ps.alive and living.has(pid) and complete(w, map, pid)
		if done:
			if k("hold") <= 0.0 or (ps.claim > 0 and ps.claim < w.round):
				standing.append(pid)
			elif last:
				fresh.append(pid)
			elif ps.claim == 0:
				ps.claim = w.round
				var p: Dictionary = progress(w, map, pid)
				events.append({"kind": Types.EVENT_CLAIMED, "how": ORDERS, "playerId": pid, "order": ps.order.duplicate(true), "done": int(p["done"]), "of": int(p["of"]), "round": w.round})
		elif ps.claim > 0:
			ps.claim = 0
			var p2: Dictionary = progress(w, map, pid)
			events.append({"kind": Types.EVENT_CLAIM_BROKEN, "how": ORDERS, "playerId": pid, "order": ps.order.duplicate(true), "done": int(p2["done"]), "of": int(p2["of"]), "round": w.round})
	var due: Array = standing if not standing.is_empty() else fresh
	if due.is_empty():
		return {}
	var best: String = str(due[0])
	for pid in due:
		if _outranks(w, map, str(pid), best):
			best = str(pid)
	var also: Array = standing + fresh ## everyone whose order stood complete as the war ended
	also.erase(best)
	var since: int = (w.players[best] as Types.PlayerState).claim
	return {"winner": best, "how": ORDERS, "detail": {"order": order_of(w, best).duplicate(true), "also": also, "since": since if since > 0 else w.round}}


static func _outranks(w: Types.World, map: Types.MapDef, a: String, b: String) -> bool:
	## two orders completed together: the higher score takes it, then regions, then men
	if a == b:
		return false
	var ta: Array = _rank(w, map, a)
	var tb: Array = _rank(w, map, b)
	for i in ta.size():
		if int(ta[i]) != int(tb[i]):
			return int(ta[i]) > int(tb[i])
	return false


static func _rank(w: Types.World, map: Types.MapDef, pid: String) -> Array:
	var regions := 0
	for region in map.region_bonus.keys():
		if MapLib.holds_region(w, map, pid, str(region)):
			regions += 1
	var men := 0
	for t in MapLib.player_territory_ids(w, pid):
		men += w.get_territory(t).held()
	return [Income.score_of(w, map, pid), regions, men]
