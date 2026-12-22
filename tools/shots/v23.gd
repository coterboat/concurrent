## probe-secs: 5400 (a whole tutorial war and a second one's first round: still in round 5 at 2700 s on a loaded 4-core
## box, its own stall check quiet, so slow and not stuck; scripts/probes.sh)
## v2.7 (the first lane) the tutorial, played as Dad would: on the laptop he'll have (1366×768 maximized, Large
## text), a player who does only what the screen says. v2.3's probe played the tutorial start to finish; the
## fresh-eyes walk of 25 Nov 2026 played it "roughly as the lessons say" and lost its capital in round 1. The
## tutorial is a designed war now (game/core/tutorial.gd), and this probe holds it to that, as facts:
## - it opens on round 1's recruits (no deployment), the lessons come one a round in the order he needs
##   them, and the board's marks arrive with the lessons that explain them;
## - round 1: every recruit has room, the order card says what The Gate keeps, the seal doesn't stop him,
##   his first battle's rule is one plain line at 15 px or more, and he walks into Ridge, his capital held;
## - round 2: the order Ridge ➜ Mill sends everyone, the seal stops him once and says plainly what Ridge
##   keeps and who could walk in, and its first button mends the sheet;
## - a player who follows the lessons holds his capital through the war and wins it, or comes within a point;
## - a second tutorial, where he answers the stop with "Seal anyway": the words were plain, and he still
##   holds his capital through round 1;
## and every battle of his opens and closes, every sound exists, the ending gives back the title.
## The pre-walk of 26 Nov added: his first battle opens no rules panel over Oren by itself; Fortune is offered only
## while the battle hangs on it (under 90% after the exchange), "dear" only for a real loss; the card's odds word is
## its number's (never "TOSS-UP 70%", never "LOCK"); no land's tip while a card is open (and one when none is);
## rounds 1 and 2 say nothing of the shield or digging in, round 3's lesson; the stop's mend is lit, and Enter takes it.
##   SHOT_DIR=/dir ./scripts/shot.sh v23
extends RefCounted

const Session := preload("res://game/core/session.gd")
const MapLib := preload("res://engine/map.gd")
const Types := preload("res://engine/types.gd")
const Combat := preload("res://engine/combat.gd")
const Tutorial := preload("res://game/core/tutorial.gd")
const Counsel := preload("res://game/core/counsel.gd")
const Maneuver := preload("res://engine/maneuver.gd")
const Theater := preload("res://game/ui/battle_theater.gd")

const LAPTOP := Vector2i(1366, 705) ## a 1366×768 screen, maximized under its title bar and taskbar
const LARGE := 1.15

var p
var vp: Viewport
var main: Control
var s: Node
var gs: Control
var lessons := {} ## lesson key -> the round it was first shown in
var order: Array = [] ## lesson keys, in the order they first came up
var stops: Array = [] ## [round, land, title, body] for every stop the seal made
var capital_lost := false
var follow := true ## false: the second tutorial, where "Seal anyway" answers the stop


func run(probe) -> void:
	p = probe
	var win: Window = p.get_window()
	win.min_size = Vector2i(200, 200)
	win.size = LAPTOP
	Settings.data["ui_scale"] = LARGE
	Settings.apply()
	vp = p.get_viewport()
	## a fresh install's defaults (settings.gd), but quick
	Settings.data["battles"] = "mine"
	Settings.data["roll_yourself"] = true
	Settings.data["battle_land"] = true
	Settings.data["map_land"] = true
	Settings.data["tips"] = true
	Settings.data["speed"] = "fast"
	Settings.data["dice_help_seen"] = 0
	Settings.data["calls_seen"] = 0
	Settings.data["ceilings"] = true
	Settings.data["stance"] = "judgment"
	Audio.tracing = true
	Audio.trace.clear()
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(30)
	p.log("the window: %s at text size %.2f" % [str(win.size), win.content_scale_factor])
	var btn: Button = _button(main.current, "Tutorial")
	p.ok(btn != null and btn.is_visible_in_tree(), "the title offers the tutorial (%s)" % (btn.text if btn else "none"))
	await snap("01_title")
	if btn == null:
		return
	await _click_at(btn.get_global_rect().get_center())
	await p.frames(10)
	var go: Button = _button(main, "Start the tutorial")
	if go != null: ## v2.5: a saved war (an earlier probe's) is asked about first
		await _click_at(go.get_global_rect().get_center())
		await p.frames(10)
	gs = main.current
	s = main.session
	p.ok(Tutorial.staged(s) and s.map.id == "knife7" and int(s.config.get("seed", 0)) == Tutorial.SEED,
		"a click on it starts the designed war on the Isthmus (%s, seed %s)" % [s.map.id, str(s.config.get("seed", ""))])
	p.ok(s.phase == Session.Phase.PLANNING and s.world.round == 1 and s.plan_step == "reinforce" and s.opening.is_empty(),
		"it opens on round 1's recruits: no claiming, no deployment (phase %d, round %d, %s)" % [s.phase, s.world.round, s.plan_step])
	p.ok(s.world.get_territory("gate").owner == "red" and s.world.get_territory("ridge").owner == "blue" and MapLib.capital_of(s.world, s.map, "red") == "harbor",
		"the same position every time: The Gate ours, Ridge Oren's, our capital Harbor")
	var guard := 0
	while (gs.land == null or not gs.land.prepared) and guard < 900:
		guard += 1
		await p.frames(1)
	p.ok(gs.land != null and gs.land.prepared and gs.land_board.on, "the board stands on the land (built in %d frames)" % guard)
	await _play_war()
	await _ending()
	await _sounds()
	await _ignorer()


