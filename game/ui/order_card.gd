## Floating editor for one attack, pinned to its arrow: how many, the odds, surge, cancel.
## v2.7 (the first lane): it leads with what matters, how many go, how many stay home and the odds, and the
## rest (the odds if they reinforce, the reserves, Fortune, the standing order, the surge) folds under one
## More. The walk of Dad's first hour found it saying eight things and opening on "send everyone", with the
## line that is the game, "Wold keeps 1 at home", at 15 px among standing orders and Fortune counts.
extends PanelContainer

const BoardFacts := preload("res://game/core/board_facts.gd")
const Style := preload("res://game/core/style.gd")
const Types := preload("res://engine/types.gd")
const Income := preload("res://engine/income.gd")
const Combat := preload("res://engine/combat.gd")
const MapLib := preload("res://engine/map.gd")
const Tutorial := preload("res://game/core/tutorial.gd")
const OddsSaid := preload("res://game/ui/odds_said.gd")
const WeatherFacts := preload("res://game/ui/weather_facts.gd") ## v2.8 (the war lane): the mud says itself, not "a pass"

var session: Node
var gs: Control
var from_id := ""
var to_id := ""
var _box: VBoxContainer
var _slider: HSlider
var _building := false
var kind := "attack" ## attack | move (a march in the regroup phase) | surge (on from a land being taken)
static var more_open := false ## v2.7: the folded part of the attack card, open or shut, for the rest of the session
var _odds_reinf: Label ## v2.8.7 (M7): the reinforced odds, in the headline
var _piles: Control ## v2.9 (pitch 1): the column as two piles, "go" and "stay" (the probe reads it)
var _home_line: Label ## v2.7: "5 go · Wold keeps 1 at home" (the probe reads it)
var _danger_line: Label ## ...and, when a rival could walk in, who and with how many
var _more_box: VBoxContainer
var _odds_word: Label ## v2.7: "LIKELY" (probes read it beside _odds_pct, "86%")
var _odds_pct: Label


func _ready() -> void:
	add_theme_stylebox_override("panel", Style.flat(Color(0.08, 0.04, 0.03, 0.96), Color(Style.CRIMSON.lightened(0.2), 0.9), 2, 8, 12))
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(300, 0)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 5)
	add_child(_box)
	visible = false


func show_for(a: String, b: String) -> void:
	kind = "attack"
	from_id = a
	to_id = b
	visible = a != "" and session.packet_index(a, b) >= 0
	if visible:
		rebuild()


func show_surge(a: String, b: String) -> void:
	## a: the land being attacked, b: where the surge goes on to
	kind = "surge"
	from_id = a
	to_id = b
	visible = a != "" and str(session.sheet().surges.get(a, "")) == b
	if visible:
		rebuild()


