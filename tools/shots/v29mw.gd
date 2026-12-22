## v2.10 (the second session), the moments lane: the pause between wars. The title remembers the last war in a line
## over its credit (game/ui/last_war.gd), from a career kept in a file of the probe's own (never the player's):
##   a war won on the Marches over Captain Oren: "Last war · Victory on the Marches over Captain Oren, in 8 rounds.",
##   inside the window, clear of the credit, the rank badge and every button, at 1440×900 and at Large text;
##   a war lost: the winner and the player's place; a fresh career: no line at all.
## The player's own career is never touched (a fact at the end).
##   SHOT_DIR=/dir ./scripts/shot.sh v29mw
extends RefCounted

const Career := preload("res://game/core/career.gd")

const SCALES := [[1.0, "1440"], [1.15, "large"]]
const PROBE_CAREER := "user://probe_career_v29mw.json"

var p
var main: Control
var vp: Viewport


func run(probe) -> void:
	p = probe
	vp = p.get_viewport()
	for k in ["music", "sfx", "ambience", "voices"]:
		Settings.data[k] = 0.0
	var had: bool = FileAccess.file_exists(Career.DEFAULT_PATH)
	var stamp: int = FileAccess.get_modified_time(Career.DEFAULT_PATH) if had else 0
	Career.PATH = PROBE_CAREER
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().min_size = Vector2i(200, 200)
	var won := {"id": "w1", "when": "2026-12-17", "map": "marches18", "map_name": "The Marches", "rounds": 8, "winner": "Dad",
		"how": "points", "victory": "domination", "posting": "", "name": "Dad", "won": true, "place": 1, "of": 2, "score": 14,
		"rivals": [{"ai": "oren", "name": "Captain Oren"}], "medals": [], "merit": 3, "tutorial": false}
	var lost := won.duplicate(true)
	lost.merge({"map_name": "The Known World", "rounds": 10, "winner": "Governor Quill", "won": false, "place": 2, "of": 3}, true)
	for sc in SCALES:
		await _scale(sc)
		await _title(won, "won", str(sc[1]), "Last war · Victory on the Marches over Captain Oren, in 8 rounds.")
	await _scale(SCALES[0])
	await _title(lost, "lost", "1440", "Last war · Governor Quill took the Known World, in 10 rounds. You came 2nd of 3.")
	await _title({}, "fresh", "1440", "")
	_rm(PROBE_CAREER)
	Career.PATH = Career.DEFAULT_PATH
	p.ok(FileAccess.file_exists(Career.DEFAULT_PATH) == had and (not had or FileAccess.get_modified_time(Career.DEFAULT_PATH) == stamp),
		"the player's own service record is exactly as it was (%s)" % ("there, untouched" if had else "none, and none made"))
	p.log("v29mw probe done")


func _title(entry: Dictionary, kind: String, tag: String, want: String) -> void:
	_rm(PROBE_CAREER)
	var c: Dictionary = Career._blank()
	if not entry.is_empty():
		c["name"] = "Dad"
		c["wars"] = 1
		c["won"] = 1 if bool(entry["won"]) else 0
		c["log"] = [entry]
	Career._write(c)
	main.show_title()
	await p.frames(12)
	var t: Control = main.current
	var lw: Label = t.get("last_war")
	if want == "":
		p.ok(lw == null, "%s %s: a fresh career says nothing of a last war" % [tag, kind])
		return
	if lw == null:
		p.ok(false, "%s %s: the title remembers the last war" % [tag, kind])
		return
	await _snap("v29mw_%s_%s" % [tag, kind])
	var r: Rect2 = lw.get_global_rect()
	var view := Rect2(Vector2.ZERO, t.get_viewport_rect().size)
	var hits: Array = []
	for n in t.find_children("*", "Control", true, false):
		var c2: Control = n
		if c2 == lw or not c2.is_visible_in_tree() or c2.is_ancestor_of(lw):
			continue
		if (c2 is Button or c2.name == "Credit" or c2 == t.get("rank_badge")) and c2.get_global_rect().intersects(r):
			hits.append(str(c2.name))
	var font: Font = lw.get_theme_font("font")
	var w: float = font.get_string_size(lw.text, HORIZONTAL_ALIGNMENT_LEFT, -1, lw.get_theme_font_size("font_size")).x
	p.ok(lw.text == want and lw.is_visible_in_tree() and view.encloses(r) and w <= r.size.x + 1.0 and hits.is_empty(),
		"%s %s: \"%s\" over the credit, inside the window (%s), whole, clear of the credit, badge and buttons (%s)" % [tag, kind, lw.text, str(r), str(hits)])


func _scale(sc: Array) -> void:
	var win: Window = p.get_window()
	win.mode = Window.MODE_WINDOWED
	win.size = Vector2i(1440, 900)
	Settings.data["ui_scale"] = sc[0]
	Settings.apply()
	await p.frames(10)


func _rm(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = vp.get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR") + "/" + name + ".png")
