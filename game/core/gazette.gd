## v2.9g THE GAZETTE: after a round with a big moment, a broadsheet's front page names it (game/ui/gazette_page.gd
## draws it). This file is the picker and the page's words, and nothing else: no Node, no UI, no autoload, no RNG
## but the repo's own seeded stream (Rng.derive_stream(match_seed, round, "gazette")), so the same war prints the
## same front pages, and a test can read every one.
##
## What it reads is what the round's report already told the table: the round's story (engine/story.gd, read off
## its events: history[-1]["story"]) and its weather event. Never a sealed sheet, never a secret order: a claim made
## by Secret orders is printed as "every order carried out", never what the orders were. Presentation only: it
## changes nothing in a war, and a war replays the same with the Gazette on or off.
##
## At most one page a round, for the biggest moment; a round with none of these prints nothing:
##   claim         a claim to the war staked (the crowns held, or every secret order carried out)
##   out           a commander put out of the war
##   capital       a capital taken
##   claim_broken  a claim to the war broken
##   upset         an assault won against the odds (engine/story.gd LONG_ODDS)
##   walkin        a land taken that its commander had marched out of this round (the tallies' walk-in)
##   region        a region taken whole from the rival who held it whole
##   held          a land held against the odds
##   storm         a storm over a region shut a crossing between two commanders' lands
extends RefCounted

const Types := preload("res://engine/types.gd")
const Rng := preload("res://engine/rng.gd")
const Weather := preload("res://engine/weather.gd")
const Story := preload("res://engine/story.gd")

const MASTHEAD := "The Gazette Extraordinary"
const ART_DIR := "res://assets/art/gazette/" ## an accepted engraving is <kind>.webp here; none yet (the review batch)
const HOLD_SECS := 2.2 ## up this long, then gone (one click or key before that)

## the kinds of moment, the biggest first: its weight, and the engraving it prints (the art key)
const RANK := {"claim": 100, "out": 95, "capital": 90, "claim_broken": 85, "upset": 70, "walkin": 60, "region": 55, "held": 45, "storm": 30}

## headlines in the broadsheet's voice; {by} {from} {land} {region} {n} {need} filled from the moment.
## One of each kind is chosen by the war's seed and the round, so the same war prints the same page.
const HEADLINES := {
	"claim": ["{by} Claims the Crowns!", "A Claim to the Whole War", "{by} Would Be Master of All"],
	"claim_orders": ["{by_owns} Orders Fulfilled!", "A Claim to the Whole War", "Every Order Carried Out"],
	"out": ["{from} Quits the Field", "The Last Stand of {from}", "{from} Is Driven from the War"],
	"capital": ["The Fall of {land}!", "{land} Is Taken", "{from_owns} Capital Lost"],
	"claim_broken": ["{from_owns} Claim Is Broken", "The War Goes On!", "No Crown for {from}"],
	"upset": ["Against All Odds at {land}", "A Miracle at {land}!", "{by} Defies the Odds"],
	"walkin": ["{by} Walks into {land}", "An Open Door at {land}", "{land} Thinly Held"],
	"region": ["All {region} for {by}", "{region} Falls to {by}", "{by} Master of {region}"],
	"held": ["{land} Stands!", "The Line Holds at {land}", "{by} Will Not Yield {land}"],
	"storm": ["Storm over {region}", "Tempest in {region}!", "The Sea Rises over {region}"],
}

## the copy's first line, a sentence of the moment's plain facts (copy() picks the key)
const COPY := {
	"claim": "{by} holds {n} of the {need} crowns a claim takes. Should they stand a round, the war is won.",
	"claim_crowns": "{by} holds {n} crowns. Should they stand a round, the war is won.",
	"claim_orders": "{by} has carried out every order of the campaign. Should the claim stand a round, the war is won.",
	"out": "{by} took {land}, the last land {from} held.",
	"out_alone": "{from} has no land left, and is out of the war.",
	"capital": "{by} has marched into {land}, {from_owns} capital.",
	"capital_again": "{by} took {land}, {crown_owns} crown, from {from}.",
	"capital_back": "{by} took {land} back from {from}: {by_owns} own crown.",
	"claim_broken": "{by} broke {from_owns} claim to the war.",
	"claim_lapsed": "{from_owns} claim to the war did not stand.",
	"upset": "{by} took {land} from {from} with {n}, though the odds said otherwise.",
	"walkin": "{from} marched out of {land}, and {by} marched in with {n}.",
	"region": "{by} holds every land of {region}, taken whole from {from}.",
	"held": "{by} held {land} against {from_owns} {n}, though the odds said otherwise.",
	"storm": "No ship crossed between {land} and {to}: the storm stood between {by} and {from}.",
}
const ELSEWHERE := "Elsewhere: "
const CHANGED := "%d lands changed hands in all."
const STOOD := "No other land changed hands." ## (v2.11: "Every other land stood as it was", over a land attacked and held)