# ------------------------------------------------------------------ the war, as the screen says

func _play_war() -> void:
	var th: Control = gs.theater
	var battles_opened := 0
	var battles_closed := 0
	var was_open := false
	var guard := 0
	var last_phase := -1
	var placed := {}
	var ordered := {}
	var marched := {}
	var recaps := {}
	var still := 0
	var mark := ""
	var line_checked := false
	var fortune_seen := false
	var plates: Array = [] ## [his odds after the exchange, the plate's words] for every Fortune plate he was shown
	var quiet_plate := false ## a pause Fortune was held back from showed a plate all the same
	var quiet_frames := 0
	while s.phase != Session.Phase.GAME_OVER and guard < 40000:
		guard += 1
		var ph: int = s.phase
		var now_mark: String = "%d|%d|%s|%s|%s" % [ph, s.world.round, s.plan_step, str(th._state) if th.visible else "-", str(gs.cinema._waiting) if gs.cinema.visible else "-"]
		still = still + 1 if now_mark == mark else 0
		mark = now_mark
		if still == 900:
			await snap("stuck")
			p.fail("the war stood still for 15 s at %s (modal: %s)" % [mark, str(gs._modal != null and is_instance_valid(gs._modal))])
			return
		if ph != last_phase:
			last_phase = ph
			await p.frames(8)
		_note_lessons()
		var r: int = s.world.round
		match ph:
			Session.Phase.PLANNING:
				if s.plan_step == "reinforce" and not placed.has(r):
					placed[r] = true
					await _recruits(r)
					gs.primary_action() ## ORDERS
					await p.frames(6)
				elif s.plan_step == "orders" and not ordered.has(r):
					ordered[r] = true
					await _orders(r)
			Session.Phase.MANEUVER:
				if not marched.has(r):
					marched[r] = true
					await _march(r)
			Session.Phase.CINEMA, Session.Phase.RESOLVING:
				if th.visible:
					if not was_open:
						was_open = true
						battles_opened += 1
						await p.frames(20)
					if not line_checked and th._volley_mode and th._state == "ready" and str(th._title.text) != "":
						line_checked = true
						await p.frames(10)
						await snap("05_first_battle")
						_battle_line(th)
					if th._state == "ready":
						th.press() ## ROLL
					elif th._state == "call" and bool(th.get("_quiet")):
						## an exchange that left the battle still his: Fortune isn't offered, and nothing is asked: it
						## goes on by itself (no press)
						quiet_frames += 1
						quiet_plate = quiet_plate or th._call_plate.visible
					elif th._state == "call":
						if th._btn_fortune.visible:
							plates.append([float(th.get("fortune_after")), str(th._odds.text)])
						if th._btn_fortune.visible and not fortune_seen:
							fortune_seen = true
							await p.frames(15)
							await snap("06_fortune_offered")
							p.ok(th._hint.visible and th._hint.text.contains("once a battle"), "Fortune offered: the plate says what it is (\"%s\")" % th._hint.text)
							p.log("the plate: \"%s\" / \"%s\"" % [th._odds.text, th._btn_fortune.text])
						th.press() ## the dial: PRESS ON, or LET IT STAND
					elif th._state == "done":
						th.press()
				else:
					if was_open:
						was_open = false
						battles_closed += 1
					if gs.cinema.visible and not gs.cinema._waiting:
						gs.cinema.advance()
			Session.Phase.RECAP:
				if not recaps.has(r):
					recaps[r] = true
					await p.frames(20)
					await _report(r - 1)
					await p.frames(30)
					gs.primary_action()
		if s.world != null and MapLib.capital_of(s.world, s.map, "red") != "harbor" and s.world.get_territory("harbor").owner != "red":
			capital_lost = true
		_note_words()
		await p.frames(1)
	p.ok(s.phase == Session.Phase.GAME_OVER, "the war reached its end (round %d, %d frames)" % [s.world.round, guard])
	## Fortune only where it matters (the pre-walk of 26 Nov: "cost you dear: 99% → 96%" in round 2)
	var high: Array = plates.filter(func(f): return float(f[0]) >= Theater.STILL_SAFE)
	var dear_small: Array = plates.filter(func(f): return str(f[1]).contains("dear") and _drop(str(f[1])) < int(round(Theater.DEAR * 100.0)))
	p.ok(high.is_empty() and dear_small.is_empty() and not quiet_plate,
		"Fortune offered only while the battle hangs on it: %d plates, each under %d%% after the exchange, \"dear\" only for a real loss; %d exchanges that left it still his asked nothing (%d frames, no plate)" % [plates.size(), int(Theater.STILL_SAFE * 100.0), int(th.get("fortune_kept")), quiet_frames])
	p.log("Fortune plates: %s" % str(plates))
	## the words of rounds 1 and 2: nothing he's taught only in round 3 (the shield, digging in)
	var early: Array = _early.filter(func(w): return str(w).to_lower().contains("dug in") or str(w).to_lower().contains("shield"))
	p.ok(early.is_empty(), "rounds 1 and 2 say nothing of the shield or digging in, round 3's lesson (%d lines read; %s)" % [_early.size(), str(early)])
	p.ok(battles_opened > 0 and battles_opened == battles_closed, "every battle of his opened and closed (%d opened, %d closed)" % [battles_opened, battles_closed])
	p.log("lessons, in order: %s" % str(order.map(func(k): return "%s@r%d" % [k, int(lessons[k])])))
	var rounds: int = s.rounds_log.size()
	var due := ["t-r1a", "t-r1a3", "t-placed", "t-r1b", "t-r1c", "t-march", "t-r2a", "t-r2b"]
	if rounds >= 3:
		due.append_array(["t-r3a", "t-r3b"])
	if rounds >= 4 and not s.is_last_round():
		due.append_array(["t-r4a", "t-r4b"])
	for k in due:
		p.ok(lessons.has(k), "lesson %s came up (round %s)" % [k, str(lessons.get(k, "never"))])
	var in_round := true
	for k in lessons.keys():
		var want: int = {"t-r1a": 1, "t-r1a3": 1, "t-r1b": 1, "t-r1c": 1, "t-march": 2, "t-r2a": 2, "t-r2b": 2, "t-r2c": 2, "t-r2d": 2, "t-r3a": 3, "t-r3b": 3, "t-r4a": 4, "t-r4b": 4}.get(str(k), int(lessons[k]))
		in_round = in_round and int(lessons[k]) == want
	p.ok(in_round, "each lesson in its own round: the walk-in first (r1), then the danger (r2), digging in and Fortune (r3), the ≤ and the surge (r4)")
	var rows: Array = s.standings()
	var me: Dictionary = rows[0] if str(rows[0]["id"]) == "red" else rows[1]
	var him: Dictionary = rows[0] if str(rows[0]["id"]) == "blue" else rows[1]
	p.ok(not capital_lost, "the player who follows the lessons held his capital, Harbor, through the war")
	p.ok(s.winner == "red" or int(me["score"]) >= int(him["score"]) - 1,
		"...and won it, or came within a point (%s won after %d rounds, %d to %d)" % [s.name_of(s.winner), rounds, int(me["score"]), int(him["score"])])
	## (B-022: v2.9.1 F4 made the stop come every turn a sheet leaves a land open, each land named once a turn, so round 4's
	## plan, which left Ridge open again, was stopped too: the first stop is round 2's, and no round is stopped twice)
	var per_round: Dictionary = {}
	for x in stops:
		per_round[int(x[0])] = int(per_round.get(int(x[0]), 0)) + 1
	p.ok(not stops.is_empty() and int(stops[0][0]) == 2 and str(stops[0][1]) == "ridge" and per_round.values().all(func(n): return int(n) == 1),
		"the seal first stopped him in round 2, for Ridge, and never twice in a round (%s)" % str(stops.map(func(x): return "r%d %s" % [x[0], x[1]])))


