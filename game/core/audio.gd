## Music, ambience and sound effects (all generated with Ludo.ai). Autoload "Audio".
extends Node

const SFX_DIR := "res://assets/audio/sfx/"
const MUSIC_DIR := "res://assets/audio/music/"
const LEVELS := "res://game/data/levels.json"

var _music_a: AudioStreamPlayer
var _music_b: AudioStreamPlayer
var _amb: AudioStreamPlayer
var _pool: Array = []
var _next := 0
var _cache := {}
var _current := ""
var _last_play := {}
var _voice: AudioStreamPlayer
var _ducked := false
## v2.3: a probe's ear. A sound that isn't on disk plays as silence, so nobody notices it missing;
## with tracing on, every sound the game asks for is written down ({kind, name, ok}) for a probe
## to check (tools/shots/v23.gd). Off in the game.
var tracing := false
var trace: Array = []


func note(kind: String, name: String, ok: bool) -> void:
	if tracing:
		trace.append({"kind": kind, "name": name, "ok": ok})


## v2.3: the mix's levels. tools/audio/levels.py measures every sound and writes the dB that brings
## an outlier into line (game/data/levels.json: a voice cast louder than the advisor, a music take
## 8 dB off its playlist, the tent's bed at -41 LUFS, effects 16 dB over the speech); it's added
## here at play time, so the files themselves are never touched. A sound not listed plays as it is.
var _levels := {}


func gain(path: String) -> float:
	## the level for a sound, by its path with or without the extension
	return float(_levels.get(path.get_basename() if path.get_extension() != "" else path, 0.0))


func _load_levels() -> void:
	if not FileAccess.file_exists(LEVELS):
		return
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(LEVELS))
	if typeof(doc) == TYPE_DICTIONARY:
		_levels = (doc as Dictionary).get("gains", {})


func _guard_master() -> void:
	## v2.3: a hard limiter on the master bus, so twelve muskets, a cannon and a cheer landing in one
	## frame never clip (thirteen of the effects peak over 0 dBFS on their own)
	var m: int = AudioServer.get_bus_index("Master")
	for i in AudioServer.get_bus_effect_count(m):
		if AudioServer.get_bus_effect(m, i) is AudioEffectHardLimiter:
			return
	var lim := AudioEffectHardLimiter.new()
	lim.ceiling_db = -0.5
	AudioServer.add_bus_effect(m, lim)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus in ["Music", "SFX", "Ambience", "Voice"]:
		if AudioServer.get_bus_index(bus) == -1:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, bus)
			AudioServer.set_bus_send(i, "Master")
	_music_a = _player("Music")
	_music_b = _player("Music")
	_amb = _player("Ambience")
	_voice = _player("Voice")
	_voice.finished.connect(_next_line)
	for i in 10:
		_pool.append(_player("SFX"))
	for i in 6:
		_knocks.append(_player("SFX"))
	for i in 14:
		_field.append(_player("SFX"))
	_field_loop = _player("SFX")
	for k in LAND_BEDS:
		_beds[k] = _player("Ambience")
	_load_levels()
	_guard_master()
	apply_volumes()


func _player(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	add_child(p)
	return p


func apply_volumes() -> void:
	var s := get_node_or_null("/root/Settings")
	var music: float = float(s.get_value("music", 0.55)) if s else 0.55
	var sfx_v: float = float(s.get_value("sfx", 0.8)) if s else 0.8
	var amb: float = float(s.get_value("ambience", 0.35)) if s else 0.35
	_set_bus("Music", music)
	_set_bus("SFX", sfx_v)
	_set_bus("Ambience", amb)
	var voices: float = float(s.get_value("voices", 0.9)) if s else 0.9
	_set_bus("Voice", voices)


func _set_bus(name: String, v: float) -> void:
	var i := AudioServer.get_bus_index(name)
	if i < 0:
		return
	AudioServer.set_bus_mute(i, v <= 0.001)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.001)))


