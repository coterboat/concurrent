## probe-secs: 900
## v2.11, what the second round of fresh players hit on the Marshal's Road and at a shared computer, staged from their own
## kept wars (22 Dec): the posting's war on the title and the Road, its report's captions, its ending; the hotseat war's
## ending and paper. (The land that stayed lit on the next player's map is v29rc's, where the computer is passed.)
##   SHOT_DIR=/dir ./scripts/shot.sh v211w
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Style := preload("res://game/core/style.gd")
const ROAD := "res://wars/20261222T055458-1797919469.json" ## First Command, lost 5 to 6, Oren's capital taken in round 3
const HOT := "res://wars/20261222T060222-1797919602.json" ## Anna 6, Bert 5, Governor Quill out in round 2

var p
var main: Control
var gs: Control
var s: Node
var vp: Viewport


func run(probe) -> void:
	p = probe
	vp = p.get_viewport()
	for k in ["music", "sfx", "ambience", "voices"]:
		Settings.data[k] = 0.0
	Settings.data["speed"] = "fast"
	Settings.data["battles"] = "off"
	Settings.data["gazette"] = false
	_save(ROAD, 2)
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	p.get_window().size = Vector2i(1440, 900)
	Settings.apply()
	await p.secs(1.0)
	await _the_road()
	await _captions()
	await _ending(ROAD, "road")
	await _ending(HOT, "hotseat")
	await _garrison()
	s.clear_save()
	p.log("v211w probe done")


func _save(path: String, rounds: int) -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	if rounds < (d["sheets"] as Array).size():
		for k in ["sheets", "maneuvers", "hashes"]:
			d[k] = (d[k] as Array).slice(0, rounds)
		d["winner"] = ""
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()


func _words(root: Node) -> String:
	var out := ""
	for l in root.find_children("*", "Label", true, false) + root.find_children("*", "Button", true, false):
		if (l as Control).is_visible_in_tree():
			out += str(l.get("text")) + "\n"
	return out


func _the_road() -> void:
	p.ok(_words(main.current).contains("Continue  ·  First Command, round 3"), "the title's Continue names the posting its war is")
	main.show_tour()
	await p.secs(1.2)
	var t: Control = main.current
	t.choose("first_command")
	await p.secs(0.5)
	await _snap("1_road")
	var w: String = _words(t)
	p.ok(t.take_button.text == "Continue, round 3" and t.anew != null and w.contains("its war is saved at round 3") and not w.contains("Not yet fought"),
		"the Road offers to go on with the posting's war, and to begin it again (\"%s\")" % t.take_button.text)
	var anew: Control = t.anew
	p.ok(anew.get_global_rect().end.y <= 900.0 * vp.get_visible_rect().size.y / 900.0, "and both stand on the page")


func _captions() -> void:
	main.continue_game()
	await p.frames(10)
	s = main.session
	gs = main.current
	var guard := 0
	while s.phase != Session.Phase.PLANNING and guard < 1500:
		guard += 1
		await p.frames(1)
	gs._clear_banner()
	## long captions and short ones in turn, as a round of battles has them (a quiet round's are all one width: it showed
	## nothing on the tree that drifted)
	var c: Control = gs.cinema
	c.visible = true
	var hook: Callable = c.beat_hook
	c.beat_hook = Callable()
	c._pre = s.world
	c.session = s
	c.board = gs.board
	var mid: float = gs.get_global_rect().get_center().x
	var said: Array = []
	var worst := 0.0
	var hid := false
	var tall := 0.0
	var long := "Governor Quill's war chest is divided among the commanders who took his last lands"
	for step in [["long", long, false], ["short", "Assault on Quarry", false], ["short", "Assault on Quarry", true], ["long", long, true], ["short", "Assault on Quarry", true], ["short", "Assault on Docks", false]]:
		if bool(step[2]):
			c._show({"upto": -1, "caption": "THE ASSAULTS", "sub": "", "stage": "x", "delay": 9.0, "sound": ""}) ## (a stage's banner between)
			await p.frames(3)
		c._show({"upto": -1, "caption": step[1], "sub": "12 push on from Quarry into Docks.", "delay": 9.0, "sound": ""})
		await p.frames(3)
		var off0: float = c._banner.get_global_rect().get_center().x - mid
		said.append("%s%s %+d" % [step[0], " after a stage" if step[2] else "", int(round(off0))])
		worst = maxf(worst, absf(off0))
		hid = hid or c._banner.get_global_rect().intersects(gs._plate.get_global_rect())
		tall = maxf(tall, c._banner.size.y)
		if said.size() == 1:
			await _snap("2_caption_long")
	p.ok(worst < 3.0 and not hid and tall < 175.0, "a caption stands in the middle, off the plate, whatever came before it (px off it: %s; %.0f px tall at most)" % [", ".join(said), tall])
	c.beat_hook = hook
	c._banner.visible = false
	## a fight of the last report, its dice still rolling as it was skipped: it must not come to rest in the next one
	c._fight = {"upto": 999, "caption": "Assault on Quarry", "sub": "", "invasion": true, "event": {"kind": "Invasion", "attackerWon": true}, "a": "red", "b": "blue", "a_size": 5, "b_size": 2,
		"a_die": 5, "b_die": 2, "a_won": true, "left": 3, "resolves": "quarry", "focus": ["docks", "quarry"], "delay": 1.0, "fight": true}
	c._rolling = 0.4
	var told := {"captured": 0}
	s.auto_deploy()
	s.lock()
	var seen := 0
	var off := 0.0
	var over := 0
	guard = 0
	var shot := false
	while s.phase != Session.Phase.RECAP and guard < 4000:
		guard += 1
		await p.frames(1)
		var b: Control = gs.cinema._banner
		if gs.board.fx.any(func(x): return str(x.get("text", "")) in ["Captured", "A capital falls!", "Against the odds!"]):
			told["captured"] += 1
		if s.phase == Session.Phase.CINEMA and b.is_visible_in_tree() and b.size.x > 10.0:
			seen += 1
			off = maxf(off, absf(b.get_global_rect().get_center().x - gs.get_global_rect().get_center().x))
			if b.get_global_rect().intersects(gs._plate.get_global_rect()):
				over += 1
			if seen == 12 and not shot:
				shot = true
				await _snap("2_caption")
	p.ok(int(told["captured"]) == 0 and c._rolling <= 0.0, "nothing of the last report comes to rest in this one (a land said taken for %d frames of a round nobody attacked in)" % int(told["captured"]))
	p.ok(seen > 5 and off < 3.0 and over == 0, "every caption of the report stands in the middle, off the round's plate (%d frames, %.1f px at most from it, %d on the plate)" % [seen, off, over])


