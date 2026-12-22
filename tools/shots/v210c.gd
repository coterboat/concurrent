## v2.10, the crown and the claim. A fresh Capital-war player (cloud run 12-17): "The capital fell and the game
## moved on to a hamlet", "The claim was a ledger line", and the ending ranked "1. Captain Oren, 2. You" under
## "VICTORY FOR YOU!". A real Capital war on the Marches against Captain Oren, on the game screen; the armies are
## set by hand at the first round (ours beside his capital in strength, his capital thin) so the round the player
## played happens here every time, and the engine resolves it. As facts, at 1440×900 and at Large text:
## - the battlefield's verdict names the capital it took ("YOU TAKE …, CAPTAIN OREN'S CAPITAL"), whole on the
##   screen, and shouts it ("A CROWN TAKEN!");
## - the round's report on the map gives the claim a beat of its own: its caption says who claims the war, its
##   line what he holds and what happens next, it stands at least three seconds' worth, and it comes after
##   "The dust settles" (the last word of the round, not a line among the garrisons);
## - the assault on the capital is heralded on the map before it is fought ("Captain Oren's capital is at stake");
## - the round's written report still says it first (unchanged), and the war ends on the claim held;
## - the ending's table is headed by the winner, though the rival has more points.
##   SHOT_DIR=/dir ./scripts/shot.sh v210c
## probe-secs: 1800
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Counsel := preload("res://game/core/counsel.gd")
const Career := preload("res://game/core/career.gd")
const MapLib := preload("res://engine/map.gd")
const Types := preload("res://engine/types.gd")
const CrownMoments := preload("res://game/ui/crown_moments.gd")

const SCREENS := [[Vector2i(1440, 900), 1.0, "1440"], [Vector2i(1440, 900), 1.15, "large"]]
const PROBE_CAREER := "user://probe_career_v210c.json"

var p
var main: Control
var gs: Control
var s: Node
var _target := ""
var _saw_verdict := false
var _saw_claim := false


func run(probe) -> void:
	p = probe
	Settings.data["speed"] = "fast"
	Settings.data["battles"] = "mine"
	Settings.data["roll_yourself"] = false
	_rm(PROBE_CAREER)
	Career.PATH = PROBE_CAREER
	p.get_window().min_size = Vector2i(200, 200)
	for sc in SCREENS:
		await _on(sc)
		_saw_verdict = false
		_saw_claim = false
		await _war(str(sc[2]))
	await _on(SCREENS[0])
	_rm(PROBE_CAREER)
	Career.PATH = Career.DEFAULT_PATH
	p.log("v210c probe done")


