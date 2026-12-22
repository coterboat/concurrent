## v2.7 The Marshal's Road: the screen between wars. The campaign sheet on the left (the ten postings
## on their road, game/ui/tour_road.gd), the dispatch for the posting chosen on the right: who is
## waiting there, what the advisor says of it, what each medal asks, and the seal to break.
## Coming back from a posting's war it shows what the war earned: the medal struck into its place,
## the seal broken on the posting that opens, and the next one inviting.
## Reached from the title (`main.show_tour()`, the shell's door); it leaves by `main.show_title()`.
## v2.8: a second sheet, the Far Postings (the Road's second leg, game/tour/tour.gd LEG2), behind a tab beside Back:
## under seal until five of the Road are won, then two at a time; a war fought there comes back to that sheet.
extends Control

const Style := preload("res://game/core/style.gd")
const AssetHooks := preload("res://game/core/asset_hooks.gd") ## v2.8.8: the hooks for assets in review
const SessionScript := preload("res://game/core/session.gd")
const Tour := preload("res://game/tour/tour.gd")
const Road := preload("res://game/ui/tour_road.gd")
const Medal := preload("res://game/ui/tour_medal.gd")
const Types := preload("res://engine/types.gd")
const Setup := preload("res://engine/setup.gd")
const Sketch := preload("res://game/ui/tour_chart.gd")
const Ai := preload("res://engine/ai.gd")

const LEVEL_WORD := {"recruit": "Easy", "veteran": "Medium", "general": "Hard"}
const WAYS := {"capitals": "Capital War", "orders": "Secret Orders"} ## (the rules' own names for them)

var main: Control
var road: Control
var take_button: Button
var selected := ""
var anew: Button ## v2.11: a saved posting's other button: begin it again (null when none is saved)
var leg := 1 ## the sheet shown: 1 the Road, 2 the Far Postings
var prog := {} ## the shown leg's progress
var road_prog := {} ## the Road's own (the Far Postings' seals hang on it)
var leg_button: Button ## the tab to the other sheet
var result := {} ## the war just come back from, shown once
var news: Label ## the line under the title: what the last war earned, or what waits
var dispatch: VBoxContainer ## the chosen posting's page (the probe reads it)
var chart: Control ## the posting's map on its page, as the war opens (the probe reads it)
var _tally: HBoxContainer
var _head: HBoxContainer ## the title's row (B-025: what the page's room is measured under)
var _brief: Label ## the advisor's word on the chosen posting (B-025: the last thing to give when a page is too tall)
var _fit_seq := 0
var _maps := {}
var _touched := false ## the player has chosen a posting themselves since the screen opened
var _spoken := {} ## briefings already heard on this visit


var _music_was := "" ## v2.8.8: the music playing before the Road's took over ("" when it didn't)


func _exit_tree() -> void:
	AssetHooks.road_music_out(Audio, _music_was)


