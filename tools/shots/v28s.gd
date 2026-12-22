## v2.8 the shell (docs/v28/shell.md), as facts:
## 1. eight maps on the New War screen: every card holds its words at 1440×900, Large text (1252×783) and a
##    1366×768 laptop, every name whole on one line (the eighth is the 1812 map when it's in the build, a
##    stand-in of this probe's own until then), and a name too long for its card is drawn smaller, all alike
## 2. the weather switch (the rules lane's `weather` rule): off, the Rules row, its line and "To win" as before; the
##    rules card has its Weather row and fits; on, the line says the preset and the weather, and the column still fits
## 3. How to Play's Weather page: after Supply, in the book when the rule is, its own picture, the engine's words, whole
## 4. the title's lit door: the tutorial until it's won (v2.7 put it out once it was opened), then the Road, first in
##    the column; the Road's card shows its first mark earned; the rank badge in the top-right corner, clear of the
##    doors, when the record lane's badge is in the build (a stand-in of this probe's own shows where it goes)
## 5. wave 2: the Charge's How to Play page (after Weather, in the book when the rule is, its own picture), the rules
##    card with a thirteenth row standing whole, the line under Rules naming what a table adds to its preset, and the
##    Rules row holding six presets (a stand-in sixth with the longest plausible name until the rules lane's is in)
##   SHOT_DIR=/dir ./scripts/shot.sh v28s
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Style := preload("res://game/core/style.gd")
const TitleScreen := preload("res://game/ui/title_screen.gd")
const SetupScreen := preload("res://game/ui/setup_screen.gd")
const HowToScreen := preload("res://game/ui/howto_screen.gd")
const Rules := preload("res://game/core/rules.gd")
const Types := preload("res://engine/types.gd")

const SAVE := "user://v28s_savegame.json" ## (user:// is every worktree's: a save of this probe's own)
const STAND_IN := "res://maps/v28s_eighth_map.json" ## (no such file: the stand-in's MapDef is handed to the screen)
const CAREER := "user://v28s_career.json" ## (the career this probe reads: never the player's)
const ROAD_FRESH := "res://tools/shots/v28s_road_fresh.gd" ## (conjured below, as v27s's: the Road at three points)
const ROAD_FIRST := "res://tools/shots/v28s_road_first.gd"
const ROAD_DONE := "res://tools/shots/v28s_road_done.gd"
const BADGE := "res://tools/shots/v28s_rank_badge.gd"
## [the window as the game gets it, its text size, a name]
const SCREENS := [
	[Vector2i(1440, 900), 1.0, "1440"],
	[Vector2i(1440, 900), 1.15, "large"],
	[Vector2i(1366, 705), 1.15, "laptop"],
]

var p
var main: Control
var _kept: Array = []
var _career_was := ""


func run(probe) -> void:
	p = probe
	Session.SAVE_PATH = SAVE
	_no_save()
	Settings.data["speed"] = "fast"
	Settings.data["battles"] = "off"
	Settings.data["last_setup"] = {}
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().min_size = Vector2i(200, 200)
	await _maps()
	p.lap("eight maps")
	await _weather()
	p.lap("the weather switch")
	await _weather_page()
	p.lap("the weather page")
	await _lit_door()
	p.lap("the title's lit door")
	await _wave2()
	p.lap("wave 2: the Charge, six presets")
	Settings.data["ui_scale"] = 1.0
	Settings.apply()
	p.get_window().size = Vector2i(1440, 900)
	Settings.data["last_setup"] = {}
	_no_save()
	_no_career()
	p.log("v28s probe done")


# ------------------------------------------------------------------ eight maps

func _eighth() -> String:
	## the 1812 map when it's among the screen's own, else this probe's stand-in
	var all: Array = SetupScreen.MAPS.duplicate() ## (a const's index past its end is a parse error)
	return str(all[7]) if all.size() >= 8 else STAND_IN


func _stand_in() -> Types.MapDef:
	## an eighth map as big as the 1812 one is to be (two to six commanders, a long name, a long blurb), on the
	## Wide World's ground
	var m: Types.MapDef = Types.MapDef.from_file("res://maps/world30.json")
	m.display_name = "Europe and the Seas, 1812"
	m.min_players = 2
	m.max_players = 6
	m.blurb = "The Continent in the year of the march on Moscow, and the seas around it: fleets carry armies over the Channel, the Baltic and the Mediterranean, and the Atlantic to the Americas. From two commanders to six."
	return m


func _show_setup() -> Control:
	var s: Control = SetupScreen.new()
	s.main = main
	if _eighth() == STAND_IN:
		s.maps.append(STAND_IN)
		s._mapdefs[STAND_IN] = _stand_in()
	main._swap(s, "forward")
	await p.frames(12)
	return s


