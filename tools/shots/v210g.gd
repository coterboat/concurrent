## v2.10, the Gazette: the war that just ended as a paper's front page, opened from the ending. Three kept
## wars (wars/: one won on points after a late lead change, one won by sealed orders held a round, one in
## which a commander was put out), each loaded as a save is and shown on the ending, at 1440×900 and at
## Large text (1252×783). As facts:
## - the ending offers "Read the Gazette" beside "Watch it played back", both whole on the screen;
## - the paper opens whole on the screen, its masthead the map's, its headline and deck the war's own;
## - the lead names the round the war turned on, and that round is the one the scores say;
## - Old scores names the two commanders who hurt each other most, Fortune's ledger the one the dice loved
##   and the one they robbed (as session.luck_of has them), the butcher's bill every commander who fought;
## - the count round by round is drawn, a line a commander, the turn ruled on it; the table's closing words quoted;
## - nothing printed is cut off: every column holds its words at both sizes;
## - the paper comes down turned and settles flat; with films set to Still paintings it is simply there;
## - Esc folds it away and the ending is as it was; a click outside the paper does the same.
## The wars are only read (replayed from a copy in the probe's slot); the career is a file of the probe's own.
##   SHOT_DIR=/dir ./scripts/shot.sh v210g
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Career := preload("res://game/core/career.gd")
const Gazette := preload("res://game/ui/war_gazette.gd")
const Chronicle := preload("res://game/ui/chronicle.gd")

const SCREENS := [
	[Vector2i(1440, 900), 1.0, "1440"],
	[Vector2i(1440, 900), 1.15, "large"],
]
const WARS := [
	["res://wars/20261209T112957-1796816431.json", "points"],
	["res://wars/20261211T081404-1796977730.json", "orders"],
	["res://wars/20261210T094427-1796896595.json", "out"],
]
const PROBE_CAREER := "user://probe_career_v210g.json"

var p
var go: Control


func run(probe) -> void:
	p = probe
	var had: bool = FileAccess.file_exists(Career.DEFAULT_PATH)
	var stamp: int = FileAccess.get_modified_time(Career.DEFAULT_PATH) if had else 0
	_rm(PROBE_CAREER)
	Career.PATH = PROBE_CAREER
	p.get_window().min_size = Vector2i(200, 200)
	await _on(SCREENS[0])
	go = load("res://game/ui/game_over.gd").new()
	go.theme = load("res://game/core/style.gd").theme() ## (v2.11: as in the game)
	p.get_tree().root.add_child(go)
	var k := 0
	for spec in WARS:
		var s: Node = _load(str(spec[0]))
		p.ok(s != null and str(s.winner) != "", "a kept war loads to its end (%s: %s won in %d rounds)" % [str(spec[1]), s.name_of(s.winner) if s != null else "?", (s.rounds_log as Array).size() if s != null else 0])
		if s == null:
			continue
		await _war(s, str(spec[1]), k == 0)
		k += 1
	await _on(SCREENS[0])
	_rm(PROBE_CAREER)
	Career.PATH = Career.DEFAULT_PATH
	p.ok(FileAccess.file_exists(Career.DEFAULT_PATH) == had and (not had or FileAccess.get_modified_time(Career.DEFAULT_PATH) == stamp),
		"the player's own service record is exactly as it was (%s)" % ("there, untouched" if had else "none, and none made"))
	p.log("v210g probe done")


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
	_rm(Session.SAVE_PATH)
	return s if ok else null


