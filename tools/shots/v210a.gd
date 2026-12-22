## v2.10, the art and sound lane: every new picture and sound where a player meets it, as facts (docs/v210/cloud-run-1222-art.md).
## A batch may be taken out again (its "provisional install" commit reverted): a thing not in the build is said so in a line and
## its place must then show what it showed before, so the probe is green either way.
##   SHOT_DIR=/dir ./scripts/shot.sh v210a
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Career := preload("res://game/core/career.gd")
const Tour := preload("res://game/tour/tour.gd")
const AssetHooks := preload("res://game/core/asset_hooks.gd")
const HowTo := preload("res://game/ui/howto_screen.gd")
const Style := preload("res://game/core/style.gd")
const Weather := preload("res://engine/weather.gd")
const Types := preload("res://engine/types.gd")

const ROAD := "user://probe_v210a_tour.json"
const RECORD := "user://probe_v210a_career.json"
## how each kept war ended -> the ending it must paint
const WARS := [
	["res://wars/20261217T101525-1797503383.json", "capitals"],
	["res://wars/20261211T125620-1796993922.json", "orders"],
	["res://wars/20261209T112957-1796816431.json", ""],
	["res://wars/20261217T072920-1797492837.json", ""],
]
const MOMENTS := ["promotion", "medal_pin", "seal_break", "seal_warning", "claim_staked", "claim_broken", "record_open",
	"press_thump", "count_roll", "region_broken", "lead_won", "lead_lost", "level", "gamble_held", "herald", "brink", "last_man", "claim_drums"]
const EMBLEMS := ["broken", "lead", "level", "gamble", "herald", "claim"]

var p
var main: Control


func run(probe) -> void:
	p = probe
	Tour.PATH = ROAD
	Career.PATH = RECORD
	_rm()
	p.get_window().min_size = Vector2i(200, 200)
	p.get_window().size = Vector2i(1440, 900)
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(6)
	_sounds()
	await _howto()
	await _road()
	await _record()
	await _war_table()
	await _hotseat()
	main.queue_free()
	await p.frames(3)
	await _endings()
	_rm()
	Tour.PATH = Tour.DEFAULT_PATH
	Career.PATH = Career.DEFAULT_PATH
	p.log("v210a probe done")


func _there(path: String) -> bool:
	var yes: bool = ResourceLoader.exists(path)
	if not yes:
		p.log("  (not in the build: %s)" % path.get_file())
	return yes


func _sounds() -> void:
	Audio.tracing = true
	Audio.trace.clear()
	for n in MOMENTS:
		Audio.sfx(n, -60.0)
	var silent: Array = Audio.trace.filter(func(t): return not bool(t["ok"])).map(func(t): return str(t["name"]))
	var own: Array = MOMENTS.filter(func(n): return Audio.has_sfx(n))
	p.ok(silent.is_empty() or silent.all(func(n): return not Audio.BORROWED.has(n)), "every moment of v2.10 sounds, its own or the one it borrowed (silent: %s)" % str(silent))
	p.log("  %d of %d moments have a sound of their own" % [own.size(), MOMENTS.size()])
	for kind in ["storm", "snow", "mud", ""]:
		Audio.trace.clear()
		Audio.tent(kind)
		p.ok(Audio.trace.size() == 1 and bool(Audio.trace[0]["ok"]), "the tent %s plays %s" % ["in " + kind if kind != "" else "in fair weather", str(Audio.trace[0]["name"]) if not Audio.trace.is_empty() else "nothing"])
	Audio.ambience(false)
	for mood in ["road", "claim", "besieged", "endgame", "gazette"]:
		var missing: Array = (Audio.PLAYLISTS[mood] as Array).filter(func(t): return Audio._stream(Audio.MUSIC_DIR + str(t)) == null)
		p.log("  mood %s: %s%s" % [mood, str(Audio.PLAYLISTS[mood]), "" if missing.is_empty() else " (not in the build: %s)" % str(missing)])
		p.ok(missing.is_empty() or Audio.has_music(mood) or mood in ["road", "claim", "gazette"], "the %s mood has music, or is passed over" % mood)
	Audio.tracing = false


func _howto() -> void:
	main.show_howto(0)
	await p.frames(4)
	var book: Control = main.current
	var seen := {}
	var k := 0
	for title in HowTo.OWN_ART:
		var at: int = HowTo.page_of(title, main)
		if at < 0:
			continue
		book.page = at
		book._show()
		await p.frames(2)
		var own: String = "res://assets/art/howto_%s.webp" % HowTo.OWN_ART[title]
		if _there(own):
			p.ok(book._art.texture == Style.tex(own), "How to Play, \"%s\": its own picture (%s)" % [title, own.get_file()])
		p.ok(book._art.texture != null, "How to Play, \"%s\": a picture beside the words" % title)
		if book._art.texture != null:
			seen[book._art.texture.resource_path] = true
		await _snap("howto_%02d_%s" % [k, HowTo.OWN_ART[title]])
		k += 1


