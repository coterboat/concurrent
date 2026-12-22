## v2.7 the Road itself: a campaign sheet on the table, the ten postings standing along a road that
## winds up it to the marshal's baton. A posting not yet reached lies under a wax seal; one that is
## open shows its picture; one that is won wears its medal. The next one to fight is ringed in gold.
## (game/ui/tour_screen.gd puts the dispatch beside it.)
## v2.8: the same sheet carries the Far Postings, the Road's second leg (leg = 2): their own shorter road, numbered on
## from the Road (XI...), their seals broken once five of the Road are won, and at their end the far frontier.
extends Control

const Style := preload("res://game/core/style.gd")
const AssetHooks := preload("res://game/core/asset_hooks.gd") ## v2.8.8: the hooks for assets in review
const Tour := preload("res://game/tour/tour.gd")
const Medal := preload("res://game/ui/tour_medal.gd")

signal picked(id: String)

const INK := Color(0.17, 0.12, 0.08)
const ROUTE := Color(0.60, 0.13, 0.10) ## the road travelled, in a staff officer's red ink
## where each posting stands on the sheet (0 to 1 of it): three legs, the road turning at each end
const SPOTS := [Vector2(0.115, 0.755), Vector2(0.345, 0.81), Vector2(0.575, 0.75), Vector2(0.81, 0.805),
	Vector2(0.875, 0.50), Vector2(0.645, 0.455), Vector2(0.41, 0.51), Vector2(0.175, 0.455),
	Vector2(0.315, 0.165), Vector2(0.58, 0.135)]
const BENDS := {3: Vector2(0.975, 0.67), 7: Vector2(0.045, 0.31)} ## the road's turns, after these postings
const START := Vector2(-0.03, 0.70)
## v2.10: [picture, its middle on the sheet, its width at unit 1]: assets/art/ink_<picture>.webp, clear of the road and its names
const INK_1 := [["mountains", Vector2(0.33, 0.33), 170.0], ["citadel", Vector2(0.69, 0.32), 130.0], ["camp", Vector2(0.45, 0.93), 110.0]]
const INK_2 := [["fleet", Vector2(0.27, 0.50), 190.0], ["woods", Vector2(0.60, 0.50), 150.0], ["citadel", Vector2(0.84, 0.18), 140.0]]
const END := Vector2(0.855, 0.16) ## the baton
## the Far Postings' road: one leg up the sheet, its end the spot after the last posting
const SPOTS2 := [Vector2(0.14, 0.75), Vector2(0.39, 0.80), Vector2(0.64, 0.72), Vector2(0.84, 0.49), Vector2(0.62, 0.30), Vector2(0.36, 0.25)]

var leg := 1 ## which leg the sheet shows (set before it enters the tree)
var road_prog := {} ## the Road's own progress, when the sheet shows the Far Postings (their seals hang on it)
var _open: Array = []

var prog := {}
var selected := ""
var inviting := ""
var baton_won := false
var stations := {} ## posting id -> its station (the probe reads their rects and states)
var _t := 0.0
var _baton_t := -1.0 ## the baton being handed over, 0 to 1


func postings() -> Array:
	return Tour.postings_of(leg)


func _ready() -> void:
	clip_contents = true
	var list: Array = postings()
	for i in list.size():
		var st := Station.new()
		st.road = self
		st.index = i
		st.p = list[i]
		st.id = str(st.p["id"])
		st.num = Tour.number_of(st.id)
		stations[st.id] = st
		add_child(st)
	resized.connect(_place)
	_place()
	refresh()


func show_progress(p_prog: Dictionary, p_selected: String, p_inviting: String, p_road: Dictionary = {}) -> void:
	prog = p_prog
	selected = p_selected
	inviting = p_inviting
	if not p_road.is_empty():
		road_prog = p_road
	baton_won = Tour.baton(prog) if leg == 1 else Tour.leg2_done(prog)
	refresh()


