## v2.9g THE GAZETTE: the front page over the round's report, at 1440×900. Real rounds sealed and fought; each round's
## story (history[-1]["story"], engine/story.gd, which the page is picked from) is set to a chosen moment while its
## battles play, so the page each report brings is known. The page comes from the report's own hook (game_screen.gd
## `_on_phase`, RECAP), never called here.
##   walkin   a walk-in into Dad's land: the page is up over the report, its headline names the land, its copy is the
##            moment's sentence, the plate is drawn (no engraving accepted), and it is gone after its hold (wall clock)
##            with the report still up; then Space goes on with the report as ever
##   quiet    a round with no moment prints nothing
##   capital  Dad's capital taken, at Large text, the round after a quiet one: the page fits the screen; one key puts it
##            away and does nothing else (the report stays)
##   broken   a claim broken the round after a page (the war's own news prints anyway); one click puts it away, and the
##            click doesn't go on with the report
##   after    a walk-in the round after a page: it waits (no page)
##   off      the Gazette off in Settings: nothing; the tutorial's war: nothing
##   settings at Large text the settings panel, its Gazette row in, still fits: the row and Done on the screen
##   SHOT_DIR=/dir ./scripts/shot.sh v29g
extends RefCounted

const Session := preload("res://game/core/session.gd")
const MapLib := preload("res://engine/map.gd")
const Gazette := preload("res://game/core/gazette.gd")
const GazettePage := preload("res://game/ui/gazette_page.gd")

const MAP := "res://maps/known24.json"

var p
var main: Control
var gs: Control
var s: Node


func run(probe) -> void:
	p = probe
	Settings.data["speed"] = "normal"
	Settings.data["battles"] = "off"
	Settings.data["tips"] = false
	Settings.data["gazette"] = true
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().size = Vector2i(1440, 900)
	await _war(2929)
	await _walkin()
	await _quiet()
	await _capital_large()
	await _broken_click()
	await _after_page()
	await _off()
	await _settings_large()
	p.log("v29g probe done")


# ------------------------------------------------------------------ the rounds

func _round(story: Array) -> void:
	## seal the round as it stands (recruits placed, no attacks); while its battles play, its story is the one given
	s.auto_deploy()
	if s.plan_step != "orders":
		s.begin_orders()
	s.lock()
	await _until(func(): return s.phase == Session.Phase.CINEMA, 2400)
	s.history[-1]["story"] = story
	await _until(func(): return bool(gs.cinema.get("_active")), 600)
	gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.RECAP, 900)


func _next() -> void:
	## on from the report to the next round's planning (a page still up is put away first)
	var g: Node = _page()
	if g != null:
		g.leave()
		await _until(func(): return _page() == null, 120)
	if s.phase == Session.Phase.RECAP:
		gs.recap.continue_pressed.emit()
	await _until(func(): return s.phase == Session.Phase.MANEUVER or s.phase == Session.Phase.PLANNING, 900)
	Audio.skip_voice()
	if s.phase == Session.Phase.MANEUVER:
		s.lock()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 900)
	await p.frames(10)


func _page() -> Node:
	var g: Node = gs.get_node_or_null("Gazette")
	return g if g != null and is_instance_valid(g) and not g.is_queued_for_deletion() and bool(g.up()) else null


func _mine(skip: Array = []) -> String:
	## a land of Dad's, not his capital
	for t in MapLib.player_territory_ids(s.world, "red"):
		if not skip.has(t) and str(t) != str(s.world.players["red"].capital):
			return str(t)
	return ""


func _capital() -> String:
	var c: String = str(s.world.players["red"].capital)
	return c if c != "" else _mine()


