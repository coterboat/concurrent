## v2.7: a decoration, drawn. Its picture when one is installed (assets/medals/<id>.webp); until then
## it is drawn here from its entry in Career.MEDALS: a ribbon in its colours, a body in its metal and
## shape, and its device. One not yet earned is its outline in the case, waiting.
##   var m := Medal.new(); m.setup("latchkey", true, 2); m.custom_minimum_size = Vector2(72, 104)
extends Control

const Style := preload("res://game/core/style.gd")
const Career := preload("res://game/core/career.gd")

const ART := "res://assets/medals/%s.webp"
const METALS := {
	"gold": [Color(0.86, 0.69, 0.34), Color(1.0, 0.9, 0.6), Color(0.5, 0.36, 0.13)],
	"silver": [Color(0.76, 0.78, 0.82), Color(0.96, 0.97, 1.0), Color(0.36, 0.39, 0.45)],
	"bronze": [Color(0.72, 0.47, 0.27), Color(0.93, 0.7, 0.46), Color(0.36, 0.21, 0.1)],
	"iron": [Color(0.44, 0.46, 0.5), Color(0.68, 0.71, 0.76), Color(0.17, 0.18, 0.21)],
}

var id := ""
var earned := true
var count := 1 ## times won: a small ×n beside it from the second
var spec: Dictionary = {} ## the medal's entry (Career.medal(id)), or one handed in (a posting's medal)
var glint := -1.0: ## 0..1: a light crossing it once, as it is pinned on
	set(v):
		glint = v
		queue_redraw()


func setup(p_id: String, p_earned: bool = true, p_count: int = 1, p_spec: Dictionary = {}) -> void:
	id = p_id
	earned = p_earned
	count = p_count
	spec = p_spec if not p_spec.is_empty() else Career.medal(p_id)
	if custom_minimum_size == Vector2.ZERO:
		custom_minimum_size = Vector2(72, 104)
	queue_redraw()


func pictured() -> bool:
	return id != "" and Style.tex(ART % id) != null


