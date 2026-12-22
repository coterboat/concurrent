## v2.10 two beats the round's report on the map did not have (a fresh Standard-war player, cloud run 12-17):
##   the herald   "The war's biggest battle (Gate, 17 v 16) got no build-up": before a great battle, or one with
##                a capital at stake, the report holds a beat on the two lands, says the men on each side and the
##                odds, and a drum rolls. A great battle is one with GREAT_MEN in it and GREAT_SIDE on its smaller
##                side: a rule of the fight itself, so a report that grows as the calls are made (session.extended)
##                keeps every beat it has already shown.
##   the lead     "Lead changes are buried: 'Governor Quill takes the lead.' is line 9 of 13 in the report.
##                Nothing on the map": when the round's count puts a new sole leader on top, the report closes on
##                it, after the dust settles (and before a claim to the war, which outranks it).
## Words and beats only, from the events and the scores the session already keeps. Nothing here changes a war.
extends RefCounted

const Style := preload("res://game/core/style.gd")
const Types := preload("res://engine/types.gd")
const Combat := preload("res://engine/combat.gd")
const MapLib := preload("res://engine/map.gd")
const Moments := preload("res://game/ui/moments.gd")
const OddsSaid := preload("res://game/ui/odds_said.gd")

const GREAT_MEN := 24 ## men in the fight, both sides, reserves not counted (they are not yet called)
const GREAT_SIDE := 8 ## ...and on its smaller side: 20 against 4 is a mop-up
const CAPITAL_GUARD := 3 ## a capital at stake is heralded when at least this many stand in it
const HERALD_HOLD := 2.0
const LEAD_HOLD := 2.2


static func great(a: int, d: int) -> bool:
	return a + d >= GREAT_MEN and mini(a, d) >= GREAT_SIDE


static func capital_at_stake(pre: Types.World, land: String, defender: String, d: int) -> bool:
	if pre == null or d < CAPITAL_GUARD or not pre.players.has(defender):
		return false
	return str((pre.players[defender] as Types.PlayerState).capital) == land


static func herald(session: Node, e: Dictionary, pre: Types.World, upto: int) -> Dictionary:
	## the beat before an assault worth holding for ({} for any other fight)
	if str(e.get("kind", "")) != Types.EVENT_INVASION:
		return {}
	var a: int = int(e.get("attackerSize", 0))
	var d: int = int(e.get("defenderSize", 0))
	var att: String = str(e.get("attackerId", ""))
	var def: String = str(e.get("defenderId", ""))
	var to: String = str(e.get("to", ""))
	var crown: bool = capital_at_stake(pre, to, def, d)
	if not great(a, d) and not crown:
		return {}
	var land: String = str(session.hex_name(to))
	var p: float = Combat.capture_rate(a, d, session.map.battle, MapLib.defender_bonus(pre, session.map, to) if pre != null else 0)
	var caption: String = ("%s capital is at stake" % Style.owns(str(session.name_of(def)), true)) if crown else ("A great battle at %s" % land)
	var sub: String = "%d of %s men against %d of %s%s. %s: %d%% to take it." % [a, Style.owns(str(session.name_of(att))), d, _theirs(session, def), (" at %s" % land) if crown else "", OddsSaid.word(p).capitalize(), OddsSaid.pct(p)]
	return {"upto": upto, "caption": caption, "sub": sub, "sound": "herald", "delay": HERALD_HOLD, "emblem": "herald", "focus": [str(e.get("from", "")), to], "herald": to, "herald_capital": crown}


static func _theirs(session: Node, pid: String) -> String:
	if not session.seat(pid).has("name"):
		return "the garrison's"
	var nm: String = str(session.name_of(pid))
	return "yours" if nm.strip_edges().to_lower() == "you" else nm + "'s"


static func lead_beat(session: Node, round_n: int, upto: int) -> Dictionary:
	## the round's count put a new sole leader on top ({} when it didn't, when the war is over, or when the
	## round's count is not yet made: a report still waiting on a battle's call)
	var hist: Array = session.history
	if hist.size() < 2 or str(session.winner) != "" or int(hist[-1].get("round", -1)) != round_n:
		return {}
	var lc: Dictionary = Moments.lead_change(hist)
	if lc.is_empty():
		return {}
	var to: String = str(lc["to"])
	var from: String = str(lc.get("from", ""))
	var sc: Dictionary = hist[-1].get("score", {})
	var best := 0
	var second := "" ## v2.11 (B-031: "Grand Marshal Varek led until now. 12 points to 7.", and the 7 was Oren's): whose
	for pid in sc.keys():
		if str(pid) != to and (int(sc[pid]) > best or (int(sc[pid]) == best and str(pid) == from)):
			best = int(sc[pid])
			second = str(pid)
	var sub: String = "%d points to %d." % [int(sc.get(to, 0)), best]
	if from != "":
		if second != "" and second != from:
			sub = "%d points to %s %d." % [int(sc.get(to, 0)), Style.owns(str(session.name_of(second))), best]
		sub = "%s led until now. %s" % [Style.who(str(session.name_of(from)), true), sub]
	if Moments.comeback(hist, 0 if session.conquest() else session.rounds_total()) == to:
		sub += " Last at the halfway mark, first now."
	## v2.10 (the second session, player D: "Governor Quill takes the lead, 5 points to 2" in a Capital war, where nothing
	## told them they led on crowns): in a war won by a claim, the lead is on points, and the banner says what comes first
	var on_points: String = load("res://game/ui/turn_beats.gd").points_said(session)
	if on_points != "":
		sub += " " + on_points
	return {"upto": upto, "caption": ("%s the lead on points" % Style.says(load("res://game/ui/turn_beats.gd").short(session, to), "takes")) if on_points != "" else ("%s the lead" % Style.says(str(session.name_of(to)), "takes")), "sub": sub, "sound": "lead_won" if session.is_human(to) else "lead_lost", "emblem": "lead", "delay": LEAD_HOLD, "lead": to, "lead_from": from, "focus": []}
