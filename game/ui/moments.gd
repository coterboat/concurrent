## v1.13: the war's big moments, found in what the engine already reports, so the battlefield,
## the battle report and the war table can play them harder. Detection only: pure functions of
## the events, the odds and the score history (no Node, no sound); the callers stage them.
##   upset:        the winner had less than an UPSET chance when the fight began
##   last man:     one man left standing, and he won
##   lead change:  the sole leader on points is someone new after a round
##   retaken:      a commander marches back into a capital they lost
## v2.7: the turns that used to pass without a word, found the same way:
##   region won:    a commander holds every land of a region he didn't hold when the round began
##   region broken: a commander who held a region when the round began no longer does (and who broke it)
##   fallen:        a commander is out, and who took his last land
##   comeback:      the new sole leader was last at the halfway mark
##   last lands:    a commander is down to his last lands (LAST_LANDS or fewer), from more
##   last round:    the round being fought is the war's last
##   claims:        a claim to the war made, or broken (rules 24), and who broke it
## and the round's offences (who hurt whom, and how), which the grudges are kept from (game/core/banter.gd).
extends RefCounted

const Types := preload("res://engine/types.gd")
const Combat := preload("res://engine/combat.gd")
const MapLib := preload("res://engine/map.gd")

const OWED_SAID := ": half what that exchange was worth goes on their Fortune ledger, toward a favour of their own. It costs you nothing more than the favour." ## v2.9.2 (round 10, F9; rules 22, `Fortune.REBATE_22`)
const UPSET := 0.3 ## the winner's chance, before the fight, below which it was against the odds
const LAST_LANDS := 2 ## v2.7: this few lands left is a last stand...
const LAST_LANDS_FROM := 4 ## ...for a commander who once held this many


static func winner_chance(invasion: bool, a0: int, d0: int, a_won: bool, fort: int = 0) -> float:
	## what the side that won was given before the first volley (the odds bar's number)
	var p: float = Combat.capture_rate(a0, d0, Combat.MODE_VOLLEYS, fort) if invasion else Combat.volley_capture_rate(a0, d0, true)
	return p if a_won else 1.0 - p


static func upset(invasion: bool, a0: int, d0: int, a_won: bool, fort: int = 0) -> bool:
	return a0 > 0 and d0 > 0 and winner_chance(invasion, a0, d0, a_won, fort) < UPSET


static func leader(scores: Dictionary) -> String:
	## the sole leader on points ("" when two or more share the top)
	var best := -1
	var who := ""
	var tied := false
	for pid in scores.keys():
		var sc: int = int(scores[pid])
		if sc > best:
			best = sc
			who = str(pid)
			tied = false
		elif sc == best:
			tied = true
	return "" if tied else who


static func lead_change(history: Array) -> Dictionary:
	## {from, to} when the round just scored put a new sole leader on top ({} otherwise). A lead
	## that was shared before counts as a change only if someone now holds it alone.
	if history.size() < 2:
		return {}
	var before: String = leader(history[history.size() - 2].get("score", {}))
	var now: String = leader(history[history.size() - 1].get("score", {}))
	if now == "" or now == before:
		return {}
	return {"from": before, "to": now}


static func retaken(events: Array, capital_log: Array) -> Array:
	## [{land, pid, round}]: a commander marched back into a capital they had lost
	var out: Array = []
	for e in events:
		if str(e.get("kind", "")) != Types.EVENT_OCCUPIED:
			continue
		var land: String = str(e.get("terrId", ""))
		var pid: String = str(e.get("playerId", ""))
		for c in capital_log:
			if str(c.get("land", "")) == land and str(c.get("pid", "")) == pid:
				out.append({"land": land, "pid": pid, "round": int(c.get("round", 0))})
				break
	return out


# ================================================================ v2.7

static func _real(pid: String) -> bool:
	## a commander at the table (not nobody, not the neutral)
	return pid != "" and pid != Types.UNOCCUPIED and pid != "neutral" and not pid.begins_with("__")


static func region_holder(w: Types.World, map: Types.MapDef, region: String) -> String:
	## the commander who holds every land of the region ("" when nobody does)
	var who := ""
	for t in MapLib.region_members(map, region):
		var ts: Types.TerritoryState = w.get_territory(t)
		if ts == null or not _real(ts.owner) or (who != "" and ts.owner != who):
			return ""
		who = ts.owner
	return who


static func regions_won(pre: Types.World, post: Types.World, map: Types.MapDef) -> Array:
	## [{pid, region}]: a region whole in one commander's hands now that wasn't his when the round began
	var out: Array = []
	if pre == null or post == null or map == null:
		return out
	var ids: Array = map.region_bonus.keys()
	ids.sort()
	for r in ids:
		var now: String = region_holder(post, map, str(r))
		if now != "" and now != region_holder(pre, map, str(r)):
			out.append({"pid": now, "region": str(r)})
	return out


