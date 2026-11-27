## v2.7 (rules 24): the war around the war, the rules' side of it (docs/V27_PLAN.md, docs/v27/rules.md).
## The seams the other lanes build on: a posting's fixed start, its handicap and its length; how the war
## was won; the war's story kept round by round, and the feuds read off it. Then the two new ways to
## win, and commanders who pursue them and hold their grudges. A war for domination resolves under
## rules 24 exactly as it did under 23, and the wars played before v2.7 end on the worlds they always did.
extends RefCounted

const Types := preload("res://engine/types.gd")
const H := preload("res://tests/harness.gd")
const Combat := preload("res://engine/combat.gd")
const Resolve := preload("res://engine/resolve.gd")
const MapLib := preload("res://engine/map.gd")
const Income := preload("res://engine/income.gd")
const Setup := preload("res://engine/setup.gd")
const Hash := preload("res://engine/hash.gd")
const Bot := preload("res://engine/bot.gd")
const Autoplay := preload("res://engine/autoplay.gd")
const Maneuver := preload("res://engine/maneuver.gd")
const Story := preload("res://engine/story.gd")
const Victory := preload("res://engine/victory.gd")
const Rules := preload("res://game/core/rules.gd")
const Rng := preload("res://engine/rng.gd")
const ViewEvents := preload("res://game/view_events.gd")
const Session := preload("res://game/core/session.gd")

## rules 23 wars as v2.6.1 played them (tools/study/v27_golden.gd on 36549ea, before any of v2.7): the
## map, the seed, the seats, the world it ends on. An old save replays differently the day one moves.
const GOLDEN := [["known24", 71, 5, "13f4e8f0"], ["ring26", 72, 4, "77fe6b2e"], ["marches18", 75, 2, "b911896e"]]
const BRAINS := ["general", "quill", "hask", "imre", "veteran"]
const IDS := ["red", "blue", "green", "gold", "purple"]

var _save_was := ""


func run(report: Callable, tree: SceneTree) -> void:
	## (user:// is shared by every checkout on the machine: a save path of this run's own)
	_save_was = Session.SAVE_PATH
	Session.SAVE_PATH = "user://test_v27_save_%d.json" % OS.get_process_id()
	_old_wars(report)
	_story(report)
	_feuds(report)
	_scenario(report, tree)
	_scenario_replays(report, tree)
	_script(report, tree)
	_victory_key(report, tree)
	_outcome(report, tree)
	_crowns(report)
	_crowns_final(report)
	_deal(report)
	_order_claims(report)
	_reckoning(report)
	_reckoning_takers(report)
	_four_fifths_first(report)
	_standing_claim_first(report)
	_mode_wars(report)
	_mode_sessions(report, tree)
	_table_rule(report)
	_grudges(report, tree)
	_pacts(report, tree)
	_capital_claims(report, tree)
	_capital_at_deployment(report, tree)
	Session.new().clear_save()
	Session.SAVE_PATH = _save_was
	Combat.use_rules(null)


# ---------------------------------------------------------------- helpers

func _conserved(before: Types.World, result: Dictionary) -> bool:
	var evs: Array = result["events"]
	return MapLib.sum_armies(result["world"]) == MapLib.sum_armies(before) + Bot._placed_added(evs) + Bot._entrenched_added(evs) - Bot._combat_deaths(evs)


func _view_agrees(before: Types.World, result: Dictionary) -> bool:
	var seen: Types.World = ViewEvents.apply_through(before, result["events"], (result["events"] as Array).size() - 1)
	var real: Types.World = result["world"]
	for t in real.territories.keys():
		var a: Types.TerritoryState = real.get_territory(t)
		var b: Types.TerritoryState = seen.get_territory(t)
		if a.owner != b.owner or a.armies != b.armies or a.garrison != b.garrison:
			return false
	for pid in real.players.keys():
		if (real.players[pid] as Types.PlayerState).capital != (seen.players[pid] as Types.PlayerState).capital:
			return false
	return true


func _war_map(id: String, rules: int, victory: String = "domination") -> Types.MapDef:
	var m: Types.MapDef = Types.MapDef.from_file("res://maps/%s.json" % id)
	m.battle = Combat.MODE_VOLLEYS
	m.scramble = true
	m.maneuvers = true
	m.dig_cap = 3
	m.rules = rules
	m.fire_line = true
	m.capitals = true
	m.fortune = true
	m.levee = 3
	m.victory = victory
	return m


func _seats(n: int) -> Array:
	var out: Array = []
	for k in n:
		out.append({"id": IDS[k], "name": BRAINS[k], "ai": BRAINS[k]})
	return out


func _knife(rules: int = 24) -> Types.MapDef:
	var m: Types.MapDef = H.knife7()
	m.battle = Combat.MODE_VOLLEYS
	m.scramble = true
	m.dig_cap = 3
	m.rules = rules
	m.fire_line = true
	m.wild_cards = false
	m.capitals = true
	m.fortune = false
	return m


func _session(tree: SceneTree, config: Dictionary) -> Node:
	var s: Node = Session.new()
	s.instant = true
	tree.root.add_child(s)
	s.new_game(config)
	return s


func _play_on(s: Node, rounds: int = 99) -> void:
	## an all-AI war plays itself: step it through `rounds` more resolved rounds, or to its end
	var want: int = s.rounds_log.size() + rounds
	var guard := 0
	while s.phase != Session.Phase.GAME_OVER and guard < 400:
		guard += 1
		if s.phase == Session.Phase.CINEMA:
			s.cinema_done()
		elif s.phase == Session.Phase.RECAP:
			if s.rounds_log.size() >= want:
				return
			s.next_round()
		else:
			return


# ---------------------------------------------------------------- the wars played before v2.7

func _old_wars(report: Callable) -> void:
	for g in GOLDEN:
		var m: Types.MapDef = _war_map(str(g[0]), 23)
		var r: Dictionary = Autoplay.play(m, _seats(int(g[2])), int(g[1]), 0, true)
		report.call(r["ok"] and str(Hash.world_hash(r["world"])) == str(g[3]),
			"rules 23 untouched: the %s war on seed %d, %d commanders, ends on the world it did in v2.6.1 (%s, want %s)" % [g[0], int(g[1]), int(g[2]), str(Hash.world_hash(r["world"])), g[3]])
		## and the same orders under rules 24, played for domination, give the same war round for round:
		## a Standard war from New Game resolves as v2.6 did
		var m24: Types.MapDef = _war_map(str(g[0]), 24)
		var w: Types.World = Types.World.from_dict(r["setup"])
		var same := true
		var books := true
		for k in (r["sheets"] as Array).size():
			var sheets: Array = []
			for dd in r["sheets"][k]:
				sheets.append(Types.Sheet.from_dict(dd))
			var res: Dictionary = Resolve.resolve_round(w, m24, sheets, int(g[1]))
			books = books and _conserved(w, res) and _view_agrees(w, res)
			w = res["world"]
			if k < (r["maneuvers"] as Array).size() and not (r["maneuvers"][k] as Dictionary).is_empty():
				Maneuver.apply(w, m24, r["maneuvers"][k])
			same = same and Hash.world_hash(w) == str(r["hashes"][k])
		var r24: Dictionary = Autoplay.play(_war_map(str(g[0]), 24), _seats(int(g[2])), int(g[1]), 0, true)
		report.call(r24["ok"] and str(Hash.world_hash(r24["world"])) == str(g[3]),
			"rules 24, for points, played by the commanders themselves (their claims, their plans): the %s war ends on its v2.6 world (%s)" % [g[0], str(Hash.world_hash(r24["world"]))])
		report.call(same and books and Hash.world_hash(w) == str(g[3]),
			"rules 24, for domination: the same orders give the %s war the same world every round (%d rounds), conserved, the report agreeing" % [g[0], (r["sheets"] as Array).size()])


# ---------------------------------------------------------------- the story, and the feuds

func _story_world(m: Types.MapDef) -> Types.World:
	## red holds the north shore whole (its capital on the ridge) and leads; blue has the gate and two of the south
	var w: Types.World = H.paint(m, {"beacon": ["red", 2], "ridge": ["red", 3], "mill": ["red", 2],
		"gate": ["blue", 14], "harbor": ["blue", 2], "docks": ["blue", 2]})
	(w.players["red"] as Types.PlayerState).capital = "ridge"
	(w.players["blue"] as Types.PlayerState).capital = "harbor"
	return w


func _kinds(facts: Array) -> Array:
	var out: Array = []
	for f in facts:
		out.append(str(f["kind"]))
	return out


func _fact(facts: Array, kind: String) -> Dictionary:
	for f in facts:
		if str(f["kind"]) == kind:
			return f
	return {}


