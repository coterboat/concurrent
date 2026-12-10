## v2.8.7, round 7 (a by-hand wargame veteran on v2.8.6): the facts behind each fix, at 1440×900.
##   m1   one count everywhere: the land's tip and its card say "N armies + G in the garrison = T in all"; the attack box names what stays as the garrison; the disc reads "who can march" before an order
##        and after it (it read 11, then the garrison's 3)
##   m2   a land held only by its garrison wears its owner's colour on its face, for every seat (a rival's read red)
##   m3   the phase's banner holds two seconds of the wall clock however slow the game's time runs, takes no click,
##        and goes at the first click or key
##   m4   "Esc twice: skip the battles" (real key events, not the handler): the skip takes both Escs, the
##        pause never opens behind it, and Resume answers on its first click
##   m5   with one card, "Pick the best set" looks out of use, and the line says what a set takes
##   m6   a region short of three lands or fewer names them: the land's tip, and the posting's medal standing
##   m7   the odds headline carries the reinforced figure, at the headline's size, inside the card
##   why  what he never understood answers the pointer: Fortune in the attack box, "If it turns", "Surge onward",
##        the commanders' stars, a log line cut with "…"
##   title the Road's card holds its words inside its frame at 1440×900
##   SHOT_DIR=/dir ./scripts/shot.sh v28n
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Income := preload("res://engine/income.gd")
const LandTip := preload("res://game/ui/land_tip.gd")
const Style := preload("res://game/core/style.gd")
const Tour := preload("res://game/tour/tour.gd")
const PostingPlate := preload("res://game/ui/posting_plate.gd")

const MAP := "res://maps/known24.json"

var p
var main: Control
var gs: Control
var s: Node


func run(probe) -> void:
	p = probe
	Settings.data["speed"] = "normal"
	Settings.data["battles"] = "off"
	Settings.data["tips"] = true
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().size = Vector2i(1440, 900)
	await _war(4242)
	await _m1()
	await _m2()
	await _m3()
	await _m5()
	await _m6()
	await _m7_why()
	await _m4()
	await _m6_plate()
	await _title()
	p.log("v28m probe done")


# ------------------------------------------------------------------ M1, M2

func _own_with_enemy() -> Array:
	## a land of ours with nobody placed on it, and an enemy (not neutral) beside it
	for t in MapLib.player_territory_ids(s.world, "red"):
		if s.placed_on(t) > 0:
			continue
		for n in MapLib.neighbors(s.map, t):
			if s.world.get_territory(n).owner not in ["red", "", "neutral"]:
				return [t, n]
	return ["", ""]


func _labels_with(root: Node, words: String) -> Array:
	var out: Array = []
	for c in root.find_children("*", "Label", true, false):
		if not c.is_queued_for_deletion() and (c as Label).text.contains(words):
			out.append(c)
	return out


