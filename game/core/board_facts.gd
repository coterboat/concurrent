## v1.13: what the planning map says that the engine already knows. Pure functions of a world
## (no Node, no UI, no RNG): the board draws them, the land tooltip words them, the tests pin them.
## Display only; nothing here changes an outcome.
##   threats: how much could land on each of your lands next round, and from whom (v2.8: under the round's weather)
##   hinges:  your lands that hold the road home for others (supply maps)
##   shares:  who holds how much of each region
##   ways_in: how many crossings lead into a region, and where
extends RefCounted

const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Income := preload("res://engine/income.gd")
const Cards := preload("res://engine/cards.gd")
const Weather := preload("res://engine/weather.gd")
const Style := preload("res://game/core/style.gd")


static func threats(w: Types.World, map: Types.MapDef, pid: String) -> Dictionary:
	## land -> {max, owner, from, held, danger, capital}. `max` is the biggest single commander's
	## punch (every man they can march from their bordering lands, plus the most they could place
	## there); `held` is everyone on the land. A land is in `danger` when that punch clearly
	## outnumbers it; a capital, as soon as it could be outnumbered at all.
	var out := {}
	var cap: String = MapLib.capital_of(w, map, pid)
	for t in MapLib.player_territory_ids(w, pid):
		var th: Dictionary = threat_on(w, map, pid, str(t))
		if th.is_empty():
			continue
		var ts: Types.TerritoryState = w.get_territory(str(t))
		var held: int = ts.armies + ts.garrison
		var mx: int = int(th["max"])
		var is_cap: bool = str(t) == cap
		var danger: bool = in_danger(mx, held, is_cap)
		out[str(t)] = {"max": mx, "owner": str(th["owner"]), "from": str(th["from"]), "held": held, "danger": danger, "capital": is_cap}
	return out


static func threat_on(w: Types.World, map: Types.MapDef, pid: String, t: String, but: Dictionary = {}) -> Dictionary:
	## {owner, max, from}: the biggest single-owner punch that could land on t, everyone who can
	## march from their bordering lands plus what they could place there ({} when nobody borders it).
	## v2.7: `but` leaves neighbours out (the lands t itself is marching on: walk_ins)
	## v2.8 (the war lane): under the round's weather, nothing comes over a crossing the storm closes, and through mud
	## no more than its column from each land (with the rule off, as before)
	## v2.11 (round eleven: "up to 22 against Ambermarch", and Oren had 10 to march and 6 recruits for all his lands): each
	## land's punch counted his whole income again. The recruits (a set's too, while he holds three cards) are one purse
	var by_owner := {}
	var from := {}
	var lands := {} ## owner -> [[land, punch]]
	var sent := {} ## owner -> the men who can march, over every land
	var room := {} ## owner -> the recruits those lands could take and still send
	var over := {} ## owner -> the free soldiers a set's own cards could bring on top (three cards, three at most)
	var wx: bool = Weather.on(map)
	for n in MapLib.neighbors(map, t):
		var ns: Types.TerritoryState = w.get_territory(n)
		var o: String = ns.owner
		if o == pid or o == Types.UNOCCUPIED or o == Income.NEUTRAL_ID or but.has(n):
			continue
		if wx and Weather.closed(map, w.round, n, t):
			continue
		var march: int = Income.max_send(ns)
		var takes: int = mini(Income.cap_of(w, map, n), purse(w, map, o))
		var col: int = Weather.cap(map, w.round, n, t) if wx else 0
		if col > 0:
			march = mini(march, col)
			takes = mini(takes, col - march)
		var free: int = card_man(w, map, o) if col <= 0 or march + takes < col else 0 ## a set's own land gets a man over its limit
		var punch: int = march + takes + free
		sent[o] = int(sent.get(o, 0)) + march
		over[o] = mini(3, int(over.get(o, 0)) + free)
		room[o] = int(room.get(o, 0)) + takes
		if not from.has(o) or punch > int(from[o][1]):
			from[o] = [n, punch]
		## v2.9.1 (round 8, F6): every land the punch is summed over ("up to 5 from Ridge" was Ridge's and Mill's men)
		if not lands.has(o):
			lands[o] = []
		(lands[o] as Array).append([n, punch])
	for o in sent.keys():
		by_owner[o] = int(sent[o]) + mini(int(room[o]), purse(w, map, o)) + int(over[o])
	var best := {}
	for o in by_owner.keys():
		if best.is_empty() or int(by_owner[o]) > int(best["max"]):
			var ls: Array = lands[o]
			ls.sort_custom(func(a, b): return int(a[1]) > int(b[1]) if int(a[1]) != int(b[1]) else str(a[0]) < str(b[0]))
			best = {"owner": o, "max": int(by_owner[o]), "from": from[o][0], "froms": ls.map(func(x): return str(x[0]))}
	return best


