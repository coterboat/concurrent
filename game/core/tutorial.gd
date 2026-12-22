## v2.7 the tutorial is a designed war (the first lane, docs/v27/first.md). The fresh-eyes walk of Dad's first
## hour (25 Nov 2026) found the old one a live war he could lose badly: his capital fell in round 1, Oren won
## holding 80%, and the game's one idea (everyone moves at once, and the men you send leave home empty)
## arrived as a tail clause and as a "Walk-in:" in a report it hadn't taught.
##
## Now the same position every time, and its first two rounds staged so that idea lands twice:
## - round 1, his triumph: Oren marches out of Ridge onto Beacon (scenario.script), the advisor points at
##   what that leaves, and his column from The Gate walks into Ridge;
## - round 2, his danger: Ridge borders Oren on two sides, the advisor invites the strike on Oren's capital,
##   and if the sheet sends everyone from Ridge the seal stops him, once, and shows him the minus. Oren's
##   staged attack from Beacon then breaks on a Ridge that kept its men, or walks into one that didn't.
## After that Oren plays as the easy commander he is. Through the whole tutorial the advisor won't let a
## sheet that hands over the capital be sealed without saying so. The lessons come one idea a round, in
## the order he needs them, naming the lands on his own board, and the board's marks arrive with them.
## Nothing here changes an outcome: the war is an ordinary war on a fixed start (contract 1, the rules lane).
extends RefCounted

const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Income := preload("res://engine/income.gd")
const Maneuver := preload("res://engine/maneuver.gd")
const Session := preload("res://game/core/session.gd")
const BoardFacts := preload("res://game/core/board_facts.gd")
const Style := preload("res://game/core/style.gd")
const Combat := preload("res://engine/combat.gd")

const ID := "tutorial"
const MAP := "res://maps/knife7.json"
const SEED := 1831 ## the same war every time: the staged rounds, and the dice in them (tools/tutorial_study.gd mode=pick chose it)
const ROUNDS := 5
const SAFE := 0.25 ## the mend keeps enough that a rival's best punch would take the land no more often than this
const ME := "red"
const OREN := "blue"

## The Isthmus: we hold the south shore's Harbor (the capital) and Docks, and The Gate, the choke; Oren holds
## Ridge and Mill (his capital) on the north shore; locals hold Beacon and Quarry, and never march.
const START := {
	"lands": {
		"harbor": {"owner": "red", "armies": 2, "garrison": 1},
		"docks": {"owner": "red", "armies": 2, "garrison": 1},
		"gate": {"owner": "red", "armies": 6, "garrison": 1}, ## (6: nine march on Ridge in round 1, and a lone man holds off nine about once in 400 wars, his Fortune and all)
		"ridge": {"owner": "blue", "armies": 3, "garrison": 1},
		"mill": {"owner": "blue", "armies": 2, "garrison": 1},
		"beacon": {"owner": "neutral", "armies": 1},
		"quarry": {"owner": "neutral", "armies": 3},
	},
	"capitals": {"red": "harbor", "blue": "mill"},
}

## Oren's staged sheets (contract 1's scenario.script; "n" 99 is everyone who can march). Round 1 he empties
## Ridge on Beacon; round 2 he throws Beacon's men at Ridge. What can't be made legal is dropped.
const SCRIPT := {
	"1": {"blue": {"place": {"ridge": 2, "mill": 2}, "attacks": [{"from": "ridge", "to": "beacon", "n": 99}]}},
	"2": {"blue": {"place": {"beacon": 1, "mill": 1}, "attacks": [{"from": "beacon", "to": "ridge", "n": 99}]}},
}

const HELD := "tutorial_held" ## on the session: the round the stop's mend held a land (its lesson says so)
const TAUGHT := "tutorial_stopped" ## on the game screen: the walk-in's one stop has been made
const SAID := "tutorial_said" ## ...and the lands named this turn: {turn, lands}


static func config(name: String) -> Dictionary:
	return {
		"map": MAP,
		"seats": [
			{"id": ME, "name": name, "kind": "human", "ai": "", "portrait": "player"},
			{"id": OREN, "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"},
		],
		"length": "standard",
		"battle": "volleys",
		"tutorial": true,
		"timer": 0,
		"seed": SEED,
		"scenario": {"id": ID, "rounds": ROUNDS, "start": START.duplicate(true), "script": SCRIPT.duplicate(true)},
	}