func _stream(path_no_ext: String, loop: bool = false) -> AudioStream:
	var key := path_no_ext + ("#loop" if loop else "")
	if _cache.has(key):
		return _cache[key]
	var s: AudioStream = null
	for ext in [".mp3", ".wav", ".ogg"]:
		if ResourceLoader.exists(path_no_ext + ext):
			s = load(path_no_ext + ext)
			break
	if s != null and loop:
		s = s.duplicate()
		if s is AudioStreamMP3:
			(s as AudioStreamMP3).loop = true
		elif s is AudioStreamWAV:
			var w := s as AudioStreamWAV
			w.loop_mode = AudioStreamWAV.LOOP_FORWARD
			w.loop_begin = 0
			w.loop_end = int(w.get_length() * w.mix_rate)
		elif s is AudioStreamOggVorbis:
			(s as AudioStreamOggVorbis).loop = true
	_cache[key] = s
	return s


## v1.5: some sounds are a handful of takes, picked at random so a long fight never repeats
## itself: black-powder volleys and shots that boom, and horses at a real three-beat gallop.
const VARIANTS := {
	"volley": ["musket_volley_1", "musket_volley_2", "musket_volley_3"],
	"shot": ["musket_shot_1", "musket_shot_2"],
	"musket": ["musket_shot_1", "musket_shot_2", "musket_shot_3", "musket_shot_4"], ## v2.0: one man of a ragged volley
	"hoofs": ["cavalry_gallop"],
	"cavalry": ["cavalry_charge"],
	"far": ["far_cannon", "far_volley", "far_drums", "far_bugle", "far_shouts"],
}
var _last_variant := {}
## v2.10: the moments' own sounds (tools/ludo/v210_content.py, batch v210_sfx), and what each borrowed before it had one:
## with its file out of the build (a take rejected in the review) the moment sounds as it did
const BORROWED := {
	"press_thump": "dice_clunk", "count_roll": "drumroll", "region_broken": "hold", "lead_won": "flag_flap", "lead_lost": "flag_flap",
	"level": "banner", "gamble_held": "hold", "herald": "drumroll", "brink": "fanfare_order", "last_man": "drumroll", "claim_drums": "drumroll",
}


func own_or_borrowed(name: String) -> String:
	return str(BORROWED[name]) if BORROWED.has(name) and _stream(SFX_DIR + name) == null else name


func has_sfx(name: String) -> bool:
	## v1.9: new sounds arrive from the generator; callers fall back to an old one until then
	return _stream(SFX_DIR + name) != null


func _sfx_ok(name: String) -> bool:
	if VARIANTS.has(name):
		for t in VARIANTS[name]:
			if _stream(SFX_DIR + str(t)) != null:
				return true
		return false
	return _stream(SFX_DIR + name) != null


func sfx(name: String, volume_db: float = 0.0, pitch_jitter: float = 0.04) -> void:
	## Same sound within 60 ms is dropped so a burst of events does not stack.
	name = own_or_borrowed(name)
	if tracing:
		note("sfx", name, _sfx_ok(name))
	if VARIANTS.has(name):
		var takes: Array = []
		for t in VARIANTS[name]:
			if _stream(SFX_DIR + str(t)) != null:
				takes.append(str(t))
		if not takes.is_empty():
			if takes.size() > 1:
				takes.erase(_last_variant.get(name, ""))
			var pick: String = str(takes[randi() % takes.size()])
			_last_variant[name] = pick
			var now0 := Time.get_ticks_msec()
			if now0 - int(_last_play.get(name, -1000)) < 60:
				return
			_last_play[name] = now0
			_play_sfx(pick, volume_db, pitch_jitter)
			return
	var now := Time.get_ticks_msec()
	if now - int(_last_play.get(name, -1000)) < 60:
		return
	_last_play[name] = now
	_play_sfx(name, volume_db, pitch_jitter)


func _play_sfx(name: String, volume_db: float, pitch_jitter: float) -> void:
	var s := _stream(SFX_DIR + name)
	if s == null:
		return
	var p: AudioStreamPlayer = _pool[_next]
	_next = (_next + 1) % _pool.size()
	p.stream = s
	p.volume_db = volume_db + gain(SFX_DIR + name)
	p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	p.play()


