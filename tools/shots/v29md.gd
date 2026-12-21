## probe-secs: 2400
## v2.10 (the second session), the moments lane: player D's Capital war, told from the player's side
## (wars/20261217T101525-1797503383.json: the Isthmus, You against Captain Oren and Governor Quill, won with 2 of the 3
## crowns), rounds played again as they were played (each on its kept hash), with the battlefield for the player's fights:
##   round 2  Docks taken back: the report's banner says "You take Docks back!", not "YOUR CAPITAL FALLS!"; a rival's win
##            over the player from the brink is shouted in the player's loss's colour, not in gold
##   round 4  Quill's 16 beaten off from Docks: the verdict leads "DOCKS HOLDS: Quill falls back to …", and "DOCKS HOLDS!"
##            is shouted, inside the window
## At 1440×900 and at Large text.
##   SHOT_DIR=/dir ./scripts/shot.sh v29md
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const Hash := preload("res://engine/hash.gd")
const Style := preload("res://game/core/style.gd")

const WAR := "res://wars/20261217T101525-1797503383.json"
const SCALES := [[1.0, "1440", "paintings"], [1.15, "large", "paintings"]]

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
	Settings.data["roll_yourself"] = false
	Settings.data["dice_help_seen"] = 2
	_d = JSON.parse_string(FileAccess.get_file_as_string(WAR))
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().min_size = Vector2i(200, 200)
	for sc in SCALES:
		await _scale(sc)
		await _round(2, str(sc[1]))
		await _round(4, str(sc[1]))
	await _scale(SCALES[0])
	if s != null:
		s.clear_save()
	p.log("v29md probe done")


func _round(rn: int, tag: String) -> void:
	var d: Dictionary = _d.duplicate(true)
	for k in ["sheets", "maneuvers", "hashes"]:
		d[k] = (d[k] as Array).slice(0, rn - 1)
	d["winner"] = ""
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	main.continue_game()
	await p.frames(10)
	s = main.session
	gs = main.current
	var guard := 0
	while not (s.phase == Session.Phase.PLANNING and s.is_human(s.planner) and not bool(gs.cinema.get("_active"))) and guard < 1500:
		guard += 1
		await p.frames(1)
	if s.phase != Session.Phase.PLANNING:
		p.ok(false, "%s round %d: the war picked up at its orders (phase %d)" % [tag, rn, s.phase])
		return
	if gs.recap.visible:
		gs.primary_action()
		await p.frames(10)
	var me: String = s.planner
	for raw in (_d["sheets"] as Array)[rn - 1]:
		if str(raw.get("playerId", "")) == me:
			s.drafts[me] = Types.Sheet.from_dict(raw)
	var err: String = s.lock()
	if err != "":
		p.ok(false, "%s round %d: the player's own sheet seals (%s)" % [tag, rn, err])
		return
	var th: Control = gs.get("theater")
	var shouts := {} ## land -> [shout, colour, result]
	var captions: Array = []
	guard = 0
	while guard < 20000 and (s.phase == Session.Phase.RESOLVING or s.phase == Session.Phase.CINEMA):
		guard += 1
		if th != null and th.visible:
			if str(th.get("_state")) == "done":
				var bi: int = int(th.get("_bi"))
				var bs: Array = th.get("_beats")
				var land: String = str((bs[bi] as Dictionary).get("resolves", "")) if bi >= 0 and bi < bs.size() else ""
				if land == "":
					land = str(((bs[bi] as Dictionary).get("focus", [""]) as Array)[0]) if bi >= 0 and bi < bs.size() else ""
				if not shouts.has(land):
					var sh: Label = th.get("_shout")
					shouts[land] = [sh.text if sh.modulate.a > 0.05 else "", sh.get_theme_color("font_color"), str(th.get("_result").text), sh.get_global_rect()]
					if rn == 4 and land == "docks":
						p.steady(true)
						await p.secs(0.3)
						await _snap("v29md_%s_r4_docks_holds" % tag)
						p.steady(false)
				th.press()
			elif str(th.get("_state")) in ["ready", "call"]:
				th.press()
		elif bool(gs.cinema.get("_active")):
			var c: Control = gs.cinema
			if c.index >= 0 and c.index < c.beats.size() and (c.beats[c.index] as Dictionary).has("capital_taken"):
				var cap: String = str((c.beats[c.index] as Dictionary).get("caption", ""))
				if not captions.has(cap):
					captions.append(cap)
					if rn == 2 and cap.contains("back"):
						c.paused = true
						p.steady(true)
						await p.secs(0.6)
						await _snap("v29md_%s_r2_crown_back" % tag)
						p.steady(false)
						c.paused = false
			if not bool(c.get("_waiting")):
				c.advance()
		await p.frames(1)
	var view: Rect2 = Rect2(Vector2.ZERO, gs.get_viewport_rect().size)
	if rn == 2:
		p.ok(captions.has("You take Docks back!") and not str(captions).to_upper().contains("YOUR CAPITAL FALLS"),
			"%s round 2: Docks taken back is told so on the report's banner (%s)" % [tag, str(captions)])
		var rival_brink := false
		var gold_over_us := false
		for land in shouts.keys():
			if str(shouts[land][0]) == "FROM THE BRINK!" and not str(shouts[land][2]).begins_with("YOU"):
				rival_brink = true
				gold_over_us = gold_over_us or (shouts[land][1] as Color).is_equal_approx(Style.GOLD)
		p.ok(rival_brink and not gold_over_us, "%s round 2: Oren's win over you from the brink is shouted, and not in gold (%s)" % [tag, str(shouts)])
	else:
		var dk: Array = shouts.get("docks", [])
		p.ok(not dk.is_empty() and str(dk[2]).begins_with("DOCKS HOLDS: ") and str(dk[0]) == "DOCKS HOLDS!" and view.encloses(dk[3]),
			"%s round 4: Quill beaten off from Docks: \"%s\", shouted \"%s\" inside the window" % [tag, str(dk[2]) if not dk.is_empty() else "", str(dk[0]) if not dk.is_empty() else ""])
	p.ok(Hash.world_hash(s.world) == str((_d["hashes"] as Array)[rn - 1]), "%s round %d: played again as it was played (the kept hash)" % [tag, rn])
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
