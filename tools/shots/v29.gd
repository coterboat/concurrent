## v2.9: the two pitches the owner asked for (10 Dec: "these are all good"), at 1440×900:
##   doors  pitch 1: while orders are written, a land they leave open shows a faint dashed arrow from the rival land that
##          could bring the most, "up to N?"; it goes when fewer are sent; at most three; the setting turns it off; a
##          rival's own sheet changes nothing; the attack card shows the column as two piles, GO and STAY
##   plan   pitch 4: the advisor's plan drawn on the map while its dialog is up: its attacks numbered on the map and in
##          the dialog, a reason beside each, the lands it leaves open ringed; the dialog at the side; Keep my own takes
##          it all away, Use this plan puts it on the sheet
##   SHOT_DIR=/dir ./scripts/shot.sh v29
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const BoardFacts := preload("res://game/core/board_facts.gd")
const Counsel := preload("res://game/core/counsel.gd")
const OpenDoors := preload("res://game/board/open_doors.gd")
const PlanDialog := preload("res://game/ui/plan_dialog.gd")
const Style := preload("res://game/core/style.gd")

const MAP := "res://maps/known24.json"

var p
var main: Control
var gs: Control
var s: Node
var vp: Viewport


func run(probe) -> void:
	p = probe
	vp = p.get_viewport()
	Settings.data["speed"] = "normal"
	Settings.data["battles"] = "off"
	Settings.data["tips"] = true
	Settings.data["open_doors"] = true
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().size = Vector2i(1440, 900)
	await _war(4242)
	await _doors()
	await _plan()
	p.log("v29 probe done")


# ------------------------------------------------------------------ pitch 1

func _pair() -> Array:
	for t in MapLib.player_territory_ids(s.world, "red"):
		var rivals: Array = []
		for n in MapLib.neighbors(s.map, t):
			if s.world.get_territory(n).owner not in ["red", Types.UNOCCUPIED, "neutral"]:
				rivals.append(n)
		if rivals.size() >= 2:
			return [t, rivals[0], rivals[1]]
	return []


