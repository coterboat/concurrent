## v2.8.7: a by-hand wargame veteran's evening (9 Dec, round 7; docs/playtests/1209-ledger.md, "Round 7"). The pieces
## that need no screen: one count of a land's men (M1), what an order leaves at home (M1), the lands a region still
## wants (M6, in the tip's words and the medal standing's), "Esc twice" whose second Esc finds the report over (M4),
## the banner's wall-clock hold (M3), and what Fortune's favour is (the hovers). The rest is on screen: probe v28n.
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Tour := preload("res://game/tour/tour.gd")
const BoardFacts := preload("res://game/core/board_facts.gd")
const EscSkip := preload("res://game/ui/esc_skip.gd")
const MapLib := preload("res://engine/map.gd")


func run(report: Callable, tree: SceneTree = null) -> void:
	_words(report)
	_esc(report)
	if tree != null:
		_regions(report, tree)


func _words(report: Callable) -> void:
	var LT: Script = load("res://game/ui/land_tip.gd")
	## M1: the count said once, the same way in the tip and the card
	report.call(str(LT.men_words(11, 3)) == "11 armies + 3 in the garrison = 14 in all" and str(LT.men_words(1, 0)) == "1 army" and str(LT.men_words(0, 2)) == "0 armies + 2 in the garrison = 2 in all",
		"M1: \"%s\"" % LT.men_words(11, 3))
	report.call(str(LT.shield_words(3)).begins_with("The big number on the token is who can march; the small one on the shield (3) is the garrison"), "M1: the tip says which number is which")
	## M1: what an attack leaves at home, the garrison named when men are dug in
	var OC: Script = load("res://game/ui/order_card.gd")
	report.call(str(OC.home_words("Highcourt", 0, 4)) == "Highcourt keeps its garrison of 4 at home", "M1: every marcher sent: \"%s\"" % OC.home_words("Highcourt", 0, 4))
	report.call(str(OC.home_words("Highcourt", 3, 4)) == "Highcourt keeps 3 who could march + 4 in the garrison: 7 at home", "M1: some kept back: \"%s\"" % OC.home_words("Highcourt", 3, 4))
	report.call(str(OC.home_words("Highcourt", 0, 0)) == "", "M1: a land with none dug in keeps the old words (\"keeps 1 at home\")")
	## the hovers: Fortune's favour, what it is, when it is spent, by whom, and what each side holds
	var fw: String = OC.fortune_words(2, "Captain Oren", 1).replace("\n", " ") ## (v2.9.1: its lines are broken to fit the screen)
	report.call(fw.contains("banked by bad luck") and fw.contains("press Fortune (T)") and fw.contains("once a battle") and fw.contains("spent only by you") and fw.ends_with("For this fight: you hold ✦2, Captain Oren holds ✦1."),
		"why: Fortune's line under the pointer: \"%s\"" % fw.right(60))
	report.call(str(OC.fortune_words(1, "", 0)).replace("\n", " ").ends_with("For this fight: you hold ✦1."), "why: ...against neutral land, the player's alone")
	## M3: the banner's hold is the wall clock's
	var GS: Script = load("res://game/ui/game_screen.gd")
	var k: Dictionary = GS.get_script_constant_map()
	var PB: Script = load("res://game/ui/phase_banner.gd")
	var gone := Control.new()
	gone.free()
	report.call(not PB.up(null) and not PB.up(gone) and not PB.tick(gone) and not PB.tick(null), "M3: a banner already freed is asked about safely (the clock runs every frame)")
	report.call(int(k.get("BANNER_HOLD_MS", 0)) == 2000 and int(k.get("BANNER_GONE_MS", 0)) <= 500, "M3: the banner holds 2000 ms of the wall clock, and leaves in %d" % int(k.get("BANNER_GONE_MS", 0)))


func _esc(report: Callable) -> void:
	## M4: the second Esc of "Esc twice" that finds the report already over is spent, not a pause
	var s := Node.new()
	report.call(not EscSkip.late(s, 5000), "M4: an Esc with none over the battles before it pauses, as ever")
	report.call(not EscSkip.now(s, 10000) and EscSkip.late(s, 11000), "M4: Esc asked, the report ended, Esc a second later: spent (no pause)")
	report.call(not EscSkip.late(s, 11500), "M4: ...once: the Esc after it pauses")
	report.call(not EscSkip.now(s, 20000) and EscSkip.now(s, 20500), "M4: a later round: Esc asks, Esc skips (H4, as before)")
	report.call(EscSkip.now(s, 30000) and EscSkip.late(s, 31000), "M4: the war's next round: one Esc skips, and the bar's second Esc is spent")
	report.call(not EscSkip.late(s, 30000 + EscSkip.AGAIN_MS + 1001), "M4: an Esc long after the skip pauses")
	EscSkip.reset(s)
	report.call(not EscSkip.now(s, 40000) and not bool(s.get_meta("esc_skip_ok", false)), "M4: a new war on the screen: its first Esc over the battles asks again")
	s.free()


func _regions(report: Callable, tree: SceneTree) -> void:
	## M6: a region three lands short or fewer names them, by whom; the medal standing says it too
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	var cfg: Dictionary = Tour.config_for("company_ledger")
	cfg["seed"] = 77
	s.new_game(cfg)
	var guard := 0
	while s.phase != Session.Phase.PLANNING and guard < 40:
		guard += 1
		match s.phase:
			Session.Phase.DRAFT:
				if s.is_human(s.draft_turn()):
					s.claim(s.draft_pick_for("red"))
				else:
					s.ai_claim()
			Session.Phase.OPENING:
				s.auto_deploy()
				s.lock()
			Session.Phase.CINEMA:
				s.cinema_done()
			Session.Phase.RECAP:
				s.next_round()
			_:
				break
	report.call(s.phase == Session.Phase.PLANNING, "M6: a war on Posting III (%d)" % s.phase)
	var lands: Array = MapLib.region_members(s.map, "heartlands")
	var rival := ""
	for pid in s.world.players.keys():
		if str(pid) != "red":
			rival = str(pid)
	for i in lands.size():
		s.world.get_territory(lands[i]).owner = "red" if i > 0 else rival
	var want: String = BoardFacts.missing_words(s.world, s.map, "heartlands", "red", s.name_of, s.hex_name)
	var said: String = "%s is %s" % [s.hex_name(lands[0]), load("res://game/core/style.gd").owns(s.name_of(rival))]
	report.call(want == said, "M6: one land short: \"%s\"" % want)
	report.call(str(Tour.term_now(["region", "heartlands"], s)).ends_with("held whole: no: " + said), "M6: the medal standing: \"%s\"" % Tour.term_now(["region", "heartlands"], s))
	s.world.get_territory(lands[1]).owner = "neutral"
	var two: String = BoardFacts.missing_words(s.world, s.map, "heartlands", "red", s.name_of, s.hex_name)
	report.call(two.contains(said) and two.contains("%s is neutral" % s.hex_name(lands[1])), "M6: two short, both named: \"%s\"" % two)
	for i in lands.size():
		s.world.get_territory(lands[i]).owner = rival
	report.call(lands.size() > 3 and BoardFacts.missing_words(s.world, s.map, "heartlands", "red", s.name_of, s.hex_name) == "" and str(Tour.term_now(["region", "heartlands"], s)).ends_with("held whole: no"),
		"M6: more than three short: no list, a plain no")
	for i in lands.size():
		s.world.get_territory(lands[i]).owner = "red"
	report.call(str(Tour.term_now(["region", "heartlands"], s)).ends_with("held whole: yes"), "M6: held: yes")
	s.queue_free()
