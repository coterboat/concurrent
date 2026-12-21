## The battle's last word on the battlefield (peeled out of battle_theater.gd `_finish_engagement`, v2.9.4): which moment
## the end of a fight is, played harder whoever fights. Words only from the odds the bar already showed; no Node.
##   upset:  the winner had less than Moments.UPSET before the first volley       "AGAINST ALL ODDS!"   (v1.13)
##   brink:  v2.9.4 (the moments lane, 12-17): the winner was favoured at the start, the bar fell under BRINK for him
##           during the fight, and he won anyway. Both fresh players' best moment: 13 against 3 at 90%, then 8, 5, 2
##           against 3 and the bar at 26%, and the last throw took all three. It ended on "Decided." like any other
##                                                                                   "FROM THE BRINK!"
##   last:   one man left standing, and he won                                       "THE LAST MAN STANDING!" (v1.13)
extends RefCounted

const Style := preload("res://game/core/style.gd")
const Moments := preload("res://game/ui/moments.gd")

const PAPER := Rect2(0.1, 0.17, 0.8, 0.56) ## v2.10.1: the parchment of assets/hud/plaque.png, as shares of the plate; the rest is frame
const BRINK := 0.3 ## the winner's chance on the bar, mid-fight, under which he was on the brink


static func moment(invasion: bool, a0: int, d0: int, a_won: bool, fort: int, left: int, low_winner: float) -> Dictionary:
	## {kind, shout, color, closing, sfx, db}; kind "" (closing "Decided.") when the fight was none of these
	var out := {"kind": "", "shout": "", "color": Style.GOLD, "closing": "Decided.", "sfx": "", "db": 0.0}
	if a0 <= 0 or d0 <= 0:
		return out
	if Moments.upset(invasion, a0, d0, a_won, fort):
		out.merge({"kind": "upset", "shout": "AGAINST ALL ODDS!", "sfx": "fanfare_order", "db": -4.0,
			"closing": "Decided, against %d%% odds." % pct(Moments.winner_chance(invasion, a0, d0, a_won, fort))}, true)
	elif low_winner < BRINK:
		out.merge({"kind": "brink", "shout": "FROM THE BRINK!", "sfx": "fanfare_order", "db": -6.0,
			"closing": ("Decided by the last man, from %d%%." if left == 1 else "Decided, from %d%% down.") % pct(low_winner)}, true)
	elif left == 1:
		out.merge({"kind": "last", "shout": "THE LAST MAN STANDING!", "color": Style.GOLD.lightened(0.25), "sfx": "drumroll", "db": -8.0}, true)
	return out


static func pct(p: float) -> int:
	return int(round(100.0 * clampf(p, 0.0, 1.0)))


static func doomed(na: int, nb: int, last_exchange: bool, a_won: bool) -> bool:
	## v2.10: the side down to one man falls in this, the battle's last exchange: no "ONE MAN LEFT" a moment before the
	## verdict (the first session's player saw it after the count read 0 and "Decided.")
	if not last_exchange:
		return false
	return (na == 1 and not a_won) or (nb == 1 and a_won)


static func live_pct(p: float) -> int:
	## v2.10 (player C: "100% to take Ridge" while Quill still had a man, and eight minutes of volleys after it): a fight
	## not yet decided is never shown at 0% or 100% on the bar's line
	return clampi(int(round(100.0 * clampf(p, 0.0, 1.0))), 1, 99)


static func fell_back_said(session: Node, att: String, def: String, land: String, refuge: String, saved: int) -> String:
	## the verdict of an assault beaten off that fell back: from the defender's side when a player at the table held the
	## land ("Docks holds: Quill falls back to The Gate, 8 saved"), else as it was ("Quill falls back to The Gate — 8 saved")
	var back: String = "%s back to %s" % [Style.says(str(session.name_of(att)) if session.is_human(att) else _short(session, att), "falls"), str(session.hex_name(refuge))]
	if session.is_human(def) and not session.is_human(att):
		return "%s holds: %s, %d saved" % [str(session.hex_name(land)), back, saved]
	return "%s back to %s — %d saved" % [Style.says(str(session.name_of(att)), "falls"), str(session.hex_name(refuge)), saved]


static func _short(session: Node, pid: String) -> String:
	var full: String = str(session.name_of(pid))
	return full.get_slice(" ", full.get_slice_count(" ") - 1) if full.contains(" ") else full


static func shout_color(col: Color, winner_ours: bool, loser_ours: bool) -> Color:
	## the closing shout in gold for a win of a player at the table or between rivals; in our loss's crimson when a rival
	## took it from us
	return Style.CRIMSON.lightened(0.3) if loser_ours and not winner_ours else col


static func verdict_bottom(tops: Array, lowest: float) -> float:
	## v2.10.1: where the verdict's line ends: over the highest thing on the dice table, never lower than it used to stand
	var y: float = lowest
	for t in tops:
		y = minf(y, float(t) - 2.0)
	return y


static func verdict_px(text: String, room: float) -> int:
	## v2.10.1: 32, smaller only when the words would run off the window ("CAPTAIN OREN TAKES BACK HARBOR, THEIR OWN CAPITAL")
	return _fit(text, "display", 32, 20, room)


static func terms_px(text: String, room: float) -> int:
	## v2.10.1: a dice plate's sums at 15, 13 for the longest with a wall in it (they were 11, on the frame)
	return _fit(text, "bold", 15, 13, room)


static func _fit(text: String, face: String, most: int, least: int, room: float) -> int:
	var fs: int = most
	while fs > least and Style.font(face).get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > room:
		fs -= 1
	return fs
