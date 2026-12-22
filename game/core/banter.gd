## v2.7 rivals who remember: who has a word to say, and which. One war's memory of the table: what
## each commander has already said (nobody repeats himself in a war), the one grudge a round, the
## quarrels already had. It reads the war's story (history[i]["story"] and session.feuds(), from
## engine/story.gd) and picks. A rival speaks of a grudge on the round he marches on the one who gave it:
## what one says is what he does. Where the war's rivals plan by their grudges (a Capital war or Secret
## orders: session.rivals_lean()) it must also be the one his plans leaned on as his orders were sealed
## (session.grudge_of, acting_on() below); in a war for points they plan as v2.6's did, and the march
## alone is the deed. The claim to the war (a
## Capital war's crowns, an order done) has its words here too;
## game/ui/table_talk.gd stages what it picks. No Node, no sound, no autoload, and nothing here
## changes the war: every pick is settled by the war's seed and its round, never by randf().
##
## A pick is {"pid", "voice", "key", "mood"} and, when the words are for someone at the table,
## "to" (their pid); a quarrel carries the "reply" (a pick) the other makes.
extends RefCounted

const Lines := preload("res://game/core/lines.gd")
const Moments := preload("res://game/ui/moments.gd")
const Types := preload("res://engine/types.gd")
const Ai := preload("res://engine/ai.gd")
const Story := preload("res://engine/story.gd")

## the hurts a commander has words for, and the line each gets
const GRUDGE := {"capital": "grudge_capital", "walkin": "grudge_walkin", "region": "grudge_region"}
const WALKIN_ROUNDS := 3 ## a walk-in is worth a word for this many rounds...
const REGION_ROUNDS := 4 ## ...a broken region for this many; a capital for as long as he sits in it
const QUARREL_HEAT := 2.0 ## two rivals have words when one has hurt the other this much (a capital, a broken region, lands)
const QUARREL_EVERY := 2 ## ...and the table hears a quarrel every other round at most
## a feud's heat, for a war whose session keeps no story (engine/story.gd's own numbers)
const HEAT := {"capital": 4.0, "walkin": 1.5, "took": 1.0}
const HEAT_REGION := 1.0
const COOL := 0.8
## a record this lopsided is worth a word of its own at the greeting
## v2.8 (rules 25): a rival's word on the weather over his own lands as the orders open, one rival a kind, the one
## it sounds like: the storm the sailor's, the mud the cavalryman's (his horse), the snow the old marshal's
const WEATHER_VOICE := {"storm": "hask", "mud": "oren", "snow": "varek"}

const SERIES_WARS := 3
const SERIES_LEAD := 2

## v2.7: what the commanders have said, in order (the faces write it, LeaderFace.react): {who, pid, key,
## text, to, t}. The round's report quotes the best of a round (best_quip); a new war's table clears it.
static var quips: Array = []
## how good a line is to quote, by its key (a key not here is never quoted: greetings, claims, chatter)
const QUOTABLE := {"revenge": 10, "finisher": 9, "grudge_capital": 9, "claim_breaker": 9, "capital_took": 8, "claim_crowns": 8,
	"claim_orders": 8, "comeback": 8, "grudge_walkin": 7, "grudge_region": 7, "quarrel": 7, "claim_lost": 7, "retort": 6,
	"capital_lost": 6, "eliminated": 6, "rival_out": 6, "walkin": 5, "region": 5, "last_round": 5, "taunt": 4}


static func quip_said(entry: Dictionary) -> void:
	quips.append(entry)
	while quips.size() > 80:
		quips.pop_front()


static func best_quip(since_ms: int) -> Dictionary:
	## the best line a commander said after since_ms ({} when none worth quoting): the most telling
	## kind, and of those the latest
	var best := {}
	for q in quips:
		var r: int = int(QUOTABLE.get(str(q.get("key", "")), 0))
		if r <= 0 or int(q.get("t", 0)) <= since_ms:
			continue
		if best.is_empty() or r >= int(QUOTABLE.get(str(best.get("key", "")), 0)):
			best = q
	return best


var said := {} ## "voice|key" -> how many times this war
var grudge_round := -99 ## the round the last grudge (or quarrel) was spoken in: one a round
var quarrel_round := -99
var quarrelled := {} ## "a|b" -> true: these two have had their quarrel
var _stories := {} ## round -> its facts, kept here when the session keeps no story
var claims_told := {} ## "commander at the table|claimant|the round the claim was made" -> true: a round opened on it for him
var broken_told := {} ## claimant -> the round his claim was told as broken


