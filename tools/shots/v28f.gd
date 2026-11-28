## v2.8 (the first lane): the feel of a battle, picture and sound (game/ui/battle_feel.gd, game/ui/feel_rules.gd).
## A live assault on the Knife (15 from Ridge at the Gate's 5, and whatever Varek puts in), rolled by itself, then the same battle played again
## off its own log with the feel off and on, to time it (the average battle must not get longer: stated as a fact),
## as a capital's last stand (the full treatment and its sting), under Still paintings (nothing shakes or flashes),
## and skipped mid-fight (Escape is instant and leaves the field at rest).
## Every fact is what the player must see or hear: the throw that can end it is anticipated, the killing blow hits
## hardest, the field shakes no more than Living paintings allows, a number pops when a man falls, a line nearly spent
## wavers, the volley is layered by the men in it, and the end is heard from his side.
extends RefCounted

const Types := preload("res://engine/types.gd")
const Rules := preload("res://game/ui/feel_rules.gd")

var p
var s: Node
var gs: Control
var th: Control


func run(probe) -> void:
	p = probe
	p.get_window().size = Vector2i(1440, 900)
	Settings.data["battles"] = "mine"
	Settings.data["roll_yourself"] = false ## auto-roll: the battle runs itself, every run alike
	Settings.data["voices"] = 0.0 ## no line holds the field, so a battle's length is the battle's own
	var main: Control = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	main.start_game({"map": "res://maps/knife7.json", "seed": 31, "length": "standard", "timer": 0, "battle": "volleys", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"}]})
	await p.frames(5)
	s = main.session
	gs = main.current
	th = gs.theater
	gs.intro._done()
	s.auto_deploy()
	s.lock()
	await p.frames(5)
	gs.cinema.skip()
	await p.frames(10)
	if gs.recap.visible:
		gs.recap.continue_pressed.emit() ## round 1's report read: on to round 2's orders
		await p.frames(10)
	## stage it: Ridge with 12, the Gate held by 5; everything else thin, so this is the round's one battle of size
	var w: Types.World = s.world
	for t in ["ridge", "beacon", "mill"]:
		w.set_hex(t, "red", 2)
	w.set_hex("ridge", "red", 16)
	for t in ["gate", "harbor", "docks", "quarry"]:
		w.set_hex(t, "blue", 1)
	w.set_hex("gate", "blue", 5)
	s.drafts.clear()
	s.changed.emit()
	var err: String = s.set_attack("ridge", "gate", 15)
	p.ok(err == "", "order: 15 from Ridge at the Gate's 5 (%s)" % err)
	s.auto_deploy()
	Audio.tracing = true
	Audio.trace = []
	gs.try_seal()
	var guard := 0
	while not th.visible and guard < 900:
		guard += 1
		if gs.cinema.visible and not gs.cinema._waiting:
			gs.cinema.advance()
		await p.frames(1)
	p.ok(th.visible, "the battlefield opens for the assault")
	var view0 = th.view
	var live: Dictionary = await _watch(true)
	var beats: Array = th._beats.duplicate(true) ## (at its end: a battle paused for a call is extended as it resolves on)
	_live_facts(live)
	## the round resolves on; the map comes back
	guard = 0
	while (th.visible or gs.cinema.visible) and guard < 1800:
		guard += 1
		if th.visible and th._state == "done":
			th.press()
		elif th.visible and th._state == "call" and (bool(th._fortune_ask) or th.manual):
			th._answer("p")
		elif gs.cinema.visible and not gs.cinema._waiting:
			gs.cinema.advance()
		await p.frames(1)
	await p.frames(20)
	## the battle's length, before and after: the same battle off its log, the feel off then on, three times each
	var off: Array = []
	var on: Array = []
	for k in 6:
		var with_feel: bool = k % 2 == 1
		th.feel.enabled = with_feel
		seed(2828)
		th.view = view0
		var r: Dictionary = await _replay(beats, false)
		(on if with_feel else off).append(float(r["secs"]))
	var m_off: float = _mean(off)
	var m_on: float = _mean(on)
	p.log("battle length off %s on %s" % [str(off), str(on)])
	p.ok(m_on <= m_off + 0.3 and m_on <= m_off * 1.04, "the battle is no longer with the feel on: %.2f s against %.2f s without it (three runs each, the same log)" % [m_on, m_off])
	th.feel.enabled = true
	## a capital's last stand: the Gate made Varek's capital, the same battle played again
	var was_cap: bool = s.map.capitals
	var was_seat: String = str(view0.players["blue"].capital) if view0 != null and view0.players.has("blue") else ""
	if view0 != null and view0.players.has("blue"):
		s.map.capitals = true
		view0.players["blue"].capital = "gate"
		th.view = view0
		Audio.trace = []
		var cap: Dictionary = await _replay(beats, true)
		s.map.capitals = was_cap
		view0.players["blue"].capital = was_seat
		var top := 0.0
		for e in cap["said"]:
			if str(e["beat"]) == "anticipate":
				top = maxf(top, float(e["stakes"]))
		var took: bool = bool(beats[0].get("a_won", false))
		p.ok(top == 1.0, "a capital's last stand: its deciding throw gets the full treatment (stakes %.2f)" % top)
		var stung: bool = cap["said"].any(func(e): return str(e["beat"]) == "sting")
		p.ok(stung == took and (not took or _traced("capital_sting") or _traced("cannon_big")),
			"the capital taken has its sting, heard (%s)" % ("taken, " + ("capital_sting" if _traced("capital_sting") else "cannon and drum") if took else "it held: no sting"))
		p.ok(float(cap["max_off"]) <= Rules.SHAKE_PX * 0.6 + 0.5 and float(cap["max_off"]) > float(live["max_off"]),
			"the capital's battle shakes harder than the plain one, and still within Living paintings' 60%% (%.1f px against %.1f)" % [float(cap["max_off"]), float(live["max_off"])])
	## Still paintings: nothing shakes, flashes or dims
	Settings.data["motion"] = "off"
	var still: Dictionary = await _replay(beats, false)
	Settings.data["motion"] = "paintings"
	var quiet := true
	for e in still["said"]:
		if str(e["beat"]) == "impact" and (float(e["shake"]) > 0.0 or float(e["flash"]) > 0.0):
			quiet = false
	p.ok(quiet and float(still["max_off"]) == 0.0 and float(still["max_flash"]) == 0.0 and float(still["max_dim"]) == 0.0,
		"under Still paintings nothing shakes, flashes or dims (moved %.1f px, flash %.2f, dim %.2f)" % [float(still["max_off"]), float(still["max_flash"]), float(still["max_dim"])])
	## skipped mid-fight: Escape is instant, and the field is left at rest
	th.view = view0
	th.play(s, beats, true)
	var base: Vector2 = th._flat_field.position
	guard = 0
	while th.feel.said.filter(func(e): return str(e["beat"]) == "impact").is_empty() and guard < 900:
		guard += 1
		await p.frames(1)
	var ev := InputEventKey.new()
	ev.keycode = KEY_ESCAPE
	ev.pressed = true
	th._unhandled_input(ev) ## (the key as the battlefield takes it; the war table's own Escape is another matter)
	var f := 0
	while th.visible and f < 60:
		f += 1
		await p.frames(1)
	p.ok(not th.visible and f <= 20, "Escape mid-fight closes the battle at once (%d frames, the fade)" % f)
	p.ok(th._flat_field.position == base and th.feel._flash.color.a == 0.0 and th.feel._dim.color.a == 0.0,
		"and leaves the field at rest: not shaken, no flash, no dimming")
	## the sky: a battle under the round's weather looks it. The weather is the rules lane's (rules 25, on v28), so
	## here the sky is set by hand; the theater asks engine/weather.gd only of a map that plays with it
	await p.frames(10)
	p.ok(th._weather_at("gate") == "", "a war without weather asks no sky of its battles")
	th.view = view0
	th.play(s, beats, true)
	guard = 0
	while th._state != "ready" and guard < 300:
		guard += 1
		await p.frames(1)
	for kind in ["storm", "snow"]:
		th.feel.sky(kind)
		await p.frames(40)
		await _snap("04_sky_" + kind)
		p.ok(th.feel.drops() > 0 and th.feel._sky_tint.color.a > 0.0,
			"a battle under %s looks it: %d %s falling, the sky's colour over the field" % [kind, th.feel.drops(), "flakes" if kind == "snow" else "drops"])
	th.feel.power = 0.0 ## (Still paintings, as begin() reads it)
	th.feel.sky("snow")
	p.ok(th.feel.drops() == 0 and th.feel._sky_tint.color.a > 0.0, "under Still paintings the sky keeps its colour and nothing falls")
	th.feel.power = Rules.strength("paintings")
	th._skip()
	guard = 0
	while th.visible and guard < 120:
		guard += 1
		await p.frames(1)
	p.ok(th.feel.sky_kind == "" and th.feel.drops() == 0, "the sky clears with the battle")
	Audio.tracing = false


func _watch(shots: bool) -> Dictionary:
	## the battle as it runs: what the feel did, how far the field moved, the flash and the dimming, the counts' pops
	var out := {"said": [], "max_off": 0.0, "max_flash": 0.0, "max_dim": 0.0, "pops": 0, "impacts": 0, "secs": 0.0}
	var base: Vector2 = th._flat_field.position
	var seen := 0
	var shot_hit := false
	var shot_waver := false
	var guard := 0
	while th.visible and guard < 4000:
		guard += 1
		await p.frames(1)
		if th._state == "call" and (bool(th._fortune_ask) or (th.manual and not bool(th._quiet))):
			th._answer("p") ## a call that waits for the commander (Fortune's offer waits even on auto-roll): press on
		out["secs"] = float(out["secs"]) + p.get_process_delta_time()
		out["max_off"] = maxf(float(out["max_off"]), (th._flat_field.position - base).length())
		out["max_flash"] = maxf(float(out["max_flash"]), th.feel._flash.color.a)
		out["max_dim"] = maxf(float(out["max_dim"]), th.feel._dim.color.a)
		var said: Array = th.feel.said
		if said.size() > seen:
			for i in range(seen, said.size()):
				if str(said[i]["beat"]) == "impact":
					out["impacts"] = int(out["impacts"]) + 1
					if th._count_a.scale.x > 1.01 or th._count_b.scale.x > 1.01:
						out["pops"] = int(out["pops"]) + 1
					if shots and not shot_hit and float(said[i]["stakes"]) >= 0.3:
						shot_hit = true
						await _snap("01_impact")
				elif shots and not shot_waver and str(said[i]["beat"]) == "waver":
					shot_waver = true
					await p.frames(6)
					await _snap("02_waver")
			seen = said.size()
			out["said"] = said.duplicate(true)
		if th._state == "done" and th._bi >= th._beats.size() - 1:
			out["said"] = th.feel.said.duplicate(true)
			if shots:
				await p.frames(20)
				await _snap("03_aftermath")
			break
	out["said"] = th.feel.said.duplicate(true)
	if guard >= 4000:
		p.log("the battle didn't finish in 4000 frames (state %s, beat %d of %d)" % [th._state, th._bi, th._beats.size()])
	return out


func _replay(beats: Array, shots: bool) -> Dictionary:
	## the same battle off its log (no session pause: its calls are on the log), timed from the field opening to its close
	th.play(s, beats, true)
	var r: Dictionary = await _watch(shots)
	var guard := 0
	while th.visible and guard < 600:
		guard += 1
		await p.frames(1)
		r["secs"] = float(r["secs"]) + p.get_process_delta_time()
	await p.frames(5)
	return r


func _live_facts(live: Dictionary) -> void:
	var said: Array = live["said"]
	var impacts: Array = said.filter(func(e): return str(e["beat"]) == "impact")
	p.ok(not impacts.is_empty(), "every man who fell landed on the field (%d hits)" % impacts.size())
	var last_i := -1
	var antic_i := -1
	for i in said.size():
		if str(said[i]["beat"]) == "impact":
			last_i = i
		if str(said[i]["beat"]) == "anticipate":
			antic_i = i
	p.ok(antic_i >= 0 and antic_i < last_i, "the throw that could end it held its breath before it landed (a drum under the dice: %s)" % ("roll_deciding" if _traced("roll_deciding") else ("drumroll" if _traced("drumroll") else "none")))
	var top := 0.0
	for e in impacts:
		top = maxf(top, float(e["stakes"]))
	var final_hit: Dictionary = {}
	for e in impacts:
		if bool(e.get("last", false)):
			final_hit = e ## the blow that left a side with nobody
	p.ok(not final_hit.is_empty() and bool(final_hit.get("last", false)) and float(final_hit["stakes"]) >= top,
		"the killing blow hit hardest (%.2f, the battle's top %.2f; the stakes only climb as a battle goes)" % [float(final_hit.get("stakes", 0.0)), top])
	var felt: bool = impacts.any(func(e): return float(e["shake"]) > 0.0)
	p.ok(felt and float(live["max_off"]) > 0.0 and float(live["max_off"]) <= Rules.SHAKE_PX * 0.6 + 0.5,
		"the field shook, and no more than Living paintings allows (%.1f px of %.1f)" % [float(live["max_off"]), Rules.SHAKE_PX * 0.6])
	p.ok(float(live["max_flash"]) > 0.0, "a hit flashes (peak %.2f)" % float(live["max_flash"]))
	p.ok(int(live["pops"]) >= 1, "a count pops when its man falls (%d of %d hits)" % [int(live["pops"]), impacts.size()])
	var vol: Array = said.filter(func(e): return str(e["beat"]) == "volley")
	p.ok(not vol.is_empty() and int(vol[0]["layers"]) == Rules.layers(int(vol[0]["men"])).size() and (int(vol[0]["men"]) <= 8 or _traced("far_volley")),
		"the volley is layered by the men in it (%d men: %d layers%s)" % [int(vol[0]["men"]) if not vol.is_empty() else 0, int(vol[0]["layers"]) if not vol.is_empty() else 0, ", far_volley heard" if _traced("far_volley") else ""])
	var won: bool = bool(th._beats[0].get("a_won", false))
	var after: Array = said.filter(func(e): return str(e["beat"]) == "aftermath")
	var heard: String = str(after[0]["heard"]) if not after.is_empty() else "?"
	p.ok(heard == ("cheer" if won else "groan"), "the end is heard from his side: Dad %s, his men %s" % ["took the Gate" if won else "was thrown back", heard])
	var spent_end: bool = Rules.spent(int(th._b_left), int(th._start_b)) or Rules.spent(int(th._a_left), int(th._start_a))
	var wavered: bool = said.any(func(e): return str(e["beat"]) == "waver")
	p.ok(wavered or not spent_end, "a line nearly spent wavered before the end (%s)" % ("it did" if wavered else "none came near"))


func _traced(name: String) -> bool:
	for t in Audio.trace:
		if str(t.get("name", "")) == name and bool(t.get("ok", false)):
			return true
	return false


func _mean(xs: Array) -> float:
	var t := 0.0
	for x in xs:
		t += float(x)
	return t / maxf(1.0, float(xs.size()))


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = p.get_viewport().get_texture().get_image()
	var dir: String = OS.get_environment("SHOT_DIR")
	if dir != "":
		img.save_png(dir + "/" + name + ".png")
	p.log("shot " + name)
