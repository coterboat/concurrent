## probe-secs: 1800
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

const TWO := "res://wars/20261222T113527-1797940156.json" ## Eve and Finn at one computer, Secret orders, Finn's last assault on Ridge

const DOOR := "res://wars/20261222T123425-1797943134.json" ## The Open Door, 13 to 21: "You" stood on Hask's line, Hask on yours

const WIDE5 := "res://wars/20261222T131327-1797946190.json" ## round 5's Secret orders: a plan's note half behind the score chips in round 4

const LAST6 := "res://wars/20261222T144553-1797951489.json" ## round 6's points war on the Known World: "everything looked red-brown"

const LAST7 := "res://wars/20261222T160926-1797955925.json" ## the last player's points war: a free-for-all at Moor, Hask's Keep stormed

var p
var main: Control
var gs: Control
var s: Node
var vp: Viewport


func run(probe) -> void:
	p = probe
	var only := ""
	for a in OS.get_cmdline_user_args():
		if str(a).begins_with("--only="):
			only = str(a).trim_prefix("--only=")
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
	if only == "land":
		await _whose_land()
		s.clear_save()
		p.log("v211z probe done")
		return
	if only in ["last", "keep"]:
		await _last_player(only == "keep")
		s.clear_save()
		p.log("v211z probe done")
		return
	for rounds in [5, 6]:
		await _marks(rounds)
	await _card_stays()
	await _no_giving_away()
	await _reel()
	await _shared()
	await _chart()
	await _plan_notes()
	await _whose_land()
	await _last_player()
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


func _shared() -> void:
	## round four's shared computer, Eve and Finn, Secret orders: Finn's second column asked for, and no sight of Eve's progress
	Settings.data["battles"] = "mine"
	main.visible = true
	_save(TWO, 2)
	main.continue_game()
	await p.frames(10)
	s = main.session
	gs = main.current
	var guard := 0
	var saw := {}
	var slid := 0.0
	var sheets: Array = JSON.parse_string(FileAccess.get_file_as_string(TWO))["sheets"][2]
	while s.phase in [Session.Phase.PASS, Session.Phase.PLANNING] and guard < 600:
		guard += 1
		await p.frames(1)
		if s.phase == Session.Phase.PASS:
			s.seated()
			continue
		var me: String = s.planner
		## the first frames of a card in other hands
		for k in 3:
			await p.frames(1)
			var bar: Control = gs.objective._bar
			if bar != null and is_instance_valid(bar) and bar.is_visible_in_tree():
				saw[me] = true
				slid = maxf(slid, absf(float(bar.shown) - float(bar.value)))
		if saw.size() == 2:
			## (each has seen their own by now: from the second time on, the bar slid from the one's mark to the other's)
			var was: String = s.planner
			for who in ["red", "blue", "red", "blue"]:
				s.planner = who
				gs.objective._fill_orders(s)
				slid = maxf(slid, absf(float(gs.objective._bar.shown) - float(gs.objective._bar.value)))
				for k2 in 4:
					await p.frames(1)
					slid = maxf(slid, absf(float(gs.objective._bar.shown) - float(gs.objective._bar.value)))
			s.planner = was
			await _snap("5_finns_card")
		for sh in sheets:
			if str(sh["playerId"]) == me:
				for t in sh["placements"]:
					s.add_place(str(t), int(sh["placements"][t]))
				for pk in sh["packets"]:
					s.set_attack(str(pk["from"]), str(pk["to"]), int(pk["strength"]))
		s.lock()
		await p.frames(3)
	p.ok(saw.size() == 2 and slid < 0.001, "a sealed order's bar starts at its own commander's mark (%d commanders; %.2f of the bar slid)" % [saw.size(), slid])
	var th: Control = gs.cinema.theater
	var asked := {}
	var officers := 0
	guard = 0
	while not (s.phase in [Session.Phase.RECAP, Session.Phase.GAME_OVER, Session.Phase.MANEUVER]) and guard < 6000:
		guard += 1
		await p.frames(1)
		if th._state == "ready" and th.manual:
			th._set_manual(false)
		if th._state == "call" and not s.pending.is_empty():
			var pd: Dictionary = s.pending
			var key: String = str(pd["key"])
			if bool(pd.get("fortune", false)):
				th._answer("n")
			else:
				asked[key] = int(asked.get(key, 0)) + 1
				th._answer("p")
	for e in s.events:
		if str(e.get("kind", "")) == "Melee" and str(e.get("to", "")) == "ridge":
			for f in e["fronts"]:
				officers += (f.get("calls", []) as Array).filter(func(c): return str(c.get("call", "")) == "f").size()
	p.ok(asked.size() > 0 and officers == 0, "every column's call is its commander's while a column of his stands (asked: %s; called back by his officers: %d)" % [str(asked), officers])
	Settings.data["battles"] = "off"