func _draw() -> void:
	if spec.is_empty():
		return
	var art: Texture2D = Style.tex(ART % id) if id != "" else null
	if art != null:
		var ts: Vector2 = art.get_size()
		var k: float = minf(size.x / ts.x, size.y / ts.y)
		var r := Rect2((size - ts * k) * 0.5, ts * k)
		draw_texture_rect(art, r, false, Color.WHITE if earned else Color(0.02, 0.03, 0.05, 0.6))
		_extras()
		return
	var s: float = minf(size.x / 72.0, size.y / 104.0)
	var cx: float = size.x * 0.5
	var top: float = (size.y - 104.0 * s) * 0.5
	var c := Vector2(cx, top + 70.0 * s)
	var r: float = 27.0 * s
	var metal: Array = METALS.get(str(spec.get("metal", "gold")), METALS["gold"])
	var ghost := Color(Style.MUTED, 0.5)
	## the ribbon, hung from its bar and drawn in to the ring
	var rib: Array = spec.get("ribbon", ["9c2b22", "e6dcc4"])
	var rw: float = 34.0 * s
	var r_top: float = top + 4.0 * s
	var r_bot: float = top + 36.0 * s
	var poly := PackedVector2Array([Vector2(cx - rw * 0.5, r_top), Vector2(cx + rw * 0.5, r_top), Vector2(cx + rw * 0.5, r_bot), Vector2(cx, r_bot + 8.0 * s), Vector2(cx - rw * 0.5, r_bot)])
	if earned:
		var n: int = rib.size()
		for i in n:
			var x0: float = cx - rw * 0.5 + rw * float(i) / float(n)
			var x1: float = cx - rw * 0.5 + rw * float(i + 1) / float(n)
			## each stripe runs down to the ribbon's point
			var y0: float = r_bot + 8.0 * s * (1.0 - absf(x0 - cx) / (rw * 0.5))
			var y1: float = r_bot + 8.0 * s * (1.0 - absf(x1 - cx) / (rw * 0.5))
			var pts := PackedVector2Array([Vector2(x0, r_top), Vector2(x1, r_top), Vector2(x1, y1)])
			if x0 < cx and x1 > cx:
				pts.append(Vector2(cx, r_bot + 8.0 * s))
			pts.append(Vector2(x0, y0))
			draw_colored_polygon(pts, Color(str(rib[i])))
		draw_rect(Rect2(cx - rw * 0.5, r_top, rw * 0.22, r_bot - r_top), Color(1, 1, 1, 0.08), true)
		draw_rect(Rect2(cx + rw * 0.28, r_top, rw * 0.22, r_bot - r_top), Color(0, 0, 0, 0.14), true)
		_outline(poly, Color(0, 0, 0, 0.55), 1.2 * s)
		draw_rect(Rect2(cx - rw * 0.5 - 2.0 * s, r_top - 3.0 * s, rw + 4.0 * s, 5.0 * s), metal[2], true)
		draw_rect(Rect2(cx - rw * 0.5 - 2.0 * s, r_top - 3.0 * s, rw + 4.0 * s, 2.0 * s), metal[0], true)
		draw_arc(Vector2(cx, r_bot + 9.0 * s), 4.0 * s, 0, TAU, 16, metal[2], 2.2 * s, true)
		draw_arc(Vector2(cx, r_bot + 9.0 * s), 4.0 * s, PI, TAU, 10, metal[1], 1.2 * s, true)
	else:
		_outline(poly, ghost, 1.3 * s)
		draw_arc(Vector2(cx, r_bot + 9.0 * s), 4.0 * s, 0, TAU, 16, ghost, 1.3 * s, true)
	## the body
	var shape: String = str(spec.get("shape", "disc"))
	var body: PackedVector2Array = _body(shape, c, r)
	if earned:
		draw_colored_polygon(_grown(body, c, 1.5 * s), Color(0, 0, 0, 0.5))
		draw_colored_polygon(body, metal[0])
		_outline(body, metal[2], 1.6 * s)
		if shape == "wreath":
			_leaves(c, r, metal[0], metal[2], s)
		## the field its device sits on, and the light across its upper left
		draw_circle(c, r * 0.62, metal[2].lerp(metal[0], 0.35))
		draw_arc(c, r * 0.62, 0, TAU, 40, metal[1], 1.3 * s, true)
		draw_arc(c, r * 0.56, PI * 0.95, PI * 1.6, 14, Color(1, 1, 1, 0.4), 1.6 * s, true)
		_device(str(spec.get("device", "star")), c, r * 0.46, metal[1], metal[2], s)
	else:
		draw_colored_polygon(body, Color(0, 0, 0, 0.28))
		_outline(body, ghost, 1.3 * s)
		draw_arc(c, r * 0.62, 0, TAU, 40, Color(ghost, 0.3), 1.0 * s, true)
		_device(str(spec.get("device", "star")), c, r * 0.46, Color(ghost, 0.42), Color(ghost, 0.42), s)
	_extras()


func _extras() -> void:
	if earned and count > 1:
		var f := Style.font("bold")
		var txt := "×%d" % count
		var sz: int = int(clampf(size.y * 0.15, 11.0, 18.0))
		var w: float = f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
		var at := Vector2(size.x - w - 1.0, size.y - 3.0)
		draw_string_outline(f, at, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, 5, Color(0, 0, 0, 0.85))
		draw_string(f, at, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, Style.CREAM)
	if glint >= 0.0 and glint <= 1.0:
		var x: float = lerpf(-size.x * 0.6, size.x * 1.2, glint)
		var w2: float = size.x * 0.22
		draw_colored_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x + w2, 0), Vector2(x + w2 - size.y * 0.35, size.y), Vector2(x - size.y * 0.35, size.y)]),
			Color(1, 1, 1, 0.22 * sin(PI * glint)))


func _outline(pts: PackedVector2Array, col: Color, w: float) -> void:
	var closed := pts.duplicate()
	closed.append(pts[0])
	draw_polyline(closed, col, w, true)


