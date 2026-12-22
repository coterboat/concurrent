## v2.9g THE GAZETTE (game/core/gazette.gd): the picker and the page's words, with no screen. Each kind of moment
## prints its headline naming the place; a quiet round prints nothing; the biggest moment wins; the same war prints
## the same pages; nothing from a sealed sheet or a secret order reaches a page (its words are its templates' and the
## board's names alone); and a kept war replays to its own hashes with the Gazette on and off. The screen: probe v29g.
extends RefCounted

const Types := preload("res://engine/types.gd")
const Story := preload("res://engine/story.gd")
const Victory := preload("res://engine/victory.gd")
const Session := preload("res://game/core/session.gd")
const Gazette := preload("res://game/core/gazette.gd")
const WarRecords := preload("res://game/core/war_records.gd")

const NAMES := {"red": "Dad", "blue": "Grand Marshal Varek", "green": "Commodore Hask"}
const LANDS := {"throne": "The Throne", "vale": "Vale", "keep": "Highkeep", "strait": "The Strait", "reef": "Reef"}
const KEPT_WAR := "res://wars/20261209T112957-1796816431.json"


func run(report: Callable, tree: SceneTree = null) -> void:
	_kinds(report)
	_quiet(report)
	_biggest(report)
	_secrets(report)
	_bar(report)
	if tree != null:
		_same_war(report, tree)
		_replay(report, tree)


func _ctx() -> Dictionary:
	return {"name": func(p): return str(NAMES.get(str(p), str(p))), "land": func(t): return str(LANDS.get(str(t), str(t))),
		"region": func(r): return {"midsea": "the Midsea", "crown": "the Crownlands"}.get(str(r), str(r)), "map": "The Known World", "rounds": 12, "need": 3}


func _kinds(report: Callable) -> void:
	## each kind of moment prints its own page: its art, a headline, and copy naming who and where
	var cases := [
		[{"kind": "walkin", "by": "red", "from": "blue", "land": "vale", "n": 6}, "walkin", ["Vale"], "Grand Marshal Varek marched out of Vale, and Dad marched in with 6."],
		[{"kind": "capital", "by": "blue", "from": "red", "land": "throne"}, "capital", ["The Throne", "Dad"], "Grand Marshal Varek has marched into The Throne, Dad's capital."],
		[{"kind": "claim", "by": "green", "how": "capitals", "n": 3, "need": 3}, "claim", ["Commodore Hask", "A Claim"], "Commodore Hask holds 3 of the 3 crowns a claim takes. Should they stand a round, the war is won."],
		[{"kind": "claim", "by": "blue", "how": "orders", "n": 2, "of": 2}, "claim_orders", ["Grand Marshal Varek", "A Claim", "Every Order"], "Grand Marshal Varek has carried out every order of the campaign. Should the claim stand a round, the war is won."],
		[{"kind": "claim_broken", "from": "green", "by": "red", "how": "capitals"}, "claim_broken", ["Commodore Hask", "The War Goes On"], "Dad broke Commodore Hask's claim to the war."],
		[{"kind": "upset", "by": "green", "from": "red", "land": "keep", "n": 3}, "upset", ["Highkeep", "Commodore Hask"], "Commodore Hask took Highkeep from Dad with 3, though the odds said otherwise."],
		[{"kind": "held", "by": "red", "from": "blue", "land": "throne", "n": 9}, "held", ["The Throne", "Dad"], "Dad held The Throne against Grand Marshal Varek's 9, though the odds said otherwise."],
		[{"kind": "out", "from": "green", "by": "red", "land": "reef"}, "out", ["Commodore Hask"], "Dad took Reef, the last land Commodore Hask held."],
		[{"kind": "region", "by": "red", "region": "crown", "n": 3, "from": "blue"}, "region", ["the Crownlands", "Dad"], "Dad holds every land of the Crownlands, taken whole from Grand Marshal Varek."],
		[{"kind": "storm", "region": "midsea", "by": "red", "from": "blue", "land": "throne", "to": "strait"}, "storm", ["the Midsea"], "No ship crossed between The Throne and The Strait: the storm stood between Dad and Grand Marshal Varek."],
	]
	for c in cases:
		var f: Dictionary = c[0]
		var facts: Array = [] if str(f["kind"]) == "storm" else [f]
		var storms: Array = [f] if str(f["kind"]) == "storm" else []
		## every one of its headlines (the seed picks one): each names the moment's place or its commander
		var named := true
		var heads: Array = []
		for sd in 12:
			var pg: Dictionary = Gazette.page(facts, storms, 4, 1000 + sd, _ctx(), 0)
			heads.append(str(pg.get("headline", "")))
			var any := false
			for w in c[2]:
				any = any or str(pg.get("headline", "")).contains(str(w))
			named = named and any
		var p: Dictionary = Gazette.page(facts, storms, 4, 7, _ctx(), 0)
		report.call(str(p.get("art", "")) == str(c[1]) and named and (p["lines"] as Array).size() == 2 and str(p["lines"][0]) == str(c[3]) and str(p["dateline"]) == "Round 4 of 12  ·  The Known World",
			"%s: its engraving, a headline naming %s, \"%s\" (%s)" % [c[1], str(c[2]), str(p.get("lines", [""])[0]), str(heads.slice(0, 3))])
	## the place a plate's cartouche names: the land, else the region
	var pc: Dictionary = Gazette.page([{"kind": "walkin", "by": "red", "from": "blue", "land": "vale", "n": 6}], [], 4, 7, _ctx())
	var pr: Dictionary = Gazette.page([{"kind": "region", "by": "red", "region": "crown", "n": 3, "from": "blue"}], [], 4, 7, _ctx())
	report.call(str(pc["place"]) == "Vale" and str(pr["place"]) == "the Crownlands", "the plate names the place: %s, %s" % [pc["place"], pr["place"]])
	## a war to the end has no "of N" in its dateline
	var ctx2: Dictionary = _ctx()
	ctx2["rounds"] = 0
	report.call(str(Gazette.page([{"kind": "walkin", "by": "red", "from": "blue", "land": "vale", "n": 6}], [], 9, 7, ctx2)["dateline"]) == "Round 9  ·  The Known World", "a war to the end: the round alone in the dateline")
	## the seat called You (B-005): "Your claim", never "You's"
	var ctx3: Dictionary = _ctx()
	ctx3["name"] = func(p): return "You" if str(p) == "red" else str(NAMES.get(str(p), p))
	var yp: Dictionary = Gazette.page([{"kind": "claim_broken", "from": "red", "by": "", "how": "capitals"}], [], 4, 7, ctx3)
	report.call(str(yp["lines"][0]) == "Your claim to the war did not stand." and not str(yp["headline"]).contains("You's"), "B-005's You: \"%s\" / \"%s\"" % [yp["lines"][0], yp["headline"]])