## v2.0: the battle on the land. Its own pool, so a ragged volley (a crack per musket) and men
## falling one by one never steal a player from the theater's sounds, and no 60 ms guard: twelve
## muskets going off across half a second are twelve shots, not one.
var _field: Array = []
var _field_i := 0
var _field_loop: AudioStreamPlayer


func field(name: String, volume_db: float = 0.0, pitch_jitter: float = 0.06) -> void:
	if tracing:
		note("field", name, _sfx_ok(name))
	var pick := name
	if VARIANTS.has(name):
		var takes: Array = (VARIANTS[name] as Array).filter(func(t): return _stream(SFX_DIR + str(t)) != null)
		if takes.is_empty():
			return
		pick = str(takes[randi() % takes.size()])
	var s := _stream(SFX_DIR + pick)
	if s == null:
		return
	var p: AudioStreamPlayer = _field[_field_i]
	_field_i = (_field_i + 1) % _field.size()
	p.stream = s
	p.volume_db = volume_db + gain(SFX_DIR + pick)
	p.pitch_scale = 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	p.play()


func field_loop(name: String, volume_db: float = -8.0) -> void:
	## one looping sound under the battle (oars rowing a column ashore); "" stops it
	if tracing and name != "":
		note("field", name, _sfx_ok(name))
	if name == "":
		if _field_loop.playing:
			var tw := create_tween()
			tw.tween_property(_field_loop, "volume_db", -40.0, 0.6)
			tw.tween_callback(_field_loop.stop)
		return
	var s := _stream(SFX_DIR + name, true)
	if s == null:
		return
	_field_loop.stream = s
	_field_loop.volume_db = volume_db + gain(SFX_DIR + name)
	_field_loop.play()


## v2.0: the land under the board, heard when you come down close: wind over the fields, the
## surf on a shore, a ship's timbers. Each bed loops at its own level (0..1), eased.
const LAND_BEDS := ["land_wind", "shore_surf", "ship_creak"]
var _beds := {}
var _bed_level := {}


func land_bed(levels: Dictionary) -> void:
	## levels: bed -> 0..1 (a missing bed is 0); everything at 0 lets them all fall silent
	for k in LAND_BEDS:
		var want: float = clampf(float(levels.get(k, 0.0)), 0.0, 1.0)
		var now: float = float(_bed_level.get(k, 0.0))
		now = move_toward(now, want, 0.02)
		_bed_level[k] = now
		var p: AudioStreamPlayer = _beds[k]
		if now <= 0.001:
			if p.playing:
				p.stop()
			continue
		if not p.playing:
			var s := _stream(SFX_DIR + k, true)
			if s == null:
				continue
			p.stream = s
			p.play(randf() * 4.0)
		p.volume_db = linear_to_db(now) - 6.0 + gain(SFX_DIR + k)


func land_bed_silence() -> void:
	for k in LAND_BEDS:
		(_beds[k] as AudioStreamPlayer).stop()
		_bed_level[k] = 0.0


## v1.4: every die that hits the table knocks, by what it is made of, as hard as it hit.
## Their own small pool, so a clatter of dice never steals a volley's player.
var _knocks: Array = []
var _knock_i := 0


func knock(name: String, strength: float) -> void:
	if tracing:
		note("knock", name, _stream(SFX_DIR + name) != null)
	var s := _stream(SFX_DIR + name)
	if s == null:
		s = _stream(SFX_DIR + "dice_click")
	if s == null:
		return
	var p: AudioStreamPlayer = _knocks[_knock_i]
	_knock_i = (_knock_i + 1) % _knocks.size()
	p.stream = s
	p.volume_db = linear_to_db(clampf(0.18 + 0.82 * strength, 0.05, 1.0)) - 3.0 + gain(SFX_DIR + name)
	p.pitch_scale = randf_range(0.9, 1.12) * (1.0 + (1.0 - strength) * 0.08)
	p.play()


func cheer(n: int, volume_db: float = -6.0) -> void:
	## a handful of men cheer for a handful; a grand army roars. Bigger is fuller, not louder:
	## the takes are levelled, and the big ones sit a little further back.
	if n <= 0:
		return
	if n <= 4:
		sfx("cheer_few", volume_db + 1.0, 0.06)
	elif n <= 14:
		sfx("cheer_company", volume_db, 0.05)
	else:
		sfx("cheer_company", volume_db - 3.0, 0.05)
		get_tree().create_timer(0.12).timeout.connect(func(): sfx("cheer_army", volume_db - (2.0 if n >= 30 else 4.0), 0.03))


