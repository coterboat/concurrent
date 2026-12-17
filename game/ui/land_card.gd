## Floating card beside the selected land: who holds it, reinforce it, strike from it.
extends PanelContainer

const Style := preload("res://game/core/style.gd")
const Income := preload("res://engine/income.gd")
const LandTip := preload("res://game/ui/land_tip.gd") ## v2.8.7 (M1): a land's men, said as the sum they are
const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Combat := preload("res://engine/combat.gd")
const Session := preload("res://game/core/session.gd")
const OddsSaid := preload("res://game/ui/odds_said.gd")
const WeatherFacts := preload("res://game/ui/weather_facts.gd") ## v2.8 (the war lane): the weather's reason on the Attack chip

var session: Node
var gs: Control
var land := ""
var opened_at := 0 ## v2.9.3: when a click on a land last showed this card (msec), for the capital chip's guard
const CAPITAL_GUARD_MS := 800 ## a press on "Make this our capital" this soon after a click on the land is that click
var opened_frame := 0 ## (B-021) and the frame it was shown in
const CAPITAL_GUARD_FRAMES := 2 ## the card must have been on the screen a whole frame before a press on the chip is the player's
var _box: VBoxContainer


func _ready() -> void:
	add_theme_stylebox_override("panel", Style.flat(Color(0.035, 0.05, 0.085, 0.95), Color(Style.GOLD, 0.7), 1, 8, 12))
	mouse_filter = Control.MOUSE_FILTER_STOP
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 5)
	add_child(_box)
	custom_minimum_size = Vector2(290, 0)
	visible = false


static func capital_said(now: String, was: String) -> String:
	return ("%s is our capital now, not %s. Open %s's card to move it back." % [now, was, was]) if was != "" else "%s is our capital now." % now


func capital_guarded() -> bool:
	## B-021: the guard was the clock alone, and a clock means nothing on a box that draws a frame a second: the
	## card is built in the frame the click lands in, and the clicks made while that frame was being drawn arrive
	## in the next one, a second later and past any 800 ms. So the card must also have stood on the screen for a
	## whole frame: a press that arrives before the player could have seen the chip is the click on the land
	return Time.get_ticks_msec() - opened_at < CAPITAL_GUARD_MS or Engine.get_process_frames() - opened_frame < CAPITAL_GUARD_FRAMES


func show_for(id: String) -> void:
	land = id
	opened_at = Time.get_ticks_msec()
	opened_frame = Engine.get_process_frames()
	visible = id != ""
	if visible:
		rebuild()
		_fit.call_deferred() ## wrapped text settles a frame later: place it again, clear of the land


