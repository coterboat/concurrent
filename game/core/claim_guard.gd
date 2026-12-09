## v2.8.5 (K1, a second-evening player, 9 Dec): his order done on a border land, the last round's recruits stopped at
## 2 on Fremont Pass ("1, plus 1 for each land of yours touching it") while Hask could bring 18 there, and nothing
## said so until the claim broke. The levée's cap is the rule and stays; this only says, while our claim stands,
## which of its lands an enemy beside it can out-number this round however we place, and lets Auto-place put
## the recruits there first (up to the cap: what a hand could place, no more).
## Words and placement advice only: no outcome reads this file.
extends RefCounted

const Types := preload("res://engine/types.gd")
const Victory := preload("res://engine/victory.gd")
const BoardFacts := preload("res://game/core/board_facts.gd")
const Style := preload("res://game/core/style.gd")


static func claim_lands(s: Node, pid: String) -> Array:
	## the lands of pid's standing claim ([] when he has none standing)
	var w: Types.World = s.world
	if w == null or not Victory.claimants(w).has(pid):
		return []
	if Victory.orders_war(s.map):
		return (s.orders_of(pid).get("lands", []) as Array).filter(func(t): return w.get_territory(str(t)) != null and w.get_territory(str(t)).owner == pid)
	var out: Array = []
	var ch: Dictionary = Victory.crown_holders(w)
	for land in ch.keys():
		if str(ch[land]) == pid:
			out.append(str(land))
	out.sort()
	return out


static func threatened(s: Node, pid: String) -> Array:
	## the claim's lands an enemy could bring more against than we could have there this round, recruits placed to the
	## cap: [{land, owner, max, most, room, from}], the widest gap first
	var w: Types.World = s.world
	var out: Array = []
	for t in claim_lands(s, pid):
		var th: Dictionary = BoardFacts.threat_on(w, s.map, pid, str(t))
		if th.is_empty():
			continue
		var room: int = int(s.place_cap(str(t))) if s.has_method("place_cap") else 0
		var most: int = w.get_territory(str(t)).held() + room
		if int(th["max"]) > most:
			out.append({"land": str(t), "owner": str(th["owner"]), "max": int(th["max"]), "most": most, "room": room, "from": str(th["from"])})
	out.sort_custom(func(a, b): return int(a["max"]) - int(a["most"]) > int(b["max"]) - int(b["most"]) or (int(a["max"]) - int(a["most"]) == int(b["max"]) - int(b["most"]) and str(a["land"]) < str(b["land"])))
	return out


static func words(s: Node, pid: String) -> String:
	## the advisor's words on it ("" when no land of the claim can be out-numbered)
	var th: Array = threatened(s, pid)
	if th.is_empty():
		return ""
	var bits: Array = []
	for d in th:
		bits.append("%s (%s could bring %d; it takes %s of our recruits, %d men at most)" % [s.hex_name(str(d["land"])), s.name_of(str(d["owner"])), int(d["max"]),
			"only %d" % int(d["room"]) if int(d["room"]) > 0 else "none", int(d["most"])])
	var lead: String = "Mind %s." % " and ".join(bits)
	return lead + " A land takes 1 recruit, plus 1 for each land of ours beside it, so men alone can't hold %s: strike where the blow would come from, or the claim breaks there." % ("it" if th.size() == 1 else "them")


static func lands_first(s: Node, pid: String) -> Array:
	## the order Auto-place fills the claim's out-numbered lands in, while the claim stands
	return threatened(s, pid).map(func(d): return str(d["land"]))
