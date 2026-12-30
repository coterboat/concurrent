## v2.11, round eleven (30 Dec): two fresh players' wars, at the moments the screen was in its own way or said what wasn't so.
##   surge   round 5 of the Secret-orders war: Oasis on Cape, "Surge onward…": no card stands over Lagoon, the only land to
##           surge into, and the click takes it (Oasis's own card had come back over it)
##   log     recruits taken back leave no line; a march cut down says its number now
##   door    round 2: the words of the way in are clear of his own columns' counts
##   head on two columns marching at each other down one short road: both counts can be read
##   melee   round 5: Sound, three armies: "Decided" waits on the Fortune Quill can still call; once Oren's men are down
##           the bar speaks of one commander
##   region  the Capital war, round 3: the Greyfell's words stand whole above the bar
##   SHOT_DIR=/dir ./scripts/shot.sh v211u
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Career := preload("res://game/core/career.gd")
const Tour := preload("res://game/tour/tour.gd")
const SealWarning := preload("res://game/ui/seal_warning.gd")

const SECRET := "res://wars/20261230T084545-1798621144.json"
const CROWNS := "res://wars/20261230T084550-1798621232.json"
const RECORD := "user://probe_career_v211u.json"
const ROAD := "user://probe_tour_v211u.json"

var p
var main: Control


func run(probe) -> void:
	p = probe
	p.get_window().size = Vector2i(1440, 900)
	for k in ["music", "sfx", "ambience", "voices"]:
		Settings.data[k] = 0.0
	Settings.data["battles"] = "mine"
	Settings.data["roll_yourself"] = true
	Settings.data["calls_seen"] = 0
	Settings.data["motion"] = "paintings"
	Career.PATH = RECORD
	Tour.PATH = ROAD
	var war: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SECRET))
	var crowns: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CROWNS))
	p.ok((war["sheets"] as Array).size() >= 5 and (crowns["sheets"] as Array).size() >= 3, "both their wars are kept in the repo")
	await _surge(war)
	await _door(war)
	await _melee(war)
	await _region(crowns)
	_rm(RECORD)
	_rm(ROAD)
	Career.PATH = Career.DEFAULT_PATH
	Tour.PATH = Tour.DEFAULT_PATH
	p.log("v211u probe done")


func _rm(f: String) -> void:
	for g in [f, f + ".part"]:
		if FileAccess.file_exists(g):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(g))


func _snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	p.get_viewport().get_texture().get_image().save_png(OS.get_environment("SHOT_DIR") + "/" + n + ".png")
	p.log("shot " + n)


func _open(war: Dictionary, rounds: int) -> void:
	var d: Dictionary = war.duplicate(true)
	if rounds < (d["sheets"] as Array).size():
		for k in ["sheets", "maneuvers", "hashes"]:
			d[k] = (d[k] as Array).slice(0, rounds)
		d.erase("winner")
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	if main != null:
		main.queue_free()
		await p.frames(2)
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	main.continue_game()
	await p.frames(20)
	for b in main.find_children("*", "Button", true, false):
		if (b as Button).is_visible_in_tree() and (b as Button).text.contains("To the table"):
			(b as Button).pressed.emit() ## (his sealed order, shown as the war is taken up)
			await p.frames(8)


func _orders(war: Dictionary, r: int) -> Dictionary:
	## his sheet of round r, given again
	var s: Node = main.session
	var mine: Dictionary = {}
	for sh in war["sheets"][r - 1]:
		if str(sh["playerId"]) == "red":
			mine = sh
	s.drafts.clear()
	s.set_cash(PackedStringArray(mine.get("cashSet", [])))
	s.clear_placements()
	for t in mine["placements"]:
		s.add_place(str(t), int(mine["placements"][t]))
	for pk in mine["packets"]:
		var err: String = s.set_attack(str(pk["from"]), str(pk["to"]), int(pk["strength"]))
		if err != "":
			p.fail("his order %s to %s: %s" % [pk["from"], pk["to"], err])
	return mine


func _seal_to(land: String, mine: Dictionary) -> bool:
	## sealed, and played with the calls he made, to the first call asked in the melee at `land`
	var s: Node = main.session
	var gs: Control = main.current
	gs._seal()
	await p.frames(2)
	if gs._modal != null and is_instance_valid(gs._modal):
		SealWarning.sealed_anyway(gs) ## (the walk-in card: he sealed anyway)
		gs._modal.queue_free()
		gs._modal = null
		gs._seal()
	var used := {}
	var th: Control = gs.theater
	var guard := 0
	while guard < 3000:
		guard += 1
		if gs.cinema.visible and gs.cinema._waiting and not th.visible:
			gs.cinema.advance()
		elif th.visible and str(th._state) == "ready":
			th.press()
		elif th.visible and str(th._state) == "call":
			if bool(th._melee) and str(s.pending.get("to", "")) == land:
				return true
			var key: String = str(s.pending.get("key", ""))
			var kept: Array = (mine.get("calls", {}) as Dictionary).get(key, [])
			var n: int = int(used.get(key, 0))
			used[key] = n + 1
			th._answer(str(kept[n]) if n < kept.size() else "p")
		await p.frames(1)
	p.fail("the melee at %s never asked him (%s, %s)" % [land, str(th._state), str(s.pending)])
	return false


func _log_says(what: String) -> Array:
	return main.current.log_lines.filter(func(l): return str(l[0]).contains(what)).map(func(l): return str(l[0]))


