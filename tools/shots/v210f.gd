## v2.10, the final count. Three fresh players in a row: the war's last report showed the final score in a table
## above a button that said "See who won". Three kept wars (wars/: won on points, won by sealed orders while
## behind on points, and one with a commander put out), each loaded as a save is and shown on the war's last
## report, at 1440×900 and at Large text. As facts:
## - as the report opens every commander stands at the score he took into the last round, and nothing on it
##   says who won: no verdict, no final score;
## - they are counted one at a time, the winner last, and the count takes its seconds by the clock;
## - then the verdict is written in the war's own sentence and the winner's row lit (the rows stand in the order
##   the commanders went into the round, so the table's order gives nothing away),
##   every score the session's own;
## - the button says "The war is over"; pressed while the count runs it ends the count and stays; pressed again
##   it leaves;
## - with films set to Still paintings the count is simply made;
## - everything is whole on the screen.
##   SHOT_DIR=/dir ./scripts/shot.sh v210f
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Recap := preload("res://game/ui/recap.gd")
const Chronicle := preload("res://game/ui/chronicle.gd")
const Style := preload("res://game/core/style.gd")

const SCREENS := [[Vector2i(1440, 900), 1.0, "1440"], [Vector2i(1440, 900), 1.15, "large"]]
const WARS := [
	["res://wars/20261209T112957-1796816431.json", "points"],
	["res://wars/20261211T081404-1796977730.json", "orders"],
	["res://wars/20261210T094427-1796896595.json", "out"],
]

var p
var recap: Control
var _left := 0


func run(probe) -> void:
	p = probe
	p.get_window().min_size = Vector2i(200, 200)
	await _on(SCREENS[0])
	var back := ColorRect.new()
	back.color = Color(0.05, 0.07, 0.1)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	p.get_tree().root.add_child(back)
	var k := 0
	for spec in WARS:
		var s: Node = _load(str(spec[0]))
		p.ok(s != null and str(s.winner) != "", "a kept war loads to its end (%s)" % str(spec[1]))
		if s == null:
			continue
		for sc in SCREENS:
			await _on(sc)
			await _report(s, "%s at %s" % [str(spec[1]), sc[2]], "%s_%s" % [str(spec[1]), sc[2]], k == 0 and sc == SCREENS[0])
		k += 1
		s.queue_free()
	await _on(SCREENS[0])
	p.log("v210f probe done")


func _load(path: String) -> Node:
	var text: String = FileAccess.get_file_as_string(path)
	if typeof(JSON.parse_string(text)) != TYPE_DICTIONARY:
		return null
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(text)
	f.close()
	var s: Node = Session.new()
	s.instant = true
	p.get_tree().root.add_child(s)
	var ok: bool = s.load_save()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Session.SAVE_PATH))
	return s if ok else null


func _open(s: Node) -> Control:
	if recap != null and is_instance_valid(recap):
		recap.queue_free()
	recap = Recap.new()
	recap.session = s
	p.get_tree().root.add_child(recap)
	_left = 0
	recap.continue_pressed.connect(func(): _left += 1)
	recap.show_round()
	return recap.final_count


