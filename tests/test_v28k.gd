## v2.8.5: a second-evening player's Secret-orders war (9 Dec, round 5; docs/playtests/1209-ledger.md, "Round 5"). The
## pieces that don't need a screen: a claim's out-numbered lands and Auto-place (K1), the last round's words with a
## claim standing (K2), a cancel's log line (K4), the bar's title (K6), the score's note clear of the table (K7), the
## possessives of the default seat (K8), one count of cards (K9), the dice's names, the shield, the Road's line and
## the title's tutorial door. The rest is on screen: probe v28k.
extends RefCounted

const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Session := preload("res://game/core/session.gd")
const Victory := preload("res://engine/victory.gd")
const ClaimGuard := preload("res://game/core/claim_guard.gd")
const Style := preload("res://game/core/style.gd")


func run(report: Callable, tree: SceneTree = null) -> void:
	_words(report)
	if tree != null:
		_claim(report, tree)


func _words(report: Callable) -> void:
	var map := Types.MapDef.new()
	map.capitals = true
	var o := {"kind": "break", "rival": "red"}
	var you: String = Victory.text(o, map, {"red": "You"})
	report.call(you.begins_with("Take your capital and hold it") and not you.contains("You's") and you.contains("If you fall to another"), "K8: a rival's order on the default seat: \"%s\"" % you)
	var him: String = Victory.text(o, map, {"red": "Varek"})
	report.call(him.begins_with("Take Varek's capital") and him.contains("If he falls to another"), "K8: ...and on a named one, as before")
	map.capitals = false
	report.call(Victory.text(o, map, {"red": "You"}).begins_with("Take the last of your lands"), "K8: ...and without capitals")
	report.call(Victory.text({"kind": "break", "rival": "red", "broke": true}, map, {"red": "You"}).begins_with("You are broken"), "K8: \"You are broken\", not \"You is\"")
	report.call(Victory.text({"kind": "lands", "n": 9, "was": "break", "rival": "red"}, map, {"red": "You"}).begins_with("You have fallen"), "K8: \"You have fallen\"")
	## K9: one count of cards, the same words in the roster and the bar
	report.call(Style.cards_said(4, 3) == "4 cards (3 turning in)" and Style.cards_said(1, 0) == "1 card" and Style.cards_said(4, 0) == "4 cards", "K9: \"%s\"" % Style.cards_said(4, 3))
	## K6: the last round's title is no longer than an ordinary round's
	var Bar: Script = load("res://game/ui/command_bar.gd")
	report.call(str(Bar.reinforce_title(8, true)).length() <= str(Bar.reinforce_title(8, false)).length() and str(Bar.reinforce_title(8, true)).begins_with("FINAL ROUND"),
		"K6: \"%s\" within \"%s\"" % [Bar.reinforce_title(8, true), Bar.reinforce_title(8, false)])
	## K7: the score's note above the table; no room above, beside it; never over a row
	var Recap: Script = load("res://game/ui/recap.gd")
	var table := Rect2(400, 500, 600, 200)
	var head := Rect2(560, 500, 80, 24)
	var at: Vector2 = Recap.note_at(table, head, Vector2(480, 90), Rect2(0, 0, 1440, 900))
	report.call(not Rect2(at, Vector2(480, 90)).intersects(table) and at.y + 90 <= table.position.y, "K7: the note above the table (%s)" % str(at))
	var at2: Vector2 = Recap.note_at(Rect2(400, 40, 600, 200), Rect2(560, 40, 80, 24), Vector2(480, 90), Rect2(0, 0, 1440, 900))
	report.call(not Rect2(at2, Vector2(480, 90)).intersects(Rect2(400, 40, 600, 200)), "K7: ...no room above: beside it (%s)" % str(at2))
	## the dice's names, the shield, the Road
	var BT: Script = load("res://game/ui/battle_theater.gd")
	report.call(str(BT.tier_said(1)).begins_with("Lone holdout dice: what an army of 1 to 2 men throws") and str(BT.tier_said(40)).contains("30 or more men"),
		"legibility: \"%s\"" % BT.tier_said(1))
	var LT: Script = load("res://game/ui/land_tip.gd")
	report.call(str(LT.shield_words(2)).begins_with("The small number on the shield (2) is the garrison: men dug in"), "legibility: the shield, named as drawn")
	var TS: Script = load("res://game/ui/title_screen.gd")
	report.call(str(TS.ROAD_GIVES).contains("briefing") and str(TS.ROAD_GIVES).contains("medals") and str(TS.ROAD_GIVES).contains("opens the next"), "legibility: the Road's card says what following it gives")
	## (a): a war seen through is enough to put the tutorial two to a row, opened or not
	report.call(TS.tutorial_won({}, false, 1) and TS.tutorial_won({}, true, 1) and not TS.tutorial_won({}, false, 0) and not TS.tutorial_won({}, true, 0),
		"(a): the tutorial stops being the first door once a war is seen through")
	## K2: the cinema's last-round line
	var Cinema: Script = load("res://game/ui/cinema.gd")
	report.call(str(Cinema.last_round_said(true)).contains("A claim held through it wins the war; if it breaks, the score decides")
		and str(Cinema.last_round_said(false)).contains("final score"), "K2: the last orders' line says the claim first, then the score")


