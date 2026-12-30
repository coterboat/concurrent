## The advisor's brain. Reads the public board for the commander at the table and
## says the one or two things worth saying. Also drafts a whole plan on request.
## Sees only what the player sees; never peeks at sealed sheets.
extends RefCounted

const Types := preload("res://engine/types.gd")
const Victory := preload("res://engine/victory.gd")
const Weather := preload("res://engine/weather.gd")
const Style := preload("res://game/core/style.gd")
const MapLib := preload("res://engine/map.gd")
const Income := preload("res://engine/income.gd")
const Combat := preload("res://engine/combat.gd")
const Cards := preload("res://engine/cards.gd")
const Ai := preload("res://engine/ai.gd")
const Rng := preload("res://engine/rng.gd")
const Validate := preload("res://engine/validate.gd")
const Session := preload("res://game/core/session.gd")
const BoardFacts := preload("res://game/core/board_facts.gd")
const Tutorial := preload("res://game/core/tutorial.gd")
const OddsSaid := preload("res://game/ui/odds_said.gd")

## item: {key, text, mood: neutral|alarmed|pleased, voice: line key or "", focus: [ids], rank}


static func advice(s: Node) -> Array:
	var out: Array = []
	if s.world == null or s.planner == "":
		return out
	var pid: String = s.planner
	var w: Types.World = s.world
	var map: Types.MapDef = s.map
	if s.phase == Session.Phase.OPENING and s.capital_choosable():
		var cap: String = s.capital_shown(pid)
		if s.opening_capital.has(pid):
			out.append(_item("capital", "%s will be our capital: two recruits a round, and it fights like a fortress. Choose 'Make this our capital' on another of our lands to change your mind before you seal." % s.hex_name(cap), "neutral", "", [cap], 45))
		else:
			## v2.7 (the review of Dad's first hour: "name" read as typing one): choose, and the crown is already on it
			out.append(_item("capital", "Choose our capital, Commander. I have marked %s with the crown, deep in our lands. To move it, click another of our lands and choose 'Make this our capital'. It pays two recruits a round and fights like a fortress." % s.hex_name(cap), "neutral", "capital_choose", [cap], 60))
	if s.phase == Session.Phase.PLANNING and s.capital_choosable():
		var cap2: String = s.capital_shown(pid)
		out.append(_item("capital_fell", "Our capital has fallen. The court has fled to %s. Keep it there, or select another of our lands and make it the capital: this round only." % s.hex_name(cap2), "alarmed", "capital_move", [cap2], 92))
	if s.phase == Session.Phase.OPENING:
		out.append(_item("deploy", "Place your starting armies: click one of your lands to add one (right-click takes one back). Put strength where enemies touch you — and on lands that could complete a region.", "neutral", "deploy", [], 50))
		return out
	## 1. unplaced men
	var left: int = s.placeable_left() ## v2.3: only the recruits that have somewhere to go
	if left > 0:
		## v2.3: in the orders step a click only selects; say how to get back to placing
		var how: String = ("Click one of our lands to put %s there" % ("it" if left == 1 else "them")) if s.plan_step == "reinforce" \
			else "Press ◀ Recruits (beside the tally) to go back and place %s" % ("it" if left == 1 else "them")
		out.append(_item("place", ("1 fresh troop waits" if left == 1 else "%d fresh troops wait" % left) + " for orders. " + how + " — unplaced men go home.", "neutral", "reinforce", [], 40))
	## 2. threats
	var proj: Types.World = s.projected_world()
	for t in MapLib.player_territory_ids(w, pid):
		var th: Dictionary = _threat(w, map, pid, t)
		if th.is_empty():
			continue
		var have: int = proj.get_territory(t).held()
		if float(th["max"]) >= float(have) * 1.6 and int(th["max"]) >= have + 3:
			var rank: int = 70 + mini(20, int(th["max"]) - have)
			if _in_held_region(w, map, pid, t):
				rank += 10
			out.append(_item("threat_" + t, threat_said(s, w, t, th) + " We will have %s there." % held_said(proj.get_territory(t), Tutorial.dug_in_taught(s)), "alarmed", "", [t, th["from"]], rank))
	## 3. vacate warnings from the sheet itself
	for wtxt in s.warnings():
		if wtxt.contains("walk right in"):
			out.append(_item("vacate", wtxt, "alarmed", "vacate_warn", [], 85))
	## 4. region completion
	for r in map.region_bonus.keys():
		var members := MapLib.region_members(map, str(r))
		var missing: Array = []
		for m in members:
			if w.get_territory(m).owner != pid:
				missing.append(m)
		if missing.is_empty() or missing.size() > 2 or missing.size() == members.size():
			continue
		var reachable := true
		for m in missing:
			if not _touches(w, map, pid, m):
				reachable = false
		if reachable and not (s.is_last_round() and not s.conquest() and Victory.capital_war(map)): ## (v2.11: the last round of a Capital war is for crowns, not points)
			var names: Array = []
			for m in missing:
				names.append(s.hex_name(m))
			out.append(_item("region_" + str(r), ("Take %s and all of %s is ours: +%d on the final count." if s.is_last_round() and not s.conquest() else "Take %s and all of %s is ours: +%d troops every round.") % [" and ".join(names), map.region_names.get(r, r), int(map.region_bonus[r])], "pleased", "", missing, 60 + int(map.region_bonus[r]) * 3))
	## 5. soft targets next door
	var best_soft := ""
	var best_soft_n := 999
	for t in MapLib.player_territory_ids(w, pid):
		for n in MapLib.neighbors(map, t):
			var ns: Types.TerritoryState = w.get_territory(n)
			if ns.owner == pid:
				continue
			if ns.held() < best_soft_n and s.max_send(t) >= 2:
				best_soft_n = ns.held()
				best_soft = n
	if best_soft != "" and best_soft_n <= 1:
		var o: String = w.get_territory(best_soft).owner
		var who: String = "Nobody holds" if o == Types.UNOCCUPIED else "%s left only %d in" % [s.name_of(o), best_soft_n]
		out.append(_item("soft_" + best_soft, "%s %s. A small force takes it." % [who, s.hex_name(best_soft)], "pleased", "", [best_soft], 45))
	## 6. cards
	if map.cards and s.sheet().cash_set.is_empty() and s.best_set().size() == 3:
		out.append(_item("cards", "We hold a set of cards. Open the Cards and turn them in for %d more troops this round." % s.set_value_now(), "pleased", "cards", [], 55))
	## 7. the clock
	if s.is_last_round() and not s.conquest():
		out.append(final_item(s, pid))
	out.sort_custom(func(a, b): return int(a["rank"]) > int(b["rank"]))
	return out


static func final_item(s: Node, pid: String) -> Dictionary:
	## the last round's word. v2.8.5 (K2, a second-evening player, 9 Dec): with a claim on the war standing, the claim
	## card said holding it wins while this said the score decides. Both are true, in this order: the claim held
	## through the round wins the war; otherwise the points do. (No voice then: the recorded line says only land counts)
	var by: String = Victory.claimant(s.world)
	var order: Dictionary = own_order(s)
	if Victory.capital_war(s.map):
		return _item("final", _crowns_final(s, pid, by), "alarmed", "", [], 105) ## (v2.11: before any threat to a common land)
	if by == "" and not order.is_empty():
		## v2.11 (22 Dec: the last round of a war of orders spoken of as a war for points): an order done as it ends wins
		return _item("final", "Final round. %s If nobody carries an order out, the points decide: a point a land and a region's bonus." % (
			"Carry out your order, %s, as it ends and the war is ours." % str(order["title"]) if bool(order["reach"]) else "Your order, %s, is out of reach now (%d of %d)." % [str(order["title"]), int(order["done"]), int(order["of"])]), "alarmed", "", [], 90)
	if by == "":
		return _item("final", "Final round. What you hold when this resolves is your final score, a point a land and a region's bonus: strike where you can take it, and keep enough at home to hold what you have.", "alarmed", "final", [], 90)
	var lands: Array = (s.orders_of(by).get("lands", []) as Array) if Victory.orders_war(s.map) else []
	if by == pid:
		return _item("final", "Final round. Our claim stands: hold it through this round and the war is ours, whatever the score. If it breaks, the points decide: a point a land and a region's bonus.", "alarmed", "", lands, 90)
	return _item("final", "Final round. %s claim stands: if it holds through this round, the war is %s. Break it, and the points decide: a point a land and a region's bonus." % [Style.owns(s.name_of(by), true), s.name_of(by) + "'s"], "alarmed", "", lands, 90)