func _maps() -> void:
	for sc in SCREENS:
		var tag: String = str(sc[2])
		p.get_window().size = sc[0]
		Settings.data["ui_scale"] = float(sc[1])
		Settings.apply()
		await p.frames(8)
		Settings.data["last_setup"] = {"map": "res://maps/known24.json", "length": "standard", "timer": 0, "rules": Rules.values_of("standard"), "seats": [
			{"kind": "human", "name": "Dad", "ai": ""}, {"kind": "ai", "name": "Captain Oren", "ai": "oren"}, {"kind": "ai", "name": "Governor Quill", "ai": "quill"}]}
		var cw: Control = await _show_setup()
		var eighth: String = _eighth()
		var spilt: Array = _spilt(cw)
		p.ok(cw.maps.size() == 8 and cw._map_cards.size() == 8 and cw.maps[7] == eighth and spilt.is_empty(),
			"%s: eight maps (the eighth %s), every card holding its words, the names %s at %d px (%s)" % [tag,
			"\"%s\"" % cw._mapdefs[eighth].display_name + (" (a stand-in)" if eighth == STAND_IN else ""),
			"across the top" if cw.cards_narrow else "beside the pictures", cw.name_px, "; ".join(spilt) if not spilt.is_empty() else "all whole"])
		## (the names are drawn at their full size unless one wouldn't fit)
		var longest := 0.0
		for path in cw.maps:
			var nl: Label = cw.card_words(path)["name"]
			longest = maxf(longest, SetupScreen.text_width_at(nl, nl.text, SetupScreen.NAME_PX))
		var room: float = cw._map_list.size.x - 2.0 * SetupScreen.CARD_PAD - 2.0
		p.ok(cw.name_px == SetupScreen.NAME_PX or (cw.cards_narrow and longest > room),
			"%s: the names at %d px, smaller only where the longest (%.0f px at %d) is wider than the card (%.0f)" % [tag, cw.name_px, longest, SetupScreen.NAME_PX, room])
		await _on_screen("%s: the New War screen with eight maps" % tag, "v28s_%s_setup_maps" % tag)
		## the eighth at the foot of the list, chosen and scrolled to: its card whole in the list
		var card: Button = cw._map_cards[eighth]
		var scroll: ScrollContainer = card.get_parent().get_parent()
		card.pressed.emit()
		await p.frames(2)
		scroll.ensure_control_visible(card)
		await p.frames(6)
		var whole: bool = scroll.get_global_rect().encloses(card.get_global_rect().grow(-1.0))
		p.ok(whole and card.button_pressed and cw.map_path == eighth and card.get_index() == 7,
			"%s: the eighth map last in the list, chosen, its card whole when scrolled to" % tag)
		await _snap("v28s_%s_setup_eighth" % tag)
		## a name longer than any card is wide: every name drawn smaller, all alike, each whole on one line
		if tag == "large":
			var nl8: Label = cw.card_words(eighth)["name"]
			var was: String = nl8.text
			var px_was: int = cw.name_px
			nl8.text = "The Continent and the Oceans, 1812"
			cw._fit_cards()
			await p.frames(6)
			## (at the least size a name still too long wraps, whole inside its card, which grows for it)
			var long_bad: Array = _spilt(cw, cw.name_px == SetupScreen.NAME_LEAST)
			var alike := true
			for path in cw.maps:
				alike = alike and (cw.card_words(path)["name"] as Label).get_theme_font_size("font_size") == cw.name_px
			p.ok(cw.cards_narrow and cw.name_px < SetupScreen.NAME_PX and cw.name_px >= SetupScreen.NAME_LEAST and alike and long_bad.is_empty(),
				"%s: a name longer than the card (\"%s\") draws every name at %d px, each whole%s (%s)" % [tag, nl8.text, cw.name_px,
				(", on %d lines at the least size" % nl8.get_line_count()) if nl8.get_line_count() > 1 else "", "; ".join(long_bad) if not long_bad.is_empty() else "all whole"])
			await _snap("v28s_%s_setup_long_name" % tag)
			nl8.text = was
			cw._fit_cards()
			await p.frames(6)
			p.ok(cw.name_px == px_was and _spilt(cw).is_empty(), "%s: its own name back, the names at %d px again" % [tag, cw.name_px])


func _spilt(cw: Control, wrap_ok: bool = false) -> Array:
	## every card that doesn't hold its words: its name on one line (or, `wrap_ok`, wrapped whole), its labels inside the
	## card and the list, none cut
	var out: Array = []
	var any: Button = cw._map_cards.values()[0]
	var list_r: Rect2 = (any.get_parent().get_parent() as Control).get_global_rect()
	for path in cw.maps:
		var card: Button = cw._map_cards[path]
		var cr: Rect2 = card.get_global_rect().grow(1.0)
		var lw: Dictionary = cw.card_words(path)
		var nl: Label = lw["name"]
		var why: Array = []
		if not wrap_ok and (nl.get_line_count() > 1 or SetupScreen.text_width(nl, nl.text) > nl.size.x + 1.0):
			why.append("its name on %d lines" % nl.get_line_count())
		if not cw.cards_narrow and (lw["facts"] as Label).get_line_count() > 1:
			why.append("its facts on %d lines beside the picture" % (lw["facts"] as Label).get_line_count())
		for k in ["name", "facts", "blurb"]:
			var l: Label = lw[k]
			var r: Rect2 = l.get_global_rect()
			if r.position.x < cr.position.x or r.end.x > cr.end.x or r.end.y > cr.end.y or r.end.x > list_r.end.x + 1.0:
				why.append("its %s past the card" % k)
			elif l.get_visible_line_count() < l.get_line_count() or l.get_combined_minimum_size().y > l.size.y + 1.0:
				why.append("its %s cut" % k)
		if not why.is_empty():
			out.append("%s: %s" % [cw._mapdefs[path].display_name, ", ".join(why)])
	return out


# ------------------------------------------------------------------ 2. the weather switch

