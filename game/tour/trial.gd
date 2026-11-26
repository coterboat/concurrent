## The Road's balance bench: each posting fought many times with an AI in the player's seat, through
## the real Session (so a fixed start, a pact or another way to win is played as the game plays it),
## and the medals counted. A tuning instrument, not a test: bronze should be there for a decent
## commander (the veteran's brain) and gold hard for a good one (the general's).
##   godot --headless --path . --script res://game/tour/trial.gd -- posting=open_door n=20 brains=veteran,general
##   posting=all runs the ladder; seed=N moves the seeds; verbose=1 prints every war
##   rivals=hask,oren / map=known24 / length=short try the posting another way (the medals as written)
##   extra=early;capitals:1;lands:6 counts more conditions in the wars won
##   income=you:1,ysolde:-1 tries a handicap (a commander by his id, or "you"; needs the scenario seam)
## It never touches the player's save, wars or Road (the save slot is moved aside first).
extends SceneTree

const Session := preload("res://game/core/session.gd")
const Tour := preload("res://game/tour/tour.gd")
const MapLib := preload("res://engine/map.gd")
const Types := preload("res://engine/types.gd")
const Ai := preload("res://engine/ai.gd")
const Setup := preload("res://engine/setup.gd")

var args := {"posting": "all", "n": "20", "brains": "veteran,general", "seed": "2700", "verbose": "0", "rivals": "", "map": "", "length": "", "extra": "", "income": ""}


func _initialize() -> void:
	var slot := "user://tour_trial_%d.json" % OS.get_process_id()
	Session.SAVE_PATH = slot
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=", true, 1)
		if kv.size() == 2:
			args[kv[0]] = kv[1]
	var ids: Array = []
	if str(args["posting"]) == "all":
		for p in Tour.POSTINGS:
			ids.append(str(p["id"]))
	else:
		ids = Array(str(args["posting"]).split(","))
	for id in ids:
		var p: Dictionary = Tour.posting(str(id))
		if p.is_empty():
			print("trial: no posting '%s'" % id)
			continue
		if not Tour.playable(p):
			print("trial: %s waits on the scenario seam" % id)
			continue
		for brain in str(args["brains"]).split(","):
			_bench(p, str(brain), int(args["n"]), int(args["seed"]), str(args["verbose"]) == "1")
	for f in [slot, slot + ".part"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	quit(0)


func _key(c: Array) -> String:
	return ":".join(PackedStringArray(c.map(func(x): return str(x))))


func _bench(p: Dictionary, brain: String, n: int, seed0: int, verbose: bool) -> void:
	var id: String = str(p["id"])
	var count := {"": 0, "bronze": 0, "silver": 0, "gold": 0}
	var wins := 0
	var rounds := 0
	var conds: Array = [] ## every condition the medals ask, and the extra ones, counted in the wars won
	for term in p["terms"]:
		for c in term["all"]:
			if not conds.has(c) and str(c[0]) != "win":
				conds.append(c)
	for e in str(args["extra"]).split(";", false):
		var c: Array = []
		for bit in e.split(":"):
			c.append(int(bit) if bit.is_valid_int() else bit)
		if not conds.has(c):
			conds.append(c)
	var hits := {}
	var every := {} ## the same conditions over every war, won or lost
	var stuck := 0
	var who := {}
	var lands := 0
	var t0 := Time.get_ticks_msec()
	for i in n:
		var s: Node = play(id, brain, seed0 + i)
		if s.phase != Session.Phase.GAME_OVER:
			stuck += 1
			s.free()
			continue
		var j: Dictionary = Tour.judge(s)
		count[str(j["medal"])] += 1
		who[s.name_of(s.winner)] = int(who.get(s.name_of(s.winner), 0)) + 1
		rounds += int(j["rounds"])
		for c in conds:
			every[_key(c)] = int(every.get(_key(c), 0)) + (1 if Tour._holds(c, s) else 0)
		if str(s.winner) == Tour.YOU:
			wins += 1
			lands += MapLib.player_territory_ids(s.world, Tour.YOU).size()
			for c in conds:
				hits[_key(c)] = int(hits.get(_key(c), 0)) + (1 if Tour._holds(c, s) else 0)
		if verbose:
			print("  seed %d: %s wins in %d rounds, medal '%s', lands %d" % [seed0 + i, s.name_of(s.winner), int(j["rounds"]), str(j["medal"]), MapLib.player_territory_ids(s.world, Tour.YOU).size()])
		s.free()
	var played: int = maxi(1, n - stuck)
	var w: float = maxf(1.0, float(wins))
	var each: Array = []
	for c in conds:
		each.append("%s %d%%" % [_key(c), int(round(100.0 * int(hits.get(_key(c), 0)) / w))])
	print("trial %-17s %-8s n=%d  WIN %3d%%  bronze %3d%% silver %3d%% gold %3d%%  rounds %.1f  %.0f s%s" % [
		id, brain, n, int(round(100.0 * wins / played)),
		int(round(100.0 * int(count["bronze"]) / played)), int(round(100.0 * int(count["silver"]) / played)),
		int(round(100.0 * int(count["gold"]) / played)), float(rounds) / played, float(Time.get_ticks_msec() - t0) / 1000.0,
		"  STUCK %d" % stuck if stuck > 0 else ""])
	print("      in the %d wars won: %s; lands %.1f  ·  winners %s" % [wins, ", ".join(each), lands / w, str(who)])
	var all: Array = []
	for c in conds:
		all.append("%s %d%%" % [_key(c), int(round(100.0 * int(every.get(_key(c), 0)) / played))])
	print("      in all %d wars: %s" % [played, ", ".join(all)])


func play(id: String, brain: String, seed_n: int) -> Node:
	## one posting to its end, an AI brain in the player's seat
	var cfg: Dictionary = Tour.config_for(id, "Trial")
	if str(args["rivals"]) != "":
		var seats: Array = [cfg["seats"][0]]
		var k := 1
		for a in str(args["rivals"]).split(","):
			seats.append({"id": Setup.SEAT_IDS[k], "name": str(Ai.COMMANDERS.get(a, {}).get("name", a)), "kind": "ai", "ai": a, "portrait": a})
			k += 1
		cfg["seats"] = seats
	if str(args["map"]) != "":
		cfg["map"] = "res://maps/%s.json" % args["map"]
	if str(args["length"]) != "":
		cfg["length"] = str(args["length"])
	if str(args["income"]) != "":
		var sc: Dictionary = cfg.get("scenario", {"id": id})
		var inc := {}
		for part in str(args["income"]).split(","):
			var kv: PackedStringArray = part.split(":")
			var who: String = "red" if kv[0] == "you" else ""
			for seat in cfg["seats"]:
				if str(seat.get("ai", "")) == kv[0] and str(seat["kind"]) == "ai":
					who = str(seat["id"])
			if who != "":
				inc[who] = int(kv[1])
		sc["income"] = inc
		cfg["scenario"] = sc
	cfg["seed"] = seed_n
	cfg["seats"][0]["kind"] = "ai"
	cfg["seats"][0]["ai"] = brain
	var s: Node = Session.new()
	s.instant = true
	root.add_child(s)
	s.new_game(cfg)
	var guard := 0
	while s.phase != Session.Phase.GAME_OVER and guard < 400:
		guard += 1
		if s.phase == Session.Phase.CINEMA:
			s.cinema_done()
		elif s.phase == Session.Phase.RECAP:
			s.next_round()
		else:
			break
	return s
