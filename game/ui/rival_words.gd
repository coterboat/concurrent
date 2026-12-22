## Who of the rivals has a word in the round's report (peeled out of game_screen.gd `_taunt` and the capital's fall,
## v2.10, the second session). A fresh player on the v2.10 build (cloud run 12-17, player C): "The fallen commander
## kept talking": Captain Oren, wiped out in round 1, said "Ready or not, here I come!" in round 2's report, and "Right.
## New capital. Nobody panic" as his capital fell with his last land. The taunt read the last round written to the
## log, which in a round paused for a battle's call is the round before (its sheets are logged when the round is
## whole); it reads the round's own sheets now, and only a commander still in the war marches or speaks. No Node.
extends RefCounted

const MapLib := preload("res://engine/map.gd")
const Types := preload("res://engine/types.gd")


static func sheets_now(session: Node) -> Array:
	## [{playerId, packets: [{to}]}] for the round being reported: the sheets being resolved while a battle waits for its
	## call, else the round just logged
	var out: Array = []
	if not (session.round_sheets as Array).is_empty():
		for sh in session.round_sheets:
			var s: Types.Sheet = sh
			out.append({"playerId": s.player_id, "packets": (s.packets as Array).map(func(p): return {"to": (p as Types.Packet).to_id})})
		return out
	if (session.rounds_log as Array).is_empty():
		return out
	return session.rounds_log[-1]


static func in_war(session: Node, pid: String) -> bool:
	## a commander with a land left as the round ends
	return session.world != null and not MapLib.player_territory_ids(session.world, pid).is_empty()


static func taunters(session: Node, pre: Types.World, may: Callable) -> Array:
	## the rivals still in the war marching on a human's land this round (`may`: pid -> bool, has a face and a taunt)
	var out: Array = []
	if pre == null:
		return out
	for d in sheets_now(session):
		var pid: String = str(d.get("playerId", ""))
		if session.is_human(pid) or not in_war(session, pid) or not bool(may.call(pid)):
			continue
		for pk in d.get("packets", []):
			var ts: Types.TerritoryState = pre.get_territory(str(pk.get("to", "")))
			if ts != null and session.is_human(ts.owner):
				out.append(pid)
				break
	return out