func _chart() -> void:
	_save(DOOR, 99)
	var s2: Node = Session.new()
	s2.instant = true
	p.get_tree().root.add_child(s2)
	s2.load_save()
	main.visible = false
	var go: Control = load("res://game/ui/game_over.gd").new()
	go.theme = Style.theme()
	p.get_tree().root.add_child(go)
	go.session = s2
	go.show_result()
	go.finish()
	await p.secs(1.2)
	go.finish()
	await p.secs(0.6)
	await _snap("6_chart")
	var c: Control = null
	for x in go.find_children("*", "Control", true, false):
		if "name_rects" in x and "grid_lines" in x:
			c = x
	var off: Array = []
	var n: Dictionary = s2.history[-1]["terr"]
	var order: Array = n.keys()
	order.sort_custom(func(a, b): return int(n[a]) > int(n[b]))
	for i in order.size():
		var y0: float = float(c.grid_lines[0][1])
		var y: float = y0 + (float(c.grid_lines[-1][1]) - y0) * float(n[order[i]]) / float(c.grid_lines[-1][0])
		var gap: float = (c.name_rects[i] as Rect2).get_center().y - y
		if absf(gap) > 14.0:
			off.append("%s %+.0f" % [order[i], gap])
	p.ok(c.name_rects.size() == order.size() and off.is_empty(), "the ending's chart: every name by the end of its own line (off: %s)" % str(off))
	go.queue_free()
	s2.queue_free()
	await p.frames(3)


func _plan_notes() -> void:
	main.visible = true
	var hid: Array = []
	var seen := 0
	for rounds in [2, 3]:
		await _planning(WIDE5, rounds)
		gs.open_plan()
		await p.secs(1.0)
		var foot: float = gs.TOP - 6.0
		for t in gs.board.drawn_plan.keys():
			seen += 1
			if (gs.board.drawn_plan[t]["rect"] as Rect2).position.y < foot:
				hid.append(t)
		await _snap("7_plan_round_%d" % (rounds + 1))
	p.ok(seen > 0 and hid.is_empty(), "the plan's notes stand clear of the score chips (%d notes, behind them: %s)" % [seen, str(hid)])


func _whose_land() -> void:
	## round six: "I should see at a glance who owns each land in every round, as the playback map shows it": the land in
	## 3D, in its last round's dusk: each land's ground nearer its own commander's hue than any other's
	Settings.data["map_land"] = true
	await _planning(LAST6, 5)
	gs.board.refresh()
	await p.secs(4.0)
	for k in 200:
		if gs.land_board != null and gs.land_board.on:
			break
		await p.secs(0.5)
	await p.secs(3.0)
	await _snap("8_whose_land")
	await RenderingServer.frame_post_draw
	var img: Image = vp.get_texture().get_image()
	var b: Control = gs.board
	var wrong: Array = []
	var seen := 0
	var r: float = b.token_radius()
	var scale: float = float(img.get_width()) / vp.get_visible_rect().size.x
	for id in b.art.order:
		var o: String = s.world.get_territory(str(id)).owner
		if not s.world.players.has(o):
			continue
		var at: Vector2 = b.get_global_transform() * b.anchor(str(id))
		## the ground round its token, off the marks: each spot votes for the commander whose hue it is nearest (a house or a
		## wood is a few spots of many)
		var votes := {}
		for ring in [1.7, 2.0, 2.3, 2.6]:
			for k in 40:
				var q: Vector2 = (at + Vector2.from_angle(TAU * float(k) / 40.0) * r * float(ring)) * scale
				if str(b.art.territory_at(b.screen_to_map(b.get_global_transform().affine_inverse() * (q / scale)))) != str(id) or not Rect2(Vector2.ZERO, img.get_size()).has_point(q):
					continue
				var c: Color = img.get_pixelv(Vector2i(q))
				if c.s < 0.25:
					continue
				var near := ""
				var gap := 99.0
				for pid in s.world.players.keys():
					var d: float = absf(angle_difference(c.h * TAU, Style.seat_color(str(pid)).h * TAU))
					if d < gap:
						gap = d
						near = str(pid)
				votes[near] = int(votes.get(near, 0)) + 1
		if votes.is_empty():
			continue
		seen += 1
		var best := ""
		for v in votes.keys():
			if best == "" or int(votes[v]) > int(votes[best]):
				best = str(v)
		if best != o:
			wrong.append("%s (%s's) reads %s" % [id, o, best])
	p.ok(seen >= 16 and wrong.size() <= 2, "on the land, in the last round's light, a land reads as its commander's (%d of %d don't: %s)" % [wrong.size(), seen, ", ".join(PackedStringArray(wrong))])
	Settings.data["map_land"] = false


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