func _m1() -> void:
	s.auto_deploy()
	if s.plan_step != "orders":
		s.begin_orders()
	var pair: Array = _own_with_enemy()
	var land: String = pair[0]
	var foe: String = pair[1]
	var ts: Types.TerritoryState = s.world.get_territory(land)
	ts.armies = 11
	ts.garrison = 3
	s.changed.emit()
	await p.frames(6)
	var words := "11 armies + 3 in the garrison = 14 in all"
	var nm: String = s.hex_name(land)
	var tip: Array = LandTip.lines(s, gs.board, land)
	p.ok(tip.any(func(l): return str(l).contains(words)), "M1: %s's tip says the whole count once: \"%s\" (%s)" % [nm, words, " | ".join(tip)])
	gs.land_card.show_for(land)
	await p.frames(4)
	p.ok(_labels_with(gs.land_card, words).size() == 1, "M1: %s's land card says it the same way, once" % nm)
	gs.land_card.visible = false
	## (the orders drawer's own land line, "N armies + G in the garrison", is said the same way, but no screen draws it:
	## the game's one OrdersPanel is the drawer, which leaves the chosen land to its card)
	gs.select("")
	await p.frames(4)
	var before: String = str(gs.board.drawn_numbers.get(land, "?"))
	p.ok(before == "11", "M1: before any order %s's disc reads who can march: \"%s\"" % [nm, before])
	gs.order_attack(land, foe)
	await p.frames(8)
	var idx: int = s.packet_index(land, foe)
	var home: Label = gs.order_card.get("_home_line")
	var sent: int = (s.sheet().packets[idx] as Types.Packet).strength if idx >= 0 else -1
	p.ok(sent == 11 and home != null and home.text.contains("%s keeps its garrison of 3 at home" % nm),
		"M1: the attack box, all 11 sent: \"%s\"" % (home.text if home != null else "NONE"))
	var after: String = str(gs.board.drawn_numbers.get(land, "?"))
	p.ok(after == "0" and not gs.board.drawn_home_face.has(land), "M1: after the order the disc still reads who can march: \"%s\" (it read the garrison's 3 on its face; the shield stays on its shoulder)" % after)
	await _snap("m1_sent_all")
	s.set_packet_strength(idx, 8)
	gs.order_card.rebuild()
	await p.frames(8)
	home = gs.order_card.get("_home_line")
	var after8: String = str(gs.board.drawn_numbers.get(land, "?"))
	p.ok(home != null and home.text.contains("%s keeps 3 who could march + 3 in the garrison: 6 at home" % nm) and after8 == "3",
		"M1: 8 of 11 sent: \"%s\", and the disc reads the 3 who could still march (\"%s\")" % [home.text if home != null else "NONE", after8])
	## a land with nobody dug in keeps its one man back, in the old words
	var bare := ""
	for t in MapLib.player_territory_ids(s.world, "red"):
		if t != land and s.placed_on(t) == 0 and bare == "":
			for n in MapLib.neighbors(s.map, t):
				if bare == "" and s.world.get_territory(n).owner not in ["red", ""]:
					bare = t
					s.world.get_territory(t).armies = 5
					s.world.get_territory(t).garrison = 0
					s.changed.emit()
					await p.frames(4)
					gs.order_attack(t, n)
					await p.frames(6)
	home = gs.order_card.get("_home_line")
	p.ok(bare != "" and home != null and home.text.contains("%s keeps 1 at home" % s.hex_name(bare)) and not home.text.contains("garrison"),
		"M1: a land with nobody dug in keeps its one man back, said as before: \"%s\"" % (home.text if home != null else "NONE"))
	gs.edit_order("", "")
	await p.frames(4)


func _m2() -> void:
	## every seat's land held only by its garrison (4 dug in: the tier that drew crimson on any token)
	var staged: Dictionary = {}
	var marching: Dictionary = {}
	for raw in s.sheet().packets:
		marching[(raw as Types.Packet).from_id] = true
	for pid in s.world.players.keys():
		for t in MapLib.player_territory_ids(s.world, str(pid)):
			if not staged.has(str(pid)) and s.placed_on(t) == 0 and not marching.has(t):
				staged[str(pid)] = t
	for pid in staged.keys():
		var ts: Types.TerritoryState = s.world.get_territory(staged[pid])
		ts.armies = 0
		ts.garrison = 4
	s.changed.emit()
	gs.board.refresh()
	await p.frames(8)
	for pid in staged.keys():
		var t: String = staged[pid]
		var fill: Color = gs.board.drawn_face_fill.get(t, Color(0, 0, 0, 0))
		var mine: Color = Style.seat_color(pid)
		var nearest := ""
		var best := 99.0
		for q in staged.keys():
			var c: Color = Style.seat_color(q)
			var dh: float = absf(fill.h - c.h)
			dh = minf(dh, 1.0 - dh)
			if dh < best:
				best = dh
				nearest = str(q)
		p.ok(gs.board.drawn_home_face.has(t) and fill.a > 0.5 and nearest == pid and str(gs.board.drawn_numbers.get(t, "?")) == "",
			"M2: %s's %s, held only by its garrison of 4, wears %s colour on its face (fill hue %.2f, seat %.2f; nearest seat: %s)" % [s.name_of(pid), s.hex_name(t), "the player's" if pid == "red" else "its owner's", fill.h, mine.h, nearest])
	await _snap("m2_garrison_faces")