func _weather() -> void:
	var wr: Dictionary = Rules.rule("weather")
	p.ok(not wr.is_empty() and wr["choices"].size() == 2 and wr["choices"][0][0] == false and bool(Rules.values_of("standard").get("weather", true)) == false,
		"rules.gd has the weather rule (the rules lane's): %s, off in Standard" % (" / ".join(wr["choices"].map(func(c): return str(c[1]))) if not wr.is_empty() else "NOT IN THIS BUILD"))
	if wr.is_empty():
		return
	for sc in SCREENS:
		var tag: String = str(sc[2])
		p.get_window().size = sc[0]
		Settings.data["ui_scale"] = float(sc[1])
		Settings.apply()
		await p.frames(8)
		## the fullest column: five commanders, a Capital war (its three-line "To win")
		Settings.data["last_setup"] = {"map": "res://maps/world30.json", "length": "long", "timer": 0, "rules": Rules.values_of("capital_war"), "seats": [
			{"kind": "human", "name": "Dad", "ai": ""}, {"kind": "ai", "name": "Grand Marshal Varek", "ai": "varek"},
			{"kind": "ai", "name": "Viceroy Ysolde", "ai": "ysolde"}, {"kind": "ai", "name": "Admiral Imre", "ai": "imre"},
			{"kind": "human", "name": "Alex", "ai": ""}]}
		var cw: Control = await _show_setup()
		## off: the Rules row and "To win" as v2.7 had them
		var win_off: String = cw._win_line.text
		p.ok(cw._rules_pick.get_item_text(cw._rules_pick.selected) == str(Rules.PRESET_NAMES["capital_war"]) and cw._rules_pick.text == "Capital War" and cw._rules_line.text == str(SetupScreen.PRESET_WORDS["capital_war"])
			and not cw._rules_line.text.containsn("weather") and win_off == "To win:  " + SetupScreen.win_words(Rules.values_of("capital_war"), "long", 5),
			"%s: weather off, the Rules row reads \"%s\" (in its list, \"%s\") and its line and \"To win\" are as before" % [tag, cw._rules_pick.text, cw._rules_pick.get_item_text(cw._rules_pick.selected)])
		## the rules card: its Weather row, last, set to fair skies, and the whole card on the screen
		cw._open_custom()
		await p.frames(8)
		var row: OptionButton = _weather_pick(cw._custom)
		p.ok(row != null and row.selected == 0 and row.get_item_text(0) == str(wr["choices"][0][1]) and row.item_count == 2,
			"%s: the rules card has its Weather row (\"%s\"), set to %s" % [tag, wr["name"], row.get_item_text(row.selected) if row else "none"])
		await _on_screen("%s: the rules card with its Weather row (%d rows)" % [tag, Rules.RULES.size()], "v28s_%s_rules_card" % tag)
		var done: Button = _button(cw._custom, "Done")
		p.ok(done != null and main.get_viewport().get_visible_rect().encloses(done.get_global_rect()), "%s: the rules card's Done on the screen" % tag)
		## on: the line says the preset and the weather; "To win" unchanged; everything still fits
		row.select(1)
		row.item_selected.emit(1)
		await p.frames(6)
		var shown: bool = cw._rules_line.get_visible_line_count() == cw._rules_line.get_line_count() and cw._win_line.get_visible_line_count() == cw._win_line.get_line_count()
		p.ok(bool(cw.rules.get("weather", false)) and cw._rules_pick.get_item_text(cw._rules_pick.selected) == "Custom"
			and cw._rules_pick.text == "Custom" and cw._rules_line.text == str(SetupScreen.PRESET_WORDS["capital_war"]) + " " + SetupScreen.WEATHER_WORDS and cw._win_line.text == win_off and shown,
			"%s: weather on, the line says the preset and the weather (\"%s\"), \"To win\" unchanged, both whole" % [tag, cw._rules_line.text])
		cw._custom.queue_free()
		cw._custom = null
		await p.frames(4)
		var seal_in: bool = main.get_viewport().get_visible_rect().encloses(cw.begin_button.get_global_rect())
		p.ok(seal_in, "%s: with five commanders, a Capital war and the weather, Begin the War whole on the screen" % tag)
		await _on_screen("%s: the setup with the weather on" % tag, "v28s_%s_setup_weather" % tag)
		## a mix of the table's own lists the weather with the rest
		var mix: Dictionary = Rules.values_of("standard")
		mix["weather"] = true
		mix["fortune"] = false
		p.ok(SetupScreen.rules_words(mix).begins_with("Your own mix:") and SetupScreen.rules_words(mix).contains("weather"),
			"%s: a mix of the table's own names the weather among its rules (\"%s\")" % [tag, SetupScreen.rules_words(mix)])
		## and the war is started with it (the config carries the rule: the session reads it)
		var cfg_has := false
		var keys: Array = cw.rules.keys()
		cfg_has = keys.has("weather")
		p.ok(cfg_has, "%s: the table's rules carry \"weather\" into the war's config" % tag)
	Settings.data["last_setup"] = {}


func _weather_pick(from: Node) -> OptionButton:
	var wr: Dictionary = Rules.rule("weather")
	for o in from.find_children("*", "OptionButton", true, false):
		var ob: OptionButton = o
		if ob.item_count == 2 and ob.get_item_text(1) == str(wr["choices"][1][1]):
			return ob
	return null


# ------------------------------------------------------------------ 3. How to Play's weather page