# ---------------------------------------------------------------- nobody repeats himself

func can_say(voice: String, key: String) -> bool:
	## he has the line, and words of it he hasn't used in this war (a line with two takes can be said twice)
	return voice != "" and int(said.get(voice + "|" + key, 0)) < Lines.takes(voice, key).size()


func note_said(voice: String, key: String) -> void:
	said[voice + "|" + key] = int(said.get(voice + "|" + key, 0)) + 1


func unsay(pick: Dictionary) -> void:
	## the line never got its turn (the voice queue dropped it): it isn't spent
	var k: String = str(pick.get("voice", "")) + "|" + str(pick.get("key", ""))
	if said.has(k):
		said[k] = maxi(0, int(said[k]) - 1)


# ---------------------------------------------------------------- the table

static func voice_of(s: Node, pid: String) -> String:
	## the voice of a rival's seat ("" for a commander at the table: the advisor speaks for those)
	var seat: Dictionary = s.seat(pid)
	if seat.is_empty() or str(seat.get("kind", "ai")) == "human":
		return ""
	return str(seat.get("portrait", seat.get("ai", "")))


static func rival(s: Node, pid: String) -> bool:
	## a rival still in the war
	return voice_of(s, pid) != "" and s.world != null and s.world.players.has(pid) and s.world.players[pid].alive


static func short_name(s: Node, pid: String) -> String:
	## "Varek" for "Grand Marshal Varek", as the roster has it
	var nm: String = s.name_of(pid)
	return nm.split(" ")[-1] if not s.is_human(pid) and nm.split(" ").size() > 1 else nm


static func round_fought(s: Node) -> int:
	## the round whose battles are being told, or were last told (0 before the first)
	return int(s.history[-1].get("round", 0)) if not s.history.is_empty() else 0


static func marching(sheets: Array, pre: Types.World) -> Dictionary:
	## {commander: {whose land he marches on: true}}, from a round's sealed sheets
	var out := {}
	if pre == null:
		return out
	for d in sheets:
		var pid: String = str(d.get("playerId", ""))
		for pk in d.get("packets", []):
			var ts: Types.TerritoryState = pre.get_territory(str(pk.get("to", "")))
			if ts == null or ts.owner == pid or not Moments._real(ts.owner):
				continue
			if not out.has(pid):
				out[pid] = {}
			out[pid][ts.owner] = true
	return out


static func _pick(seed: int, round_n: int, tag: String, n: int) -> int:
	## one of n, settled by the war and the round (the same war says the same things)
	return 0 if n <= 1 else absi(hash("%d|%d|%s" % [seed, round_n, tag])) % n


# ---------------------------------------------------------------- the story

func take_in(s: Node) -> void:
	## Once a round has resolved: its facts, for a war whose session keeps no story of its own
	if s.history.is_empty() or (s.history[-1] as Dictionary).has("story"):
		return
	var n: int = round_fought(s)
	if n >= 1 and not _stories.has(n):
		_stories[n] = Moments.offences(s.events, s.pre_world, s.map)


static func told_facts(s: Node) -> Array:
	## the facts of the round being told: the session's own story (engine/story.gd), else read off its events
	if not s.history.is_empty() and not (s.history[-1].get("story", []) as Array).is_empty():
		return s.history[-1]["story"]
	return Moments.offences(s.events, s.pre_world, s.map)


func _facts(s: Node) -> Dictionary:
	## round -> its facts: the session's own story (history[i]["story"]) when it keeps one, else what
	## take_in() has gathered
	var out := {}
	for h in s.history:
		if (h as Dictionary).has("story"):
			out[int(h.get("round", 0))] = h["story"]
	return out if not out.is_empty() else _stories


