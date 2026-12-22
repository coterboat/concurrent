## v2.7 the voices lane: rivals who remember. As facts, on the real war table:
## - a line with words and no voice yet shows them (in a commander's bubble, and over the advisor's head),
##   holds the floor for a reading time in silence, and the voice queue's rules stand around it;
## - a rival you have met greets you by your record against him, a first meeting keeps his greeting;
## - a grudge spoken on the round his own orders, planned by the AI, march on the one who gave it: in a war
##   for points (Standard) the march is the deed, his plans leaning on nobody; in a war whose rivals plan by
##   their grudges (Secret orders, a Capital war) only the one his plans leaned on (session.grudge_of as his
##   orders were sealed), and not when he stands far above the one who hurt him; once; a quarrel between
##   two rivals, answered; a capital for a capital; a rival's
##   region; a rival's fall and another's view of it; the comeback; the last stand; the war's last round;
## - a claim to the war (rules 24): the report says it, the claimant has his word, the next round opens on
##   it (the banner, the advisor saying what must be done; an order revealed), a broken one brings relief;
## - the report reads true for a red seat (Dad's by default): his gains in the gain colour, not his seat's pink,
##   a melee he lost with its numbers, a walk-in between rivals nobody's loss, a rival's lead after his fights;
## - nobody says the same words twice, one grudge a round; and every bubble and card fits at 1440×900 and
##   at Large text (1252×783).
## The moments are set on a live war by hand (its story, its marches, its record) and the table's own hooks
## are called, as the report and the recap call them: a whole war meets each one only by luck.
##   SHOT_DIR=/dir ./scripts/shot.sh v27v
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Lines := preload("res://game/core/lines.gd")
const LeaderFace := preload("res://game/ui/leader_face.gd")
const Banter := preload("res://game/core/banter.gd")
const Moments := preload("res://game/ui/moments.gd")
const Recap := preload("res://game/ui/recap.gd")
const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Career := preload("res://game/core/career.gd")
const Ai := preload("res://engine/ai.gd")
const Rng := preload("res://engine/rng.gd")
const Victory := preload("res://engine/victory.gd")
const Style := preload("res://game/core/style.gd")

## [the window, its text size, a name]
const SCREENS := [[Vector2i(1440, 900), 1.0, "1440"], [Vector2i(1440, 900), 1.15, "large"]]
const RECORD := {"varek": {"wars": 1, "won": 0, "lost": 1, "last": "lost"}, "imre": {"wars": 5, "won": 4, "lost": 1, "last": "won"}}
const RECORD_FILE := "user://v27v_probe_career.json" ## the service record this probe plays against (Career.PATH)

var p
var main: Control
var gs: Control
var s: Node
var _tag := "1440"
var _long_banner: Array = [] ## the claim banner with the longest words (an order revealed), for Large text


func run(probe) -> void:
	p = probe
	for k in ["music", "sfx", "ambience"]:
		Settings.data[k] = 0.0
	Settings.data["voices"] = 0.6 ## lines take their turns as they would (the master bus is muted: tools/probe.gd)
	Settings.data["speed"] = "fast"
	Settings.data["battles"] = "off"
	p.get_window().size = Vector2i(1440, 900)
	await p.frames(3)
	await _soundless()
	## the service record's own file, with a record in it (nothing is written under a probe: Career.on())
	var f := FileAccess.open(RECORD_FILE, FileAccess.WRITE)
	f.store_string(JSON.stringify({"versus": RECORD}))
	f.close()
	var was_path: String = Career.PATH
	Career.PATH = RECORD_FILE
	await _greeting()
	await _to_planning()
	await _grudge()
	await _quarrel()
	await _revenge()
	await _region()
	await _fallen()
	await _report()
	await _comeback()
	await _last_stand()
	await _last_round()
	await _claim()
	_never_twice()
	await _large()
	await _war_over()
	Career.PATH = was_path
	DirAccess.remove_absolute(ProjectSettings.globalize_path(RECORD_FILE))
	p.log("v27v probe done")


# ------------------------------------------------------------------ a line with no voice