func _story(report: Callable) -> void:
	var m: Types.MapDef = _knife()
	## blue storms the ridge with twelve: a land taken, a region broken, a capital fallen, the lead changing hands
	var facts: Array = []
	var took := false
	for seed in range(1, 12):
		var w: Types.World = _story_world(m)
		var res: Dictionary = H.resolve(w, m, [H.sheet("red"), H.sheet("blue", [H.pkt("gate", "ridge", 12)])], seed)
		if H.owner_of(res["world"], "ridge") == "blue":
			facts = Story.of_round(w, res["world"], res["events"], m)
			took = true
			break
	var t: Dictionary = _fact(facts, "took")
	var c: Dictionary = _fact(facts, "capital")
	var l: Dictionary = _fact(facts, "lead")
	report.call(took and str(t.get("by", "")) == "blue" and str(t.get("from", "")) == "red" and str(t.get("land", "")) == "ridge" and str(t.get("region", "")) == "northshore",
		"the story: blue took the ridge from red, and the fact says it broke the north shore red held whole (%s)" % str(t))
	report.call(str(c.get("by", "")) == "blue" and str(c.get("from", "")) == "red" and str(c.get("land", "")) == "ridge",
		"the story: red's capital fell to blue (%s)" % str(c))
	report.call(str(l.get("by", "")) == "blue" and str(l.get("from", "")) == "red" and _kinds(facts).find("took") < _kinds(facts).find("lead"),
		"the story: the lead passed from red to blue, told after the battles that did it (%s)" % str(_kinds(facts)))
	## a walk-in, a region won, a commander put out
	var w2: Types.World = H.paint(m, {"ridge": ["red", 9], "beacon": ["red", 1], "gate": ["blue", 4], "harbor": ["blue", 3], "docks": ["blue", 7], "quarry": ["green", 1]})
	var res2: Dictionary = {}
	var ok2 := false
	for seed in range(1, 30):
		res2 = H.resolve(w2, m, [H.sheet("red", [H.pkt("ridge", "gate", 8)]), H.sheet("blue", [H.pkt("gate", "quarry", 3), H.pkt("docks", "quarry", 6)]), H.sheet("green")], seed)
		if H.owner_of(res2["world"], "gate") == "red" and H.owner_of(res2["world"], "quarry") == "blue":
			ok2 = true
			break
	var f2: Array = Story.of_round(w2, res2["world"], res2["events"], m)
	var wi: Dictionary = _fact(f2, "walkin")
	var out: Dictionary = _fact(f2, "out")
	var reg: Dictionary = _fact(f2, "region")
	report.call(ok2 and str(wi.get("by", "")) == "red" and str(wi.get("from", "")) == "blue" and str(wi.get("land", "")) == "gate",
		"the story: red walked into the gate blue had marched out of (%s)" % str(wi))
	report.call(str(out.get("from", "")) == "green" and str(out.get("by", "")) == "blue" and str(out.get("land", "")) == "quarry",
		"the story: green was put out, by blue, at the quarry (%s)" % str(out))
	report.call(str(reg.get("by", "")) == "blue" and str(reg.get("region", "")) == "southshore" and int(reg.get("n", 0)) == 2,
		"the story: blue won the south shore, worth 2 (%s)" % str(reg))
	## battles against the odds, read off the report alone
	var w3: Types.World = H.paint(m, {"ridge": ["red", 9], "gate": ["blue", 6]})
	var long_shot := {"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "blue", "to": "gate", "attackerSize": 2, "defenderSize": 6, "attackerWon": true}
	var stood := {"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "blue", "to": "gate", "attackerSize": 9, "defenderSize": 2, "attackerWon": false}
	var even := {"kind": Types.EVENT_INVASION, "attackerId": "red", "defenderId": "blue", "to": "gate", "attackerSize": 5, "defenderSize": 5, "attackerWon": true}
	var f3: Array = Story.of_round(w3, w3, [long_shot, stood, even], m)
	report.call(_kinds(f3) == ["upset", "held"] and str(f3[0]["by"]) == "red" and str(f3[1]["by"]) == "blue" and str(f3[1]["from"]) == "red",
		"the story: two against six that won is an upset, two that held against nine is a stand, an even fight is neither (%s)" % str(_kinds(f3)))
	## a quiet round has no story
	var w4: Types.World = _story_world(m)
	var res4: Dictionary = H.resolve(w4, m, [H.sheet("red"), H.sheet("blue")], 3)
	report.call(Story.of_round(w4, res4["world"], res4["events"], m).is_empty(), "the story: a round where nobody marched has nothing to tell")


func _feuds(report: Callable) -> void:
	var fall := [{"kind": "took", "by": "blue", "from": "red", "land": "ridge", "n": 9, "region": "northshore"}, {"kind": "capital", "by": "blue", "from": "red", "land": "ridge"},
		{"kind": "lead", "by": "blue", "from": "red", "n": 5}]
	var slight := [{"kind": "took", "by": "green", "from": "red", "land": "mill", "n": 2}, {"kind": "held", "by": "blue", "from": "green", "land": "gate", "n": 8},
		{"kind": "took", "by": "red", "from": "neutral", "land": "quarry", "n": 1}]
	var fe: Array = Story.feuds([[], fall, slight])
	var first: Dictionary = fe[0] if not fe.is_empty() else {}
	## the capital 4, the land 1, the region it broke 1: six, a round ago (a fifth cooler): 4.8
	report.call(str(first.get("a", "")) == "red" and str(first.get("b", "")) == "blue" and is_equal_approx(float(first.get("heat", 0.0)), 6.0 * Story.COOL),
		"feuds: red's hottest grudge is against blue, who took his capital and broke his region (heat %.2f, a round old)" % float(first.get("heat", 0.0)))
	var pairs: Array = []
	for f in fe:
		pairs.append("%s>%s" % [f["a"], f["b"]])
	report.call(pairs == ["red>blue", "red>green", "blue>green"],
		"feuds: the hottest first; a land taken smarts more than an assault seen off; nobody feuds with the neutral (%s)" % str(pairs))
	report.call(((first.get("why", []) as Array).size() == 2) and int(first["why"][0].get("round", -1)) == 1,
		"feuds: a feud carries its reasons, each with its round (%s)" % str(first.get("why", [])))
	var later: Array = Story.feuds([[], fall, slight, [], []])
	report.call(is_equal_approx(float(later[0]["heat"]), 6.0 * pow(Story.COOL, 3.0)), "feuds: a hurt cools by a fifth a round (%.2f after three)" % float(later[0]["heat"]))
	report.call(Story.feuds([[], fall, slight], ["red", "green"]).size() == 1 and is_equal_approx(float(Story.heat_of([[], fall, slight], "red").get("blue", 0.0)), 4.8),
		"feuds: only between commanders still in the war; a commander's own grudges are the numbers his planning leans on")


# ---------------------------------------------------------------- a posting: the fixed start, the handicap, the length

func _posting(human: bool = false) -> Dictionary:
	return {"map": "res://maps/knife7.json", "seed": 2727, "timer": 0, "seats": [
			{"id": "red", "name": "You", "kind": "human", "ai": ""} if human else {"id": "red", "name": "Varek", "kind": "ai", "ai": "varek"},
			{"id": "blue", "name": "Hask", "kind": "ai", "ai": "hask"}],
		"tour": {"posting": "the_gate"},
		"scenario": {"id": "the_gate", "rounds": 4, "income": {"red": 2, "blue": -1},
			"start": {"lands": {"beacon": {"owner": "red", "armies": 2}, "ridge": {"owner": "red", "armies": 4, "garrison": 1}, "mill": {"owner": "red", "armies": 2},
				"gate": {"owner": "neutral", "armies": 5}, "harbor": {"owner": "blue", "armies": 3}, "docks": {"owner": "blue", "armies": 5, "garrison": 2}},
				"capitals": {"red": "ridge", "blue": "docks"}}}}


func _scenario(report: Callable, tree: SceneTree) -> void:
	var s: Node = _session(tree, _posting(true))
	var w: Types.World = s.world
	report.call(s.phase == Session.Phase.PLANNING and s.plan_step == "reinforce" and w.round == 1 and s.rounds_log.is_empty() and s.draft.is_empty() and s.opening.is_empty(),
		"a posting opens on round 1's reinforcements: no deal, no claiming, no deployment (phase %d, round %d)" % [s.phase, w.round])
	var ridge: Types.TerritoryState = w.get_territory("ridge")
	report.call(ridge.owner == "red" and ridge.armies == 4 and ridge.garrison == 1 and w.get_territory("gate").owner == "neutral" and w.get_territory("gate").armies == 5
		and w.get_territory("quarry").owner == Types.UNOCCUPIED and w.get_territory("docks").garrison == 2,
		"the board is as the posting drew it: the ridge red's with 4 and 1 dug in, the gate neutral with 5, the quarry nobody's")
	report.call(MapLib.capital_of(w, s.map, "red") == "ridge" and MapLib.capital_of(w, s.map, "blue") == "docks" and (w.players["red"] as Types.PlayerState).fortune == 1,
		"the crowns stand where the posting put them, and every commander starts with Fortune's one favour")
	var plain: Types.MapDef = _knife()
	plain.capitals = s.map.capitals
	plain.levee = s.map.levee
	var base_red: int = Income.income_of(w, plain, "red")
	var base_blue: int = Income.income_of(w, plain, "blue")
	report.call(Income.income_of(w, s.map, "red") == base_red + 2 and Income.income_of(w, s.map, "blue") == base_blue - 1 and s.income_total() == base_red + 2,
		"the handicap, either way: red recruits %d (2 more), blue %d (1 fewer)" % [Income.income_of(w, s.map, "red"), Income.income_of(w, s.map, "blue")])
	plain.income_mod = {"blue": -40}
	report.call(Income.income_of(w, plain, "blue") == 1 and Income.income_of(w, plain, "red") == base_red, "a handicap never leaves a commander without a recruit, and touches only its own seat")
	report.call(s.rounds_total() == 4 and s.map.rounds == 4, "the posting's length stands in place of the war's (%d rounds)" % s.rounds_total())
	var h0: Dictionary = s.history[0]
	report.call(s.history.size() == 1 and str(h0["own"]["ridge"]) == "red" and str(h0["own"]["quarry"]) == "" and str(h0["own"]["gate"]) == "neutral" and (h0["story"] as Array).is_empty(),
		"history starts with who holds every land, and no story yet")
	report.call(s.outcome().is_empty() and s.orders_of("red").is_empty() and s.feuds().is_empty(), "before a shot is fired: no outcome, no orders in a war for domination, no feuds")
	## the human seals round 1 and the war goes on as any other
	s.auto_deploy()
	var err: String = s.lock()
	report.call(err == "" and s.rounds_log.size() == 1 and s.history.size() == 2 and (s.history[1] as Dictionary).has("story") and (s.history[1]["own"] as Dictionary).size() == 7,
		"round 1 seals and resolves; history keeps who holds what and the round's story (%s)" % err)
	s.queue_free()
	## a posting with capitals off has none, whatever it names
	var cfg: Dictionary = _posting()
	cfg["capitals"] = false
	var s2: Node = _session(tree, cfg)
	report.call((s2.world.players["red"] as Types.PlayerState).capital == "", "a posting played without capitals founds none")
	s2.queue_free()


func _scenario_replays(report: Callable, tree: SceneTree) -> void:
	## the posting played straight through, by its commanders
	var a: Node = _session(tree, _posting())
	_play_on(a)
	var whole: Array = a.hashes.duplicate()
	var story_a: Array = a.stories()
	var won: String = a.winner
	report.call(a.phase == Session.Phase.GAME_OVER and whole.size() >= 1 and whole.size() <= 4 and won != "",
		"a posting plays to its end inside its own length (%d rounds, %s wins)" % [whole.size(), won])
	a.queue_free()
	## the same posting, saved after two rounds and picked up by a fresh session
	var b: Node = _session(tree, _posting())
	_play_on(b, 2)
	var at: int = b.rounds_log.size()
	b.queue_free()
	var saved: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Session.SAVE_PATH))
	var c: Node = Session.new()
	c.instant = true
	tree.root.add_child(c)
	var loaded: bool = c.load_save() if at < whole.size() else false
	## (with nobody at the table to wait for, a loaded war of AI commanders goes straight on to its next round)
	report.call(loaded and (saved["hashes"] as Array).size() == at and c.hashes.slice(0, at) == saved["hashes"] and c.hashes.slice(0, at) == whole.slice(0, at),
		"a posting saved after %d rounds replays to its hashes" % at)
	report.call(loaded and c.rounds_total() == 4 and int(c.map.income_mod.get("red", 0)) == 2 and int(c.map.income_mod.get("blue", 0)) == -1
		and str((c.config.get("tour", {}) as Dictionary).get("posting", "")) == "the_gate" and str(c.scenario().get("id", "")) == "the_gate",
		"picked up, it is still the posting: its length, its handicap, its id, and the tour's own key untouched")
	report.call(loaded and c.history.size() >= at + 1 and c.stories().slice(0, at + 1) == story_a.slice(0, at + 1) and (c.history[at]["own"] as Dictionary).size() == 7,
		"history is rebuilt by the replay: who held what, and the story, round for round")
	_play_on(c)
	report.call(loaded and c.hashes == whole and c.winner == won, "and played on, it ends on the same world as the war that was never interrupted (%d rounds)" % c.hashes.size())
	c.queue_free()


