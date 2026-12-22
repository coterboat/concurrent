extends Control

const Style := preload("res://game/core/style.gd")
const Tour := preload("res://game/tour/tour.gd")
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
## v2.9.1 (round 8, F1: after his first war the Tutorial button went into the grid, every row moved, and Quit stood
## where Settings had: his click on "Settings" closed the game without a word). Settings and Quit stand in a row of
## their own at the foot of the column, in the same place on every title, and nothing else is ever drawn there
var settings_button: Button
var credits_button: Button ## v2.11
var quit_button: Button
var tutorial_done := -1 ## -1: read from the career and the Road; 0 or 1: a probe's stand-in
const FOOT := 118 ## the foot row's top, from the bottom of the screen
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
	lp.opening = fade_in ## v2.11: at a launch the camera comes back from the harbour window to the whole table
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
	col.offset_bottom = -(FOOT + GAP) ## (centred in the room above the foot row)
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
	var done: bool = tutorial_won(road, seen, wars_seen_through()) if tutorial_done < 0 else tutorial_done == 1
	if not info.is_empty():
		primary = _wide("Continue  ·  %s, round %s" % [_saved_name(info), info.get("round", "?")], func(): main.continue_game(), 68, 23)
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
	var foot := HBoxContainer.new()
	foot.name = "Foot"
	foot.add_theme_constant_override("separation", GAP)
	foot.set_anchors_preset(PRESET_BOTTOM_LEFT)
	foot.offset_left = 90
	foot.offset_top = -FOOT
	foot.offset_bottom = -FOOT + 50
	foot.offset_right = 90 + COL_W
	add_child(foot)
	settings_button = _small("Settings", func(): main.open_settings())
	foot.add_child(settings_button)
	quit_button = _small("Quit", func(): get_tree().quit())
	foot.add_child(quit_button)
	if notice != "":
		var nl := Style.label(notice, 18, Style.PARCH, "italic")
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nl.custom_minimum_size = Vector2(COL_W, 0)
		col.add_child(nl)

	_badge()
	_last_war()
	## the version and the credit, one line in the bottom-right corner (v2.7: no dedication, Alex: "keep it
	## like a normal game")
	var credit := Style.label("%s  ·  A SameTime conquest game  ·  art & sound made with Ludo.ai" % (str(main.VERSION) if main != null else ""), 15, Color(Style.MUTED, 0.8), "italic")
	credit.name = "Credit"
	credit.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	credit.set_anchors_preset(PRESET_BOTTOM_RIGHT)
	credit.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	credit.offset_right = -28 - 108
	credit.offset_left = -28 - 108
	credit.offset_top = -53
	credit.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(credit)
	## v2.11: the credits page, beside the line that stood for one
	credits_button = Style.chip("Credits", func(): main.show_credits(), Style.PARCH, 16)
	credits_button.name = "Credits"
	credits_button.tooltip_text = button_tip("Credits")
	credits_button.set_anchors_preset(PRESET_BOTTOM_RIGHT)
	credits_button.offset_left = -28 - 94
	credits_button.offset_right = -28
	credits_button.offset_top = -18 - 50 ## (50, as the title's other small buttons)
	credits_button.offset_bottom = -18
	add_child(credits_button)
	if fade_in:
		modulate.a = 0.0
		create_tween().tween_property(self, "modulate:a", 1.0, 0.6)
		if solo or (main != null and get_tree().current_scene == main):
			_picture_first()


## v2.11: at a launch the opening picture has the screen to itself for a breath, then the title comes up over it. Any key,
## click or movement brings the title at once (and does nothing else: no door opens unseen). Not under a probe (it isn't
## the main scene) unless the probe sets `solo`; not when the picture is a still or the old film, nor with Gentle.
const SOLO_SECS := 2.4
var solo := false
var _curtain: Control


func _picture_first() -> void:
	var lp: Control = _art.get("living")
	if lp == null or str(lp.mode) != "full" or not (lp.spec.get("camera", {}) as Dictionary).has("open"):
		return
	_curtain = Control.new()
	_curtain.name = "Curtain"
	_curtain.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_curtain.mouse_filter = Control.MOUSE_FILTER_STOP
	for c in get_children():
		if c != _art and c is CanvasItem:
			(c as CanvasItem).modulate.a = 0.0
	add_child(_curtain)
	_curtain.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton or (e is InputEventMouseMotion and (e as InputEventMouseMotion).relative.length() > 2.0):
			curtain_up(0.25))
	get_tree().create_timer(SOLO_SECS).timeout.connect(curtain_up.bind(0.9))


func curtain_up(secs: float) -> void:
	if not is_instance_valid(_curtain) or _curtain.is_queued_for_deletion():
		return
	_curtain.queue_free()
	var tw := create_tween().set_parallel(true)
	for c in get_children():
		if c != _art and c != _curtain and c is CanvasItem:
			tw.tween_property(c, "modulate:a", 1.0, secs)


func _input(e: InputEvent) -> void:
	if is_instance_valid(_curtain) and not _curtain.is_queued_for_deletion() and e is InputEventKey and e.pressed:
		curtain_up(0.25)
		if not Style.is_fullscreen_key(e):
			get_viewport().set_input_as_handled()


