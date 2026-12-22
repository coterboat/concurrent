## probe-secs: 2400
## v2.10.1: the battlefield read at a glance, the three things four fresh players tripped on (the 12-17 run logs, "For
## Alex 8"). Player D's Capital war (wars/20261217T101525-1797503383.json), rounds 2 and 4 played again as they were
## played, with the battlefield for the player's fights, at 1440×900 and at Large text. In every battle:
##   a) a commander's words never sit on a commander's name ("GOVERNOR QUIL")
##   b) the result's line is whole, inside the window, and clear of the "−1" marks, the dice and the fronts' tags
##   c) no words on the field under 13 design px (they were 11), the plates' sums on their parchment, and the rule's line keeps between the two faces
##   SHOT_DIR=/dir ./scripts/shot.sh v210r
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const Hash := preload("res://engine/hash.gd")

const WAR := "res://wars/20261217T101525-1797503383.json"
const SCALES := [[1.0, "1440"], [1.15, "large"]]
const LEAST := 13
const BattleClose := preload("res://game/ui/battle_close.gd")

var p
var main: Control
var gs: Control
var s: Node
var _d: Dictionary
var _names := 0 ## frames with a bubble up beside a name
var _name_bad := ""
var _results := 0
var _result_bad := ""
var _small := {}
var _rule_bad := ""
var _plates := 0
var _plate_bad := ""
var _snapped := {}


func run(probe) -> void:
	p = probe
	for k in ["music", "sfx", "ambience", "voices"]:
		Settings.data[k] = 0.0
	Settings.data["speed"] = "fast"
	Settings.data["battles"] = "mine"
	Settings.data["roll_yourself"] = false
	Settings.data["dice_help_seen"] = 2
	Settings.data["motion"] = "paintings"
	_d = JSON.parse_string(FileAccess.get_file_as_string(WAR))
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	var only := OS.get_environment("V210R") ## "1440" or "large": just that size
	for sc in SCALES:
		if only != "" and only != str(sc[1]):
			continue
		await _scale(float(sc[0]))
		_names = 0
		_name_bad = ""
		_results = 0
		_result_bad = ""
		_small = {}
		_rule_bad = ""
		_plates = 0
		_plate_bad = ""
		for rn in [2, 4]:
			await _round(rn, str(sc[1]))
		p.ok(_names > 0 and _name_bad == "", "%s: a commander's words never sit on a name (%d looks%s)" % [sc[1], _names, _name_bad])
		p.ok(_results > 1 and _result_bad == "", "%s: the result's line is whole and clear of the marks, the dice and the tags (%d battles%s)" % [sc[1], _results, _result_bad])
		p.ok(_small.is_empty(), "%s: no words on the field under %d px (%s)" % [sc[1], LEAST, str(_small)])
		p.ok(_plates > 0 and _plate_bad == "", "%s: every plate's sums stand on its parchment (%d looks%s)" % [sc[1], _plates, _plate_bad])
		p.ok(_rule_bad == "", "%s: the rule's line keeps between the faces%s" % [sc[1], _rule_bad])
	await _scale(1.0)
	if s != null:
		s.clear_save()
	p.log("v210r probe done")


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
	var th: Control = gs.theater
	var seen := {}
	guard = 0
	while guard < 20000 and (s.phase == Session.Phase.RESOLVING or s.phase == Session.Phase.CINEMA):
		guard += 1
		if th.visible:
			await _look(th)
			var st: String = str(th._state)
			if st == "done":
				var key := "r%d_b%d_%s" % [rn, int(th._bi), str(th._result.text)]
				if not seen.has(key):
					seen[key] = true
					_results += 1
					p.steady(true)
					await p.secs(0.5)
					await _look(th)
					_result_look(th)
					await _snap("%s_r%d_%02d" % [tag, rn, seen.size()])
					p.steady(false)
				th.press()
			elif st in ["ready", "call"]:
				th.press()
		elif bool(gs.cinema.get("_active")) and not bool(gs.cinema.get("_waiting")):
			gs.cinema.advance()
		await p.frames(1)
	p.ok(not seen.is_empty(), "%s round %d: his battles were fought on the field (%d)" % [tag, rn, seen.size()])
	p.ok(Hash.world_hash(s.world) == str((_d["hashes"] as Array)[rn - 1]), "%s round %d: played again as it was played (the kept hash)" % [tag, rn])
	if gs.recap.visible:
		gs.primary_action()
	await p.frames(6)


