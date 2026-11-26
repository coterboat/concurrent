## v2.7 (the first lane): the tutorial's designed war, measured. Plays the tutorial's position headless, many
## seeds, two ways: a player who does what the lessons say (and then takes the advisor's plan; at the seal's
## stop, its first button), and one who answers the stop with "Seal anyway". Oren's first two rounds are his
## staged sheets (Tutorial.SCRIPT) with staged=1, as the rules lane's scenario.script will play them, or his
## own brain with staged=0. And Oren's own round 1 alone, from the position.
##   godot --headless --path . --script res://tools/tutorial_study.gd -- [n=40] [mode=all|oren|follow|ignore|pick] [staged=1] [show=3] [seed=N]
## mode=pick plays seeds from seed= (1800) on and MARKS those where the designed war goes as designed (Tutorial.SEED is one)
extends SceneTree

const Session := preload("res://game/core/session.gd")
const Tutorial := preload("res://game/core/tutorial.gd")
const Counsel := preload("res://game/core/counsel.gd")
const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Income := preload("res://engine/income.gd")
const Ai := preload("res://engine/ai.gd")
const Rng := preload("res://engine/rng.gd")
const Maneuver := preload("res://engine/maneuver.gd")
const Validate := preload("res://engine/validate.gd")

var staged := true
var show := 3
var fixed := 0 ## seed=N: just that one war (the tutorial's own is Tutorial.SEED)
var grudge := true ## grudge=0: from round 3 Oren plans without the grudges rules 24 gives him (the v2.6 brain), same seeds


func _initialize() -> void:
	Session.SAVE_PATH = "user://tutorial_study_%d.json" % OS.get_process_id()
	var st: Node = root.get_node_or_null("Settings")
	if st != null:
		st.set("persist", false)
	var n := 40
	var mode := "all"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("n="):
			n = int(a.trim_prefix("n="))
		elif a.begins_with("mode="):
			mode = a.trim_prefix("mode=")
		elif a.begins_with("staged="):
			staged = a.trim_prefix("staged=") == "1"
		elif a.begins_with("show="):
			show = int(a.trim_prefix("show="))
		elif a.begins_with("seed="):
			fixed = int(a.trim_prefix("seed="))
		elif a.begins_with("grudge="):
			grudge = a.trim_prefix("grudge=") == "1"
	if mode in ["all", "oren"]:
		_oren_alone(n)
	if mode in ["all", "follow"]:
		_wars(n, "follow")
	if mode in ["all", "ignore"]:
		_wars(n, "ignore")
	if mode == "pick":
		_pick(n)
	Session.new().clear_save()
	quit(0)


func _session(seed_n: int) -> Node:
	var s: Node = Session.new()
	s.instant = true
	root.add_child(s)
	var cfg: Dictionary = Tutorial.config("You")
	cfg["seed"] = seed_n
	s.new_game(cfg)
	return s


func _oren_alone(n: int) -> void:
	## round 1 with Oren's own brain (no script): what does he do from the tutorial's position?
	var tally := {}
	for k in n:
		var s: Node = _session(1000 + k)
		var rng: RefCounted = Rng.derive_stream(s.match_seed, 1, "ai|blue")
		var sh: Types.Sheet = Ai.plan(s.world, s.map, "blue", rng, Ai.profile_for("oren"))
		var key: String = _sheet_text(sh)
		tally[key] = int(tally.get(key, 0)) + 1
		s.queue_free()
	print("STUDY oren's own round 1 over %d seeds:" % n)
	for key in tally.keys():
		print("STUDY   %3d  %s" % [tally[key], key])


