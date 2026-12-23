## v2.10 the Gazette: the war that just ended, as the front page a paper would have run on it.
##
## The ending already has the chronicle (the war in six to ten lines, in the order it happened). The
## Gazette is the other telling: what a table argues about afterwards. Its headline; the round the war
## turned on and what was done in it; the war's bitterest quarrel, from the same facts the rivals' grudges
## are kept from (engine/story.gd); who the dice loved and who they robbed, from Fortune's ledger
## (session.luck_of); the butcher's bill; the fight nobody would have bet on; and the notices (who was put
## out, who left a door open).
##
## Words only, and only from what the war keeps: `edition(session)` reads the annals (game/core/career.gd),
## the scores round by round (session.history) and the tallies (session.stats). No Node, no RNG, nothing
## written: a war told twice is told the same. The page that prints it is game/ui/war_gazette_page.gd.
##
## A paper is written in the third person, but the default human seat is called You, and "You takes the
## Known World" is not a headline: Style.says and Chronicle's helpers keep the grammar, as the chronicle does.
extends RefCounted

const Style := preload("res://game/core/style.gd")
const Career := preload("res://game/core/career.gd")
const Chronicle := preload("res://game/ui/chronicle.gd")
const Story := preload("res://engine/story.gd")
const Income := preload("res://engine/income.gd")
const Types := preload("res://engine/types.gd")

const LUCK_SAID := 0.75 ## battles' worth of swing below which the dice are not news (the ending's "kind"/"cruel")
const ORDINALS := ["", "first", "second", "third", "fourth", "fifth", "sixth", "seventh", "eighth", "ninth", "tenth", "eleventh", "twelfth"]


static func edition(session: Node, an: Dictionary = {}) -> Dictionary:
	## {"masthead", "dateline", "headline", "deck", "lead": [paragraphs], "columns": [{"id", "head", "body": [paragraphs]}],
	##  "portrait": pid, "caption", "facts": {...}}: the front page. `facts` is what the words were written from
	## (the tests and the probe read it): turn_round, turn_how, feud [a, b], lucky, unlucky, upset_round.
	if an.is_empty():
		an = Career.annals(session)
	var ctx := {"s": session, "seed": int(session.match_seed)}
	var w: String = str(session.winner)
	var rounds: Array = an.get("rounds", [])
	var stories: Array = [] ## [[round, facts]]
	for rec in rounds:
		stories.append([int(rec.get("round", 0)), stood_said(rec)])
	var played: int = (session.rounds_log as Array).size()
	var seats: Array = []
	for st in session.seats:
		seats.append(str(st["id"]))
	var facts := {}
	var out := {"facts": facts, "columns": []}
	out["masthead"] = "The %s Gazette" % str(session.map.display_name).trim_prefix("The ")
	out["dateline"] = "Extraordinary edition  ·  the war of %s  ·  %s in the field" % [Style.plural(played, "round"), _commanders(seats.size())]
	out["headline"] = headline(session)
	out["deck"] = Chronicle.how_said(session)
	out["portrait"] = w
	out["caption"] = _caption(ctx, w)

	## ---- the lead: the turn of the war
	var turn: Dictionary = turning_point(session, stories)
	facts["turn_round"] = int(turn.get("round", 0))
	facts["turn_how"] = str(turn.get("how", ""))
	out["lead"] = _lead(ctx, turn, stories, played)

	## ---- the great battle: the war's biggest fight, won or lost
	var big: Dictionary = great_battle(rounds)
	if not big.is_empty():
		facts["battle_round"] = int(big["round"])
		facts["battle_land"] = str(big["land"])
		(out["columns"] as Array).append({"id": "battle", "head": "The great battle", "body": _battle_said(ctx, big)})

	out["plate"] = _plate(ctx, session, stories, w, big)

	## ---- old scores: the quarrel
	var feud: Dictionary = quarrel(stories, seats)
	if not feud.is_empty():
		facts["feud"] = [str(feud["a"]), str(feud["b"])]
		(out["columns"] as Array).append({"id": "feud", "head": "Old scores", "body": _feud_said(ctx, feud)})

	## ---- Fortune's ledger
	var luck: Dictionary = fortunes(session, seats)
	facts["lucky"] = str(luck.get("lucky", ""))
	facts["unlucky"] = str(luck.get("unlucky", ""))
	var luck_body: Array = _luck_said(ctx, luck)
	if not luck_body.is_empty():
		(out["columns"] as Array).append({"id": "fortune", "head": "Fortune's ledger", "body": luck_body})

	## ---- against the odds
	var up: Dictionary = long_shot(rounds)
	if not up.is_empty():
		facts["upset_round"] = int(up["round"])
		(out["columns"] as Array).append({"id": "odds", "head": "Against the odds", "body": ["Round %d. %s" % [int(up["round"]), Chronicle._upset(ctx, up["fact"])]]})

	## ---- the butcher's bill
	var bill: Array = _bill(ctx, seats)
	if not bill.is_empty():
		(out["columns"] as Array).append({"id": "bill", "head": "The butcher's bill", "body": bill})

	## ---- the sealed orders (v2.11: who was after what, and how near they came)
	if str(session.map.victory) == "orders":
		var ords: Array = []
		for pid in seats:
			var r: Array = Chronicle.order_reach(ctx, str(pid))
			if not r.is_empty():
				ords.append("%s: %s, %s." % [Chronicle._who(ctx, str(pid), true), r[0], "carried out" if int(r[1]) >= int(r[2]) else "%d of %d" % [int(r[1]), int(r[2])]])
		if not ords.is_empty():
			(out["columns"] as Array).insert(0, {"id": "orders", "head": "The sealed orders", "body": ords})

	## ---- notices
	var notes: Array = _notices(ctx, stories)
	if not notes.is_empty():
		(out["columns"] as Array).append({"id": "notices", "head": "Notices", "body": notes})
	return out


