## v2.7 (the first lane) for every war, not only the tutorial: a first battle he can read, an order card that
## leads with what matters, and a board that isn't wearing five marks a land before a shot is fired. The
## fresh-eyes walk of Dad's first hour (25 Nov 2026) found the battle's rule in the smallest type on the screen,
## the card saying eight things with "Wold keeps 1 at home" at 15 px among them, and sword plates on four lands
## in round 1 with a capital reading a big "0" with four men in it. A Standard war on the Known World, Dad
## against Oren and Quill, at 1440×900, at Large text, and on a 1366×768 laptop, as facts:
## - round 1's recruits: a sword plate on no land but the capital; no land shows a big 0 over men who stay
##   home (their shield is on the token's face); never more than four marks on a land of his;
## - the orders: a plate only where his sheet marches out (and the capital); the card leads with how many go,
##   what stays home (19 px, 15 or more on the laptop) and the odds, the rest under More, opened and shut by
##   a click, the card whole on the screen and its buttons at least 30 px tall;
## - his battle: the rule in one plain line at 15 px or more on every screen, clear of the odds bar, the
##   formula in its tooltip and the edge in ? Dice; Fortune's plate, offered on a long shot, says so, doesn't
##   shine, and says what Fortune is.
## The pre-walk of 26 Nov added: the card's odds word is its number's ("TOSS-UP 70%" read like a contradiction, and
## "LOCK" isn't his word), the odds under More with their numbers; Fortune says "dear" only for a real loss, and isn't
## offered at all while the battle is still his (90% or more after the exchange).
##   SHOT_DIR=/dir ./scripts/shot.sh v27f
extends RefCounted

const Session := preload("res://game/core/session.gd")
const MapLib := preload("res://engine/map.gd")
const Types := preload("res://engine/types.gd")
const Income := preload("res://engine/income.gd")
const Combat := preload("res://engine/combat.gd")
const Theater := preload("res://game/ui/battle_theater.gd")

const SCREENS := [
	[Vector2i(1440, 900), 1.0, "1440"],
	[Vector2i(1440, 900), 1.15, "1440_Large"],
	[Vector2i(1366, 705), 1.15, "laptop"],
]
const LEAST_PX := 15.0 ## the battle's rule and the card's home line, in the screen's own pixels
const CHIP_PX := 30.0 ## v2.6's least for a chip

var p
var main: Control
var gs: Control
var s: Node


func run(probe) -> void:
	p = probe
	Settings.data["speed"] = "fast"
	Settings.data["battles"] = "mine"
	Settings.data["roll_yourself"] = true
	Settings.data["dice_help_seen"] = 2
	Settings.data["ceilings"] = true
	Settings.data["shields"] = "ranked"
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().min_size = Vector2i(200, 200)
	main.start_game({"map": "res://maps/known24.json", "seed": 2727, "length": "standard", "timer": 0, "deal": "random", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"},
		{"id": "green", "name": "Governor Quill", "kind": "ai", "ai": "quill", "portrait": "quill"}]})
	await p.frames(10)
	s = main.session
	gs = main.current
	await _deploy()
	await _recruits()
	await _orders()
	await _battle()
	await _on(SCREENS[0])
	p.log("v27f probe done")


func _deploy() -> void:
	await _until(func(): return gs._seating_now() or s.phase == Session.Phase.OPENING, 300)
	if gs._seating_now():
		gs._seat_skip()
	await _until(func(): return s.phase == Session.Phase.OPENING and not gs._seating_now(), 900)
	await p.frames(20)
	s.auto_deploy()
	await p.frames(4)
	gs.primary_action()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.plan_step == "reinforce", 1800)
	await p.frames(40)


func _recruits() -> void:
	## round 1, before a shot is fired
	var b: Control = gs.board
	var cap: String = MapLib.capital_of(s.world, s.map, "red")
	await _measure_marks("round 1's recruits", "recruits", cap, {})
	s.auto_deploy()
	await p.frames(6)
	await _measure_marks("round 1's recruits, placed", "recruits_placed", cap, {})
	gs.primary_action() ## ORDERS
	await _until(func(): return s.plan_step == "orders", 120)
	await p.frames(10)
	p.ok(b.drawn_threats.keys().all(func(t): return str(t) == cap), "the orders, nothing ordered: a sword plate on no land but the capital (%s)" % str(b.drawn_threats))


