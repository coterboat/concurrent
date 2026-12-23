## probe-secs: 3600 (every map on the chart and the land: 15 minutes was not enough on a loaded 4-core box, and it was still going)
## v2.8 (map lane): the Globe, the eighth map, on the setup screen, on the chart and on the land. As facts:
## - it is in the New War list, and choosing it seats two to its most;
## - on the chart every land has its token at the fit and no two land names meet, the seven regions' names meet neither one another nor the
##   bars nor the chart's ships, and the Pacific's four crossings over the seam are drawn as two halves each, one
##   running off the chart's left edge and one coming in at its right, level with each other; an order across the
##   seam (the Sandwich Islands to Japan) draws no arrow across the middle of the map;
## - on the land every land stands, a frigate sails each half of each crossing over the seam (so a crossing reads
##   as leaving one edge and arriving at the other there too), and the land costs about what the Wide World's does
##   to draw (Dad's laptop has integrated graphics);
## - on every map, on the chart and the land, each region's bonus sits nearer its own name than any other region's
##   (map_board.gd _bonus_spot, v2.8; the Ring's Crown on the land, with no clear spot, the one known case), with a
##   shot of each map's bonuses.
##   SHOT_DIR=/dir ./scripts/probes.sh v28m
extends RefCounted

const Types := preload("res://engine/types.gd")
const MAP := "res://maps/globe47.json"
const LANDS := 48 ## (the id, globe47, was named before Prussia joined)

var p


func run(probe) -> void:
	p = probe
	for k in ["music", "sfx", "ambience", "voices"]:
		Settings.data[k] = 0.0
	Settings.data["battles"] = "off"
	Settings.data["battle_land"] = true
	await _on(Vector2i(1440, 900), 1.0)
	_listed()
	Settings.data["map_land"] = false
	await _chart()
	Settings.data["map_land"] = true
	var ms: float = await _land()
	var ms_world: float = await _cost("res://maps/world30.json")
	if ms > 0.0 and ms_world > 0.0:
		p.ok(ms <= ms_world * 1.6 + 1.0, "the land costs about what the Wide World's does to draw, at the fit (%.1f ms a frame, the Wide World %.1f)" % [ms, ms_world])
	else:
		p.log("no render timings on this renderer: the land's cost is not measured here")
	await _on(Vector2i(1440, 900), 1.15)
	Settings.data["map_land"] = false
	await _chart("large")
	await _on(Vector2i(1440, 900), 1.0)
	await _bonuses()


func _bonuses() -> void:
	## every map's region bonuses, on the chart and on the land at the fit: each sits nearer its own region's name than
	## any other's (v2.8, map_board.gd _bonus_spot), with a shot of each so a bonus that moved can be seen
	for path in load("res://game/ui/setup_screen.gd").MAPS:
		if path == MAP:
			continue
		var m: Types.MapDef = Types.MapDef.from_file(path)
		var seat_n: int = clampi(3, m.min_players, m.max_players)
		for land in [false, true]:
			Settings.data["map_land"] = land
			var r: Array = await _game(path, seat_n)
			var b: Control = r[2].board
			b.restore_view()
			await p.frames(30)
			var view: String = "land" if land else "chart"
			var astray: Array = _strays(b, "%s %s" % [m.id, view])
			## (the Ring's Crown, seven lands packed in the middle, has no clear spot on the land at all and is set by
			## cost, as probe v114 allows; it was there before v2.8's change and is the one known case)
			var known: Array = astray.filter(func(x): return m.id == "ring26" and land and str(x).begins_with("crown's"))
			p.ok(astray.size() == known.size(), "%s, the %s: each region's bonus sits nearer its own name than any other's (%s)" % [m.display_name, view, (", ".join(astray) + (" (the Crown: no clear spot, v114)" if known else "")) if astray else "all %d" % b.drawn_bonus.size()])
			await snap("v28m_bonus_%s_%s" % [m.id, view])
			(r[0] as Control).queue_free()
			await p.frames(5)
	Settings.data["map_land"] = false


