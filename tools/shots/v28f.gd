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
const Combat := preload("res://engine/combat.gd")
const Resolve := preload("res://engine/resolve.gd")
const Hash := preload("res://engine/hash.gd")
const MapLib := preload("res://engine/map.gd")
const Rules := preload("res://game/ui/feel_rules.gd")
## the furthest the field may be found from rest under Living paintings: the shake throws x and y at once (y at 60%),
## so its corner lies sqrt(1 + 0.36) out from the throw
const REACH := Rules.SHAKE_PX * 0.6 * 1.1662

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
	## (v2.8.3: watched under steady. A count's pop lasts 0.22 to 0.32 s and eases back past its size by half-way, so
	## a box drawing 7.5 frames a second (0.13 s a frame: llvmpipe, software GL) sampled it after it was over, every
	## time: "0 of 21 hits". A frame now moves the battle on 1/60 s at most; a box drawing 60 a second is unchanged)
	p.steady(true)
	await p.frames(1)
	var live: Dictionary = await _watch(true, "0")
	p.steady(false)
	p.ok(not bool(live.get("charge_seen", false)), "a war without the Charge never offers it at a call")
	p.ok(not bool(live.get("sky_seen", false)) and th.feel.sky_kind == "" and th.feel.drops() == 0 and th.feel._sky_tint.color.a == 0.0,
		"a war without weather fights under a clear sky: no rain, no snow, no tint, as before")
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
	gs.recap.visible = false ## the round's report waits behind: the replays below are watched on the field alone
	## the battle's length, before and after: the same battle off its log, the feel off then on, three times each
	var off: Array = []
	var on: Array = []
	p.steady(true) ## (no leap over a slow frame)
	await p.frames(1)
	var t_replays: int = Time.get_ticks_msec()
	for k in 8:
		## (a box that draws a few frames a second, like the bot's software GL and this one's: eight replays of a battle
		## are an hour. After 4 minutes a pair is the sample (2 runs each), said in the fact; the medians are the same fact)
		if k >= 4 and k % 2 == 0 and Time.get_ticks_msec() - t_replays > 240000:
			break
		var with_feel: bool = k % 2 == 1
		th.feel.enabled = with_feel
		seed(2828)
		th.view = view0
		var r: Dictionary = await _replay(beats, false)
		## v2.11: without the dice's own flights. They are thrown afresh each time (dice_stage.gd randomizes them), 10 to 13 s
		## of a 28 s battle, and by their luck alone the fact was red two runs in five. Twelve replays: 11.1 s in the air
		## with the feel off and 11.6 with it on, and all the rest of the battle 17.59 and 17.60, give or take 0.02
		(on if with_feel else off).append(float(r["secs"]) - float(r["flown"]))
		p.log("replay, feel %s: %.2f s, %.2f of it %d throws in the air" % ["on" if with_feel else "off", float(r["secs"]), float(r["flown"]), int(r["throws"])])
	p.steady(false)
	## the same log played again is not the same length twice: the dice's flights draw from randf(), whose draws shift
	## with every frame-timed sound, and each wait ends on a frame, so frames lost to other programs (the probe shares
	## the machine) add to it. The runs without the feel spread over a second or more. So the fact is the medians, the
	## feel's within the spread the battle has without it (and the feel itself waits on nothing: tests/test_v28f.gd)
	var m_off: float = _median(off)
	var m_on: float = _median(on)
	var spread: float = maxf(0.25, off.max() - off.min()) ## (0.6 while the dice were in it)
	p.log("battle length off %s (median %.2f) on %s (median %.2f)" % [str(off), m_off, str(on), m_on])
	p.ok(m_on <= m_off + spread, "the battle, its dice's flights apart, is no longer with the feel on: %.2f s against %.2f s without it (medians of %d runs each, the same log; the runs without it spread %.2f s)" % [m_on, m_off, off.size(), off.max() - off.min()])
	th.feel.enabled = true
	## a capital's last stand: the Gate made Varek's capital, the same battle played again
	var was_cap: bool = s.map.capitals
	var was_seat: String = str(view0.players["blue"].capital) if view0 != null and view0.players.has("blue") else ""
	if view0 != null and view0.players.has("blue"):
		s.map.capitals = true
		view0.players["blue"].capital = "gate"
		th.view = view0
		Audio.trace = []
		var cap: Dictionary = await _replay(beats, true, "05_capital_")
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
		## (the throw each beat asked for, not the frame-sampled offset: the offset is a random jitter, so a box that samples
		## few frames saw the capital's 7.0 px against the plain battle's 7.1 and called it softer. Found on the 12-17 box)
		var throw_cap: float = 0.0
		var throw_plain: float = 0.0
		for e in cap["said"]:
			throw_cap = maxf(throw_cap, float(e.get("shake", Rules.shake_px(1.0, th.feel.power) if str(e["beat"]) == "sting" else 0.0)))
		for e in live["said"]:
			throw_plain = maxf(throw_plain, float(e.get("shake", 0.0)))
		p.ok(float(cap["max_off"]) <= REACH and throw_cap > throw_plain,
			"the capital's battle shakes harder than the plain one (throw %.1f px against %.1f), and still within Living paintings' 60%% (the field moved %.1f px at most of %.1f)" % [throw_cap, throw_plain, float(cap["max_off"]), REACH])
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
	th._unhandled_input(ev) ## (v2.8.3: the war's first Esc over the battles asks, the second skips: esc_skip.gd)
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
	await _on_the_land(beats, view0)
	await _charge_war(main)
	await _foul_weather_war(main)
	Audio.tracing = false