func _script(report: Callable, tree: SceneTree) -> void:
	## a lesson stages blue's first round: two recruits on the docks, the harbor stripped to its last man
	## against the gate, everyone on the docks at the empty quarry; and two orders that can't be made legal
	var cfg: Dictionary = _posting(true)
	cfg["scenario"]["script"] = {"1": {
		"blue": {"place": {"docks": 2, "beacon": 3}, "attacks": [{"from": "harbor", "to": "gate"}, {"from": "docks", "to": "quarry", "n": 99},
			{"from": "beacon", "to": "ridge", "n": 2}, {"from": "harbor", "to": "docks", "n": 1}]},
		"red": {"place": {"mill": 9}}}}
	var s: Node = _session(tree, cfg)
	report.call(s.staged_for("red").is_empty() and not s.staged_for("blue").is_empty(), "a staged round is for AI seats only: the human's seat stays the human's")
	s.auto_deploy()
	s.lock()
	var blue: Dictionary = {}
	for d in s.rounds_log[0]:
		if str(d["playerId"]) == "blue":
			blue = d
	var pk: Array = blue.get("packets", [])
	var got: Array = []
	for p in pk:
		got.append("%s>%s %d" % [p["from"], p["to"], int(p["strength"])])
	report.call(blue.get("placements", {}) == {"docks": 2} and got == ["harbor>gate 2", "docks>quarry 7"],
		"blue seals the staged sheet: 2 on the docks (none on a land not his), the harbor down to its last man, all 7 from the docks; the orders that can't go are dropped (%s %s)" % [str(blue.get("placements", {})), str(got)])
	var h1: String = str(s.hashes[0])
	s.save()
	s.queue_free()
	var c: Node = Session.new()
	c.instant = true
	tree.root.add_child(c)
	report.call(c.load_save() and str(c.hashes[0]) == h1, "the staged round is saved like any sheet and replays to its hash")
	report.call(c.staged_for("blue").is_empty() and c.world.round == 2, "round 2 is unstaged: blue plans his own")
	c.queue_free()


# ---------------------------------------------------------------- the way to win is the table's, and saved

func _victory_key(report: Callable, tree: SceneTree) -> void:
	var base := {"map": "res://maps/knife7.json", "seed": 27, "length": "short", "deal": "random", "seats": [
		{"id": "red", "name": "Varek", "kind": "ai", "ai": "varek"}, {"id": "blue", "name": "Oren", "kind": "ai", "ai": "oren"}]}
	var s: Node = _session(tree, base)
	report.call(s.map.rules >= 24 and s.map.victory == "domination" and str(s.config["victory"]) == "domination" and s.scenario().is_empty() and s.map.income_mod.is_empty(),
		"a new game plays rules 24 or later, for domination unless the table says otherwise, and is no posting (rules %d, %s)" % [s.map.rules, s.map.victory])
	s.save()
	## a save from before v2.7 has no such key: it was a war for domination
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Session.SAVE_PATH))
	(d["config"] as Dictionary).erase("victory")
	d["config"]["rules"] = 23
	var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	s.queue_free()
	var old: Node = Session.new()
	old.instant = true
	tree.root.add_child(old)
	report.call(old.load_save() and old.map.victory == "domination" and old.map.rules == 23, "a save from before v2.7 loads as a war for domination under its own rules")
	old.queue_free()
	for v in ["capitals", "orders"]:
		var cfg: Dictionary = base.duplicate(true)
		cfg["victory"] = v
		var s2: Node = _session(tree, cfg)
		s2.save()
		var kept: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Session.SAVE_PATH))
		s2.queue_free()
		var s3: Node = Session.new()
		s3.instant = true
		tree.root.add_child(s3)
		report.call(s3.load_save() and s3.map.victory == v and str(kept["config"]["victory"]) == v, "victory \"%s\" is taken, saved with the war and loaded with it" % v)
		s3.queue_free()


func _outcome(report: Callable, tree: SceneTree) -> void:
	## how a war for domination ended, told from how it stands: the last one standing, a share of the map, or points
	var seen := {}
	var right := true
	var wars := 0
	for seed in range(40, 52):
		var s: Node = _session(tree, {"map": "res://maps/knife7.json", "seed": seed, "length": "standard", "deal": "random", "seats": [
			{"id": "red", "name": "Hask", "kind": "ai", "ai": "hask"}, {"id": "blue", "name": "Oren", "kind": "ai", "ai": "oren"}, {"id": "green", "name": "Quill", "kind": "ai", "ai": "quill"}]})
		var mid: Dictionary = s.outcome()
		_play_on(s)
		var o: Dictionary = s.outcome()
		var how: String = str(o.get("how", ""))
		var living: int = MapLib.living_player_ids(s.world).size()
		var want: String = "conquest" if living <= 1 else ("domination" if s.early else "points")
		var d: Dictionary = o.get("detail", {})
		if not mid.is_empty() or how != want or str(o.get("winner", "")) != s.winner or int(d.get("round", 0)) != s.rounds_log.size() or not (d.get("scores", {}) as Dictionary).has("red"):
			right = false
		if how == "points" and int(d.get("margin", -99)) != int(d["scores"][s.winner]) - _next_best(d["scores"], s.winner):
			right = false
		if how == "domination" and int(d.get("lands", 0)) < int(d.get("need", 99)):
			right = false
		seen[how] = int(seen.get(how, 0)) + 1
		wars += 1
		s.queue_free()
	report.call(right and seen.size() >= 2, "outcome(): empty while the war is fought, then the winner and how: %s in %d wars on the Isthmus" % [str(seen), wars])


# ---------------------------------------------------------------- a Capital war

func _crown_map(victory: String = "capitals", rules: int = 24) -> Types.MapDef:
	var m: Types.MapDef = _knife(rules)
	m.victory = victory
	return m


func _duel() -> Types.World:
	## red: the north shore and the gate, capital on the ridge; blue: the south shore, capital on the docks (one man)
	var m: Types.MapDef = _crown_map()
	var w: Types.World = H.paint(m, {"beacon": ["red", 2], "ridge": ["red", 3], "mill": ["red", 2], "gate": ["red", 14],
		"harbor": ["blue", 2], "docks": ["blue", 1], "quarry": ["blue", 2]})
	(w.players["red"] as Types.PlayerState).capital = "ridge"
	(w.players["blue"] as Types.PlayerState).capital = "docks"
	return w


func _take_docks(m: Types.MapDef, w: Types.World) -> Dictionary:
	for seed in range(1, 40):
		var res: Dictionary = H.resolve(w, m, [H.sheet("red", [H.pkt("gate", "docks", 12)]), H.sheet("blue")], seed)
		if H.owner_of(res["world"], "docks") == "red":
			return res
	return {}


