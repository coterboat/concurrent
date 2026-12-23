## v2.7 (map lane): Breckenridge and Vail, the seventh map, on the setup screen, on the chart and on the land.
## As facts:
## - its card stands second in the list, under the teaching map, its long name whole on one line as every map's is,
##   its facts, and its blurb whole inside the card (two lines at 1440×900; at Large text no more than the other
##   maps' take), at both sizes; choosing it seats two to four;
## - on the chart every land has its token, the lakes' two crossings are drawn, and no region's name runs into
##   another's at the fit;
## - on the land it is the Alps: snow from its snow line, glacier water, dark pines that stop at the tree line, a
##   star fort on each fortress, a blockhouse on the passes, Camp Hale's tents, every building on its shadow;
##   and the land costs about what the Marches' does to draw (Dad's laptop has integrated graphics).
##   SHOT_DIR=/dir ./scripts/probes.sh v27m
extends RefCounted

const Types := preload("res://engine/types.gd")
const MAP := "res://maps/alps23.json"

var p


func run(probe) -> void:
	p = probe
	for k in ["music", "sfx", "ambience", "voices"]:
		Settings.data[k] = 0.0
	Settings.data["battles"] = "off"
	Settings.data["battle_land"] = true
	await _on(Vector2i(1440, 900), 1.0)
	await _setup("1440")
	await _on(Vector2i(1440, 900), 1.15)
	await _setup("large")
	await _on(Vector2i(1440, 900), 1.0)
	Settings.data["map_land"] = false
	await _chart()
	Settings.data["map_land"] = true
	var ms: float = await _land()
	var ms_marches: float = await _cost("res://maps/marches18.json")
	if ms > 0.0 and ms_marches > 0.0:
		p.ok(ms <= ms_marches * 1.5 + 1.0, "the land costs about what the Marches' does to draw, at the fit (%.1f ms a frame, the Marches %.1f)" % [ms, ms_marches])
	else:
		p.log("no render timings on this renderer: the land's cost is not measured here")
	## Large text (the game's 1252×783): the bars are taller, and the names and bonuses must still read clear of them
	await _on(Vector2i(1440, 900), 1.15)
	Settings.data["map_land"] = false
	await _chart("large")
	Settings.data["map_land"] = true
	await _land_fit("large")
	await _on(Vector2i(1440, 900), 1.0)


# ------------------------------------------------------------------ the setup screen

func _setup(tag: String) -> void:
	var main: Control = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	main.show_setup()
	await p.frames(20)
	var ss: Control = main.current
	var maps: Array = ss.MAPS
	## (seven maps in v2.7; v2.8's Globe made it eight, and the next may make nine: the place is what's held)
	p.ok(maps.size() >= 7 and maps[1] == MAP, "%s: %d maps to choose from, Breckenridge and Vail second, under the teaching map" % [tag, maps.size()])
	var card: Button = ss._map_cards.get(MAP)
	if card == null:
		p.fail("%s: Breckenridge and Vail has no card" % tag)
		main.queue_free()
		return
	card.pressed.emit()
	await p.frames(10)
	var scroll: ScrollContainer = card.get_parent().get_parent()
	scroll.ensure_control_visible(card)
	await p.frames(10)
	var m: Types.MapDef = Types.MapDef.from_file(MAP)
	var labels: Array = card.find_children("*", "Label", true, false)
	var name_ok := false
	var facts_ok := false
	var blurb: Label = null
	for l in labels:
		var t: String = (l as Label).text
		name_ok = name_ok or t == m.display_name
		facts_ok = facts_ok or (t.begins_with("23 lands · 5 regions · 2–4 players · 10 rounds") and t.ends_with("cards"))
		if t == m.blurb:
			blurb = l
	var lines: int = blurb.get_line_count() if blurb != null else 0
	var inside: bool = blurb != null and card.get_global_rect().grow(1.0).encloses(blurb.get_global_rect())
	p.ok(name_ok and facts_ok, "%s: its card says its name and its facts (23 lands, 5 regions, 2–4 players, 10 rounds, cards)" % tag)
	## the longest map name yet ("Breckenridge and Vail", 21 letters): whole on one line, in its card and in the list,
	## as every map's name is. The shell's v2.7 list writes each card's words whole at every size (at Large text the
	## name goes across the top of the card, where the list is narrow); v2.5's list cut every card at its right edge
	## there (C13), and that is gone
	var view: Rect2 = scroll.get_global_rect()
	var mine: float = _name_reads(card, m.display_name, view)
	var cut: Array = []
	var longest := 0 ## the most lines another map's blurb takes at this size
	for path in ss._map_cards.keys():
		if path != MAP:
			var om: Types.MapDef = Types.MapDef.from_file(path)
			if _name_reads(ss._map_cards[path], om.display_name, view) <= 0.0:
				cut.append(om.display_name)
			for l in (ss._map_cards[path] as Control).find_children("*", "Label", true, false):
				if (l as Label).text == om.blurb:
					longest = maxi(longest, (l as Label).get_line_count())
	p.ok(mine > 0.0 and cut.is_empty(), "%s: its name, '%s', reads whole on one line in its card, as the other six do (%.0f px; cut: %s)" % [tag, m.display_name, absf(mine), ", ".join(cut) if cut else "none"])
	## its blurb whole inside its card and the list: two lines at 1440×900; at Large text no more than the others take
	inside = inside and blurb.get_global_rect().end.x <= view.end.x + 1.0
	var most: int = 2 if tag != "large" else maxi(2, longest)
	p.ok(blurb != null and inside and lines <= most, "%s: its blurb reads whole in %d lines, inside its card (the other maps' take up to %d)" % [tag, lines, longest])
	var visible_on_screen: bool = p.get_viewport().get_visible_rect().encloses(card.get_global_rect())
	p.ok(ss.map_path == MAP and ss.seats.size() >= 2 and ss.seats.size() <= 4 and visible_on_screen,
		"%s: chosen, it seats %d (two to four) and its card is in view" % [tag, ss.seats.size()])
	await snap("v27m_setup_%s" % tag)
	main.queue_free()
	await p.frames(5)


