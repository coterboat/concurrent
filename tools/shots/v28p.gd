## v2.8.1, a first-time player's first hour (9 Dec 2026, docs/playtests/1209-ledger.md): what he misread or lost, as facts
## at 1440×900, each with the finding it answers (F-numbers are his report's).
##   plan    F1  the advisor's plan used in the reinforcement step stays there: the dial still says ORDERS, nothing is
##               sealed, and the log says the plan is on the sheet to be looked over
##   seal    F7  OK on an attack's card and then the dial, two real clicks a frame apart: the orders are sealed (or the
##               seal's own question is up), never neither
##   log     F8  a column's strength changed on its card is the number the log's "Attack ordered" line says, and
##               a land's tip says what the shield beside its count is
##   against F5  the order card names what it is against: the men in the field and the ones dug in
##   border  F4  "X does not border Y" names the lands Y does border, and a toast about the orders is gone when the
##               battles begin
##   cards   F6  with one card the turn-in and best-set buttons are out, and the turn-in says a set takes three
##   bubble  F13 a commander's words over the board drop under the pause's veil, and stand over the board again after
##   banner  F12 the phase's banner goes when the pointer comes onto it, and when the map is clicked
##   mark    F9  a fate mark on the map (the red cross) says what it is under the pointer
##   title   F9  the Marshal's Road stands above New War on the title, a war to continue or not
##   road    F15 a war that broke III's seal while II waits names II as next on the Road
##   dice    F11 Hurry rolls the dice for the order along the felt too
##   land    F14 while the land is laid out, the chart says so beside the 3D/2D chip; once it's up, it doesn't
##   SHOT_DIR=/dir ./scripts/shot.sh v28p
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const LastRound := preload("res://game/core/last_round.gd")
const PlanDialog := preload("res://game/ui/plan_dialog.gd")
const CardsDialog := preload("res://game/ui/cards_dialog.gd")
const TourScreen := preload("res://game/ui/tour_screen.gd")
const Tour := preload("res://game/tour/tour.gd")
const LandTip := preload("res://game/ui/land_tip.gd")

const MAP := "res://maps/known24.json"

var p
var main: Control
var gs: Control
var s: Node


func run(probe) -> void:
	p = probe
	Settings.data["speed"] = "normal"
	Settings.data["battles"] = "off"
	Settings.data["tips"] = true
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().size = Vector2i(1440, 900)
	Settings.data["map_land"] = true ## (the land for F14; the rest on the chart)
	await _war(4242)
	await _land()
	Settings.data["map_land"] = false
	await _plan()
	await _war(4243)
	await _orders()
	await _cards()
	await _bubble()
	await _banner()
	await _mark()
	await _road()
	await _dice()
	await _title()
	p.log("v28p probe done")


# ------------------------------------------------------------------ F14

func _land() -> void:
	## (the war has just begun: the land is laid out in the background, or already is on a fast machine)
	var lw: Label = gs.land_wait
	if gs.land_board.on and not gs.land.prepared:
		p.ok(lw.visible and lw.text.contains("Laying out the land"), "F14: while the land is laid out the chart says so beside the chip (\"%s\")" % lw.text)
	else:
		p.log("F14: the land was up before the probe looked (on=%s); only the after is checked" % str(gs.land_board.on))
	await _until(func(): return not gs.land_board.on or gs.land.prepared, 1800)
	await p.frames(3)
	p.ok(not lw.visible, "F14: once the land is up (or the chart is the view) the words are gone")


# ------------------------------------------------------------------ F1

func _plan() -> void:
	if s.plan_step != "reinforce":
		s.back_to_reinforce()
	await p.frames(6)
	var before: int = s.sheet().packets.size()
	gs.open_plan()
	await p.frames(10)
	var d: Control = null
	for c in gs.get_children():
		if c is PlanDialog:
			d = c
	var use: Button = _button(d, "Use this plan") if d != null else null
	p.ok(use != null, "F1: the advisor's plan opens with its Use this plan")
	if use == null:
		return
	await _click(use)
	await p.frames(10)
	var dial: String = str(gs.bar._dial.label)
	var line: bool = _lines("The advisor's plan is on your sheet") == 1
	p.ok(s.phase == Session.Phase.PLANNING and s.plan_step == "reinforce" and dial == "ORDERS",
		"F1: Use this plan in the reinforcement step leaves it there, the dial still ORDERS (\"%s\", step %s), so the next press goes to the orders, not the seal" % [dial, s.plan_step])
	p.ok(line and s.sheet().packets.size() >= before, "F1: the log says the plan is on the sheet (%d attacks on it), to look over before anything is sealed" % s.sheet().packets.size())
	await _snap("plan_used")
	## the dial pressed once more: the orders, still not sealed
	await _click(gs.bar._dial)
	await _until(func(): return s.plan_step == "orders" or gs._modal != null, 60)
	if gs._modal != null:
		await _key(KEY_ENTER) ## ("recruits still unplaced": the plan placed them, so this shouldn't be up; it's answered)
		await p.frames(6)
	p.ok(s.phase == Session.Phase.PLANNING and s.plan_step == "orders", "F1: ORDERS after the plan shows the orders, unsealed (step %s)" % s.plan_step)


