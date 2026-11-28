## v2.7 a beaten commander's way on. The play critic (cd3b208): out at the end of round 3, "spectating 7 of 10
## rounds". The moment the last human falls, the choice is theirs, at once:
##   Watch on         the reports run by themselves, at speed: no battlefield, a moment a beat, the round's
##                    report up for a few seconds. A plate under the round's own (top left) holds them, takes
##                    them to the end, or leaves.
##   See how it ends  the commanders finish the war in moments, the map turning round by round, and the
##                    ending opens. (They think for a second or two a round: it's a time-lapse, not a cut.)
##   A new war        the setup screen (or the Road, when the war was a posting).
## game_screen.gd calls offer() where its notice stood, and asks fast() before it opens a battlefield. The
## session is driven only through what the screen itself calls (next_round, cinema_done), so every round is
## resolved, saved and kept exactly as a watched one is.
extends Node

const Style := preload("res://game/core/style.gd")
const Session := preload("res://game/core/session.gd")
const Recap := preload("res://game/ui/recap.gd")
const Facts := preload("res://game/ui/objective_facts.gd")
const Confirm := preload("res://game/ui/confirm.gd")

const TOP := 84.0 ## the strip the game screen keeps clear along the top (game_screen.gd TOP)
const BEAT := 0.42 ## watching at speed: seconds a moment of the report stays up
const OPENING := 0.7 ## ...the first one, under THE BATTLES
const AFTER_DICE := 0.35 ## ...and a fight, this long after its dice land
const REPORT := 5.0 ## seconds a round's report stays before the next round begins by itself
const DWELL := 0.5 ## the time-lapse: seconds each round's map is shown

var gs: Control
var mode := "" ## "" playing, or not asked yet | "watch" at speed | "lapse" running to the end | "done"
var held := false ## watching: this report waits
var report_left := 0.0 ## watching: seconds until the round's report moves on (the probe reads it)
var lapse_rounds := 0 ## the time-lapse: rounds it has run (the probe reads it)
var _t := 0.0
var _phase := -1
var _chosen := false
var _panel: Control
var _plate: PanelContainer
var _status: Label
var _hold: Button
var _lapse: Control
var _lapse_title: Label
var _lapse_sub: Label


# ================================================================ the choice

func offer(fell: Array) -> void:
	## every human is out and the war isn't over: the three ways on, asked as the game asks every question
	## (confirm.gd: the screen soft behind it, the answers in a column, Watch on lit; Enter gives it, the arrows
	## move the light, and Esc goes back, which here is watching on, as the old notice's "Watch the rest" did)
	if gs == null or mode != "" or _panel != null:
		return
	var s: Node = gs.session
	_chosen = false
	var road: bool = _on_the_road()
	var q: Control = Confirm.new()
	q.title = Recap.defeat_title(fell)
	q.body = still_standing(s)
	## each way on with a line of what it does (confirm.gd's third element)
	q.choices = [
		["Watch on", func(): _pick("watch"), "The reports run by themselves, at speed. Stop when you've seen enough."],
		["See how it ends", func(): _pick("end"), "They fight it out in moments, and the ending opens."],
		["Back to the Road" if road else "A new war", func(): _pick("new"), "This posting is lost. Take it again from the Road." if road else "Leave this field and set up another."],
	] ## (the title is a step further: Esc watches on, and the pause menu has Quit to title)
	_panel = q
	gs.add_child(q)
	gs._modal = q ## (the table's keys wait for it: game_screen.gd _overlay_open)
	for i in mini(q.choices.size(), (q.get("buttons") as Array).size()):
		(q.buttons[i] as Button).set_meta("choice", str(q.choices[i][0]))
	q.tree_exiting.connect(func():
		## closed with no answer (Esc, or a dialog taking its place): the war is watched, as it always was
		if _panel == q:
			_panel = null
		if gs != null and is_instance_valid(gs) and gs._modal == q:
			gs._modal = null
		if not _chosen and is_instance_valid(gs) and not gs.is_queued_for_deletion():
			_chosen = true
			watch_on.call_deferred())


