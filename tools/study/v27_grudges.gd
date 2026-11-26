## Study (v2.7): do the commanders do what their grudges say? In AI wars, every round a commander holds a
## grudge (engine/story.gd), the share of his attacks aimed at the rival he holds the hottest one against,
## under rules 23 (no grudges in the planning) and 24 (grudges), on the same seeds.
##   $G --headless --path . --script res://tools/study/v27_grudges.gd -- map=known24 n=30
extends SceneTree

const Types := preload("res://engine/types.gd")
const Autoplay := preload("res://engine/autoplay.gd")
const Combat := preload("res://engine/combat.gd")
const Resolve := preload("res://engine/resolve.gd")
const Maneuver := preload("res://engine/maneuver.gd")
const Story := preload("res://engine/story.gd")
const Setup := preload("res://engine/setup.gd")


func _initialize() -> void:
	var args := {"map": "known24", "n": "30", "seed": "1000", "seats": "general,veteran,recruit,hask"}
	for a in OS.get_cmdline_user_args():
		var kv: PackedStringArray = str(a).split("=", true, 1)
		if kv.size() == 2:
			args[kv[0]] = kv[1]
	var brains: PackedStringArray = str(args["seats"]).split(",")
	print("map=%s seats=%s n=%s" % [args["map"], args["seats"], args["n"]])
	for rules in [23, 24]:
		var at_foe := 0 ## attacks at the rival he holds the hottest grudge against
		var at_all := 0 ## every attack he made while holding one
		var bordered := 0 ## ...and the attacks he could have aimed at that rival (a land of his next door)
		var hot_foe := 0 ## the same, when the grudge is hot (a capital taken, a region broken: heat 2.5 and up)
		var hot_all := 0
		var hot_n := 0
		for i in int(args["n"]):
			var m: Types.MapDef = Types.MapDef.from_file("res://maps/%s.json" % args["map"])
			m.battle = Combat.MODE_VOLLEYS
			m.scramble = true
			m.maneuvers = true
			m.dig_cap = 3
			m.rules = rules
			m.fire_line = true
			m.capitals = true
			m.fortune = true
			m.levee = 3
			Combat.line_size = 5
			var seats: Array = []
			for k in brains.size():
				var b: String = brains[(k + i) % brains.size()]
				seats.append({"id": Setup.SEAT_IDS[k], "name": b, "ai": b})
			var seed: int = int(args["seed"]) + i
			var r: Dictionary = Autoplay.play(m, seats, seed, 0, true)
			var w: Types.World = Types.World.from_dict(r["setup"])
			var stories: Array = [[]]
			for k in (r["sheets"] as Array).size():
				var sheets: Array = []
				for dd in r["sheets"][k]:
					sheets.append(Types.Sheet.from_dict(dd))
				for s in sheets:
					var sh: Types.Sheet = s
					var heat: Dictionary = Story.heat_of(stories, sh.player_id)
					var foe := ""
					var hot := 0.0
					for o in heat.keys():
						if float(heat[o]) > hot and w.players.has(o) and (w.players[o] as Types.PlayerState).alive:
							hot = float(heat[o])
							foe = str(o)
					if foe == "" or sh.packets.is_empty():
						continue
					var next_door := false
					for t in w.territories.keys():
						if w.get_territory(t).owner != sh.player_id:
							continue
						for n in m.get_territory(str(t)).adjacent:
							next_door = next_door or w.get_territory(n).owner == foe
					if not next_door:
						continue
					var dests := {}
					for p in sh.packets:
						dests[(p as Types.Packet).to_id] = true
					for d in dests.keys():
						at_all += 1
						if w.get_territory(str(d)).owner == foe:
							at_foe += 1
						if hot >= 2.5:
							hot_all += 1
							if w.get_territory(str(d)).owner == foe:
								hot_foe += 1
					bordered += 1
					if hot >= 2.5:
						hot_n += 1
				var res: Dictionary = Resolve.resolve_round(w, m, sheets, seed)
				stories.append(Story.of_round(w, res["world"], res["events"], m))
				w = res["world"]
				if k < (r["maneuvers"] as Array).size() and not (r["maneuvers"][k] as Dictionary).is_empty():
					Maneuver.apply(w, m, r["maneuvers"][k])
		print("  rules %d: %d sheets by a commander holding a grudge, next door to its rival; %d of %d lands attacked (%.0f%%) were that rival's; when it's hot (%d sheets): %d of %d (%.0f%%)" % [
			rules, bordered, at_foe, at_all, 100.0 * at_foe / maxf(1.0, float(at_all)), hot_n, hot_foe, hot_all, 100.0 * hot_foe / maxf(1.0, float(hot_all))])
	quit(0)
