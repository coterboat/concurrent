## v2.9.2: what the seal's two stops say and find, peeled from seal_warning.gd and seal_recruits.gd, which show
## them (and name the Audio and Settings autoloads): a test may preload this and not them. The full runner failed
## to compile since v2.9.1 because test_v29c preloaded the stops themselves (CLAUDE.md: "A test must not preload a
## script that names an autoload")
extends RefCounted

const Session := preload("res://game/core/session.gd")
const BoardFacts := preload("res://game/core/board_facts.gd")


static func found(s: Node) -> Array:
	## the lands the sheet being written leaves for the taking, worst first (BoardFacts.walk_ins)
	if s == null or s.world == null or s.phase != Session.Phase.PLANNING:
		return []
	return BoardFacts.walk_ins(s.projected_world(), s.map, s.planner, s.sheet())


const OPEN := "walkin_open" ## v2.10: on the session: {round, commander: [lands his sealed sheet left open]}


static func remember(s: Node, open: Array) -> void:
	## v2.10 (the second session): the lands this commander's sheet left open as it went to the seal, kept on the
	## session (never saved: a war picked up again has none) for the report's end, which says when nobody came
	## (game/ui/turn_beats.gd `gamble_beats`). The last stop before the seal is the sheet sealed
	if s == null or s.world == null:
		return
	var kept: Dictionary = s.get_meta(OPEN, {})
	if int(kept.get("round", -1)) != int(s.world.round):
		kept = {"round": int(s.world.round)}
	kept[str(s.planner)] = open.map(func(o): return str(o["land"]))
	s.set_meta(OPEN, kept)


static func to_say(s: Node, open: Array, said: Dictionary) -> Array:
	## the open lands the seal stops for: those not yet named this turn (`said`, the game screen's SAID, is reset
	## here for a new turn). v2.9.1 (round 9, A: the advisor's round-4 plan emptied Cairn, the seal let it through,
	## and Quill walked in): the stop judges the sheet, whoever wrote it. It used to stand aside for the advisor's
	## own columns
	if open.is_empty():
		return []
	var turn: String = "%d|%s" % [s.world.round, s.planner]
	if str(said.get("turn", "")) != turn:
		said.clear()
		said["turn"] = turn
		said["lands"] = {}
	return open.filter(func(o): return not (said["lands"] as Dictionary).has(o["land"]))


static func going_home(s: Node) -> Dictionary:
	## {home, trade, fit_of_trade, last}: the recruits a traded set sends home at the seal ({} when none would)
	if s == null or s.world == null or s.phase != Session.Phase.PLANNING or s.sheet().cash_set.is_empty():
		return {}
	var home: int = s.no_room()
	if home <= 0:
		return {}
	var trade: int = s.set_value_now()
	return {"home": home, "trade": trade, "fit_of_trade": maxi(0, trade - home), "last": s.is_last_round()}


static func words(s: Node, g: Dictionary) -> String:
	var out := "You trade a card set for %d recruits, and %d of them have no room on your lands: %s home when you seal. A land holds 1 recruit, plus 1 for each land of yours beside it." % [
		int(g["trade"]), int(g["home"]), "it goes" if int(g["home"]) == 1 else "they go"]
	if bool(g["last"]):
		out += " This is the last round: the cards are worth nothing after it, so the %d that fit are still a gain." % int(g["fit_of_trade"])
	else:
		out += " Keep the cards, and the set is worth more in a later round."
	return out