func _ready() -> void:
	_music_was = AssetHooks.road_music_in(Audio) ## v2.8.8: the Road's music once installed (asset_hooks.gd)
	Tour.credit_tutorial() ## v2.8: a tutorial won before the Road counted it, credited the once (and shown as a war's result is)
	road_prog = Tour.progress()
	result = Tour.fresh()
	if not result.is_empty() and Tour.posting(str(result.get("posting", ""))).is_empty():
		result = {}
	if not result.is_empty() and Tour.leg_of(str(result.get("posting", ""))) == 2:
		leg = 2 ## (back from a war on the Far Postings: their sheet)
	prog = road_prog if leg == 1 else Tour.leg2_progress()
	var bg := TextureRect.new()
	bg.texture = Style.tex("res://assets/tex/wood.webp")
	bg.stretch_mode = TextureRect.STRETCH_TILE
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	bg.modulate = Color(0.42, 0.39, 0.37)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var root := MarginContainer.new()
	root.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		root.add_theme_constant_override("margin_" + side, 34 if side == "left" or side == "right" else 22)
	add_child(root)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	root.add_child(v)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 22)
	v.add_child(head)
	_head = head
	var titles := VBoxContainer.new()
	titles.add_theme_constant_override("separation", 0)
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(titles)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 22)
	titles.add_child(top)
	top.add_child(Style.label("The Marshal's Road", 40, Style.CREAM, "display"))
	_tally = HBoxContainer.new()
	_tally.add_theme_constant_override("separation", 8)
	_tally.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top.add_child(_tally)
	news = Style.label("", 19, Style.PARCH, "italic")
	news.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	titles.add_child(news)
	if not Tour.leg2().is_empty():
		leg_button = Style.button("", func(): show_leg(2 if leg == 1 else 1), 0)
		leg_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		head.add_child(leg_button)
	var back := Style.button("Back", func(): main.show_title(), 140)
	back.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	head.add_child(back)

	var cols := HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 22)
	v.add_child(cols)
	_sheet = cols
	_new_road()
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", Style.panel_box(16))
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.custom_minimum_size = Vector2(440, 0)
	cols.add_child(panel)
	dispatch = VBoxContainer.new()
	dispatch.add_theme_constant_override("separation", 8)
	panel.add_child(dispatch)

	cols.move_child(panel, -1)
	_fill_tally()
	_leg_words()
	if result.is_empty():
		_rest()
	else:
		_ceremony()
	resized.connect(_fit_soon)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.45)


var _sheet: HBoxContainer


func _new_road() -> void:
	## the sheet for the leg shown, in its place left of the dispatch
	if road != null:
		road.queue_free()
	road = Road.new()
	road.leg = leg
	road.road_prog = road_prog
	road.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	road.size_flags_stretch_ratio = 1.62
	_sheet.add_child(road)
	_sheet.move_child(road, 0)
	road.picked.connect(func(id):
		_touched = true
		choose(id, true))


func _rest() -> void:
	## the sheet at rest: the next posting inviting, its page open
	var next: String = _next()
	road.show_progress(prog, "", next, road_prog)
	var list: Array = Tour.postings_of(leg)
	var on: String = Tour.posting_of(SessionScript.save_summary()) ## v2.11: a posting's war saved half-way opens the Road at its page
	if on != "" and Tour.leg_of(on) == leg and _is_open(on):
		next = on
	choose(next if next != "" else (str(list[0]["id"]) if leg == 2 and not Tour.leg2_open(road_prog) else str(list[-1]["id"])))
	news.text = _standing_line()


func show_leg(n: int) -> void:
	## v2.8: turn to the other sheet (the Road, or the Far Postings)
	if n == leg or (n == 2 and Tour.leg2().is_empty()):
		return
	leg = n
	prog = road_prog if leg == 1 else Tour.leg2_progress()
	_new_road()
	_fill_tally()
	_leg_words()
	_rest()


func _leg_words() -> void:
	if leg_button == null:
		return
	if leg == 1:
		leg_button.text = Tour.LEG2_NAME + "  ›"
		leg_button.tooltip_text = "The Road's second leg: %s" % ("open" if Tour.leg2_open(road_prog) else "under seal until %d postings of the Road are won" % Tour.LEG2_OPENS)
	else:
		leg_button.text = "‹  The Road"
		leg_button.tooltip_text = "The ten postings to the marshal's baton"


func _open_ids() -> Array:
	return Tour.open_ids(prog) if leg == 1 else Tour.leg2_open_ids(road_prog, prog)


func _is_open(id: String) -> bool:
	return _open_ids().has(id)


func _next(after: String = "") -> String:
	return Tour.next_id(prog, after) if leg == 1 else Tour.leg2_next(road_prog, prog, after)


# ------------------------------------------------------------------ coming back from a war

