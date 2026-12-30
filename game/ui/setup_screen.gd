extends Control

const Style := preload("res://game/core/style.gd")
const Types := preload("res://engine/types.gd")
const Setup := preload("res://engine/setup.gd")
const Ai := preload("res://engine/ai.gd")
const Board := preload("res://game/board/map_board.gd")
const Career := preload("res://game/core/career.gd") ## v2.8 (the record lane): the rank worn
const RankBadge := preload("res://game/ui/rank_badge.gd")
const Rules := preload("res://game/core/rules.gd")

## v1.7: the faces a human seat may wear. "player" is the old faceless silhouette, kept
## first so anyone who liked being nobody in particular still can be.
const FACES := ["player", "you_ironduke", "you_corsair", "you_lioness", "you_scholar", "you_rajah", "you_grenadier"]
const FACE_NAMES := {
	"player": "An anonymous commander",
	"you_ironduke": "The Iron Duke",
	"you_corsair": "The Corsair",
	"you_lioness": "The Lioness",
	"you_scholar": "The Scholar",
	"you_rajah": "The Rajah",
	"you_grenadier": "The Grenadier",
}

const MAPS := ["res://maps/knife7.json", "res://maps/alps23.json", "res://maps/marches18.json", "res://maps/known24.json",
	"res://maps/ring26.json", "res://maps/world30.json", "res://maps/isles24.json", "res://maps/globe47.json"]
const AI_ORDER := ["oren", "hask", "quill", "varek", "imre", "ysolde"]
const LEVEL_WORD := {"recruit": "Easy", "veteran": "Medium", "general": "Hard"}
## v2.7: how this war is won, said in a line under the Rules row (the `victory` rule: game/core/rules.gd).
## A way to win this screen has no line for yet is named by its own label there
## (both new ways are won by a claim: reach the goal as a round ends, the table is told, and it wins if it
## still stands as the next round ends; engine/victory.gd. %s is how many crowns: win_words)
const WIN_WORDS := {
	"domination": "Lead on points when the last round ends. Hold 80% of the map, or stand alone, and it ends at once.",
	"capitals": "Take %s and hold them a round: the table is told, and gets one round to stop you.",
	"orders": "Carry out your secret order and keep it a round: the table is told what it was, and gets one round to stop you.",
}
## what decides a Capital war or Secret orders that nobody's claim has won by the last round (the rules lane's
## RV-008: in Secret orders an order completed in the last round wins too, unless a claim has already stood its round)
const LAST_ROUND := {"capitals": "Otherwise the most crowns at the last round.", "orders": "In the last round, carrying it out is enough, unless a claim already stands. Otherwise points."}
## and in every war, whichever way it's won (engine/victory.gd: the map ends every war first)
const AT_ONCE := "80% of the map, or standing alone, still wins at once."
const NUMBER := ["no", "one", "two", "three", "four", "five", "six", "seven", "eight"]

var main: Control
var tutorial := false
var map_path := "res://maps/known24.json"
var seats: Array = []
var length := "standard"
var timer := 0
var rules: Dictionary = Rules.values_of("standard") ## v1.8: the table's rules (game/core/rules.gd)
var _rules_pick: OptionButton
var _rules_line: Label
var _win_line: Label ## v2.7: "To win: ..."
## v2.7: each preset in a sentence, under the Rules row (Custom lists its rules instead: rules_words)
const PRESET_WORDS := {
	"standard": "The full war, every rule on, as the game is meant to be played. How to Play explains each one.",
	"capital_war": "The full war, every rule on, fought for the capitals rather than for points.",
	"secret_orders": "The full war, every rule on, and a sealed mission for every commander.",
	"recruit": "A gentler first war: the lands dealt at random, no capitals, no surges, plain ground.",
	"classic": "The old board-game way: every man in a battle counts, no capitals and no Fortune.",
	"foul_weather": "The full war, every rule on, fought through storms, mud and snow.", ## (v2.8, the rules lane's sixth)
}
## v2.8: the rules a table may add to a preset (the rules lane's `weather` and `charge`), said after its sentence
const EXTRA_ORDER := ["weather", "charge"]
const EXTRAS := {
	"weather": "the weather: a storm, mud or snow somewhere each round, forecast a round ahead",
	"charge": "the Charge: an attacker may settle a battle in one throw with the bayonet",
}
const WEATHER_WORDS := "And the weather: a storm, mud or snow somewhere each round, forecast a round ahead." ## (extras_words(["weather"]))
var _custom: Control
var custom_steps := 0 ## (for the probes) how far the rules card gave way to stand whole (-1: not measured yet)
const CUSTOM_MARGIN := 12.0 ## (the least air above and below the rules card)
var _root: Control ## v2.7: the screen's margins, measured against its height (_fit_column)
var _column: VBoxContainer ## the commanders' and options' column
var _options_head: Label

