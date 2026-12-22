## v2.8 the voices lane: the weather's words (rules 25). As facts, on the real war table:
## - the round report says the round's weather in a sentence, naming the region, in the others' parchment, and
##   where it touched Dad's round (the ports of his it shut) it is his line, after his own fights;
## - a round with nothing but the weather in it is still a quiet round;
## - at Large text (1252×783) the weather's line wraps inside the report;
## - (wave 2) a battle settled by the bayonet: who charged, the men left, carried or broke, in what it was to the table;
## - in a real war with weather (rules 25) each round's report says the engine's sky, opening on the war lane's plate's
##   headline, and the advisor forecasts next round's sky (the plate's NEXT ROUND row) exactly when it touches Dad.
## The round is set on a live war by hand (its events) and the report is shown as the recap shows it.
##   SHOT_DIR=/dir ./scripts/shot.sh v28v
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Recap := preload("res://game/ui/recap.gd")
const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Style := preload("res://game/core/style.gd")
const Weather := preload("res://engine/weather.gd")
const WeatherSaid := preload("res://game/ui/weather_said.gd")
const Victory := preload("res://engine/victory.gd")
const Lines := preload("res://game/core/lines.gd")

var p
var main: Control
var gs: Control
var s: Node
var _tag := "1440"


func run(probe) -> void:
	p = probe
	for k in ["music", "sfx", "ambience"]:
		Settings.data[k] = 0.0
	Settings.data["voices"] = 0.6 ## (the master bus is muted: tools/probe.gd)
	Settings.data["speed"] = "fast"
	Settings.data["battles"] = "off"
	p.get_window().size = Vector2i(1440, 900)
	await p.frames(3)
	await _to_planning()
	await _report()
	await _charge_report()
	await _quiet_round()
	await _on([Vector2i(1440, 900), 1.15, "large"])
	await _large()
	await _on([Vector2i(1440, 900), 1.0, "1440"])
	await _weather_war()
	p.log("v28v probe done")


func _settle() -> void:
	## a war just sealed resolves two frames later: wait it out before another war starts (CLAUDE.md)
	if s != null and is_instance_valid(s):
		await _until(func(): return s.phase != Session.Phase.RESOLVING, 120)
		await p.frames(3)