func _rebuild_surge() -> void:
	var s = session
	if str(s.sheet().surges.get(from_id, "")) != to_id:
		visible = false
		return
	_building = true
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	var h := HBoxContainer.new()
	var t := Style.label("Surge %s ➜ %s" % [s.hex_name(from_id), s.hex_name(to_id)], 20, Style.GOLD, "display")
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(t)
	h.add_child(Style.chip("✕", func(): gs.edit_order("", ""), Style.MUTED, 13))
	_box.add_child(h)
	_box.add_child(Style.label("If %s falls, the men who took it march on — after every other battle, all surges at once." % s.hex_name(from_id), 14, Style.PARCH, "italic"))
	## v1.10: a surge into a land you also attack directly is a second wave
	var direct := false
	for raw in s.sheet().packets:
		if (raw as Types.Packet).to_id == to_id:
			direct = true
	if direct:
		var sw := Style.label("Second wave: you also attack %s directly. The surge arrives after that assault: if %s has fallen, these men march in to hold it; if it still stands, they storm what's left." % [s.hex_name(to_id), s.hex_name(to_id)] if s.map.rules >= 19 else "Second wave: you also attack %s directly. If that assault takes it, this surge stays where it broke through; if not, it storms what's left." % s.hex_name(to_id), 13, Style.GOLD.lightened(0.2), "italic")
		sw.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sw.custom_minimum_size = Vector2(300, 0)
		_box.add_child(sw)
	var most: int = s.surge_most(from_id)
	var n0: int = s.surge_count(from_id)
	var shown: int = most if n0 <= 0 else n0
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.add_child(Style.chip(" − ", func(): s.set_surge_count(from_id, shown - 1), Style.CREAM, 17))
	_slider = HSlider.new()
	_slider.min_value = 1
	_slider.max_value = most
	_slider.step = 1
	_slider.value = shown
	_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_slider.custom_minimum_size = Vector2(100, 28)
	_slider.value_changed.connect(func(v):
		if not _building:
			s.set_surge_count(from_id, int(v)))
	row.add_child(_slider)
	row.add_child(Style.chip(" + ", func(): s.set_surge_count(from_id, shown + 1), Style.CREAM, 17))
	var nl := Style.label("all" if n0 <= 0 else "%d" % shown, 24, Style.GOLD, "display")
	nl.custom_minimum_size = Vector2(44, 0)
	nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(nl)
	_box.add_child(row)
	var into_pass: bool = s.map.rules >= 17 and MapLib.column_cap(s.map, to_id, s.world.round) > 0 ## (v2.8: this round's, mud too)
	if n0 > 0:
		_box.add_child(Style.label("Up to %d push on (fewer if the battle costs more); the rest hold %s." % [shown, s.hex_name(from_id)], 14, Style.PARCH))
	elif WeatherFacts.surge_line(s, from_id, to_id) != "":
		_box.add_child(Style.label(WeatherFacts.surge_line(s, from_id, to_id), 14, Style.PARCH)) ## v2.8: mud holds the surge's column too
	elif into_pass:
		_box.add_child(Style.label("%s is a pass: no more than %d push on; the rest hold %s." % [s.hex_name(to_id), MapLib.column_cap(s.map, to_id, s.world.round), s.hex_name(from_id)], 14, Style.PARCH))
	else:
		_box.add_child(Style.label("Everyone who survives pushes on but the one who stays to hold %s." % s.hex_name(from_id), 14, Style.PARCH))
	var act := HBoxContainer.new()
	act.add_theme_constant_override("separation", 6)
	act.add_child(Style.chip("All who can", func(): s.set_surge_count(from_id, 0), Style.CREAM, 14))
	act.add_child(Style.chip("Cancel surge", func():
		gs.edit_order("", "")
		var i0: int = gs._attack_into(from_id)
		if i0 >= 0:
			s.set_surge(i0, "")
		Audio.sfx("unplace"), Style.CRIMSON.lightened(0.3), 14))
	_box.add_child(act)
	_box.add_child(_ok_button())
	_building = false
	reset_size()
	gs.place_order_card(self, from_id, to_id)


func show_move(a: String, b: String) -> void:
	kind = "move"
	from_id = a
	to_id = b
	visible = a != "" and session.move_index(a, b) >= 0
	if visible:
		rebuild()


func _rebuild_move() -> void:
	var s = session
	var idx: int = s.move_index(from_id, to_id)
	if idx < 0:
		visible = false
		return
	_building = true
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	var m: Dictionary = s.my_moves()[idx]
	var h := HBoxContainer.new()
	var t := Style.label("%s ➜ %s" % [s.hex_name(from_id), s.hex_name(to_id)], 20, Style.CREAM, "display")
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(t)
	h.add_child(Style.chip("✕", func(): gs.edit_order("", ""), Style.MUTED, 13))
	_box.add_child(h)
	_box.add_child(Style.label("March to reinforce — one land, no further", 14, Style.PARCH, "italic"))
	var mx: int = maxi(1, s.can_move_from(from_id, idx))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.add_child(Style.chip(" − ", func(): _set_move(int(m["n"]) - 1), Style.CREAM, 17))
	_slider = HSlider.new()
	_slider.min_value = 1
	_slider.max_value = mx
	_slider.step = 1
	_slider.value = int(m["n"])
	_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_slider.custom_minimum_size = Vector2(100, 28)
	_slider.value_changed.connect(func(v):
		if not _building:
			_set_move(int(v)))
	row.add_child(_slider)
	row.add_child(Style.chip(" + ", func(): _set_move(int(m["n"]) + 1), Style.CREAM, 17))
	var n := Style.label("%d" % int(m["n"]), 26, Style.GOOD, "display")
	n.custom_minimum_size = Vector2(40, 0)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(n)
	_box.add_child(row)
	var w = s.maneuver_world()
	_box.add_child(Style.label("%s keeps %d · %s will hold %d" % [s.hex_name(from_id), w.get_territory(from_id).held(), s.hex_name(to_id), w.get_territory(to_id).held()], 15, Style.PARCH))
	var act := HBoxContainer.new()
	act.add_theme_constant_override("separation", 6)
	act.add_child(Style.chip("Cancel march", func():
		gs.edit_order("", "")
		s.remove_move(idx)
		Audio.sfx("unplace"), Style.CRIMSON.lightened(0.3), 14))
	_box.add_child(act)
	_box.add_child(_ok_button())
	_building = false
	reset_size()
	gs.place_order_card(self, from_id, to_id)