# ------------------------------------------------------------------ F7, F8, F5, F4

func _ours_against() -> Array:
	for t in MapLib.player_territory_ids(s.world, "red"):
		for n in MapLib.neighbors(s.map, t):
			if s.world.get_territory(n).owner != "red":
				return [t, n]
	return []


func _orders() -> void:
	var pair: Array = _ours_against()
	var from: String = pair[0]
	var to: String = pair[1]
	var ts: Types.TerritoryState = s.world.get_territory(from)
	ts.armies = 12
	ts.garrison = 0
	var foe: Types.TerritoryState = s.world.get_territory(to)
	foe.garrison = maxi(foe.garrison, 2)
	s.auto_deploy()
	if s.plan_step != "orders":
		s.begin_orders()
	s.changed.emit()
	await p.frames(6)
	gs._on_click(from, MOUSE_BUTTON_LEFT)
	await p.frames(4)
	gs._on_click(to, MOUSE_BUTTON_LEFT)
	await p.frames(8)
	var idx: int = s.packet_index(from, to)
	p.ok(idx >= 0 and gs.order_card.visible, "the attack %s ➜ %s is ordered and its card open" % [s.hex_name(from), s.hex_name(to)])
	## F5: what it's against
	var against: Label = _shown(gs.order_card, "Against")
	p.ok(against != null and against.text.contains("dug in") and against.text.contains("in the field"),
		"F5: the card says what the odds are against, field and dug in (\"%s\")" % (against.text if against != null else ""))
	## F8 (the token): a land's tip says what the shield beside its count is
	var tip: Array = LandTip.lines(s, gs.board, to)
	p.ok(tip.any(func(l): return str(l).begins_with("The shield is the garrison")),
		"F8: the tip of %s, which has men dug in, says what the shield is" % s.hex_name(to))
	## F8: the strength changed on the card is the log's
	gs.order_card._set_strength(5)
	await p.frames(4)
	var said: String = gs.attack_line(from, to, 5)
	p.ok(_lines(said) == 1 and _lines("Attack ordered: %s ➜ %s with 12" % [s.hex_name(from), s.hex_name(to)]) == 0,
		"F8: lowered to 5 on the card, the log's line says \"%s\", and no line says another number" % said)
	await _snap("card_against")
	## F4: a land that doesn't border, dragged to
	var far := ""
	for t in s.map.territory_ids():
		if far == "" and str(t) != from and not s.map.is_adjacent(from, str(t)) and s.world.get_territory(str(t)).owner != "red":
			far = str(t)
	gs._on_drag(from, far)
	await p.frames(4)
	var toast: Label = _toast_label()
	p.ok(toast != null and toast.text.contains("does not border") and toast.text.contains("%s borders" % s.hex_name(from)),
		"F4: dragged to %s, the toast names the lands %s does border (\"%s\")" % [s.hex_name(far), s.hex_name(from), toast.text if toast != null else ""])
	await _snap("border_toast")
	## F7: OK on the card, and the dial a frame later: two real clicks
	gs._on_click(to, MOUSE_BUTTON_LEFT)
	await p.frames(6)
	var ok: Button = _button(gs.order_card, "OK")
	p.ok(ok != null and gs.order_card.visible, "F7: the card is open again, its OK on it")
	if ok == null:
		return
	await _click(ok, 0)
	await _click(gs.bar._dial, 0)
	await _until(func(): return s.phase != Session.Phase.PLANNING or gs._modal != null, 120)
	var asked: bool = gs._modal != null
	p.ok(s.phase != Session.Phase.PLANNING or asked,
		"F7: OK then the dial at once: the orders are sealed%s (phase %d)" % [" (the seal's own question is up first)" if asked else "", s.phase])
	if asked:
		await _key(KEY_ESCAPE)
		await p.frames(6)
		gs.try_seal()
		await p.frames(4)
		if gs._modal != null:
			## "Seal anyway" is the walk-in's other answer: find it
			var anyway: Button = _button(gs._modal, "Seal anyway")
			if anyway != null:
				await _click(anyway)
	await _until(func(): return s.phase != Session.Phase.PLANNING, 300)
	await p.frames(4)
	var t2: Label = _toast_label()
	p.ok(s.phase != Session.Phase.PLANNING and t2 == null, "F4: sealed, the battles begin with no toast about the orders left up")
	await _round_over()