func feuds(s: Node) -> Array:
	## [{"a": the one hurt, "b": the one who did it, "heat", "why": [facts, the newest first, each with
	## its "round"]}], the hottest first, between commanders still in the war: the session's own
	## (engine/story.gd, which the rivals plan by), or the same thing worked out here
	if s.has_method("feuds"):
		return s.feuds()
	var g := {}
	var last: int = round_fought(s)
	var facts: Dictionary = _facts(s)
	var rounds: Array = facts.keys()
	rounds.sort()
	for r in rounds:
		var k: float = pow(COOL, float(last - int(r)))
		for raw in facts[r]:
			var f: Dictionary = raw
			var kind: String = str(f.get("kind", ""))
			var a: String = str(f.get("from", ""))
			var b: String = str(f.get("by", ""))
			if not HEAT.has(kind) or not _alive(s, a) or not _alive(s, b) or a == b:
				continue
			var id: String = a + "|" + b
			if not g.has(id):
				g[id] = {"a": a, "b": b, "heat": 0.0, "why": []}
			g[id]["heat"] = float(g[id]["heat"]) + (float(HEAT[kind]) + (HEAT_REGION if f.has("region") else 0.0)) * k
			var why: Dictionary = f.duplicate()
			why["round"] = int(r)
			(g[id]["why"] as Array).push_front(why)
	var out: Array = g.values()
	out.sort_custom(func(x, y):
		if float(x["heat"]) != float(y["heat"]):
			return float(x["heat"]) > float(y["heat"])
		return str(x["a"]) + str(x["b"]) < str(y["a"]) + str(y["b"]))
	return out


static func _alive(s: Node, pid: String) -> bool:
	return Moments._real(pid) and s.world != null and s.world.players.has(pid) and s.world.players[pid].alive


func has_cause(s: Node, hurt: String, doer: String, kind: String, before_round: int) -> Dictionary:
	## the newest fact of this kind in what `doer` has done to `hurt` before a round ({} when there is none)
	for f in feuds(s):
		if str(f["a"]) != hurt or str(f["b"]) != doer:
			continue
		for w in f.get("why", []):
			if int(w.get("round", 0)) < before_round and _kind(w) == kind:
				return w
	return {}


static func _kind(fact: Dictionary) -> String:
	## the hurt a fact is, as the grudges name them: a land taken that broke a region is "region"
	var k: String = str(fact.get("kind", ""))
	return "region" if k == "took" and fact.has("region") else k


static func _live(fact: Dictionary, hurt: String, doer: String, now: int, pre: Types.World, map: Types.MapDef) -> bool:
	## is the hurt still worth a word as round `now` opens: he still sits in what he took, and it is fresh
	var ts: Types.TerritoryState = pre.get_territory(str(fact.get("land", ""))) if pre != null else null
	if ts == null or ts.owner != doer:
		return false
	var age: int = now - int(fact.get("round", 0))
	match _kind(fact):
		"capital":
			return true
		"walkin":
			return age <= WALKIN_ROUNDS
		"region":
			return age <= REGION_ROUNDS and Moments.region_holder(pre, map, str(fact.get("region", ""))) != hurt
	return false


# ---------------------------------------------------------------- the reveal: a grudge, or a quarrel

func grudge(s: Node) -> Dictionary:
	## As the orders open: the one rival with cause who is marching on the one who gave it. First a
	## grudge against a commander at the table (the hottest feud with a hurt he hasn't named yet), then
	## a quarrel between two rivals. {} when nobody has cause, or the round has had its grudge.
	var now: int = round_fought(s)
	if grudge_round == now or s.rounds_log.is_empty():
		return {}
	var on: Dictionary = marching(s.rounds_log[-1], s.pre_world)
	var all: Array = feuds(s)
	var leant := {} ## rival -> the one his plans leaned toward this round (rules 24), worked out once
	for f in all:
		var a: String = str(f["a"])
		var b: String = str(f["b"])
		if not rival(s, a) or not s.is_human(b) or not (on.get(a, {}) as Dictionary).has(b) or not _leant_on(s, a, b, leant):
			continue
		for w in f.get("why", []):
			var key: String = str(GRUDGE.get(_kind(w), ""))
			if key == "" or int(w.get("round", 0)) >= now or not can_say(voice_of(s, a), key) or not _live(w, a, b, now, s.pre_world, s.map):
				continue
			return {"pid": a, "voice": voice_of(s, a), "key": key, "mood": "alarm", "to": b, "fact": w}
	if now - quarrel_round < QUARREL_EVERY:
		return {}
	for f in all:
		var a2: String = str(f["a"])
		var b2: String = str(f["b"])
		if not rival(s, a2) or not rival(s, b2) or quarrelled.has(a2 + "|" + b2) or not (on.get(a2, {}) as Dictionary).has(b2) or not _leant_on(s, a2, b2, leant):
			continue
		## what he resents must have been seen: this round's hurts are still to be told
		var heat := 0.0
		for w in f.get("why", []):
			if int(w.get("round", 0)) < now:
				heat += (float(HEAT.get(str(w.get("kind", "")), 0.0)) + (HEAT_REGION if w.has("region") else 0.0)) * pow(COOL, float(now - 1 - int(w.get("round", 0))))
		if heat < QUARREL_HEAT or not can_say(voice_of(s, a2), "quarrel"):
			continue
		var out := {"pid": a2, "voice": voice_of(s, a2), "key": "quarrel", "mood": "alarm", "to": b2}
		if can_say(voice_of(s, b2), "retort"):
			out["reply"] = {"pid": b2, "voice": voice_of(s, b2), "key": "retort", "mood": "win", "to": a2}
		return out
	return {}


