## v2.8 the shell (docs/v28/shell.md), as facts:
## 1. eight maps on the New War screen: every card holds its words at 1440×900, Large text (1252×783) and a
##    1366×768 laptop, every name whole on one line (the eighth is the 1812 map when it's in the build, a
##    stand-in of this probe's own until then), and a name too long for its card is drawn smaller, all alike
##   SHOT_DIR=/dir ./scripts/shot.sh v28s
extends RefCounted

const Session := preload("res://game/core/session.gd")
const Style := preload("res://game/core/style.gd")
const TitleScreen := preload("res://game/ui/title_screen.gd")
const SetupScreen := preload("res://game/ui/setup_screen.gd")
const HowToScreen := preload("res://game/ui/howto_screen.gd")
const Rules := preload("res://game/core/rules.gd")
const Types := preload("res://engine/types.gd")

const SAVE := "user://v28s_savegame.json" ## (user:// is every worktree's: a save of this probe's own)
const STAND_IN := "res://maps/v28s_eighth_map.json" ## (no such file: the stand-in's MapDef is handed to the screen)
## [the window as the game gets it, its text size, a name]
const SCREENS := [
	[Vector2i(1440, 900), 1.0, "1440"],
	[Vector2i(1440, 900), 1.15, "large"],
	[Vector2i(1366, 705), 1.15, "laptop"],
]

var p
var main: Control


func run(probe) -> void:
	p = probe
	Session.SAVE_PATH = SAVE
	_no_save()
	Settings.data["speed"] = "fast"
	Settings.data["battles"] = "off"
	Settings.data["last_setup"] = {}
	main = load("res://game/main.tscn").instantiate()
	p.get_tree().root.add_child(main)
	await p.frames(5)
	p.get_window().min_size = Vector2i(200, 200)
	await _maps()
	p.lap("eight maps")
	Settings.data["ui_scale"] = 1.0
	Settings.apply()
	p.get_window().size = Vector2i(1440, 900)
	Settings.data["last_setup"] = {}
	_no_save()
	p.log("v28s probe done")


# ------------------------------------------------------------------ eight maps

func _eighth() -> String:
	## the 1812 map when it's among the screen's own, else this probe's stand-in
	var all: Array = SetupScreen.MAPS.duplicate() ## (a const's index past its end is a parse error)
	return str(all[7]) if all.size() >= 8 else STAND_IN


func _stand_in() -> Types.MapDef:
	## an eighth map as big as the 1812 one is to be (two to six commanders, a long name, a long blurb), on the
	## Wide World's ground
	var m: Types.MapDef = Types.MapDef.from_file("res://maps/world30.json")
	m.display_name = "Europe and the Seas, 1812"
	m.min_players = 2
	m.max_players = 6
	m.blurb = "The Continent in the year of the march on Moscow, and the seas around it: fleets carry armies over the Channel, the Baltic and the Mediterranean, and the Atlantic to the Americas. From two commanders to six."
	return m


func _show_setup() -> Control:
	var s: Control = SetupScreen.new()
	s.main = main
	if _eighth() == STAND_IN:
		s.maps.append(STAND_IN)
		s._mapdefs[STAND_IN] = _stand_in()
	main._swap(s, "forward")
	await p.frames(12)
	return s


func _maps() -> void:
	for sc in SCREENS:
		var tag: String = str(sc[2])
		p.get_window().size = sc[0]
		Settings.data["ui_scale"] = float(sc[1])
		Settings.apply()
		await p.frames(8)
		Settings.data["last_setup"] = {"map": "res://maps/known24.json", "length": "standard", "timer": 0, "rules": Rules.values_of("standard"), "seats": [
			{"kind": "human", "name": "Dad", "ai": ""}, {"kind": "ai", "name": "Captain Oren", "ai": "oren"}, {"kind": "ai", "name": "Governor Quill", "ai": "quill"}]}
		var cw: Control = await _show_setup()
		var eighth: String = _eighth()
		var spilt: Array = _spilt(cw)
		p.ok(cw.maps.size() == 8 and cw._map_cards.size() == 8 and cw.maps[7] == eighth and spilt.is_empty(),
			"%s: eight maps (the eighth %s), every card holding its words, the names %s at %d px (%s)" % [tag,
			"\"%s\"" % cw._mapdefs[eighth].display_name + (" (a stand-in)" if eighth == STAND_IN else ""),
			"across the top" if cw.cards_narrow else "beside the pictures", cw.name_px, "; ".join(spilt) if not spilt.is_empty() else "all whole"])
		## (the names are drawn at their full size unless one wouldn't fit)
		var longest := 0.0
		for path in cw.maps:
			var nl: Label = cw.card_words(path)["name"]
			longest = maxf(longest, SetupScreen.text_width_at(nl, nl.text, SetupScreen.NAME_PX))
		var room: float = cw._map_list.size.x - 2.0 * SetupScreen.CARD_PAD - 2.0
		p.ok(cw.name_px == SetupScreen.NAME_PX or (cw.cards_narrow and longest > room),
			"%s: the names at %d px, smaller only where the longest (%.0f px at %d) is wider than the card (%.0f)" % [tag, cw.name_px, longest, SetupScreen.NAME_PX, room])
		await _on_screen("%s: the New War screen with eight maps" % tag, "v28s_%s_setup_maps" % tag)
		## the eighth at the foot of the list, chosen and scrolled to: its card whole in the list
		var card: Button = cw._map_cards[eighth]
		var scroll: ScrollContainer = card.get_parent().get_parent()
		card.pressed.emit()
		await p.frames(2)
		scroll.ensure_control_visible(card)
		await p.frames(6)
		var whole: bool = scroll.get_global_rect().encloses(card.get_global_rect().grow(-1.0))
		p.ok(whole and card.button_pressed and cw.map_path == eighth and card.get_index() == 7,
			"%s: the eighth map last in the list, chosen, its card whole when scrolled to" % tag)
		await _snap("v28s_%s_setup_eighth" % tag)
		## a name longer than any card is wide: every name drawn smaller, all alike, each whole on one line
		if tag == "large":
			var nl8: Label = cw.card_words(eighth)["name"]
			var was: String = nl8.text
			var px_was: int = cw.name_px
			nl8.text = "The Continent and the Oceans, 1812"
			cw._fit_cards()
			await p.frames(6)
			var long_bad: Array = _spilt(cw)
			var alike := true
			for path in cw.maps:
				alike = alike and (cw.card_words(path)["name"] as Label).get_theme_font_size("font_size") == cw.name_px
			p.ok(cw.cards_narrow and cw.name_px < SetupScreen.NAME_PX and cw.name_px >= SetupScreen.NAME_LEAST and alike and long_bad.is_empty(),
				"%s: a name longer than the card (\"%s\") draws every name at %d px, each whole (%s)" % [tag, nl8.text, cw.name_px, "; ".join(long_bad) if not long_bad.is_empty() else "all whole"])
			await _snap("v28s_%s_setup_long_name" % tag)
			nl8.text = was
			cw._fit_cards()
			await p.frames(6)
			p.ok(cw.name_px == px_was and _spilt(cw).is_empty(), "%s: its own name back, the names at %d px again" % [tag, cw.name_px])


