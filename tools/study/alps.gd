## Study (v2.7): is Breckenridge and Vail (alps23) fair, and does its duel last?
## The arena counts wins by brain; this counts them by chair, by who chose first, and by where a
## commander made his capital, with every seat given the same brain, so what's left is the map.
##   $G --headless --path . --script res://tools/study/alps.gd -- seats=2 n=40
##   ... seats=4 brains=general            (one brain for every chair: the map's own fairness)
##   ... seats=2 brains=general,veteran    (rotated round the chairs, as the arena does: the ladder)
## Try the map another way on the same seeds, without a second file:
##   add=a-b,c-d   cut=a-b   pass=a,b   fort=a   plain=a (no traits)   bonus=divide:5,tenmile:3
##   rounds=12 dominate=0.9 each=6 pool=30 pin=camphale pinarmies=6 left=0|1 leftarmies=2 supply=0|1
extends SceneTree

const Types := preload("res://engine/types.gd")
const Autoplay := preload("res://engine/autoplay.gd")
const Setup := preload("res://engine/setup.gd")
const MapLib := preload("res://engine/map.gd")

var held := {} ## this war: region -> {pid: rounds holding all of it}
var flips := {} ## land -> times it changed hands, all wars
var last_owner := {}


func _initialize() -> void:
	var args := {"map": "alps23", "n": "40", "seed": "2700", "seats": "2", "brains": "general", "rules": "23",
		"deal": "draft", "levee": "3", "capitals": "1", "fortune": "1", "lands": "0"}
	for a in OS.get_cmdline_user_args():
		var kv: PackedStringArray = str(a).split("=", true, 1)
		if kv.size() == 2:
			args[kv[0]] = kv[1]
	load("res://engine/combat.gd").line_size = 5
	var n: int = int(args["n"])
	var seat_n: int = int(args["seats"])
	var brains: PackedStringArray = str(args["brains"]).split(",")
	var by_seat := {}
	var by_pick := {}
	var by_home := {} ## the region of the winner's capital
	var homes := {} ## ...and how often each region was anybody's capital
	var by_brain := {}
	var cap_land := {} ## land -> [times a capital, times its commander won]
	var lengths: Array = []
	var early := 0
	var before_last := 0
	var bad := 0
	var walks := 0
	var caps := 0
	var lead_changes := 0
	var comebacks := 0
	var close := 0
	var margin := 0.0
	var region_wars := {} ## region -> [wars someone held it 3+ rounds, wars that someone won]
	var out_early := 0 ## commanders knocked out before the last round (3 and 4 seats: who watches)
	var fp: Array = []
	Autoplay.watch = _watch
	var t0 := Time.get_ticks_msec()
	for i in n:
		var map: Types.MapDef = _map(args)
		var seats: Array = []
		for k in seat_n:
			var b: String = brains[(k + i) % brains.size()]
			seats.append({"id": Setup.SEAT_IDS[k] if k < Setup.SEAT_IDS.size() else "white", "name": b, "ai": b}) ## (v2.8: a sixth chair for the Globe; the engine takes any id)
		held = {}
		last_owner = {}
		var sd: int = int(args["seed"]) + i
		var r: Dictionary = Autoplay.play(map, seats, sd, 0, str(args["deal"]) == "draft")
		if not r["ok"]:
			bad += 1
			print("VIOLATION seed %s: %s" % [sd, " | ".join(r["violations"])])
		var win: String = str(r["winner"])
		by_seat[win] = int(by_seat.get(win, 0)) + 1
		var who: String = str(r["brains"].get(win, "none"))
		by_brain[who] = int(by_brain.get(who, 0)) + 1
		var pids: Array = []
		for s in seats:
			pids.append(str(s["id"]))
		if str(args["deal"]) == "draft":
			var order: Array = Setup.order_roll(sd, pids)["order"]
			var at: int = order.find(win)
			by_pick[at + 1] = int(by_pick.get(at + 1, 0)) + 1
		var players: Dictionary = (r["setup"] as Dictionary).get("players", {})
		for pid in pids:
			var cap: String = str((players.get(pid, {}) as Dictionary).get("capital", ""))
			if cap == "" or map.get_territory(cap) == null:
				continue
			var reg: String = (map.get_territory(cap) as Types.TerritoryDef).region
			homes[reg] = int(homes.get(reg, 0)) + 1
			if not cap_land.has(cap):
				cap_land[cap] = [0, 0]
			cap_land[cap][0] += 1
			if pid == win:
				by_home[reg] = int(by_home.get(reg, 0)) + 1
				cap_land[cap][1] += 1
		var played: int = int(r["roundsPlayed"])
		lengths.append(played)
		if r["early"]:
			early += 1
			if played < Setup.rounds_for(map):
				before_last += 1
		var leaders: Array = []
		for rd in r["rounds"]:
			walks += int(rd.get("vacatePunish", 0))
			caps += int(rd.get("capitalsTaken", 0))
			leaders.append(str(rd.get("leader", "")))
		for k in range(1, leaders.size()):
			if leaders[k] != "" and leaders[k - 1] != "" and leaders[k] != leaders[k - 1]:
				lead_changes += 1
		var mid: int = int(ceil(leaders.size() * 0.6)) - 1
		if leaders.size() >= 3 and mid >= 0 and str(leaders[mid]) != win:
			comebacks += 1
		var fin: Dictionary = (r["rounds"][-1] as Dictionary).get("scores", {}) if not (r["rounds"] as Array).is_empty() else {}
		var sc: Array = fin.values()
		sc.sort()
		if sc.size() >= 2 and not r["early"]:
			var m: float = float(sc[-1]) - float(sc[-2])
			margin += m
			if m <= 3.0:
				close += 1
		## who was out before the end (their last land gone with rounds still to play)
		var hist: Array = r["history"]
		for pid in pids:
			for k in hist.size() - 1:
				if int((hist[k] as Dictionary).get(pid, 0)) == 0:
					out_early += 1
					break
		for reg in held.keys():
			var top := ""
			var top_n := 0
			for pid in (held[reg] as Dictionary).keys():
				if int(held[reg][pid]) > top_n:
					top_n = int(held[reg][pid])
					top = str(pid)
			if top_n >= 3:
				if not region_wars.has(reg):
					region_wars[reg] = [0, 0]
				region_wars[reg][0] += 1
				if top == win:
					region_wars[reg][1] += 1
		fp.append("%s|%s|%s" % [win, played, str(fin)])
	lengths.sort()
	var full: int = n - early
	var m0: Types.MapDef = _map(args)
	print("%s seats=%d brains=%s n=%d seed=%s rules=%s  [%s]" % [args["map"], seat_n, args["brains"], n, args["seed"], args["rules"], _variant(args)])
	print("  fingerprint %s" % "\n".join(fp).md5_text().left(12))
	print("  by chair    %s" % _sorted(by_seat))
	if not by_pick.is_empty():
		print("  by choice   %s  (1 = chose first)" % _sorted(by_pick))
	if brains.size() > 1:
		print("  by brain    %s" % _sorted(by_brain))
	var hs: Array = []
	for reg in homes.keys():
		hs.append("%s %d of %d" % [reg, int(by_home.get(reg, 0)), int(homes[reg])])
	hs.sort()
	print("  by capital  %s  (wars won of wars a capital stood there)" % ", ".join(hs))
	print("  rounds      mean %.1f  median %d  of %d; conquest %d/%d (before the last round %d)" % [_mean(lengths), lengths[n / 2], Setup.rounds_for(m0), early, n, before_last])
	print("  drama       %.1f lead changes a war, %d%% won from behind; on score: margin %.1f, within 3 in %d of %d" % [float(lead_changes) / n, int(100.0 * comebacks / n), margin / maxf(1.0, float(full)), close, full])
	print("  walk-ins    %.1f a war; capitals fallen %.2f a war; knocked out early %.2f commanders a war" % [float(walks) / n, float(caps) / n, float(out_early) / n])
	var rs: Array = []
	for reg in region_wars.keys():
		rs.append("%s %d of %d" % [reg, int(region_wars[reg][1]), int(region_wars[reg][0])])
	rs.sort()
	print("  regions     %s  (its holder for 3+ rounds won)" % ", ".join(rs))
	if str(args["lands"]) == "1":
		var ls: Array = []
		for t in cap_land.keys():
			ls.append("%s %d/%d" % [t, int(cap_land[t][1]), int(cap_land[t][0])])
		ls.sort()
		print("  capitals    %s" % ", ".join(ls))
		var fl: Array = []
		for t in m0.territory_ids():
			fl.append("%s %.1f" % [t, float(flips.get(t, 0)) / n])
		print("  changed hands (a war): %s" % ", ".join(fl))
	print("  violations  %d   (%.0f s)" % [bad, (Time.get_ticks_msec() - t0) / 1000.0])
	quit(0 if bad == 0 else 1)


