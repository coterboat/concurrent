## v2.10, two beats the round's report on the map did not have (a fresh Standard-war player: "The war's biggest
## battle (Gate, 17 v 16) got no build-up", "Lead changes are buried ... Nothing on the map"). A real Standard war
## on the Known World against Varek and Oren, on the game screen; at the first round the armies are set by hand
## (20 of ours beside a garrison of 16 in a land that was Varek's; three more of his lands made ours, and his score before the round set above
## ours) so one round holds both moments every time, and the engine resolves it. As facts, at 1440×900 and at
## Large text:
## - the great battle is heralded before it is fought: a beat on the map with the men on each side and the odds,
##   whole on the screen, both lands in the camera's focus, and the fight is the very next beat;
## - no skirmish of the round is heralded;
## - the round closes on the lead taken: "You take the lead" / who led until now and the count, after "The dust
##   settles", whole on the screen; and the written report still says it.
##   SHOT_DIR=/dir ./scripts/shot.sh v210b
## probe-secs: 1800
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Counsel := preload("res://game/core/counsel.gd")
const Career := preload("res://game/core/career.gd")
const MapLib := preload("res://engine/map.gd")
const Types := preload("res://engine/types.gd")
const RoundBeats := preload("res://game/ui/round_beats.gd")

const SCREENS := [[Vector2i(1440, 900), 1.0, "1440"], [Vector2i(1440, 900), 1.15, "large"]]
const PROBE_CAREER := "user://probe_career_v210b.json"

var p
var main: Control
var gs: Control
var s: Node
var _target := ""
var _saw_herald := false
var _saw_lead := false
var _held := 0