func refresh() -> void:
	var open: Array = []
	if not prog.is_empty():
		open = Tour.open_ids(prog) if leg == 1 else Tour.leg2_open_ids(road_prog, prog)
	_open = open
	for id in stations.keys():
		var st: Station = stations[id]
		st.open = open.has(id)
		st.medal = str((prog.get(id, {}) as Dictionary).get("medal", ""))
		st.chosen = id == selected
		st.inviting = id == inviting
		var p: Dictionary = st.p
		st.tooltip_text = "%s %s: %s
%s" % [st.num, str(p["name"]), str(p["task"]),
			("Under seal." if not st.open else ("%s won here." % str(Tour.MEDAL_NAMES[st.medal]) if st.medal != "" else "Open, not won yet. " + Tour.open_rule_words(leg == 2)))]
		st.wake()
	queue_redraw()


func select(id: String) -> void:
	selected = id
	for k in stations.keys():
		(stations[k] as Station).chosen = k == id
		(stations[k] as Station).queue_redraw()


func strike(id: String, from: String) -> void:
	## the medal just won is struck into its place (the station shows `from` until it lands)
	if stations.has(id):
		(stations[id] as Station).strike(from)


func break_seal(id: String, wait: float = 0.0) -> void:
	## the seal on a posting just earned cracks and falls away (after `wait` seconds: one beat at a time)
	if stations.has(id):
		(stations[id] as Station).break_seal(wait)


func hand_baton() -> void:
	_baton_t = 0.0
	set_process(true)


func settled() -> bool:
	## nothing on the sheet is still moving (the probe waits on it)
	if _baton_t >= 0.0:
		return false
	for k in stations.keys():
		if (stations[k] as Station).moving():
			return false
	return true


func unit() -> float:
	## the sheet's own scale: 1 on the house window, smaller where Large text leaves it less room
	return clampf(minf(size.x / 860.0, size.y / 720.0), 0.74, 1.12)


func spot(i: int) -> Vector2:
	return (SPOTS[i] if leg == 1 else SPOTS2[mini(i, SPOTS2.size() - 1)]) * size


func _end() -> Vector2:
	## where the road ends: the baton, or past the Far Postings' last
	return END if leg == 1 else SPOTS2[mini(postings().size(), SPOTS2.size() - 1)]


func _place() -> void:
	var u: float = unit()
	for id in stations.keys():
		var st: Station = stations[id]
		st.u = u
		st.size = Vector2(minf(172.0 * u, size.x * 0.222), 146.0 * u)
		st.position = spot(st.index) - Vector2(st.size.x * 0.5, 44.0 * u)
		st.queue_redraw()
	queue_redraw()


func _process(delta: float) -> void:
	_t += delta
	if _baton_t >= 0.0:
		_baton_t += delta / 1.4
		if _baton_t >= 1.0:
			_baton_t = -1.0
		queue_redraw()
	elif baton_won:
		queue_redraw() ## the baton's slow gleam
	else:
		set_process(false)


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and is_visible_in_tree():
		set_process(true)


# ------------------------------------------------------------------ the sheet

func _road() -> Array:
	## the road as a line of points, and where on it each posting stands: [points, [index per posting], end index]
	var through: Array = [START * size]
	var at: Array = []
	for i in postings().size():
		at.append(through.size())
		through.append(spot(i))
		if leg == 1 and BENDS.has(i):
			through.append((BENDS[i] as Vector2) * size)
	through.append(_end() * size)
	var pts := PackedVector2Array()
	var marks: Array = []
	const STEPS := 14
	for k in range(through.size() - 1):
		var p0: Vector2 = through[maxi(k - 1, 0)]
		var p1: Vector2 = through[k]
		var p2: Vector2 = through[k + 1]
		var p3: Vector2 = through[mini(k + 2, through.size() - 1)]
		if at.has(k):
			marks.append(pts.size())
		for j in STEPS:
			var t: float = float(j) / STEPS
			pts.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t * t + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t * t * t))
	pts.append(through[-1])
	return [pts, marks, pts.size() - 1]


