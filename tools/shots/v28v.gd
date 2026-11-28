## v2.8 the voices lane: the weather's words (rules 25). As facts, on the real war table:
## - the round report says the round's weather in a sentence, naming the region, in the others' parchment, and
##   where it touched Dad's round (his ships kept in harbour) it is his line, after his own fights;
## - a round with nothing but the weather in it is still a quiet round;
## - at Large text (1252×783) the weather's line wraps inside the report.
## The round is set on a live war by hand (its events) and the report is shown as the recap shows it.
##   SHOT_DIR=/dir ./scripts/shot.sh v28v
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Recap := preload("res://game/ui/recap.gd")
const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Style := preload("res://game/core/style.gd")
const Weather := preload("res://engine/weather.gd")

var p
var main: Control
var gs: Control
var s: Node
var _tag := "1440"


func run(probe) -> void:
	p = probe
	for k in ["music", "sfx", "ambience"]:
		Settings.data[k] = 0.0
	Settings.data["voices"] = 0.6 ## (the master bus is muted: tools/probe.gd)
	Settings.data["speed"] = "fast"
	Settings.data["battles"] = "off"
	p.get_window().size = Vector2i(1440, 900)
	await p.frames(3)
	await _to_planning()
	await _report()
	await _quiet_round()
	await _on([Vector2i(1440, 900), 1.15, "large"])
	await _large()
	await _on([Vector2i(1440, 900), 1.0, "1440"])
	p.log("v28v probe done")


func _to_planning() -> void:
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	main.start_game({"map": "res://maps/known24.json", "seed": 28, "length": "standard", "timer": 0, "deal": "random", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"},
		{"id": "green", "name": "Commodore Hask", "kind": "ai", "ai": "hask", "portrait": "hask"}]})
	await p.frames(10)
	s = main.session
	gs = main.current
	await _until(func(): return s.phase == Session.Phase.OPENING and s.is_human(s.planner) and not gs._seating_now(), 3000)
	await p.frames(20)
	s.auto_deploy()
	gs.primary_action()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner) and not gs.cinema.visible, 2400)
	await p.frames(30)
	Audio.skip_voice()
	p.ok(s.phase == Session.Phase.PLANNING, "the war reaches its first round (phase %d)" % s.phase)


func _hist(n: int) -> void:
	## the war as if n rounds had been fought, the standings level (no lead changes hands)
	s.history = []
	for r in n + 1:
		s.history.append({"round": r, "score": {"red": 8, "blue": 7, "green": 6}, "terr": {"red": 8, "blue": 8, "green": 8}, "story": []})


func _sky(region: String, kind: String) -> Dictionary:
	return {"kind": Types.EVENT_WEATHER, "round": 3, "weather": [{"region": region, "kind": kind}]}


func _shown_lines(n: Node, out: Array) -> void:
	## every Label under n, as [text, its font colour, its rect]
	if n is Label:
		out.append([(n as Label).text, (n as Label).get_theme_color("font_color"), (n as Label).get_global_rect()])
	for k in n.get_children():
		_shown_lines(k, out)


func _border(a: String, b: String) -> Array:
	## [a land of a's, a land of b's next to it]
	for t in MapLib.player_territory_ids(s.world, a):
		for n in MapLib.neighbors(s.map, t):
			if s.world.get_territory(n).owner == b:
				return [t, str(n)]
	return [str(MapLib.player_territory_ids(s.world, a)[0]), str(MapLib.player_territory_ids(s.world, b)[0])]