func _set_move(v: int) -> void:
	var idx: int = session.move_index(from_id, to_id)
	if idx < 0:
		return
	session.set_move(idx, v)
	if gs != null and gs.has_method("march_restated"):
		gs.march_restated(from_id, to_id)
	Audio.sfx("place", -8.0)


var _sliding := false ## v2.9.1: the count's slider is being dragged: the card waits for the hand to let go
var _sliding_key := "" ## (the order it was dragged on: another order's card is built as ever)
var _count: Label = null


func rebuild() -> void:
	if _sliding and _sliding_key == from_id + ">" + to_id and visible and _slider != null and is_instance_valid(_slider) and kind == "attack":
		## v2.9.1 (round 8, F11: "a slow drag on the attack-card slider didn't move it; the +/- buttons worked"): every
		## step of the drag rebuilt the card, and the new slider was not the one under the hand, so the drag ended at
		## its first step. While the hand is on it, only the count changes; the card is rebuilt when it lets go
		var i0: int = session.packet_index(from_id, to_id)
		if i0 >= 0 and _count != null and is_instance_valid(_count):
			_count.text = "%d" % (session.sheet().packets[i0] as Types.Packet).strength
		return
	if kind == "move":
		_rebuild_move()
		return
	if kind == "surge":
		_rebuild_surge()
		return
	var s = session
	var idx: int = s.packet_index(from_id, to_id)
	if idx < 0:
		visible = false
		return
	_building = true
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	var p: Types.Packet = s.sheet().packets[idx]
	if gs != null and gs.has_method("_clear_banner"):
		gs._clear_banner() ## v2.7: the phase's banner gives way to the card (a quick click put it over the card's title)
	var h := HBoxContainer.new()
	var t := Style.label("%s ➜ %s" % [s.hex_name(from_id), s.hex_name(to_id)], 20, Style.CREAM, "display")
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(t)
	h.add_child(_tall(Style.chip("✕", func(): gs.edit_order("", ""), Style.MUTED, 15)))
	_box.add_child(h)
	var mx: int = maxi(1, s.max_attack(from_id, to_id, idx))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.add_child(_tall(Style.chip(" − ", func(): _set_strength(p.strength - 1), Style.CREAM, 18)))
	_slider = HSlider.new()
	_slider.min_value = 1
	_slider.max_value = mx
	_slider.step = 1
	_slider.value = p.strength
	_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_slider.custom_minimum_size = Vector2(100, 28)
	_slider.value_changed.connect(func(v):
		if not _building:
			_set_strength(int(v)))
	_slider.drag_started.connect(func():
		_sliding = true
		_sliding_key = from_id + ">" + to_id)
	_slider.drag_ended.connect(func(_changed: bool):
		_sliding = false
		rebuild())
	row.add_child(_slider)
	row.add_child(_tall(Style.chip(" + ", func(): _set_strength(p.strength + 1), Style.CREAM, 18)))
	var n := Style.label("%d" % p.strength, 26, Style.GOLD, "display")
	_count = n
	n.custom_minimum_size = Vector2(40, 0)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(n)
	_box.add_child(row)
	## v2.7: how many go and how many stay home, first and big: the game in one line
	var home: int = s.projected_world().get_territory(from_id).held()
	var open: Dictionary = {}
	for o in Tutorial.open_lands(s):
		if str(o["land"]) == from_id:
			open = o
	var sent_all: int = 0
	for raw in s.sheet().packets:
		if (raw as Types.Packet).from_id == from_id:
			sent_all += (raw as Types.Packet).strength
	var go_txt: String = ("%d go" % p.strength) if sent_all == p.strength else ("%d go here, %d in all" % [p.strength, sent_all])
	## v2.8.7 (round 7, M1: "11 go · Highcourt keeps 4 at home" beside a token of 11 read as 11 of 11 going and 4
	## staying): what stays is named for what it is: the garrison (the shield), when nobody who could march stays
	## v2.8.7 (M1): what stays, named as the garrison when men are dug in there (a land with none dug in keeps its one
	## man back, as ever: "keeps 1 at home")
	var left_ts: Types.TerritoryState = s.projected_world().get_territory(from_id)
	var left: Array = Income.home_split(left_ts)
	var keep_txt: String = home_words(s.hex_name(from_id), int(left[0]), left_ts.garrison if left_ts != null else 0)
	_home_line = Style.label("%s · %s" % [go_txt, keep_txt] if keep_txt != "" else "%s · %s keeps %d at home" % [go_txt, s.hex_name(from_id), home], 19, Style.CRIMSON.lightened(0.42) if not open.is_empty() else Style.CREAM, "bold")
	_box.add_child(_home_line)
	_box.add_child(piles(p.strength, home, Style.seat_color(s.planner), not open.is_empty())) ## v2.9 (pitch 1)
	_danger_line = null
	if not open.is_empty():
		_danger_line = Style.label(reach_said(s, from_id, to_id, open), 16, Style.CRIMSON.lightened(0.5), "italic")
		_danger_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_danger_line.custom_minimum_size = Vector2(300, 0)
		_box.add_child(_danger_line)
	else:
		## v2.8.3 (a third first-time player lost four lands to walk-ins and "never saw how much to leave behind"):
		## the biggest force that could reach the land left behind this round, beside what stays
		var th: Dictionary = BoardFacts.threat_on(s.world, s.map, s.planner, from_id, {to_id: true})
		if not th.is_empty() and int(th["max"]) > 0:
			var reach := Style.label(reach_said(s, from_id, to_id, th), 15, Style.PARCH, "italic")
			reach.name = "ReachLine"
			reach.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			reach.custom_minimum_size = Vector2(300, 0)
			reach.tooltip_text = "Every man they could march from their lands beside %s, and the most they could place on those lands first. Keep more than that at home, or expect a walk-in." % s.hex_name(from_id)
			reach.mouse_filter = Control.MOUSE_FILTER_PASS
			_box.add_child(reach)
	if s.max_attack(from_id, to_id, idx) < s.max_send(from_id, idx):
		var mud: String = WeatherFacts.cap_line(s, from_id, to_id, s.max_attack(from_id, to_id, idx)) ## v2.8
		var pl := Style.label(mud if mud != "" else "A pass: no more than %d may storm it from %s. Attack from another land too to bring more." % [s.max_attack(from_id, to_id, idx), s.hex_name(from_id)], 15, WeatherFacts.colour("mud") if mud != "" else Style.GOLD.darkened(0.1), "italic")
		pl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pl.custom_minimum_size = Vector2(300, 0)
		_box.add_child(pl)
	var d: Dictionary = s.expected_defense(to_id)
	var o: Dictionary = s.odds_into(to_id, int(d["now"])) ## v2.3: two lands at it are two fronts, priced so
	var total: int = int(o["total"])
	var odds_row := HBoxContainer.new()
	odds_row.add_theme_constant_override("separation", 8)
	odds_row.add_child(Style.label("Odds", 17, Style.PARCH))
	## v2.7: the word from the number shown beside it (OddsSaid), so "toss-up" never stands beside 70%
	var said: String = OddsSaid.of(o)
	_odds_word = Style.label(said.to_upper(), 21, OddsSaid.colour(said, Style.CREAM), "display")
	odds_row.add_child(_odds_word)
	_odds_pct = null
	if int(d["now"]) > 0:
		_odds_pct = Style.label("%d%%" % OddsSaid.pct(float(o["p"])), 17, OddsSaid.colour(said, Style.CREAM), "bold")
		odds_row.add_child(_odds_pct)
	## v2.8.7 (round 7, M7: "LIKELY 87%" big, "If they reinforce fully (9): likely, 70%" small two lines down, and
	## the player lost to the second): the reinforced figure stands in the headline, at its size
	_odds_reinf = null
	if int(d["ceiling"]) > int(d["now"]) and int(d["now"]) > 0:
		var o_full: Dictionary = s.odds_into(to_id, int(d["ceiling"]))
		var said_full: String = OddsSaid.of(o_full)
		_odds_reinf = Style.label("· %d%% if reinforced to %d" % [OddsSaid.pct(float(o_full["p"])), int(d["ceiling"])], 17, OddsSaid.colour(said_full, Style.CREAM), "bold")
		_odds_reinf.name = "OddsReinforced"
		_odds_reinf.tooltip_text = "If %s puts every recruit possible on %s before the battle (%d there): %s, %d%%. The first figure is against the %d there now." % [s.name_of(s.world.get_territory(to_id).owner), s.hex_name(to_id), int(d["ceiling"]), said_full, OddsSaid.pct(float(o_full["p"])), int(d["now"])]
		_odds_reinf.mouse_filter = Control.MOUSE_FILTER_PASS
		odds_row.add_child(_odds_reinf)
	if int(d["now"]) <= 0:
		## v2.11 ("CERTAIN" for the empty Gate, and Quill marched there too: 3 of her 6 lost in the scramble)
		var alone := Style.label("· if nobody else marches there", 17, Style.PARCH, "italic")
		alone.name = "IfAlone"
		odds_row.add_child(alone)
	_box.add_child(odds_row)
	## v2.8.1 (a first-time player, 9 Dec: "10 against 7" read as a toss-up for no reason): what the odds are against,
	## the men dug in and the walls that fire a longer line counted out, when there are any
	var tts: Types.TerritoryState = s.world.get_territory(to_id)
	var why: Array = []
	if tts != null and tts.garrison > 0 and int(d["now"]) > 0:
		why.append("%d in the field and %d dug in (the shield)" % [maxi(0, int(d["now"]) - tts.garrison), tts.garrison])
	if int(d["now"]) > 0 and MapLib.defender_bonus(s.world, s.map, to_id) > 0:
		why.append("a capital's walls" if MapLib.is_capital(s.world, s.map, to_id) else "a fortress's walls")
	if not why.is_empty():
		var against := Style.label("Against %d in %s: %s" % [int(d["now"]), s.hex_name(to_id), ", ".join(why)], 15, Style.PARCH, "italic")
		against.name = "Against"
		against.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		against.custom_minimum_size = Vector2(300, 0)
		against.tooltip_text = "The shield beside a land's number is its garrison: men dug in, who never march but defend with the rest (they fall last). A capital or a fortress fires a longer line. How to Play: Digging in, Capitals."
		against.mouse_filter = Control.MOUSE_FILTER_PASS
		_box.add_child(against)
	## v2.8.2 (a second first-time player: "5%" priced the assault on Sound, and his column was beaten on the road
	## by Quill's 7 coming the other way, a fight the card never named): when the land's owner has men who could march,
	## the card says the road may come first
	## (v2.9.3, the release-candidate run's Road player: "If Neutral marches on Docks…": a neutral land never marches)
	if tts != null and tts.owner != s.planner and tts.owner != Types.UNOCCUPIED and tts.owner != "neutral" and tts.armies >= 1:
		var road := Style.label("If %s marches on %s this round, the columns meet on the road first: the odds above are for the walls, after." % [s.name_of(tts.owner), s.hex_name(from_id)], 15, Style.PARCH, "italic")
		road.name = "RoadLine"
		road.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		road.custom_minimum_size = Vector2(300, 0)
		road.tooltip_text = "Two columns marching on each other across one border meet between the lands (a border clash) before either reaches the other's walls. Only what is left of the winner goes on (How to Play: Battles)."
		road.mouse_filter = Control.MOUSE_FILTER_PASS
		_box.add_child(road)
	if total != p.strength:
		var fronts: String = ("%d in all, from %d lands: each a front" % [total, int(o["fronts"])]) if int(o["fronts"]) > 1 and s.map.rules >= 21 else "%d in all with your other attacks" % total
		_box.add_child(Style.label(fronts, 15, Style.PARCH, "italic"))
	if p.surge_to != "":
		var sn: int = s.surge_count(to_id)
		var sc := _tall(Style.chip("then surge → %s (%s)" % [s.hex_name(p.surge_to), "all" if sn <= 0 else str(sn)], func(): gs.edit_order(to_id, p.surge_to), Style.GOLD, 15))
		sc.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		_box.add_child(sc)
	## v2.8.1: a standing order to charge is the card's loudest line, folded or not (the play critic on b2a5766: set
	## once, the order is remembered for the next attack, and it sat under More in plain words; a charge on a sure
	## thing is a gamble nobody chose)
	if p.stance == Combat.STANCE_CHARGE and s.map.battle == Combat.MODE_VOLLEYS:
		var ch := Style.label("⚔  If it turns: CHARGE", 17, Style.CRIMSON.lightened(0.35), "bold")
		ch.name = "ChargeSet"
		ch.tooltip_text = "Your officers' standing order on this attack (change it under More):\n" + Combat.stance_help(Combat.STANCE_CHARGE)
		ch.mouse_filter = Control.MOUSE_FILTER_PASS
		_box.add_child(ch)
	## v2.9.3 (round 11, F5: "5 sent and 1 reserve called up" surprised him; the director's window at 77cf563 found
	## the words for it only under More): where his officers may call reserves, the one line that matters stands on
	## the card at rest
	if s.map.battle == Combat.MODE_VOLLEYS and p.stance not in ["", Combat.STANCE_HOLD, Combat.STANCE_CAREFUL] and int(d["now"]) > 0:
		var res_rest: int = s.reserves_at(from_id)
		if res_rest > 0:
			var rl := Style.label("If it turns, your officers may call up the %d still in %s, beyond the slider (the order is under More)." % [res_rest, s.hex_name(from_id)], 15, Style.GOLD.darkened(0.1), "italic")
			## ("your", not "his": the line above this one is about the enemy marshal, and "his officers" read as that marshal's)
			rl.name = "ReservesAtRest"
			rl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			rl.custom_minimum_size = Vector2(300, 0) ## (as the card's other wrapped lines: without a width it stood 2256 px tall)
			_box.add_child(rl)
	## v2.7: the rest, folded under More
	var mid := HBoxContainer.new()
	mid.add_theme_constant_override("separation", 6)
	var more := _tall(Style.chip(("Less ▴" if more_open else "More ▾"), func():
		more_open = not more_open
		rebuild(), Style.PARCH, 15))
	more.name = "More"
	more.tooltip_text = ("Fold the extra lines away again" if more_open else "If they reinforce, the reserves at home, Fortune, what your officers do if it turns, and a surge onward")
	mid.add_child(more)
	var rm := _tall(Style.chip("Cancel attack", func():
		gs.edit_order("", "")
		gs.attack_called_off(idx)
		Audio.sfx("unplace"), Style.CRIMSON.lightened(0.3), 15))
	mid.add_child(rm)
	_box.add_child(mid)
	_more_box = VBoxContainer.new()
	_more_box.add_theme_constant_override("separation", 5)
	_more_box.visible = more_open
	_box.add_child(_more_box)
	var keep_box: VBoxContainer = _box
	_box = _more_box
	if int(d["ceiling"]) > int(d["now"]):
		var o2: Dictionary = s.odds_into(to_id, int(d["ceiling"]))
		_box.add_child(Style.label("If they reinforce fully (%d): %s, %d%%" % [d["ceiling"], OddsSaid.of(o2), OddsSaid.pct(float(o2["p"]))], 15, Style.PARCH, "italic"))
	## v1.9: Fortune, both sides of this fight: who could have a bad exchange thrown again
	if s.map.fortune and s.map.battle == Combat.MODE_VOLLEYS:
		var owner: String = s.world.get_territory(to_id).owner
		var mine: int = int(s.world.players[s.planner].fortune) if s.world.players.has(s.planner) else 0
		var theirs: int = int(s.world.players[owner].fortune) if s.world.players.has(owner) and owner != "neutral" else 0
		var bits: Array = []
		if mine > 0:
			bits.append("you ✦%d" % mine)
		if theirs > 0:
			bits.append("%s ✦%d" % [s.name_of(owner).get_slice(" ", s.name_of(owner).get_slice_count(" ") - 1), theirs])
		if not bits.is_empty():
			var fl := Style.label("Fortune: " + "  ·  ".join(bits), 15, Style.GOLD.lightened(0.2), "italic")
			fl.tooltip_text = fortune_words(mine, s.name_of(owner) if owner != "neutral" else "", theirs)
			fl.name = "FortuneLine"
			fl.mouse_filter = Control.MOUSE_FILTER_PASS
			_box.add_child(fl)
	## standing orders for the battle calls you don't make yourself
	if s.map.battle == Combat.MODE_VOLLEYS:
		var reserves: int = s.reserves_at(from_id)
		## v2.9.2 (round 11: "With the 5 reserves thrown in: likely, 93%" still on the card after "Fall back if it
		## turns"): under that order, or To the last man, the officers never call the reserves (Combat._judge)
		var calls_them: bool = p.stance not in ["", Combat.STANCE_HOLD, Combat.STANCE_CAREFUL]
		if reserves > 0 and int(d["now"]) > 0 and calls_them:
			var o3: Dictionary = s.odds(total + reserves, int(d["now"]), to_id)
			_box.add_child(Style.label("With the %s thrown in: %s, %d%%" % ["1 reserve" if reserves == 1 else "%d reserves" % reserves, OddsSaid.of(o3), OddsSaid.pct(float(o3["p"]))], 15, Style.GOLD.darkened(0.1), "italic"))
		var st_row := HBoxContainer.new()
		st_row.add_theme_constant_override("separation", 6)
		## v2.8.2 (a second first-time player never learned what "turns" meant): the words say it on hover
		var turns := Style.label("If it turns:", 15, Style.PARCH)
		turns.name = "TurnsLabel"
		turns.mouse_filter = Control.MOUSE_FILTER_PASS
		turns.tooltip_text = "How your officers answer when the fight turns: after every exchange of three volleys there is a call (press on, throw in the reserves, charge or fall back), and when you aren't watching the battle they make it by this order. Watching it, you make each call yourself."
		st_row.add_child(turns)
		var pick := OptionButton.new()
		pick.add_theme_font_size_override("font_size", 15)
		pick.custom_minimum_size = Vector2(0, Style.CHIP_H)
		pick.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var cur: String = p.stance if p.stance != "" else Combat.STANCE_HOLD
		var stances: Array = Combat.stances_for(s.map) ## v2.8: and the Charge, where the table plays it
		for i in stances.size():
			var st: String = stances[i]
			pick.add_item(("⚔ " if st == Combat.STANCE_CHARGE else "") + Combat.stance_name(st), i)
			pick.set_item_tooltip(i, Combat.stance_help(st))
			if st == cur:
				pick.select(i)
		pick.tooltip_text = "What your officers do when you aren't watching the battle.\n" + Combat.stance_help(cur)
		if cur == Combat.STANCE_CHARGE:
			pick.add_theme_color_override("font_color", Style.CRIMSON.lightened(0.35))
		pick.item_selected.connect(func(i: int):
			s.set_stance(idx, stances[i])
			Audio.sfx("click", -6.0)) ## (the session's changed rebuilds the card: its charge line comes and goes with the pick)
		st_row.add_child(pick)
		_box.add_child(st_row)
		## v2.9.1 (round 8, F7: "the options have no explanations, and picking one changed nothing on the card"; and
		## "Officer's judgment threw in my home reserves", The Gate left at 0): the pick's meaning stands on the card,
		## and where it may call the reserves, from where and what that land would keep
		## v2.9.2 (round 11: reserves were called up under "Officer's judgment", an order the player never chose): the
		## order every new column starts with says so, where the player first meets it
		var first_order: bool = cur == str(s._setting("stance", Combat.STANCE_JUDGMENT))
		var ml := Style.label(("%s, the order every new column starts with: " % Combat.stance_name(cur) if first_order else "") + stance_said(s, cur, from_id), 14, Style.PARCH, "italic")
		ml.name = "StanceLine"
		ml.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ml.custom_minimum_size = Vector2(300, 0)
		_box.add_child(ml)
	if p.surge_to == "" and s.map.surges:
		var sb := _tall(Style.chip("Surge onward…", func(): gs.begin_surge_pick(idx), Style.PARCH, 15))
		sb.tooltip_text = "If this wins, the men who took %s push on into a land next to it — after every other battle. Or drag from %s to the next land." % [s.hex_name(to_id), s.hex_name(to_id)]
		sb.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		_box.add_child(sb)
	_box = keep_box
	_box.add_child(_ok_button())
	_building = false
	reset_size()
	gs.place_order_card(self, from_id, to_id)