static func on(s: Node) -> bool:
	return s != null and s.world != null and bool(s.config.get("tutorial", false))


static func staged(s: Node) -> bool:
	## the designed war (a tutorial saved before v2.7 was dealt at random, and keeps its old lessons)
	if not on(s):
		return false
	var sc: Variant = s.config.get("scenario")
	return typeof(sc) == TYPE_DICTIONARY and str((sc as Dictionary).get("id", "")) == ID


static func says_dug_in(s: Node) -> bool:
	## whether the round's report may say "dug in": the men who dig in are round 3's lesson (t-r3a), so the designed
	## war's first two reports leave it out (the pre-walk of 26 Nov: round 1 ended on "4 held lands dug in deeper").
	## Any other war says it
	return not staged(s) or s.rounds_log.size() >= 3


static func dug_in_taught(s: Node) -> bool:
	## B-022: whether the advisor's own counsel may say "dug in" while orders are written: from round 3, whose
	## lesson (t-r3a) teaches it. v2.9.1 made his threat line say a land's men as its token draws them ("1 and 1 dug
	## in"), and in the designed war's rounds 1 and 2 that named a thing he hadn't been taught. Any other war says it
	return not staged(s) or int(s.world.round) >= 3


static func marks(s: Node) -> Dictionary:
	## which of the board's marks the lessons have introduced so far ({} in any other war: all of them).
	## The number, the shield, the crown and the recruits' +N come with round 1; the sword plate (what Oren
	## could bring) with round 2's lesson; the ≤ (the most an enemy land could hold) with round 4's
	if not staged(s):
		return {}
	var r: int = s.world.round
	return {"threat": r >= 2, "ceiling": r >= 4}


# ---------------------------------------------------------------- the lessons

static func lesson(s: Node) -> Dictionary:
	## the lesson for this moment of the designed war ({} when the war has gone off the page: the advisor's
	## own advice speaks then)
	if not staged(s):
		return {}
	var r: int = s.world.round
	var placing: bool = s.plan_step == "reinforce"
	var left: int = s.placeable_left()
	if s.is_last_round():
		if placing and left > 0:
			return _item("t-last", "Final round. Score is lands plus region bonuses, counted when it resolves: men left standing count for nothing. Place them, then take what land you can, and keep enough at home to hold what you have.", "alarmed", "final", [])
		if not placing:
			return _item("t-last", "Final round. Take what land you can, and keep enough at home to hold what you have: only land counts when it resolves.", "alarmed", "final", [])
	match r:
		1:
			return _round1(s, placing, left)
		2:
			return _round2(s, placing, left)
		3:
			if placing and left > 0:
				return _item("t-r3a", "See the shield beside each number: the men dug in there. Each round we hold a land, one more digs in. They never march, so a land with a shield can send every other man and still stand.", "neutral", "dug_in", [])
			if placing:
				return _placed()
			## (v2.11: "The lit star beside your name", to a player who had spent it in round 1 and had three dark ones)
			var lit: bool = s.world.players.has(ME) and int(s.world.players[ME].fortune) > 0
			return _item("t-r3b", ("The lit star beside your name, top right, is Fortune's favour. Once a battle, when an exchange goes badly for you, you may have it thrown again. Spend it while the battle can still be won." if lit
				else "The stars beside your name, top right, are Fortune's favours, and yours is spent: it threw an exchange again for you. When the dice have cost you enough, another lights. Spend it while the battle can still be won."), "neutral", "", [])
		4:
			if placing and left > 0:
				return _item("t-r4a", "The ≤ beside an enemy land is the most it could hold once Oren places his recruits: what your attack might meet.", "neutral", "", [])
			if placing:
				return _placed()
			return _item("t-r4b", "Surge: after ordering an attack, drag on from the land you're attacking to the next one. If the attack wins, the men who took it push on, after every other battle.", "neutral", "surge", [])
	return {}


