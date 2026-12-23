## v2.8.5, a second-evening player (9 Dec 2026, round 5; docs/playtests/1209-ledger.md, "Round 5"): a war on
## Breckenridge and Vail against Hask and Oren, staged to the moments he was misled, as facts at 1440×900.
##   cards   K9  one count of cards, the same words on the roster and on the bar, while a set is turned in
##   toast   K3  a refusal's note goes when the recruits give way to the orders, and when a card opens over it
##   cancel  K4  Cancel attack takes the attack off and the log says it was called off
##   bar     K6  Auto-place stands where it stood when the last round comes
##   claim   K1  our claim standing on a land Hask can out-number: the advisor names it and the cap; Auto-place fills it
##               first, to its cap
##   final   K2  the last round with our claim standing: what wins it, then our crowns and our claim
##   rival   K5  a rival's claim standing: the advisor and the plate say whose, where, and how to break it
##   score   K7  the report's Score note opens above the table, clear of the leader's row
##   tips        the shield's small number and the ≤N say what they are; the Road's card what following it gives
##   SHOT_DIR=/dir ./scripts/shot.sh v28k
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const LandTip := preload("res://game/ui/land_tip.gd")
const Style := preload("res://game/core/style.gd")
const ClaimGuard := preload("res://game/core/claim_guard.gd")
const Tour := preload("res://game/tour/tour.gd")
const Career := preload("res://game/core/career.gd")

const MAP := "res://maps/alps23.json"
const ROAD := "user://probe_tour_v28k.json"
const RECORD := "user://probe_career_v28k.json"

var p
var main: Control
var gs: Control
var s: Node


func run(probe) -> void:
	p = probe
	Settings.data["speed"] = "normal"
	Settings.data["battles"] = "off"
	Settings.data["tips"] = true
	Settings.data["map_land"] = false
	Tour.PATH = ROAD
	Career.PATH = RECORD
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().size = Vector2i(1440, 900)
	await _war(5205)
	await _cards()
	await _toast()
	await _cancel()
	await _bar()
	await _claim()
	await _rival()
	await _score()
	await _tips()
	await _title()
	Tour.PATH = Tour.DEFAULT_PATH
	Career.PATH = Career.DEFAULT_PATH
	p.log("v28k probe done")


# ------------------------------------------------------------------ K9

func _cards() -> void:
	if s.plan_step != "reinforce":
		s.back_to_reinforce()
	var mine: Array = MapLib.player_territory_ids(s.world, "red")
	var ps: Types.PlayerState = s.world.players["red"]
	ps.cards = PackedStringArray(["%s@%s" % [Types.CARD_SUN, mine[0]], "%s@%s" % [Types.CARD_SUN, mine[1 % mine.size()]], "%s@%s" % [Types.CARD_SUN, mine[2 % mine.size()]], "%s@%s" % [Types.CARD_MOON, mine[0]]])
	var set3: PackedStringArray = s.best_set()
	var err: String = s.set_cash(set3)
	gs._refresh()
	await p.frames(4)
	var want: String = Style.cards_said(4, 3)
	var roster: String = _texts(gs.roster)
	var hint: String = str(gs.bar.get("_hint"))
	p.log("K9: err=%s set=%s roster=[%s] hint=[%s]" % [err, str(set3), roster.replace("\n", " | ").left(300), hint])
	p.ok(err == "" and roster.contains(want) and hint.begins_with(want) and not roster.contains("turned in") and not hint.contains("in hand"),
		"K9: four cards, three turning in, said the same on the roster and the bar (\"%s\")" % want)
	await _snap("v28k_cards")
	s.set_cash(PackedStringArray())
	ps.cards = PackedStringArray()
	gs._refresh()
	await p.frames(2)


# ------------------------------------------------------------------ K3

