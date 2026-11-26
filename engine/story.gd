## v2.7 the war's story, kept round by round. A round's plain facts, in the order they happened, read
## off its events: who took what from whom, who walked into a land its owner had marched out of, a
## capital falling, a commander put out, a region won, the lead changing hands, a battle that went
## against the odds. And from the story so far, the feuds: who has hurt whom, and how much it still
## smarts. A rival's voice speaks of these and his planning leans on them (engine/ai.gd, rules 24), so
## what he says is what he does. Reading changes nothing. No Node. No UI. No RNG.
##
## A fact is a Dictionary with "kind" and whichever of these apply:
##   "took"    by, from, land, n (the men who hold it now); "region" when it broke a region `from` held whole
##   "walkin"  by, from, land, n: `from` had marched men out of it this round (the tallies' walk-in)
##   "capital" by, from, land; in a Capital war "crown" is the commander who founded it
##   "out"     from (the commander put out), by (who took their last land, "" if nobody), land
##   "region"  by, region, n (its bonus); "from" when it was taken whole from a rival who held it
##   "lead"    by (the new leader), from (the old), n (the new leader's score)
##   "upset"   by (the attacker who won what the odds said he wouldn't), from, land, n (his men)
##   "held"    by (the defender who held what the odds said he wouldn't), from (the attacker), land, n
##   "claim"         by, how ("capitals" | "orders"), and n, need (the crowns he holds, the crowns it takes) or
##                   n, of (his order's progress): his claim to the war is made; it wins if it stands a round
##   "claim_broken"  from (the claimant), by (who took a land from him this round, "" if nobody did), how
extends RefCounted

const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Income := preload("res://engine/income.gd")
const Combat := preload("res://engine/combat.gd")

const NEUTRAL := "neutral"
const LONG_ODDS := 0.3 ## an assault won below this, or lost above 1 - this, went against the odds

## how much each hurt weighs in a feud, and how fast it cools
const HEAT := {"capital": 4.0, "claim_broken": 2.0, "walkin": 1.5, "took": 1.0, "held": 0.5}
const HEAT_REGION := 1.0 ## more, when the land taken broke a region he held whole
const COOL := 0.8 ## a hurt counts a fifth less for every round since
const WHY_MOST := 6 ## the facts a feud carries, the newest first


static func commander(pid: String) -> bool:
	return pid != Types.UNOCCUPIED and pid != NEUTRAL and not pid.begins_with("__")


static func leader_of(w: Types.World, map: Types.MapDef) -> String:
	## the leader as the round's Score event names one: score, then regions held, then men
	var best := [-1, -1, -1]
	var leader := ""
	for pid in MapLib.living_player_ids(w):
		var mine := MapLib.player_territory_ids(w, pid)
		if mine.is_empty():
			continue
		var regions := 0
		for region in map.region_bonus.keys():
			if MapLib.holds_region(w, map, pid, str(region)):
				regions += 1
		var men := 0
		for t in mine:
			men += w.get_territory(t).held()
		var tup := [Income.score_of(w, map, pid), regions, men]
		if leader == "" or _better(tup, best):
			best = tup
			leader = pid
	return leader


static func _better(a: Array, b: Array) -> bool:
	for i in a.size():
		if int(a[i]) != int(b[i]):
			return int(a[i]) > int(b[i])
	return false


static func region_holder(w: Types.World, map: Types.MapDef, region: String) -> String:
	## the commander who holds every land of a region ("" if nobody does)
	var who := ""
	for t in MapLib.region_members(map, region):
		var ts: Types.TerritoryState = w.get_territory(t)
		if ts == null or not commander(ts.owner) or (who != "" and ts.owner != who):
			return ""
		who = ts.owner
	return who


