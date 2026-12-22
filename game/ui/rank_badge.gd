## v2.8: the player's rank, worn. A shoulder board drawn in code (the game is whole without a picture of it): navy
## cloth edged in gold lace for the officers, gold bullion for the generals, and on it the rank's device: a lace bar
## for the Ensign, a star for the Lieutenant, two for the Captain, a crown for the Major, a crown and a star for the
## Colonel, a crown and two for the Brigadier, crossed sabres for the General, crossed batons in a wreath for the Marshal.
## Beside it, the rank's name. Its tooltip is the rank's line and what the next one asks.
##
##   const RankBadge := preload("res://game/ui/rank_badge.gd")
##   var b: Control = RankBadge.new()        reads Career.rank() itself when it enters the tree
##   b.font_size = 16                        (the board scales with it; 44 px high at 16)
##   b.words = false                         the board alone (the roster, the setup card)
##   b.rank_id = "colonel"                   a rank of its own (the service record's ladder), shown whatever the record holds
##   b.pressed.connect(func(): …)            clickable when something listens
##   b.main = main                           or: clickable, and a click opens main.show_record() (the title's way)
##   RankBadge.worn() -> bool                is there a rank to wear (the player's own save slot, a war in the record)?
##
## With nothing to wear (a fresh player, a test, a probe: Career.wears()), it stands aside: visible = false.
extends HBoxContainer

const Style := preload("res://game/core/style.gd")
const Career := preload("res://game/core/career.gd")
const AssetHooks := preload("res://game/core/asset_hooks.gd")

signal pressed

var font_size := 16
var words := true
var rank_id := "" ## "" reads the record; a rank's id shows that rank
var dim := false ## a rank not yet held (the ladder): drawn in shadow
var main: Node = null: ## the game's main: set, a click opens its service record (the shell lane's title, v2.8)
	set(v):
		main = v
		if _board != null and is_inside_tree():
			refresh()

var _board: Control
var _label: Label


static func worn() -> bool:
	return Career.wears()


func _init() -> void:
	## (its parts are made at once, so it can be read before it is in the tree; what it shows is read in refresh())
	add_theme_constant_override("separation", 6)
	mouse_filter = Control.MOUSE_FILTER_PASS
	_board = _Board.new()
	_board.name = "Board"
	_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_board.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	add_child(_board)
	_label = Style.label("", font_size, Style.GOLD, "display")
	_label.name = "Words"
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)


func _ready() -> void:
	refresh()


func refresh() -> void:
	## the rank as the record has it now (or the one handed in), and whether there is one to wear. Called when it enters
	## the tree; again after font_size, words, rank_id or dim change, or the record does
	var r: Dictionary = {}
	if rank_id != "":
		for x in Career.RANKS:
			if str(x["id"]) == rank_id:
				r = {"id": x["id"], "name": x["name"], "line": x["line"], "asks": "", "next": ""}
	elif Career.wears():
		r = Career.rank()
	visible = not r.is_empty()
	if r.is_empty():
		return
	var h: float = maxf(26.0, round(float(font_size) * 2.75))
	_board.custom_minimum_size = Vector2(round(h * 0.56), h)
	(_board as _Board).id = str(r["id"])
	(_board as _Board).dim = dim
	_board.queue_redraw()
	_label.visible = words
	_label.text = str(r["name"])
	_label.add_theme_font_size_override("font_size", font_size)
	_label.add_theme_color_override("font_color", Style.MUTED if dim else Style.GOLD)
	var tip: String = "%s. %s" % [str(r["name"]), str(r.get("line", ""))]
	if str(r.get("next", "")) != "" and str(r.get("asks", "")) != "":
		tip += "\nNext, %s: %s." % [str(r["next"]), str(r["asks"]).trim_suffix(".")]
	tooltip_text = tip
	var listened: bool = _clickable()
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if listened else Control.CURSOR_ARROW
	custom_minimum_size.y = maxf(44.0 if listened else 0.0, h)


func _notification(what: int) -> void:
	## (the pointing hand also when `pressed` was connected after the badge entered the tree)
	if what == NOTIFICATION_MOUSE_ENTER:
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if _clickable() else Control.CURSOR_ARROW


func _clickable() -> bool:
	return not pressed.get_connections().is_empty() or (main != null and main.has_method("show_record"))


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and _clickable():
		accept_event()
		pressed.emit()
		if main != null and main.has_method("show_record"):
			main.show_record()