func _quiet(report: Callable) -> void:
	## a round of plain fighting prints nothing: lands taken, a region won from nobody, the lead changing hands
	var quiet := [{"kind": "took", "by": "red", "from": "blue", "land": "vale", "n": 4}, {"kind": "region", "by": "red", "region": "crown", "n": 3},
		{"kind": "lead", "by": "red", "from": "blue", "n": 9}, {"kind": "took", "by": "blue", "from": "neutral", "land": "reef", "n": 2}]
	report.call(Gazette.page(quiet, [], 3, 7, _ctx()).is_empty() and Gazette.pick(quiet).is_empty() and Gazette.page([], [], 3, 7, _ctx()).is_empty(),
		"a quiet round prints nothing (lands taken, a region won from nobody, the lead changing hands, an empty round)")
	## a walk-in into a land taken by the neutrals is nobody's moment
	report.call(Gazette.pick([{"kind": "walkin", "by": "neutral", "from": "blue", "land": "vale", "n": 2}]).is_empty(), "a land falling to the neutrals is no commander's moment")


func _biggest(report: Callable) -> void:
	## at most one page a round, for the biggest moment; the next biggest is its second line
	var facts := [{"kind": "held", "by": "red", "from": "blue", "land": "throne", "n": 9},
		{"kind": "walkin", "by": "red", "from": "blue", "land": "vale", "n": 6},
		{"kind": "capital", "by": "green", "from": "blue", "land": "keep"},
		{"kind": "upset", "by": "blue", "from": "red", "land": "reef", "n": 2}]
	var p: Dictionary = Gazette.page(facts, [], 5, 7, _ctx())
	report.call(str(p["kind"]) == "capital" and str(p["lines"][1]).begins_with("Elsewhere: Grand Marshal Varek took Reef"), "the biggest moment wins (a capital over an upset, a walk-in and a stand); the next is \"%s\"" % p["lines"][1])
	var order: Array = Gazette.moments(facts).map(func(m): return str(m["kind"]))
	report.call(order == ["capital", "upset", "walkin", "held"], "the moments, biggest first: %s" % str(order))
	## the war's own news first: a claim, a commander put out, a capital
	var big := [{"kind": "capital", "by": "green", "from": "blue", "land": "keep"}, {"kind": "out", "from": "blue", "by": "green", "land": "keep"},
		{"kind": "claim", "by": "green", "how": "capitals", "n": 3, "need": 3}]
	report.call(Gazette.moments(big).map(func(m): return str(m["kind"])) == ["claim", "out", "capital"], "a claim, then a commander put out, then a capital")
	## two walk-ins: the bigger column, then the first told
	var two := [{"kind": "walkin", "by": "red", "from": "blue", "land": "vale", "n": 3}, {"kind": "walkin", "by": "green", "from": "blue", "land": "keep", "n": 8},
		{"kind": "walkin", "by": "blue", "from": "red", "land": "reef", "n": 8}]
	report.call(str(Gazette.pick(two)["fact"]["land"]) == "keep", "two walk-ins: the bigger column; an even pair, the first told")
	## no other moment: the second line counts the lands that changed hands, or says none did
	var one := [{"kind": "walkin", "by": "red", "from": "blue", "land": "vale", "n": 6}]
	report.call(str(Gazette.page(one, [], 5, 7, _ctx(), 4)["lines"][1]) == "4 lands changed hands in all." and str(Gazette.page(one, [], 5, 7, _ctx(), 1)["lines"][1]) == "Every other land stood as it was.",
		"one moment: the second line from the round's events")
	## the same round, the same headline; another seed may choose another
	var a: String = str(Gazette.page(one, [], 5, 7, _ctx())["headline"])
	var b: String = str(Gazette.page(one, [], 5, 7, _ctx())["headline"])
	var seen := {}
	for sd in 30:
		seen[str(Gazette.page(one, [], 5, sd, _ctx())["headline"])] = true
	report.call(a == b and seen.size() == 3, "the war's seed and the round choose the headline: the same each time, all %d of the walk-in's over 30 wars" % seen.size())


