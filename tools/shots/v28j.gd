## v2.8.4, a fourth first-time player (9 Dec 2026, round 4; docs/playtests/1209-ledger.md, "Round 4"): his own war
## (wars/20261209T112957-1796816431.json, kept), replayed to the moments he was stuck or misled, as facts at 1440×900.
##   seal    J8  the walk-in card, when it is up, also names the sheet's long shots and toss-ups
##   swoop   J2  NEXT clicked while the camera swoops down to a battle does nothing (it used to settle the battle
##               behind his back, and the battlefield then asked for a call the round no longer held)
##   opens   J3  the battle's first line says what changed at the land since the orders (17 became 20)
##   fortune J11 his portrait says when Fortune comes ("offered when an exchange goes badly")
##   only    J2  a call with one live choice isn't asked: no plate, the battle says why and goes on
##   call    J2  a real call: Space answers it at once
##   ending  J1  the plate says "Ensign to Major: three ranks." from its first frame; on a box that draws a frame
##               every second or so the ceremony still ends within a few seconds of the clock, every medal on
##   chart   J10 the commanders' names on the chart sit clear of the card-set and capital markers
##   record  J5  the ending's Service record, then Back: the ending again, not the title; J9 the Merit box's
##               last line inside its frame
##   report  J6  the first round's report says how the score is counted
##   SHOT_DIR=/dir ./scripts/shot.sh v28j
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Career := preload("res://game/core/career.gd")
const SealWarning := preload("res://game/ui/seal_warning.gd")
const BattleTheater := preload("res://game/ui/battle_theater.gd")
const Moments := preload("res://game/ui/moments.gd")
const ServiceRecord := preload("res://game/ui/service_record.gd")
const GameOver := preload("res://game/ui/game_over.gd")
const Recap := preload("res://game/ui/recap.gd")

const WAR := "res://wars/20261209T112957-1796816431.json"
const RECORD := "user://probe_career_v28j.json"
const ROAD := "user://probe_tour_v28j.json"
const Tour := preload("res://game/tour/tour.gd")

var p
var main: Control


func run(probe) -> void:
	p = probe
	p.get_window().size = Vector2i(1440, 900)
	for k in ["music", "sfx", "ambience", "voices"]:
		Settings.data[k] = 0.0
	Settings.data["battles"] = "mine"
	Settings.data["roll_yourself"] = true
	Settings.data["calls_seen"] = 4
	Settings.data["motion"] = "paintings"
	Career.PATH = RECORD
	Tour.PATH = ROAD ## (a Road of nobody's: his first war, no posting walked)
	_rm(RECORD)
	_rm(ROAD)
	var war: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(WAR))
	p.ok(not war.is_empty() and int(war.get("rounds", 0)) == 6, "his war is kept in the repo, six rounds")
	await _round5(war)
	await _ending(war)
	await _first_report()
	_rm(RECORD)
	_rm(ROAD)
	Career.PATH = Career.DEFAULT_PATH
	Tour.PATH = Tour.DEFAULT_PATH
	p.log("v28j probe done")


func _rm(f: String) -> void:
	for g in [f, f + ".part"]:
		if FileAccess.file_exists(g):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(g))


func _open(war: Dictionary, rounds: int) -> void:
	var d: Dictionary = war.duplicate(true)
	if rounds < (d["sheets"] as Array).size():
		d["sheets"] = (d["sheets"] as Array).slice(0, rounds)
		d["maneuvers"] = (d["maneuvers"] as Array).slice(0, rounds)
		d["hashes"] = (d["hashes"] as Array).slice(0, rounds)
		d.erase("winner")
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	if main != null:
		main.queue_free()
		await p.frames(2)
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	main.continue_game()
	await p.frames(20)


# ------------------------------------------------------------------ round 5: Pass at Keep, as he ordered it