func _recruits(r: int) -> void:
	await p.frames(4)
	_note_lessons()
	var b: Control = gs.board
	if r == 1:
		p.ok(_shows("t-r1a") and _said("t-r1a").contains("The Gate can take 3"), "round 1: the lesson says where recruits can go before he places one (\"%s\")" % _said("t-r1a"))
		var m: Dictionary = b.marks
		p.ok(m.get("threat") is Dictionary and (m["threat"] as Dictionary).is_empty() and str(m.get("ceiling", "")) == "none" and b.drawn_threats.is_empty() and b.drawn_ceilings.is_empty(),
			"round 1: no sword plates and no ≤ yet: they come with their lessons (plates %s, ceilings %s)" % [str(b.drawn_threats), str(b.drawn_ceilings)])
		await snap("02_r1_recruits")
		while s.placed_on("gate") < s.place_cap("gate") and s.placeable_left() > 0:
			await _click_land("gate")
			await p.frames(3)
		_note_lessons()
		p.ok(_shows("t-r1a3"), "The Gate full, the lesson says where the rest go (\"%s\")" % _said("t-r1a3"))
		for t in ["docks", "harbor"]:
			var g := 0
			while s.placeable_left() > 0 and g < 10:
				g += 1
				var before: int = s.placeable_left()
				await _click_land(t)
				await p.frames(3)
				if s.placeable_left() == before:
					break
		_note_lessons()
		p.ok(s.placeable_left() == 0 and s.no_room() == 0 and s.placed_total() == s.income_total(),
			"round 1: every recruit placed by clicking, none sent home for want of room (%d of %d, %d no room)" % [s.placed_total(), s.income_total(), s.no_room()])
		await p.frames(3)
		_no_tip_over(gs.land_card, "round 1's recruits, %s's card" % s.hex_name(gs.land_card.land))
		await snap("03_r1_placed")
		return
	if r == 2 and s.world.get_territory("ridge").owner == "red":
		p.ok(_shows("t-r2a") and _said("t-r2a").contains("Ridge can take"), "round 2: the lesson says Ridge's room and what faces it (\"%s\")" % _said("t-r2a"))
		while s.placed_on("ridge") < s.place_cap("ridge") and s.placeable_left() > 0:
			await _click_land("ridge")
			await p.frames(3)
		var auto: Button = _button(gs.bar, "Auto-place")
		if auto != null and s.placeable_left() > 0:
			await _click_at(auto.get_global_rect().get_center())
			await p.frames(4)
		var m2: Dictionary = b.marks
		p.ok(not (m2.get("threat") is Dictionary and (m2["threat"] as Dictionary).is_empty()), "round 2: the sword plates are on now, with the lesson that names what faces Ridge")
		return
	## later rounds: the lesson, then the advisor's own placing (Auto-place)
	var auto2: Button = _button(gs.bar, "Auto-place")
	if auto2 != null and s.placeable_left() > 0:
		await _click_at(auto2.get_global_rect().get_center())
		await p.frames(4)


