## Every word on every screen a probe visits, checked as it goes (v2.11): `PROBE_ARGS=--audit ./scripts/probes.sh …`.
## A few times a second it walks what is on screen and says, once each:
##   AUDIT off   words that run past the window (and aren't in a scroll)
##   AUDIT cut   words cut by their own box ("Reinforcem…") or by a parent that clips
##   AUDIT over  two pieces of text written over each other by the same screen
##   AUDIT small words under 11 px as the window shows them
## Findings, not facts: some are by design (a name shortened on purpose), so a probe doesn't fail on them; read them with
##   grep -h AUDIT $SHOT_DIR/*/probe.log | sort | uniq -c | sort -rn
## What a Control draws itself in _draw isn't seen.
extends Node

const EVERY := 12 ## frames between looks
const SMALL := 11.0

var _seen := {}
var _held := {} ## what the last look found: a finding has to stand two looks running (a tween passing isn't one)
var _n := 0


func _process(_d: float) -> void:
	_n += 1
	if _n % EVERY == 0:
		_look()


func _look() -> void:
	var texts: Array = []
	_walk(get_tree().root, 1.0, null, null, null, texts)
	var view: Rect2 = get_viewport().get_visible_rect()
	var px: float = get_window().get_final_transform().get_scale().x if get_window() != null else 1.0
	var now := {}
	var by := {}
	for t in texts:
		var r: Rect2 = t["rect"]
		var where: String = t["where"]
		var words: String = str(t["text"]).replace("\n", " / ").left(60)
		if not t["scroll"] and not view.grow(1.0).encloses(r):
			now["off  %s: \"%s\" %s" % [where, _plain(words), str(Rect2i(r))]] = "off|%s|%s" % [where, _plain(words)]
		if t["cut"] != "":
			now["cut  %s: \"%s\" (%s)" % [where, words, t["cut"]]] = "cut|%s|%s" % [where, _plain(words)]
		if float(t["fs"]) * px < SMALL:
			now["small %s: \"%s\" %.1f px" % [where, words, float(t["fs"]) * px]] = "small|%s|%s" % [where, _plain(words)]
		if not by.has(t["host"]):
			by[t["host"]] = []
		by[t["host"]].append(t)
	for h in by:
		var l: Array = by[h]
		if l.size() > 250:
			continue
		for i in l.size():
			for j in range(i + 1, l.size()):
				var x: Rect2 = _ink(l[i]["rect"]).intersection(_ink(l[j]["rect"]))
				if x.size.x > 4.0 and x.size.y > 3.0:
					var a: String = str(l[i]["text"]).left(34).replace("\n", " / ")
					var b: String = str(l[j]["text"]).left(34).replace("\n", " / ")
					now["over %s: \"%s\" and \"%s\"" % [l[i]["where"], a, b]] = "over|%s|%s|%s" % [l[i]["where"], _plain(a), _plain(b)]
	for k in now:
		var id: String = now[k]
		if _held.has(id) and not _seen.has(id):
			_seen[id] = true
			print("AUDIT ", k)
	_held = {}
	for k in now:
		_held[now[k]] = true


static func _ink(r: Rect2) -> Rect2:
	## the letters, without the air above and below them in their line
	var air: float = minf(r.size.y * 0.24, 14.0)
	return Rect2(r.position + Vector2(0, air), r.size - Vector2(0, 2.0 * air))


static func _plain(s: String) -> String:
	return RegEx.create_from_string("\\d+").sub(s, "#", true)