## v1.3 music: each mood is a playlist of takes. A take plays through once, and a few
## seconds before its ending swells it crossfades into another take of the same mood,
## so the music never snaps from a crescendo back to a quiet opening.
const PLAYLISTS := {
	"menu": ["menu", "menu_2"],
	"plan": ["plan", "plan_2", "plan_3"],
	"battle": ["battle", "battle_2", "battle_3"],
	"charge": ["charge", "charge_2", "charge_3"],
	"muster": ["muster", "plan_2"],
	## v1.9: Ludo remixes of the menu, plan and battle themes, and a sung march
	"victory": ["victory", "march_song"],
	"defeat": ["defeat", "lament"],
	"besieged": ["besieged", "besieged_2"],
	"endgame": ["endgame", "battle_3", "endgame_2"],
	"claim": ["claim"], ## v2.10: a claim to the war stands, and there is one round to break it
	"gazette": ["gazette"], ## v2.10: the paper read, after the war
	"road": ["road"], ## v2.8.8: the Road and the Service Record (in review; asset_hooks.gd asks has_music first)
}
const XFADE := 6.0 ## seconds of overlap between takes
var _take := "" ## file playing now
var _player_now: AudioStreamPlayer
var _looping := true


## v1.13: how hot the war is ("", "besieged" or "endgame"), set by the war table as each phase
## opens, so the battles and the reckoning carry the endgame on instead of dropping back
var heat := ""


func battle_music() -> String:
	## the report's and the battlefield's music: in the last rounds, the endgame's
	return "endgame" if heat == "endgame" and has_music("endgame") else "battle"


func has_music(name: String) -> bool:
	## v1.9: a mood only plays if one of its takes is on disk (new remixes arrive later)
	for t in PLAYLISTS.get(name, [name]):
		if _stream(MUSIC_DIR + str(t)) != null:
			return true
	return false


func music(name: String, fade: float = 1.2, loop: bool = true) -> void:
	if tracing and name != "":
		note("music", name, has_music(name))
	if name == _current and (name == "" or (_player_now != null and _player_now.playing)):
		return ## (v2.8.3: the same mood asked for over silence starts it again, see _crossfade)
	_current = name
	_looping = loop
	if name == "":
		_crossfade("", fade)
		return
	_crossfade(_next_take(name), fade)


func _next_take(mood: String) -> String:
	var takes: Array = PLAYLISTS.get(mood, [mood])
	var have: Array = []
	for t in takes:
		if _stream(MUSIC_DIR + str(t)) != null:
			have.append(str(t))
	if have.is_empty():
		return mood
	if have.size() > 1:
		have.erase(_take) ## never the same take twice running
	return str(have[randi() % have.size()])


var _fades := {} ## v2.8.3: each music player's running fade, {player: Tween}


func _fade_of(pl: AudioStreamPlayer) -> Tween:
	## the player's fade, a new one: the one it had is killed first. v2.8.3 (a third first-time player's
	## recording: after Quit to title the title and the Service Record were silent to the end): two changes
	## of music inside one fade handed the next track to the player still fading out, and that fade's
	## stop() then silenced it, with the mood already "menu", so nothing ever started it again
	var was: Tween = _fades.get(pl)
	if was != null and was.is_valid():
		was.kill()
	var tw := create_tween()
	_fades[pl] = tw
	return tw


func _crossfade(take: String, fade: float) -> void:
	var old: AudioStreamPlayer = _player_now if _player_now != null else _music_a
	var nxt: AudioStreamPlayer = _music_b if old == _music_a else _music_a
	if old.playing:
		var tw := _fade_of(old)
		tw.tween_property(old, "volume_db", -40.0, fade)
		tw.tween_callback(old.stop)
	_take = take
	if take == "":
		_player_now = nxt
		return
	var s: AudioStream = _stream(MUSIC_DIR + take, false) ## played through once; the playlist does the looping
	if s == null:
		return
	nxt.stream = s
	nxt.volume_db = -40.0
	nxt.play()
	_player_now = nxt
	var tw2 := _fade_of(nxt)
	tw2.tween_property(nxt, "volume_db", gain(MUSIC_DIR + take), fade)


