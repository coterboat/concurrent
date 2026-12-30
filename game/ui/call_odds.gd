## v2.11 (round ten's Secret-orders player): the odds a battle's call plate quotes in a fight of several fronts, peeled
## out of battle_theater.gd. Two faults of one kind, both true sums of the wrong fight:
##   "From here: near certain, 100% to take it", with Quill's 8 storming the same land beside him: the 100% was the
##       defenders' fall; then the victors fight, and that was 76%.
##   "50% -> 0%, back to 50%", asking a defender for Fortune: his man against one of Oren's two columns. Against both,
##       as the battle was fought and the bar above it counted, he'd had 60% and would be back to it.
## Display only: no battle is fought by any of this (the officers' calls and Fortune's ledger keep the engine's own).
extends RefCounted

const Combat := preload("res://engine/combat.gd")
const Rng := preload("res://engine/rng.gd")

const TRIALS := 600 ## a storm of rivals played out this many times, from a fixed seed: within 2 points
const SCRAMBLE_TRIALS := 1000 ## three armies or more over a fallen land

static var _memo := {}


static func last_standing(sizes: Array) -> Array:
	## each army's chance to be the last one standing over a fallen land. Two of them are a field battle, and that is
	## counted exactly (240 throws said 76% of a fight worth 82%); three or more are played out
	var up: Array = range(sizes.size()).filter(func(i): return int(sizes[i]) > 0)
	if up.size() != 2:
		return Combat.scramble_odds(sizes, SCRAMBLE_TRIALS)
	var out: Array = sizes.map(func(_n): return 0.0)
	var p: float = duel(int(sizes[up[0]]), int(sizes[up[1]]))
	out[up[0]] = p
	out[up[1]] = 1.0 - p
	return out


static func duel(a: int, b: int) -> float:
	## two armies over a fallen land: a volley each, an even one costs nobody (Combat.scramble with two in it)
	if a <= 0 or b <= 0:
		return 1.0 if a > 0 else 0.0
	var row: Array = [] ## row[y]: the odds with x men against y, x built up a man at a time
	for y in range(0, b + 1):
		row.append(0.0)
	for x in range(1, a + 1):
		var next: Array = [1.0]
		for y in range(1, b + 1):
			var p: float = Combat.volley_step(x, y, false)
			next.append(p * float(next[y - 1]) + (1.0 - p) * float(row[y]))
		row = next
	return float(row[b])


static func storm(fronts: Array, d: int, fort: int = 0) -> Dictionary:
	## fronts: [[pid, men]] still in the fight, d: the defenders. {"falls": the odds the land falls, "takes": {pid: the
	## odds he is the one left holding it}, "rivals": how many commanders storm it}
	var by := {}
	var sizes: Array = []
	for f in fronts:
		if int(f[1]) > 0:
			by[str(f[0])] = int(by.get(str(f[0]), 0)) + int(f[1])
			sizes.append(int(f[1]))
	var out := {"falls": 0.0, "takes": {}, "rivals": by.size()}
	if by.is_empty():
		return out
	if by.size() == 1:
		out["falls"] = Combat.fronts_capture_rate(sizes, d, Combat.MODE_VOLLEYS, fort)
		out["takes"][by.keys()[0]] = out["falls"]
		return out
	if d <= 0:
		out["falls"] = 1.0
		var w: Array = last_standing(by.values())
		for i in by.size():
			out["takes"][by.keys()[i]] = w[i]
		return out
	var key: String = "%s|%d|%d|%d" % [str(fronts), d, fort, Combat.line]
	if _memo.has(key):
		return (_memo[key] as Dictionary).duplicate(true)
	var rng: RefCounted = Rng.new(2_000_003 + d * 7919 + sizes.size())
	var pids: Array = by.keys()
	var takes: Array = pids.map(func(_p): return 0.0)
	var ends := {} ## who stood over it, with how many: [times, sizes]
	for t in TRIALS:
		var left: Array = fronts.map(func(f): return int(f[1]))
		var dl := d
		while dl > 0 and left.any(func(n): return int(n) > 0):
			var loss := 0
			for i in left.size():
				if int(left[i]) <= 0:
					continue
				var sa := 0
				var sb := 0
				while true:
					sa = Combat.VOLLEY_DIE * rng.roll_d6() + Combat.fire(int(left[i]))
					sb = Combat.VOLLEY_DIE * rng.roll_d6() + Combat.fire(dl, fort)
					if sa != sb or not Combat.refire:
						break
				if sa > sb:
					loss += 1
				elif sb > sa:
					left[i] = int(left[i]) - 1
			dl -= loss
		if dl > 0:
			continue
		var stood: Array = pids.map(func(_p): return 0)
		for i in left.size():
			var k: int = pids.find(str(fronts[i][0]))
			stood[k] = int(stood[k]) + int(left[i])
		if stood.all(func(n): return int(n) == 0):
			continue
		var ek: String = str(stood)
		if not ends.has(ek):
			ends[ek] = [0, stood]
		ends[ek][0] = int(ends[ek][0]) + 1
	for ek in ends.keys():
		var st: Array = ends[ek][1]
		var n_up: int = st.filter(func(n): return int(n) > 0).size()
		var odds: Array = last_standing(st) if n_up <= 2 else Combat.scramble_odds(st, 60)
		for i in st.size():
			takes[i] = float(takes[i]) + float(ends[ek][0]) * float(odds[i])
	out["falls"] = Combat.fronts_capture_rate(sizes, d, Combat.MODE_VOLLEYS, fort) ## (exact, and the bar's own figure)
	for i in pids.size():
		out["takes"][pids[i]] = float(takes[i]) / float(TRIALS)
	if _memo.size() > 2000:
		_memo.clear()
	_memo[key] = out.duplicate(true)
	return out