func _walk(n: Node, a: float, host: Node, clip: Variant, scroll: Variant, out: Array) -> void:
	for c in n.get_children():
		if c is Window:
			continue ## (a popup, a tooltip: its own window)
		var al: float = a
		var h: Node = host
		var cl: Variant = clip
		var sc: Variant = scroll
		if c is CanvasItem:
			if not (c as CanvasItem).visible:
				continue
			al *= (c as CanvasItem).modulate.a
			if al < 0.5:
				continue
			if (c as CanvasItem).top_level:
				h = c
				cl = null
		elif c is CanvasLayer and not (c as CanvasLayer).visible:
			continue
		if c.get_script() != null:
			h = c
		if c is ScrollContainer:
			var sr: Rect2 = (c as Control).get_global_rect()
			sc = sr.intersection(sc as Rect2) if sc is Rect2 else sr
		elif c is Control and (c as Control).clip_contents:
			cl = (c as Control).get_global_rect()
		if c is Label or c is Button:
			_text(c, al, h, cl, sc, out)
		_walk(c, al, h, cl, sc, out)


func _text(c: Control, a: float, host: Node, clip: Variant, scroll: Variant, out: Array) -> void:
	if str(c.get("text")).strip_edges() == "" or a * c.self_modulate.a < 0.5 or c.size.x < 1.0:
		return
	var tr: Transform2D = c.get_global_transform()
	if absf(tr.get_scale().x - 1.0) > 0.02 or absf(tr.get_rotation()) > 0.01:
		return ## (mid-pop)
	if (c as Control).get_theme_color("font_color").a * a < 0.35:
		return
	var f: Font = c.get_theme_font("font")
	var fs: int = c.get_theme_font_size("font_size")
	var box := Rect2(Vector2.ZERO, c.size)
	var words: String = str(c.get("text"))
	var cut := ""
	var w: float
	var ht: float
	if c is Label and (c as Label).autowrap_mode != TextServer.AUTOWRAP_OFF:
		var m: Vector2 = f.get_multiline_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, c.size.x, fs)
		w = minf(m.x, c.size.x)
		ht = minf(float((c as Label).get_visible_line_count()) * (c as Label).get_line_height(), c.size.y)
		if (c as Label).get_visible_line_count() < (c as Label).get_line_count():
			cut = "%d of %d lines" % [(c as Label).get_visible_line_count(), (c as Label).get_line_count()]
	else:
		w = 0.0
		for ln in words.split("\n"):
			w = maxf(w, f.get_string_size(ln, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
		ht = f.get_height(fs) * float(words.split("\n").size())
		if bool(c.get("clip_text")) or int(c.get("text_overrun_behavior")) != TextServer.OVERRUN_NO_TRIMMING:
			if w > c.size.x + 1.5:
				cut = "%d px of words in %d" % [int(w), int(c.size.x)]
			w = minf(w, c.size.x)
	var al: int = int(c.get("horizontal_alignment")) if c is Label else int((c as Button).alignment)
	var x: float = (c.size.x - w) * 0.5 if al == HORIZONTAL_ALIGNMENT_CENTER else (c.size.x - w if al == HORIZONTAL_ALIGNMENT_RIGHT else 0.0)
	var va: int = int(c.get("vertical_alignment")) if c is Label else VERTICAL_ALIGNMENT_CENTER
	var y: float = (c.size.y - ht) * 0.5 if va == VERTICAL_ALIGNMENT_CENTER else (c.size.y - ht if va == VERTICAL_ALIGNMENT_BOTTOM else 0.0)
	var r: Rect2 = tr * Rect2(x, y, w, ht)
	if scroll is Rect2:
		r = r.intersection(scroll as Rect2) ## (what is scrolled out of sight is nowhere)
		if r.size.y < 4.0:
			return
	if clip is Rect2 and not scroll is Rect2 and not (clip as Rect2).grow(2.0).encloses(r):
		if not (clip as Rect2).intersects(r):
			return
		cut = "clipped by its frame"
	var where: String = host.get_script().resource_path.get_file() if host != null and host.get_script() != null and host.get_script().resource_path != "" else (str(host.name) if host != null else "?")
	out.append({"rect": r, "text": words, "fs": fs, "host": host.get_instance_id() if host != null else 0, "where": where, "scroll": scroll is Rect2, "cut": cut})