var _map_cards := {}
## v2.8: the maps this screen offers, MAPS unless a probe adds one before the screen is built (an eighth card,
## against a stand-in of its own: `maps.append(path)` and `_mapdefs[path] = def`)
var maps: Array = MAPS.duplicate()
## v2.7 (the gate's pre-walk: at Large text every map's name ran past its card, "BRECKENRII"): a card's parts,
## so a list too narrow for a name beside the full-size picture can lay all seven out the other way (_fit_cards)
var _card_parts := {} ## path: {"outer", "h", "thumb", "txt", "name", "facts", "blurb"}
var _map_list: VBoxContainer
var cards_narrow := false ## (for the probes) the names across the top of their cards
var name_px := 26 ## (for the probes) the size the names are drawn at: NAME_PX, less only where one wouldn't fit
const NAME_PX := 26
const NAME_LEAST := 18 ## (v2.8: a name too long for its card even across its top goes smaller, every name alike)
const THUMB := Vector2(208, 130)
const THUMB_NARROW := Vector2(140, 88)
const THUMB_LEAST := 176.0 ## (beside the words, the picture gives up a little width before a facts line breaks)
const CARD_PAD := 10.0
const CARD_GAP := 14.0
const CARD_MIN_H := 150.0
var _seat_box: VBoxContainer
var _add_btn: Button
var _note: Label
var begin_button: Button
var _mapdefs := {}


func _ready() -> void:
	for p in maps:
		if not _mapdefs.has(p):
			_mapdefs[p] = Types.MapDef.from_file(p)
	_load_last()
	var bg := TextureRect.new()
	bg.texture = Style.tex("res://assets/tex/wood.webp")
	bg.stretch_mode = TextureRect.STRETCH_TILE
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bg.modulate = Color(0.45, 0.42, 0.4)
	add_child(bg)

	var root := MarginContainer.new()
	root.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		root.add_theme_constant_override("margin_" + side, 36 if side == "left" or side == "right" else 26)
	add_child(root)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	root.add_child(v)

	var head := HBoxContainer.new()
	v.add_child(head)
	head.add_child(Style.label("New War", 44, Style.CREAM, "display")) ## (v2.7: one game is a war everywhere; a campaign is the Road)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(sp)
	head.add_child(Style.button("Back", func(): main.show_title(), 140))

	var cols := HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 26)
	v.add_child(cols)

	## ---- maps
	var left := PanelContainer.new()
	left.add_theme_stylebox_override("panel", Style.panel_box(18))
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 1.15
	cols.add_child(left)
	var lv := VBoxContainer.new()
	lv.add_theme_constant_override("separation", 12)
	left.add_child(lv)
	lv.add_child(Style.label("Choose the map", 26, Style.GOLD, "display"))
	## v1.7: six maps are taller than the screen. Unscrolled, the list stretched the whole
	## page past the window and pushed "Begin the War" off the bottom, out of reach.
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lv.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 12)
	scroll.add_child(list)
	for p in maps:
		var card := _map_card(p)
		list.add_child(card)
	_map_list = list
	list.resized.connect(_fit_cards)
	## the map you played last may be at the bottom of the list: bring it into view
	get_tree().process_frame.connect(func():
		if _map_cards.has(map_path):
			scroll.ensure_control_visible(_map_cards[map_path]), CONNECT_ONE_SHOT)

	## ---- seats + options
	var right := PanelContainer.new()
	right.add_theme_stylebox_override("panel", Style.panel_box(18))
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_child(right)
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 8) ## five commanders and every option must fit a 900-high window
	right.add_child(rv)
	rv.add_child(Style.label("Commanders", 26, Style.GOLD, "display"))
	_seat_box = VBoxContainer.new()
	_seat_box.add_theme_constant_override("separation", 8)
	rv.add_child(_seat_box)
	_add_btn = Style.chip("+  Add a commander", func(): _add_seat())
	_add_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	rv.add_child(_add_btn)
	var sep := HSeparator.new()
	rv.add_child(sep)
	_root = root
	_column = rv
	_options_head = Style.label("Options", 26, Style.GOLD, "display")
	rv.add_child(_options_head)
	var lrow: Control = _option_row("Game length", ["Short", "Standard", "Long", "Conquest (no round limit)"], ["short", "standard", "long", "conquest"], length, func(val):
		length = val
		_refresh_rules()
		_refresh())
	for c in lrow.get_children():
		if c is OptionButton:
			_length_pick = c
	rv.add_child(lrow)
	## v1.8: one row for the rules — a preset, or your own mix
	var rrow := HBoxContainer.new()
	rrow.add_theme_constant_override("separation", 12)
	var rl := Style.label("Rules", 19, Style.CREAM, "bold")
	rl.custom_minimum_size = Vector2(170, 0)
	rrow.add_child(rl)
	_rules_pick = OptionButton.new()
	_rules_pick.custom_minimum_size = Vector2(300, 34)
	## (v2.8: shut, it says the preset's name, "Foul Weather"; open, every preset in full. Sized to its longest full
	## name, Foul Weather's would have widened the column by 42 px and narrowed every map card; the line under the row
	## says what the preset is)
	_rules_pick.fit_to_longest_item = false
	for pk in Rules.PRESET_ORDER + ["custom"]:
		_rules_pick.add_item(str(Rules.PRESET_NAMES[pk]))
	_rules_pick.item_selected.connect(func(idx):
		Audio.sfx("click")
		var order: Array = Rules.PRESET_ORDER + ["custom"]
		if str(order[idx]) == "custom":
			_open_custom()
		else:
			rules = Rules.values_of(str(order[idx]))
		_refresh_rules())
	rrow.add_child(_rules_pick)
	rrow.add_child(Style.chip("Customize…", func(): _open_custom(), Style.PARCH, 15))
	rv.add_child(rrow)
	_win_line = Style.label("", 16, Style.PARCH)
	_win_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rv.add_child(_win_line)
	_rules_line = Style.label("", 15, Style.MUTED, "italic")
	_rules_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rv.add_child(_rules_line)
	_refresh_rules()
	rv.add_child(_option_row("Planning clock", ["Off", "90 seconds", "3 minutes"], [0, 90, 180], timer, func(val): timer = val))
	_note = Style.label("", 17, Style.PARCH, "italic")
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rv.add_child(_note)
	var grow := Control.new()
	grow.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rv.add_child(grow)
	var start := Style.button("Begin the War", func(): _start(), 0, 26)
	begin_button = start
	start.custom_minimum_size = Vector2(0, 70)
	start.icon = Style.icon("seal")
	start.expand_icon = true
	start.add_theme_constant_override("icon_max_width", 46)
	rv.add_child(start)
	_refresh() ## (which fits the column once laid out: the wrapped lines' height is known then)
	resized.connect(_fit_column)


