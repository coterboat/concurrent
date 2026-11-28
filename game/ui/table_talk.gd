## v2.7 the table talks. The stage for what game/core/banter.gd picks: a rival's grudge as his columns
## set out against you, the quarrel two of them have that you overhear, the word one has when another
## falls, a region won, the comeback, the last stand, the war's last round, a claim to the war made or
## broken (rules 24: the round that opens on it says what must be done). Each is a line on a face in
## the roster (or the advisor's), a sound, and a beat or a line in the report (cinema.gd, recap.gd).
## game_screen.gd owns one of these and calls it at the war's moments; nothing here changes the war.
##
## The voice queue's rules stand (Audio.voice): a line the game starts waits its turn and is dropped
## after 5 s, so a grudge never talks over the advisor. One grudge or quarrel a round, and nobody says
## the same words twice in a war (Banter.can_say).
extends Node

const Banter := preload("res://game/core/banter.gd")
const Lines := preload("res://game/core/lines.gd")
const Moments := preload("res://game/ui/moments.gd")
const Session := preload("res://game/core/session.gd")
const Style := preload("res://game/core/style.gd")
const Types := preload("res://engine/types.gd")
const Victory := preload("res://engine/victory.gd")
const Recap := preload("res://game/ui/recap.gd")
const WeatherSaid := preload("res://game/ui/weather_said.gd")

const AFTER_ADVISOR := 3.4 ## seconds after the orders open: the advisor's own word comes first (as a taunt's does)
const AFTER_FALL := 3.6 ## ...after a commander's last words

var gs: Control ## the war table (game_screen.gd)
var session: Node
var banter := Banter.new()
var staged: Array = [] ## every pick put on a face this war, in order (the probes ask): {round, pid, key, to}
var _came_back := {} ## pid -> true: the comeback is told once
var _stand := {} ## pid -> the lands a commander at the table is down to: the advisor says so as the next round opens
var _stood := {} ## pid -> true: the last stand is called once a war
var _warned_region := false ## the advisor has said what a rival's whole region means
var _forecast_round := -1 ## v2.8: the round whose forecast the advisor gave (once a round, whoever plans it)
var _claims_told: Dictionary: ## (kept for a reader of the old name: ask told_claim() instead)
	get:
		return banter.claims_told


func _now() -> int:
	return Banter.round_fought(session)


func _alive() -> bool:
	return is_instance_valid(gs) and not gs.is_queued_for_deletion() and session != null


func _later(secs: float, then: Callable) -> void:
	get_tree().create_timer(secs).timeout.connect(func():
		if _alive():
			then.call())


func _stage(pick: Dictionary, hold: float = 3.4) -> bool:
	## the pick's line on its commander's face in the roster; false when there is no face for it
	var face: Control = gs.roster.faces.get(str(pick.get("pid", "")), null)
	if face == null or not is_instance_valid(face):
		return false
	var to: String = str(pick.get("to", ""))
	## a word for a rival names him ("To Hask: ..."); a word for a commander at the table needs no name
	var to_name: String = Banter.short_name(session, to) if to != "" and not session.is_human(to) else ""
	var n0: int = face.heard.size()
	face.react(str(pick.get("mood", "win")), str(pick["key"]), hold, true, to_name)
	staged.append({"round": _now(), "pid": str(pick["pid"]), "key": str(pick["key"]), "to": to})
	_unspent(face, n0, pick)
	return true


func _unspent(face: Control, n0: int, pick: Dictionary) -> void:
	## a line the voice queue dropped (it waited past its moment) isn't spent: it may be said another time
	_later(float(Audio.STALE_MS) / 1000.0 + 7.0, func():
		if is_instance_valid(face) and not face.heard.slice(n0).has(str(pick["key"])):
			banter.unsay(pick))


func _take(pick: Dictionary, delay: float = 0.0) -> bool:
	## a pick is said (now, or in a moment): it counts as said from here, so nothing else picks it
	if pick.is_empty():
		return false
	banter.spoke(pick, _now())
	if delay <= 0.0:
		_stage(pick)
	else:
		_later(delay, func(): _stage(pick))
	return true


func _advisor(key: String, mood: String, delay: float = 0.0) -> bool:
	## one of the advisor's v2.7 lines, to a table that has a commander at it still
	if session.living_humans().is_empty() or not banter.can_say("advisor", key):
		return false
	banter.note_said("advisor", key)
	var say := func():
		var n0: int = gs.bar.advisor.heard.size()
		gs.bar.advisor.react(mood, key, 3.2)
		staged.append({"round": _now(), "pid": "advisor", "key": key, "to": ""})
		_unspent(gs.bar.advisor, n0, {"voice": "advisor", "key": key})
	if delay <= 0.0:
		say.call()
	else:
		_later(delay, say)
	return true