func _map(args: Dictionary) -> Types.MapDef:
	## the map as a Standard new game has it (session.gd _apply_length), then the variant asked for
	var map: Types.MapDef = Types.MapDef.from_file("res://maps/%s.json" % args["map"])
	map.battle = "volleys"
	map.maneuvers = true
	map.wild_cards = false
	map.scramble = true
	map.dig_cap = 3
	map.rules = int(args["rules"])
	map.fire_line = true
	map.capitals = str(args["capitals"]) == "1"
	map.fortune = str(args["fortune"]) == "1"
	map.levee = int(args["levee"])
	for pair in _list(args, "add"):
		var ab: PackedStringArray = str(pair).split("-")
		map._link(ab[0], ab[1], true)
	for pair in _list(args, "cut"):
		var ab: PackedStringArray = str(pair).split("-")
		map._link(ab[0], ab[1], false)
	for kv in [["pass", "pass"], ["fort", "fort"], ["plain", ""]]:
		for t in _list(args, kv[0]):
			var td: Types.TerritoryDef = map.get_territory(str(t))
			if td == null:
				push_error("no land %s" % t)
				continue
			if kv[1] == "":
				td.traits = PackedStringArray()
			elif not td.has_trait(kv[1]):
				td.traits.append(kv[1])
	for b in _list(args, "bonus"):
		var rv: PackedStringArray = str(b).split(":")
		map.region_bonus[rv[0]] = int(rv[1])
	if args.has("rounds"):
		map.rounds = int(args["rounds"])
	if args.has("dominate"):
		map.dominate = float(args["dominate"])
	if args.has("each"):
		map.deal_each = int(args["each"])
	if args.has("pool"):
		for k in map.pools.keys():
			map.pools[k] = int(args["pool"])
		map.starting_pool = int(args["pool"])
	if args.has("pin"):
		map.pin_neutral = "" if str(args["pin"]) == "none" else str(args["pin"])
	if args.has("pinarmies"):
		map.neutral_armies = int(args["pinarmies"])
	if args.has("left"):
		map.neutral_leftover = str(args["left"]) == "1"
	if args.has("leftarmies"):
		map.neutral_leftover_armies = int(args["leftarmies"])
	if args.has("supply"):
		map.supply = str(args["supply"]) == "1"
	if args.has("passcap"):
		map.pass_cap = int(args["passcap"])
	return map