func _fit_column() -> void:
	## v2.7: five commanders, a two-line "To win" (a Capital war's, Secret orders') and a note under it run
	## past a 783-high screen (Large text, Dad's laptop) by about 40 px. Only then the column gives way, a
	## step at a time: the Options heading (the rule above still parts the options from the seats), then a
	## little air, then the seal's height
	if _column == null or begin_button == null or not is_inside_tree():
		return
	_options_head.visible = true
	_column.add_theme_constant_override("separation", 8)
	begin_button.custom_minimum_size.y = 70
	var steps: Array = [
		func(): _options_head.visible = false,
		func(): _column.add_theme_constant_override("separation", 5),
		func(): begin_button.custom_minimum_size.y = 56,
	]
	for step in steps:
		if _root.get_combined_minimum_size().y <= size.y:
			return
		(step as Callable).call()


func _load_last() -> void:
	var last: Dictionary = Settings.get_value("last_setup", {})
	map_path = str(last.get("map", map_path))
	if not maps.has(map_path):
		map_path = "res://maps/known24.json"
	length = str(last.get("length", "standard"))
	timer = int(last.get("timer", 0))
	## v1.8: the rules as last played (setups saved before v1.8 start on Standard)
	var lr: Variant = last.get("rules", {})
	rules = Rules.values_of("standard")
	if typeof(lr) == TYPE_DICTIONARY:
		for k in (lr as Dictionary).keys():
			if rules.has(k):
				rules[k] = lr[k]
	seats = []
	## v1.2 gave the commanders imperial titles; saved setups keep up
	var retitled := ["Marshal Varek", "Lady Ysolde", "Commander Imre", "Old Bear Hask", "The Quartermaster"]
	for s in last.get("seats", []):
		var seat: Dictionary = (s as Dictionary).duplicate()
		if str(seat.get("kind", "")) == "ai" and retitled.has(str(seat.get("name", ""))):
			seat["name"] = str(Ai.COMMANDERS.get(str(seat.get("ai", "")), {}).get("name", seat["name"]))
		seats.append(seat)
	_one_of_each()
	if seats.is_empty():
		seats = [
			{"kind": "human", "name": str(last.get("name", "You")), "ai": ""},
			{"kind": "ai", "name": "Captain Oren", "ai": "oren"},
			{"kind": "ai", "name": "Governor Quill", "ai": "quill"},
		]


func _one_of_each() -> void:
	## v2.7: an AI commander sits at a table once. Two seats could both be Captain Oren (one name, one
	## face and one voice for two armies, and one line in the record for both); a setup saved that way
	## gives the later seat the first commander nobody has taken
	var taken := {}
	for s in seats:
		if str(s.get("kind", "")) != "ai":
			continue
		var a: String = str(s.get("ai", ""))
		if taken.has(a) or not Ai.COMMANDERS.has(a):
			for free in AI_ORDER:
				if not taken.has(free) and not _seated(free, s):
					a = free
					break
			s["ai"] = a
			s["name"] = Ai.COMMANDERS[a]["name"]
		taken[a] = true


func _seated(ai: String, but: Dictionary = {}) -> bool:
	## is this AI commander at the table already (in a seat other than `but`)?
	for s in seats:
		if not is_same(s, but) and str(s.get("kind", "")) == "ai" and str(s.get("ai", "")) == ai:
			return true
	return false


