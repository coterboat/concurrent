## probe-secs: 2400
## v2.9.4, the moments lane: the round's turning points, on the map, at the end of its report (game/ui/turn_beats.gd).
## The fresh players' own war (wars/20261217T043806-1797482928.json), its rounds 4, 5 and 7 played again through the game
## screen as they were played (their sheets sealed; Captain Oren plans as he did: the round ends on its kept hash), at
## 1440×900 and at Large text, with the report's camera leaning (motion "paintings", as every probe) and with motion off:
##   round 7  "Oren breaks your South Crown" on the report's banner, inside the window, its words
##            whole; BROKEN over Warmwater; every land of the region answering (the players: "only red lines in the report")
##   round 4  "Oren draws level with you" (11 points each): the camera stands back until every land is in view, his
##            lands answering (a new sole leader is v2.10's beat, probe v210b)
##   rounds 2 and 5, sealed through the seal's walk-in warning ("Seal anyway"): "Nobody walked into Olivespire", "Nobody
##            walked into Warmwater or Ironford" (Olivespire, walked into in round 5, left out), HELD over the land, "You
##            left it open, and the gamble held."
##   round 2  the players' Sunreach, Oren's capital, taken in a fight on the map: its card says "You take Sunreach, Captain
##            Oren's capital, with 2 left" and "A capital falls!" rises over it
##   SHOT_DIR=/dir ./scripts/shot.sh v29mt
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const Hash := preload("res://engine/hash.gd")

const WAR := "res://wars/20261217T043806-1797482928.json"
const CASES := [
	[7, "broken", "Oren breaks your South Crown"],
	[4, "level", "Oren draws level with you"],
	[2, "gamble", "Nobody walked into Olivespire"],
	[5, "gamble", "Nobody walked into Warmwater or Ironford"],
]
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
	Settings.data["battles"] = "off" ## the round's fights on the map's report; the battlefield is another probe's
	Settings.data["dice_help_seen"] = 2
	_d = JSON.parse_string(FileAccess.get_file_as_string(WAR))
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().min_size = Vector2i(200, 200)
	for sc in SCALES:
		await _scale(sc)
		for c in CASES:
			await _round(int(c[0]), str(c[1]), str(c[2]), str(sc[1]))
	await _scale(SCALES[0])
	if s != null:
		s.clear_save()
	p.log("v29mt probe done")


func _round(rn: int, kind: String, want: String, tag: String) -> void:
	## the war saved after round rn - 1, picked up, and round rn sealed as the player sealed it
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
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner) and not bool(gs.cinema.get("_active")), 1200)
	if s.phase != Session.Phase.PLANNING:
		p.ok(false, "%s round %d: the war picked up at its orders (phase %d)" % [tag, rn, s.phase])
		return
	if gs.recap.visible:
		gs.primary_action()
		await p.frames(10)
	var me: String = s.planner
	for raw in (_d["sheets"] as Array)[rn - 1]:
		if str(raw.get("playerId", raw.get("player_id", ""))) == me:
			s.drafts[me] = Types.Sheet.from_dict(raw)
	var err: String = ""
	if kind == "gamble":
		## sealed as a player seals: the walk-in warning stops the seal, and "Seal anyway" sends it
		gs._seal()
		await p.frames(6)
		var anyway: Button = null
		for bt in gs.find_children("*", "Button", true, false):
			if (bt as Button).is_visible_in_tree() and (bt as Button).text.contains("Seal anyway"):
				anyway = bt
		p.ok(anyway != null, "%s round %d: the seal warned of the walk-in first" % [tag, rn])
		if anyway != null:
			anyway.pressed.emit()
		await p.frames(4)
		if s.phase == Session.Phase.PLANNING:
			err = "still planning"
	else:
		err = s.lock()
	if err != "":
		p.ok(false, "%s round %d: the player's own sheet seals (%s)" % [tag, rn, err])
		return
	var seen := {}
	var guard := 0
	while guard < 6000 and (s.phase == Session.Phase.RESOLVING or s.phase == Session.Phase.CINEMA):
		guard += 1
		var c: Control = gs.cinema
		if bool(c.get("_active")) and c.index >= 0 and c.index < c.beats.size():
			var b: Dictionary = c.beats[c.index]
			if rn == 2 and str(b.get("resolves", "")) == "sunreach" and bool(b.get("fight", false)) and not seen.has("crown_card"):
				## the players' Sunreach, Oren's capital, on the map's card: named as it falls (battles off here)
				seen["crown_card"] = true
				var res: Label = c.get("_result")
				var wait := 0
				p.steady(true) ## (before the moment: in one long frame the report shows the card's verdict and moves on past it)
				while not res.text.contains("Sunreach") and wait < 900:
					wait += 1
					## (v2.11: a throw that outlasts the beat, as a long one does at Fast: the word was never seen then, one run in a few)
					c.set("_wait", minf(float(c.get("_wait")), 0.0))
					await p.frames(1)
				c.paused = true ## (the card held while the probe looks)
				p.steady(true)
				await p.secs(0.4)
				await _snap("v29mt_%s_r2_crown_card" % tag)
				p.steady(false)
				var floated := false
				for fx in gs.board.fx:
					if str(fx.get("text", "")) == "A capital falls!":
						floated = true
				c.paused = false
				var card: Control = c.get("_card")
				var rw: float = res.get_theme_font("font").get_string_size(res.text, HORIZONTAL_ALIGNMENT_LEFT, -1, res.get_theme_font_size("font_size")).x
				p.ok(rw <= card.size.x - 100.0, "%s round 2: the card's verdict fits inside its corners (%d px of %d)" % [tag, int(rw), int(card.size.x)])
				p.ok(res.text.contains("You take Sunreach, Captain Oren's capital, with ") and floated and card.visible,
					"%s round 2: the map's card names the capital as it falls (\"%s\"), \"A capital falls!\" over it" % [tag, res.text])
			if bool(b.get("reveal", false)) and not seen.has("reveal") and tag == "1440":
				seen["reveal"] = true
				c.paused = true
				p.steady(true)
				await p.secs(0.8)
				var said: String = str(c.get("_sub").text)
				await _snap("v29mt_%s_r%d_reveal" % [tag, rn])
				p.steady(false)
				c.paused = false
				p.ok(said.begins_with("You ") and said.contains(" · Oren ") and c.get("_banner").visible,
					"%s round %d: the reveal says whose the attacks are (\"%s\")" % [tag, rn, said])
			if str(b.get("caption", "")) == "The dust settles" and not seen.has("dust_pace"):
				seen["dust_pace"] = true
				p.ok(float(b.get("delay", 0.0)) == (1.3 if str(b.get("sub", "")) != "" else 0.65),
					"%s round %d: the dust settles holds %.2f with \"%s\" to say" % [tag, rn, float(b.get("delay", 0.0)), str(b.get("sub", ""))])
			if str(b.get("caption", "")) == "The dust settles" and not seen.has("dust") and tag == "1440":
				seen["dust"] = true ## what the round's report ended on before (the "before" picture)
				c.paused = true ## (the report waits while the probe looks)
				p.steady(true)
				await p.secs(1.0)
				await _snap("v29mt_%s_r%d_before_dust" % [tag, rn])
				p.steady(false)
				c.paused = false
			if str(b.get("turn", "")) == kind and not seen.has(kind):
				seen[kind] = true
				var pulsed := 0
				for id in b.get("pulse", []):
					pulsed += 1 if gs.board.shake.has(str(id)) else 0
				p.ok(pulsed > 0, "%s round %d: the lands answer (%d of %d)" % [tag, rn, pulsed, (b.get("pulse", []) as Array).size()])
				c.paused = true
				p.steady(true)
				await p.secs(1.6) ## the camera stands back or leans in; the lands answer
				await _facts(b, rn, kind, want, tag)
				p.steady(false)
				c.paused = false
		if bool(c.get("_active")) and not bool(c.get("_waiting")):
			c.advance()
		await p.frames(1)
	p.ok(seen.has(kind), "%s round %d: the report reached its %s beat" % [tag, rn, kind])
	var kept: String = str((_d["hashes"] as Array)[rn - 1])
	p.ok(Hash.world_hash(s.world) == kept, "%s round %d: played again as it was played, the round ends on its kept hash" % [tag, rn])
	if gs.recap.visible:
		gs.primary_action()
	await p.frames(6)