static func _round1(s: Node, placing: bool, left: int) -> Dictionary:
	var w: Types.World = s.world
	if w.get_territory("gate").owner != ME or w.get_territory("ridge").owner != OREN:
		return {}
	if placing:
		if left <= 0:
			return _placed()
		var cap: int = s.place_cap("gate")
		if s.placed_on("gate") < cap:
			return _item("t-r1a", "Welcome, Commander. Red is ours, blue is Oren's. The most points after five rounds wins, and each land is a point. Every round starts with recruits. The Gate can take %d: click it to put them there." % cap, "neutral", "reinforce", ["gate"])
		return _item("t-r1a3", "The Gate is full: a land takes one recruit a round, plus one for each land of ours beside it. Put the last %s on Harbor or Docks." % ("one" if left == 1 else str(left)), "neutral", "", ["harbor", "docks"])
	if _sent_into(s, "ridge") <= 0 and adopted(s) and not s.sheet().packets.is_empty():
		## v2.9.1 (round 8, F5: the advisor's plan sent everyone into Quarry, then this said "Strike Ridge" with the
		## three left, at 28%): once the plan is on the sheet, the words follow it, and the lesson is what to watch
		return _item("t-r1p", "The advisor's plan is on your sheet: %s, and The Gate keeps %d. Every order happens at once: Oren has his eye on Beacon, and when his men march on it, Ridge is left with one. Watch what he leaves open. Press SEAL." % [sheet_said(s), s.projected_world().get_territory("gate").held()], "neutral", "attack_hint", ["ridge", "beacon"])
	if _sent_into(s, "ridge") <= 0:
		return _item("t-r1b", "Now the heart of the game: every order happens at once. Oren has his eye on Beacon, where the locals hold out. When his men march on it, Ridge is left with one. Strike Ridge: click The Gate, then Ridge.", "neutral", "attack_hint", ["ridge", "beacon"])
	var keeps: int = s.projected_world().get_territory("gate").held()
	return _item("t-r1c", "Every man you send leaves home: The Gate keeps %d. That will do here: if Oren's men in Ridge march on it, our column meets them on the road, and Quarry's locals never march. Press SEAL." % keeps, "pleased", "", ["gate"])


static func _round2(s: Node, placing: bool, left: int) -> Dictionary:
	var w: Types.World = s.world
	if w.get_territory("ridge").owner != ME:
		return {} ## the walk-in didn't happen: the advisor's own advice
	if placing:
		if left <= 0:
			return _placed()
		var cap: int = s.place_cap("ridge")
		if s.placed_on("ridge") < cap:
			var th: Dictionary = BoardFacts.threat_on(w, s.map, ME, "ridge")
			var could: String = (" He could bring up to %d against it." % int(th["max"])) if not th.is_empty() else ""
			return _item("t-r2a", "Ridge faces Oren on two sides now, Beacon and Mill.%s Ridge can take %d recruits (one, plus one for The Gate beside it): put them there." % [could, cap], "neutral", "reinforce", ["ridge"])
		return _item("t-r2a3", "Ridge is full. The other %s can go on any land of ours." % Style.plural(left, "recruit"), "neutral", "", [])
	var cap_o: String = MapLib.capital_of(w, s.map, OREN)
	if _sent_from(s, "ridge") <= 0:
		if int(s.get_meta(HELD, -1)) == w.round:
			return _item("t-r2e", "Ridge keeps all %d, and Mill can wait. Press SEAL." % s.projected_world().get_territory("ridge").held(), "pleased", "", ["ridge"])
		if adopted(s):
			## v2.9.1 (F5: "the advisor said Hold this round; the tutorial said Strike Mill... at 17%"): the plan is taken
			return _item("t-r2p", "The advisor's plan is on your sheet: %s. Ridge keeps all %d, and Mill can wait. Press SEAL." % [sheet_said(s), s.projected_world().get_territory("ridge").held()], "pleased", "", ["ridge"])
		if cap_o == "mill" and w.get_territory("mill").owner == OREN:
			## v2.11 (a newcomer told "strike it if you like", who did, was stopped at the seal for it, sealed, and lost Ridge):
			## the price is said with the offer
			var spare: int = mill_spare(s)
			return _item("t-r2b", "Mill, under the crown, is Oren's capital, beside Ridge. " + (("You can strike it: click Ridge, then Mill, and send no more than %d, so that Ridge stands against Beacon." % spare) if spare > 0
				else "Taking it needs nearly every man in Ridge, and Oren could walk in from Beacon behind them. Hold this round: press SEAL. (Or dare it: click Ridge, then Mill.)"), "neutral", "", ["mill", "ridge"])
		return {}
	for o in open_lands(s):
		if str(o["land"]) == "ridge":
			return _item("t-r2d", "Press SEAL when you're ready.", "neutral", "", [])
	return _item("t-r2c", "Ridge keeps %d, enough to make Oren's attack a long shot. Press SEAL." % s.projected_world().get_territory("ridge").held(), "pleased", "", ["ridge"])