func _map_card(path: String) -> Control:
	var m: Types.MapDef = _mapdefs[path]
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(0, 150)
	b.toggle_mode = true
	b.add_theme_stylebox_override("normal", Style.flat(Color(0.05, 0.07, 0.11, 0.9), Color(Style.GOLD, 0.25), 1, 8, 10))
	b.add_theme_stylebox_override("hover", Style.flat(Color(0.08, 0.1, 0.15, 0.95), Color(Style.GOLD, 0.6), 1, 8, 10))
	b.add_theme_stylebox_override("pressed", Style.flat(Color(0.12, 0.1, 0.07, 0.95), Style.GOLD, 3, 8, 10))
	b.add_theme_stylebox_override("hover_pressed", Style.flat(Color(0.12, 0.1, 0.07, 0.95), Style.GOLD, 3, 8, 10))
	b.pressed.connect(func():
		Audio.sfx("click")
		map_path = path
		_fit_seats()
		_refresh())
	## (v2.7: the card's words wrap inside it, and it grows to hold them: _fit_cards; its name sits beside the
	## picture where there's room, across the top where there isn't)
	var outer := VBoxContainer.new()
	outer.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	outer.offset_left = CARD_PAD
	outer.offset_right = -CARD_PAD
	outer.offset_top = CARD_PAD
	outer.offset_bottom = -CARD_PAD
	outer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.add_theme_constant_override("separation", 6)
	b.add_child(outer)
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", int(CARD_GAP))
	outer.add_child(h)
	var thumb := Board.new()
	thumb.custom_minimum_size = THUMB
	thumb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	thumb.interactive = false
	h.add_child(thumb)
	thumb.ready.connect(func():
		thumb.load_map(m)
		thumb.world = Types.World.empty_from_map(m)
		thumb.plain = true
		thumb.show_region_labels = false ## names at thumbnail size are just noise
		thumb.refresh())
	var txt := VBoxContainer.new()
	txt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	txt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(txt)
	var name_l := Style.label(m.display_name, 26, Style.CREAM, "display")
	name_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	txt.add_child(name_l)
	var who: String = ("%d players" % m.min_players) if m.min_players == m.max_players else ("%d–%d players" % [m.min_players, m.max_players])
	var facts := Style.label("%d lands · %d regions · %s · %d rounds%s" % [m.territories.size(), m.region_bonus.size(), who, Setup.rounds_for(m), " · cards" if m.cards else ""], 17, Style.GOLD, "bold")
	facts.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	txt.add_child(facts)
	var blurb := Style.label(m.blurb, 17, Style.PARCH)
	blurb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	txt.add_child(blurb)
	for c in txt.get_children():
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map_cards[path] = b
	_card_parts[path] = {"outer": outer, "h": h, "thumb": thumb, "txt": txt, "name": name_l, "facts": facts, "blurb": blurb}
	outer.minimum_size_changed.connect(func(): _card_height.call_deferred(b, outer))
	return b


func _fit_cards() -> void:
	## v2.7: where the list is too narrow for any map's name beside the full-size picture (Large text: about 140 px
	## left for "Breckenridge and Vail", 322 px long), every card puts its name across its top, on one line, and the
	## picture goes a little smaller beside the facts and the blurb. All seven alike, so the list reads as one
	## (beside the words, the picture gives up a few px, to 176 wide, so the longest facts line stays on one line:
	## at 1440 "26 lands · 6 regions · 3–5 players · 10 rounds · cards" wants 4 px more than 208 leaves)
	## (v2.8, eight maps: a name longer than the card is wide, even across its top, has every name drawn smaller,
	## 18 at the least, so each stays whole on one line)
	if _map_list == null or _card_parts.is_empty():
		return
	var inner: float = _map_list.size.x - 2.0 * CARD_PAD
	var name_w := 0.0
	var facts_w := 0.0
	for path in _card_parts:
		var nl: Label = _card_parts[path]["name"]
		var fl: Label = _card_parts[path]["facts"]
		name_w = maxf(name_w, text_width_at(nl, nl.text, NAME_PX))
		facts_w = maxf(facts_w, text_width(fl, fl.text))
	var narrow: bool = inner - CARD_GAP - THUMB_LEAST < name_w
	var thumb := THUMB_NARROW
	if not narrow:
		var w: float = clampf(floorf(inner - CARD_GAP - maxf(name_w, facts_w) - 2.0), THUMB_LEAST, THUMB.x)
		thumb = Vector2(w, roundf(w * THUMB.y / THUMB.x))
	cards_narrow = narrow
	var px: int = NAME_PX
	if narrow and name_w > inner - 2.0:
		px = maxi(NAME_LEAST, floori(float(NAME_PX) * (inner - 2.0) / name_w))
	name_px = px
	for path in _card_parts:
		var part: Dictionary = _card_parts[path]
		var nl: Label = part["name"]
		if nl.get_theme_font_size("font_size") != px:
			nl.add_theme_font_size_override("font_size", px)
		var home: Control = part["outer"] if narrow else part["txt"]
		if nl.get_parent() != home:
			nl.reparent(home, false)
			home.move_child(nl, 0)
		(part["thumb"] as Control).custom_minimum_size = thumb


