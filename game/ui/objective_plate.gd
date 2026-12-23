## v2.7 the war's own ways to win, on the table (the war lane, docs/v27/war.md). A plate under the round's own, top
## left, in the strip the map keeps clear:
##   SECRET ORDERS  your sealed order on parchment: its name, how near you are (a bar, and in its own words), the
##                  whole order when you look at it; while you look (hover, or click to keep it open) its lands are
##                  lit on the map. It opens with a flourish the first time you sit down to your sheet
##                  (objective_reveal.gd), and again when it gives way to a new one. A rival's stays sealed: the
##                  advisor says, once for each, that one is close to something, never what. In hotseat each
##                  commander sees only their own, and only on their own turn (ObjectiveFacts.viewer).
##   A CAPITAL WAR  the crowns: which land, who holds it, how many win. One crown short, a warning that can't be
##                  missed: the plate goes crimson, a banner crosses the map as the orders open, and it's the
##                  advisor's first page until it's answered.
##   THE CLAIM      (rules 24) reaching the goal as a round ends is a claim, and the war ends as the next round ends
##                  unless it's broken. Its own state, louder than one short: the plate says who has claimed and
##                  what breaks it (in Secret orders the claim reveals the order: a public panel under the plate
##                  shows it, its lands lit on a look); the advisor's first page. The banner for a claim made
##                  or broken is the voices lane's stage's (table_talk.gd: BREAK THE CLAIM, HOLD THE CROWNS, the
##                  advisor's relief): this plate raises its own only where the stage hasn't told it, and for
##                  "one crown short", which nobody else says. Said once a round, never twice.
## game_screen.gd makes one and gives it the screen (attach); the command bar asks it for the advisor's pages
## (with_counsel); the watcher's plate stands under it (bottom). Display only.
extends Node

const ClaimGuard := preload("res://game/core/claim_guard.gd")
const Style := preload("res://game/core/style.gd")
const AssetHooks := preload("res://game/core/asset_hooks.gd") ## v2.8.8: the hooks for assets in review
const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Session := preload("res://game/core/session.gd")
const Facts := preload("res://game/ui/objective_facts.gd")
const ObjectiveBar := preload("res://game/ui/objective_bar.gd")
const Reveal := preload("res://game/ui/objective_reveal.gd")

const WIDE := 250.0 ## the plate's width (the strip the map keeps clear, at 1252 wide)
const PARCH := Color(0.93, 0.87, 0.74, 0.97)
const INK := Color(0.14, 0.09, 0.05)
const CRIMSON_INK := Color(0.5, 0.12, 0.07)
const PLANNING := [Session.Phase.OPENING, Session.Phase.PLANNING, Session.Phase.MANEUVER]
const CROWN_BANNER_MS := 5000 ## v2.9.3: a crown's news crossing the map stands this long at most, in real time
const BANNER_AFTER := 2.4 ## seconds into the orders before a warning crosses the map (the phase's banner first)

var gs: Control
var panel: PanelContainer
var claim_panel: PanelContainer ## Secret orders: a rival's claim, his order revealed to the table
var mode := "" ## "" nothing to show | "orders" | "crowns"
var pinned := false ## the order kept open by a click
var reveal: Control ## the order being opened, while it is
var shown_order: Dictionary = {} ## what the plate shows (the probe reads these)
var shown_crowns: Array = []
var shown_claims: Array = [] ## the claimants whose claim the screen shows
var short: Array = [] ## the commanders one crown short, as the plate shows them
var claim: Dictionary = {} ## a Capital war's standing claim, as the plate shows it: {"by", "since"}
var banner_said: Array = [] ## the banners crossed this war, by kind: "claim" | "broken" | "short" (the probe reads it)
var stage_said: Array = [] ## ...and the news left to the voices lane's stage, which had told it ("claim" | "broken")
var _box: VBoxContainer
var _cbox: VBoxContainer
var _head: Label
var _title: Label
var _seal: TextureRect
var _bar: Control
var _words: Label
var _text: Label
var _hint: Label
var _rows: VBoxContainer
var _warn: Label
var _hover := false
var _lit: Array = [] ## the lands lit on the map now
var _dirty := true
var _sig := ""
var _csig := ""
var _seen := {} ## viewer -> the order they last saw opened (kind|title|was)
var _bar_of := "" ## v2.11: whose progress the bar shows
var _done_seen := {} ## viewer -> how far along they last saw it
var _frozen := {} ## the orders and claims as the battles began (the report mustn't run ahead of itself)
var _warned := {} ## "viewer|rival" -> the round the advisor said the rival was close
var _said := {} ## "viewer|what" -> true: a banner's news already told that viewer
var _news: Array = [] ## the round's news waiting for its moment, the most pressing first
var _banner_due := -1.0
var _flash_until := 0 ## msec: the order's lands lit as it lands on the table, until then
var _pulse := 0.0


func attach(p_gs: Control) -> void:
	gs = p_gs
	panel = _plate()
	panel.mouse_entered.connect(func():
		_hover = true
		_dirty = true)
	panel.mouse_exited.connect(func():
		_hover = false
		_dirty = true)
	panel.gui_input.connect(_on_click)
	_box = panel.get_child(0)
	claim_panel = _plate()
	_cbox = claim_panel.get_child(0)
	gs.session.changed.connect(func(): _dirty = true)
	gs.session.phase_changed.connect(_on_phase)
	gs.cinema.shown.connect(func(): _dirty = true) ## (a crown changes hands on the plate as it falls in the report)


func _plate() -> PanelContainer:
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	p.custom_minimum_size = Vector2(WIDE, 0)
	p.visible = false
	gs.add_child(p)
	gs.move_child(p, gs.roster.get_index()) ## over the map, under everything that opens over the table
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(v)
	return p


func bottom() -> float:
	## where the plates end (the watcher's plate stands under them)
	var y := 0.0
	for p in [panel, claim_panel]:
		if p != null and (p as Control).visible:
			y = maxf(y, (p as Control).position.y + (p as Control).size.y)
	return y


# ================================================================ every frame

