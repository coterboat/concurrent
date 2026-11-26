## v2.7 the war lane (docs/v27/war.md): what the war's screen works out for itself, pinned. Display only: no
## outcome changes here.
##   the seal's walk-in warning (BoardFacts.walk_ins): which lands a sheet leaves for the taking, and for whom
##   the new ways to win on the table (ObjectiveFacts): whose order may be shown when, "close to something", the
##   crowns (which land, whose, who holds it, how many win), each order's progress in its own words
extends RefCounted

const Types := preload("res://engine/types.gd")
const H := preload("res://tests/harness.gd")
const MapLib := preload("res://engine/map.gd")
const BoardFacts := preload("res://game/core/board_facts.gd")
const Session := preload("res://game/core/session.gd")
const Facts := preload("res://game/ui/objective_facts.gd")


func run(report: Callable, _tree: SceneTree = null) -> void:
	_walk_ins(report)
	_viewer(report)
	_orders(report)
	_crowns(report)


func _session(seats: Array, victory: String) -> Node:
	## a session with a war on the Knife, set by hand (no new_game: nothing is played or saved)
	var s: Node = Session.new()
	s.config = {"victory": victory}
	s.seats = seats
	s.map = _knife()
	s.map.capitals = true
	return s


func _seat(id: String, kind: String, name: String = "") -> Dictionary:
	return {"id": id, "name": name if name != "" else id.capitalize(), "kind": kind, "ai": "veteran", "portrait": "player"}


func _viewer(report: Callable) -> void:
	## one human: their order all war, while they're in it; hotseat: the commander whose turn it is, on their turn only
	var s: Node = _session([_seat("red", "human", "Dad"), _seat("blue", "ai")], "orders")
	s.world = H.paint(s.map, {"ridge": ["red", 3], "gate": ["blue", 3]})
	var seen: Array = []
	for ph in [Session.Phase.DRAFT, Session.Phase.OPENING, Session.Phase.PLANNING, Session.Phase.CINEMA, Session.Phase.RECAP, Session.Phase.MANEUVER, Session.Phase.GAME_OVER]:
		s.phase = ph
		seen.append(Facts.viewer(s))
	report.call(seen == ["", "red", "red", "red", "red", "red", ""], "one human sees their order in every phase of the war but the claims and the ending (%s)" % str(seen))
	(s.world.players["red"] as Types.PlayerState).alive = false
	s.phase = Session.Phase.PLANNING
	report.call(Facts.viewer(s) == "", "...and not once they're out of it")
	s.free()
	var h: Node = _session([_seat("red", "human", "Dad"), _seat("green", "human", "Mum"), _seat("blue", "ai")], "orders")
	h.world = H.paint(h.map, {"ridge": ["red", 3], "harbor": ["green", 3], "gate": ["blue", 3]})
	h.planner = "green"
	var hs: Array = []
	for ph in [Session.Phase.PASS, Session.Phase.OPENING, Session.Phase.PLANNING, Session.Phase.MANEUVER, Session.Phase.RESOLVING, Session.Phase.CINEMA, Session.Phase.RECAP]:
		h.phase = ph
		hs.append(Facts.viewer(h))
	report.call(hs == ["", "green", "green", "green", "", "", ""], "hotseat: only the commander at the sheet, only on their own turn; nobody's while the computer is passed or the battles play (%s)" % str(hs))
	h.free()


