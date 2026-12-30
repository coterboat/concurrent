## v2.9 (pitch 1, "Open doors, live"; the newcomers' worst losses were walk-ins: r3 H1 "I could not see how to defend
## and attack at once"): while orders are written, each land the sheet leaves for the taking shows a faint dashed arrow
## from the rival land that could bring the most against it, "up to N?" at its head. It changes as the sheet does
## (more men sent, fewer kept: the board redraws on every change). The lands are the seal's walk-in warning's
## (BoardFacts.walk_ins on the world as it will stand once sealed, as Counsel.left_open asks of the advisor's plan),
## so what the seal will warn of is on the map before the seal.
## Public information only: what a rival could march from his lands beside it, and the most he could place there
## (BoardFacts.threat_on), never what any rival has ordered. A possible walk-in, not a certain one: faint, dashed, a
## question mark, "could". At most MOST arrows, the worst first (a capital, then the road home, then the widest gap),
## so a big map is not covered in them. Settings: "Open doors" (on by default: it is what the newcomers lacked).
## In a tutorial war the doors come with the sword plates' lesson (Tutorial.marks).
extends RefCounted

const Session := preload("res://game/core/session.gd")
const BoardFacts := preload("res://game/core/board_facts.gd")
const Tutorial := preload("res://game/core/tutorial.gd")
const Style := preload("res://game/core/style.gd")

const MOST := 3
const ALPHA := 0.34 ## the arrow's strength: under a sheet's own arrows (1.0) and last round's ghosts (0.22..0.42)


static func of(s: Node, on: bool) -> Array:
	## [{land, from, by, max, left}] for the board, worst first, at most MOST
	if not on or s == null or s.world == null or s.phase != Session.Phase.PLANNING or s.plan_step != "orders":
		return []
	if s.sheet().packets.is_empty():
		return []
	var t: Dictionary = Tutorial.marks(s)
	if not t.is_empty() and not bool(t.get("threat", true)):
		return []
	var out: Array = []
	for o in BoardFacts.walk_ins(s.projected_world(), s.map, s.planner, s.sheet()):
		if str(o.get("from", "")) == "":
			continue
		out.append({"land": str(o["land"]), "from": str(o["from"]), "by": str(o["by"]), "max": int(o["max"]), "left": int(o["left"])})
		if out.size() >= MOST:
			break
	return out


static func words(max_n: int) -> String:
	## the arrow's head: a question, never a count of men who are coming
	return "up to %d?" % max_n


static func draw(b: Control, ci: CanvasItem) -> void:
	b.drawn_doors = {}
	if b.doors.is_empty():
		return
	var f: Font = Style.font("italic")
	var fs: int = int(clampf(b.token_radius() * 0.7, 14.0, 18.0))
	var a: float = ALPHA * (0.85 + 0.15 * sin(b.now() * 2.2))
	for d in b.doors:
		var land: String = str(d["land"])
		var from: String = str(d["from"])
		var end: Vector2 = b._draw_arrow(ci, from, land, -1, str(d["by"]), "", "move", a, false)
		if end == Vector2.INF:
			continue
		var txt: String = words(int(d["max"]))
		var col: Color = Style.seat_color(str(d["by"])).lightened(0.35)
		var mid: Vector2 = b.anchor(from).lerp(b.anchor(land), 0.5)
		var sz: Vector2 = f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
		## v2.11 ("up to 24?" half behind a land's name and his own column's count): beside the road, on the side and at the
		## height that covers least of the names, the tokens and the road's middle
		var side: Vector2 = (b.anchor(land) - b.anchor(from)).normalized().orthogonal()
		var keep: Array = b.token_boxes(true, true)
		keep.append(Rect2(mid - Vector2(18, 18), Vector2(36, 36)))
		keep.append_array(b.drawn_bonus.values())
		keep.append_array(b.badges_before) ## (round eleven: "to 11?" under his own column's count on the next road)
		var at: Vector2 = mid + Vector2(-sz.x * 0.5, -b.token_radius() * 0.4)
		var least := INF
		for off in [0.0, 1.0, -1.0, 1.6, -1.6, 2.3, -2.3]:
			var c: Vector2 = mid + side * off * (sz.x * 0.5 * absf(side.x) + b.token_radius() * 0.8)
			var box := Rect2(c - Vector2(sz.x * 0.5 + 2.0, fs * 0.6), Vector2(sz.x + 4.0, fs * 1.2))
			var cost: float = absf(off) * 4.0
			for k in keep:
				cost += (k as Rect2).intersection(box).get_area()
			if cost < least:
				least = cost
				at = Vector2(box.position.x + 2.0, c.y + fs * 0.35)
		## (the arrow is faint; its words are not: a question has to be read to be a question)
		## v2.11 (round eleven: "near unreadable", Quill's green words on his green land, under a fallen capital's smoke): on
		## the dark plate the map's other numbers stand on, his colour round it, and over the smoke
		b._late.append(_say.bind(f, at, txt, fs, sz, col))
		b.drawn_doors[land] = {"from": from, "by": str(d["by"]), "max": int(d["max"]), "text": txt, "alpha": a,
			"rect": Rect2(at - Vector2(2.0, fs * 0.95), Vector2(sz.x + 4.0, fs * 1.2))}


static func _say(ci: CanvasItem, f: Font, at: Vector2, txt: String, fs: int, sz: Vector2, col: Color) -> void:
	var plate := Rect2(at - Vector2(4.0, fs * 0.95), Vector2(sz.x + 8.0, fs * 1.28))
	ci.draw_rect(plate, Color(0.06, 0.05, 0.05, 0.82))
	ci.draw_rect(plate, Color(col, 0.75), false, 1.0)
	ci.draw_string(f, at, txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1.0, 0.95, 0.84))