func _strays(b: Control, where: String) -> Array:
	## the regions whose bonus (as the board drew it this frame) lies nearer another region's name than its own; logs each
	var art = b.art
	var font: Font = b._region_font
	var k: float = b.zoom / maxf(b.fit, 0.01)
	var sz: int = int(clampf(30.0 * sqrt(k) * (art.size.x / 2400.0 + 0.3), 20.0, 52.0))
	var rects := {}
	for reg in art.regions.keys():
		if not b.map.region_bonus.has(reg):
			continue
		var nm: String = str(b.map.region_names.get(reg, reg)).to_upper()
		var ns: int = b._region_name_size(str(reg), nm, sz) if font != null else sz ## (v2.11: as the board draws it, no wider than its lands)
		var w: float = font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, ns).x if font != null else 0.0
		var at: Vector2 = b.map_to_screen(art.regions[reg])
		rects[reg] = Rect2(at.x - w * 0.5, at.y - ns * 0.74, w, ns * 0.74)
	var out: Array = []
	for reg in b.drawn_bonus.keys():
		if not rects.has(reg):
			continue
		var bc: Vector2 = (b.drawn_bonus[reg] as Rect2).get_center()
		var mine: float = _rect_gap(rects[reg], bc)
		p.log("%s: %s's bonus at %s, %.0f px from its name" % [where, reg, str(bc.round()), mine])
		for other in rects.keys():
			if other != reg and _rect_gap(rects[other], bc) < mine:
				out.append("%s's by %s" % [reg, other])
				break
	return out


func _listed() -> void:
	var maps: Array = load("res://game/ui/setup_screen.gd").MAPS
	var m: Types.MapDef = Types.MapDef.from_file(MAP)
	p.ok(maps.has(MAP) and m != null and m.display_name == "The Globe" and m.max_players >= 5,
		"the New War list offers the Globe (%d maps), two to %d players: \"%s\"" % [maps.size(), m.max_players if m else 0, m.blurb if m else ""])


func _game(path: String, seat_n: int = 3) -> Array:
	var main: Control = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	var seats := [{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "human", "ai": "", "portrait": "varek"},
		{"id": "green", "name": "Viceroy Ysolde", "kind": "human", "ai": "", "portrait": "ysolde"}]
	## lands dealt at random (seed 41), so every land has a token at once and the chart is drawn full
	main.start_game({"map": path, "seed": 41, "length": "standard", "timer": 0, "open_sheets": true, "deal": "random", "seats": seats.slice(0, seat_n)})
	await p.frames(5)
	var s: Node = main.session
	var gs: Control = main.current
	gs.intro._done()
	for i in seat_n:
		s.auto_deploy()
		s.lock()
	await p.frames(5)
	gs.cinema.skip()
	if Settings.data["map_land"]:
		var lb: Control = gs.land_board
		var guard := 0
		while not (lb.ready_to_show() and lb.settled()) and guard < 900:
			guard += 1
			await p.frames(1)
	await p.frames(60)
	return [main, s, gs]