func _soundless() -> void:
	var stage := Control.new()
	stage.size = Vector2(1440, 900)
	p.get_tree().root.add_child(stage)
	var bg := ColorRect.new()
	bg.color = Color(0.16, 0.12, 0.09)
	bg.size = Vector2(1440, 900)
	stage.add_child(bg)
	## (11-26: the kept takes are in, so the line with no voice is one still waiting on the review, and the line
	## behind it one that speaks: Hask's grudge, kept then, or his old "win" if the owner has since taken it back)
	var silent: Array = _silent_line()
	var sw: String = str(silent[0]) if silent.size() == 2 else "ysolde"
	var sk: String = str(silent[1]) if silent.size() == 2 else "grudge_walkin"
	var hk: String = "grudge_walkin" if Lines._voice_of("hask", "grudge_walkin", 0) != "" else "win"
	var v: Control = _face(stage, sw, "blue", Vector2(140, 160), "right")
	var h: Control = _face(stage, "hask", "green", Vector2(140, 480), "right")
	var a: Control = _face(stage, "advisor", "", Vector2(980, 600), "none")
	await p.frames(4)
	Audio.skip_voice()
	p.ok(silent.size() == 2 and Lines.voice_path(sw, sk) == "" and Lines.unvoiced(sw, sk),
		"%s's %s has its words and no voice (it waits on the review)" % [sw.capitalize(), sk])
	var secs: float = v.react("alarm", sk, 3.0)
	await p.frames(2)
	var words: String = Lines.text(sw, sk)
	p.ok(v._bubble.visible and v._bubble_text.text == "“%s”" % words, "a line with no voice shows its words in the bubble: %s" % v._bubble_text.text)
	p.ok(secs >= 1.8 and Audio.voice_playing() and not Audio._voice.playing,
		"...and holds the floor for a reading time, in silence (%.1f s, nothing played)" % secs)
	var hp: String = Lines.voice_path("hask", hk)
	h.react("win", hk, 3.0)
	await p.frames(2)
	p.ok(hp != "" and Audio.voice_waiting() and not h._bubble.visible and not Audio._voice.playing,
		"a line with a voice the game starts meanwhile waits its turn (Hask's %s: his words aren't up, nothing plays)" % hk)
	await _snap("01_soundless")
	var t0 := Time.get_ticks_msec()
	var up: bool = await _until(func(): return h._bubble.visible, int((secs + 2.0) * 60.0))
	var waited: float = float(Time.get_ticks_msec() - t0) / 1000.0
	var spoken: bool = Audio._voice.playing and Audio._voice.stream != null and Audio._voice.stream.resource_path == hp
	p.ok(up and _is("hask", hk, h.said) and waited >= secs - 0.6 and spoken,
		"...and is spoken when the silent one has had its time (after %.1f s of its %.1f: %s)" % [waited, secs, hp.get_file()])
	## a line that waits past five seconds for a silent one is dropped, as it is behind a spoken one
	Audio.skip_voice()
	var held: float = Audio.voice("", false, Callable(), 6.2)
	var q: float = Audio.voice(Lines.voice_path("varek", "win"), false)
	await p.secs(6.6)
	p.ok(held > 6.0 and q < 0.0 and not Audio._voice.playing and not Audio.voice_waiting(),
		"a line kept waiting past 5 s by a silent one is dropped (queued %.0f, played %s)" % [q, str(Audio._voice.playing)])
	## a line queued by a face that goes (the war left mid-line) goes with it, quietly
	Audio.skip_voice()
	var gone: Control = _face(stage, "imre", "gold", Vector2(600, 160), "right")
	await p.frames(2)
	Audio.voice("", false, Callable(), 2.0)
	gone.react("win", "region", 3.0)
	await p.frames(1)
	var queued: bool = Audio.voice_waiting()
	gone.free()
	await p.secs(2.6)
	p.ok(queued and not Audio.voice_playing() and not Audio.voice_waiting(),
		"a line queued by a face since freed is dropped when its turn comes, and nothing plays")
	## the advisor's face has no bubble: a line of his with no voice puts its words over his head (one still
	## waiting on the review, or, with every line of his voiced since 11-26, the words-only path itself)
	Audio.skip_voice()
	var ak: String = _silent_line("advisor")[1] if _silent_line("advisor").size() == 2 else ""
	if ak != "":
		a.react("alarm", ak, 3.0)
	else:
		ak = "last_lands"
		a.say_text(Lines.text("advisor", ak), 3.0, "", true)
	await p.frames(3)
	var ar: Rect2 = Rect2(a._bubble.global_position, a._bubble.size)
	p.ok(a._bubble.visible and _is("advisor", ak, a.said) and ar.end.y <= a.get_global_rect().position.y + 2.0,
		"the advisor's line with no voice: its words over his head (%s)" % a._bubble_text.text)
	## ...and one with its voice is heard, not read: nothing over his head
	Audio.skip_voice()
	a._bubble.visible = false
	var said_one: float = a.react("alarm", "last_lands", 3.0) if Lines._voice_of("advisor", "last_lands", 0) != "" else -1.0
	await p.frames(3)
	p.ok(said_one < 0.0 or (said_one > 0.5 and not a._bubble.visible and Audio._voice.playing),
		"the advisor's line with its voice (last_lands, kept 11-26) is spoken, with nothing over his head (%.1f s)" % said_one)
	## a word for someone at the table names them
	v.say_text(Lines.text("varek", "quarrel"), 3.0, "Hask")
	await p.frames(2)
	p.ok(v._bubble_text.text.begins_with("To Hask: “"), "a word for a rival names him: %s" % v._bubble_text.text)
	await _snap("02_advisor_words")
	Audio.skip_voice()
	stage.queue_free()
	await p.frames(2)


func _face(parent: Control, who: String, pid: String, at: Vector2, side: String) -> Control:
	var f: Control = LeaderFace.new()
	f.custom_minimum_size = Vector2(150, 150)
	f.size = Vector2(150, 150)
	f.position = at
	f.bubble_side = side
	parent.add_child(f)
	f.setup(who, pid, who.capitalize())
	return f


# ------------------------------------------------------------------ the greeting

func _greeting() -> void:
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	main.start_game({"map": "res://maps/known24.json", "seed": 27, "length": "standard", "timer": 0, "deal": "random", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"},
		{"id": "green", "name": "Commodore Hask", "kind": "ai", "ai": "hask", "portrait": "hask"},
		{"id": "gold", "name": "Admiral Imre", "kind": "ai", "ai": "imre", "portrait": "imre"}]})
	await p.frames(10)
	s = main.session
	gs = main.current
	var seen := {}
	var guard := 0
	## (a card's words are all set the frame it shows, and it stands 2.4 s by the wall clock: read them then. Read
	## 6 frames later, on a box that draws a frame every half second, the probe got the next commander's words under
	## Varek's name, or missed his card altogether)
	while guard < 3000 and seen.size() < 3:
		guard += 1
		var sid: String = gs.intro.seat_id
		if gs.intro.visible and sid != "" and not seen.has(sid):
			seen[sid] = {"greeting": gs.intro.greeting, "line": gs.intro._line.text, "record": gs.intro._record.text if gs.intro._record.visible else ""}
			if sid == "blue":
				await p.frames(6)
				await _snap("03_greeting_varek")
		await p.frames(1)
	var v: Dictionary = seen.get("blue", {})
	p.ok(str(v.get("greeting", "")) == "greet_victor" and str(v.get("line", "")) == "“%s”" % Lines.text("varek", "greet_victor") and str(v.get("record", "")) == "Met once before: you lost.",
		"Varek, who beat you last time (the service record says so), says so, and the card gives the record: %s" % str(v))
	var i: Dictionary = seen.get("gold", {})
	p.ok(str(i.get("greeting", "")) == "greet_behind" and str(i.get("record", "")) == "5 wars between you: you won 4, lost 1.",
		"Imre, four wars down to you, greets you by the score: %s" % str(i))
	var hk: Dictionary = seen.get("green", {})
	p.ok(str(hk.get("greeting", "")) == "greet" and str(hk.get("line", "")) == "“%s”" % Lines.text("hask", "greet") and str(hk.get("record", "x")) == "",
		"Hask, met for the first time, keeps his greeting and shows no record: %s" % str(hk))


func _to_planning() -> void:
	await _until(func(): return s.phase == Session.Phase.OPENING and s.is_human(s.planner) and not gs._seating_now(), 2400)
	await p.frames(20)
	var bar_text: String = _texts(gs.bar)
	p.ok(bar_text.contains("Choose our capital, Commander. I have marked") and not bar_text.contains("Name our capital"),
		"at deployment the advisor asks us to choose our capital, the crown already on one (Dad's first hour: \"name\" read as typing one)")
	s.auto_deploy()
	gs.primary_action()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner) and not gs.cinema.visible, 2400)
	await p.frames(60)
	Audio.skip_voice()
	p.ok(s.phase == Session.Phase.PLANNING and gs.talk != null, "the war reaches its first round, and the table has its talk (phase %d)" % s.phase)


# ------------------------------------------------------------------ the war's record, set by hand

func _hist(n: int, story: Dictionary = {}, score: Dictionary = {}, terr: Dictionary = {}) -> void:
	## the war as if n rounds had been fought (the nth is the one being told): the same standings each
	## round unless told otherwise
	s.history = []
	for r in n + 1:
		s.history.append({"round": r, "score": score.get(r, {"red": 8, "blue": 7, "green": 6, "gold": 5}),
			"terr": terr.get(r, {"red": 6, "blue": 6, "green": 6, "gold": 6}), "story": story.get(r, [])})
	s.pre_world = s.world.clone()


