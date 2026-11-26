## Study (v2.7): how Secret orders go in AI wars, kind by kind: how often each is done, when, and how far
## along the rest get. What the orders' measures (engine/victory.gd MEASURES) are tuned by.
##   $G --headless --path . --script res://tools/study/v27_orders.gd -- map=known24 n=40 seats=general,veteran,recruit,hask
##   (vt=lands:0.3,road:0.12 tries other measures on the same seeds)
extends SceneTree

const Types := preload("res://engine/types.gd")
const Autoplay := preload("res://engine/autoplay.gd")
const Combat := preload("res://engine/combat.gd")
const Victory := preload("res://engine/victory.gd")
const Setup := preload("res://engine/setup.gd")

var _war: Dictionary = {} ## pid -> {kind, of, rounds: [done...]}
var _round := 0


func _initialize() -> void:
	var args := {"map": "known24", "n": "40", "seed": "1000", "seats": "general,veteran,recruit,hask", "victory": "orders"}
	for a in OS.get_cmdline_user_args():
		var kv: PackedStringArray = str(a).split("=", true, 1)
		if kv.size() == 2:
			args[kv[0]] = kv[1]
	if args.has("vt"):
		for pair in str(args["vt"]).split(","):
			var kv2: PackedStringArray = pair.split(":")
			if kv2.size() == 2:
				Victory.tune[kv2[0]] = float(kv2[1])
	var brains: PackedStringArray = str(args["seats"]).split(",")
	var by_kind := {} ## kind -> {dealt, done, at: [round], frac: [end fraction], of: [of]}
	Autoplay.watch = Callable(self, "_watch")
	for i in int(args["n"]):
		var m: Types.MapDef = Types.MapDef.from_file("res://maps/%s.json" % args["map"])
		m.battle = Combat.MODE_VOLLEYS
		m.scramble = true
		m.maneuvers = true
		m.dig_cap = 3
		m.rules = 24
		m.fire_line = true
		m.capitals = true
		m.fortune = true
		m.levee = 3
		m.victory = str(args["victory"])
		Combat.line_size = 5
		var seats: Array = []
		for k in brains.size():
			var b: String = brains[(k + i) % brains.size()]
			seats.append({"id": Setup.SEAT_IDS[k], "name": b, "ai": b})
		_war = {}
		_round = 0
		var r: Dictionary = Autoplay.play(m, seats, int(args["seed"]) + i, 0, true)
		var start: Dictionary = (r["setup"] as Dictionary).get("players", {})
		for pid in start.keys():
			var o: Dictionary = (start[pid] as Dictionary).get("order", {})
			if o.is_empty():
				continue
			var kind: String = str(o.get("kind", ""))
			if not by_kind.has(kind):
				by_kind[kind] = {"dealt": 0, "done": 0, "won": 0, "at": [], "frac": [], "of": [], "swapped": 0}
			var b: Dictionary = by_kind[kind]
			b["dealt"] = int(b["dealt"]) + 1
			var trail: Array = (_war.get(pid, {}) as Dictionary).get("trail", [])
			var of: int = int((_war.get(pid, {}) as Dictionary).get("of", 1))
			(b["of"] as Array).append(of)
			var done_at := -1
			for k in trail.size():
				if bool(trail[k]["complete"]) and done_at < 0:
					done_at = k + 1
				if str(trail[k]["kind"]) != kind:
					b["swapped"] = int(b["swapped"]) + 1
					break
			if done_at > 0 and (trail[done_at - 1] as Dictionary)["kind"] == kind:
				b["done"] = int(b["done"]) + 1
				(b["at"] as Array).append(done_at)
				if str(r["winner"]) == str(pid):
					b["won"] = int(b["won"]) + 1
			if not trail.is_empty():
				var last: Dictionary = trail[-1]
				(b["frac"] as Array).append(float(last["done"]) / float(maxi(1, int(last["of"]))))
	var kinds: Array = by_kind.keys()
	kinds.sort()
	print("map=%s seats=%s n=%s vt=%s" % [args["map"], args["seats"], args["n"], str(args.get("vt", ""))])
	for kind in kinds:
		var b: Dictionary = by_kind[kind]
		var at: Array = b["at"]
		at.sort()
		var fr: Array = b["frac"]
		var mean_fr := 0.0
		for f in fr:
			mean_fr += float(f)
		var ofs: Array = b["of"]
		ofs.sort()
		print("  %-8s dealt %3d  done %3d (%2d%%)  won by it %3d  median round done %s  swapped %d  end progress mean %.0f%%  'of' median %d" % [kind, int(b["dealt"]), int(b["done"]),
			int(100.0 * int(b["done"]) / maxf(1.0, float(b["dealt"]))), int(b["won"]), str(at[at.size() / 2]) if not at.is_empty() else "-", int(b["swapped"]),
			100.0 * mean_fr / maxf(1.0, float(fr.size())), int(ofs[ofs.size() / 2]) if not ofs.is_empty() else 0])
	quit(0)


func _watch(w: Types.World, map: Types.MapDef) -> void:
	for pid in w.players.keys():
		var ps: Types.PlayerState = w.players[pid]
		if ps.order.is_empty():
			continue
		if not _war.has(pid):
			_war[pid] = {"trail": [], "of": int(Victory.progress(w, map, str(pid))["of"])}
		var p: Dictionary = Victory.progress(w, map, str(pid))
		(_war[pid]["trail"] as Array).append({"kind": str(ps.order.get("kind", "")), "done": int(p["done"]), "of": int(p["of"]), "complete": Victory.complete(w, map, str(pid)) and ps.alive})
