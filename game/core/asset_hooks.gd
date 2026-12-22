## v2.8.8: where the game will look for the v2.8 assets now in review (the assets lane's batches: rank boards, the
## Capital and Secret Orders endings, the promotion, the medal pinned, a claim staked and broken, the seal warning,
## a posting's seal broken, the Service Record opening, the postings' own icons, the Road's music). Each hook asks
## for its file and, while it isn't on disk (nothing is installed until the owner's verdict in the Review Table),
## answers what the game does today. No autoload is named here (a test preloads this file): the caller passes
## Audio.has_sfx or Audio.has_music when the answer is a sound.
extends RefCounted

const RANKS := "res://assets/ranks/%s.webp"
const ENDING_ART := "res://assets/art/%s_%s.webp"
const ENDING_FILM := "res://assets/video/%s_%s_loop.ogv"
const POSTING_ICON := "res://assets/icons/posting_%s.png"


static func sfx_or(wanted: String, today: String, has: Callable) -> String:
	## the new sound when it is on disk, else the one the game plays today ("" plays nothing)
	return wanted if has.is_valid() and bool(has.call(wanted)) else today


static func claim_sfx(kind: String, mine: bool, has: Callable) -> String:
	## a crown banner's sting: a claim staked or broken has its own sound once it's installed
	var today: String = "banner" if mine else "drum_boom"
	match kind:
		"claim":
			return sfx_or("claim_staked", today, has)
		"broken":
			return sfx_or("claim_broken", today, has)
	return today


static func rank_board(rank_id: String, high: float = 999.0) -> String:
	## a rank's painted board, or "" for the board drawn in code; worn small (v2.10), the short one its device reads on
	var small: String = RANKS % ("small/" + rank_id)
	if high < 90.0 and ResourceLoader.exists(small):
		return small
	var path: String = RANKS % rank_id
	return path if ResourceLoader.exists(path) else ""


static func ending(victory_kind: String, good: bool, how: String = "") -> Array:
	## the ending's painting and its film: a Capital war's or a Secret Orders war's own when they are on disk, else
	## the victory's or the defeat's (each of the two falls back on its own)
	var side: String = "victory" if good else "defeat"
	var art: String = "res://assets/art/%s.webp" % side
	var film: String = "res://assets/video/%s_loop.ogv" % side
	## v2.10: a war ended outright (four-fifths of the map, or the last one standing) has its own, whatever it was fought for
	if how in ["conquest", "domination"]:
		victory_kind = "conquest"
	if victory_kind in ["capitals", "orders", "conquest"]:
		var a2: String = ENDING_ART % [victory_kind, side]
		var f2: String = ENDING_FILM % [victory_kind, side]
		if ResourceLoader.exists(a2):
			art = a2
		if ResourceLoader.exists(f2) or FileAccess.file_exists(f2):
			film = f2
	return [art, film]


static func posting_icon(p: Dictionary, today: String) -> String:
	## a posting's own icon (assets/icons/posting_<id>.png) once it's on disk, else the one it wears today
	var id: String = str(p.get("id", ""))
	if id != "" and ResourceLoader.exists(POSTING_ICON % id):
		return "posting_%s" % id
	return today


const HOWTO := "res://assets/art/howto_%s.webp"


static func howto(own: String, today: String) -> String:
	## v2.10: a How to Play page's own picture (batch v210_howto), else the one it borrowed
	return "howto_" + own if ResourceLoader.exists(HOWTO % own) else today


static func dims(own: String) -> String:
	## v2.10: a screen's backdrop, a painting shown dark behind it ("" when it isn't in the build)
	var path: String = HOWTO % own
	return path if ResourceLoader.exists(path) else ""


static func paper_music_in(audio: Object) -> String:
	## v2.10: the Gazette is read to its own music once it's on disk; answers what to give back ("" for nothing)
	if audio == null or not bool(audio.call("has_music", "gazette")):
		return ""
	var was: String = str(audio.get("_current"))
	audio.call("music", "gazette")
	return was


static func paper_music_out(audio: Object, was: String) -> void:
	if audio != null and was != "" and str(audio.get("_current")) == "gazette":
		audio.call("music", was)


static func road_music_in(audio: Object) -> String:
	## the Road's own music (Audio.PLAYLISTS "road") when the Road or the Service Record opens, once it's on disk.
	## Answers what was playing, to give back on leaving ("" when nothing changed: the music plays on as today)
	if audio == null or not bool(audio.call("has_music", "road")):
		return ""
	var was: String = str(audio.get("_current"))
	if was == "road":
		return ""
	audio.call("music", "road")
	return was if was != "" else "menu"


static func road_music_out(audio: Object, was: String) -> void:
	## leaving: what played before, unless something else has already taken over
	if audio == null or was == "" or str(audio.get("_current")) != "road":
		return
	audio.call("music", was)