func _ceremony() -> void:
	## the Road as it stood before the war, then what the war changed, a beat at a time
	var id: String = str(result["posting"])
	var was: String = str(result.get("was", ""))
	var medal: String = str(result.get("medal", ""))
	var raised: bool = int(Tour.RANK.get(medal, 0)) > int(Tour.RANK.get(was, 0))
	var after: Dictionary = prog
	var before: Dictionary = prog.duplicate(true)
	before[id]["medal"] = was
	before[id]["tries"] = maxi(0, int(before[id]["tries"]) - 1)
	before[id]["wins"] = maxi(0, int(before[id]["wins"]) - (1 if bool(result.get("won", false)) else 0))
	if was == "":
		before[id]["rounds"] = 0
	prog = before ## (the page and the tally as they stood, until the medal is struck)
	_fill_tally()
	road.show_progress(before, id, "", road_prog)
	choose(id)
	news.text = _result_line()
	Tour.seen()
	var tw := create_tween()
	tw.tween_interval(0.7)
	tw.tween_callback(func():
		prog = after
		var next: String = str(result.get("next", ""))
		road.show_progress(prog, selected, next, road_prog)
		if raised:
			road.strike(id, was)
			Audio.sfx("fortune_gained", -4.0)
		var wait := 0.75 if raised else 0.0
		for o in result.get("opened", []):
			road.break_seal(str(o), wait)
			wait += 0.35
		if not (result.get("opened", []) as Array).is_empty():
			get_tree().create_timer(0.75 if raised else 0.05).timeout.connect(func(): Audio.sfx(AssetHooks.sfx_or("seal_break", "seal", Audio.has_sfx), -5.0))
		if bool(result.get("baton", false)):
			get_tree().create_timer(1.0).timeout.connect(func():
				road.hand_baton()
				Audio.sfx("fanfare_order", -4.0))
		_fill_tally()
		choose(selected)) ## (its page again: the medal it now holds)
	tw.tween_interval(2.4)
	tw.tween_callback(func():
		## and on to the posting that waits, unless the player has already gone looking
		var next: String = str(result.get("next", ""))
		if not _touched and next != "" and next != selected and str(result.get("medal", "")) != "":
			choose(next))


func _result_line() -> String:
	var name_text: String = str(result.get("name", ""))
	var medal: String = str(result.get("medal", ""))
	var was: String = str(result.get("was", ""))
	var out := ""
	var best: String = str(result.get("best", was))
	if medal == "":
		out = "No medal on %s this time. It stays open: fight it again when you are ready." % name_text
	elif bool(result.get("credited", false)):
		## v2.8: a tutorial won before the Road counted it
		out = "%s: Bronze, for the tutorial you won on its ground. Silver and gold are still there to earn." % name_text
	elif bool(result.get("tutorial", false)) and int(Tour.RANK[medal]) > int(Tour.RANK.get(was, 0)):
		## v2.8: the tutorial is First Command's ground and rival, so its win is the posting's
		out = "%s: %s, won in the tutorial. The Road goes on from there." % [name_text, str(Tour.MEDAL_NAMES[medal])]
	elif int(Tour.RANK[medal]) > int(Tour.RANK.get(was, 0)):
		out = "%s: %s, in %s." % [name_text, str(Tour.MEDAL_NAMES[medal]), Style.plural(int(result.get("rounds", 0)), "round")]
	elif medal == best:
		out = "%s: %s again." % [name_text, str(Tour.MEDAL_NAMES[medal]).to_lower()]
	else:
		out = "%s: %s this time. The %s you hold there stands." % [name_text, str(Tour.MEDAL_NAMES[medal]).to_lower(), str(Tour.MEDAL_NAMES.get(best, "medal")).to_lower()]
	if medal != "" and not bool(result.get("won", true)):
		out += " The war was lost, but the task was done."
	var opened: Array = []
	for o in result.get("opened", []):
		opened.append(str(Tour.posting(str(o)).get("name", "")))
	if not opened.is_empty():
		out += " The seal is broken on %s." % " and ".join(opened)
		## v2.8.1 (a first-time player, 9 Dec): the seal broken was III while the card open beside it was II, the posting
		## that comes first, and the line read as if III were next. The one that waits is named when it isn't the one opened
		var next: String = str(result.get("next", ""))
		if next != "" and not (result.get("opened", []) as Array).has(next) and str(Tour.posting(next).get("name", "")) != "":
			out += " Next on the Road: %s." % str(Tour.posting(next).get("name", ""))
	if bool(result.get("baton", false)):
		out += " Every posting is won. The baton is yours."
	if bool(result.get("leg2_opened", false)):
		out += " And the seals are broken on %s." % Tour.LEG2_NAME
	if bool(result.get("leg2_done", false)):
		out += " Every one of %s is won." % Tour.LEG2_NAME
	return out


