## v2.8 the voices lane: what the weather says (rules 25, engine/weather.gd), in a file of its own so the tests
## can ask it (table_talk.gd names the Audio autoload, which the full test runner doesn't have). The advisor's
## forecast (table_talk.gd forecast()) asks it whether next round's sky touches the table.
extends RefCounted

const Weather := preload("res://engine/weather.gd")
const MapLib := preload("res://engine/map.gd")


static func skies(v: Variant) -> Array:
	## the session's answer as [{region, kind}]: an Array of them, one alone, or nothing at all (a clear sky)
	var out: Array = []
	for w in (v if v is Array else ([v] if v is Dictionary else [])):
		if w is Dictionary and str((w as Dictionary).get("kind", "")) != "":
			out.append(w)
	return out


static func touches_table(s: Node, kind: String, region: String) -> bool:
	## will this sky touch a living commander at the table? A storm: a land of his at an end of a crossing it
	## closes. Mud or snow: a land of his in the region, or next to it (he might march in, or be marched on).
	var map = s.map
	for pid in s.living_humans():
		for t in MapLib.player_territory_ids(s.world, str(pid)):
			var here: bool = Weather.region_of(map, t) == region
			if kind != Weather.STORM and here:
				return true
			for n in MapLib.neighbors(map, t):
				var there: bool = Weather.region_of(map, str(n)) == region
				if kind == Weather.STORM:
					if (here or there) and Weather.sea_lane(map, t, str(n)):
						return true
				elif there:
					return true
	return false