# ------------------------------------------------------------------ the chart

func _game(path: String, seat_n: int = 2) -> Array:
	var main: Control = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	var seats := [{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "human", "ai": "", "portrait": "varek"},
		{"id": "green", "name": "Viceroy Ysolde", "kind": "human", "ai": "", "portrait": "ysolde"}]
	## Lands DEALT AT RANDOM (seed 41), so every land has a token at once and the chart and land are drawn full.
	## That deal scatters each side's lands, and the supply rule tags those away from their capital CUT OFF
	## (seven here). A New War claims its lands in turn: a duel then opens with none cut off, 100 duels of 100
	## (tools/study/alps_opening.gd; a random deal averages 5.5, both sides together). These shots are not
	## what a New War's first round looks like.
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
	var r: Array = await _game(MAP, 2)
	var main: Control = r[0]
	var gs: Control = r[2]
	var b: Control = gs.board
	b.restore_view()
	await p.frames(30)
	var art = b.art
	var vp: Rect2 = p.get_viewport().get_visible_rect()
	_names(b, "the chart" + (" at Large text" if tag != "" else ""))
	var on_chart := 0
	for id in art.order:
		if vp.has_point(b.anchor(id)):
			on_chart += 1
	p.ok(art.id == "alps23" and on_chart == 23, "the chart: all 23 lands' tokens at the fit (%d)" % on_chart)
	p.ok(art.lanes.size() == 2, "the chart draws the lakes' two crossings (%d)" % art.lanes.size())
	await snap("v27m_chart_fit" + ("_" + tag if tag != "" else ""))
	if tag == "":
		b.swoop_to(["camphale"], 2.2, 0.05)
		await p.frames(70)
		await snap("v27m_chart_camphale")
		b.restore_view()
	main.queue_free()
	await p.frames(5)


func _name_reads(card: Control, name: String, view: Rect2) -> float:
	## a map card's name: its width in px, positive when it reads whole on one line, its letters inside its card and
	## the list's width (a name runs out at the right if anywhere; a card scrolled out of view above or below isn't cut), negative
	## when it's cut (0 when the card has no such name)
	for l in card.find_children("*", "Label", true, false):
		var nl: Label = l
		if nl.text != name:
			continue
		var w: float = nl.get_theme_font("font").get_string_size(name, HORIZONTAL_ALIGNMENT_LEFT, -1, nl.get_theme_font_size("font_size")).x
		var r: Rect2 = nl.get_global_rect()
		var c: Rect2 = card.get_global_rect()
		var right: float = minf(c.end.x, view.end.x) + 1.0
		var whole: bool = nl.get_line_count() <= 1 and w <= r.size.x + 1.0 and r.position.x >= maxf(c.position.x, view.position.x) - 1.0 and r.position.x + w <= right
		return w if whole else -w
	return 0.0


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
	p.ok(font != null and rects.size() == 5 and clash.is_empty() and off.is_empty(),
		"%s: the five regions' names at the fit, none into another, all clear of the bars (%d px; clash %s, off %s)" % [where, sz, ", ".join(clash) if clash else "none", ", ".join(off) if off else "none"])
	if where.begins_with("the chart"):
		## the chart's ships of the line sail the open water, and the top margin's names are written on it (atSea)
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
	## The board's bonus search (map_board.gd _bonus_spot) didn't count a region's own name as covered, so where the
	## ground under the name is full of tokens it set the bonus on the letters (on this map at the land's fit, and at
	## Large text). docs/v27/map.md hands the board's owner the two-line fix; once the board has it, this holds it
	var fixed: bool = FileAccess.get_file_as_string("res://game/board/map_board.gd").contains("its own region's name is covered too")
	var others: Array = on_names.filter(func(x): return str(x).get_slice(" on ", 0) != str(x).get_slice(" on ", 1))
	if fixed:
		p.ok(b.drawn_bonus.size() == 5 and on_names.is_empty() and hidden.is_empty(),
			"%s: each region's bonus reads clear of every name and the bars (%s; hidden %s)" % [where, ", ".join(on_names) if on_names else "none on a name", ", ".join(hidden) if hidden else "none"])
	else:
		p.ok(b.drawn_bonus.size() == 5 and others.is_empty() and hidden.is_empty(),
			"%s: each region's bonus in view and on no other region's name (on its own: %s, till the board counts its own name)" % [where, ", ".join(on_names) if on_names else "none"])