func _orders(r: int) -> void:
	await p.frames(6)
	_note_lessons()
	if r == 1 and s.world.get_territory("ridge").owner == "blue":
		p.ok(_shows("t-r1b") and _said("t-r1b").begins_with("Now the heart of the game"), "round 1: the game's one idea comes first, by doing it (\"%s\")" % _said("t-r1b"))
		await _order("gate", "ridge")
		var card: Control = gs.order_card
		var line: Label = card.get("_home_line")
		p.ok(card.visible and line != null and line.text.contains("The Gate keeps its garrison of 1 at home"), "the order card leads with what stays home (v2.8.7: named as the garrison, the one man dug in there) (\"%s\")" % (line.text if line else "none"))
		var agree: Array = _odds_agree(card)
		p.ok(bool(agree[0]), "round 1's card: the odds word is the number's (\"%s\"; a toss-up only 40 to 60, never \"lock\")" % agree[1])
		await p.frames(3)
		_no_tip_over(card, "round 1's order The Gate ➜ Ridge")
		await snap("04_r1_orders")
		await _ok_card()
		_note_lessons()
		p.ok(_shows("t-r1c") and _said("t-r1c").contains("keeps 1"), "the lesson says the minus once the men are sent (\"%s\")" % _said("t-r1c"))
		## with every card shut, a land's tip still comes when he points at one
		gs.select("")
		await p.frames(2)
		await _point("beacon")
		await p.frames(3)
		p.ok(not gs.land_card.visible and not gs.order_card.visible and gs._hover_tip.visible, "with no card open, pointing at Beacon shows its tip")
		await _seal(r)
		return
	if r == 2 and s.world.get_territory("ridge").owner == "red" and s.world.get_territory("mill").owner == "blue":
		p.ok(_shows("t-r2b"), "round 2: the lesson points at Mill, Oren's capital beside Ridge (\"%s\")" % _said("t-r2b"))
		await _order("ridge", "mill")
		var card2: Control = gs.order_card
		var line2: Label = card2.get("_home_line")
		var danger: Label = card2.get("_danger_line")
		p.ok(line2 != null and line2.text.contains("Ridge keeps 1") and danger != null and danger.text.contains("Beacon"),
			"the card opens on everyone, says Ridge keeps 1, and names who could walk in (\"%s\" / \"%s\")" % [line2.text if line2 else "", danger.text if danger else ""])
		var agree2: Array = _odds_agree(card2)
		p.ok(bool(agree2[0]), "round 2's card: the odds word is the number's (\"%s\")" % agree2[1])
		await p.frames(3)
		_no_tip_over(card2, "round 2's order Ridge ➜ Mill")
		await snap("07_r2_everyone")
		await _ok_card()
		await _seal(r)
		return
	## later rounds: the advisor's plan, as his button gives it
	if s.sheet().packets.is_empty():
		Counsel.adopt(s, Counsel.draft(s))
		await p.frames(6)
	await _seal(r)


