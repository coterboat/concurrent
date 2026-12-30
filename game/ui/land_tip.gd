## The land tooltip (peeled out of game_screen.gd in v1.13; where it sits, in v1.13.2). What a land
## is, who holds it, and what the engine knows about it that the map can only hint at: what could
## strike it, whose road home runs through it, how many ways lead into its region, and what became
## of last round's columns that marched on it.
extends RefCounted

const Types := preload("res://engine/types.gd")
const Income := preload("res://engine/income.gd")
const LastRound := preload("res://game/core/last_round.gd")
const BoardFacts := preload("res://game/core/board_facts.gd")
const Style := preload("res://game/core/style.gd")


static func lines(s: Node, board: Control, id: String) -> Array:
	var w: Types.World = board.world
	var ts: Types.TerritoryState = w.get_territory(id)
	var td: Types.TerritoryDef = s.map.get_territory(id)
	var out: Array = [td.display_name]
	if td.region != "":
		out.append(_region(s, w, td.region, id))
	if ts.owner == Types.UNOCCUPIED:
		out.append("Empty")
	else:
		## v2.4: the men there now; in the regroup phase those marching in, and those marching out, apart
		var inbound: int = int(board.arriving.get(id, 0)) if ts.owner == board.viewer else 0
		var sp: Array = board.shown_split(ts, inbound)
		out.append("%s · %s" % [s.name_of(ts.owner), men_words(int(sp[0]), int(sp[1]))])
		## v2.8.1 (a first-time player, 9 Dec, never knew the small shield's number): every tip of a land with a garrison says it
		if int(sp[1]) > 0:
			out.append(shield_words(int(sp[1])))
		var outbound := 0
		if ts.owner == s.planner:
			for m in s.my_moves():
				if str(m["from"]) == id:
					outbound += int(m["n"])
		var moving: Array = []
		if inbound > 0:
			moving.append("%d marching in: they stay put this phase" % inbound)
		if outbound > 0:
			moving.append("%d marching out" % outbound)
		if not moving.is_empty():
			out.append(" · ".join(moving))
		## v2.8.6 (round 6: a player who placed by auto-place "played through" the "+2" squares): the gold square named
		var queued: int = int(board.placements.get(id, 0)) if ts.owner == board.viewer else 0
		if queued > 0:
			out.append(queued_words(queued))
		var by_card: int = int(board.bonus.get(id, 0)) if ts.owner == board.viewer else 0
		if by_card > 0:
			out.append(card_words(by_card))
	## v2.8.2 (a first-time player, 9 Dec, round 2: "what is ≤8?"): an enemy land's ceiling on the map, in words
	if board.show_ceiling and ts.owner != board.viewer and ts.owner != Types.UNOCCUPIED and ts.owner != Income.NEUTRAL_ID:
		var held: int = ts.armies + ts.garrison
		var card: int = BoardFacts.card_man(w, s.map, ts.owner)
		var most: int = held + Income.cap_of(w, s.map, id) * int(board.ceiling_mult) + card
		if most > held:
			out.append(ceiling_words(s.name_of(ts.owner), held, most, card))
	if board.threats.has(id):
		var th: Dictionary = board.threats[id]
		if int(th["max"]) > 0:
			out.append("%s could bring up to %d against it; you'll have %d%s." % [s.name_of(str(th["owner"])), int(th["max"]), int(th["held"]),
				" (your capital)" if bool(th.get("capital", false)) else ""])
	if board.hinges.has(id):
		var cut: Array = board.hinges[id]
		out.append("The road home for %s: if it falls, %s cut off." % [_names(s, cut), "that land is" if cut.size() == 1 else "they are"])
	var told: Array = []
	for g in LastRound.merged(board.ghosts, id):
		var said: String = LastRound.said(g, s.name_of, s.hex_name)
		if said != "":
			told.append(said)
	for g in board.ghosts:
		if str(g.get("surgeTo", "")) == id and str(g.get("surgeFate", "")) == LastRound.CLASH:
			told.append("%s surge never got here: %s met it on the border." % [Style.owns(s.name_of(str(g["owner"])), true), Style.owns(s.name_of(str(g["surgeBy"])))])
	if not told.is_empty():
		out.append("Last round: " + " ".join(told))
	return out