func _weather_page() -> void:
	var titles: Array = HowToScreen.PAGES.map(func(pg): return str(pg[0]))
	var at: int = titles.find("Weather")
	var here: Array = HowToScreen.pages_here(main).map(func(pg): return str(pg[0]))
	var has_rule: bool = not Rules.rule("weather").is_empty()
	p.ok(at >= 0 and at == titles.find("Supply") + 1 and here.has("Weather") == has_rule,
		"How to Play has its Weather page, after Supply, in the book %s" % ("(rules.gd has the rule)" if has_rule else "only when rules.gd has the rule: left out here"))
	var words: String = HowToScreen.worded(str(HowToScreen.PAGES[at][2])) if at >= 0 else ""
	var art: Texture2D = Style.tex("res://assets/art/%s.webp" % str(HowToScreen.PAGES[at][1])) if at >= 0 else null
	p.ok(at >= 0 and str(HowToScreen.PAGES[at][1]) == "howto_weather" and art != null and art.get_width() == 1344 and art.get_height() == 768,
		"the page has its own picture, howto_weather (%s)" % (("%dx%d, as every page's" % [art.get_width(), art.get_height()]) if art else "MISSING"))
	## its words, as the rule and the engine have it (engine/weather.gd, the rules lane's)
	p.ok(words.contains("STORM") and words.contains("MUD") and words.contains("SNOW") and words.contains("forecast for the next") and words.contains(HowToScreen.how_words("weather"))
		and words.contains("regroup by the forecast") and not words.contains("{"),
		"the page says what a storm, mud and snow do, that the forecast is a round ahead, and that every preset keeps fair skies")
	if ResourceLoader.exists("res://engine/weather.gd"):
		## (the names and the one-line effects are the engine's, put in as the page is shown: the table's words)
		var w: GDScript = load("res://engine/weather.gd")
		var theirs := true
		for k in ["storm", "mud", "snow"]:
			theirs = theirs and words.contains("%s — " % str(w.call("word", k)).to_upper()) and words.contains(str(w.call("rule_text", k)))
		p.ok(theirs, "the page's names and effects are the engine's own (Weather.word / rule_text: \"%s\" / \"%s\" / \"%s\")" % [w.call("rule_text", "storm"), w.call("rule_text", "mud"), w.call("rule_text", "snow")])
	if not has_rule:
		return
	HowToScreen.every_page = true
	for sc in SCREENS:
		var tag: String = str(sc[2])
		p.get_window().size = sc[0]
		Settings.data["ui_scale"] = float(sc[1])
		Settings.apply()
		await p.frames(8)
		main.show_howto(at)
		await p.frames(8)
		var hs: Control = main.current
		p.ok(hs._title.text == "Weather" and hs._body.get_visible_line_count() == hs._body.get_line_count(),
			"%s: the Weather page opens, its words whole (%d lines)" % [tag, hs._body.get_line_count()])
		await _on_screen("%s: How to Play's Weather page" % tag, "v28s_%s_howto_weather" % tag)
	HowToScreen.every_page = false
	Settings.data["ui_scale"] = 1.0
	Settings.apply()
	p.get_window().size = Vector2i(1440, 900)
	await p.frames(6)


# ------------------------------------------------------------------ 4. the title's lit door

