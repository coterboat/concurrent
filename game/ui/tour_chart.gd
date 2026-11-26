## v2.7 a posting's sketch map, for its dispatch on the Road: the map's own land shapes (read from its
## data image, maps/art/<id>_data.png) washed in the colour of whoever holds each land when the war opens,
## the sea and the borders in ink, the land or region the posting is about outlined in gold and named, and
## a crown on each capital already standing, and any land the briefing names written in cream. An ordinary
## posting's lands are claimed when the war begins, so its sketch shows the ground alone, each region in a
## muted tone of its own, with the posting's prize picked out.
extends Control

const Style := preload("res://game/core/style.gd")
const Types := preload("res://engine/types.gd")
const MapArt := preload("res://game/board/map_art.gd")

const SEA := Color(0.52, 0.58, 0.6)
const PAPER := Color(0.86, 0.79, 0.63)
const INK := Color(0.17, 0.12, 0.08)
const GOLD := Color(0.96, 0.76, 0.26)
const CREAM := Color(0.98, 0.93, 0.82) ## a land the briefing names, not the prize
const WIDE := 300 ## the sketch's width in pixels, however big the map
## RV-009 pre-walk: the ground alone was paper on grey, and read as a sketch not yet drawn. Its regions are washed
## each in a muted tone of their own (ochre, sage, slate, rose, umber, olive), so the shape of the ground reads
const TONES := [Color(0.80, 0.64, 0.38), Color(0.58, 0.68, 0.48), Color(0.56, 0.62, 0.72), Color(0.78, 0.56, 0.52),
	Color(0.66, 0.54, 0.42), Color(0.72, 0.72, 0.46)]

static var _cache := {} ## key -> {tex, art, size}

var map: Types.MapDef
var world: Types.World ## who holds what as the war opens (an empty world: the ground alone)
var keys: Array = [] ## the lands to pick out in gold
var labels: Array = [] ## [["land" | "region", id, words]]: the prize named on the sketch
var crowns := {} ## land -> the commander whose capital it is
var tones := 0 ## the regions washed in tones of their own (a sketch of the ground alone; 0 when lands are held)
var _tex: Texture2D
var _art: RefCounted
var _px := Vector2.ONE ## the sketch's pixels for one of the art's


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func setup(p_map: Types.MapDef, p_world: Types.World, p_keys: Array, p_labels: Array, cache_key: String) -> void:
	map = p_map
	world = p_world
	keys = p_keys
	labels = p_labels
	crowns = {}
	for pid in world.players.keys():
		var c: String = str((world.players[pid] as Types.PlayerState).capital)
		if c != "":
			crowns[c] = str(pid)
	if not _cache.has(cache_key):
		_cache[cache_key] = _paint()
	var e: Dictionary = _cache[cache_key]
	_tex = e.get("tex")
	_art = e.get("art")
	_px = e.get("px", Vector2.ONE)
	tones = int(e.get("tones", 0))
	queue_redraw()


func owner_at(land: String) -> String:
	## (the probe asks what the sketch paints a land as)
	var ts: Types.TerritoryState = world.get_territory(land) if world != null else null
	return str(ts.owner) if ts != null else ""