static func _region(s: Node, w: Types.World, region: String, here: String = "") -> String:
	## "Great Vane (+3) · Varek holds 5 of 7", then "2 ways into Great Vane: Morrow → Vane Tor (here), …"
	## v1.13.2: the ways in are the region's, so the line names it, and marks the one at this land
	## (every land of the region said the same words, which read as if they were about the land)
	var rname: String = str(s.map.region_names.get(region, region))
	var line := "%s  (+%d)" % [rname, int(s.map.region_bonus.get(region, 0))]
	var sh: Dictionary = BoardFacts.shares(w, s.map).get(region, {})
	if not sh.is_empty() and str(sh["leader"]) != "":
		var n: int = (sh["members"] as PackedStringArray).size()
		if int(sh["led"]) == n:
			line += " · %s it all" % Style.says(s.name_of(str(sh["leader"])), "holds")
		else:
			line += " · %s %d of %d" % [Style.says(s.name_of(str(sh["leader"])), "holds"), int(sh["led"]), n]
			## v2.8.7 (round 7, M6: "You hold 5 of 6" and a hunt for the sixth): the lands still wanting, by name
			var want: String = BoardFacts.missing_words(w, s.map, region, str(sh["leader"]), s.name_of, s.hex_name)
			if want != "":
				line += ": " + want
	var ways: Array = BoardFacts.ways_in(s.map, region)
	if ways.size() <= 3:
		var bits: Array = []
		for pr in ways:
			bits.append("%s → %s%s" % [s.hex_name(str(pr[0])), s.hex_name(str(pr[1])), " (here)" if str(pr[1]) == here else ""])
		line += "\n%d way%s into %s: %s" % [ways.size(), "" if ways.size() == 1 else "s", rname, ", ".join(bits)]
	return line


const WIDE := 400.0 ## v1.13.2: past this the words wrap, so the box stays narrow


static func show(tip: PanelContainer, label: Label, text: String, at: Vector2, area: Rect2, gap: float) -> void:
	## fill the tooltip, keep it narrow (a long line wraps), and put it where place() says
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.custom_minimum_size.x = 0.0
	tip.visible = true
	tip.reset_size()
	if tip.size.x > WIDE:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.custom_minimum_size.x = WIDE - (tip.size.x - label.size.x)
		## (v2.11: its height is its words' at that width: a tip shown as the one before it was let go kept the old box, its
		## first and last lines out over the map)
		label.size = Vector2(label.custom_minimum_size.x, 0.0)
		tip.reset_size()
		tip.reset_size()
	tip.position = place(at, tip.size, area, gap)
	## (v2.11, round eleven: a region's words at the foot of the map ran under the bar: the box grows to its wrapped words a
	## frame or two after it is placed, and nothing put it back inside. It is placed again whenever its size changes)
	tip.set_meta("place", [at, area, gap])
	if not tip.has_meta("follows"):
		tip.set_meta("follows", true)
		tip.resized.connect(func():
			var pl: Array = tip.get_meta("place")
			tip.position = place(pl[0], tip.size, pl[1], pl[2]))
	if tip.is_inside_tree():
		tip.get_tree().process_frame.connect(func():
			if is_instance_valid(tip) and tip.visible and label.text == text and absf(tip.size.y - tip.get_combined_minimum_size().y) > 1.0:
				tip.reset_size(), CONNECT_ONE_SHOT)


static func place(at: Vector2, tip: Vector2, area: Rect2, gap: float) -> Vector2:
	## v1.13.2: where the tooltip goes, keeping off the middle of the map where the fighting is
	## (the play critic: "the tooltip box is also big and covers the middle of the map"):
	##   beside the land, level with it, on its outer side (a land left of centre: to its left);
	##   no room there (a land near the edge): above or below it, the side nearer the edge,
	##   reaching outward; only then beside it on the inner side. Never over the land itself.
	var c: Vector2 = area.get_center()
	var outer_left: bool = at.x < c.x
	var left_x: float = at.x - gap - tip.x
	var right_x: float = at.x + gap
	var level_y: float = at.y - tip.y * 0.5
	if outer_left and left_x >= area.position.x:
		return _inside(Vector2(left_x, level_y), tip, area)
	if not outer_left and right_x + tip.x <= area.end.x:
		return _inside(Vector2(right_x, level_y), tip, area)
	var below_y: float = at.y + gap
	var above_y: float = at.y - gap - tip.y
	var fits_below: bool = below_y + tip.y <= area.end.y
	var fits_above: bool = above_y >= area.position.y
	var reach_x: float = (at.x + gap - tip.x) if outer_left else (at.x - gap)
	if fits_below and (at.y >= c.y or not fits_above):
		return _inside(Vector2(reach_x, below_y), tip, area)
	if fits_above:
		return _inside(Vector2(reach_x, above_y), tip, area)
	return _inside(Vector2(right_x if outer_left else left_x, level_y), tip, area)


