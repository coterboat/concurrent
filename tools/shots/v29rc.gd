## probe-secs: 2400
## v2.9.3, the release-candidate run: what this run's fresh players tripped on in the exported game, each as a fact, at
## 1440×900 and at Large text:
##   chip     the advisor's plan chip, held down by a real press, is parchment with its words in ink (it was a blank dark
##            outline: the Capital-war player's finding 4)
##   melee    the line under a melee's title stands between the faces, clear of a second face on the left, at 14 px or
##            more (it ran under Captain Oren's: "…rmies storm it at once")
##   regroup  after round 1's battles the plate says "Round 1 of 8" over the regroup, and the pause says a war left here
##            comes back to this regroup (it said ROUND 2 over round 1's regroup)
##   claim    the tip of a land under the pointer, claimed by a click while it is up, no longer says it is empty
##   chart    the ending's chart names each line beside its own last point, a card mark at that point or not (the Secret-
##            orders player's war: "Governor Quill" and "Captain Oren" sat by the 8 line, their lines ending at 5 and 6)
##   claims   the Secret-orders player's kept war at round 4's orders: Quill's claim stands on its panel; once the war is
##            won, the panel stands down (it said "Break it next round" on the report of the round that ended the war)
##   deploy   the deployment's limit on a land says it is twice a round's (a player read two rules for one)
##   log      three recruits placed one at a time: the bar's log says three at once (it said two until the next click)
##   neutral  the attack card on a neutral land says nothing of its marching (a neutral never marches)
##   hotseat  two people at one computer: when the cover passes it on, the log under the advisor holds nothing of the
##            last commander's placements, and no note of theirs stands over the cover
##   ours     the player's own claim, the war won, says it is won (it asked to hold it through the next round's end)
##   banner   a crown's news crossing the map at the seal goes with the planning ("ONE CRTHE BATTLESICTORY")
##   capital  a Capital war's "Make this our capital", pressed at once after a click on the land, changes nothing; pressed on
##            purpose it moves the crown and says so (the third Capital-war player's capital moved unasked)
##   skip     Skip battles says the round's fights still left play out on the map (two players read it as the round's end)
##   SHOT_DIR=/dir ./scripts/shot.sh v29rc
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Counsel := preload("res://game/core/counsel.gd")
const LeaderFace := preload("res://game/ui/leader_face.gd")
const BattleControls := preload("res://game/ui/battle_controls.gd")
const PlanDialog := preload("res://game/ui/plan_dialog.gd")

const SCALES := [[1.0, "1440"], [1.15, "1440 Large"]]

var p
var main: Control
var gs: Control
var s: Node
var vp: Viewport


func run(probe) -> void:
	p = probe
	vp = p.get_viewport()
	for k in ["music", "sfx", "ambience", "voices"]:
		Settings.data[k] = 0.0
	Settings.data["speed"] = "fast"
	Settings.data["dice_help_seen"] = 2
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().min_size = Vector2i(200, 200)
	_skip_words()
	_deploy_words()
	await _chart_names()
	for sc in SCALES:
		await _scale(sc)
		await _war(str(sc[1]))
	await _scale(SCALES[0])
	await _claims()
	await _capital_chip()
	await _hotseat()
	await _claim()
	p.log("v29rc probe done")


func _deploy_words() -> void:
	var said: String = load("res://game/ui/command_bar.gd").DEPLOY_CAP_SAID
	p.ok(said.begins_with("At deployment") and said.contains("twice a round's"), "deploy: the deployment's limit says it is twice a round's (\"%s\")" % said)


func _skip_words() -> void:
	var all: String = BattleControls.AUTO_SAID + " | " + BattleControls.SKIP_HINT
	p.ok(not all.contains("settles the rest of the round") and not all.contains("settles all the rest") and BattleControls.SKIP_HINT.contains("on the map")
		and BattleControls.AUTO_SAID.contains("play out on the map"),
		"skip: Skip battles says the fights still left play out on the map (\"%s\")" % BattleControls.SKIP_HINT)


