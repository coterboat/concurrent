## Apply engine events onto a view-world for cinema. No Node. No RNG.
extends RefCounted

const Types := preload("res://engine/types.gd")
const Cards := preload("res://engine/cards.gd")
const Combat := preload("res://engine/combat.gd")


static func apply(world: Types.World, event: Dictionary) -> void:
	var kind: String = str(event.get("kind", ""))
	match kind:
		Types.EVENT_VACATED:
			var from_id: String = str(event.get("from", ""))
			var left: int = int(event.get("originRemaining", 0))
			var ts: Types.TerritoryState = world.get_territory(from_id)
			if ts == null:
				return
			if int(event.get("dugIn", 0)) > 0:
				ts.garrison = maxi(ts.garrison, 1) ## v1.5: the man who stayed behind dug in
			if left < 1:
				if ts.garrison < 1:
					world.set_hex(from_id, Types.UNOCCUPIED, 0)
				else:
					ts.armies = 0
			else:
				ts.armies = left
		Types.EVENT_PLACED:
			var terr_id: String = str(event.get("terrId", ""))
			var ts: Types.TerritoryState = world.get_territory(terr_id)
			if ts != null:
				ts.armies = int(event.get("armies", ts.armies))
				ts.garrison = int(event.get("garrison", ts.garrison))
		Types.EVENT_REGROUP_APPLIED:
			var from_ts: Types.TerritoryState = world.get_territory(str(event.get("from", "")))
			var to_ts: Types.TerritoryState = world.get_territory(str(event.get("to", "")))
			if from_ts != null:
				from_ts.armies = int(event.get("fromRemaining", from_ts.armies))
				## A dug-in garrison still holds the land after every mobile soldier walks.
				if from_ts.armies < 1 and from_ts.garrison < 1:
					world.set_hex(str(event.get("from", "")), Types.UNOCCUPIED, 0)
			if to_ts != null:
				to_ts.armies = int(event.get("toArmies", to_ts.armies))
		Types.EVENT_OCCUPIED:
			world.set_hex(str(event.get("terrId", "")), str(event.get("playerId", "")), int(event.get("armies", 1)))
		Types.EVENT_BECAME_UNOCCUPIED:
			world.set_hex(str(event.get("terrId", "")), Types.UNOCCUPIED, 0)
		Types.EVENT_INVASION:
			## reserves marched out of their home lands
			for r in event.get("reserves", []):
				var os: Types.TerritoryState = world.get_territory(str(r.get("from", "")))
				if os != null:
					os.armies = int(r.get("left", os.armies))
			## v1.8: a favour spent is gone from the hand
			for c in event.get("calls", []):
				if str(c.get("call", "")) == Combat.CALL_FORTUNE:
					var fp: Types.PlayerState = world.players.get(str(c.get("by", "")), null)
					if fp != null:
						fp.fortune = maxi(0, fp.fortune - 1)
			if bool(event.get("pending", false)):
				return
			if bool(event.get("fellBack", false)):
				var rt: Types.TerritoryState = world.get_territory(str(event.get("refuge", "")))
				if rt != null:
					rt.armies = int(event.get("refugeArmies", rt.armies))
			if not bool(event.get("attackerWon", false)):
				var ts: Types.TerritoryState = world.get_territory(str(event.get("to", "")))
				if ts != null:
					## Same split as resolve: the field army falls first, the dug-in men last.
					var remnant: int = int(event.get("winnerRemaining", ts.held()))
					if remnant >= ts.garrison:
						ts.armies = remnant - ts.garrison
					else:
						ts.garrison = maxi(0, remnant)
						ts.armies = 0
		Types.EVENT_MELEE:
			for f in event.get("fronts", []):
				for r in f.get("reserves", []):
					var os: Types.TerritoryState = world.get_territory(str(r.get("from", "")))
					if os != null:
						os.armies = int(r.get("left", os.armies))
			## v1.10: favours spent in a melee, by an attacker on any front or by the defender
			var mcalls: Array = (event.get("defCalls", []) as Array).duplicate()
			for f in event.get("fronts", []):
				mcalls.append_array(f.get("calls", []))
			for c in mcalls:
				if str(c.get("call", "")) == Combat.CALL_FORTUNE:
					var mp: Types.PlayerState = world.players.get(str(c.get("by", "")), null)
					if mp != null:
						mp.fortune = maxi(0, mp.fortune - 1)
			if bool(event.get("pending", false)):
				return
			for f in event.get("fronts", []):
				if bool(f.get("fellBack", false)):
					var rt: Types.TerritoryState = world.get_territory(str(f.get("refuge", "")))
					if rt != null:
						rt.armies = int(f.get("refugeArmies", rt.armies))
			var mt: Types.TerritoryState = world.get_territory(str(event.get("to", "")))
			if mt == null:
				return
			var left: int = int(event.get("defenderLeft", 0))
			if left > 0:
				if left >= mt.garrison:
					mt.armies = left - mt.garrison
				else:
					mt.garrison = left
					mt.armies = 0
			else:
				world.set_hex(str(event.get("to", "")), Types.UNOCCUPIED, 0)
		Types.EVENT_MANEUVERED:
			var fa: Types.TerritoryState = world.get_territory(str(event.get("from", "")))
			var ta: Types.TerritoryState = world.get_territory(str(event.get("to", "")))
			if fa != null:
				fa.armies = int(event.get("fromArmies", fa.armies))
			if ta != null:
				ta.armies = int(event.get("toArmies", ta.armies))
		Types.EVENT_SPOILS:
			var dest: String = str(event.get("to", ""))
			var winner_id: String = str(event.get("winnerId", ""))
			var rem: int = int(event.get("winnerRemaining", 1))
			var ts: Types.TerritoryState = world.get_territory(dest)
			if ts == null:
				return
			if ts.owner == winner_id:
				ts.armies = rem
			else:
				world.set_hex(dest, winner_id, rem)
		Types.EVENT_SURGE:
			var ts: Types.TerritoryState = world.get_territory(str(event.get("from", "")))
			if ts != null:
				ts.armies = int(event.get("originRemaining", 1))
			if bool(event.get("joins", false)):
				## v1.10: a second wave marching into a land the first already took
				var tt: Types.TerritoryState = world.get_territory(str(event.get("to", "")))
				if tt != null:
					tt.armies = int(event.get("arrived", tt.armies))
		Types.EVENT_PLAYER_ELIMINATED:
			var ps: Types.PlayerState = world.players.get(str(event.get("playerId", "")), null)
			if ps != null:
				ps.alive = false
				if not event.has("crown"): ## v2.7: in a Capital war the crown stays where it was founded
					ps.capital = "" ## v1.12: no lands, no seat of government (the engine clears it silently)
		## v1.6: hands follow the report too, so the card counts along the top are always true
		Types.EVENT_SET_CASHED:
			var pc: Types.PlayerState = world.players.get(str(event.get("playerId", "")), null)
			if pc != null:
				pc.cards = Cards.without(pc.cards, PackedStringArray(event.get("cards", [])))
		Types.EVENT_CARD_DRAWN:
			var pd: Types.PlayerState = world.players.get(str(event.get("playerId", "")), null)
			if pd != null:
				pd.cards.append(str(event.get("card", "")))
		Types.EVENT_FORTUNE:
			var pf2: Types.PlayerState = world.players.get(str(event.get("playerId", "")), null)
			if pf2 != null:
				pf2.fortune = int(event.get("fortune", pf2.fortune))
		Types.EVENT_CAPITAL_FOUNDED:
			## v1.8: the crown moves when the report reaches it
			var pc: Types.PlayerState = world.players.get(str(event.get("playerId", "")), null)
			if pc != null:
				pc.capital = str(event.get("terrId", ""))
				pc.capital_free = str(event.get("why", "")) == "fallen"
		Types.EVENT_CARDS_CAPTURED:
			var pf: Types.PlayerState = world.players.get(str(event.get("from", "")), null)
			var pt: Types.PlayerState = world.players.get(str(event.get("to", "")), null)
			## exactly the cards named: all of them for a war chest, half for a plundered capital
			for c in event.get("cards", []):
				if pf != null:
					var at: int = Array(pf.cards).find(str(c))
					if at >= 0:
						pf.cards.remove_at(at)
				if pt != null:
					pt.cards.append(str(c))
		Types.EVENT_CLAIMED, Types.EVENT_CLAIM_BROKEN:
			## v2.7 a Capital war: a claim to the crowns made, or broken
			var pk: Types.PlayerState = world.players.get(str(event.get("playerId", "")), null)
			if pk != null:
				pk.claim = int(event.get("round", 1)) if str(event.get("kind", "")) == Types.EVENT_CLAIMED else 0
		Types.EVENT_ORDER_CHANGED:
			## v2.7 Secret orders: a rival broken, or the order beneath it unsealed
			var po: Types.PlayerState = world.players.get(str(event.get("playerId", "")), null)
			if po != null:
				po.order = (event.get("order", {}) as Dictionary).duplicate(true)
		Types.EVENT_ENTRENCHED:
			var ts: Types.TerritoryState = world.get_territory(str(event.get("terrId", "")))
			if ts != null:
				ts.garrison = int(event.get("garrison", ts.garrison))
				ts.armies -= int(event.get("converted", 0)) ## v1.5: its first soldier dug in
		_:
			pass