static func most_crowns(s: Node) -> Dictionary:
	## a Capital war's count, as its last round is judged: {"n": the most any commander holds, "by": [who holds that many]}
	var out := {"n": 0, "by": []}
	for pid in s.world.players.keys():
		var n: int = Victory.crowns_held(s.world, str(pid)) if s.world.players[pid].alive else 0
		if n > int(out["n"]):
			out = {"n": n, "by": [str(pid)]}
		elif n == int(out["n"]) and n > 0:
			out["by"].append(str(pid))
	return out


static func _crowns_final(s: Node, pid: String, by: String) -> String:
	## v2.11 (a Capital-war player, 22 Dec, told "if nobody holds that many, the points decide", and his plan thinned one of
	## his two crowns for a common land: "the advisor had the winning rule wrong"): the last round goes to the most crowns,
	## claim or no claim, and points only break a tie (engine/victory.gd, _settle_crowns)
	var top: Dictionary = most_crowns(s)
	var mine: int = Victory.crowns_held(s.world, pid)
	var rule := "Final round. Whoever holds the most crowns as it ends wins the war, and points break a tie."
	if (top["by"] as Array).has(pid):
		if (top["by"] as Array).size() == 1:
			return "%s We hold the most, %d%s: keep every one of them." % [rule, mine, ", and our claim stands" if by == pid else ""]
		var level: Array = (top["by"] as Array).filter(func(x): return str(x) != pid)
		return "%s We hold %d, and so %s %s: take one more, and lose none." % [rule, mine, "does" if level.size() == 1 else "do", BoardFacts.froms_said(level, s.name_of)]
	if (top["by"] as Array).is_empty():
		return rule
	return "%s %s %d and we hold %s: a crown taken from them counts twice." % [rule, Style.says(BoardFacts.froms_said(top["by"], s.name_of), "holds" if (top["by"] as Array).size() == 1 else "hold"), int(top["n"]), str(mine) if mine > 0 else "none"]


static func _item(key: String, text: String, mood: String, voice: String, focus: Array, rank: int) -> Dictionary:
	return {"key": key, "text": text, "mood": mood, "voice": voice, "focus": focus, "rank": rank}


static func threat_said(s: Node, w: Types.World, t: String, th: Dictionary) -> String:
	## v2.9.2 (round 10, F4: the strip said "Oren could bring up to 15 against Reef" while the plan and the seal said 9,
	## on one screen): the strip's number counts every land beside it, the lands this sheet's columns march on among
	## them; the plan's and the seal's leave those out (BoardFacts.walk_ins). Where the two differ, both are said, each
	## for what it is
	var who: String = s.name_of(str(th["owner"]))
	var struck := {}
	for raw in s.sheet().packets:
		if (raw as Types.Packet).from_id == t:
			struck[(raw as Types.Packet).to_id] = true
	var ex: Dictionary = BoardFacts.threat_on(w, s.map, s.planner, t, struck) if not struck.is_empty() else th
	var on: String = BoardFacts.froms_said(struck.keys().filter(func(k): return str(w.get_territory(str(k)).owner) == str(th["owner"])), s.hex_name)
	if struck.is_empty() or on == "" or (not ex.is_empty() and int(ex["max"]) >= int(th["max"])):
		return "%s could bring up to %d against %s." % [who, int(th["max"]), s.hex_name(t)]
	if ex.is_empty() or str(ex["owner"]) != str(th["owner"]):
		return "%s could bring up to %d against %s, all of it from %s, the land our column marches on." % [who, int(th["max"]), s.hex_name(t), on]
	return "%s could bring up to %d against %s from %s; counting %s too, the land our column marches on, up to %d." % [
		who, int(ex["max"]), s.hex_name(t), BoardFacts.froms_said(ex.get("froms", [str(ex["from"])]), s.hex_name), on, int(th["max"])]


static func _threat(w: Types.World, map: Types.MapDef, pid: String, t: String) -> Dictionary:
	## The biggest single-owner punch that could land on t (v1.13: in BoardFacts, which the map uses too)
	return BoardFacts.threat_on(w, map, pid, t)


static func _touches(w: Types.World, map: Types.MapDef, pid: String, t: String) -> bool:
	for n in MapLib.neighbors(map, t):
		if w.get_territory(n).owner == pid:
			return true
	return false


static func _in_held_region(w: Types.World, map: Types.MapDef, pid: String, t: String) -> bool:
	var r: String = map.get_territory(t).region
	return r != "" and MapLib.holds_region(w, map, pid, r)


# ---------------------------------------------------------------- the advisor's plan

static func draft(s: Node) -> Types.Sheet:
	## A full sheet from a careful commander's head, for the player to adopt or ignore.
	var rng: RefCounted = Rng.derive_stream(s.match_seed, s.world.round, "advisor|" + s.planner)
	var prof: Dictionary = Ai.profile_for("veteran")
	prof["caution"] = 0.38
	prof["noise"] = 0.0
	var sheet: Types.Sheet = Ai.plan(s.world, s.map, s.planner, rng, prof)
	_keep_cards(s, sheet)
	_break_claim(s, sheet)
	_serve_order(s, sheet)
	_guard_claim(s, sheet)
	_guard_crowns(s, sheet)
	_serve_task(s, sheet)
	_last_throw(s, sheet)
	_reckon(s, sheet)
	return sheet


static func claim_lands(s: Node) -> Dictionary:
	## a rival's claim standing against the planner: {"by": pid, "lands": [the lands whose loss breaks it], "k": how many must
	## fall} ({} when none stands). Only what the table has been told: a claim, and the order it revealed
	var w: Types.World = s.world
	if Victory.capital_war(s.map):
		var by: String = Victory.claimant(w)
		if by == "" or by == s.planner:
			return {}
		var held: Array = []
		for t in Victory.crown_holders(w).keys():
			if str(Victory.crown_holders(w)[t]) == by:
				held.append(str(t))
		return {"by": by, "lands": held, "k": maxi(1, held.size() - Victory.crowns_needed(w) + 1)}
	if not Victory.orders_war(s.map):
		return {}
	for raw in Victory.claimants(w):
		var pid: String = str(raw)
		if pid == s.planner:
			continue
		var o: Dictionary = Victory.order_of(w, pid)
		var lands: Array = []
		var need := 1
		match str(o.get("kind", "")):
			"regions":
				for r in o.get("regions", []):
					lands.append_array(Array(MapLib.region_members(s.map, str(r))))
			"lands":
				lands = Array(MapLib.player_territory_ids(w, pid))
				need = maxi(1, lands.size() - int(o.get("n", 0)) + 1)
			"holds":
				lands = (o.get("lands", []) as Array).duplicate()
			_:
				lands = Victory.lands_of(w, s.map, pid)
		lands = lands.filter(func(t): return w.get_territory(str(t)) != null and w.get_territory(str(t)).owner == pid)
		if str(o.get("kind", "")) == "holds":
			need = maxi(1, lands.size() - int(o.get("n", lands.size())) + 1)
		if not lands.is_empty():
			return {"by": pid, "lands": lands, "k": need}
	return {}


static func strikes(sheet: Types.Sheet, lands: Array) -> Array:
	## the claim's lands this sheet marches or surges into
	var out := {}
	for raw in sheet.packets:
		var pk: Types.Packet = raw
		for t in [pk.to_id, pk.surge_to]:
			if t != "" and lands.has(t):
				out[t] = true
	return out.keys()


static func _break_claim(s: Node, sheet: Types.Sheet) -> void:
	## v2.11 (two Secret-orders players, 11 and 22 Dec: "take one of Hask's lands, or the war is lost", and his plan on the same
	## screen was one attack on somebody else; both lost by it): while a rival's claim stands, the advisor's plan strikes at
	## it, with the attacks likeliest to win, as many as it takes. Whatever else the plan does stays where it can
	var c: Dictionary = claim_lands(s)
	if c.is_empty():
		return
	var guard := 0
	while strikes(sheet, c["lands"]).size() < int(c["k"]) and guard < 6:
		guard += 1
		var open: Array = (c["lands"] as Array).filter(func(t): return not strikes(sheet, c["lands"]).has(t))
		var used: Array = []
		for raw in sheet.packets:
			var pk: Types.Packet = raw
			if (c["lands"] as Array).has(pk.to_id):
				used.append(pk.from_id)
		var best: Dictionary = best_throw(s, open, used)
		if best.is_empty():
			return
		_send(s, sheet, best)


