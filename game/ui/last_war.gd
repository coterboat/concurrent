## v2.10 (the second session, the moments lane): the pause between wars. The first session's player: "After the ending
## the title shows only a badge." The title now remembers the last war, in a line over its credit: "Last war · Victory on
## the Marches over Captain Oren, in 8 rounds." Words only from the career's own log (game/core/career.gd `war_ended`
## keeps an entry a war: its map, rounds, winner, the player's place, the rivals); nothing is written here. A career
## with no war seen through says nothing. The line is the title's: `TitleScreen._last_war` places it.
extends RefCounted

const ORD := ["", "1st", "2nd", "3rd", "4th", "5th", "6th"]


static func said(entry: Dictionary) -> String:
	## "" when there is nothing to say
	if entry.is_empty() or str(entry.get("map_name", "")) == "":
		return ""
	var where: String = str(entry["map_name"])
	where = "the " + where.substr(4) if where.begins_with("The ") else where
	var rounds: int = int(entry.get("rounds", 0))
	var in_rounds: String = (", in %d round%s" % [rounds, "" if rounds == 1 else "s"]) if rounds > 0 else ""
	var winner: String = str(entry.get("winner", ""))
	if bool(entry.get("table", false)):
		return "Last war · %s won %s%s." % [winner, where, in_rounds] if winner != "" else "Last war · %s." % where.capitalize()
	if bool(entry.get("won", false)):
		var over: Array = (entry.get("rivals", []) as Array).map(func(r): return str((r as Dictionary).get("name", "")))
		over = over.filter(func(n): return n != "")
		var whom: String = ""
		if over.size() == 1:
			whom = " over %s" % over[0]
		elif over.size() == 2:
			whom = " over %s and %s" % over
		return "Last war · Victory on %s%s%s." % [where, whom, in_rounds]
	var place: int = int(entry.get("place", 0))
	var of: int = int(entry.get("of", 0))
	var placed: String = (" You came %s of %d." % [ORD[place], of]) if place > 1 and place < ORD.size() and of > 1 else ""
	if winner == "":
		return "Last war · %s, unfinished.%s" % [where.capitalize(), placed]
	return "Last war · %s took %s%s.%s" % [winner, where, in_rounds, placed]


static func of_career(c: Dictionary) -> String:
	var log: Array = c.get("log", []) if typeof(c.get("log")) == TYPE_ARRAY else []
	return said(log[-1] as Dictionary) if not log.is_empty() and typeof(log[-1]) == TYPE_DICTIONARY else ""