func _measure_marks(step: String, key: String, cap: String, sent: Dictionary) -> void:
	var b: Control = gs.board
	var worst := 0
	var worst_land := ""
	var zeros: Array = []
	for sc in SCREENS:
		await _on(sc)
		gs._refresh()
		await p.frames(4)
		await _snap("v27f_%s_%s" % [key, sc[2]])
	for t in MapLib.player_territory_ids(s.world, "red"):
		var ts: Types.TerritoryState = b.world.get_territory(t)
		var split: Array = Income.home_split(ts)
		var n := 0
		if int(split[0]) > 0:
			n += 1 ## the number
		if int(split[1]) > 0 or ts.garrison > 0:
			n += 1 ## the shield (on its shoulder or its face)
		if int(b.placements.get(t, 0)) > 0:
			n += 1 ## +N
		if b.drawn_threats.has(t):
			n += 1 ## the sword plate
		if b.drawn_crowns.has(t):
			n += 1 ## the crown
		if n > worst:
			worst = n
			worst_land = t
		if int(split[0]) == 0 and int(split[1]) > 0 and not b.drawn_home_face.has(t) and not sent.has(t):
			## (v2.8.7, M1: a land whose columns are leaving keeps its "0 can march" on the disc and the garrison on
			## its shoulder, as before the order: the shield on the face read as a different number. v28m holds it)
			zeros.append(t)
	p.ok(b.drawn_threats.keys().all(func(t): return str(t) == cap or sent.has(str(t))),
		"%s: a sword plate only on the capital%s (%s)" % [step, " and the lands the sheet marches out of" if not sent.is_empty() else "", str(b.drawn_threats)])
	p.ok(zeros.is_empty(), "%s: no land reads a big 0 over men who stay home: their shield is on its face (%d such lands: %s)" % [step, b.drawn_home_face.size(), str(b.drawn_home_face.keys())])
	p.ok(worst <= 4, "%s: at most four marks on a land of his (the most: %d, on %s)" % [step, worst, s.hex_name(worst_land) if worst_land != "" else "none"])