static func apply_through(pre: Types.World, events: Array, last_index: int) -> Types.World:
	var w: Types.World = pre.clone()
	if last_index < 0:
		return w
	for i in range(0, mini(last_index + 1, events.size())):
		apply(w, events[i])
	return w


static func involved_hexes(event: Dictionary) -> PackedStringArray:
	var out := PackedStringArray()
	for key in ["from", "to", "terrId", "hexA", "hexB"]:
		var v: Variant = event.get(key, "")
		if str(v) != "":
			out.append(str(v))
	return out


static func caption(event: Dictionary) -> String:
	var kind: String = str(event.get("kind", ""))
	match kind:
		Types.EVENT_WEATHER:
			## v2.8: the round's weather (it changes nothing on the board)
			var bits: Array = []
			for w in event.get("weather", []):
				bits.append(str(w.get("line", "%s in %s" % [str(w.get("kind", "")).capitalize(), str(w.get("region", "")).capitalize()])))
			return "Round %s: %s." % [event.get("round"), ", ".join(bits) if not bits.is_empty() else "clear skies"]
		Types.EVENT_VACATED:
			return "%s leaves %s with %s — %s walk toward %s." % [event.get("playerId"), event.get("from"), event.get("originRemaining"), event.get("strength"), event.get("to")]
		Types.EVENT_PLACED:
			return "%s places %s on %s." % [event.get("playerId"), event.get("added"), event.get("terrId")]
		Types.EVENT_REGROUP_APPLIED:
			return "%s regroups %s from %s to %s." % [event.get("playerId"), event.get("strength"), event.get("from"), event.get("to")]
		Types.EVENT_CLASH:
			return "Clash on the %s–%s border. %s %s vs %s %s. Dice %s–%s. %s keeps %s." % [event.get("hexA"), event.get("hexB"), event.get("playerA"), event.get("sizeA"), event.get("playerB"), event.get("sizeB"), event.get("dieA"), event.get("dieB"), event.get("winnerId"), event.get("winnerRemaining")]
		Types.EVENT_INVASION:
			var word: String = Combat.odds_word(int(event.get("attackerSize", 1)), int(event.get("defenderSize", 1)))
			var result: String = "takes it" if event.get("attackerWon") else "the garrison holds"
			return "Military advisor: %s %s vs %s %s at %s — %s. Dice %s–%s. %s." % [event.get("attackerId"), event.get("attackerSize"), event.get("defenderId"), event.get("defenderSize"), event.get("to"), word, event.get("attackerDie"), event.get("defenderDie"), result]
		Types.EVENT_SPOILS:
			return "Spoils at %s. %s keeps %s." % [event.get("to"), event.get("winnerId"), event.get("winnerRemaining")]
		Types.EVENT_SURGE:
			return "%s surges from %s into %s with %s." % [event.get("playerId"), event.get("from"), event.get("to"), event.get("strength")]
		Types.EVENT_OCCUPIED:
			return "%s occupies %s with %s." % [event.get("playerId"), event.get("terrId"), event.get("armies")]
		Types.EVENT_BECAME_UNOCCUPIED:
			return "%s is empty." % event.get("terrId")
		Types.EVENT_PLAYER_ELIMINATED:
			return "%s is eliminated." % event.get("playerId")
		Types.EVENT_SCORE:
			return "Score %s. Leader %s." % [event.get("scores"), event.get("leader")]
		Types.EVENT_ENTRENCHED:
			return "%s digs in (%s / %s)." % [event.get("terrId"), event.get("garrison"), event.get("cap")]
		Types.EVENT_ROUND_ENDED:
			var w: String = str(event.get("winner", ""))
			if w != "":
				return "Round %s ends. Winner: %s%s." % [event.get("round"), w, " (early)" if event.get("early") else ""]
			return "Round %s ends." % event.get("round")
		_:
			return kind