func run(probe) -> void:
	p = probe
	Settings.data["speed"] = "fast"
	Settings.data["battles"] = "off"
	Settings.data["roll_yourself"] = false
	for f in [PROBE_CAREER, PROBE_CAREER + ".part"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	Career.PATH = PROBE_CAREER
	p.get_window().min_size = Vector2i(200, 200)
	for sc in SCREENS:
		await _on(sc)
		_saw_herald = false
		_saw_lead = false
		await _war(str(sc[2]))
	await _on(SCREENS[0])
	Career.PATH = Career.DEFAULT_PATH
	p.log("v210b probe done")


func _war(tag: String) -> void:
	if main != null:
		main.queue_free()
		await p.frames(3)
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	main.start_game({"map": "res://maps/known24.json", "seed": 1218, "length": "standard", "timer": 0, "deal": "random", "seats": [
		{"id": "red", "name": "You", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"},
		{"id": "green", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"}]})
	await p.frames(10)
	s = main.session
	gs = main.current
	await _until(func(): return _skip_shows() and s.phase == Session.Phase.OPENING and s.is_human(s.planner), 3000)
	s.auto_deploy()
	gs.primary_action()
	await _until(func(): return _skip_shows() and _advance() and s.phase == Session.Phase.PLANNING and s.is_human(s.planner) and not gs.cinema.visible, 4000)
	await p.frames(10)
	## the armies, by hand
	var w: Types.World = s.world
	var from := ""
	for a in MapLib.player_territory_ids(w, "red"):
		for n in MapLib.neighbors(s.map, str(a)):
			var ps: Types.PlayerState = w.players["blue"]
			if from == "" and str(w.get_territory(str(n)).owner) == "blue" and str(n) != str(ps.capital):
				from = str(a)
				_target = str(n)
	p.ok(from != "", "%s: a land of ours borders one of Varek's (%s and %s)" % [tag, s.hex_name(from), s.hex_name(_target)])
	if from == "":
		return
	var given := 0
	for t in MapLib.player_territory_ids(w, "blue"):
		if given < 3 and str(t) != _target and str(t) != str((w.players["blue"] as Types.PlayerState).capital):
			w.set_hex(str(t), "red", 12)
			given += 1
	for t in MapLib.player_territory_ids(w, "red"):
		w.set_hex(str(t), "red", 12)
	w.set_hex(from, "red", 30)
	w.set_hex(_target, "neutral", 16) ## (a garrison: a rival would be free to march his 16 away, and Varek did)
	var sc: Dictionary = s.history[-1]["score"]
	sc["blue"] = 20 ## Varek led as the round began
	Counsel.adopt(s, Counsel.draft(s))
	if s.plan_step != "orders":
		s.begin_orders()
	while not (s.sheet().packets as Array).is_empty():
		s.remove_packet(0)
	var err: String = s.set_attack(from, _target, 20)
	p.ok(err == "", "%s: we order 20 men from %s at the garrison of 16 in %s%s" % [tag, s.hex_name(from), s.hex_name(_target), "" if err == "" else " (" + err + ")"])
	s.lock()
	await _until(func(): return _skip_shows() and _watch(tag) and (s.phase == Session.Phase.RECAP or s.phase == Session.Phase.GAME_OVER), 20000)
	p.ok(_saw_herald, "%s: the great battle was heralded in the report" % tag)
	p.ok(_saw_lead, "%s: the lead taken closed the report" % tag)
	var heralds := 0
	var fights := 0
	for b in gs.cinema.beats:
		heralds += 1 if (b as Dictionary).has("herald") else 0
		fights += 1 if bool((b as Dictionary).get("fight", false)) else 0
	p.ok(heralds == 1 and fights >= 1, "%s: one herald in a round of %s: no skirmish has one" % [tag, "%d fights" % fights])
	await _until(func(): return gs.recap.visible, 600)
	await p.frames(10)
	var said := ""
	for l in gs.recap.lines_of_round():
		if str(l["text"]).contains("the lead"):
			said = str(l["text"])
	p.ok(said != "", "%s: and the written report still says it (\"%s\")" % [tag, said])


func _skip_shows() -> bool:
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
	if s.phase == Session.Phase.CINEMA and gs.cinema.visible and not gs.cinema._waiting and Engine.get_process_frames() % 6 == 0:
		gs.cinema.advance()
	elif s.phase == Session.Phase.MANEUVER and s.is_human(s.planner) and Engine.get_process_frames() % 12 == 0:
		gs.primary_action()
	return true


func _watch(tag: String) -> bool:
	var c: Control = gs.cinema
	if not (s.phase == Session.Phase.CINEMA and c.visible) or c._waiting:
		if s.phase == Session.Phase.MANEUVER and s.is_human(s.planner) and Engine.get_process_frames() % 12 == 0:
			gs.primary_action()
		return true
	var b: Dictionary = c.beats[c.index] if c.index >= 0 and c.index < (c.beats as Array).size() else {}
	var cap: Label = c._caption
	var sub: Label = c._sub
	var vis: Rect2 = p.get_viewport().get_visible_rect().grow(1.0)
	if (b.has("herald") and not _saw_herald) or (b.has("lead") and not _saw_lead):
		_held += 1
		if _held < 5:
			return true ## (a few frames for the camera and the words)
		_held = 0
		if b.has("herald"):
			_saw_herald = true
			var nxt: Dictionary = c.beats[c.index + 1] if c.index + 1 < (c.beats as Array).size() else {}
			p.ok(str(b["herald"]) == _target and cap.text == "A great battle at %s" % s.hex_name(_target) and sub.text.begins_with("20 of your men against 16 of the garrison's. ") and sub.text.ends_with("% to take it.")
				and vis.encloses(cap.get_global_rect()) and vis.encloses(sub.get_global_rect()),
				"%s: the great battle is heralded on the map: \"%s\" / \"%s\"" % [tag, cap.text, sub.text])
			p.ok(bool(nxt.get("fight", false)) and str(nxt.get("resolves", "")) == _target and (b["focus"] as Array).has(_target) and float(b["delay"]) >= 2.0 and bool(gs.board.battle.get(_target, false)),
				"%s: the fight is the very next beat, and both lands are in the camera's focus" % tag)
			_shoot("%s_1_herald" % tag)
		else:
			_saw_lead = true
			var dust := -1
			for i in (c.beats as Array).size():
				if str(c.beats[i].get("caption", "")) == "The dust settles":
					dust = i
			p.ok(str(b["lead"]) == "red" and cap.text == "You take the lead" and sub.text.begins_with("Grand Marshal Varek led until now. ") and sub.text.contains(" points to ") and vis.encloses(cap.get_global_rect()) and vis.encloses(sub.get_global_rect()),
				"%s: the round closes on the lead taken: \"%s\" / \"%s\"" % [tag, cap.text, sub.text])
			p.ok(dust >= 0 and c.index > dust, "%s: after the dust settles (beat %d of %d, the dust at %d)" % [tag, c.index + 1, (c.beats as Array).size(), dust + 1])
			_shoot("%s_2_lead" % tag)
		return true
	if Engine.get_process_frames() % 6 == 0:
		c.advance()
	return true


func _shoot(name: String) -> void:
	var img: Image = p.get_viewport().get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR").path_join("v210b_" + name + ".png"))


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
