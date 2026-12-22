## probe-secs: 1200
## v2.11, the finish lane: the battlefield can be read (the three things four fresh players hit on 12-17). Governor Quill's
## 16 against the player's Docks from a kept war (wars/20261217T101525-1797503383.json, round 4: the longest name in the
## game on the left, a retreat, the longest verdict), then one of the player's own assaults (round 2), at 1440×900, at
## Large text and on a 1366×768 laptop at Large. Watched every frame while it plays:
##   A  a commander's words never sit (two frames running) on a commander's name, his count, the title or the rule line
##   B  the verdict stands clear of the dice, the "−1"s and the score plates, on a band of its own, inside the window,
##      and clear of the shout
##   C  nothing on the field is written smaller than 13 px (as the window shows it), and the rule line keeps between
##      the two portraits
##   SHOT_DIR=/dir ./scripts/shot.sh v211b
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const Style := preload("res://game/core/style.gd")

const WAR := "res://wars/20261217T101525-1797503383.json"
const SCALES := [[1.0, "1440", Vector2i(1440, 900)], [1.15, "large", Vector2i(1440, 900)], [1.15, "laptop", Vector2i(1366, 768)]]

var p
var main: Control
var gs: Control
var s: Node
var vp: Viewport
var _d: Dictionary


func run(probe) -> void:
	p = probe
	vp = p.get_viewport()
	for k in ["music", "sfx", "ambience", "voices"]:
		Settings.data[k] = 0.0
	Settings.data["speed"] = "fast"
	Settings.data["battles"] = "mine"
	Settings.data["roll_yourself"] = false
	Settings.data["dice_help_seen"] = 2
	_d = JSON.parse_string(FileAccess.get_file_as_string(WAR))
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().min_size = Vector2i(200, 200)
	for sc in SCALES:
		var win: Window = p.get_window()
		win.mode = Window.MODE_WINDOWED
		win.size = sc[2]
		Settings.data["ui_scale"] = sc[0]
		Settings.apply()
		await p.frames(10)
		await _round(4, str(sc[1]))
		if str(sc[1]) != "large":
			await _round(2, str(sc[1]))
	if s != null:
		s.clear_save()
	p.log("v211b probe done")


func _words(l: Label) -> Rect2:
	## the words as drawn, not the label's box
	var n: int = maxi(1, l.get_line_count())
	var f: Font = l.get_theme_font("font")
	var fs: int = l.get_theme_font_size("font_size")
	var w := 0.0
	if n == 1 or l.autowrap_mode == TextServer.AUTOWRAP_OFF:
		w = f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	else:
		w = f.get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, l.size.x, fs).x
	var x: float = 0.0
	if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER:
		x = (l.size.x - w) * 0.5
	elif l.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT:
		x = l.size.x - w
	return l.get_global_transform() * Rect2(x, 0, w, l.size.y)


func _labels(n: Node, out: Array) -> Array:
	for c in n.get_children():
		if c is Label and (c as Label).is_visible_in_tree() and (c as Label).text.strip_edges() != "":
			out.append(c)
		_labels(c, out)
	return out