func _lit_door() -> void:
	var career: GDScript = load("res://game/core/career.gd")
	_career_was = str(career.get("PATH"))
	career.set("PATH", CAREER)
	_no_career()
	_conjure()
	main.tour_path = main.TOUR_SCREEN
	## a first launch: the tutorial lit, first
	var t: Control = await _title(ROAD_FRESH, false)
	p.ok(_lit(t) == t.primary and t.primary != null and t.primary.text == "First time? Play the Tutorial" and _column(t)[0] == t.primary,
		"a first launch: the tutorial first and lit (%s)" % ", ".join(_words(t)))
	## opened and left (v2.7 put it out the moment it was opened: nothing was lit): still lit, as a door to finish
	t = await _title(ROAD_FRESH, true)
	p.ok(t.primary != null and t.primary.text == "Finish the Tutorial" and _column(t)[0] == t.primary and _lit(t) == t.primary and _button(t, "First time?") == null,
		"the tutorial opened and not won: still first and lit, \"%s\" (%s)" % [t.primary.text if t.primary else "nothing lit", ", ".join(_words(t))])
	await _snap("v28s_title_tutorial_unfinished")
	## won (the Road's First Command earned, as a tutorial win now counts): the Road lit and first, New War under
	## it, the tutorial among the small doors; the card shows its first mark, and says what's next
	t = await _title(ROAD_FIRST, true)
	var col: Array = _column(t)
	var pips: Array = t.road_button.find_children("*", "Control", true, false).filter(func(c): return c.get("posts") != null) if t.road_button else []
	var first_mark: bool = pips.size() == 1 and str(((pips[0].posts as Array)[0] as Dictionary).get("medal", "")) == "bronze"
	var line: Label = t.road_button.find_child("RoadLine", true, false) if t.road_button else null
	p.ok(t.primary == t.road_button and t.road_button != null and col[0] == t.road_button and (col[1] as Button).text == "New War" and _button(t, "Finish the Tutorial") == null
		and _small_button(t, "Tutorial") and t.road_button.has_theme_stylebox_override("normal") and t.road_button.get_theme_color("font_color").a == 0.0,
		"the tutorial won: the Road first and lit (its plate, its own words drawn by the card), New War under it, the tutorial among the small doors (%s)" % ", ".join(_words(t)))
	p.ok(first_mark and line != null and line.text == "1 of 10 won. Next: The Second Posting.",
		"the Road's card shows its first mark earned, and what's next (\"%s\")" % (line.text if line else "no line"))
	await _snap("v28s_title_tutorial_won")
	## without the Road's mark, a war seen through after the tutorial was opened counts as well
	_career({"wars": 2})
	t = await _title(ROAD_FRESH, true)
	p.ok(t.primary == t.road_button and _small_button(t, "Tutorial") and _button(t, "Finish the Tutorial") == null,
		"the tutorial opened and two wars seen through: the Road is the lit door, the tutorial among the small ones (%s)" % ", ".join(_words(t)))
	_no_career()
	## every posting won: the Road has nothing left to light; a saved war: Continue, as ever
	t = await _title(ROAD_DONE, true)
	## (the Road stands above New War whatever is lit, since v2.8.1: unlit here)
	p.ok(t.primary == null and _lit(t) == null and _column(t)[0] == t.road_button and (_column(t)[1] as Button).text == "New War",
		"every posting won and nothing saved: nothing lit, the Road then New War (%s)" % ", ".join(_words(t)))
	await _save_a_war()
	t = await _title(ROAD_FIRST, true)
	p.ok(t.primary != null and t.primary.text.begins_with("Continue") and _column(t)[0] == t.primary and not t.road_button.has_theme_stylebox_override("normal"),
		"a war saved: Continue first and lit, the Road unlit (%s)" % ", ".join(_words(t)))
	_no_save()
	## the rank badge: a fresh player has none (the title unchanged); with a war in the record it's in the top-right
	## corner, inside the screen and clear of the doors, at every size (the record lane's, for a Colonel: twelve wars,
	## 23 merit, the Road left out; a stand-in of this probe's own when that file isn't in the build)
	var real: bool = ResourceLoader.exists(TitleScreen.RANK_BADGE)
	if real:
		t = await _title(ROAD_FIRST, true)
		p.ok(t.rank_badge == null, "a fresh player (no war in the record) wears no rank: the title has no badge")
		_career({"wars": 12, "merit": 23})
		career.set("road_stub", {})
	for sc in SCREENS:
		var tag: String = str(sc[2])
		p.get_window().size = sc[0]
		Settings.data["ui_scale"] = float(sc[1])
		Settings.apply()
		await p.frames(8)
		t = await _title(ROAD_FIRST, true, "" if real else BADGE)
		var b: Control = t.rank_badge
		var vis: Rect2 = main.get_viewport().get_visible_rect()
		var right_of := 0.0
		for c in _column(t):
			right_of = maxf(right_of, (c as Control).get_global_rect().end.x)
		var r: Rect2 = b.get_global_rect() if b != null else Rect2()
		var where: String = "not there"
		if b != null:
			where = "hidden" if not b.visible else "%s, clear of the doors (they end at x=%.0f)" % [str(Rect2i(r)), right_of]
		var says: Array = b.find_children("*", "Label", true, false).map(func(l): return (l as Label).text) if b != null else []
		p.ok(b != null and b.visible and vis.encloses(r) and r.position.x > right_of + 16.0 and r.end.x > vis.size.x - 60.0 and r.position.y < 60.0
			and (not real or says.has("Colonel")),
			"%s: the rank badge (%s, \"%s\") in the top-right corner: %s" % [tag, "the record lane's" if real else "a stand-in", ", ".join(says), where])
		await _on_screen("%s: the title with its rank badge" % tag, "v28s_%s_title_badge" % tag)
	Settings.data["ui_scale"] = 1.0
	Settings.apply()
	p.get_window().size = Vector2i(1440, 900)
	await p.frames(6)
	if real:
		t = await _title(ROAD_FIRST, true)
		t.rank_badge.emit_signal("pressed")
		await p.frames(8)
		p.ok(main.current.get_script() == load(main.RECORD_SCREEN), "a click on the badge opens the service record")
		main.show_title()
		await p.frames(6)
		## and on the New War screen (the record lane's, v2.8): the one player's seat wears it, its board on the face,
		## inside the row and clear of the name, at every size
		for sc in SCREENS:
			var tag: String = str(sc[2])
			p.get_window().size = sc[0]
			Settings.data["ui_scale"] = float(sc[1])
			Settings.apply()
			await p.frames(8)
			Settings.data["last_setup"] = {"map": "res://maps/known24.json", "length": "standard", "timer": 0, "rules": Rules.values_of("standard"), "seats": [
				{"kind": "human", "name": "Dad", "ai": ""}, {"kind": "ai", "name": "Captain Oren", "ai": "oren"}, {"kind": "ai", "name": "Governor Quill", "ai": "quill"}]}
			var st: Control = await _show_setup()
			var worn: Array = st._seat_box.find_children("RankBadge", "", true, false)
			var rb: Control = worn[0] if worn.size() == 1 else null
			var row: Control = rb.get_parent().get_parent() if rb != null else null
			var edits: Array = row.find_children("*", "LineEdit", false, false) if row != null else []
			var rr: Rect2 = rb.get_global_rect() if rb != null else Rect2()
			p.ok(rb != null and rb.is_visible_in_tree() and row.get_global_rect().grow(2.0).encloses(rr) and edits.size() == 1 and rr.end.x <= (edits[0] as Control).get_global_rect().position.x + 1.0,
				"%s: the player's seat wears the rank (one badge, on the face%s), inside its row and clear of the name" % [tag, (", %s" % str(Rect2i(rr))) if rb != null else ": NONE"])
			await _on_screen("%s: the New War screen with a rank worn" % tag, "v28s_%s_setup_rank" % tag)
		Settings.data["last_setup"] = {}
		Settings.data["ui_scale"] = 1.0
		Settings.apply()
		p.get_window().size = Vector2i(1440, 900)
		await p.frames(6)
	career.set("road_stub", null)
	_no_career()
	career.set("PATH", _career_was)


func _title(road: String, seen: bool, badge: String = "") -> Control:
	Settings.data["seen_tutorial"] = seen
	main.tour_data = road
	var t: Control = TitleScreen.new()
	t.main = main
	t.fade_in = false
	if badge != "":
		t.rank_path = badge
	main._swap(t, "back")
	await p.secs(0.4)
	await p.frames(2)
	return t