static func still_standing(s: Node) -> String:
	## "The war goes on without you. Varek, Ysolde and Quill fight on."
	var names: Array = []
	for seat in s.seats:
		var pid: String = str(seat["id"])
		if s.world.players.has(pid) and s.world.players[pid].alive:
			names.append(_short(str(seat["name"])))
	var who: String = ""
	if names.size() == 1:
		who = "%s stands alone." % names[0]
	elif names.size() > 1:
		who = "%s and %s fight on." % [", ".join(names.slice(0, names.size() - 1)), names[-1]]
	return ("The war goes on without you. " + who).strip_edges()


static func _short(n: String) -> String:
	## "Grand Marshal Varek" is "Varek" in a list of names (as the roster has him)
	var parts: PackedStringArray = n.split(" ")
	return parts[-1] if parts.size() > 1 and n.length() > 11 else n


func _pick(what: String) -> void:
	## (confirm.gd has closed itself by now)
	_chosen = true
	if gs._modal == _panel:
		gs._modal = null
	_panel = null
	match what:
		"watch":
			watch_on()
		"end":
			to_the_end()
		"new":
			new_war()


func _on_the_road() -> bool:
	return gs.session.config.has("tour") and gs.main != null and gs.main.has_method("show_tour")


func new_war() -> void:
	if _on_the_road():
		gs.main.show_tour()
	else:
		gs.main.show_setup()


# ================================================================ watching, at speed

func fast() -> bool:
	## the reports are running at speed: no battlefield opens
	return mode == "watch"


func watch_on() -> void:
	if mode == "lapse" or mode == "done":
		return
	mode = "watch"
	held = false
	_t = 0.0
	report_left = REPORT
	_phase = int(gs.session.phase)
	_build_plate()
	gs.bar.set_message("We watch from the hill now, Commander. I'll keep the reports brief.", "neutral")
	_say()


func toggle_hold() -> void:
	var c: Control = gs.cinema
	if gs.session.phase == Session.Phase.CINEMA and bool(c.get("_active")):
		c.toggle_pause()
		held = bool(c.paused)
	else:
		held = not held
	_say()


func _process(delta: float) -> void:
	if mode != "watch" or gs == null or gs.session == null or gs.session.world == null:
		return
	var s: Node = gs.session
	if int(s.phase) != _phase:
		## a new page: it runs by itself again
		_phase = int(s.phase)
		held = false
		_t = 0.0
		report_left = REPORT
	if s.phase == Session.Phase.GAME_OVER:
		mode = "done"
		_free_plate()
		return
	if _plate != null:
		_plate.visible = not (gs.intro != null and gs.intro.visible)
	if gs._overlay_open():
		return ## the pause menu, the settings or the rules are up: everything waits
	if s.phase == Session.Phase.CINEMA:
		_run_report(delta)
	elif s.phase == Session.Phase.RECAP and gs.recap.visible:
		## the last reckoning waits to be read; every other report moves on by itself
		if not held and s.winner == "":
			report_left -= delta
			if report_left <= 0.0:
				report_left = REPORT
				gs.recap.continue_pressed.emit()
				return
	_say()


func _run_report(delta: float) -> void:
	## the battle report, a moment at a time: a fight stays until its dice have landed
	var c: Control = gs.cinema
	if not bool(c.get("_active")) or bool(c.get("_waiting")):
		_t = 0.0
		return
	held = bool(c.paused)
	if held:
		return
	var rolling: Variant = c.get("_rolling")
	if rolling != null and float(rolling) > 0.0:
		_t = BEAT - AFTER_DICE
		return
	_t += delta
	if _t >= (OPENING if int(c.index) < 0 else BEAT):
		_t = 0.0
		c.advance()


