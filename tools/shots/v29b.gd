## probe-secs: 2700 (every land's battle staged from every side: more than 15 minutes on a loaded 4-core box)
## v2.9.1: round 8's findings (a fresh-eyes player on v2.9), each as a fact, at 1440×900 and at Large text:
##   F1     Settings and Quit stand in the same place on every title (before and after the tutorial is won), and
##          Quit never stands where another button was
##   F11    the tutorial's first click shows "Loading" at once (a real click on its button)
##   F8     the order card stands off the land it targets; the advisor's plan opens with no land's card over it; the
##          plan's words and its ringed lands' notes stand off every land's name
##   marks  the seal's walk-in warning draws the neighbour's column as a door (faint, dashed, "up to N?"), never as an
##          order of his; the plan's ringed land says how many against how many, with a "?"
##   F11    a drag let go over the sea says so; the order card's slider follows a real drag to where it is let go
##   F2     on the field, the army under the left-hand portrait stands on the left, attacking and defending, each army
##          in its own commander's colour
##   F8     the brass plates stand clear of the dial and its chips; the Fortune captions stay on the screen
##   F9     after Fortune, the dice and plates leave the table, the fallen stand again, and "Decided." goes
##   F11    the bar names the fight the battlefield shows; the report's count says "so far" while battles wait on a
##          call; the ending's chart stands on whole gridlines and its first points on their scale
## and round 9's (a second-evening player on cd2284b; the kept war wars/20261210T051608-1796880634.json):
##   A      the kept war's round 4: the advisor's plan names Cairn ("It leaves Cairn with…"), the map rings it, and the
##          seal stops for it with his sheet on the table
##   B      its round 8: the plan says what of its traded set fits and what goes home; a set traded by hand whose men
##          can't all stand, the seal asks first
##   D      a "−1" stays over every die that lost a man until the dice are taken up; each plate names every term
##   E      a real click on the attack card's "If it turns" opens its list (and on its arrow)
##   G      every title button says what it opens; the sword plate says what it counts under a real pointer
##   (F, the ending's: probe v28j)
##   SHOT_DIR=/dir ./scripts/shot.sh v29b   (V29B_ONLY=titles|plan|kept|kept10|battle for one part)
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Combat := preload("res://engine/combat.gd")
const Style := preload("res://game/core/style.gd")
const SealWarning := preload("res://game/ui/seal_warning.gd")
const PlanDialog := preload("res://game/ui/plan_dialog.gd")
const TitleScreen := preload("res://game/ui/title_screen.gd")
const GameScreen := preload("res://game/ui/game_screen.gd")
const GameOver := preload("res://game/ui/game_over.gd")
const Cinema := preload("res://game/ui/cinema.gd")
const Counsel := preload("res://game/core/counsel.gd")
const OrderCard := preload("res://game/ui/order_card.gd")

## [text size, a name]
const SCALES := [[1.0, "1440"], [1.15, "1440 Large"]]

var p
var main: Control
var gs: Control
var s: Node
var vp: Viewport


func run(probe) -> void:
	p = probe
	vp = p.get_viewport()
	for k in ["music", "sfx", "ambience", "voices"]:
		Settings.data[k] = 0.0
	Settings.data["speed"] = "fast"
	Settings.data["tips"] = true
	Settings.data["open_doors"] = true
	Settings.data["battle_land"] = true
	Settings.data["dice_help_seen"] = 2
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().min_size = Vector2i(200, 200)
	var only: String = OS.get_environment("V29B_ONLY") ## (one part alone while it is worked on: titles, plan, battle)
	if only in ["", "titles"]:
		for sc in SCALES:
			await _scale(sc)
			await _titles(str(sc[1]))
		await _scale(SCALES[0])
		await _loading()
	if only in ["", "plan"]:
		for sc in SCALES:
			await _scale(sc)
			await _plan_war(str(sc[1]))
	if only in ["", "kept"]:
		await _scale(SCALES[0])
		await _kept_war()
	if only in ["", "kept10"]:
		for sc in SCALES:
			await _scale(sc)
			await _kept10(str(sc[1]))
	if only in ["", "battle"]:
		for sc in SCALES:
			await _scale(sc)
			await _battle_war(str(sc[1]))
	await _scale(SCALES[0])
	p.log("v29b probe done")


# ------------------------------------------------------------------ round 9: the kept war (wars/20261210T051608-…)

const KEPT := "res://wars/20261210T051608-1796880634.json"


func _kept_at(rounds_played: int) -> void:
	## the kept war replayed through its first rounds, opened as a Continue at the next round's orders
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(KEPT))
	d["sheets"] = (d["sheets"] as Array).slice(0, rounds_played)
	d["maneuvers"] = (d["maneuvers"] as Array).slice(0, rounds_played)
	d["hashes"] = (d["hashes"] as Array).slice(0, rounds_played)
	d["winner"] = ""
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	main.continue_game()
	await p.frames(10)
	s = main.session
	gs = main.current
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner) and not bool(gs.cinema.get("_active")), 900)
	if gs.recap.visible:
		gs.primary_action()
	await p.frames(20)



# ------------------------------------------------------------------ round 10: the kept war (wars/20261210T094427-…)

const KEPT10 := "res://wars/20261210T094427-1796896595.json"


func _kept10(at: String) -> void:
	## F1 (round 10, shots 087-088: at Reef, a landing from boats, YOU and his portrait stood over Oren's blue men and
	## his own red men with the 6 stood on the right under Oren's): the kept war's first round played again, its
	## sheets as he sealed them, every battle on its own ground; the army under each portrait is that commander's
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(KEPT10))
	var r1: Array = (d["sheets"] as Array)[0]
	d["sheets"] = []
	d["maneuvers"] = []
	d["hashes"] = []
	d["winner"] = ""
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	main.continue_game()
	await p.frames(10)
	s = main.session
	gs = main.current
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner) and not bool(gs.cinema.get("_active")), 900)
	p.ok(s.world.round == 1 and s.phase == Session.Phase.PLANNING, "F1 %s: the kept war of round 10 opens at round 1's orders (round %d)" % [at, s.world.round])
	for raw in r1:
		if str(raw.get("playerId", "")) == "red":
			Counsel.adopt(s, Types.Sheet.from_dict(raw))
	if s.plan_step != "orders":
		s.begin_orders()
	await p.frames(4)
	s.lock()
	var th: Control = gs.theater
	var lf: Control = th._land_field
	var seen := {}
	var rows: Array = [] ## [ok, words]
	var report_seen := false
	var guard := 0
	while guard < 9000 and not (s.phase == Session.Phase.PLANNING and s.world.round == 2):
		guard += 1
		if gs.cinema.visible and not gs.cinema._waiting:
			gs.cinema.advance()
		if s.phase == Session.Phase.RECAP and gs.recap.visible and not report_seen:
			report_seen = true
			await _report_lines(at)
		if guard % 30 == 0 and ((s.phase == Session.Phase.RECAP and gs.recap.visible) or (s.phase == Session.Phase.MANEUVER and s.is_human(s.planner))):
			gs.primary_action()
		var key: String = "%s@%s" % [str(th._beats[int(th._bi)].get("caption", "")), str(th._beats[int(th._bi)].get("upto", ""))] if th.visible and int(th._bi) >= 0 and int(th._bi) < th._beats.size() else ""
		if key != "" and lf != null and th.get("_on_land") and lf.prepared and not seen.has(key) and str(th._state) == "ready":
			seen[key] = true
			var dio: Node3D = lf.dio
			await p.secs((dio.arrival() if dio != null and is_instance_valid(dio) else 0.0) + 0.4)
			var n_arm: int = dio.armies.size() if dio != null and is_instance_valid(dio) else 0
			if n_arm >= 2:
				## the theater's portraits: the left one's commander, the right one's
				var lpid: String = str(th.get("_a_pid"))
				var rpid: String = str(th.get("_b_pid"))
				var lx := INF
				var rx := -INF
				var at_l := -1
				var at_r := -1
				for i in n_arm:
					var x: float = lf.screen_of(i).x
					if str(dio.armies[i]["pid"]) == lpid and x < lx:
						lx = x
						at_l = i
					if str(dio.armies[i]["pid"]) == rpid and x > rx:
						rx = x
						at_r = i
				var cap: String = str(th._beats[int(th._bi)].get("caption", ""))
				rows.append([at_l >= 0 and at_r >= 0 and lx < rx, "%s: %s's army (left portrait) at x %.0f, %s's (right) at x %.0f" % [cap, s.name_of(lpid), lx, s.name_of(rpid), rx]])
				await _snap("f1_kept10_%d" % rows.size())
				if rows.size() == 1 and at == "1440":
					_every_ground(lf)
			if str(th._state) == "ready":
				th.press()
		elif th.visible and str(th._state) in ["ready", "call", "done"]:
			th.press()
		await p.frames(1)
	var bad: Array = rows.filter(func(r): return not bool(r[0]))
	p.ok(rows.size() >= 3 and bad.is_empty(), "F1 %s: every battle of the kept war's round 1 (%d: %s) stands each army under its own commander's portrait%s" % [at, rows.size(),
		"; ".join(PackedStringArray(rows.map(func(r): return str(r[1])))), "" if bad.is_empty() else " (wrong: %d)" % bad.size()])



