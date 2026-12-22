## probe-secs: 1800
## v2.11 (a posting's player, 22 Dec: "all army tokens vanished from the map"): Skip battles pressed as Auto-roll is already
## closing the field, with another battle of his to come. Whatever the moment, the field is put away once, and the map's
## pieces, numbers and names are drawn whenever no battlefield covers them.
##   SHOT_DIR=/dir ./scripts/shot.sh v211x
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")

var p
var _tag := ""


func run(probe) -> void:
	p = probe
	p.get_window().size = Vector2i(1440, 900)
	for k in ["music", "sfx", "ambience", "voices"]:
		Settings.data[k] = 0.0
	Settings.data["battles"] = "mine"
	Settings.data["roll_yourself"] = false
	Settings.data["speed"] = "fast"
	Settings.data["battle_land"] = true
	for d in [0.0, 0.4, 1.3, 2.1]:
		await _one(41, d)


func _one(seed: int, delay: float) -> void:
	_tag = "seed %d, Skip battles %.2f s into the closing" % [seed, delay]
	var main: Control = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	main.start_game({"map": "res://maps/knife7.json", "seed": seed, "length": "standard", "timer": 0, "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"}]})
	await p.frames(5)
	var s: Node = main.session
	var gs: Control = main.current
	var th: Control = gs.theater
	var lf: Control = th._land_field
	gs.intro._done()
	s.auto_deploy()
	s.lock()
	await p.frames(5)
	gs.cinema.skip()
	var guard := 0
	while s.phase != Session.Phase.PLANNING and guard < 1200:
		guard += 1
		await p.frames(1)
	guard = 0
	while not lf.prepared and guard < 600:
		guard += 1
		await p.frames(1)
	var w: Types.World = s.world
	for t in ["ridge", "beacon", "mill", "gate"]:
		w.set_hex(t, "red", 2, 1)
	w.set_hex("gate", "red", 16, 1)
	for t in ["harbor", "docks", "quarry"]:
		w.set_hex(t, "blue", 1, 1)
	s.drafts.clear()
	s.changed.emit()
	await p.frames(4)
	var zoom0: float = gs.board.zoom
	var off0: Vector2 = gs.board.offset
	s.set_attack("gate", "docks", 7)
	s.set_attack("gate", "quarry", 7)
	p.ok(s.sheet().packets.size() == 2, "%s: two attacks are ordered" % _tag)
	s.auto_deploy()
	s.lock()
	guard = 0
	while not th.visible and guard < 900:
		guard += 1
		if gs.cinema.visible and not gs.cinema._waiting:
			gs.cinema.advance()
		await p.frames(1)
	p.ok(th.visible, "%s: the battlefield opened" % _tag)
	## to the last line
	guard = 0
	while th.visible and guard < 6000:
		guard += 1
		if th._state == "done":
			if th._bi >= th._beats.size() - 1:
				th.press() ## the field begins to close
				break
			th.press()
		elif th._state == "call":
			th._answer("p")
		elif th._state == "ready":
			th.press()
		await p.frames(1)
	await p.secs(delay)
	var bi: int = gs.cinema.index
	th._skip()
	var hidden := 0
	var t0: int = Time.get_ticks_msec()
	## (until the closing is over, a minute and a half at most: it is timed in the game's own seconds, and a slow machine's
	## frame counts for an eighth of one; then nine seconds more, for whatever would open or hide late)
	var gone := -1
	while Time.get_ticks_msec() - t0 < 90000 and (gone < 0 or Time.get_ticks_msec() - gone < 9000):
		if gone < 0 and not th.visible:
			gone = Time.get_ticks_msec()
		await p.frames(1)
		if not th.visible and not (gs.board.overlay as CanvasItem).visible:
			hidden += 1
	p.ok(not th.visible and not lf.visible and not th._on_land, "%s: the battlefield and the land are gone (field %s, land %s)" % [_tag, th.visible, lf.visible])
	p.ok(hidden == 0 and (gs.board.overlay as CanvasItem).visible, "%s: the map's pieces are drawn whenever no battlefield covers them (missing for %d frames, from moment %d)" % [_tag, hidden, bi])
	await RenderingServer.frame_post_draw
	p.get_viewport().get_texture().get_image().save_png(OS.get_environment("SHOT_DIR") + "/v211x_%d.png" % int(delay * 100))
	main.queue_free()
	await p.frames(5)
