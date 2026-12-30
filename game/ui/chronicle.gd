## v2.7: the war, told and played back.
##
## The words (static, no screen needed: the tests read them): `Chronicle.lines(session)` tells a finished
## war in six to ten lines a person might have written, from the story the war keeps round by round
## (docs/V27_PLAN.md, contract 2; game/core/career.gd `annals` when the session keeps none): the round it
## swung, the capital that fell, the walk-in, who broke whom.
##
## The film (this Control): the map played back round by round on the game's own board, lands taking their
## new colour as they change hands, a scrubber, and each of the chronicle's lines landing on its round.
##   var film := Chronicle.new(); film.session = s; add_child(film)     # fills its parent; `closed` when done
extends Control

const Style := preload("res://game/core/style.gd")
const Career := preload("res://game/core/career.gd")
const Types := preload("res://engine/types.gd")
const Income := preload("res://engine/income.gd")
const MapLib := preload("res://engine/map.gd")
const Victory := preload("res://engine/victory.gd")
const Story := preload("res://engine/story.gd")

signal closed

const MOST := 12 ## (v2.11: ten, until a war of ten rounds; a war under eight still has ten)
const MOST_SHORT := 10 ## lines in a chronicle, the opening and the ending among them
const LEAST := 6
const WORDS := ["no", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve"]


# ================================================================ the words

static func lines(session: Node, an: Dictionary = {}) -> Array:
	## [{"round": n, "text": String, "kind": String}] in the order they happened: the opening, the moments
	## that made the war, the ending. `round` is the round a line belongs to (0: the deployment)
	if an.is_empty():
		an = Career.annals(session)
	var rounds: Array = an.get("rounds", [])
	var told := false
	for rec in rounds:
		if not (rec.get("story", []) as Array).is_empty():
			told = true
	var per_round: Array = [] ## [[round, facts]]
	if told:
		for rec in rounds:
			per_round.append([int(rec["round"]), rec.get("story", [])])
	else:
		per_round = _from_history(session)
	var ctx := {"s": session, "seed": int(session.match_seed)}
	var cands: Array = [] ## {"round", "text", "kind", "w", "i"}
	var fallen := {} ## a capital that fell -> whose it was
	var retook := {} ## a land told as taken back -> the round (a Capital war's crown is told so once, not twice)
	var retook_by := {} ## land -> who took it back
	var leads: Array = []
	var last_round := 0
	var first_blow := false
	## v2.7, the claim (a Capital war's crowns, a Secret orders war's order done): the turns of those wars. The
	## claim that won the war weighs most; one broken, next
	var recs := {}
	for rec in rounds:
		recs[int(rec.get("round", 0))] = rec
	var won_how: Dictionary = Career.how_won(session) if str(session.winner) != "" else {}
	var won_since: int = int((won_how.get("detail", {}) as Dictionary).get("since", -1)) if str(won_how.get("how", "")) in ["capitals", "orders"] else -1
	var crowns_all: int = _crowns_all(session)
	var final_round := 0
	for pr in per_round:
		final_round = maxi(final_round, int(pr[0]))
	for pr in per_round:
		var rn: int = int(pr[0])
		last_round = maxi(last_round, rn)
		var facts: Array = pr[1]
		var took := {} ## by -> {"n", "from": {pid: n}}
		var walks := {} ## by -> [facts]
		## v2.9.1 (round 8, F3): the story's "walkin" is any land its commander marched men out of; the chronicle's
		## words ("left nobody behind", "without a man") are true only of one nobody stood in. Where the round's
		## events say men stood and fought for it, it is told as taken
		var stood := {} ## land -> men who stood in it when it was fought for this round
		for e in (recs.get(rn, {}) as Dictionary).get("events", []):
			if typeof(e) == TYPE_DICTIONARY and str(e.get("kind", "")) in [Types.EVENT_INVASION, Types.EVENT_MELEE]:
				stood[str(e.get("to", ""))] = maxi(int(stood.get(str(e.get("to", "")), 0)), int(e.get("defenderSize", 0)))
		## v2.10 (the second session, player C: the war's story "left out the two moments I'll remember", the Fortune
		## re-throw that saved Beacon among them): a favour of Fortune that paid, told when the one who called it won
		## v2.10 (player C's other one: "the failed 41% assault and retreat"): a player's assault beaten off, the men brought
		## home: the biggest of the war, told when the chronicle has room (weight 5: the small things)
		var back: Dictionary = fell_back(session, (recs.get(rn, {}) as Dictionary).get("events", []))
		if not back.is_empty():
			cands.append(_c(rn, "fell_back", 5 if int(back["sent"]) >= 8 else 3, "At %s %s %d at %s %d, were beaten off, and brought %d home." % [
				_land(ctx, str(back["land"])), _who(ctx, str(back["by"])) + " threw", int(back["sent"]), _owns(ctx, str(back["from"])), int(back["against"]), int(back["home"])]))
		var favour: Dictionary = fortune_paid((recs.get(rn, {}) as Dictionary).get("events", []))
		if not favour.is_empty():
			cands.append(_c(rn, "fortune", 7, _pick(ctx, rn, "fortune", [
				"At %s %s on Fortune's favour for one more throw, and it paid." % [_land(ctx, str(favour["land"])), _who(ctx, str(favour["by"])) + " called"],
				"%s asked Fortune for a favour at %s, and got it." % [_who(ctx, str(favour["by"]), true), _land(ctx, str(favour["land"]))]])))
		for f in facts:
			var kind: String = str(f.get("kind", ""))
			if kind == "walkin" and int(stood.get(str(f.get("land", "")), 0)) > 0:
				kind = "took"
			var by: String = str(f.get("by", ""))
			var from: String = str(f.get("from", ""))
			var land: String = str(f.get("land", ""))
			if (kind == "took" or kind == "walkin") and fallen.has(land) and str(fallen[land]) == by:
				fallen.erase(land)
				retook[land] = rn
				retook_by[land] = by
				cands.append(_c(rn, "retaken", 9, _pick(ctx, rn, land, [
					"%s took %s back." % [_who(ctx, by, true), _land(ctx, land)],
					"%s came back for %s, and got it." % [_who(ctx, by, true), _land(ctx, land)]])))
				continue
			if (kind == "took" or kind == "walkin") and retook.has(land) and (int(retook[land]) < rn or str(retook_by.get(land, "")) != by) and Story.commander(by):
				if facts.any(func(x): return str(x.get("kind", "")) == "capital" and str(x.get("land", "")) == land and str(x.get("by", "")) == by and x.has("crown")):
					retook.erase(land)
					continue ## (its crown is told: once)
				## v2.11 (a posting won with Harbor taken in round 3, lost in 4 and taken again in 5: the story stopped at "Oren
				## came back for Harbor, and got it")
				cands.append(_c(rn, "retaken", 9, "%s took %s %s%s." % [_who(ctx, by, true), _land(ctx, land), "again" if from == str(retook_by.get(land, "")) and int(retook[land]) < rn else "from %s" % _who(ctx, from), ", and kept it" if str((session.world.get_territory(land)).owner) == by and str(session.winner) != "" else ""]))
				retook.erase(land)
				continue
			if kind == "capital" and f.has("crown") and int(retook.get(land, -1)) == rn and str(retook_by.get(land, "")) == by:
				continue ## (a Capital war: the crown taken back is the land taken back, told the once)
			if kind == "claim":
				## (claims made in the same round are told in one line, the war's winner's first: the rest skip)
				var claims_here: Array = facts.filter(func(x): return str(x.get("kind", "")) == "claim")
				if claims_here[0] != f:
					continue
				var lead_f: Dictionary = f
				for f2 in claims_here:
					if str(f2.get("by", "")) == str(session.winner):
						lead_f = f2
				var also: Array = []
				for f2 in claims_here:
					if f2 != lead_f:
						also.append(str(f2.get("by", "")))
				var won_it: bool = str(lead_f.get("by", "")) == str(session.winner) and rn == won_since
				cands.append(_c(rn, "claim", 11 if won_it else 8, _claim_line(ctx, lead_f, recs.get(rn, {}), crowns_all, also)))
				continue
			if kind == "claim_broken":
				cands.append(_c(rn, "claim_broken", 10, _broken_line(ctx, f, facts)))
				continue
			if kind == "took" and not first_blow and from != "" and from != Income.NEUTRAL_ID:
				## the first land to change hands by force: every war has one, and a short war few others
				first_blow = true
				cands.append(_c(rn, "first", 4, "The first blow fell at %s: %s took it from %s." % [_land(ctx, land), _who(ctx, by), _who(ctx, from)]))
			if kind == "took" and str(f.get("region", "")) != "" and from != "" and from != Income.NEUTRAL_ID:
				var broke: String = _region(ctx, str(f["region"]))
				cands.append(_c(rn, "broke", 6, _pick(ctx, rn, land, [
					"%s took %s, and %s was no longer %s alone." % [_who(ctx, by, true), _land(ctx, land), broke, _theirs(ctx, from)],
					"At %s, %s broke %s hold on %s." % [_land(ctx, land), _who(ctx, by), _owns(ctx, from), broke]])))
			match kind:
				"took":
					if not took.has(by):
						took[by] = {"n": 0, "from": {}}
					took[by]["n"] = int(took[by]["n"]) + 1
					took[by]["from"][from] = int((took[by]["from"] as Dictionary).get(from, 0)) + 1
				"walkin":
					## v2.11 (B-030: "You took Briargate, Oren's crown", then "Oren marched out of Briargate and left nobody
					## behind. You walked in."): the capital's own line says it, once
					if facts.any(func(x): return str(x.get("kind", "")) == "capital" and str(x.get("land", "")) == land and str(x.get("by", "")) == by):
						continue
					if not walks.has(by):
						walks[by] = []
					(walks[by] as Array).append(f)
				"capital":
					fallen[land] = from
					if f.has("crown"):
						## a Capital war: the crown stays where it stood, and whoever takes it holds it
						var crown: String = str(f["crown"])
						if crown == by:
							cands.append(_c(rn, "capital", 9, "%s took back %s, %s own crown, from %s." % [_who(ctx, by, true), _land(ctx, land), _owns(ctx, by), _who(ctx, from)]))
						elif crown == from and facts.any(func(x): return str(x.get("kind", "")) == "walkin" and str(x.get("land", "")) == land and str(x.get("by", "")) == by) and int(stood.get(land, 0)) == 0:
							cands.append(_c(rn, "capital", 9, "%s marched out of %s and left nobody behind, and %s took the crown there without a fight." % [_who(ctx, from, true), _land(ctx, land), _who(ctx, by)]))
						elif crown == from:
							cands.append(_c(rn, "capital", 9, _pick(ctx, rn, land, [
								"%s took %s, %s crown, walls and treasury and all." % [_who(ctx, by, true), _land(ctx, land), _owns(ctx, from)],
								"%s, %s crown, fell to %s. In a war for the crowns it stayed where it stood, and answered to %s now." % [_land(ctx, land), _owns(ctx, from), _who(ctx, by), _who(ctx, by)]])))
						else:
							cands.append(_c(rn, "capital", 9, "%s took %s from %s, and %s crown changed hands again." % [_who(ctx, by, true), _land(ctx, land), _who(ctx, from), _owns(ctx, crown)]))
					else:
						cands.append(_c(rn, "capital", 9, _pick(ctx, rn, land, [
							"%s, %s capital, fell to %s." % [_land(ctx, land), _owns(ctx, from), _who(ctx, by)],
							("%s took %s, and %s court fled with what it could carry." if not facts.any(func(x): return str(x.get("kind", "")) == "out" and str(x.get("from", "")) == from) else "%s took %s, %s capital, and there was nowhere left for the court to go.") % [_who(ctx, by, true), _land(ctx, land), _owns(ctx, from)]])))
					if facts.any(func(x): return str(x.get("kind", "")) == "upset" and str(x.get("land", "")) == land and str(x.get("by", "")) == by):
						cands[-1]["text"] = str(cands[-1]["text"]) + " The odds were all the other way."
				"out":
					var gone: String = from
					var on: String = " The war went on without you." if session.seats.size() > 2 else "" ## (v2.11: of two, nobody goes on)
					if _is_you(ctx, gone):
						cands.append(_c(rn, "out", 10, ("%s took the last of your lands.%s" % [_who(ctx, by, true), on]) if by != "" else "The last of your lands fell.%s" % on))
					elif by != "":
						cands.append(_c(rn, "out", 10, "%s took the last of %s lands. One commander fewer at the table." % [_who(ctx, by, true), _owns(ctx, gone)]))
					else:
						cands.append(_c(rn, "out", 10, "The last of %s lands fell. One commander fewer at the table." % _owns(ctx, gone)))
				"region":
					var n: int = int(f.get("n", 0))
					var paid: bool = n > 0 and (str(session.winner) == "" or rn < final_round) ## (v2.11, round ten: "four more men a round", in the last one)
					var rname: String = _region(ctx, str(f.get("region", "")))
					var pay: String = (": %s more men a round" % _num(n)) if paid else ""
					if from != "" and from != Income.NEUTRAL_ID:
						cands.append(_c(rn, "region", 6 + mini(n, 3), "%s took the whole of %s from %s%s." % [_who(ctx, by, true), rname, _who(ctx, from), pay]))
					else:
						cands.append(_c(rn, "region", 5 + mini(n, 3), _pick(ctx, rn, rname, [
							"The whole of %s answered to %s now%s." % [rname, _who(ctx, by), pay],
							"%s took the last of %s%s." % [_who(ctx, by, true), rname, (", and its %s men a round" % _num(n)) if paid else ""]])))
				"lead":
					leads.append({"round": rn, "by": by, "from": from})
				"upset":
					## v2.11 (two lines running, both "you took Keep"): a capital taken against the odds is told once, with the capital
					if not facts.any(func(x): return str(x.get("kind", "")) == "capital" and str(x.get("land", "")) == land and str(x.get("by", "")) == by):
						cands.append(_c(rn, "upset", 7, _upset(ctx, f)))
				"held":
					if from != "":
						var men: int = int(f.get("n", 0))
						if men > 0:
							cands.append(_c(rn, "held", 6, "%s held %s against %s %s, when nobody gave them a chance." % [_who(ctx, by, true), _land(ctx, land), _owns(ctx, from), _num(men)]))
						else:
							cands.append(_c(rn, "held", 5, "%s held %s against %s, when nobody gave them a chance." % [_who(ctx, by, true), _land(ctx, land), _who(ctx, from)]))
		for by in took.keys():
			var n2: int = int(took[by]["n"])
			if n2 < 3:
				continue
			var most := ""
			for from2 in (took[by]["from"] as Dictionary).keys():
				if int(took[by]["from"][from2]) >= n2 - 1 and str(from2) != "" and str(from2) != Income.NEUTRAL_ID:
					most = str(from2)
			var tail: String = (", most of them off %s" % _who(ctx, most)) if most != "" else ""
			cands.append(_c(rn, "sweep", 3 + n2, "%s took %s lands in a single round%s." % [_who(ctx, str(by), true), _num(n2), tail]))
		for by in walks.keys():
			var ws: Array = walks[by]
			if ws.size() >= 2:
				var again: bool = int(ctx.get("walks_" + str(by), 0)) > 0
				ctx["walks_" + str(by)] = int(ctx.get("walks_" + str(by), 0)) + 1
				if again:
					cands.append(_c(rn, "walkin", 7, "And again: %s walked into %s more lands their own commanders had left empty." % [_who(ctx, str(by)), _num(ws.size())]))
				else:
					cands.append(_c(rn, "walkin", 7, "%s walked into %s lands left without a man to hold them." % [_who(ctx, str(by), true), _num(ws.size())]))
			else:
				var w: Dictionary = ws[0]
				var owner: String = str(w.get("from", ""))
				var wl: String = _land(ctx, str(w.get("land", "")))
				if owner == "" or owner == Income.NEUTRAL_ID:
					cands.append(_c(rn, "walkin", 4, "%s walked into %s. Nobody was there to stop it." % [_who(ctx, str(by), true), wl]))
				else:
					cands.append(_c(rn, "walkin", 6, _pick(ctx, rn, wl, [
						"%s marched out of %s and left nobody behind. %s walked in." % [_who(ctx, owner, true), wl, _who(ctx, str(by), true)],
						"%s stripped %s bare to strike elsewhere, and %s walked right in." % [_who(ctx, owner, true), wl, _who(ctx, str(by))]])))
	## the lead: the last time it changed hands for good is the round the war swung
	var winner: String = str(session.winner)
	for i in leads.size():
		var ld: Dictionary = leads[i]
		var by2: String = str(ld["by"])
		## (v2.11: not in a war won by its crowns or orders: points settled nothing there, and the paper has it turn on the claim)
		var by_points: bool = not str(Career.how_won(session).get("how", "")) in ["capitals", "orders"]
		if i == leads.size() - 1 and by2 == winner and winner != "" and by_points and int(ld["round"]) < last_round:
			## (v2.11: a lead taken from the level start of round 1 swung nothing: the paper beside it says he led from the first)
			if int(ld["round"]) == 1:
				cands.append(_c(1, "swung", 10, "%s took the lead, and %s never caught." % [_who(ctx, by2, true), _was(ctx, by2)]))
			else:
				## v2.11 (level at 16 as round 4 ended, ahead from 5: this said 4 and the paper 5): the paper's own reckoning, the
				## round after which he was alone at the head
				var turn: Dictionary = load("res://game/ui/war_gazette.gd").turning_point(session, per_round)
				if str(turn.get("how", "")) == "lead" and int(turn.get("round", 0)) > 0:
					ld = {"round": int(turn["round"]), "from": str(turn["from"]) if str(turn.get("from", "")) != "" else str(ld["from"]), "by": by2}
				cands.append(_c(int(ld["round"]), "swung", 10, "This was the round it swung: %s went past %s and %s never caught." % [_who(ctx, by2), _who(ctx, str(ld["from"])), _was(ctx, by2)]))
		else:
			cands.append(_c(int(ld["round"]), "lead", 5, _pick(ctx, int(ld["round"]), by2, [
				"%s went past %s into the lead." % [_who(ctx, by2, true), _who(ctx, str(ld["from"]))],
				"%s took the lead from %s." % [_who(ctx, by2, true), _who(ctx, str(ld["from"]))]])))
	var hist: Array = session.history
	if winner != "" and hist.size() >= 5:
		var led_all := true
		for i in range(1, hist.size()):
			if _top(hist[i]) != winner:
				led_all = false
		if led_all and not cands.any(func(x): return str(x["kind"]) == "swung" and int(x["round"]) == 1): ## (v2.11: "never caught" at round 1 and "never headed" at the last: one thing, said twice)
			## v2.11 (the playback said it at round 1, before anyone could know): told at the round that proved it
			cands.append(_c(last_round, "led", 7, "%s led from the first round and %s never headed." % [_who(ctx, winner, true), _was(ctx, winner)]))
	## v2.11 (a war lost by a point: the last stand, 25 men against 32 with 51 dead, was "The great battle" in the paper and
	## nowhere in the chronicle): the war's biggest assault, unless a line of its round already tells that land's fight
	var big: Dictionary = load("res://game/ui/war_gazette.gd").great_battle(rounds)
	if not big.is_empty() and int(big["fell"]) >= 10:
		var bl: String = _land(ctx, str(big["land"]))
		var said_it: bool = cands.any(func(c): return int(c["round"]) == int(big["round"]) and str(c["kind"]) in ["fell_back", "fortune", "upset", "held"] and str(c["text"]).contains(bl))
		if not said_it:
			var ends: String = ("%s took it with %d left" % [_who(ctx, str(big["att"])), int(big["left"])]) if bool(big["won"]) else ("%s held it with %d" % [_who(ctx, str(big["def"])) if Story.commander(str(big["def"])) else "the locals", int(big["left"])])
			cands.append(_c(int(big["round"]), "battle", 8, "The war's great battle, at %s: %d of %s men against %d. %d fell in all, and %s." % [bl, int(big["a"]), _owns(ctx, str(big["att"])), int(big["d"]), int(big["fell"]), ends]))
	## the war's own shape, for a quiet war that left few moments: its hardest round, a rival's high-water mark
	var busiest := 0
	var busiest_at := 0
	for i in range(1, rounds.size()):
		var a: Dictionary = (rounds[i - 1] as Dictionary).get("own", {})
		var b: Dictionary = (rounds[i] as Dictionary).get("own", {})
		var moved := 0
		for land in b.keys():
			if str(a.get(land, "")) != "" and str(b[land]) != "" and str(a[land]) != str(b[land]):
				moved += 1
		if moved > busiest:
			busiest = moved
			busiest_at = int(rounds[i]["round"])
	if busiest >= 3:
		cands.append(_c(busiest_at, "busiest", 3, "The hardest round of the war: %s lands changed hands." % _num(busiest)))
	var peak_pid := ""
	var peak := 0
	var peak_at := 0
	for seat in session.seats:
		var pid: String = str(seat["id"])
		if pid == winner:
			continue
		for i in range(1, maxi(1, hist.size() - 1)):
			var n3: int = int(((hist[i] as Dictionary).get("terr", {}) as Dictionary).get(pid, 0))
			if n3 > peak:
				peak = n3
				peak_pid = pid
				peak_at = int(hist[i]["round"])
	if peak_pid != "" and not hist.is_empty():
		var end_n: int = int(((hist[-1] as Dictionary).get("terr", {}) as Dictionary).get(peak_pid, 0))
		if peak >= 5 and end_n * 10 <= peak * 6:
			cands.append(_c(peak_at, "peak", 4, "%s stood highest here, with %s lands. It did not last." % [_who(ctx, peak_pid, true), _num(peak)]))
	var best_set: Dictionary = {}
	for cl in session.cash_log:
		if int(cl.get("value", 0)) >= 6 and int(cl.get("value", 0)) > int(best_set.get("value", 0)):
			best_set = cl
	if not best_set.is_empty():
		cands.append(_c(int(best_set.get("round", 1)), "set", 3, "%s turned in a set of cards for %s men." % [_who(ctx, str(best_set.get("pid", "")), true), _num(int(best_set["value"]))]))
	## v2.11 (a war of ten rounds whose story quit at the fourth: "after an hour's war, that is the page I wanted to be right"):
	## a moment of the player's own is worth a little more, and the choosing goes by the war's thirds (_choose)
	for c0 in cands:
		if Career.humans_of(session).size() == 1 and RegEx.create_from_string("(?i)\\byou").search(str(c0["text"])) != null:
			c0["w"] = int(c0["w"]) + 1
	return _choose(cands, _opening(ctx), _c(last_round, "end", 99, _ending(ctx, last_round)), last_round)


static func _choose(cands: Array, opening: Dictionary, ending: Dictionary, rounds: int = 6) -> Array:
	## the heaviest moments, no more than the chronicle holds, and no kind told to death. v2.11: each one chosen makes the
	## others of its third of the war weigh a little less, so a long war is told to its end
	for i in cands.size():
		cands[i]["i"] = i
	var by_weight: Array = cands.duplicate()
	by_weight.sort_custom(func(a, b): return int(a["w"]) > int(b["w"]) if int(a["w"]) != int(b["w"]) else int(a["i"]) < int(b["i"]))
	var most_of := {"walkin": 2, "region": 2, "upset": 2, "lead": 2, "sweep": 2, "held": 1, "busiest": 1, "peak": 1, "set": 1, "claim": 2, "claim_broken": 2, "fortune": 1, "fell_back": 1}
	if rounds >= 8:
		most_of["region"] = 3
		most_of["upset"] = 3
	var kinds := {}
	var per_round := {}
	var thirds := {}
	var kept: Array = []
	var third := func(c: Dictionary) -> int: return clampi(int(3.0 * float(int(c["round"]) - 1) / float(maxi(1, rounds))), 0, 2)
	while kept.size() < (MOST if rounds >= 8 else MOST_SHORT) - 2:
		var best: Dictionary = {}
		var best_w := -INF
		for c in by_weight:
			var k: String = str(c["kind"])
			if kept.has(c) or int(kinds.get(k, 0)) >= int(most_of.get(k, 9)) or int(per_round.get(int(c["round"]), 0)) >= (3 if cands.any(func(x): return str(x["kind"]) == "claim" and int(x["round"]) == int(c["round"])) else (4 if k in ["capital", "out"] else 2)): ## (v2.11: a claim and a commander out left no room for the crown that made the claim; and in a war that took two capitals and put a commander out in its last round, the greater capital went untold)
				continue
			## the small things are told only to fill a short chronicle
			if int(c["w"]) < 5 and kept.size() >= LEAST - 2 and (rounds < 8 or int(thirds.get(third.call(c), 0)) > 0):
				continue
			var ew: float = float(int(c["w"])) - (1.5 * float(int(thirds.get(third.call(c), 0))) if rounds >= 6 else 0.0)
			if ew > best_w:
				best_w = ew
				best = c
		if best.is_empty():
			break
		kinds[str(best["kind"])] = int(kinds.get(str(best["kind"]), 0)) + 1
		per_round[int(best["round"])] = int(per_round.get(int(best["round"]), 0)) + 1
		thirds[third.call(best)] = int(thirds.get(third.call(best), 0)) + 1
		kept.append(best)
	## v2.9.2: a short war still gets its six lines. Since round 8's F3 (a "walk-in" where men stood is told as taken,
	## in the line of the land taken) a short war on the Knife had three moments and two in a round were turned away:
	## a chronicle short of LEAST takes them, the kinds' limits kept
	for c in by_weight:
		if kept.size() >= LEAST - 2:
			break
		var k: String = str(c["kind"])
		if kept.has(c) or int(kinds.get(k, 0)) >= int(most_of.get(k, 9)):
			continue
		kinds[k] = int(kinds.get(k, 0)) + 1
		kept.append(c)
	kept.sort_custom(func(a, b): return int(a["round"]) < int(b["round"]) if int(a["round"]) != int(b["round"]) else int(a["i"]) < int(b["i"]))
	var out: Array = [opening]
	out.append_array(kept)
	out.append(ending)
	for c in out:
		c.erase("i")
		c.erase("w")
	return out


static func fell_back(session: Node, evs: Array) -> Dictionary:
	## {by, from, land, sent, against, home}: the biggest assault by a player at the table this round that was beaten off and
	## fell back with men ({} when none)
	var best := {}
	for e in evs:
		if typeof(e) != TYPE_DICTIONARY or str(e.get("kind", "")) != Types.EVENT_INVASION or not bool(e.get("fellBack", false)):
			continue
		var by: String = str(e.get("attackerId", ""))
		if not session.is_human(by) or int(e.get("attackerLeft", 0)) <= 0:
			continue
		if best.is_empty() or int(e.get("attackerSize", 0)) > int(best["sent"]):
			best = {"by": by, "from": str(e.get("defenderId", "")), "land": str(e.get("to", "")), "sent": int(e.get("attackerSize", 0)),
				"against": int(e.get("defenderSize", 0)), "home": int(e.get("attackerLeft", 0))}
	return best


static func fortune_paid(evs: Array) -> Dictionary:
	## {by, land}: the first assault in a round where a commander spent Fortune's favour (an exchange thrown again) and
	## then won it, attacking or holding ({} when none). A melee's fronts are left to their own lines
	for e in evs:
		if typeof(e) != TYPE_DICTIONARY or str(e.get("kind", "")) != Types.EVENT_INVASION or bool(e.get("fellBack", false)):
			continue
		var won_by: String = str(e.get("attackerId", "")) if bool(e.get("attackerWon", false)) else str(e.get("defenderId", ""))
		for key in ["calls", "defCalls"]:
			if typeof(e.get(key, [])) != TYPE_ARRAY:
				continue
			for c in e.get(key, []):
				if typeof(c) == TYPE_DICTIONARY and str(c.get("call", "")) == "F" and str(c.get("by", "")) == won_by and won_by != "":
					return {"by": won_by, "land": str(e.get("to", ""))}
	return {}


static func _c(round_n: int, kind: String, w: int, text: String) -> Dictionary:
	return {"round": round_n, "kind": kind, "w": w, "text": text}


static func _opening(ctx: Dictionary) -> Dictionary:
	## (everyone by their full name, the once)
	ctx = {"s": ctx["s"], "seed": ctx["seed"], "full": true}
	var s: Node = ctx["s"]
	var map_name: String = _the(str(s.map.display_name))
	var humans: Array = Career.humans_of(s)
	var names: Array = []
	if humans.size() == 1:
		for seat in s.seats:
			if str(seat["id"]) != str(humans[0]):
				names.append(_who(ctx, str(seat["id"])))
		return _c(0, "open", 99, "%s sat down to %s against %s." % [_who(ctx, str(humans[0]), true), map_name, _list(names)])
	for seat in s.seats:
		names.append(_who(ctx, str(seat["id"])))
	return _c(0, "open", 99, "%s commanders sat down to %s: %s." % [_num(names.size()).capitalize(), map_name, _list(names)])


static func _ending(ctx: Dictionary, last_round: int) -> String:
	var s: Node = ctx["s"]
	var w: String = str(s.winner)
	if w == "":
		return "The war ended with nobody its master."
	var o: Dictionary = Career.how_won(s)
	var how: String = str(o["how"])
	var d: Dictionary = o.get("detail", {})
	var whose: String = _theirs(ctx, w)
	match how:
		"conquest":
			return "Nobody else was left standing. The war was %s." % whose
		"domination":
			return "Four-fifths of the world lay under one flag, and the rest laid down their arms. The war was %s." % whose
		"capitals":
			if bool(d.get("count", false)):
				return "The last round ended with the most crowns in %s hands. The war was %s." % [_owns(ctx, w), whose]
			if int(d.get("since", last_round)) < int(d.get("round", last_round)):
				return "The claim stood a full round, and nobody could break it. The war was %s." % whose
			return "The crowns were %s, and the war with them." % whose
		"orders":
			if int(d.get("since", last_round)) < int(d.get("round", last_round)):
				return "%s sealed orders stood a full round, and nobody could break them. The war was %s." % [_owns(ctx, w, true), whose]
			return "%s sealed orders were carried out to the letter. The war was %s." % [_owns(ctx, w, true), whose]
	var scores: Array = []
	for r in s.standings():
		scores.append(str(int(r["score"])))
	return "%sAfter %s rounds the count stood %s. The war was %s." % [orders_undone(ctx), _num(last_round), " to ".join(scores), whose]


static func order_reach(ctx: Dictionary, pid: String) -> Array:
	## [what a commander's sealed order asked, done, of] as the war ended, [] when the war had none
	var s: Node = ctx["s"]
	var o: Dictionary = s.orders_of(pid) if s.has_method("orders_of") else {}
	if o.is_empty() or int(o.get("of", 0)) <= 0:
		return []
	var raw: Dictionary = Victory.order_of(s.world, pid)
	var more: int = int(raw.get("any", 0)) if str(raw.get("kind", "")) == "regions" and int(o["done"]) < int(o["of"]) else 0
	if more > 0:
		## v2.11 (round ten: "You wanted all of Eastshore and all of Crownlands and one region more", of an order that named
		## Eastshore alone): a region he held whole by his own choosing isn't one the order named
		raw = raw.duplicate()
		raw["any"] = 0
	var asked: Array = order_phrase(s, pid, raw)
	return [str(asked[0]) + (" and %s region%s more" % [_num(more), "" if more == 1 else "s"] if more > 0 else ""), int(o["done"]), int(o["of"])]


static func orders_undone(ctx: Dictionary) -> String:
	## v2.11 (a Secret-orders player: "the war ends with a story that forgets the secret orders. Tell who was chasing what and
	## how close they came"): a war of orders nobody carried out: who came nearest, and what the player was after ("" in any other)
	var s: Node = ctx["s"]
	if str(s.map.victory) != "orders":
		return ""
	var best := ""
	var most := -1.0
	for seat in s.seats:
		var r: Array = order_reach(ctx, str(seat["id"]))
		if not r.is_empty() and float(r[1]) / float(r[2]) > most:
			most = float(r[1]) / float(r[2])
			best = str(seat["id"])
	if best == "" or most >= 1.0:
		return ""
	var b: Array = order_reach(ctx, best)
	var out: String = "Nobody carried a sealed order out. "
	if most > 0.0:
		out += "%s came nearest, after %s: %s of %s. " % [_who(ctx, best, true), b[0], _num(int(b[1])), _num(int(b[2]))]
	for h in Career.humans_of(s):
		var mine: Array = order_reach(ctx, str(h))
		if str(h) != best and not mine.is_empty():
			out += "%s wanted %s, and had %s of %s. " % [_who(ctx, str(h), true), mine[0], _num(int(mine[1])), _num(int(mine[2]))]
	return out


static func round_said(session: Node, rec: Dictionary) -> String:
	## v2.11 ("Playback has no words for round 5"): a round the chronicle had no line for, in a sentence: who took what
	var ctx := {"s": session, "seed": int(session.match_seed)}
	var by := {}
	for f in rec.get("story", []):
		if str(f.get("kind", "")) in ["took", "walkin"] and Story.commander(str(f.get("by", ""))):
			var k: String = str(f["by"])
			if not by.has(k):
				by[k] = []
			by[k].append(_land(ctx, str(f.get("land", ""))))
	if by.is_empty():
		return "Not a land changed hands."
	var bits: Array = []
	for k in by.keys():
		var n: Array = by[k]
		bits.append("%s took %s" % [_who(ctx, str(k), bits.is_empty()), _list(n) if n.size() <= 3 else "%s lands" % _num(n.size())])
	return _list(bits) + "."


static func _upset(ctx: Dictionary, f: Dictionary) -> String:
	var by: String = str(f.get("by", ""))
	var from: String = str(f.get("from", ""))
	var land: String = _land(ctx, str(f.get("land", "")))
	if str(f.get("kind", "")) == "held":
		## v2.11 ("Oren threw five men at Moor against the odds, and took it": he had held it, against Quill's five): `by` is
		## the defender here, and n the men who came for him
		return "%s held %s against %s %s, when the odds were all the other way." % [_who(ctx, by, true), land, _owns(ctx, from), _num(int(f.get("n", 0)))] if int(f.get("n", 0)) > 0 and (not f.has("a") or not f.has("d")) \
			else ("%s held %s against the odds." % [_who(ctx, by, true), land] if not f.has("a") or not f.has("d") else "%s of %s men came for %s. %s of %s sent them back." % [_num(int(f["a"])).capitalize(), _owns(ctx, from), land, _num(int(f["d"])).capitalize(), _theirs(ctx, by)])
	if not f.has("a") or not f.has("d"):
		var men: int = int(f.get("n", 0))
		if men > 0:
			return "%s threw %s men at %s against the odds, and took it." % [_who(ctx, by, true), _num(men), land]
		return "%s won at %s against the odds." % [_who(ctx, by, true), land]
	var a: int = int(f["a"])
	var d: int = int(f["d"])
	if str(f.get("side", "a")) == "a":
		return "At %s, %s of %s men beat %s of %s. Nobody at the table would have taken those odds." % [land, _num(a), _owns(ctx, by), _num(d), _theirs(ctx, from)]
	return "%s of %s men came for %s. %s of %s sent them back." % [_num(a).capitalize(), _owns(ctx, from), land, _num(d).capitalize(), _theirs(ctx, by)]


# ---------------------------------------------------------------- the claim (v2.7: a Capital war, Secret orders)

static func how_said(session: Node) -> String:
	## How the war was won, in one sentence that names the winner: the line under the ending's headline. From the
	## session's own account (outcome(), docs/v27/rules.md) for all five ways a war ends; a Capital war's and a
	## Secret orders war's are won by a claim held through a round, and the sentence says so
	var ctx := {"s": session, "seed": int(session.match_seed)}
	var w: String = str(session.winner)
	var o: Dictionary = Career.how_won(session)
	var d: Dictionary = o.get("detail", {})
	var rn: int = int(d.get("round", (int(session.world.round) - 1) if session.world != null else 0))
	if w == "":
		return "The war ended after %s, with nobody its master." % Style.plural(maxi(0, rn), "round")
	var who: String = _who(ctx, w, true)
	match str(o.get("how", "")):
		"conquest":
			return "%s %s the last commander standing, in round %d." % [who, _was(ctx, w), rn]
		"domination":
			var lands: int = int(d.get("lands", 0))
			var need: int = int(d.get("need", 0))
			if lands > 0 and need > 0:
				return "%s held %d of the world's %d lands as round %d ended, where %d would do." % [who, lands, (session.map.territory_ids() as PackedStringArray).size(), rn, need]
			return "%s held most of the world as round %d ended." % [who, rn]
		"capitals":
			return _crowns_said(ctx, w, d, rn)
		"orders":
			var raw: Dictionary = Victory.order_of(session.world, w) if session.world != null else {}
			var ph: Array = order_phrase(session, w, raw)
			var since: int = int(d.get("since", rn))
			if str(raw.get("kind", "")) == "regions" and int(raw.get("any", 0)) > 0 and since < rn:
				## v2.11 ("all of Crownlands held from round 3", whose last land fell in round 4): the region of his choosing may
				## not be the one he claimed with, so it isn't named
				var fixed: Array = (raw.get("regions", []) as Array).map(func(r): return _region(ctx, str(r)))
				ph[0] = "all of " + " and all of ".join(PackedStringArray(fixed)) + (" and one region more" if int(raw["any"]) == 1 else " and %s regions more" % _num(int(raw["any"])))
			var when: String = (" from round %d to the end of round %d" % [since, rn]) if since < rn else (" as round %d ended" % rn)
			var line: String = "%s sealed orders, carried out: %s %s%s." % [_owns(ctx, w, true), ph[0], ph[1], when]
			var also: Array = []
			for pid in d.get("also", []):
				also.append(_owns(ctx, str(pid)))
			if not also.is_empty():
				var others: String = _list(also)
				line += " %s orders were done as well; the higher score took the war." % (others.substr(0, 1).to_upper() + others.substr(1))
			return line
	## on points
	var margin: int = int(d.get("margin", 0)) if d.has("margin") else _margin(session, w)
	var lead_in := ""
	if Victory.orders_war(session.map):
		lead_in = "No sealed orders stood at the end. "
	elif Victory.capital_war(session.map):
		lead_in = "Nobody held a crown at the end. "
	if margin <= 0:
		return lead_in + "%s finished level at the top on points after %s, and ahead on the regions held." % [who, Style.plural(rn, "round")]
	return lead_in + "%s led on points after %s, by %s." % [who, Style.plural(rn, "round"), Style.plural(margin, "point")]


static func _margin(session: Node, w: String) -> int:
	var mine := 0
	var best := 0
	for r in session.standings():
		if str(r["id"]) == w:
			mine = int(r["score"])
		else:
			best = maxi(best, int(r["score"]))
	return mine - best


static func _crowns_said(ctx: Dictionary, w: String, d: Dictionary, rn: int) -> String:
	var s: Node = ctx["s"]
	var who: String = _who(ctx, w, true)
	var crowns: Dictionary = d.get("crowns", {}) ## {land: holder}
	var total: int = crowns.size() if not crowns.is_empty() else _crowns_all(s)
	var held: int = int(d.get("held", 0))
	var some: String = _crowns_of(held, total)
	if bool(d.get("count", false)):
		## no claim stood: the last round's count, points breaking a tie
		var counts := {}
		for land in crowns.keys():
			var h: String = str(crowns[land])
			if h != "" and h != w:
				counts[h] = int(counts.get(h, 0)) + 1
		var next := ""
		var next_n := 0
		for pid in counts.keys():
			if int(counts[pid]) > next_n:
				next = str(pid)
				next_n = int(counts[pid])
		if next_n >= held and next != "":
			return "%s and %s held %s %s each as the last round ended, and %s ahead on points." % [who, _who(ctx, next), _num(held), "crown" if held == 1 else "crowns", "you were" if _is_you(ctx, w) else _name(ctx, w) + " was"]
		var level: Array = counts.keys().filter(func(x): return int(counts[x]) == next_n)
		if level.size() > 1:
			return "%s held the most crowns as the last round ended: %s, to %s each for %s." % [who, some, _num(next_n), _list(level.map(func(x): return _who(ctx, str(x))))]
		if next_n > 0:
			return "%s held the most crowns as the last round ended: %s, to %s %s." % [who, some, _owns(ctx, next), _num(next_n)]
		return "%s held %s as the last round ended, and nobody else held one." % [who, some]
	var since: int = int(d.get("since", rn))
	if since < rn:
		## the crowns the claim was made with, from the story (it may have taken one more while it stood)
		var at_claim: int = held
		for h in s.history:
			if int(h.get("round", -1)) == since:
				for f in h.get("story", []):
					if str(f.get("kind", "")) == "claim" and str(f.get("by", "")) == w:
						at_claim = int(f.get("n", held))
		if at_claim > 0 and at_claim != held:
			return "%s claimed the war with %s in round %d, and held %s as round %d ended. The claim stood." % [who, _crowns_of(at_claim, total), since, _crowns_of(held, total), rn]
		return "%s held %s from round %d to the end of round %d. The claim stood." % [who, some, since, rn]
	return "%s held %s as round %d ended." % [who, some, rn]


static func _crowns_of(n: int, total: int) -> String:
	## "three of the four crowns", "both crowns", "all three crowns"
	if total <= 0 or n > total:
		return Style.plural(n, "crown")
	if n == total:
		return "both crowns" if n == 2 else "all %s crowns" % _num(n)
	return "%s of the %s crowns" % [_num(n), _num(total)]


static func _crowns_all(session: Node) -> int:
	## a Capital war's crowns (they never move, and outlive their founders); 0 in any other war
	if not session.has_method("crowns"):
		return 0
	var cr: Dictionary = session.crowns()
	return (cr.get("crowns", []) as Array).size()


static func order_phrase(session: Node, pid: String, o: Dictionary, own: Dictionary = {}) -> Array:
	## [what the order asked, what was done to it]: ["all of the Spine and all of the Crownlands", "held"],
	## ["Vienne, Ysolde's capital", "taken and held"]. `own` ({land: pid}) names the region of his choosing
	## (the board as the war ended, when left empty)
	var ctx := {"s": session, "seed": int(session.match_seed)}
	match str(o.get("kind", "")):
		"lands":
			return ["%s lands" % _num(int(o.get("n", 0))), "held"]
		"regions":
			var named: Array = o.get("regions", [])
			var rs: Array = []
			for r in named:
				rs.append(_region(ctx, str(r)))
			var any: int = int(o.get("any", 0))
			if any > 0:
				for r in _whole_regions(session, own, pid, named).slice(0, any):
					rs.append(_region(ctx, str(r)))
			if rs.is_empty():
				return ["the regions the orders named", "held"]
			return ["all of " + " and all of ".join(PackedStringArray(rs)), "held"]
		"break":
			var rival: String = str(o.get("rival", ""))
			if str(o.get("took", "")) != "":
				return ["%s, %s capital" % [_land(ctx, str(o["took"])), _owns(ctx, rival)], "taken and held"]
			if bool(o.get("broke", false)):
				return ["the last of %s lands" % _owns(ctx, rival), "taken"]
			return ["%s capital" % _owns(ctx, rival), "taken and held"]
		"road":
			return ["the road from %s to %s" % [_land(ctx, str(o.get("from", ""))), _land(ctx, str(o.get("to", "")))], "opened and held"]
		"holds":
			var all: int = (o.get("lands", []) as Array).size()
			var n: int = int(o.get("n", all))
			var ports: bool = str(o.get("what", "")) == "ports"
			if n >= all:
				return ["every port" if ports else "every fortress and pass", "held"]
			return ["%s of the %s %s" % [_num(n), _num(all), "ports" if ports else "fortresses and passes"], "held"]
	return ["what the orders asked", "done"]


static func _whole_regions(session: Node, own: Dictionary, pid: String, named: Array) -> Array:
	## the regions `pid` held every land of (besides those named), the richest first
	var map = session.map
	var out: Array = []
	var ids: Array = (map.region_bonus as Dictionary).keys()
	ids.sort_custom(func(a, b): return int(map.region_bonus[a]) > int(map.region_bonus[b]) if int(map.region_bonus[a]) != int(map.region_bonus[b]) else str(a) < str(b))
	for r in ids:
		if named.has(r) or named.has(str(r)):
			continue
		var whole := true
		for t in MapLib.region_members(map, str(r)):
			var holder: String = str(own.get(t, "")) if not own.is_empty() else (session.world.get_territory(t).owner if session.world != null and session.world.get_territory(t) != null else "")
			if holder != pid:
				whole = false
				break
		if whole:
			out.append(str(r))
	return out


static func _order_at(session: Node, rec: Dictionary, pid: String) -> Dictionary:
	## the order as it stood that round (a Reckoning's changes as it goes), from the replayed world when there is one
	var w: Variant = rec.get("world")
	if w is Types.World and (w as Types.World).players.has(pid):
		return ((w as Types.World).players[pid] as Types.PlayerState).order
	if session.world != null:
		return Victory.order_of(session.world, pid)
	return {}


static func _claim_line(ctx: Dictionary, f: Dictionary, rec: Dictionary, crowns_all: int, also: Array = []) -> String:
	var s: Node = ctx["s"]
	var by: String = str(f.get("by", ""))
	if str(f.get("how", "")) == "orders":
		var ph: Array = order_phrase(s, by, _order_at(s, rec, by), rec.get("own", {}))
		if not also.is_empty():
			var others: Array = []
			for pid in also:
				others.append(_owns(ctx, str(pid)))
			return "%s sealed orders were done and opened for all to read: %s. %s were done the same round. The rest had one round to break them." % [_owns(ctx, by, true), ph[0],
				(_list(others).substr(0, 1).to_upper() + _list(others).substr(1))]
		return "%s sealed orders were done and opened for all to read: %s. The rest had one round to break them." % [_owns(ctx, by, true), ph[0]]
	var n: int = int(f.get("n", 0))
	var total: int = maxi(crowns_all, n)
	return "%s held %s: a claim to the war. The rest had one round to take a crown back." % [_who(ctx, by, true), _crowns_of(n, total)]


static func _broken_line(ctx: Dictionary, f: Dictionary, facts: Array) -> String:
	var claimant: String = str(f.get("from", ""))
	var by: String = str(f.get("by", ""))
	var at: String = str(f.get("land", "")) ## (v2.11: game/core/breaker.gd says which)
	for f2 in facts:
		if at == "" and str(f2.get("kind", "")) in ["capital", "took", "walkin"] and str(f2.get("from", "")) == claimant and str(f2.get("by", "")) == by:
			at = str(f2.get("land", ""))
			break
	if str(f.get("how", "")) == "orders":
		if by != "" and at != "":
			return "At %s, %s broke %s sealed orders, and the claim with them." % [_land(ctx, at), _who(ctx, by), _owns(ctx, claimant)]
		if by != "":
			return "%s broke %s sealed orders, and the claim with them." % [_who(ctx, by, true), _owns(ctx, claimant)]
		return "%s sealed orders came undone, and the claim with them." % _owns(ctx, claimant, true)
	if by != "" and at != "":
		return "At %s, %s took a crown back from %s, and the claim to the war was broken." % [_land(ctx, at), _who(ctx, by), _who(ctx, claimant)]
	if by != "":
		return "%s broke %s claim to the war." % [_who(ctx, by, true), _owns(ctx, claimant)]
	return "%s claim to the war fell apart before the round was out." % _owns(ctx, claimant, true)


static func _from_history(session: Node) -> Array:
	## no story kept and no replay to read one from: what the session has today. The lead from the scores,
	## a commander out when the lands run dry, the capitals from their log
	var out: Array = []
	var hist: Array = session.history
	for i in hist.size():
		var facts: Array = []
		var rn: int = int(hist[i]["round"])
		for cl in session.capital_log:
			if int(cl.get("round", -1)) == rn:
				facts.append({"kind": "capital", "by": str(cl.get("by", "")), "from": str(cl.get("pid", "")), "land": str(cl.get("land", ""))})
		if i > 0:
			var was: Dictionary = (hist[i - 1] as Dictionary).get("terr", {})
			var now: Dictionary = (hist[i] as Dictionary).get("terr", {})
			for pid in now.keys():
				if int(now[pid]) == 0 and int(was.get(pid, 0)) > 0:
					facts.append({"kind": "out", "from": str(pid), "by": ""})
			var lead_was: String = _top(hist[i - 1])
			var lead_now: String = _top(hist[i])
			if lead_now != "" and lead_was != "" and lead_now != lead_was:
				facts.append({"kind": "lead", "by": lead_now, "from": lead_was})
		out.append([rn, facts])
	return out


static func _top(snap: Dictionary) -> String:
	var best := -1
	var who := ""
	var score: Dictionary = snap.get("score", {})
	for pid in score.keys():
		if int(score[pid]) > best:
			best = int(score[pid])
			who = str(pid)
		elif int(score[pid]) == best:
			who = ""
	return who


# ---------------------------------------------------------------- names and numbers

static func short_name(session: Node, pid: String) -> String:
	## a commander by the name a chronicler would use after the first mention: "Varek" for Grand Marshal
	## Varek. A person's name is left as they wrote it
	var full: String = str(session.name_of(pid))
	if session.is_human(pid) or not full.contains(" "):
		return full
	return full.get_slice(" ", full.get_slice_count(" ") - 1)


static func _name(ctx: Dictionary, pid: String) -> String:
	if bool(ctx.get("full", false)):
		return str((ctx["s"] as Node).name_of(pid))
	return short_name(ctx["s"], pid)


static func _is_you(ctx: Dictionary, pid: String) -> bool:
	return _name(ctx, pid).strip_edges().to_lower() == "you"


static func _who(ctx: Dictionary, pid: String, cap: bool = false) -> String:
	if pid == Income.NEUTRAL_ID:
		return "The neutral garrison" if cap else "the neutral garrison"
	return Style.who(_name(ctx, pid), cap)


static func _owns(ctx: Dictionary, pid: String, cap: bool = false) -> String:
	if pid == Income.NEUTRAL_ID:
		return "The neutral garrison's" if cap else "the neutral garrison's"
	return Style.owns(_name(ctx, pid), cap)


static func _theirs(ctx: Dictionary, pid: String) -> String:
	## "Varek's", but "yours": a possessive that ends its sentence
	if pid == Income.NEUTRAL_ID:
		return "the neutral garrison's"
	return "yours" if _is_you(ctx, pid) else _name(ctx, pid) + "'s"


static func _was(ctx: Dictionary, pid: String) -> String:
	return "were" if _is_you(ctx, pid) else "was"


static func _land(ctx: Dictionary, land: String) -> String:
	return str((ctx["s"] as Node).hex_name(land))


static func _region(ctx: Dictionary, region: String) -> String:
	return _the(str(((ctx["s"] as Node).map.region_names as Dictionary).get(region, region.capitalize())))


static func _the(name: String) -> String:
	## "The Known World" inside a sentence is "the Known World"
	return "the " + name.substr(4) if name.begins_with("The ") else name


static func _num(n: int) -> String:
	return str(WORDS[n]) if n >= 0 and n < WORDS.size() else str(n)


static func _list(names: Array) -> String:
	if names.size() <= 1:
		return "" if names.is_empty() else str(names[0])
	var head: Array = names.slice(0, names.size() - 1)
	return "%s and %s" % [", ".join(PackedStringArray(head)), str(names[-1])]


static func _pick(ctx: Dictionary, round_n: int, salt: String, options: Array) -> String:
	## one of a line's turns of phrase: the same for a war every time it is told, different between wars
	return str(options[absi(hash("%d|%d|%s" % [int(ctx["seed"]), round_n, salt])) % options.size()])


# ================================================================ the film

var session: Node
var an: Dictionary = {} ## Career.annals(session); read on _ready when left empty
var told: Array = [] ## Chronicle.lines(session); likewise
var at := 0 ## the round on the table: an index into an["rounds"]
var playing := false
var board: Control
var _rounds: Array = []
var _hold := 0.0
var _caption: Label
var _round_label: Label
var _of_label: Label
var _play: Button
var _scrub: Control
var _ledger: Dictionary = {} ## pid -> {"n": Label, "bar": Control}
var _so_far: VBoxContainer ## the chronicle up to the round on the table, under the ledger
var _so_far_scroll: ScrollContainer
var _lands_all := 1
var _crown_war := false


static func can_show(an_in: Dictionary) -> bool:
	## a war with its rounds kept, one way or the other, and something to play back
	var rounds: Array = an_in.get("rounds", [])
	if rounds.size() < 2:
		return false
	for rec in rounds:
		if (rec.get("own", {}) as Dictionary).is_empty():
			return false
	return true


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if an.is_empty():
		an = Career.annals(session)
	if told.is_empty():
		told = lines(session, an)
	_rounds = an.get("rounds", [])
	_lands_all = maxi(1, (session.map.territory_ids() as PackedStringArray).size())
	_crown_war = _crowns_all(session) > 0
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.03, 0.05, 1.0)
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(bg)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 22)
	add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	m.add_child(v)
	## the head: whose war, which round, the way out
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 16)
	v.add_child(head)
	var titles := VBoxContainer.new()
	titles.add_theme_constant_override("separation", -4)
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.add_child(Style.label("THE CAMPAIGN", 15, Style.GOLD, "bold"))
	titles.add_child(Style.label(str(session.map.display_name), 30, Style.CREAM, "display"))
	head.add_child(titles)
	var rbox := HBoxContainer.new()
	rbox.add_theme_constant_override("separation", 10)
	rbox.alignment = BoxContainer.ALIGNMENT_CENTER
	rbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_round_label = Style.label("", 38, Style.CREAM, "display")
	_of_label = Style.label("", 20, Style.MUTED, "italic")
	_of_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER ## (v2.11: at its foot it hung under the round's own line)
	rbox.add_child(_round_label)
	rbox.add_child(_of_label)
	head.add_child(rbox)
	var close_box := HBoxContainer.new()
	close_box.alignment = BoxContainer.ALIGNMENT_END
	close_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	close_box.add_child(Style.button("Back to the ending", func(): close(), 240, 20))
	head.add_child(close_box)
	## the table: the board, and who holds how much of it
	var mid := HBoxContainer.new()
	mid.add_theme_constant_override("separation", 14)
	mid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(mid)
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", Style.flat(Color(0.03, 0.045, 0.075), Color(Style.GOLD, 0.5), 1, 6, 4))
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.clip_contents = true
	mid.add_child(frame)
	board = load("res://game/board/map_board.gd").new()
	board.interactive = false
	board.show_ceiling = false
	frame.add_child(board)
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.load_map(session.map)
	mid.add_child(_build_ledger())
	## the line for this round
	var cap_panel := PanelContainer.new()
	cap_panel.add_theme_stylebox_override("panel", Style.flat(Color(0.05, 0.07, 0.11, 0.95), Color(Style.GOLD, 0.35), 1, 6, 16))
	cap_panel.custom_minimum_size = Vector2(0, 84)
	v.add_child(cap_panel)
	_caption = Style.label("", 22, Style.PARCH, "italic")
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cap_panel.add_child(_caption)
	## the hand on the reel
	var ctl := HBoxContainer.new()
	ctl.add_theme_constant_override("separation", 10)
	v.add_child(ctl)
	_play = Style.chip("▶  Play", func(): toggle(), Style.GOLD, 18)
	_play.custom_minimum_size = Vector2(124, 46)
	ctl.add_child(_play)
	var back := Style.chip("◀", func(): step(-1), Style.CREAM, 20)
	back.custom_minimum_size = Vector2(52, 46)
	back.tooltip_text = "The round before (←)"
	ctl.add_child(back)
	_scrub = _Scrub.new()
	_scrub.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scrub.custom_minimum_size = Vector2(200, 46)
	_scrub.rounds = _rounds
	_scrub.marks = _marks()
	_scrub.picked.connect(func(i: int):
		playing = false
		show_round(i)
		_sync_play()) ## (v2.11: after a jump the button still said Pause over a reel that had stopped)
	ctl.add_child(_scrub)
	var fwd := Style.chip("▶", func(): step(1), Style.CREAM, 20)
	fwd.custom_minimum_size = Vector2(52, 46)
	fwd.tooltip_text = "The round after (→)"
	ctl.add_child(fwd)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.35)
	show_round(0, true)
	play()