# ---------------------------------------------------------------- the picker

## the war's own news prints whoever it touched, every round. The rest only when a commander at the table is in it,
## and not in the round after a page (tools/study/gazette_rate.gd: AI wars on the Known World printed a page in 90% of
## rounds when every walk-in, capital and storm was news; see docs/CHANGELOG.md, v2.9g)
const WAR_NEWS := ["claim", "out", "claim_broken"]


static func moments(facts: Array, storms: Array = [], table: Callable = Callable(), after_page: bool = false) -> Array:
	## every moment of the round a front page could print, the biggest first: {"kind", "rank", "fact"}.
	## A tie goes to the bigger number (n), then to the one that happened first. Facts of other kinds
	## (a land taken plainly, the lead changing hands, a region won from nobody) print nothing.
	var out: Array = []
	var i := 0
	for raw in facts + storms:
		var f: Dictionary = raw
		var kind: String = str(f.get("kind", ""))
		i += 1
		if not RANK.has(kind):
			continue
		if kind == "region" and str(f.get("from", "")) == "":
			continue ## a region won from nobody is the slow work of the opening rounds, not news
		if not kind in ["out", "claim_broken"] and not Story.commander(str(f.get("by", ""))):
			continue ## (a land falling to nobody, or to the neutrals, is no commander's moment)
		if table.is_valid() and not WAR_NEWS.has(kind) and not bool(table.call(str(f.get("by", "")))) and not bool(table.call(str(f.get("from", "")))):
			continue ## (a walk-in, an upset or a storm between two rivals of the table's is theirs, not news)
		if after_page and not WAR_NEWS.has(kind):
			continue ## (the last round printed a page: a smaller moment waits its turn)
		out.append({"kind": kind, "rank": int(RANK[kind]), "n": int(f.get("n", 0)), "at": i, "fact": f})
	out.sort_custom(func(a, b):
		if int(a["rank"]) != int(b["rank"]):
			return int(a["rank"]) > int(b["rank"])
		if int(a["n"]) != int(b["n"]):
			return int(a["n"]) > int(b["n"])
		return int(a["at"]) < int(b["at"]))
	return out


static func pick(facts: Array, storms: Array = [], table: Callable = Callable()) -> Dictionary:
	## the round's biggest moment, or {} for a quiet round
	var all: Array = moments(facts, storms, table)
	return all[0] if not all.is_empty() else {}


static func storms_of(map: Types.MapDef, before: Types.World, events: Array) -> Array:
	## the round's storms that stood between two commanders: a sea crossing it closed whose two ends two different
	## commanders held as the round began (public: the board and the forecast). {"kind": "storm", "region", "by"
	## (one end's commander), "from" (the other's), "land", "to" (its two ends)}: the first such crossing, by name.
	if map == null or before == null:
		return []
	var sky: Array = []
	for e in events:
		if str((e as Dictionary).get("kind", "")) == Types.EVENT_WEATHER:
			sky.append_array((e as Dictionary).get("weather", []))
	return storms_from(map, func(t): return before.get_territory(str(t)).owner if before.get_territory(str(t)) != null else "", sky)


static func storms_from(map: Types.MapDef, owner_of: Callable, sky: Array) -> Array:
	## storms_of, from who held each land as the round began (owner_of: land -> commander) and the round's sky
	var out: Array = []
	for w in sky:
		if str((w as Dictionary).get("kind", "")) != Weather.STORM:
			continue
		var region: String = str((w as Dictionary).get("region", ""))
		var keys: Array = Weather.lanes_of(map).keys()
		keys.sort()
		for k in keys:
			var pair: PackedStringArray = str(k).split("|")
			if pair.size() != 2 or not map.is_adjacent(pair[0], pair[1]):
				continue
			if Weather.region_of(map, pair[0]) != region and Weather.region_of(map, pair[1]) != region:
				continue
			var a: String = str(owner_of.call(pair[0]))
			var b: String = str(owner_of.call(pair[1]))
			if not Story.commander(a) or not Story.commander(b) or a == b:
				continue
			out.append({"kind": "storm", "region": region, "by": a, "from": b, "land": pair[0], "to": pair[1]})
			break
	return out