func _war(tag: String) -> void:
	if main != null:
		main.queue_free()
		await p.frames(3)
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	main.start_game({"map": "res://maps/marches18.json", "seed": 1217, "length": "standard", "timer": 0, "deal": "random", "preset": "capital_war", "victory": "capitals",
		"capitals": true, "fortune": true, "cards": true, "maneuvers": true, "surges": true, "terrain": true, "levee": 3, "battle": "volleys", "scramble": true, "firing_line": true, "dig_cap": 3,
		"seats": [
			{"id": "red", "name": "You", "kind": "human", "ai": "", "portrait": "player"},
			{"id": "blue", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"}]})
	await p.frames(10)
	s = main.session
	gs = main.current
	## the deployment
	await _until(func(): return _skip_shows() and s.phase == Session.Phase.OPENING and s.is_human(s.planner), 3000)
	s.auto_deploy()
	gs.primary_action()
	await _until(func(): return _skip_shows() and _advance() and s.phase == Session.Phase.PLANNING and s.is_human(s.planner) and not gs.cinema.visible, 4000)
	await p.frames(10)
	p.ok(s.phase == Session.Phase.PLANNING and not (s.crowns() as Dictionary).is_empty(), "%s: a Capital war reaches its first round (%d crowns, %d to claim)" % [tag, (s.crowns()["crowns"] as Array).size(), int(s.crowns()["need"])])
	var stale: Array = gs.log_lines.filter(func(l): return str(l[0]).begins_with("Orders sealed"))
	p.ok(stale.is_empty(), "%s: B-032: no orders are said to be sealed before any are written (%s)" % [tag, str(stale)])
	## the armies, by hand: ours in strength beside his capital, his capital thin, our own capital safe
	var w: Types.World = s.world
	var mine: String = str((w.players["red"] as Types.PlayerState).capital)
	_target = str((w.players["blue"] as Types.PlayerState).capital)
	var from := ""
	for n in MapLib.neighbors(s.map, _target):
		if str(w.get_territory(str(n)).owner) == "red" and str(n) != mine:
			from = str(n)
	if from == "":
		for n in MapLib.neighbors(s.map, _target):
			if str(n) != mine and from == "":
				from = str(n)
		w.set_hex(from, "red", 24)
	else:
		w.set_hex(from, "red", 24)
	w.set_hex(_target, "blue", 3)
	w.set_hex(mine, "red", 40)
	for t in MapLib.player_territory_ids(w, "red"):
		if str(t) != from and str(t) != mine:
			w.set_hex(str(t), "red", 30)
	Counsel.adopt(s, Counsel.draft(s))
	if s.plan_step != "orders":
		s.begin_orders()
	while not (s.sheet().packets as Array).is_empty():
		s.remove_packet(0)
	var err: String = s.set_attack(from, _target, 20)
	p.ok(err == "", "%s: we order 20 men from %s at %s, Captain Oren's capital%s" % [tag, s.hex_name(from), s.hex_name(_target), "" if err == "" else " (" + err + ")"])
	s.lock()
	## round 1's report: the battlefield, then the map
	await _until(func(): return _skip_shows() and _watch(tag) and (s.phase == Session.Phase.RECAP or s.phase == Session.Phase.GAME_OVER), 20000)
	p.ok(_saw_verdict, "%s: the battle for the capital was shown on the battlefield" % tag)
	var heralded := -1
	var bts: Array = gs.cinema.beats
	for i in bts.size():
		if str((bts[i] as Dictionary).get("herald", "")) == _target and bool(bts[i].get("herald_capital", false)):
			heralded = i
	p.ok(heralded >= 0 and heralded + 1 < bts.size() and bool(bts[heralded + 1].get("fight", false)) and str(bts[heralded + 1].get("resolves", "")) == _target and str(bts[heralded]["caption"]) == "Captain Oren's capital is at stake",
		"%s: and it was heralded on the map first: \"%s\" / \"%s\"" % [tag, str(bts[heralded]["caption"]) if heralded >= 0 else "", str(bts[heralded]["sub"]) if heralded >= 0 else ""])
	p.ok(_saw_claim, "%s: the claim had its beat in the round's report" % tag)
	await _until(func(): return gs.recap.visible, 600)
	await p.frames(10)
	var lines: Array = gs.recap.lines_of_round()
	var first_two := ""
	for i in mini(2, lines.size()):
		first_two += str(lines[i]["text"]) + " | "
	p.ok(first_two.contains("claim the war with 2 of the 2 crowns"), "%s: and the written report still leads with it (%s)" % [tag, first_two])
	await _snap("%s_3_report" % tag)
	## round 2: we hold, and the claim stands
	gs.primary_action()
	await _until(func(): return _skip_shows() and _advance() and ((s.phase == Session.Phase.PLANNING and s.is_human(s.planner) and not gs.cinema.visible) or s.phase == Session.Phase.GAME_OVER), 6000)
	if s.phase == Session.Phase.PLANNING:
		for t in MapLib.player_territory_ids(s.world, "red"):
			s.world.set_hex(str(t), "red", 40)
		if s.plan_step != "orders":
			s.begin_orders()
		while not (s.sheet().packets as Array).is_empty():
			s.remove_packet(0)
		s.lock()
	await _until(func(): return _skip_shows() and _advance() and _next() and s.phase == Session.Phase.GAME_OVER, 20000)
	var o: Dictionary = s.outcome()
	p.ok(s.phase == Session.Phase.GAME_OVER and str(s.winner) == "red" and str(o.get("how", "")) == "capitals", "%s: the claim stood a round and the war is ours (%s)" % [tag, str(o.get("how", "?"))])
	var go: Control = gs.game_over
	await _until(func(): return _skip_shows() and go.visible, 3000)
	go.finish()
	await p.frames(10)
	var rows: Array = s.standings()
	var grid: GridContainer = go.find_child("Standings", true, false)
	var me: Label = go.find_child("Name_red", true, false)
	var him: Label = go.find_child("Name_blue", true, false)
	var by_points: String = str(rows[0]["id"]) if not rows.is_empty() else ""
	p.ok(grid != null and me != null and him != null and me.get_global_rect().position.y < him.get_global_rect().position.y,
		"%s: the ending's table is headed by the winner (on points alone it would be headed by %s, %d to %d)" % [tag, s.name_of(by_points), int(rows[0]["score"]) if not rows.is_empty() else 0, int(rows[1]["score"]) if rows.size() > 1 else 0])
	await _snap("%s_4_ending" % tag)
	var told: Array = load("res://game/ui/chronicle.gd").lines(s).map(func(l): return str(l["text"])).filter(func(t): return str(t).contains(str(s.hex_name(_target))))
	p.ok(told.size() == 1, "%s: B-030: the taking of %s is told once (%s)" % [tag, s.hex_name(_target), str(told)])


func _table(tag: String, th: Control) -> void:
	## B-029: the first time a battle rolls on its own a line says so, and the plates stay off the dice's faces and off it
	var hint: Rect2 = th._ctl.skip_hint.get_global_rect() ## (where it stood when it was first told, as the field opened)
	th._ctl.tell_skip()
	th._ctl.skip_hint.visible = true
	th._ctl.skip_hint.modulate.a = 1.0
	th._lift_plates()
	var bad: Array = []
	var plates := 0
	for r in th._reads:
		if r is TextureRect and is_instance_valid(r) and (r as Control).visible:
			plates += 1
			var at: Rect2 = (r as Control).get_global_rect()
			if at.intersects(hint):
				bad.append("a plate at %s over the line at %s" % [str(at), str(hint)])
			for i in (th._tray._dice as Array).size():
				var c: Vector2 = th._tray.global_position + th._tray.die_screen(i)
				if at.has_point(c):
					bad.append("die %d's middle at %s under a plate at %s" % [i, str(c), str(at)])
	p.ok(plates > 0 and bad.is_empty() and p.get_viewport().get_visible_rect().encloses(hint) and hint.position.x >= th._ctl.skip_btn.get_global_rect().end.x, "%s: B-029: the plates leave the dice's faces to be read, the line beside the chips whole (%d plates; line at %s; %s)" % [tag, plates, str(hint), str(bad)])
	## B-033: a word of the fighting is not still up over the verdict
	th._advisor.say_text("Press on! We have them now.", 2.0, "", false)
	var up: bool = th._advisor._bubble.visible
	Audio._queue.append({"path": "", "at": Time.get_ticks_msec(), "cb": Callable(), "read": 1.0, "oid": th._advisor.get_instance_id()})
	th._say_verdict(th._result.text, th._result.get_theme_color("font_color"))
	var waiting: Array = Audio._queue.filter(func(q): return int(q.get("oid", 0)) == th._advisor.get_instance_id())
	p.ok(up and not th._advisor._bubble.visible and waiting.is_empty(), "%s: B-033: once it is decided he no longer says to press on, and has no such line waiting" % tag)


func _skip_shows() -> bool:
	## the seating, the introductions and any film are passed over; always true (it rides in the waits)
	if gs == null or not is_instance_valid(gs):
		return true
	if gs._seating_now():
		gs._seat_skip()
	if gs.intro != null and gs.intro.visible and gs.intro.has_method("_done"):
		gs.intro._done()
	if gs.cutscene != null and gs.cutscene.visible and gs.cutscene.has_method("skip"):
		gs.cutscene.skip()
	return true


func _advance() -> bool:
	## a report on the map is read through, a battle played by its officers; always true
	if gs.theater.visible:
		match str(gs.theater._state):
			"ready", "done":
				gs.theater.press()
			"call":
				gs.theater._answer("p")
	elif s.phase == Session.Phase.CINEMA and gs.cinema.visible and not gs.cinema._waiting and Engine.get_process_frames() % 6 == 0:
		gs.cinema.advance()
	elif s.phase == Session.Phase.MANEUVER and s.is_human(s.planner) and Engine.get_process_frames() % 12 == 0:
		gs.primary_action()
	return true


func _next() -> bool:
	if s.phase == Session.Phase.RECAP and gs.recap.visible and Engine.get_process_frames() % 12 == 0:
		gs.primary_action()
	return true


var _held := 0

func _watch(tag: String) -> bool:
	## round 1's report, watched: the battlefield's verdict on the capital, and the claim's beat on the map
	var th: Control = gs.theater
	if th.visible:
		var b: Dictionary = th._beats[th._bi] if th._bi >= 0 and th._bi < (th._beats as Array).size() else {}
		if str(th._state) == "done" and str(b.get("resolves", "")) == _target and not _saw_verdict:
			_held += 1
			if _held < 4:
				return true ## (a few frames for the verdict and its shout to be drawn)
			_saw_verdict = true
			var res: Label = th._result
			var want: String = CrownMoments.verdict(s, "red", _target, "blue").to_upper()
			var w: float = res.get_theme_font("font").get_string_size(res.text, HORIZONTAL_ALIGNMENT_LEFT, -1, res.get_theme_font_size("font_size")).x
			var vis: Rect2 = p.get_viewport().get_visible_rect()
			p.ok(res.text == want and want.contains("CAPTAIN OREN'S CAPITAL") and w <= vis.size.x - 40.0 and vis.grow(1.0).encloses(res.get_global_rect()),
				"%s: the battlefield's verdict names the capital it took, whole on the screen (\"%s\", %d px of %d)" % [tag, res.text, int(w), int(vis.size.x)])
			var shout: Label = th._shout
			p.ok(shout.text == "A CROWN TAKEN!" and str(th.crown_home) == "blue", "%s: and it is shouted over the field (\"%s\")" % [tag, shout.text])
			_shoot("%s_1_verdict" % tag)
			_table(tag, th)
			return true
		match str(th._state):
			"ready", "done":
				th.press()
			"call":
				th._answer("p")
		return true
	_held = 0
	var c: Control = gs.cinema
	if s.phase == Session.Phase.CINEMA and c.visible and not c._waiting:
		var b2: Dictionary = c.beats[c.index] if c.index >= 0 and c.index < (c.beats as Array).size() else {}
		if b2.has("claim") and not _saw_claim:
			_saw_claim = true
			var dust := -1
			var at := -1
			for i in (c.beats as Array).size():
				if str(c.beats[i].get("caption", "")) == "The dust settles":
					dust = i
				if (c.beats[i] as Dictionary).has("claim"):
					at = i
			var cap: Label = c._caption
			var sub: Label = c._sub
			var vis2: Rect2 = p.get_viewport().get_visible_rect().grow(1.0)
			p.ok(str(b2["claim"]) == "red" and cap.text == "You claim the war!" and sub.text == "You hold 2 of the 2 crowns. Hold them through the next round and the war is won."
				and cap.is_visible_in_tree() and vis2.encloses(cap.get_global_rect()) and vis2.encloses(sub.get_global_rect()),
				"%s: the claim's own beat on the map: \"%s\" / \"%s\"" % [tag, cap.text, sub.text])
			p.ok(dust >= 0 and at > dust and float(b2["delay"]) >= 3.0 and (b2["focus"] as Array).size() == 2 and (b2["focus"] as Array).has(_target),
				"%s: it comes after the dust settles (beat %d of %d, the dust at %d), stands %.1f s' worth, and looks at both crowns" % [tag, at + 1, (c.beats as Array).size(), dust + 1, float(b2["delay"])])
			_shoot("%s_2_claim" % tag)
			return true
		if Engine.get_process_frames() % 6 == 0:
			c.advance()
	elif s.phase == Session.Phase.MANEUVER and s.is_human(s.planner) and Engine.get_process_frames() % 12 == 0:
		gs.primary_action()
	return true


func _shoot(name: String) -> void:
	var img: Image = p.get_viewport().get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR").path_join("v210c_" + name + ".png"))


func _until(cond: Callable, most: int) -> void:
	var guard := 0
	while not cond.call() and guard < most:
		guard += 1
		await p.frames(1)


func _on(sc: Array) -> void:
	var win: Window = p.get_window()
	var size: Vector2i = sc[0]
	if win.size != size or absf(win.content_scale_factor - float(sc[1])) > 0.001:
		win.mode = Window.MODE_WINDOWED
		win.size = size
		Settings.data["ui_scale"] = sc[1]
		Settings.apply()
		await p.frames(10)


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	_shoot(name)


func _rm(path: String) -> void:
	for f in [path, path + ".part"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