func _orders() -> void:
	## an attack from his strongest land on its weakest enemy neighbour, by clicks
	var from := ""
	var to := ""
	var best := -1
	for t in MapLib.player_territory_ids(s.world, "red"):
		var mx: int = s.max_send(t)
		if mx < 2:
			continue
		for n in MapLib.neighbors(s.map, t):
			var o: String = s.world.get_territory(n).owner
			if o != "red" and o != Types.UNOCCUPIED and o != "neutral" and mx > best:
				best = mx
				from = t
				to = n
	if from == "":
		p.fail("no land of his could attack")
		return
	gs.select("")
	await _click_land(from)
	await p.frames(3)
	await _click_land(to)
	await p.frames(8)
	var card: Control = gs.order_card
	p.ok(card.visible and s.packet_index(from, to) >= 0, "the order %s ➜ %s opens its card" % [s.hex_name(from), s.hex_name(to)])
	var cap: String = MapLib.capital_of(s.world, s.map, "red")
	await _measure_marks("the orders, %s marching" % s.hex_name(from), "orders", cap, {from: true})
	for sc in SCREENS:
		await _on(sc)
		card.rebuild()
		await p.frames(4)
		var vp: Viewport = main.get_viewport()
		var k: float = vp.get_final_transform().get_scale().y
		var vis: Rect2 = vp.get_visible_rect()
		var line: Label = card.get("_home_line")
		var more: Button = card.find_child("More", true, false)
		var mb: Control = card.get("_more_box")
		var px: float = line.get_theme_font_size("font_size") * k if line != null else 0.0
		var short: Array = []
		for c in card.find_children("*", "Button", true, false):
			var bt: Button = c
			if bt.is_visible_in_tree() and bt.get_global_rect().size.y * k < CHIP_PX:
				short.append("'%s' %.0f" % [bt.text, bt.get_global_rect().size.y * k])
		var rows: Array = []
		for c in (card.get("_box") as Control).get_children():
			if c is Control and (c as Control).visible:
				rows.append(c)
		p.ok(line != null and line.text.contains("keeps") and line.text.contains("at home") and px >= LEAST_PX and rows.find(line) <= 3,
			"%s: the card's third line is what goes and what stays, at %.1f px (\"%s\")" % [sc[2], px, line.text if line else ""])
		p.ok(more != null and mb != null and not mb.visible and vis.encloses(card.get_global_rect()) and short.is_empty(),
			"%s: the rest folded under More, the card whole on the screen %s, every button 30 px or more%s" % [sc[2], str(Rect2i(card.get_global_rect())), "" if short.is_empty() else " (" + ", ".join(short) + ")"])
		var agree: Array = _odds_agree(card)
		p.ok(bool(agree[0]), "%s: the card's odds word is its number's (\"%s\": a toss-up only 40 to 60, near certain 95 and over, never \"lock\")" % [sc[2], agree[1]])
		await _snap("v27f_card_%s" % sc[2])
		if sc[2] == "laptop":
			await _click(more)
			await p.frames(4)
			mb = card.get("_more_box")
			var words: Array = mb.find_children("*", "Label", true, false).map(func(l): return (l as Label).text) if mb != null else []
			p.ok(mb != null and mb.visible and " / ".join(words).contains("If it turns") and vis.encloses(card.get_global_rect()),
				"laptop: More opens the rest (%s), and the card stays on the screen %s" % [" / ".join(words), str(Rect2i(card.get_global_rect()))])
			## the folded odds say their number too, and their word is the number's
			var folded: Array = words.filter(func(w): return str(w).begins_with("If they reinforce") or str(w).begins_with("With the"))
			var fold_ok: bool = folded.all(func(w): return _band_of_text(str(w)))
			p.ok(fold_ok and not " / ".join(words).to_lower().contains("lock"), "laptop: the odds under More are word and number, agreeing (%s)" % " / ".join(folded))
			await _snap("v27f_card_more_laptop")
			await _click(card.find_child("More", true, false))
			await p.frames(4)
			p.ok(not (card.get("_more_box") as Control).visible, "laptop: and again shuts it (it stays as left for the session)")
	gs.order_done()
	await p.frames(4)