func _war(s: Node, tag: String, first: bool) -> void:
	var ed: Dictionary = Gazette.edition(s)
	var facts: Dictionary = ed["facts"]
	p.log("  %s: %s | %s" % [tag, str(ed["headline"]), " ".join(PackedStringArray(ed["lead"]))])
	for sc in SCREENS:
		await _on(sc)
		Settings.data["motion"] = "paintings"
		go.session = s
		go.show_result()
		go.finish()
		await p.frames(8)
		var name: String = "%s at %s" % [tag, sc[2]]
		var watch: Button = go.find_child("Watch", true, false)
		var read: Button = go.find_child("GazetteButton", true, false)
		p.ok(read != null and watch != null and read.is_visible_in_tree() and _inside(read) and _inside(watch) and not read.get_global_rect().intersects(watch.get_global_rect())
			and is_equal_approx(read.get_global_rect().position.y, watch.get_global_rect().position.y),
			"%s: the ending offers the Gazette beside the map played back, both whole on the screen" % name)
		if read == null:
			continue
		await _snap("%s_%s_0_ending" % [tag, sc[2]])
		## ---- the drop (the first war, at 1440): turned and above the table, then flat
		if first and sc == SCREENS[0]:
			await p.steady(true, 1.0 / 30.0)
			var pg: Control = go.open_gazette()
			await p.frames(4)
			var paper: Control = pg.paper
			p.ok(not pg.settled and absf(paper.rotation) > 0.005 and paper.scale.x > 1.0, "the paper comes down turned (%.1f° and %.0f%% its size, four frames in)" % [rad_to_deg(paper.rotation), paper.scale.x * 100.0])
			await _snap("%s_%s_1_dropping" % [tag, sc[2]])
			for k in 90: ## (until it lies there: the first paper of a run loads its picture and its music on the way down)
				if pg.settled:
					break
				await p.frames(1)
			p.ok(pg.settled and is_zero_approx(paper.rotation) and paper.scale.is_equal_approx(Vector2.ONE) and is_equal_approx(paper.modulate.a, 1.0), "...and settles flat on the table")
			await p.steady(false)
			pg.close()
			await p.frames(3)
			## Still paintings: no drop
			Settings.data["motion"] = "off"
			var pg2: Control = go.open_gazette()
			await p.frames(1)
			p.ok(pg2.settled and is_zero_approx(pg2.paper.rotation) and is_equal_approx(pg2.paper.modulate.a, 1.0), "with films set to Still paintings the paper is simply there, flat, from its first frame")
			pg2.close()
			await p.frames(3)
			Settings.data["motion"] = "paintings"
		var page: Control = go.open_gazette()
		page.finish()
		await p.frames(8)
		p.ok(page.fitted and float(page.type_scale) >= 0.75, "%s: the page is set in type that fits it (%d%% of the page's own)" % [name, int(round(float(page.type_scale) * 100.0))])
		var paper2: Control = page.paper
		p.ok(page.is_visible_in_tree() and _inside(paper2) and paper2.size.x >= 900.0, "%s: the paper lies whole on the screen (%d × %d)" % [name, int(paper2.size.x), int(paper2.size.y)])
		var mast: Label = page.find_child("Masthead", true, false)
		var head: Label = page.find_child("Headline", true, false)
		var deck: Label = page.find_child("Deck", true, false)
		p.ok(mast != null and mast.text.contains(str(s.map.display_name).trim_prefix("The ")) and mast.text.ends_with("Gazette") and _whole(mast),
			"%s: the masthead is the map's (\"%s\")" % [name, mast.text if mast else ""])
		p.ok(head != null and head.text == Gazette.headline(s).to_upper() and deck != null and deck.text == Chronicle.how_said(s) and _whole(head),
			"%s: the headline, and under it how the war was won in its own words (\"%s\" / \"%s\")" % [name, head.text if head else "", deck.text if deck else ""])
		var lead: Label = page.find_child("LeadFirst", true, false)
		var tr: int = int(facts.get("turn_round", 0))
		var said_round: bool = lead != null and (lead.text.contains("%s round" % Gazette.ordinal(tr)) or lead.text.contains("in the %s" % Gazette.ordinal(tr)) or str(facts["turn_how"]) == "never")
		p.ok(said_round and tr >= 1 and tr <= (s.rounds_log as Array).size() and _turn_true(s, facts), "%s: the lead names the round the war turned on, and the scores agree (round %d, %s: \"%s\")" % [name, tr, str(facts["turn_how"]), lead.text if lead else ""])
		if facts.has("feud"):
			var fb: Label = page.find_child("Body_feud_0", true, false)
			var a: String = Chronicle.short_name(s, str(facts["feud"][0]))
			var b: String = Chronicle.short_name(s, str(facts["feud"][1]))
			p.ok(fb != null and fb.text.to_lower().contains(a.to_lower()) and fb.text.to_lower().contains(b.to_lower()), "%s: Old scores names the war's quarrel (\"%s\")" % [name, fb.text if fb else ""])
		var best := ""
		var worst := ""
		var hi := Gazette.LUCK_SAID
		var lo := -Gazette.LUCK_SAID
		for seat in s.seats:
			var lk: Dictionary = s.luck_of(str(seat["id"]))
			if int(lk["n"]) > 0 and float(lk["swing"]) >= hi:
				hi = float(lk["swing"]) + 0.0001
				best = str(seat["id"])
			if int(lk["n"]) > 0 and float(lk["swing"]) <= lo:
				lo = float(lk["swing"]) - 0.0001
				worst = str(seat["id"])
		var fortune: String = _text_of(page.find_child("Middle", true, false)) + _text_of(page.find_child("Right", true, false))
		var luck_ok: bool = str(facts["lucky"]) == best and str(facts["unlucky"]) == worst and page.find_child("Head_fortune", true, false) != null
		if best != "":
			luck_ok = luck_ok and fortune.contains("The dice loved %s" % Chronicle._who({"s": s}, best))
		if worst != "":
			luck_ok = luck_ok and fortune.contains("They robbed %s" % Chronicle._who({"s": s}, worst))
		p.ok(luck_ok, "%s: Fortune's ledger names who the dice loved and who they robbed, as the war's ledger has them (%s / %s)" % [name, s.name_of(best) if best != "" else "nobody", s.name_of(worst) if worst != "" else "nobody"])
		var bill: String = _text_of(page.find_child("Right", true, false))
		var all_named := true
		for seat in s.seats:
			if int((s.stats as Dictionary).get(str(seat["id"]), {}).get("battles", 0)) > 0:
				all_named = all_named and bill.contains(str(seat["name"]) + ":")
		p.ok(all_named and page.find_child("Head_bill", true, false) != null, "%s: the butcher's bill counts every commander who fought" % name)
		if tag == "out":
			p.ok(bill.contains("Put out of the war in round"), "%s: the notices say who was put out, and where" % name)
		## nothing cut off: each column holds its words, every line of every label inside the paper
		var cut: Array = []
		for col_name in ["Lead", "Middle", "Right"]:
			var col: Control = page.find_child(col_name, true, false)
			if col == null or col.get_combined_minimum_size().y > col.size.y + 0.5:
				cut.append("%s needs %d of %d" % [col_name, int(col.get_combined_minimum_size().y) if col else 0, int(col.size.y) if col else 0])
		for l in page.find_children("*", "Label", true, false):
			if not paper2.get_global_rect().grow(1.0).encloses((l as Label).get_global_rect()):
				cut.append((l as Label).text.left(24))
		var fold: Button = page.find_child("Fold", true, false)
		p.ok(cut.is_empty() and fold != null and _inside(fold) and fold.get_global_rect().size.y * p.get_viewport().get_final_transform().get_scale().y >= 40.0,
			"%s: nothing printed is cut off, and the way out is a whole button (%s)" % [name, "all three columns hold their words" if cut.is_empty() else ", ".join(PackedStringArray(cut))])
		var chart: Control = page.find_child("CountChart", true, false)
		p.ok(chart != null and chart.is_visible_in_tree() and chart.size.y >= 100.0 and (chart.series as Array).size() == (s.seats as Array).size() and float(chart.turn_x) > 0.0 and int(chart.turn) == tr,
			"%s: the count round by round, a line a commander, with a rule on round %d, the turn (%d px tall)" % [name, tr, int(chart.size.y) if chart else 0])
		var quote: Label = page.find_child("Quote_0", true, false)
		p.ok((go.said as Array).is_empty() or (quote != null and quote.text.contains(str(go.said[0][1]))), "%s: what was said over the ending is quoted (%s)" % [name, quote.text if quote else "nothing was said"])
		var pic: Control = page.find_child("Portrait", true, false)
		p.ok(pic != null and pic.is_visible_in_tree() and pic.size.y >= 100.0, "%s: the winner's engraving heads the lead column" % name)
		await _snap("%s_%s_2_gazette" % [tag, sc[2]])
		## ---- the way out
		if sc == SCREENS[0]:
			var ev := InputEventKey.new()
			ev.keycode = KEY_ESCAPE
			ev.pressed = true
			Input.parse_input_event(ev)
			await p.frames(4)
			p.ok(go.gazette == null and go.find_child("Gazette", true, false) == null and go.find_child("Headline", true, false) != null, "%s: Esc folds the paper, and the ending is as it was" % name)
		else:
			var click := InputEventMouseButton.new()
			click.button_index = MOUSE_BUTTON_LEFT
			click.pressed = true
			click.position = Vector2(6, 6)
			click.global_position = Vector2(6, 6)
			Input.parse_input_event(click)
			await p.frames(4)
			p.ok(go.gazette == null, "%s: a click on the table beside the paper folds it too" % name)
		if go.gazette != null:
			go.gazette.close()
			await p.frames(2)
	s.queue_free()