func _process(delta: float) -> void:
	## v2.7: a line read in silence has had its time: the next one waiting takes the floor
	if _reading > 0.0:
		_reading -= delta
		if _reading <= 0.0:
			_reading = 0.0
			_next_line()
	## hand over to the next take before this one's ending
	if not _looping or _player_now == null or not _player_now.playing or _player_now.stream == null or _current == "":
		return
	var length: float = _player_now.stream.get_length()
	if length > XFADE * 3.0 and _player_now.get_playback_position() >= length - XFADE:
		_crossfade(_next_take(_current), XFADE)


## v1.10 nobody is cut off. A line the game starts by itself waits for the one being spoken
## (and is dropped if it waited too long for its moment); a line that follows the player's
## own click or key within INTERRUPT_MS may cut in, and Space/Enter skips the line outright.
const INTERRUPT_MS := 600
const STALE_MS := 5000
var _queue: Array = [] ## [{path, at, cb, read}]
var _last_input := -100000
## v2.7: a line that has its words and no voice yet. New lines reach the game as words first (their
## voices wait on the owner's review), and such a line takes its turn like a spoken one: it waits for
## the line being spoken, is dropped if it waited too long, and holds the floor for a reading time, so
## the report and the next speaker wait for it as they would for a voice. Nothing is played.
var _reading := 0.0 ## seconds of the silent line's reading time left


static func read_secs(text: String) -> float:
	## how long a line's words stay up when nobody speaks them: about the time its voice would take
	return clampf(1.1 + 0.06 * float(text.length()), 1.8, 6.5)


func _input(e: InputEvent) -> void:
	if (e is InputEventMouseButton and e.pressed) or (e is InputEventKey and e.pressed and not e.echo):
		_last_input = Time.get_ticks_msec()
		if e is InputEventKey and (e.keycode == KEY_SPACE or e.keycode == KEY_ENTER) and voice_playing():
			skip_voice()


func voice(path: String, urgent: bool = false, on_start: Callable = Callable(), read: float = 0.0) -> float:
	## Plays one spoken line and ducks the music. Returns its length in seconds (0 if silent).
	## If another line is still being spoken and this one isn't urgent (nor the player's doing),
	## it is queued: returns -1, and on_start(seconds) is called if and when it plays.
	## v2.7: `read` is the reading time of a line whose voice isn't in the game yet: with no file to
	## play, the line holds the floor that long in silence (and queues, and goes stale, like any other).
	var there: bool = path != "" and ResourceLoader.exists(path)
	if tracing and path != "":
		note("voice", path, there)
	if not there and read <= 0.0:
		return 0.0
	var s := get_node_or_null("/root/Settings")
	if s and float(s.get_value("voices", 0.9)) <= 0.001:
		return 0.0
	var now := Time.get_ticks_msec()
	if voice_playing() and not urgent and now - _last_input > INTERRUPT_MS:
		## (v2.7: the callback's owner is kept by its id: a line queued by a screen since freed is dropped
		## without touching the freed object, which printed "slot >= slot_max" on leaving a war mid-line)
		_queue.append({"path": path if there else "", "at": now, "cb": on_start, "read": read, "oid": on_start.get_object_id() if on_start.is_valid() else 0})
		while _queue.size() > 2:
			_queue.pop_front() ## the oldest waiting line has had its moment
		return -1.0
	if urgent or now - _last_input <= INTERRUPT_MS:
		_queue.clear()
	return _play_line(path) if there else _read_line(read)


func _play_line(path: String) -> float:
	var st: AudioStream = load(path)
	_reading = 0.0
	_voice.stream = st
	_voice.volume_db = gain(path)
	_voice.play()
	_duck(true)
	return st.get_length()


func _read_line(secs: float) -> float:
	## v2.7: the floor is taken for a line nobody speaks (a spoken one it cuts in on stops)
	if _voice.playing:
		_voice.stop()
	_duck(false)
	_reading = secs
	return secs