func _border(a: String, b: String) -> Array:
	## [a land of a's, a land of b's next to it]
	for t in MapLib.player_territory_ids(s.world, a):
		for n in MapLib.neighbors(s.map, t):
			if s.world.get_territory(n).owner == b:
				return [t, str(n)]
	return [str(MapLib.player_territory_ids(s.world, a)[0]), str(MapLib.player_territory_ids(s.world, b)[0])]


func _marches(pid: String, from: String, to: String) -> void:
	var log: Array = s.rounds_log.duplicate()
	log.append([{"playerId": pid, "packets": [{"from": from, "to": to, "strength": 3}]}])
	s.rounds_log = log


func _reveal() -> void:
	gs._on_beat({"reveal": true, "caption": "Orders revealed", "sub": ""})


func _said(pid: String, who: String, key: String, frames: int = 900) -> bool:
	var f: Control = gs.bar.advisor if pid == "advisor" else gs.roster.faces[pid]
	return await _until(func(): return _is(who, key, f.said), frames)


# ------------------------------------------------------------------ the moments

func _grudge() -> void:
	## A rival speaks of a grudge on the round his orders march on the one who gave it. In a war for points
	## (this war: Standard, the one most tables play) the rivals plan as v2.6's did, by no grudge, so the march
	## is the deed. Where they plan by their grudges (rules 24: a war of Secret orders here, a Capital war the
	## same) the one he speaks of must be the one his plans leaned on (session.grudge_of). His orders here are
	## his own, planned by the AI.
	await _quiet()
	var was: Types.World = s.world
	var was_victory: String = s.map.victory
	var pair: Array = _border("blue", "red")
	var took := [{"kind": "capital", "by": "red", "from": "blue", "land": pair[1]}]
	## Dad stands level with him (in a war whose rivals lean, Varek's plans would lean on Dad)
	var high: Types.World = was.clone()
	var given := 0
	for t in MapLib.player_territory_ids(was, "gold"):
		if given < 3:
			high.set_hex(str(t), "red", 2)
			given += 1
	high.set_hex(str(pair[0]), "blue", 12)
	high.set_hex(str(pair[1]), "red", 1)
	## 1. the war for points: his plans lean on nobody, his own orders march on Dad, and he speaks of it
	_sealing(high, 4, {3: took})
	var none: Dictionary = s.grudge_of("blue")
	var sheet: Dictionary = Ai.plan(s.world, s.map, "blue", Rng.derive_stream(s.match_seed, 4, "ai|blue"), s.brain_of("blue")).to_dict()
	var marches: Dictionary = Banter.marching([sheet], s.world)
	p.ok(s.map.victory == Victory.DOMINATION and not s.rivals_lean() and none.is_empty() and (marches.get("blue", {}) as Dictionary).has("red"),
		"in a war for points Varek's plans lean on no grudge, as v2.6's didn't (session.grudge_of: %s), and his own orders, planned by the AI, march on Dad's lands (%s)" % [str(none), str(marches.get("blue", {}).keys())])
	_told(4, [sheet])
	var n0: int = gs.talk.staged.size()
	_reveal()
	var said: bool = await _said("blue", "varek", "grudge_capital")
	var f: Control = gs.roster.faces["blue"]
	var st: Dictionary = gs.talk.staged[n0] if gs.talk.staged.size() > n0 else {}
	p.ok(said and f.said_to == "" and gs._spoken.has("reveal") and str(st.get("to", "")) == "red" and gs.talk.banter.acting_on(s, "blue") == "",
		"...so his march is the deed: he speaks of the grudge, to Dad, after the advisor's word: “%s” (to %s)" % [f.said, str(st.get("to", ""))])
	await p.frames(4)
	p.ok(_inside(Rect2(f._bubble.global_position, f._bubble.size)), "...his words fit on the screen under his face in the roster")
	await _snap("04_grudge")
	await p.secs(1.0)
	_reveal()
	await p.secs(4.5)
	p.ok(gs.talk.staged.size() == n0 + 1, "one grudge a round: the orders opening again bring no second word (%d staged)" % (gs.talk.staged.size() - n0))
	## 2. a war whose rivals plan by their grudges (Secret orders, none dealt here): another war at the same
	## table, so his line is his to say again
	await _quiet()
	s.map.victory = Victory.ORDERS
	gs.talk.banter.said.erase("varek|grudge_capital")
	## Dad stands far beneath him: revenge isn't piling on the weak, so his plans lean on nobody, and though
	## he marches on Dad he says nothing of it
	var low: Types.World = was.clone()
	for t in MapLib.player_territory_ids(was, "red"):
		if str(t) != str(pair[1]):
			low.set_hex(str(t), "blue", 2)
	_sealing(low, 3, {2: took})
	var nobody: Dictionary = s.grudge_of("blue")
	_told(3, [{"playerId": "blue", "packets": [{"from": pair[0], "to": pair[1], "strength": 3}]}])
	n0 = gs.talk.staged.size()
	_reveal()
	await p.secs(5.0) ## (a grudge would be up 3.4 s after the orders open)
	p.ok(s.rivals_lean() and nobody.is_empty() and gs.talk.banter.acting_on(s, "blue") == "" and gs.talk.staged.size() == n0,
		"in a war of Secret orders, a grudge he doesn't act on: Dad stands far beneath Varek (grudge_of is empty), and though he marches on Dad he says nothing")
	await _quiet()
	## Dad stands level with him: Varek's plans lean on Dad, his own orders march on Dad, and he says so
	_sealing(high, 6, {5: took})
	var want: Dictionary = s.grudge_of("blue")
	var sheet2: Dictionary = Ai.plan(s.world, s.map, "blue", Rng.derive_stream(s.match_seed, 6, "ai|blue"), s.brain_of("blue")).to_dict()
	var marches2: Dictionary = Banter.marching([sheet2], s.world)
	p.ok(str(want.get("on", "")) == "red" and (marches2.get("blue", {}) as Dictionary).has("red"),
		"...and with Dad level with him, as the orders are sealed Varek's plans lean on Dad (session.grudge_of: %s), and his own orders march on Dad's lands (%s)" % [str(want), str(marches2.get("blue", {}).keys())])
	_told(6, [sheet2])
	n0 = gs.talk.staged.size()
	_reveal()
	## (his face still shows the same words from the first war: wait for this round's line to be staged)
	var up2: bool = await _until(func(): return gs.talk.staged.size() > n0, 900)
	var said2 := false
	if up2:
		said2 = await _said("blue", "varek", "grudge_capital")
	var st2: Dictionary = gs.talk.staged[n0] if gs.talk.staged.size() > n0 else {}
	p.ok(said2 and str(st2.get("to", "")) == str(want.get("on", "-")) and gs.talk.banter.acting_on(s, "blue") == "red",
		"...so he speaks of that grudge, to that commander: “%s” (to %s, the one grudge_of named)" % [f.said, str(st2.get("to", ""))])
	await _quiet()
	s.map.victory = was_victory
	s.world = was
	s.pre_world = was.clone()


