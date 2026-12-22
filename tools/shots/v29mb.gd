## probe-secs: 2400
## v2.9.4, the moments lane: a battle won back from the brink has its last word (game/ui/battle_close.gd). The fresh
## players' best moment, from their kept war (wars/20261217T043806-1797482928.json, round 2): the advisor's plan sent 13
## at Captain Oren's capital, Sunreach, at 90%; volley by volley 13, 8, 5, then 2 against his 3 with the bar at 26%, and
## the last throw took all three. It ended on "Decided." and "You take Sunreach" like any other fight. Played again on the
## battlefield as it was played (the player's sheet sealed, the officers calling as the standing order says; the round
## ends on its kept hash), at 1440×900, at Large text, and with motion off:
##   the bar's lowest for the player in that fight is under 30%, and the fight's last word is FROM THE BRINK!, shouted
##   over the field inside the window, with "Decided. It stood at N% at its worst." under the bar
##   SHOT_DIR=/dir ./scripts/shot.sh v29mb
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const Hash := preload("res://engine/hash.gd")

const WAR := "res://wars/20261217T043806-1797482928.json"
const ROUND := 2
const SCALES := [[1.0, "1440", "paintings"], [1.15, "large", "paintings"], [1.0, "still", "off"]]

var p
var main: Control
var gs: Control
var s: Node
var vp: Viewport
var _d: Dictionary


func run(probe) -> void:
	p = probe
	vp = p.get_viewport()
	for k in ["music", "sfx", "ambience", "voices"]:
		Settings.data[k] = 0.0
	Settings.data["speed"] = "fast"
	Settings.data["battles"] = "mine"
	Settings.data["roll_yourself"] = false ## the officers call as the sealed standing order says, as the replay does
	Settings.data["dice_help_seen"] = 2
	_d = JSON.parse_string(FileAccess.get_file_as_string(WAR))
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().min_size = Vector2i(200, 200)
	for sc in SCALES:
		await _scale(sc)
		await _round(str(sc[1]))
	await _scale(SCALES[0])
	if s != null:
		s.clear_save()
	p.log("v29mb probe done")


func _round(tag: String) -> void:
	var d: Dictionary = _d.duplicate(true)
	for k in ["sheets", "maneuvers", "hashes"]:
		d[k] = (d[k] as Array).slice(0, ROUND - 1)
	d["winner"] = ""
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	main.continue_game()
	await p.frames(10)
	s = main.session
	gs = main.current
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner) and not bool(gs.cinema.get("_active")), 1200)
	if s.phase != Session.Phase.PLANNING:
		p.ok(false, "%s: the war picked up at round %d's orders (phase %d)" % [tag, ROUND, s.phase])
		return
	if gs.recap.visible:
		gs.primary_action()
		await p.frames(10)
	var me: String = s.planner
	for raw in (_d["sheets"] as Array)[ROUND - 1]:
		if str(raw.get("playerId", "")) == me:
			s.drafts[me] = Types.Sheet.from_dict(raw)
	var err: String = s.lock()
	if err != "":
		p.ok(false, "%s: the player's own sheet seals (%s)" % [tag, err])
		return
	var th: Control = gs.get("theater")
	var told := {} ## land -> closing kind
	var sure := {} ## v2.10: the bar's line said 100% or 0% while both sides still stood
	var late_one := {} ## v2.10: a fight whose "ONE MAN LEFT" still stood over its verdict
	var sun := {}
	var guard := 0
	while guard < 20000 and (s.phase == Session.Phase.RESOLVING or s.phase == Session.Phase.CINEMA):
		guard += 1
		if th != null and th.visible:
			if str(th.get("_state")) == "done":
				var bi: int = int(th.get("_bi"))
				var bs: Array = th.get("_beats")
				var land: String = str((bs[bi] as Dictionary).get("resolves", "")) if bi >= 0 and bi < bs.size() else ""
				var sh: Label = th.get("_shout")
				if sh.text == "ONE MAN LEFT" and sh.modulate.a > 0.05:
					late_one[land] = true
				if land != "" and not told.has(land):
					told[land] = str(th.closing_kind)
					if land == "sunreach":
						sun = {"low": float((th.get("_low") as Array)[0]), "kind": str(th.closing_kind), "score": str(th.get("_score").text),
							"shout": str(th.get("_shout").text), "rect": (th.get("_shout") as Control).get_global_rect(), "a": float((th.get("_shout") as Control).modulate.a)}
						p.steady(true)
						await p.secs(0.3) ## the shout at its height
						await _snap("v29mb_%s_sunreach_brink" % tag)
						p.steady(false)
				th.press()
			elif str(th.get("_state")) in ["ready", "call", "rolling"] and int(th.get("_a_left")) > 0 and int(th.get("_b_left")) > 0:
				## v2.10: while both sides stand, the bar's line never says 100% or 0%
				var head: String = str(th.get("_odds_bar").head)
				if head.contains(" 100%") or head.contains(": 0%"):
					sure[head] = true
				if str(th.get("_state")) != "rolling":
					th.press()
			elif str(th.get("_state")) in ["ready", "call"]:
				th.press()
		elif bool(gs.cinema.get("_active")) and not bool(gs.cinema.get("_waiting")):
			gs.cinema.advance()
		await p.frames(1)
	var view: Rect2 = Rect2(Vector2.ZERO, gs.get_viewport_rect().size)
	p.ok(not sun.is_empty(), "%s: the Sunreach assault played on the battlefield (fights seen: %s)" % [tag, str(told)])
	if not sun.is_empty():
		p.ok(float(sun["low"]) < 0.3, "%s: the bar fell to %d%% for the player during it" % [tag, int(round(100.0 * float(sun["low"])))])
		p.ok(str(sun["kind"]) == "brink" and str(sun["shout"]) == "FROM THE BRINK!" and view.encloses(sun["rect"]),
			"%s: its last word is \"%s\", inside the window (%s)" % [tag, str(sun["shout"]), str(sun["rect"])])
		p.ok(str(sun["score"]).begins_with("Decided. It stood at ") and str(sun["score"]).ends_with("% at its worst."), "%s: under the bar, \"%s\"" % [tag, str(sun["score"])])
	p.ok(sure.is_empty(), "%s: while both sides stand, the bar never says 100%% or 0%% (%s)" % [tag, str(sure.keys())])
	p.ok(late_one.is_empty(), "%s: no \"ONE MAN LEFT\" stands over a verdict (%s)" % [tag, str(late_one.keys())])
	var kept: String = str((_d["hashes"] as Array)[ROUND - 1])
	p.ok(Hash.world_hash(s.world) == kept, "%s: round %d played again as it was played (the kept hash)" % [tag, ROUND])
	if gs.recap.visible:
		gs.primary_action()
	await p.frames(6)


func _scale(sc: Array) -> void:
	var win: Window = p.get_window()
	win.mode = Window.MODE_WINDOWED
	win.size = Vector2i(1440, 900)
	Settings.data["ui_scale"] = sc[0]
	Settings.data["motion"] = sc[2]
	Settings.apply()
	await p.frames(10)


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = vp.get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR") + "/" + name + ".png")


func _until(cond: Callable, most: int) -> void:
	var guard := 0
	while not cond.call() and guard < most:
		guard += 1
		await p.frames(1)
