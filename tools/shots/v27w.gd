## v2.7 the war's own screen (the war lane, docs/v27/war.md). Five things, each as facts, at 1440×900, at Large
## text (1252×783) and on a 1366×768 laptop:
##   1. a beaten commander's way on: the choice at once (watch on, see how it ends, a new war); watched at speed
##      the reports run by themselves with no battlefield; "to the end" runs the war out and the ending opens
##   2. the planning clock on the bar: a ring round the dial and its minutes under it, whenever a clock is set,
##      and a tick a second for its last ten
##   3. the seal's walk-in warning: a sheet that strips a border land a neighbour could walk into is stopped once,
##      the land named and shown, and sealed the second time
##   4. your orders on the table (Secret orders): the plate opens at the war's start, stays within reach, lights
##      its lands, shows how near you are; a rival's stay sealed; in hotseat each sees only their own
##   5. the crowns (Capital war): who holds which, how many it takes, and the warning when someone is one short
##   and (the gate's pre-walk) the roster in a duel or at three seats: a long name takes the room that's there
##   SHOT_DIR=/dir ./scripts/shot.sh v27w            PROBE_ARGS=--only=clock,seal to run some of them
extends RefCounted

const Session := preload("res://game/core/session.gd")
const MapLib := preload("res://engine/map.gd")
const Types := preload("res://engine/types.gd")
const Income := preload("res://engine/income.gd")
const SetupScreen := preload("res://game/ui/setup_screen.gd")
const Style := preload("res://game/core/style.gd")
const SealWarning := preload("res://game/ui/seal_warning.gd")
const Counsel := preload("res://game/core/counsel.gd")
const Facts := preload("res://game/ui/objective_facts.gd")
const ConfirmDialog := preload("res://game/ui/confirm.gd")
const OrdersPanel := preload("res://game/ui/orders_panel.gd")
const OddsSaid := preload("res://game/ui/odds_said.gd")

## [the window as the game gets it, its text size, a name]
const SCREENS := [
	[Vector2i(1440, 900), 1.0, "1440"],
	[Vector2i(1440, 900), 1.15, "1440 Large"],
	[Vector2i(1366, 705), 1.15, "laptop"], ## a 1366×768 screen, maximized under its title bar and taskbar, at Large
]

var p
var main: Control
var gs: Control
var s: Node
var _only: Array = []


func run(probe) -> void:
	p = probe
	for arg in OS.get_cmdline_user_args():
		if str(arg).begins_with("--only="):
			_only = Array(str(arg).trim_prefix("--only=").split(","))
	Settings.data["speed"] = "normal"
	Settings.data["battles"] = "off" ## (no battlefield: the probe walks the table, and its own battles needn't be thrown)
	Settings.data["tips"] = true
	Audio.tracing = true
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().min_size = Vector2i(200, 200)
	if _wants("first"):
		await _first()
	if _wants("orders"):
		await _orders()
	if _wants("hotseat"):
		await _hotseat()
	if _wants("crowns"):
		await _crowns()
	if _wants("crowndraft"):
		await _crown_draft()
	if _wants("roster"):
		await _roster()
	if _wants("seal"):
		await _seal()
	if _wants("clock"):
		await _clock()
	if _wants("fallen"):
		await _fallen()
	await _on(SCREENS[0])
	p.log("v27w probe done")


func _wants(part: String) -> bool:
	return _only.is_empty() or _only.has(part)


# ------------------------------------------------------------------ the review of Dad's first hour

func _first() -> void:
	## (1) his first claim is his capital, and the bar says so before he makes it
	await _settle()
	main.start_game({"map": "res://maps/known24.json", "seed": 281, "length": "standard", "timer": 0, "deal": "draft", "seats": SEATS4})
	s = main.session
	gs = main.current
	await _until(func(): return gs._seating_now(), 300)
	await _key(KEY_ESCAPE)
	await _until(func(): return gs._draft_state == "picking" and s.drafting() and s.is_human(s.draft_turn()) and not gs._claim_wait, 3000)
	await p.frames(10)
	var tally: Label = gs.bar.get("_tally")
	var sub: Label = gs.bar.get("_tally_sub")
	p.ok(tally.text == "Pick Dad's capital" and str(gs.bar.get("_hint")).contains("your capital"), "the claims: before his first claim the bar says it: \"%s\", \"%s\"" % [tally.text, gs.bar.get("_hint")])
	for sc in SCREENS:
		await _on(sc)
		await p.frames(4)
		var k: float = main.get_viewport().get_final_transform().get_scale().y
		p.ok(sub.text == str(gs.bar.get("_hint")) and sub.visible and sub.get_theme_font_size("font_size") * k >= 13.5 and tally.get_line_count() == 1,
			"the claims, %s: the capital's line in full at %.0f px, the tally on one line" % [sc[2], sub.get_theme_font_size("font_size") * k])
		await _snap("v27w_first_claim_%s" % _tag(sc))
	await _on(SCREENS[0])
	await _click(_chip(gs.bar, "Advisor's pick"))
	await _until(func(): return MapLib.player_territory_ids(s.world, "red").size() == 1, 120)
	await p.frames(6)
	var cap: String = s.world.players["red"].capital
	p.ok(cap != "" and _logged("%s is Dad's capital" % s.hex_name(cap)) == 1, "the claims: and as it's made, the dispatches say %s is his capital" % s.hex_name(cap))
	await _until(func(): return s.phase != Session.Phase.DRAFT or (s.is_human(s.draft_turn()) and not gs._claim_wait and gs._draft_state == "picking"), 1800)
	if s.phase == Session.Phase.DRAFT:
		await p.frames(4)
		p.ok(tally.text == "Dad's pick", "the claims: his second claim is a pick like any (\"%s\")" % tally.text)
	var guard := 0
	while s.phase == Session.Phase.DRAFT and guard < 6000:
		guard += 1
		if gs._draft_state == "picking" and s.drafting() and s.is_human(s.draft_turn()) and not gs._claim_wait:
			gs.draft_advise()
		await p.frames(1)
	## (2) recruits with no room: how many, and why, plainly
	await _until(func(): return s.phase == Session.Phase.OPENING and s.is_human(s.planner) and not gs._seating_now(), 2400)
	s.auto_deploy()
	s.lock()
	await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")), 900)
	gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 900)
	var mine: Array = Array(MapLib.player_territory_ids(s.world, "red"))
	for t in mine.slice(1):
		s.world.get_territory(str(t)).owner = "gold" ## (one land left, none of his beside it: room for one)
	s.clear_placements()
	s.auto_deploy()
	await p.frames(6)
	var cant: int = s.no_room()
	p.ok(cant >= 2 and tally.text == "1 placed · %d can't fit" % cant and str(gs.bar.get("_hint")) == "A land holds 1 recruit, plus 1 for each land of yours beside it." and tally.tooltip_text.contains("home when you seal"),
		"no room: the tally says it plainly: \"%s\", and why: \"%s\"" % [tally.text, gs.bar.get("_hint")])
	for sc in SCREENS:
		await _on(sc)
		await p.frames(4)
		var k2: float = main.get_viewport().get_final_transform().get_scale().y
		p.ok(sub.text == str(gs.bar.get("_hint")) and sub.visible and sub.get_theme_font_size("font_size") * k2 >= 13.5 and tally.get_line_count() == 1,
			"no room, %s: the reason in full at %.0f px, the count on one line at %.0f px" % [sc[2], sub.get_theme_font_size("font_size") * k2, 20.0 * k2])
		await _snap("v27w_first_noroom_%s" % _tag(sc))
	await _on(SCREENS[0])
	s.clear_placements()
	await p.frames(4)
	p.ok(tally.text == "0 of 1 placed" and str(gs.bar.get("_hint")).begins_with("%d can't fit: a land holds 1" % cant), "no room: before they're placed it says how many fit, and how many can't: \"%s\", \"%s\"" % [tally.text, gs.bar.get("_hint")])


# ------------------------------------------------------------------ 4. your orders on the table (Secret orders)