func rebuild() -> void:
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	if land == "" or session.world == null:
		visible = false
		return
	var s = session
	var ts: Types.TerritoryState = s.world.get_territory(land)
	var td: Types.TerritoryDef = s.map.get_territory(land)
	var mine: bool = ts.owner == s.planner
	var planning: bool = s.phase == Session.Phase.PLANNING
	if s.phase == Session.Phase.MANEUVER:
		_rebuild_maneuver(ts, td, mine)
		return
	## header
	var h := HBoxContainer.new()
	var dot := _Dot.new()
	dot.pid = ts.owner
	dot.custom_minimum_size = Vector2(22, 22)
	h.add_child(dot)
	var t := Style.label(td.display_name, 22, Style.CREAM, "display")
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(t)
	h.add_child(Style.chip("✕", func(): gs.select(""), Style.MUTED, 13))
	_box.add_child(h)
	var reg := ""
	if td.region != "":
		reg = "%s  +%d" % [s.map.region_names.get(td.region, td.region), int(s.map.region_bonus.get(td.region, 0))]
	var who: String = "Empty land" if ts.owner == Types.UNOCCUPIED else s.name_of(ts.owner)
	_box.add_child(Style.label(("%s  ·  %s" % [who, reg]) if reg != "" else who, 15, Style.PARCH, "italic"))
	for row in _trait_rows(s, ts, td):
		_box.add_child(row)
	if not mine:
		var d: Dictionary = s.expected_defense(land)
		if ts.owner != Types.UNOCCUPIED:
			var sp: Array = Income.home_split(ts)
			var line: String = LandTip.men_words(int(sp[0]), int(sp[1]))
			if int(d["ceiling"]) > int(d["now"]):
				line += "  ·  could reach %d" % d["ceiling"]
			_box.add_child(Style.label(line, 17, Style.CREAM, "bold"))
		if planning and s.plan_step == "reinforce":
			_box.add_child(Style.label("Attacks come in the orders phase, once your recruits are placed.", 14, Style.MUTED, "italic"))
		elif planning:
			var any := false
			for n in MapLib.neighbors(s.map, land):
				if s.world.get_territory(n).owner == s.planner:
					_box.add_child(_strike_row(n, land, true))
					any = true
			if not any:
				_box.add_child(Style.label("None of your lands border it.", 15, Style.MUTED, "italic"))
		_fit()
		return
	## ours
	if s.capital_choosable() and s.capital_shown(s.planner) != land:
		var cb := Style.chip("★  Make this our capital", func():
			## v2.9.3 (the third Capital-war player: three quick clicks on Throne to place recruits, and the capital moved
			## from Marsh to Throne unasked: the card opened under the pointer, and a click meant for the land pressed
			## this). A press within CAPITAL_GUARD_MS of a click on the land is that click; and the change is said aloud
			if capital_guarded():
				return
			var was: String = s.capital_shown(s.planner)
			var here: String = s.hex_name(land) ## (named first: set_capital refreshes the screen, which may close this card)
			var err: String = s.set_capital(land)
			if err == "":
				Audio.sfx("order_attack", -4.0)
				gs.log_line("%s is our capital." % here, Style.GOLD)
				gs._toast(capital_said(here, s.hex_name(was) if was != "" else ""))
			rebuild(), Style.GOLD, 15)
		cb.tooltip_text = "Your capital pays 2 recruits a round, its defenders fire a line of six, and one more man digs in. If it falls, the captor takes half your cards and raises 3 troops there."
		_box.add_child(cb)
	var placed: int = s.placed_on(land)
	## v2.8.3 (a third first-time player: "0 armies · 1 in the garrison (+3 arriving)" beside a token of 3): the
	## card counts the recruits placed in, as the token does, and says how many of them are new
	var sp2: Array = Income.home_split(with_placed(ts, placed))
	var line2: String = LandTip.men_words(int(sp2[0]), int(sp2[1]))
	if placed > 0:
		line2 += "  (%d of them just placed)" % placed
	## v2.9.1 (round 8, F6: the token read 3 and the card "9 armies + 1 in the garrison"): the token counts who will
	## still be here once the columns march; the card says how many of these are marching out
	var going := 0
	if planning:
		for raw in s.sheet().packets:
			if (raw as Types.Packet).from_id == land:
				going += (raw as Types.Packet).strength
	_box.add_child(Style.label(line2, 17, Style.CREAM, "bold"))
	if going > 0:
		var gl := Style.label("%d march out this round: the token and its shield count the %d who stay" % [going, int(sp2[0]) + int(sp2[1]) - going], 14, Style.PARCH, "italic")
		gl.name = "GoingLine"
		_box.add_child(gl)
	if planning and s.plan_step == "orders":
		## the recruits are placed; the card is about the orders now
		pass
	else:
		_box.add_child(_recruit_row(land, placed))
	if not planning or s.plan_step == "reinforce":
		_fit()
		return
	_orders_rows(land, ts)


func _recruit_row(land: String, placed: int) -> HBoxContainer:
	var s = session
	var pr := HBoxContainer.new()
	pr.add_theme_constant_override("separation", 6)
	pr.add_child(Style.label("Recruits", 16, Style.GOLD, "bold"))
	pr.add_child(Style.chip("  −  ", func(): gs.place(land, -1), Style.CREAM, 18))
	var q := Style.label("+%d" % placed, 22, Style.GOLD, "display")
	q.custom_minimum_size = Vector2(44, 0)
	q.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pr.add_child(q)
	pr.add_child(Style.chip("  +  ", func(): gs.place(land, 1), Style.CREAM, 18))
	pr.add_child(Style.label("room %d" % maxi(0, s.place_cap(land) - placed), 14, Style.MUTED))
	return pr


func _orders_rows(land: String, ts: Types.TerritoryState) -> void:
	var s = session
	var sends: int = s.max_send(land)
	var note := "%d can march" % sends
	note += " (the garrison holds the land)"
	_box.add_child(Style.label(note, 14, Style.MUTED, "italic"))
	var rows := 0
	for n in MapLib.neighbors(s.map, land):
		if s.world.get_territory(n).owner != s.planner:
			_box.add_child(_strike_row(land, n, false))
			rows += 1
	for n in MapLib.neighbors(s.map, land):
		if s.world.get_territory(n).owner == s.planner and s.world.round > 1 and not s.map.maneuvers:
			_box.add_child(_move_row(land, n)) ## v1.3 games march in the regroup phase instead
	if rows > 0:
		_box.add_child(Style.label("Tip: click an enemy land, or drag onto it.", 13, Style.MUTED, "italic"))
	_fit()


