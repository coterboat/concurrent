extends Control

const Style := preload("res://game/core/style.gd")
const SessionScript := preload("res://game/core/session.gd")

const LivingPainting := preload("res://game/ui/living_painting.gd")

const COL_W := 420 ## the buttons' column
const GAP := 10

var main: Control
var notice := "" ## v2.5: a line under the buttons (a saved war that couldn't be opened)
var fade_in := true ## up out of the dark at a launch; false when the title arrives over another screen (main.gd)
## v2.7: the title is laid for the eye. One button is lit, the one this player most likely wants: the saved
## war, or a first-timer's tutorial. The Road is a card of its own, the largest thing in the column. The
## rest stand two to a row beneath
var primary: Button ## the lit one (null when there is no saved war and the tutorial has been seen)
var road_button: Button ## the doors, when their screens are in the build (main.has_tour, main.has_record)
var record_button: Button
## v2.8: the player's rank, in the top-right corner, when the record lane's badge is in the build (its own
## Control: it reads the career itself, sizes itself, and hides itself or shows the first rank before any war)
const RANK_BADGE := "res://game/ui/rank_badge.gd"
var rank_path := RANK_BADGE ## (a var, so a probe can stand one in)
const BADGE_PX := 19 ## (its words at the small doors' size; the insignia scales with them)
var rank_badge: Control
var _art: Control
var _t := 0.0
var _living := false


func _ready() -> void:
	## v1.9: the war room breathes (a looping film over the painting) when there is one
	var lp: Control = LivingPainting.new()
	lp.setup("res://assets/art/splash_title.webp", "res://assets/video/title_loop.ogv")
	_living = LivingPainting.has_film("res://assets/video/title_loop.ogv")
	_art = lp
	add_child(_art)
	var shade := TextureRect.new()
	shade.texture = _gradient()
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var col := VBoxContainer.new()
	col.set_anchors_preset(PRESET_LEFT_WIDE)
	col.offset_left = 90
	col.offset_right = 620
	col.offset_top = 0
	col.offset_bottom = 0
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", GAP)
	add_child(col)

	var title := Style.label("CONCURRENT", 84, Style.CREAM, "display")
	title.add_theme_constant_override("outline_size", 10)
	title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
	col.add_child(title)
	var rule := Style.rule(300, 5)
	rule.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	col.add_child(rule)
	var tag := Style.label("Every empire marches at once. The world is there for the taking.\nStrip a border bare, and someone walks right in.", 22, Style.PARCH, "italic")
	col.add_child(tag)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 14)
	col.add_child(gap)

	var info: Dictionary = SessionScript.save_summary() ## (v2.5: {} for a save that can't be read: no Continue to nowhere)
	## v2.8: the tutorial is the lit door until it's won, not only until it's begun (v2.7 put it out the moment it
	## was opened, so a first-timer who left it halfway came back to a title with nothing lit). Won is the Road's
	## First Command earned (a tutorial won counts as that posting: the tour lane), or, without the Road, a war
	## seen through after the tutorial was opened. Once it's won, the Road is the lit door
	var seen: bool = bool(Settings.get_value("seen_tutorial", false))
	var road: Dictionary = road_state(str(main.tour_data)) if main != null and main.has_tour() else {}
	var done: bool = tutorial_won(road, seen, wars_seen_through())
	if not info.is_empty():
		primary = _wide("Continue  ·  %s, round %s" % [info.get("map", ""), info.get("round", "?")], func(): main.continue_game(), 68, 23)
		col.add_child(primary)
	if not done:
		var tut := _wide("Finish the Tutorial" if seen else "First time? Play the Tutorial", func(): _tutorial(), 68 if primary == null else 56, 23 if primary == null else 21)
		if primary == null:
			primary = tut
		col.add_child(tut)
	if main != null and main.has_tour():
		road_button = _road_card(road)
		var posts: Array = road.get("postings", [])
		if primary == null and done and int(road.get("won", 0)) < posts.size():
			primary = road_button ## (lit, it's first in the column, as the lit door always is)
		## v2.8.1 (a first-time player, 9 Dec): the Road stands above New War whatever is lit. It went under New War
		## when a Continue came in, so a hand going back to where the Road had been opened a New War
		col.add_child(road_button)
	col.add_child(_wide("New War", func(): main.show_setup(), 56, 21)) ## (v2.7: one game is a war, everywhere)
	if primary != null:
		Style.light(primary)
		if primary == road_button:
			_hide_words(road_button) ## (the card draws its own words: lit, its plate as under the mouse, its words still unseen)

	## the rest, two to a row
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", GAP)
	grid.add_theme_constant_override("v_separation", GAP)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	col.add_child(grid)
	if done:
		grid.add_child(_small("Tutorial", func(): _tutorial()))
	grid.add_child(_small("How to Play", func(): main.show_howto()))
	if main != null and main.has_record():
		record_button = _small("Service Record", func(): main.show_record())
		grid.add_child(record_button)
	grid.add_child(_small("Settings", func(): main.open_settings()))
	grid.add_child(_small("Quit", func(): get_tree().quit()))
	if notice != "":
		var nl := Style.label(notice, 18, Style.PARCH, "italic")
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nl.custom_minimum_size = Vector2(COL_W, 0)
		col.add_child(nl)

	_badge()
	## the version and the credit, one line in the bottom-right corner (v2.7: no dedication, Alex: "keep it
	## like a normal game")
	var credit := Style.label("%s  ·  A SameTime conquest game  ·  art & sound made with Ludo.ai" % (str(main.VERSION) if main != null else ""), 15, Color(Style.MUTED, 0.8), "italic")
	credit.name = "Credit"
	credit.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	credit.set_anchors_preset(PRESET_BOTTOM_RIGHT)
	credit.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	credit.offset_right = -28
	credit.offset_left = -28
	credit.offset_top = -44
	credit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(credit)
	if fade_in:
		modulate.a = 0.0
		create_tween().tween_property(self, "modulate:a", 1.0, 0.6)