static func own_order(s: Node) -> Dictionary:
	## the planner's sealed order while it is still to carry out: {"title", "done", "of", "go": lands (or steps) still to take,
	## "rounds": left with this one, "lands": [the lands not his that serve it] ([]: any land does), "reach": it can still be
	## done, three steps a round at the very most}. {} in any other war, or with the order done
	## v2.11 (a Capital-war player, 22 Dec: one crown from the war, Moor held by two men, and a plan for an island): and in a
	## Capital war the crowns, until his own claim stands
	var w: Types.World = s.world
	if Victory.capital_war(s.map):
		return _crowns_to_take(s)
	if not Victory.orders_war(s.map) or Victory.order_of(w, s.planner).is_empty() or Victory.complete(w, s.map, s.planner):
		return {}
	var p: Dictionary = Victory.progress(w, s.map, s.planner)
	var go: int = int(p["of"]) - int(p["done"])
	var left: int = maxi(1, s.rounds_total() - w.round + 1)
	var any: bool = str(Victory.order_of(w, s.planner).get("kind", "")) == "lands"
	return {"title": Victory.title(Victory.order_of(w, s.planner)), "said": "your order, %s" % Victory.title(Victory.order_of(w, s.planner)), "done": int(p["done"]), "of": int(p["of"]), "go": go, "rounds": left,
		"lands": [] if any else Victory.wanted(w, s.map, s.planner).keys(), "any": any, "reach": s.conquest() or go <= left * 3}


static func _crowns_to_take(s: Node) -> Dictionary:
	var w: Types.World = s.world
	var need: int = Victory.crowns_needed(w)
	var held: int = Victory.crowns_held(w, s.planner)
	if need <= 0 or held >= need or Victory.claimant(w) == s.planner:
		return {}
	var lands: Array = []
	for t in Victory.crown_holders(w).keys():
		if str(Victory.crown_holders(w)[t]) != s.planner:
			lands.append(str(t))
	var left: int = maxi(1, s.rounds_total() - w.round + 1)
	return {"title": "the crowns", "said": "the crowns", "done": held, "of": need, "go": need - held, "rounds": left, "lands": lands, "any": false,
		"crowns": true, "reach": true} ## (always worth a step: the most crowns at the last round wins)


static func _toward_crown(s: Node, crowns: Array, used: Array) -> Dictionary:
	## the crown that is not beside us: the likeliest attack on a land between, {"from", "to", "p", "crown"}, to surge on into it
	if not s.map.surges:
		return {}
	var via := {}
	for c in crowns:
		for n in MapLib.neighbors(s.map, str(c)):
			if s.map.is_adjacent(n, str(c)) and s.world.get_territory(n).owner != s.planner and not Weather.closed(s.map, s.world.round, n, str(c)) and not Weather.no_surge(s.map, s.world.round, str(c)):
				via[n] = str(c)
	if via.is_empty():
		return {}
	var best: Dictionary = best_throw(s, via.keys(), used)
	if not best.is_empty():
		best["crown"] = via[str(best["to"])]
		## v2.11 (two men sent at The Gate "and surge on into Quarry", ten in it, his own capital stripped for it): the men who
		## could come through the first fight must have a chance in the second
		var from: Types.TerritoryState = s.world.get_territory(str(best["from"]))
		var men: int = Income.max_send(from) + mini(Income.cap_of(s.world, s.map, str(best["from"])), Income.income_of(s.world, s.map, s.planner))
		var through: int = men - 1 - int(ceil(0.7 * float(s.world.get_territory(str(best["to"])).held())))
		var crown: Types.TerritoryState = s.world.get_territory(str(best["crown"]))
		if through < 1 or Combat.capture_rate(through, maxi(1, crown.held()), s.map.battle, MapLib.defender_bonus(s.world, s.map, str(best["crown"]))) < 0.25:
			return {}
	return best


static func _guard_claim(s: Node, sheet: Types.Sheet) -> void:
	## v2.11 (the same player, his claim made: the plan's recruits went to nine lands and not to Throne, a crown of the three):
	## his own claim standing, it is all the war there is. No column leaves a land it stands on, and those lands take their
	## recruits first
	var hold: Array = own_claim_lands(s)
	if hold.is_empty():
		return
	sheet.packets = sheet.packets.filter(func(raw): return not hold.has((raw as Types.Packet).from_id))
	var men: int = Income.income_of(s.world, s.map, s.planner) + (int(s.set_value_now()) if not sheet.cash_set.is_empty() else 0)
	hold.sort_custom(func(a, b): return s.world.get_territory(str(a)).held() < s.world.get_territory(str(b)).held())
	var place := {}
	for t in hold:
		var n: int = mini(Income.cap_of(s.world, s.map, str(t)), men)
		if n > 0:
			place[str(t)] = n
			men -= n
	for t in sheet.placements:
		if men <= 0:
			break
		if not hold.has(str(t)):
			var n2: int = mini(int(sheet.placements[t]), men)
			place[str(t)] = n2
			men -= n2
	## (a column that counted on recruits gone to the claim goes with the men it has)
	for raw in sheet.packets:
		var pk: Types.Packet = raw
		pk.strength = mini(pk.strength, Income.max_send(s.world.get_territory(pk.from_id)) + int(place.get(pk.from_id, 0)))
	sheet.packets = sheet.packets.filter(func(raw): return (raw as Types.Packet).strength > 0)
	sheet.placements = place


static func _own_crowns(s: Node) -> Array:
	return Victory.crown_holders(s.world).keys().filter(func(t): return str(Victory.crown_holders(s.world)[t]) == s.planner)


static func _guard_crowns(s: Node, sheet: Types.Sheet) -> void:
	## v2.11 (the same player, two crowns of three: no recruits on Wind Gate, 4 men there and his own word that Oren could
	## bring 10; it fell that round): with no claim yet, a crown of ours that a rival could take gets the recruits that no
	## column is counting on, up to what would hold it
	if not Victory.capital_war(s.map) or Victory.claimant(s.world) != "":
		return
	var going := {}
	for raw in sheet.packets:
		going[(raw as Types.Packet).from_id] = true
	for c in _own_crowns(s):
		var t: String = str(c)
		var th: Dictionary = _threat(s.world, s.map, s.planner, t)
		if going.has(t) or th.is_empty():
			continue
		var have: int = int(sheet.placements.get(t, 0))
		var want: int = mini(int(th["max"]) + 1 - s.world.get_territory(t).held(), Income.cap_of(s.world, s.map, t))
		for k in sheet.placements.keys():
			if have >= want:
				break
			if str(k) == t or going.has(str(k)) or _own_crowns(s).has(str(k)):
				continue
			var take: int = mini(int(sheet.placements[k]), want - have)
			sheet.placements[k] = int(sheet.placements[k]) - take
			if int(sheet.placements[k]) <= 0:
				sheet.placements.erase(k)
			have += take
		if have > 0:
			sheet.placements[t] = have


static func march_to_claim(s: Node) -> void:
	## the regroup's marches with a claim of his own standing: nobody out of a land it stands on, and (v2.11, a Secret-orders
	## player told Oren could bring 9 against Thorn Gate, the claim: the marches went to three other lands) every free man
	## beside one goes into it, the weakest of them first
	var claim: Array = own_claim_lands(s)
	if claim.is_empty():
		return
	s.moves[s.planner] = (s.moves.get(s.planner, []) as Array).filter(func(m): return not claim.has(str(m["from"])))
	claim.sort_custom(func(a, b): return s.world.get_territory(str(a)).held() < s.world.get_territory(str(b)).held())
	var spent := {}
	for t in claim:
		if _threat(s.world, s.map, s.planner, str(t)).is_empty():
			continue
		for n in MapLib.neighbors(s.map, str(t)):
			if spent.has(n) or claim.has(n) or s.world.get_territory(n).owner != s.planner or not s.marches_to(n, str(t)):
				continue
			var kept: Array = s.moves[s.planner]
			s.moves[s.planner] = kept.filter(func(m): return str(m["from"]) != n)
			if s.add_move(n, str(t)) == "":
				spent[n] = true
			else:
				s.moves[s.planner] = kept
	s.changed.emit()


static func own_claim_lands(s: Node) -> Array:
	## the lands the planner's own claim stands on ([] when none does, or when it is a count of any lands)
	var w: Types.World = s.world
	if Victory.capital_war(s.map) and Victory.claimant(w) == s.planner:
		return _own_crowns(s)
	## v2.11: and in a Capital war's last round, ahead on crowns or level: the most crowns wins, so they stand as a claim does
	if Victory.capital_war(s.map) and s.is_last_round() and not s.conquest() and (most_crowns(s)["by"] as Array).has(s.planner):
		return _own_crowns(s)
	if Victory.orders_war(s.map) and Victory.claimants(w).has(s.planner):
		return Victory.lands_of(w, s.map, s.planner).filter(func(t): return w.get_territory(str(t)) != null and w.get_territory(str(t)).owner == s.planner)
	return []


static func serving(s: Node, sheet: Types.Sheet, order: Dictionary) -> Array:
	## the lands this sheet strikes at that bring the order nearer
	var out: Array = []
	for raw in sheet.packets:
		var pk: Types.Packet = raw
		for t in [pk.to_id, pk.surge_to]:
			if t != "" and not out.has(t) and s.world.get_territory(t).owner != s.planner and (bool(order["any"]) or (order["lands"] as Array).has(t)):
				out.append(t)
	return out