func _round_over() -> void:
	## the battles, the report and the regroup, each passed as a player would, until our next orders
	var guard := 0
	while not (s.phase == Session.Phase.PLANNING and s.is_human(s.planner)) and guard < 3000:
		guard += 1
		if s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")):
			gs.cinema.skip()
		elif s.phase == Session.Phase.RECAP and gs.recap.visible:
			gs.recap.visible = false
			s.next_round()
		elif s.phase == Session.Phase.MANEUVER and s.is_human(s.planner):
			s.lock()
		await p.frames(1)
	await p.frames(20)


# ------------------------------------------------------------------ F6

func _cards() -> void:
	s.world.players["red"].cards = PackedStringArray(["sun"])
	s.changed.emit()
	gs.open_cards()
	await p.frames(10)
	var d: Control = null
	for c in gs.get_children():
		if c is CardsDialog:
			d = c
	p.ok(d != null, "F6: the cards open with one card in hand (phase %d, step %s)" % [s.phase, s.plan_step])
	if d == null:
		return
	var turn: Button = d._turn_in
	var best: Button = d._best
	p.ok(turn.disabled and turn.text.contains("A set takes 3 cards") and turn.text.contains("1"),
		"F6: with one card the turn-in is out and says why (\"%s\")" % turn.text)
	p.ok(best.disabled and best.tooltip_text != "", "F6: Pick the best set is out too, and its tooltip says why (\"%s\")" % best.tooltip_text)
	var sb: StyleBox = turn.get_theme_stylebox("disabled")
	p.ok(sb is StyleBoxFlat and (sb as StyleBoxFlat).bg_color.a < 0.2,
		"F6: an out button is drawn flat, not as a plate to press (its fill's alpha %.2f)" % ((sb as StyleBoxFlat).bg_color.a if sb is StyleBoxFlat else -1.0))
	await _snap("cards_one")
	d._close()
	await p.frames(6)


# ------------------------------------------------------------------ F13

func _bubble() -> void:
	var face: Control = null
	for pid in gs.roster.faces.keys():
		if str(pid) != "red" and face == null:
			face = gs.roster.faces[pid]
	if face == null:
		p.fail("F13: no rival's face in the roster")
		return
	face.bubbles = true
	face.say_text("The account is settled, Commander.", 30.0)
	await p.frames(4)
	var shown: bool = face._bubble.visible
	gs._confirm("Paused", "Your war is saved after every round.", [["Resume", func(): pass]])
	await p.frames(4)
	var hid: bool = not face._bubble.is_visible_in_tree()
	p.ok(shown and hid, "F13: a rival's words stand over the board, and are put away while the pause is up (shown %s, hidden under the pause %s)" % [str(shown), str(hid)])
	await _snap("bubble_paused")
	await _key(KEY_ESCAPE)
	await p.frames(4)
	p.ok(gs._modal == null and face._bubble.visible, "F13: the pause gone, the words (their time not up) stand over the board again")
	face.hush()


# ------------------------------------------------------------------ F12

func _banner() -> void:
	gs.phase_banner("ORDERS PHASE", "Choose where to strike.", true)
	await p.frames(4)
	var b: Control = gs._banner_node
	var pc: Control = b.get_child(0)
	await p.frames(6)
	await _move(pc.get_global_rect().get_center())
	await p.frames(3)
	p.log("banner at %s, the pointer at %s" % [str(pc.get_global_rect()) if is_instance_valid(pc) else "-", str(gs.get_global_mouse_position())])
	p.ok(not is_instance_valid(b) or b.has_meta("leaving"), "F12: the pointer coming onto the phase's banner sends it away")
	gs.phase_banner("ORDERS PHASE", "Choose where to strike.", true)
	await p.frames(4)
	var b2: Control = gs._banner_node
	var ours: String = MapLib.player_territory_ids(s.world, "red")[0]
	gs._on_click(ours, MOUSE_BUTTON_LEFT)
	await p.frames(3)
	p.ok(not is_instance_valid(b2) or b2.has_meta("leaving"), "F12: a click on the map sends it away too")
	gs.select("")


# ------------------------------------------------------------------ F9 (the marks)