func _wide(text: String, cb: Callable, height: int, font: int) -> Button:
	var b := Style.button(text, cb, COL_W, font)
	b.custom_minimum_size = Vector2(COL_W, height)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return b


func _small(text: String, cb: Callable) -> Button:
	## (50 high: 45 real pixels on a 1366×768 laptop at Large text, the smallest the title is drawn)
	var b := Style.button(text, cb, 0, 19)
	b.custom_minimum_size = Vector2((COL_W - GAP) / 2.0, 50)
	return b


static func tutorial_won(road: Dictionary, seen: bool, wars: int) -> bool:
	## the tutorial no longer the door to light: the Road's first posting earned (where the Road is in the build),
	## or the tutorial opened and a war of the player's own seen through since
	var posts: Array = road.get("postings", [])
	if not posts.is_empty() and str((posts[0] as Dictionary).get("medal", "")) != "":
		return true
	## v2.8.5 (the director, round 5: "First time? Play the Tutorial" was still the first door for a Major with a war
	## finished): a war of the player's own seen through is enough, tutorial opened or not. It stays two to a row
	return wars > 0


static func wars_seen_through() -> int:
	## the career's count of wars seen to their end (the record lane's file), 0 without it
	var path := "res://game/core/career.gd"
	if not ResourceLoader.exists(path):
		return 0
	var career: Script = load(path)
	for m in career.get_script_method_list():
		if str(m.get("name", "")) == "read":
			var c: Variant = career.call("read")
			return int((c as Dictionary).get("wars", 0)) if typeof(c) == TYPE_DICTIONARY else 0
	return 0