func _ok_button() -> Button:
	## done with this order: close the card (the ✕ only closes it; this one is where the eye ends)
	## v2.4: and let go of the land it came from (the owner: after a click-click order, OK left the source
	## picked, so the next click beside it ordered another march from there)
	var ok := Style.chip("✓  OK", func():
		Audio.sfx("click", -6.0)
		gs.order_done(), Style.GOOD, 17)
	ok.custom_minimum_size = Vector2(0, 38)
	ok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ok.tooltip_text = "Keep this order, close the card and let go of %s (Enter)" % session.hex_name(gs.selected if gs.selected != "" else from_id)
	return ok


func piles(go: int, stay: int, colour: Color, open: bool) -> Control:
	## v2.9 (pitch 1, "Open doors, live": "the attack card shows the column as two piles: go and stay"): one bar, the
	## men going in the commander's colour, the men staying in parchment (crimson-edged when the land is left open),
	## each as wide as its share, each with its count
	var h := HBoxContainer.new()
	h.name = "Piles"
	h.add_theme_constant_override("separation", 3)
	h.custom_minimum_size = Vector2(300, 28)
	for pr in [[go, "GO", colour.darkened(0.15), Style.CREAM], [stay, "STAY", Style.PARCH, Color(0.16, 0.1, 0.05)]]:
		var pc := PanelContainer.new()
		pc.name = str(pr[1])
		var edge: Color = Style.CRIMSON if (open and str(pr[1]) == "STAY") else Color(0, 0, 0, 0.35)
		pc.add_theme_stylebox_override("panel", Style.flat(pr[2], edge, 2, 4, 2))
		pc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pc.size_flags_stretch_ratio = maxf(0.0001, float(pr[0]))
		var l := Style.label("%d %s" % [int(pr[0]), str(pr[1])], 15, pr[3], "bold")
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		## (never clipped: the smaller pile is at least as wide as its words, the larger takes the rest)
		## (v2.11: "1 STAY" was cut by its own rim: the words' width is asked for)
		pc.custom_minimum_size.x = Style.font("bold").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x + 14.0
		pc.add_child(l)
		pc.visible = int(pr[0]) > 0
		h.add_child(pc)
	h.tooltip_text = "%d go, %d stay at home. Change how many go on the card." % [go, stay]
	h.mouse_filter = Control.MOUSE_FILTER_PASS
	_piles = h
	return h