func _wars(n: int, how: String) -> void:
	var won := 0
	var cap_held := 0
	var r1_lost := 0
	var walk_r1 := 0
	var ridge_r2 := 0
	var lens := {}
	var margins: Array = []
	var late := {"rounds": 0, "attacks": 0, "men": 0, "on_red": 0, "took": 0, "red_lost": 0, "held_vs": 0} ## Oren from round 3
	var count: int = 1 if fixed != 0 else n
	for k in count:
		var seed_n: int = fixed if fixed != 0 else 2000 + k
		var s: Node = _session(seed_n)
		var loud: bool = k < show
		var guard := 0
		var lost_r1 := false
		while s.phase != Session.Phase.GAME_OVER and guard < 200:
			guard += 1
			match s.phase:
				Session.Phase.PLANNING:
					var r: int = s.world.round
					_follow(s, how)
					_press_on(s)
					if staged and Tutorial.SCRIPT.has(str(r)) and not s.has_method("staged_for"):
						s.locked["blue"] = _staged_sheet(s, r) ## (until the rules lane's seam is in; then the session stages it)
					elif not staged and s.has_method("staged_for"):
						s.locked["blue"] = _own_sheet(s, r)
					if r >= 3 and not grudge:
						s.locked["blue"] = _own_sheet(s, r, false)
					if loud:
						print("STUDY   r%d you: %s | oren: %s" % [r, _sheet_text(s.sheet()), _sheet_text(s.locked["blue"]) if s.locked.has("blue") else "his own"])
					var err: String = s.lock()
					if err != "":
						print("STUDY seal refused r%d: %s" % [r, err])
						s.drafts[s.planner] = Types.Sheet.new()
						s.sheet().player_id = s.planner
						s.lock()
				Session.Phase.MANEUVER:
					_march(s)
					s.lock()
				Session.Phase.CINEMA:
					s.cinema_done()
				Session.Phase.RECAP:
					if loud:
						print("STUDY   after r%d: %s" % [s.rounds_log.size(), _board(s)])
					if s.rounds_log.size() == 1:
						var cap: String = MapLib.capital_of(s.world, s.map, "red")
						lost_r1 = cap != "harbor" or s.world.get_territory("harbor").owner != "red"
						if s.world.get_territory("ridge").owner == "red":
							walk_r1 += 1
					if s.rounds_log.size() == 2 and s.world.get_territory("ridge").owner == "red":
						ridge_r2 += 1
					var rd: int = s.rounds_log.size()
					if rd >= 3:
						late["rounds"] += 1
						for d in s.rounds_log[rd - 1]:
							if str(d.get("playerId", d.get("player_id", ""))) == "blue":
								for pk in d.get("packets", []):
									late["attacks"] += 1
									late["men"] += int(pk.get("strength", 0))
						for f in (s.history[rd] as Dictionary).get("story", []):
							if str(f.get("by", "")) == "blue" and str(f.get("from", "")) == "red" and str(f.get("kind", "")) in ["took", "walkin", "capital"]:
								late["took"] += 1
						for e in s.events:
							if str(e.get("kind", "")) == Types.EVENT_INVASION and str(e.get("attackerId", "")) == "blue":
								late["on_red"] += 1 if str(e.get("defenderId", "")) == "red" else 0
								late["held_vs"] += 1 if str(e.get("defenderId", "")) == "red" and not bool(e.get("attackerWon", false)) else 0
							elif str(e.get("kind", "")) == Types.EVENT_MELEE and str(e.get("defenderId", "")) == "red" and (e.get("fronts", []) as Array).any(func(f): return str(f.get("attackerId", "")) == "blue"):
								late["on_red"] += 1
								late["held_vs"] += 1 if int(e.get("defenderLeft", 0)) > 0 else 0
					s.next_round()
				_:
					break
		var rows: Array = s.standings()
		var me: Dictionary = rows[0] if str(rows[0]["id"]) == "red" else rows[1]
		var him: Dictionary = rows[0] if str(rows[0]["id"]) == "blue" else rows[1]
		if s.winner == "red":
			won += 1
		if s.world.get_territory("harbor").owner == "red":
			cap_held += 1
		if lost_r1:
			r1_lost += 1
		lens[s.rounds_log.size()] = int(lens.get(s.rounds_log.size(), 0)) + 1
		margins.append(int(me["score"]) - int(him["score"]))
		if loud:
			print("STUDY %s seed %d: winner %s after %d rounds, score %d-%d, lands %d-%d" % [how, seed_n, s.winner, s.rounds_log.size(), me["score"], him["score"], me["lands"], him["lands"]])
		s.queue_free()
	margins.sort()
	print("STUDY %s (staged %s, grudge %s) over %d wars: won %d, capital held %d, capital lost in round 1 %d, walked into Ridge in round 1 %d, Ridge held after round 2 %d, lengths %s, margins %s" % [how, staged, grudge, count, won, cap_held, r1_lost, walk_r1, ridge_r2, str(lens), str(margins)])
	print("STUDY %s, Oren from round 3 on (%d rounds in all): %d attacks, %.1f men an attack, %d assaults on our lands (%d held off), %d of our lands taken" % [how, int(late["rounds"]), int(late["attacks"]), float(late["men"]) / maxf(1.0, float(late["attacks"])), int(late["on_red"]), int(late["held_vs"]), int(late["took"])])