# ------------------------------------------------------------------ M3

func _m3() -> void:
	## the game's own time at a quarter (a slow box's frames): the banner still goes at about two seconds of the wall
	p.set("_box", 0.25) ## (the probe's pace holds Engine.time_scale to this every frame)
	await p.frames(2)
	gs.phase_banner("ORDERS PHASE", "Choose where to strike.", true)
	var born: int = Time.get_ticks_msec()
	await p.frames(2)
	var up_at_start: bool = gs.banner_up()
	while gs.banner_up() and Time.get_ticks_msec() - born < 8000:
		await p.frames(1)
	var held: int = Time.get_ticks_msec() - born
	while gs._banner_node != null and is_instance_valid(gs._banner_node) and Time.get_ticks_msec() - born < 8000:
		await p.frames(1)
	var gone: int = Time.get_ticks_msec() - born
	var scale_then: float = Engine.time_scale
	p.set("_box", 1.0)
	p.ok(up_at_start and absf(scale_then - 0.25) < 0.01 and held >= 1800 and held <= 2600 and gone <= 3200,
		"M3: with the game's time at a quarter speed (%.2f), the banner holds %d ms of the wall clock (2000 wanted) and is off the screen at %d ms" % [scale_then, held, gone])
	## a click on a land through the banner: the land is chosen, and the banner goes
	gs.select("")
	await p.frames(2)
	gs.phase_banner("ORDERS PHASE", "Choose where to strike.", true)
	await p.secs(0.3)
	var land: String = MapLib.player_territory_ids(s.world, "red")[0]
	var vp: Viewport = p.get_viewport()
	var at: Vector2 = vp.get_final_transform() * (gs.board.get_global_transform_with_canvas() * gs.board.anchor(land))
	await _click(at)
	await p.frames(3)
	p.ok(not gs.banner_up() and gs.selected == land, "M3: a click under the banner chooses %s (selected \"%s\") and sends the banner away" % [s.hex_name(land), gs.selected])
	gs.select("")
	gs.phase_banner("ORDERS PHASE", "Choose where to strike.", true)
	await p.secs(0.3)
	await _key(KEY_SHIFT)
	await p.frames(2)
	p.ok(not gs.banner_up(), "M3: a key sends it away too")
	await p.frames(30)


# ------------------------------------------------------------------ M5

func _m5() -> void:
	## one card in hand (the player's own when he pressed it)
	var land: String = MapLib.player_territory_ids(s.world, "red")[0]
	var one: Variant = s.world.players["red"].cards
	s.world.players["red"].cards = PackedStringArray([one[0]]) if one.size() > 0 else PackedStringArray(["sun@" + land])
	var hand: PackedStringArray = s.world.players["red"].cards
	gs.open_cards()
	await p.frames(8)
	var d: Control = null
	for c in gs.get_children():
		if c.get_script() != null and str(c.get_script().resource_path).ends_with("cards_dialog.gd"):
			d = c
	var best: Button = d.get("_best") if d != null else null
	var said: Button = d.get("_turn_in") if d != null else null
	var bg: StyleBox = best.get_theme_stylebox("disabled") if best != null else null
	var ink: Color = best.get_theme_color("font_disabled_color") if best != null else Color.WHITE
	var flat: bool = bg is StyleBoxFlat and (bg as StyleBoxFlat).bg_color.a < 0.05 and (bg as StyleBoxFlat).border_width_top == 0
	p.ok(best != null and best.disabled and flat and ink.a <= 0.5,
		"M5: with %d card, \"Pick the best set\" is out of use and looks it: no plate, no edge, its words at %.0f%% (it looked like a chip to press)" % [hand.size(), ink.a * 100.0])
	p.ok(said != null and said.is_visible_in_tree() and said.text.contains("A set takes 3 cards"), "M5: and the line beside it says what a set takes: \"%s\"" % (said.text if said != null else "NONE"))
	await _snap("m5_one_card")
	if d != null:
		d.queue_free()
	await p.frames(4)


