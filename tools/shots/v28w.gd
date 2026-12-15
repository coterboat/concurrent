## v2.8 the weather on the war's screen (the war lane, docs/v28/war.md), as facts, at 1440×900, at Large text and on a
## 1366×768 laptop. The weather is the rules lane's (engine/weather.gd): every war here takes a seed the engine says
## opens with the weather the fact needs, so the facts hold whatever the engine deals.
##   plate   the forecast: this round's and next round's weather on a plate under the round's, readable, in the
##           window, clear of the roster, each row with its sign; the region wears it on the chart (its lands' flags,
##           its mark)
##   storm   a storm: the crossings it closes drawn closed, the rest of the lanes as ever
##   round   the forecast comes true: round 2's THIS ROUND is what round 1's NEXT ROUND said, and the row flashed
##   land    the region wears it on the 3D land too, and the land's frame rate at its lowest quality holds
##   why     an order the weather blocks or caps says why where it's given
##   off     weather off: no plate, no flag, nothing drawn (the screen is v2.7's)
##   charge  the Charge (a table's rule): the order card's standing orders offer it, read whole and stay in the window at
##           Large text and on the laptop, its list opened too
##   SHOT_DIR=/dir ./scripts/shot.sh v28w            PROBE_ARGS=--only=plate,storm to run some of them
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Weather := preload("res://engine/weather.gd")
const Facts := preload("res://game/ui/weather_facts.gd")
const WeatherMarks := preload("res://game/board/weather_marks.gd")
const Style := preload("res://game/core/style.gd")
const Combat := preload("res://engine/combat.gd")

const SCREENS := [
	[Vector2i(1440, 900), 1.0, "1440"],
	[Vector2i(1440, 900), 1.15, "1440 Large"],
	[Vector2i(1366, 705), 1.15, "laptop"],
]
const MAP := "res://maps/known24.json"

var p
var main: Control
var gs: Control
var s: Node
var _only: Array = []
var _map: Types.MapDef


func run(probe) -> void:
	p = probe
	for arg in OS.get_cmdline_user_args():
		if str(arg).begins_with("--only="):
			_only = Array(str(arg).trim_prefix("--only=").split(","))
	Settings.data["speed"] = "normal"
	Settings.data["battles"] = "off"
	Settings.data["tips"] = true
	_map = Types.MapDef.from_file(MAP)
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().min_size = Vector2i(200, 200)
	if _wants("plate"):
		await _plate()
	if _wants("storm"):
		await _storm()
	if _wants("round"):
		await _round()
	if _wants("land"):
		await _land()
	if _wants("why"):
		await _why()
	if _wants("off"):
		await _off()
	if _wants("charge"):
		await _charge()
	await _on(SCREENS[0])
	p.log("v28w probe done")


func _wants(part: String) -> bool:
	return _only.is_empty() or _only.has(part)


# ------------------------------------------------------------------ the seeds the engine deals the weather for

func _seed_for(cond: Callable) -> int:
	## the first seed whose weather (rounds 1 and 2, as Weather.at deals it) passes cond
	_map.rules = Weather.RULES
	_map.weather = true
	_map.surges = true ## (a New War's: session.gd surges default on)
	for seed in range(28001, 30000):
		_map.weather_seed = seed ## (the weather's seed is the war's: session.gd map.weather_seed = match_seed)
		if cond.call(Weather.at(_map, 1), Weather.at(_map, 2), seed):
			return seed
	p.fail("no seed in 2,000 gives the weather this fact needs")
	return 28001


func _stormy(w1: Array, _w2: Array, seed: int) -> bool:
	## round 1 has a storm that closes at least one crossing
	if not w1.any(func(w): return str(w["kind"]) == "storm"):
		return false
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://maps/art/known24_art.json"))
	for l in meta["lanes"]:
		if Weather.closed(_map, 1, str(l["a"]), str(l["b"])):
			return true
	return false


# ------------------------------------------------------------------ the forecast on the table