func _weather_war() -> void:
	## a real war with weather (rules 25): each round fought, its report says the sky that was over it, from the
	## engine's own event; and as the next orders open the advisor gives next round's forecast, in his own voice,
	## exactly when it touches Dad (and says nothing of the weather when it doesn't)
	await _settle()
	main.start_game({"map": "res://maps/known24.json", "seed": 281, "length": "standard", "timer": 0, "deal": "random", "weather": true, "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"},
		{"id": "green", "name": "Commodore Hask", "kind": "ai", "ai": "hask", "portrait": "hask"}]})
	await p.frames(10)
	s = main.session
	gs = main.current
	await _until(func(): return s.phase == Session.Phase.OPENING and s.is_human(s.planner) and not gs._seating_now(), 3000)
	await p.frames(10)
	p.ok(s.has_method("weather_on") and s.weather_on() and s.map.rules >= 25, "a war with weather (rules %d)" % s.map.rules)
	s.auto_deploy()
	gs.primary_action()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner) and not gs.cinema.visible, 2400)
	var reports := 0
	var reports_ok := 0
	var told := 0 ## rounds whose forecast touched Dad, and the advisor gave it
	var touched := 0
	var silent_ok := 0 ## rounds whose forecast didn't touch him, and he said nothing of it
	var untouched := 0
	var heard := ""
	var snapped := false
	var plate_rows := 0 ## reports with a weather line and the plate's THIS ROUND row up
	var plate_agrees := 0 ## ...whose line opens on the plate's headline
	var plate_next := "" ## at the forecast, the plate's NEXT ROUND row, and whether it is the sky the advisor named
	var spent := {} ## kind -> forecasts of it given this war (each kind's words twice at most: Banter.can_say)
	var capped := 0 ## rounds it touched Dad with that kind's words spent, and he rightly said nothing
	for i in 5:
		## the round's sheet sealed as it stands (recruits placed, no attacks), fought and told
		var sky: Array = s.weather_now()
		s.auto_deploy()
		if s.plan_step != "orders":
			s.begin_orders()
		s.lock()
		await _until(func(): return s.phase == Session.Phase.CINEMA and bool(gs.cinema.get("_active")), 2400)
		gs.cinema.skip()
		await _until(func(): return s.phase == Session.Phase.RECAP, 600)
		await p.frames(6)
		if s.winner != "":
			break
		var said: Array = gs.recap.lines_of_round().filter(func(l): return l.has("weather"))
		reports += 1
		var named := said.size() == sky.size()
		for k in sky.size():
			named = named and k < said.size() and str(said[k]["weather"]) == str(sky[k]["kind"]) and str(said[k]["text"]).contains(str(sky[k]["name"]))
		if named:
			reports_ok += 1
		## the war lane's plate, at the report, shows the round fought: its THIS ROUND row is the report line's headline
		var plate: Node = gs.get("forecast")
		var row_now: Array = (plate.words as Array).filter(func(r): return str(r[0]) == "THIS ROUND") if plate != null else []
		if not said.is_empty() and not row_now.is_empty():
			plate_rows += 1
			if str(said[0]["text"]).begins_with(str(row_now[0][1]) + ":"):
				plate_agrees += 1
		if not snapped and not said.is_empty():
			await p.secs(0.5)
			await _snap("03_real_report")
			snapped = true
		gs.recap.continue_pressed.emit()
		await _until(func(): return s.phase == Session.Phase.MANEUVER or s.phase == Session.Phase.PLANNING, 900)
		var n0: int = gs.talk.staged.size()
		Audio.skip_voice() ## (a player regroups at a player's pace; here the regroup's word would still be speaking)
		if s.phase == Session.Phase.MANEUVER:
			s.lock()
		await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner), 900)
		await p.frames(20)
		var nx: Array = s.weather_next()
		var touch: bool = not nx.is_empty() and WeatherSaid.touches_table(s, str(nx[0]["kind"]), str(nx[0]["region"]))
		var fc: Array = gs.talk.staged.slice(n0).filter(func(x): return str(x["pid"]) == "advisor" and str(x["key"]).begins_with("forecast_"))
		var others_first: bool = s.is_last_round() or Victory.claimants(s.world).size() > 0 or gs.talk.staged.slice(n0).any(func(x): return str(x["key"]) == "last_lands")
		if others_first:
			pass ## (the war's last round, a claim, or a last stand has the advisor's word first)
		elif touch and int(spent.get(str(nx[0]["kind"]), 0)) >= Lines.takes("advisor", "forecast_" + str(nx[0]["kind"])).size():
			if fc.is_empty():
				capped += 1
		elif touch:
			touched += 1
			if fc.size() == 1 and str(fc[0]["key"]) == "forecast_" + str(nx[0]["kind"]):
				told += 1
				spent[str(nx[0]["kind"])] = int(spent.get(str(nx[0]["kind"]), 0)) + 1
				var key: String = str(fc[0]["key"])
				var up: bool = await _until(func(): return gs.bar.advisor.heard.has(key), 600)
				if up and heard == "":
					heard = "%s (round %d, %s): %s" % [key, s.world.round, str(nx[0]["name"]), gs.bar.advisor.said]
					var pl: Node = gs.get("forecast")
					var row_next: Array = (pl.words as Array).filter(func(r): return str(r[0]) == "NEXT ROUND") if pl != null else []
					plate_next = ("%s|%s" % [str(row_next[0][1]), "same" if str(row_next[0][1]) == Weather.line(s.map, nx[0]) else "other"]) if not row_next.is_empty() else "no plate"
					await _snap("04_forecast")
		else:
			untouched += 1
			if fc.is_empty():
				silent_ok += 1
		Audio.skip_voice()
	p.ok(reports > 0 and reports_ok == reports, "every round's report says the sky that was over it, from the engine's event, naming the region (%d of %d)" % [reports_ok, reports])
	p.ok(touched > 0 and told == touched and heard != "", "as the orders open, the advisor gives next round's forecast exactly when it touches Dad (%d of %d rounds; %d more with that kind's two wordings spent, and nothing said), heard in his own voice: %s" % [told, touched, capped, heard])
	p.ok(silent_ok == untouched, "...and says nothing of a sky that touches nothing of his (%d of %d rounds)" % [silent_ok, untouched])
	p.ok(plate_rows > 0 and plate_agrees == plate_rows, "the war lane's plate and the report say one sky: each report's weather line opens on the plate's THIS ROUND headline (%d of %d)" % [plate_agrees, plate_rows])
	p.ok(plate_next.ends_with("|same"), "...and as the advisor gives his forecast, the plate's NEXT ROUND row names the sky he means (%s)" % plate_next)


