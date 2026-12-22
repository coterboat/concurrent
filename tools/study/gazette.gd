## v2.10: a kept war's Gazette, printed (game/ui/war_gazette.gd): what the ending's front page says of it.
##   $G --headless --path . --script res://tools/study/gazette.gd -- wars/<id>.json [more wars]
## The war's file is only read: it's replayed from a copy in a slot of the tool's own (as tools/wars/replay.gd).
extends SceneTree

const Session := preload("res://game/core/session.gd")
const WarRecords := preload("res://game/core/war_records.gd")
const Gazette := preload("res://game/ui/war_gazette.gd")
const SLOT := "user://gazette_study_savegame.json"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	Session.SAVE_PATH = SLOT
	WarRecords.enabled = false
	var st: Node = root.get_node_or_null("Settings")
	if st != null:
		st.set("persist", false)
	for src in OS.get_cmdline_user_args():
		var path: String = src if (src.begins_with("res://") or src.is_absolute_path()) else "res://" + src
		var text: String = FileAccess.get_file_as_string(path)
		if typeof(JSON.parse_string(text)) != TYPE_DICTIONARY:
			print("gazette: no war at %s" % path)
			continue
		var f := FileAccess.open(SLOT, FileAccess.WRITE)
		f.store_string(text)
		f.close()
		var s: Node = Session.new()
		s.instant = true
		root.add_child(s)
		var ok: bool = s.load_save()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SLOT))
		print("==== %s (loaded %s, winner '%s', %d rounds)" % [src, ok, s.winner, (s.rounds_log as Array).size()])
		if ok:
			_tell(s)
		s.queue_free()
	quit(0)


func _tell(s: Node) -> void:
	var ed: Dictionary = Gazette.edition(s)
	print(str(ed["masthead"]).to_upper())
	print(ed["dateline"])
	print("## " + str(ed["headline"]).to_upper())
	print(ed["deck"])
	print("[%s] %s" % [ed["portrait"], ed["caption"]])
	for para in ed["lead"]:
		print("  " + str(para))
	for col in ed["columns"]:
		print("-- " + str(col["head"]).to_upper())
		for para in col["body"]:
			print("  " + str(para))
	print("facts: %s" % str(ed["facts"]))