func _plate() -> void:
	var seed: int = _seed_for(func(w1, w2, _sd): return not w1.is_empty() and not w2.is_empty() and str(w1[0]["kind"]) != "storm")
	await _war(seed, {"weather": true})
	var nw: Array = Facts.now(s)
	var nx: Array = Facts.next(s)
	p.ok(not nw.is_empty() and not nx.is_empty(), "weather on: round 1 has weather (%s) and a forecast (%s)" % [_said(nw), _said(nx)])
	for sc in SCREENS:
		await _on(sc)
		await p.frames(12)
		var plate: Control = gs.forecast.panel
		var r: Rect2 = plate.get_global_rect()
		var vp: Rect2 = Rect2(Vector2.ZERO, gs.size)
		var round_plate: Control = gs._plate_map.get_parent().get_parent()
		var heads: bool = _label_with(plate, "THIS ROUND") and _label_with(plate, "NEXT ROUND")
		var lines: bool = _label_with(plate, Facts.headline(s, nw[0])) and _label_with(plate, Facts.headline(s, nx[0]))
		var whats: bool = _label_with(plate, Facts.effect(str(nw[0]["kind"]))) and _label_with(plate, Facts.effect(str(nx[0]["kind"])))
		p.ok(plate.visible and heads and lines and whats, "%s: the plate says this round's \"%s\" and next round's \"%s\", each with what it does" % [sc[2], Facts.headline(s, nw[0]), Facts.headline(s, nx[0])])
		p.ok(vp.encloses(r) and not r.intersects(round_plate.get_global_rect()) and _clear_of_roster(r), "%s: the plate stands in the window (%s), under the round's plate, clear of the roster" % [sc[2], str(r)])
		p.ok(not r.intersects(gs.bar.get_global_rect()) and r.end.y < gs.bar.get_global_rect().position.y, "%s: ...and above the command bar" % sc[2])
		await _snap("plate_%s" % _tag(sc))
	await _on(SCREENS[0])
	await p.frames(6)
	var glyphs: Array = gs.forecast.panel.find_children("*", "Control", true, false).filter(func(c): return c.get("kind") != null)
	var signed: bool = ["storm", "mud", "snow"].all(func(k): return Style.tex("res://assets/hud/weather_%s.png" % k) != null)
	p.ok(signed and glyphs.size() == 2 and glyphs.all(func(g): return str(g.kind) == "" or Style.tex("res://assets/hud/weather_%s.png" % g.kind) != null), "the weather's three signs are installed, and each row of the plate shows its own (%s)" % ", ".join(glyphs.map(func(g): return str(g.kind))))
	## the region wears it on the chart
	var lands: Dictionary = Facts.lands(s, nw)
	p.ok(gs.board.weather == lands and lands.size() > 0, "the chart wears this round's weather on its %d lands (%s)" % [lands.size(), _said(nw)])
	p.ok(_flags_agree(lands), "...each of them flagged for its weather in the board's state, and no other land")
	var marks: Dictionary = gs.board.drawn_weather.get("regions", {})
	var reg: String = str(nw[0]["region"])
	var mr: Rect2 = marks.get(reg, Rect2())
	p.ok(mr.size.x > 0 and Rect2(Vector2.ZERO, gs.board.size).encloses(mr), "...and its mark over the region's name says %s (%s)" % [Facts.word(str(nw[0]["kind"])).to_upper(), str(mr)])
	gs.board.focus_on(Array(MapLib.region_members(s.map, reg)))
	await p.secs(1.2)
	await _snap("region_%s" % str(nw[0]["kind"]))


func _flags_agree(lands: Dictionary) -> bool:
	var b: Control = gs.board
	var img: Image = b._state_img
	for i in b.art.order.size():
		var id: String = b.art.order[i]
		var f: int = int(round(img.get_pixel(i, 0).a * 255.0))
		if (f & 96) != WeatherMarks.flag(str(lands.get(id, ""))):
			return false
	return true


func _storm() -> void:
	var seed: int = _seed_for(_stormy)
	await _war(seed, {"weather": true})
	var closed: Array = Facts.closed_lanes(s, gs.board.art.lanes)
	await p.frames(6)
	var drawn: Array = gs.board.drawn_weather.get("closed", [])
	p.ok(not closed.is_empty() and drawn.size() == closed.size(), "a storm: the %d crossings it closes are drawn closed (%s)" % [closed.size(), str(drawn)])
	var agree := true
	var open := 0
	for l in gs.board.art.lanes:
		var a: String = str(l["a"])
		var c: String = str(l["b"])
		var shut: bool = Weather.closed(s.map, s.world.round, a, c)
		agree = agree and WeatherMarks.is_closed(gs.board, a, c) == shut
		if not shut:
			open += 1
	p.ok(agree, "...exactly the crossings the engine closes, no more (%d of the map's %d lanes stay open)" % [open, gs.board.art.lanes.size()])
	var ends: Array = []
	for pr in closed:
		ends.append_array(pr)
	gs.board.focus_on(ends)
	await p.secs(1.2)
	await _snap("storm_closed")