func _crowns(report: Callable) -> void:
	var m: Types.MapDef = _crown_map()
	var w: Types.World = _duel()
	var r1: Dictionary = _take_docks(m, w)
	var w1: Types.World = r1["world"]
	var taken: Dictionary = H.first(r1["events"], Types.EVENT_CAPITAL_TAKEN)
	report.call(not r1.is_empty() and (w1.players["blue"] as Types.PlayerState).capital == "docks" and not (w1.players["blue"] as Types.PlayerState).capital_free
		and H.all_of(r1["events"], Types.EVENT_CAPITAL_FOUNDED).is_empty() and str(taken.get("crown", "")) == "blue" and str(taken.get("heldBy", "")) == "blue" and str(taken.get("by", "")) == "red",
		"a Capital war: blue's capital falls and stays where it stood; nobody flees (%s)" % str(taken))
	report.call(MapLib.is_capital(w1, m, "docks") and MapLib.defender_bonus(w1, m, "docks") == 1 and Income.treasury_of(w1, m, "red") == 4 and Income.treasury_of(w1, m, "blue") == 0 and int(taken.get("levy", 0)) == 3,
		"the captor holds the crown: its walls and its treasury are his (red's treasury %d), and he raises the levy in it" % Income.treasury_of(w1, m, "red"))
	var claim: Dictionary = H.first(r1["events"], Types.EVENT_CLAIMED)
	var ended: Dictionary = H.first(r1["events"], Types.EVENT_ROUND_ENDED)
	report.call(str(claim.get("playerId", "")) == "red" and int(claim.get("held", 0)) == 2 and int(claim.get("need", 0)) == 2 and (w1.players["red"] as Types.PlayerState).claim == 1 and str(ended.get("winner", "")) == "",
		"red holds both crowns of a duel: his claim is made, and the war goes on a round (%s)" % str(claim))
	report.call(_view_agrees(w, r1) and _conserved(w, r1) and ViewEvents.apply_through(w, r1["events"], (r1["events"] as Array).size() - 1).players["red"].claim == 1,
		"conserved, and the report rebuilds the claim")
	## held through the next round's end: the war is red's
	var r2: Dictionary = H.resolve(w1, m, [H.sheet("red"), H.sheet("blue")], 7)
	var e2: Dictionary = H.first(r2["events"], Types.EVENT_ROUND_ENDED)
	report.call(str(e2.get("winner", "")) == "red" and str(e2.get("how", "")) == "capitals" and int((e2.get("detail", {}) as Dictionary).get("since", 0)) == 1 and bool(e2.get("early", false)),
		"held through the next round's end, the claim wins the war (%s)" % str(e2))
	## ...or broken: blue takes the docks back
	var w1b: Types.World = w1.clone()
	w1b.set_hex("harbor", "blue", 30)
	var broke := false
	var r3: Dictionary = {}
	for seed in range(1, 40):
		r3 = H.resolve(w1b, m, [H.sheet("red"), H.sheet("blue", [H.pkt("harbor", "docks", 29)])], seed)
		if H.owner_of(r3["world"], "docks") == "blue":
			broke = true
			break
	var b: Dictionary = H.first(r3["events"], Types.EVENT_CLAIM_BROKEN)
	var f3: Array = Story.of_round(w1b, r3["world"], r3["events"], m)
	var fb: Dictionary = _fact(f3, "claim_broken")
	report.call(broke and str(b.get("playerId", "")) == "red" and (r3["world"].players["red"] as Types.PlayerState).claim == 0 and str(H.first(r3["events"], Types.EVENT_ROUND_ENDED).get("winner", "")) == ""
		and str(fb.get("from", "")) == "red" and str(fb.get("by", "")) == "blue",
		"blue takes his capital back: red's claim is broken, and the story says by whom (%s)" % str(fb))
	## under rules 23 the same orders are a war for domination: the court flees, nobody claims
	var m23: Types.MapDef = _crown_map("capitals", 23)
	var r4: Dictionary = {}
	for seed in range(1, 40):
		r4 = H.resolve(w, m23, [H.sheet("red", [H.pkt("gate", "docks", 12)]), H.sheet("blue")], seed)
		if H.owner_of(r4["world"], "docks") == "red":
			break
	report.call((r4["world"].players["blue"] as Types.PlayerState).capital != "docks" and H.all_of(r4["events"], Types.EVENT_CLAIMED).is_empty() and not Victory.capital_war(m23),
		"a game saved under rules 23 with the key set plays as it always did: the court flees, and there is no claim")


func _crowns_final(report: Callable) -> void:
	## three commanders on the Known World, the last round: nobody claimed, so the most crowns take it
	var m: Types.MapDef = _war_map("known24", 24, "capitals")
	var w: Types.World = H.paint(m, {"firth": ["red", 3], "cairn": ["red", 3], "moor": ["red", 3], "wold": ["red", 3], "vale": ["red", 3],
		"keep": ["blue", 3], "throne": ["blue", 3], "marsh": ["blue", 3], "pass": ["blue", 3], "peak": ["blue", 3], "rift": ["blue", 3], "crest": ["blue", 3],
		"haven": ["green", 3], "silk": ["green", 3], "steppe": ["green", 3], "lantern": ["green", 3]})
	(w.players["red"] as Types.PlayerState).capital = "firth"
	(w.players["blue"] as Types.PlayerState).capital = "keep"
	(w.players["green"] as Types.PlayerState).capital = "silk"
	w.round = Setup.rounds_for(m)
	var res: Dictionary = H.resolve(w, m, [H.sheet("red"), H.sheet("blue"), H.sheet("green")], 3)
	var e: Dictionary = H.first(res["events"], Types.EVENT_ROUND_ENDED)
	## a crown each: points decide among them, and blue has the most lands
	report.call(str(e.get("winner", "")) == "blue" and str(e.get("how", "")) == "capitals" and bool((e.get("detail", {}) as Dictionary).get("count", false)),
		"the last round, a crown each: the most points take it among those with the most crowns (%s)" % str(e.get("winner", "")))
	var w2: Types.World = w.clone()
	w2.set_hex("silk", "red", 3) ## red holds green's crown too: two of three, the most, on the last round
	var res2: Dictionary = H.resolve(w2, m, [H.sheet("red"), H.sheet("blue"), H.sheet("green")], 3)
	var e2: Dictionary = H.first(res2["events"], Types.EVENT_ROUND_ENDED)
	report.call(str(e2.get("winner", "")) == "red" and int((e2.get("detail", {}) as Dictionary).get("held", 0)) == 2 and bool((e2.get("detail", {}) as Dictionary).get("count", false)),
		"the most crowns beat the most points: red, with two crowns of three, over blue's points")
	var w3: Types.World = w.clone()
	w3.round = 3
	w3.set_hex("silk", "red", 3)
	w3.set_hex("keep", "red", 3)
	(w3.players["red"] as Types.PlayerState).claim = 2
	var res3: Dictionary = H.resolve(w3, m, [H.sheet("red"), H.sheet("blue"), H.sheet("green")], 3)
	var w4: Types.World = w.clone()
	w4.round = 3
	w4.set_hex("silk", "red", 3)
	var res4: Dictionary = H.resolve(w4, m, [H.sheet("red"), H.sheet("blue"), H.sheet("green")], 3)
	report.call(str(H.first(res3["events"], Types.EVENT_ROUND_ENDED).get("winner", "")) == "red" and Victory.crowns_needed(w3) == 3
		and H.all_of(res4["events"], Types.EVENT_CLAIMED).is_empty(),
		"at three seats it takes all three crowns (two of three was one rival's capital): a claim from the round before wins, two crowns is no claim")


# ---------------------------------------------------------------- Secret orders

func _dealt(map_id: String, n: int, seed: int) -> Types.World:
	var m: Types.MapDef = _war_map(map_id, 24, "orders")
	var w: Types.World = Autoplay.draft_deal(m, _seats(n), seed, {})
	Setup.apply_opening(w, m, {})
	Victory.deal(w, m, seed)
	return w


func _deal(report: Callable) -> void:
	var fair := true
	var kinds_ok := true
	var near: Array = []
	var seen := {}
	var deals := 0
	for spec in [["known24", 4], ["known24", 5], ["ring26", 4], ["world30", 3], ["isles24", 3], ["marches18", 2]]:
		var m: Types.MapDef = _war_map(str(spec[0]), 24, "orders")
		for seed in range(300, 306):
			var w: Types.World = _dealt(str(spec[0]), int(spec[1]), seed)
			var again: Types.World = _dealt(str(spec[0]), int(spec[1]), seed)
			var kinds := {}
			for pid in MapLib.living_player_ids(w):
				var o: Dictionary = Victory.order_of(w, pid)
				deals += 1
				if o.is_empty() or JSON.stringify(o) != JSON.stringify(Victory.order_of(again, pid)):
					fair = false
				kinds[str(o.get("kind", ""))] = true
				seen[str(o.get("kind", ""))] = int(seen.get(str(o.get("kind", "")), 0)) + 1
				var p: Dictionary = Victory.progress(w, m, pid)
				var go: int = int(p["of"]) - int(p["done"])
				if str(o.get("kind", "")) == "break":
					go = Victory.reach_cost(w, m, pid, MapLib.capital_of(w, m, str(o["rival"])))
					if go < 2:
						near.append("%s %s break %d" % [spec[0], pid, go])
				elif go < 3:
					near.append("%s %s %s %d to go" % [spec[0], pid, o.get("kind", ""), go])
			## (the strongholds can't be dealt to one who already holds all but two of them: a repeat then)
			if kinds.size() < mini(int(spec[1]), Victory.kinds_for(m, int(spec[1])).size()) - 1:
				kinds_ok = false
				near.append("(%s seed %d dealt only %s)" % [spec[0], seed, str(kinds.keys())])
	report.call(fair and deals > 0, "the deal: every commander gets a sealed order, the same one from the same seed (%d orders on six maps)" % deals)
	report.call(near.is_empty(), "no order is nearly done at the deal: three lands to take at least, a rival's capital never next door %s" % str(near))
	report.call(kinds_ok and seen.has("break") and seen.has("regions") and seen.has("lands") and seen.has("holds") and not seen.has("road"),
		"a different kind for each while the map has kinds to give (a repeat only when the strongholds are too near); the road isn't dealt (%s)" % str(seen))
	var duel: Types.World = _dealt("marches18", 2, 301)
	var any_break := false
	for pid in MapLib.living_player_ids(duel):
		any_break = any_break or str(Victory.order_of(duel, pid).get("kind", "")) == "break"
	report.call(not any_break, "a duel deals no Reckoning")
	var dom: Types.World = Autoplay.draft_deal(_war_map("known24", 24), _seats(4), 300, {})
	Victory.deal(dom, _war_map("known24", 24), 300)
	report.call((dom.players["red"] as Types.PlayerState).order.is_empty() and not dom.to_dict()["players"]["red"].has("order"), "a war for domination deals no orders, and its world is written as before")