func _card_height(b: Button, outer: Control) -> void:
	## a card stands as tall as its words, wrapped to its width (150 at least, as it always did)
	if is_instance_valid(b) and is_instance_valid(outer):
		b.custom_minimum_size.y = maxf(CARD_MIN_H, ceilf(outer.get_combined_minimum_size().y) + 2.0 * CARD_PAD)


static func text_width(l: Label, words: String) -> float:
	## how wide `words` stand on one line in this label's own font and size
	return text_width_at(l, words, l.get_theme_font_size("font_size"))


static func text_width_at(l: Label, words: String, px: int) -> float:
	## how wide `words` would stand on one line in this label's font, at `px`
	return l.get_theme_font("font").get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x


func card_words(path: String) -> Dictionary:
	## (for the probes) a map card's labels: {"name", "facts", "blurb"}
	var part: Dictionary = _card_parts.get(path, {})
	return {"name": part.get("name"), "facts": part.get("facts"), "blurb": part.get("blurb")}


func _fit_seats() -> void:
	var m: Types.MapDef = _mapdefs[map_path]
	while seats.size() > m.max_players:
		seats.pop_back()
	while seats.size() < m.min_players:
		_add_seat(false)


func _add_seat(refresh: bool = true) -> void:
	var m: Types.MapDef = _mapdefs[map_path]
	if seats.size() >= m.max_players:
		return
	var used := {}
	for s in seats:
		used[s["ai"]] = true
	var pick := "veteran"
	for a in AI_ORDER:
		if not used.has(a):
			pick = a
			break
	seats.append({"kind": "ai", "name": Ai.COMMANDERS[pick]["name"] if Ai.COMMANDERS.has(pick) else "Commander", "ai": pick})
	if refresh:
		_refresh()


var _length_pick: OptionButton


static func rounds_of(m: Types.MapDef, game_length: String) -> int:
	## the rounds a war of this length runs on this map, as session.gd _apply_length counts them (0: no limit)
	var k: float = float(load("res://game/core/session.gd").LENGTHS.get(game_length, 1.0))
	return 0 if k <= 0.0 else maxi(3, int(round(Setup.rounds_for(m) * k)))


func _refresh() -> void:
	if _length_pick != null and _mapdefs.has(map_path):
		## v2.11 (a first-time player: "the setup never says how many rounds Short is; the map card says 5")
		var ls := [["short", "Short"], ["standard", "Standard"], ["long", "Long"]]
		for i in ls.size():
			_length_pick.set_item_text(i, "%s · %d rounds" % [ls[i][1], rounds_of(_mapdefs[map_path], str(ls[i][0]))])
	for p in _map_cards.keys():
		(_map_cards[p] as Button).set_pressed_no_signal(p == map_path)
	for c in _seat_box.get_children():
		c.queue_free()
	for i in seats.size():
		_seat_box.add_child(_seat_row(i))
	var m: Types.MapDef = _mapdefs[map_path]
	_add_btn.visible = seats.size() < m.max_players
	var humans := 0
	for s in seats:
		if s["kind"] == "human":
			humans += 1
	var notes: Array = []
	if humans == 0:
		notes.append("No human seats: you will watch the commanders fight it out.")
	elif humans > 1:
		notes.append("Hotseat: %d people share this computer. Each plans behind a cover screen, then passes it on." % humans)
	if seats.size() == 2:
		notes.append("Two commanders: a Neutral army holds some lands as a doorstop. It never attacks.")
	## (v2.7: a war with no round limit is said in the "To win" line now, not in a note of its own)
	_note.text = "\n".join(notes)
	if _win_line != null:
		_win_line.text = "To win:  " + win_words(rules, length, seats.size()) ## (a Capital war counts its crowns by the seats)
	## (measured next frame: the old seat rows are only freed at the end of this one, and would count twice)
	if is_inside_tree() and not get_tree().process_frame.is_connected(_fit_column):
		get_tree().process_frame.connect(_fit_column, CONNECT_ONE_SHOT)