static func posting_task(s: Node) -> Dictionary:
	## v2.11 (a posting's player told "Hold this round" three rounds running, in the posting about taking the lands they march
	## out of: "the advisor ignores the posting's task, so a newcomer who trusts him loses without learning its lesson"): the
	## first thing a posting's medals still ask that a plan can go for, in own_order's shape ({}: no posting, or nothing left)
	var id: String = str((s.config.get("tour", {}) as Dictionary).get("posting", "")) if typeof(s.config.get("tour")) == TYPE_DICTIONARY else ""
	if id == "" or s.planner != "red":
		return {}
	var tour: GDScript = load("res://game/tour/tour.gd")
	var w: Types.World = s.world
	var st: Dictionary = s.stats.get(s.planner, {})
	var p: Dictionary = tour.posting(id)
	var left: int = maxi(1, s.rounds_total() - w.round + 1)
	for term in p.get("terms", []):
		for c in term.get("all", []):
			if tour._holds(c, s):
				continue
			var out := {"title": str(p["task"]), "said": "the posting's task", "rounds": left, "any": false, "reach": true, "task": str(c[0])}
			match str(c[0]):
				"walkins":
					out.merge({"done": int(st.get("walkins", 0)), "of": int(c[1]), "lands": open_door_lands(s)})
				"capitals":
					out.merge({"done": int(st.get("capitals", 0)), "of": int(c[1]), "lands": w.players.keys().filter(func(x): return str(x) != s.planner and w.players[x].alive).map(func(x): return str(w.players[x].capital))})
				"region", "region_from":
					var mem: Array = Array(MapLib.region_members(s.map, str(c[1])))
					out.merge({"done": mem.filter(func(t): return w.get_territory(str(t)).owner == s.planner).size(), "of": mem.size(), "lands": mem.filter(func(t): return w.get_territory(str(t)).owner != s.planner)})
				"land":
					out.merge({"done": 0, "of": 1, "lands": [str(c[1])]})
				_:
					continue
			out["lands"] = (out["lands"] as Array).filter(func(t): return str(t) != "" and w.get_territory(str(t)) != null and w.get_territory(str(t)).owner != s.planner)
			out["go"] = maxi(0, int(out["of"]) - int(out["done"]))
			if int(out["go"]) > 0 and (str(c[0]) == "walkins" or not (out["lands"] as Array).is_empty()):
				return out
	return {}


static func open_door_lands(s: Node) -> Array:
	## the rivals' lands beside ours whose men may well march out this round: enough of them to march, and a land weaker than
	## they are beside them. What anyone can read off the board; nobody's orders are looked at
	var w: Types.World = s.world
	var out: Array = []
	for t in s.map.territory_ids():
		var ts: Types.TerritoryState = w.get_territory(str(t))
		if ts.owner == s.planner or not w.players.has(ts.owner) or Income.max_send(ts) < 2 or not _touches(w, s.map, s.planner, str(t)):
			continue
		for n in MapLib.neighbors(s.map, str(t)):
			var ns: Types.TerritoryState = w.get_territory(n)
			if ns.owner != ts.owner and ns.held() < Income.max_send(ts):
				out.append(str(t))
				break
	return out


static func _serve_task(s: Node, sheet: Types.Sheet) -> void:
	## the posting's task in the plan: when nothing on the sheet goes for it, the attack for it likeliest to win, no more
	## men in it than it needs. An open door is priced half on the land as it stands and half with its men marched out
	var o: Dictionary = posting_task(s)
	if o.is_empty() or not serving(s, sheet, o).is_empty():
		return
	var w: Types.World = s.world
	var used: Array = sheet.packets.map(func(raw): return (raw as Types.Packet).from_id)
	var best := {}
	for t in o["lands"]:
		var one: Dictionary = best_throw(s, [str(t)], used)
		if one.is_empty():
			continue
		var p: float = float(one["p"])
		if p < 0.3:
			continue ## (and if nobody marches out, it is still a fight worth having)
		if str(o["task"]) == "walkins":
			var ts: Types.TerritoryState = w.get_territory(str(t))
			var men: int = Income.max_send(w.get_territory(str(one["from"]))) + mini(Income.cap_of(w, s.map, str(one["from"])), Income.income_of(w, s.map, s.planner))
			p = 0.5 * p + 0.5 * Combat.capture_rate(men, maxi(1, ts.held() - Income.max_send(ts)), s.map.battle, MapLib.defender_bonus(w, s.map, str(t)))
		if best.is_empty() or p > float(best["worth"]):
			best = one
			best["worth"] = p
	if best.is_empty() or float(best["worth"]) < ORDER_ODDS:
		return
	_send(s, sheet, best)
	## no more than it needs: the rest stay, so that the door behind them isn't the open one
	var pk: Types.Packet = sheet.packets[-1]
	var d: int = maxi(1, w.get_territory(pk.to_id).held())
	var bonus: int = MapLib.defender_bonus(w, s.map, pk.to_id)
	var n: int = 1
	while n < pk.strength and Combat.capture_rate(n, d, s.map.battle, bonus) < 0.8:
		n += 1
	pk.strength = n


static func _reckon(s: Node, sheet: Types.Sheet) -> void:
	## a column that counted on recruits another attack was given goes with the men it has
	for raw in sheet.packets:
		var pk: Types.Packet = raw
		pk.strength = mini(pk.strength, Income.max_send(s.world.get_territory(pk.from_id)) + int(sheet.placements.get(pk.from_id, 0)))
	sheet.packets = sheet.packets.filter(func(raw): return (raw as Types.Packet).strength > 0)


const ORDER_ODDS := 0.55 ## the least chance he sends a column for the order on
const ORDER_ODDS_LATE := 0.35 ## ...in the last two rounds

static func _serve_order(s: Node, sheet: Types.Sheet) -> void:
	## v2.11 (a Secret-orders player, 22 Dec, 6 lands short of 14 with half the war gone, told "Hold this round. Nothing out
	## there is worth the risk": "the advisor plays a different game from the one on the card"): the planner leans on the
	## order, but his caution can still leave a round without a step toward it. Then the advisor adds the attack for it
	## that is likeliest to win, if it is likelier than not; two when a step a round is too slow. Advice only
	var o: Dictionary = own_order(s)
	if o.is_empty() or not bool(o["reach"]) or not claim_lands(s).is_empty():
		return
	var want: int = 1 if int(o["go"]) <= int(o["rounds"]) else 2
	var least: float = ORDER_ODDS_LATE if int(o["rounds"]) <= 2 and not s.conquest() else ORDER_ODDS
	var guard := 0
	while serving(s, sheet, o).size() < want and guard < 3:
		guard += 1
		var hit: Array = serving(s, sheet, o)
		var used: Array = sheet.packets.map(func(raw): return (raw as Types.Packet).from_id)
		var targets: Array = o["lands"]
		if bool(o["any"]):
			targets = Array(s.map.territory_ids()).filter(func(t): return s.world.get_territory(str(t)).owner != s.planner)
		targets = targets.filter(func(t): return not hit.has(t))
		if targets.is_empty():
			return
		var best: Dictionary = best_throw(s, targets, used)
		if (best.is_empty() or float(best["p"]) < least) and bool(o.get("crowns", false)):
			var via: Dictionary = _toward_crown(s, targets, used)
			best = via if not via.is_empty() else best
		if best.is_empty() or float(best["p"]) < least:
			## v2.11 (a Capital-war player: "No attack for the crowns has better than an even chance", and the recruits he had
			## just placed gave 78% from two lands at once): the lands around it together
			var pair: Dictionary = joint_throw(s, targets, used)
			if pair.is_empty() or float(pair["p"]) < least:
				return
			_send_joint(s, sheet, pair)
			continue
		_send(s, sheet, best)
		if str(best.get("crown", "")) != "":
			(sheet.packets[-1] as Types.Packet).surge_to = str(best["crown"])


static func best_throw(s: Node, targets: Array, used: Array = []) -> Dictionary:
	## the single attack likeliest to win, everyone who could march in it, onto one of `targets` ([]: anywhere not ours), from
	## a land not in `used`: {"from", "to", "p"}, {} when none can be ordered
	var w: Types.World = s.world
	var income: int = Income.income_of(w, s.map, s.planner)
	var best := {}
	for f in MapLib.player_territory_ids(w, s.planner):
		if used.has(str(f)):
			continue
		var men: int = Income.max_send(w.get_territory(str(f))) + mini(Income.cap_of(w, s.map, str(f)), income)
		if men < 1:
			continue
		for t in MapLib.neighbors(s.map, str(f)):
			var ts: Types.TerritoryState = w.get_territory(t)
			if ts.owner == s.planner or not s.map.is_adjacent(str(f), t) or Weather.closed(s.map, w.round, str(f), t):
				continue
			if not targets.is_empty() and not targets.has(t):
				continue
			var p: float = Combat.capture_rate(men, maxi(1, ts.held()), s.map.battle, MapLib.defender_bonus(w, s.map, t))
			if best.is_empty() or p > float(best["p"]):
				best = {"p": p, "from": str(f), "to": t}
	return best