func _seal(r: int) -> void:
	## SEAL: if the advisor stops the sheet, read it, then answer it as this player does
	gs.primary_action()
	await p.frames(10)
	var g := 0
	while gs._modal != null and is_instance_valid(gs._modal) and g < 5:
		g += 1
		var m: Control = gs._modal
		if m.has_meta("walkin") and not m.has_meta("tutorial_stop"):
			## the war lane's walk-in warning for everyone (seal_warning.gd), on a land the tutorial's stop didn't
			## name: this player has taken the advisor's own plan, so he seals it
			p.log("round %d: the walk-in warning for %s; sealed anyway" % [r, str(m.get_meta("walkin"))])
			var sa: Button = _button(m, "Seal anyway")
			if sa != null:
				await _click_at(sa.get_global_rect().get_center())
				await p.frames(10)
			continue
		if not m.has_meta("tutorial_stop"):
			p.fail("round %d: SEAL asked something other than the advisor's stop (%s)" % [r, m.name])
			return
		var land: String = str(m.get_meta("tutorial_stop"))
		var labels: Array = m.find_children("*", "Label", true, false).map(func(l): return (l as Label).text)
		stops.append([r, land, labels[1] if labels.size() > 1 else "", labels[2] if labels.size() > 2 else ""])
		if stops.size() == 1:
			await snap("08_r%d_stop" % r)
			var body: String = str(labels[2]) if labels.size() > 2 else ""
			p.ok(str(labels[1]).contains("keep") and body.contains("Beacon") and body.contains("could bring up to"),
				"the stop says it plainly: what the land keeps and who could walk in (\"%s\" / \"%s\")" % [labels[1] if labels.size() > 1 else "", body])
			var mend: Button = m.find_child("Mend", true, false)
			var anyway: Button = m.find_child("SealAnyway", true, false)
			p.ok(mend != null and anyway != null and m.find_child("GoBack", true, false) != null, "...with its mend first, then Seal anyway and Go back (\"%s\")" % (mend.text if mend else "none"))
			## the safe answer is lit, and Enter takes it (Dad's readme: "Enter: answer a question with the lit choice")
			var lit: Button = load("res://game/ui/confirm.gd").lit_answer(m)
			p.ok(lit != null and lit == mend, "...its mend lit, the answer Enter gives (lit: \"%s\")" % (lit.text if lit != null else "none"))
			if not follow:
				await _click_at(anyway.get_global_rect().get_center())
				await p.frames(10)
				return
			await p.secs(0.5) ## (a key in the stop's first moment isn't an answer)
			for pressed in [true, false]:
				var k := InputEventKey.new()
				k.keycode = KEY_ENTER
				k.pressed = pressed
				vp.push_input(k)
				await p.frames(1)
			await p.frames(8)
			## (a freed stop compares equal to null, so ask whether it still stands, not whether it's the modal)
			var taken: bool = not is_instance_valid(m) or m.is_queued_for_deletion()
			p.ok(taken, "Enter gave the lit answer: the stop closed on the mend")
			if not taken and is_instance_valid(mend):
				await _click_at(mend.get_global_rect().get_center())
				await p.frames(8)
			var keep: int = s.projected_world().get_territory(land).held()
			p.ok(Tutorial.open_lands(s).filter(func(o): return str(o["land"]) == land).is_empty(), "the mend keeps enough in %s (%d)" % [s.hex_name(land), keep])
			_note_lessons()
			if gs.order_card.visible:
				await _ok_card()
			gs.primary_action()
			await p.frames(10)
		else:
			## (a capital the sheet would hand over: mend it)
			var mend2: Button = m.find_child("Mend", true, false)
			await _click_at(mend2.get_global_rect().get_center())
			await p.frames(6)
			gs.primary_action()
			await p.frames(10)
	if s.phase == Session.Phase.PLANNING:
		p.fail("round %d: the sheet didn't seal (%s)" % [r, s.error_text])


