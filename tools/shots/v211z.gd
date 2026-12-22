## probe-secs: 400
## v2.11, round four of the fresh players (22 Dec): their war for points, staged from its record. Last round's marks keep off
## the lands' numbers on the planning map, and the playback has every crown, stops when it is moved, and keeps the clock.
##   SHOT_DIR=/dir ./scripts/shot.sh v211z
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Style := preload("res://game/core/style.gd")
const Chronicle := preload("res://game/ui/chronicle.gd")
const RING := "res://wars/20261222T095924-1797933846.json" ## The Ring, third of four, Hask out in round 6

const CROWNS2 := "res://wars/20261222T095954-1797934245.json" ## a Capital war: Wind Gate on Fenmoor with 13, and seven presses that missed
const RECKON := "res://wars/20261222T100246-1797934490.json" ## Secret orders, The Reckoning: won in round 4 on a claim held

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
	Settings.data["battles"] = "off"
	Settings.data["gazette"] = false
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	p.get_window().size = Vector2i(1440, 900)
	Settings.apply()
	await p.secs(0.5)
	for rounds in [5, 6]:
		await _marks(rounds)
	await _card_stays()
	await _no_giving_away()
	await _reel()
	s.clear_save()
	p.log("v211z probe done")


func _save(path: String, rounds: int) -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	if rounds < (d["sheets"] as Array).size():
		for k in ["sheets", "maneuvers", "hashes"]:
			d[k] = (d[k] as Array).slice(0, rounds)
		d["winner"] = ""
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()


func _marks(rounds: int) -> void:
	_save(RING, rounds)
	main.continue_game()
	await p.frames(10)
	s = main.session
	gs = main.current
	var guard := 0
	while s.phase != Session.Phase.PLANNING and guard < 1500:
		guard += 1
		await p.frames(1)
	gs._clear_banner()
	await p.secs(1.0)
	var b: Control = gs.board
	var on: Array = []
	for f in b.drawn_fates:
		for id in b.art.order:
			var gap: float = (f[1] as Vector2).distance_to(b.anchor(str(id))) - b.token_radius() * 0.42 - b.fate_mark_size() - 6.0
			if gap < -1.0:
				on.append("%s on %s" % [f[0], id])
	## ...and each stays by the land its column fell at, or on the middle of its road
	var strayed: Array = []
	for f in b.drawn_fates:
		var near := INF
		for g in b.ghosts:
			for land in [str(g["to"]), str(g.get("surgeTo", ""))]:
				if land != "" and b.art.anchors.has(land):
					near = minf(near, (f[1] as Vector2).distance_to(b.anchor(land)) - maxf(b.anchor(land).distance_to(b.anchor(str(g["from"]))) * 0.5, b.token_radius() * 2.0))
		if near > 4.0:
			strayed.append(f[0])
	p.ok(strayed.is_empty(), "round %d: each by the land its column fell at (astray: %s)" % [rounds + 1, str(strayed)])
	await _snap("1_marks_round_%d" % (rounds + 1))
	p.ok(b.drawn_fates.size() > 0 and on.is_empty(), "round %d: %d of last round's marks on the map, none on a land's number (%s)" % [rounds + 1, b.drawn_fates.size(), ", ".join(on)])


func _planning(path: String, rounds: int) -> void:
	_save(path, rounds)
	main.continue_game()
	await p.frames(10)
	s = main.session
	gs = main.current
	var guard := 0
	while s.phase != Session.Phase.PLANNING and guard < 1500:
		guard += 1
		await p.frames(1)
	gs._clear_banner()
	await p.secs(0.5)


func _minus(card: Control) -> Button:
	for b in card.find_children("*", "Button", true, false):
		if (b as Button).text.strip_edges() == "−":
			return b
	return null


