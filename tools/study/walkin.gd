## v2.11: what the seal's walk-in warning found on a kept war's sheet, round by round (the player's own seat).
##   $G --headless --path . --script res://tools/study/walkin.gd -- wars/<id>.json
extends SceneTree

const Session := preload("res://game/core/session.gd")
const Types := preload("res://engine/types.gd")
const SealSaid := preload("res://game/ui/seal_said.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	Session.SAVE_PATH = "user://walkin_study_savegame.json"
	load("res://game/core/war_records.gd").enabled = false
	for path in OS.get_cmdline_user_args():
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://" + path))
		for r in range(0, (d["sheets"] as Array).size()):
			var d2: Dictionary = d.duplicate(true)
			for k in ["sheets", "maneuvers", "hashes"]:
				d2[k] = (d2[k] as Array).slice(0, r)
			d2["winner"] = ""
			var f := FileAccess.open(Session.SAVE_PATH, FileAccess.WRITE)
			f.store_string(JSON.stringify(d2))
			f.close()
			var s: Node = Session.new()
			s.instant = true
			root.add_child(s)
			s.load_save()
			for raw in d["sheets"][r]:
				if str(raw.get("playerId", "")) == s.planner:
					s.drafts[s.planner] = Types.Sheet.from_dict(raw)
			var orders: Array = s.sheet().packets.map(func(p): return "%s>%s %d" % [p.from_id, p.to_id, p.strength])
			print("ROUND %d orders %s open %s" % [s.world.round, str(orders), str(SealSaid.found(s))])
			s.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(Session.SAVE_PATH))
	quit(0)