func _list(args: Dictionary, key: String) -> Array:
	var out: Array = []
	for s in str(args.get(key, "")).split(",", false):
		out.append(s)
	return out


func _variant(args: Dictionary) -> String:
	var bits: Array = []
	for k in ["add", "cut", "pass", "fort", "plain", "bonus", "rounds", "dominate", "each", "pool", "pin", "pinarmies", "left", "leftarmies", "supply", "passcap", "levee", "deal", "capitals", "fortune"]:
		if args.has(k) and not (k in ["levee", "deal", "capitals", "fortune"] and str(args[k]) == {"levee": "3", "deal": "draft", "capitals": "1", "fortune": "1"}[k]):
			bits.append("%s=%s" % [k, args[k]])
	return " ".join(bits) if not bits.is_empty() else "as drawn"


func _sorted(d: Dictionary) -> String:
	var ks: Array = d.keys()
	ks.sort()
	var out: Array = []
	for k in ks:
		out.append("%s %s" % [k, d[k]])
	return ", ".join(out)


func _mean(a: Array) -> float:
	var s := 0.0
	for v in a:
		s += float(v)
	return s / maxf(1.0, float(a.size()))


func _watch(w: Types.World, map: Types.MapDef) -> void:
	for reg in map.region_bonus.keys():
		for pid in MapLib.living_player_ids(w):
			if MapLib.holds_region(w, map, str(pid), str(reg)):
				if not held.has(reg):
					held[reg] = {}
				held[reg][pid] = int(held[reg].get(pid, 0)) + 1
	for t in w.territories.keys():
		var o: String = (w.territories[t] as Types.TerritoryState).owner
		if last_owner.has(t) and str(last_owner[t]) != o:
			flips[t] = int(flips.get(t, 0)) + 1
		last_owner[t] = o