func _build_ledger() -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Style.flat(Color(0.05, 0.07, 0.11, 0.95), Color(Style.GOLD, 0.35), 1, 6, 14))
	panel.custom_minimum_size = Vector2(250, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)
	v.add_child(Style.label("Lands held", 20, Style.GOLD, "display")) ## (v2.11: "The table", over numbers that were not the score)
	for seat in session.seats:
		var pid: String = str(seat["id"])
		var col: Color = Style.seat_color(pid)
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 2)
		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 8)
		## (by the name the chronicle uses, Hask for Commodore Hask: a crown count and a claim stand beside it)
		var nm := Style.label(short_name(session, pid), 18, col.lightened(0.4), "bold")
		nm.tooltip_text = str(seat["name"])
		nm.mouse_filter = Control.MOUSE_FILTER_PASS
		nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nm.clip_text = true
		nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		top.add_child(nm)
		## v2.7: a Capital war's crowns in hand, and a claim while it stands (a Secret orders war's too)
		var tag := Style.label("", 15, Style.GOLD, "bold")
		tag.name = "Tag"
		top.add_child(tag)
		var n := Style.label("", 18, Style.CREAM, "display")
		top.add_child(n)
		row.add_child(top)
		var bar := _Bar.new()
		bar.color = col
		bar.custom_minimum_size = Vector2(0, 8)
		row.add_child(bar)
		v.add_child(row)
		_ledger[pid] = {"n": n, "bar": bar, "name": nm, "tag": tag}
	## the war so far: the chronicle's lines up to this round, the newest bright
	var rule := ColorRect.new()
	rule.color = Color(Style.GOLD, 0.25)
	rule.custom_minimum_size = Vector2(0, 1)
	v.add_child(rule)
	v.add_child(Style.label("So far", 17, Style.GOLD, "display"))
	_so_far_scroll = ScrollContainer.new()
	_so_far_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_so_far_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_so_far_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	v.add_child(_so_far_scroll)
	_so_far = VBoxContainer.new()
	_so_far.name = "SoFar"
	_so_far.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_so_far.add_theme_constant_override("separation", 6)
	_so_far_scroll.add_child(_so_far)
	return panel