func _his_orders(rounds: int, only_on: String = "") -> void:
	## the last player's war at a round of its own, with the orders they gave in it
	await _planning(LAST7, rounds)
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(LAST7))
	for raw in d["sheets"][rounds]:
		if str(raw["playerId"]) == "red":
			if only_on != "":
				raw["packets"] = (raw["packets"] as Array).filter(func(k): return str(k["to"]) == only_on)
			load("res://game/core/counsel.gd").adopt(s, load("res://engine/types.gd").Sheet.from_dict(raw))
	gs.begin_orders()
	gs.board.refresh()
	await p.secs(1.0)


func _along(th: Control, guard: int) -> void:
	## on through the report and the battles before the one we came for
	if guard % 12 != 0:
		return
	if th.visible:
		th.press()
	elif gs.cinema.visible and not gs.cinema._waiting:
		gs.cinema.advance()


func _at_moor() -> void:
	Settings.data["map_land"] = false
	await _his_orders(2)
	var b: Control = gs.board
	var on: Array = []
	for r in b.drawn_badges:
		for reg in b.drawn_bonus.keys():
			if (r as Rect2).intersects(b.drawn_bonus[reg] as Rect2) and not ("drawn_over" in b and b.drawn_over.has(r)):
				on.append(reg)
	gs._clear_banner()
	await _snap("9_counts_and_bonuses")
	p.ok(b.drawn_badges.size() >= 3 and on.is_empty(), "%d arrows' counts on the map, none under a region's bonus (%s)" % [b.drawn_badges.size(), str(on)])
	## the Review sheet over the lands a surge picks from
	gs.open_drawer()
	await p.frames(3)
	var up: bool = gs.drawer.visible
	gs.begin_surge_pick(0)
	await p.frames(3)
	p.ok(up and not gs.drawer.visible, "Surge onward… puts the Review sheet away: the lands to pick from are clear")
	gs.surge_pick = -1
	## the free-for-all at Moor
	p.steady(true, 0.25)
	Settings.data["battles"] = "mine"
	s.lock()
	var th: Control = gs.theater
	var bar_said := ""
	var pids: Array = []
	var faces: Array = []
	var guard := 0
	while guard < 6000 and bar_said == "":
		guard += 1
		await p.frames(1)
		if s.phase == Session.Phase.RECAP:
			break
		if th.visible and bool(th._scramble) and str(th._title.text).to_upper().contains("MOOR") and (th._odds_bar.multi as Array).size() == 2:
			bar_said = str(th._odds_bar.head)
			pids = (th._odds_bar.multi as Array).map(func(x): return str(x["pid"]))
			faces = [th._front_pid(th._lead_front()), th._front_pid(th._b_front())]
			await _snap("9_moor")
		else:
			_along(th, guard)
	p.ok(bar_said != "" and pids == faces, "a free-for-all's bar stands as its portraits do (\"%s\"; bar %s, portraits %s)" % [bar_said, str(pids), str(faces)])


func _last_player(keep_only: bool = false) -> void:
	## round seven, one player's war for points on the Known World
	if not keep_only:
		await _at_moor()
	## Keep, Hask's capital, dug in: on the land in 3D
	Settings.data["map_land"] = true
	Settings.data["battle_land"] = true ## (probe.gd turns it off)
	await _his_orders(5, "keep")
	await gs.theater._land_field.wait_ready()
	p.steady(true, 0.25)
	for k in 600:
		if gs.land_board.active() and gs.land_board.settled():
			break
		await p.frames(1)
	## (nobody else has the men to march: his is the round's one battle)
	for id in s.map.order if "order" in s.map else s.world.territories.keys():
		var t = s.world.get_territory(str(id))
		if t.owner != "red" and str(id) != "keep":
			t.armies = 1 if t.garrison < 1 else 0
	s.changed.emit()
	await p.frames(6)
	var works: int = gs.land_board.land.scenery.dug().size()
	Settings.data["battles"] = "mine"
	s.lock()
	var th: Control = gs.theater
	var walls: Array = ["(no battle at Keep)"]
	var guard := 0
	while guard < 6000:
		guard += 1
		await p.frames(1)
		if s.phase == Session.Phase.RECAP:
			break
		if th.visible and str(th._title.text).to_upper().contains("KEEP") and th._land_field.dio != null and not (th._land_field.dio.figs as Array).is_empty():
			await p.secs(4.0)
			walls = []
			var sc: Node = th._land_field.land.scenery
			for f in th._land_field.dio.figs:
				for l in sc._dug.keys():
					var n: Node3D = sc._dug[l]
					if n.visible and Vector2(n.position.x, n.position.z).distance_to(f["home"]) < float(n.get_meta("r", 60.0)) and not walls.has(l):
						walls.append(l)
			await _snap("9_keep")
			break
		_along(th, guard)
	p.steady(false)
	p.ok(works > 0 and walls.is_empty(), "at Keep nobody forms up inside a garrison's earthwork (%d on the map; men in: %s)" % [works, str(walls)])
	Settings.data["map_land"] = false
	Settings.data["battles"] = "off"
	Settings.data["battle_land"] = false