func _report_lines(at: String) -> void:
	## F2 (round 10, shots 092-093: "…and 15 more", and the wheel did nothing): every line of the round's report can be
	## reached, the report stands inside the screen, and the wheel over the list brings the last line into view
	await p.secs(0.6)
	var rc: Control = gs.recap
	var want: int = rc.lines_of_round().size()
	var sc: ScrollContainer = rc.find_child("LinesScroll", true, false)
	var list: Control = rc.find_child("Lines", true, false)
	var panel: Control = rc.get("_panel")
	var vis: Rect2 = vp.get_visible_rect()
	var inside: bool = panel != null and vis.grow(1.0).encloses(panel.get_global_rect())
	var n: int = list.get_child_count() if list != null else 0
	await _snap("f2_report_%s" % at.replace(" ", "_"))
	var reach := false
	var said := ""
	if sc != null and list != null and n > 0:
		var more: Label = rc.find_child("MoreBelow", true, false)
		said = more.text if more != null and more.visible else ""
		var last: Control = list.get_child(n - 1)
		var c: Vector2 = sc.get_global_rect().get_center()
		for k in 40:
			if sc.get_global_rect().grow(1.0).encloses(last.get_global_rect()):
				break
			for pressed in [true, false]:
				var e := InputEventMouseButton.new()
				e.button_index = MOUSE_BUTTON_WHEEL_DOWN
				e.pressed = pressed
				e.position = vp.get_final_transform() * c
				e.global_position = e.position
				Input.parse_input_event(e)
			await p.frames(2)
		reach = sc.get_global_rect().grow(1.0).encloses(last.get_global_rect())
		await _snap("f2_report_end_%s" % at.replace(" ", "_"))
	p.ok(want > 11 and n >= want and inside and reach,
		"F2 %s: the round's report holds all %d lines (%d in its list; the old cut was 11), stands inside the screen (%s), and the wheel brings the last into view (%s; \"%s\")" % [at, want, n, inside, reach, said])
	## round 11 (shot 072: round 2's list 3 lines tall, "13 more lines below"): the panel shows every round's report,
	## and the next report's list is as tall as the first's
	var h1: float = sc.size.y if sc != null else 0.0
	rc.show_round()
	await p.frames(4)
	var sc2: ScrollContainer = rc.find_child("LinesScroll", true, false)
	var h2: float = sc2.size.y if sc2 != null else 0.0
	var p2: Control = rc.get("_panel")
	p.ok(h1 > 200.0 and absf(h2 - h1) < 2.0 and p2 != null and vis.grow(1.0).encloses(p2.get_global_rect()),
		"F2 %s: the report shown again on the same panel keeps its list as tall (%.0f px, then %.0f), inside the screen" % [at, h1, h2])

func _every_ground(lf: Control) -> void:
	## F1, every ground a battle can be fought on: each land of the map, attacked from each land or sea lane beside it,
	## and from its first two neighbours at once; the camera the battle would get (land_field.gd `_battle_rig`), and
	## where the first army (the left-hand portrait's) and the defender (the right-hand one's) stand in it
	var saved: Dictionary = (lf.wv.rig as Dictionary).duplicate()
	var bad: Array = []
	var n := 0
	for land in s.map.territories.keys():
		var ns: Array = MapLib.neighbors(s.map, str(land))
		var evs: Array = []
		for nb in ns:
			evs.append({"kind": Types.EVENT_INVASION, "from": str(nb)})
		if ns.size() >= 2:
			evs.append({"kind": Types.EVENT_MELEE, "fronts": [{"from": str(ns[0]), "size": 4}, {"from": str(ns[1]), "size": 4}], "defenderSize": 3})
		for e in evs:
			var spots: Array = lf.spots_for(str(land), e, {})
			var la: Vector2 = lf.get("_left_at")
			var ra: Vector2 = lf.get("_right_at")
			if la == Vector2.INF or ra == Vector2.INF:
				continue
			var rig: Dictionary = lf._battle_rig(str(land), spots, [])
			lf.wv.rig = rig
			lf.wv.apply_rig()
			var lx: float = lf.wv.cam.unproject_position(Vector3(la.x, lf._terrain.height_at(la), la.y)).x
			var rx: float = lf.wv.cam.unproject_position(Vector3(ra.x, lf._terrain.height_at(ra), ra.y)).x
			n += 1
			if lx >= rx:
				bad.append("%s from %s" % [s.hex_name(str(land)), s.hex_name(str(e.get("from", (e.get("fronts", [{}]) as Array)[0].get("from", ""))))])
	lf.wv.rig = saved
	lf.wv.apply_rig()
	p.ok(n >= 60 and bad.is_empty(), "F1 every ground: %d battles staged (every land from every neighbour, and from two at once), the first army on the left of the screen in each (%s)" % [n, "all" if bad.is_empty() else "wrong: " + ", ".join(PackedStringArray(bad))])

func _kept_war() -> void:
	## A: round 4's plan, which emptied Cairn: the card says so, the map rings it, the seal stops for it
	await _kept_at(3)
	p.ok(s.world.round == 4 and s.phase == Session.Phase.PLANNING, "A: the kept war opens at round 4's orders (round %d)" % s.world.round)
	gs.select("")
	gs.open_plan()
	await p.frames(14)
	var d: Control = _plan_dialog()
	var words := ""
	if d != null:
		for l in d.find_children("*", "Label", true, false):
			words += (l as Label).text + "\n"
		for l in d.find_children("*", "RichTextLabel", true, false):
			words += (l as RichTextLabel).get_parsed_text() + "\n"
	var said: String = ""
	for ln in words.split("\n"):
		if ln.begins_with("It leaves Cairn"):
			said = ln
	p.ok(d != null and said.contains("Quill") and said.contains("could bring up to"), "A: the plan's card names the land it leaves: \"%s\"" % said)
	p.ok(gs.board.drawn_open.has("cairn"), "A: ...and the map rings Cairn while the plan is up (%s)" % str(gs.board.drawn_open.keys()))
	await _snap("kept_r4_plan")
	var take: Button = _button(d, "Use this plan") if d != null else null
	if take == null and d != null:
		take = _button(d, "Use")
	if take != null:
		take.pressed.emit()
		await p.frames(10)
	p.ok(not s.sheet().packets.is_empty(), "A: the advisor's plan taken onto the sheet (%d orders)" % s.sheet().packets.size())
	## the seal: the walk-in stop speaks for the advisor's sheet too
	gs._seal()
	await p.frames(12)
	var stop_words := ""
	var stop_up := false
	for l in gs.find_children("*", "Label", true, false):
		var lt: String = (l as Label).text
		if (l as Label).is_visible_in_tree():
			if lt.to_lower().contains("is the walk-in"):
				stop_up = true
				stop_words = lt + " / " + stop_words
			elif lt.contains("Cairn") and (lt.begins_with("Left open") or lt.contains("Your orders leave")):
				stop_words += lt
	## (v2.11, round one: "he warned at the seal against his own plan". A land the plan's card has named as open, "a risk I
	## would take", isn't asked about again; one the player opens himself still is, v28f and v2.7's own probes)
	p.ok(not (stop_up and stop_words.contains("Cairn")), "A: sealing the advisor's plan does not ask again about the land its card named (\"%s\")" % stop_words.replace("\n", " "))
	await _snap("kept_r4_seal")
	s.clear_save()
	## B: the last round's set, 9 of 24 would go home
	await _kept_at(7)
	p.ok(s.world.round == 8 and s.is_last_round(), "B: the kept war opens at its last round's orders (round %d)" % s.world.round)
	gs.open_plan()
	await p.frames(14)
	var d8: Control = _plan_dialog()
	var w8 := ""
	if d8 != null:
		for l in d8.find_children("*", "Label", true, false):
			w8 += (l as Label).text + "\n"
		for l in d8.find_children("*", "RichTextLabel", true, false):
			w8 += (l as RichTextLabel).get_parsed_text() + "\n"
	p.ok(w8.contains("would go home") and w8.contains("fit on our lands"), "B: the last round's plan says what of its set fits and what goes home (\"%s\")" % Array(w8.split("\n")).filter(func(x): return str(x).contains("card set")).reduce(func(a, x): return a + str(x), ""))
	await _snap("kept_r8_plan")
	var keep: Button = _button(d8, "Keep my own") if d8 != null else null
	if keep != null:
		keep.pressed.emit()
		await p.frames(8)
	## the player trades by hand: the seal asks
	while not s.sheet().packets.is_empty():
		s.remove_packet(0)
	if s.sheet().cash_set.is_empty():
		s.toggle_cash()
	s.auto_deploy()
	await p.frames(4)
	var home: int = s.no_room()
	gs._seal()
	await p.frames(12)
	var ask: Control = gs.find_child("SealRecruits", true, false)
	var ask_words := ""
	if ask != null:
		for l in ask.find_children("*", "Label", true, false):
			ask_words += (l as Label).text + " "
	p.ok(home > 0 and s.phase == Session.Phase.PLANNING and ask_words.contains("%d" % home) and _button(ask if ask else gs, "Keep the cards") != null,
		"B: a set traded whose men can't all stand: the seal asks first (%d would go home: \"%s\")" % [home, ask_words.strip_edges().left(140)])
	await _snap("kept_r8_seal")
	s.clear_save()