const SEATS4 := [
	{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
	{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"},
	{"id": "green", "name": "Governor Quill", "kind": "ai", "ai": "quill", "portrait": "quill"},
	{"id": "gold", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"}]


func _start(seed: int, victory: String, seats: Array) -> void:
	await _settle()
	main.start_game({"map": "res://maps/known24.json", "seed": seed, "length": "standard", "timer": 0, "deal": "random", "victory": victory, "seats": seats})
	s = main.session
	gs = main.current


func _give(pid: String, land: String, armies: int) -> void:
	## the board as the probe wants it: a land handed over, with men enough to keep it through a round
	var ts: Types.TerritoryState = s.world.get_territory(land)
	ts.owner = pid
	ts.armies = armies
	ts.garrison = 3


func _push(pid: String, until: Callable, spare: String) -> void:
	## hand a commander the lands his order wants (a count of lands: any, from the richest rival), never the spared
	## commander's, until `until` says so
	var guard := 0
	while not until.call() and guard < 40:
		guard += 1
		var o: Dictionary = Facts.orders(s, pid)
		var cand: Array = (o.get("lands", []) as Array).filter(func(t): return s.world.get_territory(str(t)).owner != pid and s.world.get_territory(str(t)).owner != spare)
		if cand.is_empty():
			for t in s.map.territory_ids():
				var ow: String = s.world.get_territory(str(t)).owner
				if ow != pid and ow != spare:
					cand.append(str(t))
			cand.sort_custom(func(a, b): return MapLib.player_territory_ids(s.world, s.world.get_territory(str(a)).owner).size() > MapLib.player_territory_ids(s.world, s.world.get_territory(str(b)).owner).size())
		if cand.is_empty():
			break
		_give(pid, str(cand[0]), 2)
	for t in MapLib.player_territory_ids(s.world, pid):
		var ts: Types.TerritoryState = s.world.get_territory(str(t))
		ts.armies = maxi(ts.armies, 2) ## (every land of his kept through the round: dug in deep, few to march)
		ts.garrison = maxi(ts.garrison, 3)
	s.changed.emit()


func _round() -> void:
	## Dad's sheet sealed as it stands (recruits placed, no attacks), the round fought and told, on to the next orders
	s.auto_deploy()
	if s.plan_step != "orders":
		s.begin_orders()
	s.lock()
	await _next_planning()


func _orders() -> void:
	## a real war of Secret orders: the orders dealt by the session (rules 24), the claims made by the engine
	await _start(278, "orders", SEATS4)
	var mine: Dictionary = Facts.orders(s, "red")
	await _until(func(): return gs._seating_now() or gs.objective.reveal != null, 300)
	if gs._seating_now():
		await _key(KEY_ESCAPE)
	await _until(func(): return gs.objective.reveal != null, 600)
	var rv: Control = gs.objective.reveal
	p.ok(rv != null and s.phase == Session.Phase.OPENING and s.placed_total() == 0 and gs._modal == rv and not mine.is_empty(),
		"the orders: the sealed order comes to the table as the deployment opens, before a man is placed (phase %d, %s)" % [s.phase, mine.get("title", "none")])
	if rv == null:
		return
	await p.secs(0.45)
	await _snap("v27w_orders_seal")
	await _until(func(): return rv.opened, 300)
	await p.frames(4)
	p.ok(_has_text(rv, str(mine["title"])) and _has_text(rv, str(mine["text"])) and _has_text(rv, "SEALED ORDERS") and _has_text(rv, "For Dad's eyes only"),
		"the orders: the seal cracks and it opens: %s, \"%s\"" % [mine["title"], mine["text"]])
	p.steady(true, 0.000001)
	for sc in SCREENS:
		await _on(sc)
		var vis: Rect2 = main.get_viewport().get_visible_rect()
		var k: float = main.get_viewport().get_final_transform().get_scale().y
		var go: Button = _button(rv, "To the table")
		p.ok(vis.encloses(rv.card.get_global_rect()) and go != null and go.size.y * k >= 30.0, "the orders, %s: the opened order on the screen, its button %.0f px tall" % [sc[2], go.size.y * k if go != null else 0.0])
		await _snap("v27w_orders_open_%s" % _tag(sc))
	await _on(SCREENS[0])
	p.steady(false)
	await _key(KEY_SPACE)
	await p.secs(0.25)
	await _snap("v27w_orders_flying")
	await _until(func(): return gs.objective.reveal == null, 300)
	await p.frames(4)
	var plate: Control = gs.objective.panel
	var lands: Array = mine.get("lands", [])
	p.ok(plate.visible and gs._modal == null and _has_text(plate, str(mine["title"])) and _has_text(plate, Facts.progress_words(s, mine)),
		"the orders: Space puts it on the table: the plate shows %s, %s" % [mine["title"], Facts.progress_words(s, mine)])
	p.ok(_lit_as(lands), "the orders: as it lands, its %d lands are lit on the map and the rest stand back" % lands.size())
	await p.secs(2.6)
	p.ok(gs.board.battle.is_empty() and gs.board.dimmed.is_empty(), "the orders: ...for a moment, then the map is the map again")
	var seals := 0
	for pid in gs.roster._rows.keys():
		var ui: Dictionary = gs.roster._rows[pid]
		if (ui["seal"] as Control).visible and (ui["panel"] as Control).tooltip_text.contains("sealed order"):
			seals += 1
	p.ok(seals == 4, "the orders: a wax seal on every commander's face in the roster, %d of 4, what it says unshown" % seals)
	## Varek brought near his order before the first orders open: the advisor says so, once, never what
	await _push("blue", func(): return Facts.close(Facts.orders(s, "blue")), "red")
	var his: Dictionary = Facts.orders(s, "blue")
	s.auto_deploy()
	s.lock()
	await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")), 900)
	gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 900)
	await p.frames(10)
	var page: Dictionary = {}
	for it in gs.bar.get("_items"):
		if str(it["key"]) == "close_blue":
			page = it
	var told: String = str(page.get("text", ""))
	p.ok(_logged("Grand Marshal Varek is close to something") == 1 and told.contains("close to something") and not told.contains(str(his.get("title", "?"))) and not told.contains(str(his.get("text", "?"))),
		"the orders: Varek at %d of %d: the advisor says he is close, naming him, not his order: \"%s\"" % [int(his.get("done", 0)), int(his.get("of", 0)), told])
	## a look: the order whole, its lands lit; a click keeps it open
	for sc in SCREENS:
		await _on(sc)
		await _hover(plate.get_global_rect().get_center())
		await p.frames(4)
		var vis2: Rect2 = main.get_viewport().get_visible_rect()
		var r: Rect2 = plate.get_global_rect()
		var bar_top: float = (gs.bar as Control).get_global_rect().position.y
		p.ok(_has_text(plate, str(mine["text"])) and _lit_as(lands) and vis2.encloses(r) and r.end.y < bar_top and _clear_of_roster(r),
			"the orders, %s: a look at the plate shows the whole order and lights its lands; the plate on the screen, clear of the bar and the roster" % sc[2])
		await _snap("v27w_orders_look_%s" % _tag(sc))
	await _on(SCREENS[0])
	await _hover(plate.get_global_rect().get_center())
	await _click(plate)
	await _hover(gs.board.get_global_rect().get_center() + Vector2(0, 60))
	await p.frames(4)
	var kept: bool = gs.objective.pinned and _lit_as(lands)
	await _click(plate)
	await _hover(gs.board.get_global_rect().get_center() + Vector2(0, 60))
	await p.frames(4)
	p.ok(kept and not gs.objective.pinned and gs.board.battle.is_empty(), "the orders: a click keeps it open, its lands lit, with the cursor gone; a second puts it away")
	## the battles don't run ahead of themselves on the plate; the next orders show the gain
	for t in MapLib.player_territory_ids(s.world, "red"):
		s.world.get_territory(str(t)).garrison = 3 ## (his lands dug in: the round takes nothing of his order back)
	var d0: int = int(Facts.orders(s, "red")["done"])
	var take: String = ""
	for t in lands:
		if s.world.get_territory(str(t)).owner != "red" and s.world.get_territory(str(t)).owner != "blue":
			take = str(t)
	s.auto_deploy()
	s.begin_orders()
	s.lock()
	await _until(func(): return s.phase == Session.Phase.CINEMA, 900)
	_give("red", take, 14)
	s.changed.emit()
	await p.frames(4)
	p.ok(int(gs.objective.shown_order["done"]) == d0 and int(Facts.orders(s, "red")["done"]) >= d0 + 1, "the orders: while the battles are told the plate keeps the order as it stood (%d), not as the round ends" % d0)
	gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.RECAP, 600)
	await p.frames(6)
	gs.recap.continue_pressed.emit()
	await _until(func(): return s.phase == Session.Phase.MANEUVER or s.phase == Session.Phase.PLANNING, 900)
	if s.phase == Session.Phase.MANEUVER:
		s.lock()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 900)
	await p.frames(6)
	var gain := false
	for c in gs.get_children():
		if c is Label and (c as Label).text.begins_with("+"):
			gain = true
	var now: int = int(gs.objective.shown_order["done"])
	p.ok(now > d0 and gain, "the orders: the next orders show the gain, the bar moving on (%d to %d) and a +%d rising off it" % [d0, now, now - d0])
	await _snap("v27w_orders_gain")
	p.ok(_logged("close to something") == 1, "the orders: the rival close to something was said once, not again")
	await _claims()


func _claims() -> void:
	## THE CLAIM, made by the engine: Varek's order done as a round ends; told, revealed, then broken. Then Dad's own,
	## held a round: the war is his
	await p.secs(4.5)
	await _push("blue", func(): return bool(Facts.orders(s, "blue").get("complete", false)), "red")
	s.auto_deploy()
	if s.plan_step != "orders":
		s.begin_orders()
	s.lock()
	await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")), 900)
	await p.frames(4)
	p.ok(Facts.claimants(s) == ["blue"] and not gs.objective.claim_panel.visible, "the claim: made as the round ended, and not shown while that round's battles are told (claimants %s)" % str(Facts.claimants(s)))
	gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.RECAP, 600)
	await p.frames(30)
	await _snap("v27w_claimround_1_report")
	p.ok(_label_with(gs.objective.claim_panel, "Break it next round") and not _label_with(gs.objective.claim_panel, "this round"),
		"the claim, at the round's report: the revealed order under it says \"next round\", as the report does")
	gs.recap.continue_pressed.emit()
	await _until(func(): return s.phase == Session.Phase.MANEUVER or s.phase == Session.Phase.PLANNING, 900)
	if s.phase == Session.Phase.MANEUVER:
		s.lock()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 900)
	var his: Dictionary = Facts.orders(s, "blue")
	await p.secs(0.5)
	await _snap("v27w_claimround_2_orders_open")
	p.ok(_stage_banner("BREAK THE CLAIM") and not gs.objective.claim_panel.get_global_rect().intersects(_stage_banner_rect()) and not gs.objective.panel.get_global_rect().intersects(_stage_banner_rect()),
		"the claim: as the next orders open the stage's banner says it, BREAK THE CLAIM (the voices lane's), clear of both plates")
	await p.secs(BANNER_WAIT)
	await _snap("v27w_claimround_3_orders_later")
	p.ok(_crown_banner() == null and not gs.objective.banner_said.has("claim") and gs.objective.stage_said.has("claim") and _logged("Grand Marshal Varek claims the war: break it this round.") == 1,
		"the claim: said once: this plate raises no banner of its own after it, and the dispatches keep the record")
	var cp: Control = gs.objective.claim_panel
	var brk: String = Facts.breaks(s, "blue", his)
	p.ok(cp.visible and _has_text(cp, "VAREK CLAIMS THE WAR") and _has_text(cp, str(his.get("title", "?"))) and _has_text(cp, str(his.get("text", "?"))) and _label_with(cp, brk.substr(1)),
		"the claim: under your order, his, revealed to the table: %s, \"%s\", and what breaks it: \"%s\"" % [his.get("title", ""), his.get("text", ""), brk])
	var top: Dictionary = (gs.bar.get("_items") as Array)[0]
	p.ok(str(top.get("key", "")) == "claim_blue" and int(top.get("rank", 0)) == 99, "the claim: the advisor's first page: \"%s\"" % top.get("text", ""))
	## (the gate's pre-walk: "…now we know it: Hold 12 lands as a round ends. Take 2 lands from Grand Marshal Varek." read
	## as two orders to us) his order quoted as his, then the one thing for us to do, once
	var page: String = str(top.get("text", ""))
	var quoted: String = "\"%s\"" % str(his.get("text", "?"))
	var to_do: String = "To break it, %s this round" % Facts.to_break(s, "blue", his, "Varek")
	p.ok(page.begins_with("Grand Marshal Varek's sealed order is done") and page.contains(quoted) and page.contains(to_do) and page.find(quoted) < page.find(to_do)
		and page.count("To break it") == 1 and page.count("Take ") == 0,
		"the claim's page: his order in quotes as his, then one thing to do: \"%s\"" % page)
	p.steady(true, 0.000001)
	for sc in SCREENS:
		await _on(sc)
		var vis: Rect2 = main.get_viewport().get_visible_rect()
		var r: Rect2 = cp.get_global_rect()
		var bar_top: float = (gs.bar as Control).get_global_rect().position.y
		p.ok(vis.encloses(r) and r.end.y < bar_top and _clear_of_roster(r) and not r.intersects(gs.objective.panel.get_global_rect()),
			"the claim, %s: the revealed order on the screen, under your plate, clear of the bar and the roster" % sc[2])
		var said: Label = gs.bar.get("_counsel")
		p.ok(said.text == page and said.is_visible_in_tree(), "the claim's page, %s: in full on the bar (%d px)" % [sc[2], int(said.get_theme_font_size("font_size") * main.get_viewport().get_final_transform().get_scale().y)])
		await _snap("v27w_claim_%s" % _tag(sc))
	await _on(SCREENS[0])
	p.steady(false)
	await _hover(cp.get_global_rect().get_center())
	await p.frames(4)
	var lit: int = gs.board.battle.size()
	await _hover(Vector2(700, 500))
	p.ok(lit > 0, "the claim: a look at it lights the lands that break it (%d)" % lit)
	## broken: Oren takes lands from him this round
	var k: int = int(MapLib.player_territory_ids(s.world, "blue").size() - int(his.get("of", 0)) + 3)
	for t in Array(MapLib.player_territory_ids(s.world, "blue")).slice(0, k):
		_give("gold", str(t), 6)
	s.changed.emit()
	await _round()
	await p.secs(BANNER_AFTER_PROBE)
	var broken_told: int = gs.objective.stage_said.count("broken") + gs.objective.banner_said.count("broken")
	p.ok(broken_told == 1 and Facts.claimants(s).is_empty() and not gs.objective.claim_panel.visible and _logged("claim is broken") <= 1,
		"the claim broken: told once (%s), and his revealed order leaves the table" % ("by the stage: the advisor's relief in the report" if gs.objective.stage_said.has("broken") else "by this plate's banner, the stage having said nothing"))
	await _snap("v27w_claim_broken")
	## Dad's own: his order done as the round ends, then held through the next
	await p.secs(4.5)
	await _push("red", func(): return bool(Facts.orders(s, "red").get("complete", false)), "")
	for t in MapLib.player_territory_ids(s.world, "red"):
		_give("red", str(t), 30) ## (Dad never attacks here: men enough that recruits can't knock his claim over)
	await _round()
	await p.secs(0.5)
	var stage_ours: bool = _stage_banner("HOLD YOUR ORDERS")
	await _snap("v27w_claim_ours")
	await p.secs(BANNER_WAIT)
	var top2: Dictionary = (gs.bar.get("_items") as Array)[0]
	p.ok(Facts.claimants(s).has("red") and stage_ours and _crown_banner() == null and _has_text(gs.objective.panel, "YOUR CLAIM STANDS") and str(top2.get("key", "")) == "claim_ours",
		"our claim: the stage's HOLD YOUR ORDERS, said once; YOUR CLAIM STANDS on the plate, and the advisor: \"%s\"" % top2.get("text", ""))
	for t in MapLib.player_territory_ids(s.world, "red"):
		_give("red", str(t), 30)
	s.auto_deploy()
	if s.plan_step != "orders":
		s.begin_orders()
	s.lock()
	await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")), 900)
	gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.RECAP, 600)
	await p.frames(6)
	gs.recap.continue_pressed.emit()
	await _until(func(): return s.phase == Session.Phase.GAME_OVER, 900)
	await p.frames(4) ## (the plates hear of the ending on their next frame)
	var out: Dictionary = s.outcome()
	p.ok(s.phase == Session.Phase.GAME_OVER and str(out.get("how", "")) == "orders" and str(out.get("winner", "")) == "red" and not gs.objective.panel.visible and not gs.objective.claim_panel.visible,
		"our claim held a round: the war is %s by orders (%s), and the plates give way to the ending (%s, %s)" % [Style_owns(s.name_of(str(out.get("winner", "")))), str(out.get("how", "")), gs.objective.panel.visible, gs.objective.claim_panel.visible])