func _chart_names() -> void:
	## the Secret-orders player's war as the chart drew it: lands by round, Oren's set of +4 in round 4, Oren's capital
	## taken in round 1 (by Quill's court fleeing it: a crown on his line) and Reef in round 3
	var src := GDScript.new()
	src.source_code = "extends Node\nvar history: Array = []\nvar seats: Array = []\nvar cash_log: Array = []\nvar capital_log: Array = []\n"
	src.reload()
	var fake := Node.new()
	fake.set_script(src)
	var lands := {"red": [8, 10, 11, 13, 13], "blue": [8, 8, 8, 6, 6], "green": [8, 6, 5, 5, 5]}
	for r in 5:
		fake.history.append({"round": r, "terr": {"red": lands["red"][r], "blue": lands["blue"][r], "green": lands["green"][r]}})
	fake.seats = [{"id": "red", "name": "You"}, {"id": "blue", "name": "Captain Oren"}, {"id": "green", "name": "Governor Quill"}]
	fake.cash_log = [{"round": 4, "pid": "blue", "value": 4}]
	fake.capital_log = [{"round": 1, "pid": "blue", "by": "green"}, {"round": 3, "pid": "blue", "by": "green"}]
	var holder := Control.new()
	holder.position = Vector2(140, 380)
	holder.size = Vector2(640, 250)
	p.get_tree().root.add_child(holder)
	var chart: Control = load("res://game/ui/game_over.gd")._Chart.new()
	chart.session = fake
	chart.size = holder.size
	holder.add_child(chart)
	chart.queue_redraw()
	await p.frames(4)
	await _snap("v29rc_chart")
	## each name's box against its line's last point (the names are drawn in order of their ends, top first)
	var pad := Vector2(40, 16)
	var area := Rect2(pad, chart.size - pad * 2)
	var top: int = int(chart.grid_lines[-1][0]) if not chart.grid_lines.is_empty() else 16
	var off: Array = []
	var said: Array = []
	## (the names are written in the order of their lines' ends, top first: You 13, Oren 6, Quill 5. Each is judged
	## against its own line: the old chart put Quill's name on Oren's line end, which a nearest-name test passed)
	var order := ["red", "blue", "green"]
	for i in order.size():
		var pid: String = order[i]
		if i >= chart.name_rects.size():
			off.append(pid)
			continue
		var end_y: float = area.end.y - area.size.y * float(lands[pid][4]) / float(top)
		var gap: float = absf((chart.name_rects[i] as Rect2).get_center().y - (end_y - 4.0))
		said.append("%s's line ends at y %.0f, its name %.0f off" % [pid, end_y, gap])
		if gap > 14.0:
			off.append(pid)
	p.ok(off.is_empty(), "chart: each name stands by its own line's end, the +4 card mark beside them (%s)" % "; ".join(said))
	holder.queue_free()
	fake.queue_free()
	await p.frames(2)


func _war(at: String) -> void:
	main.start_game({"map": "res://maps/known24.json", "seed": 4242, "length": "standard", "timer": 0, "deal": "random", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"},
		{"id": "green", "name": "Governor Quill", "kind": "ai", "ai": "quill", "portrait": "quill"}]})
	await p.frames(10)
	s = main.session
	gs = main.current
	await _until(func(): return gs._seating_now() or s.phase == Session.Phase.PLANNING or s.phase == Session.Phase.OPENING, 300)
	if gs._seating_now():
		await _key(KEY_ESCAPE)
	await _until(func(): return s.phase == Session.Phase.OPENING and s.is_human(s.planner) and not gs._seating_now(), 600)
	await p.frames(10)
	s.auto_deploy()
	s.lock()
	await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")), 900)
	gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 900)
	await p.frames(20)
	await _log_place(at)
	await _neutral_road(at)
	await _chip(at)
	await _melee_words(at)
	await _regroup(at)


const KEPT_ORDERS := "res://wars/20261211T081404-1796977730.json"


