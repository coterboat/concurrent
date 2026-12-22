## EO7-style probe harness. Boots a Godot instance, runs a probe body, quits.
##
##   godot --headless --path . res://tools/probe.tscn -- --script=res://tools/probes/plan_bugs.gd
##
## `p.log`, `p.fail`, `p.ok` so a case can fail the process.
extends Node

const PREFIX := "PROBE"

var _script_path: String = ""
var _failed := false
## v2.3 (B-013, B-014): the bot's box draws a frame a second or slower (software GL), so a moment
## of half a second can begin and end between two frames. `steady()` holds the game to `_step` of
## a second a frame for a probe that samples such a moment; `--box=K` plays every frame as K/60 of
## a second, as such a box does, to see one here (`PROBE_ARGS=--box=40 ./scripts/probes.sh v202`)
var _box := 1.0
var _steady := false
var _step := 1.0 / 60.0
var _last_us := 0
var _frame := 1.0 / 60.0 ## the slowest recent frame, in real seconds (as the box sees them)
var _lap_frames := 0
var _lap_us := 0
var _steps_was: int = Engine.max_physics_steps_per_frame ## the engine's own cap on a frame's ticks (8), kept outside steady()
var _slow_ms := 0 ## (v2.4.2) --slow=MS: every frame takes MS longer to draw, as a slow box's do (--box only moves the game)
var _sound := false ## (v2.7) --sound: let a probe be heard. Without it every probe is silent, whatever the player's volumes


func _ready() -> void:
	## Probes drive the real client; keep them out of the player's save slot.
	load("res://game/core/session.gd").SAVE_PATH = "user://probe_savegame.json"
	## ...and out of the player's settings: probes mute audio, and must never save that
	Settings.persist = false
	## v2.0: probes count frames; Forward+ on Metal runs at the display's rate (120 Hz on a
	## ProMotion screen), so hold every probe to the 60 frames a second they were written for
	Engine.max_fps = 60
	Settings.data["battle_land"] = false ## v2.0: the older probes watch the painted field (diorama turns the land on)
	Settings.data["map_land"] = false ## v2.0: ...and the chart (v20 and board3d turn the land on)
	Settings.data["motion"] = "paintings" ## v1.9: no cutscenes over the older probes' screenshots (v19 turns them on)
	Settings.data["gazette"] = false ## v2.9g: no front page over the older probes' reports (v29g turns it on)
	_parse_args()
	## v2.7: a probe is silent. The comment above said so and nothing did it: only eight probes zeroed
	## their own volumes, and the rest played at whatever the player's settings.cfg held (0.35 on the PC,
	## over whatever Alex was listening to). The master bus is muted, not the volumes: every player still
	## plays and finishes on time, so a probe that waits on a line or checks a level sees what it saw
	if not _sound:
		AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), true)
	Engine.time_scale = _box
	if _script_path == "":
		push_error("probe: --script=res://... is required")
		get_tree().quit(2)
		return
	if not ResourceLoader.exists(_script_path):
		push_error("probe: no such resource: %s" % _script_path)
		get_tree().quit(2)
		return
	var body_script: Script = load(_script_path)
	if body_script == null or not body_script.can_instantiate():
		push_error("probe: %s failed to compile" % _script_path)
		get_tree().quit(2)
		return
	var body: Object = body_script.new()
	if not body.has_method("run"):
		push_error("probe: %s has no run(p) function" % _script_path)
		get_tree().quit(2)
		return
	log_line("script=%s" % _script_path)
	_lap_us = Time.get_ticks_usec()
	# _ready is still wiring children; wait one frame so add_child on the tree works.
	await get_tree().process_frame
	await body.run(self)
	log_line("done (%d frames)" % Engine.get_process_frames())
	get_tree().quit(1 if _failed else 0)


func log_line(msg: String) -> void:
	print("%s %s" % [PREFIX, msg])


func log(msg: String) -> void:
	log_line(msg)


func ok(cond: bool, msg: String) -> void:
	if cond:
		log_line("ok   %s" % msg)
	else:
		fail(msg)


func fail(msg: String) -> void:
	_failed = true
	log_line("FAIL %s" % msg)


func frames(n: int) -> void:
	for i in maxi(1, n):
		await get_tree().process_frame


func secs(t: float) -> void:
	## (v2.4.2) wait t seconds of the game's own time, in as many frames as that takes at the pace it
	## is held to: half a second is 30 frames at a 60th of a second a frame, 2 at a quarter
	var left: float = t
	while left > 0.0:
		await get_tree().process_frame
		left -= get_process_delta_time()


func steady(on: bool, step := 1.0 / 60.0) -> void:
	## while on, a frame moves the game on by `step` at most, however long it took to draw. On a
	## machine that draws faster than `step`, nothing changes: a coarse step (a quarter of a second)
	## costs a fast box no frames, and keeps a slow one from leaping over a moment that lasts longer.
	## It holds from the next frame: the one it's asked in has its step already (wait a frame before
	## timing anything to the 60th)
	_steady = on
	_step = step
	_pace()


func lap(part: String) -> void:
	## (v2.4.2) the frames and seconds a probe's part took, so a slow box's report says where they went
	var f: int = Engine.get_process_frames()
	var us: int = Time.get_ticks_usec()
	log_line("lap %s: %d frames, %.0f s" % [part, f - _lap_frames, float(us - _lap_us) / 1e6])
	_lap_frames = f
	_lap_us = us


func _process(_delta: float) -> void:
	if _slow_ms > 0:
		OS.delay_msec(_slow_ms)
	var now := Time.get_ticks_usec()
	if _last_us > 0:
		## the slowest recent frame: the next one's pace is set before it is drawn
		_frame = maxf(float(now - _last_us) / 1e6 * _box, _frame * 0.8)
	_last_us = now
	_pace()


func _pace() -> void:
	## (v2.4.2: down to a thousandth, so a 60th of a second holds on a box as slow as 16 s a frame;
	## at a hundredth, a box slower than 1.7 s a frame was given more than it asked for)
	## (v2.9.4, the bugs night: why v22 "hung" on the cloud box.) The engine gives a frame no more of the game's time
	## than max_physics_steps_per_frame ticks, 8 by default: 0.133 s, however long the frame took to draw. The pace
	## above divided `step` by the whole frame, so on a box drawing two frames a second a quarter-second step came
	## out as 0.067 s and a 60th as a 240th: a melee's exchange took 390 frames, v22 never left its first battle in
	## 3300 s, and v28f ran out its 900. The step is divided by what the engine will really give, and the engine is
	## let give a frame as many ticks as the step asks for. A box that draws faster than the step sees no change
	if not _steady:
		Engine.time_scale = _box
		Engine.max_physics_steps_per_frame = _steps_was
		return
	var tps: float = float(Engine.physics_ticks_per_second)
	Engine.max_physics_steps_per_frame = maxi(_steps_was, ceili(_step * tps / _box))
	var given: float = minf(_frame / _box, float(Engine.max_physics_steps_per_frame) / tps) ## the real seconds a frame is given
	Engine.time_scale = clampf(_step / maxf(given, 1e-4), 0.001, _box)


func _parse_args() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--script="):
			_script_path = arg.trim_prefix("--script=")
		elif arg.begins_with("--box="):
			_box = maxf(float(arg.trim_prefix("--box=")), 0.01)
		elif arg.begins_with("--slow="):
			_slow_ms = maxi(int(arg.trim_prefix("--slow=")), 0)
		elif arg == "--sound":
			_sound = true
		elif arg == "--audit":
			add_child(load("res://tools/ui_audit.gd").new()) ## v2.11: every word on every screen, checked as it goes