func _marks() -> Dictionary:
	## where the reel is marked: a round with a line of the chronicle, a capital's fall
	## (v2.7: a seal where a claim to the war was made or broken, which outranks the rest)
	var marks := {}
	var rank := {"line": 0, "crown": 1, "claim": 2}
	for i in _rounds.size():
		var rn: int = int(_rounds[i]["round"])
		for l in told:
			if int(l["round"]) == rn and (rn > 0 or i == 0):
				var k: String = str(l["kind"])
				var m: String = "claim" if k in ["claim", "claim_broken"] else ("crown" if k == "capital" else "line")
				if int(rank[m]) >= int(rank.get(str(marks.get(i, "line")), 0)):
					marks[i] = m
		## v2.11 (a points war's player: Hask's last capital fell in round 6, and the reel had no crown there): a crown for
		## every capital that fell, whether or not the chronicle had room to tell it
		if str(marks.get(i, "")) != "claim":
			for f in (_rounds[i] as Dictionary).get("story", []):
				if str(f.get("kind", "")) == "capital":
					marks[i] = "crown"
	return marks


func claims_at(i: int) -> Dictionary:
	## {pid: true} for every claim to the war standing as round i of the reel ended (made, not yet broken)
	var standing := {}
	for j in range(0, mini(i, _rounds.size() - 1) + 1):
		for f in (_rounds[j] as Dictionary).get("story", []):
			match str(f.get("kind", "")):
				"claim":
					standing[str(f.get("by", ""))] = true
				"claim_broken":
					standing.erase(str(f.get("from", "")))
	return standing