static func regions_broken(pre: Types.World, post: Types.World, map: Types.MapDef) -> Array:
	## [{pid, region, by, land}]: a region its holder no longer holds whole. `by` took `land` out of it
	## ("" when the land was only left empty)
	var out: Array = []
	if pre == null or post == null or map == null:
		return out
	var ids: Array = map.region_bonus.keys()
	ids.sort()
	for r in ids:
		var was: String = region_holder(pre, map, str(r))
		if was == "" or region_holder(post, map, str(r)) == was:
			continue
		var by := ""
		var land := ""
		for t in MapLib.region_members(map, str(r)):
			var o: String = post.get_territory(t).owner
			if o != was and land == "":
				land = str(t)
			if o != was and _real(o) and by == "":
				by = o
				land = str(t)
		out.append({"pid": was, "region": str(r), "by": by, "land": land})
	return out


static func fallen(events: Array) -> Array:
	## [{pid, by}]: a commander wiped out this round, and who took his last land
	var out: Array = []
	var last_taker := {} ## pid -> who last took a land of his
	var emptied := {} ## land -> who held it when it was emptied this round (a walk-in takes it from him)
	for e in events:
		var k: String = str(e.get("kind", ""))
		if k == Types.EVENT_BECAME_UNOCCUPIED:
			emptied[str(e.get("terrId", ""))] = str(e.get("previousOwner", ""))
		elif k == Types.EVENT_OCCUPIED:
			var land: String = str(e.get("terrId", ""))
			var prev: String = str(e.get("previousOwner", ""))
			var from: String = prev if _real(prev) else str(emptied.get(land, ""))
			emptied.erase(land)
			if _real(from) and from != str(e.get("playerId", "")):
				last_taker[from] = str(e.get("playerId", ""))
		elif k == Types.EVENT_PLAYER_ELIMINATED:
			var gone: String = str(e.get("playerId", ""))
			out.append({"pid": gone, "by": str(last_taker.get(gone, ""))})
	return out


static func halfway(history: Array, total: int) -> int:
	## the history entry that is the war's halfway mark: by the rounds when the war has a length, else
	## (a conquest) half of what has been fought so far
	return int(ceil(float(total) / 2.0)) if total > 0 else (history.size() - 1) / 2


static func comeback(history: Array, total: int) -> String:
	## the commander who just took the lead alone, having been last at the halfway mark ("" otherwise).
	## Last: nobody still in the war had fewer points, and somebody had more.
	var lc: Dictionary = lead_change(history)
	if lc.is_empty():
		return ""
	var half: int = halfway(history, total)
	if half < 2 or half >= history.size() - 1:
		return ""
	var who: String = str(lc["to"])
	var then: Dictionary = history[half].get("score", {})
	var lands: Dictionary = history[half].get("terr", {})
	if not then.has(who):
		return ""
	var mine: int = int(then[who])
	var behind := false
	for pid in then.keys():
		if str(pid) == who or int(lands.get(pid, 1)) <= 0:
			continue
		if int(then[pid]) < mine:
			return ""
		if int(then[pid]) > mine:
			behind = true
	return who if behind else ""


static func last_lands(history: Array, pid: String) -> int:
	## how many lands the commander is down to, when this round brought him to his last ones (0 otherwise)
	if history.size() < 2:
		return 0
	var now: int = int(history[-1].get("terr", {}).get(pid, 0))
	var before: int = int(history[-2].get("terr", {}).get(pid, 0))
	if now < 1 or now > LAST_LANDS or before <= LAST_LANDS:
		return 0
	var most := 0
	for h in history:
		most = maxi(most, int(h.get("terr", {}).get(pid, 0)))
	return now if most >= LAST_LANDS_FROM else 0


static func last_round(round_now: int, total: int, conquest: bool) -> bool:
	## the round being planned or fought is the one the war ends on (a conquest has none)
	return not conquest and total > 0 and round_now >= total


static func since_orders(was_name: String, now_name: String, land: String, was: int, now: int, same: bool, left: int = 0) -> String:
	## v2.8.4 (J3): what changed at the land between the orders and the battle, in a clause. v2.11 (round ten: "Reef
	## lost men before you arrived: 7 became 1", when six had marched on Sound): `left` men marched out by order
	if not same:
		return "%s took %s before you arrived: %d hold it now" % [now_name, land, now]
	if now > was:
		return "%s reinforced %s: %d became %d" % [was_name, land, was, now]
	if now < was:
		if left > 0 and left >= was - now:
			return "%d marched out of %s before you arrived: %d stayed" % [left, land, now]
		if left > 0:
			return "%d marched out of %s and more fell before you arrived: %d became %d" % [left, land, was, now]
		return "%s lost men before you arrived: %d became %d" % [land, was, now]
	return ""


static func marched_out(sheets: Array, pid: String, land: String) -> int:
	## v2.11: how many of `pid`'s men this round's orders marched out of a land
	var n := 0
	for sh in sheets:
		if (sh as Types.Sheet).player_id == pid:
			for pk in (sh as Types.Sheet).packets:
				if (pk as Types.Packet).from_id == land:
					n += (pk as Types.Packet).strength
	return n