func _label_with(root: Variant, words: String) -> bool:
	## a label under root whose words hold these
	if root == null or not is_instance_valid(root):
		return false
	for c in (root as Node).find_children("*", "Label", true, false):
		if (c as Label).text.contains(words):
			return true
	return false


func _clear_of_roster(r: Rect2) -> bool:
	for pid in gs.roster._rows.keys():
		if ((gs.roster._rows[pid]["panel"]) as Control).get_global_rect().intersects(r):
			return false
	return true


func _lit_as(lands: Array) -> bool:
	## the map shows these lands lit and the rest standing back
	if lands.is_empty():
		return false
	for t in lands:
		if not gs.board.battle.has(str(t)) or gs.board.dimmed.has(str(t)):
			return false
	return gs.board.dimmed.size() == s.map.territory_ids().size() - lands.size()


func _visible_text(words: String) -> bool:
	## these words anywhere on the game screen that can be seen
	for c in gs.find_children("*", "Label", true, false):
		if (c as Label).is_visible_in_tree() and (c as Label).text.contains(words) and (c as CanvasItem).modulate.a > 0.05:
			return true
	return false


func _hotseat() -> void:
	## two commanders at one computer, each with the order the session dealt: each sees only their own, on their own turn
	var seats: Array = [SEATS4[0], {"id": "green", "name": "Mum", "kind": "human", "ai": "", "portrait": "player"}, SEATS4[1]]
	await _start(279, "orders", seats)
	var dad: Dictionary = Facts.orders(s, "red")
	var mum: Dictionary = Facts.orders(s, "green")
	p.ok(not dad.is_empty() and not mum.is_empty() and str(dad.get("text", "")) != str(mum.get("text", "")), "hotseat: each commander dealt an order of their own (%s; %s)" % [dad.get("title", ""), mum.get("title", "")])
	if dad.is_empty() or mum.is_empty():
		return
	await _until(func(): return s.phase == Session.Phase.PASS, 300)
	await p.frames(10)
	p.ok(s.phase == Session.Phase.PASS and not gs.objective.panel.visible and gs.objective.reveal == null and not _visible_text(str(dad["text"])) and not _visible_text(str(mum["text"])),
		"hotseat: on the pass screen no order is shown, nor opened")
	for turn in [["Dad", dad, mum], ["Mum", mum, dad]]:
		await _click(_button(gs._cover, "I'm %s" % turn[0]))
		await _until(func(): return gs._seating_now() or gs.objective.reveal != null, 300)
		if gs._seating_now():
			await _key(KEY_ESCAPE)
		await _until(func(): return gs.objective.reveal != null and gs.objective.reveal.opened, 600)
		var rv: Control = gs.objective.reveal
		var own: Dictionary = turn[1]
		var other: Dictionary = turn[2]
		p.ok(rv != null and _has_text(rv, str(own["title"])) and _has_text(rv, "For %s's eyes only" % turn[0]) and not _visible_text(str(other["text"])),
			"hotseat: %s turn opens %s own order (%s), and the other's is nowhere on the screen" % [Style_owns(turn[0]), turn[0] + "'s", own["title"]])
		await _snap("v27w_hotseat_%s" % str(turn[0]).to_lower())
		await _key(KEY_SPACE)
		await _until(func(): return gs.objective.reveal == null, 300)
		await p.frames(4)
		await _hover(gs.objective.panel.get_global_rect().get_center())
		await p.frames(3)
		p.ok(gs.objective.panel.visible and _has_text(gs.objective.panel, str(own["text"])) and not _visible_text(str(other["text"])),
			"hotseat: on %s turn the plate holds %s own, the other's unseen" % [Style_owns(turn[0]), turn[0] + "'s"])
		await _hover(Vector2(700, 500))
		s.auto_deploy()
		gs.try_seal()
		await _until(func(): return s.phase != Session.Phase.OPENING, 300)
		await p.frames(6)
		p.ok(not gs.objective.panel.visible and not _visible_text(str(own["text"])), "hotseat: once %s seals, the order goes from the screen (phase %d)" % [turn[0], s.phase])


# ------------------------------------------------------------------ 5. the crowns (a Capital war)