# ================================================================ the orders open

func last_round() -> bool:
	## the round being told is the one the war ends on
	return Moments.last_round(_now(), session.rounds_total(), session.conquest())


func reveal_key() -> String:
	## the advisor's word as the orders open: the last round has its own
	return "final_reveal" if last_round() and Lines.has("advisor", "final_reveal") else "reveal"


func reveal() -> bool:
	## The orders have opened. On the war's last round the rival who leads has the word; otherwise the
	## one rival with cause who is marching on whoever gave it: a grudge against you, or a quarrel with
	## another rival, who answers. True when somebody will speak (the usual taunt then stays unsaid).
	var pick := {}
	if last_round():
		Audio.sfx("drumroll", -8.0)
		pick = banter.last_round(session)
	if pick.is_empty():
		pick = banter.grudge(session)
	if pick.is_empty():
		pick = banter.weather(session) ## v2.8: a rival's word on the weather over his lands
	if not _take(pick, AFTER_ADVISOR):
		return false
	if pick.has("reply"):
		## he answers once the first has been heard (its words may wait behind the advisor's); a quarrel
		## that never got its turn has no answer, and the answer isn't spent
		var asker: Control = gs.roster.faces.get(str(pick["pid"]), null)
		if asker != null:
			_answer(asker, asker.heard.size(), pick, AFTER_ADVISOR + float(Audio.STALE_MS) / 1000.0 + 4.0)
	return true


# ================================================================ the report's beats

func on_beat(b: Dictionary) -> void:
	if b.has("region_won"):
		_region_won(str(b["region_won"]), str(b.get("region", "")))


func _region_won(pid: String, region: String) -> void:
	## a whole region under one flag (the report's own beat: cinema.gd). Ours: the advisor's word, as
	## the recap used to have it. A rival's: his own, and the first time the advisor says what it means.
	if session.is_human(pid):
		gs._say_once("region", "happy", "region_" + region)
		return
	var pick: Dictionary = banter.region_won(session, pid)
	var spoke: bool = _take(pick)
	if not _warned_region or not spoke:
		## (the advisor comes in as his words end: the voice queue drops a line kept waiting past 5 s, and a
		## region won is said at length: Hask's, laugh and all, runs to 6)
		if _advisor("region_them", "alarm", maxf(0.4, _line_secs(pick) - 1.0) if spoke else 0.0):
			_warned_region = true


func _line_secs(pick: Dictionary) -> float:
	## how long a pick's line holds the floor once it starts: its voice's length, or its reading time (the take
	## is the one just staged: Lines keeps a line's take for the moment)
	if pick.is_empty():
		return 0.0
	var path: String = Lines.voice_path(str(pick["voice"]), str(pick["key"]))
	var st: AudioStream = load(path) if path != "" else null
	return st.get_length() if st != null else Audio.read_secs(Lines.text(str(pick["voice"]), str(pick["key"])))


func revenge(by: String, victim: String) -> bool:
	## A capital has fallen to a rival whose own capital the loser took earlier in this war: he says
	## that, in place of his usual crowing. False when he has no such cause.
	for c in session.capital_log:
		if str(c.get("pid", "")) == by and str(c.get("by", "")) == victim and int(c.get("round", 0)) < _now():
			return _take(banter.revenge(session, by, victim))
	return false


func fallen(gone: String) -> void:
	## A commander is out: after their last words, one of the others has a view (or, when it is you,
	## the rival who finished you)
	var by := ""
	for f in Moments.fallen(session.events):
		if str(f["pid"]) == gone:
			by = str(f["by"])
	_take(banter.on_fallen(session, gone, by), AFTER_FALL)


# ================================================================ the round is over (the recap)