# ---------------------------------------------------------------- the headline

static func stood_said(rec: Dictionary) -> Array:
	## a round's story with a "walkin" where men stood and fought for the land told as "took" (as the chronicle has since
	## v2.9.1: the story's walk-in is any land its commander marched men out of). v2.10, the second session: player D's
	## Gazette said both of Harbor's fights were walk-ins
	var stood := {}
	for e in rec.get("events", []):
		if typeof(e) == TYPE_DICTIONARY and str(e.get("kind", "")) in [Types.EVENT_INVASION, Types.EVENT_MELEE]:
			stood[str(e.get("to", ""))] = maxi(int(stood.get(str(e.get("to", "")), 0)), int(e.get("defenderSize", 0)))
	var out: Array = []
	for f in rec.get("story", []):
		if typeof(f) == TYPE_DICTIONARY and str(f.get("kind", "")) == "walkin" and int(stood.get(str(f.get("land", "")), 0)) > 0:
			var f2: Dictionary = (f as Dictionary).duplicate()
			f2["kind"] = "took"
			out.append(f2)
		else:
			out.append(f)
	return out


static func headline(session: Node) -> String:
	## the war in a banner line, by the way it was won
	var w: String = str(session.winner)
	if w == "":
		return "The guns fall silent"
	var name: String = Chronicle.short_name(session, w)
	var world: String = Chronicle._the(str(session.map.display_name))
	match str(Career.how_won(session).get("how", "")):
		"conquest":
			return "%s alone on the field" % Style.says(name, "stands")
		"domination":
			return "%s %s" % [Style.says(name, "takes"), world]
		"capitals":
			return "The crowns are %s" % Chronicle._theirs({"s": session}, w)
		"orders":
			return "%s orders, carried out" % Style.owns(name, true)
	return "%s the day" % Style.says(name, "carries")


static func _caption(ctx: Dictionary, w: String) -> String:
	if w == "":
		return ""
	var s: Node = ctx["s"]
	var lands := 0
	for row in s.standings():
		if str(row["id"]) == w:
			lands = int(row["lands"])
	return "%s, master of %s." % [str(s.name_of(w)) if not Chronicle._is_you(ctx, w) else "You", Style.plural(lands, "land")]


static func _commanders(n: int) -> String:
	return "%s commanders" % Chronicle._num(n)


static func ordinal(n: int) -> String:
	return str(ORDINALS[n]) if n > 0 and n < ORDINALS.size() else "%dth" % n


# ---------------------------------------------------------------- the turn

