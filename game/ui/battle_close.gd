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