func _bar(report: Callable) -> void:
	## the bar a moment clears (tools/study/gazette_rate.gd): the war's own news always; the smaller moments only when a
	## commander at the table is in them, and not in the round after a page
	var table := func(p): return str(p) == "red"
	var theirs := [{"kind": "walkin", "by": "green", "from": "blue", "land": "vale", "n": 6}, {"kind": "capital", "by": "green", "from": "blue", "land": "keep"},
		{"kind": "upset", "by": "blue", "from": "green", "land": "reef", "n": 2}]
	report.call(Gazette.pick(theirs, [], table).is_empty() and not Gazette.pick(theirs).is_empty(), "a walk-in, a capital and an upset between two rivals of the table's: not news")
	var ours := [{"kind": "walkin", "by": "green", "from": "red", "land": "vale", "n": 6}]
	report.call(str(Gazette.pick(ours, [], table).get("kind", "")) == "walkin", "...a walk-in into the table's own land is")
	var war := [{"kind": "out", "from": "blue", "by": "green", "land": "keep"}, {"kind": "claim", "by": "green", "how": "capitals", "n": 3, "need": 3},
		{"kind": "claim_broken", "from": "green", "by": "blue", "how": "capitals"}]
	report.call(Gazette.moments(war, [], table, true).size() == 3, "the war's own news (a commander out, a claim made or broken) prints whoever it touched, the round after a page too")
	report.call(Gazette.moments(ours, [], table, true).is_empty(), "the round after a page: a smaller moment waits")
	var mixed: Dictionary = Gazette.page(ours + [war[2]], [], 5, 7, {"name": _ctx()["name"], "land": _ctx()["land"], "table": table, "after_page": true})
	report.call(str(mixed.get("kind", "")) == "claim_broken" and str(mixed["lines"][1]) == "Elsewhere: Dad marched out of Vale, and Commodore Hask marched in with 6.",
		"...but a page the war's own news prints that round still tells it: \"%s\"" % str(mixed.get("lines", ["", ""])[1]))
	## printed_before reads the war's kept story: rounds 1 and 2 with a walk-in into Dad's land, round 3 with one more
	var m := Types.MapDef.from_file("res://maps/known24.json")
	var h := [{"round": 0, "own": {}, "story": []}]
	for r in [1, 2, 3]:
		h.append({"round": r, "own": {}, "story": ours})
	report.call(Gazette.printed_before(h.slice(0, 3), m, table) and not Gazette.printed_before(h, m, table) and not Gazette.printed_before(h.slice(0, 2), m, table),
		"a page, a quiet round, a page: walk-ins three rounds running print in rounds 1 and 3")