static func turning_point(session: Node, stories: Array) -> Dictionary:
	## {"round", "how", "from", "gain"}: the round the war turned on.
	##   "lead"   the winner took the lead in it (from `from`) and was never headed again
	##   "never"  the winner led from the first count to the last: the round is the one his lead grew most
	##   "late"   the winner was not ahead until the war's last round (a claim, or the last count)
	##   "claim"  a war won by a claim held a round (rules 24): the round the claim was made
	##   "crowns" a Capital war nobody claimed, won on the count at the last round: the round of the winner's last crown
	##   "gain"   no lead to speak of (a war nobody won, or scores never kept): the round the board changed most
	var w: String = str(session.winner)
	var hist: Array = session.history
	var out := {"round": 0, "how": "gain", "from": "", "gain": 0}
	if w == "":
		var most := 0
		for pr in stories:
			var n := 0
			for f in pr[1]:
				if str(f.get("kind", "")) in ["took", "walkin", "capital"]:
					n += 1
			if n > most:
				most = n
				out["round"] = int(pr[0])
		return out
	## a war won by a claim (a Capital war's crowns, sealed orders done) turned the round the claim was made
	var o: Dictionary = Career.how_won(session)
	if str(o.get("how", "")) in ["capitals", "orders"]:
		var since: int = int((o.get("detail", {}) as Dictionary).get("since", 0))
		if bool((o.get("detail", {}) as Dictionary).get("count", false)):
			## v2.11 (a Capital-war player, 22 Dec: "when you laid claim to it. Nobody could break it", of a war won on two crowns
			## to one with no claim made): it turned on the last crown the winner took, or when the count was made
			var turned := 0
			for pr in stories:
				for f in pr[1]:
					if str(f.get("kind", "")) == "capital" and str(f.get("by", "")) == w:
						turned = maxi(turned, int(pr[0]))
			return {"round": turned if turned > 0 else since, "how": "crowns", "from": "", "gain": 0, "took": turned > 0}
		if since > 0:
			return {"round": since, "how": "claim", "from": "", "gain": 0, "ended": int((o.get("detail", {}) as Dictionary).get("round", since))}
	## the last round after which the winner was not the sole leader on points
	var last_behind := -1
	var last_round := 0
	var from := ""
	for h in hist:
		var rn: int = int(h.get("round", 0))
		last_round = maxi(last_round, rn)
		var sc: Dictionary = h.get("score", {})
		var mine: int = int(sc.get(w, 0))
		var top := ""
		var best := -1
		for pid in sc.keys():
			if str(pid) != w and int(sc[pid]) > best:
				best = int(sc[pid])
				top = str(pid)
		if best >= mine:
			last_behind = rn
			from = top
	## the round the winner's lead over the best of the rest grew most
	var grew := 0
	var grew_round := 0
	var prev_margin := 0
	var first := true
	for h in hist:
		var sc2: Dictionary = h.get("score", {})
		var best2 := 0
		for pid in sc2.keys():
			if str(pid) != w:
				best2 = maxi(best2, int(sc2[pid]))
		var margin: int = int(sc2.get(w, 0)) - best2
		if not first and margin - prev_margin > grew:
			grew = margin - prev_margin
			grew_round = int(h.get("round", 0))
		prev_margin = margin
		first = false
	if last_behind < 0 or (last_behind == 0 and hist.size() > 1 and _led_at(hist, w, 1)):
		out["how"] = "never"
		out["round"] = grew_round
		out["gain"] = grew
	elif last_behind >= last_round:
		out["how"] = "late"
		out["round"] = last_round
		out["from"] = from
	else:
		out["how"] = "lead"
		out["round"] = _next_round(hist, last_behind)
		out["from"] = from
	if int(out["round"]) <= 0:
		out["round"] = grew_round if grew_round > 0 else last_round
	return out


static func _led_at(hist: Array, w: String, i: int) -> bool:
	if i >= hist.size():
		return false
	var sc: Dictionary = hist[i].get("score", {})
	for pid in sc.keys():
		if str(pid) != w and int(sc[pid]) >= int(sc.get(w, 0)):
			return false
	return true


static func _next_round(hist: Array, rn: int) -> int:
	var nxt := 0
	for h in hist:
		var r: int = int(h.get("round", 0))
		if r > rn and (nxt == 0 or r < nxt):
			nxt = r
	return nxt if nxt > 0 else rn


static func _lead(ctx: Dictionary, turn: Dictionary, stories: Array, played: int) -> Array:
	var s: Node = ctx["s"]
	var w: String = str(s.winner)
	var rn: int = int(turn.get("round", 0))
	var out: Array = []
	if w == "":
		out.append("After %s the commanders laid down their pens with nobody master of %s." % [Style.plural(played, "round"), Chronicle._the(str(s.map.display_name))])
		if rn > 0:
			out.append("The hardest fighting came in the %s round. %s" % [ordinal(rn), _deeds_all(ctx, stories, rn)])
		return out
	var who: String = Chronicle._who(ctx, w, true)
	var deeds: String = _deeds(ctx, stories, rn, w)
	match str(turn.get("how", "")):
		"lead":
			var from: String = str(turn.get("from", ""))
			var took: String = ("took the lead from %s" % Chronicle._who(ctx, from)) if from != "" and from != w else "took the lead"
			out.append("The war turned in the %s round. %s %s and %s never headed again." % [ordinal(rn), who, took, Chronicle._was(ctx, w)])
			if deeds != "":
				out.append("What did it: %s" % deeds)
		"crowns":
			out.append("The war turned in the %s round%s. Nobody held enough crowns to claim it, and as the last round ended %s held the most." % [ordinal(rn), ", when %s took a crown and kept it" % Chronicle._who(ctx, w) if bool(turn.get("took", false)) else "", Chronicle._who(ctx, w)])
			if deeds != "":
				out.append("What did it: %s" % deeds)
		"claim":
			var held: String = "It had to stand a round, and nobody broke it." if int(turn.get("ended", rn)) > rn else "Nobody could break it."
			out.append("The war turned in the %s round, when %s laid claim to it. %s" % [ordinal(rn), Chronicle._who(ctx, w), held])
			if deeds != "":
				out.append("What made the claim: %s" % deeds)
		"never":
			out.append("%s led from the first count to the last, and nobody ever drew level." % who)
			if rn > 0 and deeds != "":
				## v2.11 (a war lost by one point, "put beyond doubt" in round 1): only a lead that ended wide was beyond doubt
				## (and "it was never wide" only where it never was: a hotseat war, 22 Dec, stood 7 to 2 after round 3 and ended 6 to 5)
				var wide: bool = _margin(s, w) >= 3
				var once: bool = s.history.any(func(h): return _margin_at(h, w) >= 3)
				out.append(("The %s round put it beyond doubt: %s" if wide else ("The %s round opened the lead up: %s" if once else "The %s round made the lead, and it was never wide: %s")) % [ordinal(rn), deeds])
		"late":
			var from2: String = str(turn.get("from", ""))
			if from2 != "" and from2 != w:
				out.append("It was %s war until the last round. %s came from behind in the %s and took it at the close." % [Chronicle._owns(ctx, from2), who, ordinal(rn)])
			else:
				out.append("Nobody could call it until the last round. %s took it at the close, in the %s." % [who, ordinal(rn)])
			if deeds != "":
				out.append("The last round's work: %s" % deeds)
		_:
			if rn > 0 and deeds != "":
				out.append("The %s round was the war's busiest: %s" % [ordinal(rn), deeds])
	return out