static func mill_spare(s: Node) -> int:
	## how many of Ridge's men could strike Mill with a fair chance and leave Ridge safe from Beacon (0: not enough)
	var home: int = s.projected_world().get_territory("ridge").held()
	var th: Dictionary = BoardFacts.threat_on(s.world, s.map, ME, "ridge", {"mill": true})
	var keep := 1
	while not th.is_empty() and keep < home and Combat.capture_rate(int(th["max"]), keep, s.map.battle, MapLib.defender_bonus(s.world, s.map, "ridge")) > SAFE:
		keep += 1
	var room: int = mini(home - keep, s.max_send("ridge"))
	var d: int = maxi(1, s.world.get_territory("mill").held())
	return room if room >= 2 and Combat.capture_rate(room, d, s.map.battle, MapLib.defender_bonus(s.world, s.map, "mill")) >= 0.5 else 0


static func adopted(s: Node) -> bool:
	## the advisor's plan was put on the sheet this round (Counsel.adopt)
	return int(s.get_meta("counsel_adopted", -1)) == int(s.world.round)


static func sheet_said(s: Node) -> String:
	## "6 march on Quarry", "6 march on Quarry and 2 on Beacon", "no attack this round": the sheet's attacks
	var by_to := {}
	var order: Array = []
	for raw in s.sheet().packets:
		var p: Types.Packet = raw
		if not by_to.has(p.to_id):
			order.append(p.to_id)
		by_to[p.to_id] = int(by_to.get(p.to_id, 0)) + p.strength
	if order.is_empty():
		return "no attack this round"
	var bits: Array = []
	for i in order.size():
		bits.append(("%d march on %s" if i == 0 else "%d on %s") % [int(by_to[order[i]]), s.hex_name(str(order[i]))])
	return " and ".join(PackedStringArray(bits))


static func _placed() -> Dictionary:
	return _item("t-placed", "All placed. Press ORDERS on the dial.", "pleased", "", [])


static func _item(key: String, text: String, mood: String, voice: String, focus: Array) -> Dictionary:
	return {"key": key, "text": text, "mood": mood, "voice": voice, "focus": focus, "rank": 150}


static func _sent_into(s: Node, land: String) -> int:
	var n := 0
	for raw in s.sheet().packets:
		if (raw as Types.Packet).to_id == land:
			n += (raw as Types.Packet).strength
	return n


static func _sent_from(s: Node, land: String) -> int:
	var n := 0
	for raw in s.sheet().packets:
		if (raw as Types.Packet).from_id == land:
			n += (raw as Types.Packet).strength
	return n


# ---------------------------------------------------------------- the regroup's words

static func march_item(s: Node) -> Dictionary:
	## the regroup in the designed war: what just happened, if it was the walk-in, and the one march worth
	## making, by name ({} in any other war: the bar's own words)
	if not staged(s) or s.phase != Session.Phase.MANEUVER:
		return {}
	var lead := ""
	if s.rounds_log.size() == 1 and s.world.get_territory("ridge").owner == ME:
		lead = "That was a walk-in: Oren marched out of Ridge, and we marched into what he left. "
		## v2.9.1 (round 8, F3/F10): a walk-in is a land nobody stood in. Oren's garrison stays when he marches, so
		## the fight is told as one ("4 became 1" on the field, and "Walk-in" in the report, read as two stories)
		var stood := 0
		for e in s.events:
			if str(e.get("kind", "")) == Types.EVENT_INVASION and str(e.get("to", "")) == "ridge" and str(e.get("attackerId", "")) == ME:
				stood = int(e.get("defenderSize", 0))
		if stood > 0:
			lead = "That was the open door: Oren marched out of Ridge and left %s, and our column took it. " % ("only its garrison" if stood == 1 else "only %d men" % stood)
	var pick: Array = march_pick(s)
	var how := "Nobody needs to march this time: press MARCH."
	if pick.is_empty() and not s.my_moves().is_empty():
		how = "That is the march worth making: press MARCH." ## v2.11 ("Nobody needs to march" over the two he had just drawn)
	elif not pick.is_empty():
		how = ("Good. One more could follow: drag from %s to %s, or press MARCH." if not s.my_moves().is_empty() else "Drag from %s to %s, toward Oren, then press MARCH.") % [s.hex_name(str(pick[0])), s.hex_name(str(pick[1]))]
	return _item("t-march", lead + "After every round's battles comes the regroup: men may march one land, between our own lands. " + how, "pleased" if lead != "" else "neutral", "maneuver", pick)