class _Board:
	extends Control
	## the shoulder board itself, drawn to its size (about 0.56 wide for 1 high)
	var id := "ensign"
	var dim := false

	const NAVY := Color(0.10, 0.15, 0.30)
	const LACE := Color(0.86, 0.69, 0.34)
	const LACE_LIGHT := Color(1.0, 0.9, 0.6)
	const BULLION := Color(0.80, 0.62, 0.26)
	const SILVER := Color(0.88, 0.89, 0.92)
	const RED := Color(0.62, 0.12, 0.10)

	func _draw() -> void:
		var w: float = size.x
		var h: float = size.y
		var a: float = 0.42 if dim else 1.0
		## v2.8.8: the rank's painted board once it's installed (assets/ranks/<id>.webp, in review), fitted to the drawn
		## board's size; until then the board drawn in code
		var painted: String = AssetHooks.rank_board(id, h)
		if painted != "" and Style.tex(painted) != null:
			texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS ## (384 px art worn at 44: its imports carry mipmaps)
			var tx: Texture2D = Style.tex(painted)
			var k: float = minf(w / tx.get_width(), h / tx.get_height())
			var sz := Vector2(tx.get_width(), tx.get_height()) * k
			draw_texture_rect(tx, Rect2((Vector2(w, h) - sz) * 0.5, sz), false, Color(1, 1, 1, a))
			return
		var generals: bool = id == "general" or id == "marshal"
		var cloth: Color = BULLION if generals else NAVY
		## the board: a strap with a rounded top where the button sits, square at the shoulder's seam
		var r: float = w * 0.5
		var pts := PackedVector2Array()
		for k in 13:
			var t: float = PI + PI * float(k) / 12.0
			pts.append(Vector2(r + cos(t) * r, r + sin(t) * r))
		pts.append(Vector2(w, h))
		pts.append(Vector2(0, h))
		draw_colored_polygon(pts, Color(cloth, a))
		var edge := pts.duplicate()
		edge.append(pts[0])
		draw_polyline(edge, Color(LACE if not generals else LACE_LIGHT, a), maxf(1.5, w * 0.08), true)
		## its button, at the top
		draw_circle(Vector2(r, r * 0.95), w * 0.13, Color(LACE_LIGHT, a))
		draw_circle(Vector2(r, r * 0.95), w * 0.07, Color(LACE.darkened(0.25), a))
		## the device, from the seam up
		var dev: Color = Color(SILVER if generals else LACE_LIGHT, a)
		var cx: float = w * 0.5
		var s: float = w * 0.24 ## a star's radius
		match id:
			"ensign":
				draw_rect(Rect2(w * 0.14, h * 0.70, w * 0.72, h * 0.07), dev)
			"lieutenant":
				_star(Vector2(cx, h * 0.70), s, dev)
			"captain":
				_star(Vector2(cx, h * 0.76), s, dev)
				_star(Vector2(cx, h * 0.52), s, dev)
			"major":
				_crown(Vector2(cx, h * 0.70), w * 0.36, dev)
			"colonel":
				_star(Vector2(cx, h * 0.80), s * 0.9, dev)
				_crown(Vector2(cx, h * 0.53), w * 0.34, dev)
			"brigadier":
				_star(Vector2(cx, h * 0.84), s * 0.82, dev)
				_star(Vector2(cx, h * 0.66), s * 0.82, dev)
				_crown(Vector2(cx, h * 0.45), w * 0.32, dev)
			"general":
				_crossed(Vector2(cx, h * 0.72), w * 0.36, Color(SILVER, a), Color(0.35, 0.22, 0.12, a), false)
				_star(Vector2(cx, h * 0.45), s * 0.85, Color(SILVER, a))
			"marshal":
				_wreath(Vector2(cx, h * 0.66), w * 0.40, Color(0.2, 0.42, 0.2, a))
				_crossed(Vector2(cx, h * 0.66), w * 0.34, Color(RED, a), Color(LACE_LIGHT, a), true)

	func _star(c: Vector2, r: float, col: Color) -> void:
		var p := PackedVector2Array()
		for k in 10:
			var t: float = -PI * 0.5 + PI * float(k) / 5.0
			var rr: float = r if k % 2 == 0 else r * 0.45
			p.append(c + Vector2(cos(t), sin(t)) * rr)
		draw_colored_polygon(p, col)

	func _crown(c: Vector2, half: float, col: Color) -> void:
		## a band, three points above it with a pearl on each
		var band := Rect2(c.x - half, c.y, half * 2.0, half * 0.42)
		draw_rect(band, col)
		var p := PackedVector2Array([Vector2(c.x - half, c.y + 0.5), Vector2(c.x - half, c.y - half * 0.7), Vector2(c.x - half * 0.5, c.y - half * 0.15),
			Vector2(c.x, c.y - half * 0.95), Vector2(c.x + half * 0.5, c.y - half * 0.15), Vector2(c.x + half, c.y - half * 0.7), Vector2(c.x + half, c.y + 0.5)])
		draw_colored_polygon(p, col)
		for x in [-half, 0.0, half]:
			var top: float = c.y - (half * 0.95 if x == 0.0 else half * 0.7)
			draw_circle(Vector2(c.x + x, top - half * 0.12), half * 0.16, col)

	func _crossed(c: Vector2, half: float, blade: Color, ends: Color, batons: bool) -> void:
		## two sabres (or two batons) crossed in a saltire
		var lw: float = maxf(1.5, half * (0.34 if batons else 0.18))
		for sgn in [-1.0, 1.0]:
			var a := c + Vector2(-half * sgn, half)
			var b := c + Vector2(half * sgn, -half)
			draw_line(a, b, blade, lw, true)
			if batons:
				draw_circle(a, lw * 0.6, ends)
				draw_circle(b, lw * 0.6, ends)
			else:
				## the hilt's guard, across the blade near its foot
				var g := a.lerp(b, 0.2)
				var n := (b - a).orthogonal().normalized() * half * 0.22
				draw_line(g - n, g + n, ends, lw * 1.2, true)
				draw_line(a, a.lerp(b, 0.18), ends, lw * 1.4, true)

	func _wreath(c: Vector2, r: float, col: Color) -> void:
		draw_arc(c, r, PI * 0.15, PI * 0.85, 12, col, maxf(1.5, r * 0.22), true)
		draw_arc(c, r, PI * 1.15, PI * 1.35, 6, col, maxf(1.5, r * 0.18), true)
		draw_arc(c, r, PI * 1.65, PI * 1.85, 6, col, maxf(1.5, r * 0.18), true)