func round_over() -> void:
	banter.take_in(session)
	if session.winner != "":
		return
	_claims()
	var r: int = session.world.round
	## a capital won back: a rival says he said he would; ours, the advisor
	for c in _won_back():
		if session.is_human(str(c["pid"])):
			_advisor("capital_back", "happy")
		else:
			_take(banter.revenge(session, str(c["pid"]), str(c["by"])))
	## the comeback: last at the halfway mark, leading now
	var cb: String = Moments.comeback(session.history, 0 if session.conquest() else session.rounds_total())
	if cb != "" and not _came_back.has(cb):
		_came_back[cb] = true
		Audio.sfx("fanfare_order", -6.0)
		if session.is_human(cb):
			if _advisor("comeback_us", "happy"):
				gs._spoken["leader"] = r ## (his usual word on taking the lead gives way to this one)
		else:
			_take(banter.comeback(session, cb))
			var lc: Dictionary = Moments.lead_change(session.history)
			if session.is_human(str(lc.get("from", ""))) and _advisor("comeback_them", "alarm", 0.4):
				gs._spoken["behind"] = r
	## a region of ours broken (a capital lost this round has had its own, louder word)
	var lost_capital := false
	for c in session.capital_log:
		if int(c.get("round", -1)) == _now() and session.is_human(str(c.get("pid", ""))):
			lost_capital = true
	if not lost_capital:
		for br in Moments.regions_broken(session.pre_world, session.world, session.map):
			if session.is_human(str(br["pid"])) and Moments._real(str(br["by"])) and session.living_humans().has(str(br["pid"])):
				_advisor("region_lost", "alarm")
				break
	## down to the last lands: the advisor says so as the next round opens (planning())
	for pid in session.living_humans():
		var n: int = Moments.last_lands(session.history, str(pid))
		if n > 0 and not _stood.has(pid):
			_stand[pid] = n


func _claims() -> void:
	## A claim to the war made as the round ended (rules 24: a Capital war's crowns, an order done and
	## revealed): the report says it (recap.gd), a rival claimant has his word now, and the next round
	## opens on it (claim_at_hand). A claim broken: a rival's brings the advisor's relief and the
	## claimant's word; ours, the word of the rival who broke it, and the advisor's.
	for e in Moments.claims(session.events):
		var pid: String = str(e.get("playerId", ""))
		if session.is_human(pid):
			Audio.sfx("fanfare_order", -4.0)
		else:
			Audio.sfx("drum_boom", -4.0)
			_take(banter.claim(session, pid, str(e.get("how", ""))))
	var facts: Array = Banter.told_facts(session)
	for e in Moments.claims(session.events, Types.EVENT_CLAIM_BROKEN):
		var pid2: String = str(e.get("playerId", ""))
		banter.tell_broken(pid2, _now()) ## (the report says it whatever the voices manage)
		if session.is_human(pid2):
			var crowed: bool = _take(banter.claim_breaker(session, Moments.breaker(facts, pid2), pid2))
			_advisor("claim_broken_us", "alarm", AFTER_ADVISOR if crowed else 0.0)
		else:
			Audio.sfx("fanfare_order", -6.0)
			var relief: bool = _advisor("claim_broken_them", "happy")
			_take(banter.claim_lost(session, pid2), AFTER_ADVISOR if relief else 0.0)


func claim_at_hand() -> bool:
	## The reinforcement phase has opened on a round with a claim to the war standing: the banner says
	## whose, and what must be done this round, a drum, and the advisor's word. True when it was told:
	## it comes before anything else he might say as the round opens, the last round's word too. Once
	## a claim, for each commander at the table.
	var me: String = session.planner
	if session.world == null or not session.is_human(me) or not session.world.players.has(me):
		return false
	for pid in Victory.claimants(session.world):
		var since: int = (session.world.players[pid] as Types.PlayerState).claim
		if banter.told_claim(me, str(pid), since):
			continue
		banter.tell_claim(me, str(pid), since)
		_stand.erase(me) ## (a last stand on the same round gives way to this)
		var b: Array = claim_banner(str(pid), me)
		gs.phase_banner(str(b[0]), str(b[1]), true)
		Audio.sfx("drumroll", -6.0)
		var how: String = "orders" if Victory.orders_war(session.map) else "crowns"
		var ours: bool = str(pid) == me
		_advisor("claim_%s_%s" % [how, "us" if ours else "them"], "happy" if ours else "alarm")
		return true
	return false


func told_claim(me: String, pid: String, since: int) -> bool:
	## Has the commander at the table `me` been told of pid's claim, the one standing since round `since`
	## (a round opened on it: the banner, the drum, the advisor)? Others who would show the claim ask this,
	## so the table hears it once.
	return banter.told_claim(me, pid, since)


func told_broken(pid: String) -> bool:
	## Was pid's claim told as broken in the round being told (the report's line, and the relief or the
	## breaker's word)?
	return banter.told_broken(pid, _now())