func _vocabulary() -> Dictionary:
	## every word a page may print that isn't a name from the board: its templates' own
	var words := {}
	var texts: Array = [Gazette.MASTHEAD, Gazette.ELSEWHERE, Gazette.CHANGED, Gazette.STOOD, "Round of"]
	for k in Gazette.HEADLINES.keys():
		texts.append_array(Gazette.HEADLINES[k])
	texts.append_array(Gazette.COPY.values())
	for t in texts:
		for w in _words(str(t)):
			words[w] = true
	return words


func _words(t: String) -> Array:
	var clean: String = t
	for ch in [".", ",", ":", "!", "·", "{", "}", "%d", "'s", "_"]:
		clean = clean.replace(ch, " ")
	var out: Array = []
	for w in clean.split(" ", false):
		if not w.is_valid_int():
			out.append(w.to_lower())
	return out


func _leftover(p: Dictionary, names: Array) -> Array:
	## the page's words, less the board's names and the templates' words: what it printed from anywhere else
	var text: String = " ".join([p.get("masthead", ""), p.get("dateline", ""), p.get("headline", ""), " ".join(p.get("lines", [])), p.get("place", "")])
	var sorted: Array = names.duplicate()
	sorted.sort_custom(func(a, b): return str(a).length() > str(b).length())
	for nm in sorted:
		if str(nm) != "":
			text = text.replace(str(nm), " ")
	var vocab: Dictionary = _vocabulary()
	return _words(text).filter(func(w): return not vocab.has(w))


func _secrets(report: Callable) -> void:
	## a round whose events carry a secret order (a Claimed event's revealed order, and a sheet's order in the
	## events a test could slip in): the page prints the claim, never the order
	var secret := {"kind": "hold", "lands": ["strait", "reef"], "text": "SEALED-NIGHT-MARCH", "title": "The Admiral's Secret"}
	var m := Types.MapDef.from_file("res://maps/known24.json")
	var w := Types.World.new()
	var ev := [{"kind": Types.EVENT_CLAIMED, "playerId": "blue", "how": "orders", "done": 2, "of": 2, "order": secret, "orders": {"blue": secret}}]
	var facts: Array = Story.of_round(w, w, ev, m)
	var p: Dictionary = Gazette.page(facts, [], 6, 7, _ctx())
	var all: String = JSON.stringify(p)
	report.call(str(p.get("kind", "")) == "claim" and not all.contains("SEALED") and not all.contains("Admiral") and not all.contains("Strait") and not all.contains("Reef"),
		"a claim made by secret orders prints the claim, never the orders (%s)" % str(p.get("lines", [])))
	report.call(_leftover(p, NAMES.values() + LANDS.values() + ["the Midsea", "the Crownlands", "The Known World"]).is_empty(), "...and every word on it is the Gazette's own or a name on the board")


