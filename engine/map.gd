## Static map queries. No Node. No UI. No RNG.
extends RefCounted

const Types := preload("res://engine/types.gd")
const Weather := preload("res://engine/weather.gd")


static func neighbors(map: Types.MapDef, terr_id: String) -> PackedStringArray:
	var t: Types.TerritoryDef = map.get_territory(terr_id)
	if t == null:
		return PackedStringArray()
	var ids: Array = Array(t.adjacent)
	ids.sort()
	return PackedStringArray(ids)


static func is_adjacent(map: Types.MapDef, a: String, b: String) -> bool:
	return map.is_adjacent(a, b)


static func friendly_neighbor_count(world: Types.World, map: Types.MapDef, terr_id: String) -> int:
	var ts: Types.TerritoryState = world.get_territory(terr_id)
	if ts == null or ts.owner == Types.UNOCCUPIED:
		return 0
	var n := 0
	for adj in neighbors(map, terr_id):
		var other: Types.TerritoryState = world.get_territory(adj)
		if other != null and other.owner == ts.owner:
			n += 1
	return n


static func player_territory_ids(world: Types.World, player_id: String) -> PackedStringArray:
	var ids: Array = []
	for terr_id in world.territories.keys():
		var ts: Types.TerritoryState = world.territories[terr_id]
		if ts.owner == player_id:
			ids.append(str(terr_id))
	ids.sort()
	return PackedStringArray(ids)


static func region_members(map: Types.MapDef, region: String) -> PackedStringArray:
	var ids: Array = []
	for terr_id in map.territory_ids():
		var t: Types.TerritoryDef = map.get_territory(terr_id)
		if t != null and t.region == region and region != "":
			ids.append(terr_id)
	ids.sort()
	return PackedStringArray(ids)


static func sum_armies(world: Types.World) -> int:
	var n := 0
	for terr_id in world.territories.keys():
		var ts: Types.TerritoryState = world.territories[terr_id]
		n += ts.armies + ts.garrison
	return n


static func hex_invariant_error(world: Types.World) -> String:
	for terr_id in world.territories.keys():
		var ts: Types.TerritoryState = world.territories[terr_id]
		if ts.armies < 0:
			return "%s has negative armies %s" % [terr_id, ts.armies]
		if ts.garrison < 0:
			return "%s has negative garrison %s" % [terr_id, ts.garrison]
		if ts.owner == Types.UNOCCUPIED:
			if ts.armies != 0 or ts.garrison != 0:
				return "%s unoccupied but armies %s garrison %s" % [terr_id, ts.armies, ts.garrison]
		elif ts.armies + ts.garrison < 1:
			return "%s owned-empty by %s" % [terr_id, ts.owner]
	return ""


static func living_player_ids(world: Types.World) -> PackedStringArray:
	var ids: Array = []
	for pid in world.players.keys():
		var ps: Types.PlayerState = world.players[pid]
		if ps == null or not ps.alive:
			continue
		if str(pid) == "neutral" or str(pid).begins_with("__"):
			continue
		ids.append(str(pid))
	ids.sort()
	return PackedStringArray(ids)


static func holds_region(world: Types.World, map: Types.MapDef, player_id: String, region: String) -> bool:
	var members := region_members(map, region)
	if members.is_empty():
		return false
	for terr_id in members:
		var ts: Types.TerritoryState = world.get_territory(terr_id)
		if ts == null or ts.owner != player_id:
			return false
	return true


# ---------------------------------------------------------------- v1.7 land traits

static func has_trait(map: Types.MapDef, terr_id: String, name: String) -> bool:
	var t: Types.TerritoryDef = map.get_territory(terr_id)
	return t != null and t.has_trait(name)


static var _trait_memo := {}


static func trait_ids(map: Types.MapDef, name: String) -> PackedStringArray:
	## memoised per map object: supply_links asks for the ports on every step of a search
	var key := "%d|%s" % [map.get_instance_id(), name]
	if _trait_memo.has(key):
		return _trait_memo[key]
	if _trait_memo.size() > 256:
		_trait_memo.clear()
	var ids: Array = []
	for terr_id in map.territory_ids():
		if has_trait(map, str(terr_id), name):
			ids.append(str(terr_id))
	ids.sort()
	_trait_memo[key] = PackedStringArray(ids)
	return _trait_memo[key]


static func defender_line_bonus(map: Types.MapDef, terr_id: String) -> int:
	## A fortress's defenders fire a longer line. 0 everywhere else. It only bites once the
	## fort holds more than five: five men fire five either way. That is the rule's own
	## shape, and it reads true — a fortress is worth what you garrison it with.
	if map == null or not has_trait(map, terr_id, "fort"):
		return 0
	return maxi(0, map.fort_bonus)


static func crown_war(map: Types.MapDef) -> bool:
	## v2.7 (rules 24): a Capital war (engine/victory.gd). The crowns stay where they were founded, and
	## whoever holds a crown's land holds the crown: its walls, its treasury, its weight in the count.
	return map != null and map.capitals and map.rules >= 24 and map.victory == "capitals"


static func crown_of(world: Types.World, terr_id: String) -> String:
	## v2.7: the commander who founded a capital on this land ("" if nobody did)
	var pids: Array = world.players.keys()
	pids.sort()
	for pid in pids:
		if (world.players[pid] as Types.PlayerState).capital == terr_id and str(pid) != "neutral":
			return str(pid)
	return ""