func _battle() -> void:
	## his battle: the rule in one plain line, and Fortune's plate on a long shot
	gs.primary_action() ## SEAL
	var th: Control = gs.theater
	await _until(func(): return th.visible and str(th._state) == "ready" and th._human, 4000)
	if not th.visible:
		p.fail("no battle of his opened")
		return
	await p.frames(30)
	var line: Label = th.get("_score")
	for sc in SCREENS:
		await _on(sc)
		await p.frames(6)
		var vp: Viewport = main.get_viewport()
		var k: float = vp.get_final_transform().get_scale().y
		var vis: Rect2 = vp.get_visible_rect()
		var px: float = line.get_theme_font_size("font_size") * k
		var bar_r: Rect2 = (th.get("_odds_bar") as Control).get_global_rect()
		var plain: bool = line.text in [Theater.plain_rule(false, false, true, false), Theater.plain_rule(false, false, true, true), Theater.plain_rule(true, false, true, false), Theater.plain_rule(true, false, true, true)]
		var text_w: float = line.get_theme_font("font").get_string_size(line.text, HORIZONTAL_ALIGNMENT_LEFT, -1, line.get_theme_font_size("font_size")).x
		var r: Rect2 = line.get_global_rect()
		var inner := Rect2(r.get_center().x - text_w * 0.5, r.position.y, text_w, r.size.y)
		p.ok(plain and px >= LEAST_PX and vis.encloses(inner) and not inner.grow(-1.0).intersects(bar_r.grow(-1.0)) and line.tooltip_text.contains("pips × 5"),
			"%s: the battle explains itself in one plain line at %.1f px, clear of the odds bar, the formula in its tooltip (\"%s\")" % [sc[2], px, line.text])
		if th._melee:
			## a storm on several fronts keeps its reason under the bar (who still fights on how many fronts, against
			## how many: probe v24b), at 17 design px, its words ending above the rule line
			var edge: String = th._odds_bar.edge
			var epx: float = 17.0 * k
			var edge_bottom: float = bar_r.position.y + 54.0 + 5.0
			p.ok(edge.contains("against") and edge.contains("front") and epx >= LEAST_PX and edge_bottom < inner.position.y,
				"%s: the storm's reason under the odds at %.1f px, above the rule line (\"%s\")" % [sc[2], epx, edge])
		await _snap("v27f_battle_%s" % sc[2])
	var help_now: Label = th.get("_help_now")
	p.ok(help_now != null and help_now.text.contains("against"), "the battle's edge is in ? Dice now (\"%s\")" % (help_now.text if help_now else ""))
	## Fortune's plate on a long shot: his last man against three, as the walk found it (the plate is staged
	## here; the engine's offer is the same call: tests and v23 meet the real one)
	var saved: Dictionary = session_pending()
	var state0: String = str(th._state)
	s.pending = {"fortune": true, "side": "a", "a0": 1, "d0": 3, "a": 0, "d": 3, "ended": true, "chooser": "red", "attacker": "red", "fortunes": 1, "reserves": 0, "refuge": "", "key": "probe", "rolls": 0, "front": 0}
	th._ask()
	await p.frames(10)
	var btn: Button = th._btn_fortune
	p.ok(th._odds.text.contains("still a long shot") and btn.visible and btn.modulate.a < 0.9 and btn.text.contains("anyway") and th._hint.visible and th._hint.text.contains("once a battle"),
		"Fortune offered on a long shot: the plate says so, the button doesn't shine, and it says what Fortune is (\"%s\" / \"%s\" / \"%s\")" % [th._odds.text, btn.text, th._hint.text])
	await _on(SCREENS[2])
	await p.frames(4)
	await _snap("v27f_fortune_long_shot_laptop")
	## ...and on a battle still worth throwing for, it shines
	s.pending["a0"] = 3
	s.pending["d0"] = 2
	th._ask()
	await p.frames(6)
	p.ok(not th._odds.text.contains("long shot") and btn.modulate.a > 0.99 and btn.text.contains("Fortune"), "Fortune offered on a battle worth it: it shines (\"%s\")" % th._odds.text)
	## ...says "dear" only for a real loss (the pre-walk of 26 Nov: "cost you dear: 99% → 96%"): a defender's exchange
	## that costs him a few points, still under 90%
	var small: Array = _small_loss()
	if small.is_empty():
		p.fail("no defender's exchange costs under 10 points and leaves him under 90% (the search found none)")
	else:
		s.pending = {"fortune": true, "side": "d", "a0": small[0], "d0": small[1], "a": small[0], "d": small[1] - 1, "ended": false, "chooser": "red", "attacker": "blue", "fortunes": 1, "reserves": 0, "refuge": "", "key": "probe", "rolls": 0, "front": 0}
		th._ask()
		p.ok(btn.visible and th._odds.text.begins_with("That exchange cost you:") and not th._odds.text.contains("dear"),
			"a defender's exchange that cost a few points (%d against %d, one man lost): offered, and not \"dear\" (\"%s\")" % [small[0], small[1], th._odds.text])
	## ...and isn't offered at all while the battle is still his (90% or more after the exchange): nothing is asked,
	## the exchange stands by itself, the favour kept. (Read at once: a frame later the battle would answer the
	## staged pause, which isn't the session's)
	var kept0: int = int(th.fortune_kept)
	s.pending = {"fortune": true, "side": "d", "a0": 2, "d0": 9, "a": 2, "d": 8, "ended": false, "chooser": "red", "attacker": "blue", "fortunes": 1, "reserves": 0, "refuge": "", "key": "probe", "rolls": 0, "front": 0}
	th._ask()
	var after: float = float(th.fortune_after)
	p.ok(after >= Theater.STILL_SAFE and not btn.visible and not th._call_plate.visible and bool(th._quiet) and int(th.fortune_kept) == kept0 + 1,
		"an exchange that leaves the battle still his (%d%% after it): no Fortune offered (button %s), no plate (%s), it stands by itself (%s, kept %d)" % [int(round(after * 100.0)), str(btn.visible), str(th._call_plate.visible), str(th._quiet), int(th.fortune_kept) - kept0])
	th._quiet = false
	th._call_plate.visible = false
	th._fortune_ask = false
	th._state = state0
	s.pending = saved
	th._skip()
	await _until(func(): return not th.visible, 300)