static func joint_throw(s: Node, targets: Array, used: Array = []) -> Dictionary:
	## the attack from two lands at once likeliest to win, onto one of `targets`, the round's recruits shared between them:
	## {"to", "p", "from": [a, b], "put": [n, n]}, {} when no two can join
	var w: Types.World = s.world
	var best := {}
	for t in targets:
		var ts: Types.TerritoryState = w.get_territory(str(t))
		if ts == null or ts.owner == s.planner:
			continue
		var by: Array = []
		for f in MapLib.neighbors(s.map, str(t)):
			if w.get_territory(f).owner == s.planner and not used.has(f) and s.map.is_adjacent(f, str(t)) and not Weather.closed(s.map, w.round, f, str(t)):
				by.append(f)
		by.sort_custom(func(a, b): return Income.max_send(w.get_territory(a)) > Income.max_send(w.get_territory(b)))
		for i in by.size():
			for j in range(i + 1, by.size()):
				var left: int = Income.income_of(w, s.map, s.planner)
				var men: Array = []
				var put: Array = []
				for f in [by[i], by[j]]:
					var n: int = mini(Income.cap_of(w, s.map, f), left)
					left -= n
					put.append(n)
					men.append(Income.max_send(w.get_territory(f)) + n)
				if mini(int(men[0]), int(men[1])) < 1:
					continue
				var d: int = maxi(1, ts.held())
				var bonus: int = MapLib.defender_bonus(w, s.map, str(t))
				var p: float = Combat.fronts_capture_rate(men, d, s.map.battle, bonus) if s.map.rules >= 21 else Combat.capture_rate(int(men[0]) + int(men[1]), d, s.map.battle, bonus)
				if best.is_empty() or p > float(best["p"]):
					best = {"to": str(t), "p": p, "from": [by[i], by[j]], "put": put}
	return best


static func _send_joint(s: Node, sheet: Types.Sheet, best: Dictionary) -> void:
	var from: Array = best["from"]
	sheet.packets = sheet.packets.filter(func(raw): return not from.has((raw as Types.Packet).from_id))
	var need := 0
	for i in from.size():
		need += int(best["put"][i])
	## (the recruits come out of the sheet's others; what is left over stays where it was)
	var spare: int = Income.income_of(s.world, s.map, s.planner)
	var keep := {}
	spare -= need
	for k in sheet.placements.keys():
		if from.has(str(k)) or spare <= 0:
			continue
		keep[k] = mini(int(sheet.placements[k]), spare)
		spare -= int(keep[k])
	for i in from.size():
		if int(best["put"][i]) > 0:
			keep[str(from[i])] = int(best["put"][i])
	sheet.placements = keep
	for raw in sheet.packets:
		var pk: Types.Packet = raw
		pk.strength = mini(pk.strength, Income.max_send(s.world.get_territory(pk.from_id)) + int(keep.get(pk.from_id, 0)))
	sheet.packets = sheet.packets.filter(func(raw): return (raw as Types.Packet).strength > 0)
	for i in from.size():
		var q := Types.Packet.new()
		q.from_id = str(from[i])
		q.to_id = str(best["to"])
		q.strength = Income.max_send(s.world.get_territory(q.from_id)) + int(best["put"][i])
		sheet.packets.append(q)


static func _send(s: Node, sheet: Types.Sheet, best: Dictionary) -> void:
	## the attack put on the sheet: its land's recruits filled first (from the sheet's others), its other columns called in
	var w: Types.World = s.world
	var from: String = str(best["from"])
	sheet.packets = sheet.packets.filter(func(raw): return (raw as Types.Packet).from_id != from)
	var put: int = mini(Income.cap_of(w, s.map, from), Income.income_of(w, s.map, s.planner))
	var have: int = int(sheet.placements.get(from, 0))
	for k in sheet.placements.keys():
		if have >= put:
			break
		if str(k) == from:
			continue
		var take: int = mini(int(sheet.placements[k]), put - have)
		sheet.placements[k] = int(sheet.placements[k]) - take
		if int(sheet.placements[k]) <= 0:
			sheet.placements.erase(k)
		have += take
	if have > 0:
		sheet.placements[from] = have
	var q := Types.Packet.new()
	q.from_id = from
	q.to_id = str(best["to"])
	q.strength = Income.max_send(w.get_territory(from)) + have
	sheet.packets.append(q)


static func behind_at_last(s: Node) -> bool:
	## the last round of a war for points, the planner alive and not ahead: a sheet that only holds loses it
	## (v2.11: and of a war of Secret orders nobody has carried out, his own beyond reach: the points decide that one too)
	var by_points: bool = str(s.map.victory) == "domination" or (Victory.orders_war(s.map) and Victory.claimant(s.world) == "" and not own_order(s).is_empty())
	if not s.is_last_round() or s.conquest() or not by_points:
		return false
	var mine := -1
	var best := -1
	for r in s.standings():
		if str(r["id"]) == s.planner:
			mine = int(r["score"])
		else:
			best = maxi(best, int(r["score"]))
	return mine >= 0 and mine < best


static func _last_throw(s: Node, sheet: Types.Sheet) -> void:
	## v2.11 (a first-time player, a point behind in the last round, told "Hold this round. Nothing out there is worth the
	## risk", held, and lost by it): the planner weighs what a column may cost against rounds that aren't coming. Behind at
	## the last, the advisor sends the one attack most likely to win, everyone who can march in it. The AI seats plan with
	## Ai.plan directly, so nothing in a war changes but the advice
	## v2.11 (round four's posting, 12 against 18 in its last round: two attacks that could only have made it 17 all, and 26
	## men left idle): as many throws as could win it, the leader's lands first, and a region of his most of all
	if not behind_at_last(s):
		return
	var was: Array = sheet.packets.duplicate()
	var placed: Dictionary = sheet.placements.duplicate()
	var gain := 0
	for raw in sheet.packets:
		gain += _worth_at_last(s, (raw as Types.Packet).to_id)
	var short: int = -_lead_at_last(s)
	var guard := 0
	while gain <= short and guard < 6:
		guard += 1
		var used: Array = sheet.packets.map(func(raw): return (raw as Types.Packet).from_id)
		var hit: Array = sheet.packets.map(func(raw): return (raw as Types.Packet).to_id)
		var best := {}
		for t in s.map.territory_ids():
			if hit.has(str(t)) or s.world.get_territory(str(t)).owner == s.planner:
				continue
			var one: Dictionary = best_throw(s, [str(t)], used)
			if one.is_empty() or float(one["p"]) < (0.03 if sheet.packets.is_empty() else 0.05):
				continue
			var v: float = float(one["p"]) * float(_worth_at_last(s, str(t)))
			if best.is_empty() or v > float(best["v"]):
				best = one
				best["v"] = v
		if best.is_empty():
			break
		_send(s, sheet, best)
		gain += _worth_at_last(s, str(best["to"]))
	if gain < short:
		## v2.11 (round six, 8 against 17 at the last: "I followed the final-round plan and dropped a place for nothing"): when
		## nothing in reach could win it, his ordinary plan stands, and the place he has with it
		sheet.packets = was
		sheet.placements = placed


static func _lead_at_last(s: Node) -> int:
	## his points over the best of the rest (below nothing: behind)
	var mine := 0
	var best := 0
	for r in s.standings():
		if str(r["id"]) == s.planner:
			mine = int(r["score"])
		else:
			best = maxi(best, int(r["score"]))
	return mine - best


static func long_shot_at_last(s: Node) -> Dictionary:
	## v2.11 (round nine, 10 against 14: "nothing in our reach takes first place", with a land of the leader's seven-point
	## region next door): the one attack that would by itself put him past the leader, however long the odds, when the plan
	## leaves it out: best_throw's {"from", "to", "p"}, {} when there is none worth the saying
	var best := {}
	for t in s.map.territory_ids():
		if s.world.get_territory(str(t)).owner == s.planner or _bonus_broken(s, str(t)) <= 0 or _worth_at_last(s, str(t)) <= -_lead_at_last(s):
			continue
		if _worth_at_last(s, str(t)) < 3: ## (the leader's region, not another's)
			continue
		var one: Dictionary = best_throw(s, [str(t)])
		if not one.is_empty() and float(one["p"]) >= 0.03 and (best.is_empty() or float(one["p"]) > float(best["p"])):
			best = one
	return best


static func _gain_at_last(s: Node, sheet: Types.Sheet) -> int:
	var n := 0
	for raw in sheet.packets:
		n += _worth_at_last(s, (raw as Types.Packet).to_id)
	return n