func _chart(tag: String = "") -> void:
	var r: Array = await _game(MAP)
	var main: Control = r[0]
	var gs: Control = r[2]
	var b: Control = gs.board
	b.restore_view()
	await p.frames(30)
	var art = b.art
	var vp: Rect2 = p.get_viewport().get_visible_rect()
	var on_chart := 0
	for id in art.order:
		if vp.has_point(b.anchor(id)):
			on_chart += 1
	var at := " at Large text" if tag != "" else ""
	_names(b, "the chart" + at)
	p.ok(art.id == "globe47" and on_chart == LANDS, "the chart%s: all %d lands' tokens at the fit (%d)" % [at, LANDS, on_chart])
	## every land's name whole: no two names meet (token_boxes' name rects, less their 2 px of padding; the fit once
	## read "New Hollandlew South Wales")
	var plates: Array = b.token_boxes(true, false)
	var met: Array = []
	for i in plates.size():
		for j in range(i + 1, plates.size()):
			if (plates[i] as Rect2).grow(-2.0).intersects((plates[j] as Rect2).grow(-2.0)):
				met.append("%s / %s" % [map_name(b, art.order[i]), map_name(b, art.order[j])])
	p.ok(plates.size() == LANDS and met.is_empty(), "the chart%s: no two land names meet at the fit, every name whole (%s)" % [at, ", ".join(met) if met else "all %d" % plates.size()])
	## the crossings over the seam: each pair's two halves end on opposite edges of the drawn chart, level
	var left: float = b.map_to_screen(Vector2(0, 0)).x
	var right: float = b.map_to_screen(Vector2(art.size.x, 0)).x
	var pairs := {}
	for l in art.lanes:
		if bool(l.get("wrap", false)):
			var k: String = "%s-%s" % [l["a"], l["b"]]
			if not pairs.has(k):
				pairs[k] = []
			for pt in [l["pa"], l["pb"]]:
				var sp: Vector2 = b.map_to_screen(pt)
				if absf(sp.x - left) < 1.5 or absf(sp.x - right) < 1.5:
					pairs[k].append(sp)
	var level := 0
	for k in pairs.keys():
		var e: Array = pairs[k]
		if e.size() == 2 and absf(e[0].x - e[1].x) > (right - left) - 3.0 and absf(e[0].y - e[1].y) < 1.5 and vp.has_point(e[0]) and vp.has_point(e[1]):
			level += 1
	p.ok(pairs.size() == 4 and level == 4, "the chart%s draws the Pacific's four crossings over the seam, each off the left edge and in at the right, level (%d of %d: %s)" % [at, level, pairs.size(), ", ".join(pairs.keys())])
	await snap("v28m_chart_fit" + ("_" + tag if tag != "" else ""))
	if tag == "":
		## an order across the seam: two arrows, one off the edge it leaves by and one in at the far edge, its strength
		## on the half with the more sea, never one arrow across the middle of the world
		var span: float = right - left
		var mid_free := true
		var told: Array = []
		for pr in [["sandwich", "japan"], ["japan", "sandwich"], ["chile", "newzealand"], ["kamchatka", "russianamerica"]]:
			b.orders = [{"from": pr[0], "to": pr[1], "strength": 3, "owner": "red", "kind": "attack"}]
			b.queue_redraw()
			await p.frames(3)
			var hit: Variant = null
			for h in b._label_hits:
				if h["from"] == pr[0] and h["to"] == pr[1]:
					hit = h
			var near_edge: bool = hit != null and (hit["pos"].x - left < span * 0.25 or right - hit["pos"].x < span * 0.25)
			told.append("%s→%s at %s" % [pr[0], pr[1], "none" if hit == null else str(int(hit["pos"].x))])
			mid_free = mid_free and near_edge
			if pr[0] == "sandwich":
				await snap("v28m_chart_order_sandwich_japan")
		b.orders = []
		p.ok(mid_free, "an order from the Sandwich Islands to Japan (and each crossing over the seam) draws no arrow across the middle of the map: its strength sits near an edge (%s)" % ", ".join(told))
		for spot in [["sandwich", 2.2], ["japan", 2.2], ["mauritius", 2.0]]:
			b.swoop_to([spot[0]], float(spot[1]), 0.05)
			await p.frames(70)
			await snap("v28m_chart_" + str(spot[0]))
		b.restore_view()
	main.queue_free()
	await p.frames(5)