func _round() -> void:
	## the forecast comes true: play round 1 out (nothing ordered) and round 2's weather is what round 1 forecast
	var seed: int = _seed_for(func(w1, w2, _sd): return not w2.is_empty() and JSON.stringify(w1) != JSON.stringify(w2))
	await _war(seed, {"weather": true})
	var said: Array = gs.forecast.shown_next.duplicate(true)
	var flashes: int = gs.forecast.flashed
	await _next_round()
	await p.frames(10)
	p.ok(s.world.round == 2 and gs.forecast.shown_now == said and not said.is_empty(), "round 2's THIS ROUND is what round 1's NEXT ROUND said (%s)" % _said(said))
	p.ok(gs.forecast.flashed == flashes + 1 or Facts.next(s).is_empty(), "...and the new forecast's row flashed once as the orders opened (%d)" % (gs.forecast.flashed - flashes))
	p.ok(gs.board.weather == Facts.lands(s, Facts.now(s)), "...and the chart wears round 2's now")
	await _snap("round2")


func _land() -> void:
	## on the 3D land: the region wears it (the ground's flags are the board's), and the land's frame rate at its lowest
	## quality holds with the sky falling
	var seed: int = _seed_for(func(w1, _w2, _sd): return w1.any(func(w): return str(w["kind"]) in ["storm", "snow"]))
	Settings.data["map_land"] = true
	await _war(seed, {"weather": true})
	await _until(func(): return gs.land != null and gs.land.prepared, 1800)
	if gs.land == null or not gs.land.prepared:
		p.fail("the land was never built")
		Settings.data["map_land"] = false
		return
	await p.secs(2.0)
	var nw: Array = Facts.now(s)
	p.ok(gs.land_view() == "3D" and gs.board.weather == Facts.lands(s, nw), "on the land in 3D the board still wears the weather (%s)" % _said(nw))
	var reg: String = str(nw[0]["region"])
	gs.board.focus_on(Array(MapLib.region_members(s.map, reg)))
	await p.secs(1.5)
	await _snap("land_%s" % str(nw[0]["kind"]))
	gs.land.set_quality(4)
	await p.secs(1.0)
	var with_sky: float = await _fps(2.0)
	var keep: Dictionary = gs.board.weather
	gs.board.weather = {}
	await p.secs(0.5)
	var without: float = await _fps(2.0)
	gs.board.weather = keep
	p.ok(with_sky >= without * 0.9 - 1.0, "at the land's lowest quality the frame rate holds with the weather falling: %.1f a second, %.1f without" % [with_sky, without])
	Settings.data["map_land"] = false


func _fps(t: float) -> float:
	var f0: int = Engine.get_frames_drawn()
	var t0: int = Time.get_ticks_msec()
	await p.secs(t)
	return float(Engine.get_frames_drawn() - f0) / maxf(0.001, float(Time.get_ticks_msec() - t0) / 1000.0)


func _why() -> void:
	## the storm: a crossing it closes, from a land of Dad's to a rival's
	var seed: int = _seed_for(_stormy)
	await _war(seed, {"weather": true})
	var pair: Array = Facts.closed_lanes(s, gs.board.art.lanes)[0]
	var a: String = str(pair[0])
	var b: String = str(pair[1])
	_give("red", a, 9)
	_give("blue", b, 2)
	await _to_orders()
	gs.select(a)
	await p.frames(8)
	var chip: Button = _button(gs.land_card, "Storm: no crossing")
	p.ok(chip != null and chip.disabled and chip.is_visible_in_tree() and chip.tooltip_text == s.storm_text(a, b), "a storm: %s's land card says \"Storm: no crossing\" on %s's Attack, which stands disabled, the reason in its tooltip (\"%s\")" % [s.hex_name(a), s.hex_name(b), chip.tooltip_text if chip != null else ""])
	gs.order_attack(a, b)
	await p.frames(6)
	p.ok(s.packet_index(a, b) < 0 and _label_with(gs, "A storm closes the sea between"), "...and an attack given anyway (a drag, a click) is refused where it's given, saying why")
	await _snap("why_storm")
	## the mud: a border into it from a land outside it, Dad's
	seed = _seed_for(func(w1, _w2, _sd): return w1.any(func(w): return str(w["kind"]) == "mud"))
	await _war(seed, {"weather": true})
	var into := ""
	var from := ""
	for w in Facts.now(s):
		if str(w["kind"]) != "mud":
			continue
		for id in MapLib.region_members(s.map, str(w["region"])):
			for nb in MapLib.neighbors(s.map, str(id)):
				if from == "" and Weather.region_of(s.map, str(nb)) != str(w["region"]) and not Weather.closed(s.map, s.world.round, str(nb), str(id)) and not MapLib.has_trait(s.map, str(id), "pass"):
					from = str(nb)
					into = str(id)
	_give("red", from, 14)
	_give("blue", into, 2)
	await _to_orders()
	gs.select(from)
	await p.frames(8)
	var mud_chip: Button = _chip_into(gs.land_card, s.hex_name(into))
	p.ok(mud_chip != null and mud_chip.tooltip_text.begins_with("Mud: six at a time: 6 go from %s" % s.hex_name(from)), "mud: %s's Attack on %s says the mud's cap first in its tooltip (\"%s\")" % [s.hex_name(from), s.hex_name(into), mud_chip.tooltip_text if mud_chip != null else ""])
	gs.order_attack(from, into)
	await p.frames(8)
	var idx: int = s.packet_index(from, into)
	var line: String = Facts.cap_line(s, from, into, 6)
	p.ok(idx >= 0 and (s.sheet().packets[idx] as Types.Packet).strength <= 6 and gs.order_card.visible and _label_with(gs.order_card, line) and not _label_with(gs.order_card, "A pass:"), "...and the order's card says it in the mud's words, not a pass's (\"%s\")" % line)
	await _snap("why_mud")