func forget(owner_id: int) -> void:
	## v2.11: the lines this face still has waiting lapse (what they were about is over)
	_queue = _queue.filter(func(q): return int(q.get("oid", 0)) != owner_id)


func _next_line() -> void:
	## the line ended: the next one waiting, if it is still timely
	var now := Time.get_ticks_msec()
	while not _queue.is_empty():
		var q: Dictionary = _queue.pop_front()
		if now - int(q["at"]) > STALE_MS:
			continue
		var oid: int = int(q.get("oid", 0))
		if oid != 0 and not is_instance_id_valid(oid):
			continue ## its face is gone (the war was left): the line goes with it
		var secs: float = _play_line(str(q["path"])) if str(q["path"]) != "" else _read_line(float(q.get("read", 0.0)))
		var cb: Callable = q["cb"]
		if oid != 0 and cb.is_valid():
			cb.call(secs)
		return
	_duck(false)


func skip_voice() -> void:
	## the player moved on: stop the line and forget the ones waiting
	_queue.clear()
	_reading = 0.0
	if _voice.playing:
		_voice.stop()
	_duck(false)


func voice_playing() -> bool:
	return _voice.playing or _reading > 0.0 ## (v2.7: a line being read in silence has the floor too)


func voice_left() -> float:
	## v2.7: seconds left of the line that has the floor, spoken or read in silence (a line that answers it
	## comes in near its end, or the queue, which drops a line kept waiting past STALE_MS, could lose it)
	if _voice.playing and _voice.stream != null:
		return maxf(0.0, _voice.stream.get_length() - _voice.get_playback_position())
	return maxf(0.0, _reading)


func voice_waiting() -> bool:
	## v2.4: a line is queued behind the one being spoken (the battlefield waits for it before it closes)
	return not _queue.is_empty()


func _duck(on: bool) -> void:
	if on == _ducked:
		return
	_ducked = on
	var i := AudioServer.get_bus_index("Music")
	var s := get_node_or_null("/root/Settings")
	var base: float = linear_to_db(maxf(float(s.get_value("music", 0.55)) if s else 0.55, 0.001))
	AudioServer.set_bus_volume_db(i, base - (9.0 if on else 0.0))


var _far: AudioStreamPlayer
var _far_last := ""


func distant(volume_db: float = -20.0) -> void:
	## v1.12: the war beyond the tent: a far-off cannon, volley, drum, bugle or cheer, on the
	## ambience bus (so the Ambience slider governs it), never the same one twice running
	if _far == null:
		_far = _player("Ambience")
	var takes: Array = (VARIANTS["far"] as Array).filter(func(t): return t != _far_last and _stream(SFX_DIR + str(t)) != null)
	if takes.is_empty():
		return
	_far_last = str(takes[randi() % takes.size()])
	_far.stream = _stream(SFX_DIR + _far_last)
	_far.volume_db = volume_db + gain(SFX_DIR + _far_last)
	_far.pitch_scale = randf_range(0.94, 1.04)
	_far.play()


var tent_now := "ambience_tent" ## the bed the war's tent has (a battle gives it back)


func tent(kind: String) -> void:
	## v2.10: the planning's tent in the round's weather ("storm", "snow", "mud"; "" or a bed not in the build: the dry tent)
	var want: String = "ambience_%s" % str({"storm": "rain", "snow": "snow", "mud": "mud"}.get(kind, "tent"))
	if want != "ambience_tent" and _stream(MUSIC_DIR + want, true) == null:
		want = "ambience_tent"
	tent_now = want
	ambience(true, want)


func ambience(on: bool, name: String = "ambience_tent") -> void:
	if tracing and on:
		note("ambience", name, _stream(MUSIC_DIR + name, true) != null)
	if on and _amb.playing and _amb.has_meta("name") and str(_amb.get_meta("name")) != name:
		_amb.stop()
	if on and not _amb.playing:
		_amb.set_meta("name", name)
		_amb.stream = _stream(MUSIC_DIR + name, true)
		_amb.volume_db = -6.0 + gain(MUSIC_DIR + name)
		_amb.play()
	elif not on and _amb.playing:
		_amb.stop()