func _march(r: int) -> void:
	await p.frames(10)
	_note_lessons()
	var said: String = _said("t-march")
	if r == 1 or s.rounds_log.size() == 1:
		## (v2.9.1, round 8's F3: "walk-in" only where nobody stood; Oren left Ridge its garrison, so it is the open door)
		p.ok((said.begins_with("That was a walk-in") or said.begins_with("That was the open door")) and said.contains("regroup"),
			"after round 1 the advisor names the open door, and the regroup (\"%s\")" % said)
	var pick: Array = Tutorial.march_pick(s) ## the march the lesson names, by drag
	if not pick.is_empty():
		gs.order_march(str(pick[0]), str(pick[1]))
		await p.frames(4)
		gs.order_done()
	gs.primary_action() ## MARCH
	await p.frames(6)


func _report(rd: int) -> void:
	p.ok(gs.recap.visible, "round %d's report is up" % rd)
	if rd == 1:
		await snap("09_r1_report")
		var walked := false
		for f in (s.history[1] as Dictionary).get("story", []):
			if str(f.get("kind", "")) == "walkin" and str(f.get("by", "")) == "red" and str(f.get("land", "")) == "ridge":
				walked = true
		p.ok(s.world.get_territory("ridge").owner == "red" and walked, "round 1: he walked into Ridge while Oren was away (the story: %s)" % str((s.history[1] as Dictionary).get("story", [])))
		p.ok(s.world.get_territory("harbor").owner == "red" and MapLib.capital_of(s.world, s.map, "red") == "harbor", "round 1: his capital stands")
	elif rd == 2:
		p.log("after round 2: Ridge held by %s (%d men)" % [s.name_of(s.world.get_territory("ridge").owner), s.world.get_territory("ridge").held()])


func _battle_line(th: Control) -> void:
	## his first battle: the rule in one plain line under the odds, 15 px or more on this laptop
	var line: Label = th.get("_score")
	var k: float = vp.get_final_transform().get_scale().y
	var px: float = line.get_theme_font_size("font_size") * k
	p.ok(line.text.begins_with("The higher total wins the volley") and px >= 15.0 and line.tooltip_text.contains("pips × 5"),
		"his first battle explains itself in one plain line at %.1f px (\"%s\"; the formula in its tooltip)" % [px, line.text])
	## ...and "How a throw is scored" waits for ? Dice: it used to open by itself in the first two battles (a fresh
	## install's dice_help_seen 0, as here) and cover Captain Oren's name, count and dice
	var help: Control = th.get("_help")
	p.ok(help != null and not help.visible and int(Settings.get_value("dice_help_seen", 0)) == 0,
		"his first battle opens no rules panel by itself: both commanders' names, counts and dice are clear (? Dice has it)")


func _odds_agree(card: Control) -> Array:
	## the card's odds word sits in the band of the number beside it (a toss-up 40 to 60, near certain 95 and over,
	## likely between, unlikely 15 to 39, a long shot under 15), and is never "lock"
	var ow: Label = card.get("_odds_word")
	var op: Label = card.get("_odds_pct")
	if ow == null or op == null:
		return [false, "no odds on the card"]
	var w: String = ow.text.to_lower()
	var n: int = int(op.text.trim_suffix("%"))
	var band: String = "near certain" if n >= 95 else ("likely" if n > 60 else ("toss-up" if n >= 40 else ("unlikely" if n >= 15 else "long shot")))
	return [w == band and not w.contains("lock"), "%s %s" % [ow.text, op.text]]


# ------------------------------------------------------------------ the one who seals anyway