func _seat_row(i: int) -> Control:
	var s: Dictionary = seats[i]
	var sid: String = Setup.SEAT_IDS[i]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var sw := _Swatch.new()
	sw.pid = sid
	sw.custom_minimum_size = Vector2(40, 44)
	row.add_child(sw)
	var face: String = str(s.get("portrait", "player"))
	if s["kind"] == "human" and not FACES.has(face):
		face = "player"
	var pic := TextureButton.new()
	pic.custom_minimum_size = Vector2(44, 44)
	pic.ignore_texture_size = true
	pic.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	pic.texture_normal = Style.portrait(face if s["kind"] == "human" else str(s["ai"]))
	if s["kind"] == "human":
		pic.tooltip_text = "%s — click to choose another face" % FACE_NAMES.get(face, "Your commander")
		pic.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		pic.pressed.connect(func():
			Audio.sfx("click")
			s["portrait"] = FACES[(FACES.find(face) + 1) % FACES.size()]
			_refresh())
	else:
		pic.disabled = true
		pic.tooltip_text = str(Ai.COMMANDERS.get(s["ai"], {}).get("blurb", ""))
	row.add_child(pic)
	if s["kind"] == "human" and seats.filter(func(x): return str(x.get("kind", "")) == "human").size() == 1 and Career.wears():
		## v2.8 (the record lane): the player's rank, its board pinned on their face (a table of two people is nobody's career)
		var badge: Control = RankBadge.new()
		badge.name = "RankBadge"
		badge.words = false
		badge.font_size = 9
		badge.position = Vector2(-4, 18)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pic.add_child(badge)
		pic.tooltip_text = "%s\n%s" % [Career.worn(str(s["name"])), pic.tooltip_text]
	var name_edit := LineEdit.new()
	name_edit.text = str(s["name"])
	name_edit.custom_minimum_size = Vector2(268, 44) ## 'Grand Marshal Varek' must fit without losing its k
	name_edit.max_length = 24 ## 'Grand Marshal Varek' is nineteen; eighteen lost its k
	name_edit.editable = s["kind"] == "human"
	name_edit.text_changed.connect(func(t): s["name"] = t)
	row.add_child(name_edit)
	var who := OptionButton.new()
	who.custom_minimum_size = Vector2(250, 44)
	who.add_item("Human at this computer")
	for a in AI_ORDER:
		var c: Dictionary = Ai.COMMANDERS[a]
		who.add_item("%s  (%s)" % [c["name"], LEVEL_WORD[c["level"]]])
	who.selected = 0 if s["kind"] == "human" else AI_ORDER.find(str(s["ai"])) + 1
	## v2.7: a commander already at the table can't be picked for a second seat
	for j in AI_ORDER.size():
		if _seated(AI_ORDER[j], s):
			who.set_item_disabled(j + 1, true)
			who.set_item_tooltip(j + 1, "%s already has a seat at this table." % Ai.COMMANDERS[AI_ORDER[j]]["name"])
	who.tooltip_text = "" if s["kind"] == "human" else str(Ai.COMMANDERS.get(s["ai"], {}).get("blurb", ""))
	who.item_selected.connect(func(idx):
		Audio.sfx("click")
		if idx == 0:
			s["kind"] = "human"
			s["ai"] = ""
			## v2.11 ("Eve and Finn have the same portrait everywhere"): a second player at the table sits down with a face of
			## their own (a click still chooses another)
			var worn: Array = seats.filter(func(x): return not is_same(x, s) and str(x.get("kind", "")) == "human").map(func(x): return str(x.get("portrait", "player")))
			if not FACES.has(str(s.get("portrait", ""))) or worn.has(str(s["portrait"])):
				var free: Array = FACES.filter(func(f): return not worn.has(f))
				s["portrait"] = str(free[0]) if not free.is_empty() else "player"
			s["name"] = "Player %d" % (i + 1) if i > 0 else "You"
		else:
			var a: String = AI_ORDER[idx - 1]
			s["kind"] = "ai"
			s["ai"] = a
			s["name"] = Ai.COMMANDERS[a]["name"]
		_refresh())
	row.add_child(who)
	var m: Types.MapDef = _mapdefs[map_path]
	if seats.size() > m.min_players:
		row.add_child(Style.chip("✕", func():
			seats.remove_at(i)
			_refresh(), Style.MUTED))
	return row


func _option_row(title: String, labels: Array, values: Array, current, cb: Callable) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	var l := Style.label(title, 19, Style.CREAM, "bold")
	l.custom_minimum_size = Vector2(170, 0)
	h.add_child(l)
	var o := OptionButton.new()
	o.custom_minimum_size = Vector2(300, 34) ## six options and five commanders fit a 900-high window
	for x in labels:
		o.add_item(x)
	o.selected = maxi(0, values.find(current))
	o.item_selected.connect(func(idx):
		Audio.sfx("click")
		cb.call(values[idx]))
	h.add_child(o)
	return h


func _start() -> void:
	var cfg_seats: Array = []
	var human_name := ""
	for i in seats.size():
		var s: Dictionary = seats[i]
		var nm: String = str(s["name"]).strip_edges()
		if nm == "":
			nm = "Player %d" % (i + 1)
		if s["kind"] == "human" and human_name == "":
			human_name = nm
		cfg_seats.append({
			"id": Setup.SEAT_IDS[i],
			"name": nm,
			"kind": s["kind"],
			"ai": s["ai"] if s["kind"] == "ai" else "",
			"portrait": str(s.get("portrait", "player")) if s["kind"] == "human" else str(s["ai"]),
		})
	Settings.set_value("last_setup", {"map": map_path, "seats": seats, "length": length, "timer": timer, "rules": rules, "name": human_name if human_name != "" else "You"})
	var cfg := {"map": map_path, "seats": cfg_seats, "length": length, "timer": timer, "tutorial": false, "preset": Rules.preset_of(rules)}
	for k in rules.keys():
		cfg[k] = rules[k]
	main.new_war(func(): main.start_game(cfg)) ## v2.5: asks first when a war is saved