static func favours_owed(who: String, gained: int) -> String:
	## v2.11 (round ten: "Fortune owes Captain Oren a favour" over three stars lit at once): as many as she paid
	return "Fortune owes %s %s" % [who, "a favour" if gained <= 1 else "%d favours" % gained]


static func favour_said(held: int, last: bool) -> String:
	## Fortune pays a favour as the round's battles are told. v2.9.2 (round 10, F7: the last round's reckoning said
	## "after an exchange that goes badly, throw it again" with no round left to throw in): on the war's last round
	## the favour is said for what it is, kept with nothing left to spend it on
	if last:
		return "The dice have been cruel. ✦ %d in hand, but the war ends with this round: there is no battle left to throw again." % held
	return "The dice have been cruel. ✦ %d in hand: after an exchange that goes badly, throw it again." % held


static func claims(events: Array, kind: String = Types.EVENT_CLAIMED) -> Array:
	## v2.7 (rules 24): the claims to the war made as the round ended (a Capital war's crowns, an order done
	## and revealed), or with EVENT_CLAIM_BROKEN the claims broken: the events themselves, in order
	var out: Array = []
	for e in events:
		if str(e.get("kind", "")) == kind:
			out.append(e)
	return out


static func breaker(facts: Array, pid: String) -> String:
	## who broke a commander's claim this round: the story's claim_broken fact names him, else the first
	## to take a land of his ("" when nobody took one: a land left empty, say)
	for f in facts:
		if str(f.get("kind", "")) == "claim_broken" and str(f.get("from", "")) == pid:
			return str(f.get("by", ""))
	for f in facts:
		if str(f.get("kind", "")) in ["capital", "took", "walkin"] and str(f.get("from", "")) == pid and _real(str(f.get("by", ""))):
			return str(f.get("by", ""))
	return ""


static func offences(events: Array, pre: Types.World, map: Types.MapDef) -> Array:
	## The round's plain facts of who hurt whom, in the order they happened, in the shape of the war's
	## story (history[i]["story"], engine/story.gd: docs/V27_PLAN.md, contract 2), for a war whose
	## session keeps none: [{kind, by, from, land, region}]
	##   took:    by took a land of from; "region" when that broke a region from held whole
	##   walkin:  the same, when from had marched men out of the land this round and nobody stood to fight for it
	##            (v2.9.1: a land that fell with men in it was told "left nobody behind")
	##   capital: by took the capital of from        out: by took the last land of from
	var out: Array = []
	if pre == null or map == null:
		return out
	var vacated := {} ## land -> the commander who marched men out of it this round
	var stood := {} ## land -> how many stood in it when it was fought for this round
	var emptied := {} ## land -> who held it when it was emptied this round
	var last_loss := {} ## commander -> [by, land]
	var broken := {}
	for e in events:
		var k: String = str(e.get("kind", ""))
		if k == Types.EVENT_VACATED:
			vacated[str(e.get("from", ""))] = str(e.get("playerId", ""))
		elif k == Types.EVENT_INVASION or k == Types.EVENT_MELEE:
			## v2.9.1 (round 8, F3): who stood in the land when it was taken; a walk-in is only one nobody fought
			stood[str(e.get("to", ""))] = int(e.get("defenderSize", 0))
		elif k == Types.EVENT_BECAME_UNOCCUPIED:
			emptied[str(e.get("terrId", ""))] = str(e.get("previousOwner", ""))
		elif k == Types.EVENT_OCCUPIED:
			var land: String = str(e.get("terrId", ""))
			var by: String = str(e.get("playerId", ""))
			var prev: String = str(e.get("previousOwner", ""))
			var from: String = prev if _real(prev) else str(emptied.get(land, ""))
			emptied.erase(land)
			if not _real(from) or from == by or not _real(by):
				continue
			var f := {"kind": "walkin" if str(vacated.get(land, "")) == from and int(stood.get(land, 0)) == 0 else "took", "by": by, "from": from, "land": land}
			var td: Types.TerritoryDef = map.get_territory(land)
			if td != null and td.region != "" and not broken.has(td.region) and region_holder(pre, map, td.region) == from:
				broken[td.region] = true
				f["region"] = td.region
			out.append(f)
			last_loss[from] = [by, land]
		elif k == Types.EVENT_CAPITAL_TAKEN:
			out.append({"kind": "capital", "by": str(e.get("by", "")), "from": str(e.get("playerId", "")), "land": str(e.get("terrId", ""))})
		elif k == Types.EVENT_PLAYER_ELIMINATED:
			var gone: String = str(e.get("playerId", ""))
			var how: Array = last_loss.get(gone, ["", ""])
			out.append({"kind": "out", "from": gone, "by": str(how[0]), "land": str(how[1])})
	return out
