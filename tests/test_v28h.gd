## v2.8.3: a third first-time player's hour (9 Dec, round 3; docs/playtests/1209-ledger.md, "Round 3"). The pieces that
## don't need a screen: Esc asking once before it skips the battles (H4), the report's words for a clash, a storm and
## a scramble (the music that
## went silent after Quit to title needs the Audio autoload awake: probe v28p checks it).
extends RefCounted

const EscSkip := preload("res://game/ui/esc_skip.gd")
const Recap := preload("res://game/ui/recap.gd")


func run(report: Callable, _tree: SceneTree = null) -> void:
	_esc(report)
	_kinds(report)


func _esc(report: Callable) -> void:
	var s := Node.new()
	report.call(EscSkip.now(null), "H4: with no session (a sandbox battle) Esc skips as before")
	report.call(not EscSkip.now(s, 10000), "H4: the war's first Esc over the battles only asks")
	report.call(EscSkip.now(s, 10000 + EscSkip.AGAIN_MS - 1), "H4: a second Esc soon after skips")
	report.call(EscSkip.now(s, 60000), "H4: and from then on, this war, one Esc skips")
	var t := Node.new()
	report.call(not EscSkip.now(t, 10000) and not EscSkip.now(t, 10000 + EscSkip.AGAIN_MS + 1), "H4: an Esc long after the first asks again")
	report.call(EscSkip.ASK.contains("Esc again") and EscSkip.ASK.contains("Space"), "H4: the question says what a second Esc does, and how to play on")
	s.free()
	t.free()


func _kinds(report: Callable) -> void:
	for k in ["clash", "assault", "melee", "scramble"]:
		report.call(str(Recap.KIND_SAID.get(k, "")).length() > 40, "the report says on hover what a %s is" % k)
	report.call(str(Recap.KIND_SAID["scramble"]).contains("nobody held") and str(Recap.KIND_SAID["clash"]).contains("road"),
		"a scramble is for a land nobody held; a clash is fought on the road")