func _to_orders() -> void:
	s.auto_deploy()
	if s.plan_step != "orders":
		s.begin_orders()
	s.changed.emit()
	await p.frames(6)


func _give(pid: String, land: String, armies: int) -> void:
	var ts: Types.TerritoryState = s.world.get_territory(land)
	ts.owner = pid
	ts.armies = armies
	ts.garrison = 3


func _button(root: Variant, words: String) -> Button:
	if root == null or not is_instance_valid(root):
		return null
	for c in (root as Node).find_children("*", "Button", true, false):
		if (c as Button).text.contains(words) and (c as Button).is_visible_in_tree():
			return c
	return null


func _chip_into(card: Control, land_name: String) -> Button:
	## the Attack chip on the row that names this land
	for row in card.find_children("*", "HBoxContainer", true, false):
		var named := false
		var chip: Button = null
		for c in (row as Node).get_children():
			if c is Label and (c as Label).text.begins_with(land_name):
				named = true
			if c is Button and (c as Button).text.begins_with("Attack"):
				chip = c
		if named and chip != null:
			return chip
	return null


func _off() -> void:
	## weather off: the screen is v2.7's
	await _war(28001, {})
	await p.frames(12)
	var img: Image = gs.board._state_img
	var flagged := 0
	for i in gs.board.art.order.size():
		if (int(round(img.get_pixel(i, 0).a * 255.0)) & 96) != 0:
			flagged += 1
	p.ok(not gs.forecast.panel.visible and not _label_with(gs, "THIS ROUND"), "weather off: no weather plate")
	p.ok(gs.board.weather.is_empty() and gs.board.weather_closed.is_empty() and gs.board.drawn_weather.is_empty() and flagged == 0, "...no land wears any, none is flagged, nothing is drawn")
	await _snap("off")