func _capital_chip() -> void:
	## a Capital war's deployment: the land card's "Make this our capital", pressed at once after a click on the land
	## (the click meant for the land), changes nothing; pressed on purpose, it moves the crown and says so
	main.start_game({"map": "res://maps/known24.json", "seed": 52, "length": "standard", "timer": 0, "deal": "random", "victory": "capitals", "capitals": true,
		"seats": [{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"},
		{"id": "green", "name": "Governor Quill", "kind": "ai", "ai": "quill", "portrait": "quill"}]})
	await p.frames(10)
	s = main.session
	gs = main.current
	await _until(func(): return gs._seating_now() or s.phase == Session.Phase.OPENING, 600)
	if gs._seating_now():
		await _key(KEY_ESCAPE)
	await _until(func(): return s.phase == Session.Phase.OPENING and s.is_human(s.planner) and not gs._seating_now(), 600)
	await p.frames(6)
	var was: String = s.capital_shown("red")
	var other := ""
	for t in load("res://engine/map.gd").player_territory_ids(s.world, "red"):
		if str(t) != was:
			other = str(t)
			break
	if not s.capital_choosable() or other == "":
		p.ok(false, "capital: a Capital war's deployment lets Dad choose his capital (%s, %s)" % [str(s.capital_choosable()), other])
		return
	gs.land_card.show_for(other)
	var chip: Button = null
	for c in gs.land_card.find_children("*", "Button", true, false):
		if (c as Button).text.contains("Make this our capital"):
			chip = c
	if chip == null:
		p.ok(false, "capital: %s's card offers to make it the capital" % s.hex_name(other))
		return
	chip.pressed.emit() ## (the next click, at once)
	await p.frames(2)
	var kept: bool = s.capital_shown("red") == was
	## (a deliberate press, later. B-021: the guard is waited out, not wound back: two frames at a frame a second
	## were already past its 800 ms, and the first press above moved the crown on a slow box)
	var waited := 0
	while gs.land_card.capital_guarded() and waited < 600:
		waited += 1
		await p.frames(1)
	for c in gs.land_card.find_children("*", "Button", true, false):
		if (c as Button).text.contains("Make this our capital"):
			chip = c
	chip.pressed.emit()
	await p.frames(3)
	var moved: bool = s.capital_shown("red") == other
	var told: String = ""
	if gs._toast_panel != null and is_instance_valid(gs._toast_panel):
		for l in gs._toast_panel.find_children("*", "Label", true, false):
			told = (l as Label).text
	## and a crown's news crossing the map goes after its time in real time, however slow the frames
	var old_news := Control.new()
	old_news.set_meta("crown_banner", "short")
	old_news.set_meta("born", Time.get_ticks_msec() - gs.objective.CROWN_BANNER_MS - 100)
	var new_news := Control.new()
	new_news.set_meta("crown_banner", "short")
	new_news.set_meta("born", Time.get_ticks_msec())
	gs.add_child(old_news)
	gs.add_child(new_news)
	await p.frames(3)
	p.ok((not is_instance_valid(old_news) or old_news.is_queued_for_deletion()) and is_instance_valid(new_news) and not new_news.is_queued_for_deletion(),
		"crown news: one older than %d ms of real time is gone, a fresh one stands" % gs.objective.CROWN_BANNER_MS)
	new_news.queue_free()
	p.ok(kept and moved and told.contains("%s is our capital now, not %s" % [s.hex_name(other), s.hex_name(was)]),
		"capital: a press at once after the click on %s left the crown on %s (%s); pressed later it moved, and said \"%s\"" % [s.hex_name(other), s.hex_name(was), str(kept), told])


func _hotseat() -> void:
	main.start_game({"map": "res://maps/known24.json", "seed": 31, "length": "standard", "timer": 0, "deal": "random", "seats": [
		{"id": "red", "name": "Anna", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Bert", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "green", "name": "Governor Quill", "kind": "ai", "ai": "quill", "portrait": "quill"}]})
	await p.frames(10)
	s = main.session
	gs = main.current
	await _until(func(): return gs._seating_now() or s.phase == Session.Phase.PASS or s.phase == Session.Phase.OPENING, 600)
	if gs._seating_now():
		await _key(KEY_ESCAPE)
	await _until(func(): return s.phase == Session.Phase.PASS, 600)
	s.seated()
	await _until(func(): return s.phase == Session.Phase.OPENING and s.planner == "red", 300)
	await p.frames(6)
	var first: String = str(Array(load("res://engine/map.gd").player_territory_ids(s.world, "red"))[0])
	gs.place(first, 1)
	gs.refuse_at(first, "%s can take at most 2" % s.hex_name(first))
	gs.board.float_text(first, "WALK-IN?", Color.RED, 2.6, 30) ## (the seal's word over a land she leaves open)
	await p.frames(2)
	var anna_saw: bool = gs.log_lines.any(func(l): return str(l[0]).contains("placed in %s" % s.hex_name(first)))
	s.auto_deploy()
	gs.select(first)
	await p.frames(2)
	var lit: bool = gs.board.selected == first
	gs._show_fallen("blue")
	s.lock()
	await _until(func(): return s.phase == Session.Phase.PASS and s.pass_to == "blue", 300)
	await p.frames(6)
	await _snap("v29rc_hotseat_cover")
	var leaked: Array = gs.log_lines.filter(func(l): return str(l[0]).contains("placed in"))
	var notes: int = p.get_tree().get_nodes_in_group("refusal").filter(func(n): return is_instance_valid(n) and not n.is_queued_for_deletion()).size()
	var bar_words := ""
	for l in gs.bar.find_children("*", "Label", true, false):
		if (l as Label).is_visible_in_tree():
			bar_words += (l as Label).text + " "
	var floats: int = gs.board.fx.size()
	p.ok(anna_saw and leaked.is_empty() and notes == 0 and floats == 0 and not bar_words.contains("placed in"),
		"hotseat: Anna's log said her placement on %s; at the cover for Bert it holds none of hers (%d lines left), the bar says none, no note of hers stands (%d), no word rises over her lands (%d)" % [s.hex_name(first), leaked.size(), notes, floats])
	p.ok(gs._fallen_card == null, "hotseat: no farewell card stands over \"Pass the computer to\"")
	s.seated()
	await _until(func(): return s.phase == Session.Phase.OPENING and s.planner == "blue", 300)
	await p.frames(4)
	p.ok(lit and gs.selected == "" and gs.board.selected == "" and int(gs.board._mat.get_shader_parameter("select_id")) == -1 and int(gs.board._mat.get_shader_parameter("hover_id")) == -1,
		"hotseat: the land Anna had chosen (%s) is not lit on Bert's map" % s.hex_name(first))
	var second: String = str(Array(load("res://engine/map.gd").player_territory_ids(s.world, "blue"))[0])
	gs.place(second, 1)
	s.auto_deploy()
	var bert_said: String = gs.bar._said ## (the advisor's words to Bert, his alone)
	s.lock()
	await _until(func(): return s.phase == Session.Phase.CINEMA, 600)
	await p.frames(4)
	var bert_left: Array = gs.log_lines.filter(func(l): return str(l[0]).contains("placed in"))
	var box: String = gs.bar._said
	p.ok(s.phase == Session.Phase.CINEMA and bert_left.is_empty() and box != bert_said and (box == gs.HOTSEAT_REPORT_SAID or not box.contains("Commander")),
		"hotseat: the report everyone watches opens with none of Bert's own lines in the log (%d left), and the advisor's box no longer holds his words to Bert (\"%s\"): \"%s\"" % [bert_left.size(), bert_said.substr(0, 50), box])
	if bool(gs.cinema.get("_active")):
		gs.cinema.skip()
	await p.frames(10)
	s.clear_save()


func _claims() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(KEPT_ORDERS))
	for k in ["sheets", "maneuvers", "hashes"]:
		d[k] = (d[k] as Array).slice(0, 3)
	d["winner"] = ""
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	main.continue_game()
	await p.frames(10)
	s = main.session
	gs = main.current
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner) and not bool(gs.cinema.get("_active")), 900)
	if gs.recap.visible:
		gs.primary_action()
	await p.frames(20)
	var up: bool = gs.objective.claim_panel.visible
	var words: String = ""
	for l in gs.objective.claim_panel.find_children("*", "Label", true, false):
		words += (l as Label).text + " "
	await _snap("v29rc_claims")
	s.winner = "green" ## (the war decided, as round 4's end decided it)
	gs.objective._fill_claims(s)
	await p.frames(4)
	var gone: bool = not gs.objective.claim_panel.visible
	s.winner = ""
	p.ok(up and words.to_upper().contains("THE RECKONING") and gone,
		"claims: at round 4's orders Quill's claim stands on its panel (\"%s…\"); with the war won it stands down (%s)" % [words.substr(0, 60), "gone" if gone else "still up"])
	s.clear_save()
	## the player's own claim (the second Secret-orders player's kept war, won holding Midsea and Westreach): at round 4's
	## orders the card asks to hold it; the war won, it says so (it said "Hold it through the next round's end")
	d = JSON.parse_string(FileAccess.get_file_as_string("res://wars/20261211T125620-1796993922.json"))
	for k in ["sheets", "maneuvers", "hashes"]:
		d[k] = (d[k] as Array).slice(0, 3)
	d["winner"] = ""
	f = FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	main.continue_game()
	await p.frames(10)
	s = main.session
	gs = main.current
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner) and not bool(gs.cinema.get("_active")), 900)
	if gs.recap.visible:
		gs.primary_action()
	await p.frames(20)
	var asks: String = gs.objective._words.text
	s.winner = "red"
	gs.objective._fill_orders(s)
	await p.frames(4)
	var says: String = gs.objective._words.text
	s.winner = ""
	p.ok(asks.contains("Hold it through this round's end") and says.contains("the war is yours") and not says.contains("Hold it"),
		"claims: the player's own claim asks \"%s\"; the war won, it says \"%s\"" % [asks, says])
	s.clear_save()


