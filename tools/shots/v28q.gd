## v2.8.8, polish from the pitch book (the owner: "these are all good"), at 1440×900:
##   drag   pitch 2 (the first player's F4): an order dragged by the real mouse lights the lands it can be dropped on
##          and dims the rest, from the rules its drop obeys; a drop on a dim land makes no order and says why; a drop
##          on a lit one makes it; let go, the map is as it was
##   calls  pitch 3 (round 7's M7): on a real battle's call plate every call says what it leaves you with, one number
##          a button: PRESS ON its odds on the dial, the reserves theirs (and what home keeps), falling back the men
##          it brings home; each inside the plate
##   SHOT_DIR=/dir ./scripts/shot.sh v28q
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Style := preload("res://game/core/style.gd")
const OddsSaid := preload("res://game/ui/odds_said.gd")
const Combat := preload("res://engine/combat.gd")

const MAP := "res://maps/known24.json"
const WAR := "res://wars/20261209T112957-1796816431.json" ## (a first-time player's kept war; round 5, Pass at Keep, as v28j plays it)

var p
var main: Control
var gs: Control
var s: Node
var vp: Viewport


func run(probe) -> void:
	p = probe
	vp = p.get_viewport()
	Settings.data["speed"] = "normal"
	Settings.data["battles"] = "off"
	Settings.data["tips"] = true
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().size = Vector2i(1440, 900)
	await _war(4242)
	await _drag()
	await _calls()
	p.log("v28q probe done")


# ------------------------------------------------------------------ pitch 2: the lands a drag can reach

func _screen(id: String) -> Vector2:
	var b: Control = gs.board
	return vp.get_final_transform() * (b.get_global_transform_with_canvas() * b.anchor(id))


func _mouse(pos: Vector2, button: int = -1, pressed: bool = false) -> void:
	var e: InputEvent
	if button < 0:
		var mv := InputEventMouseMotion.new()
		mv.button_mask = MOUSE_BUTTON_MASK_LEFT
		e = mv
	else:
		var mb := InputEventMouseButton.new()
		mb.button_index = button
		mb.pressed = pressed
		e = mb
	e.position = pos
	e.global_position = pos
	vp.push_input(e)
	await p.frames(2)


func _press_and_drag(from: String, toward: Vector2) -> void:
	var a: Vector2 = _screen(from)
	await _mouse(a)
	await _mouse(a, MOUSE_BUTTON_LEFT, true)
	for k in [0.25, 0.5, 0.75, 1.0]:
		await _mouse(a.lerp(toward, k))


func _flags(id: String) -> int:
	var b: Control = gs.board
	var i: int = (b.art.order as Array).find(id)
	var img: Image = b.get("_state_img")
	return int(round(img.get_pixel(i, 0).a * 255.0)) if i >= 0 else -1