func _round5(war: Dictionary) -> void:
	await _open(war, 4)
	var s: Node = main.session
	var gs: Control = main.current
	p.ok(s.world.round == 5 and s.phase == Session.Phase.PLANNING, "his war picked up at round 5's orders (round %d)" % s.world.round)
	var mine: Dictionary = {}
	for sh in war["sheets"][4]:
		if str(sh["playerId"]) == "red":
			mine = sh
	s.drafts.clear()
	s.set_cash(PackedStringArray(mine["cashSet"]))
	s.clear_placements()
	for t in mine["placements"]:
		s.add_place(str(t), int(mine["placements"][t]))
	var pk: Dictionary = mine["packets"][0]
	var err: String = s.set_attack(str(pk["from"]), str(pk["to"]), int(pk["strength"]))
	p.ok(err == "", "his order: 16 from Pass at Keep (%s)" % err)
	## seal (J8): the card, when it's up, names his toss-up too
	var dl: String = SealWarning.doubts(s)
	p.ok(dl.contains("Pass → Keep, a toss-up (4"), "J8: the walk-in card would also name his attack: \"%s\"" % dl)
	gs.try_seal()
	await p.frames(2)
	if gs._modal != null and is_instance_valid(gs._modal):
		var doubts: Label = gs._modal.find_child("Doubts", true, false)
		p.ok(doubts != null and doubts.is_visible_in_tree() and doubts.text == dl, "J8: the card is up, and says it")
		await _snap("v28j_seal_card")
		SealWarning.sealed_anyway(gs)
		gs._modal.queue_free()
		gs._modal = null
		gs._seal()
	else:
		p.log("(no walk-in to warn of in his round 5: the card's words are the fact above)")
	## swoop (J2): NEXT while the camera comes down on Keep
	var th: Control = gs.theater
	var guard := 0
	while not (gs.cinema._waiting and not th.visible) and guard < 3000:
		guard += 1
		if gs.cinema.visible and not gs.cinema._waiting and not th.visible:
			gs.cinema.advance()
		await p.frames(1)
	p.ok(gs.cinema._waiting and not th.visible and not s.pending.is_empty(), "the camera swoops down on Keep, the round paused for his call")
	var at: int = gs.cinema.index
	gs.primary_action() ## NEXT, as he clicked it, five times, while the box crawled
	gs.primary_action()
	await p.frames(1)
	p.ok(gs.cinema.index == at and not s.pending.is_empty(), "J2: NEXT during the swoop does nothing (the report stays at the battle, the call still his)")
	guard = 0
	while not th.visible and guard < 3000:
		guard += 1
		await p.frames(1)
	p.ok(th.visible, "the battlefield opens on Keep")
	await p.frames(4)
	## opens (J3)
	var sub: String = th._sub.text
	p.ok(sub.contains("Captain Oren reinforced Keep: 17 became "), "J3: the battle's first line says what changed since his orders: \"%s\"" % sub)
	p.ok(Moments.since_orders("Oren", "Quill", "Keep", 17, 12, true) == "Keep lost men before you arrived: 17 became 12"
		and Moments.since_orders("Oren", "Quill", "Keep", 17, 9, false) == "Quill took Keep before you arrived: 9 hold it now"
		and Moments.since_orders("Oren", "Oren", "Keep", 17, 17, true) == "", "J3: fewer, a new holder, or nothing to say")
	## fortune (J11)
	p.ok(th._fort_cap_a.text == BattleTheater.FORTUNE_CAP and th._fort_a.tooltip_text.contains("call plate offers it"),
		"J11: his portrait says when Fortune comes: \"%s\"" % th._fort_cap_a.text)
	await _snap("v28j_battle_opens")
	## to his call
	guard = 0
	while th._state != "call" and guard < 3000:
		guard += 1
		if th._state == "ready":
			th.press()
		await p.frames(1)
	p.ok(th._state == "call" and not s.pending.is_empty() and str(s.pending.get("refuge", "")) == "pass",
		"J2: the call he saw, as the round holds it: Fall back to Pass live (he was shown \"Cut off\", the round already settled)")
	await p.frames(6)
	await _snap("v28j_the_call")
	## only (J2): the same moment with nothing but pressing on left to choose
	var held: Dictionary = s.pending.duplicate(true)
	s.pending["reserves"] = 0
	s.pending["reserveFrom"] = []
	s.pending["refuge"] = ""
	var calls_before: int = _calls(s)
	th._ask()
	p.ok(not th._call_plate.visible and th._quiet and th._ctl.skip_hint != null and th._ctl.skip_hint.text == BattleTheater.ONLY_PRESS,
		"J2: one live choice isn't a call: no plate, and the battle says \"%s\"" % BattleTheater.ONLY_PRESS)
	guard = 0
	while _calls(s) == calls_before and guard < 300:
		guard += 1
		await p.frames(1)
	p.ok(_calls(s) == calls_before + 1, "J2: and the battle goes on by itself, pressing on (%d frames)" % guard)
	## call (J2): the next real one, answered by Space
	guard = 0
	while th._state != "call" and th.visible and guard < 3000:
		guard += 1
		if th._state == "ready":
			th.press()
		await p.frames(1)
	if th._state == "call" and th._call_plate.visible:
		var n0: int = _calls(s)
		await _key(KEY_SPACE)
		p.ok(_calls(s) == n0 + 1 and th._state != "call", "J2: Space answers a call at once (%s)" % th._state)
	else:
		p.log("no second call in this battle (%s); held %s" % [th._state, JSON.stringify(held)])