func _toast() -> void:
	if s.plan_step != "reinforce":
		s.back_to_reinforce()
	s.clear_placements()
	var t := ""
	for id in MapLib.player_territory_ids(s.world, "red"):
		if s.place_cap(str(id)) > 0 and t == "":
			t = str(id)
	for i in s.place_cap(t) + 1:
		gs.place(t, 1)
	await p.frames(2)
	var up: bool = gs._toast_panel != null and is_instance_valid(gs._toast_panel) and gs._toast_panel.visible
	p.ok(up and _texts(gs._toast_panel).contains("can take at most"), "K3: a click past the cap brings its note up (%s)" % _texts(gs._toast_panel).strip_edges().left(60) if up else "K3: NO NOTE")
	s.begin_orders()
	await p.frames(3)
	p.ok(gs._toast_panel == null or not is_instance_valid(gs._toast_panel), "K3: the recruits give way to the orders: the note is gone")
	gs.edit_order("", "")
	gs.order_card.visible = false
	gs.land_card.visible = false
	await p.frames(2)
	gs._toast("A note from before the card.")
	await p.frames(2)
	var pair: Array = _border()
	gs.order_attack(str(pair[0]), str(pair[1]))
	await p.frames(3)
	p.ok(gs.order_card.visible and (gs._toast_panel == null or not is_instance_valid(gs._toast_panel)), "K3: the attack's card opens: a note from before it is gone (card %s, note %s)" % [gs.order_card.visible, gs._toast_panel != null and is_instance_valid(gs._toast_panel)])
	await _snap("v28k_toast")


# ------------------------------------------------------------------ K4

func _cancel() -> void:
	var pair: Array = _border()
	if s.packet_index(str(pair[0]), str(pair[1])) < 0:
		gs.order_attack(str(pair[0]), str(pair[1]))
		await p.frames(3)
	var b: Button = _button(gs.order_card, "Cancel attack")
	p.ok(b != null, "K4: the card's Cancel attack is there")
	if b == null:
		return
	b.pressed.emit()
	await p.frames(3)
	var last: String = str(gs.log_lines[-1][0]) if not gs.log_lines.is_empty() else ""
	p.ok(s.packet_index(str(pair[0]), str(pair[1])) < 0 and last == "Attack called off: %s ➜ %s." % [s.hex_name(str(pair[0])), s.hex_name(str(pair[1]))],
		"K4: the attack is off the sheet and the log says so: \"%s\"" % last)
	await _snap("v28k_cancel")


# ------------------------------------------------------------------ K6

func _bar() -> void:
	s.back_to_reinforce()
	gs._refresh()
	await p.frames(4)
	var x0: float = _chip_x("Auto-place")
	var was: int = s.world.round
	s.world.round = s.rounds_total()
	gs._refresh()
	await p.frames(4)
	var x1: float = _chip_x("Auto-place")
	var title: String = (gs.bar.get("_tally_title") as Label).text
	await _snap("v28k_final_bar")
	s.world.round = was
	gs._refresh()
	await p.frames(2)
	p.ok(x0 > 0.0 and absf(x1 - x0) < 1.0 and title.begins_with("FINAL ROUND"), "K6: Auto-place stands at x %.0f in round %d and at %.0f in the last (\"%s\")" % [x0, was, x1, title])


# ------------------------------------------------------------------ K1, K2