func _drag() -> void:
	s.auto_deploy()
	if s.plan_step != "orders":
		s.begin_orders()
	gs.select("")
	await p.frames(6)
	## a land of ours with a rival beside it, and a land far from it
	var from := ""
	var foe := ""
	for t in MapLib.player_territory_ids(s.world, "red"):
		for n in MapLib.neighbors(s.map, t):
			if from == "" and s.world.get_territory(n).owner not in ["red", "", "neutral"]:
				from = t
				foe = n
	var far := ""
	for t in s.map.territory_ids():
		if far == "" and str(t) != from and not s.map.is_adjacent(from, str(t)):
			far = str(t)
	s.world.get_territory(from).armies = 9
	s.changed.emit()
	await p.frames(6)
	var want := {}
	for n in MapLib.neighbors(s.map, from):
		if s.world.get_territory(n).owner != "red" or not s.map.maneuvers:
			want[n] = true
	var nm: String = s.hex_name(from)
	var packets0: int = s.sheet().packets.size()
	## pressed on the land and dragged over the far one, not yet let go
	await _press_and_drag(from, _screen(far))
	var b: Control = gs.board
	p.ok(b.drag_from == from and b.drag_reach == want,
		"pitch 2: dragging from %s, the lands it can be dropped on are its borders the rules let it reach (%s)" % [nm, ", ".join(want.keys().map(func(x): return s.hex_name(str(x))))])
	var lit_ok := true
	var dim_ok := true
	var lit := 0
	var dim := 0
	for id in b.art.order:
		var f: int = _flags(str(id))
		if want.has(id):
			lit_ok = lit_ok and (f & 1) != 0 and (f & 2) == 0
			lit += 1 if (f & 1) != 0 else 0
		elif str(id) != from:
			dim_ok = dim_ok and (f & 2) != 0 and (f & 1) == 0
			dim += 1 if (f & 2) != 0 else 0
	p.ok(lit_ok and lit == want.size(), "pitch 2: ...those %d glow on the map (the target flag the shader lights)" % lit)
	p.ok(dim_ok and dim == b.art.order.size() - want.size() - 1, "pitch 2: ...and the other %d lands dim, %s itself left as it is" % [dim, nm])
	await _snap("drag_lit")
	## let go over the far, dim land: no order, and the words say why
	await _mouse(_screen(far), MOUSE_BUTTON_LEFT, false)
	await p.frames(4)
	var toast: Label = _toast_label()
	p.ok(s.sheet().packets.size() == packets0 and toast != null and toast.text.contains("does not border"),
		"pitch 2: let go on %s (dim): no order, and the toast says why (\"%s\")" % [s.hex_name(far), toast.text if toast != null else "none"])
	var clear := true
	for id in b.art.order:
		var f2: int = _flags(str(id))
		clear = clear and ((f2 & 2) == 0 or b.dimmed.has(id)) and ((f2 & 1) == 0 or b.targets.has(id))
	p.ok(b.drag_from == "" and b.drag_reach.is_empty() and clear, "pitch 2: let go, the map is as it was (nothing lit or dimmed by the drag)")
	## and on a lit one: the order
	await _press_and_drag(from, _screen(foe))
	await _mouse(_screen(foe), MOUSE_BUTTON_LEFT, false)
	await p.frames(6)
	p.ok(s.packet_index(from, foe) >= 0, "pitch 2: let go on %s (lit): the attack is ordered" % s.hex_name(foe))
	if gs.order_card.visible:
		gs.order_card.visible = false
	## the regroup: its own roads (ports across the sea), own lands only
	p.ok(gs.drag_reach(from).size() == want.size(), "pitch 2: the screen's answer is the one the board drew (drag_reach)")


func _toast_label() -> Label:
	var tp = gs._toast_panel
	if tp == null or not is_instance_valid(tp) or tp.is_queued_for_deletion():
		return null
	return (tp as Node).get_child(0) as Label


# ------------------------------------------------------------------ pitch 3: every call's odds, on a real plate