func _calls(s: Node) -> int:
	for sh in s.round_sheets:
		if sh.player_id == "red":
			var n := 0
			for k in sh.calls:
				n += (sh.calls[k] as Array).size()
			return n
	return 0


# ------------------------------------------------------------------ the ending

func _ending(war: Dictionary) -> void:
	_rm(RECORD)
	await _open(war, 6)
	var s: Node = main.session
	var gs: Control = main.current
	var go: Control = gs.game_over
	p.ok(s.phase == Session.Phase.GAME_OVER and go.visible, "his war, won, opens on its ending")
	## a box drawing a frame every second or so: the game's clock steps a hundredth of a second a frame
	p.steady(true, 0.01)
	_rm(RECORD) ## (the ending as it first came up, the war not yet in the record)
	go.show_result()
	await p.frames(1)
	## v2.9.1 (round 9, F): from its first frame the ending covers the war: only the tally over the painting fades in
	var art0: Control = go.get_node_or_null("Backdrop")
	p.ok(is_equal_approx(go.modulate.a, 1.0) and art0 != null and art0.visible and is_equal_approx(art0.modulate.a, 1.0) and go.content != null and go.content.modulate.a < 0.99,
		"round 9 F: the ending's first frame covers the war (the ending drawn at %.2f, its painting at %.2f; the tally fading in at %.2f)" % [go.modulate.a, art0.modulate.a if art0 else -1.0, go.content.modulate.a if go.content else -1.0])
	p.ok(go._rank_note.text.begins_with("Ensign to Major: three ranks."), "J1: from its first frame the plate says \"%s\"" % go._rank_note.text)
	var t0: int = Time.get_ticks_msec()
	## (v2.11: the ending's painting has the screen first, and the ceremony's clock starts when it lifts)
	while Time.get_ticks_msec() - t0 < int(GameOver.PICTURE_S * 1000.0) + GameOver.CEREMONY_MS + 2500:
		await p.frames(1)
	var shown := 0
	var medals: Array = go.career.get("medals", [])
	for id in medals:
		var md: Control = go.find_child("Medal_" + str(id), true, false)
		if md != null and md.modulate.a >= 0.99:
			shown += 1
	p.ok(go._rank_name.text == "MAJOR" and go._promoted.text.contains("PROMOTED") and go._rank_note.text.begins_with("Ensign to Major: three ranks this war."),
		"J1: by the clock, not the frames, the ceremony has stepped him to %s (\"%s\")" % [go._rank_name.text, go._rank_note.text])
	## every one on the shelf, or named beside it
	var shelf: Control = go.find_child("Medals", true, false)
	var more: Label = shelf.find_child("More", true, false) if shelf != null else null
	var told := 0
	for id in medals:
		var md2: Control = go.find_child("Medal_" + str(id), true, false)
		var on_shelf: bool = md2 != null and md2.modulate.a >= 0.99 and shelf.get_global_rect().encloses(md2.get_global_rect())
		var named: bool = more != null and more.modulate.a >= 0.99 and more.text.contains(str(Career.medal(str(id)).get("name", "?")).trim_prefix("The "))
		told += 1 if on_shelf or named else 0
	## (six until v2.9.1: round 8's F3 counts a walk-in only where nobody stood, as the Latchkey's own words say, "each
	## left without a man to hold it", and this war's walk-ins all had a man in them. Six again in v2.11: the same change had lost the Forlorn Hope)
	p.ok(medals.size() == 6 and medals.has("forlorn_hope") and not medals.has("latchkey") and shown == 6 and told == 6, "J1: all %d decorations pinned on the shelf or named beside it (%d; %s): \"%s\"" % [medals.size(), told, ", ".join(PackedStringArray(medals.map(func(x): return str(x)))), more.text if more else ""])
	var holder: Control = go.find_child("Medal_ribbon", true, false).get_parent() if go.find_child("Medal_ribbon", true, false) != null else null
	var spec: Dictionary = Career.medal("ribbon")
	p.ok(holder != null and holder.tooltip_text.contains(str(spec.get("name", "?"))) and holder.tooltip_text.contains(str(spec.get("for", "?"))) and holder.mouse_filter != Control.MOUSE_FILTER_IGNORE,
		"J1: a medal says its name and what it was for on hover (\"%s\")" % (holder.tooltip_text.replace("\n", " / ") if holder else ""))
	## v2.9.1 (round 9, F: "hovering the medals on the end screen showed nothing"): a real pointer over a medal finds
	## its words, as the engine looks for a tooltip (the control under the pointer, then up through those that pass)
	var md3: Control = go.find_child("Medal_ribbon", true, false)
	var tip_found := ""
	if md3 != null:
		var vp3: Viewport = p.get_viewport()
		var pos3: Vector2 = vp3.get_final_transform() * md3.get_global_rect().get_center()
		var mv3 := InputEventMouseMotion.new()
		mv3.position = pos3
		mv3.global_position = pos3
		vp3.push_input(mv3)
		await p.frames(3)
		var hc: Control = vp3.gui_get_hovered_control()
		while hc != null and tip_found == "":
			tip_found = hc.get_tooltip(hc.get_local_mouse_position())
			if hc.mouse_filter == Control.MOUSE_FILTER_STOP:
				break
			hc = hc.get_parent() as Control
	p.ok(tip_found.contains(str(spec.get("name", "?"))), "round 9 F: the pointer on a medal finds its words (\"%s\")" % tip_found.replace("\n", " / "))
	## the standings wear the rank the war ended at (the plate says the promotion)
	var after_r: Dictionary = go.career.get("rank_after", {})
	p.ok(not after_r.is_empty() and str(GameOver.rank_shown(go.career, true).get("id", "")) == str(after_r.get("id", "?")) and str(GameOver.rank_shown(go.career, false).get("id", "")) == str((go.career.get("rank_before", {}) as Dictionary).get("id", "?")),
		"round 9 F: the standings wear the rank he was promoted to (%s), the headline the rank he fought at" % str(after_r.get("name", after_r.get("id", "?"))))
	p.steady(false)
	await p.frames(4)
	await _snap("v28j_ending")
	## chart (J10)
	var chart: Control = null
	for c in go.find_children("*", "Control", true, false):
		if "name_rects" in c:
			chart = c
	var clash := 0
	if chart != null:
		for nr in chart.name_rects:
			for mr in chart.mark_rects:
				if (nr as Rect2).intersects(mr):
					clash += 1
	p.ok(chart != null and chart.name_rects.size() == 3 and chart.mark_rects.size() >= 3 and clash == 0,
		"J10: the commanders' names on the chart sit on none of its %d markers" % (chart.mark_rects.size() if chart else 0))
	## v2.9.1 (round 9, F: "Governor Qyou"): nor on each other
	var on_names := 0
	if chart != null:
		for i in chart.name_rects.size():
			for j in range(i + 1, chart.name_rects.size()):
				if (chart.name_rects[i] as Rect2).intersects(chart.name_rects[j]):
					on_names += 1
	p.ok(chart != null and on_names == 0, "round 9 F: no commander's name on the chart sits on another's (%d overlaps)" % on_names)
	## record (J5, J9)
	await _click(_button(go, "Service record"))
	await p.frames(20)
	var rec: Control = main.current
	p.ok(rec != null and rec.get_script() == ServiceRecord, "the ending's Service record opens the record")
	if rec == null or rec.get_script() != ServiceRecord:
		return
	rec.show_page("ranks")
	await p.frames(6)
	var merit: Control = rec.find_child("Merit", true, false)
	var last: Control = null
	if merit != null:
		for c in merit.find_children("*", "Label", true, false):
			last = c
	var gap: float = merit.get_global_rect().end.y - last.get_global_rect().end.y if merit != null and last != null else -1.0
	p.ok(gap >= float(ServiceRecord.MERIT_PAD) - 2.0, "J9: the Merit box's last line ends %d px above its frame's foot (its corners stand 20 deep)" % int(gap))
	await _snap("v28j_record_ranks")
	await _click(_button(rec, "Back"))
	await p.frames(20)
	p.ok(main.current == gs and gs.game_over.is_visible_in_tree() and gs.game_over.find_child("Medal_ribbon", true, false) != null,
		"J5: Back from the record leads to the war's ending again, not the title")
	await _snap("v28j_back_to_ending")