# ------------------------------------------------------------------ F1: the titles

func _title(done: int) -> Control:
	var t: Control = TitleScreen.new()
	t.main = main
	t.fade_in = false
	t.tutorial_done = done
	main.add_child(t)
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return t


func _buttons(t: Control) -> Array:
	var out: Array = []
	for c in t.find_children("*", "BaseButton", true, false):
		if (c as Control).is_visible_in_tree():
			out.append(c)
	return out


func _titles(at: String) -> void:
	var a: Control = _title(0)
	await p.frames(8)
	var ra: Array = [a.settings_button.get_global_rect(), a.quit_button.get_global_rect()]
	var others_a: Array = _buttons(a).filter(func(b): return b != a.settings_button and b != a.quit_button).map(func(b): return (b as Control).get_global_rect())
	## G (round 9: "hovering the title buttons showed nothing"): every door says what it opens
	var bare: Array = _buttons(a).filter(func(x): return (x as Control).tooltip_text.strip_edges() == "").map(func(x): return (x as Button).text)
	p.ok(bare.is_empty() and _buttons(a).size() >= 4, "G %s: every button on the title says on hover what it opens (%d buttons; without words: %s)" % [at, _buttons(a).size(), str(bare)])
	await _snap("title_first_%s" % at.replace(" ", "_"))
	a.queue_free()
	await p.frames(3)
	var b: Control = _title(1)
	await p.frames(8)
	var rb: Array = [b.settings_button.get_global_rect(), b.quit_button.get_global_rect()]
	var others_b: Array = _buttons(b).filter(func(x): return x != b.settings_button and x != b.quit_button).map(func(x): return (x as Control).get_global_rect())
	await _snap("title_after_%s" % at.replace(" ", "_"))
	b.queue_free()
	await p.frames(3)
	var view := Rect2(Vector2.ZERO, vp.get_visible_rect().size)
	p.ok(ra[0].is_equal_approx(rb[0]) and ra[1].is_equal_approx(rb[1]) and view.encloses(ra[0]) and view.encloses(ra[1]),
		"F1 %s: Settings and Quit stand in the same place before and after the tutorial is won (Settings %s, Quit %s)" % [at, str(ra[0]), str(ra[1])])
	var hit := 0
	for r in others_a + others_b:
		for q in ra + rb:
			if (r as Rect2).intersects(q):
				hit += 1
	p.ok(hit == 0 and others_a.size() >= 2 and others_b.size() >= 2,
		"F1 %s: no other button on either title stands where Settings or Quit stands (%d and %d other buttons, %d overlaps)" % [at, others_a.size(), others_b.size(), hit])


# ------------------------------------------------------------------ F11: the tutorial's first click

func _loading() -> void:
	main.show_title()
	await p.frames(30)
	var t: Control = main.current
	var btn: Button = null
	for c in _buttons(t):
		if c is Button and (c as Button).text.contains("Tutorial"):
			btn = c
	p.ok(btn != null, "F11: the title has its Tutorial button (\"%s\")" % (btn.text if btn != null else ""))
	if btn == null:
		return
	await _click_at(btn.get_global_rect().get_center())
	var go: Button = _button(main, "Start the tutorial") ## (a probe's war is saved: the title asks first, v2.5)
	if go != null:
		await _click_at(go.get_global_rect().get_center())
	## (sampled frame by frame: with the map already in memory the war can be up, and the title gone, within three)
	var said := ""
	for k in 40:
		if not is_instance_valid(t) or main.current != t or said != "":
			break
		var ld: Variant = t.get("loading")
		if ld is Control and is_instance_valid(ld) and (ld as Control).is_visible_in_tree():
			var word: Label = (ld as Control).find_child("Word", false, false)
			said = word.text if word != null else ""
		await p.frames(1)
	p.ok(said.begins_with("Loading"),
		"F11: a frame after the click on Tutorial, the title says \"%s\" (round 8: \"seemed to do nothing for ~14 s\")" % (said if said != "" else "nothing"))
	await _snap("tutorial_loading")
	await _until(func(): return (not is_instance_valid(t) or main.current != t) and main.session != null, 1200)
	p.ok((not is_instance_valid(t) or main.current != t) and main.session != null, "F11: ...and the tutorial's war comes up")
	await p.frames(20)


# ------------------------------------------------------------------ the plan and the order card (known24, three seats)

func _plan_war(at: String) -> void:
	main.start_game({"map": "res://maps/known24.json", "seed": 4242, "length": "standard", "timer": 0, "deal": "random", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"},
		{"id": "green", "name": "Governor Quill", "kind": "ai", "ai": "quill", "portrait": "quill"}]})
	await p.frames(10)
	s = main.session
	gs = main.current
	await _until(func(): return gs._seating_now() or s.phase == Session.Phase.PLANNING or s.phase == Session.Phase.OPENING, 300)
	if gs._seating_now():
		await _key(KEY_ESCAPE)
	await _until(func(): return s.phase == Session.Phase.OPENING and s.is_human(s.planner) and not gs._seating_now(), 600)
	await p.frames(10)
	s.auto_deploy()
	s.lock()
	await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")), 900)
	gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 900)
	await p.frames(20)
	if s.plan_step != "orders":
		s.begin_orders()
	gs.select("")
	await p.frames(6)
	await _order_cards(at)
	await _sword_tip(at)
	await _plan(at)
	await _seal_doors(at)
	await _sea(at)
	await _double_seal(at)


func _sword_tip(at: String) -> void:
	## G (round 9: hovering the marks by Shoal and The Strait showed nothing): the sword plate beside a land in danger
	## says what it counts, under a real pointer
	var b: Control = gs.board
	var pair: Array = []
	for t in MapLib.player_territory_ids(s.world, "red"):
		for n in MapLib.neighbors(s.map, t):
			if s.world.get_territory(n).owner == "blue":
				pair = [t, n]
				break
		if not pair.is_empty():
			break
	if pair.is_empty():
		p.ok(false, "G %s: a land of ours beside one of his, for the sword plate" % at)
		return
	gs.select("")
	gs.order_card.visible = false
	await _motion(Vector2(4, 4), false)
	var tt: Types.TerritoryState = s.world.get_territory(pair[0])
	var nt: Types.TerritoryState = s.world.get_territory(pair[1])
	var was: Array = [tt.armies, tt.garrison, nt.armies]
	tt.armies = 2
	tt.garrison = 0
	nt.armies = 30
	## (in the orders the plates stand on the lands the sheet marches out of: board_marks.gd)
	s.set_attack(pair[0], pair[1], 1)
	gs.select("")
	gs.order_card.visible = false
	gs._refresh()
	await p.frames(8)
	var box: Variant = b.drawn_threat_boxes.get(pair[0])
	var said := ""
	p.log("G %s: %s's sword plate drawn: %s; cards up: land %s, order %s" % [at, pair[0], str(box), gs.land_card.visible, gs.order_card.visible])
	if box is Rect2:
		await _motion(b.get_global_transform() * (box as Rect2).get_center(), false)
		await p.frames(6)
		said = gs._hover_label.text if gs._hover_tip.visible else ""
		await _snap("sword_tip_%s" % at.replace(" ", "_"))
	p.ok(box is Rect2 and said.begins_with("The sword plate: up to") and said.contains(s.hex_name(pair[0])),
		"G %s: the pointer on %s's sword plate shows what it counts (\"%s\")" % [at, s.hex_name(pair[0]), said.get_slice("(", 0)])
	await _motion(Vector2(4, 4), false)
	var pi: int = s.packet_index(pair[0], pair[1])
	if pi >= 0:
		s.remove_packet(pi)
	tt.armies = int(was[0])
	tt.garrison = int(was[1])
	nt.armies = int(was[2])
	gs._refresh()
	await p.frames(4)


