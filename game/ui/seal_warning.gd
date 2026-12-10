## v2.7 the seal's walk-in warning. The play critic (0b2fe07): "when you seal orders that strip a land your own
## threat line marks as in danger, show one 'this is the walk-in' preview on that land, so the core mistake gets
## a warning before it happens and not just an explanation after."
## game_screen.gd's _seal asks stop() first. When the sheet marches out of a land and leaves it for a neighbour
## it isn't marching on (BoardFacts.walk_ins), the seal waits, once: the land is ringed on the map, the rest
## stands back, the neighbour's column is drawn coming in with its count, and a card beside the land names it
## and says who could take it with how many. "Seal anyway" seals; "Go back" (or Esc) returns to the sheet. "Go back"
## is lit, so Enter takes it (confirm.gd answers).
## Said once: a sheet that leaves the same lands open seals the second time. A land not yet named is named.
## v2.9.1 (round 9): the advisor's own columns too. It once stood aside for a land his plan stripped ("his call"), and
## a second-evening player took his plan, sealed, and lost Cairn to a walk-in with no word. And a commander who has sealed anyway twice in a war knows the walk-in when he leaves one: from then on
## the land is named in the dispatches as the seal goes, and the seal doesn't wait.
extends RefCounted

const Style := preload("res://game/core/style.gd")
const AssetHooks := preload("res://game/core/asset_hooks.gd") ## v2.8.8: the hooks for assets in review
const Session := preload("res://game/core/session.gd")
const BoardFacts := preload("res://game/core/board_facts.gd")
const Types := preload("res://engine/types.gd")
const ConfirmDialog := preload("res://game/ui/confirm.gd")
const OddsSaid := preload("res://game/ui/odds_said.gd")

const SAID := "walkin_said" ## on the game screen: the round, the commander and the lands already named
const ANYWAY := "walkin_anyway" ## on the game screen: {commander: times they sealed anyway}
const QUIET_AFTER := 2


static func found(s: Node) -> Array:
	## the lands the sheet being written leaves for the taking, worst first (BoardFacts.walk_ins)
	if s == null or s.world == null or s.phase != Session.Phase.PLANNING:
		return []
	return BoardFacts.walk_ins(s.projected_world(), s.map, s.planner, s.sheet())


static func stop(gs: Control) -> bool:
	## true: the seal waits while the walk-in is shown. False: nothing to say, or it has been said
	var s: Node = gs.session
	var open: Array = found(s)
	var said: Dictionary = gs.get_meta(SAID, {})
	var fresh: Array = to_say(s, open, said)
	if fresh.is_empty():
		if not open.is_empty():
			## v2.9.2 (round 10, F6: after "Go back" the second SEAL went straight to the battles, and nothing said
			## the warning had been seen): sealed as warned, said on the log and over the land as the seal goes
			gs.log_line(seen_said(s, open), Style.WARN)
			gs.board.float_text(str(open[0]["land"]), "SEALED AS WARNED", Style.CRIMSON.lightened(0.3), 2.0, 24)
		return false
	for o in open:
		said["lands"][o["land"]] = true
	gs.set_meta(SAID, said)
	if int((gs.get_meta(ANYWAY, {}) as Dictionary).get(s.planner, 0)) >= QUIET_AFTER:
		## he knows: named as the seal goes
		gs.log_line("%s left open: a neighbour could walk in." % _list(open.map(func(o): return s.hex_name(str(o["land"])))), Style.WARN)
		return false
	_show(gs, fresh, open)
	return true


static func seen_said(s: Node, open: Array) -> String:
	## the seal going through on lands the warning has already named this turn
	return "Sealed as warned: %s still left open." % _list(open.map(func(o): return s.hex_name(str(o["land"]))))


static func to_say(s: Node, open: Array, said: Dictionary) -> Array:
	## the open lands the seal stops for: those not yet named this turn (`said`, the game screen's SAID, is reset
	## here for a new turn). v2.9.1 (round 9, A: the advisor's round-4 plan emptied Cairn, the seal let it through,
	## and Quill walked in): the stop judges the sheet, whoever wrote it. It used to stand aside for the advisor's
	## own columns
	if open.is_empty():
		return []
	var turn: String = "%d|%s" % [s.world.round, s.planner]
	if str(said.get("turn", "")) != turn:
		said.clear()
		said["turn"] = turn
		said["lands"] = {}
	return open.filter(func(o): return not (said["lands"] as Dictionary).has(o["land"]))


static func sealed_anyway(gs: Control) -> void:
	var s: Node = gs.session
	var n: Dictionary = gs.get_meta(ANYWAY, {})
	n[s.planner] = int(n.get(s.planner, 0)) + 1
	gs.set_meta(ANYWAY, n)


static func title(s: Node, o: Dictionary) -> String:
	return "%s is the walk-in" % s.hex_name(str(o["land"]))


static func words(s: Node, o: Dictionary) -> String:
	## "Your orders leave 1 man in Harrow. Quill could bring up to 7 from Fenmoor and stroll in."
	var left: int = int(o["left"])
	var land: String = s.hex_name(str(o["land"]))
	var who: String = s.name_of(str(o["by"]))
	var froms: String = BoardFacts.froms_said(o.get("froms", [str(o["from"])]), s.hex_name) ## v2.9.1 (F6): every land the "up to" is summed over
	var out: String
	if left <= 1:
		out = "Your orders leave 1 man in %s. %s could bring up to %d from %s and stroll in." % [land, who, int(o["max"]), froms]
	else:
		out = "Your orders leave %d men in %s. %s could bring up to %d from %s: too few to hold it." % [left, land, who, int(o["max"]), froms]
	if bool(o["capital"]):
		out += " It is our capital."
	var cut: Array = o["cut"]
	if not cut.is_empty():
		out += " It holds the road home for %s." % _list(cut.map(func(t): return s.hex_name(str(t))))
	return out