func crowns_at(i: int) -> Dictionary:
	## {pid: crowns held} as round i of the reel ended, in a Capital war ({} in any other)
	var out := {}
	if not session.has_method("crowns"):
		return out
	var own: Dictionary = (_rounds[i] as Dictionary).get("own", {})
	for c in (session.crowns() as Dictionary).get("crowns", []):
		var h: String = str(own.get(str(c["land"]), ""))
		if h != "":
			out[h] = int(out.get(h, 0)) + 1
	return out


func show_round(i: int, first: bool = false) -> void:
	if _rounds.is_empty():
		return
	var was: int = at
	at = clampi(i, 0, _rounds.size() - 1)
	var rec: Dictionary = _rounds[at]
	var w: Variant = rec.get("world")
	if w == null:
		## the lands' colours alone (no replay to read the armies from): the board drawn bare
		board.plain = true
		w = _bare_world(rec.get("own", {}))
	if at != was + 1:
		## a jump along the reel (back, or past a round): the board is drawn as the round stood, with none of the
		## moments a round played forward gives it (a land's colour spreading, a region's "+3 A ROUND"), which
		## piled up over one another when the reel was dragged
		for k in ["_owner_seen", "_count_seen", "_region_seen", "_ink", "_count_fx", "_region_fx"]:
			var d: Variant = board.get(k)
			if typeof(d) == TYPE_DICTIONARY:
				(d as Dictionary).clear()
		var fx: Variant = board.get("fx")
		if typeof(fx) == TYPE_ARRAY:
			(fx as Array).clear()
	board.world = w
	board.refresh()
	var rn: int = int(rec["round"])
	var total: int = int(_rounds[-1]["round"])
	_round_label.text = "DEPLOYMENT" if at == 0 else "ROUND %d" % rn
	_of_label.text = "" if at == 0 else "of %d" % total
	var own: Dictionary = rec.get("own", {})
	var counts := {}
	for land in own.keys():
		counts[str(own[land])] = int(counts.get(str(own[land]), 0)) + 1
	var crowns: Dictionary = crowns_at(at) if _crown_war else {}
	var claims: Dictionary = claims_at(at)
	for pid in _ledger.keys():
		var n: int = int(counts.get(pid, 0))
		var tag: Array = []
		if int(crowns.get(pid, 0)) > 0:
			tag.append("♛ %d" % int(crowns[pid]))
		if claims.has(pid):
			tag.append("CLAIM")
		(_ledger[pid]["tag"] as Label).text = "  ".join(PackedStringArray(tag))
		(_ledger[pid]["tag"] as Label).tooltip_text = "The claim to the war stands: held through the next round, it wins." if claims.has(pid) else ""
		(_ledger[pid]["n"] as Label).text = str(n) if n > 0 else "out"
		(_ledger[pid]["n"] as Label).add_theme_color_override("font_color", Style.CREAM if n > 0 else Style.MUTED)
		(_ledger[pid]["name"] as Label).modulate.a = 1.0 if n > 0 else 0.5
		(_ledger[pid]["bar"] as _Bar).aim = float(n) / float(_lands_all)
	var said: Array = []
	var fell := false
	var claimed := false
	for l in told:
		if int(l["round"]) == rn and (rn > 0 or at == 0):
			said.append(str(l["text"]))
			fell = fell or str(l["kind"]) == "capital"
			claimed = claimed or str(l["kind"]) in ["claim", "claim_broken"]
	if said.is_empty() and rn > 0:
		said.append(round_said(session, rec))
	_caption.text = "  ".join(PackedStringArray(said))
	_tell_so_far(rn)
	_caption.modulate.a = 0.0
	create_tween().tween_property(_caption, "modulate:a", 1.0, 0.45)
	_hold = 1.3 if said.is_empty() else clampf(1.0 + 0.04 * float(_caption.text.length()), 2.2, 6.0)
	_scrub.at = at
	_scrub.queue_redraw()
	if not first and at != was:
		## a fallen capital burns a moment, as it did in the war
		if at > was:
			for f in rec.get("story", []):
				if str(f.get("kind", "")) == "capital" and board.has_method("fire_at"):
					board.fire_at(str(f.get("land", "")), 2.5)
		## (a claim made or broken: the drum's boom, the war's turn)
		if claimed and at > was:
			_sfx("drum_boom", -8.0)
		else:
			_sfx("capital_fall" if fell and at > was else "drum_tap", -12.0 if fell else -9.0)