func _order_cards(at: String) -> void:
	## F8: every attack card stands off its target's token and name
	var b: Control = gs.board
	var tried := 0
	var over: Array = []
	var reserve_checked := false
	for t in MapLib.player_territory_ids(s.world, "red"):
		if tried >= 6:
			break
		if s.max_send(t) < 1:
			continue
		for n in MapLib.neighbors(s.map, t):
			if s.world.get_territory(n).owner == "red":
				continue
			gs.order_attack(t, n)
			await p.frames(5)
			if gs.order_card.visible:
				tried += 1
				var r: float = b.token_radius()
				var target := Rect2(b.anchor(n) - Vector2(r * 1.3, r * 1.2), Vector2(r * 2.6, r * 2.6))
				var card := Rect2(b.get_global_transform().affine_inverse() * gs.order_card.get_global_rect().position, gs.order_card.get_global_rect().size / b.get_global_transform().get_scale())
				if card.intersects(target):
					over.append("%s>%s" % [s.hex_name(t), s.hex_name(n)])
				if tried == 1:
					await _snap("order_card_%s" % at.replace(" ", "_"))
				if not reserve_checked and s.packet_index(t, n) >= 0 and s.max_send(t) + s.sheet().packets[s.packet_index(t, n)].strength >= 2 and s.map.battle == Combat.MODE_VOLLEYS and int(s.expected_defense(n)["now"]) > 0:
					## (the card opens with every man who can march sent, so none are left as reserves: send one, and the
					## rest stay home to be called)
					s.set_packet_strength(s.packet_index(t, n), 1)
					await p.frames(4)
				if not reserve_checked and s.reserves_at(t) > 0 and s.map.battle == Combat.MODE_VOLLEYS and int(s.expected_defense(n)["now"]) > 0:
					## round 11 (shot 091: "With the 5 reserves thrown in: likely, 93%" after "Fall back if it turns"): the
					## card says what the reserves would do only under an order whose officers call them
					reserve_checked = true
					var said_under := {}
					var card_in := true
					for st in [Combat.STANCE_JUDGMENT, Combat.STANCE_CAREFUL, Combat.STANCE_HOLD]:
						s.set_stance(s.packet_index(t, n), st)
						await p.frames(4)
						## round 11 (F5), the director's window at 77cf563: what the card says at rest, More folded, as a
						## player sees it without pressing anything
						if OrderCard.more_open:
							await _press_more()
						said_under[st + "_rest"] = _has_label_with(gs.order_card, "your officers may call up") and _has_label_with(gs.order_card, "beyond the slider")
						if st == Combat.STANCE_JUDGMENT:
							await _snap("reserves_rest_%s" % at.replace(" ", "_"))
						var screen := Rect2(Vector2.ZERO, gs.get_viewport_rect().size)
						card_in = card_in and screen.encloses(gs.order_card.get_global_rect())
						p.log("reserves %s %s at rest: card %s in screen %s" % [at, st, str(gs.order_card.get_global_rect()), str(screen)])
						## ...and under More, once pressed
						await _press_more()
						said_under[st] = _has_label_with(gs.order_card, "thrown in:")
						said_under[st + "_first"] = _has_label_with(gs.order_card, "the order every new column starts with")
						if st == Combat.STANCE_JUDGMENT:
							await _snap("reserves_more_%s" % at.replace(" ", "_"))
						await _press_more()
					p.ok(bool(said_under[Combat.STANCE_JUDGMENT + "_rest"]) and not bool(said_under[Combat.STANCE_HOLD + "_rest"]) and not bool(said_under[Combat.STANCE_CAREFUL + "_rest"]) and card_in,
						"reserves %s: at rest, More folded, under Officer's judgment the card says your officers may call up the %d still at home beyond the slider; under To the last man and Fall back it doesn't; the card inside the screen (%s)" % [at, s.reserves_at(t), card_in])
					## (picking an order makes it the one new columns start with, Session.set_stance: so the card names each
					## order so as it is picked; the fact reads the first, before any pick of the probe's has moved it)
					p.ok(bool(said_under[Combat.STANCE_JUDGMENT + "_first"]),
						"reserves %s: under More, Officer's judgment is named as the order every new column starts with" % at)
					s.set_stance(s.packet_index(t, n), Combat.STANCE_JUDGMENT) ## (and new columns start with it again)
					p.ok(bool(said_under[Combat.STANCE_JUDGMENT]) and not bool(said_under[Combat.STANCE_CAREFUL]) and not bool(said_under[Combat.STANCE_HOLD]),
						"reserves %s: under More, the card says what %d reserves would do under Officer's judgment (%s), not under Fall back (%s) or To the last man (%s)" % [at, s.reserves_at(t), said_under[Combat.STANCE_JUDGMENT], said_under[Combat.STANCE_CAREFUL], said_under[Combat.STANCE_HOLD]])
			var i: int = s.packet_index(t, n)
			if i >= 0:
				s.remove_packet(i)
			gs.select("")
			await p.frames(3)
			break
	if not reserve_checked:
		p.ok(false, "reserves %s: no attack card from a land with reserves to read" % at)
	p.ok(tried >= 4 and over.is_empty(), "F8 %s: %d attack cards opened, none over the land it targets (%s)" % [at, tried, ", ".join(PackedStringArray(over)) if not over.is_empty() else "none over"])


func _press_more() -> void:
	## the card's More ▾ / Less ▴, pressed as a player presses it
	for c in gs.order_card.find_children("More", "BaseButton", true, false):
		if (c as Control).is_visible_in_tree():
			(c as BaseButton).pressed.emit()
			break
	await p.frames(4)


func _has_label_with(root: Node, words: String) -> bool:
	for l in root.find_children("*", "Label", true, false):
		if (l as Label).is_visible_in_tree() and (l as Label).text.contains(words):
			return true
	return false


func _plan_dialog() -> Control:
	for c in gs.get_children():
		if c is PlanDialog and not c.is_queued_for_deletion():
			return c
	return null


func _plan(at: String) -> void:
	## F8: a land's card open when the plan is asked for goes before it
	var mine: Array = MapLib.player_territory_ids(s.world, "red")
	gs.select(str(mine[0]))
	await p.frames(5)
	var card_up: bool = gs.land_card.visible
	gs.open_plan()
	await p.frames(12)
	var d: Control = _plan_dialog()
	p.ok(d != null and card_up and not gs.land_card.visible and not gs.order_card.visible,
		"F8 %s: %s's card was up; the advisor's plan opens with no land's card or order's card over it" % [at, s.hex_name(str(mine[0]))])
	if d == null:
		return
	await p.frames(6)
	var b: Control = gs.board
	var names: Array = b.token_boxes(true, false)
	var over: Array = []
	var n_notes := 0
	for to in b.drawn_plan.keys():
		n_notes += 1
		for nr in names:
			if (b.drawn_plan[to]["rect"] as Rect2).intersects(nr):
				over.append(str(b.drawn_plan[to]["text"]))
				break
	for land in b.drawn_open.keys():
		n_notes += 1
		for nr in names:
			if (b.drawn_open[land]["rect"] as Rect2).intersects(nr):
				over.append(str(b.drawn_open[land]["text"]))
				break
	p.ok(n_notes >= 1 and over.is_empty(), "F8 %s: the plan's %d notes on the map stand off every land's name (%s)" % [at, n_notes, "; ".join(PackedStringArray(over)) if not over.is_empty() else "none over"])
	## G (round 9: "the plan's mark and a round 17 badge sat on Vale's token"): the plan's notes and every arrow's count
	## stand off every land's token, by the one rule (names and tokens first)
	var toks: Array = b.token_boxes(false, true)
	var on_tok: Array = []
	var marks_seen := 0
	for to in b.drawn_plan.keys():
		marks_seen += 1
		for tr in toks:
			if (b.drawn_plan[to]["rect"] as Rect2).intersects(tr):
				on_tok.append(str(b.drawn_plan[to]["text"]))
				break
	for land in b.drawn_open.keys():
		marks_seen += 1
		for tr in toks:
			if (b.drawn_open[land]["rect"] as Rect2).intersects(tr):
				on_tok.append(str(b.drawn_open[land]["text"]))
				break
	for bd in b.drawn_badges:
		marks_seen += 1
		for tr in toks:
			if (bd as Rect2).intersects(tr):
				on_tok.append("a count at %s" % str((bd as Rect2).get_center().round()))
				break
	p.ok(marks_seen >= 2 and on_tok.is_empty(), "G %s: the plan's notes, its ringed lands' notes and the arrows' counts (%d) stand off every land's token (%s)" % [at, marks_seen, "; ".join(PackedStringArray(on_tok)) if not on_tok.is_empty() else "none on one"])
	var promise := true
	for to in b.drawn_plan.keys():
		var tx: String = str(b.drawn_plan[to]["text"])
		promise = promise and not tx.contains("LIKELY") and not tx.contains("SURE") and not tx.contains("TOSS")
	var open_ok := true
	for land in b.drawn_open.keys():
		var tx: String = str(b.drawn_open[land]["text"])
		open_ok = open_ok and tx.contains(" keeps ") and tx.contains("could bring up to") and tx.ends_with("?")
	p.ok(promise and open_ok, "marks %s: the plan's notes give a chance, never a word that reads as a promise, and each ringed land how many against how many, as a question (%s)" % [at,
		"; ".join(PackedStringArray(b.drawn_plan.values().map(func(x): return str(x["text"])) + b.drawn_open.values().map(func(x): return str(x["text"]))))])
	p.log("%s: %d ringed land(s) drawn in the plan" % [at, b.drawn_open.size()])
	await _snap("plan_%s" % at.replace(" ", "_"))
	var keep: Button = _button(d, "Keep my own")
	if keep != null:
		keep.pressed.emit()
	else:
		d.queue_free()
	await p.frames(8)