func _standing_line() -> String:
	if leg == 2:
		var far: Array = Tour.leg2()
		var won2: int = int(Tour.medals_in(far, prog)["won"])
		if not Tour.leg2_open(road_prog):
			return "%d more postings, farther afield. Their seals break once %d postings of the Road are won (%d won so far)." % [far.size(), Tour.LEG2_OPENS, int(Tour.medals(road_prog)["won"])]
		if Tour.leg2_done(prog):
			return "Every one of %s is won. The medals can still be bettered." % Tour.LEG2_NAME
		var nx: Dictionary = Tour.posting(_next())
		return "%s of %s still to win. Next: %s, on %s." % [str(far.size() - won2), Tour.LEG2_NAME, str(nx.get("name", "")), Tour.place_of(nx)]
	var m: Dictionary = Tour.medals(prog)
	if Tour.baton(prog):
		return "Every posting is won, and the baton is yours. The medals can still be bettered."
	if int(m["won"]) == 0:
		return "Ten postings stand between you and a marshal's baton. Two are open at a time."
	var next: Dictionary = Tour.posting(Tour.next_id(prog))
	return "%s on the Road. Next: %s, on %s." % [Style.plural(Tour.POSTINGS.size() - int(m["won"]), "posting") + " still", str(next.get("name", "")), Tour.place_of(next)]


func _fill_tally() -> void:
	for c in _tally.get_children():
		c.queue_free()
	var list: Array = Tour.postings_of(leg)
	var m: Dictionary = Tour.medals_in(list, prog)
	## v2.8.1: the count names what it counts (the play critic on b2a5766: the sealed far sheet's "0 of 5 won" stood
	## over "(4 so far)", two counts of different things side by side)
	var of_what: String = "far postings" if leg == 2 else "postings"
	_tally.add_child(Style.label("%d of %d %s won" % [int(m["won"]), list.size(), of_what], 19, Style.GOLD, "bold"))
	for kind in ["gold", "silver", "bronze"]:
		if int(m[kind]) == 0:
			continue
		var md: Control = Medal.new()
		md.medal = kind
		md.custom_minimum_size = Vector2(24, 30)
		md.tooltip_text = "%s: %d" % [str(Tour.MEDAL_NAMES[kind]), int(m[kind])]
		_tally.add_child(md)
		_tally.add_child(Style.label("%d" % int(m[kind]), 19, Style.CREAM, "bold"))


# ------------------------------------------------------------------ the dispatch