func _doors() -> void:
	s.auto_deploy()
	if s.plan_step != "orders":
		s.begin_orders()
	gs.select("")
	await p.frames(6)
	var pr: Array = _pair()
	p.ok(not pr.is_empty(), "a land of ours with two rivals beside it (%s)" % str(pr))
	if pr.is_empty():
		return
	var land: String = pr[0]
	var ts: Types.TerritoryState = s.world.get_territory(land)
	ts.armies = 12
	ts.garrison = 0
	s.world.get_territory(pr[1]).armies = 8
	s.world.get_territory(pr[2]).armies = 8
	s.changed.emit()
	await p.frames(4)
	p.ok(gs.board.drawn_doors.is_empty(), "doors: nothing ordered, no door drawn")
	gs.order_attack(land, pr[1])
	await p.frames(4)
	s.set_packet_strength(s.packet_index(land, pr[1]), 11)
	gs.order_card.rebuild()
	gs._refresh()
	await p.frames(6)
	var b: Control = gs.board
	var dr: Dictionary = b.drawn_doors.get(land, {})
	var nm: String = s.hex_name(land)
	p.ok(not dr.is_empty() and str(dr["from"]) == pr[2] and str(dr["text"]).begins_with("up to ") and str(dr["text"]).ends_with("?"),
		"doors: 11 of 12 sent from %s, a door drawn from %s: \"%s\"" % [nm, s.hex_name(pr[2]), str(dr.get("text", ""))])
	p.ok(not dr.is_empty() and float(dr["alpha"]) <= 0.4, "doors: ...faint (%.2f, against the order's own 1.0), dashed, a question: it could come, not it will" % float(dr.get("alpha", 1.0)))
	var seal: Array = BoardFacts.walk_ins(s.projected_world(), s.map, "red", s.sheet())
	p.ok(not dr.is_empty() and int(dr["max"]) == int(seal[0]["max"]) and str(seal[0]["land"]) == land, "doors: the door is the one the seal would warn of (%d could come)" % int(dr.get("max", -1)))
	## the card: two piles
	var piles: Control = gs.order_card.get("_piles")
	var go: Control = piles.find_child("GO", false, false) if piles != null else null
	var stay: Control = piles.find_child("STAY", false, false) if piles != null else null
	var go_t: String = (go.get_child(0) as Label).text if go != null else ""
	var stay_t: String = (stay.get_child(0) as Label).text if stay != null else ""
	var stays: int = s.projected_world().get_territory(land).held()
	p.ok(piles != null and piles.is_visible_in_tree() and go_t == "11 GO" and stay_t == "%d STAY" % stays and go.size.x > stay.size.x * 2.0
		and _words_w(stay) <= stay.size.x + 0.5,
		"doors: the attack card shows the column as two piles, \"%s\" and \"%s\" (%.0f and %.0f px, neither clipped)" % [go_t, stay_t, go.size.x if go else 0.0, stay.size.x if stay else 0.0])
	p.ok(piles != null and Rect2(Vector2.ZERO, Vector2(1440, 900)).encloses(piles.get_global_rect()) and gs.order_card.get_global_rect().grow(1).encloses(piles.get_global_rect()),
		"doors: ...inside the card, inside 1440×900")
	await _snap("doors_open")
	## a rival's own sheet changes nothing
	var before: String = JSON.stringify(b.doors)
	var rival: String = s.world.get_territory(pr[2]).owner
	var sh := Types.Sheet.new()
	sh.player_id = rival
	var q := Types.Packet.new()
	q.from_id = pr[2]
	q.to_id = land
	q.strength = 7
	sh.packets.append(q)
	s.drafts[rival] = sh
	gs._refresh()
	await p.frames(3)
	p.ok(JSON.stringify(b.doors) == before, "doors: a rival's sheet written against %s changes nothing on the map (it reads no one's orders)" % nm)
	s.drafts.erase(rival)
	## live: fewer sent
	s.set_packet_strength(s.packet_index(land, pr[1]), 3)
	gs.order_card.rebuild()
	gs._refresh()
	await p.frames(4)
	p.ok(not b.drawn_doors.has(land), "doors: three sent, nine kept: the door at %s shuts" % nm)
	s.set_packet_strength(s.packet_index(land, pr[1]), 11)
	gs._refresh()
	await p.frames(3)
	## many open: never more than three
	for t in MapLib.player_territory_ids(s.world, "red"):
		for n in MapLib.neighbors(s.map, t):
			if s.world.get_territory(n).owner != "red" and s.packet_index(t, n) < 0 and s.max_send(t) >= 1:
				s.set_attack(t, n, s.max_send(t))
				break
	gs._refresh()
	await p.frames(4)
	var all_open: int = BoardFacts.walk_ins(s.projected_world(), s.map, "red", s.sheet()).size()
	var piles2: Control = gs.order_card.get("_piles")
	var st2: Control = piles2.find_child("STAY", false, false) if piles2 != null else null
	p.ok(st2 == null or not st2.visible or _words_w(st2) <= st2.size.x + 0.5, "doors: one man staying against eleven going, his pile still says so (\"%s\")" % ((st2.get_child(0) as Label).text if st2 != null else ""))
	p.ok(b.drawn_doors.size() <= OpenDoors.MOST and b.drawn_doors.size() == mini(all_open, OpenDoors.MOST),
		"doors: every land emptied, %d left open: %d doors drawn (at most %d)" % [all_open, b.drawn_doors.size(), OpenDoors.MOST])
	await _snap("doors_many")
	Settings.data["open_doors"] = false
	gs._refresh()
	await p.frames(3)
	p.ok(b.drawn_doors.is_empty(), "doors: Settings, Open doors off: none drawn")
	Settings.data["open_doors"] = true
	if gs.order_card.visible:
		gs.order_card.visible = false
	while not s.sheet().packets.is_empty():
		s.remove_packet(0)
	gs.select("")
	gs._refresh()
	await p.frames(4)


func _words_w(pile: Control) -> float:
	## its words' own width at the card's size, the font's measure (not the label's, which a clip would shrink)
	var l: Label = pile.get_child(0)
	return Style.font("bold").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x


# ------------------------------------------------------------------ pitch 4

func _plan_dialog() -> Control:
	for c in gs.get_children():
		if c is PlanDialog and not c.is_queued_for_deletion():
			return c
	return null


func _button(root: Node, words: String) -> Button:
	for c in root.find_children("*", "Button", true, false):
		if (c as Button).text == words:
			return c
	return null


func _click(btn: Control) -> void:
	var pos: Vector2 = vp.get_final_transform() * btn.get_global_rect().get_center()
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = pos
		e.global_position = pos
		vp.push_input(e)
		await p.frames(1)
	await p.frames(4)