func _orders(report: Callable) -> void:
	report.call(Facts.close({"of": 10, "done": 8}) and not Facts.close({"of": 10, "done": 7}) and Facts.close({"of": 3, "done": 2}) and not Facts.close({"of": 3, "done": 3, "complete": true}) and not Facts.close({})
		and not Facts.close({"kind": "break", "of": 1, "done": 0}),
		"close to something: a fifth of the order or a single step to go, not done (8 of 10 yes, 7 of 10 no, 2 of 3 yes); never a one-step Reckoning")
	var s: Node = _session([_seat("red", "human", "You"), _seat("blue", "ai", "Grand Marshal Varek")], "orders")
	s.map.rules = 24
	s.map.victory = "orders"
	s.world = H.paint(s.map, {"beacon": ["red", 2], "ridge": ["red", 2], "mill": ["blue", 2], "gate": ["blue", 3], "harbor": ["blue", 2]})
	(s.world.players["red"] as Types.PlayerState).order = {"kind": "regions", "regions": ["northshore"]}
	var o: Dictionary = Facts.orders(s, "red")
	report.call(int(o.get("done", -1)) == 2 and int(o.get("of", -1)) == 3 and not bool(o.get("complete", true)) and Facts.orders(s, "blue").is_empty(),
		"the session's own order: 2 of the North Shore's 3 lands held (%s), and a commander without one has none" % str(o.get("title", "")))
	var words: Array = [Facts.progress_words(s, o), Facts.progress_words(s, {"kind": "road", "done": 2, "of": 5}), Facts.progress_words(s, {"kind": "break", "rival": "blue", "done": 0, "of": 1}),
		Facts.progress_words(s, {"kind": "holds", "done": 1, "of": 4}), Facts.progress_words(s, {"kind": "lands", "done": 11, "of": 14})]
	report.call(words == ["2 of 3 lands held", "3 lands still to take", "Grand Marshal Varek's capital still stands", "1 of 4 held", "11 of 14 lands held"], "each order's progress in its own words (%s)" % str(words))
	## a claim: public, and what breaks it
	report.call(Facts.claimants(s).is_empty() and Facts.revealed(s, "blue").is_empty(), "no claim made: nothing revealed")
	(s.world.players["blue"] as Types.PlayerState).order = {"kind": "lands", "n": 3}
	(s.world.players["blue"] as Types.PlayerState).claim = 4
	var rv: Dictionary = Facts.revealed(s, "blue")
	report.call(Facts.claimants(s) == ["blue"] and Facts.claim_round(s, "blue") == 4 and str(rv.get("title", "")) == "The Wide Realm" and Facts.revealed(s, "red").is_empty(),
		"a claim stands: Varek's order is revealed to the table (%s), yours stays yours" % str(rv.get("text", "")))
	report.call(Facts.breaks(s, "blue", rv) == "Take 1 land from Grand Marshal Varek." and Facts.breaks(s, "blue", {"kind": "regions", "lands": ["mill"]}) == "Take one of its lands from Grand Marshal Varek."
		and Facts.breaks(s, "blue", {"kind": "break", "lands": ["gate"]}) == "Take The Gate from Grand Marshal Varek."
		and Facts.to_break(s, "blue", rv, "Varek") == "take 1 land from Varek",
		"what breaks a claim, said plainly: \"%s\"" % Facts.breaks(s, "blue", rv))
	s.config["victory"] = "domination"
	s.map.victory = "domination"
	report.call(Facts.orders(s, "red").is_empty(), "a war for domination has no orders on the table")
	s.free()