func _dashes(pts: PackedVector2Array, from: int, to: int, on: float, off: float, col: Color, width: float) -> void:
	var run := 0.0
	var draw_on := true
	for i in range(from, mini(to, pts.size() - 1)):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var seg: float = a.distance_to(b)
		var done := 0.0
		while done < seg:
			var left: float = (on if draw_on else off) - run
			var step: float = minf(left, seg - done)
			if draw_on:
				draw_line(a.lerp(b, done / seg), a.lerp(b, (done + step) / seg), col, width, true)
			done += step
			run += step
			if run >= (on if draw_on else off) - 0.001:
				run = 0.0
				draw_on = not draw_on


func _draw() -> void:
	var u: float = unit()
	var sheet := Rect2(Vector2.ZERO, size)
	var paper: Texture2D = Style.tex("res://assets/tex/parchment.webp")
	if paper != null:
		draw_texture_rect(paper, sheet, false, Color(0.97, 0.92, 0.82))
	else:
		draw_rect(sheet, Color(0.86, 0.78, 0.62))
	## the sheet's edge, browned by years in a dispatch case, and a ruled border in ink
	for i in 7:
		draw_rect(sheet.grow(-float(i) * 3.0 - 1.5), Color(0.36, 0.2, 0.07, 0.16 - float(i) * 0.022), false, 4.0)
	draw_rect(sheet.grow(-13.0 * u), Color(INK, 0.55), false, 2.0)
	draw_rect(sheet.grow(-18.0 * u), Color(INK, 0.28), false, 1.0)
	for v in (INK_1 if leg == 1 else INK_2): ## v2.10: the country between the postings, in the chart-maker's ink
		var pic: Texture2D = Style.tex("res://assets/art/ink_%s.webp" % str(v[0]))
		if pic != null:
			var wide: float = float(v[2]) * u
			var box := Vector2(wide, wide * float(pic.get_height()) / float(pic.get_width()))
			draw_texture_rect(pic, Rect2((v[1] as Vector2) * size - box * 0.5, box), false, Color(0.75, 0.55, 0.35, 0.5))
	var rose: Texture2D = Style.tex("res://assets/art/chart_rose.png")
	if rose != null:
		var rr: float = 52.0 * u
		draw_texture_rect(rose, Rect2(Vector2(0.085 * size.x, 0.115 * size.y) - Vector2(rr, rr), Vector2(rr, rr) * 2.0), false, Color(1, 1, 1, 0.9))
	## the road: its bed, then the part travelled in red ink and the part ahead in faint dots
	var road: Array = _road()
	var pts: PackedVector2Array = road[0]
	var marks: Array = road[1]
	draw_polyline(pts, Color(0.42, 0.27, 0.12, 0.2), 15.0 * u, true)
	draw_polyline(pts, Color(0.95, 0.9, 0.78, 0.35), 9.0 * u, true)
	var reach := -1 ## the furthest posting whose seal is broken
	var list: Array = postings()
	for i in list.size():
		if _open.has(str(list[i]["id"])):
			reach = i
	var upto: int = int(road[2]) if baton_won else (int(marks[reach]) if reach >= 0 and reach < marks.size() else 0)
	_dashes(pts, 0, upto, 13.0 * u, 8.0 * u, Color(ROUTE, 0.85), 3.0 * u)
	_dashes(pts, upto, int(road[2]), 3.0 * u, 9.0 * u, Color(INK, 0.38), 2.5 * u)
	if leg == 1:
		_baton(END * size, u)
	else:
		_frontier(_end() * size, u)