# ------------------------------------------------------------------ M6

func _near_region() -> Array:
	## a region of three lands or more: every land ours but one, that one the rival's
	for region in s.map.region_names.keys():
		var lands: Array = []
		for t in s.map.territories.keys():
			if str(s.map.territories[t].region) == str(region):
				lands.append(str(t))
		if lands.size() >= 3:
			return [str(region), lands]
	return ["", []]


func _m6() -> void:
	var got: Array = _near_region()
	var region: String = got[0]
	var lands: Array = got[1]
	for i in lands.size():
		var ts: Types.TerritoryState = s.world.get_territory(lands[i])
		ts.owner = "red" if i > 0 else "blue"
		ts.armies = maxi(ts.armies, 2)
	s.changed.emit()
	await p.frames(6)
	var tip: Array = LandTip.lines(s, gs.board, lands[1])
	var line := ""
	for l in tip:
		if str(l).contains("of %d" % lands.size()):
			line = str(l)
	p.ok(line.contains(s.hex_name(lands[0])) and line.contains(s.name_of("blue")), "M6: a region one land short names it in the tip: \"%s\"" % line)


func _m6_plate() -> void:
	## the posting's medal standing: The Company's Ledger (Posting III, the one he played) gives silver for the
	## Heartlands held whole
	var road := "user://probe_v28m_tour.json"
	Tour.PATH = road
	var cfg: Dictionary = Tour.config_for("company_ledger")
	cfg["seed"] = 6106
	cfg["timer"] = 0
	main.start_game(cfg)
	await p.frames(10)
	s = main.session
	gs = main.current
	await _until(func(): return gs._seating_now() or s.phase == Session.Phase.PLANNING or s.phase == Session.Phase.DRAFT, 300)
	if gs._seating_now():
		await _key(KEY_ESCAPE)
	var guard := 0
	while (s.phase == Session.Phase.DRAFT or s.phase == Session.Phase.NONE) and guard < 600:
		guard += 1
		if s.phase == Session.Phase.DRAFT and s.draft_turn() != "" and s.is_human(s.draft_turn()):
			s.claim(s.draft_pick_for("red"))
		elif s.phase == Session.Phase.DRAFT and s.draft_turn() != "":
			s.ai_claim()
		await p.frames(1)
	await _until(func(): return s.phase == Session.Phase.OPENING and s.is_human(s.planner) and not gs._seating_now(), 600)
	await p.frames(10)
	var lands: Array = []
	for t in s.map.territories.keys():
		if str(s.map.territories[t].region) == "heartlands":
			lands.append(str(t))
	var rival: String = ""
	for pid in s.world.players.keys():
		if str(pid) != "red":
			rival = str(pid)
	for i in lands.size():
		var ts: Types.TerritoryState = s.world.get_territory(lands[i])
		ts.owner = "red" if i > 0 else rival
		ts.armies = maxi(ts.armies, 2)
	s.changed.emit()
	gs._refresh()
	await p.frames(6)
	var plate: Control = gs.get("_plate")
	var tipped: String = plate.tooltip_text if plate != null else ""
	var named: String = "no: %s is %s" % [s.hex_name(lands[0]), Style.owns(s.name_of(rival))]
	p.ok(lands.size() >= 2 and tipped.contains(named), "M6: the posting's medal standing names the land wanting: \"%s\" (in the plate's look)" % named)
	Tour.PATH = Tour.DEFAULT_PATH
	DirAccess.remove_absolute(ProjectSettings.globalize_path(road))


# ------------------------------------------------------------------ M7 and the hovers