static func _margin(s: Node, w: String) -> int:
	## the winner's points over the next commander's, at the last count
	var hist: Array = s.history
	if hist.is_empty():
		return 0
	return _margin_at(hist[-1], w)


static func _margin_at(h: Dictionary, w: String) -> int:
	var sc: Dictionary = h.get("score", {})
	var next := 0
	for pid in sc.keys():
		if str(pid) != w:
			next = maxi(next, int(sc[pid]))
	return int(sc.get(w, 0)) - next


static func _facts_of(stories: Array, rn: int) -> Array:
	for pr in stories:
		if int(pr[0]) == rn:
			return pr[1]
	return []


static func _deeds(ctx: Dictionary, stories: Array, rn: int, pid: String) -> String:
	## what one commander did in a round, in a sentence: the lands he took (and whose), the capital, the region
	var lands: Array = []
	var from := {}
	var capital := ""
	var capital_of := ""
	var regions: Array = []
	for f in _facts_of(stories, rn):
		var kind: String = str(f.get("kind", ""))
		if str(f.get("by", "")) != pid:
			continue
		if kind in ["took", "walkin"]:
			lands.append(str(f.get("land", "")))
			var fr: String = str(f.get("from", ""))
			if Story.commander(fr):
				from[fr] = true
		elif kind == "capital":
			capital = str(f.get("land", ""))
			capital_of = str(f.get("crown", f.get("from", "")))
		elif kind == "region":
			regions.append(Chronicle._region(ctx, str(f.get("region", ""))))
	var parts: Array = []
	## (a capital taken is told with its land: "Sound, Quill's capital", first of the lands that fell)
	var names: Array = []
	var cap_in: bool = capital != "" and lands.has(capital)
	if cap_in:
		lands.erase(capital)
	for l in lands:
		names.append(Chronicle._land(ctx, str(l)))
	if cap_in:
		## v2.11 ("Mill, Oren's capital and Ridge fell"): the capital last of the three named, its commas closed
		var whose_cap: String = ("%s capital" % Chronicle._owns(ctx, capital_of)) if Story.commander(capital_of) else "a capital"
		names.insert(mini(2, names.size()), "%s, %s%s" % [Chronicle._land(ctx, capital), whose_cap, "," if names.size() < 3 else ""])
	if not names.is_empty():
		var whose: Array = []
		for fr2 in from.keys():
			whose.append(Chronicle._who(ctx, str(fr2)))
		var shown: Array = names.slice(0, 3)
		var named: String = Chronicle._list(shown) if names.size() <= 3 else "%s and %s more" % [", ".join(PackedStringArray(shown)), Chronicle._num(names.size() - 3)]
		var only_cap: bool = cap_in and names.size() == 1
		parts.append("%s fell to %s%s" % [named, Chronicle._who(ctx, pid), (" (from %s%s)" % [Chronicle._list(whose), " between them" if whose.size() > 1 else ""]) if not whose.is_empty() and not only_cap else ""])
	if capital != "" and not cap_in:
		parts.append("the capital at %s was taken" % Chronicle._land(ctx, capital))
	if not regions.is_empty():
		parts.append("%s %s made whole" % [Chronicle._list(regions), "was" if regions.size() == 1 else "were"])
	if parts.is_empty():
		return ""
	var line: String = Chronicle._list(parts) + "."
	return line.substr(0, 1).to_upper() + line.substr(1)


static func _deeds_all(ctx: Dictionary, stories: Array, rn: int) -> String:
	var n := 0
	for f in _facts_of(stories, rn):
		if str(f.get("kind", "")) in ["took", "walkin"]:
			n += 1
	if n <= 0:
		return ""
	return "%s %s changed hands." % [Chronicle._num(n).capitalize(), "land" if n == 1 else "lands"]