static func march_pick(s: Node) -> Array:
	## [from, to]: the march that brings the most men nearest Oren (onto a land that borders him, else onto
	## one beside such a land), or [] when none does
	var pid: String = s.planner
	var mine: Array = Array(MapLib.player_territory_ids(s.world, pid))
	var front := {}
	for t in mine:
		for n in MapLib.neighbors(s.map, str(t)):
			if s.world.get_territory(n).owner == OREN:
				front[str(t)] = true
	var best: Array = []
	var best_score := 0
	for f in mine:
		var men: int = s.can_move_from(str(f))
		if men < 1 or front.has(str(f)):
			continue
		for t in MapLib.neighbors(s.map, str(f)):
			if s.world.get_territory(t).owner != pid:
				continue
			var near := 0
			if front.has(t):
				near = 2
			else:
				for n2 in MapLib.neighbors(s.map, t):
					if front.has(n2):
						near = 1
			var score: int = near * 100 + men
			if near > 0 and score > best_score:
				best_score = score
				best = [str(f), t]
	return best


# ---------------------------------------------------------------- the seal's guard

static func open_lands(s: Node) -> Array:
	## the lands the sheet marches out of and leaves for a rival to take: [{land, left, sent, by, from, froms, max,
	## keep, capital}], the capital first, then the widest gap. A rival counts from a neighbour the sheet isn't
	## marching on (a column it meets on the border can't walk in), with everyone he could march from his lands
	## beside it plus the most he could place there (BoardFacts.threat_on's punch).
	## v2.9.1 (round 8, F4: "a ringed land is one it leaves open", and no ring, and no stop, as the last round's plan
	## left Ridge 3 against Mill's 5 to 8): the lands are BoardFacts.walk_ins', the one definition the plan's rings,
	## the open doors and the seal's warning share (it was a capture chance over a quarter, from one neighbour's
	## men alone). `keep`: the fewest who'd leave it no longer open and make his attack a long shot (SAFE)
	var out: Array = []
	if s == null or s.world == null or s.phase != Session.Phase.PLANNING:
		return out
	for o in BoardFacts.walk_ins(s.projected_world(), s.map, s.planner, s.sheet()):
		var mx: int = int(o["max"])
		var bonus: int = MapLib.defender_bonus(s.world, s.map, str(o["land"]))
		var keep: int = maxi(1, mx)
		while keep < 99 and Combat.capture_rate(mx, keep, s.map.battle, bonus) > SAFE:
			keep += 1
		out.append({"land": str(o["land"]), "left": int(o["left"]), "sent": int(o["marched"]), "by": str(o["by"]), "from": str(o["from"]),
			"froms": o.get("froms", [str(o["from"])]), "max": mx, "keep": keep, "capital": bool(o["capital"])})
	return out


static func to_stop(gs: Control) -> Dictionary:
	## the land the seal should stop for, if any: the walk-in, whenever a sheet leaves one (v2.9.1: every
	## round), and the capital, every time it's left for the taking; each named once a turn
	var s: Node = gs.session
	if not on(s) or s.phase != Session.Phase.PLANNING:
		return {}
	var open: Array = open_lands(s)
	if open.is_empty():
		return {}
	var turn: String = "%d|%s" % [s.world.round, s.planner]
	var said: Dictionary = gs.get_meta(SAID, {})
	if str(said.get("turn", "")) != turn:
		said = {"turn": turn, "lands": {}}
	## v2.9.1 (round 8, F4: round 4's plan left Ridge 3 against Mill and the stop caught it; round 5's left it 3
	## against 8 and nothing came, because the stop came once a tutorial): every turn, as the war's own warning does
	## (seal_warning.gd stands aside in a tutorial war for this one), each land named once a turn
	for o in open:
		if (said["lands"] as Dictionary).has(o["land"]):
			continue
		return o
	return {}


