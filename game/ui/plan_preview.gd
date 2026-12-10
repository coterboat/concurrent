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
const OddsSaid := preload("res://game/ui/odds_said.gd")
const Style := preload("res://game/core/style.gd")


static func of(s: Node, sheet: Types.Sheet) -> Dictionary:
	## {arrows: [{from, to, strength, owner, kind, surge, n}], notes: [{n, from, to, short, line}], open: [land]}
	var out := {"arrows": [], "notes": [], "open": []}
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
	var odds: String = "%s %d%%" % [OddsSaid.word(pr).to_upper(), OddsSaid.pct(pr)] if d > 0 else "nobody holds it"
	var real: bool = owner != "" and owner != Types.UNOCCUPIED and owner != Income.NEUTRAL_ID
	if real and MapLib.capital_of(s.world, s.map, owner) == to:
		return ["%s's capital · %s" % [_short(s.name_of(owner)), odds], "%s is %s's capital: take it and his court flees. %d against the %d there: %s." % [nm, s.name_of(owner), n, d, odds]]
	var region: String = s.map.get_territory(to).region
	if region != "" and s.map.region_bonus.has(region):
		var rest := 0
		for m in MapLib.region_members(s.map, region):
			if str(m) != to and s.world.get_territory(str(m)).owner != s.planner:
				rest += 1
		if rest == 0:
			return ["completes %s · %s" % [region_name(s, region), odds], "%s is the last of %s we lack: hold it all and it pays %d a round. %d against the %d there: %s." % [nm, region_name(s, region), int(s.map.region_bonus[region]), n, d, odds]]
	if d <= 0:
		return ["nobody holds it", "Nobody holds %s: %d walk in." % [nm, n]]
	return ["%d against %d · %s" % [n, d, odds], "%d against the %d in %s: %s." % [n, d, nm, odds]]


static func region_name(s: Node, region: String) -> String:
	return str(s.map.region_names.get(region, region.capitalize()))


static func _short(who: String) -> String:
	## "Grand Marshal Varek" -> "Varek" (the map's line is a few words)
	var parts: PackedStringArray = who.split(" ")
	return parts[parts.size() - 1] if parts.size() > 0 else who


static func draw(b: Control, ci: CanvasItem) -> void:
	## the numbers and the few words beside each of the plan's arrows (the arrows and rings are the board's own)
	b.drawn_plan = {}
	if b.plan_notes.is_empty():
		return
	var f: Font = Style.font("bold")
	var fs: int = int(clampf(b.token_radius() * 0.66, 13.0, 18.0))
	for nt in b.plan_notes:
		var from: String = str(nt["from"])
		var to: String = str(nt["to"])
		if not b.art.anchors.has(from) or not b.art.anchors.has(to):
			continue
		var a: Vector2 = b.anchor(from)
		var c: Vector2 = b.anchor(to)
		var mid: Vector2 = a.lerp(c, 0.55)
		var side: Vector2 = (c - a).normalized().orthogonal() * (b.token_radius() * 1.1)
		var txt: String = "%d · %s" % [int(nt["n"]), str(nt["short"])]
		var sz: Vector2 = f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
		var at: Vector2 = mid + side - Vector2(sz.x * 0.5, -fs * 0.35)
		var box := Rect2(at - Vector2(8, fs + 2), sz + Vector2(16, fs * 0.5 + 6))
		## clear of the plan's own dialog (plan_dialog.gd stands it on the side away from the plan; a note near the
		## middle can still reach under it): slid out sideways, along the same height
		var keep: Control = b.plan_clear if b.plan_clear != null and is_instance_valid(b.plan_clear) else null
		if keep != null:
			var kr := Rect2(b.get_global_transform().affine_inverse() * keep.get_global_rect().position, keep.get_global_rect().size)
			if kr.grow(6.0).intersects(box):
				var dx: float = (kr.end.x + 10.0 - box.position.x) if kr.get_center().x < box.get_center().x else (kr.position.x - 10.0 - box.end.x)
				box.position.x += dx
				at.x += dx
		ci.draw_rect(box, Color(0.93, 0.87, 0.74, 0.94))
		ci.draw_rect(box, Color(0.36, 0.26, 0.14), false, 2.0)
		ci.draw_string(f, at, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(0.18, 0.1, 0.05))
		b.drawn_plan[to] = {"n": int(nt["n"]), "text": txt, "rect": box}