func _facts(b: Dictionary, rn: int, kind: String, want: String, tag: String) -> void:
	var c: Control = gs.cinema
	var cap: Label = c.get("_caption")
	var banner: Control = c.get("_banner")
	var rect: Rect2 = banner.get_global_rect()
	var view: Rect2 = Rect2(Vector2.ZERO, gs.get_viewport_rect().size)
	## its words whole: the caption's text, measured in its own font, fits the banner it stands in (the first form
	## ran "…THE SOUTH CROW" off the banner's right edge under Oren's speech, and a minimum-size check passed it)
	var font: Font = cap.get_theme_font("font")
	var fs: int = cap.get_theme_font_size("font_size")
	var text_w: float = font.get_string_size(cap.text.to_upper() if cap.uppercase else cap.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	## (v2.11: a long one takes two lines, cinema.gd CAPTION_W; then every line of it shows, and stands in the banner)
	var one_line: bool = cap.autowrap_mode == TextServer.AUTOWRAP_OFF
	var whole: bool = (text_w <= cap.get_global_rect().size.x + 1.0 if one_line else cap.get_line_count() <= 2) \
		and cap.get_visible_line_count() == cap.get_line_count() and rect.encloses(cap.get_global_rect().grow(-1.0))
	await _snap("v29mt_%s_r%d_%s" % [tag, rn, kind])
	p.ok(banner.visible and cap.text == want and view.encloses(rect) and whole,
		"%s round %d: the banner says \"%s\", inside the window (%s in %s), its words whole (%d px of text in %d, %d of %d lines shown)" % [tag, rn, cap.text, str(rect), str(view.size), int(text_w), int(cap.get_global_rect().size.x), cap.get_visible_line_count(), cap.get_line_count()])
	var board: Control = gs.board
	if kind == "gamble":
		var held := false
		for fx in board.fx:
			if str(fx.get("text", "")) == "HELD":
				held = true
		p.ok(held and str(c.get("_sub").text) == ("You left it open, and the gamble held." if rn == 2 else "You left them open, and the gamble held."),
			"%s round %d: HELD over %s, and \"%s\"" % [tag, rn, str(b.get("flash", "")), c.get("_sub").text])
	elif kind == "broken":
		var floated := false
		for fx in board.fx:
			if str(fx.get("text", "")) == "BROKEN":
				floated = true
		p.ok(floated and str(b.get("flash", "")) == "warmwater", "%s round 7: BROKEN rises over %s" % [tag, str(b.get("flash", ""))])
		p.ok(str(c.get("_sub").text).contains("until you hold it whole again"), "%s round 7: it says what the region paid (\"%s\")" % [tag, c.get("_sub").text])
	else:
		var all: Array = []
		for t in s.map.territory_ids():
			all.append(str(t))
		var stood: bool = not board.has_method("in_view") or board.in_view(all)
		p.ok(stood, "%s round %d: the camera stands back until every land is in view" % [tag, rn])
		p.ok(str(c.get("_sub").text).contains("points"), "%s round %d: with the points (\"%s\")" % [tag, rn, c.get("_sub").text])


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