func _order_claims(report: Callable) -> void:
	var m: Types.MapDef = _crown_map("orders")
	## red is ordered to hold five lands and holds four; taking the gate makes it his claim
	var w: Types.World = H.paint(m, {"beacon": ["red", 2], "ridge": ["red", 12], "mill": ["red", 2], "harbor": ["red", 2],
		"gate": ["blue", 1], "docks": ["blue", 6], "quarry": ["blue", 6]})
	(w.players["red"] as Types.PlayerState).order = {"kind": "lands", "n": 5}
	(w.players["blue"] as Types.PlayerState).order = {"kind": "regions", "regions": ["southshore"], "any": 1}
	var r1: Dictionary = {}
	for seed in range(1, 40):
		r1 = H.resolve(w, m, [H.sheet("red", [H.pkt("ridge", "gate", 11)]), H.sheet("blue")], seed)
		if H.owner_of(r1["world"], "gate") == "red":
			break
	var c: Dictionary = H.first(r1["events"], Types.EVENT_CLAIMED)
	report.call(str(c.get("playerId", "")) == "red" and str(c.get("how", "")) == "orders" and str((c.get("order", {}) as Dictionary).get("kind", "")) == "lands" and int(c.get("done", 0)) == 5
		and str(H.first(r1["events"], Types.EVENT_ROUND_ENDED).get("winner", "")) == "",
		"an order completed is a claim, and the claim reveals it: everyone now knows red's order (%s)" % str(c))
	var r2: Dictionary = H.resolve(r1["world"], m, [H.sheet("red"), H.sheet("blue")], 5)
	var e2: Dictionary = H.first(r2["events"], Types.EVENT_ROUND_ENDED)
	report.call(str(e2.get("winner", "")) == "red" and str(e2.get("how", "")) == "orders" and str(((e2.get("detail", {}) as Dictionary).get("order", {}) as Dictionary).get("kind", "")) == "lands",
		"held through the next round's end, the order wins the war (%s)" % str(e2.get("how", "")))
	## two claims fall due together: the higher score takes it
	var w3: Types.World = r1["world"].clone()
	(w3.players["blue"] as Types.PlayerState).order = {"kind": "lands", "n": 2}
	(w3.players["blue"] as Types.PlayerState).claim = 1
	var r3: Dictionary = H.resolve(w3, m, [H.sheet("red"), H.sheet("blue")], 5)
	var e3: Dictionary = H.first(r3["events"], Types.EVENT_ROUND_ENDED)
	report.call(str(e3.get("winner", "")) == "red" and ((e3.get("detail", {}) as Dictionary).get("also", []) as Array) == ["blue"],
		"two claims due together: the higher score takes the war, and the other is named (%s)" % str(e3.get("detail", {}).get("also", [])))
	## the AI sees a revealed claim and goes for the lands that break it
	var prof: Dictionary = load("res://engine/ai.gd").aims(r1["world"], m, "blue", load("res://engine/ai.gd").profile_for("veteran"))
	report.call(not (prof.get("block_any", []) as Array).is_empty() and (prof["block_any"] as Array).has("red"), "a rival's claim to so many lands, revealed: every land of his is worth taking to break it")


func _three() -> Types.World:
	## red (the north), blue (the south shore, capital on the docks), green (the gate)
	var m: Types.MapDef = _crown_map("orders")
	var w: Types.World = H.paint(m, {"beacon": ["red", 2], "ridge": ["red", 14], "mill": ["red", 2],
		"gate": ["green", 14], "harbor": ["blue", 2], "docks": ["blue", 1], "quarry": ["blue", 3]})
	(w.players["blue"] as Types.PlayerState).capital = "docks"
	(w.players["red"] as Types.PlayerState).capital = "beacon"
	(w.players["green"] as Types.PlayerState).capital = "gate"
	(w.players["red"] as Types.PlayerState).order = {"kind": "break", "rival": "blue"}
	return w


func _reckoning(report: Callable) -> void:
	var m: Types.MapDef = _crown_map("orders")
	var w: Types.World = _three()
	report.call(Victory.wanted(w, m, "red").has("docks") and Victory.wanted(w, m, "red").has("gate"), "a Reckoning wants the rival's capital, and the lands on the way to it")
	## green takes blue's capital: the court flees, and red's order follows it
	var r1: Dictionary = {}
	for seed in range(1, 40):
		r1 = H.resolve(w, m, [H.sheet("red"), H.sheet("blue"), H.sheet("green", [H.pkt("gate", "docks", 12)])], seed)
		if H.owner_of(r1["world"], "docks") == "green":
			break
	var o1: Dictionary = Victory.order_of(r1["world"], "red")
	report.call(str(o1.get("kind", "")) == "break" and not bool(o1.get("broke", false)) and Victory.lands_of(r1["world"], m, "red") == [MapLib.capital_of(r1["world"], m, "blue")] and MapLib.capital_of(r1["world"], m, "blue") != "docks",
		"another takes the rival's capital: the court flees, and the order goes after it (now %s)" % str(Victory.lands_of(r1["world"], m, "red")))
	## red takes it himself: done while he holds it
	var w2: Types.World = _three()
	w2.set_hex("gate", "red", 14)
	var r2: Dictionary = {}
	for seed in range(1, 40):
		r2 = H.resolve(w2, m, [H.sheet("red", [H.pkt("gate", "docks", 12)]), H.sheet("blue"), H.sheet("green")], seed)
		if H.owner_of(r2["world"], "docks") == "red":
			break
	var o2: Dictionary = Victory.order_of(r2["world"], "red")
	var oc: Dictionary = H.first(r2["events"], Types.EVENT_ORDER_CHANGED)
	report.call(bool(o2.get("broke", false)) and str(o2.get("took", "")) == "docks" and Victory.complete(r2["world"], m, "red") and str(H.first(r2["events"], Types.EVENT_CLAIMED).get("playerId", "")) == "red"
		and str(oc.get("playerId", "")) == "red" and _view_agrees(w2, r2) and ViewEvents.apply_through(w2, r2["events"], (r2["events"] as Array).size() - 1).players["red"].order == o2,
		"red takes blue's capital himself: his order is done while he holds it, his claim is made, and the report carries the order (%s)" % str(o2))
	var w3: Types.World = r2["world"].clone()
	w3.set_hex("docks", "blue", 2)
	report.call(not Victory.complete(w3, m, "red") and Victory.wanted(w3, m, "red").has("docks"), "lose the capital he took, and the order wants it back")
	## green puts blue out of the war: red's order gives way to new orders
	var w4: Types.World = _three()
	w4.set_hex("harbor", "green", 3)
	w4.set_hex("quarry", "green", 3)
	w4.set_hex("docks", "blue", 1)
	var r4: Dictionary = {}
	for seed in range(1, 40):
		r4 = H.resolve(w4, m, [H.sheet("red"), H.sheet("blue"), H.sheet("green", [H.pkt("gate", "docks", 12)])], seed)
		if not (r4["world"].players["blue"] as Types.PlayerState).alive:
			break
	var o4: Dictionary = Victory.order_of(r4["world"], "red")
	var names := {"blue": "Viceroy Ysolde"}
	report.call(str(o4.get("kind", "")) == "lands" and str(o4.get("was", "")) == "break" and _to_go(r4["world"], m, "red") >= 3 and Victory.text(o4, m, names).begins_with("Viceroy Ysolde has fallen, and not to you alone. New orders: hold"),
		"another puts the rival out of the war: new orders, never nearly done (%s)" % Victory.text(o4, m, names))


func _takers_world(capitals: bool) -> Types.World:
	## Blue holds the docks (his capital) and the quarry, a man each; Red at the gate and Green at the harbor
	## can each reach one of them; both are ordered to break Blue (the review's case, RV-007)
	var m: Types.MapDef = _crown_map("orders")
	m.capitals = capitals
	var w: Types.World = H.paint(m, {"beacon": ["red", 2], "ridge": ["red", 2], "mill": ["red", 2], "gate": ["red", 14],
		"harbor": ["green", 14], "docks": ["blue", 1], "quarry": ["blue", 1]})
	(w.players["red"] as Types.PlayerState).capital = "beacon"
	(w.players["green"] as Types.PlayerState).capital = "harbor"
	(w.players["blue"] as Types.PlayerState).capital = "docks"
	(w.players["red"] as Types.PlayerState).order = {"kind": "break", "rival": "blue"}
	(w.players["green"] as Types.PlayerState).order = {"kind": "break", "rival": "blue"}
	return w


func _blue_falls(m: Types.MapDef, w: Types.World, red: Array, green: Array) -> Dictionary:
	## the first seed on which Blue is put out by these orders
	for seed in range(1, 60):
		var res: Dictionary = H.resolve(w, m, [H.sheet("red", red), H.sheet("green", green), H.sheet("blue")], seed)
		if not (res["world"].players["blue"] as Types.PlayerState).alive:
			return res
	return {}


func _changed_for(events: Array, pid: String) -> Dictionary:
	for e in events:
		if str(e.get("kind", "")) == Types.EVENT_ORDER_CHANGED and str(e.get("playerId", "")) == pid:
			return e
	return {}


func _reckoning_takers(report: Callable) -> void:
	## A Reckoning is done only by the commander who himself takes the rival's capital (with capitals off, who alone
	## takes the last of his lands). A rival who falls to another, or to several at once with no capital to take,
	## turns the order to its fallback, as its words promise (RV-007: it used to credit every taker)
	for capitals in [true, false]:
		var m: Types.MapDef = _crown_map("orders")
		m.capitals = capitals
		var w: Types.World = _takers_world(capitals)
		var res: Dictionary = _blue_falls(m, w, [H.pkt("gate", "quarry", 12)], [H.pkt("harbor", "docks", 12)])
		var w2: Types.World = res.get("world", w)
		var red: Dictionary = Victory.order_of(w2, "red")
		var green: Dictionary = Victory.order_of(w2, "green")
		var rc: Dictionary = _changed_for(res.get("events", []), "red")
		if capitals:
			report.call(not res.is_empty() and str(red.get("kind", "")) == "lands" and str(red.get("was", "")) == "break" and not red.has("took")
				and str((rc.get("order", {}) as Dictionary).get("kind", "")) == "lands"
				and bool(green.get("broke", false)) and str(green.get("took", "")) == "docks" and Victory.complete(w2, m, "green"),
				"capitals on, Blue falls to two at once: Green took his capital and is done (holding the docks); Red took the quarry and gets new orders (%s; %s)" % [str(red), str(green)])
		else:
			var gc: Dictionary = _changed_for(res.get("events", []), "green")
			report.call(not res.is_empty() and str(red.get("kind", "")) == "lands" and str(green.get("kind", "")) == "lands"
				and not Victory.complete(w2, m, "red") and not Victory.complete(w2, m, "green") and not rc.is_empty() and not gc.is_empty(),
				"capitals off, Blue falls to Red and Green at once: neither took the last of his lands alone, so both get new orders (%s; %s)" % [str(red), str(green)])
	## one taker, as it was: he alone puts Blue out
	for capitals in [true, false]:
		var m1: Types.MapDef = _crown_map("orders")
		m1.capitals = capitals
		var w1: Types.World = _takers_world(capitals)
		(w1.players["green"] as Types.PlayerState).order = {"kind": "lands", "n": 6}
		var r1: Dictionary = _blue_falls(m1, w1, [H.pkt("gate", "quarry", 6), H.pkt("gate", "docks", 6)], [])
		var o1: Dictionary = Victory.order_of(r1.get("world", w1), "red")
		var want_took: String = "docks" if capitals else ""
		report.call(not r1.is_empty() and bool(o1.get("broke", false)) and str(o1.get("took", "x")) == want_took and Victory.complete(r1["world"], m1, "red")
			and not _changed_for(r1["events"], "red").is_empty(),
			"capitals %s, Red alone puts Blue out: his Reckoning is done%s (%s)" % ["on" if capitals else "off", ", holding the docks" if capitals else "", str(o1)])