# ------------------------------------------------------------------ a first report

func _first_report() -> void:
	if main != null:
		main.queue_free()
		await p.frames(2)
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	Settings.data["battles"] = "off"
	main.start_game({"map": "res://maps/knife7.json", "seed": 31, "length": "standard", "timer": 0, "battle": "volleys", "seats": [
		{"id": "red", "name": "You", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"}]})
	await p.frames(5)
	var s: Node = main.session
	var gs: Control = main.current
	gs.intro._done()
	s.auto_deploy()
	s.lock()
	await p.frames(5)
	gs.cinema.skip()
	await p.frames(10)
	## the first round's orders: the recruits, nothing else, sealed
	s.auto_deploy()
	var le: String = s.lock()
	p.log("round 1 sealed (%s), phase %s" % [le, s.phase])
	var guard := 0
	while s.phase != Session.Phase.RECAP and guard < 900:
		guard += 1
		if gs.cinema.visible and not gs.cinema._waiting:
			gs.cinema.advance()
		await p.frames(1)
	await p.frames(10)
	var rule: Label = gs.recap.find_child("ScoreRule", true, false)
	p.ok(s.rounds_log.size() == 1 and rule != null and rule.is_visible_in_tree() and rule.text == Recap.SCORE_RULE,
		"J6: the first round's report says how the score is counted: \"%s\"" % (rule.text if rule else ""))
	await _snap("v28j_first_report")


# ------------------------------------------------------------------ helpers

func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = p.get_viewport().get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR") + "/" + name + ".png")
	p.log("shot " + name)


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = pressed
		p.get_viewport().push_input(e)
		await p.frames(1)


func _click(c: Control) -> void:
	if c == null:
		p.fail("a button to click was missing")
		return
	var vp: Viewport = p.get_viewport()
	var pos: Vector2 = vp.get_final_transform() * c.get_global_rect().get_center()
	var mv := InputEventMouseMotion.new()
	mv.position = pos
	mv.global_position = pos
	vp.push_input(mv)
	await p.frames(2)
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = pos
		e.global_position = pos
		vp.push_input(e)
		await p.frames(1)


func _button(from: Node, words: String) -> Button:
	for c in from.find_children("*", "Button", true, false):
		var b: Button = c
		if b.is_visible_in_tree() and not b.is_queued_for_deletion() and b.text.contains(words):
			return b
	return null