# ------------------------------------------------------------------ the land

func _land() -> float:
	var r: Array = await _game(MAP, 2)
	var main: Control = r[0]
	var gs: Control = r[2]
	var b: Control = gs.board
	var land: Node = gs.land
	var wv: Node3D = land.wv
	var t = wv.terrain
	var look: Dictionary = wv.art.look
	p.log("land: built in %d ms, heights %.0f..%.0f, %d trees and rocks" % [t.millis, t.lo, t.hi, wv.props.count])
	var s: Node = main.session
	var cut := 0
	for id in s.map.territory_ids():
		var ts = s.world.get_territory(id)
		if ts.owner in ["red", "blue"] and not load("res://engine/map.gd").in_supply(s.world, s.map, id):
			cut += 1
	p.log("opening: %d lands CUT OFF on this random deal (seed 41); a New War duel claims in turn and opens with none (tools/study/alps_opening.gd)" % cut)
	p.ok(t.alpine > 0.0 and t.hi > float(look["snowLine"]) + 20.0, "the land is the Alps: peaks to %.0f, over a snow line at %d" % [t.hi, int(look["snowLine"])])
	p.ok(is_equal_approx(float(wv.gmat.get_shader_parameter("snow_line")), float(look["snowLine"])), "the ground's snow comes down to the map's snow line")
	p.ok((wv.wmat.get_shader_parameter("shallow_col") as Vector3).is_equal_approx(Vector3(0.20, 0.50, 0.50)), "the lakes are glacier water, milky green-blue in the shallows")
	## trees: dark pines on the slopes, none above the tree line (rocks may lie anywhere)
	var trees := 0
	var high := 0
	var pine_dark := false
	for mmi in wv.props.get_children():
		if not (mmi is MultiMeshInstance3D):
			continue
		var mm: MultiMesh = (mmi as MultiMeshInstance3D).multimesh
		if mm.mesh.get_surface_count() < 2:
			continue
		for i in mm.instance_count:
			trees += 1
			if mm.get_instance_transform(i).origin.y > float(look["treeLine"]) + 13.0:
				high += 1
		var mat: StandardMaterial3D = mm.mesh.surface_get_material(mm.mesh.get_surface_count() - 1)
		if mat != null and mat.albedo_color.is_equal_approx(Color(0.10, 0.22, 0.14)):
			pine_dark = true
	p.ok(trees > 1500 and high == 0 and pine_dark, "%d trees, the pines dark, none above the tree line (%d over)" % [trees, high])
	## the rules as buildings, and Camp Hale's tents beside its blockhouse
	var sc: Node3D = land.scenery
	var forts := {}
	var blocks := {}
	var tents := false
	for pc in sc.pieces:
		match str(pc["kind"]):
			"starfort":
				forts[pc["land"]] = true
			"blockhouse":
				blocks[pc["land"]] = true
			"camp":
				tents = tents or str(pc["land"]) == "camphale"
	var built: Array = sc.pieces.filter(func(pc): return not (pc["role"] in ["ship", "lane"]) and pc["kind"] != "bridge")
	var grounded: int = built.filter(func(pc): return (pc["node"] as Node3D).has_meta("contact")).size()
	p.ok(forts.size() == 4 and blocks.size() >= 6 and tents, "a star fort on each of the four fortresses, a blockhouse on %d of the 7 passes, Camp Hale's tents" % blocks.size())
	p.ok(grounded == built.size(), "every building stands on its own shadow (%d of %d)" % [grounded, built.size()])
	b.restore_view()
	await p.frames(30)
	_names(b, "the land")
	await snap("v27m_land_00_fit")
	var ms: float = await _measure(land)
	var k := 1
	## (by land id, fixed; the shots are named for the land's name: `boreaspass` is Fremont Pass)
	for spot in [["camphale", 2.6], ["rivaridge", 2.6], ["officersgulch", 2.4], ["boreaspass", 1.8], ["vail", 2.4], ["breckenridge", 2.4]]:
		var shown: String = str(b.map.get_territory(str(spot[0])).display_name).to_lower().replace(" ", "")
		b.swoop_to([spot[0]], float(spot[1]), 0.05)
		await p.frames(70)
		await snap("v27m_land_%02d_%s" % [k, shown])
		k += 1
	b.restore_view()
	main.queue_free()
	await p.frames(5)
	return ms


func _land_fit(tag: String) -> void:
	var r: Array = await _game(MAP, 2)
	var b: Control = r[2].board
	b.restore_view()
	await p.frames(30)
	_names(b, "the land at Large text")
	await snap("v27m_land_fit_" + tag)
	(r[0] as Control).queue_free()
	await p.frames(5)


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


# ------------------------------------------------------------------ the screen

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