static func stop(gs: Control) -> bool:
	## game_screen.gd's _seal asks this first. True: the seal waits while the advisor shows what the sheet
	## hands Oren. "Keep N in Ridge" mends the sheet and goes back to it; "Seal anyway" seals; Esc goes back
	var o: Dictionary = to_stop(gs)
	if o.is_empty():
		return false
	var s: Node = gs.session
	var turn: String = "%d|%s" % [s.world.round, s.planner]
	var said: Dictionary = gs.get_meta(SAID, {})
	if str(said.get("turn", "")) != turn:
		said = {"turn": turn, "lands": {}}
	for x in open_lands(s):
		said["lands"][x["land"]] = true
	gs.set_meta(SAID, said)
	gs.set_meta(TAUGHT, true)
	## the war lane's walk-in warning (seal_warning.gd) names these no more this turn: one stop, not two
	var theirs: Dictionary = gs.get_meta("walkin_said", {})
	if str(theirs.get("turn", "")) != turn:
		theirs = {"turn": turn, "lands": {}}
	for k in (said["lands"] as Dictionary).keys():
		theirs["lands"][k] = true
	gs.set_meta("walkin_said", theirs)
	_show(gs, o)
	return true


static func words(s: Node, o: Dictionary) -> Array:
	## [title, body, the button that mends it] for the stop
	var land: String = s.hex_name(str(o["land"]))
	var who: String = s.name_of(str(o["by"]))
	var from: String = BoardFacts.froms_said(o.get("froms", [str(o["from"])]), s.hex_name) ## v2.9.1 (F6): every land the "up to" counts
	var left: int = int(o["left"])
	var title: String
	var body: String
	if bool(o["capital"]):
		title = "%s is our capital" % land
		body = "This sheet leaves %s with %d, and %s could bring up to %d from %s, beside it. Lose it and its two recruits a round go with it." % [land, left, who, int(o["max"]), from]
	else:
		title = "%s would keep %d" % [land, left]
		body = "Every man you send leaves %s. %s could bring up to %d from %s, beside it, and his orders happen at the same moment as yours: %s." % [land, who, int(o["max"]), from, "one man won't stop him" if left <= 1 else "%d may not stop him" % left]
	var mend: String = ("Keep %d in %s" % [int(o["keep"]), land]) if mend_sends(s, o) else ("Hold %s" % land)
	return [title, body, mend]


static func mend_sends(s: Node, o: Dictionary) -> bool:
	## once the land keeps enough, would what's left still be worth sending? (two men or more, and better
	## than a long shot at the first land they march on); else the mend holds the land
	var room: int = int(o["left"]) + int(o["sent"]) - int(o["keep"])
	if room < 2:
		return false
	for raw in s.sheet().packets:
		var p: Types.Packet = raw
		if p.from_id == str(o["land"]):
			var d: int = s.world.get_territory(p.to_id).held()
			return d <= 0 or Combat.capture_rate(room, d, s.map.battle, MapLib.defender_bonus(s.world, s.map, p.to_id)) >= 0.2
	return false


static func mend(s: Node, o: Dictionary) -> void:
	## the stop's first button: the land keeps enough, and sends the rest only if they're worth sending
	if mend_sends(s, o):
		hold(s, str(o["land"]), int(o["keep"]))
	else:
		hold(s, str(o["land"]), 999)
		s.set_meta(HELD, s.world.round)


static func hold(s: Node, land: String, keep: int) -> void:
	## cut the sheet's columns from `land` (the last ordered first) until it keeps `keep`, or none go
	var guard := 0
	while guard < 50:
		guard += 1
		var left: int = s.projected_world().get_territory(land).held()
		if left >= keep:
			return
		var idx := -1
		for i in range(s.sheet().packets.size() - 1, -1, -1):
			if (s.sheet().packets[i] as Types.Packet).from_id == land:
				idx = i
				break
		if idx < 0:
			return
		var p: Types.Packet = s.sheet().packets[idx]
		if p.strength - (keep - left) >= 1:
			s.set_packet_strength(idx, p.strength - (keep - left))
		else:
			s.remove_packet(idx)