func _sealing(w: Types.World, round_n: int, story: Dictionary) -> void:
	## the war as round round_n's orders are sealed: rounds 0 to round_n - 1 told, the board as it opens
	s.world = w
	_hist(round_n - 1, story)


func _told(round_n: int, sheets: Array) -> void:
	## ...and round round_n fought with these sheets: it is the round being told
	s.history.append({"round": round_n, "score": {"red": 8, "blue": 7, "green": 6, "gold": 5}, "terr": {"red": 6, "blue": 6, "green": 6, "gold": 6}, "story": []})
	var log: Array = s.rounds_log.duplicate()
	log.append(sheets)
	s.rounds_log = log


func _quarrel() -> void:
	await _quiet()
	var was: Types.World = s.world
	var gp: Array = _border("blue", "green")
	## (Hask stands level with Varek: in a war whose rivals lean, Varek's plans would lean on him too)
	var level: Types.World = was.clone()
	var given := 0
	for t in MapLib.player_territory_ids(was, "gold"):
		if given < 3:
			level.set_hex(str(t), "green", 2)
			given += 1
	s.world = level
	_hist(5, {4: [{"kind": "took", "by": "green", "from": "blue", "land": gp[1]}, {"kind": "took", "by": "green", "from": "blue", "land": gp[1]}],
		3: [{"kind": "took", "by": "green", "from": "blue", "land": gp[1]}]})
	_marches("blue", gp[0], gp[1])
	## (his shorter set of words, so Hask's answer comes up while Varek's are still up: the giving way is tested)
	Lines._bag["varek|quarrel"] = [0]
	_reveal()
	var said: bool = await _said("blue", "varek", "quarrel")
	var v: Control = gs.roster.faces["blue"]
	var h: Control = gs.roster.faces["green"]
	p.ok(said and v.said_to == "Hask" and v._bubble_text.text.begins_with("To Hask: “") and not s.rivals_lean() and s.grudge_of("blue").is_empty(),
		"a quarrel: Varek, robbed of three lands by Hask, marches on him and tells him so (a war for points: the march is the deed): %s" % v._bubble_text.text)
	await p.frames(4)
	await _snap("05_quarrel")
	var answered: bool = await _said("green", "hask", "retort")
	var at_answer := "Varek's up %s (%.2f s left, listed %s), Hask's %s" % [str(Rect2(v._bubble.global_position, v._bubble.size)) if v._bubble.visible else "no",
		v._bubble_timer, str(LeaderFace._up.has(v)), str(Rect2(h._bubble.global_position, h._bubble.size))]
	p.ok(answered and h.said_to == "Varek", "...and Hask answers him: %s" % h._bubble_text.text)
	await p.frames(4)
	var vr := Rect2(v._bubble.global_position, v._bubble.size)
	var hr := Rect2(h._bubble.global_position, h._bubble.size)
	p.ok(not vr.intersects(hr) or v._bubble_timer <= 0.0, "...and the two never sit on each other: the first gives way (as Hask's came up: %s; now %.2f s left)" % [at_answer, v._bubble_timer])
	await _snap("06_quarrel_answer")
	s.world = was
	s.pre_world = was.clone()


func _revenge() -> void:
	await _quiet()
	var red_land: String = str(MapLib.player_territory_ids(s.world, "red")[0])
	s.capital_log = [{"round": 2, "pid": "blue", "by": "red", "land": red_land}]
	_hist(6)
	gs._on_beat({"capital_taken": "red", "capital_by": "blue", "focus": [red_land], "caption": "Your capital falls!"})
	var said: bool = await _said("blue", "varek", "revenge", 1200)
	p.ok(said and not _is("varek", "capital_took", gs.roster.faces["blue"].said),
		"a capital for a capital: Varek takes yours, who took his, and says that (not his usual crowing): “%s”" % gs.roster.faces["blue"].said)
	s.capital_log = []


func _region() -> void:
	await _quiet()
	## (his first set of words, the longest line the voices have: the advisor's must still not be dropped)
	Lines._bag["hask|region"] = [0]
	gs._on_beat({"region_won": "green", "region": "crownlands", "caption": "Commodore Hask holds all of Crownlands"})
	var said: bool = await _said("green", "hask", "region")
	var long: float = Audio.voice_left()
	var warned: bool = await _said("advisor", "advisor", "region_them", 600)
	p.ok(said and warned, "a rival's region: Hask has his word (“%s”, %.1f s of it), and the advisor says what it means after it, not dropped by the queue" % [gs.roster.faces["green"].said, long])
	## the report's beat for it, from the world before and after the round
	var pre: Types.World = s.world.clone()
	var post: Types.World = s.world.clone()
	var members: Array = Array(MapLib.region_members(s.map, "crownlands"))
	for t in members:
		post.set_hex(str(t), "green", 3)
	pre.set_hex(str(members[0]), "red", 2)
	var was: Types.World = s.world
	var was_pre: Types.World = s.pre_world
	s.world = post
	s.pre_world = pre
	gs.cinema.session = s
	gs.cinema._pre = pre
	var beats: Array = gs.cinema._region_beats(0)
	var told: Array = Recap.moments_said(s)
	s.world = was
	s.pre_world = was_pre
	var b: Dictionary = beats[0] if beats.size() == 1 else {}
	p.ok(str(b.get("caption", "")) == "Commodore Hask holds all of Crownlands" and (b.get("focus", []) as Array).size() == members.size() and str(b.get("sub", "")).begins_with("+4 recruits every round"),
		"the report has a beat of its own for a region won, its lands lit: %s / %s" % [str(b.get("caption", "")), str(b.get("sub", ""))])
	p.ok(told.size() >= 1 and str(told[0][1]).begins_with("Commodore Hask holds all of Crownlands"), "...and the round's report a line: %s" % (str(told[0][1]) if not told.is_empty() else "none"))


func _fallen() -> void:
	await _quiet()
	var gl: String = str(MapLib.player_territory_ids(s.world, "gold")[0])
	s.events = [{"kind": Types.EVENT_OCCUPIED, "terrId": gl, "playerId": "green", "previousOwner": "gold", "armies": 2}, {"kind": Types.EVENT_PLAYER_ELIMINATED, "playerId": "gold"}]
	gs._show_fallen("gold")
	await p.frames(30)
	await _snap("07_fallen")
	var said: bool = await _said("green", "hask", "rival_out", 900)
	p.ok(said, "a rival falls, and the one who finished him has a view: “%s”" % gs.roster.faces["green"].said)
	await _until(func(): return gs.bar.advisor.heard.has("enemy_out"), 480) ## (the advisor's own word on it comes 4 s after the card)
	s.events = []


