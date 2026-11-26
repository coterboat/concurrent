## Study (v2.7): how a New War opens. Each side's lands CUT OFF (out of supply) when round 1 begins, on the
## rules a New War gets from the setup screen (Standard: lands claimed in turn), the advisor claiming for the
## human (the "pick for me" a first-time player leans on) and the AI for itself, as Session plays it.
##   godot --headless --path . --script res://tools/study/alps_opening.gd -- maps=alps23,marches18 n=100
##   seats=2 ai=oren,quill,varek deal=draft|random seed=1 preset=standard
extends SceneTree

const Session := preload("res://game/core/session.gd")
const Rules := preload("res://game/core/rules.gd")
const MapLib := preload("res://engine/map.gd")
const Types := preload("res://engine/types.gd")
const Setup := preload("res://engine/setup.gd")


func _initialize() -> void:
	## the fences every entry point that plays a Session puts up (CLAUDE.md): never the player's save slot
	Session.SAVE_PATH = "user://test_savegame.json"
	var st: Node = root.get_node_or_null("Settings")
	if st != null:
		st.set("persist", false)
	var args := {"maps": "alps23", "n": "100", "seats": "2", "ai": "oren,quill,varek", "deal": "draft", "seed": "1", "preset": "standard"}
	for a in OS.get_cmdline_user_args():
		var kv: PackedStringArray = str(a).split("=", true, 1)
		if kv.size() == 2:
			args[kv[0]] = kv[1]
	var n: int = int(args["n"])
	var seat_n: int = int(args["seats"])
	var ais: PackedStringArray = str(args["ai"]).split(",")
	for mid in str(args["maps"]).split(","):
		var path := "res://maps/%s.json" % mid
		var m0: Types.MapDef = Types.MapDef.from_file(path)
		if seat_n < m0.min_players or seat_n > m0.max_players:
			print("%s: not for %d seats" % [mid, seat_n])
			continue
		var cut_by := {} ## seat -> [lands cut off in all, wars with any]
		var lands_by := {} ## seat -> lands held in all
		var hist := {} ## lands cut off (both sides together) -> wars
		var worst := [-1, 0]
		for i in n:
			var s: Node = Session.new()
			s.instant = true
			root.add_child(s)
			var cfg := {"map": path, "seed": int(args["seed"]) + i, "length": "standard", "timer": 0, "tutorial": false, "preset": str(args["preset"])}
			var pre: Dictionary = Rules.PRESETS[str(args["preset"])]
			for k in pre.keys():
				cfg[k] = pre[k]
			cfg["deal"] = str(args["deal"])
			var seats: Array = [{"id": "red", "name": "Dad", "kind": "human", "ai": "", "portrait": "player"}]
			for k in range(1, seat_n):
				var ai: String = ais[(k - 1) % ais.size()]
				seats.append({"id": Setup.SEAT_IDS[k], "name": ai, "kind": "ai", "ai": ai, "portrait": ai})
			cfg["seats"] = seats
			s.new_game(cfg)
			var guard := 0
			while s.drafting() and guard < 400:
				s.ai_claim()
				guard += 1
			var both := 0
			for seat in seats:
				var pid: String = str(seat["id"])
				var own: Array = Array(MapLib.player_territory_ids(s.world, pid))
				var cut: int = own.filter(func(t): return not MapLib.in_supply(s.world, s.map, str(t))).size()
				if not cut_by.has(pid):
					cut_by[pid] = [0, 0]
					lands_by[pid] = 0
				cut_by[pid][0] += cut
				cut_by[pid][1] += 1 if cut > 0 else 0
				lands_by[pid] += own.size()
				both += cut
			hist[both] = int(hist.get(both, 0)) + 1
			if both > int(worst[0]):
				worst = [both, int(cfg["seed"])]
			s.free()
		var parts: Array = []
		for pid in cut_by.keys():
			parts.append("%s %.2f of %.1f lands cut off a war (any in %d of %d)" % [pid, float(cut_by[pid][0]) / n, float(lands_by[pid]) / n, int(cut_by[pid][1]), n])
		var hs: Array = []
		var keys: Array = hist.keys()
		keys.sort()
		for k in keys:
			hs.append("%d:%d" % [k, int(hist[k])])
		print("OPENING %s seats=%d deal=%s supply=%s n=%d: %s; both sides together %s (wars); the most %d (seed %d)" % [mid, seat_n,
			str(args["deal"]), str(m0.supply), n, "; ".join(parts), " ".join(hs), int(worst[0]), int(worst[1])])
	quit(0)
