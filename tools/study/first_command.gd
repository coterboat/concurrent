## v2.9.3 (the release-candidate run, question 8): why did Captain Oren never attack or march in the Road player's
## Posting I (First Command, the Isthmus)? Two measures, nothing played by hand, nothing changed:
##   kept   the Road player's kept war, round by round: each of Oren's lands beside one of the player's, the most he
##          could send, against how many, his best capture chance there (Combat.capture_rate, his own bar is p_win 0.5),
##          and what his sheet did that round (attacks, marches)
##   plan   Posting I played headless on n seeds with the player taking the advisor's plan every round (his recruits,
##          his orders, his marches): how many of Oren's columns marched, in how many wars, and how many walked out of
##          a land in the regroup (marches between his own lands, not the columns gold asks him to march out)
##   godot --headless --path . --script res://tools/study/first_command.gd -- [n=12] [seed=5000]
extends SceneTree

const Session := preload("res://game/core/session.gd")
const Counsel := preload("res://game/core/counsel.gd")
const Types := preload("res://engine/types.gd")
const MapLib := preload("res://engine/map.gd")
const Combat := preload("res://engine/combat.gd")
const Ai := preload("res://engine/ai.gd")
const Tour := preload("res://game/tour/tour.gd")

const KEPT := "res://wars/20261211T093917-1796982476.json"

var n := 12
var seed0 := 5000


func _initialize() -> void:
	Session.SAVE_PATH = "user://first_command_study_%d.json" % OS.get_process_id()
	var st: Node = root.get_node_or_null("Settings")
	if st != null:
		st.persist = false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("n="):
			n = int(a.trim_prefix("n="))
		elif a.begins_with("seed="):
			seed0 = int(a.trim_prefix("seed="))
	_run.call_deferred()


func _run() -> void:
	_kept()
	_plan()
	quit()


func _odds_line(s: Node, w: Types.World, pid: String) -> Array:
	## [line, best]: each of pid's lands beside an enemy's, the most it could send and its capture chance there
	var out: Array = []
	var best := 0.0
	for a in MapLib.player_territory_ids(w, pid):
		var ta: Types.TerritoryState = w.get_territory(str(a))
		for b in s.map.territory_ids():
			if not s.map.is_adjacent(str(a), str(b)):
				continue
			var tb: Types.TerritoryState = w.get_territory(str(b))
			if tb.owner == pid or tb.owner == Types.UNOCCUPIED:
				continue
			var send: int = maxi(0, ta.armies)
			var p: float = Combat.capture_rate(send, tb.held(), s.map.battle, false) if send > 0 else 0.0
			best = maxf(best, p)
			out.append("%s %d → %s %d (%s): %.0f%%" % [s.hex_name(str(a)), send, s.hex_name(str(b)), tb.held(), tb.owner, p * 100.0])
	return [out, best]


func _kept() -> void:
	var all: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(KEPT))
	print("KEPT the Road player's Posting I (%s), Oren's bar: capture chance %.2f" % [KEPT.get_file(), float(Ai.profile_for("oren").get("p_win", 0))])
	for r in (all["sheets"] as Array).size():
		var d: Dictionary = all.duplicate(true)
		for k in ["sheets", "maneuvers", "hashes"]:
			d[k] = (d[k] as Array).slice(0, r)
		d["winner"] = ""
		var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
		f.store_string(JSON.stringify(d))
		f.close()
		var s: Node = Session.new()
		s.instant = true
		root.add_child(s)
		s.load_save()
		var res: Array = _odds_line(s, s.world, "blue")
		var mine: Array = MapLib.player_territory_ids(s.world, "blue")
		var held: Array = mine.map(func(t): return "%s %d" % [s.hex_name(str(t)), s.world.get_territory(str(t)).held()])
		var sheet: Dictionary = {}
		for raw in (all["sheets"] as Array)[r]:
			if str(raw.get("playerId", "")) == "blue":
				sheet = raw
		var moves: Array = (all["maneuvers"] as Array)[r].get("blue", []) if r < (all["maneuvers"] as Array).size() and typeof((all["maneuvers"] as Array)[r]) == TYPE_DICTIONARY else []
		print("KEPT round %d: Oren holds %s; his chances: %s; best %.0f%%; his sheet: %d attacks, placements %s; regroup marches %d" % [
			r + 1, ", ".join(held), "; ".join(res[0]), float(res[1]) * 100.0, (sheet.get("packets", []) as Array).size(), JSON.stringify(sheet.get("placements", {})), moves.size()])
		s.clear_save()
		s.queue_free()


func _plan() -> void:
	var wars_with := 0
	var columns := 0
	var walkouts := 0 ## his regroup marches
	var player_won := 0
	for i in n:
		var s: Node = Session.new()
		s.instant = true
		root.add_child(s)
		var cfg: Dictionary = Tour.config_for("first_command")
		cfg["seed"] = seed0 + i
		s.new_game(cfg)
		var his := 0
		var out_of := 0
		var guard := 0
		while s.phase != Session.Phase.GAME_OVER and guard < 400:
			guard += 1
			match s.phase:
				Session.Phase.DRAFT:
					if s.is_human(s.draft_turn()):
						s.claim(s.draft_pick_for(s.draft_turn()))
					else:
						s.ai_claim()
				Session.Phase.OPENING:
					s.auto_deploy()
					s.lock()
				Session.Phase.PLANNING:
					Counsel.adopt(s, Counsel.draft(s))
					if s.lock() != "":
						s.auto_deploy()
						s.lock()
				Session.Phase.MANEUVER:
					s.advise_moves()
					s.lock()
				Session.Phase.CINEMA:
					s.cinema_done()
				Session.Phase.RECAP:
					s.next_round()
				_:
					break
		## Oren's columns, from the war's own sheets: every packet of his, and those that left a land with nobody marching home
		for round_sheets in s.rounds_log:
			for raw in round_sheets:
				var sd: Dictionary = raw if typeof(raw) == TYPE_DICTIONARY else (raw as Types.Sheet).to_dict()
				if str(sd.get("playerId", "")) == "blue":
					his += (sd.get("packets", []) as Array).size()
		for mv in s.maneuvers_log:
			if typeof(mv) == TYPE_DICTIONARY:
				out_of += (mv.get("blue", []) as Array).size()
		if his > 0:
			wars_with += 1
		columns += his
		walkouts += out_of
		player_won += 1 if s.winner == "red" else 0
		print("PLAN seed %d: Oren's columns %d, his regroup marches %d, %s won in %d rounds" % [seed0 + i, his, out_of, s.name_of(s.winner) if s.winner != "" else "nobody", s.rounds_log.size()])
		s.clear_save()
		s.queue_free()
	print("PLAN %d wars on the advisor's plan: Oren marched columns in %d (%d columns in all), regroup marches %d; the player won %d" % [n, wars_with, columns, walkouts, player_won])
