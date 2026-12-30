## v2.11, round ten (30 Dec): the Secret-orders player's own war (wars/20261230T044939-1798606267.json, kept), played to
## the moments the battle and the map told him something that wasn't so, as facts at 1440×900.
##   strait  round 3: Fortune offered to a defender against two of Oren's columns: the odds before and after are against
##           both, as the bar above says them (it said "50% → 0%, back to 50%", his man against one of the two)
##   sound   round 5: his 10 and Quill's 8 over Oren's last man: the call quotes the odds he ends up holding Sound (it said
##           "near certain, 100% to take it", which was only Oren's fall), and says who comes next
##   threat  round 6: Sound's red number is clear of the marks of last round's broken columns
##   vale    round 8: a set turned in whose card is Vale's: the land's sum counts the free soldier
##   marches a regroup with nothing to suggest: Advisor's marches says so
##   ending  Oren's order names whose capital; Quill's last set has its own mark on the chart
##   SHOT_DIR=/dir ./scripts/shot.sh v211t
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Career := preload("res://game/core/career.gd")
const Tour := preload("res://game/tour/tour.gd")
const SealWarning := preload("res://game/ui/seal_warning.gd")
const OddsSaid := preload("res://game/ui/odds_said.gd")

const WAR := "res://wars/20261230T044939-1798606267.json"
const RECORD := "user://probe_career_v211t.json"
const ROAD := "user://probe_tour_v211t.json"

var p
var main: Control


func run(probe) -> void:
	p = probe
	p.get_window().size = Vector2i(1440, 900)
	for k in ["music", "sfx", "ambience", "voices"]:
		Settings.data[k] = 0.0
	Settings.data["battles"] = "mine"
	Settings.data["roll_yourself"] = true
	Settings.data["calls_seen"] = 0
	Settings.data["motion"] = "paintings"
	Career.PATH = RECORD
	Tour.PATH = ROAD
	var war: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(WAR))
	p.ok(int(war.get("rounds", 0)) == 8, "his war is kept in the repo, eight rounds")
	await _strait(war)
	await _sound(war)
	await _threat(war)
	await _vale(war)
	await _ending(war)
	_rm(RECORD)
	_rm(ROAD)
	Career.PATH = Career.DEFAULT_PATH
	Tour.PATH = Tour.DEFAULT_PATH
	p.log("v211t probe done")


func _rm(f: String) -> void:
	for g in [f, f + ".part"]:
		if FileAccess.file_exists(g):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(g))


func _snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	p.get_viewport().get_texture().get_image().save_png(OS.get_environment("SHOT_DIR") + "/" + n + ".png")
	p.log("shot " + n)


func _open(war: Dictionary, rounds: int) -> void:
	var d: Dictionary = war.duplicate(true)
	if rounds < (d["sheets"] as Array).size():
		for k in ["sheets", "maneuvers", "hashes"]:
			d[k] = (d[k] as Array).slice(0, rounds)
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
	for b in main.find_children("*", "Button", true, false):
		if (b as Button).is_visible_in_tree() and (b as Button).text.contains("To the table"):
			(b as Button).pressed.emit() ## (his sealed order, shown as the war is taken up)
			await p.frames(8)


func _orders(war: Dictionary, r: int) -> Dictionary:
	## his sheet of round r, given again
	var s: Node = main.session
	var mine: Dictionary = {}
	for sh in war["sheets"][r - 1]:
		if str(sh["playerId"]) == "red":
			mine = sh
	s.drafts.clear()
	s.set_cash(PackedStringArray(mine.get("cashSet", [])))
	s.clear_placements()
	for t in mine["placements"]:
		s.add_place(str(t), int(mine["placements"][t]))
	for pk in mine["packets"]:
		var err: String = s.set_attack(str(pk["from"]), str(pk["to"]), int(pk["strength"]))
		if err != "":
			p.fail("his order %s to %s: %s" % [pk["from"], pk["to"], err])
	return mine


func _seal_to(land: String, mine: Dictionary) -> bool:
	## sealed, and played with the calls he made, to the first call asked in the melee at `land`
	var s: Node = main.session
	var gs: Control = main.current
	gs._seal()
	await p.frames(2)
	if gs._modal != null and is_instance_valid(gs._modal):
		SealWarning.sealed_anyway(gs) ## (the walk-in card: he sealed anyway)
		gs._modal.queue_free()
		gs._modal = null
		gs._seal()
	var used := {}
	var th: Control = gs.theater
	var guard := 0
	while guard < 3000:
		guard += 1
		if gs.cinema.visible and gs.cinema._waiting and not th.visible:
			gs.cinema.advance()
		elif th.visible and str(th._state) == "ready":
			th.press()
		elif th.visible and str(th._state) == "call":
			if bool(th._melee) and str(s.pending.get("to", "")) == land:
				return true
			var key: String = str(s.pending.get("key", ""))
			var kept: Array = (mine.get("calls", {}) as Dictionary).get(key, [])
			var n: int = int(used.get(key, 0))
			used[key] = n + 1
			th._answer(str(kept[n]) if n < kept.size() else "p")
		await p.frames(1)
	p.fail("the melee at %s never asked him (%s, %s)" % [land, str(th._state), str(s.pending)])
	return false