static func _leader_said(s: Node) -> String:
	var top := ""
	var best := -1
	for r in s.standings():
		if str(r["id"]) != s.planner and int(r["score"]) > best:
			best = int(r["score"])
			top = str(r["id"])
	return Style.who(s.name_of(top))


static func _worth_at_last(s: Node, land: String) -> int:
	## what taking a land closes of the gap: his point, and the leader's lost with the region it breaks
	var top := ""
	var best := -1
	for r in s.standings():
		if str(r["id"]) != s.planner and int(r["score"]) > best:
			best = int(r["score"])
			top = str(r["id"])
	if s.world.get_territory(land).owner != top:
		return 1
	return 2 + _bonus_broken(s, land)


static func _bonus_broken(s: Node, land: String) -> int:
	var o: String = s.world.get_territory(land).owner
	for r in s.map.region_bonus.keys():
		if Array(MapLib.region_members(s.map, str(r))).has(land) and MapLib.holds_region(s.world, s.map, o, str(r)):
			return int(s.map.region_bonus[r])
	return 0


static func trade_fit(s: Node, sheet: Types.Sheet) -> Dictionary:
	## {trade, base, room, home, fit_of_trade}: a sheet's traded set against the room on the planner's lands ({} when
	## it trades none). `home`: the recruits that would have nowhere to stand and go home at the seal
	if s == null or s.world == null or sheet == null or sheet.cash_set.is_empty():
		return {}
	var w: Types.World = s._post_regroup()
	var base: int = Income.income_of(w, s.map, s.planner)
	var trade: int = s.set_value_now()
	var room := 0
	for t in MapLib.player_territory_ids(s.world, s.planner):
		room += Income.cap_of(w, s.map, t)
	var home: int = maxi(0, base + trade - room)
	return {"trade": trade, "base": base, "room": room, "home": home, "fit_of_trade": maxi(0, trade - home)}


static func _keep_cards(s: Node, sheet: Types.Sheet) -> void:
	## v2.9.1 (round 9, B: his plan traded a set for 15 in the last round and 9 went home; for 8 in round 5 and 5 did):
	## the advisor keeps the cards when the recruits they buy would go home, and trades them anyway only in the last
	## round, where the cards are worth nothing after it, and only if some of the set still fits (explain says so).
	## The AI seats plan with Ai.plan directly (session.gd); this is the advisor's sheet only, so their play is as it was
	var g: Dictionary = trade_fit(s, sheet)
	if g.is_empty() or int(g["home"]) <= 0:
		return
	if s.is_last_round() and int(g["fit_of_trade"]) > 0:
		return
	sheet.cash_set = PackedStringArray()
	var allowed: int = mini(int(g["base"]), int(g["room"]))
	var total := 0
	for k in sheet.placements.keys():
		total += int(sheet.placements[k])
	while total > allowed and not sheet.placements.is_empty():
		## a recruit off the land given most (the plan's shape kept), the first in name order among equals
		var keys: Array = sheet.placements.keys()
		keys.sort_custom(func(a, b): return int(sheet.placements[a]) > int(sheet.placements[b]) if int(sheet.placements[a]) != int(sheet.placements[b]) else str(a) < str(b))
		var k0: String = str(keys[0])
		sheet.placements[k0] = int(sheet.placements[k0]) - 1
		if int(sheet.placements[k0]) <= 0:
			sheet.placements.erase(k0)
		total -= 1