func _paint() -> Dictionary:
	var art: RefCounted = MapArt.load_for(map.id)
	if art == null:
		return {}
	var img: Image = art.data_image
	var step: int = maxi(1, int(ceil(float(img.get_width()) / WIDE)))
	var w: int = img.get_width() / step
	var h: int = img.get_height() / step
	## each sample: the land's index, or -1 for the sea
	var idx := PackedInt32Array()
	idx.resize(w * h)
	for y in h:
		for x in w:
			var c: Color = img.get_pixel(x * step, y * step)
			var coast: float = (c.g * 255.0 - 128.0) / 3.0
			idx[y * w + x] = int(round(c.r * 255.0)) if coast >= 0.0 else -1
	var colour := {}
	var key_i := {}
	var bare := true
	for land in art.order:
		bare = bare and owner_at(str(land)) == ""
	var regions: Array = map.region_bonus.keys()
	regions.sort()
	var toned := {}
	for i in art.order.size():
		var land: String = art.order[i]
		var who: String = owner_at(land)
		var col: Color = PAPER.darkened(0.06) if who == "" else Style.seat_color(who).lerp(PAPER, 0.32)
		var td: Types.TerritoryDef = map.get_territory(land)
		if bare and td != null and regions.has(td.region):
			col = PAPER.lerp(TONES[regions.find(td.region) % TONES.size()], 0.55)
			toned[td.region] = true
		colour[i] = col
		if keys.has(land):
			key_i[i] = true
	var out := Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var i: int = idx[y * w + x]
			var r: int = idx[y * w + x + 1] if x + 1 < w else i
			var d: int = idx[(y + 1) * w + x] if y + 1 < h else i
			var l: int = idx[y * w + x - 1] if x > 0 else i
			var u: int = idx[(y - 1) * w + x] if y > 0 else i
			if i < 0:
				## the sea, a shade darker along the shore
				out.set_pixel(x, y, SEA.darkened(0.18) if (r >= 0 or d >= 0 or l >= 0 or u >= 0) else SEA)
				continue
			var col: Color = colour.get(i, PAPER)
			if key_i.has(i) and (not key_i.has(r) or not key_i.has(d) or not key_i.has(l) or not key_i.has(u)):
				col = GOLD ## the prize, outlined
			elif r != i or d != i:
				col = INK.lerp(col, 0.35) ## a border
			out.set_pixel(x, y, col)
	return {"tex": ImageTexture.create_from_image(out), "art": art, "px": Vector2(1.0 / step, 1.0 / step), "tones": toned.size()}


func _draw() -> void:
	if _tex == null:
		return
	var ts: Vector2 = _tex.get_size()
	var k: float = minf((size.x - 8.0) / ts.x, (size.y - 8.0) / ts.y)
	if k <= 0.0:
		return
	var rect := Rect2((size - ts * k) * 0.5, ts * k)
	draw_rect(rect.grow(3.0), Color(0, 0, 0, 0.45))
	draw_texture_rect(_tex, rect, false)
	draw_rect(rect, Color(INK, 0.8), false, 1.5)
	var at := func(land: String) -> Vector2:
		return rect.position + (_art.anchors.get(land, Vector2.ZERO) as Vector2) * _px * k
	## the crowns
	var crown: Texture2D = Style.icon("crown")
	for land in crowns.keys():
		var c: Vector2 = at.call(str(land))
		var r: float = clampf(10.0 * k, 5.5, 12.0) ## (smaller on a small sketch, where crowns would crowd it)
		draw_circle(c + Vector2(0, 1.5), r, Color(0, 0, 0, 0.45))
		draw_circle(c, r, Style.seat_color(str(crowns[land])).darkened(0.35))
		draw_arc(c, r, 0.0, TAU, 24, GOLD, 1.6, true)
		if crown != null:
			draw_texture_rect(crown, Rect2(c - Vector2(r, r) * 0.72, Vector2(r, r) * 1.44), false, Color(1.0, 0.95, 0.82))
	## the prize, named
	var f: Font = Style.font("bold")
	var fs := 15
	for lb in labels:
		var c2: Vector2 = at.call(str(lb[1])) if str(lb[0]) == "land" else rect.position + (_art.regions.get(str(lb[1]), Vector2.ZERO) as Vector2) * _px * k + Vector2(0, 10)
		var words: String = str(lb[2])
		var tw: float = f.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var pos := Vector2(clampf(c2.x - tw * 0.5, rect.position.x + 2.0, rect.end.x - tw - 2.0), c2.y - 12.0)
		draw_string_outline(f, pos, words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0, 0, 0, 0.85))
		draw_string(f, pos, words, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, CREAM if lb.size() > 3 and str(lb[3]) == "named" else GOLD.lightened(0.2))