static func leans(s: Node) -> bool:
	## the war's rivals plan by their grudges (session.rivals_lean(): rules 24, and only in a Capital war or a war
	## of Secret orders), so a grudge he speaks of must be the one he acts on. In a war for points (Standard: the
	## war most tables play) and in an older war the rivals plan by no grudge: there his marching is the deed.
	return s.has_method("rivals_lean") and s.rivals_lean()


func acting_on(s: Node, pid: String) -> String:
	## The rival a commander's plans leaned toward in the round being told: session.grudge_of(pid) as it
	## stood when his orders were sealed (the story up to the round before, the board as the round
	## opened: exactly what session.brain_of() handed Ai.plan). "" when they leaned on nobody, or a
	## posting wrote his round for him. (grudge_of itself reads the war as it is now, a round on.)
	var now: int = round_fought(s)
	if not leans(s) or s.pre_world == null or now < 1 or s.is_human(pid) or not s.pre_world.players.has(pid):
		return ""
	if s.has_method("scenario"):
		var script: Variant = s.scenario().get("script")
		if typeof(script) == TYPE_DICTIONARY:
			var rd: Variant = (script as Dictionary).get(str(now), (script as Dictionary).get(now))
			if typeof(rd) == TYPE_DICTIONARY and (rd as Dictionary).has(pid):
				return ""
	var heat: Dictionary = Story.heat_of((s.felt() if s.has_method("felt") else s.stories()).slice(0, now), pid)
	if heat.is_empty():
		return ""
	var brain: Dictionary = Ai.profile_for(s.ai_of(pid)).duplicate()
	brain["grudge"] = heat
	return str(Ai.aims(s.pre_world, s.map, pid, brain).get("spite_on", ""))


func _leant_on(s: Node, a: String, b: String, memo: Dictionary) -> bool:
	## a's grudge against b is the one he acted on this round (always so in a war whose rivals plan by none)
	if not leans(s):
		return true
	if not memo.has(a):
		memo[a] = acting_on(s, a)
	return str(memo[a]) == b


func spoke(pick: Dictionary, round_n: int) -> void:
	## the pick was staged: it is said, and a grudge or a quarrel is the round's one
	if pick.is_empty():
		return
	note_said(str(pick["voice"]), str(pick["key"]))
	var key: String = str(pick["key"])
	if key.begins_with("grudge_") or key == "quarrel":
		grudge_round = round_n
	if key == "quarrel":
		quarrel_round = round_n
		quarrelled[str(pick["pid"]) + "|" + str(pick.get("to", ""))] = true
		if pick.has("reply"):
			note_said(str(pick["reply"]["voice"]), str(pick["reply"]["key"]))


# ---------------------------------------------------------------- he takes it back

func revenge(s: Node, by: String, from: String) -> Dictionary:
	## A rival has taken a capital from the one who took his own, or marched back into the capital he
	## lost to them: he says so ({} when he has no such cause, or has said it)
	if not rival(s, by) or not can_say(voice_of(s, by), "revenge"):
		return {}
	return {"pid": by, "voice": voice_of(s, by), "key": "revenge", "mood": "win", "to": from}


# ---------------------------------------------------------------- the turns that passed in silence

func region_won(s: Node, pid: String) -> Dictionary:
	if not rival(s, pid) or not can_say(voice_of(s, pid), "region"):
		return {}
	return {"pid": pid, "voice": voice_of(s, pid), "key": "region", "mood": "win"}