static func of_round(before: Types.World, after: Types.World, events: Array, map: Types.MapDef) -> Array:
	## the facts of one resolved round: `before` as its orders were sealed, `after` as it ended
	var out: Array = []
	var vacated := {} ## land -> the commander who marched men out of it this round
	var lost := {} ## land -> who held it when it was emptied this round
	var last_loss := {} ## commander -> [by, land]: the last land taken from them
	var broken := {} ## region -> true once a fact has said it was broken
	var held_before := {} ## region -> who held it whole as the round began
	for region in map.region_bonus.keys():
		held_before[str(region)] = region_holder(before, map, str(region))
	for e in events:
		match str(e.get("kind", "")):
			Types.EVENT_VACATED:
				vacated[str(e.get("from", ""))] = str(e.get("playerId", ""))
			Types.EVENT_BECAME_UNOCCUPIED:
				lost[str(e.get("terrId", ""))] = str(e.get("previousOwner", ""))
			Types.EVENT_OCCUPIED:
				var land: String = str(e.get("terrId", ""))
				var by: String = str(e.get("playerId", ""))
				var prev: String = str(e.get("previousOwner", ""))
				var from: String = prev if prev != "" else str(lost.get(land, ""))
				lost.erase(land)
				if from == "" or from == by or not commander(by):
					continue
				## a walk-in, as the war's tallies count one: its commander had marched men out of it this round
				var walked: bool = str(vacated.get(land, "")) == from
				var f := {"kind": "walkin" if walked else "took", "by": by, "from": from, "land": land, "n": int(e.get("armies", 1))}
				var td: Types.TerritoryDef = map.get_territory(land)
				if td != null and td.region != "" and commander(from) and str(held_before.get(td.region, "")) == from and not broken.has(td.region):
					broken[td.region] = true
					f["region"] = td.region
				out.append(f)
				if commander(from):
					last_loss[from] = [by, land]
			Types.EVENT_INVASION:
				if bool(e.get("pending", false)) or int(e.get("reservesAdded", 0)) > 0:
					continue
				var att: String = str(e.get("attackerId", ""))
				var def: String = str(e.get("defenderId", ""))
				if not commander(att):
					continue
				var to: String = str(e.get("to", ""))
				var p: float = Combat.capture_rate(int(e.get("attackerSize", 1)), int(e.get("defenderSize", 1)), map.battle, MapLib.defender_bonus(before, map, to))
				if bool(e.get("attackerWon", false)) and p < LONG_ODDS:
					out.append({"kind": "upset", "by": att, "from": def, "land": to, "n": int(e.get("attackerSize", 0))})
				elif not bool(e.get("attackerWon", false)) and not bool(e.get("fellBack", false)) and p > 1.0 - LONG_ODDS and commander(def):
					out.append({"kind": "held", "by": def, "from": att, "land": to, "n": int(e.get("attackerSize", 0))})
			Types.EVENT_CAPITAL_TAKEN:
				## (in a Capital war the one who lost it is whoever held it, and the crown is its founder's)
				var cf := {"kind": "capital", "by": str(e.get("by", "")), "from": str(e.get("heldBy", e.get("playerId", ""))), "land": str(e.get("terrId", ""))}
				if e.has("crown"):
					cf["crown"] = str(e["crown"])
				out.append(cf)
			Types.EVENT_CLAIMED:
				var how: String = str(e.get("how", ""))
				if how == "orders":
					out.append({"kind": "claim", "by": str(e.get("playerId", "")), "how": how, "n": int(e.get("done", 0)), "of": int(e.get("of", 0))})
				else:
					out.append({"kind": "claim", "by": str(e.get("playerId", "")), "how": how, "n": int(e.get("held", 0)), "need": int(e.get("need", 0))})
			Types.EVENT_CLAIM_BROKEN:
				var lost_by := ""
				var who: String = str(e.get("playerId", ""))
				for f0 in out:
					if str(f0["kind"]) in ["capital", "took", "walkin"] and str(f0.get("from", "")) == who and lost_by == "":
						lost_by = str(f0.get("by", ""))
				out.append({"kind": "claim_broken", "from": who, "by": lost_by, "how": str(e.get("how", ""))})
			Types.EVENT_PLAYER_ELIMINATED:
				var dead: String = str(e.get("playerId", ""))
				var how: Array = last_loss.get(dead, ["", ""])
				out.append({"kind": "out", "from": dead, "by": str(how[0]), "land": str(how[1])})
	var regions: Array = map.region_bonus.keys()
	regions.sort()
	for region in regions:
		var now: String = region_holder(after, map, str(region))
		var was: String = str(held_before.get(str(region), ""))
		if now != "" and now != was:
			var rf := {"kind": "region", "by": now, "region": str(region), "n": int(map.region_bonus[region])}
			if was != "":
				rf["from"] = was
			out.append(rf)
	var lead_was: String = leader_of(before, map)
	var lead_now: String = leader_of(after, map)
	if lead_now != "" and lead_was != "" and lead_now != lead_was:
		out.append({"kind": "lead", "by": lead_now, "from": lead_was, "n": Income.score_of(after, map, lead_now)})
	return out


