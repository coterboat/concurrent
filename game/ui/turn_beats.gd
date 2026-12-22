## v2.9.4 (the moments lane, 12-17): the round's turning points, told on the map at the end of its report.
## Two fresh players (docs/v29/cloud-run-1217-moments.md) lost a region and the lead in round 7 and saw it only as
## red lines in the report ("Nothing on the map or battlefield marked it as a turning point"), and took the lead in
## round 5 with "You take the lead" one small line among twenty. A region won had its beat since v2.7; a region
## broken and a rival drawing level at the top get theirs here, after "The dust settles" (a new sole leader has his
## in round_beats.gd, which closes the report): the lands answer, and the banner says it. Words only from what the engine already reported
## (game/ui/moments.gd); nothing here changes the war. No Node.
##   cinema.gd `_region_beats` appends `TurnBeats.beats(session, pre_world, upto)`
extends RefCounted

const Style := preload("res://game/core/style.gd")
const MapLib := preload("res://engine/map.gd")
const Moments := preload("res://game/ui/moments.gd")
const Types := preload("res://engine/types.gd")
const Chronicle := preload("res://game/ui/chronicle.gd")

const HELD := 2.6 ## a turn of the war is held longer than a region won (2.2): it is the round's headline


static func short(session: Node, pid: String) -> String:
	## the banner's own words are short (one line at Large text, clear of a rival's speech beside it): "Oren", not
	## "Captain Oren"; the line under it says the rest
	return Chronicle.short_name(session, pid)


static func region_short(name: String) -> String:
	## "your South Crown", not "your The South Crown"
	return name.substr(4) if name.begins_with("The ") else name


static func beats(session: Node, pre: Types.World, upto: int) -> Array:
	## [beat] in the order a table would want them: the regions broken, then a rival drawing level at the top (a new
	## sole leader is round_beats.gd's `lead_beat`, the v2.10 first session's, which closes the report after these)
	if pre == null or session == null or session.world == null or str(session.winner) != "":
		return []
	## (not while the round's count is still to be made: a report waiting on a battle's call)
	var hist: Array = session.history
	if hist.is_empty() or int((hist[hist.size() - 1] as Dictionary).get("round", -1)) != pre.round:
		return []
	var out: Array = gamble_beats(session, pre, upto)
	out.append_array(broken_beats(session, pre, upto))
	var level: Dictionary = level_beat(session, upto)
	if not level.is_empty():
		out.append(level)
	return out


const OPEN := "walkin_open" ## seal_said.gd `OPEN`: the lands each commander's sealed sheet left open this round


static func gamble_beats(session: Node, pre: Types.World, upto: int) -> Array:
	## v2.10 (the second session): the seal's walk-in warning, answered. Both fresh players named it among the best of
	## the war ("felt like a good officer at my elbow"), and the first session's player: "a walk-in warned of that never
	## came, and nothing said the gamble held". A commander at this table who sealed with a land left open, which nobody
	## then marched on and which is still his: "Nobody walked into Olivespire · You left it open, and the gamble held."
	## (One that was walked into has the report's WALK-IN; one fought for and held, its battle.)
	var out: Array = []
	var kept: Dictionary = session.get_meta(OPEN, {}) if session.has_meta(OPEN) else {}
	if kept.is_empty() or int(kept.get("round", -1)) != pre.round:
		return out
	var fought := {}
	for e in session.events:
		var k: String = str(e.get("kind", ""))
		if k in [Types.EVENT_INVASION, Types.EVENT_MELEE, Types.EVENT_SCRAMBLE, Types.EVENT_OCCUPIED, Types.EVENT_SPOILS]:
			fought[str(e.get("to", e.get("terrId", "")))] = true
		elif k == Types.EVENT_CLASH:
			## (columns that met on the road by it: somebody came, and was met)
			fought[str(e.get("hexA", ""))] = true
			fought[str(e.get("hexB", ""))] = true
	for pid in kept.keys():
		if str(pid) == "round" or not session.is_human(str(pid)):
			continue
		var held: Array = []
		for land in kept[pid]:
			var ts: Types.TerritoryState = session.world.get_territory(str(land))
			if ts != null and ts.owner == str(pid) and not fought.has(str(land)):
				held.append(str(land))
		if held.is_empty():
			continue
		var names: Array = held.map(func(l): return str(session.hex_name(l)))
		var listed: String = names[0] if names.size() == 1 else "%s or %s" % [", ".join(names.slice(0, names.size() - 1)), names[-1]]
		var who: String = Style.who(str(session.name_of(str(pid))), true)
		var caption: String = "Nobody walked into %s" % listed
		var sub: String = "%s left %s open, and the gamble held." % [who, "it" if held.size() == 1 else "them"]
		if held.size() > 2:
			## (three names don't hold one line at Large text: they go under it)
			caption = "Nobody walked in"
			sub = "%s left %s open, and the gamble held." % [who, listed.replace(" or ", " and ")]
		out.append({"upto": upto, "caption": caption, "sub": sub,
			"sound": "gamble_held", "emblem": "gamble", "delay": 2.0, "focus": held, "pulse": held, "flash": held[0], "flash_text": "HELD",
			"flash_color": Style.GOLD, "turn": "gamble", "holder": str(pid)})
	return out