func _strait(war: Dictionary) -> void:
	await _open(war, 2)
	var mine: Dictionary = _orders(war, 3)
	if not await _seal_to("strait", mine):
		return
	var s: Node = main.session
	var th: Control = main.current.theater
	await p.frames(8)
	var bar: int = 100 - int(RegEx.create_from_string("(\\d+)%").search(str(th._odds_bar.head)).get_string(1)) if RegEx.create_from_string("(\\d+)%").search(str(th._odds_bar.head)) != null else -1
	p.ok(str(s.pending.get("side", "")) == "d" and th._call_plate.visible and th._odds.text.contains("%d%% → %d%%" % [OddsSaid.pct(th.fortune_before), OddsSaid.pct(th.fortune_after)]),
		"the Strait: Fortune offered to a defender: \"%s\"" % th._odds.text)
	p.ok(absi(bar - OddsSaid.pct(th.fortune_after)) <= 1, "and the bar above it says the same of now: \"%s\" (his %d%%)" % [str(th._odds_bar.head), bar])
	p.ok(absf(th.fortune_before - 0.60) < 0.02, "what he'd win back is against both columns, the 60%% he had reckoned himself (%.2f)" % th.fortune_before)
	await _snap("v211t_strait_fortune")


func _sound(war: Dictionary) -> void:
	await _open(war, 4)
	var mine: Dictionary = _orders(war, 5)
	if not await _seal_to("sound", mine):
		return
	var th: Control = main.current.theater
	await p.frames(8)
	var said: String = th._odds.text
	p.ok(said.contains("to end up holding it") and said.contains("then Governor Quill fights you for it") and not said.contains("100%"), "Sound: the call says what winning the storm leaves to win: \"%s\"" % said)
	var pct: int = int(RegEx.create_from_string("(\\d+)% to end up").search(said).get_string(1)) if said.contains("to end up") else -1
	p.ok(pct >= 60 and pct <= 90 and str(th.press_words).contains("%d%%" % pct), "and PRESS ON says the same number (%d%%, \"%s\")" % [pct, str(th.press_words).replace("\n", " ")])
	var r: Rect2 = th._call_plate.get_global_rect()
	var w: float = th._odds.get_theme_font("font").get_string_size(said, HORIZONTAL_ALIGNMENT_LEFT, -1, th._odds.get_theme_font_size("font_size")).x
	p.ok(p.get_viewport().get_visible_rect().encloses(r) and (w <= r.size.x or th._odds.get_line_count() > 1), "the plate holds the sentence (%d wide, the plate %d)" % [int(w), int(r.size.x)])
	await _snap("v211t_sound_call")


func _threat(war: Dictionary) -> void:
	## round 6: Sound, taken last round, in Quill's reach, two broken columns' marks beside its token
	await _open(war, 5)
	await p.frames(6)
	var b: Control = main.current.board
	var box: Rect2 = b.drawn_threat_boxes.get("sound", Rect2())
	p.ok(box.size.x > 0.0 and not b._fate_spots.is_empty() and not b.fate_covers(box), "round 6: Sound's threat plate is clear of the broken columns' marks (%s, %d marks)" % [str(box), b._fate_spots.size()])
	await _snap("v211t_threat")


func _vale(war: Dictionary) -> void:
	await _open(war, 7)
	_orders(war, 8)
	var s: Node = main.session
	var gs: Control = main.current
	s.plan_step = "orders"
	s.changed.emit()
	await p.frames(4)
	p.ok(s.card_bonus_lands().has("vale"), "round 8: the set he turned in carries Vale's card")
	gs.selected = "vale"
	gs.land_card.show_for("vale")
	await p.frames(6)
	var texts: Array = []
	for l in gs.find_children("*", "Label", true, false):
		if (l as Label).is_visible_in_tree():
			texts.append((l as Label).text)
	var sum: Array = texts.filter(func(t): return str(t).contains("in the garrison = "))
	p.ok(sum.any(func(t): return str(t) == "2 armies + 3 in the garrison = 5 in all  (1 of them just placed, 1 from its card)") and texts.any(func(t): return str(t).begins_with("2 can march")),
		"Vale's sum counts the card's soldier, and agrees with who can march: %s" % str(sum))
	var b: Control = gs.board
	var oasis: Rect2 = b.drawn_ceiling_boxes.get("oasis", Rect2())
	p.ok(oasis.size.x > 0.0 and b.drawn_ceiling_boxes.values().all(func(x): return not b.fate_covers(x)), "every enemy land's most is clear of last round's marks (%d of them, Oasis at %s)" % [b.drawn_ceiling_boxes.size(), str(oasis.position)])
	await _snap("v211t_vale_card")


func _ending(war: Dictionary) -> void:
	await _open(war, 8)
	var go: Control = main.current.game_over
	go.show_result()
	await p.secs(1.0)
	var list: Node = go.find_child("OrderList", true, false)
	var oren := ""
	for l in list.find_children("*", "Label", true, false) if list != null else []:
		if (l as Label).text.contains("The Reckoning"):
			oren = (l as Label).text
	p.ok(oren.contains("Take your own capital, ") and not oren.contains("“Take your capital"), "Oren's order says whose capital: \"%s\"" % oren)
	await p.secs(8.0)
	var chart: Control = null
	for c in go.find_children("*", "Control", true, false):
		if c.get("mark_rects") != null:
			chart = c
	chart.queue_redraw()
	await p.frames(3)
	var hit := 0
	var m: Array = chart.mark_rects
	var sets: int = main.session.cash_log.size()
	for i in sets:
		for j in range(i + 1, sets):
			if (m[i] as Rect2).grow(-1.0).intersects((m[j] as Rect2).grow(-1.0)):
				hit += 1
	p.ok(sets >= 4 and hit == 0, "every set turned in has its own mark on the chart (%d sets, %d on another)" % [sets, hit])
	await _snap("v211t_ending")