func _tell_so_far(rn: int) -> void:
	## the lines told up to this round, from the top, the newest at the foot; once they fill the panel the oldest
	## scroll off the top
	if _so_far == null:
		return
	for c in _so_far.get_children():
		_so_far.remove_child(c)
		c.queue_free()
	for l in told:
		var lr: int = int(l["round"])
		if lr > rn or str(l["kind"]) == "open" or (str(l["kind"]) == "end" and at < _rounds.size() - 1):
			continue
		var now: bool = lr == rn
		var line := Style.label(("R%d  " % lr if lr > 0 else "") + str(l["text"]), 14, Style.CREAM if now else Color(Style.PARCH, 0.55), "bold" if now else "body")
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.custom_minimum_size = Vector2(200, 0)
		_so_far.add_child(line)
	if is_inside_tree():
		get_tree().process_frame.connect(func():
			if is_instance_valid(_so_far_scroll):
				_so_far_scroll.scroll_vertical = int(_so_far_scroll.get_v_scroll_bar().max_value), CONNECT_ONE_SHOT)


func _bare_world(own: Dictionary) -> Types.World:
	var w: Types.World = Types.World.empty_from_map(session.map)
	for land in own.keys():
		var ts: Types.TerritoryState = w.get_territory(str(land))
		if ts != null and str(own[land]) != "":
			ts.owner = str(own[land])
			ts.armies = 1
	return w