func _comeback() -> void:
	await _quiet()
	var total: int = s.rounds_total()
	var half: int = Moments.halfway([], total)
	var n: int = half + 2
	var score := {}
	for r in n + 1:
		score[r] = {"red": 8 + r, "blue": 7 + r, "gold": 6 + r, "green": 5 + r}
	score[n] = {"red": 12, "blue": 10, "gold": 9, "green": 15}
	_hist(n, {}, score)
	s.events = []
	gs.talk.round_over()
	var said: bool = await _said("green", "hask", "comeback")
	var warned: bool = await _said("advisor", "advisor", "comeback_them", 600)
	p.ok(said and warned, "the comeback: Hask, last at the halfway mark (round %d), leads now and says so (“%s”), and the advisor sees it" % [half, gs.roster.faces["green"].said])
	gs.recap.show_round()
	await p.frames(4)
	var text: String = _texts(gs.recap)
	p.ok(text.contains("Last at the halfway mark, first now."), "...and the round's report tells it under the lead changing hands")
	await _snap("08_comeback_report")
	gs.recap.visible = false


func _last_stand() -> void:
	_hist(7, {}, {}, {5: {"red": 6, "blue": 6, "green": 6, "gold": 6}, 6: {"red": 5, "blue": 8, "green": 6, "gold": 6}, 7: {"red": 2, "blue": 10, "green": 7, "gold": 6}})
	gs.talk.round_over()
	var told: Array = Recap.moments_said(s)
	p.ok(int(gs.talk._stand.get("red", 0)) == 2 and told.any(func(l): return str(l[1]) == "Dad has only 2 lands left."),
		"down to the last two lands: the report says so (%s)" % str(told.map(func(l): return l[1])))
	Audio.skip_voice()
	var spoke: bool = gs.talk.planning()
	await _banner_wait(20)
	var banner: String = _texts(gs._banner_node) if gs._banner_node != null and is_instance_valid(gs._banner_node) else ""
	var said: bool = await _said("advisor", "advisor", "last_lands", 300)
	p.ok(spoke and banner.contains("LAST STAND") and said, "...and as the next round opens: the LAST STAND banner, the drum, the advisor's word (%s)" % gs.bar.advisor.said)
	await _snap("09_last_stand")
	p.ok(not gs.talk.planning(), "...once a war")


func _last_round() -> void:
	var total: int = s.rounds_total()
	_hist(total, {}, {total - 1: {"red": 10, "blue": 14, "green": 9, "gold": 3}})
	_marches("blue", _border("blue", "red")[0], _border("blue", "red")[1])
	p.ok(gs.talk.last_round() and gs.talk.reveal_key() == "final_reveal", "the war's last round is known as its orders open (round %d of %d)" % [total, total])
	Audio.skip_voice()
	_reveal()
	var said: bool = await _said("blue", "varek", "last_round")
	var adv: bool = await _said("advisor", "advisor", "final_reveal", 300)
	p.ok(said and adv, "the last round: the advisor's word for it (“%s”) and the leading rival's (“%s”)" % [gs.bar.advisor.said, gs.roster.faces["blue"].said])
	## the report's own reveal says so
	var pre: Types.World = s.world.clone()
	pre.round = total
	var pair: Array = _border("blue", "red")
	gs.cinema.session = s
	gs.cinema._pre = pre
	gs.cinema._packets = []
	gs.cinema._events = [{"kind": Types.EVENT_VACATED, "from": pair[0], "to": pair[1], "playerId": "blue", "strength": 2}]
	var was_opening: bool = bool(s.get_meta("opening_cinema", false)) ## (still set: round 1 hasn't resolved)
	s.set_meta("opening_cinema", false)
	var rev: Dictionary = {}
	for b in gs.cinema._build_beats():
		if bool(b.get("reveal", false)):
			rev = b
	s.set_meta("opening_cinema", was_opening)
	gs.cinema._events = []
	p.ok(str(rev.get("caption", "")).begins_with("The war's last orders") and str(rev.get("sub", "")).ends_with(" The last round. What stands when the smoke clears is the final score.") and str(rev.get("sub", "")).begins_with("Dad "), ## (v2.10: whose the attacks are, first: TurnBeats.whose)
		"...and the report's reveal says it: %s / %s" % [str(rev.get("caption", "")), str(rev.get("sub", ""))])
	await _snap("10_last_round")


