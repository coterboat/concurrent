## v2.8.8 (pitch 3, round 7's M7: "the attack box said LIKELY 87% ... and I lost 11 against 9"): the call plate's words,
## peeled out of battle_theater.gd. Every call says what it leaves you with, in the order card's form and one number a
## button: pressing on its odds (under PRESS ON on the dial), the reserves theirs (and, in their tip, what home keeps),
## falling back the men it brings home. Charge already said its odds (v2.8).
extends RefCounted

const OddsSaid := preload("res://game/ui/odds_said.gd")


static func words(press: float, reserves: float, res: int, from_name: String, keeps: int, refuge: String, saved: int) -> Dictionary:
	## v2.8.8 (pitch 3): each call's words, one number on each button. press: the odds pressing on (0..1); reserves:
	## the odds with the reserves thrown in (-1: none at home); keeps: what their home keeps (-1: not known); refuge:
	## where falling back goes ("" cut off); saved: the men a fall back brings home
	var out := {}
	out["press"] = "%s %d%%" % [OddsSaid.word(press).to_upper(), OddsSaid.pct(press)] ## (the order card's "LIKELY 86%")
	if res > 0 and reserves >= 0.0:
		out["reserves"] = "⚑ Reserves  +%d from %s · %d%%   (R)" % [res, from_name, OddsSaid.pct(reserves)]
		out["reserves_tip"] = "Throw in the %d who can march from %s: %s, %d%% to take it (pressing on without them: %d%%).%s" % [res, from_name,
			OddsSaid.word(reserves), OddsSaid.pct(reserves), OddsSaid.pct(press),
			(" %s keeps %d at home." % [from_name, keeps]) if keeps >= 0 else ""]
	else:
		out["reserves"] = "No reserves at home"
		out["reserves_tip"] = "Nobody at home who can march to this battle."
	if refuge != "":
		out["fall"] = "↩ Fall back to %s · saves %d   (F)" % [refuge, saved]
		out["fall_tip"] = "Give up the attack: the %d still standing march back to %s, and the land stays theirs." % [saved, refuge]
	else:
		out["fall"] = "Cut off — no retreat!"
		out["fall_tip"] = "No land of yours borders this one to fall back to: they fight on."
	return out
