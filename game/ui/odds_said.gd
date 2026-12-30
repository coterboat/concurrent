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
	## the number he's shown. v2.11 (round ten: "100%" on a fight that still had dice in it, 99% on the bar above): a
	## hundred only where nothing can go wrong, nought only where nothing can go right
	var n: int = int(round(clampf(p, 0.0, 1.0) * 100.0))
	if n == 100 and p < 1.0:
		return 99
	return 1 if n == 0 and p > 0.0 else n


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


static func shares(odds: Array) -> Array:
	## v2.11 ("You 38% · Governor Quill 63%"): chances that make up a whole, in whole numbers that add up to 100: each
	## rounded down, and what's left given a point at a time to those that lost most by it
	var total := 0.0
	for o in odds:
		total += maxf(0.0, float(o))
	var out: Array = []
	if total <= 0.0:
		for o in odds:
			out.append(0)
		return out
	var lost: Array = []
	var given := 0
	for i in odds.size():
		var x: float = 100.0 * maxf(0.0, float(odds[i])) / total
		out.append(int(floor(x + 0.000001)))
		given += int(out[i])
		lost.append([x - float(out[i]), i])
	lost.sort_custom(func(a, b): return float(a[0]) > float(b[0]) if absf(float(a[0]) - float(b[0])) > 0.000001 else int(a[1]) < int(b[1]))
	for k in 100 - given:
		out[int(lost[k % lost.size()][1])] += 1
	return out
