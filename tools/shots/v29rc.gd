## v2.9.3, the release-candidate run: what this run's fresh players tripped on in the exported game, each as a fact, at
## 1440×900 and at Large text:
##   chip     the advisor's plan chip, held down by a real press, is parchment with its words in ink (it was a blank dark
##            outline: the Capital-war player's finding 4)
##   melee    the line under a melee's title stands between the faces, clear of a second face on the left, at 14 px or
##            more (it ran under Captain Oren's: "…rmies storm it at once")
##   regroup  after round 1's battles the plate says "Round 1 of 8" over the regroup, and the pause says a war left here
##            comes back to this regroup (it said ROUND 2 over round 1's regroup)
##   claim    the tip of a land under the pointer, claimed while it is up, no longer says it is empty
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
	for sc in SCALES:
		await _scale(sc)
		await _war(str(sc[1]))
	await _scale(SCALES[0])
	await _claim()
	p.log("v29rc probe done")


func _skip_words() -> void:
	var all: String = BattleControls.AUTO_SAID + " | " + BattleControls.SKIP_HINT
	p.ok(not all.contains("settles the rest of the round") and not all.contains("settles all the rest") and BattleControls.SKIP_HINT.contains("on the map")
		and BattleControls.AUTO_SAID.contains("play out on the map"),
		"skip: Skip battles says the fights still left play out on the map (\"%s\")" % BattleControls.SKIP_HINT)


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
	await _chip(at)
	await _melee_words(at)
	await _regroup(at)


func _claim() -> void:
	## the lands claimed in turn: the pointer on the advisor's pick, its tip up, then the pick claimed under it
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
	var land: String = s.draft_pick_for("red")
	if land == "":
		p.ok(false, "claim: the claiming reached the player's turn")
		return
	var at: Vector2 = gs.get_global_transform() * gs.board.anchor(land)
	for i in 3:
		await _motion(at + Vector2(i, 0))
	await _until(func(): return gs._hover_tip.visible, 120)
	var before: String = gs._hover_label.text
	gs.draft_advise()
	await p.frames(12)
	var after: String = gs._hover_label.text
	await _snap("v29rc_claim")
	var empty_line := func(t: String) -> bool: return Array(t.split("\n")).any(func(l): return str(l).strip_edges() == "Empty" or str(l).begins_with("%s is empty" % s.hex_name(land)))
	p.ok(empty_line.call(before) and gs._hover_tip.visible and not empty_line.call(after) and after.contains("Dad ·") and str(s.world.get_territory(land).owner) == "red",
		"claim: %s's tip said \"%s\" under the pointer; claimed, it says \"%s\"" % [s.hex_name(land), before.replace("\n", " / "), after.replace("\n", " / ")])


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
