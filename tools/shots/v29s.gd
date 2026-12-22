## probe-secs: 5400
## B-028 (the director's, from the moments lane's fresh players): the camera stuck on a battlefield after Skip through
## regroup or the next orders. A land battle is fought to its last line, the battlefield begins to close, and Skip
## (the report's) is pressed at several moments of the closing: at once, a tenth of a second in, and so on. Each time the
## land must be gone, the painted field gone, the map camera at rest and where the report found it, the round on
## towards its regroup or next orders, and a second Skip there must change nothing.
##   SHOT_DIR=/dir ./scripts/shot.sh v29s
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
	for seed in [41, 7]:
		for d in [-1.0, 0.0, 0.15, 0.4, 0.9]:
			await _one(seed, d)


func _one(seed: int, delay: float) -> void:
	_tag = "seed %d, Skip %.2f s into the closing" % [seed, delay]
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
	for t in ["ridge", "beacon", "mill"]:
		w.set_hex(t, "red", 2, 1)
	w.set_hex("ridge", "red", 12, 1)
	for t in ["gate", "harbor", "docks", "quarry"]:
		w.set_hex(t, "blue", 1, 1)
	w.set_hex("gate", "blue", 4, 1)
	s.drafts.clear()
	s.changed.emit()
	await p.frames(4)
	var zoom0: float = gs.board.zoom
	var off0: Vector2 = gs.board.offset
	s.set_attack("ridge", "gate", 11)
	s.auto_deploy()
	gs.try_seal()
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
	if delay >= 0.0:
		await p.secs(delay)
		gs.cinema.skip() ## (delay -1: no Skip, the report left to run: the camera it ends on is the control)
	await p.secs(3.0 if delay >= 0.0 else 8.0)
	p.ok(not th.visible and not lf.visible and not th._on_land, "%s: the battlefield and the land are gone (field %s, land %s)" % [_tag, th.visible, lf.visible])
	p.ok(not gs.board.camera_moving(), "%s: the map camera is at rest" % _tag)
	p.ok(absf(gs.board.zoom - zoom0) < zoom0 * 0.02 and gs.board.offset.distance_to(off0) < 20.0,
		"%s: and where the report found it (zoom %.3f of %.3f, offset moved %.1f px)" % [_tag, gs.board.zoom, zoom0, gs.board.offset.distance_to(off0)])
	## the round on: whatever follows (the recap, the regroup, the next orders), then Skip again changes nothing
	guard = 0
	while (gs.cinema.visible or s.phase == Session.Phase.RESOLVING) and guard < 900:
		guard += 1
		if gs.cinema.visible and not gs.cinema._waiting:
			gs.cinema.advance()
		await p.frames(1)
	var z1: float = gs.board.zoom
	gs.cinema.skip()
	th._skip()
	await p.secs(1.5)
	p.ok(not th.visible and not lf.visible and not gs.board.camera_moving() and absf(gs.board.zoom - z1) < 0.0001,
		"%s: a second Skip in %s changes nothing" % [_tag, "regroup" if s.phase == Session.Phase.MANEUVER else "the next orders (phase %d)" % s.phase])
	main.queue_free()
	await p.frames(5)