# ---------------------------------------------------------------- the great battle

static func _plate(ctx: Dictionary, session: Node, stories: Array, w: String, big: Dictionary) -> Dictionary:
	## v2.10: {"id", "caption"}: the engraving the paper runs (assets/gazette/plate_<id>.webp), by what the war was: how it
	## was won when it was won by the crowns or the sealed orders, the capital the winner took, the great battle carried or
	## thrown back, else a door left open
	match str((session.outcome() as Dictionary).get("how", "")):
		"capitals":
			return {"id": "crowns", "caption": "The crowns are brought in."}
		"orders":
			return {"id": "orders", "caption": "A rider with orders under seal."}
	for pr in stories:
		for f in pr[1]:
			if str(f.get("kind", "")) == "capital" and str(f.get("by", "")) == w:
				return {"id": "capital", "caption": "%s, on the day it fell." % Chronicle._land(ctx, str(f.get("land", ""))).capitalize()}
	if not big.is_empty():
		var won: bool = bool(big["won"])
		return {"id": "storm" if won else "held", "caption": ("The wall at %s, carried." if won else "The line at %s, on the day it held.") % Chronicle._land(ctx, str(big["land"]))}
	return {"id": "walkin", "caption": "A garrison, not at home."}


static func great_battle(rounds: Array) -> Dictionary:
	## {"round", "land", "att", "def", "a", "d", "won", "left", "fell", "back"}: the assault with the most men
	## in it, reserves counted, from the replayed rounds' own events (a fight still to be called is not one)
	var best := {}
	var most := 0
	for rec in rounds:
		for e in rec.get("events", []):
			if typeof(e) == TYPE_DICTIONARY and str(e.get("kind", "")) == Types.EVENT_MELEE:
				## v2.11 (a war won at Thorn Gate, 8 against 9 from two sides, and the paper's great battle was another): one
				## commander's columns from several lands are one assault
				var fronts: Array = e.get("fronts", [])
				if fronts.is_empty() or not fronts.all(func(x): return str(x.get("attackerId", "")) == str(fronts[0].get("attackerId", ""))) or not Story.commander(str(fronts[0].get("attackerId", ""))):
					continue
				var fa := 0
				var fl := 0
				for x in fronts:
					fa += int(x.get("size", 0))
					fl += int(x.get("left", 0))
				var fd: int = int(e.get("defenderSize", 0))
				var dl: int = int(e.get("defenderLeft", 0))
				if fa + fd <= most or fa + fd < 8:
					continue
				most = fa + fd
				best = {"round": int(rec.get("round", 0)), "land": str(e.get("to", "")), "att": str(fronts[0]["attackerId"]), "def": str(e.get("defenderId", "")), "a": fa, "d": fd, "won": dl <= 0,
					"left": fl if dl <= 0 else dl, "fell": (fa - fl) + (fd - dl), "back": dl > 0 and fl > 0, "a_left": fl}
				continue
			if typeof(e) != TYPE_DICTIONARY or str(e.get("kind", "")) != Types.EVENT_INVASION or bool(e.get("pending", false)):
				continue
			var att: String = str(e.get("attackerId", ""))
			var def: String = str(e.get("defenderId", ""))
			if not Story.commander(att):
				continue
			var a: int = int(e.get("attackerSize", 0)) + int(e.get("reservesAdded", 0))
			var d: int = int(e.get("defenderSize", 0))
			if a + d <= most or a + d < 8:
				continue
			most = a + d
			var won: bool = bool(e.get("attackerWon", false))
			var a_left: int = int(e.get("winnerRemaining", 0)) if won else int(e.get("attackerLeft", 0))
			var d_left: int = 0 if won else int(e.get("winnerRemaining", 0))
			best = {"round": int(rec.get("round", 0)), "land": str(e.get("to", "")), "att": att, "def": def, "a": a, "d": d, "won": won,
				"left": a_left if won else d_left, "fell": (a - a_left) + (d - d_left), "back": bool(e.get("fellBack", false)), "a_left": a_left}
	return best


static func _battle_said(ctx: Dictionary, b: Dictionary) -> Array:
	var land: String = Chronicle._land(ctx, str(b["land"]))
	var att: String = str(b["att"])
	var def: String = str(b["def"])
	var out: Array = ["Round %d, at %s: %d of %s men against %d of %s." % [int(b["round"]), land, int(b["a"]), Chronicle._owns(ctx, att), int(b["d"]), Chronicle._theirs(ctx, def)]]
	var fell: String = "%s fell" % Style.plural(int(b["fell"]), "man", "men")
	if bool(b["won"]):
		out.append("%s, and %s took it with %s." % [fell, Chronicle._who(ctx, att), "one man standing" if int(b["left"]) == 1 else "%d left" % int(b["left"])])
	elif bool(b["back"]):
		out.append("%s before the men were called back. %s held." % [fell, land])
	else:
		out.append("%s, and the assault was thrown back. %s held it with %d." % [fell, Chronicle._who(ctx, def, true), int(b["left"])])
	return out