func _surge(war: Dictionary) -> void:
	await _open(war, 4)
	var s: Node = main.session
	var gs: Control = main.current
	gs.place("oasis", 1)
	gs.place("oasis", 1)
	gs.place("keep", 1)
	p.ok(_log_says("placed in Oasis") == ["2 recruits placed in Oasis."], "the log says the recruits on Oasis once, as they are: %s" % str(_log_says("placed in")))
	gs.place("oasis", -1)
	gs.place("oasis", -1)
	p.ok(_log_says("placed in Oasis").is_empty() and _log_says("placed in Keep").size() == 1, "taken back, they leave no line: %s" % str(_log_says("placed in")))
	_orders(war, 5)
	s.plan_step = "orders"
	s.changed.emit()
	await p.frames(4)
	gs.selected = "oasis"
	gs.begin_surge_pick(s.packet_index("oasis", "cape"))
	await p.frames(10)
	var at: Vector2 = gs.board.get_global_transform() * gs.board.anchor("lagoon")
	p.ok(gs.surge_pick >= 0 and not gs.land_card.visible and not gs.order_card.visible, "choosing where to surge, no card is up")
	await _snap("v211u_surge")
	var ev := InputEventMouseMotion.new()
	ev.position = at
	ev.global_position = at
	Input.parse_input_event(ev)
	await p.frames(3)
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = at
		e.global_position = at
		Input.parse_input_event(e)
		await p.frames(3)
	var pk = s.sheet().packets[s.packet_index("oasis", "cape")]
	p.ok(str(pk.surge_to) == "lagoon", "a click on Lagoon is the surge (\"%s\")" % str(pk.surge_to))
	await _snap("v211u_surged")


func _door(war: Dictionary) -> void:
	await _open(war, 1)
	_orders(war, 2)
	var s: Node = main.session
	var gs: Control = main.current
	s.plan_step = "orders"
	s.changed.emit()
	await p.frames(20)
	var b: Control = gs.board
	var hit := []
	for land in b.drawn_doors:
		var d: Dictionary = b.drawn_doors[land]
		for r in b.drawn_badges:
			if (d["rect"] as Rect2).grow(-3.0).intersects(r):
				hit.append(land)
	p.ok(not b.drawn_doors.is_empty() and hit.is_empty(), "the ways in are said clear of his columns' counts (%s; under one: %s)" % [str(b.drawn_doors.values().map(func(d): return d["text"])), str(hit)])
	await _snap("v211u_door")
	## two columns marching at each other down one short road (his round 7): both counts can be read
	b.orders = [{"from": "steppe", "to": "lantern", "strength": 7, "owner": "red"}, {"from": "lantern", "to": "steppe", "strength": 2, "owner": "green"}]
	b.queue_redraw()
	b.overlay.queue_redraw()
	await p.frames(2)
	var two: Array = b.drawn_badges.duplicate()
	p.ok(two.size() == 2 and not (two[0] as Rect2).grow(-3.0).intersects(two[1]), "two columns head-on: both their counts are clear of each other (%s)" % str(two))
	var mids: Array = b.drawn_head_on.duplicate()
	p.ok(mids.size() == 2 and (mids[0] as Vector2).distance_to(mids[1]) >= 16.0, "...and they are two arrows, side by side (%s)" % str(mids))
	await _snap("v211u_head_on")


func _melee(war: Dictionary) -> void:
	## Sound: his 11 and Oren's column on Quill: play it on and read the bar whenever the defenders are down
	await _open(war, 4)
	var mine: Dictionary = _orders(war, 5)
	if not await _seal_to("sound", mine):
		return
	var s: Node = main.session
	var gs: Control = main.current
	var th: Control = gs.theater
	var said := {}
	var one: Array = []
	var guard := 0
	while guard < 4000 and th.visible and bool(th._melee):
		guard += 1
		if str(th._state) == "ready":
			th.press()
		elif str(th._state) == "call":
			th._answer("p")
		var line: String = th._score.text
		if line.begins_with("Decided") and not said.has(line):
			said[line] = [th.fortune_held(str(th._b_pid)), bool(th._f_used.get(str(th._b_pid), false)), str(th._state)]
			await _snap("v211u_decided_%d" % said.size())
		if int(th._left[th._def()]) > 0 and th.commanders_of(range(th._fronts.size()).filter(func(i): return int(th._left[i]) > 0 and not th._fled(i))).size() == 1:
			one.append(str(th._odds_bar.head))
		await p.frames(1)
	p.log("the melee's last lines: %s" % str(said))
	var early: Array = said.keys().filter(func(k): return str(k) == "Decided." and int(said[k][0]) > 0 and not bool(said[k][1]) and str(said[k][2]) != "done")
	p.ok(not said.is_empty() and early.is_empty(), "nothing is \"Decided.\" while the loser can still call on Fortune")
	p.ok(one.all(func(h): return not str(h).begins_with("All the attackers together")), "with one commander's men left, the bar names him (%d readings)" % one.size())


func _region(war: Dictionary) -> void:
	await _open(war, 2)
	var gs: Control = main.current
	await p.frames(10)
	var b: Control = gs.board
	var low := ""
	for r in b.drawn_bonus:
		if low == "" or (b.drawn_bonus[r] as Rect2).position.y > (b.drawn_bonus[low] as Rect2).position.y:
			low = str(r)
	var box: Rect2 = b.drawn_bonus[low]
	gs._on_mark_hover(b.REGION_MARK + low, Vector2(box.get_center().x, box.end.y))
	await p.frames(1)
	gs._hover_tip.visible = true
	await p.frames(4)
	var tip: Rect2 = gs._hover_tip.get_global_rect()
	var foot: float = gs.size.y - gs.BAR
	p.ok(tip.size.y > 40.0 and tip.end.y <= foot + 1.0, "the lowest region's words stand whole above the bar (to %d, the bar at %d: \"%s\")" % [int(tip.end.y), int(foot), gs._hover_label.text.substr(0, 40)])
	await _snap("v211u_region")