func _seal_doors(at: String) -> void:
	## marks: the walk-in warning draws the column that could come as a door, never as his order
	while not s.sheet().packets.is_empty():
		s.remove_packet(0)
	var land := ""
	var foe := ""
	for t in MapLib.player_territory_ids(s.world, "red"):
		for n in MapLib.neighbors(s.map, t):
			var o: String = s.world.get_territory(n).owner
			if o != "red" and o != Types.UNOCCUPIED and o != "neutral":
				land = t
				foe = n
				break
		if land != "":
			break
	p.ok(land != "", "marks %s: a land of ours beside a rival's (%s)" % [at, land])
	if land == "":
		return
	var ts: Types.TerritoryState = s.world.get_territory(land)
	ts.armies = 12
	ts.garrison = 0
	s.world.get_territory(foe).armies = 9
	s.changed.emit()
	await p.frames(3)
	s.set_attack(land, foe, s.max_send(land))
	gs.select("")
	gs._refresh()
	await p.frames(4)
	var stopped: bool = SealWarning.stop(gs)
	await p.frames(10)
	var b: Control = gs.board
	var preview := 0
	for o in b.orders:
		if bool((o as Dictionary).get("preview", false)) or str((o as Dictionary).get("owner", "red")) != "red":
			preview += 1
	var dr: Dictionary = b.drawn_doors.get(land, {})
	p.ok(stopped and preview == 0 and not dr.is_empty() and float(dr["alpha"]) <= 0.4 and str(dr["text"]).begins_with("up to ") and str(dr["text"]).ends_with("?"),
		"marks %s: the seal stops on %s; the rival's column that could come is a faint door \"%s\" (alpha %.2f), and no order of his is drawn (%d)" % [at, s.hex_name(land), str(dr.get("text", "")), float(dr.get("alpha", 1.0)), preview])
	## F8 (round 10, shot 144): the rising "WALK-IN?" stands clear of the land's token and the crest over it from the
	## moment it appears (measured where it starts, before it rises; the crest stands about half a radius above the disc)
	var wk: Array = b.drawn_fx.filter(func(x): return str(x[0]) == "WALK-IN?")
	var clear_of: bool = not wk.is_empty()
	for x in wk:
		var rr: Rect2 = x[1]
		rr.position.y += float(x[3])
		var cc: Vector2 = x[2]
		var near: Vector2 = Vector2(clampf(cc.x, rr.position.x, rr.end.x), clampf(cc.y, rr.position.y, rr.end.y))
		if near.distance_to(cc) < b.token_radius() * 1.5:
			clear_of = false
	p.ok(clear_of, "marks %s: the seal's WALK-IN? rises clear of %s's token (%s, radius %.0f)" % [at, s.hex_name(land), str(wk.map(func(x): return [x[1], x[2]])), b.token_radius()])
	await _snap("seal_door_%s" % at.replace(" ", "_"))
	var back: Button = _button(gs, "Go back")
	var went_back: bool = back != null ## (read before it is pressed: the card frees it, and a freed button reads as null)
	if back != null:
		back.pressed.emit()
	await p.frames(8)
	## F6 (round 10): the second SEAL, the sheet unchanged, goes through and says it was warned
	var last_was: Variant = gs.log_lines[-1] if not gs.log_lines.is_empty() else null ## (the log keeps 40: its size stops growing)
	var again: bool = SealWarning.stop(gs)
	var said_seen: bool = not gs.log_lines.is_empty() and not is_same(gs.log_lines[-1], last_was) and str(gs.log_lines[-1][0]).begins_with("Sealed as warned: %s" % s.hex_name(land))
	p.ok(went_back and not again and said_seen,
		"marks %s: after Go back the second seal goes through and says so (\"%s\"; Go back found %s, stopped again %s, said as new %s)" % [at, str(gs.log_lines[-1][0]) if not gs.log_lines.is_empty() else "", went_back, again, said_seen])
	## round 11 (F9, shot 071): a word risen over the land at the seal rose into the report's first frame and read as a
	## result ("STALEMATE?"); the log says it, and nothing rises from the seal
	var risen: Array = gs.board.fx.filter(func(f): return str(f.get("text", "")).to_upper().contains("WARNED"))
	p.ok(said_seen and risen.is_empty(), "marks %s: sealed as warned is said on the log, and no word rises over the land into the report (%s)" % [at, str(risen.map(func(f): return f["text"]))])
	while not s.sheet().packets.is_empty():
		s.remove_packet(0)
	gs._refresh()
	await p.frames(3)



func _double_seal(at: String) -> void:
	## round 8's last finding, the director's ruling of round 9 (5): "the dial said ORDERS and then SEAL in the same
	## spot": a double click on it must not seal a round the player has not looked at. Two real clicks on the dial
	## inside the guard, then one after it
	var sh: Types.Sheet = s.sheet()
	sh.packets.clear() ## (holding everything: no walk-in, so the seal has no stop of its own to show)
	sh.regroup = null
	s.back_to_reinforce()
	if s.placeable_left() > 0:
		s.auto_deploy()
	await p.frames(6)
	var dial: Control = gs.bar.get("_dial")
	var c: Vector2 = dial.get_global_rect().get_center()
	var was: String = str(dial.get("label"))
	## (the two clicks sent at once, as a hand's double click reaches a slow machine in one frame: the probe's own
	## click helper waits frames between, which on a loaded box is longer than a double click)
	var t0 := Time.get_ticks_msec()
	var pos: Vector2 = vp.get_final_transform() * c
	for i in 4:
		var pressed: bool = i % 2 == 0
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.double_click = i == 2 ## (the second press is the double click, as the OS reports it)
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
		e.position = pos
		e.global_position = pos
		Input.parse_input_event(e)
	var gap := Time.get_ticks_msec() - t0
	await p.frames(4)
	var guard: int = int(dial.get("SEAL_GUARD_MS")) if dial.get("SEAL_GUARD_MS") != null else 600
	p.ok(was == "ORDERS" and gap < guard and s.phase == Session.Phase.PLANNING and s.plan_step == "orders" and str(dial.get("label")) == "SEAL",
		"seal %s: a double click on the dial (ORDERS, then SEAL in the same spot, %d ms apart) shows the orders and seals nothing (phase %s, step %s)" % [at, gap, Session.Phase.keys()[s.phase], s.plan_step])
	await p.secs(float(guard) / 1000.0 + 0.3)
	await _click_at(c)
	await _until(func(): return s.phase != Session.Phase.PLANNING, 120)
	p.ok(s.phase != Session.Phase.PLANNING, "seal %s: one click on SEAL once the orders have been on the screen seals them (phase %s)" % [at, Session.Phase.keys()[s.phase]])
	await _until(func(): return s.phase == Session.Phase.CINEMA or s.phase == Session.Phase.RECAP or s.phase == Session.Phase.PLANNING, 900)
	if s.phase == Session.Phase.CINEMA:
		gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.RECAP or s.phase == Session.Phase.PLANNING, 900)
	await p.frames(10)