func on_fallen(s: Node, gone: String, by: String) -> Dictionary:
	## A commander is out, and somebody has a view. One at the table: the rival who finished them. A
	## rival: the one with the hottest feud with them, else the one who finished them, else whoever the
	## war's seed names.
	if s.is_human(gone):
		if rival(s, by) and can_say(voice_of(s, by), "finisher"):
			return {"pid": by, "voice": voice_of(s, by), "key": "finisher", "mood": "win", "to": gone}
		return {}
	var able: Array = []
	for st in s.seats:
		var pid: String = str(st["id"])
		if pid != gone and rival(s, pid) and can_say(voice_of(s, pid), "rival_out"):
			able.append(pid)
	if able.is_empty():
		return {}
	var who := ""
	for f in feuds_with(s, gone):
		if able.has(f):
			who = f
			break
	if who == "":
		who = by if able.has(by) else str(able[_pick(int(s.match_seed), round_fought(s), "out|" + gone, able.size())])
	return {"pid": who, "voice": voice_of(s, who), "key": "rival_out", "mood": "win"}


func feuds_with(s: Node, pid: String) -> Array:
	## the commanders who have had a feud with this one (either way), the hottest first. A commander
	## who is out has left the session's own list, so this reads the facts where it must.
	var out: Array = []
	if s.has_method("feuds") and s.has_method("stories") and ResourceLoader.exists("res://engine/story.gd"):
		for f in load("res://engine/story.gd").feuds(s.stories()):
			var other: String = str(f["b"]) if str(f["a"]) == pid else (str(f["a"]) if str(f["b"]) == pid else "")
			if other != "" and not out.has(other):
				out.append(other)
		return out
	var heat := {}
	var facts: Dictionary = _facts(s)
	for r in facts.keys():
		for f in facts[r]:
			var a: String = str(f.get("from", ""))
			var b: String = str(f.get("by", ""))
			if HEAT.has(str(f.get("kind", ""))) and (a == pid or b == pid) and a != b:
				var other2: String = b if a == pid else a
				heat[other2] = float(heat.get(other2, 0.0)) + float(HEAT[str(f["kind"])])
	out = heat.keys()
	out.sort_custom(func(x, y): return float(heat[x]) > float(heat[y]) or (float(heat[x]) == float(heat[y]) and str(x) < str(y)))
	return out


func comeback(s: Node, pid: String) -> Dictionary:
	if not rival(s, pid) or not can_say(voice_of(s, pid), "comeback"):
		return {}
	return {"pid": pid, "voice": voice_of(s, pid), "key": "comeback", "mood": "win"}


# ---------------------------------------------------------------- the claim (rules 24: a Capital war, Secret orders)

func claim(s: Node, pid: String, how: String) -> Dictionary:
	## A rival has made his claim to the war (the crowns, or his orders done and revealed): his word to
	## the table, who have one round to break it
	var key: String = "claim_orders" if how == "orders" else "claim_crowns"
	if not rival(s, pid) or not can_say(voice_of(s, pid), key):
		return {}
	return {"pid": pid, "voice": voice_of(s, pid), "key": key, "mood": "win"}


func told_claim(me: String, pid: String, since: int) -> bool:
	## has the commander at the table `me` been told of pid's claim, the one standing since round `since`?
	return claims_told.has("%s|%s|%d" % [me, pid, since])


func tell_claim(me: String, pid: String, since: int) -> void:
	claims_told["%s|%s|%d" % [me, pid, since]] = true


func told_broken(pid: String, round_n: int) -> bool:
	## was pid's claim told as broken in the round being told (round_n)?
	return broken_told.has(pid) and int(broken_told[pid]) == round_n


func tell_broken(pid: String, round_n: int) -> void:
	broken_told[pid] = round_n


func claim_lost(s: Node, pid: String) -> Dictionary:
	## ...and his claim is broken, one round from the war
	if not rival(s, pid) or not can_say(voice_of(s, pid), "claim_lost"):
		return {}
	return {"pid": pid, "voice": voice_of(s, pid), "key": "claim_lost", "mood": "alarm"}


func claim_breaker(s: Node, by: String, from: String) -> Dictionary:
	## A rival has broken the claim of a commander at the table: he tells them so
	if not rival(s, by) or not s.is_human(from) or not can_say(voice_of(s, by), "claim_breaker"):
		return {}
	return {"pid": by, "voice": voice_of(s, by), "key": "claim_breaker", "mood": "win", "to": from}