func step(d: int) -> void:
	playing = false
	_sync_play()
	show_round(at + d)


func play() -> void:
	if at >= _rounds.size() - 1:
		show_round(0, true)
	playing = true
	_sync_play()


func pause() -> void:
	playing = false
	_sync_play()


func toggle() -> void:
	if playing:
		playing = false
		_sync_play()
	else:
		play()


func close() -> void:
	playing = false
	closed.emit()
	queue_free()


func _sync_play() -> void:
	_play.text = "❚❚  Pause" if playing else ("▶  Play" if at < _rounds.size() - 1 else "↺  Again")


var _tick := 0 ## the clock at the last frame (0: the reel is stopped)


func _process(_delta: float) -> void:
	if not playing:
		_tick = 0
		return
	## v2.11: by the clock, not the frames: the game's time steps an eighth of a second a frame at most, and on a box that
	## draws a frame a second a round stood for most of a minute (three players thought the reel had stopped)
	var now: int = Time.get_ticks_msec()
	if _tick > 0:
		_hold -= float(now - _tick) / 1000.0
	_tick = now
	if _hold > 0.0:
		return
	if at >= _rounds.size() - 1:
		playing = false
		_sync_play()
		return
	show_round(at + 1)
	if at >= _rounds.size() - 1:
		playing = false
		_sync_play()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if Style.is_fullscreen_key(event):
		return
	match event.keycode:
		KEY_ESCAPE:
			close()
		KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
			toggle()
		KEY_LEFT:
			step(-1)
		KEY_RIGHT:
			step(1)
		KEY_HOME:
			step(-at)
		KEY_END:
			step(_rounds.size())
		_:
			return
	get_viewport().set_input_as_handled()