static func printed_before(history: Array, map: Types.MapDef, table: Callable = Callable()) -> bool:
	## did the round before the last one played print a page? Each round's page from the war's kept story alone
	## (history: its facts, who held what as it began, and the sky, a pure function of the round), the oldest first,
	## so a round's page never depends on anything but the war as the table saw it
	var printed := false
	for i in range(1, history.size() - 1):
		var snap: Dictionary = history[i]
		var own: Dictionary = (history[i - 1] as Dictionary).get("own", {})
		var storms: Array = storms_from(map, func(t): return str(own.get(str(t), "")), Weather.at(map, int(snap.get("round", 0))))
		printed = not moments(snap.get("story", []), storms, table, printed).is_empty()
	return printed


# ---------------------------------------------------------------- the page

static func page(facts: Array, storms: Array, round_n: int, match_seed: int, ctx: Dictionary, changed_hands: int = 0) -> Dictionary:
	## the front page for one round, or {} for a quiet one. `ctx` names things: "name" (pid -> the commander's
	## name), "land" (id -> the land's name), "region" (id -> the region's name), "map" (the map's name),
	## "rounds" (the war's length, 0 for a war to the end), "need" (the crowns a claim takes), "table" (pid -> whether
	## that commander sits at the table: the smaller moments print only when one of theirs is in them; none: all print),
	## "after_page" (the round before printed one: only the war's own news prints).
	## {"kind", "art", "masthead", "dateline", "headline", "lines": [two lines of copy], "land", "region", "place" (named)}
	var table: Callable = ctx.get("table", Callable())
	var printed: Array = moments(facts, storms, table, bool(ctx.get("after_page", false)))
	if printed.is_empty():
		return {}
	var top: Dictionary = printed[0]
	## the second line: the next moment of the round, the smaller ones too in the round after a page
	var all: Array = [top] + moments(facts, storms, table).filter(func(m): return m["fact"] != top["fact"])
	var f: Dictionary = top["fact"]
	var kind: String = str(top["kind"])
	var hkey: String = "claim_orders" if kind == "claim" and str(f.get("how", "")) == "orders" else kind
	var heads: Array = HEADLINES[hkey]
	var rng: RefCounted = Rng.derive_stream(match_seed, round_n, "gazette")
	var said: String = str(heads[rng.rand_index(heads.size())])
	if kind == "capital" and f.has("crown") and str(f["crown"]) != str(f.get("from", "")) and said.contains("{from_owns}"):
		said = "{land} Changes Hands" ## (v2.11: his to lose, and not his capital)
	var head: String = _fill(said, f, ctx)
	var second := ""
	if all.size() > 1:
		## (v2.11: "Elsewhere: You have marched into The Throne", under your own claim, which that march had made)
		var same: bool = str((all[1]["fact"] as Dictionary).get("by", "")) == str(f.get("by", "")) and str(f.get("by", "")) != ""
		second = ("" if same else ELSEWHERE) + copy(all[1]["fact"], ctx)
	elif changed_hands > 1:
		second = CHANGED % changed_hands
	else:
		second = STOOD
	var rounds: int = int(ctx.get("rounds", 0))
	var dateline: String = "Round %d%s  ·  %s" % [round_n, (" of %d" % rounds) if rounds > 0 else "", str(ctx.get("map", ""))]
	var place := ""
	if str(f.get("land", "")) != "":
		place = _fill("{land}", f, ctx)
	elif str(f.get("region", "")) != "":
		place = _fill("{region}", f, ctx)
	return {"kind": kind, "art": hkey, "place": place, "masthead": MASTHEAD, "dateline": dateline, "headline": head,
		"lines": [copy(f, ctx), second], "land": str(f.get("land", "")), "region": str(f.get("region", "")), "round": round_n}


static func copy(f: Dictionary, ctx: Dictionary) -> String:
	## the moment in a sentence of the report's plain facts
	var key: String = str(f.get("kind", ""))
	var by_real: bool = Story.commander(str(f.get("by", "")))
	match key:
		"claim":
			key = "claim_orders" if str(f.get("how", "")) == "orders" else ("claim" if int(f.get("need", 0)) > 0 else "claim_crowns")
		"out":
			key = "out" if by_real and str(f.get("land", "")) != "" else "out_alone"
		"capital":
			## v2.11 (round eleven: "The Throne, Governor Quill's capital", which was Oren's crown and only in Quill's hands)
			if f.has("crown") and str(f["crown"]) != str(f.get("from", "")):
				key = "capital_back" if str(f["crown"]) == str(f.get("by", "")) else "capital_again"
		"claim_broken":
			key = "claim_broken" if by_real else "claim_lapsed"
	return _fill(str(COPY.get(key, "")), f, ctx)


