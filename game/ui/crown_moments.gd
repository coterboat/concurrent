## v2.10 the crown and the claim, as moments. A fresh Capital-war player (cloud run 12-17): "The capital fell and
## the game moved on to a hamlet": the battle ended "YOU TAKE HIGHFORD / Decided." with no word that it was a
## crown, and "The claim was a ledger line": "You claim the war with 2 of the 2 crowns!" sat in the round's
## report among the garrison counts, with no beat of its own. Here are the words and the beats for both:
##   - the battlefield's verdict names the capital it took, and shouts it (battle_theater.gd);
##   - the round's report on the map gives a claim made, and a claim broken, a beat each: the crowns in sight,
##     a held drumroll, the claim across the land (cinema.gd `_build_beats`);
##   - the ending lists the war's winner first, whatever the points say (game_over.gd): a war won by a claim
##     ranked "1. Captain Oren, 2. You" under "VICTORY FOR YOU!".
## Words and beats only, read from the events and the world the report already has. Nothing here changes a war.
extends RefCounted

const Style := preload("res://game/core/style.gd")
const Types := preload("res://engine/types.gd")
const Victory := preload("res://engine/victory.gd")

const CLAIM_HOLD := 3.4 ## seconds a claim's beat stands in the report (a capital's fall has 2.6)


static func capital_of(world: Types.World, land: String) -> String:
	## whose capital stands on `land` ("" when none): in a Capital war the crown stays where it was founded,
	## so this is its founder even after it has changed hands
	if world == null or land == "":
		return ""
	var ids: Array = world.players.keys()
	ids.sort()
	for pid in ids:
		if str((world.players[pid] as Types.PlayerState).capital) == land:
			return str(pid)
	return ""


static func passed_on(home: String, held: String, winner: String) -> bool:
	## v2.11 (round nine: Hask took Quill's crown in round 2, the player took it from Hask in round 5, and the report announced
	## "Governor Quill's capital falls!", Quill cursing his luck): a crown its founder had already lost, taken from another
	return held != "" and held != Types.UNOCCUPIED and held != home and held != winner and home != winner


static func verdict(session: Node, winner: String, land: String, home: String, held: String = "") -> String:
	## the battlefield's verdict when the land taken is a capital: "You take Highford, Captain Oren's capital"
	## (a crown taken back: "You take back Highford, your own capital")
	var who: String = str(session.name_of(winner))
	var place: String = str(session.hex_name(land))
	if home == winner:
		return "%s back %s, %s own capital" % [Style.says(who, "takes"), place, "your" if who.strip_edges().to_lower() == "you" else "their"]
	if passed_on(home, held, winner):
		return "%s %s, once %s capital" % [Style.says(who, "takes"), place, Style.owns(str(session.name_of(home)))]
	return "%s %s, %s capital" % [Style.says(who, "takes"), place, Style.owns(str(session.name_of(home)))]


static func shout(session: Node, home: String, winner: String) -> String:
	if home == winner:
		return "THE CAPITAL RETAKEN!"
	return "A CROWN TAKEN!" if Victory.capital_war(session.map) else "THE CAPITAL FALLS!"


static func crowns_of(world: Types.World, pid: String) -> Array:
	## the capitals a commander holds, his own first: where a claim's beat looks
	var out: Array = []
	if world == null:
		return out
	var ids: Array = world.players.keys()
	ids.sort()
	for other in ids:
		var cap: String = str((world.players[other] as Types.PlayerState).capital)
		var t: Types.TerritoryState = world.get_territory(cap) if cap != "" else null
		if t != null and str(t.owner) == pid:
			if str(other) == pid:
				out.push_front(cap)
			else:
				out.append(cap)
	return out