func _crowns(report: Callable) -> void:
	var s: Node = _session([_seat("red", "human", "Dad"), _seat("blue", "ai", "Grand Marshal Varek"), _seat("green", "ai", "Quill"), _seat("gold", "ai", "Oren")], "capitals")
	s.map.rules = 24
	s.map.victory = "capitals"
	s.world = H.paint(s.map, {"mill": ["red", 3], "beacon": ["red", 1], "gate": ["blue", 4], "harbor": ["green", 3], "quarry": ["gold", 3], "docks": ["gold", 1], "ridge": ["blue", 2]})
	report.call(Facts.crowns_at_deployment(s) and Facts.crowns(s).is_empty(),
		"a Capital war names its crowns at deployment (the lands' first claim is no capital): before then the table has none to show")
	var caps := {"red": "mill", "blue": "gate", "green": "harbor", "gold": "quarry"}
	for pid in caps.keys():
		(s.world.players[pid] as Types.PlayerState).capital = caps[pid]
	var cr: Array = Facts.crowns(s)
	report.call(cr.size() == 4 and Facts.need(s) == 3 and Facts.one_short(s, cr, 3).is_empty() and Facts.crown_claim(s).is_empty(),
		"the session's crowns: four, three make a claim, nobody one short, no claim (%s)" % str(cr.map(func(c): return "%s:%s" % [c["land"], c["holder"]])))
	## Varek takes Quill's crown: two of the three
	s.world.get_territory("harbor").owner = "blue"
	cr = Facts.crowns(s)
	report.call(str(cr[2]["land"]) == "harbor" and str(cr[2]["founder"]) == "green" and str(cr[2]["holder"]) == "blue" and Facts.held(cr, "blue") == ["gate", "harbor"] and Facts.one_short(s, cr, 3) == ["blue"],
		"a crown taken stays where it was founded, its taker holds it, and he is one short (%s)" % str(Facts.held(cr, "blue")))
	## the battle report's world, a crown not yet fallen in it
	var view: Types.World = s.world.clone()
	view.get_territory("harbor").owner = "green"
	var cv: Array = Facts.crowns(s, view)
	report.call(str(cv[2]["holder"]) == "green" and Facts.one_short(s, cv, 3).is_empty(), "in the report the crowns are as the report shows them, not as the round will end")
	## a third crown, and the claim
	s.world.get_territory("quarry").owner = "blue"
	(s.world.players["blue"] as Types.PlayerState).claim = 5
	var cc: Dictionary = Facts.crown_claim(s)
	report.call(str(cc.get("by", "")) == "blue" and int(cc.get("since", 0)) == 5 and Facts.claimants(s) == ["blue"], "three crowns as a round ends: a claim on the war, Varek's, made in round 5 (%s)" % str(cc))
	s.config["victory"] = "domination"
	s.map.victory = "domination"
	report.call(Facts.crowns(s).is_empty() and Facts.need(s) == 0 and Facts.crown_claim(s).is_empty() and not Facts.crowns_at_deployment(s), "a war for domination has no crowns on the table (and its first claim is still a capital)")
	s.free()


func _knife() -> Types.MapDef:
	var m: Types.MapDef = H.knife7()
	m.dig_cap = 3
	m.rules = 23
	return m


func _after(w: Types.World, sheet: Types.Sheet) -> Types.World:
	## the world as the sheet leaves it: its columns gone (session.projected_world, for a sheet that places nothing)
	var a: Types.World = w.clone()
	for raw in sheet.packets:
		var p: Types.Packet = raw
		var ts: Types.TerritoryState = a.get_territory(p.from_id)
		ts.armies = maxi(0 if ts.garrison >= 1 else 1, ts.armies - p.strength)
	return a


func _lands(found: Array) -> Array:
	return found.map(func(o): return str(o["land"]))