static func grudges(stories: Array) -> Dictionary:
	## who has hurt whom, from the story so far: {the one hurt: {the one who did it: {"heat", "why"}}}.
	## `stories` is one list of facts a round, the oldest first (history[i]["story"]). A hurt cools
	## by COOL for every round since, so last round's looms largest.
	var out := {}
	var last: int = stories.size() - 1
	for i in stories.size():
		var age: int = last - i
		var k: float = pow(COOL, float(age))
		for raw in stories[i]:
			var f: Dictionary = raw
			var kind: String = str(f.get("kind", ""))
			if not HEAT.has(kind):
				continue
			## a land held against the odds: the one who came for it is the one resented
			var hurt: String = str(f.get("by", "")) if kind == "held" else str(f.get("from", ""))
			var doer: String = str(f.get("from", "")) if kind == "held" else str(f.get("by", ""))
			if not commander(hurt) or not commander(doer) or hurt == doer:
				continue
			var w: float = float(HEAT[kind]) + (HEAT_REGION if f.has("region") and kind != "held" else 0.0)
			if not out.has(hurt):
				out[hurt] = {}
			if not (out[hurt] as Dictionary).has(doer):
				out[hurt][doer] = {"heat": 0.0, "why": []}
			var g: Dictionary = out[hurt][doer]
			g["heat"] = float(g["heat"]) + w * k
			var why: Dictionary = f.duplicate()
			why["round"] = i
			(g["why"] as Array).push_front(why)
	for a in out.keys():
		for b in (out[a] as Dictionary).keys():
			var why2: Array = out[a][b]["why"]
			if why2.size() > WHY_MOST:
				out[a][b]["why"] = why2.slice(0, WHY_MOST)
	return out


static func heat_of(stories: Array, pid: String) -> Dictionary:
	## one commander's grudges: {the one who hurt him: heat}. What his planning leans on.
	var mine: Dictionary = grudges(stories).get(pid, {})
	var out := {}
	for b in mine.keys():
		out[b] = float(mine[b]["heat"])
	return out


static func feuds(stories: Array, living: Array = []) -> Array:
	## [{"a": the one hurt, "b": the one who did it, "heat", "why": [facts, the newest first, each with
	## its "round"]}], the hottest first. With `living`, only feuds between commanders still in the war.
	var g: Dictionary = grudges(stories)
	var out: Array = []
	for a in g.keys():
		for b in (g[a] as Dictionary).keys():
			if not living.is_empty() and (not living.has(a) or not living.has(b)):
				continue
			out.append({"a": str(a), "b": str(b), "heat": float(g[a][b]["heat"]), "why": g[a][b]["why"]})
	out.sort_custom(func(x, y):
		if float(x["heat"]) != float(y["heat"]):
			return float(x["heat"]) > float(y["heat"])
		if str(x["a"]) != str(y["a"]):
			return str(x["a"]) < str(y["a"])
		return str(x["b"]) < str(y["b"]))
	return out