func _process(delta: float) -> void:
	if gs == null or gs.session == null or gs.session.world == null or gs.is_queued_for_deletion():
		return
	var s: Node = gs.session
	var want := "orders" if Facts.orders_war(s) else ("crowns" if Facts.capital_war(s) else "")
	if want != mode:
		mode = want
		_sig = ""
		_csig = ""
		_dirty = true
	if mode == "":
		if panel.visible or claim_panel.visible:
			panel.visible = false
			claim_panel.visible = false
		return
	if _dirty:
		_dirty = false
		if mode == "orders":
			_fill_orders(s)
			_fill_claims(s)
		else:
			_fill_crowns(s)
			claim_panel.visible = false
	_place()
	if mode == "orders":
		_maybe_reveal(s)
	## v2.9.3 (the fourth Capital-war player: "ONE CROWN FROM VICTORY" sat over Vale and Wold for 90 s, through a click,
	## as round 2's recruits waited; its tween counts game time, which a slow machine stretches): it goes after
	## CROWN_BANNER_MS of real time, or at the first click
	for c in gs.get_children():
		if c.has_meta("crown_banner") and not c.is_queued_for_deletion() and c.has_meta("born") \
				and (Time.get_ticks_msec() - int(c.get_meta("born")) > CROWN_BANNER_MS or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)):
			c.queue_free()
	if _banner_due > 0.0:
		_banner_due -= delta
		if _banner_due <= 0.0:
			_cross(s)
	var alarm: Array = []
	if mode == "crowns" and panel.visible and (not short.is_empty() or not claim.is_empty()):
		alarm.append(panel)
	if claim_panel.visible:
		alarm.append(claim_panel)
	if not alarm.is_empty():
		_pulse += delta
		var k: float = 0.5 + 0.5 * sin(_pulse * 4.0)
		for p in alarm:
			var sb: StyleBox = (p as Control).get_theme_stylebox("panel")
			if sb is StyleBoxFlat:
				(sb as StyleBoxFlat).border_color = Style.CRIMSON.lerp(Color(1, 0.45, 0.3), k)
				(p as Control).queue_redraw()


func _place() -> void:
	## under the round's plate, whatever its height at this text size; a revealed claim under that
	var round_plate: Control = gs._plate_map.get_parent().get_parent()
	var at := Vector2(round_plate.position.x, round_plate.position.y + round_plate.size.y + 8.0)
	if not panel.position.is_equal_approx(at):
		panel.position = at
	var below := Vector2(at.x, (panel.position.y + panel.size.y + 8.0) if panel.visible else at.y)
	if not claim_panel.position.is_equal_approx(below):
		claim_panel.position = below


func _on_phase(ph: int) -> void:
	_dirty = true
	pinned = false
	_unlight()
	var s: Node = gs.session
	if not (ph in PLANNING):
		## v2.9.3 (the second Capital-war player: "ONE CRTHE BATTLESICTORY", shot 109): a crown's news crossing the map goes
		## when the planning does, before the report's own banners come up under it
		for c in gs.get_children():
			if c.has_meta("crown_banner"):
				c.queue_free()
	if ph == Session.Phase.RESOLVING:
		## every sheet sealed, the round not yet fought: each order and claim as it stands, so the battle report doesn't
		## run ahead of itself on the plate (a claim made this round is news when the report is done)
		_frozen = {"orders": {}, "claims": Facts.claimants(s), "crown_claim": Facts.crown_claim(s)}
		for seat in s.seats:
			_frozen["orders"][str(seat["id"])] = Facts.orders(s, str(seat["id"]))
	elif ph == Session.Phase.RECAP or ph in PLANNING:
		_frozen = {}
	if ph == Session.Phase.PLANNING and mode != "":
		_round_opens(s)


func _when(s: Node) -> String:
	## "this round" while it's being written; at the round's report, the round that's coming ("next round", as the
	## report itself says it)
	return "next round" if s.phase in [Session.Phase.RECAP, Session.Phase.MANEUVER] else "this round"


func _round_end(s: Node) -> String:
	return "the next round's end" if s.phase in [Session.Phase.RECAP, Session.Phase.MANEUVER] else "this round's end"


func _reporting(s: Node) -> bool:
	return not _frozen.is_empty() and not (s.phase in PLANNING) and s.phase != Session.Phase.RECAP


# ================================================================ Secret orders

func _order(s: Node, pid: String) -> Dictionary:
	if _reporting(s) and (_frozen["orders"] as Dictionary).has(pid):
		return _frozen["orders"][pid]
	return Facts.orders(s, pid)


func _claimants(s: Node) -> Array:
	return _frozen["claims"] if _reporting(s) else Facts.claimants(s)