func _report(s: Node, name: String, tag: String, first: bool) -> void:
	Settings.data["motion"] = "paintings"
	var w: String = str(s.winner)
	var final := {}
	for r in s.standings():
		final[str(r["id"])] = int(r["score"])
	var prev: Dictionary = s.history[s.history.size() - 2]["score"]
	var fc: Control = _open(s)
	await p.frames(3)
	p.ok(fc != null and recap.find_child("FinalCount", true, false) == fc, "%s: the war's last report holds the count" % name)
	if fc == null:
		return
	## as it opens: last round's scores, no verdict
	var opens := true
	var said: Array = []
	for r in fc.rows:
		opens = opens and (r["score"] as Label).text == str(int(prev.get(str(r["id"]), 0)))
		said.append("%s %s" % [s.name_of(str(r["id"])), (r["score"] as Label).text])
	var verdict: Label = fc.verdict
	p.ok(opens and not fc.settled and is_zero_approx(verdict.modulate.a) and (fc.counted as Array).is_empty(), "%s: it opens on the scores they took into the last round, and says nothing of who won (%s)" % [name, ", ".join(PackedStringArray(said))])
	var btn: Button = recap.find_child("Continue", true, false)
	p.ok(btn != null and btn.text.begins_with("The war is over") and not _texts(recap).contains("See who won"), "%s: the button says what it does (\"%s\")" % [name, btn.text if btn else ""])
	await _snap("%s_0_opens" % tag)
	if first:
		## the count by the clock: watched to its end
		var t0: int = Time.get_ticks_msec()
		var mid_shot := false
		while not fc.settled and Time.get_ticks_msec() - t0 < 20000:
			await p.frames(1)
			if not mid_shot and (fc.counted as Array).size() >= 2:
				mid_shot = true
				p.ok(is_zero_approx(verdict.modulate.a) and not (fc.counted as Array).has(w), "%s: mid-count, two commanders counted and the winner still to come, the verdict unwritten" % name)
				await _snap("%s_1_counting" % tag)
		var took: float = float(Time.get_ticks_msec() - t0) / 1000.0
		p.ok(fc.settled and took >= float(fc.length()) - 0.6 and took <= float(fc.length()) + 4.0, "%s: the count takes its seconds by the clock (%.1f s; it is %.1f s long)" % [name, took, float(fc.length())])
	else:
		## pressed while it runs: the count ends, and the report stays
		recap.go_on()
		await p.frames(2)
		p.ok(fc.settled and _left == 0 and recap.visible, "%s: the button pressed mid-count ends the count, and the report stays" % name)
	await p.frames(3)
	var order: Array = fc.counted
	var right := true
	for r in fc.rows:
		right = right and (r["score"] as Label).text == str(int(final[str(r["id"])]))
	p.ok(right and order.size() == (s.seats as Array).size() and str(order[-1]) == w, "%s: every score is the session's own, and the winner was counted last (%s)" % [name, ", ".join(PackedStringArray(order))])
	var lit: Label = fc.find_child("Score_" + w, true, false)
	var gold: bool = lit != null and lit.has_theme_color_override("font_color") and lit.get_theme_color("font_color").is_equal_approx(Style.GOLD)
	var others_plain := true
	var stood := true
	var before := 1 << 30
	for r in fc.rows:
		if str(r["id"]) != w:
			others_plain = others_plain and not (r["score"] as Label).get_theme_color("font_color").is_equal_approx(Style.GOLD)
		stood = stood and int(r["from"]) <= before
		before = int(r["from"])
	p.ok(is_equal_approx(verdict.modulate.a, 1.0) and verdict.text == Chronicle.how_said(s) and gold and others_plain and stood,
		"%s: the verdict in the war's own sentence, the winner's row lit and no other; the rows in the order they went into the round (\"%s\")%s" % [name, verdict.text, "" if gold and others_plain and stood else " [lit %s, others plain %s, order %s]" % [gold, others_plain, stood]])
	var vis: Rect2 = p.get_viewport().get_visible_rect().grow(1.0)
	var off: Array = []
	for c in recap.find_children("*", "Control", true, false):
		var ctl: Control = c
		if ctl.is_visible_in_tree() and (ctl is Label or ctl is Button) and not _scrolled(ctl) and not vis.encloses(ctl.get_global_rect()):
			off.append(ctl.name)
	p.ok(off.is_empty(), "%s: the report whole on the screen (%s)" % [name, "nothing off it" if off.is_empty() else ", ".join(PackedStringArray(off))])
	await _snap("%s_2_counted" % tag)
	recap.go_on()
	await p.frames(2)
	p.ok(_left == 1, "%s: pressed once the count is made, it leaves" % name)
	if first:
		Settings.data["motion"] = "off"
		var fc2: Control = _open(s)
		await p.frames(2)
		p.ok(fc2.settled and is_equal_approx((fc2.verdict as Label).modulate.a, 1.0) and (fc2.find_child("Score_" + w, true, false) as Label).text == str(int(final[w])), "%s: with films set to Still paintings the count is simply made" % name)
		Settings.data["motion"] = "paintings"
	recap.visible = false


func _scrolled(c: Control) -> bool:
	var n: Node = c.get_parent()
	while n != null and n != recap:
		if n is ScrollContainer:
			return true
		n = n.get_parent()
	return false


func _texts(n: Node) -> String:
	var out := ""
	if n is Label:
		out += (n as Label).text + "\n"
	if n is Button:
		out += (n as Button).text + "\n"
	for ch in n.get_children():
		out += _texts(ch)
	return out


func _on(sc: Array) -> void:
	var win: Window = p.get_window()
	var size: Vector2i = sc[0]
	if win.size != size or absf(win.content_scale_factor - float(sc[1])) > 0.001:
		win.mode = Window.MODE_WINDOWED
		win.size = size
		Settings.data["ui_scale"] = sc[1]
		Settings.apply()
		await p.frames(10)


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = p.get_viewport().get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR").path_join("v210f_" + name + ".png"))