static func purse(w: Types.World, map: Types.MapDef, owner: String) -> int:
	## the most recruits a commander could place this round, over all his lands: his income, and a set's worth while he
	## holds the cards for one
	var ps: Types.PlayerState = w.players.get(owner, null)
	var by_set: int = Cards.set_value(w.sets_cashed) if map.cards and ps != null and ps.cards.size() >= 3 else 0
	return Income.income_of(w, map, owner) + by_set


static func card_man(w: Types.World, map: Types.MapDef, owner: String) -> int:
	## v2.11 (round ten: "at most 13", and 14 stood there: Quill had turned in the land's own card, whose free soldier comes
	## over the limit): one man more a land could hold than its limit says, while its owner holds a set's worth of cards
	var ps: Types.PlayerState = w.players.get(owner, null)
	return 1 if map.rules >= 16 and map.cards and ps != null and ps.cards.size() >= 3 else 0


static func froms_said(froms: Array, hex_name: Callable) -> String:
	## "Beacon", "Beacon and Mill", "Beacon, Mill and Sound": every land a "could bring up to N" is summed over
	var names: Array = froms.map(func(x): return str(hex_name.call(str(x))))
	if names.size() <= 1:
		return "".join(names)
	return ", ".join(names.slice(0, names.size() - 1)) + " and " + str(names[-1])


static func in_danger(punch: int, held: int, capital: bool) -> bool:
	## the map's threat line (threats, above): a punch that clearly outnumbers the land; a capital, any that could
	return (punch > held) if capital else (punch >= held + 3 and float(punch) >= float(held) * 1.5)


static func could_take(punch: int, held: int) -> bool:
	## v2.9.1: a land a rival could take: more could come at it than stand in it (the dice decide the rest)
	return punch > held