func _spilt(cw: Control) -> Array:
	## every card that doesn't hold its words: its name on one line, its labels inside the card and the list, none cut
	var out: Array = []
	var any: Button = cw._map_cards.values()[0]
	var list_r: Rect2 = (any.get_parent().get_parent() as Control).get_global_rect()
	for path in cw.maps:
		var card: Button = cw._map_cards[path]
		var cr: Rect2 = card.get_global_rect().grow(1.0)
		var lw: Dictionary = cw.card_words(path)
		var nl: Label = lw["name"]
		var why: Array = []
		if nl.get_line_count() > 1 or SetupScreen.text_width(nl, nl.text) > nl.size.x + 1.0:
			why.append("its name on %d lines" % nl.get_line_count())
		if not cw.cards_narrow and (lw["facts"] as Label).get_line_count() > 1:
			why.append("its facts on %d lines beside the picture" % (lw["facts"] as Label).get_line_count())
		for k in ["name", "facts", "blurb"]:
			var l: Label = lw[k]
			var r: Rect2 = l.get_global_rect()
			if r.position.x < cr.position.x or r.end.x > cr.end.x or r.end.y > cr.end.y or r.end.x > list_r.end.x + 1.0:
				why.append("its %s past the card" % k)
			elif l.get_visible_line_count() < l.get_line_count() or l.get_combined_minimum_size().y > l.size.y + 1.0:
				why.append("its %s cut" % k)
		if not why.is_empty():
			out.append("%s: %s" % [cw._mapdefs[path].display_name, ", ".join(why)])
	return out


# ------------------------------------------------------------------ on the screen

func _on_screen(what: String, shot: String) -> void:
	await RenderingServer.frame_post_draw
	var bad: Array = _off_screen()
	p.ok(bad.is_empty(), "%s: nothing runs off the screen (%s)" % [what, "; ".join(bad.slice(0, 3)) if not bad.is_empty() else "all on it"])
	await _snap(shot)


func _off_screen() -> Array:
	## (as v27s's: every visible control's box inside the screen; a backdrop as big as the screen is let off, and
	## what a scroll or a clipping parent holds; 8 px of grace)
	var out: Array = []
	var vis: Rect2 = main.get_viewport().get_visible_rect()
	_walk(p.get_tree().root, vis.grow(8.0), out)
	return out


func _walk(n: Node, vis: Rect2, out: Array) -> void:
	if n is CanvasItem and (not (n as CanvasItem).visible or (n as CanvasItem).modulate.a < 0.05):
		return
	if n is ScrollContainer or (n is Window and n != p.get_window()):
		return
	if n is Control:
		var r: Rect2 = (n as Control).get_global_rect()
		var backdrop: bool = r.size.x >= vis.size.x * 0.9 and r.size.y >= vis.size.y * 0.9
		if r.size.x > 2 and r.size.y > 2 and not backdrop and not vis.encloses(r) and not _clipped(n as Control, vis):
			var txt: Variant = n.get("text")
			out.append("%s %s%s" % [n.get_class(), str(Rect2i(r)), (" '" + str(txt).left(20) + "'") if txt != null and str(txt) != "" else ""])
	for c in n.get_children():
		_walk(c, vis, out)


func _clipped(c: Control, vis: Rect2) -> bool:
	var q: Node = c.get_parent()
	while q != null:
		if q is Control and (q as Control).clip_contents:
			return vis.encloses((q as Control).get_global_rect())
		q = q.get_parent()
	return false


func _no_save() -> void:
	for f in [SAVE, SAVE + ".part", SAVE.get_basename() + ".unreadable.json"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))


func _snap(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = p.get_viewport().get_texture().get_image()
	img.save_png(OS.get_environment("SHOT_DIR") + "/" + name + ".png")