func _names(b: Control, where: String) -> void:
	## the region names, as _draw_region_labels sets them at this zoom: none into another, none under the bars, and
	## each region's bonus (where the board set it this frame) on no region's name
	var art = b.art
	var vp := Rect2(Vector2(0, b.pad_top), b.size - Vector2(0, b.pad_top + b.pad_bottom))
	var font: Font = b._region_font
	var k: float = b.zoom / maxf(b.fit, 0.01)
	var sz: int = int(clampf(30.0 * sqrt(k) * (art.size.x / 2400.0 + 0.3), 20.0, 52.0))
	var rects := {}
	for reg in art.regions.keys():
		var nm: String = str(b.map.region_names.get(reg, reg)).to_upper()
		var ns: int = b._region_name_size(str(reg), nm, sz) if font != null else sz ## (v2.11: as the board draws it, no wider than its lands)
		var w: float = font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, ns).x if font != null else 0.0
		var at: Vector2 = b.map_to_screen(art.regions[reg])
		rects[reg] = Rect2(at.x - w * 0.5, at.y - ns * 0.74, w, ns * 0.74) ## (capitals: from the baseline up to their tops)
	var clash: Array = []
	var off: Array = []
	var regs: Array = rects.keys()
	for i in regs.size():
		if not vp.encloses(rects[regs[i]]):
			off.append(regs[i])
		for j in range(i + 1, regs.size()):
			if (rects[regs[i]] as Rect2).intersects(rects[regs[j]]):
				clash.append("%s/%s" % [regs[i], regs[j]])
	p.ok(font != null and rects.size() == 7 and clash.is_empty() and off.is_empty(),
		"%s: the seven regions' names at the fit, none into another, all clear of the bars (%d px; clash %s, off %s)" % [where, sz, ", ".join(clash) if clash else "none", ", ".join(off) if off else "none"])
	if where.begins_with("the chart"):
		## the chart's ships of the line sail the open water, and South America's name runs out over the Pacific (atSea)
		var sailing: Array = []
		for o in art.ornaments:
			var c: Vector2 = b.map_to_screen(o["pos"])
			var rr: float = float(o["r"]) * b.zoom
			for reg in rects.keys():
				if Rect2(c - Vector2(rr, rr), Vector2(rr, rr) * 2.0).intersects(rects[reg]):
					sailing.append("%s on %s" % [o["kind"], reg])
		p.ok(not art.names_at_sea.is_empty() and sailing.is_empty(), "%s: no ship of the chart on a region's name (%d ornaments; %s)" % [where, art.ornaments.size(), ", ".join(sailing) if sailing else "none on a name"])
	var on_names: Array = []
	var hidden: Array = []
	for reg in b.drawn_bonus.keys():
		var br: Rect2 = b.drawn_bonus[reg]
		if not vp.encloses(br):
			hidden.append(reg)
		for other in rects.keys():
			if br.intersects((rects[other] as Rect2).grow(-2.0)):
				on_names.append("%s on %s" % [reg, other])
	## (as probe v27m: once the board counts a region's own name as covered, no bonus on any name at all)
	var fixed: bool = FileAccess.get_file_as_string("res://game/board/map_board.gd").contains("its own region's name is covered too")
	var others: Array = on_names.filter(func(x): return str(x).get_slice(" on ", 0) != str(x).get_slice(" on ", 1))
	## v2.8: a spot nearer another region's name isn't clear either (_bonus_spot), so on the Globe's crowded land
	## Africa's bonus has no clear spot and sits on its own name, where it can only read as Africa's: on the land a
	## bonus may sit on its own name, never on another's
	if fixed and where == "the land":
		p.ok(b.drawn_bonus.size() == 7 and others.is_empty() and hidden.is_empty(),
			"%s: each region's bonus reads clear of every other region's name and the bars (on its own, no clear spot: %s)" % [where, ", ".join(on_names) if on_names else "none"])
	elif fixed:
		p.ok(b.drawn_bonus.size() == 7 and on_names.is_empty() and hidden.is_empty(),
			"%s: each region's bonus reads clear of every name and the bars (%s; hidden %s)" % [where, ", ".join(on_names) if on_names else "none on a name", ", ".join(hidden) if hidden else "none"])
	else:
		p.ok(b.drawn_bonus.size() == 7 and others.is_empty() and hidden.is_empty(),
			"%s: each region's bonus in view and on no other region's name (on its own: %s, till the board counts its own name)" % [where, ", ".join(on_names) if on_names else "none"])
	## and each bonus reads as its own region's: nearer its own name than any other region's (on the land the Porte's
	## "+4" once sat at the end of SOUTH AMERICA, where it read as South America's)
	var astray: Array = []
	for reg in b.drawn_bonus.keys():
		if not rects.has(reg):
			continue
		var bc: Vector2 = (b.drawn_bonus[reg] as Rect2).get_center()
		var mine: float = _rect_gap(rects[reg], bc)
		p.log("%s: %s's bonus at %s, %.0f px from its name at %s" % [where, reg, str(bc.round()), mine, str((rects[reg] as Rect2).get_center().round())])
		for other in rects.keys():
			if other != reg and _rect_gap(rects[other], bc) < mine:
				astray.append("%s's by %s" % [reg, other])
				break
	p.ok(b.drawn_bonus.size() == 7 and astray.is_empty(), "%s: each region's bonus sits nearer its own name than any other's (%s)" % [where, ", ".join(astray) if astray else "all seven"])


