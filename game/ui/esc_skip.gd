## v2.8.3 (a third first-time player, 9 Dec: Esc on the battle report's map, and Esc in a battle just after the dice
## help closed, skipped every battle left without asking, where Esc everywhere else opens the pause). The first Esc
## of a war over the battles asks: a second Esc within a few seconds skips them, and from then on, that war, one
## Esc does, as before. Space plays on.
extends RefCounted

const AGAIN_MS := 6000 ## (v2.11: 4000, until two presses 4 to 5 s apart did nothing under the words still asking for the second)
const ASK := "Esc again to skip the rest of this round's battles. Space plays on."


static func now(session: Object, t_ms: int = -1) -> bool:
	## true: skip now. false: this Esc only asked (say ASK where the player is looking)
	if session == null:
		return true
	var t: int = Time.get_ticks_msec() if t_ms < 0 else t_ms
	session.set_meta("esc_last", t) ## (late() below: an Esc over the battles, asking or skipping)
	if bool(session.get_meta("esc_skip_ok", false)):
		return true
	var armed: int = int(session.get_meta("esc_armed", -100000))
	if t - armed <= AGAIN_MS:
		session.set_meta("esc_skip_ok", true)
		return true
	session.set_meta("esc_armed", t)
	return false


static func late(session: Object, t_ms: int = -1) -> bool:
	## v2.8.7 (M4, a wargame veteran, 9 Dec): the bar says "Esc twice: skip the battles", and after a war's first
	## pair one Esc skips: the second of the pair then landed on the round's report and opened the pause over it
	## (and an Esc that asked, with the report ending on its own before the next, did the same). An Esc within a few
	## seconds of one over the battles finishes that "Esc twice": true, and spent, so the next Esc pauses as ever
	if session == null:
		return false
	var t: int = Time.get_ticks_msec() if t_ms < 0 else t_ms
	var last: int = int(session.get_meta("esc_last", -100000))
	if t - last <= AGAIN_MS:
		session.set_meta("esc_last", -100000)
		return true
	return false


static func reset(session: Object) -> void:
	## a new war on the screen (the session is the game's one, war after war): the first Esc over its battles asks again
	if session != null:
		for k in ["esc_skip_ok", "esc_armed", "esc_last"]:
			if session.has_meta(k):
				session.remove_meta(k)