func _hovers(c: Control) -> bool:
	## the pointer onto a control as a hand moves it: is it the one under the pointer (its tip is the one shown)
	if c == null or not c.is_visible_in_tree():
		return false
	var vp: Viewport = p.get_viewport()
	var at: Vector2 = vp.get_final_transform() * c.get_global_rect().get_center()
	for d in [Vector2(3, 0), Vector2.ZERO]:
		var mv := InputEventMouseMotion.new()
		mv.position = at + d
		mv.global_position = at + d
		mv.relative = Vector2(1, 0)
		vp.push_input(mv)
		await p.frames(2)
	var under: Control = vp.gui_get_hovered_control()
	if under != c:
		p.log("(under the pointer at %s: %s, not %s)" % [str(at), str(under.get_path()) if under != null else "nothing", str(c.get_path())])
	return under == c


func _m7_why() -> void:
	gs.select("")
	s.auto_deploy()
	if s.plan_step != "orders":
		s.begin_orders()
	await p.frames(4)
	## an enemy land its owner can reinforce: the card's headline carries both figures
	var card: Control = gs.order_card
	var found := false
	for t in MapLib.player_territory_ids(s.world, "red"):
		if found:
			break
		for n in MapLib.neighbors(s.map, t):
			var nts: Types.TerritoryState = s.world.get_territory(n)
			if nts.owner in ["red", "", "neutral"] or nts.armies + nts.garrison <= 0:
				continue
			var d: Dictionary = s.expected_defense(n)
			if int(d["ceiling"]) > int(d["now"]):
				s.world.get_territory(t).armies = maxi(s.world.get_territory(t).armies, 9)
				s.changed.emit()
				await p.frames(3)
				gs.order_attack(t, n)
				await p.frames(6)
				found = true
				break
	var reinf: Label = card.get("_odds_reinf")
	var pct: Label = card.get("_odds_pct")
	var box: Control = card.get("_box")
	p.ok(found and reinf != null and pct != null and reinf.get_parent() == pct.get_parent() and reinf.get_theme_font_size("font_size") >= pct.get_theme_font_size("font_size") and reinf.text.contains("if reinforced to"),
		"M7: the odds headline carries the reinforced figure beside it, at its size: \"%s %s\"" % [pct.text if pct != null else "", reinf.text if reinf != null else "NONE"])
	p.ok(reinf != null and box != null and box.get_global_rect().grow(1.0).encloses(reinf.get_global_rect()), "M7: and it stands inside the card")
	if reinf != null:
		p.ok(await _hovers(reinf) and reinf.tooltip_text.contains("against the"), "M7: under the pointer it says what each figure is against")
	## what he never understood, each under the pointer
	if not card.get("more_open"):
		card.set("more_open", true)
		card.rebuild()
		await p.frames(6)
	var fl: Label = card.find_child("FortuneLine", true, false)
	p.ok(fl != null and await _hovers(fl) and fl.tooltip_text.contains("thrown again") and fl.tooltip_text.contains("press Fortune (T)") and fl.tooltip_text.contains("For this fight"),
		"why: \"%s\" answers the pointer: what a favour is, when it is spent, by whom" % (fl.text if fl != null else "Fortune: NONE"))
	var turns: Label = card.find_child("TurnsLabel", true, false)
	p.ok(turns != null and await _hovers(turns) and turns.tooltip_text.contains("officers"), "why: \"If it turns:\" answers the pointer (%s)" % ("its tip: " + turns.tooltip_text.left(60) if turns != null else "NONE"))
	var surge: Button = null
	for b in card.find_children("*", "Button", true, false):
		if (b as Button).text.begins_with("Surge onward"):
			surge = b
	p.ok(surge != null and await _hovers(surge) and surge.tooltip_text.contains("push on"), "why: \"Surge onward…\" answers the pointer")
	await _snap("m7_card_more")
	gs.edit_order("", "")
	await p.frames(4)
	var stars: Control = gs.find_child("FortuneStars", true, false)
	p.ok(stars != null and await _hovers(stars) and stars.tooltip_text.begins_with("These stars are Fortune's favours"),
		"why: the stars in a commander's card answer the pointer with what they are")
	gs.log_line("Your rivals marched 34 soldiers toward their fronts (the pale arrows), and more besides, so that this line runs past the bar's edge.")
	await p.frames(6)
	var ll: Label = null
	for c in gs.bar.find_children("*", "Label", true, false):
		if (c as Label).tooltip_text.contains("the pale arrows"):
			ll = c
	p.ok(ll != null and await _hovers(ll) and ll.tooltip_text.ends_with("past the bar's edge."), "why: a log line cut with … gives its whole sentence to the pointer")
	if card.get("more_open"):
		card.set("more_open", false)