func _crowns() -> void:
	await _start(280, "capitals", SEATS4)
	await _until(func(): return gs._seating_now() or s.phase == Session.Phase.PLANNING, 300)
	if gs._seating_now():
		await _key(KEY_ESCAPE)
	await _until(func(): return s.phase == Session.Phase.OPENING and s.is_human(s.planner) and not gs._seating_now(), 600)
	await p.frames(6)
	p.ok(gs.objective.panel.visible and _label_with(gs.objective.panel, "Every crown is shown when the deployment is sealed") and gs.objective.shown_crowns.is_empty() and s.capital_choosable(),
		"the crowns: at deployment none stands yet, and the plate says each names his own unseen, and when they're shown")
	s.auto_deploy()
	s.lock()
	await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")), 900)
	gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 900)
	await p.frames(10)
	var cr: Array = Facts.crowns(s)
	var n: int = Facts.need(s)
	var plate: Control = gs.objective.panel
	var rows: Array = (gs.objective.get("_rows") as Node).get_children() if gs.objective.get("_rows") != null else []
	var named := true
	for c in cr:
		named = named and _has_text(plate, s.hex_name(str(c["land"])))
	p.ok(plate.visible and cr.size() == 4 and n == 3 and rows.size() == 4 and named and _has_text(plate, "THE CROWNS · 3 TO WIN"),
		"the crowns: on the table from the first orders: four crowns by their lands, whose, who holds them, and 3 win (%s)" % ", ".join(cr.map(func(c): return "%s (%s)" % [s.hex_name(str(c["land"])), s.name_of(str(c["holder"]))])))
	for sc in SCREENS:
		await _on(sc)
		await _crowns_held("the crowns, %s" % sc[2])
		await _snap("v27w_crowns_%s" % _tag(sc))
	await _on(SCREENS[0])
	var first: Control = rows[0]
	await _hover(first.get_global_rect().get_center())
	await p.frames(3)
	p.ok(_lit_as([str(first.get_meta("land"))]), "the crowns: a crown pointed at lights its land (%s)" % s.hex_name(str(first.get_meta("land"))))
	await _hover(Vector2(700, 500))
	var land_of := {}
	for c in cr:
		land_of[str(c["founder"])] = str(c["land"])
	## round 1 is fought; Varek is made to hold Quill's crown as the report ends: one crown short
	s.auto_deploy()
	s.begin_orders()
	s.lock()
	await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")), 900)
	gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.RECAP, 600)
	for pid in land_of.keys():
		_give(str(pid), str(land_of[pid]), 14) ## (every crown back with its founder)
	_give("blue", land_of["green"], 30)
	_give("blue", land_of["blue"], 30)
	s.changed.emit()
	await p.frames(6)
	p.ok(gs.objective.short == ["blue"] and _has_text(plate, "ONE CROWN FROM VICTORY") and _visible_text("Varek holds 2 of the 3"),
		"the crowns: Varek holds 2 of the 3: the plate turns crimson, ONE CROWN FROM VICTORY, and says who")
	gs.recap.continue_pressed.emit()
	await _until(func(): return s.phase == Session.Phase.MANEUVER or s.phase == Session.Phase.PLANNING, 900)
	if s.phase == Session.Phase.MANEUVER:
		s.lock()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 900)
	var t0: int = Time.get_ticks_msec()
	await _until(func(): return _crown_banner() != null, 600)
	var banner: Control = _crown_banner()
	p.ok(banner != null and str(banner.get_meta("crown_banner")) == "short" and _has_text(banner, "ONE CROWN FROM VICTORY"),
		"the crowns: as the next orders open, ONE CROWN FROM VICTORY crosses the map in crimson %.1f s in (after the phase's own)" % (float(Time.get_ticks_msec() - t0) / 1000.0))
	await p.secs(0.45)
	var top: Dictionary = (gs.bar.get("_items") as Array)[0]
	p.ok(str(top.get("key", "")) == "crowns_blue" and str(top.get("text", "")).contains(s.hex_name(land_of["green"])), "the crowns: and it's the advisor's first page: \"%s\"" % top.get("text", ""))
	await _snap("v27w_crowns_short")
	## a third crown as round 2 ends: the engine's claim
	await p.secs(4.5)
	_give("blue", land_of["gold"], 30)
	_give("blue", land_of["green"], 30)
	_give("blue", land_of["blue"], 30)
	s.changed.emit()
	s.auto_deploy()
	s.begin_orders()
	s.lock()
	await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")), 900)
	await p.frames(4)
	p.ok(not Facts.crown_claim(s).is_empty() and gs.objective.claim.is_empty() and not _has_text(plate, "VAREK CLAIMS THE CROWNS"),
		"the claim: Varek's three crowns make his claim as the round ends, and the plate keeps it for when the report is done")
	gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.RECAP, 600)
	await p.frames(30)
	await _snap("v27w_crownround_1_report")
	p.ok(_label_with(gs.objective.panel, "next round") and not _label_with(gs.objective.panel, "this round"),
		"the claim on the crowns, at the round's report: the plate says \"next round\", as the report does")
	gs.recap.continue_pressed.emit()
	await _until(func(): return s.phase == Session.Phase.MANEUVER or s.phase == Session.Phase.PLANNING, 900)
	if s.phase == Session.Phase.MANEUVER:
		s.lock()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 900)
	await p.secs(0.5)
	await _snap("v27w_crownround_2_orders_open")
	var claimed_rows: int = (gs.objective.get("_rows") as Node).get_children().filter(func(r): return bool((r as Node).get_meta("claimed", false))).size()
	p.ok(_stage_banner("BREAK THE CLAIM") and not plate.get_global_rect().intersects(_stage_banner_rect()) and _has_text(plate, "VAREK CLAIMS THE CROWNS") and claimed_rows == 3,
		"the claim: the stage's BREAK THE CLAIM as the orders open, clear of the plate; on the plate VAREK CLAIMS THE CROWNS, his three crowns marked to take back")
	await p.secs(BANNER_WAIT)
	await _snap("v27w_crownround_3_orders_later")
	p.ok(_crown_banner() == null and not gs.objective.banner_said.has("claim") and _logged("Grand Marshal Varek claims the crowns: take one back this round.") == 1,
		"the claim: said once: no second banner from this plate, the dispatches keep the record")
	var top2: Dictionary = (gs.bar.get("_items") as Array)[0]
	p.ok(str(top2.get("key", "")) == "claim_blue" and int(top2.get("rank", 0)) == 99, "the claim: the advisor's first page: \"%s\"" % top2.get("text", ""))
	var page2: String = str(top2.get("text", ""))
	p.ok(page2.begins_with("Grand Marshal Varek has claimed the war with 3 crowns: ") and page2.count("To break it, take one of them back this round") == 1 and page2.count("Take ") == 0,
		"the claim's page: what he has, then one thing to do: \"%s\"" % page2)
	p.steady(true, 0.000001)
	for sc in SCREENS:
		await _on(sc)
		await _crowns_held("the claim on the crowns, %s" % sc[2])
		await _snap("v27w_crowns_claim_%s" % _tag(sc))
	await _on(SCREENS[0])
	p.steady(false)
	## broken: Oren's crown taken back as round 3 ends
	_give("gold", land_of["gold"], 40)
	s.changed.emit()
	await _round()
	await p.secs(BANNER_AFTER_PROBE)
	var told: int = gs.objective.stage_said.count("broken") + gs.objective.banner_said.count("broken")
	p.ok(told == 1 and Facts.crown_claim(s).is_empty() and not _has_text(plate, "VAREK CLAIMS THE CROWNS"),
		"the claim broken: told once (%s), and the plate stands down" % ("by the stage" if gs.objective.stage_said.has("broken") else "by this plate's banner"))
	await _snap("v27w_crowns_broken")
	## ours: one crown short, and the advisor says which crown is nearest
	for pid in land_of.keys():
		s.world.get_territory(str(land_of[pid])).owner = str(pid)
	s.world.get_territory(land_of["green"]).owner = "red"
	gs.objective._sig = ""
	var add: Array = gs.objective.with_counsel([])
	p.ok(not add.is_empty() and str(add[0]["key"]) == "crowns_ours" and str(add[0]["text"]).begins_with("We hold 2 of the 3 crowns that win"), "the crowns: and when it's ours: \"%s\"" % (add[0]["text"] if not add.is_empty() else ""))