func _road() -> void:
	var road := {}
	var n := 0
	for q in Tour.POSTINGS:
		if n < 6:
			road[str(q["id"])] = {"medal": ["gold", "silver", "bronze"][n % 3], "tries": 1, "rounds": 7}
		n += 1
	var f := FileAccess.open(ROAD, FileAccess.WRITE)
	f.store_string(JSON.stringify({"version": 1, "postings": road, "tutorial_credit": ""}))
	f.close()
	main.show_tour()
	await p.frames(8)
	var scr: Control = main.current
	for leg in [1, 2]:
		scr.show_leg(leg)
		await p.frames(8)
		var icons := {}
		for id in scr.road.stations:
			var q: Dictionary = scr.road.stations[id].p
			var ic: String = AssetHooks.posting_icon(q, "")
			p.ok(ic == "posting_" + str(id) if _there("res://assets/icons/posting_%s.png" % id) else ic == "", "the Road: %s wears its own emblem" % str(q["name"]))
			icons[ic] = true
		await _snap("road_%d" % leg)


func _record() -> void:
	main.show_record()
	await p.frames(8)
	var bd: TextureRect = main.current.find_child("Backdrop", true, false)
	p.ok(bd != null and bd.texture != null, "the service record has its backdrop (%s)" % (bd.texture.resource_path.get_file() if bd != null and bd.texture != null else "none"))
	await _snap("record")


func _war_table() -> void:
	## a stormy war with nobody's face chosen: the bar's face, the tent, and each emblem on the report's banner
	var map: Types.MapDef = Types.MapDef.from_file("res://maps/known24.json")
	map.rules = Weather.RULES
	map.weather = true
	var seed := 28001
	for sd in range(28001, 29000):
		map.weather_seed = sd
		if Weather.at(map, 1).any(func(w): return str(w["kind"]) == "storm"):
			seed = sd
			break
	Audio.tracing = true
	Audio.trace.clear()
	main.start_game({"map": "res://maps/known24.json", "seed": seed, "length": "standard", "timer": 0, "deal": "random", "weather": true, "tutorial": false,
		"seats": [{"id": "red", "name": "You", "kind": "human", "ai": "", "portrait": "player"}, {"id": "blue", "name": "Captain Oren", "kind": "ai", "ai": "oren", "portrait": "oren"},
			{"id": "green", "name": "Governor Quill", "kind": "ai", "ai": "quill", "portrait": "quill"}]})
	await p.frames(20)
	var s: Node = main.session
	var gs: Control = main.current
	for k in 400:
		if s.phase == Session.Phase.PLANNING:
			break
		if s.phase == Session.Phase.OPENING and s.is_human(s.planner):
			s.auto_deploy()
			s.lock()
		if gs._seating_now():
			gs._seat_skip()
		if gs.intro != null and gs.intro.visible and gs.intro.has_method("_done"):
			gs.intro._done()
		await p.frames(5)
	p.ok(s.phase == Session.Phase.PLANNING, "a war in the storm reaches its first round")
	await p.frames(10)
	var beds: Array = Audio.trace.filter(func(t): return str(t["kind"]) == "ambience").map(func(t): return str(t["name"]))
	p.ok(not beds.is_empty() and str(beds[-1]) == ("ambience_rain" if Audio.has_music("ambience_rain") else "ambience_tent"), "...and the tent is heard in the rain (%s)" % str(beds))
	Audio.tracing = false
	var face: Texture2D = Style.portrait("player")
	p.ok(face != null and (not _there("res://assets/portraits/player.png") or face.resource_path.ends_with("player.png")), "the commander with no face chosen: %s" % (face.resource_path.get_file() if face else "none"))
	await _snap("war_storm")
	var cin: Control = gs.cinema
	cin.visible = true
	for e in EMBLEMS:
		cin._banner.visible = true
		cin._emblem.texture = Style.icon("beat_" + e)
		cin._emblem.visible = cin._emblem.texture != null
		cin._caption.text = {"broken": "Oren breaks your Heartlands", "lead": "You take the lead", "level": "Oren draws level with you", "gamble": "Nobody walked into Reef",
			"herald": "A great battle at Keep", "claim": "You claim the war!"}[e]
		cin._sub.text = "Its +4 recruits a round are gone until you hold it whole again."
		cin._banner.reset_size()
		await p.frames(4)
		var r: Rect2 = cin._banner.get_global_rect()
		p.ok(Rect2(Vector2.ZERO, gs.size).encloses(r) and r.size.y < 190.0, "the banner's emblem \"%s\": the whole banner on the screen (%d × %d)" % [e, int(r.size.x), int(r.size.y)])
		await _snap("beat_" + e)