func claim_banner(pid: String, me: String) -> Array:
	## [title, two lines: what stands, and what must be done] for a round that opens on a claim. (Two short
	## lines: the banner is up for two seconds, and an order's words run long.) Each line is a sentence with its
	## full stop: at Large text, wrapped, two lines without them read as one run (v2.7).
	var ours: bool = pid == me ## (another commander at the table, sharing it hot-seat, is a rival here)
	if Victory.orders_war(session.map):
		var o: String = Recap.order_said(Victory.order_of(session.world, pid), session)
		if ours:
			return ["HOLD YOUR ORDERS", "Done, and revealed: %s.\nHold on to the end of this round, and the war is won." % o]
		return ["BREAK THE CLAIM", "%s orders, revealed: %s.\nBreak them this round, or the war is lost." % [Style.owns(Banter.short_name(session, pid)), o]]
	var all: int = (session.crowns().get("crowns", []) as Array).size()
	var held: int = Victory.crowns_held(session.world, pid)
	if ours:
		return ["HOLD THE CROWNS", "Your claim: %d of the %d crowns.\nHold them to the end of this round, and the war is won." % [held, all]]
	return ["BREAK THE CLAIM", "%s holds %d of the %d crowns.\nTake one back this round, or the war is lost." % [Banter.short_name(session, pid), held, all]]


func _won_back() -> Array:
	## [{pid, by, land}]: a commander marched back into a capital lost in an earlier round (to `by`)
	var out: Array = []
	for rt in Moments.retaken(session.events, session.capital_log):
		var by := ""
		for c in session.capital_log:
			if str(c.get("land", "")) == str(rt["land"]) and str(c.get("pid", "")) == str(rt["pid"]) and int(c.get("round", 0)) < _now():
				by = str(c.get("by", ""))
		if by != "":
			out.append({"pid": str(rt["pid"]), "by": by, "land": str(rt["land"])})
	return out


# ================================================================ the war is over

func war_over() -> void:
	## the ending's headline sits under the roster: no more words drawn over it (a line already
	## queued is still heard)
	for f in gs.roster.faces.values():
		if is_instance_valid(f):
			f.bubbles = false
			f.hush()
	gs.bar.advisor.bubbles = false
	gs.bar.advisor.hush()


# ================================================================ a round opens

func planning() -> bool:
	## The reinforcement phase has opened. A commander at the table who is down to their last lands is
	## told so (once a war): the banner, a drum, the advisor. True when he spoke (his usual remark on
	## the standings then waits).
	var pid: String = session.planner
	if not _stand.has(pid) or _stood.has(pid):
		return false
	var n: int = int(_stand[pid])
	_stand.erase(pid)
	_stood[pid] = true
	if not session.world.players.has(pid) or not session.world.players[pid].alive:
		return false
	gs.phase_banner("LAST STAND", "Round %d · %s left · place %d fresh recruits" % [session.world.round, Style.plural(n, "land"), session.income_total()], true)
	Audio.sfx("drum_boom", -3.0)
	return _advisor("last_lands", "alarm")


func forecast() -> bool:
	## v2.8 (rules 25): the reinforcement phase has opened in a war with weather. When next round's sky will
	## touch a commander at the table (a storm on a crossing of his, mud or snow on his lands or at his border),
	## the advisor says what it will do: the forecast plate names where, his voice says what. Once a round, and
	## each kind's words no more often than he has them (two a kind, so twice a war at most). True when he
	## spoke (his remark on the standings then waits).
	if session == null or session.world == null or session.map == null or _forecast_round == session.world.round:
		return false
	for w in WeatherSaid.skies(session.weather_next() if session.has_method("weather_next") else null):
		var key: String = "forecast_" + str(w["kind"])
		if Lines.has("advisor", key) and WeatherSaid.touches_table(session, str(w["kind"]), str(w.get("region", ""))) and _advisor(key, "neutral"):
			_forecast_round = session.world.round
			return true
	return false


func _answer(asker: Control, n0: int, pick: Dictionary, left: float) -> void:
	## the quarrel's answer, once the first line is up (it then waits for its words: it comes in a second before
	## they end, so the voice queue, which drops a line kept waiting past 5 s, never loses it)
	if not is_instance_valid(asker):
		return
	if asker.heard.slice(n0).has(str(pick["key"])):
		_later(maxf(0.5, Audio.voice_left() - 1.0), func(): _stage(pick["reply"]))
	elif left <= 0.0:
		banter.unsay(pick["reply"])
	else:
		_later(0.25, func(): _answer(asker, n0, pick, left - 0.25))

