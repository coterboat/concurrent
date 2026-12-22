## probe-secs: 900
## v2.11 (a posting's player, 22 Dec: a cottage's roof over half a border clash and its bridge): his own round 3 of First
## Command, sealed again as he sealed it, stopped as the battlefield stands open. No building nearer the camera than the
## fight lies over it.
##   SHOT_DIR=/dir ./scripts/shot.sh v211y
extends RefCounted

const Session := preload("res://game/core/session.gd")
const WAR := "res://wars/20261222T072449-1797924510.json"

var p


func run(probe) -> void:
	p = probe
	p.get_window().size = Vector2i(1440, 900)
	for k in ["music", "sfx", "ambience", "voices"]:
		Settings.data[k] = 0.0
	Settings.data["battles"] = "mine"
	Settings.data["roll_yourself"] = true
	Settings.data["speed"] = "fast"
	Settings.data["battle_land"] = true
	Settings.data["gazette"] = false
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(WAR))
	var sheet: Dictionary = (d["sheets"][2] as Array).filter(func(x): return str(x["playerId"]) == "red")[0]
	for k in ["sheets", "maneuvers", "hashes"]:
		d[k] = (d[k] as Array).slice(0, 2)
	d["winner"] = ""
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	var main: Control = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	main.continue_game()
	await p.frames(10)
	var s: Node = main.session
	var gs: Control = main.current
	var th: Control = gs.theater
	var lf: Control = th._land_field
	var guard := 0
	while (s.phase != Session.Phase.PLANNING or not lf.prepared) and guard < 2000:
		guard += 1
		await p.frames(1)
	for t in (sheet["placements"] as Dictionary):
		for i in int(sheet["placements"][t]):
			gs.place(str(t), 1)
	for a in sheet["packets"]:
		s.set_attack(str(a["from"]), str(a["to"]), int(a["strength"]))
	p.ok(s.lock() == "", "his round 3 is sealed again, %d attacks" % (sheet["packets"] as Array).size())
	guard = 0
	while not (th.visible and th._state == "ready") and guard < 1500:
		guard += 1
		if gs.cinema.visible and not gs.cinema._waiting:
			gs.cinema.advance()
		await p.frames(1)
	await p.secs(1.5)
	await RenderingServer.frame_post_draw
	p.get_viewport().get_texture().get_image().save_png(OS.get_environment("SHOT_DIR") + "/v211y_clash.png")
	var over: Array = []
	if lf.has_method("_before_the_fight"):
		var first: Dictionary = th._beats[0]
		over = lf._before_the_fight(lf._rig_base, lf.spots_for(th._land_of(first), first["event"], first)).filter(func(x): return not lf.land.scenery._cleared.has(x))
	p.ok(th.visible and lf.has_method("_before_the_fight") and over.is_empty() and lf.land.scenery.cleared() > 0, "the battlefield is open (%s) and no building stands between the camera and it (%d lifted off the table)" % [th._title.text if "_title" in th else "", lf.land.scenery.cleared()])
	s.clear_save()