func last_round(s: Node) -> Dictionary:
	## The war's last orders open: the rival who leads has the word, else the best placed of them
	if s.history.is_empty():
		return {}
	var score: Dictionary = s.history[-2].get("score", {}) if s.history.size() >= 2 else s.history[-1].get("score", {})
	var best := ""
	for st in s.seats:
		var pid: String = str(st["id"])
		if not rival(s, pid) or not can_say(voice_of(s, pid), "last_round"):
			continue
		if best == "" or int(score.get(pid, 0)) > int(score.get(best, 0)):
			best = pid
	if best == "":
		return {}
	return {"pid": best, "voice": voice_of(s, best), "key": "last_round", "mood": "alarm"}


# ---------------------------------------------------------------- the weather (v2.8)

func weather(s: Node) -> Dictionary:
	## The orders have opened under weather (the round's Weather event): the rival whose voice has this kind's word
	## (WEATHER_VOICE) and who held land in the region under it as the round began says it, once a war.
	var w0: Types.World = s.pre_world if s.pre_world != null else s.world
	if w0 == null or s.map == null:
		return {}
	for e in s.events:
		if str(e.get("kind", "")) != Types.EVENT_WEATHER:
			continue
		for w in e.get("weather", []):
			var kind: String = str((w as Dictionary).get("kind", ""))
			var region: String = str((w as Dictionary).get("region", ""))
			var key: String = "weather_" + kind
			for st in s.seats:
				var pid: String = str(st["id"])
				var voice: String = voice_of(s, pid)
				if voice != str(WEATHER_VOICE.get(kind, "")) or not rival(s, pid) or not can_say(voice, key):
					continue
				for t in s.map.territory_ids():
					var td: Types.TerritoryDef = s.map.get_territory(t)
					if td != null and td.region == region and w0.get_territory(t).owner == pid:
						return {"pid": pid, "voice": voice, "key": key, "mood": "alarm"}
	return {}


# ---------------------------------------------------------------- a greeting that knows the last war

static var career_path := "res://game/core/career.gd" ## the service record (a test points this at its own)
static var versus_hook := Callable() ## a probe stands in a record here: ai_id -> {wars, won, lost, last}


static func versus(ai_id: String) -> Dictionary:
	## The commander's record against a rival, from the service record: {wars, won, lost, last}
	## (Career.versus: docs/V27_PLAN.md, contract 3). {} when the game has no record yet, or they have
	## never met: he gives a first meeting's greeting.
	if versus_hook.is_valid():
		return versus_hook.call(ai_id)
	if ai_id == "" or not ResourceLoader.exists(career_path):
		return {}
	var career: Variant = load(career_path)
	if not (career is Script):
		return {}
	for m in (career as Script).get_script_method_list():
		if str(m.get("name", "")) == "versus":
			var v: Variant = career.versus(ai_id)
			return v if typeof(v) == TYPE_DICTIONARY else {}
	return {}


static func greeting_key(voice: String, versus: Dictionary) -> String:
	## Which greeting a rival gives a commander he has met before, by their record (Career.versus:
	## {wars, won, lost, last}, the commander's own wins and losses against him).
	##   greet_victor: he won the last one      greet_beaten: he lost it
	##   greet_ahead / greet_behind: the score between them is lopsided (SERIES_LEAD or more, over
	##   SERIES_WARS or more), said every other meeting so the last war still gets its word
	## A first meeting, or a line he doesn't have, keeps "greet".
	var wars: int = int(versus.get("wars", 0))
	if wars <= 0:
		return "greet"
	var his_lead: int = int(versus.get("lost", 0)) - int(versus.get("won", 0))
	var key := "greet"
	match str(versus.get("last", "")):
		"lost":
			key = "greet_victor"
		"won":
			key = "greet_beaten"
	if wars >= SERIES_WARS and absi(his_lead) >= SERIES_LEAD and (wars % 2 == 1 or key == "greet"):
		key = "greet_ahead" if his_lead > 0 else "greet_behind"
	return key if Lines.has(voice, key) else "greet"


static func versus_said(versus: Dictionary) -> String:
	## the record in a few words, for the card under the name ("" at a first meeting)
	var wars: int = int(versus.get("wars", 0))
	if wars <= 0:
		return ""
	var won: int = int(versus.get("won", 0))
	var lost: int = int(versus.get("lost", 0))
	if wars == 1:
		return "Met once before: %s." % ("you won" if won == 1 else ("you lost" if lost == 1 else "neither of you won"))
	return "%d wars between you: you won %d, lost %d." % [wars, won, lost]