func _sea(at: String) -> void:
	## F11: an order dragged from a coastal land and let go over the sea (real mouse events through the viewport)
	var b: Control = gs.board
	var bx: Transform2D = b.get_global_transform()
	var from := ""
	var sea := Vector2.INF
	var best := INF
	for t in MapLib.player_territory_ids(s.world, "red"):
		if s.max_send(t) < 1:
			continue
		var a: Vector2 = b.anchor(t)
		if b.land_at(a) != t:
			continue
		for k in 24:
			for rr in [60.0, 90.0, 130.0]:
				var q: Vector2 = a + Vector2.from_angle(TAU * k / 24.0) * rr
				var g: Vector2 = bx * q
				if g.y < GameScreen.TOP + 30 or g.y > gs.size.y - GameScreen.BAR - 30 or g.x < 40 or g.x > gs.size.x - 40:
					continue
				if b.land_at(q) == "" and rr < best:
					best = rr
					from = t
					sea = q
	p.ok(from != "", "F11 %s: a land of ours on the coast (%s)" % [at, from])
	if from == "":
		return
	var a2: Vector2 = bx * b.anchor(from)
	var to2: Vector2 = bx * sea
	await _mouse(a2, true)
	for k in range(1, 7):
		await _motion(a2.lerp(to2, k / 6.0))
	await _mouse(to2, false)
	await p.frames(4)
	var tp: Control = gs.get("_toast_panel")
	var said: String = ""
	if tp != null and is_instance_valid(tp):
		for l in tp.find_children("*", "Label", true, false):
			said = (l as Label).text
	p.ok(said == GameScreen.drag_lost_said(s.hex_name(from), false),
		"F11 %s: an order from %s let go over the sea says so: \"%s\"" % [at, s.hex_name(from), said])
	await _snap("sea_%s" % at.replace(" ", "_"))


# ------------------------------------------------------------------ the battles (knife7, two seats, Fortune)