func _crown_draft() -> void:
	## a Capital war with the lands claimed in turn: no capital is claimed with them (each commander names his at
	## deployment, sealed and all at once), and neither the bar nor the plate says otherwise
	await _settle()
	main.start_game({"map": "res://maps/known24.json", "seed": 282, "length": "standard", "timer": 0, "deal": "draft", "victory": "capitals", "seats": SEATS4})
	s = main.session
	gs = main.current
	await _until(func(): return gs._seating_now(), 300)
	await _key(KEY_ESCAPE)
	await _until(func(): return gs._draft_state == "picking" and s.drafting() and s.is_human(s.draft_turn()) and not gs._claim_wait, 3000)
	await p.frames(10)
	var tally: Label = gs.bar.get("_tally")
	var sub: Label = gs.bar.get("_tally_sub")
	var plate: Control = gs.objective.panel
	p.ok(Facts.crowns_at_deployment(s) and tally.text == "Dad's pick" and str(gs.bar.get("_hint")) == "No capital yet: each is named at deployment, sealed." and not _visible_text("Pick Dad's capital"),
		"crowns drafted: before his first claim the bar says no capital is claimed: \"%s\", \"%s\"" % [tally.text, gs.bar.get("_hint")])
	p.ok(plate.visible and _label_with(plate, "No capital is claimed with the lands") and gs.objective.shown_crowns.is_empty() and gs.objective.get("_rows") == null,
		"crowns drafted: the crowns' plate says the same while the lands are claimed, and shows no crown")
	for sc in SCREENS:
		await _on(sc)
		await p.frames(4)
		var r: Rect2 = plate.get_global_rect()
		var vis: Rect2 = main.get_viewport().get_visible_rect()
		var k: float = main.get_viewport().get_final_transform().get_scale().y
		p.ok(vis.encloses(r) and _clear_of_roster(r) and r.end.y < gs.bar.get_global_rect().position.y and sub.text == str(gs.bar.get("_hint")) and sub.get_theme_font_size("font_size") * k >= 13.5,
			"crowns drafted, %s: the plate on the screen, clear of the roster and the bar; the bar's line in full" % sc[2])
		await _snap("v27w_crowndraft_%s" % _tag(sc))
	await _on(SCREENS[0])
	await _click(_chip(gs.bar, "Advisor's pick"))
	await _until(func(): return MapLib.player_territory_ids(s.world, "red").size() == 1, 120)
	await p.frames(6)
	p.ok(s.world.players["red"].capital == "" and _logged("is Dad's capital") == 0 and not _visible_text("CAPITAL"),
		"crowns drafted: his first claim is a land like any: no capital, and nothing says it is one")
	var guard := 0
	while s.phase == Session.Phase.DRAFT and guard < 6000:
		guard += 1
		if gs._draft_state == "picking" and s.drafting() and s.is_human(s.draft_turn()) and not gs._claim_wait:
			gs.draft_advise()
		await p.frames(1)
	await _until(func(): return s.phase == Session.Phase.OPENING and s.is_human(s.planner) and not gs._seating_now(), 2400)
	await p.frames(10)
	var none_yet := true
	for seat in s.seats:
		none_yet = none_yet and s.world.players[str(seat["id"])].capital == ""
	var br: Rect2 = _stage_banner_rect()
	p.ok(none_yet and s.capital_choosable() and plate.visible and _label_with(plate, "Every crown is shown when the deployment is sealed") and (br == Rect2() or not br.intersects(plate.get_global_rect())),
		"crowns drafted: at deployment no crown stands; he names his, and the plate says the others name theirs unseen")
	await _snap("v27w_crowndraft_deploy")
	s.auto_deploy()
	s.lock()
	await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")), 900)
	gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 900)
	await p.frames(10)
	var cr: Array = Facts.crowns(s)
	var founders: Array = cr.map(func(c): return str(c["founder"]))
	p.ok(cr.size() == 4 and founders.has("red") and founders.has("blue") and founders.has("green") and founders.has("gold") and _has_text(plate, "THE CROWNS · %d TO WIN" % Facts.need(s)) and not _label_with(plate, "deployment"),
		"crowns drafted: sealed, the four crowns stand on the plate, one each (%s)" % ", ".join(cr.map(func(c): return "%s (%s)" % [s.hex_name(str(c["land"])), s.name_of(str(c["founder"]))])))
	await _snap("v27w_crowndraft_round1")


func _roster() -> void:
	## (the gate's pre-walk) a duel cut "Grand Marsha…" with half the strip empty: with two or three commanders a long
	## name takes the room that's there, never past the round's plate
	var seats := [{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "human", "ai": "", "portrait": "varek"},
		{"id": "green", "name": "Viceroy Ysolde", "kind": "human", "ai": "", "portrait": "ysolde"}]
	for n in [2, 3]:
		await _settle()
		main.start_game({"map": "res://maps/known24.json", "seed": 283, "length": "standard", "timer": 0, "open_sheets": true, "deal": "random", "seats": seats.slice(0, n)})
		s = main.session
		gs = main.current
		await _until(func(): return gs._seating_now() or s.phase == Session.Phase.OPENING, 300)
		if gs._seating_now():
			await _key(KEY_ESCAPE)
		await _until(func(): return s.phase == Session.Phase.OPENING and not gs._seating_now() and gs.roster._rows.size() == n, 600)
		await p.frames(10)
		for sc in SCREENS:
			await _on(sc)
			await p.frames(6)
			var vis: Rect2 = main.get_viewport().get_visible_rect()
			var plate_end: float = (gs._plate_map.get_parent().get_parent() as Control).get_global_rect().end.x
			var rr: Rect2 = gs.roster.get_global_rect()
			var whole := true
			var trimmed: Array = []
			var shown: Array = []
			for pid in gs.roster._rows:
				var l: Label = gs.roster._rows[pid]["name"]
				var need: float = l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x
				shown.append("%s %d of %d px" % [l.text, int(l.size.x), int(need)])
				if l.size.x + 1.0 < need:
					whole = false
					trimmed.append(l.text)
			var clear: bool = rr.position.x >= plate_end + 8.0 and vis.encloses(rr)
			var full_room: bool = rr.position.x <= plate_end + gs.roster.ROOM_GAP + 2.0 ## (a name still cut only when the strip is used up)
			p.ok(clear and (whole if n == 2 else (whole or full_room)) and trimmed.size() <= (0 if n == 2 else 1),
				"the roster, %d commanders, %s: %s (%s), clear of the round's plate by %d px" % [n, sc[2], "every name whole" if whole else "the strip used to the plate", ", ".join(shown), int(rr.position.x - plate_end)])
			await _snap("v27w_roster%d_%s" % [n, _tag(sc)])
		await _on(SCREENS[0])


const BANNER_WAIT := 3.0 ## past the moment this plate's banner would cross (2.4 s into the orders)
const BANNER_AFTER_PROBE := 3.4


func _stage_banner(words: String) -> bool:
	## the game screen's own banner (the voices lane's stage puts a claim on it as the orders open) says these words
	var b: Variant = gs.get("_banner_node")
	return b != null and is_instance_valid(b) and _label_with(b, words)


func _stage_banner_rect() -> Rect2:
	var b: Variant = gs.get("_banner_node")
	if b == null or not is_instance_valid(b) or (b as Node).get_child_count() == 0:
		return Rect2()
	return ((b as Node).get_child(0) as Control).get_global_rect()


func _crown_banner() -> Control:
	for c in gs.get_children():
		if c.has_meta("crown_banner") and not c.is_queued_for_deletion():
			return c
	return null


func _crowns_held(step: String) -> void:
	var plate: Control = gs.objective.panel
	var vis: Rect2 = main.get_viewport().get_visible_rect()
	var k: float = main.get_viewport().get_final_transform().get_scale().y
	var r: Rect2 = plate.get_global_rect()
	var bar_top: float = (gs.bar as Control).get_global_rect().position.y
	var least := INF
	for row in (gs.objective.get("_rows") as Node).get_children():
		least = minf(least, (row as Control).size.y * k)
	p.ok(vis.encloses(r) and r.end.y < bar_top and _clear_of_roster(r) and least >= 24.0, "%s: the plate on the screen, clear of the bar and the roster, its rows %.0f px tall" % [step, least])


# ------------------------------------------------------------------ 3. the seal's walk-in warning