static func _fill(t: String, f: Dictionary, ctx: Dictionary) -> String:
	var name: Callable = ctx.get("name", func(p): return str(p))
	var land: Callable = ctx.get("land", func(x): return str(x))
	var region: Callable = ctx.get("region", func(x): return str(x))
	var by: String = str(name.call(str(f.get("by", "")))) if str(f.get("by", "")) != "" else ""
	var from: String = str(name.call(str(f.get("from", "")))) if str(f.get("from", "")) != "" else ""
	var need: int = int(f.get("need", ctx.get("need", 0)))
	return _to_you(t.format({
		"crown_owns": _owns(str(name.call(str(f["crown"])))) if str(f.get("crown", "")) != "" else "",
		"by": by, "from": from, "by_owns": _owns(by), "from_owns": _owns(from),
		"land": str(land.call(str(f.get("land", "")))), "to": str(land.call(str(f.get("to", "")))),
		"region": str(region.call(str(f.get("region", "")))), "n": str(int(f.get("n", 0))), "need": str(need)}), t.ends_with(".") or t.contains(": "))


const YOU_VERBS := {"has": "have", "holds": "hold", "is": "are", "Is": "Are", "Claims": "Claim", "Quits": "Quit", "Defies": "Defy", "Walks": "Walk", "Master": "Are Master"}

static func _to_you(t: String, sentence: bool) -> String:
	## v2.11 (a posting's player, 22 Dec: "You has marched into Quarry"): the default human seat is called You, and the
	## paper's verbs follow it; in a sentence (the copy, not a headline) it is "you" and "your" past the first word
	for v in YOU_VERBS:
		t = t.replace("You %s " % v, "You %s " % YOU_VERBS[v])
	if sentence:
		for w in ["You", "Your"]:
			t = RegEx.create_from_string("(?<=[a-z,:] )%s\\b" % w).sub(t, w.to_lower(), true)
	return t


static func _owns(nm: String) -> String:
	## "Varek's", "Your" for the default human seat called You (Style.owns, without the UI's preloads)
	if nm.strip_edges().to_lower() == "you":
		return "Your"
	return nm + "'s"


# ---------------------------------------------------------------- the round just played

static func front_page(s: Node, table: Callable = Callable()) -> Dictionary:
	## the session's last round, as the report just told it: {} when it printed nothing. `table` stands in for the
	## session's own seats at the table (a study's AI war)
	if s == null or s.history.is_empty() or s.map == null:
		return {}
	var snap: Dictionary = s.history[-1]
	var facts: Array = snap.get("story", [])
	var storms: Array = storms_of(s.map, s.pre_world, s.events)
	var moved := 0
	## (v2.11: every land under another commander's flag than when the round opened. "No other land changed hands", of a round
	## Eve took The Gate in as well: a land nobody had claimed wasn't counted)
	for t in s.map.territory_ids():
		var now: String = s.world.get_territory(str(t)).owner
		if s.pre_world != null and Story.commander(now) and now != s.pre_world.get_territory(str(t)).owner:
			moved += 1
	var ctx: Dictionary = context(s)
	if table.is_valid():
		ctx["table"] = table
	ctx["after_page"] = printed_before(s.history, s.map, ctx["table"])
	return page(facts, storms, int(snap.get("round", 0)), int(s.match_seed), ctx, moved)


static func context(s: Node) -> Dictionary:
	var m: Types.MapDef = s.map
	var need := 0
	if s.has_method("crowns_needed"):
		need = int(s.crowns_needed())
	return {
		"name": func(p): return s.name_of(str(p)),
		"table": func(p): return str(p) != "" and s.is_human(str(p)),
		"land": func(t): return s.hex_name(str(t)),
		"region": func(r): return str(m.region_names.get(str(r), str(r).capitalize())),
		"map": m.display_name,
		"rounds": 0 if s.conquest() else int(s.rounds_total()),
		"need": need}


const PLATES := {"capital": "capital", "claim": "crowns", "claim_orders": "orders", "held": "held", "upset": "held", "walkin": "walkin", "storm": "storm"}

static func art_path(kind: String) -> String:
	## the accepted engraving for this kind, or "" (the page draws its engraved-rule plate instead)
	for ext in [".webp", ".png"]:
		var p: String = ART_DIR + kind + ext
		if ResourceLoader.exists(p) or FileAccess.file_exists(p):
			return p
	## v2.11 (two players: a box with the land's name in it "looks like missing art"): the war's own paper has engravings of
	## these; the kinds it has none for keep the drawn plate
	var plate: String = str(PLATES.get(kind, ""))
	if plate != "" and ResourceLoader.exists("res://assets/gazette/plate_%s.webp" % plate):
		return "res://assets/gazette/plate_%s.webp" % plate
	return ""