func _round(rn: int, tag: String) -> void:
	var d: Dictionary = _d.duplicate(true)
	for k in ["sheets", "maneuvers", "hashes"]:
		d[k] = (d[k] as Array).slice(0, rn - 1)
	d["winner"] = ""
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	main.continue_game()
	await p.frames(10)
	s = main.session
	gs = main.current
	var guard := 0
	while not (s.phase == Session.Phase.PLANNING and s.is_human(s.planner) and not bool(gs.cinema.get("_active"))) and guard < 1500:
		guard += 1
		await p.frames(1)
	if gs.recap.visible:
		gs.primary_action()
		await p.frames(10)
	var me: String = s.planner
	for raw in (_d["sheets"] as Array)[rn - 1]:
		if str(raw.get("playerId", "")) == me:
			s.drafts[me] = Types.Sheet.from_dict(raw)
	var err: String = s.lock()
	if err != "":
		p.ok(false, "%s round %d: the player's own sheet seals (%s)" % [tag, rn, err])
		return
	var th: Control = gs.get("theater")
	var scale: float = p.get_window().get_final_transform().get_scale().x
	var bubbles := 0
	var over := {}
	var was := {} ## the last frame's overlaps: a bubble is placed again the frame after the words it clears change
	var small := {}
	var verdicts := 0
	var bad := {}
	var rule_bad := {}
	var rules := 0
	var snapped := {}
	guard = 0
	while guard < 20000 and (s.phase == Session.Phase.RESOLVING or s.phase == Session.Phase.CINEMA):
		guard += 1
		if th != null and th.visible:
			var faces: Array = [th._face_a, th._face_b]
			var keep: Array = [th._name_a, th._name_b, th._count_a, th._count_b, th._title, th._sub, th._score]
			for x in th._extra:
				faces.append(x["face"])
				keep.append(x["name"])
				keep.append(x["count"])
			var now := {}
			for fc in faces:
				if not is_instance_valid(fc) or not fc._bubble.is_visible_in_tree():
					continue
				bubbles += 1
				var br: Rect2 = fc._bubble.get_global_rect()
				for l in keep:
					if (l as Label).text != "" and (l as Label).is_visible_in_tree() and br.intersects(_words(l)):
						now["\"%s\" over \"%s\"" % [fc._bubble_text.text.left(24), (l as Label).text.left(24)]] = true
			for k in now:
				if was.has(k):
					over[k] = true
					if not snapped.has("over"):
						snapped["over"] = true
						await _snap("%s_r%d_words_over" % [tag, rn])
			was = now
			for l in _labels(th, []):
				if (l as Label).modulate.a < 0.5:
					continue
				var px: float = float((l as Label).get_theme_font_size("font_size")) * (l as Label).get_global_transform().get_scale().x * scale
				if px < 13.0 and absf((l as Label).get_global_transform().get_scale().x - 1.0) < 0.01:
					small["%s \"%s\" %.1f px" % [(l as Label).name, (l as Label).text.left(30), px]] = true
			if th._score.text != "" and th._score.is_visible_in_tree():
				rules += 1
				var rr: Rect2 = _words(th._score)
				if rr.intersects(th._face_a.get_global_rect()) or rr.intersects(th._face_b.get_global_rect()):
					rule_bad["\"%s\" %s" % [th._score.text, str(rr)]] = true
			if str(th._state) in ["ready", "call"] and th._reads.size() > 2 and not snapped.has("plates"):
				snapped["plates"] = true
				await _snap("%s_r%d_plates" % [tag, rn])
			if str(th._state) == "done":
				p.steady(true)
				await p.secs(0.5)
				verdicts += 1
				var res: Rect2 = _words(th._result)
				var view := Rect2(Vector2.ZERO, vp.get_visible_rect().size)
				if not view.encloses(res):
					bad["\"%s\" past the window" % th._result.text] = true
				if res.intersects(_words(th._shout)) and th._shout.modulate.a > 0.05 and th._shout.text != "":
					bad["\"%s\" over the shout" % th._result.text] = true
				for r in th._reads:
					if is_instance_valid(r) and not (r as Node).is_queued_for_deletion() and res.intersects(_words(r) if r is Label else (r as Control).get_global_rect()):
						bad["\"%s\" over \"%s\"" % [th._result.text, (r as Label).text if r is Label else "a score plate"]] = true
				for i in th._tray._dice.size():
					var at: Vector2 = th._tray.get_global_transform() * th._tray.die_screen(i)
					if res.intersects(Rect2(at - Vector2(34, 34), Vector2(68, 68))):
						bad["\"%s\" over die %d" % [th._result.text, i]] = true
				await _snap("%s_r%d_done%d" % [tag, rn, verdicts])
				p.steady(false)
				th.press()
				while th.visible and str(th._state) == "done" and guard < 20000:
					guard += 1
					await p.frames(1)
			elif str(th._state) in ["ready", "call"]:
				th.press()
		elif bool(gs.cinema.get("_active")) and not bool(gs.cinema.get("_waiting")):
			gs.cinema.advance()
		await p.frames(1)
	var at := "%s round %d" % [tag, rn]
	p.ok(bubbles > 0 and over.is_empty(), "%s: a commander's words clear the names, counts, title and rule (%d frames with words up; %s)" % [at, bubbles, str(over.keys())])
	p.ok(verdicts > 0 and bad.is_empty(), "%s: the verdict clears the dice, the losses, the plates and the shout (%d battles; %s)" % [at, verdicts, str(bad.keys())])
	p.ok(small.is_empty(), "%s: nothing on the field is under 13 px (%s)" % [at, str(small.keys())])
	p.ok(rules > 0 and rule_bad.is_empty(), "%s: the rule line keeps between the portraits (%s)" % [at, str(rule_bad.keys())])
	if gs.recap.visible:
		gs.primary_action()
	await p.frames(6)


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(OS.get_environment("SHOT_DIR") + "/v211b_" + name + ".png")