func _seal() -> void:
	await _war(276, 0)
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 600)
	s.auto_deploy()
	s.begin_orders()
	await p.frames(4)
	## a sheet that marches out of a border land with all but one, past a rival it doesn't march on
	var pick: Array = _stripping_order()
	if pick.is_empty():
		p.fail("the seal: no land of ours borders two rivals on this war (seed 276)")
		return
	var from: String = pick[0]
	var to: String = pick[1]
	## (the gate's pre-walk) the orders panel said "lock", and "toss-up" beside 70%, where the order card says "near
	## certain" and "likely": a land's own Attack chips now say the word of the number (OddsSaid), and never "lock"
	var op: Control = OrdersPanel.new()
	op.session = s
	op.gs = gs
	gs.add_child(op)
	op.visible = false
	gs.selected = from
	op.refresh()
	await p.frames(2)
	var chip_words: Array = _buttons(op).filter(func(b): return (b as Button).text.begins_with("Attack · ")).map(func(b): return (b as Button).text.trim_prefix("Attack · "))
	var want_words: Array = []
	for n in MapLib.neighbors(s.map, from):
		var mx: int = s.max_attack(from, str(n))
		if s.world.get_territory(str(n)).owner != s.planner and mx >= 1:
			want_words.append(OddsSaid.of(s.odds(mx, int(s.expected_defense(str(n))["now"]), str(n))))
	chip_words.sort()
	want_words.sort()
	p.ok(not chip_words.is_empty() and chip_words == want_words and not _says_word(op, "lock"),
		"the odds: %s Attack chips say the word of their number (%s), never \"lock\"" % [s.hex_name(from), ", ".join(chip_words)])
	gs.selected = ""
	op.queue_free()
	var err: String = s.set_attack(from, to, s.max_send(from))
	await p.frames(4)
	var found: Array = SealWarning.found(s)
	p.ok(err == "" and _lands_of(found).has(from), "the seal: %s marches on %s with all it can send, leaving %d; it's found as a walk-in (%s)" % [s.hex_name(from), s.hex_name(to), int(found[0]["left"]) if not found.is_empty() else -1, ", ".join(_lands_of(found).map(func(t): return s.hex_name(str(t))))])
	## the dial: the sheet waits, the land is ringed and named
	await _click(gs.bar.get("_dial"))
	await p.frames(10)
	var card: Variant = gs._modal
	var shown: bool = card != null and is_instance_valid(card) and (card as Node).has_meta("walkin")
	var first: Dictionary = found[0]
	var land: String = str(first["land"])
	var said: String = SealWarning.words(s, first)
	p.ok(shown and s.phase == Session.Phase.PLANNING and str((card as Node).get_meta("walkin")) == land, "the seal: the dial (SEAL) waits, and the walk-in is shown first: %s" % SealWarning.title(s, first))
	p.ok(_has_text(card, SealWarning.title(s, first)) and _has_text(card, said) and said.contains(s.hex_name(land)) and said.contains(s.name_of(str(first["by"]))),
		"the seal: the card names the land and who could take it: \"%s\"" % said)
	var lit0: Button = ConfirmDialog.lit_answer(card)
	p.ok(lit0 != null and lit0 == _button(card, "Go back"), "the seal: its safe answer is lit, Go back, so Enter takes it (Dad's readme: \"Enter: answer a question with the lit choice\")")
	var ring: bool = gs.board.battle.has(land) and gs.board.dimmed.size() >= s.map.territory_ids().size() - 2 and not gs.board.dimmed.has(land)
	## (v2.9.1, round 8: the column that could come is drawn as an open door, faint and dashed, "up to N?", not as an
	## order of his: board.doors, not a preview arrow)
	var arrow := false
	for o in gs.board.doors:
		if str(o.get("land", "")) == land and str(o.get("by", "")) == str(first["by"]):
			arrow = true
	p.ok(ring and arrow, "the seal: on the map, %s ringed, the rest standing back, and %s column that could come drawn as a door" % [s.hex_name(land), Style_owns(s.name_of(str(first["by"])))])
	for sc in SCREENS:
		await _on(sc)
		gs.place_popover(_card_of(card), land)
		await p.frames(3)
		var vis: Rect2 = main.get_viewport().get_visible_rect()
		var k: float = main.get_viewport().get_final_transform().get_scale().y
		var r: Rect2 = _card_of(card).get_global_rect()
		var anchor: Vector2 = gs.board.anchor(land)
		var bar_top: float = (gs.bar as Control).get_global_rect().position.y
		var least := INF
		for b in _buttons(card):
			least = minf(least, (b as Control).size.y * k)
		p.ok(vis.encloses(r) and r.end.y <= bar_top + 0.5 and not r.grow(-4.0).has_point(anchor) and least >= 30.0,
			"the seal, %s: the card on the screen, above the bar, beside the land and not over it, its buttons %.0f px tall" % [sc[2], least])
		await _snap("v27w_seal_%s" % _tag(sc))
	await _on(SCREENS[0])
	## the arrows move the light; Enter gives the lit answer: Go back, the sheet as it was; said once, so the next seal
	## goes through
	var back_b: Button = _button(card, "Go back")
	var anyway_b: Button = _button(card, "Seal anyway")
	if ConfirmDialog.lit_answer(card) != back_b:
		await _key(KEY_LEFT) ## (the pointer crossed a button while the screens changed: the light followed it)
	await _key(KEY_RIGHT)
	var moved: Button = ConfirmDialog.lit_answer(card)
	await _key(KEY_LEFT)
	var again: Button = ConfirmDialog.lit_answer(card)
	p.ok(moved == anyway_b and again == back_b, "the seal: the arrows move the light (Seal anyway, then Go back)")
	await _key(KEY_ENTER)
	await p.frames(6)
	p.ok(gs._modal == null and s.phase == Session.Phase.PLANNING and s.packet_index(from, to) >= 0 and not gs.board.battle.has(land),
		"the seal: Enter gives the lit answer, Go back: the sheet as it was, the map as the sheet has it")
	## the review drawer's word for this attack is the order card's word for it, at a strength where the old bands
	## (Combat.odds_word: a toss-up up to 75%, then "lock") would have said otherwise, where one exists
	var full_n: int = s.sheet().packets[s.packet_index(from, to)].strength
	var old_word := ""
	for k in range(1, full_n + 1):
		s.set_packet_strength(s.packet_index(from, to), k)
		var ok_k: Dictionary = s.odds_into(to, int(s.expected_defense(to)["now"]))
		if OddsSaid.of(ok_k) != str(ok_k["word"]):
			old_word = str(ok_k["word"])
			break
	if old_word == "":
		s.set_packet_strength(s.packet_index(from, to), full_n)
	gs.open_drawer()
	await p.frames(4)
	var panel_word := ""
	for l in gs.drawer.find_children("*", "Label", true, false):
		if str((l as Node).get_meta("odds_to", "")) == to:
			panel_word = (l as Label).text
	gs.order_card.show_for(from, to)
	await p.frames(4)
	var card_word: String = (gs.order_card.get("_odds_word") as Label).text.to_lower()
	p.ok(panel_word != "" and panel_word == card_word and panel_word == OddsSaid.of(s.odds_into(to, int(s.expected_defense(to)["now"]))) and not _says_word(gs.drawer, "lock"),
		"the odds: the orders panel's word for %s ➜ %s is the order card's (\"%s\", %d%%%s), and no row of it reads \"lock\"" % [s.hex_name(from), s.hex_name(to), panel_word,
			OddsSaid.pct(float(s.odds_into(to, int(s.expected_defense(to)["now"]))["p"])), (", where the old bands said \"%s\"" % old_word) if old_word != "" else ""])
	await _snap("v27w_odds_drawer")
	gs.drawer.visible = false
	gs.order_card.visible = false
	s.set_packet_strength(s.packet_index(from, to), full_n) ## (the sheet as the walk-in saw it)
	await p.frames(2)
	await _key(KEY_ESCAPE) ## (nothing up: Esc lets go of a land, or opens the menu)
	await p.frames(3)
	if gs._modal != null:
		await _key(KEY_ESCAPE)
		await p.frames(3)
	await _click(gs.bar.get("_dial"))
	await _until(func(): return s.phase != Session.Phase.PLANNING, 300)
	p.ok(s.phase != Session.Phase.PLANNING, "the seal: said once: the same sheet seals the second time (phase %d)" % s.phase)
	## a sheet with nothing left open seals at once
	await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")), 2400)
	gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.RECAP, 600)
	await p.frames(6)
	gs.recap.continue_pressed.emit()
	await _until(func(): return s.phase == Session.Phase.MANEUVER or s.phase == Session.Phase.PLANNING, 900)
	if s.phase == Session.Phase.MANEUVER:
		s.lock()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 900)
	s.auto_deploy()
	s.begin_orders()
	await p.frames(4)
	var open_now: Array = SealWarning.found(s)
	await _click(gs.bar.get("_dial"))
	await p.frames(6)
	p.ok(open_now.is_empty() and s.phase != Session.Phase.PLANNING and (gs._modal == null or not (gs._modal as Node).has_meta("walkin")),
		"the seal: a sheet that leaves nothing open seals at once, as it always did (phase %d)" % s.phase)
	## Seal anyway: in the next war, from the card
	await _war(276, 0)
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 600)
	s.auto_deploy()
	s.begin_orders()
	s.set_attack(from, to, s.max_send(from))
	await p.frames(4)
	await _click(gs.bar.get("_dial"))
	await p.frames(8)
	await _click(_button(gs._modal, "Seal anyway"))
	await _until(func(): return s.phase != Session.Phase.PLANNING, 300)
	p.ok(s.phase != Session.Phase.PLANNING and int((gs.get_meta(SealWarning.ANYWAY, {}) as Dictionary).get("red", 0)) == 1, "the seal: Seal anyway seals it, the walk-in and all (phase %d)" % s.phase)
	## the advisor's own plan (seed 278: his round-1 plan leaves Firth with one man). v2.9.1 (round 9, A: a
	## second-evening player took the plan, sealed, and lost Cairn with no word): the stop judges the sheet, whoever
	## wrote it. It used to stand aside for his columns as "his call"
	await _war(278, 0)
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 600)
	Counsel.adopt(s, Counsel.draft(s))
	s.begin_orders()
	await p.frames(4)
	var his: Array = SealWarning.found(s)
	p.log("the seal, his plan: phase %d, step %s, round %d, %d columns, %d of %d placed, modal %s, seating %s, intro %s" % [s.phase, s.plan_step, s.world.round, s.sheet().packets.size(),
		s.placed_total(), s.income_total(), str(gs._modal), gs._seating_now(), str(gs.intro.visible) if gs.intro != null else "-"])
	await _snap("v27w_seal_his_plan")
	await _click(gs.bar.get("_dial"))
	await p.frames(8)
	p.ok(not his.is_empty() and s.phase == Session.Phase.PLANNING and gs._modal != null and is_instance_valid(gs._modal) and (gs._modal as Node).has_meta("walkin"),
		"the seal: the advisor's plan, adopted, stops like any sheet that leaves %s open (phase %d)" % [", ".join(_lands_of(his).map(func(t): return s.hex_name(str(t)))), s.phase])
	## and a commander who has sealed anyway twice this war is told in the dispatches, and the seal goes
	await _war(276, 0)
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 600)
	s.auto_deploy()
	s.begin_orders()
	s.set_attack(from, to, s.max_send(from))
	gs.set_meta(SealWarning.ANYWAY, {"red": SealWarning.QUIET_AFTER})
	await p.frames(4)
	await _click(gs.bar.get("_dial"))
	await p.frames(8)
	p.ok(s.phase != Session.Phase.PLANNING and _logged("left open") == 1 and _logged(s.hex_name(from)) >= 1,
		"the seal: after sealing anyway twice in a war, the land is named in the dispatches and the seal goes (phase %d)" % s.phase)


func _next_planning() -> void:
	await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")), 2400)
	gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.RECAP, 600)
	await p.frames(6)
	gs.recap.continue_pressed.emit()
	await _until(func(): return s.phase == Session.Phase.MANEUVER or s.phase == Session.Phase.PLANNING, 900)
	if s.phase == Session.Phase.MANEUVER:
		s.lock()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 900)


func _stripping_order() -> Array:
	## [a land of ours, a rival beside it]: a land that borders two rivals' lands, marching on one of them
	for t in MapLib.player_territory_ids(s.world, s.planner):
		if s.max_send(str(t)) < 2:
			continue
		var foes: Array = []
		for n in MapLib.neighbors(s.map, str(t)):
			var o: String = s.world.get_territory(n).owner
			if o != s.planner and o != Types.UNOCCUPIED and o != Income.NEUTRAL_ID:
				foes.append(n)
		if foes.size() >= 2:
			return [str(t), str(foes[0])]
	return []


func _lands_of(found: Array) -> Array:
	return found.map(func(o): return str(o["land"]))


func _card_of(root: Variant) -> Control:
	for c in (root as Node).get_children():
		if c is PanelContainer:
			return c
	return root


func _has_text(root: Variant, words: String) -> bool:
	if root == null or not is_instance_valid(root):
		return false
	for c in (root as Node).find_children("*", "Label", true, false):
		if (c as Label).text == words:
			return true
	return false


# ------------------------------------------------------------------ 2. the planning clock on the bar