func _plan() -> void:
	gs.open_plan()
	await p.frames(12)
	var d: Control = _plan_dialog()
	p.ok(d != null, "plan: the advisor's plan opens")
	if d == null:
		return
	var view: Dictionary = d.view
	var b: Control = gs.board
	var notes: Array = view["notes"]
	p.ok(not notes.is_empty(), "plan: it has attacks to show (%d)" % notes.size())
	var drawn_ok := true
	var said: Array = []
	for nt in notes:
		var dn: Dictionary = b.drawn_plan.get(str(nt["to"]), {})
		drawn_ok = drawn_ok and not dn.is_empty() and int(dn["n"]) == int(nt["n"]) and str(dn["text"]).begins_with("%d · " % int(nt["n"]))
		said.append(str(dn.get("text", "?")))
	p.ok(drawn_ok, "plan: on the map, each attack numbered with its reason (%s)" % " | ".join(said))
	var arrows_ok: bool = b.orders.size() == (view["arrows"] as Array).size()
	for a in b.orders:
		arrows_ok = arrows_ok and str(a["owner"]) == "red"
	p.ok(arrows_ok and s.sheet().packets.is_empty(), "plan: the map draws the plan's %d arrows, and nothing is on the sheet yet" % b.orders.size())
	var rings := true
	for t in view["open"]:
		rings = rings and b.battle.has(str(t))
	var open_words: Array = (view["open"] as Array).map(func(x): return s.hex_name(str(x)))
	p.ok(rings and (view["open"] as Array) == Counsel.left_open(s, d.get("_sheet")).map(func(o): return str(o["land"])),
		"plan: the lands it leaves open are ringed (%s)" % (", ".join(open_words) if not open_words.is_empty() else "none"))
	## the dialog: numbered lines, each with its reason, at the side
	var numbered := 0
	for nt in notes:
		var why: Label = d.find_child("Why%d" % int(nt["n"]), true, false)
		if why != null and why.text == str(nt["line"]):
			numbered += 1
	var firsts: Array = d.find_children("*", "Label", true, false).filter(func(l): return (l as Label).text.begins_with("1 · Attack"))
	p.ok(numbered == notes.size() and not firsts.is_empty(), "plan: the dialog's attacks carry the map's numbers, each with its reason under it (%d)" % numbered)
	var panel: Control = d.find_child("Plan", true, false)
	var pr: Rect2 = panel.get_global_rect() if panel != null else Rect2()
	p.ok(panel != null and pr.position.x >= 8.0 and pr.end.x <= 1440.0 - 8.0 and (pr.position.x >= 1440.0 * 0.4 or pr.end.x <= 1440.0 * 0.6) and pr.position.y >= 0.0 and pr.end.y <= 900.0,
		"plan: the dialog stands at one side (%s), the map's middle free (%s)" % ["left" if d.docked_left else "right", pr])
	var clear := 0
	for t in b.drawn_plan.keys():
		var r: Rect2 = b.drawn_plan[t]["rect"]
		if not r.intersects(pr) and Rect2(Vector2.ZERO, Vector2(1440, 900)).encloses(r):
			clear += 1
	p.log("plan: %d of %d reasons clear of the dialog" % [clear, b.drawn_plan.size()])
	p.ok(clear == b.drawn_plan.size() and clear > 0, "plan: its reasons stand on the map where they can be read, clear of the dialog (%d of %d)" % [clear, b.drawn_plan.size()])
	await _snap("plan_on_map")
	## Keep my own: all of it goes
	await _click(_button(d, "Keep my own"))
	await p.frames(6)
	p.ok(_plan_dialog() == null and b.drawn_plan.is_empty() and b.orders.is_empty() and s.sheet().packets.is_empty() and b.battle.is_empty(),
		"plan: Keep my own: the dialog, its arrows, numbers and rings are gone, the sheet untouched")
	## Use this plan: on the sheet
	gs.open_plan()
	await p.frames(12)
	d = _plan_dialog()
	var n_arrows: int = (d.view["arrows"] as Array).size() if d != null else -1
	await _click(_button(d, "Use this plan"))
	await p.frames(8)
	p.ok(_plan_dialog() == null and b.drawn_plan.is_empty() and s.sheet().packets.size() == n_arrows and b.orders.size() == n_arrows,
		"plan: Use this plan: its %d orders are on the sheet, drawn as the sheet's own, the numbers gone" % n_arrows)


# ------------------------------------------------------------------ the war

func _war(seed: int) -> void:
	var cfg := {"map": MAP, "seed": seed, "length": "standard", "timer": 0, "deal": "random", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"},
		{"id": "green", "name": "Governor Quill", "kind": "ai", "ai": "quill", "portrait": "quill"}]}
	main.start_game(cfg)
	await p.frames(10)
	s = main.session
	gs = main.current
	await _until(func(): return gs._seating_now() or s.phase == Session.Phase.PLANNING, 300)
	if gs._seating_now():
		await _key(KEY_ESCAPE)
	await _until(func(): return s.phase == Session.Phase.OPENING and s.is_human(s.planner) and not gs._seating_now(), 600)
	await p.frames(10)
	s.auto_deploy()
	s.lock()
	await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")), 900)
	gs.cinema.skip()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 900)
	await p.frames(20)


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = p.get_viewport().get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR") + "/" + name + ".png")


func _key(code: Key) -> void:
	for pressed in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.physical_keycode = code
		e.pressed = pressed
		p.get_viewport().push_input(e)
		await p.frames(1)


func _until(cond: Callable, most: int) -> void:
	var guard := 0
	while not cond.call() and guard < most:
		guard += 1
		await p.frames(1)