func _refresh_rules() -> void:
	var pk: String = Rules.preset_of(rules)
	var order: Array = Rules.PRESET_ORDER + ["custom"]
	_rules_pick.select(order.find(pk))
	_rules_pick.text = preset_name(pk)
	_rules_line.text = rules_words(rules)
	_win_line.text = "To win:  " + win_words(rules, length, seats.size())
	_fit_column()


static func rules_words(values: Dictionary) -> String:
	## v2.7: the line under the Rules row in words a first-time player can read. A preset is said in a
	## sentence; only Custom lists its rules ("lands claimed in turn · capitals · Fortune…": the setup
	## screen was the first place Dad would have met those words, before the tutorial had taught one)
	## (v2.8: a preset with the weather turned on is still said in its sentence, the weather after it, rather than as
	## a list of every rule: "Standard" and the weather is what that table chose)
	## (and the Charge alike: a preset with the fewest of these extra rules taken off, then those rules after it)
	var pk: String = Rules.preset_of(values)
	if pk == "custom":
		var on: Array = EXTRA_ORDER.filter(func(k): return bool(values.get(k, false)))
		for n in range(1, on.size() + 1):
			for off in _subsets(on, n):
				var plain: Dictionary = values.duplicate()
				for k in off:
					plain[k] = false
				var base: String = Rules.preset_of(plain)
				if base != "custom" and preset_words(base) != "":
					return preset_words(base) + " " + extras_words(off)
	if preset_words(pk) != "":
		return preset_words(pk)
	return "Your own mix: " + Rules.summary(values) + "."


static func extras_words(on: Array) -> String:
	## "And the weather: …", "And the Charge: …", or both in a sentence
	var said: Array = EXTRA_ORDER.filter(func(k): return on.has(k)).map(func(k): return str(EXTRAS[k]))
	if said.is_empty():
		return ""
	return "And " + "; and ".join(said) + "."


static func _subsets(items: Array, n: int) -> Array:
	## every way to choose n of the items, in their order
	if n == 0:
		return [[]]
	var out: Array = []
	for i in items.size():
		for rest in _subsets(items.slice(i + 1), n - 1):
			out.append([items[i]] + rest)
	return out


static func preset_name(pk: String) -> String:
	## a preset's name, before its dash ("Foul Weather"; "Custom")
	return str(Rules.PRESET_NAMES.get(pk, pk)).get_slice("—", 0).strip_edges()


static func preset_words(pk: String) -> String:
	## a preset in a sentence ("" for Custom, or a preset with no sentence and no dash in its name)
	if PRESET_WORDS.has(pk):
		return str(PRESET_WORDS[pk])
	if pk != "custom":
		## a preset this screen has no sentence for (the rules lane's, say): the words after its name's dash
		var nm: String = str(Rules.PRESET_NAMES.get(pk, ""))
		if nm.contains("—"):
			var said: String = nm.get_slice("—", 1).strip_edges()
			return said.left(1).to_upper() + said.substr(1) + "."
	return ""


static func win_words(values: Dictionary, game_length: String = "standard", seat_count: int = 0) -> String:
	## the way to win, in a line, for this table (a Capital war's crowns counted for its seats). A war with
	## no round limit has no last round to lead at
	var how: String = str(values.get("victory", "domination"))
	if how == "domination" and game_length == "conquest":
		return "Hold 80% of the map, or be the last one standing. No round limit."
	if not WIN_WORDS.has(how):
		return Rules.label("victory", values.get("victory"))
	var said: String = str(WIN_WORDS[how])
	if how == "capitals":
		said = said % crowns_words(seat_count)
	var parts: Array = [said]
	var after: String = "No round limit." if game_length == "conquest" else str(LAST_ROUND.get(how, ""))
	if after != "":
		parts.append(after)
	if how != "domination":
		parts.append(AT_ONCE) ## (Points says it in its own words)
	return " ".join(parts)


static func crowns_needed(seat_count: int) -> int:
	## a Capital war's claim, as engine/victory.gd crowns_needed counts it: more than half the crowns and
	## never fewer than three, so both in a duel and all three at a table of three (probe v27s holds the two
	## to the same number on a real war)
	return mini(seat_count, maxi(3, seat_count / 2 + 1))


static func crowns_words(seat_count: int) -> String:
	## "three of the four crowns", "both crowns", "all three crowns"; unseated, the rule itself
	if seat_count < 2:
		return "more than half the crowns (three at least, both in a duel)"
	var need: int = crowns_needed(seat_count)
	if seat_count == 2:
		return "both crowns"
	var n: String = NUMBER[need] if need < NUMBER.size() else str(need)
	if need == seat_count:
		return "all %s crowns" % n
	return "%s of the %s crowns" % [n, NUMBER[seat_count] if seat_count < NUMBER.size() else str(seat_count)]