func _claim(report: Callable, tree: SceneTree) -> void:
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.new_game({"map": "res://maps/known24.json", "seed": 85, "length": "short", "deal": "random", "seats": [
		{"id": "red", "name": "You", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Commodore Hask", "kind": "ai", "ai": "hask", "portrait": "hask"},
		{"id": "green", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"}]})
	var guard := 0
	while s.phase != Session.Phase.PLANNING and guard < 20:
		guard += 1
		match s.phase:
			Session.Phase.OPENING:
				s.auto_deploy()
				s.lock()
			Session.Phase.CINEMA:
				s.cinema_done()
			Session.Phase.RECAP:
				s.next_round()
			_:
				break
	report.call(s.phase == Session.Phase.PLANNING and s.planner == "red", "a war at its first orders (%d)" % s.phase)
	if s.phase != Session.Phase.PLANNING:
		s.queue_free()
		return
	var w: Types.World = s.world
	var crown: String = (w.players["red"] as Types.PlayerState).capital
	report.call(ClaimGuard.claim_lands(s, "red").is_empty() and ClaimGuard.words(s, "red") == "", "K1: no claim standing, nothing said")
	## stage it: the crown is the claim, a rival next to it with an army there, our crown thin
	(w.players["red"] as Types.PlayerState).claim = w.round
	var nb: String = ""
	for n in MapLib.neighbors(s.map, crown):
		if w.get_territory(n).owner != "red":
			nb = n
			break
	if nb == "":
		nb = MapLib.neighbors(s.map, crown)[0]
	w.get_territory(nb).owner = "blue"
	w.get_territory(nb).armies = 40
	w.get_territory(crown).armies = 2
	w.get_territory(crown).garrison = 0
	var lands: Array = ClaimGuard.claim_lands(s, "red")
	report.call(lands.has(crown), "K1: our crown is our claim (%s)" % str(lands))
	var th: Array = ClaimGuard.threatened(s, "red")
	var room: int = s.place_cap(crown)
	report.call(th.size() >= 1 and str(th[0]["land"]) == crown and int(th[0]["room"]) == room and int(th[0]["most"]) == 2 + room and int(th[0]["max"]) > 2 + room,
		"K1: the crown can be out-numbered however we place: %s" % str(th))
	var said: String = ClaimGuard.words(s, "red")
	report.call(said.begins_with("Mind %s (Commodore Hask could bring" % s.hex_name(crown)) and said.contains("1 recruit, plus 1 for each land of ours beside it") and said.contains("strike where the blow would come from"),
		"K1: the advisor says it: \"%s\"" % said)
	## Auto-place fills it first, to its cap and no further (what a hand could place)
	s.clear_placements()
	s.auto_deploy()
	report.call(s.placed_on(crown) == room and s.add_place(crown, 1) != "", "K1: Auto-place puts %d on the crown, its cap, first" % s.placed_on(crown))
	## K2: the advisor's last-round line with our claim standing, and a rival's
	var Counsel: Script = load("res://game/core/counsel.gd")
	var ours: Dictionary = Counsel.final_item(s, "red")
	report.call(str(ours["text"]).begins_with("Final round. Our claim stands: hold it through this round and the war is ours") and str(ours["text"]).contains("If it breaks, the points decide")
		and str(ours["voice"]) == "", "K2: ours: \"%s\"" % ours["text"])
	(w.players["red"] as Types.PlayerState).claim = 0
	(w.players["blue"] as Types.PlayerState).claim = w.round
	var theirs: Dictionary = Counsel.final_item(s, "red")
	report.call(str(theirs["text"]).begins_with("Final round. Commodore Hask's claim stands: if it holds through this round, the war is Commodore Hask's. Break it, and the points decide"),
		"K2: a rival's: \"%s\"" % theirs["text"])
	(w.players["blue"] as Types.PlayerState).claim = 0
	var none: Dictionary = Counsel.final_item(s, "red")
	report.call(str(none["text"]).begins_with("Final round. What you hold when this resolves is your final score") and str(none["voice"]) == "final", "K2: no claim: the score, as before, voiced")
	s.queue_free()