func _claim() -> void:
	s.back_to_reinforce()
	s.clear_placements()
	var w: Types.World = s.world
	var crown: String = (w.players["red"] as Types.PlayerState).capital
	var nb := ""
	for n in MapLib.neighbors(s.map, crown):
		if w.get_territory(n).owner != "red":
			nb = n
	if nb == "":
		nb = MapLib.neighbors(s.map, crown)[0]
	w.get_territory(nb).owner = "blue"
	w.get_territory(nb).armies = 30
	w.get_territory(crown).armies = 2
	(w.players["red"] as Types.PlayerState).claim = w.round
	gs._refresh()
	gs._update_counsel()
	await p.frames(4)
	var items: Array = gs.bar.get("_items")
	var ours: Dictionary = _item(items, "claim_ours")
	var said: String = str(ours.get("text", ""))
	p.ok(said.contains("Mind %s (Commodore Hask could bring" % s.hex_name(crown)) and said.contains("plus 1 for each land of ours beside it") and str(items[0].get("key", "")) == "claim_ours",
		"K1: our claim standing, the advisor's first word names the land Hask can out-number and the cap: \"%s\"" % said.get_slice("\n", 1))
	await _first_word()
	await _snap("v28k_claim_words")
	var room: int = s.place_cap(crown)
	s.auto_deploy()
	await p.frames(2)
	p.ok(s.placed_on(crown) == room, "K1: Auto-place puts %d on %s first, its cap (%d)" % [s.placed_on(crown), s.hex_name(crown), room])
	## K2: the last round, every crown ours and our claim standing (v2.11: a Capital war's last round goes to the most
	## crowns, claim or no claim, and points break a tie; a claim takes more crowns than the one this stage gave it)
	var was: int = w.round
	var theirs := {}
	for pid in w.players.keys().filter(func(x): return str(x) != "red"):
		var cap: String = (w.players[pid] as Types.PlayerState).capital
		theirs[cap] = w.get_territory(cap).owner
		w.get_territory(cap).owner = "red"
	w.round = s.rounds_total()
	gs._update_counsel()
	await p.frames(3)
	var fin: Dictionary = _item(gs.bar.get("_items"), "final")
	p.ok(str(fin.get("text", "")) == "Final round. Whoever holds the most crowns as it ends wins the war, and points break a tie. We hold the most, 3, and our claim stands: keep every one of them.",
		"K2: the last round says what wins it, then our crowns and our claim: \"%s\"" % fin.get("text", "NONE"))
	gs._refresh()
	await p.frames(3)
	var bar_said: Array = gs.bar.get("_items")
	for i in bar_said.size():
		if str(bar_said[i].get("key", "")) == "final":
			gs.bar.set("_item_i", i)
			gs.bar.call("_show_item")
	await p.frames(3)
	await _snap("v28k_final_words")
	w.round = was
	for cap in theirs.keys():
		w.get_territory(str(cap)).owner = str(theirs[cap])
	(w.players["red"] as Types.PlayerState).claim = 0
	s.clear_placements()


# ------------------------------------------------------------------ K5

func _rival() -> void:
	var w: Types.World = s.world
	var blue: String = (w.players["blue"] as Types.PlayerState).capital
	(w.players["blue"] as Types.PlayerState).claim = w.round
	gs._refresh()
	gs._update_counsel()
	await p.frames(4)
	var items: Array = gs.bar.get("_items")
	var it: Dictionary = _item(items, "claim_blue")
	p.ok(str(items[0].get("key", "")) == "claim_blue" and str(it.get("text", "")).contains(s.hex_name(blue)) and str(it.get("text", "")).contains("To break it, take one of them back this round"),
		"K5: a rival's claim standing is the advisor's first word, with where and how to break it: \"%s\"" % it.get("text", "NONE"))
	await _first_word()
	await _snap("v28k_rival_claim")
	(w.players["blue"] as Types.PlayerState).claim = 0
	gs._update_counsel()


# ------------------------------------------------------------------ K7

func _score() -> void:
	gs.recap.show_round()
	await p.frames(6)
	var head: Control = gs.recap.find_child("ScoreHead", true, false)
	p.ok(head != null and head.tooltip_text == "", "K7: the Score heading has no engine tooltip to fall over the table")
	if head == null:
		gs.recap.visible = false
		return
	head.mouse_entered.emit()
	await p.frames(3)
	var note: Control = gs.recap.get("score_note")
	var table: Rect2 = head.get_parent().get_global_rect()
	p.ok(note != null and note.visible and not note.get_global_rect().intersects(table) and _texts(note).contains("a point for every land"),
		"K7: hovered, the rule opens clear of the table (%s, the table %s)" % [str(Rect2i(note.get_global_rect())) if note != null else "NONE", str(Rect2i(table))])
	await _snap("v28k_score_note")
	head.mouse_exited.emit()
	await p.frames(2)
	p.ok(note != null and not note.visible, "K7: ...and goes when the pointer leaves")
	gs.recap.visible = false