func _to_planning() -> void:
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	main.start_game({"map": "res://maps/known24.json", "seed": 28, "length": "standard", "timer": 0, "deal": "random", "seats": [
		{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"},
		{"id": "blue", "name": "Grand Marshal Varek", "kind": "ai", "ai": "varek", "portrait": "varek"},
		{"id": "green", "name": "Commodore Hask", "kind": "ai", "ai": "hask", "portrait": "hask"}]})
	await p.frames(10)
	s = main.session
	gs = main.current
	await _until(func(): return s.phase == Session.Phase.OPENING and s.is_human(s.planner) and not gs._seating_now(), 3000)
	await p.frames(20)
	s.auto_deploy()
	gs.primary_action()
	await _until(func(): return s.phase == Session.Phase.PLANNING and s.is_human(s.planner) and not gs.cinema.visible, 2400)
	await p.frames(30)
	Audio.skip_voice()
	p.ok(s.phase == Session.Phase.PLANNING, "the war reaches its first round (phase %d)" % s.phase)


func _hist(n: int) -> void:
	## the war as if n rounds had been fought, the standings level (no lead changes hands)
	s.history = []
	for r in n + 1:
		s.history.append({"round": r, "score": {"red": 8, "blue": 7, "green": 6}, "terr": {"red": 8, "blue": 8, "green": 8}, "story": []})


func _sky(region: String, kind: String) -> Dictionary:
	return {"kind": Types.EVENT_WEATHER, "round": 3, "weather": [{"region": region, "kind": kind}]}


func _shown_lines(n: Node, out: Array) -> void:
	## every Label under n, as [text, its font colour, its rect]
	if n is Label:
		out.append([(n as Label).text, (n as Label).get_theme_color("font_color"), (n as Label).get_global_rect()])
	for k in n.get_children():
		_shown_lines(k, out)


func _border(a: String, b: String) -> Array:
	## [a land of a's, a land of b's next to it]
	for t in MapLib.player_territory_ids(s.world, a):
		for n in MapLib.neighbors(s.map, t):
			if s.world.get_territory(n).owner == b:
				return [t, str(n)]
	return [str(MapLib.player_territory_ids(s.world, a)[0]), str(MapLib.player_territory_ids(s.world, b)[0])]


func _set_round() -> Array:
	## Dad holds The Throne (the Strait's crossing into the Midsea lands there); a storm over the Midsea; Dad's
	## assault on one of Varek's lands beaten off. [the storm's line, his fight's line]
	var was: Types.World = s.world
	var pre: Types.World = was.clone()
	pre.round = 4
	for k in Weather.lanes_of(s.map).keys(): ## (the deal's other harbours of his go to Varek: one harbour to name)
		for t in str(k).split("|"):
			if pre.get_territory(t).owner == "red":
				pre.set_hex(t, "blue", 3)
	pre.set_hex("throne", "red", 5)
	s.world = pre.clone()
	s.pre_world = pre
	var vr: Array = _border("red", "blue")
	s.events = [_sky("midsea", Weather.STORM),
		{"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "blue", "attackerSize": 6, "defenderSize": 3, "attackerWon": false, "winnerRemaining": 1, "to": vr[1], "from": vr[0]}]
	_hist(3)
	return ["Storm over Midsea: its crossings by sea were closed. It shut Dad's port at %s." % s.hex_name("throne"),
		"Grand Marshal Varek held %s against Dad, 3 against 6." % s.hex_name(vr[1])]


func _begins(texts: Array, prefix: String) -> int:
	## the line that opens with these words (the report may close it with what the fight cost him)
	for i in texts.size():
		if str(texts[i]).begins_with(prefix):
			return i
	return -1


func _report() -> void:
	Audio.skip_voice()
	var was: Types.World = s.world
	var want: Array = _set_round()
	gs.recap.show_round()
	gs.recap.visible = true
	await p.secs(0.5)
	var shown: Array = []
	_shown_lines(gs.recap, shown)
	var texts: Array = shown.map(func(x): return str(x[0]))
	var wi: int = texts.find(want[0])
	var fi: int = _begins(texts, str(want[1]).trim_suffix(".")) ## (the report adds "; Dad lost 6." to his fights: recap.gd, v2.9)
	p.ok(wi >= 0 and (shown[wi][1] as Color).is_equal_approx(Style.PARCH),
		"the report says the round's weather, naming the region and the port of Dad's it shut (not \"ships stayed in harbour\": he ordered none), in parchment: %s" % (texts[wi] if wi >= 0 else str(texts)))
	p.ok(fi >= 0 and wi > fi, "...after his own fights (his fight at line %d, the weather at %d; %s)" % [fi + 1, wi + 1, str(texts)])
	await _snap("01_weather_report")
	gs.recap.visible = false
	s.world = was
	s.pre_world = was.clone()
	s.events = []


func _charge_report() -> void:
	## v2.8 wave 2: the report's line for a battle the attacker settled with the bayonet (the Invasion event's "charge"):
	## Dad's that carried in the gain colour, just before the land taken; a rival's that broke on him in the gain colour
	Audio.skip_voice()
	var was: Types.World = s.world
	var pre: Types.World = was.clone()
	pre.round = 4
	s.world = pre.clone()
	s.pre_world = pre
	var vr: Array = _border("red", "blue")
	var br: Array = _border("blue", "red")
	var ch := func(a: int, d: int, w: String) -> Dictionary:
		return {"at": 1, "a": a, "d": d, "da": 4, "db": 2, "pip": 2, "fort": 0, "w": w, "left": 3, "rethrown": 0}
	s.events = [
		{"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "blue", "attackerSize": 8, "defenderSize": 4, "attackerWon": true, "winnerRemaining": 4, "to": vr[1], "from": vr[0], "charge": ch.call(6, 3, "a")},
		{"kind": Types.EVENT_OCCUPIED, "terrId": vr[1], "playerId": "red", "previousOwner": "blue", "armies": 4},
		{"kind": Types.EVENT_INVASION, "attackerId": "blue", "defenderId": "red", "attackerSize": 6, "defenderSize": 5, "attackerWon": false, "winnerRemaining": 3, "to": br[1], "from": br[0], "charge": ch.call(4, 5, "b")}]
	_hist(3)
	gs.recap.show_round()
	gs.recap.visible = true
	await p.secs(0.5)
	var shown: Array = []
	_shown_lines(gs.recap, shown)
	var texts: Array = shown.map(func(x): return str(x[0]))
	var mine: String = "Dad charged with the bayonet at %s, 6 men left against 3, and carried it." % s.hex_name(vr[1])
	var theirs: String = "Dad held %s against Grand Marshal Varek, 5 against 6, and broke Grand Marshal Varek's bayonet charge: 4 men left against 5." % s.hex_name(br[1])
	var mi: int = texts.find(mine)
	var ti: int = _begins(texts, theirs.trim_suffix("."))
	var took: int = -1 ## (the line now ends ", marching from <land>.": recap.gd came_from, v2.9)
	for i in texts.size():
		if str(texts[i]).begins_with("Dad took %s from Grand Marshal Varek, 8 against 4" % s.hex_name(vr[1])):
			took = i
	p.ok(mi >= 0 and (shown[mi][1] as Color).is_equal_approx(Style.GOOD) and took == mi + 1,
		"the report says Dad's bayonet charge: who, the men left, carried, in the gain colour, just before the land it took: %s" % (texts[mi] if mi >= 0 else str(texts)))
	p.ok(ti >= 0 and (shown[ti][1] as Color).is_equal_approx(Style.GOOD), "...and a rival's charge that broke on him, his gain: %s" % (texts[ti] if ti >= 0 else str(texts)))
	p.ok(texts.filter(func(t): return str(t).contains(s.hex_name(br[1]))).size() == 1, "...told in one line with the land he held, not two lines with different numbers for one fight (%s)" % str(texts.filter(func(t): return str(t).contains(s.hex_name(br[1])))))
	await _snap("05_charge_report")
	gs.recap.visible = false
	s.world = was
	s.pre_world = was.clone()
	s.events = []


func _quiet_round() -> void:
	## a round with nothing in it but the weather, and nothing of Dad's under it: still a quiet round
	var was: Types.World = s.world
	var pre: Types.World = was.clone()
	pre.round = 4
	for k in Weather.lanes_of(s.map).keys():
		for t in str(k).split("|"):
			if pre.get_territory(t).owner == "red":
				pre.set_hex(t, "blue", 3)
	s.world = pre.clone()
	s.pre_world = pre
	s.events = [_sky("midsea", Weather.STORM)]
	_hist(3)
	gs.recap.show_round()
	gs.recap.visible = true
	await p.secs(0.5)
	var shown: Array = []
	_shown_lines(gs.recap, shown)
	var texts: Array = shown.map(func(x): return str(x[0]))
	p.ok(texts.has("Storm over Midsea: its crossings by sea were closed.") and texts.has("A quiet round. Nobody lost an inch."),
		"a round with nothing but the weather in it is still a quiet round: %s" % str(texts.filter(func(t): return str(t).to_lower().contains("storm") or str(t).contains("quiet"))))
	gs.recap.visible = false
	s.world = was
	s.pre_world = was.clone()
	s.events = []


func _large() -> void:
	Audio.skip_voice()
	var was: Types.World = s.world
	var want: Array = _set_round()
	gs.recap.show_round()
	gs.recap.visible = true
	await p.secs(0.5)
	var shown: Array = []
	_shown_lines(gs.recap, shown)
	var panel: Rect2 = gs.recap._panel.get_global_rect()
	var win: Rect2 = Rect2(Vector2.ZERO, gs.get_viewport_rect().size)
	var wi: int = shown.map(func(x): return str(x[0])).find(want[0])
	var r: Rect2 = shown[wi][2] if wi >= 0 else Rect2()
	p.ok(wi >= 0 and panel.encloses(r) and win.encloses(panel),
		"Large text: the weather's line wraps inside the report, and the report inside the window (%s in %s)" % [str(r), str(panel)])
	await _snap("02_weather_report")
	gs.recap.visible = false
	s.world = was
	s.pre_world = was.clone()
	s.events = []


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