func _claim() -> void:
	## the lands claimed in turn: the pointer on the advisor's pick, its tip up, then the pick claimed under it. On the
	## land, as a fresh install opens (the player's shots were on it; on the chart the old tip passed this fact)
	Settings.data["map_land"] = true
	main.start_game({"map": "res://maps/known24.json", "seed": 77, "length": "standard", "timer": 0, "deal": "draft", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"},
		{"id": "green", "name": "Governor Quill", "kind": "ai", "ai": "quill", "portrait": "quill"}]})
	await p.frames(10)
	s = main.session
	gs = main.current
	await _until(func(): return gs._seating_now() or s.phase == Session.Phase.DRAFT and gs._draft_state == "picking", 600)
	if gs._seating_now():
		await _key(KEY_ESCAPE)
	await _until(func(): return s.phase == Session.Phase.DRAFT and gs._draft_state == "picking" and not gs._claim_wait and s.draft_turn() == "red", 2400)
	await _until(func(): return gs.land != null and gs.land.prepared and gs.land_board.active(), 1800)
	await p.frames(30)
	var land: String = s.draft_pick_for("red")
	## (a free land under the claims banner, if there is one: claimed through it, as the players could not)
	var banner: Control = gs._draft_title.get_parent().get_parent()
	var under := false
	for t in s.map.territory_ids():
		if str(s.world.get_territory(str(t)).owner) == "" and banner.get_global_rect().has_point(gs.get_global_transform() * gs.board.anchor(str(t))):
			land = str(t)
			under = true
			break
	if land == "":
		p.ok(false, "claim: the claiming reached the player's turn")
		return
	var at: Vector2 = gs.get_global_transform() * gs.board.anchor(land)
	for i in 3:
		await _motion(at + Vector2(i, 0))
	await _until(func(): return gs._hover_tip.visible, 120)
	var before: String = gs._hover_label.text
	## claimed by a real click on it, as a player claims (the advisor's pick claimed it in the probe's first form, and
	## passed while a player's click still left the tip saying "Empty": the Secret-orders player's shots 037, 038)
	## (press and release in one frame, as a quick click lands on a slow box: the player's box drew one a second)
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		e.position = vp.get_final_transform() * at
		e.global_position = e.position
		Input.parse_input_event(e)
	await _until(func(): return str(s.world.get_territory(land).owner) == "red", 300)
	await p.frames(30)
	var after: String = gs._hover_label.text
	await _snap("v29rc_claim")
	## and the tip follows the board whatever moved it: men added under it with no event and no signal at all
	var bt = gs.board.world.get_territory(land)
	bt.armies += 5
	await p.frames(45)
	var later: String = gs._hover_label.text
	var split: Array = gs.board.shown_split(bt)
	p.ok(later != after and later.contains("%d armies" % int(split[0])), ## (said again only while it was up: the words are the proof)
		"claim: the tip of %s, its men changed under it with no event, says the new count within 45 frames (\"%s\")" % [s.hex_name(land), later.replace("\n", " / ")])
	bt.armies -= 5
	Settings.data["map_land"] = false
	var empty_line := func(t: String) -> bool: return Array(t.split("\n")).any(func(l): return str(l).strip_edges() == "Empty" or str(l).begins_with("%s is empty" % s.hex_name(land)))
	p.ok(empty_line.call(before) and gs._hover_tip.visible and not empty_line.call(after) and after.contains("Dad ·") and str(s.world.get_territory(land).owner) == "red",
		"claim (%s): %s's tip said \"%s\" under the pointer; claimed, it says \"%s\"" % ["under the claims banner, by a click through it" if under else "no free land under the banner on this seed", s.hex_name(land), before.replace("\n", " / "), after.replace("\n", " / ")])