func _claim() -> void:
	## rules 24: a claim to the war, the tensest round. Set by hand on the live war, as a Capital war and then
	## Secret orders: the report says it, the claimant has his word, the next round opens on it (the banner,
	## the drum, the advisor saying what must be done), a broken claim brings relief, and ours broken, the
	## word of the rival who broke it.
	await _quiet()
	var was: Types.World = s.world
	var was_victory: String = s.map.victory
	var was_capitals: bool = s.map.capitals
	var cw: Types.World = was.clone()
	var caps := {}
	for pid in ["red", "blue", "green", "gold"]:
		var ps: Types.PlayerState = cw.players[pid]
		if ps.capital == "":
			ps.capital = str(MapLib.player_territory_ids(cw, pid)[0])
		caps[pid] = ps.capital
	cw.set_hex(str(caps["green"]), "blue", 3)
	cw.set_hex(str(caps["gold"]), "blue", 3)
	s.world = cw
	s.map.capitals = true
	s.map.victory = "capitals"
	## Varek holds three of the four crowns as round 4 ends: his claim
	_hist(4)
	(cw.players["blue"] as Types.PlayerState).claim = 4
	s.events = [{"kind": Types.EVENT_CLAIMED, "how": "capitals", "playerId": "blue", "held": 3, "need": 3, "round": 4}]
	gs.talk.round_over()
	var said: bool = await _said("blue", "varek", "claim_crowns")
	var lines: Array = gs.recap.lines_of_round()
	p.ok(said and not lines.is_empty() and str(lines[0]["text"]) == "Grand Marshal Varek claims the war with 3 of the 4 crowns. Take one back next round, or it's over." and bool(lines[0]["big"]),
		"a claim: the report says it first, large (%s), and Varek has his word: “%s”" % [str(lines[0]["text"]) if not lines.is_empty() else "none", gs.roster.faces["blue"].said])
	gs.recap.show_round()
	await p.frames(6)
	await _snap("13_claim_report")
	gs.recap.visible = false
	## the next round opens on it
	await _quiet()
	var told: bool = gs.talk.claim_at_hand()
	await _banner_wait(20)
	var banner: String = _texts(gs._banner_node) if gs._banner_node != null and is_instance_valid(gs._banner_node) else ""
	var adv: bool = await _said("advisor", "advisor", "claim_crowns_them", 300)
	p.ok(told and banner.contains("BREAK THE CLAIM") and banner.contains("Varek holds 3 of the 4 crowns.\n") and banner.contains("Take one back this round, or the war is lost.") and adv,
		"...the next round opens on it: the banner says whose and what must be done, and the advisor: “%s”" % gs.bar.advisor.said)
	p.ok(_banner_inside(), "...the banner fits at 1440×900")
	await _snap("14_claim_banner")
	p.ok(not gs.talk.claim_at_hand(), "...once a claim")
	p.ok(gs.talk.told_claim("red", "blue", 4) and not gs.talk.told_claim("red", "blue", 6) and not gs.talk.told_broken("blue"),
		"...and the table says it has told Dad of Varek's claim, the one standing since round 4 (told_claim), and nothing broken (told_broken)")
	## broken by Dad: relief, and Varek's word
	await _quiet()
	(cw.players["blue"] as Types.PlayerState).claim = 0
	_hist(5, {5: [{"kind": "took", "by": "red", "from": "blue", "land": str(caps["green"])}, {"kind": "claim_broken", "from": "blue", "by": "red", "how": "capitals"}]})
	s.events = [{"kind": Types.EVENT_CLAIM_BROKEN, "how": "capitals", "playerId": "blue", "held": 2, "need": 3, "round": 5}]
	gs.talk.round_over()
	var relief: bool = await _said("advisor", "advisor", "claim_broken_them", 300)
	var lost: bool = await _said("blue", "varek", "claim_lost")
	var lines2: Array = gs.recap.lines_of_round()
	p.ok(relief and lost and str(lines2[0]["text"]) == "Dad broke Grand Marshal Varek's claim! The war goes on." and int(lines2[0]["rank"]) == Recap.TRIUMPH,
		"a claim broken: the advisor's relief (“%s”), Varek's word (“%s”), and the report's triumph: %s" % [gs.bar.advisor.said, gs.roster.faces["blue"].said, str(lines2[0]["text"])])
	p.ok(gs.talk.told_broken("blue") and not gs.talk.told_broken("green"), "...and the table says Varek's claim was told as broken this round (told_broken)")
	## Secret orders: the order revealed opens the round
	await _quiet()
	s.map.victory = "orders"
	var long_region := ""
	for r in s.map.region_bonus.keys():
		if str(s.map.region_names.get(r, r)).length() > str(s.map.region_names.get(long_region, long_region)).length():
			long_region = str(r)
	(cw.players["blue"] as Types.PlayerState).order = {"kind": "regions", "regions": [long_region], "any": 1}
	(cw.players["blue"] as Types.PlayerState).claim = 6
	var told2: bool = gs.talk.claim_at_hand()
	await _banner_wait(20)
	var banner2: String = _texts(gs._banner_node) if gs._banner_node != null and is_instance_valid(gs._banner_node) else ""
	var adv2: bool = await _said("advisor", "advisor", "claim_orders_them", 300)
	p.ok(told2 and banner2.contains("Varek's orders, revealed: Two Regions, to hold all of %s and one more region.\n" % str(s.map.region_names.get(long_region, long_region))) and banner2.contains("Break them this round, or the war is lost.") and adv2,
		"Secret orders: the round opens on Varek's order, revealed (%s), and the advisor: “%s”" % [banner2.replace("\n", " / "), gs.bar.advisor.said])
	p.ok(_banner_inside(), "...the longest of them fits at 1440×900")
	_long_banner = gs.talk.claim_banner("blue", "red")
	await _snap("15_order_revealed")
	## ours broken: the rival who broke it tells us, and the advisor
	await _quiet()
	(cw.players["blue"] as Types.PlayerState).claim = 0
	(cw.players["blue"] as Types.PlayerState).order = {}
	_hist(7, {7: [{"kind": "claim_broken", "from": "red", "by": "blue", "how": "orders"}]})
	s.events = [{"kind": Types.EVENT_CLAIM_BROKEN, "how": "orders", "playerId": "red", "order": {"kind": "lands", "n": 9}, "done": 8, "of": 9, "round": 7}]
	gs.talk.round_over()
	var crowed: bool = await _said("blue", "varek", "claim_breaker")
	var ours: bool = await _said("advisor", "advisor", "claim_broken_us", 600)
	p.ok(crowed and gs.roster.faces["blue"].said_to == "" and ours and str(gs.recap.lines_of_round()[0]["text"]) == "Grand Marshal Varek broke Dad's claim.",
		"ours broken: Varek tells us (“%s”), the advisor (“%s”), the report: %s" % [gs.roster.faces["blue"].said, gs.bar.advisor.said, str(gs.recap.lines_of_round()[0]["text"])])
	s.events = []
	s.map.victory = was_victory
	s.map.capitals = was_capitals
	s.world = was
	s.pre_world = was.clone()


func _banner_wait(n: int) -> void:
	## a phase banner stands 2.3 s of the game's time. 20 frames are a third of a second at 60 a second, and 2.6 s on a
	## box drawing 7 a second (the game's clock steps up to an eighth of a second a frame), where the banner was gone
	## before it was read. Under steady the frames are sixtieths of a second on any box, as on a fast one
	## (v2.8.7: the banner now holds 2 s of the wall clock, however slow the frames: the wait stops short of that)
	p.steady(true)
	var t0: int = Time.get_ticks_msec()
	for i in n + 1:
		if Time.get_ticks_msec() - t0 > 1200:
			break
		await p.frames(1)
	p.steady(false)


func _banner_inside() -> bool:
	var pc: Control = gs._banner_node.get_child(0) if gs._banner_node != null and is_instance_valid(gs._banner_node) and gs._banner_node.get_child_count() > 0 else null
	if pc == null:
		return false
	return _inside(pc.get_global_rect())


func _never_twice() -> void:
	var over: Array = []
	for k in gs.talk.banter.said.keys():
		var who: String = str(k).split("|")[0]
		var key: String = str(k).split("|")[1]
		if int(gs.talk.banter.said[k]) > Lines.takes(who, key).size():
			over.append(k)
	var grudges := {}
	for st in gs.talk.staged:
		if str(st["key"]).begins_with("grudge_") or str(st["key"]) == "quarrel":
			grudges[int(st["round"])] = int(grudges.get(int(st["round"]), 0)) + 1
	var twice: Array = grudges.keys().filter(func(r): return int(grudges[r]) > 1)
	var keys: Array = gs.talk.staged.map(func(st): return str(st["key"]))
	p.ok(over.is_empty() and twice.is_empty(), "nobody said the same words twice, and no round had two grudges (%s%s%s)" % [str(keys),
		"; said too often: %s" % str(over) if not over.is_empty() else "", "; two in round %s" % str(twice) if not twice.is_empty() else ""])


# ------------------------------------------------------------------ the round's report

