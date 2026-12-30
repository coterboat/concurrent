## v2.9 (pitch 4, "The plan explains itself"; a first player's F2: "As a newcomer I trust the advisor, so contradictory
## advice teaches the wrong thing"): before the advisor's plan is adopted it is drawn on the map, each attack numbered,
## with one line of reason beside it, and each land it leaves open ringed. The dialog's lines carry the same numbers.
## Adopt it or don't: a preview only, no single order edited here (that would be an editor of its own).
## The reasons are public facts about the land attacked (whose capital it is, the region it completes, what it holds
## now against what goes), never a rival's orders; the open lands are Counsel.left_open's, the plan's own warning.
extends RefCounted

const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Income := preload("res://engine/income.gd")
const Combat := preload("res://engine/combat.gd")
const Counsel := preload("res://game/core/counsel.gd")
const BoardFacts := preload("res://game/core/board_facts.gd")
const OddsSaid := preload("res://game/ui/odds_said.gd")
const Style := preload("res://game/core/style.gd")


static func of(s: Node, sheet: Types.Sheet) -> Dictionary:
	## {arrows: [{from, to, strength, owner, kind, surge, n}], notes: [{n, from, to, short, line}], open: [land]}
	var out := {"arrows": [], "notes": [], "open": [], "open_notes": []}
	if s == null or s.world == null or sheet == null:
		return out
	var by_target := {}
	var order: Array = []
	for raw in sheet.packets:
		var p: Types.Packet = raw
		if not by_target.has(p.to_id):
			by_target[p.to_id] = {"n": 0, "by_from": {}, "surge": p.surge_to}
			order.append(p.to_id)
		by_target[p.to_id]["n"] = int(by_target[p.to_id]["n"]) + p.strength
		by_target[p.to_id]["by_from"][p.from_id] = int(by_target[p.to_id]["by_from"].get(p.from_id, 0)) + p.strength
	var k := 0
	for to in order:
		k += 1
		var info: Dictionary = by_target[to]
		for f in (info["by_from"] as Dictionary).keys():
			out["arrows"].append({"from": str(f), "to": str(to), "strength": int(info["by_from"][f]), "owner": s.planner, "kind": "attack",
				"surge": str(info["surge"]), "n": k})
		var r: Array = reason(s, str(to), info["by_from"])
		out["notes"].append({"n": k, "from": str((info["by_from"] as Dictionary).keys()[0]), "to": str(to), "short": str(r[0]), "line": str(r[1])})
	for o in Counsel.left_open(s, sheet):
		out["open"].append(str(o["land"]))
		out["open_notes"].append({"land": str(o["land"]), "text": open_said(s, o), "left": int(o["left"]), "max": int(o["max"])})
	return out


static func reason(s: Node, to: String, by_from: Dictionary) -> Array:
	## [the map's few words, the dialog's line]: why this land, from what anyone at the table can see
	var ts: Types.TerritoryState = s.world.get_territory(to)
	var owner: String = ts.owner if ts != null else ""
	var nm: String = s.hex_name(to)
	var d: int = int(s.expected_defense(to)["now"])
	var n := 0
	for v in by_from.values():
		n += int(v)
	var bonus: int = MapLib.defender_bonus(s.world, s.map, to)
	var pr: float = 1.0 if d <= 0 else (Combat.fronts_capture_rate(by_from.values(), d, s.map.battle, bonus) if s.map.rules >= 21 and by_from.size() > 1 \
		else Combat.capture_rate(n, d, s.map.battle, bonus))
	var real: bool = owner != "" and owner != Types.UNOCCUPIED and owner != Income.NEUTRAL_ID
	## v2.9.1 (round 8): "LIKELY 86%" pinned to the map read as a promise. The map's words are a chance, and say
	## what it hangs on: a rival may still reinforce the land before the columns arrive
	var odds: String = chance_said(pr, real) if d > 0 else "nobody holds it"
	## v2.9.3 (round 11, F8: "94% against the 2 there" at Haven, and Oren marched on it too: a scramble, all 5 fell):
	## where a third commander's men stand beside it, the dialog's line says what the chance hangs on
	var contested: bool = BoardFacts.rival_beside(s, to, owner)
	var also: String = ", and if nobody else marches on it" if contested else ""
	if real and MapLib.capital_of(s.world, s.map, owner) == to:
		var then: String = "%s is %s's capital: take it and his court flees."
		if str(s.map.victory) == "capitals":
			then = "%s is %s's capital: take it and its crown is ours, where it stands."
		elif last_land(s, owner):
			then = "%s is the last land %s holds: take it, and he is out of the war unless he wins another this round."
		return ["%s's capital · %s" % [_short(s.name_of(owner)), odds], (then + " %d against the %d there: %s%s.") % [nm, s.name_of(owner), n, d, odds, also]]
	var region: String = s.map.get_territory(to).region
	if region != "" and s.map.region_bonus.has(region):
		var rest := 0
		for m in MapLib.region_members(s.map, region):
			if str(m) != to and s.world.get_territory(str(m)).owner != s.planner:
				rest += 1
		if rest == 0:
			return ["completes %s · %s" % [region_name(s, region), odds], "%s is the last of %s we lack: hold it all and it %s. %s%s." % [nm, region_name(s, region),
				("adds %d to the final count" if s.is_last_round() and not s.conquest() else "pays %d a round") % int(s.map.region_bonus[region]),
				"%d against the %d there: %s" % [n, d, odds] if d > 0 else "Nobody holds it: %d walk in" % n, also if d > 0 else also.replace(", and if", ", if")]]
	if d <= 0:
		return ["nobody holds it", "Nobody holds %s: %d walk in%s." % [nm, n, also.replace(", and if", ", if")]]
	return ["%d against %d · %s" % [n, d, odds], "%d against the %d in %s: %s%s." % [n, d, nm, odds, also]]