# ------------------------------------------------------------------ the title

func _title() -> void:
	main.show_title()
	await p.frames(30)
	var t: Control = main.current
	var b: Button = t.get("road_button")
	var worst := ""
	if b != null:
		## inside the card's painted frame: the gilt edge and the crimson line inside it reach 16 px in from the card's
		## rect at the top and bottom, 20 at the sides (measured on the shot of round 7's title, not read from the code)
		var frame: Rect2 = b.get_global_rect()
		frame = Rect2(frame.position + Vector2(20, 16), frame.size - Vector2(40, 32))
		p.log("(the Road's card %s, its inside %s)" % [str(b.get_global_rect()), str(frame)])
		for c in b.find_children("*", "Label", true, false):
			var l: Label = c
			if l.is_visible_in_tree() and l.text != "" and not frame.encloses(l.get_global_rect()):
				worst = "%s (%s in %s)" % [l.text.left(30), str(l.get_global_rect()), str(frame)]
	p.ok(b != null and worst == "", "title: the Road's card holds every line inside its frame at 1440×900%s" % ("" if worst == "" else ": " + worst))
	await _snap("title_road")


func _paused() -> bool:
	return gs._modal != null and is_instance_valid(gs._modal) and str(gs._modal.get("title")) == "Paused"


func _m4() -> void:
	## the war plays a round with the player's battles shown, then two real Escs (pushed into the viewport as the
	## keyboard's are, a beat apart): over the report, over a battle, and over a report that ends between them
	Settings.data["battles"] = "mine"
	for when in ["report", "theater", "ending"]:
		await _war(4242 if when != "theater" else 777)
		s.auto_deploy()
		if s.plan_step != "orders":
			s.begin_orders()
		var from := ""
		var to := ""
		for t in MapLib.player_territory_ids(s.world, "red"):
			for n in MapLib.neighbors(s.map, t):
				if from == "" and s.world.get_territory(n).owner not in ["red", ""]:
					from = t
					to = n
		s.world.get_territory(from).armies = 14
		gs.order_attack(from, to)
		await p.frames(4)
		s.lock()
		await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")), 900)
		if when == "theater":
			await _until(func(): return gs.cinema.theater != null and gs.cinema.theater.visible, 1200)
			await p.secs(1.0)
		else:
			await p.secs(0.6)
		await _key(KEY_ESCAPE)
		var asked: bool = s.phase == Session.Phase.CINEMA and not _paused()
		if when == "ending":
			gs.cinema.skip() ## (the report reaching its end on its own, a second after the first Esc asked)
			await _until(func(): return s.phase != Session.Phase.CINEMA, 120)
		await p.secs(1.0)
		await _key(KEY_ESCAPE)
		await p.secs(1.0)
		await _snap("m4_%s" % when)
		var past: bool = s.phase != Session.Phase.CINEMA
		if when == "theater":
			past = not gs.cinema.theater.visible and bool(gs.cinema.get("_theater_off")) ## (the battlefields go; the map's report runs on)
		match when:
			"report", "theater":
				p.ok(asked and past and not _paused(), "M4: Esc, then Esc a second later over the %s: the first asks, the second skips the battles (phase %d, battlefield closed for the round %s), and the pause is not open behind it" % ["battle report" if when == "report" else "battlefield", s.phase, gs.cinema.get("_theater_off")])
				if when == "report":
					## the next round of the same war: now one Esc skips, and the bar still says "Esc twice"
					var g0 := 0
					while s.phase in [Session.Phase.RECAP, Session.Phase.MANEUVER, Session.Phase.RESOLVING] and g0 < 20:
						g0 += 1
						await p.secs(1.0)
						if s.phase == Session.Phase.RECAP:
							await _key(KEY_ENTER) ## (the round's report read, on to the next round)
						elif s.phase == Session.Phase.MANEUVER:
							s.lock() ## (no regrouping)
					await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 900)
					await p.frames(10)
					s.auto_deploy()
					if s.plan_step != "orders":
						s.begin_orders()
					## an attack, so the report has something to show (the map's report alone: no battlefield this time)
					var a2 := ""
					var b2 := ""
					for t2 in MapLib.player_territory_ids(s.world, "red"):
						for n2 in MapLib.neighbors(s.map, t2):
							if a2 == "" and s.world.get_territory(n2).owner not in ["red", ""]:
								a2 = t2
								b2 = n2
					s.world.get_territory(a2).armies = 14
					gs.order_attack(a2, b2)
					await p.frames(4)
					gs.edit_order("", "")
					gs.select("")
					gs.drawer.visible = false
					Settings.data["battles"] = "off"
					await p.frames(2)
					s.lock()
					await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")), 900)
					await p.secs(0.2)
					var playing: bool = s.phase == Session.Phase.CINEMA and not _paused()
					await _key(KEY_ESCAPE)
					var one: bool = s.phase != Session.Phase.CINEMA
					await p.secs(1.0)
					await _key(KEY_ESCAPE)
					await p.secs(1.0)
					Settings.data["battles"] = "mine"
					p.ok(playing and one and not _paused(), "M4: the war's next round: the first Esc skips at once, and the second of the bar's \"Esc twice\" is spent on nothing, no pause (playing %s, skipped %s, paused %s)" % [playing, one, _paused()])
			"ending":
				p.ok(asked, "M4: a new war's first Esc over its battles asks again, though the war before skipped on one (EscSkip.reset)")
				p.ok(asked and past and not _paused(), "M4: Esc asks, the report ends on its own, and the second Esc a second later is the end of the pair: no pause over the round's report (phase %d, paused %s)" % [s.phase, _paused()])
				await p.secs(0.5)
				await _key(KEY_ESCAPE)
				await p.frames(3)
				p.ok(_paused(), "M4: the Esc after that one pauses the war, as Esc always has")
				var resume: Button = gs._modal.buttons[0]
				var said: String = str(resume.text)
				await p.secs(0.3)
				await _click(resume.get_global_rect().get_center())
				await p.frames(3)
				p.ok(not _paused() and said.contains("Resume"), "M4: Resume answers its first click: the pause is gone (paused %s)" % _paused())
	Settings.data["battles"] = "off"