func _rebuild_maneuver(ts: Types.TerritoryState, td: Types.TerritoryDef, mine: bool) -> void:
	## the regroup phase: where can this land's soldiers march?
	var s = session
	var h := HBoxContainer.new()
	var dot := _Dot.new()
	dot.pid = ts.owner
	dot.custom_minimum_size = Vector2(22, 22)
	h.add_child(dot)
	var t := Style.label(td.display_name, 22, Style.CREAM, "display")
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(t)
	h.add_child(Style.chip("✕", func(): gs.select(""), Style.MUTED, 13))
	_box.add_child(h)
	var w = s.maneuver_world()
	var now: Types.TerritoryState = w.get_territory(land)
	var who: String = "Empty land" if ts.owner == Types.UNOCCUPIED else s.name_of(ts.owner)
	_box.add_child(Style.label(who, 15, Style.PARCH, "italic"))
	## v2.4: the men there now; those marching in are told apart (they stay put this phase)
	var inbound := 0
	if mine:
		for m in s.my_moves():
			if str(m["to"]) == land:
				inbound += int(m["n"])
	var sp3: Array = gs.board.shown_split(now, inbound)
	var line: String = LandTip.men_words(int(sp3[0]), int(sp3[1]))
	if inbound > 0:
		line += "  ·  +%d marching in" % inbound
	_box.add_child(Style.label(line, 17, Style.CREAM, "bold"))
	if not mine:
		_fit()
		return
	var can: int = s.can_move_from(land)
	_box.add_child(Style.label("%d can still march out — one land, no further" % can, 14, Style.MUTED, "italic"))
	var any := false
	for n in MapLib.supply_links(s.world, s.map, land): ## v1.7: a port's march may cross the sea
		if s.world.get_territory(n).owner != s.planner:
			continue
		any = true
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var danger := 0
		for e in MapLib.neighbors(s.map, n):
			var es: Types.TerritoryState = s.world.get_territory(e)
			if es.owner != s.planner and es.owner != Types.UNOCCUPIED:
				danger = maxi(danger, es.armies)
		var by_sea: String = " by sea" if not s.map.is_adjacent(land, n) else ""
		var l := Style.label("➜ %s%s  %d%s" % [s.hex_name(n), by_sea, w.get_territory(n).held(), ("  · faces %d" % danger) if danger > 0 else "  · quiet"], 15, Style.CREAM)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.clip_text = true
		row.add_child(l)
		var idx: int = s.move_index(land, n)
		if idx >= 0:
			var b0 := Style.chip("marching %d" % int(s.my_moves()[idx]["n"]), func(): gs.edit_order(land, n), Style.GOOD, 14)
			b0.tooltip_text = "Edit this march"
			row.add_child(b0)
		else:
			var b := Style.chip("March", func(): gs.order_march(land, n), Style.PARCH, 14)
			b.disabled = can < 1
			row.add_child(b)
		_box.add_child(row)
	if not any:
		_box.add_child(Style.label("None of your lands border it.", 14, Style.MUTED, "italic"))
	else:
		_box.add_child(Style.label("Tip: drag from one of your lands onto a neighbour.", 13, Style.MUTED, "italic"))
	_fit()


func _strike_row(from_id: String, to_id: String, from_view: bool) -> Control:
	var s = session
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var ns: Types.TerritoryState = s.world.get_territory(to_id)
	var dot := _Dot.new()
	dot.pid = s.planner if from_view else ns.owner
	dot.custom_minimum_size = Vector2(16, 16)
	row.add_child(dot)
	var d: Dictionary = s.expected_defense(to_id)
	var lbl: String
	if from_view:
		lbl = "from %s" % s.hex_name(from_id)
	else:
		## v2.9.1 (round 8, F6: "Ridge 4" beside a token of 3): the number here is everyone who would defend it,
		## its shield's men too, and says so
		lbl = "%s  %s" % [s.hex_name(to_id), "–" if ns.owner == Types.UNOCCUPIED else "%d defend" % int(d["now"])]
	var l := Style.label(lbl, 16, Style.CREAM)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.clip_text = true
	row.add_child(l)
	var idx: int = s.packet_index(from_id, to_id)
	if idx >= 0:
		var b0 := Style.chip("⚔ %d" % (s.sheet().packets[idx] as Types.Packet).strength, func(): gs.edit_order(from_id, to_id), Style.GOLD, 15)
		b0.tooltip_text = "Edit this attack"
		row.add_child(b0)
		return row
	var mx: int = s.max_attack(from_id, to_id)
	var b := Style.chip("Attack", func(): gs.order_attack(from_id, to_id), Style.CREAM, 15)
	if mx >= 1:
		var o: Dictionary = s.odds(mx, int(d["now"]), to_id)
		## v2.7: the word from the number (OddsSaid: "near certain", not "lock"), the number in its tooltip
		var said: String = OddsSaid.of(o)
		b.text = "Attack · %s" % said
		b.add_theme_color_override("font_color", OddsSaid.colour(said, Style.CREAM))
		b.tooltip_text = (("All %d who can march, against %d now" % [mx, d["now"]]) if mx >= s.max_send(from_id) else ("%d: a pass takes no more from one land. Against %d now" % [mx, d["now"]])) + (": %d%%" % OddsSaid.pct(float(o["p"])) if int(d["now"]) > 0 else "")
	else:
		b.disabled = true
		b.tooltip_text = s._cannot_send(from_id)
	WeatherFacts.dress_attack(s, b, from_id, to_id, mx) ## v2.8: "Storm: no crossing", or mud's cap first in the tooltip
	row.add_child(b)
	return row


