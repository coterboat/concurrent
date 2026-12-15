## v2.8 the weather as the screen reads it (the war lane, docs/v28/war.md). The rules lane decides it (engine/weather.gd,
## rules 25: Weather.on/at/closed/cap/no_surge; Session.weather_now() and weather_next(): [{"region", "kind"}], kind
## storm | mud | snow); this file only reads it and puts it on the screen's terms, for the forecast plate
## (weather_plate.gd), the map (game/board/weather_marks.gd) and where an order is given (why(): the order card, the
## land card, the orders panel, a refused order's toast). Display only: it never decides what the weather does, and
## its words are the engine's (Weather.line, Weather.rule_text) wherever the engine has them.
extends RefCounted

const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Weather := preload("res://engine/weather.gd")
const Session := preload("res://game/core/session.gd")

const KINDS := ["storm", "mud", "snow"]
const NUMBERS := ["no", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve"]


static func on(s: Node) -> bool:
	## the war is played with weather (off in Standard: the screen is v2.7's)
	return s != null and s.world != null and s.map != null and Weather.on(s.map)


static func round_shown(s: Node) -> int:
	## the round the screen is on: the one being written (or regrouped for: the world is already on it), or at the
	## round's report the one fought, as the round's plate says
	if s.phase in [Session.Phase.CINEMA, Session.Phase.RECAP, Session.Phase.GAME_OVER]:
		return s.pre_world.round if s.pre_world != null else maxi(1, s.world.round - 1)
	return s.world.round


static func now(s: Node) -> Array:
	## this round's weather (at the round's report, the round fought)
	if not on(s):
		return []
	if round_shown(s) == s.world.round:
		return _clean(s, s.weather_now())
	return _clean(s, Weather.at(s.map, round_shown(s)))


static func next(s: Node) -> Array:
	## next round's: the forecast (at the round's report the world has moved on to it already)
	if not on(s):
		return []
	if round_shown(s) == s.world.round:
		return _clean(s, s.weather_next())
	return _clean(s, s.weather_now())


static func _clean(s: Node, raw: Variant) -> Array:
	## the seam's answer, taken as the contract has it: entries naming a region of this map and a kind we know
	var out: Array = []
	if not raw is Array:
		return out
	for w in raw:
		if not w is Dictionary:
			continue
		var r: String = str((w as Dictionary).get("region", ""))
		var k: String = str((w as Dictionary).get("kind", ""))
		if k in KINDS and not MapLib.region_members(s.map, r).is_empty():
			out.append({"region": r, "kind": k})
	return out


static func lands(s: Node, ws: Array) -> Dictionary:
	## land -> kind, for the weather given
	var out := {}
	for w in ws:
		for id in MapLib.region_members(s.map, str(w["region"])):
			out[str(id)] = str(w["kind"])
	return out


static func kind_at(s: Node, land: String) -> String:
	## this round's weather on a land ("" for none)
	return str(lands(s, now(s)).get(land, ""))


static func closed(s: Node, from: String, to: String) -> bool:
	## the storm closes this crossing for the orders being written
	return on(s) and Weather.closed(s.map, s.world.round, from, to)


static func cap(s: Node, from: String, to: String) -> int:
	## the most men the mud lets over this border this round (0: it doesn't)
	return Weather.cap(s.map, s.world.round, from, to) if on(s) else 0


static func no_surge(s: Node, to: String) -> bool:
	## the snow lets no second wave into this land this round
	return on(s) and Weather.no_surge(s.map, s.world.round, to)


static func closed_lanes(s: Node, pairs: Array) -> Array:
	## of the sea lanes given ([{a, b}] as the map's art has them), the ones closed this round, as [a, b]
	var out: Array = []
	if not on(s):
		return out
	var r: int = round_shown(s)
	for l in pairs:
		var a: String = str(l["a"])
		var b: String = str(l["b"])
		if Weather.closed(s.map, r, a, b):
			out.append([a, b])
	return out


# ================================================================ in words

static func word(kind: String) -> String:
	return Weather.word(kind) if kind in KINDS else ""


static func headline(s: Node, w: Dictionary) -> String:
	## "Storm over the Midsea", "Mud in the Crownlands", "Snow on the Spine" (the engine's own words)
	return Weather.line(s.map, w)


static func effect(kind: String, ahead: bool = false) -> String:
	## what it does, in a line the plate can hold (the engine's); ahead, for the forecast's row, it says "next round"
	## where the engine's line says "this round" (the play critic on b2a5766: the NEXT ROUND row read as if the storm
	## were already on)
	var t: String = Weather.rule_text(kind)
	return t.replace("this round", "next round") if ahead else t


static func count_word(n: int) -> String:
	return NUMBERS[n] if n >= 0 and n < NUMBERS.size() else str(n)


static func why(s: Node, from: String, to: String) -> String:
	## where an attack or a march is given: the weather's reason it can't go, or can't go whole ("" when it doesn't
	## touch it). "Storm: no crossing this round" / "Mud: six at a time"
	if not on(s) or from == "" or to == "":
		return ""
	if closed(s, from, to):
		return "Storm: no crossing this round"
	var n: int = cap(s, from, to)
	if n > 0:
		return "Mud: %s at a time" % count_word(n)
	return ""


static func why_surge(s: Node, from: String, to: String) -> String:
	## a surge (the second wave) from a land just taken on to the next: "Storm: no crossing this round",
	## "Snow: no surge this round", "Mud: six at a time" ("" when the weather doesn't touch it)
	if not on(s) or from == "" or to == "":
		return ""
	if no_surge(s, to) and not closed(s, from, to):
		return "Snow: no surge this round"
	return why(s, from, to)


static func mud_line(s: Node, to: String) -> String:
	## "Mud in the Spine": the weather holding a column into this land, by the engine's words
	return Weather.line(s.map, {"region": Weather.region_of(s.map, to), "kind": "mud"})


static func cap_line(s: Node, from: String, to: String, n: int) -> String:
	## the order card's line when the mud holds the column ("" when it's a pass's, or nothing's)
	if cap(s, from, to) <= 0:
		return ""
	return "%s: no more than %d may go from %s at a time. Attack from another land too to bring more." % [mud_line(s, to), n, s.hex_name(from)]


static func surge_line(s: Node, from: String, to: String) -> String:
	## the surge's card when the mud holds its column ("" when it doesn't)
	var n: int = cap(s, from, to)
	if n <= 0:
		return ""
	return "%s: no more than %d push on; the rest hold %s." % [mud_line(s, to), n, s.hex_name(from)]


static func dress_attack(s: Node, b: Button, from: String, to: String, mx: int) -> void:
	## a land's Attack chip under the weather (the land card, the orders panel). A crossing the storm closes: the chip
	## says so and stands disabled, the session's refusal in its tooltip. Mud: its cap leads the tooltip, in place of
	## "a pass takes no more" or "all who can march". Nothing when the weather doesn't touch it.
	if closed(s, from, to):
		b.text = "Storm: no crossing"
		b.disabled = true
		b.add_theme_color_override("font_disabled_color", colour("storm"))
		b.tooltip_text = s.storm_text(from, to)
		return
	var wx: String = why(s, from, to)
	if wx == "" or mx < 1:
		return
	var tail: String = b.tooltip_text
	var at: int = tail.find("gainst ")
	b.tooltip_text = "%s: %d go from %s, a%s" % [wx, mx, s.hex_name(from), tail.substr(at)] if at >= 0 else "%s: %d go from %s" % [wx, mx, s.hex_name(from)]


static func colour(kind: String) -> Color:
	match kind:
		"storm":
			return Color(0.62, 0.72, 0.92)
		"mud":
			return Color(0.78, 0.6, 0.4)
		"snow":
			return Color(0.92, 0.95, 1.0)
	return Color(0.9, 0.86, 0.74)