static func explain(s: Node, sheet: Types.Sheet) -> Array:
	## Human sentences for each line of a drafted sheet.
	var lines: Array = []
	if sheet.cash_set.size() > 0:
		## v2.9.1 (round 9, B): what will not fit is said on the card ("15 placed · 9 can't fit" came only after)
		var g: Dictionary = trade_fit(s, sheet)
		if not g.is_empty() and int(g["home"]) > 0:
			lines.append(["coins", "Trade in a card set for %d troops: %d of them fit on our lands, %d would go home.%s" % [int(g["trade"]), int(g["fit_of_trade"]), int(g["home"]),
				" It is the last round, and the cards are worth nothing after it." if s.is_last_round() else ""]])
		else:
			lines.append(["coins", "Trade in a card set for %d troops." % s.set_value_now()])
	if not sheet.placements.is_empty():
		var parts: Array = []
		var keys: Array = sheet.placements.keys()
		keys.sort_custom(func(a, b): return int(sheet.placements[a]) > int(sheet.placements[b]))
		var any_full := false
		for k in keys:
			## v2.9.3 (round 11, F6: "Shoal took only 1", and the reason came only when he hit the cap): a land the plan
			## fills says so, the rule beside it
			var full: bool = int(sheet.placements[k]) >= s.place_cap(str(k)) and s.place_cap(str(k)) > 0
			any_full = any_full or full
			parts.append("%d on %s%s" % [int(sheet.placements[k]), s.hex_name(str(k)), " (all it can take)" if full else ""])
		lines.append(["reinforce", "Recruits: " + ", ".join(parts) + "." + (" A land can take 1 recruit a round, plus 1 for each land of ours beside it." if any_full else "")])
	if sheet.regroup != null:
		lines.append(["move", "Move %d from %s to %s, toward the front." % [sheet.regroup.strength, s.hex_name(sheet.regroup.from_id), s.hex_name(sheet.regroup.to_id)]])
	var by_target := {}
	for raw in sheet.packets:
		var p: Types.Packet = raw
		if not by_target.has(p.to_id):
			by_target[p.to_id] = {"n": 0, "from": [], "by_from": {}, "surge": p.surge_to}
		if p.surge_to != "":
			by_target[p.to_id]["surge"] = p.surge_to ## (v2.11: any of its columns', not the first one's alone)
		by_target[p.to_id]["n"] += p.strength
		by_target[p.to_id]["from"].append(s.hex_name(p.from_id))
		by_target[p.to_id]["by_from"][p.from_id] = int(by_target[p.to_id]["by_from"].get(p.from_id, 0)) + p.strength
	for to in by_target.keys():
		var info: Dictionary = by_target[to]
		## v2.7: his word is the order card's word for the same attack: priced as session.odds_into prices it (from
		## two lands it is two fronts, rules 21), against what the land holds now (expected_defense), and said as
		## the card says it (OddsSaid: "near certain", never "lock"; Combat's bands are the AI's)
		var d: int = int(s.expected_defense(str(to))["now"])
		var bonus: int = MapLib.defender_bonus(s.world, s.map, str(to))
		var word: String = OddsSaid.CERTAIN
		if d > 0:
			var by_from: Dictionary = info["by_from"]
			var p: float = Combat.fronts_capture_rate(by_from.values(), d, s.map.battle, bonus) if s.map.rules >= 21 and by_from.size() > 1 \
				else Combat.capture_rate(int(info["n"]), d, s.map.battle, bonus)
			word = OddsSaid.word(p)
		if d <= 0 and BoardFacts.rival_beside(s, str(to), s.world.get_territory(str(to)).owner):
			## v2.11 ("certain", of two empty lands in round 1: rivals marched on both, and four of the five men died)
			word = "ours, if nobody else marches on it"
		var txt := "Attack %s with %d from %s — %s." % [s.hex_name(to), info["n"], " and ".join(info["from"]), word]
		## v2.8.1 (a first-time player, 9 Dec: "likely" against the 2 in Sound, and Quill had 8 there by the battle): the
		## word against what it holds now, and, when its owner could make it a different fight, against the most he could
		var ceil: int = int(s.expected_defense(str(to))["ceiling"])
		if d > 0 and ceil > d:
			var by_from2: Dictionary = info["by_from"]
			var p2: float = Combat.fronts_capture_rate(by_from2.values(), ceil, s.map.battle, bonus) if s.map.rules >= 21 and by_from2.size() > 1 \
				else Combat.capture_rate(int(info["n"]), ceil, s.map.battle, bonus)
			var word2: String = OddsSaid.word(p2)
			if word2 != word:
				txt += " Against the %d there now; if %s reinforces it fully (%d): %s." % [d, s.name_of(s.world.get_territory(str(to)).owner), ceil, word2]
		if str(info["surge"]) != "":
			txt += " If it falls, surge on into %s." % s.hex_name(str(info["surge"]))
		lines.append(["attack", txt])
	var claim: Dictionary = claim_lands(s)
	if not claim.is_empty():
		var hit: Array = strikes(sheet, claim["lands"])
		if hit.is_empty():
			lines.append(["shield", "%s claim wins the war as this round ends, and no land that breaks it is in our reach. Hope another breaks it." % Style.owns(s.name_of(str(claim["by"])), true)])
		else:
			lines.append(["shield", "%s claim wins the war as this round ends unless it is broken: that is what %s for." % [Style.owns(s.name_of(str(claim["by"])), true), "the attack on %s is" % s.hex_name(str(hit[0])) if hit.size() == 1 else "the attacks on %s are" % " and ".join(PackedStringArray(hit.map(func(t): return s.hex_name(str(t)))))]])
	var order: Dictionary = own_order(s) if claim.is_empty() else {}
	if not order.is_empty():
		## v2.11: what the plan does for the card in his hand, or that it does nothing for it
		var hit2: Array = serving(s, sheet, order)
		var far: String = "%s (%d of %d)" % [str(order["said"]), int(order["done"]), int(order["of"])]
		var crowns: bool = bool(order.get("crowns", false))
		var count := ""
		if crowns and int(order["rounds"]) == 1:
			var top: Dictionary = most_crowns(s)
			far = "the crowns"
			count = " The most of them wins the war as this round ends: we hold %d, %s." % [int(order["done"]), "the most" if (top["by"] as Array) == [s.planner] else "level with the most" if (top["by"] as Array).has(s.planner) else "and the most is %d" % int(top["n"])]
		if not bool(order["reach"]):
			lines.append(["seal", "%s: out of reach in the %s left. This plan plays for the points, which decide the war if nobody carries an order out." % [far.left(1).to_upper() + far.substr(1), "one round" if int(order["rounds"]) == 1 else "%d rounds" % int(order["rounds"])]])
		elif hit2.is_empty():
			lines.append(["seal", "No attack for %s has better than an even chance if they reinforce, so this plan builds up for the next round." % far if int(order["rounds"]) > 1 else ("No attack for another crown has a fair chance if they reinforce." + count if count != "" else "No attack for %s has a fair chance if they reinforce, and this is the last round." % far)])
		else:
			var surged: bool = hit2.size() == 1 and not by_target.has(str(hit2[0]))
			lines.append(["crown" if crowns else "seal", "%s for %s." % ["The surge on into %s is" % s.hex_name(str(hit2[0])) if surged else "The attack on %s is" % s.hex_name(str(hit2[0])) if hit2.size() == 1 else "The attacks on %s are" % " and ".join(PackedStringArray(hit2.map(func(t): return s.hex_name(str(t))))), far] + count])
	var task: Dictionary = posting_task(s) if claim.is_empty() and order.is_empty() else {}
	if not task.is_empty():
		var hit3: Array = serving(s, sheet, task)
		var doors: bool = str(task["task"]) == "walkins"
		if doors:
			## (v2.11, round five: "Nothing for the posting's task is worth the risk", over an attack that did count for it: any
			## rival's land does, if his men march out of it the same round)
			hit3 = []
			for raw3 in sheet.packets:
				var to3: String = (raw3 as Types.Packet).to_id
				if not hit3.has(to3) and s.world.players.has(s.world.get_territory(to3).owner) and Income.max_send(s.world.get_territory(to3)) > 0:
					hit3.append(to3)
		var names3: String = _and_names(hit3.map(func(t): return s.hex_name(str(t)))) if not hit3.is_empty() else ""
		var one3: bool = hit3.size() == 1
		var far2: String = "the posting's task (%d of %d)" % [int(task["done"]), int(task["of"])]
		if hit3.is_empty():
			lines.append(["seal", "Nothing for %s is worth the risk this round." % far2 if not (task["lands"] as Array).is_empty() else "No land beside ours looks like emptying this round, so nothing here is for %s." % far2])
		elif doors:
			lines.append(["seal", "%s for %s if %s men march out elsewhere this round. If they march at us, the columns meet on the road." % [("The attack on %s counts" if one3 else "The attacks on %s count") % names3, far2, "its" if one3 else "their"]])
		else:
			lines.append(["seal", "%s for %s." % [("The attack on %s is" if one3 else "The attacks on %s are") % names3, far2]])
	var ours: Array = own_claim_lands(s)
	if not ours.is_empty():
		lines.append(["shield", ("Our claim wins the war if it stands as this round ends: nobody" if Victory.claimants(s.world).has(s.planner) or Victory.claimant(s.world) == s.planner else "Our crowns are the war now: nobody") + " marches out of %s%s." % [_and_names(ours.map(func(t): return s.hex_name(str(t)))),
			", and the recruits go there first" if ours.any(func(t): return int(sheet.placements.get(str(t), 0)) > 0) else ". No recruits can reach %s this round" % ("it" if ours.size() == 1 else "them")]])
	elif sheet.packets.is_empty() and claim.is_empty():
		lines.append(["shield", "Hold this round. Nothing out there is worth the risk."])
	elif claim.is_empty() and behind_at_last(s) and _gain_at_last(s, sheet) < -_lead_at_last(s):
		var shot: Dictionary = long_shot_at_last(s)
		lines.append(["shield", "It is the last round, and nothing in our reach takes first place from %s. This plan is for the place we have." % _leader_said(s) if shot.is_empty() else \
			"It is the last round. One throw could take first place from %s: %s, from %s. It breaks a region of theirs, %d points at a stroke; %s, %d%% against the men there now. This plan is for the place we have: the throw is yours to choose." % [
				_leader_said(s), s.hex_name(str(shot["to"])), s.hex_name(str(shot["from"])), _bonus_broken(s, str(shot["to"])), OddsSaid.word(float(shot["p"])), OddsSaid.pct(float(shot["p"]))]])
	elif claim.is_empty() and behind_at_last(s):
		var why := ""
		for raw2 in sheet.packets:
			var lt: String = (raw2 as Types.Packet).to_id
			if why == "" and _bonus_broken(s, lt) > 0:
				why = " Taking %s breaks a region of %s: %d points off him at a stroke." % [s.hex_name(lt), Style.who(s.name_of(s.world.get_territory(lt).owner)), _bonus_broken(s, lt)]
		lines.append(["shield", "It is the last round and we are behind on points: holding loses the war, so we throw what we have." + why])
	## v2.8.1 (a first-time player, 9 Dec): the advisor's own dispatch said "Quill could bring up to 16 against Reef",
	## and his plan marched Reef's men off without a word. Where his plan leaves a land for the taking, he says so,
	## and that it is a risk he would take (the plan is his judgment, the AI's: it isn't changed here)
	for o in at_risk_either(s, sheet):
		lines.append(["shield", "%s could fall whether its column goes or not: %s could bring up to %d against it, more than the %d it would have with them home. It keeps %s." % [
			s.hex_name(str(o["land"])), s.name_of(str(o["by"])), int(o["max"]), int(o["left"]) + int(o["marched"]), str(o.get("said", str(o["left"])))]])
	for o in left_open(s, sheet):
		lines.append(["shield", "It leaves %s with %s, and %s could bring up to %d against it. A risk I would take; keep more there if you won't." % [
			s.hex_name(str(o["land"])), str(o.get("said", str(o["left"]))), s.name_of(str(o["by"])), int(o["max"])]])
	return lines


static func _and_names(names: Array) -> String:
	return str(names[0]) if names.size() == 1 else ", ".join(PackedStringArray(names.slice(0, -1))) + " and " + str(names[-1])


static func left_open(s: Node, sheet: Types.Sheet) -> Array:
	## the lands a drafted sheet marches out of and leaves for the taking (BoardFacts.walk_ins), on the world as it would
	## stand were it sealed: its recruits placed, its columns gone (as session.projected_world does for the sheet written)
	if s.world == null or sheet == null or sheet.packets.is_empty():
		return []
	var w: Types.World = s.world.clone()
	for k in sheet.placements.keys():
		var t: Types.TerritoryState = w.get_territory(str(k))
		if t != null:
			t.armies += int(sheet.placements[k])
	for raw in sheet.packets:
		var p: Types.Packet = raw
		var ts: Types.TerritoryState = w.get_territory(p.from_id)
		if ts != null and ts.owner == s.planner:
			ts.armies = maxi(0 if ts.garrison >= 1 else 1, ts.armies - p.strength)
	var found: Array = BoardFacts.walk_ins(w, s.map, s.planner, sheet)
	for o in found:
		o["said"] = held_said(w.get_territory(str(o["land"])), Tutorial.dug_in_taught(s))
	return found


static func _projected(s: Node, sheet: Types.Sheet) -> Types.World:
	## the world as it would stand were the sheet sealed: its recruits placed, its columns gone (left_open's)
	var w: Types.World = s.world.clone()
	for k in sheet.placements.keys():
		var t: Types.TerritoryState = w.get_territory(str(k))
		if t != null:
			t.armies += int(sheet.placements[k])
	for raw in sheet.packets:
		var p: Types.Packet = raw
		var ts: Types.TerritoryState = w.get_territory(p.from_id)
		if ts != null and ts.owner == s.planner:
			ts.armies = maxi(0 if ts.garrison >= 1 else 1, ts.armies - p.strength)
	return w


