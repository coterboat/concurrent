## Who made it, and what it is made with (v2.11, the finish lane): opened by the title's Credits, beside the version.
## Two pages: the credits, and the licences the game is shipped under. The second is what the parts ask of a game that
## carries them: Godot's MIT notice and its libraries' (read from the engine itself, so an engine update keeps them
## true), and the two typefaces' SIL Open Font License (assets/fonts/OFL-*.txt, in the export's include filter).
extends Control

const Style := preload("res://game/core/style.gd")

const FONTS := [["Cinzel", "res://assets/fonts/OFL-Cinzel.txt"], ["Alegreya Sans", "res://assets/fonts/OFL-AlegreyaSans.txt"]]
const COL := 760.0

## [what, who]. No name here that the repo doesn't carry
const CREDITS := [
	["Design and direction", "Alex Cote"],
	["Programming and writing", "Alex Cote, with Claude (Anthropic)"],
	["Art, music and film", "made with Ludo.ai"],
	["Voices and sound", "made with Ludo.ai and ElevenLabs"],
	["Playtesting", "the first commanders at the table, and the playtest bots"],
	["Typefaces", "Cinzel, by the Cinzel Project Authors\nAlegreya Sans, by the Alegreya Sans Project Authors"],
	["Engine", "Godot Engine, by Juan Linietsky, Ariel Manzur and contributors"],
]

var main: Control
var licences := false ## which page is up
var _scroll: ScrollContainer
var _tabs: Array = []


func _ready() -> void:
	add_to_group("veil")
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := TextureRect.new()
	bg.texture = Style.tex("res://assets/art/splash_title.webp")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(bg)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.86)
	dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(dim)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, 48)
	add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 20)
	m.add_child(v)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 14)
	v.add_child(head)
	head.add_child(Style.label("Credits", 44, Style.CREAM, "display"))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(sp)
	for t in [["Credits", false], ["Licences", true]]:
		var b := Style.chip(str(t[0]), func(): show_page(bool(t[1])), Style.CREAM, 18)
		b.name = "Tab" + str(t[0])
		b.custom_minimum_size = Vector2(130, 48)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_tabs.append(b)
		head.add_child(b)
	head.add_child(Style.button("Back", func(): _close(), 140))
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(_scroll)
	show_page(licences)


func show_page(which: bool) -> void:
	licences = which
	for c in _scroll.get_children():
		_scroll.remove_child(c)
		c.queue_free()
	_tabs[0].modulate = Color(1, 1, 1, 0.6 if which else 1.0)
	_tabs[1].modulate = Color(1, 1, 1, 1.0 if which else 0.6)
	_scroll.add_child(_licences_page() if which else _credits_page())
	_scroll.scroll_vertical = 0


func _credits_page() -> Control:
	var c := CenterContainer.new()
	c.name = "CreditsPage"
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	v.custom_minimum_size = Vector2(COL, 0)
	c.add_child(v)
	var nm := Style.label("CONCURRENT", 60, Style.CREAM, "display")
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(nm)
	var tag := Style.label("A SameTime conquest game  ·  %s" % (str(main.VERSION) if main != null else ""), 20, Style.PARCH, "italic")
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(tag)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 10)
	v.add_child(gap)
	for r in CREDITS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 26)
		v.add_child(row)
		var what := Style.label(str(r[0]), 20, Style.GOLD, "italic")
		what.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		what.custom_minimum_size = Vector2(COL * 0.36, 0)
		what.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(what)
		var who := Style.label(str(r[1]), 21, Style.CREAM)
		who.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(who)
	return c


static func licence_text() -> String:
	## Godot's own notice, the typefaces', then every library the engine carries and the licences they name
	var out: Array = ["GODOT ENGINE\n\nThis game uses Godot Engine, available under the following license:\n\n" + Engine.get_license_text().strip_edges()]
	for f in FONTS:
		out.append("%s (TYPEFACE)\n\n%s" % [str(f[0]).to_upper(), FileAccess.get_file_as_string(str(f[1])).strip_edges()])
	var parts := "THE ENGINE'S LIBRARIES\n"
	for c in Engine.get_copyright_info():
		parts += "\n%s" % str(c["name"])
		for part in c["parts"]:
			parts += "\n    © %s\n    License: %s" % ["\n    © ".join(PackedStringArray(part["copyright"])), str(part["license"])]
		parts += "\n"
	out.append(parts)
	var full: Dictionary = Engine.get_license_info()
	for k in full.keys():
		out.append("LICENSE: %s\n\n%s" % [str(k), str(full[k]).strip_edges()])
	return ("\n\n" + "—".repeat(24) + "\n\n").join(PackedStringArray(out))


func _licences_page() -> Control:
	var t := RichTextLabel.new()
	t.name = "LicencesPage"
	t.bbcode_enabled = false
	t.fit_content = true
	t.scroll_active = false
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.mouse_filter = Control.MOUSE_FILTER_PASS
	t.add_theme_font_override("normal_font", Style.font("body"))
	t.add_theme_font_size_override("normal_font_size", 17)
	t.add_theme_color_override("default_color", Style.PARCH)
	t.text = licence_text()
	return t


func _close() -> void:
	main.show_title()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE:
				_close()
			KEY_LEFT:
				show_page(false)
			KEY_RIGHT:
				show_page(true)
			KEY_DOWN, KEY_PAGEDOWN:
				_scroll.scroll_vertical += 400 if event.keycode == KEY_PAGEDOWN else 60
			KEY_UP, KEY_PAGEUP:
				_scroll.scroll_vertical -= 400 if event.keycode == KEY_PAGEUP else 60
			_:
				return
		get_viewport().set_input_as_handled()