func _build_plate() -> void:
	## the watcher's plate, under the round's own: what's running, hold it, take it to the end, leave
	_free_plate()
	_plate = PanelContainer.new()
	_plate.add_theme_stylebox_override("panel", Style.flat(Color(0.03, 0.045, 0.08, 0.92), Color(Style.GOLD, 0.6), 1, 8, 12))
	_plate.position = Vector2(12, TOP + 14)
	gs.add_child(_plate)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	_plate.add_child(v)
	v.add_child(Style.label("WATCHING THE WAR", 14, Style.GOLD, "display"))
	_status = Style.label("", 17, Style.CREAM, "bold")
	_status.custom_minimum_size = Vector2(196, 0)
	v.add_child(_status)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	v.add_child(row)
	_hold = _chip("❚❚ Hold", toggle_hold, Style.CREAM)
	_hold.custom_minimum_size.x = 92
	_hold.tooltip_text = "Hold this report, or let it run on"
	row.add_child(_hold)
	var end := _chip("To the end ▶▶", to_the_end, Style.GOLD)
	end.tooltip_text = "The commanders finish the war in moments, and the ending opens"
	row.add_child(end)
	var leave := _chip("Back to the Road" if _on_the_road() else "A new war", new_war, Style.MUTED)
	leave.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(leave)


func _chip(t: String, cb: Callable, color: Color) -> Button:
	var b := Style.chip(t, cb, color, 16)
	b.custom_minimum_size.y = Style.CHIP_H + 4
	return b


func _free_plate() -> void:
	if _plate != null and is_instance_valid(_plate):
		_plate.queue_free()
	_plate = null


func _say() -> void:
	if _plate == null or not is_instance_valid(_plate):
		return
	var s: Node = gs.session
	var words := "The commanders are writing…"
	match int(s.phase):
		Session.Phase.CINEMA:
			var at: String = gs.cinema_progress()
			words = "Held" if held else ("The battles, at speed" if at == "" else "The battles · %s" % at)
		Session.Phase.RECAP:
			if s.winner != "":
				words = "The war is decided"
			elif held:
				words = "Held"
			else:
				words = "Next round in %d…" % maxi(1, ceili(report_left))
	if _status.text != words:
		_status.text = words
	var hold := "▶ Go on" if held else "❚❚ Hold"
	if _hold.text != hold:
		_hold.text = hold
	_hold.disabled = s.phase == Session.Phase.RECAP and s.winner != ""
	var below: float = gs.objective.bottom() if gs.get("objective") != null else 0.0
	if gs.get("forecast") != null:
		below = maxf(below, gs.forecast.bottom()) ## v2.8: and under the weather
	_plate.position.y = maxf(TOP + 14.0, below + 8.0) ## (under the crowns, in a Capital war)
	if _plate.get_index() != gs.get_child_count() - 1 and gs._modal == null:
		gs.move_child(_plate, gs.get_child_count() - 1) ## (over the round's report, which takes the whole screen)


# ================================================================ to the end

func to_the_end() -> void:
	if mode == "lapse" or mode == "done":
		return
	mode = "lapse"
	_free_plate()
	_run_to_the_end()