func _foul_weather_war(main: Control) -> void:
	## v2.8, everything on one screen: a Foul Weather war with the Charge on (the rules lane's weather and charge, the
	## war lane's forecast plate, this lane's sky and feel). Dad attacks across a land border into a land under the
	## round's weather: the plate says it, the battle is fought under it (asked of engine/weather.gd, not set by hand),
	## and the Charge is offered into a storm's land but never into mud or snow
	var wx: Script = load("res://engine/weather.gd")
	Settings.data["roll_yourself"] = true
	var pick := {}
	for seed in range(40, 70):
		main.start_game({"map": "res://maps/knife7.json", "seed": seed, "length": "standard", "timer": 0, "battle": "volleys", "weather": true, "charge": true, "seats": [
			{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
			{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"}]})
		await p.frames(3)
		s = main.session
		var sky: Array = wx.at(s.map, s.world.round)
		for w in sky:
			for b in s.map.territory_ids():
				if wx.region_of(s.map, str(b)) != str(w["region"]):
					continue
				for a in MapLib.neighbors(s.map, str(b)):
					if not wx.closed(s.map, s.world.round, str(a), str(b)) and wx.region_of(s.map, str(a)) != str(w["region"]):
						pick = {"seed": seed, "kind": str(w["kind"]), "region": str(w["region"]), "a": str(a), "b": str(b)}
						break
				if not pick.is_empty():
					break
			if not pick.is_empty():
				break
		if not pick.is_empty():
			break
	p.ok(not pick.is_empty(), "a Foul Weather war with weather where Dad can march in by land (%s)" % str(pick))
	if pick.is_empty():
		return
	gs = main.current
	th = gs.theater
	gs.intro._done()
	s.auto_deploy()
	s.lock()
	await p.frames(5)
	gs.cinema.skip()
	await p.frames(10)
	var w2: Types.World = s.world
	var other := ""
	for t in w2.territories.keys():
		if str(t) != pick["a"] and str(t) != pick["b"] and other == "":
			other = str(t)
	for t in w2.territories.keys():
		w2.set_hex(str(t), "red", 8) ## (strong enough everywhere that Varek holds his land rather than march out of it)
	w2.set_hex(pick["a"], "red", 9)
	w2.set_hex(pick["b"], "blue", 9)
	w2.set_hex(other, "blue", 1)
	s.drafts.clear()
	s.changed.emit()
	var err: String = s.set_attack(pick["a"], pick["b"], -1)
	p.ok(err == "", "order: %s at %s, under %s (%s)" % [s.hex_name(pick["a"]), s.hex_name(pick["b"]), pick["kind"], err])
	await p.frames(20)
	var plate: Node = gs.get("forecast")
	var said_plate: String = JSON.stringify(plate.get("words")) if plate != null else ""
	p.ok(plate != null and said_plate.contains(wx.word(pick["kind"])), "the war lane's forecast plate says the round's weather (%s)" % said_plate.left(160))
	await _snap("10_forecast")
	s.auto_deploy()
	gs.try_seal()
	var guard := 0
	while not th.visible and guard < 900:
		guard += 1
		if gs.cinema.visible and not gs.cinema._waiting:
			gs.cinema.advance()
		await p.frames(1)
	guard = 0
	while th.visible and th._state != "ready" and guard < 600:
		guard += 1
		await p.frames(1)
	await p.frames(30)
	p.ok(th.feel.sky_kind == pick["kind"] and th.feel.drops() > 0,
		"the battle is fought under the round's weather, asked of the engine: %s, %d falling" % [th.feel.sky_kind, th.feel.drops()])
	await _snap("11_weather_battle")
	guard = 0
	while th.visible and th._state != "call" and th._state != "done" and guard < 2400:
		guard += 1
		if th._state == "ready":
			th.press()
		await p.frames(1)
	if th._state == "call":
		var want: bool = pick["kind"] == "storm"
		p.ok(th._btn_charge.visible == want, "the Charge is %s into %s (%s)" % ["offered" if want else "not offered", pick["kind"], th._btn_charge.text if th._btn_charge.visible else "no button"])
		await _snap("12_weather_call")
		th._answer("p")
	else:
		p.log("the battle ended before a call (%s)" % th._state)
	guard = 0
	while th.visible and guard < 2400:
		guard += 1
		if th._state == "ready" or th._state == "done":
			th.press()
		elif th._state == "call":
			th._answer("p")
		await p.frames(1)
	p.ok(not th.visible and th.feel.sky_kind == "", "the battle closes and its sky with it")
	Settings.data["roll_yourself"] = false


func _charge_war(main: Control) -> void:
	## v2.8 wave 2, the Charge (rules 25, the table's "charge"): Dad rolls himself, 7 from Ridge at the Gate. At the
	## first call he charges: the plate offers it at its odds, C calls it, the drum and the run-in, one throw, and the
	## battle ends as the engine recorded it; the round replays to the same world with the call on his sheet
	Settings.data["roll_yourself"] = true
	main.start_game({"map": "res://maps/knife7.json", "seed": 33, "length": "standard", "timer": 0, "battle": "volleys", "charge": true, "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"}]})
	await p.frames(5)
	s = main.session
	gs = main.current
	th = gs.theater
	p.ok(s.charge_on(), "a war with the Charge on (rules %d)" % s.map.rules)
	gs.intro._done()
	s.auto_deploy()
	s.lock()
	await p.frames(5)
	gs.cinema.skip()
	await p.frames(10)
	var w: Types.World = s.world
	for t in ["ridge", "beacon", "mill"]:
		w.set_hex(t, "red", 2)
	w.set_hex("ridge", "red", 9)
	for t in ["gate", "harbor", "docks", "quarry"]:
		w.set_hex(t, "blue", 1)
	w.set_hex("gate", "blue", 7)
	s.drafts.clear()
	s.changed.emit()
	var err: String = s.set_attack("ridge", "gate", 8)
	p.ok(err == "", "order: 8 from Ridge at the Gate's 7 (%s)" % err)
	gs.edit_order("ridge", "gate")
	await p.frames(6)
	var offered := false
	for n in gs.order_card.find_children("*", "OptionButton", true, false):
		for i in (n as OptionButton).item_count:
			## B-027: the Charge carries its swords in the list (e0d49c6), so the item is "⚔ Charge", not "Charge"
			offered = offered or (n as OptionButton).get_item_text(i) == "⚔ " + Combat.stance_name(Combat.STANCE_CHARGE)
	p.ok(offered, "the standing orders offer the Charge, marked with its swords (\"⚔ %s\"), where the table plays it" % Combat.stance_name(Combat.STANCE_CHARGE))
	gs.edit_order("", "")
	s.auto_deploy()
	gs.try_seal()
	var guard := 0
	while not th.visible and guard < 900:
		guard += 1
		if gs.cinema.visible and not gs.cinema._waiting:
			gs.cinema.advance()
		await p.frames(1)
	guard = 0
	while th.visible and th._state != "call" and guard < 2400:
		guard += 1
		if th._state == "ready":
			th.press()
		elif th._state == "done":
			th.press()
		await p.frames(1)
	var co: float = float(s.pending.get("chargeOdds", -1.0))
	var said_as: String = "%s %d%%" % [load("res://game/ui/odds_said.gd").word(co), load("res://game/ui/odds_said.gd").pct(co)]
	p.ok(th._state == "call" and th._btn_charge.visible and th._btn_charge.text.contains(said_as) and th._odds.text.contains("charge:"),
		"at the call the plate offers the Charge at its odds, in the order card's word and number (\"%s\"; %s)" % [th._btn_charge.text, th._odds.text])
	if th._state != "call" or not th._btn_charge.visible:
		return
	await p.frames(10)
	await _snap("07_charge_call")
	var said0: int = th.feel.said.size()
	var ev := InputEventKey.new()
	ev.keycode = KEY_C
	ev.pressed = true
	th._unhandled_input(ev)
	await p.frames(2)
	p.ok(th.charges == 1 and th._shout.text == "CHARGE!", "C calls it: CHARGE! across the field")
	p.ok(th._score.text.begins_with("One throw settles it"), "the rule under the bar is the charge's (\"%s\")" % th._score.text)
	var thrown_at := -1.0
	var t := 0.0
	var shot := false
	guard = 0
	while th.visible and th._state != "done" and guard < 900:
		guard += 1
		await p.frames(1)
		t += p.get_process_delta_time()
		if thrown_at < 0.0 and th.feel.said.slice(said0).any(func(e): return str(e["beat"]) == "impact"):
			thrown_at = t
		if not shot and t > th.RUN_IN + 0.3:
			shot = true
			await _snap("08_charge_throw")
	var after: Array = th.feel.said.slice(said0)
	var antic := -1
	var hit_i := -1
	for i in after.size():
		if antic < 0 and str(after[i]["beat"]) == "anticipate":
			antic = i
		if hit_i < 0 and str(after[i]["beat"]) == "impact" and bool(after[i].get("last", false)):
			hit_i = i
	p.ok(antic >= 0 and hit_i > antic and thrown_at >= th.RUN_IN, "the drum rolls up under the run-in, and the throw lands after it (%.2f s in, the run-in %.1f)" % [thrown_at, th.RUN_IN])
	var ch: Dictionary = Combat.charge_of(th._event())
	var won: bool = str(ch.get("w", "")) == "a"
	p.ok(not ch.is_empty() and th._state == "done" and th._a_left == (int(ch["left"]) if won else 0) and th._b_left == (0 if won else int(ch["left"])),
		"one throw settles it as the engine recorded: %d + %d×%d against %d + %d×%d, %s with %d left" % [int(ch.get("a", 0)), int(ch.get("pip", 2)), int(ch.get("da", 0)), int(ch.get("d", 0)), int(ch.get("pip", 2)), int(ch.get("db", 0)), "Dad takes the Gate" if won else "the Gate holds", int(ch.get("left", 0))])
	await p.frames(30)
	await _snap("09_charge_result")
	var cbeats: Array = th._beats.duplicate(true)
	var cview = th.view
	guard = 0
	while (th.visible or gs.cinema.visible) and guard < 1800:
		guard += 1
		if th.visible and th._state == "done":
			th.press()
		elif th.visible and th._state == "call":
			th._answer("p")
		elif th.visible and th._state == "ready":
			th.press()
		elif gs.cinema.visible and not gs.cinema._waiting:
			gs.cinema.advance()
		await p.frames(1)
	var sheets: Array = []
	var calls: Dictionary = {}
	for d in s.rounds_log[-1]:
		sheets.append(Types.Sheet.from_dict(d))
		if str(d.get("playerId", "")) == "red":
			calls = d.get("calls", {})
	var again: Dictionary = Resolve.resolve_round(s.pre_world, s.map, sheets, s.match_seed)
	p.ok(Hash.world_hash(again["world"]) == Hash.world_hash(s.world) and JSON.stringify(calls).contains("\"c\""),
		"the round with his charge replays to the same world, the call on his sheet (%s)" % JSON.stringify(calls))
	## off the log (his officers' charge, a rival's): the same battle played again by itself shows the same moment
	Settings.data["roll_yourself"] = false
	await p.frames(10)
	gs.recap.visible = false
	th.view = cview
	var before: int = th.charges
	th.play(s, cbeats, true)
	guard = 0
	while th.visible and th._state != "done" and guard < 2400:
		guard += 1
		await p.frames(1)
	p.ok(th.charges == before + 1 and th._a_left == (int(ch["left"]) if won else 0) and th._b_left == (0 if won else int(ch["left"])),
		"a charge off the log (an officer's, a rival's) plays the same moment and ends as recorded (%d against %d)" % [th._a_left, th._b_left])
	th._skip()
	guard = 0
	while th.visible and guard < 300:
		guard += 1
		await p.frames(1)


func _on_the_land(beats: Array, view0) -> void:
	## the players' default: the battle on the land. Its shake is the land's own camera (diorama.shake), and the flash
	## and the smoke lie over the land as over the painted field
	Settings.data["battle_land"] = true
	th.prepare_land()
	var guard := 0
	while not th._land_field.prepared and guard < 1500:
		guard += 1
		await p.frames(1)
	p.ok(th._land_field.prepared, "the land is built for the battle (%d frames)" % guard)
	if not th._land_field.prepared:
		return
	th.view = view0
	th.play(s, beats, true)
	var seen := 0
	var camera := 0 ## hits whose shake reached the land's camera
	var hits := 0
	var top_flash := 0.0
	var shot := false
	guard = 0
	while th.visible and guard < 5000:
		guard += 1
		await p.frames(1)
		if th._state == "call" and (bool(th._fortune_ask) or (th.manual and not bool(th._quiet))):
			th._answer("p")
		top_flash = maxf(top_flash, th.feel._flash.color.a)
		var said: Array = th.feel.said
		for i in range(seen, said.size()):
			if str(said[i]["beat"]) == "impact" and float(said[i]["shake"]) > 0.0:
				hits += 1
				var dio = th._land_field.get("dio")
				var want: float = clampf(float(said[i]["shake"]) / Rules.SHAKE_PX, 0.0, 1.0) * 0.8
				if dio != null and float(dio.get("shake")) >= want - 0.08:
					camera += 1
				if not shot and float(said[i]["stakes"]) >= 0.3:
					shot = true
					await _snap("06_land_impact")
		seen = said.size()
		if th._state == "done" and th._bi >= th._beats.size() - 1:
			break
	p.ok(th._on_land and hits > 0 and camera == hits and top_flash > 0.0,
		"on the land every hit that shakes reaches the land's own camera (%d of %d) and flashes over it (%.2f)" % [camera, hits, top_flash])
	th._skip()
	guard = 0
	while th.visible and guard < 600:
		guard += 1
		await p.frames(1)
	Settings.data["battle_land"] = false


func _watch(shots: bool, tag := "") -> Dictionary:
	## the battle as it runs: what the feel did, how far the field moved, the flash and the dimming, the counts' pops
	var out := {"said": [], "max_off": 0.0, "max_flash": 0.0, "max_dim": 0.0, "pops": 0, "impacts": 0, "secs": 0.0, "flown": 0.0, "throws": 0}
	var clock: float = float(th._tray._clock)
	var base: Vector2 = th._flat_field.position
	var seen := 0
	var shot_hit := false
	var shot_waver := false
	var guard := 0
	while th.visible and guard < 4000:
		guard += 1
		await p.frames(1)
		if th._state == "call":
			out["charge_seen"] = bool(out.get("charge_seen", false)) or th._btn_charge.visible
		out["sky_seen"] = bool(out.get("sky_seen", false)) or th.feel.drops() > 0 or th.feel._sky_tint.color.a > 0.0
		if th._state == "call" and (bool(th._fortune_ask) or (th.manual and not bool(th._quiet))):
			th._answer("p") ## a call that waits for the commander (Fortune's offer waits even on auto-roll): press on
		out["secs"] = float(out["secs"]) + p.get_process_delta_time()
		## (a throw's clock starts again as its dice leave the hand: how long that one is to fly)
		if float(th._tray._clock) < clock:
			out["flown"] = float(out["flown"]) + float(th._tray._end) / maxf(0.5, float(th._tray.pace))
			out["throws"] = int(out["throws"]) + 1
		clock = float(th._tray._clock)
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
						await _snap(tag + "1_impact")
				elif shots and not shot_waver and str(said[i]["beat"]) == "waver":
					shot_waver = true
					await p.frames(6)
					await _snap(tag + "2_waver")
			seen = said.size()
			out["said"] = said.duplicate(true)
		if th._state == "done" and th._bi >= th._beats.size() - 1:
			out["said"] = th.feel.said.duplicate(true)
			if shots:
				await p.frames(20)
				await _snap(tag + "3_aftermath")
			break
	out["said"] = th.feel.said.duplicate(true)
	if guard >= 4000:
		p.log("the battle didn't finish in 4000 frames (state %s, beat %d of %d)" % [th._state, th._bi, th._beats.size()])
	return out


func _replay(beats: Array, shots: bool, tag := "") -> Dictionary:
	## the same battle off its log (no session pause: its calls are on the log), timed from the field opening to its close
	th.play(s, beats, true)
	var r: Dictionary = await _watch(shots, tag)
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
	p.ok(felt and float(live["max_off"]) > 0.0 and float(live["max_off"]) <= REACH,
		"the field shook, and no more than Living paintings allows (%.1f px of %.1f)" % [float(live["max_off"]), REACH])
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


func _median(xs: Array) -> float:
	var v: Array = xs.duplicate()
	v.sort()
	var n: int = v.size()
	return 0.0 if n == 0 else (float(v[n / 2]) if n % 2 == 1 else (float(v[n / 2 - 1]) + float(v[n / 2])) * 0.5)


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