# ------------------------------------------------------------------ the marks

func _tips() -> void:
	var mine: String = str(MapLib.player_territory_ids(s.world, "red")[0])
	s.world.get_territory(mine).garrison = 2
	if gs.board.world != null:
		gs.board.world.get_territory(mine).garrison = 2
	gs.board.refresh()
	await p.frames(2)
	var lines: Array = LandTip.lines(s, gs.board, mine)
	p.log("tips: %s" % str(lines))
	p.ok(lines.has(LandTip.shield_words(2)) or str(lines).contains("The small number on the shield (2)"), "tips: a land's tip names the shield's small number: \"%s\"" % LandTip.shield_words(2))
	var them := ""
	for id in gs.board.drawn_ceilings:
		them = str(id)
		break
	if them != "":
		var tl: Array = LandTip.lines(s, gs.board, them)
		p.ok(tl.any(func(l): return str(l).begins_with("≤") and str(l).contains("on the map: the most")), "tips: an enemy land's tip says what its ≤N is")
	else:
		p.log("(no ≤ drawn on this board at this moment: v28p's ceiling fact holds it)")


func _title() -> void:
	main.show_title()
	await p.frames(20)
	var t: Control = main.current
	var gives: Label = t.find_child("RoadGives", true, false) if t.road_button != null else null
	p.ok(gives != null and gives.is_visible_in_tree() and t.road_button.get_global_rect().encloses(gives.get_global_rect()),
		"tips: the Road's card says what following it gives: \"%s\"" % (gives.text if gives != null else "NONE"))
	await _snap("v28k_title")


# ------------------------------------------------------------------ helpers

func _war(seed: int) -> void:
	var cfg := {"map": MAP, "seed": seed, "length": "short", "timer": 0, "deal": "random", "victory": "capitals", "seats": [
		{"id": "red", "name": "You", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Commodore Hask", "kind": "ai", "ai": "hask", "portrait": "hask"},
		{"id": "green", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"}]}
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
	p.ok(s.phase == Session.Phase.PLANNING and s.map.victory == "capitals", "a Capital war on Breckenridge and Vail at its first orders (round %d)" % s.world.round)


func _first_word() -> void:
	## the bar shows the advisor's first word (it keeps the page a player was on, and the probe staged the claim under it)
	gs.bar.set("_item_i", 0)
	gs.bar.call("_show_item")
	await p.frames(3)


func _border() -> Array:
	for t in MapLib.player_territory_ids(s.world, "red"):
		if s.max_send(str(t)) < 2:
			continue
		for n in MapLib.neighbors(s.map, str(t)):
			if s.world.get_territory(n).owner != "red":
				return [str(t), str(n)]
	return ["", ""]


func _item(items: Array, key: String) -> Dictionary:
	for it in items:
		if str(it.get("key", "")) == key:
			return it
	return {}


func _chip_x(words: String) -> float:
	var b: Button = _button(gs.bar, words)
	return b.get_global_rect().position.x if b != null else -1.0


func _button(root: Node, words: String) -> Button:
	if root == null:
		return null
	for c in root.find_children("*", "Button", true, false):
		if (c as Button).is_visible_in_tree() and (c as Button).text.contains(words):
			return c
	return null


func _texts(c: Node) -> String:
	if c == null or not is_instance_valid(c):
		return ""
	var out := ""
	if c is Label:
		out += (c as Label).text + "\n"
	for k in c.get_children():
		out += _texts(k)
	return out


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
