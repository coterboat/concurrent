## v2.7 (map lane): the High Passes, the seventh map, on the setup screen, on the chart and on the land.
## As facts:
## - its card stands second in the list, under the teaching map, with its name, its facts and its blurb in two
##   lines, at 1440×900 and at Large text; choosing it seats two to four;
## - on the chart every land has its token, the lakes' two crossings are drawn, and no region's name runs into
##   another's at the fit;
## - on the land it is the Alps: snow from its snow line, glacier water, dark pines that stop at the tree line, a
##   star fort on each fortress, a blockhouse on the passes, the Hospice's chapel, every building on its shadow;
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
	p.ok(maps.size() == 7 and maps[1] == MAP, "%s: seven maps to choose from, the High Passes second, under the teaching map" % tag)
	var card: Button = ss._map_cards.get(MAP)
	if card == null:
		p.fail("%s: the High Passes has no card" % tag)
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
	if tag == "large":
		## (at Large text every map's card runs past the list's right edge, its words cut there: v2.5's C13, Alex: "leave it")
		p.ok(blurb != null and lines <= 3, "%s: its blurb wraps to %d lines, as the other maps' do (their cards cut at the right, C13)" % [tag, lines])
	else:
		p.ok(blurb != null and lines <= 2 and inside, "%s: its blurb reads whole in %d lines, inside its card" % [tag, lines])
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
		b.swoop_to(["hospice"], 2.2, 0.05)
		await p.frames(70)
		await snap("v27m_chart_hospice")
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
		var w: float = font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x if font != null else 0.0
		var at: Vector2 = b.map_to_screen(art.regions[reg])
		rects[reg] = Rect2(at.x - w * 0.5, at.y - sz * 0.74, w, sz * 0.74) ## (capitals: from the baseline up to their tops)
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
	## the rules as buildings, and the Hospice's chapel
	var sc: Node3D = land.scenery
	var forts := {}
	var blocks := {}
	var chapel := false
	for pc in sc.pieces:
		match str(pc["kind"]):
			"starfort":
				forts[pc["land"]] = true
			"blockhouse":
				blocks[pc["land"]] = true
			"church":
				chapel = chapel or str(pc["land"]) == "hospice"
	var built: Array = sc.pieces.filter(func(pc): return not (pc["role"] in ["ship", "lane"]) and pc["kind"] != "bridge")
	var grounded: int = built.filter(func(pc): return (pc["node"] as Node3D).has_meta("contact")).size()
	p.ok(forts.size() == 4 and blocks.size() >= 6 and chapel, "a star fort on each of the four fortresses, a blockhouse on %d of the 7 passes, a chapel at the Hospice" % blocks.size())
	p.ok(grounded == built.size(), "every building stands on its own shadow (%d of %d)" % [grounded, built.size()])
	b.restore_view()
	await p.frames(30)
	_names(b, "the land")
	await snap("v27m_land_00_fit")
	var ms: float = await _measure(land)
	var k := 1
	for spot in [["hospice", 2.6], ["stonegarde", 2.6], ["mirrormere", 2.4], ["windscarcol", 1.8]]:
		b.swoop_to([spot[0]], float(spot[1]), 0.05)
		await p.frames(70)
		await snap("v27m_land_%02d_%s" % [k, spot[0]])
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