func choose(id: String, by_hand: bool = false) -> void:
	var p: Dictionary = Tour.posting(id)
	if p.is_empty():
		return
	selected = id
	road.select(id)
	for c in dispatch.get_children():
		c.queue_free()
	var open: bool = _is_open(id)
	var mine: Dictionary = prog.get(id, {})
	dispatch.add_child(Style.label("POSTING %s   ·   %s" % [Tour.number_of(id), Tour.place_of(p).to_upper()], 15, Style.GOLD, "bold"))
	var title := Style.label(str(p["name"]), 30, Style.CREAM, "display")
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dispatch.add_child(title)
	var task := Style.label(str(p["task"]), 19, Style.PARCH, "italic")
	task.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dispatch.add_child(task)
	chart = null
	if open and str(mine.get("medal", "")) == "":
		## v2.8.6 (round 6, L3): an open posting not yet won says the Road's rule: more than one stands open, in any order
		var rule := Style.label(Tour.open_rule_words(leg == 2), 15, Style.MUTED, "italic")
		rule.name = "OpenRule"
		rule.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dispatch.add_child(rule)
	if open:
		_page(p, mine)
		dispatch.add_child(_chart(p))
	else:
		_sealed_page()
		var grow := Control.new()
		grow.size_flags_vertical = Control.SIZE_EXPAND_FILL
		dispatch.add_child(grow)
	var words := "Take the posting" if int(mine.get("tries", 0)) == 0 else "Fight it again"
	var can := open and Tour.playable(p)
	## v2.11: a posting whose war is saved is gone on with, not taken again (it offered to start a new war over it)
	var on: Dictionary = SessionScript.save_summary()
	var here: bool = can and not on.is_empty() and Tour.posting_of(on) == str(p.get("id", ""))
	if here:
		words = "Continue, round %s" % on.get("round", "?")
	if not open:
		words = "Under seal"
	elif not can:
		words = "Not in this build yet"
	take_button = Style.button(words, func(): main.continue_game() if here else take(), 0, 24)
	take_button.custom_minimum_size = Vector2(0, 66)
	take_button.disabled = not can
	if not open:
		## v2.8.1: a sealed posting's button is no plate at all, just its words, dim (the play critic on b2a5766: the
		## greyed plate still looked pressable)
		take_button.add_theme_stylebox_override("disabled", Style.flat(Color(0, 0, 0, 0), Color(Style.MUTED, 0.3), 1, 6, 14))
		take_button.add_theme_color_override("font_disabled_color", Color(Style.MUTED, 0.6))
	if can:
		## v2.8.6 (round 6, L7): the wax seal is what a sealed posting wears; an open one's button wears the posting's own
		## mark, so "Fight it again" never reads as locked
		take_button.icon = Style.icon(take_icon(p))
		take_button.expand_icon = true
		take_button.add_theme_constant_override("icon_max_width", 42)
	dispatch.add_child(take_button)
	anew = null
	if here:
		anew = Style.chip("Or begin it again from the first round", func(): take(), Style.PARCH, 15)
		dispatch.add_child(anew)
	_fit_soon()
	if by_hand and open:
		_speak(id)


const PAGE_GAP := 8 ## between the page's lines, where it has the room
const PAGE_GAPS := [5, 3] ## ...and where it hasn't, tighter by steps
const BRIEF_SIZE := 18
const BRIEF_SIZES := [16, 15]


func _fit_soon() -> void:
	## the page's words are wrapped once the screen has laid them out: measure it then (two frames on), the last
	## page asked for only
	_fit_seq += 1
	var mine: int = _fit_seq
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if mine == _fit_seq and is_inside_tree():
		fit_page()


func page_room() -> float:
	## the height the page may take: the screen, less its margins, the title's row and the panel's own frame
	var panel: PanelContainer = dispatch.get_parent()
	var sb: StyleBox = panel.get_theme_stylebox("panel")
	return size.y - 44.0 - _head.size.y - 10.0 - sb.get_margin(SIDE_TOP) - sb.get_margin(SIDE_BOTTOM)


func fit_page() -> void:
	## B-025 (the playtester on bb21007, 1440×900 at Large text: a 1252×782 screen): the Crown Besieged's page, four
	## commanders in two rows and the rule that two postings stand open, stood 14 px taller than the screen had, and
	## its panel and the Road's sheet beside it ran off the window's foot (the baton's page by 18). A page that is
	## too tall for its screen closes up its lines, then sets the advisor's word a size or two smaller; one that
	## fits is left as it was. It is measured again when the window changes
	if dispatch == null or _head == null:
		return
	var brief: Label = _brief if _brief != null and is_instance_valid(_brief) and not _brief.is_queued_for_deletion() else null
	var gaps: Array = [PAGE_GAP] + PAGE_GAPS
	var sizes: Array = [BRIEF_SIZE] + BRIEF_SIZES
	var steps: Array = [] ## [gap, brief's size], loosest first
	for g in gaps:
		steps.append([g, BRIEF_SIZE])
	if brief != null:
		for z in BRIEF_SIZES:
			steps.append([gaps[-1], z])
	var room: float = page_room()
	for st in steps:
		dispatch.add_theme_constant_override("separation", int(st[0]))
		if brief != null:
			brief.add_theme_font_size_override("font_size", int(st[1]))
		if dispatch.get_combined_minimum_size().y <= room:
			break


static func take_icon(p: Dictionary) -> String:
	var ic: String = str(p.get("icon", ""))
	return AssetHooks.posting_icon(p, ic if ic != "" and ic != "seal" else "flag") ## (v2.8.8: its own icon once installed)


