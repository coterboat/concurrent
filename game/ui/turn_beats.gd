## v2.9.4 (the moments lane, 12-17): the round's turning points, told on the map at the end of its report.
## Two fresh players (docs/v29/cloud-run-1217-moments.md) lost a region and the lead in round 7 and saw it only as
## red lines in the report ("Nothing on the map or battlefield marked it as a turning point"), and took the lead in
## round 5 with "You take the lead" one small line among twenty. A region won had its beat since v2.7; a region
## broken and the lead changing hands get theirs here, after "The dust settles": the camera stands back over the
## whole map, the lands answer, and the banner says it. Words only from what the engine already reported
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
	## [beat] in the order a table would want them: the regions broken, then the lead changing hands
	if pre == null or session == null or session.world == null or str(session.winner) != "":
		return []
	var out: Array = broken_beats(session, pre, upto)
	var lead: Dictionary = lead_beat(session, upto)
	if not lead.is_empty():
		out.append(lead)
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
		var b := {"upto": upto, "caption": caption, "sub": sub, "sound": "hold", "delay": HELD,
			"focus": Array(MapLib.region_members(session.map, r)), "pulse": Array(MapLib.region_members(session.map, r)),
			"turn": "broken", "region": r, "by": by, "holder": holder}
		if land != "":
			b["flash"] = land
			b["flash_text"] = "BROKEN"
			b["flash_color"] = Style.CRIMSON.lightened(0.3)
		out.append(b)
	return out


static func lead_beat(session: Node, upto: int) -> Dictionary:
	## the lead on points changing hands, with the scores, and the comeback when it is one
	var hist: Array = session.history
	var lc: Dictionary = Moments.lead_change(hist)
	if lc.is_empty():
		return level_beat(session, upto)
	var to: String = str(lc["to"])
	var from: String = str(lc.get("from", ""))
	if not Moments._real(to):
		return {}
	var score: Dictionary = (hist[hist.size() - 1] as Dictionary).get("score", {})
	var tn: String = short(session, to)
	var caption: String
	if Moments._real(from) and session.is_human(from) and not session.is_human(to):
		caption = "%s the lead from you" % Style.says(tn, "takes")
	else:
		caption = "%s the lead" % Style.says(tn, "takes")
	var sub: String = ""
	## the points against the one he took it from, or (out of a tie) against the next best
	var vs: String = from if Moments._real(from) and score.has(from) else ""
	if vs == "":
		for pid in score.keys():
			if str(pid) != to and Moments._real(str(pid)) and (vs == "" or int(score[pid]) > int(score[vs])):
				vs = str(pid)
	if vs != "":
		sub = "%d points to %s %d." % [int(score.get(to, 0)), Style.owns(str(session.name_of(vs))), int(score.get(vs, 0))]
	if Moments.comeback(hist, 0 if session.conquest() else session.rounds_total()) == to:
		sub = (sub + " Last at the halfway mark, first now.").strip_edges()
	var lands: Array = []
	for t in MapLib.player_territory_ids(session.world, to):
		lands.append(str(t))
	return {"upto": upto, "caption": caption, "sub": sub, "sound": "banner", "delay": HELD, "focus": [], "pulse": lands,
		"stand_back": true, "turn": "lead", "to": to, "from": from}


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
	var lands: Array = []
	for t in MapLib.player_territory_ids(session.world, who):
		lands.append(str(t))
	return {"upto": upto, "caption": caption, "sub": "%d points each at the top." % top, "sound": "banner", "delay": HELD, "focus": [],
		"pulse": lands, "stand_back": true, "turn": "level", "to": who, "from": was}
