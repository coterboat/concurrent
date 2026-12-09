## v2.8.3 (a third first-time player, 9 Dec: Esc on the battle report's map, and Esc in a battle just after the dice
## help closed, skipped every battle left without asking, where Esc everywhere else opens the pause). The first Esc
## of a war over the battles asks: a second Esc within a few seconds skips them, and from then on, that war, one
## Esc does, as before. Space plays on.
extends RefCounted

const AGAIN_MS := 4000
const ASK := "Esc again to skip the rest of this round's battles. Space plays on."


static func now(session: Object, t_ms: int = -1) -> bool:
	## true: skip now. false: this Esc only asked (say ASK where the player is looking)
	if session == null:
		return true
	if bool(session.get_meta("esc_skip_ok", false)):
		return true
	var t: int = Time.get_ticks_msec() if t_ms < 0 else t_ms
	var armed: int = int(session.get_meta("esc_armed", -100000))
	if t - armed <= AGAIN_MS:
		session.set_meta("esc_skip_ok", true)
		return true
	session.set_meta("esc_armed", t)
	return false