func _open_custom(more: Array = []) -> void:
	## every rule on one card; change any and the preset becomes Custom (unless it matches one)
	## (`more`: rows a probe adds, shaped as Rules.RULES's, to try the card with a rule that isn't in yet)
	if _custom != null and is_instance_valid(_custom):
		_custom.queue_free()
	var shade: ColorRect = preload("res://game/ui/confirm.gd").backdrop() ## (v2.7: soft and dark behind, as under a question)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(shade)
	_custom = shade
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Style.panel_box(18))
	panel.set_anchors_and_offsets_preset(PRESET_CENTER)
	panel.custom_minimum_size = Vector2(1180, 0)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	shade.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	panel.add_child(v)
	v.add_child(Style.label("The rules of this war", 26, Style.GOLD, "display"))
	var hint := Style.label("Standard is the war we balance around. Change anything you like.", 15, Style.PARCH, "italic")
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(hint)
	var helps: Array = []
	var picks: Array = []
	for r in Rules.RULES + more:
		var id: String = str(r["id"])
		var labels: Array = []
		var values: Array = []
		for c in r["choices"]:
			values.append(c[0])
			labels.append(str(c[1]))
		var row: Control = _option_row(str(r["name"]), labels, values, rules.get(id, values[0]), func(val):
			rules[id] = val
			if str(rules.get("victory", "")) == "capitals" and not bool(rules.get("capitals", true)):
				## v2.7: a war for the capitals has capitals: whichever of the two was just set, the other follows
				if id == "capitals":
					rules["victory"] = "domination"
				else:
					rules["capitals"] = true
				_refresh_rules()
				_open_custom()
				return
			_refresh_rules())
		row.tooltip_text = str(r["help"])
		for c in row.get_children():
			(c as Control).tooltip_text = str(r["help"])
		## what the rule does, beside it: nobody should have to hover to learn the game
		var help := Style.label(str(r["help"]), 13, Style.MUTED, "italic")
		help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		help.custom_minimum_size = Vector2(380, 0)
		help.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(help)
		v.add_child(row)
		helps.append(help)
		picks.append(row.get_child(1))
	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 12)
	var std := Style.chip("Back to Standard", func():
		rules = Rules.values_of("standard")
		_refresh_rules()
		_open_custom(), Style.PARCH, 15)
	std.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btns.add_child(std)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btns.add_child(sp)
	btns.add_child(Style.button("Done", func():
		shade.queue_free()
		_custom = null, 160, 20))
	v.add_child(btns)
	## (measured once it's laid out: a wrapped help's height is known then)
	custom_steps = -1
	get_tree().process_frame.connect(func(): _fit_custom(panel, v, hint, helps, picks), CONNECT_ONE_SHOT)


func _fit_custom(panel: Control, v: VBoxContainer, hint: Control, helps: Array, picks: Array) -> void:
	## v2.8: thirteen rules (the weather, the Charge) may run past a 783-high screen (Large text). Only then the card
	## gives way, a step at a time: the hint, then the air between rows, then the helps a size smaller, then the
	## pickers shorter; and if it still can't stand whole, its rules scroll between the title and the buttons
	if not is_instance_valid(panel) or not panel.is_inside_tree():
		return
	var steps: Array = [
		func(): hint.visible = false,
		func(): v.add_theme_constant_override("separation", 4),
		func():
			for h in helps:
				(h as Label).add_theme_font_size_override("font_size", 12),
		func():
			for o in picks:
				(o as Control).custom_minimum_size.y = 28,
	]
	custom_steps = 0
	for step in steps:
		if panel.get_combined_minimum_size().y <= size.y - 2.0 * CUSTOM_MARGIN:
			return
		(step as Callable).call()
		custom_steps += 1
	if panel.get_combined_minimum_size().y > size.y - 2.0 * CUSTOM_MARGIN:
		var scroll := ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		var rows_h := 0.0
		for h in helps:
			rows_h += (h as Control).get_parent().get_combined_minimum_size().y + 4.0
		scroll.custom_minimum_size.y = maxf(120.0, size.y - 2.0 * CUSTOM_MARGIN - (panel.get_combined_minimum_size().y - rows_h))
		var rows := VBoxContainer.new()
		rows.add_theme_constant_override("separation", 4)
		rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.add_child(rows)
		v.add_child(scroll)
		v.move_child(scroll, 2)
		for h in helps:
			(h as Control).get_parent().reparent(rows, false)
		custom_steps += 1


class _Swatch extends Control:
	const Style := preload("res://game/core/style.gd")
	var pid := "red"

	func _draw() -> void:
		Style.draw_shape(self, Style.seat_shape(pid), size * 0.5, 16.0, Style.seat_color(pid), Style.CREAM, 2.0)