static func _inside(p: Vector2, tip: Vector2, area: Rect2) -> Vector2:
	return Vector2(clampf(p.x, area.position.x, maxf(area.position.x, area.end.x - tip.x)),
		clampf(p.y, area.position.y, maxf(area.position.y, area.end.y - tip.y)))


static func _names(s: Node, ids: Array) -> String:
	var names: Array = []
	for t in ids:
		names.append(s.hex_name(str(t)))
	if names.size() <= 1:
		return "".join(names)
	return ", ".join(names.slice(0, names.size() - 1)) + " and " + str(names[-1])


static func stale(board: Control, hovered: Control, just_covered: bool) -> bool:
	## v2.0.1: a land's tip goes when the cursor is no longer on the board, or the moment the phase
	## turns or a report, a battle or a dialog opens over it (the play critic: Fenmoor's tip stayed up through a whole
	## round's report and the next round's battles; the board never heard the cursor leave, as the
	## report took the mouse)
	var on_board: bool = hovered != null and (hovered == board or board.is_ancestor_of(hovered))
	return just_covered or not on_board


static func with_placed(ts: Types.TerritoryState, placed: int) -> Types.TerritoryState:
	## the land as the map draws it while recruits are being placed: its men and the new ones
	if ts == null or placed <= 0:
		return ts
	var t := Types.TerritoryState.new()
	t.owner = ts.owner
	t.armies = ts.armies + placed
	t.garrison = ts.garrison
	return t


static func new_words(placed: int, by_card: int) -> String:
	## which of a land's men are new this round: "  (2 of them just placed, 1 more from its card)"
	if placed > 0 and by_card > 0:
		return "  (%d of them just placed, %d from its card)" % [placed, by_card]
	if by_card > 0:
		return "  (%d of them from its card)" % by_card
	return "  (%d of them just placed)" % placed if placed > 0 else ""


static func men_words(march: int, home: int) -> String:
	## v2.8.7 (round 7, M1: a by-hand player couldn't tell whether the token's number took in the garrison). The two
	## numbers a land shows, said as the sum they are: the big number on the token (who can march) and the shield's
	## (who stays home). Every place that counts a land's men says it this way: the tip, the land's card, the orders
	## list
	var a: String = Style.plural(march, "army", "armies")
	return a if home <= 0 else "%s + %d in the garrison = %d in all" % [a, home, march + home]


static func threat_words(land: String, most: int) -> String:
	## v2.9.1 (round 9, G): the sword plate beside a land, said
	return "The sword plate: up to %d could come against %s next round (everyone beside it who can march, with the most they could place there). Hover the land for whose." % [most, land]


static func shield_words(g: int) -> String:
	## v2.8.5 (a second-evening player: "the shield and garrison numbers... dug in"): the mark named as it is drawn
	return "The big number on the token is who can march; the small one on the shield (%d) is the garrison: men dug in. They never march, and they defend with the rest." % g


static func queued_words(n: int) -> String:
	return "The gold +%d is %s you are placing here this round." % [n, "the recruit" if n == 1 else "recruits"]


static func card_words(n: int) -> String:
	return "The gold star is the free soldier its card brings when you turn the set in." if n == 1 else "The gold star is the %d free soldiers its cards bring when you turn the set in." % n


static func ceiling_words(who: String, held: int, most: int, card: int = 0) -> String:
	## the "≤N" by an enemy land: what it stands for (v2.8.2)
	return "≤%d on the map: the most %s could have here once this round's recruits are placed (%d now, and a land takes at most %d new%s)." % [most, who, held, most - held - card,
		", and one more if they turn in its own card" if card > 0 else ""]


static func region_words(s: Node, w: Types.World, region: String) -> String:
	## a region's bonus and its row of dots, hovered (v2.8.2: a first-time player asked what the dots were)
	var rname: String = str(s.map.region_names.get(region, region))
	var bonus: int = int(s.map.region_bonus.get(region, 0))
	var sh: Dictionary = BoardFacts.shares(w, s.map).get(region, {})
	var n: int = (sh["members"] as PackedStringArray).size() if not sh.is_empty() else 0
	var out: String = "%s: +%d. Hold all %d of its lands when the recruits are counted and you get %d more recruits that round, every round you keep it." % [rname, bonus, n, bonus]
	out += "\nEach dot is one of its lands, in its holder's colour, the biggest holder first; a hollow ring is a land no commander holds."
	if not sh.is_empty() and str(sh["leader"]) != "":
		out += "\n%s %d of %d." % [Style.says(s.name_of(str(sh["leader"])), "holds"), int(sh["led"]), n]
	return out
