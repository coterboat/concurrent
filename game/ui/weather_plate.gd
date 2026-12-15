## v2.8 the forecast on the table (the war lane, docs/v28/war.md). With weather on (the rules lane's rule 25, off in
## Standard), a plate in the strip the map keeps clear, top left, under the round's own (and under the crowns or
## the sealed order, when the war has one):
##   WEATHER      THIS ROUND  Storm over the Westreach / No crossing by sea touches it.
##                NEXT ROUND  Mud in the Heartland / Every border into it holds six at a time.
## readable at a glance while the orders are written, each row with its sign (assets/hud/weather_<kind>.png, or drawn: a
## cloud and rain, mud, a flake). A
## forecast that changes flashes its row as the orders open, silently: the advisor's forecast line is the voices
## lane's (table_talk.gd forecast()), and the plate only names the land his voice can't.
## It also dresses the map: this round's region wears its weather (game/board/weather_marks.gd), and the crossings
## the storm closes are drawn closed. With weather off nothing here shows or touches the map.
## game_screen.gd makes one and gives it the screen (attach). Display only.
extends Node

const Style := preload("res://game/core/style.gd")
const Session := preload("res://game/core/session.gd")
const Facts := preload("res://game/ui/weather_facts.gd")

const WIDE := 250.0
const SHOWN := [Session.Phase.OPENING, Session.Phase.PLANNING, Session.Phase.MANEUVER, Session.Phase.RESOLVING, Session.Phase.CINEMA, Session.Phase.RECAP]
const FLASH_MS := 1400

var gs: Control
var panel: PanelContainer
var shown_now: Array = [] ## what the plate shows (the probe reads these)
var shown_next: Array = []
var words: Array = [] ## the rows' words as shown, [head, headline, effect] each (the probe reads it)
var flashed := 0 ## times the forecast's row has flashed this war (the probe reads it)
var _box: VBoxContainer
var _next_row: Control
var _sig := ""
var _wear_sig := ""
var _forecast_seen := "" ## the forecast as last flashed (a new one flashes as the orders open)
var _flash_from := 0


func attach(p_gs: Control) -> void:
	gs = p_gs
	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Style.flat(Color(0.03, 0.045, 0.08, 0.86), Color(Style.GOLD, 0.45), 1, 8, 10))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.custom_minimum_size = Vector2(WIDE, 0)
	panel.visible = false
	gs.add_child(panel)
	gs.move_child(panel, gs.roster.get_index()) ## over the map, under everything that opens over the table
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 4)
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(_box)
	gs.session.phase_changed.connect(_on_phase)


func bottom() -> float:
	## where the plate ends (the watcher's plate stands under it)
	return panel.position.y + panel.size.y if panel != null and panel.visible else 0.0


func _process(_delta: float) -> void:
	if gs == null or gs.session == null or gs.session.world == null or gs.is_queued_for_deletion():
		return
	var s: Node = gs.session
	if not Facts.on(s) or not s.phase in SHOWN:
		if panel.visible:
			panel.visible = false
		_wear(s, false)
		return
	var nw: Array = Facts.now(s)
	var nx: Array = Facts.next(s)
	var sig: String = JSON.stringify([nw, nx, s.phase == Session.Phase.OPENING])
	if sig != _sig:
		_sig = sig
		_fill(s, nw, nx)
	_wear(s, true)
	if not panel.visible:
		panel.visible = true
	_place()
	if _next_row != null:
		var t: int = Time.get_ticks_msec() - _flash_from
		var k: float = 0.0
		if _flash_from > 0 and t < FLASH_MS:
			k = 0.5 + 0.5 * sin(float(t) / 1000.0 * TAU * 2.0)
		_next_row.modulate = Color(1, 1, 1).lerp(Color(1.5, 1.4, 1.1), k)


func _on_phase(ph: int) -> void:
	if ph != Session.Phase.PLANNING or gs == null:
		return
	var s: Node = gs.session
	if not Facts.on(s):
		return
	var nx: Array = Facts.next(s)
	var f: String = JSON.stringify(nx)
	if nx.is_empty() or f == _forecast_seen:
		_forecast_seen = f
		return
	_forecast_seen = f
	_flash_from = Time.get_ticks_msec()
	flashed += 1


func _place() -> void:
	## under the round's plate and whatever the war keeps under it (the crowns, the sealed order)
	var round_plate: Control = gs._plate_map.get_parent().get_parent()
	var y: float = round_plate.position.y + round_plate.size.y + 8.0
	if gs.get("objective") != null:
		var ob: float = gs.objective.bottom()
		if ob > 0.0:
			y = ob + 8.0
	var at := Vector2(round_plate.position.x, y)
	if not panel.position.is_equal_approx(at):
		panel.position = at