func _conjure() -> void:
	## the Road at three points, shaped as contract 3b says (POSTINGS, progress()), and a badge shaped as the seam
	## says (a Control made with new(), sized by itself), held in the resource cache under paths of this probe's own
	var names := ["First", "Second", "Third", "Fourth", "Fifth", "Sixth", "Seventh", "Eighth", "Ninth", "Tenth"]
	var posts: Array = []
	var all: Array = []
	for i in names.size():
		posts.append("{\"id\": \"p%d\", \"name\": \"The %s Posting\", \"map\": \"knife7\"}" % [i + 1, names[i]])
		all.append("\"p%d\": {\"medal\": \"gold\"}" % (i + 1))
	var road := "extends RefCounted\nconst POSTINGS := [%s]\nstatic func progress() -> Dictionary:\n\treturn {%s}\n"
	_script(ROAD_FRESH, road % [", ".join(posts), ""])
	_script(ROAD_FIRST, road % [", ".join(posts), "\"p1\": {\"medal\": \"bronze\"}"])
	_script(ROAD_DONE, road % [", ".join(posts), ", ".join(all)])
	_script(BADGE, "extends Control\nvar main\nfunc _ready() -> void:\n\tcustom_minimum_size = Vector2(380, 120)\n\tvar l := Label.new()\n\tl.text = \"Captain (a stand-in: probe v28s)\"\n\tadd_child(l)\n")


func _script(path: String, source: String) -> void:
	var sc := GDScript.new()
	sc.source_code = source
	if sc.reload() != OK:
		p.fail("the stand-in for %s didn't compile" % path)
	sc.take_over_path(path)
	_kept.append(sc)


func _career(c: Dictionary) -> void:
	var f := FileAccess.open(CAREER, FileAccess.WRITE)
	f.store_string(JSON.stringify(c))
	f.close()


func _no_career() -> void:
	for f in [CAREER, CAREER + ".part"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))