# ---------------------------------------------------------------- the quarrel

static func quarrel(stories: Array, seats: Array) -> Dictionary:
	## the two commanders who hurt each other most across the whole war, uncooled (a grudge cools for the
	## rival who plans by it; the paper remembers all of it): {"a", "b", "heat", "ab": tally, "ba": tally},
	## a the one who did more of the hurting. A tally: {"lands", "capital": [land, round], "walkins", "broke", "first": round}
	var pair := {} ## "a|b" (sorted) -> {"x|y": tally, "heat": f}
	for pr in stories:
		var rn: int = int(pr[0])
		for f in pr[1]:
			var kind: String = str(f.get("kind", ""))
			if not Story.HEAT.has(kind):
				continue
			var hurt: String = str(f.get("by", "")) if kind == "held" else str(f.get("from", ""))
			var doer: String = str(f.get("from", "")) if kind == "held" else str(f.get("by", ""))
			if not seats.has(hurt) or not seats.has(doer) or hurt == doer:
				continue
			var key: String = "%s|%s" % ([doer, hurt] if doer < hurt else [hurt, doer])
			if not pair.has(key):
				pair[key] = {"heat": 0.0}
			var p: Dictionary = pair[key]
			p["heat"] = float(p["heat"]) + float(Story.HEAT[kind]) + (Story.HEAT_REGION if f.has("region") and kind != "held" else 0.0)
			var dir: String = "%s>%s" % [doer, hurt]
			if not p.has(dir):
				p[dir] = {"lands": 0, "capital": [], "walkins": 0, "broke": 0, "held": 0, "first": rn, "heat": 0.0}
			var t: Dictionary = p[dir]
			t["heat"] = float(t["heat"]) + float(Story.HEAT[kind])
			match kind:
				"took":
					t["lands"] = int(t["lands"]) + 1
				"walkin":
					t["lands"] = int(t["lands"]) + 1
					t["walkins"] = int(t["walkins"]) + 1
				"capital":
					(t["capital"] as Array).append_array([str(f.get("land", "")), rn]) ## v2.11: every one (a last capital taken had stood for all three)
				"claim_broken":
					t["broke"] = int(t["broke"]) + 1
				"held":
					t["held"] = int(t["held"]) + 1
	var best := ""
	var keys: Array = pair.keys()
	keys.sort()
	for k in keys:
		if best == "" or float(pair[k]["heat"]) > float(pair[best]["heat"]):
			best = str(k)
	if best == "" or float(pair[best]["heat"]) < 2.0:
		return {} ## (one land, once: not a quarrel)
	var x: String = best.get_slice("|", 0)
	var y: String = best.get_slice("|", 1)
	var none := {"lands": 0, "capital": [], "walkins": 0, "broke": 0, "held": 0, "first": 0, "heat": 0.0}
	var xy: Dictionary = pair[best].get("%s>%s" % [x, y], none)
	var yx: Dictionary = pair[best].get("%s>%s" % [y, x], none)
	var hunts := func(who: String, whom: String) -> bool:
		for k2 in keys:
			for dir2 in (pair[k2] as Dictionary).keys():
				if str(dir2).begins_with(who + ">") and str(dir2) != "%s>%s" % [who, whom]:
					return false
		return true
	if float(yx["heat"]) > float(xy["heat"]):
		return {"a": y, "b": x, "heat": float(pair[best]["heat"]), "ab": yx, "ba": xy, "only": hunts.call(y, x)}
	return {"a": x, "b": y, "heat": float(pair[best]["heat"]), "ab": xy, "ba": yx, "only": hunts.call(x, y)}


static func _feud_said(ctx: Dictionary, feud: Dictionary) -> Array:
	var a: String = str(feud["a"])
	var b: String = str(feud["b"])
	var ab: Dictionary = feud["ab"]
	var ba: Dictionary = feud["ba"]
	var out: Array = []
	var one_sided: bool = float(ba["heat"]) <= 0.0
	if one_sided:
		## v2.11 (a Capital-war player: "one quarry all war: Oren", who had taken Quill's capital too): only when it's true
		out.append(("%s had one quarry all war: %s." if bool(feud.get("only", true)) else "%s bore hardest on %s.") % [Chronicle._who(ctx, a, true), Chronicle._who(ctx, b)])
	else:
		out.append("The war's bitterest quarrel was between %s and %s." % [Chronicle._who(ctx, a), Chronicle._who(ctx, b)])
	## v2.11 ("in answer, you took the capital at Keep (round 1)", to a blow of round 2): whoever struck first is told first
	if not one_sided and int(ba["first"]) < int(ab["first"]):
		out.append(_hurts(ctx, b, a, ba, true))
		out.append(_hurts(ctx, a, b, ab, false))
		return out
	out.append(_hurts(ctx, a, b, ab, true))
	if not one_sided:
		out.append(_hurts(ctx, b, a, ba, false))
	return out