func _log_place(at: String) -> void:
	## three recruits placed on one land, one click at a time: the bar's log says three at once, not two
	if s.plan_step != "reinforce" or s.income_left() < 3:
		p.ok(false, "log %s: round 1's reinforcements to place (step %s, %d left)" % [at, s.plan_step, s.income_left()])
		return
	var land := ""
	## (a land with room for three: the first that takes all three, one click at a time)
	for t in load("res://engine/map.gd").player_territory_ids(s.world, "red"):
		land = str(t)
		for i in 3:
			gs.place(land, 1)
		if s.placed_on(land) == 3:
			break
		while s.placed_on(land) > 0:
			gs.place(land, -1)
	await p.frames(3)
	var want: String = "3 recruits placed in %s." % s.hex_name(land)
	var shown := false
	for l in gs.bar.find_children("*", "Label", true, false):
		if (l as Label).is_visible_in_tree() and (l as Label).text.contains(want):
			shown = true
	for c in gs.bar.find_children("*", "RichTextLabel", true, false):
		if (c as RichTextLabel).is_visible_in_tree() and (c as RichTextLabel).get_parsed_text().contains(want):
			shown = true
	p.ok(shown, "log %s: three placed on %s one at a time, the bar says \"%s\" at once" % [at, s.hex_name(land), want])
	for i in 3:
		gs.place(land, -1)
	await p.frames(2)