func _click(at: Vector2) -> void:
	var m := InputEventMouseMotion.new()
	m.position = at
	m.global_position = at
	p.get_viewport().push_input(m)
	await p.frames(1)
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = at
		e.global_position = at
		e.pressed = pressed
		p.get_viewport().push_input(e)
		await p.frames(1)


func _war(seed: int, more: Dictionary = {}) -> void:
	await _until(func(): return s == null or not is_instance_valid(s) or s.phase != Session.Phase.RESOLVING, 120)
	var cfg := {"map": MAP, "seed": seed, "length": "standard", "timer": 0, "deal": "random", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"},
		{"id": "green", "name": "Governor Quill", "kind": "ai", "ai": "quill", "portrait": "quill"}]}
	for k in more.keys():
		cfg[k] = more[k]
	main.start_game(cfg)
	await p.frames(10)
	s = main.session
	gs = main.current
	await _until(func(): return gs._seating_now() or s.phase == Session.Phase.PLANNING, 300)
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


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = p.get_viewport().get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR") + "/" + name + ".png")


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = pressed
		p.get_viewport().push_input(e)
		await p.frames(1)


func _until(cond: Callable, most: int) -> void:
	var guard := 0
	while not cond.call() and guard < most:
		guard += 1
		await p.frames(1)