static func _times(n: int) -> String:
	return "twice" if n == 2 else "%s times" % Chronicle._num(n)


static func _hurts(ctx: Dictionary, doer: String, hurt: String, t: Dictionary, first: bool) -> String:
	var bits: Array = []
	var cap: Array = t["capital"]
	## v2.11 ("one land from Quill and the capital at Harbor" was one land, told twice): the capital is not also a land
	var lands: int = int(t["lands"]) - cap.size() / 2
	if lands > 0:
		var walk: int = int(t["walkins"])
		var extra := ""
		if walk > 0 and walk == lands:
			extra = ", every one a walk-in" if lands > 1 else ", by walking in"
		elif walk > 0:
			extra = ", %s by walking in" % Chronicle._num(walk)
		bits.append("took %s from %s%s" % [Style.plural(lands, "land") if lands > 12 else "%s %s" % [Chronicle._num(lands), "land" if lands == 1 else "lands"], Chronicle._who(ctx, hurt), extra])
	if cap.size() > 2:
		var at: Array = []
		for i in range(0, cap.size(), 2):
			at.append("%s (round %d)" % [Chronicle._land(ctx, str(cap[i])), int(cap[i + 1])])
		bits.append("%s, at %s" % [("took %s capital %s" % [Chronicle._owns(ctx, hurt), _times(cap.size() / 2)]) if bits.is_empty() else "the capital %s" % _times(cap.size() / 2), Chronicle._list(at)])
	elif cap.size() == 2:
		bits.append("%s capital at %s (round %d)" % ["took %s" % Chronicle._owns(ctx, hurt) if bits.is_empty() else "the", Chronicle._land(ctx, str(cap[0])), int(cap[1])])
	if int(t["broke"]) > 0:
		bits.append("broke %s claim to the war" % Chronicle._owns(ctx, hurt))
	if int(t["held"]) > 0 and bits.is_empty():
		bits.append("threw %s back against the odds%s" % [Chronicle._who(ctx, hurt), " more than once" if int(t["held"]) > 1 else ""])
	if bits.is_empty():
		return ""
	if not first:
		return "In answer, %s %s." % [Chronicle._who(ctx, doer), Chronicle._list(bits)]
	return "%s %s." % [Chronicle._who(ctx, doer, true), Chronicle._list(bits)]


# ---------------------------------------------------------------- the dice

static func fortunes(session: Node, seats: Array) -> Dictionary:
	## {"lucky": pid, "lucky_swing", "lucky_n", "unlucky": pid, "unlucky_swing", "unlucky_n", "fights": n}:
	## the commander the dice were kindest to and the one they owed most, when either is news (LUCK_SAID)
	var out := {"lucky": "", "unlucky": "", "fights": 0}
	var hi := LUCK_SAID
	var lo := -LUCK_SAID
	for pid in seats:
		var lk: Dictionary = session.luck_of(str(pid))
		var n: int = int(lk.get("n", 0))
		if n <= 0:
			continue
		out["fights"] = int(out["fights"]) + n
		var sw: float = snappedf(float(lk.get("swing", 0.0)), 0.1) ## v2.11: rounded as the ending's table rounds it, so "fair" there is no news here
		if sw >= hi:
			hi = sw + 0.0001
			out["lucky"] = str(pid)
			out["lucky_swing"] = sw
			out["lucky_n"] = n
		if sw <= lo:
			lo = sw - 0.0001
			out["unlucky"] = str(pid)
			out["unlucky_swing"] = sw
			out["unlucky_n"] = n
	return out


static func _luck_said(ctx: Dictionary, luck: Dictionary) -> Array:
	var out: Array = []
	if int(luck.get("fights", 0)) <= 0:
		return out
	var lucky: String = str(luck.get("lucky", ""))
	var unlucky: String = str(luck.get("unlucky", ""))
	if lucky == "" and unlucky == "":
		out.append("Over the whole war the dice came out about even. Whoever lost it lost it by their own orders.")
		return out
	if lucky != "":
		out.append("The dice loved %s: %s better than the odds, over %s." % [Chronicle._who(ctx, lucky), _worth(float(luck["lucky_swing"])), Style.plural(int(luck["lucky_n"]), "fight")])
	if unlucky != "":
		out.append(("They robbed" if lucky != "" else "The dice robbed") + " %s: %s worse than the odds, over %s." % [Chronicle._who(ctx, unlucky), _worth(-float(luck["unlucky_swing"])), Style.plural(int(luck["unlucky_n"]), "fight")])
	var w: String = str((ctx["s"] as Node).winner)
	if w != "" and w == unlucky:
		out.append("%s won it anyway." % Chronicle._who(ctx, w, true))
	elif w != "" and w == lucky:
		out.append("Whether %s would have won without them, the table may argue." % Chronicle._who(ctx, w))
	return out