static func crowns_held(world: Types.World, player_id: String) -> int:
	## v2.7: the crowns whose lands this commander holds, his own and any he has taken
	var n := 0
	for pid in world.players.keys():
		var c: String = (world.players[pid] as Types.PlayerState).capital
		var ts: Types.TerritoryState = world.get_territory(c) if c != "" and str(pid) != "neutral" else null
		if ts != null and ts.owner == player_id:
			n += 1
	return n


static func is_capital(world: Types.World, map: Types.MapDef, terr_id: String) -> bool:
	## v1.8: this land is its holder's capital
	if world == null or map == null or not map.capitals:
		return false
	if crown_war(map):
		## v2.7: a crown's land is a capital to whoever holds it
		var cs: Types.TerritoryState = world.get_territory(terr_id)
		return cs != null and cs.owner != Types.UNOCCUPIED and crown_of(world, terr_id) != ""
	var ts: Types.TerritoryState = world.get_territory(terr_id)
	if ts == null or not world.players.has(ts.owner):
		return false
	return (world.players[ts.owner] as Types.PlayerState).capital == terr_id


static func capital_of(world: Types.World, map: Types.MapDef, player_id: String) -> String:
	## the capital this commander still holds ("" if none, or it has fallen)
	if world == null or map == null or not map.capitals or not world.players.has(player_id):
		return ""
	var c: String = (world.players[player_id] as Types.PlayerState).capital
	var ts: Types.TerritoryState = world.get_territory(c) if c != "" else null
	return c if ts != null and ts.owner == player_id else ""


static func defender_bonus(world: Types.World, map: Types.MapDef, terr_id: String) -> int:
	## The longer firing line a land's defenders fire: a fortress's, and v1.8 a capital's.
	## One is the whole effect (a pip is five men), so a fortified capital fires no longer.
	var b: int = defender_line_bonus(map, terr_id)
	if is_capital(world, map, terr_id):
		b = maxi(b, 1)
	return b


static func column_cap(map: Types.MapDef, terr_id: String, round: int = 0) -> int:
	## Most men who may be sent in one attacking column into this land. 0 = no cap.
	## v2.8: in the round given, mud holds every border into its region to a pass's column
	if map == null:
		return 0
	var col: int = maxi(0, map.pass_cap) if has_trait(map, terr_id, "pass") else 0
	if round > 0:
		var mud: int = Weather.cap(map, round, "", terr_id)
		if mud > 0:
			col = mud if col <= 0 else mini(col, mud)
	return col


# ---------------------------------------------------------------- v1.7 supply

static func supply_links(world: Types.World, map: Types.MapDef, terr_id: String) -> PackedStringArray:
	## Neighbours for supply and for marching: the land borders, plus every other
	## friendly port if this land is a port (ships carry the baggage train).
	var ts: Types.TerritoryState = world.get_territory(terr_id)
	if ts == null or ts.owner == Types.UNOCCUPIED:
		return neighbors(map, terr_id)
	var ids: Array = Array(neighbors(map, terr_id))
	if has_trait(map, terr_id, "port"):
		for other in trait_ids(map, "port"):
			if str(other) == terr_id or ids.has(str(other)):
				continue
			var o: Types.TerritoryState = world.get_territory(str(other))
			if o != null and o.owner == ts.owner:
				ids.append(str(other))
	ids.sort()
	return PackedStringArray(ids)


static func supplied_ids(world: Types.World, map: Types.MapDef, player_id: String) -> Dictionary:
	## The lands of `player_id` that are in supply: the largest connected body of their
	## empire, where friendly ports count as joined by sea. Everything cut off from it is
	## out of supply. Ties are broken by the first land in sorted order, so a replay of the
	## same world always picks the same body.
	var owned := player_territory_ids(world, player_id)
	var out := {}
	if owned.is_empty():
		return out
	var seen := {}
	var best: Array = []
	## v1.8: with capitals, the road home runs to the capital while it stands
	var home: String = capital_of(world, map, player_id)
	if home != "":
		owned = PackedStringArray([home] + Array(owned))
	for start in owned:
		if seen.has(start):
			continue
		var comp: Array = []
		var q: Array = [start]
		seen[start] = true
		while not q.is_empty():
			var cur: String = q.pop_front()
			comp.append(cur)
			for n in supply_links(world, map, cur):
				if seen.has(n):
					continue
				var ts: Types.TerritoryState = world.get_territory(n)
				if ts == null or ts.owner != player_id:
					continue
				seen[n] = true
				q.append(n)
		if comp.size() > best.size() or (home != "" and str(start) == home):
			best = comp
			if home != "" and str(start) == home:
				break
	for t in best:
		out[str(t)] = true
	return out


static func in_supply(world: Types.World, map: Types.MapDef, terr_id: String) -> bool:
	## Always true when the map does not use supply.
	if map == null or not map.supply:
		return true
	var ts: Types.TerritoryState = world.get_territory(terr_id)
	if ts == null or ts.owner == Types.UNOCCUPIED or ts.owner == "neutral":
		return true
	return supplied_ids(world, map, ts.owner).has(terr_id)