func _page(p: Dictionary, mine: Dictionary) -> void:
	## who waits there
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 14)
	flow.add_theme_constant_override("v_separation", 4)
	dispatch.add_child(flow)
	for r in Tour.rivals_of(p):
		var chip := HBoxContainer.new()
		chip.add_theme_constant_override("separation", 7)
		chip.tooltip_text = str(r["blurb"])
		var pic := TextureRect.new()
		pic.texture = Style.portrait(str(r["id"]))
		pic.custom_minimum_size = Vector2(46, 46)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.mouse_filter = Control.MOUSE_FILTER_PASS
		chip.add_child(pic)
		var who := VBoxContainer.new()
		who.add_theme_constant_override("separation", -3)
		who.alignment = BoxContainer.ALIGNMENT_CENTER
		who.mouse_filter = Control.MOUSE_FILTER_PASS
		## his name in his colour on the map (the seats follow the rivals' order: blue, green, gold, violet)
		var k: int = (p["rivals"] as Array).find(str(r["id"])) + 1
		who.add_child(Style.label(str(r["name"]), 17, Style.seat_color(str(Setup.SEAT_IDS[k])).lightened(0.42), "bold"))
		who.add_child(Style.label(str(LEVEL_WORD.get(str(r["level"]), "")), 14, Style.MUTED, "italic"))
		chip.add_child(who)
		flow.add_child(chip)
	## the advisor's word on it
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", Style.flat(Color(0.03, 0.045, 0.08, 0.85), Color(Style.GOLD, 0.35), 1, 6, 12))
	dispatch.add_child(box)
	var bh := HBoxContainer.new()
	bh.add_theme_constant_override("separation", 12)
	box.add_child(bh)
	var adv := TextureRect.new()
	adv.texture = Style.portrait("advisor")
	adv.custom_minimum_size = Vector2(64, 64)
	adv.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	adv.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	adv.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	bh.add_child(adv)
	var brief := Style.label(str(p["brief"]), BRIEF_SIZE, Style.CREAM)
	_brief = brief
	brief.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	brief.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bh.add_child(brief)
	var facts := Style.label(_facts(p), 14, Style.MUTED, "italic")
	facts.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dispatch.add_child(facts)
	## what each medal asks, the ones held lit
	var held: int = int(Tour.RANK.get(str(mine.get("medal", "")), 0))
	var first := true
	for term in p["terms"]:
		var kind: String = str(term["medal"])
		var got: bool = held >= int(Tour.RANK[kind])
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var md: Control = Medal.new()
		md.medal = kind
		md.dim = not got
		md.custom_minimum_size = Vector2(30, 38)
		md.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(md)
		var text: String = str(term["text"])
		var line := Style.label("%s   %s%s" % [str(Tour.MEDAL_NAMES[kind]), "" if first else "And: ", text if first else text.left(1).to_lower() + text.substr(1)], 17, Style.CREAM if got else Style.PARCH, "bold" if got else "body")
		line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(line)
		dispatch.add_child(row)
		first = false
	var record := "Not yet fought."
	var saved: Dictionary = SessionScript.save_summary()
	if not saved.is_empty() and Tour.posting_of(saved) == str(p.get("id", "")):
		record = "You are on it now: its war is saved at round %s." % saved.get("round", "?")
	var tries: int = int(mine.get("tries", 0))
	if str(mine.get("medal", "")) != "" and bool(mine.get("tutorial", false)):
		## v2.8: First Command's medal earned in the tutorial (its ground, its rival)
		record = "Your best: %s, earned in the tutorial. Fight the posting itself for a better one." % str(Tour.MEDAL_NAMES[str(mine["medal"])]).to_lower() 			if str(mine["medal"]) != "gold" else "Gold, earned in the tutorial. Nothing more to win here."
	elif str(mine.get("medal", "")) != "":
		record = "Your best: %s, in %s. Fought %s." % [str(Tour.MEDAL_NAMES[str(mine["medal"])]).to_lower(), Style.plural(int(mine.get("rounds", 0)), "round"), "once" if tries == 1 else "%d times" % tries]
	elif tries > 0:
		record = "Fought %s. No medal yet." % ("once" if tries == 1 else "%d times" % tries)
	dispatch.add_child(Style.label(record, 15, Style.GOLD if str(mine.get("medal", "")) != "" else Style.MUTED, "italic"))