static func stance_said(s: Node, stance: String, from_id: String) -> String:
	## the standing order's meaning, in a line; and when it may throw in the reserves, which and what stays
	var out: String = Combat.stance_help(stance)
	if not (stance in [Combat.STANCE_BOLD, Combat.STANCE_JUDGMENT, Combat.STANCE_CHARGE]):
		return out
	var reserves: int = s.reserves_at(from_id)
	if reserves <= 0:
		return out + " %s has no reserves left to send." % s.hex_name(from_id)
	var ts: Types.TerritoryState = s.projected_world().get_territory(from_id)
	var keeps: int = (ts.armies + ts.garrison - reserves) if ts != null else 0
	## v2.9.3 (round 11, F5: "5 sent and 1 reserve called up": he hadn't seen that the default sends more than the
	## slider): said as men beyond the slider, where the order is first shown
	return out + " Beyond the men on the slider, he may call up the %d still in %s: called, they march too, and %s keeps %d." % [reserves, s.hex_name(from_id), s.hex_name(from_id), keeps]


static func reach_said(s: Node, from_id: String, to_id: String, th: Dictionary) -> String:
	## v2.9.1 (round 8, F6: "the Ridge badge showed ⚔6 while the attack card said 'could bring up to 3 from Beacon'",
	## and "up to 5 from Ridge" didn't say which land it threatened): the land threatened, every land the number is
	## summed over, and, where the map's ⚔ counts more, why: it counts the land this column marches on too
	var who: String = s.name_of(str(th.get("by", th.get("owner", ""))))
	var froms: String = BoardFacts.froms_said(th.get("froms", [str(th.get("from", ""))]), s.hex_name)
	var out: String = "%s could bring up to %d against %s, from %s." % [who, int(th["max"]), s.hex_name(from_id), froms]
	var all: Dictionary = BoardFacts.threat_on(s.projected_world(), s.map, s.planner, from_id)
	if not all.is_empty() and int(all["max"]) > int(th["max"]) and str(all["owner"]) == str(th.get("by", th.get("owner", ""))):
		## v2.11 (round ten: "up to 10 against Shoal, from The Strait. Counting The Strait too": the 10 was The Strait's, and
		## the rest came from Dune): the lands added are the ones not said yet
		var said: Array = th.get("froms", [str(th.get("from", ""))])
		var also: Array = (all.get("froms", []) as Array).filter(func(x): return not said.has(x))
		var why: String = ", the land this column marches on" if also == [to_id] else ""
		out += " Counting %s too%s: up to %d (the map's ⚔)." % [BoardFacts.froms_said(also, s.hex_name) if not also.is_empty() else s.hex_name(to_id), why, int(all["max"])]
	return out