func _neutral_road(at: String) -> void:
	var MapLib: Script = load("res://engine/map.gd")
	if s.plan_step != "orders":
		s.begin_orders()
	await p.frames(3)
	var pair := []
	for a in MapLib.player_territory_ids(s.world, "red"):
		for b in s.map.territory_ids():
			if s.map.is_adjacent(str(a), str(b)) and str(s.world.get_territory(str(b)).owner) not in ["red", ""] and s.max_attack(str(a), str(b)) >= 1:
				pair = [str(a), str(b)]
				break
		if not pair.is_empty():
			break
	if pair.is_empty():
		p.ok(false, "neutral %s: a land of Dad's beside a rival's to attack" % at)
		return
	var t = s.world.get_territory(pair[1])
	var was: String = t.owner
	var lines := {}
	for who in [was, "neutral"]:
		t.owner = who
		s.set_attack(pair[0], pair[1])
		gs.edit_order(pair[0], pair[1])
		await p.frames(4)
		lines[who] = gs.order_card.find_child("RoadLine", true, false) != null
		s.sheet().packets.clear()
		gs.order_card.visible = false
		await p.frames(2)
	t.owner = was
	s.changed.emit()
	await p.frames(2)
	p.ok(bool(lines[was]) and not bool(lines["neutral"]),
		"neutral %s: the card on %s held by %s says the columns may meet on the road (%s); held by the neutrals, it doesn't (%s)" % [at, s.hex_name(pair[1]), s.name_of(was), str(lines[was]), str(lines["neutral"])])


func _chip(at: String) -> void:
	var b: Button = gs.bar._plan_btn
	if b == null or not b.is_visible_in_tree():
		p.ok(false, "chip %s: the advisor's plan chip is on the bar" % at)
		return
	var c: Vector2 = b.get_global_rect().get_center()
	await _motion(c)
	await _mouse(c, true)
	await p.frames(3)
	var held: bool = b.get_draw_mode() == BaseButton.DRAW_PRESSED or b.get_draw_mode() == BaseButton.DRAW_HOVER_PRESSED
	var key: String = "hover_pressed" if b.get_draw_mode() == BaseButton.DRAW_HOVER_PRESSED else "pressed"
	var box: StyleBoxFlat = b.get_theme_stylebox(key) as StyleBoxFlat
	var ink: Color = b.get_theme_color("font_hover_pressed_color" if key == "hover_pressed" else "font_pressed_color")
	var bg: Color = box.bg_color if box != null else Color.BLACK
	await _snap("v29rc_chip_%s" % at.replace(" ", "_"))
	p.ok(held and bg.get_luminance() > 0.6 and bg.get_luminance() - ink.get_luminance() > 0.4,
		"chip %s: the plan chip held down by a real press is parchment (luminance %.2f) under ink (%.2f), \"%s\" readable" % [at, bg.get_luminance(), ink.get_luminance(), b.text])
	await _mouse(c, false)
	await p.frames(10)
	for d in gs.get_children():
		if d is PlanDialog and not d.is_queued_for_deletion():
			d.queue_free()
	if gs._modal != null and is_instance_valid(gs._modal):
		gs._modal.queue_free()
	await p.frames(6)


