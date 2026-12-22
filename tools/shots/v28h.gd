## v2.8.3, a third first-time player (9 Dec 2026, round 3; docs/playtests/1209-ledger.md, "Round 3"): what he misread or
## lost, as facts at 1440×900 on the Knife, each with the finding it answers (H-numbers are his report's).
##   deploy  H5  a land's card while recruits go onto it counts them in, as its token does, and says how many are new
##   tally   H2  two columns ordered at one land: the bar counts two attacks, and says they go for one land
##   reach   H1  an attack's card says the most the enemy could bring against the land it leaves
##   drawer  H3  the orders drawer (Review) shows the orders first, above the recruits
##   toast   H7  a word passing at the foot of the map goes when a question opens, and when the orders are sealed
##   pause   H6  the pause over a round's battles names that round, and says which round a war picked up again starts at
##   bases   H13 the war's first battle says once, in its first line, that a figure stands on its commander's colour
##   bubble  H8  a commander's words in a battle drop below the battle's title, its odds and its rule
##   help    H9  ? Dice opens between the commanders, clear of your portrait and your count; a plate says who won
##   esc     H4  Esc over a battle asks first (a line says Esc again skips); a second Esc skips
##   card    H7  a report begins with nothing of the last one showing (a skipped report left its card up)
##   music   rec Quit to title: three changes of music inside one fade leave the last one playing, at its level
##   words   §4  the recruits' sum and a battle's dice name say what they are; Service Record's "not yet met" says when
##   SHOT_DIR=/dir ./scripts/shot.sh v28h
extends RefCounted

const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Session := preload("res://game/core/session.gd")
const BoardFacts := preload("res://game/core/board_facts.gd")
const BattleTheater := preload("res://game/ui/battle_theater.gd")
const LeaderFace := preload("res://game/ui/leader_face.gd")
const EscSkip := preload("res://game/ui/esc_skip.gd")
const CommandBar := preload("res://game/ui/command_bar.gd")
const OrdersPanel := preload("res://game/ui/orders_panel.gd")

var p
var main: Control
var s: Node
var gs: Control
var th: Control
var _told_recap := false