func _frontier(c: Vector2, u: float) -> void:
	## the Far Postings' end: a gold star on the sheet, dim until every one of them is won
	var lit: float = 1.0 if baton_won else 0.34
	var fort: Texture2D = Style.icon("road_frontier") ## v2.10: painted (assets/icons/road_frontier.png), else the star
	if baton_won:
		for k in 12:
			var a: float = TAU * float(k) / 12.0 + _t * 0.12
			draw_line(c + Vector2(cos(a), sin(a)) * 30.0 * u, c + Vector2(cos(a), sin(a)) * (46.0 + 6.0 * sin(_t * 1.3 + float(k))) * u, Color(0.86, 0.62, 0.18, 0.5), 3.0 * u, true)
	if fort != null:
		_fit_icon(fort, c, 74.0 * u, 1.0 if baton_won else 0.5)
	else:
		draw_colored_polygon(Style.shape_points("star", c + Vector2(2, 3) * u, 26.0 * u), Color(0, 0, 0, 0.25 * lit))
		draw_colored_polygon(Style.shape_points("star", c, 26.0 * u), Color(0.9, 0.7, 0.26, lit))
		draw_colored_polygon(Style.shape_points("star", c, 14.0 * u), Color(1.0, 0.9, 0.58, lit))
	var f: Font = Style.font("italic")
	var words := "The far frontier"
	var fs: int = int(round(15.0 * u))
	var w: float = f.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(f, c + Vector2(-w * 0.5, 50.0 * u), words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(INK, 0.9 if baton_won else 0.55))


func _baton(c: Vector2, u: float) -> void:
	## the end of the Road: a marshal's baton, dim until every posting is won
	var lit: float = 1.0 if baton_won else 0.34
	var grow: float = 1.0
	if _baton_t >= 0.0:
		lit = lerpf(0.34, 1.0, clampf(_baton_t * 2.0, 0.0, 1.0))
		grow = 1.0 + 0.5 * sin(clampf(_baton_t, 0.0, 1.0) * PI)
	if baton_won or _baton_t >= 0.0:
		## rays behind it
		for k in 16:
			var a: float = TAU * float(k) / 16.0 + _t * 0.12
			var r0: float = 34.0 * u * grow
			var r1: float = (56.0 + 8.0 * sin(_t * 1.3 + float(k))) * u * grow
			draw_line(c + Vector2(cos(a), sin(a)) * r0, c + Vector2(cos(a), sin(a)) * r1, Color(0.86, 0.62, 0.18, 0.55 * lit), 3.0 * u, true)
	var painted: Texture2D = Style.icon("posting_baton") ## v2.10: the baton as it is painted for its posting
	if painted != null:
		_fit_icon(painted, c, 78.0 * u * grow, lerpf(0.5, 1.0, inverse_lerp(0.34, 1.0, lit)))
	else:
		_drawn_baton(c, u, grow, lit)
	var f: Font = Style.font("italic")
	var words := "The marshal's baton"
	var fs: int = int(round(15.0 * u))
	var w: float = f.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	draw_string(f, c + Vector2(-w * 0.5, 58.0 * u), words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(INK, 0.9 if baton_won else 0.55))


func _fit_icon(tex: Texture2D, c: Vector2, side: float, a: float) -> void:
	var k: float = side / maxf(tex.get_width(), tex.get_height())
	var box: Vector2 = Vector2(tex.get_width(), tex.get_height()) * k
	draw_texture_rect(tex, Rect2(c - box * 0.5, box), false, Color(1, 1, 1, a))


func _drawn_baton(c: Vector2, u: float, grow: float, lit: float) -> void:
	draw_set_transform(c, -0.62, Vector2(grow, grow) * u)
	var body := Rect2(-46, -8, 92, 16)
	draw_rect(Rect2(body.position + Vector2(2, 3), body.size), Color(0, 0, 0, 0.3 * lit))
	draw_rect(body, Color(0.11, 0.16, 0.36, lit))
	draw_rect(Rect2(-46, -8, 92, 5), Color(0.24, 0.31, 0.56, lit * 0.9))
	for x in [-52.0, 40.0]:
		draw_rect(Rect2(x, -10, 12, 20), Color(0.9, 0.7, 0.26, lit))
		draw_rect(Rect2(x, -10, 12, 6), Color(1.0, 0.9, 0.58, lit))
	for x in [-26.0, -9.0, 8.0, 25.0]:
		draw_colored_polygon(Style.shape_points("star", Vector2(x, 0.5), 5.2), Color(0.95, 0.78, 0.32, lit))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ------------------------------------------------------------------ a posting on the road