func _melee_words(at: String) -> void:
	## the theater laid out as a melee of three opens it: the lead's face, a second rival's beside it on the left
	var th: Control = gs.theater
	th.visible = true
	th._layout()
	var face: Control = LeaderFace.new()
	face.position = Vector2(236, 40)
	face.size = Vector2(124, 124)
	th.add_child(face)
	face.setup("oren", "blue", "Captain Oren")
	th._extra.append({"face": face, "front": 1})
	th._sub.text = "2 armies storm it at once — the defenders must hold every front" + th.BASES_SAID
	th._fit_sub()
	await p.frames(6)
	var r: Rect2 = th._sub.get_global_rect()
	var tf: Transform2D = th.get_global_transform()
	var face_r := Rect2(tf * (face.position + Vector2(-30, 0)), tf.basis_xform(Vector2(184, 150)))
	var fs: int = th._sub.get_theme_font_size("font_size")
	var right_face: Rect2 = th._face_b.get_global_rect()
	await _snap("v29rc_melee_%s" % at.replace(" ", "_"))
	p.ok(not r.intersects(face_r) and not r.intersects(right_face) and fs >= 14 and th._sub.get_line_count() >= 1,
		"melee %s: the line under the title (%d px, %d lines, x %.0f to %.0f) stands clear of Captain Oren's face beside the lead (to x %.0f) and the right-hand face (from %.0f)" % [
			at, fs, th._sub.get_line_count(), r.position.x, r.end.x, face_r.end.x, right_face.position.x])
	th._extra.pop_back()
	face.queue_free()
	th._sub.text = ""
	th.visible = false
	await p.frames(4)


func _regroup(at: String) -> void:
	## round 1 sealed by the advisor's plan, its report skipped, on to the regroup
	Counsel.adopt(s, Counsel.draft(s))
	if s.plan_step != "orders":
		s.begin_orders()
	## a crown's news still crossing the map as the round is sealed (the second Capital-war player's shot 109)
	var crossing := Control.new()
	crossing.set_meta("crown_banner", "short")
	gs.add_child(crossing)
	s.lock()
	await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")) or s.phase == Session.Phase.RECAP or s.phase == Session.Phase.MANEUVER, 1800)
	if s.phase == Session.Phase.CINEMA:
		gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.RECAP or s.phase == Session.Phase.MANEUVER, 900)
	if s.phase == Session.Phase.RECAP:
		gs.recap.visible = false
		s.next_round()
	await _until(func(): return s.phase == Session.Phase.MANEUVER and s.is_human(s.planner), 900)
	await p.frames(10)
	p.ok(not is_instance_valid(crossing) or crossing.is_queued_for_deletion(),
		"banner %s: a crown's news crossing the map at the seal is gone before the report's banners" % at)
	var plate: String = gs._plate_round.text
	var pw: String = gs.pause_words()
	await _snap("v29rc_regroup_%s" % at.replace(" ", "_"))
	p.ok(s.phase == Session.Phase.MANEUVER and plate.to_lower().begins_with("round 1 of") and pw.contains("come back to this regroup, then round 2"),
		"regroup %s: over round 1's regroup the plate says \"%s\" (%s), and the pause: \"%s\"" % [at, plate, gs._plate_phase.text, pw])


# ------------------------------------------------------------------ the hand (probe v29b's)

func _scale(sc: Array) -> void:
	var win: Window = p.get_window()
	win.mode = Window.MODE_WINDOWED
	win.size = Vector2i(1440, 900)
	Settings.data["ui_scale"] = sc[0]
	Settings.apply()
	await p.frames(10)


func _mouse(at: Vector2, pressed: bool) -> void:
	var pos: Vector2 = vp.get_final_transform() * at
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	e.position = pos
	e.global_position = pos
	Input.parse_input_event(e)
	await p.frames(2)


func _motion(at: Vector2) -> void:
	var pos: Vector2 = vp.get_final_transform() * at
	var e := InputEventMouseMotion.new()
	e.position = pos
	e.global_position = pos
	Input.parse_input_event(e)
	await p.frames(2)


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = pressed
		vp.push_input(e)
		await p.frames(1)


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = vp.get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR") + "/" + name + ".png")


func _until(cond: Callable, most: int) -> void:
	var guard := 0
	while not cond.call() and guard < most:
		guard += 1
		await p.frames(1)