func _words(l: Label) -> Rect2:
	## where a label's words are, not its box
	var r: Rect2 = l.get_global_rect()
	var w: float = 0.0
	var h: float = l.get_line_count() * l.get_line_height()
	if l.autowrap_mode != TextServer.AUTOWRAP_OFF:
		w = r.size.x
	else:
		w = l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
	return Rect2(r.position.x + (r.size.x - w) * 0.5, r.position.y, w, h)


func _look(th: Control) -> void:
	var names: Array = [th._name_a, th._name_b]
	for x in th._extra:
		names.append(x["name"])
	for f in [th._face_a, th._face_b]:
		var b: Control = f._bubble
		if b.visible and b.modulate.a > 0.5:
			_names += 1
			for n in names:
				if (n as Label).text != "" and _words(n).intersects(b.get_global_rect()):
					_name_bad = "; \"%s\" under \"%s\"" % [(n as Label).text, f._bubble_text.text]
					if not _snapped.has(f._bubble_text.text):
						_snapped[f._bubble_text.text] = true
						p.log("on a name: %s at %s, bubble %s, face %s, state %s, melee %s" % [(n as Label).text, str(_words(n)), str(b.get_global_rect()), str((f as Control).get_global_rect()), str(th._state), str(th._melee)])
						await _snap("name_%d" % _snapped.size())
	for l in th.find_children("*", "Label", true, false):
		var lb: Label = l
		if lb.is_visible_in_tree() and lb.text.strip_edges() != "" and lb.get_theme_font_size("font_size") < LEAST:
			_small[lb.text.left(28)] = lb.get_theme_font_size("font_size")
	for r in th._reads:
		if is_instance_valid(r) and not (r as Node).is_queued_for_deletion() and (r as Node).has_node("Terms0") and (r as Control).scale.is_equal_approx(Vector2.ONE):
			var box: Rect2 = (r as Control).get_global_rect()
			var paper := Rect2(box.position + box.size * BattleClose.PAPER.position, box.size * BattleClose.PAPER.size)
			_plates += 1
			for tn in ["Terms0", "Terms1"]: ## (v2.11: each total's sum under it)
				var tm: Label = (r as Node).get_node_or_null(tn)
				if tm != null and not paper.grow(1.5).encloses(_words(tm)):
					_plate_bad = "; \"%s\" %s off %s" % [tm.text, str(_words(tm)), str(paper)]
	var rule: Label = th._score
	if rule.text != "":
		var r: Rect2 = _words(rule)
		for f in [th._face_a, th._face_b, th._name_a, th._name_b]:
			var fr: Rect2 = _words(f) if f is Label else (f as Control).get_global_rect()
			if r.intersects(fr):
				_rule_bad = "; \"%s\"" % rule.text


func _result_look(th: Control) -> void:
	var r: Rect2 = _words(th._result)
	var view := Rect2(Vector2.ZERO, th.get_viewport_rect().size)
	if not view.encloses(r):
		_result_bad += "; \"%s\" runs off the window" % th._result.text
	for m in th._reads:
		if is_instance_valid(m) and not (m as Node).is_queued_for_deletion() and (m as Node).has_meta("loss") and _words(m).intersects(r):
			_result_bad += "; \"%s\" on a mark" % th._result.text
			break
	for i in 6:
		var at: Vector2 = th._tray.global_position + th._tray.die_screen(i)
		if i < th._reads.size() and r.has_point(at):
			_result_bad += "; \"%s\" on a die" % th._result.text
	for t in th._marks.tags:
		if str(t["text"]) != "" and (t["node"] as Control).get_global_rect().intersects(r):
			_result_bad += "; \"%s\" on a front's tag" % th._result.text


func _scale(k: float) -> void:
	var win: Window = p.get_window()
	win.min_size = Vector2i(200, 200)
	win.mode = Window.MODE_WINDOWED
	win.size = Vector2i(1440, 900)
	Settings.data["ui_scale"] = k
	Settings.apply()
	await p.frames(10)


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	p.get_viewport().get_texture().get_image().save_png(OS.get_environment("SHOT_DIR") + "/v210r_" + name + ".png")
