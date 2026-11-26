## v2.7 (the first lane): the word a player reads beside a chance, chosen from the very number he's shown, so the
## two never disagree. The pre-walk of 26 Nov found the order card reading "TOSS-UP 70%" (Combat.odds_word's bands,
## made for the AI's reckoning: a toss-up up to 75%) and "LOCK 97%" ("lock" isn't a word he'd use for a battle).
## Display only: Combat.odds_word and its tests stay as they are, and the AI and the arena keep their bands.
extends RefCounted

const NEAR_CERTAIN := "near certain"
const LIKELY := "likely"
const TOSS_UP := "toss-up"
const UNLIKELY := "unlikely"
const LONG_SHOT := "long shot"
const CERTAIN := "certain" ## nobody there to fight: the land is his for the walking

const COLOURS := {
	"long shot": Color(0.9, 0.42, 0.35), "unlikely": Color(0.93, 0.56, 0.35), "toss-up": Color(0.95, 0.72, 0.35),
	"likely": Color(0.72, 0.85, 0.45), "near certain": Color(0.45, 0.85, 0.5), "certain": Color(0.45, 0.85, 0.5),
}


static func pct(p: float) -> int:
	## the number he's shown
	return int(round(clampf(p, 0.0, 1.0) * 100.0))


static func word(p: float) -> String:
	## the word for that number: a toss-up is 40 to 60, "near certain" 95 and over (never "certain" while anyone
	## stands there to fight), a long shot under 15 (as the battle's Fortune plate says it)
	var n: int = pct(p)
	if n >= 95:
		return NEAR_CERTAIN
	if n > 60:
		return LIKELY
	if n >= 40:
		return TOSS_UP
	if n >= 15:
		return UNLIKELY
	return LONG_SHOT


static func of(o: Dictionary) -> String:
	## the word for a session's odds ({"p", "word"}): "certain" where nobody defends, else the number's word
	if str(o.get("word", "")) == CERTAIN:
		return CERTAIN
	return word(float(o.get("p", 0.0)))


static func colour(w: String, fallback: Color) -> Color:
	return COLOURS.get(w, fallback)