static func claim_beat(session: Node, e: Dictionary, world: Types.World, upto: int, order_said: String = "") -> Dictionary:
	## a claim to the war, made as the round ended: the report's beat for it
	var pid: String = str(e.get("playerId", ""))
	var nm: String = str(session.name_of(pid))
	var ours: bool = session.is_human(pid)
	var sub := ""
	var focus: Array = []
	if str(e.get("how", "")) == "orders":
		sub = "%s sealed orders are done%s. " % [Style.owns(nm, true), (": " + order_said) if order_said != "" else ""]
		sub += "Hold on through the next round and the war is won." if ours else "Break them next round, or the war is over."
	else:
		focus = crowns_of(world, pid)
		var all := 0
		for other in world.players.keys():
			if str((world.players[other] as Types.PlayerState).capital) != "":
				all += 1
		var held: String = ("%d of the %d crowns" % [int(e.get("held", focus.size())), all]) if all > 0 else Style.plural(int(e.get("held", 0)), "crown")
		sub = "%s %s. " % [Style.says(nm, "holds"), held]
		sub += "Hold them through the next round and the war is won." if ours else "Take one back next round, or the war is over."
	var b := {"upto": upto, "caption": "%s the war!" % Style.says(nm, "claims"), "sub": sub, "sound": "claim_drums", "emblem": "claim", "delay": CLAIM_HOLD,
		"claim": pid, "claim_how": str(e.get("how", "")), "focus": focus}
	if not focus.is_empty():
		b["flash"] = str(focus[-1])
		b["flash_text"] = "THE CLAIM"
	return b


static func broken_beat(session: Node, e: Dictionary, by: String, upto: int) -> Dictionary:
	## ...and a claim broken
	var pid: String = str(e.get("playerId", ""))
	var nm: String = str(session.name_of(pid))
	var sub: String = "The war goes on."
	if by != "" and by != pid:
		sub = "%s broke it. The war goes on." % Style.who(str(session.name_of(by)), true)
	return {"upto": upto, "caption": "%s claim is broken!" % Style.owns(nm, true), "sub": sub, "sound": "eliminated" if session.is_human(pid) else "hurrah", "delay": 2.8,
		"claim_broken": pid, "claim_by": by, "focus": []}


static func winner_first(rows: Array, winner: String) -> Array:
	## the ending's standings with the war's winner at their head: a war is won by a claim or on the regions
	## as well as on points, and the table under "Victory for you!" is headed by whoever won it
	var out: Array = []
	for r in rows:
		if str(r.get("id", "")) == winner:
			out.append(r)
	for r in rows:
		if str(r.get("id", "")) != winner:
			out.append(r)
	return out


static func fall_caption(session: Node, founder: String, by: String, land_name: String = "", held: String = "") -> String:
	## v2.10 (the second session, player D: retaking their own capital in a Capital war, the report's banner read "YOUR
	## CAPITAL FALLS!"): a Capital war's crown is named for its founder, so a crown taken back by its founder is told so
	if founder == by:
		return "%s %s back!" % [Style.says(str(session.name_of(by)), "takes"), land_name if land_name != "" else "the capital"]
	if passed_on(founder, held, by):
		return "%s falls to %s!" % [land_name if land_name != "" else "The crown", Style.who(str(session.name_of(by)))]
	return "%s capital falls!" % Style.owns(str(session.name_of(founder)), true)


static func took_line(session: Node, founder: String, by: String, land_name: String, held: String = "") -> String:
	## the round's summary line: "You took Docks back: your crown is home." (it read "You took your capital, Docks.", and
	## "Captain Oren took Captain Oren's capital, Harbor.")
	if founder == by:
		var who: String = str(session.name_of(by))
		return "%s %s back: %s crown is home." % [Style.says(who, "took"), land_name, "your" if who.strip_edges().to_lower() == "you" else "the"]
	if passed_on(founder, held, by):
		return "%s took %s from %s: %s crown, changing hands again." % [str(session.name_of(by)), land_name, Style.who(str(session.name_of(held))), Style.owns(str(session.name_of(founder)))]
	return "%s took %s capital, %s." % [str(session.name_of(by)), Style.owns(str(session.name_of(founder))), land_name]