func _save_a_war() -> void:
	## a war begun and left at its first orders: the save a title's Continue offers (as v27s's)
	main.start_game({"map": "res://maps/knife7.json", "seed": 28, "length": "standard", "timer": 0, "deal": "random", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"}]})
	await p.frames(6)
	var s: Node = main.session
	main.current.intro._done()
	var guard := 0
	while guard < 2000 and s.phase != Session.Phase.PLANNING:
		guard += 1
		if s.phase == Session.Phase.OPENING and s.is_human(s.planner):
			s.auto_deploy()
			s.lock()
		await p.frames(2)
	if not FileAccess.file_exists(SAVE):
		p.fail("no war was saved at %s" % SAVE)


func _column(t: Control) -> Array:
	## the title's buttons as the eye meets them: top to bottom, then left to right
	var out: Array = []
	for c in t.find_children("*", "Button", true, false):
		if (c as Button).is_visible_in_tree() and c != t.get("credits_button"): ## (v2.11: the credits are a corner, not a door)
			out.append(c)
	out.sort_custom(func(a, b):
		var ra: Rect2 = a.get_global_rect()
		var rb: Rect2 = b.get_global_rect()
		return ra.position.y < rb.position.y - 4.0 or (absf(ra.position.y - rb.position.y) <= 4.0 and ra.position.x < rb.position.x))
	return out


func _words(t: Control) -> Array:
	return _column(t).map(func(b): return (b as Button).text.left(26))


func _lit(t: Control) -> Button:
	## the one button lit (its plate as under the mouse); null when none is, or more than one
	var lit: Array = _column(t).filter(func(b): return (b as Button).has_theme_stylebox_override("normal"))
	return lit[0] if lit.size() == 1 else null


func _button(from: Node, words: String) -> Button:
	for c in from.find_children("*", "Button", true, false):
		if (c as Button).is_visible_in_tree() and (c as Button).text.begins_with(words):
			return c
	return null


func _small_button(t: Control, words: String) -> bool:
	## a door among the small ones, two to a row (not the wide column)
	var b: Button = null
	for c in t.find_children("*", "Button", true, false):
		if (c as Button).is_visible_in_tree() and (c as Button).text == words:
			b = c
	return b != null and b.size.x < TitleScreen.COL_W * 0.6


# ------------------------------------------------------------------ 5. wave 2: the Charge, and six presets

func _wave2() -> void:
	var has_charge: bool = not Rules.rule("charge").is_empty()
	var titles: Array = HowToScreen.PAGES.map(func(pg): return str(pg[0]))
	var at: int = titles.find("The Charge")
	var here: Array = HowToScreen.pages_here(main).map(func(pg): return str(pg[0]))
	p.ok(at >= 0 and at == titles.find("Weather") + 1 and here.has("The Charge") == has_charge,
		"How to Play has its Charge page, after Weather, in the book %s" % ("(rules.gd has the rule)" if has_charge else "only when rules.gd has the rule: left out here, the rules lane's isn't in yet"))
	var art: Texture2D = Style.tex("res://assets/art/%s.webp" % str(HowToScreen.PAGES[at][1])) if at >= 0 else null
	p.ok(at >= 0 and str(HowToScreen.PAGES[at][1]) == "howto_charge" and art != null and art.get_width() == 1344 and art.get_height() == 768,
		"the Charge page has its own picture, howto_charge (%s)" % (("%dx%d" % [art.get_width(), art.get_height()]) if art else "MISSING"))
	var words: String = HowToScreen.worded(str(HowToScreen.PAGES[at][2])) if at >= 0 else ""
	p.ok(words.contains("WHO — the attacker only") and words.contains("never into mud or snow") and words.contains("into a pass too") and words.contains("one-roll battles")
		and words.contains("men to twice its die") and words.contains("Walls add a pip") and words.contains("thrown again") and words.contains("keeps at least one")
		and words.contains("Fortune can't throw a charge again") and not words.contains("{") and (not has_charge or words.contains(HowToScreen.how_words("charge"))),
		"the Charge page says who may charge, the throw, what it costs, Fortune's part and the standing order%s" % ((": \"%s\"" % HowToScreen.how_words("charge")) if has_charge else ""))
	if ResourceLoader.exists("res://engine/combat.gd") and has_charge:
		## (the standing orders by the order card's own names and words: engine/combat.gd)
		var cb: GDScript = load("res://engine/combat.gd")
		var named := true
		for st in ["bold", "judgment", "hold", "careful"]:
			named = named and words.contains(str(cb.call("stance_name", st)))
		p.ok(words.contains("THE STANDING ORDER “%s” — %s" % [str(cb.call("stance_name", "charge")), cb.call("stance_help", "charge")]) and named,
			"the Charge page's standing orders are the order card's own: \"%s\"" % cb.call("stance_help", "charge"))
	## both new rules' pages say how to turn them on from rules.gd itself: the Custom card's row, and a preset that has it on
	var hw: String = HowToScreen.how_words("weather")
	var foul: Array = Rules.PRESET_ORDER.filter(func(pk): return bool((Rules.PRESETS[pk] as Dictionary).get("weather", false)))
	p.ok(hw.contains("set Weather to Storms, mud and snow") and HowToScreen.worded(str(HowToScreen.PAGES[titles.find("Weather")][2])).contains(hw)
		and (hw.contains("Every preset leaves it at Fair skies") if foul.is_empty() else hw.contains("Every other preset leaves it at Fair skies")),
		"the Weather page says how to turn it on, as rules.gd has it: \"%s\"" % hw)
	## the line under Rules with the Charge on, alone or with the weather
	var both: String = SetupScreen.extras_words(["weather", "charge"])
	p.ok(SetupScreen.extras_words(["weather"]) == SetupScreen.WEATHER_WORDS and both.begins_with("And the weather:") and both.contains("; and the Charge:") and both.ends_with("."),
		"the line names what a table adds to its preset: \"%s\"" % both)
	if has_charge:
		var sc: Dictionary = Rules.values_of("standard")
		sc["charge"] = true
		p.ok(SetupScreen.rules_words(sc) == str(SetupScreen.PRESET_WORDS["standard"]) + " " + SetupScreen.extras_words(["charge"]),
			"Standard with the Charge reads its sentence and the Charge (\"%s\")" % SetupScreen.rules_words(sc))
	for sc in SCREENS:
		var tag: String = str(sc[2])
		p.get_window().size = sc[0]
		Settings.data["ui_scale"] = float(sc[1])
		Settings.apply()
		await p.frames(8)
		Settings.data["last_setup"] = {"map": "res://maps/world30.json", "length": "long", "timer": 0, "rules": Rules.values_of("capital_war"), "seats": [
			{"kind": "human", "name": "Dad", "ai": ""}, {"kind": "ai", "name": "Grand Marshal Varek", "ai": "varek"},
			{"kind": "ai", "name": "Viceroy Ysolde", "ai": "ysolde"}, {"kind": "ai", "name": "Admiral Imre", "ai": "imre"},
			{"kind": "human", "name": "Alex", "ai": ""}]}
		var cw: Control = await _show_setup()
		## the rules card with its thirteenth row (the Charge's, or a stand-in shaped as the rules lane's until it's in)
		var more: Array = [] if has_charge else [{"id": "v28s_charge", "name": "Charge", "choices": [[false, "Volleys only"], [true, "Bayonet charges"]],
			"help": "An attacker may settle what is left of a battle in one throw with the bayonet, at a call after each exchange of three volleys: men plus twice a die each side, walls one pip to the defenders. Not in a melee, a clash or into mud or snow."}]
		cw._open_custom(more)
		await p.frames(8)
		var rows: int = cw._custom.find_children("*", "OptionButton", true, false).size()
		var done: Button = _button(cw._custom, "Done")
		var vis: Rect2 = main.get_viewport().get_visible_rect()
		var card: Control = cw._custom.get_child(0)
		p.ok(rows == 13 and done != null and vis.encloses(done.get_global_rect()) and vis.encloses(card.get_global_rect()) and cw.custom_steps >= 0,
			"%s: the rules card with %d rows%s stands whole, Done on the screen (it gave way %d step%s)" % [tag, rows, "" if has_charge else " (the Charge's a stand-in)", cw.custom_steps, "" if cw.custom_steps == 1 else "s"])
		await _on_screen("%s: the rules card with thirteen rows" % tag, "v28s_%s_rules_card_13" % tag)
		## the Charge on (the real row): the line says the preset and the Charge, and the column still fits
		if has_charge:
			var row: OptionButton = null
			for o in cw._custom.find_children("*", "OptionButton", true, false):
				if (o as OptionButton).item_count == 2 and (o as OptionButton).get_item_text(1) == str(Rules.rule("charge")["choices"][1][1]):
					row = o
			if row != null:
				row.select(1)
				row.item_selected.emit(1)
				await p.frames(6)
			p.ok(row != null and bool(cw.rules.get("charge", false)) and cw._rules_line.text.contains("the Charge:") and cw._rules_line.get_visible_line_count() == cw._rules_line.get_line_count(),
				"%s: the Charge on, the line says so, whole (\"%s\")" % [tag, cw._rules_line.text])
		cw._custom.queue_free()
		cw._custom = null
		await p.frames(4)
		p.ok(vis.encloses(cw.begin_button.get_global_rect()), "%s: Begin the War whole on the screen" % tag)
		## six presets in the Rules row: the sixth with the longest name it could plausibly have
		## (shut, the picker says the preset's name, so the longest full name doesn't widen the column and the map list
		## keeps its width; open, every preset in full)
		var pick: OptionButton = cw._rules_pick
		var n_presets: int = Rules.PRESET_ORDER.size()
		var list_w: float = cw._map_list.size.x
		var longest := ""
		for pk in Rules.PRESET_ORDER:
			if str(Rules.PRESET_NAMES[pk]).length() > longest.length():
				longest = str(Rules.PRESET_NAMES[pk])
		var full: Array = []
		for i in pick.item_count:
			full.append(pick.get_item_text(i))
		var shown := true
		var was: Dictionary = cw.rules
		for pk in Rules.PRESET_ORDER + ["custom"]:
			cw.rules = Rules.values_of(pk) if pk != "custom" else Rules.values_of("standard")
			if pk == "custom":
				cw.rules["fortune"] = false
			cw._refresh_rules()
			await p.frames(2)
			var tw: float = pick.get_theme_font("font").get_string_size(pick.text, HORIZONTAL_ALIGNMENT_LEFT, -1, pick.get_theme_font_size("font_size")).x
			shown = shown and pick.text == SetupScreen.preset_name(pk) and pick.size.x >= tw + 20.0
		cw.rules = Rules.values_of("foul_weather") if Rules.PRESETS.has("foul_weather") else was
		cw._refresh_rules()
		await p.frames(4)
		var row_box: Control = pick.get_parent()
		var column: Rect2 = cw._column.get_global_rect()
		var chip: Control = row_box.get_child(row_box.get_child_count() - 1)
		p.ok(n_presets == 6 and pick.item_count == 7 and full.has(longest) and shown and pick.size.x <= 301.0 and cw._map_list.size.x >= list_w - 1.0
			and column.grow(1.0).encloses(row_box.get_global_rect()) and vis.encloses(chip.get_global_rect()),
			"%s: the Rules row holds six presets and Custom: shut, each says its name, whole in a %.0f px picker (now \"%s\"); open, each in full (the longest \"%s\"); the map list keeps its %.0f px; Customize… on the screen" % [tag, pick.size.x, pick.text, longest, cw._map_list.size.x])
		await _on_screen("%s: the setup with six presets" % tag, "v28s_%s_setup_six" % tag)
	Settings.data["last_setup"] = {}
	## the Charge's page, whole at every size (when the rule is in the build)
	if has_charge:
		HowToScreen.every_page = true
		for sc in SCREENS:
			var tag: String = str(sc[2])
			p.get_window().size = sc[0]
			Settings.data["ui_scale"] = float(sc[1])
			Settings.apply()
			await p.frames(8)
			main.show_howto(at)
			await p.frames(8)
			var hs: Control = main.current
			p.ok(hs._title.text == "The Charge" and hs._body.get_visible_line_count() == hs._body.get_line_count(),
				"%s: the Charge page opens, its words whole (%d lines)" % [tag, hs._body.get_line_count()])
			await _on_screen("%s: How to Play's Charge page" % tag, "v28s_%s_howto_charge" % tag)
		HowToScreen.every_page = false
	else:
		## (not in the book yet: shown anyway, to see it fit)
		HowToScreen.every_page = true
		for sc in SCREENS:
			var tag: String = str(sc[2])
			p.get_window().size = sc[0]
			Settings.data["ui_scale"] = float(sc[1])
			Settings.apply()
			await p.frames(8)
			main.show_howto(at)
			await p.frames(8)
			var hs: Control = main.current
			p.ok(hs._title.text == "The Charge" and hs._body.get_visible_line_count() == hs._body.get_line_count(),
				"%s: the Charge page (shown ahead of its rule) has its words whole (%d lines)" % [tag, hs._body.get_line_count()])
			await _on_screen("%s: How to Play's Charge page" % tag, "v28s_%s_howto_charge" % tag)
		HowToScreen.every_page = false
	Settings.data["ui_scale"] = 1.0
	Settings.apply()
	p.get_window().size = Vector2i(1440, 900)
	await p.frames(6)


# ------------------------------------------------------------------ on the screen

func _on_screen(what: String, shot: String) -> void:
	await RenderingServer.frame_post_draw
	var bad: Array = _off_screen()
	p.ok(bad.is_empty(), "%s: nothing runs off the screen (%s)" % [what, "; ".join(bad.slice(0, 3)) if not bad.is_empty() else "all on it"])
	await _snap(shot)


func _off_screen() -> Array:
	## (as v27s's: every visible control's box inside the screen; a backdrop as big as the screen is let off, and
	## what a scroll or a clipping parent holds; 8 px of grace)
	var out: Array = []
	var vis: Rect2 = main.get_viewport().get_visible_rect()
	_walk(p.get_tree().root, vis.grow(8.0), out)
	return out


func _walk(n: Node, vis: Rect2, out: Array) -> void:
	if n is CanvasItem and (not (n as CanvasItem).visible or (n as CanvasItem).modulate.a < 0.05):
		return
	if n is ScrollContainer or (n is Window and n != p.get_window()):
		return
	if n is Control:
		var r: Rect2 = (n as Control).get_global_rect()
		var backdrop: bool = r.size.x >= vis.size.x * 0.9 and r.size.y >= vis.size.y * 0.9
		if r.size.x > 2 and r.size.y > 2 and not backdrop and not vis.encloses(r) and not _clipped(n as Control, vis):
			var txt: Variant = n.get("text")
			out.append("%s %s%s" % [n.get_class(), str(Rect2i(r)), (" '" + str(txt).left(20) + "'") if txt != null and str(txt) != "" else ""])
	for c in n.get_children():
		_walk(c, vis, out)


func _clipped(c: Control, vis: Rect2) -> bool:
	var q: Node = c.get_parent()
	while q != null:
		if q is Control and (q as Control).clip_contents:
			return vis.encloses((q as Control).get_global_rect())
		q = q.get_parent()
	return false


func _no_save() -> void:
	for f in [SAVE, SAVE + ".part", SAVE.get_basename() + ".unreadable.json"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = p.get_viewport().get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR") + "/" + name + ".png")