func _report() -> void:
	## the review of Dad's first hour: his own fights with how many against how many, his lines first,
	## his walk-in and his region given their due, and the round's best quip quoted
	await _quiet()
	var mine: Array = Array(MapLib.player_territory_ids(s.world, "red"))
	var vr: Array = _border("blue", "red")
	var hg: Array = _border("green", "gold")
	var region: String = "westreach"
	var members: Array = Array(MapLib.region_members(s.map, region))
	var pre: Types.World = s.world.clone()
	var post: Types.World = s.world.clone()
	for t in members:
		post.set_hex(str(t), "red", 3)
	pre.set_hex(str(members[0]), "blue", 2) ## Varek's, and he marched out of it: Dad walked in
	var lost: String = str(mine[-1]) if not members.has(mine[-1]) else str(mine[0])
	post.set_hex(lost, "blue", 5)
	s.events = [
		{"kind": Types.EVENT_VACATED, "from": str(members[0]), "to": vr[1], "playerId": "blue", "strength": 2},
		{"kind": Types.EVENT_CLASH, "playerA": "blue", "playerB": "red", "sizeA": 8, "sizeB": 9, "winnerId": "blue", "winnerRemaining": 3, "hexA": vr[0], "hexB": vr[1]},
		{"kind": Types.EVENT_INVASION, "attackerId": "green", "defenderId": "gold", "attackerSize": 3, "defenderSize": 2, "attackerWon": false, "winnerRemaining": 1, "to": hg[1], "from": hg[0]},
		{"kind": Types.EVENT_INVASION, "attackerId": "blue", "defenderId": "red", "attackerSize": 8, "defenderSize": 3, "attackerWon": true, "winnerRemaining": 5, "to": lost, "from": vr[0]},
		{"kind": Types.EVENT_OCCUPIED, "terrId": lost, "playerId": "blue", "previousOwner": "red", "armies": 5},
		{"kind": Types.EVENT_OCCUPIED, "terrId": str(members[0]), "playerId": "red", "armies": 1}]
	_hist(3)
	var was: Types.World = s.world
	s.world = post
	s.pre_world = pre
	gs.recap._since = Time.get_ticks_msec()
	await p.frames(2)
	gs.roster.faces["blue"].react("win", "capital_took", 3.0)
	await _until(func(): return _is("varek", "capital_took", gs.roster.faces["blue"].said), 300)
	var lines: Array = gs.recap.lines_of_round()
	gs.recap.show_round()
	await p.frames(6)
	var texts: Array = lines.map(func(l): return str(l["text"]))
	var first_others: int = lines.map(func(l): return int(l["rank"])).find(Recap.OTHERS)
	var his_after: bool = false
	for i in lines.size():
		if first_others >= 0 and i > first_others and str(lines[i]["text"]).contains("Dad"):
			his_after = true
	p.ok(str(texts[0]).begins_with("Walk-in! Dad marched into") and bool(lines[0]["big"]) and str(texts[1]).begins_with("Dad holds all of Westreach!") and bool(lines[1]["big"]),
		"the report opens on his triumphs, larger and in gold: %s / %s" % [texts[0], texts[1]])
	p.ok(texts.any(func(t): return str(t).ends_with(", 8 against 9.") and str(t).contains("beat Dad's column")) and texts.any(func(t): return str(t).contains("from Dad, 8 against 3")),
		"his fights say how many against how many: %s" % str(texts.filter(func(t): return str(t).contains(" against "))))
	p.ok(not his_after and first_others > 0, "his lines come before the others' (the others' first at line %d of %d)" % [first_others + 1, lines.size()])
	var shown: String = _texts(gs.recap)
	p.ok(shown.contains("“%s”  — Grand Marshal Varek" % gs.roster.faces["blue"].said), "the round's best quip is quoted under it: %s" % gs.roster.faces["blue"].said)
	await _snap("08a_report")
	s.world = was
	s.pre_world = was.clone()
	s.events = []
	gs.recap.visible = false
	await _red_report()


