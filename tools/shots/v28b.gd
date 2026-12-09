## v2.8, after the bots: the playtester's open bugs that show on the war's screen, as facts at 1440×900.
##   b019   an attack ordered again (a second click on the same enemy land, the drag, the chip) opens the order's
##          card and adds no second "Attack ordered" line to the log, and a column the player lowered stays lowered
##   SHOT_DIR=/dir ./scripts/shot.sh v28b
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")

const MAP := "res://maps/known24.json"

var p
var main: Control
var gs: Control
var s: Node


func run(probe) -> void:
	p = probe
	Settings.data["speed"] = "normal"
	Settings.data["battles"] = "off"
	Settings.data["tips"] = true
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().size = Vector2i(1440, 900)
	await _b019()
	p.log("v28b probe done")


func _b019() -> void:
	await _war(4242)
	var from := ""
	var to := ""
	for t in MapLib.player_territory_ids(s.world, "red"):
		for n in MapLib.neighbors(s.map, t):
			if from == "" and s.world.get_territory(n).owner != "red":
				from = t
				to = n
	var ts: Types.TerritoryState = s.world.get_territory(from)
	ts.armies = 12
	ts.garrison = 3
	s.auto_deploy()
	if s.plan_step != "orders":
		s.begin_orders()
	s.changed.emit()
	await p.frames(6)
	## the player's own clicks: our land, then the enemy beside it
	gs._on_click(from, MOUSE_BUTTON_LEFT)
	await p.frames(4)
	gs._on_click(to, MOUSE_BUTTON_LEFT)
	await p.frames(6)
	var idx: int = s.packet_index(from, to)
	var said := "Attack ordered: %s ➜ %s" % [s.hex_name(from), s.hex_name(to)]
	p.ok(idx >= 0 and _lines(said) == 1, "B-019: a click on %s from %s orders the attack, one \"%s\" line in the log" % [s.hex_name(to), s.hex_name(from), said])
	var full: int = (s.sheet().packets[idx] as Types.Packet).strength
	s.set_packet_strength(idx, 3)
	await p.frames(4)
	## the same enemy land clicked again, and the attack given again the other ways (drag, chip: order_attack)
	gs._on_click(to, MOUSE_BUTTON_LEFT)
	await p.frames(6)
	gs.order_attack(from, to)
	await p.frames(6)
	var now: int = (s.sheet().packets[s.packet_index(from, to)] as Types.Packet).strength
	p.ok(_lines(said) == 1, "B-019: ordered again twice, the log still has one \"%s\" line (%d)" % [said, _lines(said)])
	p.ok(now == 3 and full > 3, "B-019: the column lowered to 3 (of %d) stays 3 after it is ordered again (%d)" % [full, now])
	var same := 0
	for raw in s.sheet().packets:
		if (raw as Types.Packet).from_id == from and (raw as Types.Packet).to_id == to:
			same += 1
	p.ok(gs.order_card.visible and same == 1,
		"B-019: ordering it again opens the order's card, still one order on the sheet")
	await _snap("b019_again")


func _lines(words: String) -> int:
	var n := 0
	for l in gs.log_lines:
		if str(l[0]).contains(words):
			n += 1
	return n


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