func _war(tree: SceneTree, seed: int, victory: String) -> Array:
	## an AI war on the Known World played to its end (weather on): the front page after every round, as the
	## report's RECAP would offer it, and the war's hashes
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.new_game({"map": "res://maps/known24.json", "seed": seed, "length": "standard", "victory": victory, "weather": true, "seats": [
		{"id": "red", "name": "Dad", "kind": "ai", "ai": "general", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"},
		{"id": "green", "name": "Commodore Hask", "kind": "ai", "ai": "hask", "portrait": "hask"},
		{"id": "gold", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"}]})
	var pages: Array = []
	var names: Array = []
	for st in s.seats:
		names.append(str(st["name"]))
	for t in s.map.territory_ids():
		names.append(s.hex_name(str(t)))
	for r in s.map.region_names.values():
		names.append(str(r))
	names.append(s.map.display_name)
	var orders_words: Array = []
	var guard := 0
	while s.phase != Session.Phase.GAME_OVER and guard < 200:
		guard += 1
		for st in s.seats:
			var o: Dictionary = Victory.order_of(s.world, str(st["id"])) if s.world != null else {}
			var said: String = Victory.title(o) if not o.is_empty() else ""
			if said != "" and not orders_words.has(said):
				orders_words.append(said)
		match s.phase:
			Session.Phase.OPENING, Session.Phase.PLANNING:
				s.auto_deploy()
				s.lock()
			Session.Phase.MANEUVER:
				s.advise_moves()
				s.lock()
			Session.Phase.CINEMA:
				s.cinema_done()
			Session.Phase.RECAP:
				pages.append(Gazette.front_page(s, func(p): return str(p) == "red")) ## (Dad's seat stands for the table)
				s.next_round()
			Session.Phase.DRAFT:
				s.ai_claim()
			_:
				break
	var out := [pages, s.hashes.duplicate(), names, orders_words, s.phase == Session.Phase.GAME_OVER]
	s.queue_free()
	return out


func _same_war(report: Callable, tree: SceneTree) -> void:
	var a: Array = _war(tree, 2909, "domination")
	var b: Array = _war(tree, 2909, "domination")
	var printed: Array = (a[0] as Array).filter(func(p): return not (p as Dictionary).is_empty())
	var kinds := {}
	for p in printed:
		kinds[str(p["kind"])] = int(kinds.get(str(p["kind"]), 0)) + 1
	report.call(a[4] and JSON.stringify(a[0]) == JSON.stringify(b[0]) and a[1] == b[1], "the same war prints the same front pages, round for round (%d rounds)" % (a[0] as Array).size())
	report.call(printed.size() > 0 and printed.size() < (a[0] as Array).size(), "...some rounds print a page and some are quiet: %d of %d (%s)" % [printed.size(), (a[0] as Array).size(), str(kinds)])
	var bad: Array = []
	for p in printed:
		var left: Array = _leftover(p, a[2])
		if not left.is_empty():
			bad.append("%s: %s" % [p["headline"], str(left)])
	report.call(bad.is_empty(), "every page's words are the Gazette's own or a name on the board %s" % str(bad))
	## a Secret-orders war: no page names a commander's orders
	var c: Array = _war(tree, 2911, "orders")
	var leak: Array = []
	for p in c[0]:
		var all: String = JSON.stringify(p)
		for said in c[3]:
			if all.contains(str(said)):
				leak.append(str(said))
		if not (p as Dictionary).is_empty() and not _leftover(p, c[2]).is_empty():
			leak.append(str(_leftover(p, c[2])))
	report.call(c[4] and (c[3] as Array).size() > 0 and (c[0] as Array).filter(func(p): return not p.is_empty()).size() > 0 and leak.is_empty(), "a Secret-orders war: %d pages, none naming any of the %d orders dealt %s" % [(c[0] as Array).filter(func(p): return not p.is_empty()).size(), (c[3] as Array).size(), str(leak)])


func _replay(report: Callable, tree: SceneTree) -> void:
	## a kept war (played on 9 Dec) replays to its own hashes with the Gazette on and off, and prints the same pages
	## from its story either way: the Gazette lives in no save and no engine
	var text: String = FileAccess.get_file_as_string(KEPT_WAR)
	var rec: Variant = JSON.parse_string(text)
	if typeof(rec) != TYPE_DICTIONARY:
		report.call(false, "the kept war %s reads" % KEPT_WAR)
		return
	var st: Node = tree.root.get_node_or_null("Settings")
	var was_path: String = Session.SAVE_PATH
	var was_on: Variant = st.get_value("gazette", true) if st != null else null
	var slot := "user://test_v29g_%d.json" % OS.get_process_id()
	var kept_on: bool = WarRecords.enabled
	Session.SAVE_PATH = slot
	WarRecords.enabled = false
	var runs: Array = []
	for on in [true, false]:
		if st != null:
			st.set("persist", false)
			st.data["gazette"] = on
		var f := FileAccess.open(slot, FileAccess.WRITE)
		f.store_string(text)
		f.close()
		var s: Node = Session.new()
		s.instant = true
		tree.root.add_child(s)
		var ok: bool = s.load_save()
		var pages: Array = []
		for snap in s.history:
			pages.append(Gazette.page(snap.get("story", []), [], int(snap["round"]), int(s.match_seed), Gazette.context(s)))
		runs.append([ok, s.hashes.duplicate(), JSON.stringify(pages), pages.filter(func(p): return not p.is_empty()).size()])
		s.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(slot))
	Session.SAVE_PATH = was_path
	WarRecords.enabled = kept_on
	if st != null and was_on != null:
		st.data["gazette"] = was_on
	var kept: Array = (rec as Dictionary).get("hashes", [])
	report.call(runs[0][0] and runs[1][0] and runs[0][1] == kept and runs[1][1] == kept and runs[0][2] == runs[1][2],
		"the kept war replays to its %d hashes with the Gazette on and with it off, and prints the same %d pages either way" % [kept.size(), runs[0][3]])
