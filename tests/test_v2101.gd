## v2.10.1: the battlefield read at a glance, where a kernel test can see it (the picture is probe v210r's).
extends RefCounted

const BattleClose := preload("res://game/ui/battle_close.gd")
const Style := preload("res://game/core/style.gd")


func run(report: Callable, _tree: SceneTree = null) -> void:
	report.call(BattleClose.verdict_bottom([], 654.0) == 654.0 and BattleClose.verdict_bottom([700.0], 654.0) == 654.0,
		"v2.10.1: with nothing on the table over it, the verdict stands where it always did")
	report.call(BattleClose.verdict_bottom([612.0, 580.0, 700.0], 654.0) == 578.0,
		"v2.10.1: the verdict stands over the highest mark on the table")
	var long := "CAPTAIN OREN TAKES BACK QUEENSHOLT, THEIR OWN CAPITAL, AGAINST ALL COMERS"
	var px: int = BattleClose.verdict_px(long, 1172.0)
	var w: float = Style.font("display").get_string_size(long, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	report.call(BattleClose.verdict_px("YOU TAKE THE GATE", 1172.0) == 32 and px < 32 and px >= 20 and w <= 1172.0,
		"v2.10.1: a short verdict is at 32, a long one shrinks to the window (%d px, %.0f wide)" % [px, w])
	var sums := "6×5+5 men  ·  6×5+5 men+1 wall"
	var room: float = 220.0 * BattleClose.PAPER.size.x
	var sp: int = BattleClose.terms_px(sums, room)
	var sw: float = Style.font("bold").get_string_size(sums, HORIZONTAL_ALIGNMENT_LEFT, -1, sp).x
	report.call(sp >= 13 and sw <= room, "v2.10.1: the longest sums fit a plate's parchment at %d px (%.0f of %.0f)" % [sp, sw, room])