static func walk_ins(after: Types.World, map: Types.MapDef, pid: String, sheet: Types.Sheet) -> Array:
	## v2.7 (the play critic, 0b2fe07: "when you seal orders that strip a land your own threat line marks as in
	## danger, show one 'this is the walk-in' preview on that land"): the lands this sheet marches out of and
	## leaves for the taking, worst first: [{land, left, marched, by, from, max, capital, cut}].
	## `after` is the world as it will stand when the sheet is sealed (session.projected_world: recruits placed,
	## columns gone). A land counts when a neighbour it isn't marching on (v2.4, the owner: only "another adjacent
	## region that you could be attacked by outside of the one you're invading") could bring enough against what
	## stays: two or more against a single man, or more than stays where the men sent would have held it
	## (could_take; v2.7 to v2.9 asked for a punch over the threat line). `by` is the commander with the biggest punch, `from` the land of theirs that brings most of it,
	## `max` the punch (threat_on: everyone who can march, and the most they could place), `cut` the lands this
	## one holds the road home for.
	var out: Array = []
	if sheet == null or after == null:
		return out
	var marched := {}
	var struck := {}
	var sent := {} ## "from>to" -> men
	var road_open := {} ## lands open by the road they march on (below)
	for raw in sheet.packets:
		var p: Types.Packet = raw
		marched[p.from_id] = int(marched.get(p.from_id, 0)) + p.strength
		sent[p.from_id + ">" + p.to_id] = int(sent.get(p.from_id + ">" + p.to_id, 0)) + p.strength
		if not struck.has(p.from_id):
			struck[p.from_id] = {}
		struck[p.from_id][p.to_id] = true
	if marched.is_empty():
		return out
	var cap: String = MapLib.capital_of(after, map, pid)
	var road: Dictionary = hinges(after, map, pid)
	for land in marched.keys():
		var ts: Types.TerritoryState = after.get_territory(str(land))
		if ts == null or ts.owner != pid:
			continue
		var th: Dictionary = threat_on(after, map, pid, str(land), struck[land])
		var left: int = ts.armies + ts.garrison
		## v2.9.1 (round 9, A: the advisor's "Attack Wold with 10 from Cairn and Moor and Shoal" left Cairn 2 dug in and
		## sent its 2 down the Wold road; Quill's Wold column beat those 2 on the road and walked into Cairn, and
		## nothing had said so). A land it marches on can still come the other way: on the road it meets only this
		## land's own column, then what stays. The owner's v2.4 rule leaves that land out while the column from here
		## and what stays would hold it (as when a land marches out in strength); where they wouldn't, it counts
		for tgt in (struck[land] as Dictionary).keys():
			var tt: Types.TerritoryState = after.get_territory(str(tgt))
			if tt == null or tt.owner == pid:
				continue
			var others := {}
			for n in MapLib.neighbors(map, str(land)):
				if str(n) != str(tgt):
					others[str(n)] = true
			var th_t: Dictionary = threat_on(after, map, pid, str(land), others)
			if th_t.is_empty() or not could_take(int(th_t["max"]), left + int(sent.get(str(land) + ">" + str(tgt), 0))):
				continue
			if not road_open.has(str(land)):
				road_open[str(land)] = {}
			road_open[str(land)][str(tgt)] = true
		## v2.11 (round ten: "Quill could bring up to 17" beside the badge's 25, the land marched on's men without the
		## 8 of the land next to it): once that land counts, it counts with everyone else who could come
		if road_open.has(str(land)):
			var out_of_it: Dictionary = (struck[land] as Dictionary).duplicate()
			for tgt in (road_open[str(land)] as Dictionary).keys():
				out_of_it.erase(tgt)
			th = threat_on(after, map, pid, str(land), out_of_it)
		if th.is_empty():
			continue
		var mx: int = int(th["max"])
		var is_cap: bool = str(land) == cap
		var bare: bool = left <= 1 and mx >= 2
		## v2.9.1 (round 8, F4): "could take" is the test, as the plan's ring and the doors say it: more could come
		## than stay, where those who marched would have held it. The threat line (in_danger: a clear 3 over and half
		## again) let the advisor's last-round plan leave Ridge 3 against Mill's 5 with no ring and no stop, and Oren
		## took it 4 against 3
		var opened: bool = (could_take(mx, left) and not could_take(mx, left + int(marched[land]))) or road_open.has(str(land))
		if not (bare or opened):
			continue
		out.append({"land": str(land), "left": left, "marched": int(marched[land]), "by": str(th["owner"]), "from": str(th["from"]),
			"froms": th.get("froms", [str(th["from"])]), "max": mx, "capital": is_cap, "cut": road.get(str(land), [])})
	out.sort_custom(func(a, b):
		if bool(a["capital"]) != bool(b["capital"]):
			return bool(a["capital"])
		if (a["cut"] as Array).size() != (b["cut"] as Array).size():
			return (a["cut"] as Array).size() > (b["cut"] as Array).size()
		if int(a["max"]) - int(a["left"]) != int(b["max"]) - int(b["left"]):
			return int(a["max"]) - int(a["left"]) > int(b["max"]) - int(b["left"])
		return str(a["land"]) < str(b["land"]))
	return out