func _badge() -> void:
	## the rank badge (docs/v28/shell.md, the seam agreed with the record lane: game/ui/rank_badge.gd, theirs): only
	## when there's a rank to wear (its static worn(): the player's own record, a war in it), at the title's size, its
	## name beside it; a click opens the service record. Anchored top-right 28 px in, growing left and down from its
	## own size
	if not ResourceLoader.exists(rank_path):
		return
	var sc: Script = load(rank_path)
	if sc == null or not sc.can_instantiate():
		return
	for m in sc.get_script_method_list():
		if str(m.get("name", "")) == "worn" and not bool(sc.call("worn")):
			return
	var badge: Variant = sc.new()
	if not badge is Control:
		if badge is Node:
			(badge as Node).free()
		return
	var c: Control = badge
	for pr in c.get_property_list():
		match str(pr.get("name", "")):
			"font_size":
				c.set("font_size", BADGE_PX)
			"words":
				c.set("words", true)
	if c.has_signal("pressed") and main != null and main.has_record():
		c.connect("pressed", func(): main.show_record())
	c.name = "RankBadge"
	c.set_anchors_preset(PRESET_TOP_RIGHT)
	c.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	c.grow_vertical = Control.GROW_DIRECTION_END
	c.offset_left = -28
	c.offset_right = -28
	c.offset_top = 28
	c.offset_bottom = 28
	add_child(c)
	rank_badge = c


func _hide_words(b: Button) -> void:
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, Color(0, 0, 0, 0))


const ROAD_PAD_TOP := 19.0
const ROAD_PAD_BOTTOM := 21.0


func _road_card(state: Dictionary) -> Button:
	## The Marshal's Road: the game's centrepiece, so a card rather than a button: its name in the display
	## face, where the player stands on it, and its postings as a row of medals. The button keeps its text
	## (unseen: the card draws its own words) for whoever looks for it by name
	var b := _wide("The Marshal's Road", func(): main.show_tour(), 100, 22)
	_hide_words(b)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	row.offset_left = 22
	row.offset_right = -22
	## v2.8.7 (the director, rounds 6 and 7: the name sat on the crimson line at 1440×900, the medals on the one below):
	## the words stand inside the plate's painted frame (the gilt edge and the crimson line inside it reach about 16 px
	## in from the card's rect: measured on the shot), not on it
	row.offset_top = ROAD_PAD_TOP
	row.offset_bottom = -ROAD_PAD_BOTTOM
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 14)
	b.add_child(row)
	var flag := TextureRect.new()
	flag.texture = Style.icon("flag")
	flag.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	flag.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	flag.custom_minimum_size = Vector2(58, 58)
	flag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(flag)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(v)
	var name_l := Style.label("The Marshal's Road", 25, Style.GOLD, "display")
	name_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(name_l)
	var sub := Style.label(road_line(state), 16, Style.PARCH, "italic")
	sub.name = "RoadLine"
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	## (v2.7, the gate's pre-walk: a fresh Road's line was cut, "…to a marshal's bat". It wraps now, and the card
	## grows to hold it, whatever a posting is called)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(sub)
	## v2.8.5 (a second-evening player, a Major: "what the Road gives me beyond merit, and why I would follow it
	## rather than play a free war"): what following it is, in one line
	if int(state.get("won", 0)) < (state.get("postings", []) as Array).size() or (state.get("postings", []) as Array).is_empty():
		var gives := Style.label(ROAD_GIVES, 15, Style.MUTED, "italic")
		gives.name = "RoadGives"
		gives.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gives.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(gives)
	row.minimum_size_changed.connect(func(): _road_height.call_deferred(b, row))
	var posts: Array = state.get("postings", [])
	if not posts.is_empty():
		var pips := _Pips.new()
		pips.posts = posts
		pips.custom_minimum_size = Vector2(0, 16)
		pips.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(pips)
	return b


func _road_height(b: Button, row: Control) -> void:
	## the Road's card stands 100 high, or as tall as its words need (the row's padding above and below)
	if is_instance_valid(b) and is_instance_valid(row):
		b.custom_minimum_size.y = maxf(100.0, ceilf(row.get_combined_minimum_size().y) + ROAD_PAD_TOP + ROAD_PAD_BOTTOM)


