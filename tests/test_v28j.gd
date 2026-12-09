## v2.8.4: a fourth first-time player's war (9 Dec, round 4; docs/playtests/1209-ledger.md, "Round 4"). The pieces that
## don't need a screen: where a fallen capital's court went (J7), and the score's rule as the first report says it (J6).
## The rest is on screen: probe v28j, in his own war.
extends RefCounted

const Recap := preload("res://game/ui/recap.gd")
const Types := preload("res://engine/types.gd")


func run(report: Callable, _tree: SceneTree = null) -> void:
	var evs: Array = [
		{"kind": Types.EVENT_CAPITAL_TAKEN, "playerId": "green", "terrId": "reef", "by": "red"},
		{"kind": Types.EVENT_CAPITAL_FOUNDED, "playerId": "blue", "terrId": "keep", "why": "moved"},
		{"kind": Types.EVENT_CAPITAL_FOUNDED, "playerId": "green", "terrId": "strait", "why": "fallen"},
	]
	report.call(Recap.court_fled_to(evs, "green") == "strait", "J7: the court of a fallen capital fled to its new one")
	report.call(Recap.court_fled_to(evs, "blue") == "", "J7: a capital moved by choice isn't a court fleeing")
	report.call(Recap.court_fled_to([], "green") == "", "J7: nowhere to flee: nothing said")
	report.call(("x" + Recap.COURT_SAID % "The Strait").contains("the court fled to The Strait"), "J7: the line names where")
	report.call(Recap.SCORE_RULE.contains("a point for each land") and Recap.SCORE_RULE.contains("region") and Recap.SCORE_RULE.contains("every round"),
		"J6: the score's rule in a line: lands, whole regions, every round")