func _card_stays() -> void:
	## "After one press the card grew and the button jumped about 38 px up, so my next seven clicks missed"
	await _planning(CROWNS2, 6)
	for t in ["windgate", "ivorymarch"]:
		for i in 30:
			if s.add_place(t, 1) != "":
				break
	gs.set_sub("orders") if gs.has_method("set_sub") else null
	var most := 0.0
	var pressed := 0
	for pair in [["windgate", "fenmoor"], ["ambermarch", "greygate"], ["ivorymarch", "saltgate"]]:
		if s.set_attack(pair[0], pair[1], 99) != "":
			continue
		gs.edit_order(pair[0], pair[1])
		await p.frames(3)
		var card: Control = gs.order_card
		var was: Vector2 = _minus(card).get_global_rect().get_center()
		if pressed == 0:
			await _snap("3_card")
		for k in 4:
			var b: Button = _minus(card)
			b.pressed.emit()
			await p.frames(2)
			pressed += 1
			most = maxf(most, _minus(card).get_global_rect().get_center().distance_to(was))
		if pressed == 4:
			await _snap("3_card_after")
		p.ok(card.get_global_rect().end.y <= gs.size.y - gs.BAR, "%s: the card stands clear of the bar" % pair[0])
		gs.edit_order("", "")
	p.ok(pressed >= 8 and most < 3.0, "the attack card's − stays under the pointer (%d presses, %.0f px at most)" % [pressed, most])


func _no_giving_away() -> void:
	## "the card already read 'Done, and held through the round's end: the war is yours'", the deciding battle still to come
	await _planning(RECKON, 3)
	s.lock()
	var guard := 0
	while s.phase != Session.Phase.CINEMA and guard < 1500:
		guard += 1
		await p.frames(1)
	var was: String = str(s.winner)
	s.winner = "red" ## (as his round ended, whatever this one's plan did)
	gs.objective._dirty = true
	await p.frames(6)
	var w: String = str(gs.objective._words.text)
	await _snap("4_order_card")
	s.winner = was
	p.ok(s.phase == Session.Phase.CINEMA and not w.contains("the war is yours.") or w.contains("Held through the round's end, the war is yours"), "while the round is being told, the order card does not give the ending away (\"%s\")" % w)


func _reel() -> void:
	_save(RING, 99)
	var s2: Node = Session.new()
	s2.instant = true
	p.get_tree().root.add_child(s2)
	s2.load_save()
	main.visible = false
	var reel: Control = Chronicle.new()
	reel.session = s2
	p.get_tree().root.add_child(reel)
	await p.secs(0.5)
	reel.pause()
	var bare: Array = []
	var fell := 0
	for i in reel._rounds.size():
		if (reel._rounds[i] as Dictionary).get("story", []).any(func(f): return str(f.get("kind", "")) == "capital"):
			fell += 1
			if not str(reel._scrub.marks.get(i, "")) in ["crown", "claim"]:
				bare.append(int(reel._rounds[i]["round"]))
	p.ok(fell > 2 and bare.is_empty(), "the reel has a crown at each of the %d rounds a capital fell in (missing: %s)" % [fell, str(bare)])
	reel.play()
	reel._scrub.picked.emit(3)
	p.ok(not reel.playing and not str(reel._play.text).contains("Pause"), "moved along the reel, it stops, and its button says so (\"%s\")" % reel._play.text)
	await _snap("2_reel")
	## a box that draws a frame every second or more: the game's own time steps a hundredth a frame
	p.steady(true, 0.01)
	await p.frames(2)
	reel.play()
	var t0: int = Time.get_ticks_msec()
	while reel.at == 3 and Time.get_ticks_msec() - t0 < 9000:
		await p.frames(1)
	p.steady(false)
	p.ok(reel.at > 3, "playing, it goes on by the clock, not the frames (%.1f s on the round)" % (float(Time.get_ticks_msec() - t0) / 1000.0))
	reel.queue_free()
	s2.queue_free()


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(OS.get_environment("SHOT_DIR") + "/v211z_" + name + ".png")