func _fill(s: Node, nw: Array, nx: Array) -> void:
	shown_now = nw.duplicate(true)
	shown_next = nx.duplicate(true)
	words = []
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	_next_row = null
	_box.add_child(Style.label("WEATHER", 13, Style.GOLD, "display"))
	_row(s, "THIS ROUND", nw)
	_next_row = _row(s, "NEXT ROUND", nx)


func _row(s: Node, head: String, ws: Array) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(h)
	var kind: String = str(ws[0]["kind"]) if not ws.is_empty() else ""
	var g := Glyph.new()
	g.kind = kind
	g.custom_minimum_size = Vector2(28, 28)
	g.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	h.add_child(g)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -1)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(v)
	v.add_child(Style.label(head, 11, Style.PARCH, "bold"))
	if ws.is_empty():
		var fair := Style.label("Fair skies", 16, Style.CREAM, "display")
		v.add_child(fair)
		words.append([head, "Fair skies", ""])
		return h
	for w in ws:
		var line: String = Facts.headline(s, w)
		var big := Style.label(line, 15, Facts.colour(str(w["kind"])), "display")
		big.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		big.add_theme_constant_override("line_spacing", -6) ## (the display face's lines stand far apart when a long name wraps)
		big.custom_minimum_size = Vector2(WIDE - 64, 0)
		v.add_child(big)
		var what := Style.label(Facts.effect(str(w["kind"]), head == "NEXT ROUND"), 13, Style.CREAM)
		what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		what.custom_minimum_size = Vector2(WIDE - 64, 0)
		v.add_child(what)
		words.append([head, line, what.text])
	return h


func _wear(s: Node, on: bool) -> void:
	## the map wears this round's weather (as the plate's THIS ROUND row has it); with weather off, nothing
	var b: Control = gs.board
	if b == null or b.get("weather") == null:
		return
	var lands: Dictionary = Facts.lands(s, Facts.now(s)) if on else {}
	var closed: Array = Facts.closed_lanes(s, b.art.lanes) if on and b.art != null else []
	var sig: String = JSON.stringify([lands, closed])
	if sig == _wear_sig:
		return
	_wear_sig = sig
	b.weather = lands
	b.weather_closed = closed
	b.refresh()


## the row's mark: a cloud and its rain, a churned rut of mud, a flake; an empty sky for fair
class Glyph extends Control:
	const Facts := preload("res://game/ui/weather_facts.gd")
	const Style := preload("res://game/core/style.gd")
	var kind := ""

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		## its picture when one is installed (tools/ludo/v28w_content.py), else drawn here
		var pic: Texture2D = Style.tex("res://assets/hud/weather_%s.png" % kind) if kind != "" else null
		if pic != null:
			draw_texture_rect(pic, Rect2(Vector2.ZERO, size), false)
			return
		var c: Vector2 = size * 0.5
		var r: float = minf(size.x, size.y) * 0.5
		draw_circle(c, r, Color(0, 0, 0, 0.35))
		var col: Color = Facts.colour(kind)
		match kind:
			"storm":
				for p in [Vector2(-0.35, -0.12), Vector2(0.0, -0.3), Vector2(0.32, -0.1)]:
					draw_circle(c + p * r, r * 0.34, Color(0.72, 0.76, 0.86))
				draw_rect(Rect2(c + Vector2(-0.6, -0.12) * r, Vector2(1.2, 0.3) * r), Color(0.72, 0.76, 0.86))
				for i in 3:
					var x: float = (-0.4 + 0.4 * i) * r
					draw_line(c + Vector2(x, 0.3 * r), c + Vector2(x - 0.18 * r, 0.75 * r), col, 2.0, true)
			"mud":
				draw_circle(c + Vector2(0, 0.15) * r, r * 0.62, Color(0.4, 0.28, 0.16))
				for i in 3:
					var y: float = (-0.1 + 0.25 * i) * r
					draw_arc(c + Vector2(0, y), r * (0.25 + 0.1 * i), PI * 0.15, PI * 0.85, 8, col, 1.6, true)
			"snow":
				for i in 3:
					var a: float = PI / 3.0 * i
					var d := Vector2(cos(a), sin(a)) * r * 0.7
					draw_line(c - d, c + d, col, 2.0, true)
				draw_circle(c, r * 0.14, col)
			_:
				draw_circle(c, r * 0.36, Color(1.0, 0.86, 0.45, 0.9))
