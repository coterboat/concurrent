## v2.8 the region wearing its weather, on the chart and on the land under the board (the war lane, docs/v28/war.md).
## The forecast plate (game/ui/weather_plate.gd) sets the board's `weather` (land -> storm | mud | snow, this round's)
## and `weather_closed` (the sea lanes the storm shuts, [a, b]); this draws them:
## - the ground: a flag on each land in the board's state texture (FLAG), which map.gdshader and the 3D ground's
##   shader read: a storm darkens the land to slate and streaks it with rain, mud browns it, snow whitens it;
## - the sky: rain slanting down over a storm's lands, snow drifting over snow's, drawn in screen space so it falls
##   down the screen on the chart and on the land alike (a few dozen strokes a land: cheap at the low land quality);
## - a mark over the region's name: its sign and its word (STORM, MUD, SNOW);
## - a closed crossing: its dashes in a dull red, struck through with a cross, in place of the lane's gold dashes.
## With no weather the board draws nothing here and its flags are v2.7's. Display only.
extends RefCounted

const Style := preload("res://game/core/style.gd")
const Facts := preload("res://game/ui/weather_facts.gd")

const FLAG := {"storm": 32, "mud": 64, "snow": 96} ## bits 5 and 6 of the land's flags (the shaders' F_WEATHER)
const CLOSED := Color(0.62, 0.16, 0.12)


static func flag(kind: String) -> int:
	return int(FLAG.get(kind, 0))


static func live(b: Control) -> bool:
	## the sky moves: the board redraws (every other frame, as the chart's ships do)
	return not b.weather.is_empty() and Engine.get_frames_drawn() % 2 == 0


static func is_closed(b: Control, a: String, c: String) -> bool:
	for p in b.weather_closed:
		if (str(p[0]) == a and str(p[1]) == c) or (str(p[0]) == c and str(p[1]) == a):
			return true
	return false


static func draw(b: Control, ci: CanvasItem) -> void:
	b.drawn_weather = {}
	if b.weather.is_empty() and b.weather_closed.is_empty():
		return
	var t: float = b.now()
	var scale: float = clampf(b.token_radius() / 17.0, 0.5, 2.2)
	var regions := {}
	for id in b.weather.keys():
		var kind: String = str(b.weather[id])
		var td = b.map.get_territory(str(id))
		if td != null:
			regions[td.region] = kind
		if kind == "storm" or kind == "snow":
			_sky(b, ci, str(id), kind, t, scale)
	var lanes: Array = []
	var longest := {} ## a crossing over the Globe's seam is two halves in art.lanes ("wrap"): its cross on the longer
	for l in b.art.lanes:
		if l.get("wrap", false) and is_closed(b, str(l["a"]), str(l["b"])):
			var key: String = "%s|%s" % [l["a"], l["b"]]
			if not longest.has(key) or (l["pa"] as Vector2).distance_to(l["pb"]) > (longest[key]["pa"] as Vector2).distance_to(longest[key]["pb"]):
				longest[key] = l
	for l in b.art.lanes:
		if is_closed(b, str(l["a"]), str(l["b"])):
			lanes.append([str(l["a"]), str(l["b"])])
			_closed_lane(b, ci, l, scale, not l.get("wrap", false) or longest.get("%s|%s" % [l["a"], l["b"]]) == l)
	var marks := {}
	var taken: Array = b.token_boxes() + b.drawn_bonus.values() ## (a mark stands clear of the tokens, the names, the bonus)
	for r in regions.keys():
		if b.art.regions.has(r):
			marks[r] = _mark(b, ci, str(r), str(regions[r]), scale, taken)
			taken.append(marks[r])
	b.drawn_weather = {"lands": b.weather.duplicate(), "regions": marks, "closed": lanes}


static func _sky(b: Control, ci: CanvasItem, id: String, kind: String, t: float, scale: float) -> void:
	if not b.art.anchors.has(id):
		return
	var home: Vector2 = b.art.anchors[id]
	var room: float = float(b.art.depth.get(id, 40.0))
	var n: int = clampi(int(room / 5.0), 6, 22)
	var seed: int = hash(id)
	for i in n:
		var h: int = hash(seed + i * 7919)
		var ang: float = float(h % 6283) / 1000.0
		var rad: float = room * 0.9 * sqrt(float((h / 6283) % 1000) / 1000.0)
		var at: Vector2 = b.map_to_screen(home + Vector2(cos(ang), sin(ang)) * rad)
		if b.behind(at):
			continue
		var ph: float = fposmod(t * (0.9 if kind == "storm" else 0.28) + float(h % 997) / 997.0, 1.0)
		var fade: float = sin(ph * PI)
		if kind == "storm":
			var top: Vector2 = at + Vector2(6.0, -18.0 + 26.0 * ph) * scale
			ci.draw_line(top, top + Vector2(-3.0, 9.0) * scale, Color(0.8, 0.86, 0.96, 0.55 * fade), maxf(1.2, 1.3 * scale), true)
		else:
			var p: Vector2 = at + Vector2(sin(t * 1.3 + float(i)) * 4.0, -14.0 + 22.0 * ph) * scale
			ci.draw_circle(p, maxf(1.3, 1.7 * scale), Color(1, 1, 1, 0.8 * fade))