static func home_words(land: String, march: int, garrison: int) -> String:
	## what a land keeps once its columns are gone: its garrison alone, or the garrison and men who could still march
	if garrison > 0 and march <= 0:
		return "%s keeps its garrison of %d at home" % [land, garrison]
	if garrison > 0:
		## v2.9.1 (round 8, F6: the badge read 5 and the card "keeps 6"): the token's own two numbers first, in its
		## order (the big number, then the shield), and their sum named as what it is
		return "%s keeps %d who could march + %d in the garrison: %d at home" % [land, march, garrison, march + garrison]
	return ""


static func _tall(b: Button) -> Button:
	## v2.7: the card's buttons stand as tall as the bar's chips (Style.CHIP_H)
	b.custom_minimum_size.y = maxf(b.custom_minimum_size.y, Style.CHIP_H)
	return b


func _set_strength(v: int) -> void:
	var idx: int = session.packet_index(from_id, to_id)
	if idx < 0:
		return
	session.set_packet_strength(idx, v)
	Audio.sfx("place", -8.0)
	if gs != null and gs.has_method("attack_restated"):
		gs.attack_restated(from_id, to_id) ## v2.8.1: the log's line for this order says the number it now has


static func fortune_words(mine: int, them: String, theirs: int) -> String:
	## v2.8.7 (a wargame veteran: "Fortune: you ✦2 · Oren ✦2", never understood): what a favour is, how one is
	## earned, when it can be spent and by whom (engine/fortune.gd), and what each side holds for this fight
	var w := "Fortune ✦ is a favour banked by bad luck: when the dice have robbed a commander of about half a battle, Fortune owes them one (everyone starts with one, and holds three at most).\nIn a battle you watch, after an exchange that went badly for you, press Fortune (T) and that whole exchange is thrown again: once a battle for each side. Your favours are spent only by you; a rival's officers spend theirs when an exchange swings the fight."
	var held: Array = ["you hold ✦%d" % mine]
	if them != "":
		held.append("%s %s ✦%d" % [them, "holds", theirs])
	return Style.tip_lines(w + "\nFor this fight: " + ", ".join(held) + ".")
