## v2.8.6 (round 6, L1: a player eight postings into the Marshal's Road couldn't see, in the war, which posting it
## was or what its medals asked; the top-left plate said only "THE RING / Round 7 of 10"). The words the war's
## round plate (game_screen.gd `_build_plate`) adds in a posting war, and what its Rules open with:
##   head   "POSTING II · THE OPEN DOOR", over the map's name
##   task   "Take the lands they march out of · point here for the medals", under the phase
##   tip    the three medals, each condition with where it stands this round (Tour.standing_words: every yes or no
##          is the ending's own evaluator, Tour._holds)
## Display only; nothing here is said in a war that isn't a posting.
extends RefCounted

const Tour := preload("res://game/tour/tour.gd")

const LOOK := "point here for the medals, click for the Rules"


static func posting(session: Node) -> Dictionary:
	if session == null:
		return {}
	return Tour.posting(Tour.posting_of(session.config))


static func head(session: Node) -> String:
	var p: Dictionary = posting(session)
	return "" if p.is_empty() else ("POSTING %s · %s" % [Tour.number_of(str(p["id"])), str(p["name"]).to_upper()])


static func task(session: Node) -> String:
	var p: Dictionary = posting(session)
	return "" if p.is_empty() else ("%s  ·  %s" % [str(p.get("task", "")), LOOK])


static func tip(session: Node) -> String:
	return Tour.standing_words(session) if not posting(session).is_empty() else ""


static func brief(session: Node) -> String:
	## what the Rules open with in a posting war (Tour.standing_brief: the tip's words in two or three lines)
	return Tour.standing_brief(session) if not posting(session).is_empty() else ""