func _ignorer() -> void:
	## a second tutorial: the same war, and at round 2's stop he presses "Seal anyway"
	follow = false
	stops = []
	main.start_tutorial()
	await p.frames(20)
	gs = main.current
	s = main.session
	var guard := 0
	while (gs.land == null or not gs.land.prepared) and guard < 900:
		guard += 1
		await p.frames(1)
	Settings.data["battles"] = "off" ## (his battles aren't the point now)
	guard = 0
	var placed := {}
	var ordered := {}
	var marched := {}
	var recaps := {}
	while s.rounds_log.size() < 2 and s.phase != Session.Phase.GAME_OVER and guard < 20000:
		guard += 1
		var r: int = s.world.round
		match s.phase:
			Session.Phase.PLANNING:
				if s.plan_step == "reinforce" and not placed.has(r):
					placed[r] = true
					await _recruits_quick(r)
					gs.primary_action()
					await p.frames(6)
				elif s.plan_step == "orders" and not ordered.has(r):
					ordered[r] = true
					if r == 1:
						await _order("gate", "ridge")
					elif s.world.get_territory("ridge").owner == "red":
						await _order("ridge", "mill")
					await _ok_card()
					await _seal(r)
			Session.Phase.MANEUVER:
				if not marched.has(r):
					marched[r] = true
					await _march(r)
			Session.Phase.CINEMA:
				if gs.cinema.visible and not gs.cinema._waiting:
					gs.cinema.advance()
			Session.Phase.RECAP:
				if not recaps.has(r):
					recaps[r] = true
					await p.frames(30)
					if s.rounds_log.size() == 1:
						p.ok(s.world.get_territory("harbor").owner == "red", "sealing anyway: round 1 still leaves his capital standing")
					gs.primary_action()
		await p.frames(1)
	p.ok(stops.size() == 1 and int(stops[0][0]) == 2 and str(stops[0][2]).contains("keep 1"),
		"sealing anyway: he was told plainly before he sealed (\"%s\" / \"%s\")" % [stops[0][2] if not stops.is_empty() else "", stops[0][3] if not stops.is_empty() else ""])
	p.ok(s.rounds_log.size() >= 2, "...and \"Seal anyway\" sealed it (%d rounds resolved)" % s.rounds_log.size())
	p.log("sealing anyway, after round 2: Ridge held by %s" % s.name_of(s.world.get_territory("ridge").owner))
	Settings.data["battles"] = "mine"
	main.show_title()
	await p.frames(10)


func _recruits_quick(r: int) -> void:
	var first: String = "gate" if r == 1 else "ridge"
	if s.world.get_territory(first).owner == "red":
		while s.placed_on(first) < s.place_cap(first) and s.placeable_left() > 0:
			if s.add_place(first, 1) != "":
				break
	s.auto_deploy()
	await p.frames(3)


# ------------------------------------------------------------------ the ending (record lane's), the sounds

func _ending() -> void:
	var guard := 0
	while not gs.game_over.visible and guard < 900:
		guard += 1
		if gs.cutscene != null and gs.cutscene.visible and gs.cutscene.has_method("skip"):
			gs.cutscene.skip()
		await p.frames(1)
	await p.frames(40)
	await snap("10_game_over")
	p.ok(gs.game_over.visible, "the war's ending is shown (%s won)" % s.name_of(s.winner))
	var menu: Button = _button(gs.game_over, "Main menu")
	if menu == null:
		menu = _button(gs.game_over, "Menu")
	if menu == null:
		p.log("the ending has no Main menu button (the record lane's ending): back to the title by hand")
		main.show_title()
	else:
		await _click_at(menu.get_global_rect().get_center())
	await p.frames(30)
	var cont: Button = _button(main.current, "Continue")
	## (the shell lane renamed it "New War"; "New Game" where its title isn't in yet)
	var new_war: Button = _button(main.current, "New War") if _button(main.current, "New War") != null else _button(main.current, "New Game")
	p.ok(new_war != null and cont == null, "back on the title, with no war left to continue")


func _sounds() -> void:
	var missing := {}
	var asked := {}
	for t in Audio.trace:
		var key: String = "%s:%s" % [t["kind"], t["name"]]
		asked[key] = int(asked.get(key, 0)) + 1
		if not bool(t["ok"]):
			missing[key] = true
	p.log("sounds asked for: %d kinds, %d requests" % [asked.size(), Audio.trace.size()])
	p.ok(missing.is_empty(), "every sound the war asked for exists (missing: %s)" % str(missing.keys()))
	for want in ["sfx:seal", "field:musket", "music:plan"]:
		p.ok(asked.has(want), "%s was played (%d times)" % [want, int(asked.get(want, 0))])