func _ending(path: String, name: String) -> void:
	_save(path, 99)
	var s2: Node = Session.new()
	s2.instant = true
	p.get_tree().root.add_child(s2)
	s2.load_save()
	main.visible = false
	var go: Control = load("res://game/ui/game_over.gd").new()
	go.theme = Style.theme()
	p.get_tree().root.add_child(go)
	go.session = s2
	go.show_result()
	go.finish()
	await p.secs(1.2)
	go.finish()
	await p.secs(0.6)
	await _snap("3_ending_" + name)
	var w: String = _words(go)
	if name == "road":
		p.ok(w.contains("–  Silver: Take Captain Oren's capital. Done, but it needs the medal before it."), "the ending says the capital was taken, and what the medal waited on")
		var m: RegExMatch = RegEx.create_from_string("fought (\\d+) battles against each other: you won (\\d+), Captain Oren (\\d+)").search(w)
		p.ok(m != null and int(m.get_string(1)) == int(m.get_string(2)) + int(m.get_string(3)), "the battles add up (%s)" % (m.get_string() if m else "no line"))
	else:
		p.ok(not w.contains("the round it swung") and w.contains("Anna took the lead, and was never caught."), "a lead taken in the first round swung nothing")
		var page: Control = go.open_gazette()
		page.finish()
		await p.secs(1.0)
		await _snap("4_gazette")
		p.ok(not _words(page).contains("never wide"), "the paper doesn't call a lead of five narrow")
		var sheet: Control = page.find_child("Page", true, false)
		for c in ["CrestLeft", "CrestRight"]:
			var cr: Control = page.find_child(c, true, false)
			p.ok(cr == null or sheet.get_global_rect().grow(2.0).encloses(cr.get_global_rect()), "the paper's %s is on the paper" % c)
	go.queue_free()
	s2.queue_free()
	await p.frames(3)
	main.visible = true


func _garrison() -> void:
	var lf: Control = load("res://game/ui/leader_face.gd").new()
	lf.size = Vector2(220, 220)
	lf.position = Vector2(500, 300)
	var tb: Control = load("res://game/ui/leader_face.gd").new()
	tb.size = Vector2(220, 220)
	tb.position = Vector2(800, 300)
	for x in [lf, tb]:
		p.get_tree().root.add_child(x)
	lf.setup("garrison", "neutral", "Neutral garrison")
	tb.setup("table", "", "")
	await p.secs(0.6)
	await _snap("5_crests")
	p.ok(lf._view._still != null and lf._view._still != Style.portrait("player") and tb._view._still != Style.portrait("player"), "a garrison without a commander wears a fort, and a shared moment a crown, never the player's own face")
	lf.queue_free()
	tb.queue_free()


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(OS.get_environment("SHOT_DIR") + "/v211w_" + name + ".png")