func _hotseat() -> void:
	main.start_game({"map": "res://maps/knife7.json", "seed": 5, "length": "standard", "timer": 0, "deal": "random", "tutorial": false,
		"seats": [{"id": "red", "name": "Anna", "kind": "human", "ai": "", "portrait": "player"}, {"id": "blue", "name": "Ben", "kind": "human", "ai": "", "portrait": "you_corsair"}]})
	await p.frames(20)
	var s: Node = main.session
	var gs: Control = main.current
	for k in 200:
		if s.phase == Session.Phase.PASS:
			break
		if gs._seating_now():
			gs._seat_skip()
		await p.frames(4)
	var bd: TextureRect = gs._cover.find_child("PassCover", true, false)
	p.ok(s.phase == Session.Phase.PASS and gs._cover.visible and bd != null and bd.texture != null and bd.get_global_rect().size.x >= 1430.0,
		"two at one computer: the cover hides the whole table (%s)" % (bd.texture.resource_path.get_file() if bd != null and bd.texture != null else "none"))
	await _snap("hotseat")


func _endings() -> void:
	var go: Control = load("res://game/ui/game_over.gd").new()
	go.theme = load("res://game/core/style.gd").theme() ## (v2.11: as in the game: without it its buttons had no plates)
	p.get_tree().root.add_child(go)
	var k := 0
	for spec in WARS:
		var s: Node = _load(str(spec[0]))
		if s == null or str(s.winner) == "":
			p.fail("a kept war didn't load to its end: %s" % str(spec[0]))
			continue
		var how: String = str((s.outcome() as Dictionary).get("how", ""))
		go.session = s
		go.show_result()
		go.finish()
		await p.frames(10)
		var good: bool = s.is_human(s.winner)
		var kind: String = "conquest" if how in ["conquest", "domination"] else str(spec[1])
		var side: String = "victory" if good or go.medal_led() else "defeat"
		var want: String = "res://assets/art/%s_%s.webp" % [kind, side]
		if kind == "" or not _there(want):
			want = "res://assets/art/%s.webp" % side
		var got: Array = AssetHooks.ending(str(s.config.get("victory", "")), side == "victory", how)
		p.ok(str(got[0]) == want, "a war ended by %s (%s): the ending paints %s" % [how, side, want.get_file()])
		await _snap("ending_%d_%s_%s" % [k, how, side])
		var page: Control = go.open_gazette()
		page.finish()
		await p.frames(12)
		for side_crest in ["CrestLeft", "CrestRight"]:
			var cr: Control = page.find_child(side_crest, true, false)
			if cr != null:
				p.ok(page.paper.get_global_rect().encloses(cr.get_global_rect()) and cr.get_global_rect().end.y <= (page.find_child("Dateline", true, false) as Control).get_global_rect().position.y,
					"its %s stands on the paper, over the rule" % side_crest)
		var pl: Dictionary = page.edition.get("plate", {})
		var art: TextureRect = page.find_child("PlateArt", true, false)
		if _there("res://assets/gazette/plate_%s.webp" % str(pl.get("id", "none"))):
			p.ok(art != null or not page.plate_on, "its Gazette runs the plate \"%s\" (%s), or gave it up for the words" % [str(pl.get("caption", "")), "run" if art != null else "given up"])
			if art != null:
				p.ok(page.paper.get_global_rect().encloses(art.get_global_rect()), "...whole on the paper")
		await _snap("gazette_%d" % k)
		page.close()
		await p.frames(3)
		s.queue_free()
		k += 1


func _load(path: String) -> Node:
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(FileAccess.get_file_as_string(path))
	f.close()
	var s: Node = Session.new()
	s.instant = true
	p.get_tree().root.add_child(s)
	return s if s.load_save() else null


func _rm() -> void:
	for f in [ROAD, RECORD, Session.SAVE_PATH]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))


func _snap(name_in: String) -> void:
	await RenderingServer.frame_post_draw
	p.get_viewport().get_texture().get_image().save_png(OS.get_environment("SHOT_DIR").path_join("v210a_" + name_in + ".png"))