func _charge() -> void:
	await _war(28001, {"charge": true})
	var from := ""
	var into := ""
	for id in s.world.territories.keys():
		if from != "" or s.world.get_territory(str(id)).owner != "red":
			continue
		for nb in MapLib.neighbors(s.map, str(id)):
			var o: String = s.world.get_territory(str(nb)).owner
			if from == "" and o != "red" and o != Types.UNOCCUPIED and s.map.is_adjacent(str(id), str(nb)):
				from = str(id)
				into = str(nb)
	_give("red", from, 12)
	await _to_orders()
	var want: Array = Combat.stances_for(s.map).map(func(st): return Combat.stance_name(st))
	p.ok(Combat.charge_on(s.map) and want.has("Charge"), "the Charge on: the table's standing orders are %s" % ", ".join(want))
	## v2.8.1: the card's list marks the Charge with a ⚔ (the play critic on b2a5766: a charge set must be noticed)
	var listed: Array = want.map(func(n): return "⚔ Charge" if n == "Charge" else n)
	for sc in [SCREENS[1], SCREENS[2]]:
		await _on(sc)
		if s.packet_index(from, into) < 0:
			gs.order_attack(from, into)
		else:
			gs.edit_order(from, into)
		gs.order_card.more_open = true
		gs.order_card.rebuild()
		await p.frames(8)
		var pick: OptionButton = _picker()
		var names: Array = []
		if pick != null:
			for i in pick.item_count:
				names.append(pick.get_item_text(i))
		p.ok(pick != null and names == listed, "%s: the order card's standing orders offer the Charge (%s)" % [sc[2], ", ".join(names)])
		if pick == null:
			continue
		var at: int = names.find("⚔ Charge")
		pick.select(at)
		pick.item_selected.emit(at)
		await p.frames(8)
		pick = _picker()
		var idx: int = s.packet_index(from, into)
		var card: Rect2 = gs.order_card.get_global_rect()
		var f: Font = pick.get_theme_font("font")
		var fs: int = pick.get_theme_font_size("font_size")
		var widest := 0.0
		for n in names:
			widest = maxf(widest, f.get_string_size(str(n), HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
		var shown: float = f.get_string_size(pick.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		p.ok(idx >= 0 and (s.sheet().packets[idx] as Types.Packet).stance == "charge" and pick.text == "⚔ Charge", "%s: picked, the attack stands under \"Charge\" and the picker says so, with its ⚔" % sc[2])
		p.ok(Rect2(Vector2.ZERO, gs.size).encloses(card) and card.encloses(pick.get_global_rect()) and shown + 24.0 <= pick.size.x, "%s: the card stays in the window, and the picker holds its word whole (%.0f of %.0f px)" % [sc[2], shown, pick.size.x])
		pick.show_popup()
		await p.frames(6)
		var pop: PopupMenu = pick.get_popup()
		var pr := Rect2(Vector2(pop.position), Vector2(pop.size))
		var win := Rect2(Vector2.ZERO, Vector2(p.get_window().size))
		p.ok(pop.visible and win.encloses(pr) and pr.size.x >= widest, "%s: its list opened stands in the window, wide enough for the longest order (%s)" % [sc[2], str(pr)])
		await _snap("charge_%s" % _tag(sc))
		pop.hide()
		await p.frames(2)


func _picker() -> OptionButton:
	for c in gs.order_card.find_children("*", "OptionButton", true, false):
		if (c as OptionButton).is_visible_in_tree():
			return c
	return null


# ------------------------------------------------------------------ the war

func _settle() -> void:
	if s != null and is_instance_valid(s):
		await _until(func(): return s.phase != Session.Phase.RESOLVING, 120)
		await p.frames(3)


func _war(seed: int, more: Dictionary) -> void:
	## a three-seat war on the Known World, dealt, walked to round 1's recruits
	await _settle()
	var cfg := {"map": MAP, "seed": seed, "length": "standard", "timer": 0, "deal": "random", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"},
		{"id": "green", "name": "Governor Quill", "kind": "ai", "ai": "quill", "portrait": "quill"}]}
	for k in more.keys():
		cfg[k] = more[k]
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


func _next_round() -> void:
	## Dad's sheet sealed as it stands (recruits placed, no attacks), the round fought and told, on to the next orders
	s.auto_deploy()
	if s.plan_step != "orders":
		s.begin_orders()
	s.lock()
	await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")), 2400)
	gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.RECAP, 600)
	await p.frames(6)
	gs.recap.continue_pressed.emit()
	await _until(func(): return s.phase == Session.Phase.MANEUVER or s.phase == Session.Phase.PLANNING, 900)
	if s.phase == Session.Phase.MANEUVER:
		s.lock()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 900)


func _said(ws: Array) -> String:
	return ", ".join(ws.map(func(w): return Facts.headline(s, w)))


# ------------------------------------------------------------------ the screen

func _label_with(root: Variant, words: String) -> bool:
	if root == null or not is_instance_valid(root) or words == "":
		return false
	for c in (root as Node).find_children("*", "Label", true, false):
		if (c as Label).is_visible_in_tree() and (c as Label).text.contains(words):
			return true
	return false


func _clear_of_roster(r: Rect2) -> bool:
	for pid in gs.roster._rows.keys():
		if ((gs.roster._rows[pid]["panel"]) as Control).get_global_rect().intersects(r):
			return false
	return true


func _on(sc: Array) -> void:
	var win: Window = p.get_window()
	var size: Vector2i = sc[0]
	if win.size != size or absf(win.content_scale_factor - float(sc[1])) > 0.001:
		win.mode = Window.MODE_WINDOWED
		win.size = size
		Settings.data["ui_scale"] = sc[1]
		Settings.apply()
		await p.frames(10)


func _tag(sc: Array) -> String:
	return str(sc[2]).replace(" ", "_")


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


func _until(cond: Callable, most: int) -> void:
	var guard := 0
	while not cond.call() and guard < most:
		guard += 1
		await p.frames(1)