static func _worth(sw: float) -> String:
	## "about two battles' worth": the swing in words (the ending's tooltip keeps the decimal)
	var n: int = int(round(sw))
	if n <= 1:
		return "about a battle's worth"
	return "about %s battles' worth" % Chronicle._num(n)


# ---------------------------------------------------------------- against the odds

static func long_shot(rounds: Array) -> Dictionary:
	## {"round", "fact"}: the war's longest shot that came off, from the replay's own reading (which keeps
	## each upset's numbers: "a" and "d", the men on each side); the first of them when none carries numbers
	var best := {}
	var best_ratio := 0.0
	for rec in rounds:
		var facts: Array = rec.get("mine", [])
		if facts.is_empty():
			facts = rec.get("story", [])
		for f in facts:
			var kind: String = str(f.get("kind", ""))
			if kind != "upset" and kind != "held":
				continue
			var ratio := 1.0
			if f.has("a") and f.has("d"):
				var a: float = float(maxi(1, int(f["a"])))
				var d: float = float(maxi(1, int(f["d"])))
				ratio = d / a if str(f.get("side", "a")) == "a" else a / d
				ratio += 1.0
			if best.is_empty() or ratio > best_ratio:
				best_ratio = ratio
				best = {"round": int(rec.get("round", 0)), "fact": f}
	return best


# ---------------------------------------------------------------- the bill and the notices

static func _bill(ctx: Dictionary, seats: Array) -> Array:
	var s: Node = ctx["s"]
	var rows: Array = []
	var total := 0
	for pid in seats:
		var st: Dictionary = (s.stats as Dictionary).get(str(pid), {})
		var lost: int = int(st.get("armies_lost", 0))
		var battles: int = int(st.get("battles", 0))
		if battles <= 0 and lost <= 0:
			continue
		total += lost
		rows.append([lost, str(pid), battles, int(st.get("won", 0))])
	if rows.is_empty() or total <= 0:
		return []
	rows.sort_custom(func(x, y): return int(x[0]) > int(y[0]) if int(x[0]) != int(y[0]) else str(x[1]) < str(y[1]))
	var out: Array = ["%d %s fell in this war." % [total, "man" if total == 1 else "men"]]
	for r in rows:
		out.append("%s: %d lost; %s, %d won." % [str(s.name_of(str(r[1]))), int(r[0]), Style.plural(int(r[2]), "battle"), int(r[3])])
	return out


static func _capitals_told(ctx: Dictionary, stories: Array) -> Array:
	## v2.11 (the last player took Keep, Hask's capital, in the last round, and the paper never said so): every capital
	## that fell where it is taken once and its court flees (in a war for the crowns the paper is about little else), five
	## at the most
	var out: Array = []
	for pr in stories:
		for f in pr[1]:
			if str(f.get("kind", "")) == "capital" and not f.has("crown") and str(f.get("by", "")) != "":
				out.append("%s from %s, by %s (round %d)" % [Chronicle._land(ctx, str(f.get("land", ""))), Chronicle._who(ctx, str(f.get("from", ""))), Chronicle._who(ctx, str(f["by"])), int(pr[0])])
	return out.slice(maxi(0, out.size() - 5))


static func _notices(ctx: Dictionary, stories: Array) -> Array:
	var out: Array = []
	var walks := 0
	var walk_first := {}
	var caps: Array = _capitals_told(ctx, stories)
	if not caps.is_empty():
		out.append("%s taken: %s." % ["Capital" if caps.size() == 1 else "Capitals", "; ".join(caps)])
	for pr in stories:
		var rn: int = int(pr[0])
		for f in pr[1]:
			match str(f.get("kind", "")):
				"out":
					var by: String = str(f.get("by", ""))
					var land: String = str(f.get("land", ""))
					var line: String = "Put out of the war in round %d: %s" % [rn, Chronicle._who(ctx, str(f.get("from", "")))]
					if by != "" and land != "":
						line += ", at %s, by %s" % [Chronicle._land(ctx, land), Chronicle._who(ctx, by)]
					elif by != "":
						line += ", by %s" % Chronicle._who(ctx, by)
					out.append(line + ".")
				"walkin":
					walks += 1
					if walk_first.is_empty():
						walk_first = {"round": rn, "f": f}
				"claim_broken":
					out.append("A claim to the war broken in round %d: %s." % [rn, Chronicle._owns(ctx, str(f.get("from", "")))])
	if walks > 0:
		var f2: Dictionary = walk_first["f"]
		var first: String = "%s marched out of %s in round %d and %s walked in" % [Chronicle._who(ctx, str(f2.get("from", "")), true), Chronicle._land(ctx, str(f2.get("land", ""))), int(walk_first["round"]), Chronicle._who(ctx, str(f2.get("by", "")))]
		if walks == 1:
			out.append("A door left open. %s." % first)
		else:
			out.append("Doors left open: %s in all. The first: %s." % [Chronicle._num(walks), first])
	return out