static func button_tip(text: String) -> String:
	## v2.9.1 (round 9, G: "hovering the title buttons showed nothing"): what each door opens, said on hover
	if text.begins_with("Continue"):
		return "Back to the war you left, at the round it had reached."
	if text.contains("Tutorial"):
		return "A short war on a small map, the advisor explaining each step as it comes: recruits, orders, the seal, the battles."
	if text.begins_with("The Marshal's Road"):
		return "A run of postings, each a war with its own task. Win one and the next opens."
	if text.begins_with("New War"):
		return "Choose a map, how long the war runs, your rivals and the table's rules, then start."
	if text.begins_with("How to Play"):
		return "Every rule, a page each: orders, battles, digging in, cards, Fortune, capitals and the ways to win."
	if text.begins_with("Service Record"):
		return "Your rank, your medals and every war you have fought."
	if text.begins_with("Settings"):
		return "Sound, text size, battle speed, the 3D land and the rest."
	if text.begins_with("Credits"):
		return "Who made the game, what it is made with, and the licences."
	if text.begins_with("Quit"):
		return "Close the game. A war in progress is kept at the round it had reached."
	return ""


func _wide(text: String, cb: Callable, height: int, font: int) -> Button:
	var b := Style.button(text, cb, COL_W, font)
	b.tooltip_text = button_tip(text)
	b.custom_minimum_size = Vector2(COL_W, height)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	return b


func _small(text: String, cb: Callable) -> Button:
	## (50 high: 45 real pixels on a 1366×768 laptop at Large text, the smallest the title is drawn)
	var b := Style.button(text, cb, 0, 19)
	b.tooltip_text = button_tip(text)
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


var last_war: Label ## v2.10: the last war, in a line over the credit (null when there is none)


func _last_war() -> void:
	## v2.10 (the second session): the pause between wars remembers the last one (game/ui/last_war.gd)
	var path := "res://game/core/career.gd"
	if not ResourceLoader.exists(path):
		return
	var c: Variant = load(path).call("read")
	var words: String = load("res://game/ui/last_war.gd").of_career(c) if typeof(c) == TYPE_DICTIONARY else ""
	if words == "":
		return
	last_war = Style.label(words, 17, Style.PARCH, "italic")
	last_war.name = "LastWar"
	last_war.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	last_war.set_anchors_preset(PRESET_BOTTOM_RIGHT)
	last_war.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	last_war.offset_right = -28
	last_war.offset_left = -28
	last_war.offset_top = -104
	last_war.offset_bottom = -76 ## (its own line, above the credit's)
	last_war.add_theme_constant_override("outline_size", 6)
	last_war.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	last_war.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(last_war)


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
		loading_then(func(): main.start_tutorial()), true) ## v2.5: asks first when a war is saved


var loading: Control = null ## v2.9.1: the "Loading" veil while the war is built (the probe reads it)


func loading_then(start: Callable) -> void:
	## v2.9.1 (round 8, F11: "the first click on the tutorial button seemed to do nothing for ~14 s with no loading
	## sign; my repeat click then landed on the map and opened a Beacon popup"): the word comes up at once, drawn
	## before the war is built, and every click made while it is built is caught, there and just after
	if loading != null:
		return
	loading = Control.new()
	loading.name = "Loading"
	loading.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	loading.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.06, 0.55)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loading.add_child(dim)
	var l := Style.label("Loading the war…", 34, Style.GOLD, "display")
	l.name = "Word"
	l.set_anchors_and_offsets_preset(PRESET_CENTER)
	l.grow_horizontal = Control.GROW_DIRECTION_BOTH
	l.grow_vertical = Control.GROW_DIRECTION_BOTH
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_constant_override("outline_size", 8)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	loading.add_child(l)
	add_child(loading)
	var tree: SceneTree = get_tree()
	await tree.process_frame
	await tree.process_frame ## (the frame with the word in it is drawn before the long one)
	## the clicks made during the long frame arrive in the next: a shield over the new screen takes them, and goes
	## by itself two frames on (this screen is gone by then)
	var shield := _Shield.new()
	shield.name = "LoadingShield"
	shield.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	shield.mouse_filter = Control.MOUSE_FILTER_STOP
	if main != null and is_instance_valid(main):
		main.add_child(shield)
	start.call()
	if main != null and is_instance_valid(main) and shield.is_inside_tree():
		main.move_child(shield, main.get_child_count() - 1)


class _Shield extends Control:
	var frames := 0

	func _process(_d: float) -> void:
		frames += 1
		if frames > 2:
			queue_free()


func _process(delta: float) -> void:
	## A slow drift over the war table (the film moves on its own: a gentler drift then). v2.11: the living picture has
	## its own camera, and a player who asked for stills has a still
	if _art.get("living") != null or _art.shows() == "still":
		_art.scale = Vector2.ONE
		_art.position = Vector2.ZERO
		return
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


static func _saved_name(info: Dictionary) -> String:
	## v2.11: the war Continue goes back to: a posting by its own name (it said the map's alone), else its map's
	var p: Dictionary = Tour.posting(Tour.posting_of(info))
	return str(info.get("map", "")) if p.is_empty() else str(p["name"])