func _rect_gap(r: Rect2, pt: Vector2) -> float:
	## how far a point lies from a rectangle (0 inside it)
	return Vector2(maxf(0.0, maxf(r.position.x - pt.x, pt.x - r.end.x)), maxf(0.0, maxf(r.position.y - pt.y, pt.y - r.end.y))).length()


func _land() -> float:
	var r: Array = await _game(MAP)
	var main: Control = r[0]
	var gs: Control = r[2]
	var b: Control = gs.board
	var land: Node = gs.land
	var wv: Node3D = land.wv
	var t = wv.terrain
	p.log("land: built in %d ms, heights %.0f..%.0f, %d trees and rocks" % [t.millis, t.lo, t.hi, wv.props.count])
	var sc: Node3D = land.scenery
	## (a half shorter than a frigate, the Sandwich Islands' own step to the west edge, carries none: scenery.gd)
	var sailed := {}
	for sh in sc.ships:
		if bool(sh.get("lane", false)):
			for pt in [sh["a"], sh["b"]]:
				if (pt as Vector2).x <= 0.5 or (pt as Vector2).x >= wv.art.size.x - 0.5:
					sailed[int((pt as Vector2).y)] = true
	var crossings := {}
	for l in wv.art.lanes:
		if bool(l.get("wrap", false)):
			crossings["%s-%s" % [l["a"], l["b"]]] = true
	p.ok(crossings.size() == 4 and sailed.size() == 4, "on the land a frigate sails out to the edge on each of the four crossings over the seam (%d of %d)" % [sailed.size(), crossings.size()])
	b.restore_view()
	await p.frames(30)
	_names(b, "the land")
	await snap("v28m_land_00_fit")
	var ms: float = await _measure(land)
	var k := 1
	for spot in [["sandwich", 2.4], ["britain", 2.4], ["cape", 2.4], ["japan", 2.4]]:
		b.swoop_to([spot[0]], float(spot[1]), 0.05)
		await p.frames(70)
		await snap("v28m_land_%02d_%s" % [k, spot[0]])
		k += 1
	b.restore_view()
	main.queue_free()
	await p.frames(5)
	return ms


func _cost(path: String) -> float:
	var r: Array = await _game(path, 2)
	var ms: float = await _measure(r[2].land)
	(r[0] as Control).queue_free()
	await p.frames(5)
	return ms


func _measure(land: Node) -> float:
	## the land's own drawing, at the fit, over 90 frames (GPU and CPU, the larger; 0 where there are no timings)
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		return 0.0
	var rid: RID = land._vp.get_viewport_rid()
	var tot := 0.0
	var n := 0
	await p.frames(20)
	for i in 90:
		await p.frames(1)
		var ms: float = maxf(RenderingServer.viewport_get_measured_render_time_gpu(rid), RenderingServer.viewport_get_measured_render_time_cpu(rid))
		if ms > 0.0:
			tot += ms
			n += 1
	return tot / float(n) if n > 0 else 0.0


func _on(size: Vector2i, scale: float) -> void:
	var win: Window = p.get_window()
	win.mode = Window.MODE_WINDOWED
	win.size = size
	Settings.data["ui_scale"] = scale
	Settings.apply()
	await p.frames(10)


func snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = p.get_viewport().get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR") + "/" + name + ".png")
	p.log("shot " + name)


func map_name(b: Control, id) -> String:
	return b.map.get_territory(str(id)).display_name
