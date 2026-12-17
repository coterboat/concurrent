## v2.10 (the second session), the moments lane: a fallen commander says nothing more. Player C's war
## (wars/20261217T072920-1797492837.json: the Isthmus, You against Captain Oren and Governor Quill; Oren wiped out in round
## 1) picked up at round 2's orders: Oren's face in the roll call is down, and asked for a taunt or a capital's lament it
## says nothing (no bubble, no line heard, nothing for the report to quote), while Quill, still in the war, still can.
## (Player C: "Ready or not, here I come!" quoted from Captain Oren in round 2's report; "Right. New capital. Nobody
## panic" as his capital fell with his last land.) At 1440×900.
##   SHOT_DIR=/dir ./scripts/shot.sh v29mf
extends RefCounted

const Session := preload("res://game/core/session.gd")

const WAR := "res://wars/20261217T072920-1797492837.json"

var p
var main: Control
var vp: Viewport


func run(probe) -> void:
	p = probe
	vp = p.get_viewport()
	for k in ["music", "sfx", "ambience", "voices"]:
		Settings.data[k] = 0.0
	Settings.data["speed"] = "fast"
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(WAR))
	for k in ["sheets", "maneuvers", "hashes"]:
		d[k] = (d[k] as Array).slice(0, 1)
	d["winner"] = ""
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().min_size = Vector2i(200, 200)
	main.continue_game()
	await p.frames(10)
	var s: Node = main.session
	var gs: Control = main.current
	var guard := 0
	while not (s.phase == Session.Phase.PLANNING and s.is_human(s.planner)) and guard < 1200:
		guard += 1
		await p.frames(1)
	await p.frames(20)
	var oren := ""
	var quill := ""
	for seat in s.seats:
		if str(seat.get("ai", "")) == "oren":
			oren = str(seat["id"])
		elif str(seat.get("ai", "")) == "quill":
			quill = str(seat["id"])
	var faces: Dictionary = gs.roster.faces
	if not faces.has(oren) or not faces.has(quill):
		p.ok(false, "the roll call has Oren's and Quill's faces (%s)" % str(faces.keys()))
		return
	var of: Control = faces[oren]
	var qf: Control = faces[quill]
	p.ok(bool(of.get("_dead")), "Oren, out in round 1, is down in the roll call")
	var heard_before: int = (of.get("heard") as Array).size()
	of.react("win", "taunt", 3.0)
	of.react("lose", "capital_lost", 3.0)
	await p.secs(1.0)
	var bubble: Label = of.get("_bubble_text")
	var oren_said: bool = (of.get("heard") as Array).size() > heard_before or (bubble != null and bubble.is_visible_in_tree() and bubble.text != "")
	await _snap("v29mf_fallen_quiet")
	p.ok(not oren_said, "asked for a taunt and a capital's lament, the fallen Oren says nothing (heard %s)" % str(of.get("heard")))
	var q_before: int = (qf.get("heard") as Array).size()
	qf.react("win", "taunt", 3.0)
	await p.secs(4.0)
	p.ok((qf.get("heard") as Array).size() > q_before, "Quill, still in the war, still has his word (%s)" % str(qf.get("heard")))
	s.clear_save()
	p.log("v29mf probe done")


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = vp.get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR") + "/" + name + ".png")