static func road_state(tour_data: String) -> Dictionary:
	## where the player stands on the Road, from the tour's own file (docs/V27_PLAN.md, contract 3b):
	## {"postings": [{"name", "medal"}], "won": n, "next": name}. Empty when that file isn't in the build
	## or doesn't answer as the contract says: the card then says what the Road is, and no more
	if not ResourceLoader.exists(tour_data):
		return {}
	var tour: Script = load(tour_data)
	if tour == null:
		return {}
	var list: Variant = tour.get_script_constant_map().get("POSTINGS", [])
	if typeof(list) != TYPE_ARRAY or (list as Array).is_empty():
		return {}
	var progress: Dictionary = {}
	for m in tour.get_script_method_list():
		if str(m.get("name", "")) == "progress":
			var got: Variant = tour.call("progress")
			if typeof(got) == TYPE_DICTIONARY:
				progress = got
	var posts: Array = []
	var won := 0
	var next := ""
	for po in list:
		if typeof(po) != TYPE_DICTIONARY:
			continue
		var done: Variant = progress.get(str((po as Dictionary).get("id", "")), {})
		var medal: String = str((done as Dictionary).get("medal", "")) if typeof(done) == TYPE_DICTIONARY else ""
		var nm: String = str((po as Dictionary).get("name", ""))
		posts.append({"name": nm, "medal": medal})
		if medal != "":
			won += 1
		elif next == "":
			next = nm
	return {"postings": posts, "won": won, "next": next}


const ROAD_GIVES := "Wars set for you: a briefing, a task, three medals. Each win opens the next."


static func road_line(state: Dictionary) -> String:
	var posts: Array = state.get("postings", [])
	var n: int = posts.size()
	var won: int = int(state.get("won", 0))
	if n == 0:
		return "A ladder of postings, each a war with its own orders."
	if won == 0:
		var count: String = _count_word(n, "posting")
		## (one line on the card, under its name, the Marshal's Road: "a marshal's baton" ran past it)
		return "%s%s, from a first command to the baton." % [count.left(1).to_upper(), count.substr(1)]
	if won >= n:
		return "Every posting won. The medals can still be bettered."
	var next: String = str(state.get("next", ""))
	return "%d of %d won.%s" % [won, n, (" Next: %s." % next) if next != "" else ""]


static func _count_word(n: int, what: String) -> String:
	var words := ["no", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve"]
	return "%s %s%s" % [words[n] if n < words.size() else str(n), what, "" if n == 1 else "s"]


func _tutorial() -> void:
	main.new_war(func():
		Settings.set_value("seen_tutorial", true)
		main.start_tutorial(), true) ## v2.5: asks first when a war is saved


func _process(delta: float) -> void:
	## A slow drift over the war table (the film moves on its own: a gentler drift then)
	_t += delta * (0.5 if _living else 1.0)
	var s := 1.06 + 0.02 * sin(_t * 0.07)
	_art.pivot_offset = _art.size * 0.5
	_art.scale = Vector2(s, s)
	_art.position = Vector2(sin(_t * 0.05) * 18.0, cos(_t * 0.04) * 10.0)


func _gradient() -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, Color(0.02, 0.03, 0.06, 0.93))
	g.set_color(1, Color(0.02, 0.03, 0.06, 0.05))
	g.add_point(0.45, Color(0.02, 0.03, 0.06, 0.62))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill_from = Vector2(0, 0.5)
	t.fill_to = Vector2(1, 0.5)
	t.width = 256
	t.height = 16
	return t


class _Pips extends Control:
	## the Road's postings in order, a medal apiece: gold, silver or bronze where one is won, a ring where
	## none is yet, and the next one to fight ringed in cream
	const Style := preload("res://game/core/style.gd")
	const MEDALS := {"gold": Color(0.93, 0.74, 0.3), "silver": Color(0.79, 0.81, 0.85), "bronze": Color(0.74, 0.47, 0.25)}
	var posts: Array = []

	func _draw() -> void:
		var r := 5.5
		var step := 19.0
		var y: float = size.y * 0.5
		var next_marked := false
		for i in posts.size():
			var c := Vector2(r + 1.0 + i * step, y)
			var medal: String = str((posts[i] as Dictionary).get("medal", ""))
			if MEDALS.has(medal):
				draw_circle(c, r, MEDALS[medal])
				draw_arc(c, r, 0.0, TAU, 20, Color(0, 0, 0, 0.45), 1.0, true)
			elif not next_marked:
				next_marked = true
				draw_arc(c, r, 0.0, TAU, 20, Style.CREAM, 2.0, true)
			else:
				draw_arc(c, r - 0.5, 0.0, TAU, 20, Color(Style.PARCH, 0.4), 1.5, true)