func _clock() -> void:
	## no clock set: nothing on the bar
	await _war(274, 0)
	var clock: Control = gs.bar.get("_clock")
	p.ok(clock != null and not clock.visible and gs.bar.clock_left() == 0.0, "the clock: a war with no planning clock shows none")
	## a 90-second clock: round the dial from the first second of the recruits, with the drawer closed
	await _war(275, 90)
	clock = gs.bar.get("_clock")
	if s.phase == Session.Phase.PLANNING:
		s.time_left = 90.0 ## (this window began before the clock was set: _war)
	await p.frames(4)
	p.ok(s.phase == Session.Phase.PLANNING and s.plan_step == "reinforce" and clock.visible and not gs.drawer.visible and float(s.time_left) > 80.0,
		"the clock: with a 90-second clock it's on the bar as the recruits open, the review drawer closed (%s)" % clock.words())
	s.time_left = 84.4
	await p.frames(3)
	for sc in SCREENS:
		await _on(sc)
		await _clock_held("the clock, %s at %s" % [sc[2], clock.words()], clock)
		await _snap("v27w_clock_%s" % _tag(sc))
	await _on(SCREENS[0])
	gs.begin_orders()
	await _until(func(): return s.plan_step == "orders", 120)
	s.time_left = 24.4
	await p.frames(4)
	p.ok(clock.visible and clock.ink().is_equal_approx(Style.WARN), "the clock: amber for its last half minute, in the orders too (%s)" % clock.words())
	await _clock_held("the clock, the orders at %s" % clock.words(), clock)
	await _snap("v27w_clock_amber")
	## the half minute is called once, and the last ten seconds tick
	s.time_left = 30.6
	await p.frames(2)
	var lines0: int = _logged("Half a minute")
	await p.secs(1.0)
	p.ok(_logged("Half a minute") == lines0 + 1, "the clock: the advisor's dispatches call the half minute, once")
	Audio.trace.clear()
	s.time_left = 11.4
	p.steady(true, 1.0 / 30.0)
	await p.frames(2)
	var shot := false
	var guard := 0
	while s.phase == Session.Phase.PLANNING and guard < 1200:
		guard += 1
		if not shot and float(s.time_left) < 6.9:
			shot = true
			p.ok(clock.ink().r > 0.9 and clock.ink().g < 0.4, "the clock: crimson for its last ten seconds (%s)" % clock.words())
			await _snap("v27w_clock_last_seconds")
		await p.frames(1)
	p.steady(false)
	var ticks := 0
	var found := true
	for t in Audio.trace:
		if str(t["kind"]) == "sfx" and str(t["name"]) == "tick":
			ticks += 1
			found = found and bool(t["ok"])
	p.ok(ticks == 10 and found, "the clock: its last ten seconds tick, one a second (%d ticks asked for, the sound on disk: %s)" % [ticks, found])
	await p.frames(4)
	p.ok(s.phase != Session.Phase.PLANNING and not clock.visible and _logged("The clock ran out") == 1, "the clock: at nothing the sheet seals itself, the clock goes, and the dispatches say why (phase %d)" % s.phase)
	## ...and it times the regroup's marches too
	await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")), 2400)
	gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.RECAP, 600)
	await p.frames(6)
	gs.recap.continue_pressed.emit()
	await _until(func(): return s.phase == Session.Phase.MANEUVER and s.is_human(s.planner), 900)
	await p.frames(6)
	p.ok(s.phase == Session.Phase.MANEUVER and clock.visible and float(s.time_left) > 80.0, "the clock: the regroup is timed too, and shows it (%s)" % clock.words())
	await _snap("v27w_clock_regroup")
	s.config["timer"] = 0
	s.time_left = 0.0


func _clock_held(step: String, clock: Control) -> void:
	## the ring and its plate on the screen and inside the bar's own strip, over no chip and no words but the dial
	var vis: Rect2 = main.get_viewport().get_visible_rect()
	var k: float = main.get_viewport().get_final_transform().get_scale().y
	var plate: Rect2 = Rect2(clock.global_position + clock.plate().position, clock.plate().size)
	var bar_r: Rect2 = (gs.bar as Control).get_global_rect()
	var bad: Array = []
	if not vis.encloses(clock.get_global_rect()):
		bad.append("the ring off the screen %s" % str(Rect2i(clock.get_global_rect())))
	if plate.end.y > bar_r.end.y or not vis.encloses(plate):
		bad.append("the plate off the bar %s" % str(Rect2i(plate)))
	for b in _buttons(gs.bar):
		if (b as Control).get_global_rect().intersects(clock.get_global_rect()):
			bad.append("over the chip '%s'" % (b as Button).text)
	for c in [gs.bar.get("_tally"), gs.bar.get("_tally_sub"), gs.bar.get("_tally_title")] + (gs.bar.get("_coins") as Array):
		if c != null and (c as Control).is_visible_in_tree() and (c as Control).get_global_rect().grow(-1.0).intersects(plate):
			bad.append("its plate over %s" % (c as Control).get_class())
	for z in gs.find_children("*", "Button", true, false):
		## (the zoom's buttons and the land's chip stand just above the dial)
		if not gs.bar.is_ancestor_of(z) and (z as Control).is_visible_in_tree() and _ring_touches(clock, (z as Control).get_global_rect()):
			bad.append("its ring over '%s'" % _name(z))
	p.ok(bad.is_empty() and plate.size.y * k >= 22.0, "%s: the ring whole, its minutes %.0f px tall on a plate inside the bar, over nothing but the dial (%s)" % [step, 20.0 * k, "none" if bad.is_empty() else "; ".join(bad)])


func _ring_touches(clock: Control, r: Rect2) -> bool:
	## does the ring (a circle round the dial) reach into this rect?
	var c: Vector2 = clock.global_position + Vector2(clock.size.x * 0.5, float(clock.RIM) + float(clock.dial_r))
	var near := Vector2(clampf(c.x, r.position.x, r.end.x), clampf(c.y, r.position.y, r.end.y))
	return near.distance_to(c) < float(clock.dial_r) + float(clock.RIM)


func _logged(words: String) -> int:
	var n := 0
	for l in gs.log_lines:
		if str(l[0]).contains(words):
			n += 1
	return n


# ------------------------------------------------------------------ 1. a beaten commander's way on