func _move_row(from_id: String, to_id: String) -> Control:
	var s = session
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var l := Style.label("%s (yours)" % s.hex_name(to_id), 15, Style.MUTED)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.clip_text = true
	row.add_child(l)
	var r: Types.Regroup = s.sheet().regroup
	if r != null and r.from_id == from_id and r.to_id == to_id:
		row.add_child(Style.label("moving %d" % r.strength, 14, Style.GOLD, "bold"))
	else:
		var b := Style.chip("Move", func(): gs.order_move(from_id, to_id), Style.PARCH, 14)
		b.disabled = s.max_regroup(from_id) < 1
		b.tooltip_text = "One move per round."
		row.add_child(b)
	return row


func _trait_rows(s, ts: Types.TerritoryState, td: Types.TerritoryDef) -> Array:
	## v1.7: what this particular land does, in the words the rules use.
	var out: Array = []
	var cap_of: String = ""
	for pid in s.world.players.keys():
		if s.capital_shown(str(pid)) == land:
			cap_of = str(pid)
	if cap_of != "":
		var whose: String = ("Our capital" if cap_of == s.planner else "%s capital" % Style.owns(s.name_of(cap_of), true)) + "  ·  +%d a round, a fortress" % Income.TREASURY
		out.append(_trait("crown", whose, "Pays %d recruits a round. Its defenders fire a line of %d, not five, and one more man may dig in. Whoever takes it plunders half its commander's cards and raises %d troops there on the spot."
			% [Income.TREASURY, Combat.LINE + 1, 3], Style.GOLD))
	if td.has_trait("fort"):
		out.append(_trait("fort", "Fortress", "Its defenders fire a line of %d, not five, and one more man may dig in here."
			% [Combat.LINE + s.map.fort_bonus], Style.GOLD))
	if td.has_trait("pass"):
		out.append(_trait("pass", "Pass", "No more than %d may storm it from any one land (surges and reserves too), however many you have."
			% [s.map.pass_cap], Style.GOLD))
	if td.has_trait("port"):
		out.append(_trait("port", "Port", "Joined by sea to your other ports: troops may march between them, and supply runs along them.", Style.GOLD))
	if s.map.supply and ts.owner != Types.UNOCCUPIED and not MapLib.in_supply(s.world, s.map, land):
		out.append(_trait("supply", "Cut off", "No road home: it pays no income and takes no recruits until it is joined up again.", Style.CRIMSON.lightened(0.3)))
	return out


func _trait(icon: String, name: String, help: String, tint: Color) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	var i := TextureRect.new()
	i.texture = Style.tex("res://assets/icons/%s.png" % icon)
	i.custom_minimum_size = Vector2(20, 20)
	i.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	i.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	i.modulate = tint
	h.add_child(i)
	var l := Style.label(name, 15, tint, "bold")
	h.add_child(l)
	h.tooltip_text = help
	i.tooltip_text = help
	l.tooltip_text = help
	return h


func _fit() -> void:
	reset_size()
	gs.place_popover(self, land)


class _Dot extends Control:
	const Style := preload("res://game/core/style.gd")
	var pid := ""

	func _draw() -> void:
		if pid == "":
			draw_arc(size * 0.5, 6.0, 0, TAU, 16, Style.PARCH, 1.5)
			return
		Style.draw_shape(self, Style.seat_shape(pid), size * 0.5, minf(size.x, size.y) * 0.42, Style.seat_color(pid), Style.CREAM, 1.2)


static func with_placed(ts: Types.TerritoryState, placed: int) -> Types.TerritoryState:
	## the land as the map draws it while recruits are being placed: its men and the new ones
	if ts == null or placed <= 0:
		return ts
	var t := Types.TerritoryState.new()
	t.owner = ts.owner
	t.armies = ts.armies + placed
	t.garrison = ts.garrison
	return t