func _turn_true(s: Node, facts: Dictionary) -> bool:
	## the scores' own account of the turn: for a lead taken, the winner trailed (or shared the lead) after the
	## round before it and led alone after it and every round since; a claim's round is the outcome's
	var w: String = str(s.winner)
	var tr: int = int(facts.get("turn_round", 0))
	match str(facts.get("turn_how", "")):
		"claim":
			return int((s.outcome()["detail"] as Dictionary).get("since", -1)) == tr
		"lead":
			var ok := true
			for h in s.history:
				var rn: int = int(h["round"])
				var led: bool = _leads(h["score"], w)
				if rn == tr - 1:
					ok = ok and not led
				elif rn >= tr:
					ok = ok and led
			return ok
		"never":
			for h in s.history:
				if int(h["round"]) >= 1 and not _leads(h["score"], w):
					return false
			return true
		"late":
			var last := 0
			for h in s.history:
				last = maxi(last, int(h["round"]))
			return tr == last
	return true


func _leads(sc: Dictionary, w: String) -> bool:
	for pid in sc.keys():
		if str(pid) != w and int(sc[pid]) >= int(sc.get(w, 0)):
			return false
	return true


func _whole(l: Label) -> bool:
	## a one-line label's words fit the width it was given
	var w: float = l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
	return l.get_line_count() > 1 or l.size.x >= w - 1.0


func _inside(c: Control) -> bool:
	var vis: Rect2 = p.get_viewport().get_visible_rect().grow(1.0)
	return vis.encloses(c.get_global_rect())


func _text_of(n: Node) -> String:
	var out := ""
	if n == null:
		return out
	if n is Label:
		out += (n as Label).text + "\n"
	for ch in n.get_children():
		out += _text_of(ch)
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
		if win.size != size:
			p.log("%s: the window is %s here (asked %s)" % [sc[2], str(win.size), str(size)])


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = p.get_viewport().get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR").path_join("v210g_" + name + ".png"))


func _rm(path: String) -> void:
	for f in [path, path + ".part"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