func _fallen() -> void:
	## war A: out in round 1, and "See how it ends" from the choice itself
	await _war(271, 0)
	await _fall("red", "blue")
	if not _choice_up():
		p.fail("the fallen: the choice never came up (phase %d, red alive %s)" % [s.phase, s.world.players["red"].alive])
		return
	var fell_round: int = s.world.round - 1
	p.ok(s.phase == Session.Phase.RECAP and s.winner == "", "the fallen: out at the end of round %d, the war not over, and the choice is up at once (over the round's report)" % fell_round)
	for sc in SCREENS:
		await _on(sc)
		var names: Array = []
		var held := true
		var vis: Rect2 = main.get_viewport().get_visible_rect()
		var k: float = main.get_viewport().get_final_transform().get_scale().y
		var least := INF
		for b in _buttons(gs.watch.get("_panel")):
			names.append(str((b as Button).get_meta("choice", (b as Button).text)))
			held = held and vis.encloses((b as Control).get_global_rect())
			least = minf(least, (b as Control).size.y * k)
		var lined: int = _buttons(gs.watch.get("_panel")).filter(func(b): return (b as Button).has_meta("name_label")).size()
		p.ok(names == ["Watch on", "See how it ends", "A new war"] and held and least >= 30.0 and lined == 3 and gs.watch.get("_panel").is_lit(0),
			"the fallen, %s: three ways on, each with a line of what it does, Watch on lit; all on the screen, the least %.0f px tall (%s)" % [sc[2], least, ", ".join(names)])
		await _snap("v27w_fallen_choice_%s" % _tag(sc))
	await _on(SCREENS[0])
	p.log("the fallen: '%s'" % gs.watch.still_standing(s))
	var t0: int = Time.get_ticks_msec()
	var r0: int = s.world.round
	await _click(_button(gs.watch.get("_panel"), "See how it ends"))
	await p.frames(3)
	p.ok(str(gs.watch.mode) == "lapse" and not gs.recap.visible and gs.watch.get("_lapse") != null, "See how it ends: the report goes, and the war runs on under TO THE END (%s)" % gs.watch.mode)
	await p.frames(4)
	await _snap("v27w_fallen_lapse")
	await _until(func(): return s.phase == Session.Phase.GAME_OVER, 6000)
	var secs: float = float(Time.get_ticks_msec() - t0) / 1000.0
	p.ok(s.phase == Session.Phase.GAME_OVER and s.winner != "", "See how it ends: %d rounds run out in %.0f s, and the war is %s (phase %d)" % [int(gs.watch.lapse_rounds), secs, Style_owns(s.name_of(s.winner)), s.phase])
	p.ok(s.world.round > r0 and s.rounds_log.size() == s.hashes.size() and s.hashes.size() >= int(gs.watch.lapse_rounds), "See how it ends: every round was resolved and kept as a watched one is (%d rounds logged, %d hashes)" % [s.rounds_log.size(), s.hashes.size()])
	await _until(func(): return gs.game_over.visible, 900)
	p.ok(gs.game_over.visible and gs.watch.get("_lapse") == null and s.phase_changed.is_connected(gs._on_phase) and not s.instant,
		"See how it ends: the ending opens, the plate is gone, and the screen follows the war again")
	await p.frames(20)
	await _snap("v27w_fallen_ending")
	## war B: "Watch on": the reports at speed, held, taken to the end from the plate; then a new war
	await _war(272, 0)
	await _fall("red", "blue")
	if not _choice_up():
		p.fail("the fallen (watching): the choice never came up")
		return
	await _click(_button(gs.watch.get("_panel"), "Watch on"))
	await p.frames(3)
	var plate: Control = gs.watch.get("_plate")
	p.ok(str(gs.watch.mode) == "watch" and plate != null and plate.visible and gs.recap.visible, "Watch on: the round's report stays to be read, and the watcher's plate is up (%s)" % gs.watch.mode)
	for sc in SCREENS:
		await _on(sc)
		var vis2: Rect2 = main.get_viewport().get_visible_rect()
		var k2: float = main.get_viewport().get_final_transform().get_scale().y
		var low := INF
		var on := true
		for b in _buttons(plate):
			low = minf(low, (b as Control).size.y * k2)
			on = on and vis2.encloses((b as Control).get_global_rect())
		var rp: Variant = gs.recap.get("_panel")
		var clear: bool = rp == null or not (rp as Control).get_global_rect().intersects(plate.get_global_rect())
		p.ok(on and low >= 30.0 and clear, "Watch on, %s: the plate's chips on the screen, %.0f px tall at least, clear of the round's report" % [sc[2], low])
		await _snap("v27w_watch_report_%s" % _tag(sc))
	await _on(SCREENS[0])
	## the report moves on by itself
	var left0: float = float(gs.watch.report_left)
	await _click(_chip(plate, "Hold"))
	await p.secs(1.0)
	p.ok(bool(gs.watch.held) and absf(float(gs.watch.report_left) - left0) < 0.3 and s.phase == Session.Phase.RECAP, "Watch on: ❚❚ Hold keeps the report (%.1f s left, as %.1f)" % [float(gs.watch.report_left), left0])
	await _click(_chip(plate, "Go on"))
	var round0: int = s.world.round
	await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")), 1800)
	p.ok(s.phase == Session.Phase.CINEMA and s.world.round > round0 - 1, "Watch on: ▶ Go on, and the report moves on by itself after its %d s: the next round's battles are told" % int(gs.watch.REPORT))
	## ...and the battles run at speed, on the map
	var beats: int = (gs.cinema.beats as Array).size()
	var c0: int = Time.get_ticks_msec()
	var opened := false
	var guard := 0
	while s.phase == Session.Phase.CINEMA and guard < 6000:
		guard += 1
		opened = opened or gs.theater.visible
		if guard == 40:
			await _snap("v27w_watch_battles")
		await p.frames(1)
	var took: float = float(Time.get_ticks_msec() - c0) / 1000.0
	## the normal pace's floor: the report's opening wait and each moment's own length (a fight's dice fall inside it;
	## a line being spoken can only add to it)
	var normal: float = 1.5
	for b in gs.cinema.beats:
		normal += Settings.battle_delay() * float((b as Dictionary).get("delay", 1.0))
	p.ok(s.phase == Session.Phase.RECAP and not opened and took < normal * 0.6, "Watch on: %d moments of the report told in %.0f s (%.0f s or more at the normal pace), no battlefield opened" % [beats, took, normal])
	plate = gs.watch.get("_plate")
	await _click(_chip(plate, "To the end"))
	await _until(func(): return s.phase == Session.Phase.GAME_OVER, 6000)
	p.ok(s.phase == Session.Phase.GAME_OVER and s.winner != "" and gs.watch.get("_plate") == null, "Watch on: To the end ▶▶ from the plate runs the war out (%d rounds), and the plate goes" % int(gs.watch.lapse_rounds))
	## war C: a new war from the choice
	await _war(273, 0)
	await _fall("red", "blue")
	if not _choice_up():
		p.fail("the fallen (a new war): the choice never came up")
		return
	await _key(KEY_ESCAPE)
	await p.frames(4)
	p.ok(str(gs.watch.mode) == "watch" and gs.watch.get("_plate") != null, "the fallen: Esc on the choice watches on, as it always did")
	await _click(_chip(gs.watch.get("_plate"), "A new war"))
	await p.frames(6)
	p.ok(main.current is SetupScreen, "the fallen: A new war leaves for the setup screen")


func Style_owns(n: String) -> String:
	return n + "'s"


func _choice_up() -> bool:
	var panel: Variant = gs.watch.get("_panel")
	return panel != null and is_instance_valid(panel) and (panel as Control).is_visible_in_tree()


# ------------------------------------------------------------------ a war, to its first orders

func _settle() -> void:
	## a war just sealed is still resolving for two frames (session.gd _finish_window waits them out): a new war started
	## in them has the old round resolved inside it (seen: the next war already in round 2's report)
	if s != null and is_instance_valid(s):
		await _until(func(): return s.phase != Session.Phase.RESOLVING, 120)
		await p.frames(3)


func _war(seed: int, timer: int, more: Dictionary = {}) -> void:
	## a four-seat war on the Known World, dealt, walked to round 1's recruits
	await _settle()
	var cfg := {"map": "res://maps/known24.json", "seed": seed, "length": "standard", "timer": 0, "deal": "random", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"},
		{"id": "green", "name": "Governor Quill", "kind": "ai", "ai": "quill", "portrait": "quill"},
		{"id": "gold", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"}]}
	for k in more.keys():
		cfg[k] = more[k]
	main.start_game(cfg)
	await p.frames(10)
	s = main.session
	gs = main.current
	await _until(func(): return gs._seating_now() or s.phase == Session.Phase.PLANNING, 300)
	if gs._seating_now():
		await _key(KEY_ESCAPE) ## (no introductions)
	await _until(func(): return s.phase == Session.Phase.OPENING and s.is_human(s.planner) and not gs._seating_now(), 600)
	await p.frames(10)
	s.auto_deploy()
	s.lock()
	await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")), 900)
	gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 900)
	s.config["timer"] = timer ## (the clock starts with the next window: the walk here is never timed)
	await p.frames(20)


func _fall(pid: String, to: String) -> void:
	## the war a round before pid falls: one land left with one man in it, every neighbour an army of `to`'s;
	## the sheet sealed empty, round after round, until the land is taken
	var tries := 0
	while s.world.players[pid].alive and s.winner == "" and tries < 6:
		tries += 1
		await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 2400)
		if s.phase != Session.Phase.PLANNING:
			break
		var mine: Array = Array(MapLib.player_territory_ids(s.world, pid))
		var keep: String = str(mine[0])
		var heirs: Array = []
		for seat in s.seats:
			if str(seat["id"]) != pid and str(seat["id"]) != to:
				heirs.append(str(seat["id"]))
		var k := 0
		for t in mine:
			var ts: Types.TerritoryState = s.world.get_territory(str(t))
			if str(t) == keep:
				ts.armies = 1
				ts.garrison = 0
			else:
				## (the rest go to the weaker seats in turn, so the war that's left is a war)
				ts.owner = str(heirs[k % heirs.size()]) if not heirs.is_empty() else to
				ts.armies = 4
				ts.garrison = 0
				k += 1
		s.world.players[pid].capital = keep
		for n in MapLib.neighbors(s.map, keep):
			var ns: Types.TerritoryState = s.world.get_territory(n)
			if ns.owner == pid:
				ns.owner = to
			ns.armies = maxi(ns.armies, 9)
		s.clear_placements()
		if s.plan_step != "orders":
			s.begin_orders()
		s.lock()
		await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")), 2400)
		gs.cinema.skip()
		await _until(func(): return s.phase == Session.Phase.RECAP, 600)
		await p.frames(6)
		if s.world.players[pid].alive and s.winner == "":
			gs.recap.continue_pressed.emit()
			await _until(func(): return s.phase == Session.Phase.MANEUVER or s.phase == Session.Phase.PLANNING, 900)
			if s.phase == Session.Phase.MANEUVER:
				s.lock()
	await p.frames(10)


# ------------------------------------------------------------------ the screens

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


func _tag(sc: Array) -> String:
	return str(sc[2]).replace(" ", "_")


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = p.get_viewport().get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR") + "/" + name + ".png")


# ------------------------------------------------------------------ the hand on the mouse and the keys

func _click(c: Control) -> void:
	## a real click at the middle of it, through the window, as a player's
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
	var under: Control = vp.gui_get_hovered_control()
	if under != null and under != c and not c.is_ancestor_of(under):
		p.log("the click on '%s' at %s finds %s over it" % [_name(c), str(Vector2i(pos)), under.get_class()])
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = pos
		e.global_position = pos
		vp.push_input(e)
		await p.frames(1)


func _hover(at: Vector2) -> void:
	var vp: Viewport = p.get_viewport()
	var pos: Vector2 = vp.get_final_transform() * at
	var mv := InputEventMouseMotion.new()
	mv.position = pos
	mv.global_position = pos
	vp.push_input(mv)
	await p.frames(3)


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = pressed
		p.get_viewport().push_input(e)
		await p.frames(1)


func _name(c: Control) -> String:
	var t: Variant = c.get("text")
	if t != null and str(t) != "":
		return str(t)
	return str(c.get_meta("choice", c.get_class()))


func _says_word(root: Variant, w: String) -> bool:
	## this word, whole, in any label or button under root (any case)
	if root == null or not is_instance_valid(root):
		return false
	var re := RegEx.create_from_string("(?i)\\b%s\\b" % w)
	for c in (root as Node).find_children("*", "", true, false):
		if (c is Label or c is Button) and re.search(str(c.text)) != null:
			return true
	return false


func _buttons(from: Variant) -> Array:
	var out: Array = []
	if from == null or not is_instance_valid(from):
		return out
	for c in (from as Node).find_children("*", "Button", true, false):
		var b: Button = c
		if b.is_visible_in_tree() and not b.is_queued_for_deletion():
			out.append(b)
	return out


func _button(from: Variant, words: String) -> Button:
	## a button by its words, or by the name of the choice it is
	for b in _buttons(from):
		if (b as Button).text.contains(words) or str((b as Button).get_meta("choice", "")).contains(words):
			return b
	return null


func _chip(from: Variant, words: String) -> Button:
	return _button(from, words)


func _until(cond: Callable, most: int) -> void:
	var guard := 0
	while not cond.call() and guard < most:
		guard += 1
		await p.frames(1)