func _end_of(res: Dictionary) -> Dictionary:
	return H.first(res["events"], Types.EVENT_ROUND_ENDED)


func _crowned_known(blue_lands: Array, green_land: String) -> Types.World:
	## the Known World, three commanders: Red holds every land but Blue's and Green's (20 of 24, four-fifths); the
	## crowns stand on firth (Red's), silk (Blue's) and lantern (Green's)
	var m: Types.MapDef = _war_map("known24", 24, "capitals")
	var paint := {}
	for t in m.territory_ids():
		paint[str(t)] = ["red", 3]
	for t in blue_lands:
		paint[str(t)] = ["blue", 3]
	paint[green_land] = ["green", 3]
	var w: Types.World = H.paint(m, paint)
	(w.players["red"] as Types.PlayerState).capital = "firth"
	(w.players["blue"] as Types.PlayerState).capital = "silk"
	(w.players["green"] as Types.PlayerState).capital = "lantern"
	return w


func _four_fifths_first(report: Callable) -> void:
	## RV-008 F1: four-fifths of the map (and standing alone) end every war at once, whatever the crowns or the
	## orders say: a war's own way to win is counted only when nobody holds the map
	var m: Types.MapDef = _war_map("known24", 24, "capitals")
	var last: int = Setup.rounds_for(m)
	var need: int = Setup.early_end_threshold(m)
	## the last round: Blue holds all three crowns (his own, Red's and Green's)
	var w1: Types.World = _crowned_known(["firth", "silk", "lantern"], "haven")
	w1.round = last
	var e1: Dictionary = _end_of(H.resolve(w1, m, [H.sheet("red"), H.sheet("blue"), H.sheet("green")], 3))
	## the last round: Blue holds two crowns (his and Green's) to Red's one, and no claim
	var w2: Types.World = _crowned_known(["silk", "lantern", "steppe"], "haven")
	w2.round = last
	var e2: Dictionary = _end_of(H.resolve(w2, m, [H.sheet("red"), H.sheet("blue"), H.sheet("green")], 3))
	## mid-war: Blue's claim to all three crowns has stood a round
	var w3: Types.World = _crowned_known(["firth", "silk", "lantern"], "haven")
	w3.round = 3
	(w3.players["blue"] as Types.PlayerState).claim = 2
	var e3: Dictionary = _end_of(H.resolve(w3, m, [H.sheet("red"), H.sheet("blue"), H.sheet("green")], 3))
	report.call(MapLib.player_territory_ids(w1, "red").size() >= need
		and str(e1.get("winner", "")) == "red" and str(e1.get("how", "")) == "" and bool(e1.get("early", false))
		and str(e2.get("winner", "")) == "red" and str(e2.get("how", "")) == ""
		and str(e3.get("winner", "")) == "red" and str(e3.get("how", "")) == "",
		"a Capital war: Red holding 20 of 24 lands wins by four-fifths, over Blue's three crowns at the last round (%s), his two to one (%s), and his claim held mid-war (%s)" % [
		str(e1.get("winner", "")), str(e2.get("winner", "")), str(e3.get("winner", ""))])
	## and in Secret orders: Blue's claim held a round, Red holding four-fifths
	var mo: Types.MapDef = _war_map("known24", 24, "orders")
	var w4: Types.World = _crowned_known(["firth", "silk", "lantern"], "haven")
	(w4.players["blue"] as Types.PlayerState).order = {"kind": "lands", "n": 3}
	(w4.players["blue"] as Types.PlayerState).claim = 2
	w4.round = 3
	var e4: Dictionary = _end_of(H.resolve(w4, mo, [H.sheet("red"), H.sheet("blue"), H.sheet("green")], 3))
	report.call(str(e4.get("winner", "")) == "red" and str(e4.get("how", "")) == "",
		"Secret orders: four-fifths of the map beats an order's claim held a round (%s)" % str(e4.get("winner", "")))


func _standing_claim_first(report: Callable) -> void:
	## RV-008 F2, the last round of a war of Secret orders: (a) a claim that has stood its round wins before
	## anything else; (b) with none standing, an order completed in the last round still wins, ties by score
	var m: Types.MapDef = _crown_map("orders")
	var last: int = Setup.rounds_for(m)
	var w: Types.World = H.paint(m, {"beacon": ["red", 2], "ridge": ["red", 2], "mill": ["red", 2],
		"gate": ["blue", 2], "harbor": ["blue", 2], "docks": ["blue", 2], "quarry": ["blue", 2]})
	(w.players["red"] as Types.PlayerState).order = {"kind": "lands", "n": 3}
	(w.players["red"] as Types.PlayerState).claim = last - 1
	(w.players["blue"] as Types.PlayerState).order = {"kind": "lands", "n": 4}
	w.round = last
	var e: Dictionary = _end_of(H.resolve(w, m, [H.sheet("red"), H.sheet("blue")], 3))
	report.call(str(e.get("winner", "")) == "red" and str(e.get("how", "")) == "orders"
		and Income.score_of(w, m, "blue") > Income.score_of(w, m, "red"),
		"the last round: Red's claim, standing a round, beats Blue's order completed only now, though Blue scores higher (%s; %d to %d)" % [
		str(e.get("winner", "")), Income.score_of(w, m, "red"), Income.score_of(w, m, "blue")])
	var w2: Types.World = w.clone()
	(w2.players["red"] as Types.PlayerState).claim = 0
	(w2.players["red"] as Types.PlayerState).order = {"kind": "lands", "n": 5}
	var e2: Dictionary = _end_of(H.resolve(w2, m, [H.sheet("red"), H.sheet("blue")], 3))
	report.call(str(e2.get("winner", "")) == "blue" and str(e2.get("how", "")) == "orders",
		"with no claim standing, an order completed in the last round still wins the war (%s)" % str(e2.get("winner", "")))


func _mode_wars(report: Callable) -> void:
	## whole wars, every way to win, under rules 24: legal, conserved, the report agreeing, replaying to the same world
	var counted := {}
	for spec in [["known24", 81, 4, "capitals"], ["ring26", 82, 4, "capitals"], ["known24", 83, 4, "orders"], ["world30", 84, 4, "orders"], ["isles24", 85, 3, "orders"], ["marches18", 86, 2, "capitals"]]:
		var m: Types.MapDef = _war_map(str(spec[0]), 24, str(spec[3]))
		var r: Dictionary = Autoplay.play(m, _seats(int(spec[2])), int(spec[1]), 0, true)
		var w: Types.World = Types.World.from_dict(r["setup"])
		var ok := true
		for k in (r["sheets"] as Array).size():
			var sheets: Array = []
			for dd in r["sheets"][k]:
				sheets.append(Types.Sheet.from_dict(dd))
			var res: Dictionary = Resolve.resolve_round(w, m, sheets, int(spec[1]))
			ok = ok and _view_agrees(w, res) and _conserved(w, res)
			w = res["world"]
			if k < (r["maneuvers"] as Array).size() and not (r["maneuvers"][k] as Dictionary).is_empty():
				Maneuver.apply(w, m, r["maneuvers"][k])
			ok = ok and Hash.world_hash(w) == str(r["hashes"][k])
		var how: String = str((r["rounds"][-1] as Dictionary).get("how", "")) if not (r["rounds"] as Array).is_empty() else ""
		counted[how if how != "" else "points"] = int(counted.get(how if how != "" else "points", 0)) + 1
		report.call(r["ok"] and ok, "a %s on %s, %d commanders: legal, conserved, the report agreeing, every round replaying to its hash (%d rounds, won by %s) %s" % [
			"Capital war" if spec[3] == "capitals" else "war of Secret orders", spec[0], int(spec[2]), (r["sheets"] as Array).size(), how if how != "" else "points", " ".join(r["violations"])])