func _sfx(name: String, db: float) -> void:
	## (the Audio autoload by its node, so a test may load this file without one)
	var a: Node = get_tree().root.get_node_or_null("Audio") if is_inside_tree() else null
	if a != null:
		a.sfx(name, db)


class _Bar extends Control:
	## a commander's share of the world, sliding to where it stands this round
	var color := Color.WHITE
	var aim := 0.0
	var _now := 0.0

	func _process(delta: float) -> void:
		if not is_equal_approx(_now, aim):
			_now = move_toward(_now, aim, delta * 0.9)
			queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, 0.07), true)
		draw_rect(Rect2(Vector2.ZERO, Vector2(size.x * clampf(_now, 0.0, 1.0), size.y)), color.lightened(0.15), true)


class _Scrub extends Control:
	## the reel: a notch a round, a diamond where the chronicle has a line, a crown where a capital fell.
	## Click or drag anywhere on it
	const Style := preload("res://game/core/style.gd")
	signal picked(i: int)
	var rounds: Array = []
	var marks := {}
	var at := 0
	var _drag := false

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	func _x(i: int) -> float:
		var pad := 18.0
		return pad + (size.x - pad * 2.0) * float(i) / float(maxi(1, rounds.size() - 1))

	func _index_at(x: float) -> int:
		var pad := 18.0
		return clampi(int(round((x - pad) / maxf(1.0, size.x - pad * 2.0) * float(maxi(1, rounds.size() - 1)))), 0, maxi(0, rounds.size() - 1))

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			_drag = event.pressed
			if event.pressed:
				picked.emit(_index_at(event.position.x))
			accept_event()
		elif event is InputEventMouseMotion and _drag:
			var i: int = _index_at(event.position.x)
			if i != at:
				picked.emit(i)
			accept_event()

	func _draw() -> void:
		var y: float = size.y * 0.5
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.07, 0.11, 0.9), true)
		draw_rect(Rect2(Vector2.ZERO, size), Color(Style.GOLD, 0.35), false, 1.0)
		if rounds.size() < 2:
			return
		draw_line(Vector2(_x(0), y), Vector2(_x(rounds.size() - 1), y), Color(1, 1, 1, 0.18), 2.0)
		draw_line(Vector2(_x(0), y), Vector2(_x(at), y), Style.GOLD, 3.0)
		var f := Style.font("bold")
		for i in rounds.size():
			var x: float = _x(i)
			var seen: bool = i <= at
			var col: Color = Style.GOLD if seen else Color(1, 1, 1, 0.4)
			if marks.has(i):
				var r := 6.0
				draw_colored_polygon(PackedVector2Array([Vector2(x, y - r), Vector2(x + r, y), Vector2(x, y + r), Vector2(x - r, y)]), col)
				if str(marks[i]) == "claim":
					## a seal: the claim to the war, made or broken
					var sc := Vector2(x, y - 14.0)
					draw_circle(sc, 6.0, Color(0.62, 0.12, 0.1) if seen else Color(1, 1, 1, 0.35))
					draw_arc(sc, 6.0, 0, TAU, 16, col, 1.5, true)
				elif str(marks[i]) == "crown":
					var c := Vector2(x, y - 13.0)
					draw_colored_polygon(PackedVector2Array([c + Vector2(-6, 3), c + Vector2(-6, -3), c + Vector2(-3, 0), c + Vector2(0, -5), c + Vector2(3, 0), c + Vector2(6, -3), c + Vector2(6, 3)]), col)
			else:
				draw_line(Vector2(x, y - 5), Vector2(x, y + 5), col, 2.0)
			if rounds.size() <= 16 or i % 5 == 0 or i == rounds.size() - 1:
				var txt: String = "0" if i == 0 else str(int(rounds[i]["round"]))
				draw_string(f, Vector2(x - 4.0 * txt.length(), size.y - 3), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(Style.MUTED, 0.9 if seen else 0.6))
		var hx: float = _x(at)
		draw_circle(Vector2(hx, y), 9.0, Color(0.05, 0.03, 0.02))
		draw_circle(Vector2(hx, y), 7.0, Style.CREAM)