# ------------------------------------------------------------------ the hand on the mouse

func _order(from: String, to: String) -> void:
	## click our land, then theirs, as the lesson says; a click that misses is clicked again, as a player would,
	## and said in the log
	gs.select("")
	await p.frames(2)
	for attempt in 3:
		await _click_land(from)
		await p.frames(3)
		if gs.selected == from:
			break
		p.log("the click on %s selected '%s' (try %d; hovered %s)" % [from, gs.selected, attempt + 1, str(vp.gui_get_hovered_control())])
		gs.select("")
		await p.frames(10)
	for attempt in 3:
		await _click_land(to)
		await p.frames(6)
		if s.packet_index(from, to) >= 0:
			break
		p.log("the click on %s didn't order the attack (try %d: selected '%s', hovered %s)" % [to, attempt + 1, gs.selected, str(vp.gui_get_hovered_control())])
		gs.select("")
		await p.frames(10)
		await _click_land(from)
		await p.frames(3)


func _ok_card() -> void:
	var card: Control = gs.order_card
	if not card.visible:
		return
	var ok: Button = _button(card, "OK")
	if ok != null:
		await _click_at(ok.get_global_rect().get_center())
	else:
		gs.order_done()
	await p.frames(4)


func _shows(key: String) -> bool:
	for it in gs.bar._items:
		if str(it.get("key", "")) == key:
			return true
	return lessons.has(key)


var _texts := {}


func _said(key: String) -> String:
	for it in gs.bar._items:
		if str(it.get("key", "")) == key:
			_texts[key] = str(it.get("text", ""))
	return str(_texts.get(key, ""))


func _note_lessons() -> void:
	for it in gs.bar._items:
		var k: String = str(it.get("key", ""))
		if k.begins_with("t-"):
			_texts[k] = str(it.get("text", ""))
			if not lessons.has(k):
				lessons[k] = s.world.round if s.world else 0
				order.append(k)


var _early: Array = [] ## every line he read in rounds 1 and 2: the lessons, the bar, the report's film
var _early_seen := {}


func _note_words() -> void:
	if s == null or s.world == null:
		return
	var said: Array = []
	if s.world.round <= 2:
		for it in gs.bar._items:
			said.append(str(it.get("text", "")))
	if s.rounds_log.size() <= 2 and s.phase != Session.Phase.PLANNING:
		said.append(str(gs.bar._said))
		if gs.cinema.visible:
			said.append(str(gs.cinema._sub.text))
	for w in said:
		if w != "" and not _early_seen.has(w):
			_early_seen[w] = true
			_early.append(w)


func _drop(plate: String) -> int:
	## "That exchange cost you dear: 99% → 96%. ..." -> 3
	var m: RegExMatch = RegEx.create_from_string("(\\d+)% → (\\d+)%").search(plate)
	return int(m.get_string(1)) - int(m.get_string(2)) if m != null else 100


func _point(id: String) -> void:
	## the pointer onto a land, as a hand would move it (two moves, so the board hears it arrive)
	var b: Control = gs.board
	var pos: Vector2 = vp.get_final_transform() * (b.get_global_transform_with_canvas() * b.anchor(id))
	for at in [pos + Vector2(1, 0), pos]:
		var mv := InputEventMouseMotion.new()
		mv.position = at
		mv.global_position = at
		vp.push_input(mv)
		await p.frames(2)


func _no_tip_over(card: Control, what: String) -> void:
	## a land's tip never shows while a card is open (the pre-walk of 26 Nov: the Docks tip clipped under its land
	## card, the Mill tip over the order card)
	p.ok(card.visible and not gs._hover_tip.visible, "%s: the card is open, the pointer on a land, and no land's tip shows (card %s, tip %s)" % [what, str(card.visible), str(gs._hover_tip.visible)])


func _click_land(id: String) -> void:
	var b: Control = gs.board
	var pos: Vector2 = vp.get_final_transform() * (b.get_global_transform_with_canvas() * b.anchor(id))
	await _click_at(pos, false)


func _click_at(pos: Vector2, scaled: bool = true) -> void:
	if scaled:
		pos = vp.get_final_transform() * pos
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


func _button(root: Node, words: String) -> Button:
	if root == null:
		return null
	for c in root.find_children("*", "Button", true, false):
		var b: Button = c
		if b.is_visible_in_tree() and b.text.contains(words):
			return b
	return null


func snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = p.get_viewport().get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR") + "/" + name + ("_ignorer" if not follow else "") + ".png")
	p.log("shot " + name)