func _walkin() -> void:
	var land: String = _mine()
	var fact := {"kind": "walkin", "by": "blue", "from": "red", "land": land, "n": 5}
	await _round([fact])
	var t0 := Time.get_ticks_msec()
	await _until(func(): return _page() != null, 60)
	var g: Node = _page()
	p.ok(g != null, "walkin: the report brings a front page (round %d)" % (s.world.round - 1))
	if g == null:
		return
	await p.secs(0.3)
	p.steady(true, 0.25)
	await p.frames(2)
	await _snap("01_walkin")
	var head: String = g.headline_label.text
	var copy0: String = (g.copy_labels[0] as Label).text if not g.copy_labels.is_empty() else ""
	p.ok(head.contains(s.hex_name(land)), "walkin: the headline names the land: \"%s\" (%s)" % [head, s.hex_name(land)])
	p.ok(copy0 == "Dad marched out of %s, and Grand Marshal Varek marched in with 5." % s.hex_name(land), "walkin: its copy is the moment's sentence: \"%s\"" % copy0)
	p.ok(g.copy_labels.size() == 2, "walkin: two lines of copy (\"%s\")" % ((g.copy_labels[1] as Label).text if g.copy_labels.size() > 1 else ""))
	p.ok(g.plate is TextureRect and str((g.plate as TextureRect).texture.resource_path).contains("plate_walkin"), "walkin: the page carries the open door's engraving (v2.11: it was an empty plate with %s written in it)" % s.hex_name(land))
	p.ok(gs.recap.visible and s.phase == Session.Phase.RECAP, "walkin: the round's report is up under it")
	var mast: Array = g.find_children("*", "Label", true, false).filter(func(l): return (l as Label).text == Gazette.MASTHEAD)
	var date: Array = g.find_children("*", "Label", true, false).filter(func(l): return (l as Label).text.begins_with("ROUND %d OF" % (s.world.round - 1)))
	p.ok(mast.size() == 1 and date.size() == 1, "walkin: the masthead, and the round for a dateline (%s)" % ((date[0] as Label).text if not date.is_empty() else "none"))
	p.steady(false)
	## gone after its hold, by the wall clock, with the report still up
	await _until(func(): return _page() == null, 2000)
	var held: float = float(g.left_after) if is_instance_valid(g) else (Time.get_ticks_msec() - t0) / 1000.0
	p.ok(_page() == null and held >= Gazette.HOLD_SECS * 0.9 and held < Gazette.HOLD_SECS + 3.0, "walkin: gone after its hold (up %.1f s of the wall clock, from its first frame; it holds %.1f)" % [held, Gazette.HOLD_SECS])
	await p.secs(0.6)
	p.ok(gs.get_node_or_null("Gazette") == null and gs.recap.visible and s.phase == Session.Phase.RECAP, "walkin: ...and the report is still up, waiting for Continue")
	## then the report's key goes on with the report, as ever
	await _key(KEY_SPACE)
	await _until(func(): return s.phase != Session.Phase.RECAP, 120)
	p.ok(s.phase != Session.Phase.RECAP, "walkin: with the page gone, Space goes on with the report as before")
	await _next()


func _quiet() -> void:
	await _round([{"kind": "took", "by": "blue", "from": "green", "land": _mine(), "n": 3}])
	await p.secs(0.8)
	p.ok(_page() == null and gs.get_node_or_null("Gazette") == null, "quiet: a round with no moment prints nothing")
	await _next()


func _capital_large() -> void:
	Settings.set_value("ui_scale", Settings.UI_SCALE_MAX)
	await p.frames(10)
	var cap: String = _capital()
	await _round([{"kind": "capital", "by": "blue", "from": "red", "land": cap}])
	await _until(func(): return _page() != null, 60)
	var g: Node = _page()
	p.ok(g != null, "capital: Dad's capital taken, at Large text: the front page")
	if g == null:
		return
	await p.secs(0.3)
	p.steady(true, 0.25)
	await p.frames(2)
	await _snap("02_capital_large")
	var room: Rect2 = g.get_viewport_rect()
	var sheet: Rect2 = (g._sheet as Control).get_global_rect()
	p.ok(room.size.x < 1300.0 and room.encloses(sheet), "capital: at Large text (%s) the whole page is on the screen (%s)" % [str(room.size), str(sheet)])
	var head: String = g.headline_label.text
	p.ok(head.contains(s.hex_name(cap)) or head.contains("Dad"), "capital: the headline names the capital or its commander: \"%s\"" % head)
	p.steady(false)
	await _key(KEY_K)
	await _until(func(): return _page() == null, 30)
	p.ok(_page() == null, "capital: one key puts it away at once")
	await p.secs(0.6)
	p.ok(gs.recap.visible and s.phase == Session.Phase.RECAP, "capital: ...and does nothing else (the report is still up)")
	Settings.set_value("ui_scale", 1.0)
	await p.frames(10)
	await _next()