static func _closed_lane(b: Control, ci: CanvasItem, l: Dictionary, scale: float, struck: bool = true) -> void:
	var a: Vector2 = b.map_to_screen(l["pa"])
	var c: Vector2 = b.map_to_screen(l["pb"])
	if b.behind(a) or b.behind(c):
		return
	var d: Vector2 = c - a
	var n := int(d.length() / 9.0)
	if n < 2:
		ci.draw_line(a, c, Color(CLOSED, 0.85), 3.0, true)
	else:
		for i in range(0, n, 2):
			ci.draw_line(a + d * (float(i) / n), a + d * (float(i + 1) / n), Color(CLOSED, 0.8), 3.0, true)
	if not struck:
		return
	var m: Vector2 = (a + c) * 0.5
	var k: float = 7.0 * scale
	for s in [Vector2(1, 1), Vector2(1, -1)]:
		ci.draw_line(m - s * k, m + s * k, Color(0, 0, 0, 0.8), 6.0 * minf(scale, 1.4), true)
		ci.draw_line(m - s * k, m + s * k, Color(1.0, 0.42, 0.32), 3.0 * minf(scale, 1.4), true)


static func _mark(b: Control, ci: CanvasItem, r: String, kind: String, scale: float, taken: Array) -> Rect2:
	## the region's sign and word, by its name: over it, or under it, wherever no token, name or bonus stands
	var home: Vector2 = b.map_to_screen(b.art.regions[r])
	if b.behind(home):
		return Rect2()
	var f: Font = Style.font("display")
	var sz: int = 15
	var text: String = Facts.word(kind).to_upper()
	var w: float = f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
	var k: float = clampf(scale, 0.8, 1.4)
	var rect := Rect2()
	var best := INF
	var side: float = (w + 30.0) * 0.5 + 70.0
	for d in [Vector2(0, -30), Vector2(0, 30), Vector2(-side, 0), Vector2(side, 0), Vector2(0, -54), Vector2(0, 54), Vector2(-side, -30), Vector2(side, -30), Vector2(-side, 30), Vector2(side, 30)]:
		var at: Vector2 = home + Vector2(d.x, d.y * k)
		var box := Rect2(at - Vector2((w + 30.0) * 0.5, 11.0), Vector2(w + 30.0, 22.0))
		var hit := 0.0
		for t in taken:
			hit += box.intersection(t as Rect2).get_area()
		if hit < best:
			best = hit
			rect = box
		if hit <= 0.0:
			break
	ci.draw_rect(rect, Color(0.03, 0.045, 0.08, 0.82))
	ci.draw_rect(rect, Color(Facts.colour(kind), 0.7), false, 1.0)
	var g: Vector2 = rect.position + Vector2(12.0, 11.0)
	var col: Color = Facts.colour(kind)
	var pic: Texture2D = Style.tex("res://assets/hud/weather_%s.png" % kind) ## (its picture when one is installed)
	if pic != null:
		ci.draw_texture_rect(pic, Rect2(g - Vector2(9, 9), Vector2(18, 18)), false)
		ci.draw_string(f, rect.position + Vector2(22.0, 16.5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, col)
		return rect
	match kind:
		"storm":
			ci.draw_circle(g + Vector2(-2, -2), 4.0, Color(0.72, 0.76, 0.86))
			ci.draw_circle(g + Vector2(3, -1), 3.5, Color(0.72, 0.76, 0.86))
			ci.draw_line(g + Vector2(-2, 3), g + Vector2(-4, 8), col, 1.5, true)
			ci.draw_line(g + Vector2(2, 3), g + Vector2(0, 8), col, 1.5, true)
		"mud":
			ci.draw_circle(g, 5.0, Color(0.4, 0.28, 0.16))
			ci.draw_arc(g + Vector2(0, 1), 3.0, PI * 0.15, PI * 0.85, 6, col, 1.3, true)
		"snow":
			for i in 3:
				var a: float = PI / 3.0 * i
				var d := Vector2(cos(a), sin(a)) * 5.5
				ci.draw_line(g - d, g + d, col, 1.5, true)
	ci.draw_string(f, rect.position + Vector2(22.0, 16.5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, col)
	return rect