func _mode_sessions(report: Callable, tree: SceneTree) -> void:
	## the session tells the screens: the crowns, a human's own order, and how the war was won
	var base := {"map": "res://maps/known24.json", "length": "short", "deal": "draft", "seats": [
		{"id": "red", "name": "Varek", "kind": "ai", "ai": "varek"}, {"id": "blue", "name": "Ysolde", "kind": "ai", "ai": "ysolde"},
		{"id": "green", "name": "Hask", "kind": "ai", "ai": "hask"}, {"id": "gold", "name": "Quill", "kind": "ai", "ai": "quill"}]}
	var cfg: Dictionary = base.duplicate(true)
	cfg["victory"] = "capitals"
	cfg["seed"] = 91
	cfg["capitals"] = false ## (a Capital war has its crowns, whatever the row says)
	var s: Node = _session(tree, cfg)
	var cr: Dictionary = s.crowns()
	var rows: Array = cr.get("crowns", [])
	var shaped := rows.size() == 4 and int(cr.get("need", 0)) == 3 and (cr.get("claim", {}) as Dictionary).is_empty()
	for row in rows:
		shaped = shaped and str(row["holder"]) == str(row["home"]) and MapLib.capital_of(s.world, s.map, str(row["home"])) == str(row["land"])
	report.call(s.map.capitals and shaped and s.orders_of("red").is_empty(), "crowns(): four crowns, each held by its own, three to win; no claim yet; no orders in a Capital war (%s)" % str(cr))
	_play_on(s)
	var o: Dictionary = s.outcome()
	report.call(str(o.get("how", "")) == "capitals" and (o.get("detail", {}) as Dictionary).has("crowns") and int(o["detail"].get("round", 0)) == s.rounds_log.size(),
		"a Capital war ends on its crowns, and outcome() says so: %s, round %d" % [str(o.get("winner", "")), int(o.get("detail", {}).get("round", 0))])
	s.queue_free()
	var cfg2: Dictionary = base.duplicate(true)
	cfg2["victory"] = "orders"
	cfg2["seed"] = 92
	var s2: Node = _session(tree, cfg2)
	var mine: Dictionary = s2.orders_of("red")
	var keys_ok: bool = mine.has("kind") and mine.has("title") and str(mine.get("text", "")) != "" and mine.has("lands") and int(mine.get("of", 0)) > 0 and int(mine.get("done", -1)) >= 0 and not bool(mine.get("complete", true))
	report.call(keys_ok and s2.crowns().is_empty(), "orders_of(): a sealed order with its title, its words, its lands and how far along it is (%s: %s)" % [str(mine.get("title", "")), str(mine.get("text", ""))])
	var ended := false
	for seed in range(92, 100):
		var cfg3: Dictionary = cfg2.duplicate(true)
		cfg3["seed"] = seed
		var s3: Node = _session(tree, cfg3)
		_play_on(s3)
		var o3: Dictionary = s3.outcome()
		if str(o3.get("how", "")) == "orders":
			var ord: Dictionary = o3["detail"]["order"]
			report.call(str(ord.get("kind", "")) != "" and bool(ord.get("complete", false)) and str(ord.get("text", "")) != "",
				"a war of Secret orders ends on an order, and outcome() carries it as orders_of() gives it (seed %d: %s, %s)" % [seed, str(o3["winner"]), str(ord.get("title", ""))])
			ended = true
			s3.queue_free()
			break
		s3.queue_free()
	report.call(ended, "within eight seeds, a war ends on an order")
	s2.queue_free()


func _table_rule(report: Callable) -> void:
	var std: Dictionary = Rules.values_of("standard")
	var old: Dictionary = std.duplicate()
	old.erase("victory")
	report.call(str(Rules.rule("victory").get("name", "")) == "Way to win" and Rules.preset_of(Rules.values_of("capital_war")) == "capital_war" and Rules.preset_of(Rules.values_of("secret_orders")) == "secret_orders"
		and Rules.preset_of(old) == "standard" and Rules.summary(Rules.values_of("capital_war")).begins_with("Capital war"),
		"the way to win is a table rule, with Capital War and Secret Orders beside Standard; rules kept from before v2.7 still read as Standard")
	var same := true
	for k in std.keys():
		if k != "victory":
			same = same and Rules.values_of("capital_war")[k] == std[k] and Rules.values_of("secret_orders")[k] == std[k]
	report.call(same, "the two new presets are Standard's war with another way to win it")


# ---------------------------------------------------------------- the commanders: grudges and pacts

func _grudges(report: Callable, tree: SceneTree) -> void:
	## the lean is the new ways to win's (a war of Secret orders here); in a war for points nobody leans
	var Ai = load("res://engine/ai.gd")
	var m: Types.MapDef = _knife()
	m.victory = "orders"
	var w: Types.World = H.paint(m, {"gate": ["red", 10], "harbor": ["red", 3], "quarry": ["red", 3],
		"ridge": ["blue", 2], "beacon": ["blue", 2], "mill": ["blue", 2], "docks": ["green", 2]})
	var prof: Dictionary = Ai.profile_for("hask|noise=0")
	var v := {}
	for heat in [0.0, 1.5, 3.0, 6.0]:
		var p2: Dictionary = prof.duplicate()
		if heat > 0.0:
			p2["grudge"] = {"blue": heat, "green": heat / 2.0}
		var pl = Ai.Planner.new()
		pl.setup(w, m, "red", Rng.derive_stream(1, 1, "t"), Ai.aims(w, m, "red", p2))
		pl.begin(0)
		v[heat] = [pl.target_value("ridge", {}), pl.target_value("docks", {})]
	report.call(v[1.5][0] > v[0.0][0] and v[3.0][0] > v[1.5][0] and is_equal_approx(v[6.0][0], v[3.0][0]) and is_equal_approx(v[3.0][0] / v[0.0][0], 1.0 + float(prof["spite"])),
		"a grudge leans him toward whoever hurt him, the hotter the more, within reason: Hask's at its hottest is worth %.0f%% more (%s)" % [100.0 * (v[3.0][0] / v[0.0][0] - 1.0), str(v)])
	report.call(is_equal_approx(v[6.0][1], v[0.0][1]), "he leans toward the one who hurt him most, not every one who did (green's land is worth what it was)")
	## against a rival far beneath him, no lean: revenge isn't piling on the weak
	var w2: Types.World = H.paint(m, {"gate": ["red", 10], "harbor": ["red", 3], "quarry": ["red", 3], "beacon": ["red", 2], "mill": ["red", 2],
		"ridge": ["blue", 2], "docks": ["green", 2]})
	var p3: Dictionary = prof.duplicate()
	p3["grudge"] = {"blue": 6.0}
	var a = Ai.Planner.new()
	a.setup(w2, m, "red", Rng.derive_stream(1, 1, "t"), Ai.aims(w2, m, "red", prof))
	a.begin(0)
	var b = Ai.Planner.new()
	b.setup(w2, m, "red", Rng.derive_stream(1, 1, "t"), Ai.aims(w2, m, "red", p3))
	b.begin(0)
	report.call(is_equal_approx(a.target_value("ridge", {}), b.target_value("ridge", {})), "against a rival with a fifth of his score, no lean at all")
	var spites: Array = []
	for c in ["varek", "quill", "imre", "ysolde", "oren", "hask"]:
		spites.append(float(Ai.profile_for(c)["spite"]))
	report.call(spites == [0.25, 0.3, 0.4, 0.8, 0.8, 1.0], "the commanders' tempers: Varek forgives most, Hask least (%s)" % str(spites))
	## the session plans by the same heat feuds() reports
	var s: Node = _session(tree, {"map": "res://maps/known24.json", "seed": 77, "length": "short", "deal": "draft", "victory": "orders", "seats": [
		{"id": "red", "name": "Varek", "kind": "ai", "ai": "varek"}, {"id": "blue", "name": "Hask", "kind": "ai", "ai": "hask"}, {"id": "green", "name": "Imre", "kind": "ai", "ai": "imre"}]})
	_play_on(s, 3)
	var agree := true
	var any := false
	for f in s.feuds():
		var g: Dictionary = s.brain_of(str(f["a"])).get("grudge", {})
		agree = agree and is_equal_approx(float(g.get(str(f["b"]), -1.0)), float(f["heat"]))
		any = true
	report.call(any and agree, "a commander plans by exactly the heat feuds() reports (%d feuds after three rounds)" % s.feuds().size())
	var told := true
	for pid in ["red", "blue", "green"]:
		var g2: Dictionary = s.grudge_of(pid)
		var aimed: Dictionary = Ai.aims(s.world, s.map, pid, s.brain_of(pid))
		told = told and str(g2.get("on", "")) == str(aimed.get("spite_on", "")) and (g2.is_empty() or float(g2["lean"]) > 0.0)
	report.call(told and s.rivals_lean(), "grudge_of() names the rival each commander is acting on, as his planning does")
	## a war for points: the rivals' grudges are in their voices, not their plans
	var md: Types.MapDef = _knife()
	var pd: Dictionary = Ai.profile_for("hask|noise=0")
	pd["grudge"] = {"blue": 6.0}
	var plain = Ai.Planner.new()
	plain.setup(w, md, "red", Rng.derive_stream(1, 1, "t"), Ai.aims(w, md, "red", Ai.profile_for("hask|noise=0")))
	plain.begin(0)
	var held = Ai.Planner.new()
	held.setup(w, md, "red", Rng.derive_stream(1, 1, "t"), Ai.aims(w, md, "red", pd))
	held.begin(0)
	var sd: Node = _session(tree, {"map": "res://maps/known24.json", "seed": 77, "length": "short", "deal": "draft", "seats": [
		{"id": "red", "name": "Varek", "kind": "ai", "ai": "varek"}, {"id": "blue", "name": "Hask", "kind": "ai", "ai": "hask"}, {"id": "green", "name": "Imre", "kind": "ai", "ai": "imre"}]})
	_play_on(sd, 3)
	var none := true
	for pid in ["red", "blue", "green"]:
		none = none and sd.grudge_of(pid).is_empty() and not sd.brain_of(pid).has("grudge")
	report.call(not Ai.leans(md) and is_equal_approx(plain.target_value("ridge", {}), held.target_value("ridge", {})) and none and not sd.rivals_lean() and not sd.feuds().is_empty(),
		"in a war for points nobody's plans lean on a grudge: grudge_of() is empty for all three, though the feuds are kept (%d) for the voices" % sd.feuds().size())
	sd.queue_free()
	s.queue_free()


func _pacts(report: Callable, tree: SceneTree) -> void:
	var Ai = load("res://engine/ai.gd")
	var m: Types.MapDef = _knife()
	m.pacts = [["blue", "green"]]
	var w: Types.World = H.paint(m, {"beacon": ["red", 2], "ridge": ["red", 3], "mill": ["red", 2],
		"gate": ["blue", 12], "harbor": ["green", 1], "docks": ["green", 1], "quarry": ["green", 1]})
	report.call(Ai.allies_of(w, m, "blue") == ["green"] and Ai.allies_of(w, m, "red").is_empty(), "a pact: blue and green leave each other be")
	var hits := 0
	for seed in range(1, 21):
		var sh: Types.Sheet = Ai.plan(w, m, "blue", Rng.derive_stream(seed, 1, "ai|blue"), Ai.profile_for("hask"))
		for p in sh.packets:
			if w.get_territory((p as Types.Packet).to_id).owner == "green":
				hits += 1
	report.call(hits == 0, "Hask, in a pact with green, never marches on green's three weak lands beside his twelve (%d attacks on green in 20 plans)" % hits)
	var w2: Types.World = w.clone()
	for t in ["beacon", "ridge", "mill"]:
		w2.set_hex(t, "green", 1)
	(w2.players["red"] as Types.PlayerState).alive = false
	report.call(Ai.allies_of(w2, m, "blue").is_empty(), "with the pact's enemy gone, the pact is over")
	var cfg: Dictionary = _posting(true)
	cfg["seats"].append({"id": "green", "name": "Quill", "kind": "ai", "ai": "quill"})
	cfg["scenario"]["pact"] = [["red", "blue", "green"]]
	var s: Node = _session(tree, cfg)
	report.call(s.map.pacts == [["blue", "green"]], "a pact is of AI seats: the human named in one keeps his own counsel (%s)" % str(s.map.pacts))
	s.queue_free()