func _fill_orders(s: Node) -> void:
	var v: String = Facts.viewer(s)
	var o: Dictionary = _order(s, v) if v != "" else {}
	var show: bool = not o.is_empty() and s.phase != Session.Phase.GAME_OVER and s.phase != Session.Phase.PASS
	if not show:
		panel.visible = false
		shown_order = {}
		_unlight()
		return
	if _sig != "orders":
		_build_orders()
		_sig = "orders"
	shown_order = o
	panel.visible = true
	var claimed: bool = _claimants(s).has(v)
	_head.text = "YOUR CLAIM STANDS" if claimed else "YOUR SEALED ORDER"
	_head.add_theme_color_override("font_color", Color(0.55, 0.4, 0.05) if claimed else Color(0.42, 0.26, 0.1))
	_title.text = str(o.get("title", ""))
	var of: int = int(o.get("of", 0))
	var done: int = int(o.get("done", 0))
	## v2.11 (two at one computer, 22 Dec: "Finn's card says 2 of 5, but the bar is still at about 3.4, shrinking from Eve's 4":
	## her secret progress, on his card): a card in other hands starts at its own commander's mark and moves from nobody else's
	_bar.set_to(float(done) / float(maxi(of, 1)), of, _bar_of != v or not _done_seen.has(v))
	if _bar_of != v:
		_bar.flash = 0.0
	_bar_of = v
	_words.text = ("Done, and the table knows it. Hold it through %s and the war is yours." % _round_end(s) if claimed else Facts.progress_words(s, o))
	if _reporting(s):
		## v2.11 (the same player: "still stands", under the report of the capital taken): the plate waits for the round to be
		## told, and says that it does
		_words.text = "As this round opened: " + ("your claim stood. Held through the round's end, the war is yours." if claimed else Facts.progress_words(s, o) + ".")
	elif claimed and str(s.winner) == v: ## (v2.11: not before the report has told it: it gave the last battle away)
		## v2.9.3 (the second Secret-orders player: "Hold it through the next round's end" on the report of the round that won
		## the war): held, and said so
		_words.text = "Done, and held through the round's end: the war is yours."
	_words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if claimed or _reporting(s) else TextServer.AUTOWRAP_OFF
	_words.custom_minimum_size.x = WIDE - 20.0 if claimed or _reporting(s) else 0.0
	_text.text = str(o.get("text", "")) + (("\n" + Facts.holding(s, o)) if claimed else "")
	var open: bool = _hover or pinned
	if _text.visible != open:
		_fit()
	_text.visible = open
	_hint.visible = open
	_hint.text = ("Click to put it away." if pinned else "Click to keep it open.") if not (o.get("lands", []) as Array).is_empty() else ("Click to put it away." if pinned else "")
	panel.tooltip_text = "" if open else "%s: %s" % [str(o.get("title", "")), str(o.get("text", ""))]
	panel.add_theme_stylebox_override("panel", Style.flat(PARCH, Style.GOLD if claimed else Color(0.45, 0.18, 0.1), 3 if claimed else 2, 8, 10))
	if panel.size.y > panel.get_combined_minimum_size().y + 2.0:
		panel.reset_size.call_deferred() ## (v2.11: opened and shut, it kept an empty strip at its foot)
	## a round's gains (or losses), shown as the orders open: the bar moves, and a mark rises off it
	if _done_seen.has(v) and int(_done_seen[v]) != done and s.phase in PLANNING:
		_gained(done - int(_done_seen[v]))
	if s.phase in PLANNING or not _done_seen.has(v):
		_done_seen[v] = done
	if (open or Time.get_ticks_msec() < _flash_until) and s.phase in PLANNING:
		_light(o.get("lands", []))
	elif _lit_by == "plate":
		_unlight()


func _fill_claims(s: Node) -> void:
	## a rival's claim on the war: his order, revealed to everyone, and what breaks it
	var v: String = Facts.viewer(s)
	var them: Array = _claimants(s).filter(func(p): return str(p) != v)
	if v == "" and not s.is_human(str(s.planner)):
		them = _claimants(s) ## (no one at the sheet: every claim is everyone's)
	## v2.9.3 (the release-candidate run's Secret-orders player: on the report of the round that ended the war, "Break it
	## next round… Unbroken, the war ends with the next round"): once the war is won the claim has nothing left to ask
	var show: bool = not them.is_empty() and not (s.phase in [Session.Phase.GAME_OVER, Session.Phase.PASS, Session.Phase.NONE, Session.Phase.DRAFT]) \
		and (str(s.winner) == "" or _reporting(s)) ## (v2.11: and it stands till the report has told the round out: it vanished half-way, giving the end away)
	if not show:
		claim_panel.visible = false
		shown_claims = []
		_csig = ""
		return
	var sig: String = JSON.stringify(them.map(func(p): return [p, _order(s, str(p))])) + _when(s)
	claim_panel.visible = true
	if sig == _csig:
		return
	_csig = sig
	shown_claims = them
	for c in _cbox.get_children():
		_cbox.remove_child(c)
		c.queue_free()
	claim_panel.add_theme_stylebox_override("panel", Style.flat(Color(0.06, 0.02, 0.02, 0.94), Style.CRIMSON, 2, 8, 10))
	for pid in them:
		var o: Dictionary = _order(s, str(pid))
		var head := Style.label("%s CLAIMS THE WAR" % _short(s, str(pid)).to_upper(), 15, Style.CRIMSON.lightened(0.4), "display")
		head.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cbox.add_child(head)
		_cbox.add_child(_quiet("%s order, revealed:" % Style.owns(s.name_of(str(pid)), true)))
		var t := Style.label(str(o.get("title", "")), 18, Style.GOLD, "display")
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cbox.add_child(t)
		_cbox.add_child(_wrap(str(o.get("text", "")), 15, Style.CREAM, ""))
		_cbox.add_child(_wrap("Break it %s: " % _when(s) + Facts.breaks(s, str(pid), o).substr(0, 1).to_lower() + Facts.breaks(s, str(pid), o).substr(1), 15, Style.CRIMSON.lightened(0.45), "bold"))
		_cbox.add_child(_quiet("Unbroken, the war ends with %s." % ("the next round" if s.phase in [Session.Phase.RECAP, Session.Phase.MANEUVER] else "this round")))
	claim_panel.tooltip_text = "A claim is made when an order is done as a round ends, and the table is told it. Held through the next round's end, it wins the war."
	if not claim_panel.mouse_entered.is_connected(_claim_look):
		claim_panel.mouse_entered.connect(_claim_look)
		claim_panel.mouse_exited.connect(func(): _unlight())
	claim_panel.size = Vector2(WIDE, 0)
	claim_panel.reset_size.call_deferred()


func _claim_look() -> void:
	## a look at a revealed claim lights the lands that break it
	var s: Node = gs.session
	if not (s.phase in PLANNING) or shown_claims.is_empty():
		return
	var lands: Array = _order(s, str(shown_claims[0])).get("lands", [])
	if lands.is_empty():
		lands = Array(MapLib.player_territory_ids(s.world, str(shown_claims[0]))) ## (a Wide Realm: any of his lands)
	_light(lands, "claim")