func session_pending() -> Dictionary:
	return (s.pending as Dictionary).duplicate(true)


func _band(n: int) -> String:
	## the word a number reads as: a toss-up 40 to 60, near certain 95 and over, likely between, unlikely 15 to 39, a
	## long shot under 15 (written out here, apart from game/ui/odds_said.gd, so the probe checks it)
	return "near certain" if n >= 95 else ("likely" if n > 60 else ("toss-up" if n >= 40 else ("unlikely" if n >= 15 else "long shot")))


func _odds_agree(card: Control) -> Array:
	var ow: Label = card.get("_odds_word")
	var op: Label = card.get("_odds_pct")
	if ow == null or op == null:
		return [false, "no odds on the card"]
	var w: String = ow.text.to_lower()
	return [w == _band(int(op.text.trim_suffix("%"))) and not w.contains("lock"), "%s %s" % [ow.text, op.text]]


func _band_of_text(line: String) -> bool:
	## "If they reinforce fully (6): unlikely, 30%"
	var m: RegExMatch = RegEx.create_from_string(": ([a-z -]+), (\\d+)%").search(line)
	return m != null and m.get_string(1) == _band(int(m.get_string(2)))


func _small_loss() -> Array:
	## a defender's exchange (one man lost) that costs him under 9 points and leaves him under 90%, at this battle's
	## ground: [attackers, defenders before]
	var th: Control = gs.theater
	var bonus: int = int(th._fort_bonus())
	for d in range(2, 16):
		for a in range(1, 16):
			var before: float = 1.0 - Combat.capture_rate(a, d, Combat.MODE_VOLLEYS, bonus)
			var after: float = 1.0 - Combat.capture_rate(a, d - 1, Combat.MODE_VOLLEYS, bonus)
			if after < Theater.STILL_SAFE and before >= Theater.LONG_SHOT and before - after < 0.09:
				return [a, d]
	return []


# ------------------------------------------------------------------ the screens and the hand

func _on(sc: Array) -> void:
	var win: Window = p.get_window()
	var size: Vector2i = sc[0]
	if win.size != size or absf(win.content_scale_factor - float(sc[1])) > 0.001:
		win.mode = Window.MODE_WINDOWED
		win.size = size
		Settings.data["ui_scale"] = sc[1]
		Settings.apply()
		await p.frames(10)


func _click_land(id: String) -> void:
	var b: Control = gs.board
	var vp: Viewport = p.get_viewport()
	var pos: Vector2 = vp.get_final_transform() * (b.get_global_transform_with_canvas() * b.anchor(id))
	await _push_click(pos)


func _click(c: Control) -> void:
	if c == null:
		p.fail("a button to click was missing")
		return
	var vp: Viewport = p.get_viewport()
	await _push_click(vp.get_final_transform() * c.get_global_rect().get_center())


func _push_click(pos: Vector2) -> void:
	var vp: Viewport = p.get_viewport()
	var mv := InputEventMouseMotion.new()
	mv.position = pos
	mv.global_position = pos
	vp.push_input(mv)
	await p.frames(2)
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = pos
		e.global_position = pos
		vp.push_input(e)
		await p.frames(1)


func _until(cond: Callable, most: int) -> void:
	var guard := 0
	while not cond.call() and guard < most:
		guard += 1
		await p.frames(1)


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = p.get_viewport().get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR") + "/" + name + ".png")
	p.log("shot " + name)