static func recap(events: Array, map = null) -> PackedStringArray:
	## F3 board: who got walked, who took what, score. Not a second cinema.
	var lines := PackedStringArray()
	var vacated := {} ## hex -> player who left
	var taken := {}
	for event in events:
		var kind: String = str(event.get("kind", ""))
		match kind:
			Types.EVENT_VACATED:
				vacated[str(event.get("from", ""))] = str(event.get("playerId", ""))
			Types.EVENT_BECAME_UNOCCUPIED:
				var hex: String = str(event.get("terrId", ""))
				var prev: String = str(event.get("previousOwner", ""))
				if vacated.has(hex):
					lines.append("%s is empty — %s marched off." % [_hex(map, hex), prev if prev != "" else vacated[hex]])
			Types.EVENT_OCCUPIED:
				var hex2: String = str(event.get("terrId", ""))
				var who: String = str(event.get("playerId", ""))
				taken[hex2] = true
				if vacated.has(hex2) and str(vacated[hex2]) != who:
					lines.append("Walk-in: %s takes %s (vacated by %s)." % [who, _hex(map, hex2), vacated[hex2]])
				else:
					lines.append("%s takes %s with %s." % [who, _hex(map, hex2), event.get("armies", 1)])
			Types.EVENT_CLASH:
				lines.append("Clash %s–%s: %s keeps %s." % [_hex(map, str(event.get("hexA", ""))), _hex(map, str(event.get("hexB", ""))), event.get("winnerId"), event.get("winnerRemaining")])
			Types.EVENT_INVASION:
				if bool(event.get("attackerWon", false)):
					var dest: String = str(event.get("to", ""))
					if not taken.has(dest):
						lines.append("%s captures %s." % [event.get("attackerId"), _hex(map, dest)])
				elif bool(event.get("fellBack", false)):
					lines.append("%s falls back from %s with %s." % [event.get("attackerId"), _hex(map, str(event.get("to", ""))), event.get("attackerLeft")])
				else:
					lines.append("%s holds %s." % [event.get("defenderId"), _hex(map, str(event.get("to", "")))])
			Types.EVENT_MELEE:
				var who: Array = []
				for f in event.get("fronts", []):
					who.append(str(f.get("attackerId", "")))
				if int(event.get("defenderLeft", 0)) > 0:
					lines.append("Melee at %s: %s holds against %s." % [_hex(map, str(event.get("to", ""))), event.get("defenderId"), " and ".join(who)])
				else:
					lines.append("Melee at %s: %s's defenders are overrun." % [_hex(map, str(event.get("to", ""))), event.get("defenderId")])
			Types.EVENT_SCRAMBLE:
				var who2: Array = []
				for f in event.get("fronts", []):
					who2.append(str(f.get("playerId", "")))
				lines.append("Scramble for %s between %s: %s is left standing with %s." % [_hex(map, str(event.get("to", ""))), ", ".join(who2), event.get("winnerId"), event.get("winnerLeft")])
			Types.EVENT_PLAYER_ELIMINATED:
				lines.append("%s is out." % event.get("playerId"))
			Types.EVENT_SCORE:
				lines.append("Score %s. Leader %s." % [_scores(event.get("scores", {})), event.get("leader")])
			Types.EVENT_ROUND_ENDED:
				var w: String = str(event.get("winner", ""))
				if w != "":
					lines.append("That's the game. %s wins%s." % [w, " early" if event.get("early") else ""])
				else:
					lines.append("Round %s is on the board." % event.get("round"))
	var dug := 0
	for event in events:
		if str(event.get("kind", "")) == Types.EVENT_ENTRENCHED:
			dug += 1
	if dug > 0:
		lines.append("%s held hexes dig in." % dug)
	if lines.is_empty():
		lines.append("Nothing moved.")
	return lines


static func _hex(map, terr_id: String) -> String:
	if map == null or terr_id == "":
		return terr_id
	var t = map.get_territory(terr_id)
	return t.display_name if t else terr_id


static func _scores(raw: Variant) -> String:
	if typeof(raw) != TYPE_DICTIONARY:
		return str(raw)
	var keys: Array = raw.keys()
	keys.sort()
	var bits: Array = []
	for k in keys:
		bits.append("%s %s" % [k, raw[k]])
	return ", ".join(bits)