class Station extends Control:
	const Style := preload("res://game/core/style.gd")
	const Tour := preload("res://game/tour/tour.gd")
	const Medal := preload("res://game/ui/tour_medal.gd")
	const INK := Color(0.17, 0.12, 0.08)

	var road: Control
	var id := ""
	var index := 0
	var num := "" ## its number on the Road (I to X), or on along the Far Postings (XI...)
	var p := {}
	var u := 1.0
	var open := false
	var medal := ""
	var chosen := false
	var inviting := false
	var _hover := false
	var _t := 0.0
	var _strike := -1.0 ## the medal landing, 0 to 1
	var _struck_from := "" ## what hung here before it
	var _seal := -1.0 ## the seal breaking, 0 to 1
	var _seal_hold := 0.0 ## seconds the seal still holds before it breaks

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		focus_mode = Control.FOCUS_NONE

	func _ready() -> void:
		mouse_entered.connect(func():
			_hover = true
			queue_redraw())
		mouse_exited.connect(func():
			_hover = false
			queue_redraw())

	func wake() -> void:
		set_process(inviting or moving())
		queue_redraw()

	func moving() -> bool:
		return _strike >= 0.0 or _seal >= 0.0 or _seal_hold > 0.0

	func sealed() -> bool:
		return not open

	func strike(from: String) -> void:
		_struck_from = from
		_strike = 0.0
		set_process(true)

	func break_seal(wait: float = 0.0) -> void:
		_seal_hold = wait
		_seal = 0.0 if wait <= 0.0 else -1.0
		set_process(true)

	func centre() -> Vector2:
		## the middle of its picture, in the road's own space (the road is drawn through it)
		return position + Vector2(size.x * 0.5, 44.0 * u)

	func _gui_input(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			var a := get_tree().root.get_node_or_null("Audio")
			if a:
				a.sfx("click")
			road.picked.emit(id)

	func _process(delta: float) -> void:
		_t += delta
		if _strike >= 0.0:
			_strike += delta / 0.55
			if _strike >= 1.0:
				_strike = -1.0
		if _seal_hold > 0.0:
			_seal_hold -= delta
			if _seal_hold <= 0.0:
				_seal_hold = 0.0
				_seal = 0.0
		elif _seal >= 0.0:
			_seal += delta / 0.9
			if _seal >= 1.0:
				_seal = -1.0
		if not inviting and not moving():
			set_process(false)
		queue_redraw()

	func _draw() -> void:
		var c := Vector2(size.x * 0.5, 44.0 * u)
		var r: float = 37.0 * u * (1.06 if _hover else 1.0)
		var held: bool = _seal_hold > 0.0
		var seal_on: bool = not open or held or _seal >= 0.0
		var breaking: float = clampf(_seal, 0.0, 1.0) if _seal >= 0.0 else 0.0
		## the picture comes up as the seal falls away
		var shown: float = 0.0 if held or not open else (breaking if _seal >= 0.0 else 1.0)
		if inviting and open:
			var pulse: float = 0.5 + 0.5 * sin(_t * 3.2)
			draw_arc(c, r + (9.0 + 4.0 * pulse) * u, 0.0, TAU, 48, Color(Style.GOLD.lightened(0.1), 0.35 + 0.4 * pulse), 3.5 * u, true)
		if chosen:
			draw_circle(c, r + 7.0 * u, Color(1.0, 0.96, 0.82, 0.55))
			draw_arc(c, r + 7.0 * u, 0.0, TAU, 48, Color(0.55, 0.36, 0.08), 3.0 * u, true)
		## a shadow on the paper, then the posting's picture
		draw_set_transform(c + Vector2(0, r * 0.92), 0.0, Vector2(1.0, 0.28))
		draw_circle(Vector2.ZERO, r * 0.9, Color(0.2, 0.12, 0.05, 0.22))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var tex: Texture2D = Style.icon(AssetHooks.posting_icon(p, str(p.get("icon", "flag")))) ## (v2.8.8: its own once installed)
		if tex != null:
			var ts: Vector2 = tex.get_size()
			var k: float = 2.0 * r / maxf(ts.x, ts.y)
			var rect := Rect2(c - ts * k * 0.5, ts * k)
			draw_texture_rect(tex, rect, false, Color(0.5, 0.42, 0.33, 0.3).lerp(Color.WHITE, shown))
		if seal_on:
			_draw_seal(c, 30.0 * u, breaking)
		## its number, on a small plate at the picture's shoulder
		var plate: Vector2 = c + Vector2(-r * 0.86, -r * 0.8)
		draw_circle(plate, 13.5 * u, Color(0.12, 0.09, 0.07, 0.92))
		draw_arc(plate, 13.5 * u, 0.0, TAU, 28, Color(Style.GOLD, 0.9 if open else 0.5), 1.6 * u, true)
		var nf: Font = Style.font("display")
		var ns: int = int(round((13.0 if num.length() < 3 else 10.0) * u))
		var nw: float = nf.get_string_size(num, HORIZONTAL_ALIGNMENT_LEFT, -1, ns).x
		draw_string(nf, plate + Vector2(-nw * 0.5, ns * 0.36), num, HORIZONTAL_ALIGNMENT_LEFT, -1, ns, Color(Style.GOLD.lightened(0.15), 1.0 if open else 0.6))
		## its medal, hung at the other shoulder: struck in when it has just been won
		var hang: Vector2 = c + Vector2(r * 0.82, r * 0.62)
		if _strike >= 0.0:
			if _struck_from != "":
				Medal.paint(self, hang, 15.0 * u, _struck_from, 1.0 - _strike)
			var land: float = 1.0 - pow(1.0 - _strike, 3.0)
			Medal.paint(self, hang, lerpf(46.0, 15.0, land) * u, medal, clampf(_strike * 3.0, 0.0, 1.0))
			if _strike > 0.6:
				draw_arc(hang, (15.0 + 40.0 * (_strike - 0.6)) * u, 0.0, TAU, 32, Color(1.0, 0.9, 0.6, (1.0 - _strike) * 1.6), 2.5 * u, true)
		elif medal != "":
			Medal.paint(self, hang, 15.0 * u, medal)
		## its name and where it is, in ink under the picture
		var f: Font = Style.font("bold")
		var fs: int = int(round(15.5 * u))
		var top: float = c.y + 37.0 * u + 10.0 * u
		var col := Color(INK, 0.95 if open else 0.5)
		var name_text: String = str(p.get("name", ""))
		var w: float = size.x - 4.0
		var name_h: float = f.get_multiline_string_size(name_text, HORIZONTAL_ALIGNMENT_CENTER, w, fs, 2).y
		draw_multiline_string(f, Vector2(2.0, top + f.get_ascent(fs)), name_text, HORIZONTAL_ALIGNMENT_CENTER, w, fs, 2, col)
		var pf: Font = Style.font("italic")
		var ps: int = int(round(13.5 * u))
		draw_string(pf, Vector2(2.0, top + name_h + pf.get_ascent(ps)), Tour.place_of(p), HORIZONTAL_ALIGNMENT_CENTER, w, ps, Color(INK, 0.72 if open else 0.4))

	func _draw_seal(c: Vector2, r: float, breaking: float) -> void:
		## the wax seal over a posting not yet earned; breaking, its halves part and fall
		var seal: Texture2D = Style.icon("seal")
		var fade: float = 1.0 - breaking
		if seal == null:
			draw_circle(c, r, Color(0.62, 0.12, 0.1, fade))
			return
		var ts: Vector2 = seal.get_size()
		for side in [-1.0, 1.0]:
			var src := Rect2(0.0 if side < 0.0 else ts.x * 0.5, 0.0, ts.x * 0.5, ts.y)
			var drift := Vector2(side * 22.0 * breaking, 30.0 * breaking * breaking) * u
			draw_set_transform(c + drift, side * 0.5 * breaking, Vector2.ONE)
			var dst := Rect2(-r if side < 0.0 else 0.0, -r, r, r * 2.0)
			draw_texture_rect_region(seal, dst, src, Color(1, 1, 1, fade))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if breaking > 0.0 and breaking < 0.35:
			## the crack
			draw_line(c + Vector2(-2, -r), c + Vector2(3, r), Color(1.0, 0.92, 0.75, 1.0 - breaking / 0.35), 2.0 * u, true)