func _set_round() -> Array:
	## Dad holds The Throne (the Strait's crossing into the Midsea lands there); a storm over the Midsea; Dad's
	## assault on one of Varek's lands beaten off. [the storm's line, his fight's line]
	var was: Types.World = s.world
	var pre: Types.World = was.clone()
	pre.round = 4
	for k in Weather.lanes_of(s.map).keys(): ## (the deal's other harbours of his go to Varek: one harbour to name)
		for t in str(k).split("|"):
			if pre.get_territory(t).owner == "red":
				pre.set_hex(t, "blue", 3)
	pre.set_hex("throne", "red", 5)
	s.world = pre.clone()
	s.pre_world = pre
	var vr: Array = _border("red", "blue")
	s.events = [_sky("midsea", Weather.STORM),
		{"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "blue", "attackerSize": 6, "defenderSize": 3, "attackerWon": false, "winnerRemaining": 1, "to": vr[1], "from": vr[0]}]
	_hist(3)
	return ["A storm over Midsea closed its crossings by sea. Dad's ships at %s stayed in harbour." % s.hex_name("throne"),
		"Grand Marshal Varek held %s against Dad, 3 against 6." % s.hex_name(vr[1])]


func _report() -> void:
	Audio.skip_voice()
	var was: Types.World = s.world
	var want: Array = _set_round()
	gs.recap.show_round()
	gs.recap.visible = true
	await p.secs(0.5)
	var shown: Array = []
	_shown_lines(gs.recap, shown)
	var texts: Array = shown.map(func(x): return str(x[0]))
	var wi: int = texts.find(want[0])
	var fi: int = texts.find(want[1])
	p.ok(wi >= 0 and (shown[wi][1] as Color).is_equal_approx(Style.PARCH),
		"the report says the round's weather, naming the region and the ships of Dad's it kept in harbour, in parchment: %s" % (texts[wi] if wi >= 0 else str(texts)))
	p.ok(fi >= 0 and wi > fi, "...after his own fights (his fight at line %d, the weather at %d)" % [fi + 1, wi + 1])
	await _snap("01_weather_report")
	gs.recap.visible = false
	s.world = was
	s.pre_world = was.clone()
	s.events = []


func _quiet_round() -> void:
	## a round with nothing in it but the weather, and nothing of Dad's under it: still a quiet round
	var was: Types.World = s.world
	var pre: Types.World = was.clone()
	pre.round = 4
	for k in Weather.lanes_of(s.map).keys():
		for t in str(k).split("|"):
			if pre.get_territory(t).owner == "red":
				pre.set_hex(t, "blue", 3)
	s.world = pre.clone()
	s.pre_world = pre
	s.events = [_sky("midsea", Weather.STORM)]
	_hist(3)
	gs.recap.show_round()
	gs.recap.visible = true
	await p.secs(0.5)
	var shown: Array = []
	_shown_lines(gs.recap, shown)
	var texts: Array = shown.map(func(x): return str(x[0]))
	p.ok(texts.has("A storm over Midsea closed its crossings by sea.") and texts.has("A quiet round. Nobody lost an inch."),
		"a round with nothing but the weather in it is still a quiet round: %s" % str(texts.filter(func(t): return str(t).contains("storm") or str(t).contains("quiet"))))
	gs.recap.visible = false
	s.world = was
	s.pre_world = was.clone()
	s.events = []


func _large() -> void:
	Audio.skip_voice()
	var was: Types.World = s.world
	var want: Array = _set_round()
	gs.recap.show_round()
	gs.recap.visible = true
	await p.secs(0.5)
	var shown: Array = []
	_shown_lines(gs.recap, shown)
	var panel: Rect2 = gs.recap._panel.get_global_rect()
	var win: Rect2 = Rect2(Vector2.ZERO, gs.get_viewport_rect().size)
	var wi: int = shown.map(func(x): return str(x[0])).find(want[0])
	var r: Rect2 = shown[wi][2] if wi >= 0 else Rect2()
	p.ok(wi >= 0 and panel.encloses(r) and win.encloses(panel),
		"Large text: the weather's line wraps inside the report, and the report inside the window (%s in %s)" % [str(r), str(panel)])
	await _snap("02_weather_report")
	gs.recap.visible = false
	s.world = was
	s.pre_world = was.clone()
	s.events = []


func _until(cond: Callable, frames: int) -> bool:
	for i in frames:
		if cond.call():
			return true
		await p.frames(1)
	return cond.call()


func _on(sc: Array) -> void:
	var win: Window = p.get_window()
	_tag = str(sc[2])
	win.mode = Window.MODE_WINDOWED
	win.size = sc[0]
	Settings.data["ui_scale"] = sc[1]
	Settings.apply()
	await p.frames(12)


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var dir: String = OS.get_environment("SHOT_DIR")
	if dir == "":
		return
	p.get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [dir, name, _tag])
