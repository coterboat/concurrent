## Study (v2.9g): how often the Gazette prints. AI wars through the session, as a table plays them (weather on): for
## every round, which kinds of moment it had and which one the page printed. What the Gazette's bar is set by.
##   $G --headless --path . --script res://tools/study/gazette_rate.gd -- map=known24 n=20 length=standard seats=4
extends SceneTree

const Session := preload("res://game/core/session.gd")
const Gazette := preload("res://game/core/gazette.gd")
const WarRecords := preload("res://game/core/war_records.gd")

const AIS := ["general", "varek", "hask", "oren", "veteran", "recruit"]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var args := {"map": "known24", "n": "20", "seed": "2900", "length": "standard", "seats": "4", "victory": "domination"}
	for a in OS.get_cmdline_user_args():
		var kv: PackedStringArray = a.split("=")
		if kv.size() == 2:
			args[kv[0]] = kv[1]
	Session.SAVE_PATH = "user://study_gazette_%d.json" % OS.get_process_id()
	WarRecords.enabled = false
	var st: Node = root.get_node_or_null("Settings")
	if st != null:
		st.set("persist", false)
	var rounds := 0
	var printed := 0
	var had := {}
	var top := {}
	var per_war: Array = []
	for i in int(args["n"]):
		var seats: Array = []
		for k in int(args["seats"]):
			seats.append({"id": ["red", "blue", "green", "gold", "white", "black"][k], "name": "C%d" % k, "kind": "ai", "ai": AIS[k % AIS.size()]})
		var s: Node = Session.new()
		s.instant = true
		root.add_child(s)
		s.new_game({"map": "res://maps/%s.json" % args["map"], "seed": int(args["seed"]) + i, "length": args["length"], "victory": args["victory"], "weather": true, "deal": "draft", "capitals": true, "seats": seats})
		var guard := 0
		var war_pages := 0
		var war_rounds := 0
		while s.phase != Session.Phase.GAME_OVER and guard < 400:
			guard += 1
			match s.phase:
				Session.Phase.OPENING, Session.Phase.PLANNING:
					s.auto_deploy()
					s.lock()
				Session.Phase.MANEUVER:
					s.advise_moves()
					s.lock()
				Session.Phase.CINEMA:
					s.cinema_done()
				Session.Phase.RECAP:
					rounds += 1
					war_rounds += 1
					var storms: Array = Gazette.storms_of(s.map, s.pre_world, s.events)
					var seen := {}
					var table := func(p): return str(p) == "red" ## the study's table: the first seat, as if a player sat there
					for m in Gazette.moments(s.history[-1].get("story", []), storms):
						seen[str(m["kind"])] = true ## (every moment of its kind, before the table's and the spacing's rules)
					for k in seen.keys():
						had[k] = int(had.get(k, 0)) + 1
					var p: Dictionary = Gazette.front_page(s, table)
					if not p.is_empty():
						printed += 1
						war_pages += 1
						top[str(p["kind"])] = int(top.get(str(p["kind"]), 0)) + 1
					s.next_round()
				Session.Phase.DRAFT:
					s.ai_claim()
				_:
					break
		per_war.append("%d/%d" % [war_pages, war_rounds])
		s.free()
	print("gazette: %s n=%s length=%s seats=%s: %d rounds, %d printed (%.0f%%)" % [args["map"], args["n"], args["length"], args["seats"], rounds, printed, 100.0 * printed / maxf(1.0, rounds)])
	var kinds: Array = Gazette.RANK.keys()
	for k in kinds:
		print("  %-13s happened in %4.0f%% of rounds, printed %d" % [k, 100.0 * int(had.get(k, 0)) / maxf(1.0, rounds), int(top.get(k, 0))])
	print("  pages a war: " + " ".join(per_war))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Session.SAVE_PATH))
	quit(0)