func _wrap(t: String, fs: int, color: Color, kind: String) -> Label:
	var l := Style.label(t, fs, color, kind if kind != "" else "body")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(WIDE - 20.0, 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _clear() -> void:
	## out of the layout at once (a freed row still counts until the frame ends, and the plate would keep its height)
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()


func _fit() -> void:
	## a plate standing on its own never shrinks by itself: fitted to its words once they're laid out
	if panel != null:
		panel.size = Vector2(WIDE, 0)
		panel.reset_size.call_deferred()


func _build_orders() -> void:
	_clear()
	panel.add_theme_stylebox_override("panel", Style.flat(PARCH, Color(0.45, 0.18, 0.1), 2, 8, 10))
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(top)
	_seal = TextureRect.new()
	_seal.texture = Style.icon("seal")
	_seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_seal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_seal.custom_minimum_size = Vector2(34, 34)
	_seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(_seal)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", -3)
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(tv)
	_head = Style.label("YOUR SEALED ORDER", 12, Color(0.42, 0.26, 0.1), "display")
	_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv.add_child(_head)
	_title = Style.label("", 19, CRIMSON_INK, "display")
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title.clip_text = true
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	tv.add_child(_title)
	_bar = ObjectiveBar.new()
	_bar.ink = CRIMSON_INK
	_box.add_child(_bar)
	_words = Style.label("", 15, INK, "bold")
	_words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(_words)
	_text = Style.label("", 15, INK)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(WIDE - 20.0, 0)
	_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_text.visible = false
	_box.add_child(_text)
	_hint = Style.label("", 13, Color(0.42, 0.26, 0.1), "italic")
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint.visible = false
	_box.add_child(_hint)


func _on_click(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and mode == "orders":
		pinned = not pinned
		Audio.sfx("card", -8.0)
		_dirty = true
		panel.accept_event()


func _gained(d: int) -> void:
	var l := Style.label(("+%d" % d) if d > 0 else str(d), 20, Style.GOLD if d > 0 else Style.CRIMSON.lightened(0.2), "display")
	l.add_theme_constant_override("outline_size", 6)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gs.add_child(l)
	l.position = panel.position + Vector2(panel.size.x - 40.0, 8.0)
	var tw := l.create_tween()
	tw.tween_property(l, "position:y", l.position.y - 30.0, 1.3)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 1.3).set_delay(0.5)
	tw.tween_callback(l.queue_free)
	if d > 0:
		Audio.sfx("flag_plant", -8.0)


func _maybe_reveal(s: Node) -> void:
	## the order opens when its commander first sits down to the sheet, and again when it gives way to a new one
	if reveal != null:
		return
	var v: String = Facts.viewer(s)
	if v == "" or not (s.phase in [Session.Phase.OPENING, Session.Phase.PLANNING]) or not s.is_human(s.planner) or v != str(s.planner):
		return
	var o: Dictionary = Facts.orders(s, v)
	if o.is_empty():
		return
	var key: String = "%s|%s|%s" % [o.get("kind", ""), o.get("title", ""), o.get("was", "")]
	if str(_seen.get(v, "")) == key:
		return
	if not gs._intro_done or gs._seating_now() or (gs.intro != null and gs.intro.visible) or gs.cutscene.visible or gs._modal != null or gs._overlay_open():
		return
	var first: bool = not _seen.has(v)
	_seen[v] = key
	if first and gs.resuming:
		## a war picked up again: the plate is there, and it says so
		_pop()
		return
	gs._clear_banner()
	reveal = Reveal.new()
	reveal.order = o
	reveal.who = s.name_of(v)
	reveal.heading = "SEALED ORDERS" if first else "NEW ORDERS"
	reveal.words = Facts.progress_words(s, o)
	reveal.target = func(): return panel.get_global_rect()
	reveal.set_meta("planning", true) ## (the turn's clock running out takes it away with the sheet)
	gs.add_child(reveal)
	gs._modal = reveal ## (the table's keys wait for it: game_screen.gd _overlay_open)
	panel.modulate.a = 0.0
	var lands: Array = o.get("lands", [])
	var r: Control = reveal
	reveal.done.connect(func(_flew: bool):
		if gs._modal == r:
			gs._modal = null
		reveal = null
		_pop()
		_flash_lands(lands))
	reveal.tree_exiting.connect(func():
		if reveal == r:
			## taken away without landing (another dialog, the phase): the plate as it was
			if gs._modal == r:
				gs._modal = null
			reveal = null
			panel.modulate.a = 1.0)


func _pop() -> void:
	panel.modulate.a = 1.0
	panel.pivot_offset = panel.size * 0.5
	panel.scale = Vector2(1.12, 1.12)
	var tw := panel.create_tween()
	tw.tween_property(panel, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	panel.self_modulate = Color(1.3, 1.2, 0.85)
	tw.parallel().tween_property(panel, "self_modulate", Color.WHITE, 0.8)


func _flash_lands(lands: Array) -> void:
	## the order's lands, shown once on the map as it lands on the table
	if lands.is_empty() or not (gs.session.phase in PLANNING):
		return
	_light(lands)
	_flash_until = Time.get_ticks_msec() + 2200
	for t in lands.slice(0, 16):
		gs.board.pulse_token(str(t), 1.4)
	get_tree().create_timer(2.25).timeout.connect(func(): _dirty = true)


var _lit_by := "" ## what lit them: "plate" (your order) | "claim" (a revealed claim) | "crown"


func _light(lands: Array, by: String = "plate") -> void:
	## the lands lit, the rest standing back (as a commander's do when you point at him in the roster)
	var board: Control = gs.board
	_lit_by = by
	if lands.is_empty() or (Array(lands) == _lit and board.battle.size() == lands.size()):
		return ## (the screen's own refresh clears the rings in the orders: put back, then)
	var keep := {}
	for t in lands:
		keep[str(t)] = true
	board.dimmed = {}
	for t in gs.session.world.territories.keys():
		if not keep.has(str(t)):
			board.dimmed[str(t)] = true
	board.battle = keep.duplicate()
	board.refresh()
	_lit = Array(lands).duplicate()


func _unlight() -> void:
	if _lit.is_empty() or gs == null:
		return
	_lit = []
	_lit_by = ""
	if gs.session.phase == Session.Phase.CINEMA:
		return ## (the report keeps its own lights)
	gs.board.dimmed = {}
	gs.board.battle = {}
	gs.board.refresh()


# ================================================================ a Capital war

func _fill_crowns(s: Node) -> void:
	var view: Types.World = gs.board.world if s.phase == Session.Phase.CINEMA and gs.board.world != null else null
	var cr: Array = Facts.crowns(s, view)
	var n: int = Facts.need(s)
	if cr.is_empty() and s.phase in [Session.Phase.DRAFT, Session.Phase.OPENING]:
		_crowns_to_come(s)
		return
	if cr.is_empty() or s.phase == Session.Phase.GAME_OVER or s.phase == Session.Phase.PASS or s.phase == Session.Phase.NONE:
		panel.visible = false
		shown_crowns = []
		short = []
		claim = {}
		return
	var c_now: Dictionary = (_frozen["crown_claim"] as Dictionary) if _reporting(s) else Facts.crown_claim(s)
	var sig: String = "crowns|%d|%s|%s|%s|%s" % [n, JSON.stringify(cr), JSON.stringify(c_now), _when(s), Facts.last_now(s)] ## (v2.11: and the last round, whose rule is its own)
	panel.visible = true
	if sig == _sig:
		return
	var changed_hands: Array = []
	for c in cr:
		for o in shown_crowns:
			if str(o["land"]) == str(c["land"]) and str(o["holder"]) != str(c["holder"]):
				changed_hands.append(str(c["land"]))
	_sig = sig
	shown_crowns = cr
	claim = c_now
	var last: bool = Facts.last_now(s) and claim.is_empty() and str(s.winner) == ""
	short = [] if last or not claim.is_empty() or str(s.winner) != "" else Facts.one_short(s, cr, n)
	_clear()
	var v: String = Facts.viewer(s)
	var by: String = str(claim.get("by", ""))
	var ours: bool = by != "" and by == v
	var alarm: bool = not claim.is_empty() or not short.is_empty()
	panel.add_theme_stylebox_override("panel", Style.flat(Color(0.03, 0.045, 0.08, 0.9) if not claim.is_empty() and not ours else Color(0.03, 0.045, 0.08, 0.9),
		(Style.GOLD if ours else Style.CRIMSON) if alarm else Color(Style.GOLD, 0.55), 3 if not claim.is_empty() else (2 if alarm else 1), 8, 10))
	var head_t: String = "THE CROWNS · %d TO WIN" % n
	var head_c: Color = Style.GOLD
	if not claim.is_empty():
		head_t = "WE CLAIM THE CROWNS" if ours else "%s CLAIMS THE CROWNS" % _short(s, by).to_upper()
		head_c = Style.GOLD if ours else Style.CRIMSON.lightened(0.35)
	elif last:
		head_t = "THE MOST CROWNS WIN"
	elif not short.is_empty():
		head_t = "ONE CROWN FROM VICTORY"
		head_c = Style.CRIMSON.lightened(0.35)
	_head = Style.label(head_t, 15, head_c, "display")
	_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(_head)
	if not claim.is_empty() and str(s.winner) != "":
		_box.add_child(_quiet("Held through the round's end: the war is %s." % ("ours" if ours else s.name_of(str(s.winner)) + "'s")))
	elif not claim.is_empty():
		_box.add_child(_quiet(("The war ends with %s, unless one is taken back" % ("the next round" if s.phase in [Session.Phase.RECAP, Session.Phase.MANEUVER] else "this round")) if not ours else "Hold them through %s and the war is ours" % _round_end(s)))
	elif last:
		_box.add_child(_quiet("As %s ends; points break a tie" % ("this round" if s.phase == Session.Phase.PLANNING else "the next round")))
	elif not short.is_empty():
		_box.add_child(_quiet("%d of the %d crowns win the war" % [n, cr.size()]))
	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override("separation", 1)
	_rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(_rows)
	for c in cr:
		_rows.add_child(_crown_row(s, c, changed_hands.has(str(c["land"])), by != "" and str(c["holder"]) == by, ours))
	var warn_t: String = Facts.last_leads(s, cr, v) if last else _short_words(s, cr, n)
	if not claim.is_empty() and str(s.winner) != "":
		warn_t = "" ## v2.11: the war is won: nobody has a next round to take one back
	elif not claim.is_empty():
		var theirs: Array = Facts.held(cr, by).map(func(t): return s.hex_name(str(t)))
		warn_t = ("They have %s to take one back: hold %s." % [_when(s), _and(theirs)]) if ours else ("Take back %s %s." % [_or(theirs), _when(s)])
	_warn = Style.label(warn_t, 15, Style.GOLD if ours or last else Style.CRIMSON.lightened(0.4), "bold")
	_warn.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_warn.custom_minimum_size = Vector2(WIDE - 20.0, 0)
	_warn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_warn.visible = (alarm or last) and warn_t != ""
	_box.add_child(_warn)
	_fit()


func _crowns_to_come(s: Node) -> void:
	## before a crown stands: while the lands are claimed (a Capital war names its capitals at deployment, so the first
	## claim is no crown), and at the deployment, each commander naming his own unseen
	var at_deploy: bool = Facts.crowns_at_deployment(s)
	var sig: String = "crowns-to-come|%d|%s" % [s.phase, at_deploy]
	panel.visible = true
	if sig == _sig:
		return
	_sig = sig
	shown_crowns = []
	short = []
	claim = {}
	_clear()
	_rows = null
	panel.add_theme_stylebox_override("panel", Style.flat(Color(0.03, 0.045, 0.08, 0.9), Color(Style.GOLD, 0.55), 1, 8, 10))
	_head = Style.label("THE CROWNS", 15, Style.GOLD, "display")
	_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_box.add_child(_head)
	var t: String = "Name your capital as you deploy: it is your crown. The others name theirs unseen. Every crown is shown when the deployment is sealed."
	if s.phase == Session.Phase.DRAFT:
		t = "No capital is claimed with the lands. At deployment each commander names one, unseen by the others, and those are the crowns the war is won by." if at_deploy \
			else "Each commander's first claim is his capital, and a crown: the crowns the war is won by."
	_box.add_child(_quiet(t))
	_fit()


func _quiet(t: String) -> Label:
	var l := Style.label(t, 13, Style.PARCH, "italic")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(WIDE - 20.0, 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _crown_row(s: Node, c: Dictionary, fresh: bool, claimed: bool = false, ours: bool = false) -> Control:
	var holder: String = str(c["holder"])
	var founder: String = str(c["founder"])
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 7)
	row.mouse_filter = Control.MOUSE_FILTER_STOP
	row.custom_minimum_size = Vector2(0, 28)
	row.set_meta("land", str(c["land"]))
	row.set_meta("claimed", claimed)
	var crown := TextureRect.new()
	crown.texture = Style.icon("crown")
	crown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crown.custom_minimum_size = Vector2(24, 24)
	crown.modulate = Color.WHITE if holder != "" else Color(0.5, 0.5, 0.5, 0.6)
	crown.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(crown)
	## a crown the claimant holds is the one to take back (ours: the one to keep)
	var land := Style.label(s.hex_name(str(c["land"])), 16, (Style.GOLD if ours else Style.CRIMSON.lightened(0.45)) if claimed else Style.CREAM, "bold")
	land.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	land.clip_text = true
	land.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	land.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(land)
	if holder != "":
		var mark := _Mark.new() ## (the holder's mark, as the roster has it)
		mark.pid = holder
		mark.custom_minimum_size = Vector2(14, 26)
		mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(mark)
	var who := Style.label(_short(s, holder) if holder != "" else "nobody", 15, Style.seat_color(holder).lightened(0.45) if holder != "" else Style.MUTED, "bold" if holder != founder else "italic")
	who.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(who)
	var whose: String = "%s crown, at %s." % [Style.owns(s.name_of(founder), true), s.hex_name(str(c["land"]))]
	row.tooltip_text = whose + (" %s it." % Style.says(s.name_of(holder), "holds") if holder == founder else (" Taken: %s it now." % Style.says(s.name_of(holder), "holds") if holder != "" else " Nobody holds it now."))
	row.mouse_entered.connect(func():
		if gs.session.phase in PLANNING:
			_light([str(c["land"])], "crown"))
	row.mouse_exited.connect(func(): _unlight())
	if fresh:
		## it has just changed hands (in the report, as it falls)
		crown.pivot_offset = Vector2(12, 12)
		crown.scale = Vector2(1.8, 1.8)
		var tw := crown.create_tween()
		tw.tween_property(crown, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return row


func _short(s: Node, pid: String) -> String:
	## "Grand Marshal Varek" is "Varek" on the plate, as in the roster
	var n: String = s.name_of(pid)
	var parts: PackedStringArray = n.split(" ")
	return parts[-1] if parts.size() > 1 and n.length() > 11 else n


func _short_words(s: Node, cr: Array, n: int) -> String:
	var bits: Array = []
	for pid in short:
		bits.append("%s %d of the %d." % [Style.says(_short(s, str(pid)), "holds"), Facts.held(cr, str(pid)).size(), n])
	## v2.11 (the last round, and after it: "one more makes a claim", with no round left to hold one)
	return "" if bits.is_empty() or str(s.winner) != "" else " ".join(bits) + (" " + Facts.last_said(s) if Facts.last_now(s) else " One more, held as a round ends, makes a claim on the war.")


# ================================================================ as each round's orders open

func _round_opens(s: Node) -> void:
	## the news of the war's own way to win, as a round's orders open: a claim made, a claim broken, one crown short,
	## a rival close to something. The most pressing crosses the map (once a viewer); the rest go in the dispatches
	var v: String = Facts.viewer(s)
	var news: Array = [] ## [{rank, kind, key, title, sub, mine, lands}]
	## a claim broken in the round just fought
	for e in s.events:
		if str(e.get("kind", "")) != Types.EVENT_CLAIM_BROKEN:
			continue
		var by: String = str(e.get("playerId", ""))
		var mine: bool = by == v and v != ""
		var what: String = "three crowns" if str(e.get("how", "")) == "capitals" else "the order"
		if str(e.get("how", "")) == "capitals":
			what = "%d crowns" % int(e.get("need", 0))
		news.append({"rank": 3, "kind": "broken", "key": "broken|%s|%d" % [by, int(e.get("round", 0))], "by": by,
			"title": "OUR CLAIM IS BROKEN" if mine else "THE CLAIM IS BROKEN",
			"sub": ("They took it from us. The war goes on: make it again." if mine else "%s no longer %s %s. The war goes on." % [s.name_of(by), Style.verb_for(s.name_of(by), "holds"), what]),
			"line": "Our claim is broken." if mine else "%s claim is broken." % Style.owns(s.name_of(by), true),
			"mine": not mine, "lands": []})
	## a claim standing: due as this round ends
	var cl: Array = []
	if mode == "crowns":
		var cc: Dictionary = Facts.crown_claim(s)
		if not cc.is_empty():
			cl.append(str(cc["by"]))
	else:
		cl = Facts.claimants(s)
	var cr: Array = Facts.crowns(s) if mode == "crowns" else []
	var n: int = Facts.need(s) if mode == "crowns" else 0
	for by in cl:
		var mine2: bool = str(by) == v and v != ""
		var since: int = Facts.claim_round(s, str(by))
		var sub := ""
		var lands: Array = []
		var title := ""
		if mode == "crowns":
			lands = Facts.held(cr, str(by))
			title = "WE CLAIM THE CROWNS" if mine2 else "%s CLAIMS THE CROWNS" % _short(s, str(by)).to_upper()
			sub = ("We hold %d of the %d crowns. Hold them through this round's end and the war is ours." % [lands.size(), cr.size()]) if mine2 \
				else "%s %d of the %d crowns, a claim on the war. To break it, take one back this round, or the war ends with it." % [Style.says(s.name_of(str(by)), "holds"), lands.size(), cr.size()]
		else:
			var o: Dictionary = Facts.orders(s, str(by))
			lands = o.get("lands", [])
			title = "OUR CLAIM STANDS" if mine2 else "%s CLAIMS THE WAR" % _short(s, str(by)).to_upper()
			sub = ("Our order is done, and the table knows it now. Hold it through this round's end and the war is ours.") if mine2 \
				else "%s order, revealed: \"%s\" To break it, %s this round, or the war ends with it." % [Style.owns(s.name_of(str(by)), true), str(o.get("text", "")), Facts.to_break(s, str(by), o, _short(s, str(by)))]
		news.append({"rank": 1 if not mine2 else 2, "kind": "claim", "key": "claim|%s|%d" % [by, since], "by": str(by), "since": since, "title": title, "sub": sub,
			"line": ("Our claim stands: hold it this round." if mine2 else ("%s claims the crowns: take one back this round." if mode == "crowns" else "%s claims the war: break it this round.") % s.name_of(str(by))),
			"mine": mine2, "lands": lands})
	## one crown short (no claim standing)
	if mode == "crowns" and cl.is_empty():
		var who: Array = Facts.one_short(s, cr, n) if str(s.winner) == "" and not Facts.last_now(s) else [] ## (v2.11: the last round counts who has the most)
		for k in _said.keys():
			if str(k).begins_with(v + "|short|") and not who.has(str(k).get_slice("|", 2)):
				_said.erase(k) ## no longer one short: it's news again if it comes back
		for pid in who:
			var mine3: bool = str(pid) == v and v != ""
			news.append({"rank": 4 if not mine3 else 5, "kind": "short", "key": "short|%s" % pid, "by": str(pid), "title": "ONE CROWN FROM VICTORY",
				"line": "%s one crown short." % Style.says(s.name_of(str(pid)), "is"),
				"sub": ("We hold %d of the %d crowns that win. %s" % [Facts.held(cr, str(pid)).size(), n, Facts.last_said(s) if Facts.last_now(s) else "One more, held as the round ends, makes our claim on the war."]) if mine3
					else ("%s %d of the %d crowns that win. " + (Facts.last_said(s) if Facts.last_now(s) else "One more, held as the round ends, makes a claim on the war.")) % [Style.says(s.name_of(str(pid)), "holds"), Facts.held(cr, str(pid)).size(), n],
				"mine": mine3, "lands": Facts.held(cr, str(pid))})
	## Secret orders: a rival close to something (and not yet claiming)
	if mode == "orders" and v != "":
		for seat in s.seats:
			var r: String = str(seat["id"])
			if r == v or cl.has(r) or not s.world.players.has(r) or not s.world.players[r].alive or _warned.has("%s|%s" % [v, r]):
				continue
			if Facts.close(Facts.orders(s, r)):
				_warned["%s|%s" % [v, r]] = s.world.round
				gs.log_line("%s is close to something." % s.name_of(r), Style.WARN)
	news = news.filter(func(x): return not _said.has("%s|%s" % [v, x["key"]]))
	if news.is_empty():
		return
	news.sort_custom(func(a, b): return int(a["rank"]) < int(b["rank"]))
	for x in news:
		_said["%s|%s" % [v, x["key"]]] = true
		x["viewer"] = v
	_news = news
	_banner_due = BANNER_AFTER


func _stage_told(s: Node, b: Dictionary) -> bool:
	## has the voices lane's stage (table_talk.gd) told this news to this commander this round? It tells a claim
	## standing as the orders open (its banner over the reinforcement phase's), and a claim broken in the round's
	## report (the advisor's relief, the claimant's word)
	var talk: Variant = gs.get("talk")
	if talk == null or not is_instance_valid(talk):
		return false
	match str(b["kind"]):
		"claim":
			if (talk as Object).has_method("told_claim"):
				return bool(talk.told_claim(str(b["viewer"]), str(b["by"]), int(b["since"])))
			var told: Variant = (talk as Object).get("_claims_told") ## (until it has the question by name)
			return typeof(told) == TYPE_DICTIONARY and (told as Dictionary).has("%s|%s|%d" % [b["viewer"], b["by"], int(b["since"])])
		"broken":
			if (talk as Object).has_method("told_broken"):
				return bool(talk.told_broken(str(b["by"])))
			var fought: int = int(s.history[-1].get("round", 0)) if not s.history.is_empty() else 0
			for st in (talk as Object).get("staged") if (talk as Object).get("staged") != null else []:
				if int(st.get("round", -1)) == fought and str(st.get("key", "")) in ["claim_lost", "claim_breaker", "claim_broken_us", "claim_broken_them"]:
					return true
	return false


func _cross(s: Node) -> void:
	## the waiting news: the most pressing that nobody has told yet crosses the map (crimson for a rival's, gold for
	## ours); everything else is a line in the dispatches
	if _news.is_empty() or not (s.phase in PLANNING):
		_news = []
		return
	var news: Array = _news
	_news = []
	var b: Dictionary = {}
	for x in news:
		if b.is_empty() and not _stage_told(s, x):
			b = x
			continue
		if str(x["kind"]) in ["claim", "broken"] and _stage_told(s, x):
			stage_said.append(str(x["kind"]))
		gs.log_line(str(x["line"]), Style.WARN)
	if b.is_empty():
		return
	var mine: bool = bool(b["mine"])
	banner_said.append(str(b["kind"]))
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	root.offset_top = 84.0 + 170.0 ## (the strip along the top, game_screen.gd TOP, and where its banners stand)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.set_meta("crown_banner", str(b["kind"]))
	root.set_meta("born", Time.get_ticks_msec())
	gs.add_child(root)
	gs.move_child(root, gs.theater.get_index())
	gs._clear_banner()
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", Style.flat(Color(0.08, 0.02, 0.02, 0.94) if not mine else Color(0.07, 0.05, 0.02, 0.94), Style.GOLD if mine else Style.CRIMSON, 3, 6, 22))
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(pc)
	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 2)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_child(vb)
	var t := Style.label(str(b["title"]), 44, Style.GOLD if mine else Style.CRIMSON.lightened(0.35), "display")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.add_theme_constant_override("outline_size", 10)
	t.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(t)
	var sl := Style.label(str(b["sub"]), 19, Style.PARCH, "italic")
	sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sl.custom_minimum_size = Vector2(640, 0)
	sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(sl)
	pc.reset_size()
	pc.position = Vector2(-pc.size.x * 0.5, 0)
	pc.pivot_offset = pc.size * 0.5
	pc.scale = Vector2(1.3, 1.3)
	pc.modulate.a = 0.0
	var tw := pc.create_tween()
	tw.tween_property(pc, "modulate:a", 1.0, 0.18)
	tw.parallel().tween_property(pc, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(4.2 if str(b["kind"]) == "claim" else 3.4)
	tw.tween_property(pc, "modulate:a", 0.0, 0.6)
	tw.tween_callback(root.queue_free)
	Audio.sfx(AssetHooks.claim_sfx(str(b["kind"]), mine, Audio.has_sfx), -3.0) ## (v2.8.8: a claim staked or broken, its own once installed)
	for land in (b["lands"] as Array).slice(0, 12):
		gs.board.pulse_token(str(land), 2.6)
		if mode == "crowns":
			gs.board.float_text(str(land), "♛", Style.GOLD if mine else Style.CRIMSON.lightened(0.3), 2.6, 32)
	if not mine:
		gs.bar.advisor.react("alarm", "", 3.0, false)


func with_counsel(items: Array) -> Array:
	## the advisor's pages, with what the war's own way to win adds to them this round (command_bar.gd set_counsel)
	var s: Node = gs.session if gs != null else null
	if s == null or s.world == null or not (s.phase in PLANNING):
		return items
	var add: Array = []
	var v: String = Facts.viewer(s)
	if mode == "crowns":
		var cr: Array = Facts.crowns(s)
		var n: int = Facts.need(s)
		var cc: Dictionary = Facts.crown_claim(s)
		if not cc.is_empty():
			var by: String = str(cc["by"])
			var theirs: Array = Facts.held(cr, by).map(func(t): return s.hex_name(str(t)))
			if by == v:
				add.append({"key": "claim_ours", "text": _weak_too("Our claim stands, Commander: %s. Hold every one through this round's end and the war is ours. They will all come for them now." % _and(theirs), s, v),
					"mood": "pleased", "voice": "", "focus": Facts.held(cr, by), "rank": 95})
			else:
				add.append({"key": "claim_" + by, "text": "%s has claimed the war with %d crowns: %s. To break it, take one of them back this round, or the war is lost when it ends." % [s.name_of(by), theirs.size(), _and(theirs)],
					"mood": "alarmed", "voice": "", "focus": Facts.held(cr, by), "rank": 99})
		else:
			for pid in (Facts.one_short(s, cr, n) if not Facts.last_now(s) else []): ## (the last round has its own word: Counsel._crowns_final)
				var held: Array = Facts.held(cr, str(pid)).map(func(t): return s.hex_name(str(t)))
				if str(pid) == v:
					add.append({"key": "crowns_ours", "text": "We hold %d of the %d crowns that win, Commander. One more, held as the round ends, and the war is ours if we keep them a round.%s" % [held.size(), n, _nearest(s, cr, v)],
						"mood": "pleased", "voice": "", "focus": [], "rank": 90})
				else:
					add.append({"key": "crowns_" + str(pid), "text": "%s %d of the %d crowns that win: %s. One more, held as a round ends, makes a claim, and a claim held a round wins: take one of them, or keep the rest out of reach." % [Style.says(s.name_of(str(pid)), "holds"), held.size(), n, _and(held)],
						"mood": "alarmed", "voice": "", "focus": Facts.held(cr, str(pid)), "rank": 96})
	elif mode == "orders":
		for by in Facts.claimants(s):
			var o: Dictionary = Facts.orders(s, str(by))
			if str(by) == v:
				add.append({"key": "claim_ours", "text": _weak_too("Our order is done and the table knows it, Commander. %s Do that through this round's end and the war is ours." % Facts.holding(s, o), s, v),
					"mood": "pleased", "voice": "", "focus": o.get("lands", []), "rank": 95})
			else:
				## his order quoted as his, then the one thing for us to do (the pre-walk: two imperatives read as two orders to us)
				add.append({"key": "claim_" + str(by), "text": "%s sealed order is done, and the table knows it now: \"%s\" To break it, %s this round, or the war is lost when it ends." % [Style.owns(s.name_of(str(by)), true), str(o.get("text", "")), Facts.to_break(s, str(by), o, _short(s, str(by)))],
					"mood": "alarmed", "voice": "", "focus": o.get("lands", []), "rank": 99})
		if v != "":
			for k in _warned.keys():
				if str(k).begins_with(v + "|") and int(_warned[k]) == s.world.round:
					var r: String = str(k).get_slice("|", 1)
					add.append({"key": "close_" + r, "text": "%s is close to something, Commander. Whatever that sealed order says, it is nearly done. Watch what %s reaches for." % [s.name_of(r), s.name_of(r)],
						"mood": "alarmed", "voice": "", "focus": [], "rank": 88})
	if add.is_empty():
		return items
	if s.phase == Session.Phase.MANEUVER:
		## v2.11: the regroup belongs to the round just fought: the one that decides is the next
		for it in add:
			it["text"] = str(it["text"]).replace("this round's end", "the next round's end").replace(" this round,", " next round,")
	var out: Array = items.filter(func(it): return str(it.get("key", "")) != "idle")
	out.append_array(add)
	out.sort_custom(func(a, b): return int(a.get("rank", 0)) > int(b.get("rank", 0)))
	return out


static func _weak_too(said: String, s: Node, v: String) -> String:
	## v2.8.5 (K1): and the claim's lands an enemy can out-number this round however we place (ClaimGuard)
	var weak: String = ClaimGuard.words(s, v)
	return said + ("\n" + weak if weak != "" else "")


func _nearest(s: Node, cr: Array, v: String) -> String:
	## " Varek's crown at Keep borders our lands." (the crowns not ours that touch a land of ours)
	var near: Array = []
	for c in cr:
		if str(c["holder"]) == v:
			continue
		for n in MapLib.neighbors(s.map, str(c["land"])):
			if s.world.get_territory(n).owner == v:
				near.append(s.hex_name(str(c["land"])))
				break
	if near.is_empty():
		return ""
	return " %s %s our lands." % [_and(near), "borders" if near.size() == 1 else "border"]


func _and(names: Array) -> String:
	if names.size() <= 1:
		return "".join(names)
	return ", ".join(names.slice(0, names.size() - 1)) + " and " + str(names[-1])


func _or(names: Array) -> String:
	if names.size() <= 1:
		return "".join(names)
	return ", ".join(names.slice(0, names.size() - 1)) + " or " + str(names[-1])


class _Mark extends Control:
	const Style := preload("res://game/core/style.gd")
	var pid := ""

	func _draw() -> void:
		Style.draw_shape(self, Style.seat_shape(pid), size * 0.5, 6.5, Style.seat_color(pid), Style.CREAM, 1.0)
