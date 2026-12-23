## v2.11, round eight's fresh player (23 Dec): a Capital war won in its last round, two crowns to one each, 6 points to 17,
## staged from its record. "A Capital War still talks in points."
## - the regroup before the last round, then its orders: the plate names the rule (the most crowns) and who has the most, and
##   asks nobody for a third crown to be "held as a round ends"; the laurel on the bar is the crowns' leader's
## - the final count and the final standings have the crowns in them, the winner first
##   SHOT_DIR=/dir ./scripts/shot.sh v211k
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Style := preload("res://game/core/style.gd")
const CROWNS3 := "res://wars/20261223T055800-1798006354.json"

var p
var main: Control
var vp: Viewport


func run(probe) -> void:
	p = probe
	vp = p.get_viewport()
	for k in ["music", "sfx", "ambience", "voices"]:
		Settings.data[k] = 0.0
	Settings.data["gazette"] = false
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	p.get_window().size = Vector2i(1440, 900)
	for sc in [[1.0, "1440"], [1.15, "large"]]:
		Settings.data["ui_scale"] = sc[0]
		Settings.apply()
		await p.secs(0.5)
		await _last_round(str(sc[1]))
		await _ending(str(sc[1]))
	main.session.clear_save()
	p.log("v211k probe done")


func _save(rounds: int) -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CROWNS3))
	if rounds < 99:
		for k in ["sheets", "maneuvers", "hashes"]:
			d[k] = (d[k] as Array).slice(0, rounds)
		d["maneuvers"][-1] = {} ## (its regroup not made yet: the war opens on it)
		d["winner"] = ""
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()


func _words(from: Node) -> String:
	var out: Array = []
	for l in from.find_children("*", "Label", true, false):
		if (l as Label).is_visible_in_tree() and (l as Label).text != "":
			out.append((l as Label).text)
	return " | ".join(PackedStringArray(out))


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(OS.get_environment("SHOT_DIR") + "/v211k_" + name + ".png")


func _last_round(tag: String) -> void:
	_save(5)
	main.continue_game()
	await p.frames(10)
	var s: Node = main.session
	var gs: Control = main.current
	await p.secs(1.0)
	p.ok(s.phase == Session.Phase.MANEUVER, "%s: the war opens on the regroup before its last round" % tag)
	var before: String = _words(gs.objective.panel)
	p.ok(before.contains("THE MOST CROWNS WIN") and before.contains("next round"), "%s: in that regroup the plate has the last round's rule (%s)" % [tag, before])
	gs.primary_action()
	var guard := 0
	while guard < 3000 and not (s.phase == Session.Phase.PLANNING and s.is_last_round()):
		guard += 1
		await p.frames(1)
	gs._clear_banner()
	await p.secs(1.0)
	var said: String = _words(gs.objective.panel)
	p.ok(s.is_last_round() and said.contains("THE MOST CROWNS WIN") and said.contains("this round") and not said.contains("One more") and not said.contains("ONE CROWN FROM"),
		"%s: and in the last round's orders too: no third crown to hold for a round there isn't (%s)" % [tag, said])
	p.ok(said.contains("You hold the most, 2."), "%s: it says who has the most now" % tag)
	var worn: Array = []
	for id in gs.roster._rows:
		if (gs.roster._rows[id]["crown"] as Control).visible:
			worn.append(id)
	p.ok(worn == ["red"], "%s: the laurel on the bar is the crowns' leader's, not the points' (%s; points %s)" % [tag, str(worn), str(s.standings().map(func(r): return "%s %d" % [r["id"], r["score"]]))])
	var plate: Rect2 = gs.objective.panel.get_global_rect()
	p.ok(Rect2(Vector2.ZERO, gs.get_viewport_rect().size).encloses(plate), "%s: the plate is whole on the screen (%s)" % [tag, str(plate)])
	await _snap("1_last_round_" + tag)


func _ending(tag: String) -> void:
	_save(99)
	var s: Node = Session.new()
	s.instant = true
	p.get_tree().root.add_child(s)
	s.load_save()
	main.visible = false
	Settings.data["motion"] = "off"
	var recap: Control = load("res://game/ui/recap.gd").new()
	recap.session = s
	p.get_tree().root.add_child(recap)
	recap.show_round()
	await p.secs(0.6)
	recap.final_count.finish()
	await p.secs(0.4)
	var n: Array = []
	for r in recap.final_count.rows:
		n.append("%s %s" % [r["id"], (r["crowns"] as Label).text if r["crowns"] != null else "-"])
	n.sort()
	p.ok(n == ["blue 1", "gold 1", "green 0", "red 2"], "%s: the final count counts the crowns (%s)" % [tag, str(n)])
	var top: float = INF
	var first := ""
	for r in recap.final_count.rows:
		if (r["name"] as Label).global_position.y < top:
			top = (r["name"] as Label).global_position.y
			first = str(r["id"])
	p.ok(first == "red", "%s: the count told, the winner stands first (%s)" % [tag, first])
	await _snap("2_final_count_" + tag)
	recap.queue_free()
	await p.frames(3)
	var go: Control = load("res://game/ui/game_over.gd").new()
	go.theme = Style.theme()
	p.get_tree().root.add_child(go)
	go.session = s
	go.show_result()
	go.finish()
	await p.secs(1.0)
	go.finish()
	await p.secs(0.5)
	var grid: GridContainer = go.find_child("Standings", true, false)
	var cells: Array = grid.get_children().map(func(c): return (c as Label).text if c is Label else "?")
	var cols: int = grid.columns
	p.ok(cells[2] == "Crowns" and cells[cols + 1] == "You" and cells[cols + 2] == "2" and cells[2 * cols + 2] == "1" and cells.size() == cols * 5, "%s: the final standings have the crowns, the winner's first (%s)" % [tag, str(cells.slice(0, cols * 2))])
	var screen := Rect2(Vector2.ZERO, go.get_viewport_rect().size)
	p.ok(screen.encloses(grid.get_global_rect()), "%s: the table is whole on the screen" % tag)
	await _snap("3_standings_" + tag)
	go.queue_free()
	s.queue_free()
	Settings.data["motion"] = "paintings"
	main.visible = true
	await p.frames(3)
