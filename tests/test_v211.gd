## v2.11, the finish lane: what a finished game has to have, as facts (docs/v210/FINISHED.md).
extends RefCounted

const SettingsPanel := "res://game/ui/settings_panel.gd"
## art hooked before it is made (the art lane, 12-22): each is drawn only when it loads, and the page is whole without it
const AWAITED := ["res://assets/gazette/paper.webp", "res://assets/gazette/crest.webp"]
const Credits := preload("res://game/ui/credits_screen.gd")


func run(ok: Callable, _tree: Object = null) -> void:
	_settings(ok)
	_assets(ok)
	_credits(ok)
	_version(ok)


func _files(dir: String, ext: Array, out: Array) -> Array:
	for f in DirAccess.get_files_at(dir):
		if ext.has(f.get_extension()):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		_files(dir.path_join(d), ext, out)
	return out


func _settings(ok: Callable) -> void:
	## every row of the settings has a default, and something in the game reads it
	var src: String = FileAccess.get_file_as_string(SettingsPanel)
	var defaults: String = FileAccess.get_file_as_string("res://game/core/settings.gd")
	var keys: Array = []
	for pat in ["_slider\\(\"[^\"]+\", \"(\\w+)\"", "_choice\\(\"[^\"]+\", \"(\\w+)\"", "_toggle\\(\"[^\"]+\", \"(\\w+)\"", "\\[\"[^\"]+\", \"(\\w+)\""]:
		for m in RegEx.create_from_string(pat).search_all(src):
			if not keys.has(m.get_string(1)) and defaults.contains("\"%s\":" % m.get_string(1)):
				keys.append(m.get_string(1))
	var rest := ""
	for f in _files("res://game", ["gd"], []):
		if f != SettingsPanel:
			rest += FileAccess.get_file_as_string(f)
	var unread: Array = keys.filter(func(k): return rest.count("get_value(\"%s\"" % k) + rest.count("data[\"%s\"]" % k) + rest.count("Settings.data.get(\"%s\"" % k) == 0)
	ok.call(keys.size() >= 16 and unread.is_empty(), "every settings row (%d) has a default and is read by the game (unread: %s)" % [keys.size(), str(unread)])


func _assets(ok: Callable) -> void:
	## no picture, sound, film or script named in the game's code or data is missing from it
	var named := {}
	for f in _files("res://game", ["gd", "json", "tscn"], []) + _files("res://maps", ["json"], []) + _files("res://engine", ["gd"], []):
		for m in RegEx.create_from_string("res://[\\w/.\\-]+\\.\\w+").search_all(FileAccess.get_file_as_string(f)):
			named[m.get_string()] = f
	var missing: Array = named.keys().filter(func(r): return not AWAITED.has(r) and not ResourceLoader.exists(r) and not FileAccess.file_exists(r))
	ok.call(named.size() > 150 and missing.is_empty(), "every file the game names is in it (%d named, missing %s)" % [named.size(), str(missing)])


func _credits(ok: Callable) -> void:
	var t: String = Credits.licence_text()
	ok.call(t.contains("Permission is hereby granted") and t.count("SIL OPEN FONT LICENSE") >= 2, "the credits carry Godot's notice and both typefaces' licences")
	var presets: String = FileAccess.get_file_as_string("res://export_presets.cfg")
	ok.call(presets.count("include_filter=") == presets.count("assets/fonts/*.txt"), "every export preset ships the typefaces' licences")
	ok.call(FileAccess.get_file_as_string("res://game/ui/title_screen.gd").contains("main.show_credits()"), "the title opens the credits")


func _version(ok: Callable) -> void:
	var v: String = str(ProjectSettings.get_setting("application/config/version"))
	ok.call(FileAccess.get_file_as_string("res://PLAYTEST.md").contains("\n## v%s" % v), "PLAYTEST tells this version (v%s)" % v)