static func also(s: Node, rest: Array) -> String:
	## the other lands the sheet leaves open, in a line
	if rest.is_empty():
		return ""
	return "Left open too: %s." % _list(rest.map(func(o): return s.hex_name(str(o["land"]))))


static func doubts(s: Node) -> String:
	## v2.8.4 (J8): the sheet's own long shots and toss-ups, in a line, while the card is up anyway (no stop of
	## their own: a first-time player's 4% attack got a warning about the land he left, and none about itself)
	var seen := {}
	var said: Array = []
	for raw in s.sheet().packets:
		var pk = raw
		var to: String = str(pk.to_id)
		var tt = s.world.get_territory(to)
		if seen.has(to) or tt == null or str(tt.owner) == str(s.planner):
			continue
		seen[to] = true
		var o: Dictionary = s.odds_into(to, int(s.expected_defense(to)["now"]))
		var w: String = OddsSaid.of(o)
		if w in [OddsSaid.LONG_SHOT, OddsSaid.UNLIKELY, OddsSaid.TOSS_UP]:
			said.append("%s → %s, %s (%d%%)" % [s.hex_name(str(pk.from_id)), s.hex_name(to), "a " + w if w != OddsSaid.UNLIKELY else w, OddsSaid.pct(float(o.get("p", 0.0)))])
	if said.is_empty():
		return ""
	return "And the attack%s you'd seal: %s." % ["" if said.size() == 1 else "s", "; ".join(PackedStringArray(said))]


static func _list(names: Array) -> String:
	if names.size() <= 1:
		return "".join(names)
	return ", ".join(names.slice(0, names.size() - 1)) + " and " + str(names[-1])


static func _show(gs: Control, fresh: Array, open: Array) -> void:
	var s: Node = gs.session
	var o: Dictionary = fresh[0]
	var land: String = str(o["land"])
	var from: String = str(o["from"])
	var board: Control = gs.board
	gs._clear_banner() ## (a phase's banner still up would sit over the land)
	## on the map: the land ringed, the rest standing back, the neighbour's column coming in with its count
	board.dimmed = {}
	for t in s.world.territories.keys():
		if str(t) != land and str(t) != from:
			board.dimmed[str(t)] = true
	board.battle = {land: true}
	board.selected = ""
	## v2.9.1 (round 8, the promise marks): the neighbour's column that COULD come was drawn as an order (a solid
	## arrow in his colour with a roundel "3"), and read as one he had given. Every "could" on the map has one look,
	## the open doors' (open_doors.gd): faint, dashed, no roundel, "up to 3?"
	board.doors = [{"land": land, "from": from, "by": str(o["by"]), "max": int(o["max"]), "left": int(o.get("left", 0))}]
	board.focus_on([land, from])
	board.refresh()
	board.pulse_token(land, 1.6)
	board.float_text(land, "WALK-IN?", Style.CRIMSON.lightened(0.3), 2.6, 30)
	gs.land_card.show_for("")
	gs.order_card.visible = false
	Audio.sfx(AssetHooks.sfx_or("seal_warning", "walkin", Audio.has_sfx), -9.0) ## (the report's own sting, under its breath)
	gs._say_once("vacate_warn", "alarm", "vacate")
	## the card, beside the land
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP ## the sheet waits: seal, or go back
	root.set_meta("planning", true) ## (the turn's clock sealing the sheet takes the question with it)
	root.set_meta("walkin", land)
	gs.add_child(root)
	if gs._modal != null and is_instance_valid(gs._modal):
		gs._modal.queue_free()
	gs._modal = root
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", Style.panel_box(20))
	root.add_child(card)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	card.add_child(v)
	v.add_child(Style.label("BEFORE YOU SEAL", 14, Style.GOLD, "display"))
	var t := Style.label(title(s, o), 28, Style.CRIMSON.lightened(0.42), "display")
	v.add_child(t)
	var body := Style.label(words(s, o), 18, Style.CREAM)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(400, 0)
	v.add_child(body)
	var rest: Array = open.filter(func(x): return str(x["land"]) != land)
	if not rest.is_empty():
		var more := Style.label(also(s, rest), 16, Style.PARCH, "italic")
		more.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		more.custom_minimum_size = Vector2(400, 0)
		v.add_child(more)
	var dl: String = doubts(s)
	if dl != "":
		var dlab := Style.label(dl, 16, Style.PARCH, "italic")
		dlab.name = "Doubts"
		dlab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dlab.custom_minimum_size = Vector2(400, 0)
		v.add_child(dlab)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	var close := func():
		if gs._modal == root:
			gs._modal = null
		root.queue_free()
	var back_b: Button = Style.button("Go back", func(): close.call(), 150, 19)
	row.add_child(back_b)
	var anyway_b: Button = Style.button("Seal anyway", func():
		close.call()
		sealed_anyway(gs)
		gs._seal(), 170, 19)
	row.add_child(anyway_b)
	## the safe answer lit, as every question is: Enter or Space gives it, the arrows and the mouse move the light
	## (Dad's readme: "Enter: answer a question with the lit choice"); Esc stays game_screen's (it closes _modal)
	ConfirmDialog.answers(root, [back_b, anyway_b])
	root.tree_exiting.connect(func():
		## either way (and Esc, and the clock): the map as the sheet has it
		if is_instance_valid(gs) and not gs.is_queued_for_deletion():
			board.dimmed = {}
			board.battle = {}
			gs._refresh.call_deferred())
	card.reset_size()
	gs.place_popover(card, land)
	card.modulate.a = 0.0
	card.create_tween().tween_property(card, "modulate:a", 1.0, 0.2)