static func broken_beats(session: Node, pre: Types.World, upto: int) -> Array:
	var out: Array = []
	for br in Moments.regions_broken(pre, session.world, session.map):
		var holder: String = str(br["pid"])
		if not Moments._real(holder):
			continue
		var r: String = str(br["region"])
		var region: String = str(session.map.region_names.get(r, r))
		var by: String = str(br.get("by", ""))
		var hn: String = str(session.name_of(holder))
		var caption: String
		if Moments._real(by):
			caption = "%s %s %s" % [Style.says(short(session, by), "breaks"), Style.owns(short(session, holder)), region_short(region)]
		else:
			caption = "%s %s is broken" % [Style.owns(short(session, holder), true), region_short(region)]
		var bonus: int = int(session.map.region_bonus.get(r, 0))
		var sub: String = "Its +%d recruits a round are gone until %s it whole again." % [bonus, Style.says(Style.who(hn), "holds")]
		var land: String = str(br.get("land", ""))
		var b := {"upto": upto, "caption": caption, "sub": sub, "sound": "region_broken", "emblem": "broken", "delay": HELD,
			"focus": Array(MapLib.region_members(session.map, r)), "pulse": Array(MapLib.region_members(session.map, r)),
			"turn": "broken", "region": r, "by": by, "holder": holder}
		if land != "":
			b["flash"] = land
			b["flash_text"] = "BROKEN"
			b["flash_color"] = Style.CRIMSON.lightened(0.3)
		out.append(b)
	return out


static func level_beat(session: Node, upto: int) -> Dictionary:
	## the sole leader caught: a rival draws level at the top (the players' round 4, 11 points each, read as a lead lost)
	var hist: Array = session.history
	if hist.size() < 2:
		return {}
	var was: String = Moments.leader((hist[hist.size() - 2] as Dictionary).get("score", {}))
	var score: Dictionary = (hist[hist.size() - 1] as Dictionary).get("score", {})
	if not Moments._real(was) or Moments.leader(score) != "" or not score.has(was):
		return {}
	var top: int = int(score[was])
	var level: Array = []
	for pid in score.keys():
		if str(pid) != was and int(score[pid]) == top and int(score[pid]) > 0:
			level.append(str(pid))
	var best := 0
	for pid in score.keys():
		best = maxi(best, int(score[pid]))
	if level.size() != 1 or top != best:
		return {}
	var who: String = level[0]
	var caption: String = "%s level with %s" % [Style.says(short(session, who), "draws"), Style.who(short(session, was))]
	var claim_war: String = points_said(session)
	if claim_war != "":
		caption += " on points"
	var lands: Array = []
	for t in MapLib.player_territory_ids(session.world, who):
		lands.append(str(t))
	return {"upto": upto, "caption": caption, "sub": ("%d points each at the top. %s" % [top, claim_war]).strip_edges(), "sound": "level", "emblem": "level", "delay": HELD, "focus": [],
		"pulse": lands, "stand_back": true, "turn": "level", "to": who, "from": was}


static func whose(session: Node, packets: Array) -> String:
	## v2.10 (the second session): the reveal says whose the attacks are. The first session's player: "ORDERS REVEALED,
	## 1 ATTACK, and it was the player's": "You 1 · Oren 3 · Quill held." in seat order, every commander still in the war
	var n := {}
	for pk in packets:
		var o: String = str(pk.get("owner", ""))
		n[o] = int(n.get(o, 0)) + 1
	var parts: Array = []
	for seat in session.seats:
		var pid: String = str(seat["id"])
		if not n.has(pid) and (session.world == null or MapLib.player_territory_ids(session.pre_world if session.pre_world != null else session.world, pid).is_empty()):
			continue
		parts.append("%s %s" % [short(session, pid), str(int(n[pid])) if n.has(pid) else "held"])
	return " · ".join(parts) + "."


static func bar_words(b: Dictionary) -> String:
	## the words under the map for a beat of the report (peeled from game_screen.gd `_say_beat`, v2.10): its caption and
	## its line, or for a melee or a scramble the line before it is fought (`said`): its outcome is the battlefield's,
	## or the card's, to tell (player C: "You are left standing with 1" as the battlefield opened)
	var sub: String = str(b.get("said", b.get("sub", "")))
	return "%s — %s" % [str(b.get("caption", "")), sub] if sub != "" else str(b.get("caption", ""))


static func points_said(session: Node) -> String:
	## "" in a war for domination (points are the race); in a war won by a claim, what comes before points
	var v: String = str(session.map.victory) if session.map != null else "domination"
	if v == "capitals":
		return "The crowns come first: points settle only a war nobody has claimed."
	if v == "orders":
		return "The secret orders come first: points settle only a war nobody has claimed."
	return ""