static func last_land(s: Node, owner: String) -> bool:
	## v2.11 (round ten: "take it and his court flees", of the one land Oren had left)
	return MapLib.player_territory_ids(s.world, owner).size() == 1


static func chance_said(pr: float, may_reinforce: bool) -> String:
	## "70% if he doesn't reinforce": a chance, never a word that reads as a promise ("LIKELY")
	return ("%d%% if he doesn't reinforce" % OddsSaid.pct(pr)) if may_reinforce else ("%d%% as it stands" % OddsSaid.pct(pr))


static func open_said(s: Node, o: Dictionary) -> String:
	## the ringed land's words: "Ridge keeps 3 · Oren could bring up to 5?" (BoardFacts.walk_ins' numbers)
	return "%s keeps %d · %s could bring up to %d?" % [s.hex_name(str(o["land"])), int(o["left"]), _short(s.name_of(str(o["by"]))), int(o["max"])]


static func region_name(s: Node, region: String) -> String:
	return str(s.map.region_names.get(region, region.capitalize()))


static func _short(who: String) -> String:
	## "Grand Marshal Varek" -> "Varek" (the map's line is a few words)
	var parts: PackedStringArray = who.split(" ")
	return parts[parts.size() - 1] if parts.size() > 0 else who


static func draw(b: Control, ci: CanvasItem) -> void:
	## the numbers and the few words beside each of the plan's arrows (the arrows and rings are the board's own),
	## and beside each ringed land what it keeps against what could come (v2.9.1)
	b.drawn_plan = {}
	b.drawn_open = {}
	if b.plan_notes.is_empty() and b.plan_open.is_empty():
		return
	var f: Font = Style.font("bold")
	var fs: int = int(clampf(b.token_radius() * 0.66, 13.0, 18.0))
	## v2.9.1 (round 8, F8): "plan labels over land names". A note keeps clear of every land's name above all, then
	## of the tokens and the notes already drawn, trying further out along its arrow's side; where nothing is clear
	## it takes the place that covers least, never a name if any place spares them
	var names: Array = b.token_boxes(true, false)
	## (v2.9.1, round 9, G: a note may cover another note or an arrow's count before it covers a token, and a token
	## before a name; the counts are placed by the same order, MapBoard.badge_spot)
	var toks: Array = b.token_boxes(false, true)
	var others: Array = b.drawn_badges.duplicate()
	var notes: Array = [] ## the notes drawn: no note is written over another (a name's weight), over a token sooner
	var keep: Control = b.plan_clear if b.plan_clear != null and is_instance_valid(b.plan_clear) else null
	var r: float = b.token_radius()
	## the ringed lands first: each note belongs beside its own land, where the plan's notes along an arrow can move
	var fo: int = maxi(12, fs - 2)
	for on in b.plan_open:
		var land: String = str(on["land"])
		if not b.art.anchors.has(land):
			continue
		var p: Vector2 = b.anchor(land)
		var txt2: String = str(on["text"])
		## two lines ("Ridge keeps 3" / "Oren could bring up to 8?"): half the width, so it finds room on a full map
		var parts: PackedStringArray = txt2.split(" · ", true, 1)
		var w2: float = 0.0
		for part in parts:
			w2 = maxf(w2, f.get_string_size(part, HORIZONTAL_ALIGNMENT_LEFT, -1, fo).x)
		var lines: int = parts.size()
		var sz2 := Vector2(w2, fo * lines + 4.0 * (lines - 1))
		var cands2: Array = []
		## (v2.9.1, round 9, G: further out before it settles for covering a token, as the plan's notes do)
		for k in [2.6, 3.4, 4.4, 5.4, 6.6, 7.8]:
			for d in [Vector2(0, 1), Vector2(1, 0), Vector2(-1, 0), Vector2(0, -1), Vector2(0.7, 0.7), Vector2(-0.7, 0.7), Vector2(0.7, -0.7), Vector2(-0.7, -0.7)]:
				cands2.append(p + Vector2(d.x * (r * k * 0.7 + sz2.x * 0.5), d.y * r * k))
		var m0: int = cands2.size()
		for i in m0:
			cands2.append(Vector2(cands2[i]) + Vector2(0, sz2.y * 0.5 + 4.0))
			cands2.append(Vector2(cands2[i]) - Vector2(0, sz2.y * 0.5 + 4.0))
		var box2: Rect2 = _placed(b, cands2, sz2, fo, names + notes, toks, others, keep)
		_tie(ci, box2, p, r, Color(0.95, 0.78, 0.45, 0.8))
		ci.draw_rect(box2, Color(0.12, 0.1, 0.08, 0.62))
		_dashed_box(ci, box2, Color(0.95, 0.78, 0.45, 0.85))
		for i in lines:
			ci.draw_string(f, Vector2(box2.position.x + 8.0, box2.position.y + 4.0 + fo * (i + 1) + 4.0 * i - 2.0), parts[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fo, Color(0.98, 0.9, 0.72, 0.95))
		b.drawn_open[land] = {"text": txt2, "rect": box2}
		notes.append(box2)
	for nt in b.plan_notes:
		var from: String = str(nt["from"])
		var to: String = str(nt["to"])
		if not b.art.anchors.has(from) or not b.art.anchors.has(to):
			continue
		var a: Vector2 = b.anchor(from)
		var c: Vector2 = b.anchor(to)
		var side: Vector2 = (c - a).normalized().orthogonal() * r
		var txt: String = "%d · %s" % [int(nt["n"]), str(nt["short"])]
		## (v2.9.1, round 9, G: on two lines, the chance under the reason, as a ringed land's note is: half the width,
		## so it finds room off the tokens on a full map)
		var cut: int = txt.rfind(" · ")
		var rows: PackedStringArray = PackedStringArray([txt]) if cut <= 2 else PackedStringArray([txt.left(cut), txt.substr(cut + 3)])
		var sz := Vector2(0, fs * rows.size() + 4.0 * (rows.size() - 1))
		for row in rows:
			sz.x = maxf(sz.x, f.get_string_size(row, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
		var cands: Array = []
		## (v2.9.1, round 9, G: "the plan's mark sat on Vale's token": further out, and nearer either end, before it
		## settles for covering a token)
		for k in [1.1, -1.1, 2.0, -2.0, 3.0, -3.0, 4.2, -4.2, 5.4, -5.4, 6.6, -6.6]:
			for t in [0.55, 0.4, 0.7, 0.25, 0.85, 0.1, 0.95]:
				cands.append(a.lerp(c, t) + side * k)
		## (and the same points with the note hung from either end rather than centred on them: a long note beside an
		## arrow half under the dialog found no place but over a token)
		## (and around the land it marches on, as a ringed land's note is placed: an arrow mostly under the dialog has
		## no clear place along it)
		for k in [2.6, 3.4, 4.4, 5.4, 6.6]:
			for d in [Vector2(0, 1), Vector2(1, 0), Vector2(-1, 0), Vector2(0, -1), Vector2(0.7, 0.7), Vector2(-0.7, 0.7), Vector2(0.7, -0.7), Vector2(-0.7, -0.7)]:
				cands.append(c + Vector2(d.x * (r * k * 0.7 + sz.x * 0.5), d.y * r * k))
		var n0: int = cands.size()
		for i in n0:
			cands.append(Vector2(cands[i]) + Vector2(sz.x * 0.5 + 8.0, 0))
			cands.append(Vector2(cands[i]) - Vector2(sz.x * 0.5 + 8.0, 0))
		var box: Rect2 = _placed(b, cands, sz, fs, names + notes, toks, others, keep)
		_tie(ci, box, c, r, Color(0.96, 0.9, 0.76, 0.95))
		ci.draw_rect(box, Color(0.93, 0.87, 0.74, 0.94))
		ci.draw_rect(box, Color(0.36, 0.26, 0.14), false, 2.0)
		for i in rows.size():
			ci.draw_string(f, Vector2(box.position.x + 8.0, box.position.y + 4.0 + fs * (i + 1) + 4.0 * i - 2.0), rows[i], HORIZONTAL_ALIGNMENT_LEFT, -1, fs,
				Color(0.18, 0.1, 0.05) if i == 0 else Color(0.32, 0.22, 0.12))
		b.drawn_plan[to] = {"n": int(nt["n"]), "text": txt, "rect": box}
		notes.append(box)


static func _tie(ci: CanvasItem, box: Rect2, land: Vector2, r: float, col: Color) -> void:
	## v2.11 ("the attack on Crest hangs over Peak"): a note that found no room beside its land is tied to it by a line
	var from := Vector2(clampf(land.x, box.position.x, box.end.x), clampf(land.y, box.position.y, box.end.y))
	if from.distance_to(land) < r * 1.7:
		return
	var to: Vector2 = land + (from - land).normalized() * r * 0.95
	ci.draw_line(from, to, Color(0.08, 0.05, 0.03, 0.75), 4.0, true)
	ci.draw_line(from, to, col, 2.0, true)
	ci.draw_circle(to, 4.0, Color(0.08, 0.05, 0.03, 0.75))
	ci.draw_circle(to, 2.8, col)


const HEAD := 82.0 ## the roster's foot, over the board


static func _placed(b: Control, cands: Array, sz: Vector2, fs: int, names: Array, toks: Array, others: Array, keep: Control) -> Rect2:
	## the first of `cands` (a note's centre; `sz` its words' size) whose box covers no land's name, no token, no
	## note drawn, nor the plan's own dialog, and stays on the board. When none is clear: the one covering no name
	## and least of the rest; failing that, the least of names
	var kr := Rect2()
	if keep != null:
		kr = Rect2(b.get_global_transform().affine_inverse() * keep.get_global_rect().position, keep.get_global_rect().size).grow(6.0)
	var view := Rect2(Vector2.ZERO, b.size)
	if b.plan_bar != null and is_instance_valid(b.plan_bar) and b.plan_bar.is_visible_in_tree():
		## (v2.9.1, round 9: above the command bar, which stands over the board's foot)
		var foot: float = (b.get_global_transform().affine_inverse() * b.plan_bar.get_global_rect().position).y
		view.size.y = minf(view.size.y, foot - 4.0)
		## (v2.11: and below the score chips: "5 against 2" stood half behind them)
		view = view.intersection(Rect2(0.0, HEAD, b.size.x, b.size.y))
	var least := INF
	var least_box := Rect2()
	for i in cands.size():
		var box := Rect2(Vector2(cands[i]) - Vector2(sz.x * 0.5 + 8.0, (sz.y + 8.0) * 0.5), Vector2(sz.x + 16.0, sz.y + 8.0))
		if keep != null and kr.intersects(box):
			continue
		if not view.encloses(box):
			continue
		var cost := 0.0
		for o in names:
			if (o as Rect2).intersects(box):
				cost += 100000.0 + (o as Rect2).intersection(box).get_area() * 10.0
		for o in toks:
			if (o as Rect2).intersects(box):
				cost += 1000.0 + (o as Rect2).intersection(box).get_area() * 3.0
		for o in others:
			if (o as Rect2).intersects(box):
				cost += (o as Rect2).intersection(box).get_area()
		if cost <= 0.0:
			return box
		## (nearer its land or arrow, the earlier candidate, when it must cover something; small, so a far place that covers
		## only a count still beats a near one over a token)
		cost += float(i) * 2.0
		if cost < least:
			least = cost
			least_box = box
	if least < INF:
		return least_box
	var first := Rect2(Vector2(cands[0]) - Vector2(sz.x * 0.5 + 8.0, (sz.y + 8.0) * 0.5), Vector2(sz.x + 16.0, sz.y + 8.0))
	if keep != null and kr.intersects(first):
		first.position.x += (kr.end.x + 4.0 - first.position.x) if kr.get_center().x < first.get_center().x else (kr.position.x - 4.0 - first.end.x)
	return first


static func _dashed_box(ci: CanvasItem, r: Rect2, col: Color) -> void:
	var pts: Array = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y), r.position]
	for i in 4:
		ci.draw_dashed_line(pts[i], pts[i + 1], col, 1.5, 6.0)