func _own_sheet(s: Node, r: int, with_grudge: bool = true) -> Types.Sheet:
	## Oren's own brain for the round, as the session plans it without a script (staged=0), his grudges and
	## all; with_grudge false: the brain without them, as v2.6 planned
	var rng: RefCounted = Rng.derive_stream(s.match_seed, r, "ai|blue")
	var prof: Dictionary = s.brain_of("blue") if with_grudge and s.has_method("brain_of") else Ai.profile_for("oren")
	return Ai.plan(s.world, s.map, "blue", rng, prof)


func _staged_sheet(s: Node, r: int) -> Types.Sheet:
	## Oren's staged sheet, made legal as scenario.script will (the rules lane's seam): placements within
	## the room, "n" no more than can march, what can't be made legal dropped
	var sh := Types.Sheet.new()
	sh.player_id = "blue"
	var st: Dictionary = Tutorial.SCRIPT[str(r)]["blue"]
	var w: Types.World = s.world
	var budget: int = Income.income_of(w, s.map, "blue")
	for t in (st.get("place", {}) as Dictionary).keys():
		var ts: Types.TerritoryState = w.get_territory(str(t))
		if ts == null or ts.owner != "blue":
			continue
		var n: int = mini(int(st["place"][t]), mini(budget, Income.cap_of(w, s.map, str(t))))
		if n > 0:
			sh.placements[str(t)] = n
			budget -= n
	var after: Types.World = w.clone()
	Validate._apply_placements_to(after, s.map, sh)
	for a in st.get("attacks", []):
		var from: String = str(a["from"])
		var to: String = str(a["to"])
		var fs: Types.TerritoryState = after.get_territory(from)
		if fs == null or fs.owner != "blue" or after.get_territory(to).owner == "blue" or not s.map.is_adjacent(from, to):
			continue
		var n2: int = mini(int(a["n"]), Income.max_send(fs))
		if n2 < 1:
			continue
		var p := Types.Packet.new()
		p.from_id = from
		p.to_id = to
		p.strength = n2
		p.stance = "hold"
		sh.packets.append(p)
		fs.armies -= n2
	if not Validate.validate_sheet(w, s.map, sh).is_empty():
		print("STUDY   (the staged sheet for r%d didn't validate: %s)" % [r, " ".join(Validate.validate_sheet(w, s.map, sh))])
		sh.packets = []
	return sh


func _sheet_text(sh: Types.Sheet) -> String:
	var bits: Array = []
	for t in sh.placements.keys():
		bits.append("+%d %s" % [int(sh.placements[t]), t])
	for raw in sh.packets:
		var p: Types.Packet = raw
		bits.append("%s>%s %d" % [p.from_id, p.to_id, p.strength])
	return ", ".join(bits) if not bits.is_empty() else "holds"


func _board(s: Node) -> String:
	var bits: Array = []
	for t in ["beacon", "ridge", "mill", "gate", "harbor", "docks", "quarry"]:
		var ts: Types.TerritoryState = s.world.get_territory(t)
		var o: String = {"red": "R", "blue": "B", "neutral": "n", "": "-"}.get(ts.owner, "?")
		bits.append("%s %s%d/%d" % [t, o, ts.armies, ts.garrison])
	return ", ".join(bits)


# ---------------------------------------------------------------- the player who does what the screen says

static func _follow(s: Node, how: String) -> void:
	## the lessons' clicks, then the advisor's plan once they stop saying where; in round 2 the seal's stop
	## is answered by its first button (the follower) or "Seal anyway" (the one who ignores it)
	var r: int = s.world.round
	var w: Types.World = s.world
	if r == 1 and w.get_territory("gate").owner == "red":
		while s.placeable_left() > 0 and s.add_place("gate", 1) == "":
			pass
		for t in ["docks", "harbor"]:
			while s.placeable_left() > 0 and s.add_place(t, 1) == "":
				pass
		s.begin_orders()
		if w.get_territory("ridge").owner == "blue":
			s.set_attack("gate", "ridge")
		return
	if r == 2 and w.get_territory("ridge").owner == "red":
		while s.placeable_left() > 0 and s.add_place("ridge", 1) == "":
			pass
		s.auto_deploy()
		s.begin_orders()
		if w.get_territory("mill").owner == "blue":
			s.set_attack("ridge", "mill")
		for o in Tutorial.open_lands(s):
			if how == "follow" and str(o["land"]) == "ridge":
				Tutorial.mend(s, o)
		return
	s.auto_deploy()
	s.begin_orders()
	Counsel.adopt(s, Counsel.draft(s))
	if how == "follow":
		for o in Tutorial.open_lands(s):
			if bool(o["capital"]):
				Tutorial.mend(s, o)