func _mark() -> void:
	## the round just played: a column of ours thrown back draws its red cross; failing one, a hopeless attack makes one
	var fates: Array = gs.board.drawn_fates
	if fates.is_empty():
		var pair: Array = _ours_against()
		var foe: Types.TerritoryState = s.world.get_territory(pair[1])
		foe.armies = maxi(foe.armies, 20)
		foe.garrison = 6
		s.world.get_territory(pair[0]).armies = 4
		s.auto_deploy()
		if s.plan_step != "orders":
			s.begin_orders()
		s.set_attack(pair[0], pair[1], 1)
		s.lock()
		await _round_over()
		await p.frames(10)
		fates = gs.board.drawn_fates
	if fates.is_empty():
		p.fail("F9: no fate mark on the map to hover")
		return
	var f: Array = fates[0]
	var at: Vector2 = gs.board.get_global_transform() * (f[1] as Vector2)
	await _move(at)
	await p.frames(4)
	var words: String = LastRound.mark_words(str(f[0]))
	p.ok(gs._hover_tip.visible and gs._hover_label.text == words,
		"F9: the pointer on a %s mark shows what it is (\"%s\")" % [str(f[0]), gs._hover_label.text.get_slice("\n", 0)])
	await _snap("mark_tip")
	await _move(Vector2(4, 4))
	await p.frames(3)


# ------------------------------------------------------------------ F15

func _road() -> void:
	var ids: Array = []
	for x in Tour.postings_of(1):
		ids.append(str(x["id"]))
	if ids.size() < 3:
		p.fail("F15: the Road has fewer than three postings")
		return
	var t: Control = TourScreen.new()
	t.result = {"posting": ids[0], "name": "First Command", "medal": "bronze", "was": "", "next": ids[1], "best": "bronze",
		"won": true, "rounds": 6, "opened": [ids[2]], "tutorial": true}
	var line: String = t._result_line()
	var second: String = str(Tour.posting(ids[1]).get("name", ""))
	p.ok(line.contains("The seal is broken on %s" % str(Tour.posting(ids[2]).get("name", ""))) and line.contains("Next on the Road: %s." % second),
		"F15: III's seal broken while II waits, the header names II as next (\"%s\")" % line)
	t.result["next"] = ids[2]
	p.ok(not t._result_line().contains("Next on the Road"), "F15: and when the posting opened is the next one, it isn't said twice")
	t.free()


# ------------------------------------------------------------------ F11

func _dice() -> void:
	var dice = gs._draft_dice
	var spec := {"value": 4, "n": 9, "tint": Color.RED, "to": Vector2(0, 0.2), "drop": true}
	gs.draft_fast = false
	gs.draft_hurried()
	var slow: float = dice.throw([spec])
	gs.draft_fast = true
	gs.draft_hurried()
	var fast: float = dice.throw([spec])
	dice.clear()
	gs.draft_fast = false
	gs.draft_hurried()
	p.ok(fast < slow * 0.5, "F11: under Hurry the dice for the order come to rest in %.1f s, not %.1f s" % [fast, slow])


# ------------------------------------------------------------------ F9 (the title)

func _title() -> void:
	main.show_title()
	await p.frames(20)
	var t: Control = main.current
	var road: Button = t.road_button
	var war: Button = _button(t, "New War")
	var cont: Button = _button(t, "Continue")
	p.ok(road != null and war != null and road.get_parent() == war.get_parent() and road.get_index() < war.get_index(),
		"F9: the Marshal's Road stands above New War on the title (%s)" % ("a war to continue" if cont != null else "no war to continue"))
	await _snap("title")


# ------------------------------------------------------------------ helpers

func _war(seed: int) -> void:
	await _until(func(): return s == null or not is_instance_valid(s) or s.phase != Session.Phase.RESOLVING, 120)
	var cfg := {"map": MAP, "seed": seed, "length": "standard", "timer": 0, "deal": "random", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"},
		{"id": "green", "name": "Governor Quill", "kind": "ai", "ai": "quill", "portrait": "quill"}]}
	main.start_game(cfg)
	await p.frames(10)
	s = main.session
	gs = main.current
	await _until(func(): return gs._seating_now() or s.phase == Session.Phase.PLANNING, 300)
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


func _toast_label() -> Label:
	var tp = gs._toast_panel
	if tp == null or not is_instance_valid(tp) or tp.is_queued_for_deletion():
		return null
	return (tp as Node).get_child(0) as Label


func _lines(words: String) -> int:
	var n := 0
	for l in gs.log_lines:
		if str(l[0]).contains(words):
			n += 1
	return n


func _move(at: Vector2) -> void:
	## a hand moving the pointer there (relative: it moved, as the engine's own re-sends of a resting pointer don't)
	var vp: Viewport = p.get_viewport()
	var pos: Vector2 = vp.get_final_transform() * at
	var mv := InputEventMouseMotion.new()
	mv.position = pos
	mv.global_position = pos
	mv.relative = Vector2(6, 3)
	vp.push_input(mv)
	await p.frames(1)


func _click(c: Control, gap: int = 2) -> void:
	## a real click at the middle of it, through the window, as a player's (gap: frames between the pointer
	## coming onto it and the press; 0 is xdotool's jump and press)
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