func _red_report() -> void:
	## v2.7 (the pre-walk's 08_recap): Dad sits in the red seat, as he does by default. On the screen his gains
	## read as gains (not his seat's pink, the loss colour), a melee he lost says how many against how many,
	## a walk-in between rivals is nobody's loss at the table, and a rival's lead comes after Dad's own fights.
	await _quiet()
	var vr: Array = _border("red", "blue") ## Dad storms Varek's land
	var gr: Array = _border("green", "red") ## Hask and Varek storm Dad's
	var hg: Array = _border("green", "gold") ## Hask walks into Imre's while he is away
	s.events = [
		{"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "blue", "attackerSize": 3, "defenderSize": 3, "attackerWon": true, "winnerRemaining": 1, "to": vr[1], "from": vr[0]},
		{"kind": Types.EVENT_OCCUPIED, "terrId": vr[1], "playerId": "red", "previousOwner": "blue", "armies": 1},
		{"kind": Types.EVENT_MELEE, "to": gr[1], "defenderId": "red", "defenderSize": 3, "defenderLeft": 0, "fronts": [{"attackerId": "green", "size": 4, "left": 2}, {"attackerId": "blue", "size": 2, "left": 1}]},
		{"kind": Types.EVENT_SPOILS, "to": gr[1], "playerA": "green", "playerB": "blue", "sizeA": 2, "sizeB": 1, "winnerId": "green", "winnerRemaining": 2},
		{"kind": Types.EVENT_OCCUPIED, "terrId": gr[1], "playerId": "green", "previousOwner": "red", "armies": 2},
		{"kind": Types.EVENT_VACATED, "from": hg[1], "to": hg[0], "playerId": "gold", "strength": 2},
		{"kind": Types.EVENT_OCCUPIED, "terrId": hg[1], "playerId": "green", "previousOwner": "gold", "armies": 2}]
	_hist(3, {}, {2: {"red": 9, "blue": 7, "green": 6, "gold": 5}, 3: {"red": 9, "blue": 10, "green": 6, "gold": 5}})
	gs.recap._since = Time.get_ticks_msec()
	gs.recap.show_round()
	await p.frames(6)
	var shown: Array = [] ## [text, colour] of each line on the screen, in order
	_shown_lines(gs.recap, shown)
	var texts: Array = shown.map(func(x): return str(x[0]))
	var bad: Color = Style.CRIMSON.lightened(0.35)
	var won: String = "Dad took %s from Grand Marshal Varek, 3 against 3, marching from %s." % [s.hex_name(vr[1]), s.hex_name(vr[0])] ## (v2.9: the report names the land the column marched from: recap.gd came_from)
	var lost: String = "Commodore Hask took %s from Dad, 4 against 3, with Grand Marshal Varek's 2 storming it too." % s.hex_name(gr[1])
	var walk: String = "Walk-in: Commodore Hask took %s while Admiral Imre was away." % s.hex_name(hg[1])
	var lead: String = "Grand Marshal Varek takes the lead from Dad."
	var wi: int = texts.find(won)
	p.ok(wi >= 0 and (shown[wi][1] as Color).is_equal_approx(Style.GOOD) and not (shown[wi][1] as Color).is_equal_approx(bad),
		"a red seat's gain is not the loss colour: “%s” in %s (the loss colour %s, his seat's %s)" % [won, (shown[wi][1] as Color).to_html(false) if wi >= 0 else "none", bad.to_html(false), Style.seat_color("red").to_html(false)])
	var li: int = texts.find(lost)
	p.ok(li >= 0 and (shown[li][1] as Color).is_equal_approx(bad), "a lost melee's line carries its numbers, in the loss colour: %s" % (texts[li] if li >= 0 else str(texts)))
	var ki: int = texts.find(walk)
	p.ok(ki >= 0 and (shown[ki][1] as Color).is_equal_approx(Style.PARCH), "a walk-in between rivals is nobody's loss at the table: parchment, not the loss colour (%s)" % walk)
	var di: int = texts.find(lead)
	p.ok(di > wi and di > li and wi >= 0 and li >= 0 and (ki < 0 or di < ki), "a rival's lead comes after Dad's own fights (line %d, his at %d and %d) and before the others' (%d)" % [di + 1, wi + 1, li + 1, ki + 1])
	await p.secs(0.5) ## (the report fades in over a quarter of a second: the shot shows it settled)
	await _snap("08b_red_report")
	s.events = []
	gs.recap.visible = false


func _shown_lines(n: Node, out: Array) -> void:
	## every Label under n, as [text, its font colour]
	if n is Label:
		out.append([(n as Label).text, (n as Label).get_theme_color("font_color")])
	for k in n.get_children():
		_shown_lines(k, out)


# ------------------------------------------------------------------ the war is over

func _war_over() -> void:
	## the ending's headline sits under the roster: once the war is over, no bubble is drawn there
	await _quiet()
	gs.talk.war_over()
	var v: Control = gs.roster.faces["blue"]
	v.react("win", "win", 3.0)
	await p.frames(4)
	p.ok(not v._bubble.visible and not gs.bar.advisor._bubble.visible, "once the war is over, no commander's words are drawn over the ending")


# ------------------------------------------------------------------ Large text

func _large() -> void:
	await _on(SCREENS[1])
	var vp: Vector2 = p.get_viewport().get_visible_rect().size
	p.ok(absf(vp.x - 1252.0) < 2.0 and absf(vp.y - 783.0) < 2.0, "Large text: the screen is 1252×783 design pixels (%s)" % str(vp))
	gs.intro.show_seat(s, "blue")
	await p.frames(20)
	gs._place_seat_card()
	await p.frames(4)
	p.ok(_inside(gs.intro.get_global_rect()) and gs.intro._record.visible, "Large text: the greeting's card, record and all, fits (%s)" % str(gs.intro.get_global_rect()))
	await _snap("11_greeting")
	gs.intro.leave()
	Audio.skip_voice()
	var v: Control = gs.roster.faces["blue"]
	v.say_text(Lines.text("varek", "quarrel"), 4.0, "Hask")
	await p.frames(4)
	p.ok(_inside(Rect2(v._bubble.global_position, v._bubble.size)), "Large text: a quarrel's words fit under his face (%s)" % str(Rect2(v._bubble.global_position, v._bubble.size)))
	gs.bar.advisor.say_text(Lines.text("advisor", "last_lands"), 4.0, "", true)
	await p.frames(4)
	var a: Control = gs.bar.advisor
	p.ok(_inside(Rect2(a._bubble.global_position, a._bubble.size)), "Large text: the advisor's words over his head fit (%s)" % str(Rect2(a._bubble.global_position, a._bubble.size)))
	gs.phase_banner("LAST STAND", "Round 7 · 2 lands left · place 4 fresh recruits", true)
	await _banner_wait(30)
	var pc: Control = gs._banner_node.get_child(0) if gs._banner_node != null and gs._banner_node.get_child_count() > 0 else null
	p.ok(pc != null and _inside(pc.get_global_rect()), "Large text: the LAST STAND banner fits (%s)" % (str(pc.get_global_rect()) if pc else "none"))
	await _snap("12_words")
	gs.phase_banner(str(_long_banner[0]) if not _long_banner.is_empty() else "", str(_long_banner[1]) if not _long_banner.is_empty() else "", true)
	await _banner_wait(30)
	var cb: Control = gs._banner_node.get_child(0) if gs._banner_node != null and gs._banner_node.get_child_count() > 0 else null
	p.ok(not _long_banner.is_empty() and _banner_inside(), "Large text: the longest claim banner (an order revealed) fits (%s)" % (str(cb.get_global_rect()) if cb else "none"))
	var sentences: Array = Array(str(_long_banner[1]).split("\n")) if not _long_banner.is_empty() else []
	p.ok(sentences.size() == 2 and sentences.all(func(x): return str(x).ends_with(".")), "Large text: the claim banner's two sentences each end in a full stop, so wrapped they don't read as one run (%s)" % " / ".join(sentences))
	await _snap("16_claim_banner")
	await _on(SCREENS[0])


# ------------------------------------------------------------------ helpers

func _quiet() -> void:
	## each moment opens on a clear floor: the last one's lines, still queued, would keep its own waiting
	## past the 5 s the queue allows (and drop it, as the game would)
	Audio.skip_voice()
	await p.frames(3)


func _silent_line(only := "") -> Array:
	## [who, key]: the first line on lines.json's waiting list that has no voice at all (a commander's, or `only`'s)
	Lines.unvoiced("", "") ## (loads the table)
	for who in Lines._unvoiced:
		if (only != "" and who != only) or (only == "" and who == "advisor"):
			continue
		for key in Lines._unvoiced[who]:
			if Lines.voice_path(who, key) == "":
				return [who, key]
	return []


func _is(who: String, key: String, said: String) -> bool:
	return said != "" and Lines.takes(who, key).map(func(t): return Lines.subtitle(str(t))).has(said)


func _inside(r: Rect2) -> bool:
	var vp: Rect2 = p.get_viewport().get_visible_rect()
	return r.size.x > 0.0 and vp.grow(1.0).encloses(r)


func _texts(c: Node) -> String:
	if c == null:
		return ""
	var out := ""
	if c is Label:
		out += (c as Label).text + "\n"
	for k in c.get_children():
		out += _texts(k)
	return out


func _until(cond: Callable, frames: int) -> bool:
	for i in frames:
		if cond.call():
			return true
		await p.frames(1)
	return cond.call()


func _on(sc: Array) -> void:
	var win: Window = p.get_window()
	_tag = str(sc[2])
	win.mode = Window.MODE_WINDOWED
	win.size = sc[0]
	Settings.data["ui_scale"] = sc[1]
	Settings.apply()
	await p.frames(12)


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var dir: String = OS.get_environment("SHOT_DIR")
	if dir == "":
		return
	p.get_viewport().get_texture().get_image().save_png("%s/%s_%s.png" % [dir, name, _tag])