func _battle_war(at: String) -> void:
	Settings.data["battles"] = "mine"
	Settings.data["roll_yourself"] = true
	main.start_game({"map": "res://maps/knife7.json", "seed": 5, "length": "standard", "timer": 0, "capitals": false, "fortune": true, "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"}]})
	await p.frames(6)
	s = main.session
	gs = main.current
	var th: Control = gs.theater
	gs.intro._done()
	s.auto_deploy()
	s.lock()
	await p.frames(5)
	gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 1200)
	await p.frames(10)
	var w: Types.World = s.world
	for t in w.territories.keys():
		w.set_hex(str(t), Types.UNOCCUPIED, 0)
	w.set_hex("ridge", "red", 12, 1)
	w.set_hex("beacon", "red", 2, 1)
	w.set_hex("mill", "red", 3, 1)
	w.set_hex("gate", "blue", 9, 1)
	w.set_hex("harbor", "red", 3, 1)
	w.set_hex("docks", "blue", 8, 1)
	w.set_hex("quarry", "blue", 8, 1)
	w.players["red"].fortune = 2
	w.players["blue"].fortune = 0
	s.drafts.clear()
	s.changed.emit()
	await p.frames(4)
	if s.plan_step != "orders":
		s.begin_orders()
	## the blue column on one of ours, for the defending side of F2
	var b_from := ""
	var b_to := ""
	for t in ["harbor", "mill", "beacon"]:
		for n in MapLib.neighbors(s.map, t):
			if s.world.get_territory(n).owner == "blue" and s.world.get_territory(n).armies >= 6:
				b_from = n
				b_to = t
				break
		if b_from != "":
			break
	p.ok(b_from != "", "F2 %s: a blue land beside one of ours, for his attack (%s on %s)" % [at, b_from, b_to])
	## F11: the Fortune line's tip on the card is lines a person can read
	gs.order_attack("ridge", "gate")
	await p.frames(6)
	var fl: Control = gs.order_card.find_child("FortuneLine", true, false)
	var longest := 0
	if fl != null:
		for ln in fl.tooltip_text.split("\n"):
			longest = maxi(longest, ln.length())
	p.ok(fl == null or (longest <= 88 and longest > 0), "F8 %s: the card's Fortune line's tip comes in lines of at most 88 characters (longest %d)" % [at, longest])
	await _slider_drag(at)
	await _turns_pick(at)
	gs.select("")
	await p.frames(3)
	## a seed whose opening exchange goes badly for us (v18's way)
	var Resolve = load("res://engine/resolve.gd")
	var found := -1
	for sd in range(1, 400):
		var rr: Dictionary = Resolve.resolve_round(w, s.map, [_sheet("red", "ridge", "gate", 12), _sheet("blue", b_from, b_to, s.world.get_territory(b_from).armies - 1, true)], sd, ["red"])
		if rr.has("pending") and bool(rr["pending"].get("fortune", false)) and str(rr["pending"]["chooser"]) == "red" and int(rr["pending"].get("call", 0)) == 0:
			found = sd
			break
	p.ok(found > 0, "F9 %s: a battle whose opening exchange goes badly for us (seed %d)" % [at, found])
	s.match_seed = found
	while not s.sheet().packets.is_empty():
		s.remove_packet(0)
	s.set_attack("ridge", "gate", 12)
	s.locked["blue"] = _sheet("blue", b_from, b_to, s.world.get_territory(b_from).armies - 1, true)
	s.lock()
	var lf: Control = th._land_field
	var seen_beats := {}
	var sides: Array = [] ## [is the attacker ours, left ok, colours ok, words]
	var bar_ok := true
	var bar_n := 0
	var plates_ok := true
	var plates_n := 0
	var plate_worst := ""
	var caps_ok := true
	var caps_n := 0
	var so_far := false
	var marks_ok := true
	var marks_n := 0
	var marks_worst := ""
	var terms_ok := true
	var terms_n := 0
	var terms_worst := ""
	var offered := false
	var f9: Dictionary = {}
	var fallen_before := {}
	var bubble_checked := false
	var guard := 0
	while guard < 9000 and s.phase != Session.Phase.PLANNING:
		guard += 1
		if gs.cinema.visible and not gs.cinema._waiting:
			gs.cinema.advance()
		if guard % 30 == 0 and ((s.phase == Session.Phase.RECAP and gs.recap.visible) or (s.phase == Session.Phase.MANEUVER and s.is_human(s.planner))):
			gs.primary_action()
		var bkey: String = "%s@%s" % [str(th._beats[int(th._bi)].get("caption", "")), str(th._beats[int(th._bi)].get("upto", ""))] if th.visible and int(th._bi) >= 0 and int(th._bi) < th._beats.size() else ""
		if bkey != "" and lf != null and th.get("_on_land") and lf.prepared and not seen_beats.has(bkey) and str(th._state) == "ready":
			seen_beats[bkey] = true
			var dio: Node3D = lf.dio
			await p.secs((dio.arrival() if dio != null and is_instance_valid(dio) else 0.0) + 0.4) ## (the columns in place)
			var n_arm := 0
			if dio != null and is_instance_valid(dio):
				n_arm = dio.armies.size()
			if n_arm >= 2:
				var apid: String = str(dio.armies[0]["pid"])
				var dpid: String = str(dio.armies[n_arm - 1]["pid"])
				var lx: float = lf.screen_of(0).x
				var rx: float = lf.screen_of(n_arm - 1).x
				var col_ok: bool = (dio.armies[0]["color"] as Color).is_equal_approx(Style.seat_color(apid)) and (dio.armies[n_arm - 1]["color"] as Color).is_equal_approx(Style.seat_color(dpid))
				sides.append([apid == "red", lx < rx, col_ok, "%s attacks %s: left army at x %.0f, defender at %.0f" % [s.name_of(apid), s.name_of(dpid), lx, rx]])
				await _snap("side_%s_%s" % ["ours" if apid == "red" else "his", at.replace(" ", "_")])
			if not bubble_checked:
				bubble_checked = true
				await _bubble_fades(at, th)
				_pieces_cast(at, th)
			var bt: Dictionary = th._beats[int(th._bi)]
			var cap: String = str(bt.get("caption", ""))
			bar_n += 1
			bar_ok = bar_ok and cap != "" and str(gs.bar._said).begins_with(cap)
			if not bar_ok:
				p.log("bar: \"%s\" while the field shows \"%s\"" % [str(gs.bar._said), cap])
		if th.visible:
			if not s.pending.is_empty() and gs.cinema.progress_text().ends_with("so far"):
				so_far = true
			## plates clear of the foot
			var foot: float = th.foot_top()
			for r in th._reads:
				if r is TextureRect and is_instance_valid(r) and (r as Control).visible:
					plates_n += 1
					var bottom: float = (r as Control).position.y + (r as Control).size.y
					if bottom > foot + 0.5:
						plates_ok = false
						plate_worst = "plate bottom %.0f, foot %.0f" % [bottom, foot]
			for c in [th._fort_cap_a, th._fort_cap_b]:
				var lb: Label = c
				if lb.is_visible_in_tree() and lb.text != "":
					caps_n += 1
					var gr: Rect2 = lb.get_global_rect()
					var view := Rect2(Vector2.ZERO, vp.get_visible_rect().size)
					caps_ok = caps_ok and view.encloses(gr) and lb.get_line_count() * lb.get_line_height() <= lb.size.y + 1.0
			## D (round 9): a "−1" stays over every die that lost a man until the dice are taken up, and every plate names
			## each term of its totals
			if str(th._state) in ["ready", "call"]:
				var lost := 0
				for r in th._reads:
					if r is TextureRect and is_instance_valid(r) and not (r as Node).is_queued_for_deletion() and (r as Node).has_meta("terms"):
						terms_n += 1
						if not str((r as Control).tooltip_text).begins_with("An even"):
							lost += 1
						var row: HBoxContainer = null
						for ch in (r as Node).get_children():
							if ch is HBoxContainer:
								row = ch
						var tt: String = str((r as Node).get_meta("terms"))
						var halves: PackedStringArray = tt.split("  ·  ")
						if row == null or halves.size() != 2 or row.get_child_count() < 3:
							terms_ok = false
							terms_worst = tt
							continue
						var shown: Array = [int((row.get_child(0) as Label).text), int((row.get_child(row.get_child_count() - 1) as Label).text)]
						for hi in 2:
							var sum := 0
							var m := RegEx.create_from_string("^(\\d+)×5\\+(\\d+)(?: m[ae]n|\\+(\\d+) walls?)$").search(halves[hi])
							if m == null:
								terms_ok = false
								terms_worst = tt
								continue
							sum = 5 * int(m.get_string(1)) + int(m.get_string(2)) + (int(m.get_string(3)) if m.get_string(3) != "" else 0)
							if sum != int(shown[hi]):
								terms_ok = false
								terms_worst = "%s against %s" % [tt, str(shown)]
				if lost > 0:
					marks_n += 1
					if marks_n == 2:
						await _snap("plates_terms_%s" % at.replace(" ", "_"))
					if th.loss_marks() != lost:
						marks_ok = false
						marks_worst = "%d lost, %d marks" % [lost, th.loss_marks()]
			match str(th._state):
				"ready":
					th.press()
				"call":
					if th._btn_fortune.visible and not offered:
						offered = true
						await p.frames(8)
						fallen_before = _fallen(lf)
						f9["left_before"] = [int(th._a_left), int(th._b_left)]
						f9["reads_before"] = th._reads.size()
						th._answer(Combat.CALL_FORTUNE)
						f9["t"] = 0
					elif bool(th.get("_quiet")):
						pass ## (nothing is asked: it goes on by itself)
					elif th._btn_fortune.visible and not th._btn_reserves.visible:
						th._answer(Combat.CALL_STAND) ## (Fortune once is enough: let the rest stand)
					else:
						th._answer(Combat.CALL_PRESS)
				"done":
					th.press()
		if offered and f9.has("t") and not f9.has("after"):
			f9["t"] = int(f9["t"]) + 1
			if str(th._shout.text).contains("FORTUNE") and th._shout.modulate.a > 0.5:
				await p.secs(1.0)
				f9["after"] = true
				f9["reads"] = th._reads.filter(func(r): return is_instance_valid(r) and (r as Control).visible).size()
				f9["score"] = str(th._score.text)
				f9["fallen"] = _fallen(lf)
				f9["left"] = [int(th._a_left), int(th._b_left)]
				await _snap("fortune_after_%s" % at.replace(" ", "_"))
		await p.frames(1)
	p.log("%s: the round ends in phase %d after %d frames (state %s, fights seen %d)" % [at, s.phase, guard, str(th._state), seen_beats.size()])
	if s.phase != Session.Phase.PLANNING:
		await _snap("battle_stuck_%s" % at.replace(" ", "_"))
	## F2
	var ours: Array = sides.filter(func(x): return bool(x[0]))
	var his: Array = sides.filter(func(x): return not bool(x[0]))
	p.ok(not ours.is_empty() and ours.all(func(x): return bool(x[1]) and bool(x[2])),
		"F2 %s: attacking, our army stands on the left under our portrait, in our colour, and his on the right in his (%s)" % [at, "; ".join(PackedStringArray(ours.map(func(x): return str(x[3]))))])
	p.ok(not his.is_empty() and his.all(func(x): return bool(x[1]) and bool(x[2])),
		"F2 %s: defending, his army stands on the left under his portrait, in his colour, and ours on the right in ours (%s)" % [at, "; ".join(PackedStringArray(his.map(func(x): return str(x[3]))))])
	p.ok(bar_n >= 2 and bar_ok, "F11 %s: for each of the %d fights the battlefield opened, the words under the map name that fight" % [at, bar_n])
	p.ok(plates_n > 0 and plates_ok, "F8 %s: every brass plate (%d seen) stands clear of the dial and its chips (%s)" % [at, plates_n, plate_worst if plate_worst != "" else "all clear"])
	p.ok(caps_n == 0 or caps_ok, "F8 %s: the Fortune captions (%d frames) stay on the screen and inside their own box" % [at, caps_n])
	p.ok(so_far, "F11 %s: while a battle waits on a call, the report's count says \"so far\"" % at)
	p.ok(marks_n > 0 and marks_ok, "D %s: every die that lost a man keeps its \"−1\" until the dice are taken up (%d throws with losses seen; %s)" % [at, marks_n, marks_worst if marks_worst != "" else "a mark for each"])
	p.ok(terms_n > 0 and terms_ok, "D %s: every plate names each term of its totals, and they add up to the totals shown (%d plate frames; %s)" % [at, terms_n, terms_worst if terms_worst != "" else "all add up"])
	## F9
	p.ok(offered and f9.has("after"), "F9 %s: Fortune was offered after a bad exchange and thrown" % at)
	if f9.has("after"):
		var lb4: Array = f9["left_before"]
		var la: Array = f9["left"]
		var gained: int = maxi(0, int(la[0]) - int(lb4[0])) + maxi(0, int(la[1]) - int(lb4[1]))
		var fb: int = int(fallen_before.get(0, 0)) + int(fallen_before.get(1, 0))
		var fa: int = int((f9["fallen"] as Dictionary).get(0, 0)) + int((f9["fallen"] as Dictionary).get(1, 0))
		p.ok(int(f9["reads"]) == 0, "F9 %s: after Fortune the old dice's plates and words are off the table (%d before, %d after)" % [at, int(f9["reads_before"]), int(f9["reads"])])
		p.ok(not str(f9["score"]).begins_with("Decided"), "F9 %s: ...and the bar under the field no longer says \"Decided.\" (\"%s\")" % [at, str(f9["score"])])
		p.ok(gained == 0 or fa <= fb - mini(gained, fb), "F9 %s: ...and the fallen stand again: %d men back, fallen figures %d before, %d after" % [at, gained, fb, fa])
	## the ending's chart (F11): the session has its rounds now
	await _chart(at)



func _pieces_cast(at: String, th: Control) -> void:
	## rounds 10 and 11 (two players: a red-coat on Quill's green base, a blue-coated horseman on mine): each piece at
	## the dice table's ends is cast in the colour of the side its end stands for, not in the model's own coat
	var tray: Control = th.get("_tray")
	var pcs: Dictionary = tray.get("_pieces") if tray != null else {}
	var bad: Array = []
	for side in pcs.keys():
		var pc: Dictionary = pcs[side]
		if str(pc["kind"]) == "flag":
			continue
		var want: Color = (pc["tint"] as Color).lightened(0.08)
		for mi in (pc["node"] as Node).find_children("*", "MeshInstance3D", true, false):
			var m: Material = (mi as MeshInstance3D).material_override
			if (mi as MeshInstance3D).mesh is PlaneMesh or (mi as MeshInstance3D).mesh is CylinderMesh:
				continue ## (its shadow and its plinth)
			if not (m is StandardMaterial3D) or not (m as StandardMaterial3D).albedo_color.is_equal_approx(want):
				bad.append("%s %s" % ["left" if int(side) == 0 else "right", str(pc["kind"])])
				break
	p.ok(not pcs.is_empty() and bad.is_empty(), "pieces %s: the figures at the table's ends are cast in their sides' colours (%d pieces%s)" % [at, pcs.size(), "" if bad.is_empty() else "; not: " + ", ".join(PackedStringArray(bad))])