func _calls() -> void:
	for k in ["music", "sfx", "ambience", "voices"]:
		Settings.data[k] = 0.0
	Settings.data["battles"] = "mine"
	Settings.data["roll_yourself"] = true
	Settings.data["calls_seen"] = 4
	var war: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(WAR))
	var d: Dictionary = war.duplicate(true)
	d["sheets"] = (d["sheets"] as Array).slice(0, 4)
	d["maneuvers"] = (d["maneuvers"] as Array).slice(0, 4)
	d["hashes"] = (d["hashes"] as Array).slice(0, 4)
	d.erase("winner")
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	main.queue_free()
	await p.frames(2)
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	main.continue_game()
	await p.frames(20)
	s = main.session
	gs = main.current
	var mine: Dictionary = {}
	for sh in war["sheets"][4]:
		if str(sh["playerId"]) == "red":
			mine = sh
	s.drafts.clear()
	s.set_cash(PackedStringArray(mine["cashSet"]))
	s.clear_placements()
	for t in mine["placements"]:
		s.add_place(str(t), int(mine["placements"][t]))
	var pk: Dictionary = mine["packets"][0]
	s.set_attack(str(pk["from"]), str(pk["to"]), int(pk["strength"]))
	gs.try_seal()
	await p.frames(2)
	if gs._modal != null and is_instance_valid(gs._modal):
		gs._modal.queue_free()
		gs._modal = null
		gs._seal()
	var th: Control = gs.theater
	var guard := 0
	while th._state != "call" and guard < 4000:
		guard += 1
		if gs.cinema.visible and not gs.cinema._waiting and not th.visible:
			gs.cinema.advance()
		if th.visible and th._state == "ready":
			th.press()
		await p.frames(1)
	p.ok(th._state == "call" and th._call_plate.visible, "pitch 3: his battle for Keep comes to a call (%d frames)" % guard)
	await p.frames(10)
	await _snap("calls")
	var pend: Dictionary = s.pending
	var a: int = int(pend.get("a", 0))
	var dd: int = int(pend.get("d", 0))
	var res: int = int(pend.get("reserves", 0))
	var refuge: String = str(pend.get("refuge", ""))
	var press: String = str(th.press_words)
	var dial: Control = th._dial ## (the battle's own dial, the war table's while the battle is up)
	p.ok(press != "" and str(dial.label) == "PRESS ON" and str(dial.sub) == press and press.ends_with("%") and press == press.to_upper(),
		"pitch 3: PRESS ON says its odds on the dial, in the card's form (\"%s\")" % str(dial.sub))
	p.ok(th._odds.text.contains("%d%% to take it" % int(press.get_slice(" ", 1).trim_suffix("%"))) or th._odds.text.contains("together"),
		"pitch 3: ...the same number as the plate's line (\"%s\")" % th._odds.text)
	var sw: float = Style.font("italic").get_string_size(press, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	p.ok(sw <= dial.size.x * 0.9, "pitch 3: ...and it fits on the dial (%.0f of %.0f px)" % [sw, dial.size.x])
	if refuge != "":
		p.ok(th._btn_fall.text == "↩ Fall back to %s · saves %d   (F)" % [s.hex_name(refuge), a], "pitch 3: Fall back says the men it brings home (\"%s\")" % th._btn_fall.text)
	else:
		p.ok(th._btn_fall.text.begins_with("Cut off"), "pitch 3: cut off, Fall back says so (\"%s\")" % th._btn_fall.text)
	if res <= 0:
		p.ok(th._btn_reserves.text == "No reserves at home", "pitch 3: no reserves at home, as before")
		## the same call with men at home who could come (as v28j stages its J2): the reserves' own words
		var from: String = str(pend.get("from", ""))
		if from == "":
			for t in MapLib.player_territory_ids(s.world, "red"):
				from = t if from == "" else from
		s.pending["reserves"] = 4
		s.pending["reserveFrom"] = [{"from": from, "n": 4}]
		th._ask()
		await p.frames(4)
		res = 4
	var pct: String = th._btn_reserves.text.get_slice("· ", 1).get_slice("%", 0)
	p.ok(th._btn_reserves.text.begins_with("⚑ Reserves  +%d from " % res) and pct.is_valid_int() and th._odds.text.contains("with the reserves: %s%%" % pct) and th._btn_reserves.tooltip_text.contains("keeps") and th._odds.text.contains("keeps"),
		"pitch 3: the reserves say their odds, the plate's, and what home keeps (\"%s\"; \"%s\")" % [th._btn_reserves.text, th._odds.text])
	await _snap("calls_reserves")
	## inside the plate, and the plate inside the window
	var plate: Rect2 = th._call_plate.get_global_rect()
	var inside := true
	for btn in [th._btn_fall, th._btn_reserves, th._btn_charge]:
		if (btn as Control).is_visible_in_tree():
			inside = inside and plate.grow(1.0).encloses((btn as Control).get_global_rect())
	p.ok(inside and Rect2(Vector2.ZERO, Vector2(1440, 900)).encloses(plate), "pitch 3: with the reserves on offer, every button inside the plate, the plate inside 1440×900 (%s)" % plate)
	p.log("the plate: \"%s\" | dial \"%s\" | \"%s\" | \"%s\"" % [th._odds.text, press, th._btn_reserves.text, th._btn_fall.text])


# ------------------------------------------------------------------ the war

func _war(seed: int) -> void:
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