static func at_risk_either(s: Node, sheet: Types.Sheet) -> Array:
	## v2.9.2 (round 10: Cape fell in round 8, unflagged, to Quill's 14 against the 3 its column left): a land the sheet
	## marches out of that could fall even were its column home isn't a walk-in (the column didn't open it), but the
	## plan says so all the same: what it keeps, and what it would have with them home
	var found: Array = []
	if s.world == null or sheet == null or sheet.packets.is_empty():
		return found
	var w: Types.World = _projected(s, sheet)
	var named := {}
	for o in left_open(s, sheet):
		named[str(o["land"])] = true
	var struck := {}
	var marched := {}
	for raw in sheet.packets:
		var p: Types.Packet = raw
		if not struck.has(p.from_id):
			struck[p.from_id] = {}
		struck[p.from_id][p.to_id] = true
		marched[p.from_id] = int(marched.get(p.from_id, 0)) + p.strength
	var keys: Array = marched.keys()
	keys.sort()
	for land in keys:
		var ts: Types.TerritoryState = w.get_territory(str(land))
		if named.has(str(land)) or ts == null or ts.owner != s.planner:
			continue
		var th: Dictionary = BoardFacts.threat_on(w, s.map, s.planner, str(land), struck[land])
		var left: int = ts.armies + ts.garrison
		if th.is_empty() or not BoardFacts.could_take(int(th["max"]), left + int(marched[land])):
			continue
		found.append({"land": str(land), "left": left, "marched": int(marched[land]), "by": str(th["owner"]), "from": str(th["from"]),
			"froms": th.get("froms", [str(th["from"])]), "max": int(th["max"]), "said": held_said(ts, Tutorial.dug_in_taught(s))})
	return found


static func held_said(ts: Types.TerritoryState, taught := true) -> String:
	## v2.9.1 (round 9, C: "the advisor said 4 there; the token said 2 and a shield of 2"): a land's men said as its
	## token draws them (Income.home_split): who can march, then who stays home on the shield.
	## B-022: `taught` false in the designed tutorial's first two rounds, where digging in is still round 3's lesson:
	## the same two numbers, the men at home said as "who stay home"
	if ts == null or ts.owner == Types.UNOCCUPIED:
		return "nobody"
	var sp: Array = Income.home_split(ts)
	var march: int = int(sp[0])
	var home: int = int(sp[1])
	var stays: String = ("%d dug in" % home) if ts.garrison >= 1 else "the 1 who stays"
	if not taught and ts.garrison >= 1:
		stays = "the 1 who stays home" if home == 1 else "%d who stay home" % home
	if home <= 0:
		return "%d" % march
	if march <= 0:
		return stays
	return "%d and %s" % [march, stays]


const ADOPTED := "counsel_adopted" ## the round the advisor's plan was last put on the sheet (a session meta)


static func adopt(s: Node, sheet: Types.Sheet) -> void:
	var mine := Types.Sheet.new()
	mine.player_id = s.planner
	mine.placements = sheet.placements.duplicate()
	mine.cash_set = sheet.cash_set.duplicate()
	for raw in sheet.packets:
		var p: Types.Packet = raw
		var q := Types.Packet.new()
		q.from_id = p.from_id
		q.to_id = p.to_id
		q.strength = p.strength
		q.surge_to = p.surge_to
		q.stance = p.stance if p.stance != "" else "judgment" ## the advisor's own doctrine
		mine.packets.append(q)
		if q.surge_to != "":
			mine.surges[q.to_id] = q.surge_to ## v1.3: the surge belongs to the land being taken
	if sheet.regroup != null and s.world.round > 1:
		var r := Types.Regroup.new()
		r.from_id = sheet.regroup.from_id
		r.to_id = sheet.regroup.to_id
		r.strength = sheet.regroup.strength
		mine.regroup = r
	s.drafts[s.planner] = mine
	s.set_meta(ADOPTED, int(s.world.round)) ## v2.9.1 (round 8, F5): the tutorial's words follow the plan once it's taken
	s.clamp_packets()
	s.changed.emit()


# ---------------------------------------------------------------- tutorial lessons

static func lesson(s: Node, surge_pick: int) -> Dictionary:
	## The scripted Isthmus lessons (tutorial) and the gentle first-game hints.
	var ph: int = s.phase
	if ph != Session.Phase.PLANNING and ph != Session.Phase.OPENING:
		return {}
	if surge_pick >= 0:
		return _item("surgepick", "Pick where the survivors go next: any enemy or empty land touching the target. They only go if the first attack wins, and surges happen after every other battle.", "neutral", "", [], 200)
	var volleys: bool = s.map.battle == Combat.MODE_VOLLEYS
	## v1.14: the tutorial plays the firing line (v1.6): only five men fire, and an even volley is fired again
	var volley_rule := "Battles are fought volley by volley: each side rolls a die, times five, plus the men in its firing line (at most five). The loser of each volley loses a man, until one side is gone. An even volley is fired again." if s.map.fire_line \
		else "Battles are fought volley by volley: each side rolls a die, times five, plus its armies. The loser of each volley loses a man, until one side is gone. Ties go to the attacker."
	var battle_rule := volley_rule if volleys else "Battles are one roll: armies plus one die. Higher total wins, ties go to the attacker, and the winner loses half the loser's size."
	if Tutorial.staged(s):
		## v2.7: the designed war's lessons (game/core/tutorial.gd); off its page, the advisor's own advice
		return Tutorial.lesson(s)
	if bool(s.config.get("tutorial", false)):
		## (a tutorial saved before v2.7, dealt at random: its own lessons, as they were)
		var r: int = s.world.round
		if ph == Session.Phase.OPENING:
			## v2.3: the banner says to name the capital; the lesson says what the crown is, and how deployment ends
			if s.placeable_left() <= 0:
				return _item("t-open2", "All placed. Press SEAL on the dial and every commander's armies take the field at once.", "pleased", "", [], 150)
			return _item("t-open", "Welcome, Commander. This is the Isthmus: a north shore and a south shore joined only by The Gate. The crown is our capital (I have pencilled one in): it pays two recruits a round and fights like a fortress. First, place your starting armies — click one of our lands to add one there.", "neutral", "welcome", [], 150)
		if r == 1:
			if s.plan_step == "reinforce":
				if s.placeable_left() > 0:
					return _item("t-r1a", "Every round begins with the reinforcement phase. Click our lands to place the recruits — they can attack this very round. The ≤ badge on an enemy land is the most it could hold after they secretly reinforce.", "neutral", "reinforce", [], 150)
				return _item("t-r1a2", "All placed. Press ORDERS to move on to the orders phase and choose where to strike.", "pleased", "", [], 150)
			if s.sheet().packets.is_empty():
				return _item("t-r1b", "Now attack: with our land selected, click an enemy or empty neighbour, or drag onto it. Every order happens at once — and armies you send LEAVE HOME.", "neutral", "attack_hint", [], 150)
			return _item("t-r1c", battle_rule + " Happy? Press SEAL, then watch it unfold — you roll the dice in your own battles.", "pleased", "", [], 150)
		if r == 2:
			return _item("t-r2", "Lands we hold dig in: each round a held land gains a dug-in defender (the brass shield beside its number: steel, then gold, as more dig in). They never march, so a dug-in land can send every other soldier and still stay ours. And after every round's battles comes the regroup phase, when we march troops one land toward the front." if s.map.maneuvers else "Lands we hold dig in: each round a held land gains a dug-in defender (the little shield). They never march, so a dug-in land can send every other soldier and still stay ours. From now on we may also make one move: drag onto a land of ours.", "neutral", "dug_in", [], 150)
		if r == 3:
			return _item("t-r3", "Surge: after ordering an attack, drag from the land you're attacking on to the next one. If the attack wins, the men who took it push on — after every other battle. Click the surge arrow to choose how many.", "neutral", "surge", [], 150)
		if s.is_last_round():
			return _item("t-last", "Final round! Score is lands plus region bonuses, so take what land you can. But armies that march leave home: keep enough behind to hold what you have.", "alarmed", "final", [], 150)
		if r == 4:
			return _item("t-r4", "Look for a walk-in: the faded arrows show where everyone marched last round. A land left with one man falls to a small push.", "neutral", "", [], 150)
	elif s.world.round == 1 and ph == Session.Phase.PLANNING and s.plan_step == "reinforce":
		return _item("r1r", "The reinforcement phase: click our lands to place the recruits, then press ORDERS. Or press 'Advisor's plan' and I will draft the whole sheet for you.", "neutral", "", [], 35)
	elif s.world.round == 1 and ph == Session.Phase.PLANNING and s.sheet().packets.is_empty():
		return _item("r1", "The orders phase: select one of our lands, then click an enemy neighbour to attack — or drag onto it.", "neutral", "", [], 35)
	return {}