func _grown(pts: PackedVector2Array, c: Vector2, by: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in pts:
		out.append(p + (p - c).normalized() * by + Vector2(0, by))
	return out


func _body(shape: String, c: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	match shape:
		"cross":
			## a cross pattée: four arms that widen to their ends
			for k in 4:
				var a: float = float(k) * PI / 2.0 - PI / 2.0
				var out := Vector2(cos(a), sin(a))
				var side := Vector2(-out.y, out.x)
				pts.append(c + out * r * 0.3 - side * r * 0.2)
				pts.append(c + out * r * 1.05 - side * r * 0.52)
				pts.append(c + out * r * 1.05 + side * r * 0.52)
				pts.append(c + out * r * 0.3 + side * r * 0.2)
		"star":
			for i in 16:
				var a2: float = float(i) * TAU / 16.0 - PI / 2.0
				pts.append(c + Vector2(cos(a2), sin(a2)) * (r * 1.08 if i % 2 == 0 else r * 0.74))
		"shield":
			pts = Style.shape_points("shield", c + Vector2(0, -r * 0.08), r * 0.98)
		_:
			for i in 40:
				var a3: float = float(i) * TAU / 40.0
				pts.append(c + Vector2(cos(a3), sin(a3)) * r)
	return pts


func _leaves(c: Vector2, r: float, fill: Color, edge: Color, s: float) -> void:
	## a laurel: two sprays of leaves climbing round the rim to meet at the top
	for side in [-1.0, 1.0]:
		for i in 7:
			var a: float = PI / 2.0 + side * (0.25 + float(i) * 0.38)
			var at: Vector2 = c + Vector2(cos(a), sin(a)) * r * 0.92
			var along := Vector2(cos(a - side * 1.1), sin(a - side * 1.1))
			var across := Vector2(-along.y, along.x)
			var leaf := PackedVector2Array([at - along * r * 0.22, at + across * r * 0.09, at + along * r * 0.22, at - across * r * 0.09])
			draw_colored_polygon(leaf, fill.lightened(0.12))
			_outline(leaf, edge, 0.9 * s)


func _device(name: String, c: Vector2, r: float, ink: Color, shade: Color, s: float) -> void:
	## what the decoration is for, in a few strokes: light metal raised off the field
	var w: float = maxf(1.4, 2.2 * s)
	match name:
		"flag":
			draw_line(c + Vector2(-0.5, 0.8) * r, c + Vector2(-0.5, -0.8) * r, ink, w, true)
			draw_colored_polygon(_at(c, r, [[-0.5, -0.75], [0.7, -0.55], [0.35, -0.3], [0.7, -0.02], [-0.5, -0.08]]), ink)
		"star":
			draw_colored_polygon(Style.shape_points("star", c, r * 0.9), ink)
		"key":
			draw_arc(c + Vector2(-0.42, 0) * r, r * 0.3, 0, TAU, 20, ink, w, true)
			draw_line(c + Vector2(-0.12, 0) * r, c + Vector2(0.8, 0) * r, ink, w, true)
			draw_line(c + Vector2(0.45, 0) * r, c + Vector2(0.45, 0.35) * r, ink, w, true)
			draw_line(c + Vector2(0.72, 0) * r, c + Vector2(0.72, 0.42) * r, ink, w, true)
		"bar":
			_outline(_at(c, r, [[-0.5, -0.75], [0.5, -0.75], [0.5, 0.75], [-0.5, 0.75]]), ink, w * 0.8)
			draw_line(c + Vector2(-0.8, 0) * r, c + Vector2(0.8, 0) * r, ink, w * 1.7, true)
			draw_circle(c + Vector2(0.25, 0) * r, r * 0.13, shade)
		"flame":
			draw_colored_polygon(_at(c, r, [[0, -0.9], [0.38, -0.3], [0.55, 0.25], [0.32, 0.7], [0, 0.85], [-0.32, 0.7], [-0.55, 0.25], [-0.22, -0.08], [-0.16, -0.5]]), ink)
			draw_colored_polygon(_at(c, r, [[0.02, -0.15], [0.22, 0.25], [0.12, 0.6], [-0.12, 0.6], [-0.22, 0.3]]), shade)
		"crown", "crown_cut":
			draw_colored_polygon(_at(c, r, [[-0.75, 0.5], [-0.75, -0.4], [-0.36, 0.05], [0, -0.65], [0.36, 0.05], [0.75, -0.4], [0.75, 0.5]]), ink)
			draw_line(c + Vector2(-0.75, 0.3) * r, c + Vector2(0.75, 0.3) * r, shade, w * 0.7, true)
			if name == "crown_cut":
				draw_line(c + Vector2(-0.85, 0.75) * r, c + Vector2(0.85, -0.8) * r, shade, w * 2.0, true)
				draw_line(c + Vector2(-0.85, 0.75) * r, c + Vector2(0.85, -0.8) * r, ink, w * 0.6, true)
		"ember":
			for i in 8:
				var a: float = float(i) * TAU / 8.0
				draw_line(c + Vector2(cos(a), sin(a)) * r * 0.48, c + Vector2(cos(a), sin(a)) * r * 0.92, ink, w, true)
			draw_circle(c, r * 0.3, ink)
		"die":
			_die(c, r * 0.62, 5, ink, shade)
		"dice":
			_die(c + Vector2(-0.34, -0.2) * r, r * 0.4, 1, ink, shade)
			_die(c + Vector2(0.36, 0.26) * r, r * 0.4, 1, ink, shade)
		"sword":
			draw_line(c + Vector2(-0.38, 0.32) * r, c + Vector2(0.38, 0.32) * r, ink, w * 1.2, true)
			draw_line(c + Vector2(0, 0.32) * r, c + Vector2(0, 0.85) * r, ink, w * 1.2, true)
			draw_colored_polygon(_at(c, r, [[-0.11, 0.3], [0.11, 0.3], [0.13, -0.2], [-0.02, -0.34], [-0.11, -0.16]]), ink)
			draw_colored_polygon(_at(c, r, [[0.2, -0.38], [0.42, -0.3], [0.62, -0.92], [0.34, -0.6]]), ink)
		"scales":
			draw_line(c + Vector2(-0.7, -0.4) * r, c + Vector2(0.7, -0.4) * r, ink, w, true)
			draw_line(c + Vector2(0, -0.6) * r, c + Vector2(0, 0.7) * r, ink, w, true)
			draw_line(c + Vector2(-0.35, 0.72) * r, c + Vector2(0.35, 0.72) * r, ink, w, true)
			for side in [-1.0, 1.0]:
				draw_arc(c + Vector2(0.7 * side, 0.02) * r, r * 0.28, 0, PI, 10, ink, w, true)
				draw_line(c + Vector2(0.7 * side, -0.4) * r, c + Vector2(0.7 * side - 0.28, 0.02) * r, ink, w * 0.5, true)
				draw_line(c + Vector2(0.7 * side, -0.4) * r, c + Vector2(0.7 * side + 0.28, 0.02) * r, ink, w * 0.5, true)
		"square":
			for ix in 3:
				for iy in 3:
					if ix != 1 or iy != 1:
						draw_circle(c + Vector2(float(ix - 1), float(iy - 1)) * r * 0.55, r * 0.15, ink)
		"sabres":
			for side in [-1.0, 1.0]:
				draw_arc(c + Vector2(-0.95 * side, -0.95) * r, r * 1.75, PI / 4.0 - 0.42 if side > 0 else PI * 0.75 - 0.42, PI / 4.0 + 0.42 if side > 0 else PI * 0.75 + 0.42, 12, ink, w * 1.1, true)
				draw_line(c + Vector2(0.38 * side, 0.42) * r, c + Vector2(0.72 * side, 0.2) * r, ink, w, true)
		"packet":
			_outline(_at(c, r, [[-0.8, -0.5], [0.8, -0.5], [0.8, 0.5], [-0.8, 0.5]]), ink, w * 0.9)
			draw_polyline(_at(c, r, [[-0.8, -0.5], [0, 0.12], [0.8, -0.5]]), ink, w * 0.9, true)
			draw_circle(c + Vector2(0, 0.14) * r, r * 0.22, ink)
		"tower":
			draw_colored_polygon(_at(c, r, [[-0.42, 0.8], [-0.42, -0.2], [-0.6, -0.2], [-0.6, -0.8], [-0.34, -0.8], [-0.34, -0.55], [-0.12, -0.55], [-0.12, -0.8], [0.12, -0.8], [0.12, -0.55],
				[0.34, -0.55], [0.34, -0.8], [0.6, -0.8], [0.6, -0.2], [0.42, -0.2], [0.42, 0.8]]), ink)
			draw_colored_polygon(_at(c, r, [[-0.14, 0.8], [-0.14, 0.3], [0, 0.15], [0.14, 0.3], [0.14, 0.8]]), shade)
		"compass":
			for i in 8:
				var a2: float = float(i) * TAU / 8.0 - PI / 2.0
				var reach: float = 0.95 if i % 2 == 0 else 0.5
				var tip: Vector2 = c + Vector2(cos(a2), sin(a2)) * r * reach
				var l: Vector2 = c + Vector2(cos(a2 - 0.5), sin(a2 - 0.5)) * r * 0.2
				var rt: Vector2 = c + Vector2(cos(a2 + 0.5), sin(a2 + 0.5)) * r * 0.2
				draw_colored_polygon(PackedVector2Array([l, tip, rt, c]), ink if i % 2 == 0 else ink.darkened(0.2))
			draw_circle(c, r * 0.1, shade)
		"spur":
			draw_arc(c + Vector2(-0.25, 0) * r, r * 0.55, -PI / 2.0, PI / 2.0, 14, ink, w * 1.2, true)
			draw_line(c + Vector2(0.3, 0) * r, c + Vector2(0.52, 0) * r, ink, w * 1.2, true)
			draw_colored_polygon(Style.shape_points("star", c + Vector2(0.68, 0) * r, r * 0.3), ink)
		"pennant":
			draw_line(c + Vector2(-0.6, 0.85) * r, c + Vector2(-0.6, -0.85) * r, ink, w, true)
			draw_colored_polygon(_at(c, r, [[-0.6, -0.8], [0.85, -0.45], [-0.6, -0.1]]), ink)
		"book":
			draw_colored_polygon(_at(c, r, [[-0.55, -0.72], [0.55, -0.72], [0.55, 0.72], [-0.55, 0.72]]), ink)
			draw_line(c + Vector2(-0.34, -0.72) * r, c + Vector2(-0.34, 0.72) * r, shade, w * 0.8, true)
			draw_line(c + Vector2(-0.12, -0.3) * r, c + Vector2(0.36, -0.3) * r, shade, w * 0.7, true)
			draw_line(c + Vector2(-0.12, 0.0) * r, c + Vector2(0.36, 0.0) * r, shade, w * 0.7, true)
		"baton":
			draw_line(c + Vector2(-0.6, 0.6) * r, c + Vector2(0.6, -0.6) * r, ink, w * 2.4, true)
			for t in [-0.6, 0.6]:
				draw_circle(c + Vector2(t, -t) * r, r * 0.2, ink)
			for t in [-0.25, 0.0, 0.25]:
				draw_circle(c + Vector2(t, -t) * r, r * 0.07, shade)
		"signet":
			draw_arc(c + Vector2(0, 0.25) * r, r * 0.5, 0, TAU, 24, ink, w * 1.3, true)
			draw_colored_polygon(_at(c, r, [[-0.4, -0.2], [-0.28, -0.7], [0.28, -0.7], [0.4, -0.2]]), ink)
			draw_circle(c + Vector2(0, -0.45) * r, r * 0.12, shade)
		"seal_broken":
			## (v2.7, the Reprieve) a wax seal on its two tails, cracked through
			draw_colored_polygon(_at(c, r, [[-0.3, 0.38], [-0.1, 0.46], [-0.3, 0.95], [-0.48, 0.8]]), ink)
			draw_colored_polygon(_at(c, r, [[0.3, 0.38], [0.1, 0.46], [0.3, 0.95], [0.48, 0.8]]), ink)
			draw_circle(c + Vector2(0, -0.12) * r, r * 0.62, ink)
			draw_arc(c + Vector2(0, -0.12) * r, r * 0.45, 0, TAU, 20, shade, w * 0.6, true)
			draw_polyline(_at(c, r, [[-0.12, -0.82], [0.1, -0.42], [-0.1, -0.14], [0.12, 0.16], [-0.04, 0.5]]), shade, w * 1.2, true)
		"glass":
			draw_line(c + Vector2(-0.75, 0.6) * r, c + Vector2(-0.2, 0.16) * r, ink, w * 2.6, true)
			draw_line(c + Vector2(-0.2, 0.16) * r, c + Vector2(0.3, -0.24) * r, ink, w * 1.9, true)
			draw_line(c + Vector2(0.3, -0.24) * r, c + Vector2(0.72, -0.58) * r, ink, w * 1.3, true)
			draw_arc(c + Vector2(-0.78, 0.63) * r, r * 0.16, 0, TAU, 12, shade, w * 0.6, true)
		_:
			## a numeral, cut in the display face (IV rivals, X wars, VI standards)
			var f := Style.font("display")
			var sz: int = int(maxf(8.0, r * (1.25 if name.length() <= 2 else 1.0)))
			var ext: Vector2 = f.get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, sz)
			draw_string(f, c + Vector2(-ext.x * 0.5, ext.y * 0.3), name, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, ink)


func _die(c: Vector2, h: float, pips: int, ink: Color, shade: Color) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(-h, -h), c + Vector2(h, -h), c + Vector2(h, h), c + Vector2(-h, h)]), ink)
	var spots: Array = [[0.0, 0.0]] if pips == 1 else [[-0.5, -0.5], [0.5, -0.5], [0.0, 0.0], [-0.5, 0.5], [0.5, 0.5]]
	for sp in spots:
		draw_circle(c + Vector2(float(sp[0]), float(sp[1])) * h, h * 0.2, shade)


func _at(c: Vector2, r: float, pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in pts:
		out.append(c + Vector2(float(p[0]), float(p[1])) * r)
	return out