func _chart(p: Dictionary) -> Control:
	## the posting's sketch map, in the room left above the seal: as the war opens when its lands are already
	## held (a fixed start), else the ground alone; the land or region its medals ask for outlined in gold.
	## It takes what room the page has, and steps aside where that's too little to read
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", Style.flat(Color(0.02, 0.03, 0.05, 0.55), Color(Style.GOLD, 0.25), 1, 6, 2))
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var path: String = Tour.map_of(p)
	if not _maps.has(path):
		_maps[path] = Types.MapDef.from_file(path)
	var m: Types.MapDef = _maps[path]
	var world: Types.World = Types.World.empty_from_map(m)
	var cfg: Dictionary = Tour.config_for(str(p["id"]))
	var sc: Dictionary = cfg.get("scenario", {})
	if sc.has("start"):
		var seats: Array = (cfg["seats"] as Array).map(func(x): return {"id": str(x["id"]), "name": str(x["name"])})
		m.capitals = bool(cfg.get("capitals", true)) ## (the crowns are founded only where the table has capitals)
		world = Setup.scenario_world(m, seats, sc["start"])
	## the prize: every land and region a medal names, the first of them written on the sketch
	var keys: Array = []
	var labels: Array = []
	for term in p["terms"]:
		for c in term["all"]:
			var kind: String = str(c[0])
			if kind in ["land", "kept"] and m.get_territory(str(c[1])) != null:
				if not keys.has(str(c[1])):
					keys.append(str(c[1]))
				if labels.is_empty():
					labels.append(["land", str(c[1]), m.get_territory(str(c[1])).display_name])
			elif kind in ["region", "region_from"] and m.region_bonus.has(str(c[1])):
				for t in m.territory_ids():
					if m.get_territory(str(t)).region == str(c[1]) and not keys.has(str(t)):
						keys.append(str(t))
				if labels.is_empty():
					labels.append(["region", str(c[1]), str(m.region_names.get(str(c[1]), str(c[1])))])
	## and every land the briefing names that isn't written yet (Lowmeadow, where the Commodore has massed; Camp
	## Hale), in cream: named on the page, so found on the sketch, but not what the medals ask for
	var brief_words: String = str(p.get("brief", ""))
	for t in m.territory_ids():
		var nm: String = m.get_territory(str(t)).display_name
		var written := false
		for lb in labels:
			written = written or (str(lb[0]) == "land" and str(lb[1]) == str(t))
		if not written and _names(brief_words, nm.substr(4) if nm.begins_with("The ") else nm):
			labels.append(["land", str(t), nm, "named"])
	var sketch: Control = Sketch.new()
	sketch.setup(m, world, keys, labels, str(p["id"]))
	frame.add_child(sketch)
	frame.resized.connect(func():
		sketch.visible = frame.size.y >= 80.0
		frame.self_modulate.a = 1.0 if sketch.visible else 0.0) ## (and no empty box where it stood)
	chart = sketch
	return frame


static func _names(text: String, name: String) -> bool:
	## does `text` name `name` as a word of its own (case and all: "Camp Hale", not "a gate" for The Gate)?
	if name.length() < 3:
		return false
	var at := text.find(name)
	while at >= 0:
		var before: String = text[at - 1] if at > 0 else " "
		var after: String = text[at + name.length()] if at + name.length() < text.length() else " "
		if not (before.to_lower() != before.to_upper() or after.to_lower() != after.to_upper()):
			return true
		at = text.find(name, at + 1)
	return false


