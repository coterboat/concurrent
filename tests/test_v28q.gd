## v2.8.8: polish from the pitch book, with no screen: every call's words (pitch 3: one number a button, what home
## keeps), and the hooks for the v2.8 assets in review, which must answer what the game does today while their
## files are absent (nothing is installed until the owner's verdict). The drag's lit lands (pitch 2) and the calls
## on a real battle's plate are on screen: probe v28q.
extends RefCounted

const CallWords := preload("res://game/ui/call_words.gd")
const AssetHooks := preload("res://game/core/asset_hooks.gd")


func run(report: Callable, _tree: SceneTree = null) -> void:
	_calls(report)
	_hooks(report)


func _calls(report: Callable) -> void:
	var w: Dictionary = CallWords.words(0.62, 0.81, 3, "Docks", 1, "Pass", 5)
	report.call(str(w["press"]) == "LIKELY 62%", "pitch 3: pressing on says its odds in the card's form (\"%s\")" % w["press"])
	report.call(str(w["reserves"]) == "⚑ Reserves  +3 from Docks · 81%   (R)", "pitch 3: the reserves, one number (\"%s\")" % w["reserves"])
	report.call(str(w["reserves_tip"]).contains("Docks keeps 1 at home") and str(w["reserves_tip"]).contains("without them: 62%"),
		"pitch 3: ...and their tip says what home keeps (\"%s\")" % w["reserves_tip"])
	report.call(str(w["fall"]) == "↩ Fall back to Pass · saves 5   (F)", "pitch 3: falling back says the men it saves (\"%s\")" % w["fall"])
	var none: Dictionary = CallWords.words(0.3, -1.0, 0, "", -1, "", 4)
	report.call(str(none["reserves"]) == "No reserves at home" and str(none["fall"]) == "Cut off — no retreat!" and str(none["press"]).ends_with(" 30%"),
		"pitch 3: no reserves and no road back say so, as before (\"%s\" / \"%s\")" % [none["reserves"], none["fall"]])
	var unknown: Dictionary = CallWords.words(0.5, 0.7, 2, "Mill", -1, "Mill", 2)
	report.call(not str(unknown["reserves_tip"]).contains("keeps"), "pitch 3: a home it can't read keeps no made-up figure")


func _hooks(report: Callable) -> void:
	var nothing := func(_n: String) -> bool: return false
	var all := func(_n: String) -> bool: return true
	## the sounds: today's while the new file is absent, the new one once it's there
	report.call(AssetHooks.sfx_or("promotion", "fanfare_order", nothing) == "fanfare_order" and AssetHooks.sfx_or("promotion", "fanfare_order", all) == "promotion",
		"hooks: the promotion's fanfare until its own sound is installed")
	report.call(AssetHooks.sfx_or("medal_pin", "drum_boom", nothing) == "drum_boom" and AssetHooks.sfx_or("seal_warning", "walkin", nothing) == "walkin"
		and AssetHooks.sfx_or("seal_break", "seal", nothing) == "seal", "hooks: the medal pinned, the seal warning and a seal broken keep today's sounds")
	report.call(AssetHooks.claim_sfx("claim", true, nothing) == "banner" and AssetHooks.claim_sfx("broken", false, nothing) == "drum_boom"
		and AssetHooks.claim_sfx("claim", false, all) == "claim_staked" and AssetHooks.claim_sfx("broken", true, all) == "claim_broken"
		and AssetHooks.claim_sfx("short", false, all) == "drum_boom", "hooks: a claim staked or broken, its own sting once installed; the other banners as ever")
	report.call(AssetHooks.sfx_or("record_open", "", nothing) == "", "hooks: the Service Record opens in silence until its sound is installed")
	## the pictures: none of the new files is in this tree, so every hook answers today's file
	report.call(AssetHooks.rank_board("colonel") == "" and AssetHooks.rank_board("marshal") == "", "hooks: the rank boards drawn in code (no painted board installed)")
	var cap: Array = AssetHooks.ending("capitals", true)
	var ord: Array = AssetHooks.ending("orders", false)
	var dom: Array = AssetHooks.ending("", true)
	report.call(cap == ["res://assets/art/victory.webp", "res://assets/video/victory_loop.ogv"] and ord == ["res://assets/art/defeat.webp", "res://assets/video/defeat_loop.ogv"]
		and dom == cap, "hooks: a Capital or Secret Orders ending paints today's victory or defeat (%s / %s)" % [str(cap), str(ord)])
	report.call(ResourceLoader.exists(str(cap[0])) and ResourceLoader.exists(str(ord[0])), "hooks: ...and those fallbacks are on disk")
	report.call(AssetHooks.posting_icon({"id": "open_door", "icon": "move"}, "move") == "move" and AssetHooks.posting_icon({}, "flag") == "flag",
		"hooks: a posting wears today's icon until its own is installed")
	## the Road's music: nothing changes while it isn't on disk
	var fake := _FakeAudio.new()
	report.call(AssetHooks.road_music_in(fake) == "" and fake._current == "menu", "hooks: no Road music on disk, the menu's plays on")
	fake.have = true
	var was: String = AssetHooks.road_music_in(fake)
	report.call(was == "menu" and fake._current == "road", "hooks: with it installed, the Road plays its own, and remembers the menu's")
	AssetHooks.road_music_out(fake, was)
	report.call(fake._current == "menu", "hooks: ...and gives the menu's back on leaving")
	fake._current = "victory"
	var was2: String = AssetHooks.road_music_in(fake)
	fake._current = "plan" ## (a war began from the Road: its music is not taken back)
	AssetHooks.road_music_out(fake, was2)
	report.call(fake._current == "plan", "hooks: leaving into a war leaves the war's music alone")


class _FakeAudio:
	extends RefCounted
	var _current := "menu"
	var have := false

	func has_music(n: String) -> bool:
		return have and n == "road"

	func music(n: String, _fade: float = 1.2, _loop: bool = true) -> void:
		_current = n
