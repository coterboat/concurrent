## v2.11 (a Secret-orders player, 22 Dec: "Governor Quill broke it", on the banner, the report, the ending, the paper and the
## playback, just after watching Captain Oren do it): who broke a claim, as the game tells it. The engine's story names whoever
## first took any land of the claimant's that round; here it is whoever took a land the claim stood on.
## Only the telling: the rivals' grudges still read the engine's own facts (session.gd felt()), so no war is planned otherwise.
extends RefCounted

const Types := preload("res://engine/types.gd")
const Victory := preload("res://engine/victory.gd")

const TAKEN := ["capital", "took", "walkin"]


static func told(story: Array, before: Types.World, map: Types.MapDef) -> Array:
	var out: Array = []
	for f in story:
		if str(f.get("kind", "")) == "capital":
			## v2.11 (a Capital war won at Crest: Varek had taken it back from Oren that round, and the player took it from Varek.
			## "The Gazette credits the winning capture to the wrong enemy"): the engine names whoever held it as the round
			## opened; here, whoever it was taken from
			var c: Dictionary = (f as Dictionary).duplicate()
			for t in story:
				if str(t.get("kind", "")) in ["took", "walkin"] and str(t.get("land", "")) == str(f.get("land", "")) and str(t.get("by", "")) == str(f.get("by", "")):
					c["from"] = str(t.get("from", ""))
			out.append(c)
			continue
		if str(f.get("kind", "")) != "claim_broken":
			out.append(f)
			continue
		var g: Dictionary = (f as Dictionary).duplicate()
		var who: String = str(f.get("from", ""))
		var stood: Array = stood_on(before, map, who, str(f.get("how", "")))
		for t in story:
			if str(t.get("kind", "")) in TAKEN and str(t.get("from", "")) == who and stood.has(str(t.get("land", ""))):
				g["by"] = str(t.get("by", ""))
				g["land"] = str(t.get("land", ""))
				break
		out.append(g)
	return out


static func stood_on(w: Types.World, map: Types.MapDef, pid: String, how: String) -> Array:
	## the lands a claim stood on as the round opened ([]: a count of any lands, where the first one lost will do)
	if how != "orders":
		return Victory.crown_holders(w).keys().filter(func(t): return str(Victory.crown_holders(w)[t]) == pid)
	return Victory.lands_of(w, map, pid)