func _sealed_page() -> void:
	var seal := TextureRect.new()
	seal.texture = Style.icon("seal")
	seal.custom_minimum_size = Vector2(0, 150)
	seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	seal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	dispatch.add_child(seal)
	var words := "These orders are under seal. Win one of the postings open to you, and the next seal on the Road breaks."
	if leg == 2:
		words = "These orders are under seal. Win one of the far postings open to you, and the next seal breaks." if Tour.leg2_open(road_prog) \
			else "These orders are under seal until %d postings of the Road are won (%d won so far)." % [Tour.LEG2_OPENS, int(Tour.medals(road_prog)["won"])]
	var why := Style.label(words, 18, Style.PARCH)
	why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	why.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dispatch.add_child(why)


func _facts(p: Dictionary) -> String:
	## the war in a line: its map, how many sit down, how long, and what's unusual about it
	var path: String = Tour.map_of(p)
	if not _maps.has(path):
		_maps[path] = Types.MapDef.from_file(path)
	var m: Types.MapDef = _maps[path]
	var sc: Dictionary = Tour.spec_of(p)
	var rounds: int = int(sc.get("rounds", Setup.rounds_for(m)))
	var bits: Array = [m.display_name, "%d commanders" % ((p["rivals"] as Array).size() + 1), "%d rounds" % rounds]
	bits.append(str(WAYS.get(str(p.get("victory", "")), "Standard rules")))
	if sc.has("hold"):
		bits.append("the lands already held")
	if bool((p.get("table", {}) as Dictionary).get("weather", false)):
		bits.append("weather") ## (v2.8: storms, mud and snow, the rules lane's)
	if sc.has("pact"):
		var sworn: int = (sc["pact"][0] as Array).size()
		bits.append("the other %s sworn together" % ["", "one", "two", "three", "four", "five"][clampi(sworn, 0, 5)] if sworn > 2 else "the two sworn together")
	## a handicap, either way, in words
	var inc: Dictionary = sc.get("income", {})
	var hand: Array = []
	for who in inc.keys():
		var n: int = int(inc[who])
		var whom: String = "us" if str(who) == "you" else str(Ai.COMMANDERS.get(str(who), {}).get("name", str(who))).split(" ")[-1]
		var count: String = ["no", "one", "two", "three", "four", "five"][absi(n)] if absi(n) <= 5 else str(absi(n))
		if n != 0 and hand.is_empty():
			hand.append("%s %s recruit%s a round for %s" % [count, "more" if n > 0 else "fewer", "" if absi(n) == 1 else "s", whom])
		elif n != 0:
			hand.append("%s %s for %s" % [count, "more" if n > 0 else "fewer", whom])
	if not hand.is_empty():
		bits.append(", ".join(hand))
	return " · ".join(bits)


func _speak(id: String) -> void:
	## the advisor reads the dispatch aloud, once a visit, when the line has a voice (it has none
	## until a review batch is accepted: the words stand without it)
	var path := "res://assets/voice/advisor/tour_%s.mp3" % id
	if _spoken.has(id) or not ResourceLoader.exists(path):
		return
	_spoken[id] = true
	Audio.voice(path, true)


func take() -> void:
	var p: Dictionary = Tour.posting(selected)
	if p.is_empty() or not _is_open(selected) or not Tour.playable(p):
		return
	var last: Dictionary = Settings.get_value("last_setup", {})
	var face := "player"
	for s in last.get("seats", []):
		if typeof(s) == TYPE_DICTIONARY and str((s as Dictionary).get("kind", "")) == "human":
			face = str((s as Dictionary).get("portrait", "player"))
			break
	var cfg: Dictionary = Tour.config_for(selected, str(last.get("name", "You")), face)
	main.new_war(func(): main.start_game(cfg)) ## (asks first when a war is saved, as New Game does)


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	match event.keycode:
		KEY_ESCAPE:
			accept_event()
			main.show_title()
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			accept_event()
			if take_button != null and not take_button.disabled:
				Audio.sfx("click")
				take()
		KEY_LEFT, KEY_DOWN, KEY_RIGHT, KEY_UP:
			accept_event()
			var step: int = 1 if event.keycode in [KEY_RIGHT, KEY_UP] else -1
			var list: Array = Tour.postings_of(leg)
			var i: int = clampi(Tour.index_of(selected) + step, 0, list.size() - 1)
			_touched = true
			choose(str(list[i]["id"]), true)
