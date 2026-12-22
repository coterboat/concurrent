## v2.11: a kept war's chronicle (game/ui/chronicle.gd), as the ending and the playback tell it.
##   $G --headless --path . --script res://tools/study/chronicle.gd -- wars/<id>.json [more wars]
extends "res://tools/study/gazette.gd"


func _tell(s: Node) -> void:
	for l in load("res://game/ui/chronicle.gd").lines(s):
		print("  R%d [%s] %s" % [int(l["round"]), l["kind"], l["text"]])