func _bubble_fades(at: String, th: Control) -> void:
	## round 8 (shot 044: "That is, hm. That is not ideal." alone over the field as the battle's words faded): a
	## commander's words go with his face. Staged on a battle's own faces and its own fade (_ui_alpha), then back
	var face: Control = th.get("_face_b")
	var bub: Control = face.get("_bubble") if face != null else null
	if bub == null:
		p.ok(false, "bubble %s: the defender's face and its words are there" % at)
		return
	face.say_text("That is, hm. That is not ideal.", 4.0)
	await p.frames(3)
	var up: bool = bub.visible
	th._ui_alpha(0.0)
	await p.frames(3)
	var gone: bool = not bub.is_visible_in_tree()
	th._ui_alpha(1.0)
	await p.frames(3)
	var back: bool = bub.visible
	p.ok(up and gone and back, "bubble %s: a commander's words go when the battle's faces fade, and come back with them (up %s, faded %s, back %s)" % [at, up, not gone, back])
	face.hush()

func _fallen(lf: Control) -> Dictionary:
	var out := {}
	if lf == null or lf.dio == null:
		return out
	for f in lf.dio.figs:
		if not bool(f["alive"]) and bool(f["counts"]) and str(f["state"]) == "fall":
			out[int(f["army"])] = int(out.get(int(f["army"]), 0)) + 1
	return out


func _sheet(pid: String, from: String, to: String, n: int, auto: bool = false) -> Types.Sheet:
	var sh := Types.Sheet.new()
	sh.player_id = pid
	sh.fortune_auto = auto
	if from != "" and to != "":
		var pk := Types.Packet.new()
		pk.from_id = from
		pk.to_id = to
		pk.strength = n
		pk.stance = "judgment"
		sh.packets = [pk]
	return sh


func _slider_drag(at: String) -> void:
	## F11: the count's slider, dragged by a real hand from near its top to near its foot
	var sl: HSlider = gs.order_card.get("_slider")
	p.ok(sl != null and sl.is_visible_in_tree(), "F11 %s: the attack card has its slider" % at)
	if sl == null:
		return
	var gr: Rect2 = sl.get_global_rect()
	var y: float = gr.get_center().y
	var x0: float = gr.position.x + gr.size.x * 0.92
	var x1: float = gr.position.x + gr.size.x * 0.25
	var lo: float = sl.min_value
	var hi: float = sl.max_value
	await _mouse(Vector2(x0, y), true)
	var press_v: int = int(sl.value) if is_instance_valid(sl) else -1
	for k in range(1, 9):
		await _motion(Vector2(lerpf(x0, x1, k / 8.0), y), true)
	await _mouse(Vector2(x1, y), false)
	await p.frames(4)
	var i: int = s.packet_index("ridge", "gate")
	var got: int = s.sheet().packets[i].strength if i >= 0 else -1
	var want: float = lo + (hi - lo) * 0.25
	p.ok(got >= 1 and absf(float(got) - want) <= 1.5 and got < press_v,
		"F11 %s: a real drag on the card's slider from %d down to its quarter leaves the order at %d (about %.0f)" % [at, press_v, got, want])


func _turns_pick(at: String) -> void:
	## E (round 9: "clicking the 'If it turns: To the last man' dropdown, including its arrow, opened no list"): a real
	## click on the card's standing order opens its list, which holds every order and says what each does
	gs.order_attack("ridge", "gate")
	await p.frames(6)
	var pick: OptionButton = _turns_button()
	if pick == null:
		var more: Button = _button(gs.order_card, "More")
		if more != null:
			await _click_at(more.get_global_rect().get_center())
			await p.frames(8)
		pick = _turns_button()
	if pick == null:
		p.ok(false, "E %s: the attack card has its \"If it turns\" order" % at)
		return
	var c0: Vector2 = pick.get_global_rect().get_center()
	await _motion(c0, false)
	await _click_at(c0)
	await p.frames(6)
	var pick_alive: bool = is_instance_valid(pick)
	var pop: PopupMenu = pick.get_popup() if pick_alive else null
	var open: bool = pop != null and pop.visible
	var n: int = pick.item_count if pick_alive else 0
	var tips: int = 0
	for i in n:
		if pick.get_item_tooltip(i) != "":
			tips += 1
	await _snap("turns_open_%s" % at.replace(" ", "_"))
	p.ok(open and n >= 2 and tips == n, "E %s: a real click on \"If it turns\" opens its list (%s; %d orders, %d with their meaning; the card's own pick %s)" % [at, "open" if open else "nothing opened", n, tips, "still there" if pick_alive else "rebuilt under the hand"])
	if open:
		pop.hide()
	await p.frames(3)
	## and the arrow: its right end
	if is_instance_valid(pick):
		var r: Rect2 = pick.get_global_rect()
		var c1 := Vector2(r.end.x - 10.0, r.get_center().y)
		await _motion(c1, false)
		await _click_at(c1)
		await p.frames(6)
		var open2: bool = is_instance_valid(pick) and pick.get_popup().visible
		p.ok(open2, "E %s: ...and so does a click on its arrow" % at)
		if open2:
			pick.get_popup().hide()
		await p.frames(3)


func _turns_button() -> OptionButton:
	for c in gs.order_card.find_children("*", "OptionButton", true, false):
		if (c as Control).is_visible_in_tree():
			return c
	return null


func _chart(at: String) -> void:
	var ch: Control = GameOver._Chart.new()
	ch.session = s
	ch.size = Vector2(520, 220)
	ch.position = Vector2(40, 120)
	gs.add_child(ch)
	await p.frames(4)
	var gl: Array = ch.grid_lines
	var ok := gl.size() >= 2
	var step: int = int(gl[1][0]) - int(gl[0][0]) if gl.size() >= 2 else 0
	for i in gl.size():
		ok = ok and int(gl[i][0]) == i * step
	var top_v: int = int(gl[-1][0]) if not gl.is_empty() else 1
	var y0: float = float(gl[0][1]) if not gl.is_empty() else 0.0
	var yt: float = float(gl[-1][1]) if not gl.is_empty() else 0.0
	var pts_ok: bool = not ch.first_points.is_empty()
	for pid in ch.first_points.keys():
		var fp: Array = ch.first_points[pid]
		var want: float = y0 + (yt - y0) * float(fp[0]) / float(maxi(1, top_v))
		pts_ok = pts_ok and absf(float(fp[1]) - want) <= 0.6
		if int(fp[0]) % maxi(1, step) == 0:
			for g in gl:
				if int(g[0]) == int(fp[0]):
					pts_ok = pts_ok and absf(float(fp[1]) - float(g[1])) <= 0.6
	p.ok(ok and step >= 1, "F11 %s: the ending's chart has its lines at whole steps of %d, from 0 to %d" % [at, step, top_v])
	p.ok(pts_ok, "F11 %s: ...and each commander's first point stands on that scale (%s)" % [at, str(ch.first_points)])
	ch.queue_free()


# ------------------------------------------------------------------ helpers

func _scale(sc: Array) -> void:
	var win: Window = p.get_window()
	win.mode = Window.MODE_WINDOWED
	win.size = Vector2i(1440, 900)
	Settings.data["ui_scale"] = sc[0]
	Settings.apply()
	await p.frames(10)


func _button(root: Node, words: String) -> Button:
	for c in root.find_children("*", "Button", true, false):
		if (c as Button).text.begins_with(words) and (c as Button).is_visible_in_tree():
			return c
	return null


func _mouse(at: Vector2, pressed: bool) -> void:
	var pos: Vector2 = vp.get_final_transform() * at
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	e.position = pos
	e.global_position = pos
	Input.parse_input_event(e)
	await p.frames(2)


func _motion(at: Vector2, held: bool = true) -> void:
	var pos: Vector2 = vp.get_final_transform() * at
	var e := InputEventMouseMotion.new()
	e.position = pos
	e.global_position = pos
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
	Input.parse_input_event(e)
	await p.frames(2)


func _click_at(at: Vector2) -> void:
	await _mouse(at, true)
	var pos: Vector2 = vp.get_final_transform() * at
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = false
	e.position = pos
	e.global_position = pos
	Input.parse_input_event(e)
	await p.frames(1)


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = pressed
		vp.push_input(e)
		await p.frames(1)


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = vp.get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR") + "/" + name + ".png")


func _until(cond: Callable, most: int) -> void:
	var guard := 0
	while not cond.call() and guard < most:
		guard += 1
		await p.frames(1)