func _walk_ins(report: Callable) -> void:
	## the Knife: The Gate is the crossing (Ridge to its north; Harbor, Docks and Quarry to its south)
	var m := _knife()
	## 1. The Gate marches on Ridge with all but one, and Harbor next door isn't marched on: the walk-in
	var w: Types.World = H.paint(m, {"gate": ["red", 6], "docks": ["red", 3], "quarry": ["red", 3], "ridge": ["blue", 4], "harbor": ["green", 5]})
	var sh: Types.Sheet = H.sheet("red", [H.pkt("gate", "ridge", 5)])
	var f: Array = BoardFacts.walk_ins(_after(w, sh), m, "red", sh)
	var punch: int = int(BoardFacts.threat_on(w, m, "red", "gate", {"ridge": true})["max"])
	report.call(f.size() == 1 and str(f[0]["land"]) == "gate" and int(f[0]["left"]) == 1 and int(f[0]["marched"]) == 5 and str(f[0]["by"]) == "green"
		and str(f[0]["from"]) == "harbor" and int(f[0]["max"]) == punch and punch >= 4,
		"a land left with one man beside a neighbour it isn't marching on is the walk-in: The Gate, for Green from Harbor with up to %d (%s)" % [punch, str(f)])
	## 2. the only enemy beside it is the one it marches on: he must beat the column on the border first (v2.4)
	var w2: Types.World = H.paint(m, {"gate": ["red", 6], "harbor": ["red", 2], "docks": ["red", 3], "quarry": ["red", 3], "ridge": ["blue", 4]})
	report.call(BoardFacts.walk_ins(_after(w2, sh), m, "red", sh).is_empty(), "a land that marches on its only enemy neighbour isn't one: he'd meet the column on the border")
	## 3. a land the sheet doesn't march out of is never one, however thin
	var hold: Types.Sheet = H.sheet("red", [H.pkt("docks", "harbor", 2)])
	var f3: Array = BoardFacts.walk_ins(_after(w, hold), m, "red", hold)
	report.call(not _lands(f3).has("gate"), "a land the sheet doesn't march out of isn't named (%s)" % str(_lands(f3)))
	report.call(BoardFacts.walk_ins(w, m, "red", H.sheet("red")).is_empty(), "a sheet with no columns leaves nothing open")
	## 4. the threat line: with its men home The Gate holds; the column takes it under the line
	var w4: Types.World = H.paint(m, {"gate": ["red", punch], "docks": ["red", 3], "quarry": ["red", 3], "ridge": ["blue", 4], "harbor": ["green", 5]})
	var p4: int = int(BoardFacts.threat_on(w4, m, "red", "gate", {"ridge": true})["max"])
	w4.get_territory("gate").armies = p4
	var s4: Types.Sheet = H.sheet("red", [H.pkt("gate", "ridge", p4 - 2)])
	var f4: Array = BoardFacts.walk_ins(_after(w4, s4), m, "red", s4)
	report.call(not BoardFacts.in_danger(p4, p4, false) and BoardFacts.in_danger(p4, 2, false) and f4.size() == 1 and int(f4[0]["left"]) == 2,
		"a land the column takes under the threat line is one too: %d at home holds against %d, the 2 left don't (%s)" % [p4, p4, str(f4)])
	## 5. a land lost either way isn't blamed on the column: 5 against an army, 2 sent, 3 left
	var w5: Types.World = H.paint(m, {"gate": ["red", 5], "docks": ["red", 3], "quarry": ["red", 3], "ridge": ["blue", 4], "harbor": ["green", 30]})
	var s5: Types.Sheet = H.sheet("red", [H.pkt("gate", "ridge", 2)])
	report.call(BoardFacts.walk_ins(_after(w5, s5), m, "red", s5).is_empty(), "a land in danger with every man home isn't blamed on the column (5 against 30, 2 sent)")
	## ...unless it leaves a single man: that's always said
	var s5b: Types.Sheet = H.sheet("red", [H.pkt("gate", "ridge", 4)])
	report.call(_lands(BoardFacts.walk_ins(_after(w5, s5b), m, "red", s5b)) == ["gate"], "...but left with one man it is, always")
	## 6. two lands open: the capital is named first, then the one a road home runs through
	var w6: Types.World = H.paint(m, {"gate": ["red", 6], "docks": ["red", 6], "ridge": ["blue", 4], "harbor": ["green", 5], "quarry": ["green", 5]})
	var s6: Types.Sheet = H.sheet("red", [H.pkt("gate", "ridge", 5), H.pkt("docks", "quarry", 5)])
	var plain: Array = _lands(BoardFacts.walk_ins(_after(w6, s6), m, "red", s6))
	m.capitals = true
	(w6.players["red"] as Types.PlayerState).capital = "docks"
	var capped: Array = BoardFacts.walk_ins(_after(w6, s6), m, "red", s6)
	report.call(plain.size() == 2 and plain.has("gate") and plain.has("docks") and _lands(capped)[0] == "docks" and bool(capped[0]["capital"]) and not bool(capped[1]["capital"]),
		"two lands left open are both found, the capital first (%s, then with Docks the capital %s)" % [str(plain), str(_lands(capped))])
	## 7. working it out leaves the world as it was
	report.call(w6.get_territory("gate").owner == "red" and w6.get_territory("gate").armies == 6 and w6.get_territory("docks").armies == 6, "working out the walk-ins leaves the world as it was")
