## v2.9.1 (round 9, B: "the plan said Trade in a card set for 15 troops; afterwards it read 15 placed · 9 can't fit",
## and in the last round 9 of 24 men went home without a word at the seal). The recruits panel's "can't fit" line,
## asked again at the seal, when the sheet trades a set and recruits go home for it: the one case a click can mend
## (keep the cards; the men who fit are placed either way). Recruits that go home with no set traded are not asked
## about (v2.3: a shore of lone lands lost one or two every round, and being asked each time taught nothing).
## game_screen.gd's _seal asks it after the tutorial's stop and the walk-in warning. Once a turn.
extends RefCounted

const Style := preload("res://game/core/style.gd")
const Session := preload("res://game/core/session.gd")
const ConfirmDialog := preload("res://game/ui/confirm.gd")

const SAID := "recruits_said" ## on the game screen: the round and commander already asked


static func going_home(s: Node) -> Dictionary:
	## {home, trade, fit_of_trade, last}: the recruits a traded set sends home at the seal ({} when none would)
	if s == null or s.world == null or s.phase != Session.Phase.PLANNING or s.sheet().cash_set.is_empty():
		return {}
	var home: int = s.no_room()
	if home <= 0:
		return {}
	var trade: int = s.set_value_now()
	return {"home": home, "trade": trade, "fit_of_trade": maxi(0, trade - home), "last": s.is_last_round()}


static func words(s: Node, g: Dictionary) -> String:
	var out := "You trade a card set for %d recruits, and %d of them have no room on your lands: %s home when you seal. A land holds 1 recruit, plus 1 for each land of yours beside it." % [
		int(g["trade"]), int(g["home"]), "it goes" if int(g["home"]) == 1 else "they go"]
	if bool(g["last"]):
		out += " This is the last round: the cards are worth nothing after it, so the %d that fit are still a gain." % int(g["fit_of_trade"])
	else:
		out += " Keep the cards, and the set is worth more in a later round."
	return out


static func stop(gs: Control) -> bool:
	## true: the seal waits while the question is up
	var s: Node = gs.session
	var g: Dictionary = going_home(s)
	if g.is_empty():
		return false
	var turn: String = "%d|%s" % [s.world.round, s.planner]
	if str(gs.get_meta(SAID, "")) == turn:
		return false
	gs.set_meta(SAID, turn)
	_show(gs, g)
	return true


static func _show(gs: Control, g: Dictionary) -> void:
	var s: Node = gs.session
	gs._clear_banner()
	gs.land_card.show_for("")
	gs.order_card.visible = false
	var root := Control.new()
	root.name = "SealRecruits"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.set_meta("planning", true)
	gs.add_child(root)
	if gs._modal != null and is_instance_valid(gs._modal):
		gs._modal.queue_free()
	gs._modal = root
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", Style.panel_box(20))
	root.add_child(card)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	card.add_child(v)
	v.add_child(Style.label("BEFORE YOU SEAL", 14, Style.GOLD, "display"))
	v.add_child(Style.label("%d recruits would go home" % int(g["home"]) if int(g["home"]) != 1 else "1 recruit would go home", 28, Style.CRIMSON.lightened(0.42), "display"))
	var body := Style.label(words(s, g), 18, Style.CREAM)
	body.name = "Words"
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(460, 0)
	v.add_child(body)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	var close := func():
		if gs._modal == root:
			gs._modal = null
		root.queue_free()
	var keep_b: Button = Style.button("Keep the cards", func():
		close.call()
		s.set_cash(PackedStringArray())
		gs._refresh(), 190, 19)
	var anyway_b: Button = Style.button("Seal anyway", func():
		close.call()
		gs._seal(), 170, 19)
	## the last round: trading is still right, so sealing is the lit answer
	var safe: Array = [anyway_b, keep_b] if bool(g["last"]) else [keep_b, anyway_b]
	for b in safe:
		row.add_child(b)
	ConfirmDialog.answers(root, safe)
	card.reset_size()
	card.position = (gs.size - card.size) * 0.5
	card.modulate.a = 0.0
	card.create_tween().tween_property(card, "modulate:a", 1.0, 0.2)