static func _show(gs: Control, o: Dictionary) -> void:
	var s: Node = gs.session
	var land: String = str(o["land"])
	var from: String = str(o["from"])
	var board: Control = gs.board
	var said: Array = words(s, o)
	## on the map: the land ringed, the rest standing back, the minus over it, and his column coming in
	board.dimmed = {}
	for t in s.world.territories.keys():
		if str(t) != land and str(t) != from:
			board.dimmed[str(t)] = true
	board.battle = {land: true}
	board.selected = ""
	## v2.9.1 (round 8, shot 114: Oren's possible column drawn as a solid arrow with a roundel "3", as an order he had
	## given): a "could" has the open doors' look, faint, dashed, "up to N?", never an order's
	board.doors = [{"land": land, "from": from, "by": str(o["by"]), "max": int(o["max"]), "left": int(o["left"])}]
	board.focus_on([land, from])
	board.refresh()
	board.pulse_token(land, 1.6)
	board.float_text(land, "−%d" % int(o["sent"]), Style.CRIMSON.lightened(0.3), 3.2, 34)
	gs.land_card.show_for("")
	gs.order_card.visible = false
	gs._clear_banner()
	gs._say_once("vacate_warn", "alarm", "vacate")
	var root := Control.new()
	root.name = "TutorialStop"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP ## the sheet waits: mend it, seal it, or go back
	root.set_meta("planning", true)
	root.set_meta("tutorial_stop", land)
	gs.add_child(root)
	if gs._modal != null and is_instance_valid(gs._modal):
		gs._modal.queue_free()
	gs._modal = root
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", Style.panel_box(20))
	root.add_child(card)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	card.add_child(h)
	var face := TextureRect.new()
	face.texture = Style.portrait("advisor_alarmed")
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.custom_minimum_size = Vector2(84, 84)
	face.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	h.add_child(face)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	h.add_child(v)
	v.add_child(Style.label("WAIT, COMMANDER", 15, Style.GOLD, "display"))
	v.add_child(Style.label(str(said[0]), 28, Style.CRIMSON.lightened(0.42), "display"))
	var body := Style.label(str(said[1]), 19, Style.CREAM)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(420, 0)
	v.add_child(body)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	var close := func():
		if gs._modal == root:
			gs._modal = null
		root.queue_free()
	var mend_b: Button = Style.button(str(said[2]), func():
		close.call()
		var were: Array = s.sheet().packets.map(func(raw): return [(raw as Types.Packet).from_id, (raw as Types.Packet).to_id])
		mend(s, o)
		for pr in were: ## v2.11 ("Attack ordered: Ridge ➜ Mill with 10" stood in the log all through the battles)
			if s.packet_index(str(pr[0]), str(pr[1])) < 0:
				gs.log_line(gs.called_off_line(s.hex_name(str(pr[0])), s.hex_name(str(pr[1]))), Style.PARCH)
			else:
				gs.attack_restated(str(pr[0]), str(pr[1]))
		gs.select(land)
		var first := ""
		for raw in s.sheet().packets:
			if (raw as Types.Packet).from_id == land:
				first = (raw as Types.Packet).to_id
				break
		if first != "":
			gs.edit_order(land, first), 0, 19)
	mend_b.name = "Mend"
	row.add_child(mend_b)
	var anyway: Button = Style.button("Seal anyway", func():
		close.call()
		gs._seal(), 0, 19)
	anyway.name = "SealAnyway"
	row.add_child(anyway)
	var back: Button = Style.button("Go back", func(): close.call(), 0, 19)
	back.name = "GoBack"
	row.add_child(back)
	root.tree_exiting.connect(func():
		if is_instance_valid(gs) and not gs.is_queued_for_deletion():
			board.dimmed = {}
			board.battle = {}
			gs._refresh.call_deferred())
	## v2.7 (the gate's pre-walk): the safe answer, the mend, is lit, and Enter takes it, as every question's lit
	## choice does (Dad's readme). Loaded, not preloaded: confirm.gd names an autoload, and the tests preload this file
	load("res://game/ui/confirm.gd").answers(root, [mend_b, anyway, back])
	card.reset_size()
	gs.place_popover(card, land)
	card.modulate.a = 0.0
	card.create_tween().tween_property(card, "modulate:a", 1.0, 0.2)