func _run_to_the_end() -> void:
	var s: Node = gs.session
	## a report being told, or a battle open: settled on the map first; a round being sealed or written: waited for
	var guard := 0
	while s.phase != Session.Phase.RECAP and s.phase != Session.Phase.GAME_OVER and guard < 7200:
		guard += 1
		if s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")):
			gs.cinema.skip()
		else:
			await get_tree().process_frame
		if not _alive():
			return
	if s.phase != Session.Phase.RECAP:
		mode = "done"
		return
	gs.recap.visible = false
	gs._clear_banner() ## (a phase's banner still fading: THE BATTLES, when a report was cut short)
	gs.bar.set_message("They'll finish it without us, Commander. Let us see who is left standing.", "neutral")
	_build_lapse()
	## the screen stops following the phases (their banners, their music, their reports) until the last one:
	## the map, the roster and the bar still follow the war (session.changed)
	s.phase_changed.disconnect(gs._on_phase)
	var was_instant: bool = s.instant
	s.instant = true
	lapse_rounds = 0
	while s.winner == "" and s.phase == Session.Phase.RECAP and lapse_rounds < 200:
		_lapse_words(false)
		await _breath(DWELL)
		if not _alive():
			return
		s.next_round() ## the marches, the orders, the battles: all of it, now
		if s.phase == Session.Phase.CINEMA:
			s.cinema_done()
		lapse_rounds += 1
	s.instant = was_instant
	_lapse_words(true)
	await _breath(DWELL + 0.4)
	if not _alive():
		return
	if not s.phase_changed.is_connected(gs._on_phase):
		s.phase_changed.connect(gs._on_phase)
	if _lapse != null and is_instance_valid(_lapse):
		_lapse.queue_free()
	_lapse = null
	mode = "done"
	if s.phase == Session.Phase.RECAP:
		s.next_round() ## the war is won: the ending opens (or, the guard reached, the next round's report)


func _alive() -> bool:
	## the screen is still this war's (the player may have left for the title mid-way)
	if is_instance_valid(gs) and not gs.is_queued_for_deletion() and is_inside_tree():
		return true
	if is_instance_valid(gs) and gs.session != null:
		gs.session.instant = false
	return false


func _breath(t: float) -> void:
	## a few frames at least, so the map and the plate are drawn before the commanders think again
	var left: float = t
	var n := 0
	while left > 0.0 or n < 2:
		await get_tree().process_frame
		left -= get_process_delta_time()
		n += 1


func _build_lapse() -> void:
	_lapse = Control.new()
	_lapse.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_lapse.mouse_filter = Control.MOUSE_FILTER_STOP ## the table is out of reach while the war runs
	gs.add_child(_lapse)
	var holder := Control.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	holder.offset_top = TOP + 40
	_lapse.add_child(holder)
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", Style.flat(Color(0.05, 0.035, 0.03, 0.92), Color(Style.GOLD, 0.85), 2, 6, 22))
	holder.add_child(pc)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 2)
	pc.add_child(v)
	_lapse_title = Style.label("TO THE END", 40, Style.GOLD, "display")
	_lapse_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lapse_title.add_theme_constant_override("outline_size", 10)
	_lapse_title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	v.add_child(_lapse_title)
	_lapse_sub = Style.label("", 19, Style.PARCH, "italic")
	_lapse_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lapse_sub.custom_minimum_size = Vector2(420, 0)
	v.add_child(_lapse_sub)
	pc.resized.connect(func(): pc.position.x = -pc.size.x * 0.5)
	pc.reset_size()
	pc.position = Vector2(-pc.size.x * 0.5, 0)
	var leave := _chip("Back to the Road" if _on_the_road() else "Leave for a new war", new_war, Style.MUTED)
	leave.set_anchors_preset(Control.PRESET_TOP_LEFT)
	leave.position = Vector2(12, TOP + 14)
	_lapse.add_child(leave)


func _lapse_words(done: bool) -> void:
	if _lapse_sub == null or not is_instance_valid(_lapse_sub):
		return
	var s: Node = gs.session
	var rows: Array = s.standings()
	var lead: String = ""
	if not rows.is_empty():
		lead = " · %s with %d" % [Style.says(_short(str(rows[0]["name"])), "leads"), int(rows[0]["score"])]
	if done:
		_lapse_title.text = "THE WAR IS OVER" if s.winner != "" else "TO THE END"
		_lapse_sub.text = Facts.how_won(s)
		return
	var n: int = s.world.round
	_lapse_sub.text = ("Round %d" % n if s.conquest() else "Round %d of %d" % [mini(n, s.rounds_total()), s.rounds_total()]) + lead