static func _march(s: Node) -> void:
	## the march the regroup's lesson names (a drag marches everyone who can)
	var pick: Array = Tutorial.march_pick(s)
	if not pick.is_empty():
		s.add_move(str(pick[0]), str(pick[1]))


# ---------------------------------------------------------------- the tutorial's seed

func _one(seed_n: int, how: String, use_script: bool) -> Dictionary:
	## one war, and what happened in it: {walk1, beacon1, stopped2, ridge2, winner, capital, rounds, margin}
	var s: Node = _session(seed_n)
	var out := {"walk1": false, "beacon1": 0, "stopped2": false, "ridge2": false, "capital": true}
	var guard := 0
	while s.phase != Session.Phase.GAME_OVER and guard < 200:
		guard += 1
		match s.phase:
			Session.Phase.PLANNING:
				var r: int = s.world.round
				if r == 2 and s.world.get_territory("ridge").owner == "red":
					## would the seal stop a sheet that sends everyone from Ridge at Mill?
					while s.placeable_left() > 0 and s.add_place("ridge", 1) == "":
						pass
					s.auto_deploy()
					s.begin_orders()
					if s.world.get_territory("mill").owner == "blue":
						s.set_attack("ridge", "mill")
					for o in Tutorial.open_lands(s):
						if str(o["land"]) == "ridge":
							out["stopped2"] = true
					s.clear_placements()
					s.drafts[s.planner] = Types.Sheet.new()
					s.sheet().player_id = s.planner
					s.back_to_reinforce()
				_follow(s, how)
				_press_on(s)
				if use_script and Tutorial.SCRIPT.has(str(r)) and not s.has_method("staged_for"):
					s.locked["blue"] = _staged_sheet(s, r) ## (until the rules lane's seam is in; then the session stages it)
				elif not use_script and s.has_method("staged_for"):
					s.locked["blue"] = _own_sheet(s, r)
				if s.lock() != "":
					s.drafts[s.planner] = Types.Sheet.new()
					s.sheet().player_id = s.planner
					s.lock()
			Session.Phase.MANEUVER:
				_march(s)
				s.lock()
			Session.Phase.CINEMA:
				s.cinema_done()
			Session.Phase.RECAP:
				if s.rounds_log.size() == 1:
					out["walk1"] = s.world.get_territory("ridge").owner == "red"
					out["beacon1"] = s.world.get_territory("beacon").held() if s.world.get_territory("beacon").owner == "blue" else 0
				if s.rounds_log.size() == 2:
					out["ridge2"] = s.world.get_territory("ridge").owner == "red"
				if s.world.get_territory("harbor").owner != "red":
					out["capital"] = false
				s.next_round()
			_:
				break
	var rows: Array = s.standings()
	var me: Dictionary = rows[0] if str(rows[0]["id"]) == "red" else rows[1]
	var him: Dictionary = rows[0] if str(rows[0]["id"]) == "blue" else rows[1]
	out["winner"] = s.winner
	out["rounds"] = s.rounds_log.size()
	out["margin"] = int(me["score"]) - int(him["score"])
	s.queue_free()
	return out


func _pick(n: int) -> void:
	## seeds where the staged war goes as designed for the player who follows (the walk-in, the stop in
	## round 2, Ridge held, a win, the capital never lost), the ignorer loses Ridge in round 2, and Oren's own
	## round 1 (before scenario.script) still leaves the walk-in
	var base: int = fixed if fixed != 0 else 1800
	for k in n:
		var sd: int = base + k
		var f: Dictionary = _one(sd, "follow", true)
		var ok_f: bool = f["walk1"] and int(f["beacon1"]) >= 4 and f["stopped2"] and f["ridge2"] and str(f["winner"]) == "red" and f["capital"]
		if not ok_f:
			continue
		var g: Dictionary = _one(sd, "ignore", true)
		var u: Dictionary = _one(sd, "follow", false)
		## marked: the follower's war also reaches round 4 (the later lessons), the one who seals anyway loses
		## Ridge and keeps his capital, and Oren's own brain still plays it (the walk-in, the stop, a win)
		var good: bool = int(f["rounds"]) >= 4 and not g["ridge2"] and g["capital"] and u["walk1"] and u["stopped2"] and str(u["winner"]) == "red" and u["capital"]
		print("STUDY pick %d%s: follower %s | ignorer %s | unstaged %s" % [sd, "  MARKED" if good else "", str(f), str(g), str(u)])


static func _press_on(s: Node) -> void:
	## the player at the table presses on in his own battles (the dial's PRESS ON): as an officer told to hold
	for raw in s.sheet().packets:
		(raw as Types.Packet).stance = "hold"