func _broken_click() -> void:
	## the round after a page: the war's own news prints anyway
	await _round([{"kind": "walkin", "by": "blue", "from": "red", "land": _mine(), "n": 4}, {"kind": "claim_broken", "from": "green", "by": "red", "how": "capitals"}])
	await _until(func(): return _page() != null, 60)
	var g: Node = _page()
	p.ok(g != null and str(g.data.get("kind", "")) == "claim_broken", "broken: the round after a page, a claim broken prints (the war's own news), over a walk-in")
	if g == null:
		return
	await p.secs(0.3)
	p.steady(true, 0.25)
	await p.frames(2)
	await _snap("03_claim_broken")
	p.steady(false)
	p.ok(g.headline_label.text.contains("Hask") or g.headline_label.text.contains("War Goes On"), "broken: \"%s\"" % g.headline_label.text)
	p.ok(str(g.data["lines"][1]).begins_with("Elsewhere: Grand Marshal Varek marched in") or str(g.data["lines"][1]).begins_with("Elsewhere: Dad marched out"), "broken: the walk-in is its second line: \"%s\"" % g.data["lines"][1])
	## a click on the report's Continue, through the page: the page goes, the report stays
	var cont: Control = null
	for b in gs.recap.find_children("*", "Button", true, false):
		if (b as Button).text.to_lower().contains("continue") and (b as Button).is_visible_in_tree():
			cont = b
	var at: Vector2 = cont.get_global_rect().get_center() if cont != null else g.get_viewport_rect().get_center()
	await _click(at)
	await _until(func(): return _page() == null, 30)
	p.ok(_page() == null, "broken: one click puts it away")
	await p.secs(0.6)
	p.ok(gs.recap.visible and s.phase == Session.Phase.RECAP, "broken: ...a click%s, and the report doesn't go on" % (" on Continue under it" if cont != null else ""))
	await _next()


func _after_page() -> void:
	await _round([{"kind": "walkin", "by": "blue", "from": "red", "land": _mine(), "n": 4}])
	await p.secs(0.8)
	p.ok(_page() == null, "after: a walk-in the round after a page waits (no page)")
	await _next()


func _off() -> void:
	Settings.data["gazette"] = false
	await _round([{"kind": "capital", "by": "blue", "from": "red", "land": _capital()}])
	await p.secs(0.8)
	p.ok(_page() == null, "off: the Gazette off in Settings prints nothing")
	Settings.data["gazette"] = true
	## the tutorial's war: the page stands aside (the report's own hook, asked as the report opens)
	s.config["tutorial"] = true
	p.ok(GazettePage.offer(gs, s) == null and _page() == null, "off: ...nor in the tutorial's war")
	s.config.erase("tutorial")
	## and the same round with the Gazette on prints its page (the hook asked again)
	var g: Control = GazettePage.offer(gs, s)
	p.ok(g != null and str(g.data.get("kind", "")) == "capital", "off: ...the same round, the Gazette on: its page")
	if g != null:
		g.leave()
	await p.secs(0.6)


func _settings_large() -> void:
	Settings.set_value("ui_scale", Settings.UI_SCALE_MAX)
	await p.frames(10)
	var panel: Control = load("res://game/ui/settings_panel.gd").new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	main.add_child(panel)
	await p.secs(0.4)
	await p.frames(4)
	var room: Rect2 = panel.get_viewport_rect()
	var row: Array = panel.find_children("*", "Label", true, false).filter(func(l): return (l as Label).text == "The Gazette after a big round")
	var done: Array = panel.find_children("*", "Button", true, false).filter(func(b): return (b as Button).text == "Done")
	var fits: bool = not done.is_empty() and room.encloses((done[0] as Control).get_global_rect())
	p.ok(row.size() == 1 and fits, "settings: at Large text (%s) the panel holds its Gazette row (it scrolls), and Done is on the screen" % str(room.size))
	await _snap("04_settings_large")
	panel.queue_free()
	Settings.set_value("ui_scale", 1.0)
	await p.frames(10)


# ------------------------------------------------------------------ the war

func _war(seed: int) -> void:
	var cfg := {"map": MAP, "seed": seed, "length": "standard", "timer": 0, "deal": "random", "capitals": true, "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"},
		{"id": "green", "name": "Commodore Hask", "kind": "ai", "ai": "hask", "portrait": "hask"}]}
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


func _click(at: Vector2) -> void:
	var m := InputEventMouseMotion.new()
	m.position = at
	m.global_position = at
	p.get_viewport().push_input(m)
	await p.frames(1)
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = at
		e.global_position = at
		e.pressed = pressed
		p.get_viewport().push_input(e)
		await p.frames(1)


func _until(cond: Callable, most: int) -> void:
	var guard := 0
	while not cond.call() and guard < most:
		guard += 1
		await p.frames(1)