func run(probe) -> void:
	p = probe
	p.get_window().size = Vector2i(1440, 900)
	Settings.data["battles"] = "mine"
	Settings.data["roll_yourself"] = true ## the battle waits on the dice: time to look at it
	Settings.data["voices"] = 0.0
	Settings.data["speed"] = "normal"
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	main.start_game({"map": "res://maps/knife7.json", "seed": 31, "length": "standard", "timer": 0, "battle": "volleys", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"}]})
	await p.frames(5)
	s = main.session
	gs = main.current
	th = gs.theater
	gs.intro._done()
	await p.frames(10)
	await _deploy()
	s.auto_deploy()
	s.lock()
	await p.frames(5)
	gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 600)
	await p.frames(10)
	await _orders()
	await _battle()
	await _next_report()
	await _music()
	_words()
	p.log("v28h probe done")


# ------------------------------------------------------------------ H5

func _deploy() -> void:
	var land: String = MapLib.player_territory_ids(s.world, "red")[0]
	gs.select(land)
	for i in 2:
		gs.place(land, 1)
		await p.frames(2)
	gs.land_card.show_for(land)
	await p.frames(4)
	var ts: Types.TerritoryState = s.world.get_territory(land)
	var placed: int = s.placed_on(land)
	var line: Label = null
	for c in gs.land_card.find_children("*", "Label", true, false):
		if (c as Label).text.contains("just placed"):
			line = c
	var counts := [-1, -1]
	if line != null:
		var re := RegEx.create_from_string("^(\\d+) arm.*?(\\d+) in the garrison")
		var m := re.search(line.text)
		if m != null:
			counts = [int(m.get_string(1)), int(m.get_string(2))]
	p.ok(placed > 0 and line != null and line.text.contains("%d of them just placed" % placed) and counts[0] + counts[1] == ts.armies + ts.garrison + placed,
		"H5: %s's card counts the %d placed in, as its token does: %d men in all (\"%s\")" % [s.hex_name(land), placed, ts.armies + ts.garrison + placed, line.text if line != null else ""])
	await _snap("v28h_deploy_card")
	s.clear_placements()
	gs.select("")


# ------------------------------------------------------------------ H2, H1, H3, H7 (the toast), H6 (planning)

func _orders() -> void:
	## two lands of ours beside one of his: the Knife's Ridge and Beacon at the Gate, staged
	var w: Types.World = s.world
	for t in w.territories.keys():
		var ts: Types.TerritoryState = w.get_territory(str(t))
		if ts.owner == "red":
			w.set_hex(str(t), "red", 2)
		else:
			w.set_hex(str(t), "blue", 1)
	var target := ""
	var froms: Array = []
	for t in MapLib.player_territory_ids(w, "blue"):
		var mine: Array = Array(MapLib.neighbors(s.map, t)).filter(func(n): return w.get_territory(str(n)).owner == "red")
		if target == "" and mine.size() >= 2:
			target = str(t)
			froms = mine.slice(0, 2)
	if target == "":
		p.fail("H2: no land of his with two of ours beside it on the Knife")
		return
	w.set_hex(str(froms[0]), "red", 12)
	w.set_hex(str(froms[1]), "red", 9)
	w.set_hex(target, "blue", 5)
	s.drafts.clear()
	s.auto_deploy()
	if s.plan_step != "orders":
		s.begin_orders()
	s.changed.emit()
	await p.frames(4)
	s.set_attack(str(froms[0]), target, 8)
	s.set_attack(str(froms[1]), target, 6)
	s.changed.emit()
	await p.frames(6)
	var tally: String = gs.bar._tally.text
	p.ok(s.sheet().packets.size() == 2 and tally.contains("2 attacks on 1 land") and CommandBar.attacks_said(1, 1) == "1 attack" and CommandBar.attacks_said(3, 3) == "3 attacks",
		"H2: two columns at %s: the bar says \"%s\" (one at each land would read \"3 attacks\")" % [s.hex_name(target), tally])
	await _snap("v28h_tally")
	## H1: the card of the first column says the most that could come at the land it leaves
	gs._on_click(str(froms[0]), MOUSE_BUTTON_LEFT)
	await p.frames(3)
	gs._on_click(target, MOUSE_BUTTON_LEFT)
	await p.frames(8)
	var th_on: Dictionary = BoardFacts.threat_on(s.world, s.map, "red", str(froms[0]), {target: true})
	var reach: Label = _shown(gs.order_card, "ReachLine")
	var danger: bool = gs.order_card._danger_line != null
	if danger:
		p.ok(reach == null, "H1: %s is a walk-in already named on the card, so no second line says it" % s.hex_name(str(froms[0])))
	elif int(th_on.get("max", 0)) > 0:
		p.ok(reach != null and reach.text.contains("up to %d against %s" % [int(th_on["max"]), s.hex_name(str(froms[0]))]) and reach.tooltip_text.contains("Keep more than that"),
			"H1: the card says the most that could come at %s this round (\"%s\")" % [s.hex_name(str(froms[0])), reach.text if reach != null else ""])
	else:
		p.fail("H1: nothing of his can reach %s, staged beside his land" % s.hex_name(str(froms[0])))
	await _snap("v28h_reach")
	gs.order_card.visible = false
	gs.select("")
	## H3: the drawer, opened to look the orders over, shows them first
	gs.open_drawer()
	await p.frames(6)
	var titles: Array = []
	for box in gs.drawer._body.get_children():
		for l in (box as Node).find_children("*", "Label", true, false):
			var tx: String = (l as Label).text
			if tx in ["Orders", "Recruits"]:
				titles.append(tx)
	p.ok(titles.size() >= 2 and titles[0] == "Orders", "H3: the orders drawer shows the orders first (%s)" % ", ".join(titles))
	await _snap("v28h_drawer")
	gs.open_drawer()
	await p.frames(3)
	## H7: a passing word goes when a question opens
	gs._toast("Click a land next to %s to surge into it. (Esc cancels)" % s.hex_name(target))
	await p.frames(2)
	gs._confirm("Before you seal", "A question.", [["Go back", func(): pass]])
	await p.frames(2)
	p.ok(gs._toast_panel == null, "H7: the surge prompt at the foot of the map goes when a question opens over it")
	await _key(KEY_ESCAPE)
	await p.frames(3)
	## and when the orders are sealed (an armed surge pick ends with it)
	gs.surge_pick = 0
	gs._toast("Click a land next to %s to surge into it. (Esc cancels)" % s.hex_name(target))
	await p.frames(2)
	## H6, planning: the pause says the round a war picked up again starts at
	var pw: String = gs.pause_words()
	p.ok(pw.contains("start of round %d" % s.world.round) and pw.contains("orders to write again"),
		"H6: the pause in round %d's orders: \"%s\"" % [s.world.round, pw])
	gs.try_seal()
	await p.frames(2)
	if gs._modal != null:
		var anyway: Button = _button(gs._modal, "Seal anyway")
		if anyway != null:
			await _click(anyway)
	p.ok(gs._toast_panel == null and gs.surge_pick == -1, "H7: sealing takes the surge prompt and the armed pick with it")


# ------------------------------------------------------------------ H13, H8, H9, H4, H6 (in the battles)

func _battle() -> void:
	var guard := 0
	while not (th.visible and th._state == "ready") and guard < 1500:
		guard += 1
		if gs.cinema.visible and not gs.cinema._waiting:
			gs.cinema.advance()
		await p.frames(1)
	p.ok(th.visible, "the battlefield opens for the assault")
	if not th.visible:
		return
	await p.frames(10)
	## H6: the pause over the battles: the plate's round, and the round a war picked up again starts at
	var played: int = gs.round_played()
	gs.open_menu()
	await p.frames(4)
	var kick := ""
	if gs._modal != null:
		for l in gs._modal.find_children("*", "Label", true, false):
			if (l as Label).text.contains("ROUND"):
				kick = (l as Label).text
	var pw: String = gs.pause_words()
	p.ok(kick.contains("ROUND %d" % played) and gs._plate_round.text.begins_with("Round %d" % played),
		"H6: the pause over round %d's battles says so (\"%s\"; the plate \"%s\")" % [played, kick, gs._plate_round.text])
	p.ok(pw.contains("round %d" % s.world.round), "H6: and names the round a war picked up again starts at: \"%s\"" % pw)
	await _snap("v28h_pause_battle")
	await _key(KEY_ESCAPE)
	await p.frames(4)
	## H13: the war's first battle says once what the bases are
	p.ok(th._sub.text.ends_with(BattleTheater.BASES_SAID), "H13: the war's first battle says in its first line that the base is the side (\"%s\")" % th._sub.text)
	## H8: a commander's words drop below the battle's title, odds and rule
	th._face_a.bubbles = true
	th._face_a.say_text("Tally ho! After them, every last one of them!", 20.0)
	await p.frames(3)
	var bub: Rect2 = th._face_a._bubble.get_global_rect()
	var clear := true
	for r in th._face_a._clear_rects():
		if bub.intersects(r):
			clear = false
	var title_r: Rect2 = th._title.get_global_rect()
	p.ok(th._face_a._bubble.visible and clear and bub.position.y > title_r.position.y,
		"H8: the commander's words sit clear of the battle's title, odds and rule (the bubble at %s)" % str(bub))
	p.ok(LeaderFace.clear_spot(Rect2(300, 140, 200, 30), [Rect2(480, 90, 500, 120)]).y >= 216.0
		and LeaderFace.clear_spot(Rect2(300, 300, 200, 30), [Rect2(480, 90, 500, 120)]).y == 300.0,
		"H8: words that would sit on the title drop below it; words clear of it stay")
	await _snap("v28h_bubble")
	th._face_a.hush()
	## H9: ? Dice opens between the commanders
	th._toggle_help()
	await p.frames(4)
	var help: Rect2 = th._help.get_global_rect()
	var mine: Rect2 = th._face_b.get_global_rect().merge(th._count_b.get_global_rect())
	var his: Rect2 = th._face_a.get_global_rect().merge(th._count_a.get_global_rect())
	p.ok(th._help.visible and not help.intersects(mine) and not help.intersects(his),
		"H9: ? Dice opens clear of your portrait and count, and his (%s)" % str(help))
	await _snap("v28h_dice_help")
	## H4: Esc closes the help (and only that), then asks before it skips
	await _key(KEY_ESCAPE)
	p.ok(not th._help.visible and th.visible, "H4: Esc closes ? Dice and the battle stays")
	await _key(KEY_ESCAPE)
	await p.frames(2)
	var hint: Label = th._ctl.skip_hint
	p.ok(th.visible and hint != null and hint.visible and hint.text == EscSkip.ASK,
		"H4: the next Esc only asks: \"%s\"" % (hint.text if hint != null else ""))
	await _snap("v28h_esc_asks")
	## H9: the plates read left to right
	p.ok(BattleTheater.plate_word("a") == "beats" and BattleTheater.plate_word("b") == "loses to" and BattleTheater.plate_word("") == "even"
		and BattleTheater.plate_winner("a", "Governor Quill", "You") == "Governor Quill wins the duel: you lose a man.",
		"H9: a plate says \"35 beats 7\" or \"10 loses to 16\", and its tooltip names who lost a man")
	## roll once, so a plate is on the rail to read
	th.press()
	var g := 0
	while th.visible and g < 600 and _plates().is_empty():
		g += 1
		await p.frames(1)
	var words: Array = _plates()
	p.ok(not words.is_empty() and words.all(func(t): return t in ["beats", "loses to", "even"]), "H9: the plates on the rail say %s" % str(words))
	## v2.9.2 (round 10, F8, shot 080): a plate hung while the hint over the strip is up stands above it, not over it
	var hr: Rect2 = th._ctl.skip_hint.get_global_rect() if th._ctl.skip_hint != null and th._ctl.skip_hint.visible and th._ctl.skip_hint.modulate.a > 0.05 else Rect2()
	var over := 0
	for c in th.get_children():
		if c is TextureRect and is_instance_valid(c) and (c as Control).visible and not (c as Node).find_children("*", "Label", true, false).filter(func(l): return (l as Label).text in ["beats", "loses to", "even"]).is_empty():
			if hr.size != Vector2.ZERO and (c as Control).get_global_rect().intersects(hr):
				over += 1
	p.ok(hr.size != Vector2.ZERO and over == 0, "F8 (v2.9.2): the plate stands clear of the line over the strip (%d over it, the line at %s)" % [over, str(hr)])
	## round 11 (shot 083): the line coming up over plates already hung
	th._ctl.skip_hint.visible = false
	await p.frames(2)
	th._ctl.say("This battle rolls to its end on its own. The next asks again: Skip battles ▶▶ settles the rest of the round.")
	await p.frames(4)
	var hr2: Rect2 = th._ctl.skip_hint.get_global_rect()
	var over2 := 0
	var plates2 := 0
	for c in th.get_children():
		if c is TextureRect and is_instance_valid(c) and (c as Control).visible and not (c as Node).find_children("*", "Label", true, false).filter(func(l): return (l as Label).text in ["beats", "loses to", "even"]).is_empty():
			plates2 += 1
			if (c as Control).get_global_rect().intersects(hr2):
				over2 += 1
	p.ok(plates2 > 0 and over2 == 0, "F8 (round 11): plates already on the rail stand clear when the line comes up after them (%d of %d over it)" % [over2, plates2])
	await _snap("v28h_plates")
	await _key(KEY_ESCAPE)
	await p.frames(2)
	if th.visible:
		await _key(KEY_ESCAPE) ## (a second Esc soon after the first)
	var f := 0
	while th.visible and f < 60:
		f += 1
		await p.frames(1)
	p.ok(not th.visible and bool(s.get_meta("esc_skip_ok", false)), "H4: a second Esc soon after skips (closed in %d frames)" % f)


func _plates() -> Array:
	var out := []
	for c in th.get_children():
		if c is TextureRect and is_instance_valid(c) and (c as Control).visible:
			for l in (c as Node).find_children("*", "Label", true, false):
				if (l as Label).text in ["beats", "loses to", "even", "vs"]:
					out.append((l as Label).text)
	return out


# ------------------------------------------------------------------ H7 (the next report)

func _next_report() -> void:
	var guard := 0
	while not (s.phase == Session.Phase.PLANNING and s.is_human(s.planner)) and guard < 3000:
		guard += 1
		if s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")):
			gs.cinema.skip()
		elif th.visible:
			th._skip()
		elif s.phase == Session.Phase.RECAP and gs.recap.visible:
			if not _told_recap:
				## H6, the report: the round on the plate is the one just fought, and a war picked up again starts at the next
				_told_recap = true
				var played: int = gs.round_played()
				var pw: String = gs.pause_words()
				p.ok(played == s.world.round - 1 and pw.contains("Round %d's battles are already saved" % played) and pw.contains("start of round %d" % s.world.round),
					"H6: the pause over round %d's report: \"%s\"" % [played, pw])
			gs.recap.visible = false
			s.next_round()
		elif s.phase == Session.Phase.MANEUVER and s.is_human(s.planner):
			s.lock()
		await p.frames(1)
	await p.frames(10)
	## the last report's card and caption left up (as a report skipped mid-battle left them)
	var cin: Control = gs.cinema
	cin._card.visible = true
	cin._banner.visible = true
	cin._caption.text = "BORDER CLASHES"
	s.auto_deploy()
	if s.plan_step != "orders":
		s.begin_orders()
	gs.try_seal()
	await p.frames(1)
	if gs._modal != null:
		var anyway: Button = _button(gs._modal, "Seal anyway")
		if anyway != null:
			await _click(anyway)
	guard = 0
	while not (s.phase == Session.Phase.CINEMA and bool(cin.get("_active"))) and guard < 600:
		guard += 1
		await p.frames(1)
	p.ok(bool(cin.get("_active")) and int(cin.index) <= 0 and not cin._card.visible and (not cin._banner.visible or cin._caption.text != "BORDER CLASHES"),
		"H7: the next report opens under THE BATTLES with nothing of the last one showing (card %s, caption \"%s\")" % [str(cin._card.visible), cin._caption.text if cin._banner.visible else ""])
	await _snap("v28h_next_report")
	cin.skip()
	await p.frames(10)


# ------------------------------------------------------------------ the recording's silence

func _music() -> void:
	Audio.music("plan", 1.2)
	Audio.music("charge", 1.2)
	Audio.music("menu", 1.2)
	for tw in p.get_tree().get_processed_tweens():
		(tw as Tween).custom_step(5.0)
	var pl: AudioStreamPlayer = Audio._player_now
	p.ok(pl != null and pl.playing and Audio._current == "menu" and pl.volume_db > -20.0,
		"music: three changes inside one fade leave the last one playing, at its level (%s, %.1f dB)" % [Audio._take, pl.volume_db if pl else -99.0])
	pl.stop()
	Audio.music("menu", 1.2)
	p.ok(Audio._player_now != null and Audio._player_now.playing, "music: the same mood asked for over silence plays again")


# ------------------------------------------------------------------ §4, H11: words

func _words() -> void:
	var said: String = OrdersPanel.income_words({"lands": 3, "bloc": 1, "regions": 2, "capital": 2, "levee": 1, "cards": 0}, "Throne")
	p.ok(said.contains("connected 1: one for every six lands") and said.contains("levée 1: the people rally") and said.contains("(Throne)"),
		"§4: the recruits' sum says what \"connected\" and \"levée\" are, and which land is the capital")
	p.ok(BattleTheater.TIER_SAID.contains("? Dice"), "§4: a battle's \"Company dice\" says what it is on hover")
	var sr: Script = load("res://game/ui/service_record.gd")
	p.ok(str(sr.get_script_constant_map().get("NOT_MET", "")).contains("finished"),
		"H11: the Service Record says a commander counts once a war with them is finished (\"%s\")" % str(sr.get_script_constant_map().get("NOT_MET", "")))


# ------------------------------------------------------------------ helpers

func _button(root: Node, words: String) -> Button:
	if root == null:
		return null
	for c in root.find_children("*", "Button", true, false):
		if (c as Button).is_visible_in_tree() and (c as Button).text.contains(words):
			return c
	return null


func _shown(root: Node, nm: String) -> Label:
	for c in root.find_children(nm, "Label", true, false):
		if (c as Label).is_visible_in_tree():
			return c
	return null


func _click(c: Control, gap: int = 2) -> void:
	var vp: Viewport = p.get_viewport()
	var pos: Vector2 = vp.get_final_transform() * c.get_global_rect().get_center()
	var mv := InputEventMouseMotion.new()
	mv.position = pos
	mv.global_position = pos
	vp.push_input(mv)
	if gap > 0:
		await p.frames(gap)
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = pos
		e.global_position = pos
		vp.push_input(e)
		await p.frames(1)


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = p.get_viewport().get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR") + "/" + name + ".png")


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = pressed
		p.get_viewport().push_input(e)
		await p.frames(1)


func _until(cond: Callable, most: int) -> void:
	var guard := 0
	while not cond.call() and guard < most:
		guard += 1
		await p.frames(1)