func _capital_claims(report: Callable, tree: SceneTree) -> void:
	## lands claimed in turn: the first claim is the capital. The advisor's pick for a human is a capital he can
	## hold; the AI's is weighed so that no place in the draft's order loses, and taken by lot among its near-best
	var Ai = load("res://engine/ai.gd")
	var bad: Array = []
	var deg := {23: [], 24: []}
	var ai_deg := {23: [], 24: []}
	for id in ["known24", "ring26", "world30"]:
		for rules in [23, 24]:
			var m: Types.MapDef = _war_map(id, rules)
			var low := 99
			for t in m.territory_ids():
				low = mini(low, MapLib.neighbors(m, str(t)).size())
			for seed in [400, 401, 402, 403]:
				var w: Types.World = Setup.draft_world(m, _seats(3), seed)
				var left := {"red": 8, "blue": 8, "green": 8}
				var up: Array = ["blue", "green", "red", "blue", "green"]
				var chief: String = Ai.draft_pick(w, m, "red", Rng.derive_stream(seed, 0, "draft|0"), {"search": true, "region": 1.25, "noise": 0.0, "advisor": true}, left, up)
				(deg[rules] as Array).append(MapLib.neighbors(m, chief).size())
				if rules == 24 and MapLib.neighbors(m, chief).size() > low + 1:
					bad.append("%s %d: %s, %d borders (the quietest has %d)" % [id, seed, chief, MapLib.neighbors(m, chief).size(), low])
				for who in ["general", "veteran"]:
					var land: String = Ai.draft_pick(w, m, "red", Rng.derive_stream(seed, 0, "draft|0"), Ai.profile_for(who), left, up)
					(ai_deg[rules] as Array).append(MapLib.neighbors(m, land).size())
	var mean := {}
	var ai_mean := {}
	for r in [23, 24]:
		mean[r] = _avg(deg[r])
		ai_mean[r] = _avg(ai_deg[r])
	report.call(bad.is_empty() and float(mean[24]) < float(mean[23]),
		"the advisor's pick for your capital is one you can hold: %.1f borders on average against %.1f before, never more than one past the quietest land (three maps) %s" % [mean[24], mean[23], str(bad)])
	## the commanders claim as v2.6 did, but by lot among their near-best: with no variety their claim is v2.6's exactly
	var keep_var: Variant = Victory.tune.get("draft_var", null)
	Victory.tune["draft_var"] = 0.0
	var same_claim := true
	for id2 in ["known24", "ring26", "world30"]:
		var w23: Types.World = Setup.draft_world(_war_map(id2, 23), _seats(3), 404)
		for who2 in ["general", "veteran"]:
			var c23: String = Ai.draft_pick(w23, _war_map(id2, 23), "red", Rng.derive_stream(404, 0, "draft|0"), Ai.profile_for(who2), {"red": 8, "blue": 8, "green": 8}, ["blue", "green"])
			var c24: String = Ai.draft_pick(w23, _war_map(id2, 24), "red", Rng.derive_stream(404, 0, "draft|0"), Ai.profile_for(who2), {"red": 8, "blue": 8, "green": 8}, ["blue", "green"])
			same_claim = same_claim and c23 == c24
	if keep_var == null:
		Victory.tune.erase("draft_var")
	else:
		Victory.tune["draft_var"] = keep_var
	report.call(same_claim, "the commanders' capital claim is v2.6's (with no variety, the same land under rules 24 as under 23, on three maps)")
	## by lot among his near-best: the same seed the same claim, other wars other claims; the advisor never varies
	var m2: Types.MapDef = _war_map("known24", 24, "orders")
	var w2: Types.World = Setup.draft_world(m2, _seats(3), 410)
	var seen := {}
	var again := true
	var advised := {}
	for seed in range(410, 430):
		var rng_a: RefCounted = Rng.derive_stream(seed, 0, "draft|0")
		var rng_b: RefCounted = Rng.derive_stream(seed, 0, "draft|0")
		var a: String = Ai.draft_pick(w2, m2, "red", rng_a, Ai.profile_for("general"), {"red": 8, "blue": 8, "green": 8}, ["blue", "green"])
		var b: String = Ai.draft_pick(w2, m2, "red", rng_b, Ai.profile_for("general"), {"red": 8, "blue": 8, "green": 8}, ["blue", "green"])
		again = again and a == b
		seen[a] = true
		advised[Ai.draft_pick(w2, m2, "red", Rng.derive_stream(seed, 0, "draft|0"), {"search": true, "region": 1.25, "noise": 0.0, "advisor": true}, {"red": 8, "blue": 8, "green": 8}, ["blue", "green"])] = true
	var m23: Types.MapDef = _war_map("known24", 23)
	var old := {}
	for seed in range(410, 430):
		old[Ai.draft_pick(w2, m23, "red", Rng.derive_stream(seed, 0, "draft|0"), Ai.profile_for("general"), {"red": 8, "blue": 8, "green": 8}, ["blue", "green"])] = true
	report.call(again and seen.size() >= 3 and advised.size() == 1,
		"an AI's claim is taken by lot among its near-best, and the same seed takes the same one (%d different capitals over 20 wars; %d under rules 23); the advisor always gives the one" % [seen.size(), old.size()])
	var same26 := true
	var wp: Types.World = Setup.draft_world(_war_map("known24", 24), _seats(3), 410)
	for seed in range(410, 430):
		var c23: String = Ai.draft_pick(wp, _war_map("known24", 23), "red", Rng.derive_stream(seed, 0, "draft|0"), Ai.profile_for("general"), {"red": 8, "blue": 8, "green": 8}, ["blue", "green"])
		var c24: String = Ai.draft_pick(wp, _war_map("known24", 24), "red", Rng.derive_stream(seed, 0, "draft|0"), Ai.profile_for("general"), {"red": 8, "blue": 8, "green": 8}, ["blue", "green"])
		same26 = same26 and c23 == c24
	report.call(same26, "in a war for points an AI claims as v2.6's did: the same land as under rules 23, every one of 20 wars")
	## the advisor's PICK for a human's first claim comes from the same place
	var s: Node = Session.new()
	s.instant = false ## (an instant session claims every land at once, the human's too)
	tree.root.add_child(s)
	s.new_game({"map": "res://maps/known24.json", "seed": 402, "length": "short", "deal": "draft", "seats": [
		{"id": "red", "name": "You", "kind": "human", "ai": ""}, {"id": "blue", "name": "Hask", "kind": "ai", "ai": "hask"}, {"id": "green", "name": "Imre", "kind": "ai", "ai": "imre"}]})
	var guard := 0
	while s.drafting() and s.draft_turn() != "red" and guard < 30:
		s.ai_claim()
		guard += 1
	var pick: String = s.draft_pick_for("red") if s.draft_turn() == "red" else ""
	report.call(pick != "" and MapLib.neighbors(s.map, pick).size() <= 3, "the advisor's pick for your capital has few borders too (%s, %d)" % [pick, MapLib.neighbors(s.map, pick).size() if pick != "" else -1])
	s.queue_free()


func _capital_at_deployment(report: Callable, tree: SceneTree) -> void:
	## a Capital war with lands claimed in turn names its capitals at deployment, sealed and at once: the last to
	## claim no longer places his knowing where everyone else's stands. Every other war keeps the first claim.
	var m: Types.MapDef = _war_map("known24", 24, "capitals")
	var w: Types.World = Autoplay.draft_deal(m, _seats(4), 500, {})
	var none := true
	for pid in MapLib.living_player_ids(w):
		none = none and (w.players[pid] as Types.PlayerState).capital == ""
	Setup.apply_opening(w, m, {})
	var all := true
	for pid in MapLib.living_player_ids(w):
		all = all and MapLib.capital_of(w, m, pid) != ""
	var md: Types.MapDef = _war_map("known24", 24)
	var wd: Types.World = Autoplay.draft_deal(md, _seats(4), 500, {})
	var first := true
	for pid in MapLib.living_player_ids(wd):
		first = first and (wd.players[pid] as Types.PlayerState).capital != ""
	report.call(none and all and first, "a Capital war's capitals are named at deployment, all at once; in a war for points the first claim is still the capital")
	var s: Node = Session.new()
	s.instant = false
	tree.root.add_child(s)
	s.new_game({"map": "res://maps/known24.json", "seed": 501, "length": "short", "deal": "draft", "victory": "capitals", "seats": [
		{"id": "red", "name": "You", "kind": "human", "ai": ""}, {"id": "blue", "name": "Hask", "kind": "ai", "ai": "hask"}, {"id": "green", "name": "Imre", "kind": "ai", "ai": "imre"}]})
	var guard := 0
	while s.drafting() and guard < 40:
		if s.draft_turn() == "red":
			s.claim(s.draft_pick_for("red"))
		else:
			s.ai_claim()
		guard += 1
	if s.phase == Session.Phase.PASS:
		s.seated()
	report.call(s.phase == Session.Phase.OPENING and s.capital_choosable() and (s.world.players["red"] as Types.PlayerState).capital == "",
		"and the human names his on the deployment screen, as after a random deal (phase %d)" % s.phase)
	s.queue_free()


func _avg(xs: Array) -> float:
	var sum := 0.0
	for x in xs:
		sum += float(x)
	return sum / maxf(1.0, float(xs.size()))



func _to_go(w: Types.World, m: Types.MapDef, pid: String) -> int:
	var p: Dictionary = Victory.progress(w, m, pid)
	return int(p["of"]) - int(p["done"])


func _next_best(scores: Dictionary, winner: String) -> int:
	var best := 0
	for pid in scores.keys():
		if str(pid) != winner:
			best = maxi(best, int(scores[pid]))
	return best