static func hinges(w: Types.World, map: Types.MapDef, pid: String) -> Dictionary:
	## land -> [the lands of yours it would cut off if it fell]. Supply maps only, and never the
	## capital (if it falls the court flees, and the road home runs somewhere new).
	var out := {}
	if map == null or not map.supply:
		return out
	var fed: Dictionary = MapLib.supplied_ids(w, map, pid)
	var cap: String = MapLib.capital_of(w, map, pid)
	for t in fed.keys():
		if str(t) == cap:
			continue
		var ts: Types.TerritoryState = w.get_territory(str(t))
		var was: String = ts.owner
		ts.owner = Income.NEUTRAL_ID ## as if it fell (put back below: the world is borrowed)
		var still: Dictionary = MapLib.supplied_ids(w, map, pid)
		ts.owner = was
		var lost: Array = []
		for o in fed.keys():
			if str(o) != str(t) and not still.has(o):
				lost.append(str(o))
		if not lost.is_empty():
			lost.sort()
			out[str(t)] = lost
	return out


static func shares(w: Types.World, map: Types.MapDef) -> Dictionary:
	## region -> {members, by: {owner: n}, leader, led, to_go}. `to_go` is how many lands the
	## leader still needs (0: they hold it all). Empty and neutral lands count for nobody.
	var out := {}
	for r in map.region_bonus.keys():
		var members: PackedStringArray = MapLib.region_members(map, str(r))
		var by := {}
		for t in members:
			var o: String = w.get_territory(t).owner
			if o == Types.UNOCCUPIED or o == Income.NEUTRAL_ID:
				continue
			by[o] = int(by.get(o, 0)) + 1
		var leader := ""
		for o in by.keys():
			if leader == "" or int(by[o]) > int(by[leader]) or (int(by[o]) == int(by[leader]) and str(o) < leader):
				leader = str(o)
		var led: int = int(by.get(leader, 0))
		out[str(r)] = {"members": members, "by": by, "leader": leader, "led": led, "to_go": members.size() - led}
	return out


static func missing(w: Types.World, map: Types.MapDef, region: String, pid: String) -> Array:
	## v2.8.7 (round 7, M6): the region's lands `pid` doesn't hold, in the map's order: [[land, owner], ...]
	var out: Array = []
	for t in MapLib.region_members(map, region):
		var o: String = w.get_territory(t).owner
		if o != pid:
			out.append([str(t), o])
	return out


static func missing_words(w: Types.World, map: Types.MapDef, region: String, pid: String, name_of: Callable, hex_name: Callable, most: int = 3) -> String:
	## "Redfield is Captain Oren's", "Redfield is Captain Oren's, Kelwell is empty": the lands still wanting, by
	## whom, when there are `most` or fewer ("" otherwise, or when none is wanting)
	var gone: Array = missing(w, map, region, pid)
	if gone.is_empty() or gone.size() > most:
		return ""
	var bits: Array = []
	for g in gone:
		var o: String = str(g[1])
		var whose: String = "empty" if o == Types.UNOCCUPIED else ("neutral" if o == Income.NEUTRAL_ID else (func(whose_o: String) -> String: return "yours" if whose_o == "your" else whose_o).call(Style.owns(str(name_of.call(o)))))
		bits.append("%s is %s" % [str(hex_name.call(str(g[0]))), whose])
	return ", ".join(bits)


static func ways_in(map: Types.MapDef, region: String) -> Array:
	## [[outside, inside], ...]: every crossing into the region, sorted
	var inside := {}
	for t in MapLib.region_members(map, region):
		inside[t] = true
	var out: Array = []
	for t in inside.keys():
		for n in MapLib.neighbors(map, str(t)):
			if not inside.has(n):
				out.append([str(n), str(t)])
	out.sort_custom(func(a, b): return str(a[1]) + str(a[0]) < str(b[1]) + str(b[0]))
	return out


static func rival_beside(s: Node, to: String, owner: String) -> bool:
	## a commander other than us and the land's owner has men beside it who could march this round
	for nb in MapLib.neighbors(s.map, to):
		var ts: Types.TerritoryState = s.world.get_territory(str(nb))
		if ts == null or ts.owner == s.planner or ts.owner == owner or ts.owner == "" or ts.owner == Types.UNOCCUPIED or ts.owner == Income.NEUTRAL_ID:
			continue
		if ts.armies > 0:
			return true
	return false
